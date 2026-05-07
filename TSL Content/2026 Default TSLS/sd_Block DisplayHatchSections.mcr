#Version 8
#BeginDescription
version  value="1.3" date="07feb12" author="th@hsbCAD.de">
new property to suppress hatch and outline redraw

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// History
///<version  value="1.3" date="07feb12" author="th@hsbCAD.de"> new property to suppress hatch and outline redraw </version>
///<version  value="1.2" date="25jan12" author="th@hsbCAD.de"> performance enhanced, hatch pattern curved beams adjusted </version>


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	int bDebug=false;

	String sProp[0];
	
	sProp.append(T("|Prefix|"));	
	PropString sDescr(2,"",sProp[sProp.length()-1]);

	
	sProp.append(T("|Suffix|"));	
	PropString sSuffix(4,"",sProp[sProp.length()-1]);
	
	sProp.append(T("|Dimstyle|"));	
	PropString sDimStyle(0,_DimStyles,sProp[sProp.length()-1]);	
	
	sProp.append(T("|Linetype|") + " " + T("|Grid|"));	
	PropString sLineType(1,_LineTypes,sProp[sProp.length()-1]);
	
	sProp.append(T("|Color|"));	
	PropInt nColor(0, 161, sProp[sProp.length()-1]);	
	
	sProp.append(T("|Text Height|"));	
	PropDouble dTxtH(0,U(20),sProp[sProp.length()-1]);

	sProp.append(T("|Create Hatches|"));
	String sArNY[] = {T("|No|"),T("|Yes|")};	
	PropString sCreateHatch(3,sArNY,sProp[sProp.length()-1]);	
	
	sProp.append(T("|Hatch Pattern Size|"));	
	PropDouble dGlobalPatternScale(1,0,sProp[sProp.length()-1]);
	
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
	
	if( _Entity.length() == 0 ){ eraseInstance(); return;}
	if(bDebug) 
		reportMessage("\nTsl execution: " +scriptName() + ": " + _kExecuteKey + " - " + _bOnGenerateShopDrawing );
		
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
	

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);	
	dp.lineType(sLineType);	
	
	
// addrecalc trigger	
	addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );	
	
	
// draw, but only if not during shopdraw generation
	if (_bOnGenerateShopDrawing!=TRUE) 
	{ 
		String s=T(sDescr);
		// display in normal block mode
		if (sDescr=="") s=T("|Auto Description|");
		if (sSuffix!="") s=s+" " + T(sSuffix);
			dp.draw(s, _Pt0, _XW, _YW, 1,0);
		dp.color(12);
		//dp.textHeight(U(40));
		dp.draw(scriptName(), _Pt0, _XU, _YU, 1,-3,_kDevice );
		dp.draw(T("|This TSL redraws potential sectional areas|"), _Pt0, _XU, _YU, 1,-6,_kDevice );
		dp.draw(T("|and applies hatchings to sected entities.|"), _Pt0, _XU, _YU, 1,-9,_kDevice );
		dp.draw(T("|It controls the visibility of the defining entity.|"), _Pt0, _XU, _YU, 1,-12,_kDevice );
		s=	dGlobalPatternScale;
		if (dGlobalPatternScale==0)s=T("|Automatic|");
		dp.draw(sProp[6] + ": " + s, _Pt0, _XU, _YU, 1,-15,_kDevice );
		
		for (int e=0; e<_Entity.length(); e++) 
		{
			ShopDrawView sdvThis = (ShopDrawView)_Entity[e];
			if (!sdvThis .bIsValid())	{continue;}	
			Point3d pt1, pt2, pt3, pt4;
			pt1 = _Pt0;
			pt4 = sdvThis.coordSys().ptOrg();
			Point3d ptMid = (pt1+pt4)/2;
			pt2 = pt1-_YW*_YW.dotProduct(pt1-ptMid);
			pt3 = pt4-_YW*_YW.dotProduct(pt4-ptMid);		
			dp.draw(PLine(pt1,pt2,pt3,pt4));
			
			if (e==0) { // draw something special for first shopdrawview, a circle through _Pt0 with diameter of textheight
				PLine plCir; 
				plCir.createCircle(pt4, _ZW, dTxtH);
				dp.draw(plCir);
			}
		}
	}	


	
// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
		
