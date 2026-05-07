#Version 7
#BeginDescription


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
	PropString sOverShootInside(0,sArNY,T("inside zones with overshoot"));
	PropString sOverShootOutside(1,sArNY,T("outside zones with overshoot"));
	PropString sCombineInside(2,sArNY,T("combine inside zones") + " 2 " + T("to") + " 5",1);
	PropString sCombineOutside(3,sArNY,T("combine outside zones") + "-2 " + T("to") + " -5",0);
	int nArToolZn0[] = {-1,1};
	PropInt nToolZn0(0,nArToolZn0,T("Tooling zone for zone 0"));

//	PropDouble z0_bot(0,U(20), T("Zone") + " 0: " + T("Offset") + " " + T("bottom"));
	PropDouble z1_bot(1,U(0), T("Zone") + " 1: " + T("Offset") + " " + T("bottom"));
	PropDouble z2_bot(2,U(-10), T("Zone") + " 2: " + T("Offset") + " " + T("bottom"));
	PropDouble z3_bot(3,U(-10), T("Zone") + " 3: " + T("Offset") + " " + T("bottom"));
	PropDouble z4_bot(4,U(0), T("Zone") + " 4: " + T("Offset") + " " + T("bottom"));
	PropDouble z5_bot(5,U(0), T("Zone") + " 5: " + T("Offset") + " " + T("bottom"));
	PropDouble z6_bot(6,U(80), T("Zone") + " -1: " + T("Offset") + " " + T("bottom"));
	PropDouble z7_bot(7,U(31), T("Zone") + " -2: " + T("Offset") + " " + T("bottom"));
	PropDouble z8_bot(8,U(-10), T("Zone") + " -3: " + T("Offset") + " " + T("bottom"));
	PropDouble z9_bot(9,U(0), T("Zone") + " -4: " + T("Offset") + " " + T("bottom"));
	PropDouble z10_bot(10,U(0), T("Zone") + " -5: " + T("Offset") + " " + T("bottom"));

//	PropDouble z0_left(11,U(20), T("Zone") + " 0: " + T("Offset") + " " + T("left"));
	PropDouble z1_left(12,U(0), T("Zone") + " 1: " + T("Offset") + " " + T("left"));
	PropDouble z2_left(13,U(0), T("Zone") + " 2: " + T("Offset") + " " + T("left"));
	PropDouble z3_left(14,U(0), T("Zone") + " 3: " + T("Offset") + " " + T("left"));
	PropDouble z4_left(15,U(0), T("Zone") + " 4: " + T("Offset") + " " + T("left"));
	PropDouble z5_left(16,U(0), T("Zone") + " 5: " + T("Offset") + " " + T("left"));
	PropDouble z6_left(17,U(80), T("Zone") + " -1: " + T("Offset") + " " + T("left"));
	PropDouble z7_left(18,U(31), T("Zone") + " -2: " + T("Offset") + " " + T("left"));
	PropDouble z8_left(19,U(0), T("Zone") + " -3: " + T("Offset") + " " + T("left"));
	PropDouble z9_left(20,U(0), T("Zone") + " -4: " + T("Offset") + " " + T("left"));
	PropDouble z10_left(21,U(0), T("Zone") + " -5: " + T("Offset") + " " + T("left"));

//	PropDouble z0_top(22,U(20), T("Zone") + " 0: " + T("Offset") + " " + T("top"));
	PropDouble z1_top(23,U(0), T("Zone") + " 1: " + T("Offset") + " " + T("top"));
	PropDouble z2_top(24,U(0), T("Zone") + " 2: " + T("Offset") + " " + T("top"));
	PropDouble z3_top(25,U(0), T("Zone") + " 3: " + T("Offset") + " " + T("top"));
	PropDouble z4_top(26,U(0), T("Zone") + " 4: " + T("Offset") + " " + T("top"));
	PropDouble z5_top(27,U(0), T("Zone") + " 5: " + T("Offset") + " " + T("top"));
	PropDouble z6_top(28,U(0), T("Zone") + " -1: " + T("Offset") + " " + T("top"));
	PropDouble z7_top(29,U(95), T("Zone") + " -2: " + T("Offset") + " " + T("top"));
	PropDouble z8_top(30,U(95), T("Zone") + " -3: " + T("Offset") + " " + T("top"));
	PropDouble z9_top(31,U(0), T("Zone") + " -4: " + T("Offset") + " " + T("top"));
	PropDouble z10_top(32,U(0), T("Zone") + " -5: " + T("Offset") + " " + T("top"));

