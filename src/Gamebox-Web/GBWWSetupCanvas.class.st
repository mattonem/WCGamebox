Class {
	#name : 'GBWWSetupCanvas',
	#superclass : 'Announcement',
	#traits : 'WWTranferableAnnouncement',
	#classTraits : 'WWTranferableAnnouncement classTrait',
	#instVars : [
		'canvas',
		'inputBuffer'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Web-Workers',
	#package : 'Gamebox-Web',
	#tag : 'Workers'
}

{ #category : 'accessing' }
GBWWSetupCanvas >> buffers [
	| m |
	m := inputBuffer.
	inputBuffer := nil.
	^ { m }
]

{ #category : 'accessing' }
GBWWSetupCanvas >> buffers: anArray [
	inputBuffer := anArray first.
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
GBWWSetupCanvas >> inputBuffer [

	^ inputBuffer
]

{ #category : 'accessing' }
GBWWSetupCanvas >> inputBuffer: anObject [

	inputBuffer := anObject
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
