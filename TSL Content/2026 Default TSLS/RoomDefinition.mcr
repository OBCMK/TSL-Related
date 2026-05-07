#Version 8
#BeginDescription
This tsl creates architectural rooms based on walls, roofs and polylines

#Versions
Version 0.6 27.04.2023 HSB-18580 wall override prepared , Author Thorsten Huck , Author Thorsten Huck
Version 0.5 26.04.2023 HSB-18580 simplified wall solids improved , Author Thorsten Huck
Version 0.4 25.04.2023 HSB-18580 wall areas added , Author Thorsten Huck
Version 0.3 24.03.2023 HSB-18394 initial beta , Author Thorsten Huck



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 6
#KeyWords 
#BeginContents
//region Part #1

//region Part #1a	

//region <History>
// #Versions
// 0.6 27.04.2023 HSB-18580 wall override prepared , Author Thorsten Huck , Author Thorsten Huck
// 0.5 26.04.2023 HSB-18580 simplified wall solids improved , Author Thorsten Huck
// 0.4 25.04.2023 HSB-18580 wall areas added , Author Thorsten Huck
// 0.3 24.03.2023 HSB-18394 initial beta , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities wall elements.
/// </insert>

// <summary Lang=en>
// This tsl creates architectural rooms based on walls, roofs and polylines
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "RoomDefinition")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion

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
	Vector3d vecRead = 5 * vecYView - vecXView;
	double dViewHeight = getViewHeight();
	
	String tDefaultEntry = T("<|Default|>");
	String tDisabledEntry = T("<|Disabled|>");
	String kColor = "Color", kTextHeight = "TextHeight", kDimStyle = "DimStyle", 
		kTransparency = "Transparency", kDispRep = "DispRep", kPropSet = "PropSet", kFormat = "Format", 
		kIgnoreOpeningArea = "IgnoreOpeningArea";

	int nMode = _Map.getInt("mode");
	double dIgnoreOpeningArea = 2.3;
	int ncGros=20, ncNet = 93;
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
	PLine getSegmentPLine(PLine plShape, Point3d pt1, Point3d pt2)
	{ 
		CoordSys cs = plShape.coordSys();
		Vector3d vecZ = cs.vecZ();
		
		
		Point3d ptm =(pt1 + pt2) * .5;
		Vector3d vecXS = pt2 - pt1; vecXS.normalize();
		Vector3d vecYS = vecXS.crossProduct(vecZ);
		
		if (plShape.isClosed())
		{ 
			PlaneProfile pp(cs);
			pp.joinRing(plShape, _kAdd);
			if (pp.pointInProfile(ptm + vecYS * dEps) == _kPointInProfile)
				vecYS *= -1;
		}

		PLine pl(vecZ);
		pl.addVertex(pt1);
		int isArc;
		if (plShape.isOn(ptm))
		{ 
			pl.addVertex(pt2);
		}
		else
		{ 
			isArc = true;
			double d = plShape.getDistAtPoint(pt1);
			if (d==plShape.length())d=0;
			d+= dEps;
			pl.addVertex(pt2, plShape.getPointAtDist(d));
		}
		Point3d ptmx = pl.ptMid();		
		
		return pl;
	}
	
	//region Get a partial pline from a given polyline
	PLine getPartialPLine(PLine plRef, Point3d pts[])
	{ 
		plRef.simplify();
		Vector3d vecZ = plRef.coordSys().vecZ();
		int isClosed = plRef.isClosed();
		for (int i=0;i<pts.length();i++) 
			pts[i]=plRef.closestPointTo(pts[i]);		
		
		PLine plPath;
		
	// start and end are coincident or not enough gris returns input path	
		if((pts.length()>1 && (pts.first()-pts.last()).length()<dEps) || pts.length()<2)
		{ 
			plPath = plRef;
		}
	//region Rebuild a new pline starting at first point
		else
		{ 
			Point3d ptsRef[] = plRef.vertexPoints(true);
			
		// find next vertex
			double d0 = plRef.getDistAtPoint(pts[0]);
			int num=ptsRef.length(),n;
			for (int i=0;i<num;i++) 
			{ 
				double di = plRef.getDistAtPoint(ptsRef[i]);
				if (di>d0)
				{ 
					n = i;
					break;
				}	 
			}//next i	
			
		//build new
			PLine plNew(vecZ);
			Point3d pt1 = pts.first();
			plNew.addVertex(pts.first());
			for (int i=0;i<num;i++) 
			{ 
				Point3d pt2 = ptsRef[n];
				Point3d ptm = (pt1 + pt2) * .5;
				int isArc = !plRef.isOn(ptm);
				
				double d1 = plRef.getDistAtPoint(pt1);
				double d2 = plRef.getDistAtPoint(pt2);
				
				if (d2 <= dEps)d2 = plRef.length();
				Point3d ptmx = plRef.getPointAtDist((d1 + d2) * .5);
				if (isArc)
					plNew.addVertex(pt2, ptmx);
				else
					plNew.addVertex(pt2);
				n++;
				if (n >= num)n = 0;
				pt1 = pt2;
				//plNew.vis(i);
				
			// close
				if (isClosed && i==num-1)
				{ 
					pt2 = pts.first();
					ptm = (pt1 + pt2) * .5;
					isArc = !plRef.isOn(ptm);
					
					d2 = plRef.getDistAtPoint(pt2);
					if (d2 <= dEps)d2 = plRef.length();
					ptmx = plRef.getPointAtDist((d1 + d0) * .5);
					if (isArc)
					{
						plNew.addVertex(pt2, ptmx);
						plNew.close();
					}
					else
						plNew.close();			
				}	 
			}//next i
					
		//region distinguish direction by first two points
			d0 = plNew.getDistAtPoint(pts[0]);
			double d1 = plNew.getDistAtPoint(pts[1]);
			double dMax = plNew.length();
	
			int isReverse;
			double d01 = d0<d1? d1-d0: dMax-d0+d1;
			if(d01>.5*dMax)
				isReverse = true;
			if (isReverse)
				plNew.reverse();	
			
			Point3d ptsNew[] = plNew.vertexPoints(false);
		//endregion 		
		
		//region get path
			if ((pts.first()-pts.last()).length()<dEps)
				plPath = plNew;
			pt1 = ptsNew.first();
			
			d1 = plNew.getDistAtPoint(pt1);
			plPath.addVertex(pt1);
			n = 1;
			for (int p=1;p<pts.length();p++) 
			{ 
				d0 = plNew.getDistAtPoint(pts[p]);
				if (d0<plPath.length()) // this grip is already on the path
				{ 
					continue;
				}
				for (int i=n;i<ptsNew.length();i++)
				{ 
					int bBreak;
					Point3d pt2 = ptsNew[i];		//pt2.vis(1);
					double d2 = plNew.getDistAtPoint(pt2);
					if (d2 == 0)d2 = plNew.length();
					if (abs(d2-d0)<dEps || d2>d0)
					{
						pt2 = pts[p];   			//pt2.vis(3);
						d2 = plNew.getDistAtPoint(pt2);
						bBreak = true;
					}
			 
					Point3d ptm = (pt1 + pt2) * .5;
					int isArc = !plNew.isOn(ptm);
					Point3d ptmx = plNew.getPointAtDist((d1 + d2) * .5);
					if (isArc)
						plPath.addVertex(pt2, ptmx);
					else
						plPath.addVertex(pt2);			
	
					pt1 = pt2;
					d1 = plNew.getDistAtPoint(pt1);
					if (bBreak)
					{ 
						n = i;
						break;
					}
				} 
				
			}//next p
		//endregion 		
		
			plPath.simplify();	
		}					
	//endregion 
		return plPath;
	}

			
	//endregion 

//endregion

//endregion // END Part #1a

//region JIGs

// Jig Override
	String kJigAddOverride = "JigAddOverride"; //#AW
	if (_bOnJig && _kExecuteKey==kJigAddOverride) 
	{
		
	//region Get args and declare display
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		
	    PlaneProfile pp;
	    if (_Map.hasPlaneProfile("pp"))
	    	pp = _Map.getPlaneProfile("pp");
		else
		{
			reportMessage("\nerror " + kJigAddOverride);
			return;
		}
		
		CoordSys cs = pp.coordSys();
		Vector3d vecZ = cs.vecZ();
		Line(ptJig, _ZW).hasIntersection(Plane(cs.ptOrg(), vecZ), ptJig);
		
		Point3d pts[] = _Map.getPoint3dArray("pts");
		PLine plRef= _Map.getPLine("plRef");

	    Display dp(-1);
	    String sDispReps[] = _ThisInst.dispRepNames();
	    for (int i=0;i<sDispReps.length();i++) 
	    	dp.showInDispRep(sDispReps[i]); 
	    dp.trueColor(lightblue);			
	//endregion 	

	//region Show potential rings
		if (pts.length()<1)
		{ 
			PLine rings[] = pp.allRings(true, true);
			if (rings.length()<1){ return;}	
			
		    double dMin = U(10e6);
		    int n;
		    for (int i=0;i<rings.length();i++) 
		    { 
		    	double d = (rings[i].closestPointTo(ptJig)-ptJig).length();
		    	if (d<dMin)
		    	{ 
		    		dMin = d;
		    		n = i;
		    	}	    	 
		    }//next i			

		    for (int i=0;i<rings.length();i++)
		    { 
		    	dp.trueColor(n==i?darkyellow:lightblue);
		    	dp.draw(rings[i]);
		    }
			plRef = rings[n];
		}
	//endregion 

	//region Show selected ring
		else
		{ 
			dp.trueColor(darkyellow);
	    	dp.draw(plRef);

	    	
	    	for (int i=0;i<pts.length();i++) 
	    		pts[i]=plRef.closestPointTo(pts[i]); 
	    	pts.append(plRef.closestPointTo(ptJig));
	    	
			PLine plPath = getPartialPLine(plRef, pts);
	    	
	    	if (plPath.length()>U(5))
	    	{ 
	    		int r = 255;
	    		for (int i=0;i<5;i++) 
	    		{ 
	    			dp.trueColor(rgb(r, 255, 255), i*20);
	    			
	    			PLine pl1 = plPath;
	    			pl1.offset(-i * U(.2));
	    			dp.draw(pl1);
	    			
	    			PLine pl2 = plPath;
	    			pl2.offset(i * U(.2));
	    			dp.draw(pl2);

	    			r -= 51;
	    		}//next i
	    	}
	    	else
	    	{ 
		    	dp.trueColor(red,0);
		    	dp.draw(plPath);	    		
	    	}

	    	
	    	
	    	
		}
	//endregion 

	    return;
	}
//endregion 


//endregion 

//region Part #1b
	
