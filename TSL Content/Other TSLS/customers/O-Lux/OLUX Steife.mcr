#Version 7
#BeginDescription
Version 1.0   26.07.2005   hs@hsbcad.de
   -fügt eine beidseitige Verstrebung an einen Doppel-T-Träger ein 

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
// Declare dims of Steife
	PropDouble dLenSte (0, U(215), T("Length") + " " + "Steife");
	PropDouble dWidSte (1, U(140), T("Width") + " " + "Steife");
	PropDouble dThiSte (5, U(8), T("Thickness") + " " + "Steife");
	PropDouble d1Ste (2, U(165), T("Length") + " " + "Abschrägung");
	PropDouble d2Ste (3, U(110), T("Width") + " " + "Abschrägung");
	PropDouble d3Ste (4, U(20), T("Length") + " " + T("Width")+ " " + " Abschrägung"); 
	PropString sMatSte (3, "Stahl", T("Material") + " " + "Steife");
	PropDouble dDensitySte (6, 7850, T("Density") + " [kg/m³]");
	
// Declare dims of Blech
	PropDouble dLenBle (7, U(200), T("Length") + " " + "Blech");
	PropDouble dWidBle (8, U(120), T("Width") + " " + "Blech");
	PropDouble dThiBle (11, U(15), T("Thickness") + " " + "Blech");
	PropDouble d1Ble (9, U(40), T("Distance") + " " + T("Top"));
	PropDouble d2Ble (10, U(40), T("Width") + " " + T("Side"));
	PropDouble dDiaBle (12, U(19), T("Diameter") + " " + "Bohrung im Blech");
	PropString sMatBle (4, "Stahl", T("Material") + " " + "Blech");
	PropDouble dDensityBle (13, 7850, T("Density") + " [kg/m³]");

