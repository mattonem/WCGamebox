Class {
	#name : 'GBCalculate',
	#superclass : 'GBAnnouncementDown',
	#instVars : [
		'duration',
		'clock'
	],
	#category : 'Gamebox-Core-Announcements',
	#package : 'Gamebox-Core',
	#tag : 'Announcements'
}

{ #category : 'as yet unclassified' }
GBCalculate >> clock [

	^ clock
]

{ #category : 'as yet unclassified' }
GBCalculate >> duration [ 
^ duration
]

{ #category : 'as yet unclassified' }
GBCalculate >> duration: aDuration [
 duration := aDuration
]

{ #category : 'as yet unclassified' }
GBCalculate >> withTick: anEvt [
	duration := anEvt duration.
	clock := anEvt clock.
]
