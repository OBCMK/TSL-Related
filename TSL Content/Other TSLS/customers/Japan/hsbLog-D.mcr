#Version 7
#BeginDescription
Version 1.5   29.08.2006   th@hsbCAD.de
   - non d-log connection added
Version 1.4   29.08.2006   th@hsbCAD.de
   - single tool insertion enhanced
Version 1.3   29.08.2006   th@hsbCAD.de
   - property 'width of UM' added
Version 1.2   25.08.2006   th@hsbCAD.de
Version 1.0   24.08.2006   th@hsbCAD.de
   - initial version
   - creates D-Log connection on a single beam



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("|No|"), T("|Yes|")};
	String sArLR[] = {T("|Left|"), T("|Right|")};		
	String sArShoulderType[]={T("|Forward|"),T("|Centered|"),T("|Backward|")};//
	int nArShoulderType[]={_kForward, _kCentered, _kBackward};//
	PropString sShoulderType(1,sArShoulderType, T("|Shoulder type|"));
	PropString sAlignment(4,sArLR, T("|Alignment|"));	
	
	//PropString sD_D(4,sArNY, T("|Connects with other D-Log|"));
	Vector3d vecOffset(0,0,0);

	String sArType[]={T("|Bottom closed|"),T("|Standard|"),T("|Top Closed|")};
	PropString sType(2,sArType,T("|Type|"),1);
	int nType = sArType.find(sType);

	PropDouble dDepthTop(1,U(60), T("|Depth Top|"));
	PropDouble dDepthBottom(2,U(60), T("|Depth Bottom|"));
	//PropDouble dDepthDLog(0,U(33),T("|Depth D-Profile|"));	
	PropString sDOnIcon(3, sArNY,T("|Profile on icon side|"),1);
	PropDouble dA(3,U(12), "A");// + T("|Width D-Log House|"));	
	PropDouble dB(4,U(12), "B");// " + T("|Depth D-Log house|"));		
	PropDouble dC(5,U(13), "C");//"   " + "(C) " + T("|Depth inner house|"));
	PropDouble dD(6,U(2), "D");//"   " + "(D) " +  T("|Width mitre extension|"));	
	PropDouble dE(0,U(80),"E");//lognotch width
	PropDouble dF(8,U(40),T("|width of UM|") );//Width of Universal mill
	double dHalfAngle = U(45);// only perp connections supported
	PropDouble dWidthOther(7,U(113), "   " + "(F) " +  T("|Width other beam|"));
		
	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,171,T("|Color|"));	

//on insert
	if (_bOnInsert)
	{
		showDialog();
		_Beam.append(getBeam());	
		_Pt0 = getPoint(T("Select insertion point.") + " " + T("Center of intersecting log/wall"));		
	}	
	
// stop
	if (_Beam.length() < 0)
	{
		eraseInstance();
		return;	
	}
		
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
	
// ints
	int bDOnIcon = sArNY.find(sDOnIcon);
	int nAlign = sArLR.find(sAlignment);	
	int nShoulderType = nArShoulderType[sArShoulderType.find(sShoulderType,0)];
	//int bD_D = sArNY.find(sD_D);
	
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

// icon side	
	Line ln(bm0.ptCen(),vx);	
	double dPnOffset = 0.5 * dElW;

// mirror d-log pline if connection backwards
	CoordSys csMirr,csMirrX,csMirrZ, csMirrCenter;
	csMirrX.setToMirroring(Plane(_Pt0, vz));	
	csMirrZ.setToMirroring(Plane(_Pt0, vx));	
	csMirrCenter.setToMirroring(_Pt0);	
	CoordSys csRot;
	csRot.setToRotation(dHalfAngle, vy, _Pt0);	

// Line and Plane
	ln.transformBy(csRot);	
	Plane pn(bm0.ptCen(), vz);

// reference point
	Point3d ptRef = _Pt0 - (vz+vx) * 0.5 * dElW;
	ptRef.transformBy(vx * (dA + 0.5 * dE) + vz * (dC + 0.5 * dE));
	ptRef.vis(3);
	
// reference for dlog/standard connections	
	Point3d ptRef2;
	Line lnStd(_Pt0 - nShoulderType  * vx * 0.5 * dWidthOther, vz);
	
// width of house
	double dWidthHouse = dA + dD + dE;
	if (dWidthOther > 0)
		dWidthHouse = (dWidthOther - dA);
