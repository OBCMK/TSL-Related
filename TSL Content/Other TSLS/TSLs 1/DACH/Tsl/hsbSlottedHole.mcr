#Version 8
#BeginDescription
version  value="1.1" date="21mar2012" author="th@hsbCAD.de"> 
bugfix

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt ein Langloch in einem Stab.
/// </summary>

/// <summary Lang=en>
/// This tsl creates a slotted hole in a beam.
/// </summary>

/// History
///<version  value="1.1" date="21mar2012" author="th@hsbCAD.de"> bugfix</version>
///<version  value="1.0" date="22feb2012" author="th@hsbCAD.de"> initial </version>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);

	String sPropNames[] = {T("|Diameter|"),T("|Length|"), T("|Depth|") + " " + T("|0 = complete through|"),T("|Offset from Axis|"),T("|Angle|"),T("|Shape|")};	

	PropDouble dWidth(0, U(30), sPropNames[0]);	
	PropDouble dLength(1, U(60), sPropNames[1]);	
	PropDouble dDepth(2, U(0), sPropNames[2]);
	PropDouble dOffset(3, U(0), sPropNames[3]);
	PropDouble dAngle(4, U(0), sPropNames[4], _kAngle);

	int nArShape[]={_kNotRound,_kRound,_kRounded};
	String sArShape[] = {T("|Rectangular|"),T("|Round|"),T("|Rounded|")};
	PropString sShape(0, sArShape, sPropNames[5],1);

	
// on insert
	if (_bOnInsert) 
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
	
	// set properties from catalog
		if (_kExecuteKey!="")
			setPropValuesFromCatalog(_kExecuteKey);			
		showDialog();

		_Beam.append(getBeam());
		_Pt0 = getPoint();
		
		return;
	}
//end on insert________________________________________________________________________________

// standards
	Beam bm = _Beam[0];
	//_Pt0.vis(1);

	Vector3d vx,vy,vz;
	vx=-_X0;
	vy=_Y0;
	vz=-_Z0;

// trigger second loop
	if (sPropNames.find(_kNameLastChangedProp)>-1)
		setExecutionLoops(2);

// rotation
	if (dAngle !=0)
	{
		CoordSys csRot;
		csRot.setToRotation(dAngle,vz,_Pt0 );
		vx.transformBy(csRot);
		vy.transformBy(csRot);
	}
	vx.normalize();
	vz.normalize();				
	Point3d ptOrg = _Pt0 - .5*vz* bm.dD(vz)+vy*dOffset;
	//vx.vis(ptOrg, 1);
	//vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	
// ints and doubles
	int nShape = nArShape[sArShape.find(sShape)];
	double dThisDepth = dDepth;
	if (dThisDepth <=0)	dThisDepth = bm.dD(vz);


// add mortise
	Mortise ms(ptOrg, vx, vy,vz, dLength, dWidth, dThisDepth*2 , 0,0,0);
	ms.setEndType(_kFemaleSide);
	ms.setRoundType(nShape);
	bm.addTool(ms);			
	
