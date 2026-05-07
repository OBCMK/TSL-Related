#Version 8
#BeginDescription
#Versions
Version 1.0 05.07.2024 HSB-22374 initial version , Author Thorsten Huck
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//region Part #1

//region <History>
// #Versions
// 1.0 05.07.2024 HSB-22374 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Pick insertion point
/// </insert>

// <summary Lang=en>
// This tsl creates creates instnaces with cuistmizable hardware contents
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "HardwareCollection")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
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
	int darkyellow3D = bIsDark?rgb(157, 137, 88):rgb(254,234,185);

	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
//endregion 	
	
//end Constants//endregion

//region Settings
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sPathGeneral = _kPathHsbInstall+"\\Content\\General\\TSL\\"+sFolder+"\\";	
	String sFileName ="HardwareCollection";
	Map mapSetting;

// compose settings file location
	String sFolders[]=getFoldersInFolder(sPath); 
	int bPathFound = _bOnInsert ? sFolders.find(sFolder) >- 1 ? true : makeFolder(sPath + "\\" + sFolder) : false;
	String sFullPath = sPath+"\\"+sFolder+"\\"+sFileName+".xml";

// read a potential mapObject
	MapObject mo(sDictionary ,sFileName);
	if (mo.bIsValid())
	{
		mapSetting=mo.map();
		setDependencyOnDictObject(mo);
	}
	// create a mapObject to make the settings persistent	
	else if ((_bOnInsert || _bOnDebug) && !mo.bIsValid() )
	{
		String sFile=findFile(sFullPath); 
	// if no settings file could be found in company try to find it in the installation path
		if (sFile.length()<1) sFile=findFile(sPathGeneral+sFileName+".xml");	
		if (sFile.length()>0)
		{ 
			mapSetting.readFromXmlFile(sFile);
			mo.dbCreate(mapSetting);			
		}
	}
	// validate version when creating a new instance
	if(_bOnDbCreated)
	{ 
		int nVersion = mapSetting.getInt("GeneralMapObject\\Version");
		String sFile = findFile(sPathGeneral + sFileName + ".xml");		// set default xml path
		if (sFile.length()<1) sFile=findFile(sFullPath);				// set custom xml path if no default found
		Map mapSettingInstall; mapSettingInstall.readFromXmlFile(sFile);	// read the xml from installation directory
		int nVersionInstall = mapSettingInstall.getMap("GeneralMapObject").getInt("Version");		
		if(sFile.length()>0 && nVersion!=nVersionInstall)
			reportNotice(TN("|A different Version of the settings has been found for|") + scriptName()+
			TN("|Current Version| ")+nVersion + "	" + _kPathDwg + TN("|Other Version| ") +nVersionInstall + "	" + sFile);
	}
	
	
//region Read Settings
	String kArticle = "Article";
	Map mapArticles;
	String sArticles[0];
{
	String k;
	mapArticles= mapSetting.getMap(kArticle+"[]");

	for (int i=0;i<mapArticles.length();i++) 
	{ 
		Map m = mapArticles.getMap(i);
		String key = m.getMapKey();
		if (key.length()>0 && sArticles.findNoCase(key, -1)<0)
			sArticles.append(key); 
	}//next i
	

//	k="DoubleEntry";		if (m.hasDouble(k))	dDoubleEntry = m.getDouble(k);
//	k="StringEntry";		if (m.hasString(k))	sStringEntry = m.getString(k);
//	k="IntEntry";			if (m.hasInt(k))	sIntEntry = m.getInt(k);
	
}
//End Read Settings//endregion 
	
//region Legacy Article Import
	if (_bOnDbCreated && sArticles.length()<1)//
	{ 
		String sPath = _kPathHsbCompany + "\\Abbund\\Lux-HolzbauartikelDB.xml";
		if (findFile(sPath).length()>0)
		{ 
			mapArticles.readFromXmlFile(sPath);
			
			if (mapArticles.length()>0)
			{ 
				mapSetting.setMap(kArticle+"[]", mapArticles);
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);
				setExecutionLoops(2);
				return;
			}		
		}
	}
//endregion 


	
	
//End Settings//endregion	

//region Functions


