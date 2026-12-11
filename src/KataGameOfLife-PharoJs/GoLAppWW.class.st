Class {
	#name : 'GoLAppWW',
	#superclass : 'WebJobWorker',
	#instVars : [
		'clock',
		'reference',
		'model',
		'root',
		'drawEvent'
	],
	#category : 'KataGameOfLife-PharoJs',
	#package : 'KataGameOfLife-PharoJs'
}

{ #category : 'as yet unclassified' }
GoLAppWW >> onMessage: aMessage [
	root announcer announce: aMessage.
	^ true
]

{ #category : 'as yet unclassified' }
GoLAppWW >> prepBoard [

	| manager tempNode tasks loading |
	manager := GBTaskSequenceManager new.
	tempNode := GBDrawingTranslation new
		            position: -10 * model height @ (-10 * model width);
		            yourself.
	tasks := OrderedCollection new.
	model cellsDoWithPositon: [ :aCell :position |
			tasks add: [
					(tempNode translation: 20 @ 20 * position) addElement:
						(GBGoLCell new
							 model: aCell;
							 yourself) ] ].
	(reference translation: 10 @ 0) addElement:
		(loading := GBLoadingBar new
			            max: tasks size;
			            yourself).
	manager
		sequence: tasks;
		inBetweenDo: [ 
			loading progressInc ];
		onFinishDo: [
				reference deleteAllChildren.
				reference addElement: tempNode ].
	root announcer
		when: GBWWSetupCanvas
		do: [ :e | manager do ]
		for: self
]

{ #category : 'as yet unclassified' }
GoLAppWW >> randomColor [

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
GoLAppWW >> sceneFactory [

	| orchestrator mouseEvent ticker inputMnanager |
	drawEvent := GBDrawFullClearSequenceStartOffscreen new yourself.
	ticker := GBScript new
		          on: GBCalculate;
		          do: [ model step ];
		          yourself.
	mouseEvent := GBMouseGlobalMove new.
	orchestrator := GBOchestrator new
		                sequence: {
				                GBCalculate new.
				                GBUpdate new.
				                drawEvent };
		                yourself.
	clock := GBClock new.
	clock requestedTps: 60.
	root := GBNode new.
	root announcer
		when: GBWWSetupCanvas
		do: [ :e |
				drawEvent canvas: e canvas.
				inputMnanager := GBInputManager buffer: e inputBuffer.
				clock start ]
		for: self.
	root announcer
		when: GBUpdate
		do: [ :e |
				inputMnanager mousePosition = mouseEvent position ifFalse: [
						mouseEvent position: inputMnanager mousePosition.
						root announcer announce: mouseEvent ] ]
		for: self.
	root announcer
		when: GBUpdate
		do: [ :e |
				inputMnanager drainEventsDo: [ :type :code |
						type = 1 ifTrue: [
								| ne |
								ne := GBMouseGlobalClick new position:
									      inputMnanager mousePosition.
								root announcer announce: ne ] ] ]
		for: self.
	root announcer
		when: GBWWStart
		do: [ :e | root addElement: ticker ]
		for: self.
	root announcer
		when: GBWWStop
		do: [ :e | root removeElement: ticker ]
		for: self.
	root announcer
		when: GBWWRequestTPS
		do: [ :e | clock requestedTps: e requestedValue ]
		for: self.
	root addElement: (reference := GBDrawingTranslation new
			              position: 200 @ 200;
			              yourself).
	root addElement: clock.
	root addElement: orchestrator.
	root addElement: GBDrawSequencer new.

	self prepBoard.


	^ root
]

{ #category : 'initialize-release' }
GoLAppWW >> start [

	| scene |
	super start.
	model := GameOfLife col: 20 row: 20.
	scene := self sceneFactory.
	self postMessage: GBWWReady new
]
