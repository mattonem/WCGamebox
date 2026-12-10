Class {
	#name : 'GBOrderedSubscriptionRegistryClassIndexedTest',
	#superclass : 'TestCase',
	#instVars : [
		'announcer',
		'registry',
		'log'
	],
	#category : 'Gamebox-Tests',
	#package : 'Gamebox',
	#tag : 'Tests'
}

{ #category : 'running' }
GBOrderedSubscriptionRegistryClassIndexedTest >> setUp [

	super setUp.
	registry := GBOrderedSubscriptionRegistryClassIndexed new.
	announcer := Announcer new.
	announcer instVarNamed: #registry put: registry.
	log := OrderedCollection new
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testAnnouncementSet [

	| sub |
	sub := Object new.
	announcer 
		when: GBTestAnnouncementA , GBTestAnnouncementB
		do: [ :ann | log add: ann class ]
		for: sub.

	announcer announce: GBTestAnnouncementA new.
	announcer announce: GBTestAnnouncementB new.

	self assert: log asArray equals: { GBTestAnnouncementA . GBTestAnnouncementB }
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testBringFirst [

	| sub1 sub2 sub3 |
	sub1 := Object new.
	sub2 := Object new.
	sub3 := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #sub1 ] for: sub1.
	announcer when: GBTestAnnouncementA do: [ log add: #sub2 ] for: sub2.
	announcer when: GBTestAnnouncementA do: [ log add: #sub3 ] for: sub3.

	registry bringFirst: sub3.
	announcer announce: GBTestAnnouncementA new.

	self assert: log asArray equals: #( #sub3 #sub1 #sub2 )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testBringFirstWithMultipleSubscriptionsForSameSubscriber [

	| sub1 sub2 |
	sub1 := Object new.
	sub2 := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #sub1A ] for: sub1.
	announcer when: GBTestAnnouncementA do: [ log add: #sub2A ] for: sub2.
	announcer when: GBTestAnnouncementB do: [ log add: #sub1B ] for: sub1.
	announcer when: GBTestAnnouncementB do: [ log add: #sub2B ] for: sub2.

	registry bringFirst: sub2.

	announcer announce: GBTestAnnouncementA new.
	announcer announce: GBTestAnnouncementB new.

	self assert: log asArray equals: #( #sub2A #sub1A #sub2B #sub1B )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testBringLast [

	| sub1 sub2 sub3 |
	sub1 := Object new.
	sub2 := Object new.
	sub3 := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #sub1 ] for: sub1.
	announcer when: GBTestAnnouncementA do: [ log add: #sub2 ] for: sub2.
	announcer when: GBTestAnnouncementA do: [ log add: #sub3 ] for: sub3.

	registry bringLast: sub1.
	announcer announce: GBTestAnnouncementA new.

	self assert: log asArray equals: #( #sub2 #sub3 #sub1 )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testBringUnknownSubscriberDoesNothing [

	| sub1 unknown |
	sub1 := Object new.
	unknown := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #sub1 ] for: sub1.
	registry bringFirst: unknown.
	registry bringLast: unknown.
	announcer announce: GBTestAnnouncementA new.

	self assert: log asArray equals: #( #sub1 )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testDeliveryPreservesRegistrationOrder [

	| sub1 sub2 sub3 |
	sub1 := Object new.
	sub2 := Object new.
	sub3 := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #first ] for: sub1.
	announcer when: GBTestAnnouncementA do: [ log add: #second ] for: sub2.
	announcer when: GBTestAnnouncementA do: [ log add: #third ] for: sub3.

	announcer announce: GBTestAnnouncementA new.

	self assert: log asArray equals: #( #first #second #third )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testInheritanceDispatch [

	| subParent subChild subUnrelated | 
	subParent := Object new.
	subChild := Object new.
	subUnrelated := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #parent ] for: subParent.
	announcer when: GBTestSubAnnouncementA do: [ log add: #child ] for: subChild.
	announcer when: GBTestAnnouncementB do: [ log add: #unrelated ] for: subUnrelated.

	announcer announce: GBTestSubAnnouncementA new.

	self assert: log asArray equals: #( #child #parent )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testRemoveSubscriberCleansBothIndexes [

	| sub1 sub2 |
	sub1 := Object new.
	sub2 := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #sub1A ] for: sub1.
	announcer when: GBTestAnnouncementB do: [ log add: #sub1B ] for: sub1.
	announcer when: GBTestAnnouncementA do: [ log add: #sub2A ] for: sub2.

	self assert: registry numberOfSubscriptions equals: 3.

	registry removeSubscriber: sub1.

	self assert: registry numberOfSubscriptions equals: 1.
	announcer announce: GBTestAnnouncementA new.
	announcer announce: GBTestAnnouncementB new.

	self assert: log asArray equals: #( #sub2A )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testRemoveSubscription [

	| sub subscription |
	sub := Object new.
	subscription := announcer when: GBTestAnnouncementA do: [ log add: #hit ] for: sub.

	self deny: registry isEmpty.
	self assert: registry numberOfSubscriptions equals: 1.

	registry remove: subscription.

	self assert: registry isEmpty.
	self assert: registry numberOfSubscriptions equals: 0.

	announcer announce: GBTestAnnouncementA new.
	self assert: log isEmpty
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testReset [

	| sub |
	sub := Object new.
	announcer when: GBTestAnnouncementA do: [ log add: #hit ] for: sub.

	registry reset.

	self assert: registry isEmpty.
	self assert: registry numberOfSubscriptions equals: 0.
	announcer announce: GBTestAnnouncementA new.
	self assert: log isEmpty
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testInheritanceDispatch [

	| subParent subChild subUnrelated |
	subParent := Object new.
	subChild := Object new.
	subUnrelated := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #parent ] for: subParent.
	announcer when: GBTestSubAnnouncementA do: [ log add: #child ] for: subChild.
	announcer when: GBTestAnnouncementB do: [ log add: #unrelated ] for: subUnrelated.

	announcer announce: GBTestSubAnnouncementA new.

	"L'ordre d'inscription (#parent puis #child) doit être conservé malgré l'héritage"
	self assert: log asArray equals: #( #parent #child )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testInheritanceOrderPreservedAcrossClasses [

	| subChildFirst subParentSecond subChildThird |
	subChildFirst := Object new.
	subParentSecond := Object new.
	subChildThird := Object new.

	announcer when: GBTestSubAnnouncementA do: [ log add: #child1 ] for: subChildFirst.
	announcer when: GBTestAnnouncementA do: [ log add: #parent2 ] for: subParentSecond.
	announcer when: GBTestSubAnnouncementA do: [ log add: #child3 ] for: subChildThird.

	announcer announce: GBTestSubAnnouncementA new.

	self assert: log asArray equals: #( #child1 #parent2 #child3 )
]

{ #category : 'tests' }
GBOrderedSubscriptionRegistryClassIndexedTest >> testBringFirstAndLastAcrossInheritanceHierarchy [

	| subParent subChild |
	subParent := Object new.
	subChild := Object new.

	announcer when: GBTestAnnouncementA do: [ log add: #parent ] for: subParent.
	announcer when: GBTestSubAnnouncementA do: [ log add: #child ] for: subChild.

	"subChild (abonné à la sous-classe) passe devant subParent (abonné à la super-classe)"
	registry bringFirst: subChild.
	announcer announce: GBTestSubAnnouncementA new.
	self assert: log asArray equals: #( #child #parent ).

	"subChild repasse derrière subParent"
	log removeAll.
	registry bringLast: subChild.
	announcer announce: GBTestSubAnnouncementA new.
	self assert: log asArray equals: #( #parent #child )
]