#Version 7
#BeginDescription
Version 1.0   03.08.2006    th@hsbCAD.de
   - verbindet zwei parallele Wände miteinander
   - benötigt folgende TSL's in der Zeichnung:
         * _OLUX Balkenbohrung
         * _OLUX MultiCNC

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
	String sArNY[] = { T("No"), T("Yes")};
	
	PropDouble dVerticalOffsetB(1,U(200),"A   " +  T("Vertical Offset") + " " + T("Bottom"));
	PropDouble dVerticalOffsetT(2,U(200),"   " +  T("Vertical Offset") + " " + T("Top"));

	PropInt nNumDr(7, 3, "B   " + T("Number of Drills"));
		
	PropDouble dDiam(3,U(13),"   " + T("Diameter"));
	PropDouble dDepth(4,U(60),"   " + T("Depth"));
	PropDouble dDiamSink(5,U(0),"   " + T("Diameter") + " " + T("Sinkhole"));
	PropDouble dDepthSink(6,U(0),"   " + T("Depth") + " " + T("Sinkhole"));
	PropString sDescScrew (6, "","   " +  T("Description") + " " + T("Screw"));	
	PropString sMatScrew (7, "","   " +  T("Material") + " " + T("Screw"));
	PropDouble dDiamScrew(14,U(12),"   " +  T("Diameter") +" " +  T("Screw"));
	PropDouble dLengthScrew(15,U(180),"   " +  T("Length")+ " " + T("Screw"));	
	
	PropString sWithGT(2, sArNY,"C   " + T("With Mounting Hole"));
	//Side
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(0,sArSide,"   " + T("Side"));
	int nArZn[] = {1,2,3,4,5};
	PropInt nZone(6,nArZn,"   " + T("Zone"),0);	
	PropDouble dWidth(7,U(200) ,"   " + T("Width"));
	PropDouble dHeight(8,U(250) ,"   " +  T("Height"));
	PropDouble dOffsetBm(9,U(0) ,"   " +  T("Offset from Beam"));
	PropString sDesc(5, "","   " +  T("Description Mounting Hole"));

	//varying width other zones
	double dMillWidth2 = 0;
	double dMillWidth3 = 0;
	double dMillWidth4 = 0;
	double dMillWidth5 = 0;			
	/*PropDouble dMillWidth2(10,0,"   " +  T("Width Milling") + " " + T("Zone") + " (2/-2)");
	PropDouble dMillWidth3(11,0,"   " +  T("Width Milling") + " " + T("Zone") + " (3/-3)");
	PropDouble dMillWidth4(12,0,"   " +  T("Width Milling") + " " + T("Zone") + " (4/-4)");
	PropDouble dMillWidth5(13,0,"   " +  T("Width Milling") + " " + T("Zone") + " (5/-5)");*/
	
	PropInt nTI1(1,0,"   " + T("Tooling index") + " 1");
	int nTI2 = 0, nTI3 = 0, nTI4 = 0, nTI5 = 0;	
	/*
	PropInt nTI2(2,0,"   " + T("Tooling index") + " 2");
	PropInt nTI3(3,0,"   " + T("Tooling index") + " 3");
	PropInt nTI4(4,0,"   " + T("Tooling index") + " 4");
	PropInt nTI5(5,0,"   " + T("Tooling index") + " 5");*/
	
	PropString sDimStyle(3,_DimStyles, "D   " + T("Dimstyle"));
	String sArLayer [] = { T("I-Layer"), T("J-Layer"), T("T-Layer"), T("Z-Layer")};
	PropString sLayer (8, sArLayer,"   " + T("Layer"));
	PropInt nColor (0,144,"   " + T("Color"));	
	PropString sLayerDesc (9, sArLayer,"   " + T("Layer") + " " + T("Description"));	
					
// on insert
	if (_bOnInsert){
		showDialog();
		_Element.append(getElement(T("Select first Element")));	
		_Element.append(getElement(T("Select second Element")));	
		if (!_Element[0].vecX().isParallelTo(_Element[1].vecX()))
		{
			reportMessage("\n" + T("Elements are not parallel"));
			eraseInstance();
		}
		return;
	}
	
// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}	

// ints
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
		
// use the el element reference further on
	Element el[0]; 
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	PLine plOL[0];
	Point3d ptMid[0];
	for (int i=0; i<_Element.length(); i++)  
	{
		el.append(_Element[i]);
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		plOL.append(el[i].plOutlineWall());
		ptMid.append(ptOrg[i]);
		ptMid[i].setToAverage(plOL[i].vertexPoints(TRUE));
	}
	
// outline
		
// find connection
	PlaneProfile pp0(plOL[0]);
	PlaneProfile pp1(plOL[1]);			
	pp0.shrink(-U(1));
	pp1.shrink(-U(1));	
	pp0.intersectWith(pp1);
	pp0.vis(1);
	_Pt0  = pp0.extentInDir(vx[0]).ptMid();
	
// connecting vectors
	Vector3d vxC[0];
	for (int i=0; i<el.length(); i++)  
	{	
		Point3d ptTmp = ptMid[i] - vz[i] * vz[i].dotProduct(ptMid[i] - _Pt0);
		vxC.append(_Pt0 - ptTmp);
		vxC[i].normalize();
		vxC[i].vis(ptMid[i],i);	
	}	
	
// filter beams
	Beam bm0[0], bm1[0],bmV0, bmV1;
	bm0 = el[0].beam();
	bm1 = el[1].beam();
	bm0 = (-vxC[0]).filterBeamsPerpendicularSort(bm0);
	bm1 = (-vxC[1]).filterBeamsPerpendicularSort(bm1);
	
