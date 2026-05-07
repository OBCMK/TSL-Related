#Version 8
#BeginDescription
#Versions
Version 2.3 03.06.2024 HSB-21677 drag jigs made more transparent
Version 2.2 10.05.2024 HSB-21994 updating pack when dragging location to update item list
Version 2.1 08.05.2024 HSB-21973 StackItem written to Datalink subMapX
Version 2.0 13.12.2023 HSB-20750 low and high resoultion of elements improved, selection set will be filtered on bySelection if elements are selected
Version 1.9 01.12.2023 HSB-20750 supporting elements
Version 1.8 24.11.2023 HSB-20724 debug messages removed
Version 1.7 17.11.2023 HSB-19662 drag behaviour, parent nesting updated
Version 1.6 08.11.2023 HSB-19659 added dataLink purging, dragging into package improved
Version 1.5 24.10.2023 HSB-19659 coloring improved, reference link renamed
Version 1.4 18.10.2023 HSB-19659 first beta release
Version 1.3 12.10.2023 HSB-19659 renamed, bedding height and auto assignmment improved
Version 1.2 06.10.2023 HSB-19659 functions unified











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
// 2.2 10.05.2024 HSB-21994 updating pack when dragging location to update item list , Author Thorsten Huck
// 2.1 08.05.2024 HSB-21973 StackItem written to Datalink subMapX , Author Thorsten Huck
// 2.0 13.12.2023 HSB-20750 low and high resoultion of elements improved, selection set will be filtered on bySelection if elements are selected , Author Thorsten Huck
// 1.9 01.12.2023 HSB-20750 supporting elements , Author Thorsten Huck
// 1.8 24.11.2023 HSB-20724 debug messages removed , Author Thorsten Huck
// 1.7 17.11.2023 HSB-19662 drag behaviour, parent nesting updated , Author Thorsten Huck
// 1.6 08.11.2023 HSB-19659 added dataLink purging, dragging into package improved , Author Thorsten Huck
// 1.5 24.10.2023 HSB-19659 coloring improved, reference link renamed , Author Thorsten Huck
// 1.4 18.10.2023 HSB-19659 first beta release , Author Thorsten Huck
// 1.3 12.10.2023 HSB-19659 renamed, Spacer height and auto assignmment improved , Author Thorsten Huck
// 1.2 06.10.2023 HSB-19659 functions unified , Author Thorsten Huck
// 1.1 29.09.2023 HSB-19659 rotations added , Author Thorsten Huck
// 1.0 27.09.2023 HSB-19659 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities to create a flattened child representation
/// </insert>

// <summary Lang=en>
// This tsl creates stackable items for the 'StackXXX' tool set
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "StackItem")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Flip Face|") (_TM "|Select item|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Rotate 90°|") (_TM "|Select item|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Rotate 180°|") (_TM "|Select item|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Flip + Rotate|") (_TM "|Select item|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Flip Face|") (_TM "|Select item|"))) TSLCONTENT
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
	
	int mode = _Map.getInt("mode");
	String sDefinitions[] = TruckDefinition().getAllEntryNames();
	
	double dSnapTolerance=U(300); // the tolerance to accept snap/drag of items into packs or ents
	
	String sTruckDefinitionPropertyName=T("|Definition|"); // used to query the truck definition name from property of tsl
	String sTruckDescriptionPropertyName=T("|Description|"); // used to query the truck definition name from property of tsl

	String kTruckParent = "hsb_TruckParent";
	String kTruckChild = "hsb_TruckChild";
	String kPackageParent = "hsb_PackageParent";
	String kPackageChild = "hsb_PackageChild";

	String kTruckData = "truckData";
	
	String sAssemblyScripts[] = { "AssemblyDefinition"};
	
	String kDataLink = "DataLink",kData= "Data", kScriptPack="StackPack", kScriptStack="StackEntity";
	String sParentScripts[] = { kScriptPack, kScriptStack};
	int nColorItem = 9;

	String kDirKeys[] = { "X_", "Y_", "Z_"};
	String kGripTagPlan = "Tag";
	String sItemModeName=T("|Item Mode|");
	String tIMEdit= T("|Edit|"), tIMHideMultipage = T("|Hide in Shopdrawing|"), tIMHidden = T("|Hidden|"),sItemModes[] ={ tIMEdit, tIMHidden, tIMHideMultipage};
	


	Display dpModel(-1),dpPlan(-1),dpModelPlan(-1), dp(-1),dpRed(-1), dpWhite(-1),dpJig(-1), dpText(-1), dpOverlay(-1),dpInvisible(-1);
	dpPlan.addViewDirection(_ZW);
	dpModel.addHideDirection(_ZW);
	dpModel.addHideDirection(-_ZW);	
	
	dpModelPlan.addHideDirection(_XW);
	dpModelPlan.addHideDirection(-_XW);	
	dpModelPlan.addHideDirection(_YW);
	dpModelPlan.addHideDirection(-_YW);		
	_ThisInst.setDrawOrderToFront(100);
	
//end Constants //endregion

//End Part #A //endregion

//region Part #B

