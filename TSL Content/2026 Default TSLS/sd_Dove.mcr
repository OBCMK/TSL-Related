#Version 8
#BeginDescription
version   value="1.4" date="24may17" author="thorsten.huck@hsbcad.com"
simpleAngledDove and HeadPerpendicular added
edge description refined 
supports edge description if parent tool is of type tsl and has at least one hardware component attached or contains a model description 

Consumes AnalysedDoves creates aligned dimension requests

/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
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
/// <summary>
/// Consumes AnalysedDoves creates aligned dimension requests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

/// History
///<version   value="1.4" date="24may17" author="thorsten.huck@hsbcad.com"> SimpleAngledDove and HeadPerpendicular added </version>
///<version   value="1.3" date="04apr17" author="thorsten.huck@hsbcad.com"> edge description refined </version>
///<version   value="1.2" date="03apr17" author="thorsten.huck@hsbcad.com"> supports edge description if parent tool is of type tsl and has at least one hardware component attached or contains a model description </version>
///<version   value="1.1" date="27feb17" author="thorsten.huck@hsbcad.com"> bugfix stereotype  </version>
///<version   value="1.0" date="08feb17" author="thorsten.huck@hsbcad.com"> initial  </version>


// constants //region
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("No"), T("Yes")};
	//endregion


	String sDescStereo2 = T("|dimensions, <Empty> = dimension will be suppressed|");
	String sDescStereo =  T("|Defines the stereotype of|");
	String sDRP = T("|Dimrequest Point|");
	String sDRC = T("|Dimrequest Chain|");
	String sAlignedDRC = T("|Aligned Dimrequest Chain|");

// set a variable for a set of blank charactres to reuse same namings
	String sSpace1,sSpace2;
	
// Dimrequest Point
	category = sDRP;
	String sStereoDrpName = T("|Stereotype|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoDrp(nStringIndex++,"*", sStereoDrpName);
	sStereoDrp.setDescription(sDescStereo + sStereoDrpName + " " + sDescStereo2 );
	sStereoDrp.setCategory(category);

// Dimrequest Chain
	category = sDRC;
	String sStereoDrcName = T("|Stereotype|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoDrc(nStringIndex++,"*", sStereoDrcName);
	sStereoDrc.setDescription(sDescStereo + sStereoDrcName + " " + sDescStereo2 );
	sStereoDrc.setCategory(category);


	double dSnapOffset = U(5);

		

// bOnInsert (debug only)
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
				sEntries[i] = sEntries[i].makeUpper();	
			if (sEntries.find(sKey)>-1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(T("|_LastInserted|"));					
		}		
		showDialog();
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint();
		_ThisInst.setColor(3);
		return;
	}	
//end on insert________________________________________________________________________________	


// on MapIO or on shopdraw
	if (_bOnMapIO || (_Entity.length()>0 && _GenBeam.length()<1))
	{
		int nInd;
		String sKey;
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrp.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoDrpName+": " + sStereoDrp);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrc.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoDrcName+": " + sStereoDrc);	 nInd++;}	
	}

// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
						
	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		_Map.setString(nInd++,sStereoDrp);
		_Map.setString(nInd++,sStereoDrc);		
		return;
	}// END IF bOnMapIO_______________________________________________________



// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

//// Display
//	Display dp(-1);
//	dp.textHeight(U(40));

// get the defining entity
	Entity entDef;
	GenBeam gbDef;
	Body bdDef;
	
// the multipage entity
	Entity entCollector;
	
// model insert (debugging)
	if (_GenBeam.length()>0)
	{
		gbDef = _GenBeam[0];
		entDef = gbDef ;	
		bDebug=true;	
		
	// select the corresponding multipage for enhanced debugging of view dependencies
	// TriggerSelectMultipage
		String sTriggerGetMultiPage = T("|Select multipage|");
		addRecalcTrigger(_kContext, sTriggerGetMultiPage );
		if (_bOnRecalc && _kExecuteKey==sTriggerGetMultiPage )
		{
			_Entity.setLength(0);
			_Entity.append(getEntity(sTriggerGetMultiPage));
			setExecutionLoops(2);
			return;
		}
		
	// get potential multipage as the entCollector
		if (_Entity.length()>0 && _Entity[0].typeDxfName()=="HSBCAD_MULTIPAGE")
		{
			entCollector = _Entity[0];
			setDependencyOnEntity(entCollector);
		}	
	}
