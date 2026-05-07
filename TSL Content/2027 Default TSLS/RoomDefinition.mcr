#Version 8
#BeginDescription
This tsl creates architectural rooms based on walls, roofs and polylines

#Versions
Version 1.1 11.07.2024 HSB-22347 new commands to modify areas, display improved, reveal areas improved

Version 1.0 01.07.2024 HSB-22347 new commands to add walls and to split the room. new warning invalid rooms, various minor improvments
Version 0.9 28.07.2023 HSB-19630 bugfix slabs below room
Version 0.8 27.07.2023 HSB-19630 edges added, hardware output added for edges
Version 0.7 26.07.2023 HSB-19630 wall overrides, skirting, ceiling added
Version 0.6 27.04.2023 HSB-18580 wall override prepared
Version 0.5 26.04.2023 HSB-18580 simplified wall solids improved
Version 0.4 25.04.2023 HSB-18580 wall areas added
Version 0.3 24.03.2023 HSB-18394 initial beta








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//region Part #1

//region Part #1a	

//region <History>
// #Versions
// 1.1 11.07.2024 HSB-22347 new commands to modify areas, display improved, reveal areas improved , Author Thorsten Huck
// 1.0 01.07.2024 HSB-22347 new commands to add walls and to split the room. new warning invalid rooms, various minor improvments , Author Thorsten Huck
// 0.9 28.07.2023 HSB-19630 bugfix slabs below room , Author Thorsten Huck
// 0.8 27.07.2023 HSB-19630 edges added, hardware output added for edges , Author Thorsten Huck
// 0.7 26.07.2023 HSB-19630 wall overrides, skirting, ceiling added , Author Thorsten Huck
// 0.6 27.04.2023 HSB-18580 wall override prepared , Author Thorsten Huck , Author Thorsten Huck
// 0.5 26.04.2023 HSB-18580 simplified wall solids improved , Author Thorsten Huck
// 0.4 25.04.2023 HSB-18580 wall areas added , Author Thorsten Huck
// 0.3 24.03.2023 HSB-18394 initial beta , Author Thorsten Huck

// Dependency to openings added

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

	String sDialogLibrary = _kPathHsbInstall + "\\Utilities\\DialogService\\TslUtilities.dll";
	String sClass = "TslUtilities.TslDialogService";	
	String listSelectorMethod = "SelectFromList";
	String optionsMethod = "SelectOption";
	String simpleTextMethod = "GetText";
	String askYesNoMethod = "AskYesNo";
	String showNoticeMethod = "ShowNotice";
	String showMultilineNotice = "ShowMultilineNotice";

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
	int nc = 255, nt = 80, ncGros=20, ncNet = 93, ncFlooring=nc, ncCeiling=6, ncSkirting=32, ncCubature=132; 
	int nColor1=nc, nColor2=nc, nTransparency1=nt,nTransparency2;
	String sDispReps[] = _ThisInst.dispRepNames();
	
	String kFlooringNetArea = "FlooringNetArea", kWallNetArea = "WallNetArea", kWallBrutArea = "WallBrutArea",
	kCeilingNetArea = "CeilingNetArea", kCubatureVolume="CubatureVolume",
	kRevealLength = "RevealLength", kRevealArea = "RevealArea", kSkirtingLength="SkirtingLength";
	String tNetto = T("|netto|"), tBrutto = T("|brutto|");
	String tAreaCertification = T("|Area Certification|"), tModel = T("|Model|");
	
//end Constants//endregion

//endregion // END Part #1a

//region FUNCTIONS

//region CollectFunctions

//region Function CollectProjectRoofPlanes
	// returns all eroofplanes in dwg
	ERoofPlane[] CollectProjectRoofPlanes()
	{ 
		ERoofPlane out[0];
		Entity ents[] = Group().collectEntities(true, ERoofPlane(), _kModelSpace);
		for (int i = 0; i < ents.length(); i++)
		{
			ERoofPlane erp = (ERoofPlane) ents[i];
			if (erp.bIsValid())
				out.append(erp);					
		}//next i
		return out;
	}//endregion

//region Function FilterRoofPLanes
	// returns the roofplanes of specified codes
	// codes[]: the list of codes to be filtered
	// ppStorey: the planbeprofile of the storey
	ERoofPlane[] FilterRoofPLanes(String codes[], PlaneProfile ppStorey)
	{ 
		ERoofPlane out[0];
		
		Point3d ptBase = ppStorey.coordSys().ptOrg();
		ERoofPlane erps[] = CollectProjectRoofPlanes();
		Entity ents[] = Group().collectEntities(true, ERoofPlane(), _kModelSpace);
		for (int i = 0; i < erps.length(); i++)
		{
			ERoofPlane& erp = erps[i];
			int planeType = erp.planeType();
			if (erp.bIsValid() && codes.find(erp.code()) >- 1)
			{
				PlaneProfile pp(erp.plEnvelope());
				pp.project(Plane(ptBase, _ZW), _ZW, dEps);
				if (pp.intersectWith(ppStorey))
				{ 
					//if (bDebug)erp.plEnvelope().vis(i);//pp.vis(i);
					out.append(erp);					
				}
			}
		}//next i
		
		return out;
	}//endregion
	
//region Function GetSFWallsByPainter
	// returns the elements matching the painter filter 
	ElementWallSF[] GetSFWallsByPainter(PainterDefinition pd, Element ents[])
	{ 
		ElementWallSF elements[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			ElementWallSF el= (ElementWallSF)ents[i]; 
			if (el.bIsValid())
				elements.append(el); 
		}//next i		
		
		if (pd.bIsValid())
			elements= pd.filterAcceptedEntities(elements);
		
		return elements;
	}//endregion	

//region Function GetPLineArray
	// returns validated plines stored in the <key> entityArray
	PLine[] GetPLineArray(String key,Entity& entEpls[], Map map )
	{ 
		PLine out[0];
		Entity ents[] = map.getEntityArray(key+"[]", "", key);
		for (int i=0;i<ents.length();i++) 
		{ 
			EntPLine epl= (EntPLine)ents[i]; 
			if (!epl.bIsValid())continue;
			
			PLine pl = epl.getPLine();
			if (pl.isClosed() && pl.area()>pow(U(10),2))
			{ 
				out.append(pl);
				entEpls.append(epl);
			}
		}//next i
		return out;
	}//endregion
	
//region Function GetClosedEntPLines
	// returns validated plines stored in the <key> entityArray
	EntPLine[] GetClosedEntPLines(Entity ents[])
	{ 
		EntPLine out[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			EntPLine epl= (EntPLine)ents[i]; 
			if (!epl.bIsValid())continue;
			
			PLine pl = epl.getPLine();
			if (pl.isClosed() && pl.area()>pow(U(10),2))
				out.append(epl);
		}//next i
		return out;
	}//endregion	

//region Function GetClosestPointToRoom
	// returns  the closest point on the room outline
	Point3d GetClosestPointToRoom(Point3d ptRef, Point3d pts[], PlaneProfile outline, Vector3d vecZ)
	{ 
		Point3d ptNext = ptRef;
		double dMin = U(10e5);
		for (int p=0;p<pts.length();p++) 
		{ 
			double d = abs(vecZ.dotProduct(outline.closestPointTo(pts[p]) - pts[p]));
			if (d<dMin)
			{ 
				dMin = d;
				ptNext = pts[p];
			}
			 
		}//next p		
		if (pts.length()<1)
			ptNext= outline.closestPointTo(ptRef);	
		return ptNext;
	}//endregion

//region Function CollectOpenings
	// returns the openings which are touching the cubature solid
	Opening[] CollectOpenings(Body cubature, PlaneProfile ppPlanCubature, Opening openings[], PlaneProfile outlines[], ElementWallSF elements[], PlaneProfile& ppContactShapes)
	{ 
		Opening out[0];
		ppContactShapes.setLength(0);
		for (int i=0;i<openings.length();i++) 
		{ 
			Opening o= openings[i];
			CoordSys cs = o.coordSys();	 
			Element e = o.element();
			if (!e.bIsValid())
			{
				if (bDebug)reportMessage(TN("|Invalid wall association found at opening| ") + o.handle());			
				continue; 
			}	
			Vector3d vecX = e.vecX();
			Vector3d vecY = e.vecY();
			Vector3d vecZ = e.vecZ();	
			
			PlaneProfile shape(cs);
			shape.joinRing(o.plShape(), _kAdd);	//shape.extentInDir(vecX).vis(1);			
			Point3d pt = shape.ptMid();

			int n = elements.find(e);
			PlaneProfile ppOutline;
			if (n>-1)		ppOutline = outlines[n];	
			else			ppOutline = PlaneProfile(e.plOutlineWall());			

		//get closest point on room outline
			Point3d pts[] = ppOutline.intersectPoints(Plane(pt, vecX), true, false);
			Point3d ptNext = GetClosestPointToRoom(pt, pts, ppPlanCubature, vecZ);

			PlaneProfile ppEnvelope(cs);
			ppEnvelope.joinRing(e.plEnvelope(), _kAdd);
			PlaneProfile ppContactFace = cubature.extractContactFaceInPlane(Plane(ptNext, vecZ), U(1)); 
			if(ppContactFace.intersectWith(ppEnvelope))
			{ 
				PlaneProfile ppContactShape = shape;
				if(ppContactShape.intersectWith(ppContactFace))
				{ 
					ppContactShapes.append(ppContactShape);
					out.append(o);
				}
			}
		}
		
		return out;
	}//endregion



//endregion 

//region DRAW Functions

//region Function DrawTextPlanView
	// returns
	void DrawTextPlanView(String text, Point3d pt, Display dpIn, Vector3d vecDir, int color)
	{ 
		Display dp = dpIn;
		dp.color(color);
		Vector3d vecX = vecDir;
		
		if (vecX.isCodirectionalTo(-_YW) || vecX.dotProduct(_XW)<0)
			vecX *= -1;
		Vector3d vecY = vecX.crossProduct(-_ZW);
		dp.draw(text, pt, vecX, vecY, 0, 0);
	}//endregion


//region Function drawPLine
	// draws a pline withh an offset, if fillTransparent > 0 and closed it will be drawn as planeprofile
	void drawPLine(PLine pl, double offset,  int color, int fillTransparent)
	{ 
		Display dp(color);
		pl.transformBy(pl.coordSys().vecZ() * offset);
		if (fillTransparent>0)
			dp.draw(PlaneProfile(pl), _kDrawFilled, fillTransparent);
		else
			dp.draw(pl);
	}//endregion

//region Function drawPlaneProfile
	void drawPlaneProfile(PlaneProfile pp, double offset,  int color, int fillTransparent)
	{ 
		Display dp(color);
		pp.transformBy(pp.coordSys().vecZ() * offset);
		if (fillTransparent>0)
			dp.draw(pp, _kDrawFilled, fillTransparent);
		else
			dp.draw(pp);
	}//endregion 

//region Function DrawPlaneProfileInDispRep
	void DrawPlaneProfileInDispRep(PlaneProfile pp, int color, int fillTransparent, int drawOutline, String dispReps[], Vector3d hideDirections[], Vector3d viewDirections[])
	{ 
		Display dp(color);
		for (int i=0;i<sDispReps.length();i++) 
	    	dp.showInDispRep(sDispReps[i]); 
	    
	    for (int i=0;i<hideDirections.length();i++) 
	    	dp.addHideDirection(hideDirections[i]); 
	    for (int i=0;i<viewDirections.length();i++) 
	    	dp.addViewDirection(viewDirections[i]); 	    
    
		if (fillTransparent>0)
		{
			dp.draw(pp, _kDrawFilled, fillTransparent);
			if (drawOutline)
				dp.draw(pp);	
		}
		else
			dp.draw(pp);
	}//endregion 

//region drawTextInDispRep
	void drawTextInDispRep(String text, Point3d pt,Vector3d vecX,Vector3d vecY, double dXFlag, double dYFlag, int color,String dispReps[])
	{
		Display dp(color);
		for (int i=0;i<sDispReps.length();i++) 
	    	dp.showInDispRep(sDispReps[i]); 
	    	
		dp.draw(text, pt, vecX ,vecY, dXFlag,dYFlag);		
	}//endregion 
	
//region Function DrawWallArea
	// draws the wall areas in model and planview 
	void DrawWallArea(Map m, Display dpPlan, Display dpModel, int ncGros, int ncNet, double textHeightPlan, PlaneProfile ppCubature)
	{ 
		//		Entity ent = m.getEntity("element");
		PlaneProfile ppGros = m.getPlaneProfile("ppGros");	//ppGros.vis(ncGros);
		PlaneProfile ppNet = m.getPlaneProfile("ppNet");	//ppNet.vis(ncNet);
		
		int wallType = m.getInt("wallType");// 0=NA, 1 = cubature, 2 = front wall, 3 = island
		
		CoordSys cs = ppGros.coordSys();
		Vector3d vecXT = cs.vecX();
		Vector3d vecYT = cs.vecZ();		
		//int bSwap = ppGros.dX() < ppGros.dY(); // TODO if _kDeviceReadabl is implemented
		
		Point3d pt = ppGros.ptMid();
		Point3d ptPlan = pt-vecYT*1.2*textHeightPlan * (wallType==3?-1:1);
		ptPlan.setZ(m.getDouble("BaseHeight"));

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

		String textGros = _ThisInst.formatObject("@(GrosArea:CU;m:RL2)m²", mx);
		String textNet = _ThisInst.formatObject("@(NetArea:CU;m:RL2)m²", mx);

		// Model
		{ 
			Display dp= dpModel;
			dp.color(ncGros);
			//Display dp(ncGros);
			dp.addHideDirection(_ZW);
			dp.addHideDirection(-_ZW);
				
			dp.color(ncNet);
			dp.draw(ppGros);
			dp.draw(ppNet, _kDrawFilled,90);// bDebug?70:95);	

		}

		// Model Text
		{ 
			Display dp= dpModel;
			dp.addHideDirection(_XW);
			dp.addHideDirection(-_XW);
			dp.addHideDirection(_YW);
			dp.addHideDirection(-_YW);	

			dp.color(ncGros); 
			dp.draw(textGros,pt, vecXT , vecYT, 0,1.2,_kDevice);
			dp.color(ncNet);
			dp.draw(textNet,pt, vecXT, vecYT, 0,-1.2,_kDevice);							 

		}
		
		// Plan
		{ 
			Display dp= dpPlan;
			dp.addHideDirection(_XW);
			dp.addHideDirection(-_XW);
			dp.addHideDirection(_YW);
			dp.addHideDirection(-_YW);	
			
			dp.color(ncGros); 
			dp.draw(textGros,ptPlan, vecXT , vecYT, 0,1.2);
			
			dp.color(ncNet);
			dp.draw(textNet,ptPlan,vecXT , vecYT, 0,-1.2);
		}

		
		return;
	}//endregion	
	
			
	//endregion 