//	PropDouble z0_right(33,U(20), T("Zone") + " 0: " + T("Offset") + " " + T("right"));
	PropDouble z1_right(34,U(0), T("Zone") + " 1: " + T("Offset") + " " + T("right"));
	PropDouble z2_right(35,U(0), T("Zone") + " 2: " + T("Offset") + " " + T("right"));
	PropDouble z3_right(36,U(0), T("Zone") + " 3: " + T("Offset") + " " + T("right"));
	PropDouble z4_right(37,U(0), T("Zone") + " 4: " + T("Offset") + " " + T("right"));
	PropDouble z5_right(38,U(0), T("Zone") + " 5: " + T("Offset") + " " + T("right"));
	PropDouble z6_right(39,U(80), T("Zone") + " -1: " + T("Offset") + " " + T("right"));
	PropDouble z7_right(40,U(31), T("Zone") + " -2: " + T("Offset") + " " + T("right"));
	PropDouble z8_right(41,U(0), T("Zone") + " -3: " + T("Offset") + " " + T("right"));
	PropDouble z9_right(42,U(0), T("Zone") + " -4: " + T("Offset") + " " + T("right"));
	PropDouble z10_right(43,U(0), T("Zone") + " -5: " + T("Offset") + " " + T("right"));

	double dAllBot[] = { z1_bot, z2_bot, z3_bot, z4_bot, z5_bot, z6_bot, z7_bot, z8_bot, z9_bot, z10_bot};
	double dAllLeft[] = { z1_top, z2_top, z3_top, z4_top, z5_top, z6_top, z7_top, z8_top, z9_top, z10_top};
	double dAllRight[] = { z1_right, z2_right, z3_right, z4_right, z5_right, z6_right, z7_right, z8_right, z9_right, z10_right};
	double dAllTop[] = { z1_top, z2_top, z3_top, z4_top, z5_top, z6_top, z7_top, z8_top, z9_top, z10_top};

	PropDouble dMinBot(50, U(10), T("maxmal offset from") + " " + T("bottom"));
	PropDouble dMinLeft(51, U(10), T("maxmal offset from") + " " + T("left"));
	PropDouble dMinTop(52, U(10), T("maxmal offset from") + " " + T("top"));
	PropDouble dMinRight(53, U(10), T("maxmal offset from") + " " + T("right"));

	double dAllMin[] = {dMinBot, dMinRight, dMinTop, dMinLeft};
// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		showDialog();

	}	

// declare standards
	Element el;
 	el = _Opening[0].element();
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// declare opening standards
	OpeningSF opSF = (OpeningSF) _Opening[0];
	if (!opSF.bIsValid()) return;
	CoordSys csOp;
	Vector3d vxOp,vyOp,vzOp;

	csOp = opSF.coordSys();

	vxOp=csOp.vecX();
	vyOp=csOp.vecY();
	vzOp=csOp.vecZ();

// set some ints
	int nOverShootInside = _kNoOverShoot;
	if (sOverShootInside == sArNY[1]) nOverShootInside =_kOverShoot;

	int nOverShootOutside = _kNoOverShoot;
	if (sOverShootOutside == sArNY[1]) nOverShootOutside =_kOverShoot;

	int nCombineInside= FALSE;
	if (sCombineInside== sArNY[1]) nCombineInside=TRUE;

	int nCombineOutside= FALSE;
	if (sCombineOutside== sArNY[1]) nCombineOutside=TRUE;

// get shape
	PLine plOp= opSF.plShape();
	Point3d pOp[] = plOp.vertexPoints(TRUE);
	

// _Pt0 is always on left side and vxOp is always aligned with element x
	if (!vxOp.isCodirectionalTo(vx)){
		pOp.swap(0,1);
		pOp.swap(2,3);
		vxOp = - vxOp;
	}
	for (int i = 0; i < pOp.length(); i++) pOp[i].vis(i);
	_Pt0 = pOp[0];
vxOp.vis(_Pt0,1);
vyOp.vis(_Pt0,3);
vzOp.vis(_Pt0,150);

