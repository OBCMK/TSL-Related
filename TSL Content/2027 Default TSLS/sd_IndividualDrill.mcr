#Version 8
#BeginDescription
Consumes AnalysedDrills. Creates text, chain and aligned dimension requests.

version value="1.4" date="15may18" author="thorsten.huck@hsbcad.com"
supports file based exclude list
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
/// <History>//region
/// <version value="1.4" date="15may18" author="thorsten.huck@hsbcad.com"> supports file based exclude list </version>
/// <version value="1.3" date="14may18" author="thorsten.huck@hsbcad.com"> chain dimension includes all extreme points, text location with offset, individual dimensions changed to chain request </version>
/// <version value="1.2" date="19apr18" author="thorsten.huck@hsbcad.com"> initial </version>
/// </History>

/// <remark>
/// Sample of exclude list definition
///	<lst nm="ToolEnt[]">
///		<lst nm="ToolEnt">
///			<int nm="Exclude" vl="1"/>
///			<str nm="ToolEnt" vl="hsbCLT-Lift"/>
///		</lst>
///		<lst nm="ToolEnt">
///			<int nm="Exclude" vl="1"/>
///			<str nm="ToolEnt" vl="hsbCLT-Lifter"/>
///		</lst>
///		<lst nm="ToolEnt">
///			<int nm="Exclude" vl="1"/>
///			<str nm="ToolEnt" vl="hsbGrainDirection"/>
///		</lst>
///	</lst>
///
/// </remark>

/// <summary>
/// Consumes AnalysedDrills. Creates text, chain and aligned dimension requests.
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_PanelEnt, Hsb_SheetEnt or Hsb_BeamEnt
/// </insert>

/// <remark>
/// Requires sd_OptimzeViewOrientation to be part of the ruleset definition
/// </remark>

//endregion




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
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	//endregion

	String sDescStereo2 = T("|dimensions, <Empty> = dimension will be suppressed|");
	String sDescStereo =  T("|Defines the stereotype of|");


// SETTINGS //region
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sScript = _bOnDebug?"sd_IndividualDrill":scriptName();
	Map mapSetting;

// find settings file
	String sFolders[]=getFoldersInFolder(sPath); 
	int bPathFound;
	if (_bOnInsert)
		bPathFound= sFolders.find(sFolder)>-1?true:makeFolder(sPath+"\\"+sFolder);	
	String sFullPath = sPath+"\\"+sFolder+"\\"+sScript+".xml";
	String sFile=findFile(sFullPath); 

// read a potential mapObject
	MapObject mo(sDictionary ,sScript);
	if (mo.bIsValid())
	{
		mapSetting=mo.map();
		setDependencyOnDictObject(mo);
	}
	// create a mapObject to make the settings persistent	
	else if ((_bOnInsert || _bOnDebug) && !mo.bIsValid() && sFile.length()>0)
	{
		mapSetting.readFromXmlFile(sFile);
		mo.dbCreate(mapSetting);
	}	
	
// get toolEnt maps
	Map mapToolEnts = mapSetting.getMap("ToolEnt[]");	
