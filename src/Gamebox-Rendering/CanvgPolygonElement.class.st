Class {
	#name : 'CanvgPolygonElement',
	#superclass : 'CanvgElement',
	#category : 'Gamebox-Rendering-SVG',
	#package : 'Gamebox-Rendering',
	#tag : 'SVG'
}

{ #category : 'private - rendering' }
CanvgPolygonElement >> drawOn: aRenderer style: style [

	aRenderer
		renderPoints: (attributes at: 'points' ifAbsent: [ '' ])
		closed: true
		style: style
]