//region DialogMode
	int nDialogMode = _Map.getInt("DialogMode");
	if (nDialogMode>0)
	{ 
		if (nDialogMode == 1) // specify index when triggered to get different dialogs
		{
			setOPMKey("Settings");	
			Map mapAdd = _Map.getMap("Add");
			
		category = T("|Property Set|");
			String sPropSetName=T("|Set|");
			String sPropSets[] = _ThisInst.availablePropSetNames().sorted();
			sPropSets.insertAt(0, tDisabledEntry);
			PropString sPropSet(nStringIndex++, sPropSets, sPropSetName);	
			sPropSet.setDescription(T("|Defines the PropSet|"));
			sPropSet.setCategory(category);


		category = T("|Display| 1");
			String sDispReps[] = _ThisInst.dispRepNames().sorted();
			sDispReps.insertAt(0, tDisabledEntry);		
		
			String sFormat1Name=T("|Format|");	
			PropString sFormat1(nStringIndex++, "", sFormat1Name);	
			sFormat1.setDescription(T("|Defines the format|"));
			sFormat1.setCategory(category);
			sFormat1.setDefinesFormatting("TslInst", mapAdd);
		
			String sDispRep1Name=T("|Display Set|");
			PropString sDispRep1(nStringIndex++, sDispReps, sDispRep1Name);	
			sDispRep1.setDescription(T("|Defines the display representation|"));
			sDispRep1.setCategory(category);
		
			String sTransparency1Name=T("|Transparency|");	
			PropInt nTransparency1(nIntIndex++, 0, sTransparency1Name);	
			nTransparency1.setDescription(T("|Defines the transparency of the areas|"));
			nTransparency1.setCategory(category);

			String sDimStyle1Name=T("|DimStyle|");	
			PropString sDimStyle1(nStringIndex++, _DimStyles.sorted(), sDimStyle1Name);	
			sDimStyle1.setDescription(T("|Defines the DimStyle|"));
			sDimStyle1.setCategory(category);
			
			String sTextHeight1Name=T("|Text Height|");	
			PropDouble dTextHeight1(nDoubleIndex++, U(100), sTextHeight1Name);	
			dTextHeight1.setDescription(T("|Defines the text height|") + T("|0 = byDimStyle|"));
			dTextHeight1.setCategory(category);

			String sColor1Name=T("|Color|");	
			PropInt nColor1(nIntIndex++, 255, sColor1Name);	
			nColor1.setDescription(T("|Defines the text color|"));
			nColor1.setCategory(category);				
			
		category = T("|Display| 2");
			String sFormat2Name=T("|Format| 2");	
			PropString sFormat2(nStringIndex++, "", sFormat1Name);	
			sFormat2.setDescription(T("|Defines the format|"));
			sFormat2.setCategory(category);
			sFormat2.setDefinesFormatting("TslInst", mapAdd);		
			
			String sDispRep2Name=T("|Display Set| 2");
			PropString sDispRep2(nStringIndex++, sDispReps, sDispRep2Name);	
			sDispRep2.setDescription(T("|Defines the display representation|"));
			sDispRep2.setCategory(category);
		
			String sTransparency2Name=T("|Transparency| 2");	
			PropInt nTransparency2(nIntIndex++, 0, sTransparency2Name);	
			nTransparency2.setDescription(T("|Defines the transparency of the areas|"));
			nTransparency2.setCategory(category);

			String sDimStyle2Name=T("|DimStyle| 2");	
			PropString sDimStyle2(nStringIndex++, _DimStyles.sorted(), sDimStyle2Name);	
			sDimStyle2.setDescription(T("|Defines the DimStyle|"));
			sDimStyle2.setCategory(category);
			
			String sTextHeight2Name=T("|Text Height| 2");	
			PropDouble dTextHeight2(nDoubleIndex++, U(100), sTextHeight1Name);	
			dTextHeight2.setDescription(T("|Defines the text height|") + T("|0 = byDimStyle|"));
			dTextHeight2.setCategory(category);

			String sColor2Name=T("|Color|");	
			PropInt nColor2(nIntIndex++, 255, sColor2Name);	
			nColor2.setDescription(T("|Defines the text color|"));
			nColor2.setCategory(category);				
				
		category = T("|Wall Areas|");
			String sIgnoreOpeningName=T("|Ignore Opening Area|");	
			PropDouble dIgnoreOpening(nDoubleIndex++, 2.3, sIgnoreOpeningName, _kNoUnit);	
			dIgnoreOpening.setDescription(T("|Defines the area to which openings will be ignored for wall area calculation|"));
			dIgnoreOpening.setCategory(category);
			
//			String sNameName=T("|Name|");	
//			PropString sName(nStringIndex++, T("|Name|"), sNameName);	
//			sName.setDescription(T("|Defines the Name|"));
//			sName.setCategory(category);		
//		
		




		}			
		return;		
	}
//End DialogMode//endregion

//region SETTINGS

//region Settings
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sPathGeneral = _kPathHsbInstall+"\\Content\\General\\TSL\\"+sFolder+"\\";	
	String sFileName ="RoomDefinition";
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
	
//Read Settings
	double dTextHeight1, dTextHeight2;
	String sDispRep1=tDisabledEntry,sDispRep2=tDisabledEntry, 
		sDimStyle1 = _DimStyles.first(),
		sDimStyle2	= _DimStyles.first(),sPropSet = tDisabledEntry;
	int nc = 255, nt = 80;
	int nColor1=nc, nColor2=nc, nTransparency1=nt,nTransparency2;

	String sFormat1 = "@(Name:D\"Room\")" + "\\P" + T("|Area| @(FloorArea:D)") +  
		"\\P" + T("|Cubature| @(Cubature:D:CU;m:RL1)m3") ;
	String sFormat2 = "@(Name:D\"Room\")" ;


	String sAvailablePropSetNames[] = _ThisInst.availablePropSetNames();
	
	{
		String k;
	
		Map m= mapSetting;//.getMap("SubNode[]");
		k=kPropSet;				if (m.hasString(k))	sPropSet = m.getString(k);

		k=kDispRep+"1";			if (m.hasString(k))	sDispRep1 = m.getString(k);
		k=kDispRep+"2";			if (m.hasString(k))	sDispRep2 = m.getString(k);
		
		k="Format1";			if (m.hasString(k))	sFormat1 = m.getString(k);
		k="Format2";			if (m.hasString(k))	sFormat2 = m.getString(k);
		
		k=kDimStyle+"1";		if (m.hasString(k))	sDimStyle1 = m.getString(k);
		k=kDimStyle+"2";		if (m.hasString(k))	sDimStyle2 = m.getString(k);

		k=kTextHeight+"1";		
		if (m.hasDouble(k))	
		{
			dTextHeight1 = m.getDouble(k);
		}
		k=kTextHeight+"2";		if (m.hasDouble(k))	dTextHeight2 = m.getDouble(k);

		k=kColor+"1";			if (m.hasInt(k))	nColor1 = m.getInt(k);
		k=kColor+"2";			if (m.hasInt(k))	nColor2 = m.getInt(k);
		k=kTransparency+"1";	if (m.hasInt(k))	nTransparency1 = m.getInt(k);
		k=kTransparency+"2";	if (m.hasInt(k))	nTransparency2 = m.getInt(k);
		
		if (sAvailablePropSetNames.findNoCase(sPropSet,-1)<0)
			sPropSet = tDisabledEntry;
	
	
		k=kIgnoreOpeningArea;		if (m.hasDouble(k))	dIgnoreOpeningArea = m.getDouble(k);
	
//		k=kTextHeight;				if (m.hasDouble(k))	dTextHeight1 = m.getDouble(k);
//		k=kDispRep;					if (m.hasString(k))	sDispRep1 = m.getString(k);
//		k=kDimStyle;				if (m.hasString(k))	sDimStyle = m.getString(k);
//		k=kColor;					if (m.hasInt(k))	nc = m.getInt(k);
//		k=kTransparency;			if (m.hasInt(k))	nt = m.getInt(k);
		
	}

//End SETTINGS//endregion	

//region Painters

// Get or create default painter definition
	String sPainterCollection = "Raum\\";
	PainterDefinition pds[0];
	String sPainterFW = "Vorwand";
	String sPDFrontWall = sPainterCollection + sPainterFW;
	PainterDefinition pdFrontWall(sPDFrontWall);	
	if (!pdFrontWall.bIsValid())
	{ 
		pdFrontWall.dbCreate();
		if (pdFrontWall.bIsValid())
		{ 
			pdFrontWall.setType("ElementWallStickFrame");
			pdFrontWall.setFilter("StartsWith(ElementType,'O') or StartsWith(ElementType,'P')");
			pdFrontWall.setFormat("@(GroupLevel2)");
			pds.append(pdFrontWall);
		}
	}	
	else
		pds.append(pdFrontWall);
	
	String sPainterExt = "Aussenwand";
	String sPDExt = sPainterCollection + sPainterExt;
	PainterDefinition pdExt(sPDExt);	
	if (!pdExt.bIsValid())
	{ 
		pdExt.dbCreate();
		if (pdExt.bIsValid())
		{ 
			pdExt.setType("ElementWallStickFrame");	
			pdExt.setFilter("!StartsWith(ElementType,'O') and !StartsWith(ElementType,'P') and Exposed = 'true'");
			pdExt.setFormat("@(GroupLevel2)");
			pds.append(pdExt);
		}
	}	
	else
		pds.append(pdExt);
		
	String sPainterInterior = "Innenwand";
	String sPDInterior = sPainterCollection + sPainterInterior;
	PainterDefinition pdInterior(sPDInterior);	
	if (!pdInterior.bIsValid())
	{ 
		pdInterior.dbCreate();
		if (pdInterior.bIsValid())
		{ 
			pdInterior.setType("ElementWallStickFrame");
			pdInterior.setFilter("!StartsWith(ElementType,'O') and !StartsWith(ElementType,'P') and Exposed = 'false'");
			pdInterior.setFormat("@(GroupLevel2)");
			pds.append(pdInterior);
		}
	}
	else
		pds.append(pdInterior);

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
	//sPainters.insertAt(0, tDefaultEntry);

	
	String sPainterDef = bFullPainterPath ? sPainterFW : sPainterCollection + sPainterFW;
	PainterDefinition pd(sPainterDef);

//endregion

//region Properties
	int nProps[]={};			double dProps[]={};				String sProps[]={};

category = T("|Geometry|");
	String sBaseHeightName=T("|Base Height|");	
	PropDouble dBaseHeight(nDoubleIndex++, U(0), sBaseHeightName);	
	dBaseHeight.setDescription(T("|Defines the base height of the room relative to the floor level.|"));
	dBaseHeight.setCategory(category);
	dProps.append(dBaseHeight);
	
	String sMaxHeightName=T("|Max Height|");	
	PropDouble dMaxHeight(nDoubleIndex++, U(0), sMaxHeightName);	
	dMaxHeight.setDescription(T("|Defines the maximal height of the room.|") + T("|0 = highest wall or bySlab|"));
	dMaxHeight.setCategory(category);
	dProps.append(dMaxHeight);
	
	String sFloorStructureName=T("|Floor Structure|");	
	PropDouble dFloorStructure(nDoubleIndex++, U(200), sFloorStructureName);	
	dFloorStructure.setDescription(T("|Defines the thickness of the floor structure|"));
	dFloorStructure.setCategory(category);
	dProps.append(dFloorStructure);
	
	
//End Properties//endregion 

