#Version 7
#BeginDescription
Created by: Anno Sportel (as@hsb-cad.com)
date: 21.12.2007 
version 1.0






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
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
* date: 21.12.2007
* version 1.0: Initial version
*
*/

Unit (1, "mm");

PropDouble dOffset(0, U(300), T("Offset to element"));

String arSAlignment[] = {T("Horizontal top"), T("Horizontal bottom")};
PropString sAlignment(0, arSAlignment, T("Alignment"));
int nAlignment = arSAlignment.find(sAlignment,0);

PropString sDimStyle(1, _DimStyles, T("Dimension style"));



if(_bOnInsert){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
		
	return;
}

if (_Viewport.length()==0)return; // _Viewport array has some elements
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Display dp(-1);
double dVpScale = ps2ms.scale();
dp.dimStyle(sDimStyle, dVpScale); // dimstyle was adjusted for display in paper space, sets textHeight

Element el = vp.element();
ElementWallSF elSF = (ElementWallSF)el;
if( !elSF.bIsValid() ){
	return;
}

//Element coordsys
CoordSys csElSF = el.coordSys();
Vector3d vx = csElSF.vecX();
Vector3d vy = csElSF.vecY();
Vector3d vz = csElSF.vecZ();

//Used to align dimline
LineSeg lsEl = elSF.segmentMinMax();
Point3d ptElStart = lsEl.ptStart(); //this is the point on the front of the element, in the lower left corner.
Point3d ptElMid = lsEl.ptMid();
Point3d ptElEnd = lsEl.ptEnd(); //this is the point on the back of the element, in the upper right corner.

//Outline this wall
PLine plElSF = elSF.plOutlineWall();
Point3d arPtPl[] = plElSF.vertexPoints(TRUE);
	
Element arElConnected[] = elSF.getConnectedElements();

Point3d arPtDim[] = {ptElStart, ptElEnd};
for( int i=0;i<arElConnected.length();i++ ){
	Element elConnected = arElConnected[i];
	ElementWallSF elSFConnected = (ElementWallSF)elConnected;
	if( !elSFConnected.bIsValid() )continue;
	
	//CoordSys
	CoordSys csSFConnected = elSFConnected.coordSys();
	Vector3d vxConnected = csSFConnected.vecX();
	Vector3d vyConnected = csSFConnected.vecY();
	Vector3d vzConnected = csSFConnected.vecZ();
	
	//Outline other wall
	PLine plElSFConnected = elSFConnected.plOutlineWall();
	Point3d arPtPlConnected[] = plElSFConnected.vertexPoints(TRUE);

	int nNrOfPointsOnOutlineThisWall = 0;
	Point3d arPtOnOutlineThisWall[0];
	for( int j=0;j<arPtPlConnected.length();j++ ){
		Point3d pt = arPtPlConnected[j];
		pt.vis();
		Point3d ptOnPLine = plElSF.closestPointTo(pt);
		if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSF.isOn(pt) ){
			arPtOnOutlineThisWall.append(pt);
			nNrOfPointsOnOutlineThisWall++;
		}
	}
	int nNrOfPointsOnOutlineOtherWall = 0;
	for( int j=0;j<arPtPl.length();j++ ){
		Point3d pt = arPtPl[j];
		pt.vis();
		Point3d ptOnPLine = plElSFConnected.closestPointTo(pt);
		if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSFConnected.isOn(pt) ){
			nNrOfPointsOnOutlineOtherWall++;
		}
	}

	if( nNrOfPointsOnOutlineOtherWall == 0 && nNrOfPointsOnOutlineThisWall == 0 ){
		continue;
	}
	
	if( nNrOfPointsOnOutlineThisWall == 2 && nNrOfPointsOnOutlineOtherWall != 2 ){
		arPtDim.append(arPtOnOutlineThisWall);
	}
}

