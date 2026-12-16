Class {
	#name : 'GBDrawable',
	#superclass : 'GBElement',
	#category : 'Gamebox-Rendering-Drawing',
	#package : 'Gamebox-Rendering',
	#tag : 'Drawing'
}

{ #category : 'drawing' }
GBDrawable >> addedTo: aNode [

	aNode announcer
		when: GBADrawingNow 
		do: [ :evt | self drawOn: evt context ]
		for: self
]

{ #category : 'drawing' }
GBDrawable >> drawOn: aCanvas [
]