//region PLINE Funcions

	//region Function getSegmentPLine
	// returns a partial pline between two points of a pline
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
	}//endregion
		
	//region Function getPartialPLine
	//Get a partial pline from a given polyline
	PLine getPartialPLine(PLine plRef, Point3d pts[])
	{ 
		plRef.simplify();
		Vector3d vecZ = plRef.coordSys().vecZ();
		int isClosed = plRef.isClosed();
		for (int i=0;i<pts.length();i++) 
			pts[i]=plRef.closestPointTo(pts[i]);		
		
		PLine plPath;
		
	// start and end are coincident or not enough grips returns input path	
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

	//region Function getClosestPLine
	// returns the closest polyline of a planrprofile relative to a given point
	// pp: the planeprofile to analyse
	// pt: the point to find the closest ring to
	// ringMode: 0=all, 1 = contour, 2=openings
	PLine getClosestPLine(PlaneProfile pp, Point3d pt, int ringMode)
	{ 
		PLine out;
		double dMin = U(10e6);

		PLine rings[] = pp.allRings(ringMode!=2, ringMode!=1);
		
		for (int i=0;i<rings.length();i++) 
	    { 
	    	double d = (rings[i].closestPointTo(pt)-pt).length();
	    	if (d<dMin)
	    	{ 
	    		out = rings[i];
	    		dMin = d;
	    	}	    	 
	    }//next i
	    return out;
	}//endregion 
			
	//endregion 

//region OTHER Functions

//region Function ModifyCubature
	// creates or modifies the cubature body by the given voids of a planeprofile
	void ModifyCubature(Body& bdCubature, double height, PlaneProfile pp)
	{ 
		PLine rings[] = pp.allRings(true, false);
		for (int r=0;r<rings.length();r++) 
		{ 
			Body bd(rings[r], _ZW*height,1);
			if (bdCubature.isNull())
				bdCubature = bd;
			else
				bdCubature.addPart(bd);
			 
		}//next r	
		return;
	}//endregion

//region Function AppendEntPLines
	// appends an entPline array to an entity array
	Entity[] AppendEntPLines(EntPLine epls[])
	{ 
		Entity out[0];
		for (int i=0;i<epls.length();i++) 
			out.append(epls[i]); 	
		return out;
	}//endregion

//region GetConnectingEdges
	Map GetConnectingEdges(Map mapSegments)
	{ 
		Map out;
		for (int i=0;i<mapSegments.length()-1;i++) 
		{ 
			Map m1= mapSegments.getMap(i);
			
			Vector3d vecX1 = m1.getVector3d("vecX");
			Vector3d vecY1 = m1.getVector3d("vecY");
			Vector3d vecZ1 = m1.getVector3d("vecZ");
			Vector3d vecYD = vecY1 * U(20);
			Point3d ptA1= m1.getPoint3d("pt1");
			Point3d ptA2= m1.getPoint3d("pt2");
			PlaneProfile pp1; pp1.createRectangle(LineSeg(ptA1 - vecYD, ptA2 + vecYD), vecX1, vecY1);
			for (int j=i+1;j<mapSegments.length();j++) 
			{ 
				Map m2= mapSegments.getMap(j);
				Vector3d vecX2 = m2.getVector3d("vecX");
				Vector3d vecY2 = m2.getVector3d("vecY");
				Vector3d vecZ2 = m2.getVector3d("vecZ");

				Point3d ptB1= m2.getPoint3d("pt1");
				Point3d ptB2= m2.getPoint3d("pt2");
				
				
				Vector3d vecZM = vecZ1 + vecZ2; vecZM.normalize();
				
				
			// check parallel	
				if (!vecX1.isParallelTo(vecX2) ||  vecZ1.isParallelTo(vecZ2)){ continue;}				
			// check coplanar	
				if ((ptB1-Line(ptA1,vecX1).closestPointTo(ptB1)).length()>dEps ){ continue;}	
			
			// check if within range		
				PlaneProfile pp2; pp2.createRectangle(LineSeg(ptB1 - vecYD, ptB2 + vecYD), vecX1, vecY1);
				pp2.intersectWith(pp1);

				if (pp2.area()>pow(U(20),2))
				{ 
					Vector3d vecYM = - vecY1 - vecY2; vecYM.normalize();
					int bIsConcave = !vecYM.isCodirectionalTo(vecZM);

					LineSeg segs[] = pp2.splitSegments(LineSeg(ptA1 - vecX1 * U(10e4), ptA1 + vecX1 * U(10e4)), true);
					
					for (int x=0;x<segs.length();x++) 
					{ 
						PLine plCommon(vecZM);
						plCommon.addVertex(segs[x].ptStart());
						plCommon.addVertex(segs[x].ptEnd());
						
						double angle = round(vecY1.angleTo(vecY2, vecY1));
						//reportNotice("\nangle "+angle);
						
						Map m;
						m.setMap("Seg1", m1);
						m.setMap("Seg2", m2);
						m.setVector3d("vecX", vecX1);
						m.setVector3d("vecZ", vecZM);
						m.setPLine("plCommon", plCommon);
						m.setInt("isConcave",bIsConcave);
						m.setDouble("Angle", angle);//, _kAngle);
						m.setDouble("Length", plCommon.length(), _kLength);
						out.appendMap("Segment[]", m);		

						//vecZM.vis(segs[x].ptMid(), bIsConcave);
						//vecYM.vis(segs[x].ptMid(), 3);
					}//next x
					
					
					
				}

			}//next i

		}//next i
		return out;
	}
	//endregion 

//region Function AppendEdgeSegments
	// appends submaps of each segment of a given planeprofile to a map
	// pp: the planeprofile to analyse
	// type: 0 = floor, 1 = wall, 2 = ceiling
	// ringMode: 0=all, 1 = contour, 2=openings
	void AppendEdgeSegments(Map& map, PlaneProfile pp, int type,int ringMode )
	{ 	
		CoordSys cs = pp.coordSys();
		Vector3d vecZ = cs.vecZ();
		
		// make sure vecZ is pointing towards the room
		if (type == 1 || type == 2)vecZ *= -1;


		PLine rings[] = pp.allRings();
		int ringIsOpenings[] = pp.ringIsOpening();

	// loop rings
		for (int r=0;r<rings.length();r++) 
	    { 
	    // skip irrelevant ring	
	    	int bIsOp= ringIsOpenings[r];
	    	if ((bIsOp && ringMode==1) || (!bIsOp && ringMode==2)){ continue;}
	    	
	    	PLine pl = rings[r];
	    	Point3d pts[] = pl.vertexPoints(false);
	    	
	    // loop segments	
	    	for (int i=0;i<pts.length()-1;i++) 
	    	{ 
	    		Point3d pt1 = pts[i];
	    		Point3d pt2 = pts[i+1];
	    		
	    	// skip short segments
	    		Vector3d vecXS = pt2 - pt1;
	    		if (vecXS.length()<U(10)){ continue;}
	    		
	    		Point3d ptm =(pt1 + pt2) * .5;
				vecXS.normalize();
				Vector3d vecYS = vecXS.crossProduct(vecZ);
				if (pp.pointInProfile(ptm+vecYS*dEps)==_kPointOutsideProfile)
				{
					vecYS *= -1;
					pt2 = pts[i];
	    			pt1 = pts[i+1];
				}
				vecXS = vecYS.crossProduct(vecZ);
				PLine plEdge(vecZ);
				plEdge.addVertex(pt1);
				plEdge.addVertex(pt2);
				
			// append map	
				Map m;
				m.setVector3d("vecX", vecXS);
				m.setVector3d("vecY", vecYS);
				m.setVector3d("vecZ", vecZ);
				m.setPoint3d("pt1", pt1);
				m.setPoint3d("pt2", pt2);
				m.setInt("type", type);
				m.setInt("isOpening", bIsOp);
				m.setPLine("plEdge", plEdge);
				map.appendMap("Segment", m);

	    	}//next i
	    }//next i
	}//endregion

	//region Function overidePrompt
	String overidePrompt(double start, double end)
	{
		String out;
		String prompt2;
	    if(start <= 0 && end <= 0)
	    	out =  T("|full height|");				    
	    else if (start > 0 && end <=0)
	    	out =  start + T(" |to upper edge|");
	    else if (start <= 0 && end >0)
	    	out = T("|from lower edge to| ") + end ;
	   	else	
	   		out = start + T(" |to| ") + end ;	
	   		
	   	out = T("|Pick next point [Start/End]|, (")+out+")";	
	   		
		return out;
	}//endregion
	
//endregion 
	

//endregion

//END Part #1//endregion 

//region Part #2

//region #JIGs

//region Jig Override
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
	    
	    for (int i=0;i<sDispReps.length();i++) 
	    	dp.showInDispRep(sDispReps[i]); 
	    dp.trueColor(lightblue);			
	//endregion 	

	//region Show potential rings
		double dOffset = dViewHeight *.0025;
		if (pts.length()<1)
		{ 
			PLine rings[] = pp.allRings();
			int isOpenings[] = pp.ringIsOpening();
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
		    	
		    	int isOpening = isOpenings[i];
		    	PlaneProfile pp1(rings[i]);
		    	PlaneProfile pp2 = pp1;

		    	pp1.shrink(-dOffset);
		    	pp2.shrink(dOffset);

		    	pp1.subtractProfile(pp2);
		    	dp.draw(pp1,_kDrawFilled,30);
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
	    		Vector3d vecPerp;
	    		int bIsStraight;
	    		Point3d ptsP[] = plPath.vertexPoints(true);
	    		if(ptsP.length()>1)
	    		{ 
	    			vecPerp = ptsP[1] - ptsP[0];vecPerp.normalize();
	    			vecPerp = vecPerp.crossProduct(_ZW);
	    			ptsP = Line(_Pt0, vecPerp).orderPoints(ptsP);
	    			bIsStraight = abs(vecPerp.dotProduct(ptsP.last() - ptsP.first())) < dEps;
	    			
	    		}
	    		
	    		
	    		
	    		int r = 255;
	    		for (int i=0;i<10;i++) 
	    		{ 
	    			dp.trueColor(rgb(r, 255, 255), i*10);
	    			
	    			PLine pl1 = plPath;
	    			if (bIsStraight)
	    				pl1.transformBy(vecPerp *- i * dOffset*.2 );
	    			else
	    				pl1.offset(-i *dOffset*.2 );//U(.2)
	    			dp.draw(pl1);
	    			
	    			PLine pl2 = plPath;
	    			if (bIsStraight)
	    				pl2.transformBy(vecPerp * i * dOffset*.2 );
	    			else
	    				pl2.offset(i * dOffset*.2);
	    			dp.draw(pl2);

	    			r -= 25;//51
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
	}//endregion 

//region SplitRoom


	String kJigSplitRoom = "JigSplitRoom";
	if (_bOnJig && _kExecuteKey==kJigSplitRoom) 
	{ 
		Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point	
		
		if (!_Map.hasPoint3d("pt1"))return;
		Point3d pt1 = _Map.getPoint3d("pt1");
		
		Body bdCubature = _Map.getBody("Cubature");
		PlaneProfile ppFlooring = _Map.getPlaneProfile("Floor");
		CoordSys cs = ppFlooring.coordSys();
		Vector3d vecZ = cs.vecZ();

		if (Line(ptJig, _ZW).hasIntersection(Plane(cs.ptOrg(), vecZ), ptJig))
		{
			Display dp(-1);
		    for (int i=0;i<sDispReps.length();i++) 
		    	dp.showInDispRep(sDispReps[i]); 			
			
			
			Vector3d vecDir = ptJig - pt1;
			vecDir.normalize();	
			Vector3d vecD = vecDir * U(10e5);
			Vector3d vecPerp = vecDir.crossProduct(-vecZ);
			
			LineSeg seg(pt1 - vecD, ptJig + vecD + vecPerp * U(10e5));
			PLine plDef; plDef.createRectangle(seg, vecDir, vecPerp);

			PlaneProfile ppX = ppFlooring;
			ppX.intersectWith(PlaneProfile(plDef));
			
			dp.trueColor(lightblue);
			dp.draw(ppX, _kDrawFilled, 60);	
			dp.draw(ppX);

			PlaneProfile ppSlice = bdCubature.getSlice(Plane(pt1, vecPerp));
			dp.trueColor(darkyellow);
			dp.draw(ppSlice, _kDrawFilled,60);
			dp.draw(ppSlice);
		
			LineSeg segs[] = ppFlooring.splitSegments(LineSeg(pt1 - vecD, ptJig + vecD), true);
			dp.trueColor(red,0);
			dp.draw(segs);

		}
		else
			reportNotice("\nunexpected " + vecZ);
		
		
		
	    return;
	}//endregion

//endregion 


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


		category = T("|Display| ") + tModel;
			String sDispReps[] = _ThisInst.dispRepNames().sorted();
			sDispReps.insertAt(0, tDisabledEntry);		
		
			String sFormat1Name=T("|Format|");	
			PropString sFormat1(nStringIndex++, "", sFormat1Name);	
			sFormat1.setDescription(T("|Defines the format|"));
			sFormat1.setCategory(category);
			sFormat1.setDefinesFormatting("TslInst", mapAdd);
		
			String sDispRepModelName=T("|Display Set|");
			PropString sDispRepModel(nStringIndex++, sDispReps, sDispRepModelName);	
			sDispRepModel.setDescription(T("|Defines the display representation|"));
			sDispRepModel.setCategory(category);
		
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
			
		category = T("|Display| ") + tAreaCertification;
			String sFormat2Name=T("|Format| ") + tAreaCertification;	
			PropString sFormat2(nStringIndex++, "", sFormat1Name);	
			sFormat2.setDescription(T("|Defines the format|"));
			sFormat2.setCategory(category);
			sFormat2.setDefinesFormatting("TslInst", mapAdd);		
			
			String sDispRepCertificationName=T("|Display Set| ") + tAreaCertification;
			PropString sDispRepCertification(nStringIndex++, sDispReps, sDispRepCertificationName);	
			sDispRepCertification.setDescription(T("|Defines the display representation|"));
			sDispRepCertification.setCategory(category);
		
			String sTransparency2Name=T("|Transparency| ") + tAreaCertification;	
			PropInt nTransparency2(nIntIndex++, 0, sTransparency2Name);	
			nTransparency2.setDescription(T("|Defines the transparency of the areas|"));
			nTransparency2.setCategory(category);

			String sDimStyle2Name=T("|DimStyle| ") + tAreaCertification;	
			PropString sDimStyle2(nStringIndex++, _DimStyles.sorted(), sDimStyle2Name);	
			sDimStyle2.setDescription(T("|Defines the DimStyle|"));
			sDimStyle2.setCategory(category);
			
			String sTextHeight2Name=T("|Text Height| ") + tAreaCertification;	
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
	String sDispRepModel=tDisabledEntry,sDispRepCertification=tDisabledEntry, 
		sDimStyle1 = _DimStyles.first(),
		sDimStyle2	= _DimStyles.first(),sPropSet = tDisabledEntry;
	

	String thisFormat = "@(Name:D\"Room\")"+
		TN("|Wall| ") +T("|brutto|")+	" @("+	kWallBrutArea		+":D:CU;m:RL2)m²" +
		TN("|Wall| ") +tNetto+			" @("+	kWallNetArea		+":D:CU;m:RL2)m²" +
		TN("|Flooring| ") +tNetto+		" @("+	kFlooringNetArea	+":D:CU;m:RL2)m²" +
		TN("|Ceiling| ") +tNetto+		" @("+	kCeilingNetArea		+":D:CU;m:RL2)m²" +
		TN("|Cubature|") +				" @("+	kCubatureVolume		+":D:CU;m:RL1)m³";

//@(Name:D"Room")
//Wand brutto @(WallBrutArea:D:CU;m:RL2)m²
//Wand netto @(WallNetArea:D:CU;m:RL2)m²
//Fußboden @(FlooringNetArea:D:CU;m:RL2)m²
//Decke @(CeilingNetArea:D:CU;m:RL2)m²
//Kubatur @(CubatureVolume:D:CU;m:RL1)m³
//
	String sFormat1 = "@(Name:D\"Room\")" ;
//	"@(Name:D\"Room\")" + "\\P" + T("|Area| @(FloorArea:D)") +  
//		"\\P" + T("|Cubature| @(Cubature:D:CU;m:RL1)m3") ;
	String sFormat2 = thisFormat;


	String sAvailablePropSetNames[] = _ThisInst.availablePropSetNames();
	
	{
		String k;
	
		Map m= mapSetting;//.getMap("SubNode[]");
		k=kPropSet;				if (m.hasString(k))	sPropSet = m.getString(k);

		k=kDispRep+"1";			if (m.hasString(k))	sDispRepModel = m.getString(k);
		k=kDispRep+"2";			if (m.hasString(k))	sDispRepCertification = m.getString(k);
		
		k="Format1";			if (m.hasString(k) && m.getString(k).length()>0)	sFormat1 = m.getString(k);
		k="Format2";			if (m.hasString(k) && m.getString(k).length()>0)	sFormat2 = m.getString(k);
		
		k=kDimStyle+"1";		if (m.hasString(k))	sDimStyle1 = m.getString(k);
		k=kDimStyle+"2";		if (m.hasString(k))	sDimStyle2 = m.getString(k);

		k=kTextHeight+"1";		if  (m.hasDouble(k)) dTextHeight1 = m.getDouble(k);
		k=kTextHeight+"2";		if (m.hasDouble(k))	dTextHeight2 = m.getDouble(k);

		k=kColor+"1";			if (m.hasInt(k))	nColor1 = m.getInt(k);
		k=kColor+"2";			if (m.hasInt(k))	nColor2 = m.getInt(k);
		k=kTransparency+"1";	if (m.hasInt(k))	nTransparency1 = m.getInt(k);
		k=kTransparency+"2";	if (m.hasInt(k))	nTransparency2 = m.getInt(k);
		
		if (sAvailablePropSetNames.findNoCase(sPropSet,-1)<0)
			sPropSet = tDisabledEntry;
	
	
		k=kIgnoreOpeningArea;		if (m.hasDouble(k))	dIgnoreOpeningArea = m.getDouble(k);
	
//		k=kTextHeight;				if (m.hasDouble(k))	dTextHeight1 = m.getDouble(k);
//		k=kDispRep;					if (m.hasString(k))	sDispRepModel = m.getString(k);
//		k=kDimStyle;				if (m.hasString(k))	sDimStyle = m.getString(k);
//		k=kColor;					if (m.hasInt(k))	nc = m.getInt(k);
//		k=kTransparency;			if (m.hasInt(k))	nt = m.getInt(k);
		
	}

//End SETTINGS//endregion	

//region Painters

// Get or create default painter definition
	String sPainterCollection = "Raum\\";
	PainterDefinition pds[0];
	
//region Vorwand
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
	//endregion 	

//region Aussenwand	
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
	//endregion
	
//region Innenwand		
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
	//endregion

//region Innenwand		
	String sPainterCubature = "Kubatur";
	String sPDCubature = sPainterCollection + sPainterCubature;
	PainterDefinition pdCubature(sPDCubature);	
	if (!pdCubature.bIsValid())
	{ 
		pdCubature.dbCreate();
		if (pdCubature.bIsValid())
		{ 
			pdCubature.setType("ElementWallStickFrame");
			pdCubature.setFilter("!StartsWith(ElementType,'O') and !StartsWith(ElementType,'P')");
			pdCubature.setFormat("@(GroupLevel2)");
			pds.append(pdCubature);
		}
	}
	else
		pds.append(pdCubature);
	//endregion

	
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
	
category = T("|Display|");
	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(0), sTextHeightName);	
	dTextHeight.setDescription(T("|Defines an override of the text height|") + T(", |0 = bySettings|"));
	dTextHeight.setCategory(category);
	dProps.append(dTextHeight);
	
//End Properties//endregion 

//region Display
	if (dTextHeight>0)
	{ 
		dTextHeight1= dTextHeight;
		dTextHeight2 = dTextHeight;
	}

	Display dpPlan(nColor1), dpModel(nColor1),dpPlan2(nColor2), dpModel2(nColor2), dpJig(2);
	double textHeight1 = dTextHeight1>0?dTextHeight1:U(100);
	double textHeight2 = dTextHeight2>0?dTextHeight2:U(100);
	int bHasMultiDispRep = sDispRepModel != sDispRepCertification && sDispRepModel != tDisabledEntry && sDispRepCertification != tDisabledEntry;

	dpPlan.dimStyle(sDimStyle1);
	if (textHeight1>0)dpPlan.textHeight(textHeight1);	
	dpPlan.addViewDirection(_ZW);
	
	dpModel.dimStyle(sDimStyle1);
	if (textHeight2>0)dpModel.textHeight(textHeight2);
	dpModel.addHideDirection(_ZW);
	if (sDispRepModel != tDisabledEntry) 
	{
		dpPlan.showInDispRep(sDispRepModel);
		dpModel.showInDispRep(sDispRepModel);		
	}

	dpPlan2.dimStyle(sDimStyle2);
	if (dTextHeight2>0)dpPlan2.textHeight(dTextHeight2);	
	dpPlan2.addViewDirection(_ZW);
	
	dpModel2.dimStyle(sDimStyle2);
	if (dTextHeight2>0)dpModel2.textHeight(dTextHeight2);
	dpModel2.addHideDirection(_ZW);
	if (sDispRepCertification != tDisabledEntry) 
	{
		dpPlan2.showInDispRep(sDispRepCertification);
		dpModel2.showInDispRep(sDispRepCertification);		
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
			
		
		//_Pt0 = getPoint();
		_Map.setInt("mode", 1);
		
		return;
	}			
//endregion 


	
	

	

//region Get roofplanes and elements
	ERoofPlane erpAll[]= CollectProjectRoofPlanes();

	ElementWallSF elInteriors[] = GetSFWallsByPainter(pdInterior, _Element);
	ElementWallSF elExteriors[] = GetSFWallsByPainter(pdExt, _Element);
	ElementWallSF elFrontWalls[] = GetSFWallsByPainter(pdFrontWall, _Element);
	
	ElementWallSF elAll[0];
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
			
			
			//{ Display dpx(4);for (int i=0;i<sDispReps.length();i++) dpx.showInDispRep(sDispReps[i]);  dpx.draw(pp,_kDrawFilled,30);}
			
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
		
		//subtract floorStructure
		{ 
			PlaneProfile ppSub;
			ppSub.createRectangle(LineSeg(pt1, pt2 - vecY * U(10e4)), vecX, vecY);//ppSub.vis(2);
			ppc.subtractProfile(ppSub);
		}
		
		
		//drawPlaneProfile(ppc, 0, 4, 20); //#func
		
		
		ppOut = ppc;		
		return ppOut;
	}
