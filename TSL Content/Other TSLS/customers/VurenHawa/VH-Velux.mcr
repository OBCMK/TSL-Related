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
#KeyWords Dynamic opening; Roof elements;Satelites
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
* Revised: Anno Sportel 070205
* Change: Add VH details for Hor./vert. and 45°
*
* Revised: Anno Sportel 070306
* Change: Change defaults
*
* Revised: Anno Sportel 070309
* Change: Positie referentiehoogte aanpassen
*
* Revised: Anno Sportel 070309
* Change: 	Add Blocks under and above opening
*			Counter batten cut inside opening
*
* Revised: Anno Sportel 070309
* Change: 	Add Detail 'Vulsporen' Left & Right
*
* Revised: Anno Sportel 070312
* Change: 	Trimmers are now stretched to side rafters
*
*/

int nDebugMode = 0;//0;//1=Logging
if( nDebugMode == 1 )reportNotice("\n"+"\n---------------------------------------------------------------------------------------\n"+scriptName());

//Script uses mm.
Unit(1,"mm");
double dEps = U(0.01, "mm");
int arNNDXT[] = {4,5,6};
int arNNDXB[] = {4,5,6};
int arNNDXL[] = {4,5};
int arNNDXR[] = {4,5};
//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                       Properties
String arSYesNo[] = {T("Ja"),T("Nee")};
int arNYesNo[] = {_kYes, _kNo};

String sId = "WI";
String arSReferenceSide[] = {T("Buitenkant sporen"), T("Binnenkant sporen")};
int arBTrueFalse[] = {TRUE,FALSE};
PropString sReferencePointOutsideElement(0, arSReferenceSide, T("Positie referentiepunt"));
int bReferencePointOutsideElement = arBTrueFalse[arSReferenceSide.find(sReferencePointOutsideElement,0)];

PropDouble dMinimumHeight(0, U(3500), T("Minimale inbouw hoogte"));

String arSBasePositionOnTiles[] = {T("Baseren op panlat positie"),T("Vaste inbouwhoogte")};
PropString sBasePositionOnTiles(1, arSBasePositionOnTiles, T("Inbouwhoogte"));
int bBasePositionOnTiles = arBTrueFalse[arSBasePositionOnTiles.find(sBasePositionOnTiles,0)];
PropDouble dHeightAboveTile(1, U(100), T("Afstand tot eerste panlat onder opening"));

String arSTypeWidth[] = {"C", "F", "M", "P", "S", "U"};
double arDWSponning[] = {U(495), U(605), U(725), U(887), U(1085) ,U(1285)};
String arSTypeHeight[] = {"25", "01", "02", "04", "06", "08", "10", "12"};
double arDHSponning[] = {U(491), U(639), U(719), U(919), U(1119) ,U(1339), U(1541), U(1741)};

PropString sTypeWidth(2, arSTypeWidth, T("Type breedte"));
PropString sTypeHeight(3, arSTypeHeight, T("Type hoogte"));
double dWSponning = arDWSponning[ arSTypeWidth.find(sTypeWidth,0) ];
double dHSponning = arDHSponning[ arSTypeHeight.find(sTypeHeight,0) ];

String arSAllDetailTop[] = {T("Standaard HSB")};//NL
arSAllDetailTop.append(T("Geprofileerde pan"));//WA
arSAllDetailTop.append(T("Vlakke pan"));//WA
arSAllDetailTop.append(T("Horizontale/verticale aftimmering"));//WA
arSAllDetailTop.append(T("Haakse aftimmering"));//WI
arSAllDetailTop.append(T("Hor./vert. aftimmering"));//WI
arSAllDetailTop.append(T("Aftimmering onder 45°"));//WI
String arSDetailTop[0];// = {arSAllDetailTop[0]};
for( int i=0;i<arSAllDetailTop.length();i++ ){
	if( arNNDXT.find(i) != -1 ){
		arSDetailTop.append(arSAllDetailTop[i]);
	}
}

String arSAllDetailBottom[] = {T("Standaard HSB")};//NL
arSAllDetailBottom.append(T("Geprofileerde pan"));//WA
arSAllDetailBottom.append(T("Vlakke pan"));//WA
arSAllDetailBottom.append(T("Horizontale/verticale aftimmering"));//WA
arSAllDetailBottom.append(T("Haakse aftimmering"));//WI
arSAllDetailBottom.append(T("Hor./vert. aftimmering"));//WI
arSAllDetailBottom.append(T("Aftimmering onder 45°"));//WI
String arSDetailBottom[0];// = {arSAllDetailBottom[0]};
for( int i=0;i<arSAllDetailBottom.length();i++ ){
	if( arNNDXB.find(i) != -1 ){
		arSDetailBottom.append(arSAllDetailBottom[i]);
	}
}

String arSAllDetailLeft[] = {T("Standaard HSB")};//NL
arSAllDetailLeft.append(T("Geprofileerde pan"));//WA
arSAllDetailLeft.append(T("Vlakke pan"));//WA
arSAllDetailLeft.append(T("Horizontale/verticale aftimmering"));//WA
arSAllDetailLeft.append(T("Haakse aftimmering"));//WI
arSAllDetailLeft.append(T("Vulsporen"));//WI
String arSDetailLeft[0];// = {arSAllDetailLeft[0]};
for( int i=0;i<arSAllDetailLeft.length();i++ ){
	if( arNNDXL.find(i) != -1 ){
		arSDetailLeft.append(arSAllDetailLeft[i]);
	}
}

String arSAllDetailRight[] = {T("Standaard HSB")};//NL
arSAllDetailRight.append(T("Geprofileerde pan"));//WA
arSAllDetailRight.append(T("Vlakke pan"));//WA
arSAllDetailRight.append(T("Horizontale/verticale aftimmering"));//WA
arSAllDetailRight.append(T("Haakse aftimmering"));//WI
arSAllDetailRight.append(T("Vulsporen"));//WI
String arSDetailRight[0];// = {arSAllDetailRight[0]};
for( int i=0;i<arSAllDetailRight.length();i++ ){
	if( arNNDXR.find(i) != -1 ){
		arSDetailRight.append(arSAllDetailRight[i]);
	}
}

PropString sDetailTop(4, arSDetailTop, T("Detailering boven"), 0);
PropString sDetailBottom(5, arSDetailBottom, T("Detailering onder"), 0);
PropString sDetailLeft(6, arSDetailLeft, T("Detailering links"), 0);
PropString sDetailRight(7, arSDetailRight, T("Detailering rechts"), 0);
int nDetailTop = arSAllDetailTop.find(sDetailTop,0);
int nDetailBottom = arSAllDetailBottom.find(sDetailBottom,0);
int nDetailLeft = arSAllDetailLeft.find(sDetailLeft,0);
int nDetailRight = arSAllDetailRight.find(sDetailRight,0);

PropDouble dAboveZn0(2, U(1), T("Maat aftimmering boven sporen"));
PropDouble dBelowZn0(3, U(13), T("Maat aftimmering onder sporen"));
PropDouble dTSh(4, U(13), T("Dikte aftimmering"));

PropDouble dWTrimmerTop(5, U(28), T("Dikte raveling"));

PropDouble dWTrimmerHVTop(6, U(75), T("Breedte steunbalk boven opening"));
PropDouble dWTrimmerHVBottom(7, U(75), T("Breedte steunbalk onder opening"));

PropDouble dWShHV(8, U(75), T("Breedte aftimmering bij hor./ver./45° aftimmering"));

