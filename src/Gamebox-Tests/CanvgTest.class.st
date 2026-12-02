Class {
	#name : 'CanvgTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests',
	#package : 'Gamebox-Tests'
}

{ #category : 'tests' }
CanvgTest >> testParsesAndDrawsBasicSvgWithoutDomParser [

	| context |
	context := CanvgTestContext new.
	Canvg
		fromString: context
		string: '<svg><rect x="1" y="2" width="30" height="40" fill="red"/></svg>'.
	self assert: (context calls includes: #rect:and:to:and:).
	self assert: (context calls includes: #fill).
	self assert: (context calls includes: #save).
	self assert: (context calls includes: #restore)
]

{ #category : 'tests' }
CanvgTest >> testReadsSignedAndExponentNumbers [

	self
		assert: (Canvg new numbersIn: '10-20 .5 1e-3') asArray
		equals: #( 10 -20 0.5 0.001 )
]