//endregion		



	category = T("|Dimension|");
	String sStereotypeName =T("|Stereotype|");
	PropString sStereotype(nStringIndex++,"*", sStereotypeName);
	sStereotype.setDescription(sDescStereo + sStereotypeName + " " + sDescStereo2 );
	sStereotype.setCategory(category);
	
	String sDimstyles[] ={T("|Automatic|"), T("|Individual|"), T("|Chain Dimension|")};
	String sDimstyleName=T("|Kind of Dimension|");	
	PropString sDimstyle(nStringIndex++, sDimstyles, sDimstyleName);	
	sDimstyle.setDescription(T("|Defines the the style of the dimensions.|"));
	sDimstyle.setCategory(category);


	category = T("|Text|");
	String sStereoTextName =T("|Stereotype| ");
	PropString sStereoText(nStringIndex++,"*", sStereoTextName);
	sStereoText.setDescription(sDescStereo + sStereoTextName + " " + sDescStereo2 );
	sStereoText.setCategory(category);

	String sPrecisionName=T("|Precision|");	
	int nPrecisions[]={0,1,2,3};
	PropInt nPrecision(nIntIndex++, nPrecisions, sPrecisionName);	
	nPrecision.setDescription(T("|Defines the Precision|"));
	nPrecision.setCategory(category);
	
	category = T("|Filter|");
	String sFilters[] ={T("|All Types|"), T("|Angled/beveled Types|"), T("|Perpendicular Types|")};
	String sSubTypes1[] = {_kAD5Axis, _kADTilted,_kADRotated};
	String sSubTypes2[] = {_kADPerpendicular, _kADHead};
	
	String sFilterName = T("|Alignment|");
	PropString sFilter(nStringIndex++, sFilters, sFilterName);	
	sFilter.setDescription(T("|Filters tool by alignment|"));
	sFilter.setCategory(category);
	
	String sViewIdName=T("|View ID|");	
	PropString sViewId(nStringIndex++, "", sViewIdName);	
	sViewId.setDescription(T("|You may specify view ID's where this rule applies to.|") +  " " + T("|Separate multiple entries with a semicolon.|"));
	sViewId.setCategory(category);

// bOnInsert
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
				setPropValuesFromCatalog(sLastInserted);					
		}	
		else	
			showDialog();
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint();
		_ThisInst.setColor(3);		
		return;
	}	
// end on insert	__________________
	
// on mapIO
	int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");// && _Map.hasMap("PROPINT[]") && _Map.hasMap("PROPDOUBLE[]");
	if (_bOnMapIO)
	{ 
		if (bHasPropertyMap)
		{
			setPropValuesFromMap(_Map);	
		}
		showDialog("---");	
		_Map = mapWithPropValues();
		return;
	}// END IF bOnMapIO
	else if (bHasPropertyMap)
		setPropValuesFromMap(_Map);	
	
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
	String sParentKey = scriptName();// The parent key which is used in definition of a DimRequest is used to group all DimRequests.		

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
	
// declare a quader of the defining entity to achive most aligned directions
	Quader qdrDef(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0);
	//qdrDef.vis(4);
	LineSeg segQdr(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));//segQdr.vis(7);
	double dZ = qdrDef.dD(vecZ);
	bdDef = gbDef.envelopeBody(false,true);		
	bdDef.intersectWith(Body(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0));

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};
	String sViewIds[3];
	
// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");

		vecXViews.setLength(0);
		vecYViews.setLength(0);
		sViewIds.setLength(0);
		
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
			sViewIds.append(sUserId1);
			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());

//		//the first view overrides the internal coordSys of the defining entity
//			if(i==0)
//			{
//				vecX = cs.vecX();
//				vecY = cs.vecY();
//				vecZ = cs.vecZ();
//			}
		
		}
	}
	vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);	


// collect outlines	
	PLine plOutlines[0];
	String sUserIDs[0];
	for (int i=0;i<vecXViews.length();i++) 
	{ 
		Vector3d& vecXView= vecXViews[i]; 
		Vector3d& vecYView= vecYViews[i];
		Vector3d vecZView = vecXView.crossProduct(vecYView);
		
		double dZ = bdDef.lengthInDirection(vecZView)*.5;//qdrDef.dD(vecZ)*.5;
		PlaneProfile ppA = bdDef.extractContactFaceInPlane(Plane(ptCen + vecZView * dZ,vecZView),dEps);
		if (ppA.area() < pow(dEps, 2))ppA=bdDef.shadowProfile(Plane(ptCen + vecZView * dZ,vecZView));
		PLine plA(vecZView);
		PLine plRings[] = ppA.allRings();
		int bIsOp[] = ppA.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plRings[r].area()>plA.area())
				plA=plRings[r];
		plOutlines.append(plA);
		sUserIDs.append(sViewIds[i]);
//		plA.transformBy(vecZView * U(100));
//		plA.vis(i);
		
		PlaneProfile ppB = bdDef.extractContactFaceInPlane(Plane(ptCen - vecZView * dZ,-vecZView),dEps);
		if (ppB.area() < pow(dEps, 2))ppB=bdDef.shadowProfile(Plane(ptCen + vecZView * dZ,vecZView));
		PLine plB(vecZView);
		plRings = ppB.allRings();
		bIsOp = ppB.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plRings[r].area()>plB.area())
				plB=plRings[r];
		plOutlines.append(plB);
		sUserIDs.append(sViewIds[i]);
