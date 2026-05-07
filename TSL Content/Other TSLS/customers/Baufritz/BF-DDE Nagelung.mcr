#Version 7
#BeginDescription
Version 1.3   05.07.2005   th@hsbCAD.de
   - neue Eigenschaften 'Werkzeugindex' und Randabstände
Version 1.2   05.07.2005   th@hsbCAD.de
   - bugFix: Abbruch bei Elementen ohne DWD-Platten
Version 1.1   05.07.2005   th@hsbCAD.de
   - Vorschaubitmap verkleinert
Version 1.0   05.07.2005   th@hsbCAD.de
   - erzeugt Nagelreihen in den gewählten Zonen
   - je Zone sind zwei Materialfilter / Nagelabstände einstellbar
   - bestehende Nagelreihen mit den gleichen Eigenschaften werden
     gelöscht
   - für Zone 1 wird optional über die erste DWD-Platte eine Sperrfläche
    gezeichnet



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

 	int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	String sArNY[] = {T("No"), T("Yes")};

  	PropInt nZoneA(0,nArZone,T("Zone") + " A",5);
  	PropString sMatA0(0,"N&F18MM",T("Material") + " 1 A",5);
  	PropDouble dDistA0(0,U(68),T("Nailing distance")+ " 1 A");
  	PropString sMatA1(1,"DWD",T("Material") + " 2 A",5);
  	PropDouble dDistA1(1,U(250),T("Nailing distance")+ " 2 A");

  	PropInt nZoneB(1,nArZone,T("Zone") + " B",5);
  	PropString sMatB0(2,"Xunde",T("Material") + " 1 B",5);
  	PropDouble dDistB0(2,U(68),T("Nailing distance")+ " 1 B");
  	PropString sMatB1(3,"",T("Material") + " 1 B",5);
  	PropDouble dDistB1(3,U(0),T("Nailing distance")+ " 2 B");

  	PropInt nZoneC(2,nArZone,T("Zone") + " C",5);
  	PropString sMatC0(4,"",T("Material") + " 1 C",5);
  	PropDouble dDistC0(4,U(0),T("Nailing distance")+ " 1 C");
  	PropString sMatC1(5,"",T("Material") + " 2 C",5);
  	PropDouble dDistC1(5,U(0),T("Nailing distance")+ " 2 C");

	PropString sCreateNoNail(7,sArNY,T("create Nonail Area"));

	PropInt nToolIndex(4,11,T("Tooling index"));
	PropDouble dShrinkDistBeam(6,U(17), T("Distance to Edge") + " " + T("Beam"));	
	PropDouble dShrinkDistSheet(7,U(17), T("Distance to Edge") + " " + T("Sheet"));		
	PropDouble dShrinkDistNailLine(8,U(10), T("Distance to Edge") + " " + T("Nailingline"));	

	PropString sDimStyle(6,_DimStyles,T("Dimstyle"));
	PropInt nColor (3,171,T("Color"));
	
