#Version 7
#BeginDescription
Version 1.2   14.03.2006   hs@hsbcad.de
   -substitute sSpecial and sInOut by sMode
Version 1.1   10.03.2006   hs@hsbcad.de
   -Eckblech generieren im Spezialfall
Version 1.0   09.03.2006   hs@hsbcad.de
   -fügt ein Eckblech an einen oder mehreren Balken ein
   -Auswahl des Eckpunktes und des oder der Balken
   -Auswahl, ob Innen oder Aussenecke






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
setExecutionLoops(2);

// basics and props
	Unit (1, "mm");

	PropDouble dDis (0, U(8), T("Distance"));

	PropDouble dLeft (1, U(20), T("Offset Left"));

	PropDouble dRight (2, U(20), T("Offset Right"));
	
	PropDouble dThi (3, U(2), T("Thickness"));

	String sArMode[] = {T("Inner side"), T("Outer side"), T("Special")};
	PropString sMode (0, sArMode, T("Mode"));
	
	PropString sDimStyle (1, _DimStyles, T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	

// get entity
	if (_bOnInsert){
		
		_Pt0 = getPoint(T("Select corner point"));
		Point3d ptOut;
		ptOut = _Pt0;
		_Map.setPoint3d("ptOut", ptOut);
		
	
		PrEntity ssE(T("Select beams"), Beam());
  		if (ssE.go() == _kOk && _Beam.length()<3) {
			Entity ents[0];
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++)
			_Beam.append((Beam)ents[i]);
		}
		
		showDialog();
		
		return;
	}
	
	if (_Beam.length() < 1){
		reportNotice(T("\n zu wenig Balken ausgewählt"));
		eraseInstance();
	}
	

// find Mode
	int nMode = sArMode.find(sMode);


// switch dLeft and dRight
	double dLeftRight[] = {dLeft, dRight};
	if(nMode == 0)
		dLeftRight.swap(0, 1);	
	
// get Point on outside
	Point3d pt0;
	pt0 = _Pt0;
	Point3d ptOut;
	ptOut = _Map.getPoint3d("ptOut");
	ptOut.vis(3);


// get beams
	Beam bm, bm1;
	bm = _Beam0;
	

// Dimensions of Eckblech
	double dLength, dWidth, dWidth1, dThick;

