#Version 7
#BeginDescription

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	String sArShoulderType[]={T("Forward"),T("Centered"),T("Backward")};
	int nArShoulderType[]={_kForward, _kCentered, _kBackward};
	PropString sShoulderType(1,sArShoulderType, T("|Shoulder type|"));
	int nShoulderType = nArShoulderType[sArShoulderType.find(sShoulderType,0)];
	Vector3d vecOffset(0,0,0);

	String sArType[]={T("Bottom closed"),T("Standard"),T("Top Closed")};
	PropString sType(2,sArType,T("Type"),1);
	int nType = sArType.find(sType);
		
	PropDouble dWidthInterior(0,U(100), T("Width Interior"));
	PropDouble dDepthTop(1,U(30), T("Depth Top"));
	PropDouble dDepthBottom(2,U(40), T("Depth Bottom"));
	PropDouble dWidthSide(3, U(120), T("Width Side"));
	PropDouble dDepthHouse(4,U(20), T("Depth House"));	

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	Element el;
	Beam bm0 = _Beam[0];
	double dElW;
	
	el = bm0.element();
	if (el.bIsValid()){
		cs = el.coordSys();
		vx = cs.vecX();
		vy = cs.vecY();
		vz = cs.vecZ();
		ptOrg = cs.ptOrg();
		dElW = el.zone(0).dH();
	}
	else{
		vx = bm0.vecX();
		vy = bm0.vecD(_ZW);
		vz = vx.crossProduct(vy);
		ptOrg = _Pt0;
		dElW = bm0.dD(vz);
	}
	
// get some doubles from logwall
	double dVisHeight, dWallHeight, dYHeight[0];
	ElementLog elLog;
	elLog = (ElementLog)el;
	if (elLog.bIsValid()) { 
		// calculate the height of the wall
		Point3d pt[] = elLog.plEnvelope().intersectPoints(cs.ptOrg(), cs.vecY());
		if (pt.length()==2) 
			dWallHeight = Vector3d(pt[0]-pt[1]).length();			
		
		dVisHeight = elLog.dVisibleHeight();
		dYHeight =  elLog.arLogYValues(dWallHeight); 
	}
	
// check if attached beam is first or last log
	int bIsFirst = FALSE, bIsLast = FALSE;;	
	double dMyHeight = vy.dotProduct(bm0.ptCen() - ptOrg);
	int nCourseNr = dYHeight.find(dMyHeight);
	if (nCourseNr == 0)
		bIsFirst = TRUE;
	else if (nCourseNr == dYHeight.length()-1)
		bIsLast = TRUE;	

// check if it is a halflog
	int bIsHalfLog = FALSE;

	Point3d ptExtr[] = bm0.realBody().extremeVertices(vy);
	if (ptExtr.length() > 0){
		if (abs(vy.dotProduct(ptExtr[0] - ptExtr[1]))	 < dVisHeight)
			bIsHalfLog =TRUE;	
	}
	vx.vis(_Pt0,11);
	
// draw plan shape
	double dMyWidth = dWidthInterior;
	double dLnWidthSide = dWidthSide;
	double dLnWidthInterior = dLnWidthSide ;//dWidthInterior;	
	Vector3d vxTrans(0.5 * vx * (dWidthSide - dWidthInterior));
	if (nShoulderType == 0){
		dMyWidth = dWidthSide ;
		vxTrans = 0 * vx;		
	}
	else{
		dLnWidthSide = dWidthInterior;
		dLnWidthInterior = dWidthSide - 2 * (dWidthSide - dWidthInterior);
 	}

	
	Point3d ptPlan[0];
	ptPlan.append(_Pt0 + vz * (0.5 * dElW - dDepthHouse) - vx * 0.5 * dMyWidth + vxTrans);
	ptPlan.append(ptPlan[0] - (1 + nShoulderType) * vxTrans);
	ptPlan.append(ptPlan[1] + vz * dDepthHouse);
	ptPlan.append(ptPlan[2] + vx * dMyWidth );
	ptPlan.append(ptPlan[3] - vz * dDepthHouse); 
	ptPlan.append(ptPlan[4] - (1 - nShoulderType) * vxTrans); 
	ptPlan.append(ptPlan[5] - vz * (dElW - 2 * dDepthHouse)); 
	ptPlan.append(ptPlan[6] + (1  + nShoulderType) * vxTrans);	
	ptPlan.append(ptPlan[7] - vz * dDepthHouse);	
	ptPlan.append(ptPlan[8] - vx * dMyWidth );	
	ptPlan.append(ptPlan[9] + vz * dDepthHouse);	
	ptPlan.append(ptPlan[10] - (nShoulderType-1) * vxTrans);
	
	PLine plPlan(vy);		 	 			
	for (int i = 0; i < ptPlan.length(); i++){
		ptPlan[i].vis(i);
		plPlan.addVertex(ptPlan[i]);
	}
	plPlan.close();
	
// draw symbol
	Display dpPlan(nColor);
	dpPlan.draw(plPlan);	

// condition check
	if (bIsHalfLog && (bIsFirst || bIsLast))
		nType = 1;
			
// standard
	if (nType == 1){
		LogNotch ln(_Pt0,vx,vz,vy,bm0.dD(vz),bm0.dD(vy), dLnWidthInterior , dDepthTop, 
			dDepthBottom, dLnWidthSide , dDepthHouse, nShoulderType , vecOffset);
		bm0.addTool(ln);	
	}
	else{
		Point3d ptBc0 = (ptPlan[2] + ptPlan[3])/2;
		BeamCut bc0(ptBc0, vx, vy, vz, dLnWidthSide, bm0.dD(vy), dDepthHouse, 0,0,-1);		
		Point3d ptBc1 = (ptPlan[8] + ptPlan[9])/2;
		BeamCut bc1(ptBc1, vx, vy, vz, dLnWidthSide, bm0.dD(vy), dDepthHouse, 0,0,1);
		
		double dDepthHor;
		int nDirVer;
		CoordSys csTrans, csTransHor;
		if (nType == 0){
			
			dDepthHor = dDepthTop;
			nDirVer = -1;
			csTrans.setToTranslation(vy * dDepthBottom);
			dpPlan.color(1);
			dpPlan.draw(PLine(	ptPlan[5], ptPlan[10]));			
		}
		else{
			
			dDepthHor = dDepthBottom;		
			nDirVer = 1;
			csTrans.setToTranslation(-vy * dDepthTop);
			dpPlan.color(2);
			dpPlan.draw(PLine(	ptPlan[0], ptPlan[6]));
		}
			
		BeamCut bcHor(_Pt0, vz, vy, vx, bm0.dD(vz) * 2, dDepthHor, vx.dotProduct(ptPlan[3] - ptPlan[9]), 0, nDirVer, 0);
		bcHor.transformBy(-nDirVer * vy * 0.5 * bm0.dD(vy));	
		bc0.transformBy(csTrans);
		bc1.transformBy(csTrans);					
		bm0.addTool(bc0);	
		bm0.addTool(bc1);	
		bm0.addTool(bcHor);		
	}


#End
#BeginThumbnail

#End
