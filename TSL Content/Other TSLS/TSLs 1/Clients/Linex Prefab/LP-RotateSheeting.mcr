#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
11.03.2009  -  version 1.0








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates sheeting in th element X direction at the inside of roof elements. These sheetings are only created under the KneeWallBeam
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// There must sheeting generated. The original area is used by this tsl
/// </remark>

/// <version  value="1.00" date="11.03.2009"></version>

/// <history>
/// AS - 1.00 - 11.03.2009 	- Pilot version
/// </history>

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//This beam must be present
String sBmCodeKneeWall = "K";

//Insert
if( _bOnInsert ){
	//Only one run
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select a set of roofelements
	PrEntity ssE(T("|Select one, or more, roof elements|"), ElementRoof());
	
	if( ssE.go() ){
		Element arSelectedElements[] = ssE.elementSet();

		String strScriptName = "LP-RotateSheeting"; // name of the script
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
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
		
			lstElements[0] = selectedEl;
			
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

//This element
Element el = _Element[0];

//CoordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Plane
Plane pnElZ(csEl.ptOrg(), vzEl);

//Beam
Beam arBm[] = el.beam();

//Sheeting zone 7
Sheet arShZn07[] = el.sheet(-2);

//CoordSys zone 7
CoordSys csZn07 = el.zone(-2).coordSys();

//Thickness of zone 7
double dTZn07 = el.zone(-2).dH();

//Find reference point
Point3d ptReference;
int bReferencePointFound = FALSE;
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	String sBmCode = bm.beamCode().token(0);
	
	//Check beamcode
	if( sBmCode == sBmCodeKneeWall ){
		Point3d ptBm = bm.ptCen();
		if( !bReferencePointFound ){//First point
			ptReference = ptBm;
			bReferencePointFound = TRUE;
		}
		else if( vyEl.dotProduct(ptBm - ptReference) < 0 ){//Point is lower as already stored point
			ptReference = ptBm;
		}
	}
}
//is the reference point found?
if( !bReferencePointFound ){
	reportMessage(TN("|No reference point for the rotation of sheeting|"));
	eraseInstance();
	return;
}

//Sheets to replace by a rotated one
Sheet arShToReplace[0];
//PlaneProfile to describe to area for the new sheet
PlaneProfile ppNewSh(csZn07);
for( int i=0;i<arShZn07.length();i++ ){
	Sheet sh = arShZn07[i];
	//Project reference point to the same elX value as the sh.ptCen
	Point3d ptThisSh = ptReference + vxEl * vxEl.dotProduct(sh.ptCen() - ptReference);
	
	//Body sheet, used to find shadowProfile
	Body bdSh = sh.realBody();
	//Find this shadow profile
	PlaneProfile ppSh = bdSh.shadowProfile(pnElZ);
	
	//Check if this sheet is at a location where it should be replaced
	if( vyEl.dotProduct(sh.ptCen() - ptThisSh) < 0 && ppSh.pointInProfile(ptThisSh) == _kPointOutsideProfile ){
		arShToReplace.append(sh);
		sh.setColor(3);
		
		ppNewSh.unionWith(ppSh);
		
		sh.dbErase();
	}
}

//Remove small gaps
ppNewSh.shrink(U(-5));
ppNewSh.shrink(U(5));

//Create new sheeting
PLine arPlNewSh[] = ppNewSh.allRings();
int arBRingIsOpening[] = ppNewSh.ringIsOpening();
for( int i=0;i<arPlNewSh.length();i++ ){
	int bRingIsOpening = arBRingIsOpening[i];
	if( bRingIsOpening )
		continue;
	
	PLine plSh = arPlNewSh[i];
	
	CoordSys csSh(csZn07.ptOrg(), vyEl, -vxEl, vzEl);
	PlaneProfile ppSh(csSh);
	ppSh.joinRing(plSh, _kAdd);
	
	Sheet sh;
	sh.dbCreate(ppSh, dTZn07, -1);
	sh.setColor(3);
	sh.assignToElementGroup(el, TRUE, -2, 'Z');
}

//Jobs done
eraseInstance();

#End
#BeginThumbnail

#End
