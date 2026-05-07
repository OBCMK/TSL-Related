#Version 8
#BeginDescription
	-------------------------------------------------------------------------
		Versie 1.36: 11.09.2009
		        anno.sportel@itwindustry.nl
	-------------------------------------------------------------------------






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 36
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
* Revised: Anno Sportel 060303 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060601 (v1.1)
* Change: Change dynamic behaviour of tsl.
*
* Revised: Anno Sportel 060602 (v1.2)
* Change: Solve error on assigning beams to element.
*
* Revised: Anno Sportel 060622 (v1.3)
* Change: add special context menu action to trigger the regeneration of the constuction
*
* Revised: Anno Sportel 060706 (v1.4)
* Change: Correct error on calculation of points for beamcut on couterbatten.
*
* Revised: Anno Sportel 060707 (v1.5)
* Change: Add all beamcuts as separte tsl's
*
* Revised: Anno Sportel 060712 (v1.6)
* Change: Add recalc trigger to delete the opening
*              Calculate beams during insert
*
* Revised: Anno Sportel 060718 (v1.7)
* Change: Add sheeting
*
* Revised: Anno Sportel 060719 (v1.8)
* Change: Add different details
*
* Revised: Anno Sportel 060720 (v1.9)
* Change: Add details for vertical and horizontal details
*
* Revised: Anno Sportel 060809 (v1.10)
* Change: Referencepoint is now at back of inside sheeting
* Revised: Anno Sportel 060922 (v1.11)
* Change: Place reference point on the inside of the element
*               Distance sheeting under and above beams as a property
*               Option to extra rafters left and right
*               Thickness trimmer on top as a property
*               Thickness sheeting as a property
*               Add gap at inner trimmer for foly
*               Zn4 and 5 are split instead of beamcut
*               Zn5 hold back 5 mm from edge of opening
* Revised: Anno Sportel 070205 (v1.12)
* Change: Add VH details for Hor./vert. and 45°
* Revised: Anno Sportel 070306 (v1.13)
* Change: Change defaults
* Revised: Anno Sportel 070309 (v1.14)
* Change: Positie referentiehoogte aanpassen
* Revised: Anno Sportel 070309 (v1.15)
* Change: 	Add Blocks under and above opening
*			Counter batten cut inside opening
* Revised: Anno Sportel 070309 (v1.16)
* Change: 	Add Detail 'Vulsporen' Left & Right
* Revised: Anno Sportel 070312 (v1.17)
* Change: 	Trimmers are now stretched to side rafters
* Revised: Anno Sportel 070515 (v1.18)
* Change: 	Changes according to document Tsl VH-Velux d.d. 20.03.2007
* Revised: Anno Sportel 070529 (v1.19)
* Change: 	Correct position reference point (above/below rafters)
*			Apply width of trimmers to all trimmers
*			Only valid values to number of trimmers (0 is not possible)
*			Add BeamCodes to generated beams.
* Revised: Anno Sportel 070613 (v1.20)
* Change:	Assign looseProvide to floorgroup
*			Length of tiles
*			Milling on tiles when flat tiles are applied is changed
* Date: 070614 (v1.21)
* Change:	Add Fakro sizes
* Date: 070702 (v1.22)
* Change:	Extra tile length/width
*			Cut rafters at edge -> enable yes/no
* Date: 070801 (v1.23)
* Change:	Correct Fakro sizes +2 mm (height & width)
*			Change length extra tiles
* Date: 24.09.2007 (v1.24)
* Change:	Add opening to planeprofile of zone
*			Add RaamGootRegel
*			Update position tile
* 			Change length of batten
* Date: 02.10.2007 (v1.25)
* Change:	Change opening size for zone 0
* Date: 05.02.2008 (v1.26)
* Change:	Correct opening on edge
*			Bug on assign opening to element(s) corrected
*			Change Fakro sizes
* Date: 20.02.2008 (v1.27)
* Change:	Correct size of Fakro
* Date: 03.04.2008 (v1.28)
* Change:	Assign trimming rafters to right elements
*			Add L-KOPPELRAVELING to loose provide
*			Solve issue on L-KOPPELRAVELING/O-RAVELING on elementsplit
* Date: 16.04.2008 (v1.29)
* Change:	Assign sheets with material "PANLAT" & "default sheet material"  to floorgroup if opening is in 2 elements
* Date: 14.05.2008 (v1.30)
* Change:	Solve bug on extra trimming and size of trimming
* Date: 29.05.2008 (v1.31)
* Change:	Solve bug on10 mm gap on extra rafters
*			Calculate thickness of zone 4 and 5 based on thinnest sheet in those zones
* Date: 05.06.2008 (v1.32)
* Change:	dAboveZn0 is now calculated based on dDZn05 instead of dDFront  
* Date: 16.06.2008 (v1.33)
* Change:	Change orientation of tile-laths. sh.vx == el.vy  
* Date: 01.09.2008 (v1.34)
* Change:	dAboveZn0 = dDZn01 + dDZn02 + dDZn03 + dTShZn04 + dTShZn05 - dUnderTiles 
* Date: 12.03.2009 (v1.35)
* Change:	Ignore beams that dont have their x-axis in the element xy-plane
* Date: 11.09.2009 (v1.36)
* Change:	Ignore sheets in zone 4 & 5 which are within 500 mm of el.ptOrg()
*/

int nDebugMode = 0;//0;//1=Logging
if( nDebugMode == 1 )reportNotice("\n"+"\n---------------------------------------------------------------------------------------\n"+scriptName());

//Script uses mm.
Unit(1,"mm");
double dEps = U(0.01, "mm");
double dPlay = U(1);
//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                       Properties
String arSYesNo[] = {T("Ja"),T("Nee")};
int arNYesNo[] = {_kYes, _kNo};

String arSReferenceSide[] = {T("Bovenkant sporen"), T("Onderkant sporen")};
int arBTrueFalse[] = {TRUE,FALSE};
PropString sReferencePointOutsideElement(0, arSReferenceSide, T("Positie referentiepunt"));
int bReferencePointOutsideElement = arBTrueFalse[arSReferenceSide.find(sReferencePointOutsideElement,0)];

PropDouble dMinimumHeight(0, U(3500), T("Minimale inbouw hoogte"));

String arSBasePositionOnTiles[] = {T("Baseren op panlat positie"),T("Vaste inbouwhoogte")};
PropString sBasePositionOnTiles(1, arSBasePositionOnTiles, T("Inbouwhoogte"));
int bBasePositionOnTiles = arBTrueFalse[arSBasePositionOnTiles.find(sBasePositionOnTiles,0)];
PropDouble dHeightAboveTile(1, U(100), T("Afstand tot eerste panlat onder opening"));

String arSType[] = {"Velux", "Fakro"};
PropString sType(2, arSType, T("Type"));
int nType = arSType.find(sType);

String arSTypeWidth[] = {"C", "F", "M", "P", "S", "U"};
double arDWSponning[] = {U(495), U(605), U(725), U(887), U(1085) ,U(1285)};
String arSTypeHeight[] = {"25", "01", "02", "04", "06", "08", "10", "12"};
double arDHSponning[] = {U(491), U(639), U(719), U(919), U(1119) ,U(1339), U(1541), U(1741)};

