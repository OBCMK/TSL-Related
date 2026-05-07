#Version 8
#BeginDescription
Version 1.2   08.06.2009   th@hsbCAD.de
   - unterstützt Platten und Stäbe
 

Version 1.1   25.09.2007   th@hsbCAD.de
   - Layerzuordnung verbessert
Version 1.0   15.08.2007   th@hsbCAD.de
   - erzeugt einzelne fassadenbohrung

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dDiam(0, U(5), T("|Diameter|"));	
	double dEps = U(.01);
// on insert
	if (_bOnInsert)
	{
		PrEntity ssE(T("Select Beams or Sheets"), GenBeam());
		if (ssE.go()) 
   			_Entity= ssE.set();
		_Pt0 = getPoint();	
		return;
	}

// stop
	if (_Entity.length()< 0 || !_Entity[0].bIsKindOf(GenBeam()))
	{
		eraseInstance();
		return;	
	}	
	
// cast	
	GenBeam gb = (GenBeam)_Entity[0];
	
// points	
	_Pt0 = _Pt0 - _ZE * _ZE.dotProduct(_Pt0 - gb.ptCen());
	Point3d pt1, pt2;
	pt1 = _Pt0 + 0.5 * gb.dD(_ZE) * _ZE;
	pt2 = _Pt0 - 0.5 * gb.dD(_ZE) * _ZE;
	Drill dr(pt1-_ZE * gb.dD(_ZE),pt2+_ZE * gb.dD(_ZE), dDiam/2);
	gb.addTool(dr);	
	assignToGroups(gb);
	
// Display
	Display dp(1);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	
	PLine	pl(pt1,pt2, pt2 + _XE * 0.5 * dDiam + _ZE * 0.4 * gb.dD(_ZE));
	CoordSys csRot;
	csRot.setToRotation(60,_ZE,_Pt0);
	for(int i = 0; i < 6; i ++)
	{
		pl.transformBy(csRot);
		dp.draw(pl);
	}