//		plB.transformBy(-vecZView * U(100));
//		plB.vis(i+5);		

		
	}
		

// ints
// get filter definitions of subtypes
	int nFilter = sFilters.find(sFilter, 0);
	String sSubTypes[0];
	if (nFilter == 1)sSubTypes = sSubTypes1;
	else if (nFilter == 2)sSubTypes = sSubTypes2;
	
	int nViewId = sViewIds.find(sViewId);
	
	int nDimstyle = sDimstyles.find(sDimstyle, 0); // 0 = individual in XY, chain/individual in section 1=individual, 2 = chain
	
	
// get list of user ids specifies in the property
	String sPropertyUserIDs[] = sViewId.tokenize(";");
	for (int i=0;i<sPropertyUserIDs.length();i++) 
		sPropertyUserIDs[i].makeUpper(); 
	
	
// collect tools
	AnalysedTool tools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 	
	AnalysedDrill drills[] = AnalysedDrill().filterToolsOfToolType(tools);

// remove drills defined in exclusion list
	{
	// collect list of toool ent names
		String sToolEntNames[0];
		int bExcludes[0];
		int bExcludeRule;
		for (int i=0;i<mapToolEnts.length();i++)
		{
			Map m = mapToolEnts.getMap(i);
			
			String sToolEntName = m.getString("ToolEnt").makeUpper();
			int bExclude = m.getInt("Exclude");
			if (bExclude)bExcludeRule = true;
			if (sToolEntName.length()>0 && sToolEntNames.find(sToolEntName)<0)
			{
				sToolEntNames.append(sToolEntName);
				bExcludes.append(bExclude);
			}
		}
//		if (bDebug>0)reportNotice("\n: found " + sToolEntNames.length() + " to be removed");
		for (int i=drills.length()-1;i>=0;i--)
		{
			ToolEnt tent = drills[i].toolEnt();
			TslInst tsl = (TslInst)tent;
			if (tsl.bIsValid())
			{
				Map map = tsl.map();
				String sScript = tsl.scriptName();
				sScript.makeUpper();
//				if (bDebug)reportNotice("\nmap AddToShopdrawing: " + map.getInt("AddToMultipage"));
				int bRemove;
				int nFound =sToolEntNames.find(sScript);
				int bExclude = nFound >- 1 ?bExcludes[nFound]:false;
				if (map.hasInt("RequestShopdraw"))
				{
					if (!map.getInt("RequestShopdraw"))bRemove=true;
				}
				else if(bExclude && nFound>-1)//  && ( || (!bExclude && nFound<0 ))
					bRemove=true;
				else if(!bExclude && sToolEntNames.length()>0 && nFound<0 && !bExcludeRule)	
					bRemove=true;					
				if (bRemove)
				{
					drills.removeAt(i);
					if (bDebug)reportNotice("\ni: " +i + " " + tsl.scriptName() + " removed");
				}				
			}
		}
	}















// filter drills by type
	if (sSubTypes.length()>0)
		for (int i=drills.length()-1; i>=0 ; i--) 
		{ 
			AnalysedDrill& dr=drills[i];
			String toolSubType = dr.toolSubType();
			if (sSubTypes.find(toolSubType)<0)
				drills.removeAt(i);
		}

// filter drills by view
	if (nViewId>0)
		for (int i=drills.length()-1; i>=0 ; i--) 
		{ 
			AnalysedDrill& dr=drills[i];
			Vector3d vecSide = dr.vecSide();
			if (nViewId==1 && !vecSide.isParallelTo(vecZ))
				drills.removeAt(i);
			else if (nViewId==2 && !vecSide.isPerpendicularTo(vecZ))
				drills.removeAt(i);
		}


// order drills
// order by depth
	for (int i=0;i<drills.length();i++) 
		for (int j=0;j<drills.length()-1;j++) 
			if (drills[j].dDepth()>drills[j+1].dDepth())
				drills.swap(j, j + 1);

