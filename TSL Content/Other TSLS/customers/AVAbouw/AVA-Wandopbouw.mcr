#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
Date: 01.02.2008 (v1.0)





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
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
* REVISION HISTORY
* ----------------
*
* created by: Anno Sportel (as@hsb-cad.com)
* date: 01.02.2008
* version 1.0: Initial version
*
*/


String arSZone09[0];
String arSZone08[0];
String arSZone07[0];
String arSZone06[0];
String arSZone00[0];
String arSZone10[0];
String arSZone01[0];
String arSZone02[0];
String arSZone03[0];
String arSZone04[0];
String arSZone05[0];

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

if (_bOnInsert) {
	Viewport vp = getViewport(T("Select a viewport.")); // select viewport
	_Viewport.append(vp);
	_Pt0 = getPoint(T("Select a point"));

	return;
}

//Check if viewport is selected
if (_Viewport.length()==0) return;
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
ElementWallSF elSF = (ElementWallSF)el;

//----------------------0---------------------------------------------------1--------------------------------------------------------------------2
arSZone09.append(el.zone(-4).material());		arSZone09.append("");											
arSZone08.append(el.zone(-3).material());		arSZone08.append("Gips, 12.5 mm");								
arSZone07.append(el.zone(-2).material());		arSZone07.append("11 mm OSB/3");								
arSZone06.append(el.zone(-1).material());		arSZone06.append("Dampremmende folie");						
arSZone00.append(
						el.dBeamHeight() + 
						" x " + el.dBeamWidth() + 
						" regelwerk; hoh " + 
						elSF.spacingBeam()
					);								arSZone00.append("Stijl en regelwerk 38x140 h.o.h. 400mm");		
arSZone10.append(el.zone(-5).material());		arSZone10.append("Isolatie Isover systeemrol 400/140mm");		
arSZone01.append(el.zone(1).material());		arSZone01.append("Polytex");									
arSZone02.append(el.zone(2).material());		arSZone02.append("Regels 50x50 (aquawood)");					
arSZone03.append(el.zone(3).material());		arSZone03.append("");											
arSZone04.append(el.zone(4).material());		arSZone04.append("");											
arSZone05.append(el.zone(5).material());		arSZone05.append("");	

//index of elementtype
String sSubType = el.subType();
int nSubType = sSubType.atoi();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

String arSDescription[0];
arSDescription.append(arSZone09[nSubType]);
arSDescription.append(arSZone08[nSubType]);
arSDescription.append(arSZone07[nSubType]);
arSDescription.append(arSZone06[nSubType]);
arSDescription.append(arSZone00[nSubType]);
arSDescription.append(arSZone10[nSubType]);
arSDescription.append(arSZone01[nSubType]);
arSDescription.append(arSZone02[nSubType]);
arSDescription.append(arSZone03[nSubType]);
arSDescription.append(arSZone04[nSubType]);
arSDescription.append(arSZone05[nSubType]);

int nLinesOfText = 0;
for( int i=0;i<arSDescription.length();i++ ){
	String s = arSDescription[i];
	if( s == "" )continue;
	if( nLinesOfText == 0 ){
		dp.draw("Wandopbouw (van binnen naar buiten):", _Pt0, _XW, _YW, 1, -1);
		
		nLinesOfText++;
	}
	nLinesOfText++;
	
	dp.draw("   -   "+s, _Pt0, _XW, _YW, 1, -(nLinesOfText + 2 * (nLinesOfText -1)));
}

String sNrDrawn = el.information().token(0);
String sNrMirrored = el.information().token(1);
if( sNrDrawn == "" ){
	sNrDrawn = "0";
}
if( sNrMirrored == "" ){
	sNrMirrored = "0";
}
dp.draw( "Aantal: "+sNrDrawn+"x getekend / "+sNrMirrored+"x gespiegeld", _Pt0, _XW, _YW, 1, -((nLinesOfText + 2 * (nLinesOfText -1)) + 6) );


#End
#BeginThumbnail


#End