// draw plan shape
	Point3d ptPlan[7];
	ptPlan[2] = ptRef- vx * (dA+dD + 0.5 * dE) + vz * (0.5 * dE);
	ptPlan[2].vis(5);
	ptRef2 = ptPlan[2];
	ptPlan[1] = ptPlan[2] + vz * (dB);
	ln.transformBy(ptPlan[1]-_Pt0);	
	ptPlan[0] = ln.intersect(pn, dPnOffset);	
	ptPlan[3] = ptPlan[2] +vx * dWidthHouse ;		
	ptPlan[4] = ptPlan[3] +vz * (dB);
	ptPlan[5] = ptPlan[4] +vx * (dA + dD);	
	csRot.setToRotation(90, vy, ptPlan[0]);
	ln.transformBy(csRot);
	ln.transformBy(ptPlan[5]-ptPlan[0]);	
	ptPlan[6] =ln.intersect(pn, dPnOffset);	;
					
	double dDepthDLog = vz.dotProduct(ptPlan[0]-ptPlan[1]);
	
// the pline	
	PLine plPlan(vy);		 	 			
	for (int i = 0; i < ptPlan.length(); i++){
		ptPlan[i].vis(i);
		plPlan.addVertex(ptPlan[i]);
	}
	plPlan.close();
	
// lognotch width
	//double dE = abs(vx.dotProduct(ptPlan[3] - ptPlan[2])) - dA - dD;	
	
	
// opposite side
	double dInnerMillWidth = (dE+dA);
	if (dWidthOther > 0)
		dInnerMillWidth 	= dWidthOther - dA;
	Point3d ptPlan2[0];
	PLine plPlan2(vy);
	ptPlan2.append(ptRef - vz * (0.5 * dE + dC) + vx * (0.5 * dE + dA));//-dDepthDLog
	ptPlan2.append(ptPlan2[ptPlan2.length()-1] + vz * dC);
	ptPlan2.append(ptPlan2[ptPlan2.length()-1] - vx * dInnerMillWidth );	
	ptPlan2.append(ptPlan2[ptPlan2.length()-1] - vz * dC);
	//dDepthInnerHouse
	for (int i = 0; i < ptPlan2.length(); i++){
		//ptPlan2[i].vis(i);
		plPlan2.addVertex(ptPlan2[i]);
		
	}	
	plPlan2.close();	
			
// draw symbol
	Display dpPlan(nColor);
//	if (dWidthOther > 0)
//	{
//		plPlan.transformBy(vx * (vx.dotProduct(_Pt0- ptPlan[2]) -dDepthDLog - 0.5 * dWidthOther));
//		plPlan2.transformBy(vx * (vx.dotProduct(_Pt0- ptPlan[2]) -dDepthDLog - 0.5 * dWidthOther));	
//	}
	if (nAlign && dWidthOther <= 0)
	{
		plPlan.transformBy(vx * dDepthDLog);
		plPlan2.transformBy(vx * dDepthDLog);	
		ptPlan2[0].transformBy(vx * dDepthDLog);
	}
	if (nShoulderType == -1)
	{
		plPlan.transformBy(csMirrZ);
		plPlan2.transformBy(csMirrZ);	
		ptRef2.transformBy(csMirrZ);
		ptPlan2[0].transformBy(	csMirrZ);			
	}
	if (!bDOnIcon)
	{
		plPlan.transformBy(csMirrX);
		plPlan2.transformBy(csMirrX);		
		ptRef2.transformBy(csMirrX);
		ptPlan2[0].transformBy(csMirrX);	
	}
	ptRef2.vis(2);
	// set transformation for dlog/standard connection
	CoordSys csStd,csStdInner;
	lnStd.vis(9);
	csStd.setToTranslation(vx * vx.dotProduct(lnStd.ptOrg() - ptRef2));
		
	if (nAlign == 0)
		csStdInner.setToTranslation(vx * (dWidthOther  + vx.dotProduct(lnStd.ptOrg() - ptPlan2[0])));			
	else
	{
		csStdInner.setToTranslation(-vx * (dWidthOther -vx.dotProduct(lnStd.ptOrg() - ptPlan2[0])));	
		;
	}
	ptPlan2[0].vis(1);
	if (dWidthOther > 0)
	{
		plPlan.transformBy(csStd);
		plPlan2.transformBy(csStdInner);	
		ptRef2.transformBy(csStd);
	}
	
	dpPlan.draw(plPlan);	
	dpPlan.draw(plPlan2);
	ptRef2.vis(3);