//region Function GetFaceProfiles
	// returns the front/back faces
	// t: the tslInstance to 
	PlaneProfile[] GetFaceProfiles(Point3d ptx, Map mapFaces, int& index, int bFront)
	{ 
		PlaneProfile pps[0];
		for (int i = 0; i < mapFaces.length(); i++)
		{
			PlaneProfile pp = mapFaces.getPlaneProfile(i);
			CoordSys cs = pp.coordSys();
			Vector3d vecZ = cs.vecZ();
			Point3d ptOrg = cs.ptOrg();
			
//			Display dpx(i);
//			dpx.draw(PLine(pp.ptMid(), pp.ptMid() + vecZ * U(200)));

			double dFront = vecZ.dotProduct(vecZView);
			if ((dFront > 0 && bFront) || (dFront < 0 && !bFront))
			{
				Point3d pt = ptx;
				Line(ptx, vecZView).hasIntersection(Plane(ptOrg, vecZ), pt);//
				if (pp.pointInProfile(pt)==_kPointInProfile)
					index = pps.length();
				pps.append(pp);
			}
		}
		
		return pps;
	}//endregion

//region Function SetGenBeamFaces
	// returns the faces of the genbeam as profiles
	Map SetGenBeamFaces(GenBeam gb)
	{ 
		int bIsOrthoView = gb.vecD(vecZView).isParallelTo(vecZView);	
		Vector3d vecFace = bIsOrthoView?vecZView:gb.vecD(vecZView);
		int nFaceIndex = - 1;
		
		Vector3d vecX = gb.vecX();
		int bIsBeam = gb.bIsKindOf(Beam());
		Body bd = gb.envelopeBody(false, true);
		Map mapFaces;
		
		Vector3d vecFaces[] ={ gb.vecY(), gb.vecZ() , - gb.vecY(), - gb.vecZ()};
		if (bIsBeam)
		{
			vecFaces.append(gb.vecX());
			vecFaces.append(-gb.vecX());
		}

		PlaneProfile ppFace,pps[0];//yz-y-z
		for (int i=0;i<vecFaces.length();i++) 
		{ 
			Vector3d vecFaceI = vecFaces[i];
			double dD = .5 * (vecFaceI.isParallelTo(vecX)?gb.solidLength():gb.dD(vecFaceI));
			Plane pn(gb.ptCen() + vecFaceI * dD,vecFaceI);
			
			PlaneProfile pp = bd.extractContactFaceInPlane(pn, U(1)); 
			if(pp.area()<pow(dEps,2))
				pp = bd.shadowProfile(pn);
			pps.append(pp);
			mapFaces.appendPlaneProfile("pp", pp);
			
			if (bIsOrthoView && vecFace.isCodirectionalTo(vecFaceI))
			{
				nFaceIndex = i;
				ppFace = pp;
				mapFaces.setInt("FaceIndex", nFaceIndex);
			}
			
		}//next i

		return mapFaces;
	}//endregion

//region Function DrawJigFaces
	// draws the jig faces of the referenced entity
	void DrawJigFaces(PlaneProfile pps[], int index)
	{ 

		Display dp(-1);
		if (index < 0 && pps.length() > 0)index = 0;
		for (int i = 0; i < pps.length(); i++)
		{
			PlaneProfile pp = pps[i];
			
			if (in3dGraphicsMode())
			{ 
				pp.transformBy(pp.coordSys().vecZ() *10*dEps);
				dp.trueColor(i == index?darkyellow3D:lightblue);				
			}
			else
			{ 
				dp.trueColor(i == index?darkyellow:lightblue,75);				
			}
			dp.draw(pp, _kDrawFilled);
		}//next i

		return;

	}//endregion

//region Function DrawSolidJig
	// draws a solid jig
	void DrawSolidJig(Body bd, Display dp)
	{ 
		if(!bd.isNull())
		{
			dp.draw(bd);
			PlaneProfile pp = bd.shadowProfile(Plane(bd.ptCen(), vecZView));
			Display dp2(-1);
			dp2.trueColor(lightblue, 80);
			dp2.draw(pp, _kDrawFilled);
		}
		return;
	} //endregion	