//region Display
	Display dpPlan(nColor1), dpModel(nColor1),dpPlan2(nColor2), dpModel2(nColor2);
	double textHeight1 = dTextHeight1>0?dTextHeight1:U(100);
	double textHeight2 = dTextHeight2>0?dTextHeight2:U(100);
	int bHasMultiDispRep = sDispRep1 != sDispRep2 && sDispRep1 != tDisabledEntry && sDispRep2 != tDisabledEntry;

	dpPlan.dimStyle(sDimStyle1);
	if (textHeight1>0)dpPlan.textHeight(textHeight1);	
	dpPlan.addViewDirection(_ZW);
	
	dpModel.dimStyle(sDimStyle1);
	if (textHeight2>0)dpModel.textHeight(textHeight2);
	dpModel.addHideDirection(_ZW);
	if (sDispRep1 != tDisabledEntry) 
	{
		dpPlan.showInDispRep(sDispRep1);
		dpModel.showInDispRep(sDispRep1);		
	}
	

	dpPlan2.dimStyle(sDimStyle2);
	if (dTextHeight2>0)dpPlan2.textHeight(dTextHeight2);	
	dpPlan2.addViewDirection(_ZW);
	
	dpModel2.dimStyle(sDimStyle2);
	if (dTextHeight2>0)dpModel2.textHeight(dTextHeight2);
	dpModel2.addHideDirection(_ZW);
	if (sDispRep2 != tDisabledEntry) 
	{
		dpPlan2.showInDispRep(sDispRep2);
		dpModel2.showInDispRep(sDispRep2);		
	}
	
	
//endregion 

//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
			showDialog();
		
	// prompt for entities
		PrEntity ssE(T("|Select entities|"), ElementWallSF());
		if (ssE.go())
			_Element.append(ssE.elementSet());
			
		
		_Pt0 = getPoint();
		_Map.setInt("mode", 1);
		
		return;
	}			
//endregion 

	ERoofPlane erpAll[0];
	{
		Entity ents[] = Group().collectEntities(true, ERoofPlane(), _kModelSpace);
		for (int i = 0; i < ents.length(); i++)
		{
			ERoofPlane erp = (ERoofPlane) ents[i];
			if (erp.bIsValid())
				erpAll.append(erp);					
		}//next i
	}	

//region Get elements
	ElementWallSF elExteriors[0], elInteriors[0], elFrontWalls[0], elAll[0];
	
	if (pdFrontWall.bIsValid())
	{ 
		Element elements[] = pdFrontWall.filterAcceptedEntities(_Element);
		for (int i=0;i<elements.length();i++) 
		{ 
			ElementWallSF el= (ElementWallSF)elements[i]; 
			if (el.bIsValid())
				elFrontWalls.append(el);	 
		}//next i	
	}
	if (pdExt.bIsValid())
	{ 
		Element elements[] = pdExt.filterAcceptedEntities(_Element);
		for (int i=0;i<elements.length();i++) 
		{ 
			ElementWallSF el= (ElementWallSF)elements[i]; 
			if (el.bIsValid() && elFrontWalls.find(el)<0)
				elExteriors.append(el);	 
		}//next i	
	}
	if (pdInterior.bIsValid())
	{ 
		Element elements[] = pdInterior.filterAcceptedEntities(_Element);
		for (int i=0;i<elements.length();i++) 
		{ 
			ElementWallSF el= (ElementWallSF)elements[i]; 
			if (el.bIsValid()&& elFrontWalls.find(el)<0 && elExteriors.find(el)<0)
				elInteriors.append(el);	 
		}//next i	
	}
	
	elAll.append(elExteriors);
	elAll.append(elInteriors);
	elAll.append(elFrontWalls);
	
//endregion 

//region Collect wall bodies
	Body bdWalls[0];
	PlaneProfile ppOutlines[0];
	double dMaxZ;
	for (int i=0;i<elAll.length();i++) 
	{ 
		ElementWallSF& e = elAll[i];
		Point3d ptOrg = e.ptOrg();
		Vector3d vecX = e.vecX();
		Vector3d vecY = e.vecY();
		Vector3d vecZ = e.vecZ();
		
		
	// Collect positive roofplane codes
		String sCodes[0];
		String code = e.roofCodeExpression();
		int n = code.find("-", 0, false);
		if (code.length()>2 && n==0)
			code = code.right(code.length() - 2);
		else if (code.length()>2 && n>0)
			code = code.left(n);
		for (int i=0;i<code.length();i++) 
		{ 
			char ch = code.getAt(i);
			String s = (String)ch;
			if (sCodes.find(s)<0)
				sCodes.append(s);
		}//next i	 

		Wall wall = (Wall)e;		
		if (wall.bIsValid())
		{ 
			Body bd;
			
			
			//bCacheGraphics, bDoMergers, bCutOpenings, bDoInterference, bApplyBodyModifiers
			bd = wall.shrinkWrapBody(true, false, false, true, true);
			if (bd.isNull())// another attempt with no interferences
				bd = wall.shrinkWrapBody(true, false, false, false, true);
			if (bd.isNull())// another attempt with no ApplyBodyModifiers
				bd = wall.shrinkWrapBody(true, false, false, true, false);
			if (bd.isNull())// another attempt with no interferences and no ApplyBodyModifiers
				bd = wall.shrinkWrapBody(true, false, false, false, false);	
			if (bd.isNull())// another attempt with no interferences and no ApplyBodyModifiers
				bd = wall.realBody();			
			
			// last trap: in some gable scenarious the shrinkWrap appears also to be corrupt, fall back to shape extrusion
			if (bd.isNull())// version 7.3, 7.4
			{
				double dWidth = wall.instanceWidth();
				PLine pl=e.plEnvelope();
				Vector3d vecAec = vecZ;
				if (vecZ.dotProduct(wall.ptStart()-ptOrg)>0)vecAec*=-1;
				pl.transformBy(vecZ*vecZ.dotProduct(wall.ptStart()-pl.coordSys().ptOrg()));
				bd = Body(pl,vecAec *dWidth,1);
			}
			if (bd.isNull())
			{ 
				reportNotice("\n" + T("|Cannot get solid from element| ") + e.number());
			}

		// get outline
			PlaneProfile pp(CoordSys(ptOrg, vecX, - vecZ, vecY));
			Plane pn(ptOrg, vecY);
			pp.unionWith(bd.shadowProfile(pn));
			if (pp.area()<pow(dEps,2))
				pp.joinRing(e.plOutlineWall(), _kAdd);
			
		// reconstruct planview as hull, this solcves issues on gable walls
			PLine hull; hull.createConvexHull(pn,pp.getGripVertexPoints());
			hull.simplify();	//hull.vis(6);
			pp.joinRing(hull, _kAdd);
			//if (bDebug)drawPlaneProfile(pp, 0, (i), 40);//#func
			


		// reconstruct body by the intersection of two extrusions
			PLine rings[] = bd.shadowProfile(Plane(ptOrg, vecZ)).allRings(true, false);
			if (rings.length()>0)// plEnvelope.area()>pow(dEps,2))
			{ 
				Body bdh(hull, vecY * U(10e4), 0);
				
// TODO stretchh envelope to roofplane
//			// Collect intersecting roofplanes 
//				ERoofPlane erps[0];
//				if (sCodes.length()>0)
//				{ 
//	
//					for (int j=0;j<erpAll.length();j++) 
//					{ 
//						ERoofPlane erp = erpAll[j]; 
//						
//						if (erp.bIsValid() && sCodes.find(erp.code()) >- 1)
//						{
//							PlaneProfile pp(erp.plEnvelope());
//							pp.project(Plane(ptOrg, _ZW), _ZW, dEps);
//							if (pp.intersectWith(PlaneProfile(hull)))
//							{ 
//								//pp.vis(i);
//								//erp.plEnvelope().vis(i);
//					
//								Body bdx(erp.plEnvelope(), _ZW * U(10e4), 1);
//								
//								bdh.subPart(bdx);
//							}
//						}					 
//					}//next j
//				}				

				
				Body bdx;
				for (int r=0;r<rings.length();r++) 
				{  
					Body bdr(rings[r], vecZ * U(10e4), 0);
					bdx.addPart(bdr);
				}//next r
				
				if (!bdh.isNull() && !bdx.isNull())
					bdh.intersectWith(bdx);
				if(!bdh.isNull())
				{
					//bdh.vis(3);
					bd = bdh;
				}
			}

			double dZ = bd.lengthInDirection(vecZ);
			if (dZ > dMaxZ)dMaxZ =dZ;
			
			ppOutlines.append(pp);
			bdWalls.append(bd);			
		}
	}//next i	
//endregion 

//region Function to return the contact face within a given length and a wall element
	PlaneProfile getCommonWallShape(Point3d pt1, Point3d pt2, ElementWallSF e, Body bdRoom)
	{ 
		Vector3d vecX = e.vecX();
		Vector3d vecY = e.vecY();
		Vector3d vecZ = e.vecZ();

		int n = elAll.find(e);
		PlaneProfile ppOutline;
		Body bdWall;
		if (n>-1)
		{
			ppOutline=ppOutlines[n];//plOutline.createConvexHull(Plane(e.ptOrg(), vecY),.getGripVertexPoints());	
			bdWall = bdWalls[n];
		}
		else
		{
			ppOutline = PlaneProfile(e.plOutlineWall());
			bdWall = e.realBody();		
		}

		Vector3d vecXS = pt2 - pt1; 		vecXS.normalize();
		Vector3d vecZS = vecXS.crossProduct(vecY);
		CoordSys css(pt1, vecXS, vecY, vecZS);
		PlaneProfile ppOut(css), ppx(css);
		//bdWall.vis(2);
		PLine pl(pt1, pt2);
		PLine plines[] = ppOutline.splitPLine(pl,false, true);
		if (plines.length()<1)
		{
			return ppOut;
		}

		Plane pn(pt1, vecZS);	//pn.vis(2);
		PlaneProfile ppc= bdRoom.extractContactFaceInPlane(pn, dEps);	
		if (ppc.area()<pow(dEps,2))
			ppc = bdRoom.getSlice(pn);
			
			
		PlaneProfile ppw = bdWall.extractContactFaceInPlane(pn, 10*dEps);
		ppc.intersectWith(ppw);
		for (int x=0;x<plines.length();x++) 
		{ 
			Point3d ptX = plines[x].ptMid();
			double dX = plines[x].length()*.5;
			PLine rec;
			rec.createRectangle(LineSeg(ptX - vecXS * dX - vecY * U(10e5), ptX + vecXS * dX + vecY * U(10e5)), vecXS, vecY);
			//rec.vis(2);
			ppx.joinRing(rec,_kAdd); 
		}//next x
		
		ppc.intersectWith(ppx);		
		//drawPlaneProfile(ppc, 0, 4, 20); //#func
		
		
		ppOut = ppc;		
		return ppOut;
	}
//endregion 

//endregion  End Part #1b

//Part #1 //endregion

//region Part #2

