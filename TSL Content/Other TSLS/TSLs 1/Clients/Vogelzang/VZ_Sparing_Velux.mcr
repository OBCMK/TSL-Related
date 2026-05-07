#Version 7
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 060303
* Change: First revision
*
* Revised: Anno Sportel 060601
* Change: Change dynamic behaviour of tsl.
*
* Revised: Anno Sportel 060602
* Change: Solve error on assigning beams to element.
*
* Revised: Anno Sportel 060622
* Change: add special context menu action to trigger the regeneration of the constuction
*
* Revised: Anno Sportel 060706
* Change: Correct error on calculation of points for beamcut on couterbatten.
*
* Revised: Anno Sportel 060707
* Change: Add all beamcuts as separte tsl's
*
* Revised: Anno Sportel 060712
* Change: Add recalc trigger to delete the opening
*              Calculate beams during insert
*
* Revised: Anno Sportel 060718
* Change: Add sheeting
*
* Revised: Anno Sportel 060719
* Change: Add different details
*
* Revised: Anno Sportel 060720
* Change: Add details for vertical and horizontal details
*
* Revised: Anno Sportel 060809
* Change: Referencepoint is now at back of inside sheeting
*
* Revised: Anno Sportel 060922
* Change: Place reference point on the inside of the element
*               Distance sheeting under and above beams as a property
*               Option to extra rafters left and right
*               Thickness trimmer on top as a property
*               Thickness sheeting as a property
*               Add gap at inner trimmer for foly
*               Zn4 and 5 are split instead of beamcut
*               Zn5 hold back 5 mm from edge of opening
*
*/

int nDebugMode = 0;//0;//1=Logging
if( nDebugMode == 1 )reportNotice("\n"+"\n---------------------------------------------------------------------------------------\n"+scriptName());

//Script uses mm.
Unit(1,"mm");
double dEps = U(0.01, "mm");

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                       Properties

PropDouble dMinimumHeight(0, U(3500), T("Minimale inbouw hoogte"));
PropDouble dHeightAboveTile(1, U(125), T("Afstand tot eerste panlat onder opening"));

String arSTypeWidth[] = {"C", "F", "M", "P", "S", "U"};
double arDWSponning[] = {U(495), U(605), U(725), U(887), U(1085) ,U(1285)};
String arSTypeHeight[] = {"25", "01", "02", "04", "06", "08", "10", "12"};
double arDHSponning[] = {U(491), U(639), U(719), U(919), U(1119) ,U(1339), U(1541), U(1741)};

PropString sTypeWidth(0, arSTypeWidth, T("Type breedte"));
PropString sTypeHeight(1, arSTypeHeight, T("Type hoogte"));
double dWSponning = arDWSponning[ arSTypeWidth.find(sTypeWidth,0) ];
double dHSponning = arDHSponning[ arSTypeHeight.find(sTypeHeight,0) ];

String arSDetail[] = {T("Geprofileerde pan"), T("Vlakke pan"), T("Horizontal/verticale aftimmering")};
int arNDetail[] = {1,2,3};
PropString sDetail(2, arSDetail, T("Detailering"));
int nDetail = arNDetail[arSDetail.find(sDetail,0)];

PropDouble dAboveZn0(2, U(4), T("Maat aftimmering boven sporen"));
PropDouble dBelowZn0(3, U(12), T("Maat aftimmering onder sporen"));
PropDouble dTSh(4, U(12), T("Dikte aftimmering"));

PropDouble dWTrimmerTop(5, U(), T("Dikte raveling boven"));

PropInt nNrOfExtraRaftersLeft(0,0,T("Extra sporen links"));
PropInt nNrOfExtraRaftersRight(1,0,T("Extra sporen rechts"));

String arSYesNo[] = {T("Ja"),T("Nee")};
int arNYesNo[] = {_kYes, _kNo};
PropString sCutEdgeRafters(3,arSYesNo,T("Randspoor doorsnijden"));
int nCutEdgeRafters = arNYesNo[arSYesNo.find(sCutEdgeRafters,0)];

PropString sDimStyleDim(4, _DimStyles, T("Maatvoeringsstijl maatvoering"));
PropString sDimStyleText(5, _DimStyles, T("Maatvoeringsstijl text"));

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                           Insert
if( _bOnInsert ){
	//do insert procedure only once.
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Selecteer een element
	_Element.append(getElement(T("Selecteer een element")));
	
	//Select insertion point; upper left corner of opening
	_Pt0 = getPoint(T("Selecteer het referentiepunt voor de positie in de breedte."));
	

	//Show dialog with default values
	showDialogOnce("_Default");
	
//	//return to drawing; _bOnInsert == FALSE;
//	return;
}


//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                    Global variables

if( nDebugMode == 1 )reportNotice("\n"+"Define global variables");

//Check if there is an element selected
if( _Element.length() == 0 ){eraseInstance(); return;}
Element el0 = _Element[0];
Element arElementInvolved[0];

Vector3d vx = el0.vecX();
Vector3d vy = el0.vecY();
Vector3d vz = el0.vecZ();

Group grpEl = el0.elementGroup();
Group grpFloor(grpEl.namePart(0)+"\\"+grpEl.namePart(1));
Group arGrpEl[] = grpFloor.subGroups(FALSE);
for( int i=0;i<arGrpEl.length();i++ ){
	Group grp = arGrpEl[i];
	
	Element elLinked = grp.elementLinked();
	if( elLinked.bIsValid() ){
		if( elLinked.vecZ().isParallelTo(el0.vecZ()) && abs(el0.vecZ().dotProduct(el0.ptOrg() - elLinked.ptOrg())) < U(0.1) ){
			//_Element.append(elLinked);
			arElementInvolved.append(elLinked);
		}
	}
}

double dRoofSlope = _ZW.angleTo(vz, vx);

double dElBack;
for( int i=-5;i<1;i++ )
	dElBack+=el0.zone(i).dH();

Line lnZW(_Pt0, _ZW);
Point3d ptReference = lnZW.intersect(Plane(_PtW + _ZW * dMinimumHeight, _ZW),0);
Line lnY(ptReference, _ZW.crossProduct(vx));
//ptReference = lnY.intersect(Plane(el0.ptOrg() + vz * dAboveZn0, vz),0);

ptReference = lnY.intersect(Plane(el0.ptOrg() - vz * dElBack, vz),0);
ptReference += vz * (dElBack + dAboveZn0);
ptReference.vis(1);

double dHReference = dHSponning + U(12) + U(12) + dHeightAboveTile;
Point3d ptReferenceTmp = ptReference - vy * dHReference;
ptReferenceTmp.vis(1);

Sheet arShTile[] = el0.sheet(5);
DimLine dimLineTmp(el0.ptOrg(), vy, -vx);
Point3d arPtShTile[] = dimLineTmp.collectDimPoints(arShTile, _kRight);
Line lnOrderPoints(el0.ptOrg(), vy);
arPtShTile = lnOrderPoints.orderPoints(arPtShTile);
for( int i=0;i<arPtShTile.length();i++ ){
	Point3d pt = arPtShTile[i];
	pt.vis();
	
	double dDist = vy.dotProduct(ptReferenceTmp - pt);
	if( dDist<0 ){
		ptReference = ptReference + vy * -dDist;
		break;
	}
}
ptReference.vis(3);
_Pt0 = ptReference;

//Calculate insertion point based on reference point (insertion point is center of opening)
Point3d ptInsert = _Pt0 - 0.5 * vy * (dHSponning + 2 * dTSh);

Point3d ptSponningTL = ptReference - vy * dTSh - vx * .5 * dWSponning;
Point3d ptSponningBL = ptSponningTL - vy * dHSponning;
Point3d ptSponningBR = ptSponningBL + vx * dWSponning;
Point3d ptSponningTR = ptSponningBR + vy * dHSponning;
PLine plSponningEdge(ptSponningTL, ptSponningBL, ptSponningBR, ptSponningTR);
plSponningEdge.close();
plSponningEdge.vis(2);

