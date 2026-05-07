#Version 8
#BeginDescription
#Versions
Version 1.2 24.10.2023 HSB-19659 reference link renamed , Author Thorsten Huck
Version 1.1 19.10.2023 HSB-19659 additional properties to distinguish between inside/between packs spacers
Version 1.0 18.10.2023 HSB-19659 first beta release , Author Thorsten Huck


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents

//region Part #1
//region <History>
// #Versions
// 1.2 24.10.2023 HSB-19659 reference link renamed , Author Thorsten Huck
// 1.1 19.10.2023 HSB-19659 additional properties to distinguish between inside/between packs spacers , Author Thorsten Huck
// 1.0 18.10.2023 HSB-19659 first beta release , Author Thorsten Huck

/// <insert Lang=en>
/// Select stack entities or packs
/// </insert>

// <summary Lang=en>
// This tsl creates spacers of a stacking 
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "StackSpacer")) TSLCONTENT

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

	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
	//endregion 	
	
	String kRevertDirection="revertDirection", tFixed = T("|Fixed|"), tEven=T("|Even|"), tVertex= T("|Vertex Points|");
	
	String kLinkData = "DataLink", kScriptItem="StackItem", kScriptPack="StackPack", kScriptStack="StackEntity";
	String sParentScripts[] = { kScriptPack, kScriptStack};	

	String sDefinitions[] = TruckDefinition().getAllEntryNames();
	String sTruckDefinitionPropertyName=T("|Definition|"); // used to query the truck definition name from property of tsl
	

	Display dpModel(-1),dpPlan(-1),dpModelPlan(-1), dp(-1), dpInvisible(-1), dpSide(-1);
	dpPlan.addViewDirection(_ZW);
	dpModel.addHideDirection(_ZW);
	dpModel.addHideDirection(-_ZW);
	
	dpSide.addViewDirection(_YW);
	dpSide.addViewDirection(-_YW);
	
	dpInvisible.addViewDirection(-_ZW);
	
//	_ThisInst.setDrawOrderToFront(5000000);
	int bParentMode = _Map.getInt("StackMode");
//end Constants//endregion

//region Functions

//region Draw Functions


	//region Function drawSpacerSection
	// draws a spacer section symbol
	// pp: the shape
	// display: the display to be used
	// color: aca or rgb
	// transparencyWire: the transparency of any linework
	// transparency: an optional transparent filling
	void drawSpacerSection(PlaneProfile pp, Display display, int color, int transparencyWire, int transparency)
	{ 
		if (color<256)
			display.color(color);
		else
			display.trueColor(color);
			
		CoordSys cs = pp.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();
		
		if (transparency>0)
		{ 
			display.draw(pp,_kDrawFilled,transparency );
		}
		
		
		display.transparency(transparencyWire);
		display.draw(pp);
		display.draw(pp.extentInDir(vecX));
		display.draw(pp.extentInDir(-vecY));
		
	
	}//End drawSpacerSection //endregion
	
	//region Function drawDimensions
	// draws a dimline of the spacer locations
	void drawDimensions(PlaneProfile pps[], Display dispModel, Display dispPlan, Point3d ptLoc)
	{ 
		Point3d ptsX[0], pts[0];
		
		
		for (int i=0;i<pps.length();i++) 
		{ 
			PlaneProfile pp= pps[i]; 
			ptsX.append(pp.ptMid());
			 
		}//next i
		
		
		for (int j=0;j<2;j++) 
		{ 
//			Display display(-1);
//			if (j == 0)display=dispPlan;
//			else if (j == 1)display=dispModel;
//			display.color(-1);
			
			
			
			DimLine dl (ptLoc -_ZW*U(300), _XW, j==0?_YW:_ZW); 
			dl.setUseDisplayTextHeight(true);
			Dim dim(dl,  pts,"<>",  "<>" ,_kDimPar, _kDimNone); 
			for (int i=0;i<ptsX.length();i++) 
			{ 
				dim.append(ptsX[i], "<>",  "<>"); 			 
			}//next i	
			

			if (j == 0)
			{
				dispPlan.color(-1);
				dispPlan.draw(dim);
			}
			else if (j == 1)
			{
				dispModel.color(-1);
				dispModel.draw(dim);
			}
			
		}//next j

	}//End drawDimensions //endregion
	