// one beam selected		
	if (_Beam.length() < 2){	
		
	
	// CoordSys
		Vector3d vx, vy,vz;
	
		vx = bm.vecX(); 
		if (vx.dotProduct(_ZW)<0)
			vx = -vx;
		vx.vis(bm.ptCen(), 1); vx.normalize();
				
		vy = bm.vecY();
		if (vy.dotProduct(ptOut-bm.ptCen()) < 0)
			vy = -vy;
		vy.vis(bm.ptCen(), 150); vy.normalize();
	
		vz = vx.crossProduct(vy);
		if (vz.dotProduct(ptOut-bm.ptCen()) < 0)
			vz = -vz;
		vz.vis(bm.ptCen(), 3); vz.normalize();	


	// dimensions of beam
		double dH1 = bm.dD(vz);
		double dW1 = bm.dD(vy);
		double dL1 = bm.solidLength();		

		
	sMode.setReadOnly(TRUE);


	// get shape of beam
		Point3d ptPlane = bm.ptCen() - dL1/2 * vx; ptPlane.vis(2);
	
		Plane pn (ptPlane, vx);
	
		PlaneProfile pp, pp1;
		pp1 = bm.envelopeBody().extractContactFaceInPlane(pn, dL1/2);
	
		PLine plOutline, pl1[0];
		pl1 = pp1.allRings();
		
		pp1.shrink(-U(dDis));
		PlaneProfile pp2 = pp1;
		pp2.shrink(-U(dThi));
	
	// create Planeprofile for subtract	
		Point3d pt01, pt02, pt03, pt04;
		pt01 = bm.ptCen() + (dW1/2 + U(1000)) * vy - (dH1/2 + U(1000)) * vz;
		pt02 = bm.ptCen() + (dW1/2 + U(1000)) * vy - (dH1/2 - dRight) * vz;
		pt03 = bm.ptCen() - (dW1/2 + U(1000)) * vy - (dH1/2 - dRight) * vz;
		pt04 = bm.ptCen() - (dW1/2 + U(1000)) * vy - (dH1/2 + U(1000)) * vz;
		
		PLine plRight (pt01, pt02, pt03, pt04);
		plRight.close(); //plRight.vis(3);
		
		Point3d pt001, pt002, pt003, pt004;
		pt001 = bm.ptCen() - (dW1/2 + U(1000)) * vy + (dH1/2 + U(1000)) * vz;
		pt002 = bm.ptCen() - (dW1/2 - dLeft) * vy + (dH1/2 + U(1000)) * vz;
		pt003 = bm.ptCen() - (dW1/2 - dLeft) * vy - (dH1/2 + U(1000)) * vz;
		pt004 = bm.ptCen() - (dW1/2 + U(1000)) * vy - (dH1/2 + U(1000)) * vz;
		
		PLine plLeft (pt001, pt002, pt003, pt004);
		plLeft.close(); //plLeft.vis(4);
		
		PlaneProfile ppRight (plRight);
		PlaneProfile ppLeft (plLeft); 
				
		pp2.subtractProfile(pp1);
		pp2.subtractProfile(ppRight);
		pp2.subtractProfile(ppLeft);
		
		PLine plOut, pl2[0];
		pl2 = pp2.allRings();
	
		for (int i = 0 ; i < pl2.length(); i++)
			if (pl2[i].area() > plOut.area())
				plOut = pl2[i];

		plOut.vis(1);
		
		Point3d ptCorner = ptPlane + (dW1/2 + dDis + dThi) * vy + (dH1/2 + dDis + dThi) * vz;
		Plane pnCornerVy (ptCorner, vy);
		Plane pnCornerVz (ptCorner, vz);
		
		if (_PtG.length() < 1)
		 	_PtG.append(ptCorner);
		
		if (_PtG.length() < 2)
			_PtG.append(ptCorner + dL1 * vx);

		_PtG[0] = _PtG[0].projectPoint(pnCornerVy, U(0));
		_PtG[0] = _PtG[0].projectPoint(pnCornerVz, U(0));
		
		_PtG[1] = _PtG[1].projectPoint(pnCornerVy, U(0));
		_PtG[1] = _PtG[1].projectPoint(pnCornerVz, U(0));		
		
		Vector3d vTrans;
		vTrans = _PtG[0] - (ptCorner);

		Vector3d vBd;
		vBd = _PtG[1] - _PtG[0];
		
		Body bd (plOut, vBd, 1);
		
		CoordSys csMove;
		csMove.setToTranslation(vTrans);
		bd.transformBy(csMove);
		
		Display dp (nColor);
		dp.draw(bd);
		
	// dimensions
		dLength = (_PtG[0] - _PtG[1]).length();
		dWidth1 = dH1 - dRight + dDis + dThi;
		dWidth = dW1 - dLeft + dDis + dThi;
		dThick = dThi;

	} // end of one beams


