#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
10.03.2009  -  version 1.9










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* Date: 04.09.2008
* Version 1.0: initial version
* Date: 11.09.2008
* Version 1.1: Add 'rectangular with rounded ends' as hole type
* Date: 12.09.2008
* Version 1.2: Bug on body visualisation of rounded ends solved
* Version 1.3: assign to a floorgroup
* Date: 12.09.2008
* Version 1.4: Add toolpalette code
* date: 13.11.2008
* version 1.5: Store state in dwg, do not recalc on dwgIn
* date: 02.02.2009
* version 1.6: Change tool for rounded corners into a House
* version 1.7: Change tool for rounded corners into a FreeProfile
* date: 10.03.2009
* version 1.8: Only add freeprofile to intersecting beams
* version 1.9: Use envelopeBody io realBody && tsl cannot get a posnum
*
*/

//Script uses mm
Unit(1,"mm");

//Properties
PropDouble dDiam(0,U(70),T("|Diameter|"));
PropDouble dHoleWidth(1, U(100), T("|Hole width|"));

PropDouble dOffset(2, U(0), T("|Offset|"));

String arSSide[] = {T("|Front|"), T("|Center|"), T("|Back|")};
int arNSide[] = {1, 0, -1};
PropString sSide(0, arSSide, T("|Side|"),1);

String arSYesNo[] = {"Yes", "No"};
int arNYesNo[] = {_kYes, _kNo};
PropString sApplyDrilling(1, arSYesNo,"Apply drilling",1);

String arSHoleType[] = {T("|Round|"), T("|Rectangular|"), T("Rectangular with rounded ends|")};
PropString sHoleType(2, arSHoleType, T("Hole Type"),0);

PropDouble dRadiusCorners(3, U(5), T("|Radius rounded ends|"));

//Symbol size
double dSymbolSize = U(50);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	_Entity.append(getEntPLine("Select a poly line"));
	_Element.append(getElement("Select an element"));
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	return;
}

int nSide = arNSide[ arSSide.find(sSide,1) ];
int bApplyDrilling = arNYesNo[arSYesNo.find(sApplyDrilling,1)];
int nHoleType = arSHoleType.find(sHoleType,0);

//Check if there are 2 entities selected
if( _Entity.length()!=2 ){
	reportNotice(T("Element or PLine no longer valid. TSL is removed from drawing!"));
	eraseInstance();
	return;
}

//Get the pline out of the selected entities
PLine pLine;
EntPLine entPl;
for( int i=0;i<_Entity.length();i++ ){
	entPl = (EntPLine)_Entity[i];
	
	if( entPl.bIsKindOf(EntPLine()) ){
		pLine = entPl.getPLine();
		break;
	}
}

setDependencyOnEntity(entPl);

//Get the element
Element el = _Element[0];

//Usefull set of vectors
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

//Project pline to element
double dHZn0 = el.zone(0).dH();
Point3d ptEl( (el.ptOrg() - vz * ( 0.5 * dHZn0 - nSide * (0.5 * (dHZn0 - dDiam)) )) + vz * dOffset);
Point3d ptPl(pLine.ptStart());
Vector3d vTransformBy(vz * vz.dotProduct( ptEl - ptPl ));
entPl.transformBy(vTransformBy);

//Collect all beams
Beam arBm[] = el.beam();

//Points of pline
Point3d arPtPLine[] = pLine.vertexPoints(TRUE);

if( arPtPLine.length()==0 ){reportWarning("No points found in polyline"); return;}
Point3d ptPrev = arPtPLine[0];
_Pt0 = ptPrev;

