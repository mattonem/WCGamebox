Class {
	#name : 'GBTaskSequenceManager',
	#superclass : 'Object',
	#instVars : [
		'sequence',
		'inBetweenDo',
		'index',
		'bus',
		'progressEvent',
		'taskFinished'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'adding' }
GBTaskSequenceManager >> addEventListener: event block: aBlock [
	<javascript: 'globalThis.addEventListener(event, aBlock)'>

]

{ #category : 'accessing' }
GBTaskSequenceManager >> do [

	index = 1 ifFalse: [ ^ self ].
	globalThis dispatchEvent: progressEvent
]

{ #category : 'accessing' }
GBTaskSequenceManager >> doNext [

	index > sequence size ifTrue: [
		index := 1.
		globalThis dispatchEvent: taskFinished.
		^ self ].
	(sequence at: index) value.
	index := index + 1.
	inBetweenDo value.
	globalThis 
		setTimeout: [ globalThis dispatchEvent: progressEvent ]
		in: 0
]

{ #category : 'accessing' }
GBTaskSequenceManager >> inBetweenDo [

	^ inBetweenDo
]

{ #category : 'accessing' }
GBTaskSequenceManager >> inBetweenDo: anObject [

	inBetweenDo := anObject
]

{ #category : 'accessing' }
GBTaskSequenceManager >> initialize [

	super initialize.
	index := 1.
	
	globalThis addEventListener: 'progressEvent' block: [ self doNext ].
	inBetweenDo := [  ].
	progressEvent := (Event new: 'progressEvent'). 
	taskFinished := (Event new: 'tasksFinished').
]

{ #category : 'accessing' }
GBTaskSequenceManager >> onFinishDo: aBlock [

	globalThis addEventListener: 'tasksFinished' block: aBlock
]

{ #category : 'accessing' }
GBTaskSequenceManager >> sequence [

	^ sequence
]

{ #category : 'accessing' }
GBTaskSequenceManager >> sequence: anObject [

	sequence := anObject
]

{ #category : 'accessing' }
GBTaskSequenceManager >> syncDo [

	index = 1 ifFalse: [ ^ self ].
	sequence do: [ :e | e value ].
	globalThis dispatchEvent: taskFinished.
]
