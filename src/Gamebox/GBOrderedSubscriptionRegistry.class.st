Class {
	#name : 'GBOrderedSubscriptionRegistry',
	#superclass : 'SubscriptionRegistry',
	#category : 'Gamebox-Subscription',
	#package : 'Gamebox',
	#tag : 'Subscription'
}

{ #category : 'initialization' }
GBOrderedSubscriptionRegistry >> bringFirst: subscriber [

	^ self protected: [ | toBeMoved |
		toBeMoved := subscriptions select: [ :subscription | subscription subscriber == subscriber ].
		toBeMoved do: [ :e | e unregister ].
		subscriptions removeAll: toBeMoved.
		subscriptions addAllFirst: toBeMoved.
		 ]
]

{ #category : 'initialization' }
GBOrderedSubscriptionRegistry >> bringLast: subscriber [

	^ self protected: [ | toBeMoved |
		toBeMoved := subscriptions select: [ :subscription | subscription subscriber == subscriber ].
		toBeMoved do: [ :e | e unregister ].
		subscriptions removeAll: toBeMoved.
		subscriptions addAll: toBeMoved.
		 ]
]

{ #category : 'initialization' }
GBOrderedSubscriptionRegistry >> deliver: anAnnouncement to: subs [

	^ subs do: [ :subscription | subscription deliver: anAnnouncement ]
]

{ #category : 'private' }
GBOrderedSubscriptionRegistry >> deliver: anAnnouncement to: subs startingAt: startIndex [

	self shouldNotImplement
]

{ #category : 'initialization' }
GBOrderedSubscriptionRegistry >> reset [
	"subscriber -> subscriptions"

	subscriptions := OrderedCollection new
]