Point3d ptReferenceTL = ptReference - vx * (.5 * dWSponning + dTSh);
Point3d ptReferenceBL = ptReferenceTL - vy * (dHSponning + 2 * dTSh);
Point3d ptReferenceBR = ptReferenceBL + vx * (dWSponning + 2 * dTSh);
Point3d ptReferenceTR = ptReferenceBR + vy * (dHSponning + 2 * dTSh);
Point3d ptTop = (ptReferenceTL + ptReferenceTR)/2 - vz * dAboveZn0;
Point3d ptLeft = (ptReferenceTL + ptReferenceBL)/2 - vz * dAboveZn0;
Point3d ptBottom = (ptReferenceBL + ptReferenceBR)/2 - vz * dAboveZn0;
Point3d ptRight = (ptReferenceBR + ptReferenceTR)/2 - vz * dAboveZn0;


PLine plOpeningEdge(ptReferenceTL, ptReferenceBL, ptReferenceBR, ptReferenceTR);
plOpeningEdge.close();
PLine plOpeningCross01(ptReferenceTL, ptReferenceBR);
PLine plOpeningCross02(ptReferenceTR, ptReferenceBL);

Display dp(-1);
dp.color(3);
dp.draw(plOpeningEdge);
dp.draw(plOpeningCross01);
dp.draw(plOpeningCross02);

Body bdOpening(plOpeningEdge, vz * el0.zone(0).dH(), -1);

//Draw dimensioning
Display dpDim(2);
dpDim.dimStyle(sDimStyleDim);
DimLine dimLineBottom(ptReferenceBL + vy * U(100), vx, vy);
Dim dimBottom(dimLineBottom, ptReferenceBL, ptReferenceBR);
dpDim.draw(dimBottom);
DimLine dimLineRight(ptReferenceBR - vx * U(100), vy, -vx);
Dim dimRight(dimLineRight, ptReferenceBR, ptReferenceTR);
dpDim.draw(dimRight);

//Draw text
Display dpText(2);
dpText.dimStyle(sDimStyleText);
dpText.draw("Velux "+sTypeWidth+sTypeHeight, ptReference - vy * U(50), vx, vy, 0, 0);

int n = TRUE;
int n2 = (FALSE && FALSE);

// add special context menu action to trigger the regeneration of the constuction
String sTriggerConstruction = T("Generate constuction");
addRecalcTrigger(_kContext, sTriggerConstruction );
String sTriggerDeleteConstruction = T("Delete constuction");
addRecalcTrigger(_kContext, sTriggerDeleteConstruction );
if (nDebugMode>0) reportNotice("\nExec trigger is "+_kExecuteKey); 

//Script stops executing here if write isn't enabled yet
if( !_bOnDebug ){
	if( !_bOnInsert ){
		if( (!(_bOnWriteEnabled && _kExecuteKey==sTriggerConstruction) && _kExecuteKey!=sTriggerDeleteConstruction) )return;
	}
}


//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                     Clear Map
if( nDebugMode == 1 )reportNotice("\n"+"Clear map");