PropInt nNrOfExtraTrimmersTop(0, 0, T("Aantal ravelingen boven"));
PropInt nNrOfExtraTrimmersBottom(1, 0, T("Aantal ravelingen onder"));
PropInt nNrOfTrimmingRaftersLeft(2,0,T("Aantal raveel sporen links"));
PropInt nNrOfTrimmingRaftersRight(3,0,T("Aantal raveel sporen rechts"));

PropInt nNrOfExtraRaftersLeft(4,0,T("Aantal sporen links"));
PropInt nNrOfExtraRaftersRight(5,0,T("Aantal sporen rechts"));

PropString sCutEdgeRafters(8,arSYesNo,T("Randspoor doorsnijden"));
int nCutEdgeRafters = arNYesNo[arSYesNo.find(sCutEdgeRafters,0)];

PropString sDimStyleDim(9, _DimStyles, T("Maatvoeringsstijl maatvoering"));
PropString sDimStyleText(10, _DimStyles, T("Maatvoeringsstijl text"));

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
	
	//Select insertion point;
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

double dElBack = 0;
if( !bReferencePointOutsideElement ){
	for( int i=-5;i<1;i++ ){
		dElBack+=el0.zone(i).dH();
	}
}


Line lnZW(_Pt0, _ZW);
Point3d ptReference = lnZW.intersect(Plane(_PtW + _ZW * dMinimumHeight, _ZW),0);
Line lnY(ptReference, _ZW.crossProduct(vx));
//ptReference = lnY.intersect(Plane(el0.ptOrg() + vz * dAboveZn0, vz),0);

ptReference = lnY.intersect(Plane(el0.ptOrg() - vz * dElBack, vz),0);
ptReference += vz * dElBack;
ptReference -= vy * (.5 * dHSponning + dTSh + U(28));
ptReference.vis(1);

if( bBasePositionOnTiles ){
	double dHReference = .5*(dHSponning + 2*(dTSh+U(28))) + dHeightAboveTile;
	
//	if( nDetailBottom == 5 ){
//		double dAlpha = abs(atan(tan(_ZW.angleTo(vy,vx))));
//		dHReference += (el0.zone(0).dH() - dWShHV + dAboveZn0)/tan(dAlpha) - dTSh + dTSh/sin(dAlpha);
//	}
	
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
}
ptReference.vis(3);
_Pt0 = ptReference;

//Calculate insertion point based on reference point (insertion point is center of opening)
Point3d ptInsert = _Pt0;// - 0.5 * vy * (dHSponning + 2 * dTSh);

Point3d ptSponningTL = ptReference + vy * .5 * dHSponning - vx * .5 * dWSponning;
Point3d ptSponningBL = ptSponningTL - vy * dHSponning;
Point3d ptSponningBR = ptSponningBL + vx * dWSponning;
Point3d ptSponningTR = ptSponningBR + vy * dHSponning;
PLine plSponningEdge(ptSponningTL, ptSponningBL, ptSponningBR, ptSponningTR);
plSponningEdge.close();
plSponningEdge.vis(2);


Point3d ptReferenceTL = ptReference;
Point3d ptReferenceBL = ptReferenceTL;
Point3d ptReferenceBR = ptReferenceBL;
Point3d ptReferenceTR = ptReferenceBR;
if( sId == "WA" ){
	ptReferenceTL = ptReference - vx * (.5 * dWSponning + dTSh);
	ptReferenceBL = ptReferenceTL - vy * (dHSponning + 2 * dTSh);
	ptReferenceBR = ptReferenceBL + vx * (dWSponning + 2 * dTSh);
	ptReferenceTR = ptReferenceBR + vy * (dHSponning + 2 * dTSh);
}
else if( sId == "WI" ){
	ptReferenceTL = ptReference - vx * (.5 * dWSponning + dTSh + U(28)) + vy * (.5 * dHSponning + (dTSh + U(28)));
	ptReferenceBL = ptReferenceTL - vy * (dHSponning + 2 * (dTSh + U(28)));
	ptReferenceBR = ptReferenceBL + vx * (dWSponning + 2 * (dTSh + U(28)));
	ptReferenceTR = ptReferenceBR + vy * (dHSponning + 2 * (dTSh + U(28)));
}

