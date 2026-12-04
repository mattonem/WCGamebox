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
CanvgTest >> testParsesGroupedSvgWithViewBoxAndSmoothCubicPath [

	| context bezierSelector |
	context := CanvgTestContext new.
	bezierSelector := #bezierCurveTo:and:and:and:and:and:.
	Canvg
		fromString: context
		string:
			'<svg width="800px" height="800px" viewBox="0 0 512 512"><g><circle style="fill:#FF873D;" cx="256" cy="255.945" r="255.945"/><path style="fill:#E84F4F;" d="M 0 0 C 10 0 10 10 20 10 S 30 20 40 10 c 5 0 5 5 10 5"/></g></svg>'.
	self assert: (context calls includes: #scale:and:).
	self assert: (context calls includes: #arc:and:radius:and:and:).
	self assert: (context calls includes: #fillStyle:).
	self assert: ((context calls select: [ :selector | selector = bezierSelector ]) size)
		equals: 3
]

{ #category : 'tests' }
CanvgTest >> testReadsSignedAndExponentNumbers [

	self
		assert: (Canvg new numbersIn: '10-20 .5 1e-3') asArray
		equals: #( 10 -20 0.5 0.001 )
]
