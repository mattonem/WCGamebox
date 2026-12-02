Class {
	#name : 'GameboxApp',
	#superclass : 'PjFileBasedWebApp',
	#traits : 'StaticComponentHolder',
	#classTraits : 'StaticComponentHolder classTrait',
	#pools : [
		'WebWorkerGlobals'
	],
	#classInstVars : [
		'staticComponents'
	],
	#category : 'Gamebox',
	#package : 'Gamebox'
}

{ #category : 'description' }
GameboxApp class >> appClasses [

	<pharoJsSkip>
	^ super appClasses , { WCGameBoxCanvas }
]

{ #category : 'description' }
GameboxApp class >> bridgeClientClass [
	<pharoJsSkip>
	
	^ PjZnHostedBrowserBridgeClient
]

{ #category : 'description' }
GameboxApp class >> exporterClass [
	<pharoJsSkip>
	
	^ PjFileExporterWithIndexHtml
]

{ #category : 'description' }
GameboxApp class >> generateHtmlUsing: html [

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
GameboxApp class >> updateHtmlRoot: root [

	<pharoJsSkip>
	root language: 'en'.
	root stylesheet url:
		'https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css'.
	root script url: GBCOIServiceWorker appJsFileName.
]

{ #category : 'description' }
GameboxApp class >> workers [
	^ { GBCOIServiceWorker }
]

{ #category : 'initialize-release' }
GameboxApp >> addShapeTo: aScene [

	| el |
	aScene addElement: (el := self polygonFactory position:
			       (0 to: 1000) atRandom @ (0 to: 1000) atRandom).
	aScene triggerElementLast: debug
]

{ #category : 'description' }
GameboxApp class >> workers [ 

	^ { GameboxAppWebWorker }
]

{ #category : 'initialize-release' }
GameboxApp >> start [

	| ww clock mouseBuffer mouseArray |
	super start.

	self initializeComponentHolder.
	ww := WebJobWorker createWorker: GameboxAppWebWorker.
	mouseBuffer := SharedArrayBuffer new: 64.
	mouseArray := Int32Array new: mouseBuffer.
	ww announcer
		when: GBWWReady
		do: [ :announcement |
				| job offscreen event |
				offscreen := (self componentNamed: #plotter)
					             transferControlToOffscreen.
				event := GBWWSetupCanvas new
					         canvas: offscreen;
					         mouseBuffer: mouseBuffer;
					         yourself.

				job := ww postMessage: event.
				job callbackBlock: [
						console log: 'canvas set'.
						ww postMessage: GBWWStart new ] ]
		for: self.
	(document getElementById: #start)
		addEventListener: #click
		block: [ ww postMessage: GBWWStart new ].
	(document getElementById: #stop)
		addEventListener: #click
		block: [ ww postMessage: GBWWStop new ].

	(document getElementById: #tps) addEventListener: #input block: [
			ww postMessage: (GBWWRequestTPS new
					 requestedValue: (document getElementById: #tps) value;
					 yourself) ].
	(document getElementById: #timeFactor)
		addEventListener: #input
		block: [
				ww postMessage: (GBWWRequestTimeFactor new
						 timeFactor:
							 (document getElementById: #timeFactor) value asInteger / 100;
						 yourself) ].
	(self componentNamed: #plotter) onMouseMoveDo: [ :event |
			mouseArray
				at: 1 put: event x;
				at: 2 put: event y ].
	(self componentNamed: #plotter) onMouseClickDo: [ :event |
		mouseArray at: 3 put: 1 ].
	clock start
]
