#Version 8
#BeginDescription
version   value="1.2" date="12jan18" author="thorsten.huck@hsbcad.com"
projected extreme dimensions supressed 
section views added
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary>
/// Consumes AnalysedCuts, AnalysedDoubleCuts and creates extreme dimensions based on the quader of the defining entity
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

/// <property name="Stereotype"> Defines the stereotype of the specified groupdimensions, <Empty> = dimension will be suppressed </ property >


/// History
///<version   value="1.2" date="12jan18" author="thorsten.huck@hsbcad.com"> projected extreme dimensions supressed  </version>
///<version   value="1.1" date="11jan18" author="thorsten.huck@hsbcad.com"> section views added  </version>
///<version   value="1.0" date="14mar17" author="thorsten.huck@hsbcad.com"> initial  </version>

//region Common Variables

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

    
// variables for repeating property and description strings    
    String sStereo = T("|Stereotype|")+" ";
    String sDescStereo =  T("|Defines the stereotype of|");
    String sDescStereo2 = T("|dimensions, <Empty> = dimension will be suppressed|");
    
// set a variable for a set of blank charactres to reuse same namings for multiple properties
    String sSpace;

// General
    String sOffsetOriginName = T("|Offset to Origin|");
    PropDouble dOffsetOrigin(nDoubleIndex++,U(10), sOffsetOriginName);
    dOffsetOrigin.setDescription(T("|Specifies the offset to the projected origin on the contour.|") + " " +
        T("|A negative value will offset the origin to a bounding box instead of the real contour.|"));
    dOffsetOrigin.setCategory(category);

// Dimrequest Point
    category = T("|Dimension Groups|");
    String sStereoExtremeName =sStereo +  T("|Extremes|")  + sSpace;sSpace=sSpace+" ";
    PropString sStereoExtreme(nStringIndex++,"*", sStereoExtremeName);
    sStereoExtreme.setDescription(sDescStereo + sStereoExtremeName + " " + sDescStereo2 );
    sStereoExtreme.setCategory(category);

    String sStereoDrpName = sStereo + +  T("|Contour|")+sSpace;sSpace=sSpace+" ";
    PropString sStereoDrp(nStringIndex++,"*", sStereoDrpName);
    sStereoDrp.setDescription(sDescStereo + sStereoDrpName + " " + sDescStereo2 );
    sStereoDrp.setCategory(category);

    String sStereoLeftName = sStereo + +  T("|Left|")+sSpace;sSpace=sSpace+" ";
    PropString sStereoLeft(nStringIndex++,"*", sStereoLeftName);
    sStereoLeft.setDescription(sDescStereo + sStereoLeftName + " " + sDescStereo2 );
    sStereoLeft.setCategory(category);
    
    String sStereoRightName = sStereo + +  T("|Right|")+sSpace;sSpace=sSpace+" ";
    PropString sStereoRight(nStringIndex++,"*", sStereoRightName);
    sStereoRight.setDescription(sDescStereo + sStereoRightName + " " + sDescStereo2 );
    sStereoRight.setCategory(category);

// Dimrequest Chain
    category = T("|Aligned Dimension|");
    String sStereoDrcName = sStereo  + sSpace;sSpace=sSpace+" ";
    PropString sStereoDrc(nStringIndex++,"*", sStereoDrcName);
    sStereoDrc.setDescription(sDescStereo + sStereoDrcName + " " + sDescStereo2 );
    sStereoDrc.setCategory(category);
    
    String sStereoDrcLeftName = sStereo +  T("|Left|") + sSpace;sSpace=sSpace+" ";
    PropString sStereoDrcLeft(nStringIndex++,"*", sStereoDrcLeftName);
    sStereoDrcLeft.setDescription(sDescStereo + sStereoDrcLeftName + " " + sDescStereo2 );
    sStereoDrcLeft.setCategory(category);
    
    String sStereoDrcRightName = sStereo +  T("|Right|") + sSpace;sSpace=sSpace+" ";
    PropString sStereoDrcRight(nStringIndex++,"*", sStereoDrcRightName);
    sStereoDrcRight.setDescription(sDescStereo + sStereoDrcRightName + " " + sDescStereo2 );
    sStereoDrcRight.setCategory(category);
    
    String sOffsetDrcName = T("|Offset Dimline|");
    PropDouble dOffsetDrc(nDoubleIndex++,U(50), sOffsetDrcName);
    dOffsetDrc.setDescription(T("|Specifies the minimal offset of the aligned dimension chain|"));
    dOffsetDrc.setCategory(category);

