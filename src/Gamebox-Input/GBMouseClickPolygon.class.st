Class {
	#name : 'GBMouseClickPolygon',
	#superclass : 'GBMouseClickDetection',
	#traits : 'GBTPolygon',
	#classTraits : 'GBTPolygon classTrait',
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'accessing' }
GBMouseClickPolygon >> initialize [ 
	super initialize .
	self initializeGBTPolygon.
]
