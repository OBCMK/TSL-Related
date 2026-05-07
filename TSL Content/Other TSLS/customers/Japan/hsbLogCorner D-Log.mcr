#Version 7
#BeginDescription
Version 1.4   10.10.2007   th@hsbCAD.de
   - performance enhanced
Version 1.3   29.08.2006   th@hsbCAD.de
   - D-Log/Standard-Log connection implemented
Version 1.2   29.08.2006   th@hsbCAD.de
   - property transfer to satellite corrected
Version 1.1   25.08.2006   th@hsbCAD.de
Version 1.0   24.08.2006   th@hsbCAD.de
   - inserts multiple connection tools to logs of two walls
   - requires following tsl's to be resident in the drawing
        *** hsbLog StandardNotch ***
        *** hsbLog-D ***





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("|No|"), T("|Yes|")};
	String sArLR[] = {T("|Left|"), T("|Right|")};

	String sArShoulderType[]={T("|Forward|"),T("|Backward|")};
	Vector3d vecOffset(0,0,0);
	
	String sArType[]={T("|Bottom closed|"),T("|Standard|"),T("|Top Closed|")};
	PropString sType(4,sArType,T("|Type|"),1);
	int nType = sArType.find(sType);

	PropString sDLogWalls(5,"D",T("|D-log walls code|") + " " + T("|(seperate by ';')|"),1);

	PropDouble dWidthInterior(0,U(93), T("|Width Interior|"));
	PropDouble dDepthTop(1,U(60), T("|Depth Top|"));
	PropDouble dDepthBottom(2,U(60), T("|Depth Bottom|"));
	PropDouble dWidthSide(3, U(106), T("|Width Side|"));
	PropDouble dDepthHouse(4,U(13), T("|Depth House|"));

	PropString sDOnIcon(6, sArNY,T("|Profile on icon side|"),1);
	PropDouble dA(7,U(13), "A");// + T("|Width D-Log House|"));	
	PropDouble dB(8,U(13), "B");// " + T("|Depth D-Log house|"));		
	PropDouble dC(9,U(13), "C");//"   " + "(C) " + T("|Depth inner house|"));
	PropDouble dD(10,U(0), "D");//"   " + "(D) " +  T("|Width mitre extension|"));	
	PropDouble dE(11,U(80),"E");//lognotch width
		
	PropDouble dStartHeight(5,U(0), T("|Start at Height|"));
	PropDouble dEndHeight(6,U(0), T("|End at Height|") + " " + T("|(0 = full height)|"));	

	PropString sFirstLog(2, sArNY, T("|No bottom mill first log|"));
	PropString sLastLog(3, sArNY, T("|No top mill last log|"));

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
			else
				break;
		}

		if (_Element.length() >= 2){
			if(_Element[0].coordSys().vecX().isParallelTo(_Element[1].coordSys().vecX())){
				reportMessage("|\n" + T("|Invalid Selection of Elements|"));
				eraseInstance();
			}
		}
		else
			eraseInstance();			

		showDialog();
	}

// restrict color index
	if (nColor > 255 | nColor < -1) nColor.set(171);

// varias
	String sDLogs = sDLogWalls;
	sDLogs.makeUpper();

// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	int bIsDLog[0];
	PLine plOL[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
		if (sDLogs.find(el[i].code(),0) > -1)
			bIsDLog.append(TRUE);
		else
			bIsDLog.append(FALSE);
		plOL.append(el[i].plOutlineWall());			
	}
		
	_Pt0 = Line(ptOrg[0] - vz[0] * 0.5 * dElW[0], 
	vx[0]).intersect(Plane(ptOrg[1], vz[1]),-0.5 * dElW[1]);

// ints
	int bHasDLog;
	if (bIsDLog.find(TRUE,0) > -1)
		bHasDLog = TRUE;
	
// break on notperp elements
	if (bHasDLog && !vx[0].isPerpendicularTo(vx[1]))	
	{
		reportNotice("\n" + scriptName() + "\n" + T("|Not perpendicular connections are not supported.|") + " " + T("|Tool will be deleted.|"));
		eraseInstance();
		return;	
	}	

// connecting vectors
	Vector3d vxC[0];
	int bIsRight[0];
	for(int i = 0; i < plOL.length(); i++)
	{
		Point3d pt[] = plOL[i].vertexPoints(TRUE);
		Point3d pt1;
		pt1.setToAverage(pt);
		pt1.vis(i);
		
		Vector3d vxx = _Pt0 - (pt1 - vz[i] * vz[i].dotProduct(_Pt0 - pt1));
		vxx.normalize();
		vxC.append(vxx);
		vxx.vis(_Pt0,i);
		double dGG = vx[i].dotProduct(vxx);
		if (vx[i].dotProduct(vxx) > 0)
			bIsRight.append(TRUE);
		else
			bIsRight.append(FALSE);		
	}

// shoulder type
	int nShoulderType;
	int nArShoulderType[] = {1,-1};// forward/backward
	// set shoulder to backwards if dlog/standard connection
	// element 0 is a dlog left connected
	if (!bIsRight[0] && bIsDLog[0] && !bIsDLog[1]) 
		nArShoulderType.swap(0,1);
	// element 1 is a dlog left connected		
	if (!bIsRight[1] && bIsDLog[1] && !bIsDLog[0]) 
		nArShoulderType.swap(0,1);
	nShoulderType = nArShoulderType[0];

// mirror d-log pline if connection backwards
	CoordSys csMirrX,csMirrZ,csRot;


// draw plan shape
	double dMyWidth = dWidthInterior;
	Point3d ptPlan[0];
	PLine plPlan2;
	double dRef2Center[2];
	if (!bHasDLog)// no dlog connection
	{
		Vector3d vxTrans(0.5 * vx[0] * (dWidthSide - dWidthInterior));
		if (nShoulderType == 0){
			dMyWidth = dWidthSide ;
			vxTrans = 2 * vxTrans;
		}

		ptPlan.append(_Pt0 + vz[0] * (0.5 * dElW[0] - dDepthHouse) - vx[0] * 0.5 * dMyWidth + vxTrans);
		ptPlan.append(ptPlan[0] - (1 + nShoulderType) * vxTrans);// (1 + nShoulderType) * vxTrans
		ptPlan.append(ptPlan[1] + vz[0] * dDepthHouse);
		ptPlan.append(ptPlan[2] + vx[0] * dMyWidth );
		ptPlan.append(ptPlan[3] - vz[0] * dDepthHouse); 
		ptPlan.append(ptPlan[4] - (1 - nShoulderType) * vxTrans);//(1 - nShoulderType) * vxTrans 
		ptPlan.append(ptPlan[5] - vz[0] * (dElW[0] - 2 * dDepthHouse)); 
		ptPlan.append(ptPlan[6] + (1  + nShoulderType) * vxTrans);	//(1  + nShoulderType) * vxTrans);	
		ptPlan.append(ptPlan[7] - vz[0] * dDepthHouse);	
		ptPlan.append(ptPlan[8] - vx[0] * dMyWidth );	
		ptPlan.append(ptPlan[9] + vz[0] * dDepthHouse);	
		ptPlan.append(ptPlan[10] - (nShoulderType-1) * vxTrans);//(nShoulderType-1) * vxTrans
	}
	else// dlog connection
	{
		//index of referenced elements
		int x = 0,y=1;
		if (!bIsDLog[0]){
			x = 1;
			y=0;	
		}
		
		double dHalfAngle = 45;	
		Line ln(_Pt0,vx[x]);	
		double dPnOffset = 0.5 * dElW[x];

	// set transformation matrix
		csMirrX.setToMirroring(Plane(_Pt0, vz[x]));	
		csMirrZ.setToMirroring(Plane(_Pt0, vx[x]));	
		csRot.setToRotation(dHalfAngle, vy[x], _Pt0);	

	// Line and Plane
		ln.transformBy(csRot);	
		Plane pn(_Pt0, vz[x]);

	// reference point
		Point3d ptRef = _Pt0 - (vz[x]+vx[x]) * 0.5 * dElW[x];
		ptRef.transformBy(vx[x] * (dA + 0.5 * dE) + vz[x] * (dC + 0.5 * dE));
		ptRef.vis(3);	
		dRef2Center[y] = vxC[y].dotProduct(_Pt0 - ptRef);		
				
	// collect shape points
		ptPlan.setLength(7);
		
		// set [2] different if d-log/standard connection
		ptPlan[2] = ptRef- vx[x] * (dA+ dD + 0.5 * dE) + vz[x]* (0.5 * dE);
		// store original...
		Point3d ptTmp = ptPlan[2];
		if (!bIsDLog[0] || !bIsDLog[1])	
			ptPlan[2]= plOL[y].closestPointTo(ptPlan[2]);
		///... to get offset
		dRef2Center[x] = vxC[x].dotProduct(ptPlan[2] - ptTmp);	
		
		ptPlan[1] = ptPlan[2] + vz[x]* (dB);
		ln.transformBy(ptPlan[1]-_Pt0);	
		ptPlan[0] = ln.intersect(pn, dPnOffset);	
		if (!bIsDLog[0] || !bIsDLog[1])	
			ptPlan[3] = ptPlan[2] + vx[x] * (dElW[y]-dA);
		else
			ptPlan[3] = ptPlan[2] + vx[x] * (dA + dD + dE);		
		ptPlan[4] = ptPlan[3] + vz[x] * dB;
		ptPlan[5] = ptPlan[4] + vx[x] * (dA + dD);	
		csRot.setToRotation(90, vy[x], ptPlan[0]);
		ln.transformBy(csRot);
		ln.transformBy(ptPlan[5]-ptPlan[0]);	
		ptPlan[6] =ln.intersect(pn, dPnOffset);		

	// opposite side
		Point3d ptPlan2[0];
		plPlan2.setNormal(vy[x]);
		ptPlan2.append(ptRef - vz[x] * (0.5 * dE + dC) + vx[x] * (0.5 * dE + dA));//-dDepthDLog
		ptPlan2.append(ptPlan2[ptPlan2.length()-1] + vz[x] * dC);
		ptPlan2.append(ptPlan2[ptPlan2.length()-1] - vx[x] * (dE+dA));	
		ptPlan2.append(ptPlan2[ptPlan2.length()-1] - vz[x] * dC);
		//dDepthInnerHouse
		for (int i = 0; i < ptPlan2.length(); i++){
			ptPlan2[i].vis(i);
			plPlan2.addVertex(ptPlan2[i]);	
		}	
		plPlan2.close();	
		plPlan2.transformBy(vx[x] * dRef2Center[x]);
		plPlan2.vis(3);
	}

	PLine plPlan(vy[0]);		 	 			
	for (int i = 0; i < ptPlan.length(); i++){
		ptPlan[i].vis(i);
		plPlan.addVertex(ptPlan[i]);
	}
	plPlan.close();

// transform
	if (nShoulderType == -1)
	{
		plPlan.transformBy(csMirrZ);	
		plPlan2.transformBy(csMirrZ);			
	}


// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);
	
// draw symbol
	Display dpPlan(nColor);
	if (bmAll0.length() < 1 || bmAll1.length()<1)
	{
		dpPlan.draw(plPlan);	
		//dpPlan.draw(plPlan2);	
	}

// collect beams on intersection
	double dBodyLength = dEndHeight - dStartHeight;
	if (dEndHeight == 0 | dBodyLength <=0)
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
			;//bm0[i].realBody().vis(1);
		for (int i = 0; i < bm1.length(); i++)	
			;//bm1[i].realBody().vis(2);	
	}

//double dInSOff = vx[0].dotProduct(_Pt0-ptPlan[2]);// - 0.5 * (dE+dA);//;

// on construction
	if ((_bOnElementConstructed || _bOnInsert) && (bm0.length() > 0 && bm1.length()>0)){// || _bOnDebug
		// th 10.10.2007: && (bm0.length() > 0 && bm1.length()>0) enhances performance
// declare tsl props
	TslInst tsl;
	String sScriptName = "hsbLog StandardNotch"; // name of the script
	String sScriptNameDLog = "hsbLog-D"; // name of the script
	Vector3d vecUcsX = vx[0];
	Vector3d vecUcsY = vy[0];
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	double lstPropDoubleDLog[0];
	String lstPropStringDLog[0];
			
	lstPropInt.append(20);//					0	color

	// standard	
	lstPropDouble.append(dWidthInterior);//	0	Width Interior
	lstPropDouble.append(dDepthTop);//			1	Depth Top
	lstPropDouble.append(dDepthBottom);//		2	Depth Bottom	
	lstPropDouble.append(dWidthSide);//			3	Depth side					
	lstPropDouble.append(dDepthHouse);//		4	Width Side

	lstPropString.append(sDimStyle);//			0	Dimstyle	
	lstPropString.append(sArShoulderType[0]);//	1	Shoulder type		
	lstPropString.append(sType);//				2	Type	



	// dlog
	lstPropDoubleDLog.append(dE);//	0	lognotch width
	lstPropDoubleDLog.append(dDepthTop);//			1	Depth Top
	lstPropDoubleDLog.append(dDepthBottom);//		2	Depth Bottom	
	lstPropDoubleDLog.append(dA);
	lstPropDoubleDLog.append(dB);					
	lstPropDoubleDLog.append(dC);
	lstPropDoubleDLog.append(dD);						
	lstPropDoubleDLog.append(0);			// width other element

	lstPropStringDLog.append(sDimStyle);//			0	Dimstyle	
	lstPropStringDLog.append(sArShoulderType[0]);//		1	Shoulder type		
	lstPropStringDLog.append(sType);//				2	Type	
	lstPropStringDLog.append(sDOnIcon);//			3	sDOnIcon		
	lstPropStringDLog.append(sArLR[0]);//			4	sAlignment, start with left			

		
// set scriptname element 0
	double lstDbl[0];
	String lstStr[0];	
	// set aligment regarding connection side
	if (bIsRight[0])
		lstPropStringDLog[4] = 	sArLR[0];// right connections align left
	else
	{
		lstPropStringDLog[4] = 	sArLR[1];//left connections align right		
	}
	
	// element 0 is dlog
	if (bIsDLog[0])
	{
		sScriptName = "hsbLog-D";
		if (!bIsDLog[1])
		{
			lstPropDoubleDLog[7] = dElW[1];
			if (!bIsRight[0])
			{
				lstPropStringDLog[1] = sArShoulderType[1];
				lstPropString[1] = sArShoulderType[1];				
			}
		}
		lstDbl = lstPropDoubleDLog;
		lstStr = lstPropStringDLog;			
	}

	// element 0 is not dlog
	else
	{
		// the other element is a left aligned dlog
		if (bIsDLog[1] && !bIsRight[1])
			lstPropString[1] = sArShoulderType[1];	
		
		sScriptName = "hsbLog StandardNotch";
		lstDbl = lstPropDouble;
		lstStr = lstPropString;
	}	
	
	// shoulder type is always forward for d-log/d-log
	if (bIsDLog[0] && bIsDLog[1]) 
		lstPropStringDLog[1] = sArShoulderType[0];//		1	Shoulder type	
	
	
		
//collect centerpoints of each beam, element 0			
	for (int i = 0; i < bm0.length(); i++)	{
		// set bottom milling depth			
		if (b1IsBottom == FALSE && i == 0)
		{
			lstPropDouble[2] = 0;
			lstPropDoubleDLog[2] = 0;
		}
		else
		{
			lstPropDouble[2] = dDepthBottom;	
			lstPropDoubleDLog[2] = dDepthBottom;
		}
		// set top milling depth	
		if (b1IsTop == FALSE && i == bm0.length()-1)
		{
			lstPropDouble[1] = 0;
			lstPropDoubleDLog[1] = 0;			
		}
		else
		{
			lstPropDouble[1] = dDepthTop;	
			lstPropDoubleDLog[1] = dDepthTop;								
		}	
	
		Point3d ptX = _Pt0;
		ptX.setZ(bm0[i].ptCen().Z());

		// offset standard connection if connected with d-log
		if (bIsDLog[1] && !bIsDLog[0])
			ptX.transformBy(-vxC[0] * dRef2Center[0]);
		
		lstBeams.setLength(0);
		lstPoints.setLength(0);
		lstBeams.append(bm0[i]);
		lstPoints.append(ptX);
		
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstDbl,lstStr); 
	}

