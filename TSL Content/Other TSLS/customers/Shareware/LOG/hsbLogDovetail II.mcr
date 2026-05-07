#Version 8
#BeginDescription
/// Vesrion 2.1    30.06.2009  th@hsbCAD.de
/// supports walls with different base height and elevation







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 1
#KeyWords log;element;dove;mitre
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Schwalbenschwanzverbindung zwischen zwei Blockwänden
/// optionale Ausfräsung an der Wandverschneidung
/// </summary>

/// <summary Lang=en>
/// This tsl creates a dovetail connection between two log walls
/// optional milling at intersection
/// </summary>

/// History
/// Vesrion 2.1    30.06.2009  th@hsbCAD.de
/// supports walls with different base height and elevation
/// Vesrion 2.0    28.03.2008  th@hsbCAD.de   bugfix dove type bottom last log
/// Version 1.9   19.02.2008   th@hsbCAD.de:  new option 'dove type' allows single and
///                    double dovetail ends
/// Version 1.8   30.04.2007   th@hsbCAD.de:  bugFix element baseline offset
/// Version 1.7   26.03.2007   th@hsbCAD.de:  bugFix last female log
///    - new option 'swap direction' accessible by the context menu
/// Version 1.6   13.04.2006   th@hsbCAD.de:  bugFix beam through opening
/// Version 1.5   29.03.2006   th@hsbCAD.de:  bugFix CNC data
/// Version 1.4   29.03.2006   th@hsbCAD.de:  bugFix
/// Version 1.3   28.03.2006   th@hsbCAD.de:  new options
/// Version 1.2   24.02.2006   kr@hsb-cad.com: bugfix: only stretch on element constructed
/// Version 1.1   31.08.2005   th@hsbCAD.de: bugFixes
/// Version 1.0   09.08.2005   th@hsbCAD.de

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	//setExecutionLoops(2);
	String sArNY[] = {T("|No|"),T("|Yes|")};

	PropDouble dXWidth(0, U(50), T("|Dove Width|"));
	PropDouble dYOff(1, U(20), T("|Dove Offset|"));
	PropDouble dZDepth(2, U(25), T("|Dove Depth|"));
	PropDouble dZGap(10, U(2), T("|Dove Gap|"));
	PropDouble dMidOffset(3, U(0), T("|Mid Offset|"));

	//PropDouble dAlfa(4, U(3), T("Angle"));

	
	PropDouble dStartHeight(4,U(0), T("|Start at Height|"));
	PropDouble dEndHeight(5,U(0), T("|End at Height (0 = full height)|"));	

	PropDouble dWidthInside(6, U(20), T("|Width Inside|"));
	PropDouble dDepthInside(7, U(7), T("|Depth Inside|"));	
	PropDouble dWidthOutside(8, U(25), T("|Width Outside|"));		
	PropDouble dDepthOutside(9, U(25), T("|Depth Outside|"));
	dWidthInside.setDescription(T("|Defines the milling width on the inner edge of the connection. (0 = None)|"));
	dDepthInside.setDescription(T("|Defines the milling depth on the inner edge of the connection. (0 = None)|"));
	dWidthOutside.setDescription(T("|Defines the milling width on the outer edge of the connection. (0 = None)|"));
	dDepthOutside.setDescription(T("|Defines the milling depth on the outer edge of the connection. (0 = None)|"));

	String sArDoveType[] = {T("|Bottom|"),T("|Both|"),T("|Top|")};
	PropString sDoveType(1,sArDoveType,T("|Dovetail Type|"));			
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,171,T("|Color|"));

// bOnInsert
	if(_bOnInsert){
		String sMsg = T("|Select Element(s)|")  + ", 2 " + T("|more to select|");
		while (_Element.length() < 2){
			PrEntity ssE(sMsg , ElementLog());
			if(ssE.go()==_kOk){
				_Element.append(ssE.elementSet());
				sMsg =  T("|Select Element(s)|") + ", " + (2 - _Element.length()) + " " + T("|more to select|");
			}
		}
		showDialog();
		return;
	}

