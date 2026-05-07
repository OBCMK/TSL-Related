#Version 8
#BeginDescription
#Versions:
3.3 30.01.2024 HSB-21190: in mapX add flag to force reference side or opposite side for panels 
3.2 19.12.2023 HSB-20887: For option "from mapX" keep the Y orientation when flipping 
3.1 14.07.2023 20230714: Fix Orientation for beams 
Version 3.0 15.02.2023 HSB-17956 Portrait orientation of metalpart collection entities fixed , Author Thorsten Huck
2.9 06.12.2022 HSB-17274: add option {from MapX} for the "Panel Face Alignment"
Version 2.8 21.10.2022 HSB-16291 setup appearance made less dominant
Version 2.7 03.05.2022 HSB-15400 option 'unchanged' will auto rotate wall alike panels to show them upright in front view
version  value="2.6" date="06nov2020" author="thorsten.huck@hsbcad.com"> HSB-9621 this tool controls a potential protection area for tagging

version  value="2.5" date="07feb19" author="thorsten.huck@hsbcad.com"
shopdrawing alignment tries to match plan view alignment
new options face alignment of CLT panels: support of face alignment based on quality and association
target coordinate system aligns with positive world UCS

new property to align views according to surface qualities of panels
view data is written to the entCollector submapX to enable cummunication between block space and ruleset tsls 


This TSL detects the optimal view direction of an entity and overrides the view
direction of selected viewports. The landscape or portrait orientation is applied to the 
first viewport selected. All the other viewports follow that same transformation.










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL detects the optimal view direction of an entity and overrides the view
/// direction of selected viewports. If an ecs marker is associated with the MassGroup entity 
/// the ECS of the marker is used to set the view directions (metalparts and massgroups only).
/// The first ShopDrawView selected determines the mapping of the entity coordinate system to
/// the view coordinate system. All the other ShopDrawViews follow that same mapping.
/// </summary>

/// <summary Lang=de>
/// Dieses TSL erkennt die optimale Ausrichtung eines Objektes für ein oder mehrere Ansichtsfenster 
/// und übersteuert die Eigenschaft der Ansichtsrichtung eines Ansichtsfensters.
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to at least one multipage viewport.
/// </insert>
// #Versions
// 3.3 30.01.2024 HSB-21190: in mapX add flag to force reference side or opposite side for panels Author: Marsel Nakuci
// 3.2 19.12.2023 HSB-20887: For option "from mapX" keep the Y orientation when flipping Author: Marsel Nakuci
// 3.1 14.07.2023 20230714: Fix Orientation for beams Author: Marsel Nakuci
// 3.0 15.02.2023 HSB-17956 Portrait orientation of metalpart collection entities fixed , Author Thorsten Huck
// 2.9 06.12.2022 HSB-17274: add option {from MapX} for the "Panel Face Alignment" Author: Marsel Nakuci
// 2.8 21.10.2022 HSB-16291 setup appearance made less dominant , Author Thorsten Huck
// 2.7 03.05.2022 HSB-15400 option 'unchanged' will auto rotate wall alike panels to show them upright in front view , Author Thorsten Huck
///<version  value="2.6" date="06nov2020" author="thorsten.huck@hsbcad.com"> HSB-9621 this tool controls a potential protection area for tagging </version>
///<version  value="2.5" date="07feb19" author="thorsten.huck@hsbcad.com"> shopdrawing alignment tries to match plan view alignment </version>
///<version  value="2.4" date="06feb19" author="thorsten.huck@hsbcad.com"> new options face alignment of CLT panels: support of face alignment based on quality and association </version>
///<version  value="2.3" date="30apr18" author="thorsten.huck@hsbcad.com"> target coordinate system aligns with positive world UCS </version>
///<version  value="2.2" date="20sept16" author="thorsten.huck@hsbcad.com"> new property to align views according to surface qualities of panels </version>
///<version  value="2.1" date="26apr16" author="thorsten.huck@hsbcad.com"> view data is written to the entCollector submapX to enable cummunication between block space and ruleset tsls </version>
///<version  value="2.0" date="27mar13" author="th@hsbCAD.de"> A view can be rotated by a given angle as postprocess to the optimization. Use the notes in the advanced tab of properties to enter the rotation angle</version>
///<version  value="1.9" date="7dec12" author="kr">For sips drawn in XY plane, the orientation in plan view corresponds with front</version>
///<version  value="1.8" date="17oct12" author="kr">With the introduction of top and bottom back convention, the alignment correction is improved to work for both front and back as main views.</version>
///<version  value="1.7" date="23aug12" author="th">If the view is flipped to the ecs make sure the cs is valid, postfix of 1.6 </version>
///<version  value="1.6" date="17oct11" author="kr">Choose the proper + or - vecX and vecY, aligned with the entity its cs </version>
///<version  value="1.5" date="10oct11" author="th">Remove view bugfix</version>
///<version  value="1.4" date="10oct11" author="kr"></version>
///<version  value="1.3" date="7oct11" author="kr"></version>
///<version  value="1.2" date="16sept11" author="th"></version>
///<version  value="1.1" date="16sept11" author="th">ECS marker added, requires 17.1.22 or higher </version>
///<version  value="1.0" date="8sept11" author="th">Initial version </version>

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
	
	_ThisInst.setSequenceNumber(-100000); // make sure this script is execuzed first