String arSFakroType[0];			double arDWFakro[0];				double arDHFakro[0];
arSFakroType.append("01");		arDWFakro.append(U(487));		arDHFakro.append(U(725));//1
arSFakroType.append("02");		arDWFakro.append(U(487));		arDHFakro.append(U(925));//2
arSFakroType.append("03");		arDWFakro.append(U(597));		arDHFakro.append(U(925));//3
arSFakroType.append("04");		arDWFakro.append(U(597));		arDHFakro.append(U(1125));//4
arSFakroType.append("05");		arDWFakro.append(U(717));		arDHFakro.append(U(925));//5
arSFakroType.append("06");		arDWFakro.append(U(717));		arDHFakro.append(U(1125));//6
arSFakroType.append("07");		arDWFakro.append(U(717));		arDHFakro.append(U(1345));//7
arSFakroType.append("08");		arDWFakro.append(U(877));		arDHFakro.append(U(1125));//8
arSFakroType.append("09");		arDWFakro.append(U(877));		arDHFakro.append(U(1345));//9
arSFakroType.append("10");		arDWFakro.append(U(1077));		arDHFakro.append(U(1125));//10
arSFakroType.append("11");		arDWFakro.append(U(1077));		arDHFakro.append(U(1345));//11
arSFakroType.append("12");		arDWFakro.append(U(1277));		arDHFakro.append(U(925));//12
arSFakroType.append("13");		arDWFakro.append(U(717));		arDHFakro.append(U(1545));//13
arSFakroType.append("14");		arDWFakro.append(U(597));		arDHFakro.append(U(1345));//14
arSFakroType.append("15");		arDWFakro.append(U(877));		arDHFakro.append(U(925));//15
arSFakroType.append("16");		arDWFakro.append(U(487));		arDHFakro.append(U(1125));//16
arSFakroType.append("17");		arDWFakro.append(U(1277));		arDHFakro.append(U(1345));//17
arSFakroType.append("18");		arDWFakro.append(U(1277));		arDHFakro.append(U(1125));//18
arSFakroType.append("80");		arDWFakro.append(U(877));		arDHFakro.append(U(1545));//80
arSFakroType.append("22");		arDWFakro.append(U(597));		arDHFakro.append(U(725));//22
arSFakroType.append("23");		arDWFakro.append(U(717));		arDHFakro.append(U(725));//23
arSFakroType.append("24");		arDWFakro.append(U(877));		arDHFakro.append(U(725));//24
arSFakroType.append("25");		arDWFakro.append(U(1077));		arDHFakro.append(U(725));//25
arSFakroType.append("26");		arDWFakro.append(U(1277));		arDHFakro.append(U(725));//26
arSFakroType.append("31");		arDWFakro.append(U(487));		arDHFakro.append(U(545));//31
arSFakroType.append("32");		arDWFakro.append(U(597));		arDHFakro.append(U(545));//32
arSFakroType.append("33");		arDWFakro.append(U(717));		arDHFakro.append(U(545));//33
arSFakroType.append("34");		arDWFakro.append(U(877));		arDHFakro.append(U(545));//34
arSFakroType.append("35");		arDWFakro.append(U(1077));		arDHFakro.append(U(545));//35
arSFakroType.append("36");		arDWFakro.append(U(1277));		arDHFakro.append(U(545));//36

PropString sFakroType(3, arSFakroType, T("Type Fakro"));

PropString sTypeWidth(4, arSTypeWidth, T("Type breedte (Velux)"));
PropString sTypeHeight(5, arSTypeHeight, T("Type hoogte (Velux)"));
double dWSponning;
double dHSponning;
if( nType == 0 ){
	dWSponning = arDWSponning[ arSTypeWidth.find(sTypeWidth,0) ] + 2 * dPlay;
	dHSponning = arDHSponning[ arSTypeHeight.find(sTypeHeight,0) ] + 2 * dPlay;
}
else{
	dWSponning = arDWFakro[arSFakroType.find(sFakroType,0)];
	dHSponning = arDHFakro[arSFakroType.find(sFakroType,0)];
}

String arSDetailTop[0];
arSDetailTop.append(T("Haakse aftimmering"));
arSDetailTop.append(T("Hor./vert. aftimmering"));
arSDetailTop.append(T("Aftimmering onder 45°"));

String arSDetailBottom[0];
arSDetailBottom.append(T("Haakse aftimmering"));
arSDetailBottom.append(T("Hor./vert. aftimmering"));
arSDetailBottom.append(T("Aftimmering onder 45°"));

String arSDetailLeft[0];
arSDetailLeft.append(T("Haakse aftimmering"));
arSDetailLeft.append(T("Vulsporen"));

String arSDetailRight[0];
arSDetailRight.append(T("Haakse aftimmering"));
arSDetailRight.append(T("Vulsporen"));

PropString sDetailTop(6, arSDetailTop, T("Detaillering boven"), 0);
PropString sDetailBottom(7, arSDetailBottom, T("Detaillering onder"), 0);
PropString sDetailLeft(8, arSDetailLeft, T("Detaillering links"), 0);
PropString sDetailRight(9, arSDetailRight, T("Detaillering rechts"), 0);
int nDetailTop = arSDetailTop.find(sDetailTop,0);
int nDetailBottom = arSDetailBottom.find(sDetailBottom,0);
int nDetailLeft = arSDetailLeft.find(sDetailLeft,0);
int nDetailRight = arSDetailRight.find(sDetailRight,0);

PropDouble dUnderTiles(2, U(35), T("Maat b.k. panlat tot b.k. aftimmering"));
PropDouble dBelowZn0(3, U(13), T("Maat aftimmering onder sporen"));
PropDouble dTSh(4, U(11), T("Dikte aftimmering"));

PropDouble dWTrimmerTop(5, U(38), T("Dikte raveling"));

PropDouble dWTrimmerHVTop(6, U(70), T("Hoogte raamklossen boven opening"));
PropDouble dWTrimmerHVBottom(7, U(70), T("Hoogte raamklossen onder opening"));

PropDouble dWShHV(8, U(75), T("Breedte aftimmering bij hor./ver./45° aftimmering"));

int arNNrOfTrimmers[] = {1,2,3,4,5};
PropInt nNrOfExtraTrimmers(0, arNNrOfTrimmers, T("Aantal ravelingen"));
int nNrOfExtraTrimmersTop = nNrOfExtraTrimmers + 1;
int nNrOfExtraTrimmersBottom = nNrOfExtraTrimmers + 1;
PropInt nNrOfTrimmingRaftersLeft(1,0,T("Aantal raveel sporen links"));
PropInt nNrOfTrimmingRaftersRight(2,0,T("Aantal raveel sporen rechts"));

PropInt nNrOfExtraRaftersLeft(3,0,T("Extra standaard sporen links"));
PropInt nNrOfExtraRaftersRight(4,0,T("Extra standaard sporen rechts"));

PropString sCutEdgeRafters(10,arSYesNo,T("Randspoor doorsnijden"), 1);
int nCutEdgeRafters = arNYesNo[arSYesNo.find(sCutEdgeRafters,1)];
sCutEdgeRafters.setReadOnly(TRUE);

PropString sFlatTile(11, arSYesNo, T("Vlakke pan"),1);
int bFlatTile = arNYesNo[arSYesNo.find(sFlatTile,1)];

PropString sDefaultShMaterial(12, "SPAANPLAAT", T("Standaard plaatmateriaal"));

PropString sDimStyleDim(13, _DimStyles, T("Maatvoeringsstijl maatvoering"));
PropString sDimStyleText(14, _DimStyles, T("Maatvoeringsstijl text"));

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
	_Pt0 = getPoint(T("Selecteer de verticale hartlijn van de sparing."));
	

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

Point3d arPtZn00[0];			double dDZn00 = 0;
Point3d arPtZn01[0];			double dDZn01 = 0;
Point3d arPtZn02[0];			double dDZn02 = 0;
Point3d arPtZn03[0];			double dDZn03 = 0;
Point3d arPtZn04[0];			double dDZn04 = 0;		double dTShZn04 = U(11111978);
Point3d arPtZn05[0];			double dDZn05 = 0;		double dTShZn05 = U(11111978);
Point3d arPtZn06[0];			double dDZn06 = 0;
Point3d arPtZn07[0];			double dDZn07 = 0;
Point3d arPtZn08[0];			double dDZn08 = 0;
Point3d arPtZn09[0];			double dDZn09 = 0;
Point3d arPtZn10[0];			double dDZn10 = 0;
Point3d arPtFront[0];			double dDFront = 0;
Point3d arPtBack[0];			double dDBack = 0;

GenBeam arGBm[] = el0.genBeam();
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	if( gBm.myZoneIndex() == 0 ){
		arPtZn00.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn00);
	}
	else if( gBm.myZoneIndex() == 1 ){
		arPtZn01.append(gBm.realBody().allVertices());
		arPtFront.append(arPtZn01);
	}
	else if( gBm.myZoneIndex() == 2 ){
		arPtZn02.append(gBm.realBody().allVertices());
		arPtFront.append(arPtZn02);
	}
	else if( gBm.myZoneIndex() == 3 ){
		arPtZn03.append(gBm.realBody().allVertices());
		arPtFront.append(arPtZn03);
	}
	else if( gBm.myZoneIndex() == 4 ){
		arPtZn04.append(gBm.realBody().allVertices());
		if( abs(vy.dotProduct(el0.ptOrg() - gBm.ptCen())) < U(500) )
			continue;
		double dTThisSh = gBm.dD(vz);
		if( dTThisSh < dTShZn04 ){
			dTShZn04 = dTThisSh;
		}
		arPtFront.append(arPtZn04);
	}
	else if( gBm.myZoneIndex() == 5 ){
		if( gBm.realBody().lengthInDirection(vz) > gBm.realBody().lengthInDirection(vy) ){
			continue;
		}
		if( abs(vy.dotProduct(el0.ptOrg() - gBm.ptCen())) < U(500) )
			continue;
		double dTThisSh = gBm.dD(vz);
		if( dTThisSh < dTShZn05 ){
			dTShZn05 = dTThisSh;
		}		
		arPtZn05.append(gBm.realBody().allVertices());
		arPtFront.append(arPtZn05);
	}
	else if( gBm.myZoneIndex() == -1 ){
		arPtZn06.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn06);
	}
	else if( gBm.myZoneIndex() == -2 ){
		arPtZn07.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn07);
	}
	else if( gBm.myZoneIndex() == -3 ){
		arPtZn08.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn08);
	}
	else if( gBm.myZoneIndex() == -4 ){
		arPtZn09.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn09);
	}
	else if( gBm.myZoneIndex() == -5 ){
		arPtZn10.append(gBm.realBody().allVertices());
		arPtBack.append(arPtZn10);
	}
}