if( _Map.hasEntity("tslBmCutZn04") ){
	Entity ent = _Map.getEntity("tslBmCutZn04");
	ent.dbErase();
	_Map.removeAt("tslBmCutZn04", TRUE);
}
if( _Map.hasEntity("tslBmCutZn05") ){
	Entity ent = _Map.getEntity("tslBmCutZn05");
	ent.dbErase();
	_Map.removeAt("tslBmCutZn05", TRUE);
}
if( _Map.hasEntity("tslBmCutZn06") ){
	Entity ent = _Map.getEntity("tslBmCutZn06");
	ent.dbErase();
	_Map.removeAt("tslBmCutZn06", TRUE);
}
int nIndex = 0;
while( _Map.hasEntity("tslBmCut"+nIndex) ){
	Entity ent = _Map.getEntity("tslBmCut"+nIndex);
	ent.dbErase();
	_Map.removeAt("tslBmCut"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("bmExtraRafterLeft"+nIndex) ){
	Entity ent = _Map.getEntity("bmExtraRafterLeft"+nIndex);
	ent.dbErase();
	_Map.removeAt("bmExtraRafterLeft"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("bmExtraRafterRight"+nIndex) ){
	Entity ent = _Map.getEntity("bmExtraRafterRight"+nIndex);
	ent.dbErase();
	_Map.removeAt("bmExtraRafterRight"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("bm"+nIndex) ){
	Entity ent = _Map.getEntity("bm"+nIndex);
	ent.dbErase();
	_Map.removeAt("bm"+nIndex, TRUE);
	nIndex++;
}
if( nDebugMode == 1 )reportNotice("\n"+"Clear map: Created beams finished");

nIndex = 0;
while( _Map.hasEntity("sh"+nIndex) ){
	Entity ent = _Map.getEntity("sh"+nIndex);
	ent.dbErase();
	_Map.removeAt("sh"+nIndex, TRUE);
	nIndex++;
}

if( nDebugMode == 1 )reportNotice("\n"+"Clear map: Created sheets finished");

nIndex = 0;
while( _Map.hasEntity("bmRest"+nIndex) ){
	Entity entOriginal = _Map.getEntity("bmOriginal"+nIndex);
	Beam bmOriginal = (Beam)entOriginal;
	Entity entRest = _Map.getEntity("bmRest"+nIndex);
	Beam bmRest = (Beam)entRest;
	if( nDebugMode == 1 )reportNotice("\n"+"Clear map: Beams to join are found in _Map. Index = "+nIndex);
	
	if( !bmOriginal.bIsValid() || !bmRest.bIsValid() ){
		reportNotice("Een van de gesplitste balken is niet langer geldig, en kan niet gejoind worden!");
	}
	else{
		if( nDebugMode == 1 )reportNotice("\n"+"Clear map: Join beams. Index = "+nIndex);
		bmOriginal.dbJoin(bmRest);
		if( nDebugMode == 1 )reportNotice("\n"+"Clear map: Beams joined. Index = "+nIndex);
	}
	
	_Map.removeAt("bmRest"+nIndex, TRUE);
	_Map.removeAt("bmOriginal"+nIndex, TRUE);

	nIndex++;	
}
if( nDebugMode == 1 )reportNotice("\n"+"Clear map: finished");

//Script stops executing here if write isn't enabled yet
if( _bOnWriteEnabled && _kExecuteKey==sTriggerDeleteConstruction ){
	eraseInstance();
	return;
}

//find intersecting elements, fill array of beams and sheets
Element arElIntersect[0];
Body arBdIntersect[0];

Beam arBmEdge[0];
Beam arBm[0];
Sheet arSh[0];
GenBeam arGBm[0];
for( int e=0;e<arElementInvolved.length();e++ ){
	Element elThis = arElementInvolved[e];
	
	Beam arBmThisEl[] = elThis.beam();
	Beam arBmThisElVert[] = elThis.vecX().filterBeamsPerpendicularSort(arBmThisEl);
	for( int i=0;i<arBmThisElVert.length();i++ ){
		Beam bm = arBmThisEl[i];
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		if( (elThis.vecY().dotProduct(ptInsert - ptMin) * elThis.vecY().dotProduct(ptInsert - ptMax)) < 0 ){
			arBmEdge.append(bm);
			break;
		}
	}
	
	for( int i=(arBmThisElVert.length()-1);i>-1;i-- ){
		Beam bm = arBmThisEl[i];
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		if( (elThis.vecY().dotProduct(ptInsert - ptMin) * elThis.vecY().dotProduct(ptInsert - ptMax)) < 0 ){
			arBmEdge.append(bm);
			break;
		}
	}
	
	Body bdEl(elThis.plEnvelope(), elThis.vecZ() * 2*elThis.zone(0).dH(), -.5);
//	bdEl.vis(e);
	if( bdEl.hasIntersection(bdOpening) ){
		arElIntersect.append(elThis);
		arBdIntersect.append(bdEl);
		
		//Assign tsl to this element
		assignToElementGroup(elThis, FALSE, 0, 'I');
		
		//Fill array of beams and sheets
		arBm.append(arBmThisEl);
		arSh.append(elThis.sheet());
		arGBm.append(elThis.genBeam());
	}
}

Sheet arShZn01[0];
Sheet arShZn04[0];
Sheet arShZn05[0];
Sheet arShZn06[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() == 1 ){
		arShZn01.append(sh);
	}
	else if( sh.myZoneIndex() == 4 ){
		arShZn04.append(sh);
	}
	else if( sh.myZoneIndex() == 5 ){
		arShZn05.append(sh);
	}
	else if( sh.myZoneIndex() == -1 ){
		arShZn06.append(sh);
	}
	else{
	}
}

//DEBUG
if( _bOnDebug ){
	Display dpDebug(-1);
	int arNDebugZones[] = {0,5};
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( arNDebugZones.find(gBm.myZoneIndex()) != -1 ){
//			dpDebug.color(gBm.color());
//			dpDebug.draw(gBm.realBody());
		}
	}
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                 Define a couple of arrays to be able to create the beams in a for loop.

//Default length
double dDefaultLength = U(100);
double dBmH = el0.zone(0).dH();
double dBmW = el0.dBeamHeight();

if( dWTrimmerTop == 0 ){
	dWTrimmerTop.set(dBmW);
}

Point3d arPtBmOrg[0];
Vector3d arVBmX[0];
Vector3d arVBmY[0];
Vector3d arVBmZ[0];
double arDBmL[0];
double arDBmW[0];
double arDBmH[0];
int arNFlagX[0];
int arNFlagY[0];
int arNFlagZ[0];

//Beam to stretch to on the top or lefthand side.
Beam arBmToStretchTopLeft[0];
//Beam to stretch to on the bottom or righthand side.
Beam arBmToStretchBottomRight[0];

//Beamcuts
Map arMapBmCut[0];

//Array of beams to split
Beam arBmToSplit[0];

double dWBattenTile = U(70);

if( nDetail == 0 ){//Standaard HSB

}
else if( nDetail == 1 || nDetail == 2 ){//Geprofileerde/vlakke pan

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	Point3d ptBmOrg = ptTop + vy * dBmW;
	ptBmOrg.vis();

	Line lnBm(ptBmOrg, vx);
	int bLeftSet = FALSE;
	int bRightSet = FALSE;
	double dLeft;
	double dRight;
	Beam bmLeft = Beam();
	Beam bmRight = Beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.vecX().isParallelTo(vx) )continue;
		if( arBmToSplit.find(bm) != -1 )continue;
		if( vz.dotProduct(el0.ptOrg() - bm.ptCen()) > dBmH )continue;//Outside zone 0	
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
		Vector3d vNormalPlane(bm.vecD(vx));
		Plane pnBm(bm.ptCen(), vNormalPlane);
		Point3d ptIntersect = lnBm.intersect(pnBm, 0);
		if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
		if( (vx.dotProduct((ptLeft - vx * 2.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 2.5 * dBmW) - ptIntersect)) < 0 ){
			if( !nCutEdgeRafters ){
				if( arBmEdge.find(bm) != -1 ){
					continue;
				}
			}
			arBmToSplit.append(bm);
			continue;
		}

		double dDist = vx.dotProduct(ptIntersect - ptBmOrg);
		if( dDist<0 ){
			if( !bLeftSet ){
				dLeft = dDist;
				bmLeft = bm;
				bLeftSet = TRUE;
			}
			else{
				if( (dDist-dLeft) > dEps ){
					dLeft = dDist;
					bmLeft = bm;
				}
			}
		}
		else{
			if( !bRightSet ){
				dRight = dDist;
				bmRight = bm;
				bRightSet = TRUE;
			}
			else{
				if( (dRight-dDist) > dEps ){
					dRight = dDist;
					bmRight = bm;
				}
			}
		}
	}
	
	if( nNrOfExtraRaftersLeft > 0 ){
		Point3d ptBmLeft = bmLeft.ptCen() + vx * .5 * bmLeft.dD(vx);
		Point3d ptOpLeft = ptReferenceTL - vx * (dTSh + 2 * dBmW);
		
		double dSpaceAvailable = vx.dotProduct(ptOpLeft - ptBmLeft);
		
		int nAmountAfter = 1;
		for( int i=0;i<nNrOfExtraRaftersLeft;i++ ){
			Beam bmExtraRafter = bmLeft.dbCopy();
			
			if( dSpaceAvailable > dBmW ){
				bmExtraRafter.transformBy(vx*dBmW);
				bmLeft = bmExtraRafter;
				nAmountAfter++;
			}
			else{
				bmExtraRafter.transformBy(-vx*dBmW * nAmountAfter);
				nAmountAfter++;
			}
			dSpaceAvailable -= dBmW;
			_Map.setEntity("bmExtraRafterLeft"+i, bmExtraRafter);
			arBm.append(bmExtraRafter);
		}
	}
	
	if( nNrOfExtraRaftersRight > 0 ){
		Point3d ptBmRight = bmRight.ptCen() - vx * .5 * bmRight.dD(vx);
		Point3d ptOpRight = ptReferenceTR + vx * (dTSh + 2 * dBmW);
		
		double dSpaceAvailable = vx.dotProduct(ptBmRight - ptOpRight);
		
		int nAmountAfter = 1;
		for( int i=0;i<nNrOfExtraRaftersRight;i++ ){
			Beam bmExtraRafter = bmRight.dbCopy();
			
			if( dSpaceAvailable > dBmW ){
				bmExtraRafter.transformBy(-vx*dBmW);
				bmRight = bmExtraRafter;
				nAmountAfter++;
			}
			else{
				bmExtraRafter.transformBy(vx*dBmW * nAmountAfter);
				nAmountAfter++;
			}
			dSpaceAvailable -= dBmW;
			_Map.setEntity("bmExtraRafterRight"+i, bmExtraRafter);
			arBm.append(bmExtraRafter);
		}
	}
		
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWTrimmerTop);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(bmLeft);
	arBmToStretchBottomRight.append(bmRight);
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBottom - vy * dBmW;
	ptBmOrg.vis();

	lnBm = Line(ptBmOrg, vx);
	bLeftSet = FALSE;
	bRightSet = FALSE;
	dLeft = double();
	dRight = double();
	bmLeft = Beam();
	bmRight = Beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.vecX().isParallelTo(vx) )continue;
		if( arBmToSplit.find(bm) != -1 )continue;
		if( vz.dotProduct(el0.ptOrg() - bm.ptCen()) > dBmH )continue;//Outside zone 0	
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
		Vector3d vNormalPlane(bm.vecD(vx));
		Plane pnBm(bm.ptCen(), vNormalPlane);
		Point3d ptIntersect = lnBm.intersect(pnBm, 0);
		if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
		if( (vx.dotProduct((ptLeft - vx * 2.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 2.5 * dBmW) - ptIntersect)) < 0 ){
			if( !nCutEdgeRafters ){
				if( arBmEdge.find(bm) != -1 ){
					continue;
				}
			}
			arBmToSplit.append(bm);
			continue;
		}

		double dDist = vx.dotProduct(ptIntersect - ptBmOrg);
		if( dDist<0 ){
			if( !bLeftSet ){
				dLeft = dDist;
				bmLeft = bm;
				bLeftSet = TRUE;
			}
			else{
				if( (dDist-dLeft) > dEps ){
					dLeft = dDist;
					bmLeft = bm;
				}
			}
		}
		else{
			if( !bRightSet ){
				dRight = dDist;
				bmRight = bm;
				bRightSet = TRUE;
			}
			else{
				if( (dRight-dDist) > dEps ){
					dRight = dDist;
					bmRight = bm;
				}
			}
		}
	}
		
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(bmLeft);
	arBmToStretchBottomRight.append(bmRight);
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft;
	ptBmOrg.vis();

	//bmcut
	Map mapLeft1;
	mapLeft1.setPoint3d("ptOrigin", ptBmOrg - vx * (dBmW - U(12.5)) - vz * U(25));
	mapLeft1.setVector3d("vx",vy);
	mapLeft1.setVector3d("vy",vx);
	mapLeft1.setVector3d("vz",vz);
	mapLeft1.setDouble("dDX",2*dHSponning);
	mapLeft1.setDouble("dDY",U(500));
	mapLeft1.setDouble("dDZ",U(500));
	mapLeft1.setInt("nFlagX",0);
	mapLeft1.setInt("nFlagY",1);
	mapLeft1.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapLeft1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft - vx * dBmW;
	ptBmOrg.vis();

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight;
	ptBmOrg.vis();

	//bmcut
	Map mapRight1;
	mapRight1.setPoint3d("ptOrigin", ptBmOrg + vx * (dBmW - U(12.5)) - vz * U(25));
	mapRight1.setVector3d("vx",vy);
	mapRight1.setVector3d("vy",vx);
	mapRight1.setVector3d("vz",vz);
	mapRight1.setDouble("dDX",2*dHSponning);
	mapRight1.setDouble("dDY",U(500));
	mapRight1.setDouble("dDZ",U(500));
	mapRight1.setInt("nFlagX",0);
	mapRight1.setInt("nFlagY",-1);
	mapRight1.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapRight1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight + vx * dBmW;
	ptBmOrg.vis();

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(Map());


	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                       Top 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

	ptBmOrg = ptTop + vy * dBmW;
	ptBmOrg.vis();

	Map mapTop2;
	mapTop2.setPoint3d("ptOrigin", ptBmOrg - vy * U(12.5) - vz * U(25));
	mapTop2.setVector3d("vx",vx);
	mapTop2.setVector3d("vy",vy);
	mapTop2.setVector3d("vz",vz);
	mapTop2.setDouble("dDX",2*dHSponning);
	mapTop2.setDouble("dDY",U(500));
	mapTop2.setDouble("dDZ",U(500));
	mapTop2.setInt("nFlagX",0);
	mapTop2.setInt("nFlagY",-1);
	mapTop2.setInt("nFlagZ",1);


	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * dTSh - U(2));
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapTop2);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBottom - vy * dBmW;
	ptBmOrg.vis();

	Map mapBottom2;
	mapBottom2.setPoint3d("ptOrigin", ptBmOrg + vy * U(12.5) - vz * U(25));
	mapBottom2.setVector3d("vx",vx);
	mapBottom2.setVector3d("vy",vy);
	mapBottom2.setVector3d("vz",vz);
	mapBottom2.setDouble("dDX",2*dHSponning);
	mapBottom2.setDouble("dDY",U(500));
	mapBottom2.setDouble("dDZ",U(500));
	mapBottom2.setInt("nFlagX",0);
	mapBottom2.setInt("nFlagY",1);
	mapBottom2.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * dTSh - U(2));
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapBottom2);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                       Top 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

	ptBmOrg = ptTop + vy * dBmW;
	ptBmOrg.vis();

	//bmcut
	Map mapTop3;
	mapTop3.setPoint3d("ptOrigin", ptBmOrg + vy * (U(70) - U(30)) + vz * (U(42) - U(21)));
	mapTop3.setVector3d("vx",vx);
	mapTop3.setVector3d("vy",vy);
	mapTop3.setVector3d("vz",vz);
	mapTop3.setDouble("dDX",2*dWSponning);
	mapTop3.setDouble("dDY",U(500));
	mapTop3.setDouble("dDZ",U(500));
	mapTop3.setInt("nFlagX",0);
	mapTop3.setInt("nFlagY",1);
	mapTop3.setInt("nFlagZ",1);


	if( nDetail == 2 ){//Vlakke pan
		mapTop3 = Map();
	}

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * (dTSh + dBmW + U(70)));
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapTop3);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBottom - vy * dBmW;
	ptBmOrg.vis();

	//bmcut
	Map mapBottom3;
	mapBottom3.setPoint3d("ptOrigin", ptBmOrg - vy * (U(70) - U(30)) + vz * (U(42) - U(21)));
	mapBottom3.setVector3d("vx",vx);
	mapBottom3.setVector3d("vy",vy);
	mapBottom3.setVector3d("vz",vz);
	mapBottom3.setDouble("dDX",2*dWSponning);
	mapBottom3.setDouble("dDY",U(500));
	mapBottom3.setDouble("dDZ",U(500));
	mapBottom3.setInt("nFlagX",0);
	mapBottom3.setInt("nFlagY",-1);
	mapBottom3.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * (dTSh + dBmW + U(70)));
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapBottom3);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft - vx * dBmW;
	ptBmOrg.vis();

	if( nDetail == 2 ){//Vlakke pan
		dWBattenTile = U(132);
	}

	//bmcut
	Map mapLeft3;
	mapLeft3.setPoint3d("ptOrigin", ptBmOrg - vx * (dWBattenTile - U(30)) + vz * (U(42) - U(21)));
	mapLeft3.setVector3d("vx",vy);
	mapLeft3.setVector3d("vy",vx);
	mapLeft3.setVector3d("vz",vz);
	mapLeft3.setDouble("dDX",2*dHSponning);
	mapLeft3.setDouble("dDY",U(500));
	mapLeft3.setDouble("dDZ",U(500));
	mapLeft3.setInt("nFlagX",0);
	mapLeft3.setInt("nFlagY",-1);
	mapLeft3.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWBattenTile);
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapLeft3);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight + vx * dBmW;
	ptBmOrg.vis();

	if( nDetail == 2 ){//Vlakke pan
		dWBattenTile = U(132);
	}

	//bmcut
	Map mapRight3;
	mapRight3.setPoint3d("ptOrigin", ptBmOrg + vx * (dWBattenTile - U(30)) + vz * (U(42) - U(21)));
	mapRight3.setVector3d("vx",vy);
	mapRight3.setVector3d("vy",vx);
	mapRight3.setVector3d("vz",vz);
	mapRight3.setDouble("dDX",2*dHSponning);
	mapRight3.setDouble("dDY",U(500));
	mapRight3.setDouble("dDZ",U(500));
	mapRight3.setInt("nFlagX",0);
	mapRight3.setInt("nFlagY",1);
	mapRight3.setInt("nFlagZ",1);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWBattenTile);
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapRight3);
}
else if( nDetail == 3 ){//horizontale/verticale aftimmering
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	Point3d ptProfile = ptSponningTL + vx * .5 * dWSponning + vy * U(24) - vz * (U(83) - U(13)*tan(dRoofSlope));
	Line lnZn06Top(ptProfile, _ZW.crossProduct(vx));
	Point3d ptZn06Top = lnZn06Top.intersect(Plane(el0.ptOrg() - vz * (el0.zone(0).dH() + el0.zone(-1).dH()), vz),0);
	Point3d ptBmOrg = ptZn06Top + vy * U(16) + vz * el0.zone(-1).dH();
	ptBmOrg.vis();
	Point3d ptBmTop1 = ptBmOrg;

	Line lnBm(ptBmOrg, vx);
	int bLeftSet = FALSE;
	int bRightSet = FALSE;
	double dLeft;
	double dRight;
	Beam bmLeft = Beam();
	Beam bmRight = Beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.vecX().isParallelTo(vx) )continue;
		if( arBmToSplit.find(bm) != -1 )continue;
		if( vz.dotProduct(el0.ptOrg() - bm.ptCen()) > dBmH )continue;//Outside zone 0	
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
		Vector3d vNormalPlane(bm.vecD(vx));
		Plane pnBm(bm.ptCen(), vNormalPlane);
		Point3d ptIntersect = lnBm.intersect(pnBm, 0);
		if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
		if( (vx.dotProduct((ptLeft - vx * 2.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 2.5 * dBmW) - ptIntersect)) < 0 ){
			if( !nCutEdgeRafters ){
				if( arBmEdge.find(bm) != -1 ){
					continue;
				}
			}
			arBmToSplit.append(bm);
			continue;
		}

		double dDist = vx.dotProduct(ptIntersect - ptBmOrg);
		if( dDist<0 ){
			if( !bLeftSet ){
				dLeft = dDist;
				bmLeft = bm;
				bLeftSet = TRUE;
			}
			else{
				if( (dDist-dLeft) > dEps ){
					dLeft = dDist;
					bmLeft = bm;
				}
			}
		}
		else{
			if( !bRightSet ){
				dRight = dDist;
				bmRight = bm;
				bRightSet = TRUE;
			}
			else{
				if( (dRight-dDist) > dEps ){
					dRight = dDist;
					bmRight = bm;
				}
			}
		}
	}
	
	if( nNrOfExtraRaftersLeft > 0 ){
		Point3d ptBmLeft = bmLeft.ptCen() + vx * .5 * bmLeft.dD(vx);
		Point3d ptOpLeft = ptReferenceTL - vx * (dTSh + 2 * dBmW);
		
		double dSpaceAvailable = vx.dotProduct(ptOpLeft - ptBmLeft);
		
		int nAmountAfter = 1;
		for( int i=0;i<nNrOfExtraRaftersLeft;i++ ){
			Beam bmExtraRafter = bmLeft.dbCopy();
			
			if( dSpaceAvailable > dBmW ){
				bmExtraRafter.transformBy(vx*dBmW);
				bmLeft = bmExtraRafter;
				nAmountAfter++;
			}
			else{
				bmExtraRafter.transformBy(-vx*dBmW * nAmountAfter);
				nAmountAfter++;
			}
			dSpaceAvailable -= dBmW;
			_Map.setEntity("bmExtraRafterLeft"+i, bmExtraRafter);
			arBm.append(bmExtraRafter);
		}
	}
	
	if( nNrOfExtraRaftersRight > 0 ){
		Point3d ptBmRight = bmRight.ptCen() - vx * .5 * bmRight.dD(vx);
		Point3d ptOpRight = ptReferenceTR + vx * (dTSh + 2 * dBmW);
		
		double dSpaceAvailable = vx.dotProduct(ptBmRight - ptOpRight);
		
		int nAmountAfter = 1;
		for( int i=0;i<nNrOfExtraRaftersRight;i++ ){
			Beam bmExtraRafter = bmRight.dbCopy();
			
			if( dSpaceAvailable > dBmW ){
				bmExtraRafter.transformBy(-vx*dBmW);
				bmRight = bmExtraRafter;
				nAmountAfter++;
			}
			else{
				bmExtraRafter.transformBy(vx*dBmW * nAmountAfter);
				nAmountAfter++;
			}
			dSpaceAvailable -= dBmW;
			_Map.setEntity("bmExtraRafterRight"+i, bmExtraRafter);
			arBm.append(bmExtraRafter);
		}
	}
	
	//bmcut
	Map mapTop1;
	mapTop1.setPoint3d("ptOrigin", ptBmOrg - vy * U(6));
	mapTop1.setVector3d("vx",vx);
	mapTop1.setVector3d("vy",_ZW.crossProduct(vx));
	mapTop1.setVector3d("vz",_ZW);
	mapTop1.setDouble("dDX",U(2000));
	mapTop1.setDouble("dDY",U(500));
	mapTop1.setDouble("dDZ",U(500));
	mapTop1.setInt("nFlagX",0);
	mapTop1.setInt("nFlagY",0);
	mapTop1.setInt("nFlagZ",-1);

	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWTrimmerTop);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(bmLeft);
	arBmToStretchBottomRight.append(bmRight);
	arMapBmCut.append(mapTop1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptProfile = ptSponningBL + vx * .5 * dWSponning - vy * U(24) - vz * (U(83) - U(13)*tan(90-dRoofSlope));
	Line lnZn06Bottom(ptProfile, _ZW);
	Point3d ptZn06Bottom = lnZn06Bottom.intersect(Plane(el0.ptOrg() - vz * (el0.zone(0).dH() + el0.zone(-1).dH()), vz),0);
	ptBmOrg = ptZn06Bottom - vy * U(16) + vz * el0.zone(-1).dH();
	ptBmOrg.vis();
	Point3d ptBmBottom1 = ptBmOrg;

	lnBm = Line(ptBmOrg, vx);
	bLeftSet = FALSE;
	bRightSet = FALSE;
	dLeft = double();
	dRight = double();
	bmLeft = Beam();
	bmRight = Beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.vecX().isParallelTo(vx) )continue;
		if( arBmToSplit.find(bm) != -1 )continue;
		if( vz.dotProduct(el0.ptOrg() - bm.ptCen()) > dBmH )continue;//Outside zone 0	
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
		Vector3d vNormalPlane(bm.vecD(vx));
		Plane pnBm(bm.ptCen(), vNormalPlane);
		Point3d ptIntersect = lnBm.intersect(pnBm, 0);
		if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
		if( (vx.dotProduct((ptLeft - vx * 2.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 2.5 * dBmW) - ptIntersect)) < 0 ){
			if( !nCutEdgeRafters ){
				if( arBmEdge.find(bm) != -1 ){
					continue;
				}
			}
			arBmToSplit.append(bm);
			continue;
		}

		double dDist = vx.dotProduct(ptIntersect - ptBmOrg);
		if( dDist>0 ){
			if( !bLeftSet ){
				dLeft = dDist;
				bmLeft = bm;
				bLeftSet = TRUE;
			}
			else{
				if( (dLeft-dDist) > dEps ){
					dLeft = dDist;
					bmLeft = bm;
				}
			}
		}
		else{
			if( !bRightSet ){
				dRight = dDist;
				bmRight = bm;
				bRightSet = TRUE;
			}
			else{
				if( (dDist-dRight) > dEps ){
					dRight = dDist;
					bmRight = bm;
				}
			}
		}
	}

	//bmcut
	Map mapBottom1;
	mapBottom1.setPoint3d("ptOrigin", ptBmOrg + vy * U(6));
	mapBottom1.setVector3d("vx",vx);
	mapBottom1.setVector3d("vy",_ZW.crossProduct(vx));
	mapBottom1.setVector3d("vz",_ZW);
	mapBottom1.setDouble("dDX",U(2000));
	mapBottom1.setDouble("dDY",U(500));
	mapBottom1.setDouble("dDZ",U(500));
	mapBottom1.setInt("nFlagX",0);
	mapBottom1.setInt("nFlagY",1);
	mapBottom1.setInt("nFlagZ",0);	

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(bmLeft);
	arBmToStretchBottomRight.append(bmRight);
	arMapBmCut.append(mapBottom1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft;
	ptBmOrg.vis();

	//bmcut
	Map mapLeft1;
	mapLeft1.setPoint3d("ptOrigin", ptBmOrg - vx * (dBmW - U(12.5)) - vz * U(25));
	mapLeft1.setVector3d("vx",vy);
	mapLeft1.setVector3d("vy",vx);
	mapLeft1.setVector3d("vz",vz);
	mapLeft1.setDouble("dDX",2*dHSponning);
	mapLeft1.setDouble("dDY",U(500));
	mapLeft1.setDouble("dDZ",U(500));
	mapLeft1.setInt("nFlagX",0);
	mapLeft1.setInt("nFlagY",1);
	mapLeft1.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapLeft1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft - vx * dBmW;
	ptBmOrg.vis();

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight;
	ptBmOrg.vis();

	//bmcut
	Map mapRight1;
	mapRight1.setPoint3d("ptOrigin", ptBmOrg + vx * (dBmW - U(12.5)) - vz * U(25));
	mapRight1.setVector3d("vx",vy);
	mapRight1.setVector3d("vy",vx);
	mapRight1.setVector3d("vz",vz);
	mapRight1.setDouble("dDX",2*dHSponning);
	mapRight1.setDouble("dDY",U(500));
	mapRight1.setDouble("dDZ",U(500));
	mapRight1.setInt("nFlagX",0);
	mapRight1.setInt("nFlagY",-1);
	mapRight1.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapRight1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight + vx * dBmW;
	ptBmOrg.vis();

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Top 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

	ptBmOrg = ptBmTop1 - vy * dBmW + vz * dBmH;
	ptBmOrg.vis();

	double dDY = vy.dotProduct(ptBmOrg - ptSponningTL) - U(48);

	//bmcut
	Point3d ptBmCutTop2 = ptBmOrg - vy * (dDY - U(13)) - vz * U(10);
	Map mapTop2;
	mapTop2.setPoint3d("ptOrigin", ptBmCutTop2);
	mapTop2.setVector3d("vx",vx);
	mapTop2.setVector3d("vy",vy);
	mapTop2.setVector3d("vz",vz);
	mapTop2.setDouble("dDX",2*dWSponning);
	mapTop2.setDouble("dDY",U(500));
	mapTop2.setDouble("dDZ",U(500));
	mapTop2.setInt("nFlagX",0);
	mapTop2.setInt("nFlagY",-1);
	mapTop2.setInt("nFlagZ",-1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning);
	arDBmW.append(dDY);
	arDBmH.append(dBmW);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapTop2);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Top 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

	ptBmOrg = ptBmCutTop2;
	ptBmOrg.vis();

	double dDZ = abs( vz.dotProduct(ptBmOrg - (ptProfile + vz * dTSh/cos(dRoofSlope))) ) + dBmW * tan(dRoofSlope);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning);
	arDBmW.append(dBmW);
	arDBmH.append(dDZ);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapTop1);
	
		//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Top 4
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

	ptBmOrg = ptBmCutTop2 - vy * U(13) + vz * U(10);
	ptBmOrg.vis();

	//bmcut
	Map mapTop4;
	mapTop4.setPoint3d("ptOrigin", ptBmOrg + vy * (U(70) - U(30)) + vz * (U(42) - U(21)));
	mapTop4.setVector3d("vx",vx);
	mapTop4.setVector3d("vy",vy);
	mapTop4.setVector3d("vz",vz);
	mapTop4.setDouble("dDX",2*dWSponning);
	mapTop4.setDouble("dDY",U(500));
	mapTop4.setDouble("dDZ",U(500));
	mapTop4.setInt("nFlagX",0);
	mapTop4.setInt("nFlagY",1);
	mapTop4.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * (dTSh + dBmW + U(70)));
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapTop4);
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Bottom 2
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBmBottom1 + vy * dBmW + vz * dBmH;
	ptBmOrg.vis();

	dDY = vy.dotProduct(ptSponningBL - ptBmOrg) - U(48);

	//bmcut
	Point3d ptBmCutBottom2 = ptBmOrg + vy * (dDY - U(13)) - vz * U(10);
	Map mapBottom2;
	mapBottom2.setPoint3d("ptOrigin", ptBmCutBottom2);
	mapBottom2.setVector3d("vx",vx);
	mapBottom2.setVector3d("vy",vy);
	mapBottom2.setVector3d("vz",vz);
	mapBottom2.setDouble("dDX",2*dWSponning);
	mapBottom2.setDouble("dDY",U(500));
	mapBottom2.setDouble("dDZ",U(500));
	mapBottom2.setInt("nFlagX",0);
	mapBottom2.setInt("nFlagY",1);
	mapBottom2.setInt("nFlagZ",-1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning);
	arDBmW.append(dDY);
	arDBmH.append(dBmW);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapBottom2);

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Bottom 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBmCutBottom2;
	ptBmOrg.vis();

	dDZ = abs( vz.dotProduct(ptBmOrg - (ptProfile + vz * dTSh/cos(dRoofSlope))) ) + dBmW * tan(dRoofSlope);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning);
	arDBmW.append(dBmW);
	arDBmH.append(dDZ);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapBottom1);
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Bottom 4
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	ptBmOrg = ptBmCutBottom2 + vy * U(13) + vz * U(10);
	ptBmOrg.vis();

	//bmcut
	Map mapBottom4;
	mapBottom4.setPoint3d("ptOrigin", ptBmOrg - vy * (U(70) - U(30)) + vz * (U(42) - U(21)));
	mapBottom4.setVector3d("vx",vx);
	mapBottom4.setVector3d("vy",vy);
	mapBottom4.setVector3d("vz",vz);
	mapBottom4.setDouble("dDX",2*dWSponning);
	mapBottom4.setDouble("dDY",U(500));
	mapBottom4.setDouble("dDZ",U(500));
	mapBottom4.setInt("nFlagX",0);
	mapBottom4.setInt("nFlagY",-1);
	mapBottom4.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dWSponning + 2 * (dTSh + dBmW + U(70)));
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapBottom4);
	
		//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft - vx * dBmW;
	ptBmOrg.vis();

	if( nDetail == 2 ){//Vlakke pan
		dWBattenTile = U(132);
	}

	//bmcut
	Map mapLeft3;
	mapLeft3.setPoint3d("ptOrigin", ptBmOrg - vx * (dWBattenTile - U(30)) + vz * (U(42) - U(21)));
	mapLeft3.setVector3d("vx",vy);
	mapLeft3.setVector3d("vy",vx);
	mapLeft3.setVector3d("vz",vz);
	mapLeft3.setDouble("dDX",2*dHSponning);
	mapLeft3.setDouble("dDY",U(500));
	mapLeft3.setDouble("dDZ",U(500));
	mapLeft3.setInt("nFlagX",0);
	mapLeft3.setInt("nFlagY",-1);
	mapLeft3.setInt("nFlagZ",1);

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWBattenTile);
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapLeft3);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight + vx * dBmW;
	ptBmOrg.vis();

	if( nDetail == 2 ){//Vlakke pan
		dWBattenTile = U(132);
	}

	//bmcut
	Map mapRight3;
	mapRight3.setPoint3d("ptOrigin", ptBmOrg + vx * (dWBattenTile - U(30)) + vz * (U(42) - U(21)));
	mapRight3.setVector3d("vx",vy);
	mapRight3.setVector3d("vy",vx);
	mapRight3.setVector3d("vz",vz);
	mapRight3.setDouble("dDX",2*dHSponning);
	mapRight3.setDouble("dDY",U(500));
	mapRight3.setDouble("dDZ",U(500));
	mapRight3.setInt("nFlagX",0);
	mapRight3.setInt("nFlagY",1);
	mapRight3.setInt("nFlagZ",1);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWBattenTile);
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arBmToStretchTopLeft.append(Beam());
	arBmToStretchBottomRight.append(Beam());
	arMapBmCut.append(mapRight3);
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                               Create beams
Beam arBmNew[0];

