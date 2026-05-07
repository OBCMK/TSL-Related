#Version 7
#BeginDescription
Adds holes to top and bottom plates.
V1.4

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  AH-Holes
// Description	:  Adds holes to top and bottom plates. 
// Author		:  DRT.
// Date			:  April 2006
// Version           :  1.4
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 22/11/06	DRT			No holes now allowed in end zone of floor beams.
//							Offset enabled for floors to shift hole along width of beam.
// 29/11/06	DRT			Holes are now stored in beam submap called "holes".
// #########################################################################

// ---------------------------------------------------------------------------------------------------------------------------------------
// Unit Definitions
// ---------------------------------------------------------------------------------------------------------------------------------------
Unit(1,"mm"); // script uses mm

// ---------------------------------------------------------------------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------------------------------------------------------------------
PropInt nGridSize(0, 100, "Grid Size");
PropInt nXOffset(1,0,"X Offset");
PropInt nYOffset(2,0,"Y Offset");
PropDouble dRadius(0,20,"Radius");
PropDouble dFloorOffset(1,0, "Floor offset (from centre)");

// ---------------------------------------------------------------------------------------------------------------------------------------
// On Insert....
// ---------------------------------------------------------------------------------------------------------------------------------------
if (_bOnInsert) {
	_Pt0 = getPoint("Layout point");
	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run

		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability	
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
		
		// Make the insertion point the origin of the first element selected.
		if (_Element.length() == 0) {
			// No elements selected then blow this instance away!
			eraseInstance();
		}
		
		// Allow user to change property values.
		showDialog();
	}
	return;
}

// Draw circle showing initial point.
Display disp(-1);
Point3d ptStart = _Pt0+_XW*nXOffset+_YW*nYOffset;
PLine plStart = PLine(_ZW);
plStart.createCircle(ptStart, _ZW, U(20));
disp.draw(plStart);

// Read through elements and apply holes.
for(int i = 0; i < _Element.length(); i++) {
	Element el = _Element[i];
	// Find top plate of the element.
	// Define coordinate system.
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	Beam bmBeams[] = el.beam();
	int wall =0, floor = 0;
	String arWallHoleBeamIds[] = {"4","32"};
	String arFloorHoleBeamIds[] = {"41145","41147","4101","41143","41141"};
	for(int j=0;j<bmBeams.length();j++){
		// See if this is one of the wall beam types we need to put holes in.
	 	if (arWallHoleBeamIds.find(bmBeams[j].hsbId()) != -1){
			wall = TRUE;
		}
		else {
			// See if this is one of the floor beam types we need to put holes in.
		 	if (arFloorHoleBeamIds.find(bmBeams[j].hsbId())==-1){
				continue;
			}
			else {
				floor = TRUE;
			}
		}
		Beam bm = bmBeams[j];
	
		// add holes to top and bottom plates.
		Body body = bm.realBody();

		Vector3d vec = bm.vecX().crossProduct(_ZW);

		// Work out position of this beam on the grid.
		double distance = vec.dotProduct(bm.ptCen() - ptStart);
		Point3d ptMinBm =bm.ptRef() + bm.dLMin()*bm.vecX();
		Point3d ptMaxBm = bm.ptRef() + bm.dLMax()*bm.vecX();
		Point3d ptBeamStart, ptBeamEnd;
		Vector3d beamVectorX;
		Vector3d beamVectorY;
		if (Vector3d(ptMinBm - ptStart).length() < Vector3d(ptMaxBm - ptStart).length()){
			ptBeamStart = ptMinBm;
			ptBeamEnd = ptMaxBm;
			beamVectorX = Vector3d(bm.vecX());
		}
		else {
			ptBeamStart = ptMaxBm;
			ptBeamEnd = ptMinBm;
			beamVectorX = Vector3d(-bm.vecX());
		}
		beamVectorY = beamVectorX.crossProduct(_ZW);
		
		// Find where grid starts on the beam.
		int distance2 = beamVectorX.dotProduct(ptBeamStart - ptStart);
		int nSpace = nGridSize;
		int remainder = distance2 % nSpace;
		
		// Don't put a hole within the end zone of a floor beam.
		double dEndZone = dRadius;
		if (floor) {
			dEndZone = bm.dW();//+dRadius;
		}
		
		// Calculate the first hole position on the beam.
		Point3d ptHole = ptBeamStart + beamVectorX * (nGridSize - remainder ) ;
		if (floor){
			ptHole = ptHole + beamVectorY*dFloorOffset;
		}
		Map beamMap();
		while (beamVectorX.dotProduct(ptBeamEnd - ptHole) > dEndZone) {
			// Make sure a hole does not sit in the end zone.
			if (beamVectorX.dotProduct(ptHole - ptBeamStart) > dEndZone){
				Point3d ptActualHole = ptHole+_ZW*bm.dD(_ZW)/2;
				Drill tlHole(ptActualHole,-_ZW,bm.dD(_ZW),dRadius);
				bm.addTool(tlHole);
				beamMap.appendPoint3d("Hole", ptActualHole);
			}
			ptHole+=nGridSize * beamVectorX;
		}
		bm.setSubMap("holes", beamMap);
//		Map newMap = bm.subMap("Holes");
//		int p = 0;
//		while (newMap.hasPoint3d(p)){
//			Point3d point = newMap.getPoint3d(p);
//			point.vis(2);
//			p++;
//		}

	}
}



#End
#BeginThumbnail




#End