Point3d ptTop = (ptReferenceTL + ptReferenceTR)/2;
Point3d ptLeft = (ptReferenceTL + ptReferenceBL)/2;
Point3d ptBottom = (ptReferenceBL + ptReferenceBR)/2;
Point3d ptRight = (ptReferenceBR + ptReferenceTR)/2;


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
while( _Map.hasEntity("tslShCut"+nIndex) ){
	Entity ent = _Map.getEntity("tslShCut"+nIndex);
	ent.dbErase();
	_Map.removeAt("tslShCut"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("tslShCut1"+nIndex) ){
	Entity ent = _Map.getEntity("tslShCut1"+nIndex);
	ent.dbErase();
	_Map.removeAt("tslShCut1"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("tslShCut2"+nIndex) ){
	Entity ent = _Map.getEntity("tslShCut2"+nIndex);
	ent.dbErase();
	_Map.removeAt("tslShCut2"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("bmTrimmingRafterLeft"+nIndex) ){
	Entity ent = _Map.getEntity("bmTrimmingRafterLeft"+nIndex);
	ent.dbErase();
	_Map.removeAt("bmTrimmingRafterLeft"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("bmTrimmingRafterRight"+nIndex) ){
	Entity ent = _Map.getEntity("bmTrimmingRafterRight"+nIndex);
	ent.dbErase();
	_Map.removeAt("bmTrimmingRafterRight"+nIndex, TRUE);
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
while( _Map.hasEntity("shTrimmingBattenRight"+nIndex) ){
	Entity ent = _Map.getEntity("shTrimmingBattenRight"+nIndex);
	ent.dbErase();
	_Map.removeAt("shTrimmingBattenRight"+nIndex, TRUE);
	nIndex++;
}

nIndex = 0;
while( _Map.hasEntity("shTrimmingBattenLeft"+nIndex) ){
	Entity ent = _Map.getEntity("shTrimmingBattenLeft"+nIndex);
	ent.dbErase();
	_Map.removeAt("shTrimmingBattenLeft"+nIndex, TRUE);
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

Beam arBmZSP[0];
Beam arBmEdge[0];
String arSHandleBmEdge[0];
Beam arBm[0];
Sheet arSh[0];
GenBeam arGBm[0];
for( int e=0;e<arElementInvolved.length();e++ ){
	Element elThis = arElementInvolved[e];
	
	Beam arBmThisEl[] = elThis.beam();
//	Beam arBmThisElVert[] = elThis.vecX().filterBeamsPerpendicularSort(arBmThisEl);
	for( int i=0;i<arBmThisEl.length();i++ ){
		Beam bm = arBmThisEl[i];
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		if( bm.beamCode() == "ZSP" ){
			if( (elThis.vecX().dotProduct(ptReferenceTL - bm.ptCen()) * elThis.vecX().dotProduct(ptReferenceTR - bm.ptCen())) < 0 ){
				arBmZSP.append(bm);
			}
		}
		
//		if( (elThis.vecY().dotProduct(ptInsert - ptMin) * elThis.vecY().dotProduct(ptInsert - ptMax)) < 0 ){
//			arBmEdge.append(bm);
//			arSHandleBmEdge.append(bm.handle());
//			break;
//		}
	}
	
//	for( int i=(arBmThisElVert.length()-1);i>-1;i-- ){
//		Beam bm = arBmThisEl[i];
//		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
//		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
//		if( bm.beamCode() == "ZSP" ){
//			if( (elThis.vecX().dotProduct(ptReferenceTL - bm.ptCen()) * elThis.vecX().dotProduct(ptReferenceTR - bm.ptCen())) < 0 ){
//				arBmZSP.append(bm);
//			}
//		}
	
//		if( (elThis.vecY().dotProduct(ptInsert - ptMin) * elThis.vecY().dotProduct(ptInsert - ptMax)) < 0 ){
//			arBmEdge.append(bm);
//			arSHandleBmEdge.append(bm.handle());
//			break;
//		}
//	}
	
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
String arSHsbId[0];
String arSBmToStretchBottomLeft[0];
String arSBmToStretchTopRight[0];

//Beamcuts
Map arMapBmCut[0];

double dWBattenTile = U(70);

Point3d ptBmOrg;

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                 Define a couple of arrays to be able to create the beams in a for loop.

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

//Beamcuts
Map arMapShCut[0];
Map arMapShCut1[0];
Map arMapShCut2[0];

Point3d ptShOrg;

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                                 DETAILS ON TOP                                                        ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
int nTopForRafters;
Point3d ptTopExtraTrimmer = ptTop;
Point3d ptSheetStopTop = Point3d();

if( nDetailTop == 0 ){
	
}
if( nDetailTop == 1 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	nTopForRafters = arPtBmOrg.length();
	
	ptBmOrg = ptTop + vy * dBmW;
	ptBmOrg.vis();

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
	arSHsbId.append("T1");
	arSBmToStretchBottomLeft.append(";0;0");
	arSBmToStretchTopRight.append(";0;0");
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
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arSHsbId.append("T2");
	arSBmToStretchBottomLeft.append("L1;0;-2");
	arSBmToStretchTopRight.append("R1;0;-2");
	arMapBmCut.append(mapTop2);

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

	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("T3");
	arSBmToStretchBottomLeft.append("L3;1;0");
	arSBmToStretchTopRight.append("R3;1;0");
	arMapBmCut.append(mapTop3);
	
	ptTopExtraTrimmer = ptTop + vy * 2 * dBmW;
}
if( nDetailTop == 4 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	ptBmOrg = ptTop - vz * dBmH;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(45));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("T1");
	arSBmToStretchBottomLeft.append("L1;0;-1");
	arSBmToStretchTopRight.append("R1;0;-1");
	arMapBmCut.append(Map());
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on top
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on top");
	
	ptShOrg = ptTop - vy * U(28) + vz * dAboveZn0;
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(-vy);
	arDShL.append(dWSponning);
	arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(1);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on top
	nTopForRafters = arPtBmOrg.length();
	
	ptBmOrg = ptTop - vz * dBmH + vy * dBmW;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("T2");
	if( nDetailLeft != 5 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 5 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptTopExtraTrimmer = ptBmOrg + vz * dBmH;
	
	
}
if( nDetailTop == 5 || nDetailTop == 6 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	Vector3d vzHV45 = _ZW;
	if( nDetailTop == 6 ){
		vzHV45 = vy.rotateBy(45, vx);
		if( _ZW.dotProduct(vzHV45) < 0 ){
			vzHV45 = vy.rotateBy(45, -vx);
		}
	}
	Vector3d vyHV45 = vzHV45.crossProduct(vx);
		
	
	Line ln(ptTop - vy * U(28), vz);
	Plane pn(ptTop - vy * (U(28)+dTSh) - vz * (dWShHV - dAboveZn0) + vzHV45 * dTSh,vzHV45);
	double dDistToFirstBm = vz.dotProduct(ptTop - ln.intersect(pn,0));
	ptBmOrg = ptTop - vy * U(28) - vz * (dDistToFirstBm - U(28));
	
	Map mapTop1;
	mapTop1.setPoint3d("ptOrigin", ptBmOrg - vz * U(28));
	mapTop1.setVector3d("vx",vx);
	mapTop1.setVector3d("vy",vyHV45);
	mapTop1.setVector3d("vz",vzHV45);
	mapTop1.setDouble("dDX",2*dWSponning);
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
	arDBmW.append(U(28));
	arDBmH.append(U(28) + U(28) * abs(tan(90 - vy.angleTo(vzHV45,vx))));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arSHsbId.append("T-HV-1");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapTop1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on top
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on top");
	
	ptShOrg = ptTop - vy * (U(28)+ dTSh) + vz * dAboveZn0;
	
	Point3d ptShCut1 = ptTop - vy * U(28) - vz * dDistToFirstBm;
	Vector3d vyShCut1(ptShCut1 - (ptShOrg - vz * dWShHV));
	vyShCut1.normalize();
	
	Map mapShTop1;
	mapShTop1.setPoint3d("ptOrigin", ptShCut1);
	mapShTop1.setVector3d("vx",vx);
	mapShTop1.setVector3d("vy",vyShCut1);
	mapShTop1.setVector3d("vz",vyShCut1.crossProduct(vx));
	mapShTop1.setDouble("dDX",2*dWSponning);
	mapShTop1.setDouble("dDY",U(500));
	mapShTop1.setDouble("dDZ",U(500));
	mapShTop1.setInt("nFlagX",0);
	mapShTop1.setInt("nFlagY",0);
	mapShTop1.setInt("nFlagZ",1);
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(vy);
	arDShL.append(dWSponning);
	arDShW.append(dWShHV);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(1);
	arMapShCut.append(mapShTop1);
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 2
	ln = Line(ptTop - vz * el0.zone(0).dH(), vy);
	ptBmOrg = ln.intersect(pn,0) + vy * U(28);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vz);
	arVBmZ.append(vy);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(28) + U(28) * abs(tan(vy.angleTo(vzHV45,vx))));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arSHsbId.append("T1");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapTop1);
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on top
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on top");
	
	ptShOrg = ptTop - vy * (U(28) + dTSh) - vz * (dWShHV - dAboveZn0);
	
	ln = Line(ptTop - vz * (el0.zone(0).dH()+el0.zone(-1).dH()), vy);

	Point3d ptShZn6 = ln.intersect(pn,0);
	double dWSh = vyHV45.dotProduct(ptShZn6 - ptShOrg);
	
	Map mapShTop2;
	mapShTop2.setPoint3d("ptOrigin", ptShZn6);
	mapShTop2.setVector3d("vx",vx);
	mapShTop2.setVector3d("vy",vy);
	mapShTop2.setVector3d("vz",vz);
	mapShTop2.setDouble("dDX",2*dWSponning);
	mapShTop2.setDouble("dDY",U(500));
	mapShTop2.setDouble("dDZ",U(500));
	mapShTop2.setInt("nFlagX",0);
	mapShTop2.setInt("nFlagY",0);
	mapShTop2.setInt("nFlagZ",-1);
	
	Map mapShTop3;
	mapShTop3.setPoint3d("ptOrigin", ptShCut1);
	mapShTop3.setVector3d("vx",vx);
	mapShTop3.setVector3d("vy",vyShCut1);
	mapShTop3.setVector3d("vz",vyShCut1.crossProduct(vx));
	mapShTop3.setDouble("dDX",2*dWSponning);
	mapShTop3.setDouble("dDY",U(500));
	mapShTop3.setDouble("dDZ",U(500));
	mapShTop3.setInt("nFlagX",0);
	mapShTop3.setInt("nFlagY",0);
	mapShTop3.setInt("nFlagZ",-1);
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vyHV45);
	arVShZ.append(vzHV45);
	arDShL.append(dWSponning);
	arDShW.append(dWSh);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(1);
	arNFlagShZ.append(1);
	arMapShCut.append(mapShTop2);
	arMapShCut1.append(mapShTop3);
	arMapShCut2.append(Map());

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 3
	nTopForRafters = arPtBmOrg.length();
	
	ptBmOrg += vz * el0.zone(0).dH();
	
	int nNrOfBlocks = (dWSponning - U(28))/U(250)+1;
	double dCenterSpacing = (dWSponning - U(28))/(nNrOfBlocks - 1);
	Point3d ptBlock = ptBmOrg - vx * .5 * (dWSponning - U(28));
	for( int i=0;i<nNrOfBlocks;i++ ){
		Point3d ptThisBlock = ptBlock + vx * i * dCenterSpacing;
		arPtBmOrg.append(ptThisBlock);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(28));
		arDBmH.append(dWTrimmerHVTop);
		arNFlagX.append(-1);
		arNFlagY.append(0);
		arNFlagZ.append(-1);
		arSHsbId.append("A-raamklos");
		arSBmToStretchBottomLeft.append("T-HV-1;0;0");
		arSBmToStretchTopRight.append("T-HV-3;0;0");
		arMapBmCut.append(Map());
	}
	
	ptTopExtraTrimmer = ptBmOrg;
	ptSheetStopTop = ptBmOrg;
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on top
	nTopForRafters = arPtBmOrg.length();
	
	ptBmOrg = ptBmOrg - vz * dBmH + vy * dBmW;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("T-HV-3");
	if( nDetailLeft != 5 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 5 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptTopExtraTrimmer = ptBmOrg + vz * dBmH;

}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Top extra trimmers

for( int i=0;i<nNrOfExtraTrimmersTop;i++ ){
	ptBmOrg = ptTopExtraTrimmer;
	
	if( arBmZSP.length() > 0 ){
		Point3d ptExtraTrimmer = ptBmOrg - vx * .25 * dWSponning;
		arPtBmOrg.append(ptExtraTrimmer);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dBmW);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETT");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append(";0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 5 ){
			arSBmToStretchTopRight.append(";0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
		
		ptExtraTrimmer = ptBmOrg + vx * .25 * dWSponning;
		arPtBmOrg.append(ptExtraTrimmer);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dBmW);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETT");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append(";0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 5 ){
			arSBmToStretchTopRight.append(";0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
	}
	else{
		ptBmOrg = ptTopExtraTrimmer;
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dBmW);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETT");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append("TRL;0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
	
		if( nDetailRight != 5 ){	
			arSBmToStretchTopRight.append("TRR;0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
	
		nTopForRafters++;
	}
	ptTopExtraTrimmer = ptBmOrg + vy * dBmW;
}

	
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                              DETAILS ON BOTTOM                                                        ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
int nBottomForRafters;
Point3d ptBottomExtraTrimmer = ptBottom;
Point3d ptSheetStopBottom = Point3d();

if( nDetailBottom == 0 ){
	
}
if( nDetailBottom == 1 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

	nBottomForRafters = arPtBmOrg.length();

	ptBmOrg = ptBottom - vy * dBmW;
	ptBmOrg.vis();
	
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
	arSHsbId.append("B1");
	arSBmToStretchBottomLeft.append(";0;0");
	arSBmToStretchTopRight.append(";0;0");
	arMapBmCut.append(Map());
	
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
	arDBmL.append(dDefaultLength);
	arDBmW.append(dBmW);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(-1);
	arSHsbId.append("B2");
	arSBmToStretchBottomLeft.append("L1;0;-2");
	arSBmToStretchTopRight.append("R1;0;-2");

	arMapBmCut.append(mapBottom2);
	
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
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(70));
	arDBmH.append(U(42));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("B3");
	arSBmToStretchBottomLeft.append("L3;1;0");
	arSBmToStretchTopRight.append("R3;1;0");
	arMapBmCut.append(mapBottom3);
	
	ptBottomExtraTrimmer = ptBottom - vy * 2 * dBmW;
}
if( nDetailBottom == 4 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");
	
	ptBmOrg = ptBottom - vz * dBmH;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(45));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("B1");
	arSBmToStretchBottomLeft.append("L1;0;-1");
	arSBmToStretchTopRight.append("R1;0;-1");
	arMapBmCut.append(Map());
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on bottom
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on bottom");
	
	ptShOrg = ptBottom + vy * U(28) + vz * dAboveZn0;
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(-vy);
	arDShL.append(dWSponning);
	arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                         Default trimmer on Bottom
	nBottomForRafters = arPtBmOrg.length();
	
	ptBmOrg = ptBottom - vz * dBmH - vy * dBmW;
	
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
	arSHsbId.append("B2");
	if( nDetailLeft != 5 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 5 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}

	arMapBmCut.append(Map());
	
	ptBottomExtraTrimmer = ptBmOrg + vz * dBmH;
}

if( nDetailBottom == 5 || nDetailBottom == 6 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");
	
	Vector3d vzHV45 = _ZW;
	if( nDetailBottom == 6 ){
		vzHV45 = vy.rotateBy(45, vx);
		if( _ZW.dotProduct(vzHV45) < 0 ){
			vzHV45 = vy.rotateBy(45, -vx);
		}
	}
	Vector3d vyHV45 = vzHV45.crossProduct(vx);
	
	
	Line ln(ptBottom + vy * U(28), vz);
	Plane pn(ptBottom + vy * (U(28)+dTSh) - vz * (dWShHV - dAboveZn0) - vyHV45 * dTSh,vzHV45.crossProduct(vx));
	double dDistToFirstBm = vz.dotProduct(ptBottom - ln.intersect(pn,0));
	ptBmOrg = ptBottom + vy * U(28) - vz * (dDistToFirstBm - U(28));
	
	Map mapBottom1;
	mapBottom1.setPoint3d("ptOrigin", ptBmOrg - vz * U(28));
	mapBottom1.setVector3d("vx",vx);
	mapBottom1.setVector3d("vy",vyHV45);
	mapBottom1.setVector3d("vz",vzHV45);
	mapBottom1.setDouble("dDX",2*dWSponning);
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
	arDBmW.append(U(28));
	arDBmH.append(U(28) + U(28) * abs(tan(vy.angleTo(vzHV45,vx))));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(-1);
	arSHsbId.append("B-HV-1");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapBottom1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on bottom
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on bottom");
	
	ptShOrg = ptBottom + vy * (U(28)+ dTSh) + vz * dAboveZn0;
	
	Point3d ptShCut1 = ptBottom + vy * U(28) - vz * dDistToFirstBm;
	Vector3d vyShCut1(ptShCut1 - (ptShOrg - vz * dWShHV));
	vyShCut1.normalize();
	
	Map mapShBottom1;
	mapShBottom1.setPoint3d("ptOrigin", ptShCut1);
	mapShBottom1.setVector3d("vx",vx);
	mapShBottom1.setVector3d("vy",vyShCut1);
	mapShBottom1.setVector3d("vz",vyShCut1.crossProduct(vx));
	mapShBottom1.setDouble("dDX",2*dWSponning);
	mapShBottom1.setDouble("dDY",U(500));
	mapShBottom1.setDouble("dDZ",U(500));
	mapShBottom1.setInt("nFlagX",0);
	mapShBottom1.setInt("nFlagY",0);
	mapShBottom1.setInt("nFlagZ",-1);
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(vy);
	arDShL.append(dWSponning);
	arDShW.append(dWShHV);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arMapShCut.append(mapShBottom1);
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 2
	ln = Line(ptBottom - vz * el0.zone(0).dH(), vy);
	ptBmOrg = ln.intersect(pn,0) - vy * U(28);
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vz);
	arVBmZ.append(vy);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(28) + U(28) * abs(tan(90 - vy.angleTo(vzHV45,vx))));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("B1");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapBottom1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on bottom
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on bottom");
	
	ptShOrg = ptBottom + vy * (U(28) + dTSh) - vz * (dWShHV - dAboveZn0);
	
	ln = Line(ptBottom - vz * (el0.zone(0).dH()+el0.zone(-1).dH()), vy);

	Point3d ptShZn6 = ln.intersect(pn,0);
	double dWSh = abs(vzHV45.dotProduct(ptShZn6 - ptShOrg));
	
	Map mapShBottom2;
	mapShBottom2.setPoint3d("ptOrigin", ptShZn6);
	mapShBottom2.setVector3d("vx",vx);
	mapShBottom2.setVector3d("vy",vy);
	mapShBottom2.setVector3d("vz",vz);
	mapShBottom2.setDouble("dDX",2*dWSponning);
	mapShBottom2.setDouble("dDY",U(500));
	mapShBottom2.setDouble("dDZ",U(500));
	mapShBottom2.setInt("nFlagX",0);
	mapShBottom2.setInt("nFlagY",0);
	mapShBottom2.setInt("nFlagZ",-1);
	
	Map mapShBottom3;
	mapShBottom3.setPoint3d("ptOrigin", ptShCut1);
	mapShBottom3.setVector3d("vx",vx);
	mapShBottom3.setVector3d("vy",vyShCut1);
	mapShBottom3.setVector3d("vz",vyShCut1.crossProduct(vx));
	mapShBottom3.setDouble("dDX",2*dWSponning);
	mapShBottom3.setDouble("dDY",U(500));
	mapShBottom3.setDouble("dDZ",U(500));
	mapShBottom3.setInt("nFlagX",0);
	mapShBottom3.setInt("nFlagY",0);
	mapShBottom3.setInt("nFlagZ",1);
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vzHV45);
	arVShZ.append(vyHV45);
	arDShL.append(dWSponning);
	arDShW.append(dWSh);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arMapShCut.append(mapShBottom2);
	arMapShCut1.append(mapShBottom3);
	arMapShCut2.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 3
	nBottomForRafters = arPtBmOrg.length();
	
	ptBmOrg += vz * el0.zone(0).dH();
	
	
	int nNrOfBlocks = (dWSponning - U(28))/U(250)+1;
	double dCenterSpacing = (dWSponning - U(28))/(nNrOfBlocks - 1);
	Point3d ptBlock = ptBmOrg - vx * .5 * (dWSponning - U(28));
	for( int i=0;i<nNrOfBlocks;i++ ){
		Point3d ptThisBlock = ptBlock + vx * i * dCenterSpacing;
		arPtBmOrg.append(ptThisBlock);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(28));
		arDBmH.append(dWTrimmerHVBottom);
		arNFlagX.append(1);
		arNFlagY.append(0);
		arNFlagZ.append(-1);
		arSHsbId.append("A-raamklos");
		arSBmToStretchBottomLeft.append("B-HV-3;0;0");
		arSBmToStretchTopRight.append("B-HV-1;0;0");
		arMapBmCut.append(Map());
	}
