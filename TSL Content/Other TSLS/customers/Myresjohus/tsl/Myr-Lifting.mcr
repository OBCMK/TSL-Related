#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.09.2009  -  version 1.6










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.10.2006
* version 0.1: 	Pilot version
* date: 10.03.2008
* version 0.2: 	Project it to the angled top-plate
* version 0.3: 	Implement master tsl in insert of this one
*				Correct bug on drilling
*				Reposition lifting if attached to an angled topplate
* date: 08.07.2008
* version 0.4: 	Use envelopeBody(FALSE,TRUE) instead of realBody()
* date: 11-09-2008
* version 0.5:	Add density per zone
* date: 05.02.2009
* version 1.0:	Centroidpoint retreived from weight tsl
* version 1.1:	Store state in dwg
*				Opening >=1800 is also a valid area for a lifting rope
* date: 10.02.2009
* version 1.2:	Add lifting information to beam (subMap)
* date: 18.02.2009
* version 1.3:	Beamcode and grade added to lifting stud: If its not a module stud.
* date: 12.03.2009
* version 1.4:	Add a range to the possible T-Connection: U(10, "mm")
* date: 16.07.2009
* version 1.5:	Opening >= 2700 allow lifting in header
* date: 28.09.2009
* version 1.6:	Only set name and grade if beam is not part of a module or part of an internal wall
*
*/

String arBmInvalidBeamCodes[] = {
	"REPLACE THIS WITH A BEAMCODE THAT CANNOT HAVE A STRAP",
	"EXTEND THE LIST OF YOU LIKE"
};

String arSInternalWallCode[] = {
	"DA",
	"DB",
	"DC",
	"DD",
	"DE",
	"DF",
	"DG",
	"DH",
	"DK",
	"DL",
	"DM",
	"DN",
	"DO",
	"DP",
	"DQ",
	"DR",
	"DS",
	"DT",
	"DU",
	"DV",
	"DX",
	"DY",
	"DZ",
	"Add codes for inner walls here"
};

Unit (1,"mm");
double dEps = U(0.1);

PropDouble dOffSet(0, U(80), T("Offset drill"));
PropDouble dDiam(1, U(16), T("Diameter drill"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	showDialogOnce("_Default");
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "Myr-Lifting"; // name of the script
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
	
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements[0] = el;
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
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

if( _Element.length() == 0 ){eraseInstance(); return;}

Display dp(-1);
dp.textHeight(U(5));

ElementWallSF el = (ElementWallSF)_Element[0];
assignToElementGroup(el, TRUE, -5, 'I');

CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

GenBeam arGBm[] = el.genBeam();

int bWeightTslFound = FALSE;
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == "Myr-Weight" ){
		_Pt0 = tsl.ptOrg();
		bWeightTslFound = TRUE;
		break;
	}
}
if( !bWeightTslFound ){
	reportNotice(TN("|Please insert Myr-Weight first!|"));
	return;
}

LineSeg lnSeg = el.segmentMinMax();
double dElH = abs(vyEl.dotProduct(lnSeg.ptEnd() - lnSeg.ptStart()));

PLine plWall = el.plOutlineWall();
Plane pnEl( el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH(), el.vecZ() );
Point3d arPtEl[] = plWall.intersectPoints(pnEl);

Line lnElX(el.ptOrg(), vxEl);
arPtEl = lnElX.orderPoints(arPtEl);

if( arPtEl.length() == 0 )return;
Point3d ptMax = arPtEl[arPtEl.length() - 1];
Point3d ptMin = arPtEl[0];

Point3d ptLeft = ptMin + el.vecX() * 0.5 * el.vecX().dotProduct(_Pt0 - ptMin);
Point3d ptRight = ptMax + el.vecX() * 0.5 * el.vecX().dotProduct(_Pt0 - ptMax);

if( _PtG.length() != 2 ){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}
if( (Vector3d(_PtG[1] - _PtG[0])).length() < dEps ){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}

ptLeft.vis(2);
ptRight.vis(3);

//int arNBmType[] = {
//	_kStud,
//	_kSFStudLeft,
//	_kSFStudRight,
//	_kKingStud,
//	_kSFSupportingBeam
//};

//Body wall
Body bdWall(plWall, vyEl * dElH, 1);
//Openings
Opening arOp[] = el.opening();
//Cut out opening in bottom plates
for( int i=0;i<arOp.length();i++ ){
	OpeningSF op = (OpeningSF)arOp[i];
	
	//Collect points
	Point3d arPtOp[] = op.plShape().vertexPoints(TRUE);
	//Order points
	//X
	Point3d arPtOpX[] = lnElX.orderPoints(arPtOp);
	arPtOpX = lnElX.projectPoints(arPtOpX);
	
	//Size
	double dOpW = op.width();

	//>=2700 ?
	if( dOpW >= U(2700) ){
		
				
		continue;
	}

	//>=1800 ?
	if( dOpW >= U(1800) )continue;
	
	//Pick points left and right of opening
	Point3d ptFrom = arPtOpX[0];
	Point3d ptTo = arPtOpX[arPtOpX.length() -1];
	
	//Extract this opening from the wall
	Body bdOp(ptFrom, vxEl,vyEl,vzEl, dOpW, 3 * dElH, U(500), 1,0,0);
	bdWall.subPart(bdOp);
}

