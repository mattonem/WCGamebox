Class {
	#name : 'CanvgPolylineElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgPolylineElement >> drawOn: aRenderer style: style [

	aRenderer
		renderPoints: (attributes at: 'points' ifAbsent: [ '' ])
		closed: false
		style: style
]
