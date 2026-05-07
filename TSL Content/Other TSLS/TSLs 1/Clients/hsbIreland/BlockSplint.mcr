#Version 7
#BeginDescription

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

PropDouble pdWidth( 0, U(0),T("Width/ 0 =Joist"));				//width for Beam orMetallPart; 0 == like Joist
PropDouble pdHeight( 1, U(0),T("Height/ 0 =Joist"));			//height for Beam orMetallPart; 0 == like Joist
PropDouble pdOverlapLeft( 2, U(100), T("Overlap Left"));		//value for overlapping on left side; direction depence from PLine
PropDouble pdOverlapRight( 3, U(100), T("Overlap Right"));	//value for overlapping on right side; direction depence from PLine
PropDouble pdZOffset( 4, U(0), T("Z Offset"));					//value to change Z position 
PropDouble pdBlockOffset ( 5, U(0), T("Offset Blocking"));		//value to move Blocking position to reference PLine
PropDouble pdGapToSplint ( 6, U(0), T("Gap to Splint"));
PropDouble pdGapToJoist ( 7, U(0), T("Gap to Joist"));

String sType[] = {T("Blocking"), T("Splint"), T("Splint&Blocking")};
PropString psType ( 0, sType, T("Select Type"));
String sFirstLast[] = {T("Yes"),T("No")};
PropString psFirstLast ( 1, sFirstLast, T("toggle out first and last Beam"));
String sMaterial[] = { T("Beam"), T("Metall")};
PropString psMaterial ( 2, sMaterial, T("select used Material"));
String sLeftRight[] = { T("Left"), T("Right"), T("Both")};
PropString psLeftRight ( 3, sLeftRight, T("Side for Splints"));
String sNoYes[] = { T("No"), T("Yes")};
PropString psSplitJoist( 4, sNoYes, T("split Joists"));
PropString psShowTSL( 5, sNoYes, T("show debug display"));

PropInt pnNumBlock( 0, 1, T("number of Blockings"));			//to create more than 1 Beam for Blocking
PropInt pnColorBlock ( 1, 3, T("color for Blocking"));
PropInt pnColorSplint ( 2, 3, T("color for Splints"));

String sBeamID = "1100110";
double dBeamMinLength = U(10);								//minimal length for block and splint beams

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }

	PrEntity preOp(T("\nSelect Beams"),Beam());
	if (preOp.go()) { 
		Entity ents[0];
    		ents = preOp.set(); 
    		for (int i=0; i<ents.length(); i++) {
			_Beam.append ( (Beam)ents[i]);
		}
	}
	
	_Pt0 = getPoint( T("\n select first Point"));
	_PtG.append( getPoint( T("\n select secound Point")));
}
showDialog();
// erase Instance if there is no Beam in selection
	// _Beam is array with all joists
if ( _Beam.length() == 0) eraseInstance();

// if width or height is 0 -> take size from Joist[0]
if ( pdWidth == 0) pdWidth.set( _Beam[0].dW());
if ( pdHeight == 0) pdHeight.set( _Beam[0].dH());

// move points on same Z position like joists
_Pt0 = Line( _Pt0, _ZW).closestPointTo( _Beam[0].ptCen());
_PtG[0] = Line( _PtG[0], _ZW).closestPointTo( _Beam[0].ptCen());

// define reference PLine and also as Line for intersection with Plane
PLine plDirection ( _Pt0, _PtG[0]);
Line liDirection (  _Pt0, _PtG[0]);
liDirection.transformBy( _ZW*pdZOffset);
CoordSys csPLine = plDirection.coordSys();
Vector3d vecPLX = csPLine.vecX();
Vector3d vecPLY = csPLine.vecY();
Vector3d vecPLZ = csPLine.vecZ();

// define Codes for Beams -> BLO for Blocking // SPL for Splint
// always with handle from TSL if there are more than 1 TSL on same beams
String sCodes[] = { "BLO", "SPL"};
String sBmCodeBlock = "BLO;" + _ThisInst.handle();
String sBmCodeSplint = "SPL;" + _ThisInst.handle();