// shopdraw mode
	else if (_Entity.length()>0)
	{
		entDef = _Entity[0];
		gbDef =(GenBeam)entDef;
		if (!gbDef.bIsValid())
		{
			reportMessage("\n" + scriptName() + " " + T("|No defining genbeam found|"));
			return;
		}

	// Viewport Data: get entCollector from map
		Map map = _Map.getMap("Generation");	
		entCollector=map.getEntity("entCollector");
		if (0 && entCollector.bIsValid())
		{
		// attach rule set property set to the entity
			if(0 && bDebug)
			{
				Map mapProperties;

				String sPropSetNames[] = entCollector.attachedPropSetNames();
				
			// propset not found
				if (sPropSetNames.find(scriptName())<0)
				{
//					mapProperties.setString(sToolTypeFilterName, sToolTypeFilter);
//					mapProperties.setString(sToolNameFilterName, sToolNameFilter);
//					mapProperties.setString(sFilterModeName, sFilterMode);
//					String s;
//				//X
//					s=sCategoryX + " ";		
//					
//					mapProperties.setString(s+sRequestTypeXName, sRequestTypeX);
//					mapProperties.setString(s+sDimTypeXName, sDimTypeX);					

				}
			// propset found
				else
				{
					String sKey;
//					mapProperties = entCollector.getAttachedPropSetMap(scriptName());
//					sKey = sToolTypeFilterName;	if (mapProperties.hasString(sKey ))sToolTypeFilter.set(mapProperties.getString(sKey));
//					sKey = sToolNameFilterName;	if (mapProperties.hasString(sKey ))sToolNameFilter.set(mapProperties.getString(sKey));
		
				}
			}
		}				
	}

// error reporting
	if (!entDef.bIsValid())
	{
		reportMessage("\n" + scriptName() + ": " +T("|Could not find defining entity.|"));
		eraseInstance();
		return;
	}

// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");

	
// collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}

// the coordSys vectors of the defining entity, may be realigned and overwritten in dependency of the main view
	CoordSys csDef = gbDef.coordSys();
	Vector3d vecX = csDef.vecX();
	Vector3d vecY = csDef.vecY();
	Vector3d vecZ = csDef.vecZ();
	Point3d ptCen = gbDef.ptCenSolid();
	bdDef = gbDef.envelopeBody(false,true);
	
	double dX = gbDef.solidLength();
	double dY = gbDef.solidWidth();
	double dZ = gbDef.solidHeight();
	

// declare a quader of the defining entity to achive most aligned directions
	Quader qdrDef(ptCen, vecX, vecY, vecZ, dX, dY, dZ,0,0,0);
	qdrDef.vis(4);


// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 	
	String toolTypes[] = {"AnalysedDove","AnalysedDoveSugi"};
	AnalysedDove doves[0];
	AnalysedDovesugi sugis[0];
	{
//	// get certain tools of type
//		int nBeamcutTypeFilter[] = {0,1,4,5};
//		if (nBeamcutTypeFilter.find(nToolTypeFilter)>-1) beamcuts=AnalysedBeamCut().filterToolsOfToolType(allTools);
//		int nHouseTypeFilter[] = {0,2,4,6};
//		if (nHouseTypeFilter.find(nToolTypeFilter)>-1) 	houses= AnalysedHouse ().filterToolsOfToolType(allTools);
//		int nMortiseTypeFilter[] = {0,3,5,6};
//		if (nMortiseTypeFilter.find(nToolTypeFilter)>-1) 	
		 	doves= AnalysedDove().filterToolsOfToolType(allTools);		
	}
	AnalysedTool tools[0];
	for(int i=0;i<doves.length();i++)tools.append(doves[i]);


