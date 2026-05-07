#Version 7
#BeginDescription
Version 1.1   02.12.2004   th@hsb-systems.de
   - interpretiert jetzt beliebig viele Punkte des gefilterten TSL's
     Die Punkte des gefilterten TSLs müssen im Map des TSL's mit der Syntax 'ptExtraDim<n>'
     gespeichert werden (n ist der fortlaufende Zähler beginnend bei 0)
Version 1.0   02.12.2004   th@hsb-systems.de
   erzeugt eine Bemassung der Einfügepunkte gewählter TSL-Typen eines Elementes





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
U(1,"mm");

// props
	String sArDimObj[] = {T("Element"), T("Opening"), T("Beam"), T("Sheet"), T("All")};
	PropString sDimObj(0,sArDimObj, T("dimension object"));
	String sArDimDir[] = {T("horizontal"), T("vertical"), T("both")};
	PropString sDimDir(1,sArDimDir, T("Alignment"));
	String sArDimMode[] = {T("All"), T("Extremes")};
	PropString sDimMode(3,sArDimMode,T("Dimension mode"));
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(4,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(5,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	PropString sDimStyle(2, _DimStyles, T("Dimstyle"));

		
// on insert
	if (_bOnInsert){
		showDialog();
		_Entity.append(getTslInst(T("Select Section")));
		_Pt0 = getPoint(T("Insertion Point"));
		while (1) {
			PrPoint ssP2("\n" + T("Select optional reference points"));
			if (ssP2.go()==_kOk)
		      _PtG.append(ssP2.value());
	  		else
	     		break;
		}		
	}// end on insert


// declare standards
	TslInst tsl;
	Entity ent;
	if (_Entity.length() <=0){
		eraseInstance();
		return;
	}
	ent = _Entity[0];
	tsl = (TslInst)ent;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	vx=_XW;
	vy=_YW;
	vz=_ZW;
	
// some ints
	int nDimObj;
	for (int i = 0; i < sArDimObj.length(); i++)
		if (sArDimObj[i] == sDimObj)
			nDimObj = i;
	int nDimMode;
		for (int i = 0; i < sArDimMode.length(); i++)
		if (sArDimMode[i] == sDimMode)
			nDimMode= i+1;
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	
			
/* set dim vectors
	Vector3d vxDim, vyDim;
	vxDim = vx;
	vyDim = vy;
	if (sDimDir == sArDimDir[1]){
		vxDim = vy;
		vyDim = -vx;
	}*/


// declare dimline
	Point3d ptDimX[0], ptDimY[0];	
	DimLine dlX(_Pt0, vx, vy);
	DimLine dlY(_Pt0, vy, -vx);

	ptDimY.append(_PtG);
	ptDimX.append(_PtG);
		
// check attached tsl's
	setDependencyOnEntity(tsl);
	//ptDim.append(tsl.gripPoint(2));
	int nU = tsl.map().length();
	for (int i = 0; i < tsl.map().length(); i++){
		if (nDimObj == 0 || nDimObj == 1 || nDimObj == 4){ //element, opening or all
			if (tsl.map().hasPoint3d("ptElX" + i))
				ptDimX.append(tsl.map().getPoint3d("ptElX" + i));
			if (tsl.map().hasPoint3d("ptElY" + i))
				ptDimY.append(tsl.map().getPoint3d("ptElY" + i));
		}
		if (nDimObj == 2 || nDimObj == 4){ //beams or all
			if (tsl.map().hasPoint3d("ptBmX" + i))
				ptDimX.append(tsl.map().getPoint3d("ptBmX" + i));
			if (tsl.map().hasPoint3d("ptBmY" + i))
				ptDimY.append(tsl.map().getPoint3d("ptBmX" + i));
		}	
		if (nDimObj == 3 || nDimObj == 4){ //sheets or all
			if (tsl.map().hasPoint3d("ptShX" + i))
				ptDimX.append(tsl.map().getPoint3d("ptShX" + i));
			if (tsl.map().hasPoint3d("ptShY" + i))
				ptDimY.append(tsl.map().getPoint3d("ptShY" + i));
		}	
	}

// resort for modus 'extremes'
	if (nDimMode == 1){
		Point3d ptX[0], ptY[0];
		ptX = Line(_Pt0, vx).orderPoints(ptDimX);
		ptY = Line(_Pt0, vy).orderPoints(ptDimY);
		if (ptX.length() > 1){
			ptDimX.setLength(0);
			ptDimX.append(ptX[0]);
			ptDimX.append(ptX[ptX.length()-1]);
		}
		if (ptY.length() > 1){
			ptDimY.setLength(0);
			ptDimY.append(ptY[0]);
			ptDimY.append(ptY[ptY.length()-1]);
		}
		nDimMode = 1;
	}		
		
	ptDimY.append(tsl.gripPoint(2));	

	

// declare dim
	Dim dimX(dlX,  ptDimX, "<>",  "<>",nDispDelta, nDispChain); 
	Dim dimY(dlY,  ptDimY, "<>",  "<>",nDispDelta, nDispChain); 
	dimY.setReadDirection(-vx);
	Display dp(92);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	if (sDimDir == sArDimDir[0] || sDimDir == sArDimDir[2])
		if (ptDimX.length() >= 2)
			dp.draw(dimX);
	if (sDimDir == sArDimDir[1] || sDimDir == sArDimDir[2])	
		if (ptDimY.length() >= 2)	
			dp.draw(dimY);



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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*!G
MG^5-(:0N,G`R/K0%M=`P#G&>/6C3H/1[#:1(4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`#E/!`.,TT4MK!G!&>?6GL%[!C;DY'M@T;!:PVI)"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@!10`$88CWIVUL-K6PN!V.?PHLN@670;2$%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.;[Y^M-[C>XI4J",'W.*=FAV:&
M5)(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*!G/M0``%C@4TKC2N)2$*1CN#3L-H7;
MTY&3VHL%A",#\J+!82D(4C%`/02@`H`*`"@`H`4#)Q36HTK@1CN#0#%V^X^E
M%@L(!QG(%%@L!&#BAZ`U82D(*`"@`H`*`';>`20,T[#L`7+8&/K0E=V!*[L(
M1COD46!H2D(*`"@`H`*`%`R,Y`IV&D&.<#FD(",=P:=AM"[>0,C)HL/E&TB0
MH`*`"@`H`*`"@`H`*`"@!R@X/T]?>J2*2T_KN"_?'UI+<2W!?O#-"W".X=0<
MC&/:F/H!!+9'?H?\^E#W![_U_6@Y^<X'I_*F]=O(<M;V\OR(Z@@<W7\!38W_
M`)#:0@H`*`"@`H`<N><>E-7Z#5^@')7)]>,T=-1]-1QY;&!@T]V/=B`[5'`.
M?7M1LA;(1NON>WI28F-I""@`H`*`"@!_.U<+GC^M5T+Z+^NHJ?>P/44+<([Z
M>0W&$Y[GBET%T&TB0H`*`"@`H`<"P7C@9ZT[NQ5VD+T89ZXYI]=1]=1.H.0!
MB@70=D@XVY]#WH\AWMI88>"1UJ2&)0`4`%`!0`4`%`!0`4`%`$B]"1@\=*M=
MS1=UV$+#=D`?7FDWJ2WK_P`.)D?W1^M*XK^7YANSU4?K_C1<=_ZU_P`P#=L`
M9]S3N"?]:_YCV(`.`.W\J;=OP*;LON_(8"#_``C]:FY-_)?B*S#.-HQQ3;&W
M_7R$R/[H_6E<F_E^89']T?K1<+^7YAD?W1^M%POY?F&1_='ZT7"_E^89']T?
MK1<+^7YAN']T?K_C1<+^7Y_Y@6SU4?K_`(T7'?\`K7_,-W&-HQ^/^-%PO_6O
M^8!L=`!^)_QHO_6H<UOZ?^89']T?K1<5_+\PR/[H_6BX7\OS#(_NC]:+A?R_
M,,C^Z/UHN%_+\PR/[H_6BX7\OS#(_NC_`#^-%POY?U]XXM@``#&/>J;*;LO^
M'$0@L.`.:2W"-KB%L]5'ZTKBYK]/S#(_NC]:+BOY?F&1_='ZT7"_E^89']T?
MK1<+^7YAD?W1^M%POY?F&1_='ZT7"_E^8!L=`!^)_P`:+_UJ/FM_3_S#(_NC
M]:+BOY?F&[/51^O^-%QW_K7_`##=QC`Q]3_C1?\`K4.;^M?\PR/[H_6BXK^7
MYC:0@H`*`"@`H`*`"@`H`*`'+T;Z?UIH:Z_UU&TA!0`4`%`#V^Z?P_E5/;[O
MR+>WW?D,J2!S=?P'\J;&_P#+\AM(04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`#FZ+]/ZTV-]/ZZ@GWU^M"W".Z&TA!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`"YH`2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`'+CG(YP::*5@49/TYH0DA2,X'!YZBGN/<`<G&!@\#BC?0+W=AE22%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#T&0>0#[U2*C_5P(^8#CISBAK4;6HF=
MV1@>V!1N*]P)V\#'3TI;!L(PPQ`]:'N)[B4A!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`"@X/X4T-:`#CKT-"!"Y`&`3US1Z!?L&1G(S
MGTQ3NMQW6XVI)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!P(Q@YICTMJ&<8QV]
M:+]AWML&0,XSSZT:=`T6P<'KD'Z4:,6C$)R2?6AZ@W=B4A!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`"CB@!6/S9[X%-[E/?[A0S8)W'T'-.[!-[B*3T!Q[
MTE<2;Z",<GBA@]Q*0@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'YP!\Q'L*J
MY=_,!P6)X(]*%U8+JPZD$DD<]:-PW$!+9!.>*+M[BNWN-J20H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!2<FFQMW'`G;QQCWI,I-VLOS
M]1RGY<9Y_P!ZBZ'?1W_,1MV.OYMFDVF2GIII\_7T&_-_>_6C0?O=_P`?^"'S
M?WOUHT#WN_X_\$/F_O?K1H'O=_Q_X(?-_>_6C0/>[_C_`,$/F_O?K1H'O=_Q
M_P""'S?WOUHT#WN_X_\`!#YO[WZT:![W?\?^"'S?WOUHT#WN_P"/_!#YO[WZ
MT:![W?\`'_@A\W][]:-`][O^/_!#YO[WZT:![W?\?^"'S?WOUHT#WN_X_P#!
M#YO[WZT:![W?\?\`@A\W][]:-`][O^/_``0^;^]^M&@>]W_'_@CLGC/_`*%3
MNNP[O^G_`,$0%BWU[9I707EW_'_@@2W8X_&GH%Y=_P`?^"!)[<?\"HT[!>7]
M/_@B?-_>_6EH+WN_X_\`!#YO[WZT:![W?\?^"'S?WOUHT#WN_P"/_!#YO[WZ
MT:![W?\`'_@A\W][]:-`][O^/_!#YO[WZT:![W?\?^"'S?WOUHT#WN_X_P#!
M#YO[WZT:![W?\?\`@A\W][]:-`][O^/_``1M,@*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`'J,QM]1_6EU"UV-QSBF%ASJ<YXZ#O[4):#MH-"D]!3L%F)2$%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`#F^ZGT_J:2`(_]8OU%#V!C:8!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#QDQD=LC^M'7[_
M`-`W&GGIVIC>H]^?P4?TI+;^NX+5?UW&C.0Q[?K37<:[L;2)"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@!S?=3Z?U-)`$?^L7ZBA[`QM,`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!X.(STZCM]:+Z_UY!<;DYS
M_2G<=QTA.<>P[>U)/3^NXKB;C[?D*=Q\S_I(;2$%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`#F^ZGT_J:2`(_\`6+]10]@8VF`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`X?ZL_4?UI=0&TP'/]X?0?RI(!M,`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'-]U/I_4TD`1_ZQ?J*'L#&TP"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'#_5GZC^M
M+J`VF`Y_O#Z#^5)`-I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`YONI]/ZF
MD@"/_6+]10]@8VF`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`X?ZL_4?UI=0&TP'/]X?0?RI(!M,`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`'-]U/I_4TD`1_P"L7ZBA[`QM,`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!RD;2#D<@\"DP#"?WF_+_Z]&H`Q
M!/'3`%"`;3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!^5(7)((&.G_UZ6H`
MNQ6!RW!ST_\`KT.[$,IC"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!RXY)&<"DQH-P_NC]?\:+!<-P_
MNC]?\:+!<-P_NC]?\:+!<-P_NC]?\:+!<4X`)VCM_*FA,3</[H_7_&@`W#^Z
M/U_QH`-P_NC]?\:`#</[H_7_`!H`-P_NC]?\:`#</[H_7_&@`W#^Z/U_QH`-
MP_NC]?\`&@`W#^Z/U_QH`-P_NC]?\:`#</[H_7_&@`W#^Z/U_P`:`#</[H_7
M_&@`W#^Z/U_QH`-P_NC]?\:`#</[H_7_`!H`-P_NC]?\:`#</[H_7_&@`W#^
MZ/U_QH`-P_NC]?\`&@`W#^Z/U_QH`-P_NC]?\:`#</[H_7_&@`W#^Z/U_P`:
M`#</[H_7_&@`W#^Z/U_QH`-P_NC]?\:`#</[H_7_`!H`-P_NC]?\:`#</[H_
M7_&@!M`!0`4`%`!0`4`%`"@$D`=30`[RSZK_`-]#_&E?^K,=A0A"M]WI_>'J
M*5]0&[3[?F*H0;3[?F*`#:?;\Q0`;3[?F*`)?FV-SV&.:!$?S_WO_'J`#Y_[
MW_CU`!\_][_QZ@`^?^]_X]0`?/\`WO\`QZ@`^?\`O?\`CU`!\_\`>_\`'J`#
MY_[W_CU`!\_][_QZ@`^?^]_X]0`?/_>_\>H`/G_O?^/4`'S_`-[_`,>H`/G_
M`+W_`(]0`?/_`'O_`!Z@`^?^]_X]0`?/_>_\>H`/G_O?^/4`'S_WO_'J`#Y_
M[W_CU`!\_P#>_P#'J`#Y_P"]_P"/4`'S_P![_P`>H`/G_O?^/4`'S_WO_'J`
M#Y_[W_CU`!\_][_QZ@`^?^]_X]0`?/\`WO\`QZ@`^?\`O?\`CU`#*!A0`4`%
M`!0`4`%`#XO]:G^\*4MF-;C*8AZ?=?\`W?ZBD^G]=!C*8@H`*`"@"7^!_HM`
M$5`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`#XO\`6I_O"E+9C6XRF(>AP'_W?ZBD^G]=
M!H3<?;\A18+AN/M^0HL%PW'V_(46"X;C[?D*+!<?GY7/LO:F(9N/M^0H`-Q]
MOR%`"[CM!P.I["@0FX^WY"@8;C[?D*`#<?;\A0`;C[?D*`#<?;\A0`;C[?D*
M`#<?;\A0`;C[?D*`#<?;\A0`;C[?D*`#<?;\A0`;C[?D*`#<?;\A0`NX[0<#
MJ>PH$)N/M^0H&*S$,0`.OH*!";C[?D*!AN/M^0H`-Q]OR%`!N/M^0H`-Q]OR
M%`!N/M^0H`-Q]OR%`!N/M^0H`-Q]OR%`!N/M^0H`-Q]OR%`#:`"@`H`*`"@`
MH`*`'Q?ZU/\`>%*6S&MQE,0]/NO_`+O]12?3^N@QE,04`%`!0!+_``/]%H`B
MH`*`''[@^I_I0`V@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!Q^X/J?Z4`-H`<_W
MV^M`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?%_K4_P!X4I;,
M:W&4Q#T^Z_\`N_U%)]/ZZ#&4Q!0`4`%`$O\``_T6@"*@`H`<?N#ZG^E`#:`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`''[@^I_I0`V@!S_?;ZT`-H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!\7^M3_`'A2ELQK<93$/3[K_P"[_44G
MT_KH,93$%`!0`4`2_P`#_1:`(J`"@!Q^X/J?Z4`-H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`<?N#ZG^E`#:`'/]]OK0`V@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`'Q?ZU/\`>%*6S&MQE,0]/NO_`+O]12?3^N@QE,04`%`!0!+_
M``/]%H`BH`*`''[@^I_I0`V@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!Q^X/J?Z
M4`-H`<_WV^M`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?%_K4
M_P!X4I;,:W&4Q#T^Z_\`N_U%)]/ZZ#&4Q!0`4`%`$O\``_T6@"*@`H`<?N#Z
MG^E`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`''[@^I_I0`V@!S_?;ZT`-H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!\7^M3_`'A2ELQK<93$/3[K
M_P"[_44GT_KH,93$%`!0`4`2_P`#_1:`(J`"@!Q^X/J?Z4`-H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`<?N#ZG^E`#:`'/]]OK0`V@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`'Q?ZU/\`>%*6S&MQE,0]/NO_`+O]12?3^N@QE,04
M`%`!0!+_``/]%H`BH`*`''[@^I_I0`V@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M!Q^X/J?Z4`-H`<_WV^M`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`?%_K4_P!X4I;,:W&4Q#T^Z_\`N_U%)]/ZZ#&4Q!0`4`%`$O\``_T6@"*@
M`H`<?N#ZG^E`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`''[@^I_I0`V@!S_?;
MZT`-H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!\7^M3_`'A2ELQK
M<93$/3[K_P"[_44GT_KH,93$%`!0`4`2_P`#_1:`(J`"@!Q^X/J?Z4`-H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`<?N#ZG^E`#:`'/]]OK0`V@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`'Q?ZU/\`>%*6S&MQE,0]/NO_`+O]12?3
M^N@QE,04`%`!0!+_``/]%H`BH`*`''[@^I_I0`V@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@!Q^X/J?Z4`-H`<_WV^M`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`?%_K4_P!X4I;,:W&4Q#T^Z_\`N_U%)]/ZZ#&4Q!0`4`%`$O\`
M`_T6@"*@`H`<?N#ZG^E`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`''[@^I_I0
>`V@!S_?;ZT`-H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`



#End
