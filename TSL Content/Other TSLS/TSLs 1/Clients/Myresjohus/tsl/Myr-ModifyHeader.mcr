#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
19.02.2009  -  version 1.3








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
* date: 18.11.2008
* version 1.0: 	Pilot version
* date: 21.11.2008
* version 1.1: 	Disable dialogbox on insert
*				Solve bug on lower windows
* date: 27.11.2008
* version 1.2: 	Remove white-spaces from start & end of beamCode
* version 1.3: 	Add Cross to show the beams on the back
*
*/

//Script uses mm
double dEps = U(.1,"mm");

int nLog = 0;

double dSymbolSize = U(50);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	//if (_kExecuteKey=="")
	//showDialog();	
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more openings|"), OpeningSF());
	if (ssE.go()) {
		Entity arSelectedOpenings[] = ssE.set();

		//insertion point
		String strScriptName = "Myr-ModifyHeader"; // name of the script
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
		
		for( int i=0;i<arSelectedOpenings.length();i++ ){
			OpeningSF opSF = (OpeningSF)arSelectedOpenings[i];
			if( !opSF.bIsValid() ){
				continue;
			}
			lstEntities[0] = opSF;
			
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

String sTriggerDeleteHeader = T("Delete header");
addRecalcTrigger(_kContext, sTriggerDeleteHeader );

//Check if there is a valid opening present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected opening
OpeningSF op = (OpeningSF)_Entity[0];
if( !op.bIsValid() ){
	eraseInstance();
	return;
}

Element el = op.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

assignToElementGroup(el, TRUE, 0, 'T');

//Opening shape
PLine plOp = op.plShape();
Point3d arPtOp[] = plOp.vertexPoints(TRUE);

//CoordSys of element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Lines used for ordering points
Line lnX(csEl.ptOrg(), vxEl);
Line lnY(csEl.ptOrg(), vyEl);
Point3d arPtOpX[] = lnX.orderPoints(arPtOp);
Point3d arPtOpY[] = lnY.orderPoints(arPtOp);
//Ordered points should be at least 2 per array
if( arPtOpX.length() < 2 || arPtOpY.length() < 2 ){
	eraseInstance();
	return;
}
Point3d ptOpCen = .5 * (arPtOpX[0] + arPtOpX[arPtOpX.length() - 1]);
ptOpCen += vyEl * vyEl.dotProduct((.5 * (arPtOpY[0] + arPtOpY[arPtOpY.length() - 1])) - ptOpCen);
ptOpCen += vzEl * vzEl.dotProduct((el.ptOrg() - vzEl * .5 * el.zone(0).dH()) - ptOpCen);
//Centre of opening
_Pt0 = ptOpCen;

//Check if this isn't a duplicate one
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.handle() == _ThisInst.handle() )continue;
	
	Point3d ptTslOrg = tsl.ptOrg();
	if( (ptTslOrg - _Pt0).length() < U(1) ){
		//Duplicate found.. erase that one
		tsl.dbErase();
	}
}	

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxEl * dSymbolSize, _Pt0 - vxEl * dSymbolSize));
dp.draw(PLine(_Pt0 + vyEl * dSymbolSize, _Pt0 - vyEl * dSymbolSize));
dp.draw(PLine(_Pt0 + vzEl * dSymbolSize, _Pt0 - vzEl * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxEl, vyEl, 1.2, 2, _kDevice);

//All beams
Beam arBm[] = el.beam();
Beam arBmNoHeader[0];
//Find the headers for this opening
Beam arBmHeader[0];
arBmNoHeader.append(arBm);
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	String sBmCode = bm.name("beamCode").token(0);
	sBmCode = sBmCode.trimLeft();
	sBmCode = sBmCode.trimRight();
	if( nLog == 1){
		reportNotice("\n"+sBmCode);
	}
	if( sBmCode == "HB" ){
		Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		if( (vxEl.dotProduct(ptBmMin - _Pt0) * vxEl.dotProduct(ptBmMax - _Pt0)) < 0 ){
			arBmHeader.append(bm);
			arBmNoHeader = bm.filterGenBeamsNotThis(arBmNoHeader); 
		}
	}	
}

//Script stops executing here if write isn't enabled yet
if( _bOnWriteEnabled && (_kExecuteKey==sTriggerDeleteHeader || arBmHeader.length() == 0) ){
	for( int i=0;i<arBmHeader.length();i++ ){
		Beam bmHeader = arBmHeader[i];
		bmHeader.dbErase();
	}
	//reportMessage(TN("|TSL removed|"));
	eraseInstance();
	return;
}

Beam arBmHorizontal[] = vyEl.filterBeamsPerpendicular(arBmNoHeader);
Beam arBmVertical[] = vxEl.filterBeamsPerpendicular(arBmNoHeader);


//insertion Distribution TSL
String strScriptName = "Myr-Cross"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Entity lstEntities[0];

Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

//Modify header
Point3d ptElementCenter = el.ptOrg() - vzEl * .5 * el.zone(0).dH();
for( int i=0;i<arBmHeader.length();i++ ){
	Beam bmHeader = arBmHeader[i];
	
	//Check if header is on arrow side or not
	Point3d ptHeader = bmHeader.ptCen();
	int nSide = 1; //Arrow side
	if( vzEl.dotProduct(ptHeader - ptElementCenter) < 0 ){
		nSide = -1; //Back
		
		//Addcross for header
		lstBeams.setLength(0);
		lstBeams.append(bmHeader);
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString);
		
	}
	
	//Transform header
	Beam arBmTop[] = Beam().filterBeamsHalfLineIntersectSort(arBmHorizontal, ptHeader, vyEl);
	if( arBmTop.length() == 0 )continue;
	Beam bmTop = arBmTop[0];
	Line lnElY(ptHeader, vyEl);
	Point3d ptTop = lnElY.intersect( Plane(bmTop.ptCen(), bmTop.vecD(vyEl)), -.5 * (bmTop.dD(bmTop.vecD(vyEl)) + bmHeader.dD(vyEl)) );
	bmHeader.transformBy(vyEl * vyEl.dotProduct(ptTop - ptHeader));
	
	//Apply beamcut
	double dDHeaderZ = bmHeader.dD(vzEl);
	double dDHeaderY = bmHeader.dD(vyEl);
	Point3d ptBmCut = ptTop - vzEl * nSide * .5 * dDHeaderZ - vyEl * .5 * dDHeaderY;
	BeamCut bmCutHeader(ptBmCut, vxEl, vyEl, vzEl, bmHeader.solidLength(), 2 * dDHeaderY, 2 * dDHeaderZ, 0, 1, nSide);
	int nNrOfBeamsChanged = bmCutHeader.addMeToGenBeamsIntersect(arBmVertical);
}










#End
#BeginThumbnail










#End
