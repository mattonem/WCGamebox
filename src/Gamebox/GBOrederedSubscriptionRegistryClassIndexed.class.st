Class {
	#name : 'GBOrederedSubscriptionRegistryClassIndexed',
	#superclass : 'SubscriptionRegistry',
	#instVars : [
		'subscriptionsByClass',
		'subscriptionsBySubscriber'
	],
	#category : 'Gamebox-Subscription',
	#package : 'Gamebox',
	#tag : 'Subscription'
}

{ #category : 'adding' }
GBOrederedSubscriptionRegistryClassIndexed >> add: subscription [

	^ self protected: [
		(subscriptionsByClass
			at: subscription announcementClass
			ifAbsentPut: [ OrderedCollection new ]) add: subscription.
		(subscriptionsBySubscriber
			at: subscription subscriber
			ifAbsentPut: [ OrderedCollection new ]) add: subscription.
		subscription ]
]

{ #category : 'ordering' }
GBOrederedSubscriptionRegistryClassIndexed >> bringFirst: subscriber [

	^ self protected: [
		| subscriberSubs |
		subscriberSubs := subscriptionsBySubscriber at: subscriber ifAbsent: [ ^ self ].
		subscriberSubs do: [ :sub |
			(subscriptionsByClass at: sub announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classSubs |
				classSubs
					remove: sub ifAbsent: [ ];
					addFirst: sub ] ] ]
]

{ #category : 'ordering' }
GBOrederedSubscriptionRegistryClassIndexed >> bringLast: subscriber [

	^ self protected: [
		| subscriberSubs |
		subscriberSubs := subscriptionsBySubscriber at: subscriber ifAbsent: [ ^ self ].
		subscriberSubs do: [ :sub |
			(subscriptionsByClass at: sub announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classSubs |
				classSubs
					remove: sub ifAbsent: [ ];
					addLast: sub ] ] ]
]

{ #category : 'removing' }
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
		subscriptionsByClass inject: 0 into: [ :sum :subs | sum + subs size ] ]
]

{ #category : 'removing' }
GBOrederedSubscriptionRegistryClassIndexed >> remove: subscription [

	^ self protected: [
		(subscriptionsByClass at: subscription announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classSubs |
			classSubs remove: subscription ifAbsent: [ ].
			classSubs ifEmpty: [ subscriptionsByClass removeKey: subscription announcementClass ifAbsent: [ ] ] ].
		(subscriptionsBySubscriber at: subscription subscriber ifAbsent: [ nil ]) ifNotNil: [ :subSubs |
			subSubs remove: subscription ifAbsent: [ ].
			subSubs ifEmpty: [ subscriptionsBySubscriber removeKey: subscription subscriber ifAbsent: [ ] ] ].
		subscription ]
]

{ #category : 'removing' }
GBOrederedSubscriptionRegistryClassIndexed >> removeSubscriber: subscriber [

	^ self protected: [
		| subscriberSubs |
		subscriberSubs := subscriptionsBySubscriber removeKey: subscriber ifAbsent: [ ^ self ].
		subscriberSubs do: [ :sub |
			(subscriptionsByClass at: sub announcementClass ifAbsent: [ nil ]) ifNotNil: [ :classSubs |
				classSubs remove: sub ifAbsent: [ ].
				classSubs ifEmpty: [ subscriptionsByClass removeKey: sub announcementClass ifAbsent: [ ] ] ] ] ]
]

{ #category : 'initialization' }
GBOrederedSubscriptionRegistryClassIndexed >> reset [

	subscriptionsByClass := IdentityDictionary new.
	subscriptionsBySubscriber := IdentityDictionary new
]

{ #category : 'accessing' }
GBOrederedSubscriptionRegistryClassIndexed >> subscriptionsHandling: anAnnouncement [

	^ self protected: [
		| result currentClass |
		result := OrderedCollection new.
		currentClass := anAnnouncement class.
		[ currentClass notNil and: [ currentClass includesBehavior: Announcement ] ] whileTrue: [
			(subscriptionsByClass at: currentClass ifAbsent: [ nil ]) ifNotNil: [ :subs |
				result addAll: subs ].
			currentClass := currentClass superclass ].
		"Prise en charge éventuelle des AnnouncementSet enregistrés comme clé"
		subscriptionsByClass keysAndValuesDo: [ :key :subs |
			(key isBehavior not and: [ key handlesAnnouncement: anAnnouncement ]) ifTrue: [
				result addAll: subs ] ].
		result ]
]
