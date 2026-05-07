#Version 8
#BeginDescription
Consumes AnalysedFreeProfiles creates various dimension requests

version   value="1.3" date="07oct2020" author="thorsten.huck@hsbcad.com"
HSB-9108 supporting type of point collection on boundary (left, center, right, left+right), text dimrequests are grouped if based on same tool 

HSB-7491 major update supporting different strategies in dimensioning using xml settings


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords FreeProfile;Pocket;Extrusion;Contour;Tongue;Groove;Shopdrawing;ETZ;Drawing
#BeginContents
//region Part #1
/// <summary>
/// Consumes AnalysedFreeProfiles creates aligned dimension requests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

/// History
///<version value="1.3" date="07oct2020" author="thorsten.huck@hsbcad.com"> HSB-9108 supporting type of point collection on boundary (left, center, right, left+right), text dimrequests are grouped if based on same tool </version>
///<version value="1.2" date="07may2020" author="thorsten.huck@hsbcad.com"> HSB-7491 major update supporting different strategies in dimensioning using xml settings </version>
///<version value="1.1" date="18aug17" author="thorsten.huck@hsbcad.com"> debug message removed </version>
///<version value="1.0" date="02apr17" author="thorsten.huck@hsbcad.com"> first draft to label perpendicular free profiles acting as tongue or dove tool </version>

//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev" ,"hsbTSLDebugController");
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;	break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end Constants//endregion	

//region Settings
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sPathGeneral = _kPathHsbInstall+"\\Content\\General\\TSL\\"+sFolder+"\\";	
	String sFileName ="sd_FreeProfile";
	Map mapSetting;

// compose settings file location
	String sFolders[]=getFoldersInFolder(sPath); 
	int bPathFound = _bOnInsert ? sFolders.find(sFolder) >- 1 ? true : makeFolder(sPath + "\\" + sFolder) : false;
	String sFullPath = sPath+"\\"+sFolder+"\\"+sFileName+".xml";

// read a potential mapObject
	MapObject mo(sDictionary ,sFileName);
	if (mo.bIsValid())
	{
		mapSetting=mo.map();
		setDependencyOnDictObject(mo);
	}
	// create a mapObject to make the settings persistent	
	else if ((_bOnInsert || _bOnDebug) && !mo.bIsValid() )
	{
		String sFile=findFile(sFullPath); 
	// if no settings file could be found in company try to find it in the installation path
		if (sFile.length()<1) sFile=findFile(sPathGeneral+sFileName+".xml");	
		if (sFile.length()>0)
		{ 
			mapSetting.readFromXmlFile(sFile);
			mo.dbCreate(mapSetting);			
		}
	}
	// validate version when creating a new instance
	if(_bOnDbCreated)
	{ 
		int nVersion = mapSetting.getInt("GeneralMapObject\\Version");
		String sFile = findFile(sPathGeneral + sFileName + ".xml");		// set default xml path
		if (sFile.length()<1) sFile=findFile(sFullPath);				// set custom xml path if no default found
		Map mapSettingInstall; mapSettingInstall.readFromXmlFile(sFile);	// read the xml from installation directory
		int nVersionInstall = mapSettingInstall.getMap("GeneralMapObject").getInt("Version");		
		if(sFile.length()>0 && nVersion!=nVersionInstall)
			reportNotice(TN("|A different Version of the settings has been found for|") + scriptName()+
			TN("|Current Version| ")+nVersion + "	" + _kPathDwg + TN("|Other Version| ") +nVersionInstall + "	" + sFile);
	}
//End Settings//endregion	

//region Read Settings
	String sRules[0];
	Map mapRules;
	String k;
{
	mapRules= mapSetting.getMap("Rule[]");	
	for (int i=0;i<mapRules.length();i++) 
	{ 
		Map m = mapRules.getMap(i);
		String rule;
		k="Name";		if (m.hasString(k))	rule = m.getString(k);
		
		if (rule.length()>0 && sRules.findNoCase(rule,-1)<0)
			sRules.append(rule);
		 
	}//next i
}
//End Read Settings//endregion 

//region Properties
	String sRuleName=T("|Rule|");	
	PropString sRule(nStringIndex++, sRules.sorted(), sRuleName);	
	sRule.setDescription(T("|Defines the Rule|"));
	sRule.setCategory(category);
//End Properties//endregion 
	
//region bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		reportNotice(TN("|NOTE|") + scriptName() + T(" |is a ruleset tsl and not to be inserted in modelspace!|"));
		
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());	
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(sLastInserted);					
		}	
	// standard dialog	
		else	
			showDialog();
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint();
		_ThisInst.setColor(3);		
		return;
	}	
// end on insert	__________________//endregion

//region MapIO or on shopdraw
// on MapIO or on shopdraw
	if (_bOnMapIO || (_Entity.length()>0 && _GenBeam.length()<1))
	{
		int nInd;
		String sKey;
		sKey = nInd;	if (_Map.hasString(sKey)){sRule.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sRuleName+": " + sRule);	nInd++;}			
	}

// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
						
	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		_Map.setString(nInd++,sRule);
		
		return;
	}		
//End MapIO or on shopdraw//endregion 

