#Version 8
#BeginDescription
3.1 08.03.2021 HSB-11085: fix calculation when finding beamcut vector most aligned with view vector Author: Marsel Nakuci

version value="3.0" date="02dec2020" author="thorsten.huck@hsbcad.com"
HSB-9968 supporting slots
HSB-6041 mortise dimension taken from midpoint of intersecting profile

chamfer length rounded
chamfer length detection enhanced

bugfix beamcut type assignment 

chamfer depth corrected for diagonal seat cuts(case D43 + D48), filters ignore blank spaces in their definition
simple housing analysis and chamfers enhanced (case D43 + D48)
dimensions further enhanced (case D46), diagonal blind seat cut added
extreme dimensions fixed (case D46)
aligned housings and open seatcuts: dimensioned by chain and point request, angle as symbol dim at center 

Consumes openings of sheets, panels or wall elements and creates horizontal and vertical dimension requests
This tsl is only executed by the shopdraw engine and not to be inserted in model space
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary>
/// Consumes amcuts,  mortises and house tools of beeams, sheets and panels and creates horizontal and vertical dimension requests
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model space.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: kREntity, Type: Hsb_BeamEnt or Hsb_PanelEnt or Hsb_SheetEnt
/// </insert>
// #Versions: 
// Version 3.1 08.03.2021 HSB-11085: fix calculation when finding beamcut vector most aligned with view vector Author: Marsel Nakuci
/// History
///<version value="3.0" date="02dec2020" author="thorsten.huck@hsbcad.com"> HSB-9968 supporting slots </version>
///<version value="2.9" date="25nov19" author="thorsten.huck@hsbcad.com"> HSB-6041 mortise dimension taken from midpoint of intersecting profile</version>
///<version value="2.8" date="17oct18" author="thorsten.huck@hsbcad.com"> chamfer length rounded </version>
///<version value="2.7" date="17oct18" author="thorsten.huck@hsbcad.com"> chamfer length detection further enhanced </version>
///<version value="2.6" date="16oct18" author="thorsten.huck@hsbcad.com"> chamfer length detection enhanced </version>
///<version   value="2.5" date="22jan18" author="thorsten.huck@hsbcad.com"> bugfix beamcut type assignment </version>
///<version   value="2.4" date="12dec17" author="thorsten.huck@hsbcad.com"> chamfer depth corrected for diagonal seat cuts(case D43 + D48), filters ignore blank spaces in their definition  </version>
///<version   value="2.3" date="12dec17" author="thorsten.huck@hsbcad.com"> simple housing analysis and chamfers enhanced (case D43 + D48) </version>
///<version   value="2.2" date="12dec17" author="thorsten.huck@hsbcad.com"> dimensions further enhanced (case D46), diagonal blind seat cut added </version>
///<version   value="2.1" date="11dec17" author="thorsten.huck@hsbcad.com"> extreme dimensions fixed (case D46) </version>
///<version   value="2.0" date="11dec17" author="thorsten.huck@hsbcad.com"> aligned housings and open seatcuts: dimensioned by chain and point request, angle as symbol dim at center  </version>
///<version   value="1.9" date="05dec17" author="thorsten.huck@hsbcad.com"> bugfix toolfilter </version>
///<version   value="1.8" date="18oct17" author="thorsten.huck@hsbcad.com"> bugfix stereotypes for opposite sides </version>
///<version   value="1.7" date="18oct17" author="thorsten.huck@hsbcad.com"> new property to override stereotypes for opposite sides </version>
///<version   value="1.6" date="18oct17" author="thorsten.huck@hsbcad.com"> chamfer stereotype and min Length added, new property to include/exclude tools by reference face</version>
///<version   value="1.5" date="03jul17" author="thorsten.huck@hsbcad.com"> angular dimension of chamfer alike beamcuts corrected </version>
///<version   value="1.4" date="25jul15" author="thorsten.huck@hsbcad.com"> birdsmouth rules added </version>
///<version   value="1.3" date="15jun15" author="thorsten.huck@hsbcad.com"> bugfix reference points for any DimRequestChain </version>
///<version   value="1.2" date="15jun15" author="thorsten.huck@hsbcad.com"> new properties and filters  </version>
///<version   value="1.1" date="09jun15" author="thorsten.huck@hsbcad.com"> associations added to align coordinate system accordingly </version>
///<version   value="1.0" date="08jun15" author="thorsten.huck@hsbcad.com"> initial  </version>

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



	String sDescStereo2 = T("|dimensions, <Empty> = dimension will be suppressed|");
	String sDescStereo =  T("|Defines the stereotype of|");

	String sClosestEdge = T("|Closest Edge|");
	String sLeft = T("|Left|");
	String sRight = T("|Right|");
	String sCenter = T("|Center|");
	String sBottom = T("|Bottom|");
	String sTop = T("|Top|");
	String sExtremes = T("|Extremes|");
	
	String sStartPoint = T("|Start Point|");
	String sEndPoint = T("|End Point|");
	String sStartEndPoint = T("|Start+End Point|");
	String sMidPoint = T("|Mid Point|");
	String sClosestPoint = T("|Closest Point|");
	String sDimTypes[] = {sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint};	
	String sRefTypes[] = {sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint};	

	String sDRC = T("|Dimrequest Chain|");
	String sAlignedDRC = T("|Aligned Dimrequest Chain|");
	String sDRP = T("|Dimrequest Point|");
	String sDescLocked = T("|Any dimension request which has free directions relative to the contour of the view will be added to the appropriate dimrequest point.\n
		Dimension requests which intersect the contour could use chain requests as well as point requests|");
	String sRequestTypes[] = {sAlignedDRC ,sAlignedDRC+" + "+sDRP, sDRC,sDRP};	

	String sHouseTool = T("|House Tool|");
	String sMortiseTool = T("|Mortise Tool|");
	String sBeamcutTool = T("|Beamcut Tool|");
		
	String sSide1 = T("|Side 1|"), sSide2= T("|Side 2|"), sClosestSide = T("|Closest Side|");
	String sAlignments[] = {sSide1,sSide2,sClosestSide};

/// Filter
	String sCategoryFilter = T("|Filter|");
	String sToolTypeFilterName = T("|Tool Type|");
	String sToolTypeFilters[] = {T("|Any Tool|"), sBeamcutTool , sHouseTool ,sMortiseTool, sBeamcutTool+" + " + sHouseTool,sBeamcutTool+" + " + sMortiseTool,sHouseTool +" + " + sMortiseTool};
	/// beamcut: 0,1,3,4
	/// House: 0,2,3,6
	/// mortise 0,3,5,6
	
	PropString sToolTypeFilter(nStringIndex++,sToolTypeFilters, sToolTypeFilterName,0);
	sToolTypeFilter.setDescription(T("|Speciifies the type of the defining tool of a dimension request.|"));
	sToolTypeFilter.setCategory(sCategoryFilter);		

	String sToolNameFilterName = T("|Defining Tool|");
	PropString sToolNameFilter(nStringIndex++,"", sToolNameFilterName);
	sToolNameFilter.setDescription(T("|Speciifies the name of the defining tool of a dimension request.|") + " " + T("|i.e. HSB_EBeamcut, TSL-Name...|") + " " + T("|<Empty>=All|"));
	sToolNameFilter.setCategory(sCategoryFilter);		

	String sFilterModeName = T("|Mode|");
	String sFilterModes[] = {T("|Exclude|"), T("|Include|")};	
	PropString sFilterMode(nStringIndex++,sFilterModes, sFilterModeName ,0 );
	sFilterMode.setDescription(T("|Speciifies whether the dimension request of the defining tool is excluded or included.|"));
	sFilterMode.setCategory(sCategoryFilter);	
	
// set a variable for a set of blank charactres to reuse same namings
	String sSpace1,sSpace2;
	String sStereo = T("|Stereotype|");

// X-Direction
	String sCategoryX = T("|X-Direction|");

	String sRequestTypeXName=T("|Preferred Type|")+sSpace1;		
	PropString sRequestTypeX(nStringIndex++, sRequestTypes, sRequestTypeXName,0);	
	sRequestTypeX.setDescription(sDescLocked);
	sRequestTypeX.setCategory(sCategoryX);

	String sDimTypeXName=T("|Dimension|")+sSpace1;
	PropString sDimTypeX(nStringIndex++, sDimTypes, sDimTypeXName,0);	
	sDimTypeX.setDescription(T("|Defines how the dimpoints are collected|"));
	sDimTypeX.setCategory(sCategoryX);

	String sStereoDrcXName = sDRC+" " + sStereo +sSpace1;
	PropString sStereoDrcX(nStringIndex++,"*", sStereoDrcXName);
	sStereoDrcX.setDescription(sDescStereo + sStereoDrcXName + " " + sDescStereo2 );
	sStereoDrcX.setCategory(sCategoryX);

	String sRefDrcXName="   " + T("|Reference|")+sSpace2;	sSpace2+=" ";
	PropString sRefDrcX(nStringIndex++, sRefTypes, sRefDrcXName,0);	
	sRefDrcX.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrcX.setCategory(sCategoryX);

	String sStereoDrpXName = sDRP+ " "+sStereo  + sSpace1;
	PropString sStereoDrpX(nStringIndex++,"*", sStereoDrpXName);
	sStereoDrpX.setDescription(sDescStereo + sStereoDrpXName + " " + sDescStereo2 );
	sStereoDrpX.setCategory(sCategoryX);

	String sRefDrpXName="   "+T("|Reference|")+ +sSpace2;	sSpace2+=" ";
	PropString sRefDrpX(nStringIndex++, sRefTypes, sRefDrpXName,0);	
	sRefDrpX.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrpX.setCategory(sCategoryX);

	String sAlignmentXName="   "+T("|Alignment|")+ +sSpace1;
	PropString sAlignmentX(nStringIndex++, sAlignments, sAlignmentXName,0);	
	sAlignmentX.setDescription(T("|Defines the loaction of the dimension in relation to the view.|"));
	sAlignmentX.setCategory(sCategoryX);
	

// Y-Direction
	sSpace1 = " ";	
	String sCategoryY = T("|Y-Direction|");

	String sRequestTypeYName=T("|Preferred Type|")+sSpace1;	
	PropString sRequestTypeY(nStringIndex++, sRequestTypes, sRequestTypeYName,0);	
	sRequestTypeY.setDescription(sDescLocked);
	sRequestTypeY.setCategory(sCategoryY);

	String sDimTypeYName=T("|Dimension|")+sSpace1;
	PropString sDimTypeY(nStringIndex++, sDimTypes, sDimTypeYName,0);	
	sDimTypeY.setDescription(T("|Defines how the dimpoints are collected|"));
	sDimTypeY.setCategory(sCategoryY);

	String sStereoDrcYName =sDRC+ " "+sStereo +sSpace1;
	PropString sStereoDrcY(nStringIndex++,"*", sStereoDrcYName);
	sStereoDrcY.setDescription(sDescStereo + sStereoDrcYName + " " + sDescStereo2 );
	sStereoDrcY.setCategory(sCategoryY);

	String sRefDrcYName="   " + T("|Reference|")+ sSpace2;	sSpace2+=" ";
	PropString sRefDrcY(nStringIndex++, sRefTypes, sRefDrcYName,0);	
	sRefDrcY.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrcY.setCategory(sCategoryY);

	String sStereoDrpYName = sDRP+ " "+sStereo + sSpace1;
	PropString sStereoDrpY(nStringIndex++,"*", sStereoDrpYName);
	sStereoDrpY.setDescription(sDescStereo + sStereoDrpYName + " " + sDescStereo2 );
	sStereoDrpY.setCategory(sCategoryY);

	String sRefDrpYName="   " + T("|Reference|")+ sSpace2;	sSpace2+=" ";
	PropString sRefDrpY(nStringIndex++, sRefTypes, sRefDrpYName,0);	
	sRefDrpY.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrpY.setCategory(sCategoryY);

	String sAlignmentYName="   "+T("|Alignment|")+ +sSpace1;
	PropString sAlignmentY(nStringIndex++, sAlignments, sAlignmentYName,0);	
	sAlignmentY.setDescription(T("|Defines the loaction of the dimension in relation to the view.|"));
	sAlignmentY.setCategory(sCategoryY);
	
// Z-Direction
	sSpace1 = "  ";	
	String sCategoryZ = T("|Z-Direction|");

	String sRequestTypeZName=T("|Preferred Type|")+sSpace1;	
	PropString sRequestTypeZ(nStringIndex++, sRequestTypes, sRequestTypeZName,0);	
	sRequestTypeZ.setDescription(sDescLocked);
	sRequestTypeZ.setCategory(sCategoryZ);

	String sDimTypeZName=T("|Dimension|")+sSpace1;
	PropString sDimTypeZ(nStringIndex++, sDimTypes, sDimTypeZName,0);	
	sDimTypeZ.setDescription(T("|Defines how the dimpoints are collected|"));
	sDimTypeZ.setCategory(sCategoryZ);

	String sStereoDrcZName = sDRC+ " "+sStereo +sSpace1;
	PropString sStereoDrcZ(nStringIndex++,"*", sStereoDrcZName);
	sStereoDrcZ.setDescription(sDescStereo + sStereoDrcZName + " " + sDescStereo2 );
	sStereoDrcZ.setCategory(sCategoryZ);

	String sRefDrcZName="   " + T("|Reference|")+ sSpace2;	sSpace2+=" ";
	PropString sRefDrcZ(nStringIndex++, sRefTypes, sRefDrcZName,0);	
	sRefDrcZ.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrcZ.setCategory(sCategoryZ);

	String sStereoDrpZName = sDRP+ " "+sStereo + sSpace1;
	PropString sStereoDrpZ(nStringIndex++,"*", sStereoDrpZName);
	sStereoDrpZ.setDescription(sDescStereo + sStereoDrpZName + " " + sDescStereo2 );
	sStereoDrpZ.setCategory(sCategoryZ);

	String sRefDrpZName="   " + T("|Reference|")+ sSpace2;	sSpace2+=" ";
	PropString sRefDrpZ(nStringIndex++, sRefTypes, sRefDrpZName,0);	
	sRefDrpZ.setDescription(T("|Defines how the reference dimpoints are set|"));
	sRefDrpZ.setCategory(sCategoryZ);

	String sAlignmentZName="   "+T("|Alignment|")+ +sSpace1;
	PropString sAlignmentZ(nStringIndex++, sAlignments, sAlignmentZName,0);	
	sAlignmentZ.setDescription(T("|Defines the loaction of the dimension in relation to the view.|"));
	sAlignmentZ.setCategory(sCategoryZ);

// Angles
	String sCategoryAngle = T("|Angles|");

	String sStereoAngleName=sStereo;		
	PropString sStereoAngle(nStringIndex++, "", sStereoAngleName);	
	sStereoAngle.setDescription(sDescStereo + sStereoAngleName+ " " + sDescStereo2 );
	sStereoAngle.setCategory(sCategoryAngle);

// chamfers
	category = T("|Chamfer|");
	
	String sStereoChamferName = T("|Stereotype|") +   + sSpace1;sSpace1=sSpace1+" ";
	PropString sStereoChamfer(nStringIndex++,"*", sStereoChamferName);
	sStereoChamfer.setDescription(sDescStereo + sStereoChamferName + " " + sDescStereo2 );
	sStereoChamfer.setCategory(category);	

	String sChamferLengthName = T("|Max. Length|");
	PropDouble dChamferLength(nDoubleIndex++,U(4), sChamferLengthName);
	dChamferLength.setDescription(T("|Specifies the maximal length (hypotenuse) of a potential chamfer|"));
	dChamferLength.setCategory(category);	

// stereotype override
	String sStereotypeReverseName=T("|StereotypeReverse|");	
	PropString sStereotypeReverse(nStringIndex++,"" , sStereotypeReverseName);	
	sStereotypeReverse.setDescription(T("|Defines the reverse view direction stereotype definition.|") + " " + T("|One entry assumes the stereotype replacement for all stereotype properties, multiple will replace top to bottom by index, separate by multiple by semicolonl.|"));
	sStereotypeReverse.setCategory(sCategoryFilter);

///// Tool Subtype Filter
	// this is very tricky as a multi selection seems to be difficult to store on mapIO
	//String sSubToolNameFilterName = T("|Defining Tool|");
	//PropString sSubToolNameFilter(nStringIndex++,"", sSubToolNameFilterName );
	//sSubToolNameFilter.setDescription(T("|Speciifies the name of the defining tool of a dimension request.|") + " " + T("|<Empty>=All|"));
	//sSubToolNameFilter.setCategory(sCategoryFilter);		

	//String sSubTypeName = T("|Tool Subtypes|");
	//String skSubTypes[] = {_kABCSeatCut, _kABCRisingSeatCut, _kABCOpenSeatCut, _kABCLapJoint, _kABCBirdsmouth, _kABCReversedBirdsmouth, _kABCClosedBirdsmouth, _kABCDiagonalSeatCut, _kABCOpenDiagonalSeatCut, _kABCBlindBirdsmouth, _kABCHousing, _kABCHousingThroughout, _kABCHouseRotated, _kABCHouseTilted, _kABCJapaneseHipCut, _kABCHipBirdsmouth, _kABCValleyBirdsmouth, _kABCRisingBirdsmouth, _kABCHoused5Axis, _kABCSimpleHousing, _kABCRabbet, _kABCDado, _kABC5Axis, _kABC5AxisBirdsmouth, _kABC5AxisBlindBirdsmouth};	
	//String sSubTypes[] = {T("|-Select multiple-|")};
	//sSubTypes.append(skSubTypes);
	//PropString sSubType(nStringIndex++,sSubTypes, sSubTypeName ,0 );
	//sSubType.setDescription(T("|Speciifies whether the dimension request of the defining tool is excluded or included.|"));
	//sSubType.setCategory(sCategoryFilter );	

// bOnInsert (debug only)
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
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
				setPropValuesFromCatalog(T("|_LastInserted|"));					
		}		
		showDialog();
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint();
		_ThisInst.setColor(3);
		return;
	}	