Display dp(-1);
//Draw symbol
dp.draw(PLine(_Pt0 + vx * dSymbolSize, _Pt0 - vx * dSymbolSize));
dp.draw(PLine(_Pt0 + vy * dSymbolSize, _Pt0 - vy * dSymbolSize));
dp.draw(PLine(_Pt0 + vz * dSymbolSize, _Pt0 - vz * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vx, vy, 1.2, 2, _kDevice);

for( int i=1;i<arPtPLine.length();i++ ){
	Point3d ptThis = arPtPLine[i];
	
	Vector3d vxTool(ptThis - ptPrev);
	double dxTool = vxTool.length();
	vxTool.normalize();
	Vector3d vzTool = _ZW;
	Vector3d vyTool = vzTool.crossProduct(vxTool);
	
	if( nHoleType == 0 ){//Round
		Drill drill(ptPrev, ptThis, 0.5*dDiam);
		
		if( bApplyDrilling ){	
			int nNrOfBeamsChanged = drill.addMeToGenBeamsIntersect(arBm);
		}
		else{
			Body bdDrill = drill.cuttingBody();
			
			for( int i=0;i<arBm.length();i++ ){
				Beam bm = arBm[i];
				Body bdBm = bm.envelopeBody();
				if( bdBm.hasIntersection(bdDrill) ){
					int bIntersectionFound = bdBm.intersectWith(bdDrill);
					dp.draw(bdBm);
				}
			}
		}
	}
	else if( nHoleType == 1 ){//Rectangular
		BeamCut tool(ptThis, vxTool, vy, vz, dxTool, dHoleWidth, dDiam, -1, 0, 0);
		
		if( bApplyDrilling ){	
			int nNrOfBeamsChanged = tool.addMeToGenBeamsIntersect(arBm);
		}
		else{		
			Body bdTool = tool.cuttingBody();
			
			for( int i=0;i<arBm.length();i++ ){
				Beam bm = arBm[i];
				Body bdBm = bm.envelopeBody();
				if( bdBm.hasIntersection(bdTool) ){
					int bIntersectionFound = bdBm.intersectWith(bdTool);
					dp.draw(bdBm);
				}
			}
		}
	}
	else if( nHoleType == 2 ){//Rectangular with round ends
		//House tool(ptThis, vyTool, vzTool, vxTool, dHoleWidth, dDiam, dxTool, 0, 0, -1, _kFemaleSide, _kRound);
		
		PLine plTool(vxTool);
		plTool.addVertex(ptThis - vyTool * (.5 * dHoleWidth));
		plTool.addVertex(ptThis - vyTool * (.5 * dHoleWidth) - vzTool * (.5 * dDiam - dRadiusCorners));
		plTool.addVertex(ptThis - vyTool * (.5 * dHoleWidth - dRadiusCorners) - vzTool * (.5 * dDiam), dRadiusCorners, _kCCWise);
		plTool.addVertex(ptThis + vyTool * (.5 * dHoleWidth - dRadiusCorners) - vzTool * (.5 * dDiam));
		plTool.addVertex(ptThis + vyTool * (.5 * dHoleWidth) - vzTool * (.5 * dDiam - dRadiusCorners), dRadiusCorners, _kCCWise);
		plTool.addVertex(ptThis + vyTool * (.5 * dHoleWidth) + vzTool * (.5 * dDiam - dRadiusCorners));
		plTool.addVertex(ptThis + vyTool * (.5 * dHoleWidth - dRadiusCorners) + vzTool * (.5 * dDiam), dRadiusCorners, _kCCWise);
		plTool.addVertex(ptThis - vyTool * (.5 * dHoleWidth - dRadiusCorners) + vzTool * (.5 * dDiam));
		plTool.addVertex(ptThis - vyTool * (.5 * dHoleWidth) + vzTool * (.5 * dDiam - dRadiusCorners), dRadiusCorners, _kCCWise);
		plTool.close();
		plTool.vis();
		FreeProfile tool(plTool, ptThis);
		
		Body bdTool(plTool, vxTool * dxTool, -1);

		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			Body bdBm = bm.envelopeBody();
			if( bdBm.hasIntersection(bdTool) ){
				if( bApplyDrilling ){
					bm.addTool(tool);
				}
				else{
					dp.draw(bdBm);
				}
			}
		}
	}

	ptPrev = ptThis;
}

Group grpEl = el.elementGroup();
Group grpPl = grpEl.namePart(0)+"\\"+grpEl.namePart(1)+"\\holes";
grpPl.dbCreate();

grpPl.addEntity(entPl, FALSE);
assignToElementGroup(el, FALSE, 0,'T');
entPl.assignToElementGroup(el, FALSE, 0,'T');











#End
#BeginThumbnail










#End