//endregion 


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

	//region Function getLoadProfilesInDir
	// returns the loading profiles of a truck definition specified as property of a tsl
	// ent: the tslInstance to query the truckDefinition from
	// vecDir: used to filter the normals of a loading plane
	PlaneProfile[] getLoadProfilesInDir(Entity ent, Vector3d vecDir)
	{ 		
		TslInst t = (TslInst)ent;
		PlaneProfile out[0];
		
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
					
				// test if parallel
					if (!csi.vecZ().isParallelTo(vecDir))
					{ 
						reportMessage("\nload profile not coplanar, refused " + i);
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
				reportMessage("\n" +  T("|Error| getLoadProfilesInDir(): ") +sDefinition + T(" |could not be retrieved from| ") + t.scriptName());
		}					 
		else
			reportMessage("\n" +  T("|Error| getLoadProfilesInDir(): ") +T(" |invalid tsl instance|"));

		return out;
	}//endregion 

	//region Function collectTslsByName
	// returns a list of tsl entities matching one of the specified names
	// and modifies the ents passed in
	// ents: the list of entities
	// names: a list of names to checked, empty = accept all
	TslInst[] collectTslsByName(Entity& ents[], String names[])
	{ 
		TslInst out[0];
		Entity entsOut[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t= (TslInst)ents[i]; 
			if (t.bIsValid() && (names.findNoCase(t.scriptName(),-1)>-1 || names.length()==0 ))
			{
				out.append(t);	
				entsOut.append(ents[i]);
			}
		}//next i
		ents = entsOut;
		return out;
	}//End collectTslsByName //endregion

	//region Function getDistributionDist
	// returns the qty of columns and alters the given interdistance
	int getDistributionParams(int mode,Vector3d vecDir, double& interdistance, Point3d pts[])
	{ 
		int out;
		double dist= interdistance;

		pts = Line(_Pt0,vecDir).orderPoints(pts);
		double dRange;
		if (pts.length()>0)
			dRange= vecDir.dotProduct(pts.last()-pts.first());

		if (dRange<=dEps)
		{ 
			interdistance = 0;
			return out;
		}

		if (mode==0 && dist>0)// fixed
			out = dRange / dist+1;
		else if (mode==1 && dist>0)// even
		{
			out = dRange / dist+.999999;
			dist = dRange / out;
		}
		else if (mode==2)// vertex
		{
			out = pts.length()-1;
			dist = 0;
		}	
		interdistance = dist;
		return out;
	}//End getDistributionDist //endregion

	//region Function collectDistributionPoints
	// returns
	// t: the tslInstance to 
	Point3d[] collectDistributionPoints(int distributionMode, Vector3d vecDir, double interdistance, Point3d pts[], double width)
	{ 
		Point3d out[0];
		for (int i=0;i<pts.length()-1;i++) 
		{ 
			Point3d pt1 = pts[i]; 
			Point3d pt2 = pts[i+1];
			
			Point3d ptsXi[] ={ pt1, pt2};
			double dist = interdistance;
			int n = getDistributionParams(distributionMode, vecDir, dist, ptsXi);
	
			ptsXi.setLength(0);
			for (int j=0;j<n;j++) 
			{ 
				pt1.vis(j);
				ptsXi.append(pt1);
				pt1 += vecDir * dist;
				
			}//next j
			out.append(ptsXi);
		}//next i
		
	// append last
		if (out.length()>0)
		{ 
			double dLast = vecDir.dotProduct(pts.last() - out.last());
			if (dLast>.5*width)
				out.append(pts.last());
		}		
		
		return out;
	}//End collectDistributionPoints //endregion

	//region Function getPlanProfiles
	// returns the intersecting planeprofiles in plan view
	// t: the tslInstance to 
	PlaneProfile[] getXYProfiles(Point3d pts[],double width, PlaneProfile parentShape,Display display, int color, int transparencyWire, int transparency, int bDraw)
	{ 
		PlaneProfile out[0];

		if (color<256)
			display.color(color);
		else
			display.trueColor(color);

		CoordSys cs = parentShape.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();
		
		Vector3d vec = .5 * vecX * width + vecY * U(10e6);


		for (int i=0;i<pts.length();i++) 
		{ 
			Point3d pt = pts[i]; 
			LineSeg seg(pt - vec, pt + vec);

			PlaneProfile pp;
			pp.createRectangle(seg, vecX, vecY);
			pp.intersectWith(parentShape);
			if (pp.area()<pow(width,2))
			{ 
				continue;
			}
			
			if (bDraw)
			{ 
				if (transparency>0)
					display.draw(pp, _kDrawFilled,transparency);
				display.transparency(transparencyWire);
				display.draw(pp);				
			}
	
			out.append(pp);
		}//next i		
	
		return out;
	}//End getXYProfiles //endregion

	//region Function collectIntersectingItems
	// returns
	// t: the tslInstance to 
	TslInst[] collectIntersectingItems(PlaneProfile ppMe, TslInst items[], PlaneProfile ppItems[], Body& bodiesMe[])
	{ 
		TslInst out[0];
		Body bodies[0];
		bodies = bodiesMe;
		bodiesMe.setLength(0);
		
		//{ Display dp(6); dp.draw(ppMe,_kDrawFilled, 0);}
		if (items.length()!=ppItems.length() || items.length()!=bodies.length())
		{ 
			reportMessage(TN("|Bad input data|"));
			return out;
		}

		for (int i=0;i<items.length();i++) 
		{ 
			TslInst t = items[i];
			PlaneProfile pp = ppItems[i];
			
			pp.intersectWith(ppMe);
			if (pp.area()>pow(U(5),2))
			{ 
				bodiesMe.append(bodies[i]);
				//{ Display dp(i); dp.draw(ppItems[i],_kDrawFilled, 60);}
				out.append(t);
			}
		}//next i		

		return out;
	}//End collectIntersectingItems //endregion

	//region Function getStackables
	// returns true/false if a stack was foud in the selection set
	// appends potential packs
	// tsls: the tslInstances of the selection set
	int getStackables(TslInst tsls[],TslInst& stack, TslInst& packs[], int bCollectChildPacks)
	{ 
		int out;

		for (int i=0;i<tsls.length();i++) 
		{ 
			TslInst t = tsls[i];
			int bIsStack = t.scriptName().find(kScriptStack, 0, false) == 0;
			int bIsPack = t.scriptName().find(kScriptPack, 0, false) == 0;
			
		// append stack and packs of the stack	
			if (bIsStack && !stack.bIsValid())
			{ 
				stack = t;
				out = true;
			}
			else if (bIsPack && packs.find(t)<0)
			{
				packs.append(t);
			}
		}//next i

		if (out && bCollectChildPacks)
		{ 
			Entity ents[] = stack.entity();
			for (int j=0;j<ents.length();j++) 
			{ 
				TslInst tp = (TslInst)ents[j]; 
				if (tp.scriptName()==kScriptPack && packs.find(tp)<0)
					packs.append(tp);
			}//next j			
		}

		return out;
	}//End getStackables //endregion

