#Version 8
#BeginDescription
#Versions
Version 0.3 08.05.2023 HSB-18920 , Author Thorsten Huck
Version 0.2 21.04.2023 ss , Author Thorsten Huck
Version 3.9 28.02.2023 HSB-18008 new command to purge redundant dimlines associated to a multipage , Author Thorsten Huck
Version 3.8 27.02.2023 HSB- 18146 purging improved if multipage invalidates
Version 3.7 16.02.2023 HSB-16730 segmented contours will try to reconstruct into arc segments
Version 3.6 13.02.2023 HSB-17432 supports dimension requests which based on element tsls
Version 3.5 09.02.2023 HSB-17752 compatable with hsbDesign 25
Version 3.4 08.02.2023 HSB-17752 new option to copy a dimline, tool options enhanced
Version 3.3 07.02.2023 HSB-17752 new options to dimension drills


This tsl creates a dimline in dependency of the selected defining entities in modelspace or paperspace































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 3
#KeyWords 
#BeginContents

//region Part #1 Dialogs, Jigs and Insert


//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;

	String tDefault =T("|_Default|");
	String tLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	
//Color and view	
	int bIsDark;{int n = getBackgroundTrueColor();bIsDark = ((rgbR(n) + rgbB(n) + rgbG(n)) / 3 < 127);}
	int grey = bIsDark?rgb(199,200,202):rgb(99,100,102);
	int white = bIsDark?rgb(255,255,255):rgb(0,0,0);	
	
	int lightblue = rgb(204,204,255);
	int blue = rgb(69,84,185);	
	int darkblue = rgb(26,50,137);	
	int yellow = rgb(241,235,31);
	int darkyellow = rgb(254, 204, 102);
	int orange = rgb(242,103,34);
	int red = rgb(205,32,39);
	int purple = rgb(147,39,143);
	int petrol = rgb(16,86,137);
	int green = rgb(19,155,72);	

	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
	Vector3d vecRead = 5*vecYView - vecXView;
	
	String tDefaultEntry = T("<|Default|>"),kJigViewport = "JigViewport",
	tRadial = T("|Radial|"), tDiametric = T("|Diametric|"), kJigSelectArc = "JigSelectArc", 
	kBlockCreationMode = "BlockCreationMode";
	String kArcLengthSymbol = "Ո";


	String kBlockSpaceMode = "isBlockSpaceMode", kJigSelectSegment = "SelectSegmentJig", kDimlineJig = "DimlineJig",
	tExtremePoint =T("|Extreme Points|"), tEnvelopeShape = T("|Envelope Shape|"),tRealShape=T("|Real Shape|"),tBasicShape=T("|Basic Shape|"),
	tPMNone = T("|None|"), tPMFirstPoint = T("|First Point|"), tPMLastPoint = T("|Last Point|"), tPMExtremePoint = T("|Extreme Points|"), tPMClosestPoint = T("|Closest Point|");
	String tDisabled = T("<|Disabled|>");
	String kBaselineOffset= "BaselineOffset", kIsLocal = "IsLocal",kVecSide = "vecSide", kDeltaOnTop = "deltaOnTop",
		kDimInfo = "Hsb_DimensionInfo", kRequests = "DimRequest[]", kAllowedView = "AllowedView",kCoords = "ptCoord[]", kNodes="Node[]";
	
	
	String sListExcludes[] ={ scriptName(), "DimAngular", "hsbCLT-MasterPanelManager", "_hsbReport", "ErectionSequence", 
			"hsbSolid2PanelConversion", "hsbTranslatedText", "hsbEntityTag", "hsb-OpeningHeightDimensionAuto", "hsbBOM", "hsbGrainDirection"};//TODO to be extended		
		
	int nColor = _ThisInst.color();	
//end Constants//endregion

//region Functions #func
	void drawPLine(PLine pl, double offset,  int color, int fillTransparent)
	{ 
		Display dp(color);
		pl.transformBy(pl.coordSys().vecZ() * offset);
		if (fillTransparent>0)
			dp.draw(PlaneProfile(pl), _kDrawFilled, fillTransparent);
		else
			dp.draw(pl);
	}
	void drawPlaneProfile(PlaneProfile pp, double offset,  int color, int fillTransparent)
	{ 
		Display dp(color);
		pp.transformBy(pp.coordSys().vecZ() * offset);
		if (fillTransparent>0)
			dp.draw(pp, _kDrawFilled, fillTransparent);
		else
			dp.draw(pp);
	}

	void drawDim(Point3d ptLoc, Point3d &nodes[], Vector3d vecDir, Vector3d vecPerp,Vector3d vecSide, Map m)
	{ 	
		
		double textHeight =  m.getDouble("textHeight");
		int color = m.getInt("color");
		int nRefPointMode = m.getInt("nRefPointMode");
		String dimStyle= m.getString("dimStyle");
		double scale= m.getDouble("scale");
		if (scale <= 0) scale = 1;
		int chainMode = m.getInt("chainMode");
		int deltaMode = m.getInt("deltaMode");
		int deltaOnTop = m.getInt(kDeltaOnTop);
		
		Display dpDim(-1);
		if (color==-2)
			dpDim.trueColor(darkyellow);
		else
			dpDim.color(color);
		dpDim.dimStyle(dimStyle, scale);
		dpDim.textHeight(textHeight);
		
		DimLine dl(ptLoc, vecDir, vecPerp);
		dl.setUseDisplayTextHeight(textHeight!=0);
	
		Dim dim;
		{ 
			Point3d pts[0]; // declare with empty array to allow overrides
			dim = Dim(dl,  pts, "",  "", deltaMode, chainMode);
		}

		for (int i=0;i<nodes.length();i++) 
			dim.append(nodes[i],"<>",(i==0 && nRefPointMode==1?" ":"<>"));

		dim.setReadDirection(vecRead);	
		dim.setDeltaOnTop(deltaOnTop);	

		dpDim.draw(dim);

	}		
//endregion 

//region JIG
	String kJigSetTool="SetToolJig",kJigSetAlignment="SetAlignment",kJigCopy = "CopyJig";
	
// Viewport
	if (_bOnJig && _kExecuteKey==kJigViewport) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		
	    PlaneProfile pps[0];
	    for (int i=0;i<_Map.length();i++) 
	    	if (_Map.hasPlaneProfile(i))
	    		pps.append(_Map.getPlaneProfile(i));
		if (pps.length()>0)
			ptJig.setZ(pps[0].coordSys().ptOrg().Z());

	    
	    Display dp(-1);
	    dp.trueColor(lightblue, 50);

	    double dMin = U(10e6);
	    int n;
	    for (int i=0;i<pps.length();i++) 
	    { 
	    	double d = (pps[i].closestPointTo(ptJig)-ptJig).length();
	    	if (d<dMin)
	    	{ 
	    		dMin = d;
	    		n = i;
	    	}	    	 
	    }//next i
	    for (int i=0;i<pps.length();i++)
	    { 
	    	dp.trueColor(n==i?darkyellow:lightblue, n==i?0:50);
	    	dp.draw(pps[i], _kDrawFilled);
	    }
	    
	    
	    return;
	}	
	
	else if (_bOnJig && _kExecuteKey ==kJigCopy)
	{
		Point3d ptJig = _Map.getPoint3d("_PtJig");

		Point3d pts[] = _Map.getPoint3dArray("pts");
		pts.append(_PtG);

		Vector3d vecDir = _Map.getVector3d("vecDir");
		Vector3d vecX = _Map.getVector3d("vecX");
		Vector3d vecY = _Map.getVector3d("vecY");
		Vector3d vecZ = _Map.getVector3d("vecZ");
		String sDimStyle= _Map.getString("dimStyle");
		double scale =  _Map.getDouble("Scale");
		double dTextHeight =  _Map.getDouble("textHeight");
		String text= _Map.getString("text");
		int nChainMode = _Map.getInt("chainMode");
		int nDeltaMode = _Map.getInt("deltaMode");
		
		_Map.setInt("color" ,- 2);
		
		Point3d ptRef = ptJig;
		Plane pnZ(ptRef, vecZ);
		Line(ptJig, vecZ).hasIntersection(pnZ, ptRef);
		
		
		Vector3d vecPerp = vecDir.crossProduct(-vecZ);		


		drawDim(ptRef, pts,vecDir, vecPerp, vecPerp, _Map);
//
//
//		Display dp(-1);
//
//		dp.dimStyle(sDimStyle, 1/scale);
//		double textHeight = dTextHeight>0?dTextHeight:dp.textHeightForStyle("O", sDimStyle)*scale;
//		dp.textHeight(textHeight);
//
//
//		DimLine dl(ptRef, vecDir, vecPerp);
//		dl.setUseDisplayTextHeight(true);
//		Dim dim(dl,  pts, "<>",  "<>", nDeltaMode, nChainMode); 
//		dim.setReadDirection(5*vecYView - vecXView);
//		dim.setDeltaOnTop(_Map.getInt(kDeltaOnTop));
//		dp.draw(dim);
		return;

	}	
	
	
//endregion 


//region Part #1 Settings, Properties and OnInsert

//region Settings
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sPathGeneral = _kPathHsbInstall+"\\Content\\General\\TSL\\"+sFolder+"\\";	
	String sFileName ="Dimension";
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
	
//Configurations
	Map mapConfigs = mapSetting.getMap("Configuration[]");
	String sConfigurations[0];
	for (int i=0;i<mapConfigs.length();i++) 
	{ 
		Map m = mapConfigs.getMap(i);
		String name = m.getMapName();
		if (name.length()>0 && sConfigurations.findNoCase(name,-1)<0)
			sConfigurations.append(name);
	}//next i	
	
	
//End Settings//endregion

//region Properties
	String sPainterCollection = "Dimension\\";
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			String s = sAllPainters[i];
			s = s.right(s.length() - sPainterCollection.length());
			if (sPainters.findNoCase(s,-1)<0)
				sPainters.append(s);
		}		 
	}//next i
	int bFullPainterPath = sPainters.length() < 1;
	if (bFullPainterPath)
	{ 
		for (int i=0;i<sAllPainters.length();i++) 
		{ 
			String s = sAllPainters[i];
			if (sPainters.findNoCase(s,-1)<0)
				sPainters.append(s);
		}//next i		
	}
	sPainters.insertAt(0, tDefaultEntry);

