#Version 8
#BeginDescription
#Versions
Version 2.3 03.06.2024 HSB-21677 drag jigs made more transparent
Version 2.2 10.05.2024 HSB-21994 item list ordered by layer index
Version 2.1 08.01.2024 HSB-20285 tag does not contribute to snap points anymore
Version 2.0 22.12.2023 HSB-20893 catching tolerance issue in hidden mode
Version 1.9 01.12.2023 HSB-20750 debug message removed
Version 1.8 24.11.2023 HSB-20724 bugfix model display
Version 1.7 24.11.2023 HSB-20724 supports automatic layer nesting as context command
Version 1.6 17.11.2023 HSB-19662 drag behaviour improved when stacked and packed
Version 1.5 08.11.2023 HSB-19659 color updating enhanced, grip color changed
Version 1.4 24.10.2023 HSB-19659 reference link renamed
Version 1.3 18.10.2023 HSB-19659 first beta release
Version 1.2 12.10.2023 HSB-19659 data export added 
Version 1.1 06.10.2023 HSB-19659 dragging behaviour improved
Version 1.0 29.09.2023 HSB-19659 initial version













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
//region Part #A

//region <History>
// #Versions
// 2.3 03.06.2024 HSB-21677 drag jigs made more transparent , Author Thorsten Huck
// 2.2 10.05.2024 HSB-21994 item list ordered by layer index , Author Thorsten Huck
// 2.1 08.01.2024 HSB-20285 tag does not contribute to snap points anymore , Author Thorsten Huck
// 2.0 22.12.2023 HSB-20893 catching tolerance issue in hidden mode , Author Thorsten Huck
// 1.9 01.12.2023 HSB-20750 debug message removed , Author Thorsten Huck
// 1.8 24.11.2023 HSB-20724 bugfix model display , Author Thorsten Huck
// 1.7 24.11.2023 HSB-20724 supports automatic layer nesting as context command , Author Thorsten Huck
// 1.6 17.11.2023 HSB-19662 drag behaviour improved when stacked and packed , Author Thorsten Huck
// 1.5 08.11.2023 HSB-19659 color updating enhanced, grip color changed , Author Thorsten Huck
// 1.4 24.10.2023 HSB-19659 reference link renamed , Author Thorsten Huck
// 1.3 18.10.2023 HSB-19659 first beta release , Author Thorsten Huck
// 1.2 12.10.2023 HSB-19659 data export added , Author Thorsten Huck
// 1.1 06.10.2023 HSB-19659 dragging behaviour improved , Author Thorsten Huck
// 1.0 29.09.2023 HSB-19659 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities
/// </insert>

// <summary Lang=en>
// This tsl creates 
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "StackPack")) TSLCONTENT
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

	String sDialogLibrary = _kPathHsbInstall + "\\Utilities\\DialogService\\TslUtilities.dll";
	String sClass = "TslUtilities.TslDialogService";	
	String listSelectorMethod = "SelectFromList";
	String optionsMethod = "SelectOption";
	String simpleTextMethod = "GetText";
	String askYesNoMethod = "AskYesNo";
	String showNoticeMethod = "ShowNotice";
	String showMultilineNotice = "ShowMultilineNotice";

//region Color and view	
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
	int navy = rgb(114,116,48);	
	int darkcyan = rgb(36,188,181);
	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
//endregion 	


	String sDefinitions[] = TruckDefinition().getAllEntryNames();
	String sTruckDefinitionPropertyName=T("|Definition|"); // used to query the truck definition name from property of tsl
	String sTruckDescriptionPropertyName=T("|Description|"); // used to query the truck definition name from property of tsl

	String kTruckParent = "hsb_TruckParent";
	String kTruckChild = "hsb_TruckChild";
	String kPackageParent = "hsb_PackageParent";
	String kPackageChild = "hsb_PackageChild";

	String sPainterCollection = "TSL\\Stacking\\";
	String tAscending = T("|Ascending|"), tDescending = T("|Descending|");
	String kCallNester = "CallNester";

	String kDataLink = "DataLink", kData="Data", kScriptItem="StackItem", kScriptPack="StackPack", kScriptStack="StackEntity";
	String sChildScripts[] = {kScriptItem};
	

	CoordSys csX(_Pt0,_YW,_ZW,_XW);	
	CoordSys csY(_Pt0, -_XW ,_ZW, _YW);
	CoordSys csZ(_Pt0,_XW,_YW,_ZW);
	CoordSys css[] ={ csX, csY, csZ};
	Vector3d vecDirs[] ={ csX.vecZ(), csY.vecZ(), csZ.vecZ()};
	double dBoxDims[] = { U(13600) , U(2480), U(3000)};
	String kDirKeys[] = { "X_", "Y_", "Z_"};
	String kGripTagPlan = "Tag";
	
	int nColorPack = darkcyan;
	int nColorStack = grey;
	
	Display dp(-1),dpPlan(-1),dpModel(-1),dpRed(-1), dpWhite(-1),dpJig(-1), dpText(-1), dpOverlay(-1), dpInvisible(-1);
	dpWhite.trueColor(rgb(255, 255, 254), 60);
	dpWhite.showDuringSnap(false);
	dpText.showDuringSnap(false);
	
	dpModel.addHideDirection(_ZW);
	dpModel.addHideDirection(-_ZW);
	
	dpPlan.addViewDirection(_ZW);
	dpPlan.addViewDirection(-_ZW);

	dpInvisible.addViewDirection(-_ZW);
	_ThisInst.setDrawOrderToFront(200);
	_ThisInst.setSequenceNumber(2);
	//reportNotice("\nStarting " + _ThisInst.scriptName() + " " + _ThisInst.handle());
//end Constants//endregion

//End Part #A //endregion

//region Part #B

