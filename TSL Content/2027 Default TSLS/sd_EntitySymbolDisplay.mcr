#Version 8
#BeginDescription
Displays dimrequests defined by tsl's attached to the defining entity. only to be applied to shopdrawing block defnitions

#Versions
Version 5.3 11.12.2024 HSB-22607 debug message removed
5.2 09/09/2024 HSB-22607: Support transparency for open plines
Version 5.1 14.08.2024 HSB-22538 accept planeprofiles with no specified view direction
5.0 25.01.2024 HSB-21120 box size on text tags enhanced

4.9 18.01.2024 HSB-21146: subtract explicitely openings 
4.8 20.06.2023 HSB-19193: Fix bug when drawing pline 
4.7 09.05.2023 HSB-18930 requests unified, 'Fit In View' option added: supports scaling of textheight, block and pline symbol if  textheight > 0, redundant override flag introduced HSB-7022 not supported anymore
4.6 28.05.2021 HSB-12029: for planeprofiles apply transparency to display object dp
4.5 18.04.2021 HSB-11594: provide flag to indicate if maprequest to be shown when visible (viewdir same as dir of viewport) or to be shown when hidden (viewdir opposite of dir of viewport) 
4.4 17.03.2021 HSB-11232: Add property Stereotype to define the stereotypes to be included or display
4.3 15.03.2021 HSB-11204: add property HatchPattern and HatchScale for "PlaneProfile"
4.2 18.01.2021 HSB-10382 supporting linetype scale, bugfix draw planeprofile as curves















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 5
#MinorVersion 3
#KeyWords Shopdrawing;Multipage;Blockspace; Symbol;Dimrequest
#BeginContents
//region Part #1

/// <summary Lang=de>
/// Dieses TSL stellt die Oberflächenqualität und die Faserrichtung dar.
/// </summary>

/// <insert=de>
/// hsbCAD Ansichtsfenster im Blockeditor wählen
/// </insert>


/// History
// #Versions
// 5.3 11.12.2024 HSB-22607 debug message removed , Author Thorsten Huck
// 5.2 09/09/2024 HSB-22607: Support transparency for open plines Marsel Nakuci
// 5.1 14.08.2024 HSB-22538 accept planeprofiles with no specified view direction , Author Thorsten Huck
// 5.0 25.01.2024 HSB-21120 box size on text tags enhanced , Author Thorsten Huck
// 4.9 18.01.2024 HSB-21146: subtract explicitely openings Author: Marsel Nakuci
// 4.8 20.06.2023 HSB-19193: Fix bug when drawing pline Author: Marsel Nakuci
// 4.7 09.05.2023 HSB-18930 requests unified, 'Fit In View' option added: supports scaling of textheight, block and pline symbol if  textheight > 0,  redundant override flag introduced HSB-7022 not supported anymore , Author Thorsten Huck
// Version 4.6 28.05.2021 HSB-12029: for planeprofiles apply transparency to display object dp Author: Marsel Nakuci
// Version 4.5 18.04.2021 HSB-11594: provide flag to indicate if maprequest to be shown when visible (viewdir same as dir of viewport) or to be shown when hidden (viewdir opposite of dir of viewport) Author: Marsel Nakuci
// Version 4.4 17.03.2021 HSB-11232: Add property Stereotype to define the stereotypes to be included or display Author: Marsel Nakuci
// Version 4.3 15.03.2021 HSB-11204: add property HatchPattern and HatchScale for "PlaneProfile" Author: Marsel Nakuci
// 4.2 18.01.2021 HSB-10382 supporting linetype scale, bugfix draw planeprofile as curves
/// <version value="4.1" date="16Dec2020" author="randy.laplante@hsbcad.com"> HSB-10171 added support for TussEntity </version>
/// <version value="4.0" date="30sep2020" author="thorsten.huck@hsbcad.com"> HSB-8835: bugfix duplicating text </version>
/// <version value="3.9" date="20mar20" author="marsel.nakuci@hsbcad.com"> HSB-7022: read flag sAllowOverwrite if published </version>
///<version  value="3.8" date="11.12.19" author="thorsten.huck@hsbcad.de"> support PlaneProfile in mapRequest </version>
///<version  value="3.7" date="17jul19" author="thorsten.huck@hsbcad.de"> bugfix plines projected to world ucs </version>
///<version  value="3.6" date="05apr19" author="thorsten.huck@hsbcad.de"> debug reporting enhanced, catching invalid text orientations </version>
///<version  value="3.5" date="01apr19" author="thorsten.huck@hsbcad.de"> bugfix drawing plane profiles </version>
///<version  value="3.4" date="06mar19" author="thorsten.huck@hsbcad.de"> bugfix drawing polylines </version>
///<version  value="3.3" date="05mar19" author="thorsten.huck@hsbcad.de"> scaled planeprofile requests support transparency </version>
///<version  value="3.2" date="20feb19" author="thorsten.huck@hsbcad.de"> HSBCAD-417 requests can now be tagged with the object handle to ensure the request is only proceeded if the defining entity is tagged. This comes handy when a tsl defines multiple requests linked to different entities </version>
///<version  value="3.1" date="07feb19" author="thorsten.huck@hsbcad.de"> Device mode of text requests honours no device mode </version>
///<version  value="3.0" date="06feb19" author="thorsten.huck@hsbcad.de"> new argument 'Transparency' supported for dimRequest Pline, new option transparency added for text back ground </version>
///<version  value="2.9" date="26mar18" author="thorsten.huck@hsbcad.de"> block projected to XY-World </version>
///<version  value="2.8" date="23mar18" author="thorsten.huck@hsbcad.de"> supports block display </version>
///<version  value="2.7" date="07feb17" author="thorsten.huck@hsbcad.de"> _kDeviceX mode introduced </version>
///<version  value="2.6" date="21sept16" author="thorsten.huck@hsbcad.de"> supports exclusive view direction of map based dimension requests (option 'AlsoReverseDirection')</version>
///<version  value="2.5" date="31may16" author="thorsten.huck@hsbcad.de"> supports map based override if child tsls should be collected (freight) </version>
///<version  value="2.4" date="15apr16" author="thorsten.huck@hsbcad.de"> debug message removed </version>
///<version  value="2.3" date="24mar16" author="thorsten.huck@hsbcad.de"> solid filled text background increases collision test distance </version>
///<version  value="2.2" date="24mar16" author="thorsten.huck@hsbcad.de"> new property to draw a solid filled text background </version>
///<version  value="2.1" date="16mar16" author="thorsten.huck@hsbcad.de"> map based dimension requests are now alos taken from a defining tsl instance </version>
///<version  value="2.0" date="20oct15" author="thorsten.huck@hsbcad.de"> new property to prevent text collsions </version>
///<version  value="1.9" date="02jun15" author="thorsten.huck@hsbcad.de"> new options to exclude text and/or polylines from tsl based requests </version>
///<version  value="1.8" date="01jun15" author="thorsten.huck@hsbcad.de"> bugfix text orientation </version>
///<version  value="1.7" date="09feb15" author="th@hsbCAD.de"> bugfix linked tsl's of genbeam </version>
///<version  value="1.6" date="30jan15" author="th@hsbCAD.de"> all Polyines are projected to Z=0 </version>
///<version  value="1.5" date="02dec14" author="th@hsbCAD.de"> bugfix text and polylines are projected to the shopdrawing plane </version>
///<version  value="1.4" date="02dec14" author="th@hsbCAD.de"> tsl properties can be used as overrides to the text properties of the defining entity </version>
///<version  value="1.3" date="01dec14" author="th@hsbCAD.de"> bugfix genbeam support </version>
///<version  value="1.2" date="10jan14" author="th@hsbCAD.de"> debug messages removed </version>
///<version  value="1.1" date="09dec13" author="th@hsbCAD.de"> bugfix pline display more tolerant </version>
///<version  value="1.0" date="18apr13" author="th@hsbCAD.de"> initial </version>

