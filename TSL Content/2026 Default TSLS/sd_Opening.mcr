#Version 8
#BeginDescription
#Versions
Version 1.7 09.09.2021 HSB-13112 collects map based dimrequests if stereotype definitions match , Author Thorsten Huck

version value="1.6" date="29may2019" author="thorsten.huck@hsbcad.com"
property dialog reviewed, debug enhanced
new stereotype and functionality for arcs and circles added 

Consumes openings of sheets, panels or wall elements and creates horizontal and vertical dimension requests
This tsl is only executed by the shopdraw engine and not to be inserted in model space

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords Shopdrawing;Multipage;Opening;Window;door;Dimension
#BeginContents
/// <summary>
/// Consumes openings of sheets, panels or wall elements and creates horizontal and vertical dimension requests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_PanelEnt or Hsb_SheetEnt
/// Category: kRCElement, Type:
/// </insert>

/// History
// #Versions
// 1.7 09.09.2021 HSB-13112 collects map based dimrequests if stereotype definitions match , Author Thorsten Huck
///<version value="1.6" date="29may2019" author="thorsten.huck@hsbcad.com"> property dialog reviewed, debug enhanced </version>
///<version value="1.5" date="11dec17" author="thorsten.huck@hsbcad.com"> new stereotype and functionality for arcs and circles added </version>
///<version value="1.4" date="08feb17" author="thorsten.huck@hsbcad.com"> debug messages disabled, take II </version>
///<version value="1.3" date="21nov16" author="florian.wuermseer@hsbcad.com"> debug messages disabled </version>
///<version value="1.2" date="27april16" author="florian.wuermseer@hsbcad.com"> creation of chains and points completely revised </version>
///<version value="1.1" date="09jun15" author="thorsten.huck@hsbcad.com"> associations added to align coordinate system accordingly </version>
///<version value="1.0" date="08jun15" author="thorsten.huck@hsbcad.com"> initial  </version>

//region constants 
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
//end constants//endregion


	
	


	String sDesc = T("|dimensions, <Empty> = dimension will be suppressed|");
	String sDescDef =  T("|Defines the stereotype of|");

// HORIZONTAL
	String sCategoryHorizontal = T("|Horizontal|");

	String sStereoHorizontalName = T("|Stereotype|");
	PropString sStereoHorizontal(nStringIndex++,"*", sStereoHorizontalName );
	sStereoHorizontal.setDescription(sDescDef + sStereoHorizontalName + " " + sDesc );
	sStereoHorizontal.setCategory(sCategoryHorizontal );

	String sDimHName=T("|Dimension|");
	String sDimHs[] = {T("|Extremes|"), T("|Left|"), T("|Center|"), T("|Right|"), T("|All|"), T("|Closest Edge|")};	
	PropString sDimH(nStringIndex++, sDimHs, sDimHName,0);	
	sDimH.setDescription(T("|Defines how the dimpoints are collected|"));
	sDimH.setCategory(sCategoryHorizontal);
	
	
	String sRefHName=T("|Reference|");
	String sRefHs[] = {T("|Extremes|"), T("|Left|"), T("|Right|"), T("|Closest Edge|")};	
	PropString sRefH(nStringIndex++, sRefHs, sRefHName,0);	
	sRefH.setDescription(T("|Defines the which reference dimpoints are used|"));
	sRefH.setCategory(sCategoryHorizontal);
	
	
	String sTypeHName=T("|Type|");
	String sTypeHs[] = {T("|Single Dimension|"), T("|grouped bottom|"),T("|grouped closest|"),T("|grouped top|")};	
	PropString sTypeH(nStringIndex++, sTypeHs, sTypeHName,0);	
	sTypeH.setDescription(T("|Defines the type of the dimension|"));
	sTypeH.setCategory(sCategoryHorizontal);
	

		
// VERTICAL	
	String sCategoryVertical = T("|Vertical|");
	String sStereoVerticalName = T("|Stereotype|")+" ";
	PropString sStereoVertical(nStringIndex++,"*", sStereoVerticalName );
	sStereoVertical.setDescription(sDescDef + sStereoVerticalName + " " + sDesc );
	sStereoVertical.setCategory(sCategoryVertical );

	String sDimVName=T("|Dimension|") + " ";
	String sDimVs[] = {T("|Extremes|"), T("|Bottom|"), T("|Center|"), T("|Top|"), T("|All|"), T("|Closest Edge|")};
	PropString sDimV(nStringIndex++, sDimVs, sDimVName,0);	
	sDimV.setDescription(T("|Defines how the dimpoints are collected|"));
	sDimV.setCategory(sCategoryVertical );
	
	
	String sRefVName=T("|Reference|") + " ";
	String sRefVs[] = {T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")};	
	PropString sRefV(nStringIndex++, sRefVs, sRefVName,0);	
	sRefV.setDescription(T("|Defines the which reference dimpoints are used|"));
	sRefV.setCategory(sCategoryVertical );

	
	String sTypeVName=T("|Type|") + " ";
	String sTypeVs[] = {T("|Single Dimension|"), T("|grouped left|"),T("|grouped closest|"),T("|grouped right|")};	
	PropString sTypeV(nStringIndex++, sTypeVs, sTypeVName,0);	
	sTypeV.setDescription(T("|Defines the type of the dimension|"));
	sTypeV.setCategory(sCategoryVertical);

// Text
	String sCategoryText = T("|Text|");

	String sStereoTextName = T("|Stereotype|")+"  ";
	PropString sStereoText(nStringIndex++,"*", sStereoTextName);
	sStereoText.setDescription(sDescDef + sStereoTextName + " " + sDesc );
	sStereoText.setCategory(sCategoryText);
	
// order dimstyles
	String sDimStyles[0]; sDimStyles = _DimStyles;
	String sTemps[0];sTemps = sDimStyles;
	for(int i=0;i<sTemps.length();i++)
		for(int j=0;j<sTemps.length()-1;j++)
			if (sTemps[j].makeUpper()>sTemps[j+1].makeUpper())
			{
				sTemps.swap(j,j+1);
				sDimStyles.swap(j,j+1);
			}	
	String sDimStyleTextName=T("|Dimstyle|");	
	PropString sDimStyleText(nStringIndex++, sDimStyles, sDimStyleTextName);
	sDimStyleText.setDescription(T("|Set the DimStyle for displayed texts|"));
	sDimStyleText.setCategory(sCategoryText);

// Arcs
	category = T("|Arc|") + " " + T("|Dimensions|");
	String sStereoArcName = T("|Stereotype|")+"   ";
	PropString sStereoArc(nStringIndex++,"*", sStereoArcName);
	sStereoArc.setDescription(sDescDef + sStereoArcName + " " + sDesc );
	sStereoArc.setCategory(category);	

	
// on insert (debug only)
	if (_bOnInsert) 
	{
	// prompt user
		PrEntity ssE;
		ssE = PrEntity	(T("|Select one of the following entity types: sheet, panel or an element of type wall|"), Sheet());
		ssE.addAllowedClass(Sip());		
		ssE.addAllowedClass(ElementWall());
		Entity ents[0];
		if (ssE.go())		
			ents = ssE.set();
		if (ents.length()>0)
		{
			_Pt0 = getPoint("Select point near tool");
			_Entity.append(ents[0]);
			
			if (ents[0].bIsKindOf(Sip()) || ents[0].bIsKindOf(Sheet()))
				_GenBeam.append((GenBeam)ents[0]);
				
			if (ents[0].bIsKindOf(Element()))
				_Element.append((Element)ents[0]);
		}
		else
			eraseInstance();
		return;
	}
//end on insert________________________________________________________________________________	
	
// on mapIO
	int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");// && _Map.hasMap("PROPINT[]") && _Map.hasMap("PROPDOUBLE[]");

	int nDimH = sDimHs.find(sDimH);
	int nRefH = sRefHs.find(sRefH);
	int nTypeH = sTypeHs.find(sTypeH);
	
	int nDimV = sDimVs.find(sDimV);
	int nRefV = sRefVs.find(sRefV);
	int nTypeV = sTypeVs.find(sTypeV);

	if (_bOnMapIO)
	{ 
		if (bHasPropertyMap)
		{
			setPropValuesFromMap(_Map);	
		}
		if (nDimH < 0)sDimH.set(sDimHs[0]);
		if (nRefH < 0)sRefH.set(sRefHs[0]);
		if (nTypeH < 0)sTypeH.set(sTypeHs[0]);
		if (nDimV < 0)sDimV.set(sDimVs[0]);
		if (nRefV < 0)sRefV.set(sRefVs[0]);
		if (nTypeV < 0)sTypeV.set(sTypeVs[0]);
		
		showDialog("---");	
		_Map = mapWithPropValues();
		return;
	}// END IF bOnMapIO
	else if (bHasPropertyMap)
	{
		setPropValuesFromMap(_Map);
		nDimH = sDimHs.find(sDimH);
		nRefH = sRefHs.find(sRefH);
		nTypeH = sTypeHs.find(sTypeH);
		nDimV = sDimVs.find(sDimV);
		nRefV = sRefVs.find(sRefV);
		nTypeV = sTypeVs.find(sTypeV);
	}
	
// DimSide
// Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];
	
// get the defining entity
	Entity entDef;
	GenBeam gbDef;
	Body bdDef;
	TslInst tsls[0]; // a list of tsls being attached to the defining entity which carry map based dimrequests

// the multipage entity
	Entity entCollector;
	
// model insert (debugging)
	if (_GenBeam.length()>0 || _Element.length()>0)
	{	
		if (_GenBeam.length()>0)
		{
			gbDef = _GenBeam[0];
			
			if (gbDef.bIsKindOf(Sheet()) || gbDef.bIsKindOf(Sip()))
			{
				entDef = gbDef ;	
				bDebug=true;
			}
		}
			
		else if (_Element.length()>0)
		{
			entDef = _Element[0];
		}	
		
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
			if(bDebug) reportMessage(TN("|Multipage found|"));

			entCollector = _Entity[0];
			setDependencyOnEntity(entCollector);
		}	
	}

