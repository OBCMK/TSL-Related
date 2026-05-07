#Version 7
#BeginDescription
Version 1.0   27.07.2005   th@hsbCAD.de
   - erzeugt einen Stahlträgeranschluß mit Kopfplatte
   - 3 vordefinierte Typen + freie Parametereingabe bei Option
     Verbindungstyp 'Frei'
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArConType[] = {T("Free"), "10/16", "8/16", "7/120"};
	double dArConT[] = {U(10), U(10), U(10), U(10)};
	double dArConW[] = {U(100), U(160), U(160), U(120)};
	double dArConH[] = {U(100), U(100), U(80), U(70)};	
	double dArDrX[] = {U(80), U(80), U(80), U(60)};			
	double dArDrY[] = {U(40), U(40), U(0), U(0)};	
	double dArDiamDr[] = {U(13), U(13), U(21), U(13)};
	String sArHWDesc[] = {"", "M12*35-10.9 DIN 6914", "M20-4.6 DIN 7990", "M12-4.6 DIN 7990"};	


	int nQtyDr[] = {2,4,2,2};
	PropString sConType(1, sArConType, T("Connection Type"));
	
	
	PropDouble dPlateW(4, 0, T("Connector") + " " + T("Width"));
	PropDouble dPlateH(5, 0, T("Connector") + " " + T("Height"));
	PropDouble dPlateT(0, 0, T("Connector") + " " + T("Thickness"));
	PropString sMat1 (4, "ST37", T("Material"));
	PropDouble dDensity (8, 7800, T("Density") + " [kg/m³]");
	
	PropInt nNumDr(1, 2, T("Qty Drills"));
	PropDouble dDistDrX(6, 0, T("Distance") + " " + T("Drills") + " X");	
	PropDouble dDistDrY(7, 0, T("Distance") + " " + T("Drills") + " Y");	
	PropDouble dDiamDr(9, 0, T("Diameter") + " " + T("Drill"));	
	PropString sHWDesc(6, sArHWDesc, T("Hardware"));
		
	PropDouble dGapT(1, 0, T("Gap") + " " + T("Top"));
	PropDouble dGapB(2, 0, T("Gap") + " " + T("Bottom"));	
	PropDouble dGapE(3, U(10), T("Gap") + " " + T("Edge"));
	
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(3,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	String sArNY[] = {T("No"), T("Yes")};	
	PropString sShowDim(5,sArNY,T("Show Dimlines"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// declare types and dims
	String sType[]={T("Rectangular"), T("Round"), "HEA 100", "HEA 120", "HEA 140", "HEA 160", "HEA 180", "HEA 200", "HEA 220", "HEA 240", "HEA 260", "HEA 280", "HEA 300", "HEA 320", "HEA 340", "HEA 360", "HEA 400", "HEA 450", "HEA 500", "HEA 550", "HEA 600", "HEA 650", "HEA 700", "HEA 800", "HEA 900", "HEA 1000", "HLA 1000 A", "HXA 1000 A", "HEB 100", "HEB 120", "HEB 140", "HEB 160", "HEB 180", "HEB 200", "HEB 220", "HEB 240", "HEB 260", "HEB 280", "HEB 300", "HEB 320", "HEB 340",
		"HEB 360", "HEB 400", "HEB 450", "HEB 500", "HEB 550", "HEB 600", "HEB 650", "HEB 700", "HEB 800", "HEB 900", "HEB 1000", "HL 1000 B", "HX 1000 B", "HEM 100", "HEB 120", "HEM 140", "HEM 160", "HEM 180", "HEM 200", "HEM 220", "HEM 240", "HEM 260", "HEM 280", "HEM 300", "HEM 320", "HEB 340", "HEM 360", "HEM 400", "HEM 450", "HEM 500", "HEM 550", "HEM 600", "HEM 650", "HEM 700", "HEM 800", "HEM 900", "HEM 1000", "HL 1000 M", "HX 1000 M",
		"IPE 80", "IPE 100", "IPE 120", "IPE 140", "IPE 160", "IPE 180", "IPE 200", "IPE 220", "IPE 240", "IPE 270", "IPE 300", "IPE 330", "IPE 360", "IPE 400", "IPE 450", "IPE 500", "IPE 550", "IPE 600", "U 30-15", "U 30 ", "U 40-20", "U 40 ", "U 50-25", "U 50", "U 60", "U 65", "U 80", "U 100", "U 120", "U 140", "U 160", "U 180", "U 200", "U 220", "U 240", "U 260", "U 280", "U 300", "U 320", "U 350", "U 380", "U 400"};
	double dSteg[]={0,0, U(5), U(5), U(5.5), U(6), U(6), U(6.5), U(7), U(7.5), U(7.5), U(8), U(8.5), U(9), U(9.5), U(10), U(11), U(11.5), U(12), U(12.5), U(13), U(13.5), U(14.5), U(15), U(16), U(16.5), U(16.5), U(18), U(6), U(6.5), U(7), U(8), U(8.5), U(9), U(9.5), U(10), U(10), U(10.5), U(11), U(11.5), U(12),
		U(12,5), U(13.5), U(14), U(14.5), U(15), U(15.5), U(16), U(17), U(17.5), U(18.5), U(19), U(19), U(19), U(12), U(12.5), U(13), U(14), U(14.5), U(15), U(15.5), U(18), U(18), U(18.5), U(21), U(16), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21), U(21),
		U(3,8), U(4.1), U(4.4), U(4.7), U(5), U(5.3), U(5.6), U(5.9), U(6.2), U(6.6), U(7.1), U(7.5), U(8), U(8.6), U(9.4), U(10.2), U(11.1), U(12), U(4), U(5), U(5), U(5), U(5), U(5), U(5), U(5.5), U(6), U(6), U(6), U(7), U(7), U(7.5), U(8), U(8.5), U(9), U(9.5), U(10), U(10), U(14), U(14), U(13.5), U(14)};
	double dGurt[]={0,0, U(8), U(8), U(8.5), U(9), U(9.5), U(10), U(11), U(12), U(12.5), U(13), U(14), U(15.5), U(16.5), U(17.5), U(19), U(21), U(23), U(24), U(25), U(26), U(27), U(28), U(30), U(31), U(31), U(32), U(10), U(11), U(12), U(13), U(14), U(15), U(16), U(17), U(17.5), U(18), U(19), U(20.5), U(21.5),
		U(22,5), U(24), U(26), U(28), U(29), U(30), U(31), U(32), U(33), U(35), U(36), U(36), U(36), U(20), U(21), U(22), U(23), U(24), U(25), U(26), U(32), U(32.5), U(33), U(39), U(29), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40), U(40),
		U(5,2), U(5.7), U(6.3), U(6.9), U(7.4), U(8), U(8.5), U(9.2), U(9.8), U(10.2), U(10.7), U(11.5), U(12.7), U(13.5), U(14.6), U(16), U(17.2), U(19), U(4.5), U(7), U(5.5), U(7), U(6), U(7), U(6), U(7.5), U(8), U(8.5), U(9), U(10), U(10.5), U(11), U(11.5), U(12.5), U(13), U(14), U(15), U(16), U(17.5), U(16), U(16), U(18)};
	double dRadius[]={0,0, U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30), U(12), U(12), U(12), U(15), U(15), U(18), U(18), U(21), U(24), U(24), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30),
		U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30), U(12), U(12), U(12), U(15), U(15), U(18), U(18), U(21), U(24), U(24), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(27), U(30), U(30), U(30), U(30), U(30),
		U(5), U(7), U(7), U(7), U(9), U(9), U(12), U(12), U(15), U(15), U(15), U(18), U(18), U(21), U(21), U(21), U(24), U(24), U(2), U(3.5), U(2.5), U(3.5), U(3), U(3.5), U(3), U(4), U(4), U(4.5), U(4.5), U(5), U(5.5), U(5.5), U(6), U(6.5), U(6.5), U(7), U(7.5), U(8), U(8.75), U(8), U(8), U(9)};


// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select Male Beam")));
		_Beam.append(getBeam(T("Select Female Beam")));
		showDialog();
		if (sConType != T("Free")){
			int nMyType = sArConType.find(sConType);
			dPlateT.set(dArConT[nMyType]);
			dPlateW.set(dArConW[nMyType]);
			dPlateH.set(dArConH[nMyType]);	
			dDistDrX.set(dArDrX[nMyType]);	
			dDistDrY.set(dArDrY[nMyType]);													
			nNumDr.set(nQtyDr[nMyType]);
			dDiamDr.set(dArDiamDr[nMyType]);
			sHWDesc.set(sArHWDesc[nMyType]);
		}
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// invalid
	if (_Beam.length() < 2){
		eraseInstance();
		return;
	}
	
	

// declare standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx, vy, vz;
	vz = _Z1;
	vy = bm1.vecD(_ZW);
	vx = vz.crossProduct(vy);
	
// preset values on property change
	if (_kNameLastChangedProp == T("Connection Type") && sConType != T("Free")){
		int nMyType = sArConType.find(sConType);
		dPlateT.set(dArConT[nMyType]);
		dPlateW.set(dArConW[nMyType]);
		dPlateH.set(dArConH[nMyType]);	
		dDistDrX.set(dArDrX[nMyType]);	
		dDistDrY.set(dArDrY[nMyType]);													
		nNumDr.set(nQtyDr[nMyType]);	
		dDiamDr.set(dArDiamDr[nMyType]);	
		sHWDesc.set(sArHWDesc[nMyType]);		
	}	
	