//region Constants 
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
	
	String k;
//end Constants//endregion

//region Properties
// display
	category = T("|Display|");
	PropString sDimStyle(nStringIndex++,_DimStyles.sorted(),T("|Dimstyle|"));
	sDimStyle.setCategory(category);
	
	PropInt nColor(nIntIndex++, 3, T("|Color|"));	
	nColor.setDescription(T("|-2 = byEntity|"));	
	nColor.setCategory(category);

// exclude lists
	category= T("|Exclude Definitions|");
	
	PropString sExcludeTextTsl(nStringIndex++,"",T("|Exclude Text of TSL's|"));
	sExcludeTextTsl.setDescription(T("|Any text defined by the specified tsl will not be displayed.|"));
	sExcludeTextTsl.setCategory(category);
	
	PropString sExcludePLineTsl(nStringIndex++,"",T("|Exclude polyline of TSL's|"));
	sExcludePLineTsl.setDescription(T("|Any polyline defined by the specified tsl will not be displayed.|"));
	sExcludePLineTsl.setCategory(category);
	
	// HSB-11232: stereotypes
	category= T("|Include Definitions|");
	String sStereotypeName=T("|Stereotype|");	
	PropString sStereotype(4, "", sStereotypeName);	
	sStereotype.setDescription(T("|Defines the Stereotypes to be included. If stereotypes are defined only these maprequests will be displayed. This property has precedence over exclude properties|"));
	sStereotype.setCategory(category);
// Text properties
	category = T("|Text|");
	
	PropDouble dTxtH(nDoubleIndex++,U(20),T("|Text Height|"));
	dTxtH.setDescription(T("|0 = byEntity|"));
	dTxtH.setCategory(category);	

	PropInt nColorBack(nIntIndex++, 0, T("|Background Color|"));	
	nColorBack.setDescription(T("|Sets the background color of texts, 0 = deactivated|"));	
	nColorBack.setCategory(category);

	String sTransparencyName=T("|Transparency|");	
	PropInt nTransparency(nIntIndex++, 0, sTransparencyName);	
	nTransparency.setDescription(T("|Defines the transparency of the text background|") + T(" |0 = solid|"));
	nTransparency.setCategory(category);
	

	String sStrategies[] = {T("|Disabled|"), T("|X-Axis|"),T("|Y-Axis|"),T("|Polar|")};
	String sStrategyName=T("|Collision Prevention|");
	PropString sStrategy(nStringIndex++,sStrategies,sStrategyName);
	sStrategy.setDescription(T("|Defines the strategy how a potential collision of texts will be resolved.|"));
	sStrategy.setCategory(category);
							
//End Properties//endregion 

//region OnInsert

	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		Entity ents[0];
		String sPrompt = T("|Select a Shopdraw View|");
		if (bDebug)sPrompt += " or an entity for debugging";
		
		PrEntity ssE(sPrompt, ShopDrawView());
		if (bDebug)ssE.addAllowedClass(Entity());
		if (ssE.go())
			ents = ssE.set();		
		
		if (ents.length()<1)
		{ 
			ssE = PrEntity (TN("|Select debug entity|"), Entity());
			if (ssE.go())
				ents = ssE.set();
			if (ents.length()==1)
			{ 
				_Entity.append(ents[0]);
				_Entity.append(getMultiPage(TN("|Select multipage of debug entity|")));
				_Pt0 = getPoint();
				return;				
			}
			

		}
		
		
		if (ents.length()<1)
		{	
			
			eraseInstance();
			return;
		}	

		
		_Entity.append(ents[0]);
		_Pt0 = getPoint();
		//mg.dbErase();
		return;	
	}
		
