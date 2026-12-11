Class {
	#name : 'GoLApp',
	#superclass : 'PjFileBasedWebApp',
	#traits : 'StaticComponentHolder',
	#classTraits : 'StaticComponentHolder classTrait',
	#instVars : [
		'clock',
		'reference',
		'model',
		'root'
	],
	#pools : [
		'WebWorkerGlobals'
	],
	#classInstVars : [
		'staticComponents'
	],
	#category : 'KataGameOfLife-PharoJs',
	#package : 'KataGameOfLife-PharoJs'
}

{ #category : 'description' }
GoLApp class >> appClasses [

	<pharoJsSkip>
	^ super appClasses , { WCGameBoxCanvas }
]

{ #category : 'description' }
GoLApp class >> bridgeClientClass [
	<pharoJsSkip>
	
	^ PjZnHostedBrowserBridgeClient
]

{ #category : 'description' }
GoLApp class >> exporterClass [
	<pharoJsSkip>
	
	^ PjFileExporterWithIndexHtml
]

{ #category : 'description' }
GoLApp class >> generateHtmlUsing: html [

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
								with: 'Conway''s Game of Life' ].
					html div
						class: 'card-body';
						with: [
							html div with: [
									self addComponent: (WCGameBoxCanvas on: html) named: #plotter ].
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

							html div
								id: #start;
								class: 'btn btn-primary';
								with: 'Start Clock'.
							html div
								id: #stop;
								class: 'btn btn-primary';
								with: 'Stop Clock'.
							html div
								id: #step;
								class: 'btn btn-primary';
								with: 'Step' ] ] ]
]

{ #category : 'description' }
GoLApp class >> updateHtmlRoot: root [

	<pharoJsSkip>
	root language: 'en'.
	root stylesheet url:
		'https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css'.
	root script url: GBCOIServiceWorker appJsFileName
]

{ #category : 'description' }
GoLApp class >> workers [ 
	^ { GoLAppWW. GBCOIServiceWorker }
]

{ #category : 'initialize-release' }
GoLApp >> start [

	| ww inputManager |
	super start.

	self initializeComponentHolder.
	ww := WebJobWorker createWorker: GoLAppWW.
	inputManager := GBInputManager buffer:
		                (SharedArrayBuffer new: 320 * 4).

	ww announcer
		when: GBWWReady
		do: [ :announcement |
				| job offscreen event |
				offscreen := (self componentNamed: #plotter)
					             transferControlToOffscreen.
				event := GBWWSetupCanvas new
					         canvas: offscreen;
					         inputBuffer: inputManager buffer;
					         yourself.


				job := ww postMessage: event.
				job callbackBlock: [
					inputManager attachToCanvas: (self componentNamed: #plotter) ] ]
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
					 yourself) ]
]