Line lnZ(el0.ptOrg(), vz);
arPtZn00 = lnZ.orderPoints(arPtZn00);		arPtZn06 = lnZ.orderPoints(arPtZn06);
arPtZn01 = lnZ.orderPoints(arPtZn01);		arPtZn07 = lnZ.orderPoints(arPtZn07);
arPtZn02 = lnZ.orderPoints(arPtZn02);		arPtZn08 = lnZ.orderPoints(arPtZn08);
arPtZn03 = lnZ.orderPoints(arPtZn03);		arPtZn09 = lnZ.orderPoints(arPtZn09);
arPtZn04 = lnZ.orderPoints(arPtZn04);		arPtZn10 = lnZ.orderPoints(arPtZn10);
arPtZn05 = lnZ.orderPoints(arPtZn05);
arPtFront = lnZ.orderPoints(arPtFront);		arPtBack = lnZ.orderPoints(arPtBack);

if( arPtZn00.length()>1 ){
	dDZn00 = abs(vz.dotProduct(arPtZn00[arPtZn00.length() - 1] - arPtZn00[0]));
	dDZn00 = el0.zone(0).dH();
}
if( arPtZn01.length()>1 ){
	dDZn01 = abs(vz.dotProduct(arPtZn01[arPtZn01.length() - 1] - arPtZn01[0]));
}
if( arPtZn02.length()>1 ){
	dDZn02 = abs(vz.dotProduct(arPtZn02[arPtZn02.length() - 1] - arPtZn02[0]));
}
if( arPtZn03.length()>1 ){
	dDZn03 = abs(vz.dotProduct(arPtZn03[arPtZn03.length() - 1] - arPtZn03[0]));
}
if( arPtZn04.length()>1 ){
	dDZn04 = abs(vz.dotProduct(arPtZn04[arPtZn04.length() - 1] - arPtZn04[0]));
}
if( arPtZn05.length()>1 ){
	dDZn05 = abs(vz.dotProduct(arPtZn05[arPtZn05.length() - 1] - arPtZn05[0]));
}
if( arPtZn06.length()>1 ){
	dDZn06 = abs(vz.dotProduct(arPtZn06[arPtZn06.length() - 1] - arPtZn06[0]));
}
if( arPtZn07.length()>1 ){
	dDZn07 = abs(vz.dotProduct(arPtZn07[arPtZn07.length() - 1] - arPtZn07[0]));
}
if( arPtZn08.length()>1 ){
	dDZn08 = abs(vz.dotProduct(arPtZn08[arPtZn08.length() - 1] - arPtZn08[0]));
}
if( arPtZn09.length()>1 ){
	dDZn09 = abs(vz.dotProduct(arPtZn09[arPtZn09.length() - 1] - arPtZn09[0]));
}
if( arPtZn10.length()>1 ){
	dDZn10 = abs(vz.dotProduct(arPtZn10[arPtZn10.length() - 1] - arPtZn10[0]));
}
if( arPtFront.length()>1 ){
	dDFront = abs(vz.dotProduct(arPtFront[arPtFront.length() - 1] - arPtFront[0]));
}
if( arPtBack.length()>1 ){
	dDBack = abs(vz.dotProduct(arPtBack[arPtBack.length() - 1] - arPtBack[0]));
}

double dAboveZn0 = dDZn01 + dDZn02 + dDZn03 + dTShZn04 + dTShZn05 - dUnderTiles;

//reportNotice("\n"+dDZn00+"\n"+dDZn01+"\n"+dDZn02+"\n"+dDZn03+"\n"+dDZn04+"\n"+dDZn05+"\n"+dDZn06+"\n"+dDZn07+"\n"+dDZn08+"\n"+dDZn09+"\n"+dDZn10);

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
	dElBack = dDBack;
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
//		dHReference += (dDZn00 - dWShHV + dAboveZn0)/tan(dAlpha) - dTSh + dTSh/sin(dAlpha);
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
ptReferenceTL = ptReference - vx * (.5 * dWSponning + dTSh + U(28)) + vy * (.5 * dHSponning + (dTSh + U(28)));
ptReferenceBL = ptReferenceTL - vy * (dHSponning + 2 * (dTSh + U(28)));
ptReferenceBR = ptReferenceBL + vx * (dWSponning + 2 * (dTSh + U(28)));
ptReferenceTR = ptReferenceBR + vy * (dHSponning + 2 * (dTSh + U(28)));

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