//region Mode 1: distribute by floor levels
	if (nMode == 1)	
	{ 
	
	//Collect relevant floor levels
		String sFloorNames[0];		
		for (int i=0;i<elAll.length();i++) 
		{ 
			Group gr = elAll[i].elementGroup();
			String name = gr.namePart(0)+ "\\"+gr.namePart(1); 
			if (sFloorNames.findNoCase(name,-1)<0)
				sFloorNames.append(name);
		}//next i

	// Create instance by floor
		TslInst tslNew;
		GenBeam gbsTsl[] = {};				Point3d ptsTsl[] = {_Pt0};
		Map mapTsl;		
		mapTsl.setInt("mode",2);
		
		for (int a=0;a<sFloorNames.length();a++) 
		{ 
			String sGroupName = sFloorNames[a];
			Entity entsTsl[0];	
			for (int i=0;i<elAll.length();i++) 
			{ 
				Group gr = elAll[i].elementGroup();
				String name = gr.namePart(0)+ "\\"+gr.namePart(1); 
				if (sGroupName==name)
					entsTsl.append(elAll[i]);
			}//next i
			if (entsTsl.length()>2 && !bDebug)
				tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);				
	
		}
		
		if (!bDebug)
			eraseInstance();
		return;
	}
//endregion 

//region Mode 2: Create room instances
	if (nMode==2)
	{ 
		//bDebug = true;
		ElementWallSF elCubatures[0];
		elCubatures.append(elInteriors);
		elCubatures.append(elExteriors);
			
		if (elCubatures.length()<3)
		{ 
			reportNotice("\n" + scriptName() + T(" |requires at least 3 walls to create a room.|"));
			eraseInstance();
			return;
		}
		
	// get floor group	
		Group grElement = elCubatures.first().elementGroup();
		String sFloorName = grElement.namePart(0) + "\\" + grElement.namePart(1);
		Group grFloor(sFloorName);
		double dFloorHeight = grFloor.dFloorHeight();
		CoordSys csFloor(_PtW + _ZW * dFloorHeight, _XW, _YW, _ZW);
	
	// Build floor outline
		PlaneProfile ppStorey(csFloor);
		PlaneProfile pps[0];
		for (int i=0;i<elCubatures.length();i++) 
		{ 
			ElementWallSF& e= elCubatures[i];
			PlaneProfile pp(csFloor);
			PlaneProfile ppn;
		// get cached outline
			int n = elAll.find(e);
			if (n>-1)
			{
				ppn = ppOutlines[n];
			}
			else	
			{ 
				PLine pl = e.plOutlineWall();
				ppn.joinRing(e.plOutlineWall(), _kAdd);
			}
			
			ppn.shrink(-dEps); // if not blown up some joins could fail
			pp.unionWith(ppn);
			ppStorey.unionWith(ppn);
				
			//if (bDebug)drawPlaneProfile(ppStorey, 0, (i%3)+1, 40);//#func
			pp.shrink(dEps);
			pps.append(pp);
			
		}//next i
		
		ppStorey.shrink(-U(1));
		ppStorey.shrink(dEps+U(1));
		//if (bDebug)drawPlaneProfile(ppStorey, 0, 4, 70);//#func
	
	// Create new room instances for each ring
		PLine rings[] = ppStorey.allRings(false, true);
		for (int r=0;r<rings.length();r++) 
		{ 	
			PlaneProfile ppCubature(csFloor);
			ppCubature.joinRing(rings[r], _kAdd); 
			// ignore left overs from failed wall intersection merging
			if (ppCubature.area()<pow(dMaxZ,2)){ continue;}
	
		// Collect elements intersecting >5mm²	
			Entity entsTsl[0];		
			PlaneProfile pp2 = ppCubature;
			pp2.shrink(-2*dEps);
			for (int i=0;i<elCubatures.length();i++) 
			{ 
				ElementWallSF& e = elCubatures[i];
				PlaneProfile ppc = pps[i];
				ppc.intersectWith(pp2);
				if (ppc.area()>0)
				{ 
					drawPlaneProfile(ppc, 0, 2, 50);//#func
					entsTsl.append(e);
				}
			}//next i
			
		// append frontwalls if intersecting the room and belonging to same floor
			for (int i=0;i<elFrontWalls.length();i++) 
			{ 
				ElementWallSF& e = elFrontWalls[i];
				Group gr = e.elementGroup();
				String name = gr.namePart(0) + "\\" + gr.namePart(1);
				if (name == sFloorName)
				{ 
					PlaneProfile ppc(e.plOutlineWall());
					ppc.intersectWith(pp2);
					if (ppc.area()>pow(U(5),2))
					{ 
						entsTsl.append(e);
					}					
				}
			}//next i			
	
		// Create a cubature instance	
			TslInst tslNew;
			GenBeam gbsTsl[] = {};				Point3d ptsTsl[] = {ppCubature.ptMid()};
			Map mapTsl;		
			//mapTsl.setInt("mode",0); // 0 = default				
			
			if(entsTsl.length()>2 && !bDebug)
			{
				tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);									
			}
			else
				drawPlaneProfile(ppCubature, 0, r, 60);//#func
		}//next r		
		
		if (!bDebug) // rooms are created, reset mode 2 to default
			eraseInstance();
		else
			dpPlan.draw(scriptName() + " ("+_Element.length()+ ") Level:" +dFloorHeight, _Pt0, _XW, _YW, 1, 0);
		return;	
	
	}
//END Mode 2 Create room //endregion 

//Part #2 //endregion 

