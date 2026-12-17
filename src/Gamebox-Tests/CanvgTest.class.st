Class {
	#name : 'CanvgTest',
	#superclass : 'TestCase',
	#category : 'Gamebox-Tests-Rendering',
	#package : 'Gamebox-Tests',
	#tag : 'Rendering'
}

{ #category : 'tests' }
CanvgTest >> testParseCreatesRenderableSvgModel [

	| document root group rectangle context |
	document := Canvg
		            parse:
			            '<svg viewBox="0 0 20 20"><g fill="#123456"><rect width="10" height="10"/></g></svg>'.
	root := document rootElement.
	group := root children first.
	rectangle := group children first.
	self assert: root name equals: 'svg'.
	self assert: root class equals: CanvgSvgElement.
	self assert: group class equals: CanvgGroupElement.
	self assert: rectangle name equals: 'rect'.
	self assert: rectangle class equals: CanvgRectangleElement.
	self assert: (rectangle attributes at: 'width') equals: '10'.
	self assert: rectangle children isEmpty.
	context := CanvgTestContext new.
	document renderOn: context.
	self assert: (context argumentsFor: #fillStyle:) first first equals: '#123456'.
	self assert: (context calls includes: #rect:and:to:and:)
]

{ #category : 'tests' }
CanvgTest >> testParseCreatesTypedElementsForEachSupportedShape [

	| elements |
	elements := (Canvg
		            parse:
			            '<svg><rect/><circle/><ellipse/><line/><polyline/><polygon/><path/></svg>')
		            rootElement children.
	self
		assert: (elements collect: #class) asArray
		equals: {
				CanvgRectangleElement.
				CanvgCircleElement.
				CanvgEllipseElement.
				CanvgLineElement.
				CanvgPolylineElement.
				CanvgPolygonElement.
				CanvgPathElement }
]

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
CanvgTest >> testPathClosingCommandClosesTheCurrentSubpath [

	| context |
	context := CanvgTestContext new.
	Canvg
		fromString: context
		string: '<svg><path d="M 0 0 L 10 0 L 10 10 z"/></svg>'.
	self assert: (context calls select: [ :selector | selector = #closePath ])
		size
		equals: 1.
	self assert: (context calls includes: #fill)
]

{ #category : 'tests' }
CanvgTest >> testReadsSignedAndExponentNumbers [

	self
		assert: (Canvg new numbersIn: '10-20 .5 1e-3') asArray
		equals: #( 10 -20 0.5 0.001 )
]

{ #category : 'tests' }
CanvgTest >> testResolvesCurrentColorAndPreservesCssColorValues [

	| context fillColors strokeColors |
	context := CanvgTestContext new.
	Canvg
		fromString: context
		string:
			'<svg color="#102030"><rect fill="currentColor" stroke="rgb(1, 2, 3)"/><g color="rgba(4, 5, 6, 0.5)"><rect style="fill: currentColor; stroke: #aabbcc"/></g></svg>'.
	fillColors := context argumentsFor: #fillStyle:.
	strokeColors := context argumentsFor: #strokeStyle:.
	self assert: (fillColors at: 1) first equals: '#102030'.
	self assert: (fillColors at: 2) first equals: 'rgba(4, 5, 6, 0.5)'.
	self assert: (strokeColors at: 1) first equals: 'rgb(1, 2, 3)'.
	self assert: (strokeColors at: 2) first equals: '#aabbcc'
]

{ #category : 'tests' }
CanvgTest >> testText1RendersItsDeclaredFillColors [

	| context fillColors |
	context := CanvgTestContext new.
	Canvg fromString: context string: GBImage basicNew text1.
	fillColors := (context argumentsFor: #fillStyle:)
		              collect: [ :arguments | arguments first ].
	self assert: (fillColors includes: '#FF873D').
	self assert: (fillColors includes: '#E84F4F').
	self assert: (fillColors includes: '#00CC96').
	self assert: (fillColors includes: '#FFD630').
	self assert: (fillColors includes: '#FFFFFF')
]
