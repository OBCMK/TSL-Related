#Version 7
#BeginDescription
Version 1.0   24.01.2006   th@hsbCAD.de
   - erzeugt einen tslDummy
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropDouble dHeight(0, U(100), T("Height"));
	PropDouble dWidth(1, U(100), T("Width"));
	PropDouble dLength(2, U(100), T("Length"));
	PropDouble dAngle(3, 0, T("Rotation"));	
	
	String sArVerAlign[] = {T("Bottom"),T("Middle"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(1,sArVerAlign,T("Vertical alignment"),1);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];

	String sArHorAlign[] = {T("Left"),T("Middle"),T("Right")};
	int arNHorAlign[] = {-1,0,1};
	PropString sHorAlign(2,sArHorAlign,T("Horizontal alignment"),1);
	int nHorAlign = arNHorAlign[sArHorAlign.find(sHorAlign,0)];	

	String sArLenAlign[] = {T("Start"),T("Middle"),T("End")};
	int arNLenAlign[] = {-1,0,1};
	PropString sLenAlign(3,sArLenAlign,T("Longitudinal alignment"),1);
	int nLenAlign = arNLenAlign[sArLenAlign.find(sLenAlign,0)];
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

		
// bOnInsert
	if(_bOnInsert)
	{
		PrEntity ssE(T("Select a set of beams"), Beam());
  		if (ssE.go()) 
   		_Beam = ssE.beamSet();


		_PtG.append(getPoint(T("Select start point.")));
		_PtG.append(getPoint(T("Select end point.")));
		_Pt0 = (_PtG[0]+_PtG[1])/2;

		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	if (_Beam.length() < 1 || (_PtG[0].X() == _PtG[1].X() && _PtG[0].Y() == _PtG[1].Y() && _PtG[0].Z() == _PtG[1].Z()))
	{
		eraseInstance();
		return;
	}

// assigning
	Element el = _Beam[0].element();
	if (el.bIsValid())
		assignToElementGroup(el, TRUE, 0, 'J');
		
// Vectors
	Vector3d vx, vy, vz;
	vx = _PtG[1] - _PtG[0];
	vx.normalize();
	if (_PtG[0].X() == _PtG[1].X() && _PtG[0].Y() == _PtG[1].Y())
		vy = _XW.crossProduct(vx);	
	else
		vy = _ZW.crossProduct(vx);
	vz = vx.crossProduct(vy);
	_Pt0 = (_PtG[0]+_PtG[1])/2;
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	
// set length
	if(_kNameLastChangedProp == "_PtG0"|| _kNameLastChangedProp == "_PtG1")
		dLength.set(Vector3d(_PtG[0]- _PtG[1]).length());
	if(_kNameLastChangedProp == T("Length"))
	{
		_PtG[0] = _Pt0 - 0.5 * vx * dLength;
		_PtG[1] = _Pt0 + 0.5 * vx * dLength;
	}	

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);
	
// Rotation
	CoordSys csRot;
	csRot.setToRotation(dAngle, vx, _Pt0);
	
// Body & BeamCut
	Body bd(_Pt0, vx, vy, vz, dLength, dWidth, dHeight,nLenAlign,nHorAlign,nVerAlign);
	BeamCut bc(_Pt0, vx, vy, vz, dLength, dWidth, dHeight,nLenAlign,nHorAlign,nVerAlign);
	bd.transformBy(csRot);
	bc.transformBy(csRot);		
	dp.draw(bd);
	bc.addMeToGenBeamsIntersect(_Beam);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`*%+'"@GZ47L`X0R$
M\(?QXJ>9`/%M(3R`/J:7.@'"U;/S,!].:7M$`X6@S\SD_08I>T$/%M&.H)^I
MJ7-@.$,:]$'X\TG)L!P55^ZH'T%)ML!:0!0`4`%`!0`4`%`!0`4`&<=:`#(]
M13L`9'J*+`)N7UHL`F\>]%@$\SVIV`-Y]!18!-[>M.R`3<?4T6`2F`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.$$8.=GYU/.P'A$!R%4'V%*[`6D`4
M`%`!0`4`%`!0`4`%`!0`4`%`!N'J*=@$WKZT68";QZ&G8!/,]J+`)O/M18!"
MQ/6G8!*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`$U9@%`!0`4`%`!0`9'J*=@$WKZT68";QZ&G8!/,]J+`)O/M18`W-ZT[(
M!,GU-`"4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@"3>/>IL`GF>U%@#>?:BP";V]:=D`F3ZFBP"4P"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(!,PZX-:<J&.$X[@
MU/(`\2(?XJ7*P'`@C(YI""@`H`*`%`S5QAS`!%5*G9:`)60!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1(I;:#3Y6,=2$%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`4ZV&%`!0`4`.$CC^(TK(!XG/<"IY`)`^Y<]*:AK<1(
MK;A[UN`ZF`A%8SA?5`-K$`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M``D`9/%`$;3`?=Y-4H]QD+.S=3^%6DD`VF!/%)GY6Z]C42CU0$M0(*`"@`H`
M*`$+`=2!18!#(@_BI\K&-,R#U-/E8"&<=EI\@#3.V>`*.1`(9GSUQ^%/E0#2
M[$_>-.R`;3`*`"@`H`*`"@"6(\$52`>#@\4Q$JL&^M5<!U,!K`XRHY]*SE!/
M8"'SA_$I!K'D8QXD0_Q4N5@.!!&1S2$%`!0`4`%`!0`4`122,C@<8JDDT,D5
M@PR#2:L(6D`C,%')Q0E<!%<.,BFU88ZD("0!D\4`1-,!]T9]ZI1[C(68L>3F
MK2L`E,`H`*`"@"59B!@C/OFH<0`SGL`*.0!#,Y]!3Y4`TR.?XC3L@$))ZG-,
M!*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'QG#?6F@):H04`2HV>#UJDP'4P(IH
MM_*_>_G4M7`J].M9C"@!PD<?Q&E9`/$Y[@5/(`\3KW!%+D8#A(A_B%*S`=2$
M%`$5P.`?PJX#(58J<BJ:N!9616&<@>QK-Q8#)BK)P02/>G&Z8$*L5.15M7`E
M:?CY1CZU*@!$26.2<U>P"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`."
M,PRJD_04KI`.$$A&=A_&ESH".J`*`"@`H`*`"@!0<'-`$_458@H`*`)4;/!Z
MU28#J8$4T6_E?O?SJ6K@5>G6LQA0`4`%`!0`H)!R.*`'"1Q_%2Y4`AD9A@GB
MBR0#:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.2-GSM&<>])M+<"06TAZ@
M#ZFI<T`X6C?Q,!].:3J(!XM5Q\S$_3BI]HQ#A;1@<@GZFESL!PAC`X0?CS2Y
MF`\*%&%`'TI7N`4@"@#-KJ&%`!0`4`%`!0`4`31G*BK0#J!!0`4`2HV>#UJD
MP'4P(IHM_*_>_G4M7`J].M9C"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!PC<C(
M1ORI70#A!*1]W]:7/$!_V5_5:GVB`=]D_P!O]/\`Z]+VGD`_[*GJU+VC$.^S
MQ?W?U-+GD`[RT_N+^5+F?<`\M/[B_E1S/N`XT@"D`4`%`!0`4`%`!0`4`9M=
M0PH`*`"@`H`*`"@!58J>*:8$P((R*H0M`!0`4`2HV>#UJDP'4P(IHM_*_>_G
M4M7`J].M9C"@`H`*`"@!PC<C(1ORI70#A!*1]W]:7/$!XM9,=5'XTO:(!PM.
M.7_2I]IY`.%JF.6:E[1B'BWBQ]W/XTN>0#A%&!]Q?RI<S`<!@8%2`4`%`!0`
M4`%`!0`4`%`!0`9'J*=@#(]118!-P]:+`&\46`0R#L*=@$,A["BP"%S3L`A8
MGO18"E6XPH`*`"@`H`*`"@`H`56*GBFF!,"",BJ$+0`4`*%;J`:7,EU`E4,1
MR*/:1[@.VFI=:($<EN)#G.#]*B55/9`(+5,<LQ/M4>T8#A;Q@="?<FESL!XB
MC`^XOY4N9@.`P,"I`*`"@`H`*`"@`H`*`"@`H`*`#..M`"%@.].P"%Q18`,@
M["G8!/,/846`3>:=@$W'U-%@$I@%`!0`4`%`!0`4`%`%.MAA0`4`%`!0`4`%
M`!0`4`*K%3Q1<"96##BK3`6@1)&V/I6-5:W`F!R.*Q`*0!0`4`%`!0`4`%`!
M0`4`&X>HIV`3>OK19@)O'H:=@$\SVHL`F\^U.P";CZT6`,D]30`E,`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`*=;#"@`H`*`"@`H`*`"@`H`*`%!(.10!,K
M!AQ5I@.7K4S5T(D5MI]JYVK@2@Y'%2`9`ZF@!-R^M%@$WCWHL`GF>U.P!O/H
M*+`)O;UIV0"9/J:+`)3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`*=;#"@`H`*`"@`H`*`"@`H`*`"@!02#D4`3*P89%5N@):YQ!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0!3K884`%`!0`4`%`!0`4`%`!0`4`%`"@D'(H`LQMN7-9RW`=4B
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`*=;#"@`H`*`"@`H`*`"@`H`*`"@`H`*`)8#R1^-1(">H$%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`4ZV&%`!0`4`%`!0`4`%`!0`4`%`!0`4`.0X<&D]@+59""@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*
M=;#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"TAW(#63T8#J0@H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*=;#"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@!\;E#[4FK@6`01D=*R$+0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`4ZV&%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^-RA]J35P+(((R.E9""@`H`*`"@`
MH`*`"@`H`*;36X!2`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`I
MUL,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4,1T)%%@'B9QWS4\J`<)_[
MP_*ER`2+(K=*7(P'9J;-""@`H`,\\\>]7&-^H#ZZ%Y@!&:4HJ2`9TKF::=F`
M4@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`IUL,*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`4'!R*`)4?=P>M4F`_)H:3$&XU/LT`N[U
M%+V;6S`5'QP>E:I@250`1FIE%20#.E<S33LP"D`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`4ZV&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0!,C[N#UJDP'4Q!0`4`/1\<'I33`DJ@#K2:35F!"\A1L,O'J*P=.PP$
MR'OBIY6`X,#T(-380M`!0`4`%`!0`4`-D)5"132NQC(Y<\-U]:;CV`EJ1!0`
MSS4W8S^-/E8Q](04`,>55]SZ"FHMC*U:@%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`3(^[@]:I,!U,04`%`#D;'!Z4TP):H!&4.N#2:N
M!4D0HV#^!K-JPQE(!P9AT)I60#A,X]#2Y4`\3CNM+D`<)4/?'UJ>5@.!!Z$&
ME80M`",-RD>M"T`J5L,GBE[,?QJ)1[`2;D_O#\ZFS`JG@XK4"1)2HP1GTJ7&
MX#&D9NIX]*:20#:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`3(^[@]:I,!U,04`%`#D;'!Z4TP):H!&4.N#2:N!4D0HV#^!K-J
MPQE(`H`*`"@`H`<'8=&-*R`7S7_O?I2Y4`TG)R:H!*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`F1]W!ZU28
M#J8@H`*`'(V.#TII@2U0",H=<&DU<"I(A1L'\#6;5AC*0!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0!*CYX/6J3`?3$%`!0`Y&QP>E-,"6J`1E#K@TFK@5)$*-@_@:S
M:L,92`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)4?/!JDP'TQ!0`4`.1L<'I33`EJ@
M$90ZX-)JX%22-D//3L:S:L,92`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)4?/!JDP
M'TQ!0`4`.5]OTIW`E!R.*H!"`PP1D&D!5EC,9]5/0UFU89'2`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`)4?/!JDP'TQ!0`4`.5MI]J8$H.1Q5`(0&&",@T@*LL9C/
MJIZ&LVK#(Z0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!*CYX-4F`^F(*`"@!RMM/M3
M`E!R.*H!"`PP1D&D!5EC,9]5/0UFU89'2`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M)$?LWYU28$E,04`%`#E;:?:F!*#D<50"$!A@C(-("K+&8SZJ>AK-JPR.D`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`2(^.#33`DJA!0`4`.5MI]J8$H.1Q5`(0&&",
M@T@*LL9C/JIZ&LVK#(Z0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!(CXX--,"2J$%`
M!0`Y6VGVI@2@Y'%4`A`88(R#2`K2Q;.1RO\`*H:L,BJ0"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@"1'QP::8$E4(*`"@!58J:8$H((R*8"]>M,"K-%LY7[O\JS:L,B
MJ0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@"1'QP::8$E4(*`"@!58J:8$H((R*8"]>
MM,"K-%LY7[O\JS:L,BJ0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!Z/C@]*:8$M4(*
M`"@!58J:8$H((R*8"]>M,"K-%LY7[O\`*LVK#(JD`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`>C[>#TII@2U0@H`*`%5BII@2@@C(I@+UZTP*LT6SE?N_RK-JPR*I`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`'H^W@]*:8$M4(*`"@!58J:8$H((R*8"]>M
M,"K-%LY7[O\`*LVK#(JD`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`>C[>#TII@2U0@
MH`*`%5BII@2@@]*8"TP*%8C"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`>C[>#TII
M@2U0@H`*`%!(.13`E5@PI@4:R&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.1M
MI]J:=@)@<C(JA!0`4`*"0<BF!6K,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
04`21'DCM30$E4(*`"@#_V0!0
`

#End