//Attributes of the TslInst::dbCreate() function
String sTslName = "HSB-BeamCut";
Vector3d vUcsX = vx;
Vector3d vUcsY = vy;
GenBeam lstGenBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int i=0;i<arPtBmOrg.length();i++ ){
	if( nDebugMode == 1 )reportNotice("\n"+"Create beam: nr. "+i);
	
	Beam bm;
	Point3d ptBmOrg = arPtBmOrg[i];
	Vector3d vBmX = arVBmX[i];
	Vector3d vBmY = arVBmY[i];
	Vector3d vBmZ = arVBmZ[i];
	double dBmL = arDBmL[i];
	double dBmW = arDBmW[i];
	double dBmH = arDBmH[i];
	int nFlagX = arNFlagX[i];
	int nFlagY = arNFlagY[i];
	int nFlagZ = arNFlagZ[i];
	Map mapBmCut = arMapBmCut[i];
	Beam bmL = arBmToStretchTopLeft[i];
	Beam bmR = arBmToStretchBottomRight[i];
	bm.dbCreate( ptBmOrg, vBmX, vBmY, vBmZ, dBmL, dBmW, dBmH, nFlagX, nFlagY, nFlagZ );
	
	Body bd = bm.realBody();
	int nNrOfIntersectingElements = 0;
	for( int j=0;j<arBdIntersect.length();j++ ){
		Body bdEl = arBdIntersect[j];
		Element el = arElIntersect[j];
		if( bd.hasIntersection(bdEl) ){
			if( nDebugMode == 1 )reportNotice("\nAssigned to element: "+el.code()+el.number());
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			break;
		}
	}
	
	//Add to map.
	_Map.setEntity("bm"+i,bm);
	//Stretch
	if( bmL.bIsValid() ){
		bm.stretchDynamicTo(bmL);
		bm.setBeamCode("RAVELING");
	}
	if( bmR.bIsValid() ){
		bm.stretchDynamicTo(bmR);
		bm.setBeamCode("RAVELING");
	}
	
	
	if( i >= 2 && i <= 5 ){
		if( arBmNew.length() > 1 ){
			bm.stretchDynamicTo(arBmNew[0]);
			bm.stretchDynamicTo(arBmNew[1]);
		}
	}
	if( nDetail ==1 || nDetail == 2 ){//Geprofileerde/vlakke pan
		//if( i >= 6 && i <= 7 ){
		//	if( arBmNew.length() > 4 ){
		//		bm.stretchDynamicTo(arBmNew[2]);
		//		bm.stretchDynamicTo(arBmNew[4]);
		//	}
		//}
		if( i >= 10 && i <= 11 ){
			if( arBmNew.length() > 9 ){
				bm.stretchDynamicTo(arBmNew[8]);
				bm.stretchDynamicTo(arBmNew[9]);
			}
		}
	}
	if( nDetail ==3 ){//horizontale/verticale aftimmering
		if( i >= 12 && i <= 13 ){
			if( arBmNew.length() > 11 ){
				bm.stretchDynamicTo(arBmNew[8]);
				bm.stretchDynamicTo(arBmNew[11]);
			}
		}
	}
	
	//Add beam cuts
	if( mapBmCut.length() > 0 ){
		TslInst tslBmCut;
		Beam arSingleBm[] = {bm};
		tslBmCut.dbCreate(sTslName,vUcsX,vUcsY,arSingleBm,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCut);
		_Map.setEntity("tslBmCut"+i, tslBmCut);

	}

	arBmNew.append(bm);
	//Apply color
	bm.setColor(2);
}

