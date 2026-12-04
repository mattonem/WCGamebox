Class {
	#name : 'GBClock',
	#superclass : 'GBElement',
	#instVars : [
		'parent',
		'started',
		'lastUpdate',
		'requestedPeriodMs',
		'lastPeriod',
		'timeFactor',
		'timeoutId',
		'startedAt',
		'timeNow',
		'shouldWait'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'as yet unclassified' }
GBClock >> _timeNow [
<javascript:'return performance.now()'>
]

{ #category : 'as yet unclassified' }
GBClock >> addedTo: aNode [
	parent := aNode
]

{ #category : 'as yet unclassified' }
GBClock >> initialize [

	started := false.
	lastUpdate := 0.
	lastPeriod := 1.
	self requestedTps: 60.
	timeFactor := 1.
	timeNow := self _timeNow .
	shouldWait := true
	
]

{ #category : 'as yet unclassified' }
GBClock >> lastPeriod [

	^ lastPeriod
]

{ #category : 'as yet unclassified' }
GBClock >> lastUpdate [
	^ lastUpdate
]

{ #category : 'as yet unclassified' }
GBClock >> loop [

	| dt loopStartTime nextUpdateDue |
	shouldWait ifTrue: [
		^ globalThis setTimeout: [ self loop ] afterMilliseconds: 10 ].
	shouldWait := true.
	loopStartTime := self _timeNow.
	globalThis clearTimeout: timeoutId.
	lastPeriod := loopStartTime - lastUpdate.
	started ifFalse: [ ^ self ].
	self tick.
	nextUpdateDue := lastUpdate + requestedPeriodMs.
	lastUpdate := loopStartTime.
	dt := nextUpdateDue - self _timeNow.

	(dt < 4 and: [ self randomBoolean ])
		ifFalse: [
				timeoutId := globalThis
					             setTimeout: [ self loop ]
					             afterMilliseconds: dt ]
		ifTrue: [ globalThis queueMicrotask: [ self loop ] ]
]

{ #category : 'as yet unclassified' }
GBClock >> randomBoolean [
	<javascript: 'return Math.random() > 0.1'>
	^ (1 to: 10) atRandom = 1
]

{ #category : 'as yet unclassified' }
GBClock >> requestedTps: anInteger [

	requestedPeriodMs := 1 / anInteger * 1000
]

{ #category : 'as yet unclassified' }
GBClock >> start [

	started ifTrue: [ ^ self ].
	shouldWait := false.
	started := true.
	lastUpdate := self _timeNow.
	startedAt := lastUpdate.
	timeNow := self _timeNow.
	self loop
]

{ #category : 'as yet unclassified' }
GBClock >> started [
	^ started
]

{ #category : 'as yet unclassified' }
GBClock >> startedAt [
	^ startedAt
]

{ #category : 'as yet unclassified' }
GBClock >> stop [
	started := false
]

{ #category : 'as yet unclassified' }
GBClock >> tick [

	| dt |
	dt := timeFactor * (self _timeNow - lastUpdate).
	parent announcer announce: (GBTick new
			 duration: dt;
			 clock: self;
			 yourself).
	timeNow := timeNow + dt
]

{ #category : 'as yet unclassified' }
GBClock >> timeFactor: anInteger [
	timeFactor := anInteger 
]

{ #category : 'as yet unclassified' }
GBClock >> timeNow [

 ^ timeNow
]

{ #category : 'as yet unclassified' }
GBClock >> tps [

	^ 1000 / lastPeriod
]

{ #category : 'as yet unclassified' }
GBClock >> waitUntilIsFinished: anOrchestrator [

	anOrchestrator manager onFinishDo: [ shouldWait := false ].
	
]