// collect normal vectors between opening vertices,
	Vector3d vxN[0], vyN[0];
	for (int i = 0; i < pOp.length(); i++){
		int n = i+1;
		if (i == pOp.length()-1) n = 0;
		vxN.append(pOp[n] - pOp[i]);
		vxN[vxN.length() -1].normalize();
		vyN.append(vz.crossProduct(vxN[vxN.length() -1]));
		vxN[vxN.length() -1].vis(pOp[i],i);
		vyN[vxN.length() -1].vis(pOp[i],i);
	}

// find max zone inside and outside
	int nMaxZnInside, nMaxZnOutside;
	double dDepthInside, dDepthOutside;
	for (int z = 1; z <= 10; z++)	{
		if (el.zone(z).dH() > 0) {
			if (z < 6){
				nMaxZnInside++;
				dDepthInside = dDepthInside + el.zone(z).dH();
			}
			else{
				nMaxZnOutside++;
				dDepthOutside = dDepthOutside + el.zone(5-z).dH();
			}
		}
	}

// offset points for each zone
	for (int z = 1; z <= 10; z++){
		int nZone = z;
		int nOverShoot = nOverShootInside;
		if ( z > 5) {
			nZone = 5 - z;
			nOverShoot = nOverShootOutside;
		}

		Point3d pOffset[0];
		if (el.zone(nZone).dH() > 0) {
			double dxN[0];
			dxN.append(dAllBot[z]);
			dxN.append(dAllRight[z]);
			dxN.append(dAllTop[z]);
			dxN.append(dAllLeft[z]);

		// find offsetted points
			for (int i = 0; i < pOp.length(); i++){
				int n = i-1;
				if (i == 0 ) n = pOp.length()-1;
				Line lnxN(pOp[i] + vyN[i] * dxN[i], vxN[i]);
				Plane pnyN(pOp[n], vyN[n]);
				pOffset.append(lnxN.intersect(pnyN, dxN[n]));
			}//next i

		// loop over all offseted points
			for (int i = 0; i < pOffset.length(); i++){
				pOffset[i].vis(i);
				int n = i+1;
				if (i == pOffset.length()-1) n = 0;

			// find distance to edge of envelope at zone
				Point3d pAtEdge[] = el.plEnvelope(el.zone(nZone).ptOrg()).intersectPoints(pOffset[i], vyN[i]);
				pAtEdge = Line(pOffset[i], vyN[i]).orderPoints(pAtEdge);
				pAtEdge[0].vis(i);
				double dDistToEdge = vyN[i].dotProduct(pOffset[i] - pAtEdge[0]);

			// do elemtooling if within valid range
				if (dAllMin[i] <= dDistToEdge) {
					ElemSaw saw0;
					// combine saw inside
					if (nZone > 1 && nCombineInside && z == nMaxZnInside){
						saw0 = ElemSaw( nZone, pOffset[i], pOffset[n], dDepthInside, 1, _kRight, _kTurnAgainstCourse, nOverShoot);
						el.addTool(saw0);
					}
				// combine saw outside
					else if (nZone < -1 && nCombineOutside && z == nMaxZnOutside){
						saw0 = ElemSaw( nZone, pOffset[i], pOffset[n], dDepthOutside, 1, _kRight, _kTurnAgainstCourse, nOverShoot);
						el.addTool(saw0);
					}
				// single saw every zone != 1 && -1
					else if ((nZone > 1 && !nCombineInside) || (nZone < -1 && !nCombineOutside)){
						saw0 = ElemSaw( nZone, pOffset[i], pOffset[n], el.zone(nZone).dH(), 1, _kRight, _kTurnAgainstCourse, nOverShoot);
						el.addTool(saw0);
					}
				// saw zone 0 in zone nToolZn0
					else if (nZone == nToolZn0){
						saw0 = ElemSaw( nZone, pOffset[i], pOffset[n], el.zone(0).dH(), 1, _kRight, _kTurnAgainstCourse, nOverShoot);
						el.addTool(saw0);
					}

				}
			}// next i
		}// end if dH

	}//next z


assignToElementGroup(el,TRUE,0,'E');













#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`28!,P,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`+DTZPD!LDGTI-V$W8K07>W=YF3DY'M4J1*EW+U66%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`5)`LE\JL`0!_2IZD/60DENL<,I(7.<KCL*+`U9$]LX>
M!2!C`QBFMBEL2TQA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,9/F5E"Y!R?RI"L,2-P'#;2
M&?=U[46"Q*``,``#VIC%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
EH`*`"@`H`*`"@`H`*`'Q?ZU/]X4`:-`!0`4`%`!0`4`%`'__V0``
`

#End