Body bdOpening(plOpeningEdge, vz * dDZn00, -1);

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
String sSubType = (String)sTypeWidth+(String)sTypeHeight;
if( nType == 1 ){
	sSubType = sFakroType;
}
dpText.draw(sType+" "+sSubType, ptReference - vy * U(50), vx, vy, 0, 0);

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
if( _Map.hasEntity("tslBmCutZn05a") ){
	Entity ent = _Map.getEntity("tslBmCutZn05a");
	ent.dbErase();
	_Map.removeAt("tslBmCutZn05a", TRUE);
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

//restore PlaneProfiles
while( _Map.hasPLine("plCut") ){
	PLine plCut = _Map.getPLine("plCut");
	int nZone = _Map.getInt("nCutZone");
	Entity ent = _Map.getEntity("entCut");
	Element el = (Element)ent;
	
	PlaneProfile pp(plCut);
	pp.shrink(U(-1));
	PlaneProfile ppEl = el.profNetto(nZone);
	ppEl.unionWith(pp);
	el.setProfNetto(nZone, ppEl);
	
	_Map.removeAt("plCut", TRUE);
	_Map.removeAt("nCutZone", TRUE);
	_Map.removeAt("entCut", TRUE);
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
int nNrOfIntersectingElements = 0;
for( int e=0;e<arElementInvolved.length();e++ ){
	Element elThis = arElementInvolved[e];
	
	Beam arBmThisEl[] = elThis.beam();
//	Beam arBmThisElVert[] = elThis.vecX().filterBeamsPerpendicularSort(arBmThisEl);
	for( int i=0;i<arBmThisEl.length();i++ ){
		Beam bm = arBmThisEl[i];
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		if( bm.beamCode() == "KANTSPOOR" || bm.beamCode() == "O-KANTSPOOR"){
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
		if( nNrOfIntersectingElements == 0 ){
			assignToElementGroup(elThis, TRUE, 0, 'I');
		}
		else{
			assignToElementGroup(elThis, FALSE, 0, 'I');
		}
		nNrOfIntersectingElements++;

		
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
double dBmH = dDZn00;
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
String arSBmCode[0];
String arSBmToStretchBottomLeft[0];
String arSBmToStretchTopRight[0];

//Beamcuts
Map arMapBmCut[0];

double dWBattenTile = U(70);

Point3d ptBmOrg;

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                 Define a couple of arrays to be able to create the sheets in a for loop.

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
int arNShColor[0];
String arSShMaterial[0];
int arNZoneIndex[0];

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
Point3d ptLathStopTop = Point3d();

if( nDetailTop == 0 ){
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
	arSBmCode.append("A-RAAMLAT");
	arSBmToStretchBottomLeft.append("L1;0;-1");
	arSBmToStretchTopRight.append("R1;0;-1");
	arMapBmCut.append(Map());
	
	ptLathStopTop = ptTop;
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on top
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on top");
	
	ptShOrg = ptTop - vy * U(28) + vz * dAboveZn0;
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(-vy);
	arDShL.append(dWSponning);
	arDShW.append(dAboveZn0 + dBelowZn0 + dDZn00);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(1);
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());
	
	nTopForRafters = (arPtBmOrg.length() - 1);
/*	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on top
		
	ptBmOrg = ptTop - vz * dBmH + vy * dWTrimmerTop;
	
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
	arSHsbId.append("T2");
	if( arBmZSP.length() > 0 ){
		arSBmCode.append("L-KOPPELRAVELING");
	}
	else{
		arSBmCode.append("O-RAVELING");
	}
	if( nDetailLeft != 1 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 1 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptTopExtraTrimmer = ptBmOrg + vz * dBmH;
*/
	
}
if( nDetailTop == 1 || nDetailTop == 2 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");
	
	Vector3d vzHV45 = _ZW;
	if( nDetailTop == 2 ){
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
	arSBmCode.append("A-RAAMLAT");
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
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(mapShTop1);
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 2
	ln = Line(ptTop - vz * dDZn00, vy);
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
	arSBmCode.append("O-RAAMLAT");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapTop1);
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on top
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on top");
	
	ptShOrg = ptTop - vy * (U(28) + dTSh) - vz * (dWShHV - dAboveZn0);
	
	ln = Line(ptTop - vz * (dDZn00+dDZn06), vy);
	Point3d ptShZn6 = ln.intersect(pn,0);
	
	ln = Line(ptTop - vz * dDZn00, vy);
	Point3d ptShCut = ln.intersect(pn,0);
	
	double dWSh = vyHV45.dotProduct(ptShZn6 - ptShOrg);
	
	Map mapShTop2;
	mapShTop2.setPoint3d("ptOrigin", ptShCut);
	mapShTop2.setVector3d("vx",vx);
	mapShTop2.setVector3d("vy",vy);
	mapShTop2.setVector3d("vz",vz);
	mapShTop2.setDouble("dDX",2*dWSponning);
	mapShTop2.setDouble("dDY",U(500));
	mapShTop2.setDouble("dDZ",U(500));
	mapShTop2.setInt("nFlagX",0);
	mapShTop2.setInt("nFlagY",1);
	mapShTop2.setInt("nFlagZ",0);
	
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
	
	Map mapShTop4;
	mapShTop4.setPoint3d("ptOrigin", ptShZn6);
	mapShTop4.setVector3d("vx",vx);
	mapShTop4.setVector3d("vy",vy);
	mapShTop4.setVector3d("vz",vz);
	mapShTop4.setDouble("dDX",2*dWSponning);
	mapShTop4.setDouble("dDY",U(500));
	mapShTop4.setDouble("dDZ",U(500));
	mapShTop4.setInt("nFlagX",0);
	mapShTop4.setInt("nFlagY",0);
	mapShTop4.setInt("nFlagZ",-1);
	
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
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(mapShTop2);
	arMapShCut1.append(mapShTop3);
	arMapShCut2.append(mapShTop4);

	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Top 3
	nTopForRafters = arPtBmOrg.length();
	
	ptBmOrg += vz * dDZn00;
	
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
		arSHsbId.append("A-RAAMKLOS");
		arSBmCode.append("A-RAAMKLOS");
		arSBmToStretchBottomLeft.append("T-HV-1;0;0");
		arSBmToStretchTopRight.append("T-HV-3;0;0");
		arMapBmCut.append(Map());
		
		Point3d ptThisSheet = ptThisBlock + vy * nNrOfExtraTrimmersTop * dWTrimmerTop;
		arPtShOrg.append(ptThisSheet);
		arVShX.append(vy);
		arVShY.append(-vx);
		arVShZ.append(vz);
		arDShL.append(abs(vy.dotProduct(ptTop - ptThisSheet)));
		arDShW.append(U(32));
		arDShH.append(dTShZn04);
		arNFlagShX.append(-1);
		arNFlagShY.append(0);
		arNFlagShZ.append(1);
		arNShColor.append(6);
		arSShMaterial.append("TENGEL");
		arNZoneIndex.append(4);
		arMapShCut.append(Map());
		arMapShCut1.append(Map());
		arMapShCut2.append(Map());
	}
	
	ptTopExtraTrimmer = ptBmOrg;
	ptSheetStopTop = ptShCut;
	ptLathStopTop = ptBmOrg;
	
	nTopForRafters = (arPtBmOrg.length() - 1);
/*	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on top
	
	
	ptBmOrg = ptBmOrg - vz * dBmH + vy * dWTrimmerTop;
	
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
	arSHsbId.append("T-HV-3");
	if( arBmZSP.length() > 0 ){
		if( nNrOfExtraTrimmersTop > 1 ){
			arSBmCode.append("O-RAVELING");
		}
		else{
			arSBmCode.append("L-KOPPELRAVELING");
		}
	}
	else{
		arSBmCode.append("O-RAVELING");
	}
	if( nDetailLeft != 1 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 1 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptTopExtraTrimmer = ptBmOrg + vz * dBmH;
*/
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Top extra trimmers

for( int i=0;i<nNrOfExtraTrimmersTop;i++ ){
	ptBmOrg = ptTopExtraTrimmer;
	double dWThisTrimmer = dWTrimmerTop;
	if(  i==(nNrOfExtraTrimmersTop - 1) ){
		dWThisTrimmer = U(28);
	}
	if( arBmZSP.length() > 0 ){
		if( i==(nNrOfExtraTrimmersTop - 1) ){
			Point3d ptExtraTrimmer = ptBmOrg - vx * .45 * dWSponning;
			arPtBmOrg.append(ptExtraTrimmer);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(U(1));
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETT");
			arSBmCode.append("O-RAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append(";0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
			
			if( nDetailRight != 1 ){
				arSBmToStretchTopRight.append(";0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
			nTopForRafters++;
			
			ptExtraTrimmer = ptBmOrg + vx * .45 * dWSponning;
			arPtBmOrg.append(ptExtraTrimmer);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(U(1));
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETT");
			arSBmCode.append("O-RAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append(";0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
			
			if( nDetailRight != 1 ){
				arSBmToStretchTopRight.append(";0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
			nTopForRafters++;
		}
		else{
			ptBmOrg = ptTopExtraTrimmer;
			
			arPtBmOrg.append(ptBmOrg);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(dDefaultLength);
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETT");
			arSBmCode.append("L-KOPPELRAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append("TRL;0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
		
			if( nDetailRight != 1 ){	
				arSBmToStretchTopRight.append("TRR;0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
		
			nTopForRafters++;
		}
	}
	else{
		if(  i==(nNrOfExtraTrimmersTop - 1) )continue;
		
		ptBmOrg = ptTopExtraTrimmer;
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dWThisTrimmer);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETT");
		arSBmCode.append("O-RAVELING");
		if( nDetailLeft != 1 ){
			arSBmToStretchBottomLeft.append("TRL;0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
	
		if( nDetailRight != 1 ){	
			arSBmToStretchTopRight.append("TRR;0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
	
		nTopForRafters++;
	}
	ptTopExtraTrimmer = ptBmOrg + vy * dWThisTrimmer;
}

//Extra tiles on top
double dTrimmer = dWTrimmerTop;
if( nDetailLeft == 1 ){
	dTrimmer = U(28);
}
double dLExtraTile = dWSponning + 2 * (dTSh+U(28)) + (nNrOfTrimmingRaftersLeft + nNrOfTrimmingRaftersRight) * dTrimmer;
double dWExtraTile = U(40);

arPtShOrg.append(ptTop + vy * U(30) + vz * (dDZn01 + dDZn02 + dDZn03 + dTShZn04));
arVShX.append(vy);
arVShY.append(-vx);
arVShZ.append(vz);
arDShL.append(dWExtraTile);
arDShW.append(dLExtraTile);
if( bFlatTile ){
	arDShH.append(dTShZn05 - U(8));
}
else{
	arDShH.append(dTShZn05);
}
arNFlagShX.append(1);
arNFlagShY.append(0);
arNFlagShZ.append(1);
arNShColor.append(3);
arSShMaterial.append("PANLAT");
arNZoneIndex.append(5);
arMapShCut.append(Map());
arMapShCut1.append(Map());
arMapShCut2.append(Map());

arPtShOrg.append(ptTop + vy * (U(240) - dWExtraTile) + vz * (dDZn01 + dDZn02 + dDZn03 + dTShZn04));
arVShX.append(vy);
arVShY.append(-vx);
arVShZ.append(vz);
arDShL.append(dWExtraTile);
arDShW.append(dLExtraTile);
arDShH.append(dTShZn05);
arNFlagShX.append(1);
arNFlagShY.append(0);
arNFlagShZ.append(1);
arNShColor.append(3);
arSShMaterial.append("PANLAT");
arNZoneIndex.append(5);
arMapShCut.append(Map());
arMapShCut1.append(Map());
arMapShCut2.append(Map());

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                              DETAILS ON BOTTOM                                                        ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
int nBottomForRafters;
Point3d ptBottomExtraTrimmer = ptBottom;
Point3d ptSheetStopBottom = Point3d();
Point3d ptLathStopBottom = Point3d();

if( nDetailBottom == 0 ){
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
	arSBmCode.append("A-RAAMLAT");
	arSBmToStretchBottomLeft.append("L1;0;-1");
	arSBmToStretchTopRight.append("R1;0;-1");
	arMapBmCut.append(Map());
	
	ptLathStopBottom = ptBottom;
	
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on bottom
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on bottom");
	
	ptShOrg = ptBottom + vy * U(28) + vz * dAboveZn0;
	
	arPtShOrg.append(ptShOrg);
	arVShX.append(vx);
	arVShY.append(vz);
	arVShZ.append(-vy);
	arDShL.append(dWSponning);
	arDShW.append(dAboveZn0 + dBelowZn0 + dDZn00);
	arDShH.append(dTSh);
	arNFlagShX.append(0);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);\
	arNZoneIndex.append(-4);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	nBottomForRafters = (arPtBmOrg.length() - 1);
/*
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                         Default trimmer on Bottom
	
	
	ptBmOrg = ptBottom - vz * dBmH - vy * dWTrimmerTop;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWTrimmerTop);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("B2");
	if( arBmZSP.length() > 0 ){
		arSBmCode.append("L-KOPPELRAVELING");
	}
	else{
		arSBmCode.append("O-RAVELING");
	}
	if( nDetailLeft != 1 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 1 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}

	arMapBmCut.append(Map());
	
	ptBottomExtraTrimmer = ptBmOrg + vz * dBmH;
*/
}

if( nDetailBottom == 1 || nDetailBottom == 2 ){
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 1
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");
	
	Vector3d vzHV45 = _ZW;
	if( nDetailBottom == 2 ){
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
	arSBmCode.append("A-RAAMLAT");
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
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(mapShBottom1);
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 2
	ln = Line(ptBottom - vz * dDZn00, vy);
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
	arSBmCode.append("O-RAAMLAT");
	arSBmToStretchBottomLeft.append("L1;0;-"+dTSh);
	arSBmToStretchTopRight.append("R1;0;-"+dTSh);
	arMapBmCut.append(mapBottom1);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Sheeting on bottom
	if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for sheet on bottom");
	
	ptShOrg = ptBottom + vy * (U(28) + dTSh) - vz * (dWShHV - dAboveZn0);
	
	ln = Line(ptBottom - vz * (dDZn00 + dDZn06), vy);
	Point3d ptShZn6 = ln.intersect(pn,0);
	
	ln = Line(ptBottom - vz * dDZn00, vy);
	Point3d ptShCut = ln.intersect(pn,0);

	double dWSh = abs(vzHV45.dotProduct(ptShZn6 - ptShOrg));
	
	Map mapShBottom2;
	mapShBottom2.setPoint3d("ptOrigin", ptShCut);
	mapShBottom2.setVector3d("vx",vx);
	mapShBottom2.setVector3d("vy",vy);
	mapShBottom2.setVector3d("vz",vz);
	mapShBottom2.setDouble("dDX",2*dWSponning);
	mapShBottom2.setDouble("dDY",U(500));
	mapShBottom2.setDouble("dDZ",U(500));
	mapShBottom2.setInt("nFlagX",0);
	mapShBottom2.setInt("nFlagY",-1);
	mapShBottom2.setInt("nFlagZ",0);
	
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
	
	Map mapShBottom4;
	mapShBottom4.setPoint3d("ptOrigin", ptShZn6);
	mapShBottom4.setVector3d("vx",vx);
	mapShBottom4.setVector3d("vy",vy);
	mapShBottom4.setVector3d("vz",vz);
	mapShBottom4.setDouble("dDX",2*dWSponning);
	mapShBottom4.setDouble("dDY",U(500));
	mapShBottom4.setDouble("dDZ",U(500));
	mapShBottom4.setInt("nFlagX",0);
	mapShBottom4.setInt("nFlagY",0);
	mapShBottom4.setInt("nFlagZ",-1);
	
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
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(mapShBottom2);
	arMapShCut1.append(mapShBottom3);
	arMapShCut2.append(mapShBottom4);

	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                    Bottom 3
	nBottomForRafters = arPtBmOrg.length();
	
	ptBmOrg += vz * dDZn00;
	
	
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
		arSHsbId.append("A-RAAMKLOS");
		arSBmCode.append("A-RAAMKLOS");
		arSBmToStretchBottomLeft.append("B-HV-3;0;0");
		arSBmToStretchTopRight.append("B-HV-1;0;0");
		arMapBmCut.append(Map());
		
		Point3d ptThisSheet = ptThisBlock - vy * nNrOfExtraTrimmersBottom * dWTrimmerTop;
		arPtShOrg.append(ptThisSheet);
		arVShX.append(vy);
		arVShY.append(-vx);
		arVShZ.append(vz);
		arDShL.append(abs(vy.dotProduct(ptBottom - ptThisSheet)));
		arDShW.append(U(32));
		arDShH.append(dTShZn04);
		arNFlagShX.append(1);
		arNFlagShY.append(0);
		arNFlagShZ.append(1);
		arNShColor.append(6);
		arSShMaterial.append("TENGEL");
		arNZoneIndex.append(4);
		arMapShCut.append(Map());
		arMapShCut1.append(Map());
		arMapShCut2.append(Map());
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
	ptSheetStopBottom = ptShCut;
	ptLathStopBottom = ptBmOrg;
	
	nBottomForRafters = (arPtBmOrg.length() - 1);
	
/*
	//----------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                            Trimmer on bottom
	
	
	ptBmOrg = ptBmOrg - vz * dBmH - vy * dWTrimmerTop;
	
	arPtBmOrg.append(ptBmOrg);
	arVBmX.append(vx);
	arVBmY.append(vy);
	arVBmZ.append(vz);
	arDBmL.append(dDefaultLength);
	arDBmW.append(dWTrimmerTop);
	arDBmH.append(dBmH);
	arNFlagX.append(0);
	arNFlagY.append(1);
	arNFlagZ.append(1);
	arSHsbId.append("B-HV-3");
	if( arBmZSP.length() > 0 ){
		arSBmCode.append("L-KOPPELRAVELING");
	}
	else{
		arSBmCode.append("O-RAVELING");
	}
	if( nDetailLeft != 1 ){
		arSBmToStretchBottomLeft.append("TRL;0;0");
	}
	else{
		arSBmToStretchBottomLeft.append(";0;0");
	}

	if( nDetailRight != 1 ){
		arSBmToStretchTopRight.append("TRR;0;0");
	}
	else{
		arSBmToStretchTopRight.append(";0;0");
	}
	arMapBmCut.append(Map());
	
	ptBottomExtraTrimmer = ptBmOrg + vz * dBmH;
*/
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                           Bottom extra trimmers
for( int i=0;i<nNrOfExtraTrimmersBottom;i++ ){	
	ptBmOrg = ptBottomExtraTrimmer;
	double dWThisTrimmer = dWTrimmerTop;
	if(  i==(nNrOfExtraTrimmersTop - 1) ){
		dWThisTrimmer = U(28);
	}

	if( arBmZSP.length() > 0 ){
		if(  i==(nNrOfExtraTrimmersTop - 1) ){
			Point3d ptExtraTrimmer = ptBmOrg - vx * .45 * dWSponning;
			arPtBmOrg.append(ptExtraTrimmer);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(U(1));
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(-1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETB");
			arSBmCode.append("O-RAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append(";0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
			
			if( nDetailRight != 1 ){
				arSBmToStretchTopRight.append(";0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
			nBottomForRafters++;
			
			ptExtraTrimmer = ptBmOrg + vx * .45 * dWSponning;
			arPtBmOrg.append(ptExtraTrimmer);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(U(1));
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(-1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETB");
			arSBmCode.append("O-RAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append(";0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
			
			if( nDetailRight != 1){
				arSBmToStretchTopRight.append(";0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
			
			nBottomForRafters++;
		}
		else{
			ptBmOrg = ptBottomExtraTrimmer;
			
			arPtBmOrg.append(ptBmOrg);
			arVBmX.append(vx);
			arVBmY.append(vy);
			arVBmZ.append(vz);
			arDBmL.append(dDefaultLength);
			arDBmW.append(dWThisTrimmer);
			arDBmH.append(dBmH);
			arNFlagX.append(0);
			arNFlagY.append(-1);
			arNFlagZ.append(-1);
			arSHsbId.append("ETB");
			arSBmCode.append("L-KOPPELRAVELING");
			if( nDetailLeft != 1 ){
				arSBmToStretchBottomLeft.append("TRL;0;0");
			}
			else{
				arSBmToStretchBottomLeft.append(";0;0");
			}
			
			if( nDetailRight != 1 ){
				arSBmToStretchTopRight.append("TRR;0;0");
			}
			else{
				arSBmToStretchTopRight.append(";0;0");
			}
			arMapBmCut.append(Map());
			
			nBottomForRafters++;
		}
	}
	else{
		if(  i==(nNrOfExtraTrimmersTop - 1) )continue;
		
		ptBmOrg = ptBottomExtraTrimmer;

		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vx);
		arVBmY.append(vy);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(dWThisTrimmer);
		arDBmH.append(dBmH);
		arNFlagX.append(0);
		arNFlagY.append(-1);
		arNFlagZ.append(-1);
		arSHsbId.append("ETB");
		arSBmCode.append("O-RAVELING");
		if( nDetailLeft != 1 ){
			arSBmToStretchBottomLeft.append("TRL;0;0");
		}
		else{
			arSBmToStretchBottomLeft.append(";0;0");
		}
		
		if( nDetailRight != 1 ){
			arSBmToStretchTopRight.append("TRR;0;0");
		}
		else{
			arSBmToStretchTopRight.append(";0;0");
		}
		arMapBmCut.append(Map());
		
		nBottomForRafters++;
	}	
	ptBottomExtraTrimmer = ptBmOrg - vy * dWThisTrimmer;
}
	

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                                 DETAILS ON LEFT                                                                                  ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///

Point3d ptLeftTrimmingRafter = ptLeft;

if( nDetailLeft == 0 || nDetailLeft == 1){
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
	arSBmCode.append("O-RAAMLAT");
	arSBmToStretchBottomLeft.append("B1;1;-1");
	arSBmToStretchTopRight.append("T1;1;-1");
	arMapBmCut.append(Map());
	
	ptLeftTrimmingRafter = ptLeft;
	
	if( bFlatTile ){
		ptBmOrg = ptLeft;
		
		Map mapLeftRGR;
		mapLeftRGR.setPoint3d("ptOrigin", ptBmOrg - vx * U(115) + vz * dTShZn04);
		mapLeftRGR.setVector3d("vx",vy);
		mapLeftRGR.setVector3d("vy",-vx);
		mapLeftRGR.setVector3d("vz",vz);
		mapLeftRGR.setDouble("dDX",2*dHSponning);
		mapLeftRGR.setDouble("dDY",U(500));
		mapLeftRGR.setDouble("dDZ",U(500));
		mapLeftRGR.setInt("nFlagX",0);
		mapLeftRGR.setInt("nFlagY",1);
		mapLeftRGR.setInt("nFlagZ",1);
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(145));
		arDBmH.append(U(15) + dTShZn04);
		arNFlagX.append(0);
		arNFlagY.append(1);
		arNFlagZ.append(1);
		arSHsbId.append("L-RGR");
		arSBmCode.append("A-RAAMGOOTREGEL");
		arSBmToStretchBottomLeft.append("B1;1;0");
		arSBmToStretchTopRight.append("T1;1;0");
		arMapBmCut.append(mapLeftRGR);		
	}
	
	if( nDetailLeft == 1 ){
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
		arSBmCode.append("O-VULSPOOR");
		arSBmToStretchBottomLeft.append("B1;1;");
		arSBmToStretchTopRight.append("T1;1;");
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
	arDShW.append(dAboveZn0 + dBelowZn0 + dDZn00);
	arDShH.append(dTSh);
	arNFlagShX.append(-1);
	arNFlagShY.append(-1);
	arNFlagShZ.append(-1);
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());
	
	if( nDetailLeft == 1 && !bFlatTile ){
		double dOriginalLSh = dHSponning + 2 * dTSh;
		double dLSh = dOriginalLSh;
		ptShOrg = ptLeft + vy * .5 * dLSh;
		if( ptLathStopTop.length() > dEps ){
			dLSh = .5 * dOriginalLSh + abs(vy.dotProduct(ptLathStopTop - ptLeft));
			ptShOrg += vy * vy.dotProduct(ptLathStopTop - ptShOrg);
		}
		if( ptLathStopBottom.length() > dEps ){
			dLSh += -.5 * dOriginalLSh + abs(vy.dotProduct(ptLathStopBottom - ptLeft));
		}

		arPtShOrg.append(ptShOrg);
		arVShX.append(vy);
		arVShY.append(-vx);
		arVShZ.append(vz);
		arDShL.append(dLSh);
		arDShW.append(U(32));
		arDShH.append(dTShZn04);
		arNFlagShX.append(-1);
		arNFlagShY.append(1);
		arNFlagShZ.append(1);
		arNShColor.append(6);
		arSShMaterial.append("TENGEL");
		arNZoneIndex.append(4);
		arMapShCut.append(Map());
		arMapShCut1.append(Map());
		arMapShCut2.append(Map());
	}
}

///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///                                                                                 DETAILS ON RIGHT                                                                               ///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///
///-------------------------------------------------------------------------------------------------------------------------------------------------------///

Point3d ptRightTrimmingRafter = ptRight;

if( nDetailRight == 0 || nDetailRight == 1){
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
	arSBmCode.append("O-RAAMLAT");
	arSBmToStretchBottomLeft.append("B1;1;-1");
	arSBmToStretchTopRight.append("T1;1;-1");
	arMapBmCut.append(Map());
	
	ptRightTrimmingRafter = ptRight;

	if( bFlatTile ){
		ptBmOrg = ptRight;
		
		Map mapRightRGR;
		mapRightRGR.setPoint3d("ptOrigin", ptBmOrg + vx * U(115) + vz * dTShZn04);
		mapRightRGR.setVector3d("vx",vy);
		mapRightRGR.setVector3d("vy",-vx);
		mapRightRGR.setVector3d("vz",vz);
		mapRightRGR.setDouble("dDX",2*dHSponning);
		mapRightRGR.setDouble("dDY",U(500));
		mapRightRGR.setDouble("dDZ",U(500));
		mapRightRGR.setInt("nFlagX",0);
		mapRightRGR.setInt("nFlagY",-1);
		mapRightRGR.setInt("nFlagZ",1);
		
		arPtBmOrg.append(ptBmOrg);
		arVBmX.append(vy);
		arVBmY.append(-vx);
		arVBmZ.append(vz);
		arDBmL.append(dDefaultLength);
		arDBmW.append(U(145));
		arDBmH.append(U(15) + dTShZn04);
		arNFlagX.append(0);
		arNFlagY.append(-1);
		arNFlagZ.append(1);
		arSHsbId.append("R-RGR");
		arSBmCode.append("A-RAAMGOOTREGEL");
		arSBmToStretchBottomLeft.append("B1;1;0");
		arSBmToStretchTopRight.append("T1;1;0");
		arMapBmCut.append(mapRightRGR);		
	}


	if( nDetailRight == 1 ){	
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
		arSBmCode.append("O-VULSPOOR");
		arSBmToStretchBottomLeft.append("B1;1;");
		arSBmToStretchTopRight.append("T1;1;");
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
	arDShW.append(dAboveZn0 + dBelowZn0 + dDZn00);
	arDShH.append(dTSh);
	arNFlagShX.append(-1);
	arNFlagShY.append(-1);
	arNFlagShZ.append(1);
	arNShColor.append(86);
	arSShMaterial.append(sDefaultShMaterial);
	arNZoneIndex.append(-4);
	arMapShCut.append(Map());
	arMapShCut1.append(Map());
	arMapShCut2.append(Map());
	
	if( nDetailRight == 1 && !bFlatTile ){
		double dOriginalLSh = dHSponning + 2 * dTSh;
		double dLSh = dOriginalLSh;
		ptShOrg = ptRight + vy * .5 * dLSh;
		if( ptLathStopTop.length() > dEps ){
			dLSh = .5 * dOriginalLSh + abs(vy.dotProduct(ptLathStopTop - ptRight));
			ptShOrg += vy * vy.dotProduct(ptLathStopTop - ptShOrg);
		}
		if( ptLathStopBottom.length() > dEps ){
			dLSh += -.5 * dOriginalLSh + abs(vy.dotProduct(ptLathStopBottom - ptRight));
		}

		arPtShOrg.append(ptShOrg);
		arVShX.append(vy);
		arVShY.append(-vx);
		arVShZ.append(vz);
		arDShL.append(dLSh);
		arDShW.append(U(32));
		arDShH.append(dTShZn04);
		arNFlagShX.append(-1);
		arNFlagShY.append(-1);
		arNFlagShZ.append(1);
		arNShColor.append(6);
		arSShMaterial.append("TENGEL");
		arNZoneIndex.append(4);
		arMapShCut.append(Map());
		arMapShCut1.append(Map());
		arMapShCut2.append(Map());
	}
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

String arSBmCodeLooseProvide[] = {
	"O-RAAMLAT",
	"A-RAAMLAT",
	"O-RAAMKLOS",
	"A-RAAMKLOS",
	"O-RAAMAFTIMMERING",
	"A-RAAMAFTIMMERING",
	"L-KOPPELRAVELING"
};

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
	bm.setBeamCode(arSBmCode[i]);
	
	Body bd = bm.realBody();
	int nNrOfIntersectingElements = 0;
	for( int j=0;j<arBdIntersect.length();j++ ){
		Body bdEl = arBdIntersect[j];
		Element el = arElIntersect[j];
		if( arBmZSP.length() > 0 ){
			if( arSBmCodeLooseProvide.find(arSBmCode[i]) != -1 ){
				bm.setBeamCode("L"+bm.beamCode().right(bm.beamCode().length() - 1));
				bm.assignToElementFloorGroup(el, TRUE, 0, 'Z');
				break;
			}
		}
		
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

	double dDistLeft = vx.dotProduct(ptIntersect - (_Pt0 - vx * .5 * dWSponning));
	double dDistRight = vx.dotProduct(ptIntersect - (_Pt0 + vx * .5 * dWSponning));
	
	if( dDistLeft<0 ){
		if( !bRafterLeftSet ){
			dRafterLeft = dDistLeft;
			bmRafterLeft = bm;
			bRafterLeftSet = TRUE;
		}
		else{
			if( (dDistLeft-dRafterLeft) > dEps ){
				dRafterLeft = dDistLeft;
				bmRafterLeft = bm;
			}
		}
	}
	else if( dDistRight>0 ){
		if( !bRafterRightSet ){
			dRafterRight = dDistRight;
			bmRafterRight = bm;
			bRafterRightSet = TRUE;
		}
		else{
			if( (dRafterRight-dDistRight) > dEps ){
				dRafterRight = dDistRight;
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
	bmTrimmingRafter.setBeamCode("O-RAVEELSPOOR");
	
	if( i==0 ){
		Sheet shTrimmingBatten = shBattenLeft.dbCopy();
		shTrimmingBatten.transformBy(vx * vx.dotProduct(ptTrimmingRafter - shBattenLeft.ptCen()));
		_Map.setEntity("shTrimmingBattenLeft"+i, shTrimmingBatten);
	}
	
	_Map.setEntity("bmTrimmingRafterLeft"+i, bmTrimmingRafter);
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
	bmTrimmingRafter.setBeamCode("O-RAVEELSPOOR");
	
	if( i==0 ){
		Sheet shTrimmingBatten = shBattenRight.dbCopy();
		shTrimmingBatten.transformBy(vx * vx.dotProduct(ptTrimmingRafter - shBattenRight.ptCen()));
		_Map.setEntity("shTrimmingBattenRight"+i, shTrimmingBatten);
	}
		
	_Map.setEntity("bmTrimmingRafterRight"+i, bmTrimmingRafter);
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
		if( arBmZSP.find(bm) != -1 )continue;
//		if( !nCutEdgeRafters ){
//			if( arSHandleBmEdge.find(bm.handle()) != -1 ){
//				continue;
//			}
//		}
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
	double dWExtraRafter = bmLeft.dD(vx);
		
	int nAmountAfter = 1;
	for( int i=0;i<nNrOfExtraRaftersLeft;i++ ){
		Beam bmExtraRafter = bmLeft.dbCopy();
			
		if( dSpaceAvailable > dWExtraRafter ){
			bmExtraRafter.transformBy(vx*dWExtraRafter);
			bmLeft = bmExtraRafter;
			nAmountAfter++;
		}
		else{
			bmExtraRafter.transformBy(-vx*dWExtraRafter* nAmountAfter);
			nAmountAfter++;
		}
		dSpaceAvailable -= dWExtraRafter ;
		_Map.setEntity("bmExtraRafterLeft"+i, bmExtraRafter);
		bmExtraRafter.setBeamCode("O-RAVEELSPOOR");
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
		bmExtraRafter.setBeamCode("O-RAVEELSPOOR");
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
		if( abs(vyBm.length() - 1) > dEps ) continue;
		if( (vx+vy).dotProduct(vyBm) < 0 ){
			vyBm = -vyBm;
		}
				
		if( bm.vecX().isParallelTo(bmNew.vecX()) )continue;
		if( bm.vecX().isParallelTo(vz) )continue;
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
				
				if(bm.beamCode() == "ZSP" || bm.beamCode() == "O-KANTSPOOR" || bm.beamCode() == "KANTSPOOR"){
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
	if( (sHsbIdNewBm == "ETB" || sHsbIdNewBm == "ETT") && bmNew.beamCode() != "L-KOPPELRAVELING" ){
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
	
	if( !nCutEdgeRafters ){
		if( arBmZSP.find(bm) != -1 ){
			continue;
		}
	}
	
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
String arSShMaterialLooseProvide[] = {
	"PANLAT",
	sDefaultShMaterial
};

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
	int nShColor = arNShColor[i];
	String sMaterial = arSShMaterial[i];
	int nZoneIndex = arNZoneIndex[i];
	Map mapShCut = arMapShCut[i];
	Map mapShCut1 = arMapShCut1[i];
	Map mapShCut2 = arMapShCut2[i];

	sh.dbCreate( ptShOrg, vShX, vShY, vShZ, dShL, dShW, dShH, nFlagShX, nFlagShY, nFlagShZ );
	sh.setColor(nShColor);
	sh.setMaterial(sMaterial);
	
	Body bd = sh.realBody();
	int nNrOfIntersectingElements = 0;
	for( int j=0;j<arBdIntersect.length();j++ ){
		Body bdEl = arBdIntersect[j];
		Element el = arElIntersect[j];
		if( arBmZSP.length() > 0 ){
			if( arSShMaterialLooseProvide.find(sMaterial) != -1 ){
				sh.assignToElementFloorGroup(el, TRUE, nZoneIndex, 'Z');
				break;
			}			
		}
		
		if( bd.hasIntersection(bdEl) ){
			if( nDebugMode == 1 )reportNotice("\nAssigned to element: "+el.code()+el.number());
			sh.assignToElementGroup(el, TRUE, nZoneIndex, 'Z');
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
//                                                Cut sheeting update planeProfile zone 0
//----------------------------------------------------------------------------------------------------------------------------------

for( int i=0;i<arBdIntersect.length();i++ ){
	Body bdEl = arBdIntersect[i];
	Element el = arElIntersect[i];
	if( bdEl.hasIntersection(bdOpening) ){
		PlaneProfile pp = el.profNetto(0);
		PlaneProfile ppOpeningEdge(plOpeningEdge);
		ppOpeningEdge.intersectWith(pp);
		ppOpeningEdge.shrink(U(.1));
		
		PLine arPlOpeningEdge[] = ppOpeningEdge.allRings();
		if( arPlOpeningEdge.length() > 0 ){
			PLine plThisOpeningEdge = arPlOpeningEdge[0];
			
			pp.joinRing(plThisOpeningEdge, _kSubtract);

			el.setProfNetto(0,pp);
			_Map.appendPLine("plCut", plThisOpeningEdge, _kAbsolute);
			_Map.appendInt("nCutZone", 0);
			_Map.appendEntity("entCut", el);
		}
	}
}

int nNrOfCuts = 0;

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

double dDX = dWSponning + 2 * dTSh;
double dDY = dHSponning + 2 * (dTSh+U(28)) + U(30);
Point3d ptMidTiles = ptInsert + vy * .5 * U(30);// * (dTileTop - dTileBottom)/2;
Map mapBmCutZn04;
mapBmCutZn04.setPoint3d("ptOrigin",ptMidTiles);
mapBmCutZn04.setVector3d("vx",vx);
mapBmCutZn04.setVector3d("vy",vy);
mapBmCutZn04.setVector3d("vz",vz);
mapBmCutZn04.setDouble("dDX",dDX);
mapBmCutZn04.setDouble("dDY",dDY);// + dTileTop+dTileBottom);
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

Body bdCut(ptMidTiles,vx,vy,vz,dDX,dDY,U(500),0,0,0);
Point3d pt01 = ptMidTiles - vx * .5 * dDX + vy * .5 * dDY;
Point3d pt02 = ptMidTiles - vx * .5 * dDX - vy * .5 * dDY;
Point3d pt03 = ptMidTiles + vx * .5 * dDX - vy * .5 * dDY;
Point3d pt04 = ptMidTiles + vx * .5 * dDX + vy * .5 * dDY;
PLine plCut(pt01, pt02,pt03,pt04);
for( int i=0;i<arBdIntersect.length();i++ ){
	Body bdEl = arBdIntersect[i];
	Element el = arElIntersect[i];
	if( el.zone(4).dH() > 0 ){
		if( bdEl.hasIntersection(bdCut) ){
			PlaneProfile pp = el.profNetto(4);
			PlaneProfile ppCut(plCut);
			ppCut.intersectWith(pp);
			ppCut.shrink(U(.1));
			
			PLine arPlCut[] = ppCut.allRings();
			if( arPlCut.length() > 0 ){
				PLine plThisCut = arPlCut[0];
				
				pp.joinRing(plThisCut, _kSubtract);
				el.setProfNetto(4,pp);
				_Map.appendPLine("plCut", plThisCut, _kAbsolute);
				_Map.appendInt("nCutZone", 4);
				_Map.appendEntity("entCut", el);
			}
		}
	}
}

//tile lath
dDX = dWSponning + 2 * (dTSh + U(28));
if( bFlatTile ){
	dDX += 2 * U(115);
}
dDY = dHSponning + 2 * (dTSh + U(28));
Map mapBmCutZn05;
mapBmCutZn05.setPoint3d("ptOrigin",ptInsert);
mapBmCutZn05.setVector3d("vx",vx);
mapBmCutZn05.setVector3d("vy",vy);
mapBmCutZn05.setVector3d("vz",vz);
mapBmCutZn05.setDouble("dDX",dDX);
mapBmCutZn05.setDouble("dDY",dDY);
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

bdCut = Body(ptInsert,vx,vy,vz,dDX,dDY,U(500),0,0,0);
pt01 = ptInsert - vx * .5 * dDX + vy * .5 * dDY;
pt02 = ptInsert - vx * .5 * dDX - vy * .5 * dDY;
pt03 = ptInsert + vx * .5 * dDX - vy * .5 * dDY;
pt04 = ptInsert + vx * .5 * dDX + vy * .5 * dDY;
plCut = PLine(pt01, pt02,pt03,pt04);
for( int i=0;i<arBdIntersect.length();i++ ){
	Body bdEl = arBdIntersect[i];
	Element el = arElIntersect[i];
	if( el.zone(5).dH() > 0 ){
		if( bdEl.hasIntersection(bdCut) ){
			PlaneProfile pp = el.profNetto(5);
			PlaneProfile ppCut(plCut);
			ppCut.intersectWith(pp);
			ppCut.shrink(U(.1));
			
			PLine arPlCut[] = ppCut.allRings();
			if( arPlCut.length() > 0 ){
				PLine plThisCut = arPlCut[0];
				
				pp.joinRing(plThisCut, _kSubtract);
				el.setProfNetto(5,pp);
				_Map.appendPLine("plCut", plThisCut, _kAbsolute);
				_Map.appendInt("nCutZone", 5);
				_Map.appendEntity("entCut", el);
			}
		}
	}
}

/*
if( bFlatTile ){
	Map mapBmCutZn05a;
	mapBmCutZn05a.setPoint3d("ptOrigin",ptInsert + vz * vz.dotProduct((el0.ptOrg() + vz * (dDFront - U(10))) - ptInsert));
	mapBmCutZn05a.setVector3d("vx",vx);
	mapBmCutZn05a.setVector3d("vy",vy);
	mapBmCutZn05a.setVector3d("vz",vz);
	mapBmCutZn05a.setDouble("dDX",dWSponning + 2 * (dTSh + U(28)+ U(120)));
	mapBmCutZn05a.setDouble("dDY",dHSponning + 2 * (dTSh + U(28)));
	mapBmCutZn05a.setDouble("dDZ",U(500));
	mapBmCutZn05a.setInt("nFlagX", 0);
	mapBmCutZn05a.setInt("nFlagY", 0);
	mapBmCutZn05a.setInt("nFlagZ", 1);

	lstElements.setLength(0);
	lstGenBeams.setLength(0);
	lstPoints.setLength(0);
	lstPropInt.setLength(0);
	lstPropDouble.setLength(0);
	lstPropString.setLength(0);

	TslInst tslBmCutZn05a;
	tslBmCutZn05a.dbCreate(sTslName,vUcsX,vUcsY,arShZn05,lstElements,lstPoints,lstPropInt,lstPropDouble,lstPropString,_kModelSpace, mapBmCutZn05a);
	_Map.setEntity("tslBmCutZn05a", tslBmCutZn05a);
}
*/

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

dDX = dWSponning + 2 * dTSh;
dDY = dLBmC;
Map mapBmCutZn06;
mapBmCutZn06.setPoint3d("ptOrigin",ptBmCutZn06);
mapBmCutZn06.setVector3d("vx",vx);
mapBmCutZn06.setVector3d("vy",vy);
mapBmCutZn06.setVector3d("vz",vz);
mapBmCutZn06.setDouble("dDX",dDX);
mapBmCutZn06.setDouble("dDY",dDY);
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

bdCut = Body(ptBmCutZn06,vx,vy,vz,dDX,dDY,U(500),0,-1,0);
pt01 = ptBmCutZn06 - vx * .5 * dDX;
pt02 = ptBmCutZn06 - vx * .5 * dDX - vy * dDY;
pt03 = ptBmCutZn06 + vx * .5 * dDX - vy * dDY;
pt04 = ptBmCutZn06 + vx * .5 * dDX;
plCut = PLine(pt01, pt02,pt03,pt04);
for( int i=0;i<arBdIntersect.length();i++ ){
	Body bdEl = arBdIntersect[i];
	Element el = arElIntersect[i];
	if( el.zone(-1).dH() > 0 ){
		if( bdEl.hasIntersection(bdCut) ){
			PlaneProfile pp = el.profNetto(-1);
			PlaneProfile ppCut(plCut);
			ppCut.intersectWith(pp);
			ppCut.shrink(U(.1));
			
			PLine arPlCut[] = ppCut.allRings();
			if( arPlCut.length() > 0 ){
				PLine plThisCut = arPlCut[0];
				
				pp.joinRing(plThisCut, _kSubtract);
				el.setProfNetto(-1,pp);
				_Map.appendPLine("plCut", plThisCut, _kAbsolute);
				_Map.appendInt("nCutZone", -1);
				_Map.appendEntity("entCut", el);
			}
		}
	}
}


//sheet at top of element
dDX = dWSponning + 2 * (dTSh+U(28));
dDY = dHSponning + 2 * (dTSh+U(28));
Map mapBmCutZn01;
mapBmCutZn01.setPoint3d("ptOrigin",ptInsert);
mapBmCutZn01.setVector3d("vx",vx);
mapBmCutZn01.setVector3d("vy",vy);
mapBmCutZn01.setVector3d("vz",vz);
mapBmCutZn01.setDouble("dDX",dDX);
mapBmCutZn01.setDouble("dDY",dDY);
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

bdCut = Body(ptInsert,vx,vy,vz,dDX,dDY,U(500),0,0,0);
pt01 = ptInsert - vx * .5 * dDX + vy * .5 * dDY;
pt02 = ptInsert - vx * .5 * dDX - vy * .5 * dDY;
pt03 = ptInsert + vx * .5 * dDX - vy * .5 * dDY;
pt04 = ptInsert + vx * .5 * dDX + vy * .5 * dDY;
plCut = PLine(pt01, pt02,pt03,pt04);
for( int i=0;i<arBdIntersect.length();i++ ){
	Body bdEl = arBdIntersect[i];
	Element el = arElIntersect[i];
	if( el.zone(1).dH() > 0 ){
		if( bdEl.hasIntersection(bdCut) ){
			PlaneProfile pp = el.profNetto(1);
			PlaneProfile ppCut(plCut);
			ppCut.intersectWith(pp);
			ppCut.shrink(U(.1));
			
			PLine arPlCut[] = ppCut.allRings();
			if( arPlCut.length() > 0 ){
				PLine plThisCut = arPlCut[0];
				
				pp.joinRing(plThisCut, _kSubtract);
				el.setProfNetto(1,pp);
				_Map.appendPLine("plCut", plThisCut, _kAbsolute);
				_Map.appendInt("nCutZone", 1);
				_Map.appendEntity("entCut", el);
			}
		}
	}
}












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
