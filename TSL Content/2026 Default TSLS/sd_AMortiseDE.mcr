#Version 8
#BeginDescription
version  value=”2.2” date=”15dec18”> author="thorsten.huck@hsbcad.com
optional stereotype overrides added










#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes any tool of type analyzed mortise
/// creates several dimrequests in dependency of tool subtype and viewing direction
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showOnlyMortiseOffsetY" Lang=en>
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will show the mortise or tenon offsets in two separate dimlines
/// </command>

/// <command name="ShowAllInOneLeft" Lang=en>
/// If the user appends an execution map in the format <command name>;<Off/On> the dimpoints
/// will be collected to a stereotype called 'LeftStart'. i.e.  'ShowAllInOneLeft;1' will enable
/// this option, while 'ShowAllInOneLeft;0' will disable it.
/// As this option can be set on beam level (sd_BmXX)other tools might collect their dimpoints to
/// the same dimline. The result will be dimline which consists of all tooling dimpoints on the left viewing side of the beam.
/// If the option 'DimFromStartEndLength' is enabled two dimlines on the referenced side will be created. The stereotype
/// which is used for the second dimline is called 'EndLeft'.
/// </command>

/// <command name="ShowAllInOneRight" Lang=en>
/// If the user appends an execution map in the format <command name>;<Off/On> the dimpoints
/// will be collected to a stereotype called 'RightStart'. i.e.  ShowAllInOneRight;1' will enable
/// this option, while ShowAllInOneRight;0' will disable it.
/// As this option can be set on beam level (sd_BmXX)other tools might collect their dimpoints to
/// the same dimline. The result will be dimline which consists of all tooling dimpoints on the right viewing side of the beam.
/// If the option 'DimFromStartEndLength' is enabled two dimlines on the referenced side will be created. The stereotype
/// which is used for the second dimline is called 'RightStart'.
/// </command>

/// <command name="DimFromStartEndLength" Lang=en>
/// If the user appends an execution map in the format <command name>;<Length in drawing units> the dimpoints
/// will be collected to two dimlines if the beam length exceeds the value given. 
/// One dimline is collecting the dimension points from the start to the middle of the beam while the second 
/// dimline is collecting the points from the end of the beam to the middle
/// </command>

/// <command name="ShowOffsetMortise" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the offset display can be influenced by the value given:
/// 'showOffsetMortise;0' will display an individual mortise/tenon offset in the corresponding view
/// 'showOffsetMortise;1' will show the mortise or tenon offset near the tool relative to the beam edges in two separate dimlines
/// 'showOffsetMortise;2' will display all mortise/tenon offsets in a dimline at the start or the end of the beam.
/// 'showOffsetMortise;3' will not display any mortise/tenon offset
/// The stereotypes used for this option are called SectionLeft, SectionRight
/// </command>

/// <command name="HideAnglesMortise" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the offset display can be influenced by the value given:
/// 'hideAnglesMortise;0' displays the angle of the tool in the appropriate view
/// 'hideAnglesMortise;1' does not display  the angle of the tool in the appropriate view

/// <command name="ShowInfoSeparate" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the offset display can be influenced by the value given:
/// 'showInfoSeparate;0' will display any appendix text in the regular dimline
/// 'showInfoSeparate;1' will display any appendix text in a separate dimline
/// The stereotypes used for this option are called LeftInfo, RightInfo
/// </command>

/// <command name="JapaneseStyle" Lang=en>
/// If the user appends an execution map in the format <command name>;<Off/On> the dimpoints
/// will be collected in the japanese style. The Japanese style has the following properties:
/// A) A tool collection of mortise, house and dove will only dimenion the dove. If no dove is in the collection the tools
/// will be collected individually.
/// B) The points dimensioned vary from the alignment of the beam in modelspace. Typically a post will collect the upper point
/// of the tool while a horizontal or rising beam will collect the center point.
/// C) If the tool supports Japanese symbol display the display is enabled if the user does not suppress it by the appropriate
/// option
/// This option can also be set on beam level (sd_BmXX) to preset this option for all tools which support this option.
/// </command>

/// <command name="show6Sides">
/// If the user appends the command name to the execution key of the tsl in the ruleset, the collection of the
/// dimpoints will be done for each possible viewing direction. This option should be enabled if you want to show
/// dimensions in more than the default views (front, top, left)
/// If this option is enabled the reverse display of a dimension is turned off. I.e. a contacting beam will then 
/// only be shown if contacting the entity from viewing direction.
/// </command>

/// <command name="setCompassViews">
/// If the user appends the command name to the execution key of the tsl in the ruleset, the main viewing directions
/// will be replaced by the viewing direction which are most aligned with the corresponding side of the beam.
/// The substitution is done in the sequence East = -World X, North = -World Y, West = World X, 
/// South = World Y. If the flag show6Sides is disabled only East and North are displayed.
/// This option apllies only for a beam which axis is parallel to World Z.
/// The stereotypes for these viewing directions are all set to default (*)
/// </command>

/// <command name="setPreferredViewXDim" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the dimpoints of the tool seen along the
/// the axis of the beam will appear 
/// 'setPreferredViewXDim;0' default,view, can vary from tool properties
/// 'setPreferredViewXDim;1' left in side view
/// 'setPreferredViewXDim;2' right in side view
/// 'setPreferredViewXDim;3' on the side most aligned with the tool
/// 'setPreferredViewXDim;4' left in top view
/// 'setPreferredViewXDim;5' right in top view
/// </command>

/// <remark Lang=en>
/// Uses the following Stereotypes: *, Mortise, SectionLeft, optional LeftStart, LeftEnd, RightStart, RightEnd
/// </remark>
/// <version  value=”2.2” date=”15dec18”> author="thorsten.huck@hsbcad.com" optional stereotype overrides added </version>
/// <version  value=”2.1” date=”29june09”></version>

/// History
/// Version 2.1   th@hsbCAD.de   29.06.2009
/// dialog bugfix
/// Version 2.0   th@hsbCAD.de   26.06.2009
/// supports Dialog driven setup of options
/// requires hsbCAD 2009+ or higher
/// Version 1.9   th@hsbCAD.de   06.03.2009
/// various enhancements for japanese shopdrawings

// basics and props
	U(1,"mm");
	double dEps = U(0.1);

	int bReportViews = false;
	int bReportOptions = false;
	
// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}	
//end on insert________________________________________________________________________________

	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"SHOWALLINONELEFT","SHOWALLINONERIGHT", "DIMFROMSTARTENDLENGTH","SHOW6SIDES","SETCOMPASSVIEW",
		"JAPANESESTYLE","showOffsetMortise", "showInfoSeparate","showDepthMortise","hideAnglesMortise","setPreferredViewXDim", "Stereotype1", "Stereotype2"};
	String sCustomMapTypes[] = {"int","int","double","int","int",
		"int","int","int","int","int","int", "string", "string"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sArOnePointAtSeat[] = {T("|two points|"),T("|last point|") + " ," + T("|width appended|"),
			T("|center point|") + " ," + T("|width appended|"),T("|first point|") + " ," + T("|width appended|"),
			T("|last point|"),T("|center point|") ,T("|first point|"), T("|Japanese Style|") + " ," + T("|width appended|"),
			T("|Japanese Style|"), T("|Do not show|")};
		String sArObholz[] = {T("|Do not show|"),T("|plump|"),T("|perpendicular|")};

		String sArOffsetMortise[] = {T("|individual in corresponding view|"),		T("|near tool relative to the beam edges in two separate dimlines|"),
			T("|in a dimline at the start or the end of the beam|"),				T("|do not show|")};

		String sArPreferredViewXDim[] = {T("|Default, can vary from tool properties|"), T("|Side View|") + " " + T("|left|"),T("|Side View|")+" " + T("|right|"),
			T("|Most aligned with tool|"),T("|Top View|")+" "+ T("|left|"),T("|Top View|")+" " + T("|right|")};
		PropString setPreferredViewXDim(10,sArPreferredViewXDim,T("|Preferred Viewing Direction of X-Dimline|"));
		setPreferredViewXDim.setDescription(T("|Sets the preferred side of the dimension in X-Direction of the beam|"));
									
		PropString ShowAllInOneLeft(0,sArNY,T("|Show all in one dimline on left side|"));
		PropString ShowAllInOneRight(1,sArNY,T("|Show all in one dimline on right side|"));
		PropString DimFromStartEndLength(2,"",T("|Add dimensions from Start and End|"));				
		PropString show6Sides(3,sArNY,T("|Show 6 Sides|"));
		PropString setCompassViews(4,sArNY,T("|Show Compass Views|"));		
		PropString JapaneseStyle(5,sArNY,T("|Set Japanese Style|"));										
		PropString showOffsetMortise(6,sArOffsetMortise,T("|Show Offset|"));		
		PropString showInfoSeparate(7,sArNY,T("|Show Info Separate|"));	
		PropString showDepthMortise(8,sArNY,T("|Show Depth|"));		
		PropString hideAnglesMortise(9,sArNY,T("|Hide Angles|"));		
	
		PropString Stereotype1(10,"",T("|Stereotype|") +" 1");	
		PropString Stereotype2(11,"",T("|Stereotype|") +" 2");

		String sAllInOne = T("|As this option can be set on beam level (sd_BmXX)other tools might collect their dimpoints to the same dimline.|") + " " + 
			T("|The result will be dimline which consists of all tooling dimpoints on this side of the beam.|") + " " +
			T("|If the option 'DimFromStartEndLength' is enabled two dimlines on the referenced side will be created.|") + " " + 
			T("|The stereotype which is used for the second dimline is called 'EndLeft' or 'EndRight'|");
		ShowAllInOneLeft.setDescription(T("|The dimpoints will be collected to a stereotype called|") + " LeftStart" +" "+sAllInOne);
		ShowAllInOneRight.setDescription(T("|The dimpoints will be collected to a stereotype called|") + " RightStart"+" "+sAllInOne);
		DimFromStartEndLength.setDescription(T("|One dimline is collecting the dimension points from the start to the middle of the beam while the second 
		 dimline is collecting the points from the end of the beam to the middle|"));
		JapaneseStyle.setDescription(T("|Sets various japanese dimensioning and symbol settings.|"));
		show6Sides.setDescription(T("|The collection of the dimpoints will be done for each possible viewing direction|"));
		setCompassViews.setDescription(T("|The main viewing directions will be replaced by the viewing direction which are most aligned with the corresponding side of the beam.|") + " " + 
			T("|The substitution is done in the sequence East = -World X, North = -World Y, West = World X, South = World Y.|") + " " + 
			T("|If the flag show6Sides is disabled only East and North are displayed. This option applies only for a beam which axis is parallel to World Z.|"));

				
	// find value in _Map, if found, change the property values
		ShowAllInOneLeft.set(sArNY[_Map.getString(sCustomMapSettings[0]).atoi()]);		
		ShowAllInOneRight.set(sArNY[_Map.getString(sCustomMapSettings[1]).atoi()]);			
		DimFromStartEndLength.set(_Map.getString(sCustomMapSettings[2]).atof());	
		show6Sides.set(sArNY[_Map.getString(sCustomMapSettings[3]).atoi()]);	
		setCompassViews.set(sArNY[_Map.getString(sCustomMapSettings[4]).atoi()]);				
		JapaneseStyle.set(sArNY[_Map.getString(sCustomMapSettings[5]).atoi()]);	
		showOffsetMortise.set(sArOffsetMortise[_Map.getString(sCustomMapSettings[6]).atoi()]);	
		showInfoSeparate.set(sArNY[_Map.getString(sCustomMapSettings[7]).atoi()]);			
		showDepthMortise.set(sArNY[_Map.getString(sCustomMapSettings[8]).atoi()]);	
		hideAnglesMortise.set(sArNY[_Map.getString(sCustomMapSettings[9]).atoi()]);				
		setPreferredViewXDim.set(sArPreferredViewXDim[_Map.getString(sCustomMapSettings[10]).atoi()]);	
		
		Stereotype1.set(_Map.getString(sCustomMapSettings[11]));
		Stereotype2.set(_Map.getString(sCustomMapSettings[12]));
				
						
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		// interpret the properties, and fill _Map. don't fill default options to keep ability to control settings by global options
		String setVal;
		int nInd;
		nInd = sArNY.find(ShowAllInOneLeft,0); 	if (nInd>0) _Map.setString(sCustomMapSettings[0],nInd);		
		nInd = sArNY.find(ShowAllInOneRight,0); if (nInd>0) _Map.setString(sCustomMapSettings[1],nInd);				
		if (DimFromStartEndLength.atof()>0)					  _Map.setString(sCustomMapSettings[2],DimFromStartEndLength);		
		nInd = sArNY.find(show6Sides,0);			if (nInd>0) _Map.setString(sCustomMapSettings[3],nInd);	 
		nInd = sArNY.find(setCompassViews,0);	if (nInd>0) _Map.setString(sCustomMapSettings[4],nInd);	
		nInd = sArNY.find(JapaneseStyle,0);		if (nInd>0) _Map.setString(sCustomMapSettings[5],nInd);	
		nInd = sArOffsetMortise.find(showOffsetMortise,0);	if (nInd>0)	_Map.setString(sCustomMapSettings[6],nInd);	
		nInd = sArNY.find(showInfoSeparate,0);	if (nInd>0) _Map.setString(sCustomMapSettings[7],nInd);	
		nInd = sArNY.find(showDepthMortise,0);	if (nInd>0) _Map.setString(sCustomMapSettings[8],nInd);
		nInd = sArNY.find(hideAnglesMortise,0);	if (nInd>0) _Map.setString(sCustomMapSettings[9],nInd);
		nInd = sArPreferredViewXDim.find(setPreferredViewXDim,0);	if (nInd>0) _Map.setString(sCustomMapSettings[10],nInd);
		
		_Map.setString(sCustomMapSettings[11],Stereotype1);
		_Map.setString(sCustomMapSettings[12],Stereotype2);		
		return;
	}


// Compose a _Map from the beam, in case the Tsl is appended to the database.
// The contents of the Map should be equal to the _Map generated by the shopdraw machine.
	if (_ThisInst.handle()!="") { // if handle is not empty, then instance is database resident
		reportMessage("\nRecompose map from beam entity");
		Beam bm = _Beam0;
		AnalysedTool tools[] = bm.analysedTools(_bOnDebug); 
		AnalysedMortise mortises[]= AnalysedMortise().filterToolsOfToolType(tools);
		int nIndClosest = AnalysedMortise().findClosest(mortises,_Pt0);
		// found a close tool. Compose _Map as if it was coming from the shopdraw machine
		if (nIndClosest>=0) 
		{
			Map mpToolList = AnalysedTool().convertToMap(mortises[nIndClosest]);
			_Map.setMap(_kAnalysedTools,mpToolList);
		}
		else {
			reportMessage("\n"+scriptName() + " : No tool found. Instance erased.");
			eraseInstance(); // no appropriate tool found
			return;
		}
		//_kExecuteKey = "";
	}

// get the tools from _Map
	AnalysedTool tools[] = AnalysedTool().convertFromSubMap(_Map,_kAnalysedTools,_bOnDebug); // 2 means verbose reportNotice 
	AnalysedMortise mortises[]= AnalysedMortise().filterToolsOfToolType(tools);
	int nIndClosest = AnalysedMortise ().findClosest(mortises,_Pt0);
	if (nIndClosest<0) {
		reportMessage("\n"+scriptName() +": No tool found. Instance erased.");
		eraseInstance(); // calling eraseInstance will notify that the tool is not consumed.
		return;
	}

// extreme Points
	Point3d ptExtreme[0];

// declare the map of options
	Map mapOption;
	
// get multipage entity and it's possible data
	Map mapGenerator = _Map.getMap("Generation");
	Entity entCollector = mapGenerator.getEntity("entCollector");
	Map mapMultipage;
	if (entCollector.subMapKeys().find("mapMultipage")>=0) 
	{
		mapMultipage = entCollector.subMap("mapMultipage");
		if(mapMultipage.hasPoint3d("ptMin")) ptExtreme.append(mapMultipage.getPoint3d("ptMin"));
		if(mapMultipage.hasPoint3d("ptMax")) ptExtreme.append(mapMultipage.getPoint3d("ptMax"));
		
		// get options from the map of the multipage
		// settings might well be overwritten by the local execute string of this tsl
		mapOption = entCollector.subMap("Options");
	}	


// check if the tsl will be executed in debug mode within the framework execution
	_kExecuteKey.makeUpper();	
	int n;	
	String sArToken[] = {"showIndividualAxisOffset","showOnlyMortiseOffsetY"};
	String sArTokenUpper[0];
	for (int i=0;i<sArToken.length();i++) 
		sArTokenUpper.append(String(sArToken[i]).makeUpper());
		
	while (_kExecuteKey.token(n)!="")
	{
		String sToken = _kExecuteKey.token(n);
		sToken.trimLeft();
		sToken.trimRight();
		sToken.makeUpper();
		if (sToken .find("DEBUG",0)>-1)
			mapOption.setInt("debug",true);
		else if (sArTokenUpper.find(sToken)>-1 && sArTokenUpper[sArTokenUpper.find(sToken)].length() == sToken.length())
			mapOption.setInt(sArToken[sArTokenUpper.find(sToken)],n+1);	
		n++;	
	}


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


// ints
	int nShowAllInOneLeft = mapOption.getInt("SHOWALLINONELEFT");	
	int nShowAllInOneRight = mapOption.getInt("SHOWALLINONERIGHT");
	int nShow6Sides = mapOption.getInt("show6Sides");	
	int nShowOffsetMortise =mapOption.getInt("SHOWOFFSETMORTISE");
	int nShowInfoSeparate =mapOption.getInt("SHOWINFOSEPARATE");
	int nShowDepthMortise =mapOption.getInt("SHOWDEPTHMORTISE");	
	int nHideAnglesMortise =mapOption.getInt("HIDEANGLESMORTISE");	
	int nSetPreferredViewXDim= mapOption.getInt("setPreferredViewXDim");
	
	double dDimFromStartEndLength = mapOption.getDouble("DIMFROMSTARTENDLENGTH");	
	
	String sStereotype1 = mapOption.getString("Stereotype1");
	String sStereotype2 = mapOption.getString("Stereotype2");
	
	
// report all options set
	if (bReportOptions)
		for (int i=0;i<mapOption.length();i++)
		{
			if (mapOption.hasDouble(i)) reportNotice("\n"+scriptName() + ": "+ mapOption.keyAt(i) +": " + mapOption.getDouble(i));
			else if (mapOption.hasInt(i)) reportNotice("\n"+scriptName() + ": "+mapOption.keyAt(i) +": " + mapOption.getInt(i));
			else if (mapOption.hasString(i)) reportNotice("\n"+scriptName() + ": "+mapOption.keyAt(i) +": " + mapOption.getString(i));		
		}	
	

// the tool	
	AnalysedMortise mortise = mortises[nIndClosest];	
	String sToolSubtype = mortise.toolSubType();
	String sToolEntName = mortise.toolEntTypeName().makeUpper();
// collect the vertices of the mortise
	Point3d ptArVertices[] = mortise.genBeamQuaderIntersectPoints();

	
// the manipulated genbeam
	GenBeam gb =mortise.genBeam(); 	
	Beam bm =(Beam)gb;
	Quader qdr = mortise.quader();	
	Point3d ptOrg = mortise.ptOrg();	
	
	Vector3d vxBm,vyBm,vzBm;
	vxBm=bm.vecX();
	vyBm=bm.vecY();
	vzBm=bm.vecZ();
// collect all tools of the this beam
	AnalysedTool toolsThis[]=bm.analysedTools();	
	

// flag the japanese style, test dependencies
	int bJapaneseStyle = mapOption.getInt("japaneseStyle");
	int nJapaneseOrientation; // 0 = not defined, 1 = horizontal, 2 = vertical, 3 = rising
	if (bJapaneseStyle)
	{
		// get the connected beams from the toolent
		ToolEnt tent = mortise.toolEnt();
		Beam bmOther[0],bmTmp[0]; 
		
		// test the tool type
		if (tent.bIsKindOf(TslInst()))
		{	
			TslInst tsl = (TslInst)tent;
			bmTmp.append(tsl.beam());
		}
		else
			bmTmp.append(tent.beam());
		
		for( int i=0;i<bmTmp.length();i++ )
			if (bmTmp[i]!=bm)
				bmOther.append(bmTmp[i]);		
				
		
		// collect the toolents of the others
		Entity entToolOther[0];
		for( int i=0;i<bmOther.length();i++ )
			entToolOther= bmOther[i].eToolsConnected();	

		// find common tools - if a one of the common is of type dove stop execution
		for( int i=0;i<toolsThis.length();i++ )
		{
			//
			if (entToolOther.find(toolsThis[i].toolEnt())>-1)
			{ 
				//reportNotice("\ntooltype i"+i +"  " + toolsThis[i].toolType());
				if (toolsThis[i].toolType()=="AnalysedDove")
				{
					//reportNotice("\nreturning: it is a dove");
					return;
				}	
			}
		}

		if (bm.vecX().isPerpendicularTo(_ZW))
			nJapaneseOrientation	= 1;		
		else if (bm.vecX().isParallelTo(_ZW))
			nJapaneseOrientation	= 2;
		else
			nJapaneseOrientation	= 3;		
	}
	
// possible view directions in length
	Vector3d vArView[0];//	
	vArView.append(-bm.vecY());	
	vArView.append(bm.vecZ());
	int bAlsoReverseDirection = true;

// CoordSys for sectional display
	CoordSys csSection[0];
	csSection.append(CoordSys(bm.ptCen(),vxBm.crossProduct(vzBm),vzBm,-vxBm));
	
// show 6 sides	
	if (mapOption.getInt("show6Sides")>0)
	{
		vArView.append(-vyBm);
		vArView.append(vzBm);	
		csSection.append(CoordSys(bm.ptCen(),-vxBm.crossProduct(vzBm),vzBm,vxBm));
		bAlsoReverseDirection = false;
	}	
	
// show WCS related = compass
	if (mapOption.getInt("setCompassView")>0 && vxBm.isParallelTo(_ZW))
	{
		Vector3d  vAr[] = {-_XW,-_YW,_XW,_YW};
		for (int i=0;i<vArView.length();i++)
		{
			if (i<vAr.length())
			{
				vArView[i] = bm.vecD(vAr[i]);
				//sStereotypes[i] = "*";
			}
		}			
	}

			
// declare view vecs
	Vector3d vxView, vyView, vzView;
	Vector3d vxTool ,vyTool ,vzTool;
	vxTool = mortise.coordSys().vecX();vxTool.vis(mortise.ptOrg(),1);
	vyTool = mortise.coordSys().vecY();vyTool.vis(ptOrg,3);
	vzTool = mortise.coordSys().vecZ();vzTool.vis(ptOrg,150);
			
// subtype cases
	int bAddDepth;// flag if depth is appended to all dimrequests
	int bAddTild;// flag if tild is appended
	int bAddSimpleAngled;// flag if SimpleAngled is appended
	int bAddHeight;
	int bAddWidth;
	int bAddSection;
	int bAddCompoundTxt;
	int bAddXLocation;	
	int bAddCenterLocation;
	
	int bIsTenon;	
	// note: -2 temp as _kAMTilded unclear
	String sArType[] = {_kAMPerpendicular, _kAMRotated, _kAMTilted, _kAM5Axis, _kAMHeadPerpendicular, _kAMHeadSimpleAngled,
		_kAMHeadSimpleAngledTwisted, _kAMHeadSimpleBeveled, _kAMHeadCompound, _kAMTenonPerpendicular, _kAMTenonSimpleAngled, 
		_kAMTenonSimpleAngledTwisted, _kAMTenonSimpleBeveled, _kAMTenonCompound};

	int nType = sArType.find(sToolSubtype);
	if (nType == 0)//_kAMPerpendicular )
	{	
		vxView = bm.vecX();
		vzTool.vis(_Pt0,2);
		//bAddCenterLocation=true;
		bAddDepth = true;
		bAddWidth = true;
		bIsTenon = true;
		bAddXLocation = true;
	}
	else if (nType == 4)//_kAMHeadPerpendicular
	{	
		vxView = bm.vecX();
		vzTool.vis(_Pt0,2);
		//bAddCenterLocation=true;
		bAddDepth = true;
		bAddWidth = true;
		bIsTenon = true;		
		bAddXLocation = true;
	}	
	else if (nType == 5)//_kAMHeadSimpleAngled
	{	
		vxView = bm.vecX();
		bIsTenon = true;		
		bAddDepth=true;	
		bAddTild = true;
//		bAddSimpleAngled= true;
//		bAddHeight = true;	

	}	
	else if (nType == 9)//_kAMTenonPerpendicular
	{
		vxView = bm.vecX();
		//vxView = Line(bm.ptCen(), bm.vecX()).closestPointTo(mortise.ptOnSurface()) - bm.ptCen();
		vxView.normalize();
		bAddDepth=true;
		bAddHeight = true;
		bAddSection=true;
		bIsTenon = true;			
		bAddXLocation = true;		
	}	
	else if (nType == 10)//_kAMTenonSimpleAngled)
	{
		vxView = bm.vecX();
		//vxView = Line(bm.ptCen(), bm.vecX()).closestPointTo(mortise.ptOnSurface()) - bm.ptCen();
		vxView.normalize();
		bAddDepth=true;	
		bAddTild = true;
		bAddSimpleAngled= true;
		bAddHeight = true;
	}	
	else if (nType == 11)//_kAMTenonSimpleAngledTwisted)
	{
		vxView = bm.vecX();
		//		vxView = Line(bm.ptCen(), bm.vecX()).closestPointTo(mortise.ptOnSurface()) - bm.ptCen();
		vxView.normalize();
		vxView = vzTool;	
		bAddDepth=true;	
		bAddTild = true;
		//bAddHeight = true;	
	}
	
	else if (nType == 13)//_kAMTenonCompound )
	{
		vxView = bm.vecX();
		//		vxView = Line(bm.ptCen(), bm.vecX()).closestPointTo(mortise.ptOnSurface()) - bm.ptCen();
		bAddHeight = true;		
		bAddCompoundTxt = true;
	}

	else
	{
		reportNotice("\n" + sToolSubtype + " not defined yet.");
	//	eraseInstance();
		return;			
	}
	
// debug display
	if (_bOnDebug)
	{
		Display dp(-1);
		dp.draw(nType, _Pt0,_XW,_YW,0,0,_kDeviceX);	
	}
	
// override flags if desired
	if (!nShowDepthMortise) bAddDepth=false;	



// set the tool default stereotype as stereotype  or uniform stereotype
	String sStereotype, sStereotypeDefault, sStereotypeUniform="Start";
	sStereotypeDefault = "Mortise";
	sStereotype = sStereotypeDefault ;
	if (sStereotype1.length()>0)
		sStereotype =sStereotype1;
		
	// japanese option
	// if the length exceeds the length given in the option SHOWREVERSEDFROMLENGTH 2 separate dimlines 
	// starting from start and end will be created
	// the stereotypes which are used are formed with <Side><Direction> Side=Left/Right, Direction=Start/End
	int nLocationNearStartEnd=-1;//-1=left, 1=right
 
	if (ptExtreme.length()>0 && abs(vxView.dotProduct(ptExtreme[0]-ptOrg)) > .5*bm.solidLength() && 
		(!bm.vecX().isParallelTo(_ZW) && bJapaneseStyle))
		nLocationNearStartEnd=1;

	
	int bDimFromStartEndLength;
	if(dDimFromStartEndLength > dEps && dDimFromStartEndLength <bm.solidLength())
		bDimFromStartEndLength = true;
	
	if(bDimFromStartEndLength  && ptExtreme.length()>0 && nShowAllInOneLeft)
	{
		if (nLocationNearStartEnd==1 && dDimFromStartEndLength>0)
			sStereotypeUniform="End";				
		else
			sStereotypeUniform="Start";		
	}	

	String sStereotypeOffset = "SectionLeft";
	if (nLocationNearStartEnd==1 && nJapaneseOrientation!=2)
		sStereotypeOffset = "SectionRight";
// override default values of stereotype offset
	if (sStereotype2.length()>0)
		sStereotypeOffset =sStereotype2;	
	
	
	
	
	String strParentKey = String(mortise.ptOnSurface()) + sToolSubtype+vzTool+sStereotypeUniform ; // unique key for the tool
	int nDebugColorCounter = 1;
	
// LOOP VIEWS	
	for (int v = 0; v < vArView.length();v++)
	{
		vzView = vArView[v];
		vyView = vxView.crossProduct(-vzView);
		
	//	declare an array of preferred vecs for x dim
		Vector3d vPrefViewXDim[] = {vyView,vzBm,-vzBm,bm.vecD(vzTool),vyBm,-vyBm};
		
	// preset the dim orientation		
		Vector3d  vxDimline, vyDimline, vzDimline;
		vxDimline = vxView;
		vyDimline = vPrefViewXDim[nSetPreferredViewXDim];	//vyDimline.vis(ptOrg,3);
		// if vyDimline is not perp to vxDimline
		
		vzDimline = vxDimline.crossProduct(vyDimline);
				
		int bAdd;
		// build the stereotype name per side and per start/end
		// override the default stereotype if all dimensions are supposed to show in one dimline
		// RIGHT
		if (!vyDimline.isCodirectionalTo(bm.vecD(vyView))&& nShowAllInOneRight)//&& bDimFromStartEndLength
		{
			sStereotype =	"Right"+sStereotypeUniform;
			//vyDimline=-vyView;				
		}
		// LEFT	
		else if(nShowAllInOneLeft)
		{		
			sStereotype =	"Left"+sStereotypeUniform;			
		}	
		if (sStereotype1.length()>0)sStereotype =sStereotype1;
		
		if (bReportViews) reportNotice("\n"+scriptName()+ " with Stereotype: "+ sStereotype+ " in view " + v + " with preference " + nSetPreferredViewXDim);	

	// dim mortise section
		if (bAddSection && nShowOffsetMortise!=3)// OFFSETDISPLAY=3 means do not show any offset dimension
		{
			if (bReportViews) reportNotice("\n   dim mortise section");
			Vector3d  vxDimline,vyDimline;
			vxDimline=vyView;
			vyDimline=-vxView;	
			
			// force section dim to appear on the side closest to the tool
			// for japanese studs do not modify the loaction
			if (nJapaneseOrientation!=2)
				vyDimline *= -nLocationNearStartEnd;
			else
				vxDimline *=-1;
			Line ln(ptOrg+vzTool* U(200),vyView);
		
			DimRequestChain dr(strParentKey, vxDimline, vyDimline, _kDimPerp, _kDimNone); 
			dr.addNode(ln.closestPointTo(bm.ptCen()-vyView*.5*bm.dD(vyView)));
			dr.addNode(ln.closestPointTo(qdr.pointAt(-1,-1,-1)));
			dr.addNode(ln.closestPointTo(qdr.pointAt(1,1,1)));			
			dr.addNode(ln.closestPointTo(bm.ptCen()+vyView*.5*bm.dD(vyView)));
			dr.addAllowedView(vzView, bAlsoReverseDirection);
			dr.setStereotype(sStereotypeOffset);  
			dr.setMinimumOffsetFromDimLine(0);	
			addDimRequest(dr);		
		}
	// dim X location	
		if (bAddXLocation)//th 26.02.2009  
		{
			if (!vyView.isParallelTo(vyDimline))
				continue;
			
			if (bReportViews) reportNotice("\n   dim X location");
			if (nType==9 )//&& vyTool.isParallelTo(vyView) 
				bAdd=true;//AMTenonPerpendicular
			if ((nType==0 ) || // append AMPerpendicular to any dimline	//&& vzTool.isParallelTo(vzView)
				 (nType==4 && vzTool.isPerpendicularTo(vzView)))// append AMPerpendicularHead to any dimline
				bAdd=true; 
			if (nType==10 && vzTool.isPerpendicularTo(vzView))
				bAdd=true;
			

			Point3d ptDim[0];
			if (ptExtreme.length()<1)
				;
			else if (sStereotype == sStereotypeDefault)
				ptDim.append(ptExtreme);
			else if (nLocationNearStartEnd==-1)// near start
				ptDim.append(ptExtreme[0]);				
			else if (nLocationNearStartEnd==1 && bDimFromStartEndLength) // near end
				ptDim.append(ptExtreme[1]);			
			else
				ptDim.append(ptExtreme[0]);
			
			if (bJapaneseStyle && vzTool.isParallelTo(vxBm))
					ptDim.append(ptExtreme);	
			else if (nJapaneseOrientation == 1 || nJapaneseOrientation == 3)// horizontal or rising
			{
				ptDim.append(qdr.pointAt(0,0,0));
			}
			else if (nJapaneseOrientation == 2)// vertical
			{
				Point3d pt[] = {qdr.pointAt(-1,-1,-1),qdr.pointAt(1,1,1)};
				pt = Line(ptOrg,_ZW).orderPoints(pt);
				ptDim.append(pt[pt.length()-1]);
			}
			else
			{		 
				ptDim.append(qdr.pointAt(-1,-1,-1));
				ptDim.append(qdr.pointAt(1,1,1));
			}
			
			// order and filter dimpoints
			ptDim = Line(ptOrg,vxDimline).orderPoints(ptDim);
			

			for (int p=0;p<ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey, ptDim[p], vxDimline, vyDimline);
				dr.setStereotype(sStereotype);
				if (p==0)
				{
					dr.setIsChainDimReferencePoint(true);
					dr.setNodeTextCumm("");							
				}
				else
					dr.setNodeTextCumm("<>");													
				dr.addAllowedView(vzDimline, bAlsoReverseDirection );
				
				if (bAdd)
				{
					dr.vis(3);
					addDimRequest(dr); 
					if (bReportViews) reportNotice("   ptDim" + p +": " +  ptDim[p]);
				}
			}		
		}
		if (bAddWidth)
		{	
			if (bReportViews) reportNotice("\n   add width");	
			Vector3d  vxDimline,vyDimline;
			vxDimline= vyView;
			vyDimline=-vxView;	
			
			// force section dim to appear on the side closest to the tool
			// for japanese studs do not modify the loaction
			if (nJapaneseOrientation!=2)
				vyDimline *= -nLocationNearStartEnd;
			else
				vxDimline *=-1;			
			
			
			if ((bIsTenon && vzTool.isParallelTo(vzView)) ||
				(nType==4 && vzTool.isPerpendicularTo(vzView)))// append AMPerpendicularHead
			{
				Plane pn(bm.ptCen(), vyView);
				Point3d ptDim[0];
				Point3d ptIntersect[] = mortise.genBeamQuaderIntersectPoints();
				ptIntersect= Line(_Pt0, vyView).orderPoints(ptIntersect);
				ptDim.append(Line(mortise.coordSys().ptOrg(), vyView).intersect(pn,-.5*bm.dD(vyView)));				
				if (ptIntersect.length()>1)
				{
					ptDim.append(ptIntersect[0]);	
					ptDim.append(ptIntersect[ptIntersect.length()-1]);						
				}
				ptDim.append(Line(mortise.coordSys().ptOrg(), vyView).intersect(pn,.5*bm.dD(vyView)));

			// test if mortise has beam size
				int bOk = true;
				if (ptDim.length()>2 && 
					abs(vyView.dotProduct(ptDim[2]-ptDim[1]) - bm.dD(vyView))<dEps)
					bOk=false;

			// the mortise offset can be displayed at the mortise location at the beam end or not to be displayed
			// 0 = individual, 1= individual only offset, 2 = at beam end, 3 = do not show						
			// display the offset indivually
				if (nShowOffsetMortise<2)
				{
					if (bReportViews) reportNotice("nShowOffsetMortise<2");
				// declare the request
					DimRequestChain dr(strParentKey, vxDimline, vyDimline, _kDimPerp, _kDimNone); 
					dr.addAllowedView(vzView, bAlsoReverseDirection ); 
					dr.setMinimumOffsetFromDimLine(0);
					dr.setStereotype(sStereotypeOffset);
	
				// show 2 separate dimlines for the offset
					if (nShowOffsetMortise==1 && bOk)
					{
						if (ptDim.length()>1)
						{
							dr.addNode(ptDim[0]);
							dr.addNode(ptDim[1]);
							addDimRequest(dr);	
						}
						if (ptDim.length()>3)
						{
							DimRequestChain dr2(strParentKey, vxDimline, vyDimline, _kDimPerp, _kDimNone); 
							dr2.addAllowedView(vzView, bAlsoReverseDirection ); 
							dr2.setMinimumOffsetFromDimLine(0);
							dr2.setStereotype(sStereotypeOffset);
							dr2.addNode(ptDim[2]);
							dr2.addNode(ptDim[3]);
							addDimRequest(dr2);	
						}					
					}
				// show just one dimline for mortise location	
					else if (bOk)
					{
						for (int p=0;p<ptDim.length();p++)
							dr.addNode(ptDim[p]);
						addDimRequest(dr);
					}	
				}// END display the offset indivually	
			// display the offset at corresponding beam end
				else if (nShowOffsetMortise ==2 && ptDim.length()>1)
				{
					if (bReportViews) reportNotice("nShowOffsetMortise==2");
					vxDimline=vyView;
					vyDimline=-vxView;
					if (nLocationNearStartEnd==1)// right
						vyDimline=vxView;	
					for (int i=0;i<ptDim.length();i++)
					{
						DimRequestPoint dr(strParentKey, ptDim[i], vxDimline, vyDimline);
						dr.setStereotype(sStereotypeOffset);
						dr.setNodeTextCumm("<>");
						dr.addAllowedView(vzView, bAlsoReverseDirection );
						addDimRequest(dr);
					} 					
				}// END display the offset at corresponding beam end
			}	
		}// END bAddWidth
			
		if (sToolEntName =="HSB_ESHOULDERTENON" && bm.vecD(vzTool).isParallelTo(vyView))
		{
			if (bReportViews) reportNotice("\n   "+sToolEntName );
			Vector3d  vzDimline = vzView;
			int bAlsoReverseDirection=true;
			if (nJapaneseOrientation==3)
			{
				bAlsoReverseDirection=false;
				vzDimline *=-1;
			}
			AnalysedCut aCuts[] = AnalysedCut ().filterToolsOfToolType(toolsThis);
			for (int c=0;c<aCuts.length();c++)
			{
				ToolEnt tentCut = aCuts[c].toolEnt();
				if (tentCut == mortise.toolEnt())
				{	
					vyDimline=bm.vecD(aCuts[c].normal());									
					AnalysedCut cut = aCuts[c];
					if (vyDimline.isCodirectionalTo(vyView))sStereotype="LeftStart";
					else if (!vyDimline.isCodirectionalTo(vyView))sStereotype="RightStart";
					if (sStereotype1.length()>0)sStereotype=sStereotype1;
					Point3d ptDim[0];
					ptDim.append(ptExtreme);
					ptDim.append(cut.ptOrg());
				// append also the opposite edge
					ptDim.append(Line(cut.ptOrg(),vxTool ).intersect(Plane(bm.ptCen(), vyView),-.5*bm.dD(vyView)));
			
					for (int p=0;p<ptDim.length();p++)
					{
						DimRequestPoint dr(strParentKey, ptDim[p], vxDimline, vyDimline);
						dr.setStereotype(sStereotype);
						if (p==0)
							dr.setIsChainDimReferencePoint(true);
						dr.setNodeTextCumm("<>");													
						dr.addAllowedView(vzDimline, bAlsoReverseDirection );
						addDimRequest(dr);
					}
					break;
				}
			}
		}
		
		if ((sToolEntName =="HSB_EKINGPOSTTENON"|| sToolEntName=="HSB_ELOCKEDSHOULDERTENON") && bm.vecD(vzTool).isParallelTo(vyView))
		{
			if (bReportViews) reportNotice("\n   "+sToolEntName );
			Vector3d  vzDimline = vzView;
			int bAlsoReverseDirection=true;
			if (nJapaneseOrientation==3)
			{
				bAlsoReverseDirection=false;
				vzDimline *=-1;
			}
			vyDimline=bm.vecD(-vzTool);
			if (vyDimline.isCodirectionalTo(vyView))sStereotype="LeftStart";
			else if (!vyDimline.isCodirectionalTo(vyView))sStereotype="RightStart";
			if(sStereotype1.length()>0)sStereotype=sStereotype1;
			Point3d ptDim[0];
			ptDim.append(ptExtreme);

			for (int p=0;p<ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey, ptExtreme[p], vxDimline, vyDimline);
				dr.setStereotype(sStereotype);
				if (p==0)
					dr.setIsChainDimReferencePoint(true);
				dr.setNodeTextCumm("<>");													
				dr.addAllowedView(vzDimline, bAlsoReverseDirection );
				addDimRequest(dr);
			}
		}		
		
			
	}// next v view directiong