category = T("|Dimension|");
	String sPointModeName=T("|Point Mode|");
	String sPointModes[] = {tRealShape,tBasicShape, tExtremePoint, tEnvelopeShape};//
	sPointModes = sPointModes.sorted();
	sPointModes.insertAt(0, tDefaultEntry);
	PropString sPointMode(1, sPointModes, sPointModeName,0);	
	sPointMode.setDescription(T("|Defines the which points of the reference are taken.|"));
	sPointMode.setCategory(category);
	if (sPointModes.findNoCase(sPointMode,-1) < 0){sPointMode.set(sPointModes.first()); setExecutionLoops(2); return;}
	
	int bShapeReal = sPointMode==tRealShape;
	int bShapeEnvelope= sPointMode==tEnvelopeShape || sPointMode==tExtremePoint;
	int bShapeBasic = !bShapeReal && !bShapeEnvelope;

	String sDisplayModeName=T("|Delta/Chain Mode|");
	String sSingleDisplayModes[] = { T("|parallel|"), T("|perpendicular|"), "---"};
	int nSingleDisplayModes[] ={ _kDimPar, _kDimPerp, _kDimNone};
	String sDisplayModes[0];
	int nDeltaModes[0],nPerpModes[0];
	for (int i=0;i<sSingleDisplayModes.length();i++) 
		for (int j=0;j<sSingleDisplayModes.length();j++) 
		{ 
			if (i == 2 && j == 2)continue;
			sDisplayModes.append(sSingleDisplayModes[i] + " / " + sSingleDisplayModes[j]);
			nDeltaModes.append(nSingleDisplayModes[i]);
			nPerpModes.append(nSingleDisplayModes[j]);			
		}
	PropString sDisplayMode(2, sDisplayModes, sDisplayModeName,0);	
	sDisplayMode.setDescription(T("|Defines the DisplayMode|"));
	sDisplayMode.setCategory(category);
	int nDisplayMode = sDisplayModes.find(sDisplayMode, 0);
	int nDeltaMode = nDeltaModes[nDisplayMode];
	int nChainMode = nPerpModes[nDisplayMode];

	String sRefPointModeName=T("|Reference Point Mode|");
	String sRefPointModes[] = { tDefaultEntry, tPMNone, tPMFirstPoint, tPMLastPoint, tPMExtremePoint, tPMClosestPoint};//, T("|First Point (Merged)|"), T("|Last Point (Merged)|"), T("|First + Last (Merged)|")};
	PropString sRefPointMode(4, sRefPointModes, sRefPointModeName,0);	
	sRefPointMode.setDescription(T("|Defines the which points of the reference are taken.|"));
	sRefPointMode.setCategory(category);
	int nRefPointMode = sRefPointModes.find(sRefPointMode);
	if (nRefPointMode < 0){sRefPointMode.set(sRefPointModes.first()); setExecutionLoops(2); return;}	

	String sStereotypeName=T("|TSL / Stereotype|");	 // HSB-17586
	PropString sStereotype(7, "", sStereotypeName);	
	sStereotype.setDescription(T("|Specifies a semicolon ';' separated list of tsl names or stereotypes to append additional dimpoints.|") + 
		T("|Consumes and displays dimpoints published by the corresponding tsl.|")+
		T("|If a tls does not publish any explicit dimpoints the origin of the tsl will be taken.|")+
		T("|Use context commands to add or remove tsl names which are loaded in the drawing.|"));
	sStereotype.setCategory(category);
	String sStereotypes[] = sStereotype.tokenize(";");

category = T("|Filter|");
	String sPainterName=T("|Dimension|");	
	String sPainterDesc = T(" |If a painter collection named 'Dimension' is found only painters of this collection are considered.|");
	PropString sPainter(0, sPainters, sPainterName);	
	sPainter.setDescription(T("|Defines the painter definition to filter entities|") +sPainterDesc );
	sPainter.setCategory(category);
	int nPainter = sPainters.find(sPainter);
	if (nPainter<0){ nPainter=0;sPainter.set(sPainters[nPainter]);}

	String sRefPainters[0]; sRefPainters = sPainters;	
	String sRefPainterName=T("|Reference|");	
	PropString sRefPainter(3, sRefPainters, sRefPainterName,1);
	sRefPainter.setDescription(T("|Defines the reference of the dimension.|")+sPainterDesc);
	sRefPainter.setCategory(category);
	int nRefPainter = sPainters.find(sRefPainter);


category = T("|Display|");
	String sDimStyleName=T("|DimStyle|");	
	
//region Find DimStyle Overrides, order and add Linear only
	String sDimStyles[0], sSourceDimStyles[0];
	{ 
		String sOverrides[0];
		for (int i=0;i<_DimStyles.length();i++) 
		{ 
			String dimStyle = _DimStyles[i]; 
			int n = dimStyle.find("$0", 0, false);
			if (n>-1 && sSourceDimStyles.find(dimStyle,-1)<0)
			{
				sDimStyles.append(dimStyle.left(n));
				sSourceDimStyles.append(dimStyle);
			}
		}//next i
		
	// append all non overrides	
		for (int i = 0; i < _DimStyles.length(); i++)
		{
			String dimStyle = _DimStyles[i]; 
			int nx = dimStyle.find("$", 0, false);
			if (nx<0 && sDimStyles.findNoCase(dimStyle)<0)
			{ 
				sDimStyles.append(dimStyle);
				sSourceDimStyles.append(dimStyle);				
			}
		
			
		}

	// order alphabetically
		for (int i=0;i<sDimStyles.length();i++) 
			for (int j=0;j<sDimStyles.length()-1;j++) 
				if (sDimStyles[j]>sDimStyles[j+1])
				{
					sDimStyles.swap(j, j + 1);
					sSourceDimStyles.swap(j, j + 1);
				}
	}
	
//endregion 

	PropString sDimStyle(5, sDimStyles, sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the Dimstyle|"));
	sDimStyle.setCategory(category);


	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(0), sTextHeightName);	
	dTextHeight.setDescription(T("|Defines the text height of the dimension|") + T(", |0 = byDimstyle|"));
	dTextHeight.setCategory(category);

	String sScaleFactorName=T("|Scale Factor|");	
	PropDouble dScaleFactor(nDoubleIndex++, 1, sScaleFactorName,_kNoUnit);	
	dScaleFactor.setDescription(T("|Defines a scale factor of the dimension, value must be > 0|"));
	dScaleFactor.setCategory(category);
	if (dScaleFactor <= 0)dScaleFactor.set(1);

	String sFormatName=T("|Format|");	
	PropString sFormat(6, "", sFormatName);	
	sFormat.setDescription(T("|Defines the format variable and/or any static text.|") + 
		T("|i.e. this argument would display the area in [m²], rounded to 3 decimal digits|: ")+"@(Area:CU;m:RL3)m²");
	sFormat.setCategory(category);
	
	String sSequenceName=T("|Sequence|");
	PropInt nSequence(nIntIndex++, 0, sSequenceName);	
	nSequence.setDescription(T("|Defines the sequence how collisions with other dimlines and tags will be resolved.| ") + T("|-1 = Disabled, 0 = Automatic|"));
	nSequence.setCategory(category);

//endregion 

//region References
	int bArcCenterOnXY = true;
	
	int bHasPage, bHasSection, bInBlockSpace, bHasSDV, bHasViewport = _Viewport.length() > 0, bIsHsbViewport;
	int	bIsViewportSetup;	// true if the instance is a setup instance placed outside of paperspace
	String viewUserId;	
	
	addRecalcTrigger(_kGripPointDrag, "_Pt0");
	int bDrag = _bOnGripPointDrag && _kNameLastChangedProp.find("_Pt0", 0, false) >- 1;
	
	Viewport vp;
	MultiPage page;
	ShopDrawView sdvs[0];
	Section2d section;ClipVolume clipVolume;
	Entity entDefine, showSet[0];
	Element elParent;
	
	CoordSys cs(),ms2ps, ps2ms;
	double dScale = 1;
	Vector3d vecX=_XU, vecY=_YU, vecZ = _ZU, vecZM =_ZU;
	int bDeltaOnTop = _Map.getInt("deltaOnTop");	
	
	int nActiveZoneIndex = - 999;

	Point3d ptOrg = _Pt0;
	Map mapX; String kKeyX = "DimInfo";
	int bIsBlockCreationMode = _Map.getInt(kBlockCreationMode);	
	
	
	Vector3d vecDir = _Map.getVector3d("vecDir");
	if (vecDir.bIsZeroLength() || vecDir.isParallelTo(vecZ))vecDir = vecX;	
	Vector3d vecPerp = vecDir.crossProduct(-vecZ);
	int bIsOrtho =  vecDir.isParallelTo(vecX) ||  vecDir.isPerpendicularTo(vecX) || (abs(vecDir.dotProduct(vecX)) + 0.001 >1); // catch toleances 
	int bIsSegmentMode = _Map.getInt("SegmentMode");	
	
	
//endregion 



//	void drawDim(Point3d ptLoc, Point3d &nodes[], Vector3d vecDir, Vector3d vecPerp,Vector3d vecSide)
//	{ 		
//		DimLine dl(ptLoc, vecDir, vecPerp);
//		dl.setUseDisplayTextHeight(textHeight!=0);
//	
//		int deltaOnTop = vecSide.dotProduct(vecPerp)<0?bDeltaOnTop:!bDeltaOnTop;
//		Vector3d vecRead = 5*vecYView - vecXView;
//		
//		Dim dim;
//		{ 
//			Point3d pts[0]; // declare with empty array to allow overrides
//			dim = Dim(dl,  pts, "",  "", nDeltaMode, nChainMode);
//		}
//
//		for (int i=0;i<nodes.length();i++) 
//			dim.append(nodes[i],"<>",(i==0 && nRefPointMode==1?" ":"<>"));
//
//		dim.setReadDirection(vecRead);	
//		dim.setDeltaOnTop(deltaOnTop);
//
//		dp.draw(dim);
//
//	}	