// report what we have got debug
	if (bDebug)
	{
		reportMessage("\n\n	Tool list: " +tools.length() + " tool(s).");
		int c=0;
		for(int i=0;i<tools.length();i++)
		{
			AnalysedTool tool=tools[i];
			int toolType = toolTypes.find(tool.toolType());
			if (toolType<0)continue;
			
			reportMessage("\n		" + i + " = " + toolTypes[toolType]  + " - " + tool.toolSubType());
			CoordSys cs;
			Vector3d vecSide;
			if (toolType==0)//"AnalysedDove")
			{
				AnalysedDove t = (AnalysedDove)tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=1;
			}
			else if (toolType==1)//"AnalysedHouse")
			{
				AnalysedDovesugi t = (AnalysedDovesugi)tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=2;
			}
			//cs.vis(c);
			//vecSide.vis(cs.ptOrg(),i);		
		}
		reportMessage("\n");	
	}
	
	
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();	

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};

// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");

		vecXViews.setLength(0);
		vecYViews.setLength(0);
		
	 //order views by user id, empty ID's move to last
		for(int i=0;i<viewDatas.length();i++)
			for(int j=0;j<viewDatas.length()-1;j++)
			{
				String sUserId1 =viewDatas[j].viewUserId();
				String sUserId2 =viewDatas[j+1].viewUserId();
				if ((sUserId1>sUserId2 && sUserId2.length()>0) || (sUserId1.length()==0 && sUserId2.length()>0))
					viewDatas.swap(j,j+1);
			}
	
	// loop viewDatas, note that the viewData.coordSys() was potentially modified to a new orientation
	// the coordSys expresses now the view.coordSys in model	
	
	// the first view overrides the internal coordSys of the defining entity for the UI to achieve X, Y and Z	
		for(int i=0;i<viewDatas.length();i++)
		{
			ViewData viewData = viewDatas[i];
			String sUserId1 =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();;
			vecXViews.append(cs.vecX());
			vecYViews.append(cs.vecY());
			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());

		//the first view overrides the internal coordSys of the defining entity
			if(i==0)
			{
				vecX = cs.vecX();
				vecY = cs.vecY();
				vecZ = cs.vecZ();
			}
		
		}
	}
	vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);
	
// declare three arrays of vectors which store the dimension which have been placed
// initally they are all zero length vecs
	Vector3d vecADims[tools.length()];
	Vector3d vecBDims[tools.length()];
	Vector3d vecCDims[tools.length()];	
	
// set test view for debug
	int nTestView=-1;
	if (bDebug)nTestView=(_ThisInst.color()>-1 && _ThisInst.color()<3?_ThisInst.color():-1);

		