// element 1
	lstDbl.setLength(0);
	lstStr.setLength(0);
	
	// shoulder type is always forward for d-log/d-log
	if (bIsDLog[0] && bIsDLog[1]) 
		lstPropStringDLog[1] = sArShoulderType[0];//		1	Shoulder type	
		
	// set aligment regarding connection side
	if (bIsRight[0])
		lstPropStringDLog[4] = 	sArLR[1];// left connections align left
	else
		lstPropStringDLog[4] = 	sArLR[0];//right connections align right			
	if (bIsDLog[1])
	{
		if (!bIsDLog[0])
		{
			lstPropDoubleDLog[7] = dElW[0];
			if (!bIsRight[1])// backward if dlog wall is left connected
			{
				lstPropStringDLog[1] = sArShoulderType[1];
				lstPropString[1] = sArShoulderType[1];				
			}	
		}	
		sScriptName = "hsbLog-D";				
		lstDbl = lstPropDoubleDLog;
		lstStr = lstPropStringDLog;		
	}
	else
	{
		sScriptName = "hsbLog StandardNotch";
		lstDbl = lstPropDouble;
		lstStr = lstPropString;
	}	
		
	lstPropInt[0] = 64;
	for (int i = 0; i < bm1.length(); i++)	{
		// set bottom milling depth	
		if (b1IsBottom == TRUE && i == 0)
		{
			lstPropDouble[2] = 0;
			lstPropDoubleDLog[2] = 0;
		}	
		else
		{
			lstPropDouble[2] = dDepthBottom;	
			lstPropDoubleDLog[2] = dDepthBottom;
		}	
		// set top milling depth	
		if (b1IsTop == TRUE && i == bm1.length()-1)
		{
			lstPropDouble[1] = 0;
			lstPropDoubleDLog[1] = 0;			
		}
		else
		{
			lstPropDouble[1] = dDepthTop;	
			lstPropDoubleDLog[1] = dDepthTop;								
		}	
		
		Point3d ptX = _Pt0;
		ptX.setZ(bm1[i].ptCen().Z());
		// offset standard connection if connected with d-log
		if (bIsDLog[0] && !bIsDLog[1])
			ptX.transformBy(- vxC[1] * dRef2Center[1]);
							
		lstBeams.setLength(0);
		lstPoints.setLength(0);
		lstBeams.append(bm1[i]);
		lstPoints.append(ptX);		
		
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstDbl,lstStr); 		
	}
	}	// end if _bOnElementConstructed | _bOnInsert){
	vx[0].vis(_Pt0,1);
/*
ElementLog elLog =  (ElementLog) el[1];
double dVisible=elLog.dVisibleHeight();
double dFirst=elLog.dFirstLog();
int nCC = elLog.bCutHalfLogBottom();
plOL[1].vis(2);*/






