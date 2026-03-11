Class {
	#name : #TLoad3DSMaxTest,
	#superclass : #TestCase,
	#category : #'Croquet-Import'
}

{ #category : #Testing }
TLoad3DSMaxTest >> testNextToken [
	| strm tload ans |
	strm := '*3DSMAX_ASCIIEXPORT	200' readStream.
	tload := TLoad3DSMax basicNew reset.
	ans := tload nextOn: strm.
	self assert: ans first = #T3dsmaxAsciiexport.
	self assert: ans second = '200'.
	self assert: (ans := tload nextOn: strm) first = #EOF.

]

{ #category : #Testing }
TLoad3DSMaxTest >> testNextTokenWithParenthesis [
	| strm tload ans |
	strm := '	*MATERIAL 0 {
		*MATERIAL_NAME "plateau01"
		*LONG 1 2 3 *MULTI 4	5	6
	}' readStream.
	tload := TLoad3DSMax basicNew.
	ans := tload reset nextOn: strm.
	self assert: ans first = #TMaterial.
	self assert: ans second = '0'.

	ans := tload nextOn: strm.
	self assert: ans first = #BEGIN.

	ans := tload nextOn: strm.
	self assert: ans first = #TMaterialName.
	self assert: ans second = '"plateau01"'.

	ans := tload nextOn: strm.
	self assert: ans first = #TLong.
	self assert: ans second = '1 2 3'.

	ans := tload nextOn: strm.
	self assert: ans first = #TMulti.
	self assert: ans second = '4	5	6'.

	ans := tload nextOn: strm.
	self assert: ans first = #END.

	self assert: (ans := tload nextOn: strm) first = #EOF.

]

{ #category : #Testing }
TLoad3DSMaxTest >> testParse [
	| source tree |
	source := '*3DSMAX_ASCIIEXPORT	200'.
	tree := TLoad3DSMax basicNew parse: source readStream.
	self assert: tree first = #T3dsmaxAsciiexport.
	self assert: tree second = '200'.
]

{ #category : #Testing }
TLoad3DSMaxTest >> testParseNesting [
	| source tree |
	source := '
*FIRST 1
*SECOND  2 {
	*THIRD 3 {
		*FOURTH 4
	}
}
*FIFTH 5
'.
	tree := TLoad3DSMax basicNew parse: source readStream.
	self assert: tree first = #TFirst.
	self assert: tree fourth last first = #TFourth.

]

{ #category : #Testing }
TLoad3DSMaxTest >> testParseNesting2 [
	| source tree |
	source := '
*FIRST 1
*SECOND  2 {
	*THIRD 3 {
	}
}
*FIFTH 5
'.
	tree := TLoad3DSMax basicNew parse: source readStream.
	self assert: tree first = #TFirst.
	self assert: tree last = '5'.

]