// bOnInsert
	if (_bOnInsert) {


  		// request the user for input properties
  		showDialog();

		int nZone[] = {nZoneA,nZoneA,nZoneB,nZoneB,nZoneC,nZoneC};
		String sMat[] = {sMatA0, sMatA1,sMatB0, sMatB1, sMatC0, sMatC1}; 
		double dDist[] = {dDistA0, dDistA1,dDistB0, dDistB1,dDistC0, dDistC1};
		int nNailColor[] = {94,154,1,3,5,6};
		
		
		//get roofelement
		Element el[0], elAll[0];
		PrEntity ssEl("Select roofelement", Element());
  		if (ssEl.go())
    		elAll = ssEl.elementSet();
	
		for (int i = 0; i < elAll.length(); i++)
			if (elAll[i].typeDxfName() == "HSBCADDBELEMENT")
				el.append(elAll[i]);
			



		// loop over elements
		for (int e = 0; e < el.length(); e++){
  			Beam beams[] = NailLine().removeGenBeamsWithNoNailingBeamCode(el[e].beam());			
			for (int i = 0; i< nZone.length(); i++){
				if (dDist[i]>0) {
					Sheet sh[] = el[e].sheet(nZone[i]);
					Sheet sheets[0];
					for (int s = 0; s < sh.length(); s++){
						if (sh[s].material() == sMat[i])
							sheets.append(sh[s]);
					}
					
					// send no nailtsl for lowest DWD
					int nShLow;
					if (sMat[i] == "DWD" && nZone[i] == 1 && sCreateNoNail == sArNY[1] && sheets.length() > 0){
						double dZ = U(100000);
						for (int s = 0; s < sheets.length(); s++){
							if (sheets[s].ptCen().Z() < dZ){
								dZ = sheets[s].ptCen().Z();
								nShLow = s;
							}
						}
						// declare varias for tsl
						String sScriptName = "hsbSperrfläche"; // name of the script
						Vector3d vecUcsX = el[e].coordSys().vecX();
						Vector3d vecUcsY = el[e].coordSys().vecY();
						Beam lstBeams[0];
						Entity lstEnts[0];
						Point3d lstPoints[0];
						int lstPropInt[0];
						double lstPropDouble[0];
						String lstPropString[0];
	
						lstEnts.append(el[e]);
		
						lstPropInt.append(nZone[i]);
						lstPoints.append(sheets[nShLow].ptCen() - 0.5 * vecUcsX * sheets[nShLow].solidWidth() - 0.5 * vecUcsY * sheets[nShLow].solidLength());
						lstPoints.append(sheets[nShLow].ptCen() - 0.5 * vecUcsX * sheets[nShLow].solidWidth() + 0.5 * vecUcsY * sheets[nShLow].solidLength());
						lstPoints.append(sheets[nShLow].ptCen() + 0.5 * vecUcsX * sheets[nShLow].solidWidth() + 0.5 * vecUcsY * sheets[nShLow].solidLength());
						lstPoints.append(sheets[nShLow].ptCen() + 0.5 * vecUcsX * sheets[nShLow].solidWidth() - 0.5 * vecUcsY * sheets[nShLow].solidLength());																
	
						TslInst tsl;
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString ); // create new instance
					}	// end if DWD			
					
					
					// remove all nailing lines of nZone with color nColorIndex
					NailLine nlOld[] = el[e].nailLine(nZone[i]);
					for (int n=0; n<nlOld.length(); n++) {
					NailLine nl = nlOld[n];
					if (nl.color()==nNailColor[i]) nl.dbErase();
					}
	
					int nSide = 1;
					if (nZone[i]<0) nSide = -1;
	
					// get coordSys of the back of zone 1 or -1, the surface of the beams
					CoordSys csBeam = el[e].zone(nSide).coordSys();
	
					// get the coordSys of the back of the zone to nail
					CoordSys csSheet = el[e].zone(nZone[i]).coordSys();
					Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());

					Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
					double dTolDistPlaneBeam = U(3);
					double dTolDistPlaneSheet = U(3);
					int bAllowSheetsToMerge = TRUE;

	
					// calculate the nailing lines
					LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
						beams, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
						sheets, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
						bAllowSheetsToMerge, dShrinkDistNailLine );
	
					// now add nailing lines
					for (int n=0; n<arSeg.length(); n++) {
					Point3d ptStart = arSeg[n].ptStart();
					Point3d ptEnd = arSeg[n].ptEnd();
	
					// make ElemNail tool to be used in the construction of a nailing line
					ElemNail enl(nZone[i], ptStart, ptEnd, dDist[i], nToolIndex);
	
					// add the nailing line to the database
					NailLine nl; nl.dbCreate(el[e], enl);
					nl.setColor(nNailColor[i]); // set color of Nailing line
					}
				}// end if dist>0
			}// next zone for
		}//nex e
  	eraseInstance(); // this TSL will not be added to the Acad database
  	return;
	}


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``P("0H)!PP*"0H-#`P.$AX3$A`0$B4:'!8>+"8N+2LF
M*BDP-D4[,#-"-"DJ/%(]0DA*3D].+SI56U5,6T5,3DL!#`T-$@\2(Q,3(TLR
M*C)+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+2TM+
M2TM+2TM+2__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`-(!)@,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/5*`"@`H`*`"@`H`*`"@`H`*`"@`H`XOQCJ=UI$S3V^[:TB
M*P!(!&T_U`KQG7J1Q<Z;?N[_`(+;^K'-.E[_`#P=G_6Z_ID&E^-9ID``2Z*C
ME'^23]!@_@/P%=?M:D%>/O+\?^#_`%<4:W*[5O=_])^_I\_D;]IXHTVXPLKM
M:N>THP#^(XIPQE*3ML==M+FQ#+'-&'AD21#T9&R*[$T]A$E,`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`,[5]'LM8M6M[R,D,,;T.&'?K1&R:<DG;N#5SA9/#]IX7NI;^YE6^",$LX
M@F':4]`1T/..GY5E5P]/$5HT,/[K>LG?2,5U_P"'_4QA[[;>L5IZOL;+^');
MS2HOMLP%_LS(Z``;O:O&Q..HSK2C&-X7T?VK>??Y]]R5A)4?>H.W]W[/_`^7
MW&)-9ZKHD^^"0H3UPQ7('OWHC&48^TIRNNZZ>JZ#ABH3G[*HN679]?1]2Y9^
M,]0MU\NY1)2#G]\-K8]-PX_/GZUM3QM1?%JCJ<.QT%AXOTR[*K(7MV(SE\%?
MS%=D,93?Q:$M-,W(9X9UW02I(HXRC`BNM-22:)35[$M,84`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%>YN$MHR
M[D`*"26.``.I/M6->JJ4.;[O-DMOF4([LY/1T;7M6.N7*G[+`62Q1AU]9/\`
M#_\`57%F%667T/J:=ZD]:C[=H?+K]QM&,6]-EM_F=/D`9Z"OF5KL:G.V#R>(
M-3EO&9AI4`:&%,_+<GHSGU4=!^-?0XF,<LH1HK^-+63ZP72/J]Y?)6.65..(
M^-77]:D6I>%HBI:P&S`XCS7)#$4JJM5]U]UM\U_D<[IXB@[TWSQ[/=>CZ_,Y
M>ZLIH';SH6XXRORM[>S<"G.G.FDWMWW3]&=%+$4JND'KVZKU6XR"ZFMY?-AN
M&$GW=X/ER?B1U_E[THRE#X=/R_K^K&]C<L/&6HVF!>`7$7<NN&'_``)>!^-=
M<,;4CH]2.0W['QCI\\2M<J]N>[#]XGX$<_H*[88RE)V>C\R+-;F];W,%S'OM
MYHY4_O(P8?I73&2EJF!-5`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`#68*,L<`4A-I*[.0\0RMKFJ#0;1W$0`DOI%_AC[)
MGU;T_P#KUS4:T:4'F-5:+2FGUEUEZ+\[+<M1Y=%N]_)?\$WK=(H85@@C$<<0
MV*@7``'I[5\K4J3J3<YN[>K-TK&+K\\U_>)H%BY229=]U*O_`"RA]/\`>;I7
MLY=1AAJ;S&NKJ.D%_-+_`"CN_N,:C<GR(VK:WBM+:.W@01Q1*%51V`KQ:M:=
M6;J5'=O=FJ22LA;FXBM+:2XG<)%$I9F/8"JHTIUIQITU=O1`VDKLP]*MIM9@
MN+_5%(BNV!M[=E&(HQT/U;J?PKVL;5A@)1PN'UY?C?24GO\`*/PJUGN<4\-#
M$>_/1]'U1G:EX9D@0O:-A5X!`Z#'<?Y^M<].5*NK1^+L_P!'^EK_`)F,JE;#
MR_>:Q[K]5_2,!H)(7`&Z)U/!0X7_`'2#TJ9)<SB_Q.R%3FCS+7T(`Z"4LJA6
MZ%HSMW'Z?G_A0X22UV^\T33'B1HY`Z2-%.A.QP2A/T8=/PHISE!WB_N_K\P<
M4]R]'XM\2:5M"LE]$/\`EG<K\V/:1>OU;->G0QD9Z3(<;;&OI7Q4T>X?RM4M
MY].ES@[AO0?B.?TKT"-;G966I6-_'YEC=P7*>L4@8?I182DKV+=!04`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`8/B?5O[,LP8QYEQ*
M?+@A7EGD/0?3I7,Z;Q=7ZM%VBM9R[1_K^M1*.O/+9=.[_K^M"/P_I9TNP*S,
M)+N=O-N9,YWN>OX#I7B9GC5BZON*U..D5V7^;W9O%-:O<DUW48],TUIV0R2E
M@D$:_>DD/W5'^>F:RR_!RQE94T[+>3[16["<^17(O#VEOI]H\MVXEO[EO,N9
M?5O0>PZ"M<SQL<544:*M2AI%>7?U>[%3CRK7<UJ\LT.;O\^(-:_LU.=/L7#W
M;=I).JQ_0=37T.&7]EX7ZU_R]J)J'E'K+U>T?OU,'[\N7HCI*^<O;<W*]Y/]
MG@+(H:0\*I[FNBC1=65NG7T,*U94HWZ]/-G+M;1:D[B;=\O$;'Y2QQR1C_/K
M7KU,4I)0:O%;=U_7F94<L]C'F3M-ZOMUTMV7=6?G8R[_`$J6U5Q&Y*L,;''!
M_'_]=3*G'2=%W_\`2E_7R(56<9>SQ,;>?V7_`,$S2P`(VF-6ZH?G0_X?YYK&
M]UW\]G_D=7+;9A$2,A""G7"GY:347ON%Y+H5;RPMK\;9HE#8ZM\D@^F>O6NB
MG.I17-';[T+FC)VOJ8;6NIZ#=_:-/GF78>JY5A]<?TKTJ5>%;39B<;'2Z#\2
M]1MR$O9%N%[K-_1O\:N3JP\Q*,7LSTO0_$VF:VH%K-LF'WH9.&'T]?PJH58R
MTZC<6C9K4D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*UY<+;
M6SR.P15!)8G`4#J:PKUO91NM6]$N[)<92]V/4Y?1$?6=4/B"Y!\E0T=BC<87
MHTF/5OY5P9E5^HT?J"?ORUJ/SW4?E^9M'WG=;+;_`#.B=UC0NY"JHR23@`5\
M_&+D^5;FISVDJ=<U8ZY,#]E@S'8H>X_BE/N>@]J]_&R678;ZA#XY6=1_E#Y;
MOS^XQC[\N8Z.OGC8Q_$.HS6L$=G88;4+PF.!?[O]YS[*.:]?*\)"M.5>OI2A
MK+S[)>;>AG4E966Y:TC38=)T^.TMQD*,LYZR-W8^YKDQN,J8VM*M/KLNB71+
MR14(J*LBZQ"J2Q``ZDUQVOH4<SJ-RVHW`CM_F7!![%%^G8GWQQ7IPIQI4^1[
M[_\``,\-%U*OMGLM%^K_`,O^`3*%6#:"'B4<AN"O^?PK-L[6TM3.M%:_NC?L
MIEMTRD$;'G'=OQ]^U/6.G4X*4?K$_:RVV7^?S'7VF+=PG[(X#@CY7'3V]?\`
M/6NKV\:BM66O?K_P2?J;HRYJ&W\O3Y=OR.;NH+NSP;NWWQC(+KU4?^R^M:/"
M2Y.>#NOZW(ABJ<JGLI>[+L_T[_(13'+%E9XI8A_!(1N7Z9QGK7'K%[69U<K0
MT(QA`C++CLGS8^GK^56YKJOT,^2SNC+O]$BN]TD*1AO[T7!_%?\``UVTL9R+
ME?X_Y_YHFTC%#W^DSJ98V<(1M;D8QZ-U%=SC3JJ\&"FUN=[X6^)$D86'4F:Z
MC&!N8@2I_P#%?SJ>>=/26J+Y8RV/2=,U.RU6V$]C.LJ=P.JGT([5T1FI*Z,V
MFBY5""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".1UC0LQ&!1L1.2A'F
M9R&MRR^(=630H25MHL27[IV7JL>?4URTZT</!YE/?:DGWZS^7YV[&T%)149:
M-[_Y?U^IT<<:11K'&H5$&U5`P`/2ODYR<Y.4M6S8P-:DDUC45T"U8B$`/?RK
M_`G:/ZM_+UKW<O@LOH/,*GQ;4X]WUEZ1_/L8S?.^1&]%&D,211J$1`%51V%>
M"YN<G*3U9LE89>W4-C9RW5RX2*)2S$UMAZ$\15C1IJ\GHA-I*[,CP]:S7$KZ
MYJ"%+JZ7$43?\L(NR_4]37JYI7ITHK`8=^Y#=_S2ZOT6R,Z:O[[-ZO#-3$UR
M]55-JC[%QB5A[]%^IZ_EUS790I>ZZC^7]?U^1BY.=14H_/R7]??T,ZR91&7F
M9DE)R9`-I'LRGH.._'OS6C>IW^ZO=B0ZA*UW=+I^<)@&>://"'H/;/\`*FE9
M<QQ5VZL_81^?IV^9I!51%&`J*`%>/L*@[(Q459$-_-';VC7,PSL7Y'C."2>@
M_/ZTTKNQ%:K&E!S91\LV^F37.K*LK2KO9\YV<<+CT^E=.&YG4]UV7]?F>=47
M)1YZJO)[+SZ>GJ<;+=6LQ;]PT!_A\LY'L"*]";ISV5C*BZ]*R<N9=;[A;^<L
M>ZVGB?'.S.#^1_"L704U=G2\3%2Y6F6Q=JTJM>6[1/GY9$&&7Z>OYURSP\H*
MR_$VBX3^%BR26TJ['F1@XZ.N1^(-0HSB[I#<3(U'P^"3-:KY3GD;263U!!Z@
M_A7?1QOV9ZF3C;8IZ=J][HEYEY)H)TZ/&><>_8UUNDI+GI,%)K1GIWASXAP7
M,,:ZL%7(`^T1#(_X&O5:I3E'XT3>#=DSN()HKB%98)%DC895T.0?QK9-/5"V
M)*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`8'B;6CIUFL=K&)[RX?RK>+/W
MF]?H.]<_LEBZOL7*T(J\WV7;U?\`74<&FN?[O430=+&DZ>(F827$A\RXF_YZ
M2'J:\#,L=]<K<T5:"TC'M%;?\$VBK!KNI_V99`Q(9;J=O*MX1U=ST_`=2:>6
MX'ZW5]YVA'63[17Z]A3ERH-"TW^R[`)*WFW4K>9<2_\`/20]32S+&_7*W-%6
MA'2*[16W_!"$>5&G7FV+.:GSXBUS[,#G2]/?,W_3:<=%_P!U>_O7T5/_`(2L
M)[3_`)?55I_=AU?K+9>6NYB_?E;HCI:^=3N;%>[N!;P[C@L3M0>IK:E#GERF
M56?)'F.;MRUU=>;RFTL<,W$C'.3]/\XKKV1V4Z2I+S%U&=+>$%(V6Y)V11C(
MW,?0^G<_KVI1C=F&(FJ<;K=[>H[3K/[%"$$A$[$O(6'RR,?\]J&[CP]'V4+/
M=[E@+M;Y/W+GJIY1O\_A0=)FQNNH:@)V*PV]LQ\O^[))W;WQ5<K^'N>>FJ]3
MGE\$?S_X!U.BV@6'[5+$$DE'"^@_^O\`X5[U##JC#E>[W,%4]O+VCVZ>G?YD
M.H>$=#OPQDL4B=OXX?D/Z<42P\'MH79'+:E\-IDRVEWJR#_GG.-I_P"^A_A6
M,J$UMJ*QSM]I.NZ.I2ZMI1#Z@;T/X]*S<G'W9&;IQYN;J4'N89BN^(P$?>:$
MGYOP)Q3DX2:TL.FZM-/WN;M?I]R)8=R28L[M9!MZ-^[)[XP3@_G2E0A-V3_0
MN.*M&]6-O37^ON&W!WJT-_;AP#TD7:1^/^%9*$J4O=T9T1<*D;Q>ACS:=+:2
M_:=+GD!'12<,/IZUVT\0I:35G_7W$3I75GJC1T#QG?:1/A7$7S#>A7Y'_P!Y
M1WJW"<-8.Y*C';8]1\.^.-.U9(X;EA:73#HQ^1OHW]#3C63T>A3@T=5VXK<@
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`K7MQ%;6DDLT@C1%)9B<;0!R:PKU7324%
M>3T2[L3CSKE.6\/02:K?-XANT9%8;+&%O^6<?=OJW\JX<SJK"4O[/IRN[WJ/
MO+MZ1_,VBEI9:+;T.BFD2"%YI6"1QJ69CT`'4U\_3A*I)0@KMFFQ@Z)%)JU^
M=?NU*I@I8Q,/N1G^,_[3?RKW<QJ1P5'^SJ3UWF^\NWI'\S*'O/F9T-?/FIB^
M(=0GB$6F:;_R$+W*QG_GDG\4A^G;U->QE>%IRYL5B?X5/?S?2*]>O9=C*I)K
MW8[LN:;96^DZ?#90`K'&,!F_B/<D^I-<6+Q53&5I5ZF[_#LEY(N$.561<9E5
M2S$*`,DGM7':Y1R^I74M_=H(%W(1CCAE7UYQ@GT]J]&G!4TT]_Z_K_APP\'.
M7M9;=/Z_K?R)XO+%N%3;)"G4$;63\.WZ8I,Z6[:E*P3[?<G4&S+`N4MT;JH[
MMSW/\JJ6BY3BHKVT_;/;I_G\S17)4A3YB=U;[R_Y]Z@[2AJ,KSE=.M6):89D
M_O1IW//KT%4M-3CQ,W)JA#=[^2-71[!))$BC5DM+?JA7JWI_6O3P-!R_?2^1
MC6E%/ZO#9;_Y?J_+U.F`Q7JAL%`!0`4@,?4?#&C:CN-Q81"1O^6D8V-]<C^M
M82P\'MIZ?U85CE=2^&IP6TN^[\)<#_V8?X5C+#S6VHK'.WFA^(-%4B6VD,([
MH!*GXCG'XU'/.GOI^7^1C.C"3NUK]S^]&0LD)XDA*-_>B;&/P/%3IU1MSU%L
MQSVT%S&?GBEQ_!(-K?AVIQC9-Q97UBTN6<?GT^?;^M2H^G_9B-BR0J>0LBY0
M_P"?K5.4VKS1K&4).T&=-H/C#4]&5(W<W=J./*D8G;]&[?J*4*THZ%N"9Z/H
MGB+3=;C!LYP).\+\./P[_A7;"I&6QBXM&O6A(4`%`!0`4`%`!0`4`%`!0`A(
M`R>*F4E%78SC=7+^(M:_L9<&SMBLE\ZGJ>JQ#^M<\<0\)2>82^*5XTUV76?^
M7GY!"#2Y7OU_R_K]6=`L31*!#C8HP$/;Z&ODG[SN]SIO?<P=29M?U0:/'D65
ML0]\P_B;JL7]37T&#_X2\-]=E_$G=0\EUG^D?O,)>^^5;'1JH50JC`'2OGKW
MU-MBOJ%[;Z;8RWEV^R*)<D^OL/>NG"X:IBJL:-)7DQ2DHJ[,SP[93EI=8U%=
MM[>@'RS_`,L(_P"%!_,^]>CFN(IKEP>'?[NGU_FEUE^B\C.G%_$]V;9`(P1D
M>E>+L:F)KEU';Q>0&81$8=1TSV7V_EBNJC"[N_Z_K_,S]ZI+DC\W_7];%2VA
M,.Z2?(DE.3*F<?EV_E6\I<S.Y*,(J$=D5=1)O+I;%"%RN9YH\\1G^$_7^7-)
M:*YPXANK/V$?GZ=OF70!#&JNOEHJA4EBX`';([?RI'9&*BK(2]N8[6V-Q,"V
M!\CQ]\]!_GBA*[L9UJL:4')D.FV<ZL#*`][=MG>I^[QT_P!U16]&E[::BMCE
M@G1@YR^.7]?<CL+.VCM+=88QP.2?4]S7T-DE9;&$(<B[LL4S0*`"@`H`*`"@
M`H`S-0\/Z1J1)O+"%V/\8&UOS'-8.A3>RL*QRNH_#:)@S:;?,A[),N1^8_PK
M"6'DOA=Q6.9O_#'B#2E(:U>6'^]#^\7\O_K5E)2CI)$VL[]3'\R/S1YL`0CA
MC'\I/X=,TW)2M?8(N<$^5_?_`%<F55$ZO97.'3E3)^[<'ZCBAQC?W'_7]>9<
M,2U'][&S\M?Z^XZ[1/'EU9,EMKL+R1=K@#D#WQPW^>M;QJRB[2+7)47-`[W3
M]0M-2MA<6-PDT9[J>GU':NF,E)70FK%JJ$%`!0`4`%`!0`4`%`'/>)M6ELX5
M@L\M>7+>3;18^\_=C_LKUS6"A#$U'3F[4X>]-^72/J^W^1$'+FYNFR7=]_Z_
MR'Z)I<>D::ELC>9(27EE/WI'/5C7SN88V6-K.H]%LET26R1U17*B+Q!J4EC:
MI!9J)+^Z;RK>,GOW8^RCFMLKP4,14=2L[4X:R?EV7F]D3.5E9;D^BZ9%I.GK
M;1L78G?+(1\TCG[S'W-88_&SQU9U9:+9+^5+9(<(J*LB_7GV[%G-@CQ%KV?O
M:7IK_P#`9Y_ZA?YU]&[Y5@[/2M57_@,/\Y?EV,?CEY(Z2OGMC8KW=P+>'(!9
MVX1?4_X5<(.<N5&=2:IJ[.<MV:\N/.+':OW5<\2'J6KM:4=CKHTW1A9[Z_B.
MO;E;"#?$"LA.U(,9#L>F*$KF=>K[*%^O0;IUJUHFTR;;J0[Y=P^61O;_`#^%
M)ZDX>C[..N[W+:OB3;_JI#_`?NM]*6QT;&7$%OK]KE2L5O;M^Z!^Y))_$W^?
MK5I/X>YY\6J]3VC^".WKW.KT:Q\F/[3-&%FE`.T9P@_QKW\-1]C3MU>YG+][
M4]H_E_7F:U=!04`%`!0`4`%`!0`4`%`!0`4`4-1T73-3'^G644Q_O%<,/Q'-
M82H0EK8+'*ZC\-[.0L^G7<D!_A20;US]>O\`.L98:2^%_?\`U^@K'-WOA+Q!
MI*M+'$94!QFW8MG_`(#UK)\]-[6,YTXRTDBKX>EU.._\K2K>871/)B)3'^\#
MQCZBBG-1VW')U&TU+Y6/6K-KU8]M]%&SC^.$\-^!Z5Z,+M>\)SFOL_<_\[%V
MF:A0`4`%`!0`4`4[Z]CLX'EE8*B*7=CT51U-85YRBE&&LI:)>;(YO>44<[X?
MMY=0NV\0WR;9)EVVL1_Y91>OU;K7GYI6CAJ?]GT7?E=YO^:7^43>&OO&U=W,
M-G:RW-PXCBB4LS'H!7B4*$Z]2-*FKMZ(T;25V8^@6TM[=2Z[?QE)9QMMHWZP
MP]A]3U->QF=>%"$<OP[]V/Q-?:G_`)1V1G!7?,S?KP34P_$5[.SPZ/IS[;V\
MZN/^6,0^\_\`0>]>UE>'IQ4L;B%^[I]/YI?9C^K\C*I)_#'=FGI]E!IUC#9V
MJ;(HEVJ*\S$XBIBJLJU5WE+<N,>56188A%+$X`Y.>U<UK;%'-7\\E]<B-%8J
M?O#."B@^GJ?Z5Z$:2@DW_7]?UU'AK3O-[?U_73\B1-@M@!MDA49.>&7_`#^%
M-G3*75E"S5K^Z.H.IE@3*6Z$_,!W?\??M3?N^Z<%&]>I[:6WV?\`,T05D0JO
M[U.A4_>7\_ZU)W&?J,CS$:=:L9#,,R=VB3OU[^F:I:>\<>(FYM48;O?R1K:'
M8K)*$CW"SMR,(Z_Q#^'GMWKU,!A_^7LOE_F<]9ZJA3^%;_Y?Y_\`!.GKU"@H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&!%#%@H!;J0.M0H).Z0#ZL`H`*`"@
M`H`*`&,ZH,L<<U,FHIR?0ER4=SC]0;_A)=;;3X]W]G6CAKQL8$KCE8_<=S_^
MJN?ZP\%1^NR_B35J:_ECUE_D6J:3:^__`".FZ=*^/M;8Z#F[LGQ#K?V!5)TR
MQ?-R>TLHY$?T'4_E7TM#_A*PGMW_`!JB]W^['K+U>R\M3%^^[=$=)7S>QL4]
M4U"#2]/EO;@G9&.%'5F[*/<FNS!82IC*\:%/=_AW?R)E)15V4O#VGSPK+J.H
MC.H7AW2C.1$O\*#V'\Z[,SQ=.HXX;#_PJ>B\WUD_7\B*<6O>>[-FO(-3'UK4
M%A7RU=E`(!*J3\W9?\:Z*,7>Z(]G[:7)T*5O"T*L\V4E<Y+KT'L?\_C71)W.
MW2*Y8[%/46-[=+IZG8`,W$R=D[+^/O0M%S'#7;K3]C';K_E\R^/W2A9%"*N%
M62/H![CM^HJ3LBE%61'?3QV]LUS-_"OR21GDYZ`?Y(II7=D9UJJI0<V1:;:7
M)/[Q1]MNSN\U3G;QT(]`/K71AZ/MI\JV.--T*?/)7G+^K?([&V@2U@2&,851
M^)]Z^@BE%61*5B>F,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`Z"@#F_%&JRPQPV6FD/?W9V0#LOJY]E%<]-0Q,Y2J/]S3UEY]HKU8E%-J
M7W?YEG2--BTK3TM8B7(^:21OO2.?O,?<U\YCL9/&5G5GIV71+HEY(Z8Q459%
M+Q'J-S`D.G:6`VHWAVQGM$O\4A^@_6NW*L)2GS8K$_PJ>_F^D5Z]?(B<FO=C
MN6]%MK2RT^.QL]P6$8(<$-DYY8'U.:X,=B:F,K2K5=W]WHO0J"459&ATKBU6
MQ1S=J/\`A(]7^V.=VEV3XME_AFE'63W`Z#\:^CKO^R\-]7C_`!IKW^\8O:/D
MY;ORT,5^\E?HCI*^>-BGJ-U]F@Q'S-)\L8]_7Z"MZ5/F]Y[+<RG.S4([LY^`
M&ZG%QN((.460Y#^K#]/\G%=<K1]U'70I^QA:^KW_`*_K3U'WMY]CMOW4;+.S
M!(X2,AF/I[5"5S/$5O91TW>PNGVGV.'87_TESND8])&H;N&'H^RCKN]RP/E.
M%_=,3PIY4TC?8RH]M[=M=!EBMH&S#GF.20=6_GC'UJTG\/5GGQ:KS]K+X([?
MY_(Z_2+3R(//EC"3R#+`?PCKBOH,/05&'+UZF?/[5^T^[T-.MR@H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#)U;5+6QAGEN)U1+==SC<
M,GT&/Q'YBN3%PK5.3#T8MN>G]?UM<SA[]6S>D=?Z\OU,7PS93SS2Z_J:$7=X
M,1QM_P`L(NRCZ\'_`":X<UQ%.G&.`P[]R&[_`)I=7\MD=BUU_K^NYLZE?V^F
M6$MY=N$BB7)/K[#WKR<)A:F+K1HTE=L)245=F;X>LKAC-J^I(5OKS!V-_P`L
M(Q]V,>GJ?>O1S7%4WRX/#/\`=T^O\TNLO\NRV,X1?Q/<TF4SS$*Y5%4C<.[?
M_6Q7F^SC3BI2U;_(SYG4DU'2WYF)KUW<S3)H-O+B6==\]P/^64.<$\?Q'H*]
MW+L-1I0>8R5XQT4>\_\`Y%;O]3-U*B?).WJ;MC#;6]C##9A!`B`)MZ8KYZO4
MG7J2J57>3U9V17*K(E=UB0NY`51DGTK)*5[;@VDKLY>\N9+Z](2,2(1AL,"4
M7T^O?_(KU(QC3A9??_7]?<+#4Y2E[6IIY?U_6Y:\Q!"S%EDB3[Q/5,=<UD=<
MI)*[,^Q0WT[:A(OF0IF.W1CR%_O?4^_:J>BY3BHQ=:?MI;?9_P`_F:*Y"D*?
M.0=4;[P_/^M2=I1U"5YV73K1V+2KF4GK&G^)Z"FM-6<6(FYR5"&[W\D:^C::
MDA4*"+2#&U&'5AV^@KU<#0_Y>R^7^9E649+V,?A7]6_S.DKU`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*=_>"S@!&#(QPBYQFM*<.9
MZ[''C,4L/3NMSAIG;Q!K+1.=UC92;I3VEF_N_05Z>F%H<_VY[>4>_P`U_P``
M\1SE1O4E\<O\OS[:?<=-!>M'A9077'WA@$?A7R6(RE2NZ.GE_P`'_,[\-G%K
M*O\`?_G_`,`RE(\3:[N5MVE:<_`'W9YO7W5?YU<T\HPG)M6JK7^[#_.7Y'M7
M]I+R-^X+[5BA.'<XSZ#N:\"G3NN9[(=2HHOD6[*^IW\.CZ69W#.1A(HQRTCG
M[JCW)KKPF&J9AB.1:=6^D8K=_((J-&%D0^']-ELK:2XO2&U"\82W+#H&[*/8
M#BM<TQL*]2-.AI3AI'_/U>Y4(66N[+LD)16-NPB/4Y'R_6N+VW.N6IK^9@Z"
MIOGINRZKH9&IZ@\D`0`)M8@[3NRW0#\\_E6\,/[._,]]OZ_K<5&H\3.*BM%O
M<@@0VJ#[22'/+3+T)]_3\<_6AVZ'KM]"K?8O[T67`CC`:XF3/3LGX]:2TU//
MK/V\_8QV7Q?Y%\_(!YB[54?++'T`]Q_D4CN2MH17UPEK;?:)QDC[CQ'&X]A_
MG(II7=D95JL:4.9C-*LK@RCS4#7ER?,:56X0>F/0?C75AZ/MJBC]E?U^)QVG
M0I.7VY?U]R.QMXEMX$A3.U!C)ZFO?V1G3@H1LB:@L*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@!CNL:%V.%49)II-NR)E)15V<7XHU62:>.
MSL5/VNYRD'_3-<_-(?2O4P=&"O4J/W(:OS?1'SU:?UJ;JR7N1V\R;3+*+3["
M*U@'R1C&?4]R:Y,56E6J.<]V><ZKJR<F4-;NYG>'2+!BMU=K\S#_`)919.YO
MKV%=6$IPBI8FK\,?Q=E9?JS6A!)<\MOS=W_7H:5C"FFVD<-HK*L284+CI^/^
M<UYV+A];DY55>X4<95I3YU+5[]B_:7@&Y[I@C'DM_"./T'%>%C<NG",8T=4O
MO_X/]?+VL!F%.I)RJ:2?W?U_7F\[3R-=U?\`MB7_`(\+5FBLE/21NC2_T%:X
MK_A-POU./\2=G/R72'ZR/7YDWS2VZ'0;LXV<@]^U?.VL7S<WPE+5+@PPE$8>
M<RD@GH@[M77A::<N>6R.;$-VY(ZR?X>AB6*!W$L8*(%Q'')W]3]>E;3E*3O+
M<]2E1C0CR1'7US]CM\0*1.[;(X2,AF]O;Z5"5S'$5?91TW>PW3[/[#"(XY-M
MPQW2;_NR-W(_^M^(IMW*H4O91MUZEI9`&VG]PY/W6^ZWT-3L;;&;$5O;TWQ*
MQV\&1`",K(W\3_S`JTG\*W."#]M/VLOA6W^9UNC6;6\!FFC"338+*/X1V%?0
M4*"HPY5N8JI*H^>7R78TZW+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`,'Q+JD%E9NTDBK'%\TO/Y+^/^%=.&HSJSY(K5['C9A5=1QH4
M][Z_U_70Y_0K64M+JEZ,7=UC"G_EE'_"GM[^]=6.K1LL/3^"-_F^_P#738\F
MK))>SALK??W_``+FI7T6F6+74V2J=%'5CV`]S7/AZ$L1/V<>OX?\,94J<JDX
MJ)6T.RD@C:[O%_TVZ^>7_8]$'L!6N-KQJ/V=/X([>?G\W^AI5DG)0C\*_K_@
MF@OS/G'`-<SLH?><:NY_<9&L2/?W2Z+:.5W@/=2K_P`LX_[OU;^5=V&C["F\
M5/II%=W_`)+\SNHI4U[1_+U[_+T-BR5;146)`%1=H7^$#V'Y5X6*PD<1>51^
M\^O4>%Q<Z4U)Z^OFS1_M"$6[2R'9L&2O7\O6O`KY=5HSY=UW/IJ&8TJT>:)S
M]U)-J$H)0LC8,NPY*CGY??C'O^=;2DH+V<=E^/G_`%Y=CKP>'M)UZNLG^'9?
M\'U[EL/&+<MN62%.IZ%,?X5S,[ISLG*10L%-[.VHNGF18\N!"?F5?[WU/\JI
MZ+E.+#IUI^WE\O0T,Y4A?WR#@H?O#\_ZU)VF=J,KW,RZ7:/NWKNF)'S1I^/<
M^]5%6]YG%B).<O80Z[^AMZ%9+Y@V!OLL/"(1T8?KQ_.O6P6':7MI_+_,QJ5$
MY>Q@M(_GV_S.CKTAA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`%'4KK[+;_(5,S_+&I/4^OX5E5JQHQYI$N,I^[#<X>XM[C4M;6&8"*UM
ML.%<[A-+ZX]!S48?-5A<.Y)\U2;U_NQ[+U_`TJY72E&T5;2U_P"NWW_(VA+@
M[9`8VS\N3PWT/YUIA\13KZ1W_K\/F?*8S`5\*FY;=_Z_5&)"C:YJYNV(%E9.
M4@0C.^4=7(]!T']*]N;6$H>RC\<U=^2Z+_,SG^YAR+XG:_DNW^9MNS8PN%XS
MG&0!BO.4?YN_Z_U^1P.5E[O9_E_7YE35+Y=-L/-4>8[,J0Q#^-S]T?SKHPU!
MXBKRO1*]WV74VHTN=VOIN_Z^\-(T\V-L3,WF7<K>9<2?WF_H!T%/%8A5I>[I
M&UHKR_5LTK5.>24=H_U_3+_IVQS^GK7&MG_74R>Z_KIW,Z[NMTS1X;;&0.GW
MGZ@?0<$_UKEQ>(5"/)'XG^"[_P"1[.5Y?+$R567PK^O^'+,47D)^\)5^K2`Y
M!)]:^=;N?8V2TCL9]^/M]Y]CR$2,`W,R9&?1:I::G!6?MZGL8[+?_(T2WD@"
M==@4<2I]T#W]/Y5)W)6T(M1NTLK4W$R[F'$;)QN8]!_G-"5W9&->JJ,.9C-(
MTZ4NJ2<W=RWF2SJWW/\`/0#I750HNO.RV1S1_<1][XY?U^!V-O"EO"D,8PJ#
M`R<U[VB5C*,5%61-3*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`CD<1QL[=%&33)D^5-G-W%P]W*\Q`=.@C[K_`/7_`"KP,97]I.RV1UX:
MFXPYI;O^K%=X5=>%\T*,8;[X_$_UKDV.K8HWMU<1J+.WVSRS?*@;ED]20?3W
MJHJWO'+BJEH^SAN_ZN7;>-H(=L#&4H.5D.&S_GM7H4<PFM*NW]>AY=?):<HW
MI.S_``)4E4H2<H0"2'&"!]/SKV(5(U=8:['S-7"U:#Y*BL]?Z\]_6YBZ?')J
ME\VKE0((\K:(V?N]&?V)Q^5>O7DL-!8:._VOT7RO]Y57]S3]BM[7?^7R-LRC
M)1_E<DX#'J:\R*7NM>1S3;]Y/S_,BO9VBC"1D!W.T'(X'=O8<&I<XTXNK/9?
MGT7F;T:$L1-4H?TMOEJ5;&UV/OC9AC.R&8GIW/US_/I7S-:K*K-RENS[_#TE
M0I1IKH/O;LVT(6W5EN9&V1P,.I]1[#KQQ6*\S/$5O9QM'=[#M-M196RPJQ$Q
MYDWC_6-W-.3N50I>RAR]>I8!"9V_N3UVM]TU)ML8ULOVV_.H_)%#$=MLA4E9
M#W8>Y[8]O3G6UERK=G!3_?U/:OX8[?YG;:59_98=\BJLTG+`?P^U>_0I*E34
M$8V<JCJ2W?X+^MS0K8L*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`Q]7FE93%Y<BVZC+R@<9ST^E<6.YU3M%>H\-.,YM/I_7X&8>,,_X2
M)_6O"/1([B5+>`S7/"HN?-3_`#_]:FET)G.-.+E+9%.PA>3-_>*WF3@%"IR8
MD[+_`%/:FW]E'-AX2DW6GN_P78M%=@#'YE_ADC[?AV_#\J1V%22Y:]O4MH<-
M%%\\TJC)`/W5&/7V[5K"<J/OQ=F<%?EKS]C:\>OZ%Y2\8RH62''!0<CGT[_A
M7JT,P4]*NC[_`-?UZ'BXO)7#WJ&OE_7]>H-+;_96G9E\E?F+'G&,Y_E7J:R:
MM_7;RZGS_LW!N#5M5ZZ_UZ&:L7VR0[B648SM.3&O]WZ]SWZ#!KQ\RQ'//DB]
M(_B^_P"A]ADN#^KT.>:U?]+T[V_S-%F$<+%]LD"#DC@H`/Z?A7D'KRE9.3*%
M@IO96U*9?-C.4@3/S1IGK]3^>*MZ>Z<>'3JR]O+Y>G_!-%<[2!^^C'8_>7_/
M^<U!VF7J$LEY<+I5J[,A`:X;^)$_NY]3[_UXTCI[S.*O)U9>PA\_0W]%T]79
M'VL+6#B)"",L._T'\Z]7!8=)>UEN]C.K)M^SCI&/Y_Y=SHJ]$04`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,50BA5``'0`4]R8Q459
M;%&ZTN-R7MB(7/;'RG\.WX?K7%6P<*FJT9O"K*)S%_:RR:O':SJD,,?[P(2"
M)F!]/0?X9KQ)+D;BMUH*2=>HD_A6OJ_^`7,;6^7]TQ/3JIJ-CNV*NH7)M8LQ
M(5NI#LC0<J['_/M515S"O5]E'3=["6=K]BAVM(R7#'+RMRLK'_/L:3ES:A0I
M>SC;KU)MSQO\_P"Z8\`]58_7_'!]Z#H,R\G^U7C)"JA(F"N<</+V![8'?\JZ
M*5:=*+47:_Y'FNG'%XBUM(?G_P``T((UM%Q,2CDY:8'Y7)]?2N=NYZ<I7*E\
M?MUZMDY"PQ8:YE3(!]%/\^].+MJ>?5?MZGL5LM_\C290N&<>65'^L3ICW]JD
M[MBIJEV+"W,TJCSS\D3)QO;TQ_\`K'%5&/,[&->LJ4;]1=%TZ572&3Y[NX)E
MEG4]/7^?`Z?2NO#4E6J6?PHY&IT*6C]^7]?@=I%&D,2QQ@*B#``["O=)2459
M#Z!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%
M673[*:Y6XFM89)E&`[("0*Q=&#ES6#8I7.E%5S;-N4#F.0Y_)C_7\ZX:^!C;
MFAH=$*[6DCG+6WEFOY;JYBVF/,<4$GWD7U/N?Y5Y3::Y8DTH2J5'5GZ+^O,O
M+T*)R,<Q/UI'84-0GD5%L[/(GN/E$3K_`*L=V^@_'VJDENSEQ-5QM3A\3_#S
M);:RBAMTMX0<(.8Y?O9[D'_]8I.3>K-:%)48<D2*YNI;1!%#\\LIV10N/FS_
M`(#UHM?<C$UO9QM'XGL2:?9?8;=8H7_>GYI%?I(W<^U-N[*H4O90MUZDXD6/
M//D-R2DA^4XZX_\`K?E2-F[&19L+V^.IR;8XX_EM8F'#=BWU)_IQ6RB]*<=V
M>="2J2>(G\,=O\SM]*LEM+;<8U6:3YGP.G^S^%>[0HJC'E1/,Y^^_P#AC0K8
M84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!GC1]/$\TZVJ+-,07D'WCCW[5S?5:5K<HXR<7=&?J5FUG;R3M^\AC!;('
MSKW_`,X_*O/K8"4=:>IN\5"G%RJ:6,73K>1@U_=H7FG[9YB7L!_7'>N&4E\*
M(PU*3DZU3XG^"+DKJL+22D/$G+-T9/4_A^=1Y([)245=E#3D-W(VI3J9%8;(
M5)^:-/7ZGKZU3]WW3CP\74E[>?7;T_X)H\E?^>J?^/"I.TR-3=]0N5TJV+/$
M,-<-CE!_=^IK2"Y5SLXJ\G5E[&/S]/\`@G1Z%IZ@+)S]GB.V%".A'!_`=.?>
MO5P-%Q_>2W9G6Y)V@MH_I_E^9T%>B(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".6-)(RCC((J914ERO83BGN
M9\.@V-M`T=K&T)+%BVXDDGUR>:Y7@Z35C2$Y0V.:UV`?VI;V%RZ11/EV?=CS
M2.B8_7\J\5KDG)+[(JC=><:?V>O^1;?Y,-+^[*C_`%J<+^/_`->H/0V*^J7O
MV"V,KKF9ODBV'[[>F*<8\SL88BM[*%^HNEZ5,3Y!)-U*?-FN%/3U_P``/\*Z
ML/2]O.W1&"C*A3T^-_U^!V$$*01)%$NU$&%`KWC",5%61+06%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M$9BC:0.R*748#$<BI<$W=H"C=:9&P+0?NVZ[?X3_`(5PXC"0DG):,VA6<=SC
M;91<:W=2F2/S+5Q'!`#N'(Z_CVQ7E07-&*CU(A[]1U9[1V_S.VTRT^R6^'"B
M1SEMO0>U?04J2I0449+F;<I=?P+U:E!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!7,<:2J415+
M/DX&,G::4(Q5[(RJ;Q]?T98IFH4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
6`4`%`!0`4`%`!0`4`%`!0`4`%`'_V0``
`


#End