// add triggers
	String sTrigger[] = {T("|Swap direction|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		_Element.swap(0,1);
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// find out if we can stretch the beams by updating tools
	int nStretchBeam = _kStretchOnInsert;
	if (_bOnElementConstructed) {
		nStretchBeam = _kStretchOnToolChange;
	}

	int nDoveType = sArDoveType.find(sDoveType);

// declare standards
	if (_Element.length() < 2)
	 return;
	
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);

	PLine plOL[0];
	for (int i = 0; i < el.length(); i++){
		PLine pl = el[i].plOutlineWall();
		pl.projectPointsToPlane(Plane(el[0].ptOrg(),el[0].vecY()), el[0].vecY());
		plOL.append(pl);
		pl.vis(1);
	}
	
// define connection
	Point3d pt0[0];
	pt0.append(plOL[0].vertexPoints(TRUE));
	Point3d pt1[0];
	pt1.append(plOL[1].vertexPoints(TRUE));
	
// get common points of el0 on el1
	Point3d ptCom0[0];
	for(int i = 0; i < pt0.length(); i++)
	{
		Point3d ptTest = plOL[1].closestPointTo(pt0[i]);
		if(plOL[1].isOn(pt0[i]) ||
			Vector3d(ptTest-pt0[i]).length()<dEps) ptCom0.append(pt0[i]);
	}
	int nNum0 = ptCom0.length();

// get common points of el1 on el0
	Point3d ptCom1[0];
	for(int i = 0; i < pt1.length(); i++)
	{
		Point3d ptTest = plOL[0].closestPointTo(pt1[i]);		
		if(plOL[0].isOn(pt1[i]) ||
			Vector3d(ptTest-pt1[i]).length()<dEps) ptCom1.append(pt1[i]);
	}
	int nNum1 = ptCom1.length();
	
// flag mitre walls
	int bIsMitre = FALSE;

// determine valid connection
	if (nNum0 == 2 && nNum1 == 2)
	{
		bIsMitre = TRUE;
		_Pt0.setToAverage(ptCom1);
	}
	else if (nNum0 == 2 || nNum1 == 2)
	{	
		if (nNum1 == 2){
			_Pt0.setToAverage(ptCom1);
			el.swap(0,1);
			plOL.swap(0,1);
		}
		else{
			_Pt0.setToAverage(ptCom0);
		}
	}
	else{
		reportMessage("\n" + T("|Invalid Selection of Elements|"));
		eraseInstance();
	}

	_Pt0.vis(3);
	plOL[0].vis(0);

// declare standards from swapped elements
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		ptOrg[i].vis(i);
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
	}

// assigning
	assignToElementGroup(el[0], TRUE,0,'Z');

// midpoint of elements	
	Point3d ptMid;
	ptMid.setToAverage(plOL[0].vertexPoints(TRUE));
	ptMid = ptMid - vz[0] * vz[0].dotProduct(ptMid - _Pt0);	

	Point3d ptMid1;
	ptMid1.setToAverage(plOL[1].vertexPoints(TRUE));
	ptMid1 = ptMid1 - vz[1] * vz[1].dotProduct(ptMid1 - _Pt0);	
	
	
// vectors pointing towards connection
	Vector3d vT[0];
	vT.append(_Pt0 - ptMid);
	vT[0].normalize();

	vT.append(_Pt0 - ptMid1);
	vT[1].normalize();
	vT[0].vis(ptMid, 0);
	vT[1].vis(ptMid1, 1);
			