// find the entity. Use the first ShopDrawView to define entity and mapping
	Entity entDefine;
	CoordSys csView; // view coordinate system already transformed to model space

	// use the first entity / ShopDrawView for defining the show set from the define set.
	// Take also the first ShopDrawView to define the original entity reference coordsys to align for.
	ShopDrawView sdv0 = (ShopDrawView)_Entity[0];
	if (!sdv0.bIsValid())
	{
		reportMessage("\nError in "+scriptName()+": first entity is not a ShopDrawView.");
		return;
	}
		
	int nIndFound = ViewData().findDataForViewport(arViewData, sdv0);// find the viewData for my view
	if (nIndFound>=0) 
	{ 
	// my entView its viewdata is found at index nIndFound
		ViewData vwData = arViewData[nIndFound];
		Entity ents[] = vwData.showSetDefineEntities();
		if (ents.length()==1) // in case there is only one entity
			entDefine = ents[0];
			
	// matrices
		CoordSys ms2ps = vwData.coordSys();
		CoordSys ps2ms = ms2ps;
		ps2ms.invert();
						
	// use the orientation of the ShopDrawView to be able to support rotated viewports
		csView = sdv0.coordSys();
		
	// transform from PS to model
		csView.transformBy(ps2ms); // these are the vectors that are currently in action, if nothing is changed
	}

	if (!entDefine.bIsValid()) 
	{
		reportMessage("\nError in "+scriptName()+": no define set entity found.");
		return;
	}	
	


// the defining entity is expected to have a solid
	Body bdDefine = entDefine.realBody();
	if (bdDefine .volume()<pow(dEps,3))	
	{
		reportMessage("\n"+scriptName()+": defining entity does not represent a solid.");
		return;
	}

// get description and referenced entities
	Entity entsShow[0];
	String sTxt = sDescr;
	TslInst tslDefine;
	if (entDefine.bIsKindOf(TslInst()))
	{
		tslDefine = (TslInst)entDefine;
		if (tslDefine.hasPropString(0))
			sTxt = (sTxt + " " + tslDefine.propString(0)).trimLeft();	
		entsShow= tslDefine.entity();
	}	
	else if (entDefine.bIsKindOf(GenBeam()))
	{
		GenBeam gb= (GenBeam)entDefine;
		sTxt = gb.posnum();	
	}	
	else if (entDefine.bIsKindOf(Element()))
	{
		Element el= (Element)entDefine;
		sTxt = el.number();
	}

// collect body of every entity in showset, (performance)
	Body bdsShow[0];
	for (int i=0;i<entsShow.length();i++)
		bdsShow.append(entsShow[i].realBody());


	
	// append suffix
	sTxt = (sTxt + " " + T(sSuffix)).trimRight();
	dp.draw(sTxt , _Pt0,_XW,_YW,0,0);

// on shopdrawing generated override the showset if defined in define entity
	int bNoShowSet;
	if(tslDefine.map().getInt("type")>1) bNoShowSet=true;
	
	
	int bCreateHatch = sArNY.find(sCreateHatch);
	if (!bCreateHatch) return;
