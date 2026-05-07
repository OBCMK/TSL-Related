#Version 7
#BeginDescription
Version 1.1   18.07.2005   th@hsbCAD.de
EN
   - Status display if no dimpoints could be found
DE
   - Status Anzeige, wenn keine Bemassungspunkte gefunden werden konnten
Version 1.0   11.07.2005   th@hsbCAD.de
EN
   - creates section dimensioning on tsl 'hsbLiveSection R12'
   - separate dimlines possible for elements, openings, beams and sheets or by color
DE
   - erzeugt Maßketten am TSL  'hsbLiveSection R12'
   - separate maßketten für Elemente, Öffnungen, Stäbe, und Platten oder durch
     die Zuordnung einer Farbe möglich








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
	String sArDimObj[] = {T("Element"), T("Opening"), T("Beam"), T("Sheet"), T("By Color"), T("All Objects")};
	PropString sDimObj(0,sArDimObj, T("dimension object"));
	sDimObj.setDescription(T("Type of object to be dimensioned.") + " " + 
		T("Select Mode 'By Color' to dim other objects or to filter for certain entities"));
	String sArDimDir[] = {T("horizontal"), T("vertical"), T("both")};
	PropString sDimDir(1,sArDimDir, T("Alignment"));
	sDimDir.setDescription(T("Sets Alignment of dimlines"));	
	String sArDimMode[] = {T("Objects"), T("Extremes")};
	PropString sDimMode(3,sArDimMode,T("Dimension mode"));
	sDimMode.setDescription(T("Dim all objects or only extreme vertices"));		
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(4,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(5,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	PropString sDimStyle(2, _DimStyles, T("Dimstyle"));
	PropInt nColor(0, 0, T("Object Color") + " " + T("(only mode '") + T("By Color") + "')");	

		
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
				nDimMode= i;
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
		String sType;
		int nDimColor;
		if (tsl.map().hasString("Type" + i))
			sType = tsl.map().getString("Type" + i);
		if (tsl.map().hasInt("Color" + i))
			nDimColor = tsl.map().getInt("Color" + i);
		if ((nDimObj == 2 && sType == "Hsb_BeamEnt") ||								//beams or all
			 (nDimObj == 3 && sType == "Hsb_SheetEnt") ||							//sheets or all
			 ((nDimObj == 0 || nDimObj == 1) && sType == "AecDbWall") || 	//elements
			 ((nDimObj == 0 || nDimObj == 1) && sType == "AecDbDoor") || 	//doors			
			 ((nDimObj == 0 || nDimObj == 1) && sType == "AecDbWindow") || 	//windows
			 ((nDimObj == 0 || nDimObj == 1) && sType == "AecDbOpening") ||	//opening
			 (nDimObj == 4 && nColor == nDimColor) ||									//by Color			
			 (nDimObj == 5)																	//all
			){
			
			if(tsl.map().getString("Dir" + i) == "X"){
			if (_bOnDebug)
				reportNotice("\nType: " + sType);
			ptDimX.append(tsl.map().getPoint3d("pt" + i));}
			if(tsl.map().getString("Dir" + i) == "Y")
				ptDimY.append(tsl.map().getPoint3d("pt" + i));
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
			
// error display if no points could be found
	if (ptDimX.length() < 2 && ptDimY.length() < 2){
		dp.draw(scriptName(), _Pt0, _XW, _YW, 1,0);
		if (nDimObj == 4)
			dp.draw( T("No objects with color") + " " + nColor, _Pt0, _XW, _YW, 1,-3);		
		else
			dp.draw( T("No objects of type") + " " + sDimObj + " " + T("on section line"), _Pt0, _XW, _YW, 1,-3);		
		
	}






#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`P4#`P,#`P8$!00%"`<("`<'
M!P<("@P*"`D,"0<'"P\+#`T-#@X."`H/$`\.$`P.#@T!`@("`P(#!@,#!@T)
M!PD-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-
M#0T-#0T-#?_$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`<0!;0,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/W\H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/,/@C_`,D8^$7_`&)6C?\`I'%7B<,_
M\B?"?]>X?^DH^<X/_P"1#@?^O5/_`-(1Z?7MGT84`%`!0`4`%`!0`4`%`'E<
M?PZLKK5H)]7\/>$KJVM-7O=6^W/"L]S=^=Y^V*1&B`4*+@?-O?\`U2\#/R^$
MLGA.JI5:<6E*4K[MWYM&K=.;N]EIV^:CD-.I64J]*#2E*5[7;YN:R:<>G-O=
M[+373L?!Z0Q>$O"T=M?6&IVT>D6BQ7EC,)K>X01+B2)QPZ,,%6'4$&O1RY1C
MA*2C)-<JU6J>BU3ZI]#ULJ48X*BH24ERQLT[IZ+5/JGT?8Z.NP[PH`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`YKQ!K%Q8S:/I.GR6=OJ_B"X-O937RYMP4'FRJ1O1I)/)25EC0[CL9CA$
M=EXL7B)47"E3LI2=E?;35]5=V3:2UT;V3:\_'8J5"4*-)I3F[)O;35]4V^5-
MI+5V;^%-KRKQI\?OAI\'M9BT#XP?%?X6^&=2O]/.IV5O=ZS:Z/<F$>;\S6MQ
M<F1D<PNJ2+E6=70[6"[I5:OAG:LN9='%/HF[-7?R?5Z::7E5\1A';$+F5M'&
M+TLF[-7D];:-;O1V=K\5^S5^T%\"O&?P]^$7@KPK\8OAGKOC3_A%[/3E\.VO
MB2T;4VGM;4"Y1;/?YQV>1*V0N"B%P2F&KCX:4H93AH2BXN,(IIIQ:<4D]&D]
MU\]UH>=P@I0R/!TYQ<91IPBU).+3C%1::DD]T^EFM5=-,^KZ]L^C"@`H`*`"
M@`H`*`/$(OA[9ZAK/AG6]8\)WK^+?#<4D=YXFEOD-S<1F"1'BM+A9C/$C3.'
M5,1*%:4?+YC*_P`Q'*(5:U.M5I/VD-YWU>C347S<R3;NE[J2OM=I_'1R*%>O
M1Q%>B_;03O4;5VN5IJ$E+F2<G=+W4DY+3F:?IG@^QUW3/"7A;3?$]_%JGB73
M](M+;5KV)RZ7-VD2K-(K%5)#.&()4'GH.E>WEU*O0PM*GB9<U112D^\DE=]-
MWY'T654<1AL%1I8N7-5C&*D^\DDI/9;N[V7H8EOK^OPVU]KMU;P:CHEI?WUM
M+::;ITSWD$,$TL?FJ!(YN&Q$,Q1QAVW_`"!B`C\T,77C&5:2O!.2LD^9*+:O
MN^;;9*[OI=Z/CIX[$PA+$32E!2DK1B^9*,FK[OF>GPJ-W?2[5GK>"+R/4?!?
MA#4(I+6:*_T6SN$DME18F5H48%`@"A3G@*,8QCBM\LJ*M@Z52-M8Q>FVJ6UM
M+>AU9/56(P%"K%IIPB]+6U2VMI;M;0ZBNX]$*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\KU3XJVNCZXFF7/@KX@7&
MCR/<11^(-/TN/4+1Y("$EC6&WD>\9Q(2@06Y9A'+(`88I)5\*OGL<-7]E*C-
MQU]]14HWCHU:+<[WTMR7=G)>ZG)?-8GB6&$Q'L98>HX:KGC%2C>.C246ZE[Z
M6Y+NTI+W(RDO3X)X+F"&YMIHI[:=%EBEB<,CH1D,I'!!&""*]N,HSBI1=TSZ
M.$XU(J4'=/8EJB@H`\Z^(^J6EAIVE65[X)\4>,X];O?L,(T22V@EL9S&^R7[
M1-<0?96.&5)5=6$C(JD.Z`^/G->%&G&$Z,JG,[+ELFG9V?,Y1Y7T4DT[V2=V
MCP<_Q,*%*%.IAYU5-V7)RIQ=G9\TIPY'TC)23YFDGS-7YSPR-+LH+VSUCX4>
M+/#.D?V=<+J>O>,-4TO5-]M@M)'=71O[FXE3;Q^\W*JJ!E54`<>"5*E&4*N%
ME"-G>524):=5*7M)R:];I)6T2.#+E1HQE3KX*=.'*^:=65.?N[M2E[6I-KUN
MDE;1)%KX!?V7_P`*5^%G]E_8/+_X132_M'V79C[1]EB\W?M_CW9W9YSUK3A3
MV7]CX7V5O@A>W?E5_GW-."/8_P!@8/V-OX<+VMORJ][=;[]3UZOH#ZD*`"@`
MH`*`"@`H`\^C\771TO2M:UK1;"T\,:[]FC$\5[)=R1+<E4@\Z'R0`I:2-&(9
M@F_<QV*SKY,<PE[*-:M!*G*VMVVN;177+M=I/5VO=Z)M>''-)^QAB,132I3Y
M=4VVN:RC=<JTNTG9M*]W[J;4WPMU/^VOAC\.=9_L_2](_M;POIE[]ATV#[/:
MVOF6T;^5!'D[(USM5<G"@#/%5D5?ZSEN'K<JCS0B[)62O%.R71+HNQ7#>(^N
M91A:_*H\U.#M%6BKQ3M%=$MDNB.#_M/Q1?\`B&;_`(1SQCX.TW5=1U>_TZ72
M_P"PENC#'`66&XO%6X2>4[+>5<AXES<6V,")EN/*]MB:N(?U>M!2<I+EY;V4
M=$Y>\I/2+6\5[T?Y6I^+]8QE;%/ZK7A&<I3CR\E[*.BE.TU)Z1:T<5[T/Y6J
MGKGAF]?4?#?A_49(H+>2_P!-MKEHH%V1H6C5BJ#)PHS@#/2OH,%5=;#TZC5K
MI/3;5'U&75GB,+2JM)7BGIMJEMY&W72=@4`%`!0`4`%`!0`4`?/OC7X]1>'_
M`!`-"\&>"M>^*:Z)=BV\6W'AV5'30/FB#"5F'EM*J2^8T)='"C.,;BH![9H>
MNZ1XETNUUO0;^#5-)O-_D7,))1]K%&QGT96'X4`:U`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`>>6GP_^P,8;'Q5X@LM(L(ITT/38+>P2'1'>,Q(
MUJ/L^=L2,ZQ1R&2-1(P*LJQB/R*>4^Q]V%62BK\J2C:%U9<ON_95U%.Z5]4T
MHI>%2R/V#Y:=:2@K\D4H6IMJRY?<VBFU&,N:*NTTTHJ/4>&8[>'PWX?BM(-1
MM;6+3;9(8=0B\JYC01J%69,#;(!@,,#!R*[L$HQP].,$TK*U]'MU7?N>CET8
MPPM*,$TE%64M))66ZZ/OYFW72=@4`%`'E'Q`^!'P3^*UV=1^)?PC^&_CS5AI
M_P#94>I:[X<M+Z\AM<NPBBN9$,L2AI9&&QAM9V88)S43@JD7![/LVG]ZU7JM
M2*E-58.$MFK:-I_)JS7JG==#RK]F[]G_`.!?A#P#\)/'/A?X.?#'0?&[>%K"
M_'B&R\,V<6HK/<62"=UNA'YJEUED4X8`AV'0D5Y'#<I3RK#5)R;E*$&VVVVW
M%-ZNYX/",IU,DPE6I)RE*G!MMMMMQ3;NVWN?5E>T?0A0`4`%`!0`4`%`'SOX
M>U"8>*K7POI?A[X>:,?B;X9G\;7]Y;:,H,S"6".:*Z@256N'?[:I\]RH.R0;
M6+$I\AA*K6*6&I4Z<?;0=1M1WU2:DDTY-\WQ.VS5G?3X/`UY+&+!T:5*'MZ;
MJR:AOK%-2BI)R;YU[[:O9JSOIZ;\++^VU3X8_#G4[+3+71+/4?"^F74&G6Q)
MBM(WMHV6)">=J`A1GG`%>UD56-?+</4A%13A%I+97BM%Y+8^BX;K0Q.486K3
M@H1E3@U%;).*:2\ELC#TC6-:@O\`Q'??V]>>*OL.LR6FJ>&TBLS/HMOYKB"2
M%(UCE(:%HIV29I7DC^:'G;'+S8?$5H3J3YW.TK2A[MX*[LTDD_AM)J3DVM8:
MV4N/"XK$0J5:GM'4M)J5.T;TU=\KBDE+6-I-2<G*.L-;1EVG@^]FU'PEX6U"
MYDEFN+_2+2XEDE4J[.T2L2P(!!)/((KTLNJ.MA*526[BG]Z1Z^55I8C!4:LG
M=N,7]Z1T==AWA0`4`%`!0`4`%`!0!\<_LVZQH7A?2/C3H_BMM/\`#>N:+X[U
MB^U>UO;]+B46LDA:*9V)+%)`'D5>0HE"K1L&QZ9^SI:WEOX"NYI[633;+4-;
MNKK3-.:X^U?V?9D((K;SLDR&/:4);#*RLC!60J`#WJ@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`/"_"G@6_L_!&A:C\4-7\7^(-7TWP996NH6+W<
MUU-8WD<):[E@^Q'?-=;L*DZ;[@%#Y<A,AS\O@,KJ4L%"IF4YRDJ<4U=MJ27O
M-<FKG?:2O-6]V6I\9EF35*67TZN;SG.<:45)7;<9*/ON/)K*=]%)7J*WNR]Y
MW]%'B;3O#.A>&Y/'GB#1/#^J:C%;VCMJ5]!:">^*#='&20K.6#85,]..*]CZ
M[3P5"F\=44).RU:5Y6V72_DCWEF%++\-2>958PE))>\TKRMJEJDW?HOD6M`\
M8>&_$WG+HNL:=>SP2W$;P17<4D@$4K1,^U&)V%E!!]&7IG%7A,PP^-NJ,TVK
MZ75]':^CV-<#FN%S"ZP\TVKZ)IO1VO9-Z7V]4=+7:>@%`!0!YA\$?^2,?"+_
M`+$K1O\`TCBKQ.&?^1/A/^O</_24?.<'_P#(AP/_`%ZI_P#I"/3Z]L^C"@`H
M`\+@\)^)-.GM;#5?"^B>.;72--GL]*D?[/:V1E9T=)IDDWRPRN2RSN!<Y$,4
ML2JTLL-?+QP&(H25.K251134=E&]TTVG=IO:;]_92BDY2B?&0RS%8>2I5J,:
MRC%J/PJ-VTTY)WE%O55&O:?#&4$G*<#TSP1I/]@>"_"&A?VQ_P`)#_8NBV=A
M_:O3[=Y<*)Y_WF^_MW?>;[W4]:]K+,/]3P=*AS\_+&*YN]DE?=[[[OU/HLGP
MOU+`4,-[3GY(17-_-9)<V[WWW?JSSJ?Q)\6I[[P[K&C67PZE\,>)O-6PTB]F
MO(;R3,1FMVEOD#)#NA29W5;:78\:1!I!*9HO'EC,UE.G5HJG[.=[1?,I;7C>
M:NE=7;7)*S2BFT^:/@3S#.IU*5?#QI.E4O:+<U+;FBW-74;Q3;2IRLTHIR4G
M./I_A;Q#9>+?#'ASQ7IL5U!IWB;2[;5K6.Y55E2*:)9$#A20&"N,@$C.<$]:
M]S`XN&/PU/%4TU&<5)7WLU=7\SZ/+<=3S/"4L9234:D8R5][22:O:^NNNIXY
MI+1&"3Q!K%E\-=:\)ZC=0-?Z1I/A8I>Z/)*V(Y+R<W$JR^1YK+*QAAVJTDIV
M*C(?G,.UR^WK*G*FVKQC#WH-[.3YI)\M[2?+&RO+1)H^4PK7*\37C2E2DU>,
M:?O0;>CG+GDGR7:D^2-E>?NI-/T;X6:M<Z]\,?ASKMY':PWFL^%],OYTMH1#
M$LDEM&[!$'"*"QPHX`P*]C(L1+%9;AZ\[)RA%NVBUBGHNB/>X;Q4\;E&%Q%1
M).=.#=E97<4]%T79'=UZI[04`%`!0!@_\)'I_P#S[Z]_X)+W_P"-4`'_``D>
MG_\`/OKW_@DO?_C5`!_PD>G_`//OKW_@DO?_`(U0!S=G\4_!-_I'A?7K+4=1
MN-'\:+;OH=TFBWVR]$\1FA,?[KG=&"PSV%`%L?$3PH==N/#(N=5.O6EM;7DM
ME_8M]YB0SFX$#D>5T8V5UC_KBU`%27XI^"8-3_L:74=1CU3RTE^S'1;[?M:Y
M^RJ?]5WG(C^M`'A?Q;\<?"S7-5\)Z<MY/+XG.NZ.+F+^SKZ"5]-DN;>T=2=B
MAE9=<BAQR2-090,2,"`?2-KK&BV-K;6-CIVK6=E9Q+!;V\&@7D<<4:@!551%
MA5````X`%`$__"1Z?_S[Z]_X)+W_`.-4`'_"1Z?_`,^^O?\`@DO?_C5`!_PD
M>G_\^^O?^"2]_P#C5`!_PD>G_P#/OKW_`()+W_XU0`?\)'I__/OKW_@DO?\`
MXU0`?\)'I_\`S[Z]_P""2]_^-4`<D/B]X#.I:AHZW^M-J6DBU-W`OAW4BT0N
M+J:TMR<08^>XM;B,8[QM7`LRHMM14G9M:0D]4[/IW1V_4*L4K\JND_BBM&KK
MKV.B@\9:+<7,]G%'K_VJVBCFDB;0+]&5'+A&P8AP3&X_X":VH8JGB&XPO=6W
M36][;I=F95L-/#I2E:S[-/;T;[HM_P#"1Z?_`,^^O?\`@DO?_C5=)SE:X\8:
M+:2V,%P-:AFU*<VUJC:)>YDD$;R%1^ZZ[(W;Z*:`-72-7T_7++[?IDTDUJ)Y
M[4EX7A99897AE4HX#`K)&Z\CMQQ0!I4`%`!0`4`%`!0`4`>/>#]&\;V5CIU_
MJ#:V_BC25FTO6(M9UD&PUUR(V;4;=(FG^RJTB,8XPD>Q))8VA`\MD^>R[#8V
ME",ZE_:1O&7-+W9[>_%)RY=5[JM&R;3BO=:^5RK"9A1IQJ5>;VL;QDIR]RH]
M+U(I.?(FU>*M&R<HN"]UKM/"VGO+X%\.:5K.G2VKR:#;6E]87.TO&3`JR1/L
M)7(Y4X)'7!/6O2P-%O!4Z5:-O=2:?IJG;[CU\MH.674J->%O<BG%]/=2:=KK
MR=F2Z/;6WAR>T\+V-IKUS:SI?:H=0N'-Q%"[7`<Q23.V]G9KAR@^;Y87W$$+
MN>'A'!26&@I->]*[U2O*]FWK=\SMOHG=[7K"4X8"4<'3C)I\TN9ZI7E>S;=[
MMR=M]$[O:_F<&M:[/=^'-$\5:/XYTJPMK":XU*XL;:]N)KC4PVW8\]DS+';L
MCO-&L9<'(1_LQA6*?Q88FO*=.CB83BDFVTI-N?FX72BT^:-F[[/V;BHR^=AB
M\3.=+#XRG4C%1;DTIMN=]G*#:4&FY146[Z*7LW!0GZ9X(_X27_A"_"'_``F7
M_(X?V+9_VY_JO^/_`,E/M'^J_=_ZS?\`<^7TXQ7M99]8^ITOK?\`%Y8\VWQ6
M7-MIO?;3L?19/];^H4/K_P#&Y(\^WQ67-MIO?;3MH9?C;X@Z3X&T_4[N^T[Q
M1?S:=IDNI+'IOAW4=0C=45SM,UM!(B,2AX)R`0<8(SOB:WU:C.K:_*F_N1T8
MS$?4\/.O:_*F[>BN>6_LX?$32/$/PM^&.B0Z;XKM-0T_PWIVGLUSX:U.WMB8
M[*)@WGRP)&H9,$;B`V1L+JT;OXW"M1SRG#Q:UC""WOM%?U^*NK-_/\$U7/(\
M+"2LXTX1WOM"/Z??NKQ:D_HZOH#ZD\M;Q_K2C1[A?"<#V?B26[714_MA%NM1
M6)9)8EC1HQ&LL]O$\T:22H`JD2-&P('AO-JRY)*EI._+[VLK7:LK6O**<HIR
M6GQ.+/FWG>(7LY*BN6?-R>\N:5DVK)JW-."<HIR6FDG%IG?:'K.F^(]%TCQ#
MHUS]LT?7;*'4;&X\MX_-@E0/&^UP&7*L#@@$9Y`->KA<33QE&&(HN\9)-/NF
MKK?78]O!XNECL/#%8=WA-*2>JNFKIV>NW?4\UMO%NL>.[#3+3PT/"]@-3T[^
MT;N;48&UFQNH?-D@GL8_*DA/GQLJB9G!$1=4V2EF,?BPQ]7-(1AA^575W=<\
M6KM."LX^\OM7TC=*TKNWS]/-*^<TX0PG(N:/,W)<\6KN,H*SC[T6K3;TBVER
MRN^7L?`.JZ9KG@7P7K>B:7%H6C:QH-C?6&FQ(D:6=O)`CQPJJ`*H1650%``Q
MQQ7I937IXK!4:U&/+&48M+LFDTM--%IH>MDF)HXS+L/B,/#DA*$7&.BY4XII
M:::+330\.T!M%\8>*M;G^%>D?!SPSJT_AZTU'Q/J\OAF/6I[V6_GNEGLYGMI
M[9E:.2P8RB1G,C2+E4,9W_+X1T<PQ4Y99"E"3@G.7(IMN;E>+<90U3A[UV[M
MZI6U^-P+P^:XRI+)X4*<W",JDG351R=24U*#<94W>+IOFYF^9M72:U]V\$>)
M/^$Q\%^$/%_V+^S?^$JT6SUC[)YWG?9_/A27R]^%W;=^-V!G&<#I7U.68S^T
M,'2Q=K<\8RMO:Z3M?3:Y]ID^8?VK@*&.Y>7VD(RM>]N9)VOI>U][(ZBNX]$J
MV-C9:996>FZ;9VNGZ=I\"6UK:VT2Q101(H5$1%`"JJ@``#```%12I0H05.FD
MHI626B26R2[&=&C3PU.-*E%1C%)))622T226R71%JK-`H`*`"@#Q*'7O@[<2
MVOBBW\&W,\][-'?V^KQ_#K46::61@T<R3"TRS,S*0P.22"#DT`3WMU\)]1NI
M[[4?AYJ%_>W+;YKBY^&6I2R2-ZLS69)/UH`Y'XI:M\*M3\+^+I]3\'W,NOZS
MH][;6MWJ7P_OXY9IQ:2%1YTMJ.52(MDM\JQDD@*2`#P#PIJ'PU\+?!3]E>]O
M?"LMI>V%OX9@U>]L_!5Y<&^9M,:-DAFAMV%^9)FCVB$RF4X9=PYHV#8Y#6O'
MGPID_;4\,:VVE?$BV@M/AW;VEOX='POUR,W*M-JS7-RVGM9BX8HRV*K*L)0A
MY`7S&0`#SO5?''A.?]I#1KZ#1/&46A6?V"6>QD\!ZQ!,Z_\`"2:WN"636HEE
M)CE@7:D;$^6Z8)@D5`#R;3_&D%U\=M0&C>!OB?XFM(;3PK?'3]+\$ZC-.L-M
M+X*N;US:M$LBKY-G?98H%?[5'@E;E2P!]]_LS^-?`>M:1K^FWW@OQFFJZ]\1
M_%4UHNH?#C5C%9POJUT8H;B[^RFWMGC3"-')*IC*[2`1B@#WC_A-/A=_PD7_
M``B__"#^,?[2_M'^RO._X5/KOV'SO,\O=]N^P_9O)W<^?YGE;?GW[?FH`@N?
M'?PJL]:N-!E\"^.&OK6]:P>6'X0^()K4R*^PLMTE@8'CR,B57,97Y@Q7F@`U
MKQW\*M`U6^T>^\"^.)[O3Y/*EDT[X0^(-2MV/K'<6]@\4H_VD=A[T`3^(?&G
MPN\,:Q>:%J7@?QC<WMAL\R32?A/KNKVIW(KC9=6EC)#)PP!V.=IRIPRD``/$
M/C3X7>&-8O-"U+P/XQN;VPV>9)I/PGUW5[4[D5QLNK2QDADX8`['.TY4X92`
M`5/%GB[X::&L^E7'@OQ:U]=Z>)X9K#X7:U>P)YB$ION8+)XHF&1N#NI3^,+B
MNO`?[S3_`,2_,YL;_N]3T?Y'QSI>M2Z?J&J:K#\,_B7?VV[P9!9W^G^#[JXB
MEN-.\4:C=Z@T4RIM8O;SVZJP/[PX3^&OG<VXAI83-<70E1JNU:JKJG-Q_B2Z
MI:I>7R/>RS(JF(RW#5HU::O2I:.I%/\`AQZ-Z?,^T-+^*?A2[\:>(DAM?''G
MPZ)I9DMY/!&M1SHIFOMKM$UL'5&(8*Q&UBC@$E&`6`QE/&XFI.FI)*,5[T91
M>\^DDG;SM8,;A)X+#TX5&F[R?NRC);1ZQ;7RW.KM?BAX5O;6VO;&W\:7=E=Q
M+/;SP>#-8DCEC8`JRL+;#*0001P0:]@\HS]2^(6CM>>'S#X;\8W\<5^S3SR^
M"=7W62?9IP)H\VV=Q8I%\O.V9NV:`-?X<+-_PC,LLUI?V7VW7=:O8HKVTEM)
M?*EU*ZEB9HI55TW(ZL`P!PPH`[N@`H`*`"@`H`*`"@`H`X;QAH4WB"ZT2RN%
M\2OH0:4W0T/79]'FCG)C$4CRP30RM$J&?<@9@25.QBJE?+S#"O%RA"7-R:WY
M9.#OI9MQE%V2O=7?31V5O&S7!2QLZ=.7-[/6_)-P:>EFW&49.*7-=)OH^5M*
MW)Z;IOBK3OBCX;L;J+4;OPIH_AG6[>PU(W$UT'1YM'-O'=R2$L;E3'=JK.69
MXU#[V<RA>"C1Q5#,Z=.2;IQA42=V]W2LI-_:5I6O=M:W;YK>9A\/C,/G%*G-
M-THTZJ4KMZ-T.53;UYU::3=W**O=RYK=9IWCG1-;BCM6GU'PQ>ZI;PR6/]HP
M);M.LR_NFMI&W0SOR"44N4+()%&Y0>^CFE'$I1NX-I6NK7OMRO6+?DKM:72N
MCT\/G.'QD5!MTY22MS)*_-MRMWC)^2;:TYDKJ_0>'-*FT'P_H6B7.J7^N7&C
M:?;V,NI7SF2XO'CC5#-*Q)+.Y7<Q).2377@Z#PE"%&4G)Q25WN[*UWYO=G=@
M,-+!8:GAY3<W"*7,]7*RM=^;W?F>'_&CQ;\$O#5Q<CXI?#;Q!XSGAT-KJ2XM
M/A'J_BVW%D#+F*2\MK*>WBY64F*21=H<,P"N&-XB4*=*4JGPI.][6MUWT^_3
MN7BITZ5"<ZJO%)WO:UK:WO9;=VEW/)_V5?&'P+U3PC\)=+\(?#'Q'H7B^+0(
M+=]5D^#>LZ1;+=):$W4C:J]@EJIDQ*=YF'F&4+R[A3Y/#+_X2L/'2ZA%.S3U
M2U=XMIW>M[ZWN>'P>_\`A%PL;IM0BG9QDG))<SYHMIW>M[N][O4^X:]P^D/F
M/^TO#NC^);;3/#_@SXAK<^,-?U'PUJ<=UX@N;9[5)+6^NY7T^&6\'V59)+/<
MDL(B1E4M&Q*H*^)]MA\-B%2P]&I>I.4'>;5KQG)N"<_=NXW3BHIK6+T1^=_6
M,+A,6J6&H5;U9SIRO.2M>-2;=-.HN12<+J45%-:Q>B/HW2K6UL=,TVRL=,BT
M6RL[6*"WT^*..)+2-5`6)5C)10H`4!25&..*^QH0C2I1A"/*DDDM%9=M---M
M-#[[#4X4*,*=.')%))1T5DEHK+33;33L>(:=K>A>/_$%Y9VNF?#Q=0T_PSI6
MOZI?7VG1ZHS2737,;0$!XS&819C)9F)$JC";?F^8HXFAFU=PC&GS*$)2;2EK
M+F5MU;EY>K>ZVMK\=A\9AL\Q,H0A2YHTZ<Y-Q4]9\ZY=U;DY-;M[K16U]6\$
M>)/^$Q\%^$/%_P!B_LW_`(2K1;/6/LGG>=]G\^%)?+WX7=MWXW8&<9P.E>]E
MF,_M#!TL7:W/&,K;VND[7TVN?39/F']JX"ACN7E]I",K7O;F2=KZ7M?>R.3T
MV[DO;"/Q?J.G^%]8M-3LOL^KQV6F`7=G`4W2QRR-*YG$9`5XMJL>2%RH1N"C
M4=6'UNI&,DU:5HZI6U3=W>VSC9/RNK/R\/5=:FL=5C"2DK2M'WHJUVFW)\UM
MG&R;Z*ZY7T?PZ\0WOBWX?>!?%>I16L&H^)O#VGZM=1VRLL22S6Z2.$#$D*&<
MX!).,9)ZUV9/BYX_`4,5424IPC)VVNTF[>1WY#CJF9Y9AL9524JD(2=MKRBF
M[;Z:Z:G8UZ)ZP4`%`!0`4`%`'DWA#_DD7PQ_[!?AS_T*UH`]9H`\=^,MK#>Z
M7X;LKB\@TZWN[W4X);N8$I`K:'J@,C8YPH.3CL*`/$M2T'3=/^"?['N@6OB;
M2]4TS1?$/@:"TUJ!7%OJ"P6ZF*2('Y@)O+4)G_GHN:-@V/3-:^$7PN\>?&?Q
M;K7CKPU\/?'^H6_@OP]96^DZ[H5OJ4^EQ+>:R_GJ9T8(DYD*C;@DV;9Z+1L&
MQY%8_#3X2VO[0?B+Q;_PDWAU?']UIVGW4]G!X7=IH\^*;KR[DWH&&ED=%T]A
M]Y%ME+$QA0#8-C,^"?A?X?Z9^TUXEU?0?BA!XE\12>!H;=M`'AZ[LWCA_L_P
MTC3F>3]U@16VG2!02Q.H,A"FW8N;!L>]?L^6L%EX=^(4-MJ5EJL;?%'QA.9K
M59E1'DU>Y=XB)41M\;,T;$`J6C8HSIM=C8-CWF@`H`*`"@`H`S-:_P"0-JW_
M`%Y3?^@&NO`?[S3_`,2_,YL;_N]3T?Y'@&F_VC_PI/P5_9?VW[3_`,)?H>_[
M+NW^1_PD=OY^=O.SRO,W=MN[/&:C&_[]BO\`K[6_].S+P?\`N>'_`.O5+_TW
M$]#TF"S3XS^/KF.^\S4)?!7AJ*:R\EAY,2WFMF.3S.C;R\HVCE?*R?O"O)I_
M[Y4_PP_.9Z4_]TA_BE^4#4^%O_),OAU_V+&F?^DT==QQG=T`%`!0`4`%`!0`
M4`%`!0`4`%`!0!C0:#ID7A^'PO<VT6IZ-'IRZ7+;WT:3)<6XC\LI*I&UPR\,
M",')XQ7-'"4HX=8:2O"W+9ZW5K:]'=;G)#!48X98.2YH<O+9V=U:UFMG=;Z6
M.=UW3+^WC\):1I\WB,:##.EG=W%I?O)=VY1`UK/--(6EG02Q(L@)8N909MT(
MF!X\50G!4J5-RY$[-IOF5OA;;NVKI)[WO[UX\QP8S#U*:H4*3E[--)M2;DK+
MW9-N\I*Z2EOS7O.\.>[,^,+?6?#.FWL+ZCI\5_<S3:S9NL"-;B"811W<!8$2
M$R0_-&&C=H7<B#,<='^UPK4Z<U>*;]Y::6=E)=]5M=-INT-(B_VZG7HTJBYH
MJ3;FM-.65E.-]]5JKQ;BW:'NQ,[X(_\`)&/A%_V)6C?^D<58\,_\B?"?]>X?
M^DHY^#_^1#@?^O5/_P!(1Z?7MGT9Y1))9Z[??#_QKXA\&Z<RV%P)M!U>WOS-
M=:8U[`T(,J%(R(Y!*L3*C2CS'B8KM3S8_!;ABIT,97HK1^[).[CSJVJLM'>S
M2<M6G:RYE\RY4\;4PV/Q-!:.\)*5Y0YX\NJM'25U%I.7O.+:LN:/3?#KQ#>^
M+?A]X%\5ZE%:P:CXF\/:?JUU';*RQ)+-;I(X0,20H9S@$DXQDGK7;D^+GC\!
M0Q51)2G",G;:[2;MY'H9#CJF9Y9AL9524JD(2=MKRBF[;Z:Z:G&Z;XIUZZTJ
M^\0ZU=^$O$_A*>;[%?Z3I6FO'=Z+ND$<\5V\ES)'<&W#D3CRX&58Y&V$@1'S
MJ..KSI2Q%9QG2;LXQ6L-;-2;DU+EO[^D6DF[7]T\K#YEB:E&6)Q$H5*+=I1C
M%J5.[M)3;G)2Y+_O%RP:2D[7]TZWX9Z[J'B?X<?#_P`3:JT3:IXA\-Z=J=XT
M2;$,TUO'(Y5>PW,<#M7?DN*J8W+Z&)J_%.$9/U<4V>GP]C:N8Y5AL76^*=.$
MGTUE%-_BSMJ],]@*`"@`H`*`"@`H`*`/)O"'_)(OAC_V"_#G_H5K0!ZS0!X[
M\9;+^T=+\-Z=]KLK#[?>ZG;?:;R7RH(-VAZHN^1\':@SDG'`!-`'B6I>&/[*
M^"?['OA;_A(?#&H_\([XA\#VW]KV-_YVG7WV6W4[[6?:/-27ROW1P-_F1]-W
M!L&Q]`:3HOV?XS^/O$7]K:+-_:G@OPUIW]F176Z^MOL]YK;^=-%CY(9/M6V-
M\G<UO.,#9R;!L>$VGA;P=:_'#7]0N_B)9?\`"4SZ+I@DT.UTJ>X2*U_X3"^N
M;:4W0(0O)<2-:M%C,31LS$K1L&QQWP2\->`=._:>\4:GH/Q,3Q'K[>!((3H@
M\/W5FRPG3_#:/*9W/EX6*UTV4*.3_:13@V[EC8-CW;]G2*.#PU\1$BN8+M3\
M5?&;EX@X`+:U=L4.Y5.5)*GC&5."PP2;!L?0%`!0`4`%`!0!F:U_R!M6_P"O
M*;_T`UUX#_>:?^)?F<V-_P!WJ>C_`"/GRQO;JP^"/@F>SG>WF?QCH-LS)P3'
M)XDMHY%^C([*?8FHQO\`OV*_Z^UO_3LR\'_N>'_Z]4O_`$W$]'TF"S3XS^/K
MF.^\S4)?!7AJ*:R\EAY,2WFMF.3S.C;R\HVCE?*R?O"O)I_[Y4_PP_.9Z4_]
MTA_BE^4#4^%O_),OAU_V+&F?^DT==QQG=T`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`<EXEL]3N[SP^MM!?W>D-=/!J<-GJ3Z=+`C(3'<AT96D",H0Q!AD3%^6B5
M6X,;3J5)TU%-QO9V?*UII*Z:;L]'&^SOJXI/R\PI5JLZ2@FX7M)*3BU=:2NF
MF[-6<;ZJ7-JXI.FMMXMMM7T"QE9=0T2RN/.?4XI_)E:(6]Q'Y5U$3\[;VMV$
MB9#L7S'%Y:F3)0Q=.K3IO6">][.W+)6DNNO*[K=W]V-E?)4\;3KTJ4O>@G?F
M3L[<LE:2ZN_*[K1N]XQY5S9/P1_Y(Q\(O^Q*T;_TCBK#AG_D3X3_`*]P_P#2
M4<O!_P#R(<#_`->J?_I"/3Z]L^C,9?#OA]-/U724T+1ETO77N)=2LQ91B&\>
M?/GM-'C;(9-S;RP.[)SG-<RP=!4Y4E!<LKW5E9WWNNM^M]^IR+`8:-*=%4X\
MD[\RLK2YOBNMGS=;[]2UI6EZ?H>F:;HNDVL5AI>CVL5E96T0PD,,:A(T7V"J
M`/I6E"A3PM*-&DK1BDDNR6B1KAL-2P5&&'H1M"*22[)*R7R1?K4V*MC8V6F6
M5GINFV=KI^G:?`EM:VMM$L44$2*%1$10`JJH```P``!44J4*$%3II**5DEHD
MELDNQG1HT\-3C2I148Q2225DDM$DELET1:JS0*`/-_#W@:7P_H7A^#1+UO#F
MJV%O&;RWCW7%A<2LA\\/;;E4%I6:4R1&-VD&YF8/(LGC8/*W@Z%.-%\DDE=;
MQ;MK>-TM7[UXV;EJVTVGX&`R9X'#4HX>7)-)76\&[>]>-TM9/FO'EDY:MM.2
MEZ'`LR00K<R12W"HHE>*,QHSXY*J2Q49Z`DX]3UKUXIJ*4M_Z]3W8*2BE)Z_
M=^&OYLEJB@H`*`"@#R;PA_R2+X8_]@OPY_Z%:T`>LT`>0?&#39-8L/#&D0SV
MMK-JE_J5FDURY2*-GT/5%#.P!PH)R3@X&:`/&=7\%WNA_!W]D;P1/JN@W=[X
M1\1^"K.>_M+EI+.Y:RM@9&@D*@NK^0WEDJ-VY,XSP;!L>^Z7X<N+7XO>.?%K
M7VEO::WX/\.Z1%9QS$W4+VMWK,KR21XPL;B^0(V26:*4$#:"38-CXV_X13Q)
M<_M&^*[Z#4?%>EV4^AZ5Y<UM96S1C'C?4&,:M+`X(52)^23\^22F%!L&QQ'P
M$\%>*X?VJO$L\^K>-=(MF\!(BZK_`&?:+O;^R_"(\K=);&/JKK@+N_T?KD.6
M-@V/J?\`9Q\.:U9:-XWDN_$WB>%;?XH^,'>QGMK*-+I3K%TRRO\`Z.)!YBLK
MY1E4A@5`!`HV#8]Z_L#5?[1^V_\`";^)_LWVGS_[/\C3O(V;L^5G[-YFS'RY
MW[L?Q9YH`CB\.ZO'>QW3>._%<T"3B4V;V^F")E#9\LE;4/M(XX8-C^+/-`$G
M]@:K_:/VW_A-_$_V;[3Y_P#9_D:=Y&S=GRL_9O,V8^7._=C^+/-`$<OAW5WO
M9+I/'?BN"!IS*MFEOIAB1=V?+!-J7V@<<L6Q_%GF@`O?#NKW5U/<0>._%>F0
MRMN2UMK?3&CB'HIDM7?'U8GWH`I^)M#U2YM]8O8/&7B33K8VKL+"W@T]H%`C
MP0#);M)@X)/SYY."!@#KP'^\T_\`$OS.;&_[O4]'^1X381:WIWP=\(ZCI_BO
M6[,W7BW1K+[.EO9/'''/X@MX)`N^`MG9(V"6/..O2N#,<-4EC\4XU9+]]6T7
M+_S]GWBV=F`Q%.&!PT72B_W5+^;_`)]Q[21W&AZ)J<?QL^(0?Q'K[#_A"/#&
M+MH+,-)_INN_N^(`F%Z\`']X<DC:!P86G*CBJBE)R]V.]N\^R1W8B<9X:#C%
M1]Z6U^T>[9W7PM_Y)E\.O^Q8TS_TFCKTSSCNZ`"@`H`*`"@`H`*`"@`H`*`.
M2UM=:NM:TK3M+U>ZT>&33KVY>6*VBG1ID>W6(2"13\N))"54H3C[PQD<&)5:
M=:-.E-Q5I/9/5.-KW6VKVLWW/+QBKU,1"E1FXKED]D]4XVO=;:O1--]RQI%Y
MXE6ZBTO7](@D9+/S7UK3I56SFE4JI4P2.9H7?)<(/-154@RE@-U8>IB5)4J\
M.GQ+X6_1OF3>Z7O)+1ROOIA:N+4U1Q,%M\<?A;5E\+?-%O=+WDEHYMVOTM=I
MZ`4`<'XV\):]XGT_4[71?B#XC\&2WNF2V,2V5G87,"2LK@3.LT#2L1N&565,
MA!@J26K#$TI5Z,Z<'9M-)[VNNR:_->J.;&498C#SI4W9M-)[V;5KV33=O)KU
M6YY7^S5X-\0:#\)/A3=:C\2?%WB&WE\.6EZNG74%B+9(IX`\<(;R3<;8Q(H'
M[X#*`*J1[8E\7A.DZ6389-[PB^NB:NEJY/1.V_HDK17SW`]&5#(,(I/>$7UL
ME))I+FE)V2=M[=E&-HKZ0KZ$^J"@`H`*`"@#G)_&'A*UFFMKGQ3X<M[BW=HI
M8I=2A1T<'!5@6R"",$&N.68X2FW&56*:\U_F<$\UP5*3A*M%-=.9:?B='78=
MYYAH/A=;*S-O9Q^'-,\6:`D<+ZAITJRR7;^5_P`OR^6K;9,AV0EB<A@P8*P\
M3"8'V4.6'*JD+:K5O3[>B=GNUKW3O9GSF!RU4:?+3Y8U867-'5MV^WHG:6[5
MWW3NDS9^&>BS>&OAQ\/_``[<W=A?W&@>&].TV6YL93+;S/%;QQEXG(!9"5RI
M(&00<"NC)<,\%E]##R:;A"*NM4[12NO+L=?#V#EE^58;"RDFX4X1NM4[12NG
MIIIIY';5Z9[`4`%`!0!Y-X0_Y)%\,?\`L%^'/_0K6@#UF@#QWXRZ=>:OI?AO
M2=.A^T:AJE[J=I;1;U3?*^AZHJ+EB`,D@9)`H`_-OXH7_P"TEX6_9:\+>%/%
MOPWO?AUJGP@M-,;0=8M;W2[E7?2]-WB?SH=0E=9E,%RX3[/M*PJWF!G$-&P;
M'U_^SSK/AK5/%^HZIX/^(T_Q975O!OAV#6-:O+_^T;J,QRZRP\R6,K%&!,TJ
MA!&A)=\9V'!L&Q1L_B#XT?X\^(?#3^(M1;0K30]+N8K(L/+223QI?V+L!CJ;
M6*.(_P"RHH`XKX%?$'QIK_[57BK0-9\1:AJ&C#P!!<_9)6!3S$T[PQ.C=.HE
MU34'^MS)ZC`!]!_LV?\`(K?$;_LK7C?_`-/EY0!]#T`%`!0`4`%`&9K7_(&U
M;_KRF_\`0#77@/\`>:?^)?F<V-_W>IZ/\CP#3=1O-+^"?@JYL9O(FD\7Z':,
MVQ6S%-XCMX95P01S'(XSU&<C!`-1C?\`?L5_U]K?^G9EX/\`W/#_`/7JE_Z;
MB>@:1>W3_&OX@Z<\[M8VG@CPQ<PPG[J227NN*[#W(BC!_P!T5Y-/_?*G^&'Y
MS/2G_ND/\4OR@:_PM_Y)E\.O^Q8TS_TFCKN.,[N@`H`*`"@`H`*`"@`H`*`"
M@#E?$UWXFLY?#T?AVVLY(+_4OLFJ7-Q;/<?8K<PRE)A&DB,X\Y8(B`?E$Q<X
M6-C7!C:F)INFL.E9NTFU>RL[.R:O[UEY7N]$SS<QJXNDZ2PJ5G*TFTWRJSL[
M)IOWE&+[*7,]$S1TZ#Q!#,QU74]&O;;80L=IIDEJX?(P2S3R`C&>,#J.>,':
MC&O%_O9)KRBU_P"W,WH0Q,9?OIQ:\HM?BY2_(V:Z3K"@`H`\P^"/_)&/A%_V
M)6C?^D<5>)PS_P`B?"?]>X?^DH^<X/\`^1#@?^O5/_TA'I]>V?1GE%_\7O#4
M&I^&]/TJ/4=<36/$=UX;O)[73[MA93P6EW/*N%A;S)%>T\MHP0R[RQX0@^#5
MXAPT*E.G2O+FFX-I2T<8RD_LN[3C9K=7OT/F:W%.$A6I4J*<^:<J;:C+W7&$
MY/:+NTX6<5JKWZ,]2@F2X@AGC$JQSHLBB6)HG`(R-R,`RGU!`([BO<C)2BI+
M_(^DA)3BI+K\OP>J^9YUI_B_4_$VIVNDZ%]@T>XA\-Z?XCU!K^T>\0)>M,MO
M'$4EC)*FTN=Y8#K%@'<VWQZ.85,;45*A:+4(S=U?X[\J5FMN65[^5NMO!H9I
M6S"M&CA[1:IPJ2NG+^(Y**5I1VY)7O\`W;;NW1>"/$G_``F/@OPAXO\`L7]F
M_P#"5:+9ZQ]D\[SOL_GPI+Y>_"[MN_&[`SC.!TKLRS&?VA@Z6+M;GC&5M[72
M=KZ;7._)\P_M7`4,=R\OM(1E:][<R3M?2]K[V1RMI%\4?#\&G^']*T#P#K&C
M:5;P6<&K7?B*[L)WC5%7<UFMG,H9<$8$^'VYRF[:O#3CF>#C'#TJ<)1BDE)S
ME%V2_EY)+3_%KOI>R\RE'.,%&.%HTJ<H122DYRB[);\BIR5U_CUW]V]EU7@C
MPW_PAO@OPAX0^V?VC_PBNBV>C_:_)\GS_(A2+S-F6V;MF=N3C.,GK7=EF#_L
M[!TL)>_)&,;[7Y4E>VMMCT\GR_\`LG`4,#S<WLX1C>UK\J2O;6U[;79R>@?#
MY](L[:T@L_#FA:GX:1+?1_$&D6RK<74+.)KE+F!H\*DLV[S4$C^829@T4NTQ
M\&$REX:"A%1C*&D9Q6K5[R4E;:3^)<SYOB3C*UO+P.1O"4U",8PE3TC.*U:;
MYI*46M%*5^9*3YG[Z<9V<>C^'7AZ]\(_#[P+X4U*6UGU'PQX>T_2;J2V9FB>
M6"W2)RA8*2I9#@D`XQD#I79D^#GE^`H86HUS0A&+MM=))VVTT._(<!4RO+,-
M@JK3E3A"+MM>,4G;;3331'8UZ)ZP4`%`!0!Y-X0_Y)%\,?\`L%^'/_0K6@#U
MF@#QWXRZ=>:OI?AO2=.A^T:AJE[J=I;1;U3?*^AZHJ+EB`,D@9)`H`\2U+P;
MXDT3X)_L>^"M3TW[+XF\)>(?`]IJME]HB?[/+96ZFZ7S%8H^P0R\JQ#;?ESD
M9-@V/H#2=:\_XS^/O#O]DZ+!_9?@OPUJ/]IQ6NV^N//O-;C\F:7/SPQ_9=T:
M8&UKB<Y._@`^5=1_:2\0:%\<O$_@W4K_`,:W/A[1].L"EIIO@&_U,"X;Q/=V
MTKK);6;M(C6"0PAPQ0R(R*?/5P`#RWX<_M@R6_[0>K67Q#\3>,8_!>J>&K*Q
MT^P?P#J/GRZHUKH+6Z)!#9_:-SW.H:IM^7#_`&F#JK6U`'OG[-?QH\)ZK)XT
M\'M+X[N_%%]\1/$VH+#-X-ULBTLI]9OTLS=3M;>79C;;2QA9FC*&!T(5D*@`
M^@/^%N>%/^$B_P"$7_LGXG_VE_:/]E>=_P`*V\1?8?.\SR]WV[[']F\G=SY_
MF>5M^??M^:@"&Y^,GA&SUJXT&71_BJU]:WK6#RP_##Q+-:F17V%ENDLC`\>1
MD2JYC*_,&*\T`&M?&3PCH&JWVCWVC_%6>[T^3RI9-.^&'B74K=CZQW%O9/%*
M/]I'8>]`$WB'XN>%/#&L7FA:EI/Q/N;VPV>9)I/PV\1:O:G<BN-EU:6<D,G#
M`'8YVG*G#*0``\0_%SPIX8UB\T+4M)^)]S>V&SS)-)^&WB+5[4[D5QLNK2SD
MADX8`['.TY4X92``4_%_Q5\,:-'<Z/=Z7\2);N_TX2Q26/P\U^^MU$J'8)+B
M"T>*,C/S*[J4YWA<5UX#_>:?^)?F<V-_W>IZ/\CQ"R^*&C:/\)_#&GPV'BZ>
M]L_%FE032#P5JUS:E/[?A$WEW"VYAD?9O"!'8M)M5`SD*?'S;.*&#S+%TJD*
MEU5J[4JK7\23T:@TUYIGJY9E5;$Y?AJM.4+.E2WJ4T_X<=TY)KYH].T?XAI-
M\1_%VI2:1\1(_"4_AO1+;3I)O`6LPEKZ.XU-KL!6M1)Q'+9<D;?F^7D/CFP&
M*CC:]2K3C)1M%>]&4-4Y/:23ZK78Z,;AI8*A"E-Q;O)^[*,M&H]8MKHSTCX;
MVMU8_#SP%8WMM/9WMGX=T^">WGC,<D4BV\8964\JP(((/((KUCRSM*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`\2T'PQK$VM7,OC#PQ+K&D:9X1TK3=/@OI+2\0ZA
M;O=F[>%&D(0S++:`.=I;R`'V[%S\SA,#6E6;Q=+FBJ<$D^5^]%RYFDWIS)QU
MTO;6UD?'X++J\J[ECJ/-"-*G&*?++WXN?.TFW;G3CKI?E]ZUD:VF:3\4M/\`
MAUX`TNPUWP_#XRTO2M.L]?N==L)]9%Q,L427,@=+F!F<,)'W,6WXQP3FNBAA
M\SHY?0I4YQ56,8J3DG.[LE)W4HZ[N[O?\3JP^%SC#Y7AJ-*I%5HQ@IN:<[M)
M*3NIP=[W=VW?YW/CW]H[Q-X`\*>(+JR^/GQ3^(AU:?P?++::1\--,^(.@13P
M%KA8F:32]0GTX2F1903/$SE0F_\`=A!53HYC&E/V]2$ERO2,.5WMIK*I./WQ
M:[Z%5,/FT*-3ZS5ISCRRTC3<&W;3WIU9Q_\``HM=]#E_V,/'G[->HQ_"OP]X
M1\4_M&O\2UTUXDTCQ)JWCF71_.6S=[@B*X=M*\DIYLD0D&?FC*@2;0#AN-2G
MEM&%:/+))77N6O;6W)[MGNK='J'",*M+**%.O'EFHI-?NTD[*_*J?N<KWC;H
MU<_4&O</I#Q>\LKOQ+XH\&^.['P+]HTO0M^H6MZ/$7V.^N'EMIH$?[`%-O<(
M(KCY7GGCDC#S;5&2LOS=2E/&XFCCH4+QCJGSVD[Q:7N6Y9*ST<I*4;RLNDOD
MJM&>88RAF-/#WA#WD^?ED[QE%/DMR25I:.<XRC>5DMI>G^'-=T_Q1X?T+Q-I
M+2MI?B+3[?4[-I4V.89HUDC++V.UAD=J]O!XJGC</#$TOAFE)>C5T?18#&TL
MQPU/%T/@G%27322NOP9XUIN@>(=3LK_Q3X1D^#_AC0_$5F8_LJ>&)VNY+)2^
MV.XU&"[AV/\`,[,!"1`\CJ/-V;W^<HX3$5X2Q.$]E"$UMR._*KZ.<9QL][^[
M[C;2YK7?R>'P.*Q%.6,P+H4Z<UM[-\W*KV4JD:D;/=NT'R-M+FMS/U;P1J>B
MZUX+\(:SX;T_^R/#NK:+9WNEV/D1V_V6UDA1X8O+C)1-J%5VJ2HQ@'`KWLLK
MT<3@Z5;#QY82C%Q5DK)I-*RT5ET6A]-D^(P^,P%"OA(\M.4(N*LE:+2:5EHK
M+2RT70\ZTWP!X$U+4=7AB\>^-M;O9;J6[%M:?$O6D>UC)7,?EPWH`57)`.U<
M`JIR1D^/1RG`UZDXJO.3NW95JFB[64]D_)=%YG@8?(\NQ%6<5B:DY7;LL15N
MEVM&ILGMHK*R\WZ?X6OM'U+PQX<U+P]>75_H%_I=M<Z9=7,L\LL]L\2M$[O.
M3*S%"I)D.\DDMSFO<P-6E6PU.IAVW!Q3BW=MIK1MRUO;OKWU/H\MK4,1A*57
M"R;IN,7%MMMQ:5FW+WFVMW+7OJ;U=1VA0`4`%`!0`4`>3>$/^21?#'_L%^'/
M_0K6@#UF@#QGXTV5UJ.C^'].L8'N;V_N]4MK>%/O22-H6J*JCW)(%`'AE[X8
MU_2O@1^QKX6U#2[JT\0^'-?\!VVI6#@"2VDM;=#<JP]4$4F?]TT;!L>]R^-/
M!NA?%7QK8:U'H7AF^L_"GARXG\17^I1V_P!NCGNM:6WM-K[0/*-I=2`AB6^T
MOP-F2`>&:!JOPJU[XW^)O%6F>(+34=:BT/2=#N/"MC;S,D*#Q1=/;:H+X$1.
M);B<2^2N2`,DLKC)L&Q\)>,],LO&'[4'P(\/^#_"/B%]7L[GPT_B>YL-4GB,
MS00>&;R:^.V0%(X[!8(MJXP\(E`W_-1L&Q]A_LW>`O$.B?&+XS'6M+\5:/X?
MU"?4UT^6YN[NV>Z=/$VN3*Q<N))1]FOK2568D,MT'4GS"2;!L?;O_".:?_S\
M:]_X.[W_`..T`'_".:?_`,_&O?\`@[O?_CM`!_PCFG_\_&O?^#N]_P#CM`!_
MPCFG_P#/QKW_`(.[W_X[0`?\(YI__/QKW_@[O?\`X[0`C>&M,=6CDEUN2-@5
M9'UF\96'<$&3!'M50DZ4E*.C1,HJ<7&6S*$/@3PM;VUM8Q:8ZZ=97<=_!9&[
MG-LD\<PN(Y!"7V;EF59!QPP#=:JK5G7G*I4=Y-W;\V*E2C0@J=-625DNR1UU
M9EA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%6^L;+4K*\TW4K.UO\`3K^!
M[:ZM;F)98IXG4JZ.C`AE*D@@C!!(-15I0K0=.HDXM6:>J:>Z:[&=:C3Q%.5*
MK%.+3335TT]&FNJ?5'F'P&L;+3_@E\);>PL[6Q@?PCIERT=O$L2F66VCDE<A
M0!N>1W=CU+,Q.22:\/A6E"CDV%C322]G!Z::N*;?JVVWW>I\YP51IX?A_!1I
M127LH/16U<4V_5MMM]6VSUFO?/ISRC2[?2[I-+NKJQUO1=%UV*.729+/Q+J`
MAC1]IBBEC1DCM68.BHBEDR"@(.P/X-"%*:C*47&$OAM.=M=DTFE'=62NNB>U
M_F<-"C44)SC*$)I.-JD[*]K)I-*#=TDE=7]U/:_3?#K5K+7OA]X%UW3='M?#
MNG:SX>T^_M=*MMOE6$4ENCI`FU5&U%8*,*HPHP!TKMR>O#%8"A6IP4(RA%J*
MVBFDTEHM%MLO0]#(<53QN68;$4J:A&4(-16T4XIJ*LEHMEHO1'G-G/HFO64/
MC+7?#N@ZQX5\57L,]TVE7$EY!93QJD2OJ5O_`*JY:&6V17N=FZW*Q*Z*EJUP
MOCTYT<7!8NO3C*G-IOE;:35E>:VDXN-G.UX:)I*#FO!I3P^-IK'8FE&5*HTW
MRMR46K*]2/PR<912<[7IM132C3=1>C?#KQ#>^+?A]X%\5ZE%:P:CXF\/:?JU
MU';*RQ)+-;I(X0,20H9S@$DXQDGK7L9/BYX_`4,5424IPC)VVNTF[>1[V0XZ
MIF>68;&54E*I"$G;:\HINV^FNFHEMX7N(O#EIH4M_$MYH6Y-%U&")HWMPBLE
ML[INP[K&P1QG9+ASM17\M2&!E'#J@Y:Q^%KI;2+:OJTM'TEKHD[(IY;*.%CA
MY2UA\$DK6M=1;5]6EI+6TM=$GRJ7P#X<F\'^!?!?A*YN8KNX\+:#8Z1+/$I5
M)7@@2(LH/(!*9&?6JRG!O+L%1PDG=PC&-^_*DOT+R3`2RK+L/@I.[IPC&_?E
MBE?\#K:[STPH`*`"@`H`*`/)O"'_`"2+X8_]@OPY_P"A6M`'K-`'C/QIBO9M
M'\/PZ;'=2ZC+=ZHEK';*S2M*="U0($"\EMV,8YSC%`'AE[8^)K?X$?L:V.J6
M>NP>*;/7_`::M;W44JWD4J6Z?:Q.K#>K*%E\S=R,/NZ&@#W5/"OA'4_C)X[U
M"ZOH;_Q'+X)\/VDVFBRD@GTRV^UZP8KJ&\4@J\[>8F(RKQFQ1B?FCP;!L?-]
ME\'_``7I7QA\6)?:ZNI^)M7M]*U27P=KL;WT=K8OXEF1=02^N79'>X@3RFA)
M,I(*]'2,&P;'RGXK^#OQ>LOVC/@[KW@BRN]7\#:'XS\(7_B!O"NI+<06EE+;
M:1&SW$,+9\IIK/4IF;:4"R&5R!-EC8-CZT_9LMO%:?'3XW7FMV_B%='GDU6'
M3I[Y)A`[IXIUTLL3/\I*V\EB2%Y$;V_\)2@#[LH`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#S#X(_\D8^$7_8E:-_Z1Q5XG#/_
M`")\)_U[A_Z2CYS@_P#Y$.!_Z]4__2$>GU[9]&9::)I,5I=:>NGVITZ\=I);
M-T#P$G&[$9RJ@D;B``"Q9B,L2<%AJ48.GRKE?3I]VW_!UW9S1P=&,)4E%<KW
M73[MO/UN]VPT/1M-\-Z+I'AW1K;[%H^@V4.G6-OYCR>3!$@2--SDLV%4#)))
MQR2:,+AJ>"HPP]%6C%))=DE9;Z[!@\)2P&'AA<.K0@E%+5V25DKO7;OJ7S!`
MRS(T,3)<?ZU2@(?@+\WKP`.>PK7ECJK;F[A&S5M]R*QL;+3+*STW3;.UT_3M
M/@2VM;6VB6**")%"HB(H`554```8```I4J4*$%3II**5DEHDELDNQ-&C3PU.
M-*E%1C%)))622T226R71%JK-`H`*`"@`H`*`"@`H`\F\(?\`)(OAC_V"_#G_
M`*%:T`>LT`>._&7^T?[+\-_V/]M_M;[;J?V'['N\_P`_^P]4\OR]OS;]V,8Y
MSC%`'B6I?\)G_P`*3_8]_MO_`(2?_A-O^$A\#_V]]N\_^T?/^SK]N^U;_P!Y
MOQY_F[^?]9O[T`?0&DZ79P_&?Q]K4>LV4^H7_@OPU93:2JL)[6*&\UMXYW/3
M9*;B55QSFVDSU%&P;'SXGA&&Q^-.NZ[<>(-+AUZZTW2;9O#DF4NH[/\`X32\
MN8KPL?D,<@FVJ,[BR'CD4;!L?%7BCX7_`!NTO]J3X*^,?">@^*V\/CQ+X5N=
M7U3PU=?:HAHTNGZ%93M</:NV+5WTV_1]_P`C)"S'*,K,;!L?8/[-VI>,]5^-
MGQINM=O_`!/J7AN&YUFSTJ6_GGFM%GA\4:U#+'`SDH'CMH].C95Y6-+93A1&
M*`/N:@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M/,/@C_R1CX1?]B5HW_I'%7B<,_\`(GPG_7N'_I*/G.#_`/D0X'_KU3_](1Z?
M7MGT84`%`!0`4`%`!0`4`%`!0`4`%`!0!Y-X0_Y)%\,?^P7X<_\`0K6@#UF@
M#QGXTWMUINC^']1L9WM;VPN]4N;>9.&CD30M496'N"`:`/#+WQ/K^J?`C]C7
MQ1J&J75WXA\0Z_X#N=2OG(,ES)=6Z"Y9CZN)9,_[QH`^BM)T7[/\9_'WB+^U
MM%F_M3P7X:T[^S(KK=?6WV>\UM_.FBQ\D,GVK;&^3N:WG&!LY-@V/`T\'ZU/
M\;-=\6W6LZ7=WT^DZ3I:Z`]W))K,-K!XRO+A+QK8KE;+R'4)+G;B)P`%7-&P
M;'Q3XWL_CO\`"3]J'X0/I;^,?#'A'QGXR\(6'B)M,N3+I]W:M8Z'IHCO?)9H
M@3-::E%&)<,=DC)\K;B;!L?7?[.GC3Q3XF^/'QLTO7M;O=4T_0_[2^P03,"L
M&/$VMV8VX':VT^RB_P!V!/Q`/N:@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`/,/@C_`,D8^$7_`&)6C?\`I'%7B<,_\B?"?]>X
M?^DH^<X/_P"1#@?^O5/_`-(1Z?7MGT84`%`!0`4`%`!0`4`%`!0`4`%`!0!Y
M-X0_Y)%\,?\`L%^'/_0K6@#UF@#QWXRZC>:/I?AO5M.F^SZAI=[J=W;2[%?9
M*FAZHR-A@0<$`X((H`_.OXH:+^TKXQ_9A\"^(=?^,.G_`!,O_C59:3#HWAY/
M!MAHDUM>:MIYC6'[8LHB==L\T9+1I\TQ?<@15!L&Q]6?`71CIWQ)\1Z>GPEC
M^#.HZ-X.\,SZCIBWUG+]HC:36X598[%WMT#R1,[88$^7&6!.-@`Y?!>O3?%S
M6OB)=ZKI]W;W=II7AR/3'N9)-2C6W\9W<ZS-$5P+;R)8U1]W_+-A@*H)-@V/
MAGQ'XN^-OPP_:H^#UGI%]XX\+>&O%_BKPIH&L6MQ:RBRO-/ETS0+9XWCE4QX
M$W]HQJX`9)!<!"KAZ`/L_P#9V\=>*/$WQO\`C/H&LZA!/I'AZ359M/MHK&WM
MA$Y\2ZS9,Q,2*6)@TRR4EB23$7.7D=F`/M^@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/,/@C_`,D8^$7_`&)6C?\`I'%7B<,_
M\B?"?]>X?^DH^<X/_P"1#@?^O5/_`-(1Z?7MGT84`%`!0`4`%`!0`4`%`!0`
M4`%`!0!Y-X0_Y)%\,?\`L%^'/_0K6@#UF@#QWXRZC>:/I?AO5M.F^SZAI=[J
M=W;2[%?9*FAZHR-A@0<$`X((H`\2U+QEXDUKX)_L>^-=3U+[3XF\6>(?`]WJ
MMY]GB3[1+>6ZBZ;RU4(F\32\*H"[OEQ@8`/H#2?$6L7/QG\?>$Y[S?X?T3P7
MX:U:RM?*0>5=75YK<5P^\#>VY+*U&"2!Y>0`68D`^>3X9\7W7QGUSXD7]H\W
MA6YL-'\*V^I/<1$FZM?&UX_D>6&\P!()(,,5VD$`$D$`V#8^+?%'Q0^-WPL_
M:D^"OA.RU[Q7X9\.^//$OA70+O3-1M=T-WI7]GZ%#+%$EPA"1K<3ZDN8MI69
M[CD/NH`^P?V;O&.OZW\;/C3X;O[BR70]`N=9O+&SM=.MK-(YY/%&M6LLA\E%
M+N\6G6FYFR69&D.7DD9P#[FH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@#S#X(_\D8^$7_8E:-_Z1Q5XG#/_(GPG_7N'_I*/G.#
M_P#D0X'_`*]4_P#TA'I]>V?1A0`4`%`!0`4`%`!0`4`%`!0`4`%`'DWA#_DD
M7PQ_[!?AS_T*UH`]9H`\=^,M_-I6E^&]3ME@>XTV]U.ZB6:,2(630]48!E/#
M#(Y'<4`>):EXLU+5_@G^Q[XONH-+BU/Q-XA\#75U%!:)%;HUW;J)1%$/EC`\
MYM@'W<+CI0!]`:3KUY<?&?Q]X8>*R73]'\%^&M4AD6W59VEN;S6XY`\G5D`L
MXMJGA2TA'WS0!\_G0O&MS\:M<^)MY;O_`,(Q<Z7H_@^WU-)X8RUQ;>,[S-OY
M2L),+;20`L5VL&(W%MU&P;'Q5K_QH^+/@#]IWX3^#8]2GF\,_$'Q9X0T:^T_
M7M/2]4VPTS00&MFG4O;E)[S4'!B*CS9)&8%LX`/L7]G;QEJ'B#XW_&?0Y]-\
M/:=8Z%)JLT']FZ;%:.[GQ+K-H[2,@&\LNGPR,3R99)Y#\TK&@#[?H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#S#X(_P#)&/A%
M_P!B5HW_`*1Q5XG#/_(GPG_7N'_I*/G.#_\`D0X'_KU3_P#2$>GU[9]&%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`>3>$/^21?#'_`+!?AS_T*UH`]9H`\=^,M[_9
MNE^&]1^R65_]@O=3N?LMY%YL$VS0]4;9(F1N0XP1GD$B@#Q+4O$W]J?!/]CW
MQ1_PCWAC3?\`A(?$/@>Y_LBQL/)TZP^TVZC9:P;CY21>;^Z&3L\N/KMY`/H#
M2=:\_P",_C[P[_9.BP?V7X+\-:C_`&G%:[;ZX\^\UN/R9I<_/#']EW1I@;6N
M)SD[^`#YYCLO&DOQY\0?$&>#4(]"N-#T?PI#J\6(HWD@\:7J-:Y3&2+5X@PQ
M\ROR3DT;!L?&&O\`Q\^(6@_M/?"CP?>3:+XO\,^,?%GA#1;NP\2Z;'J0@SIF
M@S0W-O(_[R*YAN-3O9TD#<23%F#8``!]B_L[>+(]<^-_QGT>+PKX1T%=%DU6
M4WFEV3Q7-V3XEUFV(GE=V+C-B9]O`$UW=,`!(%4`^WZ`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\P^"/_`"1CX1?]B5HW_I'%
M7B<,_P#(GPG_`%[A_P"DH^<X/_Y$.!_Z]4__`$A'I]>V?1A0`4`%`!0`4`%`
M!0`4`%`!0`4`%`'DWA#_`))%\,?^P7X<_P#0K6@#UF@#R#XP7T>F6'AC4IK&
MUU*'3[_4KE[.Y4-%<*FAZHQC<'JK`8(]":`/&=7\4V6K?!W]D;Q7!X6T'2;'
MQ)XC\%7-OH=I`J6>FK=6P$<<"``*L'FJ8P`,>4F,8H`]]TO6[:X^+WCGPVFB
M:7;W>D^#_#NI2:Q'$!=727%WK,:6\CXR8XC:.Z#.`US+@#<<@'SD]QXOO?CS
MKVNO8:O8>$1H>B:/!<VT$\6G/>0^-+R*10_^K-PT`B:0`[B'!("L!0!\E:K^
MT1XAT/\`:1^%W@GQ/X5\%?$C3?%7B/PCX?LKSQ'IJW-]HA.G:+<K<6<_43"Z
MU:ZF+N'<MY8#*$`H`^L?V>/%&CZK\9_C%H.E>#=%\./HUSK%U/?VSO-<WSR>
M)-7MW$LDF6*>=8SW"IG:CWTP0*N!0!]LT`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0!YA\$?^2,?"+_`+$K1O\`TCBKQ.&?^1/A
M/^O</_24?.<'_P#(AP/_`%ZI_P#I"/3Z]L^C"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`/)O"'_)(OAC_`-@OPY_Z%:T`>LT`>._&6>SM=+\-W.HV/]J:?;WNIRW-
MEYS0?:(AH>J%X_,7E-P!&X<C.:`/GCQMXV\!>&_V</V7/B%?:!_PC'PYTF_\
M'ZVNE_;KB]_L6P%EYD0\Y5,US]F78WW2TODX(RQHV#8]\\%>,?"OBCXF>)[_
M`$?P[K=A<ZEX1T`IKVJ65_ICZE"+G5S%:K:7<49C,/[Z4.!F471ZB'(-@V/F
M+QA\5=:\$?%'XB>(+^WU[4?`_A'PKIFH7&D:=#$;&&8>,-426Y*7#I:07#VU
MF[&>1XV9HLA]X6@#YY\6?&Z^U#]HSX"V'Q5^$6E^*K;Q=K_A>U\,ZGK5C+I&
MJ:1.(=*F%Y9W$7R2QKJ-]>^8J!H9_LR(&VID@'UC^SMJ_A*]^-_QGL=`\'SZ
M!JEC)JKZAJ4NL27IO@?$NLQ;!&458@+F"^G&,G%\(R6$"LP!]OT`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%"SU/3[ZXU2TLKJ*>
MXT.Z6ROHT/,$QACF"-[^5/$WT<5E3KTZLI0@[N+L_)V3M]S3^9C2Q%*M*<*;
MNX.S\G92M]TD_F>?_!'_`)(Q\(O^Q*T;_P!(XJ\GAG_D3X3_`*]P_P#24>%P
M?_R(<#_UZI_^D(]/KVSZ,*`"@`H`*`"@`H`*`"@`H`*`"@`H`\F\(?\`)(OA
MC_V"_#G_`*%:T`>LT`>._&6>SM=+\-W.HV/]J:?;WNIRW-EYS0?:(AH>J%X_
M,7E-P!&X<C.:`/@7Q7^SC\`K_P"`?PFUWX??#'3_`(<ZC^T#)H.F2W":C=ZI
M-IB:M9@)^]FD#3K!*UO*4_=B5H#G;YC&@#[@^'_@;X@Z+\0M8U#QMKMEX@T:
MP\):%8:/<Z9IL>EV<EY#)J:7`^SM-/<!TBF@.YIO+;[4P5<QY4`^9_B-JT%U
MX>_:-\065IX8TKX<>'?$]GI_Q,TZ_P!+FO(-6F@O%:\EMX(98FCG_LR73&ED
M9I5NBJQ*MLT;S.;!L>.^//%MGX5^-7['>@?%3X?>"_BC<>+++PK'X4URRFO=
M`NO#ERMU"@D$8EF%QB:1)2"RK(%2,HNPO*;!L?2'[-VI>%KCXV?&G3]$\,7N
MEZM9W.LSZAJMUJYO'O$?Q1K2"(1".-(D2XAO95(!;;>+&[/Y(D<`^YJ`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/-?BGX5^'_B;PR[
M_$&PL+G3]'?SK*YFL([Z:VNG_=1&WA>.032L[HJ0F.02N43RW)"GQ<]P&`QN
M&OCXIQCL[)M-Z*R:=VVTE&SYG9<KV/G^),LRS'X2^9Q3C'5-I2:D]%RQ:ES2
M;:2CRRYG9<LKV/.O@EX.\!:=KGCW6](\-^$M.UR;5XKJR6W\&3^&KVPT][&V
M@"BVNHDFBBDGM;Q@4+1.WF$-O$BIX_#.78&C6KUJ5.*GS)JU-TY1BX17PR2D
MDY1EM>+=];W2\#@_*<MP^(Q.(H4H1J.2:M2=*48.$(VY9Q4E%RC-Z7C)WUOS
M)>@?!'_DC'PB_P"Q*T;_`-(XJ]?AG_D3X3_KW#_TE'N<'_\`(AP/_7JG_P"D
M(]/KVSZ,*`"@`H`*`"@`H`*`"@`H`*`"@`H`\F\(?\DB^&/_`&"_#G_H5K0!
MZS0!X[\97L(=+\-R:I!/=:9%>ZFUW#"^QY(1H>J;U5NQ*Y`/8T`>):E=>$Y?
M@G^Q[=Z/I6J6GA&X\0^!FT6PGN1)<6T+6Z_8UEDZ.8R8=Y_BVMZT`>]:/;:T
MGQO^(=Y/;ZHOAV?P-X7AL9Y$D%J]TE[KQN5C8_(9%22U+@?,%>+=P5H`X#Q%
M\.O`VL:??^)K=O%=I=:UXAM=`U0Q:@D8O%A\1S21)+"Z20O%%>7=S(HV!I(W
M,4A9'9:-@V/BKXAS_";PI\7OV+=(\>^$/&OCSQ3K]EX9B\*>('\5O`OAZ2.[
MA$$?V18PMRAEE5I)9F>9EC4%B1F@#Z*_9VN?!$GQO^,]OX8TOQ#::Q!)JKZI
M=:E=QS),#XEUE=D:HJA0MVFHNN<GRIH%8LR,Q`/M^@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#AO&ITVS;P]K-WK?A_1=2TN_/]E?V
MW+&EM/,T;>;&NX@I,UNMRJRI\\8:0E9$\R-_+S+V=+V=:4XQE%^[S6LW9W7D
M^7F2:U6KLU>+\;-_9472KSJ1A*+]WGMRMM.ZUVDX<R4EK%-NTH\T7%:0W5YJ
M^BZ]X@U322+F5H_#]GI49EC4/;LS[[HC=.&2-Y!A8D`"`J[(KE4XRJ585Z\E
MK\"CJM8ZWEUNDWM%;*S:3)I0G5KT\3B9QU^!1U6L6W>6\KI-K2,=E:32D9WP
M1_Y(Q\(O^Q*T;_TCBK'AG_D3X3_KW#_TE'/P?_R(<#_UZI_^D(]/KVSZ,*`"
M@`H`H:E?1Z?:23NP5@-L:_WFQP*`.4T+6[J2^%M>SM*EP,(2`-K=NGK0!W5`
M!0`4`%`!0`4`%`'DWA#_`))%\,?^P7X<_P#0K6@#UF@#QWXR_P!G?V7X;_MC
M[;_9'VW4_MOV/;Y_D?V'JGF>7N^7?MSC/&<9H`\2U+_A#/\`A2?['O\`8?\`
MPD__``A/_"0^!_[!^W>1_:/D?9U^P?:MG[O?GR/-V<?ZS9VH`^@-)_X2+_A<
M_C[[5_;7_")?\(7X:_LWS?-^P_;OMFM_;/)S^[\[R_L/F;?FV^1NXV4`/D.A
M:?X6'E(^O:>_C)00[/;&.[DUP;CD#)$-PY('1Q$!G#9H`^!OC9X@^#LGQT_8
MVM?'G@7Q(=;U^#P[>>#M5\/:LL2Z'>+?1-#;R6LJ[)[6222%9'+>8B0_NQN8
MY`/9OV=E\!I\;_C./"\OBZ;7_,U4ZNVJ16\5L$/B762%@$;,^1>?VF,L<&$6
MIPKF10`?;]`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M&#JFD7-YJ6@ZI8ZC_9USH\\BS@VXF6[M)%Q+`P)&S+K#('7Y@T*CE6=6Y:^'
ME4J0JPE9Q>NE[I[KRUL[K5-+HVGQ8G"SJU:=:G+E<6[Z7O%K6/EJDTUJG%;I
MM/.'A&WMM8T_4-,G73M/MK^;4Y].2',3W,D<ZO)'A@(F=KF1Y.#O?#<,79\?
M[/C3K1J4G:*;DUTNU*[7:_,W+N]=[M\_]EQIUXU:3Y8J3DXVTYFI)M:Z7<FY
M:/F>NC;;Y_X(_P#)&/A%_P!B5HW_`*1Q5R<,_P#(GPG_`%[A_P"DHX>#_P#D
M0X'_`*]4_P#TA'I]>V?1A0`4`4;_`%"WTZ`S3M[(@^\Q]!0!P"_;_$-\H8\+
M[86)<_S_`)T`7M=T9-.C@NK!9%CC(60[LE6[-G_/:@#J]'OQ?V,4I8&9!LE&
M,88?YS0!J4`%`!0`4`%`!0!Y-X0_Y)%\,?\`L%^'/_0K6@#UF@#R#XP)ICV'
MAB/6I+J#1FO]26_DM@#*EO\`V'JGF%,@C<%SC(/..*`/&=7M_`T7P=_9&MM!
MOM>G\!P>(_!2^'KF[5!>36ZVP_L\S@*%#,1!YF%7J^`O&#8-CW#1[G6F^-_Q
M#LY[C5&\.P>!O"\UC!(\AM4NGO=>%RT:GY!(4CM0Y'S%4BW<!:`+,<6@6?A8
MI<75UJVG-XR9P]O"862\?7"40ACRL=RRJS?Q+&S`<@4`?#OQ>E_9YO?C/^R(
MWQ!MOB%HGBV[MO#]U\/(=#,4UC93I>1-%;WDLK&25'D:W0D1@A8V.\%N`#U7
M]GBQ\"67QG^,3>'-=UK6?$TUSK#:P+FR%K;00'Q)J\D21+EF9TNY-4A9RV'2
M"%PJ;R*-@V/MF@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`/,/@C_R1CX1?]B5HW_I'%7B<,_\`(GPG_7N'_I*/G.#_`/D0X'_K
MU3_](1Z?7MGT84`9NI:I;:9#OE.Z4C]W$#RW^`]Z`.&@M-2\07)GD9EBR<R,
M#L0?W5'?_.:`._LK&VL(1#;1A!P6/=CZF@"Q+%'/$\,JAHY%VLI[B@#B=.+:
M#K$EC.Y6TNO]6S=#_=/]*`.ZH`*`"@`H`*`"@#R;PA_R2+X8_P#8+\.?^A6M
M`'K-`'COQE@L[G2_#=KJ-]_9>GSWNIQ7-YY+3_9HCH>J!Y/+7E]HR=HY.,4`
M>):EI7ANS^"?['NDZ9XK_M?PSIGB'P/%I6O?V9+;_P!IQ16Z_99/LS'?#YY2
M(;6),?F_-G::-@V/>M'UK59_C?\`$/P[+?3OHFE>!O"^HVEF3\D-Q/>Z]'/(
M!ZNMK;@^T2T`3?9=(L_"GE7MY/?V3>-//62P"@K<OKN^.-M_9)V5).^%?;SB
M@#X,^.&G_!/7OCQ^QU+XE\1>+O`?B""/P]J/@."WTU=3TZ8)?1.+"[8-YRR2
MG[-%',/D3YVDW`C`!['^SMHOA?3?C?\`&>[T;QI!XCU>^DU47^GQ:7<6PL$_
MX2769E)EE`$I\^XO;<A1@&Q+@LDT9HV#8^WZ`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\P^"/_)&/A%_V)6C?^D<5>)PS_P`B
M?"?]>X?^DH^<X/\`^1#@?^O5/_TA'I]>V?1F9J>IP:9;F20AI6&(H\\L?Z#W
MH`X::UN#&=8U99&25P$B!VL_<#G[JX%`'16?B;31%''+"]EM&`JIN0#VQ_A0
M!T$%[9W('D7,$OLK@G\NM`%J@#$UW3#J%H/*5?M4!W1D\9]1G_/2@"31+[[;
M8QE_EG@_=2KWR._XT`:]`!0`4`%`!0!Y-X0_Y)%\,?\`L%^'/_0K6@#UF@#Q
MWXRP6=SI?ANUU&^_LO3Y[W4XKF\\EI_LT1T/5`\GEKR^T9.T<G&*`/@_QI\?
M?@YH/P"^#FC^#?%6M>-G^!:Z!K<=Q<^$=7T.#68M*M/W026YM_+C^T21PH-K
M2%!,7PZHQHV#8^U?AMXY^(6O>+K^/Q]H-EX4M=4\-Z-=:7HNG:G%J]O;3R2Z
MH\LK79A@E9Y88(`8S&43[/\`*V9&H`Z[^S["S\*?9M1U*"2W;QI]K2:P;SP)
MGUWS88FZ8(D9(Y/[I#]=M`'P3\;/#OP<UGXZ?L;77B'XBZ]X*U/28/#MUX&L
M9M"?4O[6*7T3+;7;PX6WDD(MHQ("44O(S#:HR`>O_LW:/H&G_&SXTWMAXOLM
M=UR^N=96^TVUL+F)+&`>*-:EB<SS(@D<RW%W`R*N$:R9E:1)8W)L&Q]S4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!YA\$?^2,
M?"+_`+$K1O\`TCBKQ.&?^1/A/^O</_24?.<'_P#(AP/_`%ZI_P#I"/2+FX2T
M@DG?)6(9P.Y[#\Z]L^C,:TTS[5<+JFH,LT^088T;*1`=!_M'WH`S?%MT`EM9
M*<%B9F]@.!_,_E0!+I6@:?/I]K-<PLTTJ[RP=AP3QP#Z8H`N'PQI9Z+.N.F)
M*`-&WL#:`+%>WK(/X9&5_P!2,T`0S:S86MVEC-,?/.`6"_*I/0$]J`,ZX7^Q
MM4%\JXLM1(CG`_@?LWT_^O0!T]`!0`4`%`!0!Y-X0_Y)%\,?^P7X<_\`0K6@
M#UF@#QWXRVL-[I?ANRN+R#3K>[O=3@ENY@2D"MH>J`R-CG"@Y..PH`^>/&W@
M#PKK_P"SA^RY\--8UK2_$G@R]O\`P?H5QJ$#S06^KV8LO+_=,I61!<(-J$$,
M/-4Y!&:-@V/8OA7\*OAO\+?B+XMT?P-=W=N]GX/T.,:!=S7VH/I=L]YJS">.
M\NY9"5N71D,2D;/[/C+<,F#8-CN/[+L[?PI]DOM9LHX#XT^VK<VJM=)YK:[Y
MT4!VX(<R%(6[(Q;.0IH`^#/C;X'^&GB;XW_L::O=?%JR\#ZCX:C\/WGA/P]K
M.D7%Q<Z["E[#)Y;7,(\B"8[844$G>\C<*%!8`]C_`&=O#.GZ)\;_`(SZA;^+
M?#VO7VJ2:J)[#36E=[)/^$EUFY0R,ZKSNO)H&`!`ELIP"R[6)L&Q]OT`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!YA\$?^2,?"
M+_L2M&_](XJ\3AG_`)$^$_Z]P_\`24?.<'_\B'`_]>J?_I"/3F56!5@&4]01
MD5[9]&*!C@<`=!0!YMXA;S]8>('F,)"OX@'^9H`]%BB2"*.&,;4B4(H]`.!0
M!)0`4`>;:JN_Q"T?_/2>)?S"T`>A7%O%=026\RAHY5VD?UH`JZ;)*(WM+ABU
MQ9-Y;.?XU_A;\1^H-`&C0`4`%`!0!Y-X0_Y)%\,?^P7X<_\`0K6@#UF@#QWX
MRV7]HZ7X;T[[796'V^]U.V^TWDOE00;M#U1=\CX.U!G)..`":`/$M2\,?V5\
M$_V/?"W_``D/AC4?^$=\0^![;^U[&_\`.TZ^^RVZG?:S[1YJ2^5^Z.!O\R/I
MNX-@V/H#2;'1X_C/X^U*#7?/\07?@OPU;7NC?8G3[):QWFMM;W'GD[)/.>6Z
M38!E/LN3Q(N#8-@_LF&U\*?8]5U&"P1O&GVY)HD-R"SZ[Y\$1"]"[-'&3_`6
M)/W30!\$_&SX>^"O%?QT_8VOHOBOX;\*ZKX/@\.ZCX<T?Q#;S6[>(K2*^BDE
M6.X4&**ZVQPK'`W,KS;05VY(![-^SMX1D\/_`!O^,^K2>(_".J-K,FJH+#2]
M52[N;4#Q+K-T'G1!B,$7XBZY$UK=1D`PG)L&Q]OT`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!YA\$?^2,?"+_L2M&_](XJ\3AG
M_D3X3_KW#_TE'SG!_P#R(<#_`->J?_I"/3Z]L^C"@#S2U0WOB$9Z-=-(?HI)
M_I0!Z70!Y]K%U<2:\D22NJV\D:(%.,$X)_G0!Z#0!P-Q'N\5HOI,C?D@/]*`
M.^H`ISQ&.1+N,LK1#;(H&=Z?3U'4?CZT`7`?3IVH`*`"@`H`\F\(?\DB^&/_
M`&"_#G_H5K0!ZS0!X[\9;+^T=+\-Z=]KLK#[?>ZG;?:;R7RH(-VAZHN^1\':
M@SDG'`!-`'B6I>&/[*^"?['OA;_A(?#&H_\`".^(?`]M_:]C?^=IU]]EMU.^
MUGVCS4E\K]T<#?YD?3=P;!L?0&DZ79P_&?Q]K4>LV4^H7_@OPU93:2JL)[6*
M&\UMXYW/39*;B55QSFVDSU%&P;!_8DUMX4^PZK/!I+MXT_M)&E8.&5M=^TP*
M-I/,BM&H'8R#.,$4`?!/QL^&&A>*OCI^QMJEM\5O`/A\^`X/#MYI%IXAN7TZ
M?Q+!'?1.PLT(8B<K%&$B?&]IU4'(;`!Z_P#LW>%I]%^-GQIUFXUGPQ=2:Q<Z
MS`--L-6AO;NV1?%&M7"2SI$66-'6^5%!;<)+>YC=4>%EHV#8^YJ`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\P^"/_`"1CX1?]
MB5HW_I'%7B<,_P#(GPG_`%[A_P"DH^<X/_Y$.!_Z]4__`$A'I]>V?1A0!P'A
MB(RZG<S8XA1N?0D\?IF@#OZ`/.EB>Y\3NC(?W=UN(_V5Y!_04`>BT`<8%SXO
M/^R,_P#D*@#LZ`"@!``H`'`7@"@!:`"@`H`\F\(?\DB^&/\`V"_#G_H5K0!Z
MS0!Y!\8-,NM:L/#&BV(1KW5K_4K*W#MM4R2:'JB+D]ADCF@#QG5_`NO^'_@[
M^R-X"U".U7Q#X,\1^"K+4D28-&LEC;`W.U_X@!!)@]^/6C8-CW;2=%^S_&?Q
M]XB_M;19O[4\%^&M._LR*ZW7UM]GO-;?SIHL?)#)]JVQOD[FMYQ@;.38-@_L
M&\A\*?V??2V6ES'QI_:BM=7"JC1'7?M40#+D;Y(R@5>I9U4X.<`'PM\8O@AJ
MWQ!^./['6O\`@_Q;X'NK#X8VFA:HUEJ.J+8:GJVGP7D,TUS:63`NRI%"&;=M
MP944%CNV@'LW[/\`\-_%O@SXU?&#Q!XBL(+"Q\3R:HE@HN8Y7<?\)%JVH(Y"
M$A0UKJ]BXR<@NRL%92`;!L?:5`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`>8?!'_DC'PB_[$K1O_2.*O$X9_Y$^$_Z]P_])1\Y
MP?\`\B'`_P#7JG_Z0CT^O;/HPH`YGPO"([2YEQAY;AES[#@?UH`Z:@"@MA%'
MJ#Z@N!))%Y3#'?/7\N*`+]`')I&5\63,00&A#K[C:!_C0!UE`!0`4`%`!0`4
M`>3>$/\`DD7PQ_[!?AS_`-"M:`/6:`/'?C+IUYJ^E^&])TZ'[1J&J7NIVEM%
MO5-\KZ'JBHN6(`R2!DD"@#Q+4O!OB31/@G^Q[X*U/3?LOB;PEXA\#VFJV7VB
M)_L\ME;J;I?,5BC[!#+RK$-M^7.1DV#8^A]+\.7%K\7O'/BUK[2WM-;\'^'=
M(BLXYB;J%[6[UF5Y)(\86-Q?($;)+-%*"!M!)L&Q!;Z3J-]X4:SNG^Q7,?C2
M2_4WY:/,$>NF=`N1GYXD41]CN3!`.:`/A;XV?`;QCXW^-W[(GB+P?>^&]:TW
MX.KX;NM27^TD@FOK)+Z-YKJS#X2>.*.V+N`^[$D6U7+8H`]2_9N\%^*=`^-G
MQI\1:WHE[I.DZ_<ZS:Z?+=*(GG>/Q1K5T2(B=X0V^HV4JN5"NLZE"W.#8-C[
MFH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#S#X
M(_\`)&/A%_V)6C?^D<5>)PS_`,B?"?\`7N'_`*2CYS@__D0X'_KU3_\`2$>G
MU[9]&%`&=I<+6UO)"PVE9Y3CV+$C],4`:-`!0`4`94D!&LVMP!P;5XR?3#`C
M^9H`U:`"@`H`*`"@`H`\F\(?\DB^&/\`V"_#G_H5K0!ZS0!XS\:;*ZU'1_#^
MG6,#W-[?W>J6UO"GWI)&T+5%51[DD"@#\U?B5K7[1GAO]E#P=H/BKX::O\.;
M[X566D2^'M6ADT^5F;3M-#),[1WTDT4ZF*X?RVM@H6`,9%9O)!L&Q]=?L\ZW
MX>UWXAZYK/@SXJZS\5;:_P#!OAVVU:YO)(KT6^V36'R;I(E)*S%U5-VT>9,-
MI*Y0V#8^A_[.UW4_"GV66&]GU"+QI]K"W3E7%G#KOFJP,A'R"VC!4#JH4+G(
M%`'P'\=_@A\3/%7QN_8M\4^$/#C^*O"?PL;PY_PD.M:;<1/:PQK?0.98RS*T
MT>R!W)16VKM+;=ZY`/7_`-FSPGXFT+XZ?&[6-:T+5-)TW6)-5BL9KNW:$3D>
M*==N<H&P2#!?6<H;&&2XC8$A@:-@V/NR@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`/,/@C_P`D8^$7_8E:-_Z1Q5XG#/\`R)\)
M_P!>X?\`I*/G.#_^1#@?^O5/_P!(1Z?7MGT84`%`!0`4`%`"8''`XZ4`+0`4
M`%`!0`4`%`'DOA^U\0Z;\/\`P5X<N?"FL+J6A66CP72K<V14-;F`RX;S^?\`
M5MCUH`[S^U]0_P"A6U[_`+^V7_Q^@#RGXP/KU[X96^LO#NM6B>'H]3U"YN&N
M;13#&=)OX%<;9BQ(DGCZ#.,D=*`/`8+OQ'JWP`_8X-II>N:KJ,%_X'U![K[7
M;AM06*S66<JTDRL6>-9&_>;,Y(;!.*`/I/3M=\=GX@>(+B[^&>O6WA*ZT/2+
M?3[H3:/]I^V+<:@;L3,MV7,2QR610<X+38&2<@%+59/&G]C2Z._@GQ7K=U;^
M+DU*.[2_TTQO9IK`NH]IENE<!;=5`4J,;0H'`H`_.']H_3_&VE_M(_L716&@
M>(89_`%EX=&MFSNK<>9;G5=/M9%#++@H9[B*`[RJEI!U0[J`/<_V8O$FNWGQ
MY^.GVS3_`!)>+$-1,=E-=V\C6W_%5^(5Q\TVP86..+Y2?]2H&5530!]\_P!K
MZA_T*VO?]_;+_P"/T`']KZA_T*VO?]_;+_X_0`?VOJ'_`$*VO?\`?VR_^/T`
M']KZA_T*VO?]_;+_`./T`']KZA_T*VO?]_;+_P"/T`']KZA_T*VO?]_;+_X_
M0!FVOBN\O8Y);/P=XFGABGFMBXEL%&^*1HW&&N0>'1A[X]*\^..E._LZ4FDV
MK^[T=GO)/='<\'&%E.I%-I.WO=5=;1:V9)!XGN9KRYT__A%/$45Y:0Q7$D3R
M6/$<A=4;(G(Y,4@QG/R^XSO0Q/M9.$HN+5G9VV=[;-]F8UL/[&*G&2:=UI?I
M;NEW1>_M?4/^A6U[_O[9?_'ZZ3G*5UXHDLI]-M;KPYKT4^KW)M+1=]H?,E$4
MDI7(FP/W<,AR<#Y<=2`0#5T36;77;`W]I'/#&EU<V4D<R@.DL$SP2J<$CB2)
MQD$@XR*`-:@`H`*`"@`H`*`"@`H`*`"@`H`X'QS=2PGP_8W.IWFA>'-4O)K;
M6=0MBT3)%]FE*1-<*5-FKL!_I(8,K*D:8>973RLTFX^SA*3C!MJ36FG*].;3
MDN_M7NG:*LY)KQ,YJN'LJ<IN%.3:E)::<KLN;3D3?VT[II15I237DVL^,)O`
M*ZA9_"W1_'/Q)AM=(O-9N99]?76--@=(9`JO?WMT9HY?,2VS"KD>6\CI&6#L
M/-5:G@8267U'.RE)\TI3BK+3WWS-.]O=YMKM1O=GDJO2RVG-975<[1E)\\IU
M(JT7:]1\[3ORKEYOAYI*%[LJ?LM^-?%FN?"CX>:7K_@/4M.73-(MM/BUBUO+
M"6Q:U2UC>V9@+EIA)Y1BC<*C`2A_NC(4X-JU*F3T(U7%N,8I.-[-)+EW2=[6
M4O[R?HEP!7JU<APT*SBW&,8IQO9Q45R[I._*TI?WD]ME]15].?9!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`'G6H_%'PUI=Y-8W.F?$62:#;N:T^'^O7<1R`1MEBM
M&1N",X)P<@\@B@`U'XH^&M+O)K&YTSXBR30;=S6GP_UZ[B.0"-LL5HR-P1G!
M.#D'D$4`8OC/XFZ-9:'KEG;>&_'&MZG/I,S6MBWP]UR]MKEVB;RXI2EJ4PQP
MK*S`@$@XH`\>TGQE+K7@K]G^UNOA_P"+_"VO>%Y]'U#Q#H>F_#O6K&PT8QZ?
M+%/!;!K<IY44L@C1(W?Y0,%@":-@V/H7_A8OA_\`Z!_CO_PB-:_^1J`#_A8O
MA_\`Z!_CO_PB-:_^1J`/CWX[^)OB1-\3_!OB+X9?!U_'6E6%A9_;;[6_`U_Y
MMM-%J44GE*9%BD,81C=@#<!<:?9N,/&%<V#8D_9P;XF>'_B?X]3Q_P"!H+32
M-1CU?4[?Q3IW@&]TB;499]=O)8X7!:4^5Y)%S'&_SQ_;9`[/(79C8-C[;_X2
M/3_^??7O_!)>_P#QJ@`_X2/3_P#GWU[_`,$E[_\`&J`#_A(]/_Y]]>_\$E[_
M`/&J`#_A(]/_`.??7O\`P27O_P`:H`/^$CT__GWU[_P27O\`\:H`/^$CT_\`
MY]]>_P#!)>__`!J@#Y4^%GCCXZV^@>`-8\<Z?IT8\57K3>(?#5C\,=<M+S0W
MN&FGF8W;W<R2(DGR`>2.)%Y^4[O(PF+A0A*$XROS3^Q)_:?9'J8G"RK2C*#C
M;EC]J*VBO,^A['7K1O%.M7WV#Q(EI-I5A!'(_A^_0,Z2W98#,0Z"1/\`OH5M
MAI^VQ,ZD4TN6*U36SEW2[HRQ$/8X>%-M7O)Z-/I'LWV.D_X2/3_^??7O_!)>
M_P#QJO1.`PM7\1PC4/"WV?1=4O81JC_:9I?#UZ[6<?V2YQ+&?+^1B^R///RR
ML/XL@`Q?!6NV^E:/?6E_IOBBWG;Q!K5TJ'P[J#9BEU*YEB8$0D89'1A[&K5-
MM77YHRE6C!V=_N?^1UW_``EVE?\`/IXG_P#";U'_`.,T_9/R^]"]O'L_N?\`
MD'_"7:5_SZ>)_P#PF]1_^,T>R?E]Z#V\>S^Y_P"0?\)=I7_/IXG_`/";U'_X
MS1[)^7WH/;Q[/[G_`)!_PEVE?\^GB?\`\)O4?_C-'LGY?>@]O'L_N?\`D'_"
M7:5_SZ>)_P#PF]1_^,T>R?E]Z#V\>S^Y_P"0?\)=I7_/IXG_`/";U'_XS1[)
M^7WH/;Q[/[G_`)!_PEVE?\^GB?\`\)O4?_C-'LGY?>@]O'L_N?\`D'_"7:5_
MSZ>)_P#PF]1_^,T>R?E]Z#V\>S^Y_P"0?\)=I7_/IXG_`/";U'_XS1[)^7WH
M/;Q[/[G_`)!_PEVE?\^GB?\`\)O4?_C-'LGY?>@]O'L_N?\`D=/69L8VM7.N
MVD$+Z%I%AK$[3QQRQ76H&R"1EE#.&$<F[:"6(X)"X&20*YL3.O3BG0@I._5V
M^>SVW.3%U,12BGAH*3NM'+ETOOL]M_R.!\4?$R;P+;ZE>^+=!N(+#2]+FU6:
MXTBUU358UCC5V(:6.R$4?W&SND!488C!!K"IBJV%ISK5XQ48IM^]V5^L4OG<
MY:N,Q&#I3KXF$5"$6VU-]%?K&*7JWH<-^S5\2_#_`(K^$GPIL--L/%T%Q;>'
M+32V>Z\.7T5MYMK`(I"+ORS;[286Q^\R"0C!9`R#SN$ZRKY-AN7I",=T]8JS
MUBVMUWTV=FFEY7`^(CB,@PCC]F$8[IJ\4HNSBVFKKO=;-*2:7TA7T)]4>(1>
M&]+CFM9]>\!7FL_$NP6*SMM?C:2261&`#S0:J</9VX\R<O#NC88G6.&02)YW
MS$<'2BU*O0<JZLE+6^N[53>,=7>-T_B48RNN;XZ.7T8RC+$X9SQ*LE/5MWW<
M:N\(:RYHWB_B482YH\_IG@^QUW3/"7A;3?$]_%JGB73](M+;5KV)RZ7-VD2K
M-(K%5)#.&()4'GH.E>WEU*O0PM*GB9<U112D^\DE=]-WY'T654<1AL%1I8N7
M-5C&*D^\DDI/9;N[V7H='78=X4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M'F'P1_Y(Q\(O^Q*T;_TCBKQ.&?\`D3X3_KW#_P!)1\YP?_R(<#_UZI_^D(]/
MKVSZ,\FMO`?CMY+]]0^-?CM-U[,]JMAIN@QQK;,Y:)"LFGNP9%(0G>V\IO\`
MEW[$\"&58YN3J8R>[M94MNBUIMW2TW=[7TO9?,4\ES%N3JYA4W=N6-%*U]%9
MTF[I:/5WMS:7Y5Z?8V\MG96=K/?76ISVL"127ERL:RW#*H!D<1*B!F(R0BJN
M2<*!@5[E*#IP492;:6[M=^;LDKOR279'T=&$J-.,)2<FDE=VN[=79)7?6R2[
M)%JK-`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`..^'7AZ]\(_#[P+X4U*
M6UGU'PQX>T_2;J2V9FB>6"W2)RA8*2I9#@D`XQD#I7G9/@YY?@*&%J-<T(1B
M[;722=MM-#R<AP%3*\LPV"JM.5.$(NVUXQ2=MM---$=C7HGK!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`'"-\2O"":_+X;:\U1;VWO4TV6[.BWPTY+IPNR!M0\K[*)&:
M2.,)YNXR.L8&\A:\MYSA%7>'N[IVORRY;NUESVY+ZI6YKW:COH>*^(,#'$O"
M.3YDU&_)/D4G:T?:<O)=MI)<U^9J/Q:'=UZA[04`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`'SK)HFM1^'+OP*ND:I+K%M\3X/$4<Z6L@LY[!_$<
M6L-*EP0(QY=O(Z,K%6,L$B('!C:3X]X6M'#O!*#YE64[V?*XNLJMU+;2+::=
MGS)I)Z-_!RP=>.%EER@^=8A3O9\KB\0JS:EM[L&TT[/FBTD_=<OHJOL#[P*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\Z^)>KZ_H6D:)J&A:C:V"OXG
MT'3KU7LQ/)+!<ZK9VTB(S-MCS'-(I)5CAOE*D!J\?.L17PE*%2A)+WZ:>E[J
M52$7;MHWT?E9ZG@\0XK$X*A3JX>27[RE%Z7;4JL(M)WLM&ULWVL]2OJ%[KVN
M>/=2\+:9K]YX9M_"NC:7KI>UMK:<:@]U/?1^1<+-&Q$(%@,^4T<A\QL2+@&H
MJU*^)QTL-2J."A&$M$GS<SFK.Z>GN?9<7KNB*];$XS,IX.C5=-4X0GHHOF<Y
M5%RRYD_=7)]EQD[OWD='"U]XK\'Z=<6VKZCX5OM;L+:[%[IB6\DUL6"2,$%S
M%+&01E3N1N"<8.".R+GCL)&49N#DD[QM=;/3F4EY:I_>=\'4S+`PE";IRG&+
MO'E;5[/3FC)>6J>GGJ<UX)L?$MMXA\2_;?'FO>,?#E@D.GP#58=-207P+-<%
M39VL`V*K0IRS'>)@578"_'EE+$4\14YZ\JD%9+FY/BWE\$(Z)66[UYE96U\[
M)Z.+IXJK[3$RJTXVBN94[\V\K<D(:)66K?O<R:5E?T^O;/HPH`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@#$T?Q'HNOSZ[;:/?+>3>&=2;2-258W4072Q1RM'E@`Q"31G*Y'S8SD$#
MFP^,HXN4XTI7<'ROR=D[?<UL<>$Q^'QLJD*$KNG+EEOI)).WW-;:=-[D4?BK
MP]+=^);&/5(&NO!RQMK*88?8P\7G)O.,9,9#8&<`C/45,<?AW.I34M:=N;RN
MKJ_RU)CF6%E.K24U>E;G_NW7,K_+7T':5XET?6+V^TVQFNEU'3((;FYM;JRG
MM)8XI6D6)]DJ*2K-!,`0,9C8=J=#&TL1.5.#?,DFTTT[.]G9I:.S^YCPV84,
M74E2IM\T4FTTXM)W2=FEH^5Z^3-ZNH[0H`*`"@`H`P?$?AZR\3:?;Z;?RW4,
M%KJFG:LC6[*K>;9W<-W$#N!&TR0(&&,E2P!!P1RXS!PQM-4YMI*49:=X24E\
MKI7\CBQ^`IYA25*HVDI0EIWA.,UWTO%7\KVMN<K97GAOQCJ%CKWAG7=6TR^U
M'2E>*_M-.$`U.P#*\3![F`K/&AF+(5R%^TN1_K#G@I5,/F%2-?#3<6X[I6YH
M[K64=4KZ6VYGW/-HU<)FM6.)PE2492CNHVYX[K646I)7NK;<SM\6O:6>E1Z=
M`EG8W-U;Z?;V4-C:VHV,ELL88!T9E+EB"H.]F'[M<`$L6]*E05"/)!M1222[
M6_&_JWLO._K4<,L/'V=-M1222TTM?5:7OMNVM%IO>+P_H6G^&=&L-#TQ91:6
M"$>9,_F33R,2TDTSGF2:1V>1Y&^9W=F8DL34X3"T\%1C0I;+[V^K;ZMO5O=M
MMO4G`X*EEU".'H[1[ZMO=MOK*3NY-ZMMMZLV:Z3K"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/)/
M!>@:AHUU\7['0;&S\,Q3>([9?#[3Z6QLDA30]*@C:.!&B\R%'A>/:CJ,QLH(
M*G'S^6X2IA98N%"*@N=<EX^[94J:5DG&Z336C6S5]#Y?*,#5P<\=2PT537/'
MDO'W4E0HQ5HIQO%--636S5U8S8?!>O6%GXXT".2PO;6_\(K96[VFG/8/=WDC
MWS2.TQF93,TDS22-P2\P<D$DMC'+:]&%>@K-.G967+>3<[N_,]6W>3ZMW]>>
M&48FA#$89--.E96BXMR;J-MOF:YFVW)[MRN[=>O\*M<R:E>R6,?BJTT&.(VU
MQ:^(/-9TO8WP6MVF+2NA!97;>T+>7"T!(:1G]'`.3J2<.90V:G?XD_LWNVNC
M=W%VBX;R;]7+'.563IJ:II6:G>ZDG]ERO)K=-W<':+I[R;[ZO5/;"@`H`*`"
M@#$\36%QJGAOQ!IEH%-UJ.FW-K"&;:-[QLJY/89(KFQM*5?#U*4-VFE\T<>8
M4)8C"5:,-W%I>K31PG@OQ3-X\UA==B\/ZSHEIX<EUWP[=F^B,0^TPW\4($98
M#S05M6<R1AX@6V+(Y5L<M*H\3BE-0:45).ZMJW%V7?;=7CT3;N<=&K+%XR-2
M,))0C*+NK>\W!V5_BT7Q1O'HI-IV[:VUW[1XJUGPS]EV?V1I5AJ?VGS<^9]H
MENX]FS'&W[)G.3GS.@V\^F>P=!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'+_V!JO\`T._BC_OQIW_R-7#]
M4J_\_I?=#_Y$\[ZC6_Z")_=#_P"0#^P-5_Z'?Q1_WXT[_P"1J/JE7_G]+[H?
M_(A]1K?]!$_NA_\`(!_8&J_]#OXH_P"_&G?_`"-1]4J_\_I?=#_Y$/J-;_H(
MG]T/_D`_L#5?^AW\4?\`?C3O_D:CZI5_Y_2^Z'_R(?4:W_01/[H?_(!_8&J_
M]#OXH_[\:=_\C4?5*O\`S^E]T/\`Y$/J-;_H(G]T/_D`_L#5?^AW\4?]^-._
M^1J/JE7_`)_2^Z'_`,B'U&M_T$3^Z'_R`?V!JO\`T._BC_OQIW_R-1]4J_\`
M/Z7W0_\`D0^HUO\`H(G]T/\`Y`/[`U7_`*'?Q1_WXT[_`.1J/JE7_G]+[H?_
M`"(?4:W_`$$3^Z'_`,@']@:K_P!#OXH_[\:=_P#(U'U2K_S^E]T/_D0^HUO^
M@B?W0_\`D`_L#5?^AW\4?]^-._\`D:CZI5_Y_2^Z'_R(?4:W_01/[H?_`"`?
MV!JO_0[^*/\`OQIW_P`C4?5*O_/Z7W0_^1#ZC6_Z")_=#_Y`/[`U7_H=_%'_
M`'XT[_Y&H^J5?^?TONA_\B'U&M_T$3^Z'_R`?V!JO_0[^*/^_&G?_(U'U2K_
M`,_I?=#_`.1#ZC6_Z")_=#_Y`H:IX3U?4-+U'3D\>^*+=KZUEMEE^SZ>=A92
MN["VZGC.>"#[CK65?`5:U*5-5Y*Z:VAU_P"W488G+*]>C*DL3-736T-+K_`O
MS1X[\`OAUXA\->%O%8OOB%?W$^L>.->O#'I.CV>GVL&R\DMBL<,BS;`3;&3"
ML%S(>,Y9N/+LGQ&"4^?$-N33]V,8I6C&.B:E;X;Z.VNW5\&4Y#BLOC4]IBFW
M)I^[&,8JT(QTBU.U^6^C2UVW;H>`?A7K_ASXR_$>_NOB7KUW]JT6TN[9+/3[
M6T+1WFI:I<%;O>LJW,D139'(%CV(SHJA6P,L!D5?!5)3EB9.[FU916DI<WO7
MYE)QM:+LK)M)69CEG#6)P%6=2>+D[RFU:,5I.2E[]U)2<;6C*T>5-I))V/H#
M^P-5_P"AW\4?]^-._P#D:O6^J5?^?TONA_\`(GN?4:W_`$$3^Z'_`,@=#:PR
M6UO%#+=3WLD2X:><('<^I"*JY^@%=<(N$5%N_F[?I9'=3@Z<5&3;MU=K_@DO
MP)ZLL*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`.-^(/B.?PCX*\2>(;,VJW^FV3FS:ZMYKB!;AL
M)"TL<(,KQB1D++&"Y4-L!;`/G9OC)9?@ZF(A:Z6ETVK[*Z6K5][:VV39Y.>X
M^65Y?5Q5.W-%:73:N]%=1]YJ[5U&\K7LF[(YVTU/Q/>7.N>'--U>6'7[%-)O
M)+;7[*!;FTL9[J6.>=9K0M!(6AMKD0H4RDT),NZ.10O'3K8F<IX>G/WUR.TD
MKJ,I--WC>+NHRY5;22]Z\6K<%+$8NK*IA:4[5%[-VFE=1E)J4DX7B[QC+D5K
MJ<;SO&22ET[Q/=Z5#XDUO6-5^W^!K/[);Z1J5X;:.XO+II&CF*M'LB%L7>UC
MC9PC%Q.S'RC$YJCCI8=5*U65Z*LHMV3;;:>UERW<5%NSOS-^[RLK#YC/"QJX
MBO.]!<JC)\J<I-M.UK1Y+N,8MV?-S-ODY9.K\&/%U]XN\'276MZUI>L>(K#6
MM8L[TV4D)6..+4KN&W&V/@+Y4*!6(RP7=DDDG/AO,)X_"<U::E-2FG:VEIR4
M=NEDK/KOJ9\)9I4S3`N>(J*513J)VMHE4G&.W3E2L^JUUW/6:]\^G"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`H:II>GZWIFHZ+JMK%?:7J]K+97EM*,I
M-#(I1T;V*L0?K65>A3Q-*5&JKQDFFNZ>C1CB<-2QE&6'K1O"2::[IJS7W'%W
M/P[M;G1_$-A_PD?B6/6/$]G'IU_XA#6LE^UK')*T<*AX6@5%6>:,8BSB1F),
MC&0^;/)XRHU*?M)<TU9S]WFLF[+6+C9)M?#U;^)W/(J9#"I0JTO:SYZB47/W
M7+E3;2UBXV2DU\-]6V^9N1M^&]`U70OMG]I^-_%'C+[5L\K^V(-.B^S;=V?+
M^QVT&=VX9W[ONC&.<].#PE7"W]I6E4O_`#*"MZ<D8[^=]M+'9E^!K8+F]KB)
MU;V^)05K=N2$-^M[[:6UO:\.>'K+PQI]QIMA+=307.J:AJS-<,K,);N[FNY0
M-H`VB2=PHQD*%!).2=,'@X8&FZ=-NSE*6O>4G)_*[=O(TP&`IY=2=*DVTY3E
MKWG.4WVTO)V\K;[F]74=H4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`')>.
MO$A\'^$-?\1HD3S:7:EH%ECEDC\YB$C\Q85:0IO9=WEJ[[<[59L*>#-,9_9^
M$J8A;I:;VOLKV3=K[V3=MDWH>9G.8?V5@:F*6\5I>[5]E?E3=KO6R;MLF]#E
M='O_`!/*FO\`AB'7+R?Q;9K87[+K]G:PS6=E=3RHTJ/9AH)`%M[KRHR-P>$"
M5BKAZX,/5Q+4\-&;=1<K]Y1349-J]X7B](RY5:]U[SL[GF86OBY*IA(U&ZRY
M7[ZBG&,Y-73A>+TC+D35[Q]]V:8_0O$=[H6E:YJ/B#6Y==\):6\%MI6OZA]D
M@N]3FDD*.6$"QVXB\R2&&.0K#N*N678%GF>%QD\)2G4KSYJ4;*,GRJ4FW9[6
MC:[48NT;ZW5K3D\%CZF"HU*N)J<]&-E&<N52FV[/X5&'+=J,96A?5M<J4Y,^
M#GC"]\8^$9[S6=7TG5/$%GKFLVEXMA)$R0QQ:E=PVZ@)_!Y42!6.2P7<2Q))
M7#N83S#".=::<U*:=K:)3DH[=+)6?5:Z[BX3S6IFN"<Z\XRJ*=1/EMHE4G&.
MW3E2L^J5[O<]7KWCZ8*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#+UO1M-
M\1Z+J_AW6;;[9H^NV4VG7UOYCQ^;!*A21-R$,N58C(((SP0:PQ.&IXRC/#UE
M>,DTUW35GMKL<V,PE+'8>>%KJ\)IQ:U5TU9JZUV[:G-7'@2RNH?$IN-8UN35
MO%6FPZ/>ZKFW%P+.(S-'$B"+R0`;JY^;RRQ\TY)VIMXIY5":J<TWS32BY:7Y
M5>R2MR_:EK:^N^BMY\\EIU(U>:I+GJ147+W;\JYK)+EY=.:6O+?7?16Z73=/
MN['SOM6MZIK'F;=OVR.V7R\9SM\F*/KD9SGH,8YSVT:,J-^:;EZVT^Y(]##T
M)T+\]1R]>73_`,!BOQ*OASP]9>&-/N--L);J:"YU34-69KAE9A+=W<UW*!M`
M&T23N%&,A0H))R3&#P<,#3=.FW9RE+7O*3D_E=NWD9X#`4\NI.E2;:<IRU[S
MG*;[:7D[>5M]S>KJ.T*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\5\1
M^,]2N?%?B30=*U+4=+L_A_9V.K:H^G6EM/*?,$[XN1<_*UFR1?=MR+@M'(-T
M("&;YK&9E4EBJE"E)Q5)1E*R3>MW[W-IR-+['OMIZQTYOD,?FU6>-JX:C-QC
M1492Y5%O7F?O<VGLVEM#]XVGK!<KF?$RU\4:.L_BNS^(WCGP_P"&+1C>:XMA
M;:++;Z/IT,#///''/92SSL?+Y3>Q'F.RAMBPN9U3Q.&OBH8B<*:UE94VH12N
MVE*FY/;:[W;5[*+?$-+&81/&4\54A26L[*DU"$8WE)*5*4I;;7;5VU>R@^JU
M/Q+J#^,O#F@Z+)8-IMMJ#V_B&<OYCK(UC/-!:JH!"OA8YG+,K*A@`5Q/NC[Z
M^-J/%TZ%&W*G:;\^234?)[2=VFERZ-2NO2Q&857CZ6&P[7*I6F]W=PE*,4NC
MT4G=II<MDU.\>B\0Z1J&M645KIOBG7O",\<XE:\TF&RDE=0K#RR+N"9-I)!R
M%#9488#(/9B\/4Q,%&G5E3=]X\M_3WHR5OE?S._'86KBZ:A2K2I-.]XJ#?I[
M\9JWROIOO?FOAA+J-[X4M]:O/%NK>,['Q#*=4T:_U&UM;>;^SI%7[-E;>&%<
M.@$OS1JZ^<5;[M<61RJ5,*JTZKJ*?O1;44^5_#\,8K5>]JDU>SV//X<E5JX)
M5YUW5C-\T7)13Y';E^&,%JO>UBFN:SV/0Z]<]T*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`.0UGP7IFM7&J3R7>K6"Z_8+I>KQ6=SY2WMLOF!48X+1-B>4>9
M"8Y,,/G^2/9Y^)RVGB92DVUS+EE9VNE?3RW>L;/ST5O*Q>44L7*<G*2YX\LD
MG;FBKZ=U\37-%QEKOI&U/6?A_INOV_B/3-3U?Q'+X=\6;EU/1DO!';R(\212
M1HP7SH4=4RRQR*"SR-U=B<L3E-/%QJ4JDY<D_BC?35)-+2Z3MJDU=MOJS+%Y
M'2QL:M*K.7LZGQ0O9--)-)VYHIVU49*[;>[=[FH>`O!VIWMIJ%WX;T1[JTO'
MO6<Z?`3/(T<B-YI*DL/WK-Z[@#GCG6ME6$KS525-73OLM79K73SOZFM?),#B
M:D:LZ4;IW^%:MIK737>_K8U-4T.+6=-UK1]0OM1DT_75,,T<4BP-'`R*DD,<
MD:AU5@'RV[S`96*NN$V;U\*L33G2J2?++Y65K-)K7776]U=V:TMTXG!QQ=*I
M0JR?+/1]+*R32:2:3UUOS*[LUI;6@@@M8(;:VABM[:W18HHHD"(B`8"J!P``
M``!6\8QIQ48JR1U0A&E%0@K);+L2U104`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`>.>(/&,DOBC7=#@\3W7AJU\%066H7?\`9^COJ,\S.LLA%V/)D2*R9%49
M5HYG:.;;)$(\R?.XO,6\3.C&JX*FHMVCS-WN_>]UI0:[-2;4K.*6ORF.S9RQ
ME3#QK.FJ2C)\L7)N]W[_`+LDJ;5MG&;:E:45&\H/B9%KFBM_PD$/Q+^(?AO1
MI[A&O4T[2](N;#2+.*/?<SRO+8RS*A2)\,6?$DJDA8PQ2,ZC6PO[^.)J0C?6
MT:;C&*5Y-WIRE:R?5^\UM&]HXACB,'_M,<74IP;5^6-)PA%*\I-NE*25D];O
MWFMHWMU6I^)=0?QEX<T'19+!M-MM0>W\0SE_,=9&L9YH+55`(5\+',Y9E94,
M`"N)]T??7QM1XNG0HVY4[3?GR2:CY/:3NTTN71J5UZ6(S"J\?2PV':Y5*TWN
M[N$I1BET>BD[M-+ELFIWCT7B'2-0UJRBM=-\4Z]X1GCG$K7FDPV4DKJ%8>61
M=P3)M)(.0H;*C#`9![,7AZF)@HTZLJ;OO'EOZ>]&2M\K^9WX["U<734*5:5)
MIWO%0;]/?C-6^5]-][\[\-&U*X\,KJE]XNU3QG::U=27VDZA?V]I#(;!L"W(
M^RPPHZNBB8,4!Q-@YVBN/)74GAO:SJNHI-N+:BO=^S\,8IIKWMKZV.#AYU9X
M3VU2NZJFVXR:BGR?9^",4TTN9.U_>MT/0*]8]P*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`.0UGP7IFM7&J3R7>K6"Z_8+I>KQ6=SY2WMLOF!48X+1-B>4>9
M"8Y,,/G^2/9Y^)RVGB92DVUS+EE9VNE?3RW>L;/ST5O*Q>44L7*<G*2YX\LD
MG;FBKZ=U\37-%QEKOI&U/6?A_INOV_B/3-3U?Q'+X=\6;EU/1DO!';R(\212
M1HP7SH4=4RRQR*"SR-U=B<L3E-/%QJ4JDY<D_BC?35)-+2Z3MJDU=MOJS+%Y
M'2QL:M*K.7LZGQ0O9--)-)VYHIVU49*[;>[=[FH>`O!VIWMIJ%WX;T1[JTO'
MO6<Z?`3/(T<B-YI*DL/WK-Z[@#GCG6ME6$KS525-73OLM79K73SOZFM?),#B
M:D:LZ4;IW^%:MIK737>_K8U-4T.+6=-UK1]0OM1DT_75,,T<4BP-'`R*DD,<
MD:AU5@'RV[S`96*NN$V;U\*L33G2J2?++Y65K-)K7776]U=V:TMTXG!QQ=*I
M0JR?+/1]+*R32:2:3UUOS*[LUI;6@@@M8(;:VABM[:W18HHHD"(B`8"J!P``
M``!6\8QIQ48JR1U0A&E%0@K);+L2U104`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
2%`!0`4`%`!0`4`%`!0`4`?_9
`

#End
