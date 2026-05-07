#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   02.03.2010
/// group assignment added
/// This tsl shows the center of Gravity of an 3D entity

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <insert>
/// This tsl shows the center of Gravity of an 3D entity
/// </insert>

/// History
/// Version 1.1   th@hsbCAD.de   02.03.2010
/// group assignment added
/// normal adopted
/// Version 1.0   th@hsbCAD.de   08.02.2010
/// initial

// basics and props
	U(1,"mm");
	double dEps=U(0.1);	
	PropDouble dSize(0,U(100), T("|Size|"));	
	PropInt nColor(0,1, T("|Color|"));
	PropString sLayerGroup(0, "T", T("|Group, Layername or Zone Character|"));
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();		
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);	
		
		
		Entity ents[0];
		PrEntity ssE(T("|Select a 3D Entity|"), Entity());
		if (ssE.go())
			ents= ssE.set();		

	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();
		
		for (int i=0;i<ents.length();i++)
		{
			if(ents[i].realBody().volume() < pow(dEps,2))
				continue;

			entAr[0] = ents[i];
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl);

		}

		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// validate
	if (_Entity.length()<1 || _Entity[0].realBody().volume() < pow(dEps,2))
	{
		eraseInstance();
		return;		
	}
	if (_bOnDbCreated)
		setPropValuesFromCatalog(T("_kLastInserted"));	
	
// the body
	Body bd= _Entity[0].realBody();
	_Pt0 = bd.ptCen();

// the coordSys
	CoordSys cs(_Pt0,_XW,_YW,_ZW);
	if (_Entity[0].bIsKindOf(GenBeam()))
	{
		Entity ent = _Entity[0];
		GenBeam gb =(GenBeam)ent;
		cs = CoordSys(_Pt0,gb.vecX(),gb.vecY(),gb.vecZ());
	}
// set dependendency
	setDependencyOnEntity(_Entity[0]);
		
// show the center of gravity
	Display dp(nColor);
	PLine pl(cs.vecZ());
	pl.createCircle(_Pt0,cs.vecZ(),dSize/2);
	PlaneProfile pp(pl);
	PlaneProfile pp2(pl);
	pp2.shrink(dSize*.1);
	pp.subtractProfile(pp2);
	dp.draw(pp,_kDrawFilled);
	dp.draw(PLine(_Pt0-cs.vecX()*.5*dSize,_Pt0+cs.vecX()*.5*dSize));
	dp.draw(PLine(_Pt0-cs.vecY()*.5*dSize,_Pt0+cs.vecY()*.5*dSize));

