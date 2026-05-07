#Version 8
#BeginDescription
Consumes beamcuts creates several dimrequests

version  value="1.11" date="30jan14" author="th@hsbCAD.de"
SeatCut  and SimpleHousing added, debug methods added





#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes beamcuts creates several dimrequests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// History
///<version  value="1.11" date="30jan14" author="th@hsbCAD.de"> SeatCut and SimpleHousing added, debug methods added</version>
///<version  value="1.9" date="16aug13" author="th@hsbCAD.de"> HouseRotated enhanced</version>
///<version  value="1.8" date="14aug13" author="th@hsbCAD.de"> ClosedBirdsmouth and HouseRotated fixed</version>
///<version  value="1.7" date="14aug13" author="th@hsbCAD.de"> ClosedBirdsmouth on beam face and Birdsmouth added </version>
///<version  value="1.6" date="06aug13" author="th@hsbCAD.de"> JapaneseHipCut added </version>
///<version  value="1.5" date="01aug13" author="th@hsbCAD.de"> ClosedBirdsmouth, OpenSeatCut and DiagonalSeatCut added </version>
///<version  value="1.4" date="24jul13" author="th@hsbCAD.de"> perpendicular slot added </version>
///<version  value="1.3" date="24jul13" author="th@hsbCAD.de"> japanese hip cut added </version>
///<version  value="1.2" date="16jul13" author="th@hsbCAD.de"> bugfixes </version>
///<version  value="1.1" date="05jun13" author="th@hsbCAD.de"> initial </version>
///<version  value="1.0" date="04jun13" author="th@hsbCAD.de"> initial </version>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int bDebug;//_ThisInst.color();// 1 = count beamcuts
	String sToolTypes[] = {"AnalysedBeamCut", "AnalysedSlot"};	
	
// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint();
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeLength","StereotypeDepth","StereotypeWidth","StereotypeAngular","DimStyleDepth","DimStyleWidth","DimStyleLength"};
	String sCustomMapTypes[] = { "string","string","string","string","string","string","string"};

// on MapIO
	if (_bOnMapIO)
	{
	// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sDummies[] = {""}; 
	// STEREOTYPES
		PropString DummyStereo(50,sDummies,T("|Stereotypes|"));
		DummyStereo.setReadOnly(true);
		
		PropString StereotypeLength(0,"SlotRabbet","   " +T("|Length|"));
		StereotypeLength.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Length|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
		PropString StereotypeDepth(1,"Schnitt","   " +T("|Depth|"));
		StereotypeDepth.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Depth|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
		PropString StereotypeWidth(2,"Schnitt","   " +T("|Width|"));
		StereotypeWidth.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Width|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));

		PropString StereotypeAngular(3,"Angular","   " +T("|Angular|"));
		StereotypeAngular.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|angular dimensions|") + ". " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));


	// DIMSTYLES
		PropString DummyDimstyles(51,sDummies,T("|Dimstyles|"));
		DummyDimstyles.setReadOnly(true);
		
		PropString DimStyleLength(6,_DimStyles,"   " + T("|Length|") + " " );
		DimStyleLength.setDescription(T("|Specifies the Dimstyle for the|") + " "  + T("|individual Dimensioning of the|") + " " + T("|Length|"));
		
		PropString DimStyleDepth(4,_DimStyles,"   " + T("|Depth|") + " " );
		DimStyleDepth.setDescription(T("|Specifies the Dimstyle for the|") + " "  + T("|individual Dimensioning of the|") + " " + T("|Depth|"));

		PropString DimStyleWidth(5,_DimStyles,"   " + T("|Width|") + " ");
		DimStyleWidth.setDescription(T("|Specifies the Dimstyle for the|") + " "  + T("|individual Dimensioning of the|") + " " + T("|Width|"));

	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));
		
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],"SlotRabbet");
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],"Schnitt");
		if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],"Schnitt");
		// [3] DimStyleDepth
		// [4] DimStyleWidth

	// find value in _Map, if found, change the property values
		int nInd=0;	
		//ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		StereotypeLength.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		StereotypeDepth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());		
		StereotypeWidth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());	
		StereotypeAngular.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());			
		DimStyleDepth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		DimStyleWidth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		DimStyleLength.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		//DimAnglesOffset.set(_Map.getString(sCustomMapSettings[13]).atof());
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		
		// interpret the properties, and fill _Map
		nInd=0;
		// by checking the index default values will not be written to _Map
													//_Map.setString(sCustomMapSettings[0],sArChainContentDrill.find(ChainContentDrill));	
		//if (SegmentToArcLength>=0)				_Map.setString(sCustomMapSettings[4],SegmentToArcLength);	
													_Map.setString(sCustomMapSettings[nInd++],StereotypeLength.trimLeft().trimRight());
													_Map.setString(sCustomMapSettings[nInd++],StereotypeDepth.trimLeft().trimRight());
													_Map.setString(sCustomMapSettings[nInd++],StereotypeWidth.trimLeft().trimRight());
													_Map.setString(sCustomMapSettings[nInd++],StereotypeAngular.trimLeft().trimRight());
		if (_DimStyles.find(DimStyleDepth)>-1)		_Map.setString(sCustomMapSettings[nInd++],DimStyleDepth);
		if (_DimStyles.find(DimStyleWidth)>-1)		_Map.setString(sCustomMapSettings[nInd++],DimStyleWidth);
		if (_DimStyles.find(DimStyleLength)>-1)	_Map.setString(sCustomMapSettings[nInd++],DimStyleLength);
		return;
	}
	
// add debug command
// add trigger	
	String sTriggerDialog = T("|Show Dialog|");
	addRecalcTrigger(_kContext, sTriggerDialog);		
	if (_bOnRecalc && _kExecuteKey==sTriggerDialog)
	{
		Map mapIO=_Map;
		TslInst().callMapIO(scriptName(), mapIO);
		_Map = mapIO;
	}




// the genBeam
	Beam bm= _Beam0; // would be valid if added to a beam in the drawing
	GenBeam gb;
	if (bm.bIsValid())gb = bm;
	if (!gb.bIsValid() && _Entity.length()>0)
		gb= (GenBeam)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the GenBeam
	else
	{
		bDebug =TRUE;
	}
	
	
		
	if (!gb.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No genBeam found. !Instance erased.|"));
		eraseInstance();
		return;
	}
	else if (bDebug==1)
		reportMessage("\n"+scriptName() +": " + T("|executing...|"));

// declare the map of options
	Map mapOption;
	
// append user defined map settings to the options map
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}



// properties
// stereotype definition
	String sStereotypeLength="*";
	sStereotypeLength= mapOption.getString(sCustomMapSettings[0]);
	String sStereotypeDepth="*";
	sStereotypeDepth= mapOption.getString(sCustomMapSettings[1]);
	String sStereotypeWidth="*";
	sStereotypeWidth= mapOption.getString(sCustomMapSettings[2]);

	String sStereotypeAngular="*";
	sStereotypeAngular= mapOption.getString(sCustomMapSettings[3]);


	String sDimStyleDepth= mapOption.getString(sCustomMapSettings[4]);
	if (sDimStyleDepth=="" && _DimStyles.length()>0) sDimStyleDepth=_DimStyles[0];
	String sDimStyleWidth= mapOption.getString(sCustomMapSettings[5]);
	if (sDimStyleWidth=="" && _DimStyles.length()>0) sDimStyleWidth=_DimStyles[0];	
	String sDimStyleLinear= mapOption.getString(sCustomMapSettings[6]);
	if (sDimStyleLinear=="" && _DimStyles.length()>0) sDimStyleLinear=_DimStyles[0];	
	
	Display dp(1);
	dp.textHeight(U(10));
	if (bDebug)dp.draw(scriptName(),_Pt0,_XW,_YW,0,0);
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());

// collect some specific tools of this genBeam
	AnalysedTool tools[] = gb.analysedTools(_bOnDebug); // 2 means verbose reportNotice 
	//for (int t=0; t< tools.length();t++)
	//	reportMessage("\n      tool " +t + " of type " + tools[t].toolType()+ " / " + tools[t].toolSubType());	
	// collect potential drills
	AnalysedCut cuts[]= AnalysedCut().filterToolsOfToolType(tools);
	AnalysedBeamCut beamcuts[]=  AnalysedBeamCut().filterToolsOfToolType(tools); 
	AnalysedSlot slots[]=  AnalysedSlot ().filterToolsOfToolType(tools);

// remove drills
	for (int t=tools.length()-1; t>=0; t--)
		if (tools[t].toolType()=="AnalysedDrill")
			tools.removeAt(t);

// the genBeam and its dependencies
	Vector3d vx=gb.vecX(),vy=gb.vecY(),vz=gb.vecZ();		//vx.vis(ptCen,1);vy.vis(ptCen,3);vz.vis(ptCen,150);
	Point3d ptCen = gb.ptCen();
	Quader qdrGb = Quader(gb.ptCen(), gb.vecX(),gb.vecY(),gb.vecZ(),gb.solidLength(), gb.solidWidth(), gb.solidHeight(),0,0,0);
	Body bd = gb.realBody();
	Body bdCutEnvelope = gb.envelopeBody();
	for (int i=0;i<cuts.length();i++)
		bdCutEnvelope.addTool(Cut(cuts[i].ptOrg(),cuts[i].normal()),0);


// add debug functionality
// debug trigger	
	// this tsl loops all valid tools, if you want to debug just one type enter the index in debug mode
	String sToolTrigger = T("|Select Tool|");
	addRecalcTrigger(_kContext, sToolTrigger );
	if (_bOnRecalc && _kExecuteKey==sToolTrigger )
	{
		int n = getInt("\n0 = not set, 1=Beamcut, 2= Slot");
		if (n<1 && n>2) _Map.removeAt("debugTool",true);
		else _Map.setInt("debugTool",n);
	}		
	int nDebugToolType = _Map.getInt("debugTool"); // 1 = beamcut, 2=slot

// debug tool index trigger
	// this tsl loops all valid tools, if you want to debug just one enter the index in debug mode	
	String sToolIndexTrigger= T("|Select Toolindex|");
	addRecalcTrigger(_kContext, sToolIndexTrigger);
	if (_bOnRecalc && _kExecuteKey==sToolIndexTrigger)
	{
		int n = getInt("\ntype index(+1) of tool, 0 = all");
		if (n<0) _Map.removeAt("indexTool", true);
		else _Map.setInt("indexTool",n);
	}		
	int nIndexTool = _Map.getInt("indexTool");
	int nToolStart, nToolEnd=tools.length();	
	if (nIndexTool>0 && nIndexTool<=tools.length())
	{
		nToolStart=nIndexTool-1;
		nToolEnd=nToolStart+1;
	}


// view directions (front, top, side)
	Vector3d vxViews[]={vx,vx, vy};
	Vector3d vyViews[]={vz,vy,vz};
	

