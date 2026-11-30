Class {
	#name : 'GBDrawSequencer',
	#superclass : 'GBElement',
	#instVars : [
		'drawingEvent',
		'lastUpdate'
	],
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'as yet unclassified' }
GBDrawSequencer >> addedTo: aNode [

	aNode announcer
		when: GBDrawFullClearSequenceStartOffscreen
		do: [ :evt |
				| dt newFrameTime |
				newFrameTime := globalThis performance now.
				dt := newFrameTime - lastUpdate.
				console log: dt > 3.
				dt > 3 ifTrue: [
						self fullClear: evt context.
						self draw: aNode evt: evt.
						lastUpdate := newFrameTime ] ]
		for: self
]

{ #category : 'as yet unclassified' }
GBDrawSequencer >> draw: aNode evt: evt [

	drawingEvent context: evt context.
	^ globalThis requestAnimationFrame: [
		  aNode announcer announce: drawingEvent ]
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
	drawingEvent := GBFullDrawingNow new yourself
]
