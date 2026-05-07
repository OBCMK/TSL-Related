#Version 7
#BeginDescription
Version 1.1   29.04.2005   th@hsbCAD.de
   - neue Eigenschaft 'Text' ermöglicht die Angabe von freien Texten im Stempel
   - neue Eigenschaft 'auf Gruppenlayer zeichnen' zeichnet den Stempel
     auf dem Bemassungslayer des zugehörigen Elementes. Der Stempel
     ist mit dieser Einstellung nur mit hsblayouts sichtbar. Ist diese Option
     deaktiviert, so kann der Benutzer den Layer des Objektes frei steuern.
   - die Angabe der Brüstungs- und Sturzhöhe bezieht sich nun immer auf
     die Null-Linie des Elements
Version 1.0   28.04.2005   th@hsbCAD.de
   - erzeugt einen Beschriftungsstempel für Öffnungen
   - die Darstellung erfolgt nur in der Planansicht
   - Farbe, Bemassungsstil und Öffnungsanagben sind variabel
   - die Beschreibung wird von der ADT-Beschreibung übernommen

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
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};

	PropDouble dRot(0, 0, T("Rotation"));
	PropString sShowSill(1,sArNY,T("show Sill Height"),1);
	PropString sShowHeader(2,sArNY,T("show Header Height"));	
	PropString sExtraText0(3,"",T("Text") + " 1");	
	PropString sExtraText1(5,"",T("Text") + " 2");
	PropString sDrawOnGroup(4,sArNY,T("draw on group layer"),1);	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		showDialog();
		if (_Opening.length()<=0)
			return;
			
		// declare standards
		Opening op0 = _Opening[0];
		OpeningSF op = (OpeningSF)op0;
		Element el = op.element();	
		if (!el.bIsValid()) return;

		CoordSys cs;
		Vector3d vx,vy,vz;
		Point3d ptOrg;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
			
		PLine plOp = op.plShape(ptOrg);
		Point3d ptOp[] = plOp.vertexPoints(TRUE);
		int nNumPtOp = ptOp.length();
		_Pt0.setToAverage(ptOp);
		_Pt0 = _Pt0 - vy * vy.dotProduct(_Pt0 - ptOrg) + vz * U(200);	
		
		return;		
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Opening op0 = _Opening[0];
	OpeningSF op = (OpeningSF)op0;
	Element el = op.element();	
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// collect opening data
	PLine plOp = op.plShape(ptOrg);
	Point3d ptOp[] = plOp.vertexPoints(TRUE);
	int nNumPtOp = ptOp.length();
	Point3d ptOpMid;
	ptOpMid.setToAverage(ptOp);
	for(int i = 0; i < nNumPtOp; i++)
		ptOp[i].vis(i);
	ptOpMid.vis(2);
	//plOp.vis(4);
	el.plOutlineWall().vis(4);
	setDependencyOnEntity(op);

//

// assigning
	if (sDrawOnGroup == sArNY[1])
		assignToElementGroup(el,true,0,'E');
	
