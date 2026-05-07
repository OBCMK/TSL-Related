#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
04.11.2009  -  version 1.01
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates drilling in the selected rafters
/// </summary>

/// <insert>
/// Select a beam and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="04.11.2009"></version>

/// <history>
/// 1.00 - 04.11.2009 - 	Pilot version
/// 1.01 - 04.11.2009 - 	Assign to element, if available
/// </hsitory>

double dEps = Unit(.1, "mm");

PropDouble dDrillDiam(0, U(8), T("|Diameter|"));
PropDouble dDrillDepth(1, U(0), T("|Depth|"));
dDrillDepth.setDescription("|Depth of drill; 0 means completely through|");

PropDouble dOffset(2, U(0), T("|Offset from center|"));

String arSSide[] = {
	T("|Z-axis|"),
	T("|-Z-axis|"),
	T("|Y-axis|"),
	T("|-Y-axis|")
};
PropString sSide(0, arSSide, T("|Side|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();

		Point3d ptInsert = getPoint(T("|Select an insertion point|"));		
		
		String strScriptName = "HSB-DrillBeam"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[1];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			
			// coordsys
			CoordSys csBm = selectedBm.coordSys();
			Vector3d vxBm = csBm.vecX();
			Vector3d vyBm = csBm.vecY();
			Vector3d vzBm = csBm.vecZ();
			
			// line
			Line lnBm(selectedBm.ptCen(), vxBm);
			
			// intersecting point
			lstPoints[0] = lnBm.intersect(Plane(ptInsert, vxBm), 0);
			lstBeams[0] = selectedBm;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	eraseInstance();
	return;
}

// check number of selected beams
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

int nRotate = arSSide.find(sSide,0);

Beam bm = _Beam[0];

Vector3d vx = bm.vecX();
Vector3d vy = bm.vecY();
Vector3d vz = bm.vecZ();
if( nRotate == 1 ){
	vy *= -1;
	vz *= -1;
}
if( nRotate == 2 ){
	vy = bm.vecZ();
	vz = bm.vecY();
}
if( nRotate == 3 ){
	vy = -bm.vecZ();
	vz = -bm.vecY();
}

// check depth
double dDrDepth = dDrillDepth;
if( dDrDepth == 0 )
	dDrDepth = bm.dD(vz);

// and diameter
if( dDrillDiam == 0 ){
	reportMessage(TN("|Diameter must be greater than 0|"));
	return;
}

// add drill
Point3d ptDrill = _Pt0 + vz * .5 * bm.dD(vz) + vy * dOffset;
Drill drill(ptDrill, -vz, dDrDepth, .5 * dDrillDiam);
bm.addTool(drill);

// display the drill
Display dp(1);
PLine plCircle(vz);
plCircle.createCircle(ptDrill, vz, .4 * dDrillDiam);
dp.draw(plCircle);

dp.textHeight(.25 * dDrillDiam);
dp.draw(dDrillDiam, ptDrill, vy, vx, 0, 0, _kDevice);

PLine plLine(ptDrill, ptDrill - vz * dDrDepth);
dp.color(7);
dp.draw(plLine);

// assign to element
Element el = bm.element();
if( el.bIsValid() )
	assignToElementGroup(el, TRUE, 0, 'T');

#End
#BeginThumbnail

#End
