#Version 8
#BeginDescription
#Versions
Version 1.0 08.11.2021 HSB-13744 initial version to display the center of gravity in genbeam shopdrawings , Author Thorsten Huck
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords Center of Gravity;COG;Schwerpunkt
#BeginContents
//region <History>
// #Versions
// 1.0 08.11.2021 HSB-13744 initial version to display the center of gravity in genbeam shopdrawings , Author Thorsten Huck

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>

// <summary Lang=en>
// This displays the center of gravity in a shopdraw view
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "sd_COG")) TSLCONTENT
//endregion

//region Constants 
	U(1,"mm");	
	int bDebug = _bOnDebug;
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end Constants//endregion

//region Properties
	String sStereotypeName=T("|Stereotype|");	
	PropString sStereotype(nStringIndex++, "*", sStereotypeName);	
	sStereotype.setDescription(T("|Defines the Stereotype|"));
	sStereotype.setCategory(category);
	
	String sViewName=T("|View|");	
	String sViews[] = { T("|X-Axis|"), T("|Y-Axis|"), T("|Z-Axis|"), T("|Any View Direction|")};
	PropString sView(nStringIndex++, sViews, sViewName,2);	
	sView.setDescription(T("|Defines the view direction of the COG dimension|"));
	sView.setCategory(category);
	
category = T("|Symbol|");	
	String sSizeName=T("|Size|");	
	PropDouble dSize(nDoubleIndex++, U(60), sSizeName);	
	dSize.setDescription(T("|Defines the Size of the symbol|"));
	dSize.setCategory(category);
	
	String sColorName=T("|Color|");	
	PropInt nColor(nIntIndex++, 1, sColorName);	
	nColor.setDescription(T("|Defines the Color|"));
	nColor.setCategory(category);
	
	
	
	
//End Properties//endregion 


//region bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		reportNotice(TN("|NOTE| ") + scriptName() + T(" |is a ruleset tsl and not to be inserted in modelspace!|"));
		
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());	
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(sLastInserted);					
		}	
	// standard dialog	
		else	
			showDialog();
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint();
		_ThisInst.setColor(3);		
		return;
	}	
// end on insert	__________________//endregion	


//region mapIO: support property dialog input via map on element creation
	{
		int bHasPropertyMap = _Map.hasMap("PROPSTRING[]")&& _Map.hasMap("PROPDOUBLE[]") && _Map.hasMap("PROPINT[]") ;
		if (_bOnMapIO)
		{ 
			if (bHasPropertyMap)
				setPropValuesFromMap(_Map);	
			showDialog();
			_Map = mapWithPropValues();
			return;
		}
		else if (_Entity.length()>0 && _GenBeam.length()<1)
		{ 
			reportMessage("\nset from map: " + _Map);
			setPropValuesFromMap(_Map);
		}	
	}		
//End mapIO: support property dialog input via map on element creation//endregion 



// the multipage entity
	Entity entCollector;

// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

// get the defining entity
	Entity entDef;
	GenBeam gbDef;
	
	
// model insert (debugging)
	if (_GenBeam.length()>0)
	{
		gbDef = _GenBeam[0];
		entDef = gbDef ;	
		bDebug=true;	
		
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
			entCollector = _Entity[0];
			setDependencyOnEntity(entCollector);
		}	
	}
// shopdraw mode
	else if (_Entity.length()>0)
	{
		entDef = _Entity[0];
		gbDef =(GenBeam)entDef;
		if (!gbDef.bIsValid())
		{
			reportMessage("\n" + scriptName() + " " + T("|No defining genbeam found|"));
			return;
		}

	// Viewport Data: get entCollector from map
		Map map = _Map.getMap("Generation");	
		entCollector=map.getEntity("entCollector");				
	}

// error reporting
	if (!entDef.bIsValid())
	{
		reportMessage("\n" + scriptName() + ": " +T("|Could not find defining entity.|"));
		eraseInstance();
		return;
	}

// the coordSys vectors of the defining entity, may be realigned and overwritten in dependency of the main view
	CoordSys csDef = gbDef.coordSys();
	Vector3d vecX = csDef.vecX();
	Vector3d vecY = csDef.vecY();
	Vector3d vecZ = csDef.vecZ();
	Point3d ptCen = gbDef.ptCen();//ptCentreOfGravity();

	Body bdDef = gbDef.envelopeBody(false, true);

	String sParentKey = scriptName();
	String stereotype = sStereotype.length() > 0 ? sStereotype : "*";
	int nViewDirection = sViews.findNoCase(sView ,- 1);
	if (nViewDirection < 0)nViewDirection = 2; // Z-Axis is default

	
