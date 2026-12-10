Class {
	#name : 'BaselineOfGamebox',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfGamebox',
	#package : 'BaselineOfGamebox'
}

{ #category : 'baselines' }
BaselineOfGamebox >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			baseline: 'Camping'
			with: [ spec repository: 'github://mattonem/WildCamping:master' ].
		spec
			baseline: 'PharoJS'
			with: [ spec repository: 'github://mattonem/PharoJS:deleteFromDict' ].

		spec package: #Gamebox with: [ spec requires: #( Camping PharoJS ) ].
		spec package: #'Gamebox-Tests' with: [ spec requires: #( Gamebox ) ] ]
]
