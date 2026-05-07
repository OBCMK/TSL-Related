#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.01.2009  -  version 1.0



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
/// <summary lang=en>
/// This tsl labels the beams on top, bottom, left and right. It also gives those beams another color
/// </summary>

/// <property name="Label" lang=en>
/// set this text as a label to the beams on the outside of the element
/// </property>

/// <property name="Color" lang=en>
/// set this color as color to the beams on the outside of the element
/// </property>

/// <insert>
/// Select a set of elements
/// </insert>

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   13.01.2009
/// 


//Script uses mm
double dEps = U(.001,"mm");

//label
PropString sLabel(0, "MENIE", T("|Label|"));

//Color
PropInt nColor(0, 1, T("|Color|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		//insertion point
		String strScriptName = "HT-Label Element"; // name of the script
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

//Plane
Plane pnElZ(_Pt0, vzEl);

//Beams from element
Beam arBm[] = el.beam();

//Get and store the planeprofile for each beam; 
//meanwhile create a planeprofile for all beams
PlaneProfile ppAllBm(csEl);
PlaneProfile arPpBm[arBm.length()];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	//Get shadowprofile from realbody of beam
	Body bdBm = bm.realBody();
	PlaneProfile ppBm = bdBm.shadowProfile(pnElZ);
	
	//union with main profile
	ppAllBm.unionWith(ppBm);
	//Append to arry of planeprofiles
	arPpBm[i] = ppBm;	
}

PLine arPlAllBm[] = ppAllBm.allRings();
if( arPlAllBm.length() == 0 ){
	reportWarning(TN("|No outline found for beams|"));
	eraseInstance();
	return;
}

//Create a plane profile for the outline
PlaneProfile ppOutline(arPlAllBm[0]);
PlaneProfile ppTmp = ppOutline;
ppTmp.shrink(U(5));
ppOutline.subtractProfile(ppTmp);
ppOutline.vis(1);

//Find beams with intersection with this profile.
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	PlaneProfile ppBm = arPpBm[i];
	
	//intersection?
	if( ppBm.intersectWith(ppOutline) ){
		//Color and label beam
		bm.setColor(nColor);
		bm.setLabel(sLabel);
	}
}

eraseInstance();

#End
#BeginThumbnail


#End