// shopdraw mode
	else if (_Entity.length()>0)
	{
		entDef = _Entity[0];
		if (!entDef.bIsKindOf(Sheet()) && !entDef.bIsKindOf(Sip()) &&  !entDef.bIsKindOf(ElementWall()))
		{
			// invalid
			return;	
		}
		
	// Viewport Data: get entCollector from map
		Map map = _Map.getMap("Generation");	
		entCollector=map.getEntity("entCollector");
		if (!entCollector.bIsValid())
		{
			reportMessage(T("|entCollector not valid|"));
			return;
		}

	}
	

	


	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();	

// the coordSys of the defining entity
	CoordSys cs(_PtW, _XW,_YW,_ZW); // default to world
	
// identify class of defining entity and collect specified tsl's attached to this
	Sheet shDefine; // class = 0
	Sip sipDefine;	// class = 1
	Element elDefine;// class = 2
	int nClass=-1;
	Body bdDefine;
	Entity eTools[0];
	if (entDef.bIsKindOf(Sheet()))
	{
		shDefine = (Sheet)entDef;
		bdDefine = shDefine.envelopeBody(false,true);
		cs = CoordSys(shDefine .ptCenSolid(),shDefine .vecX(),shDefine .vecY(),shDefine.vecZ());
		nClass=0;
		
		eTools = shDefine.eToolsConnected();
		
		
	}
	else if (entDef.bIsKindOf(Sip()))
	{
		sipDefine = (Sip)entDef;
		bdDefine = sipDefine.envelopeBody(false,true);
		cs = CoordSys(sipDefine.ptCenSolid(),sipDefine .vecX(),sipDefine .vecY(),sipDefine .vecZ());
		
		eTools = sipDefine.eToolsConnected();
		
	// get potential association
		String sAssociation;
		String sAttachedPropSets[] = entDef.attachedPropSetNames();	
		for (int i=0;i<sAttachedPropSets.length();i++)
		{
			Map map = entDef.getAttachedPropSetMap(sAttachedPropSets[i]);
			if (map.hasString("Association"))
			{
				sAssociation=	map.getString("Association");
				break;
			}
		}
	
	// set association
		int nAssociation=-1;
		if (sAssociation.find("Wall",0)>-1)nAssociation=0; // wall
		else if (sAssociation.length()>0)nAssociation=1; // floor/roof
		
	// adjust coordinate system in dependency of alignment and association
		Vector3d vecX=cs.vecX(), vecY=cs.vecY(), vecZ=cs.vecZ();
		if (nAssociation==0)// wall
		{
			
		// 2D derived plan view wall
			if (vecZ.isParallelTo(_ZW) && vecX.isParallelTo(_YW))
			{
				vecX=_XW;
				vecY=_YW;
				vecZ=_ZW;	
			}	
		// 3D wall model derived 
			if (vecZ.isPerpendicularTo(_ZW) && vecX.isParallelTo(_ZW))
			{
				vecX=_XW;
				vecY=_ZW;
				vecX=vecY.crossProduct(vecZ);	
			}
			cs = CoordSys(cs.ptOrg(), vecX, vecY, vecZ);
		}
		
		else if (nAssociation==1)// roof/floor
		{
			double dX = bdDefine.lengthInDirection(vecX);
			double dY = bdDefine.lengthInDirection(vecY);
			if (dY>dX)
			{
				vecX=vecY;
				vecY=-cs.vecX();
				vecZ=vecX.crossProduct(vecY);		
				cs = CoordSys(cs.ptOrg(), vecX, vecY, vecZ);		
			}
		}		
		nClass=1;	
	}
	else if (entDef.bIsKindOf(Element()))
	{
		elDefine= (Element )entDef;
		cs=elDefine.coordSys();
		bdDefine = elDefine.realBody();
		if (bdDefine.volume()<pow(dEps,2))
			bdDefine=Body(elDefine.plEnvelope(), cs.vecZ()*elDefine.dBeamWidth(),-1);
		nClass=2;
		
		tsls.append(elDefine.tslInstAttached());
	}
		
// collect tsls from eTools
	for (int i=0;i<eTools.length();i++) 
	{ 
		TslInst t = (TslInst)eTools[i];
		if (t.bIsValid() && t.map().hasMap("DimRequest[]"))
			tsls.append(t);
		 
	}//next i
	
	
	
// get a potential parent element reference
	Element elParent = entDef.element();
	if (elParent.bIsValid() && !entDef.bIsKindOf(Element()))
	{
		cs = elParent.coordSys();	
	}	
	cs.vis(nClass);
	

// the coordSys vectors of the defining entity
	Vector3d vecX = cs.vecX();
	Vector3d vecY = cs.vecY();
	Vector3d vecZ = cs.vecZ();
	Point3d ptOrg = cs.ptOrg();

	
// default view directions
	Vector3d vecXViews[]={vecX};
	Vector3d vecYViews[]={vecY};
	
	
// collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}
	
// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n	" + viewDatas.length() + " views found in ViewData[]");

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
		for(int i=0;i<viewDatas.length();i++)
		{
			ViewData viewData = viewDatas[i];
			String sUserId1 =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();

			vecXViews.append(cs.vecX());
			vecYViews.append(cs.vecY());
			
			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());
		}
	}
	
