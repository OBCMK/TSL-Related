#Version 8
#BeginDescription
version   value="2.1" date="24Jul2018" author="thorsten.huck@hsbcad.com"
new property to set a minimal required radius for radial dimensions
map based stereotype definition added 
consumes additional tsl based radial dimension requests, i.e. hsbCLT-RebateEdge

bugfix invalid angular dimensions
contour angles added for sheets, optional settings file supports bodyMode


Consumes AnalysedCuts, Sip edges and sip or sheet contours. Creates angular, text, chain and aligned dimension requests
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary>
/// Consumes AnalysedCuts, Sip edges and sip or sheet contours. Creates angular, text, chain and aligned dimension requests.
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

/// <remark Lang=en>
/// Body Mode config sample, to be placed as <scriptName>.xml file in <company>\tsl\settings
/// START SAMPLE
///	<Hsb_Map>
///	<remarks>
///	This file is used to override the standard body which is used
///	to collect dimension points.
///	The parameter BodyMode may take the following values
///		0 = envelopeBody including cuts (default)
///		1 = real body
///		2 = envelope body
///		3 = envelope body including cuts and extrusion profiles
///		4 = envelope body including extrusion profiles
///	The parameters are automatically stored in the dictionary of the drawing.
///	This enables sharing drawings without the current company folder being present.
///	</remarks>
///	<int nm="BodyMode" vl="1"/>
///	<unit ut="L" uv="millimeter"/>
///	<unit ut="A" uv="radian"/>
///	</Hsb_Map>
/// END SAMPLE
/// </remark>



/// History
///<version   value="2.1" date="24Jul2018" author="thorsten.huck@hsbcad.com"> new property to set a minimal required radius for radial dimensions, map based stereotype definition added </version>
///<version   value="2.0" date="24Jul2018" author="thorsten.huck@hsbcad.com"> consumes additional tsl based radial dimension requests, i.e. hsbCLT-RebateEdge </version>
///<version   value="1.9" date="17Oct17" author="thorsten.huck@hsbcad.com"> bugfix combination of multiple arc segments </version>
///<version   value="1.8" date="04Oct17" author="thorsten.huck@hsbcad.com"> bugfix invalid angular dimensions </version>
///<version   value="1.7" date="26Sep17" author="thorsten.huck@hsbcad.com"> contour angles added for sheets, optional settings file supports bodyMode </version>
///<version   value="1.6" date="03may17" author="thorsten.huck@hsbcad.com"> bugfix angle dimension on beveled edges with rabbets </version>
///<version   value="1.5" date="05apr17" author="thorsten.huck@hsbcad.com"> transparent fill on debug removed due to backward compatibility </version>
///<version   value="1.4" date="04apr17" author="thorsten.huck@hsbcad.com"> edge removal on arcs </version>
///<version   value="1.3" date="04apr17" author="thorsten.huck@hsbcad.com"> bugfix stereotype aligned angles, introducing internal hardcoded priorities to privilege linear requests of angles </version>
///<version   value="1.2" date="02mar17" author="thorsten.huck@hsbcad.com"> bugfix extreme dimension with negative bevels  </version>
///<version   value="1.1" date="01mar17" author="thorsten.huck@hsbcad.com"> arcs added, chain request enhanced  </version>
///<version   value="1.0" date="28feb17" author="thorsten.huck@hsbcad.com"> initial  </version>



// constants //region
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));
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
	//endregion

// SETTINGS //region
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sFilename = scriptName();
	Map mapSetting;

// find settings file
	String sFolders[]=getFoldersInFolder(sPath); 
	int bPathFound;
	if (_bOnInsert)
		bPathFound= sFolders.find(sFolder)>-1?true:makeFolder(sPath+"\\"+sFolder);	
	String sFullPath = sPath+"\\"+sFolder+"\\"+sFilename+".xml";
	String sFile=findFile(sFullPath); 

// read a potential mapObject
	MapObject mo(sDictionary ,sFilename);
	if (mo.bIsValid())
		mapSetting=mo.map();
	// create a mapObject to make the settings persistent	
	else if (!mo.bIsValid() && sFile.length()>0)
	{
		mapSetting.readFromXmlFile(sFile);
		if (mapSetting.length()<1)
		{ 
			reportMessage("\n" + scriptName() + ": " +T("|invalid settings file.|"));
				
		}
		else
			mo.dbCreate(mapSetting);
	}	
	//endregion	
		

	String sDescStereo2 = T("|dimensions, <Empty> = dimension will be suppressed|");
	String sDescStereo =  T("|Defines the stereotype of|");
	String sDRP = T("|Dimension Groups|");
	String sDRC = T("|Aligned Dimension|");
	String sStereo = T("|Stereotype|")+" ";
// set a variable for a set of blank charactres to reuse same namings
	String sSpace1,sSpace2;
	
// Dimrequest Point
	category = sDRP;
	String sStereoExtremeName =sStereo +  T("|Extremes|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoExtreme(nStringIndex++,"*", sStereoExtremeName);
	sStereoExtreme.setDescription(sDescStereo + sStereoExtremeName + " " + sDescStereo2 );
	sStereoExtreme.setCategory(category);

	String sStereoDrpName = sStereo + +  T("|Contour|")+sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoDrp(nStringIndex++,"*", sStereoDrpName);
	sStereoDrp.setDescription(sDescStereo + sStereoDrpName + " " + sDescStereo2 );
	sStereoDrp.setCategory(category);

// Dimrequest Chain
	category = sDRC;
	String sStereoDrcName = sStereo  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoDrc(nStringIndex++,"*", sStereoDrcName);
	sStereoDrc.setDescription(sDescStereo + sStereoDrcName + " " + sDescStereo2 );
	sStereoDrc.setCategory(category);
	
	String sOffsetDrcName = T("|Offset Dimline|");
	PropDouble dOffsetDrc(nStringIndex++,U(50), sOffsetDrcName);
	dOffsetDrc.setDescription(T("|Specifies the minimal offset of the aligned dimension chain|"));
	dOffsetDrc.setCategory(category);

// Angles and Bevels
	category = T("|Angular|");
	String sStereoAngleName = sStereo + T("|Angles|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoAngle(nStringIndex++,"*", sStereoAngleName);
	sStereoAngle.setDescription(sDescStereo + sStereoAngleName + " " + sDescStereo2 );
	sStereoAngle.setCategory(category);	

	String sStereoAngleChainName =sStereo +  T("|Chain|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoAngleChain(nStringIndex++,"*", sStereoAngleChainName);
	sStereoAngleChain.setDescription(sDescStereo + sStereoAngleChainName + " " + sDescStereo2 );
	sStereoAngleChain.setCategory(category);	

	String sOffsetAngleName = T("|Offset Dimline|")+" ";
	PropDouble dOffsetAngle(nStringIndex++,U(50), sOffsetAngleName);
	dOffsetAngle.setDescription(T("|Specifies the minimal offset of the angular dimension|"));
	dOffsetAngle.setCategory(category);

// Arcs
	category = T("|Arc|") + " " + T("|Dimensions|");
	String sStereoArcName = sStereo + T("|Radius|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoArc(nStringIndex++,"*", sStereoArcName);
	sStereoArc.setDescription(sDescStereo + sStereoArcName + " " + sDescStereo2 );
	sStereoArc.setCategory(category);	

	String sStereoArcChainName = sStereo + T("|Chain|")  + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoArcChain(nStringIndex++,"*", sStereoArcChainName);
	sStereoArcChain.setDescription(sDescStereo + sStereoArcChainName + " " + sDescStereo2 );
	sStereoArcChain.setCategory(category);	

// chamfers
	category = T("|Chamfer|");
	
	String sStereoChamferName = sStereo +   + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoChamfer(nStringIndex++,"*", sStereoChamferName);
	sStereoChamfer.setDescription(sDescStereo + sStereoChamferName + " " + sDescStereo2 );
	sStereoChamfer.setCategory(category);	

	String sChamferLengthName = T("|Max. Length|");
	PropDouble dChamferLength(nStringIndex++,U(4), sChamferLengthName);
	dChamferLength.setDescription(T("|Specifies the maximal length (hypotenuse) of a potential chamfer|"));
	dChamferLength.setCategory(category);	

// Arcs
	category = T("|Arc|") + " " + T("|Dimensions|");
	String sMinArcRadiusName=T("|Minimal Radius|");	
	PropDouble dMinArcRadius(nDoubleIndex++, U(0), sMinArcRadiusName);	
	dMinArcRadius.setDescription(T("|Defines the minimal radius of an arc to be considered|"));
	dMinArcRadius.setCategory(category);
	
	
	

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
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoExtreme.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoExtremeName+": " + sStereoExtreme);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrp.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrpName+": " + sStereoDrp);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrc.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoDrcName+": " + sStereoDrc);	 nInd++;}	
		
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetDrc.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sOffsetDrcName+": " + dOffsetDrc);	 nInd++;}	
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngle.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoAngleName+": " + sStereoAngle);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngleChain.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoAngleChainName+": " + sStereoAngleChain);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){dOffsetAngle.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sOffsetAngleName+": " + dOffsetAngle);	 nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoArc.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoArcName+": " + sStereoArc);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoArcChain.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoArcChainName+": " + sStereoArcChain);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoChamfer.set(_Map.getString(sKey)); 
		if(bDebug)reportMessage("\n" + sStereoChamferName+": " + sStereoChamfer);	nInd++;}
		
		sKey = nInd;	if (_Map.hasString(sKey)){dChamferLength.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + sChamferLengthName+": " + dChamferLength);	 nInd++;}	
		
		sKey = nInd;	if (_Map.hasString(sKey)){dMinArcRadius.set(_Map.getString(sKey).atof()); 
		if(bDebug)reportMessage("\n" + dMinArcRadius+": " + dChamferLength);	 nInd++;}	

	}

// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
						
	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		_Map.setString(nInd++,sStereoExtreme);
		_Map.setString(nInd++,sStereoDrp);
		_Map.setString(nInd++,sStereoDrc);		
		_Map.setString(nInd++,dOffsetDrc);
		_Map.setString(nInd++,sStereoAngle);
		_Map.setString(nInd++,sStereoAngleChain);
		_Map.setString(nInd++,dOffsetAngle);	
		_Map.setString(nInd++,sStereoArc);
		_Map.setString(nInd++,sStereoArcChain);
		_Map.setString(nInd++,sStereoChamfer);	
		_Map.setString(nInd++,dChamferLength);
		_Map.setString(nInd++,dMinArcRadius);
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
	
	
// get the defining body
// read settings (if available)
	int nBodyMode = mapSetting.getInt("BodyMode");
	// 1 = realBody
	if (nBodyMode==1)
		bdDef = gbDef.realBody();
	// 2 = envelopeBody
	else if (nBodyMode==2)
		bdDef = gbDef.envelopeBody();	
	// 3 = envelopeBody including cuts and extrProf
	else if (nBodyMode==3)
		bdDef = gbDef.envelopeBody(true,true);			
	// 4 = envelopeBody including extrProf
	else if (nBodyMode==4)
		bdDef = gbDef.envelopeBody(true,false);
	// 0 = default = envelopeBody including cuts
	else
		bdDef = gbDef.envelopeBody(false,true);
	if (bDebug)reportMessage("\n" + scriptName() + " bodyMode set to " + nBodyMode);
	
// collect edges of sip
	SipEdge edges[0];
	Sip sip;
	Sheet sheet;
	PLine plEnvelope;
	if (gbDef.bIsKindOf(Sip()))
	{
		sip = (Sip)gbDef;
		plEnvelope=sip.plEnvelope();
		edges=sip.sipEdges();
	}
	else if (gbDef.bIsKindOf(Sheet()))
	{
		sheet= (Sheet)gbDef;
		plEnvelope=sheet.plEnvelope();
	}
	else
	{
		reportMessage("\nunexpected error, not a sip or sheet");
		return;
	}
	Plane pnRef(plEnvelope.ptStart(), vecZ);
	
	
// declare a quader of the defining entity to achive most aligned directions
	Quader qdrDef(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0);
	
// ensure the defining body does not exceed the quader (envelopeBody does not consider beamcuts like rabbets on beveled edges)
// Sample D-46 version 1.6
	bdDef.intersectWith(Body(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0));
	
	//qdrDef.vis(4);
	LineSeg segQdr(qdrDef.pointAt(-1,-1,-1),qdrDef.pointAt(1,1,1));
	//segQdr.vis(7);
	double dZ = qdrDef.dD(vecZ);
	
// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 	
	AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(allTools);

// report what we have got debug
	if (0 && bDebug)
	{
		reportMessage("\n\n	Tool list: " +allTools.length() + " tool(s).");
		for(int i=0;i<allTools.length();i++)
		{
			AnalysedTool tool=allTools[i];
			reportMessage("\n		" + i + " = " +tool.toolType() + " - " + tool.toolSubType());
			
//			CoordSys cs;
//			Vector3d vecSide;
			if (tool.toolType()=="AnalysedCut")//"AnalysedBeamCut")
			{
				AnalysedCut t = (AnalysedCut)tool;
				t.normal().vis(t.ptOrg(), 1);
				Display dp(1);
				dp.textHeight(U(20));
				dp.draw(tool.toolSubType(),t.ptOrg(),_XW,_YW,0,0,_kDevice);
			}
	
		}
		reportMessage("\n");	
	}

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();		
	
// collect chamfers and remove from cuts
	AnalysedCut chamfers[0];
	double dChamferLengths[0];
	Point3d ptsChamferRefs[0];
	Vector3d vecChamferDirs[0];
	Vector3d vecChamferPerps[0];
	
	if(sStereoChamfer.length()>0 && dChamferLength>0)
	{ 
		for (int i=cuts.length()-1; i>=0 ; i--) 
		{ 
			AnalysedCut cut=cuts[i]; 
			Vector3d vecNormal = cut.normal();
			Point3d ptOrg = cut.ptOrg();
			
			// test 45° angle		
			double dAngle = vecNormal.angleTo(vecZ);
			if (abs(abs(dAngle)-45)>dEps && abs(abs(dAngle)-135)>dEps)
				continue;
			
			// collect body points and get ref point
			Vector3d vecXC = vecNormal.crossProduct(vecZ);
			vecXC.normalize();
			Vector3d vecYC=vecXC.crossProduct(-vecNormal);	
			Point3d pts[] = Line(ptOrg, vecYC).orderPoints(cut.bodyPointsInPlane());
			Point3d ptRef;
			ptRef.setToAverage(pts);
			
			// get chamfer length
			double dHypotenuse;
			if (pts.length()>0)
				dHypotenuse= abs(vecYC.dotProduct(pts[0]-pts[pts.length()-1]));
			
			// adjust ref point
			Vector3d vecN = cut.normal().crossProduct(vecZ).crossProduct(-vecZ);
			vecN.normalize();
			pts = Line(ptOrg,-vecN).orderPoints(pts);
			if (pts.length()>0)
				ptRef.transformBy(vecN*vecN.dotProduct(pts[0]-ptRef));
			
			// append chamfer and remove from cuts list
			if (dHypotenuse<=dChamferLength+dEps)
			{
				chamfers.append(cut);
				dChamferLengths.append(dHypotenuse);
				ptsChamferRefs.append(ptRef);
				vecChamferDirs.append(vecXC);
				vecChamferPerps.append(vecN);
				cuts.removeAt(i);
				//vecNormal.vis(cut.ptOrg(),6);
			}
		}
	}

