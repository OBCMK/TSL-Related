#Version 8
#BeginDescription
#Versions
Version 3.5 20.11.2023 HSB-20680 key to accept/reject dimension requests consolidated , Author Thorsten Huck


Consumes all drills applied to the entity

This tsl is only executed by the shopdraw engine and not to be inserted in model.

To use it one needs to append it to the ruleset of a multipage style.
Category: :kREntity
Type: Hsb_BeamEnt, Hsb_SheetEnt, Hsb_PanelEnt





#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 5
#KeyWords shopdraw, drill, grouping, pattern, filter, sd
#BeginContents
/// History//region
//#Versions
// Version 3.5 20.11.2023 HSB-20680 key to accept/reject dimension requests consolidated , Author Thorsten Huck
///<version   value="3.4" date="16apr20" author="marsel.nakuci@hsbcad.com"> HSB-7278: read the mapToolEnts if length()>0 </version>
///<version   value="3.3" date="19dec18" author="thorsten.huck@hsbcad.com"> bugfix reading exclude list </version>
///<version   value="3.2" date="19apr18" author="thorsten.huck@hsbcad.com"> new property 'View ID' limits execution to specified views, Default (empty) = all views </version>
///<version   value="3.1" date="10apr18" author="thorsten.huck@hsbcad.com"> Default entries stored in dwg if no external settings are found </version>
///<version   value="3.0" date="26mar18" author="thorsten.huck@hsbcad.com"> NOTE: new settings structure, settings MUST be imported using hsbTslSettingsIO </version>
///<version   value="2.9" date="13feb17" author="thorsten.huck@hsbcad.com"> bugfix tsl based filtering of dimlines supported of single drills </version>
///<version   value="2.8" date="13feb17" author="thorsten.huck@hsbcad.com"> tsl based filtering of dimlines supported of single drills </version>
///<version   value="2.7" date="08feb17" author="thorsten.huck@hsbcad.com"> new properties stereotype width 1 and width 2 </version>
///<version   value="2.6" date="06feb17" author="thorsten.huck@hsbcad.com"> tsl based text suppression supported ('addToMultipage') </version>
///<version   value="2.4" date="21oct16" author="thorsten.huck@hsbcad.com"> bugfix vertical and 1-dimensional patterns </version>
///<version   value="2.3" date="19nov15" author="thorsten.huck@hsbcad.com"> grouping width added </version>
///<version   value="2.2" date="18nov15" author="thorsten.huck@hsbcad.com"> external settings file supported, NOTE: map structure has been changed </version>
///<version   value="2.1" date="19sep13" author="th@hsbCAD.de"> RejectPatternsWithLocationOverlapCount = 2 </version>
///<version   value="2.0" date="11sep13" author="th@hsbCAD.de"> new options to set refernce mode, max interdistance, enhanced panel support </version>
///<version   value="1.9" date="16aug13" author="th@hsbCAD.de"> hardware description as option added, y-Dimension of individual drills will snap to closest segment of bounding rectangle, pattern interdistance set to 300mm, x-Dimension will be grouped in point request, pattern types introduced, non pattern drill x-Dimension added, pattern interdistance reduced to 250mm  </version>
/// <summary Lang=en>
/// Consumes all drills applied to the entity
/// </summary>

/// <remark Lang=en>
/// Requires hsbCAD 2014, build 19.0.37.0 or higher
/// </remark>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: :kREntity
/// Type: Hsb_BeamEnt
/// </insert>//endregion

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
//end constants//endregion


	
	
	String sDisabled = T("|Disabled|");
	String strDllPath= _kPathHsbInstall+"\\NetAc\\hsbGeoPattern.dll";
	String strClassName="hsbGeoPattern.PatternGenerator";
	String strFunction="Run";

	double dDecRel = U(1,"mm")/U(1);
	U(1,"mm");
	int nDecimals=0;
	if (dDecRel==U(0.1))
		nDecimals=1;
	else if (dDecRel==U(0.001))
		nDecimals=3;		

	String sDesc =T("|Sets the stereotype in the designated direction.|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Empty to suppress dimensions|");


// SETTINGS //region
// settings prerequisites
	String sDictionary = "hsbTSL";
	String sPath = _kPathHsbCompany+"\\TSL";
	String sFolder="Settings";
	String sScript = _bOnDebug?"sd_DrillPattern":scriptName();
	Map mapSetting;

// find settings file
	String sFolders[]=getFoldersInFolder(sPath); 
	int bPathFound;
	if (_bOnInsert)
		bPathFound= sFolders.find(sFolder)>-1?true:makeFolder(sPath+"\\"+sFolder);	
	String sFullPath = sPath+"\\"+sFolder+"\\"+sScript+".xml";
	String sFile=findFile(sFullPath); 

// read a potential mapObject
	MapObject mo(sDictionary ,sScript);
	if (mo.bIsValid())
	{
		mapSetting=mo.map();
		setDependencyOnDictObject(mo);
	}
	// create a mapObject to make the settings persistent	
	else if ((_bOnInsert || _bOnDebug) && !mo.bIsValid() && sFile.length()>0)
	{
		mapSetting.readFromXmlFile(sFile);
		mo.dbCreate(mapSetting);
	}	

// build a default map if no settings are found
	if (mapSetting.length()<1)
	{ 
		Map mapRules,mapToolEnts, mapToolEnt;
		mapToolEnt.setString("ToolEnt", "hsbGrainDirection");// name the toolEnt to be excluded or included
		mapToolEnt.setInt("Exclude", 1);// exclude the specified tool ent, 0 = include
		mapToolEnts.appendMap("ToolEnt[]", mapToolEnt);
		
		{ 
			Map mapDiams, mapRule;
			mapDiams.setDouble("Diameter", U(8));
			mapDiams.setDouble("Diameter", U(20));
			
			mapRule.setString("Name", "Demo Drills 8-20mm");
			mapRule.setString("Stereotype", "Drill8-20mm");
			mapRule.appendMap("Diameter[]", mapDiams);
			mapRules.appendMap("Rule", mapRule);
		}
		{ 
			Map mapDiams, mapRule;
			mapDiams.setDouble("Diameter", U(21));
			mapDiams.setDouble("Diameter", U(50));
			
			mapRule.setString("Name", "Demo Drills 21-50mm");
			mapRule.setString("Stereotype", "Drill21-50mm");
			mapRule.appendMap("Diameter[]", mapDiams);
			mapRules.appendMap("Rule", mapRule);
		}
		
	// Header
		Map mapHeader;
		mapHeader.setString("Name", T("|Drill Pattern|"));
		mapHeader.setString("Description", T("|Specifies extended properties of the ruleset tsl|"));
		mapHeader.setString("Dictionary", "hsbTSL");
		mapHeader.setString("Entry", "sd_DrillPattern");

		mapSetting.appendMap("Header", mapHeader);
		mapSetting.appendMap("ToolEnt[]", mapToolEnts);
		mapSetting.appendMap("Rule[]", mapRules);
		
		mo.dbCreate(mapSetting);
	}
//endregion		


// get toolEnt and rule maps
	Map mapRules = mapSetting.getMap("Rule[]");
	Map mapToolEnts = mapSetting.getMap("ToolEnt[]");
	if(bDebug)reportMessage("\n"+ scriptName() + " rules " + mapRules + "\n toolEnts " + mapToolEnts);
	

/// collect custom rules
	String sGroupings[] = {sDisabled};
	if (mapRules.length()>0)
		sGroupings.append(T("|Enabled|"));

// Stereotypes Length
	String sCatStereotypes = T("|Stereotypes Length|");
	
	String sStereotypeLinearName = T("|Length|");
	PropString sStereotypeLinear(0,"Linear", sStereotypeLinearName);
	sStereotypeLinear.setDescription(sDesc);
	sStereotypeLinear.setCategory(sCatStereotypes );
	
	String sStereotypeLinear1Name = T("|Length|") + " 1";
	PropString sStereotypeLinear1(1,"Linear", sStereotypeLinear1Name);
	sStereotypeLinear1.setDescription(sDesc);
	sStereotypeLinear1.setCategory(sCatStereotypes);

	String sStereotypeLinear2Name = T("|Length|") + " 2";
	PropString sStereotypeLinear2(2,"Linear", sStereotypeLinear2Name);
	sStereotypeLinear2.setDescription(sDesc);
	sStereotypeLinear2.setCategory(sCatStereotypes);
	
	String sStereotypeLinear3Name = T("|Length|") + " 3";
	PropString sStereotypeLinear3(3,"Linear", sStereotypeLinear3Name);
	sStereotypeLinear3.setDescription(sDesc);
	sStereotypeLinear3.setCategory(sCatStereotypes);
	
	String sLengthGroupingName = T("|Grouping Rule|");
	PropString sLengthGrouping(4,sGroupings, sLengthGroupingName );
	sLengthGrouping.setDescription(T("|Specifies the rule name of grouped diameters and their stereotype assignment.|") + " " + T("|Requires external configuration file|"));
	sLengthGrouping.setCategory(sCatStereotypes);		

// Stereotypes Width
	String sCatStereotypesWidth = T("|Stereotypes Width|");
	
	nStringIndex+=4; // keep compatibility to previous versions
	String sStereotypeWidthName = T("|Width|");
	PropString sStereotypeWidth(5,"Linear", sStereotypeWidthName);
	sStereotypeWidth.setDescription(sDesc);
	sStereotypeWidth.setCategory(sCatStereotypesWidth );

	String sStereotypeWidth1Name = T("|Width|") + " 1";
	PropString sStereotypeWidth1(13,"Linear", sStereotypeWidth1Name);
	sStereotypeWidth1.setDescription(sDesc);
	sStereotypeWidth1.setCategory(sCatStereotypesWidth );

	String sStereotypeWidth2Name = T("|Width|") + " 2";
	PropString sStereotypeWidth2(6,"Linear", sStereotypeWidth2Name);
	sStereotypeWidth2.setDescription(sDesc);
	sStereotypeWidth2.setCategory(sCatStereotypesWidth );

	String sStereotypeWidth3Name = T("|Width|") + " 3";
	PropString sStereotypeWidth3(14,"Linear", sStereotypeWidth3Name);
	sStereotypeWidth3.setDescription(sDesc);
	sStereotypeWidth3.setCategory(sCatStereotypesWidth);

	String sWidthGroupingName = T("|Grouping Rule|")+" ";
	PropString sWidthGrouping(7,sGroupings, sWidthGroupingName );
	sWidthGrouping.setDescription(T("|Specifies the rule name of grouped diameters and their stereotype assignment.|") + " " + T("|Requires external configuration file|"));
	sWidthGrouping.setCategory(sCatStereotypesWidth);

	String sMinLocalOffsetName = T("|Min. local dimline offset|");
	PropDouble dMinLocalOffset(nDoubleIndex++,U(1000), sMinLocalOffsetName );
	dMinLocalOffset.setDescription(T("|Specifies the minimal offset of a pattern to any edge of the item to distinguish between a local dimension chain or an overall dimension chain (point request).|") + 
	T("|Enter a high value to force point requests.|"));
	dMinLocalOffset.setCategory(sCatStereotypesWidth );	

