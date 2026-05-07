#Version 8
#BeginDescription
version  value="1.9" date="26apr18" author="thorsten.huck@hsbcad.de"
new display mode shows individual elements of floor plan

/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to a multipage viewport.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// 
/// This TSL overrides the display of a viewport and draws the outline of floorplan
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to a multipage viewport.
/// </insert>

/// History
///<version  value="1.9" date="26apr18" author="thorsten.huck@hsbcad.de"> new display mode shows individual elements of floor plan </version>
///<version  value="1.8" date="19apr18" author="thorsten.huck@hsbcad.de"> floor detection enhanced </version>
///<version  value="1.7" date="14july16" author="thorsten.huck@hsbcad.de"> accepts also ERoofPlanes as definition object </version>
///<version  value="1.6" date="26aug15" author="thorsten.huck@hsbcad.de"> bugfix roofplane groups </version>
///<version  value="1.5" date="12jun15" author="thorsten.huck@hsbcad.de"> bugfix for non wall elements </version>
///<version  value="1.4" date="01jun15" author="thorsten.huck@hsbcad.de"> descriptive enhancements </version>
/// Version 1.3   th@hsbCAD.de   26.07.2011
/// Version 1.2   th@hsbCAD.de   26.07.2011
/// Description will be translated if content contains closing '|'-Characters, i.e. '|Floorplan|'
/// Version 1.1   th@hsbCAD.de   18.07.2011
/// bugfix roof/floor definitions
/// Version 1.0   th@hsbCAD.de   08.07.2011
/// initial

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


// outline	
	category = T("|Outline|");
	String sDisplayModes[] = {T("|Element|"),T("|Storey|"),T("|Storey + Elements|")};
	String sDisplayModeName=T("|Mode|");	
	PropString sDisplayMode(nStringIndex++, sDisplayModes,sDisplayModeName);	
	sDisplayMode.setCategory(category);

// Description
	category = T("|Description|");
	PropString sDescr(nStringIndex++,T("|Floorplan|"),T("|Description|"));
	sDescr.setCategory(category);

		
// display
	category = T("|Display|");
	PropInt nColor(nIntIndex++, 134, T("|Color|"));	
	nColor.setCategory(category);
		
	PropDouble dSize(nDoubleIndex++, U(100), T("|Symbol Size|"));	
	dSize.setCategory(category);	
	PropString sDimStyle(nStringIndex++,_DimStyles.sorted() ,T("|Dimstyle|"));
	sDimStyle.setCategory(category);
	PropDouble dTxtH(nDoubleIndex++,U(40),T("|Text Height|"));
	dTxtH.setCategory(category);

// Description
	category = T("|Description|");
	PropInt nColorDescr(nIntIndex++, 7, T("|Color|") + " ");	
	nColorDescr.setCategory(category);
		












// bOnInsert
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
		else	
			showDialog();
	
		Entity ents[0];
		String sMsg = T("|Select a Shopdraw View|");
		if(bDebug)
			sMsg += T(" |or a sheet for debug|");
		PrEntity ssE(sMsg, ShopDrawView());
		if (bDebug)ssE.addAllowedClass(Sheet());
		if (ssE.go())
			ents = ssE.set();		
		if (ents.length()<1)
		{	
			eraseInstance();
			return;
		}		
		_Entity.append(ents[0]);
		_Pt0 = getPoint();

		return;
	}	
// end on insert	__________________
	
	
// validate sset
	if (_Entity.length()<1)
	{ 
		reportMessage("\n" + scriptName() + ": " +T("|Invalid selection set.|"));
		eraseInstance();
		return;
	}
		
// declare defining genbeam
	GenBeam gb;
	Element el;
	Entity entCollector;
	
	
// ints
	int nDisplayMode = sDisplayModes.find(sDisplayMode,0);
	
// collect a potential view	or in debug the defining sheet	
	ShopDrawView sdv;
	for (int i=0; i<_Entity.length(); i++)
	{	
		Entity& ent = _Entity[i];
		if (ent.bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)ent;
			break;	
		}
		else if (ent.bIsKindOf(GenBeam()))
		{
			gb = (GenBeam)ent;
			break;	
		}		
	}
	
// coordSys
	CoordSys ms2ps(_Pt0, _XW,_YW,_ZW), ps2ms;


// the default (debug) size of the view
	double dXView = U(3000);
	double dYView = U(2000);
	Point3d ptCenView = _Pt0;

