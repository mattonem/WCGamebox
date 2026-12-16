Class {
	#name : 'GBWWRequestTimeFactor',
	#superclass : 'Announcement',
	#traits : 'WWTranferableAnnouncement',
	#classTraits : 'WWTranferableAnnouncement classTrait',
	#instVars : [
		'value',
		'timeFactor'
	],
	#category : 'Gamebox-Web-Workers',
	#package : 'Gamebox-Web',
	#tag : 'Workers'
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