// Stereotypes Others
	String sCatStereotypesOther = T("|General Stereotypes|");

	String sStereotypeTextName = T("|Text|");
	PropString sStereotypeText(8,"Text", sStereotypeTextName);
	sStereotypeText.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|texts|") + ". " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Empty to suppress dimensions|"));
	sStereotypeText.setCategory(sCatStereotypesOther);

	String sStereotypeAngularName = T("|Angular|");
	PropString sStereotypeAngular(9,"Angular", sStereotypeAngularName);
	sStereotypeAngular.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|texts|") + ". " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " +T("|Empty to suppress dimensions|"));
	sStereotypeAngular.setCategory(sCatStereotypesOther);


// Dimension setttings
	String sCatRules = T("|Rules|");

// refernce mode
	String sReferenceModes[] = { T("|Extremes|"),T("|Closest Extremepoint|")};
	String sReferenceModeName = T("|Mode Reference Points|");
	PropString sReferenceMode(10,sReferenceModes, sReferenceModeName );
	sReferenceMode.setDescription(T("|Specifies which reference points are added to a dimpoint collection|"));
	sReferenceMode.setCategory(sCatRules);

	String sHardwareDisplays[] = { T("|None|"),T("|Model|"),T("|Article #|"), T("|Description|"),T("|First Article #|")};
	String sHardwareDisplayName = T("|Display Hardware|");
	PropString sHardwareDisplay(11,sHardwareDisplays, sHardwareDisplayName );
	sHardwareDisplay.setDescription(T("|Specifies how potential hardware will be displayed|"));
	sHardwareDisplay.setCategory(sCatRules);
	
// radial dim mode
	String sRadialModes[] = { T("|None|"),T("|Radius|"), T("|Diameter|")};
	String sRadialModeName = T("|Radial Dimension Mode|");
	PropString sRadialMode(12,sRadialModes, sRadialModeName );
	sRadialMode.setDescription(T("|Specifies the mode of radial dimensions|"));
	sRadialMode.setCategory(sCatRules);
			
// pattern detection
	String sCatPattern = T("|Pattern Detection|");
	
	String sMaxInterDistanceName = T("|Max. Inter Distance|");
	PropDouble dMaxInterDistance(nDoubleIndex++,U(1000), sMaxInterDistanceName );
	dMaxInterDistance.setDescription(T("|Specifies the maximal allowed distance between the locations of a pattern|"));
	dMaxInterDistance.setCategory(sCatPattern);	
	
	category = T("|Filter|");
	String sViewIdName=T("|View ID|");	
	PropString sViewId(15, "", sViewIdName);	
	sViewId.setDescription(T("|You may specify view ID's where this rule applies to.|") +  " " + T("|Separate multiple entries with a semicolon.|"));
	sViewId.setCategory(category);

// on insert
	if (_bOnInsert) {
		showDialog();
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
		if (_Map.hasString(nInd)){sStereotypeLinear.set(_Map.getString(nInd++));}	//0
		if (_Map.hasString(nInd)){sStereotypeLinear1.set(_Map.getString(nInd++));}	//1
		if (_Map.hasString(nInd)){sStereotypeLinear2.set(_Map.getString(nInd++));}	//2
		if (_Map.hasString(nInd)){sStereotypeLinear3.set(_Map.getString(nInd++));}	//3		
		if (_Map.hasString(nInd)){sLengthGrouping.set(_Map.getString(nInd++));}	if (sGroupings.find(sLengthGrouping)<0)sLengthGrouping.set(sGroupings[0]);//4
		
		if (_Map.hasString(nInd)){sStereotypeWidth.set(_Map.getString(nInd++));}	//5	
		if (_Map.hasString(nInd)){sStereotypeWidth2.set(_Map.getString(nInd++));}	//6
		if (_Map.hasString(nInd)){sWidthGrouping.set(_Map.getString(nInd++));}	if (sGroupings.find(sWidthGrouping)<0)sWidthGrouping.set(sGroupings[0]);//7
		if (_Map.hasDouble(nInd)){double d = _Map.getDouble(nInd++);	dMinLocalOffset.set(d);}	//8
			
		if (_Map.hasString(nInd)){sStereotypeText.set(_Map.getString(nInd++));}	
		if (_Map.hasString(nInd)){sStereotypeAngular.set(_Map.getString(nInd++));}	
		if (_Map.hasString(nInd)){sReferenceMode.set(_Map.getString(nInd++));}	if (sReferenceModes.find(sReferenceMode)<0)sReferenceMode.set(sReferenceModes[0]);
		if (_Map.hasString(nInd)){sHardwareDisplay.set(_Map.getString(nInd++));}if (sHardwareDisplays.find(sHardwareDisplay)<0)sHardwareDisplay.set(sHardwareDisplays[0]);	
		if (_Map.hasString(nInd)){sRadialMode.set(_Map.getString(nInd++));}		if (sRadialModes.find(sRadialMode)<0)sRadialMode.set(sRadialModes[0]);		
		
		if (_Map.hasDouble(nInd)){double d = _Map.getDouble(nInd++);	dMaxInterDistance.set(d);}
		
		
		if (_Map.hasString(nInd)){sStereotypeWidth1.set(_Map.getString(nInd++));}	//
		if (_Map.hasString(nInd)){sStereotypeWidth3.set(_Map.getString(nInd++));}	//
		if (_Map.hasString(nInd)){sViewId.set(_Map.getString(nInd++));}	//
												
		//if (_Map.hasInt(nInd)){int n = _Map.getInt(nInd++);	if(n<sChildTypes.length() && n>-1) sChildType.set(sChildTypes[n]);}
	
	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		nInd=0;
		_Map.setString(nInd++,sStereotypeLinear);
		_Map.setString(nInd++,sStereotypeLinear1);
		_Map.setString(nInd++,sStereotypeLinear2);
		_Map.setString(nInd++,sStereotypeLinear3);
		_Map.setString(nInd++,sLengthGrouping);		
		
		_Map.setString(nInd++,sStereotypeWidth);
		_Map.setString(nInd++,sStereotypeWidth2);
		_Map.setString(nInd++,sWidthGrouping);		
		_Map.setDouble(nInd++,dMinLocalOffset);
		
		_Map.setString(nInd++,sStereotypeText);											
		_Map.setString(nInd++,sStereotypeAngular);
		_Map.setString(nInd++,sReferenceMode);	
		_Map.setString(nInd++,sHardwareDisplay);	
		_Map.setString(nInd++,sRadialMode);
		
		_Map.setDouble(nInd++,dMaxInterDistance);
		
		_Map.setString(nInd++,sStereotypeWidth1);
		_Map.setString(nInd++,sStereotypeWidth3);
		_Map.setString(nInd++,sViewId);
//_Map.setInt(nInd++,sChildTypes.find(sChildType,0));

		
		return;
	}// END IF bOnMapIO_______________________________________________________

// during shopdrawing
	if (_GenBeam.length()<1 && _Entity.length()>0)
	{
		int nInd;
		String sKey;
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeLinear.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeLinear1.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeLinear2.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeLinear3.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sLengthGrouping.set(_Map.getString(sKey)); nInd++;}			
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeWidth.set(_Map.getString(sKey)); nInd++;}		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeWidth2.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sWidthGrouping.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasDouble(sKey)){dMinLocalOffset.set(_Map.getDouble(sKey)); nInd++;}	
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeText.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeAngular.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sReferenceMode.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sHardwareDisplay.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sRadialMode.set(_Map.getString(sKey)); nInd++;}	

		sKey = nInd;	if (_Map.hasDouble(sKey)){dMaxInterDistance.set(_Map.getDouble(sKey)); nInd++;}										
		
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeWidth1.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeWidth3.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sViewId.set(_Map.getString(sKey)); nInd++;}	
		//sKey = nInd;	if (_Map.hasInt(sKey)){int n=_Map.getInt(sKey);	nInd++;if(n<sChildTypes.length() && n>-1) sChildTypeETool.set(sChildTypes[n]);}		

		//if (bDebug)
		//{
			//reportMessage("\nsStereotypeBeam " + sStereotypeBeam);
			//reportMessage("\nsStereotypeSheet " + sStereotypeSheet);
			//reportMessage("\nsStereotypeTsl " + sStereotypeTsl);
			//reportMessage("\nsTslName " + sTslName);				
			//reportMessage("\nsStereotypeMG " + sStereotypeMG);		
			//reportMessage("\nsStereotypeMC " + sStereotypeMC);	
			//reportMessage("\nsChildType " + sChildType);	
		//}
	}

	if (bDebug>0)reportMessage("\n" + scriptName() +" starting... ");

// properties by index
	int nHardwareDisplay = sHardwareDisplays.find(sHardwareDisplay,0);
	int nRadialMode= sRadialModes.find(sRadialMode,0);
	int nReferenceMode= sReferenceModes.find(sReferenceMode,0);

	int bLengthGrouping = sGroupings.find(sLengthGrouping,0);
	int bWidthGrouping = sGroupings.find(sWidthGrouping,0);


// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];

// get the defining entity
	Entity entDef;
	GenBeam gbDef;
	Body bdDef;
	
// the multipage entity
	Entity entCollector;