//region Function ShowArticleDialog
	// shows the article dialog and returns the selected article
	String ShowArticleDialog(String sArticles[], String current)
	{ 

		Map mapIn,mapItems;
		mapIn.setString("Title", T("|Article Selection|"));
		mapIn.setString("Prompt", T("|Select an article|"));
		mapIn.setInt("EnableMultipleSelection", false);
		mapIn.setInt("ShowSelectAll", true);

	// append to list
		for (int i = 0; i < sArticles.length(); i++)
		{ 
			String name = sArticles[i];

			Map m;
			m.setString("Text", name);
			//m.setString("ToolTip", toolTips[i]);
			m.setInt("IsSelected", name == current);
			mapItems.appendMap("Item", m);	
		}				
		mapIn.setMap("Items[]", mapItems);

		Map mapOut = callDotNetFunction2(sDialogLibrary, sClass, listSelectorMethod, mapIn);// optionsMethod,listSelectorMethod				
		int bCancel = mapOut.getInt("WasCancelled");


		//reportNotice("\nout" + mapOut + " \n" +mapOut.getMap("Selection[]") );
		
		if (!bCancel)
		{ 
			Map m = mapItems.getMap(mapOut.getInt("SelectedIndex"));
			String entry = m.getString("Text");
			if (sArticles.findNoCase(entry,-1)>-1)
				current = entry;
		}
		
		return current;
	}//endregion	
	
//region Function GetHardware
	// returns the hardware stored in map
	HardWrComp[] SetHardware(Map mapArticle, int qty)
	{ 
		HardWrComp hwcs[0];
		//Map mapEntries = mapArticle.getMap(0);
		for (int i=0;i<mapArticle.length();i++)
		{
			Map mapEntry = mapArticle.getMap(i);

			HardWrComp hwc;
			hwc.setName(mapEntry.getString("Name"));			
			hwc.setArticleNumber(mapEntry.getString("ArticleNumber"));			
			hwc.setDescription(mapEntry.getString("Description"));
			hwc.setManufacturer(mapEntry.getString("Manufacturer"));
			hwc.setModel(mapEntry.getString("Model"));
			hwc.setMaterial(mapEntry.getString("Material"));			
			hwc.setCategory(mapEntry.getString("Category"));
			hwc.setGroup(mapEntry.getString("Group"));
			hwc.setNotes(mapEntry.getString("Notes"));			

			hwc.setQuantity(mapEntry.getInt("Quantity")*qty);

			hwc.setDScaleX(mapEntry.getDouble("ScaleX"));	
			hwc.setDScaleY(mapEntry.getDouble("ScaleY"));				
			hwc.setDScaleZ(mapEntry.getDouble("ScaleZ"));	
									
			hwcs.append(hwc);
				
		}	
		return hwcs;
	}//endregion	

//region Function GetArticleMap
	// returns the article map based on the entry name
	Map GetArticleMap(Map mapArticles, String article)
	{ 
		Map mapArticle;
		article.makeUpper();
		for (int i=0;i<mapArticles.length();i++) 
		{ 
			Map m = mapArticles.getMap(i);
			String key = m.getMapKey().makeUpper();
			if (key==article)
			{
				mapArticle = m;
				break;
			}

		}//next i
		return mapArticle;
	}//endregion

//region Function SetArticleMap
	// returns the article map based on the entry name
	void SetArticleMap(Map mapArticles, Map mapArticle)
	{ 
		String article = mapArticle.getMapKey();
		
		//reportNotice("\nSet article " + article + " "  + mapArticle);	
		for (int i=0;i<mapArticles.length();i++) 
		{ 
			Map m = mapArticles.getMap(i);
			String key = m.getMapKey();
			if (key==article)
			{
				//reportNotice("\nSet key " + key +  " "+ mapArticle.getMap("Block").getString("Definition"));
				mapArticles.removeAt(i, true);
				mapArticles.appendMap(key, mapArticle);
				mapArticles.moveLastTo(i);
				break;
			}
		}//next i
		mapSetting.setMap(kArticle+"[]", mapArticles);
		if (mo.bIsValid())mo.setMap(mapSetting);
		else mo.dbCreate(mapSetting);
		return;
	}//endregion


//endregion 

