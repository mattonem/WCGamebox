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
	#category : 'Gamebox-Rendering-Animation',
	#package : 'Gamebox-Rendering',
	#tag : 'Animation'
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
	rawProgress := (elapsedTime / duration) min: 1.0.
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
GBTweenAnimation >> rotation: anAngle to: anotherAngle [

	fromValue := anAngle.
	toValue := anotherAngle.
	applyBlock := [ :val | parent angle: val ]
]

{ #category : 'as yet unclassified' }
GBTweenAnimation >> translationFrom: aPoint to: aPoint2 [

	fromValue := aPoint.
	toValue := aPoint2.
	applyBlock := [ :val | parent position: val ]
]