// in debug the entity color defines which view to process
	int nViewStart, nViewEnd=vxViews.length();
	if (bDebug)
	{
		nViewStart=_ThisInst.color();
		if (nViewStart>nViewEnd)nViewStart=0;
		nViewEnd=nViewStart+1;
	}

// loop views
	for (int v=nViewStart; v<nViewEnd; v++) 
	{
		//if(_bOnDebug && v!=1)continue;
		if (bDebug==1)reportMessage("\n   View " + v);
		PLine plOutline, plCutEnvelope; // the outline in viewing direction. required to achieve a contour where guidelines can snap to
		
		Vector3d vxView = vxViews[v];
		Vector3d vyView = vyViews[v];
		Vector3d vzView = vxView.crossProduct(vyView);

	// preset the standard dim direction to the view
		Vector3d vxDimline = vxView ;
		Vector3d vyDimline = vyView ;	

	// the bounding dimensions
		double dL = qdrGb.dD(vxView);		
		double dW = qdrGb.dD(vyView);
		double dH = qdrGb.dD(vzView);
			
		
	// the contour, remove all openings
		Plane pn (Plane(ptCen,vzView));
		PlaneProfile ppShadow = bd.shadowProfile(pn);
		PLine plRings[] =ppShadow .allRings();;
		int bIsOp[] = ppShadow .ringIsOpening();		
		ppShadow.removeAllRings();
		PLine plShadow;		
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r])
			{
				ppShadow.joinRing(plRings[r],_kAdd);	
				if(plShadow.area()<plRings[r].area())
					plShadow=plRings[r];
			}		
		//plShadow.vis(v);
		
		LineSeg segShadow = ppShadow.extentInDir(vxView);

	// the envelope contour with cuts
		PlaneProfile ppCutEnvelope = bdCutEnvelope.shadowProfile(pn);			
		plRings =ppCutEnvelope .allRings();;
		bIsOp = ppCutEnvelope .ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plCutEnvelope.area()<plRings[r].area())
				plCutEnvelope= plRings[r];
		//plCutEnvelope.vis(2);
				
	// get offseted outline
		PlaneProfile ppDimOutline = ppShadow;
		ppDimOutline.shrink(-U(5));
		plRings =ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];
		//plOutline.vis(v+80);

	// the ref points in x-direction
		Point3d ptsRefX[0];
		ptsRefX.append(segShadow.ptStart());
		ptsRefX.append(segShadow.ptEnd());
		ptsRefX = Line(ptCen,vxView).orderPoints(ptsRefX);

	// the ref points in y-direction
		Point3d ptsRefY[0];
		ptsRefY.append(segShadow.ptStart());
		ptsRefY.append(segShadow.ptEnd());
		ptsRefY = Line(ptCen,vyView).orderPoints(ptsRefY);

		

			
	// loop supported tools
		for (int t=nToolStart; t<nToolEnd; t++)
		{
		// preset the standard dim direction to the view
			vxDimline = vxView ;
			vyDimline = vyView ;
			
			Vector3d vecXPar = vxView;
			Vector3d vecXPerp = vyView;
			Vector3d vecYPar = vyView;
			Vector3d vecYPerp = -vxView;
	
		// the tool	
			AnalysedTool tool = tools[t];		
			String sToolType = tool.toolType();	
			String sSubType = tool.toolSubType();				

		// validate tool type
			int nToolType = sToolTypes.find(sToolType);
			if (nToolType<0 || (nDebugToolType>0 && nToolType!=nDebugToolType-1))
			{
				if (bDebug && (nToolType==0 || nToolType==1))reportMessage("\n      skipped tool " +t + " of type " + sToolType + " / " + sSubType);
				continue;
			}
			
			AnalysedBeamCut beamcut;
			AnalysedSlot slot;

			if (bDebug)reportMessage("\n      tool " +t + " of type " + sToolType + " / " + sSubType);
			Vector3d vecSide;
			Point3d ptOrg;
			CoordSys cs;
			double dX, dY, dZ;
			Quader qdr;
			Body bdC;
			if (nToolType==0)// beamcut
			{
				beamcut = (AnalysedBeamCut)tool;
				cs = beamcut.coordSys();
				ptOrg = beamcut.ptOrg();
				qdr = beamcut.quader();
				dX = qdr.dD(cs.vecX());
				dY = qdr.dD(cs.vecY());
				dZ = qdr.dD(cs.vecZ());
				vecSide = beamcut.vecSide();
				qdr = Quader(ptOrg, cs.vecX(),cs.vecY(), cs.vecZ(), dX, dY, dZ,0,0,0);
				bdC = beamcut.cuttingBody();
				bdC.intersectWith(bdCutEnvelope);				
				
			}
			else// slot
			{
				slot = (AnalysedSlot)tool;
				cs = slot.coordSys();
				ptOrg = slot.ptOrg();
				qdr = slot.quader();
				dX = qdr.dD(cs.vecX());
				dY = qdr.dD(cs.vecY());
				dZ = qdr.dD(cs.vecZ());
				vecSide = slot.vecSide();
				bdC = slot.cuttingBody();
				
			// the cuttingBody appears to be identical to the tool
				bdC.intersectWith(bdCutEnvelope);	
			}


		// declare lines in view directions
			Line lnX(ptOrg,vxView);
			Line lnY(ptOrg,vyView);
			
		// continue if vec side is par to viewZ
			//if (vecSide.isParallelTo(vzView))continue;
				
			bdC.vis(t);
			vecSide.vis(bdC.ptCen(),50);

		// get the cutEnvvelope quader
			Quader qdrBdc;
			{ 
				PlaneProfile pp = bdC.shadowProfile(Plane(bdC.ptCen(),qdr.vecD(vzView)));//	pp.vis(40);	
				LineSeg seg = pp.extentInDir(qdr.vecD(vecXPar));//seg.vis(2);				
				double dX = bdC.lengthInDirection(cs.vecX());
				double dY = bdC.lengthInDirection(cs.vecY());
				double dZ = bdC.lengthInDirection(cs.vecZ());	
				qdrBdc= Quader(seg.ptMid(), cs.vecX(), cs.vecY(), cs.vecZ(),dX,dY,dZ,0,0,0);	
				//qdrBdc.vis(4);	
			}

			
			if (bDebug){dp.color(t);	dp.draw(sSubType, bdC.ptCen(),_XW,_YW,0,0,_kDeviceX);}
			
			
		// collect free directions of a potential beamcut
			Vector3d vecFreeDirections[0], vecFreeTests[] = {cs.vecX(),cs.vecY(),cs.vecZ(),-cs.vecX(),-cs.vecY(),-cs.vecZ()};
			if (nToolType==0)
			{
				for (int i=0;i<vecFreeTests.length();i++)
				{
					Vector3d vecFree = vecFreeTests[i];
					if (beamcut.bIsFreeD(vecFree))
						vecFreeDirections.append(vecFree);		
				}
			}	
			
		// check some conditions of the tool 
			//is aligned with the view
			int bAlignedX = (cs.vecX().isParallelTo(vxView) || cs.vecY().isParallelTo(vxView) ||cs.vecZ().isPerpendicularTo(vxView));	
			//is located at beam end
			int bAtHead=vecSide.isParallelTo(vx);
			Vector3d vecDir = -vx;
			if (vx.dotProduct(ptOrg-ptCen)<0)vecDir*=-1;	//ptsRefX[0]
		
		
		// additionally test free directions for most aligned parallelism to vx
			for (int i=0;i<vecFreeDirections.length();i++)
			{
				Vector3d vec = qdrGb.vecD(vecFreeDirections[i]);		
				if (vec.isParallelTo(vx))
				{
					bAtHead=true;//vec.vis(_Pt0,2);
					break;
				}
			}
			
		// skip the length dim for slot alike beamcuts at beam end	
			int bSkipLength = bAtHead && vecFreeDirections.length()>1;
			
		// extreme points
			Point3d ptsExtreme[0];
			Point3d ptsDimX[0],ptsDimY[0];
			
					
		// flag if dimrequestPoint or chainDimension and other variables
			int bRequestChain, bRequestChains[2],bRequestPoints[2];
			Point3d ptLoc = ptOrg;
			String sStereotypeXY = sStereotypeLength;
			String sStereotypeX = sStereotypeLength;
			String sStereotypeY = sStereotypeWidth;
			
			int bVecSidePerp2vecZView=vecSide.isPerpendicularTo(vzView);
			int bVecDirPerp2vecZView=vecDir.isPerpendicularTo(vzView);
			
			if (sSubType == _kABCHouseRotated)
			{

			// show only if one face is parallel to view
				//if (!cs.vecX().isParallelTo(vzView) && !cs.vecY().isParallelTo(vzView) && !cs.vecZ().isParallelTo(vzView))continue;
				if (!(bVecSidePerp2vecZView && vecDir.isPerpendicularTo(vzView)) &&
				!(vecSide.isParallelTo(vzView) && vecDir.isPerpendicularTo(vzView)))continue;
							
				//cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);				

				vecXPar = qdr.vecD(vxView);
				vecXPerp = qdr.vecD(vyView);					
	

			// direction
				if (bAtHead && vecDir.dotProduct(vecXPar)<0)
					vecXPar*=-1;	
				if (vecXPerp.dotProduct(cs.vecZ())<0)
					vecXPerp*=-1;

				vecYPar = vecXPerp;
				vecYPerp = -vecXPar;	
				//if (bAtHead && vecSide.dotProduct(vecYPerp)<0)
				//	vecXPar*=-1;	

				vzView.vis(bdC.ptCen(),v);	
				vecXPar.vis(cs.ptOrg()+cs.vecX()*v*U(100),v);
				vecXPerp.vis(cs.ptOrg()+cs.vecX()*v*U(100),v);
				
			// collect dim points x and y
				ptsDimX.append(qdrBdc.pointAt(-1,-1,-1));
				ptsDimX.append(qdrBdc.pointAt(1,1,1));
				ptsDimX=pn.projectPoints(ptsDimX);
				ptsDimY=ptsDimX; 

			// set dim types
				bRequestPoints[0]=true; 
				bRequestChains[1]=true;	
				
				if (bAtHead && vecXPar.isParallelTo(cs.vecZ()))	
				{
				// x-dim
					bRequestChains[0]=true;
					bRequestPoints[0]=false;	
				// y-dim
					bRequestChains[1]=false;					
					bRequestPoints[1] =true;				
				} 

			// set default stereotypes
				sStereotypeX = sStereotypeLength;	
				sStereotypeY = sStereotypeDepth;

			// get intersecting test body if atHead
				Body bdTest = bd;
				if (bAtHead)
				{
					bdTest = Body(cs.ptOrg(), cs.vecX(), cs.vecY(), cs.vecZ(), U(50000), U(50000),dZ,0,0,0);
					bdTest.intersectWith(bd); bdTest.vis(3);
					if (bRequestPoints[0])
					{
						Point3d pts[] = bdTest.extremeVertices(vecXPar);
						pts = lnX.orderPoints(pts);
						if (pts.length()>0)
							ptsDimX.append(pts[0]);
					}
					else if (bRequestChains[0])
					{
						sStereotypeX = sStereotypeDepth;
					}
					if (bRequestPoints[1])
					{
						Point3d pts[] = bdTest.extremeVertices(vecYPar);
						pts = lnY.orderPoints(pts);
						if (pts.length()>0)
							ptsDimY.append(pts[0]);
						sStereotypeY = sStereotypeLength;	
					}
					else if (bRequestChains[1])
					{
						sStereotypeY = sStereotypeDepth;	
					}				
						
				}
				else
				{
					if (bRequestPoints[0]) ptsDimX.append(ptsRefX[0]);
					if (bRequestPoints[1]) ptsDimY.append(ptsRefY[0]);
				}
				
			// do not collect ref points if chain expresses depth	
				if (bRequestChains[0] && !(bAtHead && vecXPar.isParallelTo(cs.vecZ()))) 
				{
					ptsDimX.append(ptsRefX);
				}
				if (bRequestChains[1]) 
				{
					ptsDimY.append(ptsRefY);
				}		
						

			// collect x points not for head dim and not if unparallel to axis. Force Y to be a pointRequest
				if (bAtHead && (vecSide.isParallelTo(vzView) || !cs.vecZ().isPerpendicularTo(vzView)))
				{	
					ptsDimX.setLength(0);
					sStereotypeY = sStereotypeWidth;
					ptsDimY.append(ptsRefY);
				}
				
			// order X	
				//for (int z=0;z<ptsDimX.length();z++)	ptsDimX[z].vis(z);	
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);	
				
			// order Y
				ptsDimY=Line(_Pt0,vecYPar).orderPoints(ptsDimY);
				if (ptsDimY.length()>0)
				{
					Point3d ptRef = ptsDimY[ptsDimY.length()-1];
					vecYPerp.vis(ptRef,3);
					ptsDimY = Line (ptRef,vecYPar).projectPoints(ptsDimY);
				}							
			
				for (int z=0;z<ptsDimY.length();z++)
				{
					if (z==0)
						vecYPar.vis(ptsDimY[z],2);	
					else	
						ptsDimY[z].vis(z);	
				}	
			}			
			
			
		// test special case  _kABCReversedBirdsmouth intersceting another beamcut -> treated like a cut
			else if (bAtHead && (sSubType == _kABCReversedBirdsmouth))
			{	
				vecXPar = qdr.vecD(vxView);
				vecXPerp = qdr.vecD(vyView);	
								
				if (bDebug==1)reportMessage("\n      condition 2 hit " + sSubType );		
			// get the contact plane to the realBody
				Vector3d vecNormal = cs.vecZ();
				if (!vecNormal.isPerpendicularTo(vzView))continue;
				Plane pnContact(ptOrg-vecNormal*.5*dZ, vecNormal);
				pnContact.vis(3);
				
				PlaneProfile ppContact = bd.extractContactFaceInPlane(pnContact, dEps);
				//ppContact.vis(v);
				LineSeg segContact = ppContact.extentInDir(cs.vecY());

			// collect body points in plane	
				Point3d ptsPlane[] = {segContact.ptStart(), segContact.ptEnd()};
		
			// distinguish most aligned face
				Vector3d vecFace = qdrGb.vecD(vecNormal );
				
			// project all body points to shadow
				Point3d pts[0]; pts = ptsPlane;
				for (int p=0;p<pts.length();p++)
					pts[p] = pts[p].projectPoint(pn, 0);
		
			// dimpoints
				Point3d ptXLine1, ptXLine2, ptCenter;	
						
			// get most far out body point
				pts = Line(ptOrg,-vecFace).orderPoints(pts);
				if (pts.length()<1)continue;
				ptCenter= pts[0];
				ptCenter.vis(2);
				vecFace.vis(ptCenter,20);		

			// cuty y
				Vector3d vy1=vecNormal.crossProduct(vzView);
				if (vy1.dotProduct(vecFace)>0)
					vy1*=-1;
				vy1.vis(ptCenter,3);
				
				Vector3d vy2=vecFace.crossProduct(vzView);
				if (vy2.dotProduct(vy1)<0)vy2*=-1;
				vy2.vis(ptCenter,3);
					
			// calc the arc offset by text height			
				double dBeta = vy1.angleTo(vy2);
				if (abs(180-dBeta)<=dEps || abs(0-dBeta)<dEps)continue;
				double dA2 = dp.textLengthForStyle(dBeta+"°", sDimStyleLinear);
				
			// increase offset for non hips	
				//if (nCutSubtype!=0)
				dA2*=1.5;
								
				double dB = U(100);		
				ptXLine1 =  ptCenter+vy1*dB;
				ptXLine2 =  ptCenter+vy2*dB;
				double dA = Vector3d(ptXLine1-ptXLine2).length();
		
				double dOffset = dB;
				if (dA>0) 
				{
					dOffset=dB/dA*dA2;
					ptXLine1 =  ptCenter+vy1*dOffset;
					ptXLine2 =  ptCenter+vy2*dOffset;
				}

				ptXLine2 .vis(3);
				
			// add angular request
				DimRequestAngular dr(strParentKey, ptCenter, ptXLine1, ptXLine2, (ptXLine1+ptXLine2)/2); 
				dr.setStereotype(sStereotypeAngular);
				dr.addAllowedView(vzView,TRUE);//vView
				dr.vis(0);
				addDimRequest(dr);

			// add Y dimrequest point

			// dX dim, take ref whatever is closer to one of the extremes
				vecXPar = vyView;
				vecXPerp = vxView;
				if (vecNormal.dotProduct(vecXPerp)<0)vecXPerp*=-1;
				
				Point3d ptsDim[0]; ptsDim=pts;
				ptsDim.append(ptCen -.5*vecXPar *qdrGb.dD(vecXPar ));
				ptsDim.append(ptCen +.5*vecXPar *qdrGb.dD(vecXPar ));
					
				ptsDim = Line(ptOrg, vecXPar).orderPoints(ptsDim);		
	
				for (int p = 0; p < ptsDim.length();p++)
				{
				// snap to outline contour
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecXPar));
					ptNext = Line(pt,-vecXPerp).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];					
					
					pt.vis(v);
					
					DimRequestPoint drRB(strParentKey , pt, vecXPar, vecXPerp);//
					drRB.setStereotype(sStereotypeXY);//
					drRB.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
					
					if (p==0)
						drRB.setIsChainDimReferencePoint(true);	
					else
						drRB.setNodeTextCumm("<>");			
					drRB.vis(45); // visualize for debugging 
					addDimRequest(drRB); // append to shop draw engine collector	
				}				



			}//END if (bAtHead && (sSubType == _kABCReversedBirdsmouth))
	
			else if (sSubType == _kABCJapaneseHipCut)// && bVecSidePerp2vecZView
			{
				//cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				
			// redeclare the quader
				dX = bdC.lengthInDirection(cs.vecX());
				dY = bdC.lengthInDirection(cs.vecY());
				dZ = bdC.lengthInDirection(cs.vecZ());	
				PlaneProfile pp = bdC.shadowProfile(Plane(bdC.ptCen(),qdr.vecD(vzView)));	pp.vis(4);	
				qdr = Quader(pp.extentInDir(cs.vecX()).ptMid(), cs.vecX(), cs.vecY(), cs.vecZ(),dX,dY,dZ,0,0,0);	//qdr.vis(3);				

				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));

				vecXPar = cs.vecZ();
				vecXPerp = cs.vecX();
				
			// YX dim (width in top view)
				if (vecSide.isParallelTo(vzView))
				{
					vecXPar=cs.vecY();
					if (vecXPar.dotProduct(vyView)<0)vecXPar*=-1;
					vecXPerp=vecXPar.crossProduct(-vzView);
					if (vecXPerp.dotProduct(bdC.ptCen()-ptCen)<0)vecXPerp*=-1;
					
					bRequestPoints[0] = true;	
					ptsDimX.append(bd.extremeVertices(vecXPar));
				}
			// exclude view parallel dims	
				else if (!cs.vecX().isParallelTo(vzView) && !cs.vecY().isParallelTo(vzView) && !cs.vecZ().isParallelTo(vzView))
				{
					continue;
				}
			// XZ view	
				else
				{
					bRequestChains[0] = true;	
					if (vecXPerp.dotProduct(vyView)<0)vecXPerp*=-1;
				}				
				
			// collect dim points x and y
				sStereotypeX = sStereotypeWidth;	
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);
				//vecXPerp.vis(bdC.ptCen(),v+2);
			}// END IF 	kABCJapaneseHipCut
			
			else if (sSubType == _kABCDiagonalSeatCut)
			{
				//cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				vecXPar = cs.vecY();
				vecXPerp = cs.vecZ();
				
			// collect dim points x and y
				sStereotypeX = sStereotypeWidth;	
				bRequestPoints[0]=true;
				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));
				//ptsDimX=pn.projectPoints(ptsDimX);
				ptsDimY=ptsDimX; 
				ptsDimX.append(bd.extremeVertices(vecXPar));
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);		
				
				
			// request chain for y dim
				sStereotypeY = sStereotypeLength;				
				bRequestChains[1] = true;
				ptsDimY=Line(_Pt0,-vecXPerp).orderPoints(ptsDimY);	
			}
			else if (sSubType == _kABCOpenSeatCut && bVecSidePerp2vecZView)
			{
				//cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				vecXPar = cs.vecY();
				vecXPerp = cs.vecZ();
			
			// flip vecX to start/end
				if (vecXPar.dotProduct(cs.ptOrg()-ptCen)<0)
					vecXPar*=-1;	
				
				vecXPar.vis(cs.ptOrg(),10);
				vecXPerp.vis(cs.ptOrg(),3);
			
				if (vecXPar.isParallelTo(vzView) || vecXPerp.isParallelTo(vzView))continue;
				
			// collect dim points x and y
				sStereotypeX = sStereotypeWidth;	
				bRequestChains[0]=true;
				
				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));
				//ptsDimX=pn.projectPoints(ptsDimX);
				ptsDimY=ptsDimX; 
				
			// add closest extreme point
				Point3d pts[] = bd.extremeVertices(vecXPar);
				if (pts.length()>1)
				{
					Point3d pt = pts[0];
					if (abs(vecXPar.dotProduct(cs.ptOrg()-pt))>abs(vecXPar.dotProduct(cs.ptOrg()-pts[1])))	
						pt = pts[1];
					ptsDimX.append(pt);	
				}
				
				ptsDimX=Line(_Pt0,-vecXPar).orderPoints(ptsDimX);		
								
			// request chain for y dim
				sStereotypeY = sStereotypeDepth;				
				if (bAtHead)
				{
					bRequestPoints[1]=true;
					ptsDimY.append(bd.extremeVertices(vecXPerp));
				}
				else bRequestChains[1]=true;
				ptsDimY=Line(_Pt0,vecXPerp).orderPoints(ptsDimY);	
			}
			else if (sSubType == _kABCClosedBirdsmouth)
			{
				cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				if (bAtHead)
				{
					if (qdrGb.vecD(vecSide).isParallelTo(vzView) || cs.vecX().isPerpendicularTo(vzView))
					{
						//reportMessage("\ntrapped " + v);
						continue;
					}	
					vecXPar = cs.vecY();
					vecXPerp = cs.vecZ();

				// make sure vx points view up
					if (bAtHead && gb.vecD(vecXPar).isParallelTo(vyView) && !gb.vecD(vecXPar).isCodirectionalTo(vyView))
						vecXPar*=-1;					
					vecXPar.vis(cs.ptOrg(),4);	
					
				// X-Dim	
					sStereotypeX = sStereotypeWidth;	
					bRequestChains[0]=true;
					ptsDimX.append(qdrBdc.pointAt(-1,-1,-1));
					ptsDimX.append(qdrBdc.pointAt(1,1,1));
					ptsDimY=ptsDimX; 	
					
				// test against solid	
					Body bdTest = bd;
					bdTest = Body(cs.ptOrg(), cs.vecX(), cs.vecY(), cs.vecZ(), U(50000), U(50000),dZ,0,0,0);
					bdTest.intersectWith(bd); //bdTest.vis(2);				

					ptsDimX.append(bdTest.extremeVertices(vecXPar));
					ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);		
								
				// request chain for y dim
					sStereotypeY = sStereotypeDepth;				
					bRequestChains[1] = true;
					ptsDimY=Line(_Pt0,-vecXPerp).orderPoints(ptsDimY);

				}
			// END IF at Head
				else
				{
					if (!bVecSidePerp2vecZView || !cs.vecX().isParallelTo(vzView))continue;	
					
					vecXPar = vxView;
					vecXPerp = vecSide;

					sStereotypeX = sStereotypeLength;	
					bRequestPoints[0]=true;
										
				// the face plane
					Plane pnFace(ptCen+gb.vecD(vecSide)*.5*gb.dD(vecSide),vecSide);					
					Line lnX(ptOrg,vecXPar);

				// collect contacting points on inner face
					Plane pnInner (ptOrg-cs.vecZ()*.5*qdrBdc.dD(cs.vecZ()), cs.vecZ());
					PlaneProfile ppContact1 = bdC.extractContactFaceInPlane(pnFace, dEps);
					if (ppContact1.area()>pow(dEps,2))
					{
						LineSeg seg = ppContact1.extentInDir(cs.vecY());
						ptsDimX.append(seg.ptStart());
						ptsDimX.append(seg.ptEnd());
					}
					//ppContact1.transformBy(cs.vecZ()*U(20));ppContact1.vis(3);	
					
					PlaneProfile ppContact2 = bdC.extractContactFaceInPlane(pnInner, dEps);
					if (ppContact2.area()>pow(dEps,2))
					{
						LineSeg seg = ppContact2.extentInDir(cs.vecY());
						ptsDimX.append(seg.ptStart());
						ptsDimX.append(seg.ptEnd());
					}					
					//ppContact2.transformBy(cs.vecZ()*U(20));ppContact2.vis(3);	

				// add X-ref
					if (ptsRefX.length()>0 && abs(vecXPar.dotProduct(ptsRefX[0]-ptOrg))<abs(vecXPar.dotProduct(ptsRefX[1]-ptOrg)))
						ptsDimX.append(ptsRefX[0]);
					else if(ptsRefX.length()>1)
					{
						ptsDimX.append(ptsRefX[1]);
						lnX=Line (ptOrg,-vecXPar);
					}							
					ptsDimX = lnX.orderPoints(ptsDimX);
					
				// request chain for y dim
					Line lnY(ptOrg,-vecXPerp);
					sStereotypeY = sStereotypeDepth;				
					bRequestChains[1] = true;			
					
					ptsDimY=lnY.orderPoints(beamcut.genBeamQuaderIntersectPoints());
					if (ptsDimY.length()>0)
					{
						Point3d ptRef = ptsDimY[ptsDimY.length()-1];//ptRef.vis(3);
						ptsDimY = Line (ptRef,-vecXPerp).projectPoints(ptsDimY);
					}						
				}	
	
	
			}
			else if (sSubType == _kABCBirdsmouth)
			{
				if (!bVecSidePerp2vecZView || !cs.vecX().isParallelTo(vzView))continue;
				cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				vecXPar = vxView;
				vecXPerp = vecSide;
			
			// the face plane
				Plane pnFace(ptCen+gb.vecD(vecSide)*.5*gb.dD(vecSide),vecSide);

			// collect dim points x and y
				sStereotypeX = sStereotypeLength;	
				bRequestPoints[0]=true;
				//qdrBdc.vis(v);
				Line lnX(ptOrg,vecXPar);
								
			// add extreme tool points to X-dim
				Point3d pts[] = lnX.orderPoints(beamcut.genBeamQuaderIntersectPoints());
				if (pts.length()>0)
				{
					ptsDimX.append(pts[0]);
					ptsDimX.append(pts[pts.length()-1]);				
				}	
				
			// collect contacting points on inner face
				Plane pnInner (ptOrg-cs.vecZ()*.5*qdrBdc.dD(cs.vecZ()), cs.vecZ());
				PlaneProfile ppContact1 = bdC.extractContactFaceInPlane(pnInner, dEps);
				PlaneProfile ppContact2 = bd.extractContactFaceInPlane(pnInner, dEps);
				ppContact1.intersectWith(ppContact2);
				if (ppContact1.area()>pow(dEps,2))
				{
					LineSeg seg = ppContact1.extentInDir(cs.vecY());
					ptsDimX.append(seg.ptStart());
					ptsDimX.append(seg.ptEnd());
					//ppContact1.transformBy(cs.vecZ()*U(20));ppContact1.vis(3);		
				}
				ptsDimY=ptsDimX;	
				
			// add X-ref
				if (ptsRefX.length()>0 && abs(vecXPar.dotProduct(ptsRefX[0]-ptOrg))<abs(vecXPar.dotProduct(ptsRefX[1]-ptOrg)))
					ptsDimX.append(ptsRefX[0]);
				else if(ptsRefX.length()>1)
					ptsDimX.append(ptsRefX[1]);								
				ptsDimX = lnX.orderPoints(lnX.projectPoints(ptsDimX));
		
			// request chain for y dim
				Line lnY(ptOrg,-vecXPerp);
				sStereotypeY = sStereotypeDepth;				
				bRequestChains[1] = true;			
				
				ptsDimY=lnY.orderPoints(ptsDimY);
				if (ptsDimY.length()>0)
				{
					Point3d ptRef = ptsDimY[ptsDimY.length()-1];
					ptRef.vis(3);
					ptsDimY = Line (ptRef,-vecXPerp).projectPoints(ptsDimY);
				}
				
			}
			else if (sSubType == _kABCSimpleHousing)
			{
				cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));					
				
			// front view
				if (bVecSidePerp2vecZView)
				{
					bRequestPoints[0]=true;	
					bRequestChains[1]=true;
					vecXPar = vecSide.crossProduct(vzView);
					vecXPerp = vecSide;	
					sStereotypeX = sStereotypeLength;	
					sStereotypeY = sStereotypeDepth;
					ptsDimY=ptsDimX; 
					ptsDimX.append(bd.extremeVertices(vecXPar));												
				}
			// top view	
				else if (vecSide.isParallelTo(vzView))
				{
					bRequestChains[0]=true;
					vecXPar = cs.vecY();
					vecXPerp = cs.vecX();
					if (vecXPerp.dotProduct(vyView)<0)vecXPerp*=-1;	
					ptsDimX.append(bd.extremeVertices(vecXPar));
					sStereotypeX = sStereotypeWidth;							
				}		
			// order dimpoints
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);
				ptsDimY=Line(_Pt0,-vecXPerp).orderPoints(ptsDimY);	
							
			}
			else if (sSubType == _kABCSeatCut)
			{
				cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));					
				
			// front view
				if (bVecSidePerp2vecZView)
				{
					bRequestPoints[0]=true;	
					bRequestChains[1]=true;
					vecXPar = vecSide.crossProduct(vzView);
					vecXPerp = vecSide;	
					sStereotypeX = sStereotypeLength;	
					sStereotypeY = sStereotypeDepth;
					ptsDimY=ptsDimX; 
					ptsDimX.append(bd.extremeVertices(vecXPar));					
											
				}
		
			// order dimpoints
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);
				ptsDimY=Line(_Pt0,-vecXPerp).orderPoints(ptsDimY);	
							
			}			
		// SLOT TOOLS
			else if (sSubType == _kASlPerpendicular)
			{
				cs.vecX().vis(cs.ptOrg(),1);cs.vecY().vis(cs.ptOrg(),3);cs.vecZ().vis(cs.ptOrg(),150);
				ptsDimX.append(qdr.pointAt(-1,-1,-1));
				ptsDimX.append(qdr.pointAt(1,1,1));					
				
			// front view
				if (bVecSidePerp2vecZView && !cs.vecX().isParallelTo(vzView))
				{
					bRequestPoints[0]=true;	
					bRequestChains[1]=true;
					vecXPar = cs.vecX();
					vecXPerp = cs.vecZ();	
					sStereotypeX = sStereotypeLength;	
					sStereotypeY = sStereotypeDepth;
					ptsDimY=ptsDimX; 
					ptsDimX.append(bd.extremeVertices(vecXPar));					
											
				}
			// top view	
				else if (vecSide.isParallelTo(vzView))
				{
					bRequestChains[0]=true;
					vecXPar = cs.vecY();
					vecXPerp = cs.vecX();
					if (vecXPerp.dotProduct(vyView)<0)vecXPerp*=-1;	
					ptsDimX.append(bd.extremeVertices(vecXPar));
					sStereotypeX = sStereotypeWidth;							
				}				
			// order dimpoints
				ptsDimX=Line(_Pt0,vecXPar).orderPoints(ptsDimX);
				ptsDimY=Line(_Pt0,-vecXPerp).orderPoints(ptsDimY);	
							
			}


		// do not add x-dim for diagonal seat cut as this is a through tool
			Point3d ptsDim[0];
			ptsDim = ptsDimX;
			Vector3d vecX=vecXPar, vecY=vecXPerp;
			
			
			vecX.vis(ptOrg,1);
			vecY.vis(ptOrg,3);
			String sStereotype = sStereotypeX;
			for (int xy=0;xy<bRequestChains.length(); xy++)
			{	
			// add dimrequest points
				if (bRequestPoints[xy])
				{
					//if (vecSide.isParallelTo(vzView))continue;
					
					for (int p=0; p<ptsDim.length();p++)
					{
					// snap to outline contour
						Point3d pt = ptsDim[p];

						if (v==2 && plOutline.coordSys().vecZ().isPerpendicularTo(vecX))
						{
							plOutline.coordSys().vecZ().vis(pt,81);
							//reportMessage("\nview " + v + " tool " + t + " " + sSubType + " xy " + xy + " dimpoints failed " + ptsDim.length() + "/X" +ptsDimX.length()+ "/Y" +ptsDimY.length() + " otlineArea " + plOutline.area() );	
							//reportMessage("\ exit 2 ok");
							continue;	
						}
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecX));
						ptNext = Line(pt,-vecY).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];					
						//pt.vis(xy+1);
						
						DimRequestPoint dr(strParentKey , pt, vecX, vecY);//
						dr.setStereotype(sStereotype);//
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						
						if (p==0) 
						{
							dr.setIsChainDimReferencePoint(true);
							dr.setNodeTextCumm(" ");	
						}	
						else if (bDebug>0)
							dr.setNodeTextCumm("<>" + sSubType);	
						else
							dr.setNodeTextCumm("<>");	
						dr.vis(v); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector
					}
				}
			
			// chain
				if (bRequestChains[xy])
				{
					//ptsDim.append(bdC.extremeVertices(vecX));
					DimRequestChain drChain(strParentKey, vecY.crossProduct(vzView), vecY, _kDimPar, _kDimNone);
					if (sSubType != _kABCBirdsmouth && sSubType != _kABCHouseRotated)
					{
						Plane pn(ptLoc,vecY);
						ptsDim=pn.projectPoints(ptsDim);
					}
					ptsDim=Line(_Pt0,-vecX).orderPoints(ptsDim);
					if (ptsDim.length()>1)
					{
						for (int p=0;p<ptsDim.length();p++)
						{
							if(bDebug>0)	// debug display
								drChain.addNode(ptsDim[p],"<>"+"c_"+sSubType ,"c1");
							else if (p==0)
								drChain.addNode(ptsDim[p],"<>" ," ");	
							else
								drChain.addNode(ptsDim[p],"<>" ,"<>");			
						} 
						drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
						drChain.setStereotype(sStereotype);
						//drChain.setDimStyle(sDimStyleDepth); // sets the dim style
						drChain.setMinimumOffsetFromDimLine(-U(50)); 
						drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
						drChain.vis(v+3);
						addDimRequest(drChain); // append to shop draw engine collector
					}		
				}
			// assign variables for y	
				ptsDim = ptsDimY;	
				vecX=vecXPerp;
				vecY=vecXPar;
				// todo: bring all types to par/perp nomenclature
				if (sSubType == _kABCHouseRotated)
				{
					vecX=vecYPar;
					vecY=vecYPerp;
				}
				
				sStereotype = sStereotypeY;
			}// next xy































