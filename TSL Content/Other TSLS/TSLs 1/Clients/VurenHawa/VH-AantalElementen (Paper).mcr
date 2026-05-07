#Version 7
#BeginDescription
TSL om aantallen elementen aan te geven
--------------------------------------------------------------------

Omschrijving:
---------------------
De TSL biedt de mogelijkheid om voor één of meerdere elementen aan te geven hoeveel elementen er gemaakt moeten worden. Daarbij wordt er onderscheidt gemaakt tussen elementen zoals ze getekend zijn en elementen zoals ze eruit zien nadat ze gespiegeld zijn.
Om de aantallen aan een element te koppelen moet de TSL 'VH-AantalElementen (Model)' in het model aan de elementen gehangen worden.

Hoe te plaatsen:
--------------------------
Stap 1. Selecteer een invoegpunt
Stap 2, Selecteer de viewport waar het element in komt te staan.
Stap 2. Controleer of de standaard ingestelde waarden in het 'Property Dialog...' voldoen; wijzig ze eventueel.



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

PropInt nColorText(0, 1, T("Tekstkleur"));
PropInt nColorLine(1, -1, T("Lijnkleur"));

PropString sDimStyle(0, _DimStyles, T("DimStyle"));

if( _bOnInsert ){
	_Pt0 = getPoint(T("Selecteer een punt"));
	
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	
	showDialog();
	return;
}

if( _Viewport.length()==0 ){eraseInstance();return;}

Viewport vp = _Viewport[0];

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dpContent(nColorText);
dpContent.dimStyle(sDimStyle);
Display dpHeader(nColorText);
dpHeader.dimStyle(sDimStyle);
Display dpLine(nColorLine);
dpLine.dimStyle(sDimStyle);

Element el = vp.element();

if( !el.bIsValid() )return;

ElemText arElTxt[] = el.elemTexts();

for( int i=0;i<arElTxt.length();i++ ){
	ElemText elTxt = arElTxt[i];
	
	if( elTxt.text() != "Aantal" ) continue;
	
	String sNrElDrawn = elTxt.code();
	String sNrElMirrored = elTxt.subCode();
	
	//Draw header and outline
	double dRH = U(4);
	
	Point3d ptTxtSt = _Pt0 - _YW * 0.5 * dRH;

	String arSName[] = {T("Get."), T("Gesp.")};
	String arSAmount[] = {sNrElDrawn, sNrElMirrored};
	
	double dCWName = dpContent.textLengthForStyle("Gesp.", sDimStyle);
	double dCWAmount = dpContent.textLengthForStyle("99", sDimStyle);

	double dCWExtra = U(2);
	double arDColumnWidth[0];
	arDColumnWidth.append(dCWName + dCWExtra);
	arDColumnWidth.append(dCWAmount + dCWExtra);

	int nNrOfColumns = 2;
	int nNrOfRows = 2;
	double dRowLength = 0;
	for(int i=0;i<arDColumnWidth.length();i++){
		dRowLength = dRowLength + arDColumnWidth[i];
	}
	
	//Draw header and outline of table.
	Point3d ptTL = _Pt0;
	Point3d ptTR = ptTL + _XW * dRowLength;
	Point3d ptBR = ptTR - _YW * dRH * (nNrOfRows + 1);
	Point3d ptBL = ptBR - _XW * dRowLength;
	//outline
	PLine plOutline(ptTL, ptTR, ptBR, ptBL); 
	plOutline.close();
	dpLine.draw(plOutline);
	//header
	PLine plHor(ptTL, ptTR);
	Vector3d vMoveHor(-_YW * 0.9 * dRH);
	plHor.transformBy(vMoveHor);
	dpLine.draw(plHor);
	vMoveHor = -_YW * 0.1 * dRH;
	plHor.transformBy(vMoveHor);
	dpLine.draw(plHor);
	vMoveHor = -_YW * dRH;

	Point3d ptTextHeader = ptTL - _YW * 0.5 * dRH + _XW * 0.5 * dCWExtra;
	dpHeader.draw(T("Aantal"),ptTextHeader, _XW, _YW, 1, 0);

	//Draw conent
	Point3d ptTextContentOrigin = ptTL - _YW * 1.5 * dRH + _XW * 0.5 * dCWExtra;
	PLine plVerContentOrigin(ptTL, ptTL - _YW * dRH);
	for(int j=0;j<nNrOfRows;j++){
		Point3d ptTextContent = ptTextContentOrigin;
	
		if( j != (nNrOfRows-1) ){
			plHor.transformBy(vMoveHor);
			dpLine.draw(plHor);
		}
	
		String arSContent[0];
		arSContent.append(arSName[j]);
		arSContent.append(arSAmount[j]);
		
		PLine plVerContent;
		plVerContent = plVerContentOrigin;
		plVerContent.transformBy(vMoveHor);

		for(int j=0;j<nNrOfColumns;j++){
			dpContent.draw(arSContent[j],ptTextContent, _XW, _YW, 1, 0);
			Vector3d vMoveVer(_XW*arDColumnWidth[j]);
			plVerContent.transformBy(vMoveVer);
			dpLine.draw(plVerContent);
			ptTextContent = ptTextContent + _XW * arDColumnWidth[j];
		}
		ptTextContentOrigin.transformBy(vMoveHor);
		plVerContentOrigin.transformBy(vMoveHor);	
	}

	break;
}





#End
#BeginThumbnail





#End