// assignment
	if (sLayerGroup != "")
	{
		Entity ent = _Entity[0]; // assign your entity here
		// find group name
		int bFound;
		Group grAll[] = Group().allExistingGroups();
		for (int i=0;i<grAll.length();i++)
			if (grAll[i].name() == sLayerGroup)
			{
				bFound=true;
				grAll[i].addEntity(_ThisInst,TRUE,0,'T');
				break;	
			}
	
		// no valid groupname found, assuming it is a layername
		if (!bFound)
		{
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	
		// group assignment via entity
			String sGroupChars[] = {	'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
			}
		// create a new layer and/or assign it to it
			else
				assignToLayer(sLayerGroup);
		}
	}

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`**D@@FNKB*WMXI)IY7"1QQJ69V)P``.22>,5NM;:/H!S=R0:SJ
M"\&SC+_98ST.^565G9<$8C^0Y5A(P!4NSM<#*TS2-2UJY-MI>GW5].J[VCMH
M6D8+D#)"@X&2.?<5J_\`".65B-VM:_8V^!G[/8,+Z9AT!4QGR>O4-*K``G!R
MH-+4O$>KZM;K:W=](;-'#QV<0$5O&V",I"@"*>3DA1DL3U)K+H32Z`=#YO@V
MW41BRUZ_8=;C[7#:!_\`MGY<NW'3[YSC/&<!/MG@_P#Z`6N?^#F'_P"1:Y^B
MAM/96`Z'=X-NE""'7M-8<F7S8;X'_9V;8<>N[<>F,'.0#PM]N^;0]6L-2)/%
MN9/L]R,_=7RY-N^0]-L1DYXR<J3SU%/F5]@+%]87FF7DEG?VD]I=1XWPSQF-
MUR`1E3R,@@_C5>MBQ\27EK:)8744&I:='G99WRETCR23Y;`AXLL<GRV7<0-V
M1Q4MSI&GWUO+=Z#=R2F-3++IURF+B)`,LRL/EE11U8;6P&8QJJD@LK7N!A44
M45(!1110`4444`%%6+&QN-1O([6UC\R9\D`L%``!+,S'`50`26)``!)(`JQJ
M>C7FE>5),GF6EQDVMY&"8;E1C)1B!G&1D'#*>&"L"``9]%%%`!1110`4444`
M%%%%`!1110![1\$+ZXTOP=\1-0M'\NYM=/2>%]H.UUCN&4X/!Y`ZUS7_``O'
MX@_]!M/_``#A_P#B*W?A!_R3SXG?]@H?^BKBO'ZTA5E#:WS2?YH31Z'_`,+Q
M^(/_`$&T_P#`.'_XBC_A>/Q!_P"@VG_@'#_\17GE:&B:K_8FL0:C]@L;_P`G
M=_HU_#YL+Y4K\RY&<9R/<"K^L3[+_P`!C_D%CL_^%X_$'_H-I_X!P_\`Q%'_
M``O'X@_]!M/_``#A_P#B*\\HH^L3[+_P&/\`D%CWSP_XHU3QYX"U5?$S6VHB
M.QU6:/S;6,;)(8K7RW7"_*R^?+@CGYO85RO@KPYH%U\.9=9U#1H+Z]_M&[@#
MS33*`D=@]PHQ&ZC[Z#/L2/0@^&?B?PUI^A7^D:YJ<^FR3VU_`D_V4RQ8N%ME
M!^4[MR^03C;@@_>'0[%IJ'@OP[X#ET2P\90:E,+J[O,M8S0%C)8RVZHH(89W
M,IR2!@GTYZ*$'6</=O[VMETT[+U$]#S7_A(=+_Z$S0_^_P!>_P#R11_PD.E_
M]"9H?_?Z]_\`DBN?HK@*.@_X2'2_^A,T/_O]>_\`R11_PD.E_P#0F:'_`-_K
MW_Y(JG'HROX:FUEM5TV,I<?9UL&E;[5(<`[E0*1LP3\Q(&5(ZX!RZ`.@_P"$
MATO_`*$S0_\`O]>__)%'_"0Z7_T)FA_]_KW_`.2*Y^B@#H/^$ATO_H3-#_[_
M`%[_`/)%'_"0Z7_T)FA_]_KW_P"2*Y^B@#T#6+31)+/6H+;P]8V<EKHECJ$4
M\,UR7628VA<8>5E*_OW`&,].<C-8>B#3[7PKJNJ7>D6FHSQ7MI;Q+=23*J+(
MEPS$>5(A)S$G4GO6YJ/_`#,?_8J:5_[CZY^S_P"2>:S_`-A6P_\`15W0!'/X
MFE6VE@TG3[314N$,=R;!YMTZ'^!FDD<[.N5!`;C<#M7&'111<`HHHH`****`
M"BBB@`J2">:UN(KBWEDAGB</')&Q5D8'(((Y!!YS4=%`'0'Q/#<$RZEX=TG4
M;QN9;NX:Y228_P!YQ',BEO5MN6/+$L22?\)#I?\`T)FA_P#?Z]_^2*Y^BAN^
MK`Z#SM)UW_14TVQT6[_Y=Y89I?)E;^Y*9I'V9XVN"%!X;Y6WQD6G1:#9K?:U
MI_GW4DLD,&FW.^(#80KR2A2K[0VY%"D9='R1Y95^?J2:>:Y<//+)*X14#.Q8
MA54*HY[!0`!V``H`W/\`A(=+_P"A,T/_`+_7O_R11_PD.E_]"9H?_?Z]_P#D
MBN?HH`V+[7A<6<EK8Z58Z5#-@7`LS,3.`055FED<[01G:"`2%)!*KB/3==N=
M/MVLI$CO=,=S(^GW3.8&?``<!64JXP/F4@XRI)4D'+HH`Z#_`(2'2_\`H3-#
M_P"_U[_\D4?\)#I?_0F:'_W^O?\`Y(KGZ*`.PT>[TC6[FZLI/"NE6W_$OO)D
MF@FN]Z/';22*1NG9?O(.H-<?76?#>P;5?&L6G()"]W97T"^6JELM:3+P&903
MSW8#U(ZUVG_"AM4_YYZY_P"`=E_\FT`>/T5[!_PH;5/^>>N?^`=E_P#)M<GX
MW^&FN>"0+NZ@D;2Y'CCBNI#$K-(T>\H8UD<@J0ZYR0=N0>10!Q=%%%`!1110
M![!\(/\`DGGQ._[!0_\`15Q7C]>P?"#_`))Y\3O^P4/_`$5<5X_0`4444`%%
M%%`!1110`4444`%%%%`!5W3-,FU2X>.-XXHHD,L]Q,2(X(P0"[$`G&2```22
M0H!)`-*N@U?%EX4T"S@^5+V*34;@]WD\Z2!0<=558B5SD@RR<X;%-6Z@'V'P
MG'\DNOZJ\B\,UOI"-&Q[E"]PK%?0LJG'4`\50U31Y--6&=+F"]LI\B&\MMWE
MNRXW+\ZJRL,C*L`<%3T92<ZNA\,D7=GKNDMR;K3WGA#<HDMN1.7/HWE).@(&
M?WA'`8FJA9NS`TQXSTA;>Y=O#DES>7.F6VG3?:K\FW981"`PCC1'!/D*?]9P
M2>HXK'O_`!%'=:-)I=IHFFZ=!+<1W$K6K3LSM&LBJ#YLK@#$K]`.U8=%0`44
M44`%%%6+&PO-3O([.PM)[NZDSLA@C,CM@$G"CDX`)_"@"O170?8O#^D_+J=U
M/JEUT:WTR58HXCWS.Z,'8$$81"A!!$AZ4?VOX=E_<S^%_+MT^Y+:7\B7+8X'
MF/('C/')VQIDX(VCY2`<_170?V#9ZM\_AZ]\V8\_V;=D1W(/]V,_<GY*J-I6
M1SG$0%8<\$UK<2V]Q%)#/$Y22.12K(P.""#R"#QB@".BBB@`HHHH`****`"B
MBB@`HHHH`****`%5BIRI(/J*?Y\O_/5_^^C4=%:0K5(*T)->C%9,D\^7_GJ_
M_?1KO?%#LWAC4-S$X_X1_J?^H;+7GU>@>)O^18U#_N7O_3;+3E7JS5I2;^86
M1Y_11160PHHHH`]@^$'_`"3SXG?]@H?^BKBO'Z]@^$'_`"3SXG?]@H?^BKBO
M'Z`"BBB@`HHHH`****`"BN@\&!/^$@>22"";R=/OID2>%94WI:2NI*,"IPR@
M\@]*C\:00VOCKQ#;V\4<,$6IW*1QQJ%5%$K```<``<8H`PZ***`"N@\0_P#(
M#\)_]@J3_P!+;JN?KH/$/_(#\)_]@J3_`-+;J@#GZZ#P;_R'+G_L%:E_Z135
MS]=!X-_Y#ES_`-@K4O\`TBFH`Y^BBB@`HHJ2"5H)XYE`+1L&`/3(.:&.*3:3
MV&R1R0R%)49''56&"*WKK_B2^%X+$?+?:KMNKGLT=N#^YC/0C><RE3D,HMV%
M5H([CQ1K^FZ?`L$$US)%9PYR$4LP4$X!(&6[#@>M,\2:E#J_B74K^U61+2:X
M<VT;@`Q0YQ&F`2%"H%4`<```<"IBVU[VYI6C3C4:I.\>C,NBBBJ,@KH+K_B=
M>%X+X?-?:5MM;GNTEN3^YD/4G8<Q%C@*IMU%<_70>$_W\^K:<W$-YI5UYC#[
MP\E/M*X^KP(#_LENAP0`<_1110`445V%WK$VB>'_``U'96>E?Z1I\DTSSZ5;
M3N[_`&NX3)>2-F^ZBCKVH`X^BN@_X3+5/^?70_\`P167_P`9K4T'7KG6;R[L
MKVRT9H&TR_?]WH]I$P9+65U(9(PP(90<@CI0!C^"X(;KQUX>M[B*.:"74[9)
M(Y%#*ZF5000>"".,5[_JNI^"]!\*^&-4U'PIX1CGUBR6X99K1HU#;(V8)Y=O
M*<9?^(CMUYQX)X$_Y*'X:_["MK_Z-6O0/B__`,D\^&/_`&"C_P"BK>@#?_X3
M[X>?]"QX&_[]W'_R!1_PGWP\_P"A8\#?]^[C_P"0*\`HH`]__P"$^^'G_0L>
M!O\`OW<?_(%'_"??#S_H6/`W_?NX_P#D"O`**`/IME\(>(_A]XEO+/PKX?@G
M@T>:[@N+*V5EVD3HK*SPQNKAX).-O&%()SQ\R5[_`.`?^20^(O\`L5'_`/2C
M4J\`H`*]`\3?\BQJ'_<O?^FV6O/Z]`\3?\BQJ'_<O?\`IMEH`\_HHHH`****
M`/8/A!_R3SXG?]@H?^BKBO'Z]@^$'_)//B=_V"A_Z*N*\?H`****`"BBB@`H
MHHH`Z#P;_P`ARY_[!6I?^D4U'CO_`)*'XE_["MU_Z-:CP;_R'+G_`+!6I?\`
MI%-1X[_Y*'XE_P"PK=?^C6H`Y^BBB@`KH/$/_(#\)_\`8*D_]+;JN?KH/$/_
M`"`_"?\`V"I/_2VZH`Y^N@\&_P#(<N?^P5J7_I%-7/UT'@W_`)#ES_V"M2_]
M(IJ`.?HHHH`****`"N@\:?O_`!1=:FO,.K8U*,CE1YPWL@;^+8Y>,G^]&W`.
M0.?K<L+FTU+2_P"R-3NH[5XG#V5].KND"_,9(FV`OL8L&&`VUE.%'F.P`,.B
MKFI:5?:1<+!?VTD#N@DC+<K*A)`=&'#H<'#*2#V)JG0`5T'AK_1+/7=5/#6V
MGO!"7^X\DY$!0^K>4\[@`Y_=YY"L*IZ;H%]J5NUX%CMM/1RDE]=-Y<"L`"5#
M'[[A3N\M`SD`X4U)JU];I9P:1ILF^T@^:XF52HO)\M^]P?FVJK;$#=@6VHTC
MK0!CT444`%=!XA_Y`?A/_L%2?^EMU7/UT'B'_D!^$_\`L%2?^EMU0!S]=!X-
M_P"0Y<_]@K4O_2*:N?KH/!O_`"'+G_L%:E_Z134`'@3_`)*'X:_["MK_`.C5
MKT#XO_\`)//AC_V"C_Z*MZ\_\"?\E#\-?]A6U_\`1JUZ!\7_`/DGGPQ_[!1_
M]%6]`'C]%%%`!1110![_`.`?^20^(O\`L5'_`/2C4J\`KW_P#_R2'Q%_V*C_
M`/I1J5>`4`%>@>)O^18U#_N7O_3;+7G]>@>)O^18U#_N7O\`TVRT`>?T444`
M%%%%`'J'PDUFSBTGQ?X9D?9J6OZ>;?3PY"I+,(Y5$98D!68R#&>#C&<X!\SG
M@FM;B6WN(I(9XG*21R*59&!P00>00>,5'7876I_\)SIT$-U#YGBNWVQQ7>[#
M:E"!@1N,?-<+\H5L@NN5.YP@8`X^BBB@`HHHH`U/#^E0ZSJWV2XN9+:!;>XN
M))8XA*P6*%Y2`I9020F.HZU'KNF?V)XAU/2?.\[[#=RVWF[=N_8Y7=C)QG&<
M9-:'@W_D.7/_`&"M2_\`2*:CQW_R4/Q+_P!A6Z_]&M0`>#?^0Y<_]@K4O_2*
M:CQW_P`E#\2_]A6Z_P#1K4>#?^0Y<_\`8*U+_P!(IJ/'?_)0_$O_`&%;K_T:
MU`'/T444`%=!XA_Y`?A/_L%2?^EMU7/UT'B'_D!^$_\`L%2?^EMU0!S]=!X-
M_P"0Y<_]@K4O_2*:N?KH/!O_`"'+G_L%:E_Z134`<_1110`4444`%%%%`&II
MOB/5])MVM;2^D%F[EY+.4"6WD;`&7A<%&/`P2IP5!Z@5<_X2R5?WT>C:&E\W
M$EU_9Z-O7T\ELP+T'*1JW'7EL\_10!<U+5;[5[A9[^YDG=$$<8;A8D!)"(HX
M1!DX50`.P%4Z**`"BBM0ZY,WA5/#[6MH8$O6O4N#&?/5F0(R!LX"$*I(QR5'
M/%`&770>(?\`D!^$_P#L%2?^EMU7/UT'B'_D!^$_^P5)_P"EMU0!S]=!X-_Y
M#ES_`-@K4O\`TBFKGZZ3P-"USXDD@0QAY-,U!%,DBHH)LYARS$!1[D@#O0!C
MZ3J4VC:S8ZI;K&T]E<1W$:R`E2R,&`."#C(]176:Q\2IM>T[2[#4_#.ASVNE
MQ>39IFZ7RDPHQE9P3PB]<]*Q_P#A#=4_Y^M#_P#![9?_`!ZC_A#=4_Y^M#_\
M'ME_\>H`/^$ATO\`Z$S0_P#O]>__`"11_P`)#I?_`$)FA_\`?Z]_^2*/^$-U
M3_GZT/\`\'ME_P#'J/\`A#=4_P"?K0__``>V7_QZ@`_X2'2_^A,T/_O]>_\`
MR11_PD.E_P#0F:'_`-_KW_Y(H_X0W5/^?K0__![9?_'J/^$-U3_GZT/_`,'M
ME_\`'J`-RW^*FH6/A^]T73]#T:TM+RR:QD\L7#,(B96P"\K<AIY#DY^]W``'
M!UT'_"&ZI_S]:'_X/;+_`./4?\(;JG_/UH?_`(/;+_X]0!3&DP_\(J^LMJ=H
M)Q>K:IIX<&<KL+-*5SD(#M4'!R2>F.>L\3?\BQJ'_<O?^FV6N?\`^$-U3_GZ
MT/\`\'ME_P#'JZ3Q="UMH&JP.8R\;Z`C&.174D:=*.&4D,/<$@]J`/.Z***`
M"BBB@`HHHH`Z#_A,]7;F5-*GD/+37&CVDLDA[L[O$6=CU+,22>22:/\`A,M4
M_P"?70__``167_QFN?HH`Z#_`(3+5/\`GUT/_P`$5E_\9H_X3+5/^?70_P#P
M167_`,9KGZ*`.DA\<ZU;.7@BT:)RC(631+)2592K#B+H5)!'<$BB?QSK5U<2
MW%Q%HTT\KEY))-$LF9V)R228LDD\YKFZ*`.DA\<ZU;.7@BT:)RC(631+)259
M2K#B+H5)!'<$BB?QSK5U<2W%Q%HTT\KEY))-$LF9V)R228LDD\YKFZ*`.@_X
M3+5/^?70_P#P167_`,9H_P"$RU3_`)]=#_\`!%9?_&:Y^B@#H/\`A,M4_P"?
M70__``167_QFL_5M:O=;E@DO6@_T>+R84@MHX$1-S/@)&JK]YV/3O6?10`5T
M'@W_`)#ES_V"M2_](IJY^NH^'WVS_A+!_9WG_;O[/O\`[/\`9\^9YGV2;;LQ
MSNSC&.<T`<O17H'_`!=__J>?_)NC_B[_`/U//_DW0!Y_17H'_%W_`/J>?_)N
MC_B[_P#U//\`Y-T`>?T5Z!_Q=_\`ZGG_`,FZ/^+O_P#4\_\`DW0!Y_17H'_%
MW_\`J>?_`";H_P"+O_\`4\_^3=`'G]%>@?\`%W_^IY_\FZ/^+O\`_4\_^3=`
M'G]%>@?\7?\`^IY_\FZ/^+O_`/4\_P#DW0!Y_70>(?\`D!^$_P#L%2?^EMU7
M0?\`%W_^IY_\FZS_`![_`&QY?AK^W_MW]I_V4WG?;]_G?\?=SMW;_F^[MQGM
MB@#CZN:7JEWHU^M[9/&LZHZ?O(DE4JZ%&!5P5(*L1@@]:IT4`=!_PF6J?\^N
MA_\`@BLO_C-'_"9:I_SZZ'_X(K+_`.,US]%`'0?\)EJG_/KH?_@BLO\`XS1_
MPF6J?\^NA_\`@BLO_C-<_10!T'_"9:I_SZZ'_P""*R_^,T?\)EJG_/KH?_@B
MLO\`XS7/T4`=!_PF6J?\^NA_^"*R_P#C-'_"9:I_SZZ'_P""*R_^,US]%`'0
M?\)EJG_/KH?_`((K+_XS4>K^+M8URR^QWTEIY&^)RL%C!`6,:%(\F-%)"JQ4
M`G`!XK#HH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
BBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`


#End