//Assign beams to element or floorgroup
for( int i=0;i<arBmNew.length();i++ ){
	Beam bm = arBmNew[i];
	Body bd = bm.realBody();
	int nNrOfIntersectingElements = 0;
	for( int j=0;j<arBdIntersect.length();j++ ){
		Body bdEl = arBdIntersect[j];
		Element el = arElIntersect[j];
		if( bd.hasIntersection(bdEl) ){
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			nNrOfIntersectingElements++;
			if( nNrOfIntersectingElements > 1 ){
				bm.assignToElementFloorGroup(el, TRUE, 0, 'Z');
				break;
			}
		}	
	}
}

//Split beams if they are in the way
int nNrOfBeamsSplitted = 0;
for( int i=0;i<arBmToSplit.length();i++ ){
	if( nDebugMode == 1 )reportNotice("\n"+"Split beams: nr. "+i);
	Beam bm = arBmToSplit[i];
//	Body bd = bm.realBody();
	
//	if( bd.hasIntersection(bdOpening) ){
		Beam bmRest = bm.dbSplit(ptInsert,ptInsert);
		if( nDebugMode == 1 )reportNotice("\n"+"Split beams: Splitted");
		_Map.setEntity("bmRest"+nNrOfBeamsSplitted, bmRest);
		if( nDebugMode == 1 )reportNotice("\n"+"Split beams: bmRest to _Map");
		_Map.setEntity("bmOriginal"+nNrOfBeamsSplitted, bm);
		if( nDebugMode == 1 )reportNotice("\n"+"Split beams: bmOriginal to _Map");
				
		if( vy.dotProduct(bm.ptCen() - bmRest.ptCen()) > 0 ){
			if( nDebugMode == 1 )reportNotice("\n"+"Split beams: stretch beams (if)");
			bm.stretchDynamicTo(arBmNew[0]);
			bmRest.stretchDynamicTo(arBmNew[1]);
		}
		else{
			if( nDebugMode == 1 )reportNotice("\n"+"Split beams: stretch beams (else)");
			bm.stretchDynamicTo(arBmNew[1]);
			bmRest.stretchDynamicTo(arBmNew[0]);
		}
		nNrOfBeamsSplitted++;
//	}		
}


