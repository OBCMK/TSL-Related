#Version 7
#BeginDescription
OMSCHRIJVING
---------------------------
Deze tsl zal maatlijnen plaatsen naast een dakvlak, in ModelSpace.
Er zullen maatlijnen geplaatst worden voor:
-	Totaalmaat
	o	De totaalmaat van de elementen per dakvlak
-	Elementen
	o	Maat van de balklaag per element
-	Muurplaten
	o	Maat per muurplaat
-	Ankers
	o	Hart van de ankers en de koppen van de gecombineerde muurplaat.

PROPERTIES IN OPM
-------------------------------------
-	Maatvoeringsstijl (pulldown met Houttec 50, Houttec 70 (standaard) en Houttec 100)
-	Afstand tot legplan
-	Afstand tussen de maatlijnen



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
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
* Revised: Anno Sportel 23.05.2007 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 26.06.2007 (v1.1)
* Change:	Add options to show/hide dimlines
*			Change order of dimlines
*			Add distance between end wall plate and first/last anchor to anchor-dimline
*			Add text next to dimlines
*			Assign to floorgroup
*			Add dimlines to group "<House>/Maatvoering/<Floorgroup> and layer D0 (dimension 0)
*
* Revised: Anno Sportel 24.08.2007 (v1.2)
* Change:	Project points on one plane; Plane pnZW(el.ptOrg(), _ZW)
*
* Revised: Anno Sportel 27.08.2007 (v1.3)
* Change:	Implement insert
*
*/
Unit(1,"mm");

//Properties
String arSDimStyle[] = {"Houttec 50", "Houttec 70", "Houttec 100"};
PropString sDimStyle(0, arSDimStyle, T("DimStyle"), 1);

PropDouble dDistanceToElement(0, U(500), T("Afstand maatlijn tot elementen"));
PropDouble dDistanceBetweenDimLines(1, U(300), T("Afstand tussen maatlijnen"));

String arSYesNo[] = {T("Ja"),T("Nee")};
int arNYesNo[] = {_kYes, _kNo};
PropString sHideAnchors(1, arSYesNo, T("Maatlijn ankers verbergen"),1);
int bHideAnchors = arNYesNo[arSYesNo.find(sHideAnchors,1)];
PropString sHideWallPlates(2, arSYesNo, T("Maatlijn muurplaten verbergen"),1);
int bHideWallPlates = arNYesNo[arSYesNo.find(sHideWallPlates,1)];
PropString sHideElements(3, arSYesNo, T("Maatlijn elementen verbergen"),1);
int bHideElements = arNYesNo[arSYesNo.find(sHideElements,1)];
PropString sHideTotal(4, arSYesNo, T("Maatlijn totaalmaat verbergen"),1);
int bHideTotal = arNYesNo[arSYesNo.find(sHideTotal,1)];

double dOffsetTxt = U(100);
String sTxtAnchor = "Ankers";
String sTxtWallPlate = "Muurplaten";
String sTxtElement = "Elementen";
String sTxtTotal = "Totaalmaat";

if( _bOnInsert ){
	PrEntity ssE(T("Selecteer de betrokken elementen"), ElementRoof());
	if( ssE.go() ){
		_Element = ssE.elementSet();
	}
	
	Beam bm = getBeam(T("Selecteer één van de betrokken muurplaten"));
	_Pt0 = bm.ptCen();
	
	showDialogOnce(T("|_Default|"));
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Vector3d vxDim = vx;
Vector3d vyDim = _ZW.crossProduct(vxDim);
vyDim.normalize();
if( vy.dotProduct(vyDim)<0 ){
	vyDim = -vyDim;
	vxDim = -vxDim;
}

Line lnX(el.ptOrg(), vx);
Point3d arPtDimElement[0];
Point3d arPtDimTotal[0];
Point3d arPtDimWallPlate[0];
Point3d arPtDimAnchors[0];

Group grpEl = el.elementGroup();
Group grpFloor(grpEl.namePart(0)+"\\"+grpEl.namePart(1));

Group grpDim(grpEl.namePart(0)+"\\Maatvoering\\"+grpEl.namePart(1));
grpDim.addEntity(_ThisInst, TRUE, 0, 'D' );
//-----------------------------------------------------------------------------------------------
//                                      Elements
Plane pn(_Pt0, vyDim);
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Point3d arPtEl[0];
	
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];

		if( bm.vecX().isParallelTo(vxDim) )continue;

		Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		Point3d arPtBm[] = bm.realBody().allVertices();
		
		for( int j=0;j<arPtBm.length();j++ ){
			Point3d pt = arPtBm[j];
			
			Line ln(pt, bm.vecX());
			Point3d ptIntersect = ln.intersect(pn,0);
			if( (bm.vecX().dotProduct(ptIntersect - ptBmMin) * bm.vecX().dotProduct(ptIntersect - ptBmMax)) < 0 ){
				arPtEl.append(ptIntersect);
			}
		}
	}
	
	arPtEl = lnX.orderPoints(arPtEl);
	if( arPtEl.length() > 1 ){
		arPtDimElement.append(arPtEl[0]);
		arPtDimElement.append(arPtEl[arPtEl.length() - 1]);
	}
}

//-----------------------------------------------------------------------------------------------
//                                      Total length
arPtDimElement = lnX.orderPoints(arPtDimElement);
if( arPtDimElement.length() > 1 ){
	arPtDimTotal.append(arPtDimElement[0]);
	arPtDimTotal.append(arPtDimElement[arPtDimElement.length() - 1]);
}