//region JIGS
	int bJig;	
	String kShowFront = "showFront";
	String kJigSelectFace = "SelectFace";		
		
	if (_bOnJig && _kExecuteKey== kJigSelectFace) 
	{
		Point3d ptJig = _Map.getPoint3d("_PtJig"); //running point
		int bFront = ! _Map.hasInt(kShowFront) ? true : _Map.getInt(kShowFront);
		Map mapFaces = _Map.getMap("Face[]");

		int index = - 1;		
		PlaneProfile pps[] = GetFaceProfiles(ptJig,mapFaces, index, bFront);
		DrawJigFaces(pps, index);

		return;		
	}


	String kJigLocation = "SelectLocation";
	if (_bOnJig && _kExecuteKey== kJigLocation) 
	{
		Point3d ptJig = _Map.getPoint3d("_PtJig"); //running point

		int index=-1;		
		PlaneProfile pp, pps[0];
		pp = _Map.getPlaneProfile("ppFace");
		pps.append(pp);
		
		CoordSys cs = pp.coordSys();
		
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();
		Vector3d vecZ = cs.vecZ();
		Plane pn(cs.ptOrg(), vecZ);
		
		Point3d pt=ptJig;
		Line(ptJig, vecZ).hasIntersection(pn, pt);
		DrawJigFaces(pps, index);


		String sDefinition =_Map.getString("Definition");
		
		
		if (sDefinition.length()>0 && _BlockNames.findNoCase(sDefinition,-1)>-1)
		{ 
			Block block(sDefinition);
			Display dp(252);
			dp.draw(block,pt, vecX, vecY, vecZ);
		}



		return;		
	}		
//END Jigs //endregion 

//region Properties
	String sArticleName=T("|Article|");	
	PropString sArticle;
	if (sArticles.length()<1)
		sArticle=PropString(0, T("|New Article|"), sArticleName);	
	else
	{
		sArticle=PropString(0, sArticles, sArticleName);
		if (sArticles.findNoCase(sArticle,-1)<0)
			sArticle.set(sArticles.first());
	}		
	sArticle.setDescription(T("|Defines the name of the article|"));
	sArticle.setCategory(category);

	String sQuantityName=T("|Quantity|");	
	PropInt nQuantity(nIntIndex++, 1, sQuantityName);	
	nQuantity.setDescription(T("|Defines the quantity of article collections|") );
	nQuantity.setCategory(category);
	if (nQuantity < 1)nQuantity.set(1);

category = T("|Display|");
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(1, _DimStyles.sorted(), sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the dimstyle|"));
	sDimStyle.setCategory(category);

	String sTextHeightName=T("|TextHeight|");	
	PropDouble dTextHeight(0, U(0), sTextHeightName);	
	dTextHeight.setDescription(T("|Defines the text height|") + T(", |0 = byDimstyle|"));
	dTextHeight.setCategory(category);
			
//End Properties//endregion 

//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
			showDialog();
			
		_Pt0 = getPoint();	
			
		return;
	}			
//endregion 

//region Referenced Entities

	GenBeam gb;
	Element el;
	int bHasGenBeam, bHasElement;

	for (int i=0;i<_Entity.length();i++) 
	{ 
		GenBeam g = (GenBeam)_Entity[i]; 
		Element e = (Element)_Entity[i]; 
		
		if (!bHasGenBeam && g.bIsValid())
		{ 
			gb = g;
			bHasGenBeam = true;
			setDependencyOnEntity(g);
			
			e = g.element();
			bHasElement = e.bIsValid();
			if (bHasElement)
				el = e;
		}
		else if (e.bIsValid())
		{ 
			el = e;
			bHasElement = true;
			setDependencyOnEntity(e);
		}
		if (bHasGenBeam && bHasElement)
			break;
	}//next i	
//endregion		

//Part #1 //endregion 

//region Debug

	if (0 && bDebug)
	{ 
		int index = - 1;
		int bFront = true;
		if (bHasGenBeam)
		{ 
			Map mapFaces = SetGenBeamFaces(gb);
			_Pt0.vis(1);
			PlaneProfile pps[] = GetFaceProfiles(gb.ptCen(), mapFaces, index, bFront);
			DrawJigFaces(pps, index);
		}
	
	}
		
//endregion 





