#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.03.2010  -  version 1.3







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 07.02.2008
* version 0.1: Pilot version
* date: 08.02.2008
* version 0.2: Find combinations and create table entries
* date: 01.04.2008
* version 0.3: Split into two tables (standard & loose panels)
* date: 09.05.2008
* version 0.4: Table shows information of floorgroup. Only when floorgroup is numbered
* version 0.5: Add table for coupled elements
* version 0.6: Connect table to viewport
* date: 06.06.2008
* version 1.0: Use columnwidth defined in numbering
* date: 30.06.2008
* version 1.1: Update after testing UN
* date: 22.07.2008
* version 1.2: 	Update during test on location 21.7.2008
* date: 26.03.2010
* version 1.3: 	Change rowHeight
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Table properties
String sTableTitle01 = "UNIDEK STANDARD PANELEN";
String sTableTitle02 = "UNIDEK LOSSE PANELEN";
String sTableTitle03 = "UNIDEK GEKOPPELDE ELEMENTEN";

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Scriptname of combination manager
String sNumberingScriptName = "UN_Cmb-NumberElements";
String sMultiElementScriptName = "UN_Cmb-MultiElement";

//Colors
PropInt nTitleColor(0, 98, T("Title color"));
PropInt nHeaderColor(1, 96, T("Header color"));
PropInt nContentColor(2, -1, T("Content color"));
PropInt nLineColor(3, -1, T("Line color"));

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport to get information from")));
	
	_Pt0 = getPoint(T("Select the upperleft point for the first table"));
	_PtG.append(getPoint(T("Select the upperleft point for the second table")));
	_PtG.append(getPoint(T("Select the upperleft point for the third table")));

	//Showdialog
	showDialogOnce();
	return;
}

if( _PtG.length() != 2 || _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

Viewport vp = _Viewport[0];
Element el = vp.element();
if( !el.bIsValid() )return;

Group grpElement = el.elementGroup();
Group grpFloor = Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1));

TslInst arTslMultiElement[0];

//Make this tsl 'The one and only!'
_Map = Map();
Entity arEnt[] = grpFloor.collectEntities(TRUE, TslInst(), _kAllSpaces);
for( int i=0;i<arEnt.length();i++ ){
	TslInst tsl = (TslInst)arEnt[i];
	if( !tsl.bIsValid() )continue;
	
	//check if there is already a tsl with this name. Erase that one
	if( tsl.handle() != _ThisInst.handle() && tsl.scriptName() == _ThisInst.scriptName() ){
		//Erase tsl which has the same name
		tsl.dbErase();
	}
	else if( tsl.scriptName() == sMultiElementScriptName ){
		arTslMultiElement.append(tsl);
	}
	else if( tsl.scriptName() == sNumberingScriptName ){
		_Map = tsl.map();
	}
}
//This tsl is 'The one and only!'
	
//Display
Display dpTitle(nTitleColor);
dpTitle.dimStyle(sDimStyle);
Display dpHeader(nHeaderColor);
dpHeader.dimStyle(sDimStyle);
Display dpContent(nContentColor);
dpContent.dimStyle(sDimStyle);
Display dpLine(nLineColor);

//BOM
if( !_Map.hasMap("BOM") ){
	dpTitle.draw("Number floorgroup!", _Pt0, _XW, _YW, 1, 1, _kDevice);
	return;
}
Map mapBOM = _Map.getMap("BOM");

//Get header information
Map mapHeader = mapBOM.getMap("Header");
String arSTableHeader[0];
double arDColumnWidth[0];
for( int i=0;i<mapHeader.length();i++ ){
	Map mapHeader = mapHeader.getMap(i);
	arSTableHeader.append(mapHeader.getString("Header"));
	arDColumnWidth.append(mapHeader.getDouble("ColumnWidth"));
}
//Quantity is in last column
double dQuantityColumnWidth;
if( arDColumnWidth.length() > 0 ){
	dQuantityColumnWidth = arDColumnWidth[arDColumnWidth.length() - 1];
}