// group chamfers and add requests
// chamfers always dimensioned by descriptive text in XY view of the defining entity
	for (int i=0;i<chamfers.length(); i++)
	{ 
		if (dChamferLengths[i]<=dEps)continue;
			double dHyps[2];
		AnalysedCut c = chamfers[i]; 
		Vector3d vecN = vecChamferPerps[i];
		Point3d ptRef = ptsChamferRefs[i];
		
		if (c.normal().dotProduct(vecZ)>0)
			dHyps[0]=dChamferLengths[i];
		else
			dHyps[1]=dChamferLengths[i];			
		
		for (int j=i+1;j<chamfers.length(); j++)
		{
			AnalysedCut _c = chamfers[j]; 
			Vector3d _vecN = vecChamferPerps[j];
			Point3d _ptRef = ptsChamferRefs[j];		
			
			if (vecN.isCodirectionalTo(_vecN) && abs(vecN.dotProduct(ptRef-_ptRef))<dEps)
			{
				if (_c.normal().dotProduct(vecZ)>0)
					dHyps[0]=dChamferLengths[j];
				else
					dHyps[1]=dChamferLengths[j];
				dChamferLengths[j]=0;// this skips this chamfer in the i-loop	
				break;
			}
		}
		
		String sTxt = T("|Chamfer|");
		if (dHyps[0]>0)
			sTxt+= " " +dHyps[0];
		if (dHyps[1]>0)
			sTxt+= " (" +dHyps[1] +")";
		
		if (0 && bDebug)
		{
			Display dp(2);
			dp.textHeight(20);
			dp.draw(sTxt,ptRef, vecChamferDirs[i],vecChamferPerps[i],0,0);
		}
		
		// append text requests
		DimRequestText drT1(sParentKey, sTxt, ptRef, vecChamferDirs[i], vecChamferPerps[i]);  
		drT1.setShowLeaderLine(false);
		drT1.setStereotype(sStereoChamfer);
		drT1.addAllowedView(vecZ, true);//bAlsoReverseDirection);		
		//drT1.vis(i);
		addDimRequest(drT1);	
	}

	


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
		if (vecZView.isParallelTo(vecZ) && (sip.bIsValid() || sheet.bIsValid()))
		{
			ppContour = PlaneProfile(plEnvelope);
			ppDimOutline=bdDef.shadowProfile(pnZ);
		}		
		else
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
	Point3d ptsExtremes[] = {segQdr.ptStart(), segQdr.ptEnd()};


// collect arced and straight segments of the envelope
	PLine plArcs[0];
	PLine plExcludedArcs[0];// a list of arcs which are not dimensioned as arcs but considered t stretch straight segments 
	LineSeg segs[0];
	Point3d ptsCenters[0];
	
	Point3d ptsEnvelope[]=plEnvelope.vertexPoints(false);
	for (int p=0;p<ptsEnvelope.length()-1;p++) 
	{
		Point3d pt1=ptsEnvelope[p], pt2 = ptsEnvelope[p+1];
		LineSeg seg(pt1,pt2);
		Point3d ptMid = seg.ptMid();
		
		Vector3d vecXSeg = pt2-pt1;vecXSeg.normalize();
		Vector3d vecYSeg = vecXSeg.crossProduct(csDef.vecZ());
		vecYSeg.vis(ptMid,p);
		
		// test deviation
		int bArc;
		if (Vector3d(plEnvelope.closestPointTo(ptMid)-ptMid).length()>dEps)
		{
			bArc=true;
			double d1 = plEnvelope.getDistAtPoint(pt1);pt1.vis(1);
			
			// pt1 coincides with pt1
			if (d1==plEnvelope.length())
				d1=0;
			double d2 = plEnvelope.getDistAtPoint(pt2);pt2.vis(2);
			
			PLine pl(vecZ);
			pl.addVertex(pt1);
			double dDistAt = (d1+d2)/2;
			
			// circles: the last point coincides with the first	
			if (abs(d2)<dEps && d1>0)// && bAtOpening)
				dDistAt = (plEnvelope.length()+d1)/2;
			
			Point3d ptX =plEnvelope.getPointAtDist(dDistAt);	ptX.vis(2);
			
			// get radius
			Point3d ptMid = (pt1+pt2)/2;
			Vector3d vecXS = pt2-pt1;
			double s = vecXS.length();
			vecXS.normalize();
			
			Vector3d vecYH = ptX-ptMid;
			PLine(ptX, ptMid).vis(5);
			double h = vecYH.length();
			vecYH.normalize();
			
			Vector3d vecYS = vecXS.crossProduct(-vecZ);
			int nDir = vecYS.dotProduct(vecYH)<0?1:-1;
			
			double r = (4*pow(h,2)+pow(s,2))/(8*h);
			double a = 2 * acos(1-h/r);
			double bulge = tan(nDir*a/4);
			pl.addVertex(pt1);
			pl.addVertex(pt2,bulge);

		// ignore arcs below given property value
			if (dMinArcRadius > 0 && r-dMinArcRadius<dEps)
			{
				plExcludedArcs.append(pl);
				continue;
			}

			plArcs.append(pl);
			ptsCenters.append(ptX-vecYH*r);//ptsCenters[ptsCenters.length()-1].vis(3);

//			if (_bOnDebug)
//			{
//				Display dp(40);
//				dp.draw(PlaneProfile(pl),_kDrawFilled);//, 70);
//			}	
		}
		else
			segs.append(seg);
	}// next p
	
//// modify straight segments if on refused arcs
//	for (int j=0;j<plExcludedArcs.length();j++) 
//	{ 
//		PLine pl = plExcludedArcs[j];
//		
//		Point3d pts[] = pl.vertexPoints(true);
//		for (int i=0;i<segs.length();i++) 
//		{ 
//			LineSeg& seg= segs[i];
//			Point3d pt1 = seg.ptStart();
//			Point3d pt2 = seg.ptEnd();
//			Vector3d vecXSeg = pt2 - pt1;
//			vecXSeg.normalize();
//			
//			Vector3d vecDir = vecXSeg;
//			if (pl.isOn(pt1))
//			{
//				vecDir = vecXSeg;
//				
//				reportMessage("\nfound 1 on j " + j);
//			}
//			else if (pl.isOn(pt2))
//			{
//				vecDir = -vecXSeg;
//				reportMessage("\nfound 2 on j " + j);
//			}
//		
//			if (!vecDir.bIsZeroLength())
//			{ 
//				pts = Line(seg.ptMid(), -vecDir).orderPoints(pts);
//				if (pts.length()>0 && vecDir.isCodirectionalTo(vecXSeg))
//					pt2 += vecDir * vecDir.dotProduct(pts[0] - pt2);
//				else if (pts.length()>0 && vecDir.isCodirectionalTo(-vecXSeg))
//					pt1 += vecDir * vecDir.dotProduct(pts[0] - pt1);
//					
//				seg = LineSeg(pt1,pt2);
//				//segs[i] = seg;
//			}
//				 
//		}//next i
//		
//		 
//	}//next j
	
	
	

// add contour angles of sheets in xy view
	if (sheet.bIsValid() && sStereoAngle!="" && segs.length()>1)
	{ 
	// loop all straight segments
		Point3d ptCenters[0];
		for (int i=0;i<segs.length();i++) 
		{ 
			LineSeg seg= segs[i];
			
			LineSeg segs2[0];segs2 = segs;
			segs2.removeAt(i);
			int nCapsules[] = seg.findCapsuleIntersections(segs2, dEps);
			
			for (int j=0;j<nCapsules.length();j++) 
			{ 
				LineSeg seg2 = segs2[nCapsules[j]];
			// get center point
				Point3d ptCenter,ptXLine1,ptXLine2,ptOnArc;
				ptCenter = seg.closestPointTo(seg2);

				Vector3d vecX1 = seg.ptMid() - ptCenter;vecX1.normalize();
				Vector3d vecX2 = seg2.ptMid() - ptCenter;vecX2.normalize();

			// skip 90° angles	
				double dAngle = vecX1.angleTo(vecX2);
				if (abs(abs(dAngle) - 90) < dEps)continue;

			// skip segments which are not touching eachother
				Point3d pts[] ={ seg2.ptStart(), seg2.ptEnd()};
				double d1 = Vector3d(pts[0]-seg.closestPointTo(pts[0])).length();
				double d2 = Vector3d(pts[1]-seg.closestPointTo(pts[1])).length();
				if (d1 > dEps && d2 > dEps)continue;
				

			// skip combinations which are already collected	
				if (ptCenters.find(ptCenter)>-1)
				{	continue;}
				else
					ptCenters.append(ptCenter);

				ptXLine1 = ptCenter+vecX1*dEps;
				ptXLine2 = ptCenter+vecX2*dEps;

				Vector3d vec = vecX1 + vecX2;
				vec.normalize();
				ptOnArc = ptCenter + vec * (dOffsetAngle<=0?U(50):dOffsetAngle);
				//ptCenter.vis(i);ptXLine1.vis(1);ptXLine2.vis(2);ptOnArc.vis(3);
				
				DimRequestAngular dra(sParentKey, ptCenter, ptXLine1, ptXLine2, ptOnArc);
				dra.setStereotype(sStereoAngle);
				dra.addAllowedView(vecZ, true);
				//dra.vis(6);
				addDimRequest(dra);
			}
		}
	}