//end on insert________________________________________________________________________________	
	
// on MapIO or on shopdraw
	if (_bOnMapIO || (_Entity.length()>0 && _GenBeam.length()<1))
	{
		int nInd;
		String sKey;
		
		
		sKey = nInd;	if (_Map.hasString(sKey)){sToolTypeFilter.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sToolNameFilter.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasString(sKey)){sFilterMode.set(_Map.getString(sKey)); nInd++;}	
	//X
		sKey = nInd;	if (_Map.hasString(sKey)){sRequestTypeX.set(_Map.getString(sKey)); nInd++; }
		sKey = nInd;	if (_Map.hasString(sKey)){sDimTypeX.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrcX.set(_Map.getString(sKey)); 	nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrcX.set(_Map.getString(sKey)); nInd++;}				
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrpX.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrpX.set(_Map.getString(sKey)); nInd++;}
		sKey = nInd;	if (_Map.hasString(sKey)){sAlignmentX.set(_Map.getString(sKey)); nInd++;}
	//Y
		sKey = nInd;	if (_Map.hasString(sKey)){sRequestTypeY.set(_Map.getString(sKey)); nInd++; }
		sKey = nInd;	if (_Map.hasString(sKey)){sDimTypeY.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrcY.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrcY.set(_Map.getString(sKey)); nInd++;}				
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrpY.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrpY.set(_Map.getString(sKey)); nInd++;}
		sKey = nInd;	if (_Map.hasString(sKey)){sAlignmentY.set(_Map.getString(sKey)); nInd++;}		
	//Z
		sKey = nInd;	if (_Map.hasString(sKey)){sRequestTypeZ.set(_Map.getString(sKey)); nInd++; }
		sKey = nInd;	if (_Map.hasString(sKey)){sDimTypeZ.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrcZ.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrcZ.set(_Map.getString(sKey)); nInd++;}				
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoDrpZ.set(_Map.getString(sKey)); nInd++;}			
		sKey = nInd;	if (_Map.hasString(sKey)){sRefDrpZ.set(_Map.getString(sKey)); nInd++;}		
		sKey = nInd;	if (_Map.hasString(sKey)){sAlignmentZ.set(_Map.getString(sKey)); nInd++;}				
	
	//angle
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoAngle.set(_Map.getString(sKey)); nInd++;}	
		
	// chamfer
		sKey = nInd;	if (_Map.hasString(sKey)){sStereoChamfer.set(_Map.getString(sKey)); nInd++;}	
		sKey = nInd;	if (_Map.hasDouble(sKey)){dChamferLength.set(_Map.getDouble(sKey)); nInd++;}	

	// reverse stereotypes
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeReverse.set(_Map.getString(sKey)); nInd++;}

	}
	
// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
						
	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		_Map.setString(nInd++,sToolTypeFilter);
		_Map.setString(nInd++,sToolNameFilter);		
		_Map.setString(nInd++,sFilterMode);	
	// X	
		_Map.setString(nInd++,sRequestTypeX);
		_Map.setString(nInd++,sDimTypeX);
		_Map.setString(nInd++,sStereoDrcX);		
		_Map.setString(nInd++,sRefDrcX);		
		_Map.setString(nInd++,sStereoDrpX);		
		_Map.setString(nInd++,sRefDrpX);	
		_Map.setString(nInd++,sAlignmentX);	
	// Y
		_Map.setString(nInd++,sRequestTypeY);
		_Map.setString(nInd++,sDimTypeY);
		_Map.setString(nInd++,sStereoDrcY);		
		_Map.setString(nInd++,sRefDrcY);		
		_Map.setString(nInd++,sStereoDrpY);		
		_Map.setString(nInd++,sRefDrpY);
		_Map.setString(nInd++,sAlignmentY);				
	// Z	
		_Map.setString(nInd++,sRequestTypeZ);
		_Map.setString(nInd++,sDimTypeZ);
		_Map.setString(nInd++,sStereoDrcZ);		
		_Map.setString(nInd++,sRefDrcZ);		
		_Map.setString(nInd++,sStereoDrpZ);		
		_Map.setString(nInd++,sRefDrpZ);	
		_Map.setString(nInd++,sAlignmentZ);			
		
	// Angle
		_Map.setString(nInd++,sStereoAngle);
		
	// chamfer
		_Map.setString(nInd++,sStereoChamfer);
		_Map.setDouble(nInd++,dChamferLength);
		
	// face filter
		_Map.setString(nInd++,sStereotypeReverse);
		return;
	}// END IF bOnMapIO_______________________________________________________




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
		if (entCollector.bIsValid())
		{
		// attach rule set property set to the entity
			if(0 && bDebug)
			{
				Map mapProperties;

				String sPropSetNames[] = entCollector.attachedPropSetNames();
				
			// propset not found
				if (sPropSetNames.find(scriptName())<0)
				{
					mapProperties.setString(sToolTypeFilterName, sToolTypeFilter);
					mapProperties.setString(sToolNameFilterName, sToolNameFilter);
					mapProperties.setString(sFilterModeName, sFilterMode);
					String s;
				//X
					s=sCategoryX + " ";		
					
					mapProperties.setString(s+sRequestTypeXName, sRequestTypeX);
					mapProperties.setString(s+sDimTypeXName, sDimTypeX);					
					mapProperties.setString(s+sStereoDrcXName, sStereoDrcX);
					mapProperties.setString(s+sRefDrcXName, sRefDrcX);
					mapProperties.setString(s+sStereoDrcXName, sStereoDrpX);
					mapProperties.setString(s+sRefDrcXName, sRefDrpX);
					mapProperties.setString(s+sAlignmentXName, sAlignmentX);
				//Y
					s=sCategoryY + " ";
					mapProperties.setString(s+sRequestTypeYName, sRequestTypeY);
					mapProperties.setString(s+sDimTypeYName, sDimTypeY);					
					mapProperties.setString(s+sStereoDrcYName, sStereoDrcY);
					mapProperties.setString(s+sRefDrcYName, sRefDrcY);
					mapProperties.setString(s+sStereoDrcYName, sStereoDrpY);
					mapProperties.setString(s+sRefDrcYName, sRefDrpY);
					mapProperties.setString(s+sAlignmentYName, sAlignmentY);
				//Z
					s=sCategoryZ + " ";
					mapProperties.setString(s+sRequestTypeZName, sRequestTypeZ);
					mapProperties.setString(s+sDimTypeZName, sDimTypeZ);					
					mapProperties.setString(s+sStereoDrcZName, sStereoDrcZ);
					mapProperties.setString(s+sRefDrcZName, sRefDrcZ);
					mapProperties.setString(s+sStereoDrcZName, sStereoDrpZ);
					mapProperties.setString(s+sRefDrcZName, sRefDrpZ);					
					mapProperties.setString(s+sAlignmentZName, sAlignmentZ);
				
				//Angle
					mapProperties.setString(s+sStereoAngleName, sStereoAngle);
										
					entCollector.createPropSetDefinition(scriptName(),mapProperties,false);
					entCollector.attachPropSet(scriptName());
					entCollector.setAttachedPropSetFromMap(scriptName(),mapProperties);
				}
			// propset found
				else
				{
					String sKey;
					mapProperties = entCollector.getAttachedPropSetMap(scriptName());
					sKey = sToolTypeFilterName;	if (mapProperties.hasString(sKey ))sToolTypeFilter.set(mapProperties.getString(sKey));
					sKey = sToolNameFilterName;	if (mapProperties.hasString(sKey ))sToolNameFilter.set(mapProperties.getString(sKey));
					sKey = sFilterModeName;	if (mapProperties.hasString(sKey ))sFilterMode.set(mapProperties.getString(sKey));

					String s;
				// X	
					s=sCategoryX + " ";
					sKey = s+sRequestTypeXName;	if (mapProperties.hasString(sKey) && sRequestTypes.find(mapProperties.getString(sKey))>-1)sRequestTypeX.set(mapProperties.getString(sKey));
					sKey = s+sDimTypeXName;	if (mapProperties.hasString(sKey) && sDimTypes.find(mapProperties.getString(sKey))>-1)sDimTypeX.set(mapProperties.getString(sKey));					
					sKey = s+sStereoDrcXName;	if (mapProperties.hasString(sKey ))sStereoDrcX.set(mapProperties.getString(sKey));
					sKey = s+sRefDrcXName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrcX.set(mapProperties.getString(sKey));
					sKey = s+sStereoDrpXName;	if (mapProperties.hasString(sKey ))sStereoDrpX.set(mapProperties.getString(sKey));
					sKey = s+sRefDrpXName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrpX.set(mapProperties.getString(sKey));					
					sKey = s+sAlignmentXName;	if (mapProperties.hasString(sKey) && sAlignments.find(mapProperties.getString(sKey))>-1)sAlignmentX.set(mapProperties.getString(sKey));
				// Y	
					s=sCategoryY + " ";
					sKey = s+sRequestTypeYName;	if (mapProperties.hasString(sKey) && sRequestTypes.find(mapProperties.getString(sKey))>-1)sRequestTypeY.set(mapProperties.getString(sKey));
					sKey = s+sDimTypeYName;	if (mapProperties.hasString(sKey) && sDimTypes.find(mapProperties.getString(sKey))>-1)sDimTypeY.set(mapProperties.getString(sKey));					
					sKey = s+sStereoDrcYName;	if (mapProperties.hasString(sKey ))sStereoDrcY.set(mapProperties.getString(sKey));
					sKey = s+sRefDrcYName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrcY.set(mapProperties.getString(sKey));
					sKey = s+sStereoDrpYName;	if (mapProperties.hasString(sKey ))sStereoDrpY.set(mapProperties.getString(sKey));
					sKey = s+sRefDrpYName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrpY.set(mapProperties.getString(sKey));
					sKey = s+sAlignmentYName;	if (mapProperties.hasString(sKey) && sAlignments.find(mapProperties.getString(sKey))>-1)sAlignmentY.set(mapProperties.getString(sKey));

				// Z	
					s=sCategoryZ + " ";
					sKey = s+sRequestTypeZName;	if (mapProperties.hasString(sKey) && sRequestTypes.find(mapProperties.getString(sKey))>-1)sRequestTypeZ.set(mapProperties.getString(sKey));
					sKey = s+sDimTypeZName;	if (mapProperties.hasString(sKey) && sDimTypes.find(mapProperties.getString(sKey))>-1)sDimTypeZ.set(mapProperties.getString(sKey));					
					sKey = s+sStereoDrcZName;	if (mapProperties.hasString(sKey ))sStereoDrcZ.set(mapProperties.getString(sKey));
					sKey = s+sRefDrcZName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrcZ.set(mapProperties.getString(sKey));
					sKey = s+sStereoDrpZName;	if (mapProperties.hasString(sKey ))sStereoDrpZ.set(mapProperties.getString(sKey));
					sKey = s+sRefDrpZName;	if (mapProperties.hasString(sKey) && sRefTypes.find(mapProperties.getString(sKey))>-1)sRefDrpZ.set(mapProperties.getString(sKey));
					sKey = s+sAlignmentZName;	if (mapProperties.hasString(sKey) && sAlignments.find(mapProperties.getString(sKey))>-1)sAlignmentZ.set(mapProperties.getString(sKey));
				
				// Z	
					s=sCategoryAngle + " ";
					sKey = s+sStereoAngleName;	if (mapProperties.hasString(sKey ))sStereoAngle.set(mapProperties.getString(sKey));			
				}
			}
		}				
	}



// error reporting
	if (!entDef.bIsValid())
	{
		reportMessage("\n" + scriptName() + ": " +T("|Could not find defining entity.|"));
		eraseInstance();
		return;
	}

// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");

	
// collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}

// pull defining tools from property
	String sToolNameFilters[] = sToolNameFilter.tokenize(";");//, sListTpye = sToolNameFilter;// sToolNameFilter
	String sStereotypeReverses[] = sStereotypeReverse.tokenize(";");
	int nNumStereotypeReverse = sStereotypeReverses.length();
//	while (sListTpye.length()>0 || sListTpye .find(";",0)>-1)
//	{
//		String sToken = sListTpye.token(0);	
//		sToken.trimLeft().trimRight().makeUpper();	
//		if (sToken.length()>0 && sToolNameFilters.find(sToken)<0)
//			sToolNameFilters.append(sToken.makeUpper());
//		//int nToken = sToken.atoi();
//
//		int x = sListTpye .find(";",0);
//		sListTpye.delete(0,x+1);
//		sListTpye.trimLeft();	
//		if (x==-1)
//			sListTpye = "";	
//	}
	
// filter type mode
//sToolNameFilters[1] = " " + sToolNameFilters[1] + " ";
	int nFilterMode = sFilterModes.find(sFilterMode,0);
	if(sToolNameFilters.length()<1)nFilterMode =-1;
	// -1 = no filter
	// 0 = exclude
	// 1 = include
	for (int i=0;i<sToolNameFilters.length();i++) 
	{
		sToolNameFilters[i].trimLeft();
		sToolNameFilters[i].trimRight();
		sToolNameFilters[i].makeUpper(); 
	}
	
	if(bDebug)reportMessage("\n"+ scriptName() + " filter mode = " + nFilterMode);
	

// the coordSys vectors of the defining entity, may be realigned and overwritten in dependency of the main view
	CoordSys csDef = gbDef.coordSys();
	Vector3d vecX = csDef.vecX();
	Vector3d vecY = csDef.vecY();
	Vector3d vecZ = csDef.vecZ();
	Point3d ptCen = gbDef.ptCenSolid();
	bdDef = gbDef.envelopeBody(false,true);
	Body bdReal = gbDef.realBody();
	
// get type of required dims
	int nRequestTypeX = sRequestTypes.find(sRequestTypeX,0);
	int nDimTypeX = sDimTypes.find(sDimTypeX,0);				// sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrcX = sRefTypes.find(sRefDrcX,0);				// sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrpX = sRefTypes.find(sRefDrpX,0);
	int nAlignmentX = sAlignments.find(sAlignmentX ,0);
			
	int nRequestTypeY = sRequestTypes.find(sRequestTypeY,0);
	int nDimTypeY = sDimTypes.find(sDimTypeY,0);				// sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrcY = sRefTypes.find(sRefDrcY,0);				// sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrpY = sRefTypes.find(sRefDrpY,0);
	int nAlignmentY = sAlignments.find(sAlignmentY ,0);

	int nRequestTypeZ = sRequestTypes.find(sRequestTypeZ,0);
	int nDimTypeZ = sDimTypes.find(sDimTypeZ,0);				// sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrcZ = sRefTypes.find(sRefDrcZ,0);				// sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint
	int nRefDrpZ = sRefTypes.find(sRefDrpZ,0);
	int nAlignmentZ = sAlignments.find(sAlignmentZ ,0);
	

	if (bDebug)
	{
		reportMessage("\n	Settings:");
		reportMessage("\n	X\n		"+sRequestTypeXName +": " +sRequestTypeX);
		reportMessage("\n		"+sDimTypeXName +": " +sDimTypeX);		
		reportMessage("\n		"+sStereoDrcXName+": " +sStereoDrcX);		
		reportMessage("\n		"+sRefDrcXName +": " +sRefDrcX);
		reportMessage("\n		"+sStereoDrpXName+": " +sStereoDrpX);		
		reportMessage("\n		"+sRefDrpXName +": " +sRefDrpX);
		reportMessage("\n		"+sAlignmentXName +": " +sAlignmentX);
				
		reportMessage("\n	Y\n		"+sRequestTypeYName +": " +sRequestTypeY);
		reportMessage("\n		"+sDimTypeYName +": " +sDimTypeY);		
		reportMessage("\n		"+sStereoDrcYName+": " +sStereoDrcY);		
		reportMessage("\n		"+sRefDrcYName +": " +sRefDrcY);
		reportMessage("\n		"+sStereoDrpYName+": " +sStereoDrpY);		
		reportMessage("\n		"+sRefDrpYName +": " +sRefDrpY);
		reportMessage("\n		"+sAlignmentYName +": " +sAlignmentY);
			
		reportMessage("\n	Z\n		"+sRequestTypeZName +": " +sRequestTypeZ);
		reportMessage("\n		"+sDimTypeZName +": " +sDimTypeZ);		
		reportMessage("\n		"+sStereoDrcZName+": " +sStereoDrcZ);		
		reportMessage("\n		"+sRefDrcZName +": " +sRefDrcZ);
		reportMessage("\n		"+sStereoDrpZName+": " +sStereoDrpZ);		
		reportMessage("\n		"+sRefDrpZName +": " +sRefDrpZ);	
		reportMessage("\n		"+sAlignmentZName +": " +sAlignmentZ);
				
	}
	
// declare a quader of the defining entity to achive most aligned directions
	Quader qdrDef(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0);
	//qdrDef.vis(4);

// collect tools
	AnalysedTool allTools[] = gbDef.analysedTools(_bOnDebug); // 1 means verbose reportMessage 