// vectors of connection
	Vector3d vxC, vyC, vzC;
	dWidthInside.setReadOnly(FALSE);	
	dDepthInside.setReadOnly(FALSE);	
	dWidthOutside.setReadOnly(FALSE);	
	dDepthOutside.setReadOnly(FALSE);	
	
	if (vx[0].isParallelTo(vx[1]))
	{
		vxC = vx[0];
		vyC = vy[0];
		vzC = vz[0];
		dWidthInside.setReadOnly(TRUE);	
		dDepthInside.setReadOnly(TRUE);	
		dWidthOutside.setReadOnly(TRUE);	
		dDepthOutside.setReadOnly(TRUE);					
	}
	else if (bIsMitre)
	{
		vzC = vT[0] + vT[1];
		vzC.normalize();
		vyC = vy[0];
		vxC = vyC.crossProduct(vzC);				
	}
	else if (!vT[0].isPerpendicularTo(vT[1]))
	{
		vxC = vz[1];
		if (vT[0].dotProduct(vz[1])<0)
			vxC = -vz[1];
		vxC.normalize();
		vyC = vy[1];
		vzC = vxC.crossProduct(vyC);
	}	
	else
	{
		vxC = _Pt0 - ptMid;
		vxC.normalize();
		vyC = vy[1];
		vzC = vxC.crossProduct(vyC);
	}
	vxC.vis(_Pt0,1);
	vyC.vis(_Pt0,3);
	vzC.vis(_Pt0,150);	



// cuttingvectors
	Vector3d vCut;
	vCut = vxC;
	if (vT[0].dotProduct(vxC)<0)
		vCut *= -1;
		
// display
	Display dp(nColor);
	PLine pl(vy[0]);
	vx[1].vis(_Pt0,1);
	pl.addVertex(_Pt0 - vzC * (0.5 * dElW[0] - dMidOffset));
	pl.addVertex(_Pt0 - vzC  * (0.5 * dXWidth - dMidOffset));
	pl.addVertex(_Pt0 - vzC  * (0.7 * dXWidth - dMidOffset) + vCut * dZDepth);
	pl.addVertex(_Pt0 + vzC  * (0.7 * dXWidth + dMidOffset) + vCut * dZDepth);
	pl.addVertex(_Pt0 + vzC  * (0.5 * dXWidth + dMidOffset));	
	pl.addVertex(_Pt0 + vzC  * (0.5 * dElW[0] + dMidOffset));	
	dp.draw(pl);
		
// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);


// avoid double collected beams
	Beam bmTmp[0],bmTmp2[0];
	bmTmp = bmAll0;
	for (int i = 0; i < bmTmp.length(); i++)
		if (bmTmp2.find(bmTmp[i])<0)
			bmTmp2.append(bmTmp[i]);	
	bmAll0 = bmTmp2;

	Body bdMitre(_Pt0, vy[0], vx[0], vz[0], U(20000), U(100), U(100), 0,0,0);
	bmAll0 = bdMitre.filterGenBeamsIntersect(bmAll0);
	bmAll1 = bdMitre.filterGenBeamsIntersect(bmAll1);	
	
// collect beams on intersection el0
	double dBodyLength = dEndHeight - dStartHeight;
	if (dEndHeight == 0 || dBodyLength <=0)
		dBodyLength  = U(30000);
	Body bdC(_Pt0 + vy[0] * dStartHeight, vxC, vzC, vyC,U(50), dElW[0], dBodyLength, 0,0,1);
	//bdC.vis(1);
	
	Beam bm0[0], bm1[0];
	for (int i = 0; i < bmAll0.length(); i++){
		if (bdC.hasIntersection(bmAll0[i].envelopeBody()) && bm0.find(bmAll0[i])<0){
			bm0.append(bmAll0[i]);
		}		
	}


// collect beams on intersection el1	
	double dZMin, dZMax;
	for (int i = 0; i < bm0.length(); i++){
		if (i==0)
			dZMin = bm0[i].ptCen().Z() - 0.5 * bm0[i].dD(vy[0]);
		else if (i==bm0.length()-1)
			dZMax = bm0[i].ptCen().Z() + 0.5 * bm0[i].dD(vy[0]);
	}	
	double dBodyLength2 = dZMax-dZMin;
	if (dBodyLength2 <=0)
		dBodyLength2  = U(30000);
			
	Body bdC2(_Pt0 + vy[0] * dStartHeight, vxC, vzC, vyC,U(50), dElW[0], dBodyLength2 , 0,0,1);
	//Body bdC2(_Pt0 + vy[0] * dZMin, vxC, vzC, vyC,U(10), dElW[0], dBodyLength2 , 0,0,1); // 30.04.2007  th
	bdC2.vis(2);

	for (int i = 0; i < bmAll1.length(); i++){
		if (bdC2.hasIntersection(bmAll1[i].envelopeBody()) && bm1.find(bmAll1[i])<0)
			bm1.append(bmAll1[i]);	
	}

