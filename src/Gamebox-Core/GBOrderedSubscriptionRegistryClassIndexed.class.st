Class {
	#name : 'GBOrderedSubscriptionRegistryClassIndexed',
	#superclass : 'SubscriptionRegistry',
	#instVars : [
		'subscriptionsByClass',
		'subscriptionsBySubscriber',
		'minOrder',
		'maxOrder'
	],
	#category : 'Gamebox-Core-Subscriptions',
	#package : 'Gamebox-Core',
	#tag : 'Subscriptions'
}

{ #category : 'adding' }
GBOrderedSubscriptionRegistryClassIndexed >> add: subscription [

	^ self protected: [
		| entry |
		maxOrder := maxOrder + 1.
		entry := maxOrder -> subscription.
		(subscriptionsByClass
			at: subscription announcementClass
			ifAbsentPut: [ OrderedCollection new ]) add: entry.
		(subscriptionsBySubscriber
			at: subscription subscriber
			ifAbsentPut: [ OrderedCollection new ]) add: entry.
		subscription ]
]

{ #category : 'ordering' }
GBOrderedSubscriptionRegistryClassIndexed >> bringFirst: subscriber [

	^ self protected: [
		| subscriberEntries |
		subscriberEntries := subscriptionsBySubscriber at: subscriber ifAbsent: [ ^ self ].
		"On parcourt en sens inverse pour conserver l'ordre relatif des souscriptions de ce subscriber"
		subscriberEntries reverseDo: [ :entry |
			minOrder := minOrder - 1.
			entry key: minOrder.
			(subscriptionsByClass at: entry value announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classEntries |
				classEntries
					remove: entry ifAbsent: [ ];
					addFirst: entry ] ] ]
]

{ #category : 'ordering' }
GBOrderedSubscriptionRegistryClassIndexed >> bringLast: subscriber [

	^ self protected: [
		| subscriberEntries |
		subscriberEntries := subscriptionsBySubscriber at: subscriber ifAbsent: [ ^ self ].
		subscriberEntries do: [ :entry |
			maxOrder := maxOrder + 1.
			entry key: maxOrder.
			(subscriptionsByClass at: entry value announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classEntries |
				classEntries
					remove: entry ifAbsent: [ ];
					addLast: entry ] ] ]
]

{ #category : 'announcing' }
GBOrderedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement [

	| interestedSubscriptions |
	interestedSubscriptions := self subscriptionsHandling: anAnnouncement.
	interestedSubscriptions isEmpty ifTrue: [ ^ self ].
	self deliver: anAnnouncement to: interestedSubscriptions
]

{ #category : 'private' }
GBOrderedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement to: subs [

	^ subs do: [ :subscription | subscription deliver: anAnnouncement ]
]

{ #category : 'private' }
GBOrderedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement to: subs startingAt: startIndex [

	self shouldNotImplement
]

{ #category : 'testing' }
GBOrderedSubscriptionRegistryClassIndexed >> isEmpty [

	^ subscriptionsByClass isEmpty
]

{ #category : 'accessing' }
GBOrderedSubscriptionRegistryClassIndexed >> numberOfSubscriptions [

	^ self protected: [
		subscriptionsByClass inject: 0 into: [ :sum :entries | sum + entries size ] ]
]

{ #category : 'removing' }
GBOrderedSubscriptionRegistryClassIndexed >> remove: subscription [

	^ self protected: [
		(subscriptionsByClass at: subscription announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classEntries |
			classEntries removeAllSuchThat: [ :entry | entry value == subscription ].
			classEntries ifEmpty: [ subscriptionsByClass removeKey: subscription announcementClass ifAbsent: [ ] ] ].
		(subscriptionsBySubscriber at: subscription subscriber ifAbsent: [ nil ]) ifNotNil: [ :subEntries |
			subEntries removeAllSuchThat: [ :entry | entry value == subscription ].
			subEntries ifEmpty: [ subscriptionsBySubscriber removeKey: subscription subscriber ifAbsent: [ ] ] ].
		subscription ]
]

{ #category : 'removing' }
GBOrderedSubscriptionRegistryClassIndexed >> removeSubscriber: subscriber [

	^ self protected: [
		| subscriberEntries |
		subscriberEntries := subscriptionsBySubscriber removeKey: subscriber ifAbsent: [ ^ self ].
		subscriberEntries do: [ :entry |
			(subscriptionsByClass at: entry value announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classEntries |
				classEntries remove: entry ifAbsent: [ ].
				classEntries ifEmpty: [ subscriptionsByClass removeKey: entry value announcementClass ifAbsent: [ ] ] ] ] ]
]

{ #category : 'initialization' }
GBOrderedSubscriptionRegistryClassIndexed >> reset [

	subscriptionsByClass := IdentityDictionary new.
	subscriptionsBySubscriber := IdentityDictionary new.
	minOrder := 0.
	maxOrder := 0
]

{ #category : 'accessing' }
GBOrderedSubscriptionRegistryClassIndexed >> subscriptionsHandling: anAnnouncement [

	^ self protected: [
		| matchedEntries currentClass |
		matchedEntries := OrderedCollection new.
		currentClass := anAnnouncement class.
		[ currentClass notNil and: [ currentClass includesBehavior: Announcement ] ] whileTrue: [
			(subscriptionsByClass at: currentClass ifAbsent: [ nil ]) ifNotNil: [ :entries |
				matchedEntries addAll: entries ].
			currentClass := currentClass superclass ].
		subscriptionsByClass keysAndValuesDo: [ :key :entries |
			(key isBehavior not and: [ key handlesAnnouncement: anAnnouncement ]) ifTrue: [
				matchedEntries addAll: entries ] ].
		matchedEntries sort: [ :a :b | a key < b key ].
		matchedEntries collect: [ :entry | entry value ] ]
]

{ #category : 'removing' }
GBOrderedSubscriptionRegistryClassIndexed >> subscriptionsOf: aSubscriber do: aBlock [ 

	| subscriberSubscriptions |
	subscriberSubscriptions := self protected: [
		(subscriptionsBySubscriber at: aSubscriber ifAbsent: [ ^ self ])
			collect: [ :entry | entry value ] ].
	subscriberSubscriptions do: aBlock

]
