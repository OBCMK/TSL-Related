#Version 7
#BeginDescription
Deze TSL beschikt in eerste instantie over de functionaliteit om een dwg in te laden in een elementtekening. Hierbij zal de selectie van de dwg en het invoegpunt nog handmatig gebeuren.
In tweede instantie zal deze TSL worden uitgebreidt met de functionaliteit om, op basis van de elementgegevens en eventueel een achterliggende matrix, automatisch de juiste dwg te selecteren en deze zonder tussenkomst van de gebruiker te plaatsen op de elementtekening.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords Block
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
* Revised: Anno Sportel 060707 (v1.0)
* Change: First revision
*
*/

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Properties
//
PropString sLocation(0, "P:\Tekenkamer\Bouwaanvraag 2006\Constructiedetails 2006-02", T("Locatie"));
sLocation.setReadOnly(TRUE);
//
PropDouble dScaleFactor(0, 1, T("Schaal factor"));

PropDouble dBetweenDetH(1,U(100),T("Afstand to volgende detail (horizontaal)"));
PropDouble dBetweenDetV(2,U(100),T("Afstand to volgende detail (verticaal)")); 

PropInt nNrOfColumns(0, 3, T("Aantal kolommen"));
PropInt nNrOfRows(1, 3, T("Aantal rijen"));

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                     Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	_Pt0 = getPoint(T("Selecteer punt voor eerste detail"));
	
	showDialogOnce("_Default");
	return;
}

if( _Viewport.length()==0 ){eraseInstance();return;}
Viewport vp = _Viewport[0];

Element el = vp.element();
if( !el.bIsValid() )return;

ElemText arElTxt[] = el.elemTexts();

for( int i=0;i<arElTxt.length();i++ ){
	ElemText elTxt = arElTxt[i];
	if( elTxt.code() != "TEXT" )continue;
	
	int nIndexRow = int(i/nNrOfColumns);
	if( nIndexRow > nNrOfRows ){
		reportWarning(T("\nNiet alle details worden geplaatst! Vergroot het aantal rijen en/of kolommen!"));
		return;
	}
	int nIndexColumn = i;
	if( i >= nNrOfColumns ){
		nIndexColumn = (i/nNrOfColumns - int(i/nNrOfColumns))*nNrOfColumns;
	}
	
	String sDetailName = elTxt.text();

	//--------------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                   Find block
	Block block(sLocation+"\\"+sDetailName+".dwg");

	//--------------------------------------------------------------------------------------------------------------------------------------------------------
	//                                                                                 Display block.
	Display dp(-1);
	dp.draw( block, _Pt0 + _XW * nIndexColumn * dBetweenDetH - _YW * nIndexRow * dBetweenDetV, _XW / dScaleFactor, _YW / dScaleFactor, _ZW / dScaleFactor );
}


#End
#BeginThumbnail

#End
