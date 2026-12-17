Class {
	#name : 'CanvgPathElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgPathElement >> drawOn: aRenderer style: style [

	aRenderer renderPathData: (attributes at: 'd' ifAbsent: [ '' ]) style: style
]