// combine arcs if of same radius and center point//region
	int nNumArcs = plArcs.length();
	if(plArcs.length()>1)
	for (int i=nNumArcs-1; i>0 ; i--) 
	{ 
		PLine plArc=plArcs[i];
		Point3d ptCen = ptsCenters[i];
		
		int n=i-1;
		//i>0?i-1:nNumArcs-1;
		//if (i == n)continue;
		
		PLine plArc2 = plArcs[n];
		Point3d ptCen2 = ptsCenters[n];

		if(Vector3d(ptCen-ptCen2).length()<dEps)
		{
			PLine plNewArc(plArc.coordSys().vecZ());
			
			Point3d ptA1 = plArc.ptStart();//ptA1.vis(1);
			Point3d ptB1 = plArc.ptEnd();//ptB1.vis(2);

			Point3d ptA2 = plArc2.ptStart();//ptA2.vis(2);
			Point3d ptB2 = plArc2.ptEnd();//ptB2.vis(3);

		// do not combine half circles
			if (nNumArcs==2 && Vector3d(ptA2 - ptB1).length()<dEps && Vector3d(ptA1 - ptB2).length()<dEps)
			{ 
				break;
			}


			int bSkipArc = true;
			if(plArc.isOn(ptB2) && plArc2.isOn(ptA1))
			{
				plNewArc.addVertex(ptB1);
				plNewArc.addVertex(ptA2, ptA1);
			}
			else if(plArc.isOn(ptB1) && plArc2.isOn(ptA1))
			{
				plNewArc.addVertex(ptB2);
				plNewArc.addVertex(ptA2, ptA1);
			}
			else if(plArc.isOn(ptB2) && plArc2.isOn(ptA2))
			{
				plNewArc.addVertex(ptB1);
				plNewArc.addVertex(ptA1, ptA2);
			}	
			else if(plArc.isOn(ptB1) && plArc2.isOn(ptA2))
			{
				plNewArc.addVertex(ptB2);
				plNewArc.addVertex(ptA1, ptA2);
			}	
			else
			{
				bSkipArc = false;
				if(bDebug)plArc2.transformBy(vecZ*U(600));
				plArc2.vis(i);	
				continue;				
			}
			plArc = plNewArc;
			plArcs[n]=plArc;
			plArcs.removeAt(i);
			ptsCenters.removeAt(i);
		}
		if(bDebug)
		{
			plArc.transformBy(vecZ*U(400));
			plArc.vis(i);
			plArc.transformBy(vecZ*U(-400));
		}
				
	}
	nNumArcs = plArcs.length();
	//endregion
	
// consider sip edges//region
	if (sip.bIsValid())
	{ 
	// filter perp edges 
		for (int e=edges.length()-1; e>=0 ; e--) 
		{
			SipEdge edge=edges[e];
			if (edge.vecNormal().isPerpendicularTo(vecZ))
				edges.removeAt(e);
		}
		
	// filter non perp edges and those related to any arc
		for (int a=0;a<plArcs.length();a++) 
		{
			PLine plArc = plArcs[a]; 
			Vector3d vecXArc= plArc.ptEnd()-plArc.ptStart();
			vecXArc.normalize();
			Vector3d vecYArc = vecXArc.crossProduct(csDef.vecZ());
			vecYArc.vis(plArc.ptMid(),31);
			
			SipEdge edgesR[0];
			for (int e=edges.length()-1; e>=0 ; e--) 
			{ 
				SipEdge edge=edges[e]; 
				PLine pl = edge.plEdge();
				
			// any edge not oriented with the arc is to be ignored	
				if (edge.vecNormal().dotProduct(vecYArc)<0)
					continue;
	
			// collect edge points and project to plane	of arc
				Vector3d vecEdge = pl.ptEnd()-pl.ptStart();
				vecEdge.normalize();
				Vector3d vecProj = edge.vecNormal().crossProduct(vecEdge);
				pl.projectPointsToPlane(pnRef,vecProj);
				Point3d pts[]=pl.vertexPoints(true);	
				if (pts.length()<1)continue;
				
			// test against arc	
				double d1 = Vector3d(plArc.closestPointTo(pts[0])-pts[0]).length();
				double d2 = Vector3d(plArc.closestPointTo(pts[pts.length()-1])-pts[pts.length()-1]).length();
				if (d1<dEps && d2<dEps)
				{
					//pl.vis(6);
					edgesR.append(edge);
					edges.removeAt(e);
				}		
			}
			
		// re-append the closest edge to arc mid point
			int nClosest=-1;
			double dMin=U(10e4);
			for (int e=0;e<edgesR.length();e++) 
			{ 
				double d = Vector3d(plArc.ptMid()-edgesR[e].plEdge().ptMid()).length(); 
				if (d<dMin)
				{
					dMin = d;
					nClosest=e;
				}
			}
			for (int e=edgesR.length()-1; e>=0 ; e--) 
			{ 
				if (e==nClosest)
				{
					edges.append(edgesR[e]);
					edgesR[e].plEdge().vis(e);
					break;
				}	
			}
		
		}// next a arc		
	}
	//endregion
	



// collectors of linear and chain requests
	Map mapLinearRequests;	



	int nNumCut = cuts.length();
	int nNumCycle = nNumCut+edges.length();