// toolings
	BeamCut bc;
	Vector3d vxBc, vzBc;	
	double dBcWidth;

	double dLnoWidth = dE;
	Point3d ptLno = ptRef;
	if (dWidthOther > 0)
	{
		dLnoWidth = dInnerMillWidth -dA;
		ptLno = _Pt0 - vx * (0.5 * dWidthOther - 0.5 * dLnoWidth - dA);//ptRef2 + vx * (dWidthHouse - 0.5 *dLnoWidth );
;//		dLnoWidth =  vx.dotProduct(ptPlan[3]-ptRef) + 0.5 * dE;
//		ptLno.transformBy(csStd);
	}
	// add bottom and top milling
	LogNotch lno(ptLno,vx,vz,vy,bm0.dD(vz),bm0.dD(vy), dLnoWidth , dDepthTop, 
		dDepthBottom,0 , 0, nShoulderType , vecOffset);
	if (nAlign && dWidthOther <= 0)
		lno.transformBy(vx * dDepthDLog);
	if (dWidthOther > 0)
		;//lno.transformBy(csStd);			
	bm0.addTool(lno);
		
	//left tool d-log side
	vxBc = ptPlan[1]- ptPlan[0];
	dBcWidth = vxBc.length();
	vxBc.normalize();
	vzBc = vxBc.crossProduct(vy);
	bc = BeamCut(ptPlan[0], vy, vxBc, vzBc, U(10000),dBcWidth , U(1000), 0, 1,1);
	if (nAlign && dWidthOther <= 0)
		bc.transformBy(vx * dDepthDLog);
	if (nShoulderType == -1)
		bc.transformBy(csMirrZ);
	if (!bDOnIcon)
		bc.transformBy(csMirrX);	
	if (dWidthOther > 0)
		bc.transformBy(csStd);	
			
	bm0.addTool(bc);

	
	//right tool d-log side
	vxBc = ptPlan[ptPlan.length()-1]- ptPlan[ptPlan.length()-2];
	dBcWidth = vxBc.length();
	vxBc.normalize();
	vzBc = vxBc.crossProduct(vy);
	bc = BeamCut (ptPlan[ptPlan.length()-2], vy, vxBc, vzBc, U(10000),dBcWidth , U(1000), 0, 1,1);
	if (nAlign && dWidthOther <= 0)
		bc.transformBy(vx * dDepthDLog);
	if (nShoulderType == -1)
		bc.transformBy(csMirrZ);
	if (!bDOnIcon)
		bc.transformBy(csMirrX);
	if (dWidthOther > 0)
		bc.transformBy(csStd);			
	bm0.addTool(bc);


	//house
	bc = BeamCut(ptPlan[2], vy, vx, vz, U(10000),dWidthHouse  , dDepthDLog + dB + U(1), 0, 1,1);
	if (nAlign && dWidthOther <= 0)
		bc.transformBy(vx * dDepthDLog);
	if (nShoulderType == -1)
		bc.transformBy(csMirrZ);
	if (!bDOnIcon)
		bc.transformBy(csMirrX);
	if (dWidthOther > 0)
		bc.transformBy(csStd);			
	bm0.addTool(bc);	
		//bc.cuttingBody().vis(1);	


	//side step
	bc = BeamCut(ptPlan[ptPlan.length()-2] , vy, vx, vz, U(10000),dF , dDepthDLog  + U(1), 0, -1 ,1);//(dA+dD*2) replaced by dF;
	if (nAlign && dWidthOther <= 0)
		bc.transformBy(vx * dDepthDLog);
	if (nShoulderType == -1)
		bc.transformBy(csMirrZ);
	if (!bDOnIcon)
		bc.transformBy(csMirrX);
	if (dWidthOther > 0)
		bc.transformBy(csStd);		
	//bc.cuttingBody().vis(6);	
	bm0.addTool(bc);	


	//house on inner side
	bc = BeamCut(ptPlan2[1], vy, vx, vz, U(10000),dInnerMillWidth  , dDepthDLog + dC + U(1), 0, -1,-1);
	if (nAlign && dWidthOther <= 0)
		bc.transformBy(vx * dDepthDLog);
	if (nShoulderType == -1)
		bc.transformBy(csMirrZ);
	if (!bDOnIcon)
		bc.transformBy(csMirrX);
	if (dWidthOther > 0)
		bc.transformBy(csStdInner);			
	bm0.addTool(bc);	
		//bc.cuttingBody().vis(1);	




#End
#BeginThumbnail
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
IH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__]D`
`



#End
