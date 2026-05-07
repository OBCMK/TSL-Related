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
dpTitle.draw( "Space4 Panel Schedule", _Pt0 + _XW * .5 * nNumberOfColumns * dColumnWidth + _YW * dRowHeight, _XW, _YW, 0, 0);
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
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`Z#1K+1_P#A'M2U;5K:^N?L]W;6T<5I=)!_K$F8
ML2T;YQY(&`!U-'VSP?\`]`+7/_!S#_\`(M%G_P`D\UG_`+"MA_Z*NZY^@#H/
MMG@__H!:Y_X.8?\`Y%H^V>#_`/H!:Y_X.8?_`)%KGZ*`.@^V>#_^@%KG_@YA
M_P#D6C[9X/\`^@%KG_@YA_\`D6N?HH`Z#[9X/_Z`6N?^#F'_`.1:W-(\-:?K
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
MUI!XH\<:G/<ZXD>N17=I`/\`A&KPX2X"2&3A/X6+)M(&=N<@$5\\44`>X0^"
M4LOA5<Z582ZY#JNH1+<ZE`_AR[<W$D8WQ6RMM"QJKD@OR6/.0ORUY?\`\()X
MP_Z%37/_``73?_$US]%`'0?\()XP_P"A4US_`,%TW_Q-;FA>"_%4.C^)TE\-
M:RCS:8B1*UA*"[?:[=L+\O)VJQP.P)[5P=%`'0?\()XP_P"A4US_`,%TW_Q-
M>@?#+1/&&A?VI_INN>&/.\K_`)EB:]^T8W_[!V;<_CN]J\?HH`^@]2L(]<T;
MXASPZ-X@TN?7GMWM;&30)]S-`JN23&I0&20N,D\?>.<XJH_@RPU3PEX$T?5%
M\1K'IWVG^T%@T*Z5X_/5I>&,3`[9%1.`=V[/`%>#T4`>_P!UX,M-$\#:QI/A
M74?$<<]]YDER9/#MX9+Q%#>3;AMBK&OS$,V/F+'.%^6I/AK:?V=\--3\+^)=
M&\3VO]IWLH<VNF70:.)H4`<LJ'C<A7;\V<@%2I-?/E%`'U'\1?#FI1^"/%2V
M8U*YCU-[.WT[18+5I%LU@<`F-8RRJCJF_HN/E!^8XKY\_P"$$\8?]"IKG_@N
MF_\`B:Y^B@#K->TG4M&\"Z);ZII]W8SMJ=\ZQW4+1,5\JT&0&`.,@C/L:*Y.
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
6****`"BBB@`HHHH`****`"BBB@#_V:**
`


#End