//region Mode 0 Room Mode
if (nMode == 0)
{

//region Part #3

//region General
	Map mapAdd;
	addRecalcTrigger(_kGripPointDrag, "_Pt0");	

	if (sPropSet!=tDisabledEntry)
	{ 
		String sAttachedNames[] = _ThisInst.attachedPropSetNames();
		int n1 = sAttachedNames.findNoCase(sPropSet ,- 1);
		if (n1<0)
		{
			_ThisInst.attachPropSet(sPropSet);
			sAttachedNames = _ThisInst.attachedPropSetNames();
			n1 = sAttachedNames.findNoCase(sPropSet ,- 1);
		}

		if (n1>-1)
			mapAdd = _ThisInst.getAttachedPropSetMap(sPropSet);
	}
	

	
	
//endregion 	

//region Collect other entities defining or manipulating the room
	EntPLine eplDef;
	
	for (int i=0;i<_Entity.length();i++) 
	{ 
		Entity& e = _Entity[i]; 
		setDependencyOnEntity(e);
		
		EntPLine epl = (EntPLine)e;
		if (epl.bIsValid() && _Map.getEntity("eplDef")==epl)
			eplDef = epl;
		
	}//next i

	ElementWallSF elCubatures[0];
	elCubatures.append(elExteriors);
	elCubatures.append(elInteriors);
	if (elCubatures.length() < 3)
	{
		reportNotice("\n" + scriptName() + T(" |requires at least 3 walls to create a room.|"));
		eraseInstance();
		return;
	}
	Opening openings[0];

//endregion 	

//region Get floor outline and group
// get floor group	
	Group grElement = elCubatures.first().elementGroup();
	String sFloorName = grElement.namePart(0) + "\\" + grElement.namePart(1);
	Group grFloor(sFloorName);
	String sGroupNameRoom = "9__Räume";
	Group grRoom(sFloorName + "\\" + sGroupNameRoom);
	if (!grRoom.bExists())
		grRoom.dbCreate();
	if (grRoom.bExists())
		grRoom.addEntity(_ThisInst, true, 0, 'I');

	double dFloorHeight = grFloor.dFloorHeight();
	Point3d ptFloor = _PtW + _ZW * dFloorHeight;
	Point3d ptBase= ptFloor + _ZW * dBaseHeight;
	Point3d ptMaxHeight= ptFloor + _ZW * dMaxHeight;
	CoordSys csFloor(ptBase, _XW, _YW, _ZW);
	Plane pnFloor(ptBase, _ZW);
	
// Build floor outline
	String sCubatureTag; // a unique key based on the linked cubature elements
	PlaneProfile ppStorey(csFloor);
	PlaneProfile ppOutlineCubatures[0];
	Point3d ptsZ[0]; // collection of extreme points of all cubature elements
	for (int i=0;i<elCubatures.length();i++) 
	{ 
		ElementWallSF& e= elCubatures[i];
		//e.bodyExtents().vis(2);
		
		sCubatureTag += e.uniqueId() + "_";
		openings.append(e.opening());
		PlaneProfile pp(csFloor);
		PlaneProfile ppn;
	// get cached outline
		int n = elAll.find(e);
		if (n>-1)
		{
			ppn = ppOutlines[n];			
			ptsZ.append(bdWalls[n].extremeVertices(_ZW));
		}
		else	
		{ 
			PLine pl = e.plOutlineWall();
			ppn.joinRing(e.plOutlineWall(), _kAdd);
		}
		
		ppn.shrink(-dEps); // if not blown up some joins could fail
		pp.unionWith(ppn);
		ppStorey.unionWith(ppn);
			
		//if (bDebug)drawPlaneProfile(ppStorey, 0, (i%3)+1, 40);//#func
		pp.shrink(dEps);
		ppOutlineCubatures.append(pp);
		
	}//next i
	ppStorey.shrink(-U(1));
	ppStorey.shrink(dEps+U(1));
	
	//if (bDebug)drawPlaneProfile(ppStorey, 0, 4, 80); //#func
//endregion 	

//region Get relevant roofplanes
// Collect positive roofplane codes
	String sCodes[0];
	for (int i=0;i<elCubatures.length();i++) 
	{ 
		ElementWallSF e= elCubatures[i];
	
		String code = e.roofCodeExpression();
		int n = code.find("-", 0, false);
		if (code.length()>2 && n==0)
		{ 
			code = code.right(code.length() - 2);
		}
		else if (code.length()>2 && n>0)
		{ 
			code = code.left(n);
		}
 
		for (int i=0;i<code.length();i++) 
		{ 
			char ch = code.getAt(i);
			String s = (String)ch;
			if (sCodes.find(s)<0)
				sCodes.append(s);
		}//next i	 
	}//next i

	ERoofPlane erps[0];
	{
		Entity ents[] = Group().collectEntities(true, ERoofPlane(), _kModelSpace);
		for (int i = 0; i < erpAll.length(); i++)
		{
			ERoofPlane erp = erpAll[i];
			int planeType = erp.planeType();
			if (erp.bIsValid() && sCodes.find(erp.code()) >- 1)
			{
				PlaneProfile pp(erp.plEnvelope());
				pp.project(Plane(ptBase, _ZW), _ZW, dEps);
				if (pp.intersectWith(ppStorey))
				{ 
					//pp.vis(i);
					//erp.plEnvelope().vis(i);
					erps.append(erp);					
				}
			}
		}//next i
	}		
//endregion 

//region Get Cubature Profile
	// Get cubature room, in case of multiple rings fall back to creation
	PlaneProfile ppCubature(csFloor);
	PLine rings[] = ppStorey.allRings(false, true);
	if (rings.length() > 1)
	{
		_Map.setInt("mode", 2);
		setExecutionLoops(2);
		return;
	}
	for (int r = 0; r < rings.length(); r++)
	{
		//drawPLine(rings[r], 0, 5, 80); //#func
		ppCubature.joinRing(rings[r], _kAdd);
		
	// Remove elements not intersecting			
		PlaneProfile pp2 = ppCubature;
		pp2.shrink(-dEps);
		for (int i=elCubatures.length()-1; i>=0 ; i--) 
		{ 
			ElementWallSF& e = elCubatures[i];
			PlaneProfile ppc = ppOutlineCubatures[i];
			ppc.intersectWith(pp2);
			if (ppc.area() < pow(dEps, 2))
			{
				drawPlaneProfile(ppc, 0, 3, 70);//#func
				elCubatures.removeAt(i);
			}
		}//next i
		
	// Remove frontwalls not the room and belonging to same storey
		for (int i=elFrontWalls.length()-1; i>=0 ; i--) 
		{ 
			ElementWallSF& e = elFrontWalls[i];
			Group gr = e.elementGroup();
			String name = gr.namePart(0) + "\\" + gr.namePart(1);
			
			int n = elAll.find(e);
			if (n>-1)
			{ 
				PlaneProfile ppc= ppOutlines[n];
				ppc.intersectWith(pp2);
				if (n>-1 && name != sFloorName || ppc.area() < pow(U(5), 2))
				{
					drawPlaneProfile(ppOutlines[n], 0, 1, 30);//#func
					elFrontWalls.removeAt(i);
				}				
			}

		}//next i
				
	}//next r
	
	
	PlaneProfile ppCustomCubature = ppCubature;
	if (eplDef.bIsValid())
	{ 
		PlaneProfile ppX(csFloor);
		ppX.joinRing(eplDef.getPLine(), _kAdd);
		PlaneProfile ppc = ppX;
		ppc.intersectWith(ppCubature);
		if (ppc.area()>pow(dEps,2))
		{
			ppCustomCubature = ppc;
		}
	}
	//if(bDebug)drawPlaneProfile(ppCustomCubature, 0, _ThisInst.color(), 80);//#func
	
//endregion 

//region Get Cubature Solid
	Body bdCubature;
	Line lnZ(_PtW, _ZW);
	ptsZ = lnZ.orderPoints(ptsZ, dEps);
	
	Point3d ptTopCubature = ppCustomCubature.ptMid();
	ptTopCubature+=_ZW*(_ZW.dotProduct(ptFloor-ptTopCubature)+ dMaxHeight);
	if (dMaxHeight<=0 && ptsZ.length()>0)
		ptTopCubature +=_ZW*(_ZW.dotProduct(ptsZ.last()-ptTopCubature));

	double dZCubature = _ZW.dotProduct(ptTopCubature-ptBase);
	if (dZCubature <= 0)dZCubature = U(10e3);
	PLine plRingsC[] = ppCustomCubature.allRings(true, false);
	for (int r=0;r<plRingsC.length();r++) 
	{ 
		Body bd(plRingsC[r], _ZW*dZCubature,1);
		if (bdCubature.isNull())
			bdCubature = bd;
		else
			bdCubature.combine(bd);
		 
	}//next r
	ptTopCubature.vis(20);
	//bdCubature.vis(211);

// Trim by roofplanes and collect ceiling areas
	CoordSys csCeilings[] = { CoordSys(ptTopCubature, _XW, _YW, _ZW)}; // add max height plane by default
	ERoofPlane erpCs[] = { ERoofPlane()};
	for (int i=0;i<erps.length();i++) 
	{ 
		ERoofPlane& erp= erps[i]; 
		PLine pl = erp.plEnvelope();		
		PlaneProfile ppx(pl);
		ppx.project(Plane(ptBase, _ZW), _ZW, dEps);

		if (ppx.intersectWith(ppCustomCubature))
		{ 
			Body bd(pl, _ZW * U(10e3), 1);		
			if (bd.hasIntersection(bdCubature))
			{ 
				//bd.vis(i);
				bdCubature.subPart(bd);		
				csCeilings.append(erp.coordSys());	
				erpCs.append(erp);
			}
		}
	}//next i
	
	Map mapCeilings[0];
	for (int i=0;i<csCeilings.length();i++) 
	{ 
		CoordSys csc = csCeilings[i];
		ERoofPlane erp = erpCs[i];
		PlaneProfile pp = bdCubature.extractContactFaceInPlane(Plane(csc.ptOrg(), csc.vecZ()), dEps);		
		if (pp.area()>pow(dEps,2))
		{ 
			//pp.vis(i);
			Map m;
			m.setEntity("erp", erp);
			m.setPlaneProfile("pp", pp);
			mapCeilings.append(m);
		}
	}//next i

	double dVolCubature = bdCubature.volume();
//endregion 

//region Remove potential wall body intersections
{ 
	// Sample HSB-18580 O001 vs O051, see 1.
	PlaneProfile ppTest = ppCustomCubature;
	ppTest.shrink(-U(5));
	//ppTest.vis(6);

	for (int i=0;i<elCubatures.length()-1;i++) 
	{ 
		ElementWallSF e1 = elCubatures[i]; 
		int n1 = elAll.find(e1);
		if (n1<0){ continue;}
		Body& bd1 = bdWalls[n1];
		PlaneProfile pp1 = ppOutlines[n1];
		Vector3d vecZ1 = e1.vecZ();
		for (int j = i+1; j < elCubatures.length(); j++)
		{
			ElementWallSF e2 = elCubatures[j]; 
			int n2 = elAll.find(e2);
			if (n2<0){ continue;}
			Body& bd2 = bdWalls[n2];
			PlaneProfile pp2 = ppOutlines[n2];
			Vector3d vecZ2 = e2.vecZ();
			
		// Wall Solid Intersection found	
			if (bd1.hasIntersection(bd2))
			{ 
				int b1minus2; // by default subtract second from first
//				PlaneProfile ppx = pp1; // TODO modify ppOutlines
//				ppx.intersectWith(pp2);

			// on parallel connections prioritize the one with larger contact	
				int bIsParallel = e1.vecX().isParallelTo(e2.vecX());	
				if (bIsParallel)
				{ 
					pp1.intersectWith(ppTest);
					pp2.intersectWith(ppTest);	
					if (pp1.area()<pp2.area())
						b1minus2 = true;
				}
			// test connection	
				else
				{ 
					//pp1.vis(1);		pp2.vis(2);					
					
				// get intersection points with other wall	
					Point3d ptm1 = pp1.ptMid();
					double z1 = .5*pp1.dY();
					Point3d pts2[] = pp2.intersectPoints(Plane(ptm1-vecZ1*z1, vecZ1), true, false);
					pts2.append(pp2.intersectPoints(Plane(ptm1+vecZ1*z1, vecZ1), true, false));
					
					Point3d ptm2 = pp2.ptMid();
					double z2 = .5*pp2.dY();
					Point3d pts1[] = pp1.intersectPoints(Plane(ptm2-vecZ2*z2, vecZ2), true, false);
					pts1.append(pp1.intersectPoints(Plane(ptm2+vecZ2*z2, vecZ2), true, false));
					
					int num1 = pts1.length();
					int num2 = pts2.length();
				
				// L-Connections prioritize the one with larger contact
					if (abs(num1-num2)<2)
					{ 
						pp1.intersectWith(ppTest);
						pp2.intersectWith(ppTest);	
						if (pp1.area()<pp2.area())
							b1minus2 = true;
					}
				// T-Connections prioritize the female wall	
					else if (num2>num1)
					{ 
						b1minus2=true;
					}

				}
				
			// modify wall solid	
				if (b1minus2)
				{
					bd1.subPart(bd2);
//					bd1.vis(1);					bd2.vis(3);
				}	
				else
				{
					bd2.subPart(bd1);
					//bd2.vis(1);					bd1.vis(3);				
				}
			}
		}	
	}//next i	
}
//endregion 

//endregion // END Part #3

//region Part #4

//region Collect openings touching the cubature solid
	Map mapOpenings[0]; // a map carrying relevant data per opening
	Opening openingsThis[0];
	Body bdCubatureOpenings[0], bdCubatureGros = bdCubature;
	int nOpeningTypes[0];
	for (int i=0;i<openings.length();i++) 
	{ 
		Opening o= openings[i];
		CoordSys cso = o.coordSys();
		Element e = o.element();
		if (!e.bIsValid())
		{
			reportMessage(TN("|Invalid wall association found at opening| ") + o.handle());			
			continue; 
		}
		int type = o.openingType();
		double sillHeight = o.sillHeight();
		Vector3d vecX = e.vecX();
		Vector3d vecY = e.vecY();
		Vector3d vecZ = e.vecZ();
		
		int n = elAll.find(e);
		PlaneProfile ppOutline;
		if (n>-1)		ppOutline = ppOutlines[n];	
		else			ppOutline = PlaneProfile(e.plOutlineWall());
		//ppOutline.vis(4);
		
		
	//region Get (extended) Opening shape and solid
		PlaneProfile pp(cso);
		PLine shape = o.plShape();
		pp.joinRing(shape, _kAdd);	//pp.extentInDir(vecX).vis(1);
		
		Point3d pt = pp.ptMid();	//pt.vis(4);
		int bStretchToBottom = sillHeight <= (dFloorStructure+dFloorHeight);
		if (bStretchToBottom)//stretch doors to bottom if within floor structure
		{ 
			PLine rec;
			Vector3d vec = .5 * (.5*vecX * pp.dX() - vecY * dFloorStructure);
			rec.createRectangle(LineSeg(pt - .5*vecX * pp.dX(), pt + .5*vecX * pp.dX()-vecY*sillHeight), vecX, vecY);
			rec.transformBy(-.5 * vecY * pp.dY());	//rec.vis(6);
			pp.joinRing(rec, _kAdd);	//pp.vis(3);
		}		
	//endregion 	

	//region get closest point on room outline
		Point3d pts[] = ppOutline.intersectPoints(Plane(pt, vecX), true, false);
		Point3d ptNext;
		double dMin = U(10e5);
		for (int p=0;p<pts.length();p++) 
		{ 
			double d = abs(vecZ.dotProduct(ppCustomCubature.closestPointTo(pts[p]) - pts[p]));
			if (d<dMin)
			{ 
				dMin = d;
				ptNext = pts[p];
			}
			 
		}//next p		
		if (pts.length()<1)
			ptNext= ppCustomCubature.closestPointTo(pt);		
		//ptNext.vis(6);			
	//endregion 

		PlaneProfile ppc(cso);
		ppc.joinRing(e.plEnvelope(), _kAdd);
		ppc.intersectWith(bdCubature.extractContactFaceInPlane(Plane(ptNext, vecZ), U(1)));

	//region Get Relevant Opening
		PlaneProfile ppx = ppc;
		ppx.intersectWith(pp);
		double area = ppx.area();
		if (area< pow(dEps,2)){ continue;}
		// convert to square meter
		{ 
			Map m;
			m.setDouble("area", area, _kArea);
			area = _ThisInst.formatObject("@(area:CU;m)", m).atof();
		}
		int bIgnore = dIgnoreOpeningArea>pow(U(1),2) && area <= dIgnoreOpeningArea;

		
		//if (bDebug)drawPlaneProfile(ppx, 0, bIgnore?1:171, 80); //#func			
	//endregion 

		double dzo = abs(vecZ.dotProduct(ptNext - pt));
		if (ppx.area()>pow(dEps,2) && dzo>dEps)
		{ 
			PLine rings[] = ppx.allRings(true, false);
			if (rings.length()<1){ continue;}
			if (vecZ.dotProduct(ptNext - pt) < 0)vecZ *= -1;
			nOpeningTypes.append(type);
			openingsThis.append(o);
			
			Body bd(rings.first(), vecZ * dzo, 1);		//bd.vis(3);
			bdCubatureOpenings.append(bd);
			bdCubatureGros.addPart(bd);
			double vol = bd.volume();
			dVolCubature += vol;
			
			
			Map m;
			m.setEntity("Opening", o);
			m.setEntity("Element", e);
			m.setInt("type", type);
			m.setVector3d("vecZ", vecZ);
			m.setPlaneProfile("shape", ppx);
			m.setBody("body", bd);
			m.setDouble("dZ", dzo);
			m.setDouble("area", area);
			m.setDouble("volume", vol);
			m.setInt("ignoreArea", bIgnore);
			m.setInt("stretchToBottom", bStretchToBottom);
			
			mapOpenings.append(m);
			
			
			if (bDebug)drawPLine(shape, 0, type, 90); //#func
		}
		//if (bDebug)drawPlaneProfile(ppc, 0, 2, 80); //#func

		
		
	}//next o
	
// append cubature volume
	mapAdd.setDouble("Cubature", dVolCubature, _kVolume);

//endregion 

//region Profile collections and flags
	Map mapWalls[0], mapFrontWalls[0]; // an array of maps where each submap describes one face a wall
	PlaneProfile ppNetWalls[0], ppNetFrontWalls[0], ppNetIslandWalls[0];
	PLine plOpeningReveals[0];
	int bShowNetWall, bShowFrontWall, bShowIslandWall=true, bShowCeiling=true, bShowOpeningReveal=true;
	Point3d ptBaseRoom = bdCubatureGros.ptCen();
	ptBaseRoom += _ZW * _ZW.dotProduct(ptBase - ptBaseRoom);
	PlaneProfile ppFloor;		
//endregion 

//bdCubature.vis(7);

//region Get Cubature Wall Profiles
 { 
	PLine rings[] = ppCustomCubature.allRings(true, false);	
	for (int r=0;r<rings.length();r++) 
	{ 
		PLine ring= rings[r]; //ring.vis(2);
	
	// Loop segments
		Point3d pts[] = ring.vertexPoints(false);
		for (int p=0;p<pts.length()-1;p++) 
		{ 
			Point3d pt2 = pts[p + 1];
			Point3d pt1 = pts[p];

			PLine pl(pt1, pt2);
			pl.transformBy(_ZW * U(50));
			pl.vis(p);

		// Test against front walls to manipulate net area
			PlaneProfile ppSub;
			for (int i=0;i<elFrontWalls.length();i++) 
			{ 
				PlaneProfile ppc = 	getCommonWallShape(pt1, pt2, elFrontWalls[i], bdCubature);	//#func	
				if (ppSub.area()<pow(dEps,2))
					ppSub = ppc;
				else
					ppSub.unionWith(ppc);
				
			}
			//drawPlaneProfile(ppSub, 0, 1, 20); //#func

		// Test against each wall	
			for (int i=0;i<elCubatures.length();i++) 
			{ 				
				PlaneProfile ppc = 	getCommonWallShape(pt1, pt2, elCubatures[i], bdCubature);	//#func	
				
				if (ppc.area()>pow(dEps,2))
				{ 
					Map m;
					m.setEntity("element", elCubatures[i]);
					m.setInt("wallType", 1); // 0=NA, 1 = cubature, 2 = front wall, 3 = island
					m.setPlaneProfile("ppGros", ppc);
					
					PlaneProfile ppNet = ppc;
					ppNet.subtractProfile(ppSub);				
					m.setPlaneProfile("ppNet", ppNet);
					mapWalls.append(m);

					ppNetWalls.append(ppc);
					//if (bShowNetWall)drawPlaneProfile(ppc, 0, (p+1), 20); //#func
				}				
			}//next i			 
		}//next p 
	}//next r
}	
//endregion 

//region Get Front Wall Profiles
{ 
	PlaneProfile ppFrontCubature = ppCustomCubature;
	for (int i=0;i<elFrontWalls.length();i++) 
	{ 
		ElementWallSF e = elFrontWalls[i]; 
		int n = elAll.find(e);
		PlaneProfile ppOutline;
		if (n>-1)		ppOutline=ppOutlines[n];//plOutline.createConvexHull(Plane(e.ptOrg(), vecY),.getGripVertexPoints());	
		else			ppOutline=PlaneProfile(e.plOutlineWall());
		ppOutline.vis(3);

		ppFrontCubature.subtractProfile(ppOutline);
		ppFrontCubature.shrink(U(1));
		ppFrontCubature.shrink(-U(1));	
		ppFloor.subtractProfile(ppOutline);
	}//next i
	
	//drawPlaneProfile(ppFrontCubature, 0, 6, 90); //#func
	PLine rings[] = ppFrontCubature.allRings(true, false);
	
	for (int r=0;r<rings.length();r++) 
	{ 
		PLine ring= rings[r]; ring.vis(6);
	
	// Loop segments
		Point3d pts[] = ring.vertexPoints(false);
		for (int p=0;p<pts.length()-1;p++) 
		{ 
			Point3d ptB = pts[p + 1];
			Point3d ptA = pts[p];

			PLine pl(ptA, ptB); pl.transformBy(_ZW*U(200));pl.vis(p);
			
		// Test against each wall	
			for (int i=0;i<elFrontWalls.length();i++) 
			{ 
				PlaneProfile ppc = 	getCommonWallShape(ptA, ptB, elFrontWalls[i], bdCubature);	//#func		
				if (ppc.area()>pow(dEps,2))
				{ 
					Map m;
					m.setEntity("element", elFrontWalls[i]);
					m.setInt("wallType", 2); // 0=NA, 1 = cubature, 2 = front wall, 3 = island
					m.setPlaneProfile("ppGros", ppc);
					m.setPlaneProfile("ppNet", ppc);	
					mapWalls.append(m);	

					ppNetFrontWalls.append(ppc);
					//if (bShowFrontWall)
					drawPlaneProfile(ppc, 0, (p+1), 90); //#func
				}				
			}//next i			 
		}//next p 
	}//next r
}			
//endregion 

//region Get Inner Island Walls
{
	PlaneProfile ppIsland(csFloor);
	for (int i=0;i<elInteriors.length();i++) 
	{ 
		ElementWallSF e = elInteriors[i]; 
		int n = elAll.find(e);
		PlaneProfile ppOutline;
		if (n>-1)		ppOutline=ppOutlines[n];//plOutline.createConvexHull(Plane(e.ptOrg(), vecY),.getGripVertexPoints());	
		else			ppOutline=PlaneProfile(e.plOutlineWall());

		PlaneProfile pp = ppOutline;
		pp.intersectWith(ppFloor);
		if (pp.area()>pow(dEps,2))
		{			
			ppIsland.unionWith(pp);
			ppFloor.subtractProfile(pp);
		}
	}
	//if (bDebug)drawPlaneProfile(ppIsland, 0, 3, 5); //#func
	
	
	PLine rings[] = ppIsland.allRings(true, false);
	for (int r=0;r<rings.length();r++) 
	{ 
		PLine ring= rings[r]; //ring.vis(6);
	
	// Loop segments
		Point3d pts[] = ring.vertexPoints(false);
		for (int p=0;p<pts.length()-1;p++) 
		{ 
			Point3d ptB = pts[p + 1];
			Point3d ptA = pts[p];

			PLine pl(ptA, ptB); pl.transformBy(_ZW*U(200));pl.vis(p);
			
		// Test against each wall	
			for (int i=0;i<elInteriors.length();i++) 
			{ 
				PlaneProfile ppc = 	getCommonWallShape(ptA, ptB, elInteriors[i], bdCubature);	//#func		
				if (ppc.area()>pow(dEps,2))
				{ 
					Map m;
					m.setEntity("element", elInteriors[i]);
					m.setInt("wallType", 3); // 0=NA, 1 = cubature, 2 = front wall, 3 = island
					m.setPlaneProfile("ppGros", ppc);
					m.setPlaneProfile("ppNet", ppc);
					mapWalls.append(m);		

					ppNetIslandWalls.append(ppc);
					if(bShowIslandWall)drawPlaneProfile(ppc, 0, (p+1), 90); //#func
				}				
			}//next i			 
		}//next p 
	}//next r	
	
}	
//endregion 

//region Get Floor Profile
	ppFloor = bdCubatureGros.getSlice(Plane(ptBaseRoom+_ZW*dFloorStructure, _ZW));
	mapAdd.setDouble("FloorArea", ppFloor.area(), _kArea);
	//drawPlaneProfile(ppFloor, 0, _ThisInst.color(), 70); //#func
//endregion 

//region Evaluate Ceiling Areas
	for (int i=0;i<mapCeilings.length();i++) 
	{ 
		Map m= mapCeilings[i]; 
		Entity e = m.getEntity("erp");
		PlaneProfile pp = m.getPlaneProfile("pp");			
//		if(bShowCeiling && pp.area()>pow(dEps,2))
//			drawPlaneProfile(pp, 0, 6, 90); //#func 
	}//next i
		
//endregion 

//region Evaluate Opening Reveals
	for (int i=0;i<mapOpenings.length();i++) 
	{ 
		Map m= mapOpenings[i]; 

		Entity ent;
		ent = m.getEntity("Opening");
		OpeningSF o = (OpeningSF)ent;
		ent = m.getEntity("Element");
		ElementWallSF e = (ElementWallSF)ent;
		PlaneProfile pp = m.getPlaneProfile("shape");
		int bIgnore = m.getInt("ignoreArea");
		int bStretchToBottom =m.getInt("stretchToBottom");
		double dZ = m.getDouble("dZ");
		Vector3d vecZ= m.getVector3d("vecZ");
		Body bd = m.getBody("body");
		
		PLine rings[] = pp.allRings(true, false);
		if (rings.length()<1 || bIgnore){ continue;}
		
		PLine plShape = rings.first();
		plShape.transformBy(vecZ * dZ); // move to face with room
		plShape.reconstructArcs(dEps, 70);
		Point3d pts[] =plShape.vertexPoints(false);
		
		double revealArea, revealLength;
		for (int p=0;p<pts.length()-1;p++) 
		{ 
			Point3d pt1 = pts[p];
			Point3d pt2 = pts[p+1];
			Point3d ptm =(pt1 + pt2) * .5;
			Vector3d vecXS = pt2 - pt1; vecXS.normalize();
			Vector3d vecYS = vecXS.crossProduct(vecZ);
			if (pp.pointInProfile(ptm + vecYS * dEps) == _kPointInProfile)vecYS *= -1;

			PLine pl(e.vecZ());
			pl.addVertex(pt1);
			int isArc;
			if (plShape.isOn(ptm))
			{ 
				pl.addVertex(pt2);
			}
			else
			{ 
				isArc = true;
				double d = plShape.getDistAtPoint(pt1);
				if (d==plShape.length())d=0;
				d+= dEps;
				pl.addVertex(pt2, plShape.getPointAtDist(d));
			}
			Point3d ptmx = pl.ptMid();
			
			if (vecYS.isCodirectionalTo(-e.vecY()) && bStretchToBottom)//&& bStretchToBottom)
			{ 
				continue;
			}

			double length = pl.length();
			double area = dZ * length;
			if (bShowOpeningReveal && !o.coordSys().vecX().isParallelTo(vecZView))
			{ 
				Map mx; 
				mx.setDouble("RevealLength", length, _kLength);
				mx.setDouble("RevealArea", area, _kArea);
				String text = _ThisInst.formatObject("@(RevealArea:CU;m:RL2)m²", mx);
					
				if (!isArc)
				{ 
					PlaneProfile pp = bd.extractContactFaceInPlane(Plane(ptmx, vecYS), dEps);
					drawPlaneProfile(pp, 0, 110, 80); //#func 				
				}		
				dpModel.draw(pl);
				
				Vector3d vecXT = vecXS;
				Vector3d vecYT = vecYS;
				double dYFlag = 1.2;
				if ((vecXT+vecYT).dotProduct(vecRead)<0)
				{ 
					vecXT *= -1;
					vecYT *= -1;
					dYFlag *= -1;
				}
				
				
				if (bHasMultiDispRep)
					dpModel2.draw(text, ptmx, vecXT, vecYT, 0, dYFlag, _kDevice);
				else
					dpModel.draw(text, ptmx, vecXT, vecYT, 0, dYFlag, _kDevice);
	
			}
			
			plOpeningReveals.append(pl);
			revealLength += pl.length();
			revealArea +=  revealLength* dZ;
			vecYS.vis(ptmx, 3); 
		}//next p

		m.setDouble("revealLength", revealLength, _kLength);
		m.setDouble("revealLength", revealLength, _kLength);
		m.setDouble("revealArea", revealArea, _kArea);
		mapOpenings[i]=m; 

	//region Update wall net area
		for (int j=0;j<mapWalls.length();j++) 
		{ 
			Map mapW = mapWalls[j]; 
			ent = mapW.getEntity("element");
			if (ent!=e){ continue;}

			PlaneProfile ppc = mapW.getPlaneProfile("ppNet");
			Vector3d vecZW = ppc.coordSys().vecZ();
			if (vecZW.isParallelTo(e.vecZ()))
			{ 
				ppc.subtractProfile(pp);
				mapW.setPlaneProfile("ppNet", ppc);
				mapWalls[j] = mapW;
				//drawPlaneProfile(ppc, 0, 1, 20); //#func 
			}			 
		}//next j			
	//endregion 	

	}//next i
		
//endregion 

//region Export and Display

// main dispRep
	String thisFormat = "@(Name:D\"Room\")" + "\\P" + T("|Area| @(FloorArea:D)") +  
		"\\P" + T("|Cubature| @(Cubature:D:CU;m:RL1)m3") ;
		
	String sText1 = _ThisInst.formatObject(sFormat1.length()>1?sFormat1:thisFormat, mapAdd);
	dpPlan.draw(sText1 , _Pt0, _XW, _YW, 0, 0);
	dpModel.draw(sText1 , _Pt0, _XW, _YW, 0, 0);
	if (nTransparency1>0 && nTransparency1<100)
	{
		dpPlan.draw(ppFloor, _kDrawFilled, nTransparency1);
		dpModel.draw(bdCubatureGros);
	}
	if (bHasMultiDispRep)
	{ 
		dpPlan2.color(nColor2);
		dpModel2.color(nColor2);
		String sText2 = _ThisInst.formatObject(sFormat2.length()>1?sFormat2:thisFormat, mapAdd);
		dpPlan2.draw(sText2 , _Pt0, _XW, _YW, 0, 0);
		dpModel2.draw(sText2 , _Pt0, _XW, _YW, 0, 0);
		
		if (nTransparency2>0 && nTransparency2<100)
		{
			dpPlan2.draw(ppFloor, _kDrawFilled, nTransparency2);
			dpModel2.draw(bdCubatureGros);
		}
	}
	
//region Draw Net/Gros area tags in plan and model view
	for (int i=0;i<mapWalls.length();i++) 
	{ 
		Map m= mapWalls[i];
		Entity ent = m.getEntity("element");
		ElementWallSF e = (ElementWallSF)ent;
		PlaneProfile ppGros = m.getPlaneProfile("ppGros");	ppGros.vis(ncGros);
		PlaneProfile ppNet = m.getPlaneProfile("ppNet");	ppNet.vis(ncNet);
		Point3d pt = ppGros.ptMid();
		Point3d ptPlan = pt;
		ptPlan.setZ(ptBase.Z());
		
		Vector3d vecXT = ppGros.coordSys().vecX();
		Vector3d vecYT = ppGros.coordSys().vecZ();
		if (!vecXT.crossProduct(vecYT).isCodirectionalTo(_ZW))vecXT *= -1;
		if (ppCubature.pointInProfile(pt+vecYT*dEps)==_kPointOutsideProfile)
		{
			vecXT *= -1;
			vecYT *= -1;
		}
		Vector3d vecYO = vecYT;
		double dYFlag = 1.2;
		if ((vecXT+vecYT).dotProduct(vecRead)<0)
		{ 
			vecXT *= -1;
			vecYT *= -1;
			dYFlag *= -1;
		}
	
		Map mx;
		mx.setDouble("NetArea", ppNet.area(), _kArea);
		mx.setDouble("GrosArea",ppGros.area(), _kArea);
		
		String text;
		text = _ThisInst.formatObject("@(GrosArea:CU;m:RL2)m²", mx);
		
		Display dpm(), dpp();
		dpm = bHasMultiDispRep?dpModel2:dpModel;
		dpp = bHasMultiDispRep?dpPlan2:dpPlan;
		
		dpm.color(ncGros);
		dpp.color(ncGros);
		dpm.draw(ppGros);
		
		dpm.draw(text,pt, vecXT , vecYT, 0,1.2,_kDevice);
		dpp.draw(text,ptPlan, vecXT , vecYT, 0,dYFlag);
		
		dpm.color(ncNet);
		dpp.color(ncNet);		

		ptPlan += vecYO * 1.5*(bHasMultiDispRep?textHeight2:textHeight1);
		text = _ThisInst.formatObject("@(NetArea:CU;m:RL2)m²", mx);
		dpm.draw(text,pt, vecXT , vecYT, 0,-1.2,_kDevice);
		dpp.draw(text,ptPlan, vecXT , vecYT, 0,dYFlag);

		dpm.draw(ppNet, _kDrawFilled, 90);
		pt.vis(3);
		 
	}//next i
		
//endregion 	
	
	
	
	//ppCustomCubature.vis(2);

	_Map.setString("CubatureTag", sCubatureTag);
	_Map.setPlaneProfile("CustomCubature", ppCustomCubature);
//endregion 
		
//endregion END Part #4

//region Trigger 

//region Dialog Trigger
{ 
	// create TSL
	TslInst tslDialog;			Map mapTsl;						
	GenBeam gbsTsl[] = {};		Entity entsTsl[] = {};			Point3d ptsTsl[] = {_Pt0};
	int nProps[] ={ };			double dProps[] ={ };			String sProps[] ={ };
	
//region Trigger DisplaySettings
	String sTriggerDisplaySetting = T("|Settings|");
	addRecalcTrigger(_kContext, sTriggerDisplaySetting );
	if (_bOnRecalc && _kExecuteKey==sTriggerDisplaySetting)	
	{ 
		mapTsl.setInt("DialogMode",1);
		sProps.append(sPropSet);
		
		sProps.append(sFormat1);
		sProps.append(sDispRep1);
		sProps.append(sDimStyle1);
		
		sProps.append(sFormat2);
		sProps.append(sDispRep2);
		sProps.append(sDimStyle2);
		
		nProps.append(nTransparency1);
		nProps.append(nColor1);
		nProps.append(nTransparency2);
		nProps.append(nColor2);
		
		dProps.append(textHeight1);
		dProps.append(textHeight2);		
		dProps.append(dIgnoreOpeningArea);
		
		
		mapTsl.setMap("Add", mapAdd);
		
		tslDialog.dbCreate(scriptName() , _XW,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);						
		if (tslDialog.bIsValid())
		{
			int bOk = tslDialog.showDialog();
			if (bOk)
			{ 
				sPropSet = tslDialog.propString(0);				
				
				sFormat1 = tslDialog.propString(1);
				sDispRep1 = tslDialog.propString(2);
				sDimStyle1 = tslDialog.propString(3);
				
				sFormat2 = tslDialog.propString(4);
				sDispRep2 = tslDialog.propString(5);
				sDimStyle2 = tslDialog.propString(6);

				nTransparency1 = tslDialog.propInt(0);	
				nColor1 = tslDialog.propInt(1);
				nTransparency2 = tslDialog.propInt(2);
				nColor2 = tslDialog.propInt(3);
				
				dTextHeight1 = tslDialog.propDouble(0);
				dTextHeight2 = tslDialog.propDouble(1);				
				dIgnoreOpeningArea = tslDialog.propDouble(2);
				
				//String kColor = "Color", kTextHeight = "TextHeight", kDimStyle = "DimStyle", kTransparency = "Transparency", kDispRep = "DispRep";
				mapSetting.setString(kPropSet, sPropSet);
				
				mapSetting.setString(kFormat+"1", sFormat1);
				mapSetting.setString(kFormat+"2", sFormat2);
				
				mapSetting.setString(kDispRep+"1", sDispRep1);
				mapSetting.setString(kDispRep+"2", sDispRep2);
				
				mapSetting.setString(kDimStyle+"1", sDimStyle1);
				mapSetting.setString(kDimStyle+"2", sDimStyle2);
				
				mapSetting.setInt(kTransparency+"1", nTransparency1);
				mapSetting.setInt(kTransparency+"2", nTransparency2);
				
				mapSetting.setInt(kColor+"1", nColor1);
				mapSetting.setInt(kColor+"2", nColor2);
				
				mapSetting.setDouble(kTextHeight+"1", dTextHeight1);
				mapSetting.setDouble(kTextHeight+"2", dTextHeight2);
				
				mapSetting.setDouble(kIgnoreOpeningArea, dIgnoreOpeningArea);
				
				Map m = mapSetting.getMap("Display");
				m.setInt(kColor,nc);

				
				mapSetting.setMap("Display", m);
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);				
			}
			tslDialog.dbErase();
		}
		setExecutionLoops(2);
		return;	
	}
	//endregion	

//region Trigger SetWallsVisible
	String sTriggerSetWallsVisible = T("|Set Walls Visible|");
	addRecalcTrigger(_kContext, sTriggerSetWallsVisible );
	if (_bOnRecalc && _kExecuteKey==sTriggerSetWallsVisible)
	{
		for (int i=0;i<elAll.length();i++) 
		{ 
			Group gr = elAll[i].elementGroup(); 
			gr.turnGroupVisibilityOn(false);			 
		}//next i
				
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger SetWallsInvisible
	String sTriggerSetWallsInvisible = T("|Set Walls Invisible|");
	addRecalcTrigger(_kContext, sTriggerSetWallsInvisible );
	if (_bOnRecalc && _kExecuteKey==sTriggerSetWallsInvisible)
	{
		for (int i=0;i<elAll.length();i++) 
		{ 
			Group gr = elAll[i].elementGroup(); 
			gr.turnGroupVisibilityOff(true);			 
		}//next i
				
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger Import/Export Settings
	if (findFile(sFullPath).length()>0)
	{ 
		String sTriggerImportSettings = T("|Import Settings|");
		addRecalcTrigger(_kContext, sTriggerImportSettings );
		if (_bOnRecalc && _kExecuteKey==sTriggerImportSettings)
		{
			mapSetting.readFromXmlFile(sFullPath);	
			if (mapSetting.length()>0)
			{ 
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);	
				reportMessage(TN("|Settings successfully imported from| ") + sFullPath);	
			}
			setExecutionLoops(2);
			return;
		}			
	}

// Trigger ExportSettings
	if (mapSetting.length() > 0)
	{
		String sTriggerExportSettings = T("|Export Settings|");
		addRecalcTrigger(_kContext, sTriggerExportSettings );
		if (_bOnRecalc && _kExecuteKey == sTriggerExportSettings)
		{
			int bWrite;
			if (findFile(sFullPath).length()>0)
			{ 
				String sInput = getString(T("|Are you sure to overwrite existing settings?|") + " [" + T("|No|") +"/"+T("|Yes|")+"]").left(1);
				bWrite = sInput.makeUpper() == T("|Yes|").makeUpper().left(1);
			}
			else bWrite = true;
				
			if (bWrite && mapSetting.length() > 0)
			{ 
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);
				
			// make sure the path exists	//HSB-10750
				int bPathFound= sFolders.find(sFolder)>-1?true:makeFolder(sPath+"\\"+sFolder);	
				
			// write file	
				mapSetting.writeToXmlFile(sFullPath);
				
			// report rsult of writing	
				if (findFile(sFullPath).length()>0)		reportMessage(TN("|Settings successfully exported to| ") + sFullPath);
				else									reportMessage(TN("|Failed to write to| ") + sFullPath);		
			}
			
			setExecutionLoops(2);
			return;
		}
	}
	//endregion 
}
//End Dialog Trigger//endregion 

