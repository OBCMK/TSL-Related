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
* Revised: Anno Sportel 060428 (v1.0)
* Change: First revision
*
*/

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Properties
//
PropString sLocation(0, "P:\Tekenkamer\Bouwaanvraag 2006\Constructiedetails 2006-02", T("Locatie"));
sLocation.setReadOnly(TRUE);
//
PropString sDetailName(1, "MvR", T("Detail naam"));
//
PropDouble dScaleFactor(0, 1, T("Schaal factor"));

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                     Insert
if( _bOnInsert ){
	_Pt0 = getPoint(T("Selecteer een invoegpunt"));
	
	showDialogOnce("_Default");
	return;
}

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Find block
Block block(sLocation+"\\"+sDetailName+".dwg");

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                 Display block.
Display dp(-1);
dp.draw( block, _Pt0, _XU / dScaleFactor, _YU / dScaleFactor, _ZU / dScaleFactor );

#End
#BeginThumbnail

#End
