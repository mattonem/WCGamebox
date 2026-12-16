Class {
	#name : 'GameboxAppWebWorker',
	#superclass : 'WebJobWorker',
	#instVars : [
		'debug',
		'reference',
		'clock',
		'sceneTitle',
		'node'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Web-Workers',
	#package : 'Gamebox-Web',
	#tag : 'Workers'
}

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> lightBlueBackground [

	| node |
	node := GBNode new.
	node addElement: (GBPolygon new
			 color: '#CCFFFF';
			 points: {
					 (0 @ 0).
					 (0 @ 1000).
					 (1000 @ 1000).
					 (1000 @ 0) }).
	^ node
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> loadbarNextScene [

	| ref poly |
	ref := GBDrawingScale new scale: 4 @ 4.
	ref
		addElement: (poly := GBPolygon new
				         color: 'blue';
				         points: {
						         (-10 @ -5).
						         (0 @ -5).
						         (0 @ -10).
						         (10 @ 0).
						         (0 @ 10).
						         (0 @ 5).
						         (-10 @ 5) };
				         yourself);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | ref scale: 8 @ 8 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | ref scale: 4 @ 4 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev | self startLogoScene ]).
	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> logoFactory [

	| node ref ref2 img anim |
	img := GBImage new yourself.
	"  url: 'https://www.svgrepo.com/show/219787/camping-tent.svg';"
	node := GBDrawingRotation new
		        name: 'local';
		        angle: 0;
		        yourself.
	ref2 := GBDrawingTranslation new
		        name: 'center';
		        position: -400 @ -400;
		        yourself.
	ref := GBDrawingScale new
		       name: 'scale';
		       yourself.
	ref2 addElement: img.
	ref addElement: ref2.
	node addElement: ref.
	node addElement: (anim := GBTweenAnimation new
			         duration: 1000.0;
			         easing: GBEasing quadOut;
			         yourself).
	ref addElement: (GBMouseOverCircle new r: 400).
	ref addElement: (GBMouseClickCircle new r: 400).
	ref addElement: (GBScript new
			 on: GBMouseOverStarted;
			 do: [ :e | ref scale: 1.1 @ 1.1 ]).
	ref addElement: (GBScript new
			 on: GBMouseOverEnded;
			 do: [ :e | ref scale: 1 @ 1 ]).

	ref addElement: (GBScript new
			 on: GBMouseElementClicked;
			 do: [ :e |
					 anim
						 rotation: node angle
						 to: (-180 to: 180) atRandom degreesToRadians.
					 anim play ]).

	^ node
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> logoNextScene [

	| ref poly |
	ref := GBDrawingScale new scale: 4 @ 4.
	ref
		addElement: (poly := GBPolygon new
				         color: 'blue';
				         points: {
						         (-10 @ -5).
						         (0 @ -5).
						         (0 @ -10).
						         (10 @ 0).
						         (0 @ 10).
						         (0 @ 5).
						         (-10 @ 5) };
				         yourself);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | ref scale: 8 @ 8 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | ref scale: 4 @ 4 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev | self startPolygonScene ]).
	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> octopusFactory [

	| ref ref2 ref3 |
	ref := GBDrawingRotation new angle: 0.
	ref2 := ref scaleRef: 0.2 @ 0.2.
	ref3 := ref2 translation: 600 @ 0.
	(ref3 translation: -400 @ -400) addElement: (GBImage new
			 url: 'https://www.svgrepo.com/show/485003/octopus.svg';
			 yourself).
	ref addElement: (GBRotationAnimation new speed: -0.5).
	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> octopusNextScene [

	| ref poly |
	ref := GBDrawingScale new scale: 4 @ 4.
	ref
		addElement: (poly := GBPolygon new
				         color: 'blue';
				         points: {
						         (-10 @ -5).
						         (0 @ -5).
						         (0 @ -10).
						         (10 @ 0).
						         (0 @ 10).
						         (0 @ 5).
						         (-10 @ 5) };
				         yourself);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | ref scale: 8 @ 8 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | ref scale: 4 @ 4 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev | self startLoadBar ]).
	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> onMessage: aMessage [
	node announcer announce: aMessage.
	^ true
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> polygonFactory [

	| ref poly animation ref2 |
	ref := GBDrawingTranslation new position: 0 @ 0.

	ref2 := (ref scaleRef: 4 @ 4) rotation: 0.
	(ref2 translation: -15 @ 0) addElement: (GBText new
			 text: 'click me';
			 font: '10px serif').
	ref2
		addElement: (poly := GBPolygon new
				         color: self randomColor;
				         points: {
						         (20 @ 0).
						         (10 @ (20 * (3 sqrt / 2))).
						         (-10 @ (20 * (3 sqrt / 2))).
						         (-20 @ 0).
						         (-10 @ (20 * (0 - 3 sqrt / 2))).
						         (10 @ (20 * (0 - 3 sqrt / 2))) };
				         yourself);
		addElement: (animation := GBRotationAnimation new speed: -0.5);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | animation speed: 0 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | animation speed: -0.5 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev |
						 | newShape |
						 reference addElement: (newShape := self polygonFactory
									              position:
										              (-500 to: 500) atRandom
										              @ (-500 to: 500) atRandom;
									              yourself).
						 reference triggerElementLast: newShape ]).

	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> polygonNextScene [

	| ref poly |
	ref := GBDrawingScale new
		       scale: 4 @ 4.
	ref
		addElement: (poly := GBPolygon new
				         color: 'blue';
				         points: {
						         (-10 @ -5).
						         (0 @ -5).
						         (0 @ -10).
						         (10 @ 0).
						         (0 @ 10).
						         (0 @ 5).
						         (-10 @ 5) };
				         yourself);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | ref scale: 8@8 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | ref scale: 4@4 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev | self startClip ]).
	^ ref
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> randomColor [

	| value r g b |
	value := (0 to: 255) atRandom.
	r := (value asInteger toString: 16) padStart: 2 with: '0'.
	value := (0 to: 255) atRandom.
	g := (value asInteger toString: 16) padStart: 2 with: '0'.
	value := (0 to: 255) atRandom.
	b := (value asInteger toString: 16) padStart: 2 with: '0'.
	^ '#' , r , g , b
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> sceneFactory [

	| orchestrator drawEvent bg inputMnanager mouseEvent |
	drawEvent := GBDrawFullClearSequenceStartOffscreen new yourself.
	mouseEvent := GBMouseGlobalMove new.

	orchestrator := GBOchestrator new
		                sequence: {
				                GBCalculate new.
				                GBUpdate new.
				                drawEvent };
		                yourself.
	clock := GBClock new.
	clock requestedTps: 120.

	node := GBNode new.
	node announcer
		when: GBWWSetupCanvas
		do: [ :e |
				drawEvent canvas: e canvas.
				inputMnanager := GBInputManager buffer: e inputBuffer ]
		for: self.
	node announcer
		when: GBUpdate
		do: [ :e |
				inputMnanager mousePosition = mouseEvent position ifFalse: [
						mouseEvent position: inputMnanager mousePosition.
						node announcer announce: mouseEvent ] ]
		for: self.
	node announcer
		when: GBUpdate
		do: [ :e |
				inputMnanager drainEventsDo: [ :type :code |
						type = 1 ifTrue: [ "type = 3 ifTrue: [ self handleKeyPressed: code ] "
								| ne |
								ne := GBMouseGlobalClick new position:
									      inputMnanager mousePosition.
								console log: 'click'.
								node announcer announce: ne ] ] ]
		for: self.

	node announcer when: GBWWStart do: [ :e | clock start ] for: self.
	node announcer when: GBWWStop do: [ :e | clock stop ] for: self.
	node announcer
		when: GBWWRequestTPS
		do: [ :e | clock requestedTps: e requestedValue ]
		for: self.

	node addElement: (reference := GBDrawingTranslation new
			              position: 500 @ 500;
			              yourself).
	node addElement: clock.
	node addElement: orchestrator.
	node addElement: GBDrawSequencer new.
	node addElement: (bg := self lightBlueBackground).
	node addElement: (debug := GBDebugger new).



	(node translation: 500 @ 100) addElement: (sceneTitle := GBText new
			               text: 'scene title';
			               textAlign: 'center';
			               font: '80px Arial';
			               yourself).
	node addElement: (reference := GBDrawingTranslation new
			              position: 500 @ 500;
			              yourself).
	self startLoadBar.
	node triggerElementLast: bg.
	^ node
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> start [

	super start.
	
	self sceneFactory.
	self postMessage: GBWWReady new
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startClip [

	| clip |
	self startTransition: [
			sceneTitle text: 'Clipping'.
			reference addElement: (clip := GBClipperCircle new
					         r: 100;
					         addElement: self octopusFactory).
			reference announcer
				when: GBMouseGlobalMove
				do: [ :e | clip center: e position ]
				for: clip.
			(reference translation: 300 @ 0) addElement: self octopusNextScene ]
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startLoadBar [

	| bar |
	self startTransition: [
			sceneTitle text: 'Loading bar'.
			reference addElement: (bar := GBLoadingBar new
					        min: 0;
					        max: 2000;
					        yourself).

			(reference translation: 300 @ 0) addElement: self loadbarNextScene.
			reference
				addElement: (GBScript new
						 on: GBCalculate;
						 do: [ :ev |
								 bar progress < 2000 ifTrue: [
										 bar progress: bar progress + ev duration ] ];
						 yourself);
				yourself ]
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startLogoScene [

	self startTransition: [
			(reference translation: 300 @ 0) addElement: self logoNextScene.
			(reference translation: 0 @ -350) addElement: (GBText new
					 text: 'click the image to trigger a random tweening rotation';
					 textAlign: 'center';
					 font: '30px serif';
					 yourself).
			sceneTitle text: 'SVG & Tweening'.
			reference addElement: self logoFactory ]
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startPolygonScene [

	self startTransition: [
			reference addElement: self polygonFactory.
			sceneTitle text: 'Polygons'.
			(reference translation: 300 @ 0) addElement: self polygonNextScene ]
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startTransition: aBlock [

	| anim |
	reference addElement: (anim := GBTweenAnimation new
			         translationFrom: reference position
			         to: reference position - (1600 @ 0);
			         duration: 500.0;
			         easing: GBEasing quadIn;
			         yourself).
	anim play.
	reference announcer
		when: GBAnimationFinished
		do: [
				reference position: reference position + (3200 @ 0).
				reference deleteAllChildren.
				reference addElement: (anim := GBTweenAnimation new
						         translationFrom: reference position
						         to: reference position - (1600 @ 0);
						         duration: 500.0;
						         easing: GBEasing quadInOut;
						         yourself).
				anim play.
				aBlock value.
				reference announcer unsubscribe: self ]
		for: self
]