// search in Beam groups for existing beams
Group grAll[] = _Beam[0].groups();

for ( int i = 0; i < grAll.length(); i++){
	Beam bmHelp;
	// collect all beams in this group
	Entity entBM[] = grAll[i].collectEntities( 1, bmHelp, _kModelSpace);
	// loop through beam array
	for ( int n = 0; n < entBM.length(); n++){
		Beam bmLoop = (Beam) entBM[n]; 
		// beams for Blocking orSplint will be erased
		String sBmCode = bmLoop.name( "beamcode").token(0);
		String sHandle = bmLoop.name( "beamcode").token(1);
		if ( sCodes.find( sBmCode) >= 0 && sHandle == "") bmLoop.dbErase();
		// look in beamCode for handle of TSL
		if ( _ThisInst.handle() != ""){
		if ( bmLoop.name( "beamcode").token( 1) == _ThisInst.handle()){
			// loop to find splitted joists
			if ( sCodes.find( sBmCode) >= 0) bmLoop.dbErase();
			for ( int c = 0; c < entBM.length(); c++){
				Beam bmLoop1 = (Beam)entBM[c];
				// a secound one with the same beamCode will be joined with the first one
				if ( bmLoop1.name( "beamcode").token( 1) == _ThisInst.handle()){
					if ( bmLoop.name( "beamcode").token(0) == bmLoop1.name( "beamcode").token(0)){
						bmLoop.dbJoin( bmLoop1);
					}
				}
			}
			}
		}
	}
}

// sort function in PLine direction and add to a new Array
Beam bmSort[ _Beam.length()];
for ( int i = 0; i < _Beam.length(); i++){
	Point3d ptBm1Cen = Line( _Beam[i].ptCen(), vecPLZ).closestPointTo( plDirection.ptStart());
	double dDistBm1 = ( plDirection.ptStart() - ptBm1Cen).length();
	int nPos;
	for ( int n = 0 ; n < _Beam.length(); n++){
		Point3d ptBm2Cen = Line( _Beam[n].ptCen(), vecPLZ).closestPointTo( plDirection.ptStart());
		double dDistBm2 = ( plDirection.ptStart() - ptBm2Cen).length();
		if ( dDistBm2 <= dDistBm1){
			nPos = nPos + 1;
		}
	}
	bmSort[ nPos - 1] = _Beam[i];
}
// define reference Plane with reference PLine -> for intersetion function
Plane paCutBeam ( _Pt0, csPLine.vecZ());
// maps to collect all intersecting points
Map mpSplint[0], mpBlock[0];
// loop to find intersecting points from Plane with different Lines from beams
	// for each side of beam i will get a intersection point with reference Plane
	// for Blocking the Points between the Joists will be saved; also the Vectores and the loop Beam will be saved
	// for Splint the Points on the left and right side of  the Joist will be saved; also the Vectores and the loop Beam will be saved