//region Defaults

	addRecalcTrigger(_kGripPointDrag, "_Pt0");
	int bDrag = _bOnGripPointDrag && _kExecuteKey == "_Pt0";

	Map mapArticle = mapArticles.length()>0?GetArticleMap(mapArticles, sArticle):_Map.getMap(kArticle); 
	Map mapBlock = mapArticle.getMap("Block");
	String sDefinition = mapBlock.getString("Definition");
	Block block;
	int bValidBlock;
	if (sDefinition.length()>0 && _BlockNames.findNoCase(sDefinition,-1)>-1)
	{ 
		block = Block(sDefinition);
		bValidBlock = true;
	}
//endregion 




//region Display
	Display dpWhite(-1), dpPlan(-1), dpModel(bDrag?252:-1);
	dpPlan.dimStyle(sDimStyle);
	double textHeight = dTextHeight>0 ?dTextHeight:dpPlan.textHeightForStyle("G", sDimStyle );
	dpPlan.textHeight(textHeight);
	
	dpWhite.trueColor(rgb(255, 255, 254), 10);
	dpWhite.textHeight(textHeight);
	
	if (bValidBlock)
		dpModel.draw(block, _Pt0, _XE, _YE, _ZE);
	else
	{ 
		String text = sArticle;
		HardWrComp hwcs[] = _ThisInst.hardWrComps();
		for (int i=0;i<hwcs.length();i++) 
		{ 
			int qty = hwcs[i].quantity();
			text+="\n"+qty + " "+hwcs[i].name() + " " +hwcs[i].articleNumber(); 
			 
		}//next i
		dpPlan.draw(text, _Pt0, _XW, _YW, 1, 1);
	}	
//endregion 


//region Events

	if (_kNameLastChangedProp==sQuantityName || _kNameLastChangedProp==sArticleName)
	{
		mapArticle = GetArticleMap(mapArticles, sArticle);
		_ThisInst.setHardWrComps(SetHardware(mapArticle, nQuantity));
		setExecutionLoops(2);
		return;
	}

//endregion 


// Trigger ShowDialogTrigger//region
	String sTriggerShowDialogTrigger = T("|Show Article Dialog|");
	addRecalcTrigger(_kContextRoot, sTriggerShowDialogTrigger );
	if (_bOnRecalc && (_kExecuteKey==sTriggerShowDialogTrigger || _kExecuteKey==sDoubleClick))
	{
		
		String article = ShowArticleDialog(sArticles, sArticle);
		if (article!=sArticle)
		{
			sArticle.set(article);
			mapArticle = GetArticleMap(mapArticles, article);
			_ThisInst.setHardWrComps(SetHardware(mapArticle, nQuantity));
		}
		setExecutionLoops(2);
		return;
	}//endregion	