/*	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vz);
	arVBmZ.append(vy);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWTrimmerHVBottom);
	arDBmH.append(abs(vy.dotProduct(ptBmOrg - ptBottom)));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("B-HV-2");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(Map());
*/	
	ptBottomExtraTrimmer = ptBmOrg;
	ptSheetStopBottom = ptBmOrg;
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on bottom
	nBottomForRafters = arPtBmOrg.length();
	
	ptBmOrg = ptBmOrg - vz * dBmH - vy * dBmW;
	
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
	arSHsbId.append("B-HV-3");
	if( nDetailLeft != 5 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 5 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptBottomExtraTrimmer = ptBmOrg + vz * dBmH;
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Bottom extra trimmers
for( int i=0;i<nNrOfExtraTrimmersBottom;i++ ){	
	ptBmOrg = ptBottomExtraTrimmer;

	if( arBmZSP.length() > 0 ){
		Point3d ptExtraTrimmer = ptBmOrg - vx * .25 * dWSponning;
		arPtBmOrg.append(ptExtraTrimmer);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dBmW);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(-1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETB");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append(";0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 5 ){
			arSBmToStretchTopRight.append(";0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
		
		ptExtraTrimmer = ptBmOrg + vx * .25 * dWSponning;
		arPtBmOrg.append(ptExtraTrimmer);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dBmW);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(-1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETB");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append(";0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 5 ){
			arSBmToStretchTopRight.append(";0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
	}
	else{
		Point3d ptExtraTrimmer = ptBmOrg;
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
		arSHsbId.append("ETB");
		if( nDetailLeft != 5 ){
			arSBmToStretchBottomLeft.append("TRL;0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 5 ){
			arSBmToStretchTopRight.append("TRR;0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
		
		nBottomForRafters++;
	}	
	ptBottomExtraTrimmer = ptBmOrg - vy * dBmW;
}
	

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                                 DETAILS ON LEFT                                                                                  ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///

Point3d ptLeftTrimmingRafter = ptLeft;

if( nDetailLeft == 0 ){
	
}
if( nDetailLeft == 1 ){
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
	arSHsbId.append("L1");
	arSBmToStretchBottomLeft.append("B1;0;0");
	arSBmToStretchTopRight.append("T1;0;0");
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
	arSHsbId.append("L2");
	arSBmToStretchBottomLeft.append("B1;0;0");
	arSBmToStretchTopRight.append("T1;0;0");
	arMapBmCut.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Left 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

	ptBmOrg = ptLeft - vx * dBmW;
	ptBmOrg.vis();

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
	arSHsbId.append("L3");
	arSBmToStretchBottomLeft.append("B3;0;0");
	arSBmToStretchTopRight.append("T3;0;0");
	arMapBmCut.append(mapLeft3);
	
	ptLeftTrimmingRafter = ptLeft - vx * 2 * dBmW;
}
if( nDetailLeft == 4 || nDetailLeft == 5){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Left 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");
	
	ptBmOrg = ptLeft - vz * dBmH;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(45));
	arNFlagX.append(0);
	arNFlagY.append(-1);
	arNFlagZ.append(1);
	arSHsbId.append("L1");
	arSBmToStretchBottomLeft.append("B1;1;-1");
	arSBmToStretchTopRight.append("T1;1;-1");
	arMapBmCut.append(Map());
	
	ptLeftTrimmingRafter = ptLeft;
	
	if( nDetailLeft == 5 ){
		//----------------------------------------------------------------------------------------------------------------------------------------------------
		//                                                                                     Left 1
		if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");
		
		ptBmOrg = ptLeft - vz * dBmH - vx * U(28);
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(28));
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(-1);
		arNFlagZ.append(1);
		arSHsbId.append("L2");
		arSBmToStretchBottomLeft.append("B1;1;-1");
		arSBmToStretchTopRight.append("T1;1;-1");
		arMapBmCut.append(Map());
		
		ptLeftTrimmingRafter = ptLeft;
	}
			
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on left side
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on left side");
	
	double dOriginalLSh = dHSponning + 2 * dTSh;
	double dLSh = dOriginalLSh;
	ptShOrg = ptLeft + vx * U(28)+ vy * .5 * dLSh + vz * dAboveZn0;
	if( ptSheetStopTop.length() > dEps ){
		dLSh = .5 * dOriginalLSh + abs(vy.dotProduct(ptSheetStopTop - ptLeft));
		ptShOrg += vy * vy.dotProduct(ptSheetStopTop - ptShOrg);
	}
	if( ptSheetStopBottom.length() > dEps ){
		dLSh += -.5 * dOriginalLSh + abs(vy.dotProduct(ptSheetStopBottom - ptLeft));
	}
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vy);
	arVShY.append(vz);
	arVShZ.append(-vx);

	arDShL.append(dLSh);
	arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());
	arDShH.append(dTSh);
	arNFlagShX.append(-1);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());
}

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                                 DETAILS ON RIGHT                                                                               ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///

Point3d ptRightTrimmingRafter = ptRight;

if( nDetailRight == 0 ){
	
}
if( nDetailRight == 1 ){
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
	arSHsbId.append("R1");
	arSBmToStretchBottomLeft.append("B1;0;0");
	arSBmToStretchTopRight.append("T1;0;0");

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
	arSHsbId.append("R2");
	arSBmToStretchBottomLeft.append("B1;0;0");
	arSBmToStretchTopRight.append("T1;0;0");
	arMapBmCut.append(Map());
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Right 3
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

	ptBmOrg = ptRight + vx * dBmW;
	ptBmOrg.vis();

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
	arSHsbId.append("R3");
	arSBmToStretchBottomLeft.append("B3;0;0");
	arSBmToStretchTopRight.append("T3;0;0");
	arMapBmCut.append(mapRight3);
	
	ptRightTrimmingRafter = ptRight + vx * 2 * dBmW;
}
if( nDetailRight == 4 || nDetailRight == 5){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                     Right 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");
	
	ptBmOrg = ptRight - vz * dBmH;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vy);
	arVBmY.append(-vx);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(U(28));
	arDBmH.append(U(45));
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("R1");
	arSBmToStretchBottomLeft.append("B1;1;-1");
	arSBmToStretchTopRight.append("T1;1;-1");
	arMapBmCut.append(Map());
	
	ptRightTrimmingRafter = ptRight;

	if( nDetailRight == 5 ){	
		//----------------------------------------------------------------------------------------------------------------------------------------------------
		//                                                                                     Right 1
		if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");
		
		ptBmOrg = ptRight - vz * dBmH + vx * U(28);
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(28));
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(1);
		arSHsbId.append("R1");
		arSBmToStretchBottomLeft.append("B1;1;-1");
		arSBmToStretchTopRight.append("T1;1;-1");
		arMapBmCut.append(Map());
		
		ptRightTrimmingRafter = ptRight;
	}
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on right side
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on right side");
		
	double dOriginalLSh = dHSponning + 2 * dTSh;
	double dLSh = dOriginalLSh;
	ptShOrg = ptRight - vx * U(28)+ vy * .5 * dLSh + vz * dAboveZn0;
	if( ptSheetStopTop.length() > dEps ){
		dLSh = .5*dOriginalLSh + abs(vy.dotProduct(ptSheetStopTop - ptRight));
		ptShOrg += vy * vy.dotProduct(ptSheetStopTop - ptShOrg);
	}
	if( ptSheetStopBottom.length() > dEps ){
		dLSh += -.5 * dOriginalLSh + abs(vy.dotProduct(ptSheetStopBottom - ptRight));
	}
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vy);
	arVShY.append(vz);
	arVShZ.append(-vx);
	arDShL.append(dLSh);
	arDShW.append(dAboveZn0 + dBelowZn0 + el0.zone(0).dH());
	arDShH.append(dTSh);
	arNFlagShX.append(-1);
	arNFlagShY.append(-1);
	arNFlagShZ.append(1);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                               Create beams
