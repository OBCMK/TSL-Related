#Version 8
#BeginDescription
TSL voor het plaatsen van een schoorsteensparing
---------------------------------------------------------------------------------

Omschrijving:
---------------------
De tsl plaatst een schoorsteensparing. De afmetingen van de sparing zijn via de properties van de tsl te wijzigen. Daarnaast is de randafstand van de tengels, de randafstand van de onderhuid  en de breedte van de raveling te wijzigen.
De tsl past de betrokken elementen aan. Er wordt raveling (breedte variabel) geplaatst, de onderhuid, tengels en panlatten worden ter plaatse van de opening onderbroken.

Hoe te plaatsen:
--------------------------
Stap 1. Selecteer het basis element. Dit is het element waar het referentiepunt (linker bovenhoek) op geprojecteerd kan worden.
Stap 2. Selecteer het referentiepunt van de sparing. Dit is de linker bovenhoek.
Stap 3. Selecteer de betrokken elementen. Deze elementen moeten in 1 vlak liggen.
Stap 4. Controleer of de standaard ingestelde waarden in het 'Property Dialog...' voldoen; wijzig ze eventueel.








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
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
* Change:  First revision
* Revised: Anno Sportel 07.10.2009
* Change:  Store state in dwg
*
*/

int nDebugMode = 0;//1=Logging
if( nDebugMode == 1 )reportNotice("\n"+"\n---------------------------------------------------------------------------------------\n"+scriptName());

//Script uses mm.
Unit(1,"mm");
double dEps = U(0.01, "mm");

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                       Properties
PropDouble dWOpening(0,U(600),T("Breedte"));
PropDouble dHOpening(1,U(800),T("Hoogte"));

PropDouble dCutBackShZn4(2, U(5), T("Randafstand tengel"));
PropDouble dCutBackShZn6(3, U(5), T("Randafstand onderhuid"));


PropDouble dWidthTrimming(4, U(30), T("Breedte raveling"));

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                           Insert
if( _bOnInsert ){
	//do insert procedure only once.
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Selecteer het basiselement
	_Element.setLength(0);
	_Element.append(getElement(T("Selecteer het basis element")));
	
	//Select insertion point; upper left corner of opening
	_Pt0 = getPoint(T("Selecteer het referentiepunt.\nNOTE: Dit punt wordt automatisch op de bovenkant van de sporen geprojecteerd!"));
	
	//Select a set of elements
	PrEntity ssE(T("Selecteer de betrokken elementen (één of meerdere).\nNOTE: De elementen moeten wel naast elkaar liggen!"), Element());
	if( ssE.go() ){
		Element arSelectedElements[] = ssE.elementSet();
		for( int e=0;e<arSelectedElements.length();e++ ){
			Element selectedElement = arSelectedElements[e];
			if( !selectedElement.bIsKindOf(ERoofPlane()) && selectedElement != _Element[0]){
				_Element.append(selectedElement);
			}
		}
	
	}
	
	//Show dialog with default values
	showDialogOnce("_Default");
	
	//return to drawing; _bOnInsert == FALSE;
	return;
}

//Check if there is an element selected
if( _Element.length() == 0 ){eraseInstance(); return;}
Element el0 = _Element[0];

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                     Clear Map
if( nDebugMode == 1 )reportNotice("\n"+"Clear map");

String sPath = dwgFullName();
String sName = dwgName() + ".dwg";
sPath = sPath.left(sPath.find(sName,0));

_Map.readFromXmlFile( sPath + _ThisInst.handle()+".xml");

int nIndex = 0;
while( _Map.hasEntity("bm"+nIndex) ){
	Entity ent = _Map.getEntity("bm"+nIndex);
	ent.dbErase();
	_Map.removeAt("bm"+nIndex, TRUE);
	nIndex++;
}
nIndex = 0;
while( _Map.hasEntity("bmRest"+nIndex) ){
	Entity entOriginal = _Map.getEntity("bmOriginal"+nIndex);
	Beam bmOriginal = (Beam)entOriginal;
	Entity entRest = _Map.getEntity("bmRest"+nIndex);
	Beam bmRest = (Beam)entRest;
	
	if( !bmOriginal.bIsValid() || !bmRest.bIsValid() ){reportWarning("Een van de gesplitste balken is niet langer geldig!"); return;} 
	bmOriginal.dbJoin(bmRest);
	
	_Map.removeAt("bmRest"+nIndex, TRUE);
	_Map.removeAt("bmOriginal"+nIndex, TRUE);

	nIndex++;	
}
//_Map = Map();

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                    Global variables

