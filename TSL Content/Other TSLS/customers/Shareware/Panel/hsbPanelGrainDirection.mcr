#Version 8
#BeginDescription
/// Version 2.4   th@hsbCAD.de   11.05.2010
/// bugfix crosswise insert on wall elements

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl displays and controls the grain direction of a panel. Alternatively it defines a potential display
/// of it's entities which are linked to a panel
/// </summary>

/// <insert Lang=en>
/// Select one or multiple sips to attach this tsl. alternativly select a shopdraw viewport to define it's display
/// with shopdrawings
/// </insert>

/// <property Finish Quality Reference/Opposite Side Lang=en>
/// The finish quality is a display value which describes the quality of the finishing
/// If values are entered the values are shown in panel view. the value shown in () represents
/// the finishing of the opposite side of the viewing direction
/// If these options remain empty in shopdraw view mode the display of the finishing will be suppressed.
/// </property>

/// <property Show Style Lang=en>
/// If this option is enabled the panel style will be displayed with the grain direction symbol
/// </property>

/// <property Scale Lang=en>
/// The scale value can be used to scale the symbol.
/// </property>

/// <property Dimstyle Lang=en>
/// The dimstyle controls the textstyle and size of all texts being displayed
/// </property>

/// <property Color Lang=en>
/// The color of the instance.
/// </property>

/// History
/// Version 2.4   th@hsbCAD.de   11.05.2010
/// bugfix crosswise insert on wall elements
/// Version 2.3   th@hsbCAD.de   10.05.2010
/// Text display also in plan view
/// new property 'Lamella Axis Relation' controls the relation between x-Axis and grain direction
/// Version 2.2   th@hsbCAD.de   05.05.2010
/// Report added (silent after 3 warnings)
/// Properties fixed
/// Finish Quality and loading side are linked to sip submap properties. this means the tsl can be inserted at any time
/// and the properties will be updated if another tsl changes the submap properties
/// Version 2.1   th@hsbCAD.de   04.05.2010
/// display in shopdrawings enhanced
/// Version 2.0   th@hsbCAD.de   03.05.2010
/// new property to control max panel width
/// Version 1.9   th@hsbCAD.de   28.04.2010
/// Grain direction will be set to the X-Axis of the panel if it is not set yet
/// Version 1.8   th@hsbCAD.de   27.04.2010
/// Grain Direction will only be set if not yet set
/// Finish Quality will be automatically set if stored with the panel
/// Loading Side will be automatically set if stored with the panel
/// new options to display finish quality, style and/or loading side
/// options can vary between model and shopdraw display
/// Note: the display in shopdraw mode is relative to the reference side. if you display a panel
/// from the opposite side these options should be disabled
/// Version 1.7   th@hsbCAD.de   12.04.2010
/// new context command to pick the x-direction
/// Version 1.6   th@hsbCAD.de   22.03.2010
/// supports display of graindirection with panels being linked to an elements
/// Version 1.5   th@hsbCAD.de   30.04.09
/// supports version 2009
/// - multiple insert added
/// - if tsl is called without catalog key a dialog will be shown
/// - new properties to show the finishing per side and to display the style name
/// - the tsl can be added to a shopdraw viewport to toggle the visibility of the graindirection and 
///   it's text properties
/// Version 1.4   th@hsbCAD.de   08.04.09
/// supports version 2009
/// Version 1.3   th@hsbCAD.de   08.04.09
/// - multiple insert added
/// - if tsl is called without catalog key a dialog will be shown
/// - new properties to show the finishing per side and to display the style name
/// - the tsl can be added to a shopdraw viewport to toggle the visibility of the graindirection and 
///   it's text properties
/// Version 1.2   th@hsbCAD.de   20.12.07
/// vector definition on non element based panels enhanced
/// Version 1.1   th@hsbCAD.de   05.12.2007
/// Definiert den Faserverlauf eines Panels
/// Defines the grain direction of a panel