// get view data
	if (sdv.bIsValid())
	{ 
	// interprete the list of ViewData in my _Map
		ViewData viewDatas[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
		int nIndFound = ViewData().findDataForViewport(viewDatas, sdv);// find the viewData for my view			

		if (nIndFound>-1)
		{
			ViewData vwData = viewDatas[nIndFound];
			ms2ps = vwData.coordSys(); // transformation to view
			
		// collect the entities of the view
			Entity ents[] = vwData.showSetDefineEntities();		
			for (int i=0;i<ents.length();i++) 
			{ 
				Entity& ent= ents[i];
				if (ent.bIsKindOf(GenBeam()))
				{
					gb = (GenBeam)ent;
					break;	
				}				 
			}
			
						
		// dviewport geometry
			dXView =vwData.widthPS();
			dYView =vwData.heightPS();
			ptCenView =vwData.ptCenPS();
	
		}
	}	
	
	
	
// get potential element
	if (gb.bIsValid())
	{
		el = gb.element();	

	}

// collection of elements of current floor	
	Group grFloor;
	String sFloorName;

	if (el.bIsValid())
	{ 
		Group gr = el.elementGroup();
		sFloorName = gr.namePart(1);
		grFloor=Group (gr.namePart(0) +"\\" + sFloorName);	
	}
// try to get floor/element by group assignment	
	else if (!el.bIsValid())
	{ 
		Group groups[] = gb.groups();
		for (int i=0;i<groups.length();i++) 
		{ 
			if (groups[i].namePart(1).length()>0)
			{ 
				Group gr = groups[i];
				sFloorName = gr.namePart(1);
				grFloor=Group (gr.namePart(0) +"\\" + gr.namePart(1));
				if (grFloor.collectEntities(true,Element(),_kModelSpace).length()>0)
					break;
			}  
		}
	}

// collect floor elements
	Element elFloor[0];
	Entity entFloor[] = grFloor.collectEntities(true,Element(),_kModelSpace);
	for (int i=0;i<entFloor.length();i++)
		elFloor.append((Element)entFloor[i]);	


// get the planeprofile of the floor level
	PlaneProfile ppFloor(CoordSys(_PtW,_XW,_YW,_ZW));
	PLine plOutlines[0];
	for (int i=0;i<elFloor.length();i++)
	{	
		Element _el=elFloor[i];
		if (nDisplayMode == 0 && _el != el)continue;
		PLine pl;
		if (_el.bIsKindOf(ElementWall())) 
			pl= _el.plOutlineWall();		
		else if (_el.bIsKindOf(ElementRoof())) 
		{
			pl= _el.plEnvelope();
			pl.projectPointsToPlane(Plane(_PtW, _ZW),_ZW);
		}
		else if (_el.bIsKindOf(ERoofPlane())) 
		{
			ERoofPlane erp =(ERoofPlane)_el;
			pl= erp.plEnvelope();
			pl.projectPointsToPlane(Plane(_PtW, _ZW),_ZW);
			//pl.vis(i);
		}
		
		if (nDisplayMode == 2) 
			plOutlines.append(pl);
		ppFloor.joinRing(pl,_kAdd);
		pl.vis(i);
	}
	ppFloor.vis(6);

// get floor extents
	LineSeg segFloor = ppFloor.extentInDir(_XW);
	double dXFloor = abs(_XW.dotProduct(segFloor.ptStart()-segFloor.ptEnd()));
	double dYFloor = abs(_YW.dotProduct(segFloor.ptStart()-segFloor.ptEnd()));	

// the scale factor
	double dScale=1, dScaleX=1, dScaleY=1;
	if(dXFloor>0) dScaleX = dXView/dXFloor;
	if(dYFloor>0) dScaleY = dYView/dYFloor;
	if (dScaleX<dScaleY)dScale=dScaleX;
	else dScale=dScaleY;

// transformation
	CoordSys cs;
	cs.setToAlignCoordSys(segFloor.ptMid(),_XW, _YW, _ZW,ptCenView,_XW*dScale,_YW*dScale, _ZW);


// the display
	Display dp(nColor);
	//dp.dimStyle(sDimStyle);
	dp.textHeight(U(100));		

// draw the floor plan
	ppFloor.transformBy(cs);	
	dp.draw(ppFloor);
	for (int i=0;i<plOutlines.length();i++) 
	{
		PLine pl = plOutlines[i];
		pl.transformBy(cs);
		dp.draw(pl); 
	}

// draw wall icon
	if (el.bIsValid() && el.bIsKindOf(ElementWall()))
	{ 
		dp.color(1);
		ElementWall elw = (ElementWall)el;
		Vector3d vecX = elw.vecX();
		Vector3d vecY = elw.vecY();
		Vector3d vecZ = elw.vecZ();
		
		Point3d pt = elw.ptArrow();

		PLine plArrow(vecY);
		plArrow.addVertex(pt);
		plArrow.addVertex(pt-(vecX-vecZ)*dSize);
		plArrow.addVertex(pt-(vecX)*.1* dSize+ vecZ*.8*dSize);
		plArrow.addVertex(pt-(vecX)*.1* dSize + vecZ*2*dSize);
		plArrow.addVertex(pt+(vecX)*.1* dSize + vecZ*2*dSize);
		plArrow.addVertex(pt+(vecX)*.1* dSize + vecZ*2*dSize);
		plArrow.addVertex(pt+(vecX)*.1* dSize+ vecZ*.8*dSize);
		plArrow.addVertex(pt+(vecX+vecZ)*dSize);
		plArrow.close();
		plArrow.transformBy(cs);
		dp.draw(PlaneProfile(plArrow),_kDrawFilled);		
	}

// draw shadow of defining entity
	if (gb.bIsValid())
	{
		PlaneProfile ppGb= gb.realBody().shadowProfile(Plane(_PtW,_ZW));
		ppGb.transformBy(cs);
		dp.color(32);		
		dp.draw(ppGb,_kDrawFilled);
	}


// draw description
	String sTxt;
	if (sDescr!="") 
	{
		sTxt = T(sDescr);
		if (sTxt.length()>0 && sFloorName.length()>0)
			sTxt+=" " + sFloorName;	
	}
	dp.color(nColorDescr);
	dp.draw(sTxt , _Pt0, _XW, _YW, 1,0);
	

// SETUP
	if (sdv.bIsValid() && !gb.bIsValid())
	{ 
		dp.draw(scriptName(), _Pt0, _XW, _YW, 1, 0);
		return;
	}
	else if (!gb.bIsValid())
	{ 
		reportMessage("\n" + scriptName() + ": " +T("|unexpected error.|"));
		return;
		
	}
// debug	
	else if (!sdv.bIsValid())
	{ 
		reportMessage("\n" + scriptName() + ": " +"!sdv.bIsValid())");
		ms2ps = gb.coordSys();
		dp.draw(scriptName(), _Pt0, _XW, _YW, 1, 0);
	}	

	
	
	
	
	
	
	
	
	
#End
#BeginThumbnail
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
3<36]E!"Q!:.,*2.G`JQ10!__V?\`
`

#End