//region Split Room
	String sTriggerSplitRoom = T("|Split Room|");
	addRecalcTrigger(_kContextRoot, sTriggerSplitRoom );
	if ((_bOnRecalc && _kExecuteKey==sTriggerSplitRoom) )//|| bDebug)
	{	
		PlaneProfile ppRefCubature = eplDef.bIsValid() ? ppCustomCubature : ppCubature;
		if (!bDebug)// On Trigger
			eplDef = getEntPLine(T("|Select closed polyline|"));

		PLine plDef = eplDef.getPLine();		
		int isClosed = plDef.isClosed();
		
	// Get vertexes which are on the cubature outline	
		plDef.projectPointsToPlane(pnFloor, _ZW);	
		Point3d pts[] = plDef.vertexPoints(true);
		int numOn, numOut;
		for (int i=0;i<pts.length();i++) 
		{ 
			int n = ppCubature.pointInProfile(pts[i]);	
			if (n==_kPointOnRing)
				numOn++;
			else if (n == _kPointOutsideProfile)
				numOut++;
		}//next i
		
	// Distinguish if contour intersects cubature (but not as island)	
		PlaneProfile ppPl(csFloor);
		ppPl.joinRing(plDef, _kAdd);
		int numCloned;
		if (numOn>2 || numOut>0)
		{ 		
			PlaneProfile ppX = ppPl;
			ppX.intersectWith(ppRefCubature);
			
			PlaneProfile ppRest = ppRefCubature;
			ppRest.subtractProfile(ppX);

			PLine rings[] = ppX.allRings(true, false);
			rings.append(ppRest.allRings(true, false));
			
			for (int r=0;r<rings.length();r++) 
			{ 
				if (bDebug)
				{ 
					drawPLine(rings[r], 0, r+1, 60);//#func 	
				}
				else
				{ 
					EntPLine epl;
					epl.dbCreate(rings[r]);
					PlaneProfile pp(rings[r]);
					TslInst tslNew;
					GenBeam gbsTsl[] = {};
					Entity entsTsl[] = {epl};	
					Point3d ptsTsl[] = { PlaneProfile(rings[r]).ptMid()};
					Map mapTsl;		
					mapTsl.setEntity("eplDef", epl);
					
					for (int i=0;i<elCubatures.length();i++) 
						entsTsl.append(elCubatures[i]); 
					for (int i=0;i<elFrontWalls.length();i++) 
						entsTsl.append(elFrontWalls[i]);
									
					if(entsTsl.length()>2 && !bDebug)
					{
						tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);									
						if (tslNew.bIsValid())
							numCloned++;
					}					
				}	
			}//next r			
		}

		if (numCloned>0)
		{ 
			eplDef.dbErase();
			eraseInstance();
			return;		
		}
	}		
