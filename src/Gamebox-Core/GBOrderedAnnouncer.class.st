Class {
	#name : 'GBOrderedAnnouncer',
	#superclass : 'Announcer',
	#category : 'Gamebox-Core-Subscriptions',
	#package : 'Gamebox-Core',
	#tag : 'Subscriptions'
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