//region FUNCTIONS

	//region Function runNester
	// returns
	// t: the tslInstance to 
	void runNester(NesterCaller& nester, PlaneProfile ppMaster, int& nMasterIndices[], int& nLeftOverChilds[], NesterData nd)
	{ 
		NesterMaster nm(_ThisInst.handle(), ppMaster);
		nester.addMaster(nm);	

		int nSuccess = nester.nest(nd, true);
		if (bDebug)reportMessage("\n\n	NestResult: "+nSuccess);
		if (nSuccess!=_kNROk) 
		{
			reportNotice("\n" + scriptName() + ": " + T("|Not possible to nest|"));
			if (nSuccess==_kNRNoDongle)
				reportNotice("\n" + scriptName() + ": " + T("|No dongle present|"));
			setExecutionLoops(2);
			return;
		}		

		nMasterIndices = nester.nesterMasterIndexes();	
		nLeftOverChilds = nester.leftOverChildIndexes();

		return ;
	}//End runNester //endregion	

	//region Function getGroupedProfiles
	// groups planeprofiles which have an intersection in _YW and assigns the group indices
	PlaneProfile[] getGroupedProfiles(PlaneProfile& pps[], int& nInds[], Entity& ents[])
	{ 
		Point3d pts[0];
		for (int i=0;i<pps.length();i++) 
		{ 
			PlaneProfile pp = pps[i]; 
			pts.append(pp.ptMid() - _XW * .5 * pp.dX());
		}//next i
		
	// order horizontally
		for (int i=0;i<pts.length();i++) 
			for (int j=0;j<pts.length()-1;j++) 
			{
				double d1 = _XW.dotProduct(pts[j]-_Pt0);
				double d2 = _XW.dotProduct(pts[j+1]-_Pt0);				
				if (d2<d1)
				{ 
					pts.swap(j, j + 1);
					pps.swap(j, j + 1);
					ents.swap(j, j + 1);
				}
			}
		
	// build groups which intersect in Y-Dir
		PlaneProfile ppGroups[0];
		nInds.setLength(0); // indicating to which group the profile belongs
		for (int i = 0; i < pps.length(); i++)
		{
			PlaneProfile pp = pps[i];
			if (i==0)
			{ 
				nInds.append(0);
				ppGroups.append(pp);
				continue;
			}
			PlaneProfile& ppg = ppGroups.last();
			Vector3d vec = .5 * _XW * ppg.dX() + _YW*(U(10e5));
			PlaneProfile ppx;
			ppx.createRectangle(LineSeg(ppg.ptMid() - vec, ppg.ptMid() + vec), _XW, _YW);
			
			if (ppx.intersectWith(pp))
				ppg.unionWith(pp);
			else
				ppGroups.append(pp);				
			nInds.append(ppGroups.length()-1);
		}

		return ppGroups;
	}//End getGroupedProfiles //endregion




	//region Function setPackageChildRef
	// returns and sets the submapX packageChild
	// t: the child tslInstance
	// parent: the parent tslInstance (pack)
	Map setPackageChildRef(TslInst t, TslInst parent)
	{ 
		Map mapX = t.subMapX(kPackageChild);		
		mapX.setString("ParentUid", parent.uniqueId());
		mapX.setString("ParentHandle", parent.handle());
		
		CoordSys csParent = parent.coordSys();		
		CoordSys csChild = t.coordSys();
		
		CoordSys csChildRel;
		csChildRel.setToAlignCoordSys(
			csParent.ptOrg(), csParent.vecX(), csParent.vecY(), csParent.vecZ(),
			csChild.ptOrg(), csChild.vecX(), csChild.vecY(), csChild.vecZ());
		mapX.setPoint3d("ptRelOrg", csChildRel.ptOrg(), _kAbsolute);
		mapX.setPoint3d("ptVecX", csChildRel.ptOrg() + csChildRel.vecX(), _kAbsolute);
		mapX.setPoint3d("ptVecY", csChildRel.ptOrg() + csChildRel.vecY(), _kAbsolute);
		mapX.setPoint3d("ptVecZ", csChildRel.ptOrg() + csChildRel.vecZ(), _kAbsolute);

		t.setSubMapX(kPackageChild,mapX);	
		return mapX;
	}//End setPackageChildRef //endregion







	//region Draw Functions

	//region Function drawTag
	// draws a boxed text as overlay
	void drawTag(String text, Point3d ptLoc, String dimStyle, double textHeight, Display display)
	{ 
		PLine plBox;
		if (text.length()>0)
		{ 
			double dXTxt = display.textLengthForStyle(text, dimStyle, textHeight);
			double dYTxt = display.textHeightForStyle(text, dimStyle, textHeight);
			
			Vector3d vec = .5 * (_XW * dXTxt - _YW * dYTxt);
			Vector3d vecTrans = -_XW*.5*dXTxt;
			//vecTrans= .3 * textHeight*(_XW - _YW);
			ptLoc.transformBy(vecTrans);
	
			plBox.createRectangle(LineSeg(ptLoc-vec, ptLoc+vec), _XW, _YW);
			plBox.offset(textHeight * .3, true);

			
			dpWhite.draw(PlaneProfile(plBox), _kDrawFilled, 20);
			dpText.draw(text, ptLoc, _XW, _YW, 0 ,0);
		}	
	}//End drawTag //endregion


	//region Function drawShadow
	// returns
	// t: the tslInstance to 
	void drawBodyShadow(Body bd, Vector3d vecView, double offset, int rgb, int transparencyWire, int transparency, Display display)
	{ 
	    if (rgb<256)	display.color(rgb);
	    else			display.trueColor(rgb);	
	    int bDrawFilled = transparency > 0?_kDrawFilled:0;
	    Plane pn(bd.ptCen(), vecView);
	    PlaneProfile pp = bd.shadowProfile(pn);
	    
	    display.draw(pp, bDrawFilled, transparency);
	    if (abs(offset)>dEps)
	    { 
	    	PlaneProfile pp2 = pp;
	    	if (offset>0)	pp.shrink(offset);
	    	else			pp2.shrink(offset);
	    	pp.subtractProfile(pp2);
	    }
	    
	    display.draw(pp, bDrawFilled, transparency);
	    display.transparency(transparencyWire);
	    display.draw(bd);  
	}//End drawShadow //endregion	

	//region Function drawBody
	// draws a body
	// bd: the body to be drawn
	// transparencyWire:
	// display:
	void drawBody(Body bd, int rgb, int transparencyWire, Display display)
	{ 
	    if (rgb<256)	display.color(rgb);
	    else			display.trueColor(rgb);	
	    display.transparency(transparencyWire);
	    display.draw(bd);  
	}//End drawShadow //endregion

	//region Function drawPLine
	// draws a pline
	void drawPLine(PLine pline, Vector3d vecTrans, int rgb,int transparencyWire, int transparency,Display display)
	{ 
	    if (rgb>255)   
	    	display.trueColor(rgb);		    
	    else if (rgb>-1)	    			    
	    	display.color(rgb);

	    int bDrawFilled = transparency>0;	
		display.transparency(transparency);
		
    	PLine& pl = pline;
    	Vector3d vecZ = pl.coordSys().vecZ();
    	if (!vecTrans.bIsZeroLength())	pl.transformBy(vecTrans);

    	if (bDrawFilled)
    		display.draw(PlaneProfile(pl), _kDrawFilled); 
    	
    	display.transparency(transparencyWire);
    	display.draw(pl); 

	    return;
	}//End drawPLine //endregion

	//region Function getGripIndexByName
	// returns the grip index if found in array of grips
	// name: the name of the grip
	int getGripIndexByName(Grip grips[], String name)
	{ 
		int out = - 1;
		for (int i=0;i<grips.length();i++) 
		{ 
			if (grips[i].name()== name)
			{
				out = i;
				break;
			}	 
		}//next i
		return out;
	}//End getGripIndexByName //endregion

	//region Function createGrip
	// creates a new grip
	// vecX, vecY: the coordSys and hide directions
	Grip createGrip(Point3d ptLoc, int shapeType, String name, Vector3d vecX, Vector3d vecY, int color, String toolTip)
	{ 
		Grip grip;
		grip.setPtLoc(ptLoc);
		grip.setName(name);
		grip.setColor(color);
		grip.setShapeType(shapeType);	
		
		grip.setVecX(vecX);
		grip.setVecY(vecY);
		
		grip.addHideDirection(vecX);
		grip.addHideDirection(-vecX);
		grip.addHideDirection(vecY);
		grip.addHideDirection(-vecY);	
		
		grip.setToolTip(toolTip);
		return grip;
	}//End createGrip //endregion


	//region Function drawPLines
	// draws plines 
	void drawPLines(PLine plines[], Vector3d vecTrans, int rgb, int transparencyWire, int transparency)
	{ 
		Display dp(-1);
	    if (rgb<256)   	
	    	dp.color(rgb);
	    else	    	
	    	dp.trueColor(rgb);

		
	    int bDrawFilled = transparency>0;	
		dp.transparency(transparencyWire);
		
	    for (int i=0;i<plines.length();i++) 
	    { 
	    	PLine& pl = plines[i];
	    	Vector3d vecZ = pl.coordSys().vecZ();
	    	if (!vecTrans.bIsZeroLength())
	    		pl.transformBy(vecTrans);
	    	
	    	if (vecZ.isParallelTo(_ZW))
	    	{ 
	    		dp.addHideDirection(_XW);
	    		dp.addHideDirection(-_XW);
	    		dp.addHideDirection(_YW);
	    		dp.addHideDirection(-_YW);	    		
	    	}
	    	else 
	    	{ 
	    		dp.addViewDirection(vecZ);
	    		dp.addViewDirection(-vecZ);    		
	    	}	    	

	    	dp.transparency(transparency);
	    	
	    	if (bDrawFilled)
	    		dp.draw(PlaneProfile(pl), _kDrawFilled); 
			dp.transparency(transparencyWire);
	    	dp.draw(pl); 
	    }//next i
	    return;
	}//End drawPLines //endregion


	//region Function drawBodies
	// draws bodies 
	void drawBodies(Body bodies[], Vector3d vecTrans, int rgb, int transparency)
	{ 
		//Display dp(-1);
	    if (rgb<256)   	
	    	dpModel.color(rgb);
	    else	    	
	    	dpModel.trueColor(rgb);
	    	
	    int bDrawFilled;	
		if (transparency>0)
		{
			bDrawFilled = true;
			dpModel.transparency(transparency);
		}
	
	    for (int i=0;i<bodies.length();i++) 
	    { 
	    	Body bd = bodies[i];
	    	if (!vecTrans.bIsZeroLength())
	    		bd.transformBy(vecTrans);
	    	dpModel.draw(bd); 
	    	 
	    }//next i
	    return;
	}//End drawBodies //endregion

	//region Function drawSpacer
	// returns
	// t: the tslInstance to 
	void drawSpacer(PLine pl, double dSpacerHeight)
	{ 
		Vector3d vecZ = pl.coordSys().vecZ();

		String lineType = "HIDDEN";
		int n = _LineTypes.findNoCase("HIDDEN2" ,- 1);
		if (n>-1)
			lineType = _LineTypes[n];
		else
		{ 
			n = _LineTypes.findNoCase("VERDECKT" ,- 1);
			if (n>-1)lineType = _LineTypes[n];
		}	

		Display dp(-1);
		dp.addHideDirection(_ZW);
		dp.trueColor(lightblue, 50);
		dp.lineType(lineType, 80);
		
		dp.draw(pl);
		Point3d ptsShape[]= pl.vertexPoints(true);
		for (int i=0;i<ptsShape.length();i++) 
		{ 
			LineSeg seg(ptsShape[i], ptsShape[i]-vecZ*dSpacerHeight); 
			dp.draw(seg); 
		}//next i
		
		pl.transformBy(-vecZ * dSpacerHeight);
		dp.draw(pl);
		return;
	}//End drawSpacer //endregion

	//region Function drawSnap
	// draws the snap ring of a pack 
	void drawSnap(PlaneProfile pp, double thickness, Vector3d vecTrans, int rgb, int transparency)
	{ 
		pp.transformBy(vecTrans);
		PlaneProfile pp1 = pp;
		pp.shrink(-thickness);
		pp.subtractProfile(pp1);

		//Display dp(-1);
	    dp.trueColor(rgb, 90);
	    dp.draw(pp1, _kDrawFilled);
//	    dp.transparency(transparency);
//	    dp.draw(pp, _kDrawFilled);
	    dp.transparency(0);
	    dp.draw(pp);
	    
	    return;
	}//End drawSnap //endregion	

	//region Function drawWireframe
	// draws the wireframe of a pack 
	// bd: the body to be drawn
	// vecTrans: the transformation from the defined location
	void drawWireframe(Body bd, Vector3d vecTrans, int rgb, int transparencyWire, int transparency)
	{ 
	    bd.transformBy(vecTrans);
	    if (bd.isNull())
	    { 
	    	reportMessage("\n"+ scriptName() + T("|unexpected error|"));
	    	return;
	    }
	    Point3d ptsX[] = bd.extremeVertices(_XW);
	    Point3d ptsY[] = bd.extremeVertices(_YW);
	    Point3d ptsZ[] = bd.extremeVertices(_ZW);
	    
	    
	    PlaneProfile pps[0];
	    for (int i=0;i<ptsZ.length();i++) 
	    { 
	    	if (i==0)
	    		pps.append(bd.shadowProfile(Plane(ptsZ[i], _ZW)));
	    	else
	    		pps.append(bd.extractContactFaceInPlane(Plane(ptsZ[i], _ZW),dEps));	    			    	 
	    }//next i
		for (int i=0;i<ptsX.length();i++) 
	    	pps.append(bd.extractContactFaceInPlane(Plane(ptsX[i], _XW),dEps));	 	    
		for (int i=0;i<ptsY.length();i++) 
	    	pps.append(bd.extractContactFaceInPlane(Plane(ptsY[i], _YW),dEps));	    		
	    
	    //Display dp(-1);
	    dp.trueColor(rgb, transparency);
	    for (int i=0;i<pps.length();i++)
	    { 
	    	PlaneProfile pp = pps[i];
	    	if (pp.coordSys().vecZ().isParallelTo(_ZW))
		    {
		    	dp.draw(pp, _kDrawFilled);
		    	dp.transparency(transparencyWire);
		    }
		    dp.draw(pp);
	    }	
	}//End drawWireframe //endregion

	//END Draw Functions //endregion 

	//region Function getLayerIndices
	// returns
	// t: the tslInstance to 
	Map getLayerIndices(Body bodies[], int& nXLayers[], int& nYLayers[], int& nZLayers[])
	{ 
		Map out;
	
		for (int v=0;v<css.length();v++) 
		{ 
			Vector3d vecZ = css[v].vecZ(); 
			Plane pn(_Pt0, vecZ);
			
		// collect first point in direction per child	
			Point3d ptsC[0];
			for (int i = 0; i < bodies.length(); i++)
			{ 
				Body& bd = bodies[i];
				Point3d pts[]=bd.extremeVertices(vecZ);
				if (pts.length() > 0)
					ptsC.append(pts.first());
				else 
					ptsC.append(_Pt0);
			}
			
		// order all collected points and store in map	
			Line ln(_Pt0, vecZ);
			Point3d ptsDir[] = ln.orderPoints(ln.projectPoints(ptsC), dEps);
			out.setPoint3dArray(kDirKeys[v],ptsDir);
			
		// compare layer locations with each body point	
			for (int i=0;i<ptsC.length();i++) 				
			{ 
				// index i refers to the body
				for (int j=0;j<ptsDir.length();j++) 
				{ 
					double d = abs(vecZ.dotProduct(ptsDir[j]-ptsC[i]));
					if (d<dEps)
					{ 
						if (v == 0)nXLayers[i] = j;
						else if (v == 1)nYLayers[i] = j;
						else if (v == 2)nZLayers[i] = j;
						
						//if (v==2)vecZ.vis(bodies[i].ptCen(),j); // matches the index
						break;
					}
					 
				}//next j				 
			}//next i
		}//next v		
		return out;
	}//End getLayerIndices //endregion

	//region Function getItemShadowMap
	// 
	Map getItemShadowMap(Entity entsX[])
	{
		Map out;
		PlaneProfile pp(CoordSys());
		Map mapBodies;
		Point3d ptsZ[0];
		for (int i=0;i<entsX.length();i++) 
		{
			Entity e = entsX[i];
			GenBeam g = (GenBeam)e;
			Body bd;
			if (g.bIsValid())
				bd = g.envelopeBody(false, true);
			else
				bd = e.realBody();
			
			if (!bd.isNull())
			{ 
				ptsZ.append(bd.extremeVertices(_ZW));
				mapBodies.appendBody("bd", bd); 
				pp.unionWith(bd.shadowProfile(Plane(_PtW, _ZW)));
			}
					
		}
		ptsZ = Line(_PtW, _ZW).orderPoints(ptsZ, dEps);
		out.appendMap("Body[]", mapBodies);
		if (ptsZ.length()>0)
			pp.transformBy(_ZW * _ZW.dotProduct(ptsZ.first() - _PtW));
		out.setPlaneProfile("pp", pp);	
		
		return out;
	}//endregion 

	//region Function getProfileHull
	// returns a polyline of a planeprofile by an iteration of blowup and shrinks
	PLine getProfileHull(PlaneProfile pp)
	{ 
		PLine out;
		
//		if (pp.area()<pow(dEps,2))
//		{ 
//			reportNotice("\ngetProfileHull: " + T("|unexpected error, profile is empty|"));
//			return out;
//		}
	
	
	// smoothen the profile
		pp.removeAllOpeningRings();		
		PLine rings[] = pp.allRings();
		if (rings.length()>0)
			out = rings[0];
		pp.removeAllRings();
		//pp.vis(2);
		for (int r=0;r<rings.length();r++) 
		{ 
			PLine& pl = rings[r];
			pl.simplify();
			pl.reconstructArcs(dEps, 80); 
			pp.joinRing(pl, _kAdd); 
		}//next r

		if (rings.length()>1)
		{ 
			double d = (pp.dX()>pp.dY()?pp.dX():pp.dY()) / 20;
			double merge = d;
			int cnt;
			while (rings.length()>1 && cnt<20)
			{ 
				PlaneProfile ppt = pp;
				ppt.shrink(-merge);
				ppt.shrink(merge);
				ppt.vis(cnt);
				rings = ppt.allRings(true, false);
				cnt++;
			}
			if (rings.length()>0 && rings.first().length()>dEps)
				out = rings[0];
		}
		
		if (rings.length()>0 && rings.first().length()>dEps)
			out = rings[0];
		

		return out;
	}//End getProfileHull //endregion

	//region Function addMidPoints
	// appends points which are not closed to the input points
	// pp: the planeprofile
	void addMidPoints(PlaneProfile pp, Point3d& pts[])
	{ 
		CoordSys cs = pp.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();
		Point3d pt = pp.ptMid();
		
		for (int xy=0;xy<2;xy++) 
		{ 
			Point3d ptsX[] = pp.intersectPoints(Plane(pt, (xy == 0 ? vecX : vecY)), true, false);
			for (int i=0;i<ptsX.length();i++) 
			{ 
				int bOk=true;
				for (int j=0;j<pts.length();j++)
				{ 
					if (Vector3d(ptsX[i]-pts[j]).length()<dEps)
					{ 
						bOk = false;
						break;
					}
				}
				if (bOk)
					pts.append(ptsX[i]);
				 
			}//next i 
		}//next xy
	}//End addMidPoints //endregion

	//region Function getGripByName
	// returns the grip index if found in array of grips
	// name: the name of the grip
	int getGripByName(Grip grips[], String name)
	{ 
		int out = - 1;
		for (int i=0;i<grips.length();i++) 
		{ 
			if (grips[i].name()== name)
			{
				out = i;
				break;
			}	 
		}//next i
		return out;
	}//End getGripByName //endregion

	//region Function getTruckDefinitions
	// collects all tsls which specify a truckDefinition
	Map[] getTruckDefinitions()
	{ 	
		Map out[0];
		Entity ents[] = Group().collectEntities(true, TslInst(), _kModelSpace);
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t = (TslInst)ents[i];	
			if (t.bIsValid() && t.isVisible())
			{
				String sDefinition = t.propString(sTruckDefinitionPropertyName);
				TruckDefinition td(sDefinition);

				if (sDefinitions.findNoCase(sDefinition ,- 1) >- 1 && td.bIsValid())
				{ 
					Map m;
					m.setEntity("ent", t);
					m.setString("definition", sDefinition);
					m.setMap("Stacking",t.subMapX("Stacking"));

					out.append(m);
				}						
			}					 
		}//next i	
		return out;
	}//endregion 

	//region Function getLoadProfiles
	// returns the loading profiles of a truck definition specified as property of a tsl
	// t: the tslInstance to query the truckDefinition from
	// ppIntersect: used for intersection test if not null
	PlaneProfile[] getLoadProfiles(Entity ent, PlaneProfile ppIntersect)
	{ 		
		TslInst t = (TslInst)ent;
		PlaneProfile out[0];
		int bTestIntersection = ppIntersect.area() > pow(dEps, 2);
		CoordSys csx = ppIntersect.coordSys();
		
		if (t.bIsValid())
		{
			CoordSys cs = t.coordSys();
			String sDefinition = t.propString(sTruckDefinitionPropertyName);
			TruckDefinition td(sDefinition);
			if (sDefinitions.findNoCase(sDefinition ,- 1) >- 1 && td.bIsValid())
			{
				PlaneProfile pps[] = td.loadProfiles();

				for (int i=pps.length()-1; i>=0 ; i--) 
				{ 
					PlaneProfile ppi=pps[i]; 
					ppi.transformBy(cs);
					CoordSys csi = ppi.coordSys();
					
				// test if coplanar
					if (!csi.vecZ().isParallelTo(csx.vecZ()))
					{ 
						reportMessage("\nload profile not coplanar, refused " + i);
						continue;
					}	
					//ppx.vis(3);
					if (bTestIntersection && !ppi.intersectWith(ppIntersect))
					{
						pps.removeAt(i);	
						continue;
					}
					else
					{ 
						pps[i].transformBy(cs);
						out.append(pps[i]);
					}
				}//next i
			}
			else
				reportMessage("\n" +  T("|Error| getLoadProfiles(): ") +sDefinition + T(" |could not be retrieved from| ") + t.scriptName());
		}					 
		else
			reportMessage("\n" +  T("|Error| getLoadProfiles(): ") +T(" |invalid tsl instance|"));

		return out;
	}//endregion 


	//region Function findIntersectingParent
	// collects all parent tsls which intersect with the profile 'shape'
	// if an intersection could be found the max intersection instance will be returned
	// ppMax: the profile of the largest intersection
	// ppOthers: the profiles which do not intersect or not ppMax
	TslInst findIntersectingParent(Map mapParents[], PlaneProfile shape, PlaneProfile& ppMax, PlaneProfile& ppOthers[])
	{ 
		PlaneProfile pps[0];
		int indices[0];
		double areas[0];
		Entity entsX[0];

		for (int i = 0; i < mapParents.length(); i++)
		{
			Map m = mapParents[i];
			Entity ent = m.getEntity("ent");
			TslInst t = (TslInst)ent;
			
			PlaneProfile ppLoads[] = getLoadProfiles(t, PlaneProfile());// TODO use ppIntersect instead
			for (int j=0;j<ppLoads.length();j++) 
			{ 
				PlaneProfile ppx,ppi = ppLoads[j];
				ppx = ppi;
				ppx.intersectWith(shape);
				double area = ppx.area();
				//reportNotice("\n" +t.handle() +" load j " + j + " reports area " + area);
				if (area > pow(dEps, 2))
				{
					pps.append(ppi);
					areas.append(area);
					indices.append(i);
					entsX.append(ent);
				}									 
			}//next j			
		}//next i
			
	// find biggest intersection
		for (int i=0;i<areas.length();i++) 
			for (int j=0;j<areas.length()-1;j++) 
				if (areas[j]<areas[j+1])
				{	
					areas.swap(j, j + 1);
					pps.swap(j, j + 1);
					indices.swap(j, j + 1);
					entsX.swap(j, j + 1);	
				}			
		
		TslInst out;
		for (int i=0;i<areas.length();i++)
		{ 
//			Map m;
//			m.setEntity("ent", entsX[i]);
//			m.setPlaneProfile("pp", pps[i]);
//			mapOut.appendMap("pack", m);
			
			if (i==0)
			{
				ppMax = pps[i];
				out = (TslInst)entsX.first();
			}
			else
				ppOthers.append(pps[i]);
			
		}
		//reportNotice("\nfindIntersectingParent:" + out.handle());
		return out;
	}//endregion

	//region Function releaseParent
	// releases the nestingChild info from a parent and resets the _Entity array of the parent
	// returns true if succeeded
	// parent: the parent nesting entity
	// child: the child nesting entity
	int releaseParent(Entity entParent, Entity entChild)
	{ 
		int out;
		TslInst parent = (TslInst)entParent;
		TslInst child = (TslInst)entChild;

		if (!parent.bIsValid() || !child.bIsValid() )
		{
			reportNotice("\nPACK.releaseParent: parent/child valid " + parent.bIsValid() + !child.bIsValid());
			return out;
		}

		if (!parent.bIsValid() || !child.bIsValid() )
			return out;
		
		Entity childs[] = parent.entity();
		int n = childs.find(child);
		
		if (n>-1)
		{ 
			if (parent.scriptName().find(kScriptPack,0,false)>-1)child.removeSubMapX(kPackageChild);
			if (parent.scriptName().find(kScriptStack,0,false)>-1)child.removeSubMapX(kTruckChild);//TODO

			childs.removeAt(n);
			Map map = parent.map();
			Map m;
			m.setEntityArray(childs, true, "ent[]", "", "ent");
			map.setMap("RemoteSet", m);
			parent.setMap(map);
			parent.transformBy(Vector3d(0, 0, 0));
			
			//reportNotice("\n" + child.handle() + " to be removed from "+ parent.formatObject("@(ScriptName) @(Description)") + parent.handle()+" new childs set " + parent.entity().length());
			
			out = true;
		}
		return out;
	}//endregion 

	//region Function assignParent
	// assigns the nestingChild to a new parent and sets the _Entity array of the parent
	// returns true if succeeded
	// parent: the parent nesting entity
	// child: the child nesting entity
	int assignParent(TslInst parent, TslInst child)
	{ 
		int out;
		Entity childs[] = parent.entity();
		int n = childs.find(child);	
		if (n<0)
		{ 
			childs.append(child);
			Map map = parent.map();
			Map m;
			m.setEntityArray(childs, true, "ent[]", "", "ent");
			map.setMap("RemoteSet", m);
			parent.setMap(map);
			parent.transformBy(Vector3d(0, 0, 0));				
			//reportNotice("\n" child.handle() + " added as new child to set " + parent.entity().length());
			
			out = true;
		}
		return out;
	}//endregion 


