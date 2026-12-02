Class {
	#name : 'CanvgTestContext',
	#superclass : 'Object',
	#instVars : [
		'calls'
	],
	#category : 'Gamebox-Tests',
	#package : 'Gamebox-Tests'
}

{ #category : 'accessing' }
CanvgTestContext >> calls [

	^ calls
]

{ #category : 'private' }
CanvgTestContext >> doesNotUnderstand: aMessage [

	calls add: aMessage selector.
	^ nil
]

{ #category : 'initialization' }
CanvgTestContext >> initialize [

	super initialize.
	calls := OrderedCollection new
]
