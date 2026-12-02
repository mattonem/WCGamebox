Class {
	#name : 'GBWWSetupCanvas',
	#superclass : 'Announcement',
	#traits : 'GBWWTranferableAnnouncement',
	#classTraits : 'GBWWTranferableAnnouncement classTrait',
	#instVars : [
		'canvas',
		'mouseBuffer'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'accessing' }
GBWWSetupCanvas >> buffers [
	| m |
	m := mouseBuffer.
	mouseBuffer := nil.
	^ { m }
]

{ #category : 'accessing' }
GBWWSetupCanvas >> buffers: anArray [
	mouseBuffer := anArray first.
]

{ #category : 'accessing' }
GBWWSetupCanvas >> canvas [

	^ canvas
]

{ #category : 'accessing' }
GBWWSetupCanvas >> canvas: anObject [

	canvas := anObject
]

{ #category : 'accessing' }
GBWWSetupCanvas >> mouseBuffer [

	^ mouseBuffer
]

{ #category : 'accessing' }
GBWWSetupCanvas >> mouseBuffer: anObject [

	mouseBuffer := anObject
]

{ #category : 'accessing' }
GBWWSetupCanvas >> transferables [

	| c |
	c := canvas.
	canvas := nil.

	^ { c }
]

{ #category : 'accessing' }
GBWWSetupCanvas >> transferables: anObject [

	canvas := anObject first.
]
