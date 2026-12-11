Class {
	#name : 'GBKeyUp',
	#superclass : 'GBAnnouncementDown',
	#instVars : [
		'evt'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Keyboard'
}

{ #category : 'instance creation' }
GBKeyUp >> evt [ 
	^ evt
]

{ #category : 'instance creation' }
GBKeyUp >> with: e [

	evt := e
]
