#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
31.03.2010  -  version 1.1






























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Tsl to create sheets between I-Joists
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="31.03.2010"></version>

/// <history>
/// 1.00 - 02.03.2010 - 	Pilot version
/// 1.01 - 31.03.2010 - 	Check if sheet is inside opening
/// </hsitory>

double dEps = Unit (0.1,"mm");//script uses mmX

String arSSide[] = {T("|Non-icon side|"), T("|Icon side|")};
int arNSide[] = {-1, 1};
PropString sSide(0, arSSide, T("|Side|"));

PropDouble dOffsetSide(0, U(47), T("|Offset side|"));

PropDouble dGapWeb(1, U(1), T("|Gap to web|"));
PropDouble dGapTop(2, U(2), T("|Gap at the top|"));
PropDouble dGapBottom(3, U(0), T("|Gap at the bottom|"));

PropDouble dMinimumSize(4, U(50), T("|Minimum sheet size|"));

PropDouble dThickness(5, U(22), T("|Thickness|"));

PropInt nColor(0, 1, T("|Color|"));

PropString sMaterial(1, "", T("|Material|"));
PropString sGrade(2, "", T("|Grade|"));
PropString sName(3, "", T("|Name|"));
PropString sLabel(4, "", T("|Label|"));
PropString sSublabel(5, "", T("|Sublabel|"));
PropString sSublabel2(6, "", T("|Sublabel 2|"));


if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
	
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		Element arEl[] = ssE.elementSet();
		
		String strScriptName = "VDM-SheetBetweenI-Joists"; // name of the script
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
		
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			
			TslInst arTsl[] = el.tslInst();
			for( int j=0;j<arTsl.length();j++ ){
				TslInst tsl = arTsl[j];
				if( tsl.scriptName() == strScriptName )
					tsl.dbErase();
			}
			
			lstElements[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
	eraseInstance();
}

if( _Element.length() == 0 ){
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

int nSide = arNSide[arSSide.find(sSide,0)];

double dShrink = -.5 * dMinimumSize;
if( dShrink < U(10) )
	dShrink = U(25);

// display
Display dp(1);

// selected element
Element el = _Element[0];

// coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

dp.textHeight(U(100));
dp.draw(scriptName(), ptEl, vxEl, vyEl, 0, 0);

PlaneProfile ppElBrutto = el.profBrutto(0);
PlaneProfile ppElNetto = el.profNetto(0);
PlaneProfile ppOpening = ppElBrutto;
int bSubtracted = ppOpening.subtractProfile(ppElNetto);
//ppOpening.vis(1);

Plane pnZ(ptEl - vzEl * .5 * el.zone(0).dH(), vzEl);
Beam arBm[] = el.beam();
PlaneProfile ppBm(csEl);
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	bm.realBody().vis(2);
	int bUnioned = ppBm.unionWith(bm.realBody().getSlice(pnZ));
}
ppBm.shrink(-dShrink);
ppBm.shrink(dShrink);
//ppBm.vis(5);

PlaneProfile ppSheets(csEl);
ppSheets.unionWith(ppOpening);
ppSheets.unionWith(ppBm);
ppSheets.shrink(-dShrink);
ppSheets.shrink(dShrink);
dp.draw(ppSheets, _kDrawFilled);

Point3d ptSide = ptEl;
if( nSide == -1 )
	ptSide -= vzEl * el.zone(0).dH();
Point3d ptSheet = ptSide - vzEl * nSide * dOffsetSide;
CoordSys csSheet(ptSheet, vxEl, vyEl, vzEl * nSide);

PLine arPlSheets[] = ppSheets.allRings();
int arPlIsOpening[] = ppSheets.ringIsOpening();
for( int i=0;i<arPlSheets.length();i++ ){
	int plIsOpening = arPlIsOpening[i];
	if( !plIsOpening )
		continue;
	
	PLine plSheet = arPlSheets[i];
	PlaneProfile ppSheet(csSheet);
	ppSheet.joinRing(plSheet, _kAdd);
	
	// detrmine direction of pline
	Point3d arPtGripVertex[] = ppSheet.getGripVertexPoints();
	Point3d arPtTmp[0];
	arPtTmp.append(arPtGripVertex);
	if( arPtTmp.length() > 1 ){
		arPtTmp.append(arPtTmp[0]);
		arPtTmp.append(arPtTmp[1]);
	}
	else{
		continue;
	}
	double dClockWise = 0;
	for( int j=0;j<(arPtTmp.length()-2);j++ ){
		Point3d ptA = arPtTmp[j];
		Point3d ptB = arPtTmp[j+1];
		Point3d ptC = arPtTmp[j+2];
		
		dClockWise += vzEl.dotProduct((ptB-ptA).crossProduct(ptC-ptB));
	}
	int bIsClockWise = (dClockWise < 0);
	
	// create offset
	Point3d arPtMid[] = ppSheet.getGripEdgeMidPoints();
	for(  int j=0;j<(arPtTmp.length()-2);j++ ){
		Point3d ptA = arPtTmp[j];
		Point3d ptB = arPtTmp[j+1];
		Vector3d vSegment(ptB-ptA);
		vSegment.normalize();
		if( bIsClockWise )
			vSegment *= -1;
		
		Vector3d vOutside = vSegment.crossProduct(vzEl);
		
		int indexMidPoint = -1;
		for( int k=0;k<arPtMid.length();k++ ){
			Point3d ptMid = arPtMid[k];
			if( (vSegment.dotProduct(ptA - ptMid) * vSegment.dotProduct(ptB - ptMid)) < 0 && abs(vOutside.dotProduct(ptMid - ptA)) < dEps ){
				indexMidPoint = k;
				break;
			}
		}
		if( indexMidPoint == -1 )
			continue;
		
		if( abs(abs(vOutside.dotProduct(vxEl)) - 1) < dEps )
			ppSheet.moveGripEdgeMidPointAt(indexMidPoint, -vOutside * dGapWeb);
		else if( vOutside.dotProduct(vyEl) > dEps )
			ppSheet.moveGripEdgeMidPointAt(indexMidPoint, -vOutside * dGapTop);
		else if( vOutside.dotProduct(vyEl) < -dEps )
			ppSheet.moveGripEdgeMidPointAt(indexMidPoint, -vOutside * dGapBottom);			
	}
					
	Sheet shNew;
	shNew.dbCreate(ppSheet, dThickness, -1);
	shNew.assignToElementGroup(el, true, -4, 'Z');
	
	if( ppSheets.pointInProfile(shNew.ptCen()) == _kPointInProfile ){
		shNew.dbErase();
		continue;
	}
	
	shNew.setColor(nColor);
	shNew.setMaterial(sMaterial);
	shNew.setGrade(sGrade);
	shNew.setName(sName);
	shNew.setLabel(sLabel);
	shNew.setSubLabel(sSublabel);
	shNew.setSubLabel2(sSublabel2);
}

eraseInstance();







#End
#BeginThumbnail


#End