//endregion 

//Part #1 //endregion 

//region Part #2

// validate
	if (_Entity.length()<1)
	{
		eraseInstance();
		return;			
	}	

// the view		
	ShopDrawView sdv;
	MultiPage page;
	for (int i=0; i<_Entity.length(); i++)
	{
		if (_Entity[i].bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)_Entity[i];
		}
		else if (_Entity[i].bIsKindOf(MultiPage()))
		{
			page = (MultiPage)_Entity[i];
		}		
	}

	
//region Add debug multipage
	if (bDebug)
	{ 
	//region Trigger AddMultipage
		String sTriggerAddMultipage = T("|Add Multipage|");
		addRecalcTrigger(_kContextRoot, sTriggerAddMultipage );
		if (_bOnRecalc && _kExecuteKey==sTriggerAddMultipage)
		{
			page = getMultiPage();	
			if (_Entity.length()==2)
				_Entity[1] = page;
			else
				_Entity.append(page);
			setExecutionLoops(2);
			return;
		}//endregion	
		
	}
//endregion
	
	
	int bDebugModel;
	
	// get view data		
	int bError = 0; // 0 means FALSE = no error
	CoordSys ms2ps, ps2ms;
	
	MultiPageView view;
	if (page.bIsValid())
	{ 
		MultiPageView views[] = page.views();
		int nView = _ThisInst.color();
		if (nView > views.length() - 1 || nView < 0)nView = 0;
		if (views.length()>3)
			view = views[nView];
			
		Display dpx(1);
		dpx.textHeight(U(100));
		dpx.draw("\n" + scriptName() + " View " + nView + "\nSet view index by Instance Color", _Pt0, _XW,_YW,0,0);
		
		PLine pl = view.plShape();
		dpx.draw(pl);
		dpx.draw(PLine(pl.closestPointTo(_Pt0), _Pt0));
		
	}
	else if (!bError && !sdv.bIsValid()) 
		bError = 1;
	   
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
	// no viewData found
	if (!bError && nIndFound<0 && !page.bIsValid())
		bError = 2; 
	
	double dViewScale=1;
	Entity ents[0], entDefine;
	if (nIndFound>-1)
	{
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view
		dViewScale=vwData.dScale();
		// collect the entities of the view
		ents = vwData.showSetDefineEntities();
		if (ents.length()==1) // in case there is only one entity
				entDefine = ents[0];
	}
	else if (page.bIsValid())
	{ 
		view.plShape().vis(1);
		ms2ps = view.modelToView();
		dViewScale=view.viewScale();
		ents = view.showSet();
		if (ents.length()==1) // in case there is only one entity
			entDefine = ents[0];
	}
// in debug instnace mode		
	else if (!sdv.bIsValid())
	{ 
		bDebugModel = true;
		entDefine = _Entity[0];
		
//		entDefine.realBody().vis(2);
		if (entDefine.bIsKindOf(Sip()))
		{ 
			Sip sip = (Sip)entDefine;
			ms2ps = sip.coordSys();
		}
	}

// the inverse transformation
	ps2ms = ms2ps;
	ps2ms.invert();	
	Plane pnW(_PtW, _ZW);
	
	ps2ms.vis(2);
	
// the display	
	Display dpWhite(rgb(255,255,254)), dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	double dSize = dTxtH;	

// collection of exclude definitions text
	String sExcludeTextTsls[0]; 
	{
		String s = sExcludeTextTsl;
		int nCnt;
		while (s.token(nCnt)!="")
		{
			sExcludeTextTsls.append(s.token(nCnt).trimLeft().trimRight().makeUpper());
			nCnt++;
		}
	}
// collection of exclude definitions pline
	String sExcludePLineTsls[0]; 
	{
		String s = sExcludePLineTsl;
		int nCnt;
		while (s.token(nCnt)!="")
		{
			sExcludePLineTsls.append(s.token(nCnt).trimLeft().trimRight().makeUpper());
			nCnt++;
		}
	}	
// HSB-11232: collection of include Stereotypes
// if property is defined, only the given stereotypes will be included regardless of the exclusion rules
	String sStereotypeIncludes[0];
	{
		String s = sStereotype;
		int nCnt;
		while (s.token(nCnt)!="")
		{
			sStereotypeIncludes.append(s.token(nCnt).trimLeft().trimRight().makeUpper());
			nCnt++;
		}
	}
