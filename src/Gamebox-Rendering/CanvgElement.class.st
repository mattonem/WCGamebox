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