// display
	Display dp(-1);
	Body bd = bm.realBody();
	PlaneProfile ppTool= bd.getSlice(Plane(ptOrg,vz));
	if (ppTool.area()< pow(dEps,2))
		ppTool.unionWith(bd.shadowProfile(Plane(ptOrg,vz)));
	PLine plRings[] = ppTool.allRings();
	int bIsOp[] = ppTool.ringIsOpening();
	PLine plTool;
	for (int r= 0; r< plRings.length(); r++)
		if (bIsOp[r] && plTool.area()<plRings[r].area() && PlaneProfile(plRings[r]).pointInProfile(ptOrg)==_kPointInProfile)
			plTool=plRings[r];
	
	if (plTool.area()>pow(dEps,2))
		dp.draw(plTool);	
	else
	{
		setExecutionLoops(2);
		dp.draw(PLine(ptOrg-vx*.5*dLength-vy*.5*dWidth,ptOrg+vx*.5*dLength+vy*.5*dWidth));	
	}		

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`%.`9`#`2(``A$!`Q$!_\0`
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
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBJFH:II^DP+/J5];6<+-L62YF6-2V"<`L0,X!X]J`+=%<[<>/?
M"-M&'D\2Z4P)QB.Z20_DI)JC<?%/P1;1AY/$%NP)QB-'D/Y*I-`'84444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%07E[::=:O=7UU#:VT>-\T\@1%R<#+'@<D#\:`)Z*Y^;QUX2@B:1_$ND
ME5ZA+Q'/Y*235";XH^"8(FD?Q#:E5ZA`SG\E!)H`Z^BO/[SXT^![6U>:'4IK
MN1<8@@M9`[<XX+A5XZ\D=*P+[]H+0H[8MI^CZC//D82X*0KCO\P+G]*`/7Z*
M\$OOVAKV2V*Z?X>MX)\C#W%RTRX[_*%0_K6//\>O%LL>Q+;2H6S]^.!R?_'G
M(_2@#Z3HKY=N/C7XWFC"QW]O`0<[H[5"3[?,"*R]0^*/C;4[=89_$-TBJV\&
MV58&S@CEHPI(YZ9Q^5`'UM534-4T_28%GU*^MK.%FV+)<S+&I;!.`6(&<`\>
MU?'&H>(=;U:W6#4M8U"\A5MXCN;EY%#8(SAB1G!//O6;0!]A7'CWPC;1AY/$
MNE,"<8CNDD/Y*2:HW'Q3\$6T8>3Q!;L"<8C1Y#^2J37R710!]0:A\;?!-E;K
M)!>75^Y;:8K:U<,!@_,?,VC'&.N>>E8>H?M!Z)';J=-T;4+B;=ADN62%0N#R
M&4N2<XXQ^/K\]T4`>SZA^T-J$ENHTWP_:V\V[)>YN&F4K@\!5"'.<<Y_#TR9
M_CUXMECV);:5"V?OQP.3_P"/.1^E>744`>AS_&SQM+'L2^MH6S]^.U0G_P`>
M!'Z5F7WQ3\;ZA;&WG\07"H2#FW1(6X_VD4-^M<?10!IWWB37=3MC;:AK6HW<
M!(8Q7%T\BY'0X)(K,HHH`****`/N2BBB@`HHHH`****`"BBB@`HK)O/$_A_3
MKI[6^UW3+6XCQOAGNXT=<C(R"<C@@_C6#<_%GP-:7,EO)K\3/&<$Q02R+^#*
MI4_4&@#M**\Y?XW>"TD91=7;@$@,MLV#[C.#^=4&^/WA16(%AK!`/40Q<_\`
MD2@#U6BO#W_:)02,(_"[,F3M+7^"1[CRSC\ZY]_C[XL:-E%EHZ$@@,L,F5]Q
MF0B@#Z0HKY3;XP>/&4J==.",<6D`/_H%9\OQ'\92QM&WB*_"L,$I)M/X$<B@
M#Z\J&YNK>RMI+FZGB@@C&7EE<*JCU)/`KXXN?%?B.]MI+:[U_59X)!M>*6\D
M96'H03@UD4`?7U]\0_!^G6QGG\1Z<R`@8MYQ,W/^RF6_2L>?XS>!H8]Z:M),
MV?N1VDH/_CR@?K7RS10!],3_`!U\'0Q;T_M&9L_<CMP#_P"/,!^M9E]^T%H4
M=L6T_1]1GGR,)<%(5QW^8%S^E?/5%`'L^H?M#:A);J--\/VMO-NR7N;AIE*X
M/`50ASG'.?P],/4/CIXQO8%C@.GV#AMQEMK?+$8/R_O"PQSGIGCK7FE%`':7
M'Q9\<W,8237Y5`.?W<$49_-5!_"J%Q\0_&%S&$D\1ZBH!S^[G,9_-<'\*YJB
M@#5O/$_B#4;5[2^UW4[FV?&^&>[D=&P<C()P>0#^%95%%`!1110`4444`%%%
M%`!1110`445/#9W-PF^"VFD4'!*(2,_A0!!16C#H6IS)N2S<`''SX0_D2*G7
MPQJ;*"8D4^A<9_2@#'HK=7PGJ#+DR6ZGT+G/Z"K,?@Z0Q@RWJJ_<+'N`_'(_
ME0!S-%=C'X0M!&!+<3L_<KA1^6#_`#JVOAO2E10;8L0,;C(V3[\&@#@Z*]"&
MAZ8H`%G'QZY-2C2]/4`"RM^!WB4_TH`\XJU_9E__`,^-S_WZ;_"O1U58T5$4
M*JC``&`!2D@#)H`X'_A'-6_Y]/\`R(G^-3#PMJ1(!$0&>I?I7;;UQD$'Z4;Q
MCO\`B,4`?2E%%%`'%?$+XA1>`K>P)TY[Z:\9PJ"41JJH!DEL$YRRX&/7D8Y\
MUU+]H+5Y/+_LS0K*VQGS/M,K3[NF,;=F._KG(Z8YT/VA_P#F7/\`MY_]I5X?
M0!W^H?&SQM>7"R07EM8*%VF*VM5*DY/S'S-QSSCKCCI67<?%/QO<R!Y/$%PI
M`QB-$C'Y*H'XURE)M'I0!N3>.O%L\ID?Q+JP8]0EXZ#\E(`K&O+V[U&Z>ZOK
MJ:YN7QOFGD+NV!@9)Y/``_"H]GH::5(H`2BCI10`4444`%%%%`!1110`4444
M`%%6O[,O_P#GQN?^_3?X5:_X1S5O^?3_`,B)_C0!ET5OCPC?9&9K<#/.&;_"
MIAX/GR,W<8&><*:`.:HKJE\'*'&^^)7/($6"1]<U:7PGIZN"9+A@#G:7&#[<
M"@#BZ*]`CT#2XI`ZVBDCLS%A^1.*LKIUDC!DL[=6'0B)0?Y4`>;4Z.*2:01Q
M(SN>BJ,D_A7IBP0HVY(D4CH0H!J2@#SN'1M2F?:EE,"!GYUV#\SBK*>&M58X
M,"IQU,B_T-=T6"_>('U-(6`&<Y^@S0!Q2>%=18X)A0>I?_`59A\'W#9\^ZC3
MTV*6S^>*ZLR`#_(_G2&9!W'XF@#GX?!]NN[S[J5_38H7'YYJU#X7TR+=O26;
M/3>^,?\`?.*TFNXE[BHWU&)<88>_%`$*:!I<><6B\_WF)_F:F32=.C&!908S
MWC!_G4+:M"#]X_08J%];A'/.?]Z@#4A@AMT*01)&I.2$4*,_A4E8#Z_&.PJL
M_B)1G'%`'3[E!QN&?3-)O`..?RKD7\2>C'\ZK/XB8]"WYT`=N9%'4TPW$8/+
M5PS:S<,,B.7!Z'!J%M4N#W`]C(!_6@#NS>Q*3EEQ]:C.I0KG+@CZ5P37\K=)
ME_\`'O\`"H3=RM_&_P"7_P!>@#OCJ\"?QD_7%0-KD*]#^M<-YDAZNY'I1R?X
M9/Q?C^5`'8OX@C`QGCWJNWB)%Z,!]!7+A'/_`"S7/X_XT[R96'\(^B@&@#>?
MQ*>TC57;Q#(YPK.3Z"LH6LI_B/YT\64A&"QQ0!]NT444`>4?'Z&)O!FGSF)#
M,FH*BR%1N56CD)`/4`E5R/8>E?.]?1?Q\_Y$6Q_["<?_`**EKYTH`****`"B
MBB@`I-H]*6B@!NST-;%CX;FOK..Y6XC4/G`(/&"1_2LFNO\`#$V-+=7)(64A
M<GH,#I^M`%-?!S;1OO@&[@19'\ZM+X1L@@#SW!;')!4`GZ8K:-S$O\:_G3&O
MH5_B'YT`4E\-Z4J*#;%B!C<9&R??@U:72M/1%465O@#`S&"?S-,;4X5/WQCT
MJ)M9@4YW'Z9%`%X6ELH`%O$`!@`(.*FK$;785.1_Z%4#^(HQG&*`.BI`ZGHP
M/T-<J_B-1G!_6J[^)/\`:/YT`=B'4^OXC%-\U1UX^I%<2^O2GHKU`VLSMT5_
MQH`[LW,:]6'YU&U_$HZC-<&VI7!_B4#_`*Z"H6O93SYH/L,Y_E0!WC:I$HY/
MY"H6UF%1C)/XXKA#<2M_&_Y?_7INZ0GEI"/0<4`=L^O1*,`?F<U7?Q"@X&,5
MR6T]D8_[S9'Z8IPBD[1J#]"?YYH`Z-_$8'0G\ZK/XC/8M^=8WV>5O0?10/Y4
MX6<I_B:@#0.NRR9V*[8]*B;5;D]59?\`>;;_`#J`6#MC))^M/733Z4`-;49C
MUD53Z;B?Y5"UY,>/,)_W<_UJXNFGT_2I5TS_`&?TH`RC/*W_`"T?\O\`Z]`+
M$8/F'WW8_I6TNF?[/Z5*NF?[/Z4`8`5CP(P1_M,<_IBG"*3LJ`>FT'^==&NF
M'T_2I5TP_P!W]*`.8%M*3UQ[#@4];.3^\:ZA=,]OTJ5=,]OTH`Y4:>3UJ1=-
M]JZM=,]OTJ5=.`["@#E%TWV%2KIOL/RKJ18(.I6GBTB'\2_A0!S"Z;["I5TW
MV%=(+>,=`3]%IZPKVC;CU&*`.=73?85*NF^P_*N@6(8_U8'U-.$9'\*"@#"7
M3?8?E4JZ;[#\JV/+?'WE'T6E$1QS(V?;B@#Z6HHHH`\K^/G_`"(MC_V$X_\`
MT5+7SI7T[\:M/BO/AM=SR,X:RGAGC"D8+%A'@\=,2-Z<@5\Q4`%%,>0)TY/H
M*8)9/[@H`FHJ$/*>BC\J7;.3P<>V*`):*C\F9L98_AQ3OL<C=23]:`'58CU2
M6"%8D1MJ]*@6P/\`D4]=./O0`\ZG<L.BCV+`&HFOICUD13Z<G^53KIOL:E73
M?:@#/-R[=97_``3C^=1F21O[_P"=;*Z;[5*NF^U`&!M=NS_G_P#6IXC8_P#+
M%?S;_&NA73?:I5TWVH`YL0RGLO\`W['^%/%O/_STD_,UTRZ;[?I4JZ;['\J`
M.573S[U(NG'T-=6NF^Q_*I5TW':@#E%TWV/Y5(NF^QKJQIZCJ:>+*->KB@#E
METWV/Y5,NF^Q_*NF%M$O\7Y"G>3&.BN?^`T`<XNF^QJ5=-]C70"+`R(C^8IX
MC;'"+^)H`P5TWV/Y5*NF^Q_*MO81T*C_`(#2E&[/C\*`,A=-QV/Y5(NG`=JT
MC%G^-_SI?*3.<?J:`*`L$'4BGBTB'!<5=\M`<[%_*G4`4Q;Q+QD_@*<(4S@(
MWY8JU10!7$1R!Y7XDT\1L#]U`/QJ6B@!FQAW`'^[1L/=SCVI]%`$8B&>68^Q
M-*(D!SM_,YI]%`"!57.U0/H*6BB@`HHHH`****`"BBB@#Z2HHHH`X?XO_P#)
M+=9_[8?^CXZ^6*^I_B__`,DMUG_MA_Z/CKY>M(UFO((G^Z\BJ?H30!;73?8_
ME4JZ;[&NH%K"#C<*D%M$.S?E0!S"Z;['\JE73?8_E72"%!P(VI1&<X$6/<F@
M#GUTWV/Y5,NF^WZ5N"-@>B`4X(0>6&/84`8RZ;[?I4BZ;[5K;/\`::CRE[DG
M\:`,Y=.`IXL4'5A5X1(#G;^9S3@JKG``^@H`I"UB'\0_"G""(=`Q^@JY10!5
M6)>T;'Z\4]8SC[@'U-3T4`1A#CD*#[<TNQO[P_`4^B@"/RSW=OPH\I<8.3[D
MU)10`P1(!C:/Q&:<`%&`,#T%+10`4444`%%%%`!115NQTN_U-V2QLY[@KC=Y
M:$A<],GMT/7TH`J45Z!HGPQNI\2ZQ/\`9D_YX0D-(>HY;E1V/&[(/:MV/X8:
M&CAFGOI`/X6D7!_)0:`/(J*]E7X<^'58$PSL`<D&8X/Y5:C\">&HI4D73%+(
M0P#2R,./4%L$>QH`\0HKZ`_X1W1/^@-I_P#X"I_A6E0!\ZC3[T@$6EP0>01$
M?\*AN(WM&1;E&A,AP@D&W=],]>HKZ0K)\1^&]+\5Z-+I6KVXFMW(92.&C<='
M4]F&3^!(.02"`>!T5R/B/P[KGPQ\2M:2NLL$@W12K]RXB!ZE>2I'0CL<X)!R
M>CT_4;;4[<3VS[E_B4C!4^A%`%NBBB@`HHHH`****`"BBB@`HHHH`^DJ***`
M.5^).G?VI\.==M_-\K9;&XW;=V?*(DQU'79C/;.>>E?*FF_\A2T_Z[I_Z$*^
MN?&G_(B^(?\`L&7/_HIJ^/HY'AE25#M=&#*?0CI0!Z71110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&IH.@WFOZ@EM;(
MPC!'FS;<K$I[GWX.!WQ7N6F:9::181V5E%Y<*9P"<DD\DD]S7._#FQAMO"D5
MRB+YMT[L[8Y.UBH&?08_4UUU`!1110`4444`%%%%`!1110!Y)\?M&-YX5L-6
MC65GL+@H^TC:L<@`+'O]Y8P/]X_AX7X;NS:ZQ&F_;'.=CCU/\/ZX_,U]6>/[
M*WO_`(?:_#<Q[XUL990,D?.BET/'HRJ?PYKY#BS!/'*N<HP8<XZ>]`'IM%%%
M`!1110`4444`%%%%`!1110!])4444`8?C3_D1?$/_8,N?_135\>5]C^*X'N?
M!VN6\>/,ET^=%R>YC8"OCB@#TVBBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`/H31K'^S-%LK(K&K00JC^6/E+8^8CIU
M.3GWJ]5/2[]-4TJUOH]H6>)7*JVX*2.5SZ@Y'X5<H`****`"BBB@`HHHH`**
M**`.#^,.J#3?AS?()98I;QX[:,QDC.6W,"1V**X/KG'>OF2!/,N(DV[MS@8'
M?)KU?XW^+(-4U.VT"RF9X]/=FNBI!1I2``..ZC<#Z%B.U><Z%8O=:BDF#Y<+
M!V(/0]1^HH`[2BBB@`HHHH`****`"BBB@`HHHH`^DJ***`*.M?\`("U#_KVD
M_P#037Q=7VCK7_("U#_KVD_]!-?%U`'HM@[2:?;.YW,T2$D]S@58JKIO_(+M
M/^N*?^@BK5`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`>P_#:]2X\+"V$BM);2LI3C*@G</P.3S['TKL:^=K#4+K2[Q+NR
MG:&9.C+_`"P>"/8UZCI_Q/T0Z?$^K226MV<JR16TLRG&/F!13@'/0\_7K0!W
M%%<%-\9?`L5O)(FL/,R*66*.TE#.0/NC<H&3TY('N*Q7_:`\+B-C'IVL,^#M
M#11`$^Y\PX_*@#U>BO'H_C_ILT@CB\/W[N>BK(I)_"HXOCCJ,S[$\$S`X_CO
MMH_,Q`4`>RT5X:?BSXXFN93%I&BVT&XF-9_,=@N>`65^3CO@9]!63_PFGQ&>
M1V;Q';1`G(5+2)@/;F//\Z`/H2::*V@DGGE2*&)2\DDC!510,DDG@`#O7D?C
M[XQZ6FC3Z?X8O9IK^8[#=Q(56!0?FP6')(&!CUR#D#/FFIV&N:[</-K&OSW3
M,VX!\LH.2>%R`HY.`!@9XIEGX7M("6N'-PV>!C:H_`'^OX4`<O;Q/<SI#$-S
MN<`5W5A8Q:?:B&/D]6<CEC4\<4<*[8HU1?15P*?0`4444`%%%%`!1110`444
M4`%%%%`'TE1110!3U='DT6^CC5F=K>1551DDE3P*^+*^WZ^(*`/0]-_Y!=I_
MUQ3_`-!%6JJZ;_R"[3_KBG_H(JU0`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`QX8I&R\:,>F2H-(L$*-N2)%(Z$*
M`:DHH`****`"BEP?2C!]#0`E%+M/M^=+MQ_$*`&T4ORC^(4FY`?O4`%%)YL0
M/_UZ:;B,=A0`^BHC=H.@%,-\HH`L`$]!2[6]*IF_'K49OQZT`:.T^H%)@#J1
M66U_[U$;_P!_UH`V?E'\5-WH.I-8IO\`W_6HFO\`W_6@#ZRHHHH`*^(*^WZ^
M(*`.]T25IM&M78`$+LX]%)`_E6A69X>_Y`=M_P`"_P#0C6G0`4444`%%%%`!
M1110`4444`%%%&#Z4`%%+M/H:-I]OSH`2BG8`ZL*3Y!_%0`E%)O0=Z3SHQ_^
MN@!U%1_:4'0"FF\"],4`38-&#Z56-\/6HS?>]`%[::-O')`_&LTW_O4;7_O0
M!K84=6I-R#^*L9K_`-ZC:_\`?]:`-PR1CO\`K33/&.P_.L%K_P!ZC:_]Z`.A
M-T@[+3#?`=Q7.M?^]1-?^]`'1F^]Q3#?^_ZUS;7_`+U&;_WH`Z1K_P!ZC:_]
MZYLW_O49OO>@#HVO_>HS?^]<Z;TTPWC4`="U_P"]1M?^]<^;IC33<-0!O-?^
M]1M?^]89F;UIID/K0!M&_P#>HS?^]9&X^M)NH`U#?>]1F^/K6=NHW4`7C>FH
MS=M57-)DT`?<=%%%`!7QYXT_Y'KQ#_V$[G_T:U?8=?'GC3_D>O$/_83N?_1K
M4`;WA[_D!VW_``+_`-"-:F#V!K#\/WP31XH\@>66'ZY_K6@;_P!Z`+FT^E&#
M_DUGF_\`]JHVO_\`:H`U,`?Q"@[!_'6.U_\`[51M?_[5`&T7C'\5(98QWK"-
M_P#[51M?_P"U0!T!N8QV%--X@Z!:YUK_`/VJB:__`-J@#I#?CUJ,WX]:YQK_
M`/VJB:__`-J@#I#?CUJ-K\>M<VU__M5&;_WH`Z1K\>M1MJ`]:YPWQ]:C-ZWK
M0!T;:@/6HVU`>M<\;MZ8;E_6@#H#?^]1G4/>L$SOZTTRMZT`;C:A[U$U_P"]
M8V\^M)N]Z`-9K_WIAO\`WK,W4F:`-`WQIAO&JENHS0!:-VU--RYJODTF30!,
M9F]:0RMZU%10`_>?6DW4VB@!VZDW4E%`"YI,T44`&31S110`4444`%%%%`!1
M110`4444`?<=%%%`!7QYXT_Y'KQ#_P!A.Y_]&M7V'7RC\5+."Q^)FMQ6T>R-
MI4F(R3\[QJ['GU9B?QH`Y[3KLP(\><#.X?Y_*K;7_P#M5B`D=*"Q]:`-=K__
M`&JC-_\`[596ZC=0!HF^/K3#>GUJANHS0!;-XU,-T_K5;)HR:`)S</ZTTS-Z
MU%S10!(9#ZTF\^M,HH`=NI-U)10`NZDR:**`#)HR:**`#FBBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH_"
M@#[CHHHH`*^6/B__`,E2UG_MA_Z(CKZGKY8^+_\`R5+6?^V'_HB.@#AZ0@&E
MHH`85Q25)2%1VH`912D$4E`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`448-&#0`44NT^E.$3G^$T`,HJ46\AZ*:>+.4_PT`5Z*
MN+I\Q_AJ5=+E/:@#.HK671Y#V-3+HC?W:`,/!]*7!KHDT,_W*L)H7_3,4`<L
M$/I3A"YZ*:ZY-"_Z9BITT11U5?SH`XP6LA_A-/%C*?X:[9=(C'4+4JZ9".PH
M`XE=-F/:I5TF4]17:K8VZ_P_I4@MH%'W*`.+71G/:ITT1C_#77B*,=(UIP51
MT4?E0!])T444`%?,'QHMTA^)=ZZELS0PR-GL=@7C\%%?3]?,WQN_Y*/-_P!>
MT7\C0!YS1110`4444`%-*^E.HH`CQ@T5)32N.E`#:*7::78>U`#:*D$+GL:>
M+60_PT`045;%C*>U2+ILI]*`*%%:BZ3(>]3+HS&@#%P?2EP?2M]-$]JG30_]
MD?E0!S.TTHC8]C76IH?^R/RJPFAXZ@?E0!Q@@<_PFGBTE/\``:[9=&0==M2K
MI<2]Q^5`'$+82G^&I%TR4]J[A=/A7M^E/%I"O\/Z4`<2ND2'J*F717/:NT$,
M2]$%.V(.B*/PH`Y!-#/]VITT+_8%=3@>@_*B@#GDT+_8%3KH8&,HHK:HH`RU
MT9%ZA:E72XE["M^/0=8FB26+2KYXW4,KK;N0P/0@XZ5IKX"\3,H8:8<$9YFC
M!_(M0!R2Z?`O;]*D%I`O\%=[_P`*NUO_`)^M/_[^/_\`$5:7X57FX!M3@"YY
M(C)(%`'G0@B'2,?C3MB#HBC\*]-C^%$8E0RZPS1@C<JVVTD=P#N.#[X-:MO\
M,M!AG621[R=1G,<DH"GCOM4']:`/'P`.@%+DCH:]QM_!'ANVG6:/2XRRYP)'
M>1>F.58D'\JT8M$TF!MT.EV4;8QE+=`<?@*`/GRK-IIU]?[_`+'9W%QLQN\F
M)GVYZ9P..A_*OH.*TMH&+0V\4;8P2B`''X5-0!X1:>#_`!#>[_*TFX79C/G`
M1=?3>1GIVJ_%\._$<BY:UBB.<8>9<_H37M%%`'D$7PQUV1<M+91'.,/*V?T4
MUHV_PIG:!3<ZM''+SN6.`NHY[$L,\>U>G44`<);_``LTM8%%S?7DDO\`$T>U
M%//&`0<<>]:D?P^\-1Q(C6#2%5`+M/)EO<X(&?H!73T4`%%%%`!5*]T?3-2#
M"^TVSN@P`;SX%?..F<BKM%`'G.O?!7PIJWF2V<4VEW#;V#6SYC+MT)1L@*#_
M``KMX)'ICB+W]GW4XPWV'7;.<X&WSX6BSZYQNQ7OM%`'R5KWPX\5^'?,>\TB
M:2W3>?M%L/.CV)U<E<E%QS\P7C/H<<K7V_5&\T72M1W_`&W3+.YWXW^?`K[L
M=,Y'/0?E0!\745]1:S\'?!VKEG2QET^5GWL]C)LSP1M"-E`._"CI]:X"^_9]
MU*-3]@UVTG.!@3PM%SGGH6[4`>.45U^K_"_QCH[D2Z)<7,?F%$DLQYX?'\6%
MRP![;@*Y6XM;BTD$=S!+"Y&X+(A4X]<&@#H+;1A+!'(`"&4,#CU%7$T/_9'Y
M5IZ;_P`@NT_ZXI_Z"*LT`9*:*H_NU*NDQCJ5_*MK^SK[_GSN/^_3?X59_P"$
M=UO_`*`VH?\`@*_^%`&"NG0C_P#54BV4(_A_2NOC^'WB5Y41K!8PS`%VGCPH
M]3@DX^@K17X6ZSN`:[L`N>2'<D#_`+YH`X-;>)?X*<(T'1%KT2/X4W1<"35(
M53N5B+'\LBK=O\*(%G4W.K221<[EC@",>.,$L<<^U`'F0`'0#\J*]@M_AEH,
M,ZR2/>3J,YCDE`4\=]J@_K6G;>"O#EI,)8]+B9L8Q*S2#\F)%`'AE%?0<6B:
M3`VZ'2[*-L8REN@./P%68K2V@8M#;Q1MC!*(`<?A0!\]VEA>7S,EG:3W#*,L
M(8RY`]\"M.T\'^(;W?Y6DW"[,9\X"+KZ;R,].U>[T4`>-VGPW\0W._S8[>UV
MXQYTP.[Z;-WZXZU>B^%FJ$'SK^S0]@FYOY@5ZM10!YE%\*)60^=JZ(V>`EN6
M&/Q85H6WPKTQ(0+J_NY9<_>B"QKCZ$-_.N]HH`Y6V^'?AR"'9):RW#9SYDLS
M`_\`CI`_2M2'PQH4$*Q)I%D548!>%7/XD@D_C6M10!432]/C0(EA:JHZ*L*@
M#]*LJJHH15"JHP`!@`4ZB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`*@O+*UU"U>UO;:&YMWQOAFC#HV#D
M9!X/(!_"IZ*`,M?#>A(@1-%TY548`%J@`'Y5HQQQPQ)%$BI&BA511@*!T`'8
M4^B@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
(H`****`/_]DH
`


#End
