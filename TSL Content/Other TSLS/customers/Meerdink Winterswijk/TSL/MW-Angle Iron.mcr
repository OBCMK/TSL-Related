#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
19.02.2010  -  version 1.8





#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl inserts a metalpart to connect 2 beams
/// </summary>

/// <insert>
/// Select 2 beams
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.08" date="19.02.2010"></version>

/// <history>
/// 1.00 - 03.07.2007 - 	Pilot version
/// 1.01 - 03.07.2007 - 	Add DXI output
/// 1.02 - 22.12.2008 - 	Change the insert routine; allow multiple beams and make a connection with a supporting beam
/// 1.03 - 06.01.2009 -	Correct output to DXI
/// 1.04 - 09.09.2009 -	Correct position of _Pt0
/// 1.05 - 04.11.2009 -	Add option to rotate the metalpart around the male beam
/// 1.06 - 09.12.2009 -	Add offset to side
/// 1.07 - 10.12.2009 -	Add offset to top
/// 1.08 - 19.02.2010 -	Diameter of drill in beam is a property
/// </hsitory>


Unit ( 1, "mm");

PropDouble pdPl1Width( 0, U(50), "offset Width Plate1");
PropDouble pdPl1Height( 1, U(50), "offset Height Plate2");
PropDouble pdPl1Thick( 2, U(10), "thickness of Plate1");

PropDouble pdPl2Width( 3, U(50), "Width for Plate2");
PropDouble pdPl2Height( 4, U(50), "Height for Plate2");
PropDouble pdPl2Thick( 5, U(10), "thickness for Plate2");

PropDouble pdWdgWidth( 6, U(3), "wedge width");
PropDouble pdWdgHeight( 7, U(15), "wedge height");
PropDouble pdWdgOffset( 8, U(0), "wedge offset");

PropDouble pdPl1OffX( 9, U(12.5), "drill offset in X");
PropDouble pdPl1OffY( 10, U(12.5), "drill offset in Y");
PropDouble pdPl1DX( 11, U(25), "drill distance in X");
PropDouble pdPl1DY( 12, U(25), "drill distance in Y");
PropDouble pdPl1DDM( 13, U(10), "drill DM");
PropDouble pdPl1DDMBm( 22, U(8), "drill DM Beam");

PropDouble pdPl2OffX( 14, U(12.5), "  drill offset in X");
PropDouble pdPl2OffY( 15, U(12.5), "  drill offset in Y");
PropDouble pdPl2DX( 16, U(25), "  drill distance in X");
PropDouble pdPl2DY( 17, U(25), "  drill distance in Y");
PropDouble pdPl2DDM( 18, U(10), "  drill DM");
PropDouble pdPl2DDMBm( 23, U(8), "  drill DM Beam");

PropInt pnWedge( 0, 0, "number of wedges");

PropInt pnPl1DNumX( 1, 2, "plate1- drillings in X");
PropInt pnPl1DNumY( 2, 2, "plate1- drillings in Y");

PropInt pnPl2DNumX( 3, 2, "plate2- drillings in X");
PropInt pnPl2DNumY( 4, 2, "plate2- drillings in Y");

PropDouble dDepthDrillInBeam(19, U(25), T("Depth drill in beam"));

String arSType[0];									String arSArtNr[0];
arSType.append("Houtdraadbout");				arSArtNr.append("3333333");
arSType.append("Draadeind met moeren");		arSArtNr.append("4444444");
PropString sConnectionMaterial(0, arSType, T("Bevestigingsmateriaal"),0);
String sArtNr = arSArtNr[arSType.find(sConnectionMaterial,0)];

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNFlipSide[] = {-1,1};
PropString sFlipSide(1, arSYesNo, T("|Flip side|"),1);
int nFlipSide = arNFlipSide[arSYesNo.find(sFlipSide,1)];

