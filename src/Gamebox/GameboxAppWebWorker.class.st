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
		'CanvG',
		'WebWorkerGlobals'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'description' }
GameboxAppWebWorker class >> appClasses [

	<pharoJsSkip>
	^ super appClasses , { WCGameBoxCanvas }
]

{ #category : 'description' }
GameboxAppWebWorker class >> appLaunchBlock [

	<pharoJsSkip>
	| appClass |
	appClass := self.
	^ [
		  globalThis importScripts: 'https://cdn.jsdelivr.net/npm/canvg@3.0.11/lib/umd.min.js'.
		  appClass start ] asClosedBlock
]

{ #category : 'description' }
GameboxAppWebWorker class >> bridgeClientClass [
	<pharoJsSkip>
	
	^ PjZnHostedBrowserBridgeClient
]

{ #category : 'description' }
GameboxAppWebWorker class >> exporterClass [
	<pharoJsSkip>
	
	^ PjFileExporterWithIndexHtml
]

{ #category : 'description' }
GameboxAppWebWorker class >> generateHtmlUsing: html [

	<pharoJsSkip>
	html div
		class: 'container';
		with: [
			html div
				class: 'card col-10 mx-auto text-center';
				with: [
					html div
						class: 'card-header';
						with: [
							html heading
								level: 1;
								with: 'GameBox' ].
					html div
						class: 'card-body';
						with: [
							html div with: [
									self
										addComponent: (WCGameBoxCanvas new
												 width: 1000;
												 height: 1000;
												 widthStyle: '400px';
												 heightStyle: '400px';
												 on: html)
										named: #plotter ].
							html div with: [
								html label
									for: 'tps';
									class: 'form-label';
									with: 'TPS: '.
								html inputRange
									min: 1;
									max: 240;
									value: 120;
									class: 'form-range';
									id: 'tps' ].
							html div with: [
								html label
									for: 'timeFactor';
									class: 'form-label';
									with: 'TimeSpeed: '.
								html inputRange
									min: 1;
									max: 1000;
									value: 100;
									class: 'form-range';
									id: 'timeFactor' ].
							html div
								id: #start;
								class: 'btn btn-primary';
								with: 'Start Clock'.
							html div
								id: #stop;
								class: 'btn btn-primary';
								with: 'Stop Clock' ] ] ]
]

{ #category : 'description' }
GameboxAppWebWorker class >> updateHtmlRoot: root [

	<pharoJsSkip>
	root language: 'en'.
	root stylesheet url:
		'https://cdn.jsdelivr.net/npm/canvg@4.0.3/dist/index.min.js'
]

{ #category : 'initialize-release' }
GameboxAppWebWorker >> addShapeTo: aScene [

	| el | 
	aScene addElement: (el := self polygonFactory position:
			       (0 to: 1000) atRandom @ (0 to: 1000) atRandom).
	aScene triggerElementLast: debug
]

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

	| node ref ref2 img |

	img := GBImage new
		       url: 'https://www.svgrepo.com/show/219787/camping-tent.svg';
		       yourself.
	node := GBNode new.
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
			 do: [ :e | self startPolygonScene ]).

	^ node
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
	ref addElement: (GBRotationAnimation new speed: -2).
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
		addElement: (animation := GBRotationAnimation new speed: -3);
		addElement: (GBMouseOverPolygon new points: poly points);
		addElement: (GBMouseClickPolygon new points: poly points);
		addElement: (GBScript new
				 on: GBMouseOverStarted;
				 do: [ :ev | animation speed: 0 ]);
		addElement: (GBScript new
				 on: GBMouseOverEnded;
				 do: [ :ev | animation speed: -3 ]);
		addElement: (GBScript new
				 on: GBMouseElementClicked;
				 do: [ :ev | 
					 | newShape |
					 reference addElement: (newShape := self polygonFactory
								              position:
									              (-500 to: 500) atRandom
									              @ (-500 to: 500) atRandom;
								              yourself).
					 reference triggerElementFirst: newShape ]).
	(ref2 translation: -15 @ 0) addElement: (GBText new
			 text: 'click me';
			 font: '10px serif').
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

	| orchestrator drawEvent bg mouseBuffer mouseEvent |
	drawEvent := GBDrawFullClearSequenceStartOffscreen new yourself.

	orchestrator := GBOchestrator new
		                sequence: {
				                (mouseEvent := GBMouseGlobalMove new).
				                GBCalculate new.
				                GBUpdate new.
				                drawEvent };
		                yourself.
	clock := GBClock new.
	clock requestedTps: 120.
	clock waitUntilIsFinished: orchestrator.

	node := GBNode new.
	node announcer
		when: GBWWSetupCanvas
		do: [ :e |
				drawEvent canvas: e canvas.
				mouseBuffer := Int32Array new: e mouseBuffer ]
		for: self.
	node announcer
		when: GBMouseGlobalMove
		do: [ :e | e position: (mouseBuffer at: 1) @ (mouseBuffer at: 2) ]
		for: self.
	node announcer
		when: GBMouseGlobalMove
		do: [ :e |
				(mouseBuffer at: 3) = 1 ifTrue: [
						| ne |
						ne := GBMouseGlobalClick new position:
							      (mouseBuffer at: 1) @ (mouseBuffer at: 2).
						console log: 'click'.
						node announcer announce: ne.
						mouseBuffer at: 3 put: 0 ] ]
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
	node addElement: (debug := GBDebugger new).

	node addElement: (bg := self lightBlueBackground).
	node triggerElementFirst: bg.
	(node translation: 500 @ 100) addElement: (sceneTitle := GBText new
			               text: 'scene title';
			               textAlign: 'center';
			               font: '80px Arial';
			               yourself).
	self startLoadBar.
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
	reference deleteAllChildren.
	sceneTitle text: 'Clipping'.
	reference addElement: (clip := GBClipperCircle new
			         r: 100;
			         addElement: self octopusFactory).
	reference announcer
		when: GBMouseGlobalMove
		do: [ :e | clip center: e position ]
		for: clip.
	(reference translation: 300 @ 0) addElement: self octopusNextScene
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startLoadBar [

	| bar tasks |
	reference deleteAllChildren.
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
		yourself
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startLogoScene [

	reference deleteAllChildren.
	sceneTitle text: 'SVG'.
	reference addElement: self logoFactory
]

{ #category : 'as yet unclassified' }
GameboxAppWebWorker >> startPolygonScene [

	reference deleteAllChildren.
	reference addElement: self polygonFactory.
	sceneTitle text: 'Polygons'.
	(reference translation: 300 @ 0) addElement: self polygonNextScene
]