//end constants//endregion
	
	String sAlignments[] = {T("|Landscape|")+" " +T("|2D|"),T("|Portrait|")+" " +T("|2D|"),T("|Landscape|")+" " +T("|3D|"),T("|Portrait|")+" " +T("|3D|")};
	PropString sAlignment(0,sAlignments,T("|Alignment|"));
	sAlignment.setDescription(T("|Controls the alignment of the view|"));
	
	category = T("|Panel|");
	String sFaceAlignmentName=T("|Panel Face Alignment|");	
	String kHigherQuality = T("|Higher Quality|"), kLowerQuality = T("|Lower Quality|");
	String sFaceAlignments[] = {T("|Unchanged|"), kHigherQuality, kLowerQuality, 
		kHigherQuality+T(" (|Walls|)"), kLowerQuality+T(" (|Walls|)"), 
		kHigherQuality+T(" (|Roof/Floor|)"), kLowerQuality+T(" (|Roof/Floor|)"),T("|from MapX|")};
	PropString sFaceAlignment(4, sFaceAlignments, sFaceAlignmentName,1);						// 6
	sFaceAlignment.setDescription(T("|Defines the main view alignment of a panel in dependency of its surface quality.|") + " " + T("|Only applicable for panels.|"));
	sFaceAlignment.setCategory(category);
	
	category = T("|Display|");
	PropString sDescr(3,"",T("|Description|"));
	sDescr.setCategory(category);
	PropInt nColor (0,0,T("|Color|"));
	nColor.setCategory(category);
	PropDouble dTxtH(1,U(20),T("|Text Height|"));
	dTxtH.setCategory(category);
	PropString sDimStyle(2,_DimStyles,T("|Dimstyle|"));
	sDimStyle.setCategory(category);
	
//Insert
	if( _bOnInsert )
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		PrEntity ssE(T("|Select a set of shopdraw views|"), ShopDrawView());
		if (ssE.go()) {
			_Entity = ssE.set();
		}
		_Pt0 = getPoint();
		return;
	}
	
	if ( _Entity.length() == 0 ){ eraseInstance(); return;}
	if (bDebug) 
		reportMessage("\nTsl execution: " +scriptName() + ": " + _kExecuteKey + " - " + _bOnGenerateShopDrawing );
	
// readable conditions
	int nAlignment= sAlignments.find(sAlignment,0);
	int bIsLandScape =  (nAlignment == 0 || nAlignment == 2);
	int bIs3D =  (nAlignment == 2 || nAlignment == 3);
	
// add triggers
	String sTrigger[] = {T("|Add View|"),T("|Remove View|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	
	
// trigger 0: add view
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
		PrEntity ssE(T("|Select a set of shopdraw views|"), ShopDrawView());
		if (ssE.go()) {
			Entity arNew[] = ssE.set();
			for (int e=0; e<arNew.length(); e++) {
				ShopDrawView sdv = (ShopDrawView)arNew[e];
				if (!sdv.bIsValid()) continue;	
				if (_Entity.find(sdv)<0)
					_Entity.append(sdv);
			}
		}
	}
// trigger 1: remove view
	if (_bOnRecalc && _kExecuteKey==sTrigger[1])
	{
		ShopDrawView sdv = getShopDrawView();
		int n=_Entity.find(sdv);
		if (n>-1)
			_Entity.removeAt(n);
	}
	
/*
// trigger 2: add map
	String sTriggerRot=T("|Rotate|");
	addRecalcTrigger(_kContext, sTriggerRot);	
	if (_bOnRecalc && _kExecuteKey==sTriggerRot)
	{
		ShopDrawView sdv = getShopDrawView();
		int n=_Entity.find(sdv);
		if (n>-1)
		{
			Map mapRot;
			mapRot.setString("horse","uaah");
			_Map.setMap("barn_"+sdv.handle(), mapRot);
		}
	}
	*/
	
	
// draw, but only if not during shopdraw generation
	if (_bOnGenerateShopDrawing!=TRUE) 
	{ 
		_ThisInst.setTransparency(50);
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		dp.textHeight(dTxtH);		
		if (sDescr!="") 
			dp.draw(sDescr, _Pt0, _XW, _YW, 1,0);	
	
	
		// display in normal block mode
		if (sDescr=="") 
			dp.draw(T("|No Description|"), _Pt0, _XW, _YW, 1,0);
		//dp.color(12);
		//dp.textHeight(U(40));
		dp.draw(scriptName() + ": " + sAlignment, _Pt0, _XU, _YU, 1,-3,_kDevice );
		dp.draw(T("|This TSL overrides the view direction|"), _Pt0, _XU, _YU, 1,-6,_kDevice );
		dp.draw(T("|and defines an optional description of the view.|"), _Pt0, _XU, _YU, 1,-9,_kDevice );	

		CoordSys cs();
		for (int e=0; e<_Entity.length(); e++) 
		{
			ShopDrawView sdvThis = (ShopDrawView)_Entity[e];
			if (!sdvThis .bIsValid())	{continue;}	
			
			
		//region Get bounds of viewports		
			PlaneProfile pp(cs);
			Point3d pts[] = sdvThis.gripPoints();
			Point3d ptCen= sdvThis.coordSys().ptOrg();
			double dX = U(1000), dY =dX; // something			
			for (int i=0;i<2;i++) 
			{ 
				Vector3d vec = i == 0 ? _XW : _YW;
				pts = Line(_Pt0, vec).orderPoints(pts);
				if (pts.length()>0)	
				{
					double dd = vec.dotProduct(pts.last() - pts.first());
					if (i == 0)dX = dd;
					else dY = dd;
				}
				 
			}//next i
			
			PLine pl;
			Vector3d vec = .5 * (_XW * dX + _YW * dY);
			pl.createRectangle(LineSeg(ptCen - vec, ptCen + vec), _XW, _YW);
			pp.joinRing(pl, _kAdd);		
			pp.extentInDir(_XW).vis(1);					
		//endregion 			
			
			Point3d pt1, pt2, pt3, pt4;
			pt1 = _Pt0;
			pt4 = pp.closestPointTo(pt1);//sdvThis.coordSys().ptOrg();
			Point3d ptMid = (pt1 + pt4) / 2;	ptMid.vis(6);
			
			{ 
				Vector3d vec = ptMid - pt4; 
				double d = vec.length();
				vec.normalize();
				pt3 = pt4 + vec * .5 * d;
			}
			
			pt2 = pt1-_YW*_YW.dotProduct(pt1-ptMid);
			//pt3 = pt4-_YW*_YW.dotProduct(pt4-ptMid);		
			dp.draw(PLine(pt1,pt2,pt3,pt4));
			
		// draw node
			PLine plCir; plCir.createCircle(pt4, _ZW, U(5));
			plCir.convertToLineApprox(dEps);
			dp.draw(plCir);
			dp.draw(PlaneProfile(plCir), _kDrawFilled, 50);
			
			String sd = sdvThis.handle();
		
		/*	
		// draw rotation angle if set
			
			if (_Map.hasMap("barn_"+sdvThis.handle()))
			
			{
				Map mapRot = _Map.getMap("barn_"+sdvThis.handle());
				String s = mapRot.getString("horse");
				dp.draw(T("|Horse View will be rotated by|") + " " + s + "°",pt4,_XW,_YW,0,0);
			}
			*/
			
		
		// draw rotation angle if set
			if (_Entity[e].notes()!="")
			{
				Map mapRot = _Map.getMap(sdvThis.handle());
				double dAngle = _Entity[e].notes().atof();
				dp.draw(T("|View will be rotated by|") + " " + dAngle + "°",pt4,_XW,_YW,0,2);
				dp.draw(T("|Enter rotation degrees in properties->advanced->notes|"),pt4,_XW,_YW,0,-2);
				
			}
		}
	}
		
// add shopdraw event
	addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );
	
