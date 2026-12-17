Class {
	#name : 'CanvgLineElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgLineElement >> drawOn: aRenderer style: style [

	aRenderer renderLine: attributes style: style
]