//region Get rule map and strategy
	Map mapRule;
	for (int i=0;i<mapRules.length();i++) 
	{ 
		Map m = mapRules.getMap(i);
		String rule;
		k="Name";		if (m.hasString(k))	rule = m.getString(k);
		
		if (rule.length()>0 && sRule.find(rule,0,false)>-1 && sRule.length()==rule.length())
			mapRule = m;			
	}//next i

	int nStrategy = mapRule.getInt("Strategy");
	if (nStrategy < 1)nStrategy = 1;
//End Get rule map//endregion 

//region Standards
// the multipage entity
	Entity entCollector;
	
// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

// get the defining entity
	Entity entDef;
	GenBeam gbDef;
	Body bdDef;
	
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

// the coordSys vectors of the defining entity, may be realigned and overwritten in dependency of the main view
	CoordSys csDef = gbDef.coordSys();
	Vector3d vecX = csDef.vecX();
	Vector3d vecY = csDef.vecY();
	Vector3d vecZ = csDef.vecZ();
	Point3d ptCen = gbDef.ptCenSolid();
	bdDef = gbDef.envelopeBody(false,true);

// declare a quader of the defining entity to achive most aligned directions
	double dX = gbDef.solidLength();
	double dY = gbDef.solidWidth();
	double dZ = gbDef.solidHeight();
	Quader qdrDef(ptCen, vecX, vecY,vecZ,dX,dY,dZ,0,0,0);		//qdrDef.vis(4);
	LineSeg segQdr(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));	//segQdr.vis(7);
	Point3d ptsExtremes[] = {segQdr.ptStart(), segQdr.ptEnd()};
	
	Plane pnRef(ptCen-vecZ*.5*dZ, -vecZ);		
//End Standards//endregion 
	
//region Collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};
	String sUserIDs[] ={ "", "", ""};
// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		//if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");
		vecXViews.setLength(0);
		vecYViews.setLength(0);
		sUserIDs.setLength(0);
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
		for(int i=0;i<viewDatas.length();i++)
		{
			ViewData viewData = viewDatas[i];
			String sUserId =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();;
			vecXViews.append(cs.vecX());
			vecYViews.append(cs.vecY());
			sUserIDs.append(sUserId);		
			//if(bDebug)reportMessage("\n		"+ " ID: " + sUserId  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());
		}
	}		
//End // collect viewData from the entCollector//endregion 

//End Part #1//endregion 

//region Get parameters applicable for all strategies from rule map
	Map m;

// Description Text
	int bAddBoundary, nTypeBoundary=2;
	String sStereotypeBoundary="*",sStereotypeBoundary_Reverse="*";
	k = "DimRequestBoundingBox\\Global"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
	k = "isActive"; if (m.hasInt(k)) bAddBoundary = m.getInt(k);
	k = "Stereotype"; if (m.hasString(k)) sStereotypeBoundary = m.getString(k);
	k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeBoundary_Reverse = m.getString(k);else sStereotypeBoundary_Reverse = sStereotypeBoundary;
	k = "Type"; if (m.hasInt(k)) nTypeBoundary = m.getInt(k);
	
// Description Text
	int bAddText, bShowTextLeader;
	String sStereotypeText="*",sStereotypeText_Reverse="*", sFormatText;
	k = "DimRequestText\\Tool"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
	k = "isActive"; if (m.hasInt(k)) bAddText = m.getInt(k); else bAddText = true;
	k = "showLeader"; if (m.hasInt(k)) bShowTextLeader = m.getInt(k);
	k = "Stereotype"; if (m.hasString(k)) sStereotypeText = m.getString(k);
	k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeText_Reverse = m.getString(k);else sStereotypeText_Reverse = sStereotypeText;
	k = "Format"; if (m.hasString(k)) sFormatText = m.getString(k);
		
//endregion

	//pnRef.vis(2);
	
// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage
	AnalysedFreeProfile fps[] = AnalysedFreeProfile().filterToolsOfToolType(allTools);

//region TSL Filter
	Map mapFilters;
	k = "TslFilter[]"; if (mapRule.hasMap(k)) mapFilters = mapRule.getMap(k);
	
// get potential scripts	
	String sIncludeScripts[0];
	String sExcludeScripts[0];
	for (int i=0;i<mapFilters.length();i++) 
	{ 
		m = mapFilters.getMap(i);
		String scriptName;
		int bExclude;
		k = "ScriptName"; if (m.hasString(k)) scriptName = m.getString(k);
		k = "Exclude"; if (m.hasInt(k)) bExclude = m.getInt(k); 
		if (scriptName.length()>0)
		{
			if(bExclude)
				sExcludeScripts.append(scriptName);			
			else
				sIncludeScripts.append(scriptName);
		}
			
	}//next i
	String sFilterScripts[0];
	int bExcludeScript;
	if (sIncludeScripts.length()>0)
	{ 
		sFilterScripts = sIncludeScripts;
	}
	else
	{ 
		bExcludeScript = true;
		sFilterScripts = sExcludeScripts;
	}
	
// filter analysedTools by its tsl toolEnt	
	for (int i=fps.length()-1; i>=0 ; i--) 
	{ 
		AnalysedFreeProfile fp = fps[i];
		ToolEnt tent = fp.toolEnt();
		TslInst tsl = (TslInst)tent;
		if (tsl.bIsValid())´
		{ 
		// remove any tool based tsl which is in the exclusion list	
			if (bExcludeScript && sFilterScripts.findNoCase(tsl.scriptName(),-1)>-1)
			{ 
				fps.removeAt(i);
				continue;
			}
		// remove any tool based trsl which is not in the include list
			else if (!bExcludeScript && sFilterScripts.findNoCase(tsl.scriptName(),-1)<0)
			{ 
				fps.removeAt(i);
				continue;
			}			
		}
	// remove any non tsl based if filters are found	
		else if (sFilterScripts.length()>0)
			fps.removeAt(i);	
	}//next i
	
	
