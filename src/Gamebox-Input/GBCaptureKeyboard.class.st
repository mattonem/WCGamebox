Class {
	#name : 'GBCaptureKeyboard',
	#superclass : 'GBElement',
	#instVars : [
		'keydownEventListner',
		'keyupEventListner',
		'parent',
		'pressed'
	],
	#pools : [
		'PjDomGlobals'
	],
	#category : 'Gamebox-Input',
	#package : 'Gamebox-Input',
	#tag : 'Keyboard'
}

{ #category : 'as yet unclassified' }
GBCaptureKeyboard >> addedTo: aNode [

	super addedTo: aNode.
	parent := aNode.
	"should listen on GBUpdate to read inputManager and throw events accordingly"
]

{ #category : 'as yet unclassified' }
GBCaptureKeyboard >> deleteFrom: aNode [
	super deleteFrom: aNode .
	window removeEventListener: keydownEventListner.
	window removeEventListener: keyupEventListner.
]

{ #category : 'as yet unclassified' }
GBCaptureKeyboard >> initialize [

	pressed := Set new
]
