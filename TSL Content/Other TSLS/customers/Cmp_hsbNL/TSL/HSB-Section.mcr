#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
01.03.2010  -  version 1.04













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a section
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.04" date="01.03.2010"></version>

/// <history>nSectionNumber
/// AS - 1.00 - 08.12.2009 	- Pilot version
/// AS - 1.01 - 08.12.2009 	- Depth of section as a property
///							- Ignore dummies
///							- Remove message if execute key is empty
///							- Auto increase section index/name
///							- Option to show name in layout
/// AS - 1.02 - 08.12.2009 	- Change settings for view directions
/// AS - 1.03 - 26.02.2010 	- Add grippoints
/// AS - 1.04 - 01.03.2010 	- Assign tsl to tooling layer
/// </hsitory>

// executeMode:
// 0 = default
// 1 = insert
int nExecutionMode = 0;

// epsylon value; units used in tsl are mm
double dEps = Unit(.1,"mm");

// alignment of section
String arSOrientation[] = {T("|Horizontal|"), T("|Vertical|")};
PropString sOrientation(0, arSOrientation, T("|Orientation|"));
// section name
PropInt nSectionNumber(0, 0, T("|Section number|"));
nSectionNumber.setReadOnly(TRUE);

// offset from element origin
PropDouble dOffset(0, U(300), T("|Offset from origin|"));

PropDouble dTSection(1, U(1), T("|Depth of section|"));

String arSFlag[] = {T("|Left|"), T("|Center|"), T("|Right|")};
double arDFlag[] = {-1,0,1};
PropString sFlag(1, arSFlag, T("|Alignment|"));

double dHText = U(100);
// size section
double dOvershoot = U(500);
double dLSection = U(10000);
double dWSection = U(2000);

// set properties through execute key from tool palettes
if( _bOnDbCreated ){
	String arSCatalogNames[] = _ThisInst.getListOfCatalogNames();
	if( arSCatalogNames.find(_kExecuteKey) > -1 ){
		setPropValuesFromCatalog(_kExecuteKey);
	}
	else{
		_kExecuteKey = "";
	}
}

// insert
if( _bOnInsert ){
	// only one run
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	// only show dialog if execute key is empty; otherwise the props were set throughh the execute key
	if( _kExecuteKey == "" )
		showDialog();
	
	int nSectionIndex = 0;
	Entity arEnt[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arEnt.length();i++ ){
		TslInst tsl = (TslInst)arEnt[i];
		if( !tsl.bIsValid() )
			continue;
		
		if( tsl.scriptName() == "HSB-Section" ){
			int nIndex = tsl.propInt(T("|Section name|"));
			if( nIndex > nSectionIndex )
				nSectionIndex = nIndex;
		}
	}
	nSectionIndex++;
	nSectionNumber.set(nSectionIndex);
	
	// select a set of elements
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		// get the selected elements
		Element arEl[] = ssE.elementSet();
		
		// insert a tsl for each valid element
		String strScriptName = "HSB-Section"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		// props will be set from the master to the satelite
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		// set the execution mode to insert
		mapTsl.setInt("ExecutionMode", 1);		
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			if( !el.bIsValid() )
				continue;
			
			// add this element			
			lstElements[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}		
	}
	
	return;
	eraseInstance();
}

// master to satelite relation? yes; set properties from master to satelite
if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
	_Map.removeAt("ExecutionMode", TRUE);
}

// resolve properties
int nOrientation = arSOrientation.find(sOrientation,0);
double dFlag = arDFlag[arSFlag.find(sFlag, 1)];

// get the element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
Element el = _Element[0];
// assign to this element
assignToElementGroup(el, TRUE, 0, 'T');

// display
Display dpSection(-1);
dpSection.textHeight(dHText);

// coordsys element
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// coordsys section
Point3d ptSection = ptEl + vyEl * dOffset;
Vector3d vxSection = vxEl;
if( nOrientation == 1 ){ // vertical
	ptSection = ptEl + vxEl * dOffset;
	vxSection = vyEl;	
}
Vector3d vySection = vzEl;
Vector3d vzSection = vxSection.crossProduct(vySection);

Line lnSectionZ(ptEl, vzSection);
if( nExecutionMode == 1 ){
	_Pt0 = ptSection;
}
else{
	_Pt0 = lnSectionZ.closestPointTo(_Pt0);
	ptSection = _Pt0;
}

CoordSys csSection(ptSection, vxSection, vySection, vzSection);

_PtE = _Pt0;
_XE = vxSection;
_YE = vySection;
_ZE = vzSection;

Line lnSectionX(ptSection, vxSection);

// length section
if( nExecutionMode == 1 ){
	PLine plEl = el.plEnvelope();
	Line lnX(ptSection, vxSection);
	Point3d arPtEl[] = plEl.vertexPoints(TRUE);
	Point3d arPtElX[] = lnX.orderPoints(arPtEl);
	if( arPtElX.length() == 0 ){
		reportMessage(TN("|Not enough points found for calculation of section length|"));
		eraseInstance();
		return;
	}
	double dLElement = vxSection.dotProduct(arPtElX[arPtElX.length() - 1] - arPtElX[0]);
	dLSection = dLElement + 2 * dOvershoot;
	
	_PtG.setLength(2);
	_PtG[0] = ptSection - vxSection * dOvershoot;
	_PtG[1] = _PtG[0] + vxSection * dLSection;
}
else{
	for( int i=0;i<_PtG.length();i++ )
		_PtG[i] = lnSectionX.closestPointTo(_PtG[i]);
	
	dLSection = (_PtG[1] - _PtG[0]).length();
}

// create pline for section
PLine plSection(vzSection);
Point3d ptA = _PtG[0] - vySection * .5 * dWSection;
Point3d ptB = ptA + vxSection * dLSection;
Point3d ptC = ptB + vySection * dWSection;
Point3d ptD = _PtG[0] + vySection * .5 * dWSection;
plSection.addVertex(ptA);
plSection.addVertex(ptB);
plSection.addVertex(ptC);
plSection.addVertex(ptD);
plSection.close();

dpSection.draw(plSection);

_Map.setPLine("Section", plSection);
_Map.setDouble("Depth", dTSection);
_Map.setDouble("Flag", dFlag);

// reset execution mode to default value
nExecutionMode = 0;



#End
#BeginThumbnail














#End
