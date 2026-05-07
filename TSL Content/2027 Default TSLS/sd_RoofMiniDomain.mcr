#Version 8
#BeginDescription
version  value="1.1" date="31may12" author="th@hsbCAD.de">initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
///<version  value="1.1" date="31may12" author="th@hsbCAD.de">initial</version>


// standards
	Unit(1,"mm");
	double dEps = U(.1);
	int bDebug=false;
	
	PropInt nColorRoof(0, -1,  T("|Color Roofplane|") + " " + T("|-1 = byBlock|"));
	PropInt nColorBeam(1, -1,  T("|Color Beam|") + " " + T("|-1 = byBlock|"));	
	
//Insert
	if( _bOnInsert )
	{
	// suppress another insert
		if (insertCycleCount()>1) { eraseInstance(); return; }
				
		showDialog();
		_Entity.append(getEntity());
		_Pt0 = getPoint();
		PrPoint ssP("\n" + T("|Select opposite corner|"),_Pt0); 
		if (ssP.go()==_kOk)
			_PtG.append(ssP.value()); // retrieve the selected point

		if (_PtG.length()<1)
			_PtG.append(_Pt0+_XW*U(100)+_YW*U(50));

		return;
	}	
// end on insert		
	if( _Entity.length() == 0){ eraseInstance(); return;}
	if (_PtG.length()<1)
			_PtG.append(_Pt0+_XW*U(100)+_YW*U(50));
	// relocate grip
	_PtG[0].transformBy(_ZW*_ZW.dotProduct(_Pt0-_PtG[0]));
	LineSeg segPS(_Pt0,_PtG[0]);
	double dXPS = abs(_XW.dotProduct(segPS.ptStart()-segPS.ptEnd()));
	double dYPS = abs(_YW.dotProduct(segPS.ptStart()-segPS.ptEnd()));		
	Display dp(nColorRoof);
	
// draw, but only if not during shopdraw generation
	if (_bOnGenerateShopDrawing!=TRUE) 
	{ 
		
		double dTxtH = U(70);
		dp.textHeight(dTxtH );	
		dp.draw(scriptName() + ": " + T("|draws a preview of the linked roof|"), _Pt0, _XW, _YW, 1,-3);
		
		double dX = dXPS;
		double dY = dYPS;
		
		PLine pl;

		pl.createRectangle(segPS,_XW,_YW);
		dp.draw(pl);
		PLine plMid(segPS.ptMid()-_XW*dX/6,segPS.ptMid()+_XW*dX/6);
		dp.draw(plMid);
		Point3d pts[] = pl.vertexPoints(true);
		for(int i=0;i<pts.length();i++)
			dp.draw(PLine(pts[i],plMid.closestPointTo(pts[i])));
		
		Point3d pt1=pl.closestPointTo(plMid.ptMid()+_XW*dX/50+_YW*dY/50), pt2=plMid.closestPointTo(pt1+_XW*dX/50+_YW*dY/50);
		LineSeg segRafter(pt1,pt2);
		pl.createRectangle(segRafter,_XW,_YW);
		dp.color(nColorBeam);
		dp.draw(PlaneProfile(pl),_kDrawFilled);	

	}	
	
	
