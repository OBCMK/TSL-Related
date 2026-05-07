#Version 8
#BeginDescription
This TSL overrides the view direction and the description of the view
It needs to be attached to a multipage viewport.

/// Version 1.1   th@hsbCAD.de   12.07.2011
/// translation description added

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
/// <summary Lang=en>
/// 
/// This TSL overrides the view direction and the description of the view
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to a multipage viewport.
/// </insert>

/// History
/// Version 1.1   th@hsbCAD.de   12.07.2011
/// translation description added
/// Version 1.0   th@hsbCAD.de   08.07.2011
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	int bDebug;
	
	String sArIso[] = {T("|Iso SW|"),T("|Iso SO|"),T("|Iso NO|"),T("|Iso NW|")};
	PropString sIso(0,sArIso,T("|Isometry|"));
	PropString sDescr(1,"",T("|Description|"));
	double dArIsoFactor[] = {.125,0.25,.5,1};
	PropDouble dIsoFactor(0,dArIsoFactor,T("|Iso Factor|"));

	PropInt nColor (0,0,T("|Color|"));
	PropDouble dTxtH(1,U(40),T("|Text Height|"));
	PropString sDimStyle(2,_DimStyles,T("|Dimstyle|"));
	
//Insert
	if( _bOnInsert )
	{
		PrEntity ssE(T("|Select a set of shopdraw views|"), ShopDrawView());
		if (ssE.go()) {
			_Entity = ssE.set();
		}
		_Pt0 = getPoint();
		return;
	}
	
	if( _Entity.length() == 0 ){ eraseInstance(); return;}
	if(bDebug) reportMessage("\nTsl execution: " +scriptName() + ": " + _kExecuteKey + " - " + _bOnGenerateShopDrawing );

// ints
	int nIso = sArIso.find(sIso);

// add shopdraw event
	addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );

// on generate shopdrawing
	if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet ) 
	{
		// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
		// use the first entity / ShopDrawView for defining the show set from the define set.
		Entity entView = _Entity[0];
		int nIndFound = ViewData().findDataForViewport(arViewData, entView);// find the viewData for my view
		Entity entDefine;
		if (nIndFound>=0) 
		{ // my entView its viewdata is found at index nIndFound
			ViewData vwData = arViewData[nIndFound];
			Entity ents[] = vwData.showSetDefineEntities();
			if (ents.length()==1) // in case there is only one entity
				entDefine = ents[0];
		}
		if (!entDefine.bIsValid()) 
		{
			reportMessage("\nError in "+scriptName()+": no define set entity found.");
		}
		
	// the defining entity is expected to be a genBeam	
		GenBeam gb = (GenBeam)entDefine;
		if (!gb.bIsValid())	
			reportMessage("\nError in "+scriptName()+": define set entity is not a genbeam.");
		
		else
		{// there was one entity, and this one entity is a genbeam	
			String strViewData = "ViewData";
			// now loop over all the ShopDrawViews and append a map to _Map for each
			for (int e=0; e<_Entity.length(); e++) 
			{
				ShopDrawView sdv = (ShopDrawView)_Entity[e];
				if (!sdv.bIsValid())
					continue;
				String strViewHandle = sdv.handle();
			// Compose map for view to adjust the coordSys set for the view
				Map mpViewData;
			// add view identification
				mpViewData.setString("ViewHandle",strViewHandle);
			// add a modified orientation of the view window, default is gb coordSys
				Vector3d vecXW = gb.vecX();
				Vector3d vecYW = gb.vecY();
				Vector3d vecZW = gb.vecZ();
				
			
			// SW
			if (nIso==0)
			{
				vecXW = -gb.vecY()-dIsoFactor*gb.vecZ();
				vecYW = gb.vecX()+dIsoFactor*gb.vecY()-gb.vecZ();//;
				vecXW.normalize();
				vecYW.normalize();
				vecZW =vecXW.crossProduct(vecYW);
			}
			// SO
			else if (nIso==1)
			{
				vecXW = -gb.vecY()+dIsoFactor*gb.vecZ();
				vecYW = gb.vecX()-dIsoFactor*gb.vecY()-gb.vecZ();//;
				vecXW.normalize();
				vecYW.normalize();
				vecZW =vecXW.crossProduct(vecYW);
			}
			// NO			
			else if (nIso==2)
			{
				vecXW = gb.vecY()-dIsoFactor*gb.vecZ();
				vecYW = gb.vecX()+dIsoFactor*gb.vecY()+gb.vecZ();//;
				vecXW.normalize();
				vecYW.normalize();
				vecZW =vecXW.crossProduct(vecYW);
			}
			// NW			
			else
			{
				vecXW = -gb.vecY()-dIsoFactor*gb.vecZ();
				vecYW = gb.vecX()-dIsoFactor*gb.vecY()+gb.vecZ();//;
				vecXW.normalize();
				vecYW.normalize();
				vecZW =vecXW.crossProduct(-vecYW);
			}
			
					//	Vector3d vxArView[] = {vx,-vx,-vy,vy,vx,-vx,  
					//		vx-vy, vx+vy,-vx+vy,-vx-vy};
					//	Vector3d vyArView[] = {vy,vy, vz,vz,vz,vz,   
					//		vx+vy+vz, -vx+vy+vz,-vx-vy+vz,vx-vy+vz};
			
			mpViewData.setVector3d("vecXW",vecXW);
			mpViewData.setVector3d("vecYW",vecYW);
			mpViewData.setVector3d("vecZW",vecZW);
			// add a modified location of the view window
			Point3d ptW = gb.ptCen();//+0.5*gb.dL()*vecXW;
			mpViewData.setPoint3d("ptOrgW",ptW);
		// add a pline to the database to visualize where the view should be looking at
			//PLine pl(ptW+U(200)*vecYW, ptW, ptW+U(400)*vecXW);
			//EntPLine entPLine;
			//entPLine.dbCreate(pl);
			//entPLine.setColor(4);
			// now add ViewData[]\\ViewData to _Map
			_Map.appendMap(_kShopDrawViewDataShowSet + "\\" + strViewData + "[]" + "\\" + strViewData, 
			mpViewData); // add to _Map with special key
			}
		}
	// for debugging export map
		//_Map.writeToDxxFile(_kPathDwg+"\\"+scriptName() + "-" + _kShopDrawViewDataShowSet +".dxx",FALSE);
	}
	
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);		
	String sTxt = sIso;
	if (sDescr!="") 
		sTxt = T(sDescr);
	dp.draw(sTxt , _Pt0, _XW, _YW, 1,0);	
// do not draw anything during shopdraw generation
	if (_bOnGenerateShopDrawing==TRUE) { 
	return;
	}
	// display in normal block mode

	dp.color(12);
	dp.textHeight(U(40));
	dp.draw(scriptName() + ": " + sIso, _Pt0, _XU, _YU, 1,-3,_kDevice );
	dp.draw(T("|This TSL overrides the view direction and the description of the view.|"), _Pt0, _XU, _YU, 1,-6,_kDevice );

#End
#BeginThumbnail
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
/`HHHH`****`"BBB@#__9
`


#End