// connecting beams found	
	if (bm0.length()>0 && bm1.length() > 0)
	{
		bmV0 = bm0[0];
		bmV1 = bm1[0];		
		//bmV0.realBody().vis(0);
		//bmV1.realBody().vis(1);		
		
	// redefine pp's	
		pp0 = bmV0.envelopeBody().extractContactFaceInPlane(Plane(_Pt0, vxC[0]),U(100));
		pp1 = bmV1.envelopeBody().extractContactFaceInPlane(Plane(_Pt0, vxC[1]),U(100));
		pp0.intersectWith(pp1);
		pp0.vis(3);
		
	// start/end
		Point3d ptSE[0];
		LineSeg ls = pp0.extentInDir(vy[0]);
		double dRange = abs(vy[0].dotProduct(ls.ptStart()-ls.ptEnd()));
		ptSE.append(ls.ptMid() - vy[0] * (0.5 * dRange - dVerticalOffsetB));
		ptSE.append(ls.ptMid() + vy[0] * (0.5 * dRange - dVerticalOffsetT));	
		ptSE[0].vis(0);	
		ptSE[1].vis(1);
		
	// calc drill offset
		dRange = vy[0].dotProduct(ptSE[1]- ptSE[0]);
		double dDrOffset = dRange/(nNumDr-1);

	// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = vy[0];
		Vector3d vecUcsY = vxC[0];	
		Beam lstBeams[0];
		Entity lstEnts[0];
		lstEnts.append(el[0]);
		//lstEnts.append(el[1]);

		
	// create drills
		int lstPropIntDr[0];
		double lstPropDoubleDr[0];
		String lstPropStringDr[0];
		Point3d lstPointsDr[0];		
		String sScriptNameDr = "_OLUX Balkenbohrung";
		lstPropDoubleDr.append(dDiam);//			0	Diameter
		lstPropDoubleDr.append(dDepth);//		1	Depth
		lstPropDoubleDr.append(dDiamSink);//	2	Diameter Sinkhole
		lstPropDoubleDr.append(dDepthSink);//	3	Depth Sinkhole	
		lstPropDoubleDr.append(dDiamScrew);//	4	Depth Sinkhole	
		lstPropDoubleDr.append(dLengthScrew);//	5	Depth Sinkhole					

		lstPropStringDr.append(sDimStyle);//			0	Dimstyle
		lstPropStringDr.append(sMatScrew);//			1	Material Screw
		lstPropStringDr.append(sDescScrew);//			2	Description Screw
		lstPropStringDr.append(sLayer );//				3	Description Screw
		lstPropStringDr.append(sLayerDesc );//			4	Description Screw	
		lstPropStringDr.append(sArNY[1]);//				5	Show in BOM

		lstPropIntDr.append(nColor );//			0	Color		
	
		lstPointsDr.setLength(1);
		for(int i = 0; i < nNumDr; i++)
		{
			Point3d ptDr = ptSE[0] + i * vy[0] * dDrOffset;
			ptDr = ptDr - vxC[0] * (vxC[0].dotProduct(ptDr - bmV0.ptCen()) + 0.5 * bmV0.dD(vxC[0]));
			ptDr.vis(6);
			lstPointsDr[0] = ptDr;
			
			tsl.dbCreate(sScriptNameDr, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPointsDr,
					lstPropIntDr, lstPropDoubleDr,lstPropStringDr );
			Map mapTsl;
			mapTsl.setVector3d("vxT", vxC[0]);
			mapTsl.setVector3d("vyT", vz[0]);
			tsl.setMap(mapTsl);
			
		}// next i	
		
	// create mounting holes
		if (sWithGT == sArNY[1])
			{
			Point3d lstPoints[1];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
		
			lstPropInt.append(nZone);//				0	zone		
			lstPropInt.append(nTI1);//					1		nTI1
			lstPropInt.append(nTI2);//					2		nTI2
			lstPropInt.append(nTI3);//					3		nTI3
			lstPropInt.append(nTI4);//					4		nTI4
			lstPropInt.append(nTI5);//					5		nTI5
			lstPropInt.append(nColor);//				6	color

			lstPropDouble.append(dWidth);//			0	GT Width
			lstPropDouble.append(dHeight);//			1	GT Height
			lstPropDouble.append(0);//					2	GT Rotation	
			lstPropDouble.append(0);//					3	GT Rabbet Width
			lstPropDouble.append(0);//					4	GT Rabbet Height				
			lstPropDouble.append(dMillWidth2);//	5	GT Width Zone 2			
			lstPropDouble.append(dMillWidth3);//	6	GT Width Zone 3	
			lstPropDouble.append(dMillWidth4);//	7	GT Width Zone 4	
			lstPropDouble.append(dMillWidth5);//	8	GT Width Zone 5								

			lstPropString.append(sArNY[0]);			// 0	with rabbet	
														// 1	horizontal alignment
			if (vxC[0].isCodirectionalTo(vx[0]))	
				lstPropString.append(T("Left"));	
			else
					lstPropString.append(T("Right"));
							
			lstPropString.append(T("Middle"));			// 2	vertical alignment		
			lstPropString.append(T("With course"));	//	3	cnc turn		
			lstPropString.append(sArNY[0]);				//	4	cnc overshoot		
			lstPropString.append(sArNY[0]);//		5	cnc vacuum	
			lstPropString.append(sArNY[1]);//		6	complete mill			
			lstPropString.append(sDimStyle);//		7	Dimstyle	
			lstPropString.append(sSide);//			8	Side
			lstPropString.append(T("Rectangular"));//	9	Shape	sShape
			lstPropString.append(sDesc);//			10	Description
	
			for(int i = 0; i < nNumDr; i++)
			{
				Point3d ptX = ptSE[0] + i * vy[0] * dDrOffset;
				ptX = ptX - vz[0] * vz[0].dotProduct(ptX - el[0].zone(nZone * nOnIcon).ptOrg());
				ptX = ptX - vxC[0] * (vxC[0].dotProduct(ptX - bmV0.ptCen()) + 0.5 * bmV0.dD(vxC[0]) + dOffsetBm);
				ptX.vis(5);

				lstPoints[0] = ptX;
				tsl.dbCreate( "_OLUX MultiCNC", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
				
			}// next i
		}// endif withGT	
		eraseInstance();
		return;		
	}//endif connecting beams found
	else
	{
		Display dp(nColor);
		dp.textHeight(U(50));
		dp.draw(scriptName() + ":" + el[0].number() + "/" + el[1].number(), _Pt0, _XW, _YW,0,0);	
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
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`6H!D`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`."TSXEPS(HO[2)7(X^SSC+?\`DV$#\ZX_KD%\46OE?\`*YU_59/X
M6G\[?G8W+?QKHLLJQ22S6S,<`S0,$_[[`*_K6L,31GM)&4L/5AO%FO;:E87I
M`M;VWG)Z"*56_D:W,=BU0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`>-LJNC(ZAE88((R"*^13:=T?4-75F5X].M868P1>06QN\AC'G'^
MZ16CK3E\3OZZ_F9JE"/PJWII^1%/IS3N#)<F90<[+B))0/8$C</SJHUE%:*W
MHVOUM^!,J7-N[^J3_P"#^);74-<LHE2TNFVJN`$N)(POH%5MZ_I733Q<D_B?
MSL_\C">%BU\*^5U_F:EKXWUVR@_TG?<`$$M+;J[?0>6RY^NVNB./G>VC^]?G
MI^)A+!12OJON?Y:_@:-C\3`TNR]LX0@.W<DQC<GT"2JO_H5=2QD?M1?RU_*Y
MSO"/I)?/3\[&Y%XZT=@IE%S`I'#&`NOXLFX#\36D<51EHI??I^9G+#58[Q^[
M7\C7M]9TNZ(6WU&UE;IA)E)S],UT)IZHP::T9>IB"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`\<KY`^H"@`H`*`"@!0<=.*!E0:99))YL=ND4G]^+Y&_-
M<5K[:HU9NZ\]?S,O903NE9^6@VYL7G4H+R;R\#]W(%E3\G!/ZTX55'7E5_*Z
M?X6%.FY:<S_/\[D\$^IZ=$$L)UC0'B..62%1[X#$9_X#6\,5./VFON?YV_,Q
MGAHO[*_%?Y_D:-AXN\16:YGEEG&T_+,D<H7'H5V,3^!KJ6/FGNG]Z_S1SO!1
MMU7W/_(N+\5)(;B.*?3HW#D9)9[=E7N<.NW_`,>[BNRGBN97E'[FG^6OX')/
M#\KM%_>FOST_$Z.+QYI#J&>.ZC3/58O-Q]?++8JHXRC+2]O73\Q2PM6.MK^F
MOY&K;^(M&N@OE:I:EF&0C2A6_%3R/RKHC*,MF<[BX[HT@0R@J00>A%4(6@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`/'*^0/J`H`*`"@`H`*`"@`H`*`"@`H`J7&F65S()
M);9/-#;O,7Y7S_O#!K:%:I!63T_#[C.5&$G=K4D6"9(?*%[.T?.5EVR`_4L"
M2/QJ7*+=^57\M/R*49)6YG;[_P`R&RBU#2YC)9S)%T)%L[VP8CU4%E/_`'S7
M7'%RBK1DUZV?^3_$Y7A8MZQ3]+K_`#7X&U_PFOB.VDP2\@W`;WACE0_@I1@/
MPKIIXZ=M6G]Z?ZHYYX.-]$U]S7Z,U8?B5Y$2?;K:`,<C?YCP[B/0.N/_`!ZN
MB&-YM.1_*S_)F$\)R_:7SNOS-K3_`!UI=[$'>&ZMP>A,?FJWT,98?GBM5BZ%
M[.5GYZ?F9?5:UKJ-_37\C3M?$FB7LXM[?5;5I\X\DRA7S_NGG]*Z5)25T8-.
M+LS4IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@#Q*&[EDD9&L9P48JQB*3!2.QV$G/MBO-EDT[OD;T\O
M^":QS^C9.=E?S:_-(=_:%D)3"]TD4H&=DH,;?DV#7*\MJ*Z4DVNWX^GST\SN
MCF<&HRY6D]>FSM9JS=[^3OY%@$$9!XKS-CU5J%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`'M0!7>PM'#9MXP2,;E&UL?4<BM%5FNI#IP?0:++:I5;JXV''RN_F@?3
M>&Q3]I?5I?E^5A>SMHF_S_.XD::A;S*T%TJ1@G`@9[=@/3*-@_BM=$,4XK1M
M?.Z_%?J82PRD]4G\K?E_D:A\8>(;"`$RRR*B9+'RY57'KD(Q^N:ZJ6-FW:Z?
MJFORN<]3"02O9KT:?YV+VF_%"Y*N]_9P&W&TK<XDMU8$=@0W_H7^-=?UNUDX
MZ]DT_P#(Y?JU]5+3NTT;^F_$'3;[.^VN(D'65-LZ9]/W9)_,"K^MT4[2=GYI
MK\R?JM5ZQ5_34U8_%>@O*L1U6WBE;HDS>4Q_!L&MX3C-7B[F$H2@[25C8!!&
M1TJR0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`/-9+"SE</):0NP.06C!.:]GE3Z'YI&M4BK*3^\JC1;=.(9[F->?D,ID
M7_OE]P_2I]FNAO\`7)OXDONL_O5F9M[X:=]S6HLSTPKPF(D^I>(K_P"@URU,
M'";O9;6_KI^!Z>&SJI27+)RWOHT__2DW;_MY#8]*NXHF7;>1OGC9,EPG3J=X
M5OPS7'5RJC/51L_+;]#U*/$E>FTG)27FFG?U]Y?D9ZW.HPS;',#I@X\^.2U;
MCN2P*?D:\^>4+[+M_7R_-GNTN((\MY1OMM9Z_)MZ>B]"W]K<)O\`LDTB_P!Z
M#;,/K\A)`^HKBEE>(CTN>A3SO!3=N:WJK;]KVO\`($U*S?`,ZQL3@++\C?DV
M#7'/#U8.THL]&GB:-57A),LJRNH92"#T(K%JVC-T[["T@"@`H`*`"@`H`*`"
M@`H`*`&33QV\32RN$1>I-5&+D[1%*2BKLII#)?OYEVFVW!!BA(Y/N_O[=N_/
M39R5)6AOU?\`E_F9*+J.\]NB_P`_\B_7.;$+VEM(P9[>)F!R"4!(JU4FE9,E
MPB]6B)-/6+_4W%PBX(VF4NO_`'RV1^E6ZK?Q)?=;\58E4U'9O[[_`)W&/;W\
M"DV5Q"IR"/E:%L]SOC*G]*VI8GEZM>CO^#O^9C4H<W1/U5OQ5C8LO$VNV<7E
M--=X7(7]Y'./J6<!S],UNL;56TD_5-?E<Q>#IO>+7HT_SL6K+XDZC#*$O8;:
M9".KQR6C#WRP93^8KMCC-/>C]S3_`.#^!R2PG\LOO37_``/Q.E@\?:3*@<PW
M07CE$6;\<1ECC\*T6,HMV;MZZ?F9O"U4KI7]-35M?$VB7:*T6IVZENB2OY;_
M`/?+8/Z5TQG&7PNYA*$H[JQIHZR('1@RGD$'(-42.H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#SRO;/R\*`"@`H`*`*EUI=A>MON;.&5
M^F]D&X?CUJ'",MT;T\36I*T)-+UT,[4-'AO-0M+9Y[@1!'FVM)YB[E*@?*^X
M=&/;O6<Z:DTG_7WG90Q<Z5.4TE>Z6UG9W>\;/HNHQ/#,4(S&ML7P<N(3$[>V
M8V4#\JSEA*<U:23.B&<5X2O"4H]-&G^:;_$J+I&IQ.<M<*.,"*9)@?;$BJ1_
MWU7GO*:35FOZ_`]N/$U1.ZDM]FFM/7WR*>:_MI_+98R-V,RPR1`_\"`=?QS7
M!/)[-I/^OR_$]BAQ'"<%*4=>MFO\^;_R4D2\E,8;[-YI[_99DFY]``=Q_*N2
MIE5>#]VS]#NHY[A)KW[Q=K^\K?B[(5-1M22LDAMV':X4Q'/I\V,U@L!7;M;\
M4=O]HX:UU*Z\DW^1:4AQE"&`XRIR*QGAJT':47]QO#%T)J\9K[PKGV.@*`"@
M`H`@N;J.U4;@SNQPL:#+,?85I"#GL3.:B106TDDHN+P@R#E(@<K%]/4^_P"6
M*J4TERPV[]_Z[$1@V^:>_P"1<K$U"@`H`*`"@`H`*`*]QI]G=.7GMHI'X^<J
M-WY]:TA5J05HNQ$J4)N\D*]JQCVQW5S%SDD2EL^V&R,?A0II.[BG\O\`*P.#
MM9-KY_YW([.WN=.RUI/''(0<O&AA9_0$QE1^AK=8F2>C:^=_SO\`F8O#Q:U2
M?RM^5OR-"U\2^);6;<UQ.4&#L61)E;V^=58?]]5U+'22TDGZJWY7_(YG@XO>
M+7H[_G;\S5_X61?6\@2>SAD;=@[HY(5/T<;Q733QK:NX_<U^3LS">#2=E+[T
M_P`U=&U:?$+39XP7MY0^/F\ETF&?0;6W'_OFM5C*7VKKU31D\)4^S9^C1JVO
MBS0KM25U&.$@XVW(,#9^C@9KHC5A/X6F82ISC\2:-:&>&X3?#*DB?WD8$?I6
MA!)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!YY7MGY>%`!0`4`%`!0!3
ME_Y#5K_U[R_^A1U#^)?/]#HC_`EZQ_*1<JSG"@`H`@NK&TO5"W=M%.J]!(@;
M'TSTJ7%2W1K3K5*3O3DUZ,A.E0+;F&"6XMUV[0(YFPH]E)*_I4NG%QY>AK'%
MU(S51V;3OLKW]59_B9H\+0K*9`T$C[LAY+958?C&4Y]ZR>&@U9K^OE8[XYO6
M5K77H[_^E<Q"VDZDDQP9!'@@-%<^85[YVRKU[?>K&>$4V^=7]=;>EU^IW4LX
M5."4'9KR:N_-Q?\`[:B&ZDOK2-%<$G:,F:V<`?5H]X]/2N#$9>IKE?;?MZ6[
M^;/6P6=*,G)=]DUKYOF<7IY*XB7<^2KP1.PP<6]RCD#W!(/X8KRJF4U8ZQ:?
M]=M3W:.?8:;M-./JG;[[6_$KSZU&KM;HC1W0^\ERAB$8]6)[?2N9X&K!_O%I
MY;GH0Q]&K%.E)._W?>3V4-L',R3)<7#CYI<@DCT&.@]JPJ2G;E:LNW]=3IIQ
MC>Z=WW+M8&H4`%`!0`4`%`!0`4`%`!0`4`%`!0!#<6EM=@"XMXY<=-Z@X^GI
M5PJ3A\+L3*$9_$KC19K''L@GN(`!A?+F;"_122/TI^T;=Y)/Y?TQ<EE:+:^?
M](C@LYK6Y-Q%<)YY((F,060#O\T94_G6RQ#BO=NO1O\`6YDZ"?Q6?JO\K%Z+
M7O$EO*N+R=$`/,<XESZ9653^C5TQQLXK25_5?JO\CGEA(MZQMZ/]'_F:O_"Q
M=3M5'VBTC)`!^:W<#\60N`?PKIIXV4MTGZ/]'8YYX.,=FUZK]5<V+'XBV4Z[
M;FUV2YY6"X24`=NI5OPVUNL;3^TFO5,R>$J?9:?S-:U\9:'<R>6UVUL^,D74
M3P@?\"8`?D:WC7I3^&2?S,94:D?BBS7MKRUO%W6MS%.OK&X8?I6ID3T`%`!0
M`4`%`!0`4`%`!0`4`%`'GE>V?EX4`%`!0`4`%`%.7_D-6O\`U[R_^A1U#^)?
M/]#HC_`EZQ_*1<JSG"@`H`*`"@`H`*`"@".>W@NHC%<0QS1]=LBAA^1I-)Z,
MN%2=-\T'9^1R&B6"+K%U%!+-;QJ\K!(G(7(E91\IXZ`#IVKRY3E3FU!V_P"'
M/LHI5J$95%=V6O7X4]]]V7M0\,B]8N98)6(&3/;C>2/]M"I%9N:>Z7Y?D:PD
MX;-KYW_.Y&VDW]K&QB\U^0=L=R')_"1>!_P*N:>%PM1?#9^7]([:68XJ#^.Z
M\U^NOY$$1U2(_OD)`S\LELRG_OI"ZXKGEE=&2]R=O7^OU.R.<U8OWX77D_\`
M.WY#(M7\V39'`MP<?\NTZ.?^^20WZ5S/*:K=H-,[%G-!*]1./R_I%J2_MH0#
M/(T&3C]]&T8S]6`%92RVO%=+]MG^.GXFL,TH3DTKV[K5?@V_O18A=+B/S('6
M6/\`O(P8?F*YGA*ZO[KT[:_D=2QN'T3FE?OI^8[VKG2;=D=+:2N]A*0PH`*`
M"@`H`*`"@`H`*`"@`H`*`&2P0W";)HDE3.=KJ&'Y&JC*47>+L*45)6:N5H--
MALV!M))[8`EMD<K;,_[IR/TK25:4_C2?RU^_<SC24/@;7S_389=V,T\BRB2&
M251]^:$;\^H="I%72K*GM=>C_1W)J4G/>S]5^JL:UMX@U_3H=L=Q<2J&'R_:
M!*3Z\RKD#VW5TPQM1/XOO7^3_0YY8.%OA^Y_YK]30T_X@ZM&W^FV\<J<@*UN
M\3_4LA=<?@*ZECVMTGZ/_.QS?4D]FUZK_*YJV?Q+T^YF$7V1Y"1R;:9),>N5
M)5O_`!VNCZW!*\TX^J_78P^JS;M!I^C_`*9N#Q=H07=+?B!<XW7$;1#/U8`5
MK"O2J:0DF9SHU(:RBT:MM=6][`L]K/'/"W1XG#*?Q%;&1-0`4`%`!0`4`%`'
MGE>V?EX4`%`!0`4`%`%.7_D-6O\`U[R_^A1U#^)?/]#HC_`EZQ_*1<JSG"@`
MH`*`"@`H`*`"@`H`Y;0_^0]>_6;_`-'O7D5OC?\`75GVM'_=X^B_])B=+6)0
M4`%`$4UM!<#$\$<HZ8=0?YT#3:V*<FBV;/OB\VW;C_42L@X_V0<?I5JI..S$
M[/XDG\BO<^'TD7,3P^;G[\UNK$#G@%=I'7KFJ=7F7O)?UZ!#W'[K:^?^=RI'
MHM]:IF*1LA>D=RV/P60,!^=-RA)W:_KYEJ<TFD]/-?JK?D0$ZLLSL\;QIG[D
MEL7./0-&S9^I%<57`T:VO-9V_J^YZ-#,JN'7*HIJ_?;TO:WH,;5'CG$#0Q22
MYP8XIQO'MM?:2?I7%+*:E[0DF>E#.:3CS3BX_+]=OQ++7T<47F7$<]NH&6,L
M3`+]6QC]:XZF`Q%)VE$[:.8X6M\$T2075O=*3;SQR@==C`X_*N64)0^)6.R,
MXS^%W):@H*`"@`H`*`"@`H`*`"@`H`*`"@`H`CEMX9AB6%)!C'S*#51G*/PN
MPG&,MT0'3H=Q:)YH&./]3,R#CV!Q^E:*M*UG9^J3_P""1[*.ZNO1L5[:</YD
M,\8D).3)`IX]`5VD?G50K<O=>C:_.Y,Z7-V?JE_P"W8ZOKNF18ANIF.WY@+D
MN#ST590V/SKJ6-FGI+[U_E;\CG>$A;6/W/\`SO\`F:-MX^UR&<_:808@02LM
ML2Q'H'B8C_QVNF..:6J3]';\[?F<SP:Z-KU5_P`O\C6A^)MFTPADLM\N=IC@
MN$9P?3:^PG\*Z(XN-KRBTO33[U<PEA9)VBTWZZ_<[&]'XPT5HP\L\MOQEO.@
M=0OU;&/UK2&)HSTC)$2P]6&LHLT['4K'4XC+87L%U&#@M#('`^N*Z#`M4`>>
M5[9^7A0`4`%`!0`4`4Y?^0U:_P#7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@
M`H`*`"@`H`*`"@#EM#_Y#U[]9O\`T>]>16^-_P!=6?:T?]WCZ+_TF)TM8E!0
M`4`%`!0`4`%`!0`R2*.5=LD:N/1AF@$VMBE)HEA)C9"8"O0V[M%C_ODC-4IR
MCLQMW^)7]=2O/X?CE0A9MS<;?/ACD`/J>`2?QJO:-JS2^X4?==U=>C?_``WX
M&:F@W]K.6559-W!M[ET/U*/N7]:R='#STG#[CLCC,1#6%3[U?\K?D,O%U*T`
M:-I@,=+BV\P<=RT1./RKGGEV&E\+:_KYG72S?$K2<4_3_)V_,(=1E88EBA9L
M#`BN%R?<J^TBN2>4U+7IR3.^&=4KVJ1:^6GWDW]I0J^V9)H#DC,L3*O'?=C&
M/QKCG@,135W$[J>88:J[1FB:*ZMY\>5/')GIM8&N64)1W5CK4XRV9+4%!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`#7CCD&)$5P.S#---QV$TGN5SIUM\IC1H"H(!
M@=H\?]\D5HJT^NOKK^9'LH]-/33\A'LY-H*7.YUQM,T228QWZ`D_C51J\KO:
MWHVO^!^`I4[JU[^J3_X/XDMCJ.O:9<EHIW*;B!Y-R^`/7RI-RY^AKK6,DE[L
MW\TG^*L_P.5X6+?O17R;7X._YG35]P?BP4`%`!0`4`%`%.7_`)#5K_U[R_\`
MH4=0_B7S_0Z(_P`"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_P"0]>_6;_T>
M]>16^-_UU9]K1_W>/R_])1TM8E!0`4`%`!0`4`%`!0`4`%`!0`4`%`#)8HYX
MFBFC62-NJN,@_A0";6J*::-81$F"#R,G)$#M&#^"D5<9RCLPE[_QJ_J49_#,
M,\OF27'G]L7$*2?ANP&_6FJCZI%<UE977HW^6J_`K7&A7T2A;4J0`.8[AXR,
M=@K;UQ^58RHX>3NX?U^)U0QF(BK>T?S_`.!84Q:C;1_O!*XW8W26X<\]OW;9
M`]]M-X7"S5N57^[\F$<?BHROS:>3O_Z4OU((-0F(4S0PA3D`K-L8D=@L@4_K
M7*\IIR^!_BOUL=RSJ<-)Q_!_FFR=K^&,$RQSQKP`QB++D^ZY'ZUA+*7%-I^F
MEOO\O1_(Z89S&32LK]=;]M%MKZI>H]+RUD8K'<Q.0<85P>:\F=*<'9H]J%6$
MTFF35D:!0`4`%`!0`4`%`!0`4`%`!0`4`=!7Z4?@X4`%`!0`4`%`%.7_`)#5
MK_U[R_\`H4=0_B7S_0Z(_P`"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_P"0
M]>_6;_T>]>16^-_UU9]M1_W>/R_])1TM8C"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`0@,""`0>"#0!1&BZ<CEXK5('(P6@S&3^*XJHRE'9CDW)6E
MKZZE6\\/1W9YNI2H/$<RI*H_[Z!/ZU3J-N["#4%:*MZ-K_@?@59?#]Q!&%L_
M)`Y`5))(0H]AE@3]16<Z="IK."O_`%ZG12Q5>EI&H[>=G_D0K9ZI:Q%G-PV%
MY#1I,%^FTJQ/X5SSP&%GM>/]?UT.R&;8J#L[27W?U]Y"NH7"2LLJ0B,,.9&>
M!@/]UU`)^AKE>4W7N35_Z]#NCG*7QP?RU_*Y.=15`#);7"KC.Y4\Q1]2FX"N
M6>68F'2YUT\UPD_M6]?\AZ:A9R$!;F+=C.TL`P^H/(KCE0J1WBSNC6IR5XR1
M9^E9&H4`%`!0`4`%`!0!T%?I1^#A0`4`%`!0`4`4Y?\`D-6O_7O+_P"A1U#^
M)?/]#HC_``)>L?RD7*LYPH`*`"@`H`*`"@`H`*`..TV.[?7+HVEQ'$P,^1)'
MO#?OW]",5Y%;XW_75GV^'LL/&_:/_I,3>\W4XHLO:V\[*N3Y4I4L?0`C`_%J
MQ+M%O<2/4SR+BQNX",?\LO,!)]"F:`Y.S'P:QIUS+Y,5["TN=OE[P&S]#S0)
MPDM6B[02%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!GSZ'I
MMQ,)FM%28'/F1$QOG_>7!---K5%<[M9ZHCET59+<P&[F>/'"3JLJY]]PR?SK
M1U9/XM?4S48Q=XJWHVO^!^!EQ>&);9W:$P@L0W[B22`$^ZY9?TK.4*,U:<+_
M`->=SKCBJ]/^'-K[G^5ALMOJT$VU1/L!(WO$DJGW^0JP'_`:Y)9?AI/2Z_K^
MNAW0S;$QC[UF_N_K[R.749;2-?M(@#D<!V:`N<]A(`/UKGGE.O[N:?\`7R.R
MEG*?QTVO37\KEF&\,B;GM;F('&#Y9D#?0IN&/>L?[*KKXFDN^MOR-O[9PSTC
MJ^VE_P`6A8=0LKB01PW<+N3@('&[\NM<T\#7AT_%'7#'4)+=KY,LE2O!!'UK
MGJ4ITG:<6O4Z:5:G65Z<DUY.X8Q4N+23:W+4HMM)[;F_7Z0?A`4`%`!0`4`%
M`%.7_D-6O_7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM
M#_Y#U[]9O_1[UY%;XW_75GVM'_=X^B_])B=+6)04`1RP0SC$T22#T=0:`3:V
M,N+2K1I[H1HT&R3:OD2-$`-BGHI`[FF:.<M"V]M=*F(+]U88`\U%<<?3!/YT
M$*2ZH5'U!%`=+>5MQY5F3CZ8//XT6#W2-=3=,_:K"Y@"C)?`D7_QTD_I18?*
MNC')K&G.R+]LB1G`*K(=A8'I@'&:0W3DNA>H("@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@!"H92K`$'J#0!3ETG3YE8-:1J6ZL@V-_P!]#!IJ
M36P^9]2$Z)!L*>=,R9^[*1+QZ9<$X_&M%6EUU]=2'&-[I6]-/R,\^'9XVS')
M!MV[?W.^W8=Q]UBO_CM-54MXEMMV]YZ=[/\`1/\`$CN;?5H$V(EP_3YQY<R@
M>F/D;\>:RJTJ-6'([VM^M_ZTN=-#$U*,_:*U[WZJ^EM=_DKI'5U[A^?!0`4`
M%`!0`4`4Y?\`D-6O_7O+_P"A1U#^)?/]#HC_``)>L?RD7*LYPH`*`"@`H`*`
M"@`H`*`.6T/_`)#UY]9O_1[UX];X_P"N[/MJ&F&CZ+_TF)TM9#"@`H`J6_\`
MQ\WO_78?^@+3'+9%B@@*`(KG_CUF_P!P_P`J!QW0:7&DFA6*NBLOV>/AAD?=
M%9O<VEI)CY-*L7(;[.L;!MVZ(F,D^Y7&:+M"YGL,&G/%'MAOKA<`@;R'_,D9
M/YU2N]A.45JT0;=9AD/R6ES$`,$%HGSWX^8>O<4W9`N62ZHDDOG@&9K&Z5<X
MRB"3]$)/Z4;"4;NR81:E92@;;A%)_A?Y&_[Y.#0#A)="T"&`*D$>HH)%H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`DKW3X@*`"@`H`*`"@"G+
M_P`AJU_Z]Y?_`$*.H?Q+Y_H=$?X$O6/Y2+E6<X4`%`!0`4`%`!0`4`%`'+:'
M_P`AZ]^LW_H]Z\BM\;_KJS[6C_N\?1?^DQ.EK$H*`"@"I;_\?-[_`-=A_P"@
M+3'+9%B@@*`(KG_CUF_W#_*@<=T.T?\`Y`EA_P!>\?\`Z"*S>YM/XF7:1(4P
M"D`@ZFM);1_KJS.'Q2]?T0,BNA1U#*1@@C(-0:;%)='T^,L8;58"PP3`3'D9
MS_#BB[*YF]Q/[.E2;?#J$ZKNR8WVNN/3D;OUI\PKJVPV6/5(P#%]EN/4-NB_
M+[U.X6B(;JXCCW3:?.,#+>65<?A@Y/Y470N3LQ(]4LY`29?*((&)E,1S]&`I
MB<)(M)(DB[HW5U]5.103:PZ@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`DKW3X
M@*`"@`H`*`"@"G+_`,AJU_Z]Y?\`T*.H?Q+Y_H=$?X$O6/Y2+E6<X4`%`!0`
M4`%`!0`4`%`'+:'_`,AZ]^LW_H]Z\BM\;_KJS[6C_N\?1?\`I,3I:Q*"@`H`
MJ6__`!\WO_78?^@+3'+9%B@@*`(KG_CUF_W#_*@<=T.T?_D"6'_7O'_Z"*S>
MYM/XF7:1(4`%`"#J:TEM'^NK,X?%+U_1"UF:!0`4`%`!0`4`4VTFP,GF"TC2
M3).^,;&R>O(P:=V/F9&^F-R;>^N8.,`;A(.O7Y@3^M6W;0F,KZM!)#J4:$Q2
MVTQ'171DS]6!/\J5RK1&I/>JG[_3F#?],9%<8_':?THNA.*Z,:NJ6IXE9[<X
MR1/&T>!G'4C%,3@T6HYHIAF*5''7Y6!H)LT/H`*`"@`H`*`"@`H`*`"@"2O=
M/B`H`*`"@`H`*`*<O_(:M?\`KWE_]"CJ'\2^?Z'1'^!+UC^4BY5G.%`!0`4`
M%`!0`4`%`!0!RVA_\AV]^LW_`*/>O'K?&_ZZL^VH?[O'T7_I*.EK(84`%`%"
MVGA.H7UN)4,PD#&/<-P&Q.<>E,J2=DRY09A0!%<_\>LW^X?Y4#CNAVC_`/($
ML/\`KWC_`/016;W-I_$R[2)"@`H`0=36DMH_UU9G#XI>OZ(6LS0*`"@`H`*`
M"@!.O':M%[FKW,W[^BV%K,T"@`H`*:=G=":NK,I7>DV%\VZYM4>3@^8!M?CI
M\PY_6K>UT$)RB^5L1=.,:[8;RY4`D_,P?KVRP)Q^-&RNQ<UY6L1I!JL3'=-:
MW"XX!1HC^)RP_2E<MJ#&O=7D+[9=-E=?[\#JX'X$@_I1="Y$]F.EU*T@(\^4
MP`MM!F1D!/L2`*8N23V+$4T4\8DAD61#T9""#^-!+36C'T`%`!0`4`25[I\0
M%`!0`4`%`!0!3E_Y#5K_`->\O_H4=0_B7S_0Z(_P)>L?RD7*LYPH`*`"@`H`
M*`"@`H`*`.6T/_D/7OUF_P#1[UY%;XW_`%U9]M0_W>/HO_24=+6(Q5"EL,=H
M]<9I.Z6@!>+Y.FSO$Z,WEOALXQ@=L]ZSYKO5-?UY`M96.8M=&GCTB[%O&SQP
M2+O\R&.:-@T:,225R<,<]>A'I7D5\:H5U%]5YI[O^MCWL/AX5HWD[,$T^_L[
M?[?/`@CD8%/)GE@WMD]5RR@8SQ@5UPQD%>,FTU;3J_PV\R)X%RER4Y)_+;^O
MF1MJU['(H5[I1G&988YE/_?!0@?@36T<5!]5^1A++JJ^S]S)YM=VVA222S=V
M0CF1H"Q]A(H`'U:M8UE+I^OY'-+"R@]4U\C3TB^,>E6L<MI<IY<<<898_-5S
MMZJ4W<<=:'4BGJ_T,Y1NW8M6^L:;=.$AO86<L5";P&)'48/-78EPDMT7:1(4
M`(.IK26T?ZZLSA\4O7]$+69H%`!0`4`%`"=?I6GPZ]3/X]%L+4%[!2&%`!0`
M4`(?0=:TAIJ]C.>NBW_(!TQ2GO<<-K"U!84`%`%633;*7.^UBSC&X(`1]".1
M3N/F:(ETM(L^1=740(`QYF\#'IOSBG=A>^Z&?9M4CDREW;S19^[)$5;'^\#C
M_P`=HN%H@\U]"1OT\R+@DF"4-C\&VT[H7*NC!M1MXHR\XE@4`%C)$RA?J<8_
M6F+D?0OU[I\,%`!0`4`%`!0!3E_Y#5K_`->\O_H4=0_B7S_0Z(_P)>L?RD7*
MLYPH`*`"@`H`*`"@`H`*`.6T/_D/7OUF_P#1[UY%;XW_`%U9]K1_W>/HO_28
MG2UB4%`$=VX73;I&7<OEL>N"#@U,DWJGJ./Q(QK?4$T\7"61;SG,>^5NP$28
M`'?UY%>1B%&%12=FU>VFBU>NO7UT7Y?18*DZM*TOAN/&L3A5^4/*(_+:21BY
M89)Y!.#U[@]*\N5!2;;?6_\`74]14TM$9U=!H,F&8)`?[I_E51W1,MF6K#3;
M.72K4M;JKO"FYT^1CP/XA@UG/$5:=67+)[O^K%1PU&K3CSQ6R-2'09VEQ+/>
M>1U<RXN`!CD#>&Z^QK)YE**TLW]WY6.2I@,*U[NC]3,&D7QN-MH+9AM90L1D
MM'(SD!=A*Y^J_P`Z[XYE&,??NON:_&S.2KE<HJ\97)GO+V*VR'OXG`!.Z**X
M0>PV[7/U-=4,;"3M=?BO^`<D\LKPUY;^@VR\0W/F,MT;)U#X)WM;N`>@V2@9
M/T:NSVRDEI]VOY'!+#.#>C1J'6H8U#S6UTB;=Q=8O-5><8+1[AGVJE)/8QY?
M,L)J5C(=JW<.[`.TN`PSR,CJ*H7*UT+5(04`)U^E:+W5=[F;]YV6PM07L%(8
M4`%`!0`'BJBKLF3L@`Q1)WVV",;;[B'UIQ?1BDNJ%J6K.S*335T%(84`%`!0
M`4`%`!0`ROH3X4*`"@`H`*`"@"G+_P`AJU_Z]Y?_`$*.H?Q+Y_H=$?X$O6/Y
M2+E6<X4`%`!0`4`%`!0`4`%`'+:'_P`AZ]^LW_H]Z\BM\;_KJS[6C_N\?1?^
MDQ.EK$H*`*]]_P`@^Y_ZY-_*@<=T<PG^OF_[9_\`HI*\3%?&OZZL^JR[^#\R
M2N4]`*`&2_ZE_P#=-..Z)EL:FF?\@FS_`.N*?^@BN6O_`!9>K.JC_#CZ(TK2
MX-M<!\L%P5;8<'!]/?O7-4ASQL5./,K%^.[:.YCFEO5GBC;(W+N<@<X&1P?Q
M_&L'33BXQC9O[C!PO%Q4;/\``CAOXF>0O%%`77!=$+9&0<%2<?RJI4I)*S;_
M`*[E2IM)6=RA.83=2M;HR0DY4-U'`KME*]*G%O5+7[V_R(P].<)3<^K_`$2_
M0H+I=C'.)XK9(9AG$D/[MAGKRN#6D<57CM)E3PE":M*"&W6GR7,7EF^G,8Z1
MS;9TSZD2!N?QKIAF-6.Z3_KR.&>489N\%R^@P6<]M&1:Q6P^;.(FDM\G').U
MB"?^`XKIAF<7\<?U..IDLOL5/O$=];TZ-0SSF=E)2&=XI8\8W99U"L#@'C'I
MGK770QU&M*T-?E_6QYM?`U*<7*=N7NOZ?H;VG7+W>EVERZ!7FA20@=`2H/'Y
MUVM7=[GG/W6XI;%K\*5EW%=]@_"BR[A=]@_"BR[A=]@I%!2`3WJV[*R(2UNQ
M:@L*`$Z'BKNFK,BS3T%J"PH`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_D-6
MO_7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_Y#M[]9
MO_1[UX];XW_75GVU#_=X^B_])1TM9#"@"O??\@^Y_P"N3?RH''=',)_KYO\`
MMG_Z*2O$Q7QK^NK/JLN_@_,DKE/0"@!DO^I?_=-..Z)EL:FF?\@FS_ZXI_Z"
M*Y:_\67JSJH_PX^B+=9&H4`%`!0`4`%`$L=S+$FQ6!3.[:RAAGZ&H<(MW9#@
MF[DVK'SXUGCM4DC?S&,B`AD/EMD-@XZGTYKHRSW*ZC*5OZZ'C9DFL,XMZIK3
MYDNB&!]#T@$,J_98N"0V!M&`3QVKZ*7-&$G'?7[SYF5_:._<M2(J@$$`GJN<
MXK:+N9)D=44%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`ROH3X4*`"@`H`*`"
M@"G+_P`AJU_Z]Y?_`$*.H?Q+Y_H=$?X$O6/Y2+E6<X4`%`!0`4`%`!0`4`%`
M'+:'_P`AV]^LW_H]Z\>M\;_KJS[:A_N\?1?^DHZ6LAA0!7OO^0?<_P#7)OY4
M#CNCG(8)9'NY$0LD0B+D?PCRT%>%BY*-1)O>_P";/J<O:5+YL*YST2J-2LC,
M81<Q[P<8SW^M;>PJ<O-RZ&7MJ=^6^I/+_J7_`-TUE'=%RV-/2SG2[,#M`F?^
M^166(I\LG)]6[>E]_P"O,UH5.9*$>B5_7M]VOW=RY7*=04`%`!0`4`%`!0!7
MN^D?_`__`$6]=^7_`,8\K-_]U?JOS+VA?\B]IG_7K%_Z"*^A>Y\C/XF:%(D*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`97T)\*%`!0`4`%`!0!3E_Y#5K_
M`->\O_H4=0_B7S_0Z(_P)>L?RD7*LYPH`*`"@`H`*`"@`H`*`.6T/_D/7OUF
M_P#1[UY%;XW_`%U9]K1_W>/HO_28G2UB4%`%>^_Y!]S_`-<F_E0..Z*FBS6R
MV>H"=9`L)C>3R\?O%:*-,'/IDD<]Z^6S*,_;QY>OX6;?_#GTF!3]GIW.9U6X
M-O;;4#%Y#M&.#CZ]O3/J17HX&C[:JKK1:G3C:_L:+:=F]#(C*K`\<41EC4'S
M'#``'OU-?5JR5DKH^0=W)2D[/IN:]C<?:M)5V),@3:^>NX#G_'\:^4E0Y*S4
MM$OZ1]>L1S4ERZM_TW\C?TS']E6>!C]RG'X"O+Q,G*M)ON>EAX*%**78MU@=
M`4`%`!0`4`%`!0!7N^D?_`__`$6]=^7_`,8\K-_]U?JOS+VA?\B]IG_7K%_Z
M"*^A>Y\C/XF:%(D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`97T)\*%`!0
M`4`%`!0!3E_Y#5K_`->\O_H4=0_B7S_0Z(_P)>L?RD7*LYPH`*`"@`H`*`"@
M`H`*`.6T3C7;T^\W_H]Z\>OI-_UU9]M05\/!>G_I,3I:R&%`%>^_Y!]S_P!<
MF_E0..Z*>FW4MM;ZTFQ-L:0_NW0$9VQ`Y!KY;'PC.K3=][Z_^!,^FP4?W:]6
M<KXEEBBU6W%ON%N81-M[C[V5]\,G'TKW,ENHRE+=.WW:_P"1R9JW+E@_ZN[?
MD5Y1:265K&C12."NXK@G@9_F*^D?(XI(^;C[2-23=TM2Q98*7K*,+G;]2%&3
M^N/PKYS-)WKJ*/J,IIVP[D^ITFF?\@FS_P"N*?\`H(KYVO\`Q9>K/HZ/\./H
MBW61J%`!0`4`%`!0`4`5[OI'_P`#_P#1;UWY?_&/*S?_`'5^J_,O:%_R+VF?
M]>L7_H(KZ%[GR,_B9H4B0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!E?0G
MPH4`%`!0`4`%`%.7_D-6O_7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@`H`*`
M"@`H`*`"@#EM$XUV]/O-_P"CWKQZ^DW_`%U9]M05\/!>G_I,3I:R&%`%>^_Y
M!]S_`-<F_E0..Z*&F30M8ZP)X6<B.#+*^TD;80!T(XQZ5\QF$9*O3Y7W_P#;
MCZ;`W]FO5G*Z],TFO6MP(TBA:,1*B#A<9_\`BNO<DU[F3-03A>[O<Y,VI/E4
MC/BLYA=1102H6!R<J?E7WKT\366%CS-Z]CS\+1>,DXVLNK-Y(%MK)HU);"DE
MCU)/4U\Q4JRJU.>6[/J:=*-&GR1V1LZ9_P`@FS_ZXI_Z"*X*_P#%EZL[J/\`
M#CZ(MUD:A0`4`%`!0`4`%`$-_&T4@C<89#(I^HC>NW+FI54_(\G-7?"-KNOS
M+FA?\B]IG_7K%_Z"*^C>Y\E/XF:%(D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`97T)\*%`!0`4`%`!0!3E_Y#5K_U[R_^A1U#^)?/]#HC_`EZQ_*1<JSG
M"@`H`*`"@`H`*`"@`H`Y;0_^0]>_6;_T>]>16^-_UU9]K1_W>/HO_28G2UB4
M%`%>^_Y!]S_UR;^5`X[HYJ.1TEN55V"N(PP!X/[I#S7AXM)S3?\`6K/J<O\`
MX/S8R>WAN8]DT:R+G.&'0UA"<H.\78[Y0C-6DA88(K=2(D"Y.3ZGZFG.I.H[
MS=V33IPIKE@K(67_`%+_`.Z:F.Z*EL:FF?\`()L_^N*?^@BN6O\`Q9>K.JC_
M``X^B+=9&H4`%`!0`4`%`%F*...V%Q*I<%]BH&QG`!.?S%92;<N6)FVW+E0W
M7(X6N)I(G82+++O1N?X'Y!_I_.NS*G+VD5+:QX^8N2PEGY":%_R+VF?]>L7_
M`*"*^I>Y\Q/XF:%(D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`97T)\*%`
M!0`4`%`!0!3E_P"0U:_]>\O_`*%'4/XE\_T.B/\``EZQ_*1<JSG"@`H`*`"@
M`H`*`"@`H`Y;0_\`D/7OUF_]'O7D5OC?]=6?:T?]WCZ+_P!)B=+6)04`5[[_
M`)!]S_UR;^5`X[HYA/\`7S?]L_\`T4E>)BOC7]=6?59=_!^9)7*>@%`#)?\`
M4O\`[IIQW1,MC4TS_D$V?_7%/_017+7_`(LO5G51_AQ]$6ZR-0H`*`"@`H`*
M`+,$L;0FVF<HA;<K`9VGH<CN,?RK*46GS1,Y)I\T1-;6**YGQ,LDDCRC:J?=
M^5CU/?CM^==>57E4C=:)'D9C*7U/:VPW0O\`D7M,_P"O6+_T$5]4]SY>?Q,T
M*1(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`ROH3X4*`"@`H`*`"@"G+_R
M&K7_`*]Y?_0HZA_$OG^AT1_@2]8_E(N59SA0`4`%`!0`4`%`!0`4`<MH?_(>
MO?K-_P"CWKR*WQO^NK/M:/\`N\?1?^DQ.EK$H*`*]]_R#[G_`*Y-_*@<=T<P
MG^OF_P"V?_HI*\3%?&OZZL^JR[^#\R2N4]`*`&2_ZE_]TTX[HF6QJ:9_R";/
M_KBG_H(KEK_Q9>K.JC_#CZ(MUD:A0`4`%`!0`4`36GE?:D$P!C)P=V<#/<X]
M.M14YN5\NY$[\ONC-=`6[7(42_.90AR`Q1R179E.M1=NGH>1F+_V-VVNK>EQ
M^A?\B]IG_7K%_P"@BOIWN?+3^)FA2)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`&5]"?"A0`4`%`!0`4`4Y?\`D-6O_7O+_P"A1U#^)?/]#HC_``)>L?RD
M7*LYPH`*`"@`H`*`"@`H`*`.6T/_`)#U[]9O_1[UY%;XW_75GVM'_=X^B_\`
M28G2UB4%`%>^_P"0?<_]<F_E0..Z,[2]-6Z@NF\EY9966.(KG",L,;<]N<@#
M/O7S.85G"LE>R2N_/5K\-SZ;`2M2^9F].*9Z@4`,E_U+_P"Z:<=T3+8U-,_Y
M!-G_`-<4_P#017+7_BR]6=5'^''T1;K(U"@`H`*`"@`H`*`*]WTC_P"!_P#H
MMZ[\O_C?(\K-O]U?JOS+VA?\B]IG_7K%_P"@BOH7N?(S^)FA2)"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`&5]"?"A0`4`%`!0`4`4Y?\`D-6O_7O+_P"A
M1U#^)?/]#HC_``)>L?RD7*LYPH`*`"@`H`*`"@`H`*`.6T/_`)#U[]9O_1[U
MY%;XW_75GVM'_=X^B_\`28G2UB4%`%>^_P"0?<_]<F_E0..Z*FCHL=KJ[)>>
M3<!8,$9`4;8N=P]^*^6S%\U:G>-UK_[=T/I<%_#2MU9ESPR6T[PRKM=3@BJC
M)27,CU$[JZ(ZH8R7_4O_`+IIQW1,MC4TS_D$V?\`UQ3_`-!%<M?^++U9U4?X
M<?1%NLC4*`"@`H`*`"@`H`KW?2/_`('_`.BWKNP"_?'E9MIA7ZK\R]H7_(O:
M9_UZQ?\`H(KZ)[GR,_B9H4B0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!E
M?0GPH4`%`!0`4`%`%.7_`)#5K_U[R_\`H4=0_B7S_0Z(_P`"7K'\I%RK.<*`
M"@`H`*`"@`H`*`"@#EM#_P"0]>_6;_T>]>16^-_UU9]K1_W>/HO_`$F)TM8E
M;!0!7OO^0?<_]<F_E0..Z*FFV;7%IK+6Q5A(D"A"X#*=L1YSCCWZ5\MCZG)6
MIJ?2_3_%_5CZ;!22IKU92U!AYL4?G"5HHPC..F1V![@=,^U326C=K7?]?YGI
M1*E;%#)?]2_^Z:<=T3+8U-,_Y!-G_P!<4_\`017+7_BR]6=5'^''T1;K(U"@
M`H`*`"@`H`*`*]WTC_X'_P"BWKNP"_?'E9MIA7ZK\R]H7_(O:9_UZQ?^@BOH
MGN?(S^)FA2)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&5]"?"A0`4`%`!
M0`4`4Y?^0U:_]>\O_H4=0_B7S_0Z(_P)>L?RD7*LYPH`*`"@`H`*`"@`H`*`
M.6T/_D/7OUF_]'O7D5OC?]=6?:T?]WCZ+_TF)TM8E;!0!7OO^0?<_P#7)OY4
M#CNC"M+I88]2A*DF=(5!],)&?Z5\_C8<U6$NU_U/J,O5Z5_-D-9'I!0`R7_4
MO_NFG'=$RV-33/\`D$V?_7%/_017+7_BR]6=5'^''T1;K(U"@`H`*`"@`H`D
MB@DFW>6N0HRQZ`#W-3*2CN2Y*.XS6[=K:]:,QE%W2%!_L['QBNO*I*<T[]/Q
M/(S&?-@[W[$NA?\`(O:9_P!>L7_H(KZ=[GRL_B9H4B0H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_D-6O_`%[R_P#H4=0_B7S_
M`$.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_`.0]>_6;_P!'O7D5OC?]
M=6?:T?\`=X^B_P#28G2UB4%`%>^_Y!]S_P!<F_E0..Z.83_7S?\`;/\`]%)7
MB8KXU_75GU67?P?F:%OI=Y=+&T40Q*<1EW"[S[9//X5Y\Z].%TWL=SDD0VUL
M;AR-Z1(HRSN<*H_#G\JN<^1;7&W8=>V)BM))H9XKB$#!>//RGG&00"*5.K>2
MC)6?F0Y:699TS_D$V?\`UQ3_`-!%95_XLO5G91_AQ]$6ZR-0H`*`"@`H`*`+
M:CS-+9(QEHY"[X'\)``/X'/YUB]*EWU1D]*EV1ZL\AEO(R"T2RR'ID*VU_RS
MS79ED5[6#ZV/)S-)81/KH)H7_(O:9_UZQ?\`H(KZI[GR\_B9H4B0H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_`)#5K_U[R_\`
MH4=0_B7S_0Z(_P`"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_P"0]>_6;_T>
M]>16^-_UU9]K1_W>/HO_`$F)TM8E!0`R6,30O$Q(5U*G'O0"=G<Y9/#C^;.D
M<L<RQR@!I_,$OW%_C1AT&`!C`Q6,Z"F[WM]UOQ1W1Q;@EI]Q?C_M+28@+:*Z
M94^9`LJ7`C(YW8<*Q/L#7F5<L=1^]9_?'\KK\#JCF">E[>H:=K-Y+:365S<V
M9:10574+5[9A@_Q,0P).3CG\N:XZ^7\DE-1DK=FG^&C_``.N.,3:>GR_IA%>
MFV6Z6?0I9(I(GB$UB_G)RIVL1EB`>""0/6LY8=RY7&HM'M+3;>VB-GBE+3^O
MP&V%[8IIME%]I"2B%0T<N$8$``\'GJ#VJ:M*K[23Y=+[H]3#UH."7,MNY?5@
MR@J00>A%<[5CJW%H&%``01C(Q0(D:WG2,2-#(L?]XJ0/SJ5.+=D]1*46[)D=
M443V<<DMTJ13")^2'+%0,#/6LZC48W:N9U&E&[5P\0/.;O#R;HG:1X]K`J1L
M<`\<=JZ\H4?:*RUL>/F"BL'HM;K\T)H7_(O:9_UZQ?\`H(KZE[GS$_B9H4B0
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_`)#5
MK_U[R_\`H4=0_B7S_0Z(_P`"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_P"0
M]>_6;_T>]>16^-_UU9]K1_W>/HO_`$F)TM8E!0`4`5+?_CYO?^NP_P#0%ICE
MLBQ00%`&=?Z5I\\<L\EG"9@"WF;`&R!P<]:#2$Y)I)B6NF->Z-:,U_=J985:
M0-()5<E1U$@8?A7']5HIW44O33\K'4\1--IZD2^&VMHV,'V5I".2(VMV<^[1
M,`!_P&HJ853^T_G9_FG^9K3QLH/3\&0QZ?JL,A9OM(`8$+'-',K?]]A&`_$F
MN>I@;K1)_>O\U^!VPS2<?M?>A8-7N["\7=%!(#E<7,$MOSZJVUU'US7'/+7.
M%G=/RL_\CJ>:<RL_P-B37K>YDLYGLY[ORT7?);S)-DYR0`I+,!DC.!7`LMK0
M4E%I7Z:K_@+[V73S"DHM;?(0ZKI\-W([:E);W:N4=;I-H9NXS_$/H*S>%K\J
M3A>/E_6AVPQ%*:Y4U;UM^9-=VT!EEDM)X'A&"%$HR,@'`SUZUE3G))*:=_0Z
M*57FBKE6&5X)DEC.'0@BM914DXLVE%25F0ZI/]HE1]BQKAPJ+T4"-^*[<MAR
MU;;GE9G'DPC7FOS+.A?\B]IG_7K%_P"@BOI7N?)S^)FA2)"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`&5]"?"A0`4`%`!0`4`4Y?\`D-6O_7O+_P"A1U#^
M)?/]#HC_``)>L?RD7*LYPH`*`"@`H`*`"@`H`*`.6T/_`)#U[]9O_1[UY%;X
MW_75GVM'_=X^B_\`28G2#/>L44[=!:`"@"I;_P#'S>_]=A_Z`M,<MD6*"`H`
MBN?^/6;_`'#_`"H''=#M'_Y`EA_U[Q_^@BLWN;3^)EVD2%`!0!4O-,L+_!N[
M.&<@8#.@)`]CU%.]AJ3CLQC:8HA\NWN[NW```V3LP4#L%;*@?A4<D6[V'SOJ
M9J>&4B<NC6SOGAS;"-P/0-$4Q]<&IG34E;_@_F;1KR@[IM>C*[:9JL<N0)HE
MV_\`+M="4?\`?,J@Y_X%7)/!IK1)_)K\4_T/0IYE4C]I_.S&SR7:3QPO#<2/
MD@*+-E'S(P'SAF7J1GH.OI48;".G/F:M\[_HF7BL>\11<-.GD;^EV[VFD65M
M+CS(8$1L'(R%`->FSQI.\FT6Z1(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`ROH3X4*`"@`H`*`"@"G+_R&K7_`*]Y?_0HZA_$OG^AT1_@2]8_E(N59SA0
M`4`%`!0`4`%`!0`4`<MH?_(>O?K-_P"CWKR*WQO^NK/M:/\`N\?1?^DQ.D&>
M]8HIVZ"T`%`%2W_X^;W_`*[#_P!`6F.6R+%!`4`17/\`QZS?[A_E0..Z':/_
M`,@2P_Z]X_\`T$5F]S:?Q,NTB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_D-6O_`%[R_P#H4=0_
MB7S_`$.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_`.0]>_6;_P!'O7D5
MOC?]=6?:T?\`=X^B_P#28G2UB4%`!0!4M_\`CYO?^NP_]`6F.6R+%!`4`17/
M_'K-_N'^5`X[H=H__($L/^O>/_T$5F]S:?Q,NTB0H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_D-6
MO_7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_Y#U[]9
MO_1[UY%;XW_75GVM'_=X^B_])B=+6)04`%`%2W_X^;W_`*[#_P!`6F.6R+%!
M`4`17/\`QZS?[A_E0..Z':/_`,@2P_Z]X_\`T$5F]S:?Q,NTB0H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!E?0GPH4`%`!0`4
M`%`%.7_D-6O_`%[R_P#H4=0_B7S_`$.B/\"7K'\I%RK.<*`"@`H`*`"@`H`*
M`"@#EM#_`.0]>_6;_P!'O7D5OC?]=6?:T?\`=X^B_P#28G2UB4%`!0!4M_\`
MCYO?^NP_]`6F.6R+%!`4`17/_'K-_N'^5`X[H=H__($L/^O>/_T$5F]S:?Q,
MNTB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!
ME?0GPH4`%`!0`4`%`%.7_D-6O_7O+_Z%'4/XE\_T.B/\"7K'\I%RK.<*`"@`
MH`*`"@`H`*`"@#EM#_Y#U[]9O_1[UY%;XW_75GVM'_=X^B_])B=+6)04`%`%
M2W_X^;W_`*[#_P!`6F.6R+%!`4`17/\`QZS?[A_E0..Z':/_`,@2P_Z]X_\`
MT$5F]S:?Q,NTB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!E?0GPH4`%`!0`4`%`%.7_D-6O_`%[R_P#H4=0_B7S_`$.B/\"7
MK'\I%RK.<*`"@`H`*`"@`H`*`"@#EM#_`.0]>_6;_P!'O7D5OC?]=6?:T?\`
M=X^B_P#28G2UB4%`!0!4M_\`CYO?^NP_]`6F.6R+%!`4`17/_'K-_N'^5`X[
MH=H__($L/^O>/_T$5F]S:?Q,NTB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
4"@`H`*`"@`H`*`"@`H`*`"@#_]D`
`

#End
