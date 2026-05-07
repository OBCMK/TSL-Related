#Version 8
#BeginDescription
TSL to create MetalPlate for posts

"DM Drilling"                          -> diameter for drilling in post
"Drilling depth"                       -> depth for drilling in post
"offset width Plate1"              -> offset from post edge to metalPlate below post / define width of metalPlate
"offset height Plate1"            -> offset from post edge to metalPlate below post / define height of metalPlate
"thickness of Plate1"            -> thickness for metalPlate below post
"distance of Plates"              -> define distance between metalPlate below post and metalPlate on bottom
"width for distance piece"   -> define size of metal between the plates
"width for Plate2"                    -> define width for bottom metalPlate
"height for Plate2"                  -> define height for bottom metalPlate
"thickness for Plate2"           -> define thickness for bottom metalPlate
"drill offset in X"                       -> offset in X direction/ option to create drillings in bottom metalPlate
"drill offset in Y"                       -> offset in Y direction/ option to create drillings in bottom metalPlate
"drill distance in X"                 -> module in X direction/ option to create drillings in bottom metalPlate
"drill distance in Y"                 -> module in Y direction/ option to create drillings in bottom metalPlate
"drill DM"                                   -> diameter of drilling/ option to create drillings in bottom metalPlate
"distance for Elevation"        -> define distance for shop drawing
"distance for Section"            -> define distance for shop drawing
"solid for distance piece"     -> to define shape of metal between plates
"show Detail"                            -> to show shop drawing
"number of drillings in X"       -> option to create drillings in bottom metalPlate
"number of drillings in Y"       -> option to create drillings in bottom metalPlate
"display color"                          -> define color for shop drawing

"bevelled edge in x direction"   -> size of bevelled edge in beam x direction
"bevelled edge in y direction"   -> size of bevelled edge in beam y direction

AS  -  27.06.2008

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit ( 1, "mm");

PropDouble pdDM1 ( 0, U(10), T("DM Drilling"));
PropDouble pdDDepth ( 1, U(50), T("Drilling depth"));
PropDouble pdPl1Width( 2, U(10), T("offset Width Plate1"));
PropDouble pdPl1Height( 3, U(10), T("offset Height Plate1"));
PropDouble pdPl1Thick( 4, U(10), T("thickness of Plate1"));
PropDouble pdDist( 5, U(150), T("distance of Plates"));
PropDouble pdDWidth( 6, U(50), T("width for distance piece"));
PropDouble pdPl2Width( 7, U(150), T("Width for Plate2"));
PropDouble pdPl2Height( 8, U(150), T("Height for Plate2"));
PropDouble pdPl2Thick( 9, U(15), T("thickness for Plate2"));
PropDouble pdPl2DOffX( 10, U(50), T("drill Offset in X"));
PropDouble pdPl2DOffY( 11, U(50), T("drill Offset in Y"));
PropDouble pdPl2DX( 12, U(50), T("drill distance in X"));
PropDouble pdPl2DY( 13, U(50), T("drill distance in Y"));
PropDouble pdPl2DDM( 14, U(10), T("drill DM"));

PropDouble pdElev( 15, U(400), T("distance for Elevation"));
PropDouble pdSec( 16, U(400), T("distance for Section"));

String sSolid[] = { T("round"), T("rectangular")};
PropString psSolid( 0, sSolid, T("Solid for distance piece"));
String sYN[] = { T("Yes"), T("No")};
PropString psShDetail ( 1, sYN, T("show Detail"));

PropInt pnPl2DNumX( 0, 3, T("number of drillings in X"));
PropInt pnPl2DNumY( 1, 3, T("number of drillings in Y"));
PropInt pnColor ( 2, 4, T("display color"));

PropDouble dXBevelledEdge(17, U(10), T("bevelled edge in x direction"));
PropDouble dYBevelledEdge(18, U(5), T("bevelled edge in y direction"));

Beam bmToUse = _Beam[0];

Vector3d vecBmX = _X0;//bmToUse.vecX();
Vector3d vecBmY = _Y0;//bmToUse.vecY();
Vector3d vecBmZ = _Z0;//bmToUse.vecZ();

_Pt0 = Line( _Pt0, vecBmZ).closestPointTo( bmToUse.ptCen());
_Pt0 = Line( _Pt0, vecBmY).closestPointTo( bmToUse.ptCen());

