#Version 8
#BeginDescription
version  value="1.0" date="13aug13" author="th@hsbCAD.de"> 


EN
/// Consumes any Shoulder Tenon Tool and creates several dimrequests

/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.

/// The Stereotypes can be set through the dialog in the ruleset editor


DACH
/// Dieses TSL verarbeitet alle Werkzeuge vom Versatz. Die Bemassung in X-Richtung erfolgt als Kettenbemassung
/// basierend auf dem entsprechenden Stereotypen. Schnitt- und Tiefenbemassung erfolgen hingegegen lokal als einzelne Kette



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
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
	int nDebug=_ThisInst.color();

// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeLength","StereotypeDepth","StereotypeWidth","DimStyleDepth","DimStyleWidth"};
	String sCustomMapTypes[] = { "string","string","string","string","string"};

// on MapIO
	if (_bOnMapIO)
	{
	// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sDummies[] = {""}; 
	// STEREOTYPES
		PropString DummyStereo(50,sDummies,T("|Stereotypes|"));
		DummyStereo.setReadOnly(true);
		
		PropString StereotypeLength(0,"Shoulder Tenon","   " +T("|Length|"));
		StereotypeLength.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Length|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
		PropString StereotypeDepth(1,"Linear","   " +T("|Depth|"));
		StereotypeDepth.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Depth|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
		PropString StereotypeWidth(2,"Linear","   " +T("|Width|"));
		StereotypeWidth.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Width|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));
		
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],"SlotRabbet");
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],"Schnitt");
		if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],"Schnitt");


	// find value in _Map, if found, change the property values
		int nInd=0;	
		//ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		StereotypeLength.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		StereotypeDepth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());		
		StereotypeWidth.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());	
		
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
		AnalysedShoulderTenon asts[]= AnalysedShoulderTenon().filterToolsOfToolType(tools);
		int nIndClosest = AnalysedShoulderTenon ().findClosest(asts,_Pt0);
		
	// for testing at a beam make sure no rabbet is attached when you want tto test a slot
		if (nIndClosest >=0)
		{
			// found a close tool. Compose _Map as if it was coming from the shopdraw machine
			Map mpToolList = AnalysedTool().convertToMap(asts[nIndClosest ]);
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
	AnalysedShoulderTenon asts[]= AnalysedShoulderTenon().filterToolsOfToolType(tools);
	int nIndClosest = AnalysedShoulderTenon ().findClosest(asts,_Pt0);

	
	int bIsRabbet;
	if (nIndClosest <0 ) {
		reportMessage("\n"+scriptName() +": No tool found. Instance erased.");
		eraseInstance(); // calling eraseInstance will notify that the tool is not consumed.
		return;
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

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());

// this tool and the associated genBeam
	AnalysedShoulderTenon ast = asts[nIndClosest];
	GenBeam gb = ast.genBeam();
	
// validate the genbeam
	if (!gb.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No Beam found. !Instance erased.|"));
		eraseInstance();
		return;
	}

// the tool	
	String sSubType= ast.toolSubType();
	Vector3d vecSide = ast.vecSide();
	Point3d ptOrg= ast.ptOrg();
	CoordSys cs= ast.coordSys();
	//vecSide.vis(ptOrg,20);
	//cs.vis(22);	
	
// tool properties
	double dBraceAngle = ast.dBraceAngle();
	double dBraceHeight= ast.dBraceHeight();
	double dGap = ast.dGap();
	double dOuterDepth = ast.dOuterDepth();
	double dInnerDepth = ast.dInnerDepth();
	
	Vector3d vecZBrace = cs.vecZ().rotateBy(-dBraceAngle,cs.vecY());//vecZBrace .vis(ptOrg,2);
	Vector3d vecXBrace = vecZBrace .crossProduct(cs.vecY());
	
// collect tool points
	Point3d ptsAst[0];	
	Plane pnFace(ptOrg,vecSide);
	Point3d pt = ptOrg - vecZBrace *.5* dBraceHeight;
	ptsAst.append(Line(pt, vecXBrace).intersect(pnFace,0));ptsAst[0].vis(0);	
	if (dInnerDepth>0)
	{
		pt = Line(pt, vecXBrace).intersect(pnFace,-dInnerDepth);
		ptsAst.append(pt);	pt.vis(ptsAst.length()-1);
		pt = Line(ptsAst[ptsAst.length()-1], vecZBrace).intersect(pnFace,0);
		ptsAst.append(pt);	pt.vis(ptsAst.length()-1);
	}

	if (dOuterDepth >0)
	{
		Vector3d vecOuter = (-vecSide).rotateBy(-dBraceAngle*.5,cs.vecY());
		pt = ptOrg + vecZBrace *.5* dBraceHeight;
		pt = Line(pt, vecXBrace).intersect(pnFace,0);
		ptsAst.append(pt);	pt.vis(ptsAst.length()-1);		
		pt = Line(pt, vecOuter).intersect(pnFace,-dOuterDepth);
		pt = Line(ptsAst[ptsAst.length()-1], vecOuter).intersect(pnFace,-dOuterDepth);
		ptsAst.append(pt);	pt.vis(ptsAst.length()-1);
	}
	
// get the ast outline hull to ignore the ast area for snap points
	PLine plAstHull;
	plAstHull.createConvexHull(Plane(ptOrg,cs.vecY()),ptsAst);
	
// the genBeam and its dependencies
	Vector3d vx=gb.vecX(),vy=gb.vecY(),vz=gb.vecZ();		//vx.vis(ptCen,1);vy.vis(ptCen,3);vz.vis(ptCen,150);
	Point3d ptCen = gb.ptCen();
	Quader qdrGb = ast.genBeamQuader();//Quader(gb.ptCen(), gb.vecX(),gb.vecY(),gb.vecZ(),gb.solidLength(), gb.solidWidth(), gb.solidHeight(),0,0,0);
	Body bd = gb.realBody();

// the genbeam extremes in X, collect closest ref point
	Point3d ptsExtr[] = bd.extremeVertices(vx);
	Point3d ptRef = ptCen;
	Vector3d vxOrder = vx;
	if (ptsExtr.length()>0)
	{
		double d1 = abs(vx.dotProduct(ptOrg-ptsExtr[0]));
		double d2 = abs(vx.dotProduct(ptOrg-ptsExtr[1]));
		if (d1<d2)ptRef = ptsExtr[0];
		else 
		{
			ptRef = ptsExtr[1];
			vxOrder*=-1;	
		}
	}
	ptsAst = Line(ptOrg,vxOrder).orderPoints(ptsAst);

// main AST view
	{
		Vector3d vxView = vx;
		Vector3d vzView=vx.crossProduct(vecSide);
		Vector3d vyView = vxView.crossProduct(-vzView);	
		
		PLine plOutline; // the outline in viewing direction. required to achieve a contour where guidelines can snap to	
		
	// preset the standard dim direction to the view
		Vector3d vxDimline = vxView ;
		Vector3d vyDimline = vyView ;			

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

	// get offseted outline
		PlaneProfile ppDimOutline = ppShadow;
		ppDimOutline.joinRing(plAstHull,_kAdd);		
		ppDimOutline.shrink(-U(5));

		plRings =ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];
				
		plOutline.vis(4);


	// add X-Dim
		Point3d ptsDim[0];
		ptsDim = ptsAst;
		ptsDim.append(ptRef);
		ptsDim = Line(ptOrg,vxOrder).orderPoints(ptsDim);
		String sStereotype = sStereotypeLength;
		if (sStereotype!="---")
		{
			for (int p=0; p<ptsDim.length();p++)
			{
			// snap to outline contour
				Point3d pt = ptsDim[p];
	
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline ));
				ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];					
				//pt.vis(xy+1);
				
				DimRequestPoint dr(strParentKey , pt, vxDimline , vyDimline );//
				dr.setStereotype(sStereotype);//
				dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
				
				if (p==0) dr.setIsChainDimReferencePoint(true);	
				else if (nDebug>0)dr.setNodeTextCumm("<>"+ sSubType);	
				else dr.setNodeTextCumm("<>");	
				//dr.vis(p); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector
			}
		}

	// add y chain(s)
		sStereotype = sStereotypeDepth;
		if (sStereotype!="---")
		{		
			if (ptsAst.length()>1)
			{
				ptsDim.setLength(0);
				ptsDim.append(ptsAst[0]);
				ptsDim.append(ptsAst[1]);
	
				Vector3d vecX=vyDimline, vecY=-vxDimline;
				if (vecX.dotProduct(vyView)<0)vecX*=-1;
				DimRequestChain drChain(strParentKey, vecX , vecY, _kDimPar, _kDimNone);
				Plane pn(ptsDim[0],vecY);
				ptsDim=Line(ptOrg,-vecX).orderPoints(pn.projectPoints(ptsDim));
				if (ptsDim.length()>1)
				{
					for (int p=0;p<ptsDim.length();p++)
					{
						drChain.addNode(ptsDim[p]);//, sSubType, sSubType);
					} 
					drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
					drChain.setStereotype(sStereotype);
					//drChain.setDimStyle(sDimStyleDepth); // sets the dim style
					drChain.setMinimumOffsetFromDimLine(0); 
					drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
					drChain.vis(1);
					addDimRequest(drChain); // append to shop draw engine collector
				}				
			}
					
			// if the AST has an inner and outer depth create two chains
			if (ptsAst.length()>3)
			{
				ptsDim.setLength(0);
				ptsDim.append(ptsAst[ptsAst.length()-1]);
				ptsDim.append(ptsAst[ptsAst.length()-2]);
	
				Vector3d vecX=vyDimline, vecY=-vxDimline;
				if (vecX.dotProduct(vyView)<0)vecX*=-1;
				DimRequestChain drChain(strParentKey, vecX , vecY, _kDimPar, _kDimNone);
				Plane pn(ptsDim[0],vecY);
				ptsDim=Line(ptOrg,-vecX).orderPoints(pn.projectPoints(ptsDim));
				if (ptsDim.length()>1)
				{
					for (int p=0;p<ptsDim.length();p++)
					{
						drChain.addNode(ptsDim[p]);//, sSubType, sSubType);
					} 
					drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
					drChain.setStereotype(sStereotype);
					//drChain.setDimStyle(sDimStyleDepth); // sets the dim style
					drChain.setMinimumOffsetFromDimLine(0); 
					drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
					drChain.vis(2);
					addDimRequest(drChain); // append to shop draw engine collector
				}				
			}
		}
		
				
	}	
// END main AST view	



#End
#BeginThumbnail

#End