// Angles and Bevels
    category = T("|Angular|");
    String sStereoAngleLeftName = sStereo + T("|Angles|") + " " + T("|Left|") + sSpace;sSpace=sSpace+" ";
    PropString sStereoAngleLeft(nStringIndex++,"*", sStereoAngleLeftName);
    sStereoAngleLeft.setDescription(sDescStereo + sStereoAngleLeftName + " " + sDescStereo2 );
    sStereoAngleLeft.setCategory(category);    
    
    String sStereoAngleRightName = sStereo + T("|Angles|") + " " + T("|Right|") + sSpace;sSpace=sSpace+" ";
    PropString sStereoAngleRight(nStringIndex++,"*", sStereoAngleRightName);
    sStereoAngleRight.setDescription(sDescStereo + sStereoAngleRightName + " " + sDescStereo2 );
    sStereoAngleRight.setCategory(category);

    String sStereoAngleChainName =sStereo +  T("|Chain|")  + sSpace;sSpace=sSpace+" ";
    PropString sStereoAngleChain(nStringIndex++,"*", sStereoAngleChainName);
    sStereoAngleChain.setDescription(sDescStereo + sStereoAngleChainName + " " + sDescStereo2 );
    sStereoAngleChain.setCategory(category);    

    String sOffsetAngleName = T("|Offset Dimline|")+" ";
    PropDouble dOffsetAngle(nDoubleIndex++,U(50), sOffsetAngleName);
    dOffsetAngle.setDescription(T("|Specifies the minimal offset of the angular dimension|"));
    dOffsetAngle.setCategory(category);
    
    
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
                setPropValuesFromCatalog(sLastInserted);                    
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
        
        //D0
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetOrigin.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sOffsetOriginName+": " + dOffsetOrigin);	 nInd++;}	
		
		//S0
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoExtreme.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoExtremeName+": " + sStereoExtreme);	nInd++;}
		
		//S1
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrp.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrpName+": " + sStereoDrp);	 nInd++;}	
		
		//S2
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoLeft.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoLeftName+": " + sStereoLeft);	 nInd++;}

		//S3
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoRight.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoRightName+": " + sStereoRight);	 nInd++;}

		//S4
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrc.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrcName+": " + sStereoDrc);	 nInd++;}		

		//S5
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrcLeft.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrcLeftName+": " + sStereoDrcLeft);	 nInd++;}
		
		//S6
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrcRight.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrcRightName+": " + sStereoDrcRight);	 nInd++;}	

		//D1
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetDrc.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sOffsetDrcName+": " + dOffsetDrc);	 nInd++;}	
	
		//S7
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngleLeft.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" +sStereoAngleLeftName+": " + sStereoAngleLeft);	 nInd++;}
		
		//S8
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngleRight.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoAngleRightName+": " + sStereoAngleRight);	 nInd++;}
		
		//S9
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngleChain.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoAngleChainName+": " + sStereoAngleChain);	 nInd++;}

		//D2
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetAngle.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sOffsetAngleName+": " + dOffsetAngle);	 nInd++;}	
    }

// on MapIO
    if (_bOnMapIO)
    {
        int nInd;
                        
    // show the dialog to the user
        showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
        _Map = Map();
        
    // interpret the properties, and fill _Map
        _Map.setString(nInd++,dOffsetOrigin);
        _Map.setString(nInd++,sStereoExtreme);
        _Map.setString(nInd++,sStereoDrp);
        _Map.setString(nInd++,sStereoLeft);
        _Map.setString(nInd++,sStereoRight);    
        
        _Map.setString(nInd++,sStereoDrc);
        _Map.setString(nInd++,sStereoDrcLeft);
        _Map.setString(nInd++,sStereoDrcRight);
        _Map.setString(nInd++,dOffsetDrc);
        
        _Map.setString(nInd++,sStereoAngleLeft);
        _Map.setString(nInd++,sStereoAngleRight);
        _Map.setString(nInd++,sStereoAngleChain);
        _Map.setString(nInd++,dOffsetAngle);    
        return;
    }// END IF bOnMapIO_______________________________________________________


// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");


// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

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
	}

// error reporting
	if (!entDef.bIsValid())
	{
		reportMessage("\n" + scriptName() + ": " +T("|Could not find defining entity.|"));
		eraseInstance();
		return;
	}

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
	//bdDef.vis(2);
	
// declare a quader of the defining entity to achive most aligned directions
	double dX = gbDef.solidLength();
	double dY = gbDef.solidWidth();
	double dZ = gbDef.solidHeight();
	
	Quader qdrDef(ptCen, vecX, vecY,vecZ,dX,dY,dZ,0,0,0);		//qdrDef.vis(4);
	LineSeg segQdr(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));	//segQdr.vis(7);
	Point3d ptsExtremes[] = {segQdr.ptStart(), segQdr.ptEnd()};
	
// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 	

// allow selection of tools during debug
	if (bDebug)
	{ 
	// Trigger SelectToolIndices
		String sTriggerSelectToolIndices = T("|Select Tool Indices|");
		addRecalcTrigger(_kContext, sTriggerSelectToolIndices );
		if (_bOnRecalc && (_kExecuteKey==sTriggerSelectToolIndices || _kExecuteKey==sDoubleClick))
		{
			String sInput = getString(T("|Specify tool indices as ';' separated list or <Enter> to select all|"));//"3;1";//
			if (sInput.length()==0)
			{ 
				_Map.removeAt("ToolSet", true);				
			}
			else
			{ 
				Map map;
				String sTokens[] = sInput.tokenize(";");
				int nIndices[0];
				for (int i=0;i<sTokens.length();i++) 
				{ 
					String sToken = sTokens[i];
					int n=-1;
					if (sToken.length()>0)
						n=sToken.atoi(); 
						
					if (n>-1 && nIndices.find(n)<0 && n<allTools.length())
					{
						nIndices.append(n);
						map.appendInt("Index", n);
					}
				}
				_Map.setMap("ToolSet", map);
			}			
		}	
		
	// get selected tool indices from map	
		Map map = _Map.getMap("ToolSet");
		int nIndices[0];
		for (int i=0;i<map.length();i++) 
			nIndices.append(map.getInt(i)); 


	// remove any tool not being indexed
		AnalysedTool _allTools[0];
		for (int i=0;i<allTools.length();i++) 
		{ 
			if (nIndices.find(i)>-1)
				_allTools.append(allTools[i]); 
		}
		if (_allTools.length()>0)
			allTools = _allTools;	
	}