//Create table-entries
//Table 01
int nNumberOfColumns=arSTableHeader.length();
//Row height
double dRowHeight = 3 * dpHeader.textHeightForStyle("www.hsbCAD.com", sDimStyle);
//Table width
double dTableWidth = mapBOM.getDouble("TableWidth");

//Draw table-title
PLine plRow01(_Pt0, _Pt0 + _XW * dTableWidth);
dpLine.draw(plRow01);
dpTitle.textHeight(.75 * dRowHeight);
dpTitle.draw( sTableTitle01, _Pt0 + _XW * .5 * dTableWidth - _YW * dRowHeight, _XW, _YW, 0, 0);
plRow01.transformBy(-_YW * 1.9 * dRowHeight);
dpLine.draw(plRow01);
plRow01.transformBy(-_YW * 0.1 * dRowHeight);
dpLine.draw(plRow01);
PLine plColumn01(_Pt0, _Pt0 - _YW * dRowHeight);
for( int i=0;i<2;i++ ){
	plColumn01.transformBy(-_YW * dRowHeight * i);
	dpLine.draw(plColumn01);
	plColumn01.transformBy(_XW * dTableWidth);
	dpLine.draw(plColumn01);
	plColumn01.transformBy(-_XW * dTableWidth);	
}
//Draw headers
plColumn01.transformBy(-_YW * dRowHeight);
Point3d ptStartTxt01 = _Pt0 - _YW * 2.5 * dRowHeight;
double dLastColumnWidth = 0;
Point3d ptLastColumn = ptStartTxt01;
for( int i=0;i<arSTableHeader.length();i++ ){
	String sTableHeader = arSTableHeader[i];
	double dColumnWidth = arDColumnWidth[i];
	
	//Draw line
	if( i>0 ){
		plColumn01.transformBy(_XW * dLastColumnWidth);
	}
	dpLine.draw(plColumn01);
	//Draw text
	Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
	dpHeader.draw(sTableHeader, ptTxt, _XW, _YW, 0, 0);
	
	dLastColumnWidth = dColumnWidth;
	ptLastColumn = ptTxt;
}
//Draw last line
plColumn01.transformBy(_XW * dLastColumnWidth);
dpLine.draw(plColumn01);
plRow01.transformBy(-_YW * dRowHeight);
dpLine.draw(plRow01);

//Table 02
//Draw table-title
PLine plRow02(_PtG[0], _PtG[0] + _XW * dTableWidth);
dpLine.draw(plRow02);
dpTitle.textHeight(.75 * dRowHeight);
dpTitle.draw( sTableTitle02, _PtG[0] + _XW * .5 * dTableWidth - _YW * dRowHeight, _XW, _YW, 0, 0);
plRow02.transformBy(-_YW * 1.9 * dRowHeight);
dpLine.draw(plRow02);
plRow02.transformBy(-_YW * 0.1 * dRowHeight);
dpLine.draw(plRow02);
PLine plColumn02(_PtG[0], _PtG[0] - _YW * dRowHeight);
for( int i=0;i<2;i++ ){
	plColumn02.transformBy(-_YW * dRowHeight * i);
	dpLine.draw(plColumn02);
	plColumn02.transformBy(_XW * dTableWidth);
	dpLine.draw(plColumn02);
	plColumn02.transformBy(-_XW * dTableWidth);	
}
//Draw headers
plColumn02.transformBy(-_YW * dRowHeight);
Point3d ptStartTxt02 = _PtG[0] - _YW * 2.5 * dRowHeight;
dLastColumnWidth = 0;
ptLastColumn = ptStartTxt02;
for( int i=0;i<arSTableHeader.length();i++ ){
	String sTableHeader = arSTableHeader[i];
	double dColumnWidth = arDColumnWidth[i];

	//Draw line
	if( i>0 ){
		plColumn02.transformBy(_XW * dLastColumnWidth);
	}
	dpLine.draw(plColumn02);
	//Draw text
	Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
	dpHeader.draw(sTableHeader, ptTxt, _XW, _YW, 0, 0);
	
	dLastColumnWidth = dColumnWidth;
	ptLastColumn = ptTxt;
}
//Draw last line
plColumn02.transformBy(_XW * dLastColumnWidth);
dpLine.draw(plColumn02);
plRow02.transformBy(-_YW * dRowHeight);
dpLine.draw(plRow02);