//endregion 

//End Part #2 //endregion

//region Part #3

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

//END Part #3 //endregion 

//region Mode 0 Room Mode
if (nMode == 0)
{
	
	//region Part #4
	
	//region General
	Map mapAdd;
	addRecalcTrigger(_kGripPointDrag, "_Pt0");
	
	if (sPropSet != tDisabledEntry)
	{
		String sAttachedNames[] = _ThisInst.attachedPropSetNames();
		int n1 = sAttachedNames.findNoCase(sPropSet ,- 1);
		if (n1 < 0)
		{
			_ThisInst.attachPropSet(sPropSet);
			sAttachedNames = _ThisInst.attachedPropSetNames();
			n1 = sAttachedNames.findNoCase(sPropSet ,- 1);
		}
		
		if (n1 >- 1)
			mapAdd = _ThisInst.getAttachedPropSetMap(sPropSet);
	}
	//endregion
	
	//region Grip Management 'GM'
	addRecalcTrigger(_kGripPointDrag, "_Grip");
	_ThisInst.setAllowGripAtPt0(false);
	String kGripTag = "Tag";
	String kGrips[] = { kGripTag};
	int nGrips[] ={ -1};
	Point3d ptLocs[] ={ _Pt0};
	for (int i = 0; i < _Grip.length(); i++)
	{
		int n = kGrips.findNoCase(_Grip[i].name() ,- 1);
		if (n >- 1)nGrips[n] = i;
	}
	
	//Create grips
	for (int i = 0; i < kGrips.length(); i++)
	{
		if (nGrips[i] < 0)
		{
			Grip grip;
			grip.setPtLoc(ptLocs[i]);
			grip.setVecX(_XW);
			grip.setVecY(_YW);
			grip.setColor(i == 0 ? 40 : 4);
			grip.setShapeType(i == 0 ? _kGSTCircle : _kGSTArrow);
			grip.setName(kGrips[i]);
			grip.addHideDirection(_XW);
			grip.addHideDirection(-_XW);
			grip.addHideDirection(_YW);
			grip.addHideDirection(-_YW);
			
			_Grip.append(grip);
			nGrips[i] = _Grip.length() - 1;
		}
	}//next i
	
	int nGripTag = nGrips[0];
	
	int indexOfMovedGrip = Grip().indexOfMovedGrip(_Grip);
	int bTagGripMoved = indexOfMovedGrip == nGripTag;
	
	Point3d ptTag = nGripTag >- 1 ? _Grip[nGripTag].ptLoc() : _Pt0;
	
	
	//endregion
	
	
	//region Collect other entities defining or manipulating the room
	
	
	
	
	
	// subtraction plines
	String kFloorSubtraction = "FloorSubtraction", kCeilingSubtraction = "CeilingSubtraction";
	EntPLine eplFloorSubtractions[0];
	PLine plFloorSubtractions[] = GetPLineArray(kFloorSubtraction, eplFloorSubtractions, _Map );
	_Entity.append(AppendEntPLines(eplFloorSubtractions));
	
	EntPLine eplCeilingSubtractions[0];
	PLine plCeilingSubtractions[] = GetPLineArray(kCeilingSubtraction, eplCeilingSubtractions, _Map );
	_Entity.append(AppendEntPLines(eplCeilingSubtractions));
	
	EntPLine eplDef;
	Opening openings[0];
	for (int i = 0; i < _Entity.length(); i++)
	{
		Entity& e = _Entity[i];
		setDependencyOnEntity(e);
		
		Opening o = (Opening)e;
		if (o.bIsValid() && openings.find(o) < 0)
		{
			openings.append(o);
			continue;
		}
		
		EntPLine epl = (EntPLine)e;
		if (epl.bIsValid() && _Map.getEntity("eplDef") == epl)
		{
			eplDef = epl;
			continue;
		}
		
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
	
	
	
	
	
	
	//endregion
	
	//region Get floor outline and group
	// get floor group
	Group grElement = elCubatures.first().elementGroup();
	String sFloorName = grElement.namePart(0) + "\\" + grElement.namePart(1);
	Group grFloor(sFloorName);
	String sGroupNameRoom = "9__Räume";
	Group grRoom(sFloorName + "\\" + sGroupNameRoom);
	if ( ! grRoom.bExists())
		grRoom.dbCreate();
	if (grRoom.bExists())
		grRoom.addEntity(_ThisInst, true, 0, 'I');
	
	double dFloorHeight = grFloor.dFloorHeight();
	Point3d ptFloor = _PtW + _ZW * dFloorHeight;
	Point3d ptBase = ptFloor + _ZW * dBaseHeight;
	Point3d ptMaxHeight = ptFloor + _ZW * dMaxHeight;
	CoordSys csFloor(ptBase, _XW, _YW, _ZW);
	Plane pnFloor(ptBase, _ZW);
	
	// Build floor outline
	String sCubatureTag; //a unique key based on the linked cubature elements
	PlaneProfile ppStorey(csFloor);
	PlaneProfile ppOutlineCubatures[0];
	Point3d ptsZ[0]; //collection of extreme points of all cubature elements
	for (int i = 0; i < elCubatures.length(); i++)
	{
		ElementWallSF& e = elCubatures[i];
		//if (bDebug)e.bodyExtents().vis(2);
		
		sCubatureTag += e.uniqueId() + "_";
		
		Opening _openings[] = e.opening();
		for (int j = 0; j < _openings.length(); j++)
		{
			Opening o = _openings[j];
			if (openings.find(o) < 0)
			{
				_Entity.append(o);
				openings.append(o);
			}
		}//next j
		
		PlaneProfile pp(csFloor);
		PlaneProfile ppn;
		
		// get cached outline
		int n = elAll.find(e);
		if (n >- 1)
		{
			ppn = ppOutlines[n];
			ptsZ.append(bdWalls[n].extremeVertices(_ZW));
		}
		else
		{
			PLine pl = e.plOutlineWall();
			ppn.joinRing(e.plOutlineWall(), _kAdd);
		}
		
		ppn.shrink(-dEps); //if not blown up some joins could fail
		pp.unionWith(ppn);
		ppStorey.unionWith(ppn);
		
		//{Display dpx(3); dpx.draw(pp,_kDrawFilled, 20);}
		pp.shrink(dEps);
		ppOutlineCubatures.append(pp);
		
		
		
		
		
	}//next i
	ppStorey.shrink(-U(1));
	ppStorey.shrink(dEps + U(1));
	//	{Display dpx(2); for (int i=0;i<sDispReps.length();i++)
	//		dpx.showInDispRep(sDispReps[i]);
	//	dpx.draw(ppStorey,_kDrawFilled, 20);}
	
	// draw alert if no room could be detected
	int bHasValidStorey = ppStorey.allRings(false, true).length() > 0;
	if ( ! bHasValidStorey)
	{
		Vector3d vecs[0];
		DrawPlaneProfileInDispRep(ppStorey, 1, 10, true, sDispReps, vecs, vecs);
	}
	
	
	
	
	//endregion
	
	//region Get relevant roofplanes
	// Collect positive roofplane codes
	String sCodes[0];
	for (int i = 0; i < elCubatures.length(); i++)
	{
		ElementWallSF e = elCubatures[i];
		
		String code = e.roofCodeExpression();
		int n = code.find("-", 0, false);
		if (code.length() > 2 && n == 0)
		{
			code = code.right(code.length() - 2);
		}
		else if (code.length() > 2 && n > 0)
		{
			code = code.left(n);
		}
		
		for (int i = 0; i < code.length(); i++)
		{
			char ch = code.getAt(i);
			String s = (String)ch;
			if (sCodes.find(s) < 0)
				sCodes.append(s);
		}//next i
	}//next i
	
	
	ERoofPlane erps[] = FilterRoofPLanes(sCodes, ppStorey);
	
	//endregion
	
	//region Get potential slabs
	Slab slabs[0];
	{
		Entity ents[] = grFloor.collectEntities(true, Slab(), _kModelSpace);
		for (int i = 0; i < ents.length(); i++)
		{
			Slab slab = (Slab)ents[i];
			if (slab.bIsValid())
				slabs.append(slab);
			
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
		for (int i = elCubatures.length() - 1; i >= 0; i--)
		{
			ElementWallSF& e = elCubatures[i];
			PlaneProfile ppc = ppOutlineCubatures[i];
			ppc.intersectWith(pp2);
			if (ppc.area() < pow(dEps, 2))
			{
				if (bDebug)e.bodyExtents().vis(1);
				//drawPlaneProfile(ppc, 0, 3, 70);//#func
				elCubatures.removeAt(i);
			}
		}//next i
		
		// Remove frontwalls not the room and belonging to same storey
		for (int i = elFrontWalls.length() - 1; i >= 0; i--)
		{
			ElementWallSF& e = elFrontWalls[i];
			Group gr = e.elementGroup();
			String name = gr.namePart(0) + "\\" + gr.namePart(1);
			
			int n = elAll.find(e);
			if (n >- 1)
			{
				PlaneProfile ppc = ppOutlines[n];
				ppc.intersectWith(pp2);
				if (n >- 1 && name != sFloorName || ppc.area() < pow(U(5), 2))
				{
					if (bDebug)e.bodyExtents().vis(12);
					elFrontWalls.removeAt(i);
				}
			}
			
		}//next i
		
	}//next r
	
	
	PlaneProfile ppPlanCubature = ppCubature;
	if (eplDef.bIsValid())
	{
		PlaneProfile ppX(csFloor);
		ppX.joinRing(eplDef.getPLine(), _kAdd);
		PlaneProfile ppc = ppX;
		ppc.intersectWith(ppCubature);
		if (ppc.area() > pow(dEps, 2))
		{
			ppPlanCubature = ppc;
		}
	}
	
	//	{
	//		Vector3d vecs[0];
	//		DrawPlaneProfileInDispRep(ppPlanCubature, 1, 10, sDispReps, vecs, vecs);
	//	}
	
	
	
	
	//endregion
	
	//region Get Cubature Solid
	
	Line lnZ(_PtW, _ZW);
	ptsZ = lnZ.orderPoints(ptsZ, dEps);
	
	Point3d ptTopCubature = ppPlanCubature.ptMid();
	ptTopCubature += _ZW * (_ZW.dotProduct(ptFloor - ptTopCubature) + dMaxHeight);
	if (dMaxHeight <= 0 && ptsZ.length() > 0)
		ptTopCubature += _ZW * (_ZW.dotProduct(ptsZ.last() - ptTopCubature));
	
	double dZCubature = _ZW.dotProduct(ptTopCubature - ptBase);
	if (dZCubature <= 0)dZCubature = U(10e3);
	//ptTopCubature.vis(20);
	
	Body bdCubature;
	ModifyCubature(bdCubature, dZCubature, ppPlanCubature);
	
	// Identify solitary walls not stretching to top of cubature
	ElementWallSF elSolitaries[0];
	for (int i = elCubatures.length() - 1; i >= 0; i--)
	{
		ElementWallSF e = elCubatures[i];
		int n = elAll.find(e);
		if (n < 0) { continue; }
		Body& bd = bdWalls[n];
		PlaneProfile& pp = ppOutlines[n];
		Vector3d vecz = e.vecZ();
		vecz = vecz * (.5 * bd.lengthInDirection(vecz) + dEps);
		Point3d pts[] = bd.extremeVertices(_ZW);
		Point3d pta = pp.ptMid() - vecz;//pta.vis(6);
		Point3d ptb = pp.ptMid() + vecz;//ptb.vis(6);
		
		if (ppPlanCubature.pointInProfile(pta) == _kPointInProfile && ppPlanCubature.pointInProfile(ptb) == _kPointInProfile)
		{
			//			bd.vis(4);			ppOutlines[n].vis(3);
			ModifyCubature(bdCubature, dZCubature, pp);
			bdCubature.subPart(bd);
			elCubatures.removeAt(i);
			elSolitaries.append(e);
		}
	}
	
	// Create a cubature floorplan excluding solitary walls
	PlaneProfile ppBoundingPlanCubature = ppPlanCubature;
	for (int i = 0; i < elSolitaries.length(); i++)
	{
		ElementWallSF e = elSolitaries[i];
		int n = elAll.find(e);
		if (n < 0) { continue; }
		PlaneProfile& pp = ppOutlines[n];
		ppBoundingPlanCubature.unionWith(pp);
	}//next i
	int bHasSolitaryWall;
	if (elSolitaries.length() > 0)
	{
		ppBoundingPlanCubature.simplify();
		bHasSolitaryWall = true;
		//ppBoundingPlanCubature.vis(51);
	}
	
	
	
	
	
	
	// Trim by roofplanes and collect ceiling areas
	Map mapCeilings[0];
	//CoordSys csCeilings[] = { CoordSys(ptTopCubature, _XW, _YW, _ZW)}; // add max height plane by default
	
	if (abs(dMaxHeight) < dEps)
	{
		
		//region ERoofPlanes
		ERoofPlane erpCs[0];
		for (int i = 0; i < erps.length(); i++)
		{
			ERoofPlane& erp = erps[i];
			PLine pl = erp.plEnvelope();
			PlaneProfile ppx(pl);
			ppx.project(Plane(ptBase, _ZW), _ZW, dEps);
			
			if (ppx.intersectWith(ppPlanCubature))
			{
				Body bd(pl, _ZW * U(10e3), 1);
				if (bd.hasIntersection(bdCubature))
				{
					//bd.vis(6);
					bdCubature.subPart(bd);
					erpCs.append(erp);
				}
			}
		}//next i
		
		for (int i = 0; i < erpCs.length(); i++)
		{
			ERoofPlane erp = erpCs[i];
			CoordSys csc = erp.coordSys();
			PlaneProfile pp = bdCubature.extractContactFaceInPlane(Plane(csc.ptOrg(), csc.vecZ()), dEps);
			if (pp.area() > pow(dEps, 2))
			{
				//pp.vis(i);
				Map m;
				m.setEntity("erp", erp);
				m.setPlaneProfile("pp", pp);
				mapCeilings.append(m);
			}
		}//next i
		//endregion
		
		//region Slabs
		Slab slabCs[0];
		for (int i = 0; i < slabs.length(); i++)
		{
			Slab slab = slabs[i];
			
			// ignore slabs below base
			if (_ZW.dotProduct(slab.coordSys().ptOrg() - ptBase) <= (dFloorStructure + dEps))
			{
				continue;
			}
			slab.coordSys();
			PLine pl = slab.getPLine();
			PlaneProfile ppx(pl);
			ppx.project(Plane(ptBase, _ZW), _ZW, dEps);
			
			if (ppx.intersectWith(ppPlanCubature))
			{
				Body bd(pl, _ZW * U(10e3), 1);
				if (bd.hasIntersection(bdCubature))
				{
					//bd.vis(6);
					bdCubature.subPart(bd);
					slabCs.append(slab);
				}
			}
		}//next i
		for (int i = 0; i < slabCs.length(); i++)
		{
			Slab slab = slabCs[i];
			CoordSys csc = slab.coordSys();	csc.vis(1);
			//PlaneProfile pp = bdCubature.getSlice(Plane(csc.ptOrg(), csc.vecZ()));
			PlaneProfile pp = bdCubature.extractContactFaceInPlane(Plane(csc.ptOrg(), csc.vecY()), dEps);
			if (pp.area() > pow(dEps, 2))
			{
				Map m;
				m.setEntity("slab", slab);
				m.setPlaneProfile("pp", pp);
				mapCeilings.append(m);
			}
		}//next i
		//endregion
		
		
		
	}
	
	// append top of cubature
	//	if (mapCeilings.length()<1)
	{
		PlaneProfile pp = bdCubature.extractContactFaceInPlane(Plane(ptTopCubature, _ZW), dEps);
		if (pp.area() > pow(dEps, 2))
		{
			//pp.vis(2);
			Map m;
			m.setPlaneProfile("pp", pp);
			mapCeilings.append(m);
		}
	}
	
	//if (bDebug)bdCubature.vis(211);
	double dVolCubature = bdCubature.volume();
	//endregion
	
	//region Remove potential wall body intersections
	{
		// Sample HSB-18580 O001 vs O051, see 1.
		PlaneProfile ppTest = ppPlanCubature;
		ppTest.shrink(-U(5));
		//ppTest.vis(6);
		
		for (int i = 0; i < elCubatures.length() - 1; i++)
		{
			ElementWallSF e1 = elCubatures[i];
			int n1 = elAll.find(e1);
			if (n1 < 0) { continue; }
			Body& bd1 = bdWalls[n1];
			PlaneProfile pp1 = ppOutlines[n1];
			Vector3d vecZ1 = e1.vecZ();
			for (int j = i + 1; j < elCubatures.length(); j++)
			{
				ElementWallSF e2 = elCubatures[j];
				int n2 = elAll.find(e2);
				if (n2 < 0) { continue; }
				Body& bd2 = bdWalls[n2];
				PlaneProfile pp2 = ppOutlines[n2];
				Vector3d vecZ2 = e2.vecZ();
				
				// Wall Solid Intersection found
				if (bd1.hasIntersection(bd2))
				{
					int b1minus2; //by default subtract second from first
					//				PlaneProfile ppx = pp1; // TODO modify ppOutlines
					//				ppx.intersectWith(pp2);
					
					// on parallel connections prioritize the one with larger contact
					int bIsParallel = e1.vecX().isParallelTo(e2.vecX());
					if (bIsParallel)
					{
						pp1.intersectWith(ppTest);
						pp2.intersectWith(ppTest);
						if (pp1.area() < pp2.area())
							b1minus2 = true;
					}
					// test connection
					else
					{
						//pp1.vis(1);		pp2.vis(2);
						
						// get intersection points with other wall
						Point3d ptm1 = pp1.ptMid();
						double z1 = .5 * pp1.dY();
						Point3d pts2[] = pp2.intersectPoints(Plane(ptm1 - vecZ1 * z1, vecZ1), true, false);
						pts2.append(pp2.intersectPoints(Plane(ptm1 + vecZ1 * z1, vecZ1), true, false));
						
						Point3d ptm2 = pp2.ptMid();
						double z2 = .5 * pp2.dY();
						Point3d pts1[] = pp1.intersectPoints(Plane(ptm2 - vecZ2 * z2, vecZ2), true, false);
						pts1.append(pp1.intersectPoints(Plane(ptm2 + vecZ2 * z2, vecZ2), true, false));
						
						int num1 = pts1.length();
						int num2 = pts2.length();
						
						// L-Connections prioritize the one with larger contact
						if (abs(num1 - num2) < 2)
						{
							pp1.intersectWith(ppTest);
							pp2.intersectWith(ppTest);
							if (pp1.area() < pp2.area())
								b1minus2 = true;
						}
						// T-Connections prioritize the female wall
						else if (num2 > num1)
						{
							b1minus2 = true;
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
	// END Part #4 //endregion
	
	
	
	
	
	//Part #4 //endregion
	
	//region Part #5
	
	//region Collect openings touching the cubature solid
	Map mapOpenings[0]; //a map carrying relevant data per opening
	Opening openingsThis[0];
	Body bdCubatureOpenings[0], bdCubatureGros = bdCubature;
	int nOpeningTypes[0];
	
	{
		
		PlaneProfile ppContactShapes[0];
		Opening openingsC[] = CollectOpenings(bdCubature, ppPlanCubature, openings, ppOutlines, elAll, ppContactShapes);
		
		
		//ppPlanCubature.vis(252);
		//PlaneProfile ppPlan = bHasSolitaryWall?ppPlanCubature:ppLa
		for (int i = 0; i < openingsC.length(); i++)
		{
			String k;
			Opening o = openingsC[i];
			CoordSys cso = o.coordSys();
			Element e = o.element();
			
			int n = elAll.find(e);
			PlaneProfile ppOutline;
			if (n >- 1)		ppOutline = ppOutlines[n];
			else			ppOutline = PlaneProfile(e.plOutlineWall());
			ppOutline.vis(40);
			
			int type = o.openingType();//_kNoOpening, _kOpening, _kWindow, _kDoor, _kAssembly
			double sillHeight = o.sillHeight();
			Vector3d vecX = e.vecX();
			Vector3d vecY = e.vecY();
			Vector3d vecZ = e.vecZ();
			Vector3d vecZO = cso.vecZ();
			
			Map mapAuto = o.getAutoPropertyMap();
			
			PlaneProfile shape(cso);
			shape.joinRing(o.plShape(), _kAdd);	//shape.extentInDir(vecX).vis(1);
			Point3d pt = shape.ptMid();//pt.vis(4);
			
			//get closest point on room outline
			Point3d pts[] = ppOutline.intersectPoints(Plane(pt, vecX), true, false);
			Point3d ptNext = GetClosestPointToRoom(pt, pts, ppPlanCubature, vecZ);
			
			k = "Stil";
			String style = mapAuto.hasString(k) ? mapAuto.getString(k) : "";
			int bIsSlidingDoor = type == _kDoor && style.find("schieb", 0, false) >- 1;
			int bIsOpeningDoor = type == _kDoor && style.find("durchga", 0, false) >- 1;
			
			//region Special Types
			if (bIsSlidingDoor)
			{
				dpPlan.draw("TODO Schiebetür", cso.ptOrg(), _XW, _YW, 1, 0, _kDeviceX);
			}
			else if (bIsSlidingDoor)
			{
				dpPlan.draw("TODO Durchgang", cso.ptOrg(), _XW, _YW, 1, 0, _kDeviceX);
			}
			//endregion
			
			//region Collect frame width
			double frameWidth;
			k = "Rahmenbreite";
			
			//...  by child openings if of type assembly
			if (type == 4)
			{
				Entity _ents[] = e.elementGroup().collectEntities(true, Opening(), _kModelSpace);
				for (int j = 0; j < _ents.length(); j++)
				{
					if (_ents[j] == e) { continue; }
					Opening opc = (Opening)_ents[j];
					
					// override property map by child propertymap
					if (opc.parentEntity() == o)
					{
						Map mapAutoC = opc.getAutoPropertyMap();
						if (mapAutoC.hasDouble(k))
						{
							mapAuto = mapAutoC;
							break;
						}
					}
				}//next j
			}
			frameWidth = mapAuto.getDouble(k);
			
			if (type == 3 && pts.length() > 1)
			{
				frameWidth = abs(vecZ.dotProduct(pts.first() - pts.last()));
			}
			
			
			if (frameWidth < dEps)
			{
				Body bdo = o.realBodyTry(_ZW, "Modell 1-50");//bdo.vis(150);
				if ( ! bdo.isNull())
					frameWidth = bdo.lengthInDirection(vecZ);
			}
			
			
			//cso.vis(150);	dpPlan.draw(type + " " + frameWidth, cso.ptOrg(), _XW, _YW, 1, 0, _kDeviceX);
			//endregion
			
			
			
			
			//region Get (extended) Opening shape and solid
			
			
			if (bDebug)DrawTextPlanView("Opening\n" + type + " " + frameWidth, pt, dpPlan2, vecX, 6);
			
			
			
			
			int bIgnoreOpening;
			double area = shape.area();
			if (area < pow(dEps, 2)) { continue; }
			// convert to square meter
			{
				Map m;
				m.setDouble("area", area, _kArea);
				area = _ThisInst.formatObject("@(area:CU;m)", m).atof();
			}
			if (dIgnoreOpeningArea > pow(U(1), 2) && area <= dIgnoreOpeningArea)
			{
				bIgnoreOpening = true;
				reportMessage(TN("|Opening| ") + o.handle() + " " + area + T("m² |below required area of| ") + dIgnoreOpeningArea + "m²");
			}
			
			
			
			int bStretchToBottom = sillHeight <= (dFloorStructure + dFloorHeight);
			if (bStretchToBottom)//stretch doors to bottom if within floor structure
			{
				PLine rec;
				Vector3d vec = .5 * (.5 * vecX * shape.dX() - vecY * dFloorStructure);
				rec.createRectangle(LineSeg(pt - .5 * vecX * shape.dX(), pt + .5 * vecX * shape.dX() - vecY * sillHeight), vecX, vecY);
				rec.transformBy(-.5 * vecY * shape.dY());	//rec.vis(6);
				shape.joinRing(rec, _kAdd);
			}
			//shape.vis(3);
			//endregion
			
			
			
			PlaneProfile ppc(cso);
			ppc.joinRing(e.plEnvelope(), _kAdd);
			PlaneProfile ppContact = bdCubature.extractContactFaceInPlane(Plane(ptNext, vecZ), U(1));
			if (ppc.intersectWith(ppContact))
			{
				shape.vis(i + 1);
				//				ppc.vis(150);
			}
			else
			{
				//ppContact.vis(1);				
				continue;
			}
			
			PlaneProfile ppx = ppc;
			ppx.intersectWith(shape);
			
			
			double dzo = abs(vecZ.dotProduct(ptNext - pt)) - .5 * frameWidth;
			
			// Doors contribute towards opening direction
			if (type == 3)
			{
				vecZO.vis(ptNext, 3);
				if (ppPlanCubature.pointInProfile(ptNext + vecZO * dEps) == _kPointOutsideProfile)
					dzo = frameWidth;
				else
					dzo = 0;
			}
			
			if (ppx.area() > pow(dEps, 2) && dzo > dEps)
			{
				PLine rings[] = ppx.allRings(true, false);
				if (rings.length() < 1) { continue; }
				if (vecZ.dotProduct(ptNext - pt) < 0)vecZ *= -1;
				
				PLine ring = rings.first();
				if (type == 3)
					ring.transformBy(-vecZ * frameWidth);
				else
					ring.transformBy(vecZ * .5 * frameWidth);	//ring.vis(2);
				nOpeningTypes.append(type);
				openingsThis.append(o);
				
				Body bd(ring, vecZ * dzo, 1);				bd.vis(150);vecZ.vis(bd.ptCen(), 150);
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
				m.setDouble("area", shape.area());
				m.setDouble("volume", vol);
				m.setInt("stretchToBottom", bStretchToBottom);
				m.setInt("ignoreArea", bIgnoreOpening);
				mapOpenings.append(m);
				
				//if (bDebug)drawPLine(shape, 0, type, 90); //#func
			}
			//if (bDebug)drawPlaneProfile(ppc, 0, 2, 80); //#func
		}//next o
		
	}
	
	
	// append cubature volume
	mapAdd.setDouble(kCubatureVolume, dVolCubature, _kVolume);
	
	//Collect openings touching the cubature solid //endregion
	
	//region Profile collections and flags
	Map mapWalls[0], mapFrontWalls[0]; //an array of maps where each submap describes one face a wall
	PlaneProfile ppNetWalls[0], ppNetFrontWalls[0], ppNetIslandWalls[0];
	PLine plOpeningReveals[0];
	int bShowNetWall, bShowFrontWall, bShowIslandWall = true, bShowCeiling = true, bShowOpeningReveal = true;
	Point3d ptBaseRoom = bdCubatureGros.ptCen();
	ptBaseRoom += _ZW * _ZW.dotProduct(ptBase - ptBaseRoom);
	PlaneProfile ppFlooring = bdCubatureGros.getSlice(Plane(ptBaseRoom + _ZW * dFloorStructure, _ZW));
	//endregion
	
	//region Get Cubature Wall Profiles
	
	{
		ElementWallSF elements[] = elCubatures;
		PlaneProfile ppPlan = ppBoundingPlanCubature; //if no solitaries found it is identical to ppPlanCubature
		
		for (int j = 0; j < 2; j++)
		{
			PLine rings[] = ppPlan.allRings(true, false);
			for (int r = 0; r < rings.length(); r++)
			{
				PLine ring = rings[r];
				ring.transformBy(_ZW * dFloorStructure);	//ring.vis(j + 2);
				
				// Loop segments
				Point3d pts[] = ring.vertexPoints(false);
				for (int p = 0; p < pts.length() - 1; p++)
				{
					Point3d pt1 = pts[p], pt2 = pts[p + 1];
					//PLine pl(pt1, pt2);pl.transformBy(_ZW * U(50));pl.vis(p);
					
					// Test against front walls to manipulate net area
					PlaneProfile ppSub;
					for (int i = 0; i < elFrontWalls.length(); i++)
					{
						PlaneProfile ppc = 	getCommonWallShape(pt1, pt2, elFrontWalls[i], bdCubature);
						if (ppSub.area() < pow(dEps, 2))
							ppSub = ppc;
						else
							ppSub.unionWith(ppc);
						
					}
					//DrawPlaneProfileInDispRep(ppSub, 6, 10, sDispReps);
					
					// Test against each wall
					for (int i = 0; i < elements.length(); i++)
					{
						ElementWallSF& e = elements[i];
						PlaneProfile ppc = 	getCommonWallShape(pt1, pt2, e, bdCubature);
						
						if (ppc.area() > pow(dEps, 2))
						{
							Map m;
							m.setEntity("element", e);
							m.setInt("wallType", 1); //0 = NA, 1 = cubature, 2 = front wall, 3 = island
							m.setPlaneProfile("ppGros", ppc);
							
							PlaneProfile ppNet = ppc;
							ppNet.subtractProfile(ppSub);
							m.setPlaneProfile("ppNet", ppNet);
							
							mapWalls.append(m);
							ppNetWalls.append(ppc);
							
							//if (bShowNetWall)DrawPlaneProfileInDispRep(ppNet, 6, 10, sDispReps);
						}
					}//next i
				}//next p
			}//next r
			
			// if solitaries are found run with additional set
			if ( ! bHasSolitaryWall) { break; }
			elements = elSolitaries;
			ppPlan = ppPlanCubature;
			
		}//next j
		
	}
	
	
	//bdCubature.vis(7);
	
	//endregion
	
	//region Get Front Wall Profiles
	{
		PlaneProfile ppFrontCubature = ppPlanCubature;
		for (int i = 0; i < elFrontWalls.length(); i++)
		{
			ElementWallSF e = elFrontWalls[i];
			int n = elAll.find(e);
			PlaneProfile ppOutline;
			if (n >- 1)		ppOutline = ppOutlines[n]; //plOutline.createConvexHull(Plane(e.ptOrg(), vecY), .getGripVertexPoints());
			else			ppOutline = PlaneProfile(e.plOutlineWall());
			ppOutline.vis(3);
			
			ppFrontCubature.subtractProfile(ppOutline);
			ppFrontCubature.shrink(U(1));
			ppFrontCubature.shrink(-U(1));
			ppFlooring.subtractProfile(ppOutline);
		}//next i
		
		//drawPlaneProfile(ppFrontCubature, 0, 6, 90); //#func
		PLine rings[] = ppFrontCubature.allRings(true, false);
		
		for (int r = 0; r < rings.length(); r++)
		{
			PLine ring = rings[r];
			ring.transformBy(_ZW * dFloorStructure);	//ring.vis(6);
			
			// Loop segments
			Point3d pts[] = ring.vertexPoints(false);
			for (int p = 0; p < pts.length() - 1; p++)
			{
				Point3d ptB = pts[p + 1];
				Point3d ptA = pts[p];
				
				PLine pl(ptA, ptB); pl.transformBy(_ZW * U(200));pl.vis(p);
				
				// Test against each wall
				for (int i = 0; i < elFrontWalls.length(); i++)
				{
					PlaneProfile ppc = 	getCommonWallShape(ptA, ptB, elFrontWalls[i], bdCubature);	//#func
					if (ppc.area() > pow(dEps, 2))
					{
						Map m;
						m.setEntity("element", elFrontWalls[i]);
						m.setInt("wallType", 2); //0 = NA, 1 = cubature, 2 = front wall, 3 = island
						m.setPlaneProfile("ppGros", ppc);
						m.setPlaneProfile("ppNet", ppc);
						mapWalls.append(m);
						
						ppNetFrontWalls.append(ppc);
						
						//DrawPlaneProfileInDispRep(ppc, (p+1), 10, sDispReps);
					}
				}//next i
			}//next p
		}//next r
	}
	//endregion
	
	//region Get Inner Island Walls
	{
		// get floor profile without door extensions
		PlaneProfile ppFlooringNet = bdCubature.getSlice(Plane(ptBaseRoom + _ZW * dFloorStructure, _ZW));
		PlaneProfile ppIsland(csFloor);
		for (int i = 0; i < elInteriors.length(); i++)
		{
			ElementWallSF e = elInteriors[i];
			int n = elAll.find(e);
			PlaneProfile ppOutline;
			if (n >- 1)		ppOutline = ppOutlines[n]; //plOutline.createConvexHull(Plane(e.ptOrg(), vecY), .getGripVertexPoints());
			else			ppOutline = PlaneProfile(e.plOutlineWall());
			
			PlaneProfile pp = ppOutline;
			pp.shrink(dEps);
			pp.intersectWith(ppBoundingPlanCubature);//ppFlooringNet);
			if (pp.area() > pow(dEps, 2))
			{
				ppIsland.unionWith(ppOutline);
				ppFlooring.subtractProfile(ppOutline);
			}
		}
		
		for (int i = 0; i < plFloorSubtractions.length(); i++)
		{
			ppFlooring.joinRing(plFloorSubtractions[i], _kSubtract);
			
		}//next i
		
		
		//if (bDebug)	{Vector3d vecs[0];DrawPlaneProfileInDispRep(ppIsland, 2, 30,true, sDispReps, vecs, vecs);}
		
		
		PLine rings[] = ppIsland.allRings(true, false);
		for (int r = 0; r < rings.length(); r++)
		{
			PLine ring = rings[r]; ring.vis(6);
			ring.transformBy(_ZW * dFloorStructure);
			
			// Loop segments
			Point3d pts[] = ring.vertexPoints(false);
			for (int p = 0; p < pts.length() - 1; p++)
			{
				Point3d ptB = pts[p + 1];
				Point3d ptA = pts[p];
				
				PLine pl(ptA, ptB); pl.transformBy(_ZW * U(200));pl.vis(p);
				
				// Test against each wall
				for (int i = 0; i < elInteriors.length(); i++)
				{
					PlaneProfile ppc = 	getCommonWallShape(ptA, ptB, elInteriors[i], bdCubature);	//#func
					if (ppc.area() > pow(dEps, 2))
					{
						Map m;
						m.setEntity("element", elInteriors[i]);
						m.setInt("wallType", 3); //0 = NA, 1 = cubature, 2 = front wall, 3 = island
						m.setPlaneProfile("ppGros", ppc);
						m.setPlaneProfile("ppNet", ppc);
						mapWalls.append(m);
						
						ppNetIslandWalls.append(ppc);
						
						//TODO
						
						
						if (bShowIslandWall)drawPlaneProfile(ppc, 0, (p + 1), 90); //#func
					}
				}//next i
			}//next p
		}//next r
		
	}
	//endregion
	
	//END Part #5 //endregion
	
	
	
	//region Part #6
	//region Hardware
	
	// collect existing hardware
	HardWrComp hwcs[] = _ThisInst.hardWrComps();
	
	// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
	for (int i = hwcs.length() - 1; i >= 0; i--)
		if (hwcs[i].repType() == _kRTTsl)
			hwcs.removeAt(i);
		
		String 	sHWGroupName;
		{
			Group groups[] = _ThisInst.groups();
			if (groups.length() > 0)	sHWGroupName = groups[0].name();
		}
	
	
	//endregion
	
	
	
	//region Evaluate Floor area
	
	
	mapAdd.setDouble(kFlooringNetArea, ppFlooring.area(), _kArea);
	//drawPlaneProfile(ppFlooring, 0, _ThisInst.color(), 70); //#func
	//endregion
	
	//region Evaluate Ceiling Areas
	double dCeilingArea;
	{
		String sDispCeilings[] ={ sDispRepCertification};
		Vector3d hideDirections[] ={ _XW ,- _XW, _YW ,- _YW};
		Vector3d viewDirections[0];
		for (int i = 0; i < mapCeilings.length(); i++)
		{
			Map m = mapCeilings[i];
			Entity e = m.getEntity("erp");
			PlaneProfile pp = m.getPlaneProfile("pp");
			CoordSys cs = pp.coordSys();
			Plane pn(cs.ptOrg(), cs.vecZ());
			for (int j = 0; j < plCeilingSubtractions.length(); j++)
			{
				PLine pl = plCeilingSubtractions[j];
				pl.projectPointsToPlane(pn, _ZW);
				pp.joinRing(pl, _kSubtract);
			}
			
			dCeilingArea += pp.area();
			DrawPlaneProfileInDispRep(pp, 6, 95, true, sDispCeilings, hideDirections, viewDirections);
		}//next i
	}
	
	mapAdd.setDouble(kCeilingNetArea, dCeilingArea, _kArea);
	//endregion
	
	//region Evaluate Opening Reveals
	{
		String sDispReveals[] ={ sDispRepCertification};
		
		for (int i = 0; i < mapOpenings.length(); i++)
		{
			Map m = mapOpenings[i];
			
			Entity ent;
			ent = m.getEntity("Opening");
			OpeningSF o = (OpeningSF)ent;
			ent = m.getEntity("Element");
			ElementWallSF e = (ElementWallSF)ent;
			PlaneProfile pp = m.getPlaneProfile("shape");
			int bIgnore = m.getInt("ignoreArea");
			int bStretchToBottom = m.getInt("stretchToBottom");
			double dZ = m.getDouble("dZ");
			Vector3d vecZ = m.getVector3d("vecZ");
			Body bd = m.getBody("body");
			
			PLine rings[] = pp.allRings(true, false);
			if (rings.length() < 1) { continue; }//| | bIgnore
			
			PLine plShape = rings.first();
			plShape.transformBy(vecZ * dZ); //move to face with room
			plShape.reconstructArcs(dEps, 70);
			Point3d pts[] = plShape.vertexPoints(false);
			
			double revealArea, revealLength;
			for (int p = 0; p < pts.length() - 1; p++)
			{
				Point3d pt1 = pts[p];
				Point3d pt2 = pts[p + 1];
				Point3d ptm = (pt1 + pt2) * .5;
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
					if (d == plShape.length())d = 0;
					d += dEps;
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
					mx.setDouble(kRevealLength, length, _kLength);
					mx.setDouble(kRevealArea, area, _kArea);
					String text = _ThisInst.formatObject("@(" + kRevealArea + ":CU;m:RL2)m²", mx);
					
					if ( ! isArc)
					{
						Vector3d hideDirections[0], viewDirections[0];
						PlaneProfile pp = bd.extractContactFaceInPlane(Plane(ptmx, vecYS), dEps);
						if (pp.coordSys().vecZ().isParallelTo(_ZW))
						{
							// in plan view don't draw profiles parallel to XY
							hideDirections.append(_ZW);
							DrawPlaneProfileInDispRep(pp, ncNet, 90, false, sDispReveals, hideDirections, viewDirections);
						}
						else
							DrawPlaneProfileInDispRep(pp, ncNet, 95, false, sDispReveals, hideDirections, viewDirections);
					}
					//dpModel.draw(pl);
					
					Vector3d vecXT = vecXS;
					Vector3d vecYT = vecYS;
					double dYFlag = 1.2;
					if ((vecXT + vecYT).dotProduct(vecRead) < 0)
					{
						vecXT *= -1;
						vecYT *= -1;
						dYFlag *= -1;
					}
					
					Display dp = dpModel2;
					dp.color(ncNet);
					dp.draw(text, ptmx, vecXT, vecYT, 0, dYFlag, _kDevice);
					
				}
				
				plOpeningReveals.append(pl);
				revealLength += pl.length();
				revealArea += revealLength * dZ;
				//vecYS.vis(ptmx, 4); 
			}//next p
			
			
			
			
			
			
			
			// draw reveal area in plan view
			{
				Point3d pt = pp.ptMid();
				pt.vis(51);
				Map mx; mx.setDouble(kRevealArea, revealArea, _kArea);
				String text = _ThisInst.formatObject("@(" + kRevealArea + ":CU;m:RL2)m²", mx);
				DrawTextPlanView(text, pt, dpPlan2, e.vecX(), ncNet);
			}
			
			
			
			
			
			m.setDouble(kRevealLength, revealLength, _kLength);
			m.setDouble(kRevealArea, revealArea, _kArea);
			mapOpenings[i] = m;
			
			//region Update wall net area
			for (int j = 0; j < mapWalls.length(); j++)
			{
				Map mapW = mapWalls[j];
				ent = mapW.getEntity("element");
				if (ent != e) { continue; }
				
				PlaneProfile ppc = mapW.getPlaneProfile("ppNet");
				Vector3d vecZW = ppc.coordSys().vecZ();
				if ( ! bIgnore && vecZW.isParallelTo(e.vecZ()))
				{
					ppc.subtractProfile(pp);
					mapW.setPlaneProfile("ppNet", ppc);
					mapWalls[j] = mapW;
					//drawPlaneProfile(ppc, 0, 1, 20); //#func 
				}
			}//next j
			//endregion
			
		}//next i
	}
	
	
	//endregion
	
	//region Skirting
	double dSkirtingHeight = U(80);
	double dSkirtingLength;
	{
		Vector3d hideDirections[] ={ _XW ,- _XW, _YW ,- _YW};
		Vector3d viewDirections[0];
		String sDispSkirts[] ={ sDispRepCertification};
		for (int i = 0; i < mapWalls.length(); i++)
		{
			Map mapW = mapWalls[i];
			PlaneProfile ppc = mapW.getPlaneProfile("ppNet");
			
			Vector3d vecXS = ppc.coordSys().vecX();
			
			LineSeg seg = ppc.extentInDir(vecXS);
			PlaneProfile ppx;
			ppx.createRectangle(seg, vecXS, ppc.coordSys().vecY());
			ppx.transformBy(_ZW * (_ZW.dotProduct(ptBase - seg.ptMid()) - .5 * ppc.dY() + dFloorStructure + dSkirtingHeight) );
			
			ppx.intersectWith(ppc);		///ppx.vis(1);
			DrawPlaneProfileInDispRep(ppx, ncSkirting, 90, false, sDispSkirts, hideDirections, viewDirections);
			
			Point3d ptm = ppx.ptMid();
			LineSeg segs[] = ppx.splitSegments(LineSeg(ptm - vecXS * U(10e4), ptm + vecXS * U(10e4)), true);
			
			
			for (int j = 0; j < segs.length(); j++)
			{
				//segs[j].vis(2); 
				dSkirtingLength += segs[j].length();
			}//next j
			
		}//next j
		
		if (dSkirtingLength > 0)
		{
			// add componnent
			{
				HardWrComp hwc(T("|Skirting|"), 1); //the articleNumber and the quantity is mandatory
				
				//			hwc.setManufacturer(sHWManufacturer);			hwc.setModel(sHWModel);
				//			hwc.setName(sHWName);
				//			hwc.setDescription(sHWDescription);				hwc.setMaterial(sHWMaterial);			hwc.setNotes(sHWNotes);
				//
				hwc.setGroup(sHWGroupName);
				//			hwc.setLinkedEntity(entHW);
				hwc.setCategory(T("|Room|"));
				hwc.setRepType(_kRTTsl); //the repType is used to distinguish between predefined and custom components
				
				hwc.setDScaleX(dSkirtingLength);
				hwc.setDScaleY(dSkirtingHeight);
				//			hwc.setDScaleZ(dHWHeight);
				
				// apppend component to the list of components
				hwcs.append(hwc);
			}
			mapAdd.setDouble(kSkirtingLength, dSkirtingLength, _kLength);
		}
	}
	
	
	
	
	//endregion
	
	//END Part #6 //endregion
	
	//region EDGES Part #7
	
	//region Collect edges
	Map mapSegments, mapEdges;
	
	// collect from net wall profiles
	for (int i = 0; i < mapWalls.length(); i++)
	{
		Map mapW = mapWalls[i];
		PlaneProfile pp = mapW.getPlaneProfile("ppNet");
		
		//pp.coordSys().vecZ().vis(pp.ptMid(), 150);		
		AppendEdgeSegments(mapSegments, pp, 1, 0);//type, ringmode
		
	}
	for (int i = 0; i < mapCeilings.length(); i++)
	{
		Map m = mapCeilings[i];
		PlaneProfile pp = m.getPlaneProfile("pp");
		AppendEdgeSegments(mapSegments, pp, 2, 0);//type, ringmode
	}
	
	if (0 && bDebug)
	{
		for (int i = 0; i < mapSegments.length(); i++)
		{
			Map m = mapSegments.getMap(i);
			PLine plEdge = m.getPLine("plEdge");
			plEdge.vis(m.getInt("type"));
			m.getVector3d("vecZ").vis(plEdge.ptMid(), 150);
		}//next i
	}
	
	mapEdges = GetConnectingEdges(mapSegments);
	for (int i = 0; i < mapEdges.length(); i++)
	{
		Map m = mapEdges.getMap(i);
		double angle = m.getDouble("angle");
		int bIsConcave = m.getInt("isConcave");
		PLine plCommon = m.getPLine("plCommon");
		Point3d pts[] = plCommon.vertexPoints(true);
		Body bd(pts[0], pts[1], U(10));
		//bd.intersectWith(bdCubature);
		
		String text;
		if (abs(angle) - 90 < dEps)
			text = _ThisInst.formatObject("@(Length:RL0)", m);
		else
			text = _ThisInst.formatObject("@(Length:RL0)-@(Angle)°", m);
		
		Display dp = dpModel2;
		dp.color(nColor2);
		dp.draw(text, plCommon.ptMid(), m.getVector3d("vecX"), m.getVector3d("vecZ"), 0, 0, _kDevice);
		dp.draw(bd);			//bd.vis(4);
		
		String article = bIsConcave ? T("|Inner Edge|") : T("|Outer Edge|");
		String sHWName = _ThisInst.formatObject("@(Name:D;Room)", mapAdd);
		
		
		
		// add componnent
		{
			HardWrComp hwc(article, 1); //the articleNumber and the quantity is mandatory
			
			//			hwc.setManufacturer(sHWManufacturer);			hwc.setModel(sHWModel);
			hwc.setName(sHWName);
			//			hwc.setDescription(sHWDescription);				hwc.setMaterial(sHWMaterial);			hwc.setNotes(sHWNotes);
			//
			hwc.setGroup(sHWGroupName);
			//			hwc.setLinkedEntity(entHW);
			hwc.setCategory(T("|Room|"));
			hwc.setRepType(_kRTTsl); //the repType is used to distinguish between predefined and custom components
			
			hwc.setDScaleX(m.getDouble("Length"));
			//			hwc.setDScaleY(dHWWidth);
			//			hwc.setDScaleZ(dHWHeight);
			
			// apppend component to the list of components
			hwcs.append(hwc);
		}
		
		
		
	}//next i
	
	
	
	
	//endregion
	
	
	
	
	
	
	
	//END EDGES Part #7 //endregion
	
	//region Export and Display
	
	
	
	// make sure the hardware is updated
	if (_bOnDbCreated)	setExecutionLoops(2);
	_ThisInst.setHardWrComps(hwcs);
	
	
	
	
	
	
	
	
	
	
	
	
	// main dispRep
	

	
	

	
//region Draw Net/Gros area tags in plan and model view
	double dWallNetArea, dWallBrutArea;
	{ 
		Display dpm(), dpp();
		dpm = bHasMultiDispRep?dpModel2:dpModel;
		dpp = bHasMultiDispRep?dpPlan2:dpPlan;
		for (int i = 0; i < mapWalls.length(); i++)
		{
			Map m = mapWalls[i];
			m.setDouble("BaseHeight", ptBase.Z());
			DrawWallArea(m, dpp, dpModel2, ncGros, ncNet, dTextHeight1,ppCubature);
			
			dWallNetArea+=m.getPlaneProfile("ppNet").area();
			dWallBrutArea+=m.getPlaneProfile("ppGros").area();
	
		}
		mapAdd.setDouble(kWallNetArea, dWallNetArea, _kArea);
		mapAdd.setDouble(kWallBrutArea, dWallBrutArea, _kArea);
	}	
//endregion 	

	String sText1 = _ThisInst.formatObject(sFormat1, mapAdd);

	if (bTagGripMoved)
	{
		Vector3d hideDirections[0],viewDirections[0];	
		DrawPlaneProfileInDispRep(ppStorey, 40, 80,true, sDispReps, hideDirections, viewDirections);
		//drawTextInDispRep(sText1,_Grip[nGripTag].ptLoc(),_XW,_YW, 0,0,40,sDispReps);
		dpPlan.color(40);
		dpPlan.draw(sText1, ptTag, _XW, _YW, 0, 0);
		
		dpPlan2.color(40);
		dpPlan2.draw(sText1, ptTag, _XW, _YW, 0, 0);

		setExecutionLoops(2);
		return;
	}
	
	
	if (nGripTag>-1)
	{ 
		dpPlan.draw(sText1 , ptTag, _XW, _YW, 0, 0);
		dpModel.draw(sText1 , ptTag, _XW, _YW, 0, 0);
	
		if (nTransparency1>0 && nTransparency1<100)
		{
			dpPlan.draw(ppFlooring, _kDrawFilled, nTransparency1);
			dpModel.draw(bdCubatureGros);
		}
		if (bHasMultiDispRep)
		{ 
			dpPlan2.color(nColor2);
			dpModel2.color(nColor2);
			String sText2 = _ThisInst.formatObject(sFormat2, mapAdd);
			dpPlan2.draw(sText2 , ptTag, _XW, _YW, 0, 0);
			dpModel2.draw(sText2 , ptTag, _XW, _YW, 0, 0);
			
			if (nTransparency2>0 && nTransparency2<100)
			{
				//dpPlan2.color(ncFlooring);
				dpPlan2.draw(ppFlooring, _kDrawFilled, nTransparency2);
				dpModel2.color(ncCubature);
				dpModel2.draw(bdCubatureGros);
			}
		}			
	}
	
	
	//ppPlanCubature.vis(2);
	PlaneProfile ppWallOverride = ppPlanCubature;
	for (int i=0;i<ppOutlines.length();i++) 
		ppWallOverride.subtractProfile(ppOutlines[i]); 
	
	//drawPlaneProfile(ppWallOverride, 0, 4, 40);

	Map mapX;
	mapX.setPlaneProfile("WallOverride", ppWallOverride);
	mapX.setPlaneProfile("Flooring", ppFlooring);
	mapX.setString("CubatureTag", sCubatureTag);
	mapX.setPlaneProfile("CustomCubature", ppPlanCubature);
	
	_Map.setString("CubatureTag", sCubatureTag);
	_Map.setPlaneProfile("CustomCubature", ppPlanCubature);
	_Map.setPlaneProfile("ppWallOverride", ppWallOverride);
	
	{ 
		Map map;
		for (int i=0;i<mapWalls.length();i++) 
			map.appendMap("Wall", mapWalls[i]); 
		_Map.setMap("Wall[]", map);	
		mapX.setMap("Wall[]", map);
	}
	
	_ThisInst.setSubMapX("RoomData", mapX);
	
	
	
	
//endregion 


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
		sProps.append(sDispRepModel);
		sProps.append(sDimStyle1);
		
		sProps.append(sFormat2);
		sProps.append(sDispRepCertification);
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
				sDispRepModel = tslDialog.propString(2);
				sDimStyle1 = tslDialog.propString(3);
				
				sFormat2 = tslDialog.propString(4);
				sDispRepCertification = tslDialog.propString(5);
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
				
				mapSetting.setString(kDispRep+"1", sDispRepModel);
				mapSetting.setString(kDispRep+"2", sDispRepCertification);
				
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
		pushCommandOnCommandStack("_RegenAll");		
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


//region Trigger AddWall
	String sTriggerAddWall = T("|Add Walls|");
	addRecalcTrigger(_kContextRoot, sTriggerAddWall );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddWall)
	{
//	
//		for (int i=0;i<elAll.length();i++) 
//		{ 
//			Group gr = elAll[i].elementGroup(); 
//			gr.turnGroupVisibilityOn(false);			 
//		}//next i

	
	// prompt for entities
		Entity ents[0];
		PrEntity ssE(T("|Select additional walls|"), ElementWallSF());
		if (ssE.go())
			ents.append(ssE.set());
		
		ElementWallSF elements[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			ElementWallSF el = (ElementWallSF)ents[i]; 
			if (el.bIsValid() && _Element.find(el)<0)
				_Element.append(el);
		}//next i

		setExecutionLoops(2);
		return;
	}//endregion	

//region Split Room
	String sTriggerSplitRoom = T("|Split Room|");
	addRecalcTrigger(_kContextRoot, sTriggerSplitRoom );
	if ((_bOnRecalc && _kExecuteKey==sTriggerSplitRoom) )//|| bDebug)
	{	

	// prompt for point input
		Point3d ptsSplit[0];

	//region Show Jig
		String prompt = TN("|Select first split point|") + T(", |<Enter> to select a polyline|");
		PrPoint ssP(prompt);
	    Map mapArgs=mapX;
	    mapArgs.setPlaneProfile("ppCubature", ppCubature);
	    mapArgs.setBody("cubature", bdCubature);
	    
	    int nGoJig = -1;
	    while (ptsSplit.length()<2 && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigSplitRoom, mapArgs); 
	        if (nGoJig == _kOk)
	        {
	            Point3d ptPick = ssP.value(); //retrieve the selected point
	            ptPick.setZ(ptBase.Z());
	            ptsSplit.append(ptPick); //append the selected points to the list of grippoints _PtG
	            if (ptsSplit.length()==2)
	            { 
	            	break;
	            }
	            
	            mapArgs.setPoint3d("pt1", ptPick);
	           	prompt = TN("|Select second point on split plane|") + T(", |<Enter> to select a polyline|"); 
	            ssP = PrPoint (prompt, ptPick);
	        }
	        else if (nGoJig == _kCancel)
	        { 
	            return; 
	        }
	    }
	    
	    if (ptsSplit.length()>1)
	    { 
	    	Point3d pt1 = ptsSplit.first();
	    	Point3d pt2= ptsSplit.last();
	    	Vector3d vecDir = pt2 - pt1;
			vecDir.normalize();	
			Vector3d vecD = vecDir * U(10e5);
			Vector3d vecPerp = vecDir.crossProduct(-_ZW);
			
			LineSeg seg(pt1 - vecD, pt2 + vecD + vecPerp * U(10e5));	 
			PLine plDef;
			plDef.createRectangle(seg, vecDir, vecPerp);
			eplDef.dbCreate(plDef);
	    }
	    

	    
	    
	    
	    
	    
	//End Show Jig//endregion 

		PlaneProfile ppRefCubature = eplDef.bIsValid() ? ppPlanCubature : ppCubature;	
		
		if (!bDebug && ptsSplit.length()<2)// On Trigger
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

		if (numCloned>0 || ptsSplit.length()>1)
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
		PlaneProfile ppMerge = ppPlanCubature;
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
//	PlaneProfile ppWallOverride = ppPlanCubature;
//	for (int i=0;i<ppOutlines.length();i++) 
//		ppWallOverride.subtractProfile(ppOutlines[i]); 

	
	if (ppWallOverride.area()>pow(dEps,2))
		addRecalcTrigger(_kContextRoot, sTriggerAddWallOverride );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddWallOverride)
	{
		
	//region Select the relevant ring
		PLine rings[] = ppWallOverride.allRings(true, true);
		Point3d pts[0];
		
		double dStart, dEnd;
		
		String prompt = T("|Select start point of override [Start/End] height|") ;
		PrPoint ssP(prompt); // second argument will set _PtBase in map
	    Map mapArgs;
	    mapArgs.appendPlaneProfile("pp", ppWallOverride);
		PLine plRef;
	    int nGoJig = -1;
	    while (nGoJig != _kNone && rings.length()>0 )//nGoJig != _kOk && && pts.length()<2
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

				    ssP=PrPoint(overidePrompt(dStart, dEnd));
	            }

				ptPick = plRef.closestPointTo(ptPick);
	            pts.append(ptPick); //append the selected points to the list of grippoints _PtG
	            mapArgs.setPoint3dArray("pts", pts);
	        }
	        else if (nGoJig == _kKeyWord)
	        { 
	        	int key = ssP.keywordIndex();
	            if (key == 0)
	            { 
	            	dStart = getDouble(T("|Enter start height, 0 = from lower edge| (") +dStart +")");
	            	mapArgs.setDouble("Start", dStart);
	            }
	            else if (key == 1)
	            { 
	            	dEnd = getDouble(T("|Enter end height, 0 = to upper edge| (") + dEnd + ")");
	            	mapArgs.setDouble("End", dEnd);
	            }
			    ssP=PrPoint(overidePrompt(dStart, dEnd));	            
	        }
	        else if (nGoJig == _kCancel)
	        { 
	            return; 
	        }
	    }			
	
	
		PLine plPath = getPartialPLine(plRef, pts);
		reportNotice("\npath returns " +pts.length() + " " +plPath.length());
		if (pts.length()==2)//plPath.length()>U(5))
		{ 
			Point3d pts[] ={ plPath.ptStart(), plPath.ptEnd()};
		// create TSL
			TslInst tslNew;				Vector3d vecXTsl= _XW;			Vector3d vecYTsl= _YW;
			GenBeam gbsTsl[] = {};		Entity entsTsl[] = {_ThisInst};	Point3d ptsTsl[] = {plRef.ptStart()};
			int nProps[]={};			
			double dProps[]={dStart, dEnd, dFloorStructure};
			String sProps[]={};
			Map mapTsl;	
			mapTsl.setInt("mode", 3);
			mapTsl.setPoint3dArray("pts", pts);
			tslNew.dbCreate(scriptName() , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);				
		}

	//endregion 	

		
		setExecutionLoops(2);
		return;
	}//endregion	

	//region Function ShowSubtractionDialog
	// returns the selected option, -1 if canceled, shows an option dialog to add or to remove subtraction polylines and returns the selected index
	int ShowSubtractionDialog(int bAdd)
	{ 
		int out=2;
		
		Map mapItems;
		String options[] = { T("|Flooring|"),T("|Ceiling|"),T("|Flooring|")+ "+" +T("|Ceiling|")};
		
		for (int i=0;i<options.length();i++) 
		{ 
			Map m;
			m.setString("Text",options[i]);//__"Text" key defines display text for Map entries
			m.setInt("IsSelected", out==i);//__"Selected" key defines whether Map entries are initially selected. 0 = not selected, 1 = selected			
			mapItems.appendMap("map", m);	 
		}//next i


		Map mapIn;
		mapIn.setMap("Items[]", mapItems);//__add items for list
		
		String prompt = bAdd ? T("|Select how polylines should modify this room.|"): T("|Select which polylines should be removed.|");
		mapIn.setString("Prompt", prompt);//__prompt is displayed above list
		mapIn.setString("Title", T("|Subtraction Polyline|"));
		mapIn.setString("Alignment", "Left");
	
		Map mapOut = callDotNetFunction2(sDialogLibrary, sClass, optionsMethod, mapIn);	
				

		if (!mapOut.hasInt("SelectedIndex"))
			out = -1;
		else
			out = mapOut.getInt("SelectedIndex");
//reportNotice("\nMap: "+mapOut + "...cancelled " + mapOut.getInt("WasCancelled") + " out " + out);			
		return out;
	}//endregion



//region Trigger AddSubtractionArea
	String sTriggerAddSubtractionArea = T("|Add Subtraction Area|");
	addRecalcTrigger(_kContextRoot, sTriggerAddSubtractionArea );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddSubtractionArea)
	{
	
	// prompt for polylines
		Entity ents[0];
		PrEntity ssEpl(T("|Select closed subtraction polylines|"), EntPLine());
	  	if (ssEpl.go())
			ents.append(ssEpl.set());
		EntPLine epls[]= GetClosedEntPLines(ents);		

	// requires at least one polyline in sset
		if (epls.length()<1)
		{ 
			setExecutionLoops(2);
			return;			
		}

		int nSelectedIndex = ShowSubtractionDialog(true);// true = add: false = remove

		if (nSelectedIndex<0)
		{ 
			setExecutionLoops(2);
			return;			
		}
		
		if (nSelectedIndex!=0)	eplCeilingSubtractions.append(epls);
		if (nSelectedIndex!=1)	eplFloorSubtractions.append(epls);
			
		if (nSelectedIndex != 0)_Map.setEntityArray(eplCeilingSubtractions, false, kCeilingSubtraction + "[]", "", kCeilingSubtraction);
		if (nSelectedIndex != 1)_Map.setEntityArray(eplFloorSubtractions, false, kFloorSubtraction+ "[]", "", kFloorSubtraction);
		
		
		setExecutionLoops(2);
		return;
	}//endregion
	
//region Trigger AddSubtractionArea
	String sTriggerRemoveSubtractionArea = T("|Remove Subtraction Area|");
	if(eplCeilingSubtractions.length()>0 || eplFloorSubtractions.length()>0)
		addRecalcTrigger(_kContextRoot, sTriggerRemoveSubtractionArea );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveSubtractionArea)
	{
	
	// prompt for polylines
		Entity ents[0];
		PrEntity ssEpl(T("|Select polylines|"), EntPLine());
	  	if (ssEpl.go())
			ents.append(ssEpl.set());
		EntPLine epls[]= GetClosedEntPLines(ents);		

	// requires at least one polyline in sset
		if (epls.length()<1)
		{ 
			setExecutionLoops(2);
			return;			
		}

		int nSelectedIndex = ShowSubtractionDialog(false);// true = add: false = remove

		for (int i=0;i<epls.length();i++) 
		{ 
			EntPLine epl = epls[i];
			int n1 = eplCeilingSubtractions.find(epl);
			int n2 = eplFloorSubtractions.find(epl);
			int n3 = _Entity.find(epl);
			
			if((nSelectedIndex==1 || nSelectedIndex==2)	&& n1>-1)
				eplCeilingSubtractions.removeAt(n1);
			if((nSelectedIndex==0 || nSelectedIndex==2)	&& n2>-1)
				eplFloorSubtractions.removeAt(n2);				
			if(n3>-1)
				_Entity.removeAt(n3); 
		}//next i

		// update ceiling entity array
		if(eplCeilingSubtractions.length()>0)
			_Map.setEntityArray(eplCeilingSubtractions, false, kCeilingSubtraction + "[]", "", kCeilingSubtraction);
		else 
			_Map.removeAt(kCeilingSubtraction + "[]", true);
			
		// update flooring entity array	
		if(eplFloorSubtractions.length()>0)
			_Map.setEntityArray(eplFloorSubtractions, false, kFloorSubtraction + "[]", "", kFloorSubtraction);
		else 
			_Map.removeAt(kFloorSubtraction + "[]", true);			

		setExecutionLoops(2);
		return;
	}//endregion


//Trigger //endregion	

}
//Mode 0 //endregion 