//END Functions //endregion 


//region JIGS
	
// Jig Insert
	String kJigInsert = "JigInsert";
	if (_bOnJig && _kExecuteKey==kJigInsert) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
	    Body bd = _Map.getBody("bd");
	    Vector3d vecTrans = ptJig-_PtW;
	    if (bd.isNull())
	    { 
	    	reportMessage("\n"+ scriptName() + T("|unexpected error|"));
	    	return;
	    }
	    
	    drawWireframe(bd, vecTrans, nColorPack, 0, 70);

	    return;
	}
	
	String kJigMoveItem = "JigMoveItem";
	if (_bOnJig && _kExecuteKey==kJigMoveItem) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
	    Point3d ptFrom = _Map.getPoint3d("ptFrom");
	    
	    Map mapBodies = _Map.getMap("Body[]");
	    PlaneProfile pp = _Map.getPlaneProfile("pp");
	    PlaneProfile ppSnap = _Map.getPlaneProfile("ppSnap");
	    
	    
	    drawSnap(ppSnap, dViewHeight/200, Vector3d(0,0,0), darkyellow, 60);  
	    
	    Display dp(-1);
		dp.trueColor(lightblue, 60);
	    
	    Vector3d vec = ptJig - ptFrom;
	    for (int i=0;i<mapBodies.length();i++) 
	    { 
	    	Body bd = mapBodies.getBody(i);
	    	bd.transformBy(vec);
	    	dp.draw(bd); 
	    }//next i
	    
	    pp.transformBy(vec);
	    dp.draw(pp,_kDrawFilled);
	    dp.draw(pp);
	    
	    return;
	}	
	
