#Version 8
#BeginDescription
Version 1.3   04.08.2009   th@hsbCAD.de
EN catalog based insertion enabled
Version 1.2   18.06.2008   th@hsbCAD.de
EN   tolerance added to avoid very small conversions
DE   Toleranz ergänzt um sehr kleine Konvertierungsresulatate zu vermeiden
Version 1.1   19.05.2008   th@hsbCAD.de
EN   the base point will be projected to the element level if the UCS-Z
    is parallel to the WCS-Z
DE   der Basispunkt wird auf die Höhe der Eementgrundriss-Linie projiziert, wenn
   die Z-Achse des aktuellen BKS parallel mit Z-Welt ist
Version 1.0   17.05.2008   th@hsbCAD.de
EN   creates a sheeting distribution along a set splitting points
   - the distribution will be generated starting from a base point in all 4 directions
   - additional split points can be added in preview mode
   - the distribution can be derived from the zone contour (no generation process
     required)
     or from existing sheets
   - existing sheets can merged to create an entire new distribution
   - alternatively the sheets can be converted to beams
   - use the context commands to access the generation or to add a split point
DE   erzeugt eine Plattenverteilung einer Zone entlang frei wählbaren Teilungs-
      punkten
   - die Verteilungwird ausgehend von einem Startpunkt in alle 4 Richtungen
     vorgenommen
   - zusätzliche Teilungspunkte können im Vorschaumodus hinzugefügt werden
   - die Verteilung kann von der Kontur der Zone oder von bereits generierten Platten
     abgeleitet werden
   - bereits existierende PLatten können vereinigt werden um eine neue Verteilung
     zu erzeugen
   - alternativ kann die Auswahl in Stäbe konvertiert werden
   - die Konvertierung / Aufteilung ist ebenso wie das Hinzufügen weiterer Teilungs-
     punkte über das  Kontextmenü zugänglich





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};

	String sArComposeFrom[] = {  T("|Zone contour|"), T("|Generated sheets|")};
	PropString sComposeFrom(0, sArComposeFrom, T("|Compose from|"));	
	PropDouble dMergeGap(0, U(10), T("|Merge Gap|"));
	String sArConvertTo[] = {  T("|Beam|"), T("|Sheet|")};
	PropString sConvertTo(5, sArConvertTo, T("|Convert to|"));		
	
	PropDouble dWidth(1, U(1250), T("|Width|"));	
	PropDouble dLength(2, U(3000), T("|Length|"));		
	PropDouble dThick(3, U(10), T("|Thickness|"));	
	PropDouble dGap(4, U(10), T("|Gap|"));		

	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0, nArZn, T("|Zone|"));

	PropString sMat(1, "", T("|Material|"));
	PropString sLab(2, "", T("|Label|"));
	PropString sSub(3, "", T("|Subabel|"));
	PropString sGrade(4, "", T("|Grade|"));		


// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();		
		_Element.append(getElement());
		_Pt0 = getPoint(T("Select first distribution point"));
		if (_ZU.isParallelTo(_ZW))_Pt0 = _Pt0 - _ZW * _ZW.dotProduct(_Pt0-_Element[0].ptOrg());
		while (1) 
		{
			PrPoint ssP("\n" + T("|Select additional distribution point (optional)")); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point	
			else // no proper selection
				break; // out of infinite while	
		}		
	}	
//end on insert________________________________________________________________________________


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	
	assignToElementGroup(el, TRUE,0, 'E');

// on creation set properties from execute key if applicable
	// set properties from catalog
	if (_kExecuteKey != "")
		setPropValuesFromCatalog(_kExecuteKey);
		
// add triggers
	String sTrigger[] = {T("|Generate beams/sheets|"), T("|Add Split Points|")};//T("Add Point"), T("Remove Point")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// trigger1: add split points
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 	
	{
		while (1) 
		{
			PrPoint ssP("\n" + T("|Select Split Point|")); 
			if (ssP.go()==_kOk)
				_PtG.append(ssP.value()); // retrieve the selected point
			else
				break;
		}
	}
		
// relocate _Pt0 and all grips
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0-el.zone(nZn).ptOrg());
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i]-el.zone(nZn).ptOrg());


//ints
	int nComposeFrom = sArComposeFrom.find(sComposeFrom);
	int nConvertTo = sArConvertTo.find(sConvertTo);
	

	
// collect sheet profile from zone
	PlaneProfile pp(el.zone(nZn).coordSys());
	// compoise from Generated sheets
	if (nComposeFrom)
	{
		Sheet sh[0];
		sh = el.sheet(nZn);
		
		for (int i = 0; i < sh.length(); i++)
		{
			pp.joinRing(sh[i].plEnvelope(),_kAdd);
			pp.shrink(-abs(dMergeGap)/2);
			pp.shrink(abs(dMergeGap)/2);
			
			PLine plOp[0];
			plOp = sh[i].plOpenings();
			for (int o = 0; o < plOp.length(); o++)
				pp.joinRing(plOp[o],_kSubtract);	
		}// next o
	}// next i
	// compose from zone contour
	else
		pp = el.profNetto(nZn);
		
	pp.vis(6);
	
// element zone length
	LineSeg lsMinMax = pp.extentInDir(vx);
	double dElLength = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	double dElHeight = abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		
// store and order distribution points
	Point3d pt[0];
	for (int i = 0; i < pt.length(); i++)
		pt[i].vis(i);

// the standard contour
	PlaneProfile ppSh[0];
	PLine plSh(el.zone(nZn).coordSys().vecZ());
	


// distribute to left
	Point3d ptStart, ptEnd;
	ptStart = _Pt0-vx * dGap;
	int nCnt;// limit looping to 1000
	
	Vector3d  vxDistr = -vx;
	ptEnd = ptOrg;
	pt.append(ptOrg);
	pt.append(_PtG);		

	for (int d = 0; d < 2; d++)
	{
		// swap direction
		if (d==1)
		{
			vxDistr = vx;	
			ptEnd = ptOrg + vx * dElLength;
			ptStart = _Pt0;
			pt = _PtG;
			pt.append(ptEnd);
		}
		pt = Line(_Pt0,vxDistr ).orderPoints(pt);
		
		for (int i = 0; i < pt.length(); i++)	
		{	
			while (vxDistr.dotProduct(ptEnd - ptStart)>0 && nCnt < 10)
			{		
				if (vxDistr.dotProduct(pt[i] - ptStart) >= dWidth)
				{
					plSh.createRectangle(LineSeg(ptStart , ptStart  + vxDistr * dWidth + vy * dLength), vxDistr, vy);
					//plSh.transformBy(ptStart - plSh.coordSys().ptOrg());
					ptStart = ptStart + vxDistr * (dWidth + dGap);
					PlaneProfile ppX(el.zone(nZn).coordSys());
					ppX.joinRing(plSh,_kAdd);	
					ppSh.append(ppX);
				}
				else if (vxDistr.dotProduct(pt[i] - ptStart) >= 0)
				{
					plSh.createRectangle(LineSeg(ptStart , ptStart  + vxDistr * vxDistr.dotProduct(pt[i]-ptStart) + vy * dLength), vxDistr, vy);
					PlaneProfile ppX(el.zone(nZn).coordSys());
					ppX.joinRing(plSh,_kAdd);
					ppSh.append(ppX);
					ptStart = ptStart + vxDistr * (vxDistr.dotProduct(pt[i]-ptStart)+dGap);	
					break;
				}
				nCnt++;
			}	
			nCnt = 0;	
		}// next i
	}// next d

// copy ppSh's vertical
	PlaneProfile ppSh0[0],ppSh1[0];
	ppSh0 = ppSh;
	ppSh1 = ppSh;
	ptStart = _Pt0;
	ptEnd = ptOrg;
	nCnt = 0;
	while (vy.dotProduct(ptEnd - ptStart)<0 && nCnt < 100)
	{
		for (int i = 0; i < ppSh0.length(); i++)
		{
			ppSh0[i].transformBy(-vy * (dLength + dGap));	
			ppSh.append(ppSh0[i]);
		}
		ptStart = ptStart - vy * (dLength+dGap);
		nCnt++;
	}
		
	//ppShBackUp.transformBy(vy* (vy.dotProduct(_Pt0 - ptStart) - dLength));
	ptStart = _Pt0;
	ptEnd = ptOrg + vy * dElHeight;
	nCnt = 0;	

	while (vy.dotProduct(ptEnd - ptStart)>0 && nCnt < 100)
	{
		for (int i = 0; i < ppSh1.length(); i++)
		{
			ppSh1[i].transformBy(vy * (dLength + dGap));	
			ppSh.append(ppSh1[i]);
		}
		ptStart = ptStart + vy * (dLength+dGap);
		nCnt++;
	}

// Display
	Display dp(1);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);		
	PLine plCirc0(vz),plCirc1(vz);
	plCirc0.createCircle(_Pt0,vz, U(50) );
	plCirc1.createCircle(_Pt0,vz, U(45) );		
	PlaneProfile ppCirc(plCirc0);
	ppCirc.joinRing(plCirc1,_kSubtract);
	dp.draw(ppCirc,_kDrawFilled);
	
	PLine plCr(vz);
	plCr.addVertex(_Pt0 - (vx+vy) * U(2.5));
	plCr.addVertex(_Pt0 - (vx-vy) * U(60));	
	plCr.addVertex(_Pt0 + (vx+vy) * U(2.5));
	plCr.addVertex(_Pt0 + (vx-vy) * U(60));
	plCr.close();	
	dp.draw(PlaneProfile(plCr),_kDrawFilled);
	CoordSys csRot;
	csRot.setToRotation(90,vz,_Pt0);
	plCr.transformBy(csRot);
	dp.draw(PlaneProfile(plCr),_kDrawFilled);

	Display dpPlan(1);
	dpPlan.addViewDirection(vy);
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(_Pt0, vx, vy, vz, _Pt0, vx, -vz, vy);
	plCr.transformBy(csTrans);
	dpPlan.draw(PlaneProfile(plCr),_kDrawFilled);
	csRot.setToRotation(90,vy,_Pt0);
	plCr.transformBy(csRot);
	dpPlan.draw(PlaneProfile(plCr),_kDrawFilled);
			
// calc valid ppSh
	dp.color(253);
	for (int i = 0; i < ppSh.length(); i++)
	{	
		ppSh[i].intersectWith(pp);		
		PLine pl[] = ppSh[i].allRings();
		int nIsOp[] = ppSh[i].ringIsOpening();

		Body bd;
		for (int r = 0; r < pl.length(); r++)
			if (!nIsOp[r])
				bd.addPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));	
		for (int r = 0; r < pl.length(); r++)
			if (nIsOp[r])
				bd.subPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));
		dp.draw(bd);
	}
	
	
// convert
	// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Sheet sh[0];
		sh = el.sheet(nZn);
		// erase all existing sheets
		for (int i = 0; i < sh.length(); i++)
			sh[i].dbErase();

		// loop all ppSh's
		for (int i = 0; i < ppSh.length(); i++)
		{
			// do not perform for very small sheets
			if (ppSh[i].area()> (U(1)*U(1)))
			{
				if (nConvertTo)// sheets
				{
					Sheet shNew;
					shNew.dbCreate(ppSh[i], dThick,1);
					shNew.assignToElementGroup(el, TRUE, nZn, 'Z');
					shNew.setMaterial(sMat);
					shNew.setLabel(sLab);
					shNew.setSubLabel(sSub);							
					shNew.setGrade(sGrade);			
					shNew.setColor(el.zone(nZn).color());
				}
				else // beams
				{
					PLine pl[0];
					pl = ppSh[i].allRings();
					int nIsOp[] = ppSh[i].ringIsOpening();
					Body bd;
					for (int r = 0; r < pl.length(); r++)
						if (!nIsOp[r])
							bd.addPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));	
					for (int r = 0; r < pl.length(); r++)
						if (nIsOp[r])
							bd.subPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));				
					
					Beam bmNew;
					bmNew.dbCreate(bd, vy, -vx, vz);
					bmNew.assignToElementGroup(el, TRUE, nZn, 'Z');
					bmNew.setMaterial(sMat);
					bmNew.setLabel(sLab);
					bmNew.setSubLabel(sSub);							
					bmNew.setGrade(sGrade);			
					bmNew.setColor(el.zone(nZn).color());
				}
			}
		}
		eraseInstance();
		return;
	}		