Beam arBmNew[0];
String arSHsbIdBottomLeft[0];
String arSHsbIdTopRight[0];
int arNStretchModeBottomLeft[0];
int arNStretchModeTopRight[0];
double arDGapBottomLeft[0];
double arDGapTopRight[0];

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
	bm.dbCreate( ptBmOrg, vBmX, vBmY, vBmZ, dBmL, dBmW, dBmH, nFlagX, nFlagY, nFlagZ );
	bm.setHsbId(arSHsbId[i]);
	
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
		
	//Add beam cuts
	if( mapBmCut.length() > 0 ){
		TslInst tslBmCut;
		Beam arSingleBm[] = {bm};
		tslBmCut.dbCreate(sTslName,vUcsX,vUcsY,arSingleBm,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCut);
		_Map.setEntity("tslBmCut"+i, tslBmCut);

	}

	arBmNew.append(bm);
	arBm.append(bm);
	arSHsbIdBottomLeft.append(arSBmToStretchBottomLeft[i].token(0));
	arSHsbIdTopRight.append(arSBmToStretchTopRight[i].token(0));
	arNStretchModeBottomLeft.append(arSBmToStretchBottomLeft[i].token(1).atoi());
	arNStretchModeTopRight.append(arSBmToStretchTopRight[i].token(1).atoi());
	arDGapBottomLeft.append(arSBmToStretchBottomLeft[i].token(2).atof());
	arDGapTopRight.append(arSBmToStretchTopRight[i].token(2).atof());
	
	//Apply color
	bm.setColor(2);
}

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                     Create trimming rafters
int arNTypeRafters[] = {_kDakCenterJoist, _kDakLeftEdge, _kDakRightEdge};
Line lnBmRafter(ptInsert, vx);
int bRafterLeftSet = FALSE;
int bRafterRightSet = FALSE;
double dRafterLeft;
double dRafterRight;
Beam bmRafterLeft = Beam();
Beam bmRafterRight = Beam();

