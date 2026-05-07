#Version 7
#BeginDescription
Version 1.2   26.05.2008   th@hsbCAD.de
   - Einfügemethode für LUX-Gehrung ergänzt
   - Schraffurmuster ANSI 31 voreingestellt
Version 1.1   21.03.2006   AL
   - Materialname "Montage GKB"  brichtigt (Z. 24)
Version 1.0   15.12.2005   th@hsbCAD.de
   - konvertiert gewählte Platten in Montageplatten
   - schraffiert Montageplatten
   - GKB Platten erhalten vordefinierte Farbe
   - zusätzliche Platten können über den Befehl HSB_LINKTOOLS ergänzt werden
   - es werden Platten mit der Zeichenkette 'Montage' in der Materialbezeichnung erkannt




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dHatchDensity(0,U(200), T("Hatch Density"));

//on insert
	if(_bOnInsert){
	
		PrEntity ssE("\n" + T("Select Sheets"),Sheet());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		
		for (int i = 0; i < ents.length(); i++)
			_Sheet.append((Sheet)ents[i]);

		Sheet sh[0];
		sh = _Sheet;
		for (int i = 0; i < sh.length(); i++){
			String sMat = sh[i].material();
			String sMont = T("Montage");
			sMat.makeUpper();
			sMont.makeUpper();			
			if (sMat.find(sMont,0) < 0)
				sh[i].setMaterial(T("Montage") +  " " + sh[i].material());
		}
					
	}

// allow dbCreate by other instance (entity to be casted into sheet)
	if (_Entity.length()>0 && _Sheet.length()<1)
	{
		for(int i=0; i<_Entity.length(); i++)
			if(_Entity[i].bIsKindOf(Sheet()))
			{
				Sheet sh;
				Entity ent = _Entity[i];
				sh = (Sheet)ent;
				
				String sMat = sh.material();
				String sMont = T("Montage");
				sMat.makeUpper();
				sMont.makeUpper();			
				if (sMat.find(sMont,0) < 0)
				{
					sh.setMaterial(T("Montage") +  " " + sh.material());
					_Sheet.append(sh);
				}
			}	
	}

// declare standards
	if (_Sheet.length() < 1){
		eraseInstance();
		return;
	}
		
	Element el = _Sheet[0].element();
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ(); 
	
	Sheet sh[0];
	sh = _Sheet;

// assign to element
	assignToElementGroup(el,TRUE,0,'E');	

// Display
	Display dp, dp1(-1),dp2(-1),dp3(-1), dp4(-1),dp5(-1), dp_1(-1), dp_2(-1), dp_3(-1), dp_4(-1), dp_5;
	dp1.elemZone(el,1, 'Z');
	dp2.elemZone(el,2, 'Z');
	dp3.elemZone(el,3, 'Z');
	dp4.elemZone(el,4, 'Z');
	dp5.elemZone(el,5, 'Z');				
	dp_1.elemZone(el,-1, 'Z');
	dp_2.elemZone(el,-2, 'Z');
	dp_3.elemZone(el,-3, 'Z');
	dp_4.elemZone(el,-4, 'Z');
	dp_5.elemZone(el,-5, 'Z');
	
// show sheets
	int nCnt;
	String sMont = T("Montage");
	sMont.makeUpper();
	for (int i = 0; i < sh.length(); i++){
		
		String sMat = sh[i].material();	
		sMat.makeUpper();	
		if (sMat.find(sMont,0) > -1)
		{
			int nColor = sh[i].color();
			//append to _Entity
			if (_Entity.find(sh[i])<0)
				_Entity.append(sh[i]);
			setDependencyOnEntity(_Entity[_Entity.length()-1]);
			
			nCnt++;
			if (sh[i].myZoneIndex() == 1)
				dp = dp1;
			else if (sh[i].myZoneIndex() == 2)
				dp = dp2;
			else if (sh[i].myZoneIndex() == 3)
				dp = dp3;
			else if (sh[i].myZoneIndex() == 4)
				dp = dp4;	
			else if (sh[i].myZoneIndex() == 5)
				dp = dp5;
			else if (sh[i].myZoneIndex() == -1)
				dp = dp_1;
			else if (sh[i].myZoneIndex() == -2){
				dp = dp_2;
				nColor = 60;
				sh[i].setColor(nColor);
			}
			else if (sh[i].myZoneIndex() == -3)
				dp = dp_3;
			else if (sh[i].myZoneIndex() == -4)
				dp = dp_4;
			else if (sh[i].myZoneIndex() == -5)
				dp = dp_5;																								
	
						
			dp.color(nColor);
			PlaneProfile pp;
			pp = sh[i].profShape();		
			/* old hatch approach
			// create hatch
			LineSeg ls = pp.extentInDir(vx);
			PLine pl[] = pp.allRings();
		
			if (pl.length() < 1)
				continue;
			PLine plHatchOL = pl[0];

			Vector3d vHatch = vx+vy;//ls.ptStart() - ls.ptEnd();
			vHatch.normalize();
			Vector3d vHatchY = vHatch.crossProduct(vz);	
			
			int nNumHatchLines = Vector3d(ls.ptStart() - ls.ptEnd()).length()/dHatchDensity * 2;
			
			Line ln(ls.ptStart(), vHatch);// + vx * vx.dotProduct(ls.ptStart() - ls.ptEnd())	
			for (int k = 0; k < nNumHatchLines ; k++){
				Point3d ptHatch[0];
				ptHatch = plHatchOL.intersectPoints(ln);
				//ln.vis(k);
				for (int h = 0; h < ptHatch.length()-1; h++){
					PLine plHatch(ptHatch[h], ptHatch[h+1]);
					dp.draw(plHatch);		
					h++;
				}//next h
				ln.transformBy(vHatchY * dHatchDensity );
			}// next k
			*/
			
			// new hatch approach
			Hatch hatch ("ANSI31",dHatchDensity/10);
			dp.draw(pp,hatch);
		}
	}
	
	if (nCnt < 1){
		eraseInstance();
		return;
	}
	
	if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Sheet shDebug[0];
		shDebug = el.sheet(-1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
	}	