// on shopdrawing generated
	if (_bOnGenerateShopDrawing) 
	{
	// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
	// use the first entity / ShopDrawView for defining the show set from the define set.
		Entity entView = _Entity[0];
		int nIndFound = ViewData().findDataForViewport(arViewData, entView);// find the viewData for my view
		Entity entDefine;
		Entity entsShowSet[0];
		

		if (nIndFound>=0) 
		{ // my entView its viewdata is found at index nIndFound
			ViewData vwData = arViewData[nIndFound];
			Entity ents[] = vwData.showSetDefineEntities();
			//entsShowSet = vwData.showSetEntities();
			if (ents.length()==1) // in case there is only one entity
			entDefine = ents[0];
		}
	
		if (!entDefine.bIsValid()) {
			reportMessage("\nError in "+scriptName()+": no define set entity found.");
		}
		GenBeam gbm = (GenBeam)entDefine;
		int nThisPos = gbm.posnum();
		if (!gbm.bIsValid()) {
			reportMessage("\nError in "+scriptName()+": define set entity is not a genbeam.");
			return;
		}
		
	// collect all roofplanes in this dwg
		Entity entsErp[] = Group().collectEntities(true,ERoofPlane(),_kModelSpace);
		ToolEnt tents[0];
		for (int e=0; e<entsErp.length();e++)
		{
			tents.append((ToolEnt )entsErp[e]);
		}			
	// get the erp group where the defineEnt is attached to and collect the genbeams with the same posnum (if numbered)
		Group groups[0];
		GenBeam gbIdent[]={gbm};
		for (int e=0; e<entsErp.length();e++)
		{
			GenBeam gbAll[] = tents[e].genBeam();
			for (int g=0; g<gbAll.length();g++)
			{
				int n = gbAll[g].posnum();
				if (n==nThisPos && n>-1 && gbIdent.find(gbAll[g])<0)
					gbIdent.append(gbAll[g]);
				if (gbAll[g]==gbm)
					groups=entsErp[e].groups();
			}
		}
	
	// collect all erps within the same group
		ERoofPlane erps[0];
		if (groups.length()>0)
		{
			for (int g=0; g<groups.length();g++)
			{
				for (int e=0; e<entsErp.length();e++)			
				{
					if (entsErp[e].groups().find(groups[g])>-1 && erps.find(entsErp[e])<0)
						erps.append((ERoofPlane)entsErp[e]);				
				}
			}
		}
		else
		{
			for (int e=0; e<entsErp.length();e++)			
			{
				if (erps.find(entsErp[e])<0)
					erps.append((ERoofPlane)entsErp[e]);				
			}	
		}

	// collect the roof planeprofile
		PLine plEnvelope[0];
		Plane pnWorld(_PtW,_ZW);
		PlaneProfile ppRoof(CoordSys(_PtW,_XW,_YW,_ZW));

	// get extents and plines and collect genBeams with same posnum as defining entity
		for (int e=0; e<erps.length();e++)			
		{
			PLine pl = erps[e].plEnvelope();
			pl.projectPointsToPlane(pnWorld,_ZW);
			plEnvelope.append(pl);
			ppRoof.joinRing(pl,_kAdd);				
		}
		LineSeg segMS=ppRoof.extentInDir(_XW);
		double dXMS = abs(_XW.dotProduct(segMS.ptStart()-segMS.ptEnd()));
		double dYMS = abs(_YW.dotProduct(segMS.ptStart()-segMS.ptEnd()));		

	// get ratios
		double dRatioPS = dXPS/dYPS;
		double dRatioMS = dXMS/dYMS;
		double dScaleFactor;
		if (dRatioPS>1.0)
		{
			if (dRatioMS>1.0)	dScaleFactor=dYPS/dYMS;
			else	dScaleFactor=dXPS/dXMS;
		}
		else
		{
			if (dRatioMS>1.0)	dScaleFactor=dXPS/dXMS;
			else	dScaleFactor=dYPS/dYMS;
		}		


	// transform, scale and draw
		CoordSys csScale;
		csScale.setToAlignCoordSys(segMS.ptMid(), _XW,_YW,_ZW,segPS.ptMid(), _XW*dScaleFactor,_YW*dScaleFactor,_ZW*dScaleFactor);
		ppRoof.transformBy(csScale);
		dp.color(nColorRoof);
		for (int e=0; e<plEnvelope.length();e++)	
		{
			plEnvelope[e].transformBy(csScale);
			if (nColorRoof<0)
				dp.color(erps[e].color());
			dp.draw(plEnvelope[e]);
		}	
	// the shadows of all position of the defining genbeam
		for (int g=0; g<gbIdent.length();g++)
		{
			PlaneProfile ppGb = gbIdent[g].realBody().shadowProfile(pnWorld);
			ppGb.transformBy(csScale);
			if (nColorBeam<0)
				dp.color(gbm.color());
			else
				dp.color(nColorBeam);			
			dp.draw(ppGb,_kDrawFilled);
		}											
	}	// END if (_bOnGenerateShopDrawing) 
		
#End
#BeginThumbnail

#End