Sheet shBattenLeft = Sheet();
Sheet shBattenRight = Sheet();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNTypeRafters.find(bm.type()) == -1 )continue;
	
	Vector3d vNormalPlane(bm.vecD(vx));
	Plane pnBm(bm.ptCen(), vNormalPlane);
	Point3d ptIntersect = lnBmRafter.intersect(pnBm, 0);

	double dDist = vx.dotProduct(ptIntersect - ptBmOrg);
	if( dDist<0 ){
		if( !bRafterLeftSet ){
			dRafterLeft = dDist;
			bmRafterLeft = bm;
			bRafterLeftSet = TRUE;
		}
		else{
			if( (dDist-dRafterLeft) > dEps ){
				dRafterLeft = dDist;
				bmRafterLeft = bm;
			}
		}
	}
	else{
		if( !bRafterRightSet ){
			dRafterRight = dDist;
			bmRafterRight = bm;
			bRafterRightSet = TRUE;
		}
		else{
			if( (dRafterRight-dDist) > dEps ){
				dRafterRight = dDist;
				bmRafterRight = bm;
			}
		}
	}

}

for( int i=0;i<arShZn04.length();i++ ){
	Sheet sh = arShZn04[i];
	
	if( abs(vx.dotProduct(sh.ptCen() - bmRafterRight.ptCen())) < U(5) ){
		shBattenRight = sh;
	}
	
	if( abs(vx.dotProduct(sh.ptCen() - bmRafterLeft.ptCen())) < U(5) ){
		shBattenLeft = sh;
	}
}
//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Left trimming rafters