//region Functions

	//region Draw Functions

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

	//region Function drawBodies
	// draws bodies 
	void drawBodies(Body bodies[], Vector3d vecTrans, int rgb, int transparency,  Display display)
	{ 
		Display displayDrag(-1); // declare new display to ensure the bodies are always drawn on top of the snap profile
		
	    if (rgb<256)
	    {
	    	display.color(rgb);
	    	displayDrag.color(rgb);	    	
	    }
	    else
	    {
	    	display.trueColor(rgb);
	    	displayDrag.trueColor(rgb);	    	
	    }
 
		if (transparency>0)
		{
			display.transparency(transparency);
			displayDrag.transparency(transparency);			
		}

	    for (int i=0;i<bodies.length();i++) 
	    { 
	    	Body bd = bodies[i];
	    	if (!vecTrans.bIsZeroLength())
	    	{
	    		bd.transformBy(vecTrans);
	    		displayDrag.draw(bd);
	    	}
	    	else
	    		display.draw(bd);	    	
	    	 
	    }//next i
	    return;
	}//endregion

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
	void drawSnap(PlaneProfile pp, double thickness, Vector3d vecTrans, int rgb, int transparency, TslInst parent, Display display)
	{ 
		pp.transformBy(vecTrans);
		PlaneProfile pp1 = pp;
		pp.shrink(-thickness);
		pp.subtractProfile(pp1);

	    if (rgb<256)	display.color(rgb);
	    else			display.trueColor(rgb);	
	    
//	    display.trueColor(rgb, 90);
//	    display.draw(pp1, _kDrawFilled);
	    display.transparency(transparency);
	    display.draw(pp, _kDrawFilled);     
    
		// draw snap area as well    
	    if (parent.bIsValid() && sParentScripts.findNoCase(parent.scriptName(),-1)==1)
	    { 
	    	PlaneProfile ppSnap = parent.map().getPlaneProfile("Snap");
	    	display.draw(ppSnap);
	    }	
	    

	    display.transparency(0);
	    display.draw(pp);
 
	    
	    return;
	}//endregion
	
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

	
	//END Draw Functions //endregion 

	//region Body Functions


	//region Function getElementOrg
	// returns
	// t: the tslInstance to 
	Point3d getElementOrg(Element el, Body bd)
	 { 
	 	Point3d ptOrg = el.ptOrg();
	 	
	 	Vector3d vecX = el.vecX();
		Vector3d vecY = el.vecY();
		Vector3d vecZ = el.vecZ();
		
		PlaneProfile pp = bd.shadowProfile(Plane(ptOrg, vecZ));
		ptOrg = pp.extentInDir(vecX).ptMid();
		
		Point3d pts[] = bd.extremeVertices(vecZ);
		Point3d pt = ptOrg;
		pt.setToAverage(pts);
		ptOrg += vecZ * vecZ.dotProduct(pt - ptOrg);
		
		return ptOrg;
	}//End getElementOrg //endregion



	//region Function getLowResElementBody
	// returns
	// t: the tslInstance to 
	Body getLowResElementBody(Element el, Point3d& ptOrg)
	{ 
		Body bd;
		Vector3d vecX = el.vecX();
		Vector3d vecY = el.vecY();
		Vector3d vecZ = el.vecZ();


		LineSeg seg = el.segmentMinMax();

		double dX = abs(vecX.dotProduct(seg.ptEnd() - seg.ptStart()));
		double dY = abs(vecY.dotProduct(seg.ptEnd() - seg.ptStart()));
		double dZ = abs(vecZ.dotProduct(seg.ptEnd() - seg.ptStart()));
		
		bd = Body(seg.ptMid(), vecX, vecY, vecZ, dX, dY, dZ, 0, 0, 0);



		PlaneProfile ppx(CoordSys(seg.ptMid(), vecX, vecY, vecZ));
		for (int z=-5;z<6;z++) 
		{ 
			ElemZone zone = el.zone(z);
			double dH =zone.dH();
			if (dH>dEps)
				ppx.unionWith(el.profBrutto(z));//, true, true));
			 
		}//next z	
		ppx.createRectangle(ppx.extentInDir(vecX), vecX, vecY);
		PLine rings[] = ppx.allRings(true, false);

		for (int r=0;r<rings.length();r++) 
		{
			bd.addPart(Body(rings[r], dZ * vecZ, 0));
		}
bd.vis(4);
	
		ptOrg = getElementOrg(el, bd);
		return bd;
	}//End getLowResElement //endregion		


	//region Function getMediumElementBody
	// returns
	// t: the tslInstance to 
	Body getMediumElementBody(Element el, Point3d& ptOrg)
	{ 
		Body bd;
		Vector3d vecX = el.vecX();
		Vector3d vecY = el.vecY();
		Vector3d vecZ = el.vecZ();
		
		for (int z=-5;z<6;z++) 
		{ 
			ElemZone zone = el.zone(z);
			double dH =zone.dH();
			if (dH>dEps)
			{ 
				Body bdz;
				PlaneProfile pp(CoordSys(zone.ptOrg(), vecX, vecY, vecZ));
				pp.unionWith(el.profNetto(z, true, true));
				//pp.vis(z + 6);
				PLine rings[] = pp.allRings(true, false);
				for (int r=0;r<rings.length();r++) 
				{
					if (r==0)
						bdz=Body(rings[r], dH * zone.vecZ(), 1);							
					else
						bdz.addPart(Body(rings[r], dH * zone.vecZ(), 1));
				}

				rings = pp.allRings(false, true);
				for (int r=0;r<rings.length();r++) 
					bdz.subPart(Body(rings[r],el.vecZ()* U(10e5), 0));
				//bdz.vis(z+6);
				bd.addPart(bdz);
			}
			 
		}//next z	
	
	// catch elements with no construction
		if (bd.isNull())
		{ 
			double dH;
			ElementRoof elr = (ElementRoof)el;
			if (elr.bIsValid())
			{ 
				dH = elr.dReferenceHeight();
			}
			else	
				dH = el.dBeamWidth();

			if (dH>dEps)
				bd=Body(el.plEnvelope(), vecZ*dH, 1);
		}
	
	
	
		ptOrg = getElementOrg(el, bd);
		return bd;
	}//End getMediumElementBody //endregion		
	
	//endregion 	
	
	//endregion 



	//region Filter Functions
	 
	//region Function filterCloseSiblings
	// returns
	// segMe: the extents of the reference item
	// siblings: the items or packs of the parent
	// vecX, vecZ: the coordSys of the test
	// bDraw: flag to draw the result
	TslInst[] filterCloseSiblings(PlaneProfile ppMe, TslInst siblings[], int bDraw)
	{ 
		TslInst out[0];
		
		CoordSys cs = ppMe.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecZ = cs.vecZ();
		
		LineSeg segMe = ppMe.extentInDir(vecX);
		
		Point3d ptm = segMe.ptMid();
		
		if (bDraw)
		{ 
			dp.color(40);
			PLine circMe;
			circMe.createCircle(segMe.ptMid(), vecZ, segMe.length() * .5);
			dp.draw(circMe);
		}

		for (int i=0;i<siblings.length();i++) 
		{ 
			TslInst t = siblings[i];
			PlaneProfile pp(cs);
			pp.unionWith(t.realBody().shadowProfile(Plane(ptm, vecZ)));
			LineSeg seg = pp.extentInDir(vecX);
			Point3d ptmi = seg.ptMid();
			
			double dist = (ptmi - ptm).length();
			if (dist < .5 * (seg.length() + segMe.length()))
			{ 	
				if (bDraw)
				{
					dp.color(i);
					PLine circ;
					circ.createCircle(ptmi, vecZ, seg.length() * .5);	
					dp.draw(circ);
				}
				out.append(t);
			} 
		}//next i		
	
		return out;
	}//End filterCloseSiblings //endregion

	//region Function filterIntersectingSiblings
	// returns siblings of a parent if the projection of the solid intersects
	// siblings: the siblings of the parent
	// ppMe: the shadow of the reference item
	// bDraw: flag to draw the result
	TslInst[] filterIntersectingSiblings(PlaneProfile ppMe, TslInst siblings[], int bDraw)
	{ 
		TslInst out[0];
		CoordSys cs = ppMe.coordSys();
		PlaneProfile ppAll(cs);
		for (int i=0;i<siblings.length();i++)
		{ 
			TslInst t = siblings[i];
			PlaneProfile pp(cs);
			pp.unionWith(t.realBody().shadowProfile(Plane(cs.ptOrg(), cs.vecZ())));
			PlaneProfile ppx = ppMe;
			if (ppx.intersectWith(pp))
			{ 
				out.append(t);
				if (bDraw)
				{
					dp.trueColor(red, 50);
					dp.draw(ppx, _kDrawFilled);
				}
			}	
		}
		return out;
	}//End filterIntersectingSiblings //endregion

	//region Function filterIntersectingSolids
	// returns siblings of a parent if the projection of the solid intersects
	// siblings: the siblings of the parent
	// ppMe: the shadow of the reference item
	// bDraw: flag to draw the result
	TslInst[] filterIntersectingSolids(TslInst this, Body bdMe, TslInst siblings[], int bDraw)
	{ 
		TslInst out[0];
	
		for (int i=0;i<siblings.length();i++)
		{ 
			TslInst t  = siblings[i];
			if (this == t)continue;
			
			Body bdi = t.realBody();
			bdi.intersectWith(bdMe);
	
			if (!bdi.isNull())
			{ 
				//reportNotice("\nvol " + bdi.volume() + " intersections found with " + t.handle());
				out.append(t);
				if (bDraw)
				{
					dpModelPlan.trueColor(red, 50);
					//dpModelPlan.draw(bdi.shadowProfile(Plane(bdi.ptCen(), vecZView)), _kDrawFilled);
					dpModelPlan.draw(bdi.shadowProfile(Plane(bdi.ptCen()-_ZW*.5*bdi.lengthInDirection(_ZW), _ZW)), _kDrawFilled);
					//dp.transparency(0);
					//dp.draw(bdi);	
				}
			}	
		}
		return out;
	}//End filterIntersectingSolids //endregion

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
					//dp.draw(ppi, _kDrawFilled, 30);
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

		return out;
	}//endregion

	//region Function findIntersectingPackage2
	// returns a Stack package tsl if intersection found
	// shape: the shape to be tested 
	// ppMax: the profile of the largest intersection
	// scriptName: use explicitly if specified
	TslInst findIntersectingParent2(PlaneProfile shape, PlaneProfile& ppMax)
	{ 		
	// collect tsl candidates	
		Entity ents[] = Group().collectEntities(true, TslInst(), _kModelSpace);
		TslInst tslParents[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t = (TslInst)ents[i];	
			if (t.bIsValid() && t.isVisible() && sParentScripts.findNoCase(t.scriptName(),-1)>-1)
				tslParents.append(t);				 
		}//next i
		//reportMessage("\n" + tslParents.length() + " found");
		
		
		PlaneProfile pps[0];
		int indices[0];
		double areas[0];
		Entity entsX[0];		

		int bHasPack;
		for (int i = 0; i < tslParents.length(); i++)
		{
			TslInst t = tslParents[i];
			String scriptName = t.scriptName();

			if (scriptName==kScriptStack) // StackEntity
			{ 
				PlaneProfile ppLoads[] = getLoadProfiles(t, PlaneProfile());// TODO use ppIntersect instead
				for (int j=0;j<ppLoads.length();j++) 
				{ 
					PlaneProfile ppx,ppi = ppLoads[j];
					ppx = ppi;
					ppx.shrink(-dSnapTolerance*.5); // allow snapping closed to current outline
					ppx.intersectWith(shape);
					double area = ppx.area();
					//reportNotice("\n" +t.handle() +" load j " + j + " reports area " + area);
					if (area > pow(dEps, 2))
					{
						pps.append(ppi);
						areas.append(area);
						indices.append(i);
						entsX.append(t);
					}									 
				}//next j				
			}
			else if (scriptName==kScriptPack) // StackPack
			{ 
				PlaneProfile ppxs[0];
				Map map = t.map();
				ppxs.append(map.getPlaneProfile("ShapeZ"));
				//ppxs.append(map.getPlaneProfile("Snap"));
				
				for (int j=0;j<ppxs.length();j++) 
				{ 
					PlaneProfile ppi =ppxs[j];
					PlaneProfile ppx;
					ppx = ppi;
					ppx.shrink(-dSnapTolerance); // allow snapping closed to current outline
					ppx.intersectWith(shape);
					//dp.draw(ppx, _kDrawFilled, 40);				
					
					double area = ppx.area();
					//reportNotice("\n" +t.handle() +" load j " + i + " reports area " + area);
					if (area > pow(dEps, 2))
					{
						pps.append(ppxs[0]);
						areas.append(area);
						indices.append(i);
						entsX.append(t);
						bHasPack = true;
						break;
					}		 
				}//next j
				
			
			}
			
		}//next i
	
	// remove Stacks if any packs are found
		if (bHasPack)
		{ 
			for (int i=entsX.length()-1; i>=0 ; i--) 
			{ 
				TslInst t=(TslInst)entsX[i];
				if (t.bIsValid() && t.scriptName()==kScriptStack)
				{ 
					pps.removeAt(i);
					areas.removeAt(i);
					indices.removeAt(i);
					entsX.removeAt(i);					
				}			
			}//next i			
		}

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
			if (i==0)
			{
				ppMax = pps[i];
				out = (TslInst)entsX.first();
			}
//			else
//				ppOthers.append(pps[i]);
			
		}

		return out;
	}//End findIntersectingPackage //endregion

	//region Function getTslTruckDefinition
	// returns the loading profiles of a truck definition specified as property of a tsl
	// t: the tslInstance to query the truckDefinition from
	TruckDefinition getTslTruckDefinition(TslInst t)
	{ 		
		TruckDefinition td;
		if (t.bIsValid())
		{
			String sDefinition = t.propString(sTruckDefinitionPropertyName);
			td=TruckDefinition(sDefinition);
			if (sDefinitions.findNoCase(sDefinition ,- 1) >- 1 && td.bIsValid())
			{
				//reportMessage("\n returnning" + td.entryName()); 
				return; 
			}
			else
				reportMessage("\n" +  T("|Error| getTslTruckDefinition(): ") +sDefinition + T(" |could not be retrieved from| ") + t.scriptName());
		}					 
		else
			reportMessage("\n" +  T("|Error| getTslTruckDefinition(): ") +T(" |invalid tsl instance|"));

		return;
	}//endregion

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


	//END Filter Functions //endregion
	
	//region Mixed Functions
	
	//region Function: createPainter
	// Creates a painter definition in a given collection if at least one object can be found in the database
	// sPainters: existing painters + new painter on success
	// type: the entity type
	// filter: the painter filter
	// format: the painter format
	// collectionName: the collectionName of the painter
	// name: the name of the painter definition	
		void createPainter(String& sPainters[], String type, String filter, String format, String collectionName, String name)
		{ 
			if (sPainters.findNoCase(name,-1)<0)
			{ 
				Entity ents[0];
				if (type.find("Beam",0,false)==0)
					ents= Group().collectEntities(true, Beam(), _kModelSpace);
				else if (type.find("Panel",0,false)==0)
					ents= Group().collectEntities(true, Sip(), _kModelSpace);
				else if (type.find("Sheet",0,false)==0)
					ents= Group().collectEntities(true, Sheet(), _kModelSpace);
				else 
					return;
					
				String painter = collectionName + name;
				PainterDefinition pd(painter);	
				if (!pd.bIsValid() && ents.length()>0)
				{ 
					pd.dbCreate();
					if (pd.bIsValid())
					{ 
						pd.setType(type);
						if (filter.length()>0)pd.setFilter(filter);
						if (format.length()>0)pd.setFormat(format);
					}
				}				
				if (sPainters.findNoCase(name,-1)<0 && pd.bIsValid())
					sPainters.append(name);		
			}			
		}//endregion

	//region Function getGenBeamBody
	// returns
	// t: the tslInstance to 
	Body getGenBeamBody(GenBeam genbeam,int shapeMode)
	{ 
		GenBeam g = genbeam;
		Body bd;
		if (shapeMode == 1)bd =g.envelopeBody(false,true);
		else if (shapeMode == 2)bd =g.envelopeBody(true,true);
		else if (shapeMode == 3)bd =g.envelopeBody();
		else bd =g.realBody();
		
		return bd;
	}//End getGenBeamBody //endregion

	//region Function getTslChildBodies
	// returns the bodies of the entities linked by a tsl
	// t: the tslInstance to analyse 
	Body[] getTslChildBodies(TslInst t, int shapeMode)
	{ 
		Body out[0];
		
	// get from genbeam	
		GenBeam gbs[] = t.genBeam();	
		for (int i=0;i<gbs.length();i++) 
		{ 
			Body bd;
			GenBeam g = gbs[i];
			if (g.bIsDummy())continue;
			bd = getGenBeamBody(g, shapeMode );		
			if (!bd.isNull())
				out.append(bd);
		}//next i
		
	// get from entity
		Entity ents[] = t.entity();
		for (int i=0;i<ents.length();i++) 
		{ 
			Entity e= ents[i]; 
			if (gbs.find(e)>-1){ continue;}
			Body bd = e.realBodyTry();
			
			if (!bd.isNull())
				out.append(bd);
		}//next i

		return out;	
	}//End getTslChildBodies //endregion

	//region Function hasDuplicate
	// returns if a script of the given scriptname is attached to the entity
	// this: the tslInstance which runs the test
	// ent: the entity to test the associtions
	// scriptName: optional scriptName
	int hasDuplicate(Entity ent, TslInst this, String scriptName)
	{ 
		int out;
		
		if (scriptName.length()<1 && this.bIsValid())
			scriptName = this.scriptName();
		else if (scriptName.length()<1)
			scriptName = scriptName();
		scriptName.makeLower();
	
		TslInst tsls[] = ent.tslInstAttached();
		for (int j= 0; j < tsls.length(); j++)
		{ 
			TslInst t = tsls[j];
			String scriptNameB = t.scriptName(); scriptNameB.makeLower();
			if (scriptName == scriptNameB && t!=this)
			{ 
				if (bDebug)reportMessage("\n" + ent.handle() + T("|has already a stacking clone attached|"));
				out = true;
				break;	
			}
		}
		return out;
	}//End hasDuplicate //endregion

	//region Function getBodiesShadow
	// returns a planeprofile made of the shadowprofile of bodies
	// bodies: the bodies to analyse
	// cs the coordSys of the planeprofile defining the view direction
	PlaneProfile getBodiesShadow(Body bodies[], CoordSys cs, double merge)
	{ 
		PlaneProfile pp(cs);
		Plane pn(cs.ptOrg(), cs.vecZ());
		for (int i=0;i<bodies.length();i++) 
		{ 
			PlaneProfile ppx(cs);
			ppx.unionWith(bodies[i].shadowProfile(pn));
			if (merge>0)
				ppx.shrink(-merge);
			pp.unionWith(ppx);				 
		}//next i
		if (merge>0)
			pp.shrink(merge);
		return pp;
	}//End getBodiesShadow //endregion

	//region Function getProfileHull
	// returns a polyline of a planeprofile by an iteration of blowup and shrinks
	PLine getProfileHull(PlaneProfile pp)
	{ 
		PLine out;
	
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
				
//				if (ppt.coordSys().vecZ().isParallelTo(_ZW))
//				{ 
//					Display dp(4);
//					dp.draw(ppt);					
//				}

				
				rings = ppt.allRings(true, false);
				cnt++;
			}
			if (rings.length()>0)
				out = rings[0];
		}
		else if (rings.length()>0)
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
			if (ptsX.length()>2)
			{ 
				ptsX.swap(1, ptsX.length() - 1);
				ptsX.setLength(2);
			}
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
			
	//endregion 

	//region Relation Functions
		
	//region Function releaseParent
	// releases the nestingChild info from a parent and resets the _Entity array of the parent
	// returns true if succeeded
	// parent: the parent nesting entity
	// child: the child nesting entity
	int releaseParent(TslInst parent, TslInst child)
	{ 
		int out;
		Entity childs[] = parent.entity();
		int n = childs.find(child);
		
		if (n>-1)
		{ 
			child.removeSubMapX(kPackageChild);
			child.removeSubMapX(kTruckChild);

			childs.removeAt(n);
			Map map = parent.map();
			Map m;
			m.setEntityArray(childs, true, "ent[]", "", "ent");
			map.setMap("RemoteSet", m);
			parent.setMap(map);
			parent.transformBy(Vector3d(0, 0, 0));
			//reportNotice("\n" + child.handle() + " to be removed from "+ parent.handle()+" new childs set " + parent.entity().length());
			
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

	//region Function getParent
	// returns the paent of the given instance by its childRefRelation
	// 
	// t: the instance to get the parent from
	TslInst getParent(TslInst t)
	{ 
		TslInst out;
		//reportNotice("\ngetParent: " + t.scriptName() + " " + t.handle() + " subMapXKeys " +t.subMapXKeys());	
		String key = t.scriptName() == scriptName() ? kPackageChild : kTruckChild;
		Map mapX =t.subMapX(key);
		String parentUID = mapX.getString("ParentHandle");				
		Entity entParent; entParent.setFromHandle(parentUID);
		//reportNotice("\n	key " + key+ " parentUID " + parentUID + " (" + out.bIsValid()+")" + "\n	"+mapX);
		out = (TslInst)entParent;
		return out;
	}//End getParent //endregion

		
		
	//endregion 

//END Functions //endregion

//region JIGS
// Jig Insert
	String kJigInsert = "JigInsert";
	if (_bOnJig && _kExecuteKey==kJigInsert) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		Map mapItems = _Map.getMap("Item[]");
		
	    PlaneProfile pps[0];
	    for (int i=0;i<mapItems.length();i++) 
	    {
	    	Map m = mapItems.getMap(i);
	    	if (m.hasPlaneProfile("pp"))
	    		pps.append(m.getPlaneProfile("pp"));
	    }
	    		
		if (pps.length()>0)
			ptJig.setZ(pps[0].coordSys().ptOrg().Z());

	    
	    Display dp(-1);
	    dp.trueColor(lightblue, 50);
	    
	    Vector3d vec = ptJig - _PtW;
	    for (int i=0;i<pps.length();i++)
	    { 
	    	PlaneProfile pp = pps[i];
	    	pp.transformBy(vec);	
	    	dp.draw(pp, _kDrawFilled);
	    	dp.draw(pp);
	    }
	    
	    
	    return;
	}
	
//END Jigs //endregion 

//END Part #B //endregion 

//region Part #C

//region PreRequisites Painters and Dimstyles

	//region Painters

	String tDisabledEntry = T("<|Disabled|>");
	String tBySelection = T("<|bySelection|>");
	String tPDPanels = T("|Panels|");
	String tPDBeams = T("|Beams|");

// Get or create default painter definition
	String sPainterCollection = "TSL\\Stacking\\";
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			PainterDefinition pd(sAllPainters[i]);
			if (!pd.bIsValid()){continue;}
			
		// add painter name	
			String name = sAllPainters[i];
			name = name.right(name.length() - sPainterCollection.length());
			if (sPainters.findNoCase(name,-1)<0)// && name!=tSelectionPainter)
				sPainters.append(name);
		}		 
	}//next i
	
