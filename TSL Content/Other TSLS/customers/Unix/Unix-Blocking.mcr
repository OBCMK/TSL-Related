#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
10.06.2010  -  version 1.1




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
/// This tsl adds blocking pieces to the bottomplate of a wall. The blocking is placed between studs.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="10.06.2010"></version>

/// <history>
/// AS - 1.00 - 03.06.2010 	- Pilot version
/// AS - 1.01 - 10.06.2010 	- Add proeprties
/// </history>

double dEps = Unit(0.01, "mm");

PropDouble dBeamW(0, U(0), T("|Blocking Width|"));
dBeamW.setDescription(T("|This property specifies the blocking width. If the width is set to 0, the default element beam width is taken.|"));
PropDouble dBeamH(1, U(0), T("|Blocking Height|"));
dBeamH.setDescription(T("|This property specifies the blocking height. If the height is set to 0, the default element beam height is taken.|"));

PropDouble dOffsetElY(2, U(0), T("|Offset from top of bottom plate|"));
PropDouble dOffsetElZ(3, U(0), T("|Offset from front of bottom plate|"));

PropString sBmType(0,_BeamTypes,T("|Beam type|"));
PropString sBmName(1, "Blocking", T("|Beam name|"));
PropString sBmCode(2, "BL", T("|Beam code|"));
PropString sBmGrade(3, "", T("|Beam grade|"));
PropString sBmLabel(4, "", T("|Beam label|"));
PropInt nBmColor(0, 6, T("|Beam color|"));

// set props from execute key
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	if (_kExecuteKey=="")
		showDialog();
	
	PrEntity ssE("\nSelect a set of elements",Element());
	Element arSelectedEl[0];
	if(ssE.go()){
		arSelectedEl.append(ssE.elementSet());
	}
	
	String strScriptName = "Unix-Blocking"; // name of the script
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
	
	for( int e=0;e<arSelectedEl.length();e++ ){
		Element el = arSelectedEl[e];
		lstElements[0] = el;
		
		// remove existing tsls attached to this element with the same name.
		TslInst arTsl[] = el.tslInst();
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			if( tsl.scriptName() == strScriptName )
				tsl.dbErase();
		}
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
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

// element
Element el = _Element[0];

// resolve properties
int nBmType = _BeamTypes.find(sBmType);
double dBmH = dBeamH;
double dBmW = dBeamW;
if( dBmH == 0 )
	dBmH = el.dBeamHeight();
if( dBmW == 0 )
	dBmW  =el.dBeamWidth();

// coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

PlaneProfile ppEl = el.profNetto(0);
Display dp(nBmColor);

Beam arBm[]= el.beam();
Beam arBmHorizontalSorted[] = vyEl.filterBeamsPerpendicularSort(arBm);
if( arBmHorizontalSorted.length() == 0 ){
	reportMessage(TN("|No horizontal beams found. Tsl is removed|"));
	eraseInstance();
	return;
}
Beam bmBottomPlate = arBmHorizontalSorted[0];
for( int i=1;i<arBmHorizontalSorted.length();i++ ){
	Beam bmHorizontal = arBmHorizontalSorted[i];
	if( bmHorizontal.type() != _kSFBottomPlate )
		break;
	
	bmBottomPlate = bmHorizontal;
}

Beam arBmIntersect[] = bmBottomPlate.filterBeamsCapsuleIntersect(arBm);
Beam arBmVerticalSorted[] = vxEl.filterBeamsPerpendicularSort(arBmIntersect);

Point3d ptBlocking = bmBottomPlate.ptCen() + vyEl * (.5 * bmBottomPlate.dD(vyEl) + dOffsetElY);
ptBlocking += vzEl * vzEl.dotProduct((ptEl - vzEl * dOffsetElZ) - ptBlocking);
for( int i=0;i<(arBmVerticalSorted.length() - 1);i++ ){
	Beam bmThis = arBmVerticalSorted[i];
	Beam bmNext = arBmVerticalSorted[i + 1];
	
	Point3d ptThisBlocking = bmThis.ptCen() + vxEl * .5 * bmThis.dD(vxEl);
	ptThisBlocking += vyEl * vyEl.dotProduct(ptBlocking - ptThisBlocking);
	ptThisBlocking += vzEl * vzEl.dotProduct(ptBlocking - ptThisBlocking);
	
	if( ppEl.pointInProfile(ptThisBlocking + (vxEl + vyEl) * U(10)) == _kPointOutsideProfile )
		continue;

	double dBmL = vxEl.dotProduct((bmNext.ptCen() - vxEl * .5 * bmNext.dD(vxEl)) - ptThisBlocking);
	if( dBmL < dEps )
		continue;
	
//	Body bd(ptThisBlocking, vxEl, -vzEl, vyEl, dBmL, dBmW, dBmH, 1, 1, 1);
//	dp.draw(bd);
	Beam bm;
	bm.dbCreate(ptThisBlocking, vxEl, -vzEl, vyEl, dBmL, dBmW, dBmH, 1, 1, 1);
	bm.assignToElementGroup(el, true, 0, 'Z');
	bm.setColor(nBmColor);
	bm.setType(nBmType);
	bm.setName(sBmName);
	bm.setBeamCode(sBmCode);
	bm.setGrade(sBmGrade);
	bm.setLabel(sBmLabel);
}

eraseInstance();
#End
#BeginThumbnail

#End