for( int i=0;i<nNrOfTrimmingRaftersLeft;i++ ){
	Point3d ptTrimmingRafter = ptLeftTrimmingRafter - vx * .5 * bmRafterLeft.dD(vx);
	Beam bmTrimmingRafter = bmRafterLeft.dbCopy();
	bmTrimmingRafter.transformBy(vx * vx.dotProduct(ptTrimmingRafter - bmRafterLeft.ptCen()));
	bmTrimmingRafter.setColor(2);
	bmTrimmingRafter.setHsbId("TRL");
	
	if( i==-1 ){
		Sheet shTrimmingBatten = shBattenLeft.dbCopy();
		shTrimmingBatten.transformBy(vx * vx.dotProduct(ptTrimmingRafter - shBattenLeft.ptCen()));
		_Map.setEntity("shTrimmingBattenLeft"+(i+1), shTrimmingBatten);
	}
	
	_Map.setEntity("bmTrimmingRafterLeft"+(i+1), bmTrimmingRafter);
	arBm.append(bmTrimmingRafter);
	
	ptLeftTrimmingRafter = ptTrimmingRafter - vx * .5 * bmRafterLeft.dD(vx);
}
//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Right trimming rafters
for( int i=0;i<nNrOfTrimmingRaftersRight;i++ ){
	Point3d ptTrimmingRafter = ptRightTrimmingRafter + vx * .5 * bmRafterRight.dD(vx);
	Beam bmTrimmingRafter = bmRafterRight.dbCopy();
	bmTrimmingRafter.transformBy(vx * vx.dotProduct(ptTrimmingRafter - bmRafterRight.ptCen()));
	bmTrimmingRafter.setColor(2);
	bmTrimmingRafter.setHsbId("TRR");
	
	if( i==-1 ){
		Sheet shTrimmingBatten = shBattenRight.dbCopy();
		shTrimmingBatten.transformBy(vx * vx.dotProduct(ptTrimmingRafter - shBattenRight.ptCen()));
		_Map.setEntity("shTrimmingBattenRight"+(i+1), shTrimmingBatten);
	}
		
	_Map.setEntity("bmTrimmingRafterRight"+(i+1), bmTrimmingRafter);
	arBm.append(bmTrimmingRafter);
	
	ptRightTrimmingRafter = ptTrimmingRafter + vx * .5 * bmRafterRight.dD(vx);
}

//Used to split beams and to stretch beams
int arNBmTypeDefaultRoofTimbers[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge,
	_kDakBackEdge,
	_kDakFrontEdge
};

