#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 14.04.2008
* version 1.0: Release Version
*
*/

Unit (1, "mm");

PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,7,T("Set Color"));
PropInt nTitleColor (1,4,T("Title Color"));
PropInt nHeaderColor (2,3,T("Header Color"));
PropInt nLineColor(3, -1, T("|Line color|"));

PropDouble pdMinOpSize(1,U(1),T("Minimun OPE Measurement (m2)"));

double dMinOpSize=pdMinOpSize;
dMinOpSize=dMinOpSize*1000000;

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	showDialogOnce();
	_Pt0=getPoint("Pick a Point");
	if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (ElementWall) ents[i];
 			_Element.append(el);
 		 }
 	}

 	if (_Element.length()== 0)eraseInstance();
	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}


///////////////////////////////////
// display
Display dp(nColor);
dp.dimStyle(sDimStyle);
LineSeg ls(_Pt0-_XW*U(5), _Pt0+_XW*U(5));
LineSeg ls1(_Pt0-_YW*U(5), _Pt0+_YW*U(5));
dp.draw(ls);
dp.draw(ls1);

//Display
Display dpTitle(nTitleColor);
dpTitle.dimStyle(sDimStyle);
Display dpHeader(nHeaderColor);
dpHeader.dimStyle(sDimStyle);
Display dpLine(nLineColor);

