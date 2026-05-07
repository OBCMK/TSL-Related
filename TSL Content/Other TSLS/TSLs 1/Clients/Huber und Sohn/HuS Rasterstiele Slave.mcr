#Version 7
#BeginDescription
Version 1.1   14.02.2005   th@hsb-systems.de
   - Konstruktionshölzer werden abgezogen
   - doppeltes Einfügen je Element ist blockiert
Version 1.0   14.02.2005   th@hsb-systems.de
   - berechnet die Laufmeter der Rasterstiele und zeigt
     diese in der Elementansciht an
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
PropString sMat(0,"NH",T("Material"));
PropString sGrade(1,"203",T("Grade"));
PropDouble dWidth(0,U(80),T("Width"));
PropString sDimstyle(2,_DimStyles,T("Dimstyle"));
PropInt nColor (0,11,T("Color"));

setExecutionLoops(1);
// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Element.append(getElement());
		_Pt0 = _Element[0].coordSys().ptOrg() - _ZW * U(100);
	


		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();



if (_Element.length() <= 0) {
	eraseEntity();

	return;
}
if (nColor > 255 || nColor < 0) nColor.set(11);


// check if HuS Rasterstiele Slave is already linked with element
	TslInst tslList[0];
	tslList = _Element[0].tslInstAttached();
	int nLinkedTSLs;
	for (int i = 0; i < tslList.length();i++)
		if (tslList[i].scriptName() == scriptName())
			nLinkedTSLs++;

	if (nLinkedTSLs > 1){
		reportMessage("\n" + T("Element") + " " + _Element[0].number() + " " + T("has already the same tsl linked to it!"));
		eraseInstance();		
	}

// collect beams
	Beam bmFrame[0], bmOther[0];
	Beam bm[] = el.beam();


	//delete all standard distribution studs and filter framing beams
	for (int i = 0; i < bm.length(); i++) {
		if (_bOnDebug)
			bm[i].setColor(bm[i].name("hsbId").atoi() );

		if (bm[i].name("hsbId") == "114")
			bm[i].dbErase();
		else if(bm[i].name("hsbId") == "3" ||	//giebel links
				 bm[i].name("hsbId") == "4" ||	//rähm
				 bm[i].name("hsbId") == "5" ||	//giebel rechts
				 bm[i].name("hsbId") == "18" ||	//ecke links
				 bm[i].name("hsbId") == "24" ||	//ecke rechts
				 bm[i].name("hsbId") == "32")		//Schwelle
			bmFrame.append(bm[i]);
		else
			bmOther.append(bm[i]);
	}
	
// get outline shape and midpoint
	PLine pl = el.plEnvelope(pt0);
	Point3d ptMid, ptEnv[0];
	ptEnv = pl.vertexPoints(TRUE);
	ptMid.setToAverage(ptEnv);
	ptMid.vis(3);
	
// createbody from outline shape
	Body bd(pl,vz * el.zone(0).dH(),-1);
	bd.vis(nColor);

// get all cuttingvectors
	for (int i = 0; i < bmFrame.length(); i++){
		Vector3d vCut;
		vCut= bmFrame[i].vecD(Vector3d(bmFrame[i].ptCen()-ptMid));
		vCut.vis(bmFrame[i].ptCen(),4);
		Cut ct(bmFrame[i].ptCen() - 0.5 * bmFrame[i].dD(vCut) * vCut, vCut);
		bd.addTool(ct,0);

	}


	double dBrutArea, dNetArea;

// get a pp from it
	PlaneProfile ppEl,ppOther;
	
	ppEl = bd.extractContactFaceInPlane(Plane(pt0,-vz),U(1));

	for (int i = 0; i < bmOther.length(); i++){
		ppOther = bmOther[i].envelopeBody().extractContactFaceInPlane(Plane(pt0,-vz),U(1));
		ppEl.subtractProfile(ppOther);
	}
 
	PLine plPP[0];
	plPP = ppEl.allRings();
	
	for (int i = 0; i < plPP.length(); i++)
		dBrutArea= dBrutArea + plPP[i].area();


// unite pp's and subtract openings
	Opening op[0];
	op = el.opening();
	for (int o = 0; o < op.length(); o++){
		int nPPUnite;
		PlaneProfile ppOp(op[o].plShape(pt0));
		nPPUnite = ppEl.subtractProfile(ppOp);
	}
	ppEl.vis(2);
	
