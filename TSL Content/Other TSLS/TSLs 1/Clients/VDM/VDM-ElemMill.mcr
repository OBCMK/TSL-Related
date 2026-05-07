#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
21.12.2009  -  version 1.07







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
/// This tsl createsmilling lines around the element and openings
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.07" date="21.12.2009"></version>

/// <history>
/// 1.00 - 02.10.2008 - 	Pilot version
/// 1.01 - 09.10.2008 - 	Bugfixes after internal test
/// 1.02 - 05.11.2008 - 	Use profNetto and profBrutto to analyze the openings
/// 1.03 - 23.03.2008 - 	Added some comments
/// 1.04 - 23.03.2008 - 	Delete this tsl onElementDeleted
///						No Milling on sheets of 600 mm (+/- 0.01 mm)
/// 1.05 - 04.11.2009 - 	Change milling direction
/// 1.06 - 07.12.2009 - 	Also mill if there is only 1 opening
/// 1.07 - 21.12.2009 - 	Use firstpoint as last point while finding the opening reference
/// </hsitory>

double dEps = Unit(.01, "mm");

int arNZone[] = {1,2,3,4,5,6,7,8,9};
PropInt nZoneElemMill(0, arNZone, T("|Zone|"),5);
int nZone = nZoneElemMill;
if( nZone>5 ){
	nZone = 5 - nZone;
}

int nToolingIndex = 1;
int nSide = _kLeft;
int nTurningDirection = _kTurnAgainstCourse;
int nOverShoot = _kNo;
int nVacuum = _kNo;

double dStdShWidth = U(1200);
double dStdShHeight = U(2670);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "VDM-ElemMill"; // name of the script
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

if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

Element el = _Element[0];
_Pt0 = el.ptOrg();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

double dTZone = el.zone(nZone).dH();
double dMillDepth = dTZone + 1;

Sheet arShZn[] = el.sheet(nZone);
//order sheets from left to right
//order entities
for(int s1=1;s1<arShZn.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vxEl.dotProduct(arShZn[s11].ptCen() - arShZn[s2].ptCen()) < 0 ){
			arShZn.swap(s2, s11);
			s11=s2;
		}
	}
}
if( arShZn.length() < 1 ){
	reportMessage(TN("|VDM-ElemMill: Not enough sheets found|"));
	return;
}

//Origin of zone
Point3d ptOrgZn;

//Pick first and last sheet
Sheet shFirst = arShZn[0];
Sheet shLast = arShZn[arShZn.length() - 1];

PLine plZoneLeft(vzEl);
PLine plZoneRight(vzEl);
PLine plZoneTop(vzEl);

PlaneProfile ppZone = el.profBrutto(nZone);
//ppZone.vis();

PLine arPlZone[] = ppZone.allRings();
int arPlIsOpening[ ]= ppZone.ringIsOpening();

