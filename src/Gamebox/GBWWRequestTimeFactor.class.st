Class {
	#name : 'GBWWRequestTimeFactor',
	#superclass : 'Announcement',
	#traits : 'GBWWTranferableAnnouncement',
	#classTraits : 'GBWWTranferableAnnouncement classTrait',
	#instVars : [
		'value',
		'timeFactor'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'accessing' }
GBWWRequestTimeFactor >> timeFactor [

	^ timeFactor
]

{ #category : 'accessing' }
GBWWRequestTimeFactor >> timeFactor: anObject [

	timeFactor := anObject
]

{ #category : 'accessing' }
GBWWRequestTimeFactor >> transferables [
	^ {  }
]

{ #category : 'accessing' }
GBWWRequestTimeFactor >> transferables: anArray [
	
]