// find type
	int nType[0];
	nType.append(sType.find(bm0.name("profile")));
	nType.append(sType.find(bm1.name("profile")));	
	
// some ints
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	
	
	int bShowDim = sArNY.find(sShowDim);
	
			
// Error display
	if (nType.find(-1)>-1){
		Display dpErr(1);
		dpErr.draw(T("Profile not found!"),_Pt0, _XW,_YW,1,0,_kDeviceX);
	}
	
//	stretch
	Point3d ptX = Line(bm1.ptCen(), bm1.vecX()).closestPointTo(_Pt0);
	ptX = ptX - _Z1 * (0.5 * dSteg[nType[1]] + dPlateT);
	ptX.vis(20);
	bm0.addTool(Cut(ptX, _Z1), _kStretchOnToolChange);	
	
// BeamCuts
	BeamCut bc1(bm1.ptCen(), bm1.vecX(), _Y1, _Z1, bm1.dL(), bm1.dH(), bm1.dW() + 2 * dGapE,0,0,0);
	bc1.transformBy(_Y1 * (bm1.dH() - dGurt[nType[1]] - dGapT));
	bm0.addTool(bc1);
	bc1.transformBy(_Y1 * (2 * (-bm1.dH() + dGurt[nType[1]]) + dGapT + dGapB));
	bm0.addTool(bc1);	
	
	