for( int i=0;i<arPlZone.length();i++ ){
	PLine plZone = arPlZone[i];
	int bIsOpening = arPlIsOpening[i];
	
	Point3d arPtZone[] = plZone.vertexPoints(FALSE);
	if( bIsOpening )
		continue;

	//plZone.vis(2);

	//check direction of pline
	if( arPtZone.length() < 3 ){
		reportMessage(TN("|VDM-ElemMill: Not enough points found|"));
		return;
	}
	Vector3d v10(arPtZone[1] - arPtZone[0]);
	v10.normalize();
	Vector3d vPerp = vzEl.crossProduct(v10);
	Point3d ptInProfile = (arPtZone[1] + arPtZone[0])/2 + vPerp * U(1);
	//PlaneProfile of zone
	PlaneProfile ppZn(csEl);
	ppZn.joinRing(plZone, _kAdd);
	
	ppZn.vis(5);
	ptInProfile.vis(3);
	
	if( ppZn.pointInProfile(ptInProfile) != _kPointInProfile ){
		plZone.reverse();
		arPtZone = plZone.vertexPoints(FALSE);
	}
	
	for( int j=0;j<(arPtZone.length() - 1);j++ ){
		Point3d ptA = arPtZone[j];
		Point3d ptB = arPtZone[j+1];
		
		Vector3d vBA(ptB - ptA);
		vBA.normalize();
		if( vBA.dotProduct(vxEl) < -.9 ){//horizontal top
			plZoneTop.addVertex(ptB);
			plZoneTop.addVertex(ptA);
		}
		if( vBA.dotProduct(vyEl) > .9 ){//vertical right
			plZoneRight.addVertex(ptB);
			plZoneRight.addVertex(ptA);
		}
		if( vBA.dotProduct(vyEl) < -.9 ){//vertical left
			plZoneLeft.addVertex(ptB);
			plZoneLeft.addVertex(ptA);
			ptOrgZn = ptB;
		}
	}
	
	//Width
	double dWFirstSh = shFirst.realBody().lengthInDirection(vxEl);
	double dWLastSh = shLast.realBody().lengthInDirection(vxEl);
	if( dWFirstSh < dStdShWidth && abs(dWFirstSh - U(600)) > dEps ){
		PLine plFirstSheet(vzEl);
		ElemMill emFirstSheet(nZone, plZoneLeft, dMillDepth, nToolingIndex, nSide, nTurningDirection, nOverShoot);
		emFirstSheet.setVacuum(nVacuum);
		el.addTool(emFirstSheet);
	}
	if( arShZn.length() > 1 && dWLastSh < dStdShWidth && abs(dWLastSh - U(600)) > dEps ){
		PLine plLastSheet(vzEl);
		ElemMill emLastSheet(nZone, plZoneRight, dMillDepth, nToolingIndex, nSide, nTurningDirection, nOverShoot);
		emLastSheet.setVacuum(nVacuum);
		el.addTool(emLastSheet);
	}
	
	//Height
	if( shLast.realBody().lengthInDirection(vyEl) < dStdShHeight ){
		PLine plTop(vzEl);
		ElemMill emTop(nZone, plZoneTop, dMillDepth, nToolingIndex, nSide, nTurningDirection, nOverShoot);
		emTop.setVacuum(nVacuum);
		el.addTool(emTop);
	}
}

PlaneProfile ppOpening(csEl);
ppOpening = ppZone;
ppOpening.subtractProfile(PlaneProfile(el.profNetto(nZone)) );
ppOpening.vis(5);
PLine arPlOpening[] = ppOpening.allRings();

for( int i=0;i<arPlOpening.length();i++ ){
	//Shape
	PLine plOpening = arPlOpening[i];
	Point3d ptOpCen = Body(plOpening,vzEl).ptCen();
	PLine plOp(vzEl);
	Point3d arPtOp[] = plOpening.vertexPoints(TRUE);
	//check direction of pline
	if( arPtOp.length() < 3 ){
		reportMessage(TN("|VDM-ElemMill: Not enough points found|"));
		return;
	}
	Vector3d v10(arPtOp[1] - arPtOp[0]);
	Vector3d v21(arPtOp[2] - arPtOp[1]);
	Vector3d vCrossProduct = v10.crossProduct(v21);
	if( vCrossProduct.dotProduct(vzEl) < 0 ){
		plOpening.reverse();
		arPtOp = plOpening.vertexPoints(TRUE);
	}
	
	int nStartIndex;
	Point3d ptOrgOp;
	for( int j=0;j<arPtOp.length();j++ ){
		Point3d ptA = arPtOp[j];ptA.vis();
		Point3d ptB;
		if( j == (arPtOp.length() - 1) ){
			ptB = arPtOp[0];
		}
		else{
			ptB = arPtOp[j+1];
		}
		
		Vector3d vBA(ptB - ptA);
		vBA.normalize();
		if( vBA.dotProduct(vxEl) > .9 ){//horizontal and in the right direction
			nStartIndex = j+1;
			ptOrgOp = ptA;
			break;
		}
	}
	for( int j=0;j<arPtOp.length();j++ ){
		int nIndex = nStartIndex + j;
		if( nIndex >= arPtOp.length() ){
			nIndex -= arPtOp.length();
		}
		plOp.addVertex(arPtOp[nIndex]);
	}
	Point3d p=arPtOp[arPtOp.length() - 1];p.vis();
 	if( vyEl.dotProduct( ptOrgOp - ptOrgZn ) > U(1) ){
		plOp.close();
//		nSide = _kLeft;
	}
	
	//Add elemMill
	ElemMill emOp(nZone, plOp, dMillDepth, nToolingIndex, nSide, nTurningDirection, nOverShoot);
	emOp.setVacuum(nVacuum);
	el.addTool(emOp);
	
//	nSide = _kRight;
}


//Assign to element tooling of selected zone
assignToElementGroup(el, TRUE, nZone, 'E');

















#End
#BeginThumbnail


















#End