//Table 03
//Draw table-title
PLine plRow03(_PtG[1], _PtG[1] + _XW * dTableWidth);
dpLine.draw(plRow03);
dpTitle.textHeight(.75 * dRowHeight);
dpTitle.draw( sTableTitle03, _PtG[1] + _XW * .5 * dTableWidth - _YW * dRowHeight, _XW, _YW, 0, 0);
plRow03.transformBy(-_YW * 1.9 * dRowHeight);
dpLine.draw(plRow03);
plRow03.transformBy(-_YW * 0.1 * dRowHeight);
dpLine.draw(plRow03);
PLine plColumn03(_PtG[1], _PtG[1] - _YW * dRowHeight);
for( int i=0;i<2;i++ ){
	plColumn03.transformBy(-_YW * dRowHeight * i);
	dpLine.draw(plColumn03);
	plColumn03.transformBy(_XW * dTableWidth);
	dpLine.draw(plColumn03);
	plColumn03.transformBy(-_XW * dTableWidth);	
}
//Draw headers
plColumn03.transformBy(-_YW * dRowHeight);
Point3d ptStartTxt03 = _PtG[1] - _YW * 2.5 * dRowHeight;
dLastColumnWidth = 0;
ptLastColumn = ptStartTxt03;
for( int i=0;i<arSTableHeader.length();i++ ){
	String sTableHeader = arSTableHeader[i];
	double dColumnWidth = arDColumnWidth[i];
	//Draw line
	if( i>0 ){
		plColumn03.transformBy(_XW * dLastColumnWidth);
	}
	dpLine.draw(plColumn03);
	//Draw text
	Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
	dpHeader.draw(sTableHeader, ptTxt, _XW, _YW, 0, 0);
	
	dLastColumnWidth = dColumnWidth;
	ptLastColumn = ptTxt;
}
//Draw last line
plColumn03.transformBy(_XW * dLastColumnWidth);
dpLine.draw(plColumn03);
plRow03.transformBy(-_YW * dRowHeight);
dpLine.draw(plRow03);


//Draw content
//Start of content
Point3d ptStartContent01 = _Pt0 - _YW * 3.5 * dRowHeight;
Point3d ptStartContent02 = _PtG[0] - _YW * 3.5 * dRowHeight;
Point3d ptStartContent03 = _PtG[1] - _YW * 3.5 * dRowHeight;

//Row index
int nRowIndex01 = 0;
int nRowIndex02 = 0;
int nRowIndex03 = 0;

