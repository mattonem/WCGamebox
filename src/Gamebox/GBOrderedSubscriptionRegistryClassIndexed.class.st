Class {
	#name : 'GBOrederedSubscriptionRegistryClassIndexed',
	#superclass : 'SubscriptionRegistry',
	#instVars : [
		'subscriptionsByClass',
		'subscriptionsBySubscriber',
		'minOrder',
		'maxOrder'
	],
	#category : 'Gamebox-Subscription',
	#package : 'Gamebox',
	#tag : 'Subscription'
}

{ #category : 'adding' }
GBOrederedSubscriptionRegistryClassIndexed >> add: subscription [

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
GBOrederedSubscriptionRegistryClassIndexed >> bringFirst: subscriber [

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
GBOrederedSubscriptionRegistryClassIndexed >> bringLast: subscriber [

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
GBOrederedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement [

	| interestedSubscriptions |
	interestedSubscriptions := self subscriptionsHandling: anAnnouncement.
	interestedSubscriptions isEmpty ifTrue: [ ^ self ].
	self deliver: anAnnouncement to: interestedSubscriptions
]

{ #category : 'private' }
GBOrederedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement to: subs [

	^ subs do: [ :subscription | subscription deliver: anAnnouncement ]
]

{ #category : 'private' }
GBOrederedSubscriptionRegistryClassIndexed >> deliver: anAnnouncement to: subs startingAt: startIndex [

	self shouldNotImplement
]

{ #category : 'testing' }
GBOrederedSubscriptionRegistryClassIndexed >> isEmpty [

	^ subscriptionsByClass isEmpty
]

{ #category : 'accessing' }
GBOrederedSubscriptionRegistryClassIndexed >> numberOfSubscriptions [

	^ self protected: [
		subscriptionsByClass inject: 0 into: [ :sum :entries | sum + entries size ] ]
]

{ #category : 'removing' }
GBOrederedSubscriptionRegistryClassIndexed >> remove: subscription [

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
GBOrederedSubscriptionRegistryClassIndexed >> removeSubscriber: subscriber [

	^ self protected: [
		| subscriberEntries |
		subscriberEntries := subscriptionsBySubscriber removeKey: subscriber ifAbsent: [ ^ self ].
		subscriberEntries do: [ :entry |
			(subscriptionsByClass at: entry value announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classEntries |
				classEntries remove: entry ifAbsent: [ ].
				classEntries ifEmpty: [ subscriptionsByClass removeKey: entry value announcementClass ifAbsent: [ ] ] ] ] ]
]

{ #category : 'initialization' }
GBOrederedSubscriptionRegistryClassIndexed >> reset [

	super reset.
	subscriptionsByClass := IdentityDictionary new.
	subscriptionsBySubscriber := IdentityDictionary new.
	minOrder := 0.
	maxOrder := 0
]

{ #category : 'accessing' }
GBOrederedSubscriptionRegistryClassIndexed >> subscriptionsHandling: anAnnouncement [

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