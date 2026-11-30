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
GBWWSetupCanvas >> transferable: anObject [

	canvas := anObject
]