for( int i=0;i<mapBOM.length();i++ ){
	if( mapBOM.keyAt(i) != "Row" )continue;
	
	double dColumnWidth;
	
	//Startpoint for text on this row
	Point3d ptTxt01 = ptStartContent01 - _YW * dRowHeight * nRowIndex01;
	Point3d ptTxt02 = ptStartContent02 - _YW * dRowHeight * nRowIndex02;
	Point3d ptTxt03 = ptStartContent03 - _YW * dRowHeight * nRowIndex03;
	
	Map mapRow = mapBOM.getMap(i);
	int nQuantityOfStandardPanels = mapRow.getInt("QuantityOfStandardPanels");
	int nQuantityOfLoosePanels = mapRow.getInt("QuantityOfLoosePanels");
	int nQuantityOfMultiElements = mapRow.getInt("QuantityOfMultiElements");
	
	if( nQuantityOfStandardPanels > 0 ){
		//Startpoint of plColumn01 for this row
		plColumn01.transformBy(-_XW * dTableWidth - _YW * dRowHeight);	
		
		int nColumnIndex = 0;
		dLastColumnWidth = 0;
		ptLastColumn = ptTxt01;
		for( int j=0;j<mapRow.length();j++ ){
			if( !mapRow.hasString(j) )continue;
			
			String sValue = mapRow.getString(j);
			dColumnWidth = arDColumnWidth[nColumnIndex];
			Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
			dpContent.draw(sValue, ptTxt, _XW, _YW, 0, 0);
			plColumn01.transformBy(_XW * dLastColumnWidth);
			dpLine.draw(plColumn01);
			nColumnIndex++;
			
			dLastColumnWidth = dColumnWidth;
			ptLastColumn = ptTxt;
		}
		//Draw Quantity
		dpContent.draw(nQuantityOfStandardPanels, ptLastColumn + _XW * dLastColumnWidth, _XW, _YW, 0, 0);
		plColumn01.transformBy(_XW * dLastColumnWidth);
		dpLine.draw(plColumn01);
		
		//Last line of column
		plColumn01.transformBy(_XW * dQuantityColumnWidth);
		dpLine.draw(plColumn01);
		//Line of row
		plRow01.transformBy(-_YW * dRowHeight);
		dpLine.draw(plRow01);
		
		//Increase row index
		nRowIndex01++;
	}
	if( nQuantityOfLoosePanels > 0 ){
		//Startpoint of plColumn02 for this row
		plColumn02.transformBy(-_XW * dTableWidth - _YW * dRowHeight);	
		
		int nColumnIndex = 0;
		dLastColumnWidth = 0;
		ptLastColumn = ptTxt02;
		for( int j=0;j<mapRow.length();j++ ){
			if( !mapRow.hasString(j) )continue;
			
			String sValue = mapRow.getString(j);
			dColumnWidth = arDColumnWidth[nColumnIndex];
			Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
			dpContent.draw(sValue, ptTxt, _XW, _YW, 0, 0);
			plColumn02.transformBy(_XW * dLastColumnWidth);
			dpLine.draw(plColumn02);
			nColumnIndex++;
			
			dLastColumnWidth = dColumnWidth;
			ptLastColumn = ptTxt;
		}
		//Draw Quantity
		dpContent.draw(nQuantityOfLoosePanels, ptLastColumn + _XW * dLastColumnWidth, _XW, _YW, 0, 0);
		plColumn02.transformBy(_XW * dLastColumnWidth);
		dpLine.draw(plColumn02);
		
		//Last line of column
		plColumn02.transformBy(_XW * dQuantityColumnWidth);
		dpLine.draw(plColumn02);
		//Line of row
		plRow02.transformBy(-_YW * dRowHeight);
		dpLine.draw(plRow02);
		
		//Increase row index
		nRowIndex02++;
	}
	if( nQuantityOfMultiElements > 0 ){
		//Startpoint of plColumn03 for this row
		plColumn03.transformBy(-_XW * dTableWidth - _YW * dRowHeight);	
		
		int nColumnIndex = 0;
		dLastColumnWidth = 0;
		ptLastColumn = ptTxt03;
		for( int j=0;j<mapRow.length();j++ ){
			if( !mapRow.hasString(j) )continue;
			
			String sValue = mapRow.getString(j);
			dColumnWidth = arDColumnWidth[nColumnIndex];
			Point3d ptTxt = ptLastColumn + _XW * .5 * (dLastColumnWidth + dColumnWidth) ;
			dpContent.draw(sValue, ptTxt, _XW, _YW, 0, 0);
			plColumn03.transformBy(_XW * dLastColumnWidth);
			dpLine.draw(plColumn03);
			nColumnIndex++;
			
			dLastColumnWidth = dColumnWidth;
			ptLastColumn = ptTxt;
		}

		//Draw Quantity
		dpContent.draw(nQuantityOfMultiElements, ptLastColumn + _XW * dLastColumnWidth, _XW, _YW, 0, 0);
		plColumn03.transformBy(_XW * dLastColumnWidth);
		dpLine.draw(plColumn03);
		
		//Last line of column
		plColumn03.transformBy(_XW * dQuantityColumnWidth);
		dpLine.draw(plColumn03);
		//Line of row
		plRow03.transformBy(-_YW * dRowHeight);
		dpLine.draw(plRow03);
		
		//Increase row index
		nRowIndex03++;
	}
}






#End
#BeginThumbnail





#End
