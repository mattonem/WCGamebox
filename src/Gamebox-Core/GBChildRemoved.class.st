Class {
	#name : 'GBChildRemoved',
	#superclass : 'GBAnnouncementUp',
	#instVars : [
		'child'
	],
	#category : 'Gamebox-Core',
	#package : 'Gamebox-Core',
	#tag : 'Announcements'
}

{ #category : 'accessing' }
GBChildRemoved >> child [

	^ child
]

{ #category : 'accessing' }
GBChildRemoved >> child: anObject [

	child := anObject
]