//region deprecated functions
		 
//	//region Function filterCloseItems
//	// returns
//	// segMe: the extents of the reference item
//	// siblings: the items or packs of the parent
//	// vecX, vecZ: the coordSys of the test
//	// bDraw: flag to draw the result
//	TslInst[] filterCloseItems(PlaneProfile ppMe, TslInst items[], int bDraw)
//	{ 
//		TslInst out[0];
//		
//		CoordSys cs = ppMe.coordSys();
//		Vector3d vecX = cs.vecX();
//		Vector3d vecZ = cs.vecZ();
//		
//		LineSeg segMe = ppMe.extentInDir(vecX);
//		
//		Point3d ptm = segMe.ptMid();
//		
//		if (bDraw)
//		{ 
//			dp.color(40);
//			PLine circMe;
//			circMe.createCircle(segMe.ptMid(), vecZ, segMe.length() * .5);
//			dp.draw(circMe);
//		}
//
//		for (int i=0;i<items.length();i++) 
//		{ 
//			TslInst t = items[i];
//			PlaneProfile pp(cs);
//			pp.unionWith(t.realBody().shadowProfile(Plane(ptm, vecZ)));
//			LineSeg seg = pp.extentInDir(vecX);
//			Point3d ptmi = seg.ptMid();
//			
//			double dist = (ptmi - ptm).length();
//			if (dist < .5 * (seg.length() + segMe.length()))
//			{ 	
//				if (bDraw)
//				{
//					dp.color(i);
//					PLine circ;
//					circ.createCircle(ptmi, vecZ, seg.length() * .5);	
//					dp.draw(circ);
//				}
//				out.append(t);
//			} 
//		}//next i		
//	
//		return out;
//	}//End filterCloseItems //endregion