//region bOnInsert
	int bLogger = true;
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
	
	// Determine types to be selected
		int bInLayoutTab = Viewport().inLayoutTab();
		int bInPaperSpace = Viewport().inPaperSpace();	
	
		int bBlockSpace, bSelectPage, bSelectSDV;
		Entity entsSDV[]= Group().collectEntities(true, ShopDrawView(), _kAllSpaces);
		if (entsSDV.length()>0)
		{ 
			bSelectSDV = true;
			Entity entsPages[]= Group().collectEntities(true, MultiPage(), _kAllSpaces);
			if (entsPages.length()>0)
				bSelectPage = true;
		}		
			
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());	
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(tLastInserted);					
		}	
	// standard dialog	
		else	
			showDialog();

	// prompt for entities
		if (bInLayoutTab && bInPaperSpace)
		{
			
			_Viewport.append(getViewport(T("|Select a viewport|")));
			vp = _Viewport[_Viewport.length()-1]; 
			dScale = vp.dScale();
			elParent = vp.element();
			ms2ps = vp.coordSys();
			vecX = _XW; vecY = _YW; vecZ = _ZW;
			bHasViewport=true;	
			bIsHsbViewport = elParent.bIsValid();
		}
	
		else
		{ 
			PrEntity ssE;
			if (bSelectPage && bSelectSDV)
			{
				ssE= PrEntity(T("|Select Shopdraw View or Multipage |"), MultiPage());
				ssE.addAllowedClass(ShopDrawView());
			}
			else if (bSelectSDV)
				ssE= PrEntity(T("|Select Shopdraw View|"), ShopDrawView());	
			else
			{
				ssE = PrEntity(T("|Select reference (genbeams, elements, multipages, 2d sections, polylines|"), MultiPage());

				ssE.addAllowedClass(GenBeam());
				ssE.addAllowedClass(Element());
				ssE.addAllowedClass(ChildPanel());	
				ssE.addAllowedClass(EntPLine());
				ssE.addAllowedClass(MetalPartCollectionEnt());
				ssE.addAllowedClass(Section2d());			
			}
			
			if (ssE.go())
				_Entity.append(ssE.set());		
				

		// if a multipage or an element has been selected, ignore the rest of the sset			
			for (int i=0;i<_Entity.length();i++) 
			{ 
				Entity e = _Entity[i];
				page = (MultiPage)e; 
				section = (Section2d)e; 
				elParent = (Element)e;
				
				int bOk;
				if (page.bIsValid())
				{
					bHasPage = true;
					vecX = _XW; vecY = _YW; vecZ = _ZW;
					bOk = true;
				}
				else if (section.bIsValid())
				{
					bHasSection = true;
					vecX = _XW; vecY = _YW; vecZ = _ZW;				
					bOk = true;
				}	
				else if (elParent.bIsValid())
				{
					vecX = elParent.vecX(); vecY = elParent.vecY(); vecZ = elParent.vecZ();				
					bOk = true;
				}				
				if (bOk)
				{ 
					_Entity[0] = e;
					break;
				}
			}//next i	
				
		}			
	//endregion 
	

	}	
// end on insert	__________________//endregion
		
//END Part #1 Settings, Properties and OnInsert //endregion 


//region Collect items #CI

//region Paperspace Viewport
	CoordSys csModelViews[0];
	Vector3d vecZViews[0]; // a collection of all view directions of a multipage
	if (bHasViewport)
	{ 
		Viewport vp = _Viewport.first();
		dScale = vp.dScale();
		elParent = vp.element();
		
		ms2ps = vp.coordSys();
		ps2ms = ms2ps;	ps2ms.invert();		
		vecX = _XW; vecY = _YW; vecZ = _ZW;
		
		vecZM = _ZW;
		vecZM.transformBy(ps2ms);	vecZM.normalize();
		
		
		bIsHsbViewport = elParent.bIsValid();
		if(bIsHsbViewport)
		{ 
			nActiveZoneIndex = vp.activeZoneIndex();
			entDefine = elParent;
			GenBeam genbeams[] = elParent.genBeam();
			for (int i=0;i<genbeams.length();i++) 
			{ 
				GenBeam& g = genbeams[i];
				int z = g.myZoneIndex();
				
			// collect all to filter by painter or if activezone is set to all, else only zones matching the active zone	
				if (nPainter>0 || nActiveZoneIndex==999 || z==nActiveZoneIndex)
					showSet.append(g);					 
			}					
		}
		
	// adjust display	
//		dp.dimStyle(sDimStyle, dScale);
//		textHeight = dTextHeight*dScale;
//		textHeightForStyle = dp.textHeightForStyle("O", sDimStyle)*dScale;
//		//dDimScale = (dGraphicScale>0?dGraphicScale:1)*dScale;
//		if (dTextHeight<= 0) 
//			textHeight = textHeightForStyle;
//		else 
//		{
//			bUseTextHeight = true;
//			dp.textHeight(textHeight);
//		}		
		
		
	//Viewport Setup Graphics: currently restricted to be left of paperspace, can be anywhere outside once HSB-16830 is implemented
		bIsViewportSetup = _XW.dotProduct(_Pt0 - _PtW) < dTextHeight * dScale;
	}//END Paperspace Viewport //endregion 

//region Entity based
	else
	{
	//region Collect showset from container entities such as multipage, section etc
		for (int i = 0; i < _Entity.length(); i++)
		{
			Entity& e = _Entity[i];
			
		//region ShopDrawView
			ShopDrawView sdv = (ShopDrawView)e;
			if (sdv.bIsValid())
			{
				bHasSDV = true;
				sdvs.append(sdv);
				continue;
			}
		//endregion 	
			
		//region Multipage
			page = (MultiPage)e;
			if (page.bIsValid())
			{
				bHasPage = true;
				setDependencyOnEntity(e);
				assignToGroups(e, 'D');
				entDefine = e;
				showSet = page.showSet();
				ptOrg = page.coordSys().ptOrg();
				mapX = page.subMapX(kKeyX);
				
			//region Get selected view of multipage
				Vector3d vecModelView = _Map.getVector3d("ModelView");
				MultiPageView mpv, views[] = page.views();
				for (int i = 0; i < views.length(); i++)
				{
					ms2ps = views[i].modelToView();
					ps2ms = ms2ps; ps2ms.invert();
					vecZM = _ZW;
					vecZM.transformBy(ps2ms);	vecZM.normalize();
					if (vecModelView.isCodirectionalTo(vecZM))
					{
						views[i].plShape().vis(1);
						showSet = views[i].showSet();
						dScale = views[i].viewScale();
						
						ViewData vdata = views[i].viewData();
						viewUserId = vdata.viewUserId();
						
						//vecZM.vis(_Pt0, 150);
						break; //ms2ps is set now	
					}
				}//next i
				
			// collect all view directions of this page	
				for (int i = 0; i < views.length(); i++)
				{
					CoordSys csv = views[i].modelToView();
					Vector3d vec = csv.vecZ();
					
				// accept only ortho views	
					if (vec.isParallelTo(_XW) || vec.isParallelTo(_YW) || vec.isParallelTo(_ZW))
					{ 
						csv.invert();
						csModelViews.append(csv);						
					}

				}//next i				
			//endregion 	
				
				break; //only one page allowed
			}
			//endregion 
			
			//region Section
			section = (Section2d) e;
			if (section.bIsValid())
			{
				bHasSection = true;
				setDependencyOnEntity(e);
				assignToGroups(e, 'D');
				entDefine = e;
				
				ms2ps = section.modelToSection();
				ps2ms = ms2ps; 	ps2ms.invert();
				vecX = _XW; vecY = _YW; vecZ = _ZW;
				
				vecZM = _ZW;
				vecZM.transformBy(ps2ms);	vecZM.normalize();
				
				// clip volume		
				clipVolume = section.clipVolume();
				if ( ! clipVolume.bIsValid())
				{
					eraseInstance();
					return;
				}
				_Entity.append(clipVolume);
				setDependencyOnEntity(clipVolume);
				showSet = clipVolume.entitiesInClipVolume(true);
				
				
				break; //only one section allowed
			}
			//endregion 		
		}
	}
	//endregion 

	//region Collect showset of model selection set
		if (!bHasPage && !bHasSDV && !bHasSection)
		{ 
			for (int i = 0; i < _Entity.length(); i++)
			{
				Entity& e = _Entity[i];	
		
				MetalPartCollectionEnt ce = (MetalPartCollectionEnt)e;
				if (ce.bIsValid())
				{ 
					showSet.append(ce);
					continue;
				}

				EntPLine epl = (EntPLine) e;
				if (epl.bIsValid())	
				{ 
					PLine pl = epl.getPLine();
					if (pl.isClosed() || pl.vertexPoints(true).length()>2)
						showSet.append(epl);
					continue;	
				}
			
				GenBeam gb = (GenBeam) e;
				if (gb.bIsValid())	
				{ 
					showSet.append(gb);
					continue;
				}
			}			
		}

		if (sdvs.length()>0)
		{
			;
		}
		else if (_Entity.length()<1 || showSet.length()<1)
		{ 
			reportMessage("\n" + scriptName() + T(" |no reference found|") + "\n" +
				T("|Selection set| (") + _Entity.length() + T("), |Show set| (") + showSet.length()+")");
			
			if (!bDebug)eraseInstance();
			return;
		}
		else
			entDefine = showSet.first();
		assignToGroups(entDefine, 'D');
	//Collect Entities //endregion 	

//END Entity based //endregion 

//endregion

//region Display
	int bUseTextHeight;
	Display dpJig(-1), dp(_ThisInst.color());
	dpJig.trueColor(darkyellow, 50);	

	dp.showInDxa(true); // HSB-14692
	
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	dp.dimStyle(dimStyle, dScale*dScaleFactor);
	dp.addHideDirection(vecX);
	dp.addHideDirection(-vecX);
	dp.addHideDirection(vecY);
	dp.addHideDirection(-vecY);
	
	double textHeight = dTextHeight;
	if (textHeight<=0)
	{
		textHeight = dp.textHeightForStyle("O", sDimStyle);
		bUseTextHeight = true;
		dp.textHeight(textHeight);		
	}

	Map mapDrawDim;
	mapDrawDim.setDouble("textHeight", textHeight);
	mapDrawDim.setInt("deltaMode", nDeltaMode);
	mapDrawDim.setInt("chainMode", nChainMode);
	mapDrawDim.setDouble("scale",dScale*dScaleFactor);
	mapDrawDim.setInt("color", nColor);
	
	mapDrawDim.setString("dimStyle", sDimStyle);
	
	
