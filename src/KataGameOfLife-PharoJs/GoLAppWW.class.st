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
		            position:  (-10 * model height ) @ (-10 * model width);
		            yourself.
	tasks := OrderedCollection new.
	model cellsDoWithPositon: [ :aCell :position |
			tasks add: [
					(tempNode translation: 20 @ 20 * position) addElement:
						(GBGoLCell new
							 model: aCell;
							 yourself) ] ].
	(reference translation: 0 @ 0) addElement:
		(loading := GBLoadingBar new
			            max: tasks size;
			            yourself).
	manager
		sequence: tasks;
		inBetweenDo: [
				loading progressInc.
				root announcer announce: drawEvent ];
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

	| orchestrator mouseEvent mouseBuffer ticker |
	drawEvent := GBDrawFullClearSequenceStartOffscreen new yourself.
	ticker := GBScript new
		          on: GBCalculate;
		          do: [ model step ];
		          yourself.
	orchestrator := GBOchestrator new
		                sequence: {
				                (mouseEvent := GBMouseGlobalMove new).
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
				mouseBuffer := Int32Array new: e mouseBuffer.
				clock start ]
		for: self.
	root announcer
		when: GBMouseGlobalMove
		do: [ :e | e position: (mouseBuffer at: 1) @ (mouseBuffer at: 2) ]
		for: self.
	root announcer
		when: GBMouseGlobalMove
		do: [ :e |
				(mouseBuffer at: 3) = 1 ifTrue: [
						| ne |
						ne := GBMouseGlobalClick new position:
							      (mouseBuffer at: 1) @ (mouseBuffer at: 2).
						console log: 'click'.
						root announcer announce: ne.
						mouseBuffer at: 3 put: 0 ] ]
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
			              position: 250 @ 250;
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
	model := GameOfLife col: 10 row: 10.
	scene := self sceneFactory.
	self postMessage: GBWWReady new
]