// on generate shopdrawing
	if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet ) 
	{
	// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
	// find the entity. Use the first ShopDrawView to define entity and mapping
		Entity entDefine;
		CoordSys ms2ps, ps2ms;
		CoordSys csView; // view coordinate system already transformed to model space
		{
			// use the first entity / ShopDrawView for defining the show set from the define set.
			// Take also the first ShopDrawView to define the original entity reference coordsys to align for.
			ShopDrawView sdv0 = (ShopDrawView)_Entity[0];
			if (!sdv0.bIsValid())
			{
				reportMessage("\nError in "+scriptName()+": first entity is not a ShopDrawView.");
				return;
			}
				
			int nIndFound = ViewData().findDataForViewport(arViewData, sdv0);// find the viewData for my view
			if (bDebug) 
				reportMessage("\nTsl execution: " +scriptName() + ": " + " nIndFound: " + nIndFound );

			if (nIndFound>=0) 
			{ 
			// my entView its viewdata is found at index nIndFound
				ViewData vwData = arViewData[nIndFound];
				Entity ents[] = vwData.showSetDefineEntities();
				if (ents.length()==1) // in case there is only one entity
				{
					entDefine = ents[0];
					//reportMessage("\n" + scriptName() + entDefine.typeDxfName());
				}
					
			// matrices
				ms2ps = vwData.coordSys();
				ps2ms = ms2ps;
				ps2ms.invert();
								
			// use the orientation of the ShopDrawView to be able to support rotated viewports
				csView = sdv0.coordSys();
				
			// transform from PS to model
				csView.transformBy(ps2ms); // these are the vectors that are currently in action, if nothing is changed
			}
		}
		if (!entDefine.bIsValid()) 
		{
			reportMessage("\nError in "+scriptName()+": no define set entity found.");
			return;
		}
		
				
	// original coordsys of view
		Vector3d vecXO = csView.vecX();
		Vector3d vecYO = csView.vecY();
		Vector3d vecZO = csView.vecZ();
		
	// coordinate system of view to be modified
		Vector3d vecXN = csView.vecX();
		Vector3d vecYN = csView.vecY();
		Vector3d vecZN = csView.vecZ();
		
	// the defining entity is expected to have a solid
		Body bd;
		Sip sip = (Sip)entDefine;
		GenBeam gb = (GenBeam)entDefine;
		Beam bm=(Beam)entDefine;
		MassGroup mg = (MassGroup)entDefine;
		MassElement me = (MassElement)entDefine;
		TslInst tsl = (TslInst)entDefine;
		Element el = (Element)entDefine;
		MasterPanel master = (MasterPanel)entDefine;
		ChildPanel child = (ChildPanel)entDefine;
		MetalPartCollectionEnt ce = (MetalPartCollectionEnt)entDefine;
		
		Entity entsContainer[0];
		int bIsBeamEntDefine;
		int bXySwaped;
	// define coordinate system of entity to choose between + and - vecX and vecY
		CoordSys csEntPlus;
		int bCsEntPlusSet = false; // if set to true, take csEntPlus into account
		if (sip.bIsValid())
		{
			csEntPlus = CoordSys(sip.ptCen(), sip.vecX(), sip.vecY(), sip.vecZ());
			bCsEntPlusSet = true;
		}
		else if (gb.bIsValid())
		{
			csEntPlus = CoordSys(gb.ptCen(), gb.vecX(), gb.vecY(), gb.vecZ());
			bCsEntPlusSet = true;
			if(bm.bIsValid())
				bIsBeamEntDefine=true;
			
		}
		else if (mg.bIsValid())
		{
			csEntPlus = mg.coordSys();
			bCsEntPlusSet =true;
			entsContainer = mg.entity();
		}
		else if (tsl.bIsValid())
		{
			csEntPlus = tsl.coordSys();
			bCsEntPlusSet =true;
		}
		else if (me.bIsValid())
		{
			csEntPlus = me.coordSys();
			bCsEntPlusSet =true;
		}
		else if (el.bIsValid())
		{
			csEntPlus = el.coordSys();
			bCsEntPlusSet =true;
		}
		else if (master.bIsValid())
		{
			csEntPlus = master.coordSys();
			bCsEntPlusSet =true;
		}
		else if (child.bIsValid())
		{
			csEntPlus = child.coordSys();
			bCsEntPlusSet =true;
		}
		
		if (ce.bIsValid())
		{
			csEntPlus = ce.coordSys();
			bCsEntPlusSet =true;
			
			String def = ce.definition();
			MetalPartCollectionDef cd (def);
			
			int bHasMassElement;
			entsContainer = cd.entity();			
			for (int j=0;j<entsContainer.length();j++) 
			{ 
				MassElement me = (MassElement)entsContainer[j];
				MassGroup mg = (MassGroup)entsContainer[j];			
				if (me.bIsValid() || mg.bIsValid())
					bHasMassElement = true;				 
			}//next j			
			if (bHasMassElement)
				bd = entDefine.realBody();
			else
			{ 
				GenBeam gbs[] = cd.genBeam();			
				Body bdc;
				for (int j=0;j<gbs.length();j++) 
				{ 
					Body bd = gbs[j].envelopeBody(true, true); 
					bd.transformBy(csEntPlus);	//bd.vis(3);
					bdc.combine(bd);					 
				}//next j
	
				if (bdc.isNull())
					bd = entDefine.realBody();
				else
					bd = bdc;				
			}			
		}
		else
		{ 
			bd= entDefine.realBody();	
		}
		if (bd.isNull())	
		{
			reportMessage("\n"+scriptName()+": defining entity does not represent a solid.");
			return;
		}			
		
	// For entities like MassGroup or collectionEntity we might want to redefine the coordinate system because
	// the default one might not be aligned properly.
		if (mg.bIsValid() || ce.bIsValid())
		{
			CoordSys csEntO;
			
			if (mg.bIsValid())
				csEntO = mg.coordSys();
			else if (ce.bIsValid())
				csEntO = ce.coordSys();
				
			CoordSys csEntN;
			int bNeedEcsOverride = false;

		// collect potential ecs marker from the container
			for (int i=0;i<entsContainer.length();i++)	
			{
				EcsMarker ecs = (EcsMarker)entsContainer[i];
				if (ecs.bIsValid())
				{
					//reportMessage("\n" + scriptName() + " ecs found " + ecs.coordSys() + " vs \n" + csEntO);
					csEntN = ecs.coordSys();
					
					if (ce.bIsValid()) // transform from world (definition) to the entity
						csEntN.transformBy(csEntO);
					bNeedEcsOverride = true;
					break;
				}				
				TslInst tsl = (TslInst) entsContainer[i];
				if (tsl.bIsValid() && tsl.map().getInt("isTslEcsMarker")== true)
				{
					csEntN = tsl.coordSys();
					bNeedEcsOverride = true;
					break;
				}	
			}
			
			if (bNeedEcsOverride) 
			{
				
				// orient the vecXN, vecYN, vecZN into the new coordsys
				CoordSys csEcsCorrection;
				csEcsCorrection.setToAlignCoordSys(Point3d(0,0,0), csEntO.vecX(),  csEntO.vecY(),  csEntO.vecZ(),
													Point3d(0,0,0), csEntN.vecX(),  csEntN.vecY(),  csEntN.vecZ());
				
				// now apply the same mapping to vectors
				vecXN.transformBy(csEcsCorrection);
				vecYN.transformBy(csEcsCorrection);
				vecZN.transformBy(csEcsCorrection);
				
				// also apply to csEntPlus 
				csEntPlus.transformBy(csEcsCorrection);
			}
		}
		
		if (bDebug) 
			reportMessage("\n"+scriptName()+": ecs" +"\n   vecXN=" + vecXN+"\n   vecYN=" + vecYN+"\n   vecZN=" + vecZN);
		
		// from version 1.9 on
		int bAllowEcsSipRedefine;// = true;
		if (bAllowEcsSipRedefine && sip.bIsValid())
		{
			if (bDebug) 
				reportMessage("\n"+scriptName()+": ecs" +"\n   csEntPlusX=" + csEntPlus.vecX()+"\n   csEntPlusY=" + 
					csEntPlus.vecY()+"\n   csEntPlusZ=" + csEntPlus.vecZ());

			// if sip is horizontal, either from a floor, or from converting from solid
			if (csEntPlus.vecZ().isParallelTo(_ZW)) 
			{
				// if coordinate system is aligned with world x or world y
				if (csEntPlus.vecX().isParallelTo(_XW) || csEntPlus.vecX().isParallelTo(_YW))
				{
					
					// Change the coordsys of the Sip that it ends up drawn as in world 
					CoordSys csEntO = csEntPlus;
					CoordSys csEntN = CoordSys(csEntPlus.ptOrg(), _YW, -_XW, _ZW);
					
					// orient the vecXN, vecYN, vecZN into the new coordsys
					CoordSys csEcsCorrection;
					csEcsCorrection.setToAlignCoordSys(Point3d(0,0,0), csEntO.vecX(),  csEntO.vecY(),  csEntO.vecZ(),
														Point3d(0,0,0), csEntN.vecX(),  csEntN.vecY(),  csEntN.vecZ());
					
					// now apply the same mapping to vectors
					vecXN.transformBy(csEcsCorrection);
					vecYN.transformBy(csEcsCorrection);
					vecZN.transformBy(csEcsCorrection);
					
					// also apply to csEntPlus 
					csEntPlus.transformBy(csEcsCorrection);
					
					// overwrite the 
					bCsEntPlusSet = FALSE;
					
					if (bDebug) 
						reportMessage("\n"+scriptName()+": ecs sip corrected" +"\n   vecXN=" + vecXN+"\n   vecYN=" + vecYN+"\n   vecZN=" + vecZN);

				}
			}
		}

	
	// get the extents of the entity in its own coordinate system								
	// collect the bounds
		double dX = 0, dY = 0, dZ = 0;
		Point3d ptExt[0];
		ptExt = bd.extremeVertices(vecXN);
		if (ptExt.length()>1)	dX = abs(vecXN.dotProduct(ptExt[0]-ptExt[1]));
		ptExt = bd.extremeVertices(vecYN);
		if (ptExt.length()>1)	dY = abs(vecYN.dotProduct(ptExt[0]-ptExt[1]));
		
		if (bIs3D) { // dZ only needed in 3D
			ptExt = bd.extremeVertices(vecZN);
			if (ptExt.length()>1)	dZ = abs(vecZN.dotProduct(ptExt[0]-ptExt[1]));
		}

		
		if (bDebug) 
			reportMessage("\n" +scriptName() + " original dimensions: (" + dX + ", " + dY +", " + dZ + ")" );

		
	// change the orientation of the entities coordsys
		if (bIs3D) 
		{ // make sure the dZ becomes the smallest
			if (dZ>dY || dZ>dX) 
			{
				
				
				Vector3d vxTmp = vecZN;
				vecZN = vecYN;
				vecYN = vecXN;
				vecXN= vxTmp;
				double dTmp = dZ;
				dZ = dY;
				dY = dX;
				dX = dTmp;
			}
			if (dZ>dY) 
			{
				Vector3d vxTmp = vecZN;
				vecZN = vecYN;
				vecYN = vecXN;
				vecXN= vxTmp;
				double dTmp = dZ;
				dZ = dY;
				dY = dX;
				dX = dTmp;
			}
		}
		
		if (bIsLandScape) 
		{
			if (dX<dY) {
				Vector3d vxTmp = vecXN;
				vecXN = -vecYN;
				vecYN = vxTmp;
				double dTmp = dX;
				dX = dY;
				dY = dTmp;
				bXySwaped=true;
			}
		}
		else 
		{ // portrait
			if (dX>dY || bIsBeamEntDefine) 
			{
				// If beam keep orientation in X
				Vector3d vxTmp=vecXN;
				vecXN=-vecYN;
				vecYN=vxTmp;
				
//				vecXN = vecYN;
//				vecYN = -vxTmp;
				
				double dTmp=dX;
				dX=dY;
				dY=dTmp;
				bXySwaped=true;			
			}
		}

		if (bDebug) 
		{
			reportMessage("\n" +scriptName() + " after modify dimensions: (" + dX + ", " + dY +", " + dZ + ")" );
			reportMessage("\n"+scriptName()+": ecs" +"\n   vecXN=" + vecXN+"\n   vecYN=" + vecYN+"\n   vecZN=" + vecZN);
		}
			
	// Lets take the correct positive directions for vecX and vecY
		if (bCsEntPlusSet)
		{
			int nVer = 8;
			if (nVer <= 6) 
			{ // prior to version 1.7
				if (csEntPlus.vecX().isParallelTo(vecXN)) 
				{ // vecX is horizontal
					if (csEntPlus.vecX().dotProduct(vecXN)<0) { // make sure vecXN is aligned with vecX
						vecXN = -vecXN;
						vecYN = -vecYN;
					}
				}
				if (csEntPlus.vecY().isParallelTo(vecXN)) 
				{ // vecY is horizontal, so vecX is vertical
					if (csEntPlus.vecY().dotProduct(vecXN)>0) { // make sure vecXN is aligned with -vecY
						vecXN = -vecXN;
						vecYN = -vecYN;
					}
				}
			}
			else if (nVer == 7) 
			{ // for version 1.7
				if (csEntPlus.vecX().isParallelTo(vecXN)) { // vecX is horizontal
					if (csEntPlus.vecX().dotProduct(vecXN)<0) { // make sure it is a valid cs
						//vecXN = -vecXN;
						vecYN = vecXN.crossProduct(-vecZN);
					}
				}
				if (csEntPlus.vecY().isParallelTo(vecXN)) { // vecY is horizontal, so vecX is vertical
					if (csEntPlus.vecY().dotProduct(vecXN)>0) { // make sure it is a valid cs
						//vecXN = -vecXN;					
						vecYN = vecXN.crossProduct(-vecZN);
					}
				}
			}
			else 
			{ // from version 1.8 on
			
				Vector3d vecEnt = csEntPlus.vecX(); // vecX
				
				if (vecEnt.isParallelTo(vecXN) && vecEnt.isParallelTo(vecXO)) // vecEnt is and was horizontal
				{ 
				// make sure vecXN stays in same direction as vecXO
					if (vecEnt.dotProduct(vecXN) * vecEnt.dotProduct(vecXO) < 0) 
					{
						vecXN = -vecXN;
						vecYN = -vecYN;
					}
				}

				vecEnt = csEntPlus.vecY(); // vecY
				if (vecEnt.isParallelTo(vecXN) && vecEnt.isParallelTo(vecXO)) // vecEnt is and was horizontal
				{ 
				// make sure vecXN stays in same direction as vecXO
					if (vecEnt.dotProduct(vecXN) * vecEnt.dotProduct(vecXO) < 0) 
					{
						vecXN = -vecXN;
						vecYN = -vecYN;
					}
				}
				vecEnt = csEntPlus.vecZ(); // vecZ
				if (vecEnt.isParallelTo(vecXN) && vecEnt.isParallelTo(vecXO))  // vecEnt is and was horizontal
				{
				// make sure vecXN stays in same direction as vecXO
					if (vecEnt.dotProduct(vecXN) * vecEnt.dotProduct(vecXO) < 0) 
					{
						vecXN = -vecXN;
						vecYN = -vecYN;
					}
				}
			}
		}
		
		if (bDebug) 
		{
			reportMessage("\n" +scriptName() + " after modify bCsEntPlusSet: (" + dX + ", " + dY +", " + dZ + ")" );
			reportMessage("\n"+scriptName()+": ecs" +"\n   vecXN=" + vecXN+"\n   vecYN=" + vecYN+"\n   vecZN=" + vecZN);
		}

	// quality alignment in case of sip	
	// perform surface quality check: in dependency of the corresponding property the z-view will be aligned accordingly	
		int nFaceAlignment = sFaceAlignments.find(sFaceAlignment);
		// 0 = unchanged, 
		// 1 = higher quality , 2= lower quality
		// 3 = walls higher quality , 4= walls lower quality
		// 5 = roof/ floor higher quality , 6= roof/ floor lower quality
		// 7 = from MapX of the defining entity; if mapX("ViewOrientation") with flag int ("FlipViewOrientation") found
		// then the vieworientation will be flipped
		if (sip.bIsValid() )//HSB-15400 && (nFaceAlignment>0)
		{
			if(bDebug)reportMessage("\nTesting SIP qualities...");
			
		// get association
			//String sAssociations[] = {"Wall","Roof/Floor"};
			int bIsFloor;
		// get association from CLTData	
			Map mapX = sip.subMapX("CLTDATA");
			Map mapAssoc = sip.subMap("ExtendedProperties");
			if (mapX.hasInt("Association"))
				bIsFloor = mapX.getInt("Association") == 1;
		// Legacy	
			else if (mapAssoc.hasInt("IsFloor"))
				bIsFloor = mapAssoc.getInt("IsFloor") == 1;
			else
				bIsFloor = !sip.vecZ().isPerpendicularTo(_ZW);	
			
			int bHigherQuality = nFaceAlignment % 2 == 1;
			int bAssocMatch = true; // adjustment for any association type
			if (bIsFloor && (nFaceAlignment == 3 || nFaceAlignment == 4))
			{
				if (bDebug)reportMessage("\n3-4");
				bAssocMatch = false;	
			}
			else if (!bIsFloor && (nFaceAlignment == 5 || nFaceAlignment == 6))
			{
				if (bDebug)reportMessage("\n5-6");
				bAssocMatch = false;
			}
			

			
		// get surface quality
			String styleName = sip.style();
			SipStyle style(styleName);
			String entries[2];
			int qualities[0];
			entries[0]=style.surfaceQualityTop();
			if (sip.surfaceQualityOverrideTop()!="")	entries[0] = sip.surfaceQualityOverrideTop();
			entries[1]=style.surfaceQualityBottom();
			if (sip.surfaceQualityOverrideBottom()!="")	entries[1] = sip.surfaceQualityOverrideBottom();
	
			qualities.append(SurfaceQualityStyle(entries[0]).quality());
			qualities.append(SurfaceQualityStyle(entries[1]).quality());
			
			if (bDebug)		reportMessage("\n		panel " + sip.posnum() + " has " + (bAssocMatch ? "" : "not ") + " an association match, higher quality " + (bHigherQuality ? "" : "not ") + "requested");
			
		// Version 2.4 face alignment extended	
		// flip if face alignment does not match
			if (nFaceAlignment !=0 && bAssocMatch &&  // //HSB-15400 nFaceAlignment !=0
				((bHigherQuality && qualities[0]<qualities[1]) || 
				(!bHigherQuality && qualities[0]>qualities[1])))// higher or lower quality on top face
			{
				entries.swap(0,1);			
				qualities.swap(0,1);		
				
				vecYN*=-1;
				vecZN*=-1;
				
				if(bDebug)reportMessage("\n		flipping " +sFaceAlignment);//
				//+ "\n"+"\nvecXN: " + vecXN + "\nvecYN " + vecYN + "\nvecZN " + vecZN);	
			}
			else if (bDebug)reportMessage("\n	panel " + sip.posnum() + " flipping refused");

		// keep horizontal floor alignment
			if (bIsFloor && !vecXN.isParallelTo(_ZW) && vecXN.dotProduct(_XW)<0)
			{ 
				
				vecXN *= -1;
				vecYN *= -1;
			}
		// keep wall alignment (vecY codirectional to _ZW or codirectional to _YW if flattend to XY plane)			
			else if (!bIsFloor && bAssocMatch)
			{ 
			// aligned in model as a wall	
				if (sip.vecZ().isPerpendicularTo(_ZW) && vecYN.dotProduct(_ZW)<0)
				{ 
					vecXN *= -1;
					vecYN *= -1;
					if (bDebug)reportMessage("\n	adjusting wall alikes");
				}	
			// aligned wall flattened to XY-World	
				else if (sip.vecZ().isParallelTo(_ZW) && vecYN.dotProduct(_YW)<0)
				{ 
					vecXN *= -1;
					vecYN *= -1;
					if (bDebug)reportMessage("\n	adjusting plan wall alikes");
				}				
			}	
			if(nFaceAlignment==7)
			{ 
			// get the flip from the mapX
				Map mapXviewOrientation=entDefine.subMapX("ViewOrientation");
				if(mapXviewOrientation.hasInt("FlipViewOrientation") || 
					mapXviewOrientation.hasInt("Reference"))
				{ 
					if(mapXviewOrientation.hasInt("FlipViewOrientation"))
					{ 
						int nFlip=mapXviewOrientation.getInt("FlipViewOrientation");
						if(nFlip)
						{ 
							// keep the Y orientation
							vecXN *= -1;
	//						vecYN *= -1;
							vecZN *= -1;
						}
					}
					else if(mapXviewOrientation.hasInt("Reference"))
					{ 
						// HSB-21190
						int bReference=mapXviewOrientation.getInt("Reference");
						if(bReference)
						{ 
							// show reference view
							if(vecZN.dotProduct(csEntPlus.vecZ())>0)
							{ 
								// keep the Y orientation
								vecXN *= -1;
		//						vecYN *= -1;
								vecZN *= -1;
							}
						}
						else if(!bReference)
						{ 
							// show opposite view
							if(vecZN.dotProduct(csEntPlus.vecZ())<0)
							{ 
								// keep the Y orientation
								vecXN *= -1;
		//						vecYN *= -1;
								vecZN *= -1;
							}
						}
					}
				}
			}
		}	
		else if (ce.bIsValid())
		{ 
			CoordSys cse = ce.coordSys();
			if (vecYN.isParallelTo(cse.vecZ()) && !vecYN.isCodirectionalTo(cse.vecZ()))
			{ 
				
				vecXN*=-1;
				vecYN*=-1;				
			}		
			
		}
		else if (!vecXN.isParallelTo(_ZW) && vecXN.dotProduct(_XW)<0)
		{ 
			if(!bIsBeamEntDefine)
			{ 
				// 20230714: If not beam
				vecXN *= -1;
				vecYN *= -1;
			}
			else if(bIsBeamEntDefine && !bXySwaped)
			{ 
				// 20230714
				vecXN *= -1;
				vecYN *= -1;
			}
		}

	// align views
		for (int e=0; e<_Entity.length(); e++) 
		{
			ShopDrawView sdvThis = (ShopDrawView)_Entity[e];
			if (!sdvThis .bIsValid())
				continue;

		// get the view data of this viewport
			int nIndexView = ViewData().findDataForViewport(arViewData, sdvThis );// find the viewData for my view
			if (nIndexView <0)
			{
				reportMessage("\nError in "+scriptName()+": entity attached is not a ShopDrawView.");
				continue;
			}
			else if (bDebug) 
				reportMessage("\n	processing index" + nIndexView);

			ViewData vwData = arViewData[nIndexView ]; // my entView its viewdata is found at index nIndFound

		// matrices
			CoordSys ms2ps = vwData.coordSys();
			CoordSys ps2ms = ms2ps;
			ps2ms.invert();
			
		// take care of the ptView
			Point3d ptWView = vwData.ptCenPS();
			ptWView.transformBy(ps2ms);
			
		// use the orientation of the ShopDrawView to be able to support rotated viewports
			CoordSys csV = sdvThis.coordSys();
			
		// transform from PS to model
			csV.transformBy(ps2ms); // these are the vectors that are currently in action, if nothing is changed
			
//			reportMessage("\n"+scriptName()+" view: "+nIndexView +
//				"\n   vecXN=" + vecXN+ " csV.x: " + csV.vecX()+ 
//				"\n   vecYN=" + vecYN+ " csV.y: " + csV.vecY()+
//				"\n   vecZN=" + vecZN+ " csV.z: " + csV.vecZ());
		
			
		// do the view change from old to new coordsys
			if (1) {
				// find out what the mapping is from original coordsys to current view
				CoordSys csMapping;
				csMapping.setToAlignCoordSys(ptWView, vecXO, vecYO, vecZO,
												ptWView, vecXN, vecYN, vecZN);
				
				// now apply the same mapping to csV
				csV.transformBy(csMapping);
			}
			
		// postprocess view if it has a roation angle attached
				// draw rotation angle if set
			if (sdvThis.notes()!="" && sdvThis.notes().atof()!=0)
			{
				double dAngle =sdvThis.notes().atof();// mapRot.getDouble("angle");
				CoordSys csRot;
				csRot.setToRotation(dAngle,csV.vecZ(),ptWView);
				csV.transformBy(csRot);	
			}	
			

		// these are the vectors that are currently in action, if nothing is changed
			Vector3d vxView = csV.vecX(); 
			Vector3d vyView = csV.vecY(); 
			Vector3d vzView = csV.vecZ(); 
			vxView .normalize();		
			vyView .normalize();
			vzView .normalize();			

//reportMessage("\nID: "+vwData.viewUserId() +"\n   vxView=" + vxView+"\n   vyView=" + vyView+"\n   vzView=" + vzView);


		// Compose map for view to adjust the coordSys set for the view
			Map mpViewData;
			// add view identification
			String strViewHandle = sdvThis.handle();
			mpViewData.setString("ViewHandle",strViewHandle);
			// add a modified orientation of the view window
			mpViewData.setVector3d("vecXW",vxView);
			mpViewData.setVector3d("vecYW",vyView);
			mpViewData.setVector3d("vecZW",vzView);
			// add a modified location of the view window
			mpViewData.setPoint3d("ptOrgW",ptWView);


		// add view data
			mpViewData.setString("viewUserId",vwData.viewUserId());
			mpViewData.setDouble("dScale",vwData.dScale());

			String strViewData = "ViewData";
			_Map.appendMap(_kShopDrawViewDataShowSet + "\\" + strViewData + "[]" + "\\" + strViewData, mpViewData); // add to _Map with special key
			
			
		// overwrite existing view data
			vwData.setCoordSys(CoordSys(vwData.coordSys().ptOrg(),vxView,vyView,vzView));
			arViewData[nIndexView ]=vwData;
		}// next e view entity
	// for debugging export map
		//_Map.writeToDxxFile(_kPathDwg+"\\"+scriptName() + "-" + _kShopDrawViewDataShowSet +".dxx",FALSE);
		
		
	// get Multipage entity being created or regenerated
		Entity entCollector;
		entCollector = _Map.getEntity("Generation\\entCollector");
		if (!entCollector.bIsValid())
			entCollector = _Map.getEntity(_kOnGenerateShopDrawing +"\\entCollector");
			
	// dump map into subMax named after this script	
	/// this enables ruleset tsls to consume information from block space tsls
		if(bDebug)reportMessage("\nEntCollector is valid: " + entCollector.bIsValid() +"\n	" + _Map.getMap("ShopDrawViewDataShowSet\\ViewData[]"));
		if (entCollector.bIsValid()) 
		{
			Map mapViewData= _Map.getMap(_kShopDrawViewDataShowSet);// + "\\ViewData[]"
			
			//ViewData viewDatas[] = ViewData().convertFromSubMap(_Map, "VIEWDATA[]",0);	
			//reportMessage("\nviewDatas: " +viewDatas.length()+ " at " + mapViewData.getMapKey() + ": " + mapViewData);
			//ViewData().convertToMap(arViewData);
			Map mapRuleSet;
			//mapRuleSet.setMap("ViewData[]", mapViewData);
			mapRuleSet.setMap("ViewData[]", ViewData().convertToMap(arViewData));
						
			//reportMessage("\nmapRuleSet: " + mapRuleSet);
			//map2.setMap("ViewData[]", map);
			//if(bDebug)reportMessage("\nconverted back with view datas: "+ ViewData().convertFromSubMap(mapRuleSet,"ViewData[]").length());
		
			//if(bDebug)reportMessage("\n"+ scriptName() + " writes submapX to entCollector: " + map);
			//if(bDebug)mapRuleSet.writeToDxxFile(_kPathDwg+"\\datas"  +".dxx",FALSE);
			entCollector.setSubMapX("RuleSetData", mapRuleSet);
			
			
		// purge protection area HSB-9621
			if (bDebug)reportMessage("\n" + scriptName() + " subXKeys: "+ entCollector.subMapXKeys());
			if (entCollector.subMapXKeys().findNoCase("ProtectArea",-1)>-1)
			{
				entCollector.removeSubMapX("ProtectArea");
				if (bDebug)reportMessage("\n" + scriptName() + " protection area removed");
			}
		}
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
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="428" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21190: in mapX add flag to force reference side or opposite side for panels" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="1/30/2024 3:45:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20887: For option &quot;from mapX&quot; keep the Y orientation when flipping" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="12/19/2023 8:46:00 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="20230714: Fix Orientation for beams" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="7/14/2023 10:34:37 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17956 Portrait orientation of metalpart collection entities fixed" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="2/15/2023 10:13:11 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17274: add option {from MapX} for the &quot;Panel Face Alignment&quot;" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="12/6/2022 2:46:58 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-16291 setup appearance made less dominant" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="10/21/2022 12:55:42 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-15400 option 'unchanged' will auto rotate wall alike panels to show them upright in front view" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="5/3/2022 4:15:35 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End