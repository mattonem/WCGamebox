Class {
	#name : 'GBOrderedAnnouncer',
	#superclass : 'Announcer',
	#category : 'Gamebox-Subscription',
	#package : 'Gamebox',
	#tag : 'Subscription'
}

{ #category : 'initialization' }
GBOrderedAnnouncer >> bringFirst: anObject [
	registry bringFirst: anObject
]

{ #category : 'initialization' }
GBOrderedAnnouncer >> bringLast: subscriber [
	registry bringLast: subscriber
]

{ #category : 'initialization' }
GBOrderedAnnouncer >> initialize [
	super initialize.
	registry := GBOrderedSubscriptionRegistryClassIndexed new
]