//region Mode 3 Override Wall Area #WA
if (nMode == 3)
{
	dpPlan2.trueColor(orange);
	dpModel2.trueColor(orange);
	
//region Get parent room	
	TslInst parent;
	for (int i=0;i<_Entity.length();i++) 
	{ 
		TslInst t = (TslInst)_Entity[i]; 
		if (t.bIsValid() && (t.scriptName() == scriptName() || (bDebug && t.scriptName()=="RoomDefinition")) && !parent.bIsValid())
		{ 
			parent = t;
		} 
	}//next i
	if (!parent.bIsValid())
	{ 
		reportMessage("\n"+ scriptName() + T("|Could not find parent room| ")+T("|Tool will be deleted.|"));
		eraseInstance();
		return;
	}
	
	Point3d ptOrg = parent.ptOrg();
	_Pt0 = ptOrg;
	Map mapX = parent.subMapX("RoomData");
	Map mapWalls = mapX.getMap("Wall[]");
	PlaneProfile ppFlooring= mapX.getPlaneProfile("Flooring");
	PlaneProfile ppWallOverride = mapX.getPlaneProfile("WallOverride");
//endregion 


//region Get partial pline definition
	addRecalcTrigger(_kGripPointDrag, "_Grip");
	Point3d pts[0];
	if (_Grip.length()<2)
	{ 
		pts= _Map.getPoint3dArray("pts");
		if (pts.length()<2)
			pts = _Map.getPLine("plPath").vertexPoints(true);
			
	// create grips
		for (int i=0;i<pts.length();i++) 
		{ 
			Grip grip;
			grip.setPtLoc(pts[i]);
			grip.setVecX(_XW);
			grip.setVecY(_YW);
			grip.addHideDirection(_XW);
			grip.addHideDirection(-_XW);
			grip.addHideDirection(_YW);
			grip.addHideDirection(-_YW);
			grip.setColor(4);
			grip.setShapeType(_kGSTAcad);
			grip.setName("Vertex" + i);
			_Grip.append(grip);
		}//next i	
	}
	else
	{ 		
		_ThisInst.setAllowGripAtPt0(true);
		for (int i=0;i<_Grip.length();i++)
		{ 
			Grip grip = _Grip[i];
			String name = grip.name();
			if (name.find("vertex",0,false)>-1)
			{
				pts.append(_Grip[i].ptLoc()); 
			}
				
				
				
		}
	}
	
	

	if (pts.length()<2)
	{ 
		reportNotice("\nno points");
		return;
	}

	PLine plRef = getClosestPLine(ppWallOverride, pts.first(), 0);// get pline closest to any ring
	PLine plPath = getPartialPLine(plRef, pts);// resolve path against current profile

	Point3d ptBase = ptOrg + _ZW * dBaseHeight;
	Plane pnBase(ptBase, _ZW);
	plPath.projectPointsToPlane(pnBase, _ZW);
	//plPath.vis(3);

	
	//Snap Grips to partial path
	for (int i=0;i<_Grip.length();i++)  
		_Grip[i].setPtLoc(plPath.closestPointTo(_Grip[i].ptLoc())); 
	
	
	
//endregion 


//region Draw override profiles per segment
	Point3d ptsX[] = plPath.vertexPoints(!plPath.isClosed());
	PlaneProfile pps[0];
	for (int i=0;i<ptsX.length()-1;i++) 
	{ 
		Point3d pt1 = ptsX[i];
		Point3d pt2 = ptsX[i+1];
		Vector3d vecXS = pt2 - pt1; vecXS.normalize();
		Vector3d vecYS = _ZW;
		Vector3d vecZS = vecXS.crossProduct(vecYS);
		
		pt2 += _ZW *(dMaxHeight<=0?U(10e6):dMaxHeight-dBaseHeight);
		
		PlaneProfile pp;
		pp.createRectangle(LineSeg(pt1, pt2), vecXS, vecYS );
		
		CoordSys cs1 = pp.coordSys();
		Vector3d vecZ1 = cs1.vecZ();
		for (int j=0;j<mapWalls.length();j++) 
		{ 
			Map mapWall= mapWalls.getMap(j); 
			
			PlaneProfile ppGros = mapWall.getPlaneProfile("ppGros");
			PlaneProfile ppNet = mapWall.getPlaneProfile("ppNet");
			CoordSys cs2 = ppGros.coordSys();
			
			if (!vecZ1.isParallelTo(cs2.vecZ())){ continue;}
			if (abs(vecZ1.dotProduct(cs1.ptOrg()-cs2.ptOrg()))>dEps){ continue;}
			if (!ppGros.intersectWith(pp)){ continue;}
			
			//ppGros.vis(4);
			ppNet.intersectWith(pp);		ppNet.vis(6);
			dpModel2.draw(ppNet, _kDrawFilled, 60);
		}//next j
				
		//pp.vis(i);	 
	}//next i
	
	
	
	
//endregion 

//region Draw planview overide
	PLine plPlan = plPath;
	
	{ 
		double width = U(20);
//		if (plPlan.coordSys().vecZ().dotProduct(_ZW) < 0)
//		{
//			plPlan.flipNormal();
//		}
		// make sure normal of tangent is pointing towards inside of the room -> offsetting the pline
		Point3d pt = plPlan.ptMid();
		Vector3d vecXS = plPlan.getTangentAtPoint(pt);
		Vector3d vecYS = vecXS.crossProduct(-_ZW);
		pt += vecYS * dEps;	
		if (ppWallOverride.pointInProfile(pt)==_kPointOutsideProfile)
		{
		//	width *= -1;
//			plPlan.reverse();
			vecYS *= -1;
		}
		vecXS.vis(pt,1);
		vecYS.vis(pt,3);
		
		PLine pl2 = plPlan;	
		pl2.reverse();
		if (plPlan.vertexPoints(true).length()==2)
			pl2.transformBy(-vecYS * width);
		else
		{
			pl2.offset(width, false);	//pl2.vis(2);
			if (ppWallOverride.pointInProfile(pl2.ptMid())==_kPointInProfile)
			{
				pl2.offset(-2*width, false);pl2.vis(3);	
			}
		}
	
		plPlan.append(pl2);
		plPlan.close();			//plPlan.vis(2);
	}

		
	
	PlaneProfile ppPlan(CoordSys(ptBase, _XW,_YW,_ZW));
	ppPlan.joinRing(plPlan, _kAdd);
	dpPlan2.draw(ppPlan, _kDrawFilled,30);
//endregion 



	if (bDebug)
	{ 
		dpModel2.draw(scriptName() + parent.handle(), _Pt0, _XW, _YW, 1, 0);		
	}

	
	
	return;
}
//END Mode 3 Override Wall Area //endregion 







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
        <int nm="BreakPoint" vl="1837" />
        <int nm="BreakPoint" vl="1605" />
        <int nm="BreakPoint" vl="1837" />
        <int nm="BreakPoint" vl="1605" />
        <int nm="BreakPoint" vl="1882" />
        <int nm="BreakPoint" vl="4270" />
        <int nm="BreakPoint" vl="4305" />
        <int nm="BreakPoint" vl="4279" />
        <int nm="BreakPoint" vl="1700" />
        <int nm="BreakPoint" vl="3681" />
        <int nm="BreakPoint" vl="1648" />
        <int nm="BreakPoint" vl="2212" />
        <int nm="BreakPoint" vl="2097" />
        <int nm="BreakPoint" vl="2200" />
        <int nm="BreakPoint" vl="2181" />
        <int nm="BreakPoint" vl="3377" />
        <int nm="BreakPoint" vl="1237" />
        <int nm="BreakPoint" vl="3407" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22347 new commands to modify areas, display improved, reveal areas improved" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="7/11/2024 11:33:11 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22347 new commands to add walls and to split the room. new warning invalid rooms, various minor improvments" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="7/1/2024 4:55:49 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19630 bugfix slabs below room" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="7/28/2023 10:35:56 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19630 edges added, hardware output added for edges" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="7/27/2023 1:41:15 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19630 wall overrides, skirting, ceiling added" />
      <int nm="MajorVersion" vl="0" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="7/26/2023 5:51:21 PM" />
    </lst>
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