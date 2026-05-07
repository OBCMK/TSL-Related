#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"LayoutSelection","SwapWidthHeight"};
	String sCustomMapTypes[] = {"int","int"};

// on MapIO
	//String sArChainContentDrill[] = {T("|Chain Dimension|"),T("|Chain Dimension with Diameter|"),T("|Diameter only|"), T("|Diameter only at Start|")};	
	String sArSelection[] = {T("|not set|"), T("|no Child Pages|"),T("|create Child Pages|")};		
	String sArWidthHeight[] = {T("|not set|"), T("|Width >= Height|"),T("|Width < Height|")};
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};

		//PropString ChainContentDrill(0,sArChainContentDrill,T("|Chain Content|") + " " + T("|Drill|"));
		//ChainContentDrill.setDescription(T("|Defines the text content of the chain dimension points|"));		
		PropString sSelection(0,sArSelection,T("|Layout Selection|"));
		sSelection.setDescription(T("|Select the rule to distiguish block definition|"));
		PropString sWidthHeight(1,sArWidthHeight,T("|Width Height Relation|"));
		sWidthHeight.setDescription(T("|Select the rule to alter blocks for a different width height relation|"));		

	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));	
		//if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],String().formatUnit(U(800),2,0));
		
												
	// find value in _Map, if found, change the property values
	
		//ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		sSelection.set(sArSelection[_Map.getString(sCustomMapSettings[0]).atoi()]);
		sWidthHeight.set(sArWidthHeight[_Map.getString(sCustomMapSettings[1]).atoi()]);
				
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map
													_Map.setString(sCustomMapSettings[0],sArSelection.find(sSelection));	
													_Map.setString(sCustomMapSettings[1],sArWidthHeight.find(sWidthHeight));
		//if (offsetBaselineContour>=0)		_Map.setString(sCustomMapSettings[2],offsetBaselineContour);	
		//nInd = sArIndividualDepthWidth.find(showIndividualDepth,0); 		if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
		
		return;
	}


// declare the map of options
	Map mapOption;

// append user defined map settings to the options map
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}

// ints from properties
	// the layout selection distinguishes between a layout for a single entity or a layout for multiple (which results in child pages)
	int nLayoutSelection = mapOption.getInt(sCustomMapSettings[0]);	
	int nSwapWidthHeight = mapOption.getInt(sCustomMapSettings[1]);

	int bInDebug = TRUE;
	if (bInDebug) reportMessage("\n\nTsl Execution: "+scriptName());
	if (_Entity.length()==0) 
	{
		if (bInDebug) reportMessage("No entities in selection set.");
		return; // do not do anything
	}
	
	// assume one relevant entity in define set
	Entity ent = _Entity[0];
	int bAccept = FALSE;
		
// cast to types
	MetalPartCollectionEnt mpce =(MetalPartCollectionEnt)ent;
	if (mpce.bIsValid() && nLayoutSelection>0)
	{
		MetalPartCollectionDef mpcd = mpce.definition();
	// test all CE genbeams	
		Beam bmCE[] = mpcd.beam();	
		// no dummies
		for (int b=bmCE.length()-1; b>=0; b--)
			if(bmCE[b].bIsDummy())
				bmCE.removeAt(b);	
				
		if (nLayoutSelection==0 && bmCE.length()==1)
		{
			bAccept = true;	
		}						
		else if (nLayoutSelection==1 && bmCE.length()>0)
		{
			bAccept = true;	
		}	
	}

	MassGroup mg=(MassGroup)ent;
	if (mg.bIsValid() && nLayoutSelection>0)
	{
		Entity ents[] = mg.entity();
		MassElement meShape[0];
		for (int e=0; e<ents.length();e++)
		{
			Entity ent=ents[e];
			MassElement me = (MassElement)ent;
			int nOperation = mg.operation(ent);
			if (!me.bIsValid()) continue;
			if (nOperation==_kAOPAdditive)
			{ 
				meShape.append(me); 
			}
			else if (nOperation==_kAOPSubtractive) 
			{
				;		
			}
			else if (nOperation==_kAOPIntersect) 
				;//strLines.append("operation: "+"_kAOPIntersect");
				
		// the layout selection		
			if ((nLayoutSelection==0 || nLayoutSelection==2) && meShape.length()==1)
			{
				bAccept = true;	
			}				 
			else if ((nLayoutSelection==1) && meShape.length()>1)
			{
				bAccept = true;	
			}
		}		
	}
	if (bInDebug) reportMessage("\n" + scriptName() + " accept("+bAccept +")" + mg.notes());

	
//	alter width and height
	GenBeam gb=(GenBeam)ent;
	if (gb.bIsValid() && nSwapWidthHeight>0)
	{
		if (nSwapWidthHeight==1 && gb.dW()>=gb.dH())//Width >= Height
			bAccept = true;
		else if (nSwapWidthHeight==2 && gb.dW()<gb.dH())//Width < Height
			bAccept = true;			
	}
		
// add the accept value to the _Map
	_Map.setInt(_kShopDrawTemplateRule + "\\bAccept", bAccept);
	
// for debugging export map
	if (bInDebug) {
		reportMessage("\n" + _Map);
		if (bInDebug) reportMessage("\n   " + sCustomMapSettings[0] + ": " + sArSelection[nLayoutSelection] + "  accept= " + bAccept);
		if (bInDebug) reportMessage("\n   " + sCustomMapSettings[1] + ": " + sArWidthHeight[nSwapWidthHeight] + " accept= " + bAccept);
		//_Map.writeToDxxFile(_kPathDwg+"\\"+_kShopDrawTemplateRule +".dxx");	
	}

#End
#BeginThumbnail

#End
