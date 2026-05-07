#Version 7
#BeginDescription
Deze tsl plaatst hartlijnen en koppelt hier elementen aan voor de maatvoering van het grondplan.

		--------------------------------------------------------------------------------
			Version: 	1.1
			Date: 	29.10.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 19.10.2007
* version 1.0: First revision
* date: 29.10.2007
* version 1.1: Only elements parallel to element are taken into account
*
*/

Unit(1,"mm");

if( _bOnInsert ){
	Point3d ptStartLine = getPoint("\nSelect start punt");  
	Point3d ptEndLine;
	PrPoint ssP2( "\nSelect next point", ptStartLine );
	if( ssP2.go() ){
		ptEndLine = ssP2.value();
	}
	
	Point3d ptMidLine = .5 * (ptStartLine + ptEndLine);
	_Pt0 = ptMidLine;
	
	_Map.setPoint3d("ptStartLine", ptStartLine);
	_Map.setPoint3d("ptEndLine", ptEndLine);
	Vector3d vLine(ptEndLine - ptStartLine);
	vLine.normalize();
	_Map.setVector3d("vLine", vLine);

	//Select elements (optional)
	PrEntity ssE(T("Selecteer een of meerdere elementen"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		if( el.vecZ().isPerpendicularTo(vLine) ){
			reportMessage("\nElement " + el.code() + el.number() + " toegevoegd aan de hartlijn");
			_Map.setEntity(el.handle(), el);
		}
		else{
			reportMessage("\nElement " + el.code() + el.number() + " is niet toegevoegd aan de hartlijn. Element loopt niet parallel met de hartlijn");
		}
	}
	
	return;
}

if( !(_Map.hasPoint3d("ptStartLine") && _Map.hasPoint3d("ptEndLine")) ){
	eraseInstance();
	return;
}

Point3d ptStartLine = _Map.getPoint3d("ptStartLine");
Point3d ptEndLine = _Map.getPoint3d("ptEndLine");

Display dpLine(1);
dpLine.lineType("DASHED");
dpLine.textHeight(U(100));

Vector3d vx(ptEndLine - ptStartLine);
vx.normalize();
Vector3d vz = _ZW;
Vector3d vy = vz.crossProduct(vx);

Point3d ptText = _Pt0 - vy * U(35);
if( _PtG.length() != 1 ){
	_PtG.setLength(0);
	_PtG.append(ptText);
}
ptText = _PtG[0];

Vector3d vxText = vx;
vxText.normalize();
Vector3d vzText = _ZW;
Vector3d vyText = vz.crossProduct(vxText);

PLine plLine(ptStartLine , ptEndLine);
dpLine.draw( plLine );
dpLine.draw( "HARTLIJN", ptText, vxText, vyText, 1, -1 );

//create context menu
String sAddElements = T("Elementen toevoegen");  	
addRecalcTrigger( _kContext, sAddElements );
String sRemoveElements = T("Elementen verwijderen");  	
addRecalcTrigger( _kContext, sRemoveElements );
String sListElements = T("Lijst van elementen opvragen");  	
addRecalcTrigger( _kContext, sListElements );

if( _kExecuteKey == sAddElements ){
	//Select elements (optional)
	PrEntity ssE(T("Selecteer een of meerdere elementen"), ElementWallSF());
	if( ssE.go() ){
		_Element.setLength(0);
		_Element.append(ssE.elementSet());
	}
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		reportMessage("\n" + el.code() + el.number() + " toegevoegd aan de hartlijn");
		_Map.setEntity(el.handle(), el);
	}
}

if( _kExecuteKey == sRemoveElements ){
	//Select elements (optional)
	PrEntity ssE(T("Selecteer een of meerdere elementen"), ElementWallSF());
	if( ssE.go() ){
		_Element.setLength(0);
		_Element.append(ssE.elementSet());
	}
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		if( _Map.hasEntity(el.handle()) ){
			reportMessage("\n" + el.code() + el.number() + " verwijderd van de hartlijn");
			_Map.removeAt(el.handle(), TRUE);
		}
	}
}

if( _kExecuteKey == sListElements ){
	int bIsFirstElement = TRUE;
	String sAllElements;
	for( int i=0;i<_Map.length();i++ ){
		if( _Map.hasEntity(i) ){
			Entity ent = _Map.getEntity(i);
			Element el = (Element)ent;
			if( el.bIsValid() ){
				if( bIsFirstElement ){
					bIsFirstElement = FALSE;
					sAllElements += "Elementen behorend bij deze hartlijn: \n\t"+el.code() + el.number();
				}
				else{
					sAllElements += ", \n\t"+el.code() + el.number();
				}
			}
		}
	}

	reportNotice("\n"+sAllElements);
}
#End
#BeginThumbnail

#End
