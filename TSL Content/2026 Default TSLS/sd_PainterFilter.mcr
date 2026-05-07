#Version 8
#BeginDescription
#Versions
Version 1.6 22.11.2023 HSB-20334 debug messages deactivated , Author Thorsten Huck
Version 1.5 16.11.2023 HSB-20334 dependency to painter dictionary object added
Version 1.4 18.10.2023 HSB-19659 accepting child entities when using in showset mode
Version 1.3 08.08.2023 HSB-19707 debug logging imroved
Version 1.2 20.07.2023 HSB-19490 selection filter mode now accepts only unique entities, the differentiation is based on the posnum of genbeams or on the definition of metalpart collection entities or block references
Version 1.1 31.05.2023 HSB-18907 supports showset definition in blockspace, creating default painter definitions if not present
Version 1.0 03.05.2023 HSB-18816 initial version of painter based shopdraw filter rules





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
//region Part #1

//region History
// #Versions
// 1.6 22.11.2023 HSB-20334 debug messages deactivated , Author Thorsten Huck
// 1.5 16.11.2023 HSB-20334 dependency to painter dictionary object added , Author Thorsten Huck
// 1.4 18.10.2023 HSB-19659 accepting child entities when using in showset mode , Author Thorsten Huck
// 1.3 08.08.2023 HSB-19707 debug logging imroved , Author Thorsten Huck
// 1.2 20.07.2023 HSB-19490 selection filter mode now accepts only unique entities, the differentiation is based on the posnum of genbeams or on the definition of metalpart collection entities or block references , Author Thorsten Huck
// 1.1 31.05.2023 HSB-18907 supports showset definition in blockspace, creating default painter definitions if not present , Author Thorsten Huck
// 1.0 03.05.2023 HSB-18816 initial version of painter based shopdraw filter rules , Author Thorsten Huck

/// <insert Lang=en>
/// Specify the desired painter in the selection set rule, as layout override rule or as showset definition
/// </insert>

// <summary Lang=en>
// This tsl filters entities of the showset or layout overrides on the basis of painter definitions. It can also be used to specify the showset in blockspace
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "sd_PainterFilter")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Add View|") (_TM "|Select tool|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Remove View|") (_TM "|Select tool|"))) TSLCONTENT
//endregion

//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	int bShowLog = false;
	
	String tDefault =T("|_Default|");
	String tLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	String tDefaultEntry = T("<|Default|>");

	if (bShowLog)reportMessage("\n" + scriptName() + " starting");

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
	double dViewHeight = getViewHeight();	//endregion 	
	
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

//region Painter Collections
	String sPainterCollection = "Shopdrawing\\";
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	
	// Legacy/Custom: allow folder named ETZ
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sAllPainters[i].left(4).makeUpper()=="ETZ\\")
		{ 
			sPainterCollection = "ETZ\\";
			break;
		}
		 
	}//next i

	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			PainterDefinition pd(sAllPainters[i]);
			if (!pd.bIsValid())
			{ 
				continue;
			}
			
		// add painter name	
			String name = sAllPainters[i];
			name = name.right(name.length() - sPainterCollection.length());
			if (sPainters.findNoCase(name,-1)<0)
				sPainters.append(name);		
		}		 
	}//next i
	
	
//region Default Definitions

	String tAssemblySelectionSet = T("|Assembly Selection Set|");
	if (sPainters.findNoCase(tAssemblySelectionSet,-1)<0)
	{ 
		String name = tAssemblySelectionSet;
		String painter = sPainterCollection + name;
		PainterDefinition pd(painter);	
		if (!pd.bIsValid())
		{ 
			pd.dbCreate();
			if (pd.bIsValid())
			{ 
				pd.setType("TslInstance");
				pd.setFilter("ScriptName = 'AssemblyDefinition'");
				pd.setFormat("@(ScriptName)");
			}
		}	
			
		if (pd.bIsValid() && sPainters.findNoCase(name,-1)<0)
			sPainters.append(name);		
	}	
	
	String tAssemblyShowSet = T("|Assembly Show Set|");
	if (sPainters.findNoCase(tAssemblyShowSet,-1)<0)
	{ 
		String name = tAssemblyShowSet;
		String painter = sPainterCollection + name;
		PainterDefinition pd(painter);	
		if (!pd.bIsValid())
		{ 
			pd.dbCreate();
			if (pd.bIsValid())
			{ 
				pd.setType("Entity");
				pd.setFilter("TypeName = 'Beam' or TypeName = 'BlockRef' or TypeName = 'Sheet' or TypeName = 'MetalPartCollectionEntity' or TypeName = 'TslInstance'");
				pd.setFormat("@(TypeName) @(PosNum:D) @(Scriptname:D)@(Definition:D)@(Blockname:D)");
			}
		}	
			
		if (pd.bIsValid() && sPainters.findNoCase(name,-1)<0)
			sPainters.append(name);		
	}		
	
	String tMetalPartSelectionSet = T("|MetalPart Selection Set|");
	if (sPainters.findNoCase(tMetalPartSelectionSet,-1)<0)
	{ 
		String name = tMetalPartSelectionSet;
		String painter = sPainterCollection + name;
		PainterDefinition pd(painter);	
		if (!pd.bIsValid())
		{ 
			pd.dbCreate();
			if (pd.bIsValid())
			{ 
				pd.setType("MetalPartCollectionEntity");
				//pd.setFilter("NIL");
				pd.setFormat("@(Definition)");
			}
		}	
			
		if (pd.bIsValid() && sPainters.findNoCase(name,-1)<0)
			sPainters.append(name);		
	}	