// report what we have got debug
	if (bDebug)
	{
		reportMessage("\n\n	Tool list: " +allTools.length() + " tool(s).");
		for(int i=0;i<allTools.length();i++)
		{
			AnalysedTool tool=allTools[i];
			reportMessage("\n		" + i + " = " +tool.toolType() + " - " + tool.toolSubType());

			if (_GenBeam.length()>0)
			{
				Display dp(1);
				dp.textHeight(U(20));
				if (tool.toolType()=="AnalysedCut")
				{
					dp.color(40);
					AnalysedCut t = (AnalysedCut)tool;
					t.normal().vis(t.ptOrg(), 40);
					dp.draw(i+":"+tool.toolSubType(),t.ptOrg(),_XW,_YW,0,0,_kDevice);
				}
				else if (tool.toolType()=="AnalysedDoubleCut")
				{
					AnalysedDoubleCut t = (AnalysedDoubleCut)tool;
					t.vecN1().vis(t.ptOrg(), 1);
					dp.draw(i+":"+tool.toolSubType(),t.ptOrg(),_XW,_YW,0,0,_kDevice);
				}
			}
		}
		reportMessage("\n");	
	}	

	
	AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(allTools);	
	AnalysedDoubleCut doublecuts[] = AnalysedDoubleCut().filterToolsOfToolType(allTools);	

	
	

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();	

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};
	Vector3d vecZViews[]={vecZ, -vecX, -vecY};

// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");

		vecXViews.setLength(0);
		vecYViews.setLength(0);
		vecZViews.setLength(0);
		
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
	
	// using the vecD supports projected views	
		for(int i=0;i<viewDatas.length();i++)
		{
			ViewData viewData = viewDatas[i];
			String sUserId1 =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();
			if (cs.vecZ().isParallelTo(_ZW))
			{ 
				vecXViews.append(cs.vecX());//qdrDef.vecD(cs.vecX()));//cs.vecX());////
				vecYViews.append(cs.vecY());//qdrDef.vecD(cs.vecY()));//cs.vecY());//
				vecZViews.append(cs.vecZ());
			}
			else
			{
				vecXViews.append(qdrDef.vecD(cs.vecX()));//cs.vecX());////
				vecYViews.append(qdrDef.vecD(cs.vecY()));//cs.vecY());//
				vecZViews.append(cs.vecZ());				
			}


			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());
		}
	}
	//vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);


// remove cuts, perpendicular to beam X axis
	for (int c=cuts.length()-1 ; c >= 0  ; c--)
	{
	   if (cuts[c].normal().isParallelTo(vecX))
	   	cuts.removeAt(c);
	}


// loop views and collect contours and outlines per view direction
	PLine plViewOutlines[0],plViewContours[0];
	for (int v=0; v<vecXViews.length(); v++) 
	{	
	// max 3 views allowed for dimensions
		if (v>2)continue;
		
	// the view	
		Vector3d vecXView = vecXViews[v];vecXView .normalize();
		Vector3d vecYView = vecYViews[v];vecYView .normalize();
		Vector3d vecZView = vecXView.crossProduct(vecYView);	
	
	// get outline
		Plane pnZ(ptCen ,vecZView);
	
	// get the contour
		PlaneProfile ppContour,ppDimOutline;
		{
			ppContour=bdDef.shadowProfile(pnZ);	
			ppDimOutline = ppContour;
		}
		LineSeg segContour=ppContour.extentInDir(vecXView);
	
	// get the contour, and add all openings
		PLine plRings[] =ppContour.allRings();;
		int bIsOp[] = ppContour.ringIsOpening();		
		PLine plContour;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plContour.area()<plRings[r].area())
				plContour= plRings[r];	
		//plContour.vis(v);
		plViewContours.append(plContour);
		
	// get offseted outline
		PLine plOutline;
		ppDimOutline.shrink(-U(5));
		plRings=ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];	
		//plOutline.vis(v);
		plViewOutlines.append(plOutline);
	}


// set test view for debug
	int nTestView=-1;
	if (bDebug)nTestView=(_ThisInst.color()>-1 && _ThisInst.color()<3?_ThisInst.color():-1);


	//endregion // end region common variables