//	//region Function getIntersectingLumps
//	// returns
//	// t: the tslInstance to 
//	Body[] getIntersectingLumps(PlaneProfile ppMe, TslInst items[], Body bodies[])
//	{ 
//		Body out[0];
//		if (items.length()!=bodies.length())
//		{ 
//			reportMessage(TN("|Bad input data|"));
//			return out;
//		}		
//		
//		
//		PLine pl;
//		CoordSys cs = ppMe.coordSys();
//		Vector3d vecX = cs.vecX();
//		Vector3d vecY = cs.vecY();
//		Vector3d vecZ = cs.vecZ();
//		pl.createRectangle(ppMe.extentInDir(vecX), vecX, vecY);
//		Body bdTest(pl, vecZ * U(10e5), 0);
//		
//		
//		for (int i=0;i<bodies.length();i++) 
//		{ 
//			bodies[i].intersectWith(bdTest);
//			if (!bodies[i].isNull())
//			{ 
//				out.append(bodies[i]);
//			} 
//		}//next i
//		
//		
//		
//		return out;
//	
//	}//End getIntersectingLumps //endregion

//endregion

//End Functions //endregion

//region JIGS
	String kJigGripDistribute = "JigGripDistribute";

//GripDistribution
	if (_bOnJig && _kExecuteKey== kJigGripDistribute) 
	{
		Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point
		Point3d pts[] = _Map.getPoint3dArray("pts");
		Point3d ptLoc = _Map.getPoint3d("ptLoc");
		pts.append(ptJig);

		Vector3d vecDir = _Map.getVector3d("vecDir");

		if (pts.length()>1 && vecDir.dotProduct(pts.last()-pts[pts.length()-2])<0)
			vecDir *= -1;
		
		
		double dWidth = _Map.getDouble("width");
		double textHeight = _Map.getDouble("textHeight");
		double dInterdistance = _Map.getDouble("interdistance");
		int nDistributionMode = _Map.getInt("distributionMode");
		PlaneProfile ppParent = _Map.getPlaneProfile("parentShape");
		
		Point3d ptsX[] = collectDistributionPoints(nDistributionMode, vecDir, dInterdistance, pts, dWidth);
		PlaneProfile pps[] = getXYProfiles(ptsX, dWidth, ppParent, dp, darkyellow, 0,60, true);		
		if(textHeight>0 && pps.length()>1)drawDimensions(pps, dpModel, dpPlan, ptLoc);
		
		return;		
	}
//endregion 

//region PreRequisites Painters and Dimstyles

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
	
category = T("|Geometry Spacer|");
	String sWidth1Name=T("|Width between packs|");	
	PropDouble dWidth1(nDoubleIndex++, U(100), sWidth1Name);	
	dWidth1.setDescription(T("|Defines the width of the spacers|"));
	dWidth1.setCategory(category);
	
	String sLengthName=T("|Length| 1");	
	PropDouble dLength1(nDoubleIndex++, U(0), sLengthName);	
	dLength1.setDescription(T("|Defines the length of the spacers.|, ") + T("|0 = Auto|"));
	dLength1.setCategory(category);
	dLength1.setReadOnly(_kHidden);

	String sWidth2Name=T("|Width inside packs|");	
	PropDouble dWidth2(nDoubleIndex++, U(150), sWidth2Name);	
	dWidth2.setDescription(T("|Defines the width of the spacers|"));
	dWidth2.setCategory(category);
	
	String sLength2Name=T("|Length| 2");	
	PropDouble dLength2(nDoubleIndex++, U(0), sLength2Name);	
	dLength2.setDescription(T("|Defines the length of the spacers.|, ") + T("|0 = Auto|"));
	dLength2.setCategory(category);
	dLength2.setReadOnly(_kHidden);
	

category = T("|Distribution|");

	String sInterdistance=T("|Interdistance|") ;	
	PropDouble dInterdistance (nDoubleIndex++, U(1000), sInterdistance,_kLength);
	dInterdistance.setCategory(category);
	dInterdistance.setDescription(T("|Defines the interdistance or the quantity of connectors|"));

	String sDistributionModeName=T("|Mode|");	
	String sDistributionModes[] ={ tFixed, tEven, tVertex};
	PropString sDistributionMode(nStringIndex++, sDistributionModes, sDistributionModeName);	
	sDistributionMode.setDescription(T("|Defines the DistributionMode|"));
	sDistributionMode.setCategory(category);	

