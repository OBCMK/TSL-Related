#Version 7
#BeginDescription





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
* Revised: Anno Sportel 051107
* Change: First revision
*
*/

Unit(1,"mm");

PropInt nNrElDrawn(0, 1, T("Aantal getekend"));
PropInt nNrElMirrored(1, 0, T("Aantal gespiegeld"));

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

if( _bOnInsert ){
	PrEntity ssE(T("Selecteer een aantal elementen"), Element());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialog();
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

String sScriptName = "DGV-DisplayTekstAantalElementen (Model)";
Vector3d vecUcsX;
Vector3d vecUcsY;
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
lstPropString.append(sDimStyle);

for( int i=0;i<_Element.length();i++ ){
	Element el = _Element[i];
	
	ElemText arElTxt[] = el.elemTexts();
	ElemText arElTxtNew[0];
	for( int j=0;j<arElTxt.length();j++ ){
		if( arElTxt[j].text() != "Aantal" ){
			arElTxtNew.append(arElTxt[j]);
		}
	}
	
	ElemText elTxt(el.ptOrg(), el.vecX(), "Aantal");
	
	elTxt.setCode(nNrElDrawn);
	elTxt.setSubCode(nNrElMirrored);
	
	arElTxtNew.append(elTxt);
	el.setElemTexts(arElTxtNew);
	
	TslInst arTslInst[] = el.tslInst();
	for( int j=0;j<arTslInst.length();j++ ){
		if( arTslInst[j].scriptName() == sScriptName ){
			arTslInst[j].dbErase();
		}
	}
	
	vecUcsX = el.vecX();
	vecUcsY = el.vecY();
	
	lstElements.setLength(0);
	lstElements.append(el);
	
	TslInst tsl;
	tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

eraseInstance();




#End
#BeginThumbnail





#End