//End TSL Filter//endregion 

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();

// report what we have got debug
	if (0 && bDebug)
	{
		reportMessage("\n\n	Tool list: " +allTools.length() + " tool(s).");
		for(int i=0;i<allTools.length();i++)
		{
			AnalysedTool tool=allTools[i];
			reportMessage("\n		" + i + " = " +tool.toolType() + " - " + tool.toolSubType());

			if (_GenBeam.length()>0)
			{
				Display dp(40);
				dp.textHeight(U(30));
				AnalysedFreeProfile t = (AnalysedFreeProfile)tool;
				if (t.bIsValid())
				{
					t.vecSide().vis(t.ptOrg(), 2);
					t.vecZ().vis(t.ptOrg(), 150);
					t.plDefining().vis(81);
					
					Entity tent = t.toolEnt();
					TslInst tslTool = (TslInst)tent;
					if (tslTool.map().hasVector3d("vecDir"))
						tslTool.map().getVector3d("vecDir").vis(tslTool.ptOrg(), 4);	

					dp.color(t.nCncMode());
					dp.draw(tool.toolSubType() + t.nMillSide(),t.ptOrg(),_XW,_YW,0,0,_kDevice);
					
				}
			}
		}
		reportMessage("\n");	
	}	
		
// defining panel
	Sip sipDef = (Sip)gbDef;
	PLine plEnvelope;
	PlaneProfile ppEnvelope;
	if (sipDef.bIsValid())
	{ 
		plEnvelope = sipDef.plEnvelope();
		ppEnvelope=PlaneProfile(csDef);
		ppEnvelope.joinRing(plEnvelope, _kAdd);
		ppEnvelope.vis(2);
	}

	
//region Collect freeprofiles by strategy
	AnalysedFreeProfile fpTongueGrooves[0], fpExtrusions[0], fpContours[0];
	AnalysedFreeProfile fpTexts[0];String sHandleTexts[0]; Map mapTexts[0];// fpTexts is a subset of freeprofiles with identical tool entities, all arrays need to be of same length
	for (int i=0;i<fps.length();i++) 
	{ 
		int nCncMode = fps[i].nCncMode();
		String subType = fps[i].toolSubType();
		int bMachinePathOnly=fps[i].machinePathOnly(); // since V22.0.100
		int bSolidPathOnly = fps[i].solidPathOnly();
		
	// rule assignment
		int bIsTongue;
		if ((nCncMode==-2 || nCncMode==-3) && subType==_kAFPPerpendicular)
		{
			fpTongueGrooves.append(fps[i]);
			bIsTongue = true;
		}
		else if (!bSolidPathOnly && !bMachinePathOnly)
			fpExtrusions.append(fps[i]);
		else if (bSolidPathOnly)
			fpContours.append(fps[i]);
			
	//region collect unique toolEnt freeProfiles to place grouped text
		if (bAddText && !bIsTongue)
		{ 
			String handle = fps[i].toolEnt().handle();
			Point3d pt, pts[0]; pt.setToAverage(fps[i].plDefining().vertexPoints(true));
			int nText = sHandleTexts.find(handle);
			
			if (nText<0)
			{ 
				pts.append(pt);
				fpTexts.append(fps[i]);
				sHandleTexts.append(handle);
				Map m;m.appendPoint3dArray("pts",pts);
				mapTexts.append(m);
			}
			else
			{ 
				Map m = mapTexts[nText];
				pts = m.getPoint3dArray("pts");
				pts.append(pt);
				m.setPoint3dArray("pts", pts);
				mapTexts[nText]=m;
			}			
		}			
	//End collect unique toolEnt freeProfiles to place grouped text//endregion 
			
			
			
			
	}//next i		
//End Collect profiles by strategy//endregion 			
	