// add non perp cuts and edges
	for (int i=0;i<nNumCycle;i++) 
	{ 
		Vector3d vecNormal,vecZView;
		Point3d ptOrg, ptsPlane[0];
		PLine plEdge;
		double dBevel;
		// derived from AnalysedCut	
		if (i<nNumCut)
		{
			AnalysedCut cut=cuts[i]; 
			vecNormal = cut.normal();
			ptOrg = cut.ptOrg();
			ptsPlane=cut.bodyPointsInPlane();
			vecZView = vecNormal.crossProduct(vecZ);
			vecZView.normalize();
			dBevel= cut.dBevel();
		}
		// derived from edge	
		else
		{
			SipEdge edge = edges[i-nNumCut];
			vecNormal = edge.vecNormal();
			ptOrg = edge.ptMid();
			vecZView = vecNormal.crossProduct(vecZ);
			vecZView.normalize();
			Vector3d vecYC = vecZView.crossProduct(vecNormal);
	
			PlaneProfile pp = bdDef.extractContactFaceInPlane(Plane(ptOrg, vecNormal), dEps);
			plEdge = edge.plEdge();
			PLine pl(vecNormal);
			LineSeg seg(plEdge.ptStart()-vecYC*U(10e3), plEdge.ptEnd()+vecYC*U(10e3));
			pl.createRectangle(seg, vecZView, vecYC);
			PlaneProfile pp2(pl);
			pp.intersectWith(pp2);
			//pp.vis(3);
			ptsPlane=pp.getGripVertexPoints();	
			dBevel = vecNormal.angleTo(vecZ.dotProduct(vecNormal)>0?vecZ:-vecZ);
		}
		
		Vector3d vecN = vecNormal.crossProduct(vecZ).crossProduct(-vecZ);
		vecN.normalize();
		
		int bIsOrtho = vecZView.isParallelTo(vecX) || vecZView.isParallelTo(vecY);
		
		
		Point3d ptRef;
		ptRef.setToAverage(ptsPlane);
		Point3d pts[] = Line(ptOrg, -vecN).orderPoints(Plane(ptRef, vecZView).projectPoints(ptsPlane));
		if (pts.length()>0)
			ptRef.transformBy(vecN*vecN.dotProduct(pts[0]-ptRef));	
		
		Vector3d vecFace = vecZ.dotProduct(vecNormal)>0?vecZ:-vecZ;
		Point3d ptFace = ptCen+vecFace*.5*dZ;
		vecFace.vis(ptRef,i);				
		
		// get outline
		PLine plOutline;
		for (int v=0;v<plViewOutlines.length();v++) 
		{ 
			if (plViewOutlines[v].coordSys().vecZ().isParallelTo(vecZView))
			{ 
				plOutline = plViewOutlines[v];
				break;
			} 
		}
		plOutline.vis(6);
	// add angular dimension for orthogonal oriented cuts and edges
		if (bIsOrtho && sStereoAngle.length()>0 && pts.length()>1)
		{ 
			Point3d ptCenter = pts[0];//pts[pts.length()-1];
			Point3d ptXLine1 = ptCenter + vecFace*U(5);//vecN*U(5);
			Vector3d vecX2 = pts[pts.length()-1]-ptCenter; //pts[0]-ptCenter; 
			vecX2.normalize();
			Point3d ptXLine2 = pts[pts.length()-1] + vecX2*U(5);//pts[0]
			double dAngOffset = Vector3d(ptXLine2-ptCenter).length()+ dOffsetAngle;
			
			vecX2 +=vecFace;//vecN;
			vecX2.normalize();
			Point3d ptOnArc = ptCenter+ vecX2*dAngOffset;
			ptCenter.vis(2);
			ptOnArc.vis(3);
			
			DimRequestAngular drA1(sParentKey, ptCenter, ptXLine1, ptXLine2, ptOnArc); 
			drA1.setStereotype(sStereoAngle);
			drA1.addAllowedView(vecZView, true);
			//drA1.vis(6);
			addDimRequest(drA1);
		}
	// add non orthogonal dimension
		else if (sStereoAngle.length()>0)
		{
		// text direction 
			Vector3d vecTextDirection = vecN.crossProduct(vecZ);
			Vector3d vecTextOffsetDirection=vecN;
				
		// string builder
			String sTxt;
			sTxt.formatUnit(dBevel,2,1);
			sTxt+="°";
			if (!vecFace.isCodirectionalTo(vecZ))
			{ 
				sTxt="("+sTxt+")";
				vecTextDirection*=-1;
			}
			if (bDebug) sTxt+="T2";
			ptRef.transformBy(vecTextDirection*2*dOffsetAngle);	
		
			//for (int p=0;p<pts.length();p++) pts[p].vis(i); 
		
		// append text requests
			DimRequestText drT2(sParentKey, sTxt, ptRef, vecTextDirection, vecTextOffsetDirection);  
			drT2.setShowLeaderLine(false);
			drT2.setStereotype(sStereoAngle);
			drT2.addAllowedView(vecZ, true);//bAlsoReverseDirection);		
			//drT2.vis(2);
			addDimRequest(drT2);	
			
		// add local chain request
			Point3d ptsDim[0];
			if (pts.length()>1)
			{
				ptsDim.append(pts[0]);pts[0].vis(211);
				ptsDim.append(pts[pts.length()-1]);pts[pts.length()-1].vis(211);
			}
			DimRequestChain drC1(sParentKey, vecN, vecTextDirection, _kDimNone, _kDimNone);				
			for (int p=0;p<ptsDim.length();p++)		{
				if (p==0 || ptsDim.length()<3)
					drC1.addNode(ptsDim[p],"<>"+(bDebug?"C1":"") ," ");	
				else
					drC1.addNode(ptsDim[p],"<>" ,"<>");		
			} 

			drC1.setStereotype(sStereoAngleChain);
			drC1.setMinimumOffsetFromDimLine(0); 
			//drC1.setDeltaOnTop(true);
			drC1.addAllowedView(vecZ, true);//bAlsoReverseDirection);		
			//drC1.vis(i);
			addDimRequest(drC1); // append to shop draw engine collector			
		
		}
		
		
	// add chains for beveled edges
		if (bIsOrtho && sStereoAngleChain.length()>0)
		{ 
			//pts = Plane(ptRef, vecZView).projectPoints(pts);
			Point3d ptsDim[0];
			if (pts.length()>1)
			{
				ptsDim.append(pts[0]);pts[0].vis(221);
				ptsDim.append(pts[pts.length()-1]);pts[pts.length()-1].vis(221);
				ptsDim.append(ptsExtremes);
			}
			if (ptsDim.length()<3)
				continue;

			Vector3d vecDir = vecFace, vecPerp=vecN;
			for (int xy=0;xy<2;xy++)
			{ 
				if (vecDir.isParallelTo(vecX))
					vecDir = vecX;
				else if (vecDir.isParallelTo(vecY))
					vecDir = vecY;
				else if (vecDir.isParallelTo(vecZ))
					vecDir = vecZ;		

			// append this request to map to ensure redundant requests are suppressed
				Map m; 
				m.setInt("Priority",1);
				m.setVector3d("vecDimLineDir",vecDir);
				m.setVector3d("vecPerpDimLineDir",vecPerp);
				m.setVector3d("vecAllowedView",vecZView);
				m.setPoint3dArray("ptsDim",ptsDim);
				m.setString("Stereotype",sStereoAngleChain);
				m.setPLine("plOutline",plOutline);
				mapLinearRequests.appendMap("DimRequest",m);	
				
				vecDir = vecN;
				vecPerp = vecFace;
			}// next xy
		}// end if sStereoAngleChain
	}// next i cut

// set test view for debug
	int nTestView=-1;
	if (bDebug)nTestView=(_ThisInst.color()>-1 && _ThisInst.color()<3?_ThisInst.color():-1);


// declare an array of aligned segments, potentially dimensioned by drc
	LineSeg segsDrc[0];
	int bIsFreeDrc[0];
	
	//PLine plArcs[0];// collector of arcs in XY view
	//double dBulges[0];
	//Point3d ptsCenters[0];
	//int bOrthoArcs[0];
	
