#Version 8
#BeginDescription
/// Version 2.3   th@hsbCAD.de   22.03.2010
/// Bohrungen bei schrägen Anschlüssen korrigiert






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a simpson strongtie Jane-TU hanger
/// </summary>

/// <ExternalURL>
/// http://www.strongtie.eu/media/janetu.pdf
/// </ExternalURL>


/// History
/// Version 2.3   th@hsbCAD.de   22.03.2010
/// Bohrungen bei schrägen Anschlüssen korrigiert
/// Version 2.2   th@hsbCAD.de   08.12.2009
/// Lage Markierung korrigiert
/// Version 2.1   th@hsbCAD.de   23.11.2009
/// Pfostenverbindung ergänzt
/// Version 2.0   th@hsbCAD.de   09.11.2009
/// neue Eigenschaften um Lage des Verbinders anzupassen. HINWEIS: bitte prüfen Sie die Zulässigkeit einer entsprechenden Verschiebung
/// new properties to offset loaction in Y and/or Z direction. NOTE: verify technical allowance of these parameters
/// initial th 27.10.2003


//basics and props
	U(1,"mm");
	double dEps=U(.1);
	String sArNY[] = {T("|No|"),T("|Yes|")};
	
	//Jane Eigenschaftslist
	String sArType[] = {"JANE-TU 12","JANE-TU 16","JANE-TU 20","JANE-TU 24","JANE-TU 28"};
	PropString sType(0,sArType,T("|Type|"),1);	
	
	
	PropString sVisible(1,sArNY,T("|Visible|"),1);//Schlitz nicht durchgehend
	sVisible.setDescription(T("|Determines if the connection is visible.|"));
	String sArEndLap[0];
	sArEndLap = sArNY;
	sArEndLap.append(T("|None|"));
	
	PropString sEndLap(2,sArEndLap,T("|Beam End Lap|"),1);//Art des Stirnblattes
	
	String sArDrillFace[] = { T("|Side|") + " 1",T("|Side|") + " 2"}; //Ausrichtung Stabdübelbohrung
	PropString sDrillFace(3,sArDrillFace,T("|Drill Face|"));
	
	String sArMark[]={T("Marking"),T("Marking and Description"),T("Marking and PosNum"),T("None")};//sMark
	PropString sMark(4,sArMark,T("Marking"));
	sMark.setDescription(T("|Sets a marking at the center of the metalpart.|"));	

	
	PropDouble dGap (0,U(20),T("|Gap|"));
	PropDouble dYOffset(2, U(0), T("|Y-Offset Axis|"));
	PropDouble dZOffset(3, U(0), T("|Z-Offset Axis|"));


	
	PropDouble dTxtH(1, U(20), T("|Text Height|"));	
	PropInt nColor(0,8,T("|Color|"));		
	PropString sDimStyle(5, _DimStyles, T("|Dimstyle|"));
	
	double dA[] = {U(96),U(134),U(174),U(214),U(254)};
	double dB[] = {U(96), U(116), U(156),U(196),U(236)};
	double dC[] = {U(40), U(60), U(60),U(60),U(60)};
	double dDD[] = {U(102.3), U(106.8), U(106.8),U(106.8),U(106.8)};//hier vorgabewerte für stirnseitiger abstand
	double dDMPegs[] = {U(8), U(12), U(12),U(12),U(12)};
	double dSlB[] = {U(6),U(8.5),U(8.5),U(8.5),U(8.5)};
	int nPegs[] = {4,3,4,5,6};
	int nNails[] = {6,18,22,26,30};
	double dPegL = U(90);


