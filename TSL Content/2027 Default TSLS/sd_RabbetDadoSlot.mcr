#Version 8
#BeginDescription
version  value="1.4" date="24jul13" author="th@hsbCAD.de"> 

new option for length dimension

EN
/// Consumes any Rabbet, Dado or Slot Tool and creates several dimrequests
/// Chain dimensions parallel to the X- or the Y-Axis of the view are typically collected via the stereotype.
/// If multiple tools of this type appear all dimlines except the X-Dimline are created as single local chains at tool location.

/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.

/// The Stereotypes and dimension styles can be set through the dialog in the ruleset editor


DACH
/// Dieses TSL verarbeitet alle Werkzeuge vom Typ Falz, Nut und Schlitz. Die Bemassung in X-Richtung erfolgt als Kettenbemassung
/// basierend auf dem entsprechenden Stereotypen. Schnitt- und Tiefenbemassung erfolgen hingegegen lokal als einzelne Kette, wenn
/// mehrere gleichartige Bearbeitungen enthalten sind. Bei lediglich einem Werkzeug diesen Typs erfolgt die Schnittbemassung
/// als Kette an der näheren Stirnseite des Bauteils.


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes any Rabbet, Dado or Slot Tool and creates several dimrequests
/// Chain dimensions parallel to the X- or the Y-Axis of the view are typically collected via the stereotype.
/// If multiple tools of this type appear all dimlines except the X-Dimline are created as single local chains at tool location.
/// </summary>

/// <summary Lang=de>
/// Dieses TSL verarbeitet alle Werkzeuge vom Typ Falz, Nut und Schlitz. Die Bemassung in X-Richtung erfolgt als Kettenbemassung
/// basierend auf dem entsprechenden Stereotypen. Schnitt- und Tiefenbemassung erfolgen hingegegen lokal als einzelne Kette, wenn
/// mehrere gleichartige Bearbeitungen enthalten sind. Bei lediglich einem Werkzeug diesen Typs erfolgt die Schnittbemassung
/// als Kette an der näheren Stirnseite des Bauteils.
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <remark Lang=en>
/// The Stereotypes and dimension styles can be set through the dialog in the ruleset editor
/// </remark>

/// History
///<version  value="1.4" date="24jul13" author="th@hsbCAD.de"> new option for length dimension</version>
///<version  value="1.3" date="17jul13" author="th@hsbCAD.de"> bugfix </version>
///<version  value="1.2" date="16jul13" author="th@hsbCAD.de"> bugfix </version>
///<version  value="1.1" date="04jun13" author="th@hsbCAD.de"> </version>
///<version  value="1.0" date="11apr13" author="th@hsbCAD.de"> initial </version>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int nDebug=_ThisInst.color();// 1 = count rabbets

// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeLength","StereotypeDepth","StereotypeWidth","DimStyleDepth","DimStyleWidth", "OvershootDim"};
	String sCustomMapTypes[] = { "string","string","string","string","string", "int"};
	String sLengthOptions[] = {T("|Tool only|"),T("|Tool and Overshoot|")};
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

	// DIMSTYLES
		PropString DummyDimstyles(51,sDummies,T("|Dimstyles|"));
		DummyDimstyles.setReadOnly(true);
		
		PropString DimStyleDepth(3,_DimStyles,"   " + T("|Depth|") + " " );
		DimStyleDepth.setDescription(T("|Specifies the Dimstyle for the|") + " "  + T("|individual Dimensioning of the|") + " " + T("|Depth|"));

		PropString DimStyleWidth(4,_DimStyles,"   " + T("|Width|") + " ");
		DimStyleWidth.setDescription(T("|Specifies the Dimstyle for the|") + " "  + T("|individual Dimensioning of the|") + " " + T("|Width|"));

	// OPTIONS
		PropString DummyOptions(52,sDummies,T("|Options|"));
		DummyOptions.setReadOnly(true);

		PropString LengthOption(5,sLengthOptions,"   " + T("|Length Dimension|"));
		LengthOption.setDescription(T("|Specifies if the dimension in tool length includes a potential oevrshoot|"));
		
	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));
		
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],"SlotRabbet");
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],"Schnitt");
		if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],"Schnitt");
		if(!_Map.hasString(sCustomMapSettings[3]) && _DimStyles.length()>0)		_Map.setString(sCustomMapSettings[3],_DimStyles[0]);				
		if(!_Map.hasString(sCustomMapSettings[4]) && _DimStyles.length()>0)		_Map.setString(sCustomMapSettings[4],_DimStyles[0]);		
		if(!_Map.hasString(sCustomMapSettings[5]))		_Map.setString(sCustomMapSettings[5],sLengthOptions[0]);		


	// find value in _Map, if found, change the property values
		int nInd=0;	
		//ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		StereotypeLength.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		StereotypeDepth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());		
		StereotypeWidth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());	
		DimStyleDepth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		DimStyleWidth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		LengthOption.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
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
		if (_DimStyles.find(DimStyleDepth)>-1)		_Map.setString(sCustomMapSettings[nInd++],DimStyleDepth);
		if (_DimStyles.find(DimStyleWidth)>-1)		_Map.setString(sCustomMapSettings[nInd++],DimStyleWidth);
		if (sLengthOptions.find(LengthOption)>-1)	_Map.setString(sCustomMapSettings[nInd++],LengthOption);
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