// flag the viewing sides for rising beams
	if (nJapaneseOrientation==3) bAlsoReverseDirection=false;



// 	depth is appended to all dimrequests
	if (bAddDepth)
	{
		if (bReportViews) reportNotice("\n   bAddDepth");
		for (int v = 0; v < vArView.length();v++)
		{
			vyView = vArView[v];
			vzView = vxView.crossProduct(vyView);
			
			Point3d ptDim[0];
			ptDim.append(qdr.pointAt(1,1,1));
			ptDim.append(qdr.pointAt(-1,-1,-1));
			
			if (bIsTenon  && vyView.isParallelTo(vzTool))
			{
				// compose a dimrequest
				DimRequestChain dr(strParentKey, vzTool, vzTool.crossProduct(-vzView), _kDimPar, _kDimNone); 
				dr.addNode(ptDim[0]);
				dr.addNode(ptDim[1]);
				
				//DimRequestLinear dr(strParentKey, ptDim[0], ptDim[1], vzTool.crossProduct(-vzView));
				dr.addAllowedView(vzView , bAlsoReverseDirection ); 
				dr.setStereotype(sStereotype);
				dr.vis(4); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector						
			}
			// append tenon depth for all head types (if not japanese)
			else if (nType >3 && nType < 9 && v==1 && !bJapaneseStyle)
			{		
			// add tenon depth to any chain			
				for (int p=0;p<ptDim.length();p++)
				{
					DimRequestPoint dr(strParentKey, ptDim[p], vxView, vyView);
					dr.setStereotype(sStereotype);//sStereotype);
					dr.setNodeTextCumm("<>");
					dr.addAllowedView(vzView, bAlsoReverseDirection ); 
					dr.vis(161); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector
				}	
			}
		}
	}