if( dXBevelledEdge > 0 && dYBevelledEdge > 0 ){
	//Add bevelled edge
	Point3d arPtSide[] = {
		_Pt0 - vecBmY * .5 * bmToUse.dW() - vecBmX * dXBevelledEdge,//Left
		_Pt0 + vecBmY * .5 * bmToUse.dW() - vecBmX * dXBevelledEdge,//Right
		_Pt0 + vecBmZ * .5 * bmToUse.dH() - vecBmX * dXBevelledEdge,//Front
		_Pt0 - vecBmZ * .5 * bmToUse.dH() - vecBmX * dXBevelledEdge//Back	
	};
	Point3d arPtTop[] = {
		_Pt0 - vecBmY * (.5 * bmToUse.dW() - dYBevelledEdge),//Left
		_Pt0 + vecBmY * (.5 * bmToUse.dW() - dYBevelledEdge),//Right
		_Pt0 + vecBmZ * (.5 * bmToUse.dH() - dYBevelledEdge),//Front
		_Pt0 - vecBmZ * (.5 * bmToUse.dH() - dYBevelledEdge)//Back	
	};
	for( int i=0;i<arPtSide.length();i++ ){
		Point3d ptSide = arPtSide[i];ptSide.vis(1);
		Point3d ptTop = arPtTop[i];ptTop.vis(5);
		Point3d ptBmCut = (ptTop + ptSide)/2;
		
		Vector3d vBmCutX(ptTop - ptSide);
		vBmCutX.normalize();
		Vector3d vBmCutY = vecBmX.crossProduct(vBmCutX);
		vBmCutY.normalize();
		Vector3d vBmCutZ = vBmCutX.crossProduct(vBmCutY);
		
		vBmCutX.vis(ptBmCut,1);
		vBmCutY.vis(ptBmCut,3);
		vBmCutZ.vis(ptBmCut,150);
		
		double dBmCutX = 1.1 * sqrt(dXBevelledEdge * dXBevelledEdge + dYBevelledEdge * dYBevelledEdge);
		double dBmCutY = U(500);
		double dBmCutZ =  1.1 * dXBevelledEdge * sin(atan(dYBevelledEdge/dXBevelledEdge));
		
		BeamCut bmCut(ptBmCut, vBmCutX, vBmCutY, vBmCutZ, dBmCutX, dBmCutY, dBmCutZ, 0, 0, 1);
		bmToUse.addTool(bmCut);
	}
}

CoordSys csTSL ( _Pt0, vecBmY, vecBmZ, -vecBmX);

Cut cu1 ( _Pt0, vecBmX);
bmToUse.addTool( cu1);
Drill dr1 ( _Pt0, _Pt0 - vecBmX*pdDDepth, pdDM1/2);
bmToUse.addTool( dr1);

double dDWidth = bmToUse.dD( vecBmZ);
double dDHeight = bmToUse.dD( vecBmY);

Body bdAll[4];
// metalPart for Drilling
MetalPart mpDrill( _Pt0, _Pt0 - vecBmX*pdDDepth, pdDM1/2);
bdAll[0] = Body ( _Pt0, _Pt0 - vecBmX*pdDDepth, pdDM1/2);

// metalPart for Plate1
Point3d ptPl1Start = _Pt0 + vecBmX*(pdPl1Thick/2);
PLine plPlate1( -vecBmX);
plPlate1.addVertex( ptPl1Start - vecBmZ*((dDWidth/2) - pdPl1Width) - vecBmY*((dDHeight/2) - pdPl1Height));
plPlate1.addVertex( ptPl1Start - vecBmZ*((dDWidth/2) - pdPl1Width) + vecBmY*((dDHeight/2) - pdPl1Height));
plPlate1.addVertex( ptPl1Start + vecBmZ*((dDWidth/2) - pdPl1Width) + vecBmY*((dDHeight/2) - pdPl1Height));
plPlate1.addVertex( ptPl1Start + vecBmZ*((dDWidth/2) - pdPl1Width) - vecBmY*((dDHeight/2) - pdPl1Height));
plPlate1.close();

MetalPart mpPlate1 ( plPlate1, vecBmX*pdPl1Thick, 0);
bdAll[1] = Body ( plPlate1, vecBmX*pdPl1Thick, 0);

// metalPart for distance piece
Point3d ptDistStart = _Pt0 + vecBmX*(pdPl1Thick);
if ( psSolid == T("round")){
	MetalPart mpDist( ptDistStart, ptDistStart + vecBmX*pdDist, pdDWidth/2);
	bdAll[2] = Body ( ptDistStart, ptDistStart + vecBmX*pdDist, pdDWidth/2);
}
else {
	ptDistStart.transformBy( vecBmX*pdDist/2);
	PLine plDist( -vecBmX);
	plDist.addVertex( ptDistStart - vecBmZ*(pdDWidth/2) - vecBmY*(pdDWidth/2));
	plDist.addVertex( ptDistStart - vecBmZ*(pdDWidth/2) + vecBmY*(pdDWidth/2));
	plDist.addVertex( ptDistStart + vecBmZ*(pdDWidth/2) + vecBmY*(pdDWidth/2));
	plDist.addVertex( ptDistStart + vecBmZ*(pdDWidth/2) - vecBmY*(pdDWidth/2));
	plDist.close();
	
	MetalPart mpDist( plDist,  vecBmX*pdDist, 0);
	bdAll[2] = Body ( plDist,  vecBmX*pdDist, 0);
}
// metalPart for Plate2
Point3d ptPl2Start = _Pt0 + vecBmX*((pdPl2Thick/2) + pdDist + pdPl1Thick);
PLine plPlate2( -vecBmX);
plPlate2.addVertex( ptPl2Start - vecBmZ*(pdPl2Width/2) - vecBmY*(pdPl2Height/2));
plPlate2.addVertex( ptPl2Start - vecBmZ*(pdPl2Width/2) + vecBmY*(pdPl2Height/2));
plPlate2.addVertex( ptPl2Start + vecBmZ*(pdPl2Width/2) + vecBmY*(pdPl2Height/2));
plPlate2.addVertex( ptPl2Start + vecBmZ*(pdPl2Width/2) - vecBmY*(pdPl2Height/2));
plPlate2.close();

