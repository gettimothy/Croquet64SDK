"
TTriangle is a TPrimitive used to render triangles.

This creates and renders your simple OpenGL triangle. Usually used for testing, but you have to start somewhere...

This was really the first object ever generated in Croquet - pay no attention to the TFlag and the TTeapot. They are lieing.

DAS
"
Class {
	#name : #TTriangle,
	#superclass : #TMesh,
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TTriangle >> initBounds [

	| d1 d2 d3 c1 c2 c3 c radius center v1 v2 v3 |

	v1 := vertexBuffer first.
	v2 := vertexBuffer second.
	v3 := vertexBuffer third.

" Graphics Gems 1 - page 22"

	d1 := (v2-v1) dot: (v2-v1).
	d2 := (v3-v2) dot: (v1- v2).
	d3 := (v1-v3) dot: (v2-v3).
	c1 := d2*d3.
	c2 := d3*d1.
	c3 := d1*d2.
	c := c1+c2+c3.

	radius := ((d1+d2)*(d2+d3)*(d3+d1)/c)sqrt * 0.5.
	center := (((c2+c3)*v1) + ((c3+c1)*v2) + ((c1+c2)*v3))/(2*c).
	boundSphere := TBoundSphere localPosition: center radius: radius.
	boundSphere frame: self.


]

{ #category : #initialize }
TTriangle >> initialize [
	super initialize.
	mode := GLTriangles.
	vertexBuffer := Vector3Array ofSize: 3.
	normalBuffer := Vector3Array ofSize: 3.
	texCoordBuffer := Vector2Array ofSize: 3.
	texCoordBuffer 
		at: 1 put: (Vector2 u: 0.0 v: 1.0);
		at: 2 put: (Vector2 u: 0.0 v: 0.0);
		at: 3 put: (Vector2 u: 1.0 v: 0.0).		
	self faceGroups: {1. #(0 1 2) asIntegerArray}.
	self materialList: {TMaterial new}.
]

{ #category : #render }
TTriangle >> pick: pointer [
	^ pointer 
		pickTriangle: normalBuffer first 
		tri: vertexBuffer first 
		tri: vertexBuffer second 
		tri: vertexBuffer third.
	
		

]

{ #category : #render }
TTriangle >> v1: v1 v2: v2 v3: v3 [
	| normal |
	normal := (v3-v2 cross: v1-v2) normalized.
	normalBuffer atAllPut: normal.
	vertexBuffer
			at: 1 put: v1;
			at: 2 put: v2;
			at: 3 put: v3.
	self boundsChanged
]