// setup display
	if (!entDefine.bIsValid())	
	{
		double dYFlag=0;
		double textHeight = dTxtH;
		dp.dimStyle(sDimStyle);
		if (dTxtH<=0)
			textHeight = U(30);
		dp.textHeight(textHeight);
//		else 
//			textHeight = dp.textHeightForStyle("O", sDimStyle);
	
	// draw hatch
		if (nColorBack>0)
		{
			double dXTxt = dp.textLengthForStyle(scriptName() + " " + T("|Setup|"), sDimStyle, textHeight);
			double dYTxt = textHeight;
			
			if (nColorBack!=7)
				dpWhite.color(nColorBack);
			PLine plRec;
			plRec.createRectangle(LineSeg(_Pt0-.5*(_XW*dXTxt +_YW*dYTxt),_Pt0+.5*(_XW*dXTxt +_YW*dYTxt )), _XW, _YW);
			plRec.offset(-.1 * dYTxt, true);
			//plRec.transformBy(_ZW*-U(1));	
			if (nTransparency>0)
				dpWhite.draw(PlaneProfile(plRec),_kDrawFilled, nTransparency);
			else 
				dpWhite.draw(PlaneProfile(plRec),_kDrawFilled);
			dpWhite.draw(plRec);	
			dp.color(nColor);
		}			
			
			
		dp.draw(scriptName() + " " + T("|Setup|"),_Pt0,_XW,_YW,0,dYFlag);

	// exclude tsls with text 
		if (sExcludeTextTsls.length()>0)
		{
			dYFlag-=4;
			dp.draw(T("|TSL's not displaying texts|") + ":",_Pt0,_XW,_YW,0,dYFlag);
			for (int i=0;i<sExcludeTextTsls.length();i++)
			{
				dYFlag-=3;
				dp.draw(" - " + sExcludeTextTsls[i],_Pt0,_XW,_YW,0,dYFlag);
			}
		}	
	// exclude tsls with pline 
		if (sExcludePLineTsls.length()>0)
		{
			dYFlag-=4;
			dp.draw(T("|TSL's not displaying polylines|")+ ":",_Pt0,_XW,_YW,0,dYFlag);
			for (int i=0;i<sExcludePLineTsls.length();i++)
			{
				dYFlag-=3;
				dp.draw(" - " + sExcludePLineTsls[i],_Pt0,_XW,_YW,0,dYFlag);
			}
		}			
		if (!bDebugModel)return;
	}
	
// collection of attached tsl's
	Entity entTools[0];
	TslInst tsls[0];	
	
// collect all attached tsl's of genbeam type
	if (entDefine.bIsKindOf(GenBeam()))
	{
		if (bDebug) reportMessage("\n"+ scriptName() + " defining entity " + entDefine.handle() + " of type "+ entDefine.typeDxfName());
		Group groups[] = entDefine.groups();
		int nGroupLoop = groups.length();
		if (nGroupLoop<1)nGroupLoop=1;
		// always loop at least once
		for ( int i = 0; i < nGroupLoop; i++)
		{
			Entity ents[0];
		// if the sip is assigned to a group limit the search to the sip groups	
			if (groups.length()>0) ents=groups[i].collectEntities( 0, TslInst(), _kModelSpace);
		// else search entire dwg	
			else ents=Group().collectEntities( 0, TslInst(), _kModelSpace);

			if (bDebug) reportMessage("\ngroup loop  " +nGroupLoop  + " has " +ents.length() +" entities");
		// cast tool collection to tsl
			for ( int j= 0; j< ents.length(); j++)
			{
				TslInst tsl= (TslInst)ents[j];
				String s = tsl.scriptName();
				
				//if (scriptName()=="__HSB__PREVIEW"  || (tsl==_ThisInst || s==scriptName()))
				if (tsl==_ThisInst || s==scriptName())
				{
					 continue;
				}
				if (groups.length()<1 || tsl.genBeam().find(entDefine)<0)continue;
				//reportMessage("\n" + tsl.scriptName() + " appended");
				if (tsls.find(tsl)<0)
					tsls.append(tsl);
			}

		}
		if (bDebug) reportMessage("\n"+ scriptName() + " reports " + tsls.length() + " tsl's on a defining " +  entDefine.typeDxfName());
	}
	
// define coordinate system of entity to choose between + and - vecX and vecY
	CoordSys csEnt;
	int bMustTransformTSLs = false;
	if (entDefine.bIsKindOf(Sip()))
	{
		Sip ent =(Sip)entDefine;
		csEnt = CoordSys(ent.ptCen(), ent.vecX(), ent.vecY(), ent.vecZ());
		entTools  = ent.eToolsConnected();
	}
	else if (entDefine.bIsKindOf(GenBeam()))
	{
		GenBeam ent =(GenBeam)entDefine;
		csEnt = CoordSys(ent.ptCen(), ent.vecX(), ent.vecY(), ent.vecZ());
		entTools  = ent.eToolsConnected();		
	}
	else if (entDefine.bIsKindOf(MassGroup()))
	{
		MassGroup ent =(MassGroup)entDefine;
		csEnt = ent.coordSys();
		entTools = ent.entity();
	}
	else if (entDefine.bIsKindOf(TslInst()))
	{
		TslInst ent =(TslInst)entDefine;
		csEnt = ent.coordSys();
		
	// suppress linked (tsl)tools if flagged in map of defining tsl (freight truck and packages)
		Entity ents[]= ent.entity();
		for(int i=0;i<ents .length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			if (tsl.bIsValid() && tsl.map().getInt("SuppressChildDimRequests")){continue;}
			else	entTools.append(ents[i]);
		}
		
	// append the defining tsl as well if it has dimRequests and is not excluded
		if (ent.map().hasMap("DimRequest[]"))
			tsls.append(ent);	
				
	}
	else if (entDefine.bIsKindOf(MassElement()))
	{
		MassElement ent =(MassElement)entDefine;
		csEnt = ent.coordSys();
	}
	else if (entDefine.bIsKindOf(Element()))
	{
		Element ent =(Element)entDefine;
		csEnt = ent.coordSys();
		tsls = ent.tslInst();			
	}
	else if (entDefine.bIsKindOf(MetalPartCollectionEnt()))
	{
		MetalPartCollectionEnt mce =(MetalPartCollectionEnt)entDefine;
		MetalPartCollectionDef ent = mce.definition();
		csEnt = mce.coordSys();
		tsls = ent.tslInst();			
	}
	else if(entDefine.bIsKindOf(TrussEntity()))
	{
		TrussEntity te =(TrussEntity)entDefine;
		TrussDefinition ent = te.definition();
		csEnt = te.coordSys();
		tsls = ent.tslInst();	
		bMustTransformTSLs = true;
	}
	/*
	else if (entDefine.bIsKindOf(MasterPanel()))
	{
		MasterPanel ent =(MasterPanel)entDefine;
		csEnt = ent.coordSys();
	}
	else if (entDefine.bIsKindOf(ChildPanel()))
	{
		ChildPanel ent =(ChildPanel)entDefine;
		csEnt = ent.coordSys();
	}
	*/