/*
			
			//bdC.vis(v);
			if (!vecSide.isParallelTo(vzView))
			{
				if (bDebug==1)reportMessage("\n      condition 3 hit");
				//vecXPar = qdr.vecD(vxView);
				//vecXPerp = qdr.vecD(vyView);				
				
			// length dimension
				if (!bSkipLength)
				{	
				// dX dim, take ref whatever is closer to one of the extremes
					Point3d ptsDim[0];
					
					vecXPar.vis(bdC.ptCen(),3);
					
					ptsDim.append(bdC.extremeVertices(vecXPar));
					ptsDim.append(ptsExtreme);	
					ptsDim = Line(ptOrg, vecXPar).orderPoints(ptsDim);		
		
					for (int p = 0; p < ptsDim.length();p++)
					{
					// snap to outline contour
						Point3d pt = ptsDim[p];
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecXPar));
						ptNext = Line(pt,-vecXPerp).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];					
						
						pt.vis(v);
						
						DimRequestPoint dr(strParentKey , pt, vecXPar, vecXPerp);//
						dr.setStereotype(sStereotypeXY );//
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						
						if (p==0)
							dr.setIsChainDimReferencePoint(true);	
						else
							dr.setNodeTextCumm("<>");			
						dr.vis(t); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector	
					}				
				}// END IF Length Dimension


			// width/depth as chain	
				if (bRequestChain)
				{
					Vector3d vec=vecXPar;
					vecXPar=vecXPerp;
					vecXPerp=vec;
					
					Point3d ptsDim[0];
					ptsDim.append(bdC.extremeVertices(vecXPar));
					
					DimRequestChain drChain(strParentKey, vecXPar , vecXPerp , _kDimPar, _kDimNone);
					Plane pn(ptLoc,vecXPerp);
					ptsDim=pn.projectPoints(ptsDim);
					for (int p=0;p<ptsDim.length();p++)
					{
						drChain.addNode(ptsDim[p]);
					} 
					drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
					//drChain.setStereotype(sStereotypeLength);
					drChain.setDimStyle(sDimStyleDepth); // sets the dim style
					drChain.setMinimumOffsetFromDimLine(0); 
					drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
					drChain.vis(172);
					addDimRequest(drChain); // append to shop draw engine collector						
				}
				

 			}
				*/
		}// next tool t   ______________________________   next tool t   ______________________________   next tool t   ______________________________   next tool t   ______________________________   			
				
	}// next view v