Body bdPlate2 ( plPlate2, vecBmX*pdPl2Thick, 0);

Point3d ptDrillOrg = ptPl2Start + vecBmX*pdPl2Thick - vecBmY*pdPl2DOffX - vecBmZ*pdPl2DOffY;
Point3d ptLoop = ptDrillOrg;
for (  int i = 0; i < pnPl2DNumX; i++){
	for ( int n = 0; n < pnPl2DNumY; n++){
		Body bdLoop( ptLoop, ptLoop- vecBmX*(pdPl2Thick*2), pdPl2DDM/2);
		bdPlate2.subPart( bdLoop);
		ptLoop= ptLoop+ vecBmZ*pdPl2DY;
	}
	ptDrillOrg = ptDrillOrg + vecBmY*pdPl2DX;
	ptLoop = ptDrillOrg;
}
bdAll[3] = bdPlate2;
MetalPart mpPlate2 ( bdPlate2);


// detail drawing
Display dpDetail( pnColor);

Point3d ptElev = _PtG[0] + _YW*pdElev;
Point3d ptSec = _PtG[0] + _XW*pdSec;

PLine liZ ( _Pt0, _PtG[0]);
Vector3d vecLiZ = liZ.coordSys().vecX();
double dLiZLength = ( _Pt0 - _PtG[0]).length();
PLine liX ( _Pt0, ptElev);
Vector3d vecLiX = liX.coordSys().vecX();
double dLiXLength = ( _Pt0 - ptElev).length();
PLine liY ( _Pt0, ptSec);
Vector3d vecLiY = liY.coordSys().vecX();
double dLiYLength = ( _Pt0 - ptSec).length();

Plane paBodySet[12];
//Drill
paBodySet[0] = Plane ( _Pt0, -vecBmX);			// top view
paBodySet[1] = Plane ( _Pt0, vecBmY);			// elevation
paBodySet[2] = Plane ( _Pt0, vecBmZ);			// section

//Plate1 
paBodySet[3] = Plane ( ptPl1Start, -vecBmX);	// top view
paBodySet[4] = Plane ( ptPl1Start, vecBmY);	// elevation
paBodySet[5] = Plane ( ptPl1Start, vecBmZ);	// section

//distance piece 
paBodySet[6] = Plane ( ptDistStart, -vecBmX);	// top view
paBodySet[7] = Plane ( ptDistStart, vecBmY);	// elevation
paBodySet[8] = Plane ( ptDistStart, vecBmZ);	// section

//Plate2 
paBodySet[9] = Plane ( ptPl2Start, -vecBmX);	// top view
paBodySet[10] = Plane ( ptPl2Start, vecBmY);	// elevation
paBodySet[11] = Plane ( ptPl2Start, vecBmZ);	// section
Map mpDraw[0];
int nLoop;
if ( psShDetail == T("Yes")){
	for ( int i = 0; i < bdAll.length(); i++){
		Body bdLoop = bdAll[i];
		PlaneProfile ppZ = bdLoop.getSlice( paBodySet[i + nLoop]);
		PLine plZ[] = ppZ.allRings();
		for ( int n = 0; n < plZ.length(); n++){
			PLine plLoop = plZ[n];
			CoordSys csN = csTSL ;
			csN.setToRotation( U(0), csTSL.vecX(), csTSL.ptOrg());
			csN.vis(4);
			plLoop.transformBy( csN);
			plLoop.transformBy( vecLiZ*dLiZLength);
			dpDetail.draw( plLoop);
		}
		PlaneProfile ppX = bdLoop.getSlice( paBodySet[i + nLoop + 1]);
		PLine plX[] = ppX.allRings();
		for ( int n = 0; n < plX.length(); n++){
			PLine plLoop = plX[n];	

			CoordSys csN = csTSL ;
			csN.setToRotation( U(90), csTSL.vecY(), csTSL.ptOrg());
			csN.vis(4);

			plLoop.transformBy( csN);
			plLoop.transformBy( vecLiY* dLiYLength);

			dpDetail.draw( plLoop);
		}

		PlaneProfile ppY = bdLoop.getSlice( paBodySet[i + nLoop + 2]);
		PLine plY[] = ppY.allRings();
		for ( int n = 0; n < plY.length(); n++){
			PLine plLoop = plY[n];

			CoordSys csN = csTSL ;
			csN.setToRotation( U(-90), csTSL.vecX(), csTSL.ptOrg());
			csN.vis(4);

			plLoop.transformBy( csN);
			plLoop.transformBy( vecLiX* dLiXLength);
			dpDetail.draw( plLoop);		
		}
	
		nLoop = nLoop + 2;
	}
}

#End
#BeginThumbnail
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
=**`"BBB@`HHHH`****`"BBB@`HHHH`****`/_]DH
`

#End