//region Trigger SetBlockDefinition
	String sTriggerSetBlockDefinition = T("|Set Block Definition|");
	addRecalcTrigger(_kContextRoot, sTriggerSetBlockDefinition );
	if (_bOnRecalc && _kExecuteKey==sTriggerSetBlockDefinition)
	{
		BlockRef bref = getBlockRef();
		sDefinition = bref.definition();
		
		Map mapBlock;
		mapBlock.setString("Definition", sDefinition);
		mapArticle.setMap("Block", mapBlock);
		mapArticle.setMapKey(sArticle);
		//reportNotice("\nStoring block " + sDefinition + " in map\n"+mapArticle);
		SetArticleMap(mapArticles, mapArticle);

		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger RemoveBlockDefinition
	String sTriggerRemoveBlockDefinition = T("|Remove Block Definition|");
	if (bValidBlock)addRecalcTrigger(_kContextRoot, sTriggerRemoveBlockDefinition );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveBlockDefinition)
	{
		mapArticle.removeAt("Block", true);
		//mapArticle.setMapKey(sArticle);
		SetArticleMap(mapArticles, mapArticle);
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger Set Dependency
	String sTriggerSetDependency = T("|Set Dependency|");
	addRecalcTrigger(_kContextRoot, sTriggerSetDependency );
	int bSetDependency=_bOnRecalc && _kExecuteKey==sTriggerSetDependency;
	
	String sTriggerSetAlignment = T("|Set Alignment|");
	addRecalcTrigger(_kContextRoot, sTriggerSetAlignment );
	int bAlignTo=_bOnRecalc && _kExecuteKey==sTriggerSetAlignment;
	
	if (bSetDependency || bAlignTo)
	{
	// prompt for entities
	
		String prompt = bSetDependency ? T("|Select entity to link the instance to|") : T("|Select entity to to align with|");
	
		Entity ents[0];
		PrEntity ssE(prompt, Element());
		ssE.addAllowedClass(GenBeam());
		if (ssE.go())
			ents.append(ssE.set());
		
		
		for (int i=0;i<ents.length();i++) 
		{ 
			GenBeam g = (GenBeam)ents[i]; 
			Element e = (Element)ents[i]; 
			
			if (g.bIsValid())
			{ 
				if (bSetDependency)
				{ 
					_Entity.setLength(0);
					_Entity.append(g);					
				}

				gb = g;
				break;
			}
			else if (e.bIsValid())
			{ 
				if (bSetDependency)
				{ 
					_Entity.setLength(0);
					_Entity.append(e);					
				}				
				el = e;
				break;
			}			 
		}//next i
	
	//region Face Selection
		PlaneProfile ppFace;
		double dH;
		int nFaceIndex = -1;
		Vector3d vecFace;
		Body bd;
		Quader qdr;
		if (gb.bIsValid())
		{
			bd= gb.envelopeBody(false, true);
			qdr =Quader(gb.ptCen(), gb.vecX(), gb.vecY(), gb.vecZ(), gb.solidLength(), gb.solidWidth(), gb.solidHeight(), 0, 0, 0);
		}
		
		int bIsOrthoView = gb.vecD(vecZView).isParallelTo(vecZView);	
		vecFace = bIsOrthoView?vecZView:gb.vecD(vecZView);

		if ( !bIsOrthoView)
		{
			int bFront = true; //default to pick a face on viewing side
			Map mapArgs, mapFaces;
			mapArgs.setInt("_Highlight", in3dGraphicsMode());
			mapArgs.setInt("showFront", bFront);

			mapFaces = SetGenBeamFaces(gb);
			PlaneProfile pps[] = GetFaceProfiles(gb.ptCen(), mapFaces, nFaceIndex, bFront);
			
			if (pps.length() > 0)ppFace = pps.first();
			mapArgs.setMap("Face[]", mapFaces);	
			
		//region Face selection
			int nGoJig = -1;
			PrPoint ssP(T("|Select face|")+ T(" |[Flip face]|"));
			ssP.setSnapMode(TRUE, 0); // turn off snaps
		    while (!bIsOrthoView && nGoJig != _kOk && nGoJig != _kNone)
		    {
		        nGoJig = ssP.goJig(kJigSelectFace, mapArgs); 
	
		        if (nGoJig == _kOk)
		        {
		            Point3d ptPick = ssP.value();
					int index;
					for (int i=0;i<pps.length();i++) 
					{
						PlaneProfile pp = pps[i];
						CoordSys cs = pp.coordSys();
						Vector3d vecZ = cs.vecZ();
						if (vecZ.isPerpendicularTo(vecZView))continue;
						Point3d ptOrg = cs.ptOrg();
						double dFront = vecZ.dotProduct(vecZView);
						if((dFront>0 && bFront) || (dFront<0 && !bFront)) // accept only profiles in view wirection or opposite
						{
							Point3d pt = ptPick;
							Line(pt, vecZView).hasIntersection(Plane(ptOrg, vecZ), pt);
							if (pp.pointInProfile(pt)==_kPointInProfile)
								index = i;
						}
					}    
		            
		            if (index>-1)
		            { 
		            	vecFace = qdr.vecD(pps[index].coordSys().vecZ());
		            	mapArgs.setInt("FaceIndex", index);
		            	nFaceIndex = index;
		            	ppFace = pps[index];	
		            }  
		        } 
		    	else if (nGoJig == _kKeyWord)
		        { 
		        // toggle in or opposite view	
		            if (ssP.keywordIndex() == 0)
		            {
		            	bFront =!bFront;
		            	mapArgs.setInt("showFront", bFront);
		            }    
		        }   
		        else
		        { 
		            eraseInstance(); // do not insert this instance
		            return; 
		        }
		    }			
			//End Face selection//endregion 		
			ssP.setSnapMode(false, 0); // turn on snaps	
	
		}	
	// orthogonal view, set ref or top side
		else
		{ 
			vecFace*=nFaceIndex; 
		}
		

		Point3d ptFace = qdr.pointAt(0,0,0) + .5 * vecFace * qdr.dD(vecFace);
		Plane pnFace = Plane(ptFace, vecFace);

	//region Show Jig
		PrPoint ssPLoc(T("|Select location|"), _Pt0); // second argument will set _PtBase in map
	    Map mapArgs;
	    mapArgs.setPlaneProfile("ppFace", ppFace);
	    mapArgs.setString("Definition", sDefinition);
	   //mapArgs.setInt("FaceIndex", nFaceIndex);
	   
	    int nGoJig = -1;
	    while (nGoJig != _kOk && nGoJig != _kNone)
	    {
	        nGoJig = ssPLoc.goJig(kJigLocation, mapArgs); 
	        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
	        
	        if (nGoJig == _kOk)
	        {
	            Point3d ptPick= ssPLoc.value(); //retrieve the selected point
	            Line(ptPick, vecFace).hasIntersection(pnFace, ptPick);
	            //
	            
	            CoordSys cs = ppFace.coordSys();
	            CoordSys csAlign;
	            csAlign.setToAlignCoordSys(_Pt0, _XE, _YE, _ZE, ptPick, cs.vecX(), cs.vecY(), cs.vecZ());
	            _ThisInst.transformBy(csAlign);
	            _Pt0 = ptPick; 
	        }
//	        else if (nGoJig == _kKeyWord) // TODO add options
//	        { 
//	            if (ssPLoc.keywordIndex() == 0)
//	                mapArgs.setInt("isLeft", TRUE);
//	            else 
//	                mapArgs.setInt("isLeft", FALSE);
//	        }
	        else if (nGoJig == _kCancel)
	        { 
	          //  eraseInstance(); // do not insert this instance
	            return; 
	        }
	    }			
	//End Show Jig//endregion 
	


	//endregion 
	
	
	
	
	
	
	
	
	

		setExecutionLoops(2);
		return;
	}//endregion	


//region Trigger Import/Export Settings
	if (findFile(sFullPath).length()>0)
	{ 
		String sTriggerImportSettings = T("|Import Settings|");
		addRecalcTrigger(_kContext, sTriggerImportSettings );
		if (_bOnRecalc && _kExecuteKey==sTriggerImportSettings)
		{
			mapSetting.readFromXmlFile(sFullPath);	
			if (mapSetting.length()>0)
			{ 
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);	
				reportMessage(TN("|Settings successfully imported from| ") + sFullPath);	
			}
			setExecutionLoops(2);
			return;
		}			
	}

