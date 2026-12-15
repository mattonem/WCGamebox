Class {
	#name : 'GBAnimation',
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
	#category : 'Gamebox-Tests-Rendering',
	#package : 'Gamebox-Tests',
	#tag : 'Rendering'
}

{ #category : 'as yet unclassified' }
GBAnimation >> addedTo: aNode [

	super addedTo: aNode.
	parent := aNode
]

{ #category : 'as yet unclassified' }
GBAnimation >> duration: aNumber [ 
	duration := aNumber
]

{ #category : 'as yet unclassified' }
GBAnimation >> easing: aFullBlockClosure [ 
	easingBlock := aFullBlockClosure
]

{ #category : 'as yet unclassified' }
GBAnimation >> finish [

	parent announcer announce: (GBAnimationFinished new
			 animation: self;
			 yourself).
	parent announcer unsubscribe: self
]

{ #category : 'as yet unclassified' }
GBAnimation >> onUpdate: aGBCalculate [ 
	| rawProgress easedProgress currentValue |

	elapsedTime := elapsedTime + aGBCalculate duration.
	rawProgress := duration <= 0
		               ifTrue: [ 1.0 ]
		               ifFalse: [ (elapsedTime / duration) min: 1.0 max: 0.0 ].
	easedProgress := easingBlock value: rawProgress.

	currentValue := fromValue + ((toValue - fromValue) * easedProgress).
	applyBlock ifNotNil: [ applyBlock value: currentValue ].

	rawProgress >= 1.0 ifTrue: [ self finish ]
]

{ #category : 'as yet unclassified' }
GBAnimation >> play [

	parent announcer announce: (GBAnimationStarted new
			 animation: self;
			 yourself).
	elapsedTime := 0.
	parent announcer
		when: GBCalculate
		do: [ self onUpdate: GBCalculate ]
		for: self
]

{ #category : 'as yet unclassified' }
GBAnimation >> translationFrom: aPoint to: aPoint2 [

	fromValue := aPoint.
	toValue := aPoint2.
	applyBlock := [ :val | parent position: val ]
]