//END Jigs //endregion 	

//region Dimstyles
	//region DimStyles
	// Find DimStyle Overrides, order and add Linear only
	String sDimStyles[0], sSourceDimStyles[0];
	{ 
	// append potential linear overrides	
		String sOverrides[0];
		for (int i=0;i<_DimStyles.length();i++) 
		{ 
			String dimStyle = _DimStyles[i]; 
			int n = dimStyle.find("$0", 0, false);	// indicating it is a linear override of the dimstyle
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
			int nx = dimStyle.find("$", 0, false);	// <0 it is not any override of the dimstyle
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
	}//endregion
//PreRequisites //endregion 

//region Properties
	String sDescriptionName=T("|Description|");	
	PropString sDescription(nStringIndex++, "", sDescriptionName);	
	sDescription.setDescription(T("|Defines the description of the package|"));
	sDescription.setCategory(category);
	
	String sItemModeName=T("|Item Mode|");
	String tIMEdit= T("|Edit|"), tIMHideMultipage = T("|Hide in Shopdrawing|"), tIMHidden = T("|Hidden|"),sItemModes[] ={ tIMEdit, tIMHidden, tIMHideMultipage};
	PropString sItemMode(nStringIndex++, sItemModes, sItemModeName);	
	sItemMode.setDescription(T("|Defines how items will be shown within a pack.| ")+ T("|This setting also influences the appearance in shopdrawings and alters the visibility of items and packages.|"));
	sItemMode.setCategory(category);
	if (sItemModes.findNoCase(sItemMode,-1)<0)sItemMode.set(tIMEdit); 


category = T("|Geometry|");
	String sLengthName=T("|Length|");	
	PropDouble dLength(nDoubleIndex++, U(0), sLengthName);	
	dLength.setDescription(T("|Defines the length of the package|") + T(", |0 = byContent|"));
	dLength.setCategory(category);
	
	String sWidthName=T("|Width|");	
	PropDouble dWidth(nDoubleIndex++, U(0), sWidthName);	
	dWidth.setDescription(T("|Defines the width of the package|")+ T(", |0 = byContent|"));
	dWidth.setCategory(category);
	
	String sHeightName=T("|Height|");	
	PropDouble dHeight(nDoubleIndex++, U(0), sHeightName);	
	dHeight.setDescription(T("|Defines the height of the package|")+ T(", |0 = byContent|"));
	dHeight.setCategory(category);

category = T("|Alignment|");
	String sSpacerHeightName=T("|Spacer Height|");	
	PropDouble dSpacerHeight(nDoubleIndex++, U(0), sSpacerHeightName);	
	dSpacerHeight.setDescription(T("|Defines the height of a spacer for the entity|"));
	dSpacerHeight.setCategory(category);
	
category = T("|Display|");
	String sFormatName=T("|Format|");	
	PropString sFormat(nStringIndex++, T("|Package| ") +"@(Number:D)\n@(Description:D)", sFormatName);	
	sFormat.setDescription(T("|Defines the format of the header display|"));
	sFormat.setCategory(category);
	Map mapAdd;
	if (_bOnInsert)
	{ 
		mapAdd.setInt("Number", 1); // dummy
		sFormat.setDefinesFormatting("TslInst", mapAdd);
	}
	
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(nStringIndex++, sDimStyles, sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the Dimstyle|"));
	sDimStyle.setCategory(category);
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	if (_DimStyles.findNoCase(dimStyle ,- 1) < 0)dimStyle = _DimStyles.first();

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(100), sTextHeightName,_kLength);	
	dTextHeight.setDescription(T("|Defines the text height|") + T(", |0 = byDimstyle|"));
	dTextHeight.setCategory(category);	
	
	
	
	
	
	
//	String kResHigh = T("|High Detail|"), kResMedium = T("|Medium Detail|"), kResMediumProf = T("|Medium Profile Detail|"), kResLow = T("|Low Detail|"), sResolutions[] ={ kResLow, kResMedium, kResMediumProf, kResHigh};
//	String sResolutionName=T("|Resolution|");	
//	PropString sResolution(nStringIndex++, sResolutions, sResolutionName,1);	
//	sResolution.setDescription(T("|Defines the Resolution|"));
//	sResolution.setCategory(category);
//	if (sResolutions.findNoCase(sResolution ,- 1) < 0) sResolution.set(kResMedium);

//End Properties//endregion 


//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
		{
			sItemMode.set(tIMEdit); 
			showDialog();	
		}

		if (dLength > 0)dBoxDims[0] = dLength;
		if (dWidth > 0)dBoxDims[1] = dWidth;
		if (dHeight > 0)dBoxDims[2] = dHeight;

	//region Show Jig
		PrPoint ssP(T("|Select insertion point|")); // second argument will set _PtBase in map
	    Map mapArgs;
	    
	    Body bd(_PtW, _XW, _YW, _ZW, dBoxDims[0], dBoxDims[1], dBoxDims[1], 1, 0, 1);
	    mapArgs.setBody("bd", bd);
	    
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigInsert, mapArgs); 

	        if (nGoJig == _kOk)
	        {
	            Point3d ptPick = ssP.value(); //retrieve the selected point
				_Pt0 = ptPick+_ZW*dSpacerHeight+.5*_XW*dBoxDims[0];
	        }
//	        else if (nGoJig == _kKeyWord) [Left/Right]
//	        { 
//	            if (ssP.keywordIndex() == 0)
//	                mapArgs.setInt("isLeft", TRUE);
//	            else 
//	                mapArgs.setInt("isLeft", FALSE);
//	        }
	        else if (nGoJig == _kCancel)
	        { 
	            eraseInstance(); // do not insert this instance
	            return; 
	        }
	    }			
	//End Show Jig//endregion 

		return;
	}			
//endregion 


//End Part #B //endregion

//region Defaults

	if (dLength > 0)dBoxDims[0] = dLength;
	if (dWidth > 0)dBoxDims[1] = dWidth;
	if (dHeight > 0)dBoxDims[2] = dHeight;

	int bIMEdit = sItemMode == tIMEdit;
	int bIMHidden = sItemMode == tIMHidden;
	int bIMHideMultipage = sItemMode == tIMHideMultipage;
	
	double dWeight, dVolume;
	String sItemList; // will contain the format results of the linked items
	Point3d ptCOG;

	Vector3d vecX = _XW;	//_XE = vecX;
	Vector3d vecY = _YW;	//_YE = vecY;
	Vector3d vecZ = _ZW;	//_ZE = vecZ;
	Point3d ptOrg = _Pt0;
	Plane pnZ(_Pt0, vecZ);
	CoordSys cs = CoordSys(ptOrg, vecX, vecY, vecZ);
	CoordSys csInv = cs;
	csInv.invert();

	CoordSys csParent(ptOrg, vecX, vecY, vecZ);

	//addRecalcTrigger(_kGripPointDrag, "_Pt0");
	addRecalcTrigger(_kGripPointDrag, "_Grip");	
	_ThisInst.setAllowGripAtPt0(bDebug);
	_ThisInst.setDrawOrderToFront(false);
//region Display
	

	dpText.trueColor(rgb(0,0,0));
	dpText.dimStyle(sDimStyle);
	double textHeight = dTextHeight;
	if (textHeight>0)
		dpText.textHeight(textHeight);
	else
		textHeight = dpText.textHeightForStyle("O", sDimStyle);