#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``@&!@<&!0@'!P<*"0@*#18.#0P,#1L3%!`6(!PB(1\<
M'QXC*#,K(R8P)AX?+#TM,#4V.3HY(BL_0SXX0S,X.3<!"0H*#0L-&@X.&C<D
M'R0W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W
M-S<W-S<W-__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`6@!@`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/?Z`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!
M"0H))P!U)H`K?VE8?\_MO_W]7_&H]I#NB^278JMXET%'*-K>GJRG!!ND!!_.
MI]M37VE]X_95']E_<59?&OAF&38^N61(_NRAA^8J7B*2^T4J%1]"M/\`$/PG
M;[0^M0G/38K/_P"@@XJ7BJ*ZC6&JOH5IOBAX1BCW+J;2G^ZD$F?U`I/&45L_
MP*6%J]BL_P`6O"RHS":Y8@9"B`Y/MS4_7:?F5]4J%7_A<OAS_GUU'_OTG_Q=
M3]>I]G^'^97U.?=?U\BH?C5I8)QI5V1V.Y:GZ\OY1_4GW*\GQKB$A\G0)7C[
M,UQM)_#:?YU#Q]MH_C_P"U@?[WX%:?XU718>1H*(,<[YRW\E%2\>^B&L$ENR
MK-\9]7*`0Z5:1MGK(S,,?F*EXZ?1(I8*'5LK2?&/Q$\95;73D)Z,$8D?F]+Z
M]5\ON8_J=-=_O*O_``MKQ3_STLQ_VR'^-3]<J]_P*^JTBI_PM#Q=_P!!A/\`
MP&C_`/B:GZU7[_D5]6H]OS*Y^(GBHS^;_;DF[.<;%V_EMQ4_6*U[W8_84K6L
M=IX4^+-[>ZE9:7J=G'-)<3+")XODP6.`2.AZ]L5UT<9-M1DMSFJX6"3E%GK=
M>F><%`!0`4`%`!0`4`%`!0`4`%`!0`A(4$DX`ZDT`5O[2L/^?VW_`._J_P"-
M1[2'=%\DNQ5;Q+H*.4;6]/5E."#=("#^=3[:FOM+[Q^RJ/[+^XK3>-/#,$FQ
M]<L\_P"S*&'YBI>(I+[12H5']DJS_$/PG;[=^M0G=TV*S_\`H(.*EXJBNI2P
MU5]"M-\4/",4>Y=3:4_W4@DS^H%)XRBMG^`UA:O8K/\`%KPLJ,PFN7(&0H@.
M3[<U/UVEYE?5*A5_X7+X<_Y]=1_[])_\74_7J?9_A_F5]3GW7]?(J'XU:6"<
M:5=D=LLM3]>7\H_J;[E>3XUQ>8?)T"1X^S-<!3^04_SJ'C[?9_'_`(!2P7][
M\"M/\:KHL/(T%$&.=\Y;^2BI>/?1%+!);LJS?&?5R@$&DVD;9Y,C,PQ^8J7C
MI]$BE@H=6RM)\8_$3QE5M=.0GHP1B1^;TOKU7R^YC^ITUW^\J_\`"VO%/_/2
MS_[]#_&I^N5>_P"!7U6F5/\`A9_B[_H,)_X#1_\`Q-3]:K]_R*^K4>WYE5_B
M#XJD<N==E!/]U0!^0%2\15?5C5"DNA6F\:>(YWW/K]\#C'[N5E'Y#%2ZU5_:
M?WE*E371?<59_$FLW(`GUK4)`.@:=CC]:3G4>[_$:A!;+\"M+JEY-&8YKZYE
M0]5>0D']:EN3T9226Q6,@(P=Q_X%4\H[B;E_NG\Z=F*Z$WC^X/UHL%PW_P"P
M/UHL%PWGL`/PS18+AYC>WY"BR"X;V]A]!19!=AYC_P!]OSHL@NPWO_>/YT[(
M+L:3DY-`@H`*`"@`H`*`"@#H?`L*3^.=&1\X%PK<>HY'ZBM:*O4CZF=5VIOT
M/IFO>/%"@`H`*`"@#PV3XQ^(GC*K:Z<A/\01B1^;UX_UZKY?<SU?J=-=_O*O
M_"VO%/\`STL_^_0_QJ?KE7O^!7U6F5/^%G^+AUU=!_V[Q_\`Q-3]:K=_R*^K
M4>WYE5_B#XJD<N==E!/95`'Y`5+Q%5]6-4*2Z%:;QGXDF?>^OWP.,8CF91^0
MP*EUJKZO[RE2IKHON*L_B36;D`3ZUJ$@'0-.QQ^M)SJ/=_B-0@ME^!6EU.\G
MC,<U]<R(>JO(2#^M2W)Z,I)(K&0$8.XC_>J>4=Q-R_W3^=.S%=";P.BC\318
M+AO_`-@?K18+AO\`10*+!</,;V_(4607#>WM^0HL%P\Q_P"^WYT6078;W_O'
M\Z=D%V-))ZDFC804`%`!0`4`%`!0`4`%`!0``$\`$_2C8!WEO_<;\J5T#T5V
M'EO_`'&_*BZ(=2"U;0OE/Z#\Q1S(S^LT/YU]Z#RG]!^8HYD1]=P_\Z#RC_>%
M',9_VCA5]O\`!_Y`8L+DLN/QHYC6ABJ5=M4WL)M7&2W3T%%V=5D/\I"`0[8/
M^S_]>ES,\_%8Z&&FH--Z7#RE'<G]*.9G&\X@MH?C_P`.+Y:?[7YTKLS></I#
M\?\`@!Y:#L?Q-%V0\XJ6TBA=B?W1^M%V0\WK]E^/^8;4_N#\S1=F?]JXCR^X
M;(=I7``X]!36I[F`K3K45.;NQI8[`<+U/\(IVU.^^AT?@!V;QYI&2<>=T_`U
MM0252/J8UF_9L^E*]X\4*`"@`H`*`/D6OG#W@H`*`"@`H`*`"@`H``,G`H`=
ML?\`NG\J+H=K!Y;_`-QORI71G[2'</*8#H/S%%T*%6G-VC)-^J#RSQRH'U%%
MS6P[RC_>6ES'-6Q5&A+EJ2L_G_D'DG^\OZT<QS/,L,MI?@P\G'5A^`HYB)9K
MAUW?R%\H?WC^5',0\WHK9/\`#_,/*4?Q$_ABCF9F\X@EI!B^6GO^=*[(><Z:
M0_'_`(`W:@EVX/7'6G=VN>]!J23);*)+F^@@=<+(X4D'GDU-1N$')="9RY8M
MKHCL#X9TQ%`,3E_]\\?_`%Z\?Z[6?4\CZ[5\ARZ!IBJ!]F!]RQ_QI/%UNY/U
MRMW_``1B^([*VL8K86T*Q[BV>,YZ>M=N#J3J.7,SNP=6=3FYGV_4P6=@%P<<
M=N.]=Z2.]LE5F\M>3T]?>H:5SYC-*M15[*3M;N*23U)-%CRY5)R5I.XE!`4`
M%`!0`4`-D_U1^H_K36Y[>3_'/T(Q_JS]1_6JZGT70E3_`%:_Y[U+W/F<W_CQ
M]/U8M(\@*`"@`H`*`(Y>J_2JB?79=_NL/G^;&MPJCVS5([V=;\,$5_B%I@90
MP'F$9&>1&V*Z,-_&C_70PQ&E*7]=3Z+KVSQPH`*`"@`H`^2_+3W_`#KYJ['_
M`&RO^??X_P#`%$49('S?G2YFB89M*4E'EW(\KM)V#@^]5K<^@'IL<,3&HP1T
M)_QJ7==3S<PQ,\/!.'5BX4=%`_"@\5YGB6])6^2%X'\*_D*1F\PQ,MY?D&<=
M`!]!B@AXW$/[;%W$=S18AXFLU9S?WL-S=,FBQFZLVK.3$H("@!&_U;_3^M-;
MGIY5_O'R9$?]6/J?Z5?4^JZ$J?ZM?\]ZA[GS.;_QX^GZL6D>0%`!0`4`%`$9
M_P"/@_[W]:K[)]U2^&)8TDXU>T(ZB5?YUG7_`(4O0FK_``Y>C_(]!KYX^>"F
M!S7B[_5VGU;^E>EE^\OD>I@-I?+]3F6Z+]/ZUZB/29*O^K3Z?UJ'N?*YK_O'
MR0M(\P*`"@`H`*`"@!LG^K_$4UN>]DR7OOT_4CZ1_4_Y_G5=3W^A*O\`JU^G
M]:E[GR^;.]=+LO\`,6D>4%`!0`4`%`$<O5?I51/KLN_W6'S_`#8UNB_3^M4C
MO9UWPN_Y*'IGTE_]%M71AOXT?ZZ,Y\1_"E_74^BJ]L\@*`"@`H`*`/DVOF#P
M0H#8B?\`C_WO\:M=#[YCHONM]12D>-FZ_<Q?G^C'U)\T%`!0`4`%`!0`4`(W
M^K?Z?UIK<]/*O]X^3(C_`*L?4_TJNI]5T)4_U:_Y[U+W/F<W_CQ]/U8M(\@*
M`"@`H`*`(S_Q\'_>_K5?9/NJ7PQ)]*_Y"UI_UU7^=17_`(4O0FK_``Y>C_(]
M"KYX^>"@#F_%ZE8K,GN6_I7HY>]9?(]/`;2^7ZG,-T7Z?UKU4>FR5?\`5I]/
MZU#W/E<U_P!X^2%I'F!0`4`%`!0`4`-D_P!7^--;GOY-M4^7ZD9_U8^I_I5=
M3WNA*O\`JT^G]:E[GRN:_P"\?)"TCS`H`*`"@`H`CE^\!Z"KCL?88!<N&@OZ
MW&MT7Z?UIH[6=O\`"2))/'D+,N3'#(R\]#C'\B:ZL*OWJ.;$NU)GT#7LGDA0
M`4`%`!0!\FU\P>"%`$3_`,?^]_C5KH??/J.B^ZWX4I'CYM_NZ]5^3'U)\R%`
M!0`4`%`!0`4`(?N,/:FMST\K:6(2\F1'_5CZG^E5U/JNA*G^K7_/>I>Y\SF_
M\>/I^K%I'D!0`4`%`!0!&?\`CX/^]_6J^R?=4OAB3Z5_R%K3_KJO\ZBO_"EZ
M$U?X<O1_D>A5\\?/#U4!=[<CL/6I;Z(#F/%[%EM2>I+?TKU,O5N;Y'IY?M+Y
M?J<PW1?I_6O41Z;)5_U:?3^M0]SY7-?]X^2%I'F!0`4`%`!0`4`-D_U?XTUN
M>_DVU3Y?J1G_`%8^I_I5=3WNA*O^K3Z?UJ7N?*YK_O'R0M(\P*`"@`H`*`(I
M?]8?H/Y5<=C[+!?[O#T$;HOT_K31UL[KX0_\CRO_`%[R?TKJPG\5'+B?X;/?
MJ]D\H*`"@`H`*`/DVOF#P0H`C;[\O^>]4MD?>1?-&["+HP_&B1Y6;)O#JW=?
MJ25)\P%`!0`4`%`!0`4`'8_0T'H9;_O4?G^3(3_JQ]3_`$J^I];T)(_]4/J:
ME[GSF<+WXOR'4CQ0H`*`"@`H`C/_`!\'_>_K5?9/NJ7PQ)]*_P"0M:?]=5_G
M45_X4O0FK_#EZ/\`(]%51C<WW1^I]*^<;Z(^>&LQ8Y/_`.JFE8#F?%W^KM/J
MW]*]/+]Y?(]3`;2^7ZG,MT7Z?UKU$>DR5?\`5I]/ZU#W/E<U_P!X^2%I'F!0
M`4`%`!0`4`-D_P!7^--;GOY-M4^7ZD9_U8^I_I5=3WNA*O\`JT^G]:E[GRN:
M_P"\?)"TCS`H`*`"@`H`BE_UA^@_E5QV/LL%_N\/01NBCVIHZV>@_!J!9/&4
M\A)!BM'9<?[RC^M=F#5ZOR.3%.U/YGN]>N>6%`!0`4`%`'R;7S!X(4`1M]^7
M_/>J6R/NJ?P+T"'JWT_J*)'GYG_NS^1)4GRH4`%`!0`4`%`!0`=C]#0>AEO^
M]1^?Y,A/^K'U-7U/K>A)'_JA]3_2I>Y\[G'QP'4CQ`H`*`"@`H`C/_'P?][^
MM5]D^ZI?#$L:3C^U[3/3S5_G6=?^%+T)J_PY>C_(]#9MQ]`.`/2OGDK'SPVF
M!S7B[_5VGU;^E>EE^\OD>I@-I?+]3F6Z+]/ZUZB/29*O^K3Z?UJ'N?*YK_O'
MR0M(\P*`"@`H`*`"@!DO"+]351W/HLG24)/S&'_5CZG^E5U/;Z$PZ#Z"H/DL
MR_WJ7R_)!2//"@`H`*`"@"*7_6'Z#^57'8^UPRM0A;LOR$?[WX#^5-'0ST7X
M+?\`(VWO_7DW_H:5VX+^+\O\CDQ?\/Y_YGN=>L>6%`!0`4`%`'R;7S!X(4`1
MO]^3WY_452V1]S1?-2BUU2"'JWT_J*)'!F?^[/Y$E2?*A0`4`%`!0`4`%`!V
M/T-!Z&6_[U'Y_DR$?ZL_4?UJ^I];T)(_]4/J?Z5+W/G<X^.`_:W]T_E2NCR/
M8U/Y7]P;3Z47-5A,0].1_<Q,>Z_F*"U@,2].0.!U(_.@U668J_P_BO\`,,K_
M`'Q^M&IHLIQ#=M/O&,0UQE>F15+2)])1BX0C&6Z2)M*_Y"UI_P!=5_G45_X4
MO057^'+T?Y'H5?/'SP4`<UXN_P!7:?5OZ5Z67[R^1ZF`VE\OU.9;HOT_K7J(
M])DHX51[5!\EF;;Q4OE^2%I'GA0`4`%`!0`4`,E^XOU/]*J.Y]'D_P##EZC#
M_JQ]3_2JZGM="8=!]!4'R69?[U+Y?D@I'GA0`4`%`!0!%+_K#]!_*KCL?;8;
M^!#T7Y"/][\!_*FC=GI?P4@W>(=1N-V-EKLVXZ[F!S_X[^M=V"7[QOR./%OW
M$O,]MKU3S`H`*`"@`H`^3L$=1CZU\P>4L)B&[<C^X3'N/S%!HLOQ+=E#\AC?
M?8=B/Y52V/JZ$7"E&,MTE^0V+@MDXXIR,L51=>C*G'=_YDFY1W_(5-F>+')Z
MOVI+\?\`@!O3U/Y469K')GUG^'_!`,#T5FHL:1R:/6;^[_AQ<G_GFU+YFBR>
MBMV_P_R$W$?P`?[QIV-%E.'2L[_>&X^B?G_]>BQHLMPJ5N7\7_F)O(_B4>V,
MT6-%@<,E;D0F_P#VU_+_`.M3L;0H4:;O&*3]!"8]N`6'/I1J;:`'55VAF`SZ
M?_7HL%[:";E_NG\Z=F*Z#<O]T_G19A<3?_L+^M%@N&_T4"BP7#S&]OR%%D%Q
M4=MZ\XY[<4-*PTW<M:;_`,AFV_Z[#^=95OX4O0RK?!+T?Y'H%?/GSHY5W>P'
M4^E)NP'->,&REH`,*"V!^5>EEZLY?(]/+]I?+]3EVZ+]/ZUZJ/39,.@^@J#Y
M+,O]ZE\OR04CSPH`*`"@`H`*`&2_<7ZG^E5'<^CR?^'+U&'_`%8^I_I5=3VN
MA,.@^@J#Y+,O]ZE\OR04CSPH`*`"@`H`BD_UA]N*N.Q]O03C2@GT2_(1_O?@
M/Y4T;,]1^"7_`"%=6_ZXI_Z$:[\%\;]#BQGPH]GKU#S0H`*`"@`H`^2-R_W3
M^=?-V9[]T)O']P?K18+BB3'15HL.XGF'G`4?0"BPKAO;L<?08HL@NPWO_?;\
MZ+(+L,2,/XB*-$&K+::-JDFW9IMTV[IB%CG]*OE?8FZ1=3P?XE=U0:#J`).!
MFV8#\R.*KV53^5_<R?:0_F7WEV+X=^+)9`BZ+,">[,JC\R:M4*K^R2ZU-=2[
M!\*?%LKE7L8H1C.Y[A"/IP35+"UGT_(EXFDNI=@^#OB65B));*$#H6E)S^2F
MJ6#JLEXJFB[!\%-693]HU2SC/8(&;^8%6L%4ZM$O%PZ)EV'X(.8\S:\JOZ);
M9'ZL*I8%]9?@0\8ND2Y%\$M/6,";6+AW[E8E4?ES_.J6!761+QCZ(NI\&/#H
M10]YJ!;')$B`$_3;5_48=W^'^1/UR?9%]/A/X35U8VL[`'.TSM@^U7]3I$_6
MJA<C^&WA"*1771D)'3=+(P_(MBJ^JT5T_%D_6:O?\B[#X*\,P2;TT.RST^:(
M,/R-4L/27V277J/J?/GB5%M_%^K0PJ(XH[V541!A5`<X``Z"O%JQ2E))=6>O
M3;<8^B*.E?\`(6M/^NJ_SK"O_"EZ$5?X<O1_D>AJI8X''OZ5\ZW8^>%9A@*O
M"C]?>DEU8',>+O\`5VGU;^E>IE^\OD>I@-I?+]3F6Z+]/ZUZB/29,.@^@J#Y
M+,O]ZE\OR04CSPH`*`"@`H`*`&2_<7ZG^E5'<^CR?^'+U&'A%'U-5U/:Z$W0
M#Z#^59GR&8N^)DUY?D@H.$*`"@`H`*`(9/\`6O\`4U:V/N:?P+T!_O?@/Y4T
M:,]5^",#&[UB<$;%2-".^26/]*[\"O>;.'&/W4CV.O4/."@`H`*`"@#S&/X*
M:0LBF35+QD[@!03^.*\]8&/5G=]<?1%Z'X.^&8I-SR7TH_NO,H'Z*#5K!4UU
M?]?(AXN?9%R#X5>$H7+-8R2C&-KSOCZ\$52P=);DO%5.A=@^'?A.WW;-%A.[
MKO9G_P#0B<5:PM)="7B*KZEV#PAX<MT*1Z%88)S\UNK'\R*I4*2^RB76J/[3
M+D.C:7;Q^7#IMI$G7:D"@?H*I4H+:*)=2;W;+B(D2!(T"(.BJ,`5:26B);ON
M.IB"@`H`*`"@`H`*`"@`H`*`"@`H`^8/%7_([:S_`-?TO_H9KY^M\<O5GN4O
MACZ(H:2,ZO:#_IJO\ZYJ_P#"EZ$U?X<O1_D>B,P`V+T[GUKYU+JSYX95`<UX
MN_U=I]6_I7I9?O+Y'J8#:7R_4YENB_3^M>HCTF3#H/H*@^2S+_>I?+\D%(\\
M*`"@`H`*`"@!DOW5^IJHGTN4)>P;\_T0QNB_3^M4CV&3=E^@_E69\=CO]YF%
M!QA0`4`%`!0!#)_K7^IJUL?<T_@7H#_?(]#BFMC1[GKOP/\`]7KGUA_]GKT<
M#O+Y?J<&,VC\_P!#UNO2//"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`^8/%7_([:S_U_2_^AFOGZWQR]6>Y2^&/HC/TK_D+6G_7
M5?YUSU_X4O0FK_#EZ/\`(]"KYX^>"@#FO%W^KM/JW]*]++]Y?(]3`;2^7ZG,
MMT7Z?UKU$>DR8=!]!4'R69?[U+Y?D@I'GA0`4`%`!0`4`,E^ZOXU43Z;*/\`
M=WZO\D,;HOT_K5(]=DW9?H/Y5F?'8[_>9A0<84`%`!0`4`0O_K&^IJUL?>62
MT0/_`*QOJ::V&]SV#X(0NMIK,QQL=XE'U`8G_P!"%>C@5\3]/U//QC^%>OZ'
MK%>D<`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'
MR_XK_P"1VUC_`*_Y?_0S7S]7XY>K_,]RE\,?1?D4-*_Y"UI_UU7^=<]?^%+T
M)J_PY>C_`"/0J^>/GA0"2`!DTM@.;\8;0EHJ\X+9/KTKTLOO>7R/3R_:7R_4
MY=NB_3^M>JCTV3#H/H*@^2S+_>I?+\D%(\\*`"@`H`*`"@!DOW5_&JB?391_
MN[]7^2&-T7Z?UJD>NR;LOT'\JS/CL=_O,PH.,*`"@`H`*`(7_P!8WUJUL?>O
M<'_UC?4TUL#W/:/@G_R`]3_Z^!_Z#7IX':1YV,W1ZA7H'"%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!\P>*O^1VUG_K^E_]#-?/
MUOCEZL]RE\,?1&?I7_(6M/\`KJO\ZYZ_\*7H35_AR]'^1Z$`20`,GTKYW8^>
M'DA%VJ<GN1_*EOJ!R_B[_5VGU;^E>IE^\OD>I@-I?+]3F6Z+]/ZUZB/29,.@
M^@J#Y+,O]ZE\OR04CSPH`*`"@`H`*`&2_=7\:J)]-E'^[OU?Y(8W1?I_6J1Z
M[)CP<>G%9GQ>,;>(G?NPH.8*`"@`H``,G`H&DY.R(&.78CIFM%HC[Q[BO_K&
M^M"V![GM7P4C=?#^HR%2$:Y`!]2%&?YBO3P/PMGG8S=(].KT#A"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`^8/%?'C;6/\`K_E_
M]#-?/U?CEZO\SW*7PQ]$9^E?\A:T_P"NJ_SKGK_PI>A-7^'+T?Y'HQ_=#'\9
M'/M[5\YN?/$=4!S7B[_5VGU;^E>EE^\OD>I@-I?+]3F6Z+]/ZUZB/29,.@^@
MJ#Y+,O\`>I?+\D%(\\*`"@`H`*`"@".7^$>V:J)]3E:2P^G=C6Z+]/ZU2/49
M.?O&LSXK%?[Q/U?YB4'.%`!0`4`*OWU^M#V-*/\`$CZHK`9(`ZUH?<BL<NQ'
M3-"T0/<]U^#/_(FW/_7Z_P#Z`E>K@?X;]?T1YF,^->G^9Z)7<<84`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'R_XL&?&^K\=+^7_
M`-#-?/U?CEZO\SW*7PQ]%^11TDD:O:$'!$J_SKFK_P`*7H35_AR]'^1Z#7SY
M\\%`'->+O]7:?5OZ5Z67[R^1ZF`VE\OU.9;HOT_K7J(])DPZ#Z"H/DLR_P!Z
ME\OR04CSPH`*`"@`H`*`(YNJ_3^IJHGU65_[LO5C6Z+]/ZU2/39.?O&LSXK%
M?[Q/U?YB4'.%`!0`4`*OWU^M#V-*/\2/JB!/]8OU%6]C[E;C:8CW?X-`CP9<
M$@@&]<CW^1*]7`_PWZ_HCS<9\:]/\ST.NXXPH`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/F#Q5_R.VL_]?TO_H9KY^M\<O5GN4OA
MCZ(S]*_Y"UI_UU7^=<]?^%+T)J_PY>C_`"/0J^>/G@]A2`YSQ@H6.S&?FRV?
M;I7I9>[N7R/3R_:7R_4Y=NB_3^M>JCTV3#H/H*@^2S+_`'J7R_)!2//"@`H`
M*`"@`H`CFZK]/ZFJB?597_NR]6-;HOT_K5(]-DY^\:S1\5BOX\_5_F)0<X4`
M%`!0`J\,/K0S?#).M!/NOS($_P!8OU%6]C[9;C:8CZ"^$O\`R(<'_7:3^=>O
M@_X?S/+Q?\0[BNPY0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`/F#Q5_R.VL_P#7]+_Z&:^?K?'+U9[E+X8^B,_2O^0M:?\`75?Y
MUSU_X4O0FK_#EZ/\CT*OGCYXD_U0S_'_`.@__7J=_0#EO%W^KM/JW]*]3+]Y
M?(]3`;2^7ZG,MT7Z?UKU$>DR8=!]!4'R69?[U+Y?D@I'GA0`4`%`!0`4`1S=
M5^G]351/JLK_`-V7JQK_`'OP'\JI'ILG;[[?6LUL?#5OXDO5B4&84`%`!0`J
M_>%!T87_`'B'JOS($_UB_6K>Q]JMQM,1]!?"7_D0X/\`KM)_.O7P?\/YGEXO
M^(=Q78<H4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`'S!XJ_Y';6?^OZ7_P!#-?/UOCEZL]RE\,?1&?I7_(6M/^NJ_P`ZYZ_\*7H3
M5_AR]'^1Z,!Y8#'[W8>GO7SF^A\\1TP.:\7$;;09YRW'Y5Z>7[R/4P&TOE^I
MS+=%^G]:]1'I,F'0?05!\EF7^]2^7Y(*1YX4`%`!0`4`%`$<O5?I51/K<M26
M%C\_S8U_O?@/Y52/09.WWV^M9K8^&K?Q)>K$H,PH`*`"@!1U%!TX17Q$/5?F
M0)_K%^M6]C[1;C:8CZ,^&(`^'FE8`&1(3[_O&KV<)_!7S_,\G$_Q7\OR.NKJ
M.<*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#YF\:
MP"W\>:NBDD&Z9^?]H[OZUX%=6G+U9[=%WA'Y&3I1VZM:$XXE7K]:YJ_\*7H*
MK_#EZ/\`(]#)).2<FOG=CYX2F!ROBW_76O\`NM_2O4P&TCUL#\#]3GFZ+]/Z
MUZ2/09-T`^@_E69\AF$N;$R?];!0<(4`%`!0`4`%`$<O5?I51/KLN_W6'S_-
MC7^]^`_E5([V3M]]OK6:V/AJW\27JQ*#,*`"@`H`.Q^A_E0=F!_WF'J0I][Z
M`FK9]BAM,1]&_#+_`))YI7TD_P#1C5[.$_@KY_F>3B?XK^7Y'6UU'.%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!\U^/?^2@:M_U
MW'\A7@XC^)(]JA\$3G[/_C^M_P#KHO\`.N>I\#]"Y;,]'KYP^;"@#E_%ZE9K
M3/7:W'ITKU,O=U(];`?`_4YQNB_3^M>DCT&3=E^@_E69\=CO]YF%!QA0`4`%
M`!0`4`1R]5^E5$^NR[_=8?/\V-(RX'J!_*FM$=_4F)R2:@^$G+FDY=PH)"@`
MH`*`#L?H?Y4'9@?]YAZD*=3]#_*K9]BAM,1]+^`8TC\":.J*%'D!L#U))/ZF
MO;PVE)'D8C^*SHZZ#`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@#YK\>_P#)0-6_Z[C^0KP<1_$D>U0^")S]G_Q_6_\`UT7^=<]3
MX'Z%RV9Z/7SA\V/`"+N(R?X0?YU.^@')^+B3/;$G)VM_,5ZV7Z1D>M@/@?J<
MZW1?I_6O21Z#)NR_0?RK,^.QW^\S"@XPH`*`"@`H`*`(Y>J_2JB?79=_NL/G
M^;.@\'^%Y/$^L^47:*TMU62>15YQQA0<8#'G&>P)YQBNC#T?;.W0Z:]7V2OU
M.M\2_#:UT_0YKS2I;B6:W_>2+/(N/+`);&%'(X/7H#WQ716P:A#FAT/EJN%4
M8WB>;5YIPA0`4`%`!T!^A_E0=V7*^)BO7\F0IU/T/\JMGUZ&TQ'TSX$_Y$;1
MO^O=:]S#?PD>/B/XC.AK<Q"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`^:_'O_)0-6_Z[C^0KP<1_$D>U0^")S]G_P`?UO\`]=%_
MG7/4^!^A<MF>E*H"[V&1V'K7S3?1'S8UF+,2>III6`Y3Q;_KK7_=;^E>K@-I
M'K8'X'ZG/-T7Z?UKTD>@R;LOT'\JS/CL=_O,PH.,*`"@`H`*`"@"WI6BWNOZ
MM'I]A'ND89+'A8U[LQ[`9_D!DD"MJ5.51\L3Z["2C2PL&^Q[SX>T*V\.:0FG
MVKLX!WR2-UD<@`MCMP``/0=SDGW*-)4H\J.2K4=27,S5^:-@<%6'(K4R/!/&
M.A#P_P"(Y[6-<6TG[ZWYZ(2>.I/!!7GDXSWKP,12]E4<>AXU:G[.;1@USF04
M`%`!V/T-!Z&6_P"]1^?Y,A3J?H?Y5;/K4-IB/J'PC"D'@[1D3.W['$W/J5!/
M\Z]V@K4H^AXU9WJ2]39K8R"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`^:_'O_)0-6_Z[C^0KP<1_$D>U0^")@67_'];_P#71?YU
MSU/@?H7+9GH[,6;)X]AVKYM*Q\V)3`Y7Q;_KK7_=;^E>I@-I'K8'X'ZG/-T7
MZ?UKTD>@R;LOT'\JS/CL=_O,PH.,*`"@`H`*`-?P_P"&]0\27;V]BBA8UW22
MR$A$],D`\GL!S^`)&U*C*J[1-*=*51VB>X:/H.FZ!;-!IMOY2OCS'8[GD(&`
M6/\`08`R<`9KW*5*%)6BCVE=14>B.>\<^,X="MGTRT;?JDZ;3M8C[.K#[Q(Y
MW8/RCMU/8'GQ6(5.+C'?\CKPU!S:D]C#^%_B)_-/AZ<Y5MTMLQ+$@@99,=`,
M`MVYSU+5SX*M9^S?R/$PE6SY&=1XW\.KK^@N8D9KZT5I;<*3\W3<N`#DD#CO
MD#G&:Z\51]I"ZW1T8BESPTW1X;7A'DA0`4`!^Z?H:9Z&6?[U'Y_DR%>I/L:I
MGUJ&TQ'U)X7_`.12T;_KRA_]`%>]0_A1]$>-6_B2]6:U:F04`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5YK^SMBXGNX8M@RV^0+M'7
MG-0ZD([LERBM&SYP\;3Q7/CK4YH)4EB>8%71@RD8'0BO#K-2G)H]RA\$3"L_
M^/ZW_P"NB_SK"I\#]"Y;,]'KYP^;"@#EO%RE9K0D8RK8_,5ZF7O21ZV`^!^I
MSK=%^G]:])'H,F[+]!_*LSX['?[S,*#C"@`H`*`-GPWX;O/$NH_9K?\`=PI@
MS3D96-?ZD]AW]@"1M1HRK2LC2E2=1V1[EI.E6>BZ=%86$6R%.>>6=N[,>Y/_
M`-88``KW:=.-*/+$]>$%!<L3D?&7Q#CT2:;3-,19K]5*O,3E+=O3&/F8#/'0
M'&<\@<M?%*'NPW.^AA^=<TMCR&262>^:6:1I)'DRSN<LQSR2>YKR6VU=GH3]
MV+MT)(I9()DFAD:.6-@R.AP5(Z$'L:E-IW1\*G;5'NO@_P`1KXBT1+ACB[@Q
M'<`D9+X^^`.@;D]!R".V:][#5O:POU1Z]"K[2-^IY?X]T`:'XCD:"/997>9H
M=JX53_$@P`!@]`.@*UY6*I>SJ:;,\_$4^2>FS.7KE,`H`1O]6_T_K36YZ>5?
M[Q\F1+]UOI_6J9]4-IB/JS18%MM!TZ!"2D5M&@)ZX"@5[])6IQ7DCQ*CO-OS
M+U:$!0`4`%`!0`4`%`!0`4`%`!0`4`(S*BEF8*JC)).`!0W8-BE-K.EVX!FU
M*TB!Z%YU&?S-9.M3CO)?>2I1>B9GS^-?#5MO\S6;;Y.NQMWY8SFLWBJ*^T6H
MR>T7]S,V?XG^$X=NW43+G^Y$W'Y@5#QM%;7^XT5&J]HO\OSL9L_QB\.QAQ#!
M>RLIP/D4!OQS_2LWCX=(O\/\RUAJSZ?C_E<SI_C79(1Y&C32#ONF"X_0U#Q[
MZ1_'_@%K!U>MOQ_R,F?XXW&UUATZT1\\>9*3CGN.*GZW6>T?S']4[S7W?\$S
MIOC3KTKAH8K1%QC$<3.,_7)J'B:[[+^O-EK"0ZR?R_X9F7-\4_%D\>P:@_K\
MENJ'\\"H=:L]Y_E^B+6%I^;_``_R*$_C?Q5<,6?4M0&1C"R[5_(&LW.3WG^+
M+6%IK[#^_P#X)F3:IJ]P@2>Y=U!R%>X;@_B*S:@]V_Z^9HJ$%M!?A_D5BURQ
MRTZ#/8Y;]<T6@MD:).*LK((U;S$+S@X/15P/UH;5M$4D[ZLFM!MU"`>DJ_SJ
M*GP/T)EHF>C5\X?-CU4!=[#([#UJ6^B`Y/Q>Q:XMB>I5OZ5ZV7JT9'K8#X'Z
MG.MT7Z?UKTD>@R;LOT'\JS/CL=_O,PH.,*`"@#IO"'A"X\379DD+0Z;"V)I@
M.6/]Q/5OT`Y/8'IP^'=9^1O1HNJ_(]H1;'2--2)/)LK&W4*NY@B(">Y/<D]3
MR2?4U[:4:<;;)'JI1A&VR/+_`!?\0FU.&;3-)5HK1F*R7!.&G7T`_A4\^Y&,
MXY!\K$8MS7)#;\SSZV)Y_=CL>>2_ZP_0?RKCCL?38+_=X>@H_P"/D?[_`/6E
M]DZ*OPR)*D^%-OPGK_\`PC>O1WK(SV[*8YT3&YD/IGN"`>V<8R,UO0J^RGS&
MM&I[.5SUKQAH`\3^'_+L_+ENDQ-:N&7#YZ@-Z,/<`D+DX%>MB*7MJ?N[]#T:
M]/VL--SPJO"/)"@!&_U;_3^M-;GIY5_O'R9$OW6^G]:IGU0VF(^L--_Y!5G_
M`-<4_P#017T%/X%Z'B3^)EJK("@`H`*`"@#B9_BMX6A#[;B:7;TV1'YOIG%<
M3QU);7-50K/[/Y?YF=/\9=#0CR+*\D'?<%7'ZFLWCX](O\#186L^B7J_\KF9
M/\;4".(=$(;LSW''XC;4/'R>T?Q_X!:P=3JTOZ^1E3?'&_+CR+*P1<<AW9CG
M\"*3Q=?I%?<_\QK");S7W?\`!,R;XP^))$VQRQ1G/#I;[OY@BLWB*_\`-;[B
MUA*:^T_P_P`C.G^)GBNX8L-2GZ8(2-8Q_3]*S=6J]Y_U\BUA:79OYM?Y&=-X
MJ\2W*!)=1U!USD"2<XS^9K-ROO._S9HL/3_D^_\`IF?+>:C/(9)I-SGJ7G.3
M^E1RP>OZ%JC&.T4OZ]"$BX/WIX\?[I/]:?N]%_7W&GO=Q/+8\M<D>R*!_,4[
MKH@L^XGE*?O32M^0_EBCF?1(++JP\J'NKD>C2$@_A1S2_I"M$/*MQTMX_P`5
MHYI=PY8]B0-M`"JJ@=@*5K[E7ML&]O8?04K(+L4&4\@L:-$%V)Y;]U(^O%%T
M8RK4X_%)+YH7RG]OS%',C*6,P\=YH7R3_>7]:7,8O,L,MI7^3`(J2J"QSD=!
M1>Z.ZE.-2*G'9C[4YU"`CO*O\Z4]*;]!RV9Z0JC!9N%'Z^U?--]$?-B,Q9LG
MCV':FE8#E/%O^NM?]UOZ5ZN`VD>M@?@?J<\W1?I_6O21Z#)NR_0?RK,^.QW^
M\S"@XPH`V?#7AJ\\2ZC]GMOW<,>#/.PRL2_U)[#O[`$C:C1E6E9&E*DZCLCV
M+?H?@C0EC:1;:WC4LJD@RSMQD@<;F.1[#CH!Q[-Z>&A;^F>I>%"%@\+>(3XH
MTQ[YK*.W$%T5B7.]EQ&N3NP.?G8<`<''KDH5?;1YFMF*C4]JN9HM:MX>TG79
M8I=3LEN9(E*JQ=E..N,J02/KTR?4U=2C3J.\D7.E">LD<;J7PEL98MVFZE/#
M,%/RW`$BN<?*,J!M'J<-UZ<<\DL#%+W&=U#$>R@H6T1RU]\-?$EE.7BMX;R-
M5\QFMY1QUXVMAB>.@!Z\5RSPE6*VN=,L33E%G-7-K<65PUO=0203IC='*A5A
MD9&0>>AKD<7%V9\>TT[,BJ1'J?PP\1++:G0)SB:'=+;L2`&7.63'4D$EN_!/
M3;7JX*MI[-_(]#"5=.1G-_$3P_'HNN)<6D2Q65ZI=$08".,!U`STY![#YL#I
M7-BZ*ISNMF88FGR2NMF<A7&<PC?ZMOI_6FMSU<IC>NWV7^1$OW6^G]:IGU`B
MC+`>IIO01]:6T/V>UA@W;O+0)G&,X&*^ABN5)'A2=VV2U0@H`*`"@`H`^0_*
M0_>EE8^N<?R(KYWF?1(]ZRZL/*A[H[#T9R1^1HYI"Y8AY4`/%O'^*T<TNX6C
MV)-Y[`#\,U-BKAO;V'T%%D%V*/-/3>?SH]T&VE=B>6_=<?7BBZ,77I1T<DOF
MA?);O@?C1S(QECL/'>:_KT%\D_WE_6ES&,LSPRV=_D+Y0_O'\J.8Q>;T>D7^
M'^8OEH/4T79B\X72'X_\`-B#L3]32NS&6<5?LQ7X_P#`&G:)&4*.,XI]#Z.#
MO%,6-MQ.0O`_NCUH:L<.859TZ#E!V>A)N(Z$U-CYB6)KRT<W][$))ZF@Q<G)
MW;"@04`%`#&_X^%_"J7PGV>!_@0]!UE_Q_6__71?YTJGP/T.B6S/2';<>!A1
MT'I7S:5CYL;3`Y7Q;_KK7_=;^E>I@-I'K8'X'ZG/-T7Z?UKTD>@R;LOT'\JS
M/CL=_O,PH.,NZ3I=SK6J0:=:!?.F)`+MA0`"22?0`$^O'&:NG!U)*,2H0<Y<
MJ/5M0U[2/`&AII%F(YM1B13Y*J1O=AS)(>V<9VYS@J!@8(]:56&%AR1W_K5G
MHRJ0P\>2.YY3JFK7^M7AN]1N&GFVA02```.@`'`'T[DGO7DSJ2J.\F>=*<IN
M\CW'PA:?8?!^DP>9YG^CB7.,8WDOC\-V/PKW<-'EI11ZU"/+32.7\?\`C+4-
M&U.VT_2;E(G6/S)V"I(<L>%(8':0!GWWBN7%XB=.2C!G/B*TH248LY*'XE^)
M[:[622[BN47K%+`@5N.^T`^_!KFCBZJU;/?I4(3HQ;W:7Y&A_P`+9ULR[?L&
MF@9Q]R3_`.+J_KU2U[+^OF%3"TX1;OL/7XG377[K6=#L+ZU'S+$`1A^S?/O'
M0D=._6E]=<M)Q37]>I\W]:;TG%,S;DV7BR;[)X>\*_9+]G,SR)=EEV8.1M("
MJ,D>G8#K63Y:SM3A9^IF[57:$;,HWN@Z]X5DM-1N;0VQ64-%*&20!UY&<$@'
MC.#UP?0U$J52BU)JQ,J<Z5I-6/3)S#\0?`3&!<78P0N"H2Y5<E1DXP0Q`))P
M'!/(KTW;%4--_P!3O=L12TW_`%/%Z\4\L1O]6WT_K36YZ^4?QY>GZHB7[K?3
M^M4SZ8$_UB_44WL"W/KBOHSP`H`*`"@`H`*`/DORT_VOSKYF[$\XTTA^/_`#
M8@_A_,T79E+-ZO2*_'_,&`5250#]:$=.`QU6M6Y)[6&ER`F`HX_NCUJDCW;D
MH9L#D]!WJ+'RN8UJBQ,HJ3MIU\D)0>6VV[L*`"@`H`*`"@`H`C;_`%S_`/`J
MI;(^ZI_`O0(>K?3^HHD>?F?^[/Y$E2?*A0`4`%`!0`QO^/A?PJE\)]G@?X$/
M06S_`./ZW_ZZ+_.E4^!^AT2V9Z/7SA\V%`'+>+@1+:$C`*MC\Q7J9?M(];`?
M`_4YUNB_3^M>DCT&3=E^@_E69\=CO]YF%!QE_1=6GT+5H-1MDC>:'=M60$J<
MJ5YP0>_K6E.HZ<E)%0FX2YD7M<\67^NP?9Y8;6VMC+Y[Q6T(0/+R#(Q.26(.
M#SV%74KRJ*SLEY%SJRGHS'M;::]NX;6W3?-,ZQQKD#+$X`R>.M913D[(S2;=
MD?2*I'$@CAC6.)1M1$&`H'0`=A7TB22LCW4K:(\(\;7?VWQGJLGE^7LF\G&<
MY\L!,_CMS^->#B9<U63/&KRYJC9S<O\`K#]!_*LH['V.&_@0]%^0H_UY^II?
M9#%?P9^C_(DJ3XD].^$7^JUK_>@_]J5ZF7_:^7ZG?@_M?(TOBI_R*EOZ?;4_
M]`>M<=_#7K_F:8OX%ZG#^!O$P\.ZN5N7VZ?=86X(3<5QG:P[\$\]>">"<5P8
M:M[*>NS..A5]G+78TOB7X<&EZJNJ6\;""]9C+DD[)LY/..`P.0,]0W0`5IC*
M/)+G6S_,TQ5+EES+9G"-_JV^G]:XEN=F4?QY>GZHB'"-]0*KJ?3="2T@:YO8
M($(#2R*@)Z9)Q3M?05[:GUI7T9X(4`%`!0`4`%`'R;7S!X(4`(W^K?Z?UIK<
M]/*O]X^3(FZ+]/ZU:/JF2K]Q3[5#W/E,T26);[I"TCS0H`*`"@`H`*`"@"-O
M]<WN"?TJEL?<4'S4XONE^00]6^G]11(X<S_W9_(DJ3Y4*`"@`H`*`(Y#MER.
MV/Y52V/LL%IAX>A):C&H0@=I5_G2G_#?H=,]F>BU\X?-CU4;=S?='&/6I;Z(
M#E/%[%KBV)_NM_2O6R]6C(];`?`_4YQNB_3^M>DCT&3=E^@_E69\=CO]YF%!
MQA0`4`='X$T_^T/&-@I60QP,9V:,?=V#*D\<#<%'XX[UTX6'-51MAX\U1'MM
M_=_V?IMU>^7YOV:%YMF<;MJDXSVZ5[DY<D7+L>M*7+%L^;Z^:/#'VMA=:GJ,
M5E90M-<3$*B+WX_0=R3P!S6M.+E9(^TH24</!OLOR.HU;X<:WH]G-J#/;744
M63(MNS%E7G+8*C@=\=.O0$C>IA*E.%]S"MB83I37D_R.4KC/DCT[X1?ZK6OK
M!_[4KU,O^U\OU._!_:^1>^*US"GAVTM6?$\ET)$7!Y548,<].KK^=7CVE!+S
M+QC7(D>1UY!YIZ9X5N(?&'@RZ\+W3_Z?;(7MW<$@*"-AW'.-K':<`?(0!WKT
MJ#5>DZ+W6W]?UH=U)JK3=-[H\TN8I(#)#-&T<L;[71A@J1G(([&O/2:E9G;E
M"M.=R`?ZL_4?UI]3Z+H6]&_Y#FG_`/7Q'_Z$*N.Z)>Q]6U]">$%`!0`4`%`!
M0!\FU\P>"%`"'[C#VI]3TLK=L2EWN1-T7Z?UJT?5LE7_`%:?3^M0]SY7-?\`
M>/DA:1Y@4`%`!0`4`%`!0`QO]:?]W^E4MC[;#?P8?X5^0D/!;Z?UHD<V8I/"
MR^7YHDJ3Y(*`"@`H`*`(I?\`6'Z#^57'8^RP7^[P]"6V_P"0E#_UU'\ZB?\`
M#?H=,]F>CJN02>%'6OG&['S8,VXYQ@=AZ"A*P')^+?\`76O^ZW]*]7`;2/6P
M/P/U.>;HOT_K7I(]!DW9?H/Y5F?'8[_>9A0<84`%`'>_">.3_A(+Z41L8A:%
M&?'`)="`3ZG:?R-=^`3]HWY'9@U[[?D=I\0+U;/P9>CSFBDG*0Q[<@L2P++D
M=BH;K].]=V+ERTGYG5B9<M-GAU>$>2==\,[+[5XU\[S-GV."27&W._.(\>WW
M\_A7=@HWJ)]CZ^K:&'C%>2/4O%5W'9>$]5FD#%3;/%\O7+C8/PRPS7I8B2C2
MDV>9.+E"279_D?/]?/GAGI_PB_U.M?[T'_M2O4R_[7R_4[\']KY#?BX/DT8^
M\_\`[3HS#[/S_0,9]GYGF5>6<!8L;ZYTV]BO+.9H;B(Y1U[?XCL1T(JHR<'S
M1W'&3B[HZKQW;6.HZ=8^*=+6-(;TB.[C0_ZN?!)!Z<D9SP,[=W\5==>,96K0
MZ[^O]?UJ?19=RRFYQZHX<?ZL_4?UKEZGM="]H,3S^(M,BC7+O=1A1G&3N%7%
M7DDB).R;/JJOH3PPH`*`"@`H`*`/DVOF#P0H`.Q^AH/0RW_>H_/\F0M]U?I_
M6M$?6LE7_5I]/ZU#W/ELU36(^2%I'EA0`4`%`!0`4`%`#&_UI_W?Z52V/ML-
M_!A_A7Y"1=6^E.1SYC_NL_E^:)*@^1"@`H`*`"@"*7[^?4"KCL?8X%IX:#78
MEMO^0E#_`-=1_.HG_#?H=4]F>CNV>`,*.@KYQ*Q\V-I@<KXM_P!=:_[K?TKU
M,!M(];`_`_4YYNB_3^M>DCT&3=A]!_*LSXW'.^(GZA0<@4`%`'IWPC.(M:'^
MU!_[4KU,O^U\OU._!_:^1/\`%FZDCTS3+,*OE33/(Q(Y!0`#'M^\/Y"JQ\FH
MQB/&.R2/*J\D\\[CX4G'BV^'K9O_`.C$KT,#\?R_R/KL1_!C\OR.V^(MW';>
M#+J)U8M=.D*%1P&#;^?;"'\<5UXV5J+7>QY[TA)^3_*WZGB->(>">@_">\DC
MU;4+$*OE30"5B1R"C8&/;YS^E>C@)-3<?([,&_>:)OBU>1O=Z79!6\V)))6)
M'!#D`8]_W9_2GCY+FC$>,>J1YQ7FG$%`&I:Z]<67AO5-&V^9;7QC/+']VRL&
MW`=.0,'Z#GC!VA4<8N'1GMY1!RE*5]K?C<Q1_JS]1_6HZGT70U_"/_(Y:)_U
M^P_^ABM:?\2/JOS,ZGP2]&?4->^>(%`!0`4`%`!0!\FU\P>"%`!V/T/\J#NR
MY\N)B_7\F0G_`%8^I_I6G4^OZ$J?ZM?\]ZA[GS.;_P`>/I^K%I'D!0`4`%`!
M0`4`%`#&_P!:?]W^E4MC[;#?P8?X5^0D75OI3D<^8_[K/Y?FB2H/D0H`*`"@
M`H`CEZK]*J)]=EW^ZP^?YLDMO^0E#_UU'\ZF?\-^AVSV9Z+7SI\V%`'+>+@1
M-:G'&UOYBO4R_:1ZV`^!^ISK=%^G]:])'H,G/WC69\5BO]XGZO\`,2@YPH`*
M`/3?A']S6?K#_P"U*]3+_M?+]3OP?VOD8OQ/NHY_%HA16#6UND;DC@DDOQ[8
M<?K6&-DG5MV1EBG>I;L<97$<IV?PMGAB\93QR/M>>VD2(8)W,&5B/;Y58\^E
M=^!:4[/L?7UTW07R-7XIZYNN+708UB94`N97#996PRJN.W!SSUW#IWTQ]2]H
M(XW3MAIS\CS>O,/G#N?A5_R-%S_UYM_Z&E=^`_B/T_R.O"?&_0=\5QCQ-9_]
M>2_^C)*,=_$7I_F&+^->APE<!R!0`V3_`%?XTUN>_DVU3Y?J1](S[FJZGO=#
M8\'HS^,]$"*6/VR(X`SP&!/Z5K2_B1]5^9G4^"7HSZ@KWSQ`H`*`"@`H`*`/
MDVOF#P0H`.Q^A_E0=F!_WF'J0G_5CZG^E:=3['H2I_JU_P`]ZA[GS.;_`,>/
MI^K%I'D!0`4`%`!0`4`%`#&_UI_W?Z52V/ML-_!A_A7Y"1=6^E.1SYC_`+K/
MY?FB2H/D0H`*`"@`H`CEZK]*J)]=EW^ZP^?YLDMO^0E#_P!=1_.IG_#?H=L]
MF>BU\Z?-CT48W-]T?K[5+?1`<IXO8M/:D_W6_#I7K9>K1D>M@/@?J<XW1?I_
M6O21Z#)S]XUF?%8K_>)^K_,2@YPH`*`/3?A&/W>M?6#_`-J5ZF7_`&OE^IWX
M/[7R.)\57K:AXJU2X,RS*;AECD3&&13M3!'!&T#GO7#6ES5)/S.2K+FFV9%8
MF9)97USINJQ7EG,T-Q%)E'7M_B,<$="*TA)PM*.Y]S"*E!)[$^K:Q/KVN3ZG
M<QQ1S3`;EB!"C"!1C))Z#UJJTW4;DSEQ,%#"RBNQ4K$^0.Z^%(SXGNSZ6;?^
MAI7?@/XC]/\`(Z\)\;]"I\2KR2Y\8RPNJA;6*.),#D@C?S[Y<_ABHQDFZK78
MG%.]2W8Y"N,Y@H`;)_J_QIK<]_)MJGR_4C/^K'U/]*KJ>]T.B^'_`/R/FC_]
M=OZ&MZ'\2/J8UOX;/I:O=/&"@`H`*`"@`H`^3:^8/!"@`'<>HQ0=6"?+B(>I
M"?\`5CZG^E7U/L^A)'_JQ]2*E[GSF<)>TB_(=2/%"@`H`*`"@`H`*`&-_K3_
M`+O]*I;'VV&_@P_PK\A(NK?2G(Y\Q_W6?R_-$E0?(A0`4`%`!0!'+U7Z543Z
M[+O]UA\_S9);?\A*'_KJ/YU,_P"&_0[9[,]'1<Y)X4=37SC=CYL&;=[`=!Z4
M)6`Y/Q;_`*ZU_P!UOZ5ZN`VD>M@?@?J<\W1?I_6O21Z#)S]XUF?%8K_>)^K_
M`#$H.<*`"@#T3X1W4BZSJ%B%7RI85F8XY!1@HQ[?O#^E>C@)-3<?([,&_>:/
M.Z\XXPH`C_Y>/^!?UJOLGWL4HZ(2+_6#Z'^5.6QR8W_=Y^A+4'QIT'@:ZCL_
M&FF22JQ5Y#$`HYW.I1?PRPS71AI*-6+9M0?+43)_B'_R/.H?2+_T4E5B_P",
M_P"N@\3_`!6<Q7*8!0`R7[B_4U4=SZ+)U^[D_,8?]6/J?Z4^I[?0Z+X?_P#(
M^:/_`-=OZ&MZ'\2/J8UOX;/I:O=/&"@`H`*`"@`H`^3:^8/!"@!5^\*#HPO^
M\0]5^9`?]6/J?Z5?4^UZ$D?^J'U/]*E[GSN<?'`=2/$"@`H`*`"@`H`*`&-_
MK3_N_P!*I;'VN$:="%NR_(2+JWTIR,,Q_P!UG\OS1)4'R(4`%`!0`4`1R]5^
ME5$^NR[_`'6'S_-DEM_R$H?^NH_G4S_AOT.V>S/1V;.`.%'05\XE8^;&TP.5
M\6_ZZU_W6_I7J8#:1ZV!^!^ISS=%^G]:])'H,G/WC69\5BO]XGZO\Q*#G"@`
MH`NZ1JESHFJV^HV943P-E=ZY!!&"#[$$CU]*NG-TY*42H2<)<R(KZZ6]OIKE
M;:"U$C;O*@!"*>^`2<#VZ>F!Q2D^9WM84G=W*]2(C_Y;_P#`OZU?V3[[J)%]
MX_2B1Y^8.V%G;R_-$H!/`%0?(I-NR)(GEMYDFB=XI(V#(ZG:5(Z$'L::=G='
M1##5Y:Q@_N-?Q;JUMKOB>[U*T#I!-LVB7`8;45>0">XK6O452HY([)X'$59N
M2CIYV_S,3*_WQ^1K'4J.45WNTOZ]!-Z?[7Y4[,Z(Y,_M3_#_`((UBKJ``01Z
MFFE8]3"X2.&BXQ=[C",(`?4_TIK<ZWL==\+?^2AZ;])?_1;5TX;^-'^NC.?$
M?PI?UU/HJO;/("@`H`*`"@`H`^3:^8/!"@!5^\/K0S?#-1K0;[K\R`_ZL?4_
MTJ^I]MT)(_\`5#ZG^E2]SY[.$^:#]1U(\,*`"@`H`*`"@`H`8W^OQZ@#]*I;
M'V>!_P!WAZ#8?OX]0:<MB,<D\--/L2U!\>%`!0`4`%`$<O5?I51/KLN_W6'S
M_-DEM_R$H?\`KJ/YU,_X;]#MGLST6OG3YL*`.6\7`B6T)&`5;'YBO4R_:1ZV
M`^!^ISK=%^G]:])'H,G/WC69\5BO]XGZO\Q`">@)H,8TYS^%7%P1UX^O%!T1
MP6(E]A_=83@=6`_6@Z(Y7B7NK?-?H)N4?Q?D*=F;QR>K]J2_$-ZCL3^E%F;Q
MR:*^*?X?\$3S`.B_F:+'1'*<.M[O^O0:!F4,/7)'I3V5CUNMPB#?,5!R!V^M
M.5NHK75F*?,[EL>YI:#2LK(3;ZD?G3`3Y1_$/P%&H:!E/4_E1J&@;E[*?SHL
MQ70F_P#V1^M%@N+YK\<CCIP*.5!=G7?"YF/Q"TP%B1B7O_TS:NG"I*M'^NC,
M,0W[*7]=3Z)KVSQPH`*`"@`H`*`/DVOF#P0H`5?OK]:'L:4?XD?5$`_U9^H_
MK5]3[GH21_ZO\:3W/!SG:G\_T'5)X`4`%`!0`4`%`!0`QO\`CX7\*I?"?9X'
M^!#T&Q?ZP?0_RIRV%C?]WGZ$M0?&A0`4`%`"[6]#^5%T:QH59?#%OY,BEX(^
ME5$^LP,)4\-&,E9Z_FQT+".^C<]%D!/YTI*\&O(ZY*]T=1)XJMESY=O(WID@
M5Y:P,^K/,6`EUD5G\629/EVBCTW,36JP"ZR-%@(+=F7J>J3:M*KS*BE1A0HP
M*ZJ-"-!6B==*C&DK1*#<!1[?UK=&K)6,F]@N[@]JE)6)]E!-M17W#"&/WL_B
M:>G0O43`'5@/QS3`/E'5OR%&H:!E!ZG]*-0NA-RCHOYFBS%<-_HH%%@N'F,.
MAQ]!BBR"[$+L>"Q/U-.R078E`@H`54=R`BEB3@`#-`&G;^&==N_^/?1KZ0`X
M)6W;`_2K4)O9,ESBMV;%O\-/%MS]W2&0`X)DE1?YFM%AZKVB9NO374TX?A%K
MK,1<7FG6Y!Y#S$G'X"MHX&M+6QS3S'#0?+*6OR_S-:W^#.>;C7>,\>3:LX(^
MN:U673ZRM_7J8O-*7V4WZ)M?@FCI_#OPWT_PWJT6J6TUY<W$.[9YFQ4(*E3D
M=>]=%+!0IS4G+;^OZU.>MCZM2#5.G^GYM-?<=\.G3%=(D%`!0`4`%`!0!\FU
M\P>"%`"J<,#[T,NFU&:;[D&,(P/7(_K5]3[KH21_ZO\`&D]SP<YVI_/]!U2>
M`%`!0`4``&>!0-)R=D+M(ZC'UHN;QPM>6T']PG`ZL/SH-XY;B9?9_%#&_P!<
MI!R..:I;'T^&IRI4HPENAL1Q)D^A_E3EL55I>U@Z=[7'^8O]T_G4V/-CE%%;
MM_A_D'F?[(_6G8WCEF&6\;_-B>8WM^0HLCHCA*$=H+[@!D(R"Q%&B-XP4?A5
MA-I[X'U.*+E6#``PS`?K1Z`&4$FXL3SG@4:VL&E[B;E'8G]*=F*Z$W@=%_,T
M6"X;SV`'X9HL%P\Q\@AB,>G%%D%V(6)ZDGZT[6$)0`4`.CBDE=4C1G9C@!1D
MD^E`&I;>%]?O,?9]%OI`6V[A`V`?<XP*M4YO9,ESBMV:]M\,_%MS@C2C$N[:
M3+*BX]\9SBM5AJK^R9NO274U(/A#KC,!<WVGVV&P5:4E@/7`']:VC@:TM;'-
M/,<-!\KEK\O\S4M_@SGFXUWC/'DVK."/KFM%ET^LK?UZF+S2E]E-^B;7X)HV
M+?X.Z&G,UQJ4XSQM*(/R(S6JP$%\4OZ^YD/,:C^"F[?UW:?X&O;_``P\,0\_
MV1YO.1YUR^1^`XK18.@M]?Z^1F\9BG\,4O5Z_D_S->W\'Z';<Q:-IJ'.?FMP
MY!^IK14*$?L_U^)FZN+EKS)?>_QNOR-:&S6`$1%8L]1%&JC^5:KEC\,3-PJR
MUE4?RM;\4W^))Y`/WGD)]=Y'\N*?-V%[!/XFV_5K\K+\`^S0]XU8^K#)_,T<
M\NX?5J76*?KJ_O9(JJBA54*!V`Q2;;W-8QC!6BK(6D4%`!0`4`%`!0`4`%`'
MR;7S!X(H4GH#07&G.7PIL,8ZX'U.*#HC@L1+:#_+\R%_X_\`>_QJUT/LV.B(
M"'.>#VI/<\[&X-XJ*L[6_4=O4=B?TI69QQR:*^*?X?\`!$\P#HOYFBQO'*<.
MM[O^O03S#V`%.QO'+\-'['YAYC>N/IQ19'1'#T8?#!?<@/F$<[B*-$;I65D)
MM/J/S%%PL)@?WQ^M,!59%/))Q[4K,+I"!D4\`G\:=FQ72$WCL@_&BP7#>>P`
M_"BP7#>_]XCZ<46078TDDY)S3V$%`!0`^*&69U2*)Y'8X"JI)-'D!J6OA3Q!
M>;?L^BWKAC@-Y#!?S(Q6BIS>R9#G!;M&Q:_#'Q;<[3_9?E*3C,LJ+C\,Y_2M
M%AJK^R0\1274TH/A#KC,!<WVGVV&P5:4E@/7`']:VC@:TM;'-/,<-!\KEK\O
M\S6MO@RIP;G721NY$%J6!'LV>O7L:U673ZRM_7J8O-*7V4WZ)M?@FC7MO@]H
M4>#--J-QAL\,B`CT((S_`"K18""^*7]?<S-YC4?P4W;^N[3_``->V^&7ABWP
M1HXE(;<#/<N3]"!QBM%@Z"WU_KY$/&8J7PQ27F]?R?YFQ;>$M%M,&#1M.C(;
M<,VP<@^S'GM6JH4(_9_K\3-U<5+7F2\M7^J_(U(;18$*Q,(@3DK$BJN?IBM%
MRQT43-PJRUE-W\K?JF_Q)/(!^\\A/KO(_EQ3YNPO8)_$VWZM?E9?@'V:'O&K
M'U89/YFCGEW#ZM2ZQ3]=7][)%544*JA0.P&*3;>YK&,8*T59"TB@H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@#Y)\QO[Q'TXKYJR/;C2IP^&*7R%"NXW88@
M=_2BZ6AM9L3;CN/SIW$*2A3!<9SZ4M4PTL-!0*1EC^%/4-$&Y?[I_.BS%=";
M_P#8'ZT6"X>8WM^0HL@N&]_[Q_.G9!=C:!!0`4`*JECA02?047L%KFK9>&->
MU&..6ST>\FBDSMD6%MAP<?>Z=15QA*2O%-DRG&.C9LVOPQ\6W.T_V7Y2DXS+
M*BX_#.?TK58:J_LF;Q%)=35A^#NN",2WE]86L8/S%I&)`_+'ZUK#`UI.R.>K
MCZ%&+G-V2ZO1?B:=G\&X757GUXNN>?L]L6!'LV?Z5NLNFOB=OZ]3F6;49J]-
M<R[J[7WI-?B;-K\']`CVM-)J-Q@_WT13^&,U:P$%\4OZ^XEYC4?P4W;^N[3_
M``->U^&GABVVD:,LI!R#/<.3^('%:K!T%O\`U^*,WC,5+:*2\WK^"?YFO:^%
M-'M-IM]'TZ(J<@_9@S`_[QYK14:$=HD.KBI?:2\M7^J_(U(K40IMC<1+_=C1
M57\L5HN6.B1FX5):RF[^5OU3?XC_`"`?O/(3Z[R/Y<4^;L+V"?Q-M^K7Y67X
M!]FA[QJQ]6&3^9HYY=P^K4NL4_75_>R155%"JH4#L!BDVWN:QC&"M%60M(H*
J`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#__9
`



#End
