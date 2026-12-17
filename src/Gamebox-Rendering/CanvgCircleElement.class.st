Class {
	#name : 'CanvgCircleElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgCircleElement >> drawOn: aRenderer style: style [

	aRenderer renderCircle: attributes style: style
]
