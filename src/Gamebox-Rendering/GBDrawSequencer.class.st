Class {
	#name : 'GBDrawSequencer',
	#superclass : 'GBElement',
	#instVars : [
		'drawingEvent',
		'lastUpdate',
		'drawing'
	],
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox-Rendering-Drawing',
	#package : 'Gamebox-Rendering',
	#tag : 'Drawing'
}

{ #category : 'as yet unclassified' }
GBDrawSequencer >> addedTo: aNode [

	aNode announcer
		when: GBDrawFullClearSequenceStartOffscreen
		do: [ :evt |
				drawing ifFalse: [
						self fullClear: evt context.
						self draw: aNode evt: evt ] ]
		for: self
]

{ #category : 'as yet unclassified' }
GBDrawSequencer >> draw: aNode evt: evt [

	drawingEvent context: evt context.
	drawing := true.
	^ globalThis requestAnimationFrame: [
			  aNode announcer announce: drawingEvent.
			  drawing := false ]
]

{ #category : 'accessing' }
GBDrawSequencer >> drawingEvent [

	^ drawingEvent
]

{ #category : 'accessing' }
GBDrawSequencer >> drawingEvent: anObject [

	drawingEvent := anObject
]

{ #category : 'as yet unclassified' }
GBDrawSequencer >> fullClear: ctx [

"	ctx
		clearRect: 0
		and: 0
		to: ctx canvas width
		and: ctx canvas height"
]

{ #category : 'as yet unclassified' }
GBDrawSequencer >> initialize [

	super initialize.
	lastUpdate := 0.
	drawingEvent := GBFullDrawingNow new yourself.
	drawing := false.
]