// allow selection of tools during debug
	if (bDebug)
	{ 
	// Trigger SelectToolIndices
		String sTriggerSelectToolIndices = T("|Select Tool Indices|");
		addRecalcTrigger(_kContext, sTriggerSelectToolIndices );
		if (_bOnRecalc && (_kExecuteKey==sTriggerSelectToolIndices || _kExecuteKey==sDoubleClick))
		{
			String sInput = getString(T("|Specify tool indices as ';' separated list or <Enter> to select all|"));//"3;1";//
			if (sInput.length()==0)
			{ 
				_Map.removeAt("ToolSet", true);				
			}
			else
			{ 
				Map map;
				String sTokens[] = sInput.tokenize(";");
				int nIndices[0];
				for (int i=0;i<sTokens.length();i++) 
				{ 
					String sToken = sTokens[i];
					int n=-1;
					if (sToken.length()>0)
						n=sToken.atoi(); 
						
					if (n>-1 && nIndices.find(n)<0 && n<allTools.length())
					{
						nIndices.append(n);
						map.appendInt("Index", n);
					}
				}
				_Map.setMap("ToolSet", map);
			}			
		}	
		
	// get selected tool indices from map	
		Map map = _Map.getMap("ToolSet");
		int nIndices[0];
		for (int i=0;i<map.length();i++) 
			nIndices.append(map.getInt(i)); 


	// remove any tool not being indexed
		AnalysedTool _allTools[0];
		for (int i=0;i<allTools.length();i++) 
		{ 
			if (nIndices.find(i)>-1)
				_allTools.append(allTools[i]); 
		}
		if (_allTools.length()>0)
			allTools = _allTools;	
			
		for (int i = 0; i < allTools.length(); i++)
		{
			AnalysedTool tool = allTools[i];
			reportMessage("\n		" + i + " = " + tool.toolType() + " - " + tool.toolSubType());
			
			if (_GenBeam.length() > 0)
			{
				Display dp(40);
				dp.textHeight(U(10));
				AnalysedBeamCut t = (AnalysedBeamCut)tool;
				
				//dp.color()
				if (t.bIsValid())
				{
					if (t.toolSubType() == _kABCValleyBirdsmouth) dp.color(1);
					else if (t.toolSubType() == _kABC5AxisBirdsmouth) dp.color(4);
					else if (t.toolSubType() == _kABCBirdsmouth) dp.color(6);
					
					//t.vecSide().vis(t.ptOrg(), 2);
					//t.coordSys().vis(81);
					dp.draw(i + ":" + tool.toolSubType(), t.ptOrg(), _XW, _YW, 0, 0, _kDevice);
					continue;
				}
				
				AnalysedMortise m = (AnalysedMortise)tool;
				if (m.bIsValid())
				{
					if (m.toolSubType() == _kAMTilted) dp.color(1);
					else if (m.toolSubType() == _kAMPerpendicular) dp.color(4);
					else if (m.toolSubType() == _kAMRotated) dp.color(6);
					
					//t.vecSide().vis(t.ptOrg(), 2);
					//t.coordSys().vis(81);
					dp.draw(i + ":" + tool.toolSubType(), m.ptOrg(), _XW, _YW, 0, 0, _kDevice);
					continue;
				}				
			}
		}	
	}



// filter tools if set
	if (nFilterMode>-1)
	{
		if(bDebug)reportMessage("\n	Filter type definitions: " + sToolNameFilter + " in mode " + sFilterModes[nFilterMode] + " " + sToolNameFilters);

		AnalysedTool tempTools[0];
		for(int i=allTools.length()-1;i>=0;i--)
		{
			AnalysedTool tool = allTools[i];
			ToolEnt tent = tool.toolEnt();
			String sToolName;
			if (tent.bIsKindOf(TslInst()))
				sToolName =((TslInst)tent).scriptName();
			else
				sToolName =tent.typeDxfName();

			int bMatch = sToolNameFilters.find(sToolName.makeUpper())>-1;
		// exclude
			if (nFilterMode==0 && !bMatch)
				tempTools.append(tool);
		// include
			else if (nFilterMode==1 && bMatch)
				tempTools.append(tool);
			else if(bDebug)reportMessage("\n		toolName: "+sToolName + "(" + i+") refused");
		}
		allTools= tempTools;	
	}


// collect only selected types
	int nToolTypeFilter = sToolTypeFilters.find(sToolTypeFilter,0);/// beamcut: 0,1,3,4	/// House: 0,2,3,6	/// mortise 0,3,5,6
	String toolTypes[] = {"AnalysedBeamCut","AnalysedHouse","AnalysedMortise","AnalysedSlot"};
	AnalysedBeamCut beamcuts[0];
	AnalysedHouse houses[0];
	AnalysedMortise mortises[0];
	AnalysedSlot slots[0];
	{
	// get certain tools of type
		int nBeamcutTypeFilter[] = {0,1,4,5};
		if (nBeamcutTypeFilter.find(nToolTypeFilter)>-1) beamcuts=AnalysedBeamCut().filterToolsOfToolType(allTools);
		int nHouseTypeFilter[] = {0,2,4,6};
		if (nHouseTypeFilter.find(nToolTypeFilter)>-1) 	houses= AnalysedHouse ().filterToolsOfToolType(allTools);
		int nMortiseTypeFilter[] = {0,3,5,6};
		if (nMortiseTypeFilter.find(nToolTypeFilter)>-1) 	
		 	mortises= AnalysedMortise ().filterToolsOfToolType(allTools);
		slots= AnalysedSlot().filterToolsOfToolType(allTools);	
	}
	AnalysedTool tools[0];
	for(int i=0;i<beamcuts.length();i++)tools.append(beamcuts[i]);
	for(int i=0;i<houses.length();i++)tools.append(houses[i]);
	for(int i=0;i<mortises.length();i++)tools.append(mortises[i]);
	for(int i=0;i<slots.length();i++)tools.append(slots[i]);

// specify special subtypes
	String sBirdsmouthTypes[]={_kABCBirdsmouth,_kABCReversedBirdsmouth,_kABCClosedBirdsmouth,_kABCRisingBirdsmouth,
		_kABCValleyBirdsmouth,_kABC5AxisBirdsmouth, _kABC5AxisBlindBirdsmouth};
	// Exclude cases:
	// Case G: _kABCBlindBirdsmouth
	// Case H,I: _kABCHipBirdsmouth
	
	String sMultiViewLineTypes[]={_kABCHipBirdsmouth};
	

// modifiy defining envelope for some special beamcut types (i.e. joint board at beveled edge)
	{
		int bModify;
		for(int i=0;i<beamcuts.length();i++)
			if (beamcuts[i].toolSubType()==_kABCOpenSeatCut)
			{ 
				bModify = true;
				break;
			}
		if (bModify)
		{ 
			Body bdBox(ptCen, vecX, vecY, vecZ, gbDef.solidLength(), gbDef.solidWidth(), gbDef.solidHeight(),0,0,0);
			bdDef.intersectWith(bdBox);
		}		
	}

// order simple housings by size, remove redundant (case D44)
	{
		double dBeamcutVolumes[0];
		Body bodies[0];
		int indices[0];
		for (int i=0;i<tools.length();i++) 
		{ 
			AnalysedBeamCut t = (AnalysedBeamCut)tools[i];
			if (t.toolSubType()==_kABCSimpleHousing)
			{ 
				
				bodies.append(t.cuttingBody());
				Body& bd = bodies[bodies.length()-1];
				dBeamcutVolumes.append(bd.volume());
				indices.append(i);
			}
		}
			
		for (int i=0;i<dBeamcutVolumes.length();i++)
			for (int j=0;j<dBeamcutVolumes.length()-1;j++)
				if (dBeamcutVolumes[j]<dBeamcutVolumes[j+1])
				{ 
					dBeamcutVolumes.swap(j, j + 1);
					indices.swap(j, j + 1);
					bodies.swap(j, j + 1);
				}
		for (int i=bodies.length()-1; i>0 ; i--) 
		{ 
			Body& bd=bodies[i];
			bd.subPart(bodies[i-1]);
			double dDiff = bd.volume();
			if (dDiff<pow(U(1),3))
			{ 
				tools.removeAt(indices[i]);;
				bodies.removeAt(i);
				indices.removeAt(i);
				dBeamcutVolumes.removeAt(i);
			}
			
		}			
	}


	
// report what we have got debug
	if (bDebug)
	{
		reportMessage("\n\n	Tool list: " +tools.length() + " tool(s).");
		int c=0;
		for(int i=0;i<tools.length();i++)
		{
			AnalysedTool tool=tools[i];
			int toolType = toolTypes.find(tool.toolType());
			if (toolType<0)continue;
			
			reportMessage("\n		" + i + " = " + toolTypes[toolType]  + " - " + tool.toolSubType());
			CoordSys cs;
			Vector3d vecSide;
			if (toolType==0)//"AnalysedBeamCut")
			{
				AnalysedBeamCut t = (AnalysedBeamCut)tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=1;
			}
			else if (toolType==1)//"AnalysedHouse")
			{
				AnalysedHouse t = (AnalysedHouse)tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=2;
			}
			else if (toolType==2)//"AnalysedMortise")
			{
				AnalysedMortise t = (AnalysedMortise )tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=3;
			}
			else if (toolType==3)//"AnalysedMortise")
			{
				AnalysedSlot t = (AnalysedSlot )tool;
				cs = t.coordSys();
				vecSide = t.vecSide();
				c=4;
			}			
			//cs.vis(c);
			//vecSide.vis(cs.ptOrg(),i);		
		}
		reportMessage("\n");	
	}

	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String sParentKey = scriptName();	

// set default view directions, default is Front - Side - Top
	Vector3d vecXViews[]={vecX, vecY, vecX};
	Vector3d vecYViews[]={vecY, -vecZ, vecZ};

// Viewport Data: get view data from entCollector submap if set and redefine view directions
	if (viewDatas.length()>0)
	{
		if(bDebug)reportMessage("\n\n	" + viewDatas.length() + " views found in ViewData[]");

		vecXViews.setLength(0);
		vecYViews.setLength(0);
		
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
			if(bDebug)reportMessage("\n		"+ " ID: " + sUserId1  + " vecX: " + cs.vecX()+ " vecY: " + cs.vecY());

		//the first view overrides the internal coordSys of the defining entity
			if(i==0)
			{
				vecX = cs.vecX();
				vecY = cs.vecY();
				vecZ = cs.vecZ();
			}
		
		}
	}
	vecX.vis(ptCen,1); vecY.vis(ptCen,3); vecZ.vis(ptCen,150);
	
// declare three arrays of vectors which store the dimension which have been placed
// initally they are all zero length vecs
	Vector3d vecADims[tools.length()];
	Vector3d vecBDims[tools.length()];
	Vector3d vecCDims[tools.length()];
	//if(bDebug)reportMessage("\n"+ scriptName() + " vecXViews.length(): " + vecXViews.length());

// set test view for debug
	int nTestView=-1;
	if (bDebug)nTestView=(_ThisInst.color()>-1 && _ThisInst.color()<3?_ThisInst.color():-1);
	