// collect polylines from pp 
	plPP = ppEl.allRings();
	int nRingIsOp[0];
	nRingIsOp = ppEl.ringIsOpening();
	for (int p = 0; p < ppEl.numRings(); p++){
		
	  	if (nRingIsOp[p] == FALSE) {
			plPP[p].vis(1);
			dNetArea = dNetArea + plPP[p].area(); 
		}
		else{
			dNetArea = dNetArea - plPP[p].area(); 
			plPP[p].vis(2);		
		}
	}

// Display
	Display dp(nColor);
	dp.dimStyle(sDimstyle);
	dp.addViewDirection(vz);
	double dHeight,dLength;
	dHeight = el.zone(0).dH();
	dLength= dNetArea/1000/dWidth;
	String sHeight,sWidth,sLength;
	sHeight.formatUnit(dHeight , 2, 0);
	sWidth.formatUnit(el.zone(0).dH(), 2, 0);
	sLength.formatUnit(dLength, 2, 0);
	dp.draw(sLength + T("lfm") + " " + sMat + " " + sGrade + " " + sHeight +"/" + sWidth, _Pt0,vx,vy,1,0);

// assigning
	assignToElementGroup(el,TRUE,0,'I');

// set map
	_Map.setString ("sMat",sMat);
	_Map.setString ("sGrade",sGrade);
	_Map.setDouble ("dWidth", dWidth);
	_Map.setDouble ("dHeight", dHeight );
	_Map.setDouble ("dLength", dLength );
	_Map.setString ("el", el.number() );
	_Map.setString ("code", el.number() );