#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**9)(L2%W("CJ:YB]\9V\-UY%
MNAD(ZFFDV)R2W.JHKA9O'#HY"(#4L7BVY9-[JJKV%)H+G:T5Q!\73RL%1<&I
M?^$EG0`9R?>E<9V5%<F-<N`@9G`ST%5V\37"D\C`J7-(:5SM**X<>*[I)U+X
M\O/05UEA?PW\`DC;ZBB,TP::+E%%%6(****`"BBB@`HHHH`****`"BBB@`HH
MHH`*C:&)B2T2$^I45)10!#]G@_YXQ_\`?(H^SP?\\8_^^14U%`$/V>#_`)XQ
M_P#?(H^SP?\`/&/_`+Y%344`0_9X/^>,?_?(H^SP?\\8_P#OD5-10!#]G@_Y
MXQ_]\BC[/!_SQC_[Y%344`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M2$A5))P!2UA>*]4_LW1Y&4_O'^44TKNPF[*YROC+Q0S3-96DORCABO>N11S!
M%N9OWC]?:J\0:YN3(YS@[C1<LS-TK23M[J,XJ_O,EMG,UQ@D[1RU6+J]YVJ?
ME'%-AA-O9YQ\[U%%;M+*,CBLS2Q=MI6A@\QB=S=*?!</)+DL=HY-17"LS!1P
M!P*L16YB@`[M28RS]LD<9+'T`J0$XR1S3+.V,LN3]U!FI97$:LQZ"N:;UL:1
M14G?:/>M/P]K)M+Q59]JL<'/2LU5,B[F'X5+%9I*H5>"3C-9I]36VAZA:7T5
MVIV,-PZC-6J\TTJ]GTG5!#,QQGJ3UKTB*02Q*Z]&&:ZH2YD82C8?1115DA11
M10`4444`%%%%`!1110`4444`%%%%`$<LHAA>1L[44L<>U>>2?%_2-@:"PO9`
M1D%MJ@_J:]$=`\;(>C`@U\CV=P889K23[]JYC^H!P/Y5A7E**3B>KE6'P]><
MHUUZ'KE[\9+F0"+3]'B65N`T\Q8#\`!_.MWX?>/?^$I:ZLKLQ_;;<D[HQM#K
MGT]OUKPIRJ0R[I_*E*98X)V*3[=S4>@:E=Z!K,.H:3.))X?F*E2H91U!S[?S
MK&%65[MGJ8G+Z"A[.G!)OK>[7;2]]]_\SZ[HKGO"7B:U\6:##J5M\N?DEC[Q
MN.HKH:[4[JZ/F)Q<).,MT%%%%!(4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%>3>/-6:ZU/[/$Q*1]O>O3-3NQ9:?+,?X5XKQ>4/>WK2'DNV:TIZ:F<]
M;(BAWQ6F<<M4<"R33CCO6C<0[1M`Z#%36EKY:[B.<9J;]2DM"I</(TJQCH*E
MMV=-S8&`,"K`@/S/CDG`J0P[(@OK4C**M,\@/O5X&1V`_`4^&'$G0845=LX-
M]QT^[4MV&C0M;;R=-=L<D5BW0RX7L.3]:ZB;$6ELQZ**YMT,I5`/GD.>>PKE
MFS>FB"))[G*PKP.I[5J6.FW"(2V#@@\'-*'AM(UB3M5FUO!%*C$]ZYO:N^QT
M6NK%/7HBLZOC#!<UU?A74_MNGB-VRZ#&*R/%$:2B"YB'R,N#BL[PA=_9M<%N
M>DF:ZZ<O>T.=QO$])HHHKJ,`HHHH`****`"BBB@`HHHH`****`"BBB@`KY7\
M5>'YM)\=:I;,?):29YXNC!HV8LI_G^5?5%>6?%'P/J.NW=IK>E;6FM8C'+``
M2\PW?*%^FYNM9U8MQT.[+ZL*5=.>QXQ-"L4<X<[F8+O/3/S#-$<<%O)9S1+M
M$A*N,Y]J[?1OAKKEQKUK%KVFS0Z=.")6CE0LO<=,XY`KO;CX->&);?RHFOX6
M'W76XR0?7!&*Y8T9R1[U;,\/2J*VOX];FWX/\'Z7X8MY'TF2Z\JZ57:.60,N
M<<$<9!P:ZNJ>GVGV'3K:T,K2F&)8_,88+8&,FKE=J5D?+5).4F[A1113("BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@#D/'EX8=.2%6QO/-<)8*-Y;T%;
M_CRZ:;54MQ]U%K#@0QPL<=L4-Z"2U!B'F`]\U:#*L)/3-4XU.YB1T&!5MD/[
MM,5&I5D.R`44'H.:D9EWC/0"H50F4MVS0ZG8Y'<XI.X618A9?*W>M:5@H$4D
ME9R1%8E%;*1^1IB$\%^:EWL.RZ"ZG+MTR*+.#(P_*L5)/WS..WRCZ5:U68DP
MJ/X$S52,;8AGK7#6ET.NE'W;B;2]RHY.36TVE3Q)%(Z$!^@[U1TYDCU*W=S\
MN\9)KJ-1O4FN`BL,*<8J)-1I.0HW<TBGY`DM3;2<@C`]JY.%I+#6X9!\K1O@
MUV0QP:YO7[<178F4</S^-882LV[-F\XIGI$$HE@20'((S4M8_AR[2ZTF(J<E
M1@UL5[L7=7/-DK-H****8@HHHH`****`"BBB@`HHHH`****`"N?\5:X^BZ:O
MV==UW.^R$8S@]SCO_P#7KH*XWQJEP+K1[BWM);G[/.9&6-2>A4XX''2@#-31
M?&EZ@FEU%X"W.QK@J1^"C`J2TU37O#>I6]OKCF>UN&VB0L&V^X/7OT-:'_"9
MW_\`T+-]^O\`\37/^)]7O-9M[;S='N;-(7W%Y`2#G\!3`]0HI!]T4M(`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`*1CM4D]J6H+QBEG*PZA30!Y7KMP
M+O7IF!R`<4T@"WZ=355`9K^9S_>)JW,N(D7/:HDQHCB4$*?[S58./-)_N@FH
MXH_N#/09J3;P_/7`I7`<@"J/I3&QM09ZG-2,F%.#33'F5!GH!0V!:'+*H/M6
MUJ:".&VA'&%K)M8]]Y&N?XJTM3???QJ#TXK-L:5V8^I,$9R3R,`50CGSD&GZ
ML^9F4?WJHQ95ZXJNK/0IKE@:2-E#@T1ZBRW0#-S4<)JA>?NKO<.E0XWC8S3M
M*YW-I.)8P:KZQ&LMEN(R4/7TK)TN^(0<ULJOVJVFA/\`&I`KBI0=.IJ=$FFK
MHD\$SI&)K8L-V<@5V5><^#3LUUE8_P`)&/>O1J]^@[P.#$1Y9A1116Q@%%%%
M`!1110`4444`%%%%`!1110`5DZUKUEH4<;W?F'S<A%1<DXZ_SK6K(UK0K/78
M$CNPX:/)1T;!4G]#TH`P)/$FO:O$?[$TIX8<9^TSXZ>V>/YUAZ)IE]XPFEFO
MM2E\NW8<-\QR?0=!TK7B\(:QIP,FCZX"A'$;@A2/U!_*L_1KC4?!;7$=YI;R
MQ3,N9(W!"D>XSZ]\4P/2QP,44#D9HI`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!69KTXM]'N')Q\N!6G7.^-&QH$@SC-`'G=CR'<]S5RZ`W*/057L5
MQ"@]35JXYGQ]*B6XQ8UP6/H`*4#D?7-.C'[MSZF@#&/84NHAS#Y%'K21C=<?
M2I&&-@]A1;+F0F@9<L!_I@;TYJ65]]\">,"F6GRLY]J?<KB[F(_A4#]*SEL5
M#<YR_DWW!`'()JNM3SKNE8T)'R*XI;G7S:6)8QC%0:DF55JM!<"H[Q-UL?:A
M$E2PE*-C-=7IDFZ13FN+MFVRUT^ES;645E5CI=&L-'9D5L6L/%WEKQ^\X^AY
MKT\=!7EFMR/;>(+>Z09WJI_*O3;:3S;6*0\;E!KOPCO$PQ+O8GHHHKK.4***
M*`"BBB@`HHHH`****`"BBB@`KD?&=Y<M)8:/;R>4+]]CR>@R!C]:ZZL3Q%H*
M:Y:*%D,5U"=T$H/W3[^W%`%K1],71],BLEF:58\X9@!U.<5QNO6]QX3U--9M
M+QY3=2MYT4@&&[XX[?RI+_5/%^AQK]LEM3'G:LA*$M_(_I3=(AE\6W\;ZQJ4
M$J0#<EI$0&/U`'3BF!Z'&V^-7`QN`-/I.G`I:0!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`5ROCO_D#H,_Q5U5<AX\D*V,"]BU`'(V4?^K%32@>>>>]
M1V<B>8@YZ4YYT\T\5#W&6$7%L#GJU-V]>?:G"5!:IUZFH_.0-T[TEN!9E4!S
M["G6BC#<]JBN+A!(_!J2TG3:_!X%3;09;B&U":<TF][AO4TU74QK@=34)8K&
MY]6K.>B*BM3(N5"S.H[&B(<4^UU&R>\O8IHO,."HQU4_Y[TR&16.,J&],]:X
MY+J=!,!VQ1*N86'M3U'-.9?D-$09SJ?+-CWK>M,C:<XK$D3;=?C71VL),"D>
ME6K)ZC;;5T+K,0:.UEZD$C^M=]I$AETJW<\';7#WV'T]0>JN#^E=KH?&D6X]
MJZ*#]]I&%3X;LTJ***ZS$****`"BBB@`HHHH`****`"BBB@`JO/>6UL0L]S%
M$2,@.X7/YU8K%UKPW8Z[)"UX95:$$`QL!D'UX]J`.-,-GK/CF]CU:\!MD#&$
M^:`I'&`#]"33/$VEZ3I%O;76C71^U^=@".;>1P>>.G./SJS%X>\-R:Y=:7F^
M!M8]\DOFKL&,9SQQC-<^CZ`UX5:TO4LBVWSA,"P]R-N/PI@>O69F-C;F?_7>
M6OF?[V.?UJQ4-N$%M$(VW($&UO48X-34@"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`KCO'HS:6PS@[C78UP7CZ4K=629^4D\?E0!A6-N?-'^[33`3*?
MK5_3F4S@8/W:A,BB0\=Z5M17'-;E;6'WS_.HUMB74>K"KTL@%I:^X/\`.HX)
ME-S"N#]\?SH2W"Y#<VY\V08[D5/9VI$,K8[4MW,JW,HP>'/\ZM64RM8SD*>,
M?SJ;:#N'E;4C&*KR\0_\"K0<@I#\N,U19-\:J"!ECUK"HC6F]3ROQ)J<EC-)
M%`Y5YG)8CC@&L:'4KN6%6\[80V=V<'\ZL^)$:?Q%=1D?ZHE?IZUR-P\DEVL*
MN=D8W$#U/_UJ(QTU!RU/:O#NN)J6GAKJ1([F,[7W$#=Z$5O*4ECW1LKJ>A4Y
M%>+^'X)KN_"R,Q55SS7H_A]VT^[^S.&2VG!*AA@!A_C6$J=M4:*5R>\CVW?X
MUUFD0&2V48[5@W4:/=`@@\]C7::#Y7DH``2!TS6<XWL7&5KF?J=@\>GRN5X&
M#G'O70>'&W:1&,YQ2:Y/;+H]S'++%&3&<!F`YK-\(ZE9S6K0I<(T@/W<UU4X
MJ,U;L82?-&YU5%%%=9D%%%%`!1110`4444`%%%%`!4;/M;%252GDQ*PH`G\S
MWHWU5$@IZN%&YF`';)Q0!YYKUEJNF:SJ;VT9:WU`$%P,Y4G)'L<Y%,NK<V/@
M2.SQ&]U<77F2(K!B@[9QTZ#\Z+W3)-=\:WMK=70AX+1L1N!48P!SZ?UJ\?AW
M"!_R%T_[\C_XJ@#M].B-MI=I;L<M%"BDY[@"K@/%5X5$<$:`YV*%SZX%2!L<
M4KCL/Y'2F%\'%*&H.",$47"Q+1113$%%%%`!1110`4444`%%%%`!1110`5R/
MBO2+C4[VT\E0=N<Y./2NNKDO%S30W%I+&[*,D'!^E-6OJ3*]M!FG^&[J&;=(
M%"[?6HSX5O-Y/R8S_>J33+ZX:[56E8C;W-5WO[D2L/.?@GO5=3,NR^')WM[=
M%VYC4@\^^:CM_#-S'<1.VS:K@GFG3W<PL[1O,;)!SS[U!;7<WVJ',C$;QWH0
M%BZ\,SS3R.K)AF)&35BU\//#921,Z[V_QJG?7,RW4X#M@.<<U<L)Y&TZ3+$X
M_P`:EO0?4F?2#&T&64A3S^5<WB)2/-!*;B.*Z.9VS:$D_>_I7.3(SIA1R'-8
M3:-8'D=XB2:YK,I?(7?M)_*N0TU4EEFD=B,N:Z^[@8/JC_[;?^A5S6CZ?+);
M;E1CECT'O22T*6YMV<12V<P%B9,1@]._/\JLZE=S0!(1*V5/`STK4\-1"UGB
MCN8W(W?*!@8[]^U96M(LFJRD'`["A;@54O[O`)E;\ZW[/Q+J6DPIY,A#L,YS
MVK"6!0!@U:N(5++A\@`4I0B^A2DR;4?$>H7YS+*>?>K_`(#-X_B2"19&$0<!
MCG`KGWB4'DYKH](NET[2;=HE`D8M+N^C8'\JEKE7NH-WJ?0JD%00<TM8OAJ^
M>_T:&63&_`SBMJNF+NKF;"BBBF`4444`%%%%`!1110`5EW;[;IQ]/Y5J5B7[
M[;V3\/Y"@!ZDLP4?C6-XD\.G79K>1+@0&)2IRN<C/'?ZUK1ED'3D]:F0,^0#
MCT)J;E)'"GP*ZM@ZDO\`WX_^O3U\`LXP-44?]L3_`/%5UTT;PXWC'OVJ,,Z\
MJ:=Q6-6%3%!&@.=JA<^N!3_,QP16;'>R)P0#5R&=91D\&IV*)U<9Z_A3]U1;
M!U'%+DBE<+%JBBBM"`HHHH`****`"BBB@`HHHH`****`"N9\71L\5MM_O&NF
MKGO%`)CM@,#Y^]-;B;LC.TVVD6]3Y?X*BFM)!._R_P`1K6T^W=;B-B\9^4\`
MTD\#><WS1]356U,7L5Y;20Z?:@+TW9_.H8;&031G'1AWK8:,FSB&Y.":A1"'
M'S1]?0T<HF5;RQD:YF(`P6SUJYI]DZVCJ<9.>_TJ2Z4F9R'49_V35JR!$!!(
M//92*EK0M;E2[MR@M^G#?TKF9)/*R3TWFNNU`$K$0>C>E<9>J?*D/I+7/41M
M`\MU*YC!O4'5I'!_[Z-5_"FLV5GI2QRPNSACD@CUK,UJ=H=6OH\])F_G6!9W
MC6[20@X"N<4EJBK:GKFFZY;M?O/'!\C($`;&0?6N5U1P=3=\?>`(K/T^]=K2
M1@W,;HQ^G3^M;"V9O9[60`D;BC_3/%$7[U@:TN44<Y`(J69)$&-OXUM76CK`
M@D2(MSCOQ6O;Z;:WEHC$$.!AA[U4]&2M3@F+9`Q6Q'#(=+LY`#CRW7\0YKH6
M\-6\C?>(]ZZ;1O#]DMFUM+/&Z@[P#VS6-2;2+BKC=&\5?V-H\+F+>C*!@?2K
M8^)T1Z6C]<53UZPM8K-8X44!,D!>@KF[:SC\PNRX5:Y9XBK#1'1"E"2N>EZ/
MXO35+Y;40E7(R?:NHKRGP9_R,1/KFO5J[L-4E.%Y&%6*C*R"BBBN@R"BBB@`
MHHHH`*QKB'?J,S/]P8Q[\"MFL.^F(U"1!GC'\A4SO;0J.X_Y>/ZU94E5^4`U
MC3&20<G"CH/ZTR.\N(''S[E'9JSM<NYO`AA\R@>QJ%[2/JF4/YBJ\&IPS_*?
MD?T-65EY&.:G5#T90GBDA?YE!4_Q#I4(?8W!(^E;1.1UQ[U6DLH7&"N#_>7_
M``JE/N)Q*T>H-&?F&\?D:OPWD4N-KCZ'K6-=6D\0)1"R#^)?2J(D88.<57*G
ML3=H[BBBBM"`HHHH`****`"BBB@`HHHH`****`"L+Q,_EV<3B01D/U(S6[6'
MXJC#Z0W&2#D4T[":N0VNHEC%G4(FXZ",TL]\1*P%\BC/38:P;*&0")@IQD5;
MNK>3>3M-69-&O]N)MAB]&0>OEFH#?,"?^)@?^_=4H8)#"PVFHC;OEOE_6GKV
M%9&K<7Q!R-091@=(ZFL+Y6RIO&D/;*8K)FMG,2_+_#ZT_3[=UF!VC'UJ'>VQ
M22O<U[^<>5'^^<<]EKE[X`6UV?[L@-=)J,!$"''0^M<Y?+FVU!?10?UK"I=H
MVB>">+E,6OW1'`<[JYIR1>YQPZ@_TKM?&-DSW)G"_<<J?H>E<J;;+(<893E?
M?VK",[.QLXZ7-?09%662*4825-OXUV>ARB*_MX95VF201@=>?7Z5S>B6?]I3
M-#;QCS57<V3C`Z9S7=>&?#MU;:D+K464^2/W*ALY)_B/I4ZWYNH]+6.GN+2*
M+`W*=WM6OHWA^"=-SL/+/.`,&LJ_R)$%=5HA"VB_2JG5EU(4%T*FH>&XD3,$
MH7V85Q-M=%9=HF!16SM'6O2;_+Q.<XVJ3^E>26X_?%C]:SG4=KEQ@MC<OKG?
M$1SS6>P"0+&>IY-)%&\DR@GY5Y-/8%Y67U/!KAG-SE=G3&*BK&GX-BVZ]N]N
M*]2KS;PLH36U`_NUZ37J8/\`AG)7^(****ZC$****`"BBB@`KG]4,(N9Q(QS
MQPO7H*Z"N(UV]EAUB[B5@$.WC'^R*F2;6@T[%;[4Z-\DC%>V34T=\C'$HP?6
MLGS*/,IM)@FT;+!&&4<$5%]IE@/R.P'UXK,$N.0<5)]K8KM;!J>4=T:\&M21
M\2'(]JF;6F((#+]:YXR+C.:3S*.2(*3.B75V'\8_$U%)>V\W^M09_O+U%87F
M4HDY%'(@YF>GT4459(4444`%%%%`!1110`4444`%%%%`!5'5;9+JR:.0X3N:
MO56OT$EC,I_NFFMQ/8S+;3--2%-LV<8_C%6Y+&Q<Y9@/^!UY\LYCWKG&&K4:
MY,EONW&M'ZF2]#K$L[!5(5U(_P!^D-KIP/+)G_?KC8+LB106X)Q4D\Q#"E;S
M!/R.O,&FE!EDV_[U$*:9&?W;QY_WLUQ\-P7B=<]#5<7!CE&#WI?,=_(]`N!;
M/%^\*[?K7(ZF(Q=7J1$%'B.,5K/(9($YZJ#6)<_\?(]U(K&IJC6*U/.M7L5N
M3.C?Q#\O>N8_X1R>ZD$2;<]N?UKT"]ME<R*<@X!%22O8B.-+"S,)V!9)'Y9C
MWKA4$G?J=3G=)(RO#NAPZ/;%5??-(<R2>OL/:NSM8]RCYAFL*")@5&*Z"QA<
M*&VG'TJFS,CN?^/M%X//2NXMH8$M$*IL^4=#FN6M+'[9JR*,@+R3Z5UD\)CM
M\)VJGS6VT%UL9FH3;+&X8<@1MS^%>5VS8_+FO2]8?R]%NW/:%OY5YK91^9,%
MKGJ?`;P^(T8,+;AB#F7I["GPJ=V3Z8%$IS(,<!>`*M+&%13Z5R1U9K(T/#.#
MK:GVKT6O/?#:[=93Z5Z%7K83^&<=;X@HHHKJ,@HHHH`****`"O/O$W&OW.#S
M\O'_``$5Z#7`^(8G'B"=E3`?;F3/(^4<#TI-V&E<Q3O`SL;'TIN\^AI;B1H#
ML!.W/K5?[2YZGBA-A9$_FXXH\RHEN(^CID>U7+<Z7*N)7DB/KGK2<K=`2OU(
M/,H\RK;6=@[D0WHQVR12IHYD_P!7/GZ#/]:GVD>I7(^A3\RA9/F%:0\.7!Z3
M#'^X:7_A&KI<'SX\^F#3]K#N'LY=CT>BBBK("BBB@`HHHH`****`"BBB@`HH
MHH`*:Z[HV7U&*=10!Y=J<7V:_FC('4U-9RE[9EQ_#FK'B.WV:E(0#UJKI(S)
ML/<$5;>AGRD0EV.#M'#"KMTQV`@"JD\11Y%QS5]H_-L@P%%PY="I:RGSV3`Y
M&:AN&9)#A1P?2I(5*W4;?AUI]]$5FX'44KZCY3H;20R65NV.V*SKX;;A?8U9
MT<LVFH,<HY%,U1")5-9/8M'/WL*K,">-RL/R-4;?RUD`<<5JZRFVW20#[KC\
MB*P`Y!-<W4U6QTE@+22X4,2%KLX4TY+<*KKC'6O-+6=D?-;:Z@X@.>PI7"QK
MVD]O#XG18I<J01FNJF=4B);D5Y;:3E[_`,W/.:ZZ"\EDC4%R0/6FZG)!AR:Z
MD'BR0+H-R%&-P"_F17"Z6H5993UZ"NH\7W!;1D0C!>91]<`G_"N:LA\@`Z8[
M5R57[AT07O%B)092QYQ^E6T;Y2.V:JH`JYS4H.T<#ZUSQ9JS=\.J/[54^U=Y
M7#^&P#?J>^*[BO5PGP'%5^(****ZC(****`"BBB@`KB-=E!URY2(&210I91P
M%^4=37;UP_B:\CL=48*H,TSK@'Z`$_E6=175BH.S,B_L]T!>27:XYP%X^E8&
M6P3@X'4UHZCKHG=H854+G;D]:HVNI):71'EK)!N^8'J11'F2&^5LB\RCS*Z)
M-&TS6(&DTVX$<O4KGI]5K#OM)O--8"Y3:A^ZXY4T1JQEIU"5.2U(?,I1*5Z$
MCZ55)9>"#2>9[UH0=1/J4MS8PW*3R"15V28<CD<#'UZU3MM;O(I`&NIRN>/G
M-8JW#H"JM@'J*02$N.>]0H(KG9[S1115DA1110`4444`%%%%`!1110`4444`
M%%%%`')>*80L_F8ZIG\JY>QNQ'=#L`PKN?$D'F6B.!G!P?H:\X(,=P1TZBAV
MMJ+R-W46$=X1C@U/ITPET]QCE>*JZ@?-M+:X'\2C-&B']_<1=FY%+F5D&I$U
MR$<'&-K5:U"7`1L=16=>1D/*N.:N3#SM,AD'.!@T75PUL:'A^Z\Q9X<=,,*M
M:D-RH:Q?#S&/5MAZ2(5K?NXR;?'=:AM7T*L^IB:Q&7TR0?[(/Y&N4W?_`*Z[
MB\A\R`+ZC%<-+$T4S1GC:<5SO1FL=BU;G@5<FD*6^/6JL"XQBDNGRX4'I4-E
M)7=B6RSY@(KI+5Y$9>.#7.V*Y<#O766:?NP&':I<MD7*.IC>-I@(]/MP.<-(
M?QX%8]@G[I<5;\1[;C56P20@"#FDMT6*`8'L*YZ[-*:T%"@%L]!37^\`!4^.
M,^G6HF'!/<U@:&]X6D!OP"?:N[KS[PH/^)I]*]!KUL)_#.*M\04445U&(444
M4`%%%%`!7D?C.9AXMO,M@($"\]!L4_UKURO%/'LF/&FH#T\O_P!%K28T9MK!
M/>3^7;H6/7CL*@+X)&>E;7A#78]-O&AN%7R)2!O/5#Z_2M'QCHL3.;^R0!\?
MO$0?>_VA6?M&I\K1?L[PNCF(+N:VE$L$KQ2#HRG!KH=-\82*#!JR?:H#_%M&
MX?4=#7(!R>/2D\S%5*$9;HB,W'8]$;0M)UR$W&F3B,C^YR,^A':N9U/2;C2Y
MBDRD)_"_\+?C6)#=RV[[X97B?^\C$']*ZW2/&<WE+;:C%]I4\>8N-P'N.]96
MJ4]G=&J<)Z-69S1<J<'BE63YA]:[6YT#3-<C%Q8R>23U91\H/H5[&N3O]"U/
M3)?WULSQ@\2QC<I'U'3\:TC5C+0B5-KT/>J***T("BBB@`HHHH`****`"BBB
M@`HHHH`****`*>IQ>=I\R`9.W(KRS408Y]PXYSBO7B,@BO+?$=NT-W*F,8;C
MZ4FK@6;5Q<Z$R#[T)/Y57TZ?R=0A.>&^4U!H,^)6A;[LJ[?QJ.96@F<#[T;;
MA6+V+2U-34DV71/8G-/L!OTZ:$GE&.*=?CS[2*=>ZBH-,=ENRA^[(N/Q%3)[
M,:VL5[>0V]Y#*#C:U=G,H=3CHPR*XRYB:.5U]#FNKTZ;SM,A<G+(-IJ+VD4T
MK%:Z4_9`1VYKD]<LS'J"./NR*"*[=H=]N_L:Q-0MUN-+_P"FL#$?A2GW'#L<
MZ&$2;ORJ)(GD0S8RN<?2GW$;F,$#@UH:<JQQ[&&488(J'V+@[.Y#8KB0=JZN
MUG\NV+,PVJ,G-9<.G%1N5=R^U)J4@M=-9`_S2':![=ZF7NZL:]YV,6:59[HN
M3\S,6JRBG`/85F1_/<<=JUE&$]AS7%.3EN='+8"<`"F-Z4XCJ<XJ/K20&]X4
MA9K\N.@ZUW5<_P"%[41V!F*X+GK705[.&CRTT<%5WD%%%%;F84444`%%%%`!
M7A_Q")'C34#Z>7_Z+6O<*\1^(43Q^,K]F7Y9%C93ZC8!_,&DW8:5SEXI6#C;
MC/J:]"T"8QVD<,LYD`Z%CT]O85YI%.(I0Q&X*>GK7065W<WES'!$_P!GCD(!
M8??_``]*QK)FM)I'1^*?#Q$3:C91Y;K*BC/_``("N(DD5UR#R/UKUK3T6TM(
MH&D)A"@*S-D_B:X_Q=X7:SD?4;&/,+9,T:_P>X'I6-"NOA9K5I:71QWF5)#+
M()%6+)=CM`'>J;.`>#Q3X+CR90_.1TQZUV]#D6YV6J:E]CM=.T2.5@8@'NF1
MOXCSC-=C9ZND%B)+FX#XP>!TST'N:\<6Y/G&1CR>]=1IFJ0W=_:QR2;;>%@^
MT_QN/NC\.OUKDK0:2.FG4U9[O11176<P4444`%%%%`!1110`4444`%%%%`!1
M110`5QOC*R`:.X`X;Y37950U>R%]ITD1&3C(H`\JM7\BY!'!1MPK6U%4,T=P
MH^20<UB7J/;W9SP5/(K2A?[3IQC!^YROTK"6C-.ES3L7$^G/`>L1Q^%4DD\E
MPPZHV:@T^X\F\4D_*XVM]:DNQY5T?1JC=6#9E[4,"1)1]UQBK?AZZW1SV['G
MJ*S%?[1IQC/WH^E5K&Z-KJ4<F<"3@_6HET9<>QW$3!XRO<BN=O=T%T\9^ZZX
M_&M>WG`<CU.147B.T4P+.G!Q2EK$(.TM3F(8_,W0D?,O(]Q5Q+;$8*]1VJ2"
M));;?]UAR".H-,.IPQ?),"KCJ0,@UE?34U<'?W2S;NZ$!25(K!U6_-S=-@Y2
M+Y1[^]2W^LK)$8;93\PP6/!K%;M&.IZUE5J7T-Z%*WO,NZ>F7#'ZUK,,*`*I
MV";$W?@*M'W[5RERW&OWYS4ME`;B[BB4=ZBQ^0KH?"MB7N3<$<+TK6C#GFHF
M<Y<L6SK+6$6]LD:C&!4]%%>XE8\T****8!1110`4444`%>6?$JQ\UY;]`=UM
M@/[JP'\CBO4ZX#QFLLLUU`HS%*FU_P#OD5SXAN*37<VHJ[:\CQ)F*GK6A!>;
M2HA=]X_B4XQ^-8DI:.9XV/S(Q4_A0DTG"(223P!W-;-71DG9G>+=W-[:QIJ-
M_NM,`B-#@.>VX]3]*Z+0O%=LUU%I%W(29.(&;MZ*?Z&N.TSPO?&W6YU>]_LZ
MU8?(&YD8^@7M6_I%K8Z0Y;3K9O.88%S='=)CV`X6N"HZ>J6OIL=D%.Z>Q4\8
M^$I+-Y-0L(\V^27C`^Y[CVKA_,KV2UU1$$>GW]T/.FR(=Q&YO;%</XO\'SV3
MR:EI\>ZU/S2QJ.8_<#T_E6M"MIRS,ZU&_O1.3\RK-I>^0ZC!^\#D'D5EER.O
M%*DGSK]:ZVKG,G8^N****8!1110`4444`%%%%`!1110`4444`%%%%`!1[444
M`><>,M+-O>M.B8C?G\:YFPN_L\WEL?E_I7KVJZ<FI6,D##DC@^]>/ZSI\^FW
M3)(I!!X-9U%I=%P?0MS$I(VWH3N6K9G%S;*^<L.M8L%X)8@C'YATJ:&Y\B4J
M?NM6-^I5NAJ6UQY4PR?E88-17D>W)7J#N6J[L"./J*DCG$J!2<,*B5MNY4>Y
MMV-]YD$4F<LE;E_<QW=BNT]L$5P]M/\`9YRA^Z>E=!8.;E2B')QTK*$_LLN4
M>J*BS-:.PQ\A[5E7C+)(60\&NC>W2:%@PPP[^E<[=1-"Y&,CUK*JK'12>I2.
MR)2Q/-,MD:64'U/`ILNYWY_*M+3[?'S>E<\CH<B^JB-`HZ`4XMVI'ROOB@?=
MK-&3$"EW"CK7H.C6@M-/C&,,PR:Y#0[5KK44XRHY-=^H"J`.@KT\#3WFSDQ$
MMHCJ***]`Y0HHHH`****`"BBB@`K@M9G9]?U&S;)'RNK$<)\BC']?SKO:\W\
M0R7L7B^=VN(A8C9F/R_F/R#^+ZUR8S^&=&&^,\@\56JV.L2JF=LA\P'Z]?US
M5*PU9M/=6M8(Q/VE<;F!]L\#\J[7QGI/GZ=+=;`)+=L@]RN>?\:\Q9RCD="*
MTHR52%F35BX3NCN+75`MR+N[:2YNVX5,[W/T'\(K:LTU&_N/.F<:?`!PJ$-(
M?J3P/RKB="U6"R<O-^[7H6"Y+5U,6N-=2B/1H/M;_P`3OE8E^I[_`$%85(M.
MR7S-82NMSJM/TNRL'>:(.\SCYYY6+.?Q/3\*U--\06-UJ!TH2^=,$R2HW!1Z
M,>@KF[/2KBZ1CK%X]PS?\L("8XE'IQRWXUKP066C6;$+;V5JO+=$7\:XYM=[
MLZ(W6VAS/C7P,+1)=3TI"81\TL`YV>Z^WMVKSI'Q(OUKW/0_$<>LS3PP07#6
MD8^2\*X1_89Y/UKE/%O@:!5;4=+B"A?FDB';W'M[5U4,0X^Y4,*U!2]Z![U1
M117H'&%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!6)X@\/P:Q:D$8E`X
M(K;I"0!D]!0!\_:C:RZ5?R0OD%6Q2)>"1,,>14GCV\$_B:Y,#D!3CCUKES+/
MD8>N*<DI.QO%.QU<-]M^5C4AN"#N0UR'FW`7_6GK3XKJ[!P)#^59.:M8TY3L
M#<"49!PU:&G:M):3)*I&Y>H/>N&CFO"<[_TJ]%)=D@%\\9X%82DKW-$M+'K@
MN++4;3[3:R!9?XXB>AKE]18!R#P?2N:AGN$((E(/0$<5:6XN)OF>1F7_`&JF
M5:ZU0XPML7+:!KB?('"UKI'Y2@*>E1V$7E6RYX+\M_2I)V&X)^OM6+ES&B8P
MDDT[^''0FD7DX-2V\9EN$C'5B!BG%";.K\*6AC@>=A][@5TM5K*`6]I'&!T%
M6:]RC#D@HGG3ES2N%%%%:$A1110`4444`%%%%`!7G'BK[:VMW:PVL#K\FUG?
M'\(ZUZ/7G7B:]NUUR\BCTM940)LD\T`OE1GC'&*X<>VJ:MW.G"_&_0RKBV^U
M6:ARNZ6,JZ]0#CG\*\3U*`Q1*VTJZ,4<'L1Q_.O9M.O+N2>ZANK1;<'_`%6)
M`Q8]ZX/QSHYM]1FF4$1WD>]0/^>@^\/Y&N?"U'&5F=%>'-&Z.5TDP"423`/C
ML1D#\*]"M-<TZRMD,LJ=.(XQEC_P$<UY1;('G",Q4=\5Z%X8;3+*%G=X;>,#
MYG=@N3[DUT8I+=W9A0;V1TMK>:WKJ,=/0:39C@SW$>Z9_P#=7H/J:T;+0;*S
MS)<(VHW?4W%Z?,;\,\#\*I2>)D%JIT>QFU`]`Z?)$OU=L`_AFLN6TOM:.[5]
M2;8?^7&P)"8_VFZDUQ>\UK[J_'_,Z=/5G1KXHM[(3I?7,.5;;#:VBF27\5&?
MZ59T36[VY66:]L5M(<CRD>3,A'JPZ#Z5QM_&UC:):VUY!H]D.#\X4D?S)]ZJ
M/XUTO2(%M]/1KZ;`!EDX4'UYY--4K_`KM_UZ?F)U+?$['TK1117M'FA1110`
M4444`%%%%`!1110`4444`%%%%`!1110`5S_BO65TC278,!*P(45T%>3_`!"N
M99-4$3-E%Z"LJT^6-T5!79P%TKW5RTSG+.2Q-1I:;L@C@<<5=*CG\*D3Y5"C
MIFO.<F=)1-MAN,\\]*E6V$><_>Z]*N*H8J#TW4\(K,21]WI[5FV4BLD6U2J\
MXJY'"V[([CI5RQM8@A.#G-6W143*J`:ACN4!$%7.<'ICT%6;&`RW2`+\O?Z"
MF2<N`>E;.DQ(ELT@'S9ZFL^I:+^-OS%358@%R0?:K-PQ5>#5;^"G8:$_'FM[
MPS8_:+L3'E4YK`SQT%=UX8C5=,#`8)/-=&%@I5%<SJRM$W****]@X0HHHH`*
M***`"BBB@`HHHH`*X;Q`S)J]PRVDDO"Y(=0/NCU-=S7G_B61QKEPH8@?+T_W
M17GYE_"7K^C.K"?'\CGV2?[;!(M@Y`;)8RJ-N>_O61XNA-QHLSJ"#;GS1]!P
M?TS6Q<ROGK4+*+MDAF&Z.2-E8>HQ7!0E=W['9):6/")),7!=..<BM_0FC=C<
M2QI*Z$`-<<JI]E%85XHCNY548"DXJ-691A6(#=<'K7MRCS1L>9&5F>E3^)],
MMV4W=W),RCB"-1M'Y<#Z<5@:GXUN[I_)TR+R(CP.,L?P'_UZYK3[=+J_A@<L
M$>0*=IP<5[[:^'M*\(Z5+/IEE&;A(C)YTPWN3CU[#Z8KBJ1I4+75W^!TTG.M
MHG8\KL_`7BK6E%W-`(%EY$EW)M)_#EA^5;6G>%?"VGWJ03WL^M:@A&ZWLXRT
M:GT)''YD54M-2O\`Q1<"?4KVX,4MQM:VB<I%CZ#G\S7IUC:06\"06\2PQ`<+
4$`H_2IK5:D$KO?L52IPELOO/_]DM
`







#End