for ( int i = 0; i < bmSort.length(); i++){
	Point3d ptBmCenter = bmSort[i].ptCen();
	Vector3d vecBmX = bmSort[i].vecX();
	Vector3d vecBmY = bmSort[i].vecY();
	Vector3d vecBmZ = bmSort[i].vecZ();
	
	double dBmWidth = bmSort[i].dD( vecPLZ);
	double dBmHeight = bmSort[i].dH();
	// define intersection from Beam with reference Plane
	Body bdBeam = bmSort[i].envelopeBody();
	PlaneProfile ppBeam = bdBeam.getSlice( paCutBeam);
	// get first pline from planeprofile and write the intersection between reference line and pline to point array
	PLine plBeamAll[] = ppBeam.allRings();
	if ( plBeamAll.length() == 0) break;
	Point3d ptBeamAll[] = plBeamAll[0].intersectPoints( liDirection);
	
	// define line for each side of beam and transform it with Prop Z Offset
	Line liLeft ( ptBeamAll[0], vecBmX);//ptBmCenter + vecBmY*( dBmWidth/2), vecBmX
	liLeft.transformBy( _ZW*pdZOffset);
	Line liRight ( ptBeamAll[1], vecBmX);//ptBmCenter - vecBmY*( dBmWidth/2), vecBmX
	liRight.transformBy( _ZW*pdZOffset);
	
	// set the intersection points with reference Plane
	Point3d ptLeft = liLeft.intersect( paCutBeam, 0);
	Point3d ptRight = liRight.intersect( paCutBeam, 0);
	ptLeft.vis( 5); ptRight.vis(4);
	// save Points for Blocking in declarated Map
	if ( psType != T("Blocking")){
		Map mpLoop;
		mpLoop.setPoint3d ( "LEFT", ptLeft);
		mpLoop.setPoint3d ( "RIGHT", ptRight);
		mpLoop.setVector3d ( "VECLEFT", vecBmY);
		mpLoop.setVector3d ( "VECRIGHT", -vecBmY);
		mpLoop.setEntity( "BEAM", bmSort[i]);
		mpSplint.append( mpLoop);
	}
	// save Points for Splint in declarated Map
	if ( psType != T("Splint")){		
		Plane paLeft ( ptLeft , -vecBmY);
		Plane paRight ( ptRight , vecBmY);

		Point3d ptPlaLeft = liDirection.intersect( paLeft, 0);
		Point3d ptPlaRight = liDirection.intersect( paRight, 0);
			
		Map mpLoop1;
		mpLoop1.setPoint3d ( "LEFT", ptPlaLeft);
		mpLoop1.setPoint3d ( "RIGHT", ptPlaRight);
		mpLoop1.setVector3d ( "VECLEFT", vecBmY);
		mpLoop1.setVector3d ( "VECRIGHT", -vecBmY);
		mpLoop1.setEntity( "BEAM", bmSort[i]);
		mpBlock.append( mpLoop1);
	}
}
// array for all new Blocking and Splinting beams
Beam bmBlock[0], bmSplint[0];
// loop to create beams for blocking
for ( int i = 0; i < mpBlock.length(); i++){
	int nNext = i +1;		// index for next entry in loop map
	Point3d ptBm1 = mpBlock[i].getPoint3d ( "LEFT");
	Point3d ptBm2 = mpBlock[i].getPoint3d ( "RIGHT");
	// read beam entity from array map
	Entity entBeam = mpBlock[i].getEntity( "BEAM");
	Beam bmUsed = (Beam) entBeam;
	Beam bmNew;
	// check if index is available
	if ( nNext <= ( mpBlock.length() - 1)) {
		// read datas from next beam
		Point3d ptBm3 = mpBlock[i +1].getPoint3d ( "LEFT");
		// case more than one joist
			// if there are more than one joist next to each other the first one can't be used
			// check points X and Y from map -> shouldn't be on the same position
				//XXXXX__reportMessage("\nX_" + i + "//" +  ptBm2.X() + "==" + ptBm3.X());
				//XXXXX__reportMessage("\nY_" + i + "//" +  ptBm2.Y() + "==" + ptBm3.Y());
				//XXXXX__reportMessage( "\n" + (ptBm2 - ptBm3).length());
		if ( (ptBm2 - ptBm3).length() > dBeamMinLength){
			Entity entBeam1 = mpBlock[i + 1].getEntity( "BEAM");
			Beam bmUsed1 = (Beam) entBeam1;
			// value to create offset for more than one blocking
			double dOffset = 0;
			// loop trough the number of blocking
			for ( int n = 0; n < pnNumBlock; n++){
				// double with offset values in length direction to make intersection with joist or splint sure 
				double dStartOffset = U(30);
				double dLoopLength = ((ptBm2 - vecPLX*dStartOffset )- ptBm3).length() + dStartOffset ;
				// create blocking beam
				bmNew.dbCreate( ptBm2 - vecPLX*dStartOffset + vecPLZ*(pdBlockOffset + dOffset), vecPLX, vecPLZ, vecPLY, dLoopLength, pdWidth, pdHeight, 1, 0,0);
				// add to offset value witdh of beam
				dOffset = dOffset + pdWidth;
				// set datas of beam
				bmNew.setMaterial( bmUsed.material());
				bmNew.setBeamCode( sBmCodeBlock);
				bmNew.setName( bmUsed.name());
				bmNew.setHsbId( sBeamID);
				bmNew.setColor( pnColorBlock);
				bmNew.assignToGroups( bmUsed);
				// add blocking beam to array -> array will later be used for stretch routine
				bmBlock.append( bmNew);
			}
		}
	}
}
// loop to create splint beams
for ( int i = 0; i < mpSplint.length(); i++){
	int nNext = i + 1;		// index for next entry in loop map
	int nBefor = i - 1;		// index for previous entry in loop map
	// read beam entity from array map
	Entity entBeam = mpSplint[i].getEntity( "BEAM");
	Beam bmUsed = (Beam) entBeam;
	Vector3d vecBmUX = bmUsed.vecX();
	Vector3d vecBmUZ = bmUsed.vecZ();
	// get points and vector
	Point3d ptBm1 = mpSplint[i].getPoint3d ( "LEFT");
	Vector3d vecBm1 = mpSplint[i].getVector3d ( "VECLEFT");
	Point3d ptBm2 = mpSplint[i].getPoint3d ( "RIGHT");
	Vector3d vecBm2 = mpSplint[i].getVector3d ( "VECRIGHT");
	// define new beam and length of it with PROP doubles
	Beam bmNew;
	double dBmLength = pdOverlapLeft + pdOverlapRight;
	// the first and the last beams shouldn't be used for splints
	if ( nBefor >= 0 && nNext <= ( mpSplint.length() - 1)) {
		Point3d ptBm3 = mpSplint[i -1].getPoint3d ( "RIGHT");
		Point3d ptBm4 = mpSplint[i +1].getPoint3d ( "LEFT");
		// case more than one joist
			// if there are more than one joist next to each other the first one can't be used
			// check points X and Y from map -> shouldn't be on the same position
		if ( (ptBm1 - ptBm3).length() > dBeamMinLength){
			// look for PROP settings
			if ( psLeftRight != T("Right")){
				if ( psMaterial == "Beam"){
					// create new beam for splints on left side
					bmNew.dbCreate( ptBm1 - vecBmUX* pdOverlapLeft, vecBmUX,vecBm1, vecBmUZ, dBmLength, pdWidth, pdHeight, 1, 1,0);
					// set datas of beam
					bmNew.setMaterial( bmUsed.material());
					bmNew.setBeamCode( sBmCodeSplint);
					bmNew.setName( bmUsed.name());
					bmNew.setHsbId( sBeamID);
					bmNew.setColor( pnColorSplint);
					bmNew.assignToGroups( bmUsed);
					// add splint beam to array -> array will later be used for stretch routine
					bmSplint.append ( bmNew);
				}
				else {
					// if material metall is used 
					MetalPart mpL ( ptBm1 - vecBmUX* pdOverlapLeft, vecBmUX,vecBm1, vecBmUZ, dBmLength, pdWidth, pdHeight, 1, 1,0);
				}
			}
		}
		if ( (ptBm2 - ptBm4).length() > dBeamMinLength){
			if ( psLeftRight != T("Left")){
				if ( psMaterial == "Beam"){
					// create new beam for splint on left side
					bmNew.dbCreate( ptBm2  - vecBmUX* pdOverlapLeft, vecBmUX,vecBm2, vecBmUZ, dBmLength, pdWidth, pdHeight, 1, 1,0);
					// set datas of beam
					bmNew.setMaterial( bmUsed.material());
					bmNew.setBeamCode( sBmCodeSplint);
					bmNew.setName( bmUsed.name());
					bmNew.setHsbId( sBeamID);
					bmNew.setColor( pnColorSplint);
					bmNew.assignToGroups( bmUsed);
					// add splint beam to array -> array will later be used for stretch routine
					bmSplint.append( bmNew);
				}
				else{
					// if material metall is used 
					MetalPart mpR ( ptBm2  - vecBmUX* pdOverlapLeft, vecBmUX,vecBm2, vecBmUZ, dBmLength, pdWidth, pdHeight, 1, 1,0);
				}
			}
		}
	}
}
// stretch routines
	// if there is a body intersection between blocking and splinting -> TRUE == stretch blocking to splints
