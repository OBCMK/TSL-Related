#Version 8
#BeginDescription
/// This TSL accepts only sheets or panels where the bigger dimension out of width and length is in the range of the given minimum and maximum
/// This TSL is recommended to use with panels or sheets when the view direction is optimized and various layouts are desired.

version  value="1.2" date="11apr14" author="th@hsbCAD.de"
debug message disabled

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL accepts only sheets or panels where the bigger dimension out of width and length is in the range of the given minimum and maximum
/// This TSL is recommended to use with panels or sheets when the view direction is optimized and various layouts are desired.
/// </summary>

/// <remark Lang=en>
/// Do not insert to drawing, only applicable to a multipage style
/// </remark>


/// History
///<version  value="1.2" date="11apr14" author="th@hsbCAD.de"> bugfix range </version>
///<version  value="1.1" date="27jun13" author="th@hsbCAD.de"> debug message disabled</version>
///<version  value="1.0" date="09nov12" author="th@hsbCAD.de"> initial</version>

	int bInDebug = false;
	if (bInDebug) reportNotice("\n"+scriptName()+": ");




// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"MinLength","MaxLength"};
	String sCustomMapTypes[] = {"double","double"};

// on MapIO
	if (_bOnMapIO)
	{

		PropDouble MinLength(0,U(0),T("|Min Length|"));
		PropDouble MaxLength(1,U(2500),T("|Max Length|"));


		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(0),2,0));
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],String().formatUnit(U(2500),2,0));

		
		MinLength.set(_Map.getString(sCustomMapSettings[0]).atof());
		MaxLength.set(_Map.getString(sCustomMapSettings[1]).atof());
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
													_Map.setString(sCustomMapSettings[0],MinLength);														
													_Map.setString(sCustomMapSettings[1],MaxLength);		
													
		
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

// min and max
	double dMin = mapOption.getDouble(sCustomMapSettings[0]);
	double dMax = mapOption.getDouble(sCustomMapSettings[1]);
	if (bInDebug)reportMessage("\nMin=" + dMin + " dMax=" + dMax);
	if (_Entity.length()<1) 
	{
	   if (bInDebug) reportNotice("No entities in selection set.");
	   return; // do not do anything
	}

// assume one relevant entity in define set
	Entity ent = _Entity[0];
	double dXY[0];	
	int bAccept = FALSE;
	if (ent.bIsKindOf(Sheet()) || ent.bIsKindOf(Sip()))
	{
		
		GenBeam gb = (GenBeam) ent;
	// append length in [0] and width in [1]
		dXY.append(gb.solidLength());
		dXY.append(gb.solidWidth());
	// swap array if width is greater than length
		if (dXY[0]<dXY[1])dXY.swap(0,1);
	// test length against min and max length
		if (dXY[0]>dMin && dXY[0]<=dMax)
			bAccept=true;
	}
// add the accept value to the _Map
	_Map.setInt(_kShopDrawTemplateRule + "\\bAccept", bAccept);
// for debugging export map
	if (bInDebug) {
		_Map.writeToDxxFile(_kPathDwg+"\\"+_kShopDrawTemplateRule +".dxx");
		if (bAccept)
			reportMessage("_Entity[0] accepted for length: "+dXY + " max=" + dMax);
		else 
			reportMessage("_Entity[0] rejected for length: "+dXY + " max" + dMax);
	}




#End
#BeginThumbnail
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
C;&U@MX$@MXDAB`X2-0H_2HK5JD;)O[OZ_P`BJ=.#U7XG_]EO
`

#End