//Cut sheeting

//Counter batten
double dTileTop;
int nTopSet = FALSE;
double dTileBottom;
int nBottomSet = FALSE;
Point3d ptRefTop = ptInsert + vy * .5 * (dHSponning + 2 * (dTSh+dBmW+U(70)-U(30)));
Point3d ptRefBottom = ptInsert - vy * .5 * (dHSponning + 2 * (dTSh+dBmW+U(70)-U(30)));
for( int i=0;i<arShZn05.length();i++ ){
	Sheet sh = arShZn05[i];
	Body bdSh = sh.realBody();
	
	Line lnSh(sh.ptCen() ,vx);
	Point3d ptIntersect = lnSh.intersect(Plane(ptInsert,vx),0);
	double dTop = vy.dotProduct((ptIntersect- vy * .5 * sh.solidLength()) - ptRefTop);
	if( dTop>0 ){
		if( !nTopSet ){
			nTopSet = TRUE;
			dTileTop = dTop;
		}
		else{
			if( (dTileTop-dTop)>dEps ){
				dTileTop = dTop;
			}
		}
	}

	double dBottom = -vy.dotProduct((ptIntersect+ vy * .5 * sh.solidLength()) - ptRefBottom);
	if( dBottom>0 ){
		if( !nBottomSet ){
			nBottomSet = TRUE;
			dTileBottom = dBottom;
		}
		else{
			if( (dTileBottom-dBottom)>dEps ){
				dTileBottom = dBottom;
			}
		}
	}
}