// Compose a _Map from the beam, in case the Tsl is appended to the database.
// The contents of the Map should be equal to the _Map generated by the shopdraw machine.
	if (_ThisInst.handle()!="") { // if handle is not empty, then instance is database resident
		reportMessage("\nRecompose map from beam entity");
		Beam bm = _Beam0; // should always be valid for an E-type 
			
		// get a relevant tool, and store it inside the _Map->ToolList
		AnalysedTool tools[] = bm.analysedTools(_bOnDebug); // 1 means verbose reportMessage 
		AnalysedRabbet rabbets[]= AnalysedRabbet ().filterToolsOfToolType(tools);
		AnalysedSlot slots[]= AnalysedSlot ().filterToolsOfToolType(tools);
		int nIndClosestRabbet = AnalysedRabbet ().findClosest(rabbets,_Pt0);	
		int nIndClosestSlot = AnalysedSlot ().findClosest(slots,_Pt0);
		
	// for testing at a beam make sure no rabbet is attached when you want tto test a slot
		if (nIndClosestRabbet >=0)
		{
			// found a close tool. Compose _Map as if it was coming from the shopdraw machine
			Map mpToolList = AnalysedTool().convertToMap(rabbets[nIndClosestRabbet]);
			_Map.setMap(_kAnalysedTools,mpToolList);
		}
		else if (nIndClosestSlot >=0)
		{
			// found a close tool. Compose _Map as if it was coming from the shopdraw machine
			Map mpToolList = AnalysedTool().convertToMap(slots[nIndClosestSlot]);
			_Map.setMap(_kAnalysedTools,mpToolList);
		}
		else 
		{
			reportMessage("\nNo tool found. Instance erased.");
			eraseInstance(); // no appropriate tool found
			return;
		}
	}

// collect some specific tools of this beam
	AnalysedTool tools[] = AnalysedTool().convertFromSubMap(_Map,_kAnalysedTools,_bOnDebug);  // 2 means verbose reportNotice 

	AnalysedRabbet rabbets[]= AnalysedRabbet ().filterToolsOfToolType(tools);
	int nIndClosestRabbet = AnalysedRabbet().findClosest(rabbets,_Pt0);
	AnalysedSlot slots[]= AnalysedSlot ().filterToolsOfToolType(tools);
	int nIndClosestSlot = AnalysedSlot ().findClosest(slots,_Pt0);
	
	int bIsRabbet;
	if (nIndClosestRabbet <0 && nIndClosestSlot <0) {
		reportMessage("\n"+scriptName() +": No tool found. Instance erased.");
		eraseInstance(); // calling eraseInstance will notify that the tool is not consumed.
		return;
	}
	else if (nIndClosestRabbet>=0)
	{
		bIsRabbet=true;
		//reportMessage("\n"+scriptName() +":rabbet found.");	
	}
	else if (nIndClosestSlot >=0)
	{
		;//reportMessage("\n"+scriptName() +":slot found.");	
	}
	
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

	String sDimStyleDepth= mapOption.getString(sCustomMapSettings[3]);
	if (sDimStyleDepth=="" && _DimStyles.length()>0) sDimStyleDepth=_DimStyles[0];
	String sDimStyleWidth= mapOption.getString(sCustomMapSettings[4]);
	if (sDimStyleWidth=="" && _DimStyles.length()>0) sDimStyleWidth=_DimStyles[0];	
	
	String sLengthOption = mapOption.getString(sCustomMapSettings[5]);
	int nLengthOption= sLengthOptions.find(sLengthOption);
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());