// order alphabetically
	for (int i=0;i<drills.length();i++) 
		for (int j=0;j<drills.length()-1;j++) 
		{
			String s1 = drills[j].toolType();
			String s2 = drills[j+1].toolType();
			if (s1>s2)
			{
				drills.swap(j, j + 1);
			}
		}
				

// report what we have got debug
	if (bDebug)
	{
		reportMessage("\n\n	drill list: " +drills.length() + " drills.");
		for(int i=0;i<drills.length();i++)
		{
			AnalysedDrill& t =drills[i];
			t.vecFree().vis(t.ptStart(), 1);
			Vector3d vecSide=t.vecSide();
			vecSide.vis(t.ptStart(), 1);
			Display dp(i);
			dp.textHeight(U(20));
			dp.draw(t.toolSubType(),(t.ptStartExtreme()+t.ptEndExtreme())/2,_XW,_YW,0,0,_kDevice);
			dp.draw("A:"+t.dAngle(),(t.ptStartExtreme()+t.ptEndExtreme())/2,_XW,_YW,0,3,_kDevice);
			dp.draw("B:"+t.dBevel(),(t.ptStartExtreme()+t.ptEndExtreme())/2,_XW,_YW,0,6,_kDevice);
		}
		reportMessage("\n");	
	}	
	
	
