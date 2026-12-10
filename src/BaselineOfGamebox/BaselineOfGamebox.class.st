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
		spec postLoadDoIt: #postLoad.
		spec
			baseline: 'Camping'
			with: [spec repository: 'github://mattonem/WildCamping:master'.].
		spec package: #Gamebox with: [ spec requires: #( Camping ) ].
		spec package: #'Gamebox-Tests' with: [ spec requires: #( Gamebox ) ] ]
]

{ #category : 'actions' }
BaselineOfGamebox >> postLoad [

	Metacello new
		baseline: 'PharoJS';
		repository: 'github://mattonem/PharoJS:deleteFromDict';
		onConflictUseIncoming;
		load
]