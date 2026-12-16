Class {
	#name : 'GBTweenAnimation',
	#superclass : 'GBElement',
	#instVars : [
		'parent',
		'fromValue',
		'toValue',
		'applyBlock',
		'transformation',
		'duration',
		'easingBlock',
		'elapsedTime'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Tests-Rendering',
	#package : 'Gamebox-Tests',
	#tag : 'Rendering'
}

{ #category : 'nil' }
GBTweenAnimation >> addedTo: aNode [

	super addedTo: aNode.
	parent := aNode
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> duration: aNumber [ 
	duration := aNumber
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> easing: aFullBlockClosure [ 
	easingBlock := aFullBlockClosure
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> finish [

	parent announcer announce: (GBAnimationFinished new
			 animation: self;
			 yourself).
	parent announcer unsubscribe: self
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> onUpdate: aGBCalculate [

	| rawProgress easedProgress currentValue |
	elapsedTime := elapsedTime + aGBCalculate duration.
	globalThis console log:'yolo'.
	globalThis console log: elapsedTime.
	globalThis console log: duration.
	
	rawProgress := (elapsedTime / duration) min: 1.0.
	globalThis console log: rawProgress.
	easedProgress := easingBlock value: rawProgress.

	currentValue := fromValue + (toValue - fromValue * easedProgress).
	 
	applyBlock ifNotNil: [ applyBlock value: currentValue ].

	rawProgress >= 1.0 ifTrue: [ self finish ]
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> play [

	parent announcer announce: (GBAnimationStarted new
			 animation: self;
			 yourself).
	elapsedTime := 0.
	parent announcer unsubscribe: self.
	parent announcer
		when: GBCalculate
		do: [ :ev | self onUpdate: ev ]
		for: self
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> translationFrom: aPoint to: aPoint2 [

	fromValue := aPoint.
	toValue := aPoint2.
	applyBlock := [ :val | parent position: val ]
]
