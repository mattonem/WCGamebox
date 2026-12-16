Class {
	#name : 'GBDrawFullClearSequenceStartOffscreen',
	#superclass : 'GBDrawSequenceStart',
	#instVars : [
		'canvas'
	],
	#category : 'Gamebox-Rendering-Drawing',
	#package : 'Gamebox-Rendering',
	#tag : 'Drawing'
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
