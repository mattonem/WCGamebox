Class {
	#name : 'GBDebugger',
	#superclass : 'GBNode',
	#instVars : [
		'debugText',
		'lastPeriods',
		'lastUpdate',
		'i',
		'lastFrameUpdate',
		'lastFramePeriods',
		'j',
		'debugText2'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Rendering-Debugging',
	#package : 'Gamebox-Rendering',
	#tag : 'Debugging'
}

{ #category : 'adding' }
GBDebugger >> addedTo: anElement [

	super addedTo: anElement.
	anElement announcer
		when: GBFullDrawingNow
		do: [
				| dt sum newUpdateTime |
				newUpdateTime := globalThis performance now.
				dt := newUpdateTime - lastFrameUpdate.
				lastFrameUpdate := newUpdateTime.
				lastFramePeriods at: j % 10 put: dt.
				j := j + 1.
				sum := 0.
				lastFramePeriods do: [ :i | sum := sum + i ].

				sum = 0 ifFalse: [
					debugText2 text: 'FPS: ' , (10000 / sum) asInteger ] ]
		for: self.
	anElement announcer
		when: GBCalculate
		do: [
				| dt sum newUpdateTime |
				newUpdateTime := globalThis performance now.
				dt := newUpdateTime - lastUpdate.
				lastUpdate := newUpdateTime.
				lastPeriods at: i % 10 put: dt.
				i := i + 1.
				sum := 0.
				lastPeriods do: [ :i | sum := sum + i ].

				sum = 0 ifFalse: [
					debugText text: 'TPS: ' , (10000 / sum) asInteger ] ]
		for: self
]

{ #category : 'adding' }
GBDebugger >> debugFactory [

	| node root|
	root := GBNode new. 
	node := GBDrawingTranslation new position: 0 @ 48.
	debugText := GBText new.
	node addElement: debugText.
	root addElement: node.
	
	node := GBDrawingTranslation new position: 0 @ 100.
	debugText2 := GBText new.
	node addElement: debugText2.
	root addElement: node.
	
	
	^ root
]

{ #category : 'adding' }
GBDebugger >> initialize [

	super initialize.
	self addElement: self debugFactory.
	lastUpdate := globalThis performance now.
	i := 0.
	lastPeriods := { 0. 0. 0. 0. 0. 0. 0. 0. 0. 0 }.
	lastFrameUpdate := globalThis performance now.
	lastFramePeriods := { 0. 0. 0. 0. 0. 0. 0. 0. 0. 0 }.
	j := 0
]
