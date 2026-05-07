#Version 7
#BeginDescription







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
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
* Revised: Anno Sportel 060802 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060822 (v1.1)
* Change: Add extension lines
*
* Revised: Anno Sportel 060823 (v1.2)
* Change: Correct error if opening is over the edge of the sheet
*
* Revised: Anno Sportel 061010 (v1.3)
* Change: Dimension self made opening too
*
* Revised: Anno Sportel 061130 (v1.4)
* Change: Update sort error on maximum points of sheet
*
* Revised: Anno Sportel 070221 (v1.5)
* Change: Use getSlice instead of extractContactFaceInPlane
*
*/

double dEps = Unit(0.01,"mm");

int arNZone[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nZoneProp(0,arNZone, T("Zone"));
int nZone = nZoneProp;
if( nZone > 5 ){
	nZone = -(nZoneProp - 5);
}

PropDouble dOffset(0,U(100), T("Offset"));

PropString sDimStyle(0,_DimStyles, T("Dim style"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	showDialogOnce();
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];
Element el = vp.element();
CoordSys csEl = el.coordSys();
 
if( !el.bIsValid() )return;

Display dp(-1);

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
double dScale = ps2ms.scale();
dp.dimStyle(sDimStyle,dScale); 

Sheet arSh[] = el.sheet();
Sheet arShToDim[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() != nZone )continue;
	if( sh.bIsDummy() )continue;
	arShToDim.append(sh);
	
	PlaneProfile ppSh = sh.realBody().getSlice(Plane(sh.ptCen(), el.vecZ()));
	ppSh.vis();
	PLine arPl[] = ppSh.allRings();
	int arNPlIsRing[] = ppSh.ringIsOpening();

	Point3d ptReference = sh.envelopeBody().ptCen();

	Point3d arPtSh[0];	
	for( int j=0;j<arPl.length();j++ ){
		PLine pl = arPl[j];
		
		//if( arNPlIsRing[j] ){pl.vis(1);continue;}
		
		arPtSh.append(pl.vertexPoints(TRUE));
	}
	
	Point3d arPtRight[0];
	Point3d arPtLeft[0];
	Point3d arPtTop[0];
	Point3d arPtBottom[0];
	
	for( int j=0;j<arPtSh.length();j++ ){
		Point3d pt = arPtSh[j];
		
		if( csEl.vecX().dotProduct(pt - ptReference) > 0 ){
			arPtRight.append(pt);
		}
		else{
			arPtLeft.append(pt);
		}
		
		if( csEl.vecY().dotProduct(pt - ptReference) > 0 ){
			arPtTop.append(pt);
		}
		else{
			arPtBottom.append(pt);
		}
	}
	
	int bDXSet = FALSE;
	double dMinX;
	double dMaxX;
	Point3d arPtMinX[0];
	Point3d arPtMaxX[0];
	
	int bDYSet = FALSE;
	double dMinY;
	double dMaxY;
	Point3d arPtMinY[0];
	Point3d arPtMaxY[0];
	for( int j=0;j<arPtSh.length();j++ ){
		Point3d pt = arPtSh[j];
		
		double dDX = el.vecX().dotProduct(pt - el.ptOrg());
		if( !bDXSet ){
			bDXSet = TRUE;
			dMinX = dDX;
			dMaxX = dDX;
			arPtMinX.append(pt);
			arPtMaxX.append(pt);
		}
		else{
			if( abs(dMinX - dDX) < dEps  ){
				arPtMinX.append(pt);
			}
			if( (dMinX - dDX) > dEps ){
				arPtMinX.setLength(0);
				arPtMinX.append(pt);
				dMinX = dDX;
			}
			if( abs(dDX - dMaxX) < dEps ){
				arPtMaxX.append(pt);
			}
			if( (dDX - dMaxX) > dEps ){
				arPtMaxX.setLength(0);
				arPtMaxX.append(pt);
				dMaxX = dDX;
			}
		}
		
		double dDY = el.vecY().dotProduct(pt - el.ptOrg());
		if( !bDYSet ){
			bDYSet = TRUE;
			dMinY = dDY;
			dMaxY = dDY;
			arPtMinY.append(pt);
			arPtMaxY.append(pt);
		}
		else{
			if( abs(dMinY - dDY) < dEps  ){
				arPtMinY.append(pt);
			}
			if( (dMinY - dDY) > dEps ){
				arPtMinY.setLength(0);
				arPtMinY.append(pt);
				dMinY = dDY;
			}
			if( abs(dDY - dMaxY) < dEps ){
				arPtMaxY.append(pt);
			}
			if( (dDY - dMaxY) > dEps ){
				arPtMaxY.setLength(0);
				arPtMaxY.append(pt);
				dMaxY = dDY;
			}
		}
	}
	
	Line lnSortY(el.ptOrg(),el.vecY());
	//MinX
	arPtMinX = lnSortY.orderPoints(arPtMinX);
	if( arPtMinX.length() == 0 )reportWarning(T("\nLET OP: geen punten aan de linkerkant gevonden"));
	
	Point3d ptMinXMinY = arPtMinX[0];
	Point3d ptMinXMaxY = arPtMinX[arPtMinX.length() -1];
	
	//MaxX
	arPtMaxX = lnSortY.orderPoints(arPtMaxX);
	if( arPtMaxX.length() == 0 )reportWarning(T("\nLET OP: geen punten aan de rechterkant gevonden"));
	
	Point3d ptMaxXMinY = arPtMaxX[0];
	Point3d ptMaxXMaxY = arPtMaxX[arPtMaxX.length() -1];
	
	Line lnSortX(el.ptOrg(),el.vecX());
	//MinY
	arPtMinY = lnSortX.orderPoints(arPtMinY);
	if( arPtMinY.length() == 0 )reportWarning(T("\nLET OP: geen punten aan de onderkant gevonden"));
	
	Point3d ptMinYMinX = arPtMinY[0];
	Point3d ptMinYMaxX = arPtMinY[arPtMinY.length() -1];
	
	//MaxY
	arPtMaxY = lnSortX.orderPoints(arPtMaxY);
	if( arPtMaxY.length() == 0 )reportWarning(T("\nLET OP: geen punten aan de bovenkant gevonden"));
	
	Point3d ptMaxYMinX = arPtMaxY[0];
	Point3d ptMaxYMaxX = arPtMaxY[arPtMaxY.length() -1];
	
	
	//Dimension lines
	//Left
	Point3d arPtDimLeft[] = {
		ptMinYMinX,
		ptMinXMinY,
		ptMinXMaxY,
		ptMaxYMinX
	};
	arPtDimLeft.append(arPtLeft);
	
	Line lnDimLeft(ptMinXMinY - el.vecX() * dOffset, el.vecY());
	
	//arPtDimLeft = lnDimLeft.projectPoints(arPtDimLeft);
	arPtDimLeft = lnDimLeft.orderPoints(arPtDimLeft,U(.1));
	Point3d arPtDimTmp[0];
	for( int j=1;j<arPtDimLeft.length();j++ ){
		Point3d ptPrev = arPtDimLeft[j-1];
		Point3d ptThis = arPtDimLeft[j];
		if( j==1 ){
			arPtDimTmp.append(ptPrev);
		}
		if( abs(el.vecY().dotProduct(ptThis - ptPrev)) > U(.1) ){
			arPtDimTmp.append(ptThis);
		}
	}
	arPtDimLeft = arPtDimTmp;
	arPtDimTmp.setLength(0);
	
	if( arPtDimLeft.length() > 2 ){
		DimLine dimLineLeft(ptMinXMinY - el.vecX() * dOffset, el.vecY(), -el.vecX());
		Dim dimLeft(dimLineLeft, arPtDimLeft, "<>","<>", _kDimDelta, _kDimNone);
		dimLeft.transformBy(ms2ps);
		dp.draw(dimLeft);
	}
	
	//Right
	Point3d arPtDimRight[] = {
		ptMinYMaxX,
		ptMaxXMinY,
		ptMaxXMaxY,
		ptMaxYMaxX
	};
	arPtDimRight.append(arPtRight);
	
	Line lnDimRight(ptMaxXMinY + el.vecX() * dOffset, el.vecY());
	//arPtDimRight = lnDimRight.projectPoints(arPtDimRight);
	arPtDimRight = lnDimRight.orderPoints(arPtDimRight,U(.1));
	for( int j=1;j<arPtDimRight.length();j++ ){
		Point3d ptPrev = arPtDimRight[j-1];
		Point3d ptThis = arPtDimRight[j];
		
		if( j==1 ){
			arPtDimTmp.append(ptPrev);
		}
		
		int bPtAllreadyDimmed = FALSE;
		if( j!=(arPtDimRight.length() - 1) ){
			for( int k=0;k<arPtLeft.length();k++ ){
				Point3d ptL = arPtLeft[k];
				if( abs(el.vecY().dotProduct(ptThis - ptL)) < U(.1) ){
					//Point is dimmed at left side
					bPtAllreadyDimmed = TRUE;
					break;
				}
			}
			if( bPtAllreadyDimmed ) continue;
		}
		
		if( abs(el.vecY().dotProduct(ptThis - ptPrev)) > U(.1) ){
			arPtDimTmp.append(ptThis);
		}
	}
	arPtDimRight = arPtDimTmp;
	arPtDimTmp.setLength(0);
	
	if( arPtDimRight.length() > 2 ){
		DimLine dimLineRight(ptMaxXMinY + el.vecX() * dOffset, el.vecY(), -el.vecX());
		Dim dimRight(dimLineRight, arPtDimRight, "<>","<>", _kDimDelta, _kDimNone);
		dimRight.transformBy(ms2ps);
		dp.draw(dimRight);
	}
		
	//Bottom
	Point3d arPtDimBottom[] = {
		ptMinXMinY,
		ptMinYMinX,
		ptMinYMaxX,
		ptMaxXMinY
	};
	arPtDimBottom.append(arPtBottom);
	
	Line lnDimBottom(ptMinYMinX - el.vecY() * dOffset, el.vecX());
	//arPtDimBottom = lnDimBottom.projectPoints(arPtDimBottom);
	arPtDimBottom = lnDimBottom.orderPoints(arPtDimBottom,U(.1));
	for( int j=1;j<arPtDimBottom.length();j++ ){
		Point3d ptPrev = arPtDimBottom[j-1];
		Point3d ptThis = arPtDimBottom[j];
		if( j==1 ){
			arPtDimTmp.append(ptPrev);
		}
		if( abs(el.vecX().dotProduct(ptThis - ptPrev)) > U(.1) ){
			arPtDimTmp.append(ptThis);
		}
	}
	arPtDimBottom = arPtDimTmp;
	arPtDimTmp.setLength(0);

	if( arPtDimBottom.length() > 2 ){
		DimLine dimLineBottom(ptMinYMinX - el.vecY() * dOffset, el.vecX(), el.vecY());
		Dim dimBottom(dimLineBottom, arPtDimBottom, "<>","<>", _kDimDelta, _kDimNone);
		dimBottom.transformBy(ms2ps);
		dp.draw(dimBottom);
	}

	//Top
	Point3d arPtDimTop[] = {
		ptMinXMaxY,
		ptMaxYMinX,
		ptMaxYMaxX,
		ptMaxXMaxY
	};
	arPtDimTop.append(arPtTop);
	
	Line lnDimTop(ptMaxYMinX + el.vecY() * dOffset, el.vecX());
	//arPtDimTop = lnDimTop.projectPoints(arPtDimTop);
	arPtDimTop = lnDimTop.orderPoints(arPtDimTop,U(.1));
	for( int j=1;j<arPtDimTop.length();j++ ){
		Point3d ptPrev = arPtDimTop[j-1];
		Point3d ptThis = arPtDimTop[j];
		
		if( j==1 ){
			arPtDimTmp.append(ptPrev);
		}		
		
		int bPtAllreadyDimmed = FALSE;
		if( j!=(arPtDimTop.length() - 1) ){
			for( int k=0;k<arPtBottom.length();k++ ){
				Point3d ptB = arPtBottom[k];
				if( abs(el.vecX().dotProduct(ptThis - ptB)) < U(.1) ){
					//Point is dimmed at left side
					bPtAllreadyDimmed = TRUE;
					break;
				}
			}
			if( bPtAllreadyDimmed ) continue;
		}
		
		if( abs(el.vecX().dotProduct(ptThis - ptPrev)) > U(.1) ){
			arPtDimTmp.append(ptThis);
		}
	}
	arPtDimTop = arPtDimTmp;
	arPtDimTmp.setLength(0);
	
	if( arPtDimTop.length() > 2 ){
		DimLine dimLineTop(ptMaxYMinX + el.vecY() * dOffset, el.vecX(), el.vecY());
		Dim dimTop(dimLineTop, arPtDimTop, "<>","<>", _kDimDelta, _kDimNone);
		dimTop.transformBy(ms2ps);
		dp.draw(dimTop);
	}
}

/*
PlaneProfile ppZn = el.profNetto(nZone);
PLine arPlZn[] = ppZn.allRings();
int arNRingIsOpening[] = ppZn.ringIsOpening();

for( int i=0;i<arPlZn.length();i++ ){
	PLine pl = arPlZn[i];
	int bRingIsOpening = arNRingIsOpening[i];
	
	if( bRingIsOpening ){
	pl.vis(10);
		Point3d arPtDimOpH[0];
		Point3d arPtDimOpV[0];
		
		Body bdOp(pl,el.vecZ()*U(1000),0);
		Point3d ptOpCen = bdOp.ptCen();
		
		arPtDimOpH.append(bdOp.extremeVertices(el.vecX()));
		arPtDimOpV.append(bdOp.extremeVertices(el.vecY()));
		
		Point3d arPtOpening[] = pl.vertexPoints(TRUE);
		
		for( int j=0;j<arShToDim.length();j++ ){
			Sheet sh = arShToDim[j];
			
			Body bdSh = sh.envelopeBody();
			if( bdOp.hasIntersection(bdSh) ){
				arPtDimOpH.append(bdSh.extremeVertices(el.vecX()));
				arPtDimOpV.append(bdSh.extremeVertices(el.vecY()));
			}
		}
		
		//dimlines opening
		Point3d arPtDimTmp[0];
		Line lnDimOpH(ptOpCen, el.vecX());
		//arPtDimOpH = lnDimOpH.projectPoints(arPtDimOpH);
		arPtDimOpH = lnDimOpH.orderPoints(arPtDimOpH,U(.1));
		for( int i=1;i<arPtDimOpH.length();i++ ){
			Point3d ptPrev = arPtDimOpH[i-1];
			Point3d ptThis = arPtDimOpH[i];
			if( i==1 ){
				arPtDimTmp.append(ptPrev);
			}
			if( abs(el.vecX().dotProduct(ptThis - ptPrev)) > U(.1) ){
				arPtDimTmp.append(ptThis);
			}
		}
		arPtDimOpH = arPtDimTmp;
		arPtDimTmp.setLength(0);

		DimLine dimLineOpH(ptOpCen,el.vecX(),el.vecY());
		Dim dimOpH(dimLineOpH, arPtDimOpH, "<>","<>", _kDimDelta, _kDimNone);
		dimOpH.transformBy(ms2ps);
		dp.draw(dimOpH);
		
		Line lnDimOpV(ptOpCen, el.vecY());
		//arPtDimOpV = lnDimOpV.projectPoints(arPtDimOpV);
		arPtDimOpV = lnDimOpV.orderPoints(arPtDimOpV,U(.1));
		for( int i=1;i<arPtDimOpV.length();i++ ){
			Point3d ptPrev = arPtDimOpV[i-1];
			Point3d ptThis = arPtDimOpV[i];
			if( i==1 ){
				arPtDimTmp.append(ptPrev);
			}
			if( abs(el.vecY().dotProduct(ptThis - ptPrev)) > U(.1) ){
				arPtDimTmp.append(ptThis);
			}
		}
		arPtDimOpV = arPtDimTmp;
		arPtDimTmp.setLength(0);

		DimLine dimLineOpV(ptOpCen,el.vecY(),-el.vecX());
		Dim dimOpV(dimLineOpV, arPtDimOpV, "<>","<>", _kDimDelta, _kDimNone);
		dimOpV.transformBy(ms2ps);
		dp.draw(dimOpV);
	}
}

*/




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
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
MHH`****`"BBB@`--1@RY!S231K-"\3%@KJ5)1BIP?0CD'W'-9=MX?MX(V#7-
M_(S.69C>2*,D]E5@JCV``H`UZ*S_`.QK7_GK??\`@?/_`/%T?V-:_P#/6^_\
M#Y__`(N@#0K&\47MQI^@RW%JZI*'C3>Q`"AI%5FR00,`DY((&,D'%6?[&M?^
M>M]_X'S_`/Q=(=%M3_RUOO\`P/G_`/BZ35U8NG)1FI-72Z'G7_"5>(?*NI3?
M11XT^2X!E6,JFU(]A`7DNSEP"V%;<K*"/EKU&WECF@CEC=71U#*RG(((Z@U2
M_L.T_P">M]_X'3?_`!=*-%M1_P`M;[_P/G_^+J(0<=W<WQ.(A62Y8*-NQHT5
MG_V-:_\`/6^_\#Y__BZ/[&M?^>M]_P"!\_\`\76ARFA4<DJQO&K=9&VK]<$_
MT-4_[&M?^>M]_P"!\_\`\74$^A0/)`RS7F$DW-F^FSC:PX^;U(H&K=36/2N`
MUG7KR/6KZVLM>M8H56-LRR1J(G#-OCW["%8JI.&#$X)&`,5V']BVO_/6^_\`
M`^?_`.+IO]B6G_/6^_\``Z;_`.+J9Q<EHS:A5C3E>4;_`->C.:\':SJNHZM<
M17;7#P"`2'SEB!B)<[`?+_B*8+*0"&!Z`@5V-U<1VEI-<RG$<2,['&>`,FJG
M]B6O_/6^_P#`Z?\`^+JMJ.@17.FW4$,MWYLD+HGF7TQ7)!`S\QX_"B*<5:]P
MK5(U:G,H\J[(VATHI%R%&:6J,`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`*RO$7_(-A_P"OZS_]*8ZU:RO$7_(-A_Z_K/\`]*8Z`+<LB1WT)=@`8GZ_
M5:CFBLIYC*TKJY4*3'.Z9`R1]TCU-3,/]/B_ZY/_`#6IS@4M1:E.-;6#<4GD
M)(Q\\[O_`.A$U'$MH+=3MB#[1SM&<UH8%&*5GW(E#FW,Z^-NVFW2IL+M$^`!
MR3@TU`!.\A>$[AC/&2,]#U[>^/:M/%+@4US(F5&[N9@VSVIAN3%M8X*ANW']
M?TQ4EBT)O+M8P=PV9;.01MX'\_SJ_@53ME3^T+T@GS,ID=L8X_K3NWN5"GRE
MRBBB@T"BBB@`HK@->^),NBZ[>:8NCI.+=E7S3=E-V55NFPX^]ZUG?\+<G_Z`
M$?\`X''_`.-5JJ%1JZ1#J16ESU"BO+_^%N3_`/0`C_\``X__`!JC_A;D_P#T
M`(__``./_P`:I_5ZO\H>TAW/4**\O_X6Y/\`]`"/_P`#C_\`&J/^%N3_`/0`
MC_\``X__`!JCZO5[![2'<]0HKR__`(6Y/_T`(_\`P./_`,:H_P"%N3_]`"/_
M`,#C_P#&J/J]7^4/:0[GJ%%>7_\`"W)_^@!'_P"!Q_\`C5'_``MR?_H`1_\`
M@<?_`(U1]7J_RA[2'<]0HKR__A;D_P#T`(__``./_P`:H_X6Y/\`]`"/_P`#
MC_\`&J/J]7^4/:0[GJ%%>7_\+<G_`.@!'_X''_XU1_PMR?\`Z`$?_@<?_C5'
MU>K_`"A[2'<]0HKR_P#X6Y/_`-`"/_P./_QJM7PY\19->URWTU])6V$P;$BW
M7F8(4MTV#T]:4J%2*NT"J1;LF=W1116184444`%%%,E\SRF,2JS@':&;`)[9
M.#C\J`'T5F6MUJ<]Q)')9VB)%($=ENF8_=#<#RQGAAW%:=`VK!1110(****`
M"BBB@`HHHH`****`"BBB@`K*\1?\@V'_`*_K/_TICK5K*\1?\@V'_K^L_P#T
MICH`O-_Q_P`7_7)_YK4S=#4+?\?\7_7)_P":U%>WXM'5#:W4VX9S#$7`^N*!
M-V*6G&Z$I"&3[)D$"<_.,ERP'T.P#J-HX-4KJXU62_GM/-6*"281^<LB@JNS
M(5!G/F'/4^@^7'-0027#0:=&--N8I8[L/("9&559CDAV7/?H<<$CI5G48I9-
M1'E2*%BNTF($+L21&!@D#`X(.:PK.R1I@VFW?L:6@337&C0R3N7DW.I)96/#
M$`$J2,C&/7UYS6E5#1H3!I<4;$%@6R1&4!Y/8\U?K2G\""K;G=NX53MD`U&]
M?>"24&WN,+U_'/Z5<JI;1D:A>RY&UBBCZA?_`*]606Z***`"BBB@#P?QO_R/
M&K_]=4_]%)6#6]XW_P"1XU?_`*ZI_P"BDK!KVZ/\./H<-3XF%%%%:D!1112Z
MC"BBBF(****`"BBB@`HHHH`*Z7X?_P#([Z=_VT_]%M7-5TOP_P#^1WT[_MI_
MZ+:L<1_"D73^-'N-%%%>*=P4444`%96H>(=/TR[2UN9)?/<`JD5O)*3G./NJ
M>3M;`Z_*?0UJUPWBN[N8/$-O'8ZG/:326X5T@TY;AW)8[%!*]P)3C=P(R<5%
M27*KG1A:*K5.67]?<G^1T^D74-ZMU=6[[X9I$DC;!&5,49!P?:M*L'PC@:(@
M5U<;(<,B;`?W$?(7`Q],5O52=U<RJ149N*Z!1113("BBB@`HHHH`****`"BB
MB@`HHHH`*RO$7_(-A_Z_K/\`]*8ZU:RO$7_(-A_Z_K/_`-*8Z`+K_P#'_%_U
MR?\`FM9.E>)#JVKW5G%92I#;L1]H8@I)@XRI&1^!(ZUK/_Q_Q?\`7)_YK7$E
MKGPIJ<[;1'8DJL0*;D\O<2!NR#NY;J>_>@QJS<;/IU.CNO$"66MQZ?<1",2E
M5BD,@^<L<`!>N<Y_(FID2Z-[>FWFB1?-&0\1)SL7N"*Y/3;.7Q1KZ:E?PJ?L
M[QO$ZC`CV'<%4\DY.">>A/L*M^(-62UU6>")Y(2VU9RK-\X*YP./EX_B^M8U
M9))-G1@N>JY6^1U]G*9K8.9HY3N92\8PI()'J?3%3U1T<Q'2H!!$D40!541]
MX&#CKW/K[U>K2.R"6DF%4K9&&I7TF/E;8H/N%Y_F*NU2M@_]I7Q.=GR8],XY
M_I5$EVBBB@`HHHH`\'\;_P#(\:O_`-=4_P#125@UO>-_^1XU?_KJG_HI*P:]
MNC_#CZ'#4^)A1116I`4444NHPHHHIB"BBB@`HHHH`****`"NE^'_`/R.^G?]
MM/\`T6U<U4UI>WFG7<5W873VUS$3MD158C((/#`CH3VK.K%S@XKJ5!VDFSZ0
MHKP;_A-_%O\`T,-Q_P"`UO\`_&Z/^$W\6_\`0PW'_@-;_P#QNO.^IU#I]O$]
MYHKP;_A-_%O_`$,-Q_X#6_\`\;J*X\=^+H;:65?$$Y*(6`-M;XX'_7.D\'40
M_;1/?JB-O$93+Y:>85V[]HSM],^E2CI2,"1P<5RFI1TR&.W>\AA18XHYE1$0
M8"J(HP`!V%7ZH62-]JU#YV_X^!Z?\\TJ_0-A1110(****`"BBB@`HHHH`***
M*`"BBB@`K*\1?\@V'_K^L_\`TICK5K*\1?\`(-A_Z_K/_P!*8Z`+S_\`'_%_
MUR?^:UY9=>-]4MX?%T;ZJB75K=)'8(R1Y"^<P8`$?-\H'7.*]2?_`(_XO^N3
M_P`UKS*U\(^%_%7B/6U2;6([FWN7-QN:((69VSLX)QD'K[5,K]#BQGM/=5-Z
MN_Y#4\::E<^)?#%K;:HDL-S;V_VU$5#F4D[P>.#TX&,5WUWK`@O)[</8;HTW
M`2W81LXW?,-O`QDYYX&<5@:9\+]$TO4K:_@N[]I;>02(KR(5)!SSA15K5;2R
MN=4N/M>H65H5G1T6=5)DP@ZY(RO)X]0:QJ.48Z'5EM*7O>W_`,^QL>&@!X?M
M<2))D$[D0HOWCP`<'`Z`]\9K6JMI[I)8Q-'<17"8XEBQM/TP2/:K-;05HI&U
M1WFV%4[9G.HWJ$G8"A''<KS_`"%7*IVTA.HWL?&U2C#ZE?\`ZPJB"Y1110`4
M444`>#^-_P#D>-7_`.NJ?^BDK!K>\;_\CQJ__75/_125@U[='^''T.&I\3"B
MBBM2`HHHI=1A1113$%%%%`!1110`4444`%%%%`!1110`57OO^0?<_P#7)OY&
MK%5[[_D'W/\`UR;^1I2V8UN?3U%%%>`>@4[+_CZU#_KX'_HJ.KE4[+_CZU#_
M`*^!_P"BHZN4`%%%%`!1110`4444`%%%%`!1110`4444`%97B+_D&P_]?UG_
M`.E,=:M97B+_`)!L/_7]9_\`I3'0!>?_`(_XO^N3_P`UKQ>Q\&GQ=XM\2@7P
MM?LUZY_U6_=ND?W&/N_K7M#_`/'_`!?]<G_FM>(P^*M1\,>+/$9T^TBN/M%[
M('\Q6.W:[XZ$>IJ)VZGG8_DYH>TVN_R.KT?X4-I.L6FH?VR)?LTJR^6+;;NP
M<XSN.*Z"6\MCJM[$;"WN;LW2>3&Y42$;%!<@\@#G![Y[#FN6T/XDZ]J>N65C
M/IEM'#/,L;LL;@@$]>376:M90S:H_P!FEG.H3IY1\O9B),#EB5SCVYSNZ<\9
M55[JY3NRSZO:2IZ+YFOHLL<^D6\L5JELC@GRDQA3GG&./?\`&M"JNG6@L=/A
MM@0?+&.!@?@*M5M"ZBKFTVG)M!52VD)U"]BP,*4;/U7_`.M5NJ=LX.H7J;`"
M"AW=SE>GX8_6J(+E%%%`!1110!X/XW_Y'C5_^NJ?^BDK!K>\;_\`(\:O_P!=
M4_\`125@U[='^''T.&I\3"BBBM2`HHHI=1A1113$%%%%`!1110`4444`%%%%
M`!1110`57OO^0?<_]<F_D:L57OO^0?<_]<F_D:4MF-;GT]1117@'H%.R_P"/
MK4/^O@?^BHZN53LO^/K4/^O@?^BHZN4`%%%%`!1110`4444`%%%%`!1110`4
M444`%97B+_D&P_\`7]9_^E,=:M97B+_D&P_]?UG_`.E,=`%U_P#C_B_ZY/\`
MS6O((O&MEX3\3:\;;2+B>6XNW$K27BA25=N5`CXZG@DUZ^__`!_Q?]<G_FM<
M%J/Q"\*V6IW=K<:-/)/#,\<CBVB(9@Q!.2V>HJ9>IQXO3E?.HM=U<Z#1?%L>
MJW'V>:U-K+V^?>I_'@^G;J0.XRV[TZ36KVY:&2&W6WF"AGAWF1@JDD@XQZ`C
MZ^E<\\BZMXHL&L+(V<2R0L$?RU,A5RS_`"C(/RX/4'Y3Z8/0:J(K34IY7:Z@
MDG`6,VC`&=@.%/!^8<X]JRK6<==CMP%2;;L]>C-K1VC;3(C%&L:DME5Z9R<G
M\3DU>JKIT1AL8XS&D>,X13G`SQD]SZGUS5JM8_"ASUDPJG;%/[1O0`?,RF3V
M(V\?UJY5.V"?VA>D$^82FX>VWC^M427****`"BBB@#P?QO\`\CQJ_P#UU3_T
M4E8-;WC?_D>-7_ZZI_Z*2L&O;H_PX^APU/B84445J0%%%%+J,****8@HHHH`
M****`"BBB@`HHHH`****`"J]]_R#[G_KDW\C5BJ]]_R#[G_KDW\C2ELQK<^G
MJ***\`]`IV7_`!]:A_U\#_T5'5RJ=E_Q]:A_U\#_`-%1U<H`****`"BBB@`H
MHHH`****`"BBB@`HHHH`*RO$7_(-A_Z_K/\`]*8ZU:RO$7_(-A_Z_K/_`-*8
MZ`+K_P#'_%_UR?\`FM>=^(=/\%6^JW1N=+,D[R$S7!N)`@F<Y"X#=3DGL.",
M\''HC_\`']%_UR?^:UQ7AVY33M6NCK5S;1L680,_R#S-S^<03@<D`YX_4Y3.
M;$)2M%I?,T?#6IZ?->-:C339W21XC=W\S>G'`<\D\<C_`&?:IKJ"UEU2]:YT
MJ:]9'#1O&@.WY$&WJ/FZG/H>O:LO4WM;WQAITMKOD*O$8I87P-V3O(X^8&,\
MXXQGTKH;VV`N99AJYM!]YE!4`<`<Y^GZUE55TCHP4[<T;_U\B_IR1I8QK%;O
M;H,XB<<KS5JL_0[I[S1[>>242N009`NW=@D9Q^%:%:0=XJQI--2:853MD4:A
M>OO!8E`5]`%X/ZG\JN54MH\7][+N'S%%QZ87_P"O5$%NBBB@`HHHH`\'\;_\
MCQJ__75/_125@UO>-_\`D>-7_P"NJ?\`HI*P:]NC_#CZ'#4^)A1116I`4444
MNHPHHHIB"BBB@`HHHH`****`"BBB@`HHHH`*KWW_`"#[G_KDW\C5BJ]]_P`@
M^Y_ZY-_(TI;,:W/IZBBBO`/0*=E_Q]:A_P!?`_\`14=7*IV7_'UJ'_7P/_14
M=7*`"BBB@`HHHH`****`"BBB@`HHHH`****`"LKQ%_R#8?\`K^L__2F.M6LK
MQ%_R#8?^OZS_`/2F.@"Z_P#Q_P`7_7)_YK7GWB/6/!MUJDWGZB\%]"[1N/L[
MNGF*0NX@#DC;C(([9S@5Z"__`!_Q?]<G_FM>7^.](\(0Z7JEW9W%J=9,P8HM
MYN?>9!O^3=[MQCBIE>VAR8R4XPO&WS_0U_#FO^$HKZV@@U.:\OI"(HWE@<?,
M>./EP,Y[G\>M;TUFVMWE]RD$<+>3M>W5C(=H.6W`Y7GC&,YKFO"FB^"1;Z/=
MI<VAU?RXI-@O<OYV`2-F[KGMBNEUFV9;Z*9(BC3RI%YD4Y0R8!PKC:?EY/O6
M536*OJ=&7.=GS63Z6_X)IZ)</=:/;RR111/M*E(L[!@X^7/;CBM"J]C#]GLX
MXO*2+:,;48L!^)Y)JQ6L+J*N:S:<FT%4[:,C4;V7^%BBCZA?_KU<JG;*XU&^
M<YV$H!SW"\_S%427****`"BBB@#P?QO_`,CQJ_\`UU3_`-%)6#6]XW_Y'C5_
M^NJ?^BDK!KVZ/\./H<-3XF%%%%:D!1112ZC"BBBF(****`"BBB@`HHHH`***
M*`"BBB@`JO??\@^Y_P"N3?R-6*KWW_(/N?\`KDW\C2ELQK<^GJ**,UX!Z!3L
MO^/K4/\`KX'_`**CJY5.R_X^M0_Z^!_Z*CJY0`4444`%%%%`!1110`4444`%
M%%%`!1110`5E>(O^0;#_`-?UG_Z4QUJUE>(O^0;#_P!?UG_Z4QT`77_X_P"+
M_KD_\UK@=1^$UMJ&IW=ZVK3(;B9YBHB!V[F)QU]Z[]_^/^+_`*Y/_-:YWQEH
M.IZK9>?H^J7EI>PJ<1Q7#(DHZX(!P#Z'\#[*231SXBG&<;RCS6Z&)I/PJMM*
MU>TOUU661K>59`AB`W8.<9S75ZAX>34+HSOJ6H1<AE2*8!48#&0,=?\`&O!)
MO$/B2WGDAFUG58Y8V*NC74@*D=B,UT/AGQY>1!].U;4;HPS',=XTC.]N_8GG
MYD]5-8MQ:M8X\'F%&E/DBN2_4]MM+?[+;)#YTLVW/SRMN8\YY-35Q4&LWFFW
M;-<F62#:&8F3>&3LZ'H02>/R..*["WGCN85EB;*-R.U73J*6BZ'LU:<H^\]4
M^I+5*VW_`-I7W79\F/3.WG^E7:I6SL=3OH\_*OEL![D<_P`A6AD7:***`"BB
MB@#P?QO_`,CQJ_\`UU3_`-%)6#6]XW_Y'C5_^NJ?^BDK!KVZ/\./H<-3XF%%
M%%:D!1112ZC"BBBF(****`"BBB@`HHHH`****`"BBB@`JO??\@^Y_P"N3?R-
M6*KWW_(/N?\`KDW\C2ELQK<^GNU<UJVMZG8:ZEM;Q:?+`\*-'#-<B*>9RS!A
M'GAL`+P<?>ZUTO:N%\73.FN"T6*TD^WVR0^6Z)))+AG(&UYHP`-W!&223Z"O
MG*C:C='M8.$9U.62OIU_K^OQ.HT:Y%XES<JC()9$<*Q!(S%&<<$C\C6E6%X2
MR=&4E%0E8OE4D@?N(^`223^)/UK=JUL85$E-I!1113("BBB@`HHHH`****`"
MBBB@`HHHH`*RO$7_`"#8?^OZS_\`2F.M6LKQ%_R#8?\`K^L__2F.@"Z_%_%_
MUR?^:T65[;:C:)=6DJRPR#Y74\'U_$'@CL:'_P"/^+_KD_\`-:\'\+>,KKPK
MK$P.Z;3Y929X,\CG&Y?1OY]#V(ERMN<N(Q,:$HJ6S/1_'G@2/Q#`U]8*L>IH
M/H)@/X6]_0_ATZ>'S0RVT[PS1M'+&Q5T<8*D=017T_87]KJEC%>6<RS6\J[D
M=>A_P/;!Z5X-\2`!X_U,#I^Z_P#125%1+<\[,Z$%%5H]2?PIXJ6V1-*U5S]C
MR?L]R1N:U8\9'JASR/RKT"#5Y]`GS)&&MMJETB^8,#]UXS_%G_#..,>'5V7A
M3Q7';+'I6L,QLLD0W'5K8GKCOL/<5BTWJMS7*\S5/]Q7UC^1[M;W$5S`DT+A
MT89!%06TC'4;V/C:I1AQSDKS_(5R>B37>G>(8K,&%;:Z9B47)5CM+*T9SR"!
MR?4X]ZZRV8'4+U-@#`H2W<Y'3\,'\ZWISYT>W5I^S>CNGJ7****T,@HHHH`\
M*\9?\C]JGS!/W\?S-T'[M.:@:ZM'@D"E$FW#:QZD@IAC@$9(#'/;)'>I/&__
M`"/&K_\`75/_`$4E8->Y0?[N/H>/B\+&M4YF[6-IKFTG,JRL%A)#[58@EL*&
M!`X/0D'U^N*<MQ81V\T4!$<@<[&(]FP0W7&,#G_&L.BM;G(\MBU;G=C6U2>R
MDM]ML4/[S<H4$;5^;/!'';OSCMBLFBBD]SLP]!4(<B;?J%%%%!L%%%%`%VPE
MCB$QE8%2`OEMC#9SR?IUQUSBK]Q=VK"54>+:\>WY@3AMW!/`)&,8]/PYPZ*=
MSBJX&%2I[1O7_AC6N9+6:(S%D:\)!"EBRJ=PR`#QCT!]6Z\4-.B33O')`Y-P
MSQACPHZ@^O/`]L<XK)HHN0L!%*W,VO/\C6O9[5[5U27S#M4`-DGS-Q).<<C;
MQGZ>E9-%%)G3AZ"H1<4[W=PHHHH-PJO??\@^Y_ZY-_(U8JO??\@^Y_ZY-_(T
MI;,:W/I[M5.;2[.XGFEFMTE::)89`_S*Z*20"IX."S?G5RBO`M<]%-K8S='M
M8;%;JTMTV0PR)'&N2<*(HP!D\FM*J=E_Q]:A_P!?`_\`14=7*`;;=V%%%%`@
MHHHH`****`"BBB@`HHHH`****`"LKQ%_R#8?^OZS_P#2F.M6LKQ%_P`@V'_K
M^L__`$ICH`NOQ?1?]<G_`)K7S7KFEW>CZQ<VE[$8Y5<D>C*3PP/<&OI23_C^
MB_ZY/_-:\YU"QL]:TB+3-55H)H0$@NB/FMWZ8;U4GMVX^HRJM*R9RXO`RQ5.
M\-X].YQ'@WQE=>%K[:VZ;3I6S-!GH?[ZYZ-_,<'L1#XZOK;4_&-]>V<RS6\P
MB9'7H1Y2?D>V.U9>K:1>:)J,EC?1&.9/R8=F![@U1J+NUCYR=6I[/V,MDS7\
M/^'[GQ'<75M9,OVB&W:=4;CS,,HVY['YOT[=1ERQ202O%*C1R(Q5T88*D<$$
M=C7>_"#_`)&RZ_Z\7_\`0XZ[+QYX"37XGU'3E6/4T7YAT%P!V/HWH?P/&"*Y
M+QNCIA@G5PZJ0W.1^&?B&9]:LM%ND\^(%VM7+?-`=C$@>JD`\>N#7KMLR?;[
MU0OS@H2WJ-O`_0_G7AGPZBD@^(FGQ2HT<B-,K(PP5(C?(([&O<[;9]OO<?ZS
M*;OIMX_K5T]CU,MG.5&TGL[%RBBBK/0"BBB@#P?QO_R/&K_]=4_]%)6#6]XW
M_P"1XU?_`*ZI_P"BDK!KVZ/\./H<-3XF%%%%:D!1112ZC"BBBF(****`"BBB
M@`HHHH`****`"BBB@`JO??\`(/N?^N3?R-6*KWW_`"#[G_KDW\C2ELQK<^GJ
M***\`]`IV7_'UJ'_`%\#_P!%1U<JG9?\?6H?]?`_]%1U<H`****`"BBB@`HH
MHH`****`"BBB@`HHHH`*RO$7_(-A_P"OZS_]*8ZU:RO$7_(-A_Z_K/\`]*8Z
M`+S_`/'_`!?]<G_FM9>M:(M[_I-N%6Z3GD##8_K[_A6HW_'_`!?]<G_FM3U,
MHJ2LRHR<7='F>KV5KKNF_P!G:@OE3QY%K.V<V[DX"-W*'C/]W\C7E&H:?=:7
M?RV5["T,\1PR-_,>H]Z^A=<T$7I%W:YCO%[J<;UXR,^^/\?;B-7L+7Q';I87
MJ"UOHLI!.>L1Z[&XR8NHS_"?QKF=XOEE\CFS#+XXN'MJ*]Y;KN</X.\2?\(O
MKRWK0^;"Z&&91][82#E?<$#Z]..H^@["_M=4L8KRSF6:WF7<CKW']".A'4&O
MF;4-.N]*OI;.]A:&>(X96_F/4>];W@WQE=>%KW:0TVGRM^^@!Y'^TO8-_/H>
MQ&L)6T9XV"QCH/V=3;\CVBY\+64WBBRU^(>3>0%A*5'$RE"HS[C(Y]!CTQI6
MRH+^]8,?,)0,/0;>/YG\J=87]KJ=E%>6<RS6\J[D=>X_H>Q':F6R*-0O7#@L
M2@*]QA>OZ_I6Q[L(Q6L>NI<HHHH+"BBB@#P?QO\`\CQJ_P#UU3_T4E8-;WC?
M_D>-7_ZZI_Z*2L&O;H_PX^APU/B84445J0%%%%+J,****8@HHHH`****`"BB
MB@`HHHH`****`"J]]_R#[G_KDW\C5BJ]]_R#[G_KDW\C2ELQK<^GJ***\`]`
MIV7_`!]:A_U\#_T5'5RJ=E_Q]:A_U\#_`-%1U<H`****`"BBB@`HHHH`****
M`"BBB@`HHHH`*RO$7_(-A_Z_K/\`]*8ZU:RO$7_(-A_Z_K/_`-*8Z`+S?\?\
M7_7)_P":U/1CFB@`K&U7P_%J$Z7$,@MYQPS[20X]&`(S_GVK9HJ914E9E1DX
MN\3C-8\`Q:[IZP7MXIN(2/(N4@PR+W0_,=R^@XQ6!_PIF#_H-2_^`X_^*KU*
MBCD1S5<-1JRYYQU.1\)^#+CPI/)Y.LO/:2\R6[PX&['#`[N#_,?08Z*VC(U"
M]EXPQ10._`_^O5RH$1A>RR8PK1H`?<%L_P`Q32L:4Z<:<>6.Q/1113+"BBB@
M#P?QO_R/&K_]=4_]%)6#6]XW_P"1XU?_`*ZI_P"BDK!KVZ/\./H<-3XF%%%%
M:D!1112ZC"BBBF(****`"BBB@`HHHH`****`"BBB@`JO??\`(/N?^N3?R-6*
MKWW_`"#[G_KDW\C2ELQK<^GJ***\`]`IV7_'UJ'_`%\#_P!%1U<JG9?\?6H?
M]?`_]%1U<H`****`"BBB@`HHHH`****`"BBB@`HHHH`*RO$7_(-A_P"OZS_]
M*8ZU:RO$7_(-A_Z_K/\`]*8Z`-6BBB@`HHHH`****`"H$W?;IOO;/+3'IG+9
M_'I^E3U`CL;Z://RK&C`>A);/\A0!/1110`4444`>#^-_P#D>-7_`.NJ?^BD
MK!K>\;_\CQJ__75/_125@U[='^''T.&I\3"BBBM2`HHHI=1A1113$%%%%`!1
M110`4444`%%%%`!1110`57OO^0?<_P#7)OY&K%5[[_D'W/\`UR;^1I2V8UN?
M3U%%%>`>@4[+_CZU#_KX'_HJ.KE4[+_CZU#_`*^!_P"BHZN4`%%%%`!1110`
M4444`%%%%`!1110`4444`%97B+_D&P_]?UG_`.E,=:M97B+_`)!L/_7]9_\`
MI3'0!JT444`%%%%`$<DT<7,CJ@_VCBG)(D@!1@P/0@YI%1%)(`R>IH$:A]X`
M#8P2.]!/O#ZA20F[EBP-JHK`]\DM_@*FJ%'!NY4V#<$4ENY!+<?A@_G04344
M44`%%%%`'@_C?_D>-7_ZZI_Z*2L&M[QO_P`CQJ__`%U3_P!%)6#7MT?X<?0X
M:GQ,****U("BBBEU&%%%%,04444`%%%%`!1110`4444`%%%%`!5>^_Y!]S_U
MR;^1JQ5[1]$E\1:K#I4>0L^?.<?\LXOXVZ'''`SQN*CO4S:C%ME15VCZ(HH'
M2F2(9(V0.R$@@,N,K[C((KP3O*UF?]*U#_KX'_HJ.KE8^GV,R7MZS:E=2!;@
M95EBP_[M.N$!_+'2MB@;5@HHHH$%%%%`!1110`4444`%%%%`!1110`5E>(O^
M0;#_`-?UG_Z4QUJUE>(O^0;#_P!?UG_Z4QT`:M%%%`!1110!6E(%QD)*YVX(
M4@`?F1S_`)]*DA=7!`#`@X(/8XS_`%ID@S,=@D#8Y92./SX_S]*6WVX?:&5M
MWS!NN<#^F*I[&,?C)ZA1P;N1-@#!%);U!+<?H?SJ:H4*?:Y0%/F;%)/J,MC^
MM2;$U%%%`!1110!X/XW_`.1XU?\`ZZI_Z*2L&M[QO_R/&K_]=4_]%)6#7MT?
MX<?0X:GQ,****U("BBBEU&%%%%,04444`%%%%`!1110`4444`%%%%`"$A02Q
MP!R37M'P^\.G1M$%W<QE;Z]`D=6!!C3^%""!@X.3QG)(YP*X+P'X;.NZT+F=
M,V%FP>3<AQ*_54!X'!P2.>,`C#9KVP#`KS<96N^1'31A;WF%%%86I>)H;#5E
MTI+=Y[^2-)(85=5,@/F9P21@*(R2?<#O7`VEN=<*<JCM%&C9?\?6H?\`7P/_
M`$5'5RLK0KU-1MYKZ-66.X>.50V,@-#&1TX[UJT]R9)Q=F%%%%`@HHHH`***
M*`"BBB@`HHHH`****`"LKQ%_R#8?^OZS_P#2F.M6LKQ%_P`@V'_K^L__`$IC
MH`U:***`"BBB@!A3YB0Q!/I21QA&8@DECDD_3']*9),8RWREOF4`#T.,FEA<
MN\F3D!OE^F!_7-/6QFG'FLMR:HE$8NY"&)D*+N'8#+8_K^52U$J*+N1PX+%%
M!7N`"W/XY/Y4C0EHHHH`****`/!_&_\`R/&K_P#75/\`T4E8-;WC?_D>-7_Z
MZI_Z*2L&O;H_PX^APU/B84445J0%%%%+J,****8@HHHH`****`"BBB@`HHHH
M`*=%%+//'!!&99Y7$<<8(!9B<`9/`Y[GBFUZ1\,/#JR%O$-R@(!:&T4@''9Y
M!U(.<H.A^_U#"L:]7V<+EPCS.QW'AS0X/#VBPV$.UG'SS2A<>;(?O,>I]ADG
M``':M:CI17BMMN[.X*X+QO%<+K-C+]GO9K=S#&/)PH5O-P0K^:NUFW*.5/`&
M",$CO:0C(J9QYE8WP]=T*G.E<R/#D4T%@\-P\KS(8UD:;&\L(8P2V"1GUY/U
M-;%4[+_CYU#_`*^!_P"BDJY5)6T,9/F;;"BBB@04444`%%%%`!1110`4444`
M%%%%`!65XB_Y!L/_`%_6?_I3'6K65XB_Y!L/_7]9_P#I3'0!JT444`%%%%`$
M3RLK$+$[>ZE?ZFFVY8M*64KE^%)!(X'I44ZW#,?($>"ZDEG(/!&1P#V'ZU)!
MO5W\W8'=MP"MG@`#T'I5=#&[<BQ4*1L+R67C:R*H]<@M_B*FJ!$87LLA'RM&
M@!]P6S_,5)L3T444`%%%%`'@_C?_`)'C5_\`KJG_`**2L&O<=2\!>'-6U&:_
MO;*9[F8@R.MY,@)``'"N`.`.@JK_`,*Q\)?]`^X_\#[C_P".5Z%/&0C%1:V.
M>5%MWN>,45[/_P`*Q\)?]`^X_P#`^X_^.4?\*Q\)?]`^X_\``^X_^.57UZ'9
MD_5WW/&**]G_`.%8^$O^@?<?^!]Q_P#'*#\,?"7_`$#[C_P87'_QRCZ]#LQ^
MP?<\8HKV?_A6/A+_`*!]Q_X'W'_QRC_A6/A+_H'W'_@?<?\`QRCZ]#LQ?5WW
M/&**]G_X5CX2_P"@?<?^!]Q_\<H_X5CX2_Z!]Q_X'W'_`,<H^O0[,/J[[GC%
M%>S_`/"L?"7_`$#[C_P/N/\`XY1_PK'PE_T#[C_P/N/_`(Y1]>AV8?5WW/&*
M*]G_`.%8^$O^@?<?^!]Q_P#'*/\`A6/A+_H'W'_@?<?_`!RCZ]#LP^KON>,4
M5[/_`,*Q\)?]`^X_\#[C_P".4?\`"L?"7_0/N/\`P/N/_CE'UZ'9A]7?<\IT
M'19_$&LP:;"Q0/EII%(!CB&-S#/?D`<'EAGC->_VMK#96D-K;1B."%%CC1>B
MJ!@`?0"LW0O"^D>'#.=+MGA,^WS"\\DI;;G'+L<=3T]:V*Y*];VLK]#:G#D5
M@HHHK`T"BBD89&*`*EE_Q]:A_P!?`_\`14=7*S-.L(K6YOGC9R\LY>1F.2Y*
MJ>?H,*/0`"M.E<;5@HHHIB"BBB@`HHHH`****`"BBB@`HHHH`*RO$7_(-A_Z
M_K/_`-*8ZU:RO$7_`"#8?^OZS_\`2F.@#5HHHH`****`(W@CDSN!!/=25/YC
MFE2)(_NC\2<D_4]Z?35&">O)H)Y5>]AU0)O^VRYW;/+3'IG+9_I4]0([&]EC
.)^58T8#W);/\A04?_]D`
`





#End