//endregion 

//	int nShapeType = 2; //0 = realBody, 1 = envelope(0, 1), 2 = envelope(1, 1), 3 = envelope;
//	if (sResolution == kResHigh)nShapeType = 0;
//	else if (sResolution == kResLow)nShapeType = 3;
//	else if (sResolution == kResMediumProf)nShapeType = 1;


	//reportMessage("\n_bOnGripPointDrag " + _bOnGripPointDrag + " indexOfMovedGrip: "+indexOfMovedGrip + " _kExecuteKey: " + _kExecuteKey  + " bDrag " + bDrag);
	
	
//endregion 






//region Grip Management #GM 1
	int indexOfMovedGrip = Grip().indexOfMovedGrip(_Grip);
	Grip grip;
	Vector3d vecOffsetApplied;
	int bDrag, bOnDragEnd,bDragTag;
	int bIsLocationGrip; // indicating if the grip is a location grip
	if (indexOfMovedGrip>-1)
	{ 
		bDrag = _bOnGripPointDrag && _kExecuteKey=="_Grip";
		bOnDragEnd = !_bOnGripPointDrag;
		
		grip = _Grip[indexOfMovedGrip];
		vecOffsetApplied = grip.vecOffsetApplied();
		String name = grip.name();

		if (name.find(kGripTagPlan,0,false)>-1)
			bDragTag = true;
		else if (name.find(kDirKeys[0],0,false)>-1 || name.find(kDirKeys[1],0,false)>-1 || name.find(kDirKeys[2],0,false)>-1)
			bIsLocationGrip = true;

		if (bOnDragEnd && bIsLocationGrip)
			_Pt0 += vecOffsetApplied;
		//reportNotice("\ndragging "+name + " _kExecuteKey " + _kExecuteKey +"\n  bDrag:" + bDrag+ "\n  bOnDragEnd:" + bOnDragEnd+ "\n  bDragTag:" + bDragTag+ "\n  bIsLocationGrip:" + bIsLocationGrip);	
	}

	

	int bInPlanView = vecZView.isParallelTo(_ZW);

//Grip Management 1 //endregion 

//region Get potential Parent

// Get parent if existant
	String parentUID;
	Entity entParent;
	if (bOnDragEnd && bIsLocationGrip)
	{ 
		String tokens[] = grip.name().tokenize("_");
//	
////		Map map;
		if (tokens.length()>2)
		{
			parentUID = tokens[2];
			// TODO alternative approach: get entire map
			//map.setDxContent(tokens[2],true);
			//entParent = map.getEntity("parent");
			
			//reportNotice("\ntoken: "+tokens[2]);
		}
	}
	else
	{ 
		
		Map mapX =_ThisInst.subMapX(kTruckChild);
		parentUID = mapX.getString("ParentHandle");	
		
	}

	entParent.setFromHandle(parentUID); 	
	TslInst tslParent = (TslInst)entParent;	
	
	if (tslParent.bIsValid())
	{ 
		String name = tslParent.scriptName();
		PLine (tslParent.ptOrg(), _Pt0).vis(3);
		String props[] = tslParent.getListOfPropNames();
		for (int i=0;i<props.length();i++) 
		{ 
			if (tslParent.hasPropString(props[i]))
				mapAdd.setString(name+"_"+props[i], tslParent.propString(props[i])); 
		}//next i
		
		nColorPack = _ThisInst.color();
		//reportNotice("\nparent found (drag/drag ended " + bDrag+bOnDragEnd+")");
	}	
	else
		nColorPack = darkcyan;
//endregion

//region Remove and/or get entities
	if (!bDrag && _Map.hasMap("RemoteSet"))
	{ 
		int n0 = _Entity.length();
		Map m = _Map.getMap("RemoteSet");
		_Entity=m.getEntityArray("ent[]", "", "ent");
		_Map.removeAt("RemoteSet", true);
		//reportNotice("\n"+scriptName() + " remote reset of _Entity from " +n0 + " to " +_Entity.length());
	}	
	Entity ents[0];
	for (int i=0;i<_Entity.length();i++) 
	{ 
		Entity& e= _Entity[i]; 
		setDependencyOnEntity(e);
		ents.append(e);	 
	}//next i
//endregion

//region Move Items when Base Grip is dragged or Spacer height changed
	int bMoveItems = (_kNameLastChangedProp == "_Pt0" || (bOnDragEnd && bIsLocationGrip));
	if (_kNameLastChangedProp == sSpacerHeightName)
	{ 
		double d = dSpacerHeight - _Map.getDouble("SpacerHeight");
		_Pt0 += _ZW * d;
		bMoveItems = true;
		vecOffsetApplied=_ZW * d;

	}	
	_Map.setDouble("SpacerHeight", dSpacerHeight);

	if (bMoveItems && ents.length()>0)
	{ 
		//reportNotice("\n "+scriptName()+" moving items = true " + grip.name() + " qty = " + ents.length() );
		for (int i=0;i<ents.length();i++) 
			ents[i].transformBy(vecOffsetApplied); 
		
		if(!(bOnDragEnd && bIsLocationGrip))// continue script onDragEnd
		{ 
			//reportNotice("\n "+scriptName()+" moving items drag state " + bDrag+bOnDragEnd+bIsLocationGrip);
			setExecutionLoops(2);
			return;			
		}
	}
//endregion 

//region Collect childs (items only)
	Point3d ptsXExtents[0], ptsYExtents[0], ptsZExtents[0];
	TslInst childs[0];
	Quader qdrChilds[0]; Body bdChilds[0]; 	
	PlaneProfile ppChilds[0];
	int nXLayers[0], nYLayers[0], nZLayers[0];;// same length as childs
//
//	if (!(bInPlanView && bDrag))
//	{ 
	for (int i = 0; i < ents.length(); i++)
	{
		Entity& e = ents[i];
		TslInst t = (TslInst)e;
		if (!t.bIsValid() || sChildScripts.findNoCase(t.scriptName() ,- 1) < 0){continue;}
		
		Entity refs[] = t.entity();
		if (refs.length() < 1){continue;}
		
		childs.append(t);
		
	// set visibility	
		int bIsVisible = t.isVisible();
		if (bIMHidden && bIsVisible)
			t.setIsVisible(false);
		else if (!bIMHidden && !bIsVisible)
			t.setIsVisible(true);

		Body bd = t.realBody();
		PlaneProfile pp(CoordSys());
		pp.unionWith(bd.shadowProfile(Plane(_Pt0, _ZW)));
		ppChilds.append(pp);	//pp.vis(2);
		//bd.vis(i);

		bdChilds.append(bd);
		nXLayers.append(-1);
		nYLayers.append(-1);
		nZLayers.append(-1);

		
	}
	int numChild = childs.length();
	int bHasChilds = numChild > 0;
	

	if (!bDrag)
	{ 
		//reportNotice("\nassigning childs "+childs.length());
	//Set parent/child relations	

		String sItemEntries[0];
		int nItemLayers[0];


		for (int i=0;i<childs.length();i++) 
		{ 
			TslInst& t = childs[i];
			Entity refs[] = t.entity();
			if (refs.length()<1)
			{ 
				continue;
			}
			Entity entRef = refs.first();
			
		// set reference of pack data to defining item entity
			{
				Map m= entRef.subMapX(kDataLink);
				m.setEntity(kScriptPack, _ThisInst);	
				entRef.setSubMapX(kDataLink, m);
			}
		// cumulate weight	
			Map m= t.subMapX(kData);
			{ 
				dWeight += m.getDouble("Weight");
				dVolume += m.getDouble("Volume");
			}
			t.setSubMapX(kData, m);

		// get item list data
			String itemEntry = entRef.formatObject("@(PosNum:D)");
			sItemEntries.append(itemEntry);
			nItemLayers.append(t.color());	
			// HSB-21994 item list order by layer
			// sItemList += (sItemList.length()>0?", ":" ")+itemEntry;

		// make sure child is never below the load plane of the pack
//			double dZOffset = _ZW.dotProduct(_Pt0-t.ptOrg());
//			if(dZOffset>dEps)
//			{ 
//				double dSpacer = t.hasPropDouble(sSpacerHeightName) ? t.propDouble(sSpacerHeightName) : 0;
//				t.transformBy(_ZW * (dSpacer+dZOffset));
//			}
	
		// Control color by stacking layer
		// collect stacking layer indices per direction
			Map mapLayers = getLayerIndices(bdChilds, nXLayers,nYLayers,nZLayers);	
			{ 
				int c = t.color();
				if (c!=nZLayers[i]+1)
				{ 
					t.setColor(nZLayers[i]+1);
					t.transformBy(Vector3d(0, 0, 0));
				}	
			}
			
			//reportNotice("\nassigning layer " +t.color() + " to item "+ i);

//			Map mapX = t.subMapX(kPackageChild);		
//			mapX.setString("ParentUid", _ThisInst.uniqueId());
//			mapX.setString("ParentHandle", _ThisInst.handle());
//				
//			CoordSys csChild = t.coordSys();
//			CoordSys csChildRel;
//			csChildRel.setToAlignCoordSys(
//				_Pt0, csParent.vecX(), csParent.vecY(), csParent.vecZ(),
//				csChild.ptOrg(), csChild.vecX(), csChild.vecY(), csChild.vecZ());
//			mapX.setPoint3d("ptRelOrg", csChildRel.ptOrg(), _kAbsolute);
//			mapX.setPoint3d("ptVecX", csChildRel.ptOrg() + csChildRel.vecX(), _kAbsolute);
//			mapX.setPoint3d("ptVecY", csChildRel.ptOrg() + csChildRel.vecY(), _kAbsolute);
//			mapX.setPoint3d("ptVecZ", csChildRel.ptOrg() + csChildRel.vecZ(), _kAbsolute);
//	
//			t.setSubMapX(kPackageChild,mapX);
			Map mapX = setPackageChildRef(t, _ThisInst);
		}//next i	
	
		
		//Compose parent mapX with Nesting info
		{ 
			Map mapX;	
			//mapX.setPlaneProfile("Shape", ppMaster);
			mapX.setString("MyHandle", _ThisInst.handle());
			mapX.setString("MyUid", _ThisInst.uniqueId());
			mapX.setPoint3d("ptOrg", _Pt0, _kRelative);
			mapX.setVector3d("vecX", _XW, _kScalable); // coordsys carries size
			mapX.setVector3d("vecY", _YW, _kScalable);
			mapX.setVector3d("vecZ", _ZW, _kScalable);
			
			//mapX.setMap("Layer", mapLayer); // stores the layer base points of the ortho directions
			
			_ThisInst.setSubMapX(kPackageParent,mapX);			
		}	
		
	//region Order item entries by layer and write HSB-21994 item list order by layer
		for (int i=0;i<sItemEntries.length();i++) 
			for (int j=0;j<sItemEntries.length()-1;j++) 
				if (nItemLayers[j]>nItemLayers[j+1])
				{
					nItemLayers.swap(j, j + 1);
					sItemEntries.swap(j, j + 1);
				}
	
		for (int i=0;i<sItemEntries.length();i++) 
			sItemList += (sItemList.length()>0?", ":" ")+sItemEntries[i];
		
	//endregion 


		
		
		//reportNotice("\nassigning childs ended");
	}



