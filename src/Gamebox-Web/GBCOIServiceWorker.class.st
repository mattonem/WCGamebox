Class {
	#name : 'GBCOIServiceWorker',
	#superclass : 'WebWorker',
	#instVars : [
		'credentialless'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#category : 'Gamebox-Web-Workers',
	#package : 'Gamebox-Web',
	#tag : 'Workers'
}

{ #category : 'service worker' }
GBCOIServiceWorker >> deregister [

	| registration promise |
	registration := globalThis js_at: #registration.
	promise := (registration unregister)
		           then: [
			           (globalThis js_at: #clients) matchAll then: [ :clients |
				           clients do: [ :client |
					           client navigate: (client js_at: #url) ] ] ].
	promise catch: [ :error |
		self
			reject: error
			withMessage: 'COI service worker deregistration failed:' ]
]

{ #category : 'service worker' }
GBCOIServiceWorker >> handleFetchEvent: anEvent [

	| request fetchPromise |
	request := anEvent js_at: #request.
	((request js_at: #cache) = 'only-if-cached'
	 and: [ (request js_at: #mode) ~= 'same-origin' ]) ifTrue: [ ^ self ].

	credentialless
		ifTrue: [
			(request js_at: #mode) = 'no-cors' ifTrue: [
				request := (globalThis js_at: #Request)
					           new: request
					           with: { (#credentials -> 'omit') } asJsObject ] ].

	fetchPromise := (globalThis fetch: request)
		                then: [ :response |
		                self responseWithCOIHeaders: response ].
	anEvent respondWith: (fetchPromise catch: [ :error |
			 self
				 reject: error
				 withMessage: 'COI service worker fetch failed:' ])
]

{ #category : 'service worker' }
GBCOIServiceWorker >> handleMessageEvent: anEvent [

	| message |
	message := anEvent js_at: #data.
	message isNil ifTrue: [ ^ self ].
	(message js_at: #type) = 'deregister'
		ifTrue: [ ^ self deregister ].
	(message js_at: #type) = 'coepCredentialless'
		ifTrue: [ credentialless := message js_at: #value ]
]

{ #category : 'page registration' }
GBCOIServiceWorker >> handleRegistration: aRegistration serviceWorker: aServiceWorker config: aConfig [

	(aConfig js_at: #quiet) ifFalse: [
		(globalThis js_at: #console)
			log: 'COOP/COEP service worker registered'
			with: (aRegistration js_at: #scope) ].
	aRegistration
		addEventListener: 'updatefound'
		block: [
			(aConfig js_at: #quiet) ifFalse: [
				(globalThis js_at: #console)
					log: 'Reloading to apply the COOP/COEP service worker update.' ].
			aConfig doReload ].
	((aRegistration js_at: #active) isNotNil
	 and: [ (aServiceWorker js_at: #controller) isNil ]) ifTrue: [
		(aConfig js_at: #quiet) ifFalse: [
			(globalThis js_at: #console)
				log: 'Reloading to activate the COOP/COEP service worker.' ].
		aConfig doReload ]
]

{ #category : 'logging' }
GBCOIServiceWorker >> log: aMessage ifQuiet: aConfig [

	(aConfig js_at: #quiet) ifFalse: [
		(globalThis js_at: #console) log: aMessage ]
]

{ #category : 'page registration' }
GBCOIServiceWorker >> registerServiceWorker [

	| windowObject config customConfig serviceWorker controller |
	windowObject := globalThis js_at: #window.
	config := {
		(#shouldRegister -> [ true ]).
		(#shouldDeregister -> [ false ]).
		(#coepCredentialless -> [
			 (windowObject js_at: #chrome) isNil
				 and: [ (windowObject js_at: #netscape) isNil ] ]).
		(#doReload -> [ windowObject location reload ]).
		(#quiet -> false) } asJsObject.
	customConfig := windowObject js_at: #coi.
	customConfig isNil ifFalse: [
		(globalThis js_at: #Object) assign: config with: customConfig ].

	serviceWorker := (globalThis js_at: #navigator) js_at: #serviceWorker.
	serviceWorker isNil ifFalse: [
		controller := serviceWorker js_at: #controller.
		controller isNil ifFalse: [
			controller postMessage: {
				(#type -> 'coepCredentialless').
				(#value -> config coepCredentialless) }
				asJsObject.
			config shouldDeregister ifTrue: [
				controller postMessage: { (#type -> 'deregister') } asJsObject ] ] ].

	(windowObject js_at: #crossOriginIsolated) ~= false ifTrue: [ ^ self ].
	config shouldRegister ifFalse: [ ^ self ].

	(windowObject js_at: #isSecureContext) ifFalse: [
		self
			log: 'COOP/COEP service worker requires a secure context.'
			ifQuiet: config.
		^ self ].
	serviceWorker isNil ifTrue: [ ^ self ].
	self registerServiceWorker: serviceWorker config: config
]

{ #category : 'page registration' }
GBCOIServiceWorker >> registerServiceWorker: aServiceWorker config: aConfig [

	| document currentScript scriptUrl promise |
	document := globalThis js_at: #document.
	currentScript := document js_at: #currentScript.
	(currentScript isNil or: [
		 (currentScript js_at: #src) isNil ]) ifTrue: [
		(globalThis js_at: #console)
			error: 'COI service worker could not determine its script URL.'.
		^ self ].
	scriptUrl := currentScript js_at: #src.
	promise := (aServiceWorker register: scriptUrl) then: [ :registration |
		self
			handleRegistration: registration
			serviceWorker: aServiceWorker
			config: aConfig ].
	promise catch: [ :error |
		(aConfig js_at: #quiet) ifFalse: [
			(globalThis js_at: #console)
				error: 'COOP/COEP service worker registration failed:'
				with: error ] ]
]

{ #category : 'errors' }
GBCOIServiceWorker >> reject: anError withMessage: aMessage [

	(globalThis js_at: #console) error: aMessage with: anError.
	^ (globalThis js_at: #Promise) reject: anError
]

{ #category : 'service worker' }
GBCOIServiceWorker >> responseWithCOIHeaders: aResponse [

	| headers responseOptions |
	(aResponse js_at: #status) = 0 ifTrue: [ ^ aResponse ].
	headers := (globalThis js_at: #Headers)
		           new: (aResponse js_at: #headers).
	headers
		set: 'Cross-Origin-Embedder-Policy'
		with: (credentialless
				 ifTrue: [ 'credentialless' ]
				 ifFalse: [ 'require-corp' ]);
		set: 'Cross-Origin-Opener-Policy'
		with: 'same-origin'.
	credentialless ifFalse: [
		headers
			set: 'Cross-Origin-Resource-Policy'
			with: 'cross-origin' ].
	responseOptions := {
		(#status -> (aResponse js_at: #status)).
		(#statusText -> (aResponse js_at: #statusText)).
		(#headers -> headers) } asJsObject.
	^ (globalThis js_at: #Response)
		  new: (aResponse js_at: #body)
		  with: responseOptions
]

{ #category : 'start-stop' }
GBCOIServiceWorker >> start [

	(globalThis hasOrInheritsProperty: #window)
		ifFalse: [ self startServiceWorker ]
		ifTrue: [ self registerServiceWorker ]
]

{ #category : 'service worker' }
GBCOIServiceWorker >> startServiceWorker [

	credentialless := false.
	globalThis
		addEventListener: 'install'
		block: [ :event | event waitUntil: globalThis skipWaiting ].
	globalThis
		addEventListener: 'activate'
		block: [ :event | event waitUntil: globalThis clients claim ].
	globalThis
		addEventListener: 'message'
		block: [ :event | self handleMessageEvent: event ].
	globalThis
		addEventListener: 'fetch'
		block: [ :event | self handleFetchEvent: event ]
]