if( nDebugMode == 1 )reportNotice("\n"+"Define global variables");

//Base element and point
Element elBase = el0;
Point3d ptBase = elBase.ptOrg();

double dBmH = elBase.zone(0).dH();
Beam arBmBase[] = elBase.beam();
for( int i=0;i<arBmBase.length();i++ ){
	Beam bm = arBmBase[i];
	if( bm.type() == _kDakCenterJoist ){
		dBmH = bm.dD(elBase.vecZ());
		ptBase = bm.ptCen() + elBase.vecZ() * 0.5 * dBmH;
		break;
	}
}
double dBmW = elBase.dBeamHeight();

//Define a usefull set of vectors
//use vectors of first element
Vector3d vx = elBase.vecX();
Vector3d vy = elBase.vecY();
Vector3d vz = elBase.vecZ();

//Debug information
vx.vis(ptBase, 1);
vy.vis(ptBase, 3);
vz.vis(ptBase, 150);

//Coordsys with _ZW and elBase.vecX();
Vector3d vxW = vx;
Vector3d vzW = _ZW;
Vector3d vyW = vzW.crossProduct(vxW);

//Debug information
vxW.vis(ptBase, 1);
vyW.vis(ptBase, 3);
vzW.vis(ptBase, 150);

//Angle to floor
double dAngle = vzW.angleTo(vz, vx);
//dH in vzW direction
double dHInVzWDirection = dBmH/cos(dAngle) + dWidthTrimming * tan(dAngle);

//Project referencepoint to element (front zone 0)
Line ln(_Pt0, _ZW);
_Pt0 = ln.intersect(Plane(ptBase, vz),0);

//Calculate insertion point based on reference point (insertion point is center of opening)
Point3d ptInsert = _Pt0 + 0.5 * (vx * dWOpening - vy * dHOpening);

if( nDebugMode == 1 )reportNotice("\n"+"Draw opening as pline");

//Draw PLine to show opening
Point3d ptBottomLeft = ptInsert - 0.5 * (vx * dWOpening + vy * dHOpening);
Point3d ptBottomRight = ptBottomLeft + vx * dWOpening;
Point3d ptTopRight = ptBottomRight + vy * dHOpening;
Point3d ptTopLeft = ptTopRight - vx * dWOpening;

//used to calculate the insertion points.
Point3d ptTop = (ptTopRight + ptTopLeft)/2;
Point3d ptBottom = (ptBottomRight + ptBottomLeft)/2;
Point3d ptLeft = (ptTopLeft + ptBottomLeft)/2;
Point3d ptRight = (ptTopRight + ptBottomRight)/2;

Display dp(3);
PLine plSquare(ptBottomLeft, ptBottomRight, ptTopRight, ptTopLeft);
plSquare.close();
PLine plCross1(ptBottomLeft, ptTopRight);
PLine plCross2(ptBottomRight, ptTopLeft);
dp.draw(plSquare);
dp.draw(plCross1);
dp.draw(plCross2);

//Body that represents opening
Body bdOpening(plSquare,vzW*dBmH/cos(dAngle),-1);
bdOpening.vis();

//find intersecting elements, fill array of beams and sheets

if( nDebugMode == 1 )reportNotice("\n"+"Find intersecting elements, fill array of beams and sheets");

Element arElIntersect[0];
Body arBdIntersect[0];

