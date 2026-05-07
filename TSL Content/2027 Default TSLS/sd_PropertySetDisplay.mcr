#Version 8
#BeginDescription
This TSL extracts the value of a property and displays it in a customizable format

HSB-5609
Formatting codes, preceded by a percent (%) sign, are replaced by the corresponding time component. Other characters in the formatting string are copied unchanged to the returned string
"%B %d, %Y" will give "January 1, 2019"
"%x" will give the same, if my local date settings are set like that
"%H:%M" will give me 24:11 as time format
"%H:%M, %B %d, %Y" will give "24:11, Januari 1, 2019"

%a     Abbreviated weekday name 
%A     Full weekday name 
%b     Abbreviated month name 
%B     Full month name 
%c     Date and time representation appropriate for locale 
%d     Day of month as decimal number (01 – 31) 
%H    Hour in 24-hour format (00 – 23) 
%I      Hour in 12-hour format (01 – 12) 
%j      Day of year as decimal number (001 – 366) 
%m    Month as decimal number (01 – 12) 
%M    Minute as decimal number (00 – 59) 
%p     Current locale's A.M./P.M. indicator for 12-hour clock 
%S     Second as decimal number (00 – 59) 
%U     Week of year as decimal number, with Sunday as first day of week (00 – 53) 
%w     Weekday as decimal number (0 – 6; Sunday is 0) 
%W    Week of year as decimal number, with Monday as first day of week (00 – 53) 
%x      Date representation for current locale 
%X     Time representation for current locale 
%y      Year without century, as decimal number (00 – 99) 
%Y      Year with century, as decimal number 
%z, %Z Either the time-zone name or time zone abbreviation, depending on registry settings; no characters if time zone is unknown 



language independent storage of display mode to overcome translation changes between block and modelspace 

custom collection of nested mapX data supported

SipComponent data can be queried:
Component[<ZeroBasedIndex>].Name, 
Component[<ZeroBasedIndex>].Material,
Component[<ZeroBasedIndex>].Thickness,
i.e. Component[0].Name returns the name of the first component

new property to specify the display inside the multipage or in model, IO call added
new property to specify the delimiter for a bilingual setup
supports new line specified by '\n'
vertical location dependency to another instance supported 

hidden if property could not be found, supports multiple languages






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL extracts the a propertyset value and displays it
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to a multipage viewport.
/// To simplify the selection of parameters you will be prompted to select the entity type and the name of the
/// property set. This can be selected from a list, but after that the property name of the selected property set
/// must be known and entered as string.
/// When the instance is inserted one can use even property sets of non listed entity types. Therefor you need to enter
/// the name of the propertyset and the desired property.
/// </insert>

/// <remark Lang=en>
/// NOTE TSL AUTHORS
/// If the projectSpecial contains the scriptName one can debug the script in model space against an entity !
/// </remark>


/// History
///<version  value="3.8" date="12sep19" author="thorsten.huck@hsbcad.com"> HSB-5609 Formatting codes, preceded by a percent (%) sign, are replaced by the corresponding time component. Other characters in the formatting string are copied unchanged to the returned string</version>
///<version  value="3.7" date="06aug19" author="thorsten.huck@hsbcad.com"> language independent storage of display mode to overcome translation changes between block and modelspace </version>
///<version  value="3.6" date="16may19" author="thorsten.huck@hsbcad.com"> bugfix custom collection of nested mapX data. take II </version>
///<version  value="3.5" date="15may19" author="thorsten.huck@hsbcad.com"> bugfix custom collection of nested mapX data </version>
///<version  value="3.4" date="15may19" author="thorsten.huck@hsbcad.com"> custom collection of nested mapX data supported </version>
///<version  value="3.3" date="17Oct18" au	thor="thorsten.huck@hsbcad.com"> SipComponent data can be queried: Component[<ZeroBasedIndex>].Name, Component[<ZeroBasedIndex>].Material, Component[<ZeroBasedIndex>].Thickness, i.e. Component[0].Name returns the name of the first component </version>
///<version  value="3.2" date="11Nov17" author="thorsten.huck@hsbcad.com"> new property to specify the display inside the multipage or in model, IO call added </version>
///<version  value="3.1" date="06Nov17" author="thorsten.huck@hsbcad.com"> new property to specify the delimiter for a bilingual setup, supports new line specified by '\n', vertical location dependency to another instance supported </version>
///<version  value="3.0" date="13Sep17" author="thorsten.huck@hsbcad.com"> hidden if property could not be found, supports multiple languages </version>
///<version  value="2.9" date="09Aug17" author="thorsten.huck@hsbcad.com"> supports rotation </version>
///<version  value="2.8" date="27apr17" author="thorsten.huck@hsbcad.com"> supports 'Information' of genbeams, date formating set to locale short </version>
///<version  value="2.7" date="24apr17" author="thorsten.huck@hsbcad.com"> supports weight calculation and quantity </version>
///<version  value="2.6" date="18apr16" author="thorsten.huck@hsbcad.com"> property unit types renamed to conversion and extended with an option to convert integer values into readable strings </version>
///<version  value="2.5" date="15apr16" author="thorsten.huck@hsbcad.com"> supports up to 10 submaps in mapX, supports parent freight relation </version>
///<version  value="2.4" date="18mar16" author="thorsten.huck@hsbcad.com"> bugfix and 'date' property fixed, warnings deactivated during setup </version>
///<version  value="2.3" date="26feb16" author="thorsten.huck@hsbcad.com"> bugfix and 'curved style' for beams added </version>
///<version  value="2.2" date="15jan16" author="thorsten.huck@hsbcad.com"> summary and custom drawing properties corrected, context menu layout adjusted </version>
///<version  value="2.1" date="28oct15" author="thorsten.huck@hsbcad.com"> Autoproperties can be defined language independent </version>
///<version  value="2.0" date="27oct15" author="thorsten.huck@hsbcad.com"> ProjectInfo, summary and custom properties are available now. One can quickly select one of these properties during setup by using the context menu entries </version>
///<version  value="1.8" date="10sep15" author="thorsten.huck@hsbcad.com"> Properties of all attached property sets, automatic properties, tsl based properties and any property specified in mapX content are interpreted </version>
///<version  value="1.7" date="12jun15" author="thorsten.huck@hsbcad.com"> auto properties supported, predefined 'properties' HouseGroup, FloorGroop and ElementGroup supported (only first entry is taken if assigned to multiple groups) </version>
///<version  value="1.6" date="19feb15" author="thorsten.huck@hsbcad.com"> properties categorized, new properties to scale source value and to display metric or imperial measurement </version>
///<version  value="1.5" date="11apr14" author="thorsten.huck@hsbcad.com"> automatic detection of entity type, the first appearance of the property in one of the (potentially multiple) property sets is taken</version>
///<version  value="1.4" date="08feb12" author="thorsten.huck@hsbcad.com">new property 'decimals' to set the decimals of real numbers</version>
///<version  value="1.3" date="07oct11" author="thorsten.huck@hsbcad.com"></version>
///<version  value="1.2" date="11aug11" author="thorsten.huck@hsbcad.com">insert mechanism simplified</version>
///<version  value="1.1" date="08jul11" author="thorsten.huck@hsbcad.com">initial</version>

