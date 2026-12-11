Class {
	#name : 'GBMouseOverRectangle',
	#superclass : 'GBMouseOverDetection',
	#traits : 'GBTRectangle',
	#classTraits : 'GBTRectangle classTrait',
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Mouse'
}

{ #category : 'accessing' }
GBMouseOverRectangle >> initialize [

	super initialize.
	self initializeGBTRectangle
]
