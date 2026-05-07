#Version 8
#BeginDescription
version value="1.0" date="05feb2019" author="thorsten.huck@hsbcad.com"> initial

/// Select entity, select properties or catalog entry and press OK to insert in model space for testing purposes.
/// The tool is targeted to shopdrawings and it is meant to use it as selection tool for layout overrides.
/// How to use:
/// 1. Add a layout override based on TSL and select this instance as filter tool
/// 2. Specify a property by the format keys, i.e. @(Label) will read the property label of the selected entity (if it exists)
/// 3. Specify a condition which will compare the property value with the given value
/// 4. Specify a value to be compared with the property value
/// You can also specify multiple properties and values by a semicolon based list, i.e. @(Grade);@(Label). 
/// Note that the list of values and properties need to be of the same length and that the condition applies to all properties.
/// It is recommened to insert a test instance in modelspace to validate the selected properties and values on the targeted entity.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords Shopdrawing;Multipage;Layout Override
#BeginContents
/// <History>//region
/// <version value="1.0" date="05feb2019" author="thorsten.huck@hsbcad.com"> initial </version>
/// </History>

/// <insert Lang=en>
/// Select entity, select properties or catalog entry and press OK to insert in model space for testing purposes.
/// The tool is targeted to shopdrawings and it is meant to use it as selection tool for layout overrides.
/// How to use:
/// 1. Add a layout override based on TSL and select this instance as filter tool
///	2. Specify a property by the format keys, i.e. @(Label) will read the property label of the selected entity (if it exists)
/// 3. Specify a condition which will compare the property value with the given value
/// 4. Specify a value to be compared with the property value
/// You can also specify multiple properties and values by a semicolon based list, i.e. @(Grade);@(Label). 
/// Note that the list of values and properties need to be of the same length and that the condition applies to all properties.
/// It is recommened to insert a test instance in modelspace to validate the selected properties and values on the targeted entity.
/// </insert>

/// <summary Lang=en>
/// This tsl specifies a layout override filter. 
/// </summary>

/// commands
// command to insert
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "sd_LayoutOverrideFilter")) TSLCONTENT
//endregion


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

	String sAttributeDescription =T("|Defines the format of the composed value.|")+
		TN("|Samples|")+
		TN("   @(Label)@(SubLabel)")+
		TN("   @(Label:L2) |the first two characters of Label|")+
		TN("   @(Label:T1; |the second part of Label if value is separated by blanks, i.e. 'EG AW 2' will return AW'|)")+
		TN("   @(Width:RL1) |the rounded value of width with one decimal.|")+
		TN("R |Right: Takes the specified number of characters from the right of the string.|")+
		TN("L |Left: Takes the specified number of characters from the left of the string.|")+
		TN("S |SubString: Given one number will take all characters starting at the position (zero based).|")+
		T(" |Given two numbers will start at the first number and take the second number of characters.|")+
		TN("T |​Tokeniser: Returns the member of a delimited list using the specified index (zero based). A delimiter can be specified as an optional parameter with the default delimiter being the semcolon character..|")+
		TN("# |Rounds a number. Specify the number of decimals to round to. Trailing zero's are removed.|")+
		TN("RL |​Round Local: Rounds a number using the local regional settings..|");


	String sPropertyName=T("|Property|");	
	PropString sProperty(nStringIndex++, "@(Label)", sPropertyName);	
	sProperty.setDescription(T("|Defines the property to be tested.|") + "\n" + sAttributeDescription);
	sProperty.setCategory(category);

	String sConditions[] = {"=", "<", ">", "<=", ">=", "!="};
	String sConditionName=T("|Condition|");	
	PropString sCondition(nStringIndex++, sConditions, sConditionName);	
	sCondition.setDescription(T("|Defines the Condition|"));
	sCondition.setCategory(category);
	
	String sValueName=T("|Value|");	
	PropString sValue(nStringIndex++, "Text", sValueName);	
	sValue.setDescription(T("|Defines the Value|"));
	sValue.setCategory(category);
	