//endregion 




//region OnInsert #2 Multipage or SDV
	if(_bOnInsert)
	{
	// ShopDrawView: Pick Location on insert
		if (sdvs.length()>0)
		{
			_Pt0 = getPoint(T("|Pick location for setup graphics|"));
			return;
		}
	// Multipage
		else if (bHasPage)
		{ 
			
		//region Collect all viewport profiles and the associated multipage view
			Map mapArgs;
			PlaneProfile ppVPs[0];
			MultiPageView mpvs[] = page.views();
			for (int j=0;j<mpvs.length();j++) 
			{ 
				MultiPageView& mpv = mpvs[j];				
				ms2ps = mpv.modelToView();
				ps2ms = ms2ps;
				ps2ms.invert();						

				PlaneProfile pp(cs);
				pp.joinRing(mpv.plShape(), _kAdd);
				
				ppVPs.append(pp);
				mapArgs.appendPlaneProfile("pp", pp);


			}//next j			
		//endregion	
		
		//region Select a viewport of the multipage
		
			if (ppVPs.length() >1)
			{
				Point3d pt;		
				PrPoint ssP(T("|Select viewport|")); //second argument will set _PtBase in map
				ssP.setSnapMode(TRUE, 0); // turn off all snaps
				int nGoJig = - 1;
				while (nGoJig != _kOk && nGoJig != _kNone)
				{
					nGoJig = ssP.goJig(kJigViewport, mapArgs);
					if (nGoJig == _kOk)
					{
						pt = ssP.value(); //retrieve the selected point
						pt.setZ(0);
						
						// get the inde of the closest viewport
						double dMin = U(10e6);
						
						for (int i = 0; i < ppVPs.length(); i++)
						{
							double d = (ppVPs[i].closestPointTo(pt) - pt).length();
							if (d < dMin)
							{
								dMin = d;

								MultiPageView view = mpvs[i];
								ms2ps = view.modelToView();
								ps2ms = ms2ps;
								ps2ms.invert();
							}
						}//next i
					}
					else if (nGoJig == _kCancel)
					{
						eraseInstance(); //do not insert this instance
						return;
					}
				}
				ssP.setSnapMode(false,0); // turn off all snaps
			}
		//endregion 			

		// store model view	
			Vector3d vecModelView = _ZW;
			vecModelView.transformBy(ps2ms);
			vecModelView.normalize();
			_Map.setVector3d("ModelView", vecModelView);
				
			_Pt0 += _ZW * _ZW.dotProduct(ptOrg - _Pt0);
		
		}

	}			
//OnInsert #2 //endregion 

//region Read analysed tools from parent if existant
	Map mapAnalysedTools; String kAnalysedTools = "AnalysedTool[]";
	Map mapFaces; String kFaces = "Face[]";
	AnalysedDrill drills[0];	
	if (bHasPage)
	{ 		
		mapAnalysedTools = mapX.getMap(kAnalysedTools);	
		mapFaces = mapX.getMap(kFaces);	
	}
	else if (bDrag)
	{ 	
	// find instances which carry a chache 
		TslInst tsls[0];
		for (int i=0;i<showSet.length();i++) 
			tsls.append(showSet[i].tslInstAttached()); 

		for (int i=0;i<tsls.length();i++) 
		{ 
			TslInst t= tsls[i];
			if (t.subMapXKeys().findNoCase(kKeyX,-1)>-1)
			{ 
				Map m = t.subMapX(kKeyX);
				Vector3d vecZT = m.getVector3d("vecZ");
				if (vecZT.isParallelTo(vecZ))
				{ 
					mapX = m;
					break;
				}	
			}
			 
		}//next i

		mapAnalysedTools = mapX.getMap(kAnalysedTools);	
		mapFaces = mapX.getMap(kFaces);	
		
		//reportNotice("\nface " + mapFaces.length() + " " + mapAnalysedTools.length() + " tents " + tsls.length());
	}	
//endregion 

//region Blockspace Mode
	Entity entCollector;
	if (bHasSDV)
	{ 
	// On generate shopdrawing
		if (_bOnGenerateShopDrawing)
		{ 
		// Get multipage from _Map
			entCollector = _Map.getEntity(_kOnGenerateShopDrawing +"\\entCollector");
			Map mapTslCreatedFlags = entCollector.subMapX("mpTslCreatedFlags");
			String uid = _Map.getString("UID"); // get the UID from map as instance does not exist onGenerateShopDrawing
			int bIsCreated = mapTslCreatedFlags.hasInt(uid);	

			for (int v=0;v<sdvs.length();v++) 
			{ 
				ShopDrawView sdv = sdvs[v]; 
				
				ViewData viewDatas[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets, 0);
				int nIndFound = ViewData().findDataForViewport(viewDatas, sdv);//find the viewData for my view

			// Create modelspace instance if not tagged as being created
				if (entCollector.bIsValid() && nIndFound>-1)
				{ 
					ViewData viewData = viewDatas[nIndFound];
				
					Entity ents[] = viewData.showSetDefineEntities();
					for (int i=0;i<ents.length();i++) 
						if (showSet.find(ents[i])<0)
							showSet.append(ents[i]); 

				// Transformations
					ms2ps = viewData.coordSys();
					ps2ms = ms2ps;
					ps2ms.invert();		
									
				// the viewdirection of this shopdrawview in modelspace
					Vector3d vecAllowedView = _ZW;
					vecAllowedView.transformBy(ps2ms);
					vecAllowedView.normalize();
					vecZViews.append(vecAllowedView);
			
				// create TSL
					if (!bIsCreated)
					{ 
						TslInst tslNew;
						GenBeam gbsTsl[] = {};		Entity entsTsl[] = {entCollector};			Point3d ptsTsl[] = {_Pt0};
						
						int nProps[]={nSequence};			
						double dProps[]={dTextHeight};				
						String sProps[]={sPainter,sPointMode,sDisplayMode,sRefPainter,sRefPointMode,sDimStyle,sFormat, sStereotype};

						Map mapTsl;	
						
						mapTsl.setVector3d("vecOrg",  _Pt0 - _PtW); // relocate to multipage
						
//						{ 
//							String k;
//							k = "vecArc"; 		if (_Map.hasVector3d(k)) mapTsl.setVector3d(k, _Map.getVector3d(k));
//							
//						}
			
						mapTsl.setVector3d("ModelView", vecAllowedView);// the offset from the viewpport
						mapTsl.setInt(kBlockCreationMode, true);
			
						tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);									
					}
				
				}					 
			}//next v		
	
		// flag entCollector such that on regenaration no additional instances will be created	
			if (!bIsCreated)
			{
				bIsCreated=true;
				mapTslCreatedFlags.setInt(uid, true);
				entCollector.setSubMapX("mpTslCreatedFlags",mapTslCreatedFlags);
			}			
			
		}

	//region Draw Setup of Blockspace #BS
		else
		{
			_Map.setString("UID", _ThisInst.uniqueId()); //store UID to have access during _kOnGenerateShopDrawing
			//addRecalcTrigger(_kGripPointDrag, "_Pt0");
			addRecalcTrigger(_kGripPointDrag, "_PtG0");
			double scale = 1;
			Display dp(nColor);
			dp.transparency(50);
			double textHeight = dTextHeight;
			dp.dimStyle(sDimStyle, scale);
			if (textHeight > 0)
				dp.textHeight(textHeight);
			else
				textHeight = dp.textHeightForStyle("O", sDimStyle);
			
		//region Get bounds of viewports
			PlaneProfile ppBounds[0];
			for (int j = 0; j < sdvs.length(); j++)
			{
				ShopDrawView sdv = sdvs[j];
				setDependencyOnEntity(sdv);
				Point3d pts[] = sdv.gripPoints();
				Point3d ptCen = sdv.coordSys().ptOrg();
				double dX = U(1000), dY = dX; //something
				for (int i = 0; i < 2; i++)
				{
					Vector3d vec = i == 0 ? _XW : _YW;
					pts = Line(_Pt0, vec).orderPoints(pts);
					if (pts.length() > 0)
					{
						double dd = vec.dotProduct(pts.last() - pts.first());
						if (i == 0)dX = dd;
						else dY = dd;
					}
				}//next i
				
				Vector3d vec = .5 * (_XW * dX + _YW * dY);
				PlaneProfile pp; pp.createRectangle(LineSeg(ptCen - vec, ptCen + vec), _XW, _YW);
				pp.extentInDir(_XW).vis(1);
				ppBounds.append(pp);
				
			//Draw Pseudo Dim;
				Point3d nodes[] = pp.getGripVertexPoints(); 
				mapDrawDim.setInt("deltaOnTop", true);//vecSide.dotProduct(vecPerp)<0?bDeltaOnTop:!bDeltaOnTop);
				drawDim(_Pt0, nodes,_YW, - _XW, _XW,mapDrawDim);


				
			//region Draw leaders
					
			//End Draw leaders //endregion 	
				Point3d pt1, pt2, pt3, pt4;
				pt1 = _Pt0;
				pt4 = pp.closestPointTo(pt1);
				Point3d ptMid = (pt1 + pt4) / 2;	ptMid.vis(6);
				
				{ 
					Vector3d vec = ptMid - pt4; 
					double d = vec.length();
					vec.normalize();
					pt3 = pt4 + vec * .5 * d;
				}
				
				pt2 = pt1-_YW*_YW.dotProduct(pt1-ptMid);
				//pt3 = pt4-_YW*_YW.dotProduct(pt4-ptMid);
				PLine pl (pt1, pt2, pt3, pt4);
				if (pl.length()>3*textHeight)
				{
					pl.trim(3*textHeight, false);
					dp.draw(pl);
				}
				
				
			// draw node
				PLine plCir; plCir.createCircle(pt4, _ZW, U(5));
				plCir.convertToLineApprox(dEps);
				dp.draw(plCir);
				dp.draw(PlaneProfile(plCir), _kDrawFilled, 50);					
			}//next i
		//endregion 
		

		
		
		
		
//
//		//region Draw Pseudo Dim
//			
//			int bIsDrill = sDrillSources.findNoCase(sSource ,- 1) >- 1;
//			
//		// get shape (drill or contour)
//			PLine shape; 
//			double dRadius = textHeight;
//			Point3d ptsCen[0], ptCen = _Pt0;
//			if (bIsDrill)
//				shape.createCircle(ptCen, _ZW, 1.5*textHeight);
//			else
//			{ 
//				dRadius = .5*textHeight;
//				shape.createRectangle(LineSeg(_Pt0 - (_XW + _YW) * textHeight, _Pt0 + (_XW + _YW) * textHeight), _XW, _YW);
//				ptsCen = shape.vertexPoints(true);
//				shape.offset(-.5 * textHeight, true);
//			}
//			dp.draw(shape);
//			
//		// Get center and point on arc	
//			Vector3d vecArc = _XW + _YW; vecArc.normalize();
//		
//		
//			Point3d ptX = shape.closestPointTo(_PtG.length()>0?_PtG[0]:_Pt0 + (_XW + _YW) * 1.5 * textHeight);
//			if (!bIsDrill)// get closest ptCen
//			{ 
//				double dMin = textHeight * 3;
//				for (int i=0;i<ptsCen.length();i++) 
//				{ 
//					double d =(ptsCen[i]-ptX).length(); 
//					if (d<dMin)
//					{ 
//						dMin = d;
//						ptCen = ptsCen[i];
//					}					 
//				}//next i	
//			}
//
//		
//		// Grip Management
//			if (_PtG.length()<1)
//			{ 
//				vecArc = _XW + _YW;
//				vecArc.normalize();
//				ptX = shape.closestPointTo(ptCen + vecArc * dRadius);
//				
//				Point3d pt = ptX;
//				if (dLeaderLength>0)
//					pt += vecArc * dLeaderLength;
//				_PtG.append(pt);	
//			}
//			else
//			{ 
//				vecArc = _PtG[0] - ptCen; vecArc.normalize();
//				ptX = ptCen + vecArc * dRadius;
//			}
//			
//			if (_kNameLastChangedProp=="_PtG0")
//			{ 
//				dLeaderLength.set(abs(vecArc.dotProduct(_PtG[0] - ptX)));
//			}
//			
//			if (_kNameLastChangedProp==sLeaderLengthName)
//			{
//				Point3d pt = ptX;
//				if (dLeaderLength>0)
//					pt += vecArc * dLeaderLength;
//				_PtG[0]=pt;	
//			}
//			
//			
//			ptX.vis(4);
//
//		// Additional data
//			Map mapAdd;
//			mapAdd.setDouble("<>", sMode  == tRadial?dRadius*dUnitScale:dRadius*2*dUnitScale,_kLength);
//			mapAdd.setDouble("Radius", dRadius*dUnitScale,_kLength);
//			mapAdd.setDouble("Diameter", 2*dRadius*dUnitScale,_kLength);
//			mapAdd.setDouble("ArcLength", shape.length()*dUnitScale,_kLength);//arcs[i].length()
//			mapAdd.setDouble("CoordX", ptCen.X()*dUnitScale,_kLength);
//			mapAdd.setDouble("CoordY", ptCen.Y()*dUnitScale,_kLength);
//
//		// Text
//			Entity entFormat=_ThisInst;	
//			String text= entFormat.formatObject(sFormat, mapAdd);
//			text = text.trimLeft().trimRight();
//		
//		// Dimension
//			if (bIsRadial)
//			{ 
//				DimRadial dim(ptCen, ptX, dLeaderLength);
//				dim.setUseDisplayTextHeight(bUseTextHeight);	
//				dim.setDimensionPlane(ptCen, vecX, vecZ);
//				dim.setDimScale(dDimScale);
//				
//				if (sFormat.length()<1 && dUnitScale!=1)
//					dim.setText(dRadius*dUnitScale);
//				else if (text.length()>0)
//					dim.setText(text);
//				//dim.setTextLocation(ptG0);
//				dp.draw(dim);	
//			}
//			else // diametric
//			{ 
//				Vector3d vec = ptX- ptCen;
//				
//				DimDiametric dim(ptX, ptCen-vec,dLeaderLength);
//				dim.setUseDisplayTextHeight(bUseTextHeight);	
//				dim.setDimensionPlane(ptCen, vecX, vecZ);
//				dim.setDimScale(dDimScale);
//				if (sFormat.length()<1 && dUnitScale!=1)
//					dim.setText("Ø"+2*dRadius*dUnitScale);
//				else if (text.length()>0)
//					dim.setText(text);			
//				//dim.setTextLocation(ptG0);
//				dp.draw(dim);	
//			}
//
//		// draw setup info text
//			{ 
//				String text = sSource+"\\P"+sSourceTool+"\\P"+ sDistribution;				
//				dp.textHeight(textHeight / 3);
//				dp.draw(text, _Pt0, _XW, _YW, 0, 0);					
//			}
//
//
//		//endregion 
//
		//region Trigger
			// Trigger AddViewport
				String sTriggerAddViewport = T("|Add Viewport|");
				addRecalcTrigger(_kContextRoot, sTriggerAddViewport );
				if (_bOnRecalc && (_kExecuteKey==sTriggerAddViewport || _kExecuteKey==sDoubleClick))
				{
				// prompt for entities
					Entity ents[0];
					PrEntity ssE(T("|Select viewports|"), ShopDrawView());
					if (ssE.go())
						ents.append(ssE.set());
					
					for (int i=0;i<ents.length();i++) 
						if (_Entity.find(ents[i])<0)
							_Entity.append(ents[i]); 
					
					setExecutionLoops(2);
					return;
				}	
				
			// Trigger RemoveViewport
				String sTriggerRemoveViewport = T("|Remove Viewport|");
				if (sdvs.length()>1)
					addRecalcTrigger(_kContextRoot, sTriggerRemoveViewport );
				if (_bOnRecalc && _kExecuteKey==sTriggerRemoveViewport)
				{
				// prompt for entities
					Entity ents[0];
					PrEntity ssE(T("|Select viewports|"), ShopDrawView());
					if (ssE.go())
						ents.append(ssE.set());
					
					for (int i=0;i<ents.length();i++) 
					{
						int n = _Entity.find(ents[i]);
						if (n>-1)
						{ 
							_Entity.removeAt(n);
						}
						if (_Entity.length()==1)
							break;
					}	
					setExecutionLoops(2);
					return;
				}					
		//endregion 


		}
	//END Draw Setup of Blockspace //endregion 
		
	}	