// connector
	if (dPlateT > 0 && dPlateW > 0 && dPlateH > 0){
		if (_PtG.length() < 2){
			_PtG.append(ptX + 0.6 * _X1 * dPlateW + 0.6 * _Y1 * dPlateH);
			_PtG.append(ptX - 1.5 * _X1 * dPlateW + 1.5 * _Y1 * dPlateH);			
		}
	
		Body bd(ptX, _Z1, _X1, _Y1, dPlateT, dPlateW, dPlateH, 1, 0, 0);
		Drill dr0(ptX, ptX + _Z1 * bm1.dW(), dDiamDr/2);
		dr0.transformBy(-_X1 * 	0.5 * dDistDrX);
		dr0.transformBy(-_Y1 * 	0.5 * (nNumDr/2 -1) * dDistDrY);
		Drill dr1(ptX, ptX + _Z1 * bm1.dW(), dDiamDr/2);
		dr1.transformBy(_X1 * 	0.5 * dDistDrX);
		dr1.transformBy(-_Y1 * 	0.5 * (nNumDr/2 - 1) * dDistDrY);
				
		for (int i = 0; i < nNumDr/2; i++){
			bd.addTool(dr0);
			bm1.addTool(dr0);
			bd.addTool(dr1);
			bm1.addTool(dr1);
			dr0.transformBy(_Y1 * dDistDrY);
			dr1.transformBy(_Y1 * dDistDrY);
		}
		
		// write data for shopdrawing tsl
		PlaneProfile pp(bd.extractContactFaceInPlane(Plane(ptX,vz), dPlateT));
		Map mapSub;
		mapSub.setVector3d("vx", vx);
		mapSub.setVector3d("vy", vy);
		mapSub.setVector3d("vz", vz);		
		mapSub.setPoint3d("pt0", ptX);
		mapSub.setString("Desc", T("Blech"));
		mapSub.setInt("Qty", 1);
		mapSub.setString("Mat", sMat1);
		mapSub.setDouble("Length", dPlateW);
		mapSub.setDouble("Weight", bd.volume()/1000000000 * dDensity);
		mapSub.setString("Profile", "BL" + dPlateT + "x" + dPlateH);		
				
		mapSub.setPoint3d("ptDimX0_0", ptX - vx * 0.5 * dPlateW);
		mapSub.setPoint3d("ptDimX0_1", ptX + vx * 0.5 * dPlateW);
		mapSub.setPoint3d("ptDimY0_0", ptX - vy * 0.5 * dPlateH);
		mapSub.setPoint3d("ptDimY0_1", ptX + vy * 0.5 * dPlateH);		


		mapSub.setPoint3d("ptDimX1_0", ptX - vx * 0.5 * dPlateW);
		mapSub.setPoint3d("ptDimX1_1", ptX + vx * 0.5 * dPlateW);
		mapSub.setPoint3d("ptDimX1_2", ptX + vx * 0.5 * dDistDrX);		
		mapSub.setPoint3d("ptDimX1_3", ptX - vx * 0.5 * dDistDrX);	
				
		mapSub.setPoint3d("ptDimY1_0", ptX - vy * 0.5 * dPlateH);
		mapSub.setPoint3d("ptDimY1_1", ptX + vy * 0.5 * dPlateH);
		
		mapSub.setPoint3d("ptTxt0", ptX - 0.5 * vx * dPlateW + 0.55 * vy * dPlateH);
		mapSub.setString("sTxt0", sHWDesc);	
			
		Point3d pt = ptX;
		pt.transformBy(-vy * 0.5 * (nNumDr/2 - 1) * dDistDrY);

		for (int i = 0; i < nNumDr/2; i++){
			mapSub.setPoint3d("ptDimY1_" + (i + 2), pt);
			pt.transformBy(vy * dDistDrY);
		}

		PLine pl[] = pp.allRings();
		for (int i = 0; i < pl.length(); i++)
			mapSub.setPLine("pl" + i, pl[i]);
			
		//set header infofor shopdwg tsl
		_Map.setString("TSLShopDesc0", T("Pos.") + _ThisInst.posnum());	
		_Map.setString("TSLShopDesc1", T("Anschlußplatte") + " " + dPlateW + "/" + dPlateH);	
		_Map.setMap("mp0", mapSub);
				
		Display dpModel(nColor);
		dpModel.draw(bd);
		dpModel.showInShopDraw(bm0);

		
		// declare dimline
		if (bShowDim){
			Display dpDim(6);
			dpDim.dimStyle(sDimStyle);
			Point3d ptDimX[0], ptDimY[0];	
			DimLine dlX(_PtG[1], vx, -vy);
			DimLine dlY(_PtG[1], vy, vx);

			ptDimX.append(ptX + 0.5 * vx * dPlateW);
			//ptDimX.append(ptX + 0.5 * vx * dDistDrX);	
			ptDimX.append(ptX);
			//ptDimX.append(ptX - 0.5 * vx * dDistDrX);				
			ptDimX.append(ptX - 0.5 * vx * dPlateW);
	
			
			ptDimY.append(ptX + 0.5 * vy * dPlateH);
			ptDimY.append(ptX - 0.5 * vy * dPlateH);
		
			// declare dim
			Dim dimX(dlX,  ptDimX, "<>",  "<>",nDispDelta, nDispChain); 
			Dim dimY(dlY,  ptDimY, "<>",  "<>",nDispDelta, nDispChain); 
			dimX.setReadDirection(vx);		
			dimX.setDeltaOnTop(TRUE);
			dimY.setReadDirection(vx);
				
			dpDim.addViewDirection(_Z1);
			dpDim.draw(dimX);
			dpDim.draw(dimY);
			dpDim.showInShopDraw(bm0);
		}
			
					
		// description in Z1 dir
		if (_PtG.length() < 1)
			_PtG.append(ptX + 0.6 * _X1 * dPlateW + 0.6 * _Y1 * dPlateH); 
		Display dpZ1(nColor);
		dpZ1.dimStyle(sDimStyle);
		dpZ1.addViewDirection(_Z1);
		
		dpZ1.draw(T("Anschlußplatte"), _PtG[0], -_X1, -_Y1,0,0,_kDeviceX);
		dpZ1.draw(dPlateH + "/" + dPlateW + "/" + dPlateT, _PtG[0], -_X1, -_Y1,0,-3,_kDeviceX);
		dpZ1.draw(nNumDr + " " + T("Drills"), _PtG[0], -_X1, -_Y1,0,-6,_kDeviceX);	
		dpZ1.showInShopDraw(bm0);			
			
	}
	
	View vwPlan(ptX, vx, vy, _Pt0.X() + U(200), _Pt0.Y() + U(200), U(200), U(200), 0);		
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!JW,BXYR/>@"5;P<;E_$4`
M2+<1MWQ]:`)00PR"#]*`%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,OKT
MYH`2@`H`4$@Y!Q0!(MQ*HQN_/F@"5;P_Q(#]*`)5N8CW(^HH`D5U;[K`T`.H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`QZ`%W$=Z`%W>HH`7</I0`?B*`%H`2@!:`'K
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
24`%`!0`4`%`!0`4`%`!0`/_9
`

#End
