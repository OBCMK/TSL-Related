#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
23.02.2009  -  version 1.6




#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 6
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
* date: 21.02.2008
* version 0.1: Pilot version
* date: 02.07.2008
* version 0.2: Change layer to T1
* date: 19.08.2008
* version 1.3: Change position of frame nail.
* date: 21.08.2008
* version 1.4: Change position of frame nail.
* date: 29.08.2008
* version 1.5:	Add fixed tooling indexes
* date: 23.02.2009
* version 1.6:	Change color
*
*/


int arNIndex[0];
arNIndex.append(1);
arNIndex.append(12);
arNIndex.append(13);
arNIndex.append(14);
arNIndex.append(123);
arNIndex.append(134);
arNIndex.append(1234);
arNIndex.append(2);
arNIndex.append(23);
arNIndex.append(234);
arNIndex.append(3);
arNIndex.append(34);
arNIndex.append(4);

PropInt nIndex(0, arNIndex, T("Tooling index"),1);
nIndex.setReadOnly(TRUE);

Display dp(3);

Element el = _Beam0.element();
_Pt0.visualize();

Map itemMap = Map();
itemMap.setInt("INDEX",nIndex);
itemMap.setString("VERSION", "v1.6");
ElemItem elemItem(0, T("HSB_FRAMENAIL"), _Pt0, el.vecZ(), itemMap);
elemItem.setShow(_kNo);
el.addTool(elemItem);

Point3d arPtNail[0];
String sNailPositions = _Map.getString("NailPositions");
int i=0;
while( TRUE ){
	String sNailPosition = sNailPositions.token(i);
	if( sNailPosition == "" )break;
	
	double dNailPosition = sNailPosition.atof();
	arPtNail.append( _Pt0 + _Z1 * U(44) + el.vecZ() * dNailPosition );
	
	if( i>50)break;
	i++;
}

if( arPtNail.length() == 0 ){
	eraseInstance();
	return;
}

for( int i=0;i<arPtNail.length();i++ ){
	Point3d ptNail = arPtNail[i];

	PLine plNail1(ptNail - (_X1 + _Y1) * U(10), ptNail +(_X1 + _Y1) * U(10));
	PLine plNail2(ptNail - (_X1 - _Y1) * U(10), ptNail + (_X1 - _Y1) * U(10));
	PLine plNail3(ptNail , ptNail - _X0 * U(100));
	dp.draw(plNail2);
	dp.draw(plNail1);
	dp.draw(plNail3);
}

assignToElementGroup(el,TRUE,1,'T');






#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!:P&%`!0`4`%`!0`4`%`!0
ME<&[!5I6(;N%,04`%`!0`4`%`!0`4`.0\XJ9.PTKDNTU',AV8ZH+"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*U:""@`H`*`"
M@`H`*`"J4>Y+D%42%`!0`4`%`!0`4`%`!0`4`%#5QIV)HVW#!ZBL&K%CZ0PH
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6@@H
M`*`"@`H`*:5Q-V"J2L2W<*8@H`*`"@`H`*`"@`H`*`"@`H`*``'!S0!*#D9J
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
9@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0`H
`





#End