// Create Default Painters	
	if (_bOnInsert || _bOnRecalc)
	{ 
		String types[] ={"Beam", "Panel"};
		String names[] ={tPDBeams, tPDPanels};
		String formats[] =
		{
			"@(SolidLength:RL0:PL5;0)_@(SolidHeight:RL0:PL5;0)", 
			"@(SolidHeight:RL0:PL3;0)_@(SolidLength:RL0:PL5;0)_@(SolidWidth:RL0:PL5;0)"
		};
		for (int i=0;i<types.length();i++) 
			createPainter(sPainters, types[i], "", formats[i], sPainterCollection, names[i]);	
	}

	sPainters.sorted();	
	sPainters.insertAt(0, tBySelection);
	//END Painters //endregion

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

category = T("|Filter|");
	String sPainterName=T("|Filter|");	
	PropString sPainter(nStringIndex++, sPainters, sPainterName,2);	
	sPainter.setDescription(T("|Defines the painter definition which will be used to filter items|"));
	sPainter.setCategory(category);
	sPainter.setReadOnly(_bOnInsert || bDebug ? false : _kHidden);
	
	String tAscending = T("|Ascending|"), tDescending= T("|Descending|"), sSortings[] ={tDisabledEntry, tAscending, tDescending };
	String sSortingName=T("|Sorting|");	
	PropString sSorting(nStringIndex++,sSortings, sSortingName);	
	sSorting.setDescription(T("|Defines the Sorting|"));
	sSorting.setCategory(category);
	sSorting.setReadOnly(_bOnInsert || bDebug ? false : _kHidden);