// loop views
	for (int e=0; e<_Entity.length(); e++) 
	{
		ShopDrawView sdvThis = (ShopDrawView)_Entity[e];
		if (!sdvThis .bIsValid())
			continue;

		if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet && bNoShowSet) 
		{
			String strViewData = "ViewData";
			Entity entsShowSet[0];
			String strViewHandle = sdvThis.handle();
			// adjust the show set for the view
			Map mpViewData;
			// add new show set
			mpViewData.setEntityArray(entsShowSet, TRUE, "Handle[]", "showSetEntities", "han");
			// add view identification
			mpViewData.setString("ViewHandle",strViewHandle);
			// now add ViewData[]\\ViewData to _Map
			_Map.appendMap(_kShopDrawViewDataShowSet + "\\" + strViewData + "[]" + "\\" + strViewData, 
			mpViewData); // add to _Map with special key		
		}

	// get the view data of this viewport
		int nIndexView = ViewData().findDataForViewport(arViewData, sdvThis );// find the viewData for my view
		if (nIndexView <0)
		{
			reportMessage("\nError in "+scriptName()+": entity attached is not a ShopDrawView.");
			continue;
		}
		else if(bDebug) 
			reportMessage("\n"+scriptName()+": processing index" + nIndexView);

		ViewData vwData = arViewData[nIndexView ]; // my entView its viewdata is found at index nIndFound
		double dScale = vwData.dScale();	
			
	// matrices
		CoordSys ms2ps = vwData.coordSys();
		CoordSys ps2ms = ms2ps;
		ps2ms.invert();
		
	// take care of the ptView
		Point3d ptWView = vwData.ptCenPS();
		ptWView.transformBy(ps2ms);

	// collect extremes of section or width and height of the viewport by points
		Point3d ptExtr[0];
		// this is a 3d segment
		if (tslDefine.bIsValid() && tslDefine.map().hasPoint3dArray("ptExtr"))
		{
			ptExtr = tslDefine.map().getPoint3dArray("ptExtr");
			if(bDebug) dp.draw(PLine(ptExtr[0],ptExtr[1]));	
		}
		// this is just reflecting the view bounds
		else
		{
			Point3d pt = vwData.ptCenPS()-_XW*vwData.widthPS()-_YW*vwData.heightPS();
			pt.transformBy(ps2ms);
			ptExtr.append(pt);
			pt = vwData.ptCenPS()+_XW*vwData.widthPS()+_YW*vwData.heightPS();
			ptExtr.append(pt);
		}
		
	// use the orientation of the ShopDrawView to be able to support rotated viewports
		CoordSys csV = sdvThis.coordSys();
		
	// transform from PS to model
		csV.transformBy(ps2ms); // these are the vectors that are currently in action, if nothing is changed


	// these are the vectors that are currently in action, if nothing is changed
		Vector3d vxView = csV.vecX(); 
		Vector3d vyView = csV.vecY(); 
		Vector3d vzView = csV.vecZ(); 
		vxView .normalize();		
		vyView .normalize();
		vzView .normalize();	
		
	// hatch sectional entities 
		if (entsShow.length()>1)
		{
			dp.lineType("CONTINUOS");
		// get extremes of defining body	and a bounding pp of it
			//Point3d ptExtr[] = bdDefine.extremeVertices(vzView);	
			double dZ;
			Point3d ptZ = ptWView;
			if (ptExtr.length()>0) ptZ.transformBy(vzView*vzView.dotProduct(ptExtr[1]-ptWView));
			Plane pnHatch(ptZ,vzView);
			PlaneProfile ppDefine = bdDefine.shadowProfile(pnHatch);
			if(bDebug)
			{
				dp.color(e+1);
				dp.draw(ppDefine);
				dp.color(nColor);
			}
			LineSeg lsDefine = ppDefine.extentInDir(vxView);
			PLine plDefine;
			plDefine.createRectangle(lsDefine,vxView,vyView);
			ppDefine = PlaneProfile(plDefine);
			if(bDebug)
			{
				dp.color(e+1);
				dp.draw(ppDefine);
				dp.draw(bdDefine);
			}
			
		// now loop all showing entities	
			for (int i=0;i<entsShow.length();i++)
			{
				String s = entsShow[i].typeDxfName().makeUpper();
				// validate if supported type
				if (s=="HSBCAD_FASTENERASSEMBLY")continue;
				
				
				//reportNotice("\n"+entsShow[i].typeDxfName());
			// get a slice and continue if no intersection with bounds found
				Body bd=bdsShow[i];
				PlaneProfile pp = bd.getSlice(pnHatch);
				pp.intersectWith(ppDefine);
	
				if (pp.area()<pow(dEps,2))continue;			
				pp.transformBy(ms2ps);
				if(bDebug)
				{
					dp.color(2);
					dp.draw(pp);
				}
				pp.transformBy(_ZW*_ZW.dotProduct(sdvThis.coordSys().ptOrg()-pp.coordSys().ptOrg()));
				
			// hatch per entity type
				String strPatternName="ANSI32";
				double dPatternScale=U(5);
				int nPattern;
				double dAngle=0;
				//reportNotice("... will be hatched");
				
				
				if (s == "AECS_MEMBER")
				{
					nPattern=_HatchPatterns.find("STEEL");
					dPatternScale=U(10)/dScale;
				}
				else if (s == "AEC_COLUMN_GRID")
				{
					nPattern=_HatchPatterns.find("AR-CONC");
					dPatternScale=U(1)/dScale;
				}
				else if (s == "HSB_BEAMENT")
				{
				// if a beam amterial contains the substring 'GL ' consider it as being a gluelam
					Beam bm = (Beam)entsShow[i];
					if (bm.curvedStyle()!=_kStraight)
					{
						nPattern=_HatchPatterns.find("ANSI31");	
						dAngle=135;
						dPatternScale=U(10)/dScale;
					}			
					else
					{
						nPattern=_HatchPatterns.find("JIS_WOOD");	
						dPatternScale=U(100)/dScale;
					}	
				}
				else if (s == "AEC_MASS_GROUP")
				{
					nPattern=_HatchPatterns.find("SOLID");	
					//dPatternScale=U(100)/dScale;
				}
				if (nPattern>-1) strPatternName=_HatchPatterns[nPattern];
				double dThisPatternScale =dGlobalPatternScale;
				if (dThisPatternScale<=0)dThisPatternScale =dPatternScale;
				Hatch hatch(strPatternName,dThisPatternScale);// dPatternScale);
				hatch.setAngle(dAngle);
				
				
			// set to entity color	
				dp.color(entsShow[i].color());
				
			// redraw contour	and hatch
				dp.draw(pp);
				dp.draw(pp,hatch);
				//dp.draw(entsShow[i].realBody());
			}	
		}// end entsShow>0		
	}// next e view entity

	
	
	
			


#End
#BeginThumbnail



#End