// on insert
	if (_bOnInsert)
	{
		PropString sStretchOnInsert(6,sArNY,T("|Stretch on insert|"),0);
		sStretchOnInsert.setDescription(T("|Determines if the male beam needs to be stretched on insert|"));
		showDialog();
		int nStretchOnInsert = sArNY.find(sStretchOnInsert);

		Beam bmMale[0], bmFemale[0];
		PrEntity ssB(T("|Select male beams|"), Beam());
		if (ssB.go())
			bmMale=ssB.beamSet();			
		PrEntity ssFemale(T("|Select female beam(s)|"), Beam());
		if (ssFemale.go())
			bmFemale=ssFemale.beamSet();
		
		// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[2];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		mapTsl.setInt("stretch",nStretchOnInsert);
		
		nArProps.append(nColor);
		dArProps.append(dGap );
		dArProps.append(dTxtH);
		dArProps.append(dYOffset);
		dArProps.append(dZOffset);
		
		sArProps.append(sType);				
		sArProps.append(sVisible);		
		sArProps.append(sEndLap);		
		sArProps.append(sDrillFace);		
		sArProps.append(sMark);		
		sArProps.append(sDimStyle);								

		for (int i=0; i<bmMale.length(); i++)
		{
			bmAr[0] = bmMale[i];	
			Beam bmStretchTo[0];
			bmStretchTo = bmMale[i].filterBeamsTConnection(bmFemale, bmMale[i].solidLength()*2, true); 
			for (int j=0; j<bmStretchTo .length(); j++)
			{
				bmAr[1] = bmStretchTo[j];	
				tslNew.dbCreate(scriptName() , vUcsX,vUcsY,bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace, mapTsl);
			}
		}
		eraseInstance();
		return;
	}		
	
// standards	
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx,vy,vz;
	vx = _Z1;
	vy = vx.crossProduct(-_Z0);	
	vz = vx.crossProduct(vy);

	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	

// ints
	int nEndLap = sArEndLap.find(sEndLap);	
	int nType= sArType.find(sType );	
	int nMark = sArMark.find(sMark);


//flip side if mounting direction unsuitable
	if ( vy.dotProduct(vx) <= 0) sArDrillFace.swap(0,1);
 
	
//define Cut
	Point3d p0,p2;
	if ( nEndLap  ==  2)
			p0=_Pt0 - U(8) * vx;
	else
		p0 = _Pt0;
	Cut ct1(p0,vx);
	
	if (!_bOnDbCreated || (_bOnDbCreated && _Map.getInt("stretch")))
		bm0.addTool(ct1,1);

	Point3d p1 = _Pt0 + 0.5 * bm0.dD(vz) * vz;
	p1.transformBy(vz*dZOffset+vy*dYOffset);		
	//Schlitzblech
	Body bd1 (_Pt0 - U(1.5) * vx , vx,vy,vz, dDD[nType], U(3.5), dB[nType], -1,0,0); 
	//Grundplatte
	Body bd2 (_Pt0, vx,vy,vz, U(3.5), dC[nType], dA[nType], -1,0,0); 
	bd1.addPart(bd2);
	bd1.transformBy(vz*dZOffset+vy*dYOffset);	
	p1.vis(2);

// Slot
	Slot sl1;
	if (sVisible == sArNY[1]) {
		sl1 = Slot(p1, _X0,vy,-vz, (dDD[nType] + U(10))*2+ dGap, U(10), bm0.dD(vz) + dGap/2, 0,0,1); }
	else {
		sl1 = Slot(p1, _X0,vy,-vz, (dDD[nType] + U(10))*2+ dGap, U(10),  0.5 * (dB[nType] + bm0.dD(vz)+dGap), 0,0,1);}
	bm0.addTool(sl1);

//Start EndLap
	Point3d ptHs = _Pt0;
	ptHs.transformBy(vz*dZOffset+vy*dYOffset);	
	if (nEndLap==1) {
		ptHs.transformBy(vz * (0.5 *bm0.dD(vz)+dZOffset));
		House hsEndLap(ptHs,vy,vz,-vx, dC[nType]+dGap, dA[nType] +  bm0.dD(vz) + dGap/2, U(10),0,0,1);
		hsEndLap.setEndType(_kFemaleEnd);
		hsEndLap.setRoundType(_kRelief);
		_Beam0.addTool(hsEndLap);
	}
	else if (nEndLap==0){
		House hsEndLap(ptHs,vy,vz,-vx, dC[nType]+dGap, dA[nType] + dGap/2 , U(10),0,0,1);
		hsEndLap.setEndType(_kFemaleEnd);
		hsEndLap.setRoundType(_kRelief);
		_Beam0.addTool(hsEndLap);
	}