category = T("|Alignment|");
	String tVertical = T("|Vertical|"), tHorizontal= T("|Horizontal|"), sAlignments[] ={tHorizontal, tVertical };
	String sAlignmentName=T("|Alignment|");	
	PropString sAlignment(nStringIndex++,sAlignments, sAlignmentName);	
	sAlignment.setDescription(T("|Defines the alignment of the stacking item|"));
	sAlignment.setCategory(category);
	if (sAlignments.findNoCase(sAlignment,-1)<0)sAlignment.set(tHorizontal);	

	String sSpacerHeightName=T("|Spacer Height|");	
	PropDouble dSpacerHeight(nDoubleIndex++, U(0), sSpacerHeightName);	
	dSpacerHeight.setDescription(T("|Defines the height of a spacer for the entity|"));
	dSpacerHeight.setCategory(category);



category = T("|Display|");
	String sFormatName=T("|Format|");	
	PropString sFormat(nStringIndex++, "@(PosNum:D)", sFormatName);	
	sFormat.setDescription(T("|Defines the format of the header display|"));
	sFormat.setCategory(category);
	Map mapAdd;
	if (_bOnInsert)
	{ 
		//mapAdd.setString("Yield", "85%"); // dummy
		sFormat.setDefinesFormatting("TslInst", mapAdd);
	}

	String kResHigh = T("|High Detail|"), kResMedium = T("|Medium Detail|"), kResMediumProf = T("|Medium Profile Detail|"), kResLow = T("|Low Detail|"), sResolutions[] ={ kResLow, kResMedium, kResMediumProf, kResHigh};
	String sResolutionName=T("|Resolution|");	
	PropString sResolution(nStringIndex++, sResolutions, sResolutionName,1);	
	sResolution.setDescription(T("|Defines the Resolution|"));
	sResolution.setCategory(category);
	if (sResolutions.findNoCase(sResolution ,- 1) < 0) sResolution.set(kResMedium);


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
	
	String sColorName=T("|Color|");	
	PropInt nColor(nIntIndex++, 0, sColorName);	
	nColor.setDescription(T("|Defines the color|, ") + T("|0 = byReference|"));
	nColor.setCategory(category);
	nColor.setReadOnly(bDebug?false:_kHidden);
//End Properties//endregion 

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
		
	// Painter
		String prompt = T("|Select entities|");
		PainterDefinition pd(sPainterCollection+sPainter);
		if (pd.bIsValid())
			prompt = T("|Select entities of type| ")+ T("|"+pd.type()+"|");
		
	// prompt for entities
		PrEntity ssE(T("|Select entities|"), Entity());
		ssE.allowNested(true);
		if (ssE.go())
			_Entity.append(ssE.set());
			
	// allow master or childpanels to add panels to the selection set
		for (int i=_Entity.length()-1; i>=0 ; i--) 
		{ 
			Entity e = _Entity[i];
			MasterPanel master = (MasterPanel)e;
			ChildPanel childs[0],child= (ChildPanel)e;
			
			if (master.bIsValid())
			{
				childs = master.nestedChildPanels();
				_Entity.removeAt(i);
			}
			else if (child.bIsValid())
			{
				childs.append(child);
				_Entity.removeAt(i);
			}
			for (int j=0;j<childs.length();j++) 
			{ 
				Sip sip = childs[j].sipEntity(); 
				if (_Entity.find(sip)<0)
					_Entity.append(sip);
			}//next j			
		}//next i
		

	// filter by painter
		if (pd.bIsValid())
		{
			_Entity= pd.filterAcceptedEntities(_Entity);
			if (_Entity.length()<1)
			{ 
				reportNotice("\n" + sPainterCollection + sPainter + T(" |does not return any entity.|") + TN("|The tool cannot be inserted.|"));
				eraseInstance();
				return;
			}
		}
	// refuse non assembly tsls and non solids
		else
		{ 
			String sExcludeScripts[] ={ scriptName()};
			sExcludeScripts = sAssemblyScripts;
			sExcludeScripts.append(sParentScripts);
			
		// Remove entities of sset which refer to an element of sset
			Element elements[0];
			for (int i=_Entity.length()-1; i>=0 ; i--) 			
			{ 
				Element el = (Element)_Entity[i];
				if (el.bIsValid())
					elements.append(el);
			}
			
			for (int i=_Entity.length()-1; i>=0 ; i--) 			
			{ 
				Element el = (Element)_Entity[i];
				if (el.bIsValid()){ continue;}
				
				Element parent = _Entity[i].element();
				if (parent.bIsValid() && elements.find(parent)>-1)
					_Entity.removeAt(i);
			}			

			for (int i=_Entity.length()-1; i>=0 ; i--) 
			{ 
				TslInst t = (TslInst)_Entity[i];
				if (t.bIsValid() && sExcludeScripts.findNoCase(t.scriptName(),-1)<0)
					_Entity.removeAt(i);
				else if (_Entity[i].realBody().isNull() && !_Entity[i].bIsKindOf(Element()))
					_Entity.removeAt(i);
			}
		}

	//region refuse instances which have a stacking clone attached
		for (int i=_Entity.length()-1; i>=0 ; i--) 
		{ 
			TslInst tsls[] = _Entity[i].tslInstAttached();
			for (int j= 0; j < tsls.length(); j++)
			{ 
				TslInst t = tsls[j];
				if (scriptName() == t.scriptName() && t!=_ThisInst)
				{ 
					reportMessage("\n" + _Entity[i].handle() + T("|has already a stacking clone attached|"));
					_Entity.removeAt(i);
					continue;	
				}
			}			
		}//next i	
	//endregion 	

		mode = 1;
		_Map.setInt("mode", mode);// distribution mode

	}			
//OnInsert  #1//endregion 

//region all modes
	int nShapeType = 2; //0 = realBody, 1 = envelope(0, 1), 2 = envelope(1, 1), 3 = envelope;
	if (sResolution == kResHigh)nShapeType = 0;
	else if (sResolution == kResLow)nShapeType = 3;
	else if (sResolution == kResMediumProf)nShapeType = 1;
	
	int bIsVertical = sAlignment==tVertical;
	int bIsHorizontal = !bIsVertical;
//endregion 

//region Grip
	int indexOfMovedGrip = Grip().indexOfMovedGrip(_Grip);
	//if (bDebug)indexOfMovedGrip = 3; // testing grip map content
	Grip grip;
	int bDrag = _bOnGripPointDrag && indexOfMovedGrip >- 1 && _kExecuteKey=="_Grip";
	int bOnDragEnd = !_bOnGripPointDrag && indexOfMovedGrip >- 1;	
	int bDragTag, bShapeGrip, bGipLocX,bGipLocY,bGipLocZ;
	Vector3d vecApplied;
	TslInst stackByGrip, packByGrip;
	if (indexOfMovedGrip>-1)
	{ 
		grip = _Grip[indexOfMovedGrip];
		String name = grip.name();
		bDragTag = name.find(kGripTagPlan,0,false)>-1;
		
		Map mapGrip;
		int bOk = mapGrip.setDxContent(name, true);

		if(bOk && mapGrip.getInt("isLocation"))
		{ 
			{ Entity e = mapGrip.getEntity("pack");  packByGrip =(TslInst)e;}
			{ Entity e = mapGrip.getEntity("stack"); stackByGrip =(TslInst)e;}
			
			String dirKey = mapGrip.getString("dirKey");
			bGipLocX = dirKey==kDirKeys[0];
			bGipLocY = dirKey==kDirKeys[1];
			bGipLocZ = dirKey==kDirKeys[2];
			bShapeGrip= bGipLocX || bGipLocY ||bGipLocZ	;	
	
			vecApplied = grip.vecOffsetApplied();	
			if (bGipLocX)vecApplied -= _XW * vecApplied.dotProduct(_XW);
			if (bGipLocY)vecApplied -= _YW * vecApplied.dotProduct(_YW);
	
			//reportNotice("\n" + scriptName() + " Grip " + indexOfMovedGrip + " " + dirKey + " pack " + packByGrip.bIsValid()+ " stack " + stackByGrip.bIsValid());	
		}

	}//endregion 




