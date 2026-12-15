Class {
	#name : 'GBADrawingNow',
	#superclass : 'GBAnnouncementDown',
	#instVars : [
		'context',
		'canvas'
	],
	#category : 'Gamebox-Core-Announcements',
	#package : 'Gamebox-Core',
	#tag : 'Announcements'
}

{ #category : 'accessing' }
GBADrawingNow >> canvas [

	^ canvas
]

{ #category : 'accessing' }
GBADrawingNow >> canvas: anObject [

	canvas := anObject.
	context := anObject getContext: '2d'
]

{ #category : 'accessing' }
GBADrawingNow >> context [

	^ context
]

{ #category : 'accessing' }
GBADrawingNow >> context: anObject [

	context := anObject
]
