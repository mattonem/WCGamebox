"
A GBNodeTest is a test class for testing the behavior of GBNode
"
Class {
	#name : 'GBNodeTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests-Core',
	#package : 'Gamebox-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
GBNodeTest >> testDeleteAllChildrenRemovesElementsAndUnsubscribesFromAnnouncer [ 

	| parent child1 child2 receivedEvents |
	parent := GBNode new.
	child1 := GBNode new.
	child2 := GBNode new.
	receivedEvents := OrderedCollection new.

	parent addElement: child1.
	parent addElement: child2.

	"On abonne les enfants à un événement descendant du parent pour tester la propagation"
	parent announcer
		when: GBAnnouncementDown
		do: [ :evt | receivedEvents add: child1 ]
		for: child1.
		
	parent announcer
		when: GBAnnouncementDown
		do: [ :evt | receivedEvents add: child2 ]
		for: child2.

	"Action : suppression de tous les enfants"
	parent deleteAllChildren.

	"1. Vérification que la collection d'enfants du parent est vide"
	self assert: parent children isEmpty.

	"2. Vérification que les enfants sont bien désabonnés de l'announcer du parent"
	self deny: (parent announcer hasSubscriber: child1).
	self deny: (parent announcer hasSubscriber: child2).

	"3. Vérification fonctionnelle : une annonce sur le parent ne doit plus déclencher d'action"
	parent announcer announce: GBAnnouncementDown new.
	self assert: receivedEvents isEmpty

]
