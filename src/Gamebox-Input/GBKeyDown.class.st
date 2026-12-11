Class {
	#name : 'GBKeyDown',
	#superclass : 'GBAnnouncementDown',
	#instVars : [
		'evt'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Keyboard'
}

{ #category : 'instance creation' }
GBKeyDown >> evt [ 
	^ evt
]

{ #category : 'instance creation' }
GBKeyDown >> with: e [

	evt := e
]