//END BlockSpace //endregion 	

//region Collect analysed tools and contactFaces
	int bCollectTool = _bOnGenerateShopDrawing || mapAnalysedTools.length() < 1;
	int bCollectFace = _bOnGenerateShopDrawing || mapFaces.length() < 1;

//bCollectFace = true;mapFaces = Map();

	if (bCollectTool || bCollectFace)
	{ 
		CoordSys csFace(_Pt0, vecDir, vecPerp, vecZ);	


		for (int i=0;i<showSet.length();i++) 
		{ 
			Entity& e =  showSet[i];
			MetalPartCollectionEnt ce = (MetalPartCollectionEnt)e;
			BlockRef bref = (BlockRef)e;
			GenBeam gb=(GenBeam)e;
			EntPLine epl=(EntPLine)e;
			
			if (ce.bIsValid())
			{ 
				MetalPartCollectionDef cd(ce.definition());
				CoordSys cse = ce.coordSys();
				CoordSys csInv = cse;
				csInv.invert();	
				
//TODO check dimradial		

			//region Gather genbeam data
				GenBeam gbs[]= cd.genBeam(); Body bodies[0];
				for (int j=gbs.length()-1; j>=0 ; j--) if(gbs[j].bIsDummy())  gbs.removeAt(j); 				
				for (int j=0;j<gbs.length();j++)
				{
					GenBeam& g = gbs[j];
	
				// Collect tools	
					if (bCollectTool)	
					{ 
						Map mapTool, m = AnalysedTool().convertToMap(g.analysedTools());
						mapTool.setEntity("parent", ce);
						mapTool.setMap("AT",m);
						mapAnalysedTools.appendMap("tool", mapTool);						
					}

				// collect faces
					if (bCollectFace)
					{ 
						Body bd = g.realBody();
						bd.transformBy(cse);
						bodies.append(bd);
					}
				}//next j					
			//endregion 

			//region Collect faces per view
				if (bCollectFace)
				{ 
					for (int v = 0; v < csModelViews.length(); v++)
					{
						CoordSys csv = csModelViews[v];
						PlaneProfile pp(csv);
						Vector3d vec = csv.vecZ();
						Point3d pt = csv.ptOrg();
						
						for (int j = 0; j < gbs.length(); j++)
						{
							GenBeam& g = gbs[j];
							Body bd = bodies[j];	//bd.vis(251);
							Sheet sh = (Sheet)g;
							Vector3d vecZG = g.vecZ(); vecZG.transformBy(cse);
							PlaneProfile ppx;
							
							if (vec.isParallelTo(vecZG) && sh.bIsValid())
							{
								ppx = sh.profShape();
								ppx.transformBy(cse);
								//ppx.removeAllOpeningRings();
								pp.unionWith(ppx);
								//drawPlaneProfile(ppx, 0, 2, 8); //#func 						}
							}
						// else collect from contactFace or shadow	
							else
							{ 
								Point3d ptsExt[] = Line(_Pt0, -vec).orderPoints(bd.extremeVertices(vec));
								Point3d pt;
								if (ptsExt.length()>0)
									pt = ptsExt.first();
								else
									pt = bd.ptCen() + vec * .5 * bd.lengthInDirection(vec);
								Plane pnm(pt, vec);

//								ppx = bd.extractContactFaceInPlane(pnm, dEps); // this would fail on shapes like a T looking in vertical t direction
//								if (ppx.area()<pow(dEps,2))
									ppx = bd.shadowProfile(pnm);
								//ppx.removeAllOpeningRings();	
								pp.unionWith(ppx);
								//drawPlaneProfile(ppx,0,j, 8); //#func 
							}							
						}

						if (pp.area()>pow(dEps,2))
						{
							Map mapFace;
							mapFace.setPlaneProfile("ppFace", pp);
							mapFace.setEntity("ent", ce);
							mapFaces.appendMap("Face",mapFace);	
							
//							if (bDebug)
//							{ 
//								pp.transformBy(ms2ps); // stored in modelspace, transform to paper for debug
//								drawPlaneProfile(pp,0,v+1, 8); //#func 								
//							}

						}						
						
					}// next v		
				}
			//endregion 
			}
			else if (gb.bIsValid() &&  !gb.bIsDummy())
			{ 
				Quader qdr = gb.quader(true);
				Point3d pt = qdr.pointAt(0, 0, 0);
				if (csModelViews.length()<1) // append view direction for model instances
					csModelViews.append(CoordSys(pt, vecDir, vecPerp, vecZ));//TODO check in dimRadial
				
//				debug
//				vecZViews.append(-gb.vecX());
//				vecZViews.append(gb.vecY());
//				vecZViews.append(gb.vecZ());

			// Collect tools	
				if (bCollectTool)
				{
				// Get tools	
					AnalysedTool tools[] = gb.analysedTools();
					Map mapTool, m = AnalysedTool().convertToMap(tools);
					mapTool.setMap("AT", m);
					mapAnalysedTools.appendMap("tool",mapTool);										
				}
			// collect faces
				if (bCollectFace)
				{ 
					Body bd = gb.realBody();
					
					Vector3d vecXG = gb.vecX(), vecYG=gb.vecY(), vecZG=gb.vecZ();
					
					
					for (int v=0;v<csModelViews.length();v++) 
					{ 
						CoordSys csv = csModelViews[v]; 
						PlaneProfile pp(csv);
						Vector3d vec = csv.vecZ();
						pt = qdr.pointAt(0, 0, 0) + qdr.vecD(vec)*.5*qdr.dD(vec);
						
						Plane pnm(pt, vec);						
//						pp = bd.extractContactFaceInPlane(pnm, dEps);// this would fail on shapes like a T looking in vertical t direction
//						if (pp.area()<pow(dEps,2))
						pp = bd.shadowProfile(pnm);
		
						Map mapFace;
						mapFace.setPlaneProfile("ppFace", pp);
						mapFace.setEntity("ent", gb);
						mapFaces.appendMap("Face",mapFace);	
						
//						if (bDebug)
//						{
//							pp.transformBy(ms2ps); // stored in modelspace, transform to paper for debug
//							drawPlaneProfile(pp,0,v+1, 50); //#func
//						}
						 			
					}//next v
					
					
//					for (int v=0;v<vecZViews.length();v++) 
//					{ 
//						Vector3d vecXF, vecYF, vecZF= vecZViews[v];
//						double dD = qdr.dD(vecZF);
//						if (vecZF.isParallelTo(vecZ))
//						{ 
//							vecXF = vecX;
//							vecYF = vecY;	
//						}
//						else if (vecZF.isParallelTo(vecY))
//						{ 
//							vecXF = vecX;
//							vecYF = -vecZ;	
//						}						
//						else if (vecZF.isParallelTo(vecX))
//						{ 
//							vecXF = -vecZ;
//							vecYF = vecY;	
//						}						
//						if (!vecXF.crossProduct(vecYF).isCodirectionalTo(vecZF))
//						{ 
//							vecXF *= -1;
//							vecYF *= -1;							
//						}
//						
//						Point3d ptFace = pt + vecZF * .5 * dD;
//						Plane pn(ptFace, vecZF);
//						
//						PlaneProfile pp(CoordSys(ptFace, vecXF, vecYF, vecZF));
//						pp = bd.extractContactFaceInPlane(pn, dEps);
//						if (pp.area()<pow(dEps,2))
//							pp = bd.shadowProfile(pn);
//						//pp.vis(v);
//						
//						Map mapFace;
//						mapFace.setPlaneProfile("ppFace", pp);
//						mapFace.setEntity("ent", gb);
//						mapFaces.appendMap("Face",mapFace);
//						
//					}//next v

					
				}
			}
			else if (epl.bIsValid())
			{ 
				PLine pl = epl.getPLine();
				if (bCollectFace)
				{ 
					Point3d ptFace = pl.ptStart();
					PlaneProfile pp(CoordSys(ptFace, vecX, vecY, vecZ));
					pp.joinRing(pl, _kAdd);

					Map mapFace;
					mapFace.setPlaneProfile("ppFace", pp);
					mapFace.setEntity("ent", epl);
					mapFaces.appendMap("Face",mapFace);					
				}
			}
		}
		mapX.setMap(kAnalysedTools,mapAnalysedTools);
		mapX.setMap(kFaces,mapFaces);
		
		if (_bOnGenerateShopDrawing)
		{
			//reportNotice("\nwriting (" + bCollectTool + ") showset=" + showSet.length()+" " +mapX.length() + " tools "  +mapAnalysedTools.length());
			entCollector.setSubMapX(kKeyX,mapX);
			return;
		}
		else if (bHasPage)
		{ 
			page.setSubMapX(kKeyX,mapX);
			//page.regenerate();
		}		
		else
		{ 
			mapX.setVector3d("vecZ", vecZ);
			_ThisInst.setSubMapX(kKeyX,mapX); // cache for dragging
		}
	}

