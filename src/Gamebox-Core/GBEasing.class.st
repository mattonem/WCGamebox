Class {
	#name : 'GBEasing',
	#superclass : 'Object',
	#category : 'Gamebox-Core',
	#package : 'Gamebox-Core'
}

{ #category : 'curves' }
GBEasing class >> linear [
	^ [ :t | t ]
]

{ #category : 'curves' }
GBEasing class >> quadIn [
	^ [ :t | t * t ]
]

{ #category : 'curves' }
GBEasing class >> quadInOut [
	^ [ :t |
	  t < 0.5
		  ifTrue: [ 2 * t * t ]
		  ifFalse: [ -1 + ((4 - (2 * t)) * t) ] ]
]

{ #category : 'curves' }
GBEasing class >> quadOut [
	^ [ :t | t * (2 - t) ]
]
