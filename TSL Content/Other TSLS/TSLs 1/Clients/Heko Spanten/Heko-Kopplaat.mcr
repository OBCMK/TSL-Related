#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
28.01.2010  -  version 1.1
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates steelconnections at the end of a beam
/// </summary>

/// <insert>
/// Select a beam to connect to and select beams to connect
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="28.01.2010"></version>

/// <history>
/// AS - 1.00 - 27.01.2010 - 	Pilot version
/// AS - 1.01 - 28.01.2010 - 	Add alignment, support multiple drills, add drilling fro beam1
/// </hsitory>

// script uses mm
double dEps = U(.1,"mm");

// alignment
int arNVerticalAlignment[] = {-1,0,1};
String arSVerticalAlignment[] = {T("|Top|"), T("|Center|"), T("|Bottom|")};
PropString sVerticalAlignment(0, arSVerticalAlignment, T("|Vertical alignment|"),1);

// sizes
PropDouble dThicknessPlate(0, U(10), T("|Thickness plate|"));
PropDouble dLengthPlate(1, U(200), T("|Width plate|"));
PropDouble dWidthPlate(2, U(100), T("|Height plate|"));
dWidthPlate.setDescription(T("|Height of the plate. When set to 0 the height of the beam will be set as the height of the plate|"));

// drilling plate
PropDouble dRadiusDrill(3, U(6), T("|Radius drills|"));
PropDouble dDrillOffsetSide(4, U(25), T("|Offset drill side|"));
int arNVerticalOffset[] = {-1, 0, 1};
String arSVerticalOffset[] = {T("|From top|"), T("|From center|"), T("|From bottom|")};
PropString sVerticalOffset(1, arSVerticalOffset, T("|Vertical offset from|"),1);
PropDouble dDrillOffsetVertical(5, U(50), T("|Vertical offset drills|"));
PropDouble dBetweenDrills(6, U(20), T("|Distance between drills|"));
PropInt nNrOfDrills(0, 1, T("|Number of drills|"));

// drill beam
int arNYesNo[] = {_kYes, _kNo};
String arSYesNo[] = {T("|Yes|"), T("|No|")};
PropString sDrillBeam(2, arSYesNo, T("|Drill beam|"));
PropDouble dDepthDrillBeam(7, U(0), T("|Drill depth beam|"));
dDepthDrillBeam.setDescription(T("|Depth of drill in beam. If set to 0 the drill will go through|"));

int nColorPlate = 253;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( _kExecuteKey == "" )
		showDialog();
	
	Beam bmFemale = getBeam(T("|Select a beam to connect to|"));
	PrEntity ssE(T("|Select beams to connect|"), Beam());
	if( ssE.go() ){
		Beam arBm[] = ssE.beamSet();
		
		String strScriptName = "Heko-Kopplaat"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		Element lstElements[0];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		lstBeams[1] = bmFemale;
		for( int i=0;i<arBm.length();i++ ){
			Beam bmMale = arBm[i];
			if( bmMale.vecX().isParallelTo(bmFemale.vecX()) )
				continue;
			
			lstBeams[0] = bmMale;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
	eraseInstance();
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int nVerticalAlignment = arNVerticalAlignment[arSVerticalAlignment.find(sVerticalAlignment,1)];
int nVerticalOffset = arNVerticalOffset[arSVerticalOffset.find(sVerticalOffset,1)];
int nOffsetDrill = (nVerticalOffset * 2 + 1)/abs(nVerticalOffset * 2 + 1);

int nDrillBeam = arNYesNo[arSYesNo.find(sDrillBeam,0)];

double dTPlate = dThicknessPlate;
double dWPlate = dWidthPlate;
double dLPlate = dLengthPlate;
if( dWPlate == 0 )
	dWPlate = _H0;

Display dp(nColorPlate);

Cut ct(_Pt0 - _Z1 * dThicknessPlate, _Z1);
_Beam0.addTool(ct, _kStretchOnInsert);

Point3d ptPlate = _Pt0 + _Z0 * nVerticalAlignment * 0.5 * (dWPlate - _H0);
Body bdPlate(ptPlate, _X1, _Z0, _Z1, dLPlate, dWPlate, dTPlate, 0, 0, -1);

Point3d arPtDrill[0];
Point3d ptDrillLeft = ptPlate - _X0 * 1.5 * dTPlate - _X1 * (0.5 * dLPlate - dDrillOffsetSide) - _Z0 * (nVerticalOffset * 0.5 * dWPlate - nOffsetDrill * dDrillOffsetVertical);
Point3d ptDrillRight = ptDrillLeft + _X1 * (dLPlate - 2 * dDrillOffsetSide);
for( int i=0;i<nNrOfDrills;i++ ){
	arPtDrill.append(ptDrillLeft + _Z0 * nOffsetDrill * i * dBetweenDrills);
	arPtDrill.append(ptDrillRight + _Z0 * nOffsetDrill * i * dBetweenDrills);
}
for( int i=0;i<arPtDrill.length();i++ ){
	Point3d ptDrill = arPtDrill[i];
	
	Drill drill(ptDrill, ptDrill + _Z1 * 2 * dTPlate, dRadiusDrill);
	bdPlate.addTool(drill);
	
	if( nDrillBeam ){
		double dDepthDrill = dDepthDrillBeam;
		if( dDepthDrillBeam == 0 )
			dDepthDrill = _H1 + U(10);
		
		Point3d ptDrillBeam = ptDrill + _Z1 * (_Z1.dotProduct(_Pt0 - ptDrill) - U(5));
		Drill drillBeam(ptDrillBeam, _Z1, dDepthDrill, dRadiusDrill);
		_Beam1.addTool(drillBeam);	
	}
}

dp.draw(bdPlate);


#End
#BeginThumbnail

#End