Beam arBmToSplit[0];
//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                     Extra rafters left and right
Line lnBm(ptInsert, vx);
int bLeftSet = FALSE;
int bRightSet = FALSE;
double dLeft;
double dRight;
Beam bmLeft = Beam();
Beam bmRight = Beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.vecX().isParallelTo(vx) )continue;
	if( arBmNew.find(bm) != -1 )continue;
	if( arBmToSplit.find(bm) != -1 )continue;
	if( vz.dotProduct(el0.ptOrg() - bm.ptCen()) > dBmH )continue;//Outside zone 0	
	Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
	Vector3d vNormalPlane(bm.vecD(vx));
	Plane pnBm(bm.ptCen(), vNormalPlane);
	Point3d ptIntersect = lnBm.intersect(pnBm, 0);
	if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
	if( (vx.dotProduct(ptLeft - ptIntersect) * vx.dotProduct(ptRight - ptIntersect)) < 0 ){
		if( !nCutEdgeRafters ){
			if( arSHandleBmEdge.find(bm.handle()) != -1 ){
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
	//Point3d ptOpLeft = ptReferenceTL - vx * (dTSh + 2 * dBmW);
	
	double dSpaceAvailable = vx.dotProduct(ptLeftTrimmingRafter - ptBmLeft);
		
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
//	Point3d ptOpRight = ptReferenceTR + vx * (dTSh + 2 * dBmW);
		
	double dSpaceAvailable = vx.dotProduct(ptBmRight - ptRightTrimmingRafter);
		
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

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                     Split and stretch beams

for( int i=0;i<arBmNew.length();i++ ){
	Beam bmNew = arBmNew[i];
	String sBmCodeBottomLeft = arSHsbIdBottomLeft[i];
	String sBmCodeTopRight = arSHsbIdTopRight[i];
	int nStretchModeBottomLeft = arNStretchModeBottomLeft[i];
	int nStretchModeTopRight = arNStretchModeTopRight[i];
	double dGapBottomLeft = arDGapBottomLeft[i];
	double dGapTopRight = arDGapTopRight[i];
	
	String sHsbIdNewBm = bmNew.hsbId();
	
	Point3d ptBottomLeft;
	Point3d ptTopRight;
	Vector3d vBottomLeft;
	Vector3d vTopRight;
	Beam bmBottomLeft;
	Beam bmTopRight;
	double dBottomLeft;
	double dTopRight;
	
	Vector3d vxBmNew = bmNew.vecX();
	if( (vx + vy).dotProduct(vxBmNew) < 0 ){
		vxBmNew = -vxBmNew;
	}
	Line lnBmNew(bmNew.ptCen(), vxBmNew);
	
	Beam arBmToStretchExtraTrimmerTo[0];
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( arBmToSplit.find(bm) != -1 )continue;
		Vector3d vyBm = vz.crossProduct(bm.vecX());
		if( (vx+vy).dotProduct(vyBm) < 0 ){
			vyBm = -vyBm;
		}
				
		if( bm.vecX().isParallelTo(bmNew.vecX()) )continue;
		if( bm.bIsDummy() )continue;
		String sHsbId = bm.hsbId();
		
		double dOffsetStretchBottomLeft = dGapBottomLeft;
		if( nStretchModeBottomLeft == 0 ){
			dOffsetStretchBottomLeft = -.5 * bm.dD(vyBm) + dGapBottomLeft;
		}
		else if( nStretchModeBottomLeft == 1 ){
			dOffsetStretchBottomLeft = .5 * bm.dD(vyBm) + dGapBottomLeft;
		}
		else{		}
		
		Point3d ptIntersect = lnBmNew.intersect(Plane(bm.ptCen(), vyBm),0);
		Point3d ptToStretchToBottomLeft = lnBmNew.intersect(Plane(bm.ptCen(), -vyBm), dOffsetStretchBottomLeft);
		ptToStretchToBottomLeft.vis(1);
		
		double dOffsetStretchTopRight = dGapTopRight;
		if( nStretchModeTopRight == 0 ){
			dOffsetStretchTopRight = -.5 * bm.dD(vyBm) + dGapTopRight;
		}
		else if( nStretchModeTopRight == 1 ){
			dOffsetStretchTopRight = .5 * bm.dD(vyBm) + dGapTopRight;
		}
		else{
		}

		Point3d ptToStretchToTopRight = lnBmNew.intersect(Plane(bm.ptCen(), vyBm), dOffsetStretchTopRight);
		ptToStretchToTopRight.vis(3);
		
		if( sHsbId == "4101" && bm.vecX().isPerpendicularTo(vx) ){
			
			if( (vx.dotProduct(ptLeftTrimmingRafter - (ptIntersect + vx * .5 * bm.dD(vx))))*(vx.dotProduct(ptRightTrimmingRafter  - (ptIntersect - vx * .5 * bm.dD(vx)))) < 0 ){
				arBmToSplit.append(bm);
				
				if(bm.beamCode() == "ZSP"){
					arBmToStretchExtraTrimmerTo.append(bm);
					continue;
				}
			}
		}
		if( sHsbId == sBmCodeBottomLeft || (sBmCodeBottomLeft == "" && arNBmTypeDefaultRoofTimbers.find(bm.type()) != -1) ){
			double dDist = vxBmNew.dotProduct( ptToStretchToBottomLeft - bmNew.ptCen() );
			if( dDist <= 0 ){
				if( !bmBottomLeft.bIsValid() ){
					ptBottomLeft = ptToStretchToBottomLeft;
					vBottomLeft = -vyBm;
					bmBottomLeft = bm;
					dBottomLeft = dDist;
				}
				else{
					if( (dDist - dBottomLeft) > dEps ){
						ptBottomLeft = ptToStretchToBottomLeft;
						vBottomLeft = -vyBm;
						bmBottomLeft = bm;
						dBottomLeft = dDist;
					}
				}
			}
		}
		if( sHsbId == sBmCodeTopRight  || (sBmCodeTopRight == "" && arNBmTypeDefaultRoofTimbers.find(bm.type()) != -1)){
			double dDist = vxBmNew.dotProduct( ptToStretchToTopRight - bmNew.ptCen() );
			if( dDist >= 0 ){
				if( !bmTopRight.bIsValid() ){
					ptTopRight = ptToStretchToTopRight;
					vTopRight = vyBm;
					bmTopRight = bm;
					dTopRight = dDist;
				}
				else{
					if( (dTopRight - dDist) > dEps ){
						ptTopRight = ptToStretchToTopRight;
						vTopRight = vyBm;
						bmTopRight = bm;
						dTopRight = dDist;
					}
				}
			}
		}
		else{
		} 
	}
	if( sHsbIdNewBm == "ETB" || sHsbIdNewBm == "ETT" ){
		arBmZSP = vx.filterBeamsPerpendicularSort(arBmZSP);
		for( int j=0;j<arBmZSP.length();j++ ){
			Beam bmZSP = arBmZSP[j];
			if( vx.dotProduct(bmZSP.ptCen() - bmNew.ptCen()) > 0 ){
				bmTopRight = arBmZSP[0];
				break;
			}
			else{
				bmBottomLeft = arBmZSP[arBmZSP.length() - 1];
				break;
			}			
		}
	}
		
	
	if( bmBottomLeft.bIsValid() ){
		if( arNBmTypeDefaultRoofTimbers.find(bmBottomLeft.type()) != -1 ){
			bmNew.stretchDynamicTo(bmBottomLeft);
		}
		else{
			Cut cutBottomLeft(ptBottomLeft, vBottomLeft);
			bmNew.addToolStatic(cutBottomLeft, _kStretchOnInsert);
		}
	}
	
	if( bmTopRight.bIsValid() ){
		if( arNBmTypeDefaultRoofTimbers.find(bmTopRight.type()) != -1 ){
			bmNew.stretchDynamicTo(bmTopRight);
		}
		else{
			Cut cutTopRight(ptTopRight, vTopRight);
			bmNew.addToolStatic(cutTopRight, _kStretchOnInsert);
		}
	}
}

//Split beams if they are in the way
int nNrOfBeamsSplitted = 0;
for( int i=0;i<arBmToSplit.length();i++ ){
	if( nDebugMode == 1 )reportNotice("\n"+"Split beams: nr. "+i);
	Beam bm = arBmToSplit[i];
	
	Beam bmRest = bm.dbSplit(ptInsert,ptInsert);
	if( nDebugMode == 1 )reportNotice("\n"+"Split beams: Splitted");
	_Map.setEntity("bmRest"+nNrOfBeamsSplitted, bmRest);
	if( nDebugMode == 1 )reportNotice("\n"+"Split beams: bmRest to _Map");
	_Map.setEntity("bmOriginal"+nNrOfBeamsSplitted, bm);
	if( nDebugMode == 1 )reportNotice("\n"+"Split beams: bmOriginal to _Map");
			
	if( vy.dotProduct(bm.ptCen() - bmRest.ptCen()) > 0 ){
		if( nDebugMode == 1 )reportNotice("\n"+"Split beams: stretch beams (if)");
		bm.stretchDynamicTo(arBmNew[nTopForRafters]);
		bmRest.stretchDynamicTo(arBmNew[nBottomForRafters]);
	}
	else{
		if( nDebugMode == 1 )reportNotice("\n"+"Split beams: stretch beams (else)");
		bm.stretchDynamicTo(arBmNew[nBottomForRafters]);
		bmRest.stretchDynamicTo(arBmNew[nTopForRafters]);
	}
	nNrOfBeamsSplitted++;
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
	Map mapShCut = arMapShCut[i];
	Map mapShCut1 = arMapShCut1[i];
	Map mapShCut2 = arMapShCut2[i];

	sh.dbCreate( ptShOrg, vShX, vShY, vShZ, dShL, dShW, dShH, nFlagShX, nFlagShY, nFlagShZ );
	sh.setColor(86);
	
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
	
	//Add beam cuts
	if( mapShCut.length() > 0 ){
		TslInst tslBmCut;
		Sheet arSingleSh[] = {sh};
		tslBmCut.dbCreate(sTslName,vUcsX,vUcsY,arSingleSh,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapShCut);
		_Map.setEntity("tslShCut"+i, tslBmCut);
	}
	if( mapShCut1.length() > 0 ){
		TslInst tslBmCut;
		Sheet arSingleSh[] = {sh};
		tslBmCut.dbCreate(sTslName,vUcsX,vUcsY,arSingleSh,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapShCut1);
		_Map.setEntity("tslShCut1"+i, tslBmCut);
	}

	if( mapShCut2.length() > 0 ){
		TslInst tslBmCut;
		Sheet arSingleSh[] = {sh};
		tslBmCut.dbCreate(sTslName,vUcsX,vUcsY,arSingleSh,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapShCut2);
		_Map.setEntity("tslShCut2"+i, tslBmCut);
	}
}

//----------------------------------------------------------------------------------------------------------------------------------
//                                                Cut sheeting
//----------------------------------------------------------------------------------------------------------------------------------

//Counter batten
double dTileTop;
int nTopSet = FALSE;
double dTileBottom;
int nBottomSet = FALSE;
Point3d ptRefTop = ptInsert + vy * .5 * (dHSponning + 2 * (dTSh+U(28)));
Point3d ptRefBottom = ptInsert - vy * .5 * (dHSponning + 2 * (dTSh+U(28)));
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


Point3d ptMidTiles = ptInsert + vy;// * (dTileTop - dTileBottom)/2;
Map mapBmCutZn04;
mapBmCutZn04.setPoint3d("ptOrigin",ptMidTiles);
mapBmCutZn04.setVector3d("vx",vx);
mapBmCutZn04.setVector3d("vy",vy);
mapBmCutZn04.setVector3d("vz",vz);
mapBmCutZn04.setDouble("dDX",dWSponning + 2 * dTSh);
mapBmCutZn04.setDouble("dDY",dHSponning + 2 * (dTSh+U(28)));// + dTileTop+dTileBottom);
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
mapBmCutZn05.setDouble("dDX",dWSponning + 2 * (dTSh + U(28)));
mapBmCutZn05.setDouble("dDY",dHSponning + 2 * (dTSh + U(28)));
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
double dOriginalLBmC = dHSponning + 2 * dTSh;
double dLBmC = dOriginalLBmC;
Point3d ptBmCutZn06 = ptTop - vy * U(28);
if( ptSheetStopTop.length() > dEps ){
	dLBmC = .5*dOriginalLBmC + abs(vy.dotProduct(ptSheetStopTop - ptRight));
	ptBmCutZn06 += vy * vy.dotProduct(ptSheetStopTop - ptBmCutZn06);
}
if( ptSheetStopBottom.length() > dEps ){
	dLBmC += -.5 * dOriginalLBmC + abs(vy.dotProduct(ptSheetStopBottom - ptRight));
}
Map mapBmCutZn06;
mapBmCutZn06.setPoint3d("ptOrigin",ptBmCutZn06);
mapBmCutZn06.setVector3d("vx",vx);
mapBmCutZn06.setVector3d("vy",vy);
mapBmCutZn06.setVector3d("vz",vz);
mapBmCutZn06.setDouble("dDX",dWSponning + 2 * dTSh);
mapBmCutZn06.setDouble("dDY",dLBmC);
mapBmCutZn06.setDouble("dDZ",U(500));
mapBmCutZn06.setInt("nFlagX", 0);
mapBmCutZn06.setInt("nFlagY", -1);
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
mapBmCutZn01.setDouble("dDX",dWSponning + 2 * (dTSh+U(28)));
mapBmCutZn01.setDouble("dDY",dHSponning + 2 * (dTSh+U(28)));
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

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
"_]D!
`



#End