// Declare dims of Stab
	PropString sDesc (8, "Gewindestange", T("Description"));
	PropDouble dDiaSta (14, U(16), T("Diameter") + " " + "Stab");
	PropDouble dLenSta (15, U(300), T("Length") + " " + "Stab");
	PropString sFest (1, "4.6", "Festigkeit");
	PropString sDes (2, "Upat_Sc", T("Description") + " " + "Stab");
	PropString sMatSta (5, "Stahl", T("Material") + " " + "Stab");
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(6,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(7,sArDisplayMode,T("Display mode") + " " + T("Chain"));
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
		_Beam.append(getBeam(T("Select Beam")));
		_Pt0 = getPoint();
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// invalid
	if (_Beam.length() < 1){
		eraseInstance();
		return;
	}
	
// declare standards
	Beam bm0;
	bm0 = _Beam[0];
	
	double dHbm, dWbm;
	dHbm = bm0.dD(_Z0);
	dWbm = bm0.dD(_Y0);
	
	if(_ZW.isCodirectionalTo(_Z0))
		_Z0 = _Z0;
	else
		_Z0 = -_Z0;
	
	Vector3d vx, vy, vz;
	vz = _ZW;
	vx = _X0;
	vy = vz.crossProduct(vx);
	
// find type
	int nType[0];
	nType.append(sType.find(bm0.name("profile")));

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
	
// Error display
	if (nType.find(-1)>-1){
		Display dpErr(1);
		dpErr.draw(T("Profile not found!"),_Pt0, _XW,_YW,1,0,_kDeviceX);
	}
	
// distance to hole
	//double d3Ste = dRadius[nType[0]] * 1.5;

// display	
	Display dpModel(nColor);

// cs
	CoordSys csMirror;

// ptX midpoint
	Point3d ptXSte, ptXBle;
	ptXSte = _Pt0 + ((dHbm/2 - dGurt[nType[0]]) - dWidSte/2) * vz + (dSteg[nType[0]]/2 + dLenSte/2) * vy + dThiSte/2 * vx;
	ptXSte.vis(3);
	ptXBle = _Pt0 + dHbm/2 * vz + (dWbm/2 + dWidBle/2) * vy;
	ptXBle.vis(3);

// Weight
	double dWeightSte;

// Number
	int nNumSte = 2;
	
// Body Steife
  	if (dLenSte > 0 && dWidSte > 0 && dThiSte > 0){
		if (_PtG.length() < 2){
			_PtG.append(ptXSte + 0.6 * -_Y0 * dLenSte + 0.6 * -_Z0 * dWidSte);
			_PtG.append(ptXSte + 0.6 * _Y0 * dLenSte + 0.6 * _Z0 * dWidSte);
		}	
		_PtG[0].vis(2);
		_PtG[1].vis(2);
		
		PLine pl(_Pt0 + dSteg[nType[0]]/2 * vy + (dWidSte - (dHbm/2 - dGurt[nType[0]])) * -vz,
			_Pt0 + dSteg[nType[0]]/2 * vy + (dWidSte - (dHbm/2 - dGurt[nType[0]])) * -vz + (dWidSte - d3Ste) * vz);
		pl.addVertex(_Pt0 + (dSteg[nType[0]]/2 + d3Ste) * vy + (dHbm/2 - dGurt[nType[0]]) * vz);
		pl.addVertex(_Pt0 + (dSteg[nType[0]]/2 + dLenSte) * vy + (dHbm/2 - dGurt[nType[0]]) * vz);
		pl.addVertex(_Pt0 + (dSteg[nType[0]]/2 + dLenSte) * vy + ((dHbm/2 - dGurt[nType[0]]) - (dWidSte - d2Ste)) * vz);
		pl.addVertex(_Pt0 + (dSteg[nType[0]]/2 + (dLenSte - d1Ste)) * vy + (dWidSte - (dHbm/2 - dGurt[nType[0]])) * -vz);
		pl.close();
		Body bdSteife (pl, (_Pt0 + dThiSte * -vx) - _Pt0, 0);
		dpModel.draw(bdSteife);
		csMirror.setToMirroring(Plane(_Pt0,vy));
		bdSteife.transformBy(csMirror);
		dpModel.draw(bdSteife);
		dpModel.showInShopDraw(bm0);	
		
		// Weight
		dWeightSte = bdSteife.volume() * dDensitySte * 1e-009;
		
		// write data for shopdrawing tsl
		Map mapSub;
		mapSub.setVector3d("vx", vy);
		mapSub.setVector3d("vy", vz);
		mapSub.setVector3d("vz", vx);
				
		mapSub.setPoint3d("pt0", ptXSte);
		
		mapSub.setPoint3d("ptDimX1_0", ptXSte + vy * dLenSte/2);
		mapSub.setPoint3d("ptDimX1_1", ptXSte - vy * dLenSte/2);
		mapSub.setPoint3d("ptDimX1_2", ptXSte - vy * (dLenSte/2 - d3Ste));
		
		mapSub.setPoint3d("ptDimY0_0", ptXSte + vz * dWidSte/2);
		mapSub.setPoint3d("ptDimY0_1", ptXSte - vz * dWidSte/2);
		mapSub.setPoint3d("ptDimY0_2", ptXSte + vz * (dWidSte/2 + dGurt[nType[0]]));
		mapSub.setPoint3d("ptDimY0_3", ptXSte + vz * (dWidSte/2 - (dWidSte - d2Ste)));		

		mapSub.setPoint3d("ptDimX0_0", ptXSte + vy * dLenSte/2);
		mapSub.setPoint3d("ptDimX0_1", ptXSte - vy * dLenSte/2);
		mapSub.setPoint3d("ptDimX0_2", ptXSte - vy * (dLenSte/2 - (dLenSte - d1Ste)));			
				
		mapSub.setPoint3d("ptDimY1_0", ptXSte + vz * dWidSte/2);
		mapSub.setPoint3d("ptDimY1_1", ptXSte - vz * dWidSte/2);
		mapSub.setPoint3d("ptDimY1_2", ptXSte + vz * (dWidSte/2 - d3Ste));
		
		mapSub.setString("Desc", "Steife");
		mapSub.setInt("Qty", nNumSte);
		mapSub.setString("Profile", "BL" + dThiSte + "x" + dWidSte);
		mapSub.setString("Mat", sMatSte);
		mapSub.setDouble("Length", dLenSte);
		mapSub.setDouble("Weight", dWeightSte);
		 
		
		mapSub.setPLine("pl0", pl);
		
	//set header infofor shopdwg tsl
		_Map.setString("TSLShopDesc0", T("Pos.") + _ThisInst.posnum()); 
		_Map.setString("TSLShopDesc1", T("Aussteifung") + " " + dLenSte + "/" + dWidSte);

		_Map.setMap("mp0", mapSub);
		
		// declare dimline
		Display dpDim(6);
		
		Point3d ptDimX0[0], ptDimY0[0], ptDimX1[0], ptDimY1[0];	
		DimLine dlX0(_PtG[1], vy, vz);
		DimLine dlY0(_PtG[1], -vz, vy);
		DimLine dlX1(_PtG[0], vy, vz);
		DimLine dlY1(_PtG[0], vz, -vy);
		
		ptDimY0.append(ptXSte + vz * dWidSte/2);
		ptDimY0.append(ptXSte - vz * dWidSte/2);
		ptDimY0.append(ptXSte + vz * (dWidSte/2 + dGurt[nType[0]]));
				
		// declare dim
		//Dim dimX0(dlX0,  ptDimX0, "<>",  "<>",nDispDelta, nDispChain); 
		Dim dimY0(dlY0,  ptDimY0, "<>",  "<>",nDispDelta, nDispChain);
		dimY0.setReadDirection(_YW); 
		
		dpDim.addViewDirection(vx);
		dpDim.dimStyle(sDimStyle);
		dpDim.draw(dimY0);
		//dpDim.draw(dimX0);
		dpDim.showInShopDraw(bm0);
	}

// visualize
	_Pt0.vis();
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 150);
	vz.vis(_Pt0, 3);
	