// find out if we can stretch the beams by updating tools
	int nStretchBeamNoDove = _kStretchOnInsert;
	if (_bOnElementConstructed || 
		_kNameLastChangedProp == T("|Start at Height|") || 
		_kNameLastChangedProp == T("|End at Height (0 = full height)|"))
	{
		nStretchBeamNoDove = _kStretchOnToolChange;
		
	}
	//if (_bOnDebug) reportNotice("\nnoDoves will be stretched with " + nStretchBeamNoDove);
	
// apply cut for all intersecting el0 beams which don't get a dove
	for (int i = 0; i < bmAll0.length(); i++)
		if (!bdC.hasIntersection(bmAll0[i].envelopeBody()) ||
			!bdC2.hasIntersection(bmAll0[i].envelopeBody()) )
			{
			//bmAll0[i].setColor(1);	
			bmAll0[i].addTool(Cut(_Pt0, vCut),nStretchBeamNoDove );
	}
	
// vis what we found
	//if (_bOnDebug){
	//	for (int i = 0; i < bm0.length(); i++)	
	//		bm0[i].realBody().vis(32);
	//	for (int i = 0; i < bm1.length(); i++)	
	//		bm1[i].realBody().vis(34);
	//}


//collect centerpoints of each beam
	for (int i = 0; i < bm0.length(); i++)	{
		//bm0[i].envelopeBody().vis(i);
		Point3d ptC, ptDv0, ptDv1;
		ptC=_Pt0;
		ptC.setZ(bm0[i].ptCen().Z());
		ptDv0 = ptC - vyC * 0.5 * bm0[i].dD(vyC);
		ptDv1 = ptC + vyC * 0.5 * bm0[i].dD(vyC);
		//	stretch
		bm0[i].addTool(Cut(ptC + vCut * (dZDepth-dZGap), vCut), nStretchBeam);	
		// Dovetail
		//ptDv0.vis(1);
		Dove dv0(ptDv1, vzC, vyC, vCut, dXWidth, bm0[i].dD(vyC) - dYOff, dZDepth, 0,_kMaleEnd);
		dv0.transformBy(vzC * dMidOffset);
		if (nDoveType < 2)
		{
			//bm0[i].setColor(4);		
			bm0[i].addTool(dv0);
		}
		//ptDv1.vis(2);	
		Dove dv1(ptDv0, vzC, -vyC, vCut, dXWidth, bm0[i].dD(vyC) - dYOff, dZDepth, 0,_kMaleEnd);
		dv1.transformBy(vzC * dMidOffset);	
		if (nDoveType > 0)	
		{
			//bm0[i].setColor(1);					
			bm0[i].addTool(dv1);
		}
		
		
		for (int j = 0; j < bm1.length(); j++)	{
			//if (bm0[i].envelopeBody().hasIntersection(bm1[j].envelopeBody())){
				bm1[j].ptCen().vis(j);
				double dDist0 = vy[1].dotProduct(ptDv0 - _Pt0);
				double dDist1 = vy[1].dotProduct(ptDv1 - _Pt0);
				double dDistU = vy[1].dotProduct((bm1[j].ptCen() - 0.5 * vy[1] * bm1[j].dD(vy[1])) - _Pt0);
				double dDistO = vy[1].dotProduct((bm1[j].ptCen() + 0.5 * vy[1] * bm1[j].dD(vy[1])) - _Pt0);
				// female dove for last log
				//if (j==bm1.length()-1 && i == bm0.length()-1){
				//	reportNotice("\nO:" + dDistO + " U:" + dDistU + " 1:" + dDist1);		
				//	ptDv0.vis(1);
				//	ptDv1.vis(2);
				//}	
				if (j==bm1.length()-1 && dDist1 > dDistU && dDist1 <= dDistO)
				{
					if (bIsMitre)		dv1.setEndType(_kFemaleEnd);
					else					dv1.setEndType(_kFemaleSide);
					//if (nDoveType > 0)// 28.03.2008 th
					//{

						bm1[j].addTool(dv1);
					//}
				}
				// female dove for first log if startheight > 0
				else if (j == 0 && dStartHeight > _Pt0.Z())
				{
					if (bIsMitre)	dv0.setEndType(_kFemaleEnd);
					else				dv0.setEndType(_kFemaleSide);
					if (nDoveType < 2)
					{
						//bm1[j].setColor(2);	
						bm1[j].addTool(dv0);
					}				
				}			
				else if (dDist0 > dDistU && dDist0 < dDistO){
					Point3d ptC2=_Pt0;
					ptC2.setZ(bm1[j].ptCen().Z());
					Point3d ptDv2 = ptC2 - vyC * 0.5 * bm1[j].dD(vyC);
					Dove dv2(ptDv2, vzC, -vyC, vCut, dXWidth, bm1[j].dD(vyC)*2, dZDepth, 0,_kFemaleSide);
					if (bIsMitre)	dv2.setEndType(_kFemaleEnd);
					dv2.transformBy(vzC * dMidOffset);
					bm1[j].addTool(dv2);			
					//bm1[j].envelopeBody().vis(2);
				}
			//}
		}

	}

