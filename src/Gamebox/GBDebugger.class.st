Class {
	#name : 'GBDebugger',
	#superclass : 'GBNode',
	#instVars : [
		'debugText',
		'lastPeriods',
		'lastUpdate',
		'i'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'adding' }
GBDebugger >> addedTo: anElement [

	super addedTo: anElement.
	anElement announcer
		when: GBCalculate
		do: [
				| dt sum newUpdateTime |
				newUpdateTime := globalThis performance now.
				dt := newUpdateTime - lastUpdate.
				lastUpdate := newUpdateTime.
				lastPeriods at: (i % 10) put: dt.
				i := i + 1.
				sum := 0.
				lastPeriods do: [ :i | sum := sum + i ].

				sum = 0 ifFalse: [
					debugText text: 'TPS: ' , (10000 / sum) asInteger ] ]
		for: self
]

{ #category : 'adding' }
GBDebugger >> debugFactory [

	| node |
	node := GBDrawingTranslation new position: 0 @ 48.
	debugText := GBText new.
	node addElement: debugText.
	^ node
]

{ #category : 'adding' }
GBDebugger >> initialize [

	super initialize.
	self addElement: self debugFactory.
	lastUpdate := globalThis performance now.
	i := 0.
	lastPeriods := { 0. 0. 0. 0. 0. 0. 0. 0. 0. 0 }
]