// ref point
	Point3d ptRef = _Pt0;
	Vector3d vx = csEnt.vecX();
	Vector3d vy = csEnt.vecY();
	Vector3d vz = csEnt.vecZ();
	
	CoordSys csTransformFromDefinition;
	csTransformFromDefinition.setToAlignCoordSys(_PtW, _XW, _YW, _ZW, csEnt.ptOrg(), vx, vy, vz);

	if (bDebug)
	{ 
		vx.vis(ptRef, 1);
		vy.vis(ptRef, 3);
		vz.vis(ptRef, 150);
		
	}

// collect connected tsl's
	for (int i=0;i<entTools .length();i++)
	{
		TslInst tsl = (TslInst)entTools[i];
		if (tsl.bIsValid() && tsls.find(tsl)<0)	
			tsls.append(tsl);
	}


	if (bDebug) reportMessage("\n"+ scriptName() + " reports " + tsls.length() + " tsl's on a defining " +entDefine.typeDxfName());

// declare an array of profiles to avoid text interferences
	PlaneProfile ppProtect;
	int nStrategy = sStrategies.find(sStrategy,0);

//Part #2 //endregion 

//region Part #3
	
// collect dimrequests from attached tsl's and draw if view direction matches
	Map  mapRequests;
	String sParentKey=scriptName();
	
	for (int t=0;t<tsls.length();t++)
	{
	//region TSL

	// do not perform dimRequest of graindirection for KLH
		String sName= tsls[t].scriptName().makeUpper();
	
	// flag if text and/or pline to be processed	
		int bDrawText=true;
		int bDrawPLine=true;
		
		if(sStereotypeIncludes.length()==0)
		{ 
			// no stereotype rule is defined, keep the existing behaviour
			if (sExcludeTextTsls.find(sName)>-1)
				bDrawText=false;
			if (sExcludePLineTsls.find(sName)>-1)
				bDrawPLine =false;
		}
		if (bDebug) reportMessage("\n"+ scriptName() + " query " + sName + " flags: bDrawPLine "+ bDrawPLine);
		
	// get all dim Requests	
		mapRequests= tsls[t].map().getMap("DimRequest[]");
		if (bDebug) 
			reportMessage("\n"+ scriptName() + " has requests "+ mapRequests.length());
		
		if (mapRequests.length()<1)continue;
		
		if (bMustTransformTSLs) mapRequests.transformBy(csTransformFromDefinition);

	//END TSL //endregion 

	// Loop Requests
		for (int i=0;i<mapRequests.length();i++)
		{
			Map m = mapRequests.getMap(i);
			int bOk = true; // a flag if the request is well defined
			
		//region Check Stereotype
			if(sStereotypeIncludes.length()>0)
			{ 
				k = "Stereotype";
				if(m.hasString(k))
				{ 
					String sStereotypeThis = m.getString(k);
					sStereotypeThis.makeUpper();
					if(sStereotypeIncludes.find(sStereotypeThis)<0)
					{ 
						// not included continue;
						continue;
					}
				}
				else
				{ 
					continue;
				}
			}				
		//endregion 	

		//region View
		// allow only requests which match the ParentUID or are not tagged with parentUID
			String sParentUID = m.getString("ParentUID");
			if (sParentUID.length()>0 && sParentUID!=entDefine.handle())continue;			
			
		// get allowed view direction and flag if reverese view is allowed (default = true)
			Vector3d vzView = _ZW;
			
			k = "AllowedView"; 
			int bHasAllowedView=m.hasVector3d(k);
			if (bHasAllowedView)
				vzView = m.getVector3d(k);
			int bAlsoReverseView = true;
			k = "AlsoReverseDirection"; if (m.hasInt(k))bAlsoReverseView= m.getInt(k);
		
		// test view	!bDebug && 	
			// HSB-22538 accept planeprofiles with no specified view direction
			if ( bHasAllowedView && 
				(!vzView.isParallelTo(ps2ms.vecZ()) || 
				(bAlsoReverseView==false && !vzView.isCodirectionalTo(ps2ms.vecZ())))) 
				{
					continue;
				}

		//region HSB-11594 
			k = "ShowForDirOfView"; 
			if (m.hasInt(k))
			{
				if(!m.getInt(k))
				{ 
					// dont show for same direction of view is selected
					// if same direction then skip
					if ( vzView.isCodirectionalTo(ps2ms.vecZ()))continue;
				}
			}
			k = "ShowForOppositeDirOfView"; 
			if (m.hasInt(k))
			{
				if(!m.getInt(k))
				{ 
					// dont show for opposite direction of view is selected
					// if same direction as opposite direction of view skip
					if ( vzView.isCodirectionalTo(-ps2ms.vecZ()))continue;
				}
			}
		//endregion	
			if(bDebug)reportMessage("\n"+ sName + " accepted request "+ i);	
		//END View and LineType//endregion 

		//region Display
		// Display properties
			int color = nColor;
			double textHeight = dTxtH;// initialize text height by text height property
			double textHeightSource = dTxtH;
			String dimStyle=sDimStyle;
			String sLineType;
			double dLineTypeScale;			
			int nt; // transparency
			int nDrawFilled;
			
			k = "color";	if (m.hasInt(k))		color = m.getInt(k);
			k = "Transparency";	if (m.hasInt(k))	nt = m.getInt(k);
			k = "DrawFilled";	if (m.hasInt(k))	nDrawFilled = m.getInt(k);
			k = "dimStyle";	if (m.hasString(k))		dimStyle = m.getString(k);
			k = "textHeight";	if (m.hasDouble(k) && textHeight<=0)	textHeight = m.getDouble(k);
			k = "textHeight";	if (m.hasDouble(k))		textHeightSource = m.getDouble(k);
			k = "lineType"; if (m.hasString(k))			sLineType= m.getString(k);
			k = "lineTypeScale"; if (m.hasDouble(k))	dLineTypeScale= m.getDouble(k);

		// Display
			Display dp(color);
			if(_DimStyles.findNoCase(dimStyle,-1)<0)
				dimStyle = _DimStyles.first();
			dp.dimStyle(dimStyle);
			if (textHeight<=0)
				textHeight =dp.textHeightForStyle("O",dimStyle);
			dp.textHeight(textHeight);

			if (_LineTypes.findNoCase(sLineType,-1)>-1)
			{
				if (dLineTypeScale>0)	dp.lineType(sLineType,dLineTypeScale);
				else					dp.lineType(sLineType);
			}

			if (bDebug) reportMessage("\n"+ scriptName() + " requesting...");				
		//endregion 
		
		//region PLine Request
			if (m.hasPLine("pline") && bDrawPLine)
			{
				PLine pl = m.getPLine("pline");	
				int isClosed = pl.isClosed();
				pl.transformBy(ms2ps);
				pl.projectPointsToPlane(pnW,_ZW);
				if (pl.length() < pow(dEps, 2))continue;
				
			// scale if this is required
				CoordSys csScale;
				if (m.hasPoint3d("ptScale"))
				{
					Point3d ptScale= m.getPoint3d("ptScale");
					ptScale.transformBy(ms2ps);
					double dScale =1/dViewScale;
					
				// modify scale factor for 'Fit in View' of viewport in blockspace	
					if (textHeightSource>0)
						dScale *= textHeight / textHeightSource;
					
					CoordSys cs = pl.coordSys();
					csScale.setToAlignCoordSys(ptScale,cs.vecX() ,cs.vecY(),cs.vecZ(),ptScale,cs.vecX() *dScale ,cs.vecY()*dScale ,cs.vecZ()*dScale );
					pl.transformBy(csScale);											
				}
				
			// draw profile					
				if (isClosed)
				{
					PlaneProfile pp(pl);
					pp.transformBy(csScale);
					
					if (nt>0)
					{
						dp.draw(pp,nDrawFilled, nt);
						dp.draw(pl);
					}
					else if (nDrawFilled!=0)// 1.1
						dp.draw(pp, nDrawFilled);
					else
					{
						// HSB-19193
						dp.draw(pl);
					}
						
					if (bDebug && page.bIsValid())// debug
					{ 
						dp.color(3);
						dp.draw(PLine(pp.closestPointTo(_Pt0), _Pt0));
					}
				}
			// draw pline
				else
				{
					if(nt>0)
					{
						// HSB-22607: Support transparency for open plines
						dp.transparency(nt);
					}
					dp.draw(pl);	
					if (bDebug && page.bIsValid())// debug
					{ 
						dp.color(2);
						dp.draw(PLine(pl.closestPointTo(_Pt0), _Pt0));
					}
				}
			}			
			
		//endregion 
		
		//region PlaneProfile Request
			else if (m.hasPlaneProfile("PlaneProfile"))
			{
				PlaneProfile pp = m.getPlaneProfile("PlaneProfile");

				// HSB-11204
				int nHatchPattern=-1;
				if(m.hasString("HatchPattern"))
				{
					String sHatchPattern = m.getString("HatchPattern");
					nHatchPattern = _HatchPatterns.find(sHatchPattern);
				}
			// scale if this is required
				if (m.hasPoint3d("ptScale"))
				{
					Point3d ptScale= m.getPoint3d("ptScale");
					double dScale =1/dViewScale;
					
				// modify scale factor for 'Fit in View' of viewport in blockspace	
					if (textHeightSource>0)
						dScale *= textHeight / textHeightSource;	
					
					CoordSys csScale;
					CoordSys cs = pp.coordSys();
					csScale.setToAlignCoordSys(ptScale,cs.vecX() ,cs.vecY(),cs.vecZ(),ptScale,cs.vecX() *dScale ,cs.vecY()*dScale ,cs.vecZ()*dScale );	
					pp.transformBy(csScale);												
				}
				
				pp.transformBy(ms2ps);
				pp.project(pnW, _ZW, dEps);	
				
				// HSB-22538 accept planeprofiles with no specified view direction
				if (!bHasAllowedView && pp.coordSys().vecZ().dotProduct(_ZW)<0)
				{ 
					Vector3d vecZM = ms2ps.vecZ();
					if (vecZM.isPerpendicularTo(_ZW) || vecZM.isPerpendicularTo(_XW))
					{
						continue;
					}
				}
				
				
				//{Display dpx(2); dpx.draw(pp,_kDrawFilled,20);}
				
			// draw profile	
				if(nHatchPattern>-1)
				{ 
					double dHatchScale = 1;
					k = "HatchScale"; if (m.hasDouble(k))	dHatchScale= m.getDouble(k);

					Hatch hatch(_HatchPatterns[nHatchPattern], dHatchScale);
					if(nt>0)// HSB-12029
						dp.transparency(nt);
					dp.draw(pp,hatch);
					dp.transparency(0);
				}
				else
				{ 
					// HSB-21146: subtract explicitely openings
					PLine plOps[]=pp.allRings(false,true);
					for (int ipl=0;ipl<plOps.length();ipl++) 
					{ 
						pp.joinRing(plOps[ipl],_kSubtract);
					}//next ipl
					if (nt>0)
						dp.draw(pp,nDrawFilled, nt);
					else if (nDrawFilled!=0)// 1.1
						dp.draw(pp,nDrawFilled);
					else
						dp.draw(pp);
				}
			}
		//endregion 

		//region Block Request
			else if (m.hasString("BlockName"))
			{ 	
				m.transformBy(ms2ps);
				String sBlockName = m.getString("BlockName");
				Point3d ptLoc;

				k = "ptLocation"; if (m.hasPoint3d(k)) ptLoc = m.getPoint3d(k); else bOk = false;
				if (!bOk)
				{ 
					String err = TN("|Block Request not well defined| " + sName);
					reportMessage(err);
					continue;
				}
				ptLoc.transformBy(_ZW*_ZW.dotProduct(_PtW-ptLoc));


				Vector3d vecXB = _XW, vecYB = _YW;
				k = "vecX"; if (m.hasVector3d(k)) vecXB = m.getVector3d(k);
				k = "vecY"; if (m.hasVector3d(k)) vecYB = m.getVector3d(k);	
				
			// Get/Set Scale
				double dScale =1/dViewScale;

			// modify scale factor for 'Fit in View' of viewport in blockspace if static height is given	
				if (textHeight>0)
				{ 
					LineSeg seg = Block(sBlockName).getExtents();
					double dY = abs(_YW.dotProduct(seg.ptEnd() - seg.ptStart()));
					dScale = textHeight / dY;
				}
			
				vecXB.normalize();
				vecYB.normalize();	
				vecXB *= dScale;
				vecYB *= dScale;	

				Vector3d vecZB = vecXB.crossProduct(vecYB);

				dp.draw(Block(sBlockName), ptLoc,vecXB, vecYB, vecZB);
				
				if (bDebug)
				{ 
					dp.color(4);
					dp.draw(PLine(ptLoc, _Pt0));
					dp.draw("Block:" +sBlockName, _Pt0, _XW,_YW,0,1.2);
					
				}
				
			}				
		//endregion 

		//region Text Request
			else if (m.hasString("text") && bDrawText)
			{
			// Validate request
				Vector3d vecX=_XW, vecY=_YW;
				Point3d ptLoc;

				String sTxt = m.getString("text");
				k = "ptLocation"; if (m.hasPoint3d(k)) ptLoc = m.getPoint3d(k); else bOk = false;
				if (!bOk)
				{ 
					String err = TN("|Text Request not well defined| " + sName);
					reportMessage(err);
					continue;
				}

			// Optional parameters
				k = "vecX"; if (m.hasVector3d(k)) vecX = m.getVector3d(k);
				k = "vecY"; if (m.hasVector3d(k)) vecY = m.getVector3d(k);			
				int nDeviceMode = m.getInt("deviceMode");
				double dXFlag = m.getDouble("dXFlag");
				double dYFlag = m.getDouble("dYFlag");
			
			// scale if this is required
				if (m.hasPoint3d("ptScale"))
				{
					Point3d ptScale= m.getPoint3d("ptScale");
					double dScale =1/dViewScale;
					
				// modify scale factor for 'Fit in View' of viewport in blockspace	
					if (textHeightSource>0)
						dScale *= textHeight / textHeightSource;
						
					CoordSys cs(ptLoc, vecX,vecY, vecX.crossProduct(vecY));
					CoordSys csScale;
					csScale.setToAlignCoordSys(ptScale,cs.vecX() ,cs.vecY(),cs.vecZ(),ptScale,cs.vecX() *dScale ,cs.vecY()*dScale ,cs.vecZ()*dScale );
					ptLoc.transformBy(csScale);	
				}

			// transform
				ptLoc.transformBy(ms2ps);
				ptLoc.transformBy(_ZW*_ZW.dotProduct(_PtW-ptLoc));	
				
				vecX.transformBy(ms2ps);vecX.normalize();
				vecY.transformBy(ms2ps);vecY.normalize();					
				
			// set text vecs
				Vector3d vecXTxt = vecX;
				Vector3d vecYTxt = vecY;
				if ((nDeviceMode == _kDeviceX || vecXTxt.isParallelTo(vecYTxt) || vecXTxt.bIsZeroLength() || vecYTxt.bIsZeroLength()))
				{
					vecXTxt = _XW;
					vecYTxt = _YW;
				}

			// define a box around the text
				double dXTxt = dp.textLengthForStyle(sTxt,dimStyle,textHeight)+.1*textHeight;
				double dYTxt = dp.textHeightForStyle(sTxt,dimStyle,textHeight)+.1*textHeight;
	
				LineSeg seg(ptLoc-.5*(vecXTxt*dXTxt+vecYTxt*dYTxt),ptLoc+.5*(vecXTxt*dXTxt+vecYTxt*dYTxt));
				PLine pl; pl.createRectangle(seg, vecXTxt, vecYTxt);
				pl.transformBy(vecXTxt*dXFlag*.4*dXTxt+vecYTxt*dYFlag*.4*dYTxt);
				if (bDebug)dp.draw(pl);
			
			// test interference
				if (ppProtect.area()>pow(dEps,2) && nStrategy>0)
				{
					Vector3d vec = vecXTxt;
					if (nStrategy==2)vec = vecYTxt;
					double dDelta = textHeight*.5;//
					Point3d ptLocTest=ptLoc;
					PlaneProfile ppAdd(pl);
					PlaneProfile ppTest =ppProtect;
					ppTest.intersectWith(ppAdd);
					int nCnt;
					CoordSys csMirr; csMirr.setToMirroring(Plane(seg.ptMid(), vec));
					CoordSys csRot; csRot.setToRotation(22.5, _ZW, ptLoc);
					while(ppTest.area()>pow(dEps,2) && nCnt<100)
					{
					// for translation strategies mirror location
						if (nStrategy<3)
						{
						// test in positive direction	
							ppAdd.transformBy(vec*dDelta );
							ptLocTest.transformBy(vec*dDelta);
							ppTest=ppProtect;
							ppTest.intersectWith(ppAdd);
							if (bDebug){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}				
							if (ppTest.area()<pow(dEps,2)) break;							

						// test in negative direction	
							ppAdd.transformBy(csMirr);
							ptLocTest.transformBy(csMirr);
							ppTest=ppProtect;
							ppTest.intersectWith(ppAdd);	
							if (bDebug){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}					
							if (ppTest.area()<pow(dEps,2)) break;
							
							ppAdd.transformBy(csMirr);
							ptLocTest.transformBy(csMirr);
						}
					// for polar strategy rotate location
						else if (nStrategy==3)
						{
							int bOk;
							for (int r=0; r<16;r++)
							{
								ppAdd.transformBy(vec*dDelta);
								ptLocTest.transformBy(vec*dDelta);
								ppTest=ppProtect;
								ppTest.intersectWith(ppAdd);	
								if (bDebug){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}					
								if (ppTest.area()<pow(dEps,2)) 
								{
									bOk=true;
									break;	
								}
								ppAdd.transformBy(-vec*dDelta);
								ptLocTest.transformBy(-vec*dDelta);							
								
								vec.transformBy(csRot);															
							}	
							if (bOk)break;
							dDelta += textHeight*.5;
						}						
						nCnt++;
					}
					
					ptLoc=ptLocTest;
					ppProtect.unionWith(ppAdd);
					if (bDebug)
					{
						Display dpDebug(nCnt);
						if (nTransparency > 0)
							dpDebug.draw(ppAdd, _kDrawFilled,nTransparency);
						else
							dpDebug.draw(ppAdd, _kDrawFilled);
							
					}	
				}
				else
					ppProtect=PlaneProfile(pl);
					

			// draw filled background
				if (nColorBack>0)
				{
					Point3d _ptLoc = ptLoc;
					if (abs(dXFlag) > 0) _ptLoc += vecXTxt * .5 * dXFlag * dXTxt;
					if (abs(dYFlag) > 0) _ptLoc += vecYTxt * .5 * dYFlag * dYTxt;
					
					if (nColorBack!=7)
						dpWhite.color(nColorBack);

					PLine plRec;
					plRec.createRectangle(LineSeg(_ptLoc-.5*(vecXTxt*dXTxt +vecYTxt*dYTxt),_ptLoc+.5*(vecXTxt*dXTxt +vecYTxt*dYTxt)), vecXTxt, vecYTxt);	
					plRec.offset(-.1 * dYTxt, true);
					if (nTransparency>0)
						dpWhite.draw(PlaneProfile(plRec),_kDrawFilled, nTransparency);
					else
						dpWhite.draw(PlaneProfile(plRec),_kDrawFilled);						
				}
				
			// draw the text	
				if (nDeviceMode>0)
				{
					dp.draw(sTxt,ptLoc,vecXTxt , vecYTxt , dXFlag, dYFlag,nDeviceMode);	
				}
				else
				{
				// workaround to mimic device mode	
					if (!vecXTxt.crossProduct(vecYTxt).isCodirectionalTo(_ZW))vecYTxt *= -1;
					if (vecYTxt.isCodirectionalTo(-_YW) || vecYTxt.isCodirectionalTo(_XW)){vecXTxt *= -1;vecYTxt *= -1;}
					dp.draw(sTxt,ptLoc,vecXTxt , vecYTxt , dXFlag, dYFlag);					
				}
			}				
		//endregion 

		}
	}