Point3d ptTop = ptElEnd; ptTop.transformBy(ms2ps);
Point3d ptBottom = ptElStart; ptBottom.transformBy(ms2ps);
if( _YW.dotProduct(ptTop - ptBottom) < 0 ){
	Point3d ptTmp = ptTop;
	ptTop = ptBottom;
	ptBottom = ptTmp;
}
Point3d ptDimLine;
if( nAlignment == 0 ){ //Horizontal top
	ptDimLine = ptTop + _YW * dOffset/dVpScale;
}
else{ //Horizontal bottom
	ptDimLine = ptBottom - _YW * dOffset/dVpScale;
}
ptDimLine.transformBy(ps2ms);
Vector3d vxDim = _XW;
Vector3d vyDim = _YW;
vxDim.transformBy(ps2ms);
vyDim.transformBy(ps2ms);

DimLine dimLine(ptDimLine, vxDim, vyDim);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dp.draw(dim);

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`*4`W`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`/F'P/_R)]A_VT_\`1C5HP_\`(Q7O_7I;_P#H<U9W@?\`Y$^P_P"V
MG_HQJT8?^1BO?^O2W_\`0YJ\R?Q2_KJ?64/X5+T7Y&_X;_Y'SPU_U]S?^DL]
M>W5XCX;_`.1\\-?]?<W_`*2SU[=79AO@/$S3_>'Z(****W/."BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Y_P`=_P#)//$O_8*NO_13
M5XEH/_(NZ9_UZ1?^@"O;?'?_`"3SQ+_V"KK_`-%-7B6@_P#(NZ9_UZ1?^@"N
M7%;(]C)_CEZ!IW_']J__`%]K_P"B(JW_``W_`,CYX:_Z^YO_`$EGK`T[_C^U
M?_K[7_T1%6_X;_Y'SPU_U]S?^DL]84_XB/1Q7^[3^?YGMU%%%>B?+!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`?,/@?_D3[#_MI_Z,:M&'_D8KW_KTM_\`T.:L
M[P/_`,B?8?\`;3_T8U:,/_(Q7O\`UZ6__H<U>9/XI?UU/K*'\*EZ+\C?\-_\
MCYX:_P"ON;_TEGKVZO$?#?\`R/GAK_K[F_\`26>O;J[,-\!XF:?[P_1!1116
MYYP4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'/^._\`
MDGGB7_L%77_HIJ\2T'_D7=,_Z](O_0!7MOCO_DGGB7_L%77_`**:O$M!_P"1
M=TS_`*](O_0!7+BMD>QD_P`<O0-._P"/[5_^OM?_`$1%6_X;_P"1\\-?]?<W
M_I+/6!IW_']J_P#U]K_Z(BK?\-_\CYX:_P"ON;_TEGK"G_$1Z.*_W:?S_,]N
MHHHKT3Y8****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#YA\#_`/(GV'_;3_T8U:,/
M_(Q7O_7I;_\`H<U9W@?_`)$^P_[:?^C&K1A_Y&*]_P"O2W_]#FKS)_%+^NI]
M90_A4O1?D;_AO_D?/#7_`%]S?^DL]>W5XCX;_P"1\\-?]?<W_I+/7MU=F&^`
M\3-/]X?H@HHHK<\X****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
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
MD8KW_KTM_P#T.:L[P/\`\B?8?]M/_1C5HP_\C%>_]>EO_P"AS5YD_BE_74^L
MH?PJ7HOR-_PW_P`CYX:_Z^YO_26>O;J\1\-_\CYX:_Z^YO\`TEGKVZNS#?`>
M)FG^\/T04445N><%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110!S_`([_`.2>>)?^P5=?^BFKQ+0?^1=TS_KTB_\`0!7MOCO_`))YXE_[
M!5U_Z*:O$M!_Y%W3/^O2+_T`5RXK9'L9/\<O0-._X_M7_P"OM?\`T1%6_P"&
M_P#D?/#7_7W-_P"DL]8&G?\`']J__7VO_HB*M_PW_P`CYX:_Z^YO_26>L*?\
M1'HXK_=I_/\`,]NHHHKT3Y8****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#YA\#_\
MB?8?]M/_`$8U:,/_`",5[_UZ6_\`Z'-6=X'_`.1/L/\`MI_Z,:M&'_D8KW_K
MTM__`$.:O,G\4OZZGUE#^%2]%^1O^&_^1\\-?]?<W_I+/7MU>(^&_P#D?/#7
M_7W-_P"DL]>W5V8;X#Q,T_WA^B"BBBMSS@HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`.?\`'?\`R3SQ+_V"KK_T4U>):#_R+NF?]>D7
M_H`KVWQW_P`D\\2_]@JZ_P#135XEH/\`R+NF?]>D7_H`KEQ6R/8R?XY>@:=_
MQ_:O_P!?:_\`HB*M_P`-_P#(^>&O^ON;_P!)9ZP-._X_M7_Z^U_]$15O^&_^
M1\\-?]?<W_I+/6%/^(CT<5_NT_G^9[=1117HGRP4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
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
MW9V)9C@`9)/``Z`"M"BX!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?,/@?
M_D3[#_MI_P"C&K1A_P"1BO?^O2W_`/0YJSO`_P#R)]A_VT_]&-6C#_R,5[_U
MZ6__`*'-7F3^*7]=3ZRA_"I>B_(W_#?_`"/GAK_K[F_])9Z]NKQ'PW_R/GAK
M_K[F_P#26>O;J[,-\!XF:?[P_1!1116YYP4444`%%%%`!1110`4444`%%%%`
M!1110`4444`?.6@_\B[IG_7I%_Z`*-._X_M7_P"OM?\`T1%1H/\`R+NF?]>D
M7_H`HT[_`(_M7_Z^U_\`1$5>6]V?7Q^&']=&;_AO_D?/#7_7W-_Z2SU[=7B/
MAO\`Y'SPU_U]S?\`I+/7MU=N&^`\'-/]X?H@HHHK<\X****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`^8?`__(GV'_;3_P!&-6C#_P`C%>_]>EO_
M`.AS5G>!_P#D3[#_`+:?^C&K1A_Y&*]_Z]+?_P!#FKS)_%+^NI]90_A4O1?D
M;_AO_D?/#7_7W-_Z2SU[=7B/AO\`Y'SPU_U]S?\`I+/7MU=F&^`\3-/]X?H@
MHHHK<\X****`"BBB@`HHHH`****`"BBB@`HHHH`****`/G+0?^1=TS_KTB_]
M`%&G?\?VK_\`7VO_`*(BHT'_`)%W3/\`KTB_]`%&G?\`']J__7VO_HB*O+>[
M/KX_##^NC-_PW_R/GAK_`*^YO_26>O;J\1\-_P#(^>&O^ON;_P!)9Z]NKMPW
MP'@YI_O#]$%%%%;GG!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`'S#X'_Y$^P_[:?^C&K1A_Y&*]_Z]+?_`-#FK.\#_P#(GV'_`&T_]&-6C#_R
M,5[_`->EO_Z'-7F3^*7]=3ZRA_"I>B_(W_#?_(^>&O\`K[F_])9Z]NKQ'PW_
M`,CYX:_Z^YO_`$EGKVZNS#?`>)FG^\/T04445N><%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`'SEH/\`R+NF?]>D7_H`HT[_`(_M7_Z^U_\`1$5&@_\`
M(NZ9_P!>D7_H`HT[_C^U?_K[7_T1%7EO=GU\?AA_71F_X;_Y'SPU_P!?<W_I
M+/7MU>(^&_\`D?/#7_7W-_Z2SU[=7;AO@/!S3_>'Z(****W/."BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`/F'P/\`\B?8?]M/_1C5HP_\C%>_
M]>EO_P"AS5G>!_\`D3[#_MI_Z,:M&'_D8KW_`*]+?_T.:O,G\4OZZGUE#^%2
M]%^1O^&_^1\\-?\`7W-_Z2SU[=7B/AO_`)'SPU_U]S?^DL]>W5V8;X#Q,T_W
MA^B"BBBMSS@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`^<M!_P"1=TS_
M`*](O_0!1IW_`!_:O_U]K_Z(BHT'_D7=,_Z](O\`T`4:=_Q_:O\`]?:_^B(J
M\M[L^OC\,/ZZ,W_#?_(^>&O^ON;_`-)9Z]NKQ'PW_P`CYX:_Z^YO_26>O;J[
M<-\!X.:?[P_1!1116YYP4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110!\P^!_P#D3[#_`+:?^C&K1A_Y&*]_Z]+?_P!#FK.\#_\`(GV'_;3_`-&-
M6C#_`,C%>_\`7I;_`/H<U>9/XI?UU/K*'\*EZ+\C?\-_\CYX:_Z^YO\`TEGK
MVZO$?#?_`"/GAK_K[F_])9Z]NKLPWP'B9I_O#]$%%%%;GG!1110`4444`%%%
M%`!1110`4444`%%%%`!1110!\Y:#_P`B[IG_`%Z1?^@"C3O^/[5_^OM?_1$5
M&@_\B[IG_7I%_P"@"C3O^/[5_P#K[7_T1%7EO=GU\?AA_71F_P"&_P#D?/#7
M_7W-_P"DL]>W5XCX;_Y'SPU_U]S?^DL]>W5VX;X#P<T_WA^B"BBBMSS@HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#YA\#_P#(GV'_`&T_]&-6
MC#_R,5[_`->EO_Z'-6=X'_Y$^P_[:?\`HQJT8?\`D8KW_KTM_P#T.:O,G\4O
MZZGUE#^%2]%^1O\`AO\`Y'SPU_U]S?\`I+/7MU>(^&_^1\\-?]?<W_I+/7MU
M=F&^`\3-/]X?H@HHHK<\X****`"BBB@`HHHH`****`"BBB@`HHHH`****`/G
M+0?^1=TS_KTB_P#0!1IW_']J_P#U]K_Z(BHT'_D7=,_Z](O_`$`4:=_Q_:O_
M`-?:_P#HB*O+>[/KX_##^NC-_P`-_P#(^>&O^ON;_P!)9Z]NKQ'PW_R/GAK_
M`*^YO_26>O;J[<-\!X.:?[P_1!1116YYP4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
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
MM+]XY/)AMVACCD7<&?:9'&Y@5R1C.P9S70><=A1112`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@#YA\#_\B?8?]M/_`$8U:,/_`",5[_UZ6_\`Z'-6
M=X'_`.1/L/\`MI_Z,:M&'_D8KW_KTM__`$.:O,G\4OZZGUE#^%2]%^1O^&_^
M1\\-?]?<W_I+/7MU>(^&_P#D?/#7_7W-_P"DL]>W5V8;X#Q,T_WA^B"BBBMS
MS@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`^<M!_Y%W3/^O2+_T`4:=_
MQ_:O_P!?:_\`HB*C0?\`D7=,_P"O2+_T`4:=_P`?VK_]?:_^B(J\M[L^OC\,
M/ZZ,W_#?_(^>&O\`K[F_])9Z]NKQ'PW_`,CYX:_Z^YO_`$EGKVZNW#?`>#FG
M^\/T04445N><%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?,/@
M?_D3[#_MI_Z,:M&'_D8KW_KTM_\`T.:L[P/_`,B?8?\`;3_T8U:,/_(Q7O\`
MUZ6__H<U>9/XI?UU/K*'\*EZ+\C?\-_\CYX:_P"ON;_TEGKVZO$?#?\`R/GA
MK_K[F_\`26>O;J[,-\!XF:?[P_1!1116YYP4444`%%%%`!1110`4444`%%%%
M`!1110`4444`?.6@_P#(NZ9_UZ1?^@"C3O\`C^U?_K[7_P!$14:#_P`B[IG_
M`%Z1?^@"C3O^/[5_^OM?_1$5>6]V?7Q^&']=&;_AO_D?/#7_`%]S?^DL]>W5
MXCX;_P"1\\-?]?<W_I+/7MU=N&^`\'-/]X?H@HHHK<\X****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`^8?`_P#R)]A_VT_]&-6C#_R,5[_UZ6__
M`*'-6=X'_P"1/L/^VG_HQJT8?^1BO?\`KTM__0YJ\R?Q2_KJ?64/X5+T7Y&_
MX;_Y'SPU_P!?<W_I+/7MU>(^&_\`D?/#7_7W-_Z2SU[=79AO@/$S3_>'Z(**
M**W/."BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#YRT'_`)%W3/\`KTB_
M]`%&G?\`']J__7VO_HB*C0?^1=TS_KTB_P#0!1IW_']J_P#U]K_Z(BKRWNSZ
M^/PP_KHS?\-_\CYX:_Z^YO\`TEGKVZO$?#?_`"/GAK_K[F_])9Z]NKMPWP'@
MYI_O#]$%%%%;GG!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'S
M#X'_`.1/L/\`MI_Z,:M&'_D8KW_KTM__`$.:L[P/_P`B?8?]M/\`T8U:,/\`
MR,5[_P!>EO\`^AS5YD_BE_74^LH?PJ7HOR-_PW_R/GAK_K[F_P#26>O;J\1\
M-_\`(^>&O^ON;_TEGKVZNS#?`>)FG^\/T04445N><%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`'SEH/_`"+NF?\`7I%_Z`*-._X_M7_Z^U_]$14:#_R+
MNF?]>D7_`*`*-._X_M7_`.OM?_1$5>6]V?7Q^&']=&;_`(;_`.1\\-?]?<W_
M`*2SU[=7B/AO_D?/#7_7W-_Z2SU[=7;AO@/!S3_>'Z(****W/."BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`/F'P/_`,B?8?\`;3_T8U:,/_(Q
M7O\`UZ6__H<U9W@?_D3[#_MI_P"C&K1A_P"1BO?^O2W_`/0YJ\R?Q2_KJ?64
M/X5+T7Y&_P"&_P#D?/#7_7W-_P"DL]>W5XCX;_Y'SPU_U]S?^DL]>W5V8;X#
MQ,T_WA^B"BBBMSS@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`^<M!_Y%
MW3/^O2+_`-`%&G?\?VK_`/7VO_HB*C0?^1=TS_KTB_\`0!1IW_']J_\`U]K_
M`.B(J\M[L^OC\,/ZZ,W_``W_`,CYX:_Z^YO_`$EGKVZO$?#?_(^>&O\`K[F_
M])9Z]NKMPWP'@YI_O#]$%%%%;GG!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`'S#X'_P"1/L/^VG_HQJT8?^1BO?\`KTM__0YJQO"U_9Z7X=M[
M'4+N"TO('E2:WN)!')&PD;(9200?8U;BUK2AKUW(=3L@C6T"AO/7!(:7(SGM
MD?F*\V<7S2T_JY]31J0]E3UZ+\CK?#?_`"/GAK_K[F_])9Z]NKPOP;=VVI>/
M=!%A<171@GEEF\AP_EI]GE7<V.@W,HR>,L!W%>Z5UX=6@>-F;3Q#:[(****W
M//"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#YRT'_D7=,_Z](O\`T`4:
M=_Q_:O\`]?:_^B(J-!_Y%W3/^O2+_P!`%&G?\?VK_P#7VO\`Z(BKRWNSZ^/P
MP_KHS?\`#?\`R/GAK_K[F_\`26>O;J\1\-_\CYX:_P"ON;_TEGKVZNW#?`>#
MFG^\/T04445N><%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'SEH/_(NZ
M9_UZ1?\`H`HT[_C^U?\`Z^U_]$14:#_R+NF?]>D7_H`HT[_C^U?_`*^U_P#1
M$5>6]V?7Q^&']=&;_AO_`)'SPU_U]S?^DL]>W5XCX;_Y'SPU_P!?<W_I+/7M
MU=N&^`\'-/\`>'Z(****W/."BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M#YRT'_D7=,_Z](O_`$`4:=_Q_:O_`-?:_P#HB*C0?^1=TS_KTB_]`%&G?\?V
MK_\`7VO_`*(BKRWNSZ^/PP_KHS?\-_\`(^>&O^ON;_TEGKVZO$?#?_(^>&O^
MON;_`-)9Z]NKMPWP'@YI_O#]$%%%%;GG!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110!\Y:#_R+NF?]>D7_H`HT[_C^U?_`*^U_P#1$5%%>6]V?7Q^&']=
M&;_AO_D?/#7_`%]S?^DL]>W445VX;X#P<T_WA^B"BBBMSS@HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
-HHH`****`"BBB@#_V0``
`

#End
