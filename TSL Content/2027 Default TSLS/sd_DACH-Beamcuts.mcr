#Version 8
#BeginDescription
version   value="1.8" date="12jan18" author="thorsten.huck@hsbcad.com"
compound ValleyBirdsmouth Urlot bugfix 
HipBirdsmouth Urlot corrected, top projection valley rafters fixed 
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary>
/// Consumes AnalysedBeamCuts and creates extreme dimensions based on the quader of the defining entity
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

/// <property name="Stereotype"> Defines the stereotype of the specified groupdimensions, <Empty> = dimension will be suppressed </ property >


/// History
///<version   value="1.8" date="12jan18" author="thorsten.huck@hsbcad.com"> compound ValleyBirdsmouth Urlot bugfix </version>
///<version   value="1.7" date="11jan18" author="thorsten.huck@hsbcad.com"> HipBirdsmouth Urlot bugfix </version>
///<version   value="1.6" date="11jan18" author="thorsten.huck@hsbcad.com"> HipBirdsmouth Urlot corrected, top projection valley rafters fixed </version>
///<version   value="1.5" date="01sep17" author="thorsten.huck@hsbcad.com"> Valley Rafter revised, pitch display added </version>
///<version   value="1.4" date="24aug17" author="thorsten.huck@hsbcad.com"> Birdsmouth and Reveresed Birdsmouth added </version>
///<version   value="1.3" date="19apr17" author="thorsten.huck@hsbcad.com"> more types added </version>
///<version   value="1.2" date="18apr17" author="thorsten.huck@hsbcad.com"> regular birdsmouth added, bugfixes Urlot, plump Obholz added </version>
///<version   value="1.1" date="20mar17" author="thorsten.huck@hsbcad.com"> first beta version for hip and valley birdsmouthes </version>
///<version   value="1.0" date="14mar17" author="thorsten.huck@hsbcad.com"> initial  </version>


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

	String sStereoDrpName = sStereo + +  T("|Urlot|")+sSpace;sSpace=sSpace+" ";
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
	
	String sOffsetDrcName = T("|Offset Dimline|");
	PropDouble dOffsetDrc(nDoubleIndex++,U(50), sOffsetDrcName);
	dOffsetDrc.setDescription(T("|Specifies the minimal offset of the aligned dimension chain|"));
	dOffsetDrc.setCategory(category);

// Angles and Bevels
	category = T("|Angular|");
	String sStereoAngleName = sStereo + T("|Angles|")  + sSpace;sSpace=sSpace+" ";
	PropString sStereoAngle(nStringIndex++,"*", sStereoAngleName);
	sStereoAngle.setDescription(sDescStereo + sStereoAngleName + " " + sDescStereo2 );
	sStereoAngle.setCategory(category);	

	String sStereoAngleChainName =sStereo +  T("|Chain|")  + sSpace;sSpace=sSpace+" ";
	PropString sStereoAngleChain(nStringIndex++,"*", sStereoAngleChainName);
	sStereoAngleChain.setDescription(sDescStereo + sStereoAngleChainName + " " + sDescStereo2 );
	sStereoAngleChain.setCategory(category);	

	String sOffsetAngleName = T("|Offset Dimline|")+" ";
	PropDouble dOffsetAngle(nDoubleIndex++,U(50), sOffsetAngleName);
	dOffsetAngle.setDescription(T("|Specifies the minimal offset of the angular dimension|"));
	dOffsetAngle.setCategory(category);
	
// AGuide lines
	category = T("|Guide Lines|");
	String sStereoGuideLineName =sStereo.trimRight()+ sSpace;sSpace=sSpace+" ";
	PropString sStereoGuideLine(nStringIndex++,"*", sStereoGuideLineName);
	sStereoGuideLine.setDescription(sDescStereo + sStereoGuideLineName + " " + sDescStereo2 );
	sStereoGuideLine.setCategory(category);		

//	TODO: the line type is now created as dashed pline as it seemed to be impossible to set the sclae factor of the linetype
//	String sGuideLineTypeName =T("|Linetype|");
//	PropString sGuideLineType(nStringIndex++,_LineTypes, sGuideLineTypeName);
//	sGuideLineType.setDescription(T("|Specifies the linetype of potential guide lines|"));
//	sGuideLineType.setCategory(category);		

	String sGuideLineScaleName = T("|Scale Factor|")+" ";
	PropDouble dGuideLineScale(nDoubleIndex++,U(1), sGuideLineScaleName);
	dGuideLineScale.setDescription(T("|The value specifies the length of each dashed segment, 0 = Continuous.|"));
	dGuideLineScale.setCategory(category);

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
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetOrigin.set(_Map.getString(sKey).atof()); if(bDebug)reportMessage("\n" + sOffsetOriginName+": " + dOffsetOrigin);	 nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoExtreme.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoExtremeName+": " + sStereoExtreme);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrp.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoDrpName+": " + sStereoDrp);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoLeft.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoLeftName+": " + sStereoLeft);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoRight.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoRightName+": " + sStereoRight);	nInd++;}				
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrc.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoDrcName+": " + sStereoDrc);	 nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetDrc.set(_Map.getString(sKey).atof()); if(bDebug)reportMessage("\n" + sOffsetDrcName+": " + dOffsetDrc);	 nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngle.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoAngleName+": " + sStereoAngle);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngleChain.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoAngleChainName+": " + sStereoAngleChain);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetAngle.set(_Map.getString(sKey).atof()); if(bDebug)reportMessage("\n" + sOffsetAngleName+": " + dOffsetAngle);	 nInd++;}		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoGuideLine.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sStereoGuideLineName+": " + sStereoGuideLine);	nInd++;}			
		//sKey = nInd;	if (_Map.hasString(sKey)){sGuideLineType.set(_Map.getString(sKey)); if(bDebug)reportMessage("\n" + sGuideLineTypeName+": " + sStereoAngleChain);	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){dGuideLineScale.set(_Map.getString(sKey).atof()); if(bDebug)reportMessage("\n" + sGuideLineScaleName+": " + dGuideLineScale);	 nInd++;}		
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
		_Map.setString(nInd++,dOffsetDrc);
		_Map.setString(nInd++,sStereoAngle);
		_Map.setString(nInd++,sStereoAngleChain);
		_Map.setString(nInd++,dOffsetAngle);	
		_Map.setString(nInd++,sStereoGuideLine);
		//_Map.setString(nInd++,sGuideLineType);
		_Map.setString(nInd++,dGuideLineScale);	
		
		
		return;
	}// END IF bOnMapIO_______________________________________________________

// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");

// the multipage entity
	Entity entCollector;
	
// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

// get the defining entity
	Entity entDef;
	GenBeam gbDef;

	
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

// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 
	AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(allTools);	
	AnalysedDoubleCut doublecuts[] = AnalysedDoubleCut().filterToolsOfToolType(allTools);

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


	AnalysedBeamCut beamcuts[] = AnalysedBeamCut().filterToolsOfToolType(allTools);	


// the coordSys vectors of the defining entity, may be realigned and overwritten in dependency of the main view
	CoordSys csDef = gbDef.coordSys();
	Vector3d vecX = csDef.vecX();
	Vector3d vecY = csDef.vecY();
	Vector3d vecZ = csDef.vecZ();
	Vector3d vecXR = vecX;
	if (vecXR.dotProduct(_ZW) < 0)vecXR *= -1;
	Point3d ptCen = gbDef.ptCenSolid();
	double dX = gbDef.solidLength();
	double dY = gbDef.solidWidth();
	double dZ = gbDef.solidHeight();
	
	Body bdDef = gbDef.envelopeBody(false, true);//bdDef.vis(2);
	Quader qdrDef(ptCen, vecX, vecY,vecZ,dX,dY,dZ,0,0,0);		//qdrDef.vis(4);
	LineSeg segQdr(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));	//segQdr.vis(7);
	Point3d ptsExtremes[] = {segQdr.ptStart(), segQdr.ptEnd()};


// deprecated by NG 01.09.2017
// recalculate extreme points by extended defining body
//	int bExtendHull;
//	String sSubTypes[] ={_kACSimpleAngled, _kACSimpleAngled, _kACSimpleBeveled,_kACCompound };
//	for (int i = 0; i < cuts.length(); i++)
//	{
//		if (sSubTypes.find(cuts[i].toolSubType())>-1)
//		{
//			PLine pl(vecX);
//			pl.createRectangle(LineSeg(ptCen - .5 * (vecY * dY + vecZ * dZ), ptCen + .5 * (vecY * dY + vecZ * dZ)), vecY, vecZ);
//			//pl.vis(3);
//			Vector3d vecNormal = cuts[i].normal();
//			Vector3d vecDir = vecX;
//			if (vecDir.dotProduct(vecNormal)<0)
//				vecDir*=-1;
//			vecDir.vis(cuts[i].ptOrg(), 4);
//			Body bd(pl, vecDir * dX, 1);
//			bd.addTool(Cut(cuts[i].ptOrg(), vecNormal), 0);
//			Point3d pts[] = bd.extremeVertices(-vecDir);
//			if (pts.length()>0)
//				ptsExtremes.append(pts[0]);
//			bd.vis(5);
//			bExtendHull = true;
//		}	
//	}
//	if (bExtendHull)
//	{
//		ptsExtremes = Line(ptCen, vecX).orderPoints(ptsExtremes);
//		if (ptsExtremes.length()>2)
//		{
//			ptsExtremes.swap(1, ptsExtremes.length() - 1);
//			ptsExtremes.setLength(2);
//		}
//		dX = abs(vecX.dotProduct(ptsExtremes[0] - ptsExtremes[1]));
//		Point3d ptCenQ = ptCen;
//		Point3d ptMid; ptMid.setToAverage(ptsExtremes);
//		ptCenQ.transformBy(vecX * vecX.dotProduct(ptMid-ptCen));
//		qdrDef = Quader(ptCenQ, vecX, vecY,vecZ,dX,dY,dZ,0,0,0);
//		segQdr=LineSeg(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));
//		Point3d _ptsExtremes[] = {segQdr.ptStart(), segQdr.ptEnd()};
//		ptsExtremes = _ptsExtremes;
//		qdrDef.vis(6);
//	}
//
	
	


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
				Display dp(40);
				dp.textHeight(U(30));
				AnalysedBeamCut t = (AnalysedBeamCut)tool;
				
				//dp.color()
				if (t.bIsValid())
				{
					if (t.toolSubType()==_kABCValleyBirdsmouth) dp.color(1);
					else if (t.toolSubType()==_kABC5AxisBirdsmouth) dp.color(4);
					else if (t.toolSubType()==_kABCBirdsmouth) dp.color(6);
				
					//t.vecSide().vis(t.ptOrg(), 2);
					//t.coordSys().vis(81);
					dp.draw(i+":"+tool.toolSubType(),t.ptOrg(),_XW,_YW,0,0,_kDevice);
					continue;
				}
				dp.textHeight(U(10));
				AnalysedCut c = (AnalysedCut)tool;
				if (c.bIsValid())
				{
					dp.color(3);
					c.normal().vis(c.ptOrg(), 3);
					//c.coordSys().vis(2);
					dp.draw(i+":"+tool.toolSubType(),c.ptOrg(),_XW,_YW,0,0,_kDevice);
					continue;
				}
				AnalysedDoubleCut d = (AnalysedDoubleCut)tool;
				if (d.bIsValid())
				{ 	
					dp.color(222);
					d.vecSide().vis(d.ptOrg(), 222);
					dp.draw(i+":"+tool.toolSubType(),d.ptOrg(),_XW,_YW,0,0,_kDevice);
					continue;
				}
			}
		}
		reportMessage("\n");	
	}		


// declare a potential hip or valley
	AnalysedCut acHips[0];
	AnalysedDoubleCut adcValley;
	Point3d ptsHipValleyRef[0];
	
// get a potential hip or valley and enrich bdDef with all cuts and doublecuts
	for (int i=0;i<cuts.length();i++) 
	{
		AnalysedCut c=cuts[i];	
		bdDef.addTool(Cut(c.ptOrg(), c.normal()),0); 
		if ( c.toolSubType()== _kACHip)
			acHips.append(c);
	}
	for (int i=0;i<doublecuts.length();i++) 
	{
		AnalysedDoubleCut d=doublecuts[i];
		bdDef.addTool(DoubleCut(d.ptOrg(),d.vecN1(),d.ptOrg(),d.vecN2()));
		if (d.toolSubType()==_kADCValley)
		{
			adcValley = d;
			ptsHipValleyRef.append(d.bodyPointsAlongLine());
		}
	}	
	//bdDef.vis(2);
	Point3d ptsDef[]=bdDef.allVertices();


	int bHipIsValid;
	Line lnHip;
	if (acHips.length()>1)
	{ 
		Plane pn1(acHips[0].ptOrg(), acHips[0].normal());
		Plane pn2(acHips[1].ptOrg(), acHips[1].normal());
		
		bHipIsValid = pn1.hasIntersection(pn2);
		if (bHipIsValid)
		{
			lnHip= pn1.intersect(pn2);
			lnHip.vis(6);
			ptsHipValleyRef = lnHip.filterClosePoints(ptsDef, dEps);
		}
	}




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
			vecXViews.append(qdrDef.vecD(cs.vecX()));//cs.vecX());////
			vecYViews.append(qdrDef.vecD(cs.vecY()));//cs.vecY());//
			vecZViews.append(cs.vecZ());

			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());
		}
	}
	//vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);


