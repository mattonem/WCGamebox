Class {
	#name : 'GBImage',
	#superclass : 'GBDrawable',
	#instVars : [
		'img',
		'svgText'
	],
	#pools : [
		'PjBrowserGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'accessing' }
GBImage >> drawOn: ctx [

	Canvg fromString: ctx string: svgText
]

{ #category : 'accessing' }
GBImage >> initialize [

	super initialize.
	svgText := '<svg><rect x="1" y="2" width="30" height="40" fill="red"/></svg>'.

	globalThis
		fetch: 'https://www.svgrepo.com/show/219787/camping-tent.svg'
		then: [ :response | svgText := response text ]
]

{ #category : 'accessing' }
GBImage >> url: anObject [
	globalThis
		fetch: anObject
		then: [ :response | svgText := response text ].
		
]