category = T("|Display|");

	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(nStringIndex++, sDimStyles, sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the Dimstyle|"));
	sDimStyle.setCategory(category);
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	if (_DimStyles.findNoCase(dimStyle ,- 1) < 0)dimStyle = _DimStyles.first();

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(100), sTextHeightName,_kLength);	
	dTextHeight.setDescription(T("|Defines the text height|") + T(", |0 = do not show dimension|"));
	dTextHeight.setCategory(category);

//End Properties//endregion 

//End Part #1 //endregion 

//region OnInsert #1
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
		PrEntity ssE(T("|Select stacks or packages|"), TslInst());
		if (ssE.go())
			_Entity.append(ssE.set());
	}			
//endregion 

//region Standards
	Vector3d vecX = _XW;
	Vector3d vecY = _YW;
	Vector3d vecZ = _ZW;
	Line lnX (_Pt0, vecX);

	int nDistributionMode = sDistributionModes.findNoCase(sDistributionMode ,- 1);
	double textHeight = dTextHeight;

	dpPlan.dimStyle(dimStyle);	
	dpPlan.textHeight(textHeight);
	dpModel.dimStyle(dimStyle);
	dpModel.textHeight(textHeight);

	String names[]={ kScriptPack, kScriptStack};	
	TslInst tsls[] = collectTslsByName(_Entity, names);
	if (tsls.length()<1)
	{ 
		reportMessage(TN("|Invalid selection set.|"));
		eraseInstance();
		return;
	}

	
	TslInst packs[0], stack;
	int bHasStack = getStackables(tsls,stack, packs, bParentMode); // if in stackEntity mode collect all linked packs
	int bHasPacks = packs.length() > 0;

	
// CoordSys
	Point3d ptRef = bParentMode?stack.ptOrg():_Pt0;	
	if (bParentMode== 0 && packs.length()>0)
		ptRef = packs.first().ptOrg();
	CoordSys csRef (ptRef, vecX, vecY, vecZ);

// Get common Z-Projection
	PlaneProfile ppParent(csRef);
	if (bHasStack && bParentMode)
	{ 
		setDependencyOnEntity(stack);
		PlaneProfile pps[] = getLoadProfilesInDir(stack, vecZ);
		for (int j=0;j<pps.length();j++) 
			ppParent.unionWith(pps[j]);
	}	
	for (int i=0;i<packs.length();i++) 
	{
		ppParent.unionWith(packs[i].map().getPlaneProfile("ShapeZ")); 
	}

	//ppParent.vis(6);
	
//endregion 