else{
	bm1 = _Beam1;
	
	
	// CoordSys
		Vector3d vx, vy,vz;
	
		vx = bm.vecX(); 
		if (vx.dotProduct(_ZW)<0)
			vx = -vx;
		vx.vis(bm.ptCen(), 1); vx.normalize();
		
		vy = bm.vecY();
		vy.vis(bm.ptCen(), 2);
		
		if (vy.dotProduct(ptOut-bm.ptCen()) < 0 && vy.dotProduct(bm1.ptCen() - bm.ptCen()) < 0){
			vy = -vy;
		}
		if (vy.dotProduct(ptOut-bm.ptCen()) < 0 && vy.dotProduct(bm1.ptCen() - bm.ptCen()) > 0){
			vy = bm.vecZ();
		}
		if (vy.dotProduct(ptOut-bm.ptCen()) > 0 && vy.dotProduct(bm1.ptCen() - bm.ptCen()) < 0){
			vy = bm.vecZ();
		}
		
		if (vy.dotProduct(ptOut-bm.ptCen()) < 0 && vy.dotProduct(bm1.ptCen() - bm.ptCen()) < 0)
			vy = -vy;
		
		vy.vis(bm.ptCen(), 150); vy.normalize();
		
		vz = vx.crossProduct(vy);
		if (vz.dotProduct(ptOut-bm.ptCen()) < 0)
			vz = -vz;
		vz.vis(bm.ptCen(), 3); vz.normalize();

	
	// CoordSys
		Vector3d vx1, vy1,vz1;
	
		vx1 = bm1.vecX(); 
		if (vx1.dotProduct(_ZW)<0)
			vx1 = -vx1;
		vx1.vis(bm1.ptCen(), 1); vx1.normalize();
		
		vy1 = bm1.vecY();
		vy1.vis(bm1.ptCen(), 2);
		
		if (vy1.dotProduct(ptOut-bm1.ptCen()) < 0 && vy1.dotProduct(bm.ptCen() - bm1.ptCen()) < 0){
			vy1 = -vy1;
		}
		if (vy1.dotProduct(ptOut-bm1.ptCen()) < 0 && vy1.dotProduct(bm.ptCen() - bm1.ptCen()) > 0){
			vy1 = bm1.vecZ();
		}
		if (vy1.dotProduct(ptOut-bm1.ptCen()) > 0 && vy1.dotProduct(bm.ptCen() - bm1.ptCen()) < 0){
			vy1 = bm1.vecZ();
		}
		
		if (vy1.dotProduct(ptOut-bm1.ptCen()) < 0 && vy1.dotProduct(bm.ptCen() - bm1.ptCen()) < 0)
			vy1 = -vy1;
		
		vy1.vis(bm1.ptCen(), 150); vy1.normalize();
		
		vz1 = vx1.crossProduct(vy1);
		if (vz1.dotProduct(ptOut-bm1.ptCen()) < 0)
			vz1 = -vz1;
		vz1.vis(bm1.ptCen(), 3); vz1.normalize();	
	

	if (nMode == 0){
			Vector3d vTemp, vTemp1;
			vTemp = vz;
			vTemp1 = vz1;
			
			vz = vy;
			vz1 = vy1;
			vy = vTemp;
			vy1 = vTemp1;
		}
		
		
	// dimensions of beam
		double dH1 = bm.dD(vz);
		double dW1 = bm.dD(vy);
		double dL1 = bm.solidLength();		


	// dimensions of beam
		double dH11 = bm1.dD(vz1);
		double dW11 = bm1.dD(vy1);
		double dL11 = bm1.solidLength();	
	
		
	// get shape of beam
		Point3d ptPlane = bm.ptCen() - dL1/2 * vx; ptPlane.vis(2);
	
		Plane pn (ptPlane, vx);
		
		PlaneProfile pp, pp01;
		
		if (nMode != 2)
			pp01 = bm.envelopeBody().extractContactFaceInPlane(pn, dL1/2);
		

	// get shape of beam1
		Point3d ptPlane1 = bm1.ptCen() - dL1/2 * vx; ptPlane1.vis(2);
	
		Plane pn1 (ptPlane1, vx);
		
		PlaneProfile pp1, pp11;
		
		if (nMode != 2)
			pp11 = bm1.envelopeBody().extractContactFaceInPlane(pn1, dL11/2);
		
	
	// special
		if (nMode == 2){
			//sInOut.setReadOnly(TRUE);
			Point3d pt1, pt2, pt3, pt4, pt5, pt6;
			pt1 = bm.ptCen() - dH1/2 * vz - dW1/2 * vy; pt1.vis(0);
			pt2 = bm.ptCen()+ dH1/2 * vz - dW1/2 * vy; pt2.vis(0);
			pt5 = bm.ptCen() + dH1/2 * vz + dW1/2 * vy; pt5.vis(0);
			pt4 = bm1.ptCen() + dH11/2 * vz1 - dW11/2 * vy1; pt4.vis(0);
			pt6 = bm1.ptCen() - dH11/2 * vz1 - dW11/2 * vy1; pt6.vis(0);
		
			Line lnTemp (pt2, pt5 - pt2);
			Plane pnTemp (pt4, vz1);
			pt3 = lnTemp.intersect(pnTemp, U(0)); pt3.vis(0);
		
			PLine plTemp (pt1, pt2, pt3, pt4);
			plTemp.addVertex(pt6);
			plTemp.close(); plTemp.vis(0);
		
			PlaneProfile pp02 (plTemp);
			pp01 = pp02;
			
			CoordSys csMove;
			csMove.setToTranslation(-vx * dL11/2);
			pp01.transformBy(csMove);
		}
		
	
	
	// PlaneProfile of Eckblech
		if (nMode != 2)
			pp01.unionWith(pp11);				
		
		pp01.shrink(-U(dDis));
		PlaneProfile pp2 = pp01;
		pp2.shrink(-U(dThi));
		
		
// create Planeprofile for subtract			
		Point3d pt001, pt002, pt003, pt004;
		Point3d pt01, pt02, pt03, pt04;
		
		pt001 = bm.ptCen() - (dW1/2 + U(1000)) * vy + (dH1/2 + U(1000)) * vz;
		pt002 = bm.ptCen() - (dW1/2 - dLeftRight[0]) * vy + (dH1/2 + U(1000)) * vz;
		pt003 = bm.ptCen() - (dW1/2 - dLeftRight[0]) * vy - (dH1/2 + U(1000)) * vz;
		pt004 = bm.ptCen() - (dW1/2 + U(1000)) * vy - (dH1/2 + U(1000)) * vz;
		
		pt01 = bm1.ptCen() - (dW11/2 + U(1000)) * vy1 + (dH11/2 + U(1000)) * vz1;
		pt02 = bm1.ptCen() - (dW11/2 - dLeftRight[1]) * vy1 + (dH11/2 + U(1000)) * vz1;
		pt03 = bm1.ptCen() - (dW11/2 - dLeftRight[1]) * vy1 - (dH11/2 + U(1000)) * vz1;
		pt04 = bm1.ptCen() - (dW11/2 + U(1000)) * vy1 - (dH11/2 + U(1000)) * vz1;	

		PLine plLeft (pt001, pt002, pt003, pt004);
		plLeft.close(); 	
			
		PLine plRight (pt01, pt02, pt03, pt04);
		plRight.close();
				
		Vector3d vTemp = bm.ptCen() - bm1.ptCen();
		vTemp.normalize();
		Vector3d vTemp1 = vTemp.crossProduct(vx);
		vTemp1.normalize();
		double dTemp = vTemp1.dotProduct(vz);
		double dTemp1 = vTemp1.dotProduct(vz1);
		double dTemp2 = vTemp1.dotProduct(vy);
		double dTemp3 = vTemp1.dotProduct(vy1);
	
	if (nMode == 0 && dTemp > 0 && dTemp1 > 0 && dTemp2 > 0 && dTemp3 > 0){
		Plane pnMirror (bm.ptCen(), vy);
		CoordSys csMirror;
		csMirror.setToMirroring(pnMirror);
		plLeft.transformBy(csMirror);
		
		Plane pnMirror1 (bm1.ptCen(), vy1);
		CoordSys csMirror1;
		csMirror1.setToMirroring(pnMirror1);
		plRight.transformBy(csMirror1);
	}

		plLeft.vis(1);	
		plRight.vis(2);	

		PlaneProfile ppRight (plRight);
		PlaneProfile ppLeft (plLeft); 
				
		pp2.subtractProfile(pp01);
		pp2.subtractProfile(ppLeft);
		pp2.subtractProfile(ppRight);

		
		PLine plOut, pl2[0];
		pl2 = pp2.allRings();

						
		for (int i = 0 ; i < pl2.length(); i++)
			if (pl2[i].area() > plOut.area())
				plOut = pl2[i];

	if (nMode == 0){
		for (int i = 0 ; i < pl2.length(); i++)
			if (pl2[i].area() < plOut.area())
				plOut = pl2[i];
	}

		plOut.vis(2);
		
		
	// Create body with Grippoints
		Point3d ptCorner = ptPlane + (dW1/2 + dDis + dThi) * vy + (dH1/2 + dDis + dThi) * vz;
		Plane pnCornerVy (ptCorner, vy);
		Plane pnCornerVz (ptCorner, vz);
		
		if (_PtG.length() < 1)
		 	_PtG.append(ptCorner);
		
		if (_PtG.length() < 2)
			_PtG.append(ptCorner + dL1 * vx);

		_PtG[0] = _PtG[0].projectPoint(pnCornerVy, U(0));
		_PtG[0] = _PtG[0].projectPoint(pnCornerVz, U(0));
		
		_PtG[1] = _PtG[1].projectPoint(pnCornerVy, U(0));
		_PtG[1] = _PtG[1].projectPoint(pnCornerVz, U(0));		
			
		Vector3d vTrans;
		vTrans = _PtG[0] - (ptCorner);

		Vector3d vBd;
		vBd = _PtG[1] - _PtG[0];
		
		Body bd (plOut, vBd, 1);
		
		CoordSys csMove;
		csMove.setToTranslation(vTrans);
		bd.transformBy(csMove);
		
		Display dp (nColor);
		dp.draw(bd);
		
		
		/*Sheet sh;
		if (!_Map.hasInt("Sheet")){
			//sh.dbCreate(ptMid,vx, vz, vy, U(10), U(10), dThi, 0,0,1);		
			//sh.joinRing(pl, FALSE);
			sh.dbCreate(pp2, vBd.length(), 1);
			sh.setColor(4);
			_Map.setEntity("Sheet-Entity", sh);
		
			sh.assignToGroups(bm);
		}
		_Map.setInt("Sheet", 1);*/
	
	
	// dimensions
		dLength = (_PtG[0] - _PtG[1]).length();
		dWidth = dH1 - dLeft + dDis + dThi;
		dWidth1 = dH11 ;
		dThick = dThi;

	} // end for two beams