Point3d ptMidTiles = ptInsert + vy * (dTileTop - dTileBottom)/2;
Map mapBmCutZn04;
mapBmCutZn04.setPoint3d("ptOrigin",ptMidTiles);
mapBmCutZn04.setVector3d("vx",vx);
mapBmCutZn04.setVector3d("vy",vy);
mapBmCutZn04.setVector3d("vz",vz);
mapBmCutZn04.setDouble("dDX",dWSponning + 2 * (dTSh+dBmW+dWBattenTile));
mapBmCutZn04.setDouble("dDY",dHSponning + 2 * (dTSh+dBmW+U(70)-U(30)) + dTileTop+dTileBottom);
mapBmCutZn04.setDouble("dDZ",U(500));
mapBmCutZn04.setInt("nFlagX", 0);
mapBmCutZn04.setInt("nFlagY", 0);
mapBmCutZn04.setInt("nFlagZ", 0);

lstElements.setLength(0);
lstGenBeams.setLength(0);
lstPoints.setLength(0);
lstPropInt.setLength(0);
lstPropDouble.setLength(0);
lstPropString.setLength(0);
TslInst tslBmCutZn04;
tslBmCutZn04.dbCreate(sTslName,vUcsX,vUcsY,arShZn04,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCutZn04);
_Map.setEntity("tslBmCutZn04", tslBmCutZn04);