// constants //region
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
	//endregion


	String sArContent[] = {""};
	String sCategoryAlignment = T("|Alignment|");
	String sCategoryDisplay = T("|Display|");
	String sCategoryFormat = T("|Format|");
		
	String sArHAlign[] = {T("|Left|"),T("|Center|"),T("|Right|")};
	String sArVAlign[] = {T("|Bottom|"),T("|Center|"),T("|Top|")};	

	int nArDeciamls[] = {0,1,2,3,4,5};

// general	
	PropString sPropertyName(4,"",T("|Property|"));	
	sPropertyName.setDescription(T("|Specifies the property to be displayed.|") + 
		TN("|Properties of all attached property sets, automatic properties, tsl based properties and any property specified in mapX content are interpreted.|") + " " + 
		TN("|See context  menu for predefined group and project properties|") + 
		TN("|Tsl properties can be specified as translatable strings, mapX content needs to be a flat structure separated by a dot, i.e. SpecialData.Length will query a map named 'SpecialData' and collect the value 'Length'|"));
	sPropertyName.setCategory(category);		
	
	PropString sPrefix(1,"",T("|Prefix|"));
	sPrefix.setCategory(category);	
	PropString sSuffix(5,"",T("|Suffix|"));	
	sSuffix.setCategory(category);	
	
// alignment
	PropString sHAlign(2,sArHAlign,T("|Horizontal|"),1);
	sHAlign.setCategory(sCategoryAlignment);
	
	PropString sVAlign(3,sArVAlign,T("|Vertical|"),1);
	sVAlign.setCategory(sCategoryAlignment);


// display
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	sDimStyle.setCategory(sCategoryDisplay );
	
	PropDouble dTxtH(0,U(20),T("|Text Height|"));
	dTxtH.setCategory(sCategoryDisplay );	
	
	PropInt nColor(0, 0, T("|Color|"));		
	nColor.setCategory(sCategoryDisplay );

	String sDisplayModes[] ={ T("|Multipage|"), T("|Model Title Block|")};
	String sDisplayModeName=T("|Mode|");	
	PropString sDisplayMode(9, sDisplayModes, sDisplayModeName);	
	sDisplayMode.setDescription(T("|Defines the DisplayMode|"));
	sDisplayMode.setCategory(sCategoryDisplay);


// format	
	PropInt nDecimals(1, nArDeciamls, T("|Decimals|"),1);		
	nDecimals.setCategory(sCategoryFormat);

	PropDouble dConversionFactor(1,1,T("|Scale Factor|"), _kNoUnit);
	dConversionFactor.setDescription(T("|Any real number will be divided by the given factor.|"));
	dConversionFactor.setCategory(sCategoryFormat);
	
	String sConversions[] = {T("|Metric|"),T("|Imperial|"), T("|0=No, 1=Yes|")};
	PropString sConversion(6,sConversions,T("|Conversion|"));
	sConversion.setDescription(T("|Specifies wether the LUnits are set to metric (2) or imperial (4)|") + " " + T("|If the source value appears to be an integer one can convert it into a readable string of 'No' or 'Yes'|"));
	sConversion.setCategory(sCategoryFormat);

// language mode
	category= T("|Language|");
	String sLanguageModeName=category;	
	String sLanguageModes[] =
	{
		T("|Current|"),
		T("|Custom|") + " 1",
		T("|Custom|") + " 2",
		T("|Custom|") + " 1+2"
	};
	PropString sLanguageMode(7, sLanguageModes, sLanguageModeName);	
	sLanguageMode.setDescription(T("|Defines the Language Mode|") + " " + T("|You can specify additional or alternative languages by using hsbMultiLanguage.mcr.|"));
	sLanguageMode.setCategory(category);	

	String sLanguageDelimiterName=T("|Bilingual Delimiter|");
	PropString sLanguageDelimiter(8, "", sLanguageDelimiterName);	
	sLanguageDelimiter.setDescription(T("|Defines the delimiter fi multiple languages are used.|") + " " + T("|One can also specify a new  line by using '\n'|"));
	sLanguageDelimiter.setCategory(category);	




