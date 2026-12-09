Class {
	#name : 'GBInputManager',
	#superclass : 'Object',
	#instVars : [
		'buffer',
		'keyMap',
		'ringOffset',
		'ringSize'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'instance creation' }
GBInputManager class >> buffer: anInt32Array [
	^ self new
		buffer: anInt32Array;
		yourself
]

{ #category : 'instance creation' }
GBInputManager class >> newShared [

	| sab |
	sab := SharedArrayBuffer new: 320 * 4.
	^ self buffer: (Int32Array new: sab)
]

{ #category : 'producer - setup' }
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

{ #category : 'accessing' }
GBInputManager >> buffer [
	^ buffer
]

{ #category : 'accessing' }
GBInputManager >> buffer: anInt32Array [
	buffer := anInt32Array
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeDeltaX [
	^ Atomics exchange: buffer at: 2 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeDeltaY [
	^ Atomics exchange: buffer at: 3 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeWheel [
	^ Atomics exchange: buffer at: 4 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> drainEventsDo: aTwoArgBlock [
	"Dépile tous les événements ponctuels accumulés depuis la dernière frame.
	Le bloc reçoit [:type :code | ...]"
	| tail head index packedEvent type code |
	tail := Atomics load: buffer at: 15.
	head := Atomics load: buffer at: 14.
	
	[ tail < head ] whileTrue: [
		index := ringOffset + (tail bitAnd: (ringSize - 1)).
		packedEvent := Atomics load: buffer at: index.
		
		type := packedEvent bitShift: 0 - 16.
		code := packedEvent bitAnd: 16rFFFF.
		aTwoArgBlock value: type value: code.
		
		tail := tail + 1 ].
		
	Atomics store: buffer at: 15 with: tail
]

{ #category : 'producer - events' }
GBInputManager >> handleKeyDown: event [
	| code arrayIndex bitMask |
	globalThis console log:  event repeat.
	event repeat ifTrue: [ ^ self ].
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code bitShift: 0 - 5).
	bitMask := 1 bitShift: (code bitAnd: 31).
	Atomics or: buffer at: arrayIndex with: bitMask.
	
	self pushEventType: 3 code: code
]

{ #category : 'producer - events' }
GBInputManager >> handleKeyUp: event [
	| code arrayIndex bitMask |
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code bitShift: 0 - 5).
	bitMask := 1 bitShift: (code bitAnd: 31).
	Atomics and: buffer at: arrayIndex with: bitMask bitInvert.
	
	self pushEventType: 4 code: code
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseDown: event [
	| btn |
	btn := event button.
	Atomics or: buffer at: 5 with: (1 bitShift: btn).
	self pushEventType: 1 code: btn
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseMove: event [
	Atomics store: buffer at: 0 with: event clientX.
	Atomics store: buffer at: 1 with: event clientY.
	Atomics add: buffer at: 2 with: event movementX.
	Atomics add: buffer at: 3 with: event movementY
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseUp: event [
	| btn |
	btn := event button.
	Atomics and: buffer at: 5 with: (1 bitShift: btn) bitInvert.
	self pushEventType: 2 code: btn
]

{ #category : 'producer - events' }
GBInputManager >> handleWheel: event [
	Atomics add: buffer at: 4 with: event deltaY sign
]

{ #category : 'initialization' }
GBInputManager >> initialize [
	super initialize.
	ringOffset := 16.
	ringSize := 256.
	self initializeKeyMap
]

{ #category : 'initialization' }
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

{ #category : 'consumer - polling' }
GBInputManager >> isKeyDown: keyCodeInteger [

	| arrayIndex bitMask |
	arrayIndex := 6 + (keyCodeInteger bitShift: 0 - 5).
	bitMask := 1 bitShift: (keyCodeInteger bitAnd: 31).
	^ ((Atomics load: buffer at: arrayIndex) bitAnd: bitMask) ~= 0
]

{ #category : 'accessing' }
GBInputManager >> keyMap [
	^ keyMap
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseButtons [
	^ Atomics load: buffer at: 5
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseX [
	^ Atomics load: buffer at: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseY [
	^ Atomics load: buffer at: 1
]

{ #category : 'producer - events' }
GBInputManager >> pushEventType: typeInteger code: codeInteger [
	| head tail packedEvent index |
	head := Atomics load: buffer at: 14.
	tail := Atomics load: buffer at: 15.
	
	(head - tail) >= ringSize ifTrue: [ ^ self ].
	
	packedEvent := (typeInteger bitShift: 16) | (codeInteger bitAnd: 16rFFFF).
	index := ringOffset + (head bitAnd: (ringSize - 1)).
	
	Atomics store: buffer at: index with: packedEvent.
	Atomics store: buffer at: 14 with: head + 1
]

{ #category : 'producer - events' }
GBInputManager >> resetStates [
	"Réinitialise les boutons et le bitfield clavier en cas de perte de focus (blur)"
	5 to: 13 do: [ :idx |
		Atomics store: buffer at: idx with: 0 ]
]