// loop views
	for (int v=0; v<vecXViews.length(); v++) 
	{

		if(bDebug) reportMessage("\n" + scriptName() + ": " + "The object of class " + nClass + " is processed in view " + v);
		
	// the view	
		Vector3d vecXView = vecXViews[v];
		Vector3d vecYView = vecYViews[v];
		Vector3d vecZView = vecXView.crossProduct(vecYView);
		
		vecZView.vis(_Pt0,v+1);
		int bIsZView = vecZView.isParallelTo(vecZ);	
		
		if(bIsZView)
		{
			vecXView.vis(_Pt0 + vecX*U(1000), v+1);
			vecYView.vis(_Pt0 + vecX*U(1000), v+1);
		}
	
		Plane pnZ(ptOrg,vecZView);

	// get contour and openings
		PlaneProfile ppContour;
		PLine plOpenings[0], plContour;
		PLine plRings[0];
		int bIsOp[0];
		
	// Z-View and Sheet
		if (bIsZView && nClass==0)
		{
			plContour = shDefine.plEnvelope();
			ppContour = PlaneProfile(plContour);
			plOpenings = shDefine.plOpenings();
		}
	// Z-View and Panel
		else if (bIsZView && nClass==1)
		{
			plContour = sipDefine.plEnvelope();
			ppContour = PlaneProfile(plContour);
			plOpenings = sipDefine.plOpenings();
		}
	// Z-View and Element
		else if (bIsZView && nClass==2)
		{
			plContour = sipDefine.plEnvelope();
			ppContour = PlaneProfile(elDefine.plEnvelope());
			Opening openings[] = elDefine.opening();
			for (int i=0;i<openings.length();i++)
				plOpenings.append(openings[i].plShape());
		}
	// any other view and type	: this should not happen with the current view definition
		else		
		{
			//ppContour=bdDefine.shadowProfile(pnZ);
			
		//// get the contour, and add all openings
			//plRings =ppContour.allRings();
			//bIsOp = ppContour.ringIsOpening();	
			//ppContour.removeAllRings();
			//for (int r=0; r<plRings.length(); r++) 
			//{
				//if (bIsOp[r] && plRings[r].area() > pow(dEps,2))
					//plOpenings.append(plRings[r]);
				//else if (!bIsOp[r] && plRings[r].area() > pow(dEps,2))
					//ppContour.joinRing(plRings[r], _kAdd);
			//}	
			
			//plRings =ppContour.allRings();
		//// if the contour is made out of more than 1 ring use the hull instead as contour def
			//if (plRings.length()>1)
			//{
				//Point3d pts[0];
				//for (int r=0; r<plRings.length(); r++) 	
					//pts.append(plRings[r].vertexPoints(true));
				//plContour.createConvexHull(pnZ,pts);
			//}
			if (bDebug) reportMessage("\nview: " + v + " skipped  -->  view direction not valid!");
			continue;
																
		}		
		LineSeg segContour=ppContour.extentInDir(vecXView);
		double dContourX = abs(vecXView.dotProduct(segContour.ptEnd() - segContour.ptStart()));
		double dContourY = abs(vecYView.dotProduct(segContour.ptEnd() - segContour.ptStart())); 
		segContour.vis(8);
		
	// get offseted outline
		PLine plOutline, plBox;
		PlaneProfile ppDimOutline = ppContour;
		ppDimOutline.shrink(-U(5));
		plRings=ppDimOutline.allRings();
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];	
		LineSeg segBox =ppDimOutline.extentInDir(vecXView);
		plBox.createRectangle(segBox,vecXView,vecYView);
		//plOutline.transformBy(vecZView*U(100));
		plOutline.vis(2);		
		

	
	
	// ________________________________________________________________________________________HORIZONTAL__________________________________________________________________________________________	

	// points______________________________________________________________________________________________________________________________________________________________________________________
	// publish horizontal dimpoints//region
		if (nTypeH != 0) // {T("|Single Dimension|"), T("|grouped bottom|"),T("|grouped closest|"),T("|grouped top|")};	
		{
			if (sStereoHorizontal.length()>0)
			{
				String sStereotype= sStereoHorizontal;
			// dim vectors
				Vector3d vecXDim = vecXView;
				Vector3d vecYDim = vecYView;
		
				Point3d ptDimBottoms[0], ptDimTops[0];
			
			// the ref points in x-direction
				Point3d ptsRefX[0];
				if (nRefH == 0 || nRefH == 1 || nRefH == 3)		// {T("|Extremes|"), T("|Left|"), T("|Right|"), T("|Closest Edge|")};	
					ptsRefX.append(segContour.ptStart());
				
				if (nRefH == 0 || nRefH == 2 || nRefH == 3)
					ptsRefX.append(segContour.ptEnd());
			
			// collect the dimpoints	
				for (int o=0;o<plOpenings.length();o++)
				{
					LineSeg seg = PlaneProfile(plOpenings[o]).extentInDir(vecXDim);
					double dDistX = abs(vecXDim.dotProduct(seg.ptEnd()-seg.ptStart()));
					
					if (nTypeH == 1 || (nTypeH == 2 && vecYDim.dotProduct(seg.ptMid() - segContour.ptMid()) <= 0)) // = points for bottom chain
					{
						if (nDimH == 0 || nDimH == 1) // extremes || left
							ptDimBottoms.append(seg.ptStart());
						if (nDimH == 0 || nDimH == 3) // extremes || right
							ptDimBottoms.append(seg.ptEnd());
						if (nDimH == 2) // mid
							ptDimBottoms.append(seg.ptMid());
						if (nDimH == 5) // closest point
						{
							double dDist = U(100000);
							Point3d ptClosest;
							for (int i=0; i<ptsRefX.length(); i++)
							{
								for (int j=0; j<2; j++)
								{
									Point3d ptTestDist;
									if (j==0)
										ptTestDist = seg.ptStart();
									else
										ptTestDist = seg.ptEnd();
									
									double dDistThis = abs(vecXDim.dotProduct(ptTestDist - ptsRefX[i]));
									if (dDistThis < dDist)
									{
										ptClosest = ptTestDist;
										dDist = dDistThis;
									}
								}
							}
							
							ptDimBottoms.append(ptClosest);

						}
						if (nDimH == 4) // all points 
						{
							Point3d pt[] = plOpenings[o].vertexPoints(1);
							
						// check, if it's a circle
							int bIsCircle = 0;
							for (int i=0; i<pt.length(); i++)
							{
								Point3d ptSecond;
								if (i == 0)
									ptSecond = pt[pt.length()-1];
								else	
									ptSecond = pt[i-1];
																	
								if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
								{
									//reportMessage("\n" + "Hooray, I'm a circle!");
									ptDimBottoms.append(seg.ptMid()+vecXDim*.5*dDistX);
									ptDimBottoms.append(seg.ptMid()-vecXDim*.5*dDistX);
									bIsCircle = 1;
								}
								
							}
							if (bIsCircle == 0)
								for (int i=1; i<pt.length(); i++)
									ptDimBottoms.append(pt[i]);
						}
					}
					
					else // = points for top chain
					{
						if (nDimH == 0 || nDimH == 1) // extremes || left
							ptDimTops.append(seg.ptStart());
						if (nDimH == 0 || nDimH == 3) // extremes || right
							ptDimTops.append(seg.ptEnd());
						if (nDimH == 2) // mid
							ptDimTops.append(seg.ptMid());
						if (nDimH == 5) // closest point
						{
							double dDist = U(100000);
							Point3d ptClosest;
							for (int i=0; i<ptsRefX.length(); i++)
							{
								for (int j=0; j<2; j++)
								{
									Point3d ptTestDist;
									if (j==0)
										ptTestDist = seg.ptStart();
									else
										ptTestDist = seg.ptEnd();
									
									double dDistThis = abs(vecXDim.dotProduct(ptTestDist - ptsRefX[i]));
									if (dDistThis < dDist)
									{
										ptClosest = ptTestDist;
										dDist = dDistThis;
									}
								}
							}
							
							ptDimTops.append(ptClosest);
							
							//if (nRefH != 2)
								//ptDimTops.append(seg.ptStart());
							//if (nRefH == 2 || nRefH == 0)
								//ptDimTops.append(seg.ptEnd());
						}
						if (nDimH == 4) // all points 
						{
							Point3d pt[] = plOpenings[o].vertexPoints(1);
							
						// check, if it's a circle
							int bIsCircle = 0;
							for (int i=0; i<pt.length(); i++)
							{
								Point3d ptSecond;
								if (i == 0)
									ptSecond = pt[pt.length()-1];
								else	
									ptSecond = pt[i-1];
																	
								if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
								{
									//reportMessage("\n" + "Hooray, I'm a circle!");
									ptDimTops.append(seg.ptMid()+vecXDim*.5*dDistX);
									ptDimTops.append(seg.ptMid()-vecXDim*.5*dDistX);
									bIsCircle = 1;
								}
								
							}
							if (bIsCircle == 0)
								for (int i=1; i<pt.length(); i++)
									ptDimTops.append(pt[i]);
						}	
					}
				}	
			
			// add the references to the dimpoints (only if there are actual dimpoints in the array (length > 0))
				if (ptDimBottoms.length() > 0 && (nTypeH == 1 || nTypeH == 2))
					ptDimBottoms.append(ptsRefX);
					
				if (ptDimTops.length() > 0 && (nTypeH == 2 || nTypeH == 3))
					ptDimTops.append(ptsRefX);
				
			// bring the points in sequence
				if (nRefH == 2)
					ptDimBottoms= Line(ptOrg,-vecXDim).orderPoints(ptDimBottoms);
				else
					ptDimTops= Line(ptOrg,vecXDim).orderPoints(ptDimTops);
				
			// loop bottom dim points	
				for (int p=0;p<ptDimBottoms.length();p++)
				{
				// snap to outline contour
					Point3d pt=ptDimBottoms[p];
					Point3d pts[] = plBox.intersectPoints(Plane(pt,vecXDim));
					pts= Line(pt,vecYDim).orderPoints(pts);
					if (pts.length()>0)	pt=pts[0];	
					pt.vis(3);
					
				// create request
					DimRequestPoint dr(sParentKey , pt, vecXDim , -vecYDim );//					
					dr.setStereotype(sStereotype);//
					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					if (p==0)	dr.setIsChainDimReferencePoint(true);
					else			dr.setNodeTextCumm("<>");
					//dr.vis(p); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector	
				}// next p	
			
			// loop top dim points		
				for (int p=0;p<ptDimTops.length();p++)
				{
				// snap to outline contour
					Point3d pt=ptDimTops[p];
					Point3d pts[] = plBox.intersectPoints(Plane(pt,vecXDim));
					pts= Line(pt,-vecYDim).orderPoints(pts);
					if (pts.length()>0)	pt=pts[0];	
					pt.vis(6);
					
				// create request
					DimRequestPoint dr(sParentKey , pt, vecXDim , vecYDim );//					
					dr.setStereotype(sStereotype);//
					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					if (p==0)	dr.setIsChainDimReferencePoint(true);
					else			dr.setNodeTextCumm("<>");							
					//dr.vis(p); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector	
				}// next p		
			}
		}


	// chains______________________________________________________________________________________________________________________________________________________________________________________
	// create horizontal chains
		if (nTypeH == 0) // 0=single dim, 1=grouped left, 2=grouped closest edge, 3=grouped right
		{
			if (sStereoHorizontal.length()>0)
			{
				String sStereotype= sStereoHorizontal;
			// dim vectors
				Vector3d vecXDim = vecXView;
				Vector3d vecYDim = vecYView;	
				//vecXDim.vis(_Pt0, 30);
				//vecYDim.vis(_Pt0, 56);
				
			
				for (int o=0;o<plOpenings.length();o++)				
				{
					LineSeg seg = PlaneProfile(plOpenings[o]).extentInDir(vecXDim);
					double dDistX = abs(vecXDim.dotProduct(seg.ptEnd()-seg.ptStart()));
					
					Point3d ptLoc;
					PLine plHull;
					plHull.createRectangle(seg, vecXDim, vecYDim);
					Point3d ptHulls[] = plHull.vertexPoints(1);
					LineSeg segRef=ppContour.extentInDir(vecYDim);
					double dPtDist = U(10000);
					for (int i=0; i<ptHulls.length(); i++)
					{
						double dHullDist;
						if (nRefV == 1) //{T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")};
							dHullDist = (segRef.ptEnd()-ptHulls[i]).length();
						else if (nRefV == 2)
							dHullDist = (segRef.ptStart()-ptHulls[i]).length();
						else if (nRefV == 0 || nRefV == 3)
							dHullDist = (segRef.ptMid()-ptHulls[i]).length();
							
						if (dHullDist <= dPtDist)
						{
							dPtDist = dHullDist;
							ptLoc = ptHulls[i];
						}
					}
					
					ptLoc.vis(3);

					Point3d ptContours[0], ptRefs[0], ptRef;
					
				// collect reference points at left point
					if (nRefH == 0 || nRefH == 1 || nRefH == 3) // {T("|Extremes|"), T("|Left|"), T("|Right|"), T("|Closest Edge|")};	
					{	
						if (nDimH != 2)
							ptContours= plContour.intersectPoints(Plane(seg.ptStart(), vecYDim));
						if (nDimH == 2)
							ptContours= plContour.intersectPoints(Plane(seg.ptMid(), vecYDim));
							
						ptContours= Line(ptLoc,vecXDim).orderPoints(ptContours);
						
						if (ptContours.length()>0)
						{
							ptRefs.append(ptContours[0]);
							
							if (nRefH == 0 || nRefH == 3)
								ptRefs.append(ptContours[ptContours.length()-1]);								
						}
					}
	
				// collect reference points at right point
					if (nRefH == 0 || nRefH == 2 || nRefH == 3)
					{
						if (nDimH != 2)
							ptContours = plContour.intersectPoints(Plane(seg.ptEnd(), vecYDim));
						if (nDimH == 2)
							ptContours = plContour.intersectPoints(Plane(seg.ptMid(), vecYDim));
							
						ptContours = Line(ptLoc,vecXDim).orderPoints(ptContours);
						if (ptContours.length()>0)
						{
							ptRefs.append(ptContours[ptContours.length()-1]);
							
							if (nRefH == 0 || nRefH == 3)
								ptRefs.append(ptContours[0]);	
						}
					}


				// find the closest point for nRefH == 3
					if (nRefH == 3 && ptRefs.length() > 1)
					{	
						Point3d ptTest;
						double dDistMin = U(100000); // inital value				
						for (int i=0; i<2; i++)
						{
							if (nDimH == 0 || nDimH == 4 || nDimH == 5)
							{
								if (i==0) 
									ptTest = seg.ptStart();
								else
									ptTest = seg.ptEnd();
							}
							
							else if (nDimH == 1 && i==0)
								ptTest = seg.ptStart();
							
							else if (nDimH == 2 && i==0)
								ptTest = seg.ptMid();
							
							else if (nDimH == 3 && i==0)
								ptTest = seg.ptEnd();
							
							else
								break; // run the 2nd loop only for the 0, 4 and 5 case

							//ptTest.vis(5);
								
							for (int j=0; j<ptRefs.length(); j++)
							{
								//ptRefs[j].vis(2);
								double dDist = abs(vecXDim.dotProduct(ptTest - ptRefs[j]));
								if (dDist <= dDistMin)
								{
									dDistMin = dDist;
									ptRef = ptRefs[j];
									//ptRef.vis(3);
								}
							}
						}
						ptRefs.setLength(0);
						ptRefs.append(ptRef);
					}	
					
					
				// collect Dimpoints
					Point3d ptDims[0];
				
				// first add the reference points	
					for (int i=0; i<ptRefs.length(); i++)
					{
						ptRefs[i].vis(o+1);
						ptDims.append(ptRefs[i]);
					}
					
				// then collect the actual dimpoints
					if (nDimH == 0 || nDimH == 1) // extremes || left   //{T("|Extremes|"), T("|Left|"), T("|Center|"), T("|Right|"), T("|All|"), T("|Closest Edge|")};	
						ptDims.append(seg.ptStart());
					if (nDimH == 0 || nDimH == 3) // extremes || right
						ptDims.append(seg.ptEnd());
					if (nDimH == 2) // mid
						ptDims.append(seg.ptMid());
					if (nDimH == 5) // closest point
					{
						double dDistStart	 = abs(vecXDim.dotProduct(seg.ptStart() - ptRefs[0]));
						double dDistEnd = abs(vecXDim.dotProduct(seg.ptEnd() - ptRefs[0]));
						if (dDistStart < dDistEnd)
							ptDims.append(seg.ptStart());
						else
							ptDims.append(seg.ptEnd());
					}
					if (nDimV == 4) // all points 
					{
						Point3d pt[] = plOpenings[o].vertexPoints(1);
						
					// check, if it's a circle
						int bIsCircle = 0;
						for (int i=0; i<pt.length(); i++)
						{
							Point3d ptSecond;
							if (i == 0)
								ptSecond = pt[pt.length()-1];
							else	
								ptSecond = pt[i-1];
																
							if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
							{
								//reportMessage("\n" + "Hooray, I'm a circle!");
								ptDims.append(seg.ptMid()+vecXDim*.5*dDistX);
								ptDims.append(seg.ptMid()-vecXDim*.5*dDistX);
								bIsCircle = 1;
							}
							
						}
						if (bIsCircle == 0)
							for (int i=1; i<pt.length(); i++)
								ptDims.append(pt[i]);
					}	
				
				// project all points to the same plane	
					ptDims= Line(ptLoc,vecXDim).orderPoints(Plane(ptLoc,vecYDim).projectPoints(ptDims));
					
				// generate dimrequest
					if (ptDims.length()>1)
					{
						int nDir = 1;
						if (vecYDim.dotProduct(ptDims[0] - seg.ptMid()) < 0)
							nDir = -1;
							
												
					// show me the points		
						for (int i=0; i<ptDims.length(); i++)
						{
							Point3d ptDisp = ptDims[i]+vecYDim*nDir*U(50);
							ptDisp.vis(o+1);
						}
						
						DimRequestChain drChain(sParentKey, vecXDim , vecYDim, _kDimNone, _kDimNone);				
						for (int p=0;p<ptDims.length();p++)
						{
							if (p==0)
								drChain.addNode(ptDims[p],"<>" ," ");	
							else
								drChain.addNode(ptDims[p],"<>" ,"<>");		
						} 

						drChain.setStereotype(sStereotype );
						drChain.setMinimumOffsetFromDimLine(nDir*U(50)); 
						drChain.setDeltaOnTop(false);
						drChain.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView			
						//drChain.vis(o);
						addDimRequest(drChain); // append to shop draw engine collector
					}
				}				
			}
		}
		//endregion



	// ________________________________________________________________________________________VERTICAL____________________________________________________________________________________________

	// nDimV    T("|Extremes|"), T("|Bottom|"), T("|Center|"), T("|Top|"), T("|Closest Edge|")
	// nRefV    T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")
	// nTypeV   T("|Single Dimension|"), T("|grouped left|"),T("|grouped closest|"),T("|grouped right|")

	// points______________________________________________________________________________________________________________________________________________________________________________________
	// publish vertical dimpoints//region
		if (nTypeV != 0) // T("|Single Dimension|"), T("|grouped left|"),T("|grouped closest|"),T("|grouped right|")
		{
			if (sStereoVertical.length()>0)
			{
				String sStereotype= sStereoVertical;
			// dim vectors
				Vector3d vecXDim = vecYView;
				Vector3d vecYDim = -vecXView;
		
				Point3d ptDimLefts[0], ptDimRights[0];
			
			// the ref points in x-direction
				Point3d ptsRefY[0];
				if (nRefV == 0 || nRefV == 1 || nRefV == 3)		// T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")	
					ptsRefY.append(segContour.ptStart());
				
				if (nRefV == 0 || nRefV == 2 || nRefV == 3)
					ptsRefY.append(segContour.ptEnd());
			
			// collect the dimpoints	
				for (int o=0;o<plOpenings.length();o++)
				{
					LineSeg seg = PlaneProfile(plOpenings[o]).extentInDir(vecXDim);
					double dDistX = abs(vecXDim.dotProduct(seg.ptEnd()-seg.ptStart()));
					
					if (nTypeV == 1 || (nTypeV == 2 && vecYDim.dotProduct(seg.ptMid() - segContour.ptMid()) <= 0)) // = points for left chain
					{
						if (nDimV == 0 || nDimV == 1) // extremes || left
							ptDimLefts.append(seg.ptStart());
						if (nDimV == 0 || nDimV == 3) // extremes || right
							ptDimLefts.append(seg.ptEnd());
						if (nDimV == 2) // mid
							ptDimLefts.append(seg.ptMid());
						if (nDimV == 5) // closest point
						{
							double dDist = U(100000);
							Point3d ptClosest;
							for (int i=0; i<ptsRefY.length(); i++)
							{
								for (int j=0; j<2; j++)
								{
									Point3d ptTestDist;
									if (j==0)
										ptTestDist = seg.ptStart();
									else
										ptTestDist = seg.ptEnd();
									
									double dDistThis = abs(vecXDim.dotProduct(ptTestDist - ptsRefY[i]));
									if (dDistThis < dDist)
									{
										ptClosest = ptTestDist;
										dDist = dDistThis;
									}
								}
							}
							
							ptDimLefts.append(ptClosest);
							
							//if (nRefV != 2)
								//ptDimLefts.append(seg.ptStart());
							//if (nRefV == 2 || nRefV == 0)
								//ptDimLefts.append(seg.ptEnd());
						}
						if (nDimV == 4) // all points 
						{
							Point3d pt[] = plOpenings[o].vertexPoints(1);
							
						// check, if it's a circle
							int bIsCircle = 0;
							for (int i=0; i<pt.length(); i++)
							{
								Point3d ptSecond;
								if (i == 0)
									ptSecond = pt[pt.length()-1];
								else	
									ptSecond = pt[i-1];
																	
								if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
								{
									//reportMessage("\n" + "Hooray, I'm a circle!");
									ptDimLefts.append(seg.ptMid()+vecXDim*.5*dDistX);
									ptDimLefts.append(seg.ptMid()-vecXDim*.5*dDistX);
									bIsCircle = 1;
								}
								
							}
							if (bIsCircle == 0)
								for (int i=1; i<pt.length(); i++)
									ptDimLefts.append(pt[i]);
						}	
					}
					
					else // = points for top chain
					{
						if (nDimV == 0 || nDimV == 1) // extremes || left
							ptDimRights.append(seg.ptStart());
						if (nDimV == 0 || nDimV == 3) // extremes || right
							ptDimRights.append(seg.ptEnd());
						if (nDimV == 2) // mid
							ptDimRights.append(seg.ptMid());
						if (nDimV == 5) // closest point
						{
							double dDist = U(100000);
							Point3d ptClosest;
							for (int i=0; i<ptsRefY.length(); i++)
							{
								for (int j=0; j<2; j++)
								{
									Point3d ptTestDist;
									if (j==0)
										ptTestDist = seg.ptStart();
									else
										ptTestDist = seg.ptEnd();
									
									double dDistThis = abs(vecXDim.dotProduct(ptTestDist - ptsRefY[i]));
									if (dDistThis < dDist)
									{
										ptClosest = ptTestDist;
										dDist = dDistThis;
									}
								}
							}
							
							ptDimRights.append(ptClosest);
							
							//if (nRefV != 2)
								//ptDimRights.append(seg.ptStart());
							//if (nRefV == 2 || nRefV == 0)
								//ptDimRights.append(seg.ptEnd());
						}
						if (nDimV == 4) // all points 
						{
							Point3d pt[] = plOpenings[o].vertexPoints(1);
							
						// check, if it's a circle
							int bIsCircle = 0;
							for (int i=0; i<pt.length(); i++)
							{
								Point3d ptSecond;
								if (i == 0)
									ptSecond = pt[pt.length()-1];
								else	
									ptSecond = pt[i-1];
																	
								if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
								{
									//reportMessage("\n" + "Hooray, I'm a circle!");
									ptDimRights.append(seg.ptMid()+vecXDim*.5*dDistX);
									ptDimRights.append(seg.ptMid()-vecXDim*.5*dDistX);
									bIsCircle = 1;
								}
								
							}
							if (bIsCircle == 0)
								for (int i=1; i<pt.length(); i++)
									ptDimRights.append(pt[i]);
						}	
					}
				}	
					
			// add the references to the dimpoints (only if there are actual dimpoints in the array (length > 0))
				if (ptDimLefts.length() > 0 && (nTypeV == 1 || nTypeV == 2))
					ptDimLefts.append(ptsRefY);
					
				if (ptDimRights.length() > 0 && (nTypeV == 2 || nTypeV == 3))
					ptDimRights.append(ptsRefY);
					
			// bring the points in sequence
				if (nRefV == 2)
					ptDimLefts= Line(ptOrg,-vecXDim).orderPoints(ptDimLefts);
				else
					ptDimRights= Line(ptOrg,vecXDim).orderPoints(ptDimRights);
				
			// loop left dim points	
				for (int p=0;p<ptDimLefts.length();p++)
				{
				// snap to outline contour
					Point3d pt=ptDimLefts[p];
					Point3d pts[] = plBox.intersectPoints(Plane(pt,vecXDim));
					pts= Line(pt,vecYDim).orderPoints(pts);
					if (pts.length()>0)	pt=pts[0];	
					pt.vis(3);
					
				// create request
					DimRequestPoint dr(sParentKey , pt, vecXDim , -vecYDim );//					
					dr.setStereotype(sStereotype);//
					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					if (p==0)	dr.setIsChainDimReferencePoint(true);
					else			dr.setNodeTextCumm("<>");
					//dr.vis(p); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector	
				}// next p	
			
			// loop right dim points		
				for (int p=0;p<ptDimRights.length();p++)
				{
				// snap to outline contour
					Point3d pt=ptDimRights[p];
					Point3d pts[] = plBox.intersectPoints(Plane(pt,vecXDim));
					pts= Line(pt,-vecYDim).orderPoints(pts);
					if (pts.length()>0)	pt=pts[0];	
					pt.vis(6);
					
				// create request
					DimRequestPoint dr(sParentKey , pt, vecXDim , vecYDim );//					
					dr.setStereotype(sStereotype);//
					dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
					if (p==0)	dr.setIsChainDimReferencePoint(true);
					else			dr.setNodeTextCumm("<>");							
					dr.vis(p); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector	
				}// next p		
			}
		}
		
		
	// chains______________________________________________________________________________________________________________________________________________________________________________________
	// create vertical chains
		if (nTypeV == 0) // T("|Single Dimension|"), T("|grouped left|"),T("|grouped closest|"),T("|grouped right|")
		{
			if (sStereoVertical.length()>0)
			{
				String sStereotype= sStereoVertical;
			// dim vectors
				Vector3d vecXDim = vecYView;
				Vector3d vecYDim = -vecXView;	
				//vecXDim.vis(_Pt0, 2);
				//vecYDim.vis(_Pt0, 150);
				
			
				for (int o=0;o<plOpenings.length();o++)				
				{
					LineSeg seg = PlaneProfile(plOpenings[o]).extentInDir(vecXDim);
					double dDistX = abs(vecXDim.dotProduct(seg.ptEnd()-seg.ptStart()));
					
					Point3d ptLoc;
					PLine plHull;
					plHull.createRectangle(seg, vecXDim, vecYDim);
					Point3d ptHulls[] = plHull.vertexPoints(1);
					
					
					LineSeg segRef=ppContour.extentInDir(vecYDim);
					double dPtDist = U(10000);
					for (int i=0; i<ptHulls.length(); i++)
					{
						double dHullDist;
						if (nRefH == 1) //{T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")};
							dHullDist = (segRef.ptStart()-ptHulls[i]).length();
						else if (nRefH == 2)
							dHullDist = (segRef.ptEnd()-ptHulls[i]).length();
						else if (nRefH == 0 || nRefH == 3)
							dHullDist = (segRef.ptMid()-ptHulls[i]).length();
							
						if (dHullDist <= dPtDist)
						{
							dPtDist = dHullDist;
							ptLoc = ptHulls[i];
						}
					}
						
					ptLoc.vis(3);
						
					Point3d ptContours[0], ptRefs[0], ptRef;
					
				// collect reference points at bottom point
					if (nRefV == 0 || nRefV == 1 || nRefV == 3) // T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")
					{	
						if (nDimV != 2)
							ptContours= plContour.intersectPoints(Plane(seg.ptStart(), vecYDim));
						if (nDimV == 2)
							ptContours= plContour.intersectPoints(Plane(seg.ptMid(), vecYDim));
						ptContours= Line(ptLoc,vecXDim).orderPoints(ptContours);
						
						if (ptContours.length()>0)
						{
							ptRefs.append(ptContours[0]);
							
							if (nRefV == 0 || nRefV == 3)
								ptRefs.append(ptContours[ptContours.length()-1]);								
						}
					}
	
				// collect reference points at top point
					if (nRefV == 0 || nRefV == 2 || nRefV == 3) // T("|Extremes|"), T("|Bottom|"), T("|Top|"), T("|Closest Edge|")
					{
						if (nDimV != 2)
							ptContours = plContour.intersectPoints(Plane(seg.ptEnd(), vecYDim));
						if (nDimV == 2)
							ptContours = plContour.intersectPoints(Plane(seg.ptMid(), vecYDim));
						ptContours = Line(ptLoc,vecXDim).orderPoints(ptContours);
						
						if (ptContours.length()>0)
						{
							ptRefs.append(ptContours[ptContours.length()-1]);
							
							if (nRefV == 0 || nRefV == 3)
								ptRefs.append(ptContours[0]);	
						}
					}


				// find the closest point for nRefV == 3
					if (nRefV == 3 && ptRefs.length() > 1)
					{	
						Point3d ptTest;
						double dDistMin = U(100000); // inital value				
						for (int i=0; i<2; i++)
						{
							if (nDimV == 0 || nDimV == 4 || nDimV == 5)
							{
								if (i==0) 
									ptTest = seg.ptStart();
								else
									ptTest = seg.ptEnd();
							}
							
							else if (nDimV == 1 && i==0)
								ptTest = seg.ptStart();
							
							else if (nDimV == 2 && i==0)
								ptTest = seg.ptMid();
							
							else if (nDimV == 3 && i==0)
								ptTest = seg.ptEnd();
							
							else
								break; // run the 2nd loop only for the 0, 4 and 5 case
							
							//ptTest.vis(5);
								
							for (int j=0; j<ptRefs.length(); j++)
							{
								//ptRefs[j].vis(2);
								double dDist = abs(vecXDim.dotProduct(ptTest - ptRefs[j]));
								if (dDist <= dDistMin)
								{
									dDistMin = dDist;
									ptRef = ptRefs[j];
									//ptRef.vis(3);
								}
							}
						}
						ptRefs.setLength(0);
						ptRefs.append(ptRef);
					}	
					

					
				// collect Dimpoints
					Point3d ptDims[0];
				
				// first add the reference points	
					for (int i=0; i<ptRefs.length(); i++)
					{
						ptRefs[i].vis(o+1);
						ptDims.append(ptRefs[i]);
					}
				
				// then collect the actual dimpoints		
					if (nDimV == 0 || nDimV == 1) // extremes || bottom   T("|Extremes|"), T("|Bottom|"), T("|Center|"), T("|Top|"), T("|Closest Edge|")
						ptDims.append(seg.ptStart());
					if (nDimV == 0 || nDimV == 3) // extremes || top
						ptDims.append(seg.ptEnd());
					if (nDimV == 2) // mid
						ptDims.append(seg.ptMid());
					if (nDimV == 5) // closest point
					{
						double dDistStart	= abs(vecXDim.dotProduct(seg.ptStart() - ptRefs[0]));
						double dDistEnd	= abs(vecXDim.dotProduct(seg.ptEnd() - ptRefs[0]));
						if (dDistStart < dDistEnd)
							ptDims.append(seg.ptStart());
						else
							ptDims.append(seg.ptEnd());
					}
					if (nDimV == 4) // all points 
					{
						Point3d pt[] = plOpenings[o].vertexPoints(1);
						
					// check, if it's a circle
						int bIsCircle = 0;
						for (int i=0; i<pt.length(); i++)
						{
							Point3d ptSecond;
							if (i == 0)
								ptSecond = pt[pt.length()-1];
							else	
								ptSecond = pt[i-1];
																
							if (plOpenings[o].isOn((pt[i]+ptSecond)/2) == 0)
							{
								//reportMessage("\n" + "Hooray, I'm a circle!");
								ptDims.append(seg.ptMid()+vecXDim*.5*dDistX);
								ptDims.append(seg.ptMid()-vecXDim*.5*dDistX);
								bIsCircle = 1;
							}
							
						}
						if (bIsCircle == 0)
							for (int i=1; i<pt.length(); i++)
								ptDims.append(pt[i]);
					}		
							
				// project all points to the same plane	
					ptDims= Line(ptLoc,vecXDim).orderPoints(Plane(ptLoc,vecYDim).projectPoints(ptDims));
					
				// generate dimrequest
					if (ptDims.length()>1)
					{
						int nDir = 1;
						if (vecYDim.dotProduct(ptDims[0] - seg.ptMid()) < 0)
							nDir = -1;
					
					// show me the points		
						for (int i=0; i<ptDims.length(); i++)
						{
							Point3d ptDisp = ptDims[i]+vecYDim*nDir*U(50);
							ptDisp.vis(o+1);
						}
					
						DimRequestChain drChain(sParentKey, vecXDim , vecYDim, _kDimNone, _kDimNone);				
						for (int p=0;p<ptDims.length();p++)
						{
							if (p==0)
								drChain.addNode(ptDims[p],"<>" ," ");	
							else
								drChain.addNode(ptDims[p],"<>" ,"<>");		
						} 

						drChain.setStereotype(sStereotype);
						drChain.setMinimumOffsetFromDimLine(nDir*U(50)); 
						drChain.setDeltaOnTop(false);
						drChain.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView			
						drChain.vis(o);
						addDimRequest(drChain); // append to shop draw engine collector
					}
				}				
			}
		}
		//endregion
	
	if ((nDimH != 0 && nDimH != 4) || (nDimV != 0 && nDimV != 4))
	{
		for (int o=0;o<plOpenings.length();o++)
		{
			LineSeg seg = PlaneProfile(plOpenings[o]).extentInDir(vecXView);
			double dDistX = abs(vecXView.dotProduct(seg.ptEnd()-seg.ptStart()));
			double dDistY= abs(vecYView.dotProduct(seg.ptEnd()-seg.ptStart()));
			String sDistX; 
			sDistX.formatUnit(dDistX, _kLength);
			String sDistY;
			sDistY.formatUnit(dDistY, _kLength);
			String sDispText = sDistX + " / " + sDistY;

			//double dTextLength = Display().textLengthForStyle(sDispText, sDimStyleText);
			//double dTextHeight = Display().textHeightForStyle(sDispText, sDimStyleText);
			
			//reportMessage("\n" + "TextLength: " + dTextLength);
			//reportMessage("\n" + "TextHeight: " + dTextHeight);
			
			Point3d ptText = seg.ptMid() - vecXView*vecXView.dotProduct(seg.ptMid() - seg.ptStart()) + vecYView*U(40);
				
			
			ptText.vis(5);

			//reportMessage("\n" + "Stereo: " + sStereoText);
			
			DimRequestText drt (sParentKey, sDispText, ptText, vecXView, vecYView); 
			drt.setStereotype(sStereoText);
			drt.addAllowedView(vecZView, true);

			
			drt.vis(30);
			addDimRequest (drt);
		}
	}

	// arc / radius dimensions
		if (sStereoArc.length() > 0)
		{
			for (int o = 0; o < plOpenings.length(); o++)
			{
				PLine plShape = plOpenings[o];
				
				// collect arced and straight segments of the Shape
				PLine plArcs[0];
				LineSeg segs[0];
				Point3d ptsCenters[0];
				
				Point3d ptsShape[] = plShape.vertexPoints(false);
				for (int p = 0; p < ptsShape.length() - 1; p++)
				{
					Point3d pt1 = ptsShape[p], pt2 = ptsShape[p + 1];
					LineSeg seg(pt1, pt2);
					Point3d ptMid = seg.ptMid();
					
					Vector3d vecXSeg = pt2 - pt1;vecXSeg.normalize();
					Vector3d vecYSeg = vecXSeg.crossProduct(cs.vecZ());
					vecYSeg.vis(ptMid, p);
					
					// test deviation
					int bArc;
					if (Vector3d(plShape.closestPointTo(ptMid) - ptMid).length() > dEps)
					{
						bArc = true;
						double d1 = plShape.getDistAtPoint(pt1);pt1.vis(1);
						
						// pt1 coincides with pt1
						if (d1 == plShape.length())
							d1 = 0;
						double d2 = plShape.getDistAtPoint(pt2);pt2.vis(2);
						
						PLine pl(vecZ);
						pl.addVertex(pt1);
						double dDistAt = (d1 + d2) / 2;
						
						// circles: the last point coincides with the first	
						if (abs(d2) < dEps && d1 > 0)//&& bAtOpening)
							dDistAt = (plShape.length() + d1) / 2;
						
						Point3d ptX = plShape.getPointAtDist(dDistAt);	ptX.vis(2);
						
						// get radius
						Point3d ptMid = (pt1 + pt2) / 2;
						Vector3d vecXS = pt2 - pt1;
						double s = vecXS.length();
						vecXS.normalize();
						
						Vector3d vecYH = ptX - ptMid;
						PLine(ptX, ptMid).vis(5);
						double h = vecYH.length();
						vecYH.normalize();
						
						Vector3d vecYS = vecXS.crossProduct(-vecZ);
						int nDir = vecYS.dotProduct(vecYH) < 0 ? 1 :- 1;
						
						double r = (4 * pow(h, 2) + pow(s, 2)) / (8 * h);
						double a = 2 * acos(1 - h / r);
						double bulge = tan(nDir * a / 4);
						pl.addVertex(pt1);
						pl.addVertex(pt2, bulge);
						
						plArcs.append(pl);
						
						//			pl.transformBy(vecZ * U(100));
						//			pl.vis(p);
						
						ptsCenters.append(ptX - vecYH * r);//ptsCenters[ptsCenters.length() - 1].vis(3);
						
						//					if (_bOnDebug)
						//					{
						//						Display dp(40);
						//						dp.draw(PlaneProfile(pl),_kDrawFilled);//, 70);
						//					}
					}
					else
						segs.append(seg);
				}//next p
				
				// loop arcs
				for (int a = 0; a < plArcs.length(); a++)
				{
					PLine& plArc = plArcs[a];

					DimRequestRadial drR1(sParentKey, ptsCenters[a], plArc.ptMid());
					drR1.setStereotype(sStereoArc);//
					drR1.addAllowedView(vecZ, true);//bAlsoReverseDirection); //vecView
					drR1.vis(a + 1); //visualize for debugging
					addDimRequest(drR1);
					
				}
				
				
				
			}
		}