// loop views
	for (int v=0; v<vecXViews.length(); v++) 
	{ 
		// max 3 views allowed for dimensions
		if (v>2)continue;//region
			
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
			
		// get contour
		PLine plContour;
		for (int v=0;v<plViewContours.length();v++) 
		{ 
			if (plViewContours[v].coordSys().vecZ().isParallelTo(vecZView))
			{ 
				plContour = plViewContours[v];break;
			} 
		}
		// get outline
		PLine plOutline;
		for (int v=0;v<plViewOutlines.length();v++) 
		{ 
			if (plViewOutlines[v].coordSys().vecZ().isParallelTo(vecZView))
			{ 
				plOutline = plViewOutlines[v];break;
			} 
		}
		
		// add extremes
		if (sStereoExtreme.length()>0)
		{
			Map mapDim;
			mapDim.setInt("Priority",200);
			mapDim.setString("Stereotype", sStereoExtreme);
			mapDim.setVector3d("vecAllowedView", vecZView);
			mapDim.setPLine("plOutline", plOutline);
	
			//LineSeg(ptsExtremes[0],ptsExtremes[1]).vis(3);
			// set X request	
			mapDim.setVector3d("vecDimLineDir", vecXView);
			mapDim.setVector3d("vecPerpDimLineDir", vecYView);
			mapDim.setPoint3dArray("ptsDim", ptsExtremes);
			mapLinearRequests.appendMap("DimRequest",mapDim);
			
			// set Y request
			mapDim.setVector3d("vecDimLineDir", vecYView);
			mapDim.setVector3d("vecPerpDimLineDir", -vecXView);
			mapDim.setPoint3dArray("ptsDim", ptsExtremes);
			mapLinearRequests.appendMap("DimRequest",mapDim);
		}	
		
		// collect contour dimensions
		Point3d ptsContour[]=plContour.vertexPoints(false);
		Point3d ptsDrpXY[0],ptsDrpX_Y[0],ptsDrpY_X[0],ptsDrpYX[0];
		for (int p=0;p<ptsContour.length()-1;p++) 
		{ 
			Point3d ptStart=ptsContour[p], ptEnd = ptsContour[p+1];
			Point3d pts[] = { ptStart,ptEnd};
			Vector3d vecXSeg = ptEnd-ptStart;
			vecXSeg.normalize();
			
			LineSeg seg(ptStart,ptEnd);
			Point3d ptMid = seg.ptMid();

			
			Vector3d vecYSeg = vecXSeg.crossProduct(vecZView);	
			vecYSeg.vis(ptMid,v);


		// test deviation
			int bArc, bOrthoArc;
			PLine plArc(vecZ);
			Point3d ptCenter;
			if (Vector3d(plContour.closestPointTo(ptMid)-ptMid).length()>dEps)
			{
				bArc=true;
				Point3d pt1 = ptStart;
				Point3d pt2 = ptEnd;
				double d1 = plContour.getDistAtPoint(pt1);pt1.vis(1);
			// pt1 coincides with ptStart
				if (d1==plContour.length())
					d1=0;
				double d2 = plContour.getDistAtPoint(pt2);pt2.vis(2);

				plArc.addVertex(pt1);
				double dDistAt = (d1+d2)/2;
				
			// circles: the last point coincides with the first	
				if (d2==0 && d1>0)// && bAtOpening)
					dDistAt = (plContour.length()+d1)/2;
				
				Point3d ptX =plContour.getPointAtDist(dDistAt);	ptX.vis(2);
				
			// get radius
				Point3d ptMid = (pt1+pt2)/2;
				Vector3d vecXS = pt2-pt1;
				double s = vecXS.length();
				vecXS.normalize();
				
				Vector3d vecYH = ptX-ptMid;
				PLine(ptX, ptMid).vis(5);
				double h = vecYH.length();
				vecYH.normalize();
				
				Vector3d vecYS = vecXS.crossProduct(-vecZ);
				int nDir = vecYS.dotProduct(vecYH)<0?1:-1;
				//if (bIsReferenceFace)nDir*=-1;
				
				double r = (4*pow(h,2)+pow(s,2))/(8*h);
				double a = 2 * acos(1-h/r);
				double bulge = tan(nDir*a/4);
				//dBulges.append(bulge);
				plArc.addVertex(pt1);
				plArc.addVertex(pt2,bulge);
				
				ptCenter = ptX-vecYH*r;
//				ptsCenters.append(ptX-vecYH*r);
//				ptsCenters[ptsCenters.length()-1].vis(3);

				bOrthoArc = abs(vecYH.dotProduct(vecXView))<.1*dEps || abs(vecYH.dotProduct(vecYView))<.1*dEps;//vecArcCen.isParallelTo(vecXView) || vecArcCen.isParallelTo(vecYView);
				//bOrthoArcs.append(bOrthoArc); // flag if this arc needs a local chain request
				
			// append zenit/mid of arc	
				if (bOrthoArc)
				{
					double dX = vecXView.dotProduct(vecYSeg);
					if (dX>0)
						ptsDrpY_X.append(ptX);
					else
						ptsDrpYX.append(ptX);				
					
					double dY = vecYView.dotProduct(vecYSeg);
					if (dY>0)
						ptsDrpXY.append(ptX);
					else
						ptsDrpX_Y.append(ptX);					
				}

				if (0 && _bOnDebug)
				{
					Display dp(40);
					dp.draw(PlaneProfile(plArc),_kDrawFilled);					
				}
			}
				
		
//		// modify straight segments if on refused arcs
//			for (int i=0;i<plExcludedArcs.length();i++) 
//			{ 
//				PLine pl = plExcludedArcs[i];
//				if (!pl.coordSys().vecZ().isParallelTo(vecZView))continue; 
//				Point3d ptsX[] = pl.vertexPoints(true);
//
//				Vector3d vecDir = vecXSeg;
//				if (pl.isOn(ptStart))
//				{
//					vecDir = vecXSeg;
//					
//					reportMessage("\nfound p " + p +" as start 1 on i " + i);
//				}
//				else if (pl.isOn(ptEnd))
//				{
//					vecDir = -vecXSeg;
//					reportMessage("\nfound p " + p +" as end 2 on i " + i);
//				}
//			
//				if (!vecDir.bIsZeroLength())
//				{ 
//					ptsX = Line(ptStart, vecDir).orderPoints(ptsX);
//					if (ptsX.length()>0 && vecDir.isCodirectionalTo(vecXSeg))
//						ptEnd += vecDir * vecDir.dotProduct(ptsX[0] - ptEnd);
//					else if (pts.length()>0 && vecDir.isCodirectionalTo(-vecXSeg))
//						ptStart += vecDir * vecDir.dotProduct(ptsX[0] - ptStart);
//				}
//						 
//			}//next i	

			
			// test free direction
			Point3d ptsStart[] = Line(ptStart, -vecYSeg).orderPoints(plContour.intersectPoints(Plane(ptStart+vecXSeg*dEps, vecXSeg)));
			
			int bIsFree=true;
			if (ptsStart.length()>0 && vecYSeg.dotProduct(ptsStart[0]-ptStart)>dEps)
				bIsFree=false;
			else
			{
				Point3d ptsEnd[] = Line(ptStart, -vecYSeg).orderPoints(plContour.intersectPoints(Plane(ptEnd-vecXSeg*dEps, vecXSeg)));
				if (ptsEnd.length()>0 && vecYSeg.dotProduct(ptsEnd[0]-ptStart)>dEps)
					bIsFree=false;	
			}

			//if (bDebug &&!bIsFree){	ptsStart[0].vis(6);	ptsEnd[0].vis(6);}
			
		// append extremes and order by default direction
			Vector3d vecOrder = vecXSeg.isParallelTo(vecXView)?vecXView:(vecXSeg.isParallelTo(vecYView)?vecYView:vecXSeg);		
			if (!bArc || bOrthoArc)
				pts.append(ptsExtremes);
			Line ln(ptMid, vecOrder);
			pts= ln.orderPoints(ln.projectPoints(pts), dEps);

			
			// collect DRP's
			if (vecXSeg.isParallelTo(vecXView) && bIsFree)
			{
				if (vecYSeg.isCodirectionalTo(vecYView))
					ptsDrpXY.append(pts);
				else if (vecYSeg.isCodirectionalTo(-vecYView))
					ptsDrpX_Y.append(pts);		
			}
			else if (vecXSeg.isParallelTo(vecYView) && bIsFree)
			{
				if (vecYSeg.isCodirectionalTo(vecXView))
					ptsDrpY_X.append(pts);
				else if (vecYSeg.isCodirectionalTo(-vecXView))
					ptsDrpYX.append(pts);		
			}
			else if (bArc)
			{
				if (bOrthoArc)
				{
					pts.append(ptCenter);//ptsCenters[ptsCenters.length()-1]);
				}
					
				double dX = vecXView.dotProduct(vecYSeg);
				if (dX>0)
					ptsDrpY_X.append(pts);
				else
					ptsDrpYX.append(pts);				
				
				double dY = vecYView.dotProduct(vecYSeg);
				if (dY>0)
					ptsDrpXY.append(pts);
				else
					ptsDrpX_Y.append(pts);
			}
			// add chain requests
			else if (sStereoDrc.length()>0 && vecZView.isParallelTo(vecZ))
			{
				//seg.vis(6);
				segsDrc.append(seg);
				bIsFreeDrc.append(bIsFree);				
			}	
		}	
		
		// collect straight XY parallel segments of contour
		if (sStereoDrp.length()>0)
		{ 		
			Map mapDim;
			mapDim.setInt("Priority",100);
			mapDim.setString("Stereotype", sStereoDrp);
			mapDim.setVector3d("vecAllowedView", vecZView);
			mapDim.setPLine("plOutline", plOutline);
			
			// set X +Y request	
			mapDim.setVector3d("vecDimLineDir", vecXView);
			mapDim.setVector3d("vecPerpDimLineDir", vecYView);
			mapDim.setPoint3dArray("ptsDim", ptsDrpXY);
			mapLinearRequests.appendMap("DimRequest",mapDim);	
			
			// set X -Y request	
			mapDim.setVector3d("vecDimLineDir", vecXView);
			mapDim.setVector3d("vecPerpDimLineDir", -vecYView);
			mapDim.setPoint3dArray("ptsDim", ptsDrpX_Y);
			mapLinearRequests.appendMap("DimRequest",mapDim);
			
			// set Y -X request	
			mapDim.setVector3d("vecDimLineDir", vecYView);
			mapDim.setVector3d("vecPerpDimLineDir", vecXView);
			mapDim.setPoint3dArray("ptsDim", ptsDrpY_X);
			mapLinearRequests.appendMap("DimRequest",mapDim);			
			
			// set Y X request	
			mapDim.setVector3d("vecDimLineDir", vecYView);
			mapDim.setVector3d("vecPerpDimLineDir", -vecXView);
			mapDim.setPoint3dArray("ptsDim", ptsDrpYX);
			mapLinearRequests.appendMap("DimRequest",mapDim);	
		}		
	}// next v