#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`:P!K``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("
M`@("`@,#`@(#`@("`P0#`P,#!`0$`@,$!`0$!`,$!`,!`@("`@("`@("`@,"
M`@(#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#
M`P,#`P,#`__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`2P!D`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/W\H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`Y;PIXOT7QA!K<^B7,EU'X?\4^(O"&HN]I/9B/6?
M#.HRZ;JMM&DYW31P74;P^>OR2F)I(_D9:Y<)BZ.,C6="3DL/7JX>;Y7&U2C-
MPFDGNHR5N;:5KK1H]W/N'LRX;JY92S.C&A/-LKR_-L/&-6%7FP>8X>.)PM23
MIZ0E5I253V3]^DI*%3WXR.IKJ/""@#RCXB?&[X7_``KBG_X3'Q9IMCJ,-L;B
M+P_:R#4/$5T#&7MTBT>TWSQ"<@)'-<B"WR<O,B*S+X^;9_D^14_:9GCZ6$;B
MY0IRE>M42_Y]T8WJ35U:\8M)V3:/5RS),USBI[/+<%5Q*BU&4U&U*#>RG5E:
MG#36TI)M:I,_-SXK_MW>-/$T%_I'P[TV/P+HTBE&UZYF%UXJ,",2TL5PK+9:
M(KQ</LCN98\;H[I#S7X]G/BGF./G4P7#.">'C)-+$U8JIB%%.\JD*:;HT8I+
M6=5U5&-Y/D=G']4RGPWP&!C3Q?$.+5>46KX>E)PH7>D82FTJM5WVC35-RDE%
M<ZNI?"\MYK_BN]NM0C;4/$.HW4QEO=8U&\DDCDE8GS)KG5+R1Y+V48RWE><0
M"-S`\5\G@^%\WSRI]>S"M6KSK2M*K.I>-^9W4L7/VD')735+#PQ$DI*+4)7B
MOI,;Q+E&1TU@\'3HX:%&*<:486ELK<N%AR32=K>TKRH)M7BYQ]XZFR\!QM>V
M_P#;%Z]^-@ECLXH/L.G*\8C=S-`SRR:A#Y@<)YT@W+P\:!C&GZ#@>&LGRW!5
M\6U#%K#2IP=&DI4Z$I5.9\E27/+$5Y4Y)/\`?5I48<TU"%2#4'^=9AQ9F>.J
MPHTN;#>T4FJM22J5E&.B=.*A"A0YHNS=*DJDFHMU%-<QZ=::?:V4,=O!#''#
M$"L4*(J0Q`G+".)1M0%LGZDXZFIK8^O5480MAZ4=(PI+D22V5H\J27:*BG9.
M2;29XZI+F<ZDI5JDM92FW.3?=N5VWYMMK966A=KA-2@"`S+G!,L6!WPM_-DX
M]!QS[@=Q7LN,G"E)+W8TJMWT3>7T++U=FTEK9-VLFUR)I.2V;E&R]*\_R_R[
MB:;_`,>[?]=I?_0J,\_WRG_UYI_^W!@_X4O\<OT-"O&.L*`.)\1?\C/X%_Z_
M]9_]-,E:TOBI_P"*K_Z@XX_3^#_^3?>,7_8LX>_]:S*#MJR/S`Q[O6K6WDDM
M;:.?4M0C"C[!IZ":5&<X1;F9F6WL`1EMUU-",`XR<`XRK1BW&*=2<?L05WY7
M>D8_]O-'UN5<&YEC:&&S+,*V&X;R&NYM9GFE1X>A.%-7G+"8>,:F/S.47:'L
M\LPF+G[224U"*G.%5K+6M1C3[=??V/"Q)DL='8/=&(@CR9M8F0,A(VDM9P6S
MH=P2=L+)4\E:HESS]BNL:>]NSJ-77_;D8M=)/<].GG'!O#=>K_8>1_ZV8RE%
M1HYEGT'3P<*T6G]8P^08>JZ4XP?,J<,WQN98?$05.>(RZE>IAB[IEA9V'G16
M=O'`K$&0J,R3.L]R@DGF8F2>7:H!>1F8XY->G7HTZ-"@J4%"[N[;MO#85MMO
M5N[;NV]SX_,\_P`YX@Q7UC.,QK8Z="+A1C.25'#T_:U7[+"X>"C0PM%/54</
M3I4HO:"-6N0\\BG_`-3-_P!<I/\`T`UT83_>L-_U]I_^EHBK_#J?X9?DS+O?
M^0?_`,"E_E/7T&3?\CJG_P!>\/\`^ZYP8O\`W.7^*I_[D-FOESTC]WJ_=#XH
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`^>?V<_P#D#_%?_LX;XX?^IUJ-?/\`#O\`!S7_`+&V9?\`J3,_8/&3_D8\
M`_\`9O\`@K_U1X<ZOXG_`!Q^&OPAMDD\:>(([:_GBDEL=!L(GU'7;X1J&'E6
M%OG[-&WW5N+Q[6W+?+YH/%;YSQ!E'#]!5LTQL,-S)^SIZSK5;;JG2C><DFTG
M*RA!R7/**=S\URG(\TSNLZ.6X2=?EMSSTC2I7V]I4E:$=$VHWYY)/DC)JQ^:
M?Q8_;G^('BB6^T[X>QQ>`O#9!1-1=8;CQ5/!L*22W&HRR/::0C$A@+2(2PD?
M\?;=OQO.?%#-LRKO!\,85X.CK:O4C"IB912]Z?*W*AAZ<;MRE+VG+&*J.K37
M-%?J^4^'.69=1CBN(<2L555OW-.4H8>+O[L.9*-:O.5DHQC[/F;<%3J.TG\0
MI/K'B:\N[RV2\UF]NKJ6>^U>_G=;::YGE9KFZN=1N6:6_N#,S/((5F=P6<M@
M$U\Q@.%,TSBM4QV.J5,3*K-NI6=2T)3NHRY\544E4<9-1<<-"O>\5&<5*+/H
M,?Q1E>2T:>$PL:>%C2BE3I*%YJ%KQY,+!Q=-25VI8B5"SOS1DTT=II7P^CD$
M4VNS'4)8Y-Z6L1\G1T`'R9M"GF7K*Y+"2>0JXVH4"CG[7"Y/D^4T8TI)8NI'
M6=&,90H*2U2E>;G5DI<R;Q$Y<B:Y:4.7V9^?YAQ+F>8593HWPD&N6-63C*OR
M[/E:BJ=&+5O=HPBVTW*I)OF/2+:QMK.**&&-4C@4+%&JJL<0!W`11J`J`,21
M@<;CCJ<]%?'UZ_NZ4::7*H4TH+D2Y5&T;>[RV3BK1=E=.RMX4:48MRDW4FW=
MRFW)\V[;;N[WUN[M:ZZL@E_Y"EK_`->TW\Z]'#_\D[F'_850_)G-/_?Z'_7N
M?YE]G5"!R6/15!9CVS@=%S@;C@#(R:\6%*<TY*T81WE)I176UW\4K:J$;S:3
MY8NQV.2C9=>B6_X;+S=DNK0WYSDLPB11GC:6`'=F;*J,9X`/3.[M5I4H\L(0
M=>I)I:\RC=Z*,81M.3O:TG)7NU[.Z4A>]JV^2*]+Z=6W=)>5GWYNA4$T.5AA
M1AN>.4R%&5'"W$08AV&97WNO//!SGIGUG@L;3IRQ6+FHJ,*E&-/FBYP;PU64
M8NG%VHP4*<K*R::4>3XG'E5:BY*E23WC)RLTFE4BF^9_$[R7R=[[7--_X]V_
MZ[2_^A5GGG^^4_\`KS3_`/;BL'_"E_CE^AH5XQUA0!YMXDU2W?Q7X2M;$KJ%
M]87FJ&>SMI(P87ETR9(XIYY&$4$@V.[1L_F!%+"-LJ'4*\54C3IIU:D956XQ
MV7^Q8R/O3=H1:OS<KESN*DXQE:Q^Z\$\*YA1\-?$O,\\_P",=R+.,OR..&Q^
M,IU7[>%#B?)ZM2KA<'2C/&XJC*\*%+$TJ'U%XJI"C6Q=!*K4I=.MCJ^I1O\`
MVO=#3H)5V'3=&G8MY9'*W.KRV\<[.<X/V5+7;C`=P23@H5:B?M9>S3^Q3?3S
MFTI?^`J-N[/BZF=<)<-XBC_JGE<N(,9A)*:S?B##0C'VL7[LL)D5'%8C`QIQ
MM>/]J5LT]IS<SP^'E&,5L6=C9Z=`MK8VT-I`I+"*"-8U+G&Z1@H&^5B,L[99
MCRQ)YK6$(4H\M.*A%=$K?/S?=[L^1S?.LWS_`!L\RSO,L1FF.FE%UL35G5FH
M0OR4H<S:IT::?+2HTU&E2C:%.$8I)6JL\PJP?ZR7\?\`TINJ[\7_``</\O\`
MU%PAA2^.I_7_`"\JEJN`W(I_]3-_URD_]`-=&$_WK#?]?:?_`*6B*O\`#J?X
M9?DS+O?^0?\`\"E_E/7T&3?\CJG_`->\/_[KG!B_]SE_BJ?^Y#9KY<](_=ZO
MW0^*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`\;^*_QY^&WP<LS)XLUI'UAX5FL?"VE>5?>(K]'<I'*ECYJ+96I*RD75
M[);0MY$BH[RJ(V\/.^(\GX>H>VS/%QHR:O3H1:EB*NMOW=%-2DKZ.;M3B_BG
M$]C)\@S3/*RHY=A95(Q=IU9)QH4M+_O*K7+%VU45><OLQ9^0=S^U;\1H+;QC
MI?@343X*T#6OB9\1/&LMU;I;G7W'BSQ+=ZO':7FJ3[X[*"SAEBCS9K`68RM)
M*Z,B1?AF+X\SR4JV!X=@\)#&8G$XUU.6$\1R8FJZR4N92I4(4H->UG>25G+V
ML8)G]4<>\%Y/#%<'8S/9K%3PG!7"6$5/FG"ASX?)Z%)N*BXU:TJDE^[A9-Z1
M]G*3/GU;K6O%FI75U$UYKMY-/OU+7-2NYGM_/D8AY;G4+@R3ZA,"KLRPB1F5
M2RL5!9?+P'#&9YYB7B\PQ-3&2DU[6K.K)Q33MRSQ-52=24)6BX8:%:+4H*%6
M/,FOBLPXERS(L,L-@Z%/!QBG[*E&E%3:WYH8:FXJG&2U4\1.DTU+GIMJS[+3
M/`,"1-<ZU,VJRJDCK;R((-+AVG='Y5E&3Y\BH"#).T@8/\NUEWG[K+\HR;+9
M4\+*$<74J5(1E3C'DP\/>27[MMRJ2C?DYL3.K43C>5-7:?YYF7$F:8]NI2E+
M"0A%VJ-\V(EIK^\24:49/WN7#PIQULI-)6[D01V["WC4+#!97,<,8XCB2%+'
MR4CC'RHD?F.%`'`->Y3Q$ZN$HU+*G?$X&*4$HJ,6\?"459+EC*-*FI1C:-HI
M**BDCYR4+59W;DW"M)N3;;E^XES-N]W>4G=W=VVVWJ;-?,'H#&<+@<LW\*+@
ML0.^,@!?<D#ISS6D*4IINZA3CHYRNHI]M$VY=5&*E)I-I63:ER4;+=]$M_\`
M@+S=EYE&2,F^@E=A$JVTYP&'1'A4[G(X!$W;D;>&YX]G#UE#)\9AZ--UY2Q6
M'5W%[RIUY+DA%MR<71O[UU)2M*&COR3@WBZ,Y2Y%&E4T3[2@G=O:_/TU5M):
MZ>R_#?X*>._B5*7T'2QI^CI*([KQ%K"RVVG(P=DD6`;3+J-S%MRT,8#!7C8D
M+(K'TL%POCL7R5,?4^JTHVM3M^\4=VHPMR4]+/K9NSC=-'/6S*A1O&A'VDOY
MOLW\WO+^M;'NWQ+_`&=/"OPS^&0U:YNKGQ%XG;6M.MY=1N=UO8V\,_VIV@L]
M-C<Q_*$1#-+N9]F_;&3M7U\YP6'R;(<=5RZ'U;$1C1C[:+?M;2Q%*,O?;<DI
M)M632L[')A*U3%XVC"N^>G>3Y';ETA)K166C2?JCX6TDDZ#X+8DEF\(Z&S,3
MDEFBTQF9B>K%B22>I-?*X:4I8'-G)N3>85;MN[_W/&=6>G-*-;"I+E2H1T6G
M_+VB7]-_X]V_Z[2_^A5&>?[Y3_Z\T_\`VXK!_P`*7^.7Z%";Q!:^>;+3(I=8
MO59DEAL&B,%HR;-_VZ^ED6"U*AU/EEVE/\$3$8KY]UX\W)23K36C4;6C:WQ2
M;48VOM=R[)GZ+@^`LRC@89OQ)BJ/!^35(0J4*^9QKQQ.-C4]HJ?]FY=1I5,=
MC%-TII5U1IX&#2=?&48M2$&FZC>RM+JU^T5OM"Q:5I,L]K;J.2S7>HKY=W>R
M<J!Y?V2+:N&A?<30J=2;O5G:*VA!M+_MZ>DI/TY(]XLJ7$?#V286EAN%,BCB
M,PC)RK9WGE'#XS%2:Y5&&!RF7UC*\NI64I2=?^UL:JDE.CCZ"A&)@ZQ:6MCX
M@\!6ME;06EO%?:R(X+>)(8D_XE,F=L<:@`GN<<]ZZJ$(TW2C"*A&,JMDDDO]
MQQW1'T619KF>=<%>-&8YQF&)S3'U\MX==3$8NM4Q%:=N+,HMS5*LI3:CM%7M
M%:))'?5!^0A0`4`58/\`62_C_P"E-U7?B_X.'^7_`*BX0PI?'4_K_EY5+5<!
MN13_`.IF_P"N4G_H!KHPG^]8;_K[3_\`2T15_AU/\,OR9EWO_(/_`.!2_P`I
MZ^@R;_D=4_\`KWA__=<X,7_N<O\`%4_]R&S7RYZ1^[U?NA\4%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%#5-5TO0].O-7UK4;#1])TZ"2ZU#
M4]4O+?3].L+6(;I;F\O;N2.&U@1>6DD=54=2*SJU:5"G.K6J1HTJ:<I3G)0A
M&*W<I2:44NK;21UX'`8[,\9ALNRS!5\PQ^+G&EA\-AJ-2OB*U63M&G1HTHSJ
M5)R>D80C*3>R+]:'(%`!0`4`>)_%;]H'X9_!^T8^)M;BNM:(_P!&\+:+);7_
M`(AF)5BCRV(G0:=:DHP^T7CP1DJRH7<;:\'.^)LEX>H^TS/&0IU+>Y0@U/$5
M-[<E%/FY=+>TERTT[*4TVK^UD_#V;9Y55/+\)*<%\5:2<*%.UK\U5KEYE>_)
M'FJ-7<8-)V_-'XI_MP_$KQK9WNC^%8+3X>:)/)*KWFG7$EQXDFL&5HUMYM;F
MV)I^X,KM+8P6TRLH59]FX2?C.;^*&=YM[7!9#@GE\).256/[[%>R^'FORJG0
M<DTY2BI2I-KDK)QYW^LY7X<Y/E?LL5G6+6.G!1;I2_=8;VGQ<MK^TK)-6C%N
M*J)/GI-/D7QI$^L^);Z26U6XU.::5FO=<U.6Z:Q$IR2TUXRO-J$K.,$0YSN5
MA)M8LO@Y=PGF.:U5BL=5GB7)\U2K5JR5+3649XBI[^)FFFIT\)S^ZU.-=)MQ
M]?,>*<NRBD\/A80PR@K4Z-.G'VKOHG##PM"A&SO&>)Y/>3C*BVDI;O@WP78W
MG]IW&JYOY+76-3LS!,[-IJ26]VT;3P6.2"[,DF?-=P%=<#<NX_89;@LLRZA4
MJ2H_6ZD<17H4Z52-\-"&'FH1E[*JZEW*,DU[5UVN6UU)\YV>,&<9CB<QX-IT
MJGU2%7@KA*O*I!VQ$I5\HHSE%U::A9)_\^HTDV[VY;17L$%I!;*JQHH"@!1M
M`"!<8"*!A0,<=3VSQ77B,=7KI0O[.E%64(:1MM:RLK6TY8J,.J@KN_XS"C&#
M<M93>KE+5W]7K>_5WEW;)9_]3-_URD_]`-983_>L-_U]I_\`I:*J_P`.I_AE
M^3*,N3<R!06)@NXP%&<.\>G[%)Z+G:W)(&%)S@&O7P]H9?1<Y*$8XC!U&Y.W
MN4ZF9<\DMY<O-%-14I7E&*3<DGR3_CS23;Y*L;+NXX?E797L][+1N]DR]AVQ
MN/E@D#:I&\Y.`I?L3G&$Y!QAO7R8**G&G0I/$U7I'W6US?W*:UE9KW>>ZDOB
MI*]EU.ZC><O916^J6GG+9>=MGM(]A^&_P-\>_$:6&72M)?2M`9AYWB'5HVMK
M(J%R/LD+%9KY\F/)1<!)!(N\<'ZC`<+8O%\M7,:LL-36U/>M;?9IPIK:RU:U
M3BFK'FU\RI4;PP\5.2^UM'\-9/[O5W/NCX>?LL^`/!<\>I:T7\;ZQ$I6.;6K
M*UCTJW8.'6:VT?\`?*D^`48RSS(RXRFY0U?:8'+,'EU/V>%HJ+;3E)MN4FK\
MK;;?PIM1M;E3=OBDWX];$UJ\KU)7Y=$EHDNMDN]E?O9=E;Z7CCC@CCAAC2&*
M%%CBBC58XXHXU"I'&B@!$50`%`````Z5WF&WE8^=?VI/^27'_L8M(_\`0+VO
MF^+?^2>S#_N!_P"I-$]#*_\`?J'_`&__`.FYGXY:=K<;:'X.M=(@;5[V#PIH
ML$R02+%96<T4.G!TO]196CMV5UV-%&L\X8_ZG`8K^?4<7RX3,Z-"E.O5ECZL
MO=35*,?JV+BW.LU[.+5W)4TY59*,G&#2;7ZI@^!:U..$S3B[,J7!F3O#TW!X
MNFZN;8Q3G2G!9;DD9T\9B8SC:2Q>(>"RN*<54S&%2=*G4O6&CSWT2OK%Z\\:
M2.?[-LFFLM.WDC?]I"RF;45!P`LSB(XSY`)X,YHUIXJD\54C*2HT_<I*4*:^
M+1WDY5+;<TN6,M_9QV-,'Q;EF14,3A^"LF6`G.K.*SC-5ALPSCDB[0EA+X>.
M#R>4U[TG@J57&TG+V2S2M"/-/J888;:)(+>*."&)0D4,,:Q11J.BI&@"HH]`
M`*\])12C%**CLDK)>B6Q\IB\7B\=B:V,QV*K8S&8B3G5KUZDZM:K-[SJ5:DI
M3G)]92DV^Y+3.<XGQ%_R,_@7_K_UG_TTR5K2^*G_`(JO_J#CC]/X/_Y-]XQ?
M]BSA[_UK,H.VK(_,`H`*`*L'^LE_'_TINJ[\7_!P_P`O_47"&%+XZG]?\O*I
M:K@-R*?_`%,W_7*3_P!`-=&$_P!ZPW_7VG_Z6B*O\.I_AE^3,N]_Y!__``*7
M^4]?09-_R.J?_7O#_P#NN<&+_P!SE_BJ?^Y#9KY<](_=ZOW0^*"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#YY_:Q_P"3<OB[_P!BE<?^E5I7
MS_%7_).YM_UX?_I43]@\`?\`D\OA[_V-:?\`Z:JGT-7T!^/A0!XA\2OVBOA)
M\*C=VOB;Q3;3ZY:("WA?0P-7\0&5D66.WFM+=Q%IDSQ,LBG49[)"K*=^'7=\
M_G'%.0Y#S1S+,:5"M&/,J$6ZF(=U>/[FFI3BI;1E-1AU<DDVO;RKAS.LYY7E
M^`J5*+?+[:25.@K.TOWLW&#<?M1@Y36RBVTG^9GQ6_;;^)WC:._T[PNUO\._
M#,\<MO)_9\B3Z_/:RC8?M?B"XC4V+D#AM.BLG7<5,L@Y/XWF_B7GV<2JX;A[
M"RR[#*+4JJ4:F(Y'[O/.HU[+#*VBE'WH2=XUN9)K]8RKP]R7*HTJ^>8A8_$7
M3C3;=.AS1UY8TT_:8AI[J7NR2M*E9M/XZM8-7UZ1Y=-@DNA,TCS:SJ#3Q6(E
M)4R'S9$\V_G+N,^6",N&+E<D>%EG"&-S&7UK'3E7G7?-*I.I)4[_`&G.K).K
MB9WC--892@^5..)DVXKULSXMP.5Q^K851H1H+EC3A"+J6^RH4HM4\/&SBTZ[
MC)7:>'5DWWVG?#VQS;RZN\^J2QQJ7ANV$>G1W)+;I(-.@5`=J$1_OWN-X&YG
M!(2+[>AE^2993A3IP6.G2:<8<L%AN:*Y5/V*YHU9.+:]IBG6K*RC.-2*C4E^
M>8S/\WQTZDE/ZG&=USJ4I8CD;NX>V;O3CS)2Y,,J--/6/+=Q.ULHDCN954<+
MY@&<<>6R(IX`^;:2,]>3VKVLTKU*N6X24GR\WL](W22G"4W%*^D%)1:@O=7*
MG:ZN?/8:$88BJETYM7O=-*[?5V;N]W=F%X.^[XC_`.QK\0?^G*YKYJA_N4?^
MPK&?^E4S]B\6/^1IP7_V0G!O_JGI'9TS\M(I_P#4S?\`7*3_`-`-=&$_WK#?
M]?:?_I:(J_PZG^&7Y,VO".@7OB[QAHO@^PFMK.Z\0ZB+*"^N_,:WMG$%N?,D
MBA4O(HW=`5_&O?RG)Z.9QP[JXF5)4HQBX0A=OGJ8R:O.4HJ.E%[1G>ZVW7!B
ML7/"NIR4U)R;:;=DK1I+9)W^)=5\S]./AY^S#\/?!;6>HZK`_B[Q!`BNUWK"
M1/IEO<J>)-.TK9LA"KE=TSSLVYF.T%$B^^P.68++H\N$HJFVK2FVY3EM\4GY
MJ]E:*ULE<\.MB*U=_O9\RCM'9+T2_P"'/I&N\P"@`H`^/_VL/!D>J^#9M8UG
M7M?U/3EUO2[?3_"37<%CX6LEGM#%=375CIMK;S^(+F62VDD7^V;K4(;?[3(+
M6&`EF?X_C#!JIE&.Q%7$5IQI^Q]G1YE"C!NM0A)RC3476;7,U[>52,'*].,)
M*Y^@\)\:X_AR.&PO#V!P.49G)R=?.84'7S:IR2K5J4</B<7.O3RM4KTX^TRF
MC@L36]E'ZQB*T?<7Y?Z*B1>'?!*1HL:+X0T+"(H11F+3"<*H`&22?QKY7!Q4
M,OS2,4HQCF%5))622P>,LDELD>;CL5B<;CX8O&8BKB\5B*2G5K5JDZM6K-UJ
M+E.I4FY3G)O>4FV^K-+3?^/=O^NTO_H5+//]\I_]>:?_`+<98/\`A2_QR_0T
M*\8ZPH`XGQ%_R,_@7_K_`-9_]-,E:TOBI_XJO_J#CC]/X/\`^3?>,7_8LX>_
M]:S*#MJR/S`*`"@"K!_K)?Q_]*;JN_%_P</\O_47"&%+XZG]?\O*I:K@-R*?
M_4S?]<I/_0#71A/]ZPW_`%]I_P#I:(J_PZG^&7Y,R[W_`)!__`I?Y3U]!DW_
M`".J?_7O#_\`NN<&+_W.7^*I_P"Y#9KY<](_=ZOW0^*"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@#YY_:Q_Y-R^+O_8I7'_I5:5\_Q5_R3N;?
M]>'_`.E1/V#P!_Y/+X>_]C6G_P"FJIJ_%']HKX5?"/=;^)]?%WK2]/#6@)%J
MNO#"EA]HMEGCATX$`;3?7%J&W#:3S@SSBC).'()YGC(TZLO@H4TZE>6C::I1
MNXQT?[RIR4[VCS\S2?YWD_#F<9[-K+\)*5*/Q5IOV=&.RLZDK*4E=>Y#GG;7
MELFU^8/Q=_;/^)WCU[JT\-WLGPZ\*"-HVM-(NU&L74>XD3:AXC\F*X@9E^7R
M;$VD9!*/YWWJ_%\Y\1N(,^JSPG#]*>5X.*]Z<7'ZPU>W-5Q$K4\+#:W(X.+N
MG7G&7*OUK*>`LCR6G#$YY5CF&*?PPDI>P32^&E05ZF(FM;\ZDFK-48M7?R)"
MFL:TDM[IUG-=I(\CMJVI/);6<LI8%Y%:7_2+YRS'<45<,>6/0^7D_!>89M4C
MBL0WBJF(E=3K5)TZ51OF]^527^U5TW&2E*E3C&,HM.OS>Z>AFO&&7Y5%X2BX
MX6-"*7LZ,(5*M-*WNQIQ_P!GH-)IQ52<FXM/V-M3T#1?`-I&L5SK!&L77[J5
M/M2-'96D@`9Q:Z?'((W!8*I>='9UC4C9G!^SH9;D^3Q]@J:Q>)HRUM&"P\9K
M1N%+E<')JR]M4=:LN6*=O>@OS_'9_FF93<X5)82A)67O-UY0W2E5OS16[]G2
M]E3O*5D])/T6&WB@`"+RO\1P3W&>`!G!QD`<=:,1C<1B=*D^6"22A&ZBDK>Z
MDVWRW2:C=I/9*R2\F%&%+9>]NY/=ONWWUM?=]2>N0U,VV_X^Y_K-_P"C4KWL
M?_R*\%_W!_\`34CAH?[S5_[?_P#2D<]X.^[XC_[&OQ!_Z<KFO`H?[E'_`+"L
M9_Z53/V#Q8_Y&G!?_9"<&_\`JGI'9TS\M(I_]3-_URD_]`-=&$_WK#?]?:?_
M`*6B*O\`#J?X9?DSTCX(?\EM^'7_`&,/_M"UK[3A;X5_W!_]ZAX^9]?^W_\`
MW6/V;K[@\4*`"@`H`^<OVI/^27'_`+&+2/\`T"]KYOBW_DGLP_[@?^I-$]#*
M_P#?J'_;_P#Z;F?D=I'_`"+_`(*_[%#0?_1.F5\5A?\`<,U_[&%;_P!0\8>Q
M4_CX;_KQ'_T[1-#3?^/=O^NTO_H53GG^^4_^O-/_`-N*P?\`"E_CE^AH5XQU
MA0!Q/B+_`)&?P+_U_P"L_P#IIDK6E\5/_%5_]0<<?I_!_P#R;[QB_P"Q9P]_
MZUF4';5D?F`4`%`%6#_62_C_`.E-U7?B_P"#A_E_ZBX0PI?'4_K_`)>52U7`
M;D4_^IF_ZY2?^@&NC"?[UAO^OM/_`-+1%7^'4_PR_)F7>_\`(/\`^!2_RGKZ
M#)O^1U3_`.O>'_\`=<X,7_N<O\53_P!R&S7RYZ1^[U?NA\4%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?/_`,6?VE_A9\(HI;;6-976_$:^='%X
M5\./;ZAJR3Q85EU-Q,MOHD:R,@;[9+'*5WF&&8QLH^:S[BW(^':;>.Q<98E)
M\F&HVJ8B;2O;D3M33Z3K2IPZ*3>A]#DO"^<9[4BL%A7&A=<V(JWIT(+:_,U>
MHUUC24YK=Q2U/RL_:&_:V\??%S1=4T&R1?!G@FXA\N?0=/N?M%YJP5R5&M:P
M8(9+J$AO^/.%(+<[5,D<KQHZ_C.=>(.;\1R^IX#!RP&472K<J=6K46NE:JHJ
M%.F_=:A"*::?-5FFDOZ;\#^!LKR#Q%X0Q6,Q2QF:+'1=&[5*G3?)/^%2YG.I
M-:ISDVK/W:<&FW\VVEOK'B"XDDL8))_/#74FKZM]JM[29I6W&5&E3[3?RNS=
M551EBSR!037EY7P;C,?4>,QM1UZ4FY2K5'7A1G)^\VZLXQQ%>5D[QIPCS2:_
MVB+M&?Q6:<7X++:2PN&BJ%2%HJC35&=:"6EE2C)T**3M:52<K)/]Q+>/=:+X
M&L[.7[7J,K:O>(\7E27<7EVMJ9'>!Q9Z<)&CB(8'+/E]T:NC*2V[[["97E>5
M0ARTXXNORU'%N,%0IJG155>RHI2I1=2$H/VDG7J-\SFU.4C\XS#/LRS%RBIR
MPE"\5)1E)UJG--Q_>UGRU&HM-*G!4H)6BDXQC;J'C2.&\"JJ@6R$```#,5J>
M``,#YFZ>I]37U.&K5)XG*N:;:CBYP2N_AA/$Q2U>ME"/_@,4K**2^:J1C&GB
M;*W[I/YM4V_S?WONSH8O]5%_US3_`-!%?%8K_><3_P!?:G_I;/7I?PZ?^&/Y
M(DK`L*`,VV_X^Y_K-_Z-2O>Q_P#R*\%_W!_]-2.&A_O-7_M__P!*1SW@[Y3X
MFB(*O%XKUL.I!&WSKM[J+DC!#6\\+@C(P_J"!\_AVOJ?+LXXO%IKM?V,E_Y+
M)/3OW/V'Q7B_KO`6)5I4,7P'PG*E-2BU)8?!5,#6T3;BZ>+PF(HRC-1ES4G)
M)PE&4NSJC\L*UY-#;6EQ-/+'!#'$Y>69UBC0%2H+.Y"J,D#DCDBML/.%+$4)
MU)*G"%2FY2DU&,4IJ[;=DDN[-L/@<;F-:&!R[!U\?C<3S0HX?#4JE>O5ERM\
MM.E2C*I.5DWRQBW9-VT.D^#FL:M>_&+P(OA33H+N[&N%;/4=;EN-.T$W#06R
MAR\,$M[?0Q`%R+>W$<I"Q+<Q[FEA^FX;Q6)ERTL#A?:_PKUJLG2H0DO[1<5L
MZM6ZDVG2@Z;<)0E5IRU7T.9\'95DF'CBN,^(Z.68IRYED>6P699W*D_8)O$.
M$X99E4N:*A*CC\<LQHQE[=Y75A[.-?\`9_PM8>)M/TORO%OB"R\1:U-<SW,]
MYIFB+X>TNUCEVF/3M,TUK^^G2RM]K!)+N^O+A]Q,DIX5?O\`"T\33I6Q>(CB
M*S;;E"G[*$4]H0AS3DHQZ.<YR?671?GF>XK),7CN?A[**V3992IPI0HXG&O'
MXJI*%^;$8G$*AA:3K5;ISAA\+AZ$+)4Z2UE+I*Z3Q@H`*`/G+]J3_DEQ_P"Q
MBTC_`-`O:^;XM_Y)[,/^X'_J31/0RO\`WZA_V_\`^FYGY':1_P`B_P""O^Q0
MT'_T3IE?%87_`'#-?^QA6_\`4/&'L5/X^&_Z\1_].T30TW_CW;_KM+_Z%4YY
M_OE/_KS3_P#;BL'_``I?XY?H:%>,=84`<3XB_P"1G\"_]?\`K/\`Z:9*UI?%
M3_Q5?_4'''Z?P?\`\F^\8O\`L6</?^M9E!VU9'Y@%`!0!5@_UDOX_P#I3=5W
MXO\`@X?Y?^HN$,*7QU/Z_P"7E4M5P&Y%/_J9O^N4G_H!KHPG^]8;_K[3_P#2
MT15_AU/\,OR9EWO_`"#_`/@4O\IZ^@R;_D=4_P#KWA__`'7.#%_[G+_%4_\`
M<ALU\N>D?N]7[H?%!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!\X?%?]
MJ;X4?"NWN[>;6[?Q1XGMRT47A;PY<1WMV+A"%>/4[^(26FCK&6&];B3S\9\N
M"4J0/E<^XRR'AV,XXS&1JXR"]W"4+5*[>EE**?+1T=[UI4TTGR\TK1?TF2\)
MYUGDH/"X5TL+)ZXFM>G12UUBVN:KM:U*,VFUS<JO)?FI\5_VSOBIX_M+_3M/
MNK;X?^%[@)%+:Z!/-'JDL&23#?\`B21DN&\XY1TM$L4EC`B>-U:3S?Q[-/$;
MB7/8U\-D^&65X312J492^L0B[I>TQ<G"G1YVK1<(TIW]R-23>OZKEO`7#^2R
MHU\TKO,<2K\M.K&*H2DK7Y,+%3J5>1/WE*52-O><(I:?*UAINL:Q)&=/L9%M
M)/*D?5-05X+=HI3E9;*V=H[C4MR[BK+Y2%E`+[7#UYF5<%XC&.GBL;4O3JWJ
M3JUG.G0?VFU-7Q&)<DVY2A&A!2BW[>4'[0[,UXRPF`C/#85*-2DE"%*DHSK*
MWNI./\##*+22C.5:;B_X*G%P-;6O!%C8>&];U.ZGFU34;>T8P7=THAC@!$1"
MV=C"WE6ZGS"Q8AV#<J1N8M]7F&7Y;E>7UJ5.DL3B72DH3DH0IT%SN$_94*<5
M1IR<J;=TISYI2DZBG=/T_!C.\PS'Q;X&3E]6PTLTI<\(RE.=6U*HX^UK5&ZL
MU%222O&'+%14'%*WKT4$<%XJH,;;0\G`Z2J!@``#CC@#WYKVL3C,1B\LE.K.
M[>+6EW;^"WJVW*6NOO2=ME9))?B%*C3HXA1@K6I>7\R[62^27GJ.!`9ES@F6
M+`[X6_FR<>@XY]P.XJ7&3A2DE[L:56[Z)O+Z%EZNS:2ULF[63:::3DMFY1LO
M2O/\O\NYF3?ZJ\_Z]8O_`$39U[V#_P!YRO\`[#:O_IW%G%5_AXG_`*\Q_P#2
M:1O1?ZJ+_KFG_H(KX_%?[SB?^OM3_P!+9ZM+^'3_`,,?R1)6!84`9MM_Q]S_
M`%F_]&I7O8__`)%>"_[@_P#IJ1PT/]YJ_P#;_P#Z4CF-`O+6PE\:75[<0VEM
M#XGN"\T\BQ1H!IVFXRSD#)Z`#DG@#-?.4IQIX:M*<E&,<9B+MNR_@X4_<>.,
MHS3/)^$>69-E^(S3,,3P+ED:6'PM*=:K-_VUQ#M"FF^6.\I.T8J\I-)-FRVJ
M7]ZRQZ+8EHV&7U/5$N+*RB4CY&M[5HUN-1)ZC:((B"")^14NK.=E1AI_/.\8
MKM:-N:7RY8_WCYBEPSD>30J5^,<[5+$4Y6IY/DT\+F&8591=IPQ6,A6J9?E,
M8_#)U7C<;3J*4)Y9[K:;_84)=K[4YY=6OH`\EL]TJ):6#JAVG3["/]U;N#SY
M[>;<=C,5"A>C!T%]<PLZDG5G&M3<7+X8^^O@BM$_[SO+^]:QSYAQOC*>4XO(
M^&L#1X4R3%T)T<73P4ISQV90:?-'-<TJ/ZUBJ<E9/!4GA<K5N:&7PJ3JU*GL
MOP0_Y+;\.O\`L8?_`&A:U]WPM\*_[@_^]0_,,SZ_]O\`_NL?LW7W!XH4`%`!
M0!\Y?M2?\DN/_8Q:1_Z!>U\WQ;_R3V8?]P/_`%)HGH97_OU#_M__`--S/R.T
MC_D7_!7_`&*&@_\`HG3*^*PO^X9K_P!C"M_ZAXP]BI_'PW_7B/\`Z=HFAIO_
M`![M_P!=I?\`T*ISS_?*?_7FG_[<5@_X4O\`'+]#0KQCK"@#B?$7_(S^!?\`
MK_UG_P!-,E:TOBI_XJO_`*@XX_3^#_\`DWWC%_V+.'O_`%K,H.VK(_,`H`*`
M*L'^LE_'_P!*;JN_%_P</\O_`%%PAA2^.I_7_+RJ6JX#<BG_`-3-_P!<I/\`
MT`UT83_>L-_U]I_^EHBK_#J?X9?DS+O?^0?_`,"E_E/7T&3?\CJG_P!>\/\`
M^ZYP8O\`W.7^*I_[D-FOESTC]WJ_=#XH*`"@`H`*`"@`H`*`"@"*&5)HUD0C
M&65E#QN8Y8W:*:%VB=T\V*5'C<*S89&&>*46FKK2WIHUHUI=735GKNBZE.5&
M;A)6M9IVE'FC)*4)I349<LX.,X-Q5XR3MJ2TR`H`*`"@`H`^:OBC^U=\(?A;
M<7.E7>KS^)O$=M&Q?0O"T<6H26\V72.'4=2>:.PL)!*A$D)N'N8E^8VYW()/
MD\]XUX?X=FZ.-Q;JXN*O]6P\?:UK?WM8TJ;[1JU(2:=TFM3Z;)>$<\SV*JX/
M#*EA;V]O7E[*E?\`NZ2J5$NKITYI/1M/0_-3XL?MD_%7Q_#J%C8ZA%X`\*RR
MN/L/AZ>:#4GLVWK%:ZGXCRES<L\3%)$M5LHI^5,!!VU^/YIXA\39_.OALFA_
M96!B[2G2=JT8._*ZV+DU&@Y6]WV7LIN2]G"<V[2_5,MX%X>R.-&OFL_[2QEO
M=A45Z4IJW,J6%BG*LHW][VGM(J/ORC!*\?ENPTK6=9V-I]H;>V9HM^H:G')"
MC12'<)+&SW+/>%HLLK/Y*%MJ[OG!KS\JX)KXFG'%8V24)MMU*SJ4J-D[SE%*
MV(KNSNVXX>$91DW.I#FG#IS7C7"X*4L/A?CIJRIT>2I5O:T8R>M"@DU:UZ\W
M%KW*<DH2]#TKP#IMM):W=^&U.^@WOY]\J26X>3`!@TS`MH455!"F(LKY<NQV
MB/[2GA\GR]4XT:/URI0NJ;GRPI4Y:<\J5"DHT*;<US*<%4<OBO"HO;3_`#[%
M9QFN-]HG5^J4JUN=4W*56<5?EC4Q$VZTTHOEY7*"2]WE<'R1[V*"*``1J!MX
M!P,CMQ@`+P!T`SCGFIQ&-Q.+DY5JCES;J[MW5[MN5FW;F;M>RLM#S:=&G124
M(J-MO^!V^5O,XWQBZKX.U],_,;!"%&20/*M1N('1<C&3@9XS4Y[2F\/7J*-J
M<8UDY.RC=8JM[J;LG*SORJ\K7=K)L_4O`>45XL\"1OJ\SHZ;NWU=ZV6R\WH=
M5\[7PZQ@6IZ;6<@2KU&"J\^F[CTKN7LJ>4O_`)?/ZVK_`!1@G[%[:QG+3NH6
M=])+5_E'O/%+[*5+R;^)>J7XZ=B9TCB10H"[IH?JS&9&))/+-U.3D]:YJ-2M
M7JRE.4I^SH5DOY815"<4DE[L(KW8I))+1+H:2C"G%**4;SAZM\Z>^[>[[[F+
M-_JKS_KUB_\`1-G7U6#_`-YRO_L-J_\`IW%GFU?X>)_Z\Q_])I&]%_JHO^N:
M?^@BOC\5_O.)_P"OM3_TMGJTOX=/_#'\D25@65KJ[M;&![F\N(;2WB&7FN)4
MBB3TR[D#)Z`=3T%3*<:<7*<E",=VW9?B>AE>4YIG>-H99D^7XC-,PQ#Y:6'P
MM&I7K3?7EITXRE:.\I6Y8K6325SEH+_4[^X?^QK06L,AF+:CK,$\"I$9(]KV
MVE;H[FXD.<[;@V2@8(9ONUZN.K5JN6X.-&A*G32I?O:J45I2DER4E+VCOJ[S
M5)62:<KGTF%X>X7X=Q>,EQ?G2S3'4+J.2\.XBCB*CJ\S<X8W/'3KY5A*4;1B
MYY<L[K.;E"=&AR^T>9X3TBT;5?$]Y>+]OO[3Q'-%#=W21LT16QL7,T$"(L-M
M.3(5,L4:N555+$+7AX:A#V=2K*\ZD<56BG+96I89WC'X8R?-9RBE)I13;44?
MH_BCQ=FU+(_#O),HFL@R+,N#,!7KX+`RJP5>,\USNDL/BL74G4QN,PL%0C4A
MA<5B*N&IUYUJU*C3G59Z+72?@A%/_J9O^N4G_H!KHPG^]8;_`*^T_P#TM$5?
MX=3_``R_)GI'P0_Y+;\.O^QA_P#:%K7VG"WPK_N#_P"]0\?,^O\`V_\`^ZQ^
MS=?<'BA0`4`%`'SE^U)_R2X_]C%I'_H%[7S?%O\`R3V8?]P/_4FB>AE?^_4/
M^W__`$W,_([2/^1?\%?]BAH/_HG3*^*PO^X9K_V,*W_J'C#V*G\?#?\`7B/_
M`*=HFAIO_'NW_7:7_P!"J<\_WRG_`->:?_MQ6#_A2_QR_0T*\8ZPH`XGQ%_R
M,_@7_K_UG_TTR5K2^*G_`(JO_J#CC]/X/_Y-]XQ?]BSA[_UK,H.VK(_,`H`*
M`*L'^LE_'_TINJ[\7_!P_P`O_47"&%+XZG]?\O*I:K@-R*?_`%,W_7*3_P!`
M-=&$_P!ZPW_7VG_Z6B*O\.I_AE^3,N]_Y!__``*7^4]?09-_R.J?_7O#_P#N
MN<&+_P!SE_BJ?^Y#9KY<](_=ZOW0^*"@`H`*`"@`H`*`"@`H`^>?V6/^2*:'
M_P!C;\6?_5N>.J^?X7_Y$M#_`*_X[_U/Q)^P>.__`"<S-/\`L5<*_P#K)Y&?
M0U?0'X^%`!0!\U?%O]JKX6?"<SZ=/J#>*/%$(3_BF_#KQ7$MNSJKI_:>HL?L
MNFKY;*Q1GDGPRD0$,#7RG$/&>1\-1E#&8CV^-BERX2ARSKZV<7--QA1C9J5Z
MDHMQUA&;M%_39%PGG&?N,\+0]A@[M/$UKPH^[=-0:3E5DFG&U.,DI:3<%=K\
MR?BY^U]\4OB,-0M(=5_X0/P?/YT']B:#=/;SS6<RR1_9=7UX+%=ZF\ENSQRP
MQ?9K>8;O]%QQ7XUFW'W$O$<ZN&RI?V1@(Z2=*?+4Y972]MBI<O*Y)/EA2]FY
M6<4JC1^KY7P3P_D$*5?,G_:>-?PJI"\.:-F_8X:/-S*+M>53G4;IOD3/F?3-
M*UG6T,MA:I:69?8-1U,F,OD?ZRTT]6$TRG(*2RF*-C\IY#*.?*>"*M>/UG&O
MEA+WHU*ZJPISV<I4Z45[>MH^>,ZDL/&4;^Y.5X%9OQKA\&_J^%?OQ5G3H>SG
M4ATC&I4;=&CMRRA!5YQ=K2BK2?;Z;X)TZR%O<WQ.KWB-(OVB_B0PKFVENE:U
MTX;H;0%5B.3OD5P3NX%?H.6Y3E.7QE0CAX8NOAX1G&I*$8TZ<WC:&&FZ=%7H
MPDI7?-&,Y248OVSNN7\ZS+/LTQ\W-5I82A6;BX0G)U)05&I4BJE9VJS5G;E<
MHP5VO9+6_I,<,<7W5YY.X\L2WWCGL2>3C`KRZ^+Q&);=6HY)V]V[M9?"K=>7
M9.3;\[MLYH4J=))0BHVZ]?/TOUM9#F=4.W.7QE47ESV&%[#(ZG`'<BLX49S7
M,ERTXNSG+2$>K3?5I:\L;S?V8MM(IRC'3>72*W^[MYNR75H3#MC)\M1SM4@N
M?9FQA>.NW)ST;CFKTJ5^5>VFM%*2:@O.,;IR=]8N=HVTE2=]%:3MKR)=%OZ-
M[+SY=;[2[\EXY$4'@_7%&V,-9B-`2!OD>6*.-`2<O(S;54<DG`%<68SJU\/B
M)S<JDE'MM>:222TBG.22223E*RU9^L>!=/E\6.!E3CI2S!U963?+3H8:O5JU
M)/I"C1ISJU)OW84H2G)J,6U](>%O@%X_\2V<?B:ZLQX9\.F;3+`7FM07$-_=
M+JFKZ?IT,VG:8T2M,HDO=VZ9X5`MI`WS%%D_1\MX6G/"PP^8S]DI5U5<*<DY
M64.7EE)7BKW:?*W;H]K_`(;B,RC&HYX=<UH<J<DTM[W2T>GG]QXYJNGKIFKS
M6BS2SF"22$RRD@N(KJQ`(C!*QC+,=J_WC77Q+EV$RW`TJ&$HQHPNI/E5FW++
ML1)N3U;=WJV^BV227!D..K9A"6(KR;G&OC:*3>G+ALSGAH6244ERTD[6NKZN
M3O)X,W^JO/\`KUB_]$V=>5@_]YRO_L-J_P#IW%GJ5?X>)_Z\Q_\`2:1J3WUG
MIUFES?7,-I`J1J99Y%C4N5&R-=Q&^5B,*BY9CPH)XKXW&SA2Q&)E.2A%5:FK
M=OMNR\WV6[/J,CR3-\_Q.'RW),MQ&:8Z<%)4<-2G5FH02YZL^1-4Z--/FJUJ
MCC2I1O.I.,4VLM;[5]4BW:;:#2K=\>7?ZO$7N'C8?ZVVTB*573(^Z;N6!E(!
M,#J:XE.K47[J/LHO:51:V[J"::\N=Q:_E:/L:F2\)<+XE4^(LT?%&/H757+,
MAKJGA*5:+_@XO/:U&K1GRM)5(93A<=2JP<XPS+#U8IEFWT.SBDMKFZ,VIWUJ
M,Q7NHRM</'*Q!>>VMSBWL96P`6MH83M4+R!51H0BXRE>I..TIN]GW2^&+_PI
M::'FX_C7-\10S#+LKAA^&<DS&25;+LIHQPE.K0@FJ>&QF*C?,,RHT[N489EB
M\7%5)2J)*3TGMO\`C[G^LW_HU*^DQ_\`R*\%_P!P?_34CX*A_O-7_M__`-*1
M@>%?^/WQA_V--Q_Z;M-KY[#_`.[U?^PS$?\`IG"G[!XF_P"Z>%7_`&0F6_\`
MJZXA.QJS\M(I_P#4S?\`7*3_`-`-=&$_WK#?]?:?_I:(J_PZG^&7Y,](^"'_
M`"6WX=?]C#_[0M:^TX6^%?\`<'_WJ'CYGU_[?_\`=8_9NON#Q0H`*`"@#YR_
M:D_Y)<?^QBTC_P!`O:^;XM_Y)[,/^X'_`*DT3T,K_P!^H?\`;_\`Z;F?D=I'
M_(O^"O\`L4-!_P#1.F5\5A?]PS7_`+&%;_U#QA[%3^/AO^O$?_3M$T--_P"/
M=O\`KM+_`.A5.>?[Y3_Z\T__`&XK!_PI?XY?H:%>,=84`<3KX+>+/!*9"JC:
M]<].2T=I9VZKG/"[;MR>,Y5??.F'O+$*G\,84<36VUYH4)44KWLE;$2;TO>,
M;-*]_P!1X7Y,/X6^+.*47*KB*W".6I<R4(TL1FN)S&I4Y>5N515,HH4X>]&*
MA5JWC*7(X]M69^7!0`4`58/]9+^/_I3=5WXO^#A_E_ZBX0PI?'4_K_EY5+5<
M!N13_P"IF_ZY2?\`H!KHPG^]8;_K[3_]+1%7^'4_PR_)F7>_\@__`(%+_*>O
MH,F_Y'5/_KWA_P#W7.#%_P"YR_Q5/_<ALU\N>D?N]7[H?%!0`4`%`!0`4`%`
M!0`4`?//[+'_`"130_\`L;?BS_ZMSQU7S_"__(EH?]?\=_ZGXD_8/'?_`).9
MFG_8JX5_]9/(SZ&KZ`_'SYA^,'[6'PP^$\<]C%>KXS\5H=B>&_#UW`Z6LFPN
M#K6L`2V^E1C`5D5;JY!D0_92A9T^1XAXVR+AR,H8C$?6L;'183#N$ZR=M/:^
M\HT8K2[J-2L[PA-Z'U&1<(9SGLHRH4/JV#>KQ-=2A2M?_EW[KE5EO903C=6E
M.&Y^87Q=_:P^*/Q0C:SO-7C\&^&6$L3:%X:NKS3H+^.10K1:O>FY-SK!*8!M
MV98"3E;<,<U^,9MQSQ3Q,GAL#'^RL`VXS6'FX<U[>[6Q<G%O1V]E2]FJBDU*
MG4?*E^M99P;PYPXU7Q;_`+2QL4I0=>"GRVO[U+"Q4DM5?VE3VGLW%-5(+F;^
M>-,TG6=:DC^R6DEA9LSJ^I:G"5P4R&-KI_F++<98$(TK0H6&&(VL!&4\$SK2
MCB,9-QHQ]Z52O"5.FWLW3HN4<1B8IOG3;PZLDYPE?V4IS?C6CA82H851=;:-
M.C-3J);I3JJ,J&'=ERR45B&KODDK*HO1M$\":=I\B7ET9=0O@J_Z3?B*0Q.&
M1RUC;!!'8@,BE2J^8N"I)4D-]E1AEF5I1P=".*KPORU:D8\M+:ZHTH)4:5W'
M5T8WY7[M=MWC^?8S-,RS&ZJU7AJ$OBITY2YJBUM[:K)NK5LGM4ERW_Y=JQW2
M1)']U1GJ6."Q)ZDGW]!@>@K"MB:V(DW4FVND;OE26RM=WMW=Y/=MO4XH4X4D
ME&-K=>O]>2LNR,MCE($'+F0!4&-QW:5(J\=AN(&3@#N0!7T%)<M7&59>Y2A1
MO*;NHI0SBE*6O5J*;45>4MHIMI/AE\-&*UDY:);ZX627ROU=DNK2-/#L.3Y8
M_NKC?CT9^W'7;R#T;U^?YJ5)^Y%5I+[4D^2ZZQAHY6:T]I>,E\=)7LNZTGN^
M1=EO;LWT\^75/:0\!4PJC!.=JJ"68@9.U5!+M@=@3Q13I8G%U%"E"=>ILE%-
MV7RTC%?**79!*5.C&\FH17?3_AW][9]$_#7]FOQ]X],%]J<$G@WPZ_+7^KVK
MC5)T`(*V.C2/%,7RT3+)/Y<+*9/WGF1&)OLLOX0;4*F8UG'K[&DU=6V4YM-*
M_515TM.9-WCY%?-;7CAXWM]J6WRBNW2_W66OO7Q/_9^\)>`_@WJR>%M#O/$/
MBIO$OPN)UF>U?5-<:&V^*'@R:^:RA@B;[#`MFM[-,;:-2(C,)'\B-4B];/,#
M2H9'5PV!PRC^^P/NTH>]+DQN';E+E7-)QBG*4G>RN]$?H'@KF%##>)&6XK,<
M93PU".6<3Q=7$58TJ495>%\YI4X<]2481=2K.%.G&Z<ZDH0BG*23^J?B!_R+
M,G_8<\(_^I;H=?44_CCZGY'+9GXK>-+^ST_7[R6[N(X%:\NEC5B3),ZW5BQC
M@A0&2>7:I.R-68@'`XKY[C>K2HX>C[2:A?DY4WJ_^$VLK16\G=I62;NTNIZG
MASD&<Y_3K8;)\NK8^='%YK.M*$;4</3>>XB/M<5B)N-#"T4]'6Q%2E2C]J:/
M/VNM8OH[IK6TCTNR:V0>?J2N^H2((;90\6FQLJVVXA&4W$V\!OWENK*4/R.#
MJ8W$8G+U1IK"4OKE3V=6JG*H[U,4^98?W/9\NJ2JR4E+XJ5DXR_3L7E/`_#-
M&M#-\VJ\7YW2I1]K@,DJ4Z&44)Q]C>C6SZI&O+'Z<RJ_V5@GA9J+6$S>I&I'
M$4^DTS1;2S$=S(9K^_90S:AJ#BXN@7^8K;C:L5C"!@"&UCACPBY4L,GY>K0C
M2Q%?FDZU55)WJ3MS-\SNTDE&"?\`+",8KL3F_&>:9OA:>7X6EA^'L@A"G&GE
M&50EAL$HP@HPEB6YU,5F6(6LGC,TQ.-Q;E.:5:,&H+;H/E0H`S;;_C[G^LW_
M`*-2O>Q__(KP7_<'_P!-2.&A_O-7_M__`-*1@>%?^/WQA_V--Q_Z;M-KY[#_
M`.[U?^PS$?\`IG"G[!XF_P"Z>%7_`&0F6_\`JZXA.QJS\M(I_P#4S?\`7*3_
M`-`-=&$_WK#?]?:?_I:(J_PZG^&7Y,](^"'_`"6WX=?]C#_[0M:^TX6^%?\`
M<'_WJ'CYGU_[?_\`=8_9NON#Q0H`*`"@#YR_:D_Y)<?^QBTC_P!`O:^;XM_Y
M)[,/^X'_`*DT3T,K_P!^H?\`;_\`Z;F?D=I'_(O^"O\`L4-!_P#1.F5\5A?]
MPS7_`+&%;_U#QA[%3^/AO^O$?_3M$T--_P"/=O\`KM+_`.A5.>?[Y3_Z\T__
M`&XK!_PI?XY?H:%>,=84`<5KG_(W>#/^N/B'_P!!TBM,+_O<O^P/&?E2/T_A
M_P#Y-+XG_P#8XX*_].9^=K69^8!0`4`58/\`62_C_P"E-U7?B_X.'^7_`*BX
M0PI?'4_K_EY5+5<!N13_`.IF_P"N4G_H!KHPG^]8;_K[3_\`2T15_AU/\,OR
M9EWO_(/_`.!2_P`IZ^@R;_D=4_\`KWA__=<X,7_N<O\`%4_]R&S7RYZ1^[U?
MNA\4%`!0`4`%`!0`4`%`!0!^;?@']JOX=?"#X*6&C^;+XG\;P>)_BBT7AG3`
MR1VIOOB=XVU"PN=8U:5/L]G92VL]M(!`;JX9;F)E@V,9$_+J/&^1\-Y)&C7K
M/%9C3K8VV#HV=1.6,Q,X>UD_<HP:<9-R;GR24H4ZFB?]%>+/!^<9_P")N/JT
M*2PV`EE?"U\55TIVCPKDD9^SBO>JR34DE%*'/%QG4AJU\??%3]J[XM?$>WN[
M35_$47ACPQ=Q36DOA_PZ&TK3[FWE_P!=;7MTTDE]JN^':KPRW#Q,H;;`HD<-
M^<YGQSQ;Q%&K3PLO[,RV;=*4:"4(V>O)4Q<USNIR/WH4I4^>%_W35S'+N#>&
M,A=*>(C_`&ACZ:52+K-SEIHI0PL/<4%)>[*I&?)*R]JF>`6&D:WJ\D*6-M]@
MM)=Q_M/48V!(0$@6NF@B9RQ"[7F"(P?E0`&-93P)5E!5\=!TJ-/EE.K63A34
M):+V6&DZ->L]I1J59T:4HN4?9RM&4L,VXXP]!RI86:G5UC&C2<9U.9;^TQ$?
M:4:*M>,H4XU:D9)/G6L5Z7I7@K2]+F%\T<MY?;[<+>:DZ75Q#B5?^/-5CCCL
MP"V5,<:,H&S&W(/VV%IY9@9I8.E[>O2I5.2M42;I>SISG&-*/+[.C%24ER8>
M$8J$ER5=#\\QN9YECH.->K["A.:<Z5*\54<I1BW5ES.I6DU9N5:<FY*[B=?9
MHJQL<#<LUU&&P`0D=S+&BC`&%"HO`P.,]34YK5G*O"/,U"5#"5'&[MSU,+1J
M3D[MMR<IR]Z3<K/EORI)<.&C&,'96:G5BG97M&I**6FR2BM%IUW+E>8=(4`9
M\$<DLEC%#%+-*]TBQPP1O+,['3'`6.*)6=VR1PJDU])'#UL3+,*.'INI4EAI
MJ,5W_M:#M=V2T3>KV3['GN<*2H2G)1C&HFV^B^JR7ZH^H/AQ^S%X_P#&DL%W
MKL$W@KP\RB4W>I6Z-J]TFX*8[32I)5E@<H5D26XC$3H3@[A@^OEO"*LJF9S=
MWM1I2M;_`!SL[W72#5M/>=VER8C-;>[AH[?:DOR5U:WG?T/NKP%\!OAM\/98
MK[2-$6]UJ-(A_;6L2R:C>))"YE2>TBG8V]A.LK2%9H(4F5'\KS3&JJOV6'PV
M'P=/V6&HQH4U;W8KM>UWJWNWJV[MO=L\B=2I4ES5)N3[O^K+Y'LE;D!0!X'\
M5&^)FK"[TG2XM%\(^"[/6_!JS^*Y+F/6_%VN-<:[X?F9?#6AR6C:9X=2TOI?
M):^UDZJ9C;3*FEK&T5TWGS6:5\7['#NG@,)!QOB':KB*B:3DJ-)Q]E1Y7>'M
M*WMM4VL.URR?V^5RX#RO)Z>8YI'&\3\15XUO9Y/%3R[*<%*-2I3I3S/'PJ?7
MLP]I%1Q'U++%E_+"4%+-HU/:T*?Y)ZQHMEIWB?4;A?-N[^:ZN!<:G?.)[^?;
M>66`TH54@B&YML-ND,*@X2-1Q7C<4Y;A<'3C6BI5L544%4Q%:7M*\U_9M=J/
M.TN6G'[-*FH4XI+E@K'#@.-L^S_*:655:M/+.'\%C<T>&R;+J?U/*J$XYS6@
MZWU6$FJ^*J<O-6QN+GB,96FY2J8B5],>;_57G_7K%_Z)LZ\O!_[SE?\`V&U?
M_3N+..K_``\3_P!>8_\`I-(WHO\`51?]<T_]!%?'XK_><3_U]J?^EL]6E_#I
M_P"&/Y(DK`L*`,VV_P"/N?ZS?^C4KWL?_P`BO!?]P?\`TU(X:'^\U?\`M_\`
M]*1@>%?^/WQA_P!C3<?^F[3:^>P_^[U?^PS$?^F<*?L'B;_NGA5_V0F6_P#J
MZXA.QJS\M(I_]3-_URD_]`-=&$_WK#?]?:?_`*6B*O\`#J?X9?DSTCX(?\EM
M^'7_`&,/_M"UK[3A;X5_W!_]ZAX^9]?^W_\`W6/V;K[@\4*`"@`H`^<OVI/^
M27'_`+&+2/\`T"]KYOBW_DGLP_[@?^I-$]#*_P#?J'_;_P#Z;F?D=I'_`"+_
M`(*_[%#0?_1.F5\5A?\`<,U_[&%;_P!0\8>Q4_CX;_KQ'_T[1-#3?^/=O^NT
MO_H53GG^^4_^O-/_`-N*P?\`"E_CE^AH5XQUA0!Q6N?\C=X,_P"N/B'_`-!T
MBM,+_O<O^P/&?E2/T_A__DTOB?\`]CC@K_TYGYVM9GY@%`!0!5@_UDOX_P#I
M3=5WXO\`@X?Y?^HN$,*7QU/Z_P"7E4M5P&Y%/_J9O^N4G_H!KHPG^]8;_K[3
M_P#2T15_AU/\,OR9EWG-CL7EMTAP.<`F9`S'^%=Q`R<"OH,H_=YO3JR]VG&%
M%)OJXQH3<8K>4E%.7+%.5NAP8K7"RBM[ST[)N:3?97TN[(].\$_#/QW\1)Q%
MX7T&\N[,2B*XU1D-MI5GNC64"XU*;$1E:)T*QPL6^<'<$RZUE_#>*Q$H2J4W
MAZ2U=6M'>VJ]GAVXS:[2K6C)-7IKWDE7S"E2349*<ND8/;_%-72](:K^;9G[
M4U^E'SH4`%`!0`4`%`!0!\E?%#]LKX2?#PW6G:3=S>/?$4`D0:=X;EA.DPW*
M8Q%J'B.3=;1(3N!:RCU&1&7#Q#M\3GO'_#N0RE0GB'C\9"Z=#"\M1QDM%&K4
M<HTZ>OQ+FE4BKOV;T3^OR7@C/<YC&K"@L#A)6M6Q/-34H]Z=-1=2>GPOE4).
MRYUJU^9WQ=_:J^*/Q.2^M]5UQ/"OA.YC,!\,>'Y9;&PN+=6+^5J%PTC7FLSN
MFPR1O(8G,>8[:,96OQ[-N-^*>)I5:>"D\HRR*Y90HU/9JSNVJV+?)4JU)1O^
MZH\GM*<6HX>34F_U7+.#^'.'(TIXJ*S/,+\T9U8<[NK).EAES0IPC*W[VKS^
MSG).5>*Y;?.?AS0];UBR@6Q6"PM7>\<:E=L)W=1>W"LEII\:EC,K@C]^8P<,
M`.%9MLKX.>,I1S+%)4\/)\CJU;2A#V?[J7L\,G&562E#X\14HT=9P=-N"J'W
M/C5QA3P''&88&BY3K4\OR&7LJ5XSE[3(,LJ1]IB&G&G!QG\-"%6KI"2J)2<%
MZ[I'@C2M/:.>6$W=[%(DRW]\RW5[$\?^J6%R@2V2,DE!`L8!/*MM0I];3>5X
M!4E@<,J]:@E&G6K1YG%+5.DG:-&*O:-*E2CR*SIU(/GY_P"?<3F&9XYU%B,0
MZ%&LVYT:+<(ROH_:-7G6D[>].I.3EM*+5N7JS&D=Q;;1R1/EB2S'Y5)RQYZY
M/U)/>M8XBM7P68.K-M)T&EM%>^UHEIHM+[V25[)'GNG"G6H**M;GUZ_"NI/-
M]P?]=8/_`$='7%AOXDO^O5?_`-,5#>I\*_Q0_P#2XD5I_JF_Z^;W_P!+)ZZ,
MS_WBG_V"X#_U!PYGA_X<O^OM;_T]4+5>>;A0!Z!\#8XW^+OPTWQHV/%FG,-R
MJV&BTV:6,\CJDBJZGLR@CD5][P_*7]KUH<SY%AL2U&[M?Z_:]MKV25][(\3'
MI+"Q=K/VE-7ZV]CL?L]7VYXH4`%`!0!Q?Q`_Y%F3_L.>$?\`U+=#JZ?QQ]12
MV9^,/BG_`)&.^_Z^[G_TLL*\+C3^!2_[<_\`597(X2_W2?\`V&YM_P"KO$'(
MS?ZJ\_Z]8O\`T39U\Y@_]YRO_L-J_P#IW%GT-7^'B?\`KS'_`-)I&]%_JHO^
MN:?^@BOC\5_O.)_Z^U/_`$MGJTOX=/\`PQ_)$E8%A0!FVW_'W/\`6;_T:E>]
MC_\`D5X+_N#_`.FI'#0_WFK_`-O_`/I2,#PK_P`?OC#_`+&FX_\`3=IM?/8?
M_=ZO_89B/_3.%/V#Q-_W3PJ_[(3+?_5UQ"=C5GY:13_ZF;_KE)_Z`:Z,)_O6
M&_Z^T_\`TM$5?X=3_#+\F>D?!#_DMOPZ_P"QA_\`:%K7VG"WPK_N#_[U#Q\S
MZ_\`;_\`[K'[-U]P>*%`!0`4`?.7[4G_`"2X_P#8Q:1_Z!>U\WQ;_P`D]F'_
M`'`_]2:)Z&5_[]0_[?\`_3<S\CM(_P"1?\%?]BAH/_HG3*^*PO\`N&:_]C"M
M_P"H>,/8J?Q\-_UXC_Z=HFAIO_'NW_7:7_T*ISS_`'RG_P!>:?\`[<5@_P"%
M+_'+]#0KQCK"@#BM<_Y&[P9_UQ\0_P#H.D5IA?\`>Y?]@>,_*D?I_#__`":7
MQ/\`^QQP5_Z<S\[6LS\P"@`H`JP?ZR7\?_2FZKOQ?\'#_+_U%PAA2^.I_7_+
MRJ3LZJ=O)8#.T8R`,\DD@*.#R2!Q@<URPHSFN;2,$^7F=[7T]U))RE+5>[%2
M:3NTHZFKDHZ;M:V7;N]DEYMKLM3LO!7PV\;?$NZEL/">C37<<9\JZOW)MM+L
M#)")XO[0U*1?+M_,MG\R.-0S2A?W1?.#]1EG#V,G.C6=+V4(2C)SK>[\-I-4
MZ*O-NZ24ZK@DFTZ2G$\W$8^E",H*7,VFE&&OE[TW9+TC=Z*TK,^Z/A?^R)X8
M\/0PW_Q!EB\5:J0SG1X6FC\/VKF3(,O^JEU:3;'&X\Y8T0RRQ.MRJQRU]KA\
MIP.&E&K[%5J\(1@JE1*;2A%1]Q.\:::7PP22N[;N_C5,56FG'F<8-M\L=%J[
MZM:R]7?IV1]>6-A9:9:0V.G6EO8V5LI2"UM8D@@A4LSL$CC`4%G9F8XRS,S'
M)))](Y]O*Q;H`*`"@`H`9))'#&\LKI%%$C2222,J1QQHI9W=V("(J@DDD``$
MF@#Y+^*?[9?PG^'A>PT:Z;X@ZZ(Y"MGX9O+5](MY4:2-8M0\0YE@@+21D$6L
M5](HPS1@,N[X?/O$#A[(DZ:Q*S+&6=J&$E"IRM-JU6JI>SI:K6+<JJ5I>R::
MO]CDG`^>YPU/ZN\OPJ:O6Q,94[K1WI4FE4J:/224:;=U[1-.WYB_&#]I[XE_
M%66ZBUO73X=\+SG9!X2T*:XL]+>$%42*\V.;K7KAF4.WVAI4WEFBAA0!$_'L
MVXPXGXKJ2HX>3RK*Y/E5.E*48=%RU<1&"J8B;?\`RZIQ]Y:J@^5L_5,KX5X=
MX9A&K7BLRS&"NYU(Q<NOO4Z#DZ=""7_+RI+W=G6U2/$;+0M>U*-Y8H!HT";2
ML^J6TDE[,K$`&UTP*54+U)N77<'7:G!-=>2<"3ERU<;*%!2;M/$15XI)MN&$
M=2/-;E^+$R@GS17L%\9P9SQU0I-TL)S5G%:PP\[)NZ24\4HR4;WMRX>,VG&3
M=;51/2-!\%:;I?EW3>;>7W#C4;YQ/>+N105@`_=VD>[<56,$A6VNS]1];36`
MRENC@J/M\11;BZ]:,9--/54O=C[*$?AY*<*;Z\[Y4W\'B\PQ^9ZUZOL*$TG[
M&DY1BUT=5\S=6;W<JDI*^T5=H@\"`+I\/M+X@'0#@:_<8Z`56'DWPM1>U\:W
M:[W=3,+[MOYMM]V?H7C0K>*>9K:V3\-K[N&,A/0*\H_."M)_Q\6WTG_]`6N_
M#_[CF'_<#_TXS"?\:A_V_P#^DHDF^X/^NL'_`*.CK##?Q)?]>J__`*8J&E3X
M5_BA_P"EQ(K3_5-_U\WO_I9/71F?^\4_^P7`?^H.',\/_#E_U]K?^GJA:KSS
M<*`.C^%GB2Q\-?$OP%?SV^I:I<6>OVUW%H>@6$^L>(-2,>DSB.VTW2;0&6>:
M64QQ!V\N%#(&FEBB#2+]AE6-H8+-:TZBG4D\-B(QI4:<JM6<OKS:C"G!-W=O
MBERPCO.48W9VY9P?GG$N'A+!4:6#RVG6I+$9IF->EE^4X2/L5S2Q&/Q,J=!2
MC'FG'#TI5<774)1PV'KU;4W^S_AW4-8U32H+[7/#\WA:^G:1O[$NM2T_5+ZS
M@#E85U"YTF2:Q6]9!N>*SN[V%,@+<2<[?O</4K5:49UL.\+.5_W4IPG**Z<[
MIMP4NZA.<5TFSY'.,'EV`Q]7"97F\,]PM!17UVEAL1A:%:=KS>'IXN-/%.C%
MZ0GB,/A:L[-RP]/2^Y6YY84`%`'%_$#_`)%F3_L.>$?_`%+=#JZ?QQ]12V9^
M,/BG_D8[[_K[N?\`TLL*\+C3^!2_[<_]5E<CA+_=)_\`8;FW_J[Q!R,W^JO/
M^O6+_P!$V=?.8/\`WG*_^PVK_P"G<6?0U?X>)_Z\Q_\`2:1O1?ZJ+_KFG_H(
MKX_%?[SB?^OM3_TMGJTOX=/_``Q_)$E8%A0!FVW_`!]S_6;_`-&I7O8__D5X
M+_N#_P"FI'#0_P!YJ_\`;_\`Z4C`\*_\?OC#_L:;C_TW:;7SV'_W>K_V&8C_
M`-,X4_8/$W_=/"K_`+(3+?\`U=<0G8U9^6D4_P#J9O\`KE)_Z`:Z,)_O6&_Z
M^T__`$M$5?X=3_#+\F>D?!#_`)+;\.O^QA_]H6M?:<+?"O\`N#_[U#Q\SZ_]
MO_\`NL?LW7W!XH4`%`&9JNLZ5H5J][J^H6NG6R*Q\RZF6,N44L8X(R=]Q.0,
M+%$KNY(55+$`Y5JU'#4Y5:]6%"E!7E.I*,(17=RDTDO5E0A.<E"G%RD]HQ3;
M^26I\3_'GXQZ!XST67P7X>LM1O[A=3L[N-X+>YGO99((9&M$FTR"U?\`L2UN
M_M402[UNXTJ*/<#/Y2AF3\XXBXMRW&X3$Y;A(SJ4:O)S8N7+3H_NZL*DO91J
M.-2O9P<6J<;O>FJBMS?09?E>(H5:>(JM1G&]J2O*>L7%<SBG&&Z:YG;I+EUM
M^?ITNXT.#P_H=W):RWFC^'=(T^\:RN8[NV%Q;BPAD5)XB1D20RKM8*PV$[=I
M4MR86+658NM:4(8O&5JM*-2+IU.18/%W;IRL[+GA[T>:#YE:3=TM9O\`VFE#
M1NC2C&3BTXI^UI6]Y:7T>CL]'I:UTTW_`(]V_P"NTO\`Z%6>>?[Y3_Z\T_\`
MVXO!_P`*7^.7Z&A7C'6%`'%:Y_R-W@S_`*X^(?\`T'2*TPO^]R_[`\9^5(_3
M^'_^32^)_P#V.."O_3F?G:UF?F`4`1M(J9')*_PKR1@9^8D@(,=V('O6U.A.
M=GI"#VE+1;VM%).4W?3EA&4O(B4U'3=KHOUZ+U;2.Y\!?"KQU\1+U(/#.C74
MEI*SB76+B.>UT2V"O+,?/U4PE-Q21]B19,C0LJ,6^4?6X/(L7C847.DL/2C:
MU2LKR=J5*F^3#WV_<W4JVGO)>S]UR/+JXVE0<DI<\NL8/3XI25Y_]O;1[?%K
M8^\/AI^R7X4\+O%J?C6>'Q=JR&*6&Q2*:UT&PF0?/M@,H;4R)51XY9XX2OS*
M48$$?78#*,'@%%PA[:NDKUJMIU+K^635X)O[,;+;=W;\JMBJM:Z;Y(?R1TC\
MTOB?F_RT/K*UM;6R@BM;*V@M+6!=L-M:PQV\$*Y+;8H8E5(UW$G"@<D^M>F<
MVWE8GH`*`"@`H`:[I$C22,L<<:L[N[!$1$!9F9F("JJ@DDX``H`^/?BQ^VC\
M+_`$$UCX4N(?B+XD4;8K;0[U%\/VS;]C/?>(HXIX9`JAW6.QCNRY4(S0AQ(O
MP>?^(?#^1PJ4Z->.:X^.BP^&FG!23LU5Q"4Z=/E::E%>TJ1:LZ9]ID?`F=YO
M*G.K1EEF"EJZU>#4N6UTZ=!N-2=U9Q;Y*;6JJ'YC?&+]I3XB_%IC:^*-;CTO
MPX]R);+PGHRR6NE[D8B`S0H9+K69T)&'N'F"NV8TBW`#\?S;BKBCBY*@FLOR
MNK)P5*DYTZ=3IRU)^]6Q37-%3I4XRCS.$O8)\K/U3*^&^'.%W[:SQV8T8J3J
M55&=2GUYH0TI89/E?+4FXRY5*/MFN9'D&G^']?U.8Q_8SH]KO5/M5^GF7LBD
M%I&M=-4J%FC4#*W$F/FY4D,(^S*^!G3DZ^8)4J5&*DYXBWQ-KE<<+&7/'W[1
MC+%2]E-.\J,^9TX^=FO'-*,/98*7M:LVTH8=O1+1J>)E'EUC=M8>/M(M6C6C
M95)>D:!X,TS2&CO%$EQJ&UC_`&G=2-/?,L@8;58XCMXPC%`L2+N0X<$YS]=3
ME@LJE*G@Z,JN*A>$L17Y95(VO%PIN*7LX)-PY**IJ*5E.I[LU\#B\=C<R7^T
M5%1PTFI*A1O&FWH^::;;J3;2DY5'-MZ\L/A.JN8TCM9%1=H&SU)XD7&2<DX'
M')Z<4L+6JUL9"56;D^6K;9)?NIWM%))7W=DKN[>K;.2<(TZ5HKE2</\`TI=7
MKI^!8B_U47_7-/\`T$5RXK_><3_U]J?^ELTI?PZ?^&/Y(X3P&=VF6D@SLG&L
MW,1((W07.M2W$#X."H:&1&P0"-W(!XKMPO\`R2F&>REBTUZ.6/:^]-,_3/&R
M+I^+.?8>5E5P6`R3"5HII\F(P>09+A<32YHMQDZ6(HU*;E%R@W%N$I1:;[^O
M+/S8K2?\?%M])_\`T!:[\/\`[CF'_<#_`-.,PG_&H?\`;_\`Z2B2;[@_ZZP?
M^CHZPPW\27_7JO\`^F*AI4^%?XH?^EQ(K3_5-_U\WO\`Z63UT9G_`+Q3_P"P
M7`?^H.',\/\`PY?]?:W_`*>J%2[UFQLYC:!I+N_6/S?[.L8FNKP1G`626*+B
MTB8LH66X:&,DXWUY4JT(/DUE-*_)%7E;S2^%><K+S/K\JX/SK,\%#-73I95D
M4JOL?[5S*M#!9>ZJYG.E0K5K2QM>G&,I5,+E]/%XJ,5S.A8IB#7=10F[N5T&
M!N!;::T-WJ!4AAB?4+FW:"%B",I;P,R'.RX/!$*->HO>E[!?RPM*?SDTXKTC
M%M=)GKRQO`_#E6,<JR^7'&,I6OC,WAB,!E2FG%IX;*\'BJ6,Q$8M2Y:N/QU.
MG7C95\J@N:#]6_9[TVQTSXL?#:*RMT@#>++%II.7GN)!I5P?-N;AR9+B7+-\
M\C,><9Q7WO#&'I8;-JT*4>6^%K\TGK.;6.Y5*I-^].=DDY2;;LM=#X3C#BC/
M>*/98O.\PGBO83C##4%:E@\#1=+F^K8#!TE##8'#1>L:&%I4J2?O.+DVW^U-
M??GPP4`%`!0!Q?Q`_P"19D_[#GA'_P!2W0ZNG\<?44MF?C#XI_Y&.^_Z^[G_
M`-++"O"XT_@4O^W/_597(X2_W2?_`&&YM_ZN\0<C-_JKS_KUB_\`1-G7SF#_
M`-YRO_L-J_\`IW%GT-7^'B?^O,?_`$FD;T7^JB_ZYI_Z"*^/Q7^\XG_K[4_]
M+9ZM+^'3_P`,?R1)6!84`9MM_P`?<_UF_P#1J5[V/_Y%>"_[@_\`IJ1PT/\`
M>:O_`&__`.E(P/"O_'[XP_[&FX_]-VFU\]A_]WJ_]AF(_P#3.%/V#Q-_W3PJ
M_P"R$RW_`-77$)V-6?EI%/\`ZF;_`*Y2?^@&NC"?[UAO^OM/_P!+1%7^'4_P
MR_)GI'P0_P"2V_#K_L8?_:%K7VG"WPK_`+@_^]0\?,^O_;__`+K'[-U]P>*8
M^LZ_HOARU%YK6HVVG0,Q2(SO^\G<#<8[:W0-+=2A<L4A1V"J6(VJ2,,3BL-@
MJ,L1BJ]/#4*=N:=22A%7T2O)I7;T2W;LDFV73IU*LU3I0E.;VC%-O[EVZOH?
M-7C+]I>RM+JZTCP7I<^J7]O%N,TMK/<W):8/]AVZ3`\::5#>`$V]WKM[I:;[
M>820>5%)+'\)FO'N$H)1RFDL6[M/$5^:CAE;XN1.U:NX/XXTX+1KEE-RBG[6
M%R2K+7%2]E;_`)=PM.IY7:O"%^CD^]TK,^,O&7Q(U#6YYKOQ+KEQ=ZI.Y5]-
MT#4[FXOQ"&=DL;GQ0L<$6BV!:229]/T*WM7BF4?9[EHGE,_R57#9QGF(6-S2
MJZ5"*YHSQ,%"G3BW?_9L"FV[:156N^247>K>I8]2%3"8*G['"PYIWLU3;<F_
M^GE;IW<8:I_#[MSRZ^U[4[^TCTR!8-#T6`R&'2=*\VWA;S99)IFNW$@>]EFF
MD>:228DO*QE*"1F9NJ@LNRR;J86F\7C-+XFOR3DK)*/LDXN-+EMRI4U\%XNK
M4@U&,2]OB$HU9*C16U.%TO/FUO*^]Y==>6+U?.(H0R<DDR0`LQRQVWLR@D_0
M=L<Y/>NVO5G5]C*5E^[Q#22LES8&C)VZ[O=MNUE>R5LH04.9+I*FONK32_!=
M++[PTW_CW;_KM+_Z%49Y_OE/_KS3_P#;AX/^%+_'+]#0KQCK"@#BM<_Y&[P9
M_P!<?$/_`*#I%:87_>Y?]@>,_*D?I_#_`/R:7Q/_`.QQP5_Z<S\[%I%3/\14
M995P2HQD;B2`@QSEB!Q50H5)\FG)&3M&4KI2=[>XDG*;3T:A&33:36I^6N<8
MWZN.Z73UV4=.[1Z1X'^$/Q%^(LD)\.Z!=+ICE2^MWROI^C1(=C'%_.JFZE\E
MXY1%;*S%9$.=K*6^HR[AG$UFIU8K#TK)J=6-YO9IPH)\JZV]M*5TDW"/,K>;
M7S&G!<L'SR_EB[)>L]__``!+M=V/N;X?_LC^"?#+6]_XKNY_%VIQF";[%)%'
M9>'K66)A.(X;)`9[K9<B,^?+,AE6':T21330R?:8'*<'@&YTH.K7E:]:M:I5
MTTTFU>*LDK1LO=775^/6Q56O92?+!;0AI'[NOJ[O5GU;;6MM9016MG;P6EK`
M@C@MK:*.""%!T2*&)52-!Z*`*](Y]O*Q/0`4`%`!0`4`?/W[1'QYL/@'X2L=
M=GT6?7-1UN_?2=&MOM"6.FQ7B0&X:?5KTK));VJ1`E1'"YD<+$7A$GFKXG$&
M<QR'+IX[ZL\7/GC3ITE.-*,JDE)Q52M-.%&%HN]22:YN6*3<DCU\CREYSCXX
M+VZPL%&52=1PE4E&$6D^2E%J56=Y+W(M/EYI72BS\?/BS^TE\3?BAA?%WB;^
MS]$+RO:>&=!\W2]%99SM`-E;RR7&LA5_=I+>RWC1K(P5T$K[OP#.>(^,N(93
MI5YSRG`\S2HTW/#4YQE[JBVFZV,5G%24%5@N93<(1DF?M^4Y!PGD48U*$(YG
MC$DW5J*-><'#5R2:5'".ZDXN?LYOE<%.<HM'E%GX=U[4'@S`=$M))41Y-0A9
MM496VD-;Z=G9"<$C%R^3\I**/O=V4<!.RQ&-Y84Z4'6FZ]N>T.D<-&4N2S33
M^MM\R2;PUE*$_-S;CNE#GH8-NI.3]G%4'[EWI>>)E%<VEFOJJ]W5*O>TH>F:
M)X-TS1Y/M21O-?-%Y4E]=2M<WCJ0`P#R92W#8P5A55925P%)4_4TZV!R]O\`
MLVC+VUN3V]:3G54+648R2ARJSMRTJ=&$&DU&5HN/P>*Q>.S!<N,JJ-%2YO8T
MER4^;>\HWDY._P!JI.I)W=VKN_4^6D30A%"_O3SR2<0S8RQY..V3Q6:KU:\,
M4ZLW*U)66B2O7H7M%6C&]KNR5WJ[LYN2--TE&/+[WSTA.UV]7;I?8?!_J8?^
MN4?_`*`*RQ?^]8G_`*^U/_2V72_AT_\`#'\D1WG_`![2?\`_]&+6F`_WJ'^&
MK_Z:F36_AOUC_P"E1)8O]5%_US3_`-!%98K_`'G$_P#7VI_Z6RJ7\.G_`(8_
MDCA/`7_($T3_`+!!_P#1D%=N%_Y)+!_]A%+\L:?I?C?_`,GIX]_[#ZW_`*1A
M3OZ\L_-RM)_Q\6WTG_\`0%KOP_\`N.8?]P/_`$XS"?\`&H?]O_\`I*,R]UNR
MAG^P0>;?Z@KP,]A8".:>!/.3#73O(D-DI(PIN)8MQ/RY[<5"O"%:4(IU:BI5
MKPA9M+V-17DVXQBEO[TE?HF]#['!\%YQB\KIYYCG0X>X?J5(PI9GFCK8?#8B
MHIQ;IX*G2HU\9F$XK6<<!A<3[):U?9JS*5G:ZU?I(;ZZ32;1I;L+9:5)YMZ7
M:ZE,@N=5FA7RU4[U"VD,3`_,+AAQ6F/CB:F(I^WY:"^JX)*%*3F^7ZGAU%RJ
M2A"S<;.4807))N*J324I=\,QX(X?HJ'#V75N+,SAB*SGF.>X>.&P$%"M5LL%
MD>&Q=?VOO6?M\UQN)I5J22GE.'G*2CN6.G66F0^18VT=O&6+N5W-+-(>6FN9
MY"TES.Q)+2RN[L22S$FN:%.%)<M.*BNO=ONV]9/NVVWU9\_G?$.=<28M8W.\
MPJX^O"*ITE+EA1P]&*2AA\)AJ488;!X6E%*-+"X6E1P]&"4*5.$4DKM6>,>A
M_`K_`)*[\-?^QKL?_35/7W?#_P#R.:W_`&"XG_U/9XF/_P!TA_U\I_\`I@_9
MNON3Q0H`*`"@#B_B!_R+,G_8<\(_^I;H=73^./J*6S/QA\4_\C'??]?=S_Z6
M6%>%QI_`I?\`;G_JLKD<)?[I/_L-S;_U=X@Y&;_57G_7K%_Z)LZ^<P?^\Y7_
M`-AM7_T[BSZ&K_#Q/_7F/_I-(WHO]5%_US3_`-!%?'XK_><3_P!?:G_I;/5I
M?PZ?^&/Y(DK`L*`,VV_X^Y_K-_Z-2O>Q_P#R*\%_W!_]-2.&A_O-7_M__P!*
M1@>%?^/WQA_V--Q_Z;M-KY[#_P"[U?\`L,Q'_IG"G[!XF_[IX5?]D)EO_JZX
MA.QJS\M(I_\`4S?]<I/_`$`UT83_`'K#?]?:?_I:(J_PZG^&7Y,[CX2:I8Z)
M\7?`>J:E*T%C9:Z);F9(+BY:./RK--P@M(I99`&9<[$;`R3P"1]=P]B*&#P\
ML1B*BH4*7L'.<M(Q5\S5Y/HDVKMZ):MI)L\C,E)R480E.4I.,8PC*<KR>&BO
M=BF[7=Y.W+&-Y2:BFU][>-OVE88KX:%X&TZZO=0";[B26P^U7<,;!GAD,'VF
M.RT&*:!)9+>?7;JT:X:VGA@M99(\'#-N/J%*FUD])5K-Q^LXGFIT-&E^ZIIJ
MOB&G\7+&*IWC*5XRTTPN23<E]:DX:)^SIV<_^WI?!3\KM\UFEJCXW\6_$G4-
M9O;^Z\3^(+[5-3G7R8]-T&YN4>VB+LSVEYXKS$T4#.!<I;>';?28[62>YA'V
MD$7!^6JX/.<ZJ4L9FM?DI15U/$\BY8]/88"%H4EKRREB;J:Y*DG&_*_2A5PF
M"C*CA87D]+4^;?\`OUWK+:Z5/;6*ON>2W?B+49A%HEI;:;X=T647$[:/X?L8
M--LB6*Y,BV_,LAQEF)"EAN"`A=OLX;!99@L#BLSPL:F+QF&J4:4,1BINI43:
MES-1E&,8+;E48\RC[LJLDY)\DZN(JUJ6&JN-&E.,Y.G32C'2UM4VV^[;M?51
M32*D<4<(PB@8XSU/';V&><#`'85X]?$UL0[U9N5MET]?.5M.:5Y-)7D['9"G
M"DK0CR_U^"\E9=D25@641UD_ZZP_^E\]>O+X:/\`UZK?^J^@<JWG_BA_Z?F-
MTW_CW;_KM+_Z%59Y_OE/_KS3_P#;A8/^%+_'+]#0KQCK(VD521]XJ,L!CY`!
MG+DD!!CGDC/;I6T*%22C*W)&3M%RO[[O:T$DY3:>CY(OE=E*UU>'.,;K=QW2
MMHM]6[*.G=J_0N^'_AAXN^(/Q%^'6DZ78FS36+'QC<V&I:DMQ::=+;:5!H$N
MHS6MRRHU[)!%>V4GEQ;2PNX.0DHD/N8/):]+-<MI5HRP\,;A\9:4U3E-PA]6
ME.]']Y&%X2Y8J;DVWS-+2*_1,@Q<'X0>+$H-3=#-N"KI<R2;J<0I>][KE9J[
MLEVUW/T@^'G[)/@KPVMK>^,9CXOU:"2.=;;;)8Z!;S1LLBB.Q1_,NU65$<&=
M^<LCJT;LK??X+*,%@9>TI0E4KO>M5E[2J[))>\[)+1:1BMEV5OQ*MBZU9<LF
MHP6T(KEC]W7YM_F?5UM:VUE!%:V=O!:6L""."VMHHX((4'1(H8E5(T'HH`KT
MSFV\K$]`!0`4`%`!0`4`%`'YO?\`!26<V_P\^';!=P;QG>H<.\;!6T.ZW%&0
M\-@8^8.O)W*PXKX/Q#Q#PV2X62CS*6-IP=I2A))T,3=QE%V4K*RYXSIZM3IS
M6A]IP)05?-\1#FY>7!U)*\8RBVJV'LI1DM8W=WRN$U9<LXO4_.WX>Z7IMSI-
MG?&SM3<O'=1M<O:Q&Z"P:C,T8BDR5M\;]I\I4WA`2-W(^;RZ=#"9!E>.P]%+
M&5E5BJSA2A)0^LXN/)RPAHHN":Y)PYI+FFFGR+MSVIB9YSF&!JUY?5:3I2]D
MIU)0YGAL.W+WI:MW^VI<J?+%]7Z/<1I$MN(U"C[7;CCT#'`R>PR>/>JP=>M7
MGC95:CFUA,0]>[C&[LM+NRN]W97V/)JPA35%0BHI58;>KM]Q>KR3J(I/OP?]
M=3_Z)FKHH_P\7_UZ7_I^B1/XJ7^)_P#I$P@_U,/_`%RC_P#0!1B_]ZQ/_7VI
M_P"EL*7\.G_AC^2([S_CVD_X!_Z,6M,!_O4/\-7_`--3)K?PWZQ_]*B2Q?ZJ
M+_KFG_H(K+%?[SB?^OM3_P!+95+^'3_PQ_)'">`O^0)HG_8(/_HR"NW"_P#)
M)8/_`+"*7Y8T_2_&_P#Y/3Q[_P!A];_TC"G1W>OV=O<MI]JD^J:FN-UAIZ"5
MH,[3F^N79;;3E"NK?Z1-&Q5AY:NS*K>)*O",O9Q3J5%]B"O;_$](P[^\T[;)
MMI/S<JX#S?&Y;#/\SK8;ACAF5^3,\TJ.A#$6YURY=@X1J9CFLY3ISI+^S\)B
M*-.I&?UFMAZ=.K5IU&LM5OKNW;4[M;.VQ,4T[299XI>%&#=:N&CFD)!'R6\=
ML%(Y>05V4*5:IA,=*I5=.G'V/[JGI=N;LYU-)^ZKVC#D5WJY605<[X4R*-&A
MPWDKSC-&Y*><9[1P]:E!*"YHX'(6L1@J5Y+^/F-?,YSI_!0PDW)&Q#96FGVR
MV]E;Q6L(GCDV1*%#2//&TDKGK)*S<L[$LQY)-&#A"E.48144J5?1=_85+OS?
M=O4^8SK.<USW%?7\XQ];,<7:C252M-S<*5)QC2HTU\-*C2BN6E1IQA2IQ]V$
M(K0EM/\`5-_U\WO_`*63UUYG_O%/_L%P'_J#ASR</_#E_P!?:W_IZH6J\\W"
M@#T/X%?\E=^&O_8UV/\`Z:IZ^[X?_P"1S6_[!<3_`.I[/$Q_^Z0_Z^4__3!^
MS=?<GBA0`4`%`'%_$#_D69/^PYX1_P#4MT.KI_''U%+9GXP^*?\`D8[[_K[N
M?_2RPKPN-/X%+_MS_P!5E<CA+_=)_P#8;FW_`*N\0<C-_JKS_KUB_P#1-G7S
MF#_WG*_^PVK_`.G<6?0U?X>)_P"O,?\`TFD;T7^JB_ZYI_Z"*^/Q7^\XG_K[
M4_\`2V>K2_AT_P##'\D25@6%`&;;?\?<_P!9O_1J5[V/_P"17@O^X/\`Z:D<
M-#_>:O\`V_\`^E(P/"O_`!^^,/\`L:;C_P!-VFU\]A_]WJ_]AF(_],X4_8/$
MW_=/"K_LA,M_]77$)V-6?EI%/_J9O^N4G_H!KHPG^]8;_K[3_P#2T15_AU/\
M,OR9!!=I8:S97DD4T\=K+-*\5O>S:?.ZHFGDB*\MW66!O]J([@,\8S7NX.C'
M$9/B\,ZGL?;QH4U)T_:I2E+,DKP^%ZZ>^XQOIS7:3X:TG3Q5*:CS>S<Y6YN3
M1+#WUW^Y-^6YMW>L:C>6\EC"MIHVCR22NVD:1;BTMIC*<R2WH4EKRZD8!Y)9
MG<NY+,H)PODTGE^7RC+!T98C%TTK8K$2YZD9+;V32BJ<8J\5&G&$HK2-65N>
M73)5ZZ:JR5.D_P#EU!6C;^\M>9];R;3ZQ6RS(XHXAB-0N!CN2`.@R<G'M7-6
MQ%?$.]6HYN]^ROWLK*_2]KV26R1K"G"FK0BHI:?+MZ>11E_Y"EK_`->TW\Z]
MC#_\D[F'_850_)G)/_?Z'_7N?YFE7@G<%`%$=9/^NL/_`*7SUZ\OAH_]>JW_
M`*KZ!RK>?^*'_I^9#82*ENPZE9I2>0`@+<%V/"+]>3@X!Q71G%"=3%TG;EBZ
M,$M&W)KFO&G%:SEZ>[%M<\HIIF>$FHTI+JIN_1+;63VBOQ?1.QZYX`^#WQ"^
M)5P%T#1IH-,5@LVN:DDVGZ)!AVAD_P!.DBW7DT,@1GM;56N%217\IHV5CZ.!
MX7Q-6*E6BL*M&W57-5[VC17[N'NZ2=256UTXQC).*YZV94X.T&YM;*.D?G/X
MGKMRJ/5-M69]V_#G]E#P+X42"]\5[?&NM1'>JW<)M]`MI%.Y)8-)\Q_M$ZEI
M/WES)(A#(WDB6,2'[3!Y7@L"U.C2O72LZTVY5'I;XG\,;62C&T4DE;2YY%7$
MUJWNRE:"V@M(KY+=];O4W/&=K;67[0W[.UK9V\%I:P>$/CK'!;6T4<$$*"U^
M'&$BAB54C0>B@"O/QW_)1</_`/7C,_\`TG"'ZQPIIX->+W2V:\#_`/IWB(^C
M:^@/Q\*`"@`H`*`"@`H`*`"@#\U_^"EO_).?AU_V.MY_Z8KNOSOQ,_Y$.$_[
M#Z7_`*CXH^[\/?\`D=8K_L"J?^G\,?`7PS_Y%RP^E_\`^G"2OG,+_P`DIDG_
M`'&_]2\>;YY_R4N:_P#<'_U%PIWEWTM_^ON#_P!"-:9=OC?^P2O^2/*K_P#+
MG_K[#\V6Z\XZ"*3[\'_74_\`HF:NBC_#Q?\`UZ7_`*?HD3^*E_B?_I$P@_U,
M/_7*/_T`48O_`'K$_P#7VI_Z6PI?PZ?^&/Y(CO/^/:3_`(!_Z,6M,!_O4/\`
M#5_]-3)K?PWZQ_\`2HF/-KL$0CM=.AEUC4`L:?9;+YH;=B%!-_?X-O8*H(8K
M(_FD<I&_2N/&5XQQ6)A3BZM15:BY8[+WW\4OAC;S=^R9]QDG`^-Q&#HYGQ!C
M*/"60>R4UC,Q]W$8F*@W%99EG-''YG*HXNG"IAZ7U.%1<N)Q>'2<EQ/@O2Y=
M0TC0Q?7LWV)-,+I863264<RK)&J"^N(Y?/N5^8,8D>&)BH#I(!\W5AZ%6?#&
M#G4Q$O81KTU&C"*A%Z8NTJD]:DI1M*RC*G3:E:=.;BI'Z5XN<58#A[Q:X]IY
M%P_AEGU;%SC5SG,N3,:^'?)A'4658&K2CE^!YK*"Q.(H8_,*=I5,+C,&ZCIP
M]1M[:WLXE@M8(;6!,[(;>)((DR<G;'&JJN3SP*XXQC!*,(J,5LDDE]R/P['Y
MAF&:8JIC<SQV(S'&U;<]?%5JF(K3Y5://5JRG.7*DDKR=DK+09)_Q\6WTG_]
M`6O1P_\`N.8?]P/_`$XSS)_QJ'_;_P#Z2B2;[@_ZZP?^CHZPPW\27_7JO_Z8
MJ&E3X5_BA_Z7$BM/]4W_`%\WO_I9/71F?^\4_P#L%P'_`*@X<SP_\.7_`%]K
M?^GJA:KSS<*`/0_@5_R5WX:_]C78_P#IJGK[OA__`)'-;_L%Q/\`ZGL\3'_[
MI#_KY3_],'[-U]R>*%`!0`4`<7\0/^19D_[#GA'_`-2W0ZNG\<?44MF?C#XI
M_P"1COO^ONY_]++"O"XT_@4O^W/_`%65R.$O]TG_`-AN;?\`J[Q!R,W^JO/^
MO6+_`-$V=?.8/_><K_[#:O\`Z=Q9]#5_AXG_`*\Q_P#2:1O1?ZJ+_KFG_H(K
MX_%?[SB?^OM3_P!+9ZM+^'3_`,,?R1)6!84`9MM_Q]S_`%F_]&I7O8__`)%>
M"_[@_P#IJ1PT/]YJ_P#;_P#Z4C`\*_\`'[XP_P"QIN/_`$W:;7SV'_W>K_V&
M8C_TSA3]@\3?]T\*O^R$RW_U=<0G8U9^6D4_^IF_ZY2?^@&NC"?[UAO^OM/_
M`-+1%7^'4_PR_)E&7_CYE_Z]KW_T7IU>OAO]PH?]A6`_].9F<E3^-/\`Z]5O
M_2<.:=>`=P4`9LO_`"%+7_KVF_G7O8?_`))W,/\`L*H?DSAG_O\`0_Z]S_,T
MJ\$[B)I53/\`$5ZX("KCCYW)"KSV)SZ`UT4\-4GR_84OANFY2TNN2$4YRTZJ
M/*NLEN9RJ1C?KR[]$O63LE\W?LF>F_#SX*>/OB3<Q_V/I,UMI#3JMSKNH(UI
MI5O&)FD,T;2M'+J0B>91LMLEP'**_E2!/LL#D.*Q$:<ZJ^HTHI17M(WQ#3HT
MZ,[4FG3I*487]_GG%Z)IW9Y-;'4J3<8/VTGK[KM35I2DO>7O2LWTY4^M]C[U
M^&?[*O@+P*Z7^MX\9ZNI+K_:EG`NC6DC,LF^UTEO-!E5C)'YDLC(T93,(==Q
M^PH8+#X;D<::E5A",'5G[U62CMS3>K?7YON>3.M4J73?+!MOD6D5?LD?3T<<
M<$<<,,:0Q0HL<44:K''%'&H5(XT4`(BJ``H````'2NHRV\K#Z`/GGQY_R<;^
MSW_V*7QU_P#27X<5\_CO^2BX?_Z\9G_Z3A#]@X4_Y,UXO?\`8UX'_P#3O$1]
M#5]`?CX4`%`!0`4`%`!0`4`%`'YK_P#!2W_DG/PZ_P"QUO/_`$Q7=?G?B9_R
M(<)_V'TO_4?%'W?A[_R.L5_V!5/_`$_ACX"^&?\`R+EA]+__`-.$E?.87_DE
M,D_[C?\`J7CS?//^2ES7_N#_`.HN%.\N^EO_`-?<'_H1K3+M\;_V"5_R1Y5?
M_ES_`-?8?FRW7G'012??@_ZZG_T3-711_AXO_KTO_3]$B?Q4O\3_`/2)F"NO
M0R1+!H\#ZU=(J1,+1T2PMY0NUA>:FX,$.P@[XX_/G7'$+'`//B\1&6*Q*H+V
M[]K4^%KD7OO>?PJW5+FE_=9]U@>!<9A*.$Q7&&,AP5EM6E&K'Z]2J3S3$TN6
M,HO`9-#EQM=UDU]6KXE8++JK:Y\PI04ZD8+K1[J^LY?[>O!<HQ4MIE@&M=+5
M"R*L<I)-S?$')9I95C8X(@3%5@\-[>O&&*ESPE&I>G&\(:4YM)V:G+5:WERR
MV<+:&\^,LOX:KPJ^'^4O*L1AN14\ZS)T\=G3J<_OUJ"<?[-RQ2BU&E'"82>,
MH1YD\SKN7,NALX(+6UMX+:&*W@BB18H8(TBBC7`.U(XP%09).`!UJZ\(4J]:
MG3@J<(5)J,8I1C%*3LDE9)+HEL?$XK'X[-*]3,,SQM?,<?B[5*^)Q5:IB,16
MFXI.=6M5E.I4FTDG*<F]-SB?`7_($T3_`+!!_P#1D%=^%_Y)+!_]A%+\L:?H
M'C?_`,GIX]_[#ZW_`*1A3OZ\L_-RM)_Q\6WTG_\`0%KOP_\`N.8?]P/_`$XS
M"?\`&H?]O_\`I*))ON#_`*ZP?^CHZPPW\27_`%ZK_P#IBH:5/A7^*'_I<2*T
M_P!4W_7S>_\`I9/71F?^\4_^P7`?^H.',\/_``Y?]?:W_IZH6J\\W"@#T/X%
M?\E=^&O_`&-=C_Z:IZ^[X?\`^1S6_P"P7$_^I[/$Q_\`ND/^OE/_`-,'[-U]
MR>*%`!0`4`<7\0/^19D_[#GA'_U+=#JZ?QQ]12V9^,/BG_D8[[_K[N?_`$LL
M*\+C3^!2_P"W/_597(X2_P!TG_V&YM_ZN\0<C-_JKS_KUB_]$V=?.8/_`'G*
M_P#L-J_^G<6?0U?X>)_Z\Q_])I&]%_JHO^N:?^@BOC\5_O.)_P"OM3_TMGJT
MOX=/_#'\D25@6%`&;;?\?<_UF_\`1J5[V/\`^17@O^X/_IJ1PT/]YJ_]O_\`
MI2,#PK_Q^^,/^QIN/_3=IM?/8?\`W>K_`-AF(_\`3.%/V#Q-_P!T\*O^R$RW
M_P!77$)V-6?EI%/_`*F;_KE)_P"@&NC"?[UAO^OM/_TM$5?X=3_#+\F49?\`
MCYE_Z]KW_P!%Z=7KX;_<*'_85@/_`$YF9R5/XT_^O5;_`-)PYIUX!W!0!E3.
M%U""08*QV\P9MRJJD.JD,[$*I4NN1G(W#CD9^CPE*4LCQ=!WC4K8G#N$>63G
M)<DY)QA%.<E)0GRM+E?++5*,FO/JR4<92GO&%.=W=))II.[=DK75];JZTU5_
M:_`/P-^(_P`1WMI=,TB33-%G<B37]6#V6FPQ*&W211N%N=18,%79"@W><C`%
M`[+Z.6\,5YRC4Q*>$IK;GC&=>7_;EW"CTM?GJ*TGS*\3GQ&90BG&G^\DNS:@
MOG9.7G;ECMH]3[S^'W[+OP[\'+:WFKV\GBW7(HE$MQJH0:7#)]UUL=)C4(D#
M1;HI$N'N!,DLBR#RW$4?V>"R[!X!2^JTN2<OCJ2DY5)]6YS;N[O6RLDV[)79
MY%;$5:]O:2NH_#%)*,>BLEM^9])HB1(L<:K''&JHB(H1$1`%5550`JJH````
M`%=IB.H`*`"@#CM5\$:1J_C3PAXZNIK]=7\$Z9XLTO2((9H$TZ2'Q@-"34Y;
MZ%K9I9IXT\/VBP&.>)%$\YD24M&8>.K@J-7&83'2<E6P,*\*:32A;$>R4W)6
MNVE2BHVDDKRNGI;Z/`<3YAEO#7$7"N'IT'EW$V)RK$XN<X3>(C/)WCGAH4)J
MI&G"G-X^JZZG2J3DZ=+DG32J*IV-=A\X%`!0`4`%`!0`4`%`!0!^:_\`P4M_
MY)S\.O\`L=;S_P!,5W7YWXF?\B'"?]A]+_U'Q1]WX>_\CK%?]@53_P!/X8^`
MOAG_`,BY8?2__P#3A)7SF%_Y)3)/^XW_`*EX\WSS_DI<U_[@_P#J+A3N[PA5
M@)(55NH"22```2223T`%:9=H\;TM@Z__`*2CS*L)3EAZ=.+E.5:G&,8IN3DW
M9)):MMZ)+5O1&5_;HO7:#0K8ZH4+))?>9]GT:WD7*^6]_L?[5(&'*6<=P5QB
M0QY7=XWM^=\M"/M;;RO:FGVYM>9^4%*W6VA^B_ZC/):%+&<<9BN%855"=++/
M9?6>(,32DE+VL,KYZ*P5%P:<*V;8C+XUN9/"1Q2A5]G&=&N+MD.N7YU!)&*'
M3K:-['2E4QSLRR6ZS/+>@J5C87,LD;!?]4NXBMZ-!SIXKV]1S4:2M"-X4_XU
M)6E%2]]6=K5'*-TGRII6SK<8X')WA8<$9%#A^M0JN2S7&5*69YW*4:24)T<5
M4PU+#Y9.%2$JU*IE>%PV,HRGR?7:L8IO=M(XX;6WBBC2*-(8U2.-51$4(,*J
M*`%`]`*WQ$(T\17A3BH0A4FHQBDHQ2DTDDK))+1):(^(JXK%8VI+%XW$U<7B
M\1^\JUJ]2=6M5G))RG4J5'*<YR>KE*3;>[$O/^/:3_@'_HQ:VP'^]0_PU?\`
MTU,YJW\-^L?_`$J)+%_JHO\`KFG_`*"*RQ7^\XG_`*^U/_2V52_AT_\`#'\D
M<)X"_P"0)HG_`&"#_P"C(*[<+_R26#_["*7Y8T_2_&__`)/3Q[_V'UO_`$C"
MG?UY9^;E:3_CXMOI/_Z`M=^'_P!QS#_N!_Z<9A/^-0_[?_\`2423?<'_`%U@
M_P#1T=88;^)+_KU7_P#3%0TJ?"O\4/\`TN)%:?ZIO^OF]_\`2R>NC,_]XI_]
M@N`_]0<.9X?^'+_K[6_]/5"U7GFX4`>A_`K_`)*[\-?^QKL?_35/7W?#_P#R
M.:W_`&"XG_U/9XF/_P!TA_U\I_\`I@_9NON3Q0H`*`"@#B_B!_R+,G_8<\(_
M^I;H=73^./J*6S/QA\4_\C'??]?=S_Z66%>%QI_`I?\`;G_JLKD<)?[I/_L-
MS;_U=X@Y&;_57G_7K%_Z)LZ^<P?^\Y7_`-AM7_T[BSZ&K_#Q/_7F/_I-(WHO
M]5%_US3_`-!%?'XK_><3_P!?:G_I;/5I?PZ?^&/Y(DK`L*`,VV_X^Y_K-_Z-
M2O>Q_P#R*\%_W!_]-2.&A_O-7_M__P!*1A>&U,&L>,K4X.W7+>[WCC(O](L)
MA'MQP4"@9SSGH,<_-4)V^LT+?PZ\JG-?_G[2HJUK:<OL][ZWV5M?V/Q"C'%\
M,>$6<Q;@J_"];+?8M?"\HX@SFBZW.GJJ[KMJ'(O9J"O.;E[O7UN?E1%/_J9O
M^N4G_H!KHPG^]8;_`*^T_P#TM$5?X=3_``R_)E&7_CYE_P"O:]_]%Z=7KX;_
M`'"A_P!A6`_].9F<E3^-/_KU6_\`2<.77F2,'D?+]YB0L:8Z[Y#\JD<<<MR.
M,<UY-+"U:C@E%WG\$8Q<ZD^WLZ<??E>SM*RA[K7/S*QU2J1A?56CNV[1C_BD
M]%;MJ]5I8]I^&_P"^(7Q-"7EG:Q:%H#;MVN:T)[>W*J2H%E81J;G4IF*N`#Y
M,850SL@DB,WUV`X6K25.IB9+"PW<6E4KNVG5*G15TFE'GFM??>EO*KYG"/-&
MFG4:T3^&"_\`;I=M>5/MN?:GA/\`97\#>$;>"\N8Y_%^LVLHFE_M:.Q6WN+5
M8I5?3+&V>'[/9F0N@,[`-(L00O!O\Z+Z*ME<<)A_^$N,J,E456O"$H^VQ<(1
MJ+V*Q%?G=&<I3YHU8NG)-.$:N'Y_;4_ELZEF6+P]-X7$5$\//GJ4*+I4IXJ@
MJ<XSPE.M.+CAI5).G)5H^SG^[5.-?#<_UBEZ_?ZQ;68:W\.W.IL]C;6TUS%'
M=PRV=O&\DT*6M^FK6][/I$ELMK,TRR)IL,*$+=7,+F$5X6.S:E1E4AD^)Q=2
MMAJ=.K77MXU*4.><X^SQ7URGBZV$J4?93E752.!HT8OEQ>*HU'01\-F6>4,/
M*I3R#&8ZM7PE.E6Q"^LPJT8*I.I!4L9_:%+'8C`U,/[&I/$JK#+:%"$N7'8W
M#U98>)JCQ7]CTFRO+JSO]:NGD,>HQ>&-'O[F33D,%Q=I<SZ7=,M^EL88X$C`
MADGG:YADA@,4A:/O7$7U7+<+BL1A<1FF(E+EQ,,JP6(J2PR=.I6C5J82JUC(
MTG"-.--*G.OB)5:52CAY4IN4/37%?U/*,%C,5@L5G6*G/DQ=/)<OQ5:>#BZ5
M6O&M5P-=QQ\:+IPIPI*-&IBL5*M1JX?"RH5'*GOZ/K6E:_8IJ.CWT%_9L\D7
MFPD@Q3PMLFMKB)U62UNHG&V2&9$D1N'4'BO9RS-<NSC"1QV5XNGB\+*4H<\&
M[PJ0?+.E4A)1G2JTY>[4I5(PJ4Y:3C%Z'OY/G659_@89CDV.IX_!RE.GSTV[
MPJTWRU*-6G)1J4:]*7NU:%:$*M*7NSA%Z&I7H'J!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`'YK_\%+N/AS\.NV/&MY[8_P")%=U^=^)G_(APG_8?2_\`4?%'W_AQ
M2JU\^K4:-.5:K4P=2,(0BYSE)U\-91C%-R;Z))L_.GX?:A>C0K*TTS3GNYD6
M]\RYNW>QTV#??D@?:3#(]U($?=LMXW'RE6=&Z?(X;$S?#F3X:C0G)T?:\]2:
ME3I1D\5C)1C&4H_O7RRNW24HQ:<)RC/W5^AYKP9@,LSC,,QXTSZGD,:KH^RR
MO"0HYEGU6,<)2YG6P$,31IY5'VE.-'_A6Q&%Q/[Q5J6#Q%*/O=O<:*UR]M-K
M5VVIM]H@5;%4^S:/#D_/BP#N;MCTW7DEQM`_=B/<V[;+\-&I+%O$/VW+A*S4
M-J::2L^2_O-='-RLTG&S/'Q/&T<IH0P?!.5PX9A*O'GS-U%B^(*\4WR1>:.G
M26`A%;T\GP^7*JVUBIXI0I.GU"JJ*J(H55`554!555&%55'`````%<Z5M%HE
MLCXR<YU)SJ5)RG4G)RE*3;E*3=Y2E)W;DVVVV[MZLCD^_!_UU/\`Z)FKHH_P
M\7_UZ7_I^B93^*E_B?\`Z1,(/]3#_P!<H_\`T`48O_>L3_U]J?\`I;"E_#I_
MX8_DB.\_X]I/^`?^C%K3`?[U#_#5_P#34R:W\-^L?_2HDL7^JB_ZYI_Z"*RQ
M7^\XG_K[4_\`2V52_AT_\,?R1PG@+_D":)_V"#_Z,@KMPO\`R26#_P"PBE^6
M-/TOQO\`^3T\>_\`8?6_](PIW]>6?FY6D_X^+;Z3_P#H"UWX?_<<P_[@?^G&
M83_C4/\`M_\`])1)-]P?]=8/_1T=88;^)+_KU7_],5#2I\*_Q0_]+B16G^J;
M_KYO?_2R>NC,_P#>*?\`V"X#_P!0<.9X?^'+_K[6_P#3U0M5YYN%`'H?P*_Y
M*[\-?^QKL?\`TU3U]WP__P`CFM_V"XG_`-3V>)C_`/=(?]?*?_I@_9NON3Q0
MH`*`/,?C#XZO_AOX`U#Q=IEE:7]Y9ZUX+TQ+6^,PMFB\3>-O#OA>YD8V[H_F
M0VNLS31X8#S(4W`KD'S,WQU3+<!4Q=*$9SA4P\%&5[6K8FE1D]&G>,:C:\TK
MZ'W'ASPMA>,^+<'P]C<35PF'Q&#SG$NK04'44LMR7,,SI12J1E'EJ5<'"G.Z
MO[.<N5J5FI_B9K.D:=H"VM]J=A9W,^L>%98+:XNX(KB:&'Q5H\L\T<#N'>"&
M&&>620*5CC@ED<JD;,O?+$X;"RI/$XBGAXRDHQ=2<::<MDDY-7>JT6I\3&G4
MJ*2ITY3<5=J,6[+N[)V/QR\3,K^(;QD961KJX964AE*F[L""I'!&.XKR.,VG
MAZ5G=>YM_P!BRN8\)*V$ET4L9FLEYQEG5>46NZE%IIK1IIK1G)S?ZJ\_Z]8O
M_1-G7SN#_P!YRO\`[#:O_IW%GT-7^'B?^O,?_2:1O1?ZJ+_KFG_H(KX_%?[S
MB?\`K[4_]+9ZM+^'3_PQ_)$E8%A0!FVW_'W/]9O_`$:E>]C_`/D5X+_N#_Z:
MD<-#_>:O_;__`*4C$T3_`)&/QK_U_P"B_P#I@L:^6H?[QC/\5/\`]-1/V/C7
M_DW?@S_V+.(?_6GS,ZVNL_*BO*ZLC1H=Q<&,$?=#,"H&[H6R1\BY8Y&!WKNP
M>'J^WHR]G)N$XR4(J]2?*TURTU[UG_/)1IJS3G>R>-6<5"2NE=-7;M%:6UEM
M=?RJ\O*VI[/\/OV>OB-\0KB"\ATB31-#F1F.NZZ)+&P:%UMVQ:VA'VK4EF2%
MD5X8I8UDA*S^2&5F^RR_A_%O#PI8BHL'2]R?+%1J8B\'5=-\[O"C*/MZC3A%
MS@W'WV_A\BOCZ49MTX^UDKJ[;C"S45+1:S3Y(K5I/71=?O;X;_LT?#[P`8+Z
M\@/B_7H&22/5-<MH/LUK*H^9K#2(]UO`/,".AF-S)$T4;1R+(&=_J,)@,)@8
M*&'HQB_M3=Y5)/364Y-R>JNE?E71(\VK7JUG^\FVEM%:17I%67X7[GT0JJBJ
MB*%10%55`5551A551P````!788BT`<GXJ\+OXEBT_P`K5[_2Y=,N7NHH8)9C
MI>H,\1A\C6[&VN+:;4+159G1(KRU=)-LBR`K@_.<1</RSZG@^3,\1@*F`JRJ
MPA"4WA,0Y0=/V>/P]*I0JXBC%-RA&GB</.%3EJ1JIQL_DN*^%Y\34LO]EG&*
MRNKEE:5>%.G.H\#BY2ING[+,\+1JX:MBJ$(MSIPI8S"U*=;EJPK)QL_/K;X0
M3.EW%?>*-1M+6>>6[M;'09;V"WLYYS%YL._6K[4I)M//DE_(S&`;J1`0D,.S
MOX7RC+N&L)0<,MHRS3VKG7K*MCL1AW!XA5W3PE#,<5C?J,I^SH?O\-*GBL-.
MDY8*OAHU.2'X[6\!<PS669X?-O$#,\ORC$5*F(P6`R-U<+#!XBM"G3J4ZM;,
M,1F=7&Y?^[J5%@:GLZ,_KE6C44J>%P;AZUH^G-I6GV]E)>7&HS0J1+?W:P+>
M7;@X66Z:WBC6:98A''YK`R.(E:1WD+.WJM4XV5*G[.*C!/K*<HPC&=6;2C'V
ME:2=6IR1A3YYR5.G3IJ,(_NG#V45<BRG"Y;7S/$9SB*"E[7'XN-".*Q+<GR2
MQ$J%.E&K4I453PZKU5/$UJ=&%3%5\1B)5:]33I'MA0`4`%`!0`4`%`!0`4`%
M`!0`4`>>>,M>\=6MY8Z!X#\(0ZIJ-_";BX\4^(]0ATWP1X;ME,Z,VH+9S2ZQ
MK6K,\*"'3-/L4CD$P-SJ%BF';S\97QT)PP^!PBJU)J[KUI*&&HQU7O\`*W6J
M5-%RTJ<$G?WZM-:GV'#>4\+5L-BLUXKXBG@,%A)^SIY7EU">(SK,:G[MI4'6
MA3R[!81*<O;8[%XJ52FX-8?+\;.\%^<G_!0CPMK&F>`_AWJWB7QCK'BK6IO$
M]W9S(8+30_"]EOT>>XG&A^&-/5A;1F>,>7-J=[K%_'$?):_D3(/Y[XAX2K2R
M;!XC$8RIBL1]<IT^E*A%2H8B4E3H0T5Y07+*K.M6C&\?:N+=_P!%X'XVJ87,
M,TRSA+*J/".68G"S=2IAZM7$YQB:<*M&G"GC,YJ\M9QE3FUB*&74<KR[$2]^
M>`322^./AG_R+EA]+_\`].$E>5A?^24R3_N-_P"I>//C,\_Y*7-?^X/_`*BX
M4[R[Z6__`%]P?^A&M,NWQO\`V"5_R1Y5?_ES_P!?8?FRW7G'012??@_ZZG_T
M3-711_AXO_KTO_3]$B?Q4O\`$_\`TB80?ZF'_KE'_P"@"C%_[UB?^OM3_P!+
M84OX=/\`PQ_)$=Y_Q[2?\`_]&+6F`_WJ'^&K_P"FIDUOX;]8_P#I426+_51?
M]<T_]!%98K_><3_U]J?^ELJE_#I_X8_DCA/`7_($T3_L$'_T9!7;A?\`DDL'
M_P!A%+\L:?I?C?\`\GIX]_[#ZW_I&%._KRS\W*TG_'Q;?2?_`-`6N_#_`.XY
MA_W`_P#3C,)_QJ'_`&__`.DHDF^X/^NL'_HZ.L,-_$E_UZK_`/IBH:5/A7^*
M'_I<2*T_U3?]?-[_`.ED]=&9_P"\4_\`L%P'_J#AS/#_`,.7_7VM_P"GJA:K
MSS<*`/0_@5_R5WX:_P#8UV/_`*:IZ^[X?_Y'-;_L%Q/_`*GL\3'_`.Z0_P"O
ME/\`],'[-U]R>*%`'+^(_&GAGPHJ_P!MZM;VEP\1F@T]-USJ5Q$"R"6'3[97
MG:W\U?+,Y18E<JKNI(KAQ^98#*Z2K8_%4\+3;M%S>LFE=J$5>4VEK:,6S:AA
MZV(ER4*4JDENDM%ZMV45YMH^"_VF_C/J'BCX<:UINF6L6DZ"NO>")'FDE$M_
M-]A\?>&;VWN;J]7;!I9CF@BW6]LUTZ-'N^T-&65/S3B;BJMC:3P&$PSPF'E.
MC)3KQ_VRNX5Z52D\-@T^:,6X>UC/$*,*L%R7IU'&$_V7P&AAGXBY;/#U/[0J
M1RSBF$I4'_L=%QX5SM35?&6=)R4^6C.EAW6Q%*I-3=&5*%6I3\C\1_$ZR5Y5
MM+FX\2ZM/F6::>YOI[7S!MBWW^H7!:YU9E0!&W2%7&P';T3AAEN.KU99EF5>
M>$A'EIK$8F5.OF%16<XNA"4IT<"VU[2BZ:=?#M2Y*]36<_RYT%7I1PV*DL0I
M-S>"PKJ4,OA]GV5><5#$9C!1E*E7CB''!XR+YJF`I>[3I^*ZAJ%UJ^H3:E?"
M%;AC;Q[((HH(U5;O8=R0HJO)B"-/,;<Q6)06(`"^I4JQHX.AE^'G.6%A]:JI
MU)3G)R>#YTU*I*4HI^VG)Q7)'FFWR)IREUTZ:4W4<8P<52A&,(QA&,55Y>51
MBE%6Y(I;VC%*]M%@S?ZJ\_Z]8O\`T39UZV#_`-YRO_L-J_\`IW%G/5_AXG_K
MS'_TFD;T7^JB_P"N:?\`H(KX_%?[SB?^OM3_`-+9ZM+^'3_PQ_)$E8%A0!FV
MW_'W/]9O_1J5[V/_`.17@O\`N#_Z:D<-#_>:O_;_`/Z4C!T-BWB7QA'"AEDF
MU/0X8D3DR2OH=A''$@4%I)&?Y51%=B>`N:\'`8.MB,;C*,(3=12I/V<:<IU&
MO90=U!+:S3YIN$+._,?K_'%6%+PY\&9-I1_LSB'5R2BO^,HS/=OTM9)OR/I7
MX>?L_?$?XB_9[J+3&T+0)Q',FM:]%<6%K<VYRQDL+5H6N+U612$E\LQ,\D;`
M&/>\7W&6<,59?O<5S8.*^&-XSKOUDGR4=D_=BZB3Y>=79^*8C,HQ]RE:J^KU
M4%\MY?-\O6VQ]^_#K]G'X=_#V6WU%;2?Q%K]NIV:OK9200LR;)/LFFQ!;6!#
MM1@)$G9&0-&ZFOL<)@,)@8<F%HQIW=W+><G:UY3=Y/3SMJ^[/)JUZM9WJ3<K
M:);)>B6B/?*ZS(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/S
M7_X*6_\`).?AU_V.MY_Z8KNOSOQ,_P"1#A/^P^E_ZCXH^[\/?^1UBO\`L"J?
M^G\,?`7PS_Y%RP^E_P#^G"2OG,+_`,DIDG_<;_U+QYOGG_)2YK_W!_\`47"G
M>7?2W_Z^X/\`T(UIEV^-_P"P2O\`DCRJ_P#RY_Z^P_-ENO..@BD^_!_UU/\`
MZ)FKHH_P\7_UZ7_I^B1/XJ7^)_\`I$P@_P!3#_URC_\`0!1B_P#>L3_U]J?^
MEL*7\.G_`(8_DB.\_P"/:3_@'_HQ:TP'^]0_PU?_`$U,FM_#?K'_`-*B2Q?Z
MJ+_KFG_H(K+%?[SB?^OM3_TME4OX=/\`PQ_)'">`O^0)HG_8(/\`Z,@KMPO_
M`"26#_["*7Y8T_2_&_\`Y/3Q[_V'UO\`TC"G?UY9^;E:3_CXMOI/_P"@+7?A
M_P#<<P_[@?\`IQF$_P"-0_[?_P#2423?<'_76#_T='6&&_B2_P"O5?\`],5#
M2I\*_P`4/_2XD5I_JF_Z^;W_`-+)ZZ,S_P!XI_\`8+@/_4'#F>'_`(<O^OM;
M_P!/5"U7GFX4`>A_`K_DKOPU_P"QKL?_`$U3U]WP_P#\CFM_V"XG_P!3V>)C
M_P#=(?\`7RG_`.F#];O$_CCPUX02/^VM1CBNIU#VNF6X^TZI<QDNHFCLHLNE
MJ'C9#<R^7`KE4:56=0WU.8YI@,IH?6,?B8X:FW:-[N4VM>6$(ISFUU48NRU=
MD>9A\-7Q,_9T*;G);VT27=MV27JSYF\7_'K7-1%U#X=\KP[I,.\/J#/!+J,L
M*DC=<:A.IL](C:-F26*U2ZN(F19(KQ3\M?"9MQEC)N.&RV@\!&LU&-2O#VN.
MJ)]<-E\&Y1<EK1GB7"E5NE>F[R71A:>%J>T^KWS:K0NG[&7L\!3FO=Y:^827
MLFH3]W$4\(L1B:"3;H3=HR^3/$7Q1MVFNC:R7/B+59W)GGNYKH6?F$;&>YN;
MC_2M3*[1$YD*HP4`%1\H\-Y=BJM:.,S/%3PO);_:*LHXC,)V]Z'L_>GA\#O[
M6A"AS5Z#?\2JH^T.N%"5:$Z>*DL3&HFG@:-Z.74D])4ZEHPQ&8*W[FO+%..&
MQ,4VL'A^=TE\[_$36]8U[P_<S:I?SS1QZCH1@LPRQ6D*OK6EL@6W@2.(,L<H
M3=L+_+RYR:SS987`X6>'P.&A2=65-U*K4I59RIXM1;=2I*=27-4I>TUFH>]_
M"BXIG[-X'1G/Q#RMSE[E+*^)8TZ<;1A"+X4SCEC&$5&$5&,N5)1NDOB:=C65
M$CO0$4*/LAZ<$XF4#)ZG`]:[)U:E7*FZDW)K&*UWM>C)NRV5WJ[6U/RN,8PQ
M*44HKV7Y25A!UD_ZZP_^E\]5+X:/_7JM_P"J^@);S_Q0_P#3\S+F_P!5>?\`
M7K%_Z)LZ^@P?^\Y7_P!AM7_T[BSAJ_P\3_UYC_Z32-Z+_51?]<T_]!%?'XK_
M`'G$_P#7VI_Z6SU:7\.G_AC^2)*P+(C*.%0,Y)"+M!VEV.U45L?.Q;"[4#MG
M@`GBNNC@ZU6<*:C:<K6@O>J6WO[-:QTU3J>S@U9\ZB[F4JL(1;OI'J](_P#@
M3T>NEH\SZ6OH>V?#;]F_XB_$#RM3^Q1>'O#MX8)H]9UKS8#/9SD22RZ?IJJT
MUX#&&\MY%2,N(PQ569E^]PV0U:U#"1Q4I82%!+FIQ<)U).*48?O5_!:C?F4$
MY7DUS.R<?#J8V-.=7V251RVD[J*OJ_=?Q:VM?31:;W^EOV??@OX*\+?%#X[Z
M5=:=;>)+SPGKW@.PT[5]:M8I[@0ZK\-=`U6^`M#NMXU:[O92!Y;%51`&^0&M
M<CPU#"9KQ'1H4U"%*OA.7JU?`T92]YW?O2E)O7=L_3^/JDZGAKX'RG*[EE7$
ME^BTXKS1+1::))+T/N&OIS\<"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`/S7_P""EO\`R3GX=?\`8ZWG_IBNZ_._$S_D0X3_`+#Z7_J/
MBC[OP]_Y'6*_[`JG_I_#'P%\,_\`D7+#Z7__`*<)*^<PO_)*9)_W&_\`4O'F
M^>?\E+FO_<'_`-1<*=Y=]+?_`*^X/_0C6F7;XW_L$K_DCRJ__+G_`*^P_-EN
MO..@BD^_!_UU/_HF:NBC_#Q?_7I?^GZ)$_BI?XG_`.D3"#_4P_\`7*/_`-`%
M&+_WK$_]?:G_`*6PI?PZ?^&/Y(CO/^/:3_@'_HQ:TP'^]0_PU?\`TU,FM_#?
MK'_TJ)+%_JHO^N:?^@BLL5_O.)_Z^U/_`$ME4OX=/_#'\D<)X"_Y`FB?]@@_
M^C(*[<+_`,DE@_\`L(I?EC3]+\;_`/D]/'O_`&'UO_2,*=_7EGYN5I/^/BV^
MD_\`Z`M=^'_W',/^X'_IQF$_XU#_`+?_`/2423?<'_76#_T='6&&_B2_Z]5_
M_3%0TJ?"O\4/_2XD5I_JF_Z^;W_TLGKHS/\`WBG_`-@N`_\`4'#F>'_AR_Z^
MUO\`T]4+5>>;A0!<\)WKZ;XC\-7T5Z^G26FLVDR7L=]+IKVQCT]B)!?0NCVX
M'0L&'!(/!(/TU.=>C/-*F%G5IXBG@<1*G*C#VE5268IKDIWBIOO%M)JZ=U='
MDXB"J4</!PC/]_1?+.M.A!N-)22G5IQG*,6U[UH24E>,HRC)I^IZ]\3;59[A
M=/637KYVW2WERUPEB9MB`R3K*_GZG)M5$:6=P`R*RL,?-XBRW$2?UG,,3/`N
MIK4J3J1Q.95+.RMB7%QPB^+EI8:/M)4G.G7]LE'ESCA_;2_VN4<PY+JGAZ<)
MX;+*2:U4\)[27UZ?PMU<;*I3A5A"MA:6%DY\WE.I:GJ^M2>9JVH3SH""MHLC
M)9PD<@16RMY47ID*7X'SX``WCB\-@H.EEN$A0O>]5I.K/SG4:]I4=TFN>?LW
M=IT;MM^@J$Y\OMJCE&*2C!:0BEHE&"]V*2TT5U96EH5%54&U%"@=@,=./SP!
M7!.I.I+FJ2<I=V[^?R5WLM#IC%05HI12Z(XKQ0/,TO3K4DB&]\2>&+6X48!>
M%[W3W*AB"4.^-#D8/RXZ$@UGGQ48])5N5^GUVM_DC]1\%VL/GG$>9PBGB\FX
M1XJQN%E+FY:>(I\/XBG&;BFE->SJU(.$[QM*]N91DNL_Y?A_UZ-_Z.6NQ?\`
M(I?_`&%K_P!,R/R?_F*7_7I_^EH8.LG_`%UA_P#2^>MI?#1_Z]5O_5?0)6\_
M\4/_`$_,RYO]5>?]>L7_`*)LZ^@P?^\Y7_V&U?\`T[BSAJ_P\3_UYC_Z32-F
M*0>7$J`N3&O3IE4W$#`)=L`\(K$8YQFOFYX*M7Q=>,82<W5G:$8N=1KG:ORJ
MRC%:-RJ2IQY;N+E9H]"-:%.E3;:2C&-VVE%:+2_5^45)WWM<^A/AW^S5\1/'
MZQWU[;CPEHI=3]L\06MU!=36YV;GT[2#$LDTC!CL:Y:-`89-VS*++]5@.%IK
MDEBY_5HJUZ=.2E6E:SM.LKQ@MXN-%*Z?O2DXJ3\NOF<5=4ESM;2DK07I#=]'
M>3WV2NT?=WP[_9X^'7P]6*ZATT:]KB1(DFLZVOVMPRJ%D:TLI6>"Q5RJN413
MM890J.!]?AL)AL''DPU"%!62;C%*4K=9R2YI-VNVV]3RJE6I5=ZDW*VR;=EZ
M+9?(]UKH,SYY^%G_`"6O]I__`+&WX9?^JC\*5\_E?_(ZXF_Z_P"#_P#4"@?L
M''?_`";/P-_[%7$O_K69H?0U?0'X^%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`?FO_P4M_Y)S\.O^QUO/_3%=U^=^)G_`"(<)_V'TO\`
MU'Q1]WX>_P#(ZQ7_`&!5/_3^&/@+X9_\BY8?2_\`_3A)7SF%_P"24R3_`+C?
M^I>/-\\_Y*7-?^X/_J+A3O+OI;_]?<'_`*$:TR[?&_\`8)7_`"1Y5?\`Y<_]
M?8?FRW7G'012??@_ZZG_`-$S5T4?X>+_`.O2_P#3]$B?Q4O\3_\`2)A!_J8?
M^N4?_H`HQ?\`O6)_Z^U/_2V%+^'3_P`,?R1'>?\`'M)_P#_T8M:8#_>H?X:O
M_IJ9-;^&_6/_`*5$EB_U47_7-/\`T$5EBO\`><3_`-?:G_I;*I?PZ?\`AC^2
M.$\!?\@31/\`L$'_`-&05VX7_DDL'_V$4ORQI^E^-_\`R>GCW_L/K?\`I&%.
M_KRS\W*TG_'Q;?2?_P!`6N_#_P"XYA_W`_\`3C,)_P`:A_V__P"DHDF^X/\`
MKK!_Z.CK##?Q)?\`7JO_`.F*AI4^%?XH?^EQ(K3_`%3?]?-[_P"ED]=&9_[Q
M3_[!<!_Z@X<SP_\`#E_U]K?^GJA:KSS<*`,:508H>VV7(X4_=TIV'4'NHZ?7
MJ`1]3AJDJ>(Q?+UHV>LEH\WIP?PM7TD]'=/9IQ<HOS:D4X4O*?9/;"R:W3ZI
M?GNDUL*H0!5`4+T`XQW/XYKYB4I3DY2;E)]7Y*R^2222V222T/1244DERI;(
M6I&%`'$^)/\`CST/_L;/"O\`Z565:YY_$PW_`%__`/=VN?I_@]_OO''_`&0W
M%O\`ZHJAU9XOAV`M&]L8F6NU)_V2TEJ\9&R_[@L_*-L3VM2?_I:(T#NQ2*-G
M:20&,*K-O\JZGG;8B@O+^[Y'EJW')('([:>'G5E2I0C*=6%.2=*FG*HO:8.A
M15TO=I\LTU+VDH-6=E*5HO%SC!2DVHQ<E:4G:/NU9R]7=;<J?FTM3Z'^'W[*
MOQ&\:O'<ZS:CPCX?N#;B2]UA9(=4>T2-$E:QT49EDN#LADC%T8('4LPG5XPC
M_:8#**D'@J]:7L)T)U:LJ,>6;YIU*DH)U6E;E4VGR1B^5N$G*]UY%?%1?M:<
M%SJ2A%2=TK1BD_=OY:7;U2:M8^]/AE^S]X!^&:Q75K:-KNOH(B==UI([BXAD
MA8-'+IUJP:'3)%VC#PC>I+[759&4^UA\-A\)&4,/2C14I.4N5).3;;O.6\FK
MV3DV[=3BG4J5&G.3ERJR3>B2TLELMNA[E6Y`4`%`'A?PWT;5[#XM_M%:K?:9
M?V>F:[XI^'LNB7]U:3V]IJ\.G_"WPO87T^F3RHJ7T$%]%-;22PET6:"6(D21
M.J^'EM&K3S;B&K.E*%*O7PCIRE%J-10P5&$G!M6DHR3BVKI23CNFE^I<9YEE
M^+\/O!W`87'4,1C<JRS/X8VA2JPG5PDZ_$^9UZ$,3"+<J-2K0E"O3A449RHS
MIU4O9U(2E[I7N'Y:%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%2_O['2K&]U/4[
MVTTW3--M+B_U'4;^XAL[&PL;.%[B[O;V[N'2*UM(+>.262:5U1$C9F(520TG
M)J,4Y.3222NVWHDDMV^B%*481<I-1C%-MMV22U;;>B26[Z%70]>T/Q-I5EKO
MAK6=*\0Z'J,;3:=K.AZC9ZMI5_$DCPM+9:C832V]U&LT4D9:*1@&C9<Y4@.<
M)TY.$XN$X[QDFFO5.S0H3A4BITIQG"6THM.+Z:-73^1JU)04`%`!0`4`%`'Y
MK_\`!2W_`))S\.O^QUO/_3%=U^=^)G_(APG_`&'TO_4?%'W?A[_R.L5_V!5/
M_3^&/SU\#:EIFA>%='N==U32]!M;R/5GLKO7=2L=%M+P6U]=M*MI=:G/!%<R
M`VLZ+'&[.\D1B16DPI\[)<GS3-.&,BI9=@:V*;]OK"#Y%RXO'-\U25J<+:+W
MI1U<8[R2>/%&98#`<19M+&8NEAU'V&DYI2UPN%M:"O.7_;L7HF]DSTF[Z6__
M`%]P?^A&N'+M\;_V"5_R1SU_^7/_`%]A^;+=><=!%)]^#_KJ?_1,U=%'^'B_
M^O2_]/T2)_%2_P`3_P#2)A!_J8?^N4?_`*`*,7_O6)_Z^U/_`$MA2_AT_P##
M'\D1WG_'M)_P#_T8M:8#_>H?X:O_`*:F36_AOUC_`.E1)8O]5%_US3_T$5EB
MO]YQ/_7VI_Z6RJ7\.G_AC^2.$\!?\@31/^P0?_1D%=N%_P"22P?_`&$4ORQI
M^E^-_P#R>GCW_L/K?^D84[^O+/S<K2?\?%M])_\`T!:[\/\`[CF'_<#_`-.,
MPG_&H?\`;_\`Z2BP899ODABDE=2)F2)&=EAMS]HGE*H"1'%!%)([=%2-F8@*
M2,\#2JU\0J-"E*M5G3KJ,(1<YR?L*FD8Q3;?DD.O.%*FYU)QIPC*#<I-1BES
MQU;=DEZF)H6LZ/K$5_\`V/JVF:K_`&=?30Z@-,U"TOVL);JZOGM8[U;69S:/
M,EK=&(2A#(+6;9GRGV^GG>5YE@GA\5BL#7PM"K1PE&,ZM.5-.I2P.&YX6DDT
MXNZU23E"I&+<J=11X\OQ^!Q3JT<+BZ5>I2E4G*-.I&=HSK5%%WBVM;=[I.+=
ME*-]RO!/2"@#(?\`U47_`%T/_IHEKZ:C_O&*_P"O2_\`5S1/.E\%+_$__429
MKU\R>B%`!T]@/PQBA)MI)7;V0;>5CB/$0=[;0(X8I)9)?%OA58$B1I'FD^V6
M:+'%%'F29RXVA8U8D\#)KMS7#SK8G"48>]5>+IT_9K22E4QM3D3;7)!RYXVY
MY1M=721^E^$-14\7QS)^[%<"<7RYNEHY%5OHM7:SV3/K?X>_LN_$7QM<6^IZ
MO"GA+P_)'L6^U-8I;ZYC\U6%SI^DPSEI;8IF2*6XDCCFVH8R8Y%G3[K+N''#
M"NCC7[!>UYU&C4YIVY.2TZO+:-[M2]E&+<?=YDI23_%*^8?O%*C[UH\K<HVC
MO?2-[NVEN9O76VB/O3X=_`/X>?#EHKW3]+_M7756%GUS62+VZ2YBVM]HT^"0
M&'2V$@)C,""2-25\UMSE_I,+A,-@J2HX6C&C35KI;NVSE)WE)^;;U;[GG5:M
M2K+FJ2<GY]/1+1?(]JKI,PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`_`+_@I3^V!9_$#4+G]GSX>7%E?^#O#FK:=?^,_%5I/)*==\3Z8MZ!X
M=TN:UO&M;GP[I\EU;R7$LL+23:G8*(3'#8"74?L,CRUT(K&5DXU)IJ$'IRQ=
MO>=U=2E9VL](O6[E9?#<0YLJ\G@,.U*C3:=2:?Q3C?W(V=G"-U=M:S6EE&\N
M1_X)A?M$:CX`^+,7P:U[59CX%^)S30:/:7=V5L=#\>PP^=I=U9QREE@;68+=
M])EBA"-<7,VE,Y(M@#IGN"C5PWUFG&U7#[M+65/9IVWY7[VNRYNYCPWCY8?%
M+!SDU1Q&D4WI&JMFETY[<K2W?+V/Z*Z^+/OPH`*`"@`H`*`/P)_X*K^/OB%X
M<^.?@KP]HWC;Q3I?AP_#+3/$5EI>G:G)IEG8:SJ.N>./#FK7%H^FK;S&2ZT>
MTAAG:>69VCN9(B_D,D2?5Y%@\'7PZK5L+2JU\/7DZ<YTXSG3?LE#F@Y)\DN2
MI4AS0Y7R3E':4K_%<28W&X;%+#T,76H4*^'C[2G"I*$)KVLI<LU!QYX\U.G.
MT^9*48O>,;?D1(\DLCRRR/++(S/))(Q>1Y&)9W=V)+.S$DDDDD\U].DHV2TM
ML?(79^O:WTFI66F:E*VZ6_:POI&SG=)=(L[MD]<M(37\OXQ<N><31VY99DON
MK31_0>"?-EF42_FI81_?2BS4KYD]8BD^_!_UU/\`Z)FKHH_P\7_UZ7_I^B1/
MXJ7^)_\`I$P@_P!3#_URC_\`0!1B_P#>L3_U]J?^EL*7\.G_`(8_DB.\_P"/
M:3_@'_HQ:TP'^]0_PU?_`$U,FM_#?K'_`-*B2Q?ZJ+_KFG_H(K+%?[SB?^OM
M3_TME4OX=/\`PQ_)'">`O^0)HG_8(/\`Z,@KMPO_`"26#_["*7Y8T_2_&_\`
MY/3Q[_V'UO\`TC"G?UY9^;G,^+)M0MM!UFXTB3R-5@T'79M+F$<4ODZA%ILS
MV4GE3(\<NVY6)MDB,K8PRD$@_1\-TZ57&8>C6IQJT:F.RV%2$DG&<)8N,91E
M%Z.,HMIIZ-.QY.<3J4L%BJE&3IU:>%Q<H2B[.,XT).,D^CBTFGT:/RWUSQCX
MM\316\'B+Q/K^N6]HTKV=KJNK7U]:633R232_8;2XG>&S5I99&*PHBY<\<U_
M3>&P>$P5.-'!X:EA*,;\L*-.%."NW)VC"*2NVV^[;;U=S\#Q&*Q.*FYXG$5<
M1/\`FJSE-Z:+63>R5EV2ML?3W[)=RZ7/CJS#8CG@\.W+)ZO:2:U%&W_`5O)!
M_P`#K\Y\5%;),`_Y<=%??AZ_^1]OX>NV98V.W^S7^ZK37ZGVA7X.?K84`9#_
M`.JB_P"NA_\`31+7TU'_`'C%?]>E_P"KFB>=+X*7^)_^HDS7Z>P'X8Q7S*3;
M22NWLCT=O*Q$)"2!$C2$YV[03NV@LPC5`SR$*,_(C#KSP<=V'R^O7J1HPC*5
M9[4H1<ZB\Y+2$$K._M)QDDKN-FF\9UX4X\S:4%]INT?ENWY<L6O,YWXC^*O#
M/PHTN:?QWK4-CXBELOM.D>`K+9>^,+][BW,VESW^G(Q@\+Z-<![6X2_U67?+
M:S">RMKS*JWZ)D7`>(Q<H5<1^XP_7V;?-O9J5:48R;M=2C0C36\925VSY/-^
M*<)E\903]KB$M(:7VNO=3:BKV:E4<G;6,9;'QYKG[6WC^YETMO"6B^$O!!T+
MQ%I/B?1]4M-)7Q#XECU3P_J*:GHES?:OXH>^MYY+:YCC+1VFGV%K,H9)+9D=
MU;]+H\&9#3HT:$\)[2G0K4L1"*G.FE6HR4J<_P!U*$I<LDG:<II[2YDSY3`>
M)/%F45\PQ&3X^&75,SR_&Y5B9*A0KNKE^8T98;&8=_6J=>,/;4)RI^UI1IUJ
M=^:E.G-*2U[+]O;]KNPNUO8/C7KSS+OPE[HWA'4K3YT9#NL-1\/3VK85SC,)
MVD*RX901[#R?+6K?58I>4II_>I)GS$<\S6+NL9*ZZ.,&ON<6OP/H_P"%?_!5
MWXX>&+ZW@^*.A^&_B;H1.+R>VM(/!OBE`5*++:7VCV[:2RHQ$C02:,#+Y?EK
M<0;C(O#B.'L+-?[/*5"2V5^>'W/WO_)M.S/1PO%&-I-+$PAB8=6DJ<_DXKDT
M[<FNUUN?MM\"_P!H/X7_`+1/A:3Q5\,]<:^CL9(;?7-"U&)+'Q+X:O+A'DM[
M77-*$TOV<3)#/Y-S!+<6MP;:<6]Q*;>41_+8O!XC!5/9UX<M_ADM8R2W<7Y=
M4[-75TKH^RP6/PV.I>UPT^91LI1>DX/HI1UM>VC5XNSLW9GME<IV!0!^)7[2
M7_!33XL?"[XX?$/X=_#KPW\+]7\*^#-9B\/VVH>)=$\57>LS:II^G64/B2*Z
MGTGQQ86S+;^)!JUM%Y=K&?*MH]^9-Q/U.!R+#U\+1K5IU8U*D>:T904;-OEL
MG!O6/*WKNSXW,.(\5A<97P^'IT94J$N1.<9N7,DE._+4BM)\R6BT7<\._P"'
MN'[2`_YDGX(\?]2WX\_^>377_JY@5_R]KZ?WJ?\`\J.)<59@O^7.'T_N5/\`
MY<?M3^S#\9'^/7P/\#?$V[&D0:UKEE=V_B33]$\Y+#3/$.E:A=:;J5G%:W=Y
M=7-E&7MDN(H;FXED\B[@DWNDJ._RV.PWU/%5<.K\D&N5RW<6DT[I)/>SLDKI
M]C['+<7]=P5#$OE4Y)J:CM&<6XM)-MK:Z3=[-=SWVN0[CPC]IKXJ:W\$O@7\
M0/BCX<L-*U/6O"5CI5U86&MQW<FEW#WWB'2-(E6[CL+NUG95M]0E=?+GC.]$
MR2H*GKP.'CBL71P\VXQJ-IN-KZ1;TNFNG8XLQQ,\%@J^)IQC*=%1:4K\NLHQ
MULT]GW/QB_X>Z_'G_HGGPC_\`/&7_P`V-?3_`.KF#_Y_5OOA_P#('Q_^M6._
MZ!Z'W5/_`)8.7_@KK\=@?G^'7PD8#LMEXQ0\>Y\7-_*C_5S"+:M6^^'_`,@"
MXJQJ_P"8>AIY5/\`Y8:MI_P5\^+49'V[X4_#JX`[6EYXELC@=<&;4;KGWQ^=
M2^&\/TQ%16[J+_1%QXKQ2WPM)^CFOU9]&?"W_@K;\,_$%];:9\5OA_KOPZ68
MVT!\1:'J/_";:'%(1$MQ>ZC8PZ7I^J:=9AS*XBL[;69@JJO[QCFN&OP[7IIO
M#5HUK7]V2]G+R2;;BWZN*/0PO%.&FU'%4)8?9<T7[2/FVE&,DO)*;/U&\%>.
M?!WQ%\.V'BSP)XET?Q7X<U%`UIJVB7T-]:E]B/):S^4Q>SOX1(BSV=PL5Q`^
M8YHXY%*CP:M&I0FZ56G*E..\9*S_`."NS6CZ,^EHUJ.(IQJT*D:M.6THNZ]/
M)KJG9K9I,ZNLS4*`"@`H`*`"@#\)/V[_`/@H'>ZS>ZU\%O@+X@M1X56V?2_&
MWQ$T=Y3>ZU>^;/%J/A_PCJL-P(E\."`1PW.J0(SWSM+':3+8J9M4^LRC)U!0
MQ6+A^\WITG:T5;24T_M7VB_ATO[VD?B<[SUS<\'@9I4DN6I5CO)[.%-WMR=)
M27Q;1?+K+#_X)\_L*P^/Y=/^.7QIT623P39SP7G@#P5J=LOV7QO=Q,S)XB\1
M6\Q+3>$;65$-OI[Q^7JTOSW!.F0/;:U><9M[%/"865JKTJ36]-?RQ:^V^K^Q
MT]YWC&0Y(J_+C<9#]S%WI4VM*C7VYI[P72/VWO[BM/S+_@H-^S/JOP"^*\?Q
M>\`6$NC_``\\::]#J^DWFCD6T7@SQ]OEU6[TB!+94&E0RW%I/J>FK&$C1%GM
MX`JV&!ODV.CB\/\`5JKYJU&-FGKST]D_.R?++=WLW\1SY[ET\#BEBJ$>7#UI
M<T7'3V=7XG%6^&[7-"UENE\)^W/[+'QVTK]H3X,^%/'5O>V<OB..QMM(\=Z=
M:_NVTGQA8VT*:M$UL54VUM=.5OK91N7[/>Q*'9D?'RV8826"Q-2BTU"]Z;?6
M#>FO=;/S6Q]CEF-CCL'2K)IU$E&HE]FHE[VG1/XEY-'T77$>@%`!0`4`%`'\
M_7_!7B%4^,WPPN-N&D^&+0ENY6W\5:ZZCZ`W+?\`?5?8<-O_`&:NNU7_`-MB
MOT/A.*U;%X9_].;?=.7^9^2M?1GRQ^L7AAVE\'^#)&^])HWAMV_WGTVV8_J:
M_F#'Z9_Q2MK5,T_]/S/Z`R[_`)%&2?\`7C!_^F8'7U\N>R12??@_ZZG_`-$S
M5T4?X>+_`.O2_P#3]$B?Q4O\3_\`2)A!_J8?^N4?_H`HQ?\`O6)_Z^U/_2V%
M+^'3_P`,?R1'>?\`'M)_P#_T8M:8#_>H?X:O_IJ9-;^&_6/_`*5$1IEMK-KA
MPQ2"V,SJ@!8K%%O8*"0-V%.,D#WK'&-0Q&*ETC4J/[I29V97@ZN88K+LOH2C
M&MCJM##TW-M04ZTX4X.;C&4E%2DG)QC)I7M%O0X_P/"\&CZ$CX!.APRC!S\D
MZVD\?X^7(N1V/':N_#)QX2P2V_?T7]\<:U^#/N/&3%4<9XR>(%6@VX0S7'4'
M=6?M,+4I8:JK=E5HS47UC9]3NJ\H^`,W4(O.0P8SYMK>Q8]=\&S'ZU])PUIC
M</Y8[+?_`%+B>5FZ_P!BQ*_ZA<7_`.F)'Y`5_4>WR/Y[/K7]D_\`Y#7C#_L%
MZ7_Z5W-?F/BI_P`B/`^6.A_ZCXD^]\/O^1IC/^P5_P#IZD?;E?@Q^N"$@#T`
MYYX``II-M)*[>B2WOT20;>21EJDLYL[:&*626>=8X4CB>5Y&?3GA"Q0Q@R32
M;S@*BG)`&02*^KPM"I5KXU48^WJQI:4H:S;6:4JR3?PP3BDW*3O&+<U"2BT>
M74G&$*/,^2+E\4MDOJTH/3=M/9)6;TNKH^J_AK^RQXW\:+'J/B=Y?!>B2*DD
M#W=M%=:O<Q$%PUMI9N%2V5QY>R6X).V9GY,8BD]?`<+1A"+QE3EV?LJ+:;NM
M55K.,:CTM>%/DIJ2O9M-RY:^9N[5&-[;2GM_V[!-Q]&[RMU[5/VK?BK\,OV*
M/!5KX=^&^EZ;J/QZ\5:<9_#6KZ]8V^MZAX8TF6ZN+6?QM>&YM_L_G17-O>PZ
M9;,I22ZA8S1W%I8S6\WZ'D62T:C7)1C0P5!VDH+EYGOR77O=;R=[I:)IM-?'
MY[G4L%3Y(U.?&5E>'-JH1V]HT]-+-06SDKM-)I_SYZOJ^JZ_JNHZYKNI7^L:
MUJ][<ZEJNK:I=SWVI:CJ%Y*\]W?7U[<R/+=7<T[O))+([,S,2Q)-??PC&G&,
M(14(Q22BE9)+9)+1)=#\VG.4Y2G.3E.3;E*3;;;U;;>K;ZMEG0/#FO\`BG5+
M31/#.BZIKVKWMS9VEIIND6-Q?WD]S?WMMIMC#'!:QNV^?4+RTMH\@;I;F*,?
M,Z@YU\3A\)3]KB:]/#4E*$.>I.,(\]22A3AS2:7-.<HPA%>]*<E&*;:1U8#+
MLPS.N\+EF!Q&/Q,:6(Q#I8:C4KU(T,)0J8K%5W"E&4HT<-AJ-7$8BJTJ=&A2
MJ5JLHTX2DOHV\_8D_:NL=.;4Y_@;XV:V1/,,5G;V.H:@5"[L+I&GWTU\[X_@
M6V+9XQGBN59KE[?*L7!/SNE_X$TE^)N\FS2,>;ZE4LNR3?\`X"FY?@?-^N:#
MKGAC5;W0?$NBZMX>US39C;ZCHVN:=>:3JNGSJ`6@O=.OX8KBUF`(^22-3R.*
M[H3C.*E3E&4);2BTT_1K1_(\Z=.=*3IU(2ISCHXR3C)/LT[-?,_IL_X)[?L_
M#X&_`C3=1UK3GL?'WQ-%IXN\6+<+MN[*P,<W_"):!*G!A^PZ/=O<R0R*)8;S
M6]0B?[BJGPF<8SZUBY1A*]&A>$.U_MR^;5D]FHIGZ/D.`^I8*+G'EKXBTYWW
M2U]G'RY8N[3U4I21]VUY)[9SGC'Q-8>"O"/BGQCJG&F>$O#FN>)M1^;9BPT'
M3+K5+SY]K;/]'M).=K8ZX/2KI4W4J4Z4?BG*,5ZMI+\S.K4C0I5:LM(T82F_
M2"<G^"/XR_$.NZIXHU_7/$^N74E[K7B+6-2UW5[V9F>6\U35[V?4-0NI7=BS
MR2W=Q+(Q8DDN2237Z="$:4(4X+EA3BHQ7915DODD?D-2<JDYU)OFG.3E)]Y-
MW;^;9CU1)^W_`/P1_P#'Y:U^,/PMNKL@03Z!X^T.Q))'^D)-X=\4W04M\N/L
MW@^/Y5.=WS$;5!^5XDHV>&Q"7\U.3]/>@OQF?9\)U],7A6_AY:L5_P"23?X4
MS]L*^6/L3XZ_;_\`^30/C3_V"/#G_J;>&:]/)_\`D987UE_Z1(\G/?\`D4XS
M_##_`-.0/Y5:_0#\Q+EGINH:@773["]OFA"F1;.UGN3&&)"EQ`C;`2IQG&<'
MTI.48[M1[7=AQC)_#%NW9?Y#[O2M4T]5>^TV_L48[4:[L[BV5F'\*F:-03@'
M@>E)2B]FG;LU^@.$H;Q<>UTT4.GX?TJA'NG[/W[0?C_]G/QW8^,_!.H2FU,L
M,/B3PQ<3RC1/%6CK(#/IVIVZDJ)@A<V]XJF:UE(DC)!=).3&8.CC:+I58ZKX
M9)>]"71I_FMFOD=N`Q]?+Z\:M&6BLIP^S./5-?D]XOYG]8WPY^(/A?XJ^!_#
M7Q#\%WYU'PSXJTV/4M+N&3RIT7S)+>ZL[R$,WV?4+.^@N;2YAW-Y<]K-'D[,
MG\\K4:F&JSHU5RSI.S7Y-=TU9I]FC]1P]>EB:-.O1ES4ZJO%_@TUT<6FFNC3
M1VM9&P4`%`%:\O+33K2ZO[^ZMK"PL+:>\O;V\GBM;2SM+6)IKFZNKF9ECM[:
M&%'D>61E5%1F8@`FFDVU&*;;=DEO?9))=1-J*;;48Q5VWHDENV^B1_/;^W#^
MWOK_`,5-:U+X4?!+7K[2_A=#'/HVMZ]HYN+35/B1<7:M:7]HLZJES!X0:*22
MT2SC$?\`:*RSO=>;;SQ00_8Y5E$,-".(Q4$ZZM*,9;4DM4^W/UN_ATY;-7?P
M><YY4Q,Y87!3<<-&\92C=2JWT:OHU3Z67Q:\UTTEZ;^QK_P37DU6/3_B9^TA
MI&I:;;1W$%YX<^%5V!8W5_'&(Y8[[QY"RFYLK0L2!H?^C7#-&#>M'%OM+C#,
M\\Y+X?`R4G:TJJU2\J?1O^_JOY==5TY1P[S*.(S"#BE9PH/2_G5ZI?W-'I[V
MGNO]R+>WM[.W@M+2"&UM;6&*WMK:WB2"WM[>!%BA@@AB54AACC545$`554``
M`5\JVVVV[M[L^S244DERJ.B2T22V272QYY\7?A9X7^-'PY\4_#7Q?;";1_$V
MF2V@N%0-=:1J*#SM*US3R6&S4-.U!+>[BR=CM!Y<JO#)(C[8;$5,)6IUZ3M*
MF[VZ-;.+\I+1_AJ88K"TL9AZF&JKW*BM?K%_9DO.+LUZ6>ET?A+^PQXO\7?L
ML_M;:O\``/XC[]"M/&VHCP)K=C=+<FT'BR$2W7P^UO3MD):XAU::[BL;.Y"+
M#-;>*X+AV$:*\?UF;4J>/RZ.+H>\Z*]I%K?DVJ1?9QM>2W3A;?0^)R6K5RS-
M)8'$?NU6?LI)WMSK6E)=U*_+%[-33V/Z(Z^,/O@H`*`"@`H`_`'_`(*]_P#)
M7/A5_P!DXNO_`%)M3K[#AO\`W;$?]?%_Z2CX7BO_`'O"_P#7I_\`I;/R.KZ,
M^5/U?\*<>"_!/;&A^&?;&-,M:_F''_\`)0<4_P#7S-/_`$_,_H#+?^1/DG_7
MC!?^F8&I?^*O"FDW%U9:MXK\+:1?64B176GZMXCT73-1A=_,"JVGWU]%<':8
MG#$1$(=H<KO7=SX3A/B3&J3H9-B4H6NZL/JZUO;E==TU.UM>3FY=.:UU=XC/
M\EPK2JYGAXMWTC451JW=4^=Q\N:U];7LR:RUS0=8F6+0_$'A[79((EO;E-`U
M[2-<:SMI&FM$EO5TF\N#9!K@*@$_EMF2,XQ*A:<7D&<Y31Q4LPRVMAJ?L8?O
M''GI:XBDE%U:;E24FU\#FI;.UFKZ87-\LQ\Z4<'CJ->:D_<C-*II3DV_9RM.
MR_FY;;ZZ,TX/]3#_`-<H_P#T`5Y&+_WK$_\`7VI_Z6ST:7\.G_AC^2([S_CV
MD_X!_P"C%K3`?[U#_#5_]-3)K?PWZQ_]*B9>M:AING:0!JFJZ3H\>HP2Z?97
M.MZKI^BV4UX]NJ"'[?JES;VT94SPEV>55C60,Y5>:Z?['S7,JV*679=B,6I5
MJE+FI4IRIJ;EI&=1+V<+<T7)SE%1BU*34=3KR;.<JR7-\BQF:8^C@</A,5@\
M14=2:4E1I5Z<ZDXTU>I4Y8PE:-.$I2:Y8Q<K(X[P_P"+?!MA9Z9;77CCP+%+
M8:#9VERH\;>%9%2XM;*R2:**2+5V2X(>WE`,+2!BHV%MRY^F7"'$E#ANAA9Y
M35^L8>5*<Z<73G)1IT\3S\JA.7/)<\$H0YIR;M&+=R...->%L[\1N,LYRS.*
M-?+,XSK-\3A*\HU:,:M#%YA.MAZCC7ITZE)3I24FJT*<H+2HH--'HFFWUEK%
MA_:FD7=KJFF>:L`U'3;B*^L/.=9&2'[9:N\7FLL,I";\D1.0/E./D<5EF98&
M*GC<OQ.#@VHJ5>A5I+FLVHIU(Q5[)M+>R;Z'%A\;@\7=87%T<3RJ[5*K"I9;
M7]R3LKM*XLG_`!\6WTG_`/0%KUN&_P#?*'_8=EO_`*EQ.7-O]TQ'_8-BO_3,
MC\=Z_J0_GH^M?V3^-8\8MT5=+TO+'@#_`$JZ/)[<*?RK\R\4TWDF7QBG*4L?
M322U=_J^(222UOKH?>>'VF:8Q[)827_IVD?7E[XK\+Z=>OINH^*/"VCW\4,=
MP]MKGB/1=%F6"8(T,BPZG?0/*'21)$"C#IE@VT9K\HP/"N>XU1G2RK%2A*"G
M#]TZ<9QTM:K5Y*,;W_FE47Q*E.,9-?HV)SS*<(W"KF&'A.,N6474BY1>N].'
M-/2W6*CT<DVK^\_!'X7:%\9]0\JR^*7P\1;8^;)I6B>+?#'B[Q1)!$Q=YHM`
MT+6IC:0E(IE,UR\+1B6.51,$>*OJ<+P;6PE/FS.G.CS.SITE.$>5VO&>(:4Y
M\VBE"#C2NFTG*TEYSS[#8J5L#7IUG%:-RC*2:ZJFF^6VZ<ES>=M#]+OAY\%?
MA_\`#/\`?^'=),NJE61]>U9X[[6G1D*,@NQ#&L"%6D!6"*(8E=,;"%'T6'P]
M#"4E0PU*-"E':,=%?37JVW;5N[;U>K.6=2=27/4DY2[L])U34[#1-,U'6-5N
MHK#2](L;O4]2O9R5@L["PMY+J\NIB`2(H;>*21B`>$/%;QBY2C&*O*322\WH
MD92E&G&4I/EC!-M]DE=OY)'\?GQZ^*VI?&WXO^/?B9J,EUY?B7Q!>SZ-9WDH
MDETGPU;RFU\-Z-E%5,V6BPV4#,BJ'DCDE(W2,3^DX/#QPF&HT(V_=Q2DUUEO
M)_.3;UZ:'Y1CL5+&8NOB)72J2;BG]F"TA'_MV-E^/4Y/X>>!-?\`B;XY\*_#
M[PO;BXU_Q=K=CH>FHY98(9;R8))=W;JK&&QM8/-N9Y-I\N&WD?'RUI6JPP]&
MI5J/EA2BY/Y;)>;>B\S'#T)XBM2P])7G5DHQ\K]7V26K?1)G]1'A_P#9,\$?
M#KP!\/?`OPQT[1M";PU\0_A?XW\7>([FVF.M>-)_`&IP:I>7NIW2F>:XU&]G
MBN/(MGF2SLO[1F6V2*)1$_Y1GT,5G4L&Y5E'ZKC<-B>65^6-.A555TX)*UY*
M*BF[7^*3;6O]%^'&=Y;P)/B24\'4Q']L\,YYD</9<BE]9S;`3P5/$5Y3DG[*
MC[25648\TM%3A&*ES1^M:Z3Y,\T\<_!OX6_$O5/#&M^//`OAWQ-K/@S5;/6?
M#6JZE8JVHZ9>6$DLUO$+R(I+=:7]HF,SZ9<O-92S1PRRV[R01/'O1Q.(P\:D
M*-65.-1.,HIZ-/3;9.VBDK22T3U9SUL)AL1*E.O0A4G0DI0DUK%K;7=J^O*[
MQ;LVKI'I=8'0%`'YU?\`!3CXKK\/OV;K[PI9S!-<^*^LV?A&V169)X=!LRNM
M>);Y,#:\!M[*STN12<X\0J5!"L4]K(L/[;&JHU[F'BYO_$_=BOQ<E_A/`XCQ
M7U?+W23M/$R5-=^5>]-_<E%_XC^:7I^'Z8K[G;Y'YT='XK\*:WX*UC^P?$-H
M]AJBZ3X<UE[60,LD5GXH\.Z5XHTHNKJI#MI6L63D8QES@D8)SIU(58\U-WBG
M*-_.$G!_C%FE6E.A/V=1<LE&$K>4X1G'_P`EDCZ\_P""=OQ`'@#]J[X>B>[D
MM-,\;)JWP_U/8<"Z/B&R9]!M)%+J'CD\76'AS@G@H&`9E4'S<ZH^UR^MI>5'
MEJ1\N5^\_E!R/5X?K_5\TP^O+&MS4G_V^O=7_@:@?U(5\$?I9\=?M_\`_)H'
MQI_[!'AS_P!3;PS7IY/_`,C+"^LO_2)'DY[_`,BG&?X8?^G('\JM?H!^8G[+
M?\$>O^1K^.7_`&+W@C_TY>(:^8XE_AX3_%/\HGUW"7\7&_X:?YS/W3N+>WN[
M>>TNH(;FUN89;>YMKB))K>XMYD:*:">&12DL+QLR,C`JRL000:^43<6FGRN.
MS6EK;>EC[5I---73T:>UNUC\.O\`@HS^Q-X?\+:+<?'SX/>']*\.:+I:PQ_$
MKPCH\3VEDAO]3CM++Q=H>FJQM[.,7%];VE]8V,=O#'&D%XD(VWTI^JR3-)SD
ML'B9N<I?PIRU>BNX2?71-Q;N[W5]D?&<09-3I0>.PE.-.$;>UIQT6KLIQ6RU
M:4HQLEI*WQ,_%OI^']*^H1\?M\C]<O\`@DY\:;GP_P#$;Q/\#]4O)6T7Q]IT
M_B7PQ:RS2M#9^+_#5H\VJ1V5N91'"^I>%XKB6YD$;.__``BMBN0JG/SG$.%4
MJ%/%15I4&HR?]R3TO_AGHO\`$SZKA;&.EB*F"D_<KKG@NU2"]ZRV]Z&K_P`$
M3]_:^//N@H`J7]_8Z58WFIZG>6FFZ;IMI<7^H:A?W$-G8V%C9PO<7=Y>7=PZ
M16MI!;QR2232.J(D;,Q"J2'&+DU&*<I2:225VV]$DENWT2%*481<I-1C%-MM
MV22U;;>B26[Z'\^/[77[3'Q$_:_^(R_`K]G6T\4Z_P##NSD2UFTSP_;SK)\1
M-4L-0$DWB361$J?9?!-E<+8O:1ZE)';1M:KJ=WY<C0)I_P!CEN`H9;0^M8UP
MA6>SD_X::TC'O-Z\UDW]E75^;X/-<QQ&:XCZCEZG/#QTM%/]ZT_CEVIQ=N7F
M]U6YY6=E'?\`V._$'[#_`,`]?M%^)7B_3_%GQDCU%&7QU)X<U;4OAIX'OK;<
M(=.\+:M):D75]#=+B7Q,;`6YF53872V4?VR]C,H9KBX/V%-T\*E_#4DJDUWG
M&^BMM3YK_P`RYG9:934R;`S7UBJJN,3_`(G))TJ372$K:M/>IRVO\+Y5S/\`
M=+PKXW\%^.K)]2\$>+_"_C'3HF5)+_PKK^D^(;*-V+A4>ZTB[N(D8F*0`%@3
MY;?W3CY2I2JT7RU:<J3[3BXO[FD?:TJU&M'FHU858KK"49+[XMHZBLS0*`/S
M)_X*7_LYR?$KX96_QA\'Z?(_Q#^$L?VN\ELVD2_U3X?1R7%YJUM"D,#//>:+
M?2KK,!,T(AMEUG:))KB)*]W(L;]7K_5:CM1Q&B3V53:._22]UZ.[Y=DF?.<1
M9?\`6,,L52C^_P`)J[;NEJVM-W!^^M59<^[:/>OV)OVAXOVBO@CHVNZC<Q-X
MZ\*NGA/Q[;>9%Y\FKV-O$UGX@$"R&06FLZ<T%WYK111_:UU*WA#+9,U<F:8+
MZEBI0BK49^_3?]UO6-^\7IWMRM[G=DV/6/P<)R?[ZC[E5?WDM)6WM-:[)<W,
ME\)]>5YIZH4`%`!0!^`/_!7O_DKGPJ_[)Q=?^I-J=?8<-_[MB/\`KXO_`$E'
MPO%?^]X7_KT__2V?D=7T9\J>R^,_C5XH\2:;:^&]*GD\/^%[&PLK!+*R;R;_
M`%".VTP:=,-4U")O,EMI1)=@V<1BMVCEC6:.>2!):^:RGA?+LKQ>.S'D6)S'
M'XFOB)5YQ5Z2JU9SC2HQ=^2,8RM.2?/5E>4FH<E.G[V8\08W&X?#8&,WA\#A
M*-*BJ4)->T]G",'.JU;F<G&\8_!"-DDY*4Y^-=/P_I7TNWR/!V^1:L;V]TR\
MM=0TV[NM/O[&>*ZLKZQN);2\L[F!Q)#<6MS`ZR6\\<BJRR1LK*0"""*3BFG%
MI-/1I[6V::'&3@U*+<91U33LTULTUM8_1/X`_$34/'WA2]@URY6YU_PK<Z?I
MUU<>18VGVS2;NSD71+IDMY$>\OQ_9FI074PM5_U%I/<3S76H.Q_!/$7ANCE6
M+HYI@H*E@\?)PJ4HQA"%&O"*:Y(QL^6M",IM<KY:D:C<K3A&/[!P5GE7,,+5
MP.*FYXK!).,Y.3E4HR;5Y-WO*G*T6[J\7#2ZE)XOQT^,L_@2.#PUX8DL)/$]
M]%!>75Y-%!J(\/V2W`E@_P!#=WMO[5NFML""_@N$6SF:5K?-U:SIU^'W"$,:
MO[;S.G&I@O?AAJ+;_>SC/DG5GRR2]G#EG25.2E[23DY1C&$?:<_&'$L\"UEF
M`J.&+7+*M427[J#C>-./,G^\E>,^96Y(J-FY2?)\$:AJ.H:K=RW^J7UWJ-]/
ML\Z\OKF:ZN9?+18HQ)/.S.P6)$103A50*,``#]NITZ=&$:5*$:=.FE&,(I1C
M&*T2C%6226B2T1^4U*DZLY5*DY5*DG>4I-RDWU;;;;;[LI_T_2K_`$(V\BYI
M^I:CI%W%?Z5?WNEWT&_R+W3[J>RNX?,1HI!%<6SI)&&C9T;:PRK$'@FLZM&E
M7ISHUJ<*U&I%QG"<5.$HM6<91DG&46M&FK-:/0NE4J4)PJTJDJ52FU*,X2<9
M1:U3C*+3BUT:::/N?X`_$7QWX]GU2'Q++IVHZ=H-M9Q)JP@L]/U8W5W#Y%A9
MO:V*PQ7]N+/2KR66[%L9A,ZM=3RO=H:_-.),AR;*L1E.*P&'C@L5B\SP,9TJ
M3Y:<J<*]*\HTKN,'!N"_=*$6YMS4I-,_0>'\XS3,*&98?&57B</AL%B'&I-?
MO(SE3DHQ=16<N:*F_?YI+D5FE=/X,Z?A_2OT_;Y'YV=3H/C+Q#X9TSQ!I6A7
MHT^'Q-%86^J7,,,1U#[-IT\ES%!8W[(9M-$DT@\Z2U:*62-3`TGD2S1S<];"
MX?$2HRKT8UGAY^TIJ<5)0J)64TFG[\4VHRW5]-=5O0Q5?#0K0H594E7CR5.5
MM.4+W<+K7EDTN9=4K/2Z.6Z?Y]*Z-OD8;>5B6">>TFAN;6:6VN+>1)H+B"1X
M9H)HF#QRPRQD-%(CJ&5E(((!!R*32:LU==O^`";BTT^5QV:T9^[G_!//]N>[
M\7W$/P/^./BRYO\`Q;=7$,/PT\8:ZYFN/$9:-Q-X2U_6I'W3>(-\:/IUU>[G
MU`S36<EP;T6,.H?)9SE*HKZUA*:C3BOWL([1[3C'I'^9+X?BMR\SC]OD&=.J
MU@L;5<JK:5&I+>7]R4OYOY'+66L6^;E4OKO_`(*#^.I/`?[)_P`3I;6ZDM-1
M\56^E>!K!HSM,T?B?5+6SURU9@P(27PLNO*0`VX?*1M8D>=DU'VN84$U>-)N
M;\N1-Q?RGRGJY]6=#*\39\LJBC37_;\DI+_P#F/Y8^GX?TK[_;Y'YGM\C]/_
M`/@D_P"#+;7OVB==\57EL94\!_#S6+W39P0/LNNZ_J&E^'X'(*'(?0;SQ+'P
MRG+@Y(#`^!Q#5=/!0I)V]M4BFO[L4Y?^E*)])PO14\PG5:_@4I.+[2DXQ7_D
MKF?T85\6?H`4`%`!0`4`?SQ?\%9OB"OB#XY>$O`%K=--9_#KP5%/>6VX;+3Q
M%XQNCJ5ZH0,?F?P_8^%9"QVD[P,84%OL^':/L\+4JM6=:=D_[L%9?=)R/@>*
M:_/C:6'3NL/3U7:=1W?_`)*H'YK>!?"M[XY\;>#O!.F@-J/C#Q5X?\+6"F2.
M(&]\0:M::3:@RRLL<0\^[CR[LJKU8@`FO<K5%1I5*LOAI1E)^D4V_P`CYZA2
M=:M1H1^*K.,%ZRDHK\S]!?\`@JA\/H_"/[1&D>(M/L!::/XX^'WAZZA>"TCM
M;%-3\,&Y\*7&F6JQ-L/V31-+\-.0J1A$OH8PN$!;QN'ZWM,%*#=Y4:DEO=VE
M::;]9.7W,]WB;#^QQ\*D8\L*]*%K*RO"\&E_ABH=K71^=?AO7]3\)^(M`\4Z
M+</::QX9UK2M?TFZB=HY+74]&OH-1L+B-T(9'CNK:)PRD$%01S7M3A&I"=.2
MO&<7%KR:LU]QX%*<J-2G5@^6=*491?9Q::?R:/[.?#'B'3/%WAKP]XKT25I]
M&\3Z'I/B'2)G"J\VF:U86^I6$K*CNH9K6YB8A689/!(Y/YE4A*E.=*2M*G)Q
M:\XNS_%'Z]2J1JTZ=6#O"I&,HORDDU^#/E;]O_\`Y-`^-/\`V"/#G_J;>&:]
M#)_^1EA?67_I$CS,]_Y%.,_PP_\`3D#^56OT`_,3]EO^"/7_`"-?QR_[%[P1
M_P"G+Q#7S'$O\/"?XI_E$^NX2_BXW_#3_.9^[-?)GVQS/C7PM8^./!OBWP5J
M;%=-\7^&=>\+:@P4N5L?$&E7>DW;!!(A8BWNY#M#IGIN'4:4JCHU*=6.]*49
M+UBTU^1G6I1K4:M&6D:L)0?I*+B_P9_%]>6EQI]W=6-U&T%U8W,]I<PMPT-Q
M;2M#-&W^TLJ,I^E?IT6FDULTFO3H?D$DXMQ:LXNS7FM#U?\`9]\9-\/OCE\)
M/&8E>"#P_P#$+PK>:@R.(V?1VUBUM]:M]Y!"+-I$U["6((`E/!Z5SXRE[;"8
MBE;65.27K9N/W-)_(ZL!6^KXW"U=E3JP;_P\R4E\XW1_8A7YJ?K(4`?DA^T5
MXC^)'[<7C*7X`?LXZS%!\&O"TX/Q>^*[-*O@G6==MGBNK7P[I^JV(E?Q-9V.
MV"2.SLB8[V]F2>0K86$-^?HL%"AE-)8S&Q_VJ?\`!I?;C'9R:?PMZJ[UBM%[
MS<3Y;'U,1G-9X'+YI8.E_'K?\NY26J@I*_.HZ-):2EJ_=2D?9?PU^$?PI_8O
M^"?B>Z\.V$;0^'/#5_XK\<>*;P1PZ]XRO?#NE7=X9;Z[Q*T,.1<PV&G1;X;7
M[:ZPI)/<SRW7F5\1B,RQ5-3=N:2A3@OA@I-+1?=S2W=M=$DO6PV$PN3X.HZ<
M=*<'.I-Z2J.$6]7K;JHQ6D;Z7;;?\QOP1^$FN?';XJ^%?A;X;N;73=3\575^
MJ7]Z&>RTRRTS3+[6M1O;A496EC@T_3[EA&A#R,JQH"[J#]WBL3#!X>=>:;C3
M2T6[;:BDNUV_1>A^<8+"3QN)I86FU&51O5[123DV_11>A^BJ?\$G?VAM!U"'
M4/"?Q8^&UK=VCA[74DU7QOX>U"!P"-\4NF^&;MX7P2,I-GD\UXO^L."E&U3#
MU;=K0DOQFOR/H/\`5?'TY*5+%4HN.SYJD'_Y+!V^\^C/#'PC_P""I?PNDM[7
M2OC%\/\`XD:9'MFDM?%.OW/B=9B&F7[-<ZMXO\(V6N*1G>?L^HHI#1C>=A1>
M*>(R"O?FPU2A+O"*A]T83</OB>A2PG$N%LH8NEB(KI.3G\G*=-3^Z1]K^`_B
M9^T>EO;V7Q6_9MN$U!(4CN-=^%_Q$^'>KZ/>79F16G70O&?BS0[W2+`0L[%1
M?ZK,#$``_F?N_+JT,%=O#XY<O2-6G44DNW-"$U)_**]#V*&(S!)1Q67VDMY4
M:M*4;_X:DX2BK><G^GTQ;RO-;P326\UI)+#%*]I<-;M<6KNBLUO.UI/-`TT;
M$HQAFEC+*=CNN&/"U9M7O;K_`,/9_>D>BGHM.7R=KKRT;6GDVO,_("T\))^P
M?^V9H5[I4L^C?LW_`+2$K>'&@^U*VC^%O%NX-IMCJ7GRI'9VVF:]J*/9WER4
M$&C^(=21))VTZ\+?1NI_:N634K2QN!][;64.K7=RBM4MYQCHN:)\HJ7]AYO3
M<+PR_,/<M?W83^RGLDHR?NM[4Y2U?+(_86OFSZP*`"@`H`_`'_@KW_R5SX5?
M]DXNO_4FU.OL.&_]VQ'_`%\7_I*/A>*_][PO_7I_^EL_(ZOHSY4]K^'OP,\5
M>.(;;5+H_P#"-^'+B0Q0:K>V_G75XS0)+#)INDFX@ENK-FFMQ]KDD@@8-+Y,
MD\EO)$/E\\XKRS)%6I>T6+S"C3J5'A:4X\T5""FO;R][V*ES0M=.;4E*%.<5
M)KZ')^&L?FO)4Y7A,'*48^WJ1=I7ER_NHZ>U:L[V:@G%Q<U*R?T1J/[*O@F7
M1#;Z-KOB6T\2[5$6I:Q?Z;<^'3(,9%QI.G^&X[Z&!N09(KZX>,'<(IBOEO\`
M"8?Q6Y\31AB,HC0PTIQC4J1Q$YRI0<DI5.54/?Y(WER))RMRIJ]U];6\/80H
M5'0S"<\1&,G",J48QG))N,7[_N\SLN:[Y;WL[6?PI=VES875S8WL$MI>65Q-
M:7=K<1M%/;7-M(T,\$T3@-%+'*CHRL`05(/2OV)--)Q=T]GY=#\R:<6XM<KB
M[-;6:TM;I8^G/V2X_M'Q`\06JBZEGF\%W(LK6VRWVB_/B;PM!$KP*C&=OL\]
MVJ*@#[Y%P<%E?X/Q'PGUKAN3C&<JN&Q6&G2C!7<YSD\.H<MFY75=VC&S<U'5
MI6?V'`U?V&=M-J,*N'K1FY.RC&'+5YKW25G35V]$F_5>!^-O$#>*?%WB3Q#Y
MET\.J:Q?75D+R4SW,&FF=TTNS>0@<6VG):VZJ%552!55550!]EE^#IY?@<'@
M:3;IX*A2HQ<K<S5*$8)RLDN:5KR:23;;LMCYC&XF6-QF*Q4])8FK4J-*]ESR
M<DE=MVBG9:NR25R3P/X3O/&_B?3_``W8NL<EU%J=[/*QQY.GZ'I5]KNJRH""
M'F32]-O&C0X#.J*2`V1CF^/6597F&9.G[58##U:ZI\W)SNG"4E#FM+EYFE'F
MY9<J=^65K/T>&LF?$/$.29#&O]4_MC'87!^VY/:>Q6(K0I2J^SYZ?M/9QDYJ
M'/#GY>7GC?F7WAX4^%'PY.@Z1:W'A72KE;K0K"\NKJ\C::^ENKBSL9)IO[0D
M?SX2TL\K;(9(XU+X1%"J%_#_`/7?B?$Y-1S&GC?8XG$5J?N4J%)PA"<<5-TX
M0G"HW&/)!1<W.IRP7-.3<F_W'BWP\X7X9XUXIX7PN&J8G+\@S/,\OHU<56E+
M$U:>!QLL+2JUZE'V%-UIPAS572I4:3G*7LZ5./+"/'>(/V5-%U^Z2#P%J=WH
M^IW=R$@TW5!=ZKI)\WRH888/LEI-JMM`DA:228KJ;E7Q'$<5]/P]Q]F->>'P
M>9Y?];E*483Q.$5O9QY5'VF(A_!YG.\I^SJ4TDVHT8RC&%3\^S;@G"056OEN
M+>'Y4Y1H5]8MW;Y*<_XBBHZ1YXU&VE>HTW*/W%\&?V+O&O@7X0W6M^)_)\,-
MH>@Z]XOU33[M;A]8U76(='>^EA^P2.\>E0P?8;73O-D\J2:+3Q,L"&X$E=V/
M<\SSRGBJM=O!T*E".%HQBX./LJBFZLY\S<G5J^\X*,4Z<*49W:DC7+\*LKR6
MIAU32Q56G6G7G=2UG!Q4(JRLJ<$HIWE[[G*.C3/PRK],/R\]:^"7P4\=_'[Q
M_IGP[^'VGI=:K>(]YJ&H7;20:/X=T2VE@BOM?UV[BBD:TTRV:X@0E8Y)9IKB
M"VMXY;BXBBDYL5BJ."HRK5GRQCHDMY2Z1BNK=GZ)-NR39U8+!U\;7CAZ$;R>
MK;TC"*WE)ZV2NN[;:23;2?[`6'_!'WPD/#BPZG\:/$?_``EK0@MJ-AX7TT>'
M+:X8`F,:-<:B;V\AC;*[_P"U+5I`N[9%NV+\V^)*G/[N%BJ?9R?-_P"!6LO_
M``%V\SZR/"=)4[2QD_:]U!<E_P#"W=V_Q*_ELOR+^/GP-\8_L[_$K5_AOXS2
M*6ZLXH-2T;6+2.6/3?$GAZ]>9-.US3?/4-Y$DEM=6\L9+&&ZL;NW+,UN6/T>
M#Q=+&T(UJ6B>CB]XR6\7Y[-=TT^I\KCL%5R_$2PU7>-G&2T4X/:2^YI]FFNA
MY%8WMYIE[9ZCI]S/97^GW5O>V-Y;2-#<6EY:2I/;7,$J$-%-%-&CHZD%60$'
M(KI:33BU=-6:Z6V:]#DC)P:E%\LHM--;IK9KLT?LG_P4$^/$/Q2_9-_9?U"W
M6(2?%+49?&VJ>62OV?6/`OAYO#OB+3(Q$XC:VA\1>++R,Y3KI\)`0@J?F<FP
MCPV88^/_`$#KV<?\,Y<T7Z\L%]Y]=GN.6)RO+)+3ZR_:2\I4X<DX^BG-_<MC
M\8^GX?TKZ?;Y'R!^V?\`P1R@A,O[1%R88S/%'\*((K@QJ9HX9V^)$EQ#'*1N
M2.1[>U9T4@,8(BP)1<?+<2MKZDKV7[W3T]G9_BS['A)+_;W;5>P2?_@VZ_!?
M<C]O*^5/LPH`*`"@`H`_C\_:0^(:_%;X\?%?Q_!=S7NG^(/&NLOH=S<,6F?P
MUIT_]D>%U8>8X3R_#VGZ9&(U=E01A$)517Z3@:'U;"8>C;E<(1YDOYG[TO\`
MR9L_)\QQ'UG'8JNG>,ZDN5O^1>[#_P`D43V/_@GUX*?QK^UE\+(6BWV7AF\U
M3QK?OY8D%NGAG2+R]TR4J2`,^(/['B#9^0SAADJ%/+G%7V.78C6SFE!?]O-)
M_P#DO-]QUY#1]MFF%5O=I.51^7)%M?\`DW*C].O^"N?@T:G\&_ASXXB5GN/"
M/Q`ET655A#"+3/%^B7<MS<O/O!B1=1\,:-#L"-O:\4DKY8#^%PY5Y,36H[*I
M3YEZPDK:>DI?<?2<54>;!X>LMZ-7EVZ3B[N_K"*^?D?S[?T_I7V.Q\)M\C^E
MS_@F#\1&\:?LP:;X>NKA)=1^&7BG7_![+)=&>^?2KF2'Q3H]S/%).\D-HD7B
M"?3;8[8X_+T(Q1@_9W-?#9[0]CCW-*RKPC/;2Z]R2]?=YGUO*[W/T7AO$>VR
MV--OWL-.5/?7E?OQZZ)*7*ME:-EL>G?M_P#_`":!\:?^P1X<_P#4V\,UAD__
M`",L+ZR_](D=.>_\BG&?X8?^G('\JM?H!^8G[+?\$>O^1K^.7_8O>"/_`$Y>
M(:^8XE_AX3_%/\HGUW"7\7&_X:?YS/W9KY,^V"@#^.CX]Z5%H/QT^-&AP/YD
M.C?%GXC:5#((_*WQ:=XPUBTC?R@S>7N6$';N;&<9.,U^E8.7-A,++;FI4W;U
M@F?DN.BJ>-QD%M"O5BOE4DOEL>3@E2""5*D$$'!!'0@CH172<NWR/[6=!U5-
M=T/1=;BB,$>L:3IVJQP%_,,*:A9PW:1&0*N\HLP7=M7.,X&<5^73CR3E#?E;
M7W.Q^PTY<\(32LI14DO57.1^+?@2Y^)_PT\;?#RT\1WGA*;QAX?O]`'B&P@-
MU<:;'?Q^3._V1;NU:ZMY8#)!-"MU;M)#/*BRQE@ZZ8:JL/7I5G!5%2DI<KT3
MMMK9V:W3L[-;,RQ5!XG#5L.JCH^U@X<R6JOH]+J^FC5UHWJC*^$'PVU#X7>'
M3X<G\0:3?Z5;""#0?#?A7P5I'@3P3X1L8//>6U\.:/;W.IZO)+>W=Q-=WMSK
M7B'6IIK@^:C0M)-Y]8FO&O/G4'&7VI3FYSF^\G:,?=2M%1A%)::Z6G"8>6%I
M^S]I&4(V4(0IQITZ:5](13E/WF[R<ZDVWKI=W^0/^"HGC=O"O[+M]H4$ZQ7/
MQ!\9>&?"S1+)"L[V%E)=>++V18W_`'AMPWANU@D>(<?;8T8A9<-Z604N?'QG
M;2A"4_GI!?\`I3?R9Y/$E;V.6N"?*Z]2$+=;*\W\O<2=N_F?%W_!(7P"E_X[
M^*WQ)N8(F7PQX:T;PGIDDT.]EO?%5_/J-]/92-$5BG@LO#4<,CI(CB/5MF&2
M=L>IQ'6Y:.'H+3GE*;](*ROZN5_5>1Y'"E#FKXK$6_A0C"/K-W=M.BA9Z[2\
MS]Z:^1/MPH`*`/Y6?CQ\1_B3<?MH^/-8L?%_B`>(_#/QQ\0>'O!]V-3NU;1+
M#1?&-WHFB:5IR)*%M=/CLH(8&MXU5)5>7S0YFD+_`'^$H4%E=&+IQ4)T(RFK
M+5N"<F^[N[IO;Y(_,L=B,0\XKRC5E[2EB90IN[]U1J.,4NR25K+S[G]''[17
MP7T?X_?"#QA\,M4%M!=:M8&Z\,ZM<11N=`\6Z=FZ\/ZQ'*;::6WB2]5;>[-L
MJS2V%Y?VRNHNFKXK!8J6"Q-*O&]HNTH_S0>DE:Z3TU5]%))]#]!Q^#AC<)5P
MTK1<E>$OY9K6$MFU9Z2MJXN2OJ>5?L8?$/Q;KWPZU#X5_%.WN]/^,OP&O[/P
M#X\L-0E$][>:<;/[5X'\4"Z0%+ZRU;P]&J1WPFG-[)I-Q>[V2[C9^C,Z-.%:
M.(P[3PV+3J4VM$G>TX6Z.,OLZ<J:CT.7)Z]6>'EA<2G'%X%JE43WM:].=^JE
M#:5WS.+EU1]AUYIZP4`%`'X`_P#!7O\`Y*Y\*O\`LG%U_P"I-J=?8<-_[MB/
M^OB_])1\+Q7_`+WA?^O3_P#2V?D=7T9\J?J_X3X\%^".V-#\,^V,:9:U_,.8
M?\E!Q3_U\S3_`-/S/Z`RW3)\DZ6H8+_TS`[*OECV3\I/B7++/\1O'\\\DDTT
MWC;Q5+--*[22RRR:[?O)))(Y+/(SDL68DDDDG)K^L.'YSJ9#DE2I)SJ3P&#E
M*4FW*4GAZ;<I-W;;;;;>K>K/YWSF,89OFL(148QQF)48I622K3222T22T26Q
M[+^RA/+:_$C4KF!MDUOX2O)H7VJVR6+7O#DD;;'!5L.JG#`@XY!%>)Q[6J8;
MAK%UZ,N2K0K8.I"5D^6<,52E%VDG%V:3LTT^J:/8X-A&IGM&E-<T)T<1&2NU
M>+HR35U9JZ?1I]CYTU;3+G1-5U/1KP*MWI&HWNF701@R"YL+F2UG",.&42Q-
M@CJ,5]=1JTZ]&E7HS52E6A&<)1:E&4)I2C*,E=2BXM---IK5'S56E.A5J4:D
M7"I1E*$HM-.,H-QDFGJFFFFGLRWX<U_4/"^M6&NZ7*T-W8/(!M<H)K6Z@EL[
M^RD9>1!=6%Q<VTF.3'<.!C.:Y\PP-+,<#C,OKN4:&-HU*$W!I3C&I"4'*#DI
M14HWO%N,DI)736AWY)FV)R#.,JSO!QA/%9/B\/C*,:JDZ4JF&JPK0A54)0FZ
M<G!1FHSA)Q;49Q=FOT,^!OQK^`VL76CZ5\4O%^O?#BTLM+T^PFOV\-WFO6UQ
M<VMG#$R0W>AK=SV=M(\/D^:]BA`=9'9`&*?F%#P[K8+!4<#4Q*S'#X;EY8TX
M_5N?DC9.M"52IS^^YSY75<4Y<L5RKE?ZUQ'XGX+BKBCB'B66!GDM7B#,L?F$
MJ$ZGUN.&^O8NKB?80Q$*5%U/9JHJ?M?JU'GY>=PC?3]QO@4W[/;Z5&OP6\3>
M"/%DHL8+J^U+1?$.C^(/$CQ/'&OVC6_LLS76G7!^T1I+!+!:>6\@C>)'^4=;
MP<\%&-+ZL\+3C[L8\G)'33W=$GHMU>Z6[."EC*&+;G2Q,*[>K<9J4OFDVUOJ
MFE9Z;GHWQ3_Y)C\1O^Q#\7_^H_J%7A_X]#_KY#_TI"Q/^[8C_KW/_P!)9_&9
M7Z:?D1^JG_!(SC]H+Q[V_P"+-ZQ[=/&W@2OG^(_]SH^5:/\`Z14/I^%?]_K^
M5"7_`*<IG]#=?&'WI^&G_!8?0+*#6?@/XHBB*ZCJ.F>/]`OI_D`:RT2Z\)ZC
MI40`0-\D_B#66.68?O1@*=Q?ZOAJ;Y<73^S%TY)><E-/\(Q/B^+*:4\#52M*
M4:L7Z0<''[N:1^+=?4'QY]+^/O$4^M?LL_LWZ9+)(\?@_P"(O[1GARV1W++!
M!<P_!?Q:T4()Q'&;CQ1<2%1QOE=NK&N"C!0Q^-:T]I3PTON]O#\H'HUZCGEF
M70Z4:N+@OG]7G^<V?-'3\/Z5W[?(\X_;S_@CE*3!^T1!C`CE^$\H/0YF3XD(
M1CV$"_G7RO$NGU+_`+C?A[(^RX2VQZVM[#_W+_D?MG7RQ]D%`!0`4`?,?[8O
MQ9M_@Q^SI\2O%A9_[6O=#G\)>&(HIOL\[>(_%D;Z+I]U#)Y;#_B7)=7&K.GR
M%XM(E175W4UW99AWB<;0I;1C)3E_AAJU_P!O64?5H\W-L4L%E^(J_;E'D@MG
MSS]U/_MV[EZ1:/Y+*_13\M/W"_X)"?#!([+XJ_&6[@!EGN;+X9Z!<"2,%(;>
M.Q\4>+(GBY?;))/X-*.0JYM95!<AO*^4XCKZX?"I[7JR7WPA^4]/-'V?"F&M
M'$XMKJJ,7Z6G/3YT[>C^7Z#?ML^!7^(?[+'QFT*!83>6'A.7Q?8M)$TL@N/`
MMW:^,'@LQ'%(ZWEU:Z)<V4>P#<;XQLRI(Y'CY55]AF&%GLG/D?\`V^G#7R3E
M?Y'O9Q0]OEF+IK>,.=>M-JIIYM1:7K;8_DWZ?Y]*_0S\NV^1^N'_``2,^(":
M/\5/B1\-[F<10^-?"%CX@T^.0Y6;5_!FH21?9H%P2L\FD^)-3G;&T,FEG<24
MC`^<XCH\V'H5DOX,W%^DUO\`?%+YGU7"E?DQ.(PS=E6@I+_%3=K+_MV;?_;I
M^G7[?_\`R:!\:?\`L$>'/_4V\,UX63_\C+"^LO\`TB1])GO_`"*<9_AA_P"G
M('\JM?H!^8G[+?\`!'K_`)&OXY?]B]X(_P#3EXAKYCB7^'A/\4_RB?7<)?Q<
M;_AI_G,_=FODS[8*`/Y`/VG-O_#2/[0&SH/C7\4O;YAXXUS?_P"/[J_2,!I@
M<'_UXI?^FXGY/F6F88__`+"*W_IR1X?76<>WR/[.?AI&\/PY\`12Y$D7@GPK
M')D8(=-"L%?(['<#7YC7_CUO\<__`$IGZ]AE;#T%M:G#_P!)1VU9&P4`?A]_
MP6%\4QO>_`[P5#-,)K6U\:^*=1M_D$#1WLN@:3HLV!(7,JMI^OK\R*H$GRLQ
M+"/ZKAJG98JK;1N$%\N9R_.)\9Q955\%13UBJDVO7EC'\I'TK_P2J\)2^'_V
M9+G7;BUCBD\;_$3Q-KEG=?9_+GN=*TRTT?PM!&UPRAKBWAU30=9,8#%$:><*
M`[29X>(*G/CU!/2C3C%J^S;<]NCM*/X'H\,4G3RUS:M[:K.2=M>6*C!:]4I1
ME;M=^9^CFK:MIV@:5J>N:Q>0Z=I&BZ?>ZMJE_<MLM[#3M.MI+N^O)W`.R&&V
MAED8X.%0FO$C&4I1A%7E)I)+>[=DOO/H)2C3A*<GRP@G)M[))7;^21\3?`']
MO[X/_M!?$N^^&'A[2_%'A_5WBU*Z\*7FOV]DEIXLM=)BDNKU;=+*[FETW4!I
M\-Q>I;W"E6M[2<F594$+^KC,GQ."H*O.4905E-1;O"^BW2NKZ776VEM3Q\#G
MF$QV(>%IQG3GJX.25IJ.KM9MIV3=GT3UOH?=->2>T?RK^+='DU[]O_7]"B:.
M.76/VN+_`$R-Y2PB1K_XO/;*\I16;RU\W+85C@'`)XK[^E+V>3PF]HX1/[J)
M^958<^>SIK3FQS7WU[']5%?`'Z:?(OQLTJ+X2_$KPO\`M3:='.FC:7I?_"N_
MCO9V-@UR]Q\,M5O([C2_'CPV:2W5W>>#O$<=A<7"V]I=W4NCWE^L;11V12?T
M<++ZQ0J9>_BD_:4&W:U5*SIZZ)58W2NTN=1W;T\K&16$Q%+,XW4(KV6)25_W
M+=XU+*[;HSLW9.7LW*UE&S^LK2[M;ZUMKZQN;>\LKRWAN[.\M)H[BUNK6XC6
M:WN;:XA9HY[>6)T=)$9E96#*2"#7GM.+::Y7'1IZ--=+=+'J)II.+335TUM;
MHTUT+%(84`?@#_P5[_Y*Y\*O^R<77_J3:G7V'#?^[8C_`*^+_P!)1\+Q7_O>
M%_Z]/_TMGY'5]&?*GZO^%/\`D2_!/_8#\,_^FRUK^8<P_P"2@XI_Z^9I_P"G
MYG]`9=_R)\D_Z\8+_P!,P.RKY8]D_*#XB_\`)0?'?_8Y>)__`$]WU?U=PY_R
M3V1?]B[!?^HU(_GG._\`D<YM_P!AN*_]/U#V[]DK3]0U3XF:CIVDV=S?ZC=^
M$;Z&SLK2![FZNIFUOP]MA@MXB&FE8`@*O)/3/2O,XUPM3&\/8O"TH<\ZD\/:
M//&G\-:$F^>2DERJ+;]UMI62NT>IP?4C0SRA4D^51IUM;-[TVEHFGJW;<]W_
M`&F?V'_CCX<B?XM:3X'OM8T36MUUXAT7P^@UGQ#X;F@MD9]7U31-+MC-%IMW
M!&]S--$+DVLL=RU\;821BL^%<<\/E>"RS'U81Q.$IJE&2TIRIQ;C2A%RL[TX
M<E/WO>FHJ6LG)+IXFRFH\=B,PP5*4\/7DYSBDW.$VKSDXJ]XSES3;6D6VFE%
M1;_.@C:2""I!P0>"".""#WK[#8^/V^0=/P_I1^%@V^1IZ-K6L>&]5L-=\/:M
MJ6A:WI=S%>:9J^C7UUIFJ:==P,'ANK&_LI8Y[.Y1@"LD4B,IY!J90A.+A.*E
M"2LXR2:MV:>EO+8J$YTI1G3DX3@[QE%M236S35FFO(_=?]EC]N?4?CE\.?B1
M\(_BJ;-/B5IOPO\`&-]X<\26J):1>.=-TSPQ?G4H+^R!$<'BFTA4WCM:A8;N
MV%S((+9K!S=_)9AE,<'6H8G#W]@ZL%*+U]FW)6:?\CVUU3MJ[JWVV5YU+&X?
M$87%66(C1J.$UI[1*#NFME-;Z:25W9<KO^"M?7GP^WE8_53_`()&?\G!>/?^
MR-ZQ_P"IMX$KY_B/_<Z/_7Z/_I%0^GX5_P!_K_\`7B7_`*<IG]#=?&'WI^+7
M_!8D+_8_P!/\0U+XD!?]TVO@G=^H6OI^&M)8Q>5/\YGQ_%OP8'R=7\J9^&M?
M6'Q9];3>#7U+]A?1O'42ACX1_:G\9Z#.H!+QV?C+X5_#>Y>?(7`B6\\)V$39
M8'=<QX!Y*^:JO+FTJ7_/S"PDO6%6HK?=-_<>K['FR2%;_GSC:D7Z5*-)W^3@
ME\SY)KTMOD>5MY6/V3_X(]:^MMXO^-_A;]SOUCPWX,U]<[O/V^&M4UW3F\LA
MPODY\5)ORI.[RL%1D/\`,\20_=X6I_+*<?\`P)1?_MFGS/KN$Y\M7&4OYH4Y
M>?N.2_\`;_R/W<KY(^V"@`H`*`/Q?_X*^_$2.#0?A'\)[6ZA:;4-6U?XA:W9
M!6%S:PZ3:/X<\,7#.8L?9[J36/%BA4D^]I>77B,U]/PW0?/B,1;2*5.+Z:OF
MDOERP^_U/D.*\1:GA,*G\4I59+JN5<D/D^:?_@.VQ^&'3\/Z5]9M\CXH^JOA
M#^V?\??@9X/B\"?#?Q)H^C^'(M1OM5%K<>%?#^IW#W^H-&;J>6]U"PEFE++#
M$@#.0JQ*HP!7GXC*\'BJGM:T)2G9*ZG):+;1-(]/"9QCL%15##U(PIIN5G"+
M=WN[M-]$>BW_`/P4C_:QU*QO=-OO&GA^>RO[2XL;RW?P+X3V36MU"]O<0MC2
M_NO#(ZGV:L(Y'E\&I1I23BTU^\GNMNO0Z)<0YI*+@ZT'&2::]G#9Z/H?"'3\
M/Z5Z^WR/$/I#]D+X@I\+_P!I7X/>+KB=+73X?&%GH6KW$N?(MM%\70S^$]6N
MYU"L3';:?K5Q<\*2#;!E&]5QPYE1]O@<322N^1RBO.'OI?-Q2/0RFO\`5<QP
ME5OEC&HHR?:,TX2?R4F_D?T-?M__`/)H'QI_[!'AS_U-O#-?&Y/_`,C+"^LO
M_2)'WV>_\BG&?X8?^G('\JM?H!^8G[+?\$>O^1K^.7_8O>"/_3EXAKYCB7^'
MA/\`%/\`*)]=PE_%QO\`AI_G,_=FODS[8*`/XW_C=K]OXK^,_P`7?%%H@BM?
M$GQ/\?:_:QB03".WUCQ7JVHPH)@B"4+'<*-X5=V,X&<5^EX2#I87#4WO3I4X
MOIM!+Y;'Y)C)JIC,556BG6JR2\G.36OS.#T32;O7=9TC0K!"]]K&IV&DV48!
M8O=ZA=16=L@4<DF:9!@>M;2DJ<92>B@FWZ)7_0PA!SG"G'>344O-NR/[6(88
MK:**WMXHX(((TA@@A18HH8HE"1Q11H`L<:(JJJJ````!@5^7-_>?L22222LE
MLB2@`H`_G$_X*O:XFI_M,:1IJ1F/_A&OA;X9TN1O-WB::[UKQ1KIE";1Y.(=
M6@CVY8GR=V<,%7[7AZ')@92_GJR?R481_P#;?Q/S[BB?-F,(VM[.C"/_`)-.
M7Y22/VT_9+\&#P!^S5\%/#.QXIX/`&AZO?0R0^1);ZIXH@/BG5K:2/>_SPZG
MK-W&6R-QC+;5W;5^7S&K[7'8J?3VDHKTA[B_"*/LLJH_5\NP=+9JE&36UI37
M/)?)R:+?[5&JV^B_LU?'F^NA(8V^$GCW3T$05F^TZOX:U'2++.YUQ']LOH-Y
M!)";B`Q`4K+XN6.PB6EJU-_*,DW^"'F<E3R['-_\^*J^;@XK\6C\*O\`@EEX
M;DUG]J6WU58@\?A#P#XMUUY&=%\@WJZ?X71E5B"[-_PD+)M4$X9B>%-?5Y_/
MDP'+M[2I"-O2\_\`VT^*X9I\^9J5OX-*<O2]H?\`MUC^E&OB#]#/YDM,TI]2
M_P""FDEHG!B_:UU;5?\`MGI'Q%O=;D_\AV35]U*7)D2?_4(H_?34?U/SB,.;
MB/E[8Z4O_`:KE^A_3;7PI^CD4\$-S#-;7,,4]M/%)!/;SQI+#-#*ACEAFBD!
M62)XV961@002",&FFXM-/E<=FM+6V]+`TFFFKIZ-?\`\O^%FAWW@BTU?X;O:
MW0\.^#[F%O`&HF.Y:R/@/6)+R?0?"ZW<\CAK[PM):WV@K;B21UTK3O#]U,_F
MZBRQ[UY*JXUKKGJ?Q%I?VD;<TK+I4NIW_G<TM(G+A82H*6'LU3HO]T];>R=^
M6%W?6E9PM_(J;>LCU6N<Z@H`_`'_`(*]_P#)7/A5_P!DXNO_`%)M3K[#AO\`
MW;$?]?%_Z2CX7BO_`'O"_P#7I_\`I;/R.KZ,^5/U=\+.D?@GP4SL%5="\-$L
MQ``"Z7:D\GT`-?S)BZ52MQ'Q/2HTY5*DJN9J,8IMMO$3222\VD?OV`E&&39+
M*348QH8.[>B5J,#N=-LM3UJ[@T[1M-O=1U"Y"_9[&RMI+J]FW,J(([6$%LL[
MI&-Y4%Y%4;BP#>9@\GQ&+KRHT4L0Z3:FX/EI1:T?-6>EDVG:G&<I1LO=;T]"
MKBZ=&"E-^SYE[J:O+Y07_MSBD^Z6OY3?%2PO-)^)_P`1]+U"%[:_TSQ[XPL+
MZWE!62WO++Q#J-O<PR*57:Z31NI&U<%3P.E?TYDU)X?)\IH.R=#!X6FU&_+>
M%"$7:[;MII=MVW;9^`YM)2S7,YJ]I8O$25]]:TWK:ROZ(^T?^"7W_)V&@_\`
M8F^-/_38E<^??\B^?^.G^9W<-?\`(TI_]>ZGY'],-?#'Z,?)?QZ_9._9W^)6
ME^*?&?B_X6:!=^*K+0?$&J+KVE3ZMX7U*[U&+3[J[COM8G\+:CIW]O7*W"*V
M_4A=GC:<KQ6[S?'Y?A:\\/7=J%.<XPFE.%X1<DK2UC%VLU!Q=MFGJ7EO#>59
M]GF48''4'&&88W"X:I4HR]E54,17A2G*,DG%U(QFW%U(5(J25XR6C_/!O^"6
M'ACX@?"CP3X\^&7Q"U3PSXK\5>`?"WBF;P_XN@AU;PH^L:[H=CJMS8V>J:;:
MQ:GH>D++=LD;SQ:[.BQC>9BV5]#).+,1B\OR[%8[#TW+%8:A6G[%2ARRJ4H3
MERQG*=TG)V3FM+7E?5\_B!X=9=PWQEQAP[DV,Q$L)P_G6:Y=AI8QTZE6I1P.
M.KX6C*M4HTJ,?:2ITHNI*%&,7/F<:<8M17XV^)/#NL^$/$.N>%/$5C+I>O\`
MAK5]1T+6=.F*&6QU32KN6QOK5VC9D8QW,$B[D9E;;N4E2"?N:<XU(0J0?-"<
M5*+[IZK\#\CJ4YT:DZ52/+.G)QDGT<79KY-'1?#'Q;?^!O'?ASQ'IT\MO+:W
M<UA=-#(\3R:1KME<Z!KMIO0@^7<Z)J>H6SJ<JR7#*P*L08KTU5HSIM=$U_BB
MU*+^4DG\C3"U94*].I%\O*[.VGNR3C)?.+:?DS@^GX?TK;;Y&&WR/U4_X)&?
M\G!>/?;X-ZQ^'_%;>!*^?XC_`-SH^5:/_I%0^GX5TQ]?I_L\O_3E,_H;KXP^
M]/PX_P""Q&MVDFJ?`7PY%+F^L+#XAZW>0?+\EKJMQX/L-,E'S;OFFT;5EY4#
M]UP2<A?J^&H-1Q<]DW3BO^W>=O[E)'Q?%LUS8&GUBJLFO)NFE_Z3(_%>OJ#X
M\_:_X%?!/4O&'_!+;XH:=;6T#:CXMUOQ=\4O#FZ)+JYFD\`:EH5O);V21QR2
M6^I7R_#K5=+B^6-F%_@E89RQ^5Q>*C2SZ@[^[3C"E+HE[12WZ6C[12?IW1]C
M@<'*KPUB8I>]5E.M#J_W3BK+>SE[*45Z]F?BA_3^E?5?H?';?(^X_P#@G?\`
M%G3_`(3_`+3?A:76;F*RT+Q]IVH?#?5+V?RQ%:/X@N-/O=#E=Y"%@B;Q1H^A
MPR3%D$<-Q,['8K!O)SG#/$8"IR*\Z+51+_"FI?\`DCDTNK/:R#%1PF94N=J,
M*Z=*3[<UG'T]^,4WT39_497P1^E!0`4`%`'\N'_!1+XBI\0OVJ_'RVMPUQIG
M@./3/AUII8\POX:A=]?MPH=@BQ^+K_Q$H"D9`W,JN[`??9+1]AE]'2TJMZC_
M`.WOA_\`)%$_-,_Q'M\SKV=XT+4H_P#;GQ+Y3<SXMTS3-2UK4M/T;1M/OM6U
M?5KZTTS2=*TRTGO]2U/4K^>.UL=/T^QM8WFO+ZXNI8H8H(4>2221$12S`'U)
M2C"+E*2C&*;;;2225VVWHDDKM]$>/&,IRC"$7*<FHQC%-MMNR22U;;T26K9[
M#_PS+^TA_P!&_?&W_P`-5XZ_^4-<OU_`K_F,H:?]/:?_`,D=?]FYA_T`8C_P
M15_^1#_AF7]I#_HW[XV_^&J\=?\`RAH^OX'_`*#*'_@VG_\`)!_9N8?]`&(_
M\$5?_D3@O&/PY^(/P[GL;7Q_X%\8^!KG4XII]-M_&'AC6_#,]_!;ND<\UE%K
M5C;-=11221J[Q!@I=0Q!89VI5Z-9/V-:%51WY)1E;M?E;M\S"KAZ^'<57H5*
M#E\*J0E"Z6]E)*]O(XY6*$,I*LI#*RDJRE3D$$<@@CJ*U,EIY6/Z,OC'\4;K
MXT?\$Q-9^).H,KZOXA\!^&(]>F2*.WCN/$FA?$+0_#GB2ZAMX8HX[:"?7=(U
M":.&-`L:2JBDA03\5A<.L)GL:$=(TZDN5=HNG*45\HM*Y^@8O$O&<-SQ$OBG
M2AS=/?C5C";LK63E%M+H?SF5]J?GY^RW_!'K_D:_CE_V+W@C_P!.7B&OF.)?
MX>$_Q3_*)]=PE_%QO^&G^<S]V:^3/MCQC]H7XL:?\$?@UX_^)%[<PP7.@Z!>
M#0(I?+)O_%-]&;'PUI\<4F?.\[69[,2`+)LA6>5E*1-75@L.\5B:-"*TE)<W
ME!:R?RBG\[+J<>/Q4<%@Z^(;LZ<7R+O-Z07SDU?RN^A_'N22<DDDG))Y)/<D
M^M?I*T^1^3_H?8G[!/PUN_B7^U/\+K6*.Y_L[P7JZ?$K6KNVB,HL+7P/)%J^
MER7(WH([:Z\4)X?TUG+?*=54[7.$;S,WKK#Y?7[U5[**\Y^Z_NAS2^1ZV18=
MXC,\,DGRT9>UDUT5.THW\G/DC\S^JNOS\_3@H`*`/YK/VZ?#NH?$3]OS5O`-
MA\U[XBUCX1>#M.!**$E\0>&/"4$1)E=$1%N-5=R6=%`R690":^XRF:H9/&J]
M%!5IO_MV4_\`(_.\ZIRKY[*A'><J%-?]O0@O_;C^DZ"""T@AM;6&*VMK:*."
MWMX(TA@MX(4$<4,,48"Q1)&JJJ*`%"@``"OAVW?S/T-)1227*HZ)+1)+;3I8
M^7_VV-.U34_V4OCC:Z/&TMY'X)N;^1%1I&_LW2KVRU36F"IS\FC6=^Y/10NX
M\`UWY6XPS#"<VBYTEZM-1_\`)FCS<XC*65XU06JIM_*+4I?^2IGP+_P2(^%U
M[8Z+\3_C!J5BT-MKL^E^!_"UX[!6N;;2I)M4\5.D3)N:U-[-X>A296VF6PNX
M^6A.SV.(ZZ<L/AHO6%YR7F_=A\[*3MV:[GA\*85QAB<7*-E/EIP?E'WIZ=K\
MJ3[IKH?L_7S!]>?SM_"W15U7_@JSJMF\OD+;_&WXO:UN";R6T?2O&FN11;=R
MX\V6TCC+9^42%L-MVG[.O+DX>BTO^7%&/WN$?U/@<+#FXGE'X>7$5Y?^`QJ2
M7Y']$E?&'WP4`%`!0`4`?@#_`,%>_P#DKGPJ_P"R<77_`*DVIU]APW_NV(_Z
M^+_TE'PO%?\`O>%_Z]/_`-+9^1U?1GRI^[WP-_9G\8^-_"'@G4;L+8Z;=^$/
M!6HV%W'+8ZAIP@U#1M+O8UU>6#6+>YL7CTF:"Z>SM()+F7[?9P&6`M<W%A^2
M5<MI4<PS*<^6:KXG%2<%!1C^]Q%6;YW=SJ.T[)3ER0?,Z<8\RY?V'!XB4LNR
MZ,;Q]GAL.D[W?NT:<59:*.W17:LI-VU_5'X??#?PK\/-&L].T+0M+T^[C@1+
M_4;:%)+[4;E4$<MW=7\D$<TC2D%_*^6*+>8HD6-%%;QC&"M"*BEK:*25^NBL
MM31MO=MV[G\GW[3'_)R'[0/_`&6[XK?^IWKU?I6!_P!QP?\`UXI?^FXGY-F/
M_(PQ_P#V$5__`$[(^EO^"9=[9Z;^U)IFH:A=VUAI]AX$\=WM]?7L\5K9V5G:
MZ/Y]S=W=S.ZQVUM#!&\DDLC*B*C,Q`!-<&>IO`2C%-MSII);WYK))+KY'H\.
M-1S.,I-1C&G5;;T22CJVWHDNKZ'UAH/_``5JETSXI^-[7Q9X)7Q#\(9_$]['
MX*U'PRJ:?XQT?PY:R16%E<75EJ5X++76O;6T.HO;R7%A)#<ZG<1K=O;)!#;^
M=+AWFP]+V57DQ*BN=2U@Y;NS2O&U[72DK):7NWZL.*>3$UE5H\^%<W[-PTJ1
M@M$VF[2NES6;BTVU>R27Z;?#/]IS]GSXX:7:IX/^(_A+5+C6E_L^3P;KM[::
M/XI>:YAA2?3+GPEK;0WMXA-T+8R6\%U:3N)$@GG52:\'%9=BL.IPQ&&DZ;34
MGR\]-QU3O)7C9K=/6VZ1]1@,XPTZE'$8''>QQ-*<9TW&;I5Z=2#4H2AK&I&<
M)6<9PVDKQE=7/4]:U[P+\)_!W]H:[J>@^"/!/A32[>SBFO9[?2](TK3--M%@
MLM/M$8J/DM;=(;>T@5I'V)%#&S%5/)AL-:-'"X6C:-.,:=.G".D8Q2C&*2TC
M&*22V22['H9GF=?&8G'9MFN,E7Q>-K5<3BL37FY5*U>O.56M6JSDW*=6K4E*
M<F[RE.3>K9_(_P#'WQ[IGQ0^-7Q1^(.APS6^B^+/&VOZQHT=S$(+HZ3<7THT
MV:[@#,(+R:R2":6(.X225U#,%W']*P=&6'PN'HR^*E"*=NZ2O9]D]C\@QU>.
M)QF)KTURPJU)2BGH^6^C:Z-K5KHS-^#W@B_^(/Q$\/>&M/B\P@ZGK^H9=(A'
MH?A'1[_Q7K\OF2.JJZZ-HU]L&=SR%$16=U1JQ-6-"A.;TM:*_P`4Y*$?QDB,
M'0E7Q%.E%=Y/I[M.+G+_`,EB[>9YIT_#^E;[?(YSZE_9#_:3F_9<^*S^.I/#
MB>*=$UGP_=^$O$FEI<FRU--'OM0TO4S?Z)=-NA34[:^T>RD$5S&\5Q#]HMRU
MN\Z7=KY^98'Z]A_8\_LY0DIQ=KJZ35I+>S3>JU3L]4K/T\IS%Y;BO;>S]I"4
M7"<;V?*VI7B]KIQ6C5FKK2_,OW'L_P#@IQ^R3<^'6UJ;Q9XGT_4ECWKX1N_!
M'B%_$+MF,>2MS86MSH0D^9CEM:5/W3?-RN_Y1Y%F*GR*G%K^=3CR_<VI_P#D
MI]I'B/*G3Y_:SC)?\NW3ES>ETG#_`,G/PU_:^_:);]IGXRZCX^M-.N]'\,:;
MI5EX5\%Z7J'V7^U+?PYID][>)<ZL;-FA&IWNJZEJ=])$DMP+=;R*T6XN$M%G
ME^KRW!?4<+&BVI3;<YM7MS.RLK]$DH]+VO97L?%9MF']HXN5=1<:<8J%.+M=
M0BV[RMI>3;;5W:_+=VN_F[1](U3Q!JVEZ!H=A=:KK6MZC8Z1I&EV,+W%[J6J
M:E<Q65A86=O&"T]U<74T44<:@EGD50,FNZ4HTXRG)J,()N3>B26K;?1)+4\^
M$)5)QIPBY3DU&,4M7)NR27=MV1_81\#?AG!\&_A#\//AE#+#</X/\,:?IFH7
M=MO%M>ZVR&[U_4+82QHZV]UK=SJ%Q&KHK*DZAOF!K\VQ5=XG$UJ^WM)-I/=1
MVBGYJ*2^1^L8+#+!X3#X9._L8*+:V<MY->3DVT?S.?MH?LZ7G[./QHUGP_9V
MUR?`7B9I?$OP]U*6-5BDT6[D#7>AETEE'VW1+^273G#LLLL$5G>/%$NH1H/N
M<KQJQN&C-M*M3]VHO[RVEZ26O9.\;OE/SK.,O>7XR=.*?L*GOTG;[+WCZP?N
M][<LK+F1\EHS1LKQLR.C*R.A*LC*0596'*L"`01R,5Z5NAY2TVTL?NW^RY_P
M5$\*W>BZ=X,_:/>[T#7=-M;:RM?B786%YJNCZ]';P/'YWBC3=-AGO]*UJ1HK
M<&YL[6\M;B2XEEF&GI%^^^2Q^05(R=7`VE"3NZ3:3C_@;:3COHVFK)+FN?;Y
M;Q+2<(TLPO3G%)*LDY1E;^=13E&6VJ4HMMM\MM?O=_VSOV5X[!M1/QU^'QMU
M3S#&FK^9?[0-V%TN.(WK/C^!;<MGC&>*\C^S,POR_5*B?^'3[]OQ/;_M?+%'
MF^NTK+IS:_\`@._X'PM^TC_P50\(:-IEUX;_`&<(G\5>(KJ&2!_'^NZ->V'A
MK0UGMPJW&AZ+JT=M?:YK$$KR[3J%G;6,<EO$Y34H)&BKU<#P_4E)3QO[J$?^
M7<9)R>OVI*ZC'_"W*S^R]3Q<PXFI0BZ>7KVM1_\`+V46H1\XQE:4I+^\E%-+
MXUH?9_P(_:M\+?%W]G._^-UW]CL=1\$>&]=O_B;X=L))E_L'6?"FDW.JZK';
MI=&21-,OK"U74+)S)<[8+U(9)I+FUN%3S,7E]3#8V.$5VJLHJE)]8S:2VZQ;
MY9;:J]DFCV,#F=+%9?+&.T94(2=:"^Q*$7*5K]))<T=7H[-MIG\L'B7Q!J?B
MSQ'X@\5:U.UUK/B;6]5\0:M<L69KC4]9OY]1OYV9B6+275S*Y)).6Y)K[^G"
M-*$*<%:-.,8Q7915E]R1^95*DJM2I5F[SJ2E*3\Y-MO[V?:O_!./X53?$K]I
MWPEJ<L6[0OAE!<_$+5W+>6?M.E;+3PS#"QC=6G_X2B]TFY,9`+6]A=%65E!'
MEYWB%A\!4BOCKVIQ]'K+Y<J:]6CV.'L*\1F5*37N8:]67K'2%O/G<7Z)G]/]
M?!GZ2%`'Y+_\%<?`1UGX0?#KXAP"9[CP)XVN]$N(D3,46C^.-,4W5[-)Y@V>
M7JWA;0;=5V-N.HGYEVX?Z+ARMR8FM1Z58*2]:;T7W2D_D?+<54.?"8>NMZ%1
MQ:_NU%J_E*$5\S^?CI^']*^Q/A-OD?J!\#OB)'K'_!.;]JGX:7$A-_X'UKPM
MK]F'E48T+QGXG\+I%;P0;`Q6#6?#VL322!G&=5B4A/E,G@8JCR9UE]=*RJQE
M%_XJ<9_G&44EY,^EP5=3X?S/#?:H2A)?X:DX627E*$F_\2/R_KWSYH^_/V#/
MVJ_A]^RWKOQ&U'Q_HOC'6+;Q?I/AZQTU?!UAHE_/;SZ1>:G/.;V/6O$&E+'$
M\=^FQHI)3E&!4`@UX^;Y?6Q\*"HRA%TG)OG<EHTDK<L9=O(]W(\SH99/$2KP
MJ256,%'V:BW>+;=^:4>_1L_1S4?^"NGP`BLKA](^'_QAO=15`;2TU'2O!>EV
M4TFY05N-0MO&^H2VJ;-QW)9W!R`-N#E?$CPYC+KFK48QZM.;?R3@OS1]!+BK
M`J+Y*%=R6R:IQ7S:J2:^YGY4_M5?MF_$7]J34+&RU2U@\(_#W0KIKS0O`FEW
MDUY`=0*SQ+K?B'4I(X3KNN):W$MM%*+>UM[>%Y%MK:*2YNY;SZ'+\LHY?%N+
M]I6DK2FTEI_+%:\L;J[5VV]VTHI?,9GF^(S*48R2HT*;O&G%MJ_\TWIS2L[)
MV22O9*\F_CWI^'Z8KTMOD>2C^C7_`()K_LLZI\&?`]_\5?&]M%:^-OBCI.DM
MI.EMN-YX8\#N%U2TMK\@@0:KJ\\EE>W-FRL]K'I^GQ2&*Z%U!#\3GF/CB:L<
M/2=Z6';N^DI[-KNHZI/K=M:6;_0.'<LE@J,L367+6Q$8\L>L*>Z3[.3LVNB4
M4[.Z7Z=5X1](%`!0!^/4OPU3Q1_P5JU+4M0L1>:=X;\':)\2/+>)WA232?`&
M@^%='O'92/*:U\37%A/&Y./.MHE(.<5](J_LN'8QB^5RFZ?WU)3:^<4UZ'R?
MU?VO%,I2C>-.G&K;_#2C"+^4VFO-(_86OFSZPS=8TC3?$&D:KH.L6D=_I&MZ
M;?:1JMC*76*\TW4K66ROK21HF5Q'-:S2QDHRMAS@@\U492IRC*+Y90::?9IW
M3^31,X1G"5.2O"2<6O)JS7W'F_P,^$>E?`GX7^'?A5H6J7VL:+X6NO$QTJ_U
M.."/46T_7?%FN>);2VOS;!8;B[M(=82TDN8HX$N'M6G6WMQ,((ML7B)8NO/$
M3BHRFHW2VO&$8MJ^J3Y;VUM>UW:YSX+"1P.&IX6G)RA2<^5NU[2G*:3MHVN:
MS:M>U[*]EZU7.=1^%7P;\+7ME_P5B\?#4;>6TGTS7?B?XI@BEC=&ELO$7A6\
M;3KA0P&8I].\2V\Z,.&612"0<GZS$U$^'J/*[IQI0^<9JZ^3C8^*PE*4>**_
M,N5QE6FO24'ROYJ:9^ZM?)GVH4`%`!0`4`?@#_P5[_Y*Y\*O^R<77_J3:G7V
M'#?^[8C_`*^+_P!)1\+Q7_O>%_Z]/_TMGY'5]&?*G]AG[.W_`";]\"_^R.?#
M'_U"M$K\UQO^^8O_`*_5?_2Y'ZSE_P#N&"_Z\4?_`$W$]CKF.L_C^_:8_P"3
MD/V@?^RW?%;_`-3O7J_2<#_N.#_Z\4O_`$W$_)\Q_P"1AC_^PBO_`.G9%G]G
MOPG\5/'GB[Q'X*^#EM;7?C#Q1\/O%FB/:3ZG::1+=^'KV"VC\26%G?:A/!9Q
MW%[HXNK(K=SPQ-#>3J75BM3C:F'HTZ=7$WC2IU(.]F[23]UM*[TE9Z)ZI%9?
M2Q5:K4HX1)UJE*<;74?=:2FDVTKN-UJTK-GEOC#P9XL^'_B+4O"/C;P]JWA;
MQ+H\B1ZCHNLV<MC?6WFQ)<6\ABE4>9;36TD4T,\9:*:*6.6)WC=6;HI5:=:$
M:E*:J0>THNZ[?>MFM+/1V.6M1JX>I*E6INE4AO&2LUU7R:U36C6JT.:Z>V/P
MZ5I;\#/;Y$LD\\J0Q2SS2QVZ&.WCDD=T@C+%BD*,Q$2%B20H`SS222Z6'=Z*
M]U'9=O\`(+>">ZG@M;6&6XN;B:.WM[>"-Y9YYY76.&&&&,%I97D955%!+,P`
M!)H;45=Z)=1)-M)*[>B2WOTLC]SOV9/V.]6_9V^!_P`;/CE\5X8+3Q_J/P3^
M($6B^&-BW$O@KPV?"U[JFHSZK,58)XIOOL4$3P6O-E:Q2P/-)+J%Q;V7RF/S
M*.-Q6%PF'=Z,:].\MN>7,DDO[D;[O=ZV22;^VRW*99?@L9C<4E&O+#U>6'_/
MN'(Y/F_ORM:R^%75VY-+\+.GX?TKZS;Y'Q.WR.P7P!XP?P$WQ.CT&^D\"0^*
M7\%3^(XXP]A;>)DTRVUA=*N&!W13/IUU%*K$;3G;N#%0V7MJ:K?5^=*KR<ZC
MUY;\M_O5C54*OL/K/(_8*?LW/HI\JEROMH[G'UJ9!T_#^E&WR`_<#_@G=^PY
M>6%SH?[0GQ?TN>RNH#::O\+?"5V7@N86*>=:^--=MAAHFVO')IMG*0V?],E0
M8M<_*9SFJ:E@L-*ZUC5FMNSA%_A)_P#;JZGV>09*X.&.Q4>5QM*C!Z-=JDET
M_N)_XFMC]KZ^7/L3PS]H7]G_`,$?M&_#N_\``/C*)K:3<;[PWXCM(8I-5\+:
M]'&R6VJV`D($T15C#<VC.B7-O))&6C?RYH>O!8RK@:T:M+6VDHO:4>SMMY/H
M^^J?%C\!1Q^'="JN6VL)KXH26S7Y-=5IH[-?S$?M`?LP_%G]F[7AI?Q`T%O[
M%O;F:'P[XSTHF]\+^(HXVFV?9;Y!FPU$Q022/IE\MM>1HOF&$PO'++]W@\?A
ML;"]&?O12YH/2<?5=5VDKKSOH?F^.RS%9?/EKPM!OW*D=82]'T>GPRM+K:UF
M?/7]*[=C@V^04`'3\/Z4;?(/P/I>UTKXW_"3X`Z]K5SO\+_#+]H>?1/#<6E:
MD&BU3QC9^%;Q?%4/B71K0`2VFE6<D,5DU[*8TO(/$LD<"7$3/+;\#EA<3C(0
M7OU\$I2NM5!R7)RR?=_%9?"XIMIV3]*,,;@\#.?\+#8]Q@HO>HH/G4XK=1C;
MEN[*2G9)J[7S17>>:?O9_P`$A/`7]G_#[XK?$J=8?,\3>*])\'V&^+_2H+3P
MAI;:K>S0S-%E;2[NO%T$;*DA#R:*-Z@PH6^0XCK7K8>@MJ<'-]KS=E\TH/Y2
M\S[CA2ARX?$XAV_>3C37>U-7?R;FNN\?)'[!U\V?6!0!\W_M?>!/^%C_`+,O
MQH\**TJSOX)U#7[!($$DMSJG@N6W\9Z38JIEC`%UJ?A^TMBQ;Y5N"VU]NQN[
M+:WU?'86ILE-1?DIW@W\E)OY'GYM0^L9;C*6S]FY*W\U.U2*Z;N"7S/Y(.GM
MBOT5?D?E>WR/8/AE\0D\(>%OC3X4NC)]C^)GPWA\.0*)!'##K6C>-?"?BS3[
MN8&-O,Q8Z'K-FB;H_GU13N.T(_+7H^TJ86HM'0J<W_;KA.#7WRB_D=>&K^QI
M8RD]L124%_BC4A-/[HR2V^(\?KJ.0*`"@">TM+J^NK:QL;:XO+V[N(;2SL[6
M&2XNKJZN)%AM[:VMX59YIY961$C169F8*H)(%)M13;?*HZMO1)+JWT2!)MJ,
M4VW9)):WV22[]#]D_P!D+_@F?XCFUK0?B1^T38VVE:'8M;ZOI/PNDE2YUC5;
MI#%<6#>-!#N@TS2U!22321+)=2L#;WR6HCE@G^9S+/*:C.A@FW-^ZZNR2V?)
MU;Z*5DEO%O1KZ_*>'*G/3Q&/BHPC:4:.\F]U[3I%=X7<GM+EU3_=6ODS[4*`
M"@`H`^1K?P9_9G[=-YXW6RDM[;Q/^RZ^DQ7I,IAU'5O#WQ/TK^VE0N2BRVNE
MW_A!72/`"W,3%0TI:3T75OE*I7UIXJ]NRE2?+][4_N?8\I4>3.G6Y>55,'RI
M]Y0K+F^Z+IWMW1]<UYQZH4`%`!0!\(Z]\,K;0_\`@H+\//B786D=LGCSX)>.
M[36)4<LU[KO@FY\.Z6]],CS,8Y/[`\0^&[,!(XHRNG*1ND\TUZT*[EDU:@W?
MV%>FXKM&?,[?^!1D^^O:QXD\,J>>X?$Q7*J^'J*7G*FX1OO_`"R@O^W3[NKR
M3VPH`*`"@`H`\'^+/[,GP-^.6K:7KGQ4\!P>+-4T73FTG3+J;7/$^E&UT][F
M2[:W$6A:W912@W$TC[Y$=_FQNP`!UX?'8O!QE##U?91D[M<L7JE;[47T.'%9
M;@L;*,\30524%RQ?-.-E>]K1E%;OJ>4?\.]/V._^B,V7_A8?$/\`^:ZNG^V<
MR_Z"G_X!3_\`D#F_L'*?^@-?^#*O_P`F?7'A_0=)\*Z#HGAC0+,:?H7AO2--
MT'1;!9;BX6QTG1[*'3].LUGNY99YA#9V\,8DFEDD;9EW9B2?-G.4YRJ3=YR;
ME)Z+5N[=E9+7MH>I3A"E"%*FN6%.*C%:Z1BDDKN[T2MKJ:]26?)7B3]A;]E/
MQ=XBU[Q7XB^$MIJ/B#Q/K6J>(=<U%O%7CNV:_P!8UJ^GU+4[UK>S\4100-->
MW,\IC@BBC7?M1%4!1Z,,VS"E"%*&(<84XJ,5R4](Q5DKN#>B774\JIDF5U:D
MZM3"J4ZDI2D^>HKRDVV[*:2NW?16.E^&?[(W[._P=\4P>-?AO\.+;PSXGMK.
M\L(-4B\0^+]1=+34(Q#>0BUUGQ!=VQ$D8`W&$L/X2#6=?,<;B:;I5J[G3;3M
MRP6JVUC%/\37#95@,'457#X=4JD4TI<TWH]'I*37X'?_`!+^"?PF^,-G%9?$
MWP!X:\8);1M%9W6JV"?VK81,79XM.UNU,6H:=&S.S%;:ZB!8[B"0",J&*Q&%
M;="M*EW2>GSB[Q?S1OB,'A<6DL30A5Y=G)>\O22M*/R:/A7Q=_P2@_9PUV>^
MN_#6M?$CP1).2UEIVG:]IFM:#I^90Q1;?Q#HMWJES$(MR*)-9W#Y69V*D/ZU
M+B'&P24X4JJCNW%QD_\`P&2BO_`3Q*O"^7S;=.=6AV2E&45\IQ<G\Y_,X?2?
M^"0GPE@NE?7?BM\1=1LEW[[?2;/PUHMT<HPBVWEWI^J(FV0H6_T9MRJ5&TL&
M767$F(M[F'IQ?=N4E]R<?S,8<*85/W\55E%=(J$7][4OR/LSX.?L7?LZ?`Z[
ML=8\'>`+6\\56$86#QAXKNKCQ+X@2=9?-2^LSJ#&PT/4%`6,7&D6.GOY8*DG
MS)/,\S$YGC<4G"K6<:;^Q!<D?1VUDO*3:^Y'KX3)\OP3C.C03JQVJ3;G+U5_
M=B^EX1CIZL^@O&/@_P`.^/\`POK?@OQ9I[:IX:\1V$NF:UIJWNH:=]NL)ROG
M6KWFEW5M=0Q2!=KB*>,LA9&)5F!XJ52="I"K2?+.F[Q=D[-;.S36GFCOJT:=
M>E.C5CS4YKEE&[5UU5XM/[F?*O\`P[T_8['_`#1FRX_ZG'XB=O\`N;J]#^V<
MR7_,4U;^Y3_^0/,_L'*5_P`P:5O[]7_Y,]K\)_L^?!CP1\.]6^$WASX?:';?
M#K7KJ[OM:\*7XO-=T_5+R]6S2>ZOWUZ[O9[FX`T[3_+=YBT)L;<PF,PH5Y:F
M,Q56M'$3K2=:"2C-6BTE>R7*DDM7?36[ON=E+`8.AAY86G0C'#S;<H.\DV[7
M;YFVWHK:Z65K61\E^*_^"6_[+'B349+[3+/QYX(CD*LVF^$_%D<FG*P`#M&G
MBS2=<GB#L"Q1)U12Q$:H@"KZ-//\PIQ2;IU;=9PU_P#)'#\CRJO#665)7BJE
M!?RPGI_Y/&;7WV/0_A5_P3[_`&8?A/?Q:Q9>")/&FM6Q#6NI_$:[B\4BU9>5
ME@T5K2WT9;E7VNER=,:>)XU:&2,C)QQ&<8_$1Y'5]E#JJ:Y/_)KN7RYK/J=&
M%R++<))35'VTX[2JOGMZ1LH7[/ENNC1]JUY9[`4`%`&/X@\.^'_%>CWOA[Q3
MH6C^)=`U)(X]1T/Q!IEEK.CW\<,T5S%'>Z9J,$UM=(EQ!#*JRQL%>%'&&4$5
M"<Z4E.G-TYQVE%N+731JS6FFA$Z=.K!TZL(U*<MXR2E%]=8M-/5=4?"/C/\`
MX)C_`+*/BN5I]-\.^*?`4TF]I6\&>*[P1/(\C.9$L_%<.N6UKC<%6*VAAA55
M`$8.2?7I9[F%/1SA62VYX+\X<C^]MGB5N',KJ_#3G0?_`$[F_P`I\Z7HDEY'
MGT?_``21_9NC=6;QE\:Y55@3%)XE\#A'`_A8Q?#E'"G_`&64^AK;_6+&K_EU
M07_;L_\`Y88+A7+U_P`O<1ITYZ?Z4CZ"^&'[!7[+WPKNH-3TOX<6OB?6[9BT
M.L^/;N?Q;-&P"B-XM*U#&C6\\;`O'<0Z9',C-D2?*FSCKYOCZZ<76=.#^S37
M)^*][Y.5O([\-D>6X1J4,.JDX[2JMS_\E?N*W1J-_/8]?^+O[/?P?^/"^'T^
M+'@V+Q<OA4ZHV@K+K/B+25L&UH:<-3(70-7L1<F8:38#-QYNSR/W>SS)-_-A
ML9B<'S_5JOLN>W-[L7?EO;XHNUKO:QUXK`83&^S^M4?:^RYN7WIQMS6O\,HW
MORK>^VG4\6_X=Z?L=_\`1&;+_P`+#XA__-=75_;.9?\`04__``"G_P#(''_8
M.4_]`:_\&5?_`),^D/AI\+O`7P>\*V_@GX;^'H/#'ABTN[V^ATN"[U*_`O-0
MF\^\N)+S5KRZNII)),<R3OM5%1=J(JCAKXBMB:CJUI\\VDKV2T6B5DDE;R1Z
M&&PU#!TE1PU-4J<6VHIMZO?63;^]G?UB;A0!%-!#<PRVUQ#%/;SQ203P31I+
M#-#*ACEAEB<%9(G1F5E8$$$@C!H3M:VC6PFDTTU=/1K_`(!\:_\`#O3]CL?\
MT8LAC_J</B&,8_[FZO4_MG,E_P`Q35O[E/\`^0/)_L'*5_S!K_P95_\`DP_X
M=Z?L=_\`1&++C_J</B'Q_P"7=2_MG,O^@EZ?W*?_`,@']@Y2O^8-+_N)5_\`
MDP_X=Z?L=_\`1&;+_P`+#XA__-=3_MG,O^@I_P#@%/\`^0#^P<I_Z`U_X,J_
M_)A_P[T_8['_`#1BRX_ZG#XAGI[?\)=2_MG,E_S%/_P"G_\`("_L'*5_S!I6
M_P"GE7_Y,T+7]@?]D.S96B^"FA,5Z"ZUKQ=>KQZI>^(95;\0:3S?,7_S%27I
M&"_***61Y5';!QT[RF_SDSVGP/\``OX,_#2:VN_`/PL\!>$]1M(YH8-8T;PM
MH]KKPCG$RS))KRVAU&<-'/-&?-N7_=N8_N84<M7%XJLFJN(J3B_LRG+ETV]V
M_*MNBWU.RA@L'AFG0PM*E*.THPBI?^!6YNMM7MIL>K5SG4%`!0`4`%`&-J'A
MW0M5U#1M6U/2;"]U/P]-<3Z)?W-M')=Z9)=QQQW7V2=EWQ1R^3;.\>=C2V5K
M*5\VUA>*HSG",HQDXQE;F2>CMM=>7ZM;-D2IPE*$I14I4[\K:U5][/Y+3ND]
MTK;-26%`!0`4`8MSX?TN[\0:1XFN+=9-6T+3-<TG39V6)OLUKXAN-$N-3,9:
M,O'*[>'[!=R.GR>8K!@XVTIRC"5-.T9.+:\X\R7_`*4R'3BYPJ->]34HQ?92
MY6__`$E?B;526%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
/!0`4`%`!0`4`%`!0!__9
`





#End
