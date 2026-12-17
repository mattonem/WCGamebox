Class {
	#name : 'CanvgSvgElement',
	#superclass : 'CanvgGroupElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgSvgElement >> applySpecialAttributesOn: aRenderer [

	aRenderer
		applyViewBox: (attributes at: 'viewBox' ifAbsent: [ '' ])
		attributes: attributes
]
