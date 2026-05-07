#Version 7
#BeginDescription
Deze TSL NIET plaatsen! Dit wordt gedaan door VH-AantalElementen (Model).




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 060227
* Change: First revision
*
*/

Unit(1,"mm");

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

String arSYesNo[] = {T("Ja"), T("Nee")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sShowText(1, arSYesNo, T("Laat aantallen zien"));
int bShowText = arNTrueFalse[ arSYesNo.find(sShowText,0)];

if( _bOnInsert ){
	_Element.append(getElement(T("Selecteer een element")));
	
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

Element el = _Element[0];

assignToElementGroup(el);

ElemText arElTxt[] = el.elemTexts();
int bTxtFound = FALSE;
String sNrElDrawn;
String sNrElMirrored;
for( int j=0;j<arElTxt.length();j++ ){
	if( arElTxt[j].text() == "Aantal" ){
		bTxtFound = TRUE;
		sNrElDrawn = arElTxt[j].code();
		sNrElMirrored = arElTxt[j].subCode();
	}
}

//Draw text on element
if( bShowText && bTxtFound ){
	Display dpTxt(-1);
	dpTxt.dimStyle(sDimStyle);
	dpTxt.draw( "Element: "+el.code()+el.number(), el.ptOrg(), el.vecX(), el.vecY(), 1, 3.6, _kDevice);
	dpTxt.draw( "Get.: "+sNrElDrawn, el.ptOrg(), el.vecX(), el.vecY(), 1, 1.2, _kDevice);
	dpTxt.draw( "Gesp.: "+sNrElMirrored, el.ptOrg(), el.vecX(), el.vecY(), 1, -1.2, _kDevice);
}




#End
#BeginThumbnail



#End