//endregion 	
	
	
//endregion

//region Properties
	String sPainterName=T("|Painter|");	
	PropString sPainter(nStringIndex++, sPainters.sorted(), sPainterName);	
	sPainter.setDescription(T("|Defines the Painter|"));
	sPainter.setCategory(category);

//End Properties//endregion 

//Part #1 //endregion 

//region Part #2

//region mapIO: support property dialog input via map on element creation
	int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");// && _Map.hasMap("PROPINT[]") && _Map.hasMap("PROPDOUBLE[]");
	if (_bOnMapIO)
	{ 
		if (bHasPropertyMap)
		{
			setPropValuesFromMap(_Map);
			
		// make sure it doesn't show an invalid entry	
			if (sPainters.find(sPainter)<0 && sPainters.length()>0)
				sPainter.set(sPainters.first());	
		}
		showDialog("---");
		_Map = mapWithPropValues();
		return;
	}	
	else if (bHasPropertyMap)
	{
		setPropValuesFromMap(_Map);	
	}	
//End mapIO: support property dialog input via map on element creation//endregion 

//region OnInsert #1
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

	// Set ShowSet Manager Mode if in blockspace
		Entity entsSDV[]=Group().collectEntities(true, ShopDrawView(), _kMySpace);
		if (entsSDV.length()>0)
		{ 		
			showDialog();
			
			Entity ents[0];
			PrEntity ssE(T("|Select shopdraw vieports|")+ T(", |<Enter> to select all|"), ShopDrawView());
			if (ssE.go())
				ents.append(ssE.set());	
			
			if (ents.length()==0)
				ents = entsSDV;
			
			_Entity.append(ents);
			
			

		}
	// on model insert
		else if (!bHasPropertyMap)
		{
			showDialog();
			reportNotice("\n*** " + scriptName() + "***\n" + T("|This tool is designed to work as filter for multipage creation or page layout overrides.|")+ 
				TN("|When inserted in modelspace it can only be used for testing purposes and does not provide any functionality.|"));
			
			_Pt0 = getPoint();		
		}

	}			
//endregion  


//region Painter
	int nPainter = sPainters.find(sPainter);
	if (nPainter<0){ nPainter=0;sPainter.set(sPainters[nPainter]);}
	String sPainterDef = sPainterCollection + sPainter;//bFullPainterPath ? sPainter : 

	PainterDefinition pd(sPainterDef);
	if (!pd.bIsValid())
	{ 
		reportMessage("\n" + scriptName() + ": " + T("|the selected painterdefinition is not valid|\n") + sPainterDef);
		if (_Map.length()<1)
			eraseInstance();
		return;
	}
	else
		setDependencyOnDictObject(pd);
//endregion 


//Part #2 //endregion 

//region Collect potential shopdraw viewports
	int bHasSDV;
	ShopDrawView sdvs[0];
	PlaneProfile pps[0];
	for (int i=0;i<_Entity.length();i++) 
	{ 
		ShopDrawView sdv= (ShopDrawView)_Entity[i]; 
		if (sdv.bIsValid())
		{
			bHasSDV = true;
			sdvs.append(sdv);
				
		//region Get bounds of viewports		
			PlaneProfile pp(CoordSys());
			Point3d pts[] = sdv.gripPoints();
			Point3d ptCen= sdv.coordSys().ptOrg();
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
			
			pps.append(pp);
		//endregion 				
			
			
		}
	}//next i		
