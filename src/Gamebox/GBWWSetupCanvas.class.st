Class {
	#name : 'GBWWSetupCanvas',
	#superclass : 'Announcement',
	#instVars : [
		'canvas'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'accessing' }
GBWWSetupCanvas >> canvas [

	^ canvas
]

{ #category : 'accessing' }
GBWWSetupCanvas >> canvas: anObject [

	canvas := anObject
]

{ #category : 'accessing' }
GBWWSetupCanvas >> transferables [

	| c |
	c := canvas.
	canvas := nil.
	^ c
]

{ #category : 'accessing' }
GBWWSetupCanvas >> transferables: anObject [

	canvas := anObject first
]
