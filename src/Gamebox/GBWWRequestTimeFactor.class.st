Class {
	#name : 'GBWWRequestTimeFactor',
	#superclass : 'Announcement',
	#traits : 'WWTranferableAnnouncement',
	#classTraits : 'WWTranferableAnnouncement classTrait',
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