#End
#BeginThumbnail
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
M(=F[+M_6YO&"B%%%%<104444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`'QQ1117WIQA1110`4444`%%%%`
M!117TI\&_"^B:3X'TWQ>MB)]:NFG07$KD^2-[)A%Z#A.OWOF89P<5%2I&G!S
MELAI7=CA/!?P+U?6[=-3\13/HNFACF&2,BY<!@#\A'R`C<`3DY`.T@@U[CI=
MEH?A6R:R\,:7#8QL1OF"Y>3!8C<S99L;CC<3@'`Q3[FZFNY"\KD\\#LOT%0U
M\YBLVJ5+QI:+\?\`@&\:26XYW>1R[LS,>I8Y--HHKR&[ZLT"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@#XXHHHK[TXPHHHH`****`"BBB@`KZJ^&/_)$O#__`%UG_P#1
MTM?*M?57PQ_Y(EX?_P"NL_\`Z.EKCQ_^[3]"H?$C=HHHKXXZ@HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`/CBBBBOO3C"BBB@`HHHH`****`"OJKX8_\D2\/_\`
M76?_`-'2U\JU]5?#'_DB7A__`*ZS_P#HZ6N/'_[M/T*A\2-VBBBOCCJ"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`^.****^].,****`"BBB@`HHHH`*^JOAC_R
M1+P__P!=9_\`T=+7RK7U5\,?^2)>'_\`KK/_`.CI:X\?_NT_0J'Q(W:***^.
M.H****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@#XXHHHK[TXPHHHH`****`"BBB@`K
MZJ^&/_)$O#__`%UG_P#1TM?*M?57PQ_Y(EX?_P"NL_\`Z.EKCQ_^[3]"H?$C
M=HHHKXXZ@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/CBBBBOO3C"BBB@`HHHH`
M****`"OJKX8_\D2\/_\`76?_`-'2U\JU]5?#'_DB7A__`*ZS_P#HZ6N/'_[M
M/T*A\2-VBBBOCCJ"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M*E@MWGDC1=H\QMBEC@%L9('J<`G`YP">U5"$IOEBKL"*BH)_$'@_3M033=1\
M4Z=%?2-)'L6=2L3I]X2-T0^S%<G(&36B]EN2&2VN(+J.>/SH6@<,9(_E^=0.
MH^9>1D<CUKJGE^(A'F<="5--V15HHHKC*"BBB@`HHHH`****`"BBB@`HHHH`
M****`/CBBBBOO3C"BBB@`HHHH`****`"OJKX8_\`)$O#_P#UUG_]'2U\JU]5
M?#'_`)(EX?\`^NL__HZ6N/'_`.[3]"H?$C=HHHKXXZ@HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`);:!KFYCA7@L<9]!W->!?%#XE7NN>+9K+3;
MV0>'[`M;0Q02;5N%VE)&9E)WA@653_<(X!+9]VNY=0MM"U:XT>+S-3BM)&@`
M&YU.QOF1=K;W!VX0X!SC-?(?EV/_`#\W'_?A?_BZ^CRBE&-%S>\OR0N6?,I1
M:5N[2_!LCGA\F0`-N1E#(V,9!_KV/N"*Z#0_%VM>#-1M)-)O9(WM)'>6!F)B
MD9MH=&7.""$0'OD9!X4BI8I:&-&\Z9GC<^06A`.[:QPOS<_-M./4@?Q&L[R[
M'_GYN/\`OPO_`,77J*=W9]/(Z*F%=.GSQM[_`/>6BTOU_I>I]CM?V>OZ18>(
M=.?=:7T2N,D$J<?=;!(##!4@="I%5JY+X-2ZC+\,?)GB#Z5#<RBVGG'E2*.#
MA$"D.OF,PW%\\L/X:ZVOF<TI1A7YH]=3G47%6?X-/\@HHHKSAA1110`4444`
M%%%%`!1110`4444`?'%%%%?>G&%%%%`!1110`4444`%?57PQ_P"2)>'_`/KK
M/_Z.EKY5KZJ^&/\`R1+P_P#]=9__`$=+7'C_`/=I^A4/B1NT445\<=04444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`$]G<?9;N.;&0IY'MT-?-7Q1
M\&W7AGQW>1Q6P73K^5[FPDCC"1&-OF*K@X`3.T].`#@`BOHZI))$N;<6E_#'
M>V><M;3C<C#&,$="/0'(!P<9`->IEV/6'3A/9_@2X*4DWL?'EQ,!,JV[D1PG
M]VR\9/=_4$D9]N!V%7+72+W7=7M;32;1KBYOFQ%!$.C_`,0]%`Y/)P%P217T
MG/\`"WX=:AJ"7\ND36C*TCRVD$[B*<MT&`?E"GD!"@&<<CBNBT^WTK085A\/
MZ5;Z:BIY9,0P9`,8+_WVX^\VX\GGDY]B>88:G%24K_G_`%Z@Y2GS*2W_``?^
M5M/N[$D>FP>'?#ND^'K9HV2QMT1VCC""1P.7VC."QW,?=LY-0TYW>1R[LS,>
MI8Y--KYK%5W7JNH^HXJRL%%%%8#"BBB@`HHHH`****`"BBB@`HHHH`^.****
M^].,****`"BBB@`HHHH`*^JOAC_R1+P__P!=9_\`T=+7RK7U5\,?^2)>'_\`
MKK/_`.CI:X\?_NT_0J'Q(W:***^..H****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M#XXHHHK[TXPHHHH`****`"BBB@`KZJ^&/_)$O#__`%UG_P#1TM?*M?57PQ_Y
M(EX?_P"NL_\`Z.EKCQ_^[3]"H?$C=HHHKXXZ@HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`/CBBBBOO3C"BBB@`HHHH`****`"OJKX8_\D2\/_\`76?_`-'2U\JU
M]5?#'_DB7A__`*ZS_P#HZ6N/'_[M/T*A\2-VBBBOCCJ"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`^.****^].,****`"BBB@`HHHH`*^JOAC_R1+P__P!=9_\`
MT=+7RK7U5\,?^2)>'_\`KK/_`.CI:X\?_NT_0J'Q(W:***^..H****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@#XXHHHK[TXPHHHH`****`"BBB@`KZJ^&/_)$O#__
M`%UG_P#1TM?*M?57PQ_Y(EX?_P"NL_\`Z.EKCQ_^[3]"H?$C=HHHKXXZ@HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`/CBBBBOO3C"BBB@`HHHH`****`"OJKX8_
M\D2\/_\`76?_`-'2U\JU]5?#'_DB7A__`*ZS_P#HZ6N/'_[M/T*A\2-VBBBO
MCCJ"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`^.****^].,****`"BBB@`HHHH`
M*^JOAC_R1+P__P!=9_\`T=+117'C_P#=I^A4/B1NT445\<=04444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
0%`!1110`4444`%%%%`'_V444
`


#End