//endregion 

//region MergeRooms
	String sTriggerMergeRooms = T("|Merge Rooms|");
	if (eplDef.bIsValid())addRecalcTrigger(_kContextRoot, sTriggerMergeRooms );
	if (_bOnRecalc && _kExecuteKey==sTriggerMergeRooms)
	{
	// prompt for entities
		Entity ents[0];
		PrEntity ssE(T("|Select partial room areas to be merged|"), TslInst());
		if (ssE.go())
			ents.append(ssE.set());
		
		TslInst others[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t = (TslInst)ents[i]; 
			if (t.bIsValid() && t!=_ThisInst && t.map().getString("CubatureTag")==sCubatureTag)
				others.append(t);
		}//next i

	// merge profile
		PlaneProfile ppMerge = ppCustomCubature;
		ppMerge.shrink(-dEps);
		for (int i=0;i<others.length();i++) 
		{ 
			PlaneProfile pp = others[i].map().getPlaneProfile("CustomCubature"); 
			pp.shrink(-dEps); 
			ppMerge.unionWith(pp);
		}//next i
		ppMerge.shrink(dEps);
		
		PLine rings[] = ppMerge.allRings(true, false);
		if (rings.length()==1)
		{ 
			EntPLine epl;
			epl.dbCreate(rings[0]);
			if (epl.bIsValid())
			{ 
				eplDef.dbErase();
				_Map.setEntity("eplDef",epl);
				_Entity.append(epl);
				for (int i=others.length()-1; i>=0 ; i--) 
				{
				// erase instance amnd potential pline	
					Entity e = others[i].map().getEntity("eplDef");
					if (e.bIsValid())
						e.dbErase();
					others[i].dbErase(); 
				}

			}
		}
		else
		{ 
			reportNotice(TN("|Merging failed as it would result in multiple room areas.|"));
				
		}


		setExecutionLoops(2);
		return;
	}	
			