// add the height of the mortise
	if (bAddHeight)
	{
		if (bReportViews) reportNotice("\n   bAddHeight");
		for (int v = 0; v < vArView.length();v++)
		{
			vzView = vArView[v];
			vyView = vxView.crossProduct(vzView);
			
			if (!vzTool.isPerpendicularTo(vzView))continue;
						
			Vector3d vxDimline, vyDimline;
			vyDimline = vzTool;
			vxDimline = vzTool.crossProduct(vzView);

			Vector3d  vzDimline = vzView;
			int bAlsoReverseDirection=true;
			if (nJapaneseOrientation==3)
			{
				bAlsoReverseDirection=false;
				vzDimline *=-1;
			}	

			Plane pn(bm.ptCen(), vyView);
			
			Point3d ptDim[0];
			ptDim.append(mortise.quader().pointAt(-1,-1,-1));
			ptDim.append(mortise.quader().pointAt(1,1,1));
			
			Point3d ptBase = mortise.coordSys().ptOrg()-vzTool*.5*mortise.quader().dD(vzTool);
			ptDim.append(Line(ptBase, vxDimline ).intersect(pn,.5*bm.dD(vxDimline )));
			ptDim.append(Line(ptBase, vxDimline ).intersect(pn,-.5*bm.dD(vxDimline )));		
			
			String sStereotype="SectionLeft";
			if (sStereotype1.length()>0)sStereotype=sStereotype1;
			for (int p = 0; p < ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey,ptDim[p], vxDimline ,vyDimline );
				dr.setStereotype(sStereotype);
				dr.setNodeTextCumm("<>");
				dr.addAllowedView(vzDimline, bAlsoReverseDirection ); 
				dr.vis(v); // visualize for debugging nDebugColorCounter++
				addDimRequest(dr); // append to shop draw engine collector
			}	
			//break;// do only once						
		}		
	}