//region Version 22 compatibility: Version does not support ptCentreOfGravity
	if (1)
	{ 
		Map mapIO;
		Map mapEntities;
		mapEntities.appendEntity("Entity", gbDef);
		mapIO.setMap("Entity[]",mapEntities);
		TslInst().callMapIO("hsbCenterOfGravity", mapIO);
		ptCen = mapIO.getPoint3d("ptCen");// returning the center of gravity
		//double dWeight = mapIO.getDouble("Weight");// returning the weight			
	}
//endregion 

//region Collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};
	String sUserIDs[] ={ "", "", ""};
// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		//if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");
		vecXViews.setLength(0);
		vecYViews.setLength(0);
		sUserIDs.setLength(0);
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
			String sUserId =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();;
			vecXViews.append(cs.vecX());
			vecYViews.append(cs.vecY());
			sUserIDs.append(sUserId);		
			//if(bDebug)reportMessage("\n		"+ " ID: " + sUserId  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());
		}
	}		
//End // collect viewData from the entCollector//endregion 

//End Part #1//endregion 


//region Loop views
	


	for (int v=0;v<vecXViews.length();v++) 
	{ 
		Vector3d vecXView = vecXViews[v]; 
		Vector3d vecYView = vecYViews[v]; 
		Vector3d vecZView = vecXView.crossProduct(vecYView);
	
	// limit to selected view direction
		if (!vecZView.isParallelTo(vecZView) && !vecZView.isPerpendicularTo(vecZView)){ continue;} // no ISO views
		else if (nViewDirection==0 && !vecZView.isParallelTo(vecX)){ continue;}
		else if (nViewDirection==1 && !vecZView.isParallelTo(vecY)){ continue;}
		else if (nViewDirection==2 && !vecZView.isParallelTo(vecZ)){ continue;}

		CoordSys csRot; csRot.setToRotation(90, vecZView, ptCen);
		PlaneProfile pp = bdDef.shadowProfile(Plane(ptCen, vecZView));
		PLine rings[] = pp.allRings(true, false);
		
	// add symbol
		if (dSize>0)
		{ 
			PLine plines[0];
			plines.append(PLine(ptCen - vecXView * .5 * dSize, ptCen + vecXView * .5 * dSize));
			plines.append(PLine(ptCen - vecYView * .5 * dSize, ptCen + vecYView * .5 * dSize));
			
			double r = dSize * .25;
			double b = r * cos(50);
			double a = sqrt(pow(r, 2) - pow(b, 2));
			PLine pl(vecZView);
			pl.addVertex(ptCen - vecXView * b + vecYView * a);
			pl.addVertex(ptCen + vecXView * b + vecYView * a, ptCen+vecYView*r);
			
			for (int i=0;i<4;i++) 
			{ 
				pl.transformBy(csRot);
				plines.append(pl);
			}//next i
			
			
			
			
			
			for (int i=0;i<plines.length();i++) 
			{ 
				PLine plShape = plines[i];
				plShape.vis(i); 

				DimRequestPLine dr(sParentKey, plShape, nColor); 
				//dr.setStereotype(stereotype);
				dr.addAllowedView(vecZView, true);
				addDimRequest(dr); // append to shop draw engine collector 				
			}//next i
			
			
			
		}
		
		
		
		
	// add dimlines in X and Y of view	
		for (int xy=0;xy<2;xy++) 
		{ 
			Vector3d vecDir = xy == 0 ? vecXView : vecYView;
			Vector3d vecPerp = xy == 0 ? vecYView : -vecXView;
			
			Point3d pts[] = bdDef.extremeVertices(vecDir);
			pts.append(ptCen);

			if(bDebug)reportMessage("\n		"+pts.length() +" points, stereotype " + stereotype  + " vecDir: " + vecDir+ " vecPerp " + vecPerp);


			for (int p=0;p<pts.length();p++) 
			{ 
				Point3d pt = pts[p];//
				vecPerp.vis(pt,1);
				if (rings.length()>0)
				{ 
					Point3d _pts[] = Line(pt, vecPerp).orderPoints(rings.first().intersectPoints(Plane(pt, vecDir)));
					if (_pts.length()>0)pt = _pts.last();					
				}

				
				DimRequestPoint dr(sParentKey, pt, vecDir, vecPerp); 
				dr.setStereotype(stereotype);
				dr.addAllowedView(vecZView, true);
				if (v==0)dr.vis(xy==0?1:3);
				addDimRequest(dr); // append to shop draw engine collector  
			}//next p 

			
		}//next xy
		
		
		
		vecZView.vis(ptCen, v);
		
		 
	}//next v
		
//endregion 



	
	
	ptCen.vis(1);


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
        <int nm="BreakPoint" vl="318" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-13744 initial version to display the center of gravity in genbeam shopdrawings" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="11/8/2021 2:40:12 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End