// loop views
	for (int v=0; v<vecXViews.length(); v++) 
	{	
	// max 3 views allowed for dimensions
		if (v>2)continue;
		
		if (_bOnDebug && nTestView>-1 && nTestView!=v)
		{
			reportMessage("\nDEBUG: skipping view " + v);
			continue;
		}
			
	// the view	
		Vector3d vecXView = vecXViews[v];vecXView .normalize();
		Vector3d vecYView = vecYViews[v];vecYView .normalize();
		Vector3d vecZView = vecXView.crossProduct(vecYView);	
		//vecXView .vis(_Pt0,1);
		//vecYView .vis(_Pt0,3);
		if(bDebug)reportMessage("\n\n"+ scriptName() + " starting view "+v + " vecXView: " + vecXView + " vecYView: " + vecYView);
				
	// get outline
		Plane pnZ(ptCen ,vecZView);

	// get contour
		PlaneProfile ppContour=bdDef.shadowProfile(pnZ);
		LineSeg segContour=ppContour.extentInDir(vecXView);
		segContour.vis(v);
		Point3d ptsExtremes[] = {segContour.ptStart(), segContour.ptEnd()};

	// get the contour, and add all openings
		PLine plRings[] =ppContour.allRings();;
		int bIsOp[] = ppContour.ringIsOpening();		
		PLine plContour;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plContour.area()<plRings[r].area())
				plContour= plRings[r];	
			
	// get offseted outline
		PLine plOutline, plBox;
		PlaneProfile ppDimOutline = ppContour;
		ppDimOutline.shrink(-dSnapOffset);
		plRings=ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];	
		plOutline.vis(v);
		LineSeg segBox =ppDimOutline.extentInDir(vecXView);
		plBox.createRectangle(segBox,vecXView,vecYView);
		
		
	// a collector of linear and chain requests
		Map mapLinearRequests,mapChainRequests, mapMultiViewRequests;	
		
		
		
	// loop tools
		String sStereotype="*";
		for(int i=0;i<tools.length();i++)
		{
			AnalysedTool tool=tools[i];
			int toolType = toolTypes.find(tool.toolType());
			if (toolType<0)continue;	
			
			String subType = tool.toolSubType();	

			Point3d ptOrg;// = xx.ptOrg();
			CoordSys csTool;// = xx.coordSys();
			Vector3d vecSide, vecFree,vecDim;


			AnalysedDove dove;
			AnalysedDovesugi sugi;
			
			if (toolType==0)		{AnalysedDove t = (AnalysedDove)tool;	dove=t;			csTool= t.coordSys();	ptOrg = t.ptOrg();	vecSide = t.vecSide();}
			else if (toolType==1)	{AnalysedDovesugi t = (AnalysedDovesugi)tool; sugi=t;	csTool= t.coordSys();	ptOrg = t.ptOrg();	vecSide = t.vecSide();}

		// get first hardware model or modelDescription if attached
			String sModel;
			Entity tent = tool.toolEnt();
			if (tent.bIsValid() && tent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)tent;
				HardWrComp hwcs[] = tsl.hardWrComps();
				if (hwcs.length()>0)
					sModel = hwcs[0].articleNumber();
				else
					sModel = tsl.modelDescription();
			}


			//csTool.vis(toolType);
			
			//if(bDebug)	dp.draw(subType, ptOrg,vecX, vecY,0,0,_kDevice);
			
		// distinguish doves along edge
			int bOnEdge = csTool.vecY().isPerpendicularTo(vecZ);		

		// add description of edge doves in in main view
			if (sModel.length()>0 && bOnEdge && vecZ.isParallelTo(vecZView))
			{
				Point3d ptLocation = ptOrg;
				Vector3d vecTextDirection = csTool.vecY();
				Vector3d vecTextOffsetDirection = vecTextDirection.crossProduct(-vecZView);
			// get split segments against contour and relocate to middle of all segs
				LineSeg segs[] = ppContour.splitSegments(LineSeg(ptOrg-vecTextDirection*U(10e4),ptOrg+vecTextDirection*U(10e4)), true);
				Point3d pts[0];
				for (int s=0;s<segs.length();s++) 
				{ 
					//segs[s].vis(1); 
					pts.append(segs[s].ptStart());
					pts.append(segs[s].ptEnd());
				}
				pts = Line(ptLocation,vecTextDirection).orderPoints(pts);
				if (pts.length()>0)
					ptLocation=(pts[0]+pts[pts.length()-1])/2;
				ptLocation.vis(1);

				
			// add text	
				DimRequestText drtL(sParentKey, sModel, ptLocation, vecTextDirection, vecTextOffsetDirection);
				drtL.addAllowedView(vecZView, true);
				drtL.setShowLeaderLine(false);
				drtL.setStereotype(sStereoDrp);//
				drtL.vis(63);
				addDimRequest(drtL);	
			}				
			
		// add _kADoPerpendicular
			int bIsPointRequest = true;
			
			if (subType==_kADoPerpendicular || subType=="_kADoNone")
			{
			
			// skip dimension if in vecZView 
				if (csTool.vecX().isParallelTo(vecZView))
				{ continue;}
			
			// set to chain request
				if (!csTool.vecX().isPerpendicularTo(vecXView) && !csTool.vecX().isPerpendicularTo(vecYView))
					bIsPointRequest=false;
				vecDim = csTool.vecX();
				
				//csTool.vis(4);
			}
			else if (subType==_kADoRotated || subType==_kADoHeadSimpleAngled || subType==_kADoHeadPerpendicular)
			{
			
			// skip dimension if in vecZView 
				if (csTool.vecX().isParallelTo(vecZView) || !csTool.vecX().isPerpendicularTo(vecZView))
				{ continue;}
				bIsPointRequest=false;
				vecDim = csTool.vecX();
				//csTool.vis(6);
			}
			else
			{
				reportMessage("\n"+scriptName() + " " + subType + " not supported.");
				continue;
			}
			
		// align vecDim to view
			if (vecDim.isParallelTo(vecXView))vecDim=vecXView;
			else if (vecDim.isParallelTo(vecYView))vecDim=vecYView;

			if (vecDim.isPerpendicularTo(vecZView))
			{	
				if (!vecADims[i].bIsZeroLength()) {continue;}
				else vecADims[i]=vecDim;
			}
			else if (vecDim.isParallelTo(vecY))
			{	
				if (!vecBDims[i].bIsZeroLength()) {continue;}
				else vecBDims[i]=vecDim;
			}
			else if (vecDim.isParallelTo(vecZ))
			{	
				if (!vecCDims[i].bIsZeroLength()) {continue;}
				else vecCDims[i]=vecDim;	
			}	
			
			Vector3d vecPerp = csTool.vecZ();//vecSide.crossProduct(vecDim).crossProduct(-vecDim);
			vecPerp.normalize();
			vecPerp.vis(ptOrg,3);
			
		// set request
			Map mapDim;
			mapDim.setVector3d("vecDimLineDir", vecDim);
			mapDim.setVector3d("vecPerpDimLineDir", vecPerp);
			mapDim.setPoint3d("ptRef", ptOrg);
			mapDim.setString("modelDescription", sModel);

		// collect request	
			if (bIsPointRequest)
				mapLinearRequests.appendMap("DimRequest",mapDim);
			else
				mapChainRequests.appendMap("DimRequest",mapDim);	
	
		}// next i			
	
	// declare location of potential description
		
	
	// LINEAR REQUESTS
		if (mapLinearRequests.length()>0 && sStereoDrp.length()>0)
		{
			Point3d ptsRef[0];
			String sDescriptions[0];
			Vector3d vecDimDirs[0];
			Vector3d vecPerpDirs[0];
			Vector3d vecPerpUniques[0];
			
		// get linear requests			
			for (int i=0;i<mapLinearRequests.length();i++) 
			{
				Map map = mapLinearRequests.getMap(i);
				ptsRef.append(map.getPoint3d("ptRef"));
				sDescriptions.append(map.getString("modelDescription"));
				vecDimDirs.append(map.getVector3d("vecDimLineDir"));
				Vector3d vecPerp =map.getVector3d("vecPerpDimLineDir");
				vecPerpDirs.append(vecPerp);
				if (vecPerpUniques.find(vecPerp)<0)
					vecPerpUniques.append(vecPerp);	
			}
	
		// append request per unique direction
			for (int i=0;i<vecPerpUniques.length();i++) 
			{
				Vector3d vecPerpUnique=vecPerpUniques[i];
				Point3d ptsDim[0];
				String sDescription;
				
				Vector3d vecDir,vecPerp;
				for (int p=0;p<vecPerpDirs.length();p++) 
				{
					if (!vecPerpDirs[p].isCodirectionalTo(vecPerpUnique))
						continue;
					
					ptsDim.append(ptsRef[p]);

					if (sDescription.find(sDescriptions[p],0)<0)
						sDescription+=sDescriptions[p];
					
					vecDir=vecDimDirs[p];
					vecPerp=vecPerpDirs[p];	
				}// next p
				
			// add extremes
				Line ln;
				if (ptsDim.length()>0)
				{
					ln = Line(ptsDim[0],vecDir);
					ptsDim.append(ptsExtremes);					
				}

			// add requests
				ptsDim = Line(_Pt0,vecDir).orderPoints(ptsDim);
				for (int p = 0; p < ptsDim.length();p++)
				{
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
					ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
					
					DimRequestPoint dr(sParentKey , pt, vecDir, vecPerp);//					
					dr.setStereotype(sStereoDrp);//
					
					if (p==0)	dr.setIsChainDimReferencePoint(true);	
					else			dr.setNodeTextCumm("<>");
					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					dr.vis(v+1); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector
				}// next p
				
			// distinguish doves along edge
				int bOnEdge = !vecDir.isPerpendicularTo(vecZ);		
				
			// add description in main view
				if (sDescription.length()>0 && v==0 && !bOnEdge)
				{
					ptsDim = ln.projectPoints(ptsDim);
					Point3d ptLocation;
					ptLocation.setToAverage(ptsDim);
					ptLocation=ppContour.closestPointTo(ptLocation);
					ptLocation.vis(i);
					Vector3d vecTextOffsetDirection = vecPerp;
					ppContour.vis(6);
					if (ppContour.pointInProfile(ptLocation+vecPerp*(dEps))!=_kPointOutsideProfile)
					{
						vecTextOffsetDirection*=-1;
						ptLocation.transformBy(-vecPerp*2*(dEps));
					}
					//ptLocation.transformBy(vecTextOffsetDirection*dSnapOffset);	
					vecTextOffsetDirection.vis(ptLocation,i);
					Vector3d vecTextDirection = vecTextOffsetDirection.crossProduct(vecZView);
					vecTextDirection.vis(ptLocation,2);
					
				// the exact text location cannot be set (version 22.0.19.1007)	
					DimRequestText drt(sParentKey, sDescription, ptLocation, vecTextDirection, vecTextOffsetDirection);
					drt.addAllowedView(vecZView, true);
					drt.setShowLeaderLine(false);
					drt.setStereotype(sStereoDrp);//
					drt.vis(3);
					addDimRequest(drt);	
				}
				
			}// next i

		}// END LINEAR REQUESTS______________________
		
	// CHAIN REQUESTS
		if (mapChainRequests.length()>0)
		{
			SipEdge edges[0];
			Sip sip;
			if (gbDef.bIsKindOf(Sip()))
			{
				sip =(Sip)gbDef;
				edges = sip.sipEdges();
			}
		
			Point3d ptsRef[0];
			Vector3d vecDimDirs[0];
			Vector3d vecPerpDirs[0];
			Vector3d vecPerpUniques[0];
			Point3d ptsRefUniques[0];
			
		// collect unique chain requests			
			for (int i=0;i<mapChainRequests.length();i++) 
			{
				Map map = mapChainRequests.getMap(i);
				Point3d ptRef = map.getPoint3d("ptRef");
				ptsRef.append(ptRef);
				vecDimDirs.append(map.getVector3d("vecDimLineDir"));
				Vector3d vecPerp =map.getVector3d("vecPerpDimLineDir");
				vecPerpDirs.append(vecPerp);

			// find same plane
				int n=-1;
				for (int j=0;j<vecPerpUniques.length();j++) 
				{ 
					if (vecPerpUniques[j].isParallelTo(vecPerp) && abs(vecPerp.dotProduct(ptRef-ptsRefUniques[j]))<dEps)
					{
						n=j;
						break;
					}
				}
			// add at least one
				if (n<0 || vecPerpUniques.length()<1)
				{
					vecPerpUniques.append(vecPerp);
					ptsRefUniques.append(ptRef);
				}
			}

		// append request per unique direction
			for (int i=0;i<vecPerpUniques.length();i++) 
			{
				Vector3d vecPerpUnique=vecPerpUniques[i];
				vecPerpUnique.vis(_Pt0,3);
				Point3d ptsDim[0];			
				Vector3d vecDir,vecPerp;
				for (int p=0;p<vecPerpDirs.length();p++) 
				{

					Point3d ptRef = ptsRef[p];
					if (!vecPerpDirs[p].isCodirectionalTo(vecPerpUnique) && abs(vecPerpDirs[p].dotProduct(ptRef-ptsRefUniques[i]))>dEps)
						continue;
					
					vecPerpDirs[p].vis(_Pt0,2);
					ptsDim.append(ptRef);
					vecDir=vecDimDirs[p];
					vecPerp=vecPerpDirs[p];						
				}// next p
				
			// distinguish rotated/angled
				int bOnEdge = !vecDir.isPerpendicularTo(vecZ);//!vecDir.isParallelTo(vecX) && !vecDir.isParallelTo(vecX);
				
				
			// add extreme points of edge
				if (!bOnEdge && ptsDim.length()>0)
				{
					Point3d pt = ptsDim[0];
					double dMin= U(10e6);
					SipEdge edge;
					for (int e=0;e<edges.length();e++) 
					{ 
						pt.transformBy(vecZ*vecZ.dotProduct(edges[e].ptMid()-pt));
						double d = abs(edges[e].vecNormal().dotProduct(pt-edges[e].ptMid()));
						if (d<dMin)
						{
							dMin = d;
							edge = edges[e];
						}
					}
// edge detection buggy for ceratin subtypes
//					PLine pl =edge.plEdge();
//					pl.transformBy(vecZ*U(10));
//					pl.vis(2);
					if (edge.plEdge().length()>dEps)
						ptsDim.append(edge.plEdge().vertexPoints(true));
				}
			// add extremes on edge
				if (bOnEdge && ptsDim.length()>0)
				{
					Point3d pt;
					if (Line(ptsDim[0], vecDir).hasIntersection(Plane(ptCen-vecZ*.5*dZ,vecZ),pt))
						ptsDim.append(pt);
					if (Line(ptsDim[0], vecDir).hasIntersection(Plane(ptCen+vecZ*.5*dZ,vecZ),pt))
						ptsDim.append(pt);
				}
				
				
				
				DimRequestChain drChain(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);				
				for (int p=0;p<ptsDim.length();p++)		{
					if (p==0 || ptsDim.length()<3)
						drChain.addNode(ptsDim[p],"<>" ," ");	
					else
						drChain.addNode(ptsDim[p],"<>" ,"<>");		
				} 
	
				drChain.setStereotype(sStereoDrc);
				drChain.setMinimumOffsetFromDimLine(U(100)); 
				drChain.setDeltaOnTop(true);
				drChain.addAllowedView(vecZView, true);//bAlsoReverseDirection);		
				drChain.vis(v);
				addDimRequest(drChain); // append to shop draw engine collector		
				
				
				
			}
	

			
		}
	// END CHAIN REQUESTS ___________________________

	}/// next v	
	
	
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BJDVI65O?VUA-<QI=W6[R82WS/M
M!)('H`.M6Z`"BBB@`HHHH`***J6.I66II,]C<QW"0RF&1HSD!QC(S[9%`%NB
MBB@`HHHH`****`"BBB@`HHHH`**:S*B%G8*H&22<`4D<B2QK)&=R,,J?44`/
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHKC/''BK^RK8Z?92?Z;*/G8?\LE/]3V_/TK*M6C1@YR-\/AYXBHJ<-V
M0Z]\0X]-U&2SL;9+GR^'D+X&[N!ZXKGKWXIZI#`T@MK.-1T^5B?YURMI:SWM
MU';6T;232-A5'4US6L_:(]3GM+A#&]O(T90]B#@UX4,5B:TF[V7]:'UU/+,'
M32@XIR\_S/H;P1X@?Q+X8@OY]GVC>\<P08`8'C_QTJ?QK4UNZELM`U&[@(6:
M"UED0D9`95)'\J\H^"^K^5J%_H[M\LR">('^\O##\01_WS7J/B;_`)%36/\`
MKQF_]`->[AY<\$SY;,:'L,1**VW7S/GSX7:C>:K\7-/O+^YDN;F03%Y)&R3^
MZ?\`3VKZ8KY&\!^(+7PMXOL]8O(II8(%D#)"`6.Y&48R0.I'>O3;G]H)!,1:
M^'6:+LTMWM8_@%./SKMJP<I:(\BC4C&/O,]LHKA_!'Q.TKQI,UFD,EEJ"KO^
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
G`<G<6.NZIM6Y5%13D`E0!^7-=+9PM;6,$#D%HXPI(Z<"IZ*`/__9
`







#End