// collect custom languages in mapObject
	String sDictionary = "hsbTSL";
	MapObject mo(sDictionary , "Languages");
	String sLanguages[0];
	if (mo.bIsValid())
	{ 
		setDependencyOnDictObject(mo);
		Map m= mo.map();
		for (int i=0;i<m.length();i++) 
		{ 
			String sLanguage = m.getString(i);
			sLanguages.append(sLanguage); 
		}
	}

// virtual special properties , i.e. calculating the weight
	// note arrays should have same length
	String sSpecialProperties[] ={ "Quantity","hsbCenterOfGravity"};	
	String sSpecialPropertyNames[] ={T("|Quantity|"), T("|Calculate Weight|")};	
	
	String sTimeFormats[] = { "%a", "%A", "%b", "%B", "%c", "%d", "%H" , "%I", "%J", "%m", "%M", "%p","%s", "%U", "%w", "%W", "%x", "%X", "%y", "%Y", "%z", "%Z"};

	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		showDialog();

		Entity ents[0];
		PrEntity ssE(T("|Select a Shopdraw View|"), ShopDrawView());
		if (bDebug)ssE.addAllowedClass(Entity());
		if (ssE.go())
			ents = ssE.set();		
		if (ents.length()<1)
		{	
			eraseInstance();
			return;
		}	
		_XE = _XW;
		_YE = _ZW;
		_ZE = _ZE;
		_Entity.append(ents[0]);
		_Pt0 = getPoint();

		return;	
	}


// defining entities
	Entity entDefines[0];	


// mapIO
	if (_bOnMapIO)
	{
		int bDebugIO=_Map.getInt("debug");
		//if (bDebugIO)bDebug = true;
		if (bDebugIO)reportMessage("\n" + scriptName() + " mapIO call...");
		Map mapIn=_Map;
		
	// get defining entity
		Entity entDefine;
		Map mapEntities = mapIn.getMap("Entity[]");
		if (bDebugIO)reportMessage("\n" + scriptName() + " " +mapEntities .length() + " entities");
		for (int e=0;e<mapEntities .length();e++)
		{
			Entity ent = mapEntities.getEntity(e);
			if (ent.bIsValid())
			{ 
				entDefines.append(ent);
			}	
		}
		if (entDefines.length()<1)
			reportMessage("\n" + scriptName() + ": " +T("|no defining entity found.|"));
			

	// set properties
		if (!mapIn.hasMap("Properties"))
			reportMessage("\n" + scriptName() + ": " +T("|Properties could not be set.|"));	
		else
		{
			setPropValuesFromMap(mapIn.getMap("Properties"));	
			
			if (bDebugIO)
				reportMessage("\n" + scriptName() + " IO call against property " + sPropertyName);
		}
	}
// model or shopdraw
	else	
		entDefines = _Entity;


// validate
	if (entDefines.length()<1)
	{
		eraseInstance();
		return;			
	}	
	


// alignment flags
	int nHAlign = sArHAlign.find(sHAlign);
	int nVAlign = sArVAlign.find(sVAlign);
	double dXFlag = nHAlign-1;
	double dYFlag = nVAlign-1;

// ints
	int nContent=sArContent.find(sPropertyName);	
	int nConversion= sConversions.find(sConversion);
	int nLanguageMode = sLanguageModes.find(sLanguageMode);
	int nDisplayMode = sDisplayModes.find(sDisplayMode, 0);
	int bDraw=true;


// default unit is metric length
	int nLUnit = 2;
	int bCInt2NoYes;
	if (nConversion==1)// imperial
		nLUnit =4;
	else if (nConversion==2)
		bCInt2NoYes=true;// convert integer into no/yes string
	//int nEntityType=sArEntityType.find(sEntityType);


// the view		
	ShopDrawView sdv;
	for (int i=0; i<entDefines.length(); i++)
	{
		if (entDefines[i].bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)entDefines[i];
			if (bDebug)reportMessage("\nSDV found");
			break;	
		}
	}
	
	// get view data		
	int bError = 0; // 0 means FALSE = no error
	CoordSys ms2ps, ps2ms;
	if (!bError && !sdv.bIsValid()) bError = 1;
	   
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
	if (!bError && nIndFound<0) 
	{
		if (bDebug)reportMessage("\nno view data found");
		bError = 2; // no viewData found
	}
	
	Entity ents[0];
	if (!bError)
	{
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view
	
	// collect the entities of the view
		ents = vwData.showSetDefineEntities();
		
		bDraw = nDisplayMode < 1;
	}	
	else if (!sdv.bIsValid())
		ents = entDefines;
	
	// the inverse transformation
	ps2ms = ms2ps;
	ps2ms.invert();	


// the display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);

// collect potential parent
	TslInst tslParent;
	if (_Map.hasEntity("ParentTsl"))
	{
		Entity e=_Map.getEntity("ParentTsl");
		tslParent = (TslInst)e;
		if (bDebug)reportMessage("\nParentTsl found");
	}
	