//region OnInsert #2
	if(_bOnInsert)
	{

		String prompt = T("|Pick point|");
		
		if (bHasStack)
			_Pt0 = stack.ptOrg() - (vecX + vecZ) * 3 * textHeight;
		else
			_Pt0 = ppParent.ptMid() - vecX *.5*ppParent.dX()- (vecX + vecZ) * 3 * textHeight;	
		_Pt0 -= vecY * (.5 * ppParent.dY()+3 * textHeight);

		Point3d pts[0];
		prompt = T("|Pick next point [Fixed/Even/Vertex/Undo]|");
		
		PrPoint ssP(prompt);
	    Map mapArgs;

	    mapArgs.setInt("_Highlight", in3dGraphicsMode()); 
	    mapArgs.setPoint3dArray("pts", pts);
	    mapArgs.setPoint3d("ptLoc", _Pt0);
	    mapArgs.setVector3d("vecDir", vecX);	    
	    mapArgs.setDouble("width", dWidth1>dWidth2?dWidth1:dWidth2);
	    mapArgs.setDouble("interdistance", dInterdistance);
	    mapArgs.setInt("distributionMode", nDistributionMode);
	    mapArgs.setPlaneProfile("parentShape", ppParent);
	    mapArgs.setDouble("textHeight", dTextHeight);
	    
	    int nGoJig = -1;   
		while (nGoJig != _kNone)
		{
			nGoJig = ssP.goJig(kJigGripDistribute, mapArgs);
			
			if (nGoJig == _kOk)
			{
				Point3d pt = ssP.value(); //retrieve the selected point
				
				int num = pts.length();
				pts.append(pt);
				pts = lnX.orderPoints(lnX.projectPoints(pts), dEps);
				if (pts.length()==num)
					reportMessage(TN("|invalid point, point must be differ in X-direction|"));
				else
					mapArgs.setPoint3dArray("pts", pts);
				ssP = PrPoint (prompt, pt);
			}
			else if (nGoJig == _kKeyWord)
			{
				if (ssP.keywordIndex() == 0)//fixed
					nDistributionMode = 0;
				else if (ssP.keywordIndex() == 1)//even
					nDistributionMode = 1;
				else if (ssP.keywordIndex() == 2) //vertex
					nDistributionMode = 2;
				else if (ssP.keywordIndex() == 3 && pts.length()>1) //undo
				{ 
					pts.removeAt(pts.length() - 1);
					mapArgs.setPoint3dArray("pts", pts);
				}
				sDistributionMode.set(sDistributionModes[nDistributionMode]);
				mapArgs.setInt("distributionMode", nDistributionMode);
			}
	        else if (nGoJig == _kCancel)
	        { 
	            eraseInstance(); // do not insert this instance
	            return; 
	        }			
		}
	
		if(pts.length()<2) // TODO: allow automatic extents
		{
			reportMessage("\n"+ scriptName() + T("|requires at least two grip points|, ")+T("|Tool will be deleted.|"));
			eraseInstance();
			return;
		}	


		_PtG = pts;
		_Map.setInt("StackMode",bHasStack); // the stack mode

//		
//		eraseInstance();
		return;
	}			
//endregion 


//region Grip Management #GM
	int indexOfMovedGrip = -1;
	Point3d pts[0], ptLoc=_Pt0;
	int bDrag, bOnDragEnd,bDragTag;
	
	if (bParentMode)
	{ 
		dWidth2.setReadOnly(_kHidden);
		
		
		addRecalcTrigger(_kGripPointDrag, "_Grip");	
		_ThisInst.setAllowGripAtPt0(false);
	
		indexOfMovedGrip = Grip().indexOfMovedGrip(_Grip);
		Grip grip;
		Vector3d vecOffsetApplied;
		
	
		if (indexOfMovedGrip>-1)
		{ 
			bDrag = _bOnGripPointDrag && _kExecuteKey=="_Grip";
			bOnDragEnd = !_bOnGripPointDrag;		
			grip = _Grip[indexOfMovedGrip];
			vecOffsetApplied = grip.vecOffsetApplied();
		}
		
		if(_Grip.length()<1)
		{ 
			pts.append(_PtG);	
			pts = lnX.orderPoints(lnX.projectPoints(pts), dEps);
			
			{ 
				Grip grip;
				grip.setPtLoc(_Pt0);
				grip.setVecX(vecX);
				grip.setVecY(vecY);			
				grip.addHideDirection(_XW);
				grip.addHideDirection(-_XW);			
				grip.setColor(40);
				grip.setShapeType(_kGSTCircle);
				grip.setName("dimLoc");
				grip.setToolTip(T("|Sets the the location of the dimension lines|"));				
				_Grip.append(grip); 			
			}
	
			for (int p = 0; p < pts.length(); p++)
			{
				Point3d pt = pts[p];
				
				Grip grip;
				grip.setPtLoc(pt);
				grip.setVecX(vecX);
				grip.setVecY(vecY);			
				grip.addHideDirection(_XW);
				grip.addHideDirection(-_XW);			
				grip.setColor(3);
				grip.setShapeType(_kGSTCircle);
				grip.setName("gridLoc_" + p);
				grip.setToolTip(T("|Moves the location of a spacer location|"));
				_Grip.append(grip); 
						
			}
			_PtG.setLength(0);
		}
		else
		{ 
			for (int i=0;i<_Grip.length();i++) 
			{ 
				Grip g= _Grip[i]; 
				String name = g.name();
				if (name.find("gridLoc",0,false)==0)
					pts.append(g.ptLoc());	
				else if (name.find("dimLoc",0,false)==0)
					ptLoc =g.ptLoc();		
			}//next i
			pts = lnX.orderPoints(lnX.projectPoints(pts), dEps);

			
		// make sure location grip stays in plane on ortho views
			if ((vecZView.isParallelTo(vecZ) || vecYView.isParallelTo(vecY)) && grip.name()=="dimLoc")
			{ 
				Vector3d vecView = getViewDirection();
				Vector3d vec = vecView * vecView.dotProduct(vecOffsetApplied);
				Point3d pt = grip.ptLoc()-vec;			
				_Grip[indexOfMovedGrip].setPtLoc(pt);
			}
		}
		
	//endregion GM		
	}

	else
	{ 
	
		Entity e = _Map.getEntity("StackSpacer");
		TslInst t = (TslInst)e;
		Grip grips[] = t.grips();
		for (int i=0;i<grips.length();i++) 
		{ 
			Grip g= grips[i]; 
			String name = g.name();
			if (name.find("gridLoc",0,false)==0)
				pts.append(g.ptLoc());	
//			else if (name.find("dimLoc",0,false)==0)
//				ptLoc =g.ptLoc();		
		}//next i
		pts = lnX.orderPoints(lnX.projectPoints(pts), dEps);
		
		dWidth1.setReadOnly(_kHidden);
		if (t.bIsValid())
		{ 
			sDistributionMode.setReadOnly(_kHidden);
			dInterdistance.setReadOnly(_kHidden);		
		}
		
	}

