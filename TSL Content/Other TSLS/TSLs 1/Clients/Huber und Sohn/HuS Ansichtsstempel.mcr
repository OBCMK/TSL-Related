#Version 7
#BeginDescription
Version 1.1   20.11.2006   th@hsbCAD.de
   - Layerzuordnung auf 'Wandinfo' (Layer J) geändert
Version 1.0   12.04.2006   th@hsbCAD.de
   - stellt einen Ansichtsstempel dar
   - dieses TSL kann nur über das TSL 'HuS Öffnungsstempel' eingefügt werden
   - um eine ADT Ansicht erzeugen zu können muß dieses TSL aufgelöst werden

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
		
// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		showDialog();
		if (_Opening.length()<=0)
			return;
		Element el = _Opening[0].element();	
		if (!el.bIsValid()) return;
		_Element.append(el);
		
		CoordSys csOp = _Opening[0].coordSys();
		_Pt0 = csOp.ptOrg() + csOp.vecX() * 0.5 * _Opening[0].width() - el.vecZ() * U(200);
		return;
	}// end bOnInsert
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// declare standards
	Entity entOp = _Entity[0];
	Opening op0 = (Opening)entOp;
	if (!op0.bIsValid()) return;
	OpeningSF op = (OpeningSF)op0;
	
	Element el = op.element();	
	if (!el.bIsValid() || !op.bIsValid()) 
	{	
		reportNotice("\n" + T("Error caused by selection set.") + " " + T("No valid element or opening found."));
		eraseInstance();
		return;
	}

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	

// assigning
	assignToElementGroup(el, TRUE, 0, 'J');	
	
	
// relocate _Pt0, must be always outside
	_Pt0 = _Pt0 - vz * (vz.dotProduct(_Pt0 - ptOrg) + (el.dPosZOutlineFront() - el.dPosZOutlineBack()));	
// collect data
	String sData[0];
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasString("data"+i))
			sData.append(_Map.getString("data"+i));

			
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(-vz);
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);
	double dTxtH = dp.textHeightForStyle("O", sDimStyle);
	
// get max width
	double dMaxWidth;
	for (int i = 0; i < sData.length(); i++)
	{
		double dMyWidth = dp.textLengthForStyle(sData[i], sDimStyle);
		if (dMaxWidth < dMyWidth)
			dMaxWidth = dMyWidth;
	}			
	
