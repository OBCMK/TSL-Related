#Version 7
#BeginDescription
TSL to create Blocking and Splint

"offset X"                                   -> offset for drillings in X direction
"offset Y"                                  -> offset for drillings in Y direction
"angle to rotate"                    -> rotate Coordinate System of drillings with this angle
"module X"                              -> module for drillings in X direction
"module Y"                              -> module for drillings in Y direction
"DM"                                          -> diameter for drillings
"Z Offset"                                  -> move reference line with this value in Z direction
"DM SinkHole"                       -> diameter for sink hole
"Depth SinkHole"                  -> depth for sink hole drillings - always calculated from your two insertion points
"position for sink holes"       -> define position of sink holes along the reference line
"drillings in X"                          -> define numbers of drillings in X direction
"drillings in Y"                          -> define numbers of drillings in Y direction

CHG:  -> 11.09.2006
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords WI
#BeginContents
Unit (1, "mm");

PropDouble pdOffsetX( 0, U(30), T("offset X"));	// offset for drillings in X Direction
PropDouble pdOffsetY( 1, U(30), T("offset Y"));	// offset for drillings in Y Direction
PropDouble pdRotate( 2, U(0), T("angle to rotate"));		// rotate CoordSys with this angle
PropDouble pdModulX( 3, U(30), T("module X"));		// module for Drillings in X Direction
PropDouble pdModulY( 4, U(30), T("module Y"));		// module for Drillings in Y Direction
PropDouble pdDM( 5, U(10),T("DM"));				// diameter for drillings
PropDouble pdZOffset( 6, U(0), T("Z Offset"));		// value to change Z position 
PropDouble pdSHoleDM( 7, U(0), T("DM SinkHole"));	// diameter for sink hole
PropDouble pdSHoleDepth( 8, U(0), T("Depth SinkHole"));		// depth for sink hole

String sPos[] = {T("start"), T("end"), T("both")};
PropString psPos ( 0, sPos, T("position for SinkHoles"));		// define position of sink holes

PropInt pnDrillX( 0, 1, T("drillings in X"));		// numbers of drillings in X
PropInt pnDrillY( 1, 3, T("drillings in Y"));		// numbers of drillings in Y

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }

	PrEntity preOp(T("\nSelect Beams"),Beam());
	if (preOp.go()) { 
		Entity ents[0];
    		ents = preOp.set(); 
    		for (int i=0; i<ents.length(); i++) {
			_Map.setEntity( "BEAM" + i, ents[i]);
		}
	}
	
	_Pt0 = getPoint( T("\n select first Point"));
	_PtG.append( getPoint( T("\n select secound Point")));
}
showDialog();


// erase Instance if there is no Beam in selection
	// bmToUse is array with all beams
Beam bmToUse[0];
for ( int i = 0; i < _Map.length(); i++){
	Entity ent = _Map.getEntity( "BEAM" + i);
	bmToUse.append( (Beam)ent);
}
if ( bmToUse.length() == 0) eraseInstance();

// define reference PLine
PLine plDirection( _ZU);
plDirection.addVertex ( _Pt0);
plDirection.addVertex( _PtG[0]);
plDirection.transformBy( _ZU*pdZOffset);		// transform with Z Value

CoordSys csPLine = plDirection.coordSys();
CoordSys csHelp = csPLine;
csHelp.setToRotation( pdRotate, csPLine.vecX(), csPLine.ptOrg());
csPLine.transformBy( csHelp);					// rotate CoordSys with angle
csPLine.vis(9);
// define own vertors
Vector3d vecPLX = csPLine.vecX();
Vector3d vecPLY = csPLine.vecY();
Vector3d vecPLZ = csPLine.vecZ();

// define startposition and move origin Pline , length for drillings
double dDrillLength = ( _Pt0 - _PtG[0]).length();
plDirection.transformBy( vecPLY*pdOffsetX);
plDirection.transformBy( vecPLZ*pdOffsetY);	

// define arrays for drillings and sickholes
Drill drillAll[0];
Drill drillSHoleStart[0], drillSHoleEnd[0];
// points for loop
Point3d ptDrill = plDirection.ptStart();
Point3d ptLoop = ptDrill;
for (  int i = 0; i < pnDrillX; i++){	// loop in X direction
	for ( int n = 0; n < pnDrillY; n++){	// loop in Y direction
		Drill dLoop( ptLoop, ptLoop + vecPLX*dDrillLength, pdDM/2);
		drillAll.append( dLoop);		// normal drilling and add to array
		// sinkholes depence from _Pt0 and _PtG[0]
		Drill dLoopSHS( ptLoop, ptLoop - vecPLX*pdSHoleDepth, pdSHoleDM/2);
		drillSHoleStart.append( dLoopSHS);	// sinkhole drilling for startpoint and add to array
		Drill dLoopSHE( ptLoop + vecPLX*dDrillLength, ptLoop + vecPLX*(dDrillLength-pdSHoleDepth), pdSHoleDM/2);
		drillSHoleEnd.append( dLoopSHE);	// sinkhole drilling for endpoint and add to array

		ptLoop= ptLoop - vecPLZ*pdModulY;
	}
	ptDrill = ptDrill + vecPLY*pdModulX;
	ptLoop = ptDrill;
}
// loop through all beams and then through all drill arrays
for ( int i = 0; i < bmToUse.length(); i++){
	Beam bmLoop = bmToUse[i];
	for ( int n = 0; n < drillAll.length(); n++){
		Drill drLoop = drillAll[n];
		bmLoop.addTool( drLoop);
	}
	if ( psPos != T("end") && pdSHoleDM != U(0)){	// only for startpoint
		for ( int n = 0; n < drillSHoleStart.length(); n++){
			Drill drLoop = drillSHoleStart[n];
			bmLoop.addTool( drLoop);
		}	
	}
	if ( psPos != T("start") && pdSHoleDM != U(0)){	// only for endpoint
		for ( int n = 0; n < drillSHoleEnd.length(); n++){
			Drill drLoop = drillSHoleEnd[n];
			bmLoop.addTool( drLoop);
		}	
	}
}
// show origin pline
Display dp1(2);
dp1.draw( plDirection);
#End
#BeginThumbnail







#End
