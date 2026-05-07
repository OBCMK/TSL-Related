#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.10.2009  -  version 1.7









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This removes duplicate beams. Module studs get preference
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// This tsl is created because there are issues when an opening is positioned close to a corner.
/// </remark>

/// <version  value="1.07" date="01.10.2009"></version>

/// <history>
/// 1.00 - 16.01.2009 - Pilot version
/// 1.01 - 06.02.2009 - Filter studs on grade instead of type
/// 1.02 - 20.02.2009 - Check now done with intersection of plane profiles
/// 1.03 - 12.03.2009 - Ignore beams that are not vertical
/// 1.04 - 13.03.2009 - Ignore beams that ar not intersecting but on the same element x location (jacks under/over opening)
/// 1.05 - 24.06.2009 - Fix for internal walls
/// 1.06 - 01.07.2009 - Also check material on the string "REGEL"
/// 1.07 - 01.10.2009 - Check if module is empty
/// </hsitory>


//Script uses mm
double dEps = U(.001,"mm");

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
//	//Showdialog
//	if (_kExecuteKey=="")
//	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		//insertion point
		String strScriptName = "Myr-DuplicateStuds"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element el = arSelectedElements[i];
			if( !el.bIsValid() ){
				continue;
			}
			lstEntities[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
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

//Check if there is a valid element present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected element
Element el = (Element)_Entity[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Beams from element
Beam arBm[] = el.beam();

//Studs
Beam arBmStud[0];

//String arSGradeStud[] = {
//	"REGEL",
//	"DEL-REGEL"
//};

//int arNBmTypeStud[] = {
//	_kStud,
//	_kSFStudLeft,
//	_kSFStudRight,
//	_kSFSupportingBeam,
//	_kKingStud
//};

//Plane with normal to world z
Plane pnWorldZ(_Pt0, _ZW);

//Beams
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( !bm.vecX().isParallelTo(vyEl) )continue;
	
	Body bdBm = bm.realBody();
	
	Point3d ptBm = bm.ptCen();
	ptBm.vis();
	
	//Planeprofile of beam
	PlaneProfile ppBm = bdBm.shadowProfile(pnWorldZ);
	//Area
	double dAreaBm = ppBm.area();
	
	//Grade
	String sBmIdentifier = bm.grade() + bm.material();
	sBmIdentifier.makeUpper();
	
	//Valid Type?
	if( sBmIdentifier.find("REGEL", 0) == -1 )
		continue;
	
	//Hardcode the type
	sBmIdentifier = "REGEL";

	//Check if there is already a beam at this position
	for( int j=0;j<arBmStud.length();j++ ){
		Beam bmStud = arBmStud[j];
		Body bdStud = bmStud.realBody();
		
		//PlaneProfile of other stud
		PlaneProfile ppStud = bdStud.shadowProfile(pnWorldZ);
		//Copy the original beam profile
		PlaneProfile ppAux = ppBm;
		ppAux.subtractProfile(ppStud);
				
		if( ppAux.area() < dAreaBm && bdStud.hasIntersection(bdBm) ){
//		if( abs(vxEl.dotProduct(ptBm - bmStud.ptCen())) < U(10) ){
			if( sBmIdentifier == "REGEL" && bm.module() == "" ){
				bm.dbErase();
			}
			else{// if( bmStud.grade() == "REGEL" ){
				if( bmStud.module() != "" ){
					reportWarning(TN("|Module stud was erased at wall|"+": "+el.code()));
				}
				bmStud.dbErase();
				arBmStud[j] = bm;
			}

			continue;
		}
	}

	arBmStud.append(bm);
}

//Erase this tsl.
eraseInstance();








#End
#BeginThumbnail








#End
