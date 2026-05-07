#Version 7
#BeginDescription
Version 1.1   01.12.2005   th@hsbCAD.de
   - user info on current group status added
Version 1.0   01.12.2005   th@hsbCAD.de
   - creates labeling of beams and sheets dependent from the
     name of the entity
   - names must match name list (not case sensitive)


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
//basics and props
	U(1,"mm");
	String sArMode[] = { T("from scratch"), T("keep existing")};
	PropString sMode(2,sArMode,T("Mode"),1);
	int nMode = sArMode.find(sMode);
	
	//PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	//PropInt nColor (0,171,T("Color"));
	

	String sNameList[0];// = {"FACTORY RIGID", "LOOSE RIGID", "LOOSE STUD", "LOOSE PLYWOOD"};	
	String sLabelNameList[0];// = {"FR", "LR", "LS", "PLY"};
	int nArColor[0], nColor = -2;
		
	String sArNY[] = {T("No"), T("Yes")};
	PropString sUpdate(1,sArNY, T("Update from xml"),1);
	
	String sPath = _kPathHsbCompany + "\\hsbName2Label.xml";
	
	if (sUpdate == sArNY[1])
		_Map.readFromXmlFile(sPath);

	for (int i=0; i<_Map.length(); i++) {
		if (_Map.hasString(i)) { //&& (_Map.keyAt(i)=="Key")
			sNameList.append(_Map.keyAt(i));
			sLabelNameList.append(_Map.getString(i));
			nArColor.append(_Map.getInt(i));
		}
	}
	
		
		
//on insert
	if(_bOnInsert){
		showDialog();
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of beams and/or sheets"),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			_GenBeam.append((GenBeam)ents[i]);
		//_Pt0 = getPoint();
		//return;
	}
	
// restrict color index
	//if (nColor > 255 || nColor < -1) nColor.set(171);


// get all groups
	Group grAll[] = Group().allExistingGroups();
	String sCurrent = _kCurrentGroup.name();
	if (sCurrent == ""){
		reportNotice("\n" + T("Set group current at floor level."));		
		eraseInstance();
		return;
	}	

// collect first level groups
	String sFirstLevel[0];
	for (int g = 0; g < grAll.length(); g++){
		String sNamePart = grAll[g].namePart(0);
		if (sFirstLevel.find(sNamePart)<0)
		 sFirstLevel.append( sNamePart );
	}
	
// collect all genbeams
	GenBeam gb[0];	
	for (int g = 0; g < sFirstLevel.length(); g++){
		GenBeam gbGr[0];
		Entity ents[0];
		ents = Group(sFirstLevel[g]).collectEntities(TRUE, GenBeam(), _kModelSpace);
		for (int s = 0; s < ents.length(); s++)
			gb.append((GenBeam)ents[s]);	
		
	}
	
// find existing labels of all sheets
	int nAllPos[0];
	String sAllLab[0];
	
	for (int g = 0; g < gb.length(); g++){
		if (nMode){
			String sMat, sLab,sSub;
			sMat = gb[g].material();
			sLab = gb[g].label();
			sSub = gb[g].subLabel();
			int nPos = gb[g].posnum();	
			if (nAllPos.find(nPos)<0 && sLab != ""){
				nAllPos.append(nPos);
				sAllLab.append(sLab);	
			}
		}
		else// erase all labels
			gb[g].setLabel("");
	}
	
	
// write labels for current group
	GenBeam gbSS[0];
	gbSS = _GenBeam;
	//removed code for sheets based on current group
	//Entity ents[0];
	//ents = Group(sCurrent).collectEntities(TRUE, Sheet(), _kModelSpace);
	int nNotNumbered;
	// loop over all sheets
	for (int s = 0; s < gbSS.length(); s++){
		//Sheet shC = (Sheet)ents[s];
		String sMat, sLab,sName;
		sMat = gbSS[s].material();
		sLab = gbSS[s].label();
		sName = gbSS[s].name();
		sName.makeUpper();
		int nPos = gbSS[s].posnum();	
		if (nPos < 0){
			nNotNumbered++;
			continue;	
		}
		
		int nIndex = sNameList.find(sName);
	
		if (nIndex != -1){
			String sCode = sLabelNameList[nIndex];
			// check if label on same posnum exists
			int nPosIndex = nAllPos.find(nPos);	
			//reportNotice("\nTry to label:" + nPos + " " + sMat + " Index:" + nPosIndex );
			if (nPosIndex > -1){
				gbSS[s].setLabel(sAllLab[nPosIndex]);
				gbSS[s].setColor(nArColor[nIndex]);
				//reportNotice("\nLabel found:" + 	sAllLab[nPosIndex]);
			}
			else{
				int nFreeLabel = 1;
				while(sAllLab.find(sCode + nFreeLabel) > -1 && nFreeLabel < 5000)
					nFreeLabel++;	
				
				gbSS[s].setLabel(sCode + nFreeLabel);
				gbSS[s].setColor(nArColor[nIndex]);
				sAllLab.append(sCode + nFreeLabel);
				nAllPos.append(nPos);
				//reportNotice("\nLabel added:" + 	sCode + nFreeLabel + " for posnum " + nPos);
			}
			
		}
	}
	
	if (nNotNumbered> 0)
		reportNotice("\n\n****** " + scriptName() + " ******" + "\n" + 
					+ T("Missing user input") + "\n" + 
					nNotNumbered + " " + T("entities are not numbered!") + "\n" + 
					T("Please add numbers and call comand again"));

	
	eraseInstance();
	