//endregion 

//region Trigger AddWallOverride #AW
	String sTriggerAddWallOverride = T("|Add Wall Override|");
	PlaneProfile ppWallOverride = ppCustomCubature;
	for (int i=0;i<ppOutlines.length();i++) 
		ppWallOverride.subtractProfile(ppOutlines[i]); 

	
	if (ppWallOverride.area()>pow(dEps,2))
		addRecalcTrigger(_kContextRoot, sTriggerAddWallOverride );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddWallOverride)
	{
		
	//region Select the relevant ring
		PLine rings[] = ppWallOverride.allRings(true, true);
		Point3d pts[0];
		
		String prompt = T("|Select start point of override|");
		PrPoint ssP(prompt); // second argument will set _PtBase in map
	    Map mapArgs;
	    mapArgs.appendPlaneProfile("pp", ppWallOverride);
		PLine plRef;
	    int nGoJig = -1;
	    while (nGoJig != _kNone && rings.length()>0)//nGoJig != _kOk && 
	    {
	        nGoJig = ssP.goJig(kJigAddOverride, mapArgs); 
 
	        if (nGoJig == _kOk)
	        {
	            Point3d ptPick = ssP.value(); //retrieve the selected point
	            if (pts.length()<1)
	            { 
				    double dMin = U(10e6);
				    int n;
				    for (int i=0;i<rings.length();i++) 
				    { 
				    	double d = (rings[i].closestPointTo(ptPick)-ptPick).length();
				    	if (d<dMin)
				    	{ 
				    		dMin = d;
				    		n = i;
				    	}	    	 
				    }//next i
				    plRef = rings[n];
				    plRef.simplify();
				    mapArgs.setPLine("plRef", plRef); 
				    
				    prompt = T("|Pick next point|");
				    ssP=PrPoint(prompt);
	            }

				ptPick = plRef.closestPointTo(ptPick);
	            pts.append(ptPick); //append the selected points to the list of grippoints _PtG
	            mapArgs.setPoint3dArray("pts", pts);
	        }
	        else if (nGoJig == _kKeyWord)
	        { 
	            if (ssP.keywordIndex() == 0)
	                mapArgs.setInt("isLeft", TRUE);
	            else 
	                mapArgs.setInt("isLeft", FALSE);
	        }
	        else if (nGoJig == _kCancel)
	        { 
	            return; 
	        }
	    }			
	
	//endregion 	

		
		setExecutionLoops(2);
		return;
	}//endregion	

//Trigger //endregion	



}
//Mode 0 //endregion 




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
        <int nm="BreakPoint" vl="1150" />
        <int nm="BreakPoint" vl="1371" />
        <int nm="BreakPoint" vl="2063" />
        <int nm="BreakPoint" vl="2053" />
        <int nm="BreakPoint" vl="1469" />
        <int nm="BreakPoint" vl="2041" />
        <int nm="BreakPoint" vl="928" />
        <int nm="BreakPoint" vl="1761" />
        <int nm="BreakPoint" vl="1754" />
        <int nm="BreakPoint" vl="1456" />
        <int nm="BreakPoint" vl="1150" />
        <int nm="BreakPoint" vl="1371" />
        <int nm="BreakPoint" vl="2063" />
        <int nm="BreakPoint" vl="2053" />
        <int nm="BreakPoint" vl="1469" />
        <int nm="BreakPoint" vl="2041" />
        <int nm="BreakPoint" vl="928" />
        <int nm="BreakPoint" vl="1761" />
        <int nm="BreakPoint" vl="1754" />
        <int nm="BreakPoint" vl="1456" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18580 wall override prepared , Author Thorsten Huck" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="4/27/2023 10:57:28 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18580 simplified wall solids improved" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="4/26/2023 5:28:52 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18580 wall areas added" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="4/25/2023 5:21:20 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18394 initial beta" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="3/24/2023 9:36:24 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18394 initial beta" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="3/24/2023 9:34:48 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End