//region Strategy 1: dimension tongue and groove freeprofiles
	if (nStrategy==1 && bAddText)
	{ 
	//region Filter siblings
	// tongue and groove freeprofile might be added multiple times to the same edge. keep only one and filter any sibling at same edge
		for (int i=fpTongueGrooves.length()-1; i>=0 ; i--) 
		{ 

			AnalysedFreeProfile fpi = fpTongueGrooves[i];
			PLine plDefining = fpi.plDefining();
			Vector3d vecDir = plDefining.getTangentAtPoint(plDefining.getPointAtDist(dEps));
			Vector3d vecPerp = vecDir.crossProduct(-vecZ);
			for (int j=fpTongueGrooves.length()-1; j>=0 ; j--) 
			{ 
				if (i == j)continue;
				AnalysedFreeProfile fpj = fpTongueGrooves[j];
				PLine plDefiningJ = fpj.plDefining();
				Vector3d vecDirJ = plDefiningJ.getTangentAtPoint(plDefiningJ.getPointAtDist(dEps));	
				if (vecDir.isParallelTo(vecDirJ) && abs(vecPerp.dotProduct(fpi.ptOrg()-fpj.ptOrg()))<dEps)
				{
					fpTongueGrooves.removeAt(j);
				}
			}//next j
		}//next j
			
	//End Filter siblings//endregion 	

	//region DIMREQUEST add text
		for (int j=0; j<fpTongueGrooves.length() ; j++)
		{
			AnalysedFreeProfile fp = fpTongueGrooves[j];
			PLine plDefining = fp.plDefining();
			Vector3d vecXT = plDefining.getTangentAtPoint(plDefining.getPointAtDist(dEps));
			Vector3d vecZT = vecZ; // tongue and groove freeprofile are always in the XY plane of the panel
			Vector3d vecYT = vecXT.crossProduct(-vecZT); 
			Point3d ptOrg = fp.ptOrg();
			
		//Get associated view
			Vector3d vecXView=vecX, vecYView=vecY, vecZView=vecZ;
			for (int i=0;i<vecXViews.length();i++) 
			{ 
				Vector3d _vecZView=vecXView.crossProduct(vecYView);
				if (_vecZView.isParallelTo(vecZT))
				{
					vecXView=vecXViews[i];
					vecYView=vecYViews[i];				
					break;
				}	 
			}//next i
			vecZView=vecXView.crossProduct(vecYView);
//			vecXView.vis(ptOrg, 1);
//			vecYView.vis(ptOrg, 3);
//			vecZView.vis(ptOrg, 150);
			int bIsReverse = !vecZT.isCodirectionalTo(vecZView);
			
			Vector3d vecDir = vecXT;
			Vector3d vecPerp =vecYT;

		// String builder
			String text = T("|Profile|");
			if (fpTongueGrooves[j].nCncMode()==-2)
				text = T("|Dado|");
			else if (fpTongueGrooves[j].nCncMode()==-3)
				text = T("|Tongue|");
							
		// the exact text location cannot be set (version 22.0.19.1007)
			Point3d ptTxt = plDefining.ptMid();
			//vecDir.vis(ptTxt,2);
			DimRequestText dr(sParentKey, text, ptTxt-vecDir*U(400), vecDir, vecPerp);
			dr.addAllowedView(vecZ, true);
			dr.setShowLeaderLine(bShowTextLeader);
			dr.setStereotype(bIsReverse?sStereotypeText_Reverse:sStereotypeText);//	
			addDimRequest(dr);
		}			
	//End DIMREQUEST add text//endregion 

	}
//endregion Strategy 1: dimension tongue and groove freeprofiles//endregion 