// Number
	int nNumSta = 2;

// Body Stab
	if(dLenSta > 0 && dDiaSta > 0){
		PLine pl2(vz);
		pl2.createCircle(_Pt0 + (dHbm/2 - dGurt[nType[0]]) * vz + (dLenBle/2 - d1Ble) * -vx + ((dWbm/2 + dWidBle) - d2Ble) * vy, 
							vz, dDiaSta/2);
		Body bdStab (pl2, (_Pt0 + dLenSta * vz) - _Pt0, 1);
		dpModel.draw(bdStab);
		csMirror.setToTranslation((_Pt0 + (dLenBle - 2 * d1Ble) * vx + (dWbm + (2 * dWidBle - 2 * d2Ble)) * -vy) - _Pt0);
		bdStab.transformBy(csMirror);
		dpModel.draw(bdStab);	
	}

// Weight
	double dWeightBle;
		
// Number
	int nNumBle = 2;

// Body Blech
	if(dLenBle > 0 && dWidBle > 0 && dThiBle > 0){
		if (_PtG.length() < 4){
			_PtG.append(ptXBle + 0.6 * vx * dLenBle + 0.6 * -vy * dWidBle);
			_PtG.append(ptXBle + 0.6 * -vx * dLenBle + 0.6 * vy * dWidBle);
		}			
		_PtG[2].vis(2);
		_PtG[3].vis(2);
		
		PLine pl1(_Pt0 + (dHbm/2 - dGurt[nType[0]]) * vz + dLenBle/2 * -vx + dWbm/2 * vy, _Pt0 +
			 (dHbm/2 - dGurt[nType[0]]) * vz + dLenBle/2 * -vx + (dWbm/2 + dWidBle) * vy); 
		pl1.addVertex(_Pt0 + (dHbm/2 - dGurt[nType[0]]) * vz + dLenBle/2 * vx + (dWbm/2 + dWidBle) * vy);
		pl1.addVertex(_Pt0 + (dHbm/2 - dGurt[nType[0]]) * vz + dLenBle/2 * vx + dWbm/2 * vy);
		pl1.close();
		Body bdBlech (pl1, (_Pt0 + dGurt[nType[0]] * -vz) - _Pt0, -1);
		// Drill in Blech
		PLine pl3(vz);
		pl3.createCircle(_Pt0 + (dHbm/2 - dGurt[nType[0]]) * vz + (dLenBle/2 - d1Ble) * -vx + ((dWbm/2 + dWidBle) - d2Ble) * vy, 
							vz, dDiaBle/2);
		Body bdHole (pl3, (_Pt0 + dGurt[nType[0]] * vz) - _Pt0, 1);
		dpModel.draw(bdHole);
		dpModel.draw(bdBlech);
		csMirror.setToMirroring(Plane(_Pt0,vy));
		bdBlech.transformBy(csMirror);
		dpModel.draw(bdBlech);
		bdBlech.subPart(bdHole);
		dpModel.draw(bdBlech);
		csMirror.setToTranslation((_Pt0 + (dLenBle - 2 * d1Ble) * vx + (dWbm + (2 * dWidBle - 2 * d2Ble)) * -vy) - _Pt0);
		bdHole.transformBy(csMirror);
		dpModel.draw(bdHole);
		bdBlech.subPart(bdHole);
		dpModel.showInShopDraw(bm0);
		
		// Weight
		dWeightBle = bdBlech.volume() * dDensityBle *1e-009;
		
		// write data for shopdrawing tsl
		Map mapSub;
		mapSub.setVector3d("vx", vx);
		mapSub.setVector3d("vy", -vy);
		mapSub.setVector3d("vz", vz);
				
		mapSub.setPoint3d("pt0", ptXBle);
		
		mapSub.setPoint3d("ptDimX0_0", ptXBle - vx * dLenBle/2);
		mapSub.setPoint3d("ptDimX0_1", ptXBle + vx * dLenBle/2);
		mapSub.setPoint3d("ptDimX0_2", ptXBle - vx * (dLenBle/2 - d1Ble));
		
		mapSub.setPoint3d("ptDimY0_0", ptXBle + vy * dWidBle/2);
		mapSub.setPoint3d("ptDimY0_1", ptXBle - vy * dWidBle/2);
		mapSub.setPoint3d("ptDimY0_2", ptXBle + vy * (dWidBle/2 - d2Ble));

		mapSub.setPoint3d("ptDimX1_0", ptXBle - vx * dLenBle/2);
		mapSub.setPoint3d("ptDimX1_1", ptXBle + vx * dLenBle/2);			
				
		mapSub.setPoint3d("ptDimY1_0", ptXBle + vy * dWidBle/2);
		mapSub.setPoint3d("ptDimY1_1", ptXBle - vy * dWidBle/2);
		
		mapSub.setPoint3d("ptTxt0", ptXBle - vx * (dLenBle/2 - d1Ble) + vy * (dWidBle/2 - d2Ble - 0.75*dDiaBle));
		
		mapSub.setPLine("pl0", pl1);
		mapSub.setPLine("pl1", pl3);
		
		mapSub.setString("Desc", "Blech");
		mapSub.setInt("Qty", nNumBle);
		mapSub.setString("Profile", "BL" + dThiBle + "x" + dWidBle);
		mapSub.setString("Mat", sMatBle);
		mapSub.setDouble("Length", dLenBle);
		mapSub.setDouble("Weight", dWeightBle);
		mapSub.setString("sTxt0", sDes + " " + dDiaSta + "x" + dLenSta + "-" + sFest);
		
		_Map.setMap("mp1", mapSub);
		
		// declare dimline
		Display dpDim(6);
		
		Point3d ptDimX0[0];	
		DimLine dlX0(_PtG[3], vx, vy);
			
		ptDimX0.append(ptXBle - vx * dLenBle/2);
		ptDimX0.append(ptXBle + vx * dLenBle/2);
		ptDimX0.append(ptXBle - vx * dThiSte/2);
		ptDimX0.append(ptXBle + vx * dThiSte/2);
		
		
		// declare dim
		Dim dimX0(dlX0,  ptDimX0, "<>",  "<>",nDispDelta, nDispChain);
		dimX0.setReadDirection(_YW);
		
		dpDim.addViewDirection(vz);
		dpDim.dimStyle(sDimStyle);
		dpDim.draw(dimX0);
		dpDim.showInShopDraw(bm0);
	}
	