// loop views
	for (int v=0; v<vecXViews.length(); v++) 
	{	

	// the view	
		Vector3d vecXView = vecXViews[v];vecXView .normalize();
		Vector3d vecYView = vecYViews[v];vecYView .normalize();
		Vector3d vecZView = vecZViews[v];vecZView .normalize();	

		if(bDebug)reportMessage("\n"+ scriptName() + " Starting view " + v + vecZView);
		

	// get outline
		Plane pnZ(ptCen ,vecZView);
	
	// get the contour
		PlaneProfile ppContour,ppDimOutline;
		if (vecZView.isParallelTo(vecZ) && gbDef.bIsKindOf(Sip()))
		{
			ppContour = PlaneProfile(((Sip)gbDef).plEnvelope());
			ppDimOutline=bdDef.shadowProfile(pnZ);
		}	
		else if (vecZView.isParallelTo(vecZ) && gbDef.bIsKindOf(Sheet()))
		{ 
			ppContour = PlaneProfile(((Sheet)gbDef).plEnvelope());
			ppDimOutline=bdDef.shadowProfile(pnZ);
		}	
		else
		{
			ppContour=bdDef.shadowProfile(pnZ);	
			ppDimOutline = ppContour;
		}
	
	// get the contour, and add all openings
		PLine plRings[] =ppContour.allRings();;
		int bIsOp[] = ppContour.ringIsOpening();		
		PLine plContour;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plContour.area()<plRings[r].area())
				plContour= plRings[r];	
		
	// get offseted outline
		PLine plOutline;
		ppDimOutline.shrink(-abs(dOffsetOrigin));
		if (dOffsetOrigin<0)
			plOutline.createRectangle(ppDimOutline.extentInDir(vecXView), vecXView, vecYView);
		else
		{
			plRings=ppDimOutline.allRings();;
			bIsOp = ppDimOutline.ringIsOpening();
			for (int r=0; r<plRings.length(); r++) 
				if (!bIsOp[r] && plOutline.area()<plRings[r].area())
					plOutline = plRings[r];		
		}
		//plOutline.vis(v);
		
		
	// add extremes
		if (sStereoExtreme.length()>0)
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
					dr.setStereotype(sStereoExtreme);//
					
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
		
		
		
		
		
	// declare a map to collect created request
		Map mapXRequests; //(only used in front view)
		Map mapYRequests; //(only used in top view)
		Point3d ptsWRL[0],ptsWRR[0];// collection of waageriss points left and right (only used in front view)

		
		
	// loop #beamcuts
		for (int i=0;i<beamcuts.length();i++) 
		{ 
			String sCompareKey;
			AnalysedBeamCut beamcut=beamcuts[i];
			CoordSys cs = beamcut.coordSys();cs.vis(2);
			Point3d ptOrg = cs.ptOrg();
			Quader qdr = beamcut.quader();// qdr.vis(i);
			String sToolSubType = beamcut.toolSubType();
			Point3d ptsQIP[] = beamcut.genBeamQuaderIntersectPoints();
			Vector3d vecSide = beamcut.vecSide();
			//for (int p=0;p<ptsQIP.length();p++) 	ptsQIP[p].vis(p); 
			Body bd(qdr.ptOrg(),cs.vecX(),cs.vecY(),cs.vecZ(), qdr.dD(cs.vecX()),qdr.dD(cs.vecY()),qdr.dD(cs.vecZ()),0,0,0);
			Body bdCompound = bd;
			//bd.vis(222);


		// collect free directions
			Vector3d vecs[] = {cs.vecX(), cs.vecY()};
			if (sToolSubType!=_kABCHipBirdsmouth || sToolSubType!=_kABCValleyBirdsmouth)
			{
				vecs.append(cs.vecZ());
				vecs.append(-cs.vecZ());
			}
			Vector3d vecsFree[0];
			for (int j=0;j<vecs.length();j++) 
			{ 
				if (beamcut.bIsFreeD(vecs[j]))	
					vecsFree.append(vecs[j]);
				if (beamcut.bIsFreeD(-vecs[j]))	
					vecsFree.append(-vecs[j]);	 
			}

		// _kABCHipBirdsmouth
		// _kABCValleyBirdsmouth
			if((sToolSubType==_kABCHipBirdsmouth || sToolSubType==_kABCValleyBirdsmouth) &&!vecX.isParallelTo(vecZView))
			{
				int bIsHip = sToolSubType==_kABCHipBirdsmouth;
				Point3d ptsRef[0];
				ptsRef.append(ptsHipValleyRef); // append potential valley ref points

			// get inverse vecZ - when aligned in roof this should match _ZW
				Vector3d vecZW = _ZW;
				if (vecX.isPerpendicularTo(_XW) || vecX.isPerpendicularTo(_ZW))
					vecZW=-cs.vecZ();


				int nNumFree = vecsFree.length();
				if (nNumFree<1)continue;

			// get horizontal projected vecX of gbDef aligned with projected ZW
				Vector3d _vecX = vecZW.dotProduct(vecX)<0?-vecX:vecX;
				if (_vecX.isParallelTo(vecXView))_vecX=vecXView;
				
				Vector3d vecXN=_vecX.crossProduct(vecZW).crossProduct(-vecZW);
				vecXN.normalize();
				vecXN.vis(cs.ptOrg(),1);
				Vector3d vecYN = vecXN.crossProduct(-vecZW);
				double dYN = gbDef.dD(vecYN);
				double dZN = gbDef.dD(vecZW);
				//vecZW.vis(cs.ptOrg(),150);
				//vecsFree[0].vis(cs.ptOrg(),11);	

			// find potential other birdsmouth of same type to identify ursenkel
				Point3d ptsToolIntersects[0];
				int bIsCompound;
				Body bdCommon;
				
			// collect points of a potential intersection body of two beamcuts
				for (int j=0;j<beamcuts.length();j++)
				{
					if (j==i)continue;
					AnalysedBeamCut _beamcut=beamcuts[j];
					CoordSys _cs = _beamcut.coordSys();
					Quader _qdr = _beamcut.quader();//_qdr.vis(j);
					Body _bd(_qdr.ptOrg(),_cs.vecX(),_cs.vecY(),_cs.vecZ(), _qdr.dD(_cs.vecX()),_qdr.dD(_cs.vecY()),_qdr.dD(_cs.vecZ()),0,0,0);
					Body bdTest = _bd;
					int bOk = bdTest.intersectWith(bd);bdTest.vis(222);
					
					if (bOk)
					{
						bdCompound.addPart(_bd);
						ptsToolIntersects.append(_bd.allVertices());
					}
					if (ptsToolIntersects.length()>0)
					{
						bIsCompound=true;	
						bdCommon = bdTest;
						break;
					}		
				}
				//bdCompound.vis(2);
				
			// get relevant face vec				
				Vector3d vecFace = gbDef.vecD(vecYN);
				if (vecFace.dotProduct(ptOrg-ptCen)<0) vecFace*=-1;
				vecFace.vis(ptOrg,i);
				Plane pnFace(ptCen+vecFace*.5*gbDef.dD(vecFace), vecFace);
				
			// distinguish view 
				int bTopView = cs.vecZ().isParallelTo(vecZView);
				int bFrontView = vecZView.isParallelTo(vecFace);

			// get projection top face plane
				Vector3d _vecZ = qdrDef.vecD(vecZW);
				Point3d ptTop=bIsHip && ptsHipValleyRef.length()>0?ptsHipValleyRef[0]:ptCen+_vecZ*.5*qdrDef.dD(vecZW);
				Plane pnTop(ptTop, _vecZ);//pnTop.vis(2);
				Line lnX(ptCen,_vecX);
				Line _lnX(ptCen,-_vecX);
	
			// upper plane of the beamcut and all of its points
				Plane pnRef(ptOrg+vecZW*.5*qdr.dD(vecZW), vecZW);//pnRef.vis(3);
				ptsQIP=pnRef.filterClosePoints(ptsQIP,dEps);
				//for (int p=0;p<ptsQIP.length();p++) 	ptsQIP[p].vis(p);
	

			// get urlot plane
			// get plane through valley/hip line or center if none of those are found
				Plane pnUr(ptsHipValleyRef.length()>0?ptsHipValleyRef[0]:ptCen, gbDef.vecD(vecsFree[0]));			
				Point3d ptUr;
				Point3d ptsOrgUr[0],ptsUr[0], ptsTemp[0];
				
			// for non compound HipBirdsmouth get urlot
				if (bIsHip && !bIsCompound)
				{ 
					Point3d pts[] = Line(ptCen,vecXR).orderPoints(ptsQIP);
					if (pts.length()>0)
					{
						ptUr = pts[0];
						ptsOrgUr.append(ptUr);
						pnUr=Plane(ptUr, gbDef.vecD(vecsFree[0]));	
					}
				}
			// valley compound
				else if (!bIsHip && bIsCompound)
				{ 
					Point3d pts[]=pnRef.filterClosePoints(bdCommon.allVertices(),dEps);
					pts= Line(ptCen,vecXR).orderPoints(pts);
					for (int p=0;p<pts.length();p++) 	pts[p].vis(p);
					if (pts.length()>0)
					{
						ptUr = pts[0];
						ptsOrgUr.append(ptUr);
						pnUr=Plane(ptUr, gbDef.vecD(vecsFree[0]));	
					}
				}				
				//pnUr.vis(2);
				else
				{ 
				// get Urlot point(s)
					
					
					ptsOrgUr =Line(ptOrg,vecXN).orderPoints(bIsCompound?ptsToolIntersects:ptsQIP);	
					ptsTemp=ptsOrgUr;
					//for (int p=0;p<ptsOrgUr.length();p++) 	ptsOrgUr[p].vis(p);
					
				// remove any point closed to an edge or completly out of the body of the defining entity
					for (int p=ptsOrgUr.length()-1; p>=0 ; p--) 
						if (abs(vecFace.dotProduct(ptCen-ptsOrgUr[p]))>(.5*dYN-dEps) ||
							abs(_vecZ.dotProduct(ptCen-ptsOrgUr[p]))>(.5*dZN-dEps) )	// case hip4 requires -dEps
							ptsOrgUr.removeAt(p); 
					for (int p=0;p<ptsOrgUr.length();p++) 	ptsOrgUr[p].vis(p);
	
					
				// project to upper ref plane of tool
					ptsOrgUr = Line(ptOrg,vecXN).orderPoints(pnRef.projectPoints(ptsOrgUr));	
					
					
				// for Gratschleifkerve or similar there will be only points on the faces. Take the lowest and find intersection with pnUr
					if (ptsOrgUr.length()<1 || nNumFree==2)
					{
						Vector3d vec = vecsFree[0];
	//				// use the free direction which is most aligned with vecX	
	//					for (int j=0;j<vecsFree.length();j++) 
	//					{ 
	//						//vecsFree[j].vis(ptsTemp[0],j);
	//						double d1 = bd.lengthInDirection(vec);
	//						double d2 = bd.lengthInDirection(vecsFree[j]);
	//						if (d2>d1)
	//							vec= vecsFree[j];
	//						 
	//					}
						
						
						
						
					// case valley 6	
						if (ptsOrgUr.length()<1)
						{
							ptsTemp=lnX.orderPoints(ptsQIP);	// V1.1: ptsTemp
							vec.vis(ptsTemp[0],6);
						}
					// case valley 5			
						else
						{
							ptsTemp=_lnX.orderPoints(ptsTemp);	// V1.1: ptsTemp	
							ptsTemp.setLength(1);
							ptsTemp[0] =ptsOrgUr[0];
							if (nNumFree==2)
								vec=vecsFree[1];
							else 
								vec = vec.crossProduct(vecZW);
						}
	
						
					// get intersection in XZ plane
						if(ptsTemp.length()>0)
						{
							Point3d pt;
							int bOk = Line(ptsTemp[0], vec).hasIntersection(pnUr, pt);
							if (bOk)
							{
								vec.vis(pt,4);
								ptsOrgUr.append(pt);
							}
								
						}	
					}					
					
				}




				if (ptsOrgUr.length()<1) continue;
				for (int p=0;p<ptsOrgUr.length();p++) 	ptsOrgUr[p].vis(p);

			// collect extreme points on upper face if no valley DC was found
				if (ptsRef.length()<1)
					ptsRef =lnX.projectPoints(pnTop.filterClosePoints(ptsDef,dEps));
				ptsRef =lnX.orderPoints(ptsRef);				
				//for (int p=0;p<ptsRef.length();p++) 	ptsRef[p].vis(3); 


			// get intersection points with reference XZ plane
				for (int p=0;p<ptsOrgUr.length();p++)
				{
					Point3d pt;
					int bOk = Line(ptsOrgUr[p], vecsFree[0]).hasIntersection(pnUr, pt);
					if (bOk)
					{
						ptsUr.append(pt);
						pt.vis(p);
					}
										
				}
					
			// get side based stereotype
			// left right stereotype collection	
				String sStereosLR[] = {sStereoLeft,sStereoRight};				
				int bIsLeft = vecFace.crossProduct(vecZW).dotProduct(vecXN)>0;
				if (!bIsLeft)sStereosLR.swap(0,1);
				
				//String sStereotype = bIsLeft?sStereoLeft:sStereoRight;

			// add X-Dim and multiview lines
				if (bFrontView)
				{
					Vector3d vecDir = _vecX;
					Vector3d vecPerp = vecDir.crossProduct(-vecZView);				
					ptsUr=lnX.orderPoints(ptsUr);
					
				// loop all urlot points
					for (int u=0;u<ptsUr.length();u++)
					{
					// project to hip/valley line
						Point3d _ptUr=ptsUr[u];
						int bOk = Line(_ptUr,vecZW).hasIntersection(pnTop,_ptUr);
						if (bOk)
						{
						// add Multiview Lines
							DimRequestMultiViewLine drMvl(sParentKey, _ptUr);
							drMvl.addFromView(vecZView, true);
							drMvl.addToView(vecZView.crossProduct(vecXN), true);//drMvl.vis(2);
							addDimRequest(drMvl);
								
						// add plumb obholz
							if(sStereoDrc!="")
							{
								DimRequestLinear drL2(sParentKey, ptsUr[u], _ptUr, vecXN);
								drL2.setStereotype(sStereoDrc);//sStereosLR[0]
								drL2.setMinimumOffsetFromDimLine(dOffsetDrc);
								drL2.addAllowedView(vecZView, true);
								drL2.vis(12);
								addDimRequest(drL2);
							}
								
							// add dimRequests in X
							Point3d ptsDim[0];
							String sTxts[0];
							
						// add waageriß if not already appended
							Point3d ptWR;
							bOk = Line(ptsUr[u],cs.vecZ().crossProduct(vecZView)).hasIntersection(pnTop,ptWR);
							
						// check if not already added
							Point3d ptsWR[0];ptsWR = bIsLeft?ptsWRL:ptsWRR;
							for (int p=0;p<ptsWR.length();p++) 
								if (abs(_vecX.dotProduct(ptsWR[p]-ptWR))<dEps)
								{
									bOk=false;
									break;
								}
							
							if (bOk)
							{ 
								Point3d pt=ptsUr[u];
							// collect waagerisspoints to avoid duplicates	
								if (bIsLeft)
									ptsWRL.append(ptWR);
								else
									ptsWRR.append(ptWR);
								ptsDim.append(ptWR);
								sTxts.append("WR");
								
							// add guide line
								if (sStereoGuideLine.length()>0)
								{
									double d = Vector3d(pt-ptWR).length();
									int n=1;
									if (dGuideLineScale>0)
									{
										n= d/dGuideLineScale;
										n=n%2==0?n+1:n;
									}
									double d2 = d/n;
									PLine pl(pt,pt+vecXN*d2);
									for (int p=0;p<n;p++) 
									{ 
										pl.transformBy(-vecXN*d2);
										if(p%2==1)continue;
										pl.vis(p);	
										DimRequestPLine drpl(sParentKey, pl, -1);
										drpl.setStereotype(sStereoGuideLine);
										drpl.addAllowedView(vecZView, true);
										addDimRequest(drpl);	 
									}
								}// end if sStereoGuideLine		
							}
						
						
						// add urlot
							ptsDim.append(_ptUr); 
							sTxts.append("US"+ (ptsUr.length()>1?((u+1)):""));
						
						// add extreme ref points
							if (ptsRef.length()>1)
							{
								ptsDim.append(ptsRef[0]); 
								sTxts.append("");							
								ptsDim.append(ptsRef[ptsRef.length()-1]); 
								sTxts.append("");
							}	

						// order points and texts
							for (int p=0; p<ptsDim.length();p++)
								for (int q=0; q<ptsDim.length()-1;q++)
								{
									double d1 = _vecX.dotProduct(ptCen-ptsDim[q]);
									double d2 = _vecX.dotProduct(ptCen-ptsDim[q+1]);
									if (d1<d2)
									{
										ptsDim.swap(q,q+1);
										sTxts.swap(q,q+1);
									}
								}


						// compare with any previously added list of dimpoints and continue if coincidence is found
							for (int p = 0; p < ptsDim.length();p++)
								sCompareKey+=_vecX.dotProduct(ptCen-ptsDim[p])+sTxts[p];
							bOk=true;
							for (int j=0;j<mapXRequests.length();j++)
							{
								String _sCompareKey = mapXRequests.getString(j);
								if (_sCompareKey==sCompareKey)
								{ 
									bOk=false;
									break;
								}
							}

						
						// add x-dim requests and collect compare string
							if (!bOk ||ptsDim.length()<3)continue;

							for (int p = 0; p < ptsDim.length();p++)
							{
								Point3d pt = ptsDim[p];
								Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
								ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
								if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
								
								DimRequestPoint dr2(sParentKey , pt, vecDir, vecPerp);//					
								dr2.setStereotype(sStereoDrp);//sStereosLR[0]
								if (p==0)	dr2.setIsChainDimReferencePoint(true);		
								dr2.setNodeTextCumm((sTxts[p].length()>0?sTxts[p]+" ":"")+"<>");
								dr2.addAllowedView(vecZView, true);
								addDimRequest(dr2);dr2.vis(v+1);
								
							
							}// next p	
						}
					}					
				}// END FRONT VIEW
				
			// TOP VIEW 
				if (bTopView)
				{
				// get contact slice on -vecZW
					PlaneProfile ppCompound = bdCompound.getSlice(Plane(ptCen-gbDef.vecD(vecZW)*.5*dZN, gbDef.vecD(vecZW)));
					ppCompound.intersectWith(ppContour);
					Point3d ptCompound = ppCompound.extentInDir(_vecX).ptMid();
					ppCompound.vis(2);
				
					// get the compound contour
					plRings =ppCompound.allRings();;
					bIsOp = ppCompound.ringIsOpening();		
					PLine plCompound;
					for (int r=0; r<plRings.length(); r++) 
						if (!bIsOp[r] && plCompound.area()<plRings[r].area())
							plCompound= plRings[r];	
				
				// get face points on main side
					Point3d ptsFaceA[]=pnFace.filterClosePoints(ptsQIP,dEps);	
					ptsFaceA =Line(ptOrg,vecXN).orderPoints(ptsFaceA);		
					//for (int p=0;p<ptsFaceA.length();p++) ptsFaceA[p].vis(i); 
			
				// for some cases ( valley 5,6) collect also points on opposite face
					Point3d ptsFaceB[0];
					if (!bIsCompound)
					{
						Plane _pnFace(ptCen-vecFace*.5*gbDef.dD(vecFace), -vecFace);
						ptsFaceB=_pnFace.filterClosePoints(ptsQIP,dEps);
						ptsFaceB=Line(ptOrg,vecXN).orderPoints(ptsFaceB);
						for (int p=0;p<ptsFaceB.length();p++) ptsFaceB[p].vis(171); 
					}
			
				// loop all urlot points
					for (int u=0;u<ptsUr.length();u++)
					{
						Vector3d vecDir = vecYView;
						Vector3d vecPerp = vecDir.crossProduct(-vecZView);
						Point3d ptUr = ptsUr[u];
						
						Point3d ptsDim[0];
						ptsDim.append(ptsUr[u]);
						ptsDim.append(ptsExtremes);
						//Line ln(ptUr-_vecX*dOffsetDrc,vecDir);
						Line ln(ptsUr[u],vecDir);
						ptsDim=ln.projectPoints(ln.orderPoints(ptsDim));
					
					
					// check perp verstichmaß has been added to this location
						int bOk=true;
						for (int j=0;j<mapYRequests.length();j++)
						{
							ptCompound.vis(3);
							mapYRequests.getPoint3d(j).vis(6);
							if (abs(_vecX.dotProduct(ptUr-mapYRequests.getPoint3d(j)))<dEps)
								bOk=false;								
						}
						
					// do not add for multiple urlot locations
						if (u>0)bOk=false;	//v1.2
			
					
					// add Verstichmaß in vecY
						if (ptsDim.length()>2 && sStereoDrc.length()>0 && bOk)
						{
							DimRequestChain drC1(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);
							for (int p=0;p<ptsDim.length();p++)
							{
								Point3d pt = ptsDim[p];
								Point3d ptNext[] = plCompound.intersectPoints(Plane(pt,vecDir));
								ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
								if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
								ptsDim[p]=pt;

								if (p==0 || ptsDim.length()<3)
									drC1.addNode(ptsDim[p],"<>" ," ");
								else
									drC1.addNode(ptsDim[p],"<>" ,"<>");
							}
							
							drC1.setStereotype(sStereoDrc);
							drC1.setMinimumOffsetFromDimLine(dOffsetDrc);
							drC1.setDeltaOnTop(true);
							drC1.addAllowedView(vecZView, true);
							//drC1.vis(i);
							addDimRequest(drC1);
							
							mapYRequests.appendPoint3d("ptUr", ptUr);
						}
						
					// loop if second side required
						Point3d ptsFace[0];
						ptsFace =ptsFaceA;
						for (int k=0;k<2;k++) 
						{ 
							if (ptsFace.length()>0)
							{ 
								vecPerp = k==0?vecFace:-vecFace;
								vecDir = vecPerp.crossProduct(-vecZView);
								
								Point3d ptsDim[0];
								ptsDim.append(ptUr);ptUr.vis(211);
								ptsDim.append(ptsFace[0]);ptsFace[0].vis(k+211);
								
								for (int p = 0; p < ptsDim.length();p++)
								{
									Point3d pt = ptsDim[p];
									Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
									ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
									if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
									ptsDim[p]=pt;
								}
								
								// add Verstichmaß in vecX
								if (ptsDim.length()>1)
								{
									DimRequestLinear drl1(sParentKey, ptsDim[0], ptsDim[1], vecPerp);
									drl1.setStereotype(sStereosLR[k]);
									drl1.setMinimumOffsetFromDimLine(dOffsetDrc*(u+1));
									drl1.addAllowedView(vecZView, true);
									drl1.vis(k);
									addDimRequest(drl1);
								}	
							}							
							ptsFace =ptsFaceB; 
							if (ptsFace.length()<1)break;
						}
					}// next u of ptsUr
				}	//	

				if (sCompareKey.length()>0)
					mapXRequests.appendString(i,sCompareKey);

			}// END IF _kABCHipBirdsmouth or _kABCValleyBirdsmouth	
			else if ((sToolSubType==_kABCBirdsmouth || sToolSubType==_kABCReversedBirdsmouth) && 
				sStereoLeft!="" && vecSide.isPerpendicularTo(vecZView) && !vecX.isParallelTo(vecZView))
			{
			// add dim to front view
				vecSide.vis(ptOrg,v);
				
				Vector3d vecDir = vecXView;
				Line lnX(ptCen,vecDir);
				Vector3d vecPerp = vecDir.crossProduct(-vecZView);

			// get relevant face vec				
				Vector3d vecFace = gbDef.vecD(vecYView);vecFace.vis(ptOrg,i);
				Plane pnFace(ptCen+vecFace*.5*gbDef.dD(vecFace), vecFace);

			// collect and project all tool points to a plane
				Point3d pts[]= pnZ.projectPoints(ptsQIP);
			
			// get the Ur point
				Point3d ptUr;
				if (sToolSubType==_kABCBirdsmouth)
				{
					pts =Line(ptCen, vecSide).orderPoints(pts);
					if (pts.length()>0)	ptUr = pts[0];
					else {continue;}
				}
				else if (sToolSubType==_kABCReversedBirdsmouth)
				{
					pts =Line(ptCen, vecSide).orderPoints(pts);
					if (pts.length()>1)	ptUr = pts[1];
					else {continue;}
				}
				else
				{ 
					reportMessage("\n" + scriptName() + " " + T("|not implemented|"));
					continue;
				}
				ptUr.vis(4);	
			
			// collect extreme tool points in dim direction
				pts =Line(ptCen,vecDir).orderPoints(pts);
				if (pts.length()>1)
				{
					pts.swap(1, pts.length() - 1);
					pts.setLength(2);	pts[0].vis(1);pts[1].vis(2);	
				}
				
			// project to upper face
				Point3d ptsDim[0];
				for (int i=0;i<pts.length();i++) 
				{ 
					Point3d pt = pts[i]; 
					Vector3d vecProj = ptUr - pt;
					vecProj.normalize();
					
					vecProj.vis(pt, 2);
					
					Line(ptUr, vecProj).hasIntersection(pnFace, pt);
					pt.vis(5);
					ptsDim.append(pt);
					
				// add guide line
					if (sStereoGuideLine.length()>0)
					{
						Vector3d vecXN = pt-ptUr ;
						vecXN.normalize();
						double d = Vector3d(pt-ptUr).length();
						int n=1;
						if (dGuideLineScale>0)
						{
							n= d/dGuideLineScale;
							n=n%2==0?n+1:n;
						}
						double d2 = d/n;
						PLine pl(pt,pt+vecXN*d2);
						for (int p=0;p<n;p++) 
						{ 
							pl.transformBy(-vecXN*d2);
							if(p%2==1)continue;
							pl.vis(p);	
							DimRequestPLine drpl(sParentKey, pl, -1);
							drpl.setStereotype(sStereoGuideLine);
							drpl.addAllowedView(vecZView, true);
							addDimRequest(drpl);	 
						}
					}// end if sStereoGuideLine		
					
					
					
					
					
					
					
					
				}
				ptsDim.append(ptsExtremes);
				ptsDim=lnX.orderPoints(ptsDim);
				
				String sTxts[ptsDim.length()];
				
			// add X-Dim	
				for (int p = 0; p < ptsDim.length();p++)
				{
					Point3d pt = ptsDim[p];//pt.vis(2);
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
					ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
					
					DimRequestPoint dr3(sParentKey , pt, vecDir, vecPerp);//					
					dr3.setStereotype(sStereoLeft);//
					if (p==0)	dr3.setIsChainDimReferencePoint(true);		
					dr3.setNodeTextCumm((sTxts[p].length()>0?sTxts[p]+" ":"")+"<>");
					dr3.addAllowedView(vecZView, true);
					addDimRequest(dr3);dr3.vis(v+1);
				}// next p	


			// perpendicular obholz
				vecDir = vecPerp;
				vecPerp = -vecX;
				Point3d ptsX[]=Line(ptOrg,vecX).orderPoints(ptsQIP);
				Point3d ptRef=ptOrg;
				if (ptsX.length()>0)
					ptRef.transformBy(ptsX[0]-ptRef);				
				
				ptsDim.setLength(0);
				ptsDim.append(ptUr);//pts[pts.length()-1]);
				{ 
					Point3d _pts[] = Line(ptOrg,-vecFace).orderPoints(ptsExtremes);
					if (_pts.length()>0)
						ptsDim.append(_pts[0]);		
				}
				
				Line lnDir(ptRef, vecDir);
				ptsDim=lnDir.orderPoints(lnDir.projectPoints(ptsDim));
								

				if (ptsDim.length()>1 && sStereoDrc.length()>0)
				{
					DimRequestChain drc2(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);
					for (int p=0;p<ptsDim.length();p++)
					{
						Point3d pt = ptsDim[p];
//						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
//						ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
//						if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
						ptsDim[p]=pt;

						if (p==0 || ptsDim.length()<3)
							drc2.addNode(ptsDim[p],"<>" ," ");
						else
							drc2.addNode(ptsDim[p],"<>" ,"<>");
					}
					
					drc2.setStereotype(sStereoDrc);
					//drc2.setMinimumOffsetFromDimLine(dOffsetDrc);
					drc2.setDeltaOnTop(true);
					drc2.addAllowedView(vecZView, true);
					drc2.vis(i);
					addDimRequest(drc2);
					
					//mapYRequests.appendPoint3d("ptCompound", ptCompound);
				}				

				
				
			}// END IF _kABCBirdsmouth
			
					
		// #X-DIM
			int nXDim=-1;
			String sXDimTypesX[] = {_kABCSeatCut,_kABCDiagonalSeatCut,_kABCSimpleHousing,_kABCOpenSeatCut,_kABCOpenDiagonalSeatCut,
				_kABCHousing,_kABCClosedBirdsmouth};
			String sXDimTypesZ[] = {_kABCHousingThroughout,_kABCHouseRotated,_kABCHouseTilted,_kABCLapJoint,_kABCSimpleHousing};
			if(qdrDef.vecD(cs.vecX()).isParallelTo(vecZView))
				nXDim=sXDimTypesX.find(sToolSubType);
			else if(qdrDef.vecD(cs.vecZ()).isParallelTo(vecZView))
			{
				nXDim=sXDimTypesZ.find(sToolSubType);
				if (nXDim>-1)nXDim+=sXDimTypesX.length();
			}
			if (nXDim==9 && beamcut.bIsFreeD(cs.vecY()) || beamcut.bIsFreeD(-cs.vecY()))
				nXDim=-1;				
			
			if (nXDim>-1)
			{
			// filter points on relevant side
				Vector3d vecRef = beamcut.bIsFreeD(vecZView)?vecZView:-vecZView;
				Plane pnRef(ptCen+vecRef*.5*gbDef.dD(vecRef), vecRef);pnRef.vis(3);
				Point3d pts[]=pnRef.filterClosePoints(ptsQIP,dEps);
				//for (int p=0;p<pts.length();p++) 	pts[p].vis(p);
				
				Vector3d vecDir = vecXView;
				Vector3d vecPerp = vecDir.crossProduct(-vecZView);
				if (beamcut.bIsFreeD(-vecPerp))
					vecPerp*=-1;
				Vector3d vecProj = qdr.vecD(vecPerp);
				
				Line ln(ptCen,vecDir);
			
			// order by main dim dir
				if (nXDim==7)//  _kABCHousingThroughout
					pts=Line(ptCen,qdr.vecD(vecDir)).orderPoints(pts);				
				else
					pts=ln.orderPoints(pts);
					
				Point3d ptLoc=ptOrg;	
				if (bDebug){Display dp(v);dp.draw("nX="+nXDim,ptLoc+(v+1)*(_XW+_YW)*U(100),_XW,_YW,0,1.5,_kDeviceX);}
				
				Point3d ptsDim[0];
				if (pts.length()>1)
				{
					ptsDim.append(pts[0]);
					ptsDim.append(pts[pts.length()-1]);
					ptsDim.append(ptsExtremes);
				}
				ptsDim=ln.orderPoints(ptsDim);
				
			// add X-Dim	
				for (int p = 0; p < ptsDim.length();p++)
				{
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
					ptNext = Line(pt,-vecProj).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
					
					DimRequestPoint drX(sParentKey , pt, vecDir, vecPerp);//					
					drX.setStereotype(sStereoDrp);//
					if (p==0)	drX.setIsChainDimReferencePoint(true);		
					//drX.setNodeTextCumm((sTxts[p].length()>0?sTxts[p]+" ":"")+"<>");
					drX.addAllowedView(vecZView, true);
					addDimRequest(drX);drX.vis(v+1);
				}// next p					
			}//END if (nXDim)
		
		
		
		// #Y-DIM
			int nYDim=-1;
			String sYDimTypes[] = {_kABCSeatCut,_kABCDiagonalSeatCut,_kABCSimpleHousing,_kABCOpenSeatCut,_kABCOpenDiagonalSeatCut,
				_kABCClosedBirdsmouth,_kABCJapaneseHipCut,_kABCHousingThroughout,_kABCHouseRotated,_kABCHouseTilted,
				_kABCLapJoint,_kABCRabbet,_kABCDado};
			if(qdrDef.vecD(cs.vecX()).isParallelTo(vecZView))
				nYDim=sYDimTypes.find(sToolSubType);
			else if(qdrDef.vecD(cs.vecZ()).isParallelTo(vecZView))
				nYDim=sYDimTypes.find(sToolSubType);
			if (nYDim==9 && beamcut.bIsFreeD(cs.vecY()) || beamcut.bIsFreeD(-cs.vecY()))
				nYDim=-1;
				
				
				
			if (nYDim>-1)
			{
			// filter points on relevant side
				Vector3d vecRef = beamcut.bIsFreeD(vecZView)?vecZView:-vecZView;
				Plane pnRef(ptCen+vecRef*.5*gbDef.dD(vecRef), vecRef);pnRef.vis(3);
				Point3d pts[]=pnRef.filterClosePoints(ptsQIP,dEps);
				//for (int p=0;p<pts.length();p++) 	pts[p].vis(p);
				
				Vector3d vecDir = vecYView;
				if (nYDim==5 || nYDim==6 || nYDim==7)
					vecDir=qdr.vecD(vecDir);				
				Vector3d vecPerp = vecDir.crossProduct(-vecZView);
			
			// perp direction of end tools
				int bEndTool;
				if ((nYDim==1 || nYDim==2 || nYDim==3 || nYDim==4 ||  nYDim==6 || nYDim==11|| nYDim==12) && (beamcut.bIsFreeD(vecXView)|| beamcut.bIsFreeD(-vecXView)))
				{
					vecPerp=beamcut.bIsFreeD(vecXView)?vecXView:-vecXView;
					bEndTool=true;
				}
				//Vector3d vecProj = qdr.vecD(vecPerp);

			// get dimline location
				Point3d ptLoc=ptOrg;
				pts=Line(ptLoc, -vecPerp).orderPoints(pts);
				if (pts.length()>0)
					ptLoc=pts[0];
				if (bDebug){Display dp(bEndTool?5:v);dp.draw("nY="+nYDim,ptLoc+(v+1)*(_XW+_YW)*U(100),_XW,_YW,0,-1.5,_kDeviceX);}
					
			// order by main dim dir
				Line ln(ptLoc,vecDir);
				pts=ln.orderPoints(ln.projectPoints(pts));	
				
				
				Point3d ptsDim[0];
				if (pts.length()>1)
				{
					ptsDim.append(pts[0]);
					ptsDim.append(pts[pts.length()-1]);
					if (bEndTool || nYDim==5 || (nYDim>=7 && nYDim<=9) || nYDim==11|| nYDim==12 || nYDim==13)// rotated types or dado or japaneseHip
					{
						ptsDim.append(plContour.intersectPoints(Plane(pts[0], vecPerp)));
					}

					pts=Line(ptsDim[0], -vecPerp).orderPoints(pts);
				}
				ptsDim=ln.orderPoints(ln.projectPoints(ptsDim), dEps);
				
				
			// add Y-Dim
				int bAdd=sStereoDrc.length()>0 && ptsDim.length()>1;
			// DimRequestPoint
				if (bEndTool && sStereoDrp!="" && ptsDim.length()>2)
				{
					for (int p = 0; p < ptsDim.length();p++)
					{
						Point3d pt = ptsDim[p];
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
						ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
						
						DimRequestPoint drY(sParentKey , pt, vecDir, vecPerp);//					
						drY.setStereotype(sStereoDrp);//
						if (p==0)	drY.setIsChainDimReferencePoint(true);		
						//drY.setNodeTextCumm((sTxts[p].length()>0?sTxts[p]+" ":"")+"<>");
						drY.addAllowedView(vecZView, true);
						addDimRequest(drY);drY.vis(v+1);
					}// next p
					bAdd=false;
				}
		
			// DimRequestChain	
				if (bAdd)
				{
					double d = abs(vecDir.dotProduct(ptsDim[0]-ptsDim[ptsDim.length()-1]));
					bAdd = abs(d-gbDef.dD(vecDir))>dEps || ptsDim.length()>2;
				}
				if (bAdd)
				{
					DimRequestChain drcY(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);
					for (int p=0;p<ptsDim.length();p++)
					{
						Point3d pt = ptsDim[p];
//						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
//						ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
//						if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
						ptsDim[p]=pt;

						if (p==0 || ptsDim.length()<3)
							drcY.addNode(ptsDim[p],"<>" ," ");
						else
							drcY.addNode(ptsDim[p],"<>" ,"<>");
					}
					
					drcY.setStereotype(sStereoDrc);
					drcY.setMinimumOffsetFromDimLine(0);
					drcY.setDeltaOnTop(true);
					drcY.addAllowedView(vecZView, true);
					drcY.vis(i);
					addDimRequest(drcY);
				}		
			}//END if (bYDim)			
		}// next i beamcut 
	}// next v

	
