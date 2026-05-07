#Version 8
#BeginDescription
version  value="1.3" date="24jun14" author="th@hsbCAD.de"
offset of angular dimline placement limited to max 3 x visible width

- dimline alignment corrected, debug methods added
- simple angled cut added

Consumes cuts and creates several dimrequests
This tsl is only executed by the shopdraw engine and to use it one
needs to append it to the ruleset of a multipage style.

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes cuts and creates several dimrequests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// History
///<version  value="1.3" date="24jun14" author="th@hsbCAD.de"> offset of angular dimline placement limited to max 3 x visible width </version>
///<version  value="1.2" date="30jan14" author="th@hsbCAD.de"> dimline alignment corrected, debug methods added</version>
///<version  value="1.1" date="02aug13" author="th@hsbCAD.de"> simple angled cut added </version>
///<version  value="1.0" date="04jun13" author="th@hsbCAD.de"> initial </version>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int bDebug=_bOnDebug;//=true;

// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeLinear","StereotypeAngular","DimStyleLinear","DimStyleAngular"};
	String sCustomMapTypes[] = { "string","string","string","string"};

// on MapIO
	if (_bOnMapIO)
	{
	// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sDummies[] = {""}; 
	// STEREOTYPES
		PropString DummyStereo(50,sDummies,T("|Stereotypes|"));
		DummyStereo.setReadOnly(true);
		
		PropString StereotypeLinear(0,"Linear","   " +T("|Linear|"));
		StereotypeLinear.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|linear dimensions|") + ". " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
		
		PropString StereotypeAngular(1,"Angular","   " +T("|Angular|"));
		StereotypeAngular.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|angular dimensions|") + ". " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));

	// DIMSTYLES
		PropString DummyDimstyles(51,sDummies,T("|Dimstyles|"));
		DummyDimstyles.setReadOnly(true);
		
		PropString DimStyleLinear(2,_DimStyles,"   " + T("|Linear|") + " " );
		DimStyleLinear.setDescription(T("|Specifies the Dimstyle of|") + " "  + T("|linear dimensions|") + ". ");
		
		PropString DimStyleAngular(3,_DimStyles,"   " + T("|Angular|") + " " );
		DimStyleAngular.setDescription(T("|Specifies the Dimstyle of|") + " "  + T("|angular dimensions|") + ". ");

	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));
		
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],"Linear");
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],"Angular");

		// [2] DimStyleLinear
		// [3] DimStyleAngular

	// find value in _Map, if found, change the property values
		int nInd=0;	
		//ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		StereotypeLinear.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		StereotypeAngular.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());		
		DimStyleLinear.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		DimStyleAngular.set(_Map.getString(sCustomMapSettings[nInd++]).trimLeft().trimRight());
		//DimAnglesOffset.set(_Map.getString(sCustomMapSettings[13]).atof());
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		
		// interpret the properties, and fill _Map
		nInd=0;
		// by checking the index default values will not be written to _Map
													//_Map.setString(sCustomMapSettings[0],sArChainContentDrill.find(ChainContentDrill));	
		//if (SegmentToArcLength>=0)				_Map.setString(sCustomMapSettings[4],SegmentToArcLength);	
													_Map.setString(sCustomMapSettings[nInd++],StereotypeLinear.trimLeft().trimRight());
													_Map.setString(sCustomMapSettings[nInd++],StereotypeAngular.trimLeft().trimRight());
		if (_DimStyles.find(DimStyleLinear)>-1)	_Map.setString(sCustomMapSettings[nInd++],DimStyleLinear);
		if (_DimStyles.find(DimStyleAngular)>-1)		_Map.setString(sCustomMapSettings[nInd++],DimStyleAngular);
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
		AnalysedCut cuts[]= AnalysedCut ().filterToolsOfToolType(tools);
		int nIndClosestCut = AnalysedCut ().findClosest(cuts,_Pt0);	

	// for testing at a beam make sure no rabbet is attached when you want tto test a slot
		if (nIndClosestCut >=0)
		{
			// found a close tool. Compose _Map as if it was coming from the shopdraw machine
			Map mpToolList = AnalysedTool().convertToMap(cuts[nIndClosestCut]);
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
	AnalysedCut cuts[]= AnalysedCut ().filterToolsOfToolType(tools);
	int nIndClosestCut = AnalysedCut().findClosest(cuts,_Pt0);

	if (nIndClosestCut <0) {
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
	String sStereotypeLinear="*";
	sStereotypeLinear= mapOption.getString(sCustomMapSettings[0]);
	String sStereotypeAngular="*";
	sStereotypeAngular= mapOption.getString(sCustomMapSettings[1]);

	String sDimStyleLinear= mapOption.getString(sCustomMapSettings[2]);
	if (sDimStyleLinear=="" && _DimStyles.length()>0) sDimStyleLinear=_DimStyles[0];	
	String sDimStyleAngular= mapOption.getString(sCustomMapSettings[3]);
	if (sDimStyleAngular=="" && _DimStyles.length()>0) sDimStyleAngular=_DimStyles[0];
	
	Display dp();
	//dp.dimStyle(sDimStyleLinear);
	
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());

// the associated genBeam
	GenBeam gb;

// this tool can be a cut	
	AnalysedCut cut;
	cut = cuts[nIndClosestCut];
	gb = cut.genBeam();

// validate the genbeam
	if (!gb.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No Beam found. !Instance erased.|"));
		eraseInstance();
		return;
	}

// the genBeam and its dependencies
	Vector3d vx=gb.vecX(),vy=gb.vecY(),vz=gb.vecZ();		//vx.vis(ptCen,1);vy.vis(ptCen,3);vz.vis(ptCen,150);
	Point3d ptCen = gb.ptCen();
	Quader qdrGb = Quader(gb.ptCen(), gb.vecX(),gb.vecY(),gb.vecZ(),gb.solidLength(), gb.solidWidth(), gb.solidHeight(),0,0,0);
	Body bd = gb.realBody();
	Body bdEnvelope = gb.envelopeBody();//bdEnvelope.vis(3);
	Body bdCutEnvelope = bdEnvelope;
	for (int i=0;i<cuts.length();i++)
		bdCutEnvelope.addTool(Cut(cuts[i].ptOrg(),cuts[i].normal()),0);

	double dSolidLength= gb.solidLength();	
	
// the tool	
	String sSubTypes[] = {_kACHip, _kACPerpendicular, _kACSimpleAngled, _kACSimpleBeveled, _kACCompound};
	String sSubType = cut.toolSubType();
	int nCutSubtype = sSubTypes.find(sSubType);
	if (nCutSubtype<0)
	{
		reportMessage("\n"+ T("|Unknown Tool Type|"));
		return;	
	}
	// do nothing for perp cuts
	if (nCutSubtype ==1)return;	
	
	Vector3d vecSide = cut.vecSide();
	Vector3d normal = cut.normal();
	Point3d ptOrg;
	CoordSys cs;
	double dX, dY, dZ;

	ptOrg = cut.ptOrg();

	Point3d ptPosEdge,ptPosOtherEdge;
	double dAngle, dBevel;
	int bIsCompound = cut.questionIsCompoundCut(normal, ptPosEdge, ptPosOtherEdge, dAngle, dBevel) ;
	
	if (bIsCompound)
	{
		ptPosEdge.vis(1);
		ptPosOtherEdge.vis(161);
			
	}


	//vecSide.vis(ptOrg,20);
	//normal.vis(_Pt0,4); 
	//qdr.vis(2);
	
// draw type on debug
	if (_bOnDebug)
	{
		Display dp(4);	
		dp.textHeight(U(30));
		dp.draw(sSubType,_Pt0,_XW,_YW,0,0,_kDeviceX);
	}	

// view directions (front, top, side)
	Vector3d vxArView[]={vx,vx, vy};
	Vector3d vyArView[]={vz,vy,vz};
	

// loop views
	// in debug the entity color defines which view to process
	int nViewStart, nViewEnd=vxArView.length();
	if (bDebug)
	{
		nViewStart=_ThisInst.color();
		if (nViewStart>nViewEnd)nViewStart=0;
		nViewEnd=nViewStart+1;
	}
	for (int v=nViewStart; v<nViewEnd; v++) 
	{
		//if(_bOnDebug && v!=1)continue;
		if (bDebug==1)reportMessage("\n   View " + v);
		PLine plOutline, plCutEnvelope; // the outline in viewing direction. required to achieve a contour where guidelines can snap to
		
		Vector3d vxView = vxArView[v];
		Vector3d vyView = vyArView[v];
		Vector3d vzView = vxView.crossProduct(vyView);

		vxView.vis(_Pt0+(v+1)*U(200)*vx, 1);
		vyView.vis(_Pt0+(v+1)*U(200)*vx, 3);
		vzView.vis(_Pt0+(v+1)*U(200)*vx, 150);
		//vecSide.vis(_Pt0+(v+1)*U(200)*vx, 2);
				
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
	
	// the bounding pline
		PLine plBound;
		PlaneProfile ppBound = bdEnvelope.shadowProfile(pn);
		plBound.createRectangle(ppBound.extentInDir(vxView),vxView,vyView);



	// the envelope contour with cuts
		PlaneProfile ppCutEnvelope = bdCutEnvelope.shadowProfile(pn);			
		plRings =ppCutEnvelope .allRings();;
		bIsOp = ppCutEnvelope .ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plCutEnvelope.area()<plRings[r].area())
				plCutEnvelope= plRings[r];
		//plCutEnvelope.vis(v);
				
	// get offseted outline
		PlaneProfile ppDimOutline = ppShadow;
		ppDimOutline.shrink(-U(5));
		plRings =ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];

	// question if this is a compound cut
		Point3d ptEdge, ptOtherEdge;
		double dAngle, dBevel;
		cut.questionIsCompoundCut(vecSide, ptEdge, ptOtherEdge, dAngle, dBevel);		

	// collect body points in plane	
		Point3d ptsPlane[] = cut.bodyPointsInPlane();

	// distinguish most aligned face
		Vector3d vecFace = qdrGb.vecD(normal);
		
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
		//ptCenter.vis(2);
		//vecFace.vis(ptCenter,20);		
	
	// cuty y
		Vector3d vy1=cut.normal().crossProduct(vzView);
		if (vy1.dotProduct(vecFace)>0)
			vy1*=-1;
		//vy1.vis(ptCenter,3);	
		
		if(sSubType==_kACHip)
		{
			
		}
		else if(sSubType==_kACPerpendicular)
		{
			
		}
		else if(sSubType==_kACSimpleAngled)
		{
			if (!vecSide.isParallelTo(vzView))continue;
			//plOutline.vis(v);
			plBound.vis(252);
		
		// collect projected points along the perp line of the cut envelope, take only extremes
			Vector3d vecLine = normal.crossProduct(vzView);
			
			Line ln(ptOrg, vecLine);
			Point3d ptsCut[] = ln.orderPoints(ln.projectPoints(pts));
			if (ptsCut.length()>1)
			{
				Point3d pt = ptsCut[ptsCut.length()-1];
				ptsCut.setLength(2);
				ptsCut[1]=pt;	
			}
			if (_bOnDebug)
			{
				Point3d ptMid;
				ptMid.setToAverage(ptsCut);
				normal.vis(ptMid,3);
			}	

		// collect the projected points on the bounding pline
			Point3d ptsInt[] = ln.orderPoints(plBound.intersectPoints(Plane(ptOrg,normal)));	
			if (ptsInt.length()<2)ptsInt = ptsCut; // just to make sure
						
		// both arrays should now contain 2 points, ordered in the same direction
			for (int i=0;i<ptsCut.length();i++)
			{
				Point3d pt = ptsCut[i];				
				Vector3d vecDir = -vecLine;
				if (i>0)vecDir*=-1;
				
			// identify relevant side for each point
				vxDimline = vxView ;	
				vyDimline = vyView ;				
				if (vyDimline.dotProduct(pt-ptCen)<0) vyDimline*=-1;
				if (vxDimline.dotProduct(pt-ptCen)<0) vxDimline*=-1;
				
				Vector3d vecX=vxDimline, vecY=vyDimline, vecOrder=vxView;
				Point3d ptsDim[0];
								
			// two dim approaches are possible
			// 1. nDimType == 1, it is a compound cut and the the point is on the common edge -> add perp dim to the edge
			// 2. nDimType == 0, it is not a compound or the point is not on the common edge -> add extension dim to the edge	
				int nDimType = bIsCompound && abs(vxDimline.dotProduct(ptEdge-pt))<dEps;
				
			// 1.
				if (nDimType==1)
				{
					//vecX = vyDimline;
					vecY.vis(ptsCut[i],3);
					//vecY = vxDimline;
					vecX.vis(ptsCut[i],1);	
					ptsDim.append(pt);
					Point3d pts2[] = Line(pt,vecX).orderPoints(plBound.intersectPoints(Plane(pt,vecY)));
					if (pts2.length()>1)ptsDim.append(pts2[1]);
					
					DimRequestChain drChain(strParentKey, vecY.crossProduct(vzView), vecY, _kDimPar, _kDimNone);
					Plane pn(pt,vecY);
					ptsDim=Line(_Pt0,-vecX).orderPoints(pn.projectPoints(ptsDim));
					
				// at least two points are required, else fall back to nDimType==0
					if (ptsDim.length()<2)
					{
						nDimType=0;	
						if (bDebug)reportMessage("\n"+scriptName()+", " + sSubType + " view" +v + " falls back to dimType= 0");
					}
					else
					{
						for (int p=0;p<ptsDim.length();p++)
						{
							
							if (bDebug)
							{
								ptsDim[p].vis(p);
								drChain.addNode(ptsDim[p], "<>Chain p" + p + " v" + v,"Chain"+p + "v="+v);
							}
							else drChain.addNode(ptsDim[p]);
						} 
						drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
						drChain.setStereotype(sStereotypeLinear);
						//drChain.setDimStyle(sDimStyleDepth); // sets the dim style
						drChain.setMinimumOffsetFromDimLine(0); 
						drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
						drChain.vis(i);
						addDimRequest(drChain); // append to shop draw engine collector	
					}						

				/* depricated version 1.2
				// add x-dim
					vecX = vxDimline;
					vecY = vyDimline;
					
					Point3d ptsDim2[] = {pt};
					ptsDim2.append(bdCutEnvelope.extremeVertices(vecX));
					ptsDim2=Line(_Pt0,vecX).orderPoints(ptsDim2);
					
					for (int p=0; p<ptsDim2.length();p++)
					{
					// do not snap to outline contour
						Point3d pt = ptsDim2[p];
						Point3d ptNext[] = plBound.intersectPoints(Plane(pt,vecX));
						ptNext = Line(pt,-vecY).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];					
						pt.vis(p+1);

						DimRequestPoint dr(strParentKey , pt, vecX, vecY);//
						dr.setStereotype(sStereotypeLinear);//
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						
						if (bDebug)
						{
							dr.setNodeTextCumm("<>Point1 p" + p + " v" + v);
						}
						else
						{
							if (p==0) dr.setIsChainDimReferencePoint(true);	
							else dr.setNodeTextCumm("<>");
						}	
						dr.vis(i+50); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector
					}	
					*/				


				}
			// 2.				
				if (nDimType==0)
				{
					pt = ptsInt[i];
					vecY = qdrGb.vecD(vecDir);//
					vecX = vecY.crossProduct(vzView);
				// assure postive alignment to view	
					if ((vecX.isParallelTo(vxView) && !vecX.isCodirectionalTo(vxView)) || (vecX.isParallelTo(vyView) && !vecX.isCodirectionalTo(vyView)))	
						vecX*=-1;					
					//vecLine.vis(ptsCut[i],2);
					ptsDim.append(pt);
					ptsDim.append(bdEnvelope.extremeVertices(vecX));
					ptsDim=Line(_Pt0,vecX).orderPoints(Plane(pt,vecY).projectPoints(ptsDim));
					
					for (int p=0; p<ptsDim.length();p++)
					{
					// do not snap to outline contour
						Point3d pt = ptsDim[p];
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecX));
						ptNext = Line(pt,-vecY).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];					
						//pt.vis(xy+1);
												
						DimRequestPoint dr(strParentKey , pt, vecX, vecY);//
						dr.setStereotype(sStereotypeLinear);//
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView

						if (bDebug)
						{
							dr.setNodeTextCumm("<>Point2 p" + p + " v" + v);
						}
						else
						{
							if (p==0) dr.setIsChainDimReferencePoint(true);	
							else dr.setNodeTextCumm("<>");
						}
						//dr.vis(i); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector
					}					
					
				}
			}

		}
		else if(sSubType==_kACSimpleBeveled)
		{
			
		}
		else if(sSubType==_kACCompound)
		{
			
		}		
		
	// for any cut except the kACCompound add an angular dimension
		if(nCutSubtype!=4 && sStereotypeAngular!="---")
		{
			Vector3d vy2=vecFace.crossProduct(vzView);
			if (vy2.dotProduct(vy1)<0)vy2*=-1;
			//vy2.vis(ptCenter,3);
				
		// calc the arc offset by text height			
			double dBeta = vy1.angleTo(vy2);
			if (abs(180-dBeta)<=dEps || abs(0-dBeta)<dEps)continue;
			double dA2 = dp.textLengthForStyle(dBeta+"°", sDimStyleLinear);
			
		// increase offset for non hips	
			if (nCutSubtype!=0)dA2*=1.5;
							
			double dB = U(100);		
			ptXLine1 =  ptCenter+vy1*dB;
			ptXLine2 =  ptCenter+vy2*dB;
			double dA = Vector3d(ptXLine1-ptXLine2).length();
	
			double dOffset = dB;
			double dMaxOffset = 3*gb.dD(vyView);
			if (dA>0) 
			{
				dOffset=dB/dA*dA2;
				if (dOffset>dMaxOffset)	dOffset=dMaxOffset;
				ptXLine1 =  ptCenter+vy1*dOffset;
				ptXLine2 =  ptCenter+vy2*dOffset;
			}
			//ptXLine2 .vis(3);
			
		// add angular request
			DimRequestAngular dr(strParentKey, ptCenter, ptXLine1, ptXLine2, (ptXLine1+ptXLine2)/2); 
			dr.addAllowedView(vzView,TRUE);//vView
			dr.setStereotype(sStereotypeAngular);
			dr.vis(6);
			addDimRequest(dr);
		}// END IF not kACCompound
		
		//qdr.vis(2);
	// an kACCompound cut	
		else if (sStereotypeLinear!="---")
		{
			pts = Line(ptCenter,-vy1).orderPoints(ptsPlane);
			
		// align dim vecs
			vxDimline = qdrGb.vecD(vecFace);
			vyDimline = qdrGb.vecD(vecFace.crossProduct(vzView));
			if (vyDimline.dotProduct(vy1)<0)vyDimline*=-1;
	
		// add dimpoints in XY	
			if (pts.length()>0)
			{
				ptXLine1 = pts[0];
				LineSeg seg = ppShadow.extentInDir(vxView);
				
				Point3d ptsDim[0];
				ptsDim.append(seg.ptStart());
				ptsDim.append(seg.ptEnd());
				ptsDim.append(ptCenter );
				ptsDim.append(ptXLine1 );	
				

				for (int xy = 0; xy < 2;xy++)
				{
					vxDimline.vis(ptCenter,xy+1);
					vyDimline.vis(ptCenter,3);
									
					ptsDim = Line(ptOrg, vxDimline).orderPoints(ptsDim);		
					for (int p = 0; p < ptsDim.length();p++)
					{
					// snap to outline contour
						Point3d pt = ptsDim[p];
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
						ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];										
						
						DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//
						dr.setStereotype(sStereotypeLinear);//
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						if (bDebug)
						{
							pt.vis(v);
							dr.setNodeTextCumm("<>Point3 p" + p + " v" + v);
						}
						else
						{
							if (p==0) dr.setIsChainDimReferencePoint(true);	
							else dr.setNodeTextCumm("<>");
						}
						dr.vis(p); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector	
					}	
				// swap vecs
					Vector3d vec = vxDimline;
					vxDimline =vyDimline;
					vyDimline = vec;
					
				}// next xy			


			}
		}
		//ptXLine1 .vis(2);
	}// next view v





#End
#BeginThumbnail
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
*V*I4X2V7WG__V6XV
`



#End