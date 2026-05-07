#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
12.01.2009  -  version 1.0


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
/// This tsl makes tile laths square at the shortest length
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   12.01.2009
/// 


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
		String strScriptName = "HSB-Square Tiles"; // name of the script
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

//Plane element Z
Plane pnElZ(el.ptOrg(), vzEl);

//All sheets in zone 5
Sheet arShZn05[] = el.sheet(5);

//Make tile square
for(int i=0;i<arShZn05.length();i++ ){
	Sheet sh = arShZn05[i];
	Body bdSh = sh.realBody();
	
	PlaneProfile ppSh = bdSh.shadowProfile(pnElZ);
	PLine arPlSh[] = ppSh.allRings();
	if( arPlSh.length() == 0 )continue;
	
	Point3d arPtSh[] = arPlSh[0].vertexPoints(FALSE);
	arPtSh.append(arPtSh[1]);
	
	for( int j=1;j<(arPtSh.length() - 1);j++ ){
		Point3d ptPrev = arPtSh[j-1];
		Point3d ptThis = arPtSh[j];
		Point3d ptNext = arPtSh[j+1];
		
		Vector3d vThis(ptThis - ptPrev);vThis.normalize();
		Vector3d vNext(ptNext - ptThis);vNext.normalize();
		Vector3d vResult = vThis.crossProduct(vNext);
		
		if( abs(vResult.length() - 1) > dEps && vThis.dotProduct(vNext) > 0 ){
			//Apply cut
			Vector3d vCut = vxEl;
			if( vCut.dotProduct(ptThis - sh.ptCen()) < 0 ){
				vCut = -vCut;
			}
			Cut cut(ptThis, vCut);
			ptThis.vis(1);
			vCut.vis(ptThis, 3);
			sh.addToolStatic(cut, _kStretchOnToolChange);
		}
	}
}

//Erase this tsl.
eraseInstance();

#End
#BeginThumbnail

#End