// display pitch
	if (vecZViews.length()>0 && !vecX.isParallelTo(_ZW) && !vecX.isPerpendicularTo(_ZW))
	{ 
		double dScale = U(300);
		
	// build coordSys
		Vector3d vecX1 = vecX.crossProduct(_ZW).crossProduct(-_ZW);
		vecX1.normalize();
		Vector3d vecX2 = vecX;

		Vector3d vecZView = vecX1.crossProduct(vecX2);
		vecZView.normalize();
		
		Vector3d vecXView= vecX1;
		for (int i=0;i<vecXViews.length();i++) 
		{ 
			if (vecZView.isParallelTo(vecZViews[i]))
			{
				vecZView = vecZViews[i]; 
				vecXView = vecXViews[i]; 	 
			}
		}
		
		if (vecX1.dotProduct(vecXView)<0)
		{ 
			vecX1 *= -1;
			vecX2 *= -1;
		}		
		
		Vector3d vecYView = vecZView.crossProduct(vecXView);
		vecXView.vis(ptCen,1);	
		vecX1.vis(ptCen,2);
		vecYView.vis(ptCen,3);
		vecZView.vis(ptCen,150);
		Vector3d vecZ1 = vecX2.crossProduct(-vecZView);
		
		Point3d ptCenter=ptCen, ptXLine1, ptXLine2, ptOnArc;
		
		Plane pnBot(ptCen-vecYView*(.5*gbDef.dD(vecZ1)+dScale), vecZ);
		int bOk = Line(ptCen, vecZ).hasIntersection(pnBot,ptCenter);
		ptCenter.vis(4);
			
		ptXLine1 = ptCenter + vecX1 * dEps;
		ptXLine2 = ptCenter + vecX2 * dEps;

		Vector3d vecArc = (vecX1 + vecX2); vecArc.normalize();
		ptOnArc = ptCenter + vecArc * dScale;
		
		DimRequestAngular dra(sParentKey, ptCenter, ptXLine1,ptXLine2, ptOnArc); 
		dra.setStereotype(sStereoAngle);
		dra.addAllowedView(vecZView, true);
		addDimRequest(dra);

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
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
76:W]&T<Z7YC-,)&D`!`7`&*U:*`/_]ET
`






#End