// Trigger AddLocationDependency
	String sTriggerAddLocationDependency = tslParent.bIsValid()?T("|Remove Location Dependency|"):T("|Add Location Dependency|");
	addRecalcTrigger(_kContext, sTriggerAddLocationDependency );

	if (_bOnRecalc && (_kExecuteKey==sTriggerAddLocationDependency || _kExecuteKey==sDoubleClick))
	{
		
	// remove dependency	
		if (tslParent.bIsValid())
		{
			_Map.removeAt("ParentTsl", true);
			tslParent = TslInst();
			setExecutionLoops(2);
			return;
		}
	// set and store
		TslInst t = getTslInst(T("|Select another instance of|") +" "  +scriptName());
		if (t!=_ThisInst)
		{ 
			tslParent = t;
			_Map.setEntity("ParentTsl", t);
		}
		setExecutionLoops(2);
		return;
	}
	
	
// calculate dependent offset if any
	double dDependentOffset;
	if (tslParent.bIsValid())
	{ 
		int nNumLine = tslParent.map().getInt("NumLine");
		double dY = nNumLine * 1.5 * tslParent.propDouble(0);
		int nVAlign2 = sArVAlign.find(tslParent.propString(3));
		if (nVAlign==nVAlign2)
		{ 
			dDependentOffset = dY-_YE.dotProduct(_Pt0 - tslParent.ptOrg());
		}
	}


// prepare group data
	String sGroupPropertyNames[] = {"HOUSEGROUP","FLOORGROUP", "ELEMENTGROUP"};	



// set export flags to retrieve project data
	ModelMapComposeSettings composeSettings;
	ModelMapInterpretSettings interpreteSettings;	
	interpreteSettings.resolveEntitiesByHandle(false);
	Map mapModel; // the model map will be searched if all other properties did not match. This way these properties do not require the creation of a modelmap

	
	
// draw info in layout if in setup mode
	String sTranslatedPropertyName=T(sPropertyName);
	String sContentTxt=sPropertyName;
	int nContentType;//0=string, 1=int, 2= double
	if (ents.length()>0)
		sContentTxt="";	
	