// basics and props
	U(1,"mm");
	String sArNY[] = {T("|No|"),T("|Yes|")};
	String sPropName5=T("|Lamella Axis Relation|");
	String sArLamella[] = {T("|Length wise|"),T("|Cross wise|")};
	PropString sLamella(5, sArLamella,sPropName5);
	sLamella.setDescription(T("|Sets the relation of the panel X-Axis to the visible grain direction|"));
	String sPropName0 = T("|Finish Quality|") + " " + T("|Reference Side|");
	PropString sSurfaceReference(0, "", sPropName0 );
	String sPropName1 = T("|Finish Quality|") + " " + T("|Opposite Side|");
	PropString sSurfaceOpposite(1, "",sPropName1);
	String sPropName4 = T("|Loading Side|");
	PropString sLoadingSide(4, "",sPropName4);
	PropDouble dMaxWidth(1,0, T("|Control max. Width|"));
	dMaxWidth.setDescription(T("|Controls the maximal Width. If the panel width exceeds the given value, the grain direction will be visualized differently.|"));
	String sArShowStyle[] = {T("|None|"),
									 T("|Style|"), T("|Style|") + " + " + T("|Finish Quality|"), T("|Style|") + " + " + T("|Loading Side|"),
									 T("|Finish Quality|"),T("|Finish Quality|") + " + " + T("|Loading Side|"),
									 T("|Loading Side|"),
									 T("|All|")};
	PropString sShowStyle(3,sArShowStyle,T("|Display|"),1);
		
	PropDouble dScale(0,1, T("|Scale|"));
	PropString sDimStyle(2, _DimStyles, T("Dimstyle"));		
	PropInt nColor(0,1, T("|Color|"));
	double dLL = U(200);
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();		
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);	
		
		
		Entity ents[0];
		PrEntity ssE(T("|Select panels or a Shopdraw View|"), Sip());
		ssE.addAllowedClass(ShopDrawView());
		if (ssE.go())
			ents= ssE.set();		
		
		int nLamella = sArLamella.find(sLamella);
		
		// declare the tsl props
		TslInst tslNew;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		
		dArProps.append(dScale);
		dArProps.append(dMaxWidth);
		
		nArProps.append(nColor);
				
		sArProps.append(sSurfaceReference);	
		sArProps.append(sSurfaceOpposite);	
		sArProps.append(sDimStyle);	
		sArProps.append(sShowStyle);
		sArProps.append(sLoadingSide);	
		sArProps.append(sLamella);
						
	// cast entities to array of other sips or get the shopdrawview
		for(int i = 0;i <ents.length();i++)
		{
			if(ents[i].bIsKindOf(Sip()))
			{
				entAr.setLength(0);
				Sip sip = (Sip)ents[i];	
				ptAr[0] =  sip.ptCen();
				entAr.append(sip);			
				Element el = sip.element();
			// element link is valid
				if (el.bIsValid())
				{
					if (sip.woodGrainDirection().bIsZeroLength())
					{
						sip.setWoodGrainDirection(el.vecY());	
					}
					if (nLamella == 0)	sip.setXAxisDirectionInXYPlane(el.vecY());
					else	sip.setXAxisDirectionInXYPlane(el.vecX());
					entAr.append(el);	
				}
			// element link is not valid and no grain direction set	
				else if (sip.woodGrainDirection().bIsZeroLength())
				{
					if (nLamella == 0) sip.setWoodGrainDirection(sip.vecX());
					else	sip.setWoodGrainDirection(sip.vecY());
				}
			// element link is not valid and grain direction set		
				else
				{
					if (nLamella == 0)	sip.setXAxisDirectionInXYPlane(sip.woodGrainDirection());
					else	sip.setXAxisDirectionInXYPlane(sip.woodGrainDirection().crossProduct(-sip.vecZ()));					
				}
				// create tsl
				tslNew.dbCreate(scriptName(), sip.vecX(),sip.vecY(),bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps); // create new instance	
			}	
			else if(ents[i].bIsKindOf(ShopDrawView()))
			{
				_Entity.append(ents[i]);
				_Map.setInt("mode",1);
				_Pt0 = getPoint();
				break;
			}
		}	
		if (!_Map.getInt("mode"))
			eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________
	
// mode 0= panel mode, 1 = shopdraw mode
	int nMode = _Map.getInt("mode");
			
// ints
	int nShowStyle=sArShowStyle.find(sShowStyle);
	int nLamella = sArLamella.find(sLamella);

// Displays
	Display dp(nColor);
	Display dpThis(nColor),dpOpposite(nColor);
	dp.dimStyle(sDimStyle);
	dpThis.dimStyle(sDimStyle);
	dpOpposite.dimStyle(sDimStyle);

// declare the sip and the refernce point for display
	Sip sip;
	Point3d ptRefDisplay;
	Vector3d vxGrain,vyGrain;
	Vector3d vx,vy,vz;
	
// the string to dispaly the finishing
	String sFinish[2];
	