//region Distribution Mode
	//bDebug = mode == 1;
	Map mapArgs, mapItems;
	if (mode==1)
	{ 
		//bDebug = true;
		int bIsVertical = sAlignment==tVertical;
		
	//region Painter based filtering and sorting
		PainterDefinition pd(sPainterCollection+sPainter);
		int nGroupIndices[_Entity.length()]; // indicating to which group the entity belongs to
		if (pd.bIsValid() && _Entity.length()>1)
		{
			_Entity= pd.filterAcceptedEntities(_Entity);
			nGroupIndices.setLength(_Entity.length());
			String ftr = pd.format();
			
		//region Collect tags based on given format
			String tags[0];
			if (ftr.length()>0)
				for (int i = 0; i < _Entity.length(); i++)
				{
					Entity e = _Entity[i];
					String tag= e.formatObject(ftr);
					tags.append(tag);
				}
	
		// order ascending or descending
			int bAscending = sSorting == tAscending;
			int bDescending = sSorting == tDescending;
			for (int i=0;i<tags.length();i++) 
				for (int j=0;j<tags.length()-1;j++) 
					if ((bAscending && tags[j]>tags[j+1]) || (bDescending && tags[j]<tags[j+1]))
					{
						_Entity.swap(j, j + 1);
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

		}
		if(_Entity.length()<1)
		{ 
			reportMessage("\n" + scriptName() + ": " +T("|no reference found|"));	
			eraseInstance();
			return;
		}
	//endregion

		CoordSys cs();

	//region Create flattened distribution
		double dRowOffset;// = U(200);	
		double dColOffset;// = U(200);	
		double dMaxRowHeight, dMaxRowLength = U(14000);
		
		Point3d ptX = _PtW;
		for (int i = 0; i < _Entity.length(); i++)
		{
			Entity& e = _Entity[i];
			GenBeam g = (GenBeam)e;
			TslInst t = (TslInst)e;
			Element el = (Element)e;
			ElementRoof elRoof = (ElementRoof)e;
			
			//double dX, dY, dZ;
			Vector3d vecX, vecY, vecZ;
			Point3d ptOrg;
			
			Body bd;
			if (g.bIsValid())
			{
				vecX = g.vecX();
				vecY = g.vecY();
				vecZ = g.vecZ();
				ptOrg = g.ptCenSolid();	
				
				bd = g.envelopeBody(true, true);
			}		
		
			else if (t.bIsValid() && sAssemblyScripts.findNoCase(t.scriptName(),-1)>-1)
			{ 
				CoordSys cst = t.coordSys();
				vecX = cst.vecX();
				vecY = cst.vecY();
				vecZ = cst.vecZ();
				ptOrg = cst.ptOrg();
				
				Body bodies[] = getTslChildBodies(t, 1);
				for (int i=0;i<bodies.length();i++) 
					bd.combine(bodies[i]);	
			}
			else if (el.bIsValid())
			{
				vecX = el.vecX();
				vecY = el.vecY();
				vecZ = el.vecZ();
				ptOrg = el.ptOrg();	
				
				LineSeg seg = el.segmentMinMax();
				if (seg.length()<dEps)
				{ 
					reportNotice("\n" + T("|Element|") + el.number() + T(" |has mo solid represenation and will be refused.|"));
					continue;
				}
				bd = getMediumElementBody(el, ptOrg);
				


			}				
			
			Vector3d vecXM = vecX;
			Vector3d vecYM = vecY;
			Vector3d vecZM = vecZ;		
			
			double dX = bd.lengthInDirection(vecX);
			double dY = bd.lengthInDirection(vecY);
			double dZ = bd.lengthInDirection(vecZ);		
			double dXM=dX;
			double dYM=dY;
			double dZM=dZ;
			if (dX<dY)
			{ 
				if (dY<dZ)
				{ 
					dXM = dZ;		dYM = dX;		dZM = dY; 
					vecXM = vecZ;	vecYM = vecX;					
				}
				else
				{ 
					dXM = dY;		dYM = dX;		dZM = dZ;  
					vecXM = vecY;	vecYM = -vecX;				
				}
			}
			else if (dX<dZ)
			{ 
				dXM = dZ;		dYM = dX;		dZM = dY;  
				vecXM = vecZ;	vecYM = vecX;				
			}	
			vecZM = vecXM.crossProduct(vecYM);
			
			if (bIsVertical)
			{ 
				vecZM = vecYM;
				vecYM = vecXM.crossProduct(-vecZM);

				dYM = dZM;
				
			}			


			ptX += _XW * (.5* dXM);
			
			if (_XW.dotProduct(ptX-_PtW)+.5*dXM>=dMaxRowLength)
			{ 
				ptX -= _YW * (dMaxRowHeight + dRowOffset);
				ptX.transformBy(_XW * _XW.dotProduct(_PtW - ptX));
				ptX += _XW * (.5* dXM);
				dMaxRowHeight = 0;
			}


			CoordSys ms2ps, ps2ms;
			ms2ps.setToAlignCoordSys(ptOrg, vecXM, vecYM, vecZM, ptX, _XE, _YE, _ZE);
			bd.transformBy(ms2ps);
			//bd.vis(i);
			PlaneProfile pp(cs);
			pp.unionWith(bd.shadowProfile(Plane(_Pt0, _ZW)));
			
			Map m;
			m.setPlaneProfile("pp", pp);
			m.setEntity("ent", e);
			m.setPoint3d("pt", pp.ptMid());
			mapItems.appendMap("Item", m);

			//bd.vis(i%5);
			
			ptX += _XW * (.5* dXM + dColOffset);				
			dMaxRowHeight = dYM > dMaxRowHeight ? dYM : dMaxRowHeight;			
	
		}
		
		mapArgs.setMap("Item[]", mapItems);
		
		if (bDebug)return;
	//endregion 
	}
//endregion 

//region OnInsert #2
	if(_bOnInsert)
	{ 

	//region Show Jig
		PrPoint ssP(T("|Pick insertion point|"));

	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigInsert, mapArgs); 
	        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
	        
	        if (nGoJig == _kOk)
	        {
	            _Pt0 = ssP.value(); //retrieve the selected point
	        }
//	        else if (nGoJig == _kKeyWord)
//	        { 
//	            if (ssP.keywordIndex() == 0)
//	            {
//	            	mapArgs.setInt("isLeft", TRUE);
//	            }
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
		
		
	// create TSL
		TslInst tslNew;
		GenBeam gbsTsl[] = {};					
		int nProps[]={nColor};
		double dProps[]={dSpacerHeight,dTextHeight};				
		String sProps[]={sPainter,sSorting,sAlignment,sFormat,sResolution,sDimStyle};
		Map mapTsl;	

		Vector3d vec = _Pt0- _PtW;
	    for (int i=0;i<mapItems.length();i++)
	    { 
	    	
	    	Map m = mapItems.getMap(i);
	    	Entity e = m.getEntity("ent");
	    	Point3d pt = m.getPoint3d("pt");
	    	
	    	//reportNotice("\ncreating item of " + e.typeDxfName());
	    	pt += vec;
	    	if (e.bIsValid() && !bDebug)
	    	{ 
	    		Entity entsTsl[] = {e};
	    		Point3d ptsTsl[] = {pt};
	    		tslNew.dbCreate(scriptName() , _XW,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);
	    		
	    		if (tslNew.bIsValid())
	    		{
	    			tslNew.setColor(0);
	    			tslNew.recalcNow();
	    		}
	    		//if (tslNew.bIsValid())reportNotice(" ok" );
	    	}
	    }

		if (!bDebug)
			eraseInstance();
		return;		
	}
//OnInsert  #2//endregion



//End Part #C //endregion

//region Part #D

//region Standards
	if (_Entity.length()<1)
	{ 
		reportNotice("\n" + T("|Invalid selection set.|") + T(" |The tool cannot be inserted.|"));
		eraseInstance();
		return;
	}

	Entity& entDefine = _Entity[0];	
	setDependencyOnEntity(entDefine);	
	addRecalcTrigger(_kGripPointDrag, "_Grip");	
	_ThisInst.setAllowGripAtPt0(false);
	_ThisInst.setDrawOrderToFront(true);
	Map mapXStackData;
	
	// check for duplictates
	if (!_bOnGripPointDrag && hasDuplicate(entDefine, _ThisInst, ""))
	{ 
		reportMessage("\n" + T("|purging duplicate linked to| ") + entDefine.typeDxfName() + " " + entDefine.handle());
		eraseInstance();
		return;		
	}

