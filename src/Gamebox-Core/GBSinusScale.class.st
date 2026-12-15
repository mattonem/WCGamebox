Class {
	#name : 'GBSinusScale',
	#superclass : 'GBReferenceAnimation',
	#pools : [
		'PjBrowserGlobals'
	],
	#category : 'Gamebox-Core-Animation',
	#package : 'Gamebox-Core',
	#tag : 'Animation'
}

{ #category : 'accessing' }
GBSinusScale >> calculateNextPosition: aReference with: ev [

	| factor |
	factor := (ev clock timeNow / 100) cos + 1.5.
	nextScale := factor @ factor
]
