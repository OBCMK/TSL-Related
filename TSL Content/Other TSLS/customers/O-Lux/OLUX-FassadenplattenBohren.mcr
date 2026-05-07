#Version 8
#BeginDescription
/// Version 1.3  th@hsbCAD.de   10.06.2009


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt ein Bohrbild in Platten oder Stäben.
/// </summary>

/// <insertLang=de>
/// Wählen Sie ein oder mehrere Platten und/oder Stäbe und wählen Sie die Parameter aus
/// </insert>

/// <remark Lang=de>
/// Dieses TSL benötigt das TSL 'OLUX-FassadenBohrung' im Company-Suchpfad oder in der Zeichnung.
///</ remark >

/// 

/// History
/// Version 1.3   th@hsbCAD.de   10.06.2009
/// bugfix
/// Version 1.2   th@hsbCAD.de   08.06.2009
/// completly redefined
/// Version 1.1   th@hsbCAD.de   01.10.2008
///    - ergänzt Wandnummer in Info Bauteils
/// 
/// erzeugt Bohrungsverteilung in einem Stab.
/// Bohrungen können über das Kontextmenü in einzelne Bearbeitungen
/// aufgelöst werden.


// basics and props
	int nDebugMaster = 0;
	U(1,"mm");
	double dEps = U(0.01);
	PropDouble dDiam(0,U(8),T("|Diameter|"));

	PropDouble dOffsetBot(1,U(40),T("|Offset|") + " " + T("|Bottom|"));
	PropDouble dOffsetTop(2,U(40),T("|Offset|") + " " + T("|Top|"));
	PropDouble dOffsetSlope(3,U(40),T("|Offset|") + " " + T("|Slope|"));
	PropDouble dOffsetSide(4,U(40),T("|Offset|") + " " + T("|Side|"));

	PropDouble dVerDistr(5,U(400),T("|Vertical|") + " " +T("|Distribution|"));
	PropDouble dHorDistr(6,U(300),T("|Horizontal|") + " " +T("|Distribution|"));	
	PropDouble dMinOffset(7,U(40),T("|Minimal|") + " " +T("|Offset|") );
	dMinOffset.setDescription("\n"+ T("|Sets the minimal distance of a drill to another Drill|"));
	
	double dAllOffsets[] = {dOffsetBot,dOffsetTop,dOffsetSlope,dOffsetSide};				
// bOnInsert
	if(_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		// set properties from catalog
		if (_kExecuteKey!="")
			setPropValuesFromCatalog(_kExecuteKey);
		else
			showDialog();
		
		PrEntity ssE(T("Select Beams or Sheets"), GenBeam());
		//ssE.addAllowedClass(Sheet());
		
		Entity ents[0];
  		if (ssE.go()) 
   			ents = ssE.set();
	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];

		dArProps.append(dDiam);
		dArProps.append(dOffsetBot);
		dArProps.append(dOffsetTop);		
		dArProps.append(dOffsetSlope);
		dArProps.append(dOffsetSide);
		dArProps.append(dVerDistr);
		dArProps.append(dHorDistr);
		dArProps.append(dMinOffset);

	
	
	// clone single for each selected genbeam
		for (int i=0;i<ents.length();i++)
		{
			
			GenBeam gb = (GenBeam)ents[i];
			entAr[0] = ents[i];
			ptAr[0] = gb.ptCen();
			tslNew.dbCreate(scriptName() , vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps);	

		}
		eraseInstance();
		return;		
		
	}
	// end on insert
	
;	
// stop
	if (_Entity.length()< 0 || !_Entity[0].bIsKindOf(GenBeam()))
	{
		eraseInstance();
		return;	
	}	
		
// cast	
	GenBeam gb = (GenBeam)_Entity[0];

// write element # to beam info
	Element el;
	el = gb.element();
	if (el.bIsValid())
		gb.setInformation(el.number());
		
// get drill coordSys
	Vector3d vz = _ZU;
	Vector3d vx = gb.vecD(_XU);
	Vector3d vy = vx.crossProduct(-vz);
	
// override for sheets if sheets.vecZ is not aligned with vz
	if (gb.bIsKindOf(Sheet()))
	{

		vx = _XU;
		vy = _YU;	
		vz = vx.crossProduct(vy);	
	}	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// get outer shadow
	PlaneProfile pp = gb.realBody().shadowProfile(Plane(_Pt0,vz));
	