//	 //vis openings
//		for (int i=0;i<plOpenings.length();i++)
//			PlaneProfile(plOpenings[i]).extentInDir(vecXView).vis(v);
			
			
		 
	}// next v view	
		
			
//region Query map based dimrequests
	Map mapRequests;
	String sStereotypes[] = { sStereoHorizontal, sStereoVertical};
	for (int i=0;i<tsls.length();i++) 
	{ 
		Map _map = tsls[i].map();
		Map map  = _map.getMap("DimRequest[]");
		for (int j=0;j<map.length();j++) 
		{ 
			Map m = map.getMap(j);
			
			String stereotype = m.getString("Stereotype");
			if ( ! (stereotype == "*" || sStereotypes.findNoCase(stereotype ,- 1) >- 1))continue;
			
			Point3d pts[]  = m.getPoint3dArray("Node[]");
			if (pts.length() < 1)continue;
			
			m.setString("ParentUID",  tsls[i].handle());
			if (_map.hasPlaneProfile("shape"))
				m.setPlaneProfile("shape", _map.getPlaneProfile("shape"));
			mapRequests.appendMap("DimRequest", m);
			 
		}//next j
		
		 
	}//next i
	
	
	for (int i=0;i<mapRequests.length();i++) 
	{ 
		Map m = mapRequests.getMap(i);
		
		Vector3d vecDir  = m.getVector3d("vecDimLineDir");
		Vector3d vecPerp  = m.getVector3d("vecPerpDimLineDir");
		Vector3d vecZView  = m.getVector3d("AllowedView");
		String stereotype = m.getString("Stereotype");
		Point3d pts[]  = m.getPoint3dArray("Node[]");
		Point3d ptRefs[]  = m.getPoint3dArray("Ref[]");
		
		Line lnDir(_Pt0, vecDir);
		
		pts = lnDir.orderPoints(pts);
		ptRefs = lnDir.orderPoints(ptRefs);
		
		if (pts.length() < 1 || ptRefs.length() < 1)continue;
		double d1=abs(vecDir.dotProduct(ptRefs.first() - pts.first()));
		double d2=abs(vecDir.dotProduct(ptRefs.last() - pts.last()));
		
		
		Point3d ptsDim[0];
		
		int type = vecDir.isParallelTo(vecX) ? nTypeH:nTypeV;// T("|Single Dimension|"), T("|grouped bottom|"),T("|grouped closest|"),T("|grouped top|")};
		int ref = vecDir.isParallelTo(vecX) ? nRefH:nRefV;//T("|Extremes|"), T("|Left|"), T("|Right|"), T("|Closest Edge|")};
		
		if (ref == 0 || ref == 1 || (ref ==3 && d1<=d2) )ptsDim.append(ptRefs.first());
		if (ref == 0 || ref == 2 || (ref ==3 && d2<d1) )ptsDim.append(ptRefs.last());
		
		ptsDim.append(pts);

		int bAlsoReverseDirection = m.getInt("AlsoReverseDirection");

	// as chain
		if (type ==0)
		{ 
			
			if (m.hasPlaneProfile("shape"))
			{ 
				LineSeg seg = m.getPlaneProfile("shape").extentInDir(vecX);
				Point3d _pts[] ={ seg.ptStart(), seg.ptEnd()};
				pts = _pts;
			}
			pts = Line(_Pt0, -vecPerp).orderPoints(pts);
			Point3d ptLoc = pts.first()+vecPerp * U(50);
			
			ptsDim = Line(ptLoc, vecDir).projectPoints(ptsDim);
			
			DimRequestChain drChain(sParentKey, vecDir , vecPerp, _kDimNone, _kDimNone);				
			for (int p=0;p<ptsDim.length();p++)
			{
				Point3d pt = ptsDim[p];
				if (p==0)
				{
					drChain.addNode(pt,"<>" ," ");	
				}
				else
					drChain.addNode(pt,"<>" ,"<>");		
			} 

			drChain.setStereotype(stereotype);
			drChain.setMinimumOffsetFromDimLine(U(50)); 
			drChain.setDeltaOnTop(false);
			drChain.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView			
			
			if (bDebug)
			{ 
				DimLine dl(ptLoc, vecDir, vecPerp);
				Dim dim(dl,  ptsDim, "<>",  "<>", _kDimPar); 
				Display dp(1);
				dp.draw(dim);
				drChain.vis(72);
			}
			
			addDimRequest(drChain);			
		}
	// as dimrequest point	
		else
		{ 
			for (int p=0;p<ptsDim.length();p++) 
			{ 
				Point3d pt = ptsDim[p]; 
	
			// create request
				DimRequestPoint dr(sParentKey , pt, vecDir , vecPerp );//					
				dr.setStereotype(stereotype);//
				dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
				if (p==0)
					dr.setNodeTextCumm(" ");			
				else
					dr.setNodeTextCumm("<>");							
				dr.vis(p); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector	
	
	
			}//next p			
		}

		

	
		vecDir.vis(pts.first(), 1);
		vecPerp.vis(pts.first(), 3);
	
	}//next i
	
	
	
	
	int g = 3;
	
	
//	
//				//mapRequest.setString("ParentUID",  _ThisInst.handle());
//			mapRequest.setInt("Color", nc);
//			mapRequest.setVector3d("vecDimLineDir", vecDir);
//			mapRequest.setVector3d("vecPerpDimLineDir", vecPerp);
//			mapRequest.setVector3d("AllowedView", vecZ);
//			mapRequest.setInt("AlsoReverseDirection", true);									
//			mapRequest.setPoint3dArray("Node[]", _ptsDim);	
//			mapRequest.setString("stereotype",  sStereotype);	
//			mapRequest.setString("DimRequestPoint", "DimRequestPoint");
//			mapRequests.appendMap("DimRequest",mapRequest);	
	
	
	
		
//endregion 	
	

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
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="1730" />
        <int nm="BreakPoint" vl="1686" />
        <int nm="BreakPoint" vl="1655" />
        <int nm="BreakPoint" vl="1611" />
      </lst>
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO" />
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-13112 collects map based dimrequests if stereotype definitions match" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="9/9/2021 10:06:41 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End