String arSSide[] = {T("|Z-axis|"), T("|-Z-axis|"), T("|Y-axis|"), T("|-Y-axis|")};
int arNSide[] = {0,1,2,3};
PropString sRotate(2,arSSide,T("|Rotate|"),0);
int nRotate = arNSide[arSSide.find(sRotate,0)];

PropDouble dOffsetX(20, U(0), T("|Offset to side|"));
PropDouble dOffsetZ(21, U(0), T("|Offset to top|"));

if( _bOnInsert ){
	Beam bmSupporting = getBeam(T("|Select the supporting beam|"));
	
	PrEntity ssE(T("|Select the other beams|"), Beam());
	if( ssE.go() ){
		Beam arBm[] = ssE.beamSet();
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			//Check orientation
			if( bm.vecX().isParallelTo(bmSupporting.vecX()) ) continue;
			
		}
	}
	
	eraseInstance();
	return;
}


Vector3d arVBm0[] = {_Z0, -_Z0, _Y0, -_Y0};
Vector3d vBm0 = arVBm0[nRotate];
_Pt0 += vBm0 * vBm0.dotProduct( (_Beam0.ptCen() + vBm0 * .5 * _Beam0.dD(vBm0)) - _Pt0);

assignToGroups(_Beam0);
exportToDxi(TRUE);
dxaout("HSBARTICLENUMBER","-------");
dxaout("HSBDESCRIPTION01", scriptName());
dxaout("HSBQUANTITY",1);

dxaout("HSBARTICLENUMBER",sArtNr);
dxaout("HSBDESCRIPTION01", sConnectionMaterial);
dxaout("HSBQUANTITY",pnPl1DNumX + pnPl1DNumY + pnPl2DNumX + pnPl2DNumY);

Vector3d vecTslX = -_Y0 * nFlipSide;
Vector3d vecTslZ = _Z0;

if( nRotate == 1 ){
	vecTslX *= -1;
	vecTslZ *= -1;
}
else if( nRotate == 2 ){
	vecTslX = _Z0 * nFlipSide;
	vecTslZ = _Y0;
}
else if( nRotate == 3 ){
	vecTslX  = -_Z0 * nFlipSide;
	vecTslZ  = -_Y0;
}

Vector3d vecTslY = vecTslZ.crossProduct(vecTslX);
CoordSys csTSL ( _Pt0, vecTslX, vecTslY, vecTslZ);
csTSL.vis(4);
if ( _bOnDebug) {
	Display dpDebug ( 5);
	dpDebug.textHeight(U(15));
	dpDebug.draw ( "Plate1", _Pt0 - vecTslY*U(30), vecTslX, vecTslY, 0,0);
	dpDebug.draw ( "Plate2", _Pt0 + vecTslZ*U(30), vecTslX, vecTslZ, 0,0);
}

Point3d ptPlate = _Pt0 - vecTslY * .5 * _W1 + vecTslX * dOffsetX + vecTslZ * dOffsetZ;// - _Z0 * .5 * _H0; 