//region Create Package based instances
	if (_bOnDbCreated && _Map.getInt("StackMode"))
	{ 
		
	// create TSL
		TslInst tslNew;
		GenBeam gbsTsl[] = { };		Point3d ptsTsl[] ={ ptLoc};
		int nProps[]={};			
		double dProps[]={0, 0,dWidth2, dLength2, dInterdistance,dTextHeight};
		String sProps[]={sDistributionMode, sDimStyle};
		Map mapTsl;	
		mapTsl.setEntity("StackSpacer",_ThisInst);
		
	// create by instance	
		for (int i=0;i<packs.length();i++) 
		{ 
			//reportMessage("\n" + scriptName() + " create");
			Entity entsTsl[] = {stack, packs[i]};
			tslNew.dbCreate(scriptName() , _YW ,-_XW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);	
			
			// force to be updated
			if (tslNew.bIsValid())	tslNew.transformBy(Vector3d(0, 0, 0));
		}//next i
		
		dWidth2.set(0);
		dLength2.set(0);
		
	}

//endregion 

//region add me to the _Entity of StackEntity
	if (bHasStack && indexOfMovedGrip<0 &&  !bDebug)
	{ 
		Entity ents[] = stack.entity();
		if (ents.find(_ThisInst)<0)
		{ 
			ents.append(_ThisInst);
			
			Map map = stack.map();
			Map m;
			m.setEntityArray(ents, true, "ent[]", "", "ent");
			map.setMap("RemoteSet", m);
			stack.setMap(map);
			stack.transformBy(Vector3d(0, 0, 0));			
		}
	}
//	if (bHasPacks && indexOfMovedGrip<0 &&  !bDebug)
//	{ 
//		Entity ents[] = stack.entity();
//		if (ents.find(_ThisInst)<0)
//		{ 
//			ents.append(_ThisInst);
//			
//			Map map = stack.map();
//			Map m;
//			m.setEntityArray(ents, true, "ent[]", "", "ent");
//			map.setMap("RemoteSet", m);
//			stack.setMap(map);
//			stack.transformBy(Vector3d(0, 0, 0));			
//		}
//	}		
//endregion 

//region Collect Items
	TslInst items[0];
	Body bodies[0];
	PlaneProfile ppItems[0];
	
	if (bParentMode==0)
	{ 
		for (int i=0;i<packs.length();i++) 
		{ 
			
			Entity ents[] =packs[i].entity();
			for (int j=0;j<ents.length();j++) 
			{ 
				TslInst t = (TslInst)ents[j]; 
				if (t.scriptName()==kScriptItem)
				{ 
					items.append(t);
					Body bd = t.realBody();
					bodies.append(bd);
					ppItems.append(bd.shadowProfile(Plane(bd.ptCen(), _ZW)));
				}			
			}
	
		}//next i
		
		
		dpPlan.draw(scriptName(), ptLoc, _XW, _YW, 1, 0);
	}

	
//endregion 