// hardware
	Hardware( "Steife", "Steife" + ": " + dLenSte + " x " + dWidSte + " x " + dThiSte, "Steife", 
	dLenSte, 0, nNumSte, sMatSte);
	
	Hardware( sDesc, sDesc + ": " + dDiaSta + " x " + dLenSta, sDesc, 
	dLenSta, dDiaSta, nNumSta, sMatSta);

	Hardware( "Blech", "Blech" + ": " + dLenBle + " x " + dWidBle + " x " + dThiBle, "Blech",
	dLenBle, 0, nNumBle, sMatBle);

// setCompareKey
	setCompareKey(sMatSte + String(dLenSte) + String(dWidSte) + String(dThiSte) + String(d1Ste) + String(d2Ste) + String(d3Ste) + String(dDensitySte) + String(dWeightSte) + nNumSte + 
					sMatBle + String(dLenBle) + String(dWidBle) + String(dThiBle) + String(d1Ble) + String(d2Ble) + String(dDiaBle) + String(dDensityBle) + String(dWeightBle) + nNumBle + 
					sMatSta + String(dLenSta) + String(dDiaSta) + nNumSta);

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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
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
M!0`4`%`!0`4`%`!0!!]I_P!GCZU7*!,I#*&'0C-2`M`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%`_=
MK41<B_U*?[HK(8^@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"@?N5H(N1?ZE/\`=%9C'T`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`9[_<K1["+L/^I3_=%9C'T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`V3B-B/0T`47^[6C$7P`!@<`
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
$``#_V10`
`

#End