// collect data from the property set	
	int bPropertyFound;
	for (int e=0;e<ents.length();e++)
	{
		Entity entThis=ents[e];
		if (bDebug)reportMessage("Collect data from " + entThis.typeDxfName());
	// test specials
		int nSpecial = sSpecialPropertyNames.find(sPropertyName);	
		if (nSpecial==0)
		{	
			int nSpace =_kAllSpaces;
			String sPosNumKey;
			Entity entsQty[0];
			int n=-1;
			if (entThis.bIsKindOf(Beam()))
			{
				n=0;
				sPosNumKey=((GenBeam)entThis).posnum();
				entsQty = Group().collectEntities(true,Beam() ,nSpace);
			}
			else if (entThis.bIsKindOf(Sheet()))
			{
				n=0;
				sPosNumKey=((GenBeam)entThis).posnum();
				entsQty = Group().collectEntities(true,Sheet() ,nSpace);
			}
			else if (entThis.bIsKindOf(Sip()))
			{
				n=0;
				sPosNumKey=((GenBeam)entThis).posnum();
				entsQty = Group().collectEntities(true,Sip() ,nSpace);
			}
			else if (entThis.bIsKindOf(ElementWall()))
			{
				n=1;
				sPosNumKey=((Element)entThis).number();
				entsQty = Group().collectEntities(true,ElementWall() ,nSpace);
			}
			else if (entThis.bIsKindOf(ElementRoof()))
			{
				n=1;
				sPosNumKey=((Element)entThis).number();
				entsQty = Group().collectEntities(true,ElementRoof() ,nSpace);
			}
			else if (entThis.bIsKindOf(MetalPartCollectionEnt()))
			{
				n=2;
				sPosNumKey=((MetalPartCollectionEnt)entThis).definition();
				entsQty = Group().collectEntities(true,MetalPartCollectionEnt() ,nSpace);
			}
			else if (entThis.bIsKindOf(TslInst()))
			{
				n=3;
				sPosNumKey = ((TslInst)entThis).posnum();
				entsQty = Group().collectEntities(true,TslInst() ,nSpace);
			}
			else if (entThis.bIsKindOf(MassGroup()))
			{
				n=4;
				sPosNumKey = ((MassGroup)entThis).posnum();
				entsQty = Group().collectEntities(true,MassGroup() ,nSpace);
			}
			else if (entThis.bIsKindOf(MasterPanel()))
			{
				n=5;
				sPosNumKey = ((MasterPanel)entThis).number();
				entsQty = Group().collectEntities(true,MasterPanel() ,nSpace);	
			}
			
			//reportMessage("\n" + scriptName() + " searching " +sPosNumKey + " in " +entsQty.length());
			
			
		// remove any entity not having the same posnum or counting key
			int nQty = 1;
			for (int i=entsQty.length()-1; i>=0 ; i--) 
			{ 
				Entity ent=entsQty[i];
				if (ent == entThis){ continue;}

				String sPosNumKey2;
				if (n==0)
					sPosNumKey2 =((GenBeam)ent).posnum();		
				else if (n==1)
					sPosNumKey2 =((Element)ent).number();
				else if (n==2)
					sPosNumKey2 = ((MetalPartCollectionEnt)ent).definition();
				else if (n==3)
					sPosNumKey2 =((TslInst)ent).posnum();
				else if (n==4)
					sPosNumKey2 =((MassGroup)ent).posnum();
				else if (n==5)
					sPosNumKey2 =((MasterPanel)ent).number();
				
				
				if (sPosNumKey2.length()<1 || sPosNumKey2=="-1")
					continue;
				//reportMessage("\n	testing " +sPosNumKey + " vs " +sPosNumKey2);
				
				if(sPosNumKey2==sPosNumKey)
					nQty++;
			}
			
			sContentTxt = nQty;
			bPropertyFound=true;
			break;				
		}
		else if (nSpecial==1)
		{
			String sScript = sSpecialProperties[nSpecial];
			Map mapIO;
			Map mapEntities;
			mapEntities.appendEntity("Entity", entThis);
			mapIO.setMap("Entity[]",mapEntities);
			if (bDebug)mapIO.setInt("debug", true);
			TslInst().callMapIO(sScript, mapIO);

			double dValue = mapIO.getDouble("Weight") / dConversionFactor;
			sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
			bPropertyFound=true;
			nContentType = 2;
			if (bDebug)reportMessage("\nDouble: "+sPropertyName + "="+sContentTxt);
			break;
		}

		String sPropSetNames[0];
		sPropSetNames.append("AutoProperties");
		sPropSetNames.append(entThis.attachedPropSetNames());

		for (int s=0;s<sPropSetNames.length();s++)
		{
			String sPropSetName = sPropSetNames[s];
			Map mapSet;
			if (sPropSetName =="AutoProperties")
				mapSet = entThis.getAutoPropertyMap();		
			else
				mapSet = entThis.getAttachedPropSetMap(sPropSetName);
			
			
			
			
			String sPropertyNames[0];
			for (int i=0; i<mapSet.length(); i++)
			{
				sPropertyNames.append(mapSet.keyAt(i));
				if (bDebug) reportMessage("\n"+sPropertyNames[sPropertyNames.length()-1]);
			}
				
			if (bDebug) reportMessage("\n\n"+scriptName()+" "+ entThis.handle() + " " + sPropSetName + " has the following properties attached " + sPropertyNames );				

			int nIndex = sPropertyNames.find(T(sPropertyName));
			if (bDebug) reportMessage("\n	property "+  T(sPropertyName) + " found at " + nIndex);
			if (nIndex>-1)
			{
				if (mapSet.hasInt(nIndex))
				{
					int n = mapSet.getInt(nIndex);
					if (bCInt2NoYes && (n ==0 ||n==1))
						sContentTxt=sNoYes[n];					
					else
						sContentTxt=n;	
					nContentType = 1;	
				}
				else if (mapSet.hasDouble(nIndex))
				{
					double dValue = mapSet.getDouble(nIndex) / dConversionFactor;
					sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
					nContentType = 2;
				}		
				else if (mapSet.hasString(nIndex))
					sContentTxt=mapSet.getString(nIndex);
				if (bDebug) reportMessage("\n	sContentTxt "+  T(sPropertyName) + " "+ sContentTxt);
				bPropertyFound=true;		
			}
			
			if (bPropertyFound)break;
		}// next s propSetName
		
	// get group data if selected	
		String sGroupPropertyName = sPropertyName;
		sGroupPropertyName.makeUpper();
		int nGroupPropertyName = sGroupPropertyNames.find(sGroupPropertyName);
		if (nGroupPropertyName>-1)
		{
			Group groups[] = entThis.groups();
			for (int g=0;g<groups.length();g++)
			{
				Group group = groups[g];
				String sNamePart = group.namePart(nGroupPropertyName);
				if (sNamePart.length()>0)
				{
					sContentTxt=sNamePart;
					bPropertyFound=true;
				}		
			}// next g
		}// END IF nGroupPropertyName>-1
		if (bPropertyFound)break;
		
	// search entity properties

	// TSL
		if (entThis.bIsKindOf(TslInst()))
		{
			TslInst tsl = (TslInst)entThis;
			String s=sTranslatedPropertyName; // search translated property names

			if (tsl.hasPropInt(s))	
			{
				int n = tsl.propInt(s);
				if (bCInt2NoYes && (n ==0 ||n==1))
					sContentTxt=sNoYes[n];					
				else
					sContentTxt=n;
				bPropertyFound=true;
				nContentType = 1;
			}
			else if (tsl.hasPropDouble(s))
			{
				double dValue = tsl.propDouble(s) / dConversionFactor;
				sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
				bPropertyFound=true;
				nContentType = 2;
			}		
			else if (tsl.hasPropString(s))
			{
				sContentTxt=tsl.propString(s);
				bPropertyFound=true;	
			}
			if (bDebug && bPropertyFound) reportMessage("\ntsl property "+  s+ " returns " + sContentTxt);	
		}	
		if (bPropertyFound)break;

	// MCD/MCE properties
		if (entThis.bIsKindOf(MetalPartCollectionEnt ()))
		{
			MetalPartCollectionEnt  mce = (MetalPartCollectionEnt )entThis;
			if (sTranslatedPropertyName == T("|Definition|"))
			{
				sContentTxt=mce.definition();
				bPropertyFound=true;				
			}
		}
	// genbeam information 
		if (entThis.bIsKindOf(GenBeam ()))
		{
			GenBeam  x = (GenBeam )entThis;
			if (sTranslatedPropertyName == T("|Information|"))
			{
				sContentTxt=x.information();
				bPropertyFound=true;				
			}
		}
	
	// genbeam information 
		if (entThis.bIsKindOf(Sip()))
		{
			Sip  x = (Sip)entThis;
			
		// find style component data
			int nCompFound = sTranslatedPropertyName.find("Component[", 0, false);
			if (nCompFound>-1)
			{ 
			// get index
				int r = sTranslatedPropertyName.find("]", 0);
				int nIndex = sTranslatedPropertyName.left(r).right(r-10).atoi();
				
				SipComponent scs[] = SipStyle(x.style()).sipComponents();
				if (scs.length()>nIndex)
				{ 
					if (sTranslatedPropertyName.find(".Name", 0, false)>-1)
					{ 
						
						sContentTxt = scs[nIndex].name();
						bPropertyFound=true;						
					}
					else if (sTranslatedPropertyName.find("Material", 0, false)>-1)
					{
						
						sContentTxt = scs[nIndex].material();
						bPropertyFound = true;
					}
					else if (sTranslatedPropertyName.find(".Thickness", 0, false)>-1)
					{ 
						
						sContentTxt = String().formatUnit(scs[nIndex].dThickness()*dConversionFactor, nLUnit, nDecimals);
						bPropertyFound=true;						
					}
					
				}
				
			}
			
			if (sTranslatedPropertyName == T("|Information|"))
			{
				sContentTxt=x.information();
				bPropertyFound=true;				
			}
		}	
	// search entity properties
	// BEAM
		String sExtraPropList[] = {T("|Curve style|")};
		if (entThis.bIsKindOf(Beam()) && sExtraPropList.find(sTranslatedPropertyName)>-1)
		{
			Beam beam = (Beam)entThis;		
			if (sTranslatedPropertyName==sExtraPropList[0])
			{
				sContentTxt = beam.curvedStyle();
				bPropertyFound=true;	
			}					
		}		
		
	// search mapX content: the given property name must express the mapX path as . separated string
		int nDot = sPropertyName.find(".",0);
		String sSubMapXKeys[]=entThis.subMapXKeys();
		if (nDot >-1 && sSubMapXKeys.length()>0)	
		{
			String s = sPropertyName;
			String sXKey = s.left(nDot);
			String sPropertyKey = s.right(s.length()-nDot-1);
		
		// version  value="3.4" date="15may19" author="thorsten.huck@hsbcad.com"> custom collection of nested mapX data supported
		// special: summing multiple submaps, expecting something like: solignoBilling.Profile[].FI.Area
			if (sXKey.find("solignoBilling", 0, false)>-1 && sPropertyKey.find("[].", 0, false)>-1)
			{
			// get parent map
				 nDot = sPropertyKey.find(".",0);
				 String sParentKey = sPropertyKey.left(nDot);
				 Map map = entThis.subMapX(sXKey).getMap(sParentKey);
				
			// get child key
				String sChildKey = sPropertyKey.right(sPropertyKey.length()-nDot-1);
				nDot = sChildKey.find(".",0);
				
			// get grandchild key ( the value key)				
				String sGrandChildKey = sChildKey.right(sChildKey.length()-nDot-1);				
				sChildKey = sChildKey.left(nDot);
				
			// loop sub entries of parent map and sum results of same childKey
				double dValue;

				for (int i=0;i<map.length();i++) 
				{ 
					String key = map.keyAt(i);
					if (sChildKey.length()>0 && key == sChildKey)
					{
						Map m= map.getMap(i);
						if (m.hasDouble(sGrandChildKey))
							dValue += m.getDouble(sGrandChildKey);
					}
					 
				}//next i
				
				if (dValue>0)
				{ 
					dValue /= dConversionFactor;
					sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
					bPropertyFound=true;
					nContentType = 2;					
				}
			}
		
		// standard
			else
			{ 
			// extract potential submap name
				String s2 = s.right(s.length()-nDot-1);
				nDot = s2.find(".",0);
				String sPropSubMapKey =  s2.left(nDot);
	
				if (sSubMapXKeys.find(sXKey)>-1)
				{
					Map mapSet=entThis.subMapX(sXKey);
					
				// scan entire map root until property is found in one of the submaps
					int nCntMax;
					while (mapSet.hasMap(sPropSubMapKey) && nCntMax<10)
					{
						Map mapSub=mapSet.getMap(sPropSubMapKey);
						if (mapSub.length()>0)
						{
							mapSet = mapSub;
							sPropertyKey =  s2.right(s2.length()-nDot-1);		
							s2 = s2.right(s2.length()-nDot-1);
							nDot = s2.find(".",0);
							sPropSubMapKey =  s2.left(nDot);
						}
						nCntMax++;
					}					
		
				// get int	
					if (mapSet.hasInt(sPropertyKey))
					{
						int n = mapSet.getInt(sPropertyKey);
						if (bCInt2NoYes && (n ==0 ||n==1))
							sContentTxt=sNoYes[n];					
						else
							sContentTxt=n;
						bPropertyFound=true;	
						if (bDebug)reportMessage("\nInt: "+sPropertyKey + "="+sContentTxt);
						nContentType = 1;
					}
				// get double
					else if (mapSet.hasDouble(sPropertyKey))
					{
						double dValue = mapSet.getDouble(sPropertyKey) / dConversionFactor;
						sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
						bPropertyFound=true;	
						if (bDebug)reportMessage("\nDouble: "+sPropertyKey + "="+sContentTxt);
						nContentType = 2;
					}
				// get string		
					else if (mapSet.hasString(sPropertyKey))
					{
						sContentTxt=mapSet.getString(sPropertyKey);
						bPropertyFound=true;	
						if (bDebug)reportMessage("\nString: "+sPropertyKey + "="+sContentTxt);
	
					}
				// get vector values as double
					else if (mapSet.hasVector3d(sPropertyKey))
					{
						double dValue=mapSet.getVector3d(sPropertyKey).length()/ dConversionFactor;
						sContentTxt.formatUnit(dValue ,nLUnit,nDecimals);
						bPropertyFound=true;
						nContentType = 2;
					}
				}				
			}
		
		
		
		

		}
		sTranslatedPropertyName = T(sPropertyName).makeUpper();
		
	// resolve freight truck data	
		if (sSubMapXKeys.find("Hsb_TruckChild")>-1)
		{
		// get parent
			Map mapXChild= entThis.subMapX("hsb_TruckChild");
			Entity entParent;
			entParent.setFromHandle(mapXChild.getString("ParentUID"));		
			TslInst tslTruck;
			String sTruckName = T("|Truck ID|");
			if (entParent.bIsValid() && entParent.bIsKindOf(TslInst()))
			tslTruck = (TslInst)entParent;
			
			if (tslTruck.bIsValid() && sTranslatedPropertyName == tslTruck.propStringName(0))
			{
				sContentTxt = tslTruck.propString(0);
				bPropertyFound=true;
			}	
		}	
			
	// compose ModelMap once
		if (mapModel.length()<1)
		{
			Entity entsDummy[0];
		// compose
			ModelMap mm;
			mm.setEntities(entsDummy);
			mm.dbComposeMap(composeSettings);
		
		// interprete modelMap
			mm.dbInterpretMap(interpreteSettings);
			mapModel = mm.map();
		}
		
	// search ProjectInfo
		Map mapProjectInfo = mapModel.getMap("ProjectInfo");
		for (int s=0;s<mapProjectInfo.length();s++)
		{
			if (mapProjectInfo.hasString(s) && mapProjectInfo.keyAt(s).makeUpper()==sTranslatedPropertyName)
			{
				sContentTxt=mapProjectInfo.getString(s);
				
				if (s==18)
				{
					sContentTxt.formatTime("%x");	
					nContentType = 2;
				}
				
				bPropertyFound=true;	
				break;
			}	
		}
	// search drawingProps of projectInfo
		Map mapDrawingProps = mapProjectInfo.getMap("DrawingProps\\Summary");
		for (int s=0;s<mapDrawingProps.length();s++)
		{
			if (mapDrawingProps.hasString(s) && mapDrawingProps.keyAt(s).makeUpper()==sTranslatedPropertyName)
			{
				sContentTxt=mapDrawingProps.getString(s);
				bPropertyFound=true;	
				break;
			}	
		}			
	// search custom of projectInfo
		mapDrawingProps = mapProjectInfo.getMap("DrawingProps\\Custom");
		for (int s=0;s<mapDrawingProps.length();s++)
		{
			if (mapDrawingProps.hasString(s) && mapDrawingProps.keyAt(s).makeUpper()==sTranslatedPropertyName)
			{
				sContentTxt=mapDrawingProps.getString(s);
				bPropertyFound=true;	
				break;
			}	
		}		
		
	}// next e


