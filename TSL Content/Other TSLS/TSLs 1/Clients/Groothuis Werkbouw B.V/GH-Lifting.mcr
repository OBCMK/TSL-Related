#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
03.06.2010  -  version 1.0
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
/// Tsl to place lifting to an element
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="03.06.2010"></version>

/// <history>
/// 1.00 - 03.06.2010 - 	Pilot version
/// </hsitory>


double dEps(Unit(1,"mm"));

PropDouble dAngleLifting(0, 48, T("|Lifting angle|"));
dAngleLifting.setFormat(_kAngle);

PropDouble dDrillDiameter(1, U(12), T("|Diameter lifting drill|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "GH-Lifting"; // name of the script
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

// calculate the chain positions
double dLShortChain = U(3013);
double dLBetweenChains = U(2760);
double dAngleShortChainToElement = 68.5;

double dDistCentroidShortChain = dLShortChain * (sin(dAngleShortChainToElement) * tan(dAngleLifting) - cos(dAngleShortChainToElement));
double dDistCentroidLongChain = dLBetweenChains - dDistCentroidShortChain;

// display
Display dp(-1);

// element
Element el = _Element[0];
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// find the weight tsl for the centroid point
int bWeightTslFound = FALSE;
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == "HSB-Weight" ){
		_Pt0 = tsl.ptOrg();
		bWeightTslFound = TRUE;
		break;
	}
}
if( !bWeightTslFound ){
	reportNotice(TN("|Please insert Myr-Weight first!|"));
	return;
}

Point3d ptLiftingShortChain = _Pt0 + vyEl * dDistCentroidShortChain;
Point3d ptLiftingLongChain = _Pt0 - vyEl *dDistCentroidLongChain;

ptLiftingShortChain.vis(1);
ptLiftingLongChain.vis(1);

Beam arBm[] = el.beam();
Beam arBmLiftingShortChainLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptLiftingShortChain, -vxEl);
Beam arBmLiftingShortChainRight[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptLiftingShortChain, vxEl);
Beam arBmLiftingLongChainLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptLiftingLongChain, -vxEl);
Beam arBmLiftingLongChainRight[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptLiftingLongChain, vxEl);

Point3d arPtLifting[0];
Beam arBmLifting[0];
if( arBmLiftingShortChainLeft.length() > 0 ){
	arPtLifting.append(ptLiftingShortChain);
	arBmLifting.append(arBmLiftingShortChainLeft[arBmLiftingShortChainLeft.length() - 1]);
}
if( arBmLiftingShortChainRight.length() > 0 ){
	arPtLifting.append(ptLiftingShortChain);
	arBmLifting.append(arBmLiftingShortChainRight[arBmLiftingShortChainRight.length() - 1]);
}
if( arBmLiftingLongChainLeft.length() > 0 ){
	arPtLifting.append(ptLiftingLongChain);
	arBmLifting.append(arBmLiftingLongChainLeft[arBmLiftingLongChainLeft.length() - 1]);
}
if( arBmLiftingLongChainRight.length() > 0 ){
	arPtLifting.append(ptLiftingLongChain);
	arBmLifting.append(arBmLiftingLongChainRight[arBmLiftingLongChainRight.length() - 1]);
}

for( int i=0;i<arPtLifting.length();i++ ){
	Point3d ptLifting = arPtLifting[i];
	Beam bmLifting = arBmLifting[i];
	
	Plane pn(ptLifting, vyEl);
	Line ln(bmLifting.ptCen(), bmLifting.vecX());
	
	Point3d ptDrill = ln.intersect(pn,0);
	Point3d ptStartDrill = ptDrill - vxEl * 0.75 * bmLifting.dD(vxEl);
	Point3d ptEndDrill = ptDrill + vxEl * 0.75 * bmLifting.dD(vxEl);
	
	Drill drill(ptStartDrill, ptEndDrill, 0.5 * dDrillDiameter);
	bmLifting.addTool(drill);
	
	// draw symbols
	PLine plStartDrill(vxEl);
	plStartDrill.createCircle(ptStartDrill, vxEl, 0.5 * dDrillDiameter);
	PLine plDrill(ptStartDrill, ptEndDrill);
	PLine plEndDrill(vxEl);
	plEndDrill.createCircle(ptEndDrill, vxEl, 0.5 * dDrillDiameter);
	dp.color(1);
	dp.draw(plStartDrill);
	dp.draw(plEndDrill);
	dp.color(7);
	dp.draw(plDrill);
}


#End
#BeginThumbnail

#End
