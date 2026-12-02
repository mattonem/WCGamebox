Class {
	#name : 'GBWWRequestTPS',
	#superclass : 'Announcement',
	#traits : 'GBWWTranferableAnnouncement',
	#classTraits : 'GBWWTranferableAnnouncement classTrait',
	#instVars : [
		'value',
		'requestedValue'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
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