// the associated genBeam
	GenBeam gb;

// this tool can be a slot or a rabbet	
	AnalysedRabbet rabbet;
	AnalysedSlot slot;
	AnalysedTool tool;
	if (bIsRabbet)
	{
		rabbet = rabbets[nIndClosestRabbet];
		tool = rabbet;
		gb = rabbet.genBeam();
	}	
	else
	{
		slot = slots[nIndClosestSlot];
		tool = slot;	
		gb = slot.genBeam();		
	}	
	
// validate the genbeam
	if (!gb.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No Beam found. !Instance erased.|"));
		eraseInstance();
		return;
	}

// collect all vecSides of all rabbets and slots of this gb
	AnalysedRabbet rabbetsAll[]=  AnalysedRabbet().filterToolsOfToolType(tools); 
	AnalysedSlot slotsAll[]=  AnalysedSlot ().filterToolsOfToolType(tools);
	Vector3d vecSides[0];
	for (int i=0;i<rabbetsAll.length();i++)
		vecSides.append(rabbetsAll[i].vecSide());
	for (int i=0;i<slotsAll.length();i++)
		vecSides.append(slotsAll[i].vecSide());

// the gb coordsys 
	Vector3d vx,vy,vz;
	vx = gb.vecX();
	vy = gb.vecY();
	vz = gb.vecZ();	

	vx.vis(_Pt0,1);vy.vis(_Pt0,3);vz.vis(_Pt0,150);							
	Point3d ptCen = gb.ptCen();
	double dSolidLength= gb.solidLength();	
	
// the tool	
	String sToolSubtype = tool.toolSubType();
	Vector3d vecSide;
	Point3d ptOrg;
	CoordSys cs;
	double dX, dY, dZ;
	Quader qdr;
	if (bIsRabbet)
	{
		cs = rabbet.coordSys();
		ptOrg = rabbet.ptOrg();
		dX = rabbet.dX();
		dY = rabbet.dY();
		dZ = rabbet.dZ();
		vecSide = rabbet.vecSide();
		qdr = Quader(ptOrg, cs.vecX(),cs.vecY(), cs.vecZ(), dX, dY, dZ,0,0,0);
	}
	else
	{
		cs = slot.coordSys();
		ptOrg = slot.ptOrg();
		qdr = slot.quader();
		dX = qdr.dD(cs.vecX());
		dY = qdr.dD(cs.vecY());
		dZ = qdr.dD(cs.vecZ());
		vecSide = slot.vecSide();
	}
	vecSide.vis(ptOrg,20);
	qdr.vis(2);
	
// the body
	Body bd = gb.realBody();
	
// distinguish the total tool length
	Point3d ptsToolExtreme[0];
	PLine plTool;
	if (nLengthOption==1)// rabbets with an overshoot may have other extents than its quader
	{
		Plane pn(ptOrg+vecSide*.5*dZ,vecSide);
		PlaneProfile pp1 = bd.extractContactFaceInPlane(pn, dEps);
		PLine plRings[] = pp1.allRings();
		int bIsOp[] = pp1.ringIsOpening();
		
		PlaneProfile pp2= gb.envelopeBody().extractContactFaceInPlane(pn, dEps);

		pp2.subtractProfile(pp1);
		//pp2.transformBy(vy*U(100));
		//pp2.vis(5);		
		
		// get the hull of all non openings
		Point3d pts[0];
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r])
				pts.append(plRings[r].vertexPoints(true));
		PLine plHull;
		plHull.createConvexHull(pn,pts );
		pp1 = PlaneProfile(plHull);
		pp1.intersectWith(pp2);
		pp1.vis(3);
		plRings = pp1.allRings();
		bIsOp = pp1.ringIsOpening();	
		
	// get the ring which has the org inside, but init with the biggest	
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plTool.area()<plRings[r].area())
				plTool=plRings[r];
		for (int r=0;r<plRings.length();r++)
			if (PlaneProfile(plRings[r]).pointInProfile(ptOrg)==_kPointInProfile)
			{
				plTool=plRings[r];
				break;
			}		
		if (plTool.area()>pow(dEps,2))
		{
			plTool.vis(1);
			pts = Line(ptCen,vx).orderPoints(plTool.vertexPoints(true));	
			if (pts.length()>0)
			{
				ptsToolExtreme.append(pts[0]);
				ptsToolExtreme.append(pts[pts.length()-1]);	
			}
		}
	}
	else // take  the quader dims
	{
		LineSeg seg (qdr.ptOrg()-cs.vecX()*.5*dX-cs.vecY()*.5*dY,qdr.ptOrg()+cs.vecX()*.5*dX+cs.vecY()*.5*dY);
		seg.transformBy(cs.vecZ()*.5*dZ);
		seg.vis(6);
		plTool.createRectangle(seg,cs.vecX(), cs.vecY());
		if (plTool.area()>pow(dEps,2))
		{
			plTool.vis(1);
			Point3d pts[] = Line(ptCen,vx).orderPoints(plTool.vertexPoints(true));	
			if (pts.length()>0)
			{
				ptsToolExtreme.append(pts[0]);
				ptsToolExtreme.append(pts[pts.length()-1]);	
			}
		}			
	}
			
