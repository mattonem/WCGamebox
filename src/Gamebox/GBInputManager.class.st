Class {
	#name : #GBInputManager,
	#superclass : #Object,
	#instVars : [
		'buffer',
		'atomics',
		'keyMap',
		'ringOffset',
		'ringSize'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : #'instance creation' }
GBInputManager class >> buffer: anInt32Array [
	^ self new
		buffer: anInt32Array;
		yourself
]

{ #category : #'instance creation' }
GBInputManager class >> newShared [
	| sab |
	sab := (self globalAt: #SharedArrayBuffer) new: 320 * 4.
	^ self buffer: ((self globalAt: #Int32Array) new: sab)
]

{ #category : #initialization }
GBInputManager >> initialize [
	super initialize.
	atomics := self globalAt: #Atomics.
	ringOffset := 16.
	ringSize := 256.
	self initializeKeyMap
]

{ #category : #initialization }
GBInputManager >> initializeKeyMap [
	keyMap := Dictionary new.
	keyMap
		at: 'ArrowUp' put: 1;
		at: 'ArrowDown' put: 2;
		at: 'ArrowLeft' put: 3;
		at: 'ArrowRight' put: 4;
		at: 'KeyZ' put: 5;
		at: 'KeyX' put: 6;
		at: 'Enter' put: 7;
		at: 'ShiftRight' put: 8;
		at: 'KeyW' put: 9;
		at: 'KeyA' put: 10;
		at: 'KeyS' put: 11;
		at: 'KeyD' put: 12;
		at: 'Space' put: 13;
		at: 'Escape' put: 14
]

{ #category : #accessing }
GBInputManager >> buffer [
	^ buffer
]

{ #category : #accessing }
GBInputManager >> buffer: anInt32Array [
	buffer := anInt32Array
]

{ #category : #accessing }
GBInputManager >> keyMap [
	^ keyMap
]

{ #category : #'producer - setup' }
GBInputManager >> attachTo: aDomTarget [
	"Attache les écouteurs sur le thread principal (ex: window)"
	aDomTarget addEventListener: 'mousemove' block: [ :e | self handleMouseMove: e ].
	aDomTarget addEventListener: 'mousedown' block: [ :e | self handleMouseDown: e ].
	aDomTarget addEventListener: 'mouseup' block: [ :e | self handleMouseUp: e ].
	aDomTarget addEventListener: 'wheel' block: [ :e | self handleWheel: e ].
	aDomTarget addEventListener: 'keydown' block: [ :e | self handleKeyDown: e ].
	aDomTarget addEventListener: 'keyup' block: [ :e | self handleKeyUp: e ].
	aDomTarget addEventListener: 'blur' block: [ :e | self resetStates ]
]

{ #category : #'producer - events' }
GBInputManager >> handleMouseMove: event [
	atomics store: buffer at: 0 with: event clientX.
	atomics store: buffer at: 1 with: event clientY.
	atomics add: buffer at: 2 with: event movementX.
	atomics add: buffer at: 3 with: event movementY
]

{ #category : #'producer - events' }
GBInputManager >> handleWheel: event [
	atomics add: buffer at: 4 with: event deltaY sign
]

{ #category : #'producer - events' }
GBInputManager >> handleMouseDown: event [
	| btn |
	btn := event button.
	atomics or: buffer at: 5 with: (1 << btn).
	self pushEventType: 1 code: btn
]

{ #category : #'producer - events' }
GBInputManager >> handleMouseUp: event [
	| btn |
	btn := event button.
	atomics and: buffer at: 5 with: (1 << btn) bitInvert.
	self pushEventType: 2 code: btn
]

{ #category : #'producer - events' }
GBInputManager >> handleKeyDown: event [
	| code arrayIndex bitMask |
	event repeat ifTrue: [ ^ self ].
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code >> 5).
	bitMask := 1 << (code & 31).
	atomics or: buffer at: arrayIndex with: bitMask.
	
	self pushEventType: 3 code: code
]

{ #category : #'producer - events' }
GBInputManager >> handleKeyUp: event [
	| code arrayIndex bitMask |
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code >> 5).
	bitMask := 1 << (code & 31).
	atomics and: buffer at: arrayIndex with: bitMask bitInvert.
	
	self pushEventType: 4 code: code
]

{ #category : #'producer - events' }
GBInputManager >> pushEventType: typeInteger code: codeInteger [
	| head tail packedEvent index |
	head := atomics load: buffer at: 14.
	tail := atomics load: buffer at: 15.
	
	(head - tail) >= ringSize ifTrue: [ ^ self ].
	
	packedEvent := (typeInteger << 16) | (codeInteger & 16rFFFF).
	index := ringOffset + (head & (ringSize - 1)).
	
	atomics store: buffer at: index with: packedEvent.
	atomics store: buffer at: 14 with: head + 1
]

{ #category : #'producer - events' }
GBInputManager >> resetStates [
	"Réinitialise les boutons et le bitfield clavier en cas de perte de focus (blur)"
	5 to: 13 do: [ :idx |
		atomics store: buffer at: idx with: 0 ]
]

{ #category : #'consumer - polling' }
GBInputManager >> mouseX [
	^ atomics load: buffer at: 0
]

{ #category : #'consumer - polling' }
GBInputManager >> mouseY [
	^ atomics load: buffer at: 1
]

{ #category : #'consumer - polling' }
GBInputManager >> consumeDeltaX [
	^ atomics exchange: buffer at: 2 with: 0
]

{ #category : #'consumer - polling' }
GBInputManager >> consumeDeltaY [
	^ atomics exchange: buffer at: 3 with: 0
]

{ #category : #'consumer - polling' }
GBInputManager >> consumeWheel [
	^ atomics exchange: buffer at: 4 with: 0
]

{ #category : #'consumer - polling' }
GBInputManager >> mouseButtons [
	^ atomics load: buffer at: 5
]

{ #category : #'consumer - polling' }
GBInputManager >> isKeyDown: keyCodeInteger [
	| arrayIndex bitMask |
	arrayIndex := 6 + (keyCodeInteger >> 5).
	bitMask := 1 << (keyCodeInteger & 31).
	^ ((atomics load: buffer at: arrayIndex) & bitMask) ~= 0
]

{ #category : #'consumer - polling' }
GBInputManager >> drainEventsDo: aTwoArgBlock [
	"Dépile tous les événements ponctuels accumulés depuis la dernière frame.
	Le bloc reçoit [:type :code | ...]"
	| tail head index packedEvent type code |
	tail := atomics load: buffer at: 15.
	head := atomics load: buffer at: 14.
	
	[ tail < head ] whileTrue: [
		index := ringOffset + (tail & (ringSize - 1)).
		packedEvent := atomics load: buffer at: index.
		
		type := packedEvent >> 16.
		code := packedEvent & 16rFFFF.
		aTwoArgBlock value: type value: code.
		
		tail := tail + 1 ].
		
	atomics store: buffer at: 15 with: tail
]

{ #category : #'private - js' }
GBInputManager >> globalAt: aSymbol [
	<jsGenerator: #globalAtJsGenerator>
	^ Smalltalk globals at: aSymbol
]

{ #category : #'private - js' }
GBInputManager class >> globalAtJsGenerator [
	^ 'return globalThis[aSymbol];'
]