//tile lath
Map mapBmCutZn05;
mapBmCutZn05.setPoint3d("ptOrigin",ptInsert);
mapBmCutZn05.setVector3d("vx",vx);
mapBmCutZn05.setVector3d("vy",vy);
mapBmCutZn05.setVector3d("vz",vz);
mapBmCutZn05.setDouble("dDX",dWSponning + 2 * (dTSh+dBmW+dWBattenTile-U(25)));
mapBmCutZn05.setDouble("dDY",dHSponning + 2 * (dTSh+dBmW+U(70)-U(25)));
mapBmCutZn05.setDouble("dDZ",U(500));
mapBmCutZn05.setInt("nFlagX", 0);
mapBmCutZn05.setInt("nFlagY", 0);
mapBmCutZn05.setInt("nFlagZ", 0);

lstElements.setLength(0);
lstGenBeams.setLength(0);
lstPoints.setLength(0);
lstPropInt.setLength(0);
lstPropDouble.setLength(0);
lstPropString.setLength(0);

TslInst tslBmCutZn05;
tslBmCutZn05.dbCreate(sTslName,vUcsX,vUcsY,arShZn05,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCutZn05);
_Map.setEntity("tslBmCutZn05", tslBmCutZn05);

//sheet at back of element
Map mapBmCutZn06;
mapBmCutZn06.setPoint3d("ptOrigin",ptInsert);
mapBmCutZn06.setVector3d("vx",vx);
mapBmCutZn06.setVector3d("vy",vy);
mapBmCutZn06.setVector3d("vz",vz);
mapBmCutZn06.setDouble("dDX",dWSponning + 2 * dTSh);
mapBmCutZn06.setDouble("dDY",dHSponning + 2 * dTSh);
mapBmCutZn06.setDouble("dDZ",U(500));
mapBmCutZn06.setInt("nFlagX", 0);
mapBmCutZn06.setInt("nFlagY", 0);
mapBmCutZn06.setInt("nFlagZ", 0);

lstElements.setLength(0);
lstGenBeams.setLength(0);
lstPoints.setLength(0);
lstPropInt.setLength(0);
lstPropDouble.setLength(0);
lstPropString.setLength(0);

TslInst tslBmCutZn06;
tslBmCutZn06.dbCreate(sTslName,vUcsX,vUcsY,arShZn06,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCutZn06);
_Map.setEntity("tslBmCutZn06", tslBmCutZn06);

//sheet at top of element
Map mapBmCutZn01;
mapBmCutZn01.setPoint3d("ptOrigin",ptInsert);
mapBmCutZn01.setVector3d("vx",vx);
mapBmCutZn01.setVector3d("vy",vy);
mapBmCutZn01.setVector3d("vz",vz);
mapBmCutZn01.setDouble("dDX",dWSponning + 2 * (dTSh+dBmW));
mapBmCutZn01.setDouble("dDY",dHSponning + 2 * (dTSh+dBmW));
mapBmCutZn01.setDouble("dDZ",U(500));
mapBmCutZn01.setInt("nFlagX", 0);
mapBmCutZn01.setInt("nFlagY", 0);
mapBmCutZn01.setInt("nFlagZ", 0);

lstElements.setLength(0);
lstGenBeams.setLength(0);
lstPoints.setLength(0);
lstPropInt.setLength(0);
lstPropDouble.setLength(0);
lstPropString.setLength(0);

TslInst tslBmCutZn01;
tslBmCutZn01.dbCreate(sTslName,vUcsX,vUcsY,arShZn01,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCutZn01);
_Map.setEntity("tslBmCutZn01", tslBmCutZn01);

//Create sheeting
Point3d ptSponningL = (ptSponningTL + ptSponningBL)/2;
Point3d ptSponningR = (ptSponningTR + ptSponningBR)/2;
Point3d ptSponningB = (ptSponningBL + ptSponningBR)/2;
Point3d ptSponningT = (ptSponningTL + ptSponningTR)/2;

Point3d arPtShOrg[0];
Vector3d arVShX[0];
Vector3d arVShY[0];
Vector3d arVShZ[0];
double arDShL[0];
double arDShW[0];
double arDShH[0];
int arNFlagShX[0];
int arNFlagShY[0];
int arNFlagShZ[0];

//Left
arPtShOrg.append(ptSponningL);
arVShX.append(vy);							arVShY.append(vz);											arVShZ.append(vx);
arDShL.append(dHSponning + 2 * dTSh);		arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());	arDShH.append(dTSh);
arNFlagShX.append(0);						arNFlagShY.append(-1);										arNFlagShZ.append(-1);
//Right
arPtShOrg.append(ptSponningR);
arVShX.append(vy);							arVShY.append(vz);											arVShZ.append(vx);
arDShL.append(dHSponning + 2 * dTSh);		arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());	arDShH.append(dTSh);
arNFlagShX.append(0);						arNFlagShY.append(-1);										arNFlagShZ.append(1);

if( nDetail == 1 || nDetail == 2 ){
	//Top
	arPtShOrg.append(ptSponningT);
	arVShX.append(vx);						arVShY.append(vz);											arVShZ.append(vy);
	arDShL.append(dWSponning);				arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());	arDShH.append(dTSh);
	arNFlagShX.append(0);					arNFlagShY.append(-1);										arNFlagShZ.append(1);
	//Bottom
	arPtShOrg.append(ptSponningB);
	arVShX.append(vx);						arVShY.append(vz);											arVShZ.append(vy);
	arDShL.append(dWSponning);				arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());	arDShH.append(dTSh);
	arNFlagShX.append(0);					arNFlagShY.append(-1);										arNFlagShZ.append(-1);
}	
else if( nDetail == 3 ){

}

for( int i=0;i<arPtShOrg.length();i++ ){
	if( nDebugMode == 1 )reportNotice("\n"+"Create sheet: nr. "+i);
	
	Sheet sh;
	Point3d ptShOrg = arPtShOrg[i];
	Vector3d vShX = arVShX[i];
	Vector3d vShY = arVShY[i];
	Vector3d vShZ = arVShZ[i];
	double dShL = arDShL[i];
	double dShW = arDShW[i];
	double dShH = arDShH[i];
	int nFlagShX = arNFlagShX[i];
	int nFlagShY = arNFlagShY[i];
	int nFlagShZ = arNFlagShZ[i];
	sh.dbCreate( ptShOrg, vShX, vShY, vShZ, dShL, dShW, dShH, nFlagShX, nFlagShY, nFlagShZ );
	sh.setColor(5);
	
	Body bd = sh.realBody();
	int nNrOfIntersectingElements = 0;
	for( int j=0;j<arBdIntersect.length();j++ ){
		Body bdEl = arBdIntersect[j];
		Element el = arElIntersect[j];
		if( bd.hasIntersection(bdEl) ){
			if( nDebugMode == 1 )reportNotice("\nAssigned to element: "+el.code()+el.number());
			sh.assignToElementGroup(el, TRUE, -4, 'Z');
			break;
		}
	}
	
	//Add to map.
	_Map.setEntity("sh"+i,sh);
}

if( nDebugMode == 1 )reportNotice("\n"+scriptName()+"\n---------------------------------------------------------------------------------------\n");


















#End
#BeginThumbnail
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
717/CLLPV.CRUHZ]^J^9RU*4*BM)'_]D`
`


#End
