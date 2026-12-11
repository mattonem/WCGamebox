Class {
	#name : 'GBMouseOverPolygon',
	#superclass : 'GBMouseOverDetection',
	#traits : 'GBTPolygon',
	#classTraits : 'GBTPolygon classTrait',
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'accessing' }
GBMouseOverPolygon >> initialize [

	super initialize.
	self initializeGBTPolygon
]