// flags
	
	Body bd, bdModel, bdChilds[0];	
	
	Beam bm = (Beam)entDefine;
	Sheet sh = (Sheet)entDefine;
	Sip pa = (Sip)entDefine;
	GenBeam gb = (GenBeam)entDefine;
	TslInst tsl = (TslInst)entDefine;
	Element el = (Element)entDefine;
	CoordSys csDef();	

	Vector3d vecX, vecY, vecZ;
	
	if (pa.bIsValid())
	{ 
		csDef = gb.coordSys();
		csDef = CoordSys(pa.ptCen(), csDef.vecX(), csDef.vecY(), csDef.vecZ());	//csDef.vis(3);
		vecX = csDef.vecX();
		vecY = csDef.vecY();
		vecZ = csDef.vecZ();		

		bd = getGenBeamBody(gb, nShapeType);
		nColorItem = 150;

	}		
	else if (gb.bIsValid())
	{ 
		csDef = gb.coordSys();	//csDef.vis(3);
		vecX = csDef.vecX();
		vecY = csDef.vecY();
		vecZ = csDef.vecZ();		

		bd = getGenBeamBody(gb, nShapeType);
		nColorItem = gb.color();

	}
	else if (tsl.bIsValid())
	{ 
		csDef = tsl.coordSys();
		vecX = csDef.vecX();
		vecY = csDef.vecY();
		vecZ = csDef.vecZ();		
		
		nColorItem = tsl.color();
		bdChilds = getTslChildBodies(tsl, nShapeType);

	}
	else if (el.bIsValid())
	{ 
		csDef = el.coordSys();
		vecX = csDef.vecX();
		vecY = csDef.vecY();
		vecZ = csDef.vecZ();
		Point3d ptOrg = csDef.ptOrg();
		
	// boxed	
		if (nShapeType==3)
		{ 
//			LineSeg seg = el.segmentMinMax();
//
//			double dX = abs(vecX.dotProduct(seg.ptEnd() - seg.ptStart()));
//			double dY = abs(vecY.dotProduct(seg.ptEnd() - seg.ptStart()));
//			double dZ = abs(vecZ.dotProduct(seg.ptEnd() - seg.ptStart()));
//			
//			bd = Body(seg.ptMid(), vecX, vecY, vecZ, dX, dY, dZ, 0, 0, 0);
//			
//			bd.addPart(Body(el.plEnvelope(), vecZ * dZ, 0));
//			
//			
			bd = getLowResElementBody(el,ptOrg);			
			
//			
//			ptOrg = getElementOrg (el, bd);
		}
		else if (nShapeType==1) // medium
		{ 	
			bd = getMediumElementBody(el,ptOrg);			
		}		
		else if(nShapeType==2 || nShapeType==0) // medium profile or real
		{ 
			GenBeam gbs[] = el.genBeam();
			for (int i=0;i<gbs.length();i++) 
			{ 
				Body b = getGenBeamBody(gbs[i], nShapeType); 
				bdChilds.append(b); 
				bd.addPart(b);
			}//next i
			ptOrg = getElementOrg (el, bd);
			//bdChilds = getTslChildBodies(tsl, nShapeType);			
		}
		csDef = CoordSys(ptOrg, csDef.vecX(), csDef.vecY(), csDef.vecZ());
		
		
		
	}


	double dWeight, dVolume;
	Point3d ptCOG;
	{ 	
		Map mapIO;
		Map mapEntities;
		mapEntities.appendEntity("Entity", entDefine);
		mapIO.setMap("Entity[]",mapEntities);
		TslInst().callMapIO("hsbCenterOfGravity", mapIO);
		ptCOG = mapIO.getPoint3d("ptCen");// returning the center of gravity
		dWeight= mapIO.getDouble("Weight");// returning the weight
		mapAdd.setDouble("Weight", dWeight,_kNoUnit);	
	}
	


	
	Point3d ptModelOrg = csDef.ptOrg();
	if (bdChilds.length()<1)
		bdChilds.append(bd);
	
	// realBody
	if (bd.isNull())
		for (int i=0;i<bdChilds.length();i++) 
			bd.combine(bdChilds[i]); 	
	bdModel = bd;
	if (bdModel.isNull())
	{ 
		eraseInstance();
		return;
	}
	dVolume = bdModel.volume();
	
	
//Standards //endregion 

//region Move Items when Base Grip is dragged or Spacer height changed
	if (_kNameLastChangedProp == sSpacerHeightName)
	{ 
		double d = dSpacerHeight - _Map.getDouble("SpacerHeight");
		_Pt0 += _ZW * d;
	
	}	
	_Map.setDouble("SpacerHeight", dSpacerHeight);
//endregion 




//region Parent
	int bHasStack, bHasPack;
	String subMapXKeys[] = _ThisInst.subMapXKeys();	
	String thisParent;
	if (subMapXKeys.findNoCase(kPackageChild,-1)>-1)// Get potential parent package
		thisParent = kPackageChild;
	else if (subMapXKeys.findNoCase(kTruckChild,-1)>-1)// Get potential parent stack/truck
		thisParent = kTruckChild;		
	if (bDebug && thisParent.length()>0)	
		reportNotice("\n" + scriptName() + " " + _ThisInst.handle() + " has " + thisParent);
	
	Map mapX =_ThisInst.subMapX(thisParent);
	String parentUID = mapX.getString("ParentHandle");
	Entity entParent; entParent.setFromHandle(parentUID);	
	TslInst pack, stack, tslParent = (TslInst)entParent;	
	if (!bDebug)
	{ 
		mapX.setString("Entity", entDefine.uniqueId());	
		_ThisInst.setSubMapX(thisParent,mapX);	
	}

	PlaneProfile ppLoads[0];

	if (tslParent.bIsValid())
	{ 
		String scriptName = tslParent.scriptName();
		TruckDefinition td(tslParent.propString(sTruckDefinitionPropertyName));// = getTslTruckDefinition(tslParent);
		if (td.bIsValid())
		{ 
			Map m = td.subMapX(kTruckData);
			m.setString("DescriptionTruck", tslParent.propString(sTruckDescriptionPropertyName));
			mapAdd.copyMembersFrom(m);
			mapXStackData.copyMembersFrom(m);			
			ppLoads=getLoadProfiles(entParent, PlaneProfile());
			bHasStack = true;
			stack = tslParent;
			reportMessage("\n" + tslParent.handle() + " stack detected");	
		}
		else if (scriptName == kScriptPack)
		{
			//reportMessage("\n" + tslParent.handle() + " pack detected");			
			bHasPack = true;
			pack = tslParent;
		}

		//if (bDebug)PLine(tslParent.ptOrg(), _ThisInst.ptOrg()).vis(bHasPack);
		
	// Get potential stack/truck link	
		if (bHasPack)
		{ 
			stack = getParent(pack);
			bHasStack = stack.bIsValid();			
			//reportNotice("\n" + scriptName() + " " + _ThisInst.handle() + " pack has " +(bHasStack?"also":"no")+ " stack ref\n");	
		}
		
		
		
		
	}
	

	
// DataLink: make sure no false references to pack or stack exist
	if ((!bHasPack || !bHasStack) && entDefine.subMapXKeys().findNoCase(kDataLink,-1)>-1)
	{ 	
		
		int bUpdate;
		Map m = entDefine.subMapX(kDataLink);
				
		if (!bHasPack && m.hasEntity(kScriptPack))
		{
			m.removeAt(kScriptPack, true);
			bUpdate = true;
			//reportNotice("\nfound " + m + " still has ent " + m.hasEntity(kScriptPack));
		}
		if (!bHasStack && m.hasEntity(kScriptStack))
		{
			m.removeAt(kScriptStack, true);
			bUpdate = true;
		}
		if (bUpdate && !bDebug)
		{
			if (m.length()<1)
				entDefine.removeSubMapX(kDataLink);
			else
			{ 
				entDefine.setSubMapX(kDataLink, m);				
			}
		}
	}
	if (!bHasPack && !bHasStack)
	{ 
		_ThisInst.setColor(0);
	}
	
	
	
	
//endregion


//region Transformation
	_XE.vis(_Pt0,1);
	_YE.vis(_Pt0,3);
	_ZE.vis(_Pt0,150);

	CoordSys ms2ps, ps2ms, csRot;
	CoordSys csView(_Pt0, vecXView, vecYView, vecZView);
	
	
	// align flattened, longest dim = X
	{ 
		Vector3d vecXM = vecX;
		Vector3d vecYM = vecY;
		Vector3d vecZM = vecZ;		
		
		double dX = bd.lengthInDirection(vecX);
		double dY = bd.lengthInDirection(vecY);
		double dZ = bd.lengthInDirection(vecZ);		
		if (dX<dY)
		{ 
			if (dY<dZ)
			{ 
				vecXM = vecZ;	vecYM = vecX;					
			}
			else
			{ 
				vecXM = vecY;	vecYM = -vecX;				
			}
		}
		else if (dX<dZ)
		{ 
			vecXM = vecZ;	vecYM = vecX;				
		}		

		ms2ps.setToAlignCoordSys(ptModelOrg, vecXM, vecYM, vecZM, _Pt0, _XE, _YE, _ZE);
	}


	if (bIsVertical)
	{ 
		csRot.setToRotation(90, _XE, _Pt0);
		ms2ps.transformBy(csRot);
	}
	bd.transformBy(ms2ps);
	
	
//bd.vis(4);
	
	double dZ = bd.lengthInDirection(_ZW);	
	double dDeltaZ = .5 * dZ;//el.bIsValid()?-el.dPosZOutlineBack():
	for (int i=0;i<bdChilds.length();i++) 
	{ 
		Body& child = bdChilds[i];
		child.transformBy(ms2ps);
		child.transformBy(_ZW * dDeltaZ);
	}//next i
	bd.transformBy(_ZW * dDeltaZ);			bd.vis(2); _Pt0.vis(8);
	
	ptCOG.transformBy(ms2ps);	
	ptCOG.transformBy(_ZW *dDeltaZ);	ptCOG.vis(6);	

// get most aligned vecs to world
	Quader qdr(bd.ptCen(), _XE, _YE, _ZE, bd.lengthInDirection(_XE), bd.lengthInDirection(_YE), bd.lengthInDirection(_ZE), 0, 0, 0);
	Vector3d vecXI = qdr.vecD(_XW).crossProduct(_ZW).crossProduct(-_ZW); vecXI.normalize();
	Vector3d vecYI = vecXI.crossProduct(-_ZW);
	
	vecXI.vis(_Pt0,12);
	vecYI.vis(_Pt0,93);

	CoordSys csX(_Pt0,vecYI,_ZW,vecXI);	
	CoordSys csY(_Pt0, -vecXI ,_ZW, vecYI);
	CoordSys csZ(_Pt0,vecXI,vecYI,_ZW);
	CoordSys css[] ={ csX, csY, csZ};

//endregion 