//region Strategy 2: dimension extrusion body freeprofiles
	else if (nStrategy==2)
	{
		
	//region Get parameters from rule map
		Map m;
		
	// Radius
		int bAddRadius;
		String sStereotypeRadius="*",sStereotypeRadius_Reverse="*";
		k = "DimRequestRadius\\Radius"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
		k = "isActive"; if (m.hasInt(k)) bAddRadius = m.getInt(k); else bAddRadius = true;
		k = "Stereotype"; if (m.hasString(k)) sStereotypeRadius = m.getString(k);
		k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeRadius_Reverse = m.getString(k);else sStereotypeRadius_Reverse = sStereotypeRadius;

	// Start and end of arc
		int bAddGlobalArc;
		String sStereotypeGlobalArc="*",sStereotypeGlobalArc_Reverse="*";
		k = "DimRequestRadius\\Global"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
		k = "isActive"; if (m.hasInt(k)) bAddGlobalArc = m.getInt(k);
		k = "Stereotype"; if (m.hasString(k)) sStereotypeGlobalArc = m.getString(k);
		k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeGlobalArc_Reverse = m.getString(k);else sStereotypeGlobalArc_Reverse = sStereotypeGlobalArc;
	// Length of arcc
		int bAddLengthArc;
		String sStereotypeLengthArc="*",sStereotypeLengthArc_Reverse="*";
		k = "DimRequestRadius\\Global"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
		k = "isActive"; if (m.hasInt(k)) bAddLengthArc = m.getInt(k);
		k = "Stereotype"; if (m.hasString(k)) sStereotypeLengthArc = m.getString(k);
		k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeLengthArc_Reverse = m.getString(k);else sStereotypeLengthArc_Reverse = sStereotypeLengthArc;
	// Inclined Segments
		int bAddSegment, bSegmentDeltaOnTop;
		String sStereotypeSegment="*",sStereotypeSegment_Reverse="*";
		double dMinimumOffsetFromSegment;
		k = "DimRequestSegment\\Segment"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
		k = "isActive"; if (m.hasInt(k)) bAddSegment = m.getInt(k);
		k = "setDeltaOnTop"; if (m.hasInt(k)) bSegmentDeltaOnTop = m.getInt(k);
		k = "Stereotype"; if (m.hasString(k)) sStereotypeSegment = m.getString(k);
		k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeSegment_Reverse = m.getString(k);else sStereotypeSegment_Reverse = sStereotypeSegment;
		k = "MinimumOffsetFromDimLine"; if (m.hasDouble(k)) dMinimumOffsetFromSegment = m.getDouble(k);
		
		String sStereotypeGlobalSegment="*",sStereotypeGlobalSegment_Reverse="*";
		int bAddGlobalSegment;
		k = "DimRequestSegment\\Global"; if (mapRule.hasMap(k)) m = mapRule.getMap(k);
		k = "isActive"; if (m.hasInt(k)) bAddGlobalSegment = m.getInt(k);
		k = "Stereotype"; if (m.hasString(k)) sStereotypeGlobalSegment = m.getString(k);
		k = "StereotypeReverse"; if (m.hasString(k)) sStereotypeGlobalSegment_Reverse = m.getString(k);else sStereotypeGlobalSegment_Reverse = sStereotypeGlobalSegment;		
					
	//End Get parameters from rule map//endregion 	

	//region Loop AnalysedTools
		for (int j = 0; j < fpExtrusions.length(); j++)
		{
			AnalysedFreeProfile fp = fpExtrusions[j];
			Vector3d vecZT = fp.vecZ();
			Point3d ptOrg = fp.ptOrg();
			
		//region Get associated view
			Vector3d vecXView=vecX, vecYView=vecY, vecZView=vecZ;
			for (int i=0;i<vecXViews.length();i++) 
			{ 
				Vector3d _vecZView=vecXView.crossProduct(vecYView);
				if (_vecZView.isParallelTo(vecZT))
				{
					vecXView=vecXViews[i];
					vecYView=vecYViews[i];				
					break;
				}	 
			}//next i
			vecZView=vecXView.crossProduct(vecYView);
			vecXView.vis(ptOrg, 1);
			vecYView.vis(ptOrg, 3);
			vecZView.vis(ptOrg, 150);
			int bIsReverse = !vecZT.isCodirectionalTo(vecZView);
		//End Get associated view//endregion 	
			
			PLine plTool = fp.plDefining();
			double dMillRadius = fp.millDiameter() * .5;
			
		// get defining polyline from toolent: the plDefining might be segmented and not containg arcs due to performance reasons 	
			ToolEnt tent = fp.toolEnt();
			TslInst tsl = (TslInst)tent;
			if (tsl.bIsValid())´
			{ 
				Map m = tsl.map();
				k = "plTool"; if (m.hasPLine(k)) plTool = m.getPLine(k);			
			}
			PlaneProfile ppTool(plTool);
			Point3d pts[] = plTool.vertexPoints(true);
					
		
		//region REQUEST Add description text
			if (bAddText && sHandleTexts.find(tent.handle())<0)// HSB-9108
			{ 
			// adding custom variables not present with the defining entity
				String sCustomVariables[] ={ "Radius", "Diameter", "Length", "Area"};
				
			//region Resolve format by entity
				String text;// = "R" + dDiameter * .5;
				String sLines[0];// store the resolved variables by line (if \P was found)	
				if (sFormatText.length()>0)
				{ 
					String sValues[0];	
					String sValue=  tsl.formatObject(sFormatText);
					if(bDebug)reportMessage("\n	Format resolving of tsl " +tsl.scriptName() + "  " + tsl.handle());
					if(bDebug)reportMessage("\n	Format resolving of " +sFormatText + " = " + sValue);
				// parse for any \P (new line)
					int left= sValue.find("\\P",0);
					while(left>-1)
					{
						sValues.append(sValue.left(left));
						sValue = sValue.right(sValue.length() - 2-left);
						left= sValue.find("\\P",0);
					}
					sValues.append(sValue);	
				
				// resolve unknown variables
					for (int v= 0; v < sValues.length(); v++)
					{
						String& value = sValues[v];
						int left = value.find("@(", 0);
						
					// get formatVariables and prefixes
						if (left>-1)
						{ 
							// tokenize does not work for strings like '(@(KEY))'
							String sTokens[0];
							while (value.length() > 0)
							{
								left = value.find("@(", 0);
								int right = value.find(")", left);
								
							// key found at first location	
								if (left == 0 && right > 0)
								{
									String sVariable = value.left(right + 1);
									
									//"Radius", "Diameter", "Length", "Area"
									String s;
									if (sVariable.find("@("+sCustomVariables[0]+")",0,false)>-1)
									{
										s.formatUnit(dMillRadius,_kLength);
										sTokens.append(s);
									}
									else if (sVariable.find("@("+sCustomVariables[1]+")",0,false)>-1)
									{
										s.formatUnit(dMillRadius*2,_kLength);
										sTokens.append(s);	
									}
									else if (sVariable.find("@("+sCustomVariables[2]+")",0,false)>-1)
									{ 
										s.formatUnit(plTool.length(),_kLength);
										sTokens.append(s);
									}							
									else if (sVariable.find("@("+sCustomVariables[3]+")",0,false)>-1)
									{ 
										s.formatUnit(plTool.area(),_kArea);
										sTokens.append(s);
									}
									value = value.right(value.length() - right - 1);
								}
							// any text inbetween two variables	
								else if (left > 0 && right > 0)
								{
									sTokens.append(value.left(left));
									value = value.right(value.length() - left);
								}
							// any postfix text
								else
								{
									sTokens.append(value);
									value = "";
								}
							}
			//	
							for (int j=0;j<sTokens.length();j++) 
								value+= sTokens[j]; 
						}
			//			//sAppendix += value;
						sLines.append(value);
					}	
			//		
//				// text out
//					for (int j=0;j<sLines.length();j++) 
//					{ 
//						text += sLines[j];
//						if (j < sLines.length() - 1)text += "\\P";		 
//					}//next j
					if (sLines.length()>0)
						text = sLines.first();
				}
			//		
			//End Resolve format by entity//endregion 				
				Point3d ptTxt;
				ptTxt.setToAverage(pts);
				DimRequestText dr(sParentKey, text, ptTxt, vecXView, vecYView);
				for (int i=1;i<sLines.length();i++) 
				{ 
					dr.addLine(sLines[i]); 
					 
				}//next i
				
				dr.addAllowedView(vecZView, true);
				dr.setShowLeaderLine(bShowTextLeader);
				dr.setStereotype(bIsReverse?sStereotypeText_Reverse:sStereotypeText);//
				//dr.vis(2);
				addDimRequest(dr);
				
				
			}
		//End Add description text//endregion 
		
		//region REQUEST Add boundig box dimensions
			if (bAddBoundary)
			{ 
				LineSeg segBoundary = ppTool.extentInDir(vecX);
				Point3d pts[]= {segBoundary.ptStart(), segBoundary.ptEnd()};					// default 2 = left and right
				if (nTypeBoundary == -1)		pts.removeAt(1); 								//left
				else if (nTypeBoundary == 0) 	{pts[0].setToAverage(pts);pts.setLength(1); } 	//center
				else if (nTypeBoundary==-1)		pts.removeAt(0);								// right
				
				pts.append(ptsExtremes);
				for (int xy=0;xy<2;xy++) 
				{ 
					Vector3d vecDir = xy == 0 ? vecX : vecY;
					Vector3d vecPerp = xy == 0 ? vecY : vecX;
				// place on closest side	
					if (vecPerp.dotProduct(ptCen - segBoundary.ptMid()) > 0)vecPerp *= -1;
					for (int p=0;p<pts.length();p++) 
					{ 
						Point3d pt = pts[p];//vecPerp.vis(pt,1);
						Point3d _pts[] = Line(pt, vecPerp).orderPoints(plEnvelope.intersectPoints(Plane(pt, vecDir)));
						if (_pts.length()>0)pt = _pts.last();
						
						DimRequestPoint dr(sParentKey, pt, vecDir, vecPerp); 
						dr.setStereotype(bIsReverse?sStereotypeBoundary_Reverse:sStereotypeBoundary);
						dr.addAllowedView(vecZView, true);//bAlsoReverseDirection);	
						//dr.vis(xy==0?140:141);
						addDimRequest(dr); // append to shop draw engine collector  
					}//next p 
				}//next xy					
			}
		//End Add boundig box dimensions//endregion 

		//region Analyse tool pline and collect straight segments as well as arcs
			PLine plines[0]; // keep all in sync
			int isArcs[0];
			Point3d ptCens[0];
			double radii[0];
			Vector3d vecNormals[0]; // pointing outside
			
			int bHasInclinedSeg;
			for (int i=0;i<pts.length();i++) 
			{ 
				int a = i;
				int b = i == pts.length() - 1 ? 0: i + 1;
				
				Point3d ptAB = (pts[a] + pts[b]) * .5;	//ptAB.vis(i);
				int bIsArcAB = !plTool.isOn(ptAB);

				Vector3d vecX_AB = pts[b] - pts[a]; 
				double dAB = vecX_AB.length();
				vecX_AB.normalize();//vecX_AB.vis(ptStart,i);
				Vector3d vecY_AB = vecX_AB.crossProduct(-vecZ);
				
				Point3d ptMid;
			//region Collect reconstructed arcs and segments
				if (bIsArcAB)
				{ 
					PLine arc(vecZ);
					arc.addVertex(pts[a]);
					double d = a==pts.length()-1?plTool.length()-dEps:plTool.getDistAtPoint(pts[b])-dEps;
					arc.addVertex(pts[b], plTool.getPointAtDist(d));
					plines.append(arc);	
					isArcs.append(true);
//					arc.transformBy(vecZ * U(50));
//					arc.vis(a);		

				// get arc cen
					Point3d ptCen;
					double radius;
					Point3d ptH = plTool.closestPointTo(ptAB);	//ptH.vis(4);
					double rha = Vector3d(pts[a] - ptH).length();
					double rhb = Vector3d(pts[b] - ptH).length();
					if (rha<dEps || rhb<dEps)
					{ 
						ptCen = ptAB;
						radius = .5 * dAB;
						
					}
				// get ptCen by intersction of two symetrials	
					else
					{ 
						Point3d ptM2 = (ptH + pts[a]) *.5;
						Vector3d vecXM = ptH - pts[a]; vecXM.normalize();
						Line(ptAB, vecY_AB).hasIntersection(Plane(ptM2, vecXM), ptCen);
						radius = Vector3d(ptCen - ptH).length();
//						PLine plA;
//						plA.createCircle(ptCen, vecZ, radius);
//						plA.vis(2);
//						ptCen.vis(abs(dMillRadius-radius)<dEps?3:1);
					}
					ptCens.append(ptCen);
					radii.append(radius);
					ptMid = ptH;
				}	
				else
				{ 
					plines.append(PLine(pts[a], pts[b]));
					isArcs.append(false);
					ptCens.append(ptAB);
					radii.append(0);
					ptMid = ptAB;
				}
				
				if (ppTool.pointInProfile(ptMid+vecY_AB*dEps)!=_kPointOutsideProfile)
					vecY_AB *= -1;
				vecNormals.append(vecY_AB);	
			//End Collect reconstructed arcs and segments//endregion 	
			}			
		//End Analyse tool pline and collect straight segments as well as arcs//endregion 

		//region Extent segments if adjacent to a rounded edge
			for (int i=0;i<plines.length();i++) 
			{ 
				PLine& pl =plines[i]; 
				int n = i == 0 ? pts.length() - 1 : i - 1;
				int m = i == pts.length() - 1 ? 0: i + 1;			
				int bIsArc = radii[i] > 0;
				
			//region modify straight segments if touching to a rounding arc
				if (!bIsArc)
				{ 
				// if the previous and/or next arc matches milling diameter the straight segment will be stretched to the corner
					int bIsRoundingN = abs(dMillRadius - radii[n]) < dEps;
					int bIsRoundingM = abs(dMillRadius - radii[m]) < dEps;
					
					Point3d pts[] = pl.vertexPoints(true);
					Point3d ptStart = pts.first();
					Point3d ptEnd = pts.last();
					Vector3d vecXSeg = ptEnd - ptStart;
					vecXSeg.normalize();
					Vector3d vecYSeg = vecXSeg.crossProduct(-vecZ);
					if (bIsRoundingN)
					{ 
						Point3d pt = plines[n].ptStart();
						Vector3d vec = plines[n].getTangentAtPoint(pt);
						//vec.vis(pt, 3);
						Line(pt, vec).hasIntersection(Plane(ptStart, vecYSeg), ptStart);
						//ptStart.vis(20);
					}
					if (bIsRoundingM)
					{ 
						Point3d pt = plines[m].ptEnd();
						Vector3d vec = plines[m].getTangentAtPoint(pt);
						//vec.vis(pt, 3);
						Line(pt, vec).hasIntersection(Plane(ptStart, vecYSeg), ptEnd);
						//ptEnd.vis(30);
					}
					
					if (bIsRoundingN || bIsRoundingM)
						pl = PLine(ptStart, ptEnd);
					if (!vecXSeg.isParallelTo(vecX) && !vecXSeg.isParallelTo(vecY)) bHasInclinedSeg = true;
				}
					
			//End modify straight segments if touching to a rounding arc//endregion 	

				pl.transformBy(vecZ * U(30));
				//pl.vis(i);  	ptCens[i].vis(2);vecNormals[i].vis(ptCens[i],3); 
			}//next i
			
							
		//End Extent segments if adjacent to a rounded edge//endregion 

		//region Add REQUESTS
			for (int i=0;i<plines.length();i++) 
			{ 
				PLine pl = plines[i]; 
				int bIsArc = radii[i] > 0;
				int bIsRounding = abs(dMillRadius - radii[i]) < dEps;
				
			// REQUESTS add radius dimension
				if (bIsArc && !bIsRounding)
				{ 
					if (bAddRadius)
					{ 
						DimRequestRadial dr(sParentKey, ptCens[i], pl.ptMid());
						dr.setStereotype(bIsReverse?sStereotypeRadius_Reverse:sStereotypeRadius);//
						dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
						//dr.vis(1); // visualize for debugging 
						addDimRequest(dr);						
					}
 					if (bAddGlobalArc)
					{ 
						Vector3d vecPerp = vecNormals[i];
						Point3d pts[] = pl.vertexPoints(true);
						pts.append(ptsExtremes);
						for (int xy=0;xy<2;xy++) 
						{ 
							Vector3d vecDir = xy == 0 ? vecX : vecY;
							Vector3d vecPerp = xy == 0 ? vecY : vecX;
							for (int p=0;p<pts.length();p++) 
							{ 
								Point3d pt = pts[p];
							// the dimpoint shall appear on the most aligned side to the normal at dim location
								Vector3d vecNormal = vecNormals[i];
								if (p<2)// get normal at point
								{
									Point3d _pt = p == 0 ? pl.getPointAtDist(dEps) : pl.getPointAtDist(pl.length() - dEps);
									vecNormal = pl.getTangentAtPoint(_pt).crossProduct(vecZView);//vecNormal.vis(pt,2);
								}
								if (vecPerp.dotProduct(vecNormal)<0)vecPerp *= -1;

								//vecPerp.vis(pt,1);
								Point3d _pts[] = Line(pt, vecPerp).orderPoints(plEnvelope.intersectPoints(Plane(pt, vecDir)));
								if (_pts.length() > 0)pt = _pts.last();
								
								DimRequestPoint dr(sParentKey, pt, vecDir, vecPerp); 
								dr.setStereotype(bIsReverse?sStereotypeGlobalArc_Reverse:sStereotypeGlobalArc);
								dr.addAllowedView(vecZView, true);//bAlsoReverseDirection);	
								//dr.vis(xy==0?3:62);
								addDimRequest(dr); // append to shop draw engine collector  
							}//next p 
						}//next xy					
					}
					if (bAddLengthArc)
					{ 
						String text;
						text.formatUnit(pl.length(), _kLength);
						text = "∩"+text;
						Vector3d vecPerp = vecNormals[i];
						Vector3d vecDir = vecPerp.crossProduct(vecZ);
						
						Point3d ptTxt = ptCens[i];
						Point3d _pts[]=pl.intersectPoints(Plane(ptTxt, vecDir));
						if (_pts.length() > 0) ptTxt = _pts.first();// - vecPerp * U(80); ;
						//
					// the exact text location cannot be set (version 22.0.19.1007)	
						DimRequestText dr(sParentKey, text, ptTxt, vecDir, vecPerp);
						dr.addAllowedView(vecZView, true);
						dr.setShowLeaderLine(false);
						dr.setStereotype(bIsReverse?sStereotypeLengthArc_Reverse:sStereotypeLengthArc);//
						//dr.vis(4);
						addDimRequest(dr);						
					}
				}
				
			// REQUESTS Segment
				if (!bIsArc)
				{ 
					if (bAddSegment)
					{ 
						Vector3d vecDir = vecNormals[i].crossProduct(vecZ);
						Vector3d vecPerp = vecNormals[i];
						Point3d ptsDim[] = pl.vertexPoints(true);
						
						DimRequestChain dr(sParentKey, vecDir, vecPerp, _kDimPar, _kDimNone);				
						for (int p=0;p<ptsDim.length();p++)		
						{
							if (p==0 || ptsDim.length()<3) dr.addNode(ptsDim[p],"<>" ," ");	
							else dr.addNode(ptsDim[p],"<>" ,"<>");		
						} 
						
						dr.setStereotype(bIsReverse?sStereotypeSegment_Reverse:sStereotypeSegment);
						dr.setMinimumOffsetFromDimLine(dMinimumOffsetFromSegment); 
						dr.setDeltaOnTop(bSegmentDeltaOnTop);
						dr.addAllowedView(vecZView, true);//bAlsoReverseDirection);		
						//dr.vis(5);
						addDimRequest(dr); // append to shop draw engine collector						
					}
										
					if (bAddGlobalSegment)
					{ 
						Vector3d vecPerp = vecNormals[i];
						for (int xy=0;xy<2;xy++) 
						{ 
							Vector3d vecDir = xy == 0 ? vecX : vecY;
							Vector3d vecPerp = xy == 0 ? vecY : vecX;
							if (vecPerp.dotProduct(vecNormals[i])<0)vecPerp *= -1;
							
							Point3d pts[] = pl.vertexPoints(true);
							pts.append(ptsExtremes);
							for (int p=0;p<pts.length();p++) 
							{ 
								Point3d pt = pts[p]; //pt.vis(1);
								Point3d _pts[] = Line(pt, vecPerp).orderPoints(plEnvelope.intersectPoints(Plane(pt, vecDir)));
								if (_pts.length() > 0)pt = _pts.last();
								
								DimRequestPoint dr(sParentKey, pt, vecDir, vecPerp); 
								dr.setStereotype(bIsReverse?sStereotypeGlobalSegment_Reverse:sStereotypeGlobalSegment);
								dr.addAllowedView(vecZView, true);//bAlsoReverseDirection);	
								//dr.vis(6);
								addDimRequest(dr); // append to shop draw engine collector  
							}//next p 
						}//next xy
	
					}
				}
			}//next i			
		//End Add dimrequests//endregion 	

			plTool.transformBy(vecZ * U(100));
			plTool.vis(3);

		}
				
	//End Loop AnalysedTools//endregion 

	}				
