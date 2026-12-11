Class {
	#name : 'GBMouseClickRectangle',
	#superclass : 'GBMouseClickDetection',
	#traits : 'GBTRectangle',
	#classTraits : 'GBTRectangle classTrait',
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'comparing' }
GBMouseClickRectangle >> initialize [ 
super initialize.
self initializeGBTRectangle 
]
