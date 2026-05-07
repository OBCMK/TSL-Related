#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
10.06.2008  -  version 1.0 Release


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
* date: 10.06.2008
* version 1.0: Release Version
*
*/

Unit (1, "mm");

PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
PropInt nColor (0, 7, T("|Set Color|"));
PropInt nTitleColor (1, 4, T("|Title Color|"));
PropInt nHeaderColor (2, -1, T("|Header Color|"));
PropInt nLineColor(3, -1, T("|Line color|"));

PropDouble dWeightMeter(1,U(100),T("|Weight per Linear Meter (Kg)|"));

//double dMinOpSize=pdMinOpSize;
//dMinOpSize=dMinOpSize*1000000;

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

int nNumberOfColumns=5;
//Create table-entries
//Row index
int nRowIndex = 0;
//Row height
double dRowHeight = 1.5 * dpHeader.textHeightForStyle("Max Weight", sDimStyle);
//Column width
double dColumnWidth = 1.25 * dpHeader.textLengthForStyle("Max Weight", sDimStyle);
//Draw header of table
dpLine.draw( PLine(_Pt0 + _YW * 2 * dRowHeight, _Pt0 + _XW * nNumberOfColumns * dColumnWidth + _YW * 2 * dRowHeight) );
dpTitle.textHeight(1.5 * dRowHeight);
dpTitle.draw( "Panel Schedule", _Pt0 + _XW * .5 * nNumberOfColumns * dColumnWidth + _YW * dRowHeight, _XW, _YW, 0, 0);
dpLine.draw( PLine(_Pt0, _Pt0 + _XW * nNumberOfColumns * dColumnWidth) );
PLine plColumnBorder(_Pt0, _Pt0 + _YW * 2 * dRowHeight);
dpLine.draw(plColumnBorder);
plColumnBorder.transformBy(_XW * nNumberOfColumns * dColumnWidth);
dpLine.draw(plColumnBorder);
//Draw column-names of table
Point3d ptTxt = _Pt0 - _YW * nRowIndex * dRowHeight - _YW * .5 * dRowHeight;
dpHeader.draw("Wall", ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Type", ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Height", ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Length", ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Max Weight", ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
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
	String strElCode=el.code();
	String strElNumber=el.number();
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)
	{
		reportWarning(strElCode + "  Please check this wall and reinsert the TSL");
		eraseInstance();
		return;
	}
	
	LineSeg ls=el.segmentMinMax();
	
	double dHeightEl=abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dLengthEl=abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	
	double dLenInMeters=dLengthEl/1000;
	
	double dWeightEl= dWeightMeter*dLenInMeters;
	
	

	String strHeight;
	strHeight.formatUnit(dHeightEl, 2, 2);
	
	String strLength;
	strLength.formatUnit(dLengthEl, 2, 2);

	String strWeight;
	strWeight.formatUnit(dWeightEl, 2, 2);
	strWeight=strWeight+ " kg";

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
	
	dp.draw( strElNumber, ptTxt + _XW * 0.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strElCode, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strHeight, ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strLength, ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);
	dp.draw( strWeight, ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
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

/*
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
*/

assignToElementFloorGroup(_Element[0], TRUE, 0, 'I');


#End
#BeginThumbnail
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
;`4444`%%%%`!1110`4444`%%%%`!1110!__9
`

#End
