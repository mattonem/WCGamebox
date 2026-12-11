Class {
	#name : 'GBMouseOverCircle',
	#superclass : 'GBMouseOverDetection',
	#traits : 'GBTCircle',
	#classTraits : 'GBTCircle classTrait',
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'comparing' }
GBMouseOverCircle >> contains: aPoint [
	^ aPoint r <= r
]

{ #category : 'comparing' }
GBMouseOverCircle >> initialize [

	super initialize.
	self initializeGBTCircle.

]
