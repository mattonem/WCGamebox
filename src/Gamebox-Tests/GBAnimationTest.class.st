Class {
	#name : 'GBAnimationTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests-Rendering',
	#package : 'Gamebox-Tests',
	#tag : 'Rendering'
}

{ #category : 'tests' }
GBAnimationTest >> testTranslationQuadInAndEvents [
	| ref anim startedCount finishedCount |
	ref := GBDrawingTranslation new.
	startedCount := 0.
	finishedCount := 0.

	anim := GBTweenAnimation new
		        translationFrom: 0 @ 0 to: 100 @ 200;
		        duration: 1.0;
		        easing: GBEasing quadIn;
		        yourself.

	ref announcer
		when: GBAnimationStarted do: [ :evt | startedCount := startedCount + 1 ] for: self;
		when: GBAnimationFinished do: [ :evt | finishedCount := finishedCount + 1 ] for: self.

	ref addElement: anim.
	anim play.

	self assert: startedCount equals: 1.
	self assert: finishedCount equals: 0.

	"À mi-parcours (t = 0.5), quadIn donne 0.25"
	anim onUpdate: (GBCalculate new duration: 0.5).
	
	self assert: ref position equals: 25.0 @ 50.0.
	self assert: finishedCount equals: 0. 

	"À la fin (t = 1.0)"
	anim onUpdate: (GBCalculate new duration: 0.5).
	self assert: ref position equals: 100.0 @ 200.0.
	self assert: finishedCount equals: 1
]