// get time string
	if (!bPropertyFound)
	{ 
		for (int i=0;i<sTimeFormats.length();i++) 
		{ 
			if(sPropertyName.find(sTimeFormats[i],0)>-1)
			{ 
				sContentTxt = String().formatTime(sPropertyName);
				bPropertyFound = true;
				break;
			}
			 
		}//next i
	}


// report if property could not be found
	if (!bPropertyFound && sPropertyName.find(".",0)<0 && ents.length()>0)// do not show message for mapX based properties and during setup
		reportMessage("\n"+ scriptName() + " " + T("|could not find the property|") + "'" + sPropertyName+ "'");	
	
// string builder
	String sSubStrings[] ={ sPrefix, sContentTxt, sSuffix};
	for (int i=0;i<sSubStrings.length();i++) 
	{ 
		String sSubString = sSubStrings[i]; 
		
	// do not translate any double or int value
		if (nContentType>0 && i==1)continue;		
		
		if (nLanguageMode==1 && sLanguages.length()>0) // custom language 1
			sSubString= T(sSubString, sLanguages[0]);
		else if (nLanguageMode==2 && sLanguages.length()>1) // custom language 2
			sSubString= T(sSubString, sLanguages[1]);
		else if (nLanguageMode==3 && sLanguages.length()>1) // custom language 1+2
		{
			String s1 = T(sSubString, sLanguages[0]);
			String s2 = T(sSubString, sLanguages[1]);
		// do not concatenate if same value/meaning
			if (s1==s2)
				sSubString = s1;
		// concatenate both languages		
			else
				sSubString= s1 + sLanguageDelimiter + s2;
		}
		else
			sSubString= T(sSubString); // current language		
		sSubStrings[i]=sSubString; 
	}
	
	// OUT TXT
	String sTxt = sContentTxt.length()>0?sSubStrings[0]+sSubStrings[1]+sSubStrings[2]:"No content found for " + sPropertyName;