// model insert (debugging)
	if (_GenBeam.length()>0)
	{
		gbDef = _GenBeam[0];
		entDef = gbDef;	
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

// collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}
	
// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");


// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());

// the vecs
	Vector3d vecX=gbDef.vecX(),vecY=gbDef.vecY(),vecZ=gbDef.vecZ();		//vecX.vis(ptCen,1);vecY.vis(ptCen,3);vecZ.vis(ptCen,150);
	Point3d ptCen = gbDef.ptCenSolid();
	Quader qdrGb = Quader(gbDef.ptCen(), gbDef.vecX(),gbDef.vecY(),gbDef.vecZ(),gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0);
	
// collect some specific tools of this beam
	AnalysedTool tools[] = gbDef.analysedTools(_bOnDebug); // 2 means verbose reportNotice 
	// collect potential drills
	AnalysedDrill drills[]= AnalysedDrill().filterToolsOfToolType(tools);
	AnalysedCut cuts[]= AnalysedCut().filterToolsOfToolType(tools);

// remove drills defined in exclusion list
//	if (bLengthGrouping || bWidthGrouping)
	// HSB-7278: read the mapToolEnts if length()>0
	if (mapToolEnts.length() > 0)
	{
	// collect list of toool ent names
		String sToolEntNames[0];
		int bExcludes[0];
		int bExcludeRule;
		for (int i=0;i<mapToolEnts.length();i++)
		{
			Map m = mapToolEnts.getMap(i);
			
			String sToolEntName = m.getString("ToolEnt").makeUpper();
			int bExclude = m.getInt("Exclude");
			if (bExclude)bExcludeRule = true;
			if (sToolEntName.length()>0 && sToolEntNames.find(sToolEntName)<0)
			{
				sToolEntNames.append(sToolEntName);
				bExcludes.append(bExclude);
			}
		}
//		if (bDebug>0)reportNotice("\n: found " + sToolEntNames.length() + " to be removed");
		for (int i=drills.length()-1;i>=0;i--)
		{
			ToolEnt tent = drills[i].toolEnt();
			TslInst tsl = (TslInst)tent;
			if (tsl.bIsValid())
			{
				Map map = tsl.map();
				String sScript = tsl.scriptName();
				sScript.makeUpper();
				if (bDebug)reportNotice("\nmap AddToShopdrawing RequestShopdraw: " + map.getInt("RequestShopdraw"));
				int bRemove;
				int nFound =sToolEntNames.find(sScript);
				int bExclude = nFound >- 1 ?bExcludes[nFound]:false;
				if (map.hasInt("RequestShopdraw")) //HSB-20680 key changed to RequestShopdraw (previous AddToMultipage)
				{
					bRemove=!map.getInt("RequestShopdraw");
				}
				else if(bExclude && nFound>-1)//  && ( || (!bExclude && nFound<0 ))
					bRemove=true;
				else if(!bExclude && sToolEntNames.length()>0 && nFound<0 && !bExcludeRule)	
					bRemove=true;					
				if (bRemove)
				{
					drills.removeAt(i);
					if (bDebug)reportNotice("\ni: " +i + " " + tsl.scriptName() + " removed");
				}				
			}
		}
	}
	
// remove any drill which has set the flag 'AddToShopdrawing' = false
	for (int i=drills.length()-1; i>=0 ; i--) 
	{ 
		Entity ent = drills[i].toolEnt();
		TslInst tsl = (TslInst)ent;
		
	}
	
	


// the realBody and the cutted envelope body are used to obtain profiles
	Body bd = gbDef.realBody();
	Body bdCutEnvelope = gbDef.envelopeBody();
	for (int i=0;i<cuts.length();i++)
		bdCutEnvelope.addTool(Cut(cuts[i].ptOrg(),cuts[i].normal()),0);
	

// set default view directions, default is Front - Side - Top - Bottom
	Vector3d vecXViews[]={vecX, vecY, vecX, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ, -vecZ};
	String sViewIds[4];

	
// get list of user ids specifies in the property
	String sPropertyUserIDs[] = sViewId.tokenize(";");
	for (int i=0;i<sPropertyUserIDs.length();i++) 
		sPropertyUserIDs[i].makeUpper(); 



// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");

		vecXViews.setLength(0);
		vecYViews.setLength(0);
		sViewIds.setLength(0);
		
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
	
	// the first view overrides the internal coordSys of the defining entity for the UI to achieve X, Y and Z	
		for(int i=0;i<viewDatas.length();i++)
		{
			ViewData viewData = viewDatas[i];
			String sUserId1 =viewData.viewUserId();
			CoordSys cs = viewData.coordSys();;
			vecXViews.append(cs.vecX());
			vecYViews.append(cs.vecY());
			sViewIds.append(sUserId1);
			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());

//		//the first view overrides the internal coordSys of the defining entity
//			if(i==0)
//			{
//				vecX = cs.vecX();
//				vecY = cs.vecY();
//				vecZ = cs.vecZ();
//			}
		
		}
	}
	vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);	



