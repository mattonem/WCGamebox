Class {
	#name : 'GBTaskSequenceManager',
	#superclass : 'Object',
	#instVars : [
		'sequence',
		'inBetweenDo',
		'index',
		'bus',
		'taskFinished',
		'isRunning',
		'isPaused',
		'taskOnGoing',
		'onFinish'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Core-Scheduling',
	#package : 'Gamebox-Core',
	#tag : 'Scheduling'
}

{ #category : 'accessing' }
GBTaskSequenceManager >> do [

	index = 1 ifFalse: [ ^ self ].
	self processNextTask .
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
	isRunning := false.
	taskOnGoing := false.
	inBetweenDo := [  ].
	onFinish := [  ].
]

{ #category : 'accessing' }
GBTaskSequenceManager >> onFinishDo: aBlock [

	onFinish := aBlock
]

{ #category : 'accessing' }
GBTaskSequenceManager >> postTask: aBlock [

	globalThis scheduler
		postTask: aBlock
		priority: { (#priority -> 'background') } asJsObject
]

{ #category : 'accessing' }
GBTaskSequenceManager >> postTask: aBlock priority: aPriority [

	globalThis scheduler postTask: aBlock priority: aPriority
]

{ #category : 'accessing' }
GBTaskSequenceManager >> processNextTask [

	index > sequence size ifTrue: [
			index := 1.
			onFinish value.
			^ self ].

	self
		postTask: [
				| aTask |
				aTask := sequence at: index.
				index := index + 1.
				aTask value.
				inBetweenDo value.
				self processNextTask ]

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
	sequence do: [ :e | e value ] separatedBy: inBetweenDo.
	onFinish value.
	
]
