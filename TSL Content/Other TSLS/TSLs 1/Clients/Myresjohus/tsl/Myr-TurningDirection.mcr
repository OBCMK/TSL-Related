#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.07.2009  -  version 1.8






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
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
* date: 23.04.2008
* version 1.0: 	Pilot version
* version 1.1: 	Remove duplicates; add symbol for windows
* version 1.2: 	Assign to element layer 'Info 5'
* date: 03.09.2008
* version 1.3: 	Add Swing-angle
* date: 23.10.2008
* version 1.4: 	Add symbol for double door
* date: 24.10.2008
* version 1.5: 	Add opening handle as a readonly prop for sub element list
* date: 19.11.2008
* version 1.6: 	Fix double door solution
*				Implement turning direction and hangside comming from the revit link.
* date: 04.12.2008
* version 1.7: 	Add to layer T0 io I5
*				Store state in dwg
* date: 02.07.2009
* version 1.8: 	Draw in display representation
*
*/

PropDouble dSwingAngle(0, 15, T("Swing angle"));
dSwingAngle.setFormat(_kAngle);

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Display representation to draw the obejct in
PropString sDispRep(1, _ThisInst.dispRepNames(), T("|Draw in display representation|"));

double dMaximumSizeSingleDoor = U(1200);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssE(T("Select a set of openings"), OpeningSF());
	
	//Showdialog
	showDialog();
		
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			if( ent.bIsKindOf(OpeningSF()) ){
				OpeningSF op = (OpeningSF)ent;
				String sType = op.type().token(0).makeUpper();
				if( sType == "DOOR" || sType == "WINDOW"){
					_Entity.append(op);
				}
			}
		}
		reportMessage("\n"+_Entity.length()+" doors & windows selected.");
	}
}

String arSTurningDirection[] = {T("Outside"),T("Inside")};
String arSTurningDirectionFromLink[] = {"1", "-1"};
int arNTurningDirection[] = {1, -1};
PropString sTurningDirection(2, arSTurningDirection, T("Turning direction"));

String arSHangside[] = {T("Left"),T("Right")};
String arSHangsideFromLink[] = {"V", "H"};
PropString sHangside(3, arSHangside, T("Hangside"));

PropString sHandle(4, "", T("|Handle|"));
sHandle.setReadOnly(TRUE);

if( _bOnInsert ){
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	double dArPropDouble[0];
	String sArPropString[5];
	
	sArPropString[0] = sDimStyle; //00
	sArPropString[1] = sDispRep; //00
				
	Point3d arPt[0];
	GenBeam arGBm[0];
	Entity arEnt[0];

	for( int e=0;e<_Entity.length();e++ ){
		Entity ent  = _Entity[e];
		OpeningSF opSF = (OpeningSF)ent;
		
		String sTurningDirectionFromLink = opSF.type().token(1);
		sArPropString[2] = arSTurningDirection[arSTurningDirectionFromLink.find(sTurningDirectionFromLink,0)];//01
		
		String sHangsideFromLink =  opSF.type().token(2);
		sArPropString[3] = arSHangside[arSHangsideFromLink.find(sHangsideFromLink,0)];  //02
	
		String sOpeningHandle = opSF.handle();
		sArPropString[4] = sOpeningHandle; //03
	
		arEnt.setLength(0);
		arEnt.append(ent);
	
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, arGBm, arEnt, arPt, nArPropInt, dArPropDouble, sArPropString);
	}
	
	eraseInstance();
	return;
}

int nTurningDirection = arNTurningDirection[arSTurningDirection.find(sTurningDirection,0)];
int nHangside = arSHangside.find(sHangside,0);

if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(-1);
dp.dimStyle(sDimStyle);

Display dpDispRep(-1);
dpDispRep.dimStyle(sDimStyle);
dpDispRep.showInDispRep(sDispRep);