// add radial dimensions and optional chain requests //region
	for (int i=0;i<plArcs.length();i++) 
	{ 
		PLine plArc= plArcs[i];

		if(sStereoArc.length()>0)	
		{
			DimRequestRadial drR1(sParentKey, ptsCenters[i], plArc.ptMid());
			drR1.setStereotype(sStereoArc);//
			drR1.addAllowedView(vecZ, true);//bAlsoReverseDirection); //vecView
			drR1.vis(i+1); // visualize for debugging 
			addDimRequest(drR1); 			
		}
	
	// get radius vec
		Vector3d vecA = plArc.ptStart()-ptsCenters[i];
		Vector3d vecB = plArc.ptEnd()-ptsCenters[i];
		vecA.normalize();
		vecB.normalize();
		int bOrthoArc = (vecA.isParallelTo(csDef.vecY()) && vecB.isParallelTo(csDef.vecX())) ||
			(vecA.isParallelTo(csDef.vecX()) && vecB.isParallelTo(csDef.vecY()));
		
//		bOrthoArc = (abs(vecA.dotProduct(csDef.vecX()))<.1*dEps || abs(vecB.dotProduct(csDef.vecY()))<.1*dEps) &&
//			(abs(vecA.dotProduct(csDef.vecY()))<.1*dEps || abs(vecB.dotProduct(csDef.vecX()))<.1*dEps);
		
	// add chain if not an orthongonal aligned arc segment
		if (!bOrthoArc && sStereoArcChain.length()>0)
		{ 
			LineSeg segArc(plArc.ptStart(), plArc.ptEnd());
		
		// close the arc

		
//			plArc.addVertex(plArc.ptStart());
//			plArc.close();
			plArc.transformBy(vecZ*U(800));

			plArc.vis(2);
		
		
			PlaneProfile pp(plArc);
			pp.vis(3);
		// get extents of profile
			LineSeg seg = pp.extentInDir(vecX);
			double dX = abs(vecX.dotProduct(seg.ptStart()-seg.ptEnd()));
			double dY = abs(vecY.dotProduct(seg.ptStart()-seg.ptEnd()));
			
			

			if (bDebug)
			{ 
				PLine plA, plB;
				plA.createRectangle(seg, vecX, vecY);plA.vis(1);
				plB.createRectangle(segArc, vecX, vecY);plB.vis(2);
			}

			Vector3d vecDir=segArc.ptMid()-seg.ptMid();
//			if (!vecDir.bIsZeroLength())
//				;
//			else 
			if (abs(dX-dY)<dEps)
			{
				double x = qdrDef.dD(vecX);
				double y = qdrDef.dD(vecY);
				if(x>y)vecDir = vecY;
				else vecDir = vecX;
			}
			else if (dX>dY)
				vecDir = vecY;
			else	
				vecDir = vecX;
		// add chain request
			if (!vecDir.bIsZeroLength())
			{
			segArc.vis(6);
				vecDir.normalize();
				Vector3d vecPerp = vecDir.crossProduct(vecZ);
				Point3d ptsDim[]={seg.ptStart(), seg.ptEnd()};
				ptsDim.append(ptsExtremes);
				Line ln(seg.ptMid(), vecDir);
				ptsDim = ln.projectPoints(ln.orderPoints(ptsDim,dEps));
				DimRequestChain drArcChain(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);				
				for (int p=0;p<ptsDim.length();p++)		{
					if (p==0 || ptsDim.length()<3)
						drArcChain.addNode(ptsDim[p],"<>" ," ");	
					else
						drArcChain.addNode(ptsDim[p],"<>" ,"<>");		
				} 
				
				drArcChain.setStereotype(sStereoArcChain);
				drArcChain.setMinimumOffsetFromDimLine(0); 
				//drChain.setDeltaOnTop(true);
				drArcChain.addAllowedView(vecZ, true);//bAlsoReverseDirection);		
				drArcChain.vis(40);
				addDimRequest(drArcChain); // append to shop draw engine collector	
			}
		
		}
	
	
	}//endregion
	
	
// Add radial requests based on the map content of the entity//region
	{ 
		Entity tents[] = gbDef.eToolsConnected();
		Map mapDimRequestRadial[0];
		for (int i = 0; i < tents.length(); i++)
		{
			TslInst tsl = (TslInst)tents[i];
			if (!tsl.bIsValid()) continue;
			Map mapRequests = tsl.map().getMap("DimRequest[]");
			for (int j=0; j< mapRequests.length(); j++)
				if (mapRequests.hasMap(j) && mapRequests.keyAt(j).makeLower()=="DimRequestRadial".makeLower())
					mapDimRequestRadial.append(mapRequests.getMap(j));
		}
		
		if (bDebug)	reportMessage("\n"+ scriptName() + " has found " + mapDimRequestRadial.length() + " tsl map based radial requests");	


		for (int i=0;i<mapDimRequestRadial.length();i++) 
		{ 
			Map m = mapDimRequestRadial[i];
			Point3d ptCenter = m.getPoint3d("ptCenter");
			Point3d ptChord= m.getPoint3d("ptChord");
			
			Vector3d vecView = vecZ;
			if (m.hasVector3d("AllowedView"))vecView = m.getVector3d("AllowedView");
			
			int bAlsoReverseDirection = true;
			if (m.hasInt("AlsoReverseDirection"))bAlsoReverseDirection = m.getInt("AlsoReverseDirection");

			String sThisStereotype = sStereoArc;
			if (m.hasString("Stereotype"))sThisStereotype = m.getString("Stereotype");

			if (sThisStereotype.length()>0)
			{ 
				DimRequestRadial drR1(sParentKey, ptCenter, ptChord);
				drR1.setStereotype(sThisStereotype);//
				drR1.addAllowedView(vecView, bAlsoReverseDirection);//bAlsoReverseDirection); //vecView
				drR1.vis(i+1); // visualize for debugging 
				addDimRequest(drR1); 				
			}
	 
		}//next i
	}
//End Add radial requests based on the map content of the entity//endregion	
	