//region Set Child Relation
	if (bHasPack || bHasStack)
	{ 
		Map mapX;
		mapX.setString("Entity", entDefine.uniqueId());	
		
		
//		CoordSys csChild = t.coordSys();
		CoordSys csChildRel(_Pt0, vecXI, vecYI, vecXI.crossProduct(vecYI)); 

//TODO
//		csChildRel.setToAlignCoordSys(
//			_Pt0, csParent.vecX(), csParent.vecY(), csParent.vecZ(),
//			csChild.ptOrg(), csChild.vecX(), csChild.vecY(), csChild.vecZ());
//		mapX.setPoint3d("ptRelOrg", csChildRel.ptOrg(), _kAbsolute);
//		mapX.setPoint3d("ptVecX", csChildRel.ptOrg() + csChildRel.vecX(), _kAbsolute);
//		mapX.setPoint3d("ptVecY", csChildRel.ptOrg() + csChildRel.vecY(), _kAbsolute);
//		mapX.setPoint3d("ptVecZ", csChildRel.ptOrg() + csChildRel.vecZ(), _kAbsolute);
		
		mapX.setPoint3d("ptRelOrg", csChildRel.ptOrg(), _kAbsolute);
		mapX.setPoint3d("ptVecX", csChildRel.ptOrg() + csChildRel.vecX(), _kAbsolute);
		mapX.setPoint3d("ptVecY", csChildRel.ptOrg() + csChildRel.vecY(), _kAbsolute);
		mapX.setPoint3d("ptVecZ", csChildRel.ptOrg() + csChildRel.vecZ(), _kAbsolute);

		if(bHasPack)
		{
			mapX.setString("ParentHandle", pack.handle());
			mapX.setString("ParentUID", pack.uniqueId());
			_ThisInst.setSubMapX(kPackageChild, mapX);
		}
		if(bHasStack)
		{
			mapX.setString("ParentHandle", stack.handle());
			mapX.setString("ParentUID", stack.uniqueId());
			_ThisInst.setSubMapX(kTruckChild, mapX);
		}
		
	}	
//endregion 

//region Display
	int nc = nColorItem;
	if (nColor==-1)
		nc = entDefine.color();
	else if (nColor==0)
		nc = nColorItem;
	else
		nc = _ThisInst.color();
		
	
	dpWhite.trueColor(rgb(255, 255, 254), 60);
	dpWhite.addHideDirection(_XW);
	dpWhite.addHideDirection(-_XW);
	dpWhite.addHideDirection(_YW);
	dpWhite.addHideDirection(-_YW);
	
	
	dpText.addHideDirection(_XW);
	dpText.addHideDirection(-_XW);
	dpText.addHideDirection(_YW);
	dpText.addHideDirection(-_YW);
	dpText.trueColor(rgb(0,0,0));
	dpText.dimStyle(sDimStyle);	
	
	dpJig.trueColor(lightblue, 80);
	dpOverlay.trueColor(lightblue);
	dpRed.trueColor(red);

	double textHeight = dTextHeight;
	if (textHeight>0)
		dpText.textHeight(textHeight);
	else
		textHeight = dpText.textHeightForStyle("O", sDimStyle);
//Display //endregion 

//region Get Shapes
	PLine plShapes[0]; // the bounding plines per xyz view	
	PlaneProfile ppShapes[0];
	
	for (int i=0;i<css.length();i++) 
	{ 
		PlaneProfile pp = getBodiesShadow(bdChilds, css[i], dEps);	//pp.vis(i);
		ppShapes.append(pp);
		PLine pl = getProfileHull(pp);			
		pl.simplify();
		if (i==2)
			pl.reconstructArcs(dEps, 70 );
		//pl.vis(i + 1);
		plShapes.append(pl); 
	}//next j	
	PlaneProfile ppShapeX(csX), ppShapeY(csY), ppShapeZ(csZ), ppShapeView(csView);
	ppShapeX = ppShapes[0];
	ppShapeY = ppShapes[1];
	ppShapeZ = ppShapes[2];	

//endregion 

//region Default Tag Location
	Point3d ptTagPlan = ppShapeZ.ptMid();
	{ 
		double dXShape = ppShapeZ.dX()-.5*textHeight;
		double dYShape = ppShapeZ.dY()-.5*textHeight;
		ptTagPlan += _ZW * dZ - .5 * (csZ.vecX() * dXShape - csZ.vecY() * dYShape);			
	}

	if (ppShapeZ.pointInProfile(ptTagPlan)==_kPointOutsideProfile)
	{ 
		Point3d pt = ppShapeZ.closestPointTo(ptTagPlan);
		pt.setZ(ptTagPlan.Z());
		ptTagPlan = pt;
	}		
	ptTagPlan.vis(40);	
	
	String text = entDefine.formatObject(sFormat, mapAdd);
	if (text.length() < 1 && bDebug)text = scriptName();
	sFormat.setDefinesFormatting(entDefine, mapAdd);		
	
	
//endregion 



//End Part #D //endregion

//region Part #E
		
//region Grip Management #GM


	
	// Tagging Grip
	int nTagPlan = getGripIndexByName(_Grip, kGripTagPlan);	
	if (nTagPlan>-1)
	{
		//double z = ptTagPlan.Z();
		ptTagPlan = _Grip[nTagPlan].ptLoc();
		//ptTagPlan.setZ(z);
	}




