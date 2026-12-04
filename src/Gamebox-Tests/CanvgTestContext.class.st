Class {
	#name : 'CanvgTestContext',
	#superclass : 'Object',
	#instVars : [
		'calls',
		'argumentsBySelector'
	],
	#category : 'Gamebox-Tests',
	#package : 'Gamebox-Tests'
}

{ #category : 'accessing' }
CanvgTestContext >> calls [

	^ calls
]

{ #category : 'accessing' }
CanvgTestContext >> argumentsFor: aSelector [

	^ argumentsBySelector at: aSelector ifAbsent: [ #() ]
]

{ #category : 'private' }
CanvgTestContext >> doesNotUnderstand: aMessage [

	calls add: aMessage selector.
	(argumentsBySelector at: aMessage selector ifAbsentPut: [ OrderedCollection new ])
		add: aMessage arguments.
	^ nil
]

{ #category : 'initialization' }
CanvgTestContext >> initialize [

	super initialize.
	calls := OrderedCollection new.
	argumentsBySelector := Dictionary new
]
