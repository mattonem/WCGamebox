Class {
	#name : 'GBWWRequestTPS',
	#superclass : 'Announcement',
	#traits : 'WWTranferableAnnouncement',
	#classTraits : 'WWTranferableAnnouncement classTrait',
	#instVars : [
		'value',
		'requestedValue'
	],
	#category : 'Gamebox-Web-Workers',
	#package : 'Gamebox-Web',
	#tag : 'Workers'
}

{ #category : 'accessing' }
GBWWRequestTPS >> requestedValue [

	^ requestedValue
]

{ #category : 'accessing' }
GBWWRequestTPS >> requestedValue: anObject [

	requestedValue := anObject
]

{ #category : 'accessing' }
GBWWRequestTPS >> transferables [
	^ {  }
]

{ #category : 'accessing' }
GBWWRequestTPS >> transferables: anArray [
	
]