// add tenon tild in sectional view
	if (bAddTild)
	{
		if (bReportViews) reportNotice("\n   bAddTild");
		Vector3d vxDim, vyDim;
		vxDim = mortise.coordSys().vecX();
		vyDim = mortise.coordSys().vecY();
				
		
		Point3d ptDim[0];
		
		ptDim.append(qdr.pointAt(1,1,0));
		ptDim.append(qdr.pointAt(-1,-1,0));
		
		// compose a dimrequest
		DimRequestLinear dr(strParentKey, ptDim[0] + vyDim*U(50), ptDim[1], vyDim);
		dr.addAllowedView(vzTool, bAlsoReverseDirection ); 
		dr.setStereotype(sStereotype);
		//dr.vis(nDebugColorCounter++); // visualize for debugging 
		addDimRequest(dr); // append to shop draw engine collector			
		
		// compose a dimrequest
		DimRequestLinear dr1(strParentKey, ptDim[0]+ vxDim*U(50), ptDim[1], vxDim);
		dr1.addAllowedView(vzTool, bAlsoReverseDirection ); 
		dr1.setStereotype(sStereotype);
		//dr1.vis(nDebugColorCounter++); // visualize for debugging 
		addDimRequest(dr1); // append to shop draw engine collector
		
		DimRequestText drTxt(strParentKey, mortise.dTwist()+"°", ptOrg + bm.vecZ()*bm.dD(bm.vecZ()), bm.vecY(), bm.vecZ()); 
		drTxt.addAllowedView(vzTool, bAlsoReverseDirection ); 
		//drTxt.vis(nDebugColorCounter++); // visualize for debugging 
		addDimRequest(drTxt); // append to shop draw engine collector

	}
	
