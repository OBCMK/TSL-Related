#Version 8
#BeginDescription
Last modified by: Anno Sportel (annosportel@itwindustry.nl)
24.09.2009  -  version 1.9



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.09.2008
* version 1.0:	Pilot version
* date: 30.09.2008
* version 1.1:	Nailines always from bottom to top
*				Distance to top-, bottomplate and t-connections is adjusted
* date: 07.10.2008
* version 1.2:	Bugfix after internal testing
* date: 08.10.2008
* version 1.3:	Create work around for bugfix done in hsb2009 -> realBody of new created beam only available after execution of tsl.
* date: 09.10.2008
* version 1.4: MakeUpper is not usable in-line for older (<12.6) hsb versions
* version 1.5: BeamHalfLineIntersect is not usable in-line for older (<13) hsb versions
* date: 26.03.2009
* version 1.6: Ignore jacks with intersection with header
* date: 02.09.2009
* version 1.7: Use function filterBeamsHalfLineIntersectSort, was not available in previous version of hsb
* date: 21.09.2009
* version 1.8: Jacks with intersection with header are converted to dummy beams and used as beams to nail on. After that they are removed
* date: 24.09.2009
* version 1.9: Jacks with intersection with header are no longer removed; they are needed for the VDM-FrameNailing
*
*/

double dEps(Unit(1,"mm"));

int arNZone[] = {-1, 1};					
double arDShrinkDistBeam[] = {U(11), U(11)};
double arDShrinkDistSheet[] = {U(7), U(7)};
int arNAllowMerge[] = {TRUE, FALSE};
double arDShrinkDistNailLine[] = {U(0), U(0)};
int arNColorIndex[] = {4, 4};
double arDSpacing[] = {U(150), U(150)};

double dMinLengthOfNailLine = U(150);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	//showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "VDM-ElemNail"; // name of the script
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

//Check if there is a valid element selected.
if( _Element.length()==0 ){
	eraseInstance();
	return;
}

//Get element
Element el = _Element[0];
ElementWallSF elSF = (ElementWallSF)el;

//Create coordsys
CoordSys csEl = elSF.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//Set origin point
_Pt0 = csEl.ptOrg();

//Display
Display dp(-1);

//Collect beams used for nailing
Beam arAllBeams[] = el.beam();
//Beam arBm[] = NailLine().removeGenBeamsWithNoNailingBeamCode(arAllBeams);
Beam arBmToNail[0];

Beam arBmJackOverOpening[0];
Beam arBmHeader[0];
Body bdHeader;
for( int i=0;i<arAllBeams.length();i++ ){
	Beam bm = arAllBeams[i];
	
	if( bm.type() == _kSFJackOverOpening ){
		arBmJackOverOpening.append(bm);
		continue;
	}
	
	if( bm.name("beamCode").token(0) == "L" ){
		arBmHeader.append(bm);
		bdHeader.addPart(bm.envelopeBody());
		continue;
	}
	
	String sNoNailCode = bm.name("beamCode").token(8);
	sNoNailCode.makeUpper();
	if( sNoNailCode == "NO" )continue;
	
	arBmToNail.append(bm);
}

Beam arBmDummy[0];
if( arBmJackOverOpening.length() == 0 ){
	for( int i=0;i<arBmHeader.length();i++ ){
		Beam bmHeader = arBmHeader[i];
		double dTransform = .5*(bmHeader.dD(vy) - el.dBeamHeight());
		
		Beam bmCopy = bmHeader.dbCopy();
		bmCopy.assignToElementGroup(el, TRUE, 0, 'Z');
		bmCopy.setD(vy, el.dBeamHeight());
		bmCopy.transformBy(-vy*dTransform);
		bmCopy.setBeamCode("DUMMY");
		bmCopy.setType(_kDummyBeam);
		bmCopy.setColor(1);
		arBmToNail.append(bmCopy);
		arBmDummy.append(bmCopy);
	}
}

for( int i=0;i<arBmJackOverOpening.length();i++ ){
	Beam bmJack = arBmJackOverOpening[i];
	Body bdJack = bmJack.envelopeBody();
	bdJack.vis(i);
	bdHeader.vis(1);
	if( bdJack.hasIntersection(bdHeader) ){
		int nBdJackChanged = bdJack.intersectWith(bdHeader);
		double dVolume = bdJack.volume();
		
		arBmToNail.append(bmJack);
		continue;
	}
	
	Beam bmCopy = bmJack.dbCopy();
	bmCopy.assignToElementGroup(el, TRUE, 0, 'Z');
	bmCopy.setBeamCode("DUMMY");
	bmCopy.setType(_kDummyBeam);
	bmCopy.setColor(1);

	Beam arBmIntersect[] = Beam().filterBeamsHalfLineIntersectSort(arBmToNail, bmCopy.ptCen(), vy);
	if( arBmIntersect.length() == 0 )continue;
	bmCopy.stretchDynamicTo(arBmIntersect[0]);
	arBmToNail.append(bmCopy);
	arBmDummy.append(bmCopy);
}

//LineSeg used during development
LineSeg lnSegMinMax = elSF.segmentMinMax();
dp.draw(lnSegMinMax);

// remove all nailing lines of nZone with color nColorIndex
for( int i=0;i<arNZone.length();i++ ){
	//Zone
	int nZone = arNZone[i];
	//Sheets
	Sheet arSh[] = el.sheet(nZone);	
	//Color
	int nColorIndex = arNColorIndex[i];
	
	//remove old naillines
	NailLine nlOld[] = el.nailLine(nZone);
	for( int n=0; n<nlOld.length(); n++ ){
		NailLine nl = nlOld[n];
		if( nl.color() == nColorIndex ){
			nl.dbErase();
		}
	}
	
	//Side of zone
	int nSide = 1;
	if (nZone<0) nSide = -1;
	
	// get coordSys of the back of zone 1 or -1, the surface of the beams
	CoordSys csBeam = el.zone(nSide).coordSys();
	// get the coordSys of the back of the zone to nail
	CoordSys csSheet = el.zone(nZone).coordSys();
	
	//Plane beam
	Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
	double dTolDistPlaneBeam = U(3);
	double dShrinkDistBeam = arDShrinkDistBeam[i];

	//Plane sheet
	Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
	double dTolDistPlaneSheet = U(3);
	double dShrinkDistSheet = arDShrinkDistSheet[i];
	
	//Allow merge
	int bAllowSheetsToMerge = arNAllowMerge[i];
	
	//Shrink naillines
	double dShrinkDistNailLine = arDShrinkDistNailLine[i];
	
	double dSpacing = arDSpacing[i];
	
	// calculate the nailing lines
	LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
		arBmToNail, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);

	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
		
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
		
		// make ElemNail tool to be used in the construction of a nailing line
		int nToolingIndex = 0;
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		NailLine nl; nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
	}	
}

for( int i=0;i<arBmDummy.length();i++ ){
	Beam bmDummy = arBmDummy[i];
	bmDummy.dbErase();
}

eraseInstance();




#End
#BeginThumbnail









#End