// Trigger ExportSettings
	if (mapSetting.length() > 0)
	{
		String sTriggerExportSettings = T("|Export Settings|");
		addRecalcTrigger(_kContext, sTriggerExportSettings );
		if (_bOnRecalc && _kExecuteKey == sTriggerExportSettings)
		{
			int bWrite;
			if (findFile(sFullPath).length()>0)
			{ 
				String sInput = getString(T("|Are you sure to overwrite existing settings?|") + " [" + T("|No|") +"/"+T("|Yes|")+"]").left(1);
				bWrite = sInput.makeUpper() == T("|Yes|").makeUpper().left(1);
			}
			else bWrite = true;
				
			if (bWrite && mapSetting.length() > 0)
			{ 
				if (mo.bIsValid())mo.setMap(mapSetting);
				else mo.dbCreate(mapSetting);
				
			// make sure the path exists	//HSB-10750
				int bPathFound= sFolders.find(sFolder)>-1?true:makeFolder(sPath+"\\"+sFolder);	
				
			// write file	
				mapSetting.writeToXmlFile(sFullPath);
				
			// report rsult of writing	
				if (findFile(sFullPath).length()>0)		reportMessage(TN("|Settings successfully exported to| ") + sFullPath);
				else									reportMessage(TN("|Failed to write to| ") + sFullPath);		
			}
			
			setExecutionLoops(2);
			return;
		}
	}
//endregion 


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
        <int nm="BreakPoint" vl="333" />
        <int nm="BreakPoint" vl="560" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22374 initial version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="7/5/2024 4:51:46 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End