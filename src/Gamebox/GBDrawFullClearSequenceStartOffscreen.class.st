Class {
	#name : 'GBDrawFullClearSequenceStartOffscreen',
	#superclass : 'GBDrawSequenceStart',
	#instVars : [
		'canvas'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'accessing' }
GBDrawFullClearSequenceStartOffscreen >> canvas [

	^ canvas
]

{ #category : 'accessing' }
GBDrawFullClearSequenceStartOffscreen >> canvas: anObject [

	canvas := anObject.
	context := anObject getContext: '2d'
]
