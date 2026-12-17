Class {
	#name : 'CanvgElement',
	#superclass : 'Object',
	#instVars : [
		'name',
		'attributes',
		'children'
	],
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'instance creation' }
CanvgElement class >> name: anElementName attributes: anAttributeDictionary [

	^ self new
		  name: anElementName;
		  attributes: anAttributeDictionary;
		  yourself
]

{ #category : 'instance creation' }
CanvgElement class >> forName: anElementName attributes: anAttributeDictionary [

	anElementName = 'svg' ifTrue: [
		^ CanvgSvgElement name: anElementName attributes: anAttributeDictionary ].
	({ 'g'. 'symbol' } includes: anElementName) ifTrue: [
		^ CanvgGroupElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	({ 'defs'. 'title'. 'desc'. 'metadata' } includes: anElementName) ifTrue: [
		^ CanvgIgnoredElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'rect' ifTrue: [
		^ CanvgRectangleElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'circle' ifTrue: [
		^ CanvgCircleElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'ellipse' ifTrue: [
		^ CanvgEllipseElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'line' ifTrue: [
		^ CanvgLineElement name: anElementName attributes: anAttributeDictionary ].
	anElementName = 'polyline' ifTrue: [
		^ CanvgPolylineElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'polygon' ifTrue: [
		^ CanvgPolygonElement
			  name: anElementName
			  attributes: anAttributeDictionary ].
	anElementName = 'path' ifTrue: [
		^ CanvgPathElement name: anElementName attributes: anAttributeDictionary ].
	^ self name: anElementName attributes: anAttributeDictionary
]

{ #category : 'accessing' }
CanvgElement >> addChild: anElement [

	children add: anElement
]

{ #category : 'accessing' }
CanvgElement >> attributes [

	^ attributes
]

{ #category : 'private' }
CanvgElement >> attributes: aDictionary [

	attributes := aDictionary copy
]

{ #category : 'accessing' }
CanvgElement >> children [

	^ children
]

{ #category : 'private - rendering' }
CanvgElement >> applySpecialAttributesOn: aRenderer [
]

{ #category : 'private - rendering' }
CanvgElement >> drawOn: aRenderer style: style [
]

{ #category : 'testing' }
CanvgElement >> isIgnored [

	^ false
]

{ #category : 'initialization' }
CanvgElement >> initialize [

	super initialize.
	attributes := Dictionary new.
	children := OrderedCollection new
]

{ #category : 'accessing' }
CanvgElement >> name [

	^ name
]

{ #category : 'private' }
CanvgElement >> name: aString [

	name := aString
]