//endregion 
	
//region Get Shape in Face from Map
	PlaneProfile ppShape(CoordSys(_Pt0, vecDir, vecPerp, vecZ) );
	Entity entShapes[0];PlaneProfile ppShapes[0]; // in synch
	Vector3d vecFaces[0]; // collection of face vecs which are available with a page
	//vecZ.vis(_Pt0, 150);
	for (int i=0;i<mapFaces.length();i++) 
	{ 
		Map m= mapFaces.getMap(i); 
		PlaneProfile pp = m.getPlaneProfile(0);
		pp.transformBy(ms2ps);

		Vector3d vecFace = pp.coordSys().vecZ();	vecFace.normalize();
		
		int bFound;
		for (int j=0;j<vecFaces.length();j++) 
			if (vecFaces[j].isCodirectionalTo(vecFace))
				bFound=true; 
		if (!bFound)		
			vecFaces.append(vecFace);
			
		if (vecFace.isParallelTo(vecZ))
		{ 	
			pp.project(Plane(ptOrg, vecZ), vecZ, dEps);
			
			entShapes.append(m.getEntity(0));
			ppShapes.append(pp);			
			
			//drawPlaneProfile(pp,0,i, 10); //#func 
			if (ppShape.area()<pow(dEps,2))
				ppShape = pp;
			else
				ppShape.unionWith(pp);			
		} 
	}//next i
	
// Check if the page has a also a reverse view of the current view direction
	int bHasCodirectionalView, bHasAlsoReverseView;
	{ 
		for (int j=0;j<vecFaces.length();j++) 
			if (vecFaces[j].isCodirectionalTo(vecZM)) // HSB-18554
				bHasCodirectionalView = true;
		if (bHasCodirectionalView)
			for (int j=0;j<vecFaces.length();j++) 
				if (vecFaces[j].isCodirectionalTo(-vecZM))
					bHasAlsoReverseView=true;		
	}
	
	//drawPlaneProfile(ppShape,0,40, 80); ppShape.vis(4); //#func 
	
	if (bDrag)
	{ 
		dpJig.trueColor(lightblue, 80);
		dpJig.draw(ppShape,_kDrawFilled); //#func 
	}
	
	
//endregion 
	
//region Distinguish side
	Line lnDir(_Pt0, vecDir);
	Point3d ptLoc = _Pt0;
	Vector3d vecSide= vecPerp;

// if location is within extents we assume a local dimline	
	int bIsLocal;
	LineSeg segVisible = ppShape.extentInDir(vecDir);		//segVisible.vis(161);
	double dPerpVisible = abs(vecPerp.dotProduct(segVisible.ptStart() - segVisible.ptEnd()));
	if (abs(vecPerp.dotProduct(_Pt0-segVisible.ptMid()))<.5*dPerpVisible)
		bIsLocal = true;
	else	
	{ 
		PlaneProfile pp = ppShape;
		double offset =-.5*textHeight*dScale; 		
		pp.shrink(offset);
		// limit triangular shapes from being too much extended
		{
			PlaneProfile rect;rect.createRectangle(ppShape.extentInDir(vecX), vecX, vecY);
			rect.shrink(offset);//rect.vis(4);
			pp.intersectWith(rect);
		}
		
//		if (ppProtect.area()<pow(dEps,2))		ppProtect = pp;
//		else									pp = ppProtect;
	}
	if (vecSide.dotProduct(ptLoc - segVisible.ptMid()) < 0)	
		vecSide*=-1;

	vecSide.vis(_Pt0, bIsLocal?2:6);

//endregion 

//region Grip Management
	Grip grips[0]; grips = _Grip;	
	if (grips.length()<1)
	{ 
		Grip grip(_Pt0-vecDir*textHeight);
		grip.setShapeType(_kGSTPlus);
		grip.setVecX(vecDir);
		grip.setVecY(vecPerp);
		grip.setColor(4);
		grip.setToolTip(T("|Add dimpoints|"));

		grips.append(grip);	
		_Grip = grips;	
	}
	addRecalcTrigger(_kGripPointDrag, "_Grip");	
	
	if (_kNameLastChangedProp == "_Grip")
	{ 
		int n = Grip().indexOfMovedGrip(_Grip);
		if (n == 0)
		{
			_Grip[n].setPtLoc(_Pt0-vecDir*textHeight);
		}
	}
//endregion 

//region Analyse shapes
	Point3d locs[0];
	Map mapLocs[0];