// build multiline texts
	String sTxts[0];
// extract lines by finding amount of delimiters
	{ 
		String s = sTxt;
		int n = sTxt.find("\\n", 0);
		while(n>-1)
		{ 
			sTxts.append(s.left(n));
			s=s.right(s.length()-n-2);
			n=s.find("\\n", 0);
		}
		sTxts.append(s);
		_Map.setInt("NumLine", sTxts.length());
	}

// mid or up vertical alignment
	if (nVAlign==1)
		dYFlag += (sTxts.length() - 1) * 1.5;
	else if (nVAlign==2)
		dYFlag += (sTxts.length() - 1) * 3;


// specify text location
	Point3d ptTxt = _Pt0 + _YE * dDependentOffset;


// mapIO
	if (_bOnMapIO)
	{
		int bDebugIO = _Map.getInt("debug");
		if (bDebugIO)reportMessage("\n" + scriptName() + " mapIO call...");
		Map mapOut;
		_Map = mapOut; //clear _Map and initialize as invalidation map
		
		for (int i=0;i<sTxts.length();i++) 
		{ 
			if (bDebugIO)reportMessage("\nText " + i +" "+sTxts[i] + " at " + ptTxt + " dDependentOffset="+dDependentOffset);
			Map m;
			m.setString("Text",sTxts[i]);
			m.setPoint3d("ptTxt", ptTxt);
			m.setDouble("dXFlag", dXFlag);
			m.setDouble("dYFlag", dYFlag);
			dYFlag -= 3;
			mapOut.appendMap("Line", m);
		}	
		_Map = mapOut;
	}