// loop drills
	int bUsings[drills.length()];
	for (int i=drills.length()-1; i>=0 ; i--) 
	{ 
	// skip the ones which are already collected	
		if (bUsings[i])continue;	
		
		AnalysedDrill& dr1=drills[i];
		
		String toolSubType = dr1.toolSubType();
		double dAngle = dr1.dAngle();
		double dBevel = dr1.dBevel();
		Vector3d vecFree= dr1.vecFree();
		Point3d ptStart= dr1.ptStart();
		Point3d ptEnd = dr1.ptEndExtreme();
		double dDepth = dr1.dDepth();
		Line ln (ptStart, vecFree);
		
		double dRadius = dr1.dRadius();
		double dMaxRadius = dRadius;// get the max radius of a drill combination
		Point3d ptLocation = ptStart;
		
		
		AnalysedDrill drCombis[] ={dr1};		
		for (int j=i-1; j>=0 ; j--) 
		{ 
			AnalysedDrill& dr2=drills[j];
			String toolSubType2 = dr2.toolSubType();
			Vector3d vecFree2= dr2.vecFree();
			double dAngle2 = dr2.dAngle();
			double dBevel2 = dr2.dBevel();
			double dDepth2= dr2.dDepth();

			if (toolSubType != toolSubType2 || 
				!vecFree.isParallelTo(vecFree2) || 
				abs(dAngle-dAngle2)>dEps || 
				abs(dBevel-dBevel2)>dEps)
			{
				continue;
			}

		// test axis offset		
			Point3d ptStart2= dr2.ptStart();
			Point3d ptEnd2 = dr2.ptEndExtreme();	
			Point3d ptNext = ln.closestPointTo(ptStart2);
			if (Vector3d(ptStart2 - ptNext).length() > dEps)continue;
			
			double dRadius2 = dr2.dRadius();
			if (dRadius2>dMaxRadius)
				dMaxRadius = dRadius2;
				
			drCombis.append(dr2);
			bUsings[j] = true;
		}
	
	// find relevant face
		Vector3d vecFace = dr1.vecSide();
		Vector3d vecDir = vecFree;
		if (dr1.bThrough() && !vecFace.isCodirectionalTo(vecZ))
		{
			vecFace *= -1;
			vecDir *= -1;
			ptLocation = ptEnd;
		}
			
		
	// collect texts	
		String sTexts[0];
		
	// add bevel 
		if (abs(dBevel)>dEps)
		{ 
			String sTxt;
			sTxt.formatUnit(dBevel, 2, nPrecision);
			sTxt = "N" + sTxt+"°";
			sTexts.append(sTxt);
		}
	// add angle 
		if (abs(dAngle)>dEps && !(abs(dAngle)-90)<dEps)
		{ 
			String sTxt;
			sTxt.formatUnit(dAngle, 2, nPrecision);
			sTxt = "D" + sTxt+"°";
			sTexts.append(sTxt);
		}			
	// add depths of not through
		if (nFilter==2 && nViewId==2)
		{
			for (int j=0;j<drCombis.length();j++) 
			{ 
				AnalysedDrill& dr= drCombis[j]; 
				if (dr.bThrough())continue;
				double r= dr.dRadius(); 
				double d= dr.dDepth(); 
				
				String sTxt="R" + String().formatUnit(r, 2, 1) + "/" + String().formatUnit(d, 2, 1);
				sTexts.append(sTxt);
			}
		}

	// get view direction
	// View = vecZ	
		Vector3d vecXView=vecX, vecYView=vecY;
	// View = vecX	
		if (dr1.vecSide().isParallelTo(vecX))
		{ 
			int nDir = dr1.vecSide().isCodirectionalTo(vecX) ? -1 : 1;			
			vecXView = nDir*vecZ;
		}
	// View = vecY			
		else if (dr1.vecSide().isParallelTo(vecY))
		{
			int nDir = dr1.vecSide().isCodirectionalTo(vecY) ? -1 : 1;			
			vecYView = nDir*vecZ;
		}
		Vector3d vecZView = vecXView.crossProduct(vecYView);		


	// get outline and user viewID
		String sUserId;
		PLine plOutline;
		for (int p=0;p<plOutlines.length();p++) 
		{ 
			plOutline= plOutlines[p]; 
			sUserId = sUserIDs[p].makeUpper();
			if (plOutline.coordSys().vecZ().isCodirectionalTo(vecZView))
				break;
		}	
		
	// validate user ID if specified
		if (sPropertyUserIDs.length()>0 && sPropertyUserIDs.find(sUserId)<0)
		{ 
			reportMessage("\nskipping view " + sUserId);
			continue;
		}
		
		//plOutline.vis(i);

		
	// DIMENSIONS add X/Y dimensions//region
		int nDirX = 1, nDirY = 1;
		if (sStereotype.length()>0)
		{ 
		// find closest edge in relative x and y
			for (int xy=0;xy<2;xy++) 
			{ 
			// find closest	
				Point3d pts[] = plOutline.intersectPoints(Plane(ptLocation, vecYView));
				if (pts.length() < 2)
				{
					Vector3d vec=vecXView; 
					vecXView=vecYView;
					vecYView=-vec;
					continue;
				}
				else
				{ 
					double d1 = abs(vecXView.dotProduct(pts[0] - ptLocation));
					double d2 = abs(vecXView.dotProduct(pts[1] - ptLocation));
					Point3d ptEdge = d1 < d2 ? pts[0] : pts[1];
					
					if (xy == 0 && d1 < d2)nDirX *=- 1;
					else if (xy == 1 && d1 < d2)nDirY *=- 1;
					
//					//ptEdge.vis(xy);				vecXView.vis(ptEdge, xy);					vecYView.vis(ptEdge, 6);
				
				// dimRequestPoint on dimstyle mode automatic or for the perp dim of automatic
					if (nDimstyle==2 || (nDimstyle==0 && vecYView.isParallelTo(vecZ)))
					{ 
						Point3d ptsDim[] ={ pts[0], ptLocation,pts[1]};
						ptsDim = Line(_Pt0, vecXView).orderPoints(ptsDim);
						for (int p = 0; p < ptsDim.length();p++)
						{
							Point3d pt = ptsDim[p];
							Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecXView));
							ptNext = Line(pt,-vecYView).orderPoints(ptNext);
							if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
							
							DimRequestPoint dr(sParentKey+xy , pt, vecXView, vecYView);//					
							dr.setStereotype(sStereotype);//
							
							if (p==0)	
							{
								//if(bDebug)dr.setNodeTextDelta("<>"+"Prio"+nPriority+sStereotype);
								dr.setIsChainDimReferencePoint(true);	
							}
							else			
								dr.setNodeTextCumm("<>");
							dr.addAllowedView(vecFace, true);//bAlsoReverseDirection); //vecView
							//dr.vis(i+1); // visualize for debugging 
							addDimRequest(dr); // append to shop draw engine collector
						}// next p							
					}
					else
					{ 
//						DimRequestLinear drl(sParentKey, ptEdge, ptLocation, vecYView); 
//						drl.setMinimumOffsetFromDimLine(0); 
//						drl.setStereotype(sStereotype);
//						drl.addAllowedView(vecFace, true);
//						addDimRequest(drl);	
						
						DimRequestChain drc(sParentKey, vecXView, vecYView, _kDimPar, _kDimPar); 
						drc.addNode(ptLocation);
						drc.addNode(ptEdge);
						
						drc.setMinimumOffsetFromDimLine(U(50));
						drc.setStereotype(sStereotype);
						drc.addAllowedView(vecFace, true);
						addDimRequest(drc);	
						
					}
					
					
					

				// debug
					if (bDebug)
					{ 
						Display dp(i);
						dp.textHeight(U(20));
						//dp.draw(sTexts[j], ptLocation, vecX, vecY, 1, dFlag);
						dp.draw(PLine(ptEdge, ptLocation));
	
					}	
				}

				
				Vector3d vec=vecXView; 
				vecXView=vecYView;
				vecYView=-vec;
				
			}
		}//endregion
	
	// TEXT: draw text on relevant face//region
		if (sTexts.length()>0 && sStereoText.length()>0)
		{ 
			DimRequestText drt(sParentKey, sTexts[0], ptLocation,vecXView,(nDirX*vecXView+nDirY*vecYView)*dMaxRadius*1.5);
			drt.setStereotype(sStereoText);
			//drt.setShowLeaderLine(true);
			drt.addAllowedView(vecZView, true); // place text always in XY view

		// add additional lines
			for (int j=1;j<sTexts.length();j++) 
			{ 
				drt.addLine(sTexts[j]); 	 
			}
			addDimRequest(drt);
			
		// debug
			if (bDebug)
			{ 
				Display dp(i);
				dp.textHeight(U(50));
				double dFlag = 3;
				for (int j=0;j<sTexts.length();j++) 
				{ 
					Point3d pt = ptLocation + (nDirX*vecXView+nDirY*vecYView) * dMaxRadius * 1.5;
					dp.draw(PLine(pt, ptLocation));
					dp.draw(sTexts[j], pt, vecXView, vecYView, 1, dFlag);
					dFlag -= 3;	 
				}	
			}	
		}//endregion	
	}
	
	
	
	
	
	
	
	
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
M!)('H`.M6Z`"BBB@`HHHH`***J6.I66II,]C<QW"0RF&1HSD!Q@D9]LB@"W1
M110`4444`%%%%`!1110`4444`%%-9E1"SL%4#))/`I(Y$EC62,[D894^HH`?
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!117&>./%7]E6QT^RD_TV4?.P_P"62G^I[?GZ5E6K1HP<Y&^'P\\145.&
M[(M>^(<>FZC)9V-LESY?#R%\#=W`]<5SM[\4]4A@:06UG&HZ?*Q/\ZY6TM9[
MVZCMK:-I)I&PJCO7-:S]HCU.>UN4,;V\C1E#V(.#7A0Q6)K2;O:/]:'UU/+,
M'32@XIR\_P`SZ&\$>('\2^&(+^?9]HWO',$&`&!X_P#'2I_&M36[F6RT#4;N
M`A9H+661"1D!E4D?RKRCX+ZOY6H7^CNWRS()X@?[R\,/Q!'_`'S7J/B;_D5-
M8_Z\9O\`T`U[N'ESP39\MF-#V&(E%;;KYGSY\+M1O-5^+FGWE_<R7%S()B\D
MC9)_=/\`I[5],5\C^`_$%KX6\7V>KWD4TL%NL@9(0"QW(RC&2!U([UZ9<_M!
M(LY%KX=9HNS2W>UC^`4X_.NVK!REHCR*-2,8^\SVRBN'\$?$[2O&DS6:0R66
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
>5144Y`)4`?ES72V4+6UC!`Y!:.,*2.G`J>B@#__9
`



#End
#BeginMapX

#End