// panel mode ************ panel mode ************ panel mode ************ panel mode ************ panel mode
	if (nMode == 0)
	{	
	// check entities & sips
		if(_Entity.length()<1)
		{
			eraseInstance();
			return;	
		}			
	
	// Display plan
	Display dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addViewDirection(_ZW);
			
	// cast to sips
		for(int i = 0;i <_Entity.length();i++)
		{
			Entity ent = _Entity[i];
			if (ent.bIsKindOf(Sip()))
				_Sip.append((Sip)ent);
			else if (ent.bIsKindOf(Element()))
				_Element.append((Element)ent);
			
		}// next i

	// check sips
		if(_Sip.length()<1)
		{
			eraseInstance();
			return;	
		}		
		sip = _Sip[0];
		Point3d ptOrg;
		ptOrg = sip .ptCen();	
		vx=sip .vecX();
		vy=sip .vecY();
		vz=sip .vecZ();
		
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);

	// on creation preset values from a potential submap
		Map mapSubProperties = sip.subMap("SipProperties");
		if (_bOnDbCreated)
		{
			if (mapSubProperties.hasString("SurfaceReference"))	
				sSurfaceReference.set(mapSubProperties.getString("SurfaceReference"));
			else
				mapSubProperties.setString( "SurfaceReference", sSurfaceReference);	
			if (mapSubProperties.hasString("SurfaceOpposite"))	
				sSurfaceOpposite.set(mapSubProperties.getString("SurfaceOpposite"));
			else
				mapSubProperties.setString( "SurfaceOpposite", sSurfaceOpposite);
			if (mapSubProperties.hasString("LoadingSide"))	
				sLoadingSide.set(mapSubProperties.getString("LoadingSide"));	
			else
				mapSubProperties.setString( "LoadingSide", sLoadingSide);
			sip.setSubMap("SipProperties", mapSubProperties);		
		}

		
	// write to submap if properties change
		String sArPropNames[] = {sPropName0,sPropName1,sPropName4};
		if (sArPropNames.find(_kNameLastChangedProp)>-1)	
		{
			mapSubProperties.setString( "SurfaceReference", sSurfaceReference);
			mapSubProperties.setString( "SurfaceOpposite", sSurfaceOpposite);
			mapSubProperties.setString( "LoadingSide", sLoadingSide);
			sip.setSubMap("SipProperties", mapSubProperties);
			sip.transformBy(Vector3d(0,0,0));			
		}



	// set if map content is different from properties
		if (!_bOnDbCreated)
		{
			String s = mapSubProperties.getString("SurfaceReference");
			if (mapSubProperties.hasString("SurfaceReference") && s !=sSurfaceReference)	
				sSurfaceReference.set(mapSubProperties.getString("SurfaceReference"));
			if (mapSubProperties.hasString("SurfaceOpposite") && mapSubProperties.getString("SurfaceOpposite")!=sSurfaceOpposite)	
				sSurfaceOpposite.set(mapSubProperties.getString("SurfaceOpposite"));	
			s = mapSubProperties.getString("LoadingSide");			
			if (mapSubProperties.hasString("LoadingSide") && s!=sLoadingSide)	
				sLoadingSide.set(mapSubProperties.getString("LoadingSide"));						
		}

	// set view directions
		dpThis.addViewDirection(-vz);
		dpOpposite.addViewDirection(vz);
				
	// add triggers
		String sTrigger[] = {T("|Swap grain direction|"), T("|Change direction|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);
	
	// grain direction 
		vxGrain = sip.woodGrainDirection();
		vyGrain = vxGrain.crossProduct(-vz);
		
	// trigger0: swap grain direction
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			if (nLamella==0)// lengthwise
			{
				sip.setWoodGrainDirection(vyGrain);
				sip.setXAxisDirectionInXYPlane(vyGrain);
			}
			else if (nLamella==1)// crosswise
			{
				sip.setWoodGrainDirection(vyGrain);
				sip.setXAxisDirectionInXYPlane(vxGrain);
			}

			vxGrain = sip.woodGrainDirection();
			vyGrain = vxGrain.crossProduct(-vz);
			
			vx=sip .vecX();
			vy=sip .vecY();
		
			setExecutionLoops(2);
		}
	// trigger1: assign x direction
		else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		{
			PrPoint ssP("\n" + T("|Select next point in x-direction|"),_Pt0); 
			if (ssP.go()==_kOk) 
			{ // do the actual query
				Point3d ptLast = ssP.value(); // retrieve the selected point
				vx = ptLast-_Pt0;
				vx.normalize();
				vy = vx.crossProduct(-vz);
				sip.setXAxisDirectionInXYPlane(vx);
				if (nLamella==0)// lengthwise
				{	
					sip.setWoodGrainDirection(vx);
				}
				else if (nLamella==1)// crosswise
				{
					sip.setXAxisDirectionInXYPlane(vy);
				}				
				vxGrain = sip.woodGrainDirection();
				vyGrain = vxGrain.crossProduct(-vz);				
				
				setExecutionLoops(2);
			}	
		}	

	// change grain/x relation if property changes
		if (_kNameLastChangedProp == sPropName5)
		{
			if (nLamella==0)// lengthwise
				sip.setXAxisDirectionInXYPlane(vxGrain);
			else if (nLamella==1)// crosswise
				sip.setXAxisDirectionInXYPlane(vyGrain);
		}
		
	// control color if max width given
		if (dMaxWidth>0 && sip.dD(vy)>dMaxWidth)
		{
			int nAlertColor = 1;
			if (nColor==1)
				nAlertColor=3;
			dp.color(nAlertColor);		
			dpThis.color(nAlertColor);	
			dpOpposite.color(nAlertColor);
			
			int nMaxNotice = _Map.getInt("maxNotice");
			nMaxNotice++;
			_Map.setInt("maxNotice",nMaxNotice);
			String s = "\n******** "+scriptName() + " " + T("|Pos|") + sip.posnum() + " " + sip.label()+
				"\n" + T("|The panel width should not exceed|")+" " + dMaxWidth + ". " +T("|Current width is|") + " " + sip.dD(vy);
			if (nMaxNotice<3)
				reportNotice(s);
			else
				reportMessage(s);
		}
		else
			_Map.removeAt("maxNotice",true);
	
	// realignment
		// make sure the symbol appears completely inside the sip shape
		PlaneProfile pp = sip.realBody().shadowProfile(Plane(sip.ptCen(),vz));//(sip.plEnvelope());
		PLine plRings[]=pp.allRings();
		PLine plMax;
		int bIsOp[] = pp.ringIsOpening();
		for(int i = 0;i <plRings.length();i++)
			if (!bIsOp[i] && plMax.area()<plRings[i].area())
				plMax = plRings[i];		
		pp = PlaneProfile(pp);
		
		PlaneProfile ppShrink = pp;
		ppShrink.shrink(dLL);
		pp.vis(2);
		plRings = ppShrink.allRings();
	
		// if no rings can be calculated retry with smaller offset
		if (plRings.length()<1)
		{
			ppShrink = pp;
			ppShrink .shrink(dLL/5);
			plRings = ppShrink.allRings(); 
		}
	
		// if no rings can be calculated redo it to the entire shape (symbol might overlap with contour)
		if (plRings.length()<1)
			plRings = pp.allRings(); 	
			
		int nIsOp[] = pp.ringIsOpening();
		
		if (pp.pointInProfile(_Pt0) == _kPointOutsideProfile && plRings.length()>0)
		{
			PLine plOuter;
			double dMin = U(20000);
			for (int i = 0; i < plRings.length(); i++)
			{
				Point3d ptClosest = plRings[i].closestPointTo(_Pt0);
				double dDist = Vector3d(ptClosest-_Pt0).length();
				if (dDist<dMin)
				{
					dMin = dDist;
					plOuter = plRings[i];	
				}	
			}
			_Pt0 = plOuter.closestPointTo(_Pt0);
			// snap to next pline
		}
	
	// relocate
		_Pt0 = _Pt0 - vz*(vz.dotProduct(_Pt0 - sip.ptCen())+0.5*sip.dD(vz));
		ptRefDisplay=_Pt0;
		ptRefDisplay.vis(22);
		
	// the strings of finishing
		sFinish[0] = sSurfaceReference;
		sFinish[1] = sSurfaceOpposite;	
	
		
	// group assignment via entity
		if (1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
		{
			Entity ent = sip; // assign your entity here
			Group grEnt[0];
			grEnt = ent.groups();
			for (int g = 0; g < grEnt.length(); g++)	
				grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),'T');// define the sublayer by using 'T', 'D' etc
		}
		
	// draw the symbol	
		PLine pl(vz);
		pl.addVertex(ptRefDisplay + dScale * (vxGrain*.5*dLL - vyGrain*dLL/5));
		pl.addVertex(ptRefDisplay + dScale * (vxGrain*dLL));	
		pl.addVertex(ptRefDisplay + dScale * (-vxGrain*dLL));	
		pl.addVertex(ptRefDisplay + dScale * (-vxGrain*.5*dLL + vyGrain*dLL/5));	
		dp.draw(pl);

		
		
	// coordSys for plan display
		Vector3d vxPlan, vyPlan;
		vxPlan = _ZW.crossProduct(vz);
		vyPlan = vxPlan.crossProduct(-_ZW);
		double dPlanFlag = 2;
		
	// draw the finishing	
		Point3d ptTxt = ptRefDisplay + vyGrain * 2.5*dScale * dLL/5;
		
			String sArShowStyle[] = {T("|None|"),
									 T("|Style|"), T("|Style|") + " + " + T("|Finish Quality|"), T("|Style|") + " + " + T("|Loading Side|"),
									 T("|Finish Quality|"),T("|Finish Quality|") + " + " + T("|Loading Side|"),
									 T("|Loading Side|"),
									 T("|All|")};
		
	// nShowStyle
		// 0 = none
		// 1 = style, 2 = style+finish, 3=style+loading
		// 4 = finish, 5 = finish+loading
		// 6 = loading
		// 7 = all
	// finish		
		if((nShowStyle == 2 || nShowStyle == 4 || nShowStyle == 5 || nShowStyle == 7) && (sFinish[0]!="" || sFinish[1]!=""))
		{
			dpThis.draw(sFinish[0]+" ("+sFinish[1]+")",ptTxt ,vxGrain,vyGrain,0,0,_kDevice);
			if (!vz.isParallelTo(_ZW))dpPlan.draw(sFinish[0]+" ("+sFinish[1]+")",ptRefDisplay ,vxPlan,vyPlan,0,dPlanFlag );
			sFinish.swap(0,1);
			dpOpposite.draw(sFinish[0]+" ("+sFinish[1]+")",ptTxt ,vxGrain,vyGrain,0,1.2,_kDevice);	
			dPlanFlag +=3;
		}

	// style
		if(nShowStyle == 1 || nShowStyle == 2 || nShowStyle == 3 || nShowStyle == 7)
		{
			dpThis.draw(sip.style(),ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,0,_kDevice);	
			if (!vz.isParallelTo(_ZW))dpPlan.draw(sip.style(),ptRefDisplay ,vxPlan,vyPlan,0,dPlanFlag );
			dpOpposite.draw(sip.style(),ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,0,_kDevice);
			dPlanFlag +=3;	
		}	
	// loading
		if(nShowStyle == 3 || nShowStyle == 5 || nShowStyle == 6 || nShowStyle == 7)
		{
			dpThis.draw(sLoadingSide,ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,-3,_kDevice);	
			if (!vz.isParallelTo(_ZW))dpPlan.draw(sLoadingSide,ptRefDisplay ,vxPlan,vyPlan,0,dPlanFlag );
			dpOpposite.draw(sLoadingSide,ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,-3,_kDevice);	
		}		
	}// end panel mode


