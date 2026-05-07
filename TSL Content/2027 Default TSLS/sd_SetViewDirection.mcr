#Version 8
#BeginDescription
#Versions
Version 1.2 18.10.2023 HSB-19659 first beta release
Version 1.1 10.10.2023 HSB-19663 initial version

This tsl overrides the view direction of a shopdraw viewport by an ECS marker.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 1.2 18.10.2023 HSB-19659 first beta release , Author Thorsten Huck
// 1.1 10.10.2023 HSB-19663 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Select a viewport and adjust the ECS Marker as required
/// </insert>

// <summary Lang=en>
// This tsl overrides the view direction of a shopdraw viewport by an ECS marker.
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "sd_SetViewDirection")) TSLCONTENT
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

	double textHeight = U(80);
	int nc = 150;

//end Constants//endregion

//region JIG

// Jig Insert
	String kJigInsert = "JigInsert";
	if (_bOnJig && _kExecuteKey==kJigInsert) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		String text = _Map.getString("text");
		
	    PlaneProfile pps[0];
	    for (int i=0;i<_Map.length();i++) 
	    	if (_Map.hasPlaneProfile(i))
	    		pps.append(_Map.getPlaneProfile(i));
		if (pps.length()>0)
			ptJig.setZ(pps[0].coordSys().ptOrg().Z());

	// Display
	    Display dp(nc);

	// text
  		dp.textHeight(textHeight);
  		dp.draw(text, ptJig, _XW, _YW, 1, -1);	    
	    	    
	// viewports 	    
	    dp.trueColor(darkyellow, 50);
	    for (int i=0;i<pps.length();i++)
	    	dp.draw(pps[i], _kDrawFilled);

	    return;
	}
//endregion 



//region OnInsert #1
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		_Entity.append(getShopDrawView());
	}			
//endregion 


//region Collect potential shopdraw viewports
	int bHasSDV;
	EcsMarker ecs;
	ShopDrawView sdvs[0];
	PlaneProfile pps[0];
	for (int i=0;i<_Entity.length();i++) 
	{ 
		ShopDrawView sdv= (ShopDrawView)_Entity[i]; 
		EcsMarker _ecs= (EcsMarker)_Entity[i]; 
		if (sdv.bIsValid())
		{
			bHasSDV = true;
			sdvs.append(sdv);
			
			//region Get bounds of viewports		
			PlaneProfile pp(CoordSys());
			Point3d pts[] = sdv.gripPoints();
			Point3d ptCen = sdv.coordSys().ptOrg();
			double dX = U(1000), dY = dX; //something
			for (int i = 0; i < 2; i++)
			{
				Vector3d vec = i == 0 ? _XW : _YW;
				pts = Line(_Pt0, vec).orderPoints(pts);
				if (pts.length() > 0)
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
			
			pps.append(pp);
		}
		//endregion 				
		else if (_ecs.bIsValid() && !ecs.bIsValid())
		{
			ecs = _ecs;
		}
	}//next i	
	
	String text = scriptName();
//endregion 



//region OnInsert #2
	if(_bOnInsert)
	{
	//region Show Jig
		PrPoint ssP(T("|Select location of setup information|")); 
	    Map mapArgs;
	    for (int i=0;i<pps.length();i++) 
	    	mapArgs.appendPlaneProfile("pp",pps[i]); 
		mapArgs.setString("text", text);
			
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssP.goJig(kJigInsert, mapArgs); 
    
	        if (nGoJig == _kOk)
	            _Pt0 = ssP.value(); //retrieve the selected point
	        else if (nGoJig == _kCancel)
	        { 
	            eraseInstance(); // do not insert this instance
	            return; 
	        }
	    }			
	//End Show Jig//endregion 

	// append ECS
		Point3d ptOrg = _Pt0 - _YW * 2 * textHeight;
		
		ecs.dbCreate(CoordSys(ptOrg, _XW,_YW,_ZW));
		_Entity.append(ecs);
		return;
	}			
//endregion 

// validate reference
	if( _Entity.length() == 0 )
	{ 
		eraseInstance();
		return;
	}
	
// set transformation from world
	CoordSys cs(_Pt0, _XW,_YW,_ZW);
	CoordSys csTo();
	if (ecs.bIsValid())
		csTo = ecs.coordSys();

		
	int bDrag = _bOnGripPointDrag && _kExecuteKey == "_Pt0";
	addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );		
	addRecalcTrigger(_kGripPointDrag, "_Pt0");
	