// post process aligned segments 
	if (sStereoDrc.length()>0 && segsDrc.length()>0)
	{ 
		Vector3d vecZView = vecZ;
		// get contour
		PLine plContour;
		for (int v=0;v<plViewContours.length();v++) 
			if (plViewContours[v].coordSys().vecZ().isParallelTo(vecZView))
			{ 
				plContour = plViewContours[v];break;
			} 
		PLine plHull;
		plHull.createConvexHull(Plane(ptCen,vecZ),plContour.vertexPoints(true));
		PlaneProfile pp(csDef);
		pp.joinRing(plHull,_kAdd);
		pp.joinRing(plContour,_kSubtract);
		//pp.vis(6);
		
		// group segments by island rings if any
		int nIndices[segsDrc.length()]; // not 0 based! first index = 1
		PLine plRings[] = pp.allRings();
		int bIsOp[] = pp.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
		{ 
			if (!bIsOp[r])
			{
				PlaneProfile ppTest(plRings[r]);
				for (int i=0;i<segsDrc.length();i++) 
				{ 
					LineSeg seg = segsDrc[i]; 
					int bIsFreeD = bIsFreeDrc[i];
					if (bIsFreeD)
						continue;
					Vector3d vecDir = seg.ptEnd()-seg.ptStart();
					vecDir.normalize();
					Vector3d vecPerp = vecDir.crossProduct(vecZ);
					Point3d pt = seg.ptMid()+vecPerp*dEps;
					if (ppTest.pointInProfile(pt)!=_kPointOutsideProfile)
						nIndices[i]=r+1;
				}
			}
		}// next r
		
		// order by index
		for (int i=0;i<segsDrc.length();i++)
			for (int j=0;j<segsDrc.length()-1;j++)
		{
			if (nIndices[j]>nIndices[j+1])
			{
				nIndices.swap(j,j+1);
				segsDrc.swap(j,j+1);
				bIsFreeDrc.swap(j,j+1);
			}
		}
		
		// collect parallel segments of indexed segments
		int nPrevIndex=-1;
		for (int i=0;i<segsDrc.length();i++) 
		{ 
			LineSeg seg = segsDrc[i]; 
			int bIsFreeD = bIsFreeDrc[i];
			int nIndex = nIndices[i]-1;
			Vector3d vecDir = seg.ptEnd()-seg.ptStart();
			vecDir.normalize();
			Vector3d vecPerp = vecDir.crossProduct(vecZ);
			Point3d ptsDim[] = {seg.ptStart(),seg.ptEnd()};
			
		// find any within the same island and parallel
			if (nIndex>-1)
			{ 
				for (int j=i+1;j<segsDrc.length();j++) 
				{ 
					LineSeg _seg = segsDrc[j]; 
					int _bIsFreeD = bIsFreeDrc[j];
					int _nIndex = nIndices[j]-1;
					Vector3d _vecDir = _seg.ptEnd()-_seg.ptStart();
					_vecDir.normalize();
					
					if (_bIsFreeD || _nIndex!=nIndex || !_vecDir.isParallelTo(vecDir))
						continue;
					ptsDim.append(_seg.ptStart());
					ptsDim.append(_seg.ptEnd());
					nIndices[j]=-2; // an index of -2 means do not create request
				}
			}
		
		// create request
			if (nIndex>-2)
			{
				DimRequestChain drC2(sParentKey, vecDir, vecPerp, _kDimNone, _kDimNone);				
				for (int p=0;p<ptsDim.length();p++)		{
					if (p==0 || ptsDim.length()<3)
						drC2.addNode(ptsDim[p],"<>" ," ");	
					else
						drC2.addNode(ptsDim[p],"<>" ,"<>");		
				} 
				
				drC2.setStereotype(sStereoDrc);
				drC2.setMinimumOffsetFromDimLine(dOffsetDrc); 
				//drC2.setDeltaOnTop(true);
				drC2.addAllowedView(vecZ, true);//bAlsoReverseDirection);		
				drC2.vis(i);
				addDimRequest(drC2); // append to shop draw engine collector	
			}
			seg.vis(nIndex);
		}
	}// END IF post process aligned segments 

// collect linear requests priorities
// it seems to be easier to add another loop rather then sorting a map array
	int nPriorities[0];
	for (int i=0;i<mapLinearRequests.length();i++) 
	{
		int n = mapLinearRequests.getMap(i).getInt("Priority");
		if (n==0)n=10e5;
		if (nPriorities.find(n)<0)
			nPriorities.append(n);
	}
	for (int i=0;i<nPriorities.length();i++) 
		for (int j=0;j<nPriorities.length()-1;j++) 
			if (nPriorities[j]>nPriorities[j+1])
				nPriorities.swap(j,j+1); 		 
	

// combine linear requests with same stereotype, vecPerp and allowedView
	String sUniques[0];
	Vector3d vecAllowedViews[0];
	for (int i=0;i<mapLinearRequests.length();i++) 
	{
		// get request
		Map mapRequest = mapLinearRequests.getMap(i);
		Vector3d vecPerp = mapRequest.getVector3d("vecPerpDimLineDir");
		Vector3d vecAllowedView = mapRequest.getVector3d("vecAllowedView");
	// test any parallel and replace
		for (int j=0;j<vecAllowedViews.length();j++) 
		{ 
			if(vecAllowedViews[j].isParallelTo(vecAllowedView))
				vecAllowedView=vecAllowedViews[j]; 		 
		}
		
		
		
		String sStereotype = mapRequest.getString("Stereotype");
		
		String s = sStereotype+"__"+vecPerp+"__"+vecAllowedView;
		if (sUniques.find(s)<0)
		{
			sUniques.append(s);	
			vecAllowedViews.append(vecAllowedView);
		}

			
	}

	Map mapTemps;
	for (int j=0;j<sUniques.length();j++) 
	{
		Map mapTemp;
		Point3d pts[0];
		for (int i=0;i<mapLinearRequests.length();i++)
		{
			// get request
			Map mapRequest = mapLinearRequests.getMap(i);
			Vector3d vecPerp = mapRequest.getVector3d("vecPerpDimLineDir");
			Vector3d vecAllowedView = mapRequest.getVector3d("vecAllowedView");
			String sStereotype = mapRequest.getString("Stereotype");

		// test any parallel and replace
			for (int j=0;j<vecAllowedViews.length();j++) 
			{ 
				if(vecAllowedViews[j].isParallelTo(vecAllowedView))
				{
					vecAllowedView=vecAllowedViews[j]; 
					break;
				}
							 
			}

			String s = sStereotype+"__"+vecPerp+"__"+vecAllowedView;
			if (sUniques[j]!=s)continue;
			
			if (mapTemp.length()<1)
				mapTemp=mapRequest;
			pts.append(mapRequest.getPoint3dArray("ptsDim"));
		}
		
		if (pts.length()>0)
		{
			mapTemp.setPoint3dArray("ptsDim", pts);
			mapTemps.appendMap("Request", mapTemp);	
		}
		

	}
	mapLinearRequests=mapTemps;


// append dim requests, compare with any previous
	for (int k=0;k<nPriorities.length();k++)
	{ 
		for (int i=0;i<mapLinearRequests.length();i++) 
		{ 
		// get request
			Map mapRequest = mapLinearRequests.getMap(i);
			
		// compare with priority	
			int nPriority = mapRequest.getInt("Priority");
			if (nPriority==0)nPriority=10e5;
			if (nPriorities[k]!=nPriority)continue;
			
			Vector3d vecDir = mapRequest.getVector3d("vecDimLineDir");
			Line lnDir(_Pt0,vecDir);
			Vector3d vecPerp = mapRequest.getVector3d("vecPerpDimLineDir");
			Vector3d vecAllowedView = mapRequest.getVector3d("vecAllowedView");
			Point3d ptsDim[]= lnDir.orderPoints(lnDir.projectPoints(mapRequest.getPoint3dArray("ptsDim")));
			String sStereotype = mapRequest.getString("Stereotype");
			PLine plOutline = mapRequest.getPLine("plOutline");
			
		// refuse if any previously added request containing the same dimpoints
			int bOk=true;
			for (int j=0;j<i;j++)
			{
				Map m = mapLinearRequests.getMap(j);
				Vector3d _vecDir = m.getVector3d("vecDimLineDir");
				Vector3d _vecPerp = m.getVector3d("vecPerpDimLineDir");
				Vector3d _vecAllowedView = m.getVector3d("vecAllowedView");
				Point3d _ptsDim[]= lnDir.orderPoints(lnDir.projectPoints(m.getPoint3dArray("ptsDim")));
				String _sStereotype = m.getString("Stereotype");
				
				if (!vecDir.isParallelTo(_vecDir))continue;
				
				if (ptsDim.length()==_ptsDim.length())
				{
					bOk=false;
					for (int p = 0; p < ptsDim.length();p++)
					{ 
						if (abs(vecDir.dotProduct(ptsDim[p]-_ptsDim[p]))>dEps)
						{
							bOk=true;
							break;//breaking p
						}
					}
					if (!bOk)
						break;//breaking j
				}
			}
			if(!bOk)continue;
	
	
			if(bDebug && sStereotype=="Gesamt" || ptsDim.length()<1)continue;
			if(bDebug)reportMessage("\n"+ scriptName() + " accepted " + nPriority + " in view " + vecAllowedView + " with " + sStereotype + " " + ptsDim);
			
			
			for (int p = 0; p < ptsDim.length();p++)
			{
				Point3d pt = ptsDim[p];
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vecDir));
				ptNext = Line(pt,-vecPerp).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
				
				DimRequestPoint dr(sParentKey , pt, vecDir, vecPerp);//					
				dr.setStereotype(sStereotype);//
				
				if (p==0)	
				{
					//if(bDebug)dr.setNodeTextDelta("<>"+"Prio"+nPriority+sStereotype);
					dr.setIsChainDimReferencePoint(true);	
				}
				else			
					dr.setNodeTextCumm("<>");
				dr.addAllowedView(vecAllowedView, true);//bAlsoReverseDirection); //vecView
				dr.vis(i+1); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector
			}// next p			 
		}	
	}// next k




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