//-----------------------------------------------------------------------------------------------
//                                      Wallplates
Entity arEnt[] = grpFloor.collectEntities(FALSE, Beam(), _kModelSpace);
Beam arBmMp[0];
String arSValidBmCodes[] = {
	"MP"
};
for( int i=0;i<arEnt.length();i++ ){
	Beam bm = (Beam)arEnt[i];
	if( bm.bIsValid() && (arSValidBmCodes.find(bm.beamCode()) != -1) ){
		if( abs(vz.dotProduct(bm.ptCen() - _Pt0)) < U(1) ){
			arBmMp.append(bm);
			arPtDimWallPlate.append(bm.ptRef() + bm.vecX() * bm.dLMin());
			arPtDimWallPlate.append(bm.ptRef() + bm.vecX() * bm.dLMax());
		}
	}
}

//-----------------------------------------------------------------------------------------------
//                                      Anchors
//Find start and end of wall plates
arPtDimWallPlate = lnX.orderPoints(arPtDimWallPlate);
if( arPtDimWallPlate.length() < 2 ){
	reportWarning(T("Geen muurplaat gevonden"));
	return;
}
Point3d ptMinMp = arPtDimWallPlate[0];
Point3d ptMaxMp = arPtDimWallPlate[arPtDimWallPlate.length() - 1];

arPtDimAnchors.append(ptMinMp);
arPtDimAnchors.append(ptMaxMp);
//Find F-Ankers
arEnt = grpFloor.collectEntities(FALSE, TslInst(), _kModelSpace);
TslInst arTsl[0];
for( int i=0;i<arEnt.length();i++ ){
	TslInst tsl = (TslInst)arEnt[i];
	if( tsl.bIsValid() && (abs(vz.dotProduct(tsl.ptOrg() - _Pt0)) < U(1)) ){
		arPtDimAnchors.append(tsl.ptOrg());
		arTsl.append(tsl);
	}
}

//-----------------------------------------------------------------------------------------------
//                                      Dimlines
Display dp(-1);
dp.dimStyle(sDimStyle);
int nIndex = 0;

Plane pnZW(el.ptOrg(), _ZW);
arPtDimAnchors = pnZW.projectPoints(arPtDimAnchors );
arPtDimWallPlate = pnZW.projectPoints(arPtDimWallPlate);
arPtDimElement = pnZW.projectPoints(arPtDimElement);
arPtDimTotal = pnZW.projectPoints(arPtDimTotal);

Point3d arPtDim[0];
arPtDim.append(arPtDimAnchors);
arPtDim.append(arPtDimWallPlate);
arPtDim.append(arPtDimElement);
arPtDim.append(arPtDimTotal);
arPtDim = lnX.orderPoints(arPtDim);
if( arPtDim.length() == 0 )return;
Point3d ptTxtOrg = arPtDim[0] - vxDim * dOffsetTxt + vyDim * vyDim.dotProduct(el.ptOrg() - arPtDim[0]);

arPtDimAnchors = lnX.orderPoints(arPtDimAnchors);
if( arPtDimAnchors.length() > 1 && bHideAnchors == _kNo ){	
	DimLine dimLineAnchors(el.ptOrg() - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines), vxDim, vyDim);
	Dim dimAnchors(dimLineAnchors, arPtDimAnchors, "<>", "<>", _kDimPar, _kDimNone);
	dimAnchors.setReadDirection(vxDim+vyDim);
	dp.draw(dimAnchors);
	Point3d ptTxt = ptTxtOrg - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines);
	dp.draw(sTxtAnchor, ptTxt, vxDim, vyDim, -1, 0);
	nIndex++;
}

arPtDimWallPlate = lnX.orderPoints(arPtDimWallPlate);
if( arPtDimWallPlate.length() > 1 && bHideWallPlates == _kNo ){
	DimLine dimLineWallPlate(el.ptOrg() - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines), vxDim, vyDim);
	Dim dimWallPlate(dimLineWallPlate, arPtDimWallPlate, "<>", "<>", _kDimPar, _kDimNone);
	dimWallPlate.setReadDirection(vxDim+vyDim);
	dp.draw(dimWallPlate);
	Point3d ptTxt = ptTxtOrg - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines);
	dp.draw(sTxtWallPlate, ptTxt, vxDim, vyDim, -1, 0);
	nIndex++;
}

arPtDimElement = lnX.orderPoints(arPtDimElement);
if( arPtDimElement.length() > 1 && bHideElements == _kNo ){
	DimLine dimLineElement(el.ptOrg() - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines), vxDim, vyDim);
	Dim dimElement(dimLineElement, arPtDimElement, "<>", "<>", _kDimPar, _kDimNone);
	dimElement.setReadDirection(vxDim+vyDim);
	dp.draw(dimElement);
	Point3d ptTxt = ptTxtOrg - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines);
	dp.draw(sTxtElement, ptTxt, vxDim, vyDim, -1, 0);
	nIndex++;
}

arPtDimTotal = lnX.orderPoints(arPtDimTotal);
if( arPtDimTotal.length() > 1 && bHideTotal == _kNo ){
	DimLine dimLineTotal(el.ptOrg() - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines), vxDim, vyDim);
	Dim dimTotal(dimLineTotal, arPtDimTotal, "<>", "<>", _kDimPar, _kDimNone);
	dimTotal.setReadDirection(vxDim+vyDim);
	dp.draw(dimTotal);
	Point3d ptTxt = ptTxtOrg - vyDim * (dDistanceToElement + nIndex * dDistanceBetweenDimLines);
	dp.draw(sTxtTotal, ptTxt, vxDim, vyDim, -1, 0);
	nIndex++;
}
#End
#BeginThumbnail




#End