// edge milling
//collect ref points for edge milling
	if (bIsMitre && vx[0].angleTo(vx[1]) != 180 && vx[0].angleTo(vx[1]) != 0)
	{
		Point3d ptIn, ptOut;
		ptCom0 = Line(_Pt0, vzC).orderPoints(ptCom0);
	
		
		double dBeamCutLength = dEndHeight-dStartHeight;
		if(dBeamCutLength <=0) dBeamCutLength = U(20000);

		if (dWidthInside > 0 && dDepthInside > 0)	
		{
			BeamCut bcEdgeMillInside(ptCom0[0] + vyC * dStartHeight, vyC, vxC, vzC, dBeamCutLength , dWidthInside, U(1000) , 1, 0, -1 );
			bcEdgeMillInside.transformBy(vzC * dDepthInside);
			bcEdgeMillInside.addMeToGenBeamsIntersect(bmAll0);
			bcEdgeMillInside.addMeToGenBeamsIntersect(bmAll1);					
		}
		if (dWidthOutside > 0 && dDepthOutside > 0)	
		{
			
			BeamCut bcEdgeMillOutside(ptCom0[1], vT[0], vy[0], vy[0].crossProduct(vT[0]), dWidthOutside * 2,  dBeamCutLength , dDepthOutside * 2 , 0, 1, 0 );
			for (int i = 0; i < bmAll0.length(); i++)
				bmAll0[i].addTool(bcEdgeMillOutside);
			//bcEdgeMillOutside.addMeToGenBeamsIntersect(bmAll0);
			bcEdgeMillOutside.cuttingBody().vis(1);
			bcEdgeMillOutside = BeamCut (ptCom0[1], vT[1], vy[1], vy[1].crossProduct(vT[1]), dWidthOutside * 2,  dBeamCutLength , dDepthOutside * 2 , 0, 1, 0 );
			//bcEdgeMillOutside.addMeToGenBeamsIntersect(bmAll1);
			for (int i = 0; i < bmAll1.length(); i++)
				bmAll1[i].addTool(bcEdgeMillOutside);
			//bcEdgeMillOutside.cuttingBody().vis(2);
			//bcEdgeMillOutside.addMeToGenBeamsIntersect(bmAll1);					
		}	
	}	














#End
#BeginThumbnail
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
-IA@0<(W_`,5291__V?AF
`

#End
