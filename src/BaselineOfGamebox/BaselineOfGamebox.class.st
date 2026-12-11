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
		spec package: #'Gamebox-Core'.
		spec
			package: #'Gamebox-Rendering'
			with: [ spec requires: #( #'Gamebox-Core' ) ].
		spec
			package: #'Gamebox-Input'
			with: [ spec requires: #( #'Gamebox-Core' #'Gamebox-Rendering' ) ].
		spec
			package: #'Gamebox-Collision'
			with: [ spec requires: #( #'Gamebox-Core' ) ].
		spec
			package: #'Gamebox-Web'
			with: [ spec requires: #( Camping #'Gamebox-Core' #'Gamebox-Input' #'Gamebox-Rendering' ) ].
		spec
			package: #'Gamebox-Tests'
			with: [ spec requires: #( Camping #'Gamebox-Core' #'Gamebox-Input' #'Gamebox-Rendering' ) ] ]
]