/*
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		dpDebug.color(1);


		Sheet shDebug[0];
		shDebug = el.sheet(-1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`2VW_'PGUI
M/8:-.LP&Q_ZM?H*!RW8ZD(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&I]Q?I3&
MQ4Z?B?YT@8M`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&CJWU_H*
M8Q4^XOTI`]Q:!&/6P@H`*`"@`H`EMO\`CX3ZTGL-&G68#8_]6OT%`Y;L=2$%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC8J=/Q/\Z0,6@04`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1U;Z_T%,8J?<7Z4@>XM`C'K804`%`!
M0`4`2VW_`!\)]:3V&C3K,!L?^K7Z"@<MV.I""@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@!J?<7Z4QL5.GXG^=(&+0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@!HZM]?Z"F,5/N+]*0/<6@1CUL(*`"@`H`*`);;_CX3ZTGL-&G68#8_
M]6OT%`Y;L=2$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC8J=/Q/\Z0,
M6@04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#1U;Z_T%,8J?<7Z4@>
MXM`C'K804`%`!0`4`2VW_'PGUI/8:-.LP&Q_ZM?H*!RW8ZD(*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`&I]Q?I3&Q4Z?B?YT@8M`@H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`$WCMS]*!V#)[+^9__`%T`)AN[?D/_`-=,`48+?7^E`,5/N+]*
M0/<6@1CUL(*`"@`H`*`);;_CX3ZTGL-&G68#8_\`5K]!0.6['4A!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`U/N+]*8V*G3\3_`#I`Q:!!0`4`%`!0`4`%`!0`
M4`%``2!U.*`$W#L":!V#+'H`/K_G^M`"8)ZL?PXI@&T>F?KS0%QU`AK2(IPS
M*#[FD!"UY$.A+?0?XU5F!)"_F1[\8W=OTI=0'I]Q?I2&]Q:!&/6P@H`*`"@`
MH`EMO^/A/K2>PT:=9@-C_P!6OT%`Y;L=2$%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`#4^XOTIC8J=/Q/\`.D#%H$%`!0`4`%`!0`A8#J10`;O12?\`/O0.P?-[
M#]?\*`T$V^I)_''\J8"A0.@H`6E<1&T\2C)D7\.:>H$+WJ#[JD_7BGRL+D3W
MDASM`4?F?\_A3Y.X7(6FD;.7;GWJN5"&4P"@#2M/^/9?Q_G63W?]=!DJ?<7Z
M4AO<6@1CUL(*`"@`H`*`);;_`(^$^M)[#1IUF`V/_5K]!0.6['4A!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`U/N+]*8V*G3\3_.D#%H$%`";E]<_3F@+!N/93
M^-`P^8]P/I_G^E,!-OJ2?QH`4`#H,4`(S*HRS`#W-*XB-[J)<_-DCL/\XIV;
M`A:^Z[4^A)I\K"Y$]U*W<*/857(A$3.S?>8G'J::26P#:8!0`4`%`!0`4`:5
MI_Q[+^/\ZR>[_KH,E3[B_2D-[BT",>MA!0`4`%`!0!+;?\?"?6D]AHTZS`;'
M_JU^@H'+=CJ0@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:GW%^E,;$4G'`[GJ?
M>D`N&[M^0_\`UTP#:._/U.:`N+TH$-:6-,[G4$=LT@(GO(Q]W+?A5<K`A:^8
M_=0#Z\_X4^3S"Y$UQ*PP7/X<4^5"(R23D\FJ`2@`H`*`"@`H`*`"@`H`*`"@
M#2M/^/9?Q_G63W?]=!DJ?<7Z4AO<6@1CUL(*`"@`H`*`);;_`(^$^M)[#1IU
MF`V/_5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`U/N+]*8V,,T<7
M#L`<GCK0KO8&0M?+_"A/U./\:?*Q7(GO)6^[A?H*?)W"Y$\LCYW.3GMVJE%(
M0RF`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&E:?\>R_C_.LGN_ZZ#)4^XOT
MI#>XM`C'K804`%`!0`4`2VW_`!\)]:3V&C3K,!L?^K7Z"@<MV.I""@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@!J?<7Z4QLS[O\`X^7_``_E5PV^_P#,DAJ@"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`TK3_`(]E_'^=9/=_UT&2I]Q?
MI2&]Q:!&/6P@H`*`"@`H`EMO^/A/K2>PT:=9@-C_`-6OT%`Y;L=2$%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC9GW?_`!\O^'\JN&WW_F20U0!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:5I_Q[+^/\ZR>[_KH,E3[B_2D-
M[BT",>MA!0`4`%`!0!+;?\?"?6D]AHTZS`;'_JU^@H'+=CJ0@H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`:GW%^E,;,^[_X^7_#^57#;[_S)(:H`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`-*T_X]E_'^=9/=_UT&2I]Q?I2&]Q:!&/
M6P@H`*`"@`H`EMO^/A/K2>PT:=9@-C_U:_04#ENQU(04`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`-3[B_2F-F?=_P#'R_X?RJX;??\`F20U0!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`:5I_P`>R_C_`#K)[O\`KH,E3[B_2D-[BT",
M>MA!0`4`%`!0!+;?\?"?6D]AHTZS`;'_`*M?H*!RW8ZD(*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`&I]Q?I3&S/N_^/E_P_E5PV^_\R2&J`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@#2M/^/9?Q_G63W?]=!DJ?<7Z4AO<6@1CUL(*
M`"@`H`*`);;_`(^$^M)[#1IUF`V/_5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`U/N+]*8V9]W_Q\O\`A_*KAM]_YDD-4`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`&E:?\>R_C_.LGN_ZZ#)4^XOTI#>XM`C'K804`%`
M!0`4`2VW_'PGUI/8:-.LP&Q_ZM?H*!RW8ZD(*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`&I]Q?I3&S/N_\`CY?\/Y5<-OO_`#)(:H`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`-*T_X]E_'^=9/=_P!=!DJ?<7Z4AO<6@1CUL(*`"@`H
M`*`);;_CX3ZTGL-&G68#8_\`5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`U/N+]*8V9]W_Q\O^'\JN&WW_F20U0!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`:5I_Q[+^/\ZR>[_KH,E3[B_2D-[BT",>MA!0`4`%`!0!+
M;?\`'PGUI/8:-.LP&Q_ZM?H*!RW8ZD(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`&I]Q?I3&S/N_P#CY?\`#^57#;[_`,R2&J`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@#2M/\`CV7\?YUD]W_709*GW%^E(;W%H$8];""@`H`*`"@"
M6V_X^$^M)[#1IUF`V/\`U:_04#ENQU(04`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`-3[B_2F-F?=_\`'R_X?RJX;??^9)#5`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0!I6G_'LOX_SK)[O^N@R5/N+]*0WN+0(QZV$%`!0`4`%`$MM_
MQ\)]:3V&C3K,!L?^K7Z"@<MV.I""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!J?
M<7Z4QLS[O_CY?\/Y5<-OO_,DAJ@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`TK3_CV7\?YUD]W_709*GW%^E(;W%H$8];""@`H`*`"@"6V_X^$^M)
M[#1IUF`V/_5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`U/N+]*8V
M9]W_`,?+_A_*KAM]_P"9)#5`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!I6G_`![+^/\`.LGN_P"N@R5/N+]*0WN+0(QZV$%`!0`4`%`$MM_Q\)]:
M3V&C3K,!L?\`JU^@H'+=CJ0@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:GW%^E
M,;,^[_X^7_#^57#;[_S)(:H`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`-*T_X]E_'^=9/=_UT&2I]Q?I2&]Q:!&/6P@H`*`"@`H`EMO\`CX3ZTGL-
M&G68#8_]6OT%`Y;L=2$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC8+T
M_$_SI60#J+(0460!19`%%D`460!19`%%D`460!19`%%D`460!19`%%D`460!
M19`%%D`460!19`-'5OK_`$H&*GW%^E`/<6@1CUL(*`"@`H`*`);;_CX3ZTGL
M-&G68#8_]6OT%`Y;L=2$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC8*
M"1]XCD_SI`+M/]X_I_A0%PVG^\?T_P`*`N&T_P!X_I_A0%PVG^\?T_PH"X;3
M_>/Z?X4!<-I_O']/\*`N&T_WC^G^%`7#:?[Q_3_"@+AM/]X_I_A0%PVG^\?T
M_P`*`N&T_P!X_I_A0%PVG^\?T_PH"X;3_>/Z?X4!<-I_O']/\*`N&T_WC^G^
M%`7#:?[Q_3_"@+AM/]X_I_A0%PVG^\?T_P`*`N(O!;G//]!3`5/N+]*0/<6@
M1CUL(*`"@`H`*`);;_CX3ZTGL-&G68#8_P#5K]!0.6['4A!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`U/N+]*8V*G3\3_.D#%H$%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`T=6^O\`04QBI]Q?I2![BT",>MA!0`4`%`!0!+;?\?"?
M6D]AHTZS`;'_`*M?H*!RW8ZD(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&I]Q?
MI3&Q4Z?B?YT@8M`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&CJWU
M_H*8Q4^XOTI`]Q:!&/6P@H`*`"@`H`EMO^/A/K2>PT:=9@-C_P!6OT%`Y;L=
M2$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#4^XOTIC8J=/Q/\`.D#%H$%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`T=6^O]!3&*GW%^E('N+0(QZV$%
M`!0`4`%`$MM_Q\)]:3V&C3K,!L?^K7Z"@<MV.I""@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!J?<7Z4QL5.GXG^=(&+0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!HZM]?Z"F,5/N+]*0/<6@1CUL(*`"@`H`*`);;_`(^$^M)[#1IU
MF`V/_5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`U/N+]*8V*G3\3
M_.D#%H$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`T=6^O]!3&*GW%
M^E('N+0(QZV$%`!0`4`%`$MM_P`?"?6D]AHTZS`;'_JU^@H'+=CJ0@H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`:GW%^E,;%3I^)_G2!BT""@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`:.K?7^@IC%3[B_2D#W%H$8];""@`H`*`"@"6
MV_X^$^M)[#1IUF`V/_5K]!0.6['4A!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
MU/N+]*8V*G3\3_.D#%H$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
MT=6^O]!3&*GW%^E('N+0(QZV$%`!0`4`%`$MM_Q\)]:3V&C3K,!L?^K7Z"@<
MMV.I""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!J?<7Z4QL5.GXG^=(&+0(*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!HZM]?Z"F,5/N+]*0/<6@1CUL
M(*`"@`H`*`);;_CX3ZTGL-&G68#8_P#5K]!0.6['4A!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`U/N+]*8V*G3\3_.D#%H$%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`T=6^O\`04QBI]Q?I2![BT",>MA!0`4`%`!0!+;?\?"?6D]A
MHTZS`;'_`*M?H*!RW8ZD(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&I]Q?I3&Q
M4Z?B?YT@8M`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&CJWU_H*8
MQ4^XOTI`]Q:!&/6P@H`*`"@`H`EMO^/A*3V&C1VCW_,UF.X!`!@;O^^C0/F?
M])!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:
M`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_
M`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L
M'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'JW_`'T:`O\`U9!L'^U_WT:`YG_2
M0;!_M?\`?1H#F?\`20;!ZM_WT:`O_5D&P>K?]]&@+_U9!L'JW_?1H"_]60;!
MZM_WT:`O_5D&P>K?]]&@+_U9!L'JW_?1H"_]60;!ZM_WT:`O_5D&P>K?]]&@
M+_U9!L'JW_?1H"_]60;!ZM_WT:`O_5D&P>K?]]&@+_U9!L'JW_?1H"_]60;!
MZM_WT:`O_5D&P>K?]]&@+_U9!L'JW_?1H"_]60;!ZM_WT:`O_5D&P>K?]]&@
M+_U9!L'JW_?1H"_]60;!_M?]]&@.9_TD&P?[7_?1H#F?])!L'JW_`'T:`O\`
MU9&36I`4`%`!0`4`/B?RY`^,X[4!Z%C[<?\`GF/SI<J%[WE]W_!#[<?^>8_.
MCE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\
MZ.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.
MCE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\
MZ.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.
MCE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\
MZ.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.
MCE0>]Y?=_P`$/MQ_YYC\Z.5![WE]W_!#[<?^>8_.CE0>]Y?=_P`$/MQ_YYC\
MZ.5![WE]W_!%^VM@'RQS[TN5![WE]W_!$^W'_GF/SI\J#WO+[O\`@A]N/_/,
M?G1RH/>\ON_X(?;C_P`\Q^='*@][R^[_`((?;C_SS'YT<J#WO+[O^"'VX_\`
M/,?G1RH/>\ON_P""'VX_\\Q^='*@][R^[_@A]N/_`#S'YT<J#WO+[O\`@A]N
M/_/,?G1RH/>\ON_X(?;C_P`\Q^='*@][R^[_`((?;C_SS'YT<J#WO+[O^"'V
MX_\`/,?G1RH/>\ON_P""'VX_\\Q^='*@][R^[_@A]N/_`#S'YT<J#WO+[O\`
M@A]N/_/,?G1RH/>\ON_X(?;C_P`\Q^='*@][R^[_`()4IC"@`H`*`"@`H`D1
MLL%Z+GD>W^>]`T-#,HP&(^AH%<<<LZHQ)P<'^M!76P')!&Y3Q]WGC_/U_.@0
M`!C&#T(_J:`["'YV8[N`,\T!N&U2"0WRCKQS0%AK#'T/2@0E`$A^9$'?''OR
M?\__`*Z!BKR4_P!P_P!:0Q$4@D\=#W'I3$D1T"%&,\C-`#LEE;<<X''M0,"2
M@`!QQD^_^?\`&@-@8E'^4D9&>#ZT!L+(25'S[@.O7K^-`,CH$/0X5L':>.:!
MH4C<R`G.3@M_G_/X8H``Q<D$\8)QV'%`7N,`R0*!#L@R#C*@\#VH'U''.ULO
MO_$G%(8TDH`%)!QDX_S_`)YIBV$?[WX`_I0#&T""@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`DRF,`L/7CK^M`]!JD*V?3I0`BG:P(['-`AP*C)!.<
M'C'^?Y4#T`,`R'^[U_/-`7$!P&'J,?K0(`?D(]2#_.@`)R%'H,?K0`V@!Q;A
M<=0/ZT#'%P2#C&%(_'F@+C5.#GV(_2@2&T`*,9&[./:@!S%2."1CH,?_`%Z!
MZ!E2!N)!''`S_6@`RK,Q;(STQVH`0E0N%).3GD8H`;0(<"I7#$C!R,"@8NX+
MMV\X.>10%PRBDE2QX(P1_P#7H#03[J>[?R__`%_RH`%.&R>G0T"0H*KD@DG&
M.1_]>@>@94@;B01QP,_UH`1CD\>F*!,;0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`O6@!*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
#`/_9
`

#End