// assign to Group
	assignToGroups(bm);


// setCompareKey
	setCompareKey(String(dLength) + String(dWidth) + String(dWidth1) + String(dThick));	
	
	
// model + hardware
	String sModel = T("Eckblech") + ": " + dLength + " x " + dWidth + " x " + dWidth1 + " x " + dThick;
	model(sModel);
	material(T("Eckblech"));
	
	int u=1;
	
	






#End
#BeginThumbnail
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
M'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!
M_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V
M%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!
M0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`
M!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=
M(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%
M;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`
M"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"B
MHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_
M`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4
MK'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`
M=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60
MT`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUT
MG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?
MI_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]
MMB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`
MH`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!
M_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0
M`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_X
MR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__
M`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=
M(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%
M;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K
M_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*
M`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_
M`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4
MK'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`
M%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4
M`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"P
MII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?
MI_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]
MMB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ
M'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@
M`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0
M`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!
M0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`
M!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V
M_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%
M;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K
M_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"B
MHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H
M*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4
MK'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`
M%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4
M`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUT
MG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?
M\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]
MMB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ
M'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!
M_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R
M&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0
M`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!
M0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`
M!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=
M(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.
M?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K
M_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"B
MHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_
M`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_
M`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`
M%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4
M`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUT
MG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?
MI_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H
M`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ
M'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!
M_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V
M%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!
M0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`
M!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=
M(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%
M;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`
M"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"B
MHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_
M`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4
MK'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`
M=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60
MT`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUT
MG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?
MI_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]
MMB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`
MH`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!
M_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0
M`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_X
MR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__
M`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=
M(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%
M;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K
M_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*
M`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C[U+_
M`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4
MK'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`
M%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4
M`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"P
MII__`*60T`=!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?
MI_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]
MMB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ
M'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@
M`H`*`"@`H`*`"@`H`*`.?\9?\@.V_P"PII__`*60T`=!0`4`%`!0`4`4K'_C
M[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!0`4`%`!0
M`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`!0`4`%`!
M0`4`%`!0`4`4K'_C[U+_`*^!_P"BHZYJ'\2K_B_]MB=%;X*?I_[=(NUTG.%`
@!0`4`<_XR_Y`=M_V%-/_`/2R&@#H*`"@`H`*`"@#_]D`
`






#End