//endregion 

//region RuleSet or SelectionSet Mode
	if (!bHasSDV)
	{ 
		if (bShowLog)reportMessage("\n	 starting in ruleset or SelectionSet mode");
	//region OnInsert #2
		if(_bOnInsert)
		{
		// prompt for entities
			Entity ents[0];
			PrEntity ssE(T("|Select entities of type| ") + pd.type(), Entity());
			if (ssE.go())
				ents.append(ssE.set());
	
		// make sure the set contains only unique references
			String keys[0];
			for (int i=ents.length()-1; i>=0 ; i--) 
			{ 
				String typeName =ents[i].typeName();
				GenBeam g = (GenBeam)ents[i];
				TslInst t = (TslInst)ents[i];
				MetalPartCollectionEnt c = (MetalPartCollectionEnt)ents[i];
				BlockRef b = (BlockRef)ents[i];
				
				String key=g.uniqueId();
				if (g.bIsValid())
				{ 
					int pos = g.posnum();
					if (pos>-1)
						key = typeName + pos;
				}
				else if (t.bIsValid())
				{ 
					int pos = t.posnum();
					if (pos>-1)
						key = typeName + pos;
				}	
				else if (c.bIsValid())
				{ 
					key = c.definition();
				}
				else if (b.bIsValid())
				{ 
					key = b.definition();
				}
				
				if (keys.findNoCase(key)<0)
					keys.append(key);
				else
					ents.removeAt(i);	
			}//next i

			_Entity = pd.filterAcceptedEntities(ents);
			reportMessage(_Entity.length() + "/" + ents.length() + T(" |entities accepted.|"));
			
			return;
		}			
	//endregion 

	//region Get defining entity 
	

	
		Entity entCollector, entDefine;	
		entCollector = _Map.getEntity("Generation\\entCollector");
		if (!entCollector.bIsValid())
			entCollector = _Map.getEntity(_kOnGenerateShopDrawing +"\\entCollector");
	
		
		int bHasGenerationMap = _Map.hasMap("Generation");
		if (_Entity.length()>0)
		{ 
		//Shopdrawing
			if (entCollector.bIsValid())
			{ 
				entDefine = _Entity[0];
			}
		//Model
			else if (_Entity.length()>0)
			{
				entDefine = _Entity[0];
	
			}
		}
		else
		{ 
			eraseInstance();
			return;
		}
	
	//endregion
	
	//region Test acceptance
		Entity ents[] ={ entDefine};
		ents = pd.filterAcceptedEntities(ents);	
		int bAccepted = ents.length() > 0;
		if (bShowLog && !bAccepted && !bHasGenerationMap) // warn when model testing
		{ 
			
			String type = pd.type();
			String typeName =entDefine.typeName();
			int bOk = type == "Entity";
			if ((type == "Beam" || type=="GenBeam") && typeName=="Hsb_BeamEnt")
				bOk = true;
			else if ((type == "Sheet"|| type=="GenBeam") && typeName=="Hsb_SheetEnt")
				bOk = true;			
			else if ((type == "Panel"|| type=="GenBeam") && typeName=="Hsb_PanelEnt")
				bOk = true;
			else if (type == "MetalPartCollectionEntity" && typeName=="DbsEMetalPart")
				bOk = true;	
			else if (type == "TslInst" && typeName!="Hsb_EOTSL")
				bOk = true;
			
			if (!bOk)
			{ 
				reportMessage("\n'" + sPainterDef + T("' |does not accept the specified entity type| '") +type +
					T("'\n|The entity is of type| '") + typeName + "'");
			}			


		}
		
		//if (bDebug)reportMessage("\n"+sPainterDef + " " + (bAccepted ? " accepted " : " refused ") + entDefine.typeName() + " " + entDefine.formatObject(pd.format()));
		
	// add the accept value to the _Map	
		_Map.setInt(_kShopDrawTemplateRule + "\\bAccept", bAccepted);	
	
	// for debugging export map
		if (bDebug)
			_Map.writeToDxxFile(_kPathDwg+"\\"+_kShopDrawTemplateRule +".dxx");		
	
	//endregion 
	
		
	}
//endregion 

