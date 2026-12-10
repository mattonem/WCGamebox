"
A GBOrderedAnnouncerTest is a test class for testing the behavior of GBOrderedAnnouncer
"
Class {
	#name : 'GBOrderedAnnouncerTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests-Subscription',
	#package : 'Gamebox-Tests',
	#tag : 'Subscription'
}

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