// loop views
for (int v = 0; v < vecXViews.length(); v++)
{
	//region common
	// max 3 views allowed for dimensions
	if (v > 2)continue;
	
	if (_bOnDebug && nTestView >- 1 && nTestView != v)
	{
		reportMessage("\nDEBUG: skipping view " + v);
		continue;
	}
	
	// the view
	Vector3d vecXView = vecXViews[v];vecXView .normalize();
	Vector3d vecYView = vecYViews[v];vecYView .normalize();
	Vector3d vecZView = vecXView.crossProduct(vecYView);
	Plane pnView(ptCen, vecZView);
	String sStereo;
	
	vecXView .vis(_Pt0,1);
	vecYView .vis(_Pt0,3);
	if (bDebug)reportMessage("\n\n" + scriptName() + " starting view " + v + " vecXView: " + vecXView + " vecYView: " + vecYView);
	
	// get contour
	PLine plContour;
	for (int v = 0; v < plViewContours.length(); v++)
	{
		if (plViewContours[v].coordSys().vecZ().isParallelTo(vecZView))
		{
			plContour = plViewContours[v];break;
		}
	}
	plContour.vis(v);
	
	// get outline
	PLine plOutline;
	for (int v = 0; v < plViewOutlines.length(); v++)
	{
		if (plViewOutlines[v].coordSys().vecZ().isParallelTo(vecZView))
		{
			plOutline = plViewOutlines[v];break;
		}
	}
	
	
// add extremes
	sStereo =sStereoExtreme;// vecX.isParallelTo(vecZView)?sStereoDrp:sStereoExtreme;
	int bIsProjectedView = !vecZView.isParallelTo(qdrDef.vecD(vecZView));// version value="1.2" date="12jan18
	if (sStereo.length()>0 && !bIsProjectedView)
	{
		Point3d ptsDim[0];
		//ptsDim = ptsExtremes;
		ptsDim = Plane(ptCen, vecZView).projectPoints(ptsExtremes);
	
	// init x
		Vector3d vecDir=vecXView;
		Vector3d vecPerp=vecYView;

	// loop x and y
		for (int xy=0;xy<2;xy++) 
		{ 
		// continue non perp (x-aligend projected) 	
			if (!vecDir.isPerpendicularTo(vecZView))
			{
			// init y	
				vecDir=vecYView;
				vecPerp=-vecXView;
				continue;				
			}			
		
			for (int p = 0; p < ptsDim.length();p++)
			{
				Point3d pt = ptsDim[p];
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
				ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
				
				DimRequestPoint dr(sParentKey , pt, vecDir, vecPerp);//					
				dr.setStereotype(sStereo);//
				
				if (p==0)	dr.setIsChainDimReferencePoint(true);	
				else		dr.setNodeTextCumm("<>");
				dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
				//dr.vis(v+1); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector
			}// next p		
			
		// init y	
			vecDir=vecYView;
			vecPerp=-vecXView;
		}
	}	
	//endregion common head
	
// loop cuts
	for (int i=0;i<cuts.length();i++) 
	{ 
		AnalysedCut cut=cuts[i];
		Point3d ptOrg=cut.ptOrg();;
		Vector3d vecSide=cut.vecSide();
		Vector3d vecNormal= cut.normal();
		Point3d ptsQIP[] = cut.bodyPointsInPlane();
		String toolSubType = cut.toolSubType();

		
	//region Hip
		if (toolSubType == _kACHip && vecZView.isParallelTo(vecX))
		{ 
			vecSide.vis(ptOrg, 70);
			//for (int p=0;p<ptsQIP.length();p++) ptsQIP[p].vis(i); 

		// init with x direction
			Vector3d vecDir=vecXView;
			Vector3d vecPerp=vecYView;

		// get points
			Point3d pts[] = Line(ptCen, -vecPerp).orderPoints(pnView.projectPoints(ptsQIP));

		// get angles
			Vector3d vecX1 = vecXView;
			sStereo = sStereoAngleLeft;
			if (vecNormal.dotProduct(vecXView)<0) 
			{
				sStereo = sStereoAngleRight;
				vecX1 *= -1;
			}
			
			if (pts.length()>0 && sStereo.length()>0)
			{ 
				double dScale = U(150);
				Point3d ptCenter=pts[0], ptXLine1, ptXLine2, ptOnArc;
				
				Vector3d vecX2 = vecZView.crossProduct(vecNormal);
				if (vecX1.dotProduct(vecX2) < 0)vecX2 *= -1;
				Vector3d vecArc = (vecX1 + vecX2); vecArc.normalize();

				ptCenter += vecX1 * (U(50)+abs(vecX1.dotProduct(pts[0]-pts[pts.length()-1]))) + vecPerp * U(200);
				ptOnArc = ptCenter + vecArc * dScale;	
				ptXLine1 = ptCenter + vecX1 * dEps;
				ptXLine2 = ptCenter + vecX2 * dEps;

				//ptXLine1.vis(1);ptXLine2.vis(2);ptOnArc.vis(2);ptCenter.vis(3);
				
				DimRequestAngular dra(sParentKey, ptCenter, ptXLine1,ptXLine2, ptOnArc); 
				dra.setStereotype(sStereo);
				dra.addAllowedView(vecZView, true);
				addDimRequest(dra);
		
			}			

		// loop x and y
			for (int xy=0;xy<2;xy++) 
			{ 
			// swap perp side
				sStereo = sStereoRight;
				if (vecNormal.dotProduct(vecPerp) < 0)
				{
					vecPerp *= -1;
					sStereo = sStereoLeft;
				}
				if (sStereo == "")continue;
				
			// append extrems for horizontal dimlines	
				Point3d ptsDim[0]; ptsDim = pts;
				if (vecDir.isParallelTo(vecY))
					ptsDim.append(pnView.projectPoints(ptsExtremes));				
				
			// order dimpoints
				ptsDim = Line(ptCen, vecDir).orderPoints(ptsDim);
				//for (int p=0;p<ptsDim.length();p++) ptsDim[p].vis(i);				
				
				for (int p = 0; p < ptsDim.length();p++)
				{
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
					ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
					
					DimRequestPoint drHip(sParentKey , pt, vecDir, vecPerp);//					
					drHip.setStereotype(sStereo);//
					
					if (p==0)	drHip.setIsChainDimReferencePoint(true);	
					else		drHip.setNodeTextCumm("<>");
					drHip.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					if (xy==0 && p==0)drHip.vis(6);
					//drHip.vis(v+xy); // visualize for debugging 
					addDimRequest(drHip); // append to shop draw engine collector
				}// next p	
				
			// init y	
				vecDir=vecYView;
				vecPerp=-vecXView;				 
			}

		
		
		}
		//endregion
	
	//region Compound
		else if (toolSubType == _kACCompound && vecNormal.isPerpendicularTo(vecZView))// && vecZ.isParallelTo(gbDef.vecD(vecZView)))// )
		{
			vecSide.vis(ptOrg, 80);
			vecNormal.vis(ptOrg, 80);
		// init with X direction
			Vector3d vecDir=vecX;
			if (vecDir.dotProduct(vecNormal) < 0)vecDir *= -1;
			Vector3d vecPerp=vecYView;

		// get points
			Point3d pts[] = Line(ptCen, -vecDir).orderPoints(pnView.projectPoints(ptsQIP));
			for (int p=0;p<pts.length();p++) ptsQIP[p].vis(p); 
			
		// get angles
			Vector3d vecX1 = vecPerp;//vecDir.crossProduct(vecZView).crossProduct(-vecZView);
			sStereo = sStereoAngleLeft;
			if (vecNormal.dotProduct(vecPerp)<0) 
			{
				sStereo = sStereoAngleRight;
				vecX1 *= -1;
			}
			
			if (pts.length()>0 && sStereo.length()>0)
			{ 
				double dScale = U(150);
				Point3d ptCenter=pts[0], ptXLine1, ptXLine2, ptOnArc;
				
				Vector3d vecX2 = vecZView.crossProduct(vecNormal);
				if (vecX1.dotProduct(vecX2) < 0)vecX2 *= -1;
				Vector3d vecArc = (vecX1 + vecX2); vecArc.normalize();

				Point3d ptEdge = ptCen + vecSide * .5 * gbDef.dD(vecSide);
				ptCenter += vecSide * (U(50)+vecX1.dotProduct(ptEdge-ptCenter)) + vecDir * U(300);
				ptOnArc = ptCenter + vecArc * dScale;	
				ptXLine1 = ptCenter + vecX1 * dEps;
				ptXLine2 = ptCenter + vecX2 * dEps;

				//ptXLine1.vis(1);ptXLine2.vis(2);ptOnArc.vis(2);ptCenter.vis(3);
				vecX1.vis(ptCenter, 1);
				vecX2.vis(ptCenter, 2);
				
				DimRequestAngular dra(sParentKey, ptCenter, ptXLine1,ptXLine2, ptOnArc); 
				dra.setStereotype(sStereo);
				dra.addAllowedView(vecZView, true);
				dra.vis(6);
				addDimRequest(dra);
		
			}			
			
			
		}//endregion
	}
	
//region double cuts
	for (int i=0;i<doublecuts.length();i++)
	{ 
		AnalysedDoubleCut doublecut=doublecuts[i];
		Point3d ptOrg=doublecut.ptOrg();;
		Vector3d vecSide=doublecut.vecSide();
		String toolSubType = doublecut.toolSubType();
		Point3d ptsPAL[] = doublecut.bodyPointsAlongLine();
		
	// collectors of individual cuts
		Vector3d vecNs[] = { doublecut.vecN1(),doublecut.vecN2()};
		double dAngles[] = { doublecut.dAngle1(),doublecut.dAngle2()};
		double dBevels[] = { doublecut.dBevel1(),doublecut.dBevel2()};

		//region Valley
		if (toolSubType == _kADCValley && vecZView.isParallelTo(vecX))
		{
			vecSide.vis(ptOrg, 70);
			vecNs[0].vis(ptOrg, 1);
			vecNs[1].vis(ptOrg, 2);
			
			
		// init with x direction
			Vector3d vecDir=vecXView;
			Vector3d vecPerp=vecYView;	

		// get points
			Point3d pts[] = Line(ptCen, vecPerp).orderPoints(pnView.projectPoints(ptsPAL));
			
			for (int j=0;j<vecNs.length();j++) 
			{ 
				Vector3d vecNormal = vecNs[j];
				double dScale = U(150);
				Point3d ptCenter=pts[0], ptXLine1, ptXLine2, ptOnArc;

			// get angles
				Vector3d vecX1 = vecXView;
				sStereo = sStereoAngleLeft;
				if (vecNormal.dotProduct(vecXView)<0) 
				{
					sStereo = sStereoAngleRight;
					vecX1 *= -1;
				}
				vecNormal.vis(ptCenter, 6);
				vecX1.vis(ptCenter, 5);

				Vector3d vecX2 = vecZView.crossProduct(vecNormal);
				if (vecX1.dotProduct(vecX2) < 0)vecX2 *= -1;
				vecX2.vis(ptCenter, 5);
				Vector3d vecArc = (vecX1 + vecX2); vecArc.normalize();

				Point3d ptEdge = ptCen + vecX1 * .5 * gbDef.dD(vecX1);
				ptCenter += -vecX1 * (U(150)+dScale+vecX1.dotProduct(ptEdge-ptCenter)) + vecPerp * U(200);
				ptOnArc = ptCenter + vecArc * dScale;	
				ptXLine1 = ptCenter + vecX1 *dEps;// U(100);
				ptXLine2 = ptCenter + vecX2 *dEps;// U(100);

				//ptXLine1.vis(1);ptXLine2.vis(2);ptOnArc.vis(2);ptCenter.vis(3);
				
				DimRequestAngular dra(sParentKey, ptCenter, ptXLine1,ptXLine2, ptOnArc); 
				dra.setStereotype(sStereo);
				dra.addAllowedView(vecZView, true);
				dra.vis(j);
				addDimRequest(dra);
		
			}			
			
			
			
		}//endregion
	}
	//endregion
 	
	
	
	
	
}// next v