// modify shape
	// first run will do all bot, vert and sides
	// second run will do potential remaining slopes
	for(int q=0;q<2;q++)
	{
		PLine plOuter(vz);
		PLine plAllRings[]=pp.allRings();
		int bIsOp[]=pp.ringIsOpening();
		for(int r=0;r<plAllRings.length();r++)
			if (!bIsOp[r] && plAllRings[r].area()>plOuter.area())
				plOuter=plAllRings[r];	
	
	// redefine
		pp = PlaneProfile(plOuter);
		//pp.vis(1);		

	// get segments
		Point3d pt[] = plOuter.vertexPoints(false);
		Vector3d vxLs[0];
		Point3d ptMid[0];
		for(int p=0;p<pt.length()-1;p++)
		{
			Vector3d vxThis = pt[p+1]-pt[p];
			vxThis.normalize();
			vxLs.append(vxThis);	
			LineSeg ls(pt[p],pt[p+1]);
			ptMid.append(ls.ptMid());	
		}		
		
		// get all mid edge points
			Point3d ptMidEdge[] = pp.getGripEdgeMidPoints();	
		
	// determine which point is closest to each ptMid
		for (int m=0; m<ptMid.length(); m++)
		{
	
			Vector3d vyLs = vz.crossProduct(vxLs[m]);
			// test dir
			Point3d ptTest = ptMid[m]+vyLs*dEps;
			if (pp.pointInProfile(ptTest)!= _kPointInProfile)
				vyLs*=-1;	
				
		
				
			int nInd = -1;
			double dDistMin = 0;		
			for (int p=0; p<ptMidEdge.length(); p++) {
				Point3d pt = ptMidEdge[p];
				
				double dDist = Vector3d(ptMid[m]-pt).length();
				if (p==0 || dDist<dDistMin)// && vyLs.dotProduct(gb.ptCen()-pt)>0) 
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			
			// detect edge type
			double dMove;

			if(vxLs[nInd].isParallelTo(vy))// side
			{
				if (q==1)continue;
				dMove = dAllOffsets[3];
			}
			else if (vxLs[nInd].isParallelTo(vx) && vy.dotProduct(ptMidEdge[nInd]-gb.ptCen())>0)// top
			{
				if (q==1)continue;
				dMove = dAllOffsets[1];
			}
			else if(vxLs[nInd].isParallelTo(vx) && vy.dotProduct(ptMidEdge[nInd]-gb.ptCen())<0)// bottom
			{
				if (q==1)continue;
				dMove = dAllOffsets[0];
			}
			else// slope
			{
				if (q==0)
				{
					continue;//
				}
				else
				{
					dMove = dAllOffsets[2];	
				}	
			}		
			
			//ptMidEdge[nInd].vis(nInd);
			pp.moveGripEdgeMidPointAt(nInd,(ptMidEdge[nInd]+vyLs*dMove)-ptMidEdge[nInd]);	
		}
	}// next q
	pp.vis(5);
	

// the boundings
	LineSeg ls = pp.extentInDir(vx);

// the outer contour
	PLine plOuter(vz);
	PLine plAllRings[]=pp.allRings();
	int bIsOp[]=pp.ringIsOpening();
	for(int r=0;r<plAllRings.length();r++)
		if (!bIsOp[r] && plAllRings[r].area()>plOuter.area())
			plOuter=plAllRings[r];	
	plOuter.vis(4);
	
// calc distribution
	double dThisHorDistr, dThisVerDistr,dHor, dVer;
	dHor = abs(vx.dotProduct(ls.ptStart()- ls.ptEnd()));
	dVer = abs(vy.dotProduct(ls.ptStart()- ls.ptEnd()));
	if (dHorDistr<= 0 || dVerDistr<= 0 || dHor <= 0 || dVer <= 0)
	{
		eraseInstance();
		return;	
	}
	int nVer, nHor;
	nHor = dHor / dHorDistr+ .99;
	nVer = dVer / dVerDistr+ .99;	
	dThisHorDistr= dHor/nHor;
	dThisVerDistr= dVer /nVer;
	nHor++;
	nVer++;

// determine distr vectors
	Vector3d vxD=vx, vyD=vy;
	if (vx.dotProduct(ls.ptEnd()-ls.ptStart())<0)
		vxD*=-1;
	if (vy.dotProduct(ls.ptEnd()-ls.ptStart())<0)
		vyD*=-1;
		
			
// distribute
	Point3d ptRef = ls.ptStart();
	Point3d ptDr[0];
	
// first collect all points on the outer ring	
	for (int a=0; a<nHor;a++)
	{
		for (int b=0; b<nVer;b++)
		{
			Point3d pt = ptRef+vx*a*dThisHorDistr + vy*b*dThisVerDistr;
			
			if (pp.pointInProfile(pt)== _kPointOnRing)
			{ 
				// first and last horizontal
				if (a==0 || a==nHor-1)
				{
					ptDr.append(pt);
					pt.vis(4);
				}
				// the intersection with the outer pline
				else
				{
					Point3d ptInt[0];
					ptInt = plOuter.intersectPoints(Plane(pt,vxD));
					ptDr.append(ptInt);
					ptInt[0].vis(2);
					ptInt[1].vis(2);
					
				}
			}
		}// next ver
	}// next hor
	
// now collect all points inside ring	
	for (int a=0; a<nHor;a++)
	{
		for (int b=0; b<nVer;b++)
		{
			Point3d pt = ptRef+vx*a*dThisHorDistr + vy*b*dThisVerDistr;
			
			if (pp.pointInProfile(pt)== _kPointInProfile)
			{ 
				// append only if it is not closer than selected to the outer drills
				int bOk = true;
				for (int p=0; p<ptDr.length();p++)
				{
					if (Vector3d(ptDr[p]-pt).length()< dMinOffset)
					{
						bOk = false;
						break;
					}
					
				}
				if (bOk)
				{
					ptDr.append(pt);
					pt.vis(1);
				}
			}
		}// next ver
	}// next hor	
	
// create drills
	String sScript = "OLUX-FassadenBohrung";
	
// declare the tslProps
	TslInst tslNew;
	Vector3d vUcsX = vx;
	Vector3d vUcsY = vy;
	Beam bmAr[0];
	Entity entAr[1];
	Point3d ptAr[1];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];	
	
	entAr[0] = gb;
	dArProps.append(dDiam);
	
	for (int p=0; p<ptDr.length();p++)
	{
		ptAr[0] = ptDr[p];
		//ptDr[p].vis(5);
		tslNew.dbCreate(sScript  , vUcsX,vUcsY,bmAr, entAr, ptAr, 
			nArProps, dArProps, sArProps);		
		
	}
	eraseInstance();

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`8<#`2(``A$!`Q$!_\0`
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
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`XI((FENF:)&/VJ?)*@G_6
MM3_LT'_/&/\`[Y%+']^Y_P"OJ?\`]&M3F;:K-@G`)P!R?8591']F@_YXQ_\`
M?(H^SP?\\8_^^16<?$>G;+-D:20WD8DA1$)8@E5P1Q@Y8#G'0^AP-XAM%,P,
M<X>`2&=-@S$$"EB><$8=2,$Y!XS0&AI?9H/^>,?_`'R*3[-!_P`\8_\`OD5D
M3^);6WEMWF:2""2!Y@'A+&11MP596('WAQ@DDCICFP^N6Z3QV[07`N9)#&L`
M0%@=H;)P<`8/7..H.,&@-#0-O!C_`%,8P#_"/\*E,$`@4"&,9P/N"J\%REU:
M">,,%8'AA@J02"".Q!!!^E2M<VPO(K(W,/VK`?R/,&_;TSMSG&1UQBD)J^PM
M_%$MFV(D!)'10.X_PHI;\DQ-VV@'\R!12).NHHHI#"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHK.U#6+#2VA6]N5C>7/EI@LS`8R0H!.!E03C`W#U
M%`&C17!:WXQNKEGL]$CEMH^-VH2JN<<']TC`Y.<@EP`,`@,#D82ZCJ'VEU_M
M&^P$4@&Z<XR3GO["L95XQ\S6-*3/6J*\YTOQ?J^GS+#?QQW]B6VB5,I<0KD]
M<DK*!D<_(0JD_.QKL;+Q#I-_=BTM[V,W#`LL3@HS@=2H8`MCC.,XR,XS5QJ1
MELR)0E'<U:***LD****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#CX
M5RUR<X_TJ?M_TU:I?+]_TIL'WKC_`*^I_P#T:U/D5FC94;8Q!`8`':<<'!ZX
MJPN<O_PA4(-\?/CD\Z4201SVXDBA`9G*%21N4LS$\CJ,8P*MV'AQK&*01S6D
M,C)*H^RV2PHI<(`0N3G&S/).<]0`!7):_I>K^'OL<UEXJU2]UFXG5(;220&.
M7^\3'D@*`,D]!^.:U=46_P#$GC*XT5-6O--M;&U24M9.4>1V/<^@'0>O-`B4
M^`Q++YDUW;QGRGC*V5F(5+-L(?:68;@4R3T(P,#'.M!H$XU&WO[N]CEN8I&9
MC'`45@4V``%CC')SDY)/3C'GTGB'7[6/_A&5U1VN&U<6"Z@RYE$9P`>O7)!S
MG.,C/0C6%QK/A+Q;#H\.I7>KQ7ME+-$EZQ=EE1&8`'.<$J!@>OJ,T6`[5[>?
M3]+D6V1;F8,SJC-Y88LY;!.#C`)YP<X]ZXLW>L_\+0CE_L>`78T[:+?[8-NW
M<?FW[>N>V/QKDY_$_E:3_:8\7ZJ->#;I-.D1C"&W<KM(V@`#U/T!X'KEEI=M
M=:Q!XA97%X]FL>`WR@$9(QC.<GKFLJD'*UF=>&KPIJ7-&]TUU_S+*R7,VFR2
M75ND$YP&B67S`I!Z;L#/&#T[T5/<<Z?(<$;B#@_4451RNS9UU%%%`!1110`4
M444`%%%%`!1110`4444`%%%<_J?BW3M-NY+0>9=W,0!FAMBA:+(RH;<P`)!R
M!UQCU&4VEJQI-Z(Z"L;7?$5GX?@C:>.:XN)21#:VX4RR`8W$;B`%7(RS$#D#
M.64'C+[Q%K&HFX4W;V=M(65(K=0CB,Y&&?)(?!Y9"N.,'C<<J."&)F:.)$9L
M;BJ@%L=,D=<5SSQ"7PFL:+>YOW_C#5;Z!DLD73%<<.P6691UZ'**P[C#CK@G
MBN=@LX;>225`[SRX\V>5VDEDP,#>[$LV`<#).!@#`&*GHKFG4E+=G1&$8[%2
M]@N9S;&VN?(\N=7D^7/F(,ADP?7/7MC(YP:F7_C[D_ZYK_-JEJ)?^/N3_KFO
M\VJ"RG;6=_%K-S<R7Q>RD7Y+;;G#84;LD94`*1@$@Y)P#G-R>WBN$"2KG:P=
M2#@HP.0RL""K#J&!!&`00:EHHNP>NYK:;XGU;3;:.W=H[Z*(;5,[,)2O8-)D
MY(X`)4D@<DDECTNC^,-+U:Y6Q:3[)J)R!:W'RM(1DGRB>)0`-QVDE01N"GBN
M$ILD:2H4D173@E6`(.#D<'W%;PQ$EOJ8RHQ>VAZ_17EMGK6KZ5$J6=V9HHSE
M+6YP4(R25#X+J#D@')"\84@;3TUIX\TDQ(-7ECTB4J"6NYE6%F&,A)"0#UX#
M!6(!(7@XZH58RV.>5.4=SK****T("BBB@`HHHH`****`"BBB@`HHHH`****`
M.5M@#]HX'_'U/_Z-:EN8Y7M)EMG6.=D81NP!"L0<$CN`<'%%L.+C_KZG_P#1
MK5/M-.Y-F>;V'@?Q38:M-JO]NV-Q?R+M-Q<6[.RKZ*"<*/8`>G2MN_\`#.K?
MVI%K&DZG!:ZE);+;WADAWQRXP0RCJ""#^&.F#GK,&J=]JVGZ8H:]O(8`>@=N
M?P'6BX:G''X;&72B9=5D.M->?;Q?+&`%EXX"_P!WCUSGGIQ6AI/A2_\`^$BC
MU[7M2CO+VWB,-ND$0C1%(.21W)W$=NO?C%L^._#0./[40XXXB<@?CMJ_8>(M
M'U,XL]1@E;.-H;!_(X-/46IR^H^"]4UJ:1-8U6V^PO(&:*TM%1Y!G(#.>0!@
M=,YQVXKMHD6(.B`*J*%4<\`#@4Z92$'.`2/QYH'28]\D<_2D4BMJ'R:4^/1>
MOU%%.U(;K4KCK_B**`.MHHHI#"BBB@`HHHH`****`"BJM[>6]A:2W5U*L4$2
MEG=CP!_C[=37,7'CN(J#I^G339P0UPWD*P/MAF!QSAE!'0X.0)E)1W8U%O8[
M&N1U'QY80HHTJ"75FD4[9+9T6!3T4M(QY4G/*!R`#QT!X^YDN]4E:;5[@7DK
M#&SRPL,8ZX1,G`R2222QX!)`4!:YYXG^4WC0_F':GK-_<VGF:QJ(,$?S/%#'
MY<);D`[02QZ\*S,,X.,@$5+":TGLTDL2GV<[@NQ=HR"01C`Q@@@^^:GDBCFB
M:*5%>-AAD<`@CT(/!%)%#%;Q+%#$D<:CY410H`]@.!7-*3EN="C&*T'T445(
MPHHHH`*B7_C[D_ZYK_-JEJ)?^/N3_KFO\VH`EHHHH`****`"FRR1P1/+*ZQQ
MHI9G<@!0!DDD\``#.:=2,BNK(ZAE((*D9!!Z@CTH$)I&I7%I#Y^C:A-%;R`8
MB)+P\9`PC9"#))(3:2>I)P1UFD>-]ZF#6[7[-,H^6XM@TD4N.,[0"R-G)VG<
M`,8=CG')10Q6\2Q0Q)'$HPJ(H4`>P'`I]:PK2B1.E"3T/4[*^L]3LX[RPNX+
MJVDSLF@D#HV"0<,#@X((^HJU7CZ_:+:X%U87<]G<@YWQ,=KG&/G0_+(,<#<"
M0"2I!P1U.G^.)HH575K+>ZCYIK+E3CJ=C'*CV!8UU0KQEOH<\J4D=O16?I6L
M6&MV9N].N5FB5BC@`JR,`"592`RL`0<$`\CCD5H5L9!1110`4444`%%%%`!1
M110!R]KTN/\`KZG_`/1K5/4%KTN/^OJ?_P!&M4]`'EOC[Q=<27KZ1I\K1PPD
M":1&(+M_=R#P!W]3]*Y*ST#6-6!:UL+B52,F0J0K?0G`/X&GQ>2_BT&\*B`W
MI,I8X4+O.<GTQU]J]D_X2KP^B@?VM9@`8`$H`'M5[;$;GE"_#[Q'@?Z`H![&
M120/SJA?>$M?L@7FTRX**,YC`<#W)&?>O9?^$L\/\_\`$WM#C_IH.:#XM\/C
M_F,6?M^]'-',QV1Y=X4\97NCSQVE]*\U@SA")"2T1SC()Y`'<5[&"&B8C!#/
MV[C(%>$>*WM[GQ-J4]I(DD$DI97CP5;(!)!Z=<U[AIY/]F6F3G<JY/X9_I1(
M(]A][S%*?15_4_\`UJ*2]S]CG/?(`_,?_7HJ2CK:***0!1110`45D:EXATW2
M9?(N9R;C8'$$:EWP20"0/N@D$`M@<'G@XX_5_%FKZD[V]AMTRRZ>=D/<R#CI
M_#%R",_.2#D%",B)5(QW9482EL=Y?ZA:Z78RWM[,(K>(#<Q!/)(```Y9B2`%
M&220`"2*XJ[\;W]Y=J=,MA:V*YW/=Q?OI_0HH;]VN,'YP6.2"J$`GGUB1,87
M)'1F.23ZDGDGKDGDYJO;O?G4;U+B*);12GV5T/S,"OS;N3R&Z<#C'6N:6(;^
M'0Z(T$M66;Q7U&^-Y?7%Q<R;@ZI+,S11L!@,D>=BL!D;E4'!.2222ZBBN=R;
MW-DDM@HHHI#"BBB@`HHHH`****`"HE_X^Y/^N:_S:I:B7_C[D_ZYK_-J`):*
M**`"BBB@`HHHH`****`"BBB@!L*&VU&/4;5C;WR+L%Q&`&*'JC9!#*3SM((!
MP0`0"-V'QKJEE.K7%J+^U(.](=J3@]BNXA&&>H)7')!)^4XE9NKS:M`(&TJV
MAN/G_>I(<';Z`[AC/(SAL<<&M(5)1V9#I*>AZ]I.LV&N67VK3[@31ABC@JR,
MC#!*LK`,IP0<$`X(/0BM&O'VB1B25PV,!@2&`]B.1]0:T]'\0ZMI%PHN;RYU
M.PV[##*$,T8`.TH_RENV[S"Q(P=V00W3#$1>CT.>5%K8]-HK`M/%^BW#Q0R7
M0M)Y7$<<5T/+WN3A55C\K,>P4D_D<;];IIZHR::W"BBBF(****`.7MN!<?\`
M7U/_`.C6J<YP<=>U0V__`"W_`.OF?_T:U2Y`!)(`'4GM0!Y#<_#WQ#+=S2+#
M!B21F'[T#@DG-0GX<^(>!Y$'4X_?#`]S7?ZAX\T+3RRBX:XD4D%8%S@CW.!^
MM85U\4H54_9-,D8]C+(%!_``_P`ZN\B+(YL?#GQ$.?(@]<"8<U'/X!UNW4O<
M"SC7^])<*H_#-2WWC_7KTD).EHG0+"N"?Q.3GZ8K`D-WJ=[&LLTEQ<2L$4.Q
M)))P!D^Y%-7%H,NK+[$VQKFWE89'[F3>`!WR!@_G7O6G8.G60//R`]?05YI!
M\,]6>`O//:P<$E2Q8C\`,?K7I]K$;>V@A8@F-""?7&`3BDV5%$6H_P#()D_V
ML'TZL#13[X%;,H`1@`_D0/ZT5(SK:*Q/$^M2>'M`EU&*U6ZE26&)8FE,88R2
MI&,MM8@#?GH>E<#/JNNZO:Q+K-[&K*0S0Z=O@B)QR&)8LXY(()"D8RN1FLIU
M(PW-(0<MCM]8\8:7I%RUDLAN]1&`;6W^9HR<$>:1Q$"#N&[!8`[0QXKF-3\3
MZMJMN;>,KIL3</\`9I"\C#N!)@;00<94;AU#`],E(TC4*BJJ@DX4`#).3P/<
MDTZN6>(D]M#HC1BM]2&WM8+176&,+YCF21N2TCG&69CDLQP,L223R2:FHHK!
MNYL%%%4[62^;4;Y+B%$M$9!:NN,N"N6)Y/1N!P.!WZT`7****`"BBB@`HJ"]
M:YCLIFLXUDN0I\M6.`6[=QD=\9&>F1U$.E27\NFQOJD,<5YE@Z1_=`#$*1AF
MQE0#C)Y)HL%M+EVBBB@`HHHH`*B7_C[D_P"N:_S:H;Z2]C:U^Q0I(&G59]YQ
MMB.<L.1R./7Z=Q,O_'W)_P!<U_FU`$M%9UK-JC:O<Q7-M$M@`#!,I&XD=01N
M.<YSG"XQCG/&C0#5@HHHH`***CG>1+>1H8Q)*%)2,MM#,!P"<'`)P,X.*`)*
M*JZ:]Y)I\3:A&D=T<^8J=!R<8&YNV.YJU0#5G9A1110`445FZO/JL"P'2K2.
MX;?F42,%`4=@21@GUP<8Z'-`TKNQI4444"&RQQS1/%*BR1NI5D<`A@1@@@\$
M$<8K0TK7=8TC*"^DO[?`VPWIW,@!/"R@;CG/)<N>F.A!HT549RCLR904MSM-
M-\;Z9=7<=E>;["\D<)&LH)BE)P%"RXVY).`I(8D'`(P3U->0LBNK(ZAE((*D
M9!!Z@CTJ>RO]1TOS/[.OGB5N1#*/,A##IA2<J#W"E<Y)SDYKIAB5]HPE0_E/
M5Z*RO#^H3ZGH=M=W2QK.VY9/*!VEE8J2`<D`[<XR<9QDXR=6NE.^J.?8YFV1
MB)R!_P`O,_?_`*:M4SQ.5(QS@]Z2S^Y-_P!?,_\`Z-:K-,#Y]U71]1L+J1KR
MRGA0N3N925/)(Y'%5[*ZM()"UY8F['9?.,8`],@9KZ(9%D4JZJRGJ&&0?PK$
MO_!N@:BVZ;3HE?GYHB4)^N",U?,3RG$:)XK\*V8`;1?L;CC>%$OZGG]*Y/3Y
M$;Q-:R*<1F]5@6XX+@C/X5Z-=_"[3'!-G=7$#=@Y#C^0/ZUS&H_#K6;1B;>.
M.Z0<[HVPQ_`_TS0FA69ZNZDQ$\%2#R#Q4:\C'/0\'W->-1WVNZ%^Y,UY:[>-
MCYVCZ`\'\*]?LG,MG"[$L7C4DXQUZ]/K2:L4G<??8^RSDXP@5?U%%-U'YM-F
MZ@R,,D>Q'^%%2%QOQ'_Y$R3_`*_;'_TKAKCZ[#XC_P#(F2?]?MC_`.E<-<?7
M'B=T=6'V84445S'0%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!42_P#'
MW)_US7^;5+42_P#'W)_US7^;4`2T444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110!Z!X/_`.18MO\`?E_]&M6[6%X/_P"18MO]^7_T:U;M>E#X
M4<$OB9S]G]R;_KYG_P#1K5)/*+>WEF8<1J6(]@,U':?<F_Z^9_\`T:U23Q">
MWEA)P)%*D^@(Q_6K)/(-+US7M4\4QFUOYHY;J3!4G<BJ,G&T\8`!KV)00H!.
M2``3C&3ZUXA`;OPQXA5VCQ/:R'*MP''(/X$$X/->K:;XJTC4H@R7<<+D<QS,
M$(/<<\'ZBJDB8LVJ*K?VE8XS]MM_7B5?\:JW7B'2+-&:6_@.!G:CAB?H!FI*
M/,/%\E_#XFGBFN99!#)OA,AR%4@$`#I@9QTYQ7I>F2B?3K64*%5XT;:.``03
M@>@YKRW6;YM9UNXO%1AYK!8DQDX```_0<#N:]2TN$V^GVT#$`QQA2#V(4`\?
MC5O8E;DM^I^P%3CA0>G<L/\`Z]%+J>1IUR>F2H7&!P"/_KT5(R/XC_\`(F2?
M]?MC_P"E<-<?78?$?_D3)/\`K]L?_2N&N/KBQ.Z.K#[,****YCH"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`J)?^/N3_KFO\VJ6HE_X^Y/^N:_S:@"6
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/0/!__(L6W^_+
M_P"C6K=K"\'_`/(L6W^_+_Z-:MVO2A\*."7Q,Y^T^Y-_U\S_`/HUJL5#9)F.
M8Y_Y>9^W_35JL^7[_I5D71@^(O#EMK]JJN1'<1_ZN4#)'J".X-<!=^!]:M'P
MD"W$?9XV'/U!(->N^7[_`*5P?CC7'CF72[:1D"@-,RD@G/1<CGW/KQ5*XG8X
MB:PGM&V7$11^.#CG\J?;:=+<,H1X$R<`RS*F.>N"<UH:?X=U/48O.MK1WBSC
M<2%!/H,D9`JV_@[6U7=]BW''9U)'T&:HDZOPSX6M=,1+R1TN;HCAU.43/]WU
M/O\`E6Q!Q(^1C$A!YSW_`,!^E>;:;JE_H%YM!=51L26[DXXZC'8^]>C6LRW`
M\Y"=DA#KD<D$9'\Q4M%(6_'_`!+VS@;0,CKR2**74ANT^<+U<@C&>@(&?T_6
MBD/0B^(__(F2?]?MC_Z5PUQ]=A\1_P#D3)/^OVQ_]*X:X^N+$[HZL/LPHHHK
MF.@****`"BBB@`HHHH`****`"BBB@`HHHH`****`"HE_X^Y/^N:_S:I:B7_C
M[D_ZYK_-J`):***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`]
M`\'_`/(L6W^_+_Z-:MVL+P?_`,BQ;?[\O_HUJW:]*'PHX)?$S$L03#+_`-?,
M_P#Z-:DU*\33=/ENY$9TB`)5<9()`XS]:?8?ZF7_`*^9_P#T:U+?V:WUA/:.
M2JRH4W`9QD<''MUK0BQRR_$"P)Q]CN1Z?=Z?G7)>(KVUU74S>VRR)O4!E<`'
M(&,@@GM76#X>VW&Z_F/KA!S^M9.MZ#I^AM;K+<W$IE)R$505`QSS[G%5="L7
M-'\9P66EP6L]I(6A4)NC(P0.AP<<^M7CX\LN/]$N"?JO'ZU2L?">FW]B;R'4
M)Q"`<EXP,8Z]>PKEKI;5)W6T:1XE.`\@`+>^!THT"P_5KI-4U>>["&-96!`;
MD@``9./89KT/38UCB6.-MZQJH5AQD!1@_I^M>?V$-C-,L-Y++`'(`D4!@">F
M1UQ^->B640ADDAP"J87<.X``S[=/UI,:':BI73I=N#C:JY'H1FBI-0_=V$C?
MW,#KWR,T4@*WQ'_Y$R3_`*_;'_TKAKS^^UBWT^\M+659&DNG"1[%!`)(&3SG
M&2,X!P.3QS7H'Q'_`.1,D_Z_;'_TKAKCZXL3NCKPUK.X4445S&X4444`%5+7
M4(;N[N;>-9`]L0'+IM!)S@C/)'!YQ@C!&00:MT4`%%%%`!1110!!>7<=C:27
M,N?+C&6QZ4S3K^+4[".\@5UCDS@.,'@D'H2.H.""01@CK5JB@>EO,****!!1
M110!5O;^&Q^S^:KGSYE@78,X9LX)]!QUJ5?^/N3_`*YK_-JEJ)?^/N3_`*YK
M_-J`94@UBWN-7GTQ%D$\*EF)4;<#;W!X^]P"!G!(X&:T***!NW0****!!4<\
MR6UO)/*2(XU+L0I8@`9.``23@=`":DHH`KV-[%J%E'=0AA'(#MW8S@$CL2.U
M6***!NU]`HHHH$%9VKZU:Z-%')<K*RR$J/+4,<@9Z9&2>P&2?2M&B@:M?4**
M**!!1110`552_A?49+%5E$L:!V)C(7!Z<D8/X<<$9R"!:HH#0]`\'_\`(L6W
M^_+_`.C6K=K"\'_\BQ;?[\O_`*-:MVO2A\*."7Q,QK#_`%,O_7S/_P"C6JS5
M:P_U,O\`U\S_`/HUJLU9(5YUXSWOKK*PR!&H49P`.>?SS^5>BU@>)]&34+=)
MUEAAFCXW2'`8>A/UZ?C30&=J.KV4'A>"ST^0%Y4$80<E1CYB?3_Z]8_AS1(=
M5O76X#>3&NYL'!8DX`SZ=?RJJMB_F,@E@!X!;S1@?C76Z%-IFE6>Q[Z!IW.7
M92<#T`..@%`CG/$>EVVFZCY-H&6)HPS*6)"\D=>O:NFT5FDMT8YWLBDY/7@9
M_P`^]<QJQ>[U=Y#+$PD;Y9`V5`X`SZ8%==IJK&%$;`QX.,=<#&/PX%`$^I#;
MITN>B!>_<D9HIVI$?V;*>"`0`,=3D9/\Z*`*GQ'_`.1,D_Z_;'_TKAKCZ[#X
MC_\`(F2?]?MC_P"E<-<?7%B=T=6'V84445S'0%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!42_\`'W)_US7^;5+42_\`'W)_US7^;4`2T444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110!Z!X/_P"18MO]^7_T:U;M87@_
M_D6+;_?E_P#1K5NUZ4/A1P2^)F+8?ZF7_KYG_P#1K5:JM8#]S+_U\S_^C6I;
MZX-I92SJF\H,[<XR,\_IS6EB2Q7$^*999-4,3%A'&HVKV.1R0/ZU>7Q<^2/L
M8ZXR'_\`K5EZQJ(U1HW^S"-XP06W9R.P/XT6$V%KX9O;FW29?*5'&1N/.#TX
MJ9O"=^1]^'Z;C^M.TOQ!/8V@MVA$H4Y4DX('I_/\ZN'Q;(H!^Q+_`-_.OZ4"
MT,]_"U]'&SL\("@DD,<GCZ5T%@C)'$O!(`&1ZX./Y9K+G\3R3V[I]E"Y&"0V
M:UK9M\:.J$$[21V&<YS^>*!HEU+:-/E)'R`*%!.,\CFBH]3`^PR>80TG'R@]
M!D44("O\1_\`D3)/^OVQ_P#2N&N/KL/B/_R)DG_7[8_^E<-<?7%B=T=6'V84
M445S'0%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!42_\?<G_`%S7^;5+
M42_\?<G_`%S7^;4`2T444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110!Z!X/_Y%BV_WY?\`T:U;M87@_P#Y%BV_WY?_`$:U;M>E#X4<$OB9CV'^
MIE_Z^9__`$:U331+-!)"X)1U*G'7!&#45A_J)?\`KYG_`/1K5;K9"Y3#'AC3
MEP,2\=]__P!:G'PUIQ`&V3`_VS6U3&8`X`)/H*0N5&./#.G?W9,>F^F_\([I
MS-PDI(XR'X%;#C(&]@H],]>:.1'E<(@&<D<X^E`6.9GT>RBN3&@8A%RPW$D$
M^E:L:,B*JG8JA<9ZD@D`?05"@\R5Y0I;<2=Y[CH,U8^7/S-E@F0!_",^W4TA
M$=^573)1$"W(W.>YR**?J@8Z6^`$3"X7'/4=:*`*?Q'_`.1,D_Z_;'_TKAKC
MZ[#XC_\`(F2?]?MC_P"E<-<4]S!%/%!)/&DTV?+C9P&?`R=H)R<#DXZ"N+$[
MHZJ&S):***YCH"BBB@`HHJ..X@DFEACFC>6(CS$5@60D9&0.1D<C/44`2444
M4`%%%%`!1399(X(GEE=8XT4LSN0`H`R22>``!G-,M[F"\MUGM9XYH6SMDB<,
MK8)!P02#@@CZBBPB6BBB@84444`%1+_Q]R?]<U_FU+)/#"8Q+*D9D8(F]@-S
M$$@#/4X!.!SP:1?^/N3_`*YK_-J!$M%11W5O-/+#%/$\L)`DC1P6C)&1N`.1
MD`XSUQ4M`PHHHH`****`"BHX+B"Z@6>WFCFB8?+)&P96&<<$<'D&I*`"BBB@
M`HHJ*:Y@MO+\^>.+S'$:>8X7>QZ*,GDG!P!R<4`2T444`%%%%`!1148GA^T&
MW$J&8*',88;MI)`..N"01GID&@#T3P?_`,BQ;?[\O_HUJW:PO!__`"+%M_OR
M_P#HUJW:]*'PHX)?$S(L/]1+_P!?,_\`Z-:K3,%&2?\`Z]4[`L890HX^TSY/
MI^]:K'&["@LP[GH*TN%Q<DJ2?D'KGG_ZU(F"/D&!GDD=:4\=26(Z**#R/G(`
M[`=Z8"<!N`7;U)X%5-2E*1",L-\AP`#@`?S]*N#.WIL7]:RF/GW+2JH9%)`)
M)'`')H$QT$;!54XCP1@=<#/4G\*E7:"`B$Y3N2"Q]3W_``H5%0H&)8LP(7MP
M.I'IFI%#,<X"IL(+'J1[#H!2$0ZJ/]"EW-O;CV4<CM12:AM&F2X!&=O(Y/4=
M:*`*?Q'_`.1,D_Z_;'_TKAKAKG3K2\FAEN(%D>%@\9)(VD$$'@\X(R,]Q7<_
M$?\`Y$R3_K]L?_2N&N/KBQ.Z.K#MI.P4445S&X4444`%0Q6D$-Q//'&JRSE3
M*PZN0``3]``/PJ:B@`HHHH`****`(YX([B%H9D#1L,,#_G]:;:6D%C;+;VT8
MCB4DA02>222>?4DG\:FHH#6U@HHHH`****`(I[6"Z,1GB5_)D$L>[^%AG!'N
M,FA?^/N3_KFO\VJ6HE_X^Y/^N:_S:@!D=A:PWDEVD""XD&UI.IQW`)Z`X!(&
M,X&>@JQ110#;>X4444`%-ECCFB>*5%DC=2K(X!#`C!!!X((XQ3J*`(K>VBM(
M$@@0)&N=J@DXR<GD\]2:EHHH!N^K"BBB@`JM>:=:7X1;NW294)PK].>H(Z$'
M'(.0:LT4`FUL%%%%`!1110`5`MG;QW;W:0HL[C:[@8)'`Y]3@`9ZX`'0"IZ*
M`/0/!_\`R+%M_OR_^C6K=K"\'_\`(L6W^_+_`.C6K=KTH?"C@E\3,:QXAE+-
M@?:9^/7]ZU6><9.$7'(Z?_JJM8']U)A23]IGY[#]ZU6<;3GECZ=A_A6@@4`C
MY`%!Y)(ZT'&<*-S>I[4N.<L<\?='3_Z]0W$X@A+L"N.`!U)_I3&5M0F90L`?
M#L"2>G'I^)ID,;;%!PB\#'IGN?P`J*#?(2P)=G.26SQ[#V'-6HRJX+L#@$D'
MD#TP/7%(D4,-R"-"W!()X)YQDGOUIQ"@H)&W-L(P#P.GIUH0,5P<QA4'`^\?
M\*<I563Y<?(?E49)Z=:`*NH,6TIPB;CA>IQW%%+?>8=*<R8C&%P%Z]1U-%`%
M+XC_`/(F2?\`7[8_^E<-<?78?$?_`)$R3_K]L?\`TKAKCZXL3NCIP^S"BBBN
M8Z`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*B7_`(^Y/^N:_P`VJ6HE
M_P"/N3_KFO\`-J`):***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`]`\'_P#(L6W^_+_Z-:MVL+P?_P`BQ;?[\O\`Z-:MVO2A\*."7Q,QK'/D
MR@D*/M,^`.I_>M5H9`PH"CZ8_2J^G8\F7`);[3/UZ#]ZU3RRQPH9)GX'9<GF
MM!=!))4AC+D@`?Q'I669&N)R\FX[<[`!P!ZX[=*6XN#=L'<[(!R%;@D^IK&U
M'QCX?T@A);]"<X*)EVP.><`XR<?E2E*,=V:4Z-2L^6G%OT1T.QF7+D@X(`!`
MY..I_H*>V45EC48.$#MC'I@"O,M6^+UE:J#IMC)<2G)+W'R*IZ<`$D_I7GNH
M^-==\03R7>H7SQV<>2L,1*H".^!UX]37//%0BKK4]3#9'B:LU&I[J??HN]O\
M['T>VU#)O<9P!D]2<=A^-28*LHC4+\IRS#!QD5P?P^\=V.O:1!92L3J80C?(
M>)0..I_B`QD'T)%=[M9Y\L2=J],<#IWK>$U-71YV(PT\/4Y)_+LUW7DRG>QJ
MNER'<9&X^8_[PHI-19%TR4&15;(X`S_$/_KT51S%/XC_`/(F2?\`7[8_^E<-
M<?78?$?_`)$R3_K]L?\`TKAKCZXL3NCJP^S"BBBN8Z`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`*B7_`(^Y/^N:_P`VJ6HE_P"/N3_KFO\`-J`):***
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`]`\'_P#(L6W^_+_Z
M-:MVL+P?_P`BQ;?[\O\`Z-:MVO2A\*."7Q,Q;>X2VLY7D<(IN9\`=2?-:JC2
M2WDBL5,:+T7J#[FJL*"6:X+'S"MS/M'.%`E;K5\*`OSOD8SM'8=R3ZUH2>=_
M%</!HUC=I<2+&9_*E520KA@<$CT!7`]C7E+8`QZ<U[=\3]-;4?A[J2I&`T06
M=<#D!6!)S]":^>[+46FMF1Q^\CPI]QV->=BZ5Y<R/L.'L=&-%T)=]/U7Z_>2
M7<C.ZQH,LW`J'47\F!-/4YZ-(WJ>N/\`/M4L++&9+J3DQ\(/5C2SS*+>"X-M
M$\DN=S-VQ6,=)+3_`(<].K[]*;YK-KU]V]GMW?X%#3[VZT6[2YM9",,&*@XP
M1T(/8U],>!O'-CXPL0S3^5=QQ@2PD@;CW(Y_,=L_B?FN>:26-@BQ)Q_`@'Z\
MFKUI>W7AK5;35M*?RG4+)L/W6QV//(/]:Z8U.62?5GB5L(JM%Q3O&.WE?MW5
M]U\UUO\`5=XR+I<OEQ=QR>/XA17/^&_'.G^,O#$MQ:#RKN,C[1;'YC&=P_,'
MM17:G?5'S4X.$N61H_$?_D3)/^OVQ_\`2N&N/KL/B/\`\B9)_P!?MC_Z5PUY
MSJFD3:AJ%A<QWCPK:R+(54G#88$C`(&2N5)/(#$<@D'CQ.Z.C#)-.[M_PWZ[
M?\`UJ***YC8****`"BBJ%E836NHWUS+=O.MPRF-7&#$`#\HQQCGC`'ODDD@T
MB_1110(****`"BJVHVTEY836\4[P.XP)$8J5Y!X(((SC&0<\U%HU@^EZ5#9/
M,9C%NPQ!`"EB0H&3@*"%'L!P.@!V5KW+U%%%`@HHHH`*B7_C[D_ZYK_-JK:E
M8RWQLS%<-`;>Y29BO5U&05."."#@]1C@@YJRO_'W)_US7^;4`]B6BLFUTB:W
MU^YU'[8YAF0@VXSM+';ACSC("X!QR"!D``5K4#DDGH[_`-?IM_P`HHHH$%%%
M17*2RVLT=O-Y,S(P27;N\MB"`V#P<'!P>#B@"6BJFF6;V&GQ6TDK2NF<NQ)+
M$DG)R22>>I.3UJW0-JSLG<****!!116/K^C3ZQ#"EO>O:/$6*R(6W*2,!@00
M<@$CMD$C."<B'%)NS=C8HHHH$%%%%`!115)+*5=7DO3=.T3Q",0%0`"#G((`
M)'7&<D%FYQ@``]-\'_\`(L6W^_+_`.C6K=K"\'_\BQ;?[\O_`*-:MVO2A\*.
M"7Q,YNT`(N#G8/M,V2.K'S6X]/2I3(B$G<J[1EG=LX`Z8[=JR;S3KN[MY_L>
MHRPR?:9PL0`VD^:W4XR/KFN+U.SU6R8I?B8`GEF8LI/UZ5HE<@[35]:TB2RN
M+6YN1+]H1HBB?,0I!!&!QW[_`-*^5)()K34KB*++;7:,AASP<?\`U_SKV8$@
MY'!'0UPWC:QBL)+;4+9-DDLC>:P)^9L`@_D#TK.M%\NAW8"JHU4I-I>1A00R
M,I26,J`"PX[]/Z5(ZI_9<!(R$D((/'7-6(YA+$K`\$9J`#S+*YASAD<./T_P
M->5S-O7N?>NA",6HN]T_T:_(=%%#+IK-&@5D8C]?\*[[X.7-G+K;V5[;6\^8
MV1#+$KD%2",9!QD9Z>@K@+;3=1:&3R+>9XY!S\I`SZ@UT7A'3]:TGQ;I][!9
M3E!.GFA,$[2<$X!R<`G/MFMH0DI7\[GE8G$494N1M)\O*]M^C^](^BKNVMK;
M3I&M[-(F*JI9(PIQD''2BK6IRJ-/EX)Z=![BBO2/BV2:MI-EKFFR:?J$;R6T
MC(S*DC1G*L&4AE(8$,H/!'2L/_A7'AK_`)Y:E_X-[O\`^.UUE%)I/<5VCD_^
M%<>&O^>6I?\`@WN__CM'_"N/#7_/+4O_``;W?_QVNLHI<J[#N^YR?_"N/#7_
M`#RU+_P;W?\`\=H_X5QX:_YY:E_X-[O_`..UUE%'*NP7?<Y/_A7'AK_GEJ7_
M`(-[O_X[1_PKCPU_SRU+_P`&]W_\=KK**.5=@N^YR?\`PKCPU_SRU+_P;W?_
M`,=H_P"%<>&O^>6I?^#>[_\`CM=911RKL%WW.3_X5QX:_P">6I?^#>[_`/CM
M'_"N/#7_`#RU+_P;W?\`\=KK**.5=@N^YR?_``KCPU_SRU+_`,&]W_\`':/^
M%<>&O^>6I?\`@WN__CM=911RKL%WW.3_`.%<>&O^>6I?^#>[_P#CM'_"N/#7
M_/+4O_!O=_\`QVNLHHY5V"[[G)_\*X\-?\\M2_\`!O=__':/^%<>&O\`GEJ7
M_@WN_P#X[7644<J[!=]SD_\`A7'AK_GEJ7_@WN__`([2?\*X\-9)\G4<GO\`
MVO=__':ZVBCE78+LY/\`X5QX:_YY:E_X-[O_`..T?\*X\-?\\M2_\&]W_P#'
M:ZRBCE78+ON<G_PKCPU_SRU+_P`&]W_\=H_X5QX:_P">6I?^#>[_`/CM=911
MRKL%WW.3_P"%<>&O^>6I?^#>[_\`CM'_``KCPU_SRU+_`,&]W_\`':ZRBCE7
M8+ON<G_PKCPU_P`\M2_\&]W_`/':/^%<>&O^>6I?^#>[_P#CM=911RKL%WW.
M3_X5QX:_YY:E_P"#>[_^.T?\*X\-?\\M2_\`!O=__':ZRBCE78+ON<G_`,*X
M\-?\\M2_\&]W_P#':/\`A7'AK_GEJ7_@WN__`([7644<J[!=]SD_^%<>&O\`
MGEJ7_@WN_P#X[1_PKCPU_P`\M2_\&]W_`/':ZRBCE78+ON<G_P`*X\-?\\M2
M_P#!O=__`!VC_A7'AK_GEJ7_`(-[O_X[7644<J[!=]SD_P#A7'AK_GEJ7_@W
MN_\`X[1_PKCPU_SRU+_P;W?_`,=KK**.5=@N^Y1TO3+72-/CL+)9%MXBVT23
M/(W+%CEG)8\D]3[5>HHJA&%9*RQ3$L%)N9P/7'FMTJRR(P,/E!PWWMXR"/?/
M6JVG@A+A]I)^TS@9/``E;FK0R$+.V">=HZCT'\J8&->>$M*O9][0B$@<^00H
M)/MTX^E</XN^&MUJ6DSP:>ZS@D-$9,*5([YZ'N.,=>E>I!?+0*BY)(&<>O?-
M2,LK;8QA0",]\4/:PT[.Z/FD_"WQ587<&GQ6K7!:)9/-7A$R2,%B<9&/K[5T
M>G_!KQ':7MO=O>:?Y@8;HBS,".N"<#/2O=#%N==SDA1G`.,&E$<9D+''`P"3
M^=8^PA=L])9IB%",%LBE;:580Q1H;*S60*"^R(`9'ID>M7`L/FC:J#8."`!C
M-.0QJ&8;<$YR/3M3TP%'YGZFM3SBKJ;*-.EY!Z=QZBBEU,?\2^7\.^.XHH!F
MC11102%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&'9C,$W+$?:9Q
M@'`'[UJR?$&J7NGWEM!:E88W`)=E!!Y.<C!)Q@<#!.[J`*S[SQ->6%W=VD<%
MLT:7$V"ZMG[['J".]5!XSU'>A,-J>#_"WM_M4P-VX\07EI=2&6"$1K;PL5:0
M1[)'#'!+#`'RXSGC'0D\4O\`A)9YQ,PFMX$WJ0[2`E$,:M@*Q4$DL<$D9&<#
M(&<W_A,;_9(?L]H<Y!^1O?\`VJ5O%]Z%5?LED1D9RC<X'^]0%S6GUZ\A,XBC
M1F,:LHDC(9<B,AB">`2[``G.5ZG!QJ:>;\WLUM=36YCCB5B%MRK`MGDD2,.-
MOOG/45S/_"9WY<$VUF3@?P-_\50/&>H!F(M[0=!]QO\`XJ@#5.NW&^Q6&2VN
MD?(_=ICS_GVX49.TJN&(Y/KCI4UIJ]]-)I9*0,EQ(Z-L&#(%8C<`6R`%`;(!
M'..,C.$GC74D0[8+0`$X&QO_`(JG1^.M3)/^CV?'`^1O7_>H!,[?4TQITN&8
<=.F#W'K17$W7C+49K9XVAM<''1&]?]ZBD,__V6?'
`


#End