// draw, but only if not during shopdraw generation
	Point3d ptOrg = _Pt0;
	if (!_bOnGenerateShopDrawing) 
	{ 
		Display dpJig(-1), dp(nc);
		dpJig.trueColor(darkyellow, 70);
		dp.textHeight(textHeight);

		dp.draw(text, _Pt0, _XW, _YW, 1, -1);	
		if (bDrag)
			for (int i=0;i<pps.length();i++) 
			{
				dpJig.draw(pps[i], _kDrawFilled);
				dpJig.draw(pps[i]);
			}
	
		if (!ecs.bIsValid() && !bDebug)
		{ 
			Point3d ptOrg = _Pt0 - _YW * 2 * textHeight;
			ecs.dbCreate(CoordSys(ptOrg, _XW,_YW,_ZW));
			_Entity.append(ecs);			
		}

	}

// trigger add view
	String sAddViewTrigger = T("|Add View|");
	addRecalcTrigger(_kContext, sAddViewTrigger );	
	if (_bOnRecalc && _kExecuteKey==sAddViewTrigger )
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
		setExecutionLoops(2);
	}

// trigger remove view
	String sRemoveViewTrigger = T("|Remove View|");
	addRecalcTrigger(_kContext, sRemoveViewTrigger );
	if (_bOnRecalc && _kExecuteKey==sRemoveViewTrigger )
	{
		ShopDrawView sdv = getShopDrawView();
		int n=_Entity.find(sdv);
		if (n>-1)
			_Entity.removeAt(n);
		setExecutionLoops(2);
	}

// on generate shopdrawing
	if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet && ecs.bIsValid()) 
	{
	// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
		
	// find the entity. Use the first ShopDrawView to define entity and mapping
		Entity entDefine;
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
			if (nIndFound>=0) 
			{ 
			// my entView its viewdata is found at index nIndFound
				ViewData vwData = arViewData[nIndFound];
				Entity ents[] = vwData.showSetDefineEntities();
				if (ents.length()==1) // in case there is only one entity
					entDefine = ents[0];
			}
		}
		if (!entDefine.bIsValid()) 
		{
			reportMessage("\nError in "+scriptName()+": no define set entity found.");
			return;
		}

		if (!entDefine.bIsKindOf(TslInst())) 
		{
			reportMessage("\n"+scriptName()+": defining entity is not of type TSL");
			return;	
		}		
	// collect showset entities
		TslInst tsl = (TslInst)entDefine;

		
	// the entity coordinate system that defines the shopdrawing	
		CoordSys csEnt=tsl.coordSys();		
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
			else if(bDebug)
				reportMessage("\n"+scriptName()+": processing index" + nIndexView);
	
			ViewData vwData = arViewData[nIndexView ]; // my entView its viewdata is found at index nIndFound
	
		// matrices
			CoordSys ms2ps = vwData.coordSys();
			CoordSys ps2ms = ms2ps;
			ps2ms.invert();
			
			CoordSys csNew= csTo;
			csNew.invert();			

		// take care of the ptView
			Point3d ptWView = vwData.ptCenPS();
			ptWView.transformBy(ps2ms);
	
		// Compose map for view to adjust the coordSys set for the view
			Map mpViewData;
			// add view identification
			String strViewHandle = sdvThis .handle();
			mpViewData.setString("ViewHandle",strViewHandle);
			// add a modified orientation of the view window
			mpViewData.setVector3d("vecXW",csNew.vecX());
			mpViewData.setVector3d("vecYW",csNew.vecY());
			mpViewData.setVector3d("vecZW",csNew.vecZ());
			// add a modified location of the view window
			mpViewData.setPoint3d("ptOrgW",ptWView);
	
			String strViewData = "ViewData";
			_Map.appendMap(_kShopDrawViewDataShowSet + "\\" + strViewData + "[]" + "\\" + strViewData, mpViewData); // add to _Map with special key
			//reportMessage("\n" + scriptName() + " vecZView: " + cs.vecZ());
		}// next e view entity

	}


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
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 first beta release" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="10/18/2023 5:22:20 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19663 initial version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="10/10/2023 4:40:45 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End