Class {
	#name : 'GBMouseEvent',
	#superclass : 'GBAnnouncementDown',
	#instVars : [
		'position'
	],
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox-Core-Announcements',
	#package : 'Gamebox-Core',
	#tag : 'Announcements'
}

{ #category : 'accessing' }
GBMouseEvent >> position [

	^ position
]

{ #category : 'accessing' }
GBMouseEvent >> position: anObject [

	position := anObject
]

{ #category : 'instance creation' }
GBMouseEvent >> with: ev [
	position := ev
]
