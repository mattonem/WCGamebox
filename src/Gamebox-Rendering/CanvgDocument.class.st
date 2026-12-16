Class {
	#name : 'CanvgDocument',
	#superclass : 'Object',
	#instVars : [
		'rootElement'
	],
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'instance creation' }
CanvgDocument class >> rootElement: anElement [

	^ self new
		  rootElement: anElement;
		  yourself
]

{ #category : 'rendering' }
CanvgDocument >> renderOn: aContext [

	^ Canvg render: self on: aContext
]

{ #category : 'accessing' }
CanvgDocument >> rootElement [

	^ rootElement
]

{ #category : 'private' }
CanvgDocument >> rootElement: anElement [

	rootElement := anElement
]
