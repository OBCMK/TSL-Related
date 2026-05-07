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

//	
	String sArShoulderType[]={T("Forward"),T("Centered"),T("Backward")};
	int nArShoulderType[]={_kForward, _kCentered, _kBackward};
	PropString sShoulderType(1,sArShoulderType, T("|Shoulder type|"));
	int nShoulderType = nArShoulderType[sArShoulderType.find(sShoulderType,0)];
	Vector3d vecOffset(0,0,0);
	
	String sArType[]={T("Bottom closed"),T("Standard"),T("Top Closed")};
	PropString sType(4,sArType,T("Type"),1);
	int nType = sArType.find(sType);

	PropDouble dWidthInterior(0,U(100), T("Width Interior"));
	PropDouble dDepthTop(1,U(30), T("Depth Top"));
	PropDouble dDepthBottom(2,U(40), T("Depth Bottom"));
	PropDouble dWidthSide(3, U(120), T("Width Side"));
	PropDouble dDepthHouse(4,U(20), T("Depth House"));
	
	PropDouble dStartHeight(5,U(0), T("Start at Height"));
	PropDouble dEndHeight(6,U(0), T("End at Height") + " " + T("(0 = full height)"));	

	String sArNY[] = {T("No"), T("Yes")};
	PropString sFirstLog(2, sArNY, T("No bottom mill first log"));
	PropString sLastLog(3, sArNY, T("No top mill last log"));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		String sMsg = T("Select Element(s)")  + ", 2 " + T("more to select");
		while (_Element.length() < 2){
			PrEntity ssE(sMsg , ElementLog());
			if(ssE.go()==_kOk){
				_Element.append(ssE.elementSet());
				sMsg =  T("Select Element(s)") + ", " + (2 - _Element.length()) + " " + T("more to select");
			}
			else
				break;
		}

		if (_Element.length() >= 2){
			if(_Element[0].coordSys().vecX().isParallelTo(_Element[1].coordSys().vecX())){
				reportMessage("\n" + T("Invalid Selection of Elements"));
				eraseInstance();
			}
		}
		else
			eraseInstance();			

		showDialog();



	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards

	if (_Element.length() < 2)
	 return;
	
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
	}
	
	
	_Pt0 = Line(ptOrg[0] - vz[0] * 0.5 * dElW[0], 
	vx[0]).intersect(Plane(ptOrg[1], vz[1]),-0.5 * dElW[1]);
	



// draw plan shape
	double dMyWidth = dWidthInterior;

	Vector3d vxTrans(0.5 * vx[0] * (dWidthSide - dWidthInterior));
	if (nShoulderType == 0){
		dMyWidth = dWidthSide ;
		vxTrans = 2 * vxTrans;
	}
	Point3d ptPlan[0];
	ptPlan.append(_Pt0 + vz[0] * (0.5 * dElW[0] - dDepthHouse) - vx[0] * 0.5 * dMyWidth + vxTrans);
	ptPlan.append(ptPlan[0] - (1 + nShoulderType) * vxTrans);
	ptPlan.append(ptPlan[1] + vz[0] * dDepthHouse);
	ptPlan.append(ptPlan[2] + vx[0] * dMyWidth );
	ptPlan.append(ptPlan[3] - vz[0] * dDepthHouse); 
	ptPlan.append(ptPlan[4] - (1 - nShoulderType) * vxTrans); 
	ptPlan.append(ptPlan[5] - vz[0] * (dElW[0] - 2 * dDepthHouse)); 
	ptPlan.append(ptPlan[6] + (1  + nShoulderType) * vxTrans);	
	ptPlan.append(ptPlan[7] - vz[0] * dDepthHouse);	
	ptPlan.append(ptPlan[8] - vx[0] * dMyWidth );	
	ptPlan.append(ptPlan[9] + vz[0] * dDepthHouse);	
	ptPlan.append(ptPlan[10] - (nShoulderType-1) * vxTrans);
	
	PLine plPlan(vy[0]);		 	 			
	for (int i = 0; i < ptPlan.length(); i++){
		ptPlan[i].vis(i);
		plPlan.addVertex(ptPlan[i]);
	}
	plPlan.close();

	
// draw symbol
	Display dpPlan(nColor);
	//PLine plCirc;
	//plCirc.createCircle(_Pt0, _ZW, 0.25 * dElW[0]);
	dpPlan.draw(plPlan);	
	/*
	plPlan.addVertex(_Pt0); 
	plPlan.addVertex(_Pt0 + vz[0] * 0.5 * el[0].zone(0).dH() + vx[0] * 0.5 * dWidthSide); 
plPlan.vis(1);*/

// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);
	
	


	
// collect beams on intersection
	//Point3d ptC[] = el[0].plOutlineWall().intersectPoints(ptOrg[1], vx[1]);
	//ptC.append(el[0].plOutlineWall().intersectPoints(ptOrg[1] - vz[1] * dElW[1], -vx[1]));
	//PLine plC(vy[0]);
	//for (int i = 0; i < ptC.length(); i++)
	//	plC.addVertex(ptC[i]);
	
	double dBodyLength = dEndHeight - dStartHeight;
	if (dEndHeight == 0 || dBodyLength <=0)
		dBodyLength  = U(30000);
	Body bdC(plPlan, vy[0]* dBodyLength, 0);
	bdC.transformBy(vy[0] * dStartHeight);
	bdC.vis(6);
	
	Beam bm0[0], bm1[0];
	for (int i = 0; i < bmAll0.length(); i++){
		if (bdC.hasIntersection(bmAll0[i].envelopeBody())){
			bm0.append(bmAll0[i]);
		}		
	}
	for (int i = 0; i < bmAll1.length(); i++){
		if (bdC.hasIntersection(bmAll1[i].envelopeBody())){
			bm1.append(bmAll1[i]);			
		}		
	}
	
// find bottom and top beam
	int b1IsBottom = TRUE;
	int b1IsTop = TRUE;
	if (bm0.length() > 0 && bm1.length() > 0){
		if (vy[0].dotProduct(bm0[0].ptCen() - bm1[0].ptCen()) < 0)
			b1IsBottom = FALSE;
		if (vy[0].dotProduct(bm0[bm0.length() -1].ptCen() - bm1[bm1.length() -1].ptCen()) > 0)
			b1IsTop = FALSE;	
	}
	
		
	if (_bOnDebug){
		for (int i = 0; i < bm0.length(); i++)	
			bm0[i].realBody().vis(1);
		for (int i = 0; i < bm1.length(); i++)	
			bm1[i].realBody().vis(2);	
	}

// on construction
	if (_bOnElementConstructed || _bOnInsert){

// declare tsl props
	TslInst tsl;
	String sScriptName = "hsbLog StandardNotch"; // name of the script
	Vector3d vecUcsX = vx[0];
	Vector3d vecUcsY = vy[0];
	Vector3d vecUcsZ = vz[0];
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	lstPropInt.append(nColor);//					0	color
	
	lstPropDouble.append(dWidthInterior);//	0	Width Interior
	lstPropDouble.append(dDepthTop);//			1	Depth Top
	lstPropDouble.append(dDepthBottom);//		2	Depth Bottom	
	lstPropDouble.append(dWidthSide);//			3	Depth Bottom					
	lstPropDouble.append(dDepthHouse);//		4	Width Side

	lstPropString.append(sDimStyle);//			0	Dimstyle	
	lstPropString.append(sShoulderType);//		1	Shoulder type		
	lstPropString.append(sType);//				2	Type	

	
//collect centerpoints of each beam		
	for (int i = 0; i < bm0.length(); i++)	{
		// set bottom milling depth			
		if (b1IsBottom == FALSE && i == 0)
			lstPropDouble[2] = 0;
		else
			lstPropDouble[2] = dDepthBottom;	
		// set top milling depth	
		if (b1IsTop == FALSE && i == bm0.length()-1)
			lstPropDouble[1] = 0;
		else
			lstPropDouble[1] = dDepthTop;					
			
			
		Point3d ptX = _Pt0;
		ptX.setZ(bm0[i].ptCen().Z());
		lstBeams.setLength(0);
		lstPoints.setLength(0);
		lstBeams.append(bm0[i]);
		lstPoints.append(ptX);
		
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString ); 
	}



lstPropInt[0] = 1;
	for (int i = 0; i < bm1.length(); i++)	{
		// set bottom milling depth			
		if (b1IsBottom == TRUE && i == 0)
			lstPropDouble[2] = 0;
		else
			lstPropDouble[2] = dDepthBottom;	
		// set top milling depth	
		if (b1IsTop == TRUE && i == bm1.length()-1)
			lstPropDouble[1] = 0;
		else
			lstPropDouble[1] = dDepthTop;	
		
		
		
		Point3d ptX = _Pt0;
		ptX.setZ(bm1[i].ptCen().Z());
		lstBeams.setLength(0);
		lstPoints.setLength(0);
		lstBeams.append(bm1[i]);
		lstPoints.append(ptX);		
		
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString ); 		
		
	}
	
	
		
	}	

	vx[0].vis(_Pt0,1);




#End
#BeginThumbnail

#End