bdWall.vis(1);

int arNTypeTopPlate[] = {
	_kSFTopPlate,
	_kTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight
};

double dMinLeft;
double dMinRight;
int bMinSet = FALSE;
Beam bmMinLeft;
Beam bmMinRight;
Beam arBm[] = el.beam();
int bInHeaderLeft = FALSE;
int bInHeaderRight = FALSE;
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	int bmIsHeader = FALSE;
	if( bm.name() == "BigHeader" )
		bmIsHeader = TRUE;
	
	if( arBmInvalidBeamCodes.find(bm.name("beamcode").token(0)) != -1 )continue;
	
	if( !bmIsHeader ){
		if( !bm.vecX().isParallelTo(el.vecY()) || !bm.envelopeBody().hasIntersection(bdWall) )continue;
		
		Beam arBmTConnection[] = bm.filterBeamsTConnection(arBm, U(10), TRUE);
		int bHasTConnectionWithTopPlate = FALSE;
		
		Beam bmTP;
		for( int j=0;j<arBmTConnection.length();j++ ){
			Beam bmTP = arBmTConnection[j];
			
			if( arNTypeTopPlate.find(bmTP.type()) != -1 ){
				bHasTConnectionWithTopPlate = TRUE;
				break;
			}
		}
		
		if( !bHasTConnectionWithTopPlate )continue;
	}
	
	double dDistLeft = abs( el.vecX().dotProduct(bm.ptCen() - _PtG[0]) );
	double dDistRight = abs( el.vecX().dotProduct(bm.ptCen() - _PtG[1]) );
	
	if( !bMinSet ){
		bMinSet = TRUE;
		
		dMinLeft = dDistLeft;
		dMinRight = dDistRight;
		bmMinLeft = bm;
		bmMinRight = bm;
		bInHeaderLeft = bmIsHeader;
		bInHeaderRight = bmIsHeader;
	}
	else{
		if( (dMinLeft - dDistLeft) > dEps ){
			dMinLeft = dDistLeft;
			bmMinLeft = bm;
			bInHeaderLeft = bmIsHeader;
		}
		
		if( (dMinRight - dDistRight) > dEps ){
			dMinRight = dDistRight;
			bmMinRight = bm;
			bInHeaderRight = bmIsHeader;
		}
	}
}

Beam arBmStud[] = {bmMinLeft, bmMinRight};
int arBInHeader[] = {bInHeaderLeft, bInHeaderRight};

_PtG[0] = bmMinLeft.ptCen();
if( !bInHeaderLeft ){
	_PtG[0] = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMax();
	if( el.vecY().dotProduct(bmMinLeft.vecX()) < 0 ){
		_PtG[0] = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMin();
	}
}
_PtG[1] = bmMinRight.ptCen();
if( !bInHeaderRight ){
	_PtG[1] = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMax();
	if( el.vecY().dotProduct(bmMinRight.vecX()) < 0 ){
		_PtG[1] = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMin();
	}
}

_PtG[0].vis(1);
_PtG[1].vis(1);

double dStrapHeight = U(200);
double dStrapWidth = U(50);
double dStrapThickness = U(8);

