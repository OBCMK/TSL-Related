#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.06.2010  -  version 1.1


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
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="07.06.2010"></version>

/// <history>
/// 1.00 - 04.06.2010 - 	Pilot version
/// 1.01 - 07.06.2010 - 	Add option to switch ratation axis
/// </history>

// properties
int arNZone[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nZn(0, arNZone, T("|Sloped zone|"));

PropDouble dSlope(0, U(16), T("|Slope per meter|"));

String arSAxis[] = {
	"X-axis",
	"-X-axis",
	"Y-axis",
	"-Y-axis"
};
PropString sRotationAxis(0, arSAxis, T("|Rotation axis|"));
	

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "VB-SlopedZoneOnFlatRoof"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
		
			lstElements[0] = el;
				
			// remove previously inserted tsls
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int nZone = nZn;
if( nZone > 5 )
	nZone = 5 - nZone;

Element el = _Element[0];
//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

_Pt0 = ptEl;

Vector3d arVXSlope[] = {
	vxEl,
	-vxEl,
	vyEl,
	-vyEl
};
Vector3d vxSlope = arVXSlope[arSAxis.find(sRotationAxis, 2)];
Vector3d vzSlope = vzEl;
Vector3d vySlope = vzEl.crossProduct(vxSlope);

PlaneProfile ppZn = el.profBrutto(nZone);
ppZn.vis();

Point3d arPtZn[] = ppZn.getGripVertexPoints();
arPtZn = Plane(el.zone(nZn).coordSys().ptOrg(), vzEl).projectPoints(arPtZn);
arPtZn = Line(ptEl, vySlope).orderPoints(arPtZn);

Point3d ptRotate = arPtZn[0];

Sheet arShSlope[] = el.sheet(nZone);
Sheet arShToMill[] = el.sheet(nZone - 1);

double dRoofAngle = atan(dSlope/1000);

for( int i=0;i<arShSlope.length();i++ ){
	Sheet shSlope = arShSlope[i];
	
	CoordSys csRotate;
	csRotate.setToRotation(-dRoofAngle, vxSlope, ptRotate);
	
	shSlope.transformBy(csRotate);
}

BeamCut bmCut(ptRotate, vxSlope, vySlope.rotateBy(-dRoofAngle, vxSlope), vzSlope.rotateBy(-dRoofAngle, vxSlope), U(50000), U(50000), U(1000), 0,0,1);
bmCut.cuttingBody().vis(3);
for( int i=0;i<arShToMill.length();i++ ){
	Sheet sh = arShToMill[i];
	sh.addToolStatic(bmCut, _kStretchOnInsert);
}

eraseInstance();



#End
#BeginThumbnail


#End