// draw if any content was found
	else if (bDebug || (sContentTxt.length()>0 && bDraw))
	{
		for (int i=0;i<sTxts.length();i++) 
		{ 
			dp.draw(sTxts[i],ptTxt,_XE,_YE,dXFlag,dYFlag);
			dYFlag -= 3;
		}
	}
//// draw if no content was found and in debug
//	else if (bDebug && sContentTxt.length()<1)
//		dp.draw("No content found for " + sPropertyName,_Pt0,_XE,_YE,dXFlag,dYFlag);			
//
// during setup support right click -> custom -> to set a general property name7
	if (ents.length()==0)
	{	
	
	// add recalc triggers of GroupPropertyNames
		for (int s=0;s<sGroupPropertyNames.length();s++)
			addRecalcTrigger(_kContext,sGroupPropertyNames[s]);	

	// set property name if trigger selected
		if (_bOnRecalc &&  sGroupPropertyNames.find(_kExecuteKey)>-1) 
		{
			sPropertyName.set(_kExecuteKey);
			setExecutionLoops(2);
			return;
		}		

	// compose
		ModelMap mm;
		mm.setEntities(ents);
		mm.dbComposeMap(composeSettings);
	
	// interprete modelMap
		mm.dbInterpretMap(interpreteSettings);
		mapModel = mm.map();		
	
	// collect entries to be added to the context menu
		String sEntries[0] , sValues[0];
		Map mapProjectInfo = mapModel.getMap("ProjectInfo");
		sEntries.append("***** " + T("|Project Info|") + " *****");sValues.append("");
		for (int s=0;s<mapProjectInfo.length();s++)
			if (mapProjectInfo.hasString(s))
			{
				sEntries.append(T("|" +mapProjectInfo.keyAt(s)+ "|"));
				String sValue = mapProjectInfo.getString(s);
			// do not append any path as the value would need to be escaped
				if (sValue.find("\\",0)>-1)
					sValue="";	
				sValues.append(sValue);
			}
		Map mapDrawingPropsSummary = mapProjectInfo.getMap("DrawingProps\\Summary");
		sEntries.append("***** " + T("|Drawing Summary|") + " *****");sValues.append("");
		for (int s=0;s<mapDrawingPropsSummary.length();s++)
			if (mapDrawingPropsSummary.hasString(s))
			{
				sEntries.append(T("|" +mapDrawingPropsSummary.keyAt(s)+ "|"));
				sValues.append( mapDrawingPropsSummary.getString(s) );
			}
		Map mapDrawingPropsCustom = mapProjectInfo.getMap("DrawingProps\\Custom");
		sEntries.append("***** " + T("|Drawing Custom|") + " *****");sValues.append("");
		for (int s=0;s<mapDrawingPropsCustom .length();s++)
			if (mapDrawingPropsCustom.hasString(s))
			{
				sEntries.append(mapDrawingPropsCustom .keyAt(s));
				sValues.append(mapDrawingPropsCustom .getString(s));
			}
			
		
	// add special properties like calculating the weight
		sEntries.append("***** " + T("|Special Properties|") + " *****");sValues.append("");		
		if (sSpecialProperties.length()==sSpecialPropertyNames.length())
			for (int s=0;s<sSpecialProperties.length();s++)
			{
				sEntries.append(sSpecialPropertyNames[s]);
				sValues.append(sSpecialProperties[s]);
			}
	

	// build a composed entry+value string collection
		String sEntriesValues[0];
		for (int s=0;s<sEntries.length();s++)
		{
		// check for section entries
			if (sEntries[s].find("*",0)>-1)
				sEntriesValues.append(sEntries[s]);			
			else if (sValues[s].find(":",0)>-1) // happens with date
				sEntriesValues.append(sEntries[s]);	
			else
			{
			// limit entry to 40 characters
				String sEntry = "   " + sEntries[s]+":   " + sValues[s];
				if (sEntry .length()>45)
					sEntry = sEntry.left(45) + "[...]";	
				sEntriesValues.append(sEntry );
			}
		}
			
	// add recalc triggers
		for (int s=0;s<sEntriesValues.length();s++)
			addRecalcTrigger(_kContext,sEntriesValues[s]);
	
	// set property name if trigger selected
		if (_bOnRecalc &&  sEntriesValues.find(_kExecuteKey)>-1) 
		{
			int n = sEntriesValues.find(_kExecuteKey);
			if (sEntries[n].find("*",0)<0)// do not change for section headers
			{
				sPropertyName.set(sEntries[n]);
				setExecutionLoops(2);
				return;
			}
		}
		
	// draw hint
		dp.textHeight(dTxtH*.3);
		dp.color(252);	
		dYFlag-=7;
		dp.draw(T("|(Right click -> Custom to set a general property name)|"),_Pt0,_XE,_YE,dXFlag,dYFlag);	
		
						
	}
	
// store display mode as index in submapx to overcome changing translations of property
	_Map.setInt("DisplayMode", nDisplayMode);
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
        <int nm="BreakPoint" vl="928" />
      </lst>
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO" />
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End