int arNLiftingIndex[0];
for( int i=0;i<_PtG.length();i++ ){
//	Body bd(_PtG[i], el.vecY(), el.vecX(), el.vecZ(), dStrapHeight, dStrapWidth, dStrapThickness, 0.75, 0, 0);
//	Drill drill(_PtG[i] + el.vecY() * 0.75 * dStrapHeight + el.vecZ() * 0.5 * dStrapThickness,_PtG[i] + el.vecY() * 0.75 * dStrapHeight - el.vecZ() * 0.5 * dStrapThickness,0.25 * dStrapWidth);
//	bd.addTool(drill);
//	dp.draw(bd);
	
	Beam bm = arBmStud[i];
	int bmIsHeader = arBInHeader[i];
	if( !bmIsHeader ){
		String sCutNPAngleStud = bm.strCutP()+">";
		if( bm.vecX().dotProduct(el.vecY()) < 0 ){
			sCutNPAngleStud = bm.strCutN()+">";
		}
		String sAngleStud = sCutNPAngleStud.token(1,">");
		double dAngleStud = sAngleStud.atof();
		
		if( abs(dAngleStud) > dEps ){
			_PtG[i] -= el.vecY() * bm.dD(el.vecX()) * tan(abs(dAngleStud));
		}
		
		double dBmW = bm.dD(el.vecX());
	//	Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * 0.51 * dBmW, _PtG[i] - el.vecY() * dOffSet + el.vecX() * 0.51 * dBmW, 0.5 * dDiam);
		Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * dOffSet, _PtG[i] - el.vecY() * dOffSet + el.vecX() * dOffSet, 0.5 * dDiam);
		Body bdDrillStud = drillStud.cuttingBody();
		Point3d arPtStudCen[0];
		Point3d ptStudCen;
		Beam arBmVertical[0];
		Beam arBmNotVertical[0];
		for( int j=0;j<arBm.length();j++ ){
			Beam bm=arBm[j];
			//beam must be vertical
			if( !bm.vecX().isParallelTo(el.vecY()) ){
				arBmNotVertical.append(bm);
				continue;
			}
			else{
				arBmVertical.append(bm);
			}
			
			//Multiple studs next to each other... move lifting to center of connected studs
			if( bdDrillStud.hasIntersection(bm.envelopeBody()) ){
				ptStudCen += bm.ptCen();ptStudCen.vis(3);
				if( arPtStudCen.length() == 0 ){
					ptStudCen = bm.ptCen();
				}
				arPtStudCen.append(bm.ptCen());
			}
		}
		//..move lifting to center of connected studs, resize drill
		if( arPtStudCen.length() > 1 ){
			Point3d p = ptStudCen/arPtStudCen.length();
			p.vis();
			_PtG[i] += el.vecX() * el.vecX().dotProduct(ptStudCen/arPtStudCen.length() - _PtG[i]);
			drillStud = Drill( _PtG[i] - el.vecY() * dOffSet - el.vecX() * dOffSet, _PtG[i] - el.vecY() * dOffSet + el.vecX() * dOffSet, 0.5 * dDiam);
		}
		
		Body bdDrill = drillStud.cuttingBody();
		for( int j=0;j<arBmVertical.length();j++ ){
			if( arNLiftingIndex.find(j) != -1 )continue;
			
			Beam bmVertical = arBmVertical[j];
			Map mapBeam = bmVertical.subMap("Lifting");
			mapBeam.setInt("LiftingBeam", FALSE);
			if( bmVertical.envelopeBody().hasIntersection(bdDrill) ){
				//add tool
				bmVertical.addTool(drillStud);
				if( bmVertical.module() == "" && arSInternalWallCode.find(el.code()) == -1){
					bmVertical.setGrade("Regel Lyft");
					bmVertical.setBeamCode(";;;;;;;;;Regel Lyft;;;;");
				}
				//bmVertical.setColor(4);
				mapBeam.setInt("LiftingBeam", TRUE);
				arNLiftingIndex.append(j);
			}
			bmVertical.setSubMap("Lifting", mapBeam);	
		}
		//int nNrOfStudsDrilled = drillStud.addMeToGenBeamsIntersect(arBmVertical);
		//bm.addTool(drillStud);
		
		Drill drillLeft( _PtG[i] - el.vecX() * dOffSet- el.vecY() * U(185), _PtG[i] - el.vecX() * dOffSet + el.vecY() * U(185), 0.5 * dDiam);
		int nNrOfDrillsLeft = drillLeft.addMeToGenBeamsIntersect(arBmNotVertical);
		
		Drill drillRight( _PtG[i] + el.vecX() * dOffSet- el.vecY() * U(185), _PtG[i] + el.vecX() * dOffSet + el.vecY() * U(185), 0.5 * dDiam);
		int nNrOfDrillsRight = drillRight.addMeToGenBeamsIntersect(arBmNotVertical);
		
		PLine pl(el.vecZ());
		Point3d pt01 = _PtG[i] + (el.vecY() - el.vecX()) * dOffSet;
		Point3d pt02 = _PtG[i] - el.vecX() * dOffSet;
		Point3d pt03 = _PtG[i] + el.vecX() * dOffSet;
		Point3d pt04 = _PtG[i] + (el.vecY() + el.vecX()) * dOffSet;
		pl.addVertex(pt01);
		pl.addVertex(pt02);
		pl.addVertex(pt03, 1);
		pl.addVertex(pt04);
		pl.close(1);
		dp.draw(pl);
	}
	else{
		Drill drill(_PtG[i] + el.vecZ() * U(200), _PtG[i] - el.vecZ() * U(200), 0.5 * dDiam);
		bm.addTool(drill);
		
		PLine pl(el.vecZ());
		Point3d pt01 = _PtG[i] + el.vecY() * 3 * dOffSet - el.vecX() * dOffSet;
		Point3d pt02 = _PtG[i];
		Point3d pt03 = _PtG[i] + el.vecY() * 3 * dOffSet + el.vecX() * dOffSet;
		pl.addVertex(pt01);
		pl.addVertex(pt02);
		pl.addVertex(pt03);
		pl.close(1);
		dp.draw(pl);
	}
}











#End
#BeginThumbnail











#End