// loop views
	for (int v=0; v<vecXViews.length(); v++) 
	{	
	// max 3 views allowed for dimensions
		if (v>2)continue;
		
		if (_bOnDebug && nTestView>-1 && nTestView!=v)
		{
			reportMessage("\nDEBUG: skipping view " + v);
			continue;
		}
			
	// the view	
		Vector3d vecXView = vecXViews[v];vecXView .normalize();
		Vector3d vecYView = vecYViews[v];vecYView .normalize();
		Vector3d vecZView = vecXView.crossProduct(vecYView);	
		//vecXView .vis(_Pt0,1);
		//vecYView .vis(_Pt0,3);
		if(bDebug)reportMessage("\n\n"+ scriptName() + " starting view "+v + " vecXView: " + vecXView + " vecYView: " + vecYView);
				
	// get outline
		Plane pnZ(ptCen ,vecZView);

	// get contour
		PlaneProfile ppContour=bdDef.shadowProfile(pnZ);
		LineSeg segContour=ppContour.extentInDir(vecXView);
		segContour.vis(v);
		Point3d ptsExtremes[] = {segContour.ptStart(), segContour.ptEnd()};

	// get the contour, and add all openings
		PLine plRings[] =ppContour.allRings();;
		int bIsOp[] = ppContour.ringIsOpening();		
		PLine plContour;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plContour.area()<plRings[r].area())
				plContour= plRings[r];	
		
	// get offseted outline
		PLine plOutline, plBox;
		PlaneProfile ppDimOutline = ppContour;
		ppDimOutline.shrink(-U(5));
		plRings=ppDimOutline.allRings();;
		bIsOp = ppDimOutline.ringIsOpening();
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];	
		plOutline.vis(v);
		LineSeg segBox =ppDimOutline.extentInDir(vecXView);
		plBox.createRectangle(segBox,vecXView,vecYView);
		
		
	// a collector of linear and chain requests
		Map mapLinearRequests,mapChainRequests, mapMultiViewRequests;	
		
	// loop tools
		for(int i=0;i<tools.length();i++)
		{
			AnalysedTool tool=tools[i];
			int toolType = toolTypes.find(tool.toolType());
			if (toolType<0)continue;	
			
			String subType = tool.toolSubType();
			
		// check if this is a birdsmouth type
			int nBirdsmouthType = sBirdsmouthTypes.find(subType);	
			int nMultiViewLineType = sMultiViewLineTypes.find(subType);	
			
			
			
			Point3d ptOrg;// = beamcut.ptOrg();
			CoordSys csTool;// = beamcut.coordSys();
			Quader qdr;// = beamcut.quader();
			Vector3d vecSide, vecFree;
			Point3d ptsQIPs[0]; /// quader intersect points
			AnalysedBeamCut beamcut;	AnalysedMortise mortise;AnalysedHouse house;AnalysedSlot slot;
			if (toolType==0){		AnalysedBeamCut t = (AnalysedBeamCut)tool;	beamcut=t;	csTool= t.coordSys();	qdr =t.quader(); ptOrg = qdr.ptOrg();	vecSide = t.vecSide();	ptsQIPs = t.genBeamQuaderIntersectPoints();}
			else if (toolType==1){AnalysedHouse t = (AnalysedHouse)tool;		house=t;	csTool= t.coordSys();	ptOrg = t.ptOrg();	qdr =t.quader();	vecSide = t.vecSide();	ptsQIPs = t.genBeamQuaderIntersectPoints();}
			else if (toolType==2){AnalysedMortise t = (AnalysedMortise)tool;	mortise=t;	csTool= t.coordSys();	ptOrg = t.ptOrg();	qdr =t.quader();	vecSide = t.vecSide();	ptsQIPs = t.genBeamQuaderIntersectPoints();}
			else if (toolType==3){AnalysedSlot t = (AnalysedSlot)tool;			slot=t;		csTool= t.coordSys();	ptOrg = t.ptOrg();	qdr =t.quader();	vecSide = t.vecSide();	ptsQIPs = t.genBeamQuaderIntersectPoints();}

//	
//		// the vecSide fails against beamcut if not a beam
//			if (toolType==0 && !gbDef.bIsKindOf(Beam()))
//			{
//				
//				//beamcut.vecSide().vis(ptOrg, 6);
//				
//				
//				Point3d ptNext = plBox.closestPointTo(ptOrg);
//				ptNext.transformBy(vecZView*vecZView.dotProduct(ptOrg-ptNext));
//				Vector3d vec = ptNext-ptOrg;vec.normalize();
//				if (beamcut.bIsFreeD(vec))
//					vecSide = vec;
//			}

		// adjust vecside if not a beam and not orthogonal to the genbeams coordSys
			vecFree= vecSide;
			

		// for any tenon sub type we consider the vecZ as being the free direction			
			String sTenonSubTypes[] = {_kAMTenonPerpendicular,_kAMTenonSimpleAngled};
			if (sTenonSubTypes.find(subType)>-1)
				vecFree= csTool.vecZ();		
			
			//csTool.vis(4);

		//region reallign qdr and its coordSys. uncertain if this could'nt be done for all subtypes
			int bIsDiagonalBeamcut;
			String sDiagonalTypes[] ={ _kABCBlindBirdsmouth, _kABCOpenDiagonalSeatCut, _kABCHousing, _kABCLapJoint};
			if (sDiagonalTypes.find(subType)>-1)
			{
				Vector3d vecXQ = qdr.vecX();
				Vector3d vecYQ = qdr.vecY();
				Vector3d vecZQ = qdr.vecZ();;
				
				double dX = qdr.dD(vecXQ);
				double dY = qdr.dD(vecYQ);
				double dZ = qdr.dD(vecZQ);
				
			// reallign if X-Axis is aligned with vecZ
				if(vecXQ.isParallelTo(vecZ) || 
					(vecZQ.isPerpendicularTo(vecZ) && subType==_kABCOpenDiagonalSeatCut) ||
					(vecYQ.isPerpendicularTo(vecZ) && subType==_kABCLapJoint))
				{ 
//					vecXQ.vis(qdr.ptOrg(), 1);
//					vecYQ.vis(qdr.ptOrg(), 3);
//					vecZQ.vis(qdr.ptOrg(), 150);
							
				// Y as X-Axis
					if (dY>dZ)
					{
						
					// ensure that free direction points to outside
						if ((beamcut.bIsFreeD(-vecZQ)&& !beamcut.bIsFreeD(vecZQ)) || (beamcut.bIsFreeD(-vecXQ) && !beamcut.bIsFreeD(vecXQ)))
						{ 
							vecZQ *= -1;
							vecXQ *= -1;
						}						
						qdr=Quader(qdr.ptOrg(),vecYQ,vecZQ,vecXQ,dY,dZ,dX,0,0,0 );	
					}
					else
					{
					// ensure that free direction points to outside
						if ((beamcut.bIsFreeD(-vecYQ)&& !beamcut.bIsFreeD(vecYQ)) || (beamcut.bIsFreeD(-vecXQ) && !beamcut.bIsFreeD(vecXQ)))
						{ 
							vecYQ *= -1;
							vecXQ *= -1;
						}
						qdr=Quader(qdr.ptOrg(),-vecZQ,vecYQ,vecXQ,dZ,dY,dX,0,0,0 );
					}
				}
				qdr.vecX().vis(qdr.ptOrg(), 1);
				qdr.vecY().vis(qdr.ptOrg(), 3);
				qdr.vecZ().vis(qdr.ptOrg(), 150);
				bIsDiagonalBeamcut = !qdr.vecY().isPerpendicularTo(vecX) && qdr.vecY().isPerpendicularTo(vecZ);
			}
			//qdr.vis(i);			
		//End reallign qdr and its coordSys. uncertain if this could'nt be done for all subtypes//endregion 


		// set tool coordSys to view - mapping the coordSys vecZ with the view direction
			Vector3d vecXA,vecYA,vecZA;
			Vector3d vecs[] = {csTool.vecX(), csTool.vecY(), csTool.vecZ()};
		//for (-0.7;0.7;1) and (-0.7; - 0.7;1) can be that both have vecD the vector (0;1;1)
		// HSB-11085
			Vector3d vecsPeturbate[0];
			{ 
				Vector3d vec=vecs[0]-.1*dEps * vecs[1] - .1*dEps *vecs[2];
				vec.normalize();
				vecsPeturbate.append(vec);
				Vector3d vec1 = vecs[2].crossProduct(vec);vec1.normalize();
				vecsPeturbate.append(vec1);
				vecsPeturbate.append(vecs[0].crossProduct(vecs[1]));
			}
			for(int j=0;j<vecs.length();j++)
			{	
				if (qdrDef.vecD(vecs[j]).isParallelTo(vecZView) || qdrDef.vecD(vecsPeturbate[j]).isParallelTo(vecZView))
				{
					int x=j-2;	if (x<0)x+=3;
					int y=j-1; 	if (y<0)y+=3;
					vecXA = vecs[x];
					vecYA = vecs[y];
					vecZA = vecs[j];

					break;
				}
			}
	
		//region exclude chain and point and angular requests of any chamfer alike beamcut
			double dChamferDepth,dChamferAngle,dThisChamferLength;
			if(beamcut.bIsValid()) // version 2.5
			{
				dChamferDepth=beamcut.dDepth();
				dChamferAngle = beamcut.dBevel();

				Vector3d vecXQ = qdr.vecX();
				Vector3d vecYQ = qdr.vecY();
				Vector3d vecZQ = qdr.vecZ();

				Body bdBeamcut(ptOrg, vecXQ, vecYQ, vecZQ, qdr.dD(vecXQ), qdr.dD(vecYQ), qdr.dD(vecZQ), 0, 0, 0 );
			// version 2.6: get this chamfer length, this varies from the qdr extents as mutiple beamcuts could overlap
				{
				// get adjusted vecSide
					Vector3d vecSide2 = vecSide;
					if (vecSide2.isPerpendicularTo(vecZ))
					{
						vecSide2 = vecZ;
						if (vecSide2.dotProduct(ptOrg - ptCen) < 0)vecSide2 *= -1;
					}
		
				// get two vecs to test contact face
					Vector3d vec1 = vecZQ, vec2=vecYQ;
					if (vecZQ.isPerpendicularTo(vecZ))	vec1 = vecXQ;
					else if (vecYQ.isPerpendicularTo(vecZ))vec2 = vecXQ;
					
					if (vec1.dotProduct(vecSide2) < 0)vec1 *= -1;
					Plane pn1(ptOrg -vec1 * .5 * qdr.dD(vec1), vec1);
					PlaneProfile pp1= bdReal.extractContactFaceInPlane(pn1, 2*dEps);
					pp1.intersectWith(bdBeamcut.shadowProfile(pn1));	//pp1.vis(111);
					
					if (vec2.dotProduct(vecSide2) < 0)vec2 *= -1;
					Plane pn2(ptOrg -vec2 *.5*qdr.dD(vec2), vec2);
					PlaneProfile pp2= bdReal.extractContactFaceInPlane(pn2, 2*dEps);
					pp2.intersectWith(bdBeamcut.shadowProfile(pn2));	//pp2.vis(211);
					
//					vec1.vis(qdr.ptOrg(), 2);	vec2.vis(qdr.ptOrg(), 4);		vecSide2.vis(qdr.ptOrg(), 6);
//					vecXQ.vis(qdr.ptOrg(), 1);		vecYQ.vis(qdr.ptOrg(), 3);		vecZQ.vis(qdr.ptOrg(), 150);

					Vector3d vecZC=vec1;
					PlaneProfile pp = pp1;
					if (pp1.area() <pp2.area())
					{
						vecZC=vec2;
						pp = pp2;
						
					}
					Vector3d vecXC = vecZC.crossProduct(vecZ);
					Vector3d vecYC = vecXC.crossProduct(-vecZC); vecYC.normalize();	//vecYC.vis(qdr.ptOrg(), 3);
				// get extents of profile
					LineSeg seg = pp.extentInDir(vecXC);
					dThisChamferLength = abs(vecYC.dotProduct(seg.ptStart()-seg.ptEnd()));
				}
			}
			if (subType == _kABCOpenDiagonalSeatCut)
			{ 
				dChamferDepth = qdr.dD(qdr.vecZ());	
				dChamferAngle = beamcut.dAngle();
				if (dChamferAngle > 90)dChamferAngle -= 90;
			}

			if (dChamferLength>0 && abs(dChamferAngle-45)<dEps && dThisChamferLength<=dChamferLength)
			{ 
				//qdr.vis(1);
				if(bDebug)reportMessage("\n	 chamfer beamcut of type " + subType  + " skipped at " + i + " in view " + v);
				
				
			// add text in main view	
				if(v==0)
				{
					String sTxt = T("|Chamfer|");
					
					Vector3d vecChamferDir = qdr.vecX();//csTool.vecZ().isPerpendicularTo(vecZ)?csTool.vecZ():csTool.vecX();
					Vector3d vecChamferPerp = vecChamferDir.crossProduct(-vecZ);
					
				// text offset dependent from view relation as text base is upper left, but alignment adjusted to view
					double dTxtOffset = U(120);
					if(vecChamferPerp.isCodirectionalTo(-vecXView) ||vecChamferPerp.isCodirectionalTo(-vecYView))
						dTxtOffset = U(10);
					
					Point3d ptRef = qdr.ptOrg()+vecChamferPerp*dTxtOffset;
					vecChamferPerp.vis(ptRef, 6);
					if (vecFree.dotProduct(vecZView)>0)
						sTxt+= " " +String().formatUnit(dThisChamferLength,2,0);//beamcut.dDepth()
					else
						sTxt+= " (" +String().formatUnit(dThisChamferLength,2,0) +")";//beamcut.dDepth()

					// append text requests
					DimRequestText drT1(sParentKey, sTxt, ptRef, vecChamferDir, vecChamferPerp);  
					drT1.setShowLeaderLine(false);
					drT1.setStereotype(sStereoChamfer);
					drT1.addAllowedView(vecZView, true);//bAlsoReverseDirection);		
					drT1.vis(i);
					addDimRequest(drT1);	
				}

				
				continue;
			}
				
		//End exclude chain and point and angular requests of any chamfer alike beamcut//endregion 

	

		// correct free direction on non beams
			if (toolType==0 && !gbDef.bIsKindOf(Beam()) && !vecFree.isParallelTo(vecZ) && beamcut.bIsValid())
			{ 
				if (beamcut.bIsFreeD(vecZ)) 
					vecFree = vecZ;
				else if (beamcut.bIsFreeD(-vecZ)) 
					vecFree = -vecZ;
				
				//vecZA.vis(ptOrg,2);
				vecFree.vis(ptOrg,6);
			}

		// exclude tilted (for now)
			int bIsOrtho = vecXA.isPerpendicularTo(vecXView) || vecXA.isPerpendicularTo(vecYView);
			if (!vecZA.isParallelTo(vecZView) && !vecXA.isPerpendicularTo(vecZView))
			{
				if(bDebug)reportMessage("\n	 tilted tool of type " + subType  + " skipped at " + i + " in view " + v);
				continue;
			}	
			//vecXA.vis(beamcut.ptOrg(),1);	vecYA.vis(beamcut.ptOrg(),3);	vecZA.vis(beamcut.ptOrg(),150);	

			
		// face alignment 
			int bStereotypeReverse = nNumStereotypeReverse > 0 && vecFree.dotProduct(vecZ) < 0;
			vecFree.vis(ptOrg,bStereotypeReverse);

		// collect free and locked directions of tools
			Map mapDims, mapDim;
			Vector3d vecDirs[0], vecFrees[0], vecLocks[0];
			Vector3d vecDir;

			if (toolType == 0)// this is an AnalysedBeamCut
			{
				int xy=2;
			// in debug append by tent color	
				if (bDebug)
					xy = tool.toolEnt().color()==1?0:(tool.toolEnt().color()==3?1:2);
				int bIsFreeD;
				vecDir = vecXA;
				if (beamcut.bIsFreeD(vecXA)) bIsFreeD=true;
				else if (beamcut.bIsFreeD(-vecXA)) {bIsFreeD=true;vecDir*=-1;}
				mapDim.setVector3d("vecDir", vecDir);
				mapDim.setInt("isFree", bIsFreeD);
				if (xy==0 || xy==2)mapDims.appendMap("Dim", mapDim);
				//vecDir.vis(ptOrg,1);
				
				vecDir = vecYA;bIsFreeD=false;
				if (beamcut.bIsFreeD(vecYA)) bIsFreeD=true;
				else if (beamcut.bIsFreeD(-vecYA)) {bIsFreeD=true;vecDir*=-1;}			
				mapDim.setVector3d("vecDir", vecDir);
				mapDim.setInt("isFree", bIsFreeD);
				if (xy==1 || xy==2)mapDims.appendMap("Dim", mapDim);
				//vecDir.vis(ptOrg,3);
			}
			else
			{
				int bIsFreeD;
				vecDir = vecXA;			
				if (vecFree.isCodirectionalTo(vecXA))	bIsFreeD=true;
				else if (vecFree.isCodirectionalTo(-vecXA))	{bIsFreeD=true;vecDir*=-1;}
				mapDim.setVector3d("vecDir", vecDir);
				mapDim.setInt("isFree", bIsFreeD);
				mapDims.appendMap("Dim", mapDim);

				vecDir = vecYA;bIsFreeD=false;
				if (vecFree.isCodirectionalTo(vecYA))	bIsFreeD=true;
				else if (vecFree.isCodirectionalTo(-vecYA))	{bIsFreeD=true;vecDir*=-1;}				
				mapDim.setVector3d("vecDir", vecDir);
				mapDim.setInt("isFree", bIsFreeD);
				mapDims.appendMap("Dim", mapDim);
			}

		// map perp vectors, stereotypes and other settings
			Map mapTemp;
			for(int j=0;j<mapDims.length();j++)
			{
				Map mapDim = mapDims.getMap(j);
				int bIsFree = mapDim.getInt("isFree");
				Vector3d vecYDim = mapDim.getVector3d("vecDir");
				Vector3d vecXDim = vecYDim.crossProduct(vecZA);vecXDim.normalize();
				if (vecXDim.isParallelTo(vecXView))vecXDim=vecXView;
				else if (vecXDim.isParallelTo(vecYView))vecXDim=vecYView;		
				//vecXDim.vis(ptOrg,12);			
				mapDim.setVector3d("vecXDim",vecXDim);
				mapDim.setVector3d("vecYDim",vecYDim);					
					
			// get stereotype and other property settings
				String sStereotype = "*";
				int nRefType = nRefDrpX ;
				int nDimType = nDimTypeX;
				int nRequestType = nRequestTypeX; 
				int nAlignment = nAlignmentX;
				Vector3d vec = qdrDef.vecD(vecXDim);

				if (vec.isParallelTo(vecX))
				{
					if (!vecADims[i].bIsZeroLength()) {continue;}
					else vecADims[i]=vecXDim; 
	
					if(nRequestTypeX==3 || bIsFree)
					{
						sStereotype=bStereotypeReverse?(nNumStereotypeReverse>1?sStereotypeReverses[1]:sStereotypeReverses[0]):sStereoDrpX;
						nRefType = nRefDrpX;
					}
					else
					{
						sStereotype=bStereotypeReverse?sStereotypeReverses[0]:sStereoDrcX;
						nRefType = nRefDrcX;
					}
					nAlignment = nAlignmentX;
					nDimType = nDimTypeX;
					nRequestType = nRequestTypeX;
				}
				else if (vec.isParallelTo(vecY))
				{
					if (!vecBDims[i].bIsZeroLength()) {continue;}
					else vecBDims[i]=vecXDim; 
									
					if(nRequestTypeY==3 ||bIsFree)
					{
						sStereotype=bStereotypeReverse?(nNumStereotypeReverse>3?sStereotypeReverses[3]:sStereotypeReverses[0]):sStereoDrpY;
						nRefType = nRefDrpY;
					}
					else
					{
						sStereotype=bStereotypeReverse?(nNumStereotypeReverse>2?sStereotypeReverses[2]:sStereotypeReverses[0]):sStereoDrcY;
						nRefType = nRefDrcY;
					}
					nAlignment = nAlignmentY;
					nDimType = nDimTypeY;
					nRequestType = nRequestTypeY;
				}				
				else if (vec.isParallelTo(vecZ))
				{
					if (!vecCDims[i].bIsZeroLength()) {continue;}
					else vecCDims[i]=vecXDim; 				
				
					if(nRequestTypeZ==3 || bIsFree)
					{
						sStereotype=bStereotypeReverse?(nNumStereotypeReverse>5?sStereotypeReverses[5]:sStereotypeReverses[0]):sStereoDrpZ;
						nRefType = nRefDrpZ;
					}
					else
					{
						sStereotype=bStereotypeReverse?(nNumStereotypeReverse>4?sStereotypeReverses[4]:sStereotypeReverses[0]):sStereoDrcZ;
						nRefType = nRefDrcZ;	
					}
					nAlignment = nAlignmentZ;
					nDimType = nDimTypeZ;
					nRequestType = nRequestTypeZ;	
				}				

				mapDim.setInt("DimType",nDimType );
				mapDim.setInt("RefType",nRefType);
				mapDim.setString("Stereotype",sStereotype);
				mapDim.setInt("RequestType",nRequestType);
				mapDim.setInt("Alignment",nAlignment );
				mapTemp.appendMap("Dim", mapDim);
			}
			mapDims=mapTemp;

						
		// loop mapped requests
			for(int f=0;f<mapDims.length();f++)
			{
				Map mapDim = mapDims.getMap(f);
				int nRequestType= mapDim.getInt("RequestType");//sAlignedDRC ,sAlignedDRC+" + "+sDRP, sDRC,sDRP
				int nRefType= mapDim.getInt("RefType");//sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint
				int nDimType= mapDim.getInt("DimType");//sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint
				int nAlignment =mapDim.getInt("Alignment");//sSide1,sSide2,sClosestSide
				String sStereo = mapDim.getString("Stereotype");
				Vector3d vecXDim = mapDim.getVector3d("vecXDim");
				Vector3d vecYDim = mapDim.getVector3d("vecYDim");
				int bIsFreeD = mapDim.getInt("isFree");
				
				Line lnX(ptCen,vecXDim);
				Line lnY(ptCen,vecYDim);
				//if (v==0)vecXDim .vis(beamcut.ptOrg(),bIsFree);vecYDim .vis(beamcut.ptOrg(),3);vecZA.vis(beamcut.ptOrg(),150);
				
			// potential dimpoints
				Point3d ptsDim[] = {qdr.pointAt(-1,-1,-1),qdr.pointAt(1,1,1)};
				int bOverrideDimType;// a flag if start/end mid etc is not to be used
			
			// collect 3 points for any birdsmouth type	
				if (nBirdsmouthType>-1 && vecSide.isPerpendicularTo(vecZView))
				{
					Point3d pts[0];
					pts = Plane(ptOrg, vecZView).projectPoints(ptsQIPs);
					pts = lnX.orderPoints(pts);
					if (pts.length()>1)
					{
						ptsDim = pts;
						bOverrideDimType=true;
					}
					//for (int p=0;p<pts .length();p++)pts[p].vis(p);
				}	
			// simple house resolving	
				else if (subType ==_kABCSimpleHousing)
				{ 
					Body bdSimp = bdDef;
					bdSimp.intersectWith(beamcut.cuttingBody());
					//bdSimp.vis(3);
					Point3d pts[] = lnX.orderPoints(Plane(ptOrg+vecZView*.5*qdr.dD(vecZView), vecZView).filterClosePoints(bdSimp.allVertices(), dEps));
					for (int p=0;p<pts.length();p++) 
					{ 
						if (p==0 || abs(lnX.vecX().dotProduct(pts[p]-ptsDim[ptsDim.length()-1]))>dEps)
						{
							ptsDim.append(pts[p]);
							//pts[p].vis(p); 
						} 
					}
//					
				}
				else if (subType==_kAMPerpendicular)
				{ 
					Body bdSimp = bdDef;
					bdSimp.intersectWith(mortise.cuttingBody());					//bdSimp.vis(3);
					Point3d ptFace = ptCen + qdrDef.vecD(vecFree) * .5 * qdrDef.dD(vecFree);
					Plane pnFace(ptFace,vecFree);// = qdr.plFaceD(vecDir);
					PlaneProfile ppFace = bdSimp.extractContactFaceInPlane(pnFace, dEps);
					//ppFace.vis(2);
					
				// get width at mid
					LineSeg seg = ppFace.extentInDir(vecXDim);
					LineSeg segs[] = ppFace.splitSegments(LineSeg(seg.ptMid() - vecXDim * U(10e3), seg.ptMid() + vecXDim * U(10e3)), true);
					Point3d pts[0];
					for (int s=0;s<segs.length();s++) 
					{ 
						pts.append(segs[s].ptStart());
						pts.append(segs[s].ptEnd());
					}//next s
					pts = lnX.orderPoints(pts);
				
				// fall back to quader points if nothing found
					if (pts.length()<2)	pts = lnX.orderPoints(ptsQIPs);
				
				// append
					if (pts.length()>1)
					{ 
						ptsDim.setLength(0);
						ptsDim.append(pts.first());
						ptsDim.append(pts.last());
					}					
				}
			// collect extreme points as default
				else
				{
					Point3d pts[] = lnX.orderPoints(ptsQIPs);
					if (pts.length()>1)
					{ 
						ptsDim.append(pts.first());
						ptsDim.append(pts.last());
					}	
				}
				
			// align vecYDim according to the ref settings
				Point3d ptsIntersects[0];
				ptsIntersects= lnY.orderPoints(plContour.intersectPoints(Plane(ptOrg ,vecXDim)));
				// type location
				// start+end = default :sStartPoint,sEndPoint,sClosestPoint
				if (ptsIntersects.length()>0)//&& (nRefType==2 || bIsFreeD)
				{
					double d0 = abs(vecYDim.dotProduct(ptsIntersects[0]-ptOrg));
					double d1 = abs(vecYDim.dotProduct(ptsIntersects[ptsIntersects.length()-1]-ptOrg));

				// alignment set to closest or chain request	
					if (nAlignment==2 || nRequestType!=3)
					{	
						if (d0<d1)vecYDim*=-1;
					}	
				// start
					else if (nAlignment==0)
					{	
						if (!vecYDim.isParallelTo(vecXView) && vecYDim.dotProduct(vecYView)>0)
							vecYDim*=-1;
						else if (!vecYDim.isParallelTo(vecYView) && vecYDim.dotProduct(vecXView)>0)
							vecYDim*=-1;
					}	

				// end	
					else if (nAlignment==1)
					{	
						if (!vecYDim.isParallelTo(vecXView) && vecYDim.dotProduct(vecYView)<0)
							vecYDim*=-1;
						else if (!vecYDim.isParallelTo(vecYView) && vecYDim.dotProduct(vecXView)<0)
							vecYDim*=-1;
					}	
					vecYDim.vis(_Pt0,3);																				
				}	
				
			// project dim points for DimRequestPoints	
			// DEPRECATED 1.4
				if((nMultiViewLineType ==0|| !bIsFreeD) && subType!=_kABCHousing)// nRequestType==3 
					for (int p=0;p<ptsDim.length();p++)
					{
					// project to contour
						Point3d pt=ptsDim[p];
						Point3d pts[] = plContour.intersectPoints(Plane(pt,vecXDim));
						pts= Line(pt,-vecYDim).orderPoints(pts);
						if (pts.length()>0)	pt = pts[0];
						ptsDim[p]=pt;	pt.vis(v);
					}

			// collect reference points and get reference vectors in X and Y	____________________________________ get reference vectors in X and Y	
			// X-REF / Y-REF
				Point3d ptsRefX[0];
				Point3d ptsRefY[0];
				
				//if (bIsOrtho)// || nTypeMode!=0)
				{
					ptsRefX=lnX.orderPoints(ptsExtremes);
					ptsRefY=lnY.orderPoints(ptsExtremes);	
								
				// sStartEndPoint = default :sStartPoint,sEndPoint, sStartEndPoint ,sClosestPoint
				// start
					if (nRefType==0)
					{
						ptsRefX.setLength(1);
						ptsRefY.setLength(1);
					}
				// end
					else if (nRefType==1)
					{
						ptsRefX.swap(0,1);ptsRefX.setLength(1);
						ptsRefY.swap(0,1);ptsRefY.setLength(1);
					}
				//closest
					else if (nRefType==3)
					{
						Point3d pts[0];
						pts = lnX.orderPoints(ptsDim);
						if (pts.length()>0)
						{
							Point3d pt;
							double d1 = abs(vecXDim.dotProduct(pts[0]-ptsRefX[0]));
							double d2 = abs(vecXDim.dotProduct(pts[pts.length()-1]-ptsRefX[ptsRefX.length()-1]));
							pt=(d1<d2)?ptsRefX[0]:ptsRefX[ptsRefX.length()-1];
							ptsRefX.setLength(0);pt.vis(4);
							ptsRefX.append(pt);
						}
						
						pts = lnY.orderPoints(ptsDim);
						if (pts.length()>0)
						{
							Point3d pt;	
							double d1 = abs(vecYDim.dotProduct(pts[0]-ptsRefX[0]));
							double d2 = abs(vecYDim.dotProduct(pts[pts.length()-1]-ptsRefY[ptsRefY.length()-1]));
							pt=(d1<d2)?ptsRefY[0]:ptsRefY[ptsRefY.length()-1];
							ptsRefY.setLength(0);pt.vis(4);
							ptsRefY.append(pt);
						}
					}
				}// end if (bIsOrtho)	
			// get the direction of the reference location to enable proper placement of ChainRequests
				Vector3d vecXRef = -vecXDim;
				if (ptsRefX.length()>0 && vecXDim.dotProduct(ptOrg-ptsRefX[0])<0)
					vecXRef*=-1;	
				Vector3d vecYRef = vecYDim;
				//if (ptsRefY.length()>0 && vecYDim.dotProduct(ptOrg-ptsRefY[0])<0)
					//vecYRef*=-1;	
				//vecXRef.vis(ptsDim[0],1);
				//vecYRef.vis(ptsDim[0],3);
					
			// END get reference vectors in X and Y	____________________________________ get reference vectors in X and Y


			// modify dimpoints due to settings	//{sStartPoint,sMidPoint,sEndPoint, sStartEndPoint ,sClosestPoint};
			// sStartEndPoint = default
			// sStartPoint
				if (bOverrideDimType)
					ptsDim = lnX.orderPoints(ptsDim);	
				else if (nDimType==0) //if (nDimTypeX==1) 
				{
					ptsDim = lnX.orderPoints(ptsDim);	
					ptsDim.setLength(1);
				}
			// center
				else if (nDimType==1) //else if (nDimTypeX==2) 
				{
					Point3d ptCenter;
					ptCenter.setToAverage(ptsDim);
					ptsDim.setLength(1);
					ptsDim[0] = ptCenter;
				}
			// end point
				else if (nDimType==2) //else if (nDimTypeX==3) 
				{
					ptsDim = Line(ptCen,-vecXDim).orderPoints(ptsDim);	
					ptsDim.setLength(1);
				}
			// closest edge
				else if (nDimType==4) //else if (nDimTypeX==4) 
				{		
					Point3d ptDim = ptsDim[0];
					double dMin=U(10e5);
					for (int p=0;p<ptsRefX.length();p++)
					{
						for (int q=0;q<ptsDim.length();q++)
						{
							double d = abs(vecXDim.dotProduct(ptsRefX[p]-ptsDim[q]));
						// a valid point must have an offset to the reference point	
							if (d<dMin && d>dEps)
							{
								dMin = d;
								ptDim=ptsDim[q];	
							}
						}
					}
					ptsDim.setLength(0);
					ptsDim.append(ptDim);					
				}

			// flag to add a DimRquestPoint
				int bAddDRP = (nRequestType==3 || bIsFreeD) || (nRequestType==1 && !bIsFreeD && !bIsOrtho) ;
				int bAddDRC = (nRequestType==0 || nRequestType==2 || (nRequestType==1 && !bIsFreeD));

			// replace by linear request
				if (bOverrideDimType && qdrDef.vecD(vecXDim).isParallelTo(vecSide)&& toolType == 0)//  && !beamcut.bIsFreeD(qdrDef.vecD(vecXDim)))
				{
					bAddDRP=false;
					Vector3d vecDir = qdrDef.vecD(vecXDim);
					
				// assign stereotype. if applicable replace by reverse stereotype definition	
					String s = bStereotypeReverse?sStereotypeReverses[0]:sStereoDrcX;
					if (vecDir.isParallelTo(vecYView))s=bStereotypeReverse?(nNumStereotypeReverse>2?sStereotypeReverses[2]:sStereotypeReverses[0]):sStereoDrcY;
					else if (vecDir.isParallelTo(vecZView))s=bStereotypeReverse?(nNumStereotypeReverse>4?sStereotypeReverses[4]:sStereotypeReverses[0]):sStereoDrcZ;
					
					
					Point3d pts[] = Line(ptOrg, vecSide).orderPoints(ptsDim);
					if (pts.length()>1)pts = Line(pts[0], vecSide).projectPoints(pts);
					if (pts.length()>1)
					{
						Map m;
						m.setVector3d("vecPerpDimLineDir", vecDir.crossProduct(vecZView));
						m.setVector3d("allowedView", vecZView);
						m.setString("strParentKey", sParentKey);
						m.setString("stereotype", s);
						m.setDouble("setMinimumOffsetFromDimLine", U(50));
						m.setPoint3d("pt1", pts[0]);
						m.setPoint3d("pt2", pts[pts.length()-1]);
						mapLinearRequests.appendMap("LinearRequest",m);	
					}
				}

				if (toolType ==0 && beamcut.bIsFreeD(vecXDim) && nMultiViewLineType>-1)
				{
					Map m;
					m.setVector3d("addToView", vecXView);
					m.setVector3d("addFromView", vecZView);
					m.setVector3d("allowedView", vecZView);
					m.setString("strParentKey", sParentKey);
					m.setString("stereotype", sStereoDrcX);
					for(int p=0;p<ptsDim.length();p++)
					{
						m.setPoint3d("ptRef", ptsDim[p]);
						mapMultiViewRequests.appendMap("MultiViewLineRequest",m);	
					}// next p
				}
			// override for diagonal beamcuts housings	
				else if (bIsDiagonalBeamcut)//beamcut.bIsValid() && (subType==_kABCHousing && !bIsFreeD && (!vecYDim.isPerpendicularTo(vecYView))) ||
					//((subType==_kABCOpenDiagonalSeatCut || subType==_kABCBlindBirdsmouth) && !vecYDim.isPerpendicularTo(vecYView)))
				{ 
					bAddDRC = true;
					Vector3d vecProj = qdr.vecD(vecYRef);
					//vecProj.vis(_Pt0, f);
					double dXFlag = 1;
					double dYFlag = 1;
					double dZFlag = 1;
					ptsDim.setLength(0);
					
				// dim x
					
					if (vecProj.isParallelTo(qdr.vecX()))
					{ 
						if (!vecProj.isCodirectionalTo(qdr.vecX()))
							dXFlag = -1;
						ptsDim.append(qdr.pointAt(dXFlag, dYFlag, dZFlag));	
						dYFlag = -1;
						ptsDim.append(qdr.pointAt(dXFlag, dYFlag, dZFlag));	
					}
					
				// dim y
					else if (vecProj.isParallelTo(qdr.vecY()))
					{ 
						if (!vecProj.isCodirectionalTo(qdr.vecY()))
							dYFlag = -1;
						ptsDim.append(qdr.pointAt(dXFlag, dYFlag, dZFlag));	
						dXFlag = -1;
						ptsDim.append(qdr.pointAt(dXFlag, dYFlag, dZFlag));	
					}
//					vecProj.vis(ptsDim[0], 4);
//					vecProj.vis(ptsDim[1], 4);
				}
				
				
				

			//// append ref points and sort
				//if(bAddDRP || !bIsFreeD )//nRequestType==3 || bIsFreeD || bIsOrtho)//
					//ptsDim.append(ptsRefX);
				//ptsDim = lnX.orderPoints(ptsDim);

			// DimRequestPoint   DimRequestPoint     DimRequestPoint   DimRequestPoint   DimRequestPoint   DimRequestPoint   DimRequestPoint   DimRequestPoint   DimRequestPoint									
				if(bAddDRP)
				{
					Vector3d vecDimLineDir = qdrDef.vecD(vecXDim);
					Vector3d vecPerpDimLineDir=qdrDef.vecD(vecYDim);
					
				// assign potential reverse stereotype
					String sThisStereotype = sStereo;
					
				// copy points
					Point3d pts[0];
					pts=ptsDim;

				// make sure no dimpoints are outside of extremes or outside of contour
					if (bIsDiagonalBeamcut && ptsRefX.length()>1)
					{ 
						Line ln(_Pt0, vecDimLineDir);
						pts= ln.orderPoints(pts, dEps);
						ptsRefX= ln.orderPoints(ptsRefX, dEps);
						
						if (pts.length()>1 && ln.vecX().dotProduct(ptsRefX[0]-pts[0])>dEps)
						{
							ln.vecX().vis(pts[0],1);
							pts.removeAt(0);
						}
						if (pts.length()>1 && ln.vecX().dotProduct(ptsRefX[ptsRefX.length()-1]-pts[pts.length()-1])<dEps)
						{
							ln.vecX().vis(pts[pts.length()-1],1);
							pts.removeAt(pts.length()-1);							
						}
						
						for (int p=0;p<pts.length();p++)
						{
							//ppContour.vis(6);
						// project to outline if outside
							if (ppContour.pointInProfile(pts[p])==_kPointOutsideProfile)
							{
								Point3d ptsInt[] = plContour.intersectPoints(Plane(pts[p], lnX.vecX()));
							// take closest
								double dMin = U(10e3);
								Point3d ptNew = pts[p];
								for (int q=0;q<ptsInt.length();q++) 
								{ 
									double d = Vector3d(pts[p]-ptsInt[q]).length();
									if (d<dMin)
									{ 
										dMin = d;
										ptNew= ptsInt[q];
									}
									 
								}
								
								pts[p] = ptNew;
								//pts[p].vis(6);
							}
						}
						
						
					}

					
					pts.append(ptsRefX);
					pts= lnX.orderPoints(pts, dEps);
			
					if(bDebug)reportMessage("\n	View " + v + "\n		DimRequestPoint tool" + i + " with stereotype "+sThisStereotype + " dimType "  + nDimType + " " + pts.length() + " points");
					for (int p=0;p<pts.length();p++)
					{
						Point3d pt=pts[p];

					// create request
						
						//if(bDebug)reportMessage("\n		Point p " +p + " perp " + vecPerpDimLineDir);
						DimRequestPoint dr(sParentKey , pt, vecDimLineDir, vecPerpDimLineDir );//					
						dr.setStereotype(sThisStereotype);//
						dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
						if (p==0)	
						{
							dr.setIsChainDimReferencePoint(true);
							dr.setNodeTextCumm(" ");
						}
						else if (ptsDim.length()<3)		
							dr.setNodeTextCumm(" ");
						else			
							dr.setNodeTextCumm("<>");
						//ptsDim[p].vis(2+p);							
						dr.vis(v+f); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector	
					}	
				}// next direction of dimrequestPoints
			
			//	DimRequestChain         DimRequestChain         DimRequestChain          DimRequestChain          DimRequestChain          DimRequestChain  
				if (bAddDRC)
				{
//				// assign potential reverse stereotype
//					String sThisStereotype = sStereo;
//					if (bStereotypeReverse)
//					{ 
//						sThisStereotype = sStereotypeReverses[0];
//					}
//

				// set location of dimline
					Point3d ptsLocY[] = Line(ptOrg, vecYRef).orderPoints(ptsQIPs);
					if (ptsLocY.length()>0)
					{
						Point3d ptLoc = Line(ptOrg, vecYRef).intersect(Plane(ptsLocY[0],-vecYRef),U(100));ptLoc.vis(40);	
						lnX=Line(ptLoc, vecXDim);
					}

				// project points to location line
				// copy points
					if (!bIsFreeD && bIsOrtho)
						ptsDim .append(ptsRefX);

				
					ptsDim = lnX.orderPoints(lnX.projectPoints(ptsDim));//lnX.vis(72);
					if (ptsDim.length()<2)continue;
					
				// skip any request which would simply dimension the extremes (i.e. kbeamcutHousingThroughout in side view)
					if (ptsDim.length()==2 && abs(vecXDim.dotProduct(ptsDim[0]-ptsExtremes[0]))<dEps && 
						abs(vecXDim.dotProduct(ptsDim[ptsDim.length()-1]-ptsExtremes[ptsExtremes.length()-1]))<dEps)continue;	

					Map m;
					m.setVector3d("allowedView", vecZView);
					m.setVector3d("vecDimLineDir", vecXDim);
					m.setVector3d("vecPerpDimLineDir", vecYRef);
					m.setString("strParentKey", sParentKey);
					m.setString("stereotype", sStereo);
					m.setDouble("setMinimumOffsetFromDimLine", 0);
					m.setPoint3dArray("points", ptsDim);
					mapChainRequests.appendMap("ChainRequest",m);	
				}// next dimrequestChain		
			}// next f of mapDims

		// add angular request if applicable
			if (sStereoAngle != "" && !bIsOrtho)
			{
				Vector3d vecTool = qdr.vecD(vecXView);
				int bPlaceAtCenter = bIsDiagonalBeamcut && !vecTool.isPerpendicularTo(vecYView);
			// get relevant free edge vector	
				Vector3d vecs[]={vecXA, vecYA};	
				Vector3d vecNormal=vecXA;
				if (beamcut.bIsValid())
				{ 
					for (int j=0;j<vecs.length();j++) 
					{
						if (!beamcut.bIsFreeD(vecs[j]))
							vecs[j]*=-1; 
						vecs[j].vis(ptOrg,j);
					}
					
					if (!beamcut.bIsFreeD(-vecs[0]) && beamcut.bIsFreeD(vecs[1]) && beamcut.bIsFreeD(-vecs[1]))
					{ 
						vecNormal=vecs[0];
						vecNormal.vis(ptOrg,1);
					}
					else if (!beamcut.bIsFreeD(-vecs[1]) && beamcut.bIsFreeD(vecs[0]) && beamcut.bIsFreeD(-vecs[0]))
					{ 
						vecNormal=vecs[1];
						vecNormal.vis(ptOrg,2);
					}
				// beamcut has limited freedom
					else
					{ 
						Body bdTest(qdr.ptOrg(), qdr.vecX(), qdr.vecY(), qdr.vecZ(), qdr.dD(qdr.vecX()),qdr.dD(qdr.vecY()),qdr.dD(qdr.vecZ()),0,0,0);
						//bdTest.vis(1);
						Body bdA=bdTest;
						bdA.transformBy(-vecs[0]*qdr.dD(vecs[0])*.5);
						//bdA.vis(1);
						bdA.intersectWith(bdReal);
						Body bdB=bdTest;
						bdB.transformBy(-vecs[1]*qdr.dD(vecs[1])*.5);
						//bdB.vis(2);
						bdB.intersectWith(bdReal);
						
						if (bdA.volume()>bdB.volume())
							vecNormal=vecs[0];	
						else
							vecNormal=vecs[1];	
						
					}
					
					
				}

			// distinguish if vecX2 should be aligned with vecXView or vecYView
				double dX1 = abs(vecXView.dotProduct(ptOrg-ptCen));
				double dY1 = abs(vecYView.dotProduct(ptOrg-ptCen));
				Vector3d vecPerp = vecZ.isPerpendicularTo(vecZView)?vecZ:dX1<dY1?vecXView:vecYView;
				if (vecPerp.dotProduct(vecNormal)<0)
					vecPerp*=-1;
				//vecPerp.vis(ptOrg,6);

				Vector3d vecDir = vecNormal.crossProduct(vecPerp).crossProduct(-vecPerp);
				vecDir.normalize();
				//vecDir.vis(ptOrg,61);


			// test alignment of vecX2, swap vecs if vecX1 is not the normal as if it would be a cut
				Vector3d vecX1 = vecNormal.crossProduct(vecZView);
				if (vecPerp.dotProduct(vecX1)<0)
					vecX1*=-1;
				
				
				
				Vector3d vecX2 = vecPerp;//vecX1.crossProduct(vecYView).crossProduct(-vecYView);
		
				Point3d pts[0];
			// the qdr of the analysed tool appears to be odd if multiple beamcuts are involved
			// get real contact points instead
			// https://hsbcadbvba-my.sharepoint.com/personal/thorsten_huck_hsbcad_com/_layouts/15/guestaccess.aspx?docid=1b37d4db8996346e18fe198d2e7de8c09&authkey=AUDtqTTpQQF0t0sj838x-Lw
				PlaneProfile ppX= bdReal.extractContactFaceInPlane(Plane(ptOrg-vecNormal*.5*qdr.dD(vecNormal), vecNormal), 2*dEps);
				//ppX.vis(7);
				pts= ppX.getGripVertexPoints();//{qdr.pointAt(-1,-1,-1),qdr.pointAt(1,1,1)};
				
				if (pts.length()<1)
				{ 
					reportMessage("\n" + scriptName() + " " + T("|Error collecting contact points|"));
					continue;
				}
				
				pts = Line(ptOrg,qdr.vecD(-vecDir)).orderPoints(pts);
				//qdr.vis(6);

				Point3d ptCenter = pts[0];//pts[pts.length()-1];
//				vecX1.vis(ptCenter,1);
//				vecX2.vis(ptCenter,3);
				//vecN*U(5);
				
				// offset to smaller side
				if (bPlaceAtCenter)
					ptCenter = qdr.pointAt(0,0,0)+qdr.vecD(vecPerp)*(.5*qdr.dD(vecPerp) + U(20));
				
				
			// project to contour
				Point3d ptXLine1 = ptCenter + vecX1*U(50);		
				if(!bPlaceAtCenter)
				{
					Point3d pts[] = plOutline.intersectPoints(Plane(ptXLine1,vecX1.crossProduct(vecZView)));
					pts= Line(ptXLine1,-vecX1).orderPoints(pts);
					if (pts.length()>0)	ptXLine1 = pts[0];
				}
				
				Point3d ptXLine2 = ptCenter + vecX2*U(50);
				if(!bPlaceAtCenter)
				{
					Point3d pts[] = plOutline.intersectPoints(Plane(ptXLine2,vecX2.crossProduct(vecZView)));
					pts= Line(ptXLine2,-vecX2).orderPoints(pts);
					if (pts.length()>0)	ptXLine2 = pts[0];
				}				
				
				Point3d ptOnArc=(ptXLine1+ptXLine2)/2;
				Vector3d vecArcDir = vecX1+vecX2;
				vecArcDir.normalize();
				
				ptOnArc.transformBy(vecArcDir*U(150));

				DimRequestAngular dra(sParentKey, ptCenter, ptXLine1, ptXLine2, ptOnArc); 
				dra.setStereotype(sStereoAngle);
				dra.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView			
//				ptXLine1.vis(2);
//				ptXLine2.vis(2);				
				//dra.vis(v);				
				addDimRequest(dra);
					
				if(bDebug)reportMessage("\n	View " + v + "\n		DimRequestAngular tool" + i + " with stereotype "+sStereoAngle);	
			}		
		}// next i of beamcuts


	// add other requests per view
		if(bDebug)reportMessage("\n	View " + v + " adding DimRequests");	


	// add chain requests
		for(int i=0;i<mapChainRequests.length();i++)
		{
			Map m = mapChainRequests.getMap(i);
			String sStereotypeThis = m.getString("stereotype");
			Point3d ptsDim[] = m.getPoint3dArray("points");

			DimRequestChain drChain(m.getString("strParentKey"), m.getVector3d("vecDimLineDir"), m.getVector3d("vecPerpDimLineDir"), _kDimNone, _kDimNone);				
			for (int p=0;p<ptsDim.length();p++)		{
				if (p==0 || ptsDim.length()<3)
					drChain.addNode(ptsDim[p],"<>" ," ");	
				else
					drChain.addNode(ptsDim[p],"<>" ,"<>");		
			} 

			drChain.setStereotype(sStereotypeThis);
			drChain.setMinimumOffsetFromDimLine(0); 
			drChain.setDeltaOnTop(true);
			drChain.addAllowedView(m.getVector3d("allowedView"), true);//bAlsoReverseDirection);		
			//drChain.vis(v);
				
			addDimRequest(drChain); // append to shop draw engine collector

			if(bDebug)reportMessage("\n		DimRequestChain " + i + " with stereotype "+sStereotypeThis);
			
		}
		
	// add linear requests
		for(int i=0;i<mapLinearRequests.length();i++)
		{
			Map m = mapLinearRequests.getMap(i);
			String sStereotypeThis = m.getString("stereotype");
			DimRequestLinear drl(m.getString("strParentKey"), m.getPoint3d("pt1"), m.getPoint3d("pt2"), m.getVector3d("vecPerpDimLineDir")); 
			drl.setStereotype(sStereotypeThis);
			drl.addAllowedView(m.getVector3d("allowedView"), true);
			drl.setMinimumOffsetFromDimLine(m.getDouble("setMinimumOffsetFromDimLine"));
			drl.vis(i);
			addDimRequest(drl);	
			
			if(bDebug)reportMessage("\n		DimRequestLinear " + i + " with stereotype "+sStereotypeThis);	
		}// next i	

	// add MultiViewLine requests
		for(int i=0;i<mapMultiViewRequests.length();i++)
		{
			Map m = mapMultiViewRequests.getMap(i);
			DimRequestMultiViewLine drMulti(m.getString("strParentKey"), m.getPoint3d("ptRef")); 
			drMulti.setStereotype(m.getString("stereotype"));
			drMulti.addAllowedView(m.getVector3d("allowedView"), true);
			drMulti.addToView(m.getVector3d("addToView"), true);
			drMulti.addFromView(m.getVector3d("addFromView"), true);
			drMulti.vis(i);
			addDimRequest(drMulti);	
			
			if(bDebug)reportMessage("\n		DimRequestMultiViewLine " + i + " with stereotype "+m.getString("stereotype"));	
		}// next i			
				
	}/// next v

	if(bDebug)reportMessage("\n**** " + scriptName() + " done! ****\n");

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
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO" />
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-11085: fix investigation when finding beamcut vector most aligned with view vector" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="3/8/2021 9:34:42 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End