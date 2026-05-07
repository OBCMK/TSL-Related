#Version 7
#BeginDescription
Verison 1.8   14.03.2006   hs@hsbcad.de
   -output of sheet dimensions improved
Version 1.7   14.03.2006   hs@hsbcad.de
   -minor revision
Version 1.6   14.03.2006   hs@hsbcad.de
   -Verbesserung der Sortierung der Polyliniepunkte
Version 1.5   10.03.2006   hs@hsbcad.de
   -minor revision
Version 1.4   10.03.2006   hs@hsbcad.de
  -festlegen der Aussenlinie für Platte verbessert
Version 1.3   09.03.2006   hs@hsbcad.de
   -bitmap eingefügt
Version 1.2   09.03.1006   hs@hsbcad.de
   -minor revision on beam boundary
Version 1.1   09.03.2006   hs@hsbcad.de
   -Reihenfolge bei bOnInsert geändert
   -variable Eingabe von Abstand
Version 1.0   08.03.2006   hs@hsbcad.de
   -erzeugen eines Bleches auf der gewählten Seite eines Balkens








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
// basics and props
	Unit (1, "mm");

	PropDouble dDis (0, U(8), T("Distance"));

	PropDouble dTop (1, U(0), T("Top"));

	PropDouble dBot (2, U(0), T("Bottom"));
	
	PropDouble dThi (3, U(2), T("Thickness"));
	
	PropDouble dDepR (4, U(25), T("Tenon depth right"));
	PropDouble dDepL (5, U(25), T("Tenon depth left"));

	PropString sDimStyle (0, _DimStyles, T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	

// get entity
	if (_bOnInsert){
		
		_Pt0 = getPoint(T("Select point on outer side"));
		Point3d ptOut;
		ptOut = _Pt0;
		_Map.setPoint3d("ptOut", ptOut);
		
		_Beam.append(getBeam(T("Select Beam")));
		
		if(_Beam.length() == 0)
			return;	

		showDialog();	
		
		return;
	}


// get Pointon outside
	Point3d pt0;
	pt0 = _Pt0;
	Point3d ptOut;
	ptOut = _Map.getPoint3d("ptOut");
	ptOut.vis(3);	


// get beam
	if (_Beam.length() < 1)	
		eraseInstance();
	
	Beam bm;
	bm = _Beam[0];			
	
	
// create Vectors
	Vector3d vx, vy,vz;
	
	vx = bm.vecX(); 
	
	vy = vx.crossProduct(_ZW);
	if (vy.dotProduct(ptOut-bm.ptCen()) < 0)
		vy = -vy;
	vy.normalize();
	
	if (vx.dotProduct(vy.crossProduct(_ZW))>0)
		vx = -vx;
	vx.normalize();
	
	vz = vx.crossProduct(vy);
	if (vz.dotProduct(_ZW) < 0)
		vz = -vz;
	vz.normalize();
		
	vx.vis(bm.ptCen(), 1); 
	vy.vis(bm.ptCen(), 150);
	vz.vis(bm.ptCen(), 3);

// get shape of beam
	Point3d ptPlane = bm.ptCen() + bm.dD(vy)/2 * vy; ptPlane.vis(2); // 
	
	Plane pn (ptPlane, vy);
	
	PlaneProfile pp, pp1;
	pp1 = bm.realBody().extractContactFaceInPlane(pn, U(1));
	
	PLine plOutline, pl1[0];
	pl1 = pp1.allRings();
	
	for (int i = 0 ; i < pl1.length(); i++)
			if (pl1[i].area() > plOutline.area())
				plOutline = pl1[i];
				
	plOutline.vis(1);
	
	
// find points to cut sheet on both ends

// get dimensions of beam
	double dH1 = bm.dD(vz);
	double dW1 = bm.dD(vy);
	double dL1 = bm.solidLength();
	
// get angle of beam
	Point3d ptBeamEnd[0];
	ptBeamEnd.append(bm.ptCen() + dL1/2 * vx);
	Plane pl2 (bm.ptCen(), _ZW);
	Point3d ptBeamEndProjected[] = pl2.projectPoints(ptBeamEnd); 
	
	Vector3d vCut = (ptBeamEndProjected[0] - bm.ptCen()); vCut.normalize();
	double dAngle = vx.angleTo(vCut);
	if (dAngle < 0)
		dAngle = - dAngle;
		
//plOutline.vis(1);
// offset outlines of sheet (dTop, dBot)
	Point3d ptOutline[] = plOutline.vertexPoints(TRUE);
	Point3d ptOuter[0];
	double dTop1 = dTop/cos(dAngle);
	double dBot1 = dBot/cos(dAngle);
	for (int i = 0; i < ptOutline.length(); i++){
		ptOutline[i].vis(0);
		Plane pnOuter (ptOutline[i], vz);
		Point3d ptTempOuter = bm.ptCen().projectPoint(pnOuter, U(0));
		double dLengthOuter = (ptOutline[i] - ptTempOuter).length();
		
		if ((vz.dotProduct(ptOutline[i] - bm.ptCen()) > 0))
			ptTempOuter = ptTempOuter + dLengthOuter/cos(dAngle) * _ZW;
		else
			ptTempOuter = ptTempOuter - dLengthOuter/cos(dAngle) * _ZW;

		dLengthOuter = (ptOutline[i] - ptTempOuter).length();
		double dL12 = bm.dL()/2;
		if (dLengthOuter > dL12 - U(100)){
			
		if (vz.dotProduct(ptOutline[i] - bm.ptCen()) > 0){
			Plane pn (bm.ptCen() + dH1/2 * vz, vz);
			Point3d ptTemp = ptOutline[i].projectPoint(pn, U(0));
			double dLength = (ptTemp - ptOutline[i]).length();
			ptOutline[i] = ptOutline[i] + dLength/cos(dAngle) * _ZW;
			ptOutline[i] = ptOutline[i] - dTop1 * _ZW; //ptOutline[i].vis(1);
			ptOuter.append(ptOutline[i]);
		}
		else{
			Plane pn (bm.ptCen() - dH1/2 * vz, vz);
			Point3d ptTemp = ptOutline[i].projectPoint(pn, U(0));
			double dLength = (ptTemp - ptOutline[i]).length();
			ptOutline[i] = ptOutline[i] - dLength/cos(dAngle) * _ZW; ptOutline[i].vis(i);
			ptOutline[i] = ptOutline[i] + dBot1 * _ZW; //ptOutline[i].vis(i);
			ptOuter.append(ptOutline[i]);
		}
		}
	}
	
	PLine plOut (ptOuter[0], ptOuter[1], ptOuter[2], ptOuter[3]);
	plOut.close(); plOut.vis(3);
	

// find points for cut	
	Point3d ptPl[] = plOut.vertexPoints(TRUE);
	Line ln (bm.ptCen(), vCut);
	
	Point3d ptOrder[0];
	if (dAngle > 0){
		ptOrder = ln.orderPoints(ptPl);
	}
	else{
		for (int i = 0; i < ptPl.length(); i++){
			ptOrder.append(ptPl[i]);
		}
	}
	
	Point3d ptAr[0], ptRight[0], ptLeft[0], ptR[0], ptL[0];
	for (int i = 0; i < ptOrder.length(); i++){
		Vector3d vDirection = ptOrder[i] - bm.ptCen();
		if (vDirection.dotProduct(vx) < 0)
			ptLeft.append(ptOrder[i]);
		if (vDirection.dotProduct(vx) > 0)
			ptRight.append(ptOrder[i]);
	}
	
	for (int i = 0; i < ptRight.length(); i++){
		Point3d pt00  (0,0,0);
		Line lnZ (pt00, _ZW);
		ptR = lnZ.orderPoints(ptRight);
		ptL = lnZ.orderPoints(ptLeft);
	}
	
	ptAr.append(ptR[0] + dDepR/cos(dAngle) * vx);
	ptAr.append(ptR[1] + dDepR/cos(dAngle) * vx);
	ptAr.append(ptL[1] - dDepL/cos(dAngle) * vx);
	ptAr.append(ptL[0] - dDepL/cos(dAngle) * vx);
	
	for (int i = 0; i < ptAr.length(); i++)
		ptAr[i].vis(2);
			
	PLine pl (ptAr[0], ptAr[1], ptAr[2], ptAr[3]);
	pl.close();
	
	PlaneProfile ppSh (pl);
	
	
// create sheet
	CoordSys csMove;
	csMove.setToTranslation(vy * dDis);
	pl.transformBy(csMove);
	pl.vis(2);
	
	CoordSys csMove1;
	csMove1.setToTranslation(vy * (dThi/2 + dDis));
	ppSh.transformBy(csMove1);
	
	Point3d ptMid;
	ptMid.setToAverage(pl.vertexPoints(TRUE)); ptMid.vis(3);
	
	Sheet sh;
	if (!_Map.hasInt("Sheet")){
		sh.dbCreate(ptMid, vx, vz, vy, U(10), U(10), dThi, 0,0,1);
		//sh.dbCreate(ppSh, dThi);
		sh.joinRing(pl, FALSE);
		sh.setColor(4);
		_Map.setEntity("Sheet-Entity", sh);
		
		sh.assignToGroups(bm);
	}
	_Map.setInt("Sheet", 1);

eraseInstance();






#End
#BeginThumbnail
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
A`4`%`#UFECBDB21UCDQO4,0&QTR.]`#*`"@`H`*`/__9
`



#End
