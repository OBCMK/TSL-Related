#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
10.06.2010  -  version 1.00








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
/// This tsl createsmilling lines around the openings
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="10.06.2010"></version>

/// <history>
/// 1.00 - 10.06.2010 - 	Pilot version
/// </hsitory>

double dEps = Unit(.01, "mm");

int arNZone[] = {1,2,3,4,5,6,7,8,9};
PropInt nZoneElemMill(0, arNZone, T("|Zone|"),5);

PropDouble dExtraDepth(0, U(1), T("|Extra depth|"));

int nToolingIndex = 1;
int nSide = _kLeft;
int nTurningDirection = _kTurnAgainstCourse;
int nOverShoot = _kNo;
int nVacuum = _kNo;

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "Unix-ElemMill"; // name of the script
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

int nZone = nZoneElemMill;
if( nZone>5 ){
	nZone = 5 - nZone;
}

Element el = _Element[0];
_Pt0 = el.ptOrg();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Line lnElY(_Pt0, vyEl);

double dTZone = el.zone(nZone).dH();
double dMillDepth = dTZone + dExtraDepth;

PlaneProfile ppZone = el.profBrutto(nZone);
Point3d arPtZone[] = ppZone.getGripVertexPoints();
Point3d arPtZoneY[] = lnElY.orderPoints(arPtZone);
if( arPtZoneY.length() == 0 ){
	reportMessage(TN("|Invalid zone|"));
	return;
}
Point3d ptOrgZn = arPtZoneY[0];

//ppZone.vis();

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
		reportMessage(TN("|Unix-ElemMill: Not enough points found, skip opening|"));
		continue;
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