//region ShowSet Mode
	else if (bHasSDV)
	{ 
		if (bShowLog)reportMessage("\n" + scriptName() + " starting in ShowSet mode");
		
		
		String text = scriptName() + " " + T("|specifying the showset of selected views| (") + sdvs.length() + ")";
		text += TN("|Painter|: ") + sPainter;
		text += TN("|Filter|: ")+ pd.filter();	

		if (_bOnInsert)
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

			return;			
		}

	// add shopdraw trigger
		addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );		
		addRecalcTrigger(_kGripPointDrag, "_Pt0");
		int bDrag = _bOnGripPointDrag && _kExecuteKey == "_Pt0";
		
	//region Block Space Display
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

		//region Trigger
		// trigger add view
			String sAddViewTrigger = T("|Add View|");
			addRecalcTrigger(_kContextRoot, sAddViewTrigger );	
			if (_bOnRecalc && _kExecuteKey==sAddViewTrigger )
			{
				PrEntity ssE(T("|Select shopdraw viewports|"), ShopDrawView());
				if (ssE.go()) 
				{
					Entity ents[] = ssE.set();
					for (int e=0; e<ents.length(); e++) 
					{
						ShopDrawView sdv = (ShopDrawView)ents[e];
						if (sdv.bIsValid() && _Entity.find(sdv)<0)
							_Entity.append(sdv);
					}
				}
				setExecutionLoops(2);
			}
		
		// trigger remove view
			String sRemoveViewTrigger = T("|Remove View|");
			addRecalcTrigger(_kContextRoot, sRemoveViewTrigger );
			if (_bOnRecalc && _kExecuteKey==sRemoveViewTrigger )
			{
				ShopDrawView sdv = getShopDrawView();
				int n=_Entity.find(sdv);
				if (n>-1)
					_Entity.removeAt(n);
				setExecutionLoops(2);
			}
		//endregion	
			
			
			return;
		}
	//endregion 

	//region Specify ShowSet
		else if (_bOnGenerateShopDrawing && _kExecuteKey == _kShopDrawViewDataShowSet )
		{
			// interprete the list of ViewData in my _Map
			ViewData viewDatas[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets, 2);
			
			// show and define set
			Entity entDefine, entsShowSet[0], entsNewShowSet[0];
			
			//region Use the first shopdrawviewport which specifies a defining entity
			for (int i = 0; i < sdvs.length(); i++)
			{
				ShopDrawView sdv = sdvs[i];
				int nIndFound = ViewData().findDataForViewport(viewDatas, sdv);//find the viewData for my view
				
				ViewData viewData;
				if (nIndFound >= 0) //my entView its viewdata is found at index nIndFound
				{
					viewData = viewDatas[nIndFound];
					Entity ents[] = viewData.showSetDefineEntities();
					entsShowSet = viewData.showSetEntities();
					
					if (ents.length() < 1)
					{
						continue;
					}
					else
					{
						entDefine = ents[0];
						break;
					}
					
				}
			}//next i
			
			if (!entDefine.bIsValid())
			{
				reportMessage("\n" + scriptName() + T("|Error|: ") + T("|no defining entity found.|"));
				return;
			}
			
			//endregion
			
			
			// Collect entities from parent which could be in the showset
			Element el = (Element)entDefine;
			GenBeam gb = (GenBeam)entDefine;
			ERoofPlane erp = (ERoofPlane)entDefine;
			TslInst tslDefine = (TslInst)entDefine;
			TrussEntity te = (TrussEntity)entDefine;
			MetalPartCollectionEnt ce = (MetalPartCollectionEnt)entDefine;
			
			GenBeam gbs[0];
			Entity ents[0];
			
			entsNewShowSet.append(entDefine);
			if (tslDefine.bIsValid())
			{
				Entity _ents[0];
				_ents = tslDefine.entity();
//				{ 
//					reportNotice("\n" + scriptName() + ":" + tslDefine.scriptName() + " has ents " +_ents.length());
//					for (int i = 0; i < _ents.length(); i++)
//					{
//						reportNotice("\n	xi " + i +"(ok=" +_ents[i].bIsValid() + ")"+_ents[i].formatObject(" @(ScriptName:D) @(Type:D) @(Name:D)") + _ents[i].typeDxfName());//"(" +_ents[i].bIsValid() + ")");//_ents[i].formatObject(" @(ScriptName:D) @(Type:D) @(Name:D)") + _ents[i].typeDxfName());//
//					}
//				}
				
				for (int i=0;i<_ents.length();i++) 
				{ 
					ents.append(_ents[i]); 
					TslInst t = (TslInst)_ents[i]; 
					if (t.bIsValid())
					{ 
						ents.append(t.entity());
						//reportNotice("\n	" + t.scriptName() +  ": appending entities " + t.entity().length());
						gbs.append(t.genBeam());
						//reportNotice("\n	" + t.scriptName() +  ": appending genbeams " + t.genBeam().length());
					}
					
				}//next i

				gbs.append(tslDefine.genBeam());
				
			}
			else if (el.bIsValid())
			{
				Opening ops[] = el.opening();	for (int i = 0;i < ops.length();i++) 	ents.append(ops[i]);
				TslInst tsls[] = el.tslInstAttached();	for (int i = 0;i < tsls.length();i++) 	ents.append(tsls[i]);
				gbs = el.genBeam();
			}
			else if (erp.bIsValid())
			{
				gbs.append(el.genBeam());
			}
			else if (te.bIsValid())
			{
				TrussDefinition td;
				gbs.append(td.genBeam());
				ents.append(td.entity());
				TslInst tsls[] = td.tslInst();	for (int i = 0;i < tsls.length();i++) 	ents.append(tsls[i]);
			}
			else if (ce.bIsValid())
			{
				MetalPartCollectionDef cd;
				gbs.append(cd.genBeam());
				ents.append(cd.entity());
				TslInst tsls[] = cd.tslInst();	for (int i = 0;i < tsls.length();i++) 	ents.append(tsls[i]);
			}
			else if (gb.bIsValid())
			{
				FastenerAssemblyEnt fas[] = gb.getAttachedFasteners();	for (int i = 0;i < fas.length();i++) 	ents.append(fas[i]);
			}
			
			
			for (int i = 0; i < ents.length(); i++)
				if (entsNewShowSet.find(ents[i]) < 0)
					entsNewShowSet.append(ents[i]);
			for (int i = 0; i < gbs.length(); i++)
				if (entsNewShowSet.find(gbs[i]) < 0)
					entsNewShowSet.append(gbs[i]);
					
		// never allow AssemblyDefinition TSL to be in the showset
			String sExludeTsls[] = { "AssemblyDefinition"};
			for (int i = entsNewShowSet.length() - 1; i >= 0; i--)
			{
				TslInst t = (TslInst)entsNewShowSet[i];
				if (t.bIsValid() && sExludeTsls.findNoCase(t.scriptName() ,- 1) >- 1)
				{
					//reportNotice("\n" + t.scriptName() + " removed");
					entsNewShowSet.removeAt(i);
				}
				
			}//next i
			
		// filter by painter
			int numCollected = entsNewShowSet.length();

			entsNewShowSet = pd.filterAcceptedEntities(entsNewShowSet);
			if (entsNewShowSet.length() > 0)
				entsShowSet = entsNewShowSet;
			int numFiltered = entsNewShowSet.length();
		
		// now loop over all the ShopDrawViews and append a map to _Map for each
			if (entsShowSet.length() > 0)
			{
				if (bShowLog)
				{ 
					reportNotice("\n" + sPainterDef + " accepted " +numFiltered+"/"+numCollected+ " for showset");
					for (int i = 0; i < entsShowSet.length(); i++)
						reportNotice("\n	i " + i + entsShowSet[i].formatObject(" @(ScriptName:D) @(Type:D) @(Handle)"));
				}

				
				for (int i = 0; i < sdvs.length(); i++)
				{
					ShopDrawView sdv = sdvs[i];
					
					// adjust the show set for the view
					Map mapViewData;
					mapViewData.setEntityArray(entsShowSet, TRUE, "Handle[]", "showSetEntities", "han");	//add new show set
					mapViewData.setString("ViewHandle", sdv.handle());										//add view identification
					_Map.appendMap(_kShopDrawViewDataShowSet + "\\ViewData[]\\ViewData", mapViewData); 		//add to _Map with special key
				}//next i
			}
		}
	//endregion 	
	
	}
//END ShowSet Mode //endregion 

if (bShowLog)reportMessage("\n" + scriptName() + " ended");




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
      <str nm="Comment" vl="HSB-20334 debug messages deactivated" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="11/22/2023 2:38:32 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20334 dependency to painter dictionary object added" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="11/16/2023 4:18:16 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19659 accepting child entities when using in showset mode" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="10/18/2023 5:23:36 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19707 debug logging imroved" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="8/8/2023 3:20:33 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19490 selection filter mode now accepts only unique entities, the differentiation is based on the posnum of genbeams or on the definition of metalpart collection entities or block references" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="7/20/2023 10:22:24 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18907 supports showset definition in blockspace, creating default painter definitions if not present" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="5/31/2023 12:05:31 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18816 initial version of painter based shopdraw filter rules" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="5/3/2023 5:20:41 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End