// rotation
	CoordSys csRot;
	csRot.setToRotation(dRot,vy,_Pt0);
	vx.transformBy(csRot);
	vz.transformBy(csRot);
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	if (sDrawOnGroup == sArNY[1])
		dp.elemZone(el,0,'D');
	dp.addViewDirection(vy);
	
	int nOffZ = 3;
	dp.draw(op.description(), _Pt0, vx, vz, 0,nOffZ, _kDevice);
	nOffZ = nOffZ - 3;
	dp.draw(T("H=") + op.width() + " " + T("B=") + op.height(), _Pt0, vx, vz, 0,0, _kDevice);	
	nOffZ = nOffZ - 3;
	if (sShowSill == sArNY[1]){
		dp.draw(T("Sill Height") + ":" + (op.sillHeight() - ptOrg.Z()), _Pt0, vx, vz, 0,nOffZ , _kDevice);
		nOffZ = nOffZ - 3;	
	}
	if (sShowHeader == sArNY[1]){
		dp.draw(T("Header Height") + ":" + (op.headHeight() - ptOrg.Z()), _Pt0, vx, vz, 0,nOffZ , _kDevice);	
		nOffZ = nOffZ - 3;	
	}		
	if (sExtraText0 != ""){
		dp.draw(sExtraText0, _Pt0, vx, vz, 0,nOffZ , _kDevice);	
		nOffZ = nOffZ - 3;	
	}					
	if (sExtraText1 != ""){
		dp.draw(sExtraText1, _Pt0, vx, vz, 0,nOffZ , _kDevice);	
		nOffZ = nOffZ - 3;	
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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#O,?\`
MOM^=.XN5=@\Q_P"^WYT7#E78/,?^^WYT7#E78/,?^^WYT7#E78/,?^^WYT7#
ME78D>60)'AV&5]?<TA[#/.E_YZ/_`-]&@!Z2R%9,R-POK[B@!GG2_P#/1_\`
MOHT`'G2_\]'_`.^C0`>=+_ST?_OHT`'G2_\`/1_^^C0`>=+_`,]'_P"^C0`>
M=+_ST?\`[Z-`!YTO_/1_^^C0`>=+_P`]'_[Z-`!YTO\`ST?_`+Z-`!YTO_/1
M_P#OHT`'G2_\]'_[Z-`!YTO_`#T?_OHT`'G2_P#/1_\`OHT`'G2_\]'_`.^C
M0`>=+_ST?_OHT`'G2_\`/1_^^C0`>=+_`,]'_P"^C0`>=+_ST?\`[Z-`!YTO
M_/1_^^C0`>=+_P`]'_[Z-`!YTO\`ST?_`+Z-`!YTO_/1_P#OHT`'G2_\]'_[
MZ-`!YTO_`#T?_OHT`'G2_P#/1_\`OHT`'G2_\]'_`.^C0`>=+_ST?_OHT`'G
M2_\`/1_^^C0`>=+_`,]'_P"^C0`>=+_ST?\`[Z-`#WED"QXD;E?7W-`#/.E_
MYZ/_`-]&@!XDD,+$NQ^8=_K0)I/<C\Q_[[?G3N'*NP>8_P#?;\Z+ARKL'F/_
M`'V_.BX<J[!YC_WV_.BX<J[#:0PH`*`"@`H`?)]R/_=_J:`&4`/C^Y)_N_U%
M`#*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`?)]R/_=_J:`&4`/'^H;_`'A_(T`,H`*`"@`H`*`"@`H`*`"@
M!\GW(_\`=_J:`&4`21$JLA4D';U'U%`">=+_`,]'_P"^C0`>=+_ST?\`[Z-`
M!YTO_/1_^^C0`>=+_P`]'_[Z-`!YTO\`ST?_`+Z-`!YTO_/1_P#OHT`'G2_\
M]'_[Z-`!YTO_`#T?_OHT`'G2_P#/1_\`OHT`'G2_\]'_`.^C0`>=+_ST?_OH
MT`'G2_\`/1_^^C0`>=+_`,]'_P"^C0`>=+_ST?\`[Z-`!YTO_/1_^^C0`>=+
M_P`]'_[Z-`!YTO\`ST?_`+Z-`!YTO_/1_P#OHT`'G2_\]'_[Z-`!YTO_`#T?
M_OHT`'G2_P#/1_\`OHT`'G2_\]'_`.^C0`>=+_ST?_OHT`'G2_\`/1_^^C0`
M>=+_`,]'_P"^C0`>=+_ST?\`[Z-`!YTO_/1_^^C0`>=+_P`]'_[Z-`!YTO\`
MST?_`+Z-`!YTO_/1_P#OHT`+*2RQEB2=O4_4T`1T`/'^H;_>'\C0`R@`H`*`
M"@`H`*`"@`H`*`'R?<C_`-W^IH`90`^/[DG^[_44`,H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!\GW(_P#=
M_J:`&4`/'^H;_>'\C0`R@`H`*`"@`H`*`"@`H`*`'R?<C_W?ZF@!E`#X_N2?
M[O\`44`,H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!\GW(_]W^IH`90`\?ZAO]X?R-`#*`"@`H`*`"@`H`*`
M"@`H`?)]R/\`W?ZF@!E`#X_N2?[O]10`R@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'R?<C_`-W^IH`90`\?
MZAO]X?R-`#*`"@`H`*`"@`H`*`"@`H`DD^Y%_N_U-`$=`#X_N2?[O]10`R@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4#)Q0`$8.#C\#F@!*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@!\GW(_]W^IH`90!(H_</\`[R_UH`CH`*`"@`H`*`"@
M`H`*`"@!\GW(_P#=_J:`&4`/C^Y)_N_U%`#*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?)]R/\`W?ZF@!E`
M#Q_J&_WA_(T`,H`*`"@`H`*`"@`H`*`"@!\GW(_]W^IH`90`^/[DG^[_`%%`
M#*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`?)]R/_=_J:`&4`/'^H;_>'\C0`R@`H`*`"@!V\^B_]\C_``IW
M%RK^FPWGT7_OD?X47#E7]-AO/HO_`'R/\*+ARK^FPWGT7_OD?X47#E7]-AO/
MHO\`WR/\*+ARK^FQWFM@#Y>.GR#_``I#$\UO1/\`O@?X4`+YSC.-O/\`L#_"
M@!/-;T3_`+X'^%`!YK>B?]\#_"@`\UO1/^^!_A0`>:WHG_?`_P`*`#S6]$_[
MX'^%`!YK>B?]\#_"@`\UO1/^^!_A0`>:WHG_`'P/\*`#S6]$_P"^!_A0`>:W
MHG_?`_PH`/-;T3_O@?X4`'FMZ)_WP/\`"@`\UO1/^^!_A0`>:WHG_?`_PH`/
M-;T3_O@?X4`'FMZ)_P!\#_"@`\UO1/\`O@?X4`'FMZ)_WP/\*`#S6]$_[X'^
M%`!YK>B?]\#_``H`/-;T3_O@?X4`'FMZ)_WP/\*`#S6]$_[X'^%`!YK>B?\`
M?`_PH`/-;T3_`+X'^%`!YK>B?]\#_"@`\UO1/^^!_A0`>:WHG_?`_P`*`#S6
M]$_[X'^%`!YK>B?]\#_"@!?.<XSMX_V!_A0`GFMZ)_WP/\*`#S6QCY<?[H_P
MH$U<3>?1?^^1_A3N'*OZ;#>?1?\`OD?X47#E7]-AO/HO_?(_PHN'*OZ;#>?1
M?^^1_A1<.5?TV-I#"@`H`*`"@`H`*`"@`H`*`%49/X&A`)0`K#!_`4,!*`"@
M`H`*`"@`H`48P<YSVH`2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<GWOP/\J:`-P_N+^O\`
MC1<!Q`,@X[#C\*.H`CL74$Y&>E">H#5^ZWT_J*$`+]UOI_44(!5/R\-M/\Z`
M`C++DCGO0`I/)&\`?W>?\*8#<#Y\<@#C\Q2`7)$8QP<GG\J.@"-RH)Y.2,_E
M0`K,5.%.`/3O1L`I^:5<]\?THZ@-WMZ\>G;\J+@._P"6S?C_`%I]?O`0,6R"
M<C!XI`(.%R.N<9]/_P!=`"[B8SGGD?UHZ`,I`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"J<'\*`$H`4G)STZ4`.#@,&"\
MYIW`:IQGC(/%(!=PP0!C-.X`",889Q[T`(QSCC`'%(!=P/)'-.X"`]>^:0!G
MY0/0T`&?E`]#0`H.<94GL*8`Y^?CC`'X<4/<`R.NWG]/RH`-WSEL=<_K1<!%
M.#^%(!5SR,9'>F@%)&S`&,GC]:.@#*0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"KCDGMV]:`%X;@``]>*>X"`9[@
M?6D`K@!OEZ8%-@`P%R1G)Q0`$`C<!CMB@`X7@@$]>:-@!AT(Z&@!M(!0,Y)Z
M"@!P.0<?+QV/6F`B@8)/.*`#A@<#!':@`&`N2,\\4`!`(R!C'44`-Z4@%)).
M2<F@!*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`#K0`X\#`_$TP&T@'/][\!_*FP!ONJ?P_S^=`!_RS/N:.@`_P![
M\!_*A@!^XOU)HZ`+U&XCG'Y^_P#G_'``@;KGG/6BX"KM&<`]#U[?Y_R*$`G6
M/Z'^?_ZJ.@`G4GT!H0`WW5/X?Y_.@`7[K?3%`#:0!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.5MN>`<^M.X!
MN']T?K_C0`VD`I.30`!L<8!![&@`)S]/2@!0W&"`1[T[@(23UI`&XYS1<`!P
M<B@!2W&``![4[@(#C\:0`6SQ@`>@H``V.,`@]C0`$Y^GI0`E`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`JC+`>
MIH`7</[@_.F`*NYP`"1FA;@(5(."#FD`E`"X//'2@`VMQP>>G%%@%V/_`'6_
M*G9@-I`.&`,GD^E,`."I.,$''%`!P`.,DT`!`P&`QGC%`!PO!`)Z\T;`#`<$
M=#0`'"DJ1G'4T;`(PP>.AYI,!*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`#K0`[>3]X!OK3N`JC$JXZ9&*.H"1_Z
MQ?J*%N`VD!)G#R'Z_P`ZKJP(^M2`[[H([G]*>P"`D`C/!ZT@`#)Q0`$]AT_G
M0``9/M0`$Y^@Z4`*_P!\GUY_.F]P%!VA"?7/\O\`"@!I&"1Z4@%;HH]!38#:
M0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`[?GDJ"?7_`#Q3N`A.3DT@!CNYP,]_>@!=YZ\`^HIW`"Q)8_WJ+@(#
M@YP#]:0"[@?X!^O^-.X"`X!'K2`4-@$;0<T[@!((^Z!^=``&PN-H/YT7`0D'
M^$#Z4@%#<8(!'O3N`A)/6D`N[U`/IG_/\Z=P$)R<FD`E`!0`4`%`!0`4`%`!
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
(`4`%`!0`_]D`
`


#End