// loop views
	int nStartView;
	//if (_bOnDebug)nStartView=1;
	for (int v=nStartView; v<vecXViews.length(); v++) 
	{
		PLine plOutline, plCutEnvelope; // the outline in viewing direction. required to achieve a contour where guidelines can snap to
		
		Vector3d vxView = vecXViews[v];
		Vector3d vyView = vecYViews[v];
		Vector3d vzView = vxView.crossProduct(vyView);
		String sUserID=sViewIds[v];

	// validate user ID if specified
		if (sPropertyUserIDs.length()>0 && sPropertyUserIDs.find(sUserID)<0)
		{ 
			reportMessage("\nskipping view " + sUserID);
			continue;
		}

		Vector3d vxDimline = vxView ;
		Vector3d vyDimline = vyView ;	
		
		double dYGenBeam = qdrGb.dD(vyView);
		double dL = gbDef.solidLength();		
		
	// the contour, remove all openings
		Plane pn (Plane(ptCen,vzView));
		PlaneProfile ppShadow = bd.shadowProfile(pn);
		PLine plRings[] =ppShadow .allRings();;
		int bIsOp[] = ppShadow .ringIsOpening();		
		ppShadow.removeAllRings();
		PLine plShadow;		
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r])
			{
				ppShadow.joinRing(plRings[r],_kAdd);	
				if(plShadow.area()<plRings[r].area())
					plShadow=plRings[r];
			}		
		plShadow.vis(v);
		LineSeg segShadow = ppShadow.extentInDir(vxView);

	// the envelope contour with cuts
		PlaneProfile ppCutEnvelope = bdCutEnvelope.shadowProfile(pn);			
		plRings =ppCutEnvelope .allRings();;
		bIsOp = ppCutEnvelope .ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plCutEnvelope.area()<plRings[r].area())
				plCutEnvelope= plRings[r];
		plCutEnvelope.vis(2);
				
	// get offseted outline
		PlaneProfile ppDimOutline = ppShadow;
		ppDimOutline.shrink(-U(5));
		plRings =ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];
				

	// the ref points in x-direction
		Point3d ptsRefX[0];
		ptsRefX.append(segShadow.ptStart());
		ptsRefX.append(segShadow.ptEnd());
		ptsRefX = Line(ptCen,vxView).orderPoints(ptsRefX);

	// the ref points in y-direction
		Point3d ptsRefY[0];
		ptsRefY.append(segShadow.ptStart());
		ptsRefY.append(segShadow.ptEnd());
		ptsRefY = Line(ptCen,vyView).orderPoints(ptsRefY);
			
	// collect drills being perp to the view
		AnalysedDrill drillsView[0];		
		for (int d=0; d<drills.length(); d++) 
		{
			if (drills[d].vecZ().isParallelTo(vzView))
			{
				drillsView.append(drills[d]);
				//drills[d].vecFree().vis(drills[d].ptStart(),v);
			}	
		}
		
		int nNumDrills = drillsView.length();
		int bIsInPatterns[nNumDrills];// will collect every index of a drill which is in a pattern
		
	// collect PatternInput
		Map mapIn, mapPatternGeneration, mapPatternInput, mapLocations;
		mapPatternInput.setInt("MAV",1);
		mapPatternInput.setDouble("MaximumAllowedLocationInterDistance",dMaxInterDistance);
		//mapPatternInput.setDouble("EqualDistanceTolerance",dEps);
		
		mapPatternInput.setInt("RejectPatternsWithLocationOverlapCount",2);
		mapPatternInput.setInt("AllowVec1DPatterns",1);
		mapPatternInput.setInt("AllowVec2DPatterns",1);	
		
		mapPatternInput.setPoint3d("ptOrg",ptCen);
		mapPatternInput.setVector3d("vecX",vxView);
		mapPatternInput.setVector3d("vecY",vyView);
		mapPatternInput.setVector3d("vecZ",vzView);							
		
		for (int d=0; d<drillsView.length(); d++) 
		{
			Map mapLocation;
			mapLocation.setInt("MAV",1);
			mapLocation.setPoint3d("Pt",drillsView[d].ptStart());	
			mapLocation.setString("UniqueId",d);
			String compareKey =drillsView[d].dDepth() +"_"+ drillsView[d].dDiameter();
			mapLocation.setString("CompareKey",compareKey );	
			mapLocations.appendMap("Location",mapLocation);	
		}	
		mapPatternInput.setMap("Location[]",mapLocations);
		mapPatternGeneration.setInt("MAV",1);
		mapPatternGeneration.setMap("PatternInput",mapPatternInput);
		mapIn.setMap("PatternGeneration", mapPatternGeneration);
	// write map to file in debug
		//if (bDebug>0)mapIn.writeToDxxFile(_kPathDwg +"\\patternInput_view " + v + ".dxx");		
		
	// call pattern generator	
		Map mapOut =	callDotNetFunction2(strDllPath, strClassName, strFunction, mapIn);
	// write map to file in debug
		if (bDebug>0)mapOut .writeToDxxFile(_kPathDwg +"\\patternOutput_view " + v + ".dxx");		
				
	// collect patterns	 and the hull of each pattern
		Map mapPatterns = mapOut.getMap("PATTERNOUTPUT\\PATTERNS");
		PLine plHulls[0];
		int bAlignedXs[0];
		int nPatternTypes[0];//	// 0 = undefined, 1= parallel 2D Pattern, 2=staggered X-parallel 2D Pattern, 3=staggered Y-parallel 2D Pattern, 4=rotated 2D Patterns, 5= 1D Patterns, 6= non orthogonal 1D Patterns
		Vector3d vecAs[0], vecBs[0];
		
		for (int i=0;i<mapPatterns.length();i++)
		{
			Map mapPattern =mapPatterns.getMap(i);
			Map mapLocations =mapPattern.getMap("Locations");
			Vector3d vecA, vecB;
			double dDiameter;
			int nPatternType;
			int bIs2D = mapPatterns.keyAt(i)=="Vec2D";
			if(bIs2D)// 2D
			{
				vecA = mapPattern.getVector3d("vecA");
				vecB = mapPattern.getVector3d("vecB");
				
				if (vecA.isPerpendicularTo(vecB) && (vecA.isParallelTo(vxView) || vecB.isParallelTo(vxView)))
					nPatternType =1;
				else if (vecA.isParallelTo(vxView) || vecB.isParallelTo(vxView))
					nPatternType =2;
				else if (vecA.isParallelTo(vyView) || vecB.isParallelTo(vyView))
					nPatternType =3;
				else if (!vecA.isParallelTo(vxView) && !vecA.isParallelTo(vyView) && !vecB.isParallelTo(vxView)&& !vecB.isParallelTo(vyView))
					nPatternType =4;				
				
			}
			else // 1D
			{
				vecA = mapPattern.getVector3d("vec");
				vecB = vecA.crossProduct(-vzView);
				if (vecA.isParallelTo(vxView) || vecA.isParallelTo(vyView)) nPatternType = 5;
				else	 nPatternType = 6;
			}
			reportMessage("\nPattern Type " + nPatternType);
			vecA.normalize();vecA.vis(_Pt0,3);
			vecB.normalize();vecB.vis(_Pt0,3);
			vecAs.append(vecA);
			vecBs.append(vecB);
			nPatternTypes.append(nPatternType);	

		// flag if this pattern aligns with the x-View direction	
			int bAlignedX = (vecA.isParallelTo(vxView) || (bIs2D && vecB.isParallelTo(vxView)) || (bIs2D && vecA.isPerpendicularTo(vxView)));
			bAlignedXs.append(bAlignedX);
	
		// collect all locations		
			Point3d pts[0];
			for (int l=0;l<mapLocations.length();l++)
			{
				int n = mapLocations.getString(l).atoi();
				if (n<nNumDrills)
				{
					bIsInPatterns[n]=true;
					AnalysedDrill drill =  drillsView[n];
					pts.append(drill.ptStart());
					dDiameter= drill.dDiameter();
				}				
			}// next l
			

		// for 2D create a hull
			PLine plHull;
			if (bIs2D)	
			{
				plHull.createConvexHull(pn, pts);
				PlaneProfile pp(plHull);
				//pp.shrink(-.5*dDiameter);
				plRings =pp.allRings();
				bIsOp = pp.ringIsOpening();
				for (int r=0; r<plRings.length(); r++) 
					if (!bIsOp[r] && plHull.area()<plRings[r].area())
						plHull= plRings[r];						
			}
		// 1D will be provided as rectangle	
			else
			{
				double dSize = dEps;//.5*dDiameter
				pts = Line(ptCen,vecA).orderPoints(pts);
				if (pts.length()>1)
					plHull.createRectangle(LineSeg(pts[0]-(vecA+vecB)*dSize,pts[pts.length()-1]+(vecA+vecB)*dSize), vecA,vecB);	
			}
			plHull.vis(i);
			plHulls.append(plHull);	
		}// next i pattern
		

	// collect a group index per pattern if the aligned x-dimension can be collected in the same stereotype/dimrequest point or if it needs to contribute to a separate dimrequestChain
		PlaneProfile ppGroups[0];
		int nPatternGroupIndices[0];
		for (int i=0;i<mapPatterns.length();i++)
		{		
			LineSeg seg=PlaneProfile(plHulls[i]).extentInDir(vxDimline);
			Point3d ptMid = seg.ptMid();
			double dX = abs(vxDimline.dotProduct(seg.ptStart()-seg.ptEnd()));
			double dY = abs(vyDimline.dotProduct(seg.ptStart()-seg.ptEnd()));
			//seg.vis(3);
			
		// swap vyDimline side: take whatever side is closer to the mid point of the pattern
			if (vyDimline.dotProduct(ptMid-ptCen)<0)vyDimline*=-1;
		
		// create a rectangle which intersects the corresponding dimside
			PLine plRec;
			plRec.createRectangle(LineSeg(ptMid-vxDimline*.5*dX-vyDimline*.5*dY,ptMid+vxDimline*.5*dX+vyDimline*(.5*dY+dYGenBeam)), vxDimline, vyDimline);
			PlaneProfile pp(plRec);
			
		// check intersections, if intersections are found add another group. the dim groups are limited to the total number of 4
			int nPatternGroupIndex;
			if (ppGroups.length()<1)// the base group
			{
				ppGroups.append(pp);
				nPatternGroupIndices.append(nPatternGroupIndex);
			}
			else
			{
				nPatternGroupIndex=-1;
				for (int g=0;g<ppGroups.length();g++)
				{
					PlaneProfile ppTest = ppGroups[g];
				// assign to a patterngroup where this does not intersect	
					if (!ppTest.intersectWith(pp))
					{
						ppGroups[g].unionWith(pp);
						nPatternGroupIndex=g;
						break;
					}
				// assign to patterngroup where intersection does not modify the group. this happens for hole/sinkhole pattern relations	
					else if (abs(pp.area() - ppTest.area())<pow(dEps,2))
					{
						seg.vis(32);
						nPatternGroupIndex=g;
						break;							
					}
				}
				if (nPatternGroupIndex<0)
				{
					ppGroups.append(pp);
					nPatternGroupIndex= ppGroups.length()-1;	
				}
				if (nPatternGroupIndex<0 || nPatternGroupIndex>3) nPatternGroupIndex=0;// default to group 0 when total number exceeds
				nPatternGroupIndices.append(nPatternGroupIndex);
			}
			//pp.vis(nPatternGroupIndex);
			
		}// next i mapPatterns
		//continue;
				
	// loop patterns_____________________________________________________________________________loop patterns
		// set a start and end index to debug one pattern only
		int nPatternStart, nPatternEnd=mapPatterns.length();
		int nColor = _ThisInst.color();
		if (_bOnDebug && nColor>-1 && nColor<nPatternEnd)
		{
			nPatternStart=nColor;
			nPatternEnd=nPatternStart+1;
		}
	
	// loop				
		for (int i=nPatternStart;i<nPatternEnd;i++)
		{
			Point3d ptsDim [0],ptsLocs [0];
			Map mapPattern = mapPatterns.getMap(i);

			Vector3d vecA, vecB;
			double dDiameter, dDepth;
			int bThrough;
			int bIs2D = mapPatterns.keyAt(i)=="Vec2D";
			if(bIs2D)// 2D
			{
				vecA = mapPattern.getVector3d("vecA");
				vecB = mapPattern.getVector3d("vecB");
			}
			else // 1D
			{
				vecA = mapPattern.getVector3d("vec");
				vecB = vecA.crossProduct(-vzView);	
			}
			vecA.normalize();
			vecB.normalize();

		// collect drills and the referenced toolEnts of this pattern
			mapLocations = mapPattern.getMap("Locations");
			ToolEnt tents[0];			
			for (int l=0;l<mapLocations.length();l++)
			{
				int n = mapLocations.getString(l).atoi();
				if (n<nNumDrills)
				{
					AnalysedDrill drill =  drillsView[n];
					bThrough = drill.bThrough();
					dDepth = drill.dDepth();
					tents.append(drill.toolEnt());
					Point3d pt = drill.ptStart();
					drill.vecFree().vis(pt,i);	
					ptsLocs .append(pt);
					dDiameter= drill.dDiameter();
				}
			}	
			
		// continue on failure
			if (ptsLocs.length()<1)continue;
						
			Point3d ptMid;
			ptMid.setToAverage(ptsLocs);

			vecA.vis(ptMid,i);
			vecB.vis(ptMid,3);
			
		// check if pattern is aligned with view
			int bAlignedX =bAlignedXs[i];
			int nPatternType = nPatternTypes[i];

		//prerequisites for x-dimensions and patternGroup assignment		
			vxDimline = vxView;
			vyDimline = vyView;
			if (!bAlignedX && vecA.isParallelTo(vyDimline)) // version 2.4
			{
				vxDimline = vyView;
				vyDimline = -vxView;			
			}
			
		// swap vyDimline side: take whatever side is closer to the mid point of the pattern
			if (vyDimline.dotProduct(ptMid-ptCen)<0)vyDimline*=-1;
		
		// set the staggered sterotpye upon group pattern index
			String sThisStereotype=sStereotypeLinear;
			String sDimlineDescription;
			int nPatternGroupIndex = nPatternGroupIndices[i];
			if (bLengthGrouping)
			{
			// find diameter in rules
				for (int r=0;r<mapRules.length();r++)
				{
					Map mapRule = mapRules.getMap(r);
					Map mapDiameters = mapRule.getMap("Diameter[]");
					if (mapDiameters.length()==1 && dDiameter==mapDiameters.getDouble("Diameter"))
					{
						sThisStereotype=mapRule.getString("Stereotype");
						sDimlineDescription = "ø "+dDiameter;
						break;
					}
					else if (mapDiameters.length()==2)
					{
						double dDiameters[] = {mapDiameters.getDouble(0),mapDiameters.getDouble(1)};
						if (dDiameters[0]>dDiameters[1])dDiameters.swap(0,1);
						if(dDiameter>=dDiameters[0] && dDiameter<=dDiameters[1])
						{
							sThisStereotype=mapRule.getString("Stereotype");
							sDimlineDescription = "ø "+dDiameter;
							break;
						}
					}
				}
				
			}
			else if (nPatternGroupIndex==1)sThisStereotype=sStereotypeLinear1;
			else if (nPatternGroupIndex==2)sThisStereotype=sStereotypeLinear2;
			else if (nPatternGroupIndex==3)sThisStereotype=sStereotypeLinear3;
			
			if(bDebug)reportMessage("\n"+ scriptName() + " diameter " + dDiameter + " uses length stereotype " + sThisStereotype);
		// add reference points
			if(nPatternGroupIndex<ppGroups.length() && !bLengthGrouping)
			{
				PlaneProfile pp=ppGroups[nPatternGroupIndex];
				Point3d pt1 = ptsRefX[0];
				Point3d pt2 = pp.closestPointTo(pt1);			
				double d1 = abs(vxDimline.dotProduct(pt1-pt2));
				Point3d pt3 =  ptsRefX[1];
				Point3d pt4 = pp.closestPointTo(pt3);			
				double d2 = abs(vxDimline.dotProduct(pt3-pt4));	
			// add if closer to 1/3 of length
				if (dL/3>d1 || d1<d2)ptsDim.append(pt1);
				if (dL/3>d2 || d2<d1)ptsDim.append(pt3);
			}
			
			if (_bOnDebug)
			{
				Display dp(nPatternType);
				dp.textHeight(U(40));
				dp.draw("PType:"+nPatternType, ptMid,_XW,_YW,0,0,_kDeviceX);
				dp.draw("PGroup:"+nPatternGroupIndex, ptMid,_XW,_YW,0,-3,_kDeviceX);
				if(nPatternGroupIndex<ppGroups.length()) dp.draw(ppGroups[nPatternGroupIndex]);	
			}
		
// DIM 0		
		// add radial dimension to the most center oriented location
			if (nRadialMode>0)
			{
				Vector3d vxRad = vxView+vyView;	
				if (vxRad.dotProduct(ptCen-ptMid)<0) 
					vxRad = -vxView+vyView;	
				Point3d ptsRad[0],ptRad = ptsLocs[0];
				ptsRad = Line(ptMid,-vxRad).orderPoints(ptsLocs);
				if (ptsRad.length()>0)ptRad = ptsRad[0];
				vxRad.normalize();
				// radius
				if (nRadialMode==1)
				{
					DimRequestRadial drRad(strParentKey,ptRad,ptRad+vxRad*dDiameter/2 );
					drRad.addAllowedView(vzView, true);
					addDimRequest(drRad);
				}
			}
			

		// get most X-aligned
			Vector3d vecXTest = qdrGb.vecD(vecA);
			if (qdrGb.vecD(vecA).isParallelTo(vxView))
				vecXTest = vecA;
			else if (qdrGb.vecD(vecB).isParallelTo(vxView) && bIs2D)
				vecXTest = vecB;
			Vector3d vecYTest=vecXTest.crossProduct(-vzView);	
			
			vecXTest.vis(ptMid,i);
			vecYTest.vis(ptMid,3);
			
		
	
			
// X-DIM____________________________________________________________________________________________________X - DIM ________________________			
		// the X-Dimension differntiates the following conditions
		// 1. parallel 2D Pattern 
		// 2. staggered X-parallel 2D Pattern
		// 3. staggered Y-parallel 2D Pattern
		// 4. rotated 2D Patterns
		// 5. 1D Patterns		
		//	1.		2.		3. 		4.			5.			6. 
		/// ooo		  ooo	 ooo	   o  		o	ooo		o
		//  ooo		 ooo	ooo		o    o		o			  o
		//  ooo	 	ooo		oo		 o     o	o			    o
 		//					o		   o     	
			
			{
				String sDebugAppendix = sThisStereotype.left(2)+".."+sThisStereotype.right(2);
				if (nPatternType==1 || nPatternType==3 || nPatternType==5  || nPatternType==6)
					ptsDim = ptsLocs;	
				else if (nPatternType==2)
				{
				// get outmost row
					Point3d ptsY[] = Line(ptMid,-vyDimline).orderPoints(ptsLocs);
					if (ptsY.length()>0)
						for (int p=0;p<ptsLocs.length();p++)
							if (abs(vyDimline.dotProduct(ptsLocs[p]-ptsY[0]))<dEps)
								ptsDim.append(ptsLocs[p]);	
				}
				else// rotated or undefined
				{
					PLine plHull;
					plHull.createConvexHull(pn, ptsLocs);//plHull.vis(4);
					ptsDim = Line(ptMid,vxView).orderPoints(plHull.vertexPoints(true));	
				}
				
				for (int p=0;p<ptsDim.length();p++)
					ptsDim[p].vis(nPatternType);

			// order dim points and add viewX requests to chain						
				Line lnX(ptCen, vxDimline);
				ptsRefX = lnX.orderPoints(ptsRefX);	
				if (nReferenceMode==0)
					ptsDim.append(ptsRefX);
				else if(ptsRefX.length()>0)
					ptsDim.append(ptsRefX[0]);							
				ptsDim = lnX.orderPoints(ptsDim);
			
				for (int p = 0; p < ptsDim.length();p++)
				{
				// snap to outline contour
					Point3d pt = ptsDim[p];
					Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
					ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
					if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
					
					DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//					
					dr.setStereotype(sThisStereotype);//
					dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
					
					if(bDebug>0)	dr.setNodeTextCumm("<>"+"#4" + nPatternGroupIndex + sDebugAppendix);
					else if(sDimlineDescription.length()>0)
					{
						if (p==0 && sDimlineDescription.length()>0)	dr.setNodeTextCumm(sDimlineDescription);	
						else			dr.setNodeTextCumm(" ");						
					}
					else
					{					
						if (p==0 && sDimlineDescription.length()>0)	dr.setIsChainDimReferencePoint(true);	
						else			dr.setNodeTextCumm("<>");
					}
								
					dr.vis(20); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector	
				}// next p				
			}	
		// END X-DIM ______________________________________________________________________________________ X-DIM __________________________	

// X-unaligned patterns will donate the y bounding extremes to a local vecY view chain
			if ((nPatternType==4 || nPatternType==6) && sStereotypeWidth2!="---")
			{
				String sStereotype = sStereotypeWidth2;
				Vector3d vecX=vyView, vecY=-vxView;	
				Point3d ptsChain[0];
								
			// collect dimpoints from hull	for 2d patterns
				if (bIs2D)
				{
					PLine plHull;
					plHull.createConvexHull(pn, ptsLocs);
					plHull.vis(4);
					ptsChain = Line(ptMid,vxView).orderPoints(plHull.vertexPoints(true));	
				}
			// collect all for 1D Patterns	
				else
				{
					ptsChain =ptsLocs;
				}
			
			// set dim location to most left point
				Point3d ptsX[]=Line(ptMid,vxView).orderPoints(ptsChain);
			
			// vis		
				for (int p=0;p<ptsChain.length();p++)		ptsChain[p].vis(p);

			// add y-ref point
				if (ptsRefY.length()>1)
				{
					if (abs(vyView.dotProduct(ptMid-ptsRefY[0]))<abs(vyView.dotProduct(ptMid-ptsRefY[1])))
						ptsChain.append(ptsRefY[0]);
					else
						ptsChain.append(ptsRefY[1]);
				}

			// fall back to reduced details
				if (ptsChain.length()<3 && sStereotypeWidth!="---")
					sStereotype = sStereotypeWidth;				
	
				
				if (ptsChain.length()>1)
				{
					Plane pn(ptsChain[0],vecY);
					if (ptsX.length()>0)pn=Plane(ptsX[0],vecY);

					DimRequestChain drChain(strParentKey, vecX , vecY, _kDimNone, _kDimNone);				
					ptsChain=Line(ptMid,vecX).orderPoints(pn.projectPoints(ptsChain));
					if (ptsChain.length()>1)
					{
						for (int p=0;p<ptsChain.length();p++)
						{
							if(bDebug>0)	// debug display
								drChain.addNode(ptsChain[p],"<>"+"c4Delta" ,"c4");
							else if (p==0)
								drChain.addNode(ptsChain[p],"<>" ," ");	
							else
								drChain.addNode(ptsChain[p],"<>" ,"<>");		
						} 
						drChain.setStereotype(sStereotype);
						drChain.setMinimumOffsetFromDimLine(0); 
						drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView			
						drChain.vis(2);
						addDimRequest(drChain); // append to shop draw engine collector
					}	
				}
			}	
			
// for staggered or rotated patterns test if pattern is closed to end or start and parallel to any cut
			int bPatternAtEnd;	
			{
				Vector3d vecDir = -vecX;
				if (vecX.dotProduct(ptMid-ptsRefX[0])<0)vecDir*=-1;				
				Line ln(ptMid,-vecDir);
				Point3d pts[0];pts = ln.orderPoints(ptsLocs);
				
			// test midpoint against edge
				Point3d ptsInt[] = ln.orderPoints(plCutEnvelope.intersectPoints(Plane(ptMid,vecDir.crossProduct(vzView))));	
				if (ptsInt.length()>0)
				{
					Point3d ptRef=ptsInt[0];
					double  dXActual= abs(vecX.dotProduct(ptRef-ptMid));
					double dXNominal= abs(vecX.dotProduct(pts[0]-pts[pts.length()-1]))/2;
					if (dXActual<dXNominal)
					{
						bPatternAtEnd=true;
						if (nPatternType!=1 && nPatternType!=5)
						{
						// test if any cut normal is perp to one pattern vec
							for (int c=0;c<cuts.length();c++)
							{
								Vector3d normal = cuts[c].normal();
								
								if (normal.dotProduct(vecDir)<0 || (!normal.isPerpendicularTo(vecA) && !normal.isPerpendicularTo(vecB)))continue;
								
								Vector3d vecX, vecY, vecZ;
								Vector3d vecThis;
								if (normal.isPerpendicularTo(vecA))
									vecThis = vecA;
								else
									vecThis = vecB;							
								vecZ = vecThis.crossProduct(vecDir);
								vecX = vecThis.crossProduct(vecZ);
								vecY = vecX.crossProduct(-vecZ);
								if (vecX.dotProduct(vecDir)<0)vecX*=-1;
								if (vecY.dotProduct(vyView)<0)vecY*=-1;
								
								vecX .vis(ptsInt[0],160);
								
								vecA.vis(ptMid-vecX*U(200),3);
								vecB.vis(ptMid-vecX*U(200),3);	
							
								Plane pnRef(ptMid, vecY);
								Point3d ptsChain[0]; ptsChain= ptsLocs;
								ptsChain .append(ptRef);
								ptsChain = Line(ptMid, vecX).orderPoints(pnRef.projectPoints(ptsChain));	
								
							// declare chain			
								DimRequestChain drChain(strParentKey, vecX , vecY, _kDimNone, _kDimNone);
								drChain.setStereotype(sStereotypeWidth);
								drChain.setMinimumOffsetFromDimLine(0);//dDiameter*.5); 
								drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView	
	
								for (int p=0;p<ptsChain.length();p++)	
								{
								// debug display
									if(bDebug>0)	drChain.addNode(ptsChain[p],"<>"+"c5Delta" ,"c5");
								// first point	
									else if (p==0)	drChain.addNode(ptsChain[p],"<>" ," ");
								// remaining points	
									else			drChain.addNode(ptsChain[p],"<>" ,"<>");		
								}// next p
								drChain.vis(211);
								addDimRequest(drChain); // append to shop draw engine collector	

								for (int p=0;p<ptsDim.length();p++) ptsDim[p].vis(2);
														
							}// next c cut
						}
					}// END if (dXActual<dXNominal)
				}
			}// END for staggered or rotated patterns test if pattern is closed to end or start and parallel to any cut		

		// attach y dimensions
			if (sStereotypeWidth!="---" || bWidthGrouping)
			{
			// assign grouped stereotype if applicable
				String sThisStereotype=sStereotypeWidth;
				String sDimlineDescription;		
				int nPatternGroupIndex = nPatternGroupIndices[i];
				if (bWidthGrouping)
				{
				// find diameter in rules
					for (int r=0;r<mapRules.length();r++)
					{
						Map mapRule = mapRules.getMap(r);
						Map mapDiameters = mapRule.getMap("Diameter[]");
						if (mapDiameters.length()==1 && dDiameter==mapDiameters.getDouble("Diameter"))
						{
							sThisStereotype=mapRule.getString("Stereotype");
							sDimlineDescription = "ø "+dDiameter;
							break;// break r
						}
						else
						{
							double dDiameters[] = {mapDiameters.getDouble(0),mapDiameters.getDouble(1)};
							if (dDiameters[0]>dDiameters[1])dDiameters.swap(0,1);
							if(dDiameter>=dDiameters[0] && dDiameter<=dDiameters[1])
							{
								sThisStereotype=mapRule.getString("Stereotype");
								sDimlineDescription = "ø "+dDiameter;
								break;// break r
							}
						}
					}
					
					
				}				
				else if (nPatternGroupIndex==1)sThisStereotype=sStereotypeWidth1;
				else if (nPatternGroupIndex==2)sThisStereotype=sStereotypeWidth2;
				else if (nPatternGroupIndex==3)sThisStereotype=sStereotypeWidth3;
				if(bDebug)reportMessage("\n"+ scriptName() + " diameter " + dDiameter + " uses width stereotype " + sThisStereotype);
			
				int bThisDebug=true;// a flag if this method should show debug info
				String sDebugAppendix = sThisStereotype.left(2)+".."+sThisStereotype.right(2);

				ptsDim=ptsLocs;
				vxDimline = vecYTest;
			// allign with view
				if (vxDimline.isParallelTo(vxView))vxDimline=vxView;
				vyDimline = vxDimline.crossProduct(-vzView);
				if (vyDimline.isParallelTo(vyView))vyDimline=vyView;
		
			// test if pattern is closed to the contour, if true add pointRequest else create local chain Request
				int bRequestPoint=bWidthGrouping;
				Point3d ptsY[] = Line(ptMid,vyDimline).orderPoints(ptsDim);
				double dY = abs(vyDimline.dotProduct(ptsY[0]-ptsY[ptsY.length()-1]));
				Point3d ptsInt[] = plCutEnvelope.intersectPoints(Plane(ptMid,vxDimline));
				if (ptsInt.length()>0)// && 
				{
					vyDimline.vis(ptsInt[0],3);
					PLine (ptsInt[0], ptsInt[1],_PtW).vis(1);
					double d0 = abs(vyDimline.dotProduct(ptMid-ptsInt[0]));
					double d1 = abs(vyDimline.dotProduct(ptMid-ptsInt[ptsInt.length()-1]));
					Point3d ptInt = ptsInt[0];
					if (d1<d0)
					{
						ptInt = ptsInt[ptsInt.length()-1];
						vyDimline*=-1;	
					}
					if (abs(vyDimline.dotProduct(ptInt-ptMid))<dY)
					{
						bRequestPoint=true;
						ptMid.vis(53);
						PLine (ptMid,ptInt ).vis(3);
					}
					else
						PLine (ptMid,ptInt).vis(1);
				}
		
				if (bThisDebug)
				{
					//vecYTest.vis(ptMid, 1);vecA.vis(ptMid, 1);vecB.vis(ptMid, 3);										
					vxDimline .vis(ptMid, 1);
					vyDimline .vis(ptMid, 3);
				}						
			
				if (ptsY.length()>0)
				{
				// init with lower dimline
					int bUpper;
					
					Point3d ptChainRef = ptsY[0];
					Plane pnChain(ptChainRef, vyDimline);
					Point3d ptsChain[0];
					ptsChain.append(ptChainRef);
					ptChainRef.vis(4);
					
				// get edge reference
				// this attempt adds a reference point on the edge of the genbeam 	-> depreciated for beams since version 1.6
				// the point on the cutted envelope contour which the closest to the hull of all dimpoints will be taken
					if (!gbDef.bIsKindOf(Beam()) && (vxDimline.isParallelTo(vxView) || vxDimline.isParallelTo(vyView)))
					{
						Point3d ptsInt[] = plCutEnvelope.intersectPoints(Line(ptChainRef,vxDimline));
						PLine plHull=plHulls[i];//plHull.createConvexHull(pn, ptsDim);
						Point3d ptEdgeRef= ptChainRef;
						if (ptsInt.length()>0)
						{
							Point3d pt = ptsInt[0];
							double dMax = U(20000);
							for (int p=0;p<ptsInt.length();p++)
							{
								double d = Vector3d(plHull.closestPointTo(ptsInt[p])-ptsInt[p]).length();
								if (d<dMax)
								{
									dMax = d;
									pt = ptsInt[p];
								}
							}	
							ptEdgeRef =pt.projectPoint(pnChain,0);
							ptsChain.append(ptEdgeRef);	
						}
					}// END IF (!gbDef.bIsKindOf(Beam()))

				// collect extremes from shadow segment if y-aligned and 
					if (vxDimline.isParallelTo(vyView))
					{
						Point3d ptsExtr[0];
						ptsExtr.append(segShadow.ptStart())	;
						ptsExtr.append(segShadow.ptEnd())	;
						ptsExtr = Line(ptMid,vxDimline).orderPoints(ptsExtr);					
						if (ptsExtr.length()>1) 
						{
						// append extremes	if it applies to a dimrequestPoint
							if (nReferenceMode==0 && bRequestPoint)
								ptsChain.append(ptsExtr);
						// ...append closest to the nodes		
							else
							{
								double d0 =abs(vxDimline.dotProduct(ptMid-ptsExtr[0]));
								double d1 =abs(vxDimline.dotProduct(ptMid-ptsExtr[1]));
								if (d0>d1)ptsChain.append(ptsExtr[1]);
								else ptsChain.append(ptsExtr[0]);
							}
						}	
						
					}

				// collect nodes
					for (int p=0;p<ptsDim .length();p++)
						if (Vector3d(ptChainRef -ptsDim [p]).length()>dEps)
							ptsChain.append(ptsDim [p].projectPoint(pnChain,0) );	
					ptsChain = Line(ptMid, vxDimline).orderPoints(Line(ptMid, vxDimline).projectPoints(ptsChain));	
					
					if(!bRequestPoint)
					{				
					// declare chain			
						DimRequestChain drChain(strParentKey, vxDimline , vyDimline, _kDimNone, _kDimNone);
						drChain.setStereotype(sStereotypeWidth);
						drChain.setMinimumOffsetFromDimLine(0);//dDiameter*.5); 
						drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView	
	
						for (int p=0;p<ptsChain.length();p++)	
						{
						// debug display
							if(bDebug>0)	drChain.addNode(ptsChain[p],"<>"+"#2"+sDebugAppendix  ,"#2");
						// first point	
							else if (p==0)	drChain.addNode(ptsChain[p],"<>" ," ");
						// remaining points	
							else			drChain.addNode(ptsChain[p],"<>" ,"<>");		
						}// next p
						if (bThisDebug)drChain.vis(4);
						addDimRequest(drChain); // append to shop draw engine collector	
					}
					else
					{
						for (int p = 0; p < ptsChain .length();p++)
						{
							Point3d pt = ptsChain [p];
							Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
							ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
							if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
							
							DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//					
							dr.setStereotype(sThisStereotype);//
							dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
							
							if(bDebug>0)	dr.setNodeTextCumm("<>"+" #3"+sDebugAppendix);
							else if(sDimlineDescription.length()>0)
							{
								if (p==0 && sDimlineDescription.length()>0)	dr.setNodeTextCumm(sDimlineDescription);	
								else			dr.setNodeTextCumm(" ");						
							}
							else
							{					
								if (p==0 && sDimlineDescription.length()>0)	dr.setIsChainDimReferencePoint(true);	
								else			dr.setNodeTextCumm("<>");
							}	
							dr.vis(170); // visualize for debugging 
							addDimRequest(dr); // append to shop draw engine collector
						}			
					}		
				}
			}// END attach y dimensions

		// DIM 4____________________________________________________________________________________________________________________________________
		// display hardware if selected
		// sHardwareDisplays[] = { T("|None|"),T("|Model|"),T("|Article #|")};
			if (tents.length()>0 && sStereotypeText!="---")
			{
				int bThisDebug;// a flag if this method should show debug info	
				vxDimline = vxView;
				vyDimline = vyView;				
				
			// declare lines to be displayed
				String sLines[0];
				int nQuantities[0];
				Point3d ptOrg;
				
			// show drill diameter as text if selected
				if (nRadialMode==2)
				{
					String sTxt;
					sTxt.formatUnit(dDiameter/U(1,"mm"), 2,nDecimals);
					sTxt = "ø" +sTxt;
					
				// add depth for sinkholes
					if (!bThrough)
					{
						String s;
						s.formatUnit(dDepth/U(1,"mm"), 2,nDecimals);
//						sTxt += "x" +s;
					}	

					sLines.append(sTxt);
					nQuantities.append(ptsLocs.length());					 	
				}
				
			// collect lines to be displayed				
				for (int t=0;t<tents.length();t++)
				{
					ptOrg = tents[t].ptOrg();
					HardWrComp comps[0];
					if (nHardwareDisplay>0) 
						comps= tents[t].hardWrComps();				
					for (int c=0;c<comps.length();c++)
					{
						HardWrComp comp = comps[c];
						String sLine = comp.model();
						if (nHardwareDisplay==2 || nHardwareDisplay==4)sLine = comp.articleNumber();
						else if (nHardwareDisplay==3)sLine = comp.description();
						
						if (sLine.length() < 1)continue;
						
						int nQty = comp.quantity(); 
						int n = sLines.find(sLine);
					// append a new line	
						if (n<0)
						{
							sLines.append(sLine);
							nQuantities.append(nQty);
						}
					// summarize an existing line
						else
							nQuantities[n]+=nQty;
						if (nHardwareDisplay>3) break;	
					}		
				}
				
			// add text request
				if (sLines.length()>0)
				{
					String sTxt = sLines[0];
					if (nQuantities[0]>1)
						sTxt = nQuantities[0] + "x "+sTxt; 
					DimRequestText drTxt(strParentKey, sTxt, ptMid, vxDimline,- vyDimline); 
					//if (bThisDebug) 		reportMessage("\nview " + v + " pattern " + i + " shows " + sTxt + " (" + sLines.length() + " Lines) with view Z " + vzView+" quats:  " + nQuantities);				
				
				// add other lines
					for (int t=1;t<sLines.length();t++)
					{
						sTxt = sLines[t];
						if (nQuantities[t]>1)
							sTxt = nQuantities[t] + "x "+sTxt; 
						drTxt.addLine(sTxt);
					}						

					drTxt.setStereotype(sStereotypeText);
					drTxt.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView	
					//drTxt.setShowLeaderLine(true);	
					if (bThisDebug) drTxt.vis(6);						
					addDimRequest(drTxt); 	
				}	
			}	
		}// next i pattern_____________________________________________________________________________________________________________________________________________________
		//_____________________________________________________________________________________________________________________________________________________________________

		
	// collect drills which are in no pattern
		for (int d=0; d<drillsView.length(); d++)
		{	
			if (bIsInPatterns[d])continue;
			//if (!(d==70 || d==71))continue;
			vxDimline = vxView;
			vyDimline = vyView;
			
		// the drill location and diameter
			AnalysedDrill drill = drillsView[d];
			Point3d ptLoc = drill.ptStart();	
			double dDiameter = drill.dDiameter();

		
		// collect exclusive dimPerp directions
			Vector3d vecDimPerps[0];

		// test if this drill is tsl based and has a flöag to suppress the description text
			ToolEnt tent =drill.toolEnt();
			int bSuppressText;
			if (tent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)tent;
				Map map = tsl.bIsValid()?tsl.map():Map();
				if (map.getInt("SuppressDescription"))
					bSuppressText = true;	
					
			// version 2.8: support dimline filtering: if the vecDimPerps are set the dim requests must at least align perp to one of it		
				Map mapPerps =map.getMap("DimPerp[]");
				for (int m=0;m<mapPerps.length();m++) 
				{
					if (mapPerps.hasVector3d(m)) 
					{
						Vector3d vec = mapPerps.getVector3d(m);
						if (!vec.bIsZeroLength())
							vecDimPerps.append(vec); 
					}
					continue;	
				}					
			}


		// assign grouped stereotype if applicable
			String sThisStereotype=sStereotypeLinear;
			String sDimlineDescription;
			if (bLengthGrouping)
			{
			// find diameter in rules
				for (int r=0;r<mapRules.length();r++)
				{
					Map mapRule = mapRules.getMap(r);
					Map mapDiameters = mapRule.getMap("Diameter[]");
					if (mapDiameters.length()==1 && dDiameter==mapDiameters.getDouble("Diameter"))
					{
						sThisStereotype=mapRule.getString("Stereotype");
						sDimlineDescription = "ø "+dDiameter;
						break;// break r
					}
					else
					{
						double dDiameters[] = {mapDiameters.getDouble(0),mapDiameters.getDouble(1)};
						if (dDiameters[0]>dDiameters[1])dDiameters.swap(0,1);
						if(dDiameter>=dDiameters[0] && dDiameter<=dDiameters[1])
						{
							sThisStereotype=mapRule.getString("Stereotype");
							sDimlineDescription = "ø "+dDiameter;
							break;// break r
						}
					}
				}		
			}




		// in debug draw the index of the drill
			if (bDebug>0)
			{
				Display dpX(3);
				dpX.textHeight(U(20));
				dpX.draw(d,ptLoc,_XW,_YW,0,0,_kDeviceX);	
			}		

		// declare lines to be displayed
			String sLines[0];
			int nQuantities[0];

		// show drill diameter as text if selected
			if (nRadialMode==2)
			{
				String sTxt;
				sTxt.formatUnit(dDiameter/U(1,"mm"), 2,nDecimals);
				sTxt = "ø" +sTxt;
				
			// add depth for sinkholes
				if (!drill.bThrough())
				{
					String s;
					s.formatUnit(drill.dDepth()/U(1,"mm"), 2,nDecimals);
					sTxt += "x" +s;
				}	
				
				sLines.append(sTxt);
				nQuantities.append(1);					 	
			}
			
		// the toolEnt of this drill, get potential hardware from it
	
			HardWrComp comps[0];
			if (nHardwareDisplay>0) 
				comps= tent.hardWrComps();				
			for (int c=0;c<comps.length();c++)
			{
				HardWrComp comp = comps[c];
				String sLine = comp.model();
				if (nHardwareDisplay==2 || nHardwareDisplay == 4)sLine = comp.articleNumber();
				else if (nHardwareDisplay==3)sLine = comp.description();
				int nQty = comp.quantity(); 
				int n = sLines.find(sLine);
			// append a new line	
				if (n<0)
				{
					sLines.append(sLine);
					nQuantities.append(nQty);
				}
			// summarize an existing line
				else
					nQuantities[n]+=nQty;	
				if (nHardwareDisplay == 4)break;
			}			


		// diameter/hardware
		// add request
			if (sLines.length()>0 && sStereotypeText!="---" && !bSuppressText)
			{
				String sTxt;
				int nQty = nQuantities[0];
				sTxt = sLines[0];
				if (nQty>1)
					sTxt =  nQuantities[0] + "x " + sLines[0];
				DimRequestText drTxt(strParentKey, sTxt, ptLoc, vxDimline, -vyDimline); 
				//if (0) 	reportMessage("\nview " + v +  " single shows " + sTxt + " (" + sLines.length() + " Lines) with view Z " + vzView);				
			
			// add other lines
				for (int t=1;t<sLines.length();t++)
				{
					
					sTxt = sLines[t];
					if (nQuantities[t]>1)
						sTxt = nQuantities[t] + "x " + sTxt;
					drTxt.addLine(sTxt);
				}						

				drTxt.setStereotype(sStereotypeText);
				drTxt.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView	
				//drTxt.setShowLeaderLine(true);	
				//if (bThisDebug) drTxt.vis(6);						
				addDimRequest(drTxt); 
				
			}	

		// snap to outline contour
			Point3d ptsDimX[0];
			ptsDimX.append(ptLoc);
			ptsDimX.append(ptsRefX[0]);
			if (bLengthGrouping)ptsDimX.append(ptsRefX[ptsRefX.length()-1]);
			ptsDimX = Line(ptCen,vxDimline).orderPoints(ptsDimX);
			
		// reset point list if exclusive perp directions are set and match the perp Direction
			int bAddDimension = true;
			if (vecDimPerps.length()>0)
			{
				bAddDimension = false;
				for (int p = 0; p < vecDimPerps.length();p++)
					if (vecDimPerps[p].isParallelTo(vyDimline))
					{
						bAddDimension = true;
						break;
					}				
			}
			if (!bAddDimension)ptsDimX.setLength(0);

			
			
		// get extremes and append closest
		//	Point3d ptsExtr[] = bd.extremeVertices(vxView);
		//	if (ptsExtr.length()>1) 
		//	{
		//		double d0 =abs(vxView.dotProduct(ptLoc-ptsExtr[0]));
		//		double d1 =abs(vxView.dotProduct(ptLoc-ptsExtr[1])) ;
		//		if (d0>d1)ptsDimX.append(ptsExtr[1]);
		//		else ptsDimX.append(ptsExtr[0]);
		//	}
			if(bDebug)reportMessage("\n"+ scriptName() + " x2: length point request with stereotype " + sThisStereotype + "( " + ptsDimX.length() +")");
			for (int p = 0; p < ptsDimX.length();p++)
			{
				Point3d pt = ptsDimX[p];
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
				ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
				
				DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//					
				dr.setStereotype(sThisStereotype);//
				
				if (bDebug>0)	dr.setNodeTextCumm("<>"+" x2");
				else if(sDimlineDescription.length()>0)
				{
					if (p==0 && sDimlineDescription.length()>0)	dr.setNodeTextCumm(sDimlineDescription);	
					else			dr.setNodeTextCumm(" ");						
				}
				else
				{					
					if (p==0 && sDimlineDescription.length()>0)	dr.setIsChainDimReferencePoint(true);	
					else			dr.setNodeTextCumm("<>");
				}
				dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
				dr.vis(211); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector
			}

		// diameter/radius
			Vector3d vxRad = vxDimline+vyDimline;	vxRad.normalize();
			// radius
			if (nRadialMode==1)
			{
				DimRequestRadial drRad(strParentKey,drill.ptStart(),ptLoc+vxRad*dDiameter/2 );
				drRad.addAllowedView(vzView, true);
				addDimRequest(drRad);
			}
			
			
		// Y- dimension 
			// collect closest points on envelope and validate
			Point3d ptsIntCutEnvelope[] =  plCutEnvelope.intersectPoints(Plane(ptLoc,vxView));
			Point3d ptRefY = ptLoc+vyView*(.5*dYGenBeam-vyView.dotProduct(ptLoc-ptCen));
			if (ptsIntCutEnvelope.length()>1)
			{
				Point3d pt;
			// find closest distance from location to envelope	
				double d1Envelope = abs(vyView.dotProduct(ptsIntCutEnvelope[0]-ptLoc));
				double d2Envelope = abs(vyView.dotProduct(ptsIntCutEnvelope[1]-ptLoc));

			// evaluate if found intersetion on envelope is on boundings of the genbeam
				double d1EnvelopeCen = abs(vyView.dotProduct(ptsIntCutEnvelope[0]-ptCen));
				double d2EnvelopeCen = abs(vyView.dotProduct(ptsIntCutEnvelope[1]-ptCen));
				
				if (d1Envelope<d2Envelope && abs(d1EnvelopeCen-(dYGenBeam/2))<dEps) 
					ptRefY  = ptsIntCutEnvelope[0];
				else if (d1Envelope>d2Envelope && abs(d2EnvelopeCen-(dYGenBeam/2))<dEps)	
					ptRefY  = ptsIntCutEnvelope[1];
			}
		
		//local y-chain
			if (sStereotypeWidth!="---" || bWidthGrouping)
			{
			// assign grouped stereotype if applicable
				String sThisStereotype=sStereotypeWidth;
				String sDimlineDescription;
				if (bWidthGrouping)
				{
				// find diameter in rules
					for (int r=0;r<mapRules.length();r++)
					{
						Map mapRule = mapRules.getMap(r);
						Map mapDiameters = mapRule.getMap("Diameter[]");
						if (mapDiameters.length()==1 && dDiameter==mapDiameters.getDouble("Diameter"))
						{
							sThisStereotype=mapRule.getString("Stereotype");
							sDimlineDescription = "ø "+dDiameter;
							break;// break r
						}
						else
						{
							double dDiameters[] = {mapDiameters.getDouble(0),mapDiameters.getDouble(1)};
							if (dDiameters[0]>dDiameters[1])dDiameters.swap(0,1);
							if(dDiameter>=dDiameters[0] && dDiameter<=dDiameters[1])
							{
								sThisStereotype=mapRule.getString("Stereotype");
								sDimlineDescription = "ø "+dDiameter;
								break;// break r
							}
						}
					}		
				}
				String sDebugAppendix = sThisStereotype.left(2)+".."+sThisStereotype.right(2);	
				
			// find out wether the dimension will be a chainRequest or pointRequest
				ptsIntCutEnvelope =  plCutEnvelope.intersectPoints(Plane(ptLoc,vyView));
				double dDistX;// init as chain
				if (ptsIntCutEnvelope.length()>1)
				{
				// find closest distance from location to envelope	
					double dDistX0 = abs(vxView.dotProduct(ptsIntCutEnvelope[0]-ptLoc));
					double dDistX1 = abs(vxView.dotProduct(ptsIntCutEnvelope[1]-ptLoc));
					if (dDistX0<dDistX1)dDistX = dDistX0;
					else dDistX = dDistX1;		
					//PLine(_PtW,ptLoc,ptsIntCutEnvelope[0]).vis(53);			
				}

				vxDimline = vyView;
				vyDimline = vxView;	
				
				Point3d ptsDim[0];
				ptsDim.append(ptLoc);
				if (bWidthGrouping)
					ptsDim.append(ptsRefY);					
				else
					ptsDim.append(ptRefY);//	PLine(ptLoc,ptRefY).vis(53);
				ptsDim = Line(ptCen, vxDimline).orderPoints(ptsDim);
				
			// reset point list if exclusive perp directions are set and match the perp Direction
				int bAddDimension = true;
				if (vecDimPerps.length()>0)
				{
					bAddDimension = false;
					for (int p = 0; p < vecDimPerps.length();p++)
						if (vecDimPerps[p].isParallelTo(vyDimline))
						{
							bAddDimension = true;
							break;
						}
				}
				if (!bAddDimension)
					ptsDim.setLength(0);	
				
				if(bDebug)
					reportMessage("\n"+ scriptName() + " addDimension vecDimPerps:" + bAddDimension);
				
				
				
				
				
				if (dMinLocalOffset<dDistX && ptsDim.length()>1)
				{	
					if(bDebug)reportMessage("\n"+ scriptName() + " c3: width chain request with stereotype " + sThisStereotype + "( " + ptsDim.length() +")");
					DimRequestChain drChain(strParentKey, vxDimline , vyDimline , _kDimNone, _kDimNone);
					drChain.setDeltaOnTop(true); // set location of delta dimension, default is on top, TRUE
					drChain.setStereotype(sThisStereotype);
					//drChain.setDimStyle("ETZ2");
					drChain.setMinimumOffsetFromDimLine(0);//dDiameter*.5); 
					drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView		
					for (int p = 0; p < ptsDim.length();p++)
					{							
						if(bDebug>0)	// debug display
							drChain.addNode(ptsDim[p],"<>"+"c3Delta" ,"c3");
						else if (p==0)
							drChain.addNode(ptsDim[p],"<>" ," ");	
						else
							drChain.addNode(ptsDim[p],"<>" ,"<>");						
					}
					drChain.vis(171);
					addDimRequest(drChain); // append to shop draw engine collector	
				}
			// point request if closed to the edge
				else
				{
					if(bDebug)reportMessage("\n"+ scriptName() + " x3: width point request with stereotype " + sThisStereotype + "( " + ptsDim.length() +")");
							
					for (int p = 0; p < ptsDim.length();p++)
					{
						Point3d pt = ptsDim[p];
						Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
						ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];	//pt.vis(v);
						
						DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);//					
						dr.setStereotype(sThisStereotype );//
						
						if (bDebug>0)	dr.setNodeTextCumm("<>"+sDebugAppendix + " x3");
						else if(sDimlineDescription.length()>0)
						{
							if (p==0 && sDimlineDescription.length()>0)	dr.setNodeTextCumm(sDimlineDescription);	
							else			dr.setNodeTextCumm(" ");						
						}
						else
						{					
							if (p==0 && sDimlineDescription.length()>0)	dr.setIsChainDimReferencePoint(true);	
							else			dr.setNodeTextCumm("<>");
						}		
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						dr.vis(170); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector
					}	
				}
			}					
		}
		
	}// next v view	

	if (bDebug>0)reportMessage("\n" + scriptName() +" Done.");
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
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BJDVI65O?VUA-<QI=W6[R82WS/M
M!)('H`.M6Z`"BBB@`HHHH`***J6.I66II,]C<QW"0RF&1HSD!QC(S[9%`%NB
MBB@`HHHH`****`"BBB@`HHHH`**:S*B%G8*H&22<`4D<B2QK)&=R,,J?44`/
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHKC/''BK^RK8Z?92?Z;*/G8?\LE/]3V_/TK*M6C1@YR-\/AYXBHJ<-V
M0Z]\0X]-U&2SL;9+GR^'D+X&[N!ZXKGKWXIZI#`T@MK.-1T^5B?YURMI:SWM
MU';6T;232-A5'4US6L_:(]3GM+A#&]O(T90]B#@UX4,5B:TF[V7]:'UU/+,'
M32@XIR\_S/H;P1X@?Q+X8@OY]GVC>\<P08`8'C_QTJ?QK4UNZELM`U&[@(6:
M"UED0D9`95)'\J\H^"^K^5J%_H[M\LR">('^\O##\01_WS7J/B;_`)%36/\`
MKQF_]`->[AY<\$SY;,:'L,1**VW7S/GSX7:C>:K\7-/O+^YDN;F03%Y)&R3^
MZ?\`3VKZ8KY&\!^(+7PMXOL]8O(II8(%D#)"`6.Y&48R0.I'>O3;G]H)!,1:
M^'6:+LTMWM8_@%./SKMJP<I:(\BC4C&/O,]LHKA_!'Q.TKQI,UFD,EEJ"KO^
MSR,&#@==K<9QZ8!K5\7>-=)\&6"7&HNS2RY$-O$,O)CK]`.Y-8\KO8Z>>-N:
M^AT=%>%S_M!7!E/V?P]$L>>/,N23^BBK^D?'N&YNXH-0T*2(2,%$EO.'Y)Q]
MT@?SJO93[$>WAW+'QVUS4M,TS2K&RNY((+XS"X$?!<+LP,]<?,<CO6C\"_\`
MD0)?^OZ3_P!!2N>_:$^[X=^MS_[2K"\#?%&Q\%>#6T_[!->7SW3R[`P1%4A0
M,MR<\'H*M1;II(R<U&LVSZ*HKQ?3_P!H&VDN%34=!DAA/62"X$A'_`2H_G7K
M>EZK9:UIL.H:?<+/:S+E'7^1]".XK*4)1W-XU(RV9=HK.U'6+73<+(2\I&1&
MO7\?2LH>)[F3F'3RR^NXG^E26=-161I6M-J%R\$EL865-V=V>X'3'O46HZ])
M:7SVD-F973&3N]1GH![T`;E%<RWB._C&Z73BJ>I##]:U-,UFWU/**#'*HR48
M_P`O6@#2HJM>WUO80>;.^`>@'5OI6&WBS+$16+,H]7P?Y&@"7Q8Q%A"`3@R<
MC/7BM72_^039_P#7%?Y5RVKZU'J=K'&(6C='W$$Y'2NITO\`Y!5I_P!<5_E0
M!;HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@#"\6>(X?#&A/?2??=Q%"""07()&?;`)_"O![SQ#'<7,EQ*\DTTC%F;'
M4U[#\4['[9X#NV5=SV\D<R@#_:"G]&->$V]AC#3?@M>/F*3FN=Z=CZO(H05%
MS2UO9GO?@/P_%IVC0:C+'_IMW$'.[K&AY"C\,$__`%JX'XO>'S!K]OJEL@VW
MJ;9`#_&F!G\05_(UD#QSXCTN%?(U25L855EPXQZ?,#2ZUXTN_%UK9K>6T44M
MH7R\1.'W;>QZ8V^O>AUZ7U;E@K6'1P6*AC?;3DFG>_IT_0R?"4]YI/BS3;N*
M%V*SJK*@R65OE8`=S@FOH3Q-QX4UC_KQF_\`0#7)?#SPA]BB36K^/%S(O^CQ
ML/\`5J?XC[D?D/K76^)O^14UC_KQF_\`0#7;@8S4+SZGDYUB*=6M:'V5:_\`
M78^7/`6@6WB;QG8:3>/(EO,7:0QG#$*A;&>V<8KZ)?X7^#6TUK(:)`JE=HE4
MGS1[[R<YKPSX._\`)3M+_P!V;_T4]?45>E6DU+0^?P\8N-VCY(\(22Z5\1M(
M$+G='J,<)/JI?8WY@FNK^._G?\)U;;\^7]@3R_3[[Y_6N2T3_DI&G?\`87C_
M`/1PKZ1\8^#-$\90P6NI,8KJ,,UO+$X$BCC/!ZKTR,?E5SDHR39G3BY0:1Y_
MX3UKX46?AJPCO8+`7HA47/VRQ:5_,Q\WS%3QG.,'I6]::5\+/%MTD6F1Z=]K
M1MZ+;9MWR.<A>-WY&L(_L^VF?E\0S`=@;4'_`-FKRGQ-HL_@OQ=<:=#>^9-9
MNCQW$7R'D!E/7@C([U*49/W64Y2@O>BK'J'[0GW?#OUN?_:5-^$/@7P[KOAJ
M35=4T\7=R+IXE\QVVA0%/W0<=SUJG\:[Q]0T#P;>R#:]Q;RS,,="RPG^M=?\
M"_\`D0)/^OZ3_P!!2AMJD-).L[F#\6_AYHFF>&3K>CV2V<UO*BS+$3L=&.WI
MV()'(]Z;\`=3D\G6M-=R88_+N(U_NDY#?GA?RK?^-VM6]EX).EF5?M5_*@6+
M/S;%;<6QZ94#\:YGX`V+O)KMV01'LBA4^I.XG\N/SI*[I:C:2K+E/0='MQJV
ML2W%R-RC]X5/0G/`^G^%=B`%4```#H!7(^&I!:ZI-;2_*S*5`/\`>!Z?SKKZ
MP.H2JMSJ%G9']_,B,W..I/X#FK1.%)]!7%Z1;+K&J327;,W&\@'&>?Y4`=!_
MPD6EG@W!Q[QM_A6#8M#_`,)2K6I_<L[;<<#!!KH?[!TS;C[(N/\`>;_&N?M8
M([;Q8L,0VQI(0HSGM3`EU!?[2\4I:N3Y:$+@>@&X_P!:ZJ**."(1Q(J(.BJ,
M5RLS"S\8B20@*SC!/3#+BNMI`<YXLC06L$@1=YDP6QSC'K6QI?\`R"K3_KBO
M\JRO%G_'C!_UT_H:U=+_`.05:?\`7%?Y4`6Z***`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`0@,""`01@@UQNO?#C2M4#
M36(%A<GG]VO[MC[KV_"NSHK.I2A45IJYM1Q%6A+FINS/`=5^&WBL7'E0:<L\
M:=)(YT"M]-Q!_2NA\!_#>^MKXW7B"U$,4+!HX"ZOYC=B<$C`].]>NT5A'!4H
MV/0J9SB:D'#17ZK?\PK/UVWEN_#VI6UNF^::TECC7(&YBA`'/O6A176>2SP/
MX:_#WQ3H7CRPU'4]):"TB$H>0S1MC,;`<!B>I%>^4454Y.3NR(04%9'SEI7P
MT\86WC>QU"71F6UCU*.9I//BX02`DXW9Z5Z'\6/!.M^+/[*N-%:'S+'S=RO+
ML8[MF-IQC^$]2*]*HJG4;:9*HQ47'N?-R^&?BY9KY,;ZTJ#@+'J65'TP^*M>
M'_@OXBU74EN/$++9VQ??-NF$DTG<XP2,GU)_`U]#T4_;2Z$_5X]3S3XI^`=3
M\6VNCQZ-]E1;`2J8Y7*<,$VA>".-IZX[5Y>GPN^(FF.?L5G*O^U;7T:Y_P#'
MP:^FZ*4:KBK#E1C)W/F^Q^#?C/6+P2:LT=H"?GFN;@2OCV"DY/L2*]W\,>&[
M'PIH4.E6`/EI\SR-]Z1SU8^Y_D`*V:*4JCEHRH4HPU1A:MH!NI_M5HXCFZD'
M@$COGL:JJ_B6$;-GF`="=I_6NGHJ#0R-*_MAKEVU#`AV?*OR]<CT_&LZ?0KZ
MRO&N-+<8)X7(!'MSP17444`<R(/$ES\DDHA7UW*/_0>:2UT&YL=8MI0?-A'+
MOD#!P>U=/10!DZSHPU)%>-@EP@PI/0CT-9T1\1VB"(1"55X4MM;CZY_G73T4
G`<G<6.NZIM6Y5%13D`E0!^7-=+9PM;6,$#D%HXPI(Z<"IZ*`/__9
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
        <int nm="BreakPoint" vl="521" />
      </lst>
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO" />
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20680 key to accept/reject dimension requests consolidated" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="11/20/2023 10:19:48 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End