/* Display
	Display dp(nColor);
	//dp.dimStyle(sDimStyle);	
	dp.draw(scriptName(),_Pt0,_XW,_YW,0,0,_kDeviceX);	*/


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``0#`P0#`P0$`P0%!00%!PP'!P8&!PX*"P@,$0\2$A$/
M$!`3%1L7$Q0:%!`0&"`8&AP='A\>$A<A)"$>)!L>'AT!!04%!P8'#@<'#AT3
M$!,='1T='1T='1T='1T='1T='1T='1T='1T='1T='1T='1T='1T='1T='1T=
M'1T='1T='?_$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`2P!>P,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/OZ@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`(+N\MM/MWN+ZXBM[=,;I9G"*N3@9)XZD5G5K4Z,'4JR48KJW9?>RH
MPE-\L5=F9_PF'AW_`*#^E?\`@9'_`(UQ?VQE_P#S_A_X%'_,V^J5_P"1_<QR
M>+?#\CJD>NZ6SL<!5NXR2?3K3CFV`D[*O"_^)?YB>%KK5P?W,MZAK&G:3Y?]
MJW]K:>;G9]HF6/=C&<9/.,C\ZWQ&,P^&M[>HHWVNTK_>1"E4J?!%NW9%+_A,
M/#O_`$']*_\``R/_`!KG_MC+_P#G_#_P*/\`F:?5*_\`(_N9H6&I66J0M-IE
MW;W4*ML+P2*Z@]<9!Z\C\ZZZ&)HXB//0FI+:Z:?Y&4Z<Z;M-6]2U6Q`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!2T_6-.U;S/[*O[6[\K&_P"S
MS+)LSG&<'CH?RKFP^,P^)O["HI6WLT[?<:3I5*?QQ:]47:Z3,I:AK&G:3Y?]
MJW]K:>;G9]HF6/=C&<9/.,C\ZYL1C,/AK>WJ*-]KM*_WFD*52I\$6[=D4O\`
MA,/#O_0?TK_P,C_QKG_MC+_^?\/_``*/^9I]4K_R/[F:%AJ5EJD+3:9=V]U"
MK;"\$BNH/7&0>O(_.NNAB:.(CST)J2VNFG^1E.G.F[35O4M5L0%`!0`4`%`!
M0`4`%`";AN*\Y`STX_/\*=M+D\ROR_U_7]=1:104`%`!0`4`%`!0`4`%`'`_
M%/4K*X\!ZM';WEO)(WE85)%)/[U.V:^7XIQ-&>558PFF_=ZK^9&^48O#U,9"
M,)IO71-=F<=X'\">$]8\+V%[K-QLO9=_F+]J"8P[`<=N`*^?R3(LKQ6!A6Q,
MK3=[^];9M;>AW9CGBPN)E1]I%6MHVK[)G2V_PW\#VT\4T5V`\3!US>#J#FO8
MI\.9+3DIQEJM?B.&7$D9*SJQ^]?YG-?':\MKO^P/LEQ%-L\_=Y;AL?ZOKBO'
MXZK4ZGL/9R3MS;/_``GI</UZ57VGLI)VML[]SH?^%8^!?^?K_P`G17J_ZL9)
M_-_Y.>=_K*O^?L?O7^9Q&M:3:_#7Q/HVI:%JKW&F-(IE1)D>7"D;U(&`05/'
MXYQP3\WC<)2R#'4<1A:O-3;5[-.6CU5E9--;?C;2_K8/,*.:TITHN+DET=UY
M/KU/:=9\7:3H>F7%_<7<<L<`!,<#J[MD@``9]37Z+C,VPN#H2KSDFET33?;1
M7/GL+5HXJJJ-&<7)^:]3PCQYXWU;Q=:QS&$6FAF4I#")`6D8`<MSD^W&!TY(
M)K\QSW.\5F<%.W+1O9*^K:ZOJ_+2RVU:/JL#0P]"HZ2DG42N_)/\CZ&_MC3O
M^@A:?]_E_P`:_6/KF'_Y^+[T?&_7\+_S\C]Z_P`SP[4$U3XC>,9[?5KQ].T6
M`OY;2`HGEJV%P"<%VR,G/J>@`K\TQ$<3GN8RIXB?LZ4;VOHK)Z6N[.3[W\]D
MD?21S'`8'"QJQJ1;E_>6KZZ]E_6X[4K5_AIXET>XT#6IKS1II0&M8YA))C(W
MJ4&%;()(.!R>Q`)K$TI9!C:-3"5G.DW\*:;\U963O?1V6OG9NL/C\-F5"HVX
MWBKMW5EV;?3;7R1[?_;&G?\`00M/^_R_XU^D_7,/_P`_%]Z/F?K^%_Y^1^]?
MYA_;&G?]!"T_[_+_`(T?7,/_`,_%]Z#Z_A?^?D?O7^9'/K^E6T32S:C:A%])
M02?8`<D^@')H^N8>Z3J17_;R7ZF=;-,'1@ZDZL;+SN_DE=M]DDVWHM2A_P`)
MMH?_`#]2_P#@-+_\371S4O\`GY#_`,#A_P#)'E?ZVY7_`#3_`/!57_Y`/^$V
MT/\`Y^I?_`:7_P")HYJ7_/R'_@</_D@_UMRO^:?_`(*J_P#R`?\`";:'_P`_
M4O\`X#2__$T<U+_GY#_P.'_R0?ZVY7_-/_P55_\`D`_X3;0_^?J7_P`!I?\`
MXFCFI?\`/R'_`('#_P"2#_6W*_YI_P#@JK_\@'_";:'_`,_4O_@-+_\`$T<U
M+_GY#_P.'_R0?ZVY7_-/_P`%5?\`Y`/^$VT/_GZE_P#`:7_XFCFI?\_(?^!P
M_P#D@_UMRO\`FG_X*J__`"`?\)MH?_/U+_X#2_\`Q-'-2_Y^0_\``X?_`"0?
MZVY7_-/_`,%5?_D`_P"$VT/_`)^I?_`:7_XFCFI?\_(?^!P_^2#_`%MRO^:?
M_@JK_P#(!_PFVA_\_4O_`(#2_P#Q-'-2_P"?D/\`P.'_`,D'^MN5_P`T_P#P
M55_^0#_A-M#_`.?J7_P&E_\`B:.:E_S\A_X'#_Y(/];<K_FG_P""JO\`\@'_
M``FVA_\`/U+_`.`TO_Q-'-2_Y^0_\#A_\D'^MN5_S3_\%5?_`)`\G^"FMV.C
M?VY_:,K1^;Y.S;$[YQYF?N@XZBOSO@%Q7UCFDH_!O)+^;NU<^PXLS;"Y=['Z
MRVN;FM:,I;<M_A3MOU^1ZQ_PFVA_\_4O_@-+_P#$U^B<U+_GY#_P.'_R1\?_
M`*VY7_-/_P`%5?\`Y`\G^-6MV.L?V'_9TK2>3YV[=$Z8SY>/O`9Z&OSOCYQ_
MV?EDG\6TD_Y>S=C[#A/-L+F/MOJS;Y>6]XRCOS6^)*^W0U_^$/\`AU_SUO\`
M_OF;_P"(KV?]3LG_`)U_X-C_`)GA?\1#PG\\O_!57_Y`Y+Q!%I_@35].U3P/
MJ=P^7)>WN4=>AZ9PNY"#@CJ/7GCYG.<NAP]7I8O+ZR=WMS1EMWY7\+6FNOGK
MI]#DG$.$S]5,/"[<5?6$X[_XHK7T^X]%\>>.5D\,RQ>%Y+IK^Y(C^2V<-&A!
MW')'!P,9'(SQZCZWB7'5*67<V$DG*=E[K3DDTV]$VUHK7MHWT9X^39SEV+QS
MPSG9QO\`%&44VFE9.22;N]$GKYJYY]HW@31[JRDG\2:Y<Q7\R%ECAM9'\MSS
MEV*_-SU`Q_O=Z^>P?!,*E-SQF)BIM;*<'9^;YM?-*W^(NKXC95&7+1YK+_IU
M5_#W-/ZT-;X8^+$\*ZI?:!K-RTMLWS0S1AW5&`Y`4KNP1[#&WISQIPSB9Y=C
MIY1B9Q=]FI)Q32OOMJO-6:M:[T]#,<SP=?+5G--M4^ON2YOBY?AMS;^6VNVI
M[*FMZ9(BNFH6NUAD9E4?UK[EXN@G9S7WH\>&982I%3C5C9Z[H9<>(-+M86ED
MOH"J]1&V]OP5<DU4,30F^55(_P#@27YLSQ&;8/#TW5G432[>\^VT;M_)>>Q1
M_P"$VT/_`)^I?_`:7_XFMN:E_P`_(?\`@</_`)(\S_6W*_YI_P#@JK_\@'_"
M;:'_`,_4O_@-+_\`$T<U+_GY#_P.'_R0?ZVY7_-/_P`%5?\`Y`/^$VT/_GZE
M_P#`:7_XFCFI?\_(?^!P_P#D@_UMRO\`FG_X*J__`"!=TOQ!IVL2RQ:;.TDD
M*AG!B=-H.<?>`ZX/Y&CF@](SB[=I1=O6S=MCOR_.L'F,Y0PS;<4F[PG'?;XH
MKL_N-.@]4*`"@`H`*`"@`H`*`"@#S;XFV^N1^"-4;4-1TZ:V'E;DAL7C8_O4
MQAC,P'..Q_K7C\83PSR:LJ<))^[O)-?%'IRK\SNRN_UJ%_/\F<?X-\-^.+_P
MW97'A_7K>UTY]_E0O*P*X=@>`A[@GKWKXC)LMSJM@H5,)74:;O97>FKO]E];
M]3U<7B,'"LXU87E_P/4ZW1/#/Q"L]3@FU#Q'926R;MR/OF!^4@?)A,\X_B'K
MST/TN49=F]#&0J8^LITE>Z4G=Z.V\;;V9Y^)Q&$G2<:,+2Z.W_!.5^-L6I1?
MV%_:UW:7&?.V?9K5H=O^KSG,CY[>GXUY?B'*B_J_LHM?'NT_Y>T4=61W_>7\
MOU(+^#XI:993WEY->);VZ&21A<1-M4=3@$FO+KPXFP].56HY*,5=^]%Z?)G1
M!Y=.2C%*[\F-\(^&]5^(\B:EK&O6]Q'9-@6UR&F*DX^]&&7"MCJ#SM]JWX?P
M$L[K1Q695?:4X;PO[WET:2>][.]K>:C&UXX*+IT(\K?7I_P?T/6K[1M<U*V:
MUU"_T2>W<@M%)I4C*V"",CS^>0*_4J]/+Z\'2JTI2B^CDK:._P#(?.PG4IOF
M@[/^O,\W^,MMJ=MI.DKJ5W8S0K*RQI:VC0;<+[R-Q[8%?!<?_5UA:,:$7&S>
M[3Z>44>UDG-[2;;Z'J/V3Q+_`-!;2/\`P62?_)%?H?M,'_S[E_X&O_D#P[2[
ME>^L/%4UC<Q6VL:4DSQLJ,NGR(0Q'!#><V.>^#CT/2N;&>QJ8>I##QE&;BU%
MN2LG;1OW.C+I/EG%SU5]?3[SQ_7+'Q/X&U:VUOQ*EEJS,4CBNYV>=8&!+`*N
MY"",$CMZ'.:_+:E+%Y+C88[-H>WAM=2U3U:Y6UHTU?X6NB:;NOHX2HXNDZ.&
M?(^UOS_+<]72]\02VNFW5OJ>E207VTJ?[-D!"E"^?]?Z"OTK%8NA/`2Q6#BT
M[1DFVI)1<HW;246[1;=E*^FEWH_E\12KJ].G)1EM=IM?<I1]-UW-/[+XB_Z"
MNE?^"V3_`./UQ>RS#_G[#_P"7_RP\[V.:?\`/ZG_`."Y?_+3.UG3]>N+6.*7
M5--;$\4JJFGN"2DBL.L_3(`/U[5X'$.+QV$H02E&<Y3A:*BTW[\==:EK*3BG
MTNTFU>YG5RW,<9'V<Z\$DXR_ARWBU)?\O>\=?*YH+;^(F4%=5TK!&1_Q+9/_
M`(_7N4UCJL%4A5@TU=?NY;/_`+B&CH9HM/;4_P#P7+_Y:17">(H5&W4M*=R<
M*@TZ0$_^1Z\[-,=F&!IKV<HSJ2:48*#3>J3=W4LDKK5V5VHWO)7N&&S23UK4
MTO\`KW+_`.6DJV_B)E!75=*P1D?\2V3_`./UZ--8ZK!5(58--77[N6S_`.XA
M#H9HM/;4_P#P7+_Y:17$?B.%`5U+2W<D`*-.D&?_`"/7!FF,S'`TE*FXU)MI
M**@U>[2W=2R2ON[*]E>[1<,-FDGK7II?]>Y?_+21+?Q"ZAEU72L'_J&R#_VO
M7;1>-K4U4IU86?\`T[DG\TZB::V::33T:N0Z&:)V=:G_`."Y?_+2OJ+>(["S
MGG74=*D:)&<(-.D&<#/7S^*I2QE.O2ISE&7/**M&#3Y;KF=W-J-HW=VK7LDG
M)I.Z=',E*\ZT.5;_`+N2?HG[5ZOT=M[#S!XI3&[4M((S_!ILAQ[_`.O%>C/&
MPI6<\-)J_P!FI%M>;3IQNE_=YI=HL]-1OL_P_P""*L?B$OL&LZ0'QG:=,E!Q
M]//JZ>:954JJ@E)3:ORN:4K=U%P3MYVMOV$X32OT_KS)/LGB7_H+:1_X+)/_
M`)(KM]I@_P#GW+_P-?\`R!-I=P^R>)?^@MI'_@LD_P#DBCVF#_Y]R_\``U_\
M@%I=P^R>)?\`H+:1_P""R3_Y(H]I@_\`GW+_`,#7_P`@%I=SR7X)1:E)_;O]
MD7=I;X\G?]IM6FW?ZS&,2)COZ_A7YIX=RHQ^L>UBW\&S2_F[Q9[^>7_=V\_T
M/6OLGB7_`*"VD?\`@LD_^2*_2_:8/_GW+_P-?_('@6EW/)?C;%J47]A?VM=V
MEQGSMGV:U:';_J\YS(^>WI^-?FGB'*B_J_LHM?'NT_Y>T4>_D=_WE_+]2&\M
M?BI86LMS<27HAA4LQ2>)R`/922?PKS*U+B>C!U)N5EYQ?X)W-X2RV;45;[F)
MX3\+ZI\1&BU35_$-M=):G/V6X+SF,YQAHPR[0P7.0><?6M^'\NEG-:.+S&K[
M2G'>'-[W97NFHIVOHG=*WFIQN(C@XNE0ARM];:?\']#V'[)XE_Z"VD?^"R3_
M`.2*_5_:8/\`Y]R_\#7_`,@?-VEW/.[SXJ:GIV@65Y>W&G)JMU&LJZ<MBY*J
MPRK%_.QM(P?7G&,@X^)XCSJID^(JT%.+E&4DH\C;LF[-R4TM5;9==M[/#95F
M>(J*<*T/9O7^'*]NU_:;K:]DNMK6)?!?AK7=(2^\5:U>6]OJ-\I+K<V<DTH4
MMG&Q'7YF(7"`$_=`P217G9'E>.H<^98B:C4GOS1<G:]]E*-FW;2S>R5M4=F;
MSQ->4,-E\XQC'^:+E=^O/&R2WOZW.NT8^)I]&TV<W>F1"6WC<Q_8'=H\J#@G
MSP#CID=?2O9GB<WM&LU%QE9OEBVU?5MIU%=+^ZY2>EHOIX$<OS'#+ZO#$4VH
M:)NE+6VG_/WJ:"1>(')5-7TDLO5?[-DR/J//K?#XC$XB4H4J\'*-KKDDI*^U
MXNI=7W5TKK5:`\/FJU=:G_X+E_\`+1_V7Q%_T%=*_P#!;)_\?KI]EF'_`#]A
M_P"`2_\`E@O8YI_S^I_^"Y?_`"T8\/B"/`;5M*!/0?V;)D_0>?7/7K8K#N*J
M5H)RV7LY-OJ[)5+NRU=EHM=AK#YJ]JU/_P`%R_\`EI1U:Z\2Z7I6H7XO=+=;
M."2?:VGR+OVJ3@?OSCIWKBJXS-84JE=**A!-WE!IRLF]$JC=NGO<K79G+F$L
MSP>%J8GVU-\D7*WLY:V5[7]K_F2:#]M/B;7?[3GMYIHH+:(-!"T2X'FMT+MS
M\Y[]J]?!X:M&=3$UIIMVAI%KX5S7UE+?GM\O,PRNK7>:XJGB&FXPI:Q3BK-U
M'LY2_/Y'3UWGTH4`%`!0`4`%`!0`4`%`'G'Q4UC/@K4+6ZT^_MY;CR_+9H?,
M0[9$)W/&65/;>5ST&37B\6X>V35YQDFERWUL_CCLG9OY)VZV/:R["6K*I"<9
M);ZV>J>RE9O_`+=3MUL3_"K5K"+P3H]K+?6R71,BB%I5#Y,KX&,YYR*CA*A5
M>34IJ+M[VMM/BD9YEAJTJ\ZD8/E[V=MNYZ!7NGDGB_Q^_P"9>_[;_P#M.OSO
MC[_F'_[>_P#;3WLC^W\OU/9V4,"K`$'@@]Z_0VDU9G@['B^K6Q^%/CFWU.T>
M5?#^J%O/A1!A.22H`X`4D%>AQD<\Y_.\73_U<S2.)IM^QJ7NDEIY6\KIQZVN
MN]_?I2^OX9TY?'';^O/J>S0S1W$,<UO(DD,BAT=""K`\@@CJ*_0X3C.*G!W3
MU31X+3B[,\G^//\`R"-(_P"N[?\`H-?"\=_[O2]7^1[62_Q)>AZW7WAXAX=+
MK^O_``T\7:I+K$5WJ.E7;?)([L5(SE2KD'E02"O`_(&OS6>/Q^0YA5EB%*I3
MELVW;RLVMTG9K_@,^A5"AC:$53:C)?UMY]QOC'QPWQ'M[+0?"5E?@S3AIS(N
MT$#[H.TGY<G<<]-H-+.,[>>PA@<OA+5ZW_"]F].KOM9,,)@_J3=:NUHM/Z?4
M];2Q33(-`L8N8[9A"OT6%P/Y5^E8+#QHX9T%M&*7R3BCP*DW.;F^KN:=N/+7
MR2V3&``3U(['_/I7FY8O84_J,I7=)))O=QM[K?GHTWM*49-)?"G/5\W<@N/F
M4N1@"1%'X.,_K_*O(S2]6#KM62JT8Q](UH7?E>5U;^ZG?6RTAIIY/\B>'$;/
M%D_*=PSZ'_)'Y5[&`M0G/!W;Y7S*_P#+)MI)[6B^:*2^&*BFMF\Y:I2(V^=F
M<K@*RHI_$9_7C\*XZR=:I/$2C91E"$7O=*<7)KJKR]UKKR)ZJUJ6BM_7]?YD
MD0\MFCSD#YESV!/3\/\`"NS!1>&J3PCE=?%&^Z4F[Q\U%Z*UDHN,;:7<RU7,
M,?YV+9&$8*,?49KEQ+=:HZM](2A%>KG!R;?K9)6T:E=N]HU'16)(_D=D)&/O
M#\>O^?>NW#-TJT\.WI\2[VDW=>=I=5;2235U=P]4F4-8^?2]3;(PEO(HQ_N\
MUM@&ZV/]K?2#Y5ZOE<FWZV25M&I7;O:*EI&QIUTB$95888`CT(K.K1IU8\E2
M*:[-7&FUL1?9PK;HG9#_`'0<J?P[?ABO/>5JG4]KA9NF^U[P?ER/1=WR<K;U
M;*Y]+25Q<RH1E5=?5>"/P_\`KUHYXVE-<T5./=>ZU_VZVTUY\RMV86B_(!.@
M)#Y0CL_'Y'H?PHCF=!2<*UZ;7\RLOE+X9>?*W;9V>@<CW6I\Z_##QUIW@K^U
M?[5ANI?M?E;/LZJV-N_.<L/[PK\QX8SS#Y3[7VZ;YN6UK=+]VNY]/F."J8GE
MY&E:^_R/0?\`A>GAW_GRU7_OU'_\77U?^O.7_P`D_NC_`/)'F?V-7[K\?\CF
M_C9?1ZIIWA*^MU=8;J&69`X`8!A$1G'?FO'XUKQQ%'"UX;24FK^:BSJR>#IS
MJP?2R_,]RK]+/GCP_P`3Z;<_#7QM;^([$R_V->SYF2'C&[):/&<'C+#.!GTQ
MFOS;,\-4R',XYA2O[*;U2\]XVOKW6ROVM<^@PU2.-P[H2^)+3]'^C.T^(7CU
M?#OANUN=(D0WFIKFU8IN`3`)?TX#+C/<C@C-?1<09\L#@XU,._?J?#I?2VK[
M:75O-[-7.'`8+VU9QJ;1W_R/)?`?B7P]X8O([_5[>]O+SRBG^I1A`01L*$O_
M`'1C.`1T'&:^)R?.,%A:[QF-YZE65[MI.SONFY7;?5O7H>SB\+5JP]E2M&*^
M6GW'INF_$[3O&.O:7HVFVUW#'-(99))T7.8QO51ACC)7);G[N,?-N7['!\48
M7,L53PE&,E?6[2^SJEHWVW^5M;KRIY=/"TI59M-K16\]'T_#YWTL^XT#_D!:
M7_UZQ_\`H(KZ7#?P8>B_(\_$?QI>K_,MNT<GR@>8<?P_P_CVK@Q%;"8NU.,?
M:NS^&UX[:\UURO:UI*3M>/PMJ4I1UV(1%=!"/,&,],_-C_>Q_3\:\M8/.O9.
M/M5:^UUS\O\`U\]FDM.G(Y7U]KKI?-3OM_7I?]?D2HT41VE?+..K=_Q[_P`Z
M]+#UL'A'R2A[.5MY=5YSNU)][R<NK6MW#4I:[_UV,SQC_P`BCK__`%X3_P#H
MMJWS?_D7U_\`!+_TEGC9]_R*\3_U[G_Z2R'2O^1K\0_[EM_Z"U>C3_A2_P`;
M_P#2*9P9?_R/,9_@H_\`N0Z"@^D"@`H`*`"@`H`*`"@`H`@N[.VO[=[>^MXK
MBW?&Z*9`ZM@Y&0>.H%9U:-.M!TZL5*+Z-77W,J,Y0?-%V9&FE6$>GMIR65LN
MGNC1M:B)1&5;.X%<8P<G([Y-5AX1PJBL.N3EU5M+==+;:ZEJM4C4552?,M4[
MZW6SOY&/'X&T:TD1]*BN=-$9#)#I]W+;PJP[^2C",^^5(/?->D\SQ$U:JU._
M645)_P#@37-]S5NECOEG&*J)JLU.^[E&,I6[<S3FO*TE;I836/"KZI"IDO(+
MJYB_U)U2QAN8DSC=E5"-R!V8<@9SC!X:M'`XEKZWAXR2^]>CES)=+Z/]2*&-
MI4Y6E3M'KRRE%_>W)??%Z=MR_')KD<:)+;:=-(H`:5;AX@Y[D)L;;GTW-CID
M]:Z''#-W3DEVLG;YW5_6R]$92CA&VXRDEVLG;ROS*_K97[+8S[B]BU/?:>)?
M#-T((7RCS01W<4C#(R@0LP&"<%E4X/0'BL\3EF'Q$$I2A46]FMO7F25^FC?W
M&WU;D2GAJ\6WTNXM>O,DO51E+7RU'MXK\,Z%%%:W>HV.D1A?W4%X19Y7_95]
MN1]*TP^4U^3DPU*\5_(KI?\`@-T@AE>.Q%Y4J;J=W'W_`+W&_P")KW^E6&JH
MB:I96UTB'*K<1*X4^V17G5\+0Q"2KP4DNZ3_`#."%6=/6#:]"W6Y`UT61&21
M0R,,%6&01Z4G%25GL"=M416EG;:?;I;V%O%;VZ9VQ0H$5<G)P!QU)J*5&G1@
MJ=**C%=$K+[D5*<IOFD[L@O_`/CZTO\`Z^#_`.BI*ZJ7PS]/U1#Z$\^8V5HR
MJN_R9/Z?7'/'UKY_-'*A.-:BXQG/]W=[W?PM+[;@[OENM'-W6M]8:JSZ:C;A
M!';QJN<"2/D]3\PK'-:$</@*=&%VE4HZO5O]]#5OJWNWNWJ.F[R;\G^3%NY#
M;H)EP=ORD'WX_GBKSW%SR^DL=!)\KY6GVFU%6\U+E?\`AYENTT4H\[Y7_5AS
M((X40$G:5&3U/(Y-=%3#+"X.G0BV^5TU=ZM^_'5OJWNWU;;)3O)OU&W;^1&)
M@!E#C\^/YX_*L,]Q*P-!8]*\H-+Y3:C;TYG&377E75(JDN9\O]:#C&(841<D
M*R\GJ>1R?>MI82&#P=/#TVVHRAJ]V^>-Y-]92=W)]6VQ<W-)M^8R]E6UB^T,
MN?+[#J0>,?R_*N;B+'4\JPO]J3C?V6]MVI-1M?M=Q;6SY5U2'1BYRY%U*^K)
MY>AWZ\<6\F<=SM.37NY7AUA_94ENFK^;;NWZMW;>[;N]3*;O=FC5`%`!0`4`
M%`&$W@OPZ6W#0]-5L8XM8\?EC%>'5X<R^=3VT::C*UM$K6W^%IQO_>Y>;I>V
MATK&5TK<[^]C1X.T)"<:%I#KVS9Q@C_QWG]*RCDL*4FE1I3CTO%1DN]VDU*_
M2T8V6_-N/ZW5?VY+YLM7.D:1>V]O%J.E6KPVR[8HY[=66%>!@<$*,`=/05K.
MI@:E&/URAR*"VG!-07^)<T$K)-M2LEO:S2F,ZL&W"6_9[_J:BL&4,I!4C(([
MU[-.I"K!5*;3BU=-:II[-/L8-6T9#=V=M?V[V]];Q7%N^-T4R!U;!R,@\=0*
M56C3K0=.K%2B^C5U]S'&<H/FB[,I2^&]%FMX+>;2-/>WM]WE1-;(5CW')VC&
M!D]<5S2RW!SA&G*E%QC>RY597WLK:7ZFBQ%5-R4G=^;.9\/^#]&U'P/I6=)T
M[[7<:;%^_:V0MO:(?,3C.<G.:TS3(\O6(K4Z=""UDE[L=-7;IT*HXRM%QE*;
M>W5DOP_TW1;W3(?$EAI5M;S:DQN8P(4!MEVA`B$#Y1M7)QU9F/?%>=E6#P;@
ML92I1BY:K1::6LK+31:^;?<ZLPG5IU'AI2NHZ==>MW]^GDD:^A0SSZ'IVZ5`
M@MXQY90_W1C.&YX_G7BT\!F68P:J5HJ"=N1PE:RVYG&K'G4HM-QE>+YK2C=6
M65>4(59675ZW_P"`:S"X12S3P!0,DF,\?^/5Z]2&:TH.I4Q%)12NVZ4DDENV
M_;:)'.N1Z)/[_P#@'/:7<^(M7MYKF&_TNWC6YGA6-]/D=@(Y7C&3YPR3MST'
M6OIZ7L*=&G[>$G-P@W9J*O**;]UQDUJ]FVUW9@[W=MB[]D\2_P#06TC_`,%D
MG_R15^TP?_/N7_@:_P#D`M+N87BFPU^V\+:XSZIIAMUL9B\4>GR+D>6V0"9S
MM_+\#7!A<DRRH_J=&-2$*GNM*:<5S:>ZG!\MKWM'E5]T88ZC];PU3#U7I*+3
M:WLU;[_6YLZ5_P`C7XA_W+;_`-!:JI_PI?XW_P"D4SQ,O_Y'F,_P4?\`W(=!
M0?2!0`4`%`!0`4`%`!0`4`8?_":>&O\`H8=(_P#`V/\`QKM_LW&?\^I?^`O_
M`")YX]P_X33PU_T,.D?^!L?^-']FXS_GU+_P%_Y!SQ[A_P`)IX:_Z&'2/_`V
M/_&C^S<9_P`^I?\`@+_R#GCW#_A-/#7_`$,.D?\`@;'_`(T?V;C/^?4O_`7_
M`)!SQ[A_PFGAK_H8=(_\#8_\:/[-QG_/J7_@+_R#GCW#_A-/#7_0PZ1_X&Q_
MXT?V;C/^?4O_``%_Y!SQ[A_PFGAK_H8=(_\``V/_`!H_LW&?\^I?^`O_`"#G
MCW,6TN/`.G1F+2=4T;3H2=QBT_4%MD+?WBL;J"<`#.,X`]!77.&:5'>K"4GW
ME%R?WM-V\COJ9MB*SYJU3G?>5I/TO*[MY;$;:MH\5WYUC\0XHH5(*V<MW:S0
M].069?-()Y_UG?@@8%4J&(<.6>$N^Z4T_P`'R_\`DOXZE+,*$H<E2C!O^9.2
ME\DI<B_\`];O4EN?&D5O%OL_$7A6]E!QY,MX+4$>N\-)^6W\14PRV4G:=&I%
M=U'F_"T?S(ISP$W:HY17=6E^'N?^E$D?Q'TD1H+F>R$P`W^1J5JZ;N^UFD4D
M9Z$J#CL.E2\GKW]U.WG":?SM%J_HWZLF5+#W?)6C;I=23^:2:3[V;7FQNE^/
M_#OBK5+*UT345ENH+@[XGC>,G]U)]W<`'`QR5R!QZBG7RK%X.E*=:%DUO=/K
M'>VWSL3B<+*ARN4HN^W+*,OO46VOG;\&=:R":5@X^1!@<\Y/\N,<^YKY*K0C
MC<3*%:-X05EK9\[6K5M8N,6N62::YI6:,T^1:;LBE8FW4,VYDE16/_`Q_P#K
M_&O.QU64\!&%27-.%6C&3TO=5J>K2V<E:5M-&K:6*BK2T[/\F3,HDEPRY6,=
M_4C_``S^=>I5I0Q>)Y9QO&FGOMS25M.MU!N_2TU9MWM"?*M.HQ6_=;&8L\;J
MK$]^1_3!KDIU6\+["<N:=*<(2;W;4H--]+RBXR=MKVW315O>NNMQ[CS)54@;
M5&3^/`_K79B(?6,3&BTN2*;?GS)Q27E;FO\`]NVO=VE>ZKC!N$(20Y9'52?7
MD<_E7)!U8X14:[YITYPBWWM*+3]7%IRZ*5TKJS=:<UUU)&RTR@8P@W'^0_K7
M=4YJN+A!?#!<S[W=XQ2\K<S?_;MKW=H6D3,UR5K?P]J9PG[F!PQ9]H"A>3G_
M`'>?KW'6NC(E)2AAI[PDHZ:WM9Q^;BX\W9WM=)7RQ,IQCS4U=Z:-VTOKT>J5
M[+J[)M7NJ\7CCPS+&DB^(=*"N`P#7:*>?4$Y'T->J\LQD79TI?<R:=>%2"G%
MZ-7UNG\T[-/R:374?_PFGAK_`*&'2/\`P-C_`,:7]FXS_GU+_P`!?^1?/'N'
M_":>&O\`H8=(_P#`V/\`QH_LW&?\^I?^`O\`R#GCW#_A-/#7_0PZ1_X&Q_XT
M?V;C/^?4O_`7_D'/'N'_``FGAK_H8=(_\#8_\:/[-QG_`#ZE_P"`O_(.>/</
M^$T\-?\`0PZ1_P"!L?\`C1_9N,_Y]2_\!?\`D'/'N'_":>&O^AATC_P-C_QH
M_LW&?\^I?^`O_(.>/</^$T\-?]##I'_@;'_C1_9N,_Y]2_\``7_D'/'N1_\`
M"6^%@25\0:2N3D[;Z,9/KPU<"X;G%RE3H2CS-M\JE&[>[?+:[?5O5]RO;=V-
M_P"$R\/HN%\2:.Y']^\B!/X@_P!*S649U0IVIQ=1K^>#BWZR@K+Y4]MTWJ/V
ME-O73^OZZB_\)UX;0#?KNECMD7D;?R:K=/'4TG6PM1=-(.6O_;MY6\W%+O8+
MQ>TD9VD/+/X&\-Z;:1AY[[3H48L<+%%Y:"1S[@-@`9RS+G`W$;YVY2Q56E!:
MRE+Y*^K_`,O-KI=K7")12JRVC^+Z+_/ROULGLV3KIVN76GR3,1>AKVWC(X4+
ML651Z`,R-SU,IQT..&FU3K.DW\7O+\$_Q:?K)ES7M*2J)?#H_P`6OPNOD/T$
M%-'TH@\/:Q@KZ$(.?\^U<-"$J%2G4B_=J))KS46U)?)<LEK?W;6Y7S&(UJ37
M9O\`,T9AOVQ8R'^]]._^'XUMF$?;\N#:NIWYO\"^+UO=1MII)OI9XPT][L9'
MA+_D%W'_`&$+W_TJEKW\?_%7^&'_`*1$RCL;E<11A^-/^1.\0_\`8/G_`/1;
M5VY;_OE+_%'\T3/X61Z5_P`C7XA_W+;_`-!:N*G_``I?XW_Z13/G<O\`^1YC
M/\%'_P!R'04'T@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`0W
M#B/RV/9N!ZG!P*\K-,0L,J55]):+:[<))+U;LEW;21<%>Z'PQ^5&JD[FZEO4
M]S73@,(\)AXTI2YI;REMS2>LI6UM=W=EHEHM$A2ES.Y5OB(0K-@(SIDDXQA@
M<_E_*OG^)*D<'&-:;2A*=&[;M9QJQ=WTLXWNVU;E6Z=XZT5S:+HG^19A!"`M
MG<WS'/K7OX"G*-%3J7YI^\[]VEI;2R2M%=;+5MW;RD];+H0W3>2R.V!&Q`8_
MW2",$^W4?E7D9U66!J0KSLJ4Y14G_*U).,F]$HV4HMO6_LTNII37,K+=?U_7
MS)H4PFYL[W^9L_RKU<NHN%+VL[\]2TI7[V6ENBBK)+RN[R;;SF];+9$-TRPL
MLC<*Q56/88.03Z=_S%>9G56G@IPQ4](RE",GT5I*492OI%+WHWZN44[Z6TII
MR7*B6`93>05:3YB&ZCT'Y8KT<LCS4OK,HN,JGO-/1JZ]U-=&HV32TNF]6VW$
M]';L1W1$09CD!U*$^AQQ_4?B*\_.I0PBE6>BJ1<&^E[-P;Z+6\;[N4H1UTM5
M/WM.PV:*2!C/:+N/62$`?O.#TY`#=.3P<8/8CZ:,E)<L_D^W_`_KR?F5J52C
M)U\.K]XZ>]OM=I*6VK=FE9VTE&Q%*DT:R1-N1NAK.47%V9U4JL*L%4INZ?\`
M7]=A](T"@`H`*`"@`H`*`"@`H`XCX8LM[X6T2\$OF1V^G6]I#L(V`"*,R$$=
M6W@J><#R\``[L^3D_P"\PU.=[I1BEVV5_G?1]K6T=[^GFGN8B<+6O)M_>[?*
MVJ]>NEN@\0PB.T74H[>6:ZTPFXC6!2TC`#YT51]XLFX!3QDJ>"`1VXJ-H^U2
MNXZJV_FEWNKI+O;U.3#/WO9-V4M-=O)OM9]>UQV@%+GPUI31,KH]I$R.#D'Y
M`00?UK!T(XG`JFK:Q5GV=DXOU3LT^C2:"O>%>5^C?YEZW)DS,W&[@+G.T#_Z
M^?TKFRJ4\5S8ZKHY:*-[\J6ZNKIMRNVUHUR[\J,YVC[J,KPE_P`@NX_["%[_
M`.E4M?38_P#BK_##_P!(B8QV-RN(HP_&G_(G>(?^P?/_`.BVKMRW_?*7^*/Y
MHF?PLCTK_D:_$/\`N6W_`*"U<5/^%+_&_P#TBF?.Y?\`\CS&?X*/_N0Z"@^D
M"@`H`*`"@`H`*`"@`H`C\E?5_P#OL_XUQ?4*7>7_`('/_P"2*YG_`$@\E?5_
M^^S_`(T?4*7>7_@<_P#Y(.9_T@\E?5_^^S_C1]0I=Y?^!S_^2#F?](/)7U?_
M`+[/^-'U"EWE_P"!S_\`D@YG_2#R5]7_`.^S_C1]0I=Y?^!S_P#D@YG_`$@\
ME?5_^^S_`(T?4*7>7_@<_P#Y(.9_T@\E?5_^^S_C1]0I=Y?^!S_^2#F?](/)
M7U?_`+[/^-'U"EWE_P"!S_\`D@YG_2#R5]7_`.^S_C1]0I=Y?^!S_P#D@YG_
M`$@\E?5_^^S_`(T?4*7>7_@<_P#Y(.9_T@\E?5_^^S_C1]0I=Y?^!S_^2#F?
M](/(0XSOXZ?.>/UI/+J+:;<M-O?GZ?S!SL/)7U?_`+[/^-/ZA2[R_P#`Y_\`
MR0<S_I"&W1AAMQ&<X+&HJ99AZBY9\S5T]9SW3NG\6Z:379JXU-K87R5]7_[[
M/^-7]0I=Y?\`@<__`)(7,_Z0&!#UW_\`?9_QI2RZC)6DY/\`[?GTV^T'.T'D
MKZO_`-]G_&G]0I=Y?^!S_P#D@YG_`$@,"'KO_P"^S_C2EEU&2M)R?_;\^FWV
M@YVA'2.-=SNRJ.YD(_K3^H4N\O\`P.?_`,D',_Z0GDQRQD!F9&&,B0\_K2EE
MU&2<9.33_OS_`/DAJ;6J_(J?V);?\];[_P`#9O\`XNM_J\.[_P#`I?YE^WEV
M7W+_`"(H_#UM'--(+C4")<'8;V7"D#&1\V>>.I/2K=&#BEKI_>E_F84^:G4G
M43^*VG+&R:5KKW;ZJU[M[*UM;R_V);?\];[_`,#9O_BZCZO#N_\`P*7^9O[>
M79?<O\@_L2V_YZWW_@;-_P#%T?5X=W_X%+_,/;R[+[E_D']B6W_/6^_\#9O_
M`(NCZO#N_P#P*7^8>WEV7W+_`"#^Q+;_`)ZWW_@;-_\`%T?5X=W_`.!2_P`P
M]O+LON7^0?V);?\`/6^_\#9O_BZ/J\.[_P#`I?YA[>79?<O\@_L2V_YZWW_@
M;-_\71]7AW?_`(%+_,/;R[+[E_D']B6W_/6^_P#`V;_XNCZO#N__``*7^8>W
MEV7W+_(/[$MO^>M]_P"!LW_Q='U>'=_^!2_S#V\NR^Y?Y!_8EM_SUOO_``-F
M_P#BZ/J\.[_\"E_F'MY=E]R_R([?P[86D$5O:_:H8(5"1QQWDRJB@8``#8``
M[5,<+3A%1C=)>;_S'+$U)-RE9M^2_P`B3^Q+;_GK??\`@;-_\75?5X=W_P"!
M2_S%[>79?<O\B:");73[:"V4A518T&?NC&.OL/Y5Y?M:BRZE"GK.:C%:V:NE
M>5_[L;RMI>UD[M!)\U1REYLEC00R%$XC89"_W<8&![?_`%ZVPN'6"Q#H4M*<
MES*.RAR\L6HVT47H[)*TN9W?-:,2?,KO<Y3P&9XI-?@N+AIHWU&XN801CR5:
M>5/+'K\T3/G_`*:8QQD_5YIRM4I15FHQ3\VHQ=_NDE\O,WJ<DL/2G&-FN:+\
MVG>_W24;?W;]=.QKR3E,/QI_R)WB'_L'S_\`HMJ[<M_WRE_BC^:)G\+(]*_Y
M&OQ#_N6W_H+5Q4_X4O\`&_\`TBF?.Y?_`,CS&?X*/_N0Z"@^D"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`Z4`<WJUZMU*$
MB.8X^,^IH`ET.Z\N1K=S\K\K]:`-^@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M
M;C?L;/RQJ%`'K@9/]/SKP,IB\0J=9R]VG%12Z-N,6Y/S7PJR3C[]V^:T=9^[
M==R6928\HNYT^91TR?3/;T_&O1S&E.5!SI1YIP]Z*T5VNB;^'F5XM]%)WNKH
MB#L[/8XWP_$8[JPOH97"S7VHVCQ`X60&XED5CZE?*8#/02-ZU]'6K0K47RZK
MEI23_P"W(KY7YDWZ(ZL/*^%JT9+9J2?56?*TO)\R;[\J[';5Y1QF'XT_Y$[Q
M#_V#Y_\`T6U=N6_[Y2_Q1_-$S^%D>E?\C7XA_P!RV_\`06KBI_PI?XW_`.D4
MSYW+_P#D>8S_``4?_<AT%!](%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`!(`R>`*`,#4M5\W=#:MB/HS#O_\`6H`@T[3C>-N;
M*PKU/K["@""YA>QN2A.&0[E;U]#0!TUI<"ZMTE7N.1Z&@">@`H`*`"@`H`*`
M"@`H`*`"@`H`*`,[1R]QI-C,TA5I8$D8*`!D@$]O4UY&!P#HX>$*-1QC:]DH
M6UU?V>K=VWJWJ]3>NTJDE;9E)7N[CQ)?V8OYXK>"SMY55$C^\[S!B25/9%_*
MO?HTE0PL9S]^3E)7?9*-E[O*NKZ7.=N\K+0BU72(M.\-W`M)9D>RD;4$D#`,
M9!(96!('W6)96`QE68<9K;"U>:O&/*K-*%K:)6Y59>2LUV:3.[+I<N(C!JZG
M[KO_`'M+^JO>/:23Z'F?Q2T?^W_B3HNF>=Y'VJT1/,V[MOSR<XR,_G7Y3Q1@
M_KN<T<->W-%*^_67H>GEM7V.$G4M>S_1$&M?!+^Q]&U'4?[=\W[';R3^7]DV
M[]JEL9WG&<5U8;P[]O6A2^L6YFE\'=V_F(>>65_9_C_P#J_AQX,_X1'Q#KD'
MV[[3Y<42[O*V9W9/J?2O8X?X<_LJ52M[3FN^6UK;*,K[O^:WR/!J\0?VAC*N
M!]GR^R4'>][\_-I:RM;E[N]^AQ%AX`_X3CQ;XO\`^)C]C^QW[_\`+'S-^Z23
M_:&,;?UKY"AD']KYAB_WG)R3?2][REYKL?3SQWU2A2]V]UWMLD:TOP&N8%$E
MCKZ-.ARNZV*`'ZAB1^5=\N!*D%S4J_O+^[;\4W^1@LZB])0T]?\`@'2?##QC
M?ZG+>^'O$2_\332P5\TMN9PIVL&/.6!Q\P/.?Q/K\,9Q7Q$IX#&+]Y3Z]79V
M=^[3Z]?Q?+F.$A32KTOAE_PYTGBKQQI'A"+_`(F<Q:Z90T=K$,R."<9]`.#R
M3V/?BO8S7/,)ED?W[][I%;O_`('F^W<Y,-@ZN(?N+3OT//OA=XPU?Q5XUOY-
M5NG,)LF9;9&(B0AT`(7/7D\]>:^4X8S?%YCF=25>6G(_=5^5:QV7Z[GIYCA*
M6'P\5!:WWZ[,]BFFCMX9)KB1(X8U+N[D!5`Y))/05^@3G&G%SF[):MOH>&DV
M[(\;^(/Q<C>`Z?X.NW#ME9KM4Q@8QA"><]><>F#7Y[Q!Q;%Q^KY=+7K*W_I+
MW^=O1GNX'*VGSXA>B_S_`*]3U#PK-)<>%]$FN)'DFDLH7=W)+,2@)))ZFOM<
MJG*>!HSF[MPBVWZ(\C$I1K32VN_S->N\P"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`$9@BEF(`'))[4`<]J6J&YS%`2(>Y_O?_`%J`(M/T][QP6!6$=6]?
M84`=+'&L2*D:A57@`4`4M4LOM4&Y!^]CY7W]J`,S1;OR9S"QPDG3V-`'14`%
M`!0`4`%`!0`4`%`!0`4`%`!0!G:!_P`@+2_^O6/_`-!%88;^##T7Y&V(_C2]
M7^94M/\`D<=6_P"P?:?^C+FO4J?[G3_Q3_*!SKXF;E<11\[ZS%J6A^-?#NE:
M3##<ZAHMLEE:JQ^61%9_)W$E?F\HINZ#=NQQBOB.-*U:?$5'%82-YSBI)/;F
M<I\RW6G->VNUKNY]A4G3Q%.IB9Z1JOF?DW\5M].9/EW?+:^MSJ/$.L?$>30-
M5CU70--AL&M95GD20%DCV'<1^]/(&>Q^E=F$Q_%4:\'2PT'*ZLKK>^G_`"\/
M$E1RVSO4?]?]NG3^!+C6KK5M?D\46D%IJ&(`8H2"H7:V#]YOYU[>45,94P;E
MCH*,^>6BVMR4[=7^9\;0C2CG^-5%W7)1_P#<GH>>:1XDUKP]XM\8_P!@:)+J
M?GW[^;Y<;MY>)),9V@]<GKZ5^?83,L9@<PQ?U2BZEYN]DW:TI6V[W?W'Z#5P
M]*M0I>UGRV7EV1=OOBUXJDNH])@T2*QU2Y98HUG5@X+<*0&P`<D8)X]:Z:_%
MF:2FL+"BH5)62O>^NBT=EOM?3N9PRO#*/M7.\5V\O0ZGX8^!+_PY)>ZKXAE#
M:G>C:4W;V0$[F+/W8G'3CCJ<\>UPSD5?`RGBL8[U)_-KJ[OJV^W;=]./,<;"
MLE3I+W5_6QU-_P"$-(U76HM7U*U%Q=PQI'$)#\J!69LA>YRW?/0=.<^WB,HP
MF(Q*Q5:/-)))7V5FWM\^M]O6_'#%5:=/V4'9,\T^'?\`R5OQ7_V]?^E"U\=P
M]_R4&*_[?_\`2T>MC_\`<:7R_)GKVI6$>J:==V-PSK#=0O"Y0@,`P(.,]^:^
M^Q-".(HSH3VDFG;S5CQ*<W3FIKIJ>2?%7PQI7A?P1:6^BVB0*]_'O?J\A$<F
M-S'D]3[#)Q7P?%.687+\LA3PT+7FK]W[LMW_`%;H>UEF(J5\2Y5'?1_FCTOP
M?_R*6@?]>$'_`*+6OL<G_P"1?0_P1_\`24>5BOX\_5_F;5>B<X4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`#7=8T+.0JKR2>U`'.:CJ;79V1Y6$=O[U`$VGZ0
MTN)+H%8^R=S0!O*JHH5``HX`':@!:`"@#GM7LS;3">+A'.>/X6H`V+&Y%U;)
M)_$.&'H:`+-`!0`4`%`!0`4`%`!0`4`%`!0!G:!_R`M+_P"O6/\`]!%88;^#
M#T7Y&V(_C2]7^92MW5/&6J;V"[K"T`R<9/F7/%>K--X.%OYI_E`Y93C"5I.U
M[)>NIO5PFAX_XKMXX?C/X>>)<-/%&[G)Y.77/Y*/RKX7.9N7$6%3Z17_`*5-
M_J>[AYREETT^ETOS_-GHGC3_`)$[Q#_V#Y__`$6U?H^6_P"^4O\`%'\T>!/X
M61Z5_P`C7XA_W+;_`-!:N*G_``I?XW_Z13/G<O\`^1YC/\%'_P!R'(_#'_D;
M?B!_U_C_`-&35\9PS_R,,?\`X_\`VZ9]WF/\"AZ?HCH/B'X1C\4:%*((T74[
M?]Y;S;?F!')7(&<$9X]<'M7J\0Y3',,*^5?O(ZQ?73IWU[=[,YL!BGAZBO\`
M"]S,^%OC9_$6GMIFIK(NK:<@61G))F4<;CGG<.C9[\]R!Q<+YT\=1>&KW]I3
M6M^JVOWOWOUUZV6N98-49>TA\,OP_KH>@U]6>8>+_#O_`)*WXK_[>O\`TH6O
MSOA[_DH,5_V__P"EH]['_P"XTOE^3/:*_1#P3S'XZ?\`(I67_7^G_HN2OC..
M?^1?#_&O_29'KY-_'?I^J.T\'_\`(I:!_P!>$'_HM:^BR?\`Y%]#_!'_`-)1
MP8K^//U?YFU7HG.%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`",RQJ68@*O))[4`
M<U>WLFHS".$-Y8/RH._N:`'P_9M.E_TD-+.O\*CA/_KT`;,&H6TP&R503_"W
M!H`M4`%`!0!'/"MQ$T4@^5ACZ4`8>G2/IU\UO-PK''X]C0!T%`!0`4`%`!0`
M4`%`!0`4`%`!0!E:-,L'A[2V8$G[-&%51DL=@X`K+!Q<J,$NR_(,?6C1G.3U
MU=DMV^R_K3=Z)E#3(I!XQU:6Z(,YTZT^5>5C!DN,JIP"1QU/)]N@]6M)?4Z<
M8;<TOGI#7^O^"<>&I5%+VM=^^^BVC>UXIV3:NKW>K=WHK1725YYV'*^)/#MG
M/K.BZ^R?Z;8W,<;')_>1L60+UP,/*'SC)V;>AXQCE6"Q&)^LUJ=ZD8OE=VN6
MWO;)V>EUKWOT1Z."K/V=3#O:46UY-6E?SNHN-NE[[HO>-/\`D3O$/_8/G_\`
M1;5Z>6_[Y2_Q1_-'F3^%D>E?\C7XA_W+;_T%JXJ?\*7^-_\`I%,^=R__`)'F
M,_P4?_<A<TOP]INBW>H7>FVWDW&H2>;</O9M[9)S@D@<LW3'6N+"Y?A\+4J5
M:,;2F[RU>KU?5Z;O8^JJ5ZE2,8S>D=C4KM,3"3P;HD>O?VY'9;=4W%O/$KCD
MKM/RYQT]J\Q9-@HXKZZH?O.]WVMM>VWD=/UNM[+V-_=[:&[7IG,8NG>$M'TG
M5[O5M/L_*U"[W>=+YCMNW,&;@G`Y`/`KSL/E.$PV(GBJ,+3E>[N];N[T;MN=
M%3%5:E-4I/1;&U7HG.9>N^'M-\2VB6FMVWVBW202JF]DPP!&<J0>A-<6.R_#
MX^FJ6)CS13ONUKMT:[FU&O4H2YJ;LR[9VD.GVEO:6B;+>WC6*-,D[548`R>>
M@KIHTH4:<:5-6C%)+T6B,YR<Y.4MV3UH2%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`'3KVH`P[N:759OL]H/W"GYF[&@#2LK"*R3"#+GJQZF@#F[UE>[G91P7.*`+
M*:/<21HZA,,,@$\T`2QV.I6^/)+`#L'&/RH`M1W6I1\36OF`>A`-`%R*]W8$
MD$T9]T)'Z4`65((RO2@#-UBR\^'S8A^]C].XH`L:;=_:[56)^=?E;ZT`6Z`"
M@`H`*`"@`H`*`"@`H`CG\P0R>1CS=IV9&1G''&1G\Q]:J-KKFV_KU,J_M%3E
M[+XK.VE]>FEXW]+KU6YD>%K9UT/2YKQEDN3:1C*@A4&T<*"3CW/4_0`#.C->
MPA&&BLORZ_UI][<+#3C7E6Q+4JEWM>R5WI%-NWF]Y=;)1C%+3_D<=6_[!]I_
MZ,N:[ZG^YT_\4_R@;+XF;E<113U73DU;3;JQEEFA6XC*":!MLD1(X=#V93@@
M]B`:UH5G1J1J))V>SV?D^Z>S75&^&KO#U8UHI/E=[/9^375/9KJM#G-3O;K4
M/AEJ5QJD<<6HMI,PNXH_NQS"-A(HY/`<,.IZ=3UKT*%.%+,X0I.\>=6;ZJZL
M_FK=%Z%9C1IT:]2%%WA=\K>[CO%O;=6>R]$7]*_Y&OQ#_N6W_H+5Y5/^%+_&
M_P#TBF?)9?\`\CS&?X*/_N0Z"@^D"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`IWZ22K'$@;RW/SE.N/2@">WA2")4B38H[4`+<2>3!))_=
M4F@#D8D,LD:#JY`H`[%5"*%7@`8%`"T`%`!0!D:KJ4UK,L5O@<9)(S0!<TZY
M:ZM@\@`8$@XH`I;?[+U`,O%M<<>RF@#8H`*`"@`H`*`"@`H`*`"@`H`SM`_Y
M`6E_]>L?_H(K##?P8>B_(VQ'\:7J_P`RI:?\CCJW_8/M/_1ES7J5/]SI_P"*
M?Y0.=?$S<KB*"@#B]=\ZU\.>-K"?RS&EI/<VY3.?+EC<D/\`[7F"7IQMV=3F
MO7PO+/$X:K'>\4_6+6WER\OSOTL=>-Y9T85H[M<K]8Z:>7+R[_:YNEC4TK_D
M:_$/^Y;?^@M7D4_X4O\`&_\`TBF?(9?_`,CS&?X*/_N0Z"@^D"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#/UF3R[%@."[!?Z_TH`R
M=(CWWT?H@+4`=-0`4`%`!0!SNM_\?H_W!_6@#2T48L$([DG]:`+5U;+=0-$_
M?H?0T`1:?,SQ&*;B:$[6]_0T`6Z`"@`H`*`"@`H`*`"@`H`SM`_Y`6E_]>L?
M_H(K##?P8>B_(VQ'\:7J_P`RI:?\CCJW_8/M/_1ES7J5/]SI_P"*?Y0.=?$S
M<KB*"@#B_'OG6>GZM,OEFUO=)N;:0'.\2)&[QD=MNWSMW?.S'>O7RKEG4IQ>
M\9Q:[6;2?SORV\KWZ'6N6I@YQ?Q0?,NUGI*_G?EMY<U^AJ:5_P`C7XA_W+;_
M`-!:O(I_PI?XW_Z13/D,O_Y'F,_P4?\`W(=!0?2!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!BZ^^!`GU-`#=`C^::3T`44`;E`&=J
M]X]I"@A.'<XSZ4`,T:[EN%E69MVS&&/O0!J4`<[KG%X/]P?UH`UM*7980@>A
M_G0!<H`J7">3,MRG0?+(/5?7\*`+?TH`*`"@`H`*`"@`H`*`"@#@K#QP=,LM
M,L[GP]JREHXH(9G>UCCN'*C:(V>9=Q/4+][KQP<>-2S'V4(4Y4I=$G[J3=M+
M-R5[]%OY'K5,![24IQJ1ZMKWFUZVB[6[[>9=M=0U5->OM0?POJJPSVL$"J9;
M3<"C2DD_OL8_>+CGL?Q^DPTX8C"1A4?LY*4M)=FHV?N<RZ/K<\NK!4YVC)25
MMU?S[I&I_;U__P!"QJ__`'\M/_CU5]5I?\_H_=/_`.0,^9]@_MZ__P"A8U?_
M`+^6G_QZCZK2_P"?T?NG_P#(!S/L<1X^\1SZYX<U>PTK2[^&_M48R3;K:5+<
M!3YBR;96VDQ&1>1GYL@9Q6N`QN7X&NZU>O%PA=RLINUE=7M#2S2=NMK=3=UX
MX&A4Q&*BU3Y)7^YM-=6HR2;M>]K>1V>E?\C7XA_W+;_T%J\VG_"E_C?_`*13
M/ELO_P"1YC/\%'_W(=!0?2!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0!SVNMF[1?[J?UH`T-%B\NR#=W8G^G]*`-&@##U\_/;CT!-`
M$N@)B&9O5L?D/_KT`:]`'/:[Q=K_`-<Q_,T`;-@-ME`/]@&@"Q0`$9&#TH`C
MB4QKL[+T/M0!)0`4`%`!0`4`%`!0`4`96CV\-UX:L+>ZB26"6S1)(Y%#*ZE`
M""#P01VKFH1C/#QC)732_(WK2<*\I1=FF_S#^RKFVG\W3=2G2,KM-O<CSX\Y
M^\"2'#=!]_;C^')S1[&<97IS=NSU7KWO\[>5]0]K&2M.*]5H_3M;Y7\S`'CT
MG2FN_LMF,2!!>?;A_9Q'/S?:MO0$;/N9WD+C&6KC_M/]US\J]>;W/7GM\MK\
MVEK:G9_9_P"\Y+OTM[_IRW^>_P`.N^AO_P!E7-Q/YNHZE.\87:+>V'D1YS][
M()<MU'W]N/X<C-=GL9RE>I-V[+1>O>_SMY7U./VL8JT(KU>K].UOE?S*?B:S
MM[#P1K=M8P16]M%I\ZI%"@14'EMP`.!7+FE.-/+:T(*R4):+_"SQ>(9RGEN*
ME-W;ISW_`,+%TK_D:_$/^Y;?^@M7IT_X4O\`&_\`TBF>=E__`"/,9_@H_P#N
M0Z"@^D"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#FM
M:.+X^RB@#?M(_)MH4[JHS0!-0!@:]D7,7]W9_6@#0T>,QV*;A@L2U`%^@#GM
M>XNT_P"N8_F:`-VW79;Q+Z*!^E`$E`!0`4`%`!0`4`%`!0`4`%`!0!Y]!XVD
MM]*L;+3-+U(SQPQQM=3Z9=M"HV`%E\N,F3!Z#*A@#\XX)\6.8.-.-.G"5TEJ
MXSMMNK1=_31/^9'KRP*E4E.<U:[T4HWWZW:MZZM=BU'JV@W5XYOAKE_<QQ@&
M&ZTN[*HI)VMY(B"9R&`?;NX(S@8KUL)@/KD/K&ZNU[[4=K/2,N5/=>];K:_0
MXJU6=#]VK+K[MG_Y,FW\KVZV-O\`X2RP_P"??5__``4W?_QNO1^H5>\?_`X?
M_)''S+^D97VW1H9_/TV/7;"3;L*VVEW2QD9S_JC$4W=/FV[L#&<<5S?V-*,N
M:G*,?2<+?=S6OYVOTO8W^MR:Y9KF]4[_`'[V\KV\C(UKQ=</X:UNSU73[QG>
MRF1+NWTVZCB;]VW+K(G[OG_:<=RPKEQ659AB,+5PR4)3E&27+.&K::6CEI=Z
M;OU//SNC#$9?7IX:_-*$DD^[325]OF^4ZC2O^1K\0_[EM_Z"U;4_X4O\;_\`
M2*9XV7_\CS&?X*/_`+D.@H/I`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`Y_4(_,U=(^S%0:`.@Z4`%`&?JED;N.,QC+1MT]1WH`OJ
M`@"J,`<`4`+0!SVNC-W'C_GF/YF@#H%&T`#M0`M`!0`4`%`!0`4`%`!0`4`%
M`!0!G:!_R`M+_P"O6/\`]!%88;^##T7Y&V(_C2]7^9B132+\3+J%6(B?1HG9
M>Q(FD`/_`(\?SKVY17]FQEU4W_Z2O\APA'V,Y6U3C^*G_DCK*\LP"@##\:?\
MB=XA_P"P?/\`^BVKMRW_`'RE_BC^:)G\+(]*_P"1K\0_[EM_Z"U<5/\`A2_Q
MO_TBF?.Y?_R/,9_@H_\`N0Z"@^D"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@#+EBSK<#=A'G^=`&I0`4`%`!0`4`8^MPYEM7QU;8?\
M_G0!L4`%`!0`4`%`!0`4`%`!0`4`%`!0!G:!_P`@+2_^O6/_`-!%88;^##T7
MY&V(_C2]7^9S<US'9_%"-IL@7>G16<>!G]X6N)1GVVPOS]/6O?C!SRQJ/V9.
M3]+0C^<D;8>FZF'K*/V>63]+N/YS1VM>.<84`8?C3_D3O$/_`&#Y_P#T6U=N
M6_[Y2_Q1_-$S^%D>E?\`(U^(?]RV_P#06KBI_P`*7^-_^D4SYW+_`/D>8S_!
M1_\`<AT%!](%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`%>2(_:H90.%!4_C0!8H`*`"@`H`*`*M_#YL"CNKJP_.@"U0`4`%`!0`4`%
M`!0`4`%`!0`4`%`&=H'_`"`M+_Z]8_\`T$5AAOX,/1?D;8C^-+U?YG-:O:))
MXS%ZQ82Z>+"2,#H3(]U`<_\``9F(Z<@=L@^_AYM8/V?27M$_DJ<OSBOE<WP%
M1Q=6DMIP:?\`V[[ZM\XKY7]3MJ\<X@H`P_&G_(G>(?\`L'S_`/HMJ[<M_P!\
MI?XH_FB9_"R/2O\`D:_$/^Y;?^@M7%3_`(4O\;_](IGSN7_\CS&?X*/_`+D.
M@H/I`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,[0/^0%I?_7K'_Z"*PPW
M\&'HOR-L1_&EZO\`,P=3_P"1DU'_`*Y:7_Z5RU[E#_=H>M7_`-(B7@OXTO\`
M#+_TF1U]>4<P4`8?C3_D3O$/_8/G_P#1;5VY;_OE+_%'\T3/X61Z5_R-?B'_
M`'+;_P!!:N*G_"E_C?\`Z13/G<O_`.1YC/\`!1_]R'04'T@4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`17-S#96\US=S1P6\"&2261@JHH&22
M3P`!SF@`GN8;1`]U-'"A=8PTC!069@JKSW+$`#N2!0!+0!%%<PS//'!-&[V[
M^7*J,"8VVAMK#L=K*<'L0>]``MS"UQ);+-&;B-%D>(,-RJQ(4D=0"58`]]I]
M*`"YN8;*WFN;N:."W@0R22R,%5%`R22>``.<T`2T`%`!0`4`%`!0`4`%`!0!
M%%<PS//'!-&[V[^7*J,"8VVAMK#L=K*<'L0>]`!;7,-Y;PW-G-'-;S()(Y8V
M#*ZD9!!'!!'.:`):`"@`H`*`"@#.T#_D!:7_`->L?_H(K##?P8>B_(VQ'\:7
MJ_S.<\0Z5-KMSXRTJT:-+B_T&*VC:0D*&<W2@G`)QD^AKWL)7CAXX>M/:-1M
MV\O9LURS$QPF.I8B>T)1D[;V3OH=;9727UG;W4(81SQK(H;J`1D9_.O+J4W3
MFX/=.QA6I.E4E3ENFU]Q/4&9A^-/^1.\0_\`8/G_`/1;5VY;_OE+_%'\T3/X
M61Z5_P`C7XA_W+;_`-!:N*G_``I?XW_Z13/G<O\`^1YC/\%'_P!R'04'T@4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`<SXM_X_O"OG?\`'C_:
MR_:-W^K_`-1-Y6_M_K_)VY_CV8YQ0!0L+QY[W7(_%]S=I;HEP)K&ZLE73TM@
MY"/YQCPQ:+:S*96`WOE1MPH!1GM=>N?A?X;*7NKVFKV\6GS7KPJ&N653&9PR
MNK,S!=[%<%F*[<-DJP!%X>CUBR\37-W!+J<^G:GJ<<4JW=H(PT0TV-OM)'EJ
MRN9(EC.<("2NP-T`+6L0ZQ9^.+O5=*^U^2+?2[9H5@#Q7"M=SI*6.TMF..3?
M\K#&06R.*`,S7I=<U>R^(5F?[3NK<:9=0VL*69BB+E"JJJO"KN_&`4DE1OF.
M$W(M`$FH1WFL>&9/[6%_>6-OJ`-M)?:09S<P^4.;JS01NZB5G"A44@I$Y!52
MQ`)9=+U-/#&BW^B02:;JUN[V,0C@9]EO<2B/S!"Y)B13Y-QY1Y18O*RHW&@"
MMXN\.V^G7&FP:9I,EVEG8QVUA:RV,MRJF,L%6"X1\V<IR@:=^.(F!/EM@`T]
M3\`Z!>>.M.N9_#&F36\UC>274KV$;*\QEMBI<[<%R/-()Y^_[T`8_@72[6S\
M5ZA)J&DVZ:@^H7[PSGPW/',NZ>5E8WQS&RF,G&,<,HSQ@@&%HW@;5;7PKX1M
M9K:X_L_2Y=+U&"T,6'AN9)H?/W#.\>6!<N=W'^E$8'DB@#J](TTVGCR22+3I
M)9GN)VGNIM/DAGCC8.06O`QCN(LE%2$#*J8R0#"<`%KQKK6L:5KFG+;W%W:V
M#W%C%$;>U$L=RTET(YTF<HWE@1F/:<QY+G!8C"@&9=WGC*WBU"Z@N=3E=$U.
M\AMC91E=UO/MMH!B/<4EC;)YWML!1EYR`7M+.JVGQ$UI+9;_`.QW>H+)/%+:
M;;80"QB`F28H,R><B1[0YXW'9P6`!+\+H=8TS1M/TK5_M;6\&C6,T;7<`C:&
M5E=9(!M51A!''P07&\[B<C`!%81Z9/\`$!GL]*O[&YMI9!)?-IMP'U%RC95[
MADV_9US\JEN61-H58T\P`Y[2]$U,:-+#X?TZ[LM?7PY<VVISB%K5KG4BL0C<
MS,%$S[UG(E5F`W$[AO!(!>E\.Z5JMCXC@T[1[^Q\+3163"VM-,^SL9XIY))7
M6VEC&_Y?(W?(V]5V@,5V@`Z;X=:='I>DWT%G9?9]/^UEK61[!+*6X3RTR\D2
MI'M;?O0?(N513@_>(!V%`&=H'_("TO\`Z]8__016&&_@P]%^1MB/XTO5_F5+
M3_D<=6_[!]I_Z,N:]2I_N=/_`!3_`"@<Z^)EGPY_R+VD_P#7I%_Z`*RQG^\5
M/5_F=N/_`-ZJ?XG^;-.N<Y##\:?\B=XA_P"P?/\`^BVKMRW_`'RE_BC^:)G\
M+(]*_P"1K\0_[EM_Z"U<5/\`A2_QO_TBF?.Y?_R/,9_@H_\`N0Z"@^D"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"*YMH;RWFMKN&.:WF0QR1
M2*&5U(P5(/!!'&*`">VAND$=U#'*BNL@610P#*P93@]PP!![$`T`2T`%`!0`
M4`%`!0`4`%`!0`4`%`%6?3;.YO+6\N;2WEO+/=]GG>,,\.X8;8Q&5R.#CK0!
M:H`*`"@`H`*`"@`H`*`,[0/^0%I?_7K'_P"@BL,-_!AZ+\C;$?QI>K_,J6G_
M`"..K?\`8/M/_1ES7J5/]SI_XI_E`YU\3(/!$CMH]S'*[%[?4;V$*QYC07,O
MEKCL!'LVCIMVXXQ5YE%*LFNL8/U?)&[];WOYWOJ>MF\4J\916\*;]6X1YGYM
MRO=][WU.CKSSRS#\:?\`(G>(?^P?/_Z+:NW+?]\I?XH_FB9_"R/2O^1K\0_[
MEM_Z"U<5/^%+_&__`$BF?.Y?_P`CS&?X*/\`[D.@H/I`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`,[0/^0%I?_7K'_P"@BL,-_!AZ+\C;$?QI>K_,J6G_
M`"..K?\`8/M/_1ES7J5/]SI_XI_E`YU\3(M`MY+77/%:SKM-S>QW47(.Z,VT
M,8;V^>&08//RYZ$$UBIJ="AR](M/UYY/\I)_/U/5QLXU,-AG'[,7%^O/.5ON
ME%]M>Z9T-<!YAA^-/^1.\0_]@^?_`-%M7;EO^^4O\4?S1,_A9'I7_(U^(?\`
M<MO_`$%JXJ?\*7^-_P#I%,^=R_\`Y'F,_P`%'_W(=!0?2!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`9V@?\@+2_\`KUC_`/016&&_@P]%^1MB/XTO5_F5
M+3_D<=6_[!]I_P"C+FO4J?[G3_Q3_*!SKXF68/\`D8;_`/Z](/\`T.:LI?[O
M'UE^43MG_NL/\4OR@:=<YR&'XT_Y$[Q#_P!@^?\`]%M7;EO^^4O\4?S1,_A9
M'I7_`"-?B'_<MO\`T%JXJ?\`"E_C?_I%,^=R_P#Y'F,_P4?_`'(=!0?2!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9V@?\@+2_P#KUC_]!%88;^##T7Y&
MV(_C2]7^94M/^1QU;_L'VG_HRYKU*G^YT_\`%/\`*!SKXF1W,TUOXVTV*(E;
M:[TZX,W'#/')#Y8SV($LW`ZY.<X&'",98*;>\91MZ-2O^4?3YGJ4X1EE]23^
M*,XV])*?-^,8^GSUZ"N$\TP_&G_(G>(?^P?/_P"BVKMRW_?*7^*/YHF?PLCT
MK_D:_$/^Y;?^@M7%3_A2_P`;_P#2*9\[E_\`R/,9_@H_^Y#H*#Z0*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@#.T#_`)`6E_\`7K'_`.@BL,-_!AZ+\C;$
M?QI>K_,J6G_(XZM_V#[3_P!&7->I4_W.G_BG^4#G7Q,LZI_Q_:+_`-?;?^B)
M:RH?!4]/_;HG;A_X=7_"O_2HFG7.<AA^-/\`D3O$/_8/G_\`1;5VY;_OE+_%
M'\T3/X61Z5_R-?B'_<MO_06KBI_PI?XW_P"D4SYW+_\`D>8S_!1_]R'04'T@
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&=H'_`"`M+_Z]8_\`T$5AAOX,
M/1?D;8C^-+U?YE2T_P"1QU;_`+!]I_Z,N:]2I_N=/_%/\H'.OB8WQ9=/IUGI
M][`%,L.HVL2ANF)IE@;\EE8CW`ZC@O`4U4G.F]G&3_\``8N2_&*OY'IY925:
MI.E+9PF__`8N:_&*OY7]3>KA/.,/QI_R)WB'_L'S_P#HMJ[<M_WRE_BC^:)G
M\+(]*_Y&OQ#_`+EM_P"@M7%3_A2_QO\`](IGSN7_`/(\QG^"C_[D.@H/I`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,[0/^0%I?\`UZQ_^@BL,-_!AZ+\
MC;$?QI>K_,J6G_(XZM_V#[3_`-&7->I4_P!SI_XI_E`YU\3)O$\,<WA_4#*H
M8P1&XCS_``R1_.C#W#*I'TJ,%)QQ$+=7;Y/1KYIM'?ETW'%02ZNS]):-?--H
MUJY3B,/QI_R)WB'_`+!\_P#Z+:NW+?\`?*7^*/YHF?PLCTK_`)&OQ#_N6W_H
M+5Q4_P"%+_&__2*9\[E__(\QG^"C_P"Y#H*#Z0*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@#.T#_D!:7_UZQ_^@BL,-_!AZ+\C;$?QI>K_`#*EI_R..K?]
M@^T_]&7->I4_W.G_`(I_E`YU\3+^L6TE[I%_;0`>;/`\:`G`R5(%88>:IU8S
MELFG^)TX6I&E7A4ELFG]S/#/#/BSXA>+)YX='U6)G@4._F0PKP3C^Y7Y+EF;
M9_F4I0P]57CJ[J*_]M/>Q&%P.'2=2._F_P#,U==L_B:FAZFVK:A;/IXMI#<*
MJPY,>T[@,)GIGI7T&%H<7.O!4JL>:ZM\&]]/L]SCE/++:Q?X_P"9=GU/Q%X>
M\.^*;W4KI%\00):[YD1&',C`<8V_<('2NS$XG,,#D$ZU:7[Z,W=V77V:VM;9
M]CY3*:="MQ1C(07N.%+37M4_4HZ'>?$_Q#I<&I:;J=N;6?=L+QPJ>&*GC9Z@
MUX.!K<2XVA'$4:JY7>VD>CM_+Y'V-:&7T9NG..J]?\PU'Q%\2?!NV_U\07>G
M*P1ODB*9/^X`PZ=3QG'6C$9CQ%E5J^+M*&VT;:_X;->NUPIT,!B?<I:/Y_KH
M>L^'M937]$L=3BC,2W,8?RRV[8>A&>^"#7W67XQ8W#0Q,5;F5[=CQ:])T:CI
MOH8?B[XBZ1X3B:.27[1J!4^7;0\G/(^8]%&1@]_8UYF;\183+8N+?-/I%?J^
MBO\`/R9TX7`5<0[K1=R;X?\`B2[\5^'4U'48X(YVE9-L*D+@?4FM,@S*KF.#
M6(K))W:TVT]6R<=AXX>K[.&Q#X_\<Q>"M/A=(TGO[AL10L2`5&-S$@=LC\_8
MUGG^>0RJBFE><MEY+=E8'!/$R:V2.+E^)7C?2K2"_P!9\-0"QF#;2L<B$8Z[
MLL2O&<9`SU&0*^=EQ)G.'IQKXG#+D=^C6W?5V\KI7W6AWK+\)4DX4ZFJ]/\`
M@7/4]$UBVU_2K74K`M]GN%W*&QD<X(.">0017V^"QE/&T(XBE\,OZ_`\>M2E
M1FZ<MT:%=1D%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`9V@?\@+2_P#KUC_]!%88;^##T7Y&V(_C
M2]7^94M/^1QU;_L'VG_HRYKU*G^YT_\`%/\`*!SKXF;E<11\Q?#OQK!X*O;V
M>ZM9;@7$80"-@,8.>]?C'#V=0RFI.<XN7,K:'UV/P<L3%1B[6.RUWXTV&K:'
MJ>GQ:7<QO=VTD"NSKA2RE<G\Z^SPOB#AJ%>%5T9>ZT]UT=SRI9)4:MS(T?'-
MP+K0/&4Z@J)8+!P#VRX-=W$515,@K3762?X4CY/AZ/+Q/BX]HTORJF5X'^*^
MB^&?"]AI=]:Z@]Q;[]S0QH5.79AC+`]".U?.Y)Q7@\!@88:K&3E&^R5M6WU:
M[GV>,RRK7K2J1:L_7MZ#O%?Q9M?$VE7&B:'I-Q+-?[84-PJG!)'11G+9QCG@
MX/:GFO%E+,*$L'A:3;G9*]N_1:Z]NSUZ!ALKE0FJM25DM=/Z^\]*\!Z+<^'O
M"6F:=J`47,*LTBJ<[2SLV,^V['''%?89#@JF!R^GAZWQ*]_FV[?*]CR<;6C6
MKRG#9_\`#'&77PNTW0]%\2ZI?.+Z^>UN)8]\8"0Y0D8'.6!_B^F`*^>J\+X?
M!X;$XFJ^>;C-K31:-Z+75/K]R1WQS*I5J4Z<=%=?/7^M#5^#'_(D1?\`7>3^
M==O!O_(L7JS'-O\`>7Z(P_'.GG6_BQX8TV7RVMQ`LS1R(&5@KNS`COD)CGBO
M-SS#_6\_PV'E;ELG9[:.3:^:C8Z,%/V6!J5%O>WY)?F>I:K9#4=+O;)@"+F!
MX2&)`^92.WUK[;%4?;T)T7]I-?>K'CTI^SFI]F>:?`B=FT#4X"!LCNMX/?)0
M`_\`H(KX[@2HWA*D.BE?[TO\CULZC:K%^1ZM7W!XP4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!G:
M!_R`M+_Z]8__`$$5AAOX,/1?D;8C^-+U?YE2T_Y''5O^P?:?^C+FO4J?[G3_
M`,4_R@<Z^)FY7$4>%?`;_D+ZO_UP7_T*OS+@3_>*OHOS/HLZ^"/J>L^-/^1.
M\0_]@^?_`-%M7ZUEO^^4O\4?S1\W/X6</\1/^05XY_W+'_T,5\AQ/_R)*_\`
MC_\`E1YG#G_)38K_``4ORJESX8^&]%O_``/I5Q?:1I]Q</YNZ6:V1V;$K@9)
M&>@%<7#.6X.ME=*I5I1E)\VKBF_B?5H^JS'$588F48R:6G5]D<WKFCW/PJ\5
MIXCT>!I=#N"8YX@5&S>23&!V`P"I]@#[^/CL'4X=QZS##1O1EHUII?[/IHFG
MZ)^?71JQQ]#V%1VFMOEU_P`SV6SNX;^TM[NT??;W$:RQO@C<K#(.#ST-?H=&
MK"M3C5IN\9)->CU1X,XN$G&6Z,SQA_R*6O\`_7A/_P"BVKBSC_D7U_\`!+_T
MEFV$_CP]5^9S'P8_Y$B+_KO)_.O%X-_Y%B]6=>;?[R_1&%\4+K^P/'/A36V+
MQ1I\DDB<DHK_`#KC_=<_G7F<3U?J6:87&[):-^2>J^Z3^\Z<MC[7#5*/]7MI
M^1Z+K^NV>E^'KG46O(4B:!F@D$B_O6V%E"$G#$XXQUKZW'XZCA\)+$.:2L[.
MZU=FU;NWT[GE4*$ZE54TNNOEKU.*^!^F36GABYO)AA+V<F(<<JHVYZ_WMPP?
M3WKYW@C#3I8&5:6TWIZ+2_WW7R/0SBHI5E!=$>G5]F>0%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`9V@?\@+2_\`KUC_`/016&&_@P]%^1MB/XTO5_F5+3_D<=6_[!]I_P"C+FO4
MJ?[G3_Q3_*!SKXF;E<11YI\._!R>#O$NM61OFNIEM8)<^3L79(T@7G<><Q/D
M8QC:<\D#P,DX5>3Q^M>UYU.\;<MK.-GW>EI+\?G[685G7PM.O:R;DM^L5%OI
MM:2^=]-+OK_&G_(G>(?^P?/_`.BVKZS+?]\I?XH_FCPY_"S!UCP__P`)1=^+
M=)^T?9_M"6G[W9OV[26Z9']W'6O!S'`?VAE]7"\W+S3WM?:-)[778\3)J_L.
M(<74M>T*7Y5#H/"7A_\`X1?P_9Z3]H^T?9M_[W9LW;G+=,G'WL=:,IP']G82
M&%YN;EOK:V[;VN^Y]+BJ_MZKJ6M<G\0:';>(]'NM,O@?)G7&X=48<JP^A`-:
MYA@:>.P\L-5VE^#Z/Y,BA6E0J*I'H9_@SPW=^%-*_LVYU-;ZWB.8#]G\MHP2
M203N.1DY'<<]1C')DV6U<MH?5IU.>*V]VS7=;N_EV]+6UQ>(CB)^TC&SZZW_
M`$-;6-/_`+5TB_T_S/*^UP/!YFW=MW*1G'?K7=C,/]9P]2A>W,FK]KJQC2G[
M.I&?9IF7X,\,?\(AHB:9]J^U;9&?S/+V=>V,G^=<>399_9F%6&YN;5N]K;_-
MFN+Q/UBI[2UBSXC\+Z;XJLDM=8A+QQOO1D8JR'IP1[=O_K5KF.5X;,::I8E7
M2=UT:)P^)J8>7-39P4'P)T>.^DDGU&]DL^/+A&U6'KN?'(//0#ZU\Q#@7"1J
MN4JDG'HM+_-]?DD>E+.JO+915_ZZ?\.>FV%C;Z9906=C$(K:W01QH/X0/KU^
MM?94*%/#TXT:2M&*LD>1.<IR<I/5EBM20H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#.T#_D!:7_U
MZQ_^@BL,-_!AZ+\C;$?QI>K_`#*EI_R..K?]@^T_]&7->I4_W.G_`(I_E`YU
M\3-RN(HYJQ_Y*#KO_8*L/_1MY7HU?^1?2_QS_P#2:9ZM;_D5T?\`KY4_])I%
MGQI_R)WB'_L'S_\`HMJSRW_?*7^*/YH\B?PLCTK_`)&OQ#_N6W_H+5Q4_P"%
G+_&__2*9\[E__(\QG^"C_P"Y#H*#Z0*`"@`H`*`"@`H`*`"@#__9
`


#End