//region Distribute
	double dWidth = bParentMode ? dWidth1 : dWidth2;

	
	Point3d ptsX[] = collectDistributionPoints(nDistributionMode, vecX, dInterdistance, pts, dWidth);
	PlaneProfile pps[] = getXYProfiles(ptsX, dWidth, ppParent, bHasPacks?dpPlan:dp, 253, 80,0, false);
	
	if(textHeight>0 && pps.length()>1 && bParentMode)drawDimensions(pps, dpModel, dpPlan,ptLoc);	
	
	if (bDrag)return;

	PlaneProfile ppAllSpacer(csRef);
	for (int i=0;i<pps.length();i++) 
		ppAllSpacer.unionWith(pps[i]);
	ppAllSpacer.createRectangle(ppAllSpacer.extentInDir(_XW), _XW,_YW);	
	double dYAll = ppAllSpacer.dY();
	
	for (int i=0;i<pps.length();i++) 
	{ 
		PlaneProfile ppMe = pps[i];	ppMe.vis(6);
		
		Point3d pt = ppMe.ptMid();
		Vector3d vec = vecX * .5*ppMe.dX() + _ZW * U(10e5);

		Body bodiesMe[0];bodiesMe = bodies;
		TslInst tslsMe[0];
		tslsMe = items;
		//= collectIntersectingItems(ppMe, items, ppItems, bodiesMe);


		Plane pn(pt ,- vecY);
		PlaneProfile ppFront(CoordSys(pt, vecX,vecZ,-vecY));
		Point3d ptsMe[0];
		for (int j=0;j<bodiesMe.length();j++)
		{
			ppFront.unionWith(bodiesMe[j].shadowProfile(pn));
			ptsMe.append(bodiesMe[j].ptCen()-_ZW*.5*bodiesMe[j].lengthInDirection(_ZW));
			
			//ppBottomsMe[ppBottomsMe.length() - 1].vis(j);
		}
		ppFront.vis(i);

		Point3d pts[] = ppFront.intersectPoints(Plane(pt, vecX), true, false);
		//pts.append(Line(pt, _ZW).intersect(Plane(pt, _ZW),0));
		pts = Line(_Pt0, _ZW).orderPoints(pts);
		
		if (pts.length()>1)
		{ 
			LineSeg segZ(pts.first(), pts.last());
			LineSeg segsSpacer[] = ppFront.splitSegments(segZ, false);
			
//			dp.color(3);
//			dp.draw(segsSpacer);
			
			for (int j=0;j<segsSpacer.length();j++) 
			{ 
				Point3d ptm = segsSpacer[j].ptMid();
				ptm += _YW * _YW.dotProduct(ppAllSpacer.ptMid() - ptm);
				double dZ = segsSpacer[j].length();
				
				if (dZ<U(15)){ continue;}
				
				vec = vecX * .5 * dWidth + vecZ * .5 * dZ;
				PLine rec; rec.createRectangle(LineSeg(ptm - vec, ptm + vec), vecX, _ZW);	rec.vis(6);

				
				
				Body bdx(rec, vecY * dYAll, 0);
				
				PlaneProfile ppContact = bdx.shadowProfile(Plane(ptm+vec, _ZW));
				//ppContact.vis(3);
				
				int c = 0; // todo get color from unique pack
			// find item contacting the upper face
				for (int a=0;a<bodiesMe.length();a++) 
				{ 
					double d = abs(_ZW.dotProduct(ptsMe[a] - (ptm + vec)));
					if (d<dEps)
					{ 
						c = tslsMe[a].color();
						break;
					}
				}//next a

				
				PlaneProfile pp(ppFront.coordSys());
				pp.joinRing(rec, _kAdd);
				drawSpacerSection(pp, dpSide,c,  0, 90);

				dpInvisible.draw(bdx);
			}//next j
		}

	}//next j
	
	
	
	
	
//	for (int i=0;i<bodies.length();i++) 
//	{ 
//		bodies[i].vis(i); 
//		 
//	}//next i
	
	
	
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
        <int nm="BreakPoint" vl="1177" />
        <int nm="BreakPoint" vl="1142" />
        <int nm="BreakPoint" vl="1128" />
        <int nm="BreakPoint" vl="781" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 reference link renamed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="10/24/2023 3:47:26 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 additional properties to distinguish between inside/between packs spacers" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="10/19/2023 5:32:24 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 first beta release" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="10/18/2023 5:21:03 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End