// shopdraw mode ************ shopdraw mode ************ shopdraw mode ************ shopdraw mode ************ shopdraw mode	
	else if (nMode == 1)
	{	
	// the view		
		ShopDrawView sdv;
		for (int i=0; i<_Entity.length(); i++)
		{
			if (_Entity[i].bIsKindOf(ShopDrawView()))
			{
				sdv = (ShopDrawView)_Entity[i];
				break;	
			}
		}
	// check if it has at least one sip
		Sip sips[0];
	
	// get view data		
		int bError = 0; // 0 means FALSE = no error
		CoordSys ms2ps, ps2ms;
		if (!bError && !sdv.bIsValid()) bError = 1;
	   
	// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
		int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
		if (!bError && nIndFound<0) bError = 2; // no viewData found
	
		if (!bError)
		{
			ViewData vwData = arViewData[nIndFound];
			ms2ps = vwData.coordSys(); // transformation to view
	
			// collect the entities of the view
				Entity entSdv[] = vwData.showSetDefineEntities();
					
				for (int i=0;i<entSdv.length();i++)
				{
					if (entSdv[i].bIsKindOf(Sip()))
						sips.append((Sip)entSdv[i]);
					else if(entSdv[i].bIsKindOf(Element()))
					{
						Element el = (Element )entSdv[i];
						sips.append(el.sip());
					}
				}
		}
		
	// return if GenBeam is invalid
		if (sips.length()<1)
		{
			dp.color(nColor);
			dp.dimStyle(sDimStyle);
			dp.draw(scriptName(),_Pt0,_XW ,_YW,0,3);
			dp.draw(T("|Show|") + ": " + sShowStyle,_Pt0,_XW ,_YW,0,0);
			dp.draw(T("|Scale|")+ ": " + dScale,_Pt0, _XW ,_YW,0,-3);	
			return;
		}	

	// loop sips
		for (int s=0;s<sips.length();s++)
		{
			Sip sip = sips[s];
			
		// preset the location of the grain direction to center if no tsl found
			ptRefDisplay = sip.ptCen();
			
		// grain direction 
			vz = sip.vecZ();
			vxGrain = sip.woodGrainDirection();
			vyGrain = vxGrain.crossProduct(-vz);		
			vxGrain.transformBy(ms2ps);
			vyGrain.transformBy(ms2ps);
	
		// no valid grain vec
			if(vxGrain.bIsZeroLength())
				continue;
	
		// control color if max width given
		if (dMaxWidth>0 && sip.dD(vxGrain.crossProduct(-vz))>dMaxWidth)
		{
			int nAlertColor = 1;
			if (nColor==1)
				nAlertColor=3;
			dp.color(nAlertColor);		
			dpThis.color(nAlertColor);	
			dpOpposite.color(nAlertColor);
		}
	
		// retrieve a panelGrainDirection from the sip
			Entity entTool[] = sip.eToolsConnected();
			for (int i=0;i<entTool.length();i++)
			{
				TslInst tsl = (TslInst)entTool[i];
				if (tsl.bIsValid() && tsl.scriptName().makeUpper() == "HSBPANELGRAINDIRECTION" && !vxGrain.bIsZeroLength())
				{
					//if (sSurfaceReference!="" || sSurfaceOpposite!="")
					//{
					//	sFinish[0]=tsl.propString(0);
					//	sFinish[1]=tsl.propString(1);
					//}
					ptRefDisplay = tsl.ptOrg();
					ptRefDisplay.transformBy(ms2ps);
					break;
				}
			}
			
		// the inverse transformation
			ps2ms = ms2ps;
			ps2ms.invert();
			if (ps2ms.vecZ().isCodirectionalTo(vz))
				sFinish.swap(0,1);
				//reportNotice("\nview" + sdv.handle());		

		
		// draw the symbol	
			PLine pl(vz);
			pl.addVertex(ptRefDisplay + dScale * (vxGrain*.5*dLL - vyGrain*dLL/5));
			pl.addVertex(ptRefDisplay + dScale * (vxGrain*dLL));	
			pl.addVertex(ptRefDisplay + dScale * (-vxGrain*dLL));	
			pl.addVertex(ptRefDisplay + dScale * (-vxGrain*.5*dLL + vyGrain*dLL/5));	
			pl.projectPointsToPlane(Plane(_PtW,_ZW),_ZW);
			dp.draw(pl);
			
		// draw the finishing	
			Point3d ptTxt = ptRefDisplay + vyGrain * 2.5*dScale * dLL/5;
		// finish		
			if(nShowStyle == 2 || nShowStyle == 4 || nShowStyle == 5 || nShowStyle == 7)
			{
				sFinish[0] = sip.subMap("SipProperties").getString("SurfaceReference");
				sFinish[1] = sip.subMap("SipProperties").getString("SurfaceOpposite");
				dpThis.draw(sFinish[0]+" ("+sFinish[1]+")",ptTxt ,vxGrain,vyGrain,0,0,_kDevice);
				sFinish.swap(0,1);
				//dpOpposite.draw(sFinish[0]+" ("+sFinish[1]+")",ptTxt ,vxGrain,vyGrain,0,1.2,_kDevice);	
			}			
		// style
			if(nShowStyle == 1 || nShowStyle == 2 || nShowStyle == 3 || nShowStyle == 7)
			{
				dpThis.draw(sip.style(),ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,0,_kDevice);	
				//dpOpposite.draw(sip.style(),ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,0,_kDevice);	
			}	
		// loading
			if(nShowStyle == 3 || nShowStyle == 5 || nShowStyle == 6 || nShowStyle == 7)
			{
				String sTxt = sip.subMap("SipProperties").getString("LoadingSide");
				dpThis.draw(sTxt ,ptTxt- vyGrain * dScale * dLL ,vxGrain,vyGrain,0,-3,_kDevice);	
			}				
			
				
		}// next s sip		
		
		
	}
// end if showpdraw mode_____________________________________________________________________end if showpdraw mode
















#End
#BeginThumbnail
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
B7/R_P\/7M<R7X8IO_@<1'&;H\FPA]0````!)14Y$KD)@@@``
`













#End
