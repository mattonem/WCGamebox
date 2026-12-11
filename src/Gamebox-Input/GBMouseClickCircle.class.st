Class {
	#name : 'GBMouseClickCircle',
	#superclass : 'GBMouseClickDetection',
	#traits : 'GBTCircle',
	#classTraits : 'GBTCircle classTrait',
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'comparing' }
GBMouseClickCircle >> initialize [ 
	super initialize .
	self initializeGBTCircle.
]
