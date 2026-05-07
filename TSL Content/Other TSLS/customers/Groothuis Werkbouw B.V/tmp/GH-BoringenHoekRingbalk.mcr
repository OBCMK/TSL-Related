#Version 7
#BeginDescription
OMSCHRIJVING
---------------------------
De tsl creëert een 8-tal boorgaten op de hoek van de ringbalk. De afmetingen en posities van deze boorgaten is van te voren vast gelegd en kan niet via het "Properties dialog" van de TSL gewijzigd worden. Wel zijn de hart-op-hart maten, de afstand tot de rand en de diamater van de boorgaten "readonly" te zien in het "Properties dialog".

EIGENSCHAPPEN IN OPM
--------------------------------------------
 - Geen

PROCEDURE VOOR HET INVOEGEN VAN DE TSL
------------------------------------------------------------------------------------
De gebruiker selecteert de 2 ringbalken die geboord moeten worden.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 1
#KeyWords Drill, Beam
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 051108
* Change:  First revision
*
*/


//Script uses mm
Unit(1,"mm");
double dEps = U(0.01);

Display dp(-1);

//------------------------------------------------------------------------------------------------------------------------------
//                                                                     Properties in OPM

PropDouble dCorner(0, U(250), T("Afstand tot hoek ringbalk"));
dCorner.setReadOnly(TRUE);
PropDouble dCenterSpacingHor(1, U(125), T("H.o.h. afstand (horizontaal)"));
dCenterSpacingHor.setReadOnly(TRUE);
PropDouble dBottom(2, U(50), T("Afstand vanaf onderkant ringbalk"));
dBottom.setReadOnly(TRUE);
PropDouble dCenterSpacingVer(3, U(100), T("H.o.h. afstand (verticaal)"));
dCenterSpacingVer.setReadOnly(TRUE);
PropDouble dDrillDiameter(4, U(18), T("Diameter boorgaten"));
dDrillDiameter.setReadOnly(TRUE);

//------------------------------------------------------------------------------------------------------------------------------
//                                                                            Insert


if( _bOnInsert ){
	while( _Beam.length() != 2 ){
		PrEntity ssE(T("Selecteer de 2 ringbalken"), Beam());
	
		if( ssE.go() ){
			_Beam.append(ssE.beamSet());
			
			if( _Beam.length() != 2 ){
				_Beam.setLength(0);
				reportMessage(T("\nEr moeten 2 balken geselecteerd worden!"));
			}
		}
	}
}


//------------------------------------------------------------------------------------------------------------------------------
//                                                                Find bottom of corner: _Pt0

if( _Beam.length() != 2 ){eraseInstance(); return;}

Beam bm1 = _Beam[0];
Beam bm2 = _Beam[1];

if( !bm1.vecX().isPerpendicularTo(bm2.vecX()) ){
	reportError(T("\nGeen intersectiepunt gevonden. \nBalken staan niet haaks op elkaar!"));
}

Line ln1(bm1.ptCen(), bm1.vecX());
_Pt0 = ln1.intersect(Plane(bm2.ptCen(), bm2.vecD(bm1.vecX())),0);

Vector3d vXBm1(_Pt0 - bm1.ptCen());
vXBm1.normalize();
Vector3d vXBm2(_Pt0 - bm2.ptCen());
vXBm2.normalize();
Vector3d vZ = bm1.vecD(_ZW);
_Pt0 = _Pt0 + 0.5 * (vXBm1 * bm2.dD(vXBm1) + vXBm2 * bm1.dD(vXBm2) - vZ * bm1.dD(vZ));

if( abs(vZ.dotProduct(bm1.ptCen() - bm2.ptCen())) > dEps ){
	reportError(T("\nTSL kan niet uitgevoerd worden! \nDe balken liggen niet in hetzelfde vlak!"));
}


//------------------------------------------------------------------------------------------------------------------------------
//                                                                Drill beams

_PtG.setLength(0);

Point3d pt11 = _Pt0 - vXBm1 * dCorner + vZ * dBottom;
Point3d pt12 = pt11 + vZ * dCenterSpacingVer;
Point3d pt13 = pt11 - vXBm1 * dCenterSpacingHor;
Point3d pt14 = pt13 + vZ * dCenterSpacingVer;

Point3d pt21 = _Pt0 - vXBm2 * dCorner + vZ * dBottom;
Point3d pt22 = pt21 + vZ * dCenterSpacingVer;
Point3d pt23 = pt21 - vXBm2 * dCenterSpacingHor;
Point3d pt24 = pt23 + vZ * dCenterSpacingVer;

pt11.vis(10);
pt12.vis(20);
pt13.vis(30);
pt14.vis(40);

pt21.vis(60);
pt22.vis(70);
pt23.vis(80);
pt24.vis(90);

_PtG.append(pt11);
_PtG.append(pt12);
_PtG.append(pt13);
_PtG.append(pt14);

_PtG.append(pt21);
_PtG.append(pt22);
_PtG.append(pt23);
_PtG.append(pt24);

int n = _PtG.length();

double dDrillDepth = bm1.dD(vXBm2);

for( int i=0;i<_PtG.length();i++ ){
	Point3d ptFrom = _PtG[i];
	Point3d ptTo;
	if( i<4 ){
		ptTo = ptFrom - vXBm2 * dDrillDepth;
		Drill drill(ptFrom, ptTo, 0.5*dDrillDiameter);
		bm1.addTool(drill);
	}
	else{
		ptTo = ptFrom - vXBm1 * dDrillDepth;
		Drill drill(ptFrom, ptTo, 0.5*dDrillDiameter);
		bm2.addTool(drill);
	}
}




#End
#BeginThumbnail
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
'[VBB@#__V0``
`



#End
