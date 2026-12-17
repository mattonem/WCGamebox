Class {
	#name : 'CanvgEllipseElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgEllipseElement >> drawOn: aRenderer style: style [

	aRenderer renderEllipse: attributes style: style
]