Beam arBm[0];
Sheet arSh[0];
for( int e=0;e<_Element.length();e++ ){
	Element elThis = _Element[e];
	
	Body bdEl(elThis.plEnvelope(), vz * elThis.zone(0).dH(), -1);
	bdEl.vis(e);
	if( bdEl.hasIntersection(bdOpening) ){
		arElIntersect.append(elThis);
		arBdIntersect.append(bdEl);
		
		//Assign tsl to this element
		assignToElementGroup(elThis, FALSE, 0, 'I');
		
		//Fill array of beams and sheets
		arBm.append(elThis.beam());
		arSh.append(elThis.sheet());
	}
}

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                 Define a couple of arrays to be able to create the beams in a for loop.

//Default length
double dDefaultLength = U(100);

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

//Apply beamcuts
int arNBmCut1[0];
BeamCut arBmCut1[0];
int arNBmCut2[0];
BeamCut arBmCut2[0];

//Array of beams to split
Beam arBmToSplit[0];

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                       Top
if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on top");

Point3d ptBmOrg = ptTop + vzW * dWidthTrimming * tan(dAngle);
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
	if( vz.dotProduct(ptBase - bm.ptCen()) > dBmH )continue;//Outside zone 0	
	Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
	Vector3d vNormalPlane(bm.vecD(vx));
	Plane pnBm(bm.ptCen(), vNormalPlane);
	Point3d ptIntersect = lnBm.intersect(pnBm, 0);
	if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
	if( (vx.dotProduct((ptLeft - vx * 1.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 1.5 * dBmW) - ptIntersect)) < 0 ){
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
		
BeamCut bmCutTopFront( ptTop, vx, vy, vz, U(3000), U(500), U(500), 0, 0, 1);
BeamCut bmCutTopBack( ptBmOrg - vzW * dHInVzWDirection, vx, vy, vz, U(3000), U(500), U(500), 0, 0, -1);

arPtBmOrg.append(ptBmOrg);
arVBmX.append(vxW);
arVBmY.append(vyW);
arVBmZ.append(vzW);
arDBmL.append(dDefaultLength);
arDBmW.append(dWidthTrimming);
arDBmH.append(dHInVzWDirection);
arNFlagX.append(0);
arNFlagY.append(1);
arNFlagZ.append(-1);
arBmToStretchTopLeft.append(bmLeft);
arBmToStretchBottomRight.append(bmRight);
arNBmCut1.append(TRUE);
arBmCut1.append(bmCutTopFront);
arNBmCut2.append(TRUE);
arBmCut2.append(bmCutTopBack);

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                    Bottom
if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on bottom");

ptBmOrg = ptBottom;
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
	if( vz.dotProduct(ptBase - bm.ptCen()) > dBmH )continue;//Outside zone 0	
	Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
	Vector3d vNormalPlane(bm.vecD(vx));
	Plane pnBm(bm.ptCen(), vNormalPlane);
	Point3d ptIntersect = lnBm.intersect(pnBm, 0);
	if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
	if( (vx.dotProduct((ptLeft - vx * 1.5 * dBmW) - ptIntersect) * vx.dotProduct((ptRight + vx * 1.5 * dBmW) - ptIntersect)) < 0 ){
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
		
BeamCut bmCutBottomFront( ptBottom, vx, vy, vz, U(3000), U(500), U(500), 0, 0, 1);
BeamCut bmCutBottomBack( ptBmOrg - vzW * (dHInVzWDirection - dWidthTrimming * tan(dAngle)), vx, vy, vz, U(3000), U(500), U(500), 0, 0, -1);

arPtBmOrg.append(ptBmOrg);
arVBmX.append(vxW);
arVBmY.append(vyW);
arVBmZ.append(vzW);
arDBmL.append(dDefaultLength);
arDBmW.append(dWidthTrimming);
arDBmH.append(dHInVzWDirection);
arNFlagX.append(0);
arNFlagY.append(-1);
arNFlagZ.append(-1);
arBmToStretchTopLeft.append(bmLeft);
arBmToStretchBottomRight.append(bmRight);
arNBmCut1.append(TRUE);
arBmCut1.append(bmCutBottomFront);
arNBmCut2.append(TRUE);
arBmCut2.append(bmCutBottomBack);

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                    Left
if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on left");

ptBmOrg = ptLeft;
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
arNBmCut1.append(FALSE);
arBmCut1.append(BeamCut());
arNBmCut2.append(FALSE);
arBmCut2.append(BeamCut());

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Right
if( nDebugMode == 1 )reportNotice("\n"+"Find parameters for beam on right");

ptBmOrg = ptRight;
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
arNBmCut1.append(FALSE);
arBmCut1.append(BeamCut());
arNBmCut2.append(FALSE);
arBmCut2.append(BeamCut());

//----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                               Create beams
Beam arBmNew[4];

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
	int nBmCut1 = arNBmCut1[i];
	BeamCut bmCut1 = arBmCut1[i];
	int nBmCut2 = arNBmCut2[i];
	BeamCut bmCut2 = arBmCut2[i];
	Beam bmL = arBmToStretchTopLeft[i];
	Beam bmR = arBmToStretchBottomRight[i];
	bm.dbCreate( ptBmOrg, vBmX, vBmY, vBmZ, dBmL, dBmW, dBmH, nFlagX, nFlagY, nFlagZ );
	arBmNew[i] = bm;
	//Add to map.
	_Map.setEntity("bm"+i,bm);
	//Stretch
	if( bmL.bIsValid() ){
		bm.stretchDynamicTo(bmL);
	}
	if( bmR.bIsValid() ){
		bm.stretchDynamicTo(bmR);
	}
	
	if( i == 2 || i == 3 ){
		bm.stretchDynamicTo(arBmNew[0]);
		bm.stretchDynamicTo(arBmNew[1]);
	}
	else{
		bm.setBeamCode("RAVELING");
	}

	//Add beam cuts
	if( nBmCut1 ){
		bm.addTool(bmCut1);
	}
	if( nBmCut2 ){
		bm.addTool(bmCut2);
	}
	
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
		_Map.setEntity("bmRest"+nNrOfBeamsSplitted, bmRest);
		_Map.setEntity("bmOriginal"+nNrOfBeamsSplitted, bm);
				
		if( vy.dotProduct(bm.ptCen() - bmRest.ptCen()) > 0 ){
			bm.stretchDynamicTo(arBmNew[0]);
			bmRest.stretchDynamicTo(arBmNew[1]);
		}
		else{
			bm.stretchDynamicTo(arBmNew[1]);
			bmRest.stretchDynamicTo(arBmNew[0]);
		}
		nNrOfBeamsSplitted++;
//	}		
}

//Cut sheeting
if( nDebugMode == 1 )reportNotice("\n"+"Cut sheets");

BeamCut bCutShFront( ptInsert - vy * 0.5 * dHOpening, vx, vy, vz, dWOpening, dHOpening + dCutBackShZn4, U(500), 0,1,0.9);
bCutShFront.addMeToGenBeamsIntersect(arSh);
Point3d ptShBack = ptInsert - vzW * dBmH/cos(dAngle) + vy * 0.5 * dHOpening;
BeamCut bCutShBack( ptShBack, vx, vy, vz, dWOpening, dHOpening + dCutBackShZn6, U(500), 0,-1,-0.9);
bCutShBack.addMeToGenBeamsIntersect(arSh);
Body b(bCutShBack.cuttingBody());b.vis(1);

PLine plShBack(vz);
plShBack.addVertex(ptShBack - vx * 0.5 * dWOpening);
plShBack.addVertex(ptShBack + vx * 0.5 * dWOpening);
plShBack.addVertex(ptShBack + vx * 0.5 * dWOpening - vy * (dHOpening + dCutBackShZn6));
plShBack.addVertex(ptShBack - vx * 0.5 * dWOpening - vy * (dHOpening + dCutBackShZn6));
plShBack.close();
for( int i=0;i<arElIntersect.length();i++ ){
	Element el = arElIntersect[i];
	PlaneProfile ppZn6 = el.profNetto(-1);
	int nRingAdded = ppZn6.joinRing(plShBack, TRUE);
	el.setProfNetto(-1, ppZn6);
}


if( nDebugMode == 1 )reportNotice("\n"+scriptName()+"\n---------------------------------------------------------------------------------------\n");

_Map.writeToXmlFile(sPath + _ThisInst.handle() + ".xml");




#End
#BeginThumbnail







#End