// on mapIO
	int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");// && _Map.hasMap("PROPINT[]") && _Map.hasMap("PROPDOUBLE[]");
	if (_bOnMapIO)
	{ 
		if (bHasPropertyMap)
		{
			setPropValuesFromMap(_Map);	
		}
		showDialog("---");	
		_Map = mapWithPropValues();
		return;
	}// END IF bOnMapIO
	else if (bHasPropertyMap)
		setPropValuesFromMap(_Map);		
	

	if (_bOnInsert)
	{
		if (insertCycleCount() > 1) { eraseInstance(); return; }


	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
				sEntries[i] = sEntries[i].makeUpper();	
			if (sEntries.find(sKey)>-1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(sLastInserted);					
		}	
		else	
			showDialog();


		// on model insert
		if (_Map.length() < 1)
		{
			
			reportNotice("\n********** " + T("|Note|") + " **********");
			reportNotice(TN("|This tsl provides filter methods for multipages.|"));
			reportNotice(TN("|It should be used in the style definition of a multipage.|"));
			reportNotice(TN("|For test purposes one can insert it in model and select the entities to be tested.|"));
			reportNotice("\n******************************");
			
		// prompt for entities
			Entity ents[0];
			PrEntity ssE(T("|Select entity(s)|"), Entity());
			if (ssE.go())
				_Entity.append(ssE.set());
		
		// create TSL
			TslInst tslNew;
			GenBeam gbsTsl[] = { };		Entity entsTsl[1];				Point3d ptsTsl[1];
			int nProps[]={};			double dProps[]={};				String sProps[]={sProperty, sCondition, sValue};
			Map mapTsl;	
			mapTsl.setInt("ModelSpace",1);			
					
		
		// insert per instance
			for (int i=0;i<_Entity.length();i++) 
			{ 
				entsTsl[0]=_Entity[i]; 
				Body bd = entsTsl[0].realBody();
				if (bd.volume() < pow(dEps, 3))continue;
				ptsTsl[0] = bd.ptCen();
				tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);	 
			}//next i
			
			eraseInstance();
			return;
		}
	}
	
// model test mode
	if (_Entity.length()<1)
	{ 
		eraseInstance();
		return;
	}
	Entity ent = _Entity[0];
	assignToGroups(ent, 'T');
	
// get condition
	int nCondition = sConditions.find(sCondition);
	int bModelTest = _Map.getInt("ModelSpace") == true;
	
// get formatVariables
	String sVariableNames[] =sProperty.tokenize(";");
	String sFormat = ent.formatObject(sProperty);
	String sVariables[] = sFormat.tokenize(";");
	String sValues[] = sValue.tokenize(";");
	
	
// validate variables and values
	int bAccept=true;
	String sTexts[] = { scriptName()};
	if (sVariables.length()!=sValues.length())
	{ 
		bAccept = false;
		sTexts.append(T("|Different quantity of Variables and Values.|"));
	}
	else
	{ 
	// validation
		for (int i=0;i<sVariables.length();i++) 
		{ 
			int _bOk;
			String s1 = sVariables[i]; 
			String s2 = sValues[i];
			
			
			//String sConditions[] = {"=", "<", ">", "<=", ">=", "!="};
			if (nCondition==0 && s1==s2) _bOk=true;//=
			else if (nCondition==1 && s1<s2) _bOk=true;
			else if (nCondition==2 && s1>s2) _bOk=true;
			else if (nCondition==3 && s1<=s2) _bOk=true;
			else if (nCondition==4 && s1>=s2) _bOk=true;
			else if (nCondition==5 && s1!=s2) _bOk=true;
			
			if (bModelTest)
				sTexts.append(sVariableNames[i] + T("|matches| ") +(_bOk?"":T("|not| "))  + s1 + " " + sCondition + " " + s2);
			if (!_bOk)bAccept=false; 
		}//next i	

	}

	if (bModelTest && !bAccept)
	{
		sTexts.append(ent.typeDxfName() + T(" |refused|"));
	}	
	
	
// draw
	if (bModelTest)
	{ 
		Display dp(bAccept?3:1);
		double dTextHeight = U(100);
		dp.textHeight(dTextHeight);
		Point3d pt=_Pt0;
		for (int i=0;i<sTexts.length();i++) 
		{ 
			dp.draw(sTexts[i], pt, _XW,_YW, 1,0,_kDevice);
			pt -= _YW * dTextHeight*1.2; 
		}//next i		
	}
	else if (!bAccept)
	{
		if (bDebug)reportMessage(TN("|Refusing| ") + ent.handle());	
		_Entity.setLength(0);
	}
	else
	{ 
		// add the accept value to the _Map
		_Map.setInt(_kShopDrawTemplateRule + "\\bAccept", bAccept);
		if (bDebug)reportMessage(TN("|Accepting property filter| ") +sProperty + T(" |of| ")+ ent.typeDxfName() + " " + ent.handle());
	}
		

	
#End
#BeginThumbnail


#End
#BeginMapX

#End