Body bdPlate[2];
Body bdRest[0];
//Plate1 __________________________________________
Point3d ptPlate1 = ptPlate + vecTslZ*(pdPl1Thick/2);
PLine plPlate1 ( vecTslZ);
plPlate1.addVertex( ptPlate1 - vecTslX*(pdPl1Width/2));
plPlate1.addVertex( ptPlate1 + vecTslX*(pdPl1Width/2));
plPlate1.addVertex( ptPlate1 + vecTslX*(pdPl1Width/2) - vecTslY*pdPl1Height);
plPlate1.addVertex( ptPlate1 - vecTslX*(pdPl1Width/2) - vecTslY*pdPl1Height);
plPlate1.close();
bdPlate[0] =  Body ( plPlate1, vecTslZ*pdPl1Thick, 0);
//Plate1 __________________________________________
//________________________________________________//
//Plate2 __________________________________________
Point3d ptPlate2 = ptPlate - vecTslY*(pdPl2Thick/2);
PLine plPlate2 ( vecTslY);
plPlate2.addVertex( ptPlate2 - vecTslX*(pdPl2Width/2));
plPlate2.addVertex( ptPlate2 + vecTslX*(pdPl2Width/2));
plPlate2.addVertex( ptPlate2 + vecTslX*(pdPl2Width/2) + vecTslZ*pdPl2Height);
plPlate2.addVertex( ptPlate2 - vecTslX*(pdPl2Width/2) + vecTslZ*pdPl2Height);
plPlate2.close();
bdPlate[1] = Body ( plPlate2, -vecTslY*pdPl2Thick, 0);
//Plate2 __________________________________________
//________________________________________________//
//Wedge _________________________________________
double dOffset = pdWdgOffset;
for ( int i = 0; i < pnWedge; i++){
	Point3d ptWedge = ptPlate + vecTslZ*pdPl2Thick - vecTslY*pdPl1Thick;
	PLine plWedge ( vecTslX);
	plWedge.addVertex ( ptWedge);
	plWedge.addVertex ( ptWedge + vecTslZ*pdWdgHeight);
	plWedge.addVertex ( ptWedge - vecTslY*pdWdgHeight);
	plWedge.close();
	plWedge.transformBy( vecTslX*(dOffset*-1));
	bdRest.append( Body ( plWedge, -vecTslX*pdWdgWidth, 0));
	dOffset = pdWdgOffset*-1;
}
//Wedge _________________________________________
//________________________________________________//
//DrillingsPlate1___________________________________
Point3d ptDrillPlate1 = ptPlate - vecTslX*pdPl1OffX - vecTslY*pdPl1OffY;// - vecTslZ*U(200);
Point3d ptLoop = ptDrillPlate1;
for (  int i = 0; i < pnPl1DNumX; i++){
	for ( int n = 0; n < pnPl1DNumY; n++){
		Drill drill(ptLoop, -vecTslZ, dDepthDrillInBeam, pdPl1DDMBm/2);
		_Beam0.addTool(drill);
		
		Body bdLoop( ptLoop, ptLoop + vecTslZ*U(400), pdPl1DDM/2);
		//bdLoop.vis();
		bdPlate[0].subPart( bdLoop);
		ptLoop= ptLoop - vecTslY*pdPl1DY;
		
		
	}
	ptDrillPlate1 = ptDrillPlate1 + vecTslX*pdPl1DX;
	ptLoop = ptDrillPlate1;
}
//DrillingsPlate1___________________________________
//________________________________________________//
//DrillingsPlate2___________________________________
Point3d ptDrillPlate2 = ptPlate - vecTslX*pdPl2OffX + vecTslZ*pdPl2OffY;
ptLoop = ptDrillPlate2;
for (  int i = 0; i < pnPl2DNumX; i++){
	for ( int n = 0; n < pnPl2DNumY; n++){
		Drill drill(ptLoop, vecTslY, dDepthDrillInBeam, pdPl2DDMBm/2);
		_Beam1.addTool(drill);
		
		Body bdLoop( ptLoop - vecTslY*U(200), ptLoop + vecTslY*U(400), pdPl2DDM/2);
		bdPlate[1].subPart( bdLoop);
		ptLoop= ptLoop + vecTslZ*pdPl2DY;
	}
	ptDrillPlate2 = ptDrillPlate2 + vecTslX*pdPl2DX;
	ptLoop = ptDrillPlate2;
}
//DrillingsPlate2___________________________________
//________________________________________________//
//draw metalParts_________________________________
for ( int i = 0; i < bdRest.length(); i++){
	MetalPart mpLoop ( bdRest[i]);
}
MetalPart mpPlate1 ( bdPlate[0]);
MetalPart mpPlate2 ( bdPlate[1]);
//draw metalParts_________________________________






#End
#BeginThumbnail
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
.4444`%%%%`!1110!_]E%
`






#End