//endregion 

//region Get bounding body of pack and shadows

	PLine plShapes[0];
	Body bdPack(_Pt0, vecX, vecY, vecZ, dBoxDims[0], dBoxDims[1], dBoxDims[1], 0, 0, 1);
	{ 
		Body bodies[0];
		if (childs.length()<1)
			bodies.append(bdPack);
		else
			bodies = bdChilds;

		Body bd;
		for (int j=0;j<css.length();j++) 
		{ 			
			PlaneProfile pp(css[j]);
			Plane pn(_Pt0, css[j].vecZ());
			for (int i=0;i<bodies.length();i++) 
			{ 
				Body& bdi = bodies[i];
				if (bdi.isNull())
				{ 
					continue;
				}
				//bdi.vis(i);
				PlaneProfile ppi(css[j]);
				
				ppi.unionWith(bdi.shadowProfile(pn));
				ppi.shrink(-dEps);

			// Catch triangle connected shapes by adding a tiny rectangle // HSB-20893
				PlaneProfile ppx = pp;
				ppx.intersectWith(ppi);
				if (ppx.area()<U(1,2))
				{ 
					ppx.createRectangle(ppx.extentInDir(css[j].vecX()), css[j].vecX(), css[j].vecY());
					ppx.shrink(-dEps);
					ppi.unionWith(ppx);
					//Display dpx(i); dpx.draw(ppx,_kDrawFilled,40);;
				}

				if (ppi.area()>pow(dEps,2))
					pp.unionWith(ppi); 	
					
					
//				if (j==1)
//				{
//					pp.transformBy(pp.coordSys().vecZ() * U(10) * i);
//					Display dpx(i); dpx.draw(pp,_kDrawFilled,90);;
//				}					
					
					
					
					
			}//next i
			pp.shrink(dEps);	//pp.vis(2);

			PLine pl = getProfileHull(pp);			//pl.vis(j + 1);
			pl.simplify();
			plShapes.append(pl);
			
		// create simplified solid	
			if (pl.area()>pow(dEps,2))
			{ 
				if (bd.isNull())
					bd = Body(pl, pn.vecZ() * U(10e4), 0);
				else
					bd.intersectWith(Body(pl, pn.vecZ() * U(10e4), 0));				
			}
			else
				pp.vis(1);
				
				
				
		}//next d			

		if (!bd.isNull())
			bdPack=bd;//.vis(j);
		
		//{Body bdx = bdPack; bdx.transformBy(_YW * U(3000));bdx.vis(6);}
	}
	PlaneProfile ppSnap(cs);
	ppSnap.joinRing(plShapes[2],_kAdd);
	

	{ 
		Point3d pt = ppSnap.ptMid();
		_Pt0 = pt;
		pt+=vecX*.5*(dBoxDims[0]-ppSnap.dX());
		Vector3d vec = .5 * (vecX * dBoxDims[0] + vecY * dBoxDims[1]);
		PLine pl; pl.createRectangle(LineSeg(pt-vec, pt+vec), vecX, vecY);	
	
	// append default contour if in drag
		if (bDrag)
			ppSnap.joinRing(pl, _kAdd);
		ppSnap.vis(3);			
		//pl.vis(3);		

	}
	

		
//endregion 


//region Nest new items to pack
	Map mapNestingItems = _Map.getMap("NestingItem[]");
	if (mapNestingItems.length()>0)
	{ 
		//bDebug = true;
		
		Point3d ptZMax = _Pt0;
		if (childs.length()>0)
		{
			Point3d pts[] = Line(_Pt0, _ZW).orderPoints(plShapes[1].vertexPoints(true));
			ptZMax =pts.length()>0?pts.last():_Pt0;	
		}
		
		
		
	//region Nester Defaults
	// set nester data
		double dDuration = 1;
		int bNestInOpening = false;
		double dNestRotation = 360;//set value in degrees: 0 for any angle, 90 for rotations per 90 degrees, 360 for no rotations allowed
		
		double dGap;
	
		NesterData nd;
		nd.setAllowedRunTimeSeconds(dDuration); //seconds
		nd.setMinimumSpacing(dGap);
		nd.setChildOffsetX(0);
		nd.setGenerateDebugOutput(false);
		nd.setNesterToUse(_kNTRectangularNester);
	
		int bNest = _Map.getInt(kCallNester);
		
	//endregion 		
		
	//region Collects shapes of items to be nested
		NesterCaller nester;
		NesterChild ncs[0];			
	
		Entity ents[] = mapNestingItems.getEntityArray("ents", "", "ent");
		
		// get painter definition and sorting direction from first item
		String ftr, sSorting;
		if (ents.length()>0)
		{ 
			TslInst t = (TslInst)ents[0];
			String sPainter = t.propString(0);
			sSorting =  t.propString(1);
			PainterDefinition pd(sPainterCollection+sPainter);
			
			if (pd.bIsValid())	
				ftr = pd.formatToResolve();

		}
		int bAscending = sSorting == tAscending;
		int bDescending = sSorting == tDescending;
		
	//region Collect tags based on given format
		int nGroupIndices[ents.length()]; // indicating to which group the entity belongs to
		String tags[0];
		if (ftr.length()>0)
			for (int i = 0; i < ents.length(); i++)
			{
				Entity e = ents[i];
				TslInst t = (TslInst)e;
				Entity entDefines[] = t.entity();
				String tag;
				if (entDefines.length()>0)
					tag= entDefines.first().formatObject(ftr);
				tags.append(tag);
			}

	// order ascending or descending
		
		for (int i=0;i<tags.length();i++) 
			for (int j=0;j<tags.length()-1;j++) 
				if ((bAscending && tags[j]>tags[j+1]) || (bDescending && tags[j]<tags[j+1]))
				{
					ents.swap(j, j + 1);
					tags.swap(j, j + 1);
				}

	// Collect group indices
		int index;
		for (int i=0;i<tags.length();i++) 
		{ 
			if (i>0 && tags[i]!=tags[i-1])
			{ 
				index++;
			}
			nGroupIndices[i] = index;
		}
	//endregion				
		
		
		PlaneProfile pps[0];
		double dXCMax, dNetArea; // the net area of all childs
		for (int i=0;i<ents.length();i++) 
		{ 
			Entity& e = ents[i];
			Map m = e.subMapX(kData);
			PlaneProfile ppi = m.getPlaneProfile("shapeZ");
			PlaneProfile pp(CoordSys(ppi.coordSys().ptOrg(),_XW,_YW,_ZW));
			pp.unionWith(ppi);	
			//if (bDebug){ dp.color(i);dp.draw(pp,_kDrawFilled,50);}
			
			pps.append(pp); 	
			dNetArea += pp.area();
			dXCMax = pp.dX() > dXCMax ? pp.dX() : dXCMax;
			NesterChild nc(e.handle(), pp);
			nc.setNestInOpenings(bNestInOpening);
			nc.setRotationAllowance(dNestRotation);
			nester.addChild(nc);
			ncs.append(nc);
		}//next i		
	//endregion 	
			
	//region Run iterations of nester until no left overs
		int nMasterIndices[0],nLeftOverChilds[0];
		PlaneProfile ppSubMaster(CoordSys(ptZMax, _XW,_YW,_ZW));		
		ppSubMaster.joinRing(plShapes[2],_kAdd);

		Point3d ptm = ppSubMaster.ptMid(); 
		double dXMax = ppSubMaster.dX();
		double dYMax = ppSubMaster.dY();
		Point3d pt1 = ptm - .5 * (_XW * dXMax + _YW * dYMax);

		// pass in a shortened profile to stuff the childs instead of stretched out distribution
		double dXMin = dNetArea/dYMax*1.5;
		if (dXMin > dXMax)	dXMin = dXMax;
		else if(dXMin < dXCMax && dXCMax<dXMax)	dXMin = dXCMax;
		double dXRest = dXMax - dXMin;

		PlaneProfile ppNester; ppNester.createRectangle(LineSeg(pt1, pt1 + _XW *dXMin +  _YW * dYMax ), _XW, _YW);
		if (!bDebug || (bDebug && _bOnRecalc))
			runNester(nester, ppNester, nMasterIndices, nLeftOverChilds, nd);

		// if the initial attempt has failed increase x-length
		int cnt;
		while (!bDebug && nLeftOverChilds.length()>0 && cnt<10 && dXMin<dXMax)//dXM < (dXMaster - dXPar))
		{ 
			dXMin += dXRest/5;

			if (dXMin>dXMax){ break;}
			nester = NesterCaller();
			for (int j=0;j<ncs.length();j++) 
				nester.addChild(ncs[j]);

			ppNester.createRectangle(LineSeg(pt1, pt1 + _XW *dXMin +  _YW * dYMax ), _XW, _YW);	
			runNester(nester, ppNester, nMasterIndices, nLeftOverChilds, nd);//nester, ncs
			reportNotice("\nattempt " + (cnt+1) + " with dXMin "+ dXMin + " " + dXMax + " leftOvers " + nLeftOverChilds.length());	
			cnt++;
		}

	//region transform shapes
		for (int i=0; i<nMasterIndices.length(); i++) 
		{
			int nIndexMaster = nMasterIndices[i];
			int nChildIndices[] = nester.childListForMasterAt(nIndexMaster);
			CoordSys csWorldXformIntoMasters[] = nester.childWorldXformIntoMasterAt(nIndexMaster);
			if (nChildIndices.length()!=csWorldXformIntoMasters.length()) 
			{
				reportNotice("\n" + scriptName()+": " + T("|The nesting result is invalid!|"));
				continue;
			}
			
		// locate the childs within the master
			for (int c=0; c<nChildIndices.length(); c++) 
			{
				String strChild = nester.childOriginatorIdAt(nChildIndices[c]);
				Entity ent; ent.setFromHandle(strChild);
				TslInst t = (TslInst)ent;
				CoordSys cs = csWorldXformIntoMasters[c];

				int n = ents.find(ent);
				if (n>-1 && t.bIsValid())
				{ 	
					PlaneProfile& ppn = pps[n];
					cs.transformBy(_ZW * t.propDouble(T("|Spacer Height|")));
					ppn.transformBy(cs);	
					
//					if (!bDebug && t.bIsValid())
//					{
//						t.transformBy(cs);
//						Map mapX = setPackageChildRef(t, _ThisInst);
//						_Entity.append(t);
//					}
				}
			}
		}			
	//endregion 
	
	//region order profiles in X
		int nInds[0];
		PlaneProfile ppGroups[] = getGroupedProfiles(pps, nInds, ents);
//		for (int i=0;i<pps.length();i++) 
//		{ 
//			PlaneProfile pp = pps[i]; 
//			//pts.append(pp.ptMid() - _XW + .5 * pp.dX());
//			if (bDebug){ dp.color(nInds[i]);dp.draw(pp,_kDrawFilled,80);}
//		}//next i				
	//endregion 

	//region transform shapes
		for (int i=0; i<nMasterIndices.length(); i++) 
		{
			int nIndexMaster = nMasterIndices[i];
			int nChildIndices[] = nester.childListForMasterAt(nIndexMaster);
			CoordSys csWorldXformIntoMasters[] = nester.childWorldXformIntoMasterAt(nIndexMaster);
			if (nChildIndices.length()!=csWorldXformIntoMasters.length()) 
			{
				reportNotice("\n" + scriptName()+": " + T("|The nesting result is invalid!|"));
				continue;
			}
			
		// locate the childs within the master
			for (int c=0; c<nChildIndices.length(); c++) 
			{
				String strChild = nester.childOriginatorIdAt(nChildIndices[c]);
				Entity ent; ent.setFromHandle(strChild);
				TslInst t = (TslInst)ent;
				CoordSys cs = csWorldXformIntoMasters[c];

				int n = ents.find(ent);
				if (n>-1 && t.bIsValid())
				{ 	
					PlaneProfile& ppn = pps[n];
					int ind = nInds[n]; // the index of the grouped profile
					PlaneProfile ppg = ppGroups[ind];
					if (bDebug)dp.draw(ppg.extentInDir(_XW));
					
					Vector3d vecMid = _YW * _YW.dotProduct(ptm - ppg.extentInDir(_XW).ptMid());
					ppn.transformBy(vecMid);	
					cs.transformBy(vecMid);
					cs.transformBy(_ZW * t.propDouble(T("|Spacer Height|")));
			
					if (!bDebug && t.bIsValid())
					{
						t.transformBy(cs);
						Map mapX = setPackageChildRef(t, _ThisInst);
						_Entity.append(t);
					}
				}
			}
		}			
	//endregion

		if (bDebug)
			for (int i=0;i<pps.length();i++) 
			{ 
				dp.color(nInds[i]);
				dp.draw(pps[i],_kDrawFilled,80);
			}//next i	

	//endregion

		
		if (bDebug)
		{
			dp.draw(plShapes[2]);
			dp.draw(scriptName(), _Pt0, _XW, _YW, 1, 0);
			return;
		}
		else
		{
			_Map.removeAt("NestingItem[]", true);
		}

	}
