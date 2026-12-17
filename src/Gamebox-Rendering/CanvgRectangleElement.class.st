Class {
	#name : 'CanvgRectangleElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgRectangleElement >> drawOn: aRenderer style: style [

	aRenderer renderRectangle: attributes style: style
]