//Part #3 //endregion 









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
        <int nm="BreakPoint" vl="873" />
        <int nm="BreakPoint" vl="602" />
        <int nm="BreakPoint" vl="640" />
      </lst>
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO">
      <lst nm="TSLINFO">
        <lst nm="TSLINFO">
          <lst nm="TSLINFO">
            <lst nm="TSLINFO" />
          </lst>
        </lst>
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22607 debug message removed" />
      <int nm="MajorVersion" vl="5" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="12/11/2024 11:25:59 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22607: Support transparency for open plines" />
      <int nm="MajorVersion" vl="5" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="9/9/2024 7:41:09 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22538 accept planeprofiles with no specified view direction" />
      <int nm="MajorVersion" vl="5" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="8/14/2024 11:42:20 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21120 box size on text tags enhanced" />
      <int nm="MajorVersion" vl="5" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="1/25/2024 9:43:03 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21146: subtract explicitely openings" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="1/18/2024 10:37:15 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19193: Fix bug when drawing pline" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="6/20/2023 1:30:37 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18930 requests unified, 'Fit In View' option added: supports scaling of textheight, block and pline symbol if  textheight &gt; 0" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="5/9/2023 12:00:31 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-12029: for planeprofiles apply transparency to display object dp" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="5/28/2021 9:33:33 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-11580: provide flag to indicate if maprequest to be shown when visible (viewdir same as dir of viewport) or to be shown when hidden (viewdir opposite of dir of viewport)" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="4/16/2021 3:02:50 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-11232: Add property Stereotype to define the stereotypes to be included or display" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="3/17/2021 11:31:27 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-11204: add property HatchPattern and HatchScale for &quot;PlaneProfile&quot;" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="3/15/2021 4:56:09 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-10382 supporting linetype scale, bugfix draw planeprofile as curves" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="1/18/2021 11:21:37 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End