//endregion 



{ 
		PlaneProfile ppMax, ppOthers[0];
		Map mapParents[] = getTruckDefinitions();
		TslInst newParent = findIntersectingParent(mapParents, ppSnap, ppMax, ppOthers);
}


//region On Drag show potential Stacks intersecting the package
	if ((bDrag || bOnDragEnd) && !bDragTag)
	{
		PlaneProfile ppMax, ppOthers[0];
		if (bDrag)ppSnap.transformBy(vecOffsetApplied);
		
		Map mapParents[] = getTruckDefinitions();
		TslInst newParent = findIntersectingParent(mapParents, ppSnap, ppMax, ppOthers);

		int bNewIsValid = newParent.bIsValid();
		int bCurIsValid = tslParent.bIsValid();
		int bReleaseParent = (bCurIsValid && bNewIsValid && newParent != tslParent) || (bCurIsValid && !bNewIsValid);
		int bAssignParent = (bCurIsValid && bNewIsValid && newParent != tslParent) || (!bCurIsValid && bNewIsValid);

		//reportNotice("\n"+scriptName() + " "+bDrag+bOnDragEnd+" release/assign " + bCurIsValid +bNewIsValid+bReleaseParent+bAssignParent);

		if (bOnDragEnd && bIsLocationGrip)
		{ 
		// release current parent if different
			//reportNotice("\nparent " + bCurIsValid + ", newParent " + bNewIsValid + " release/assign " + bReleaseParent+bAssignParent);
			if (bReleaseParent)
			{ 
				int bOk = releaseParent(tslParent, _ThisInst );	
				if (bOk && _ThisInst.color()>0)_ThisInst.setColor(0);
				//if(bDebug)				reportNotice("\nrelease " + bOk);
			}	
		// write to new parent
			if (bAssignParent)
			{ 
				int bOk = assignParent(newParent, _ThisInst );	
				//if(bDebug)				reportNotice("\nassign " + bOk);				
			}
			setExecutionLoops(2);		
		}
		else
		{ 
		// draw Stack snap
			drawSnap(ppMax, dViewHeight/300, Vector3d(0,0,0), darkyellow, 60); 
			for (int i=0;i<ppOthers.length();i++) 
			{ 
				drawSnap(ppOthers[i], dViewHeight/400, Vector3d(0,0,0), lightblue, 60); 	 
			}//next i
	
		// draw pack
			int c = bReleaseParent && !bAssignParent ? red : lightblue;
			//reportNotice("\nc "+ c +" release/assign " + bCurIsValid +bNewIsValid+bReleaseParent+bAssignParent);
			drawPLine(plShapes[2], vecOffsetApplied, c, 50,0, dpPlan);
			drawBodies(bdChilds, vecOffsetApplied, c, 70 );			
		}

		return;
	}
//endregion 

//region Grip Managment #GM
	
	//Tag
	Point3d ptTagPlan = ppSnap.ptMid()-_XW*(.5*ppSnap.dX()+3*textHeight);
	String text = _ThisInst.formatObject(sFormat, mapAdd);
	if (text.length() < 1 && bDebug)text = scriptName();
	sFormat.setDefinesFormatting(_ThisInst, mapAdd);
	
	// Tagging Grip
	int nTagPlan = getGripIndexByName(_Grip, kGripTagPlan);	
	if (nTagPlan>-1)
	{
		//double z = ptTagPlan.Z();
		ptTagPlan = _Grip[nTagPlan].ptLoc();
		//ptTagPlan.setZ(z);
	}	
	
	if (bDragTag && !bOnDragEnd)
	{ 
		drawTag("Pack", ptTagPlan, sDimStyle, textHeight, dpText);
		return;
	}

	// remove any shape grip, append missing grips
	if (indexOfMovedGrip<0)
	{ 
		for (int i=_Grip.length()-1; i>=0 ; i--) 
		{ 
			String name =_Grip[i].name();
			int bOk;
			for (int j=0;j<kDirKeys.length();j++) 
			{ 
				if (name.find(kDirKeys[j],0,false)==0)
				{ 
					bOk = true;
					break;
				}
 
			}//next j
			if (bOk)
				_Grip.removeAt(i);	
		}//next i
		
	// append/remove tag grip
		
		if (nTagPlan<0 && text.length()>0)
		{ 			
			Grip grip = createGrip(ptTagPlan, _kGSTCircle, kGripTagPlan, _XW, _YW, 40, T("|Moves the location of the tag in plan view|"));
			_Grip.append(grip);
		}
		else if (nTagPlan>-1 && text.length()<1)
			_Grip.removeAt(nTagPlan);
	}			


	PlaneProfile ppShapes[0];
	for (int i=0;i<plShapes.length();i++) 
	{ 		
		CoordSys csi = css[i];
		String key = kDirKeys[i];
		PLine& plShape = plShapes[i];	//plShape.vis(i);
		plShape.simplify();
		Point3d ptsShape[]= plShape.vertexPoints(true);
		PlaneProfile ppShape(css[i]);
		ppShape.joinRing(plShape,_kAdd);
		ppShapes.append(ppShape);
		
		
		if (bDrag){ continue;}// do not readd grips during dragging
		//if (i == 2 && dSpacerHeight > 0)ppShape.transformBy(-_ZW * dSpacerHeight);
		
		Point3d ptsC[0];
		ptsC.append(ptsShape);
		addMidPoints(ppShape, ptsC);
		
		// move points of base plane by Spacer height
		if (dSpacerHeight>dEps)
			for (int i=0;i<ptsC.length();i++) 
				if (_ZW.dotProduct(ptsC[i]-_Pt0)<=dEps)
				{
					ptsC[i].transformBy(-_ZW * dSpacerHeight);
					ptsC[i].vis(6);
				}


		for (int p=0;p<ptsC.length();p++) 
		{ 
			ptsC[p].vis(i+4); 			 
		}//next p
		
		
		for (int p=0;p<ptsC.length();p++) 
		{ 
			Point3d pt= ptsC[p]; 

			Grip grip;
			grip.setPtLoc(pt);
			grip.setVecX(csi.vecX());
			grip.setVecY(csi.vecY());
			grip.setColor(81);
			grip.setShapeType(_kGSTCircle);

		// dump the handle of the parent in the name to retrieve it during dragging	
			String name = key + i +(tslParent.bIsValid() ? "_" + tslParent.handle() : "");
			//reportNotice("\nAdding grip " + i + " " + name);
			// dumping a map also works
//			String name = key + i;
//			if (tslParent.bIsValid())
//			{ 
//				Map map;
//				map.setEntity("parent", tslParent);
//				String sMapDX = map.getDxContent(true);	
//				name += "_"+sMapDX;
//			}
			
			grip.setName(name);

			if (i==2) // model / plan view
			{ 
				grip.addHideDirection(csi.vecX());
				grip.addHideDirection(-csi.vecX());
				grip.addHideDirection(csi.vecY());
				grip.addHideDirection(-csi.vecY());				
			}
			else // sectional
			{ 
				grip.addViewDirection(csi.vecZ());
				grip.addViewDirection(-csi.vecZ());				
			}

			
			grip.setToolTip(T("|Moves the pack by selected vertex|"));	
			
			_Grip.append(grip); 
		}//next i		
		
		
		

	}//next i
	

	// set geometry
	if (childs.length()>0)
	{ 
		if (ppShapes[2].dX()>dLength) dLength.set(ppShapes[2].dX());
		if (ppShapes[2].dY()>dLength)dWidth.set(ppShapes[2].dY());
		if (ppShapes[1].dY()>dLength)dHeight.set(ppShapes[1].dY());
		
//		dLength.setReadOnly(dLength > 0 ? _kReadOnly : false);
//		dWidth.setReadOnly(dWidth > 0 ? _kReadOnly : false);
//		dHeight.setReadOnly(dHeight > 0 ? _kReadOnly : false);
		
	}



