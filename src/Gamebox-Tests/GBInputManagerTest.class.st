Class {
	#name : 'GBInputManagerTest',
	#superclass : 'PjWebAppTestCase',
	#instVars : [
		'buffer',
		'manager'
	],
	#category : 'Gamebox-Tests-Input',
	#package : 'Gamebox-Tests',
	#tag : 'Input'
}

{ #category : 'helpers' }
GBInputManagerTest class >> appClass [
	^ PjMinimalWebApplication 
]

{ #category : 'helpers' }
GBInputManagerTest class >> globalAtJsGenerator [
	^ 'return globalThis[aSymbol];'
]

{ #category : 'helpers' }
GBInputManagerTest class >> newEventJsGenerator [
	^ 'const obj = {};
	for (const assoc of anAssociationCollection) {
		obj[assoc.key] = assoc.value;
	}
	return obj;'
]

{ #category : 'helpers' }
GBInputManagerTest >> newEvent: anAssociationCollection [
	^ anAssociationCollection asDictionary
]

{ #category : 'running' }
GBInputManagerTest >> setUp [

	super setUp.

	buffer := self evalBlock: [ globalThis Int32Array new: 320 ].
	manager := self evalBlock: [ GBInputManager buffer: buffer ]
]

{ #category : 'tests' }
GBInputManagerTest >> testKeyboardPressReleaseAndRepeat [

	| events |
	"KeyZ -> code 5, Space -> code 13"
	manager handleKeyDown: (self newEvent: { #code -> 'KeyZ'. #repeat -> false }).
	manager handleKeyDown: (self newEvent: { #code -> 'Space'. #repeat -> false }).

	"L'auto-répétition doit être ignorée"
	manager handleKeyDown: (self newEvent: { #code -> 'KeyZ'. #repeat -> true }).

	"Une touche non mappée doit être ignorée sans erreur"
	manager handleKeyDown: (self newEvent: { #code -> 'F12'. #repeat -> false }).

	self assert: (manager isKeyDown: 5).
	self assert: (manager isKeyDown: 13).
	self deny: (manager isKeyDown: 1).

	manager handleKeyUp: (self newEvent: { (#code -> 'KeyZ') }).
	self deny: (manager isKeyDown: 5).
	self assert: (manager isKeyDown: 13).

	events := self evalBlock: [
			          | list |
			          list := OrderedCollection new.
			          manager drainEventsDo: [ :type :code |
					          list add: {
							          type.
							          code } ].
			          list ].

	self assert: events size equals: 3.
	self assert: (events at: 1) asLocalObject equals: #( 3 5 ).
	self assert: (events at: 2) asLocalObject equals: #( 3 13 ).
	self assert: (events at: 3) asLocalObject equals: #( 4 5 )
]

{ #category : 'tests' }
GBInputManagerTest >> testMouseButtonsAndDiscreteEvents [

	| events |
	events := OrderedCollection new.

	manager handleMouseDown: (self newEvent: { (#button -> 0) }).
	manager handleMouseDown: (self newEvent: { (#button -> 2) }).

	"Bit 0 (1) + Bit 2 (4) = 5"
	self assert: manager mouseButtons equals: 5.

	manager handleMouseUp: (self newEvent: { (#button -> 0) }).
	self assert: manager mouseButtons equals: 4.

	events := self evalBlock: [
			          | list |
			          list := OrderedCollection new.
			          manager drainEventsDo: [ :type :code |
					          list add: {
							          type.
							          code } ].
				
			          list ].

	self assert: events size equals: 3.
	self assert: (events at: 1) asLocalObject equals: #( 1 0 ).
	self assert: (events at: 2) asLocalObject equals: #( 1 2 ).
	self assert: (events at: 3) asLocalObject equals: #( 2 0 )
]

{ #category : 'tests' }
GBInputManagerTest >> testMouseMoveAndDeltaAccumulation [
	manager handleMouseMove: (self newEvent: {
		#clientX -> 120.
		#clientY -> 240.
		#movementX -> 5.
		#movementY -> -3 }).
	manager handleMouseMove: (self newEvent: {
		#clientX -> 130.
		#clientY -> 235.
		#movementX -> 10.
		#movementY -> -5 }).

	self assert: manager mouseX equals: 130.
	self assert: manager mouseY equals: 235.
	self assert: manager consumeDeltaX equals: 15.
	self assert: manager consumeDeltaY equals: -8.

	"La consommation doit remettre les deltas à zéro"
	self assert: manager consumeDeltaX equals: 0.
	self assert: manager consumeDeltaY equals: 0
]

{ #category : 'tests' }
GBInputManagerTest >> testMouseWheel [
	manager handleWheel: (self newEvent: { #deltaY -> 120 }).
	manager handleWheel: (self newEvent: { #deltaY -> 45 }).
	manager handleWheel: (self newEvent: { #deltaY -> -10 }).

	"1 + 1 - 1 = 1"
	self assert: manager consumeWheel equals: 1.
	self assert: manager consumeWheel equals: 0
]

{ #category : 'tests' }
GBInputManagerTest >> testResetStatesOnBlur [
	manager handleMouseDown: (self newEvent: { #button -> 0 }).
	manager handleKeyDown: (self newEvent: { #code -> 'ArrowUp'. #repeat -> false }).
	manager handleKeyDown: (self newEvent: { #code -> 'KeyX'. #repeat -> false }).

	self assert: manager mouseButtons equals: 1.
	self assert: (manager isKeyDown: 1).
	self assert: (manager isKeyDown: 6).

	manager resetStates.

	self assert: manager mouseButtons equals: 0.
	self deny: (manager isKeyDown: 1).
	self deny: (manager isKeyDown: 6)
]

{ #category : 'tests' }
GBInputManagerTest >> testRingBufferOverflowAndWrapAround [

	| count |
	"Remplit au-delà de la capacité du ring buffer (256)"
	1 to: 300 do: [ :i |
			manager handleKeyDown: (self newEvent: {
						 (#code -> 'KeyZ').
						 (#repeat -> false) }) ].

	count := self evalBlock: [
			         | c |
			         c := 0.
			         manager drainEventsDo: [ :type :code | c := c + 1 ].
			         c ].
	"Seuls les 256 premiers événements doivent avoir été conservés"
	self assert: count equals: 256.

	"Après vidage, le buffer circulaire doit accepter de nouveaux événements (wrap-around)"
	manager handleKeyUp: (self newEvent: { (#code -> 'KeyZ') }).
	count := 0.
	count := self evalBlock: [
			         | c |
			         c := 0.
			         manager drainEventsDo: [ :type :code | c := c + 1 ].
			         c ].

	self assert: count equals: 1
]