// remove any shape grip, append missing grips
	if (indexOfMovedGrip<0)
	{ 
		for (int i=_Grip.length()-1; i>=0 ; i--) 
		{ 
			String name =_Grip[i].name();
			Map mapGrip;
			int bOk = mapGrip.setDxContent(name, true);
			if(bOk && mapGrip.getInt("isLocation"))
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
	
	//region Set Location Grips
	if (!bDrag)
	{ 
		Map mapGrip;
		mapGrip.setInt("isLocation", true);
		if (bHasPack)mapGrip.setEntity("pack", pack);
		if (bHasStack)mapGrip.setEntity("stack", stack);

		for (int i=0;i<plShapes.length();i++) 
		{ 		
			CoordSys csi = css[i];
			String key = kDirKeys[i];
			
			PLine& plShape = plShapes[i];	plShape.vis(i);
			Point3d ptsShape[]= plShape.vertexPoints(true);
			PlaneProfile ppShape(css[i]);
			ppShape.joinRing(plShape,_kAdd);
			Point3d ptsC[0];
			ptsC.append(ptsShape);
			addMidPoints(ppShape, ptsC);
			
			mapGrip.setString("DirKey", key);
			mapGrip.setPLine("shape", plShape);
			String sDXContent = mapGrip.getDxContent(true);
			
			
			// move points of base plane by Spacer height
			if (dSpacerHeight>dEps)
				for (int i=0;i<ptsC.length();i++) 
					if (_ZW.dotProduct(ptsC[i]-_Pt0)<=dEps)
						ptsC[i].transformBy(-_ZW * dSpacerHeight);
	
			//for (int p=0;p<ptsC.length();p++) 			ptsC[p].vis(i+4); 			 
			
			for (int p=0;p<ptsC.length();p++) 
			{ 
				Point3d pt= ptsC[p]; 
	
				Grip grip;
				grip.setPtLoc(pt);
				grip.setVecX(csi.vecX());
				grip.setVecY(csi.vecY());
				grip.setColor(4);
				grip.setShapeType(_kGSTCircle);
			
				grip.setName(sDXContent);//key +i);
		
				if (i==2)
				{ 
					grip.addHideDirection(csi.vecX());
					grip.addHideDirection(-csi.vecX());
					grip.addHideDirection(csi.vecY());
					grip.addHideDirection(-csi.vecY());				
				}
				else
				{ 
					grip.addViewDirection(csi.vecZ());
					grip.addViewDirection(-csi.vecZ());				
				}
	
				
				grip.setToolTip(T("|Moves the item by selected vertex|"));	
				
				_Grip.append(grip); 
			}//next p		
		}//next i
				
	}
		
	//endregion 

//endregion 

//region Drag Events
	if (indexOfMovedGrip>-1)
	{ 		
		PlaneProfile ppSnap = ppShapes[2];
		ppSnap.transformBy(vecApplied);		
		
		PlaneProfile ppMax, ppOthers[0];		
		TslInst tslNewParent;
				
		
	// do not look for other packs or trucks
		int bChangeAssignment = ! stackByGrip.bIsValid() || !packByGrip.bIsValid();
		if (bChangeAssignment)
		{ 
			Map mapParents[] = getTruckDefinitions();
			tslNewParent = findIntersectingParent2(ppSnap, ppMax);
			//reportMessage("\nparent found " + tslNewParent.bIsValid() + bHasPack + bHasStack);	
		}	



		if (bOnDragEnd && bChangeAssignment)
		{ 
			if (bShapeGrip)
			{
				_Pt0.transformBy(vecApplied);
	
				// release current parent if different
				//reportNotice("\ntslParent " + tslParent.bIsValid() + " tslNewParent " + tslNewParent.bIsValid());
				if (tslParent.bIsValid() && tslParent != tslNewParent)
				{ 
					int bOk = releaseParent(tslParent, _ThisInst );	
					if (bOk && _ThisInst.color()>0)
						_ThisInst.setColor(0);
					if(bDebug)reportNotice("\nrelease " + bOk);
				}	
			// write to new parent
				if (tslNewParent.bIsValid() && tslParent != tslNewParent)// (!tslParent.bIsValid() || tslParent != tslNewParent))
				{ 
					int bOk = assignParent(tslNewParent, _ThisInst );	
					if (bOk)
						tslParent = tslNewParent;

					//if(bDebug)reportNotice("\nnew assign " + bOk);	
					
					pushCommandOnCommandStack("_HSB_Recalc");
 					pushCommandOnCommandStack("(handent \""+_ThisInst.handle()+"\")");
					
				}
			}

			setExecutionLoops(2);
			return;
		}
	
		if (bShapeGrip && bDrag)
		{ 
			dp.trueColor(lightblue, 70);
			dp.draw(ppSnap, _kDrawFilled);
			drawBodies(bdChilds, vecApplied, lightblue, 0, dpModel);
			
			if (ppMax.area()>pow(dEps,2) && tslNewParent.bIsValid())
				drawSnap(ppMax, dViewHeight/300, Vector3d(0,0,0), darkyellow, 95,tslNewParent, dp); 
			else if (!bChangeAssignment)
			{
				PlaneProfile pp;
				if (packByGrip.bIsValid())
					pp = packByGrip.map().getPlaneProfile("snap");
				else if (stackByGrip.bIsValid())
					pp = stackByGrip.map().getPlaneProfile("snap");
					
				drawSnap(pp, dViewHeight/300, Vector3d(0,0,0), darkyellow, 95,tslNewParent, dp); 				
			}
			//reportMessage("\ndraw applied " +grip.vecOffsetApplied());
			//drawBodies(bdChilds, vecApplied, lightblue, 40, dpPlan);
			

			// draw reference solid as shadow
			drawBodyShadow(bdModel, vecZView,-dViewHeight / 20 , darkyellow, 0, 50, dp);//
			
			
			return;
		}
		
	// HSB-21994 updating item list	
		if (bHasPack && !bDrag)
			pack.transformBy(Vector3d(0, 0, 0));
	}

	

//endregion 

//End Part #E //endregion 

//region Draw

	PLine plBox;
	if (text.length()>0)
	{ 
		ptTagPlan.vis(3);
		Point3d ptTxt = ptTagPlan;
		double dXTxt = dpText.textLengthForStyle(text, sDimStyle, textHeight);
		double dYTxt = dpText.textHeightForStyle(text, sDimStyle, textHeight);
		
		Vector3d vec = .5 * (_XW * dXTxt - _YW * dYTxt);
		Vector3d vecMargin = .3 * textHeight*(_XW - _YW);
		ptTxt.transformBy(vec);
		ptTxt.transformBy(vecMargin);
		
		plBox.createRectangle(LineSeg(ptTxt-vec, ptTxt+vec), _XW, _YW);
		plBox.offset(textHeight * .3, true);
		
		dpPlan.draw(PlaneProfile(plBox));
		dpWhite.draw(PlaneProfile(plBox), _kDrawFilled, 20);
		dpText.draw(text, ptTxt, _XW, _YW, 0 ,0);
	}

	if (dSpacerHeight>dEps && plShapes.length()>2)
		drawSpacer(plShapes[2], dSpacerHeight);	

	int nThisColor = _ThisInst.color();
	if (nThisColor > 0)nc = nThisColor;
	
	
	drawBodies(bdChilds, Vector3d(), nc,(!bHasPack && !bHasStack?5:20), dpPlan);//_bOnGripPointDrag?60:90);	
	drawBodies(bdChilds, Vector3d(), nc,_bOnGripPointDrag?5:20, dpModel);
	drawPLine(plShapes[2], Vector3d(), nc, 0,(bHasPack || bHasStack)?0:95, dpPlan); // only show wire frame when stacked

	// Draw other items intersecting within range of my parent
	if (!bDrag && tslParent.bIsValid())
	{ 
		Entity entSiblings[] = tslParent.entity();
		TslInst siblings[0];
		for (int i=0;i<entSiblings.length();i++) 
		{ 
			TslInst t= (TslInst)entSiblings[i]; 
			if (t.bIsValid() && t!=_ThisInst && siblings.find(t)<0)
				siblings.append(t);
			 
		}//next i

		siblings = filterCloseSiblings(ppShapeZ, siblings, false);
		siblings = filterIntersectingSiblings(ppShapeZ, siblings, false); // false/true to draw result
		siblings = filterIntersectingSolids(_ThisInst, bd, siblings, true);
		
//		if (siblings.length()>0)
//			reportNotice("\n"+  siblings + " intersections found with me " + _ThisInst.handle() + " lumps " + bd.decomposeIntoLumps().length());

	}



//endregion 

//region Store formatting data
	{
		int bHideItemInPage; // indicating that the item shall not be shown in a multipage
		if (bHasPack)
		{ 
			String itemMode = tslParent.propString(sItemModeName);
			//reportNotice("\nitemMode=" + itemMode + " of " + tslParent.scriptName());
			if (itemMode!="" && (itemMode==tIMHidden || itemMode==tIMHideMultipage))
				bHideItemInPage = true;
		}

		Map m = _ThisInst.subMapX(kData);		
		m.setInt("hideItemInPage", bHideItemInPage);
		m.setInt("hasPack", bHasPack);
		m.setInt("hasStack", bHasStack);
		m.setDouble("Weight", dWeight, _kNoUnit);
		m.setDouble("Volume", dVolume, _kVolume);
		m.setPoint3d("COG", ptCOG);
		m.setPlaneProfile("shapeZ", ppShapeZ);
		_ThisInst.setSubMapX(kData, m);

	}


	if (bHasStack)
	{ 
		//reportMessage("\nwriting stack data to defining");	
		Map m= entDefine.subMapX(kDataLink);
		m.setEntity(kScriptStack, tslParent);
		entDefine.setSubMapX(kDataLink, m);
	}
	else
	{ 
		Map m = entDefine.subMapX(kDataLink);
		m.removeAt(kScriptStack, true);
		entDefine.setSubMapX(kDataLink, m);
	}
	if (bHasPack)
	{ 
		//reportMessage("\nwriting pack data to defining");
		Map m= entDefine.subMapX(kDataLink);
		m.setEntity(kScriptPack, tslParent);
		entDefine.setSubMapX(kDataLink, m);
	}	
	else
	{ 
		Map m = entDefine.subMapX(kDataLink);
		m.removeAt(kScriptPack, true);
		entDefine.setSubMapX(kDataLink, m);
	}
	// store item data link
	{ 
		Map m=entDefine.subMapX(kDataLink);
		m.setEntity(bDebug?"StackItem":scriptName(), _ThisInst);
		entDefine.setSubMapX(kDataLink, m);		
	}	
	
	
	
//endregion 

//region Trigger
		Point3d ptRot = ppShapeZ.ptMid() + _ZW * .5 * dZ;		ptRot.vis(6);_ZE.vis(ptRot,150);
	//region Trigger FlipFace
		String sTriggerFlipFace = T("|Flip Face|");
		addRecalcTrigger(_kContextRoot, sTriggerFlipFace );
		if (_bOnRecalc && _kExecuteKey==sTriggerFlipFace)
		{
			CoordSys csRot;
			csRot.setToRotation(180, _XE, ptRot);
			_ThisInst.transformBy(csRot);		
			setExecutionLoops(2);
			return;
		}//endregion	

	//region Trigger Rotate 90°
		String sTriggerRotate90 = T("|Rotate 90°|");
		addRecalcTrigger(_kContextRoot, sTriggerRotate90 );
		if (_bOnRecalc && _kExecuteKey==sTriggerRotate90)
		{
			CoordSys csRot;
			csRot.setToRotation(90, _ZE, ptCOG);
			_ThisInst.transformBy(csRot);		
			setExecutionLoops(2);
			return;
		}//endregion

		
	//region Trigger Rotate 180°
		String sTriggerRotate180 = T("|Rotate 180°|");
		addRecalcTrigger(_kContextRoot, sTriggerRotate180 );
		if (_bOnRecalc && _kExecuteKey==sTriggerRotate180)
		{
			CoordSys csRot;
			csRot.setToRotation(180, _ZE, ptRot);
			_ThisInst.transformBy(csRot);		
			setExecutionLoops(2);
			return;
		}//endregion

	//region Trigger FlipRotate
		String sTriggerFlipRotate = T("|Flip + Rotate|");
		addRecalcTrigger(_kContextRoot, sTriggerFlipRotate );
		if (_bOnRecalc && _kExecuteKey==sTriggerFlipRotate)
		{
			CoordSys csRot;
			csRot.setToRotation(180, _XE, ptRot);
			CoordSys csRot2;
			csRot2.setToRotation(180, _ZE, ptRot);
			csRot.transformBy(csRot2);
			_ThisInst.transformBy(csRot);		
			setExecutionLoops(2);
			return;
		}//endregion	
//	
//	
	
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
        <int nm="BreakPoint" vl="1685" />
        <int nm="BreakPoint" vl="1730" />
        <int nm="BreakPoint" vl="1794" />
        <int nm="BreakPoint" vl="2226" />
        <int nm="BreakPoint" vl="156" />
        <int nm="BreakPoint" vl="2425" />
        <int nm="BreakPoint" vl="1553" />
        <int nm="BreakPoint" vl="2078" />
        <int nm="BreakPoint" vl="2635" />
        <int nm="BreakPoint" vl="2607" />
        <int nm="BreakPoint" vl="2290" />
        <int nm="BreakPoint" vl="2324" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21677 drag jigs made more transparent" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="6/3/2024 2:01:25 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21994 updating pack when dragging location to update item list" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="5/10/2024 10:22:54 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21973 StackItem written to Datalink subMapX" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="5/8/2024 3:20:16 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20750 low and high resoultion of elements improved, selection set will be filtered on bySelection if elements are selected" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="12/13/2023 3:04:24 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20750 supporting elements" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="12/1/2023 2:52:16 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20724 debug messages removed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="11/24/2023 12:15:33 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19662 drag behaviour, parent nesting updated" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="11/17/2023 3:47:29 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 added dataLink purging, dragging into package improved" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="11/8/2023 4:48:58 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 coloring improved, reference link renamed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="10/24/2023 3:43:17 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 first beta release" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="10/18/2023 5:17:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 renamed, bedding height and auto assignmment improved" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="10/12/2023 5:45:22 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 functions unified" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="10/6/2023 5:47:22 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End