#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``@&!@<&!0@'!P<*"0@*#18.#0P,#1L3%!`6(!PB(1\<
M'QXC*#,K(R8P)AX?+#TM,#4V.3HY(BL_0SXX0S,X.3<!"0H*#0L-&@X.&C<D
M'R0W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W-S<W
M-S<W-S<W-__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`4<!D`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/3,TQ!F@`S0(7-`!F@!<T`&:`#-`PS0(Q=`<OX=TQFZFUB)
M_P"^!0!HYH`,T`&:`#-`"YH`,T`9NB;CI%N[_>ES*?\`@3%OZT`1W,\46NQ/
M-((HX+21F9VPN&9.>?3;^M`%6X\1!X6DT^`21*,M=W+>3;H/7<>6]MHP?44"
M.3UG4FNY[:,RS:E<"9&$?E^7!@G'$6<L.>K$CT:@9G6>GV,&C6!U61&;[/'M
ML[=`TARHQG`"J3ZMEB?NMGB@#<F^WS:?':S/'HVF$;%B)9Y91_=`^^2?^`D'
MLPH%<XRX,USJ:MI\]U*PN$`N;IE;!%RN""P(3DC.T$YZK@T#.RTSR].AGNC.
MNJ7+R;WO[A@D,?`&!(>O3^`=>RT`4?`LEQ<+HMK?6@B$$ADC+*5\W$&U6Q[#
M&<_WEQTH`]"TTM]NU<'H+I<?3R8O_KT"*7BI5>RM]R@X>0C/8_9Y:!C+%&TC
M3+2Z@4M8M`AFA4<QG:,R*/3^\/Q'.0P!N*ZNBNC!E89!!R"*`%S0`N:`%SB@
M!<T"#.*!BYH`R-:\3Z9H*JMU-NN'_P!7;Q#=(_I@=OJ:3:0TF]CB-2UO5];F
M$5T\EG`W*6%FV9I!_P!-'_A!]\#\:PE5O\)T1I)?$5A';V4)A>*#;'@&VC?;
M#$3T\UNKM[8)Y''>LMS;;02=I9#']H:12>(HQ&-[?]<XNB#_`&GR1_LTQ>I(
MV(#)',`&`#-:Q2\X_O3S'G'L??[U(8L$4^HJH0(ENHPK!,0J/]B,_?/^TW'<
M"HE-1+C!R-BVM8;?)B4ESPTKG<S?4G^72L7)O<Z(Q4=BQN"\=S4E;&7;D-=W
MTK\J9L#MT51_,&J>B1,>K+8&\9/RH/PJ2C.N7_XFT<>"JK`3@=3EA_A2G\)5
M/XQ223@*">RCH*YSJ`#:V<[W]>P^E("]9Z:\[;VZ'N>?_P!=3*5A/0VUCALX
M3C:JJ,ECT'^/\A6-W)DMG+V_B3Q5&H=)(;M`2,DI)GW.U4'X`U[_`-8MN>/]
M73V+4?CK6H"OVK25D'0D(8\GUX9R!5JNB'AVBS%\2(EV_:M+E0'@F-CC/H/,
M5,U2JQ(=&2+UM\0]#G(#/+&3U`"RX/I^[+<U?M(D>SD:<?BS0V^_J,<'R[C]
MH!AP/?>!BFI1>S$X26Z+]KJ5C>X^RWL$^1D>5*&X]>#5$EK-`!F@!<T`8^B.
M&T2R`&`L2ICZ<?TH$7Z`%H`*`"@`H`BN+J"S@:>YGC@A099Y&"J/J30!REAK
MDT?ANP%O&L$<=O&C7EZ"D>[:!\J9#/ST^Z#G@F@#$N;LW.N6GE+-J5X-T8:[
M0%58@,"L65"8"'[VTD=VQ0!)>>0ER)=8U"2ZN8WPMO;-N96_N[^%1L=D"O[M
M0`7<=X]C&+@Q:)IYE0I%&#YLK;AZ?.S=\_*?4&@#+TW6M.L[*#^S8H[:7:5-
MU<$&3/1O+!&%R1T4$]RG>@+$T4+7XENFD26'[LL\\@\KZ,Y+!N?X?G7_`&4-
M`%)]-BGEA\T1M(]ZL4;W(V(P\Z/(6(_,_!Y#G&#Q0!Z!:^$]*MBCF)GG3[L@
M;RRO^Z$P%Z]@*8'(:5&;>TT2>"ZN8F^T6P8B4L-KVV&/S9''7\*0'26EUJ#Z
MI?PZ1?M?8=&,TRIY62@!RR@$_=_A!]\4`%S+JE[HMI=7L]HZL)6*PPM&1^YD
M`ZNV>_I0!TFDG_B36/\`UP3_`-!%`%:Q'V*]GT[I$<SV_P#ND_,H_P!UC^`9
M10!I9H`6@`H`6@"O>W]KIMJUS>3I!"O5F/Z#U/L*-@.)U'QA?:I$3I6W3M.R
M`;^Y^])G_GFGOQCUSV(K*51+1&T:3>K,>"UCM5,^Z2`SGFYN/WEW<'T53TR!
M[GU`/-8.3EOJ="2CMH.S*RRVUE$;=!S+B7#].LLW.T^R[FZ<@4+1W8_0;;1Q
MP6Z2Q31+&G`O)(PJ*3VAC[D_WCDG(^]V).[V^0DK(<6E$C0V*2)-*`7+<W$H
M]78_ZI?_`!['0`BA."UF.S>D2Q!I+1[#<I%(%.Y85<^6I]2",LW^TWZ5+E2D
MMVODO\S:--QW1JH68X="N/<8K"<8QUC*_P!YLF^J'ABQPGY]J@8!@IVKR_<T
M`9NG<V@D():5WE`/8,Q8?H:J6Y,=BV2>@Y(_(5)1F2,&U:;G[L"98^A9_P#"
MHJ?"C2E\3^7ZDR*TAVH-JUCL=!LV.E@`/*,`=CQ^?I]*QE/HA-V+E[?6VFVQ
MEF<1QCY0,?,Q[``<_@.:F,'-Z&<I);G,W<]SJS`W(,-J#\ML#RWIO(_]!''K
MGMTI*'P[]_\`(%!RUE]W^9SYL]&F`F&H&$??5IX5&/H9%.*]&2J0=I(\^T'J
MG_7S)X-/D?`L=8BD4'<`LCXQ]$=0?QJ'*VZ*4>S_`*^\F^R:Y%M`F$JAN\BC
M(]\HQ_44KP[?U]X<LEU_K[B%_P"U"JK<:<DP!/6!6_'.]<?D:?N]&'O=?Z_$
MJI)!"4']D"!ADY@\V,@_\!0C\2U5OU)VZ?F,>72IM@D,^XJ2?-GCES[8D8L?
MRIVDA7CU+4'[E0UIJEW$H3DK!)&H'INB"@?@:?/-?\.+V<'_`,-_D7(=;U>!
M@EOXDA=]G*^>-P'8XDWG\35>UFB/8P?]?\.:<?B?Q7;IDI#."HP2@E_D8P<U
M2K_U_5Q/#?U_5ANE>,-2M+(H^EJZAI"OWUP=YR#M#^_`S6JJHP=%FHOC^W3/
MVFPFCPNX8=5SZ_ZS9C\:I5$2Z31=M_&^CW&=K3]`1LB,N?IY>[/UZ4^>(N21
M>'B;11N$FI00$$*1.WE'/I\V*::>Q+BUN3S:UIL$/FR7T`3.T8<$D^@`Y)]A
M3$9EYKUTT>^%$T^V)P+B]!WN?1(@02?]X@_[)H`Y?4+TW1ECLX9;N^8^2+J[
M&YHV;CY4&%B//?:W&=K4`.D6VM+A3?73WMW'^[6VMG+;#C&TN`,<?PHJDCLP
MH`9JD=^UA"]W)%I%E'(K1VEN`)9!GY]H').TM]>A0=:`+-@SR*$\/:<(D"[?
MM<A5F`]`W*(/9=^.Z"@"K?V=H+1KN:7^TG$T(EF=MMJH\U<AY&R7'8CYE'7:
MM`!81RW6C:3+<-_HD<I`:XC`MU.UP`L8^:0YQC/!XQZ4`;T/AZ&ZF\\V$9<_
M\O=]"KR?\`CQM3ZD9XY4T!<HQ^%-&<7'VBW+O%?H!(TA4\LA[$`=>U`7-P^$
M;5`5M=2U.T3=NV0W1`'YYXH`X/2]$ENM,TR$ZE=,+CR=L9*[1FR<@<KR.WT_
M.@#J[#4+V:XO6TBYCNY))$YDM\J@\M2`SJR@8SC`!/M0,FA=Y/!M@7`#[90=
MO3/ER4".ATD_\2:Q_P"N"?\`H(H`BUD^39&_!P]EF;/JH'SC\5S^.#VH`OYH
M`,T`+0!RVJ^-+>&=K'1XO[1OAP=A_=Q^[-W_``],9!J934=RXP<MCDF2[U6\
M:ZOG2_NX_P"-CBUML=0!_$?\.<'D\\IMG3&"CYDIN461)XI#<W#Y5+F5"P/M
M$@QN^HP,<DG%1;H7?J-9'^TLLHE>ZD',4<@,S+_TTD'"+_LK@>F[I3#821HH
MHRDXAF-O_P`N\9\NUM_]X]S[8)Z<#K2`L6T%SJ$JW+R-&HSMF:,*V#VC4_<'
MN<L?;@UG*:CHC6--O5FK;P16L/DVZ!$SDGU/J3U)]S6+;>K-TE%61(2%[TAC
M2"WWN%]*``'<./E0=_\`"@`R`AP=D8Y+&F&Q0TS]UH]DIX(@0'U)VBG+XF1'
MX46>O+\#LHI%E)+5[C79MHSF",`#M\S_`./6LJK2BC2EHW\OU.EM-/CM5#-R
MW;']/\:XI3;-FRMJFN1V++;0)Y]ZPRD*'`7W8_PCW/)YP#5PI7U>QFY:V6YB
M"-WN#<W4OVB[QC.,)&/11V_F>YZ5LVDK+8J$+:O<5FYVKRQJ34C-K8DL3I]N
M&88++`JL?^!*,U7-)=69NE3?0@N=)TNZW&>W)+``EI7;I[.2/TJE5G'9F<L/
M39'_`&):8<PW=U"6QPC*J@#L`@4_K5JO+JD0\,NC8XZ;>IN-OK+H"PPIC(P/
M3+%Z:K+K'^OP)=":VE_7XCC%K:L`)K.5"_/\;!>W7RQFG[6GV?\`7WB]E57;
M^ON(Q)JF%$VC(P8D,5;=@?2,/D^V:KGI])?U\[$6J+>/]?B4G.GAT-UH+V[D
M'YW18]J^N9-I'Y5HI-[2(]WK$2)M'ND589KT!E.%0RN@'K\N5I^\MP3@]OU(
M_L.F,S"'58%E91PRQJW'<_*&_6JYI=4+EAT99T[2]0^Q2/!?@[I7*X>3^^WJ
MY7!]EJ^9&7*^C+;Q:Y'YC!M_(*C>C?48\M?U8T>Z%I(I:A=2QDB_TZ&4R,$C
M1K8%I!Z`"1F;_OG\*I*^S)D[;E669O,$;6,NC1%C&WDM(LS*.A0!57\MWICF
MM%#N92J=D55;3+JZ=["W<M(4#23F*Z=SQW.]4]\;CU^4<5>Q&K$:2W0;H=1E
MFNIMZ[?*F0?[09@4)'/1?7[M%VPM%#A+JERL,0UBVAL48/%;6\P/.-NQ0JN>
M=S<<\#E13NR;(NV.HZO:0R1:/8ID#'VC:CLHSRH<D*![8..FT4<R0<EPM]9%
MN9;J[T\WZERLD[O((54=-Q"N7&?4D#L!1S!R$UGXH5\V5[")`LNV,3R+';1H
M>>(V93+@G&">F,4^=!R,Z";4]%GMK>:6:[N;Q+N#:\L#,L6)4SM"`HG&1GJ>
MF31SQ?4.22Z%BSU?1Y-'TFVDO+4D7CAHI6`)'S_PGZBG<FS1T,>D:-+&)+:T
MME4G(>W`3)^JXIB,34-+CMK;4)([BZ0B[B8'[0[?\\^S$B@#I#IUZF3'J\Y.
M<XEBC9?I\JJ?UH&<#HNEW9L?"\M]<H8KAXPL,`*846DFW<V<DX'.,#D]:!'3
M>$H?L]A=(J!8TN3"@`P"(U6+(_&,T`58G">#K'/K,/\`QR6@#HM)/_$FL?\`
MK@G_`*"*`+%Q"MS:RP,2%D0H<>A&*`*^ESO<:39SR9$DD*,V>N2H)H`IZSXF
MTW0E"W,I>Y;_`%=O$-TCGMQV_&DVD-)O8XG5-6U/6G$>H2/9VK\I86O,LH_V
MSZ?7`YYP>:PE4O\`"=$:2C\0P0QP1"TEC"(%W"PMCR1ZR.>WUP.WS5EOJ;;:
M#)6-Q;K([0Q62$!3_P`L5/8(O!E;T)XZ8!-/8"11Y2F9GDM8Y?E\UQNNK@]=
MH&.!UX`SUX6D`U68YL[2%HT_B@C?#9/>609VY]%RQ]3S2;2U92BWHC1M=*BA
M\I[HK+)'_JXU7;''_NKV^IR??M6$IMF\::B:#G)^;\A4&@W?Q@<G]!0`W(0]
MV<T`&`,&3D]E%`#B>1OZ]E%,"GJ<WEZ;=L.2L+GCM@&G'5HF6D6/BC6"-$3Y
MF4!<^F*6XTK%RVLWF.3P.Y/^>:ERL#=BQI\2PZGJ!`^[Y:9/LN>?^^NE<M=W
ML72W;*%]KDMVSPZ6X"`XDNR,J/\`=[,??H/?D41IJ.L_N-+N?P[=RA#"D",L
M>?F.7=B2[GU)/)JG)O<UC%)60X'(PAPH[TAB#A?E^5.['O\`2F`[S,=58?A2
M"XGG1]"V/K0%Q1Y;]"IH`-B]N/H:!V%VXZ,10*PF&'\0_*C0"1)IX\;'*X_N
ML12LF`R8_:1BY@BN.,?O8U?(_P"!"FO=V=B7&,MT0FVLVC:-K%8T8!2L+-$"
M![1D5:E-=?Z^9FZ--]#(AL-(,M[#%#,+OS3^[M0C2!>"`6=3M'/4D=.M=L)5
M'%,X)TZ<9-$D^DZHEP4BU,6<31^9ODF=RBJ1D=0HZC/'XUM&SW,9)K9D&GC5
M4NKHZ;<1A-Y$EW(58!-H88=DW-U[[AQU%:.:2,N238QDOX[>:]FCM]3MQ@R-
M&7"2#IC<YS+].4';%'/?38.1K7<KWD]W<B`:W8S00<D0)`VP8!(`.TJ3M4DA
MB1QVJE;H2V^HOVVQAMT:QT5]/A1?--RV$<KC.0S8S^3>U/F0K,J0'3;Q$EN9
M+FXD<[Y))MS0KMZ*SL&+#TZJ3TQ2;8TD316-K.Z1#4;<A%8;9D6WC()ZB--K
M''J<#N*ERL6HW->#0KU?)E;4#=M&I\MF?(4GH5#;P,=,\FLW.YHH6)YK36<Q
MR))&9(AE2^&);T^55!!'';]*2<2K2,^YGDF5H[[0H7FB,<CX1`"VX=,LQ(/(
MSBJ7DR7?JB"6YMDMHG^Q3Q*+LEEC:8`G<PVC"A2>V`<^U.PKCY_[-729+Z.:
M6VNHDE\M+B"/<7&1MW%3W&.&[^M)-W&TK&@)-6TRUN;&,(=.-PC;IR7D8?)D
MJP;CY@>"![>SIU[V3W%4P]KR6QZ[BNHY#B;1=FF>#%/&UD_])):!&?I_B@:5
M;26[6L]Q/-,]P%"G$8D593G`)ZR$``&HE-06I<(.;LBD?$<<.B6MC+;.K1;W
M+$^6#E7'_+0+_>'6I56)HZ,D;VC^,]*_L^T@<S!T@4'8HE'`P<>66STI^TCW
M(]E/HC2D\7Z'#"TLU]Y*JF\B6)T;'T(!_"J4HO9DN$ENCCT\7W=_I"IILD.F
MVG(\YSOD()X"(.1Z>I[5$JEM$:0I7U;*]O;)9Q^>NZVDF8AKF?\`>7,I/]U1
MGD_B?49K!MR>IT)**T)(BX8VUC"\<K-^^.X/+_P-SD+^;-CH!2]1^2&6T$4I
M=(XDNHPQ9AN(@!]68Y,K>YXX[&AAH2&Y!<7/FI/.XV17!4E3[11CEA[Y^K''
M"VT#?4EBTZ61O-GEDB9EP[;@9F'H6'"#V3\ZS=3HC:-)[LT[>&"T@6*UB6*,
M=`!63;>K-TDM$*6"C)/_`->D,/O#)X'I1L(527'RX51W-`"Y[)^+&F`@8("0
M>>[&D`S<2.X7U[F@"IJN?[$OU48'V>3/_?)JH_$B9_"S>M=.P`TG`[C_`#TK
M%S[#N6;F[M]/MC+-((HUXSW]@![^@Y-2HN3);2W.3>[GU2XOD<&VLS.-\)`\
MR7]VG!QT'J.^<'N#4TH-=_\`AS2E%RO?8G)5$`P%1>BCH*Q.NPQCE<O\J>G<
MT(>PAYP&!`[(.]/80K'C<W;@`=!]*8AQ,R_>@;'L<TAW&^>H^\K#ZK1J&@F^
MW8_P?E0`]4A;HV/H30`OE$=)32T`#'(O213^%/00F)AT52/8T!<"S#JA_"E8
M=P$@[@CZBBP7*MI:65[/?FYM8)MLXP9(PW_+-/6NN+DHJS_JYQ347-W7]61:
M&DZ<)EE^RQEE)*YY"GV!X'04^>6UR>2"=[$5SHL-S>"Y\^9#D$QC:T;$="58
M$9XZ]:J-1Q5A2IJ3N+=VNI75H]L;^`JPY+VQW9SD<A@/TJE52=[$.DVK7(;_
M`$^ZD\FZWB_NH'WK',VR,?*1PHXXSGGGCK356[UV$Z-EIJRG*FHWFI6\5PI#
M1J9<7!'E9Z?)&I(8`G/S'()'/K7/%*Z)]G)NS-/[!!),T]]$+Z=EVF2Y19./
M0`C`_`5@YOIH;*G%;ZDK66FR*RM:B)6`4K$S1#`]D(I<TEU!TH=BL_A_2)&D
M:+?`SD99-FX`=MS*QQ^-4JLT0Z,13H;J6\C5IXP2.6WOM4=@!(`/KBG[5]4+
MV+Z,S]5TS5%L7G.H+*\!,B%SMV@<X`$9)SCD%JN-17M;^OO)E2FE<KV\6L7E
MC$LR6/V9=1:1BN[>I6X)(]#SGTXJI3BM/+]!1IRT?G^IM0Z9;P3M)\TK^8TB
MF0Y$98DG:.@Y)YZ^]8.;:L=*A%.X:GS9/DY.Y<?]]"G2^-$UOX;/3J]4\@\>
M\2W;7I\.:/97P*J@#I"P#!@C(2<$$8&>,^O6HG+E1<(W9#%IE_'J4Y6<R21L
M"6WR<J5''S,_]VN2<[I7.VG3M>Q.HU>WV>9\_)+<HW'_`'S'6?N?U_3-??7]
M?\,1/-<2[/MNGQRY!W;H.@]/E:2GHMG_`%^`O>ZK^OQ*Z36D03=8BTRI&(G>
M'`_X$L=.S?7^OQ)NETM^'^0W;I]X"?W[!T[[+K@?]_,G\Z-8_P!6_P`A^[+^
MK_Y@UO;Q2&1+W[,WEX#2Q-`0O_`3'CITXHO+^OZ8N6*_K_AARVTL]J;:RO8Y
M+?`(CAG(4^N00^0>>N<]Z?,T[O\`K\A<B:LOS_X<FN$U/`1T$T2*`L1".A/'
M)&8\X]^/:CG7]?TP]F_Z_I$EO?WMB9));0W%PV`TKHX8CT_=JX`'H.*AI2_K
M_ABXMQZ?U^).WB6*+?\`:(-I5@O^M5?_`$85J?9]B_:6W+*:[;.&VQS$J<?)
M&9/_`$#-+D8^=$AU?3XMS3721LIP?-^3GT^;%+DET0^>/5EJ&XAF7>)4D`_A
M1@?Y4K-%73V)B2>7^4=E'4T`(\F`!W[**0#<XY?ENR]A3`DABDFD``R?RI-I
M!L6M1LEB\/ZA@9<VT@''^R>E1&5YHB>L63ZEK$-B5A1?.NG&8X$/./4^@]S^
M&3Q2C!O43E;1&.(I9K@75XXFN!]T#[D7LH]??J?IQ6NB5D.,;:O<IQ;1=WS#
MDM,/QPBC^E8U=T=5'9DV,$%N6[#TK(UV$(P<D@N._9:8"9"]`69OS/\`@*!`
MH(;)^:3I[#Z4#L3!)E^ZZM]10`%IP.4#?0T68#=V?OVY_P"^<T:@,/V8_>CV
M_3BBX!Y</\$CK^-&@Q1&P^[-GZBC03N*5E'0HWXXHT%J`,P_Y9$_0T#`3E#R
M&7ZB@!-/FB>YOE*J3YJM_P".*/Z5T1ORHY)_&RZ5C/0`?C3$)Y2]F(_&@+"B
M-ATDS]10`F)1Z']*-`*U]%+)"KQ1_OX6WQ\]3W'XC(_'/:J5D)IO86&ZBGA2
M5-VUAD9%2U9V&G=7'^8I_B%`Q<J?0T`&U?3'TH`Q]3W7MI.R,1;0\]?]8P/\
MA^I^G.D?=L92]Y/L2VN(M+;IG[:_ZW!_QI/?Y?H-:1^?ZEF]U*VL0HFDP[G"
M1J-SN?0*.34J+93DHF;/#JNIH")$T^(,#Y;)YKN`<_,00!]!^=4IQ@[K4F5.
M=16;L=+%XL\0QA3-9:=/_>"2/%^60U=*Q<>J.5X*71G&V]E9SII\M[8%'NIC
MOE$Y8'*OA2IX')`X7^=1*I)MM,<:44DFC3&@V7]I7"PW,\0V1G"%4`&6X'EA
M.,`5SSK226G]?B=$*";=F6?[(O4YAUAT!.,;",#ZL9.??%9^W76/]?@7[":V
M?]?B-^QZTN/WUG*&/?#E0/J(^35>UAV?]?>+V=5?U_PQ&5U5,;M)5@Q."KG@
M#VC\SGVI\]/O_7SL3:HMX_U^)3NI;=LB^TR1<CDSA$`7U/F[3C\*TB_Y7_7R
M)<E]I?U\R.`:7-@6R3H6&,6\<@`'KF+@#\:;YEO_`%]XDX/;^ON&SV^F3':^
MHH&D&`LTBLQ`]I0333DNG]?(+0?7^OF/&D,4+6EPJJ5"JR+C`'_7-DHY^_\`
M7WC5/L_Z^5@>SU*($13'L`?,(P._WUD_G1S1>_\`7Y#Y9+9_U^(AEU2/<%4L
M=V%^5'P/7[Z4>Z'OK^O^&*\S;RPN-+AF8OQYENWYG:C_`,Z:\F2_-?U^(W[7
M91D@QO$6DP!#=^5N/T+)_*BS_I"YDO\`A_\`AA6ALKF0.WVAOWF?^/=9\G_>
MV/C\Z=VM`LGK^G_`!/(CV!-6BB&_H[/&6/I@2+_*BS[?U]P:+K_7WEN%=2VA
MH+S>A?+,LPZ>GS1M_,5.G5?U]Y2YNC_K[B2.\U:(JI3=EN28T?`_[[7^1HM'
M^O\`AAWFOZ_X)H6OB:ZMT57TT$ECD[95X'<X1A^HK.5)/J+GEU7YD6H>,1=V
MHM8H4BDN`5=GGC^5<<D*6!)]L?GTIQHV=R7.^A'I&H6@L()%CN=\ZAGD,#N7
M.!R6`(_6JE%W+A**2+Z:M8R/'$EW"))#A$9MI)]@>34.,NJ+4XO1,KV:X:Y(
M^9WG<Y]`#C^E85?B.FCI$L9P.#CL6]?I69J,[[5&3UQZ>YH$*B%CMCRS'JWK
M]*&P2-RPTU8`))1ENP]*QE.^B!LP1)#_`+2_F*V&.#KVE(_&@!X>3M*"/<47
M`7<_=%-%P&G9G+0_D*=P$Q;D_P`:_F*5Q"A$_@F)_$47"XX1RCD.#^%`[BXD
M/4`_0T@N,L]JZE=!D;)CC8CKW8?TKHA\!S5+<Y?_`''0\?7BJ,P\N$]&_(TQ
MAY(_AD(^M`KB&*0=&5OTH'<3]Z/X,_0T!<S@3:7[1E2(;C+IQ]U_XA^/7_OJ
MFU=7)3L[%K<A[BIL6&R,_P`(_"@"I>*SO%:0NR-+DL03P@Z_GD#\?:JCIJ1+
ML.OHA#I%PORK&D+811@``=*%N#^%F9+!>W=G<Q6US;Q8N#L)B.Y2'W9SD@\^
MU7=)W:(M)JR9%9VFI:=N<65K=RO]Z47)$C?4L.GMG`I2<9=;%14H=+EO^TKN
M,?O]&NQQD>44D'Z-4>S71E>T:WBQ#KUE'D7'VBV([36[K^N,4O92Z#]K%;Z$
M,6RX\/:<^"1&WFH<<$JK$?RK7529EHXIF@L8;4;QRO&44?@H/]:Y:KV.NBMR
MP!MZ%A^-8FX[>X_C_.@+"^8^.<&F`J7,\?W)'7M\K8I606&3LEUG[5!#/D8/
MG0J^?S!IJ\=G8ETX/=$;16A5U%M'$K@`B%WA&/3",*I3DNO]?,S=&F^A7DT?
M2I79E@:)CP&0HY4>@+HQ_6K5:HNO]?(S>&AT&_V/$ORP:A/",XRP=MJ^P$BK
MGWVU7MWU7]?<3]6MM+^OO$-AJ/`CU&-R>/WC;0H'MY1)/U:G[:/5?U]Y/L:B
MV?\`7W#!!J_:"&4GH$"#`'J?-R?P6J]I3[_U]PN2JNG]?>-:34(P&?2Y0IY&
MQ93@>I/E[1_WU5J4'U_K[R+R6Z_K[BBTVEM,OG62))SM+")G`]<`E@/PK17M
MHR.:%]43*EBH0A[JW4@A-_G1+]<'`_&EK_5BDX_U<KQV&G7+HT%Y#,1G9CR9
M.?7.W/ZT^9K^F"C%[/\`(E72;B/:%G(5`<*/,7)]]LF/TI<Z_K_AA\C6S_/_
M`#$%OJ40^64D*O3S1R?^!1Y_\>IWB%IK^O\`@#O.U6,',3,BKSF)6W'\)/\`
MV6E[O]?\,*\OZ_X<SX[R"TLD-QHT$C0*T0;RF5SMSP"4Q]T$_>]:MIM[F2:2
MV_K[BQ<0I?W1ATY)1Y"(P$OF1B%MX.X!NAP#T'.:S<^361K&'.[1-;1UDCTI
M4FD,CB64,Y&#(?,;FN:J[ROZ?D=E%6C;U_,N9+'@@8ZMV6L38?%$TK"*,'!/
M/J:+V`W[.PCM$\Q\;@,_2L)2OHB6RWI^GRZZ1*28]+_O=&N!Z+Z)[]^WJ?4P
MN#M[]3[CS,1BOLP.3\R3O%D>Q!KC/5&,T1^]$R_\!HLP$"6YZ-C\:-0'>5_<
ME/\`.D`>7<CE65A0`FZ=>L0/T-,8GFL/O0-CZ9H)`3Q>Z_I0(D62-O\`EH?S
MH&,M`W]K73*X(,,0Z?[4E;P^$YZGQ_+_`#-#=(/0_C5Z$"[B?O0@_E0`F8Q_
M"R_3(H$+E#TE(_&@0!6QQ*#]1044]4#BT\\`%K9A*,9S@?>Q[E2P_&G&U[$R
MVN3!FQ]SCVP:10A,7\2`?AB@"I9!II)KM<!)3MCYS\@Z'\3D_0BG+30F.NHN
MKX71;\LYX@?_`-!-$?B02^%C-)=MMZ%0%1<OBB?0(=?4O$C^*'],UGL:[C"L
M0[,F/J*=V`X*O\,Q_.BXC(L"?[+TQ&7Y#,RD^O#BMGNS!?"ANBIYEDTDA8.7
MVG)P<H`AX^J$US5G[UCIH+W+_P!=C1\MA]V0_C6)T!ME'0J?THT`3,J]8P?H
M:-`#S2.L;C\,T6&)]H0=6(^HHL(>)4/1@:6H`0C?PJ:=V`GEJ.A9?H:+@)L/
M:5OQIW0K!Y;]I`?PHN@L/7SH^4?!]CBC05AYN;MHS'([21D8*L=PQ].:5DMA
M6ON5'BM=SM)I]L&?&76!5;CW`!JU*2V;(=*#Z$<UK8W6?,A=B?6XD(`]`'+`
M?E5*I-;,EX>#(?[(LUYA,\!S@"-8P%7T&Q4/ZU7MY=?Z_,GZJNC$_L]U(\K5
M'0=,%7!`^KM)D_A5>V75?U^!+H36S_K\11:ZJ@!2XMW!'=P^/S$?)I^UIO\`
MK_AR/9U5_7_#%*.RO+ZZN;.]@$5ODR%U9`PW1E,`*6'0D]>_OQ4JD8Q3CO\`
MUZ!3IRDVI*R_X!MV]O':P[(UVKG)R<ECW)/<^]<LI.3NSNC%15D5]/8/:;QP
MK.Y)^KDX%5/>Q-/8OV]N]PX55PO85FVD7L;\,$&FV[2RLJ!1EG;@**P;<W9$
M2DEJR_I^CRZL5N=0C:.QZI;.,-+[R#L/]G\_[M>QA<(J?O3W/)Q&)<_=CL=4
M!@8'`KT#B/.)-&N@,^3"X_V37SG.CZ6Z*KZ;.@^:TD'NK&FI^8[HKF%DZF1?
M9E_Q%5S!H-:($<-$Q]TQ1<=B/RV'&PC_`''HN@L+B1?XI1]5W4:"%$KCI-&3
M_M#::8AWFRD<QJP_V6!_G18+#-R?Q0L/^`9HL,BM_(&L'!P&@]QR&_\`KUM3
M^$YJOQ(TA$A^[(1]#5$!Y;CI)^=`!^]7L#0`N7[QYH`;N4=8\?A0`9B/<C\3
M0!2T_P"2!K?S"#;N8QT^Z.5_\=(JI;W)CHK#M1:2/3+IED4-Y3;<\<XXHCNA
MR?NLGCCA1%1<D*,`#L*0;$&K`'1KU5BQ^X<9_P"`FG'XD*6S*5C>6\=S>VRD
MS7)N6(AB.7/`[9_4\#O3DGH2I)7)+V?4K-]GEV\EPPRMHDI+J/5FVX`Z]>.P
M)I*,9![22Z%RQN'O+"VNU(43QK)M/.,C.*F4>5V-8RYDF1&_0L<12S*K;3)#
M!)(@/IN"D<=^>*7*P<XK0R[:>*/0M,N-Y,8FW8'I\U;M>\T8)KE3)-(2.*U:
MWNB/M$<AWD,>2WSGG_@5<M1W=T=E)-1Y7T_X<TUA@/W9F'T-9&PI@<?<N/S7
M-`";9U[HWZ4607$\QU^]"P^E%AW$\]?XE8?446`-\#?W?Q%%@%V0GI@?0XI`
M'E#^%V'XT`&R4=)<_44`&)A_</Z4:`)ND'6/\J-!!YN.JL*+`*)E[/BBP"[@
M>ZGZT:@&!_='X&C4!"H(_B'T--.P$?EJ#_K"/J*?,A$>G$>3-,3DRRL>.X!V
M@_DHISW2)I[-EEO4_@*@T&Z#9/<V5KCE3&K9QP,C-55ERMF<-(HZ8F#3H5`4
ML[$*JH,L[>@'<UA"$JLN6),ZB@KR-K2M#?S5OM3`:<<Q0=4@]_\`:?W[=!W)
M]S#X:-%>9XU:O*J_(WJZCG"@#D@ML.L31_\``2/Y5\KJ?1ZBJL1_U=VP]MP/
M\Z5P'^5+CB1'_P!Y/\*+@0O9J_\`K+2%_<<4^:P%632K8G)MY4_W3FJ51A=D
M)TJW'W+IXSZ.,4_:#NQATF5ON7$4@]ZKVB'S$$FC2KUM5;W4TU-!S(J26#Q]
M(YD/L2:KF0[HJ*KKK$$;2-@P2GYU]&C_`,:Z*3]U_+]3GJ_$OG^AH-#_`+,;
M?I6ES,3RCVC8?[K9H`:05/$CK_O+F@!0[]`\;?I18!=T@ZQ@_0T`(9%_B0CZ
MK0%BA`(!J%ZA`&YDE'..JA?_`&2F]D2E9L-1C46B^62?WL?RGD$;UR/RHCN$
MM@N]22QCW383C(7/)_#T]SP.YIJ+>PI24=RL;2_U6T:;4)QI6ED88L=LCCT]
M>?P_X$#3O&+LM68N4I+71%J*2WL+62+2K<:=:D#S+J48FD';&?N#TSR.@4<4
MK-OWM1J-EV0U+5HD5`CVB2DLJ!-US.>Y"MR.V6?\0.M#E_70=[:+3\QL>DV&
MELJ7LDSIL`ATJ*7S#M'`WMQQVZA>V6I<TI;?>*UM/P);JXGOC%:S)B,KB+3K
M4?*0/[W3</<[4''UII*.OXC:M\7W'/-<;X;+29;>6*2*\(D!&%&"3MST.<C@
M=C52TO)/H$/>:CYFS;<7UZ@4%=RO@^Z@?^RUR/9'?'231:V)W@'X?_6J2QAC
MASQO3\3_`%IW``G]RY/XX-(8\?:%Z.C#WXI:`+YLZ]80?=30.XQIP?\`60M^
M*YHU#03=:-UPI^F*-0%6.`_=DQ]#2N`[R6_AE;^=``8[A>A!'N*-`&[IEZQY
M^E.R`//(^]&P_"BP!YT3<']12L`;8&_N_P`J-0$^SQGH2/H:+A8/L[*?EE;\
M:=Q$=S)+:VDTY*N(D+D?09IQ2;2%)\L6Q]K#]FM(8B=S1H%SZX%$G=W%%<J2
M)&^7![XI%&SH["S\/Z7!%$9+B2"-4C7J[;1G_$GT]JGV<JU9J/<Y?:*G33EV
M.LT?1!9/]KNW$]^ZX+#[L0_NI[>IZGV&`/<HT(T8VB>35JRJN[->MC$*`"@#
MCUD=?NM,!_P%Q_C7R]D?0BF;/WS&?]^,K2L`#RSTA4^\;_\`ZJ07';@O\5PG
MU&[_`!H'<59^<"ZC)]&&#2L,EWS?\\T<?[+4K`-/EG_66Q'_``'/\J+`-_T8
M=&,9^I6C4!P16^Y<$_7!HN!0NHV36;+<(WW12J.,=T/]*Z:+T9A5M=$[6J'[
MULI_W2*UYC/4@:PMS_!*E5S,+LC-@G1;@CV:GSA<C;392.#&XI\X71"VGR+U
M@/U4T^9#NB(V[+U\U?J,T[E6,V9HK;5)))9XU1K<%FDX`VL<?^AU:U6A#]V5
MV9\DUUK3?9],M?W:NI-PPV@%2#QD<'([@GU7!S564-9&4IN6D2:SBM;.4R6J
M#4;\'YKF0GR8V'IUW$<],D=,J*'=[Z(2CKIJR0O)<732,_VRZASNED(2*WXY
M]D_#+>O'-&D5V'HO-EF&$^5]L$@*QC<;^8!(XO>)#U/^VV>O!(XJ&^GX?YBW
MU(OM;(DK6A-K"XW2WD_,T@'?YONCW;IV7&*?+W^XI*VVGF0(%CBWJ3:P2-S-
M(I>:=O\`84Y+''=L].`13;"]MB]$OEPLBHUK#)R\:OF:;WDD'(_W5/X@<5A*
MI?;^O0VIT&]9%35562SA`"HEM(LD:(,*@!YP.WRDU$'9^IO**45;H5XUE?5K
ME-VPK#'VZ\O_`(4WI%?UV&OC?R_4MA+I.CHWUXJ;HO4=YEP/O0Y_W30*XUY@
M/OP-^*T#N-6:V/3*'\10.X\/&?NS8_&EJ(>"QZ2`_44#`^9W52/K1<!A5#]Z
M#\L4`-*0CNZ?G0`J]?W=R?SH`?NNE^[*K?48HT"PGFW`^]$&]U:BP:@9A_'"
M_P"6:+!<;FT;[V$/N,4:CN`@@;_5R?D]`7%^SN/NRL/J,T"*NH),+0JS!E=T
M0@<'!8`_H:N&Y$_AL7Q]XCJV/RJ"RO=RB*VE<<E5)'Y4TKNQ,G9-GHOAC1(]
M,TVWFD<SWKP(KRL,8&!\JC^%?Y]\U[=.G&FK1/GYU)3>INUH9A0`4`%`'CD-
ME;Q.7RZ'CY89'A08_P!E6`_/->-4JJ2Y81LO/5_-O]$CZ"-)+5O[M$6XY;B,
M8AU2[7`P`Q211[\KD_G7/IU2*]F^DB==1U%6RTMG<#/1X6BP/J"WYX_"ERQ\
M_P"ON)Y)KL3)K%V@^?3@YQG_`$:Z7&?^![/Y4N2/1_A_E<7OK=?U^!8.N1*"
M)X[R+&<[[9F08]6`Q^M3[/M^8N9+<?!JNF7$FR"\LI),@%4?:P/H<'K2=.2U
M:&IIZ)E]6/1&?(_N2AOYU&A5Q3+,O_+1A_OQ9_4460[H`ZN?FC@<^S8-*P7*
M=ZJ+?Z<_ERQGS648;.<QL?7VK>BMT95;:%[>!TN"O^^M:V,AZM*?NM&_Z46`
M"[XPT!/T(-%A$9,`/S1,G_`2*0QR^2WW)B/^!?XT:@8NJ>((+24VMF6OKW)4
M11C(!]R/UQDCO@<UM"FWJ]$9RJ):(YR2W,VNM-XC8RW"P(\%C;D`D%G'8\`8
MYR2.<%L'%;)VC:'WF>KE[Q:NYVF2.WN%6*`_+%8VH)#8['`RWT&%'?/6A*VJ
M^\NUOB^X/LTTTOV:53YB@8L[=\%!V\V0<(/9>?3=TJ>;JOO_`,@;;T_`LL+.
MR*0R1QW]U#C99P@);6_<;NV1ZG)[A122;UV\^HK7T_X8KRRW6I7RHY-Y>*=R
M0IE8H?0GKC_>;)ZX]*K2*TT*T3UU8Z.V5P)EDCNW5N+B0'[/$1_<7K(P]<^O
M*]*SE-1T_P"'_P"`5&,IO^K#DA1)C.SO+.1@S2D%L>@[*/88K!R<CKA34=>H
M[=G[G_?1I&HR2$26\J9QO4J6^HH3L[B:NK&7I\CW5RUPV\;[:+[@S@Y<D?K6
MLU96\W^AG!MN_DOU-+=MX\['LPQ61J.#R=BC#V-(!?,<=8S^!S0`ADB(PZ'\
M5I@1[;1CCY/Y4[,6@AM(3]TE?H:5V&@GV61?N7#CZ\T7'8/+NEZ2(WUXHT`/
M-N4^]"#]#3L@&M-G[\!_%:+(!!<0=,%/ID46$/$L9^[*1^-%A7'AG_AD7\12
ML*XNZ3'(4_CB@?,-(4_>M_RQ3'=";8?1T_,4:A<KW(#7%DBRF0&;)4GIA&(_
M4"JCLR);HO$A%;T[^]064M1;9IET[#GRFP/3@U<%>21,](OT/9U4(H51@`8`
MKW3YP6@`H`*`"@#R3>HZY'U&*^>/IA=R'H5-`";%/0?D:`#81T8_C0`JF1#E
M6&?4<4:`.DE>9`DZB91T60!P/P-))+83BGNB`6]HBA4M%A`&/]'+0\?]LR*J
M\N_Z_F1[*"V5O30GCF:-OW5_>0KG.T2*P_\`'E)Q^(I6[I"]GV9874;]0/\`
M2X)P,?+);E#[_,&/\A2Y8]A<DEU1#-J-P]WIIEM(<I.S8MY2?^6;C&6"CO6E
M**3=G_6GJ955*RNC6_M-D.'M;E5SC*;9?T4DU?*8[=!AUS3D&ZXG6V&-W^E1
M&$XSC^+%')+H+F2+L-U;S)NAF1ESC*2=Z3312=RIJ.OV>ED+-<L96QMB4!F.
M>GTSVSC/3K51IREL2YJ.YBZC<ZMJ-MYMZZ:3IY/1N)'ST&.N3Z<<\8;-:Q48
MO35DMR>^B(H66PML6$:V$&W]Y<S`>:5'H#PH_P![@?W:=G)^]J-1LM-"E;9>
M[N9("\4<K)$9I%9Y96`)^5>K'#=3P!SR!BJ;LK"3M>QK/`--3$CM8B;Y<AO,
MN[C';(^Z!GHO3.<K6=W+S_(-OZU*D]P881"I-A:9P(H3F:4GME<X)_V<L>N:
MI+6[U95K+71#1&(FBMY,VD3#*V\(#3/Z\=$'JQ/?L>:3DK7'=_#$NH(U@\@P
MI%:YS]D3E7/K*QY<GN.GJ6K"53M]_P#D;0H?S!+.SOER6;&`/0>@]!61U6ML
M1[2W+]/2@8K.%P#R>P%``4=P#*0J#^&F(B\,V22G46=VB"7!B7:IQ@$L/T<4
MZTK6]#&E=-FTVEAON7<;>QK'G-^88VBRD?ZJ%O<&GSA=%>32+B/I`X_W6S3Y
MT%T5VMYXS@F1?]Y:KF0$;1.>IB;ZKBG=#&?9Q_SR`_W&IW$)Y3IT\Y?UHN`T
MNZ_\M?\`OI,4`.664]/+;Z-2L@'^8X',1_`BBP7&M+&?OQL/JM%A7(S]D;J%
M!^F*>J#0406[?=?'T:B[#0#:N/\`5SL/KS1<5A/)N5Z2J?PHN@L&ZY7JBM]#
M19"L5VD9]2M@Z;-J2.,]_NC_`-FJEI%DOXD7L\;F_`5!J1W%LUS8W"@<-&P)
M/TJZ?\2/JC*MI3EZ,]AKW3YX*`"@`H`*`/)-\B_>A<?AFOGSZ88986.&`!_V
MA0&@OEPGH<?1J`L.$9'21OQYI:`+LF4<!6'Y4[#N)F0?\LC^!S2L*XGF`=58
M?446"XHD1NC"C8-`VH3T&:+AH5[I=DEHRD_+.O?UR/ZUK2>IC67NFIM;L_YB
MM=#$22\-G$9))_*0<9W$?A0HIB;2U9C^5/XCF?[%9P0Q<J]Y+$H<9ZX;J#[#
MGKDJ<9TTI[LYY>_\*+=C'I^F?\@:);VZ&0U],?W:'H=N/O'Z=<<MFD[R^+3R
M'&/\HU3)=7K-#NO[U,AYI#B.'U&>B?0`L>,YZT](K71%:)Z:L(K7S@;D2I<^
M4-YO)5(@CQWC3^,C^]GZ-VJ6^FWEU%>^O_##=+N4@LDDL$WWLR[I[^8;@"QR
M50=^3VPO?D\4Y+77;L*$6]5]XD"O<>=/;.NW_EOJ-TWR@#WXW8YX&`.>10W;
M3\"KJ/PD\-LD?[RV9TW#!O)TS*X](T(PH]R,<=&ZUE*HEI^'3YEPIRGJ-2*&
M!F$$9!8Y9F8LS'U9CR:P<G+5G7&$8*R#>7.$Z>M(L>%"#^M`QAD9N(Q^)IV$
M.4+"N2?F/?N:`$Y<9;@>E`&IX:GD5M0BCB+KYJR9W8ZH!@?]\FLZRV9G]IFV
M\J'_`%UHWXIFL+%$7_$O)X_=GV)6GJ!(L:_\LKQQ_P`"!HOY#%,5UVFC<?[2
MTM`T&-`Y_P!9:12?0_XT7"Y6DL;5OO6DB?3_`.M5*3"[(3IUEVDD3ZT^=CNQ
MITI#_JKH'V(S5<X[D$FCRGJL3_ABJ4PNBJ^E2)_RP<?[C57,*Y7>VDCZO*G^
M\*=T`SRW(QN1_J*8R-K?^]`I_P!TT[BL,\E4Z+,GT.:+A83=MZ7##_?%`68X
M/*?NR(].R%<@8%M4@:4#Y8GP`>O*?X56T78G>2_KL:,4+32#/)/0"LV[%K0U
MKBR,>G^4.&>2-#CW<#'ZTJ#O6CZF&(?[J1Z'7T)X(4`%`!0`4`>3A9E^ZZG]
M*^?/I@+R]'AR/KF@")O(_CAV?ABC4`$<!^[(R_0T7`<(W'*3@CW%&@PS<+T"
MM]&HL(/,<<M&P_#-%A70AEC;AL?B*`T`+&?N_H:!V(KU52"(J[`^?",'WD45
MI2^+[_R,:ND/N_,L+<3WC%-/"RKG!N&_U2_3NQ^G'J16[2CN<W-?2)SUI<)<
M".]U2VNK@OM\I5*%#OP`/O9&<@8P!S\V[K5W7PQ9ER2:YIHV+N<O'&FH$+&?
MEBL8,L#[$`?/],8'IQFDE;;[R[)?%]PXJTDBQ7>_<0"MA;,/,(]9''"#Z'MU
M/2E?^7[Q2;>A/<>7$D=M=HDI49BTVU'[M!ZMG&?JV!Z#-2KO5?>*W1_<96L7
M,EU-#9WLGF22D,+2#)4*#S[N3TR<`<G`QFM()15T$NTBYM,LP2]19I<96P1Q
MM4>LK=`/;IU^]6;DHJZ^_P#R*]Z;M_7S+KMO='G=;B2,@QJ%Q%#CIM7N1_>/
M/IC.*YW)O1:(Z(44M9$4LQ9BSL23W[FI.@9L+_>X7T_QI!8<6"+Z>U`]A`K.
M<R<+_=_QI["W$>0!MB#+>@[4!L``3YG.6H`7:6^:3Y4]/6F!;T61_P"U+U-K
M*!#$0%;'>3_"IJ+W5\_T,OMOT7ZF\)95_P"6LJ_[R;OY5ARHH>+ESP9(']FR
MII6`C;:3\]@I]XR/_K46&`%N.T\/YX_K19@2(0>([W/LP!J0),78Z/$_YBD*
M]AA>Z7[T"L/9J`YAC,A_UEHX]PN:928*;;LS(?Q%%RA0@8_)<'\<&G<EBFWG
MQ]Y&'N*=Q:%>2T0_ZVS1O=2*JXRJ]C9C[T,T?TSBFFPU(OL%HW^KNRI]&Q5<
MS"[$;29"/DFC<>XHY@N5I-'F'6W1O]TBFICN9<MI)%J\">6R9B?@_5:U4KP9
M'VD=1IEF(ANQF3'4_P`(KFG(HFOG*FRVG"_;;8#U;]\F:UPBO6B<V(=J3.WK
MZ(\0*`"@`H`*`/(/-C'4,OYBOGSZ8>)!CY9C]#0`\/(!PRGZBBX"%MW#PC\#
M1<!I6+T9:-`%5`?NS?GS19!<<$F7HRG\<4:!<3<X^]'G\C18-!I$3?>CVG\1
M2#0I:I;PR:<ZR?/$63<A/!&X9%:4VU+0SJI..I92U,8Q;7=U"1GI*9,?@^X4
M_:/JB/8QZ71&VGA-)CL[5A&T"(L<CKN.5Q@GIGI[4*?O<S*=/W.1,;8)>Z?^
M\>T2YE8`/,LV7;\"``/8'%7*<9=;&'L9Q\R%=.@OKN\O+JR:*:60%3)M+A=B
MKU4G'0]Z4JCC919<*-[N:*FG7\5M9R6S7,-F8F?SI9B/-D()^ZGWG.,#/3IC
M/2NEJ^NYR<W)[NQ?L+2XAM2Q\RU>?YI)9<-<..RC/W%`]>>ORK6%2JKV6OY&
MM.E)ZO3\RQ!%%;1&.%=B$Y/.2Q]23R3[FL&VW=G7&*BK(D#\X49/\J1:0!`#
MD\MZTA[#7EP=J#+?RII"8]4"#>QRWKZ4]@L,W/*?E.U/7U^E(!P&T;(ER>__
M`->@!478V3\\G\J`&O)L?^_)V`[4P(((H_[4F-S(V[R4QLE9,<OV!P?Q!IMV
MBK&3CS2-.,2)@PZE<C!&%?8Z@#V`4_F:CY?U^(<DELR47.I(O_'Q:W!QT>-H
M1G/MO[4K1\_S_P`@M479_A_F.%Y=(VUM.60YQN@F0#Z_,RG\A2Y8]Q7DMT/&
ML1(`98[VW'&6>%@HS_M,,'\#1[-]`YUU)K?4[.].VWO[>X]L!_U!J90E'=`I
M1ELRP`C_`'4A/_7.0J:BQ6J';6C_`.?A![-N']:`N*MRR'`NL>TB8_PI60R8
M7$C#K#(/9J7*5=(:P1OOV?XH118+D9%NGW9YH3Z'./UH`56G_P"65VD@]&'^
M%.PA?,N5^]"K>Z-3L&@PW"_\M(''U3-,!FZQ8]%4_P#?)HNPU'*D9_U5PX^C
MY_G1<6I0GMV;Q#9AF,G[B7DCH=T>/YFK3M!_+]2+^\OZ[&VI5%V+T'WC6)94
MF97O+)&&2;J''MB0'^E=F#7[Y?UT.;%/]TSMZ]X\8*`"@`H`*`/(_-D/&$;Z
M-7@'TPUF3^.`C_@/^%*P#-L!/RR%3Z9Q1J`\1L/NRG\:0!F=>BA_I0`TR'_E
MI`?RS3`!-"#U*_F*`:)%E!^[+^!H))-[?[)_2@94U0;M,N=R`8C+9],<_P!*
MJ'Q(FI\++`11Z_G4%BA0!W_.@!RDJ,!B*!C2&SPWZ4"&O&)8VBD0.KC!P<$>
MX--.SNA-75F5K::21'CN6)GB.UR?XO1OQ'/YCM5226J,XM[,FV[^G"^M1<M(
MD&U%]%%!0T%I.GRKZ]S3M80,R0C^0HW&-VL_SR\*/X?\:!#QNEYSLC]>Y^E&
MPA=WR[8_E0=Z?J-$89I"4@'`ZN>@H`/D@!VG<_=C0!6@!&JW);^*&+[W^\]5
M+X5\_P!"5I-^B_4O`+_='X5F:"Y*]&(H`4._]X&@!4EEC.48J?\`9.*5@$FD
M^TKMN8TG&,8FC63C_@0-->[MH2X1ENA@2U!&(%C&0=L,KQ#CV5@/PQ3NR/91
MZ#U+(O[F^NX\#`&Y&7/K]T-_X]2TZI"]F^DB<7NH1DE;R"4<X62-HOH,@O\`
MGC\*7+'M_7X"Y9KM^7^8\:A=Y`DT^&=C@?N94_\`9RIX^GX4N2/1_P!?B'O+
MI_7X#QJL,:YDL[N'C)(BDV@?[P&W]:7LWT:%SVW_`")8=:L)W\N'40SC`*;E
M<@^A`Y%#IR6K0*47HF6,PR-AC`Y]_E-1JB]4/$87E?.0?[+;A1<+B^<Z=+C'
M_72/'^%,!WG2N/NPRC_9:@!C)$?]99D>X`/\J!W:*<_E1:EI[PLZDR/&<YX!
M1CW_`-T52UBT9SW1>ENX%=[?S@CI'YA7/S!>FZH47:X[J]CD?!SZG>:UI!N#
MB.YN5NW=B"TI^SYQC^$`J?R'3OZ]%056RZ71P55/V-WUM^1[/7H'G!0`4`%`
M!0!YX^E!^$NH7]G7!KYI3/I;E>31[I.D"L/^F;XJN=!=%66SE3[T4R?4;A5*
M0[HA$('>/\5Q_*JN.PTHZG@-]4?/\Z6@6$\R0=7/_`T_K18!5D9N-L;_`$;_
M`!H$!\L??MB/<+G^5.PK#<6Y/RN4/INQ1J,KZE`[Z3>!)2<PN/7^$U4-)(SJ
M+W'Z%L+'W/ZU!8XK'V)'_`J``*,\.V/K2&&QB>)/S%&@"%9%S@JPH`HWH:%U
MO?+_`-7Q+CG*?_6Z_F.]7'7W2)JWO%QG"X"_,QZ"HL4(L9)W2'/MV%/;8!3(
M6.V/\3V%%NXQN%C/0O)^M`#MH7#2_,W911Z"$ED"+NE/T6FO(0PJSKOG.R/L
MO<_6F,/,9L(B[5'11Q^?I18"U:6+3$-T4'[V./H!ZU$I6"]BD)(#J%_E`NV;
MR@#R0%4#^>3^-6[V1G3UNR8"(_=./H<5&IK8=Y1_AD8?K0`FV8='4_44:#L)
MNE'6//T-&@">=C[RNOX46$*)XSQN'T-&H#L(>@'X4:@(4'9G'XT7`-I[2G\1
M3N@L"B5#E9,'U'%&@K,DEFN94"3$3*#G$F''Y'-"26Q+BGN01I%`@1+5(4'\
M,0\H8_X#BFVWNR53BMM!PDB`_=//;MSS'+GG_@884O7^ONL')V9*MW=I@1ZC
M)MR.9H!(<=^591^GX4K1ZK^OQ%R36S'#4+PCYA9S8&3ERK$YZ8*8_P#'J.2'
MF'OKH68]4D4G=I\P0'&Z)@^>,\"-F/Z5/L^S_KYBYK;IE75=;LEL6DEE>!X&
M295N!Y9.TAL`,`<D`C'O5PIRYK6(G.-KW,>"S>[O;F^:X<VUS))^ZQCS5+<$
MMGE2`,#T]N*U<N5*-M4.%+F?,]CHM"7_`(JO1PO\,KYQV'DR5M@]:GR,\=I2
M7J>G5ZIXP4`%`!0`4`<H)#)UCBE_W6_QKY78^B`I".3"\?NH/]*0P78>$NC]
M&P?YT`#VQD'S)#*/=<4<U@*DFE6[=;5D/_3-JI5&.[*C:3"#\MP\9_VUJO:!
MS,C?1YF'RO#,*I5$.Y7?29H^3;NO^XU4IH=T59+5EX,C#VD2J4AE.ZMB]I,H
M2(DHPRI*]JN+U1,E[K0VTDA>UA<CED4_I1).XHNZ18+6VW#`5.HQ52W;D-C'
MH:!BM$F<K,P]J`'>4ZJ")`?8B@"/$V"&17'0X-`%33F6"T,+#$D#&(Y.20/N
M_P#CI!_&KGJ[KJ9PT5NQ:VM)R_RKZ5&Q8#+?+'@*._84"W%#!,I$,MW8T#L1
M,Y#[$^>4]S_GBF(-JPMDGS9_T'^%,>P*&E;<3GT;'_H(_K1L!JV6EEB/,4^O
MEYY^K&LI3$V:4\\5A:RS#!\I"2PX`P.BUFDY.QFW9'':?YEO-=Q3(9)'<3NP
MZ;F'S8'^\K5US=TK!3CRW3+V^U_CBV_ABHU-1?+MVYCE9?HU`Q?+D'W9L^S"
MD%PS.O6//^Z:+#N)YQ'WHW'X46"XGFPOP<?0BBP!Y<)Z8'T.*0"^41]V1A]>
M:`#$R_Q(WU&*`$W2#K&/P-&@@\W'56%%@'"9>S8HL`IVMU53]11J`W8G92/I
M1<`(7^]_WT*=P&-$?X0OX'%/01#>RW(L)(?,D59L1'#_`-XA?ZU44KW,YKW;
M%TG@`=:S-2_X9/\`Q5-BH&>)&)^B$?UKMP2]]OR.#'O]VEYGI5>H>0%`!0`4
M`%`'FJ^(K9L?:;:ZA8XXDM_,Q_P*/('YU\[[)]&OZ]3W^:VZ?]>ERS::]IEV
MX2UU"!W_`+BSX;_OD]*F=&</BBU\@4XRV9I"8L.3N'^T@;^596L5L)NCS]Q0
M?]ERI_*D%R0.5_CF7ZKN'Z4K#N.6=CPLL3GT/!HL,4J&Y>U!]Q@TK`)B!?XG
MB^I(_G1J`>4)!\LJO_O`'^5%[`0OI\;?>M8G]P<&J4V@.+TN61M+M"4',*=_
M]D5VS7O,5/X%Z%LN3UB!J=2Q%V?Q0X_"@`;R.Z$?ABD`A:+&`Y!'^U0`P`_P
M3_GS0,J_-!JFZ0AEFCXQV93_`#(;_P`=J]X^A&T_4LX+?-*=J#MZ_6H*%+97
MD^7'^1/^%`$0+2C;"-D8_BI[`(66)"L/T9^O/]33"Y);VLD[!`A.>=O<^[&D
MY6$;MG8K$-^1D=9#T'^[_C6+E<399GN8;6W9G<0P*,LS'&?J:23;LB&[:LY;
MQ#-=W=K;.!Y%JES$QA8$2.N\?,P_A`.#M/)[XQ@]-)1BVNMF9RYI6?2Z&1G_
M`(FUPQ?&8(\>_P`S_P"-#^%?UV-E\;^7ZEQ2_P#"RGZ\5)8UD4_?@4^XQ1<"
M,QPCIYD?XF@8Y0W_`"SN<_49I`/WW"]D;Z'%`[C&F;I)"WY9HU#03=:GJ-A]
MUQ1J`Y4B/W)2/H:0"^5(/NR9^HH`0^>G50?I1H`GG$?>C8?A3L`>;"_7'XBE
M9@&R)NAQ]#1J%@\DC[LC"BX6$,<XZ.I^HH%80&4?>B!^E,"O,?,OK2(*059I
M2#T(`Q_-A^57%639G+XDB\!V_,U!H:OA%5?Q;'GJEI*P_P"^HQ_6N[!?$SSL
M?\,3T6O2/*"@`H`*`"@#R!X7D8[V?RO[B'K]>]>-"JJ<?<C[W=_HNGKKY6/H
MW'F>KT!XH'C$4D<;(.B.G'Y5DY2;YF]2N56L1)801$&W5[?&,"WE:,<=.%(!
MHYV]]2/91Z(L1W&I08\O5)F`Q\MQ&KKC\`#^M3:+WB+V;6S)H]9U2+`>VM+@
M#JT<C1$\?W>1U]Z7)!];"Y9KLRTOB1`/]*LKR%?4HLPZ>BY/Z5/LNS7]>HKM
M;I_UZ%B+7])9@OVZ"*0]$D)A;IGH:ETIKH+VBZLTTF9@#'*S`C(PRL/\:SLB
M[@7&?WB1'W92AHL.X]2`,J)5'JC;A2L.YPUC!)]CAV384*``1Z<5VRW=Q4_A
M5BV(;CLZFH+O80"X7JJG\:!B,\R]8\_0T`'FMCYHF_*@0PSH.&B./]VF!7>>
M+[5:E$^;S",8_P!EJ:6C)>Z+$LH0Y?YF[*.U)(H8(RX\VY;:@Z+1Z!L*SF3"
M!2J]D'!(]_04TA%FUL6F8,>%'&['`]@*B4K`;L-M'!&%*X4_P=V]R:RO<D@O
M]3BLP@8&29^(X8^6/T'8>YP![548-D.2B9FZ229;BY*O<+RB+RD/T]6_VC^`
M&36FB5E_7]=BHPUO(@N@\UM/''RS(PR?7%.+LT7+5-(SXS!-J4<H8&*:WW*#
MVY'^-6[J-O,A6<KKL7A;1_P2,OT.:SN:6'"*9?NS`C_:%.Z#40FY7^!&^AH#
M489O^>MNP]\9H`!/`>C%3^(I:AH2*ZM]V8'ZX-`QW[P==K#\J+@,*(?O0?BM
M`#=L:]'=/\^]`#U:7'[NXR/?FC0+#O-N5ZHCCVHT#4:9@?\`60,/^`YHL%QF
M;9C@D*?Q%&H[CQ;@C,<Q_`YH`3RYTZ2`_48H`-UPO6,'_=-%A%>-FEU23*LI
MCA7;GH-Q.?\`T$5>T2/MEW@*".G\Z@LU_!J%O%)D`^5;.1?S>/\`PKT,%]KY
M'F8_[/S/0Z]`\P*`"@`H`*`/)"RCJF/P(KY\^F%5U/"NP]L@T`(0O=5_(K_*
M@`"Y^ZQ_!@?YT`!!'WL'_>4B@`&".!_WRW^-`Q&`92KY*G@ADR#0)E4:=9@D
MQ0I"QSEH&,3'/7E<&JYY=3/V<.Q91K^`8M]2N44=$?;(H_,;C^=3[KW0O9]F
M3+JVK1DEDLKD\]5:''X_-2Y(/NOQ_P`A<LUV_+_,RK(,8B0)!^]D&%.0,.:V
MEN.GI&Q<5G5L^9(/JM9F@XROWE'XK0`"63LT9_'%%ACO,EZ^6#]&I`+YC9YB
M:@"E?2D1Q&-&$@E0#(]3M/Z$U<5J1/H2*J0,2Q\R;J?0?X5.Y>P@#RL&)^AQ
M_(?UI[$FG:::S,`RD#KMSR?J:SE,5S614A`VX++P,#Y5^E9;B*$VH-,KBR*G
M#;6GDY0$=<8Y<CT'`Z$@UJH*/Q$<SEI$H+''"SN"S._WY9#EW_P'H!P*INY<
M8*/J*26']U?U-!H#%8P,]3T44@V,?286:\N4X!MU\O;C("[WV_HHK:H]%YF%
M):M=O\V:GE8_Y9H?]TXK&YT68IB<#(60#V((H$,WLO5_^^E(IV`D65B.%5OH
MU`#68?QPMCZ9H`B86C\,`I_*GJ&@"T3K%,Z_1LT7$'DW"_=F#?[PI:#%#7*\
M-&K?0T:!J-9R.7MS^`IZ"$%Q$.,NA_&BP#UF!^[*#]:+"NQV]SU5&'UH#F$,
M<9Y,&#_LT!=`-J\!Y4_.@=Q0S_PS(WL10,KVF9+F]=L$^8$R/0*./S)JI;(S
MCNRTYR<#@#J?2H-#>\$!F\077&$2U&!]6_\`L:]'!+1L\K'[Q1W]=YYP4`%`
M!0`4`>7-IES&,A'QZKR/TS7SO,CZ:Y6>&13A@"?]H?\`ZJJZ`C(*]4*_0D?S
MHL`9)_BR/]I<_P`J+,!59A]W!_W6H`"_]Y2/JO\`A1<!5=#T/_?+4`.Z]6S_
M`+RYH$(%]!_WRU`Q<,.C$?44`-T>P66S9C<!',TQ(]/WC45):_=^1E"Z7S?Y
MFH-)EQ\MPA_"HYR^8#I=V.FQOQHYT%T1OIMV%PUL"/PHYT--$#6#*?FM74?[
M-/F0R-K8*/E\U:+C*&H1,%@7S6YE!QCGC)_I6D'N9SZ#[>U>5@H7)Z[>P]R:
M&T@-RSL5C7S"PXZR'M]/\:Q<K@6)IXK:W9G80P*-S,QQQZD]JE)MV0FTM694
METU\N6#16?9.5>;Z]U7]3[=3LDH>I"3GY(CDEX48`"C:J*,!0.@`'04C9))6
M0P*2=S=>P]*!@SG=L09;^5`"@)$NXG<Y[TQ%KPQ:.-2U:<.`\IB^5ES\H4X_
M7=4UI>[%>IBE:<GZ&_):%OOVL4GN#@_K7.I&ERJ]C;#[UO-%[CG^54I,=V0-
MIEO)_J[P`^CU7.T.[*\FAS9R%CD'J#5>T'<KOIDT?_+"5?\`=.:KG0%9H74X
M+X]G6G=#(S`?^><9]U.#3N*PAC9>1YRC\Z86$#N#@3*?9ABBR$/\R4=8U8?[
M)I607$,RGAXF'X9HL%R/%H_]T'\J-4&@X6L1^XY'T-%V%A#;SK]R<$>XHNA6
M$_TI.RM]*>@K#3.PXD@/Y9HL&J&::X:V<HNW=-)Q]'(_I53W^X5/;[RXHW.$
M09J#0ZKP9!Y&JZFK??\`(@8^V6E_PKT<"[Q;\SR<>_?2.RKO//"@`H`*`"@#
MD0RGG8I/J!C]1FOEK-'T5Q2(Y!MY;VR&_GS2NT,@?3[9NJ(/P*4^=H=RO)H<
M+\KO'N"&JE4:'S%.71)!]UU/^]D']:M54%RH^FW<7(C;'JO/\JI23'=%=XI`
M<.H)]&'_`.JJN@&[`O6,K[@D?_6H`3(QP[?\"7/\J=A6%5V[;6_W6I!8OZ!)
M;FUFBG4!TN'^\.Q.>OXU-7=&4;Z^IN)#92#Y=H^AK!W'=DJV<8'R2N.>S4FQ
MW'BVE7[MPV/0C-*X[@T5QCB1#]5I7%H1M'<*/]5&WXU5QZ&/K"B6>S@>,1N7
M9^.2%"D''XLOYUK3=DV3+=$T-M'!&`R8':,=3[FDW<9'>7Z6^P."\KG$4,8R
MS'V']3P/8<U48N6Q,I*)CW$<DTJRWSJ[J<K`AS'&?7/\3>_0=NY.ETE:(*#>
ML@9SG`Y8TC4<J[>2<GUH&,+,YVIP.YIB8H*Q+M498_K0`?<^9N6/04#+>AA5
MU:\\U"SO!%@*<8`9_P#&IJ+W5;S_`$,F_??]=SH-T:])IHO]X9%<]F42)),?
M]7<0R>QXI6`&>;I):!Q_LD'^=`$)%IG+1/"?H5IZCNR5`A_U5VWT)!I`*\4K
M<-Y4@]QBBX%=[2(_?LE^J$4U)C*[V%H3\HEB-4IL=V0MI0?[DZM[,*I3"Y5D
MT:1>D*GW1L5:D*Y4DLI8NHE3Z\BJYD!"8V;C*/[$4[CL1-;`=8<>Z-3N*PF-
MG225/J,BBX6%$LG19D;Z\4[(6J'>9*.L8/T-%D%R#2R6L@W1Y&=C[98G%5/1
MDP^&YT.EV.[$A'R]O<US3E;0MLZ/PZB#5]293SY,*'\#(?ZUZN7_`,)^IX^-
M_B+T.DKT#B"@`H`*`"@#G)?"I7FVU6Y0CHLRI*H_0-_X]7)+!TGLK'5'%58^
M95DT77(1A6LKQ1WW-"?P4AQ^M<\LO7V9&T<;_,BN[W]J#]HTJ]B4=#&@E!_"
M,D_F*Y98&JMM3>.+IOK8A75K(S"(W$23G_EG)\C_`)'!KGE1J1W1O&K&6S+H
MG('4X^O^/^-9<II<4.C<E5/OMQ^HS2L.XN(Y!CD^V0W\Z-4!"]A;-U1`?H4I
MJ30[E:71(GY4']&_P-6JC07*4NAL/NNO_`LC^=4JJ'<CT<36\NH0>6C>7<`8
MW#/,:'^M7/6S_K=F2?O/^NB-8-'D![1OP7/\JR&/'V0GD/'^8J=1ZDB^1G"7
M;#ZM2:`DV2$9CN@?J*0Q"+U1PT;?I1H!BB62;5[J9]I:`"!#U"\;F(^N0/\`
M@-;6M%+YF:UDV03WS-(\%F%DE7_62.?DB_WB.I]%'/3H#FJC#JP<FW:)54K`
M79&9Y9!B29_O/[>@7V'ZG)JVRXP4=>I"26;"\GU["D4.51&"?S)H*V&C=)_L
MI^II["O<5GP1'&.?T%`;"#]V<#YI#0`X#8V3AI/T%,"JMY):ZPAM88IW>%@_
MFN5Z,O.0#GKTJK)QU,I7YURFK'XA9,";3[F+U:-@Z]>P!)_2LO9I[,+OJB<>
M(]+?`ENTB)Z"ZB\LGG'&[!I>QGT0N>*W=OP+T<T,BJ\,@VMT,<N`?P/%9M-:
M,M.Y86>1!_K'Q_M)N_E2L`>>DAP\<$A^N#^M+E"X$0CDP3)[J<_R-*S%<0-$
M#\EXR'T<?XTK#U)5\\CY9(I![\4%)BL&Q^\ML_[N#1<=R'-L#AB\1]\BG<1(
M(MPS%<!OK@T[B(9;4M_K+>*3WQ@TTP*DEE:_Q6TL?NO(_2J38]2$Z?;GA+HJ
M?1Q_^JJYF%V12:/(PX,4@HY[!<JR:5+$"?(=?=#_`(52F.Z*GART::TCW9"A
MFSZ_>-:5969G3TB=FL?E1!1\O&/]T5Q/5E%KPLI-WJLF,+YD:#\$!_\`9J]W
M`JU$\?&?Q3I*[CD"@`H`*`"@!*`"@`H`CF@BN(C%/$DL9ZJZ@@_@:`,J3PKH
M[$F*U-J>WV:1H0#Z[5('YBLY4H2^)&D:LX[,J2^%YUR;75Y<^ES"D@'TV[3^
MM<TL%2>VAM'%U%OJ5I=)UN'_`)8VMV@[I*48_16!'_CU<\LO:^&1O'&KJBJ\
MUW;<7.FWUN?]F(RC\XRP'XUS2P=6/2YO'%4WU$@U*UN'*17,,CCJH8;A]1P1
M^5<TJ<H_$K'1&<9;,N"8J.I`^O\`C4<I5SF;B^CM]9OU;3Y9]SHY>(H"/W:C
MH6']WMFNF,+Q6O\`5S--J3LBK=WKWM_;KI\]_`$C<ON#QJ#E,#D;6ZGU[U<8
M\J?-87Q2ZFEX?OKZX2\AN;M99+>?RP9%4,P\M&YV@#JQ[5G5C%6:6XX[M/H7
M-5U4:5:+//9BX#.(PL.-Q)Z=2!^M1"'.[)CE+E1%IVKV&I2/$EG-%,HR4*8X
M]01P>O8T3IRCJ"FWH/U&\2TM<02R"XD.R)'S@MZGV`R3["B,;O78<I..Q@+=
M--$MM:R2?91DR76<-,2<G9]222P_#U&S5G=[]NW]=OO(BN966W?^OZ[$R[4B
M6*-1'$GW5'0>I]S[TM7JS6*25D,.7X4X7UHV+2%)6-/0"D-Z`@,GS-PO9?\`
M&JV)$9VD;:AP!U;TI#%5<#9$.>Y-`@0!,A3D]V-`QF3*2L?RH/O-3`K%U.J1
MQHJ!4A;&[OEA_P#$U5O=(^W\BV`W_/,_\!-0:`3CJQ'^\*5@*_\`9]KN+I;1
M*YQ\\7R-QTY'-5SRVN0Z<7T'HEQ;X\B_NX0/X2PD!^I8$_K1=/=(7L[;-_UZ
MD\>J:K&`&FM;H#'RNAC)^IRW\JEQ@^Z%RS74L1ZY-'Q/I39[M;2@J/7J0?TI
M>S71D^\MT3IXDL",23SVWK]HB*J._5@`?SI>RETU%S);Z%NWO+6Y02P2VTJ'
MHR';G\14.+CHT6I7V+:R,HRHE`]5<,/UJ;%7'_:6`PT@(])$(_6E8+D;")^3
M;(?>)J+!<9NC3[MQ+#[.,C]:=@)%><C*R12C\J=@%,DF/WELQ'M@T`1%K4'Y
MHS&?]TK1J&HY0C@B*Y;Z;@U`M44_#T,<-@Q`)V3RH,]6(D8?TJJKN_N_(B&U
MBQJ^KP:5:F:X)))PJ(,LQ]`.^!S]!2ITW-V0YS45=FKX+N$N8-7:-]ZK?E,^
MXBC!_7(KW,)%QI*YY&*:=5V.GKJ.8*`"@`H`*`$H`*`"@`H`*`"@`H`*`*]W
M86=^@2\M(+A1T$L8<?K0!G-X5TH-NACEMV["&=U4?\!SM_2L94*<MXFL:U2.
MS.*U[3QIOB2:*.62;S+>*0F0C.<N.P']VO/Q-.-*RCL>GA)RFFV5,L/X1^=<
MAW$,ME:SS>9+:H9.!Y@&&'_`AS5*4DK$N$7JT-:QB7RP)[DHCAPLDI?D=.6R
M?UI\WD3[-(>S74=[%=V<\:2(CH5=20P)4]01CE1Z]:2LU:02@VTT1,\E_>RM
MJA,DT6%2W4_N@AYW'NV2#P<#Y<8.,U7PQ7(9*'-)\Y.[L26:HV-A%4N,OP.P
MI7*0]F"X`&3V%%AC=@^](>1^0I[`-W&7@?+'Z^M`ARY887Y8AW]?I0(4L%3K
MLC'YFF&Q&/G7<^4B[#NU`Q<M(0B+M4<8';_Z]&P$/EF/5;A5`<QQHCX/*MRQ
M!_`J?QJK^ZB$[R=B;*#JK)[[?\*DL>KY^[)GZ-_C0`C+Z@?BO]10,%..!D_[
MK9_G2`"?4X_WDH&(%!Z!3_NMB@!>G7>/PS2L!7DL[6>3S'AA>3&-Y7##\>M4
MI26B9#A%[H=';O`VZ&XN8V]?.,GZ-FDW?=(7LTMB?[9J,0_<Z@<_]-XMX_3;
M1:/5"<'T?]?@._M74E)W6MK.!GYE<HQ].,?^S4<D.Y-IHL1^(ECR+BRNX1VP
MOF9_!=WZU/LNS7]>HKVW3_KT)H]:TF>0(+J!9?[CX#^G0'-)TYKH"G':YH)(
M`<))SZ++D_D:S+'F60=78?[\>?Y4:`,^20\Q0R'_`&3@T!L4(+Z/3+?4&E#[
M;>?Y55=S?/@@`>I9B*T<7-JW]6,N;EN8-UJ!\1)9J83"J1,;G8Y^5V7`16^A
M))[9'K6ZC[*_X"C>K:_S._\``,4<6ASK$@1/M+``=.%4?TKU</?V:N>7B;*J
MTCJJW.<*`"@`H`*`$H`*`"@`H`*`"@`H`*`"@`H`\^\81N/%'F*!AK.)>?9Y
M/\:\_&KX3T\!]KY&.!+C[JX^M>>>E<3<XZI^1HL-"F0!>0P_"D`W>A]*-0*M
M\AB"7D0):$'<HYW)W'UXR/ICO5Q?V3.:M[RZ%B/YU5\@@C(P>*@I"M)@[5Y;
M^5-(8H"QJ68\]S1Z`,*F3YI.$'04;#'?>7<W$0[>M`A))0J[GX'9:8AF"</,
M.?X8_P#&F,$62>0=23P`O]/\:-$!NV5@EM&)92!C\A[#_&L)2OHB6S"L;6XO
M=2U&;RP#.R7"+C!"$;%].T8_.MYM1BEVT_K[S.D]7?KK_7W%M[.XAZHX^N:S
MYDS<A9&/WHPWU7/\JH+#,*.`"I_V6_I0*PI!Q_K/P=:!@-XZ*I_W6H$-+#^-
M&'U7/\J!@KIT1P/8-C]*`N/RW?G_`'ES_*@!,C^Z/^`MBBPQ<X_C=?\`>7/\
MJ+`)][IY;?0X-`"XV]5=?IS0`QU25"CE'4_PN*%=;":3W(!IUO&,0P&$>EO(
M8P><_P`)%5SR>_XD>RCT5O30>AN[?_5:A<(!T5U5EZ_0$_G2]U[H7LVMF3QZ
MIJJX#_9+H=^#'C\/FS^=)P@^Z_'_`")M-=G^'^90O;VZO=0BMUM&MQ,(WE9B
MI4"*0-\N&SDEL<@?I6D(QC&][_\`!1FU)S2M;_@%V*&*V@6*%!'&O`51TJ&V
MW=G2DHJR.[\#(%\,(X/^LGF;\I&']*]FA_#1X.(_BR.DK8P"@`H`*`"@!*`"
M@`H`*`"@`H`*`"@`H`*`."\;!UU^U*M@/;']&_\`LJX,:M$>C@'K)&&JR=-X
M_*O.T/4$*SC/W2*-!BYE5<F(_AS0`GFJ1AD(]B*`&[8L\$`^QI:C*EHK02RV
M*GY$PZ$]D/;\""/IBM):I2,HZ-Q+9V0K@#)_4U&Y8W&/GD.3V'I1Y(-AV`!O
ME_X"E&P#))"""PRW\*#M0`W'E'>Y#S=AV44PV'V\$EQ)P"Q/KQD?T%#=@-^T
MLX[9`[<DCZ%OIZ"L6[D-D=S9ZEKMM<0Z9'&T2J4EED.%/K&GJ>Q/0?7IV8;"
MRE[[T['%7Q"C[J$M+A)=7$J[3'-;D$.IR"C=".Q&\CFN2<7&/*]TSIC)-IKJ
MC6&QN%7_`+]R9_0UCJC4CD@A;[^/^VD?]10FT%R!M,MY1Q&#[QR?T-4IM%7*
MDFBHI^5W3V92/U%6J@7*KZ/,?N%)#_LD'_Z]4JB'=%:2RN8>J.OUS_\`7JN9
M,"%E<\,@;ZKG^5/0"/:BG&PJ?]EL?I3`7D<>:0/1UI``#_PA&_W6Q1H`%CT>
M-OQ`-,6HBNG\+8/L2/TH"X_<<=21[J#_`"I!<3Y<_=`/^RV/TH'<=R.C./J,
MT`)DDX_=M^AHL!7MQOU*X?&!&JQ?0\L?T9?RJWI%(S6LFR]%"]S,$0=?TK-N
MRN:'>>#X3;^&XHC_``SW'_HYZ]RC_#CZ'SU;6I+U-VM3(*`"@`H`*`$H`*`"
M@`H`*`"@`H`*`"@`H`X;QYL_M320XX,,_(^L5<6,^%,[\#\;7D<Z%AP<.R_C
M7F'K`$`;Y+@CZT:`2[9<<2@_44#N"F52=RAO3F@&0N5S\\)_*@"I,8H[JWFB
M.'),1!/&#S_-0/QJEJFB):-,M<1]?FD-24+]T@M\TAZ`=J`M8C9]K8'SRGH!
MVIV`:?W.23NFQR>RT;AL26EH]P_(XZG=V]S_`(4I2L(Z&WMH[:/D<]<'O[G_
M``K%NY+9:T[3IM>;S69HM-[R`X:?V0]E_P!KOV]:]+#83[=3[CSJ^)M[L#L(
M((K:!(((UBBC4*B(,!0.P%>H>><YJOA:2;65U73IHXIBC)+#(#L<DK\P(Y4X
M0#H<_GGFK8>-5=F;T:[I/N49+'6X!B73!/CG-O,K@?\`?>T_D*X)8":^%G;'
M&0>ZL59-22U_X^4GLP/XIXGB7\R-IKGEA:L=XF\<13EM(EBNHKA0\<L<RGHV
M%;]1BL'%K<V3OL3K,$XRR?1_Z-4V"X\R!A\V&'^W'_44K!<`5/"`'_KG)_0T
MAW&/'&WWT_[[CS^HHNT-,KMI]O+]U%_X`_\`0U:FT45I],M8%B'D3O)*Q4*C
MA?3'`!SUJ:E=PLDKMG11H^UNV[)#;W2;6R\LR([[L@[)E.QAU4G;U&1^=*IB
M94K77X[/L72P\:M[.WRW7??8J>59#[L=R/\`MN/_`(FL?KW]TV^H?WOP_P""
M+Y=EC#0S-]95_P#B:7U[^[^(_J'][\/^"--OI_:WG'TF`_\`9:?UY_R_B+ZA
M_>_#_@@(+,?P7./0S+_\11]>_N_B']G_`-[\/^"17L$<)@-NI"O'N(=^<[B.
MP'I7;2J>T@I'!5INE-QN5=[#AD8#\&%:F>I#IO[R!Y%&3+*[9]1G"_H!53T=
MB8;7.LL;,6=OO;_6-U/I7+*7,[%-G1>%9!-X:LY@01+ND!'0@N2#^M?1TU:"
M7D?/5'>;?F;-:$!0`4`%`!0`E`!0`4`%`!0`4`%`!0`4`%`'%>/0PN-+=!E\
M2J/QV'^E<>+_`(?S.[`_Q'Z'+J\^/FA_(UYAZXN_^_"?RI#`R1XY!'Z4`()(
MSP)2/QH$*&P>)0?K0,JZIN_LZ=\*S1KYBXZY7YA^HJX?$D9U-(MEGY4SM.Y^
M[=A4%D6]G8I!RW\3GM3#<`5B&V(Y8_>?KGZ4]POV+%I9-.X)!"Y^N/\`$U,I
M6%L;8\BP@W,514[D\+_B:R2<G9$-I*[-+3M!EU-_.U*)H[('*V[\--[N.R_[
M/?OQQ7K8;"J'O3W/,KXGF]V&QUH`4``8`Z`5WG"%`!0`4`%`&?=:#I-XYDN-
M.MWE/63RP'_[Z'/ZTG%/=%)N.QGR>$K5<_9+V]M1_=67S!G_`(&&/ZUSRPM*
M70VCB:L>I3D\.:M#\T%W9W/HLD;0G_OI2V?RKGE@(_99O'&R7Q(K26>KQ';-
MI,C@=7AE21?P#$-^E<\L#46VIM'%TWOH027#6J[IH;BW3^])#)&H_'&*PEAJ
MJWB;+$4WU%@U&WND#13Q3+TR"KC]*YW!QT:-XR3U1>BN!`R3!$PB3-R#_=&!
MSTR2*AR]FT^R?Y?YG52C[2#CW<?S_P`C.N(E@LY5DVAFD4;4/R@[<YY[\XKB
MG%1@[]U^5ST82<YIKL]]][?\$S*Y3M"@`H`*`);NR>Y@M'4KQ$1@D?WV]:]C
M"RY:2/#Q?\9_UT,ZYM)[*"2:2-@D:EB1GH*ZXR4G8Y&TE<T/#>G-#86SW`(*
M1J,'U`J*T[R=A1TBD;<-I)KEV;9"R6<9Q<2KQG_IFI]3W(Z#W(QTX/#<SYY;
M'#B<1RKDCN=C'&D,211(J1H`JJHP%`Z`#M7LGECJ`"@`H`*`"@!*`"@`H`*`
M"@`H`*`"@`H`*`..^(*8M-,F#%2+HIP,]8W/_LM<N*5Z9UX/2J<>DS@8$P_X
M$N*\NQ[1.)I2H'R-]#2`#*XSF(D>QS2&,+Q8^:,@^ZT68"8M7&3@?I0*PR2S
M@D5EW'##!&::;0-)JQ5L/,N-.M@?D01+O;WQS53TDR8:Q398+9410C"?S_\`
MK4DBFR[96!E()!VGTXS]/05$I6$:[-':1`*"3PH"#))/`51W.:B,93E9&<I*
M*NS=T;P^R2)?:FJFX7F&`<K![^[^_0=!W)]NAAXT5?J>16KNJ[=#HJZ3F"@`
MH`*`"@`H`*`"@`H`*`"@"C>:+IFH.7O-/MYI,8WO&"P^C=12:3T8TVMCF-?L
M+?25A@LU=(Y-S,&D9^?E[L3@<#CI7S6;I0G%1TT/J<E;G"3EK9F+O;R]F?ES
MG'O7B7=K'OV5[FW;:';6EBFI:]=&RM&_U<8&99?H.W^>G6O5P^7KE]KB':/X
MGD8C,7S^RPRYI=^B&GQ/86_RZ5X:MP@Z27AWL?P[?G6[Q>$HZ4Z:^9@L%BZV
MM6J_EH+_`,)6TAQ>^'M,G0\$1IL;\#SBI68T9:3IHK^S*L/X=5KYDT>G:-KX
M(T:1[&_`)^QW!RK_`.ZW^?H*IX7#8I7P[M+L2L7BL&[8A<T>Z(!'/:V\4$R-
M%(@(='C)P=QK.%.5.*A)6:_S)KU(5:CG!W3,[6%632IXA'&3*!%\I_O$+T_&
MMJ>DDSFG\+1?1)[^Z33K-MCD!I90/]3'Z_[QP0!ZY/0&ML-A_:RN]D<^(K>R
M5EN=E9VD%A:16MLFR&(84?U)[D]2>YKW$K:(\AN^K)Z8@H`*`"@`H`*`$H`*
M`"@`H`*`"@`H`*`"@`H`Y?QO;FXLM-56V[;S.3V_=2#^M<V*TI-G3A=*J.;&
MEW&/E:-QCZ5XO.>W<:^FW"_>M@WTQ34D%T0FS*'FWD3Z9I\PR/RMO25TQV89
MHN/T`P.1G,;#W%`$#P9ZP#_@)IIA8S]/+2:9:*HVKY2MCTR,Y/\`A6L]),R@
M_<1NV.G%R"Z^^#W]S_A6,I]BC2DF6`)%$KR22':B(/GE/H!Z?H!R<#FIITY5
M)6B9SJ1IJ\CHM$T`VDBWNH%)+W'R*O*0`]E]3V+?@,#.?;H4(T5IN>/6K2JO
M78WJZ#`*`"@`H`*`"@`H`*`"@`H`*`"@`H`Y3QA_KK3_`'6_I7S6=?Q(>A]5
MD7\.?J5/#MG;9N=5U``V-@F]E/\`&W\*_P"?;UKFR[#QG)U:GPQ_,ZLRQ$H1
M5&E\4OR*2KJGB[6#</$99W^Z@^Y"G8>P_G16J5L;5Y8%4H4,OHWF[?J-U33)
M]'OA9W13SM@DPASP21_2N3$8:IAI<LSJPV*IXF/-3+NF^%M6U.(2PV^R(]'D
M.T'Z=S6M#`5ZRYHK3S,:^98?#OED]>R$U3POJFCQ"YFC!C0@^;"V=A['U'UJ
MZN"Q.%]_MU1%',,+BG[-;OHRY)!K&O6\&HQO:O+Y?ENLNY-Q4D;MP!ZC'&*]
MBA!XVDJLG9[?<>%BFL%6=**TW^\R=3TC7Y84MUTLM)YT3"19U,8Q(IR<G=C`
M]*N."G&6^AA+%P<=%J=II&EQ:39^2K>9*YWS2D8,C]S_`$`[``5Z<(*$>6)Y
M\Y.;YF:%60%`!0`4`%`!0`4`)0`4`%`!0`4`%`!0`4`%`!0!@>+MJZ;:NXRB
MW2;N,\'*_P!:YL2KT9&^&=JJ,B**R?[I`/LV*\!MGM-M%@6F,>7<./QS4W'<
MD$-PGW9$;_>6E<>@C12$?/;QM]#1<"J]I`22]F5]P/\`"JYAW90U""R@L+B<
M"1&CC9NAXP,U<&W)(4I-)LIZ5I?V>VB60`&-`#GHN!^IK2<[O0F.B2-%I'>5
M+.TA,L\G*1@X)]68]E'<_AR<"G1HRJNR,ZM6-)79U.C:''I@:>9Q/?2##RXP
M%']U1V'ZGOVQ[E*E&E&T3QZE651W9K5J9!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!RGC#_76G^ZW]*^:SK^)'T/JLB_AS]2K?9M_A]91)Q]MO&9_]H+D?S44D
M_99>K?:95O:YD[_97]?F:/A?Q/)%=:=HUMID4*N^)YRV2_7H/7IR3^%=&7XN
MFE&C!:O<YLRP51N=><KI;%+Q[_R.7_;FG_H35CG/Q1-\C_AR]2G/XE\1WL-M
M8PWSQH@V[H5Q+(>P)_P_6L8YI6<%!;F[RK#QFZCV_!':WUY+I'P\F.N3[[IK
M=X\.1N=FR%7W/(S]#7O0E)8?]]O;4^=<82Q=L/M<R_"&_P#X1NVW_>^;/YUE
MEMO8^[M=FN:W^L:]D;E>B>6%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`8?BUO+\/NP"Y%Q;XW=!F9!_6L,0KTI>AM0TJ1,16+<O;*X]5(-?/GMC
MU-M@962(_B*3#4F79CY+PCV)!I6&3`3@?+*C?48J;(8TRW2]8%;_`'6HL@,W
M5IFGBAMI(FC665=Q([+\V/QVX_&M*>C;1$NQ'&+B^NA96,8:8#))^Y"O]YC_
M`"'4_3)'30P\JK\C&M7C27F=AI.D0:3`RQDR3R8,LS_><_T`[`<#\Z]N$(TU
MRQ/(G-S=Y&A5D!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`<IXP_UUI_NM_2O
MF<Z_B1]#ZK(OX<_4KR_Z9\/XF3EM/O#O'HK9Y_-A2M[7+U;[++O[+,G?[2_K
M\BYX4L-,#P:G=:K%;S02G$+NJYX]S[U>68:#2KN6JZ&>:XJHKT(QNFMQ_CJ/
M2YF.LV^J0S7`5(!!'(K9&X\\'/>NO,J$:L.=/5')E->=&?LG'1]3>T-/#NEV
M,4D%[9)>/&"TDLRE@2/3/'T&*Z,)AZ%&"E&U[;G+C,1B:\W&=^5/8Q-8T/1K
MYY=1U/Q7]KDA5G5/-CVJ`,X50:*]!5EK,K#8F=%I1I?F3>$I#+X<MY"-NXL<
M?B:,MCR4.7S8LUES8B_DC;KT3R@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@"AK.GG5-+EM%=49F1U++D95@PR/3(J)QYHN/<J,N62?8Y2\T368K
M:95T])'92$:SN<$''4AMN/P)KS7@9)Z.YZ"QD6K-6*GV/4-!TNPN]2O7MUFF
M$<L4D@D$2^6YRSG)W%@O0X&<<]:=7"J-)RM=DTL0Y5$NAH1S"9`RR6\RL,@X
MZUYFQZ)F+K4'G.DFFSQA/,)DB(8!4)!8A3D#CJ1CFMHT)27NZF3K*&CT-8RI
M$#F66+C^,9%8)7-;F7I<5WXFU0S12.MI%E%G"#"(<$X]7;`(_NK@GK@^C0PO
M-\6QQ5L1R_#N=YI^G6VEVHM[6/:F=S$G+.W<D]S7JQBHJR/-;<G=EJF(*`"F
M(*`"@`H`*`"@`H`*`*T5_;S7L]G&[&>WQY@V,`N0".<8Z$=_7T-!3BTDQ)]2
ML[6\AM9YA'-/_JPRD!NV`>F<X&,]QZBDW;<%%M70Z:_L[>;R9KN"*7:&V/(`
M<'(!P>W!_*F*SM<:^J:?$JM)?6Z*R"0%I5`*GHW7IP>:5U:_0?*[VL.>_LXY
M_(>[@67<%V&0!LG&!CU.1^=#TW%9COM=M]H^S_:(O/\`^>>\;NF>G7IS3V`A
MOM+M-1*&YC+%,XPQ%<>(P5+$M.IT.S#8ZMA4U3ZE'28](+ZE96$C-D>5=1'=
MCJR]QUR&Y'^%*E@Z5%.G&^NYI7QE>JXSG:ZV_`IKHWANXU.33_+WWD2[F0[N
M!\O?I_$OYUBLMH1=DVOF;/,\4US.WW?UV$U#1/#.D0+<7D(AC+8#88\X)[>P
M-.6744FVW;U"&98F3]U+[D37'AOPY;LOVF.&(OG'F28SCKUIK+:*6C?WD_VK
MB'K9?</C\)Z#+&LD=JCHX#*RMD$'H0:%EU%[-_>']J8A:67W&O9V<%C;+;VZ
M;(US@9S771HQH0Y(;'#7KSQ$^>>Y/6Q@%`!0`4`07=Y!86S7%R^R)2`6P3C)
M`'3W(H&DWL5GUO3HUL6:XP+X`V_R-\^2H';C[Z]<=:GF7+S=/\R_9RNUV_K]
M#0JC,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`]J`,FY\,Z+=,6?3HHY#UDA
MS$Y^K)@U$H1E\2*C.4?A=B)/#%A:Z'J&F6*F#[;'(CS,2[Y8'DDG)QN.!FFH
MI*R!R;=V9$WA35+YA97E]%_9S?ZYX25DD7^X`1\H/<[CQD=\CBIX*,)\U[G7
M/%RE'E2L=9:VL%C:QVUM$L4,8PJ*.!7=L<9-0`4`%`!0`4Q!0`4`%`!0`4`%
M`'"Z7:WT=_XIMK5UAO'E#(N\!L&1W)'H2DB_3<.E0DU-OR_S.NK)-1_KHE^:
M8:S%>RZ=9:8LD\6IR7"N@DG,K#]UMW[E'R@.2?P8@#&!,D^1KJ_S%3<5)RMI
M_P`&_?M_D:_B#2YKR^CEL['=,T?E271925CR<JJEL;L,WS8Z,0#SD:6Z]3.-
M3EC8PKCPQJ*75\]K:2F&:-1&'F1G)#1$[B6P/]4<8X`91QR!-K6:Z)FOM8\J
M3_X;?_/\RE%X*UF#2Y=/\B(LSH`R2#R\8E!/.&Q^]&>,_*>O&<_9M0:\DC25
M>#J<W_#]/\C:T+2_$.F7$(:*/,DO^ERNRMO4`<[OO'_EH1[LN0,M6C3NVOZ1
MA.4)-VVZ?U]W]6+_`(RTF\U6QMDL8O-F25L@N`H4HPR03@\[1T)Y/8FG)-Q:
M0J,XQOS>7YK^OZ1BV6D>)++Q(;BV@DALI9MTFZ5"2IF).[DD_(Q]>O'-1)2O
M=>7_``?P-'*DX:[_`/`_S'ZWI/B0>)KB_P!(A*H^<2+(@)Q&@`P3TW+TZ<<T
MZBE]GL_OZ!"5)QM/R[]W?\"#4=#\1W5M#9?9WGCCR1/-/EF.PCYE+L.I(XSP
M.O)%.:;NEV8HS@FY?UOT_I!#X>\0+_I%Y"UW?>6H$DMPCH/X74HP[JSGKCD<
M<FBVMV.52&T=-_\`-:_=_5B."VUL7)\-0:G.OV5,M)&3NQY:$8)8$@9"#!'+
M$GV2O&T?3\-_T*<H7]HUOK^>GZZ]-"Q<:3X@NM7LFGL6:WMF!,GV@%F`D4]W
M.UBJY^7`![\`@DF]/3\S.+A&#UU_X#_7S^18ET[Q28G/VBY\[>JXCE78Z[LE
MLE@5SR,`=`!@9-7U)3A^?_`,Z'3/'!95EFND5XMKL+A&();!(&X<[<]"/J#S
M6<>?2_E_P?Z^XV<J"U7?\+?Y_P!6.AB35H=(UD7D;Q%;9A!+]I.YL!_FR7(0
M_=/8#/4XXT7Q:F$%'FC;OV]/Z_0Y9E\276IO;Z=?7EP8HV8XN!M4E%P"V=I^
M;=CDG`]CC*7,M%O9_?I8VC[+DO)=OS=_PW)FTCQG.'AN!-)`[1$J]PC`XY;J
M>/F`_P#U5:YE+RO^%O\`/^K`Y44M-]>_R_`@D\,^+EM8&(,UQ`A6("9<1X=2
MNT$X'&!Q_=^E0HR44O3\-RU4HN797_3_`#/0=$6^3284U+/VI2X;)!.-QV\C
MK\N/Z\U<+VU..5K^[Y%^K("@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MI`%`!0`4`%`!0`4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
.`*`"@`H`*`"@`H`__]D`
`





#End