{ 
	PlaneProfile pps[0];
	if (sPointMode==tDefaultEntry)
	{ 
		pps = ppShapes;
	}
	else
		pps.append(ppShape);

	
	int bCollectOpening = true;
	int bCollectContour = true;

	for (int j = 0; j < 2; j++) //loop contour and openings separately
	{
		if (!bCollectContour && j == 0) 
		{
			continue; 
		}		
		else if (!bCollectOpening && j == 1) 
		{
			continue; 
		}

		for (int x=0;x<pps.length();x++) 
		{ 
			PlaneProfile pp = pps[x]; 

		// Local	
			if (bIsLocal)
			{ 
				LineSeg segs[] = pp.splitSegments(LineSeg(_Pt0-vecDir*U(10e5),_Pt0+vecDir*U(10e5)), true);
				Point3d pts[0];
				for (int p=0;p<segs.length();p++) 
				{ 
					pts.append(segs[p].ptStart());
					pts.append(segs[p].ptEnd()); 
				}//next p
				
				Map m;
				m.setPoint3dArray("nodes", pts);
				m.setEntity("source", Entity());
				mapLocs.append(m);	

				continue;
			}
		// Global	
			//drawPlaneProfile(pp,0,(x+1), 80); //#func
			PLine rings[] = pp.allRings(j == 0, j == 1);
			for (int r = 0; r < rings.length(); r++)
			{
				PLine pl = rings[r];
				Point3d pts[] = pl.vertexPoints(true);
				
				if (pts.length() > 2)
				{
					pl.simplify();
					pl.reconstructArcs(dEps, 70);
				}
				
				PlaneProfile ppRing(cs);
				ppRing.joinRing(pl, _kAdd);
				pts = pl.vertexPoints(true);
				int num = pts.length();
				
				for (int p = 0; p < pts.length(); p++)
				{
					Point3d pt1 = pts[p];
					Point3d pt2 = pts[p < num - 1 ? p + 1 : 0];
					Point3d ptm = (pt1 + pt2) * .5;
					
					int bIsArc = (pl.closestPointTo(ptm) - ptm).length() > dEps;
					PLine plSeg(pt1, pt2);
	
					if (bIsArc)
					{
						// reconstruct the arc/circle
						PLine arc(vecZ);
						arc.addVertex(pt1);
						double d1 = pl.getDistAtPoint(pt1);
						if (abs(d1 - pl.length()) < dEps) d1 = 0;
						arc.addVertex(pt2, pl.getPointAtDist(d1 + dEps));
						if (arc.length() < dEps) { continue; }
						
						Point3d ptmx = arc.ptMid();//midpoint on arc
						Vector3d vecXS = arc.getTangentAtPoint(ptmx);
						Vector3d vecYS = vecXS.crossProduct(-vecZ);vecYS.normalize();
						if (ppRing.pointInProfile(ptmx + vecYS * dEps) == _kPointInProfile)
							vecYS *= -1;
						
						// calculate radius from circular segment
						Vector3d vecCen = ptm - ptmx;
						double h = vecCen.length();
						if (h < dEps)
						{
							continue;
						}
						double s = (pt2 - pt1).length();
						double radius = (4 * pow(h, 2) + pow(s, 2)) / (8 * h);
						vecCen.normalize();
						Point3d ptCen = ptmx + vecCen * radius;
						
						Point3d ptmx2 = ptCen + vecCen * radius;	//ptmx2.vis(6);
						int bIsCircle = (pl.closestPointTo(ptmx2) - ptmx2).length() < dEps;
						if (bIsCircle)
							arc.addVertex(pt1, - tan(45));
						plSeg = arc;
						ptCen.vis(p);
					}
			
			
					Vector3d vecXS = plSeg.getTangentAtPoint(plSeg.ptMid());			
					if (vecXS.length()<dEps){ continue;} // ignore very short segments
					vecXS.normalize();
					Vector3d vecYS = vecXS.crossProduct(-vecZ);vecYS.normalize();
					if (ppRing.pointInProfile(ptm+vecYS*dEps)==_kPointInProfile)
						vecYS *= -1;
	
					if (vecYS.dotProduct(vecPerp)<dEps)
					{ 
						continue;
					}
			
					vecYS.vis(ptm, 3);				
					plSeg.vis(p);
			
			
					Map m;
					m.setPLine("pline", plSeg);
					m.setEntity("source", Entity());
					mapLocs.append(m);
			
				}			
				
				//if (bDebug)drawPLine(pl,U(100)*(r+1),j, 60); //#func
				
			}			 
		}//next x
		
			

	}
}	
//endregion 	

//region Collect Dimpoints
	Point3d ptsX[0];
	for (int i=0;i<mapLocs.length();i++) 
	{ 
		Map m = mapLocs[i];
		Entity e = m.getEntity("source");
		Point3d pts[0];
		if (m.hasPLine("pline"))
		{ 
			PLine pl = m.getPLine("pline");
			pts = pl.vertexPoints(true);	
		}
		else if (m.hasPoint3dArray("nodes"))
			pts = m.getPoint3dArray("nodes");
		ptsX.append(pts);		 
	}//next i
//endregion 	



//region Snap Dimpoints
	Point3d ptsDim[0];	
	PlaneProfile ppSnap = ppShape;
	//ppSnap.unionWith(ppRef);
	ppSnap.removeAllOpeningRings();
	ppSnap.shrink(-.1 * textHeight);	

	ptsX = lnDir.orderPoints(ptsX);
	for (int i=0;i<ptsX.length();i++) 
	{ 
		Point3d& pt = ptsX[i];
		
		Point3d pts[] = Line(pt, -vecSide).orderPoints(ppSnap.intersectPoints(Plane(pt, vecDir), true, false));
		if (pts.length()>0)
			pt = pts.first();

		//dim.append(pt,"<>",(i==0 && nRefPointMode==1?" ":"<>")); // set first to blank if refpoint given
		ptsDim.append(pt);		//pt.vis(4);
	}//next i
	
	

//region OnInsert #3 Model insertion
	if(_bOnInsert)
	{
		_Pt0 = getPoint();
//		if (mapArgs.length()<1)
//		{ 
//			reportMessage(TN("|Could not find any geometry to place a dimension|"));	
//			if (!bDebug)eraseInstance();
//			return;
//		}
//		
//		
//		
//		mapArgs.setMap("Property[]", mapWithPropValues());
//		mapArgs.setVector3d("vecX", vecX);
//		mapArgs.setVector3d("vecY", vecY);
//		mapArgs.setVector3d("vecZ", vecZ);
//
//		mapArgs.setDouble("textHeight", textHeight);
//		mapArgs.setDouble("scale", dScale);
//		mapArgs.setString("dimStyle", sDimStyle);
//		mapArgs.setDouble("GraphicScale", dGraphicScale);
//		mapArgs.setDouble("unitScale", dUnitScale,_kNoUnit);
//		mapArgs.setDouble("leaderLength", dLeaderLength);
//		mapArgs.setString("format", sFormat);
//		mapArgs.setString("dimMode", sMode);
//
//		mapArgs.setPlaneProfile("shape", ppShape);
//
//
//	//region Show Jig
//		String prompt1 = T("|Pick location [Diametric/GraphicScale]|");///All/TextLocation/textHeight/GraphicScale
//		String prompt2 = T("|Pick location [Radial/GraphicScale]|"); //All/TextLocation/textHeight/GraphicScale
//		PrPoint ssP(bIsRadial?prompt1:prompt2); 
//		ssP.setSnapMode(TRUE, 0); // turn off all snaps
//	    int nGoJig = -1;
//	    while (nGoJig != _kOk && nGoJig != _kNone)
//	    {
//	        nGoJig = ssP.goJig(kJigLocation, mapArgs); 
//	        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
//	        
//	        if (nGoJig == _kOk)
//	        {
//	            _Pt0 = ssP.value(); //retrieve the selected point
//	        }
//	        else if (nGoJig == _kKeyWord)
//	        { 
//	        	int key = ssP.keywordIndex();
//	            if (key == 0) // Diamtric/Radial
//	            {
//	            	bIsRadial = sMode.find(tRadial, 0, false) >- 1;
//	            	sMode.set(bIsRadial ?tDiametric:tRadial);
//	            	mapArgs.setString("dimMode", sMode);
//	            	
//	            	ssP = PrPoint(bIsRadial ? prompt2 : prompt1);
//	            }
//	            else if (key == 1) // DimScale
//	            {
//	            	double d = getDouble(T("|Enter new scale value| (") + dGraphicScale + ")");
//	            	if (d>0)
//	            	{ 
//	            		dGraphicScale.set(d);
//	            		mapArgs.setDouble("GraphicScale", dGraphicScale);
//	            	}
//	            }
//	        }
//	        else if (nGoJig == _kCancel)
//	        { 
//	            eraseInstance(); // do not insert this instance
//	            return; 
//	        }
//	    }			
//	//End Show Jig//endregion 

		return;
	}			
//OnInsert #3 //endregion 









//endregion 


//region Publish sequence data and finaly draw dim
{ 
	Map mapSeq;
	mapSeq.setVector3d("vecSide", vecSide);
	mapSeq.setVector3d("vecZ", vecZ);
	mapSeq.setString("userID", viewUserId);
	mapSeq.setInt("Sequence", nSequence);
	mapSeq.setPoint3dArray("ptsDim", ptsDim);
	//mapSeq.setPlaneProfile("ppView", ppView);
	//mapSeq.setEntityArray(ents, false, "Entity[]", "", "Entity");
	
	PlaneProfile ppT(cs);
//	PLine plines[] = dim.getTextAreas(dp);
//	for (int i=0;i<plines.length();i++) 
//		ppT.joinRing(plines[i],_kAdd); 
//	ppT.joinRing(plBoxLine,_kAdd);	
//	ppT.shrink(-textHeight*.25);
	//ppT.vis(2);
 	mapSeq.setPlaneProfile("TextArea", ppT);
	_ThisInst.setSubMapX("Sequencing", mapSeq);	

	mapDrawDim.setInt("deltaOnTop", vecSide.dotProduct(vecPerp)<0?bDeltaOnTop:!bDeltaOnTop);
	drawDim(_Pt0, ptsDim,vecDir, vecPerp, vecSide,mapDrawDim);

}
//endregion 





//region TRIGGER
	
	
//region Trigger Rotate90
	String sTriggerRotateAlignment = T("|Rotate 90°|");
	addRecalcTrigger(_kContextRoot, sTriggerRotateAlignment);
	if (_bOnRecalc && _kExecuteKey==sTriggerRotateAlignment)
	{
		_Map.setVector3d("vecDir", vecPerp);
		setExecutionLoops(2);
		return;
	}//endregion	
	