//End Strategy 2: dimension extrusion body freeprofiles//endregion 

//region Grouped Text DimRequests
	if (nStrategy!=1 && bAddText)
	{ 
	//Loop AnalysedTools
		for (int j = 0; j < fpTexts.length(); j++)
		{
			AnalysedFreeProfile fp = fpTexts[j];
			Vector3d vecZT = fp.vecZ();
			Point3d ptOrg = fp.ptOrg();
			
			//region Get associated view
			Vector3d vecXView = vecX, vecYView = vecY, vecZView = vecZ;
			for (int i = 0; i < vecXViews.length(); i++)
			{
				Vector3d _vecZView = vecXView.crossProduct(vecYView);
				if (_vecZView.isParallelTo(vecZT))
				{
					vecXView = vecXViews[i];
					vecYView = vecYViews[i];
					break;
				}
			}//next i
			vecZView = vecXView.crossProduct(vecYView);		//vecXView.vis(ptOrg, 1);	vecYView.vis(ptOrg, 3);	vecZView.vis(ptOrg, 150);
			int bIsReverse = ! vecZT.isCodirectionalTo(vecZView);
			//End Get associated view//endregion 	

			// get defining polyline from toolent: the plDefining might be segmented and not containg arcs due to performance reasons 	
			ToolEnt tent = fp.toolEnt();
			
		// Get text	
			String sValue=  tent.formatObject(sFormatText);
			// parse for any \P (new line)
			String text,sLines[0];
			{ 
				int left= sValue.find("\\P",0);
				while(left>-1)
				{
					sLines.append(sValue.left(left));
					sValue = sValue.right(sValue.length() - 2-left);
					left= sValue.find("\\P",0);
				}
				sLines.append(sValue);					
			}
			if (sLines.length()>0)	text = sLines.first();

		// add Request
			Point3d ptTxt;
			Map mx = mapTexts[j];
			ptTxt.setToAverage(mapTexts[j].getPoint3dArray("pts"));
			DimRequestText dr(sParentKey, text, ptTxt, vecXView, vecYView);
			for (int i=1;i<sLines.length();i++) dr.addLine(sLines[i]); 			 		
			dr.addAllowedView(vecZView, true);
			dr.setShowLeaderLine(bShowTextLeader);
			dr.setStereotype(bIsReverse?sStereotypeText_Reverse:sStereotypeText);//
			//dr.vis(2);
			addDimRequest(dr);			
			
		}// next j
	}
//End Text DimRequests//endregion 	
			

	


	
	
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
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
76:W]&T<Z7YC-,)&D`!`7`&*U:*`/_]ET
`




#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End