for ( int n = 0; n < bmBlock.length(); n++){
	Body bdBlock = bmBlock[n].envelopeBody();
	
	for ( int i = 0; i < bmSplint.length(); i++){
		Body bdSplint = bmSplint[i].envelopeBody();
		if ( bdBlock.hasIntersection( bdSplint)){
			Point3d ptLoop = bmSplint[i].ptCen() + bmSplint[i].vecY()*((bmSplint[i].dW()/2) + pdGapToSplint);
			Cut cuLoop ( ptLoop, -bmSplint[i].vecY());
			bmBlock[n].addTool( cuLoop, _kStretchOnInsert);
		}
	}
}
	// if there is a body intersection between blocking and joists -> TRUE == stretch blocking to joist
for ( int n = 0; n < bmBlock.length(); n++){
	Body bdBlock = bmBlock[n].envelopeBody();
	for ( int i = 0; i < bmSort.length(); i++){
		Body bdSort = bmSort[i].envelopeBody();
		if ( bdBlock.hasIntersection( bdSort)){
			Point3d ptPline = Line( bmBlock[n].ptCen(), bmSort[i].vecX()).closestPointTo( bmSort[i].ptCen());
			PLine plLoop ( bmSort[i].ptCen(), ptPline);
			Vector3d vecCutX = plLoop.coordSys().vecX();
			Point3d ptLoop = bmSort[i].ptCen() + vecCutX *((bmSort[i].dW()/2) + pdGapToJoist);
			Cut cuLoop ( ptLoop, -vecCutX );
			ptLoop.vis(5); vecCutX .vis( ptLoop, 8);
			bmBlock[n].addTool( cuLoop, _kStretchOnInsert);	
			//bmBlock[n].stretchDynamicTo( bmSort[i]);
		}
	}
}
// routine to split joist
Cut cuBeam (  _Pt0, vecPLZ);	// cut with direction of reference line
Cut cuBeam1 ( _Pt0, -vecPLZ);
// fix index for first and last beam -> PROP entity to toggle it out
int nFirst = 0; int nLast = bmSort.length() -1;
// look for PROP setting
if ( psSplitJoist == T("Yes")){
	for ( int i = 0; i < bmSort.length(); i++){
		String sBmCode = "Split_" + i + ";" + _ThisInst.handle();
		bmSort[i].setBeamCode( sBmCode);
		// toggle out first and last beam
		if (  i != nFirst && i != nLast){
			Beam bmNew = bmSort[i].dbSplit( _Pt0, _PtG[0]);		// split joist
			bmSort[i].addTool( cuBeam, _kStretchOnInsert);		// stretch origin joist
			bmNew.addTool( cuBeam1, _kStretchOnInsert);		// stretch new joist
		}
		else{	// take first and last beam / check PROP setting
			if ( psFirstLast != T("Yes")){
				Beam bmNew = bmSort[i].dbSplit( _Pt0, _PtG[0]);
				bmSort[i].addTool( cuBeam, _kStretchOnInsert);
				bmNew.addTool( cuBeam1, _kStretchOnInsert);
			}
		}
	}
}

Display dp1(2);
dp1.textHeight( U(40));
dp1.draw( plDirection);
for ( int i = 0; i < bmSort.length(); i++){
	if ( psShowTSL == T("Yes")) dp1.draw( i, bmSort[i].ptCen(), bmSort[i].vecX(), bmSort[i].vecY(), 0, 0);
}

#End
#BeginThumbnail


#End