for( int e=0;e<_Entity.length();e++ ){
	Entity ent = _Entity[e];
	
	//Must be of type OpeningSF
	if( !ent.bIsKindOf(OpeningSF()) )continue;
	OpeningSF op = (OpeningSF)ent;

	//Get element of opening
	Element el = op.element();
		
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Opening start and end
	Line lnX(el.ptOrg(), vx);
	Point3d arPtOp[] = op.plShape().vertexPoints(TRUE);
	Point3d arPtOpX[] = lnX.orderPoints(arPtOp);
	if( arPtOpX.length() < 2){
		reportNotice("\nNot enough points found for opening: "+op.descrSF());
		continue;
	}
	Point3d arPtOpExtremes[] = {arPtOpX[0], arPtOpX[arPtOpX.length() - 1]};
	double dOpWidth = abs(vx.dotProduct(arPtOpX[0] - arPtOpX[arPtOpX.length() - 1]));
	
	//Origin point	
	_Pt0 = el.ptOrg() + vx * vx.dotProduct(arPtOpExtremes[0] - el.ptOrg());
	
	//Remove duplicates
	TslInst arTsl[] = el.tslInst();
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == _ThisInst.scriptName() ){
			Point3d ptTslOrg = tsl.ptOrg();
			if( (ptTslOrg - _Pt0).length() < U(5) ){
				tsl.dbErase();
			}
		}
	}
	
	//Assign to element
	assignToElementGroup(el, TRUE, 0, 'T');
	
	PLine plSymbol(vy);
	//Must be a door or a window
	String sType = op.type().token(0).makeUpper();
	if( sType == "DOOR" ){	
		Point3d ptSymbol = _Pt0;
		
		if( dOpWidth > dMaximumSizeSingleDoor ){
			if( nTurningDirection == -1 ){//inside
				ptSymbol -= vz * el.zone(0).dH();
				ptSymbol += vx * dOpWidth;
			}
			plSymbol.addVertex(ptSymbol);
			plSymbol.addVertex(ptSymbol + vz.rotateBy(90 - dSwingAngle, vy) * nTurningDirection * .5 * dOpWidth);
			plSymbol.addVertex(ptSymbol + vx * nTurningDirection * .5 * dOpWidth, .5 * dOpWidth, _kCCWise);
			plSymbol.addVertex(ptSymbol + vx * nTurningDirection * dOpWidth + vz.rotateBy(90 - dSwingAngle, -vy) * nTurningDirection * .5 * dOpWidth, .5 * dOpWidth, _kCCWise);
			plSymbol.addVertex(ptSymbol + vx * nTurningDirection * dOpWidth);
			
			plSymbol.close();
		}
		else{
			if( nTurningDirection == 1 ){//outside
				ptSymbol += vx * vx.dotProduct(arPtOpExtremes[nHangside] - ptSymbol);
			}
			else{//inside
				ptSymbol += vx * vx.dotProduct(arPtOpExtremes[arPtOpExtremes.length() - (1 + nHangside)] - _Pt0);
				ptSymbol -= vz * el.zone(0).dH();
			}
			plSymbol.addVertex(ptSymbol);
			
			if( nHangside == 1 ){//Right
				plSymbol.addVertex(ptSymbol + vz.rotateBy(90 - dSwingAngle, -vy) * nTurningDirection * dOpWidth);
				plSymbol.addVertex(ptSymbol - vx * nTurningDirection * dOpWidth, dOpWidth, _kCWise);
			}
			else{//Left
				plSymbol.addVertex(ptSymbol + vz.rotateBy(90 - dSwingAngle, vy) * nTurningDirection * dOpWidth);
				plSymbol.addVertex(ptSymbol + vx * nTurningDirection * dOpWidth, dOpWidth, _kCCWise);
			}
			plSymbol.close();
		}
	}
	else if( sType == "WINDOW" ){
		Point3d ptSymbol = _Pt0 - vz * .5 * el.zone(0).dH();

		plSymbol.addVertex(ptSymbol);
		plSymbol.addVertex(ptSymbol + vx * dOpWidth);
	}
	dp.draw(plSymbol);
	dpDispRep.draw(plSymbol);
}






#End
#BeginThumbnail






#End
