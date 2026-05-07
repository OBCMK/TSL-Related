#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.03.2010  -  version 1.4





























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Tsl to create saw tooling for tile laths
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.04" date="02.03.2010"></version>

/// <history>
/// 1.00 - 08.02.2010 - 	Pilot version
/// 1.01 - 10.02.2010 - 	Assign to element, leyer E5, copy props from master insert,
///						only one instance can be attached to the element, remove duplicate nailing left
/// 1.02 - 19.02.2010 - 	Points were not added to the elemItem.
/// 1.03 - 19.02.2010 - 	Add points at openings
/// 1.04 - 02.03.2010 - 	Set reference to top of tile lath
/// </hsitory>

//script uses mm
double dEps = Unit (0.1,"mm");

double arDStandardLength[] = {
	U(1800),
	U(2100),
	U(2400),
	U(2700),
	U(3000)
};

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sMillLeft(0, arSYesNo, T("|Add milling left side|"),1);

PropDouble dOffsetY(0, U(24), T("Offset symbol"));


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
		
		String strScriptName = "VDM-SawTileLaths"; // name of the script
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

int bMillLeft = arNYesNo[arSYesNo.find(sMillLeft,1)];

// display
Display dp(4);

// selected element
Element el = _Element[0];

// assign to E5 layer of element
assignToElementGroup(el, TRUE, 5, 'E');

// coordinate system
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// position of zone 5
ElemZone elZn5 = el.zone(5);
Point3d ptZn5 = elZn5.coordSys().ptOrg();
ptZn5.vis();

// get all tiles
Sheet arShTileTmp[] = el.sheet(5);
Sheet arShTile[0];
for( int i=0;i<arShTileTmp.length();i++ )
	if( abs(abs(vxEl.dotProduct(arShTileTmp[i].vecD(vxEl))) - 1) < dEps )
		arShTile.append(arShTileTmp[i]);

// order tile laths
for(int s1=1;s1<arShTile.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vyEl.dotProduct(arShTile[s11].ptCen() - arShTile[s2].ptCen()) < 0 ){
			arShTile.swap(s2, s11);
			s11=s2;
		}
	}
}

PlaneProfile ppZn5 = el.profNetto(5);

PLine arPlZn5[] = ppZn5.allRings();
int arBIsOpening[] = ppZn5.ringIsOpening();
PlaneProfile ppOpening(csEl);
for( int i=0;i<arPlZn5.length();i++ ){
	PLine pl = arPlZn5[i];
	int bIsOpening = arBIsOpening[i];
	
	if( bIsOpening )
		ppOpening.joinRing(pl, _kAdd);
}
ppOpening.vis(5);
ppOpening.shrink(-U(0.1));
ppOpening.vis(1);

for( int i=0;i<arShTile.length();i++ ){
	Sheet sh = arShTile[i];
	Point3d ptSh = sh.ptCen();
	sh.vecY().vis(sh.ptCen(),1);
	double l=abs(sh.vecY().dotProduct(vxEl));
	
	if( abs(sh.vecY().dotProduct(vyEl)) > U(0.05))
		continue;
	
	// line to order points
	Point3d arPtSaw[0];
	Line lnX(sh.ptCen() + vyEl * 0.5 * sh.solidLength(), vxEl);
	
	PlaneProfile ppSh = sh.profShape();ppSh.vis(3);
	// combine it with tile laths at the same height
	for( int j=i+1;j<arShTile.length();j++ ){
		Sheet shNext = arShTile[j];
		Point3d ptShNext = shNext.ptCen();
		if( abs(vyEl.dotProduct(ptShNext - ptSh)) < dEps ){
			ppSh.unionWith(shNext.profShape());
			i=j;
		}
		else{
			break;
		}
	}

	
	
	Point3d arPtSh[] = ppSh.getGripVertexPoints();
	Point3d arPtShX[] = lnX.projectPoints(arPtSh);
	arPtShX = lnX.orderPoints(arPtShX, U(1));
	
	if( arPtShX.length() == 0 )
		continue;
	
	for( int j=0;j<arPtShX.length();j++ ){
		Point3d pt = arPtShX[j];
		
		if( ppOpening.pointInProfile(pt) == _kPointInProfile )
			arPtSaw.append(pt);
	}
	
	int bLeftSaw = FALSE;
	Point3d ptPrev = arPtShX[0];
	for( int j=1;j<arPtShX.length();j++ ){
		Point3d pt = arPtShX[j];
		
		if( Vector3d(pt-ptPrev).length() < U(100) ){
			if( j==1 ){
				arPtSaw.append(pt);
				bLeftSaw = TRUE;
			}
			else{
				arPtSaw.append(ptPrev);
			}

			break;
		}
		
		ptPrev = pt;
	}
	
	if( bMillLeft && !bLeftSaw ){
		double dShLength = sh.solidWidth();
		
		int bLengthIsStandard = FALSE;
		for( int j=0;j<arDStandardLength.length();j++ ){
			double dStandardLength = arDStandardLength[j];
			if( abs(dStandardLength - dShLength) < U(1) )
				bLengthIsStandard = TRUE;
		}
		
		if( !bLengthIsStandard )
			arPtSaw.append(arPtShX[0]);
	}

	if( arPtSaw.length() < 1 )
		continue;
	
	// order points and remove duplicates
	arPtSaw = lnX.orderPoints(arPtSaw,U(5));
	
	// visualize saw positions
	for( int j=0;j<arPtSaw.length();j++ ){
		Point3d pt = arPtSaw[j];
		pt -= vyEl * dOffsetY;
		PLine pl(vzEl);
		pl.createCircle(pt, vzEl, U(4));
		dp.draw(pl);
	}
	
	Map mapToSaw;
	mapToSaw.setPoint3dArray("SawPositions", arPtSaw);
	ElemItem ei(5, "SawPositions", arPtSaw[0], vzEl, mapToSaw);
	ei.setShow(_kNo);
	el.addTool(ei);		
}


#End
#BeginThumbnail



#End