//END  EndLap

	Point3d pdr, ptDrCen;
	double ddH,ddB,dDelta;
	ddH = U(26);
	ddB = U(18.3);
	dDelta = U(40);
	if (nType == 0 ) { ddB = U(15.3); ddH=U(12); dDelta = U(24);}
	Vector3d vySide = vy;
	if (sDrillFace == sArDrillFace[1])
		vySide = -vy;
	ptDrCen=  _Pt0;
		
	ptDrCen.transformBy(vz*dZOffset+bm0.vecD(vySide)*dYOffset);	
	ptDrCen.transformBy( - _X0 * (dDD[nType]+U(3.5)-ddB) + vz * (0.5*dB[nType]-ddH+U(8)));//  -
	pdr = ptDrCen;
	pdr.transformBy(bm0.vecD(vySide) * 0.5 * bm0.dD(vySide));
	pdr.vis(6);
	vySide.vis(pdr,3);
		
// Drills		
	for (int i = 1; i <= nPegs[nType]; i++) {
		Drill dr0 (pdr , pdr - bm0.vecD(vySide)* (bm0.dD(vySide )-U(15)), dDMPegs[nType]/2);
		//dr0.cuttingBody().vis(3);
		bm0.addTool(dr0);
		bd1.addTool(dr0);
		pdr = pdr - vz * dDelta;
	}
	
// Beamcut
	BeamCut bc0 (ptDrCen+ vz * dDelta, _X0,bm0.vecD(vy),vz, dDMPegs[nType], bm0.dD(vy), U(50),0,0,-1);
	bc0.cuttingBody().vis(5);
	bd1.addTool(bc0);

// modeldescription	
	String sModelDescription;
	double dAngle =_X0.angleTo(vx);
	String sAngle;
	sAngle.formatUnit(dAngle,2,0);
	if (abs(dAngle)>dEps) {
		sModelDescription = "JANE-TU/S " + sType.right(2) + " " + sAngle+ "°";
		dxaout("HSBDESC2",T("BMF Nr. 343") + sType.right(2) + ".30");//Bezeichnung	
	}
	else {
		sModelDescription = sType;
		dxaout("HSBDESC2",T("BMF Nr. 343") + sType.right(2));//Bezeichnung
	}
	model(sModelDescription);
	
// compareKey	
	setCompareKey(sModelDescription);
	material(T("Steel, zincated"));

// Hardware
	Hardware( T("|Screw|"), "BMF Nr. 95540.00",T("|Screw|") , U(40), U(5), nNails[nType], T("Steel, zincated"), "Montage");
	if (bm0.dD(vy) >= U(150)) dPegL = U(120);
	Hardware( T("|Peg|"), T("|Peg|"), T("|Peg|"), dPegL, dDMPegs[nType], nPegs[nType], T("Steel, zincated"), "Montage");

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	dp.draw(sModelDescription, _Pt0 + vy * 0.25 * dC[nType], vz, vy,0,0,_kDeviceX);

	dp.draw(bd1);

//sMarking
	Point3d pM = Line(_Pt0,_X0).intersect(_Plf,0);
	pM.transformBy(vz*dZOffset+vy*dYOffset);
	Mark mrk; // default constructor
	
	if (nMark==3)
	{
		return;
	}
	else if (nMark==0)
	    mrk = Mark(pM,pM,-vx);
	else if (nMark==1)
	    mrk = Mark(pM,pM,-vx, sModelDescription);
	else if (nMark==2)
	    mrk = Mark(pM,pM,-vx,0); // 0 is index of _Beam0
	bm1.addTool(mrk);