//// loop views
//	int vStart = 0;
//	int vEnd = vecXViews.length();
//	
//	if (_bOnDebug == 1 && _ThisInst.color()>0 && _ThisInst.color()<=vecXViews.length())
//	{
//		vStart = _ThisInst.color()-1;
//		vEnd = _ThisInst.color();
//	}
//	
//	
//	for (int v=vStart; v<vEnd; v++)
//	{	
//
//	// the view	
//		Vector3d vecXView = vecXViews[v];vecXView .normalize();
//		Vector3d vecYView = vecYViews[v];vecYView .normalize();
//		Vector3d vecZView = vecZViews[v];vecZView .normalize();	
//
//	// get outline
//		Plane pnZ(ptCen ,vecZView);
//	
//	// get the contour
//		PlaneProfile ppContour,ppDimOutline;
//		if (vecZView.isParallelTo(vecZ) && sip.bIsValid())
//		{
//			ppContour = PlaneProfile(sip.plEnvelope());
//			ppDimOutline=bdDef.shadowProfile(pnZ);
//		}	
//		else if (vecZView.isParallelTo(vecZ) && gbDef.bIsKindOf(Sheet()))
//		{ 
//			ppContour = PlaneProfile(((Sheet)gbDef).plEnvelope());
//			ppDimOutline=bdDef.shadowProfile(pnZ);
//		}	
//		else
//		{
//			ppContour=bdDef.shadowProfile(pnZ);	
//			ppDimOutline = ppContour;
//		}
//	
//	// get the contour, and add all openings
//		PLine plRings[] =ppContour.allRings();;
//		int bIsOp[] = ppContour.ringIsOpening();		
//		PLine plContour;
//		for (int r=0; r<plRings.length(); r++) 
//			if (!bIsOp[r] && plContour.area()<plRings[r].area())
//				plContour= plRings[r];	
//		
//	// get offseted outline
//		PLine plOutline;
//		ppDimOutline.shrink(-abs(dOffsetOrigin));
//		if (dOffsetOrigin<0)
//			plOutline.createRectangle(ppDimOutline.extentInDir(vecXView), vecXView, vecYView);
//		else
//		{
//			plRings=ppDimOutline.allRings();;
//			bIsOp = ppDimOutline.ringIsOpening();
//			for (int r=0; r<plRings.length(); r++) 
//				if (!bIsOp[r] && plOutline.area()<plRings[r].area())
//					plOutline = plRings[r];		
//		}
//		plOutline.vis(v);
//		
//		
//	//region add dimensions for extremes ____________________________________________________________________________________________________________________________ extremes
//		if (sStereoExtreme.length()>0)
//		{
//			Point3d ptsDim[0];
//			//ptsDim = ptsExtremes;
//			ptsDim = Plane(ptCen, vecZView).projectPoints(ptsExtremes);
//		
//		// init x
//			Vector3d vecDir=vecXView;
//			Vector3d vecPerp=vecYView;
//			
//		// loop x and y
//			for (int xy=0;xy<2;xy++) 
//			{ 
//			// continue non perp (x-aligend projected) 	
//				if (!vecDir.isPerpendicularTo(vecZView))
//				{
//					if(bDebug)reportMessage("\n"+ scriptName() + " vecDir:"  + vecDir + " not perp to vecZView " + vecZView);
//				// init y	
//					vecDir=vecYView;
//					vecPerp=-vecXView;
//					continue;				
//				}			
//			
//				for (int p = 0; p < ptsDim.length();p++)
//				{
//					Point3d pt = ptsDim[p];
//					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
//					ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
//					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
//					
//					DimRequestPoint dr(sParentKey , pt, vecDir, vecPerp);//					
//					dr.setStereotype(sStereoExtreme);//
//					
//					if (p==0)	dr.setIsChainDimReferencePoint(true);	
//					else		dr.setNodeTextCumm("<>");
//					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
////					dr.vis(v+1); // visualize for debugging 
//					addDimRequest(dr); // append to shop draw engine collector
//				}// next p		
//				
//			// init y	
//				vecDir=vecYView;
//				vecPerp=-vecXView;
//			}
//		}
//		//endregion
//		
//		// add dimensions for cuts ____________________________________________________________________________________________________________________________cuts
//		AnalysedCut cutViews[0];
//		AnalysedCut cutCompounds[0];
//		
//		for (int i=0; i<cuts.length(); i++)
//		{
//		    if (cuts[i].toolSubType() == _kACCompound)
//				cutCompounds.append(cuts[i]);
//		}
//		
//		cutViews = cuts;
//		for (int i=cutViews.length()-1 ; i >= 0  ; i--)
//		{
//			Vector3d vecCutNormal = cutViews[i].normal();
////		    if (!vecCutNormal.isPerpendicularTo(vecZView))
//		    if (cutViews[i].toolSubType() != _kACCompound && !vecCutNormal.isPerpendicularTo(vecZView))
//			{
//				cutViews.removeAt(i);
//				continue;
//			}
//				
//			Vector3d vecExtremesCheck (ptsExtremes[0] - ptsExtremes[ptsExtremes.length()-1]);
//			double dExtremesAngle = vecX.angleTo(vecExtremesCheck);
//			Vector3d vecCheckCut = vecX.crossProduct(vecCutNormal).crossProduct(vecCutNormal);
//			double dCheckAngle = vecX.angleTo(vecCheckCut);
//			
//			if (vecX.isParallelTo(vecZView) && dExtremesAngle > dCheckAngle)
//				cutViews.removeAt(i);
//		}
////		
////		for (int c=0; c< cutViews.length(); c++)
////		cutViews[c].normal().vis(cutViews[c].ptOrg(), 30);
//		
//		// init x
//			Vector3d vecDir;
//			Vector3d vecPerp;
//			
//		// loop dimline directions
//			for (int xy=0;xy<4;xy++) 
//			{ 
//				String sStereo;
//				String sStereoChain;
//				String sStereoAngle;
//				int nDeltaOnTop;
//				
//				if (xy == 0) // top
//				{
//					vecDir=vecXView;
//					vecPerp=vecYView;
//					sStereo = sStereoLeft;
//					sStereoChain = sStereoDrcLeft;
//					sStereoAngle = sStereoAngleLeft;
//					nDeltaOnTop = true;
//				}
//			
//				else if (xy == 1) // left
//				{
//					vecDir=vecYView;
//					vecPerp=-vecXView;
//					sStereo = sStereoDrp;
//					sStereoChain = sStereoDrc;
//					sStereoAngle = "*";
//					nDeltaOnTop = true;
//				}
//				
//				else if (xy == 2) // bottom
//				{
//					vecDir=vecXView;
//					vecPerp=-vecYView;
//					sStereo = sStereoRight;
//					sStereoChain = sStereoDrcRight;
//					sStereoAngle = sStereoAngleRight;
//					nDeltaOnTop = false;
//				}
//				
//				else // (xy == 3) // right
//				{
//					vecDir=vecYView;
//					vecPerp=vecXView;
//					sStereo = sStereoDrp;
//					sStereoChain = sStereoDrc;
//					sStereoAngle = "*";
//					nDeltaOnTop = false;
//				}
//				
//			// continue non perp (x-aligend projected) 	
//				if (!vecDir.isPerpendicularTo(vecZView))
//				{
//					if(bDebug)reportMessage("\n"+ scriptName() + " vecDir:"  + vecDir + " not perp to vecZView " + vecZView);
//						continue;				
//				}
//				
//				Line lnSort (_Pt0, vecDir);
//												
//				if (sStereoLeft.length()>0 || sStereoRight.length()>0 || sStereoDrp.length()>0 || sStereoAngle.length()>0 || sStereoDrc.length()>0)
//				{
//					Point3d ptsDim[0];		
//					
//					for (int i=0; i < cutViews.length() ; i++)
////					for (int i=0; i < 1 ; i++)
//					{
//						if (cutViews[i].toolSubType() == _kACCompound)
//							reportMessage("\n2-achsig");
//							
//						Vector3d vecCutNormal = cutViews[i].normal();
//						Plane pnCut (cutViews[i].ptOrg(), vecCutNormal);
//						
//						
//						
//						Line lnX0 (qdrDef.lnEdgeD(qdrDef.vecZ(), -qdrDef.vecY()));
//						Line lnX1 (qdrDef.lnEdgeD(-qdrDef.vecY(), -qdrDef.vecZ()));
//						Line lnX2 (qdrDef.lnEdgeD(-qdrDef.vecZ(), qdrDef.vecY()));
//						Line lnX3 (qdrDef.lnEdgeD(qdrDef.vecY(), qdrDef.vecZ()));
//						
//						Point3d ptCuts[0], pt;
//						if (lnX0.hasIntersection(pnCut,pt))ptCuts.append(pt);
//						if (lnX1.hasIntersection(pnCut,pt))ptCuts.append(pt);
//						if (lnX2.hasIntersection(pnCut,pt))ptCuts.append(pt);
//						if (lnX3.hasIntersection(pnCut,pt))ptCuts.append(pt);
//						
////						ptCuts.append(lnX0.intersect(pnCut,0));
////						ptCuts.append(lnX1.intersect(pnCut,0));
////						ptCuts.append(lnX2.intersect(pnCut,0));
////						ptCuts.append(lnX3.intersect(pnCut,0));
//						reportNotice("\nxy" + xy + " ok");							
//						
////						ptCuts = cutViews[i].bodyPointsInPlane();
//						vecCutNormal = vecCutNormal.crossProduct(vecZView).crossProduct(-vecZView);
//						vecCutNormal.normalize();
//						
//						Vector3d vecSortDirection = vecCutNormal.crossProduct(vecZView);
//
//						Vector3d vecZCut = vecZView.crossProduct(vecCutNormal).crossProduct(-vecCutNormal); 
////						vecZCut.vis(cutViews[i].ptOrg(), 5);
////						Vector3d vecSortDirection = vecCutNormal.crossProduct(vecZCut); 
////						vecSortDirection.vis(cutViews[i].ptOrg(), 1);
//						
//						ptCuts = Line (_Pt0, vecSortDirection).orderPoints(ptCuts);
//												
//						if (vecPerp.dotProduct(vecCutNormal) < dEps)
//							continue;
//						
//						vecCutNormal.vis(cutViews[i].ptOrg(), 30);
//												
////						for (int i=0 ; i < ptCuts.length() ; i++)
////				 			ptCuts[i].vis(i+1);
//						
//						if (ptCuts.length() > 0)
//						{
//							Point3d ptRef1 = Line (ptCuts[0], vecZCut).intersect(pnZ, 0);
//							Point3d ptRef2 = Line (ptCuts[ptCuts.length()-1], vecZCut).intersect(pnZ, 0);
//							
//							ptRef1.vis(30);
//							ptRef2.vis(6);
//							
//							
////							ptCuts = pnZ.projectPoints(ptCuts);
//													
////							Line lnSortPoints (_Pt0, -vecCutNormal);
////							ptCuts = lnSortPoints.orderPoints(ptCuts);
////							ptCuts.setLength(2);
//
//
//
//						// determine if points need to be appended to dimrequest point array (only if not the same as the extremes)
//							int nAppend0 = 1;
//							int nAppend1 = 1;
//							
//							for (int j=0; j<ptsExtremes.length(); j++)
//							{
//								double d = abs(vecDir.dotProduct(ptsExtremes[j] - ptRef1));
//								
//								if (abs(vecDir.dotProduct(ptsExtremes[j] - ptRef1)) < dEps)
//									nAppend0 = 0;
//							}
//								
//							for (int j=0; j<ptsExtremes.length(); j++)
//							{
//								double d = abs(vecDir.dotProduct(ptsExtremes[j] - ptRef2));
//								
//								if (abs(vecDir.dotProduct(ptsExtremes[j] - ptRef2)) < dEps)
//									nAppend1 = 0;
//							}			
//										
//							if ((nAppend0 + nAppend1) > 0)
//							{
//								ptsDim.append(ptRef1);
//								ptsDim.append(ptRef2);
//							}
//
//
//
//
//							
////						// determine if points need to be appended to dimrequest point array (only if not the same as the extremes)
////							int nAppend0 = 1;
////							int nAppend1 = 1;
////							
////							for (int j=0; j<ptsExtremes.length(); j++)
////							{
////								double d = abs(vecDir.dotProduct(ptsExtremes[j] - ptCuts[0]));
////								
////								if (abs(vecDir.dotProduct(ptsExtremes[j] - ptCuts[0])) < dEps)
////									nAppend0 = 0;
////							}
////								
////							for (int j=0; j<ptsExtremes.length(); j++)
////							{
////								double d = abs(vecDir.dotProduct(ptsExtremes[j] - ptCuts[ptCuts.length()-1]));
////								
////								if (abs(vecDir.dotProduct(ptsExtremes[j] - ptCuts[ptCuts.length()-1])) < dEps)
////									nAppend1 = 0;
////							}			
////										
////							if ((nAppend0 + nAppend1) > 0)
////							{
////								ptsDim.append(ptCuts[0]);
////								ptsDim.append(ptCuts[ptCuts.length()-1]);
////							}
//						}
//							
////						for (int i=0 ; i < ptsDim.length() ; i++)
////				 		ptsDim[i].vis(xy);
//				 		
//
//					// angular dimensions
//						if (sStereoAngle.length()>0)
//						{
//							if (abs(vecDir.dotProduct(vecCutNormal)) > abs(vecPerp.dotProduct(vecCutNormal)))
//							{
//								
//								Vector3d vecX2 = vecX;
//								if (vecX2.dotProduct(vecCutNormal) < 0)
//									vecX2 = -vecX;
//								
//								if (vecX.isParallelTo(vecZView))
//									vecX2 = qdrDef.vecD(vecCutNormal.crossProduct(vecZView));
//								
//								Line lnSortPointsAngle (_Pt0, -vecX2);
//								Point3d ptCutAngles[] = lnSortPointsAngle.orderPoints(ptCuts);
//								if (ptCutAngles.length() < 1)continue;
//								vecX2.normalize();
//								
//								Point3d ptCenter = pnZ.closestPointTo(ptCutAngles[0]);
//								Vector3d vecX1 = vecZView.crossProduct(vecCutNormal);
//								vecX1.normalize();
//								
//								double d = (vecX1).angleTo(vecX2, vecZView);
//								
//								if ((vecX1).angleTo(vecX2, vecZView) > 180)
//									vecX1 = -vecX1;
//									
//								if ((vecX1).angleTo(vecX2, vecZView) > 90)
//									vecX1 = -vecX1;
//								
//								Point3d ptXLine1 = ptCenter + vecX1*U(5);
//								Point3d ptXLine2 = ptCenter + vecX2*U(5);
//													
//								if ((ptXLine1 - ptCenter).angleTo((ptXLine2 - ptCenter), vecZView) > U(180))
//								{
//									ptXLine1 = ptCenter + vecX2*U(5);
//									ptXLine2 = ptCenter + vecX1*U(5);
//								}
//								
//								vecX1.vis(ptXLine2, 3);
//								
//								ptXLine1.transformBy(vecX1*dOffsetAngle);
//								ptXLine2.transformBy(vecX1*dOffsetAngle);
//								ptCenter.transformBy(vecX1*dOffsetAngle);
//								Vector3d vecMoveArc = ((ptXLine1 - ptCenter)+(ptXLine2 - ptCenter))/2; vecMoveArc.normalize();
//								Point3d ptOnArc = (ptXLine1+ptXLine2)/2;
//								ptOnArc.transformBy(vecMoveArc*U(150));
//								
//								PLine plAngle (ptXLine1, ptCenter);
//								plAngle.vis(5);
//								PLine plAngle2 (ptXLine2, ptCenter);
//								plAngle2.vis(6);
//								
//								DimRequestAngular drA1 (sParentKey, ptCenter, ptXLine1, ptXLine2, ptOnArc);
//								
//								drA1.setStereotype(sStereoAngle);
//								drA1.addAllowedView(vecZView, true);
//								//drA1.vis(6);
//								addDimRequest(drA1);
//							}
//						}
//						
//					// dimlines aligned
//						if (sStereoDrc.length()>0)
//						{
////							if (abs(vecPerp.dotProduct(vecCutNormal)) < abs(vecDir.dotProduct(vecCutNormal)) || vecPerp.dotProduct(vecCutNormal) < 0)
//							if (vecPerp.dotProduct(vecCutNormal) < 0)
//								continue;
//							
//							Line lnSortAligned (_Pt0, -vecCutNormal);
//							Point3d ptCutAligneds[] = lnSortAligned.orderPoints(ptCuts);
//							ptCutAligneds.setLength(2);
//							
//							DimRequestChain drc(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);//
//							drc.addNode(ptCutAligneds[0], "<>", " ");
//							drc.addNode(ptCutAligneds[ptCutAligneds.length()-1], "<>", "<>");
//							
//							drc.setStereotype(sStereoChain);
//							drc.setDeltaOnTop(nDeltaOnTop);
//							drc.setMinimumOffsetFromDimLine(dOffsetDrc);
//							drc.addAllowedView(vecZView, true);
////							drc.vis(30);
//							addDimRequest(drc); // append to shop draw engine collector
//						}
//					}
//					
//			// dimlines (groups)
//				if (sStereo.length()>0)
//				{
//					for (int p = 0; p < ptsDim.length();p++)
//					{
//						Point3d pt = ptsDim[p];
//						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
//						ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
//						if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
//						
//						DimRequestPoint dr(sParentKey , pt, vecDir, vecPerp);//
//						dr.setStereotype(sStereo);//
//						
//						if (p==0)	dr.setIsChainDimReferencePoint(true);
//						else		dr.setNodeTextCumm("<>");
//						dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
//						//					dr.vis(v+1); // visualize for debugging
//						addDimRequest(dr); // append to shop draw engine collector
//					}// next p
//				}
//			}
//		}
//	}
//
//	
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