//endregion 

//region Draw

	if (dSpacerHeight>dEps && plShapes.length()>2)
		drawSpacer(plShapes[2], dSpacerHeight);	
	{PLine plines[] = { plShapes[0]}; drawPLines(plines, Vector3d(), nColorPack, 0,0);}
	{PLine plines[] = { plShapes[1]}; drawPLines(plines, Vector3d(), nColorPack, 0,0);}
	drawPLine(plShapes[2], Vector3d(),nColorPack, bHasChilds?90:20,bHasChilds?0:80, dpPlan);
	drawPLine(plShapes[2], Vector3d(), nColorPack, 80,bHasChilds?98:80, dpModel);//
	drawTag(text, ptTagPlan, sDimStyle, textHeight, dpText);
	
	if (bIMHidden)
		drawBody(bdPack, nColorPack, 30, dp);
	else
	{
		drawBody(bdPack, nColorPack, 99, dp);//dpInvisible);
		//drawWireframe(bdPack, Vector3d(), nColorPack, 20,_bOnGripPointDrag?60:90);
	}
	//drawBody(bdPack, nColorPack, 90, dpModel);	
	_Map.setPlaneProfile("ShapeY", ppShapes[1]);
	_Map.setPlaneProfile("ShapeZ", ppShapes[2]);
	_Map.setPlaneProfile("Snap", ppSnap);
	
	
	
//endregion 

//region Trigger

//region Trigger AddItems
	String sTriggerAddItems = T("|Add Items|");
	addRecalcTrigger(_kContextRoot, sTriggerAddItems );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddItems)
	{
		
	// prompt for entities
		Entity entsX[0];
		PrEntity ssE(T("|Select stackable items|"), TslInst());
		if (ssE.go())
			entsX.append(ssE.set());
			
	// Accept only tsls of certain scriptNames		
		for (int i=entsX.length()-1; i>=0 ; i--) 
		{ 
			TslInst t = (TslInst)entsX[i];
			String name = t.scriptName();
			if (sChildScripts.findNoCase(name,-1)<0)
				entsX.removeAt(i);			
		}

		Map mapArgs = getItemShadowMap(entsX);
		PlaneProfile pp = mapArgs.getPlaneProfile("pp");
		Point3d ptFrom = pp.ptMid()-vecX*.5*pp.dX();
		Point3d ptTo = ptFrom;
		mapArgs.setPoint3d("ptFrom", ptFrom);
		mapArgs.setPlaneProfile("ppSnap", ppSnap);
		
	//region JigMoveItem
	
		PrPoint ssP(T("|Pick location|, ") + T("|<Enter>| to keep current location"), ptFrom);
		//ssP.setSnapMode(0);
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigMoveItem, mapArgs); 
	        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
	        
	        if (nGoJig == _kOk)
	            ptTo = ssP.value();
	        else if (nGoJig == _kCancel)
	            return; 
	    }
	    Vector3d vec = ptTo - ptFrom;
	    
	//End JigMoveItem//endregion 

	// release from existing parent
		for (int i=0;i<entsX.length();i++) 
		{ 
			Entity& e = entsX[i];
			if (ents.find(e)>-1){ continue;}
			_Entity.append(e);
			
		// Get parent if existant
			// pack
			Map mapX =e.subMapX(kPackageParent);
			String parentUID = mapX.getString("ParentHandle");
			Entity parent; parent.setFromHandle(parentUID);	
			if (parent.bIsValid())
			{ 
				int bOk = releaseParent(parent, e);
				if (bOk) e.transformBy(vec);
				reportNotice("\n" + e.handle() + e.formatObject("@(ScriptName) @(Description) ")+ (bOk ? "" : " not") + " released");
			}			
			// stack
			else
			{ 
				mapX =e.subMapX(kTruckParent);
				parentUID = mapX.getString("ParentHandle");
				parent.setFromHandle(parentUID);	
				if (parent.bIsValid())
				{ 
					int bOk = releaseParent(parent, e);
					if (bOk) e.transformBy(vec);
					reportNotice("\n" + e.handle() + e.formatObject("@(ScriptName) @(Description) ")+ (bOk ? "" : " not") + " released");
				}	
				else if (!vec.bIsZeroLength())
					e.transformBy(vec);
				
			}
			
			
			
		}//next i

		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger AddNestedItems
	String sTriggerAddNestedItems = T("|Add Nested Items|");
	addRecalcTrigger(_kContextRoot, sTriggerAddNestedItems );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddNestedItems)
	{
	// prompt for entities
		Entity entsX[0];
		PrEntity ssE(T("|Select stackable items|"), TslInst());
		if (ssE.go())
			entsX.append(ssE.set());
			
	// Accept only tsls of certain scriptNames		
		for (int i=entsX.length()-1; i>=0 ; i--) 
		{ 
			TslInst t = (TslInst)entsX[i];
			String name = t.scriptName();
			if (sChildScripts.findNoCase(name,-1)<0)
				entsX.removeAt(i);			
		}
		
		if (entsX.length()>0)
		{ 
			Map mapItems;
			mapItems.setEntityArray(entsX, true, "ents", "", "ent");
			_Map.setMap("NestingItem[]", mapItems);
		}

		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger RemoveItems
	String sTriggerRemoveItems = T("|Remove Items|");
	if (childs.length()>0)addRecalcTrigger(_kContextRoot, sTriggerRemoveItems );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveItems)
	{
	// prompt for entities
		Entity entsX[0];
		PrEntity ssE(T("|Select items to be removed|"), TslInst());
		if (ssE.go())
			entsX.append(ssE.set());
			
		for (int i=entsX.length()-1; i>=0 ; i--) 
			if (_Entity.find(entsX[i])<0)
				entsX.removeAt(i);

		Map mapArgs = getItemShadowMap(entsX);
		PlaneProfile pp = mapArgs.getPlaneProfile("pp");
		Point3d ptFrom = pp.ptMid();
		Point3d ptTo = ptFrom;
		mapArgs.setPoint3d("ptFrom", ptFrom);
		

	//region Show Jig
		PrPoint ssP(T("|Pick location|"), ptFrom);
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigMoveItem, mapArgs); 
	        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
	        
	        if (nGoJig == _kOk)
	            ptTo = ssP.value();
	        else if (nGoJig == _kCancel)
	            return; 
	    }
	    Vector3d vec = ptTo - ptFrom;
	//End Show Jig//endregion 

		
		for (int i=0;i<entsX.length();i++) 
		{
			Entity& e = entsX[i];
			String subMapXKeys[] = e.subMapXKeys();
			if (subMapXKeys.findNoCase(kPackageParent,-1)>-1)
			{ 
				e.removeSubMapX(kPackageParent);	
				//if (bDebug)
				reportMessage("\n" +kPackageParent + " removed from " + e.formatObject("@(ScriptName) @(description)"));	
			}
			if (subMapXKeys.findNoCase(kTruckParent,-1)>-1)
			{ 
				e.removeSubMapX(kTruckParent);	
				//if (bDebug)
				reportMessage("\n" +kTruckParent + " removed from " + e.formatObject("@(ScriptName) @(description)"));	
			}
			int n = _Entity.find(e);
			if (n>-1)
				_Entity.removeAt(n);
			e.setColor(0);
			e.transformBy(vec); 
		}
		
	// reset default package size	
		if (_Entity.length()<1)
		{ 
			dLength.set(0);
			dWidth.set(0);
			dHeight.set(0);
			
		}
		

		setExecutionLoops(2);
		return;
	}//endregion	


//END Trigger //endregion	



//region Store formatting data
	{

		Map m= _ThisInst.subMapX(kData);
		
		m.setInt("QuantityItems", numChild);
		m.setDouble("Weight", dWeight, _kNoUnit);
		m.setDouble("Volume", dVolume, _kVolume);
		m.setDouble("Length", dLength, _kLength);
		m.setDouble("Width", dWidth, _kLength);
		m.setDouble("Height", dHeight, _kLength);
		m.setPoint3d("COG", ptCOG);
		m.setString("ItemList", sItemList);
		m.setString("Description", sDescription); // store untranslated
		_ThisInst.setSubMapX(kData, m);
	}
//endregion 




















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
        <int nm="BreakPoint" vl="396" />
        <int nm="BreakPoint" vl="396" />
        <int nm="BreakPoint" vl="2133" />
        <int nm="BreakPoint" vl="1919" />
        <int nm="BreakPoint" vl="1905" />
        <int nm="BreakPoint" vl="1726" />
        <int nm="BreakPoint" vl="2110" />
        <int nm="BreakPoint" vl="1860" />
        <int nm="BreakPoint" vl="2135" />
        <int nm="BreakPoint" vl="1577" />
        <int nm="BreakPoint" vl="1526" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21677 drag jigs made more transparent" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="6/3/2024 2:03:26 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21994 item list ordered by layer index" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="5/10/2024 10:23:56 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20285 tag does not contribute to snap points anymore" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="1/8/2024 1:22:59 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20893 catching tolerance issue in hidden mode" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="12/22/2023 2:37:40 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20750 debug message removed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="12/1/2023 3:00:44 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20724 bugfix model display" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="11/24/2023 1:05:36 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20724 supports automatic layer nesting as context command" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="11/24/2023 12:13:52 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19662 drag behaviour improved when stacked and packed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="11/17/2023 3:43:57 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 color updating enhanced, grip color changed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="11/8/2023 4:47:25 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 reference link renamed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="10/24/2023 3:44:22 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 first beta release" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="10/18/2023 5:16:47 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 data export added" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="10/12/2023 5:51:09 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 dragging behaviour improved" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="10/6/2023 5:45:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 initial version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="9/29/2023 4:00:57 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End