int nNumberOfColumns=3;
//Create table-entries
//Row index
int nRowIndex = 0;
//Row height
double dRowHeight = 1.5 * dpHeader.textHeightForStyle("Optimized width", sDimStyle);
//Column width
double dColumnWidth = 1.25 * dpHeader.textLengthForStyle("Description of Beam", sDimStyle);
//Draw header of table
dpLine.draw( PLine(_Pt0 + _YW * 2 * dRowHeight, _Pt0 + _XW * nNumberOfColumns * dColumnWidth + _YW * 2 * dRowHeight) );
dpTitle.textHeight(1.5 * dRowHeight);
dpTitle.draw( "CONCRETE VOLUME TABLE", _Pt0 + _XW * .5 * nNumberOfColumns * dColumnWidth + _YW * dRowHeight, _XW, _YW, 0, 0);
dpLine.draw( PLine(_Pt0, _Pt0 + _XW * nNumberOfColumns * dColumnWidth) );
PLine plColumnBorder(_Pt0, _Pt0 + _YW * 2 * dRowHeight);
dpLine.draw(plColumnBorder);
plColumnBorder.transformBy(_XW * nNumberOfColumns * dColumnWidth);
dpLine.draw(plColumnBorder);
//Draw column-names of table
Point3d ptTxt = _Pt0 - _YW * nRowIndex * dRowHeight - _YW * .5 * dRowHeight;
dpHeader.draw("Element", ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Area (m2)", ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Volume (m3)", ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw("Length of Sup. Beam", ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw("Number of Packs", ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw("Description of Beam", ptTxt + _XW * 5.5 * dColumnWidth, _XW, _YW, 0, 0);

plColumnBorder = PLine(_Pt0, _Pt0 - _YW * dRowHeight);
dpLine.draw(plColumnBorder);
for( int i=0;i<nNumberOfColumns;i++ ){
	plColumnBorder.transformBy(_XW * dColumnWidth);
	dpLine.draw(plColumnBorder);
}

double dTotalArea;
double dTotalVolume;

nRowIndex++;

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	Point3d ptEl = csEl.ptOrg();
	//ptEl.vis(2);
	
	Vector3d vXTxt = _XW;
	Vector3d vYTxt = _YW;
	String strElCode=el.code()+el.number();
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)
	{
		reportWarning(strElCode + "  Please check this wall and reinsert the TSL");
		eraseInstance();
		return;
	}
	
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
	if (bmVer.length()<1)
		return;
	
	
	double dBmVolume;
	//for (int i=0; i<bmVer.length(); i++)
	//{
	//	Body bdBm=bmVer[i].realBody();
	//	dBmVolume+=bdBm.volume();
	//}
	
	Body bdBm=bmVer[0].realBody();
	dBmVolume+=bdBm.volume();
	dBmVolume=dBmVolume*bmVer.length();
	
	double dThicknessEl=bmVer[0].dD(vz);
	
	//Opening Area
	Opening op[]=el.opening();
	double dOpArea;
	for (int i=0; i<op.length(); i++)
	{
		PLine plOp=op[i].plShape();
		double dAreaOp=plOp.area();
		dAreaOp=dAreaOp/(U(1)*U(1));
		if (dAreaOp>dMinOpSize)
			dOpArea+=dAreaOp;
	}
	
	//Element Area
	PLine plEnvel= el.plEnvelope();
	double dArea=plEnvel.area();
	dArea=dArea/(U(1)*U(1));
	dArea=dArea-dOpArea;	//Uncomment if you need to remove the openings from the total area
	
	
	double dVolume=0;
	dVolume=dArea*dThicknessEl;
	dVolume-=dBmVolume;
	//Transfor the Area to square meters
	dArea=dArea/1000000;
	dVolume=dVolume/1000000000;
	
	//Display the Values
	
	dTotalArea+=dArea;
	dTotalVolume+=dVolume;
	
	String strArea;
	strArea.formatUnit(dArea,2,4);
	strArea=strArea+ " m2";
	
	String strVolume;
	strVolume.formatUnit(dVolume,2,4);
	strVolume=strVolume+ " m3";
	
	//dp.draw ("Area:", _Pt0, vXTxt, vYTxt, 1, -1);
	//dp.draw (strArea, _Pt0-vYTxt*dOffset, vXTxt, vYTxt, 1, -1);
	
	//if (dVolume!=0)
	//{
	//	dp.draw ("Volume:", _Pt0-vYTxt*(dOffset*2), vXTxt, vYTxt, 1, -1);
	//	dp.draw (strVolume, _Pt0-vYTxt*(dOffset*3), vXTxt, vYTxt, 1, -1);
	//}
	
	//Upper left corner of row
	Point3d ptRow = _Pt0 - _YW * nRowIndex * dRowHeight;
	//Create PLine to draw as border of the row
	PLine plRowBorder(ptRow, ptRow + _XW * nNumberOfColumns * dColumnWidth);
	
	
	//Row border
	dpLine.draw(plRowBorder);
	//Column borders
	plColumnBorder.transformBy(-_XW * nNumberOfColumns * dColumnWidth - _YW * dRowHeight);
	dpLine.draw(plColumnBorder);
	for( int i=0;i<nNumberOfColumns;i++ ){
		plColumnBorder.transformBy(_XW * dColumnWidth);
		dpLine.draw(plColumnBorder);
	}			
	//Display of the arrays o ptRow	
	Point3d ptTxt = ptRow - _YW * .5 * dRowHeight;
	
	//Show here the display
	
	dp.draw( strElCode, ptTxt + _XW * 0.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strArea, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strVolume, ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
	//dp.draw( dOpArea, ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);
	//dp.draw( dBmVolume, ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
	//dpHeader.draw(nQty[i], ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
	//dpHeader.draw(sDescription[i], ptTxt + _XW * 5.5 * dColumnWidth, _XW, _YW, 0, 0);
	
	//Transform row border and Increase row-index
	plRowBorder.transformBy(-_YW * dRowHeight);
	nRowIndex++;
	
	//Border of last row
	if( nRowIndex > 0 ){
		dpLine.draw(PLine(_Pt0 - _YW * nRowIndex * dRowHeight, _Pt0 - _YW * nRowIndex * dRowHeight + _XW * nNumberOfColumns * dColumnWidth));
	}
}


//Upper left corner of row
Point3d ptRow = _Pt0 - _YW * nRowIndex * dRowHeight;
//Create PLine to draw as border of the row
PLine plRowBorder(ptRow, ptRow + _XW * nNumberOfColumns * dColumnWidth);


//Row border
dpLine.draw(plRowBorder);
//Column borders
plColumnBorder.transformBy(-_XW * nNumberOfColumns * dColumnWidth - _YW * dRowHeight);
dpLine.draw(plColumnBorder);
for( int i=0;i<nNumberOfColumns;i++ ){
	plColumnBorder.transformBy(_XW * dColumnWidth);
	dpLine.draw(plColumnBorder);
}			
//Display of the arrays o ptRow	
ptTxt = ptRow - _YW * .5 * dRowHeight;

//Show here the display

String strTotalArea;
strTotalArea.formatUnit(dTotalArea,2,4);
strTotalArea=strTotalArea+ " m2";

String strTotalVolume;
strTotalVolume.formatUnit(dTotalVolume,2,4);
strTotalVolume=strTotalVolume+ " m3";



dpHeader.draw( "Total", ptTxt + _XW * 0.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw( strTotalArea, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw( strTotalVolume, ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw(nQty[i], ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw(sDescription[i], ptTxt + _XW * 5.5 * dColumnWidth, _XW, _YW, 0, 0);

//Transform row border and Increase row-index
plRowBorder.transformBy(-_YW * dRowHeight);
nRowIndex++;
	
//Border of last row
if( nRowIndex > 0 ){
	dpLine.draw(PLine(_Pt0 - _YW * nRowIndex * dRowHeight, _Pt0 - _YW * nRowIndex * dRowHeight + _XW * nNumberOfColumns * dColumnWidth));
}

assignToElementFloorGroup(_Element[0], TRUE, 0, 'I');
#End
#BeginThumbnail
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
M/;VMM>QQNQQEF`M\L25!RQ/-9'_"/:7_`-#GH?\`WYO?_D>O2PE"5)2<OM.]
MM[:+K_5MCUL#AYT5-S^T[VO>VBZV5_TV1S]%=!_PCVE_]#GH?_?F]_\`D>C_
M`(1[2_\`H<]#_P"_-[_\CUUG<<_170?\(]I?_0YZ'_WYO?\`Y'H_X1[2_P#H
M<]#_`._-[_\`(]`'/UT'B'_D!^$_^P5)_P"EMU1_PCVE_P#0YZ'_`-^;W_Y'
MH\3RV7V;0;*RU&"_^PZ>T,TT"2*F\W,\F!YB*Q^61>U`'/T444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
/!1110`4444`%%%%`'__9
`

#End