// create stamp
	double dOff = 0;
	Point3d ptRef = _Pt0;
	ptRef.transformBy(vx * 0.5 * dMaxWidth - vy * sData.length() * dTxtH * 1.5 );
	
	
	for (int i = 0; i < sData.length(); i++)
	{
		dp.draw(sData[i],ptRef , -vx, vy, 1 ,dOff);//nArLR[nLR]
		dOff += 3;
	}	
				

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
M"`'0`6(#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,*AI#D`\#J/K2ZC%\M
M/[B_E19"N'EI_<7\J+(+AY:?W%_*BR"X>6G]Q?RHL@N'EI_<7\J+(+AY:?W%
M_*BR"X>6G]Q?RHL@N'EI_<7\J+(+AY:?W%_*BR"X>6G]Q?RHL@N'EI_<7\J+
M(+AY:?W%_*BR"X>6G]Q?RHL@N'EI_<7\J+(+AY:?W%_*BR"X>6G]Q?RHL@N'
MEI_<7\J+(+@H"R,``.!T_&@8ZF(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`&C_`%C?0?UI=0'4P$WCW_(TKCL&\>A_[Y-%
MPL&\>A_[Y-%PL&\>A_[Y-%PL&\>A_P"^31<+!O'H?^^31<+!O'H?^^31<+!O
M'H?^^31<+!O'H?\`ODT7"P;QZ'_ODT7"P;QZ'_ODT7"P;QZ'_ODT7"P;QZ'_
M`+Y-%PL&\>A_[Y-%PL`8$XYY]J+A86F(:/\`6-]!_6EU`=3`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&C_6-]!_6EU`=3
M`1.GXG^=)#8M,04`%`!0`4`%`!0`4`%`!0`4`%`!0`C=5^O]#28T+3$-'^L;
MZ#^M+J`ZF`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`-'^L;Z#^M+J`ZF`B=/Q/\Z2&Q3P#3$'/J/RH%J'/J/RH#4.?4?E0
M&H<^H_*@-0Y]1^5`:ASZC\J`U#GU'Y4!J'/J/RH#4.?4?E0&H<^H_*@-1K,0
M<#!/7Z#_`#_GK3#4=2&(W5?K_0TF-"TQ#1_K&^@_K2Z@.I@%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1_K&^@_K2Z@.I@
M(G3\3_.DAL4]#3)>P4#"@`H`*`"@`H`*`"@`H`1FQP!DGH*`$"X!).2>IIB>
MPZD,1NJ_7^AI,:%IB&C_`%C?0?UI=0'4P"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!H_UC?0?UI=0'4P$3I^)_G20V*>AI
MDO8*!A0`4`%`!0`4`%`!0`C,%'\AZT`"J02Q^\?\_P"?\B@!3T-`GL%`Q&ZK
M]?Z&DQH6F(:/]8WT']:74!U,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`:/]8WT']:74!U,!$Z?B?YTD-BGH:9+V"@84`%
M`!0`4`%`!0`$A1D]*`&J"6W-P3P!Z?Y[_P#ULT`.H`#T-`GL%`Q&ZK]?Z&DQ
MH6F(:/\`6-]!_6EU`=3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`&C_6-]!_6EU`=3`1.GXG^=)#8IZ&F2]@H&%`!0`4`%
M`!0`$@#)X`H`:H+-N/3^$'^?^?ZD4P'4@"@`/0T">P4#$;JOU_H:3&A:8AH_
MUC?0?UI=0'4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@!H_P!8WT']:74!U,!$Z?B?YTD-BGH:9+V"@84`%`!0`4`%`#1\
M[9_@'3W/K_A^?H:8#J0!0`4`!Z&@3V"@8C=5^O\`0TF-"TQ#1_K&^@_K2Z@.
MI@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M#1_K&^@_K2Z@.I@(G3\3_.DAL4]#3)>P4#"@`H`*`"@!I^=B/X!U]SZ?X_EZ
MBGL`ZD`4`%`!0`'H:!/8*!B-U7Z_T-)C0M,0T?ZQOH/ZTNH#J8!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`T?ZQOH/ZTNH
M#J8")T_$_P`Z2&Q3T-,E[!0,*`"@`H`:268J.`.I_I_G^N0P'``#`X`I`%`!
M0`4`%``>AH$]@H&(W5?K_0TF-"TQ#1_K&^@_K2Z@.I@%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1_K&^@_K2Z@.I@(G3\
M3_.DAL4]#3)>P4#"@`H`:Q);:O!ZD^G^?\^A`'`!1@=*`"@`H`*`"@`H`#T-
M`GL%`Q&ZK]?Z&DQH6F(:/]8WT']:74!U,`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:/\`6-]!_6EU`=3`1.GXG^=)#8IZ
M&F2]@H&%`",QSM7[W\O\_K^9H`%4*/YGUH`6@`H`*`"@`H`*``]#0)[!0,1N
MJ_7^AI,:%IB&C_6-]!_6EU`=3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`&C_6-]!_6EU`=3`1.GXG^=)#8IZ&F2]@H&(S
M8X`R3T%``JXY)R3U-`"T`%`!0`4`%`!0`4`!Z&@3V"@8C=5^O]#28T+3$-'^
ML;Z#^M+J`ZF`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`-'^L;Z#^M+J`ZF`B=/Q/\`.DAL4]#3)>PC,%'\AZT#!5()8_>/
M^?\`/^10`M`!0`4`%`!0`4`%`!0`'H:!/8*!B-U7Z_T-)C0M,0T?ZQOH/ZTN
MH#J8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`T?ZQOH/ZTNH#J8")T_$_SI(;%/0TR7L-09.\]QQ[#_P"OW_#TS3&.I`%`
M!0`4`%`!0`4`%`!0`'H:!/8*!B-U7Z_T-)C0M,0T?ZQOH/ZTNH#J8!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`T?ZQOH/Z
MTNH#J8")T_$_SI(;%/0TR7L-/R,3_`>OL?7_`!_/U-/<8ZD`4`%`!0`4`%`!
M0`4`%``>AH$]@H&(W5?K_0TF-"TQ#1_K&^@_K2Z@.I@%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1_K&^@_K2Z@.I@(G3\
M3_.DAL4]#3)>P4#&CY&Q_`>GL?3_``_+T%,!U(`H`*`"@`H`*`"@`H`#T-`G
ML%`Q&ZK]?Z&DQH6F(:/]8WT']:74!U,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:/]8WT']:74!U,!$Z?B?YTD-BGH:9+
MV"@8$`C!Y!H`:I*MM/3^$G^7^?Z$TP'4@"@`H`*`"@`H`*``]#0)[!0,1NJ_
M7^AI,:%IB&C_`%C?0?UI=0'4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@!H_UC?0?UI=0'4P$3I^)_G20V*>AIDO8*!A0`
M$!A@]*`&J2&VMR1R#Z_Y[_\`U\4`.H`*`"@`H`*`"@`/0T">P4#$;JOU_H:3
M&A:8AH_UC?0?UI=0'4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!H_UC?0?UI=0'4P$3I^)_G20V*>AIDO8*!A0`4`(RAA
M_(^E``K$DJ?O#_/^?\F@!:`"@`H`*`"@`/0T">P4#$;JOU_H:3&A:8AH_P!8
MWT']:74!U,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`:/]8WT']:74!U,!$Z?B?YTD-BGH:9+V"@84`%`!0`C+GD'!'0T`
M"MG@C!'44`+0`4`%`!0`'H:!/8*!B-U7Z_T-)C0M,0T?ZQOH/ZTNH#J8!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`T?ZQO
MH/ZTNH#J8")T_$_SI(;%/0TR7L%`PH`*`"@`H`1E.=R_>_G_`)_3\P0`5@P_
MF/2@!:`"@`H`#T-`GL%`Q&ZK]?Z&DQH6F(:/]8WT']:74!U,`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:/]8WT']:74!U
M,!$Z?B?YTD-BGH:9+V"@84`%`!0`4`%`#6!#;EY/0CU_S_GU``X$,,CI0`4`
M%``>AH$]@H&(W5?K_0TF-"TQ#1_K&^@_K2Z@.I@%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1_K&^@_K2Z@.I@(G3\3_.D
MAL4]#3)>P4#"@`H`*`"@`H`*`&D%6+#D'J/Z_P"?Z8+`<"",CD&D`4`!Z&@3
MV"@8C=5^O]#28T+3$-'^L;Z#^M+J`ZF`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-'^L;Z#^M+J`ZF`B=/Q/\`.DAL4]#3
M)>P4#"@`H`*`"@`H`*`"@!I^1B?X#U]CZ_X_GZFGN`ZD`'H:!/8*!B-U7Z_T
M-)C0M,0T?ZQOH/ZTNH#J8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`T?ZQOH/ZTNH#J8")T_$_SI(;%/0TR7L%`PH`*`"@
M`H`*`"@`H`*`&CY&Q_`>GL?3_#\O04P''H:0GL%`Q&ZK]?Z&DQH6F(:/]8WT
M']:74!U,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`:/]8WT']:74!U,!$Z?B?YTD-BGH:9+V"@84`%`!0`4`%`!0`4`%``
M0",'D&@!F2N5/3'RD_R_S_0FF)[#Z0Q&ZK]?Z&DQH6F(:/\`6-]!_6EU`=3`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&C
M_6-]!_6EU`=3`1.GXG^=)#8M,08^OYT"L&/K^=`6#'U_.@+!CZ_G0%@Q]?SH
M"P8^OYT!8,?7\Z`L&/K^=`6#'U_.@+!CZ_G0%A"H/7FBX6%H&(W5?K_0TF-"
MTQ#1_K&^@_K2Z@.I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`#1_K&^@_K2Z@.I@-5L`@@]3V/K23&+O'H?^^31<+!O'H?
M^^31<+!O'H?^^31<+!O'H?\`ODT7"P;QZ'_ODT7"P;QZ'_ODT7"P;QZ'_ODT
M7"P;QZ'_`+Y-%PL&\>A_[Y-%PL&\>A_[Y-%PL&\>A_[Y-%PL&\>A_P"^31<+
M!O'H?^^31<+"$Y9<`]?3VH`=3$-'^L;Z#^M+J`ZF`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-'^L;Z#^M+J`ZF`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-'^L;Z#^M+J`ZF`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-(8.2`#D8Y-(89?^
MZO\`WU_]:C409?\`NK_WU_\`6HU`,O\`W5_[Z_\`K4:@&7_NK_WU_P#6HU`,
MO_=7_OK_`.M1J`9?^ZO_`'U_]:C4`R_]U?\`OK_ZU&H!E_[J_P#?7_UJ-0#+
M_P!U?^^O_K4:@&7_`+J_]]?_`%J-0#+_`-U?^^O_`*U&H!E_[J_]]?\`UJ-0
M#+_W5_[Z_P#K4:@&7_NK_P!]?_6HU`,O_=7_`+Z_^M1J`9?^ZO\`WU_]:C4`
MR_\`=7_OK_ZU&H`H.XD@#(`X-`#J8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`$4I(<?,0,=JN*T$(K[03N)[8--JX`VY<$R'=Z4E9]`)&;$>[VJ4M;#&1M
MEN7)SV(JI(1+4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&.K%]RD#C%4FK:@
M`5SD.00?2BZZ`-,;'C(Q]*?,A$A4;-OMBIOK<8U48,"Q!`Z4VU8!]2`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0!'(Y#!00,]S5)=0$\Q@A]1W'2GRJXAYD`QP
M<^GI4\HQ#*O'!.:?*P`2J2!@\\4<K`<#DD8(QZU-@(VD.X@$`#U[U:6@A6=B
M<)V&:22ZC`R_N\C[Q[4<NH#HR60$]:3T8">:O/7(.,4^5@.)PN<$^U2`P.PC
M8GJ#565P!7;<`<'(R*&D`BR,7&3UXQCI3:5A`9&^\/N@XQ19;`2,P5=W;VJ4
MKC&^<OH:?*P`RJ,<$Y&>*.5@`E4D#GFCE8#ZD`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!CAB1@`CT-4K`-V,5;C&>PIW5Q`
MZ.S<CMZ]*$T@!$8,I(Z#_&AM6`18V&WCH<_RH;0$H)).1CTYZU`R-HVRV`&S
M^E6FA"[65@5&>,&BZ>X#?).,YYQTHY@'Q*57D_AZ4I.XQ-K%]Y`Z]*=U:PB2
MH&,V$HX/<DBJOJ@&JC%AD8P,9IMH0+&<C('!ZCO0V`;&`*`?*3UHNMP'NN8R
MJBI3U&,"-D\=5Q577XB!4;'(_A(H;7X@`1L1\=#S1=:@2U`PH`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!CNP<*H!R*I)6NP$,
MC*,%0#UI\J8A7?:@(ZGI22NQB;Y.3M!`ZT[(0]&W+FI:L,3S%QG/'2BS`#(@
M.":.5@(),R;1TIVTN`X.I.`>:5F`@D4D#/6BS`7<-VW/(I6`:[LIX7@=35))
M@#/T"C)/-"7<!R-O7.,4FK`)YBYQGFBS`/,7&<\468!YJ?WJ.5@.I`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1NN
MZ49&1BJ3L@!%VL5(R#WQ0W?4!J*V\!APM-M6$&!EMR,3DXH^8$D8(0`U,MQD
M.&V;=IZYZ5>E[B'%3B3Y><\<4K[`"*=_0C*]<=.*&]`$1&#C@CUXIMJP"E#Y
M0^7G/I2OJ!*,;S\O/KBIZ#&29)*[<CMBFNX"$,K(Q!)Q@XIZ.Z$.A!"<]S2D
M]1C&0X8[3G=33_(0.IRV%XR.@H3`'0[FPO&../I0GH!*OW!]*E[C%I`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`A<!L
M'IC.:=@$#@Y/1>Q/>BP#B0.I`I`-+C<`"#GWZ4[`.R,9SQ2`0MA<@;OI3L`B
M/N/3C'6AJP#J0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!&Z[Y,?[-4G9`-=MT>,<J
M>::5F()&#$D'/R_UH2L`$*!'D<'K1KJ`W_EEZ#=Q3Z@`W!6QR.YIZ7`='@RY
M3A<<U+VU`FJ!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UF53SP?I32;`3>G+9_'%.
MS`-\9].GI19@&^,X&1^5%F`^I`"0HYX%&X";E51V!Z4[-@&]=N[/%%F`!U()
M!X%%F`*ZMT-#30"T@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"*3/G#:<'%6MA"N'VC)&=W%"
MM<`PX5MQ!&#2TZ#&'.P992/3O5=1$JA=Y(/..E0V[#&S*-I;O3B^@`<8C)Z"
MGW$,(R&/5=U/_(!6Y9\'(Q_A0MD`JG]XF#_#2>S`)!NE`SC(H6B`8N<H<GKB
MFP!0=H()&3BA@21<%E[`\5,NXR2I`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0[0P)(!^M/6P`2K#.0<<]
M:-0`LI&"P_.BS`:!$#D$?G3O(!P`SN'4]Z5^@"D!A@]*6P"84KC@@4];@`VD
M8&"/2C4`7;C"X^E#N`+M!PN,T.X!M&[=CD4K@((U&..G-.[`4(H&`.^:+L`"
M@$D#KUI7`6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@"&4$R@`9XZ5<=A#<?*QX&.,4^H"JA.,H,>N?_KT
M-@(JDC(4$>I--L"1%)1"&(Q^M0WJQCV&X8SBDG8"$9\@_6K^T(5AL8A1G*TD
M[[]P`+M*%1DD47O>X"!0$5@,DM3OK8"28D(,''-3'<8QBXW?-]VFK"!F8[F!
MP!@XH26P#E9O,&3G<,_2DTK#)*D`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!"H+ANXIWTL`C1AB3R,]:$[
M`.`P`/2D!'Y*^IJN9@.*`[>VWI2N`ZD`T1J%*]0:=W>X`L:KGOFAR;`%C56R
M*')L`\M=^[O1=VL`KJ'&#0G8!"@.[K\U%P#RQ@CGG'Z47`-@W`\\#%%P'4@"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`(Y0Q(ZE>X%5&P"*NX%23@'C/44V[:B$C0%VZ_*>*&]`'0?</UI2
MW&1`X"GK\W^%6(EC&\[V.3Z>E2]-`)!G'.,^U0,A8$.,'+GKBK6WD(=)GS%R
M>,\4+8!'!9F.?N]*%H`G,N`3VS1L`^)BR<]J4E9C&"5SC@<\4^5"%\QL=!NS
MBCE0`96&>!P<4<J`EJ!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`-=-QR"0::=@!$VDDG)/>ANX`J;2QSUH;N
M`AC.20Y&>:?,`>4!MP>AS]:.8!0F'W`XSU%*^E@%4$+@G/O28#!"0<ASFKYO
M(0YDW%3GI4IV&(\98Y#8SUIIV`5DSC:=N.*28"J-J@>E)NX#!%C'S=#GI5<P
M"^7R3GOFCF`0Q9S\W4YZ4<P$E2`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$<K$$#)"^HJHH`5B%)8Y4=#0T`
MC294C!5J:CJ(/,.W!!''!HY0&AV!7J>.GYT[("0R_(&"D^OM4\NHQ/.^7.WO
MZT<H"-(2K#!4BFHB%$A"9QD`=:5M1@)<J3M/%'*`,Y,9."IH2U`02';M((.W
MK3Y1`)-L:YY)]Z.6[`4R\C"DY%+E&'G#;DCGTHY0%$FY20IR.U#C8`D)\K/0
MT+<",<X_>G)[<U7R$2(2N\')V\U+UL,6/.W)ZGFD]P'4@"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&NK$Y4_@>E--`-\K(.<
M`GTI\P"&-FR6(SVI\R0A7C+*H&.!23L,01L,$$9`I\R$*8CM`!Z'G/>ES:C&
M^4V",CDT^9"'-&2S$8Y%),8"-@"`1@^OK1=`"Q'YLD<CM0Y`!1RI7(QCBBZW
M`#&21TX7%%P$,1*CID4^;40J1%6!S]:3E=#$,1)8Y')R*?,(5(RN2,9[>E)N
MXQSJ63'&:2=F`@$@`'R\4]`!T+,"#[&A.P#ZD`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`86/FA<\$55M`"1]N/K0E<!%D
MPF6.>>U#CKH`Y9%8'MCUI.+0"+*K-@`TW%H!5D5C@4G%H!58,2!VH:L`QG8L
M0N./7O325M0!G;<0O&!DYH274`,O[L'^(T<NH#U.5!/I4O<!OFKNP?7%5RL`
M\U<9YZXHY6`><OO1RL!X.1D5(!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$;Y$H8*3@52VL`C[G`^4C!Z4U
M9"&%6PWRGKT_.G=`/<?.Y/`QU_*DGH@&J=[J.G&*;T0`D;!QP1CO0VK`3*Q)
M((QC]:AH9$R'+87.[H?2J3$*RL&R!G(P:$T`GE$+G=SCI1S`21@A!DY_I4MZ
MC(V4[6X.=WI5)Z_(02*26P#U'\J$P!U)=\`]/\*$]$!*OW!]*E[C%I`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`V1]@'&<TTK@&\;`QX!HMK8!=PR1GD46`:9%VDCGVIV=P!2B\\`FAW8#BR
MC&3UI68#5D!`SQDX%-Q`4R*,\].*5F`H=6Z&BS0`'4G`/-%F`*P89!S2:L`T
MRX)^7@'&<U7*`\D*,GI4[@)O7&<\4[,`+J.I]Z+,`W+G&>:+,!:0!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!&P
M+R8!^Z/2J3L@(VR%*'L<U2[B%/S.^`>G3\J-D@&@<-QVI@##D9XX'XT(!R\!
M6*[AC'ZTF`@X"GL&_P`*8`W(8_[7^-"`<RY=P!V_PJ4]$`)_K%XQQ3>P$B%6
M&5&!4--;C(^0K1X))/I5];B))?\`5FHCN,B`&3QT7/Z5?^8@`R.><(:/\P`<
M",CJ31W`GK,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`,`P(-"=@&K&JG(S^--R;`=2`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
A`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`/_9
`


#End
