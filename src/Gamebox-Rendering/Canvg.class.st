Class {
	#name : 'Canvg',
	#superclass : 'Object',
	#instVars : [
		'context',
		'svgText',
		'position',
		'styleStack'
	],
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'rendering' }
Canvg class >> fromString: aContext string: anSvgString [

	^ self new
		  fromString: aContext
		  string: anSvgString
]

{ #category : 'parsing' }
Canvg class >> parse: anSvgString [

	^ self new parse: anSvgString
]

{ #category : 'rendering' }
Canvg class >> render: aDocument on: aContext [

	^ self new renderDocument: aDocument on: aContext
]

{ #category : 'private - parsing' }
Canvg >> applyAttributes: attributes toStyle: style [

	{ 'color'. 'fill'. 'stroke'. 'stroke-width'. 'opacity'. 'fill-opacity'. 'stroke-opacity' }
		do: [
		:attribute |
		(attributes includesKey: attribute) ifTrue: [
			style at: attribute put: (attributes at: attribute) ] ].
	((attributes at: 'style' ifAbsent: [ '' ]) splitOn: ';') do: [
		:declaration |
		| separator |
		separator := 1.
		[ separator <= declaration size
		  and: [ (declaration at: separator) ~= $: ] ] whileTrue: [
			separator := separator + 1 ].
		(separator > 1 and: [ separator < declaration size ]) ifTrue: [
			style
				at: (self trimString: (declaration copyFrom: 1 to: separator - 1))
				put: (self
						 trimString:
							 (declaration copyFrom: separator + 1 to: declaration size)) ] ]
]

{ #category : 'private - rendering' }
Canvg >> applyTransform: transformString [

	| index |
	index := 1.
	[ index <= transformString size ] whileTrue: [
		| name start values |
		[ index <= transformString size
		  and: [ (transformString at: index) isSeparator ] ] whileTrue: [
			index := index + 1 ].
		start := index.
		[ index <= transformString size
		  and: [ (transformString at: index) ~= $( ] ] whileTrue: [
			index := index + 1 ].
		index <= transformString size ifTrue: [
			name := transformString copyFrom: start to: index - 1.
			name := self trimString: name.
			start := index + 1.
			[ index <= transformString size
			  and: [ (transformString at: index) ~= $) ] ] whileTrue: [
				index := index + 1 ].
			values := self numbersIn:
				          (transformString copyFrom: start to: index - 1).
			self applyTransformNamed: name values: values.
			index := index + 1 ] ]
]

{ #category : 'private - rendering' }
Canvg >> applyTransformNamed: name values: values [

	name = 'translate' ifTrue: [
		context
			translate: values first
			and: (values size > 1
					 ifTrue: [ values second ]
					 ifFalse: [ 0 ]) ].
	name = 'scale' ifTrue: [
		context
			scale: values first
			and: (values size > 1
					 ifTrue: [ values second ]
					 ifFalse: [ values first ]) ].
	name = 'rotate' ifTrue: [
		values size = 1
			ifTrue: [ context rotate: values first degreesToRadians ]
			ifFalse: [
				context
					translate: values second
					and: values third.
				context rotate: values first degreesToRadians.
				context
					translate: values second negated
					and: values third negated ] ].
	name = 'matrix' ifTrue: [
		values size = 6 ifTrue: [
			context
				transform: values first
				and: values second
				and: values third
				and: values fourth
				and: values fifth
				and: values sixth ] ]
]

{ #category : 'private - rendering' }
Canvg >> applyViewBox: viewBox attributes: attributes [

	| values width height |
	values := self numbersIn: viewBox.
	values size = 4 ifTrue: [
		width := self numberIn: (attributes at: 'width' ifAbsent: [ '0' ]).
		height := self numberIn: (attributes at: 'height' ifAbsent: [ '0' ]).
		(width > 0 and: [ height > 0 ]) ifTrue: [
			context
				scale: width / values third
				and: height / values fourth ].
		context
			translate: values first negated
			and: values second negated ]
]

{ #category : 'private - parsing' }
Canvg >> attributesFrom: tagContents [

	| attributes index name value quote start |
	attributes := Dictionary new.
	index := 1.
	[ index <= tagContents size
	  and: [ (tagContents at: index) isSeparator not ] ] whileTrue: [
		index := index + 1 ].
	[ index <= tagContents size ] whileTrue: [
		[ index <= tagContents size
		  and: [ (tagContents at: index) isSeparator ] ] whileTrue: [
			index := index + 1 ].
		index <= tagContents size ifTrue: [
			start := index.
			[ index <= tagContents size
			  and: [
				  (tagContents at: index) isSeparator not
					  and: [ (tagContents at: index) ~= $= ] ] ] whileTrue: [
				index := index + 1 ].
			name := tagContents copyFrom: start to: index - 1.
			[ index <= tagContents size
			  and: [ (tagContents at: index) isSeparator ] ] whileTrue: [
				index := index + 1 ].
			index <= tagContents size
				ifTrue: [ (tagContents at: index) = $= ifTrue: [ index := index + 1 ] ].
			[ index <= tagContents size
			  and: [ (tagContents at: index) isSeparator ] ] whileTrue: [
				index := index + 1 ].
			value := ''.
			index <= tagContents size ifTrue: [
				quote := tagContents at: index.
				(quote = $' or: [ quote = $" ])
					ifTrue: [
						index := index + 1.
						start := index.
						[ index <= tagContents size
						  and: [ (tagContents at: index) ~= quote ] ] whileTrue: [
							index := index + 1 ].
						index > start ifTrue: [
							value := tagContents copyFrom: start to: index - 1 ].
						index := index + 1 ]
					ifFalse: [
						start := index.
						[ index <= tagContents size
						  and: [ (tagContents at: index) isSeparator not ] ] whileTrue: [
							index := index + 1 ].
						value := tagContents copyFrom: start to: index - 1 ] ].
			name isEmpty ifFalse: [ attributes at: name put: value ] ] ].
	^ attributes
]

{ #category : 'private - rendering' }
Canvg >> beginShapeWithStyle: style [

	| fillColor strokeColor |
	context beginPath.
	fillColor := self
		             colorFor: (style at: 'fill' ifAbsent: [ 'black' ])
		             style: style.
	strokeColor := self
		               colorFor: (style at: 'stroke' ifAbsent: [ 'none' ])
		               style: style.
	fillColor asLowercase = 'none'
		ifFalse: [ context fillStyle: fillColor ].
	strokeColor asLowercase = 'none'
		ifFalse: [
			context strokeStyle: strokeColor.
			context lineWidth: (self numberIn: (style at: 'stroke-width' ifAbsent: [ '1' ])) ]
]

{ #category : 'private - rendering' }
Canvg >> colorFor: aColor style: style [

	| color |
	color := self trimString: aColor.
	color asLowercase = 'currentcolor' ifTrue: [
		^ self trimString: (style at: 'color' ifAbsent: [ 'black' ]) ].
	^ color
]

{ #category : 'private - rendering' }
Canvg >> drawArcFromX: x1 y: y1 radiusX: radiusX radiusY: radiusY rotation: rotation largeArc: largeArc sweep: sweep toX: x2 y: y2 [

	| rx ry angle cosAngle sinAngle dx dy xPrime yPrime lambda factor centerPrimeX centerPrimeY centerX centerY startAngle deltaAngle ux uy vx vy steps angleAt pointX pointY |
	rx := radiusX abs.
	ry := radiusY abs.
	(rx = 0 or: [ ry = 0 ]) ifTrue: [
		context lineTo: x2 and: y2.
		^ self ].
	(x1 = x2 and: [ y1 = y2 ]) ifTrue: [ ^ self ].
	angle := rotation degreesToRadians.
	cosAngle := angle cos.
	sinAngle := angle sin.
	dx := (x1 - x2) / 2.
	dy := (y1 - y2) / 2.
	xPrime := cosAngle * dx + (sinAngle * dy).
	yPrime := (0 - sinAngle * dx) + (cosAngle * dy).
	lambda := xPrime squared / rx squared + (yPrime squared / ry squared).
	lambda > 1 ifTrue: [
		rx := rx * lambda sqrt.
		ry := ry * lambda sqrt ].
	factor := (rx squared * ry squared
	           - (rx squared * yPrime squared)
	           - (ry squared * xPrime squared))
	          / (rx squared * yPrime squared + (ry squared * xPrime squared)).
	factor := factor max: 0.
	factor := factor sqrt.
	(largeArc ~= 0) = (sweep ~= 0) ifTrue: [ factor := 0 - factor ].
	centerPrimeX := factor * rx * yPrime / ry.
	centerPrimeY := 0 - (factor * ry * xPrime / rx).
	centerX := cosAngle * centerPrimeX - (sinAngle * centerPrimeY)
	           + ((x1 + x2) / 2).
	centerY := sinAngle * centerPrimeX + (cosAngle * centerPrimeY)
	           + ((y1 + y2) / 2).
	ux := (xPrime - centerPrimeX) / rx.
	uy := (yPrime - centerPrimeY) / ry.
	vx := (0 - xPrime - centerPrimeX) / rx.
	vy := (0 - yPrime - centerPrimeY) / ry.
	startAngle := uy arcTan: ux.
	deltaAngle := (ux * vy - uy * vx) arcTan: (ux * vx + uy * vy).
	(sweep = 0 and: [ deltaAngle > 0 ]) ifTrue: [
		deltaAngle := deltaAngle - (2 * Float pi) ].
	(sweep ~= 0 and: [ deltaAngle < 0 ]) ifTrue: [
		deltaAngle := deltaAngle + (2 * Float pi) ].
	steps := (deltaAngle abs / (Float pi / 16)) ceiling max: 1.
	1 to: steps do: [ :step |
		angleAt := startAngle + (deltaAngle * step / steps).
		pointX := centerX
		          + (cosAngle * rx * angleAt cos)
		          - (sinAngle * ry * angleAt sin).
		pointY := centerY
		          + (sinAngle * rx * angleAt cos)
		          + (cosAngle * ry * angleAt sin).
		context lineTo: pointX and: pointY ]
]

{ #category : 'private - rendering' }
Canvg >> drawCircle: attributes style: style [

	| radius |
	radius := self numberIn: (attributes at: 'r' ifAbsent: [ '0' ]).
	context
		arc: (self numberIn: (attributes at: 'cx' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'cy' ifAbsent: [ '0' ]))
		radius: radius
		and: 0
		and: 2 * Float pi.
	self finishShapeWithStyle: style
]

{ #category : 'private - parsing' }
Canvg >> drawElement: name attributes: attributes style: style [

	({ 'defs'. 'title'. 'desc'. 'metadata' } includes: name) ifTrue: [ ^ self ].
	({ 'g'. 'svg'. 'symbol' } includes: name) ifTrue: [ ^ self ].
	self beginShapeWithStyle: style.
	name = 'rect' ifTrue: [ ^ self drawRectangle: attributes style: style ].
	name = 'circle' ifTrue: [ ^ self drawCircle: attributes style: style ].
	name = 'ellipse' ifTrue: [ ^ self drawEllipse: attributes style: style ].
	name = 'line' ifTrue: [ ^ self drawLine: attributes style: style ].
	name = 'polyline' ifTrue: [
		^ self drawPoints: (attributes at: 'points' ifAbsent: [ '' ])
			  closed: false
			  style: style ].
	name = 'polygon' ifTrue: [
		^ self drawPoints: (attributes at: 'points' ifAbsent: [ '' ])
			  closed: true
			  style: style ].
	name = 'path' ifTrue: [
		^ self drawPathData: (attributes at: 'd' ifAbsent: [ '' ])
			  style: style ]
]

{ #category : 'private - rendering' }
Canvg >> drawEllipse: attributes style: style [

	| rx ry |
	rx := (self numberIn: (attributes at: 'rx' ifAbsent: [ '0' ])) abs.
	ry := (self numberIn: (attributes at: 'ry' ifAbsent: [ '0' ])) abs.
	context save.
	context
		translate: (self numberIn: (attributes at: 'cx' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'cy' ifAbsent: [ '0' ])).
	context scale: rx and: ry.
	context arc: 0 and: 0 radius: 1 and: 0 and: 2 * Float pi.
	context restore.
	self finishShapeWithStyle: style
]

{ #category : 'private - rendering' }
Canvg >> drawLine: attributes style: style [

	context
		moveTo: (self numberIn: (attributes at: 'x1' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'y1' ifAbsent: [ '0' ])).
	context
		lineTo: (self numberIn: (attributes at: 'x2' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'y2' ifAbsent: [ '0' ])).
	self finishShapeWithStyle: (style copy
			 at: 'fill' put: 'none';
			 yourself)
]

{ #category : 'private - rendering' }
Canvg >> drawPathData: pathData style: style [

	| tokens index command x y startX startY relative arity values x1 y1 x2 y2 previousCommand lastControlX lastControlY |
	tokens := self pathTokensFrom: pathData.
	index := 1.
	command := nil.
	x := 0.
	y := 0.
	startX := 0.
	startY := 0.
	previousCommand := nil.
	lastControlX := 0.
	lastControlY := 0.
	[ index <= tokens size ] whileTrue: [
		| token |
		token := tokens at: index.
		token isCharacter
			ifTrue: [
				command := token.
				index := index + 1 ]
			ifFalse: [
				command ifNil: [ ^ self ] ].
		command ifNotNil: [
			relative := command = command asLowercase.
			arity := self pathCommandArity: command.
			command asLowercase = $z
				ifTrue: [
					context closePath.
					x := startX.
					y := startY.
					previousCommand := nil.
					command := nil ]
				ifFalse: [
					(arity = 0 or: [ index + arity - 1 > tokens size ]) ifTrue: [
						command := nil ].
					command ifNotNil: [
						values := tokens copyFrom: index to: index + arity - 1.
						index := index + arity.
						command asLowercase = $m
							ifTrue: [
								x := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values first.
								y := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values second.
								context moveTo: x and: y.
								startX := x.
								startY := y.
								previousCommand := $m.
								command := relative
								           ifTrue: [ $l ]
								           ifFalse: [ $L ] ]
							ifFalse: [
								command asLowercase = $l ifTrue: [
									x := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values first.
									y := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values second.
									context lineTo: x and: y.
									previousCommand := $l ].
								command asLowercase = $h ifTrue: [
									x := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values first.
									context lineTo: x and: y.
									previousCommand := $h ].
								command asLowercase = $v ifTrue: [
									y := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values first.
									context lineTo: x and: y.
									previousCommand := $v ].
								command asLowercase = $c ifTrue: [
									x1 := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values first.
									y1 := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values second.
									x2 := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values third.
									y2 := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values fourth.
									x := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values fifth.
									y := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values sixth.
									context
										bezierCurveTo: x1
										and: y1
										and: x2
										and: y2
										and: x
										and: y.
									lastControlX := x2.
									lastControlY := y2.
									previousCommand := $c ].
								command asLowercase = $s ifTrue: [
									x1 := (previousCommand = $c or: [
										        previousCommand = $s ])
										      ifTrue: [ 2 * x - lastControlX ]
										      ifFalse: [ x ].
									y1 := (previousCommand = $c or: [
										        previousCommand = $s ])
										      ifTrue: [ 2 * y - lastControlY ]
										      ifFalse: [ y ].
									x2 := (relative ifTrue: [ x ] ifFalse: [ 0 ])
									      + values first.
									y2 := (relative ifTrue: [ y ] ifFalse: [ 0 ])
									      + values second.
									x := (relative ifTrue: [ x ] ifFalse: [ 0 ])
									     + values third.
									y := (relative ifTrue: [ y ] ifFalse: [ 0 ])
									     + values fourth.
									context
										bezierCurveTo: x1
										and: y1
										and: x2
										and: y2
										and: x
										and: y.
									lastControlX := x2.
									lastControlY := y2.
									previousCommand := $s ].
								command asLowercase = $q ifTrue: [
									x1 := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values first.
									y1 := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values second.
									x := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values third.
									y := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values fourth.
									context
										quadraticCurveTo: x1
										and: y1
										and: x
										and: y.
									previousCommand := $q ].
								command asLowercase = $a ifTrue: [
									x1 := (relative ifTrue: [ x ] ifFalse: [ 0 ]) + values sixth.
									y1 := (relative ifTrue: [ y ] ifFalse: [ 0 ]) + values seventh.
									self
										drawArcFromX: x
										y: y
										radiusX: values first
										radiusY: values second
										rotation: values third
										largeArc: values fourth
										sweep: values fifth
										toX: x1
										y: y1.
									x := x1.
									y := y1.
									previousCommand := $a ].
								command asLowercase = $m ifFalse: [
									command asLowercase = $z ifFalse: [
										(#($l $h $v $c $s $q $a) includes: command asLowercase)
											ifFalse: [ command := nil ] ] ] ] ] ] ].
	self finishShapeWithStyle: style
]
]

{ #category : 'private - rendering' }
Canvg >> drawPoints: pointsString closed: closed style: style [

	| values index |
	values := self numbersIn: pointsString.
	values size < 2 ifTrue: [ ^ self ].
	index := 1.
	context moveTo: values first and: values second.
	index := 3.
	[ index + 1 <= values size ] whileTrue: [
		context
			lineTo: (values at: index)
			and: (values at: index + 1).
		index := index + 2 ].
	closed ifTrue: [ context closePath ].
	self finishShapeWithStyle: style
]

{ #category : 'private - rendering' }
Canvg >> drawRectangle: attributes style: style [

	context
		rect: (self numberIn: (attributes at: 'x' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'y' ifAbsent: [ '0' ]))
		to: (self numberIn: (attributes at: 'width' ifAbsent: [ '0' ]))
		and: (self numberIn: (attributes at: 'height' ifAbsent: [ '0' ])).
	self finishShapeWithStyle: style
]

{ #category : 'private - rendering' }
Canvg >> finishShapeWithStyle: style [

	(style at: 'fill' ifAbsent: [ 'black' ]) ~= 'none' ifTrue: [
		context globalAlpha: (self numberIn: (style at: 'opacity' ifAbsent: [ '1' ]))
			* (self numberIn: (style at: 'fill-opacity' ifAbsent: [ '1' ])).
		context fill ].
	(style at: 'stroke' ifAbsent: [ 'none' ]) ~= 'none' ifTrue: [
		context globalAlpha: (self numberIn: (style at: 'opacity' ifAbsent: [ '1' ]))
			* (self numberIn: (style at: 'stroke-opacity' ifAbsent: [ '1' ])).
		context stroke ]
]

{ #category : 'rendering' }
Canvg >> fromString: aContext string: anSvgString [

	self renderDocument: (self parse: anSvgString) on: aContext.
	^ self
]

{ #category : 'private - parsing' }
Canvg >> nextTag [

	| start quote character tag |
	[ position <= svgText size
	  and: [ (svgText at: position) ~= $< ] ] whileTrue: [
		position := position + 1 ].
	position > svgText size ifTrue: [ ^ nil ].
	position := position + 1.
	start := position.
	quote := nil.
	[ position <= svgText size ] whileTrue: [
		character := svgText at: position.
		quote
			ifNil: [
				(character = $' or: [ character = $" ])
					ifTrue: [ quote := character ]
					ifFalse: [ character = $> ifTrue: [ ^ svgText
							 copyFrom: start
							 to: position - 1 ] ] ]
			ifNotNil: [ character = quote ifTrue: [ quote := nil ] ].
		position := position + 1 ].
	tag := svgText copyFrom: start to: svgText size.
	^ tag
]

{ #category : 'private - parsing' }
Canvg >> numberIn: aString [

	| values |
	values := self numbersIn: aString.
	^ values ifEmpty: [ 0 ] ifNotEmpty: [ values first ]
]

{ #category : 'private - parsing' }
Canvg >> numbersIn: aString [

	| numbers index scanned |
	numbers := OrderedCollection new.
	index := 1.
	[ index <= aString size ] whileTrue: [
		('0123456789.+-' includes: (aString at: index))
			ifTrue: [
				scanned := self scanNumberIn: aString startingAt: index.
				index := scanned second.
				scanned first ifNotNil: [ numbers add: scanned first ] ]
			ifFalse: [ index := index + 1 ] ].
	^ numbers
]

{ #category : 'private - parsing' }
Canvg >> parse: anSvgString [

	| tagContents name closing selfClosing attributes rootElement elementStack element |
	svgText := anSvgString.
	position := 1.
	rootElement := nil.
	elementStack := OrderedCollection new.
	[ (tagContents := self nextTag) notNil ] whileTrue: [
		tagContents isEmpty ifFalse: [
			(tagContents first = $? or: [ tagContents first = $! ])
				ifFalse: [
					closing := tagContents first = $/.
					closing
						ifTrue: [
							name := self tagNameFrom: tagContents.
							elementStack isEmpty ifTrue: [
								self error: 'Unexpected closing SVG element: ' , name ].
							(elementStack last name = name) ifFalse: [
								self error: 'Mismatched closing SVG element: ' , name ].
							elementStack removeLast ]
						ifFalse: [
							name := self tagNameFrom: tagContents.
							attributes := self attributesFrom: tagContents.
							element := CanvgElement name: name attributes: attributes.
							elementStack isEmpty
								ifTrue: [
									rootElement ifNotNil: [
										self error: 'SVG document has multiple root elements' ].
									rootElement := element ]
								ifFalse: [ elementStack last addChild: element ].
							selfClosing := (self trimString: tagContents) last = $/.
							selfClosing ifFalse: [ elementStack add: element ] ] ] ] ].
	elementStack isEmpty ifFalse: [ self error: 'Unclosed SVG elements' ].
	^ CanvgDocument rootElement: rootElement
]

{ #category : 'private - parsing' }
Canvg >> pathCommandArity: command [

	command asLowercase = $m ifTrue: [ ^ 2 ].
	command asLowercase = $l ifTrue: [ ^ 2 ].
	command asLowercase = $h ifTrue: [ ^ 1 ].
	command asLowercase = $v ifTrue: [ ^ 1 ].
	command asLowercase = $c ifTrue: [ ^ 6 ].
	command asLowercase = $s ifTrue: [ ^ 4 ].
	command asLowercase = $q ifTrue: [ ^ 4 ].
	command asLowercase = $a ifTrue: [ ^ 7 ].
	command asLowercase = $z ifTrue: [ ^ 0 ].
	^ 0
]

{ #category : 'private - parsing' }
Canvg >> pathTokensFrom: pathData [

	| tokens index character scanned |
	tokens := OrderedCollection new.
	index := 1.
	[ index <= pathData size ] whileTrue: [
		character := pathData at: index.
		('MmLlHhVvCcSsQqAaZz' includes: character)
			ifTrue: [
				tokens add: character.
				index := index + 1 ]
			ifFalse: [
				('0123456789.+-' includes: character)
					ifTrue: [
						scanned := self scanNumberIn: pathData startingAt: index.
						index := scanned second.
						scanned first ifNotNil: [ tokens add: scanned first ] ]
					ifFalse: [ index := index + 1 ] ] ].
	^ tokens asArray
]

{ #category : 'rendering' }
Canvg >> renderDocument: aDocument on: aContext [

	context := aContext.
	styleStack := OrderedCollection new.
	styleStack add: (Dictionary new
			 at: 'color' put: 'black';
			 at: 'fill' put: 'black';
			 at: 'stroke' put: 'none';
			 yourself).
	aDocument rootElement ifNotNil: [ :root | self renderElement: root ].
	^ self
]

{ #category : 'private - rendering' }
Canvg >> renderElement: anElement [

	| name attributes style |
	name := anElement name.
	({ 'defs'. 'title'. 'desc'. 'metadata' } includes: name) ifTrue: [ ^ self ].
	attributes := anElement attributes.
	style := styleStack last copy.
	self applyAttributes: attributes toStyle: style.
	context save.
	self applyTransform: (attributes at: 'transform' ifAbsent: [ '' ]).
	name = 'svg' ifTrue: [
		self
			applyViewBox: (attributes at: 'viewBox' ifAbsent: [ '' ])
			attributes: attributes ].
	self drawElement: name attributes: attributes style: style.
	styleStack add: style.
	anElement children do: [ :child | self renderElement: child ].
	styleStack removeLast.
	context restore
]

{ #category : 'private - parsing' }
Canvg >> scanNumberIn: aString startingAt: start [

	| index digitCount exponentStart numberString exponentIndex decimalIndex |
	index := start.
	((aString at: index) = $+ or: [ (aString at: index) = $- ])
		ifTrue: [ index := index + 1 ].
	digitCount := 0.
	[ index <= aString size
	  and: [ '0123456789' includes: (aString at: index) ] ] whileTrue: [
		digitCount := digitCount + 1.
		index := index + 1 ].
	index <= aString size ifTrue: [
		(aString at: index) = $. ifTrue: [
			index := index + 1.
			[ index <= aString size
			  and: [ '0123456789' includes: (aString at: index) ] ] whileTrue: [
				digitCount := digitCount + 1.
				index := index + 1 ] ] ].
	digitCount = 0 ifTrue: [ ^ { nil. start + 1 } ].
	index <= aString size ifTrue: [
		((aString at: index) = $e or: [ (aString at: index) = $E ]) ifTrue: [
			exponentStart := index.
			index := index + 1.
			index <= aString size ifTrue: [
				((aString at: index) = $+ or: [ (aString at: index) = $- ])
					ifTrue: [ index := index + 1 ] ].
			(index <= aString size and: [
				 '0123456789' includes: (aString at: index) ])
				ifTrue: [
					[ index <= aString size
					  and: [ '0123456789' includes: (aString at: index) ] ]
						whileTrue: [ index := index + 1 ] ]
				ifFalse: [ index := exponentStart ] ] ].
	numberString := aString copyFrom: start to: index - 1.
	numberString first = $.
		ifTrue: [ numberString := '0' , numberString ].
	numberString size > 1 ifTrue: [
		((numberString first = $- or: [ numberString first = $+ ])
			and: [ numberString second = $. ]) ifTrue: [
			numberString := (numberString first asString)
			                , '0'
			                , (numberString copyFrom: 2 to: numberString size) ] ].
	exponentIndex := numberString findString: 'e' startingAt: 1.
	exponentIndex = 0 ifTrue: [
		exponentIndex := numberString findString: 'E' startingAt: 1 ].
	exponentIndex > 0 ifTrue: [
		decimalIndex := numberString findString: '.' startingAt: 1.
		(decimalIndex = 0 or: [ decimalIndex > exponentIndex ]) ifTrue: [
			numberString := (numberString copyFrom: 1 to: exponentIndex - 1)
			                , '.0'
			                , (numberString copyFrom: exponentIndex to: numberString size) ] ].
	^ { numberString asNumber. index }
]

{ #category : 'private - parsing' }
Canvg >> tagNameFrom: tagContents [

	| index start |
	index := 1.
	[ index <= tagContents size
	  and: [ (tagContents at: index) isSeparator ] ] whileTrue: [
		index := index + 1 ].
	(tagContents at: index) = $/ ifTrue: [ index := index + 1 ].
	start := index.
	[ index <= tagContents size
	  and: [
		  (tagContents at: index) isSeparator not
			  and: [ (tagContents at: index) ~= $/ ] ] ] whileTrue: [
		index := index + 1 ].
	^ tagContents copyFrom: start to: index - 1
]

{ #category : 'private - parsing' }
Canvg >> trimString: aString [

	| start end |
	start := 1.
	end := aString size.
	[ start <= end and: [ (aString at: start) isSeparator ] ] whileTrue: [
		start := start + 1 ].
	[ end >= start and: [ (aString at: end) isSeparator ] ] whileTrue: [
		end := end - 1 ].
	end < start ifTrue: [ ^ '' ].
	^ aString copyFrom: start to: end
]