// possible view directions in length
	Vector3d views[] = {vx.crossProduct(vecSide),vecSide};//	
	
// loop views		
	for (int v=0; v<views.length(); v++) 
	{
		Vector3d vxView = vx;
		Vector3d vzView = views[v];
		Vector3d vyView = vxView.crossProduct(-vzView);

		vxView.vis(_Pt0+(v+1)*U(200)*vx, 1);
		vyView.vis(_Pt0+(v+1)*U(200)*vx, 3);
		vzView.vis(_Pt0+(v+1)*U(200)*vx, 150);
		
	// the contour, remove all openings
		PlaneProfile ppShadow = bd.shadowProfile(Plane(ptCen,vzView));
		PLine plRings[] =ppShadow .allRings();;
		int bIsOp[] = ppShadow .ringIsOpening();		
		ppShadow.removeAllRings();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r])
				ppShadow.joinRing(plRings[r],_kAdd);		

	// get offseted outline
		PlaneProfile ppDimOutline = ppShadow;
		ppDimOutline.shrink(-U(5));
		plRings =ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		PLine plOutline;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];
		if (nDebug ==1)
		{		
			DimRequestPLine dpl("xxx" , plOutline,1);
			dpl.addAllowedView(vzView,true);
			addDimRequest(dpl); 
			dpl.vis(1);
		}

	// distinguish which end of the beam is closer. collect this extreme point and place the depth dimline to the opposite
	// extremes
		int nDirX = 1;
		LineSeg seg = ppShadow.extentInDir(vx); seg.vis(v);
		Point3d ptsX[] ={seg.ptStart(), seg.ptEnd()};	
		ptsX = Line(seg.ptMid(),vxView).orderPoints(ptsX);
		{
			double d1 = abs(vx.dotProduct(ptOrg-ptsX[0]));
			double d2 = abs(vx.dotProduct(ptOrg-ptsX[1]));
			if (d1<d2)nDirX =-1;
		}
				
	// Length Dimension
		Vector3d vxDimline = vxView;		
		Vector3d vyDimline = vyView;
		if (!vecSide.isParallelTo(vzView))// remove this statement for version 19 as it should be controlled by viewport priority
		{	
		// debug flag
			int bDebugThis=false;	
			
		// dX dim, take ref whatever is closer to one of the extremes
			Point3d ptsDim[0];

			if (nDirX<0)ptsDim.append(ptsX[0]);
			else ptsDim.append(ptsX[1]);
			ptsDim[ptsDim.length()-1].vis(3);
			
			ptsDim.append(ptsToolExtreme);
			
			for (int p = 0; p < ptsDim.length();p++)
			{
			// snap to outline contour
				Point3d pt = ptsDim[p];
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
				ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];					
				
				pt.vis(v);
				
				DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//
				if (vxDimline.isParallelTo(vyView))
					dr.setStereotype(sStereotypeWidth);//
				else
					dr.setStereotype(sStereotypeLength);//
				dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
				
				if (p==0)
					dr.setIsChainDimReferencePoint(true);	
				else
					dr.setNodeTextCumm("<>");	
				if (bDebugThis)dr.setNodeTextCumm("<>" + " Lp: " + p);		
				dr.vis(3); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector					
			}			
		}// END IF Length Dimension
		
	// Depth Dimension
		if (!vecSide.isParallelTo(vzView))	
		{

			vxDimline = vyView;		
			vyDimline = vxView;	

		// set the plane where the dimline is to be placed
			Point3d ptLoc = ptOrg;
			{		
				Point3d pts[0];
				pts = ptsToolExtreme;
				pts = Line(ptOrg,nDirX*vx).orderPoints(pts);
				if(pts.length()>0)ptLoc = pts[0];
			}


			Point3d ptsDim[0];
			ptsDim.append(ptOrg+vecSide*.5*qdr.dD(vxDimline));
			ptsDim.append(ptOrg-vecSide*.5*qdr.dD(vxDimline));
			
			DimRequestChain drChain(strParentKey, vxDimline , vyDimline , _kDimPar, _kDimNone);
			Plane pn(ptLoc,vyDimline);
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
			drChain.vis(v);
			addDimRequest(drChain); // append to shop draw engine collector			
			
		}// END Depth Dimension


	// Width Dimension
		if (vecSide.isParallelTo(vzView))
		{
			vxDimline = vyView;	
			vyDimline = vxView*nDirX;	


	
		// flag if any of the quader points is outside of the shadow
			// if the tool is not at an edge and the beam has more than one rabbet parallel consider the width dimesnion to be local at the tool
			int bAtEdge;
			PlaneProfile ppTool(plTool);
			ppTool.vis(2);
			for (int x=-1;x<2;x++)
				for (int z=-1;z<2;z++)
					{
						
						if (ppTool.pointInProfile(qdr.pointAt(x,0,z))==_kPointOutsideProfile)
						{
							bAtEdge=true;
							break;	
						}
						else
							qdr.pointAt(x,0,z).vis(2);
						//	
					}
		
		// count rabbets and slots of this view direction
			int nQty;
			for (int i=0;i<vecSides.length();i++)
				if (vecSides[i].isParallelTo(vzView))
					nQty++;
			//if (nDebug>0) 	reportMessage("\n" + nQty + " rabbets and slots in view " + v + ", this one is at Edge (true/false)" + bAtEdge);	


			Point3d ptsDim[0];
			ptsDim.append(bd.extremeVertices(vxDimline));
			ptsDim.append(ptOrg+cs.vecY()*.5*dY);
			ptsDim.append(ptOrg-cs.vecY()*.5*dY);
			
		
		// if more than 1 rabbet is found and this rabbet is not at edge place local chain dimension at tool
			if (bAtEdge==false && nQty>1)
			{
			// set the plane where the dimline is to be placed
				Point3d ptLoc = ptOrg;
				{		
					Point3d pts[0];
					pts = ptsToolExtreme;
					pts = Line(ptOrg,nDirX*vx).orderPoints(pts);
					if(pts.length()>0)ptLoc = pts[0];
				}
				
				
				DimRequestChain drChain(strParentKey, vxDimline , vyDimline , _kDimPar, _kDimNone);
				Plane pn(ptLoc,vyDimline);
				ptsDim=pn.projectPoints(ptsDim);
				for (int p=0;p<ptsDim.length();p++)
				{
					drChain.addNode(ptsDim[p]);
				} 
				drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
				//drChain.setStereotype(sStereotypeLength);
				drChain.setDimStyle(sDimStyleWidth); // sets the dim style
				drChain.setMinimumOffsetFromDimLine(0); 
				drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
				drChain.vis(v);
				addDimRequest(drChain); // append to shop draw engine collector						
			}
			else// if ( bAtEdge==true)
			{
				for (int p = 0; p < ptsDim.length();p++)
				{
				// snap to outline contour
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
					ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];					
					
					pt.vis(v);
					
					DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//
					dr.setStereotype(sStereotypeWidth);//
					dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
					
					if (p==0)
						dr.setIsChainDimReferencePoint(true);	
					else
						dr.setNodeTextCumm("<>");			
					dr.vis(6); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector					
				}	
			}		
			
		}// END Depth Dimension		
		
	}// next v
	


#End
#BeginThumbnail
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
.V3?W?U_D73IP>J_$_]FM
`


#End
