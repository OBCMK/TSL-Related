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
* Revised: Anno Sportel 051028
* Change:  First revision
*
*/

String arSAlign[] = {
	"Left",
	"Center",
	"Right"
};
int arNAlign[] = {
	-1,
	0,
	1
};
PropString sFlagX(0,arSAlign, T("Align in X direction"),1);
PropString sFlagY(1,arSAlign, T("Align in Y direction"),1);
int nFlagX = arNAlign[ arSAlign.find(sFlagX,1) ];
int nFlagY = arNAlign[ arSAlign.find(sFlagY,1) ];

PropString sDimStyle(2,_DimStyles,T("Dimstyle"));

if( _bOnInsert ){
	_Pt0 = getPoint(T("Select postion for text"));
	_Viewport.append(getViewport(T("Select viewport where wall is shown")));
	
	showDialog();
	return;
}

if( _Viewport.length() == 0 ){ eraseInstance(); return; }

Viewport vp =_Viewport[0];
Element el = vp.element();

if( !el.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Display dp(-1);
dp.dimStyle(sDimStyle);

dp.draw( el.code(), _Pt0, _XW, _YW, nFlagX, nFlagY );


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$2`9`#`2(``A$!`Q$!_\0`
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@"C9_P#(0U#_
M`*Z)_P"@+1?_`/'SIW_7S_[3>BS_`.0CJ/\`UT3_`-`6B_\`^/G3O^OG_P!I
MO0!>KP_]I-BN@Z%@D?Z5)T_W17N%>'?M*_\`(!T+_KZD_P#010!POP:=C+K.
M6)^6'O[M7JX)R.3UKR;X,_ZW6?\`=A_FU>L#[P^M`'JM%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`%&S_`.0CJ/\`UT3_`-`6
MB_\`^/G3O^OG_P!IO19_\A'4?^NB?^@+1?\`_'SIW_7S_P"TWH`O5X=^TK_R
M`="_Z^I/_017N->'?M*_\@'0O^OJ3_T$4`<'\&?];K/^[#_-J]8'WA]:\G^#
M/^MUG_=A_FU>L#[P^M`'JM%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`%&S_Y".H_]=$_]`6B__P"/G3O^OG_VF]%G_P`A'4?^
MNB?^@+1?_P#'SIW_`%\_^TWH`O5X=^TK_P`@'0O^OJ3_`-!%>XUX=^TK_P`@
M'0O^OJ3_`-!%`'!_!G_6ZS_NP_S:O6!]X?6O)_@S_K=9_P!V'^;5ZP/O#ZT`
M>JT444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`4
M;/\`Y".H_P#71/\`T!:+_P#X^=._Z^?_`&F]%G_R$=1_ZZ)_Z`M%_P#\?.G?
M]?/_`+3>@"]7AW[2O_(!T+_KZD_]!%>XUX=^TK_R`="_Z^I/_010!P?P9_UN
ML_[L/\VKU@?>'UKR?X,_ZW6?]V'^;5ZP/O#ZT`>JT444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`4;/_D(ZC_UT3_T!:+__`(^=
M._Z^?_:;T6?_`"$=1_ZZ)_Z`M%__`,?.G?\`7S_[3>@"]7AW[2O_`"`="_Z^
MI/\`T$5[C7AW[2O_`"`="_Z^I/\`T$4`<'\&?];K/^[#_-J]8'WA]:\G^#/^
MMUG_`'8?YM7K`^\/K0!ZK1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110!1L_P#D(ZC_`-=$_P#0%HO_`/CYT[_KY_\`:;T6?_(1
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
5`]!1@>@HHH`,#T%*`,C@444`?__9
`
#End
