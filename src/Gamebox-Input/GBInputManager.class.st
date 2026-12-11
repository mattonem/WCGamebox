Class {
	#name : 'GBInputManager',
	#superclass : 'Object',
	#instVars : [
		'keyMap',
		'ringOffset',
		'ringSize',
		'arrayBuffer',
		'buffer'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Keyboard'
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

	aDomTarget
		addEventListener: 'mousemove'
		block: [ :e | self handleMouseMove: e ].
	aDomTarget
		addEventListener: 'mousedown'
		block: [ :e | self handleMouseDown: e ].
	aDomTarget
		addEventListener: 'mouseup'
		block: [ :e | self handleMouseUp: e ].
	aDomTarget
		addEventListener: 'wheel'
		block: [ :e | self handleWheel: e ].
	aDomTarget
		addEventListener: 'keydown'
		block: [ :e | self handleKeyDown: e ].
	aDomTarget
		addEventListener: 'keyup'
		block: [ :e | self handleKeyUp: e ].
	aDomTarget addEventListener: 'blur' block: [ :e | self resetStates ]
]

{ #category : 'producer - setup' }
GBInputManager >> attachToCanvas: aCanvas [
	"Attache les écouteurs sur le thread principal (ex: window)"

	| win |
	win := globalThis window.

	aCanvas
		addEventListener: 'mousemove'
		block: [ :e | self handleMouseMove: e onCanvas: aCanvas ].
	aCanvas
		addEventListener: 'mousedown'
		block: [ :e | self handleMouseDown: e ].
	aCanvas
		addEventListener: 'mouseup'
		block: [ :e | self handleMouseUp: e ].
	aCanvas addEventListener: 'wheel' block: [ :e | self handleWheel: e ].

	win addEventListener: 'keydown' block: [ :e | self handleKeyDown: e ].
	win addEventListener: 'keyup' block: [ :e | self handleKeyUp: e ].
	win addEventListener: 'blur' block: [ :e | self resetStates ]
]

{ #category : 'accessing' }
GBInputManager >> buffer [
	^ buffer
]

{ #category : 'accessing' }
GBInputManager >> buffer: aBuffer [

	buffer := aBuffer.
	arrayBuffer := Int32Array new: aBuffer
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeDeltaX [
	^ Atomics exchange: arrayBuffer at: 2 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeDeltaY [
	^ Atomics exchange: arrayBuffer at: 3 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> consumeWheel [
	^ Atomics exchange: arrayBuffer at: 4 with: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> drainEventsDo: aTwoArgBlock [
	"Dépile tous les événements ponctuels accumulés depuis la dernière frame.
	Le bloc reçoit [:type :code | ...]"
	| tail head index packedEvent type code |
	tail := Atomics load: arrayBuffer at: 15.
	head := Atomics load: arrayBuffer at: 14.
	
	[ tail < head ] whileTrue: [
		index := ringOffset + (tail bitAnd: (ringSize - 1)).
		packedEvent := Atomics load: arrayBuffer at: index.
		
		type := packedEvent bitShift: 0 - 16.
		code := packedEvent bitAnd: 16rFFFF.
		aTwoArgBlock value: type value: code.
		
		tail := tail + 1 ].
		
	Atomics store: arrayBuffer at: 15 with: tail
]

{ #category : 'producer - events' }
GBInputManager >> handleKeyDown: event [
	| code arrayIndex bitMask |
	globalThis console log:  event repeat.
	event repeat ifTrue: [ ^ self ].
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code bitShift: 0 - 5).
	bitMask := 1 bitShift: (code bitAnd: 31).
	Atomics or: arrayBuffer at: arrayIndex with: bitMask.
	
	self pushEventType: 3 code: code
]

{ #category : 'producer - events' }
GBInputManager >> handleKeyUp: event [
	| code arrayIndex bitMask |
	code := keyMap at: event code ifAbsent: [ ^ self ].
	
	arrayIndex := 6 + (code bitShift: 0 - 5).
	bitMask := 1 bitShift: (code bitAnd: 31).
	Atomics and: arrayBuffer at: arrayIndex with: bitMask bitInvert.
	
	self pushEventType: 4 code: code
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseDown: event [
	| btn |
	btn := event button.
	Atomics or: arrayBuffer at: 5 with: (1 bitShift: btn).
	self pushEventType: 1 code: btn
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseMove: event [
	Atomics store: arrayBuffer at: 0 with: event clientX.
	Atomics store: arrayBuffer at: 1 with: event clientY.
	Atomics add: arrayBuffer at: 2 with: event movementX.
	Atomics add: arrayBuffer at: 3 with: event movementY
]

{ #category : 'consumer - polling' }
GBInputManager >> handleMouseMove: event onCanvas: aCanvas [

	| rect rectWidth rectHeight scaleX scaleY canvasX canvasY deltaX deltaY |
	rect := aCanvas getBoundingClientRect.
	rectWidth := rect width.
	rectHeight := rect height.

	"Évite une division par zéro si le canvas est masqué (display: none)"
	(rectWidth = 0 or: [ rectHeight = 0 ]) ifTrue: [ ^ self ].

	scaleX := aCanvas width / rectWidth.
	scaleY := aCanvas height / rectHeight.

	canvasX := (event clientX - rect left * scaleX) rounded.
	canvasY := (event clientY - rect top * scaleY) rounded.
	deltaX := (event movementX * scaleX) rounded.
	deltaY := (event movementY * scaleY) rounded.

	Atomics store: arrayBuffer at: 0 with: canvasX.
	Atomics store: arrayBuffer at: 1 with: canvasY.
	Atomics add: arrayBuffer at: 2 with: deltaX.
	Atomics add: arrayBuffer at: 3 with: deltaY
]

{ #category : 'producer - events' }
GBInputManager >> handleMouseUp: event [
	| btn |
	btn := event button.
	Atomics and: arrayBuffer at: 5 with: (1 bitShift: btn) bitInvert.
	self pushEventType: 2 code: btn
]

{ #category : 'producer - events' }
GBInputManager >> handleWheel: event [
	Atomics add: arrayBuffer at: 4 with: event deltaY sign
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
	^ ((Atomics load: arrayBuffer at: arrayIndex) bitAnd: bitMask) ~= 0
]

{ #category : 'accessing' }
GBInputManager >> keyMap [
	^ keyMap
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseButtons [
	^ Atomics load: arrayBuffer at: 5
]

{ #category : 'consumer - polling' }
GBInputManager >> mousePosition [ 
	^ self mouseX @ self mouseY
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseX [
	^ Atomics load: arrayBuffer at: 0
]

{ #category : 'consumer - polling' }
GBInputManager >> mouseY [
	^ Atomics load: arrayBuffer at: 1
]

{ #category : 'producer - events' }
GBInputManager >> pushEventType: typeInteger code: codeInteger [
	| head tail packedEvent index |
	head := Atomics load: arrayBuffer at: 14.
	tail := Atomics load: arrayBuffer at: 15.
	
	(head - tail) >= ringSize ifTrue: [ ^ self ].
	
	packedEvent := (typeInteger bitShift: 16) | (codeInteger bitAnd: 16rFFFF).
	index := ringOffset + (head bitAnd: (ringSize - 1)).
	
	Atomics store: arrayBuffer at: index with: packedEvent.
	Atomics store: arrayBuffer at: 14 with: head + 1
]

{ #category : 'producer - events' }
GBInputManager >> resetStates [
	"Réinitialise les boutons et le bitfield clavier en cas de perte de focus (blur)"
	5 to: 13 do: [ :idx |
		Atomics store: arrayBuffer at: idx with: 0 ]
]
