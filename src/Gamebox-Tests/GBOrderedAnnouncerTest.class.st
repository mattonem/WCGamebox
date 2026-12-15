"
A GBOrderedAnnouncerTest is a test class for testing the behavior of GBOrderedAnnouncer
"
Class {
	#name : 'GBOrderedAnnouncerTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests-Subscriptions',
	#package : 'Gamebox-Tests',
	#tag : 'Subscriptions'
}

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testAddAfterReorderPreservesOrder [

	| ann order |
	ann := GBOrderedAnnouncer new.
	order := OrderedCollection new.
	
	ann when: Announcement do: [ order add: 1 ] for: 1.
	ann when: Announcement do: [ order add: 2 ] for: 2.
	ann bringFirst: 2.
	
	"Un nouvel abonné ajouté après réorganisation doit se placer à la fin"
	ann when: Announcement do: [ order add: 3 ] for: 3.
	
	ann announce: Announcement new.
	self assert: order asArray equals: #(2 1 3)
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testAddSubscription [

	| ann order |
	ann := GBOrderedAnnouncer new.
	order := OrderedCollection new.
	
	ann when: Announcement do: [ order add: 1 ] for: 1.
	ann when: Announcement do: [ order add: 2 ] for: 2.
	ann when: Announcement do: [ order add: 3 ] for: 3.
	
	ann announce: Announcement new.
	self assert: order asArray equals: #(1 2 3)
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testOrderRemains [

	| ann something |
	ann := GBOrderedAnnouncer new.
	something := 0.
	ann when: Announcement do: [ something := 1 ] for: 1.
	ann when: Announcement do: [ something := 2 ] for: 2.
	ann announce: Announcement new.
	self assert: something equals: 2
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testTriggerFirst [

	| ann something |
	ann := GBOrderedAnnouncer new.
	something := 0.
	ann when: Announcement do: [ something := 1 ] for: 1.
	ann when: Announcement do: [ something := 2 ] for: 2.
	ann bringFirst: 2.
	ann announce: Announcement new.
	self assert: something equals: 1
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testTriggerLast [

	| ann something |
	ann := GBOrderedAnnouncer new.
	something := 0.
	ann when: Announcement do: [ something := 1 ] for: 1.
	ann when: Announcement do: [ something := 2 ] for: 2.
	ann bringLast: 1.
	ann announce: Announcement new.
	self assert: something equals: 1
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testUnsubscribeAllForSameSubscriber [

	| ann order |
	ann := GBOrderedAnnouncer new.
	order := OrderedCollection new.
	
	ann when: Announcement do: [ order add: '1-a' ] for: 1.
	ann when: Announcement do: [ order add: '2' ] for: 2.
	ann when: Announcement do: [ order add: '1-b' ] for: 1.
	
	ann unsubscribe: 1.
	
	ann announce: Announcement new.
	self assert: order asArray equals: #('2')
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testUnsubscribeNonExistentSubscriberDoesNotFail [

	| ann order |
	ann := GBOrderedAnnouncer new.
	order := OrderedCollection new.
	
	ann when: Announcement do: [ order add: 1 ] for: 1.
	
	"Ne doit pas lever d'erreur si l'abonné n'existe pas"
	self shouldnt: [ ann unsubscribe: 999 ] raise: Error.
	
	ann announce: Announcement new.
	self assert: order asArray equals: #(1)
]

{ #category : 'tests' }
GBOrderedAnnouncerTest >> testUnsubscribeRemovesSubscriber [

	| ann order |
	ann := GBOrderedAnnouncer new.
	order := OrderedCollection new.
	
	ann when: Announcement do: [ order add: 1 ] for: 1.
	ann when: Announcement do: [ order add: 2 ] for: 2.
	ann when: Announcement do: [ order add: 3 ] for: 3.
	
	ann unsubscribe: 2.
	
	ann announce: Announcement new.
	self assert: order asArray equals: #(1 3)
]