//region Trigger Copy
	String sTriggerCopy = T("|Copy Dimline|");
	addRecalcTrigger(_kContextRoot, sTriggerCopy );
	if (_bOnRecalc && _kExecuteKey==sTriggerCopy)
	{
		Vector3d vecDirNew = vecDir;
		Vector3d vecPerpNew = vecPerp;	
	
	//region Show Jig
		PrPoint ssP(T("|Pick point [Rotate 90°]|"), _Pt0);
	    Map mapArgs = mapDrawDim;

		mapArgs.setPoint3dArray("pts", ptsDim);
		mapArgs.setPlaneProfile("Shadow", ppShape);
//		mapArgs.setPoint3d("ptRef", _Pt0);
//		//mapArgs.setPoint3d("pt1", pt1);
		mapArgs.setVector3d("vecDir", vecDir);
		mapArgs.setVector3d("vecSide", vecSide);
//		mapArgs.setVector3d("vecZ", vecZ);
//		mapArgs.setString("dimStyle", sDimStyle);
//		mapArgs.setDouble("textHeight", dTextHeight);
//		//mapArgs.setDouble("scale", dScale);		
//		mapArgs.setInt("chainMode", nChainMode);
//		mapArgs.setInt("deltaMode", nDeltaMode);
		mapArgs.setInt(kDeltaOnTop, vecSide.dotProduct(vecPerp)<0?bDeltaOnTop:!bDeltaOnTop);
		//mapArgs.setString("text", text);
	
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigCopy, mapArgs); 
	
	        if (nGoJig == _kOk)
	        {
	            Point3d ptPick = ssP.value(); //retrieve the selected point
	            
	        // create TSL
	        	TslInst tslNew;
	        	Point3d ptsTsl[] = {ptPick};
	     
	        	int nProps[]={nSequence};
	        	double dProps[]={dTextHeight};
	        	String sProps[]={sPainter,sPointMode,sDisplayMode,sRefPainter,sRefPointMode,sDimStyle,sFormat,sStereotype};
	        	Map mapTsl = _Map;	
	        	mapTsl.setVector3d("vecDir", vecDirNew);
	        	mapTsl.removeAt("vecOrg", true);
	        	tslNew.dbCreate(scriptName() , vecDirNew ,vecPerpNew,_GenBeam, _Entity, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);			       
				
				if (tslNew.bIsValid())
				{
					tslNew.setColor(nColor);
					tslNew.transformBy(Vector3d(0,0,0));
				}
			}
	        else if (nGoJig == _kKeyWord)
	        { 
	            if (ssP.keywordIndex() == 0)
	            { 
	            	vecDirNew = vecPerpNew;
	            	vecPerpNew = vecDirNew.crossProduct(-vecZ);
	            	mapArgs.setVector3d("vecDir", vecDirNew);
	            }
	        }
	        else if (nGoJig == _kCancel)
	        { 
	            break;
	        }
	    }			
	//End Show Jig//endregion 
	
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger DeltaOnTop
	String sTriggerDeltaOnTop = T("|Swap Delta/Chain|");
	addRecalcTrigger(_kContextRoot, sTriggerDeltaOnTop );
	if (_bOnRecalc && _kExecuteKey==sTriggerDeltaOnTop)
	{
		_Map.setInt(kDeltaOnTop,!bDeltaOnTop);		
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger PurgeDimlines #PD
	String sTriggerPurgeDimlines = T("|Purge Dimlines|");
	if (page.bIsValid())addRecalcTrigger(_kContextRoot, sTriggerPurgeDimlines );
	if (_bOnRecalc && _kExecuteKey==sTriggerPurgeDimlines)
	{
	//region Collect dimlines attached to this multipage
		Entity ents[]= Group().collectEntities(true, TslInst(), _kModelSpace);
		TslInst tslDims[0];
		
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t= (TslInst)ents[i];
			if (t.bIsValid() && t.scriptName().makeLower() == (bDebug?"dimlinex":scriptName().makeLower()) && t.entity().find(page)>-1)
			{				
				tslDims.append(t);
			}
		}//next i	
	//endregion 	
		
	//region Collect variations of vecSide
		Vector3d vecSides[0];
		for (int i=0;i<tslDims.length();i++) 
		{ 
			TslInst& t= tslDims[i];
			Map m = t.subMapX("Sequencing");	
			Vector3d vecSide = m.getVector3d("vecSide");

			int n=-1;
			for (int j=0;j<vecSides.length();j++) 
			{ 
				if (vecSide.isParallelTo(vecSides[j]))
				{
					n = j;
					break;; 
				}	 
			}//next j
			if (n<0)
			{
				vecSides.append(vecSide);
				n = vecSides.length() - 1;
			}
		}//next i		
	//endregion 	
		
	//region Collect duplicates of dimlines per side
		if (bDebug)reportNotice("\n" + _ThisInst.handle() +"runs a test against duplicates ("+ tslDims.length() +") directions ("+vecSides.length()+")");
	
		TslInst duplicates[0];
		for (int v=0;v<vecSides.length();v++) 
		{ 
			Vector3d vecRead = vecSides[v];
			if (vecRead.isParallelTo(_XW))vecRead = -_XW;
			else if (vecRead.isParallelTo(_YW))vecRead = _YW;
			else if (vecRead.dotProduct(_YW))vecRead *=-1;

		//region Collect dimlines per read direction
			TslInst tsls[0];
			String tags[0];
			for (int i = 0; i < tslDims.length(); i++)
			{
				TslInst& t = tslDims[i];
				Map m = t.subMapX("Sequencing");
				Vector3d vecSide = m.getVector3d("vecSide");
				Point3d ptMid =  m.getPlaneProfile("ppView").ptMid();
				//PlaneProfile pp = 
				if (vecSide.isParallelTo(vecRead))
				{				
					double d = vecRead.dotProduct(tslDims[i].ptOrg() - ptMid);
					m.setString("isPos", d > dEps ? "A" : "B"); // prioritize positive values
					m.setDouble("midDist", abs(d));
					
					String tag = _ThisInst.formatObject("@(userID)_@(isPos)_@(midDist:RL0:PL10;0)", m);
					tags.append(tag);
					tsls.append(t);
				}
			}
			
			if (bDebug)reportNotice("\ntesting " + tslDims.length() + " against side " + vecRead);
			
			
		// order by vecRead
			for (int i=0;i<tsls.length();i++) 
				for (int j=0;j<tsls.length()-1;j++) 
				{
					double d1 = vecRead.dotProduct(tsls[j].ptOrg() - _PtW);
					double d2 = vecRead.dotProduct(tsls[j+1].ptOrg() - _PtW);
					
					if (tags[j]>tags[j+1])
					{
						tsls.swap(j, j + 1);
						tags.swap(j, j + 1);
					}
				}
			

			if (bDebug)
			{ 
				for (int i=0;i<tsls.length();i++) 
					vecRead.vis(tsls[i].ptOrg(),i+1); 
				reportNotice("\n	" + tsls.length() +" parallel to " + vecRead);				
			}				
		//endregion 	
			
		//region Find duplicates
			int cnt, nMax = tsls.length() - 1;
			while(tsls.length()>1 && cnt<nMax)
			{ 
				Vector3d vecXRead = vecRead.crossProduct(-vecZ);
				TslInst tsl0 = tsls.first();
				if (bDebug)reportNotice("\n	searching duplicates of " + tsl0.handle());
				
				Line ln(tsl0.ptOrg(), vecXRead);
				Point3d ptsRef[] = tsls.first().subMapX("Sequencing").getPoint3dArray("ptsDim");
				ptsRef = ln.projectPoints(ln.orderPoints(ptsRef, dEps));

				int numRef = ptsRef.length();
				
				for (int i=tsls.length()-1; i>0 ; i--) 
				{ 
					TslInst& t = tsls[i];
					Point3d ptsD[] = t.subMapX("Sequencing").getPoint3dArray("ptsDim");
					ptsD = ln.projectPoints(ln.orderPoints(ptsD, dEps));

					int numD = ptsD.length();
					if (numD==numRef)
					{ 
						int bOk;
						for (int p=0;p<ptsRef.length();p++) 
						{ 
							
							if ((ptsRef[p]-ptsD[p]).length()>dEps)
							{
								bOk = true;
								break;
							}							
						}
						if (!bOk)
						{ 
							if (bDebug)reportNotice("\n		 duplicate " + t.handle());
							
						// remove from list of all tsls of this page	
							int n = tslDims.find(t);							
							if (n>-1)
								tslDims.removeAt(n);
							
							PLine pl (ptsD.first(), ptsD.last());
							pl.transformBy(vecRead * vecRead.dotProduct(t.ptOrg() - ptsD.first()));
							pl.vis(1);
							duplicates.append(t); 
							vecRead.vis(pl.ptStart() ,1);
							tsls.removeAt(i);	
						}
					}	
				}
				
				//reportNotice("\n	duplicates " + duplicates.length());


			// remove from list of all tsls of this page	
				int n = tslDims.find(tsl0);							
				if (n>-1)
					tslDims.removeAt(n);

				n = tsls.find(tsl0);							
				if (n>-1)
					tsls.removeAt(n);
				PLine(ptsRef.first(), ptsRef.last()).vis(3);
				vecRead.vis(ptsRef.first(),3);
		
				cnt++;
			}//next x				
		//endregion 

		}//next v
			
	//endregion 	

	//region Remove Duplicates
		if(duplicates.length()>0)
			reportMessage("\n" + page.handle() + ": "+ T("|Purging redundant dimlines| (") + duplicates.length()+ ")");

		for (int i=duplicates.length()-1; i>=0 ; i--) 
		{ 
			TslInst& t = duplicates[i];
			if (t==_ThisInst)// wait killing myself
			{ 
				continue;
			}
			if (t.bIsValid())
				t.dbErase();
		}//next i
		if (duplicates.find(_ThisInst)>-1)
		{ 
			eraseInstance();
			return;
		}
	
	//endregion 

		setExecutionLoops(2);
		return;
	}//endregion	

//endregion //END Trigger		
	




	
	
	
	
	if (bDebug)dp.draw(scriptName(), ptOrg, vecX, vecY, 1,0);
















#End
#BeginThumbnail


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="1127" />
        <int nm="BreakPoint" vl="484" />
        <int nm="BreakPoint" vl="1358" />
        <int nm="BreakPoint" vl="1490" />
        <int nm="BreakPoint" vl="1463" />
        <int nm="BreakPoint" vl="1467" />
        <int nm="BreakPoint" vl="1732" />
        <int nm="BreakPoint" vl="1751" />
        <int nm="BreakPoint" vl="1747" />
        <int nm="BreakPoint" vl="1774" />
        <int nm="BreakPoint" vl="480" />
        <int nm="BreakPoint" vl="90" />
        <int nm="BreakPoint" vl="411" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18920" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="5/8/2023 3:04:58 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="ss" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="4/21/2023 12:40:13 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End