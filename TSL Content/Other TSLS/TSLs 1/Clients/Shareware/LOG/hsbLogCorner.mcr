#Version 7
#BeginDescription
DE   erzeugt eine Blockverkämmung, benötigt TSL 'hsbLog StandardNotch'
EN   creates standard log notches on two log elements, requires TSL 'hsbLog StandardNotch'
Version 1.1   th@hhsbCAD.de   29.02.2008
DE   - bugFix Endhöhe
EN   - bugFix endheight




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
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
	Body bdC(plPlan, vy[0]* dBodyLength, 1);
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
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
8>LA][^V2=O]VRY@KC]1@R?EY.R4&!``[
`


#End