// add tenon tild in sectional view
	if (bAddSimpleAngled)
	{
		if (bReportViews) reportNotice("\n   bAddSimpleAngled");
		Vector3d vxDim, vyDim;
		vxDim = mortise.coordSys().vecX();
		vyDim = mortise.coordSys().vecY();

		// loop view directions
		for (int v = 0; v < vArView.length();v++)
		{	
			vzView = vArView[v];
			vyView= vxView.crossProduct(-vzView );//vyView;

			Vector3d  vzDimline = vzView;
			int bAlsoReverseDirection=true;
			if (nJapaneseOrientation==3)
			{
				bAlsoReverseDirection=false;
				vzDimline *=-1;
			}			
			// determine if mortise is angled in this view
			int bAngledView = !qdr.vecD(vyView).isParallelTo(bm.vecD(vyView));
			
			Point3d ptDim[0];
			
			// append mortise depth in angled view
			ptDim = Line(_Pt0, vzTool).orderPoints(ptArVertices);
			if (ptDim.length()>0 && bAngledView)
			{
				DimRequestLinear dr(strParentKey, ptDim[0] + vyDim*U(50), ptDim[ptDim.length()-1], vzTool.crossProduct(vzView));
				dr.addAllowedView(vzDimline, bAlsoReverseDirection ); 
				dr.setStereotype(sStereotype);
				//dr.vis(nDebugColorCounter++); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector	
			}
			
			// add angular
			if (bAngledView && !nHideAnglesMortise)
			{
				Point3d ptCen = ptOrg, pt1,pt2, ptTxt;
				Vector3d vzToolBeam = bm.vecX();
				if (vzTool.dotProduct(vzToolBeam )<0)
					vzToolBeam *=-1;
				
				if(!qdr.vecD(vyView).isPerpendicularTo(bm.vecD(vyView)))
					ptCen = Line(ptOrg-vzTool*.5*mortise.dDepth(),qdr.vecD(vyView)).intersect(Plane(bm.ptCen(),bm.vecD(vyView)),.5*bm.dD(vyView));
			
				// set minimal angular offset
				double dAngularOffset =.5*bm.dD(vyView);
				if (dAngularOffset <U(100))
					dAngularOffset =U(100);
			
				pt1 = ptCen-qdr.vecD(vyView)*U(1);		pt1.vis(1);
				pt2 = ptCen-vzToolBeam *U(1) ;		pt2.vis(2);
				ptTxt = (pt1+pt2)/2;
				Vector3d vTxt = ptTxt-ptCen;	vTxt.normalize();
				ptTxt = ptCen+vTxt*dAngularOffset;	

				DimRequestAngular dr(strParentKey , ptCen, pt1, pt2, ptTxt);
				dr.addAllowedView(vzDimline,bAlsoReverseDirection );//vView
				addDimRequest(dr);	
				
			}
		}// next v viewDirection		
	}	
	
// add angle and bevel of compound	
	if (bAddCompoundTxt)
	{
		if (bReportViews) reportNotice("\n   bAddCompoundTxt");
		// loop view directions
		for (int v = 0; v < vArView.length();v++)
		{	
			vzView = vArView[v];
			vyView = vxView.crossProduct(-vzView );//vyView;
			DimRequestPoint dr(strParentKey, mortise.coordSys().ptOrg(), vxView, vyView);
			dr.setStereotype(sStereotype);//Cut
			dr.setNodeTextCumm("<>" + ": " + "AW: "+String().formatUnit(mortise.dAngle(),2,1) + " " + "MW: "+String().formatUnit(mortise.dBevel(),2,1));
			dr.addAllowedView(vzView,bAlsoReverseDirection );//vView
			dr.vis(nDebugColorCounter++);
			addDimRequest(dr);
		}
	}
		//reportNotice("\n"+mortise.dAngle() + "//" + mortise.dTwist());












#End
#BeginThumbnail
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
!V3,/
`




#End