#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**3(SBC(H`6BDR!2%T'5@/J:`
M'45S^I^+-/TY7P6F*-L/EXX;T_6N4O?B+=R/MM(8HP>,L<F@#TK(]:6O*&\3
M:DW[V>ZD!0C)4X49./YUWWAJ_EU'1TN)F+/O(S0!LT444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`R1UC4N[!549)/05S.J^-+73AB*&
M2?T8<*?Q--^(]Q+;>!-3E@;;(L8((],BN*\0)MM87$@,SK'Y<`ZD$'<?IP/S
MH`U+WQMJ4ZMY&RW7&1L&37):AK%]=R[I+RX8@\YD/^-7;F)8;?DX'3CM6$_R
M.S'H?6@!7O9%T\Q)<_O&N558,]CC<Q_"IQ%&C,GF(1G.1S^59DF7#%0,@]14
M4]RT6GM':I(^H2.$BP/E48/S'\<?G0!T`G=HS"LG^CM@NAZ-@Y&?Q`KU#P&S
M2>%XG<$;I7*Y]*Y/PSX,FU"Y2ZO(VBT]261#P9/0_3O7J$,$=M"L42A4084"
M@"6BCM10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'(?$_
M/_"N]7(ZB+^M5)[5)M)TTD*7:%1N(Z#%6_B=D?#S62.HMSQ6?=ZQ9Z/X4L;V
M_9EMUB168#/)!_PH`Y[7+2>.QEC@MFDG=0L9!P$.1DG\,URU]')"H1@65,`R
M'H3@9_6O6UAMI%1W(\H@&N6\1VS:A]HL;&)=C$>4I`#9`&3]*`.&6![VZ^SV
M43M(Y`6,')/`_*O4O"WP\M["-+G5`L]R,%4Q\J?XFCP#HEAH5@TMU/"=3<GS
MMY&8QT`&>>G/XUU,WB#2;8A7O8LXX"G=_*@#2"!?NC%+WK`D\7Z=G$2S2'V4
M?XU7?Q6S<16GTW-0!T^32E@HR>!ZUP0\9ZA'XEL;&6&(6]RQ7=DY!X]O>M?Q
M?<3Q6T$<+,HD8@[3CCB@#I%E1_N,&^AS3@:\WA::RV_9[B521NVEC@G\ZM1^
M/9+">"+4;?,<CA/,3MDXH`[^BF)(LBJRG*L,@T[-`"T4F12B@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`.1^)O_).];ST^S-61!IUCK.CZ3'?JTL<42N(2V$<
MXQR/QK7^)_/PXUP#_GU;^596C@#2-.W_`'1;J3SB@"MXKU==/M;B42)&(5&Q
M#P7)(`51ZU6\(Q>?KMM>R*PF:+<Z,Q.PE>1^%+KT,37#"1-VWY@">!5OPF<:
MNIP/NG^5`'F%[J,\OQ!UI)&+1^9@@'\*Z>Q6VC3$28..2>:Y%]I^)&LH>AD/
M\S7<Z#/#'+?*4#XA.W/;D4`6;)T."%);/-:\9Z$<5@6-R);A0HVG&&%;L?RX
M%`%;4-.CU#RG\QTE@D\R)QU!K3OM2N;RU@CNPN^,GY@/O4U0N/EZTV2/<OS=
M10!`W'/<#()[5SGB&+SM(N`069%,BGT(&:Z%MYR!TK'U5=UC<KC!\ML#\*`/
M0?!-T][X1L)Y6W,T8YJ?6]<.F;(HD#SN,@'H!5'X>LK>"[#!!VKCBJ/BY6CU
MBVE+85D*@8^E`&IX=\41:VTL#IY-U$<,GK]*Z(=.M>:Z%:QQ^-+><`AV4J<'
M@@#/3\:]*48%`"T444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`')_$O`^'>MY&1]F;
MC\*Y6ZT;4M:\,:;86LD4%O)&K3S%CO50.`N!Q_\`6KJOB4N?AYKG`/\`HKY_
M*LG3'9-,TME!&;9<GK0!C>(#]D#QHVY($Y/<`<9JQX+D6;48G^\#'N4CN,50
M\20R7;S1BX>..3Y9-HY9<YP?R%:'@T)'J,<<8"JB;5`[`#I0!Y:ZY^).LC.,
M2$?K79:+;>4U[DY)MSS^(KCFP/B1K1Y_UQYKN=-8-<7('>W/\Q0!'I,>;^13
M_":Z>/*+[]JYS1N=3GSW//M72%@!@=J`'KNVXSS3VP?D]!6'/K:Q7'E1CS).
MR+UK2M;X748&#'+CE6ZT`+(2%)QC%9]RHD^5URI&"/45IMO\LD_B#VJA<$`Y
MQR.F*`'^&;^;PIFT),UC*V44=4-:GBG68KV.S^S*Q=7RV1TXK-B3]PN3G'<B
MHAYHO-N05VD]?<4`:&D$GQ)8LW4DX_(5Z+7FNG(5\7:<58[`6XSTX%>D@4`+
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`<K\2,?\*]UOG'^BO\`RKE;B_EL/!UM
M<0.&O?)1+>$+N+GD]!]*ZKXD<?#W7#C(^R/_`"K%TID.F:<V`6$"D,5Z4`8^
ML+*W,@"N0&8#L?2IO!A!UH#_`&6_E5/Q1)-):W$5M;^9/(-BG?@1G(RQX]*L
M^!HVCU1(BV]DB*LW]XA>30!YFY<>/]=`Z^;D?F:ZS0C*MQ<ES_RQ./S%<Y$R
M_P#"?:YD=9./S-=3IY'GS@?\\3_,4`3Z6/\`B9SX_&NCZ(<>E<YI!_XF<WT%
M=2JDH*`//K:X-I=:C)%\^HC>4C/)QQBN]TB2RUGP1I^I0,JWL<*&90?F#XPP
M(Z]0:P-1\,"75EU"VE:"4#.[;D&M33UNMLPDB@MUX+M'_P`M.O:@"TTC,,Y[
M?-5)\;@0..]7G($3')"GIFL]8$O(KBXG)6*-]B(IQYAH`O1A7B&#\O\`*H8X
MU-V&4AAM(R#]*S+N2&T4F+?"0.IY!]JDT;4(+F9@I"R`8(!ZT`:VFC'BJQ."
M!O(_'BO2*\\LB/\`A(;#&?\`6X&?PKT(4`+1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`<K\1QGX>:YC_GT?^1KF8-1M],T"TNKC>D$4";W4=*ZCXB_\D_UO./\`
MCTDZ_P"Z:Y&WTN#5],TZ&]>7[/Y*L\*MM5_3./K0!!K#Y_>1ME&&5.,96IO`
MYSK!;OL;^55/$E[;VMO/,SQQB-?W2D_>;H%`J?P&9#J2/*NR1H=S)_=)7.*`
M/-G8#Q[JY/'[X_SKI](E,MQ/A2H\D\GOR*YA5*_$'50PX\YNOUKL["-!/(`.
M/(/'XB@"32?EU68D]`*ZF/YSN[BN6TB,R:E/[8Q75P*0N.AH`EXSRN<5"R(9
M<A-IJ?C)["HF8!,CJ*`(I1\N#V-<YJ5^;'19B!\T,G(^O&:Z)B>#V]*PM7M(
MI(I3("\,JE)T''!ZGVH`[R]T:SUOPR@1$W&'<CJ/:O#K2671_$T:,Y7YBOUK
MT/PMJVH^'M+;3Y9$OK)0?)D!^9!_=/K7$:M827FKQWOEE0)"PSTR:`/1],</
MKFGN/XI,_P`J]%%>;Z/&RZEI.1R'&<_A7I`'6@!:***`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@#FOB!_R(.N?]>4O7_=-<MI4H6QT_"_\NZ].]=5X^4GP'KF#@_8I
M>?\`@)KSF[L;W5/#=E8V82)YHT+W)8CRU&?;.3D4`6M4`8D.-Q0Y7<.AJ;P:
M^[6CD]48\?2J6J@6L&S+.L4>23U..I/YU+X&<3:HDB'AXF*^X(R*`/.I24\?
M:F2>?-/\Z[+2YA-/*%/2`_S%<D]N7\;:DQZ^8P_4UV.C6R6\YSQF,CZ\B@"?
M1P5U*=>F`*ZA&V)GTKG],*#4+MW.WD8K>?#)@'@B@#);6S?WC6%H,RQ\NW85
M=22:**,RKNCE'R2`<&N0C+6NJ7FDR?NY+G<T4PZ#.!S^7ZUU>AWUR_@B+2M2
MM6BO+&-8UDR"KXXR,'T`H`N&(8_#/6J=QAN"O'?Z59@?*1M@#*C\:JWDRH2S
M?*H[T`-%@%421-M]F&15?^S1<W4;74@8*<JJ#`K1M;J*6(".4./3!I+@$,"G
MRMV-`$]K\GB'3ASCS0,>G2O1`,5YS8ESK6E&0_-YO4?45Z..E`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`<]X[X\"ZX?^G*7_`-`-<=IV!IVGYX!MUSBN_P#$
M.FG6-`O]-5]C75N\0;TRI%<Q8^$;UK>WMIY?(2",(64`E\?B:`.,UGS9EF@B
MG93)PZ1@DN/08K9\&^'M9BNUNC:+;6VS:GF-@XQCH.?SKO=.\.:;IF&B@W2?
M\]).36OB@#QG5/"UMI/B&=O-29Y?G;(Y4GFG2Q>7,`!_">!^%;OB0J/%-QG&
M-JY_*LF=2FH'`RNSC]*`,ZTRLMT%BC91C*.1S756CXMDVJ$&!\@-<D&W75R3
M%E21T/-=3:`?88L9''0T`4]2T.TU%UDD'SKT(X(J6&&2.-8Y9I98UX",*N@[
M2"0=M$TH).!B@"$@H,=CP`.@%9D<]M<75S)<*7$)V0H>@/K6JN2,X^E<?J-S
M+IWV^1?OIF0<=!W-`&KK!EM[=93:[!U5U7!J#1]<2_;R)G^<#C/6O1K:"S\0
M>%(20DD<D.05/0XKPJ[#:3XD6)20ID9,_3/^%`'IUC@:YI0':7^M>DUY;I4Y
MEUK122.7&1^->HCO0`M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`A%&*6B@!`H'
M2EHHH`\M\8L4\2W)!Z*A_2JLQ)NHW!P3'_A5OQD`?$=U_NI_*J[;?.B.,D(.
M*`,0LHO+AV,B,IX*_P`/;GUKJ[%BVGPDR!SCKC&:Q-*B"Z]?"0;@5&0W(ZBM
M_8`NQ0%0=`.U`"F4)C<>W2FR.IC!"G)]ZY:.]>^UF:"5FCM(,AF!QS6^EHUO
MI]KJD#E[27&#G/!Z&@"R&Q&=O:L+5HA*?-2(,5X=?[Z]Q6ZVU6?G@\C'2J+#
M,N01CN10!6\.:C+X=MV@M+HR6S`_N91DI]#7)ZQ:RW6HK>2#`W%N/4UVYTZ"
M<>;&6C<=U[FJITN,2*]PYE(Z*>E`$VA@C5=$W``[QV]Z]6%>:68#:_I!7Y0)
M.@Z=:]+'UH`6BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#R_QEQX@
MNC_LI_(50+$SQ<G[G;\*O^+AGQ+=@_=VIG\A5.556ZC('`3C]*`#3MK:O=G_
M`&1_2M?J3@@"L*P##79R#\I3I6X"&4@#F@#B[^.;2]8DBE0MI]V3YA49()P,
MYKHM'GGTKPL=)ENXKJR1-MNV1O`!X'X#`_"M"6!98_G"DCN14`L(4!;RE#GU
M/%`#H,F"+<3C9R&/-4;F:.VR)#M)^ZHZFM,`(J@CH.HK!W[M4F;[Q5MJY[4`
M:UG?P856\R(]O,4J#^=/F&9!PO<_6JFJPWT-HLLT+^3C(;;Q69I6LQ-*;61N
M.2I)Y!]*`-W3_EUO1P-N/-YQ]:]-KS*T'_$\T<[?^6P_G7IU`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110!Y?XN&[Q+=*#U5/Y"J<L6YX5!Y"U9\
M7L5\379!Z!#_`..BJ[./W)!YQ0`W2D/]KS\]$[UL$!&X)S[5DZ2<ZG<$\?(*
MUSC=P,4`)&S<X/YBG.-P4`C@\FH)[U+7_6C"^N*?%-!*`T<@(/IVH`:S;7(_
MG7,ZD9K>XN#!Q*REU]B!V]^*Z&8G!YZ'FLK4(&N!YD7^M3E<]_:@#OM"O+/Q
M)X4A(99`T>UP?X6]Q7B>M1G1O$T8C&4\UHSC\?\`"NRT"9]($CZ>SPLW^L@/
M*G\*P=7T^>[OA=S*%(<L,]\^E`'5::QDU/0W)S^]`.?K7J=>5:/Q>Z(,'/G#
M)_X%7J@H`6BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#ROQAQXEO2
M>@5/_015&,YDAZX(%7/&3$>);WC@*G_H(JCO(:`@=J`+.GC&LS*./DR?TK4F
M(7=C/M61IY8ZY+TP8_ZBMF1B!AAQ[4`<=!/)<ZM=RW3LT%MD>7[@`_UKIK.T
MBNO"EEK]DP&]0\L8/&#_`"KF]4TV\LM9^V62F2)Q^^@/\1__`%5>TF6WTG3[
MFUL+B;R9AS:2#(0DDX!]B30!JJV\$]CS438"A@,8/-2P1A;.,;CN"C=Q56ZN
MU@948%G/W5'4T`7A:130[P-K_P!]>#4']G0;]\K228X`=LXJ:&_6.%4N+>2'
M=T+#BGOC;D'*XSD4`);!4U#2MG&+D#&/]H5Z6*\VM#F[TLXX^TK_`.A5Z2.E
M`"T444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`445&\JQH7=E50"6).,4`>5
M^,\CQ-?<\;$/_CHJ@&`:#)X"YK+\2>)1K'BG59M/C,UA$%B\\#AF`P<>O/%5
M7U(R)$R'&!@_2@#>MWQKS%>GE9_E6X7RR9KGX)8S>17","&BQ@=NE;,;^8%8
M=!UH`N/&K?-G/-1M&5R1M;)ZD<TY&YP:<Y#<C`_"@"$E2I7&`!SBL..=SJDK
M`_.!M4^@K?*@9`(P:Y;58GM[R=H';,R-M('\6.,4`='>6M_;Z<MPP+0R+R#S
M7/:?K8BOEM=S>6Q^[GH:]$\(:I::_P"%XX-P:2)/+EC;JI]<5Y!XJM)-*\2H
MT/*>:5./J:`/0(>+S3L$D?:E//\`O"O2^U>7:6QD73'#;L7*`Y_WA7J`H`6B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`*0G%&136=57)(Q[T`*755))``&23VKQ
MGX@^*[CQ%?-H>C7&W3XFQ=7"?QD?PJ?TK1\<>,I-4FDT+19"L(.+JZ!_\=6N
M>M-&:'3U=(REL&VJ1SENY-`%.WACM;=+>!-L<:\`=SZFH=0LTM561'4'&64M
MC)]A6F(U7C\,FKJ>260L@+#L>E`&1HJ%D)#@A?TKJ[-@L>":HZ=I,]S+--;6
MQ()+,`*T(E&X*4((X(H`B^VB!BCM\V>`.XJW%*D_W#SCH:YRU8C7KV1\&6/*
MQQGN,9_QKI-!N;'Q#X0AU&)PE]`O[].X(XQ^AH`1PP'RG!JE>0-<6A"@"53F
M,^AK14B14;IN7-57&25QQ0!4T]4AE>XMA);WO\2H<;A]*QM;LKB[N5GE&UB^
M<-U)KKH[2*>$%QEQW'!%0?V;!$RNQ>1L\;^U`"Z8-D&FC&"+E,C'N*]/%>;H
M0)[$#C_24X_X%7I`[T`+1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`-;CZ5YGXY\
M637K/HFD2[%'_'S=<@+Z!<=:]!U9S%H]](#@I;R$'TPIKPK3I#)I:S2GY0A:
M5AV&>IH`L6*1:19L8;)KMPA14!4<D?>)/;O6EH<-[_9\6GAE=T5G=B>!QEC]
M*JVT!N4$D+;H<9WKTKH+?P[-KT)BB\Z&+A6D1BF1CID=10!@6*-J<:S6L;NN
M]D`(Z[6*Y^G%==IG@>>XB#W<@ASS@=:ZO1O#UAHME#!;Q+NC7&XGK6O0!5M+
M.&QM5@B``48SMZUAZYX>:>8WUD5$RK\T70/73T8%`'B>LZ-/+?PZA;-Y<L9V
MLC''3L?UJW:00"9I(;.6WN9`6E$9"H2>3Z=\UZ%K>A+=@W-LH6<?>'9_P]:Y
M#:JL4;<C*2#&>WM0`D1V1H&SE1@^]59YC$^U4,DK'A!VJY@`C9TST-9D4C)>
MW3G[[?+SV%`&E;7DL*C[1;,@[,""*L/*)"&#`C'%)/IU_!I:7:+YL3#)'7`K
MEK?7HXM4^S.,))_">QH`Z6/"RV))Y^U+G_OJO2@<@5YA&^9K#!^4W*X_,5Z>
MO2@!:***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@#-\0$CP[J>/^?248_X`:\/TZUU
M2]\,'2--5%-ZFVXD(RZ*">%[#G'4'I7T`5S]*9';Q1,62-5)ZD"@#B/#O@5+
M2UA2]=MB*`(QP3CN:[B*".&,1QKM0=!3\&EH`3%+110`4444`(%`Z5CZQHD=
MZIEC&V<'.1WK9I",T`>:W$)@=HVRKCJ*QM1C?Y_+',J$+]:].U?1DU",LN%G
M`X;U^M<#J>GS19CF1D(;Y7XX:@#I/`VL6^L^'%M&PL\"^7)$>H'K7E'C*Q&F
M>(DDC)(28C\"374VD""Y^T!&@O1U>-MN_P#*LW7;&XNI//NCALY&3DDT`:U@
M^Z/2SD'_`$A<8^HKUE>E>3:7"(H]+4G/^D*3^8KUD>E`"T444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`(?I4-Q:PW49CGB5U(Q
MAAFIZ*`.8OO",,BDVYV_[!KEKW0C8-FYAE(SPQ.Y17J%1R1)*A61593V(H`\
MU@V23V4<(+,)U/`Z#BO3%Z>]4X-)L[6<S0P*KGOZ?2KH&!0`M%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
H`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__V44`
`



#End
