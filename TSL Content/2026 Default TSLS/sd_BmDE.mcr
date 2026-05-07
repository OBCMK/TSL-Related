#Version 8
#BeginDescription
# Versions:
/// Version 4.5   th@hsbCAD.de   08.06.2010
/// bugfix dim and display contacting beams of EContact
/// NOTE: execute key entries are depreciated and replaced by map functionality

Stereotypes: Birdsmouth, SectionLeft, *





































4.6 24.06.2022 HSB-15846: fix when considering contact beams Author: Marsel Nakuci
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 4
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary>
/// Consumes the beam entity and sets reference points of the shopdrawing, 
/// if existant in dependency of a valley cut. Publishes the extreme points
/// to shopdraw tool tsl's
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showContact">
/// If the user appends an execution map in the format <command name>;<index> 
/// the tsl will collect all beams which have a contact head with the beam
/// and all non parallel beams which are linked by a tsl with the shopdrawed beam and display as well as 
/// dimension the contact outline on the beam.
/// Beams which are connected with a tenon, dovetail etc are considered to have a contact if a 20mm extension
/// of the contacting beams intersects with the shopdrawed beam.
/// 'showContact;0' don't show contact
/// 'showContact;1' show contact
/// </command>

/// <command name="addContactPos">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will collect all beams which have a contact cut
/// with the shopdrawed beam. It will display, dimension and add the posnum of the the contact beam
/// 'addContactPos;1' show posnum as first part of an appendix to the dimpoint
/// <Index> can have values from 1 to 5. It indicates the sequence how multiple postfixes will be concatenated
/// </command>

/// <command name="addContactName">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will collect all beams which have a contact cut
/// with the shopdrawed beam. It will display, dimension and add the name of the the contact beam
/// 'addContactName;1' show the name as first part of an appendix to the dimpoint
/// <Index> can have values from 1 to 5. It indicates the sequence how multiple postfixes will be concatenated
/// </command>

/// <command name="addContactSection">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will collect all beams which have a contact cut
/// with the shopdrawed beam. It will dimension the location of the contact.
/// 'addContactSection;1' show width and height of the connected beam as first part of an appendix to the dimpoint
/// <Index> can have values from 1 to 5. It indicates the sequence how multiple postfixes will be concatenated
/// </command>

/// <command name="drawContactSection">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will collect all beams which have a contact cut
/// with the shopdrawed beam. It will display the section of the the contact beam
/// 'drawContactSection;0' option deactivated
/// 'drawContactSection;1' option activated
/// </command>

/// <command name="addContactZElevation">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will collect all beams of which have a contact cut
/// with the shopdrawed beam. For all plates and tie beams it will display, dimension and add 
/// the z-elevation of the contact beam
/// 'addContactZElevation;1' shows the z-elevation as first part of an appendix to the dimpoint
/// <Index> can have values from 1 to 5. It indicates the sequence how multiple postfixes will be concatenated
/// </command>

/// <command name="addClassicDescription">
/// If the user appends an execution map in the format <command name>;<index> 
/// the tsl will append the classical description of hip and valley rafters to the 
/// the appropriate dimpoint
/// </command>

/// <command name="addContactTslName">
/// If the user appends an execution map in the format <command name>;<index> and has set the option "showContact" 
/// the tsl will append the type value of the submap TSLBOM of a potential linked tsl to the appropriate dimpoint.
/// If the submap does not exist the name of the tsl is taken
/// 'addContactTslName;1' shows the the information as first part of an appendix to the dimpoint
/// <Index> can have values from 1 to 5. It indicates the sequence how multiple postfixes will be concatenated
/// </command>

/// <command name="show6Sides">
/// If the user appends an execution map in the format <command name>;<index>, the collection of the
/// dimpoints will be done for each possible viewing direction. This option should be enabled if you want to show
/// dimensions in more than the default views (front, top, left)
/// If this option is enabled the reverse display of a dimension is turned off. I.e. a contacting beam will then 
/// only be shown if contacting the entity from viewing direction.
/// 'show6Sides;0' option deactivated
/// 'show6Sides;1' option activated
/// </command>

/// <command name="setCompassViews">
/// If the user appends an execution map in the format <command name>;<index>,, the main viewing directions
/// will be replaced by the viewing direction which are most aligned with the corresponding side of the beam.
/// The substitution is done in the sequence East = World X, North = World Y, West = negative World X, 
/// South = negative World Y. If the flag show6Sides is disabled only East and North are displayed.
/// This option apllies only for a beam which axis is parallel to World Z.
/// The stereotypes for these viewing directions are all set to default (*)
/// 'setCompassViews;0' option deactivated
/// 'setCompassViews;1' option activated
/// </command>

/// <command name="suppressSectionDimlines">
/// If the user appends an execution map in the format <command name>;<index>,, the sectional view
/// will be discharged from showing dimlines. Nevertheless, other display options such as connecting tsl's will be executed.
/// 'suppressSectionDimlines;0' option deactivated
/// 'suppressSectionDimlines;1' option activated
/// </command>

/// <command name="suppressRoofPitchDegrees">
/// If the user appends an execution map in the format <command name>;<index>,, the roof pitch in degrees
/// will not be shown for any rafter type (valley rafter, hip rafter, hidden rafter, rafter, valley board)
/// 'suppressRoofPitchDegrees;0' option deactivated
/// 'suppressRoofPitchDegrees;1' option activated
/// </command>

/// <command name="addContactTslNameInSection">
/// If the user appends an execution map in the format <command name>;<index>,, 
/// the tsl will append the type value of the submap TSLBOM of a potential linked tsl to the appropriate dimpoint.
/// If the submap does not exist, the name of the tsl is taken
/// In case multiple view directions are defined (negative and positive beam axis as viewing directions) the 
/// contacting tsl's are filtered in the range of the half length of the beam seen from viewing side.
/// </command>

/// <command name="addTslRoofPitch" Lang=en>
/// If the user appends an execution map in the format <command name>;<index>,
/// the tsl will append the roof pitch derived from a possible tsl which has a link to a roofplane. The first 
/// roofplane found will be taken to show the pitch and it will be shown in the view which is parallel to the roofplane x-axis
/// </command

/// <command name="StereotypeTsl">
/// If the user appends an execution map in the format StereotypeTsl;<Stereotype> 
/// the corresponding dimpoints will be collected in the 
/// designated stereotype dimline. If no stereotype is given the dimpoints will be collected in any dimline
/// (Stereotype "*"). Note: You need to append the stereotype name in the ruleset of the multipage
/// </command>

/// <command name="swapXDirection" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the display can be influenced by the value given:
/// 'swapXDirection;0' dimensions along the X-axis are referenced from start to end
/// 'swapXDirection;1' dimensions along the X-axis are referenced from end to start
/// This option affects all tool tsl's as well.
/// </command>

/// <remark>
/// Multiple entries of command names are to be separated by a semikoln ';'. The sequence of the command names
/// determines the sequence of the additional strings at the dimpoint
/// </remark>

/// <remark>
/// Uses the following Stereotypes: Birdsmouth, SectionLeft, SectionRight
/// </remark>

/// <remark>
/// The localization translation map should contain the abbreviation of "height" and "width"
/// for the strings "Height (abbreviate)" and "Width (abbreviate)" 
/// </remark>

/// History
/// #Versions:
// 4.6 24.06.2022 HSB-15846: fix when considering contact beams Author: Marsel Nakuci
/// Version 4.5   th@hsbCAD.de   08.06.2010
/// bugfix dim and display contacting beams of EContact
/// Version 4.4   th@hsbCAD.de   06.07.2010
/// debug report off
/// Version 4.3   th@hsbCAD.de   06.07.2010
/// contact display behaviour bugfixed
/// Version 4.2   th@hsbCAD.de   27.07.2009
/// Dialog driven setup enhanced, only values different from default will shown as _Map entry
/// NOTE: execute key entries are depreciated and replaced by map functionality
/// Version 4.1   th@hsbCAD.de   09.06.2009
/// supports Dialog driven setup of options
/// uses default stereotype (*) if not set to classicalDescription (german speaking localisations)
/// Version 4.0   th@hsbCAD.de   27.05.2009
/// the tsl dependent roof pitch is now displayed along the beam axis. one need to modify the viewport 
/// placeholders to ensure visibility
/// Version 3.9   th@hsbCAD.de   24.03.2009
/// Version 3.8   th@hsbCAD.de   24.03.2009
/// small angles of a roof pitch display are suppressed
/// Version 3.8   th@hsbCAD.de   24.03.2009
/// Version 3.7   th@hsbCAD.de   18.03.2009
/// new option swapXDirection: one can alter the direction of the chain dimension along the x-axis
/// Version 3.6   th@hsbCAD.de   14.02.2009
/// Section dimension for half logs corrected
/// Version 3.5   th@hsbCAD.de   12.01.2009
/// The pitch symbol is now displayed below the hip/valley rafter to avoid dimline collision with a 
/// perpendicular chain dimension



// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	
	int bReportViews = false;
	int bReportOptions = false;	

// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeTsl","swapXDirection", "showContact","drawContactSection","addContactSection",
	"addContactName","addContactPos","addClassicDescription","addContactZElevation","addContactTslName",
		"addContactTslNameInSection","suppressSectionDimlines", "show6Sides","setCompassViews","addTslRoofPitch",
		"suppressRoofPitchDegrees"};
	String sCustomMapTypes[] = {"string","int","int","int","int","int","int","int","int","int","int","int","int","int","int","int"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sArPreferredViewXDim[] = {T("|Default|"),T("|left in side view|"),T("|right in side view|"),T("|on the side most aligned with the tool|"),T("|left in top view|"),T("|right in top view|")};		
		String sArAppendixSequence[] = {T("|do not show|"), T("|Appendix|") + " 1", T("|Appendix|") + " 2", T("|Appendix|") + " 3", T("|Appendix|") + " 4", T("|Appendix|") + " 5"};

		PropString StereotypeTsl(0,"",sCustomMapSettings[0]);
		PropString swapXDirection(1,sArNY,sCustomMapSettings[1]);
		PropString showContact(2,sArNY,T("|show contacting beams|"));
		PropString drawContactSection(3,sArNY,T("|draw section of contacting beams|"));		
		PropString addContactSection(4,sArNY,T("|add dimensions of contacting section|"));	
		PropString addContactName(5,sArAppendixSequence,T("|show contacting name|"));				
		PropString addContactPos(6,sArAppendixSequence,T("|show contacting posnum|"));
		PropString addClassicDescription(7,sArAppendixSequence,T("|show classic german description|"));		
		PropString addContactZElevation(8,sArAppendixSequence,T("|show Z-elevation of contacting beam|"));				
		PropString addContactTslName(9,sArAppendixSequence,T("|show tsl name of contact|"));	
		PropString addContactTslNameInSection(10,sArNY,T("|show tsl name of contact in section|"));
		PropString suppressSectionDimlines(11,sArNY,T("|suppress dimlines in section|"));
		PropString show6Sides(12,sArNY,T("|Show 6 Sides|"));
		PropString setCompassViews(13,sArNY,T("|Show Compass Views|"));		
		PropString addTslRoofPitch(14,sArNY,T("|add TSL roof pitch|"));		
		PropString suppressRoofPitchDegrees(15,sArNY,T("|suppress roof pitch|"));				
																
		StereotypeTsl.setDescription(T("|In conjunction with the option 'showContact' the given value will be used as stereotype for all tsl's collected from contacting beams.|"));
		swapXDirection.setDescription(T("|This option swaps the reading direction of the X-dimension between Left->Right (Default) and Right->Left|"));				
		show6Sides.setDescription(T("|The collection of the dimpoints will be done for each possible viewing direction|"));	
	
									
	// find value in _Map, if found, change the property values
		StereotypeTsl.set(_Map.getString(sCustomMapSettings[0]));
		swapXDirection.set(sArNY[_Map.getString(sCustomMapSettings[1]).atoi()]);
		showContact.set(sArNY[_Map.getString(sCustomMapSettings[2]).atoi()]);
		drawContactSection.set(sArNY[_Map.getString(sCustomMapSettings[3]).atoi()]);
		addContactSection.set(sArNY[_Map.getString(sCustomMapSettings[4]).atoi()]);
		addContactName.set(sArAppendixSequence[_Map.getString(sCustomMapSettings[5]).atoi()]);			
		addContactPos.set(sArAppendixSequence[_Map.getString(sCustomMapSettings[6]).atoi()]);
		addClassicDescription.set(sArAppendixSequence[_Map.getString(sCustomMapSettings[7]).atoi()]);
		addContactZElevation.set(sArAppendixSequence[_Map.getString(sCustomMapSettings[8]).atoi()]);
		addContactTslName.set(sArAppendixSequence[_Map.getString(sCustomMapSettings[9]).atoi()]);
		addContactTslNameInSection.set(sArNY[_Map.getString(sCustomMapSettings[10]).atoi()]);
		suppressSectionDimlines.set(sArNY[_Map.getString(sCustomMapSettings[11]).atoi()]);
		show6Sides.set(sArNY[_Map.getString(sCustomMapSettings[12]).atoi()]);
		setCompassViews.set(sArNY[_Map.getString(sCustomMapSettings[13]).atoi()]);																														
		addTslRoofPitch.set(sArNY[_Map.getString(sCustomMapSettings[14]).atoi()]);
		suppressRoofPitchDegrees.set(sArNY[_Map.getString(sCustomMapSettings[15]).atoi()])	;

		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		// interpret the properties, and fill _Map. don't fill default options to keep ability to control settings by global options 		
		int nInd;

		if (StereotypeTsl != "")								_Map.setString(sCustomMapSettings[0],StereotypeTsl);
		nInd = sArNY.find(swapXDirection,0); 				if (nInd>0)  _Map.setString(sCustomMapSettings[1],nInd);
		nInd = sArNY.find(showContact,0); 					if (nInd>0)  _Map.setString(sCustomMapSettings[2],nInd);
		nInd = sArNY.find(drawContactSection,0); 			if (nInd>0)  _Map.setString(sCustomMapSettings[3],nInd);
		nInd = sArNY.find(addContactSection,0); 				if (nInd>0)  _Map.setString(sCustomMapSettings[4],nInd);		
		nInd = sArAppendixSequence.find(addContactName,0);	if (nInd>0)  _Map.setString(sCustomMapSettings[5],nInd);		
		nInd = sArAppendixSequence.find(addContactPos,0); 	if (nInd>0)  _Map.setString(sCustomMapSettings[6],nInd);
		nInd = sArAppendixSequence.find(addClassicDescription,0); 	if (nInd>0)  _Map.setString(sCustomMapSettings[7],nInd);
		nInd = sArAppendixSequence.find(addContactZElevation,0); 	if (nInd>0)  _Map.setString(sCustomMapSettings[8],nInd);
		nInd = sArAppendixSequence.find(addContactTslName,0);		 	if (nInd>0)  _Map.setString(sCustomMapSettings[9],nInd);
		nInd = sArNY.find(addContactTslNameInSection,0); 				if (nInd>0)  _Map.setString(sCustomMapSettings[10],nInd);
		nInd = sArNY.find(suppressSectionDimlines,0); 					if (nInd>0)  _Map.setString(sCustomMapSettings[11],nInd);
		nInd = sArNY.find(show6Sides,0); 						if (nInd>0)  _Map.setString(sCustomMapSettings[12],nInd);
		nInd = sArNY.find(setCompassViews,0); 				if (nInd>0)  _Map.setString(sCustomMapSettings[13],nInd);
		nInd = sArNY.find(addTslRoofPitch,0); 				if (nInd>0)  _Map.setString(sCustomMapSettings[14],nInd);
		nInd = sArNY.find(suppressRoofPitchDegrees,0); 	if (nInd>0)  _Map.setString(sCustomMapSettings[15],nInd);
						
		return;
	}

	Beam bm= _Beam0; // would be valid if added to a beam in the drawing
	if (!bm.bIsValid() && _Entity.length()>0)
		bm= (Beam)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
	else
		_kExecuteKey = "show6Sides";	
		
	if (!bm.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No beam found. !Instance erased.|"));
		eraseInstance();
		return;
	}

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());
	//reportMessage("\n"+scriptName() +": " + T("|DimRequests with key|") + ": "+strParentKey);

// the bm coordsys (aligned for hip and valley rafters for aligned projected views
	Vector3d vxBm,vyBm,vzBm;
	vxBm = bm.vecX();
	vyBm = bm.vecY();
	vzBm = bm.vecZ();	
	if ((!vxBm.isPerpendicularTo(_ZW) && !vxBm.isPerpendicularTo(_XW) && vxBm.dotProduct(_ZW)<0 &&
	 (bm.type()==_kHipRafter || bm.type()==_kValleyRafter)) || vxBm.isCodirectionalTo(-_ZW))
	{
		vxBm*=-1;
		vyBm*=-1;	
	}	
	vxBm.vis(_Pt0,2);vyBm.vis(_Pt0,3);vzBm.vis(_Pt0,150);							
	Point3d ptCen = bm.ptCenSolid();
	double dLenSolid = bm.solidLength();
	
	int nDebugColorCounter = 1;

// check if the tsl will be executed in debug mode within the framework execution
	_kExecuteKey.makeUpper();	
	Map mapOption;
	/*int n;	
	String sArToken[] = {"showContact","addContactPos","addContactName","addContactSection","addContactZElevation",
		"addContactTslName","addClassicDescription","addTslRoofPitch","show6Sides","addContactTslNameInSection",
		"suppressSectionDimlines", "setCompassViews","drawContactSection", "suppressRoofPitchDegrees"};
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
	}		*/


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

// report all options set
	if (bReportOptions)
	{
		reportNotice("\nOptions of "+scriptName() + ":");
		for (int i=0;i<mapOption.length();i++)
		{
			if (mapOption.hasDouble(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getDouble(i));
			else if (mapOption.hasInt(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getInt(i));
			else if (mapOption.hasString(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getString(i));		
		}	
		reportNotice("\n");
	}	

// collect all tsl's which need to be excluded from contact dimensioning
	String sExcludeContactTsl[0],sExcludeContactTslName[0];
	for (int i = 0;i<_Map.length();i++)
	{
		if (_Map.keyAt(i).makeUpper()=="EXCLUDECONTACTTSL" && _Map.hasString(i))
			sExcludeContactTsl.append(_Map.getString(i).makeUpper());
		else if (_Map.keyAt(i).makeUpper()=="EXCLUDECONTACTTSLNAME" && _Map.hasString(i))
			sExcludeContactTslName.append(_Map.getString(i).makeUpper());			
	}

// ints
	int nSwapXDirection= mapOption.getInt("swapXDirection");	


// collect some specific tools of this beam
	AnalysedTool tools[] = bm.analysedTools(_bOnDebug); // 2 means verbose reportNotice 
	// find a potential valley line
	AnalysedDoubleCut adcCuts[] = AnalysedDoubleCut ().filterToolsOfToolType(tools,_kADCValley);	
	// find potential perpendicular cuts
	AnalysedCut acCuts[] = AnalysedCut ().filterToolsOfToolType(tools,_kACHip);

	//for (int i = 0;i<acCuts.length();i++)
	//	acCuts[i].normal().vis(bm.ptCen()+bm.vecX()*U(100),6);//acCuts[i].ptOrg()

// declare a map for the multipage and store values throughout this script to it
	Map mapMultipage;
	
// the ref points for this beam
	Point3d ptMin, ptMax, ptExtremeY[0],ptExtremeZ[0];

// collect valley points
	Point3d ptValley[0];
	int bTreatAsHipValley;
	if (adcCuts.length() >0)// valley found
	{
		ptValley = adcCuts[0].bodyPointsAlongLine();
		ptValley = Line(bm.ptCen(),vxBm).orderPoints(ptValley);		
		// test if valley cut is parallel to beam faces
		if (!(adcCuts[0].vecN1().isParallelTo(bm.vecD(adcCuts[0].vecN1())) && 
			adcCuts[0].vecN2().isParallelTo(bm.vecD(adcCuts[0].vecN2()))))
		{
			bTreatAsHipValley=true;
		}
	}
// collect possible hip points
	Point3d ptHip[0];
	if (acCuts.length() >1)// hip found
	{
		Point3d pt1[0], pt2[0];
		pt1 = acCuts[0].bodyPointsInPlane();
		pt2 = acCuts[1].bodyPointsInPlane();	
		for (int p=0; p<pt1.length(); p++)
			for (int q=0; q<pt2.length(); q++)
				if (Vector3d(pt1[p]-pt2[q]).length() <= dEps)
				{
					ptHip.append(pt1[p]);	
					//pt1[p].vis(1);
				}
		
		// sorting direction
		Vector3d  vxSort = vxBm;
		if (!vxSort.isParallelTo(_ZW) && vxBm.dotProduct(_ZW)<0)
			vxSort*=-1;		
		ptHip= Line(bm.ptCen(),vxSort).orderPoints(ptHip);
		if (ptHip.length()>1)
			bTreatAsHipValley=true;		
	}

// dimine vectors
	Vector3d  vDimLineDir,vPerpDimLineDir;
		
// possible view directions in length
	Vector3d vArView[] = {vyBm, -vzBm};//
	String sStereotypes[]={"*","*"};	
	int bAlsoReverseDirection = true;

// override
	if (mapOption.getInt("addClassicDescription")>0)
		sStereotypes[0] = "Birdsmouth";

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
		sStereotypes.append("*");
		sStereotypes.append("*");	
	}	
	
// show WCS related = compass
	if (mapOption.getInt("setCompassViews")>0 && vxBm.isParallelTo(_ZW))
	{
		Vector3d  vAr[] = {_XW,_YW,-_XW,-_YW};
		for (int i=0;i<vArView.length();i++)
		{
			if (i<vAr.length())
			{
				vArView[i] = bm.vecD(vAr[i]);
				sStereotypes[i] = "*";
			}
		}			
	}	

	Vector3d vxView,vyView,vzView;
	vxView = vxBm;
		
// loop view directions
	int nSwapSide=1;
	for (int v=0; v<vArView.length(); v++) 
	{
		Vector3d vzView = -vArView[v];
		Vector3d vyView = vxView.crossProduct(-vzView);
		vxView.vis(ptCen  + vxBm * 2 * v * U(100), v);
		vyView.vis(ptCen  + vxBm * 2 * v * U(100), v);
		vzView.vis(ptCen  + vxBm * 2 * v * U(100), 150);	
		
	// compose DimRequests, beam with valleycut
		if((ptValley.length() >1 || ptHip.length() >1) && bTreatAsHipValley)
		{
			if (bReportViews) reportNotice("\n" + scriptName() + " compose DimRequests, beam with valleycut");
			if (bReportViews) reportNotice("\n  viewing vecs are \n       x:" + vxView + "\n       y:" + vyView + "\n       z:" +vzView);
			// dimrequests in beamlength
			String sTxt[0], sTxtName;
			if (mapOption.getInt("addClassicDescription")>0)
			{			
				sTxt.append(T("|Anreißpunkt Traufe|"));	
				sTxt.append(T("|Anreißpunkt First|"));
			}		
			Point3d ptDim[0];
			if (ptValley.length()>0)
				ptDim = ptValley;
			else
				ptDim = ptHip;				
						
			for (int p=0; p<2; p++)
			{
				DimRequestPoint dr(strParentKey, ptDim[p], vxView, vyView);//
				dr.setStereotype(sStereotypes[v]);
				dr.addAllowedView(vzView , bAlsoReverseDirection );
				if (p==0)	dr.setIsChainDimReferencePoint(true);	
				if (sTxt.length()>0)	
					dr.setNodeTextCumm("<>" + ": " + sTxt[p]);
				else
					dr.setNodeTextCumm("<>");
				//dr.vis(v);
				addDimRequest(dr);
			}		
			ptMin = ptDim [0];
			ptMax = ptDim [1];	
			if (nSwapXDirection==1)
			{
				Point3d pt=ptMin;
				ptMin=ptMax;
				ptMax = pt;
			}
		}		
		// beam without valley cut
		// if on 3 sides show only in side view, if show on 6 sides show in every view
		else if (v==0 || mapOption.getInt("show6Sides")>0)
		{
			ptMin = ptCen-vxBm*.5*bm.solidLength();		//ptMin.vis(7);
			ptMax = ptCen+vxBm*(.5*bm.solidLength());	//ptMax.vis(8);

			if (nSwapXDirection==1)
			{
				Point3d pt=ptMin;
				ptMin=ptMax;
				ptMax = pt;
			}

			DimRequestPoint dr(strParentKey, ptMin, vxView, vyView);//
			dr.addAllowedView(vzView , bAlsoReverseDirection ); 
			dr.setStereotype(sStereotypes[v]);//); 			
			dr.setIsChainDimReferencePoint(true);
			//dr.setNodeTextCumm("<>");				
			addDimRequest(dr);

			dr =DimRequestPoint  (strParentKey, ptMax, vxView, vyView);//
			dr.setStereotype(sStereotypes[v]);//sStereotypes[v]);
			//dr.vis(v);	
			dr.addAllowedView(vzView , bAlsoReverseDirection ); 
			dr.setNodeTextCumm("<>");
			addDimRequest(dr);
		}
		nSwapSide*=-1;
	}// next v viewDirection		
		
// loop view directions section__________________________________________________________________________Section
	if(mapOption.getInt("suppressSectionDimlines")<1)
		for (int v=0; v<csSection.length(); v++) 
		{
			Vector3d vxView = csSection[v].vecX(); vxView.vis(_Pt0,1);
			Vector3d vyView = csSection[v].vecY();
			Vector3d vzView = csSection[v].vecZ();			
			
			Point3d ptDim[0];
			ptDim.append(ptCen - .5*(bm.vecX()*dLenSolid + bm.vecY()*bm.solidWidth() + bm.vecZ()*bm.solidHeight()));
			ptDim.append(ptCen + .5*(bm.vecX()*dLenSolid + bm.vecY()*bm.solidWidth() + bm.vecZ()*bm.solidHeight()));
	
			
		// use the stereotype SectionLeft for dimension which should appear at the left side of the section	
			// horizontal
			vDimLineDir=vxView;
			vPerpDimLineDir=vyView;
			for (int hv = 0; hv < 2;hv++)
			{
				for (int p = 0; p < ptDim.length();p++)
				{
					//ptDim[p].vis(p);
					DimRequestPoint drHor(strParentKey , ptDim[p], vDimLineDir,vPerpDimLineDir);
					drHor.setStereotype("SectionLeft");//
					drHor.setNodeTextCumm("<>");	
					drHor.addAllowedView(vzView,bAlsoReverseDirection );
					addDimRequest(drHor);					
				}
				// vertical
				vDimLineDir=vyView;
				vPerpDimLineDir=-vxView;
			}
			
		// use the stereotype to display at side of the section
			if (bTreatAsHipValley)
			{
				PlaneProfile ppSection = bm.realBody().shadowProfile(Plane(_Pt0,vzView));
				ppSection.vis(2);
				Vector3d vn[0];
				if (ptValley.length()>0)
				{
					// collect normals
					vn.append(adcCuts[0].vecN1());
					vn.append(adcCuts[0].vecN2());				
					// collect potential different valley heights
	
					Point3d ptLR[0];
					for (int p=0;p<vn.length();p++)
					{
						Vector3d vySide = vzView.crossProduct(vn[p]);
						Point3d pt1,pt2,ptCenAngular,ptTxt;
						ptCenAngular= adcCuts[0].ptOrg();
						pt1=ptCenAngular +vzView.crossProduct(vn[p])*U(1);
						if (adcCuts[0].toolSubType() == _kADCValley && ppSection.pointInProfile(pt1)!=_kPointOnRing)
							vySide *=-1;
						else if (ppSection.pointInProfile(pt1)==_kPointOutsideProfile)
							vySide *=-1;		
						ptDim.append(Line(adcCuts[0].ptOrg(),vySide).intersect(Plane(bm.ptCen(),bm.vecD(vySide)),.5*bm.dD(vySide)));
			
						double dAngularOffset =bm.dD(vySide);
						if (dAngularOffset <U(100))
							dAngularOffset =U(100);
		
						pt1 = ptCenAngular +vySide*U(1);						//pt1.vis(1);
						pt2 = ptCenAngular +bm.vecD(vySide)*U(1) ;			//pt2.vis(2);
						ptTxt = (pt1+pt2)/2;
						Vector3d vTxt = ptTxt-ptCenAngular;	vTxt.normalize();
						ptTxt = ptCenAngular +vTxt*dAngularOffset;
						
						DimRequestAngular dr(strParentKey , ptCenAngular , pt1, pt2, ptTxt);
						dr.addAllowedView(vzView,bAlsoReverseDirection);//vView
						addDimRequest(dr);
					}
					ptDim.append(ptValley[0]);
				}
				else if (ptHip.length()>0)
				{
					Vector3d vSide = bm.vecD(acCuts[0].normal()+acCuts[1].normal());
					Point3d ptOnCut[0];
					Vector3d vSort;
					// side 1
					ptOnCut = acCuts[0].bodyPointsInPlane();
					for (int p=0;p<2;p++)
					{
						vSort = acCuts[p].normal().crossProduct(vSide).crossProduct(-vSide);
						vSort.normalize();
						ptOnCut = Line(ptHip[0],-vSort).orderPoints(ptOnCut);
						//vSort.vis(ptOnCut[0],v+3);
						ptDim.append(ptOnCut[0]);
						// side 2
						ptOnCut = acCuts[1].bodyPointsInPlane();	
					}		
					ptDim.append(ptHip[0]);
				}
			
				// horizontal
				vDimLineDir=vxView;
				vPerpDimLineDir=-vyView;
				for (int hv = 0; hv < 2;hv++)
				{
					for (int p = 0; p < ptDim.length();p++)
					{
						//ptDim[p].vis(p);
						DimRequestPoint drHor(strParentKey , ptDim[p], vDimLineDir,vPerpDimLineDir);
						drHor.setStereotype("SectionLeft");//
						drHor.setNodeTextCumm("<>");	
						drHor.addAllowedView(vzView,bAlsoReverseDirection );
						addDimRequest(drHor);					
					}
					// vertical
					vDimLineDir=-vyView;
					vPerpDimLineDir=vxView;
				}			
			}// end if bTreatAsHipValley
		}// next v viewDirection
// end loop view directions section___________________________________________________________________End Section

// add the pitch in degrees to all hip and valley rafters
	int nRafterTypes[] = {_kValleyRafter, _kHipRafter, _kRafter, _kValleyBoard,_kHiddenRafter};
	if (mapOption.getInt("suppressRoofPitchDegrees")<1 &&((!vxBm.isParallelTo(_ZW) || !vxBm.isPerpendicularTo(_ZW)) && 
		(nRafterTypes.find(bm.type())>-1)))
	{
		Vector3d vzView= vyBm;
		Vector3d vxN = vxBm.crossProduct(_ZW).crossProduct(-_ZW);
		vxN.normalize();
		
		double dOffset = 2*bm.dD(vzBm);
		if (dOffset < U(400)) dOffset = U(400);
		Point3d ptEdge = bm.ptCen()-vzBm*dOffset ;
		Point3d ptOtherEdge = ptEdge - vxN * U(300);
		Point3d ptSameEdge = ptEdge -vxBm * U(300);

		// suppress very small angles
		double dAngle = vxN.angleTo(vxBm);
		if (abs(dAngle>dEps))
		{
			// compose pline
			DimRequestPLine drpl1(strParentKey, PLine(ptEdge,ptSameEdge +vxBm*U(50)), 16);
			drpl1.addAllowedView(vzView, bAlsoReverseDirection );  
			addDimRequest(drpl1);
			DimRequestPLine drpl2(strParentKey, PLine(ptEdge,ptOtherEdge +vxN*U(50)), 16);
			drpl2.addAllowedView(vzView, bAlsoReverseDirection );  
			addDimRequest(drpl2);
						
			DimRequestAngular dr(strParentKey, ptEdge, ptSameEdge, ptOtherEdge, 0.5*(ptSameEdge +ptOtherEdge ));
			dr.addAllowedView(vzView,bAlsoReverseDirection );
			addDimRequest(dr);
		}
	}

// collect etools
	Entity entTool[] = bm.eToolsConnected();

// show possible roof pitch dependencies, based on ERoofPlane Entities stored in the tsl.entity()
	if(mapOption.getInt("addTslRoofPitch")>0)
	{
		int bBreak;
		// collect beams from etool
		for( int i=0;i<entTool.length();i++ )
		{
		   Entity ent = entTool[i];
		   TslInst tsl = (TslInst)ent;
			if(!tsl.bIsValid()) continue;

			Entity entTsl[] = tsl.entity();
			for( int e=0;e<entTsl.length();e++ )
			{
				if (!entTsl[e].bIsKindOf(ERoofPlane())) continue;
				
				ERoofPlane erp = (ERoofPlane)entTsl[e];
				CoordSys csErp = erp.coordSys();
				// loop view directions
				for (int v=0; v<vArView.length(); v++) 
				{
					Vector3d vzView = -vArView[v];
					Vector3d vyView = vxView.crossProduct(-vzView);
					if (vzView.isParallelTo(csErp.vecX()))
					{
						Point3d ptCen, pt1,pt2, ptTxt;
						ptCen = bm.ptCen();
						if (!vxBm.isPerpendicularTo(csErp.vecZ()))
							ptCen	= Line(bm.ptCen(),vxBm).intersect(Plane(csErp.ptOrg(),csErp.vecZ()),U(300));
						Vector3d vyErpN = csErp.vecY().crossProduct(_ZW).crossProduct(-_ZW);
						double dRoofAngle = vyErpN.angleTo(csErp.vecY());
						pt1 = ptCen+vxView*U(300);
						pt2 = pt1;
						CoordSys csRot; csRot.setToRotation(dRoofAngle,vzView,ptCen);
						pt2.transformBy(csRot);

						ptTxt = (pt1+pt2)/2;
						Vector3d vTxt = ptTxt-ptCen;	vTxt.normalize();
						ptTxt = ptCen+vTxt*U(300);
						
						// compose the pline
						DimRequestPLine drpl(strParentKey, PLine(pt2,ptCen,pt1), 16);
						drpl.addAllowedView(vzView, bAlsoReverseDirection );  
						addDimRequest(drpl);
								
						DimRequestAngular dr(strParentKey, ptCen, pt1, pt2, ptTxt);
						dr.addAllowedView(vzView,bAlsoReverseDirection );
						addDimRequest(dr);
						
						bBreak= true;
						break;
					}// end if csEp.vecX parallel
					if (bBreak) break;
				}// next v	
				if (bBreak) break;			
			}// // next e entTsl
			if (bBreak) break;
		}// next i entTool
	}// end roof pitch
	
		
// show beams which have a contact head connected by a tool
	if(mapOption.getInt("showContact"))
	{
		Beam bmContact[0], bmOther[0],bmOtherTsl[0], bmContactFemale[0];
		
	// collect beams from etool
		for( int i=0;i<entTool.length();i++ )

		{
			//reportNotice("\neTool: " + i + " type " + entTool[i].typeDxfName());
		   Entity ent = entTool[i];
		   TslInst tsl = (TslInst)ent;
		   	   
			if( tsl.bIsValid()&& sExcludeContactTsl.find(tsl.scriptName().makeUpper())<0)
			{
				bmOtherTsl.append(tsl.beam());
			}
			else if (!tsl.bIsValid())
			{
				
				ToolEnt tent = (ToolEnt)ent;
				if (tent.bIsValid())
				{
	       		bmOther.append(tent.beam());
					//reportNotice("\n   ehas" + tent.beam().length());
				}
			}
		}

	// filter beams which make a contact head
	// create an extended body on both ends
		//bmContact= bm.filterBeamsContactCut(bmOther);
		// the filterTConnection did not give any result, filter with dummy bodies at end
		for( int i=0;i<bmOther.length();i++ )
		{
			//Body bdEnd(bmOther[i].ptCenSolid() + .5 * bmOther[i].vecX()*bmOther[i].solidLength(), bmOther[i].vecX(),bmOther[i].vecY(),bmOther[i].vecZ(),U(40),bmOther[i].dW(),bmOther[i].dH(),0,0,0);
			//bdEnd.addPart(Body(bmOther[i].ptCenSolid() - .5 * bmOther[i].vecX()*bmOther[i].solidLength(), bmOther[i].vecX(),bmOther[i].vecY(),bmOther[i].vecZ(),U(40),bmOther[i].dW(),bmOther[i].dH(),0,0,0));	
			Body bdEnd = bmOther[i].realBody();
			CoordSys csStretch;
			csStretch.setToAlignCoordSys(bmOther[i].ptCenSolid(), bmOther[i].vecX(),bmOther[i].vecY(),bmOther[i].vecZ(),
				bmOther[i].ptCenSolid(), bmOther[i].vecX()*(bmOther[i].solidLength()+U(40))/bmOther[i].solidLength(),bmOther[i].vecY(),bmOther[i].vecZ());
			bdEnd.transformBy(csStretch);
			if (bm.envelopeBody().hasIntersection(bdEnd))
			{
				//reportNotice("\nadding " + bmOther[i].posnum());
				bmContact.append(bmOther[i]);		
			}
		
		}	
		for( int i=0;i<bmOtherTsl.length();i++ )
		{
			if(!bmOtherTsl[i].vecX().isParallelTo(bm.vecX()))	
				bmContact.append(bmOtherTsl[i]);	
		}
		

	
	// loop view directions
		for (int v=0; v<vArView.length(); v++) 
		{	

			Vector3d vzView = vArView[v];vzView.normalize();
			Vector3d vxView = vxBm;
			Vector3d vyView = vxView.crossProduct(vzView);	

		// show each contact in view	
			for( int i=0;i<bmContact.length();i++)
			{
				Beam bmThis = bmContact[i];
				Vector3d vxThis = bmThis.vecX();
				Vector3d vyThis = bmThis.vecY();
				Vector3d vzThis = bmThis.vecZ();
				
				//reportNotice("\n\nreporting beam " + bmThis.posnum()); 
				
				int nColor = bmThis.color();
				//Plane pn = bm.findPlaneContactCut(bmContact[i]);
				Vector3d vxContact = bmThis.vecX();
				if (vxThis.isParallelTo(bm.vecX())) continue;
				Point3d ptTmp = Line(bmThis.ptCen(),vxContact).intersect(Plane(bm.ptCen(),bm.vecD(vxContact)),0);
				if (vxContact.dotProduct(ptTmp-bmThis.ptCen())<0)
					vxContact *=-1;
								
				Plane pn(bm.ptCen()-bm.quader().vecD(vxContact)*.5*bm.quader().dD(vxContact),bm.quader().vecD(vxContact));
				Plane pn2(bm.ptCen()-bm.quader().vecD(-vxContact)*.5*bm.quader().dD(-vxContact),bm.quader().vecD(-vxContact));
				
				// test if the start or endpoint of the contacting beam is within the range of the beam
				Point3d ptStart = bmThis.ptCenSolid()-vxThis*.5*bmThis.solidLength();
				Point3d ptEnd = bmThis.ptCenSolid()+vxThis*.5*bmThis.solidLength();
				PlaneProfile ppY = bm.envelopeBody().shadowProfile(Plane(_Pt0,vyView));
				PlaneProfile ppZ = bm.envelopeBody().shadowProfile(Plane(_Pt0,vzView));
				ppY.shrink(-dEps);
			// HSB-15846: comment out
//				if (!(ppY.pointInProfile(ptStart)==_kPointInProfile || ppY.pointInProfile(ptEnd)==_kPointInProfile))
//					continue;
					
				//if (!pn.normal().isCodirectionalTo(vzView))//
				//{
				//	reportNotice("\ncontinue at iv " + i + v);
				//	continue;
				//}
				
				// contacts do not change posnum, so mirrored beams can have same posnum but different contacts
				// -> this feature can not be added
				//else if (!pn.normal().isCodirectionalTo(vzView))
				//	nColor = 254;
					
			// get the shape of the contacting beam		
				PlaneProfile pp = bmThis.realBody().shadowProfile(Plane(pn.ptOrg(), bmThis.vecX()));
			// HSB-15846 planeprofile from 2 sides	
				PlaneProfile _pp(Plane(pn.ptOrg(), vzView));
				_pp.unionWith(pp);
				PlaneProfile pp2 = bmThis.realBody().shadowProfile(Plane(pn2.ptOrg(), bmThis.vecX()));
				_pp.unionWith(pp2);
				PlaneProfile ppIntersect = ppZ;
			// HSB-15846 two beams dont intersect
				if(!ppIntersect.intersectWith(_pp))continue
//				PLine pl[] = _pp.allRings();
				PLine pl[] = pp.allRings();
				pp = PlaneProfile(CoordSys(pn.ptOrg(), vxView,vyView,vzView));
			// draw each contact ring	
				for (int r=0;r<pl.length();r++)
				{
					pl[r].projectPointsToPlane(pn, vxContact);//bmThis.vecX());
//					pl[r].projectPointsToPlane(pn, vzView);//bmThis.vecX());
					DimRequestPLine dr(strParentKey,pl[r],nColor);
					dr.addAllowedView(vzView, bAlsoReverseDirection );  
					// draw the request if toggled
					if (mapOption.getInt("drawContactSection")>0 && !bm.quader().vecD(vxContact).isPerpendicularTo(vzView))
						addDimRequest(dr);	
				// recompose the planeprofile for dimensioning	
					pp.joinRing(pl[r],_kAdd);				
				}
				
			// plane on the surface of the beam
				Plane pnSurface(bm.ptCen()+.5*bm.vecD(vyView)*bm.dD(vyView),bm.vecD(vyView));	
				LineSeg ls = pp.extentInDir(bmThis.vecD(vyView));		
				Point3d ptDim[] = {ls.ptStart(),ls.ptEnd()};
			
			// declare the _X0 vector of the tsl
				Vector3d vxTsl;
			
			// build the postfix string
				String sTxtPostFix;
				String sTxtPostFixSection;
				int nCounter=1;
				for (int n=0; n<5;n++){
				for (int m=0; m<5;m++)//mapOption.length()
				{
					String sKey = sCustomMapSettings[m+5].makeUpper();
					if (!mapOption.hasInt(sKey)) continue;
					int nIndex = mapOption.getInt(sKey);
					//reportNotice("\nm/n:" + m +"/" + n+  " adding now Key: "+sKey + " index=" + nIndex + " counter " + nCounter+ sCustomMapSettings[6]);
				// add pos num
					if (sKey == sCustomMapSettings[6].makeUpper() && nIndex==nCounter)
					{
						//reportNotice("\ntry adding Key: "+sKey);
						sTxtPostFix =sTxtPostFix + bmThis.posnum() + " ";
						break;
					}
				// add name		
					else if (sKey == sCustomMapSettings[5].makeUpper() && nIndex==nCounter)
					{
						sTxtPostFix =sTxtPostFix +  bmThis.name()+ " ";
						break;
					}						
				// add section		
					else if (sKey == sCustomMapSettings[4].makeUpper() && nIndex==nCounter)	
					{
						sTxtPostFix=sTxtPostFix+T("|Height (abbreviate)|") + "x" + T("|Width (abbreviate)|")+ " " 
							+bmThis.dH() + "x" + bmThis.dW()+ " ";
						break;	
					}
				// add z elevation	
					else if (sKey == sCustomMapSettings[8].makeUpper() && nIndex==nCounter)	
					{
						int nValidTypes[] = {_kTopPlate,_kMidPlate,_kRidge,_kTieBeam,_kBeam};// plates and tie beam are considered to be valid
						if (bmThis.vecX().isPerpendicularTo(_ZW) &&
							nValidTypes.find(bmThis.type())>-1)
						{
							double dHeight = _ZW.dotProduct(bmThis.ptCen()-_PtW);
							sTxtPostFix=sTxtPostFix+T("|Height (abbreviate)|")+ " " + (String)dHeight+ " ";
							break;
						}
					}
				// add the type of the tsl (if existant) or name to the dimpoint
					else if (sKey == sCustomMapSettings[9].makeUpper() && nIndex==nCounter)
					{
						//reportNotice("\ntry adding Key: "+sKey);
						// evaluate which tsl is linked to both beams
						Entity entToolContact[] = bmThis.eToolsConnected();
						for( int t=0;t<entToolContact.length();t++ )
						{
						   TslInst tslContact = (TslInst)entToolContact[t];
							if( tslContact.bIsValid() && entTool.find(entToolContact[t])>-1 &&
								 sExcludeContactTslName.find(tslContact.scriptName().makeUpper())<0 &&
								 sExcludeContactTsl.find(tslContact.scriptName().makeUpper())<0)
							{
								String s = tslContact.map().getMap("TSLBOM").getString("Type");
								if (s.length()<1) s = tslContact.scriptName();
								sTxtPostFix=sTxtPostFix+s+ " ";	
								//reportNotice("..."+tslContact.scriptName()+ " " + sTxtPostFix + " added");
								break;	
							}	
						}
					}
				// add the type of the tsl (if existant) or name to the dimpoint
					else if (sKey == "addContactTslNameInSection".makeUpper() && nIndex>0)	
					{
						//reportNotice("\nadding Key: "+sKey);
						// evaluate which tsl is linked to both beams
						Entity entToolContact[] = bmThis.eToolsConnected();
						for( int t=0;t<entToolContact.length();t++ )
						{
						   TslInst tslContact = (TslInst)entToolContact[t];
							if( tslContact.bIsValid() && entTool.find(entToolContact[t])>-1 &&
								 sExcludeContactTslName.find(tslContact.scriptName().makeUpper())<0 &&
								 sExcludeContactTsl.find(tslContact.scriptName().makeUpper())<0)
							{
								String s = tslContact.map().getMap("TSLBOM").getString("Type");
								if (s.length()<1) s = tslContact.scriptName();
								sTxtPostFixSection=s;	
								vxTsl=tslContact.coordSys().vecX();
								break;	
							}		
						}
					}
				}// next m
				nCounter++;
				}// next n
				
											
			// add the point in viewX direction of contact					
				ptDim = Line(_Pt0,-vxView).orderPoints(ptDim);			
				if(ptDim.length()>0)
				{
					Vector3d  vProject = pn.vecY();
					if (vProject.isPerpendicularTo(pnSurface.normal()))	vProject = pn.vecX();
					
					if(bm.quader().vecD(vxContact).isPerpendicularTo(vzView))
						continue;
					
					if (Line(ptDim[0], vProject).hasIntersection(pnSurface))
					{
						//ptDim[0] = Line(ptDim[0], vProject).intersect(pnSurface,0);
						;//ptDim.setLength(1);
					}
					
					// add min max to it
					ptDim.append(ptMin);
					ptDim.append(ptMax);
					ptDim = Line(_Pt0,-vxView).orderPoints(ptDim);		
					
					for (int p=0; p<ptDim.length(); p++)
					{ 
						DimRequestPoint dr(strParentKey, ptDim[p], vxView, vyView);
						
						if (mapOption.hasString("StereotypeTsl"))
							dr.setStereotype(mapOption.getString("StereotypeTsl")); // add to the given stereotype chain dimension
						else
							dr.setStereotype("*"); // add to any chain dimension in the same direction					
						dr.addAllowedView(vzView, bAlsoReverseDirection );
						if (sTxtPostFix.length()>0 && p==0)
							dr.setNodeTextCumm("<>" + ": " + sTxtPostFix);
						//else
						//	dr.setNodeTextCumm("<>");
						addDimRequest(dr); 
					}
 
				}
				
			// add the postfix as string to the sectional view	
				if (mapOption.getInt("addContactTslNameInSection")>0)
				// loop view directions section
					for (int v=0; v<csSection.length(); v++) 			
					{
						// ignore non parallel connecting tsl's
						if (!csSection[v].vecZ().isParallelTo(vxContact) && !csSection[v].vecZ().isParallelTo(vxTsl))
							continue;
						// filter those which are on opposite half length
						if (csSection.length()>1 &&
							csSection[v].vecZ().dotProduct(ls.ptMid()-bm.ptCen())<0 ||
						 	(csSection[v].vecZ().dotProduct(ls.ptMid()-bm.ptCen())==0 && v>0))
							continue;	
							
						// build read direction vectors
						Vector3d vxRead, vyRead;
						vxRead = -vxContact;
						/*if (vxRead.isParallelTo(csSection[v].vecY()) && !vxRead.isCodirectionalTo(csSection[v].vecY()))
							vxRead = csSection[v].vecY();
						else if (vxRead.isParallelTo(csSection[v].vecX()) && !vxRead.isCodirectionalTo(csSection[v].vecX()))
							vxRead = csSection[v].vecX();
						else if (vxRead.dotProduct(csSection[v].vecX())<0)
							vxRead *=-1;*/
						vyRead = vxRead.crossProduct(-csSection[v].vecZ());	
							
						DimRequestText drTxt(strParentKey, sTxtPostFixSection, ls.ptMid(), vxRead,vyRead);//vxContact , vxContact.crossProduct(csSection[v].vecZ())); 
						drTxt.addAllowedView(csSection[v].vecZ(), bAlsoReverseDirection );
						addDimRequest(drTxt);						
					}
			}// next i bmContact			
		}// next view direction
	}// endif show contact


// save some shared information to multipage
	// get multipage entity
	Map mapGenerator = _Map.getMap("Generation");
	Entity entCollector = mapGenerator.getEntity("entCollector");
	if (entCollector.bIsValid()) 
	{
		// extreme points
		mapMultipage.setPoint3d("ptMin", ptMin ) ;
		mapMultipage.setPoint3d("ptMax", ptMax ) ;
		//mapMultipage.setPoint3dArray("ptExtremeY", ptExtremeY) ;
		//mapMultipage.setPoint3dArray("ptExtremeZ", ptExtremeZ) ;
		// has a valley cut appended
		if (adcCuts.length() > 0)
			mapMultipage.setInt("hasValley", TRUE);
			
		entCollector.setSubMap("mapMultipage",mapMultipage);
		entCollector.setSubMap("Options",mapOption);
	}









































#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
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
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*Y"\BC?6M2+QJQ\Y.2,_\
MLHZZ^N3NO^0SJ7_79?\`T5'30T0?9X/^>,?_`'R*/L\'_/&/_OD5+65+XBTZ
M"V6:1Y`&FDAV!"7WINW#'_`3^8]15#T-'[/!_P`\8_\`OD4GV>#_`)XQ_P#?
M(JE_;<'VG[+Y%P+K*CR"HW88,P.<[<81N_;%57\2VK165PC/%:W$I599(=RN
M`K$@$-\I^4]1VZ>B#0U_L\'_`#QC_P"^12_9X,_ZF/\`[Y%9A\1V:P1RM'<@
M2^68E\OYI`Y(4@=>W?D<9'-:%M=)=([*CHT;E'1\`JP^F1T(.?>F&A.D,"VQ
M(ACZ'^`4^>&%+.3$29V$#Y?:J\EU;PB"VEN88YI_]5&S@,^.NT=35F[R8BO^
MR3^0J2;-'54444@"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KE;
MA=VL:F<_\MU_]%1UU5<O-_R&-3_Z[K_Z*CIH!GE^]<]<^$(+K4K^Z>XS'=1E
M5@,8*1R$*&?!.#D(O&.Q]:Z2O._%6DW^D65SJQ\7:K]L+_Z);1OM1W+?+&(Q
M][KBJ"YTNF>&_L%P)BVGQD2*^RRL!;J<(Z\_,23\^>3VX')-9[^"#<7,4UU>
M6IVR%I#;V0A:<%74[R&(+?/P<#'/'/%35)M8U34]"\/37TVG33V1N;V:T;;(
M748VJ>PSG-<]JOB'7/!\>NZ2NIS7QA$+6US<_-)'YG7D]?;-`CN(O#$^+7[3
MJ*3-:O#Y3+;[3LC;.&^8Y8\9(P..E:HM7M8[R2,B5Y7,JH?EYV@`9Y_N]?>N
M&N(]7\&>(-`#:[>ZG%J=P+:YBNW+*"2HW)G[OWOTKG+OQ$TZ:A=:MXIU72];
MBE=4TZ%'$(Q]T;0,8/J3_P#7!IV.AUV[UA_&?AAYM(@BG0R^3$+P,).!G+;!
MM_(UWEK-?7%K,]_9QVDJJP\M)_-&,<'.![\5B:':Q^)+'PYKU]O^VP0%UV'"
MECP21[XKIWY@N&QV(_(5C&#BVVSJKUX5(0C&-FEY]V^YU-%%%6<H4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%<S(!_:^I\?\MU_]%1UTU<TX_XF
MVI_]=U_]%1TT)BX'H*\Z;P/XHDU\:S-KME<749/D&>!F6$?[*\`?E7H^*,47
M%J<E?^&=6N_[-U*/4X(M>LU>-IQ#F*5&SD%>W;]?PH-\.FU.TU1]=U,W.HZA
ML_?Q1A%AV?=VKW]_\FNRO-0L]/B\R\NHH$]7;%8[>.O#2MM.J(3[1.?Y+3U%
MJ9EKX.U6[U;3KSQ#K*7J:8V^VCA@\O<_'S.>_0?YZNUSPOK&M7=RLVJVL&G2
M<;8;-3/LZ;=YZ<9YK;LO%&AZB^RUU.!W_NDE3^1Q6K*,PL0>,=:0RIIEA!IE
MI;6-L"L%O`L:`G)P/>IICML)F[E&/Z&I$_UC>RBH[G/V)AZKC]*!G54444AA
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5S;?\A;4_\`KNO_`**C
MKI*YMO\`D+:G_P!=U_\`14=`#Z\_^(/BR:Q/]D:?(4F90T\JMAE!Z*/0FO0*
M\*\7Y?QEJ(8X7SP,Y[8%5%:DR>A3M-)U;5WS;6=S<D]9-I*_]]'BM%?A_P"(
MR`?[/4`_WI%_QKU.W\2>';6UBA35+)(XT"A1(,``5*/%GA\_\QBS_P"_@IW8
MK(\>O/!?B&U3,FF3,@_YY8<_I3_#WBK4_#ER8G:1[3.);:7/R_[N>AKUW_A+
M?#X&3K%F/^V@KRKQ[<V>H>*'N;&>.:-H4W/$<@L`1_+%"=]P:ML>Q6MS'=6G
MVF%MT<D:NC>H*Y'\ZDN!^[*^D;'],5C>$<CP=89/_+!1_2MJ?_5SGL(R/T-2
M6=11112`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N<<?\`$UU+
MWG7_`-%1UT=<Y)_R%=2_Z[K_`.BHZ`'5Y9K_`(&UW4->OKR"*$QS2ED)E`./
M>O4ZP-3\9Z)I3O%-=>9,APT<*[B#Z>GZTTWT$TNIYT?ASXAZ>1!C_KL.:;_P
MKCQ%G_408]IA73W/Q1M54_9M-F<]C(X4?IFN=O\`XBZY>9$+16:?],QEOS-5
MJ3H02_#[784WRI:HH[O<*`*P[S3&L&*R75I*X/W89=_/X<4E[>7=^XDO+J:9
M^WF.374V/PVUBXB629[:W!&0KN2?R`_K3VW%Z'>>$O\`D4=.'7*+_2M>X_X\
M[D^JM_+%4]#L&TS1;.R=U=HE`+`8!.,\5=N/^/1P/XE8_H34%K8ZFBBBD,**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N>92VJ:D0/\`ENO_`**C
MKH:PE_Y">I?]?"_^BHZ`&^6WI7BGBO1]2@UV^NI;*=8'F+++M)4@]\CI7N5(
M0&!!`(/8TT[":N?.=K/;PS[KBV-Q&.B"0I^HKL=$\3^%[,KYF@"W8?\`+0'S
MOU;FO0[_`,*:'J7-SIT);.=R#8?S&*P;KX8:/(";6>YMV[?,''ZC/ZU5TQ6:
M/--=NH+[6[VZM<_9Y92R$C''TKW:W&^VC92"NT<@^U>8:E\-M5MLFT,5VGJ#
MM;\C6.K:]X><INO+/!Z'(7_"FTGL):'LD?&T#/7^E+-S!(#_``0DG\JS?#US
M+=Z%9W,SF21XMS-C&3Q6E<<6ES_N;![#%0RCIJ***0PHHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`*PA_R$M2_P"NZ_\`HJ.MVL(?\A+4?^NZ_P#H
MJ.@"6O'-2\2:Q?>*W:RNYHF\[R($5OEQG`&.AR>3FO8Z\4UJQN="\32L`0T<
M_G0N1PPSD?\`UZJ),CV:V2:.UB6XE$LP4!W"[=Q[G':I:Y[1_&.EZE`GFW"6
MUQCYXY3M&?8G@UKC4K$C(O;8CU\U?\:DHM5Y9\0FOH]<$+7$S6SHLL:%OE4C
M@X'U&?QKT.?7-*MEW2ZA;`>@D!/Y"O,/%.KQZWK)N(MPMXT$<>1R>^?QS51W
M)D=UX8N&N?#MI*0H9D*G`P"0<$X_"MBX&;1QV(=L>V*R?#$#VVA6D4@VO@,0
MW!&26Z5KW&1:7!["$@8]<4F-'24444AA1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`5A#_D):C_UW7_T5'6[6(B[M1U(Y_P"6Z_\`HJ.@3'UFZUHM
MKKE@UM<###F.0#E&]16KY?O1Y?O0%T>37W@/6+1_W")=1_WD;!_(UCW&F7=D
M2MU"8F/'.*]$\;:V^GVR6-O(RS3#<[#C:GU]ZXC3]%U#52[VEL\P!^=\@?AD
MU:)=NA0ALI)F^0Q+_P!=)50?J:[[PQX2M8-E]=2Q7,RG*+&X9$/KGN:P#X-U
MO&?L6?;S%_QJI!-J7AZ^(4R02J1NB;HWU'>C?8$>FG/VJ;CD$'K[4^Y&;27H
M!M9C],&J>GWJZC$EV@*B5`2/0]"/S!J[<<VLY[F,H/R.:DHZ.BBBD,****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"L>(?\3#4O^OA?_14=;%8\7_(
M0U+_`*^%_P#14=`F.N)1;VTLQ4L(T+X'4X&<5RH^(-@3_P`>=SCL?EY_6NN=
M%DC9&&588(KCA\/;;'S7\I^B#_&FK=1-'.^)]6L]<GAN8$EC=%V,'`P>_&#6
MAX=\5Q:3IBV<]J[;6)5D(Y!YYS3M:\,V.B6B3R74\FYPBHJJ#[FI-)\,:9K$
M#36U]<@(<,K1@8/U[U6E@L:)\>V(_P"72X_\=_QKE/$.IQZUJ?VJ.)HT$80!
MCR<9.>/K4>I6]G;7;P6DTDP0[6D8``GVQVJ*T6T,H6[,J(W\<>#@?0T(+'<Z
M!$D>GVT<3[U\H'.,<DG(_6M>Y7%I.?2-NOJ15#3+:.T\J"%Q+&(5VR8QN!]O
MQK1N%`LY<=%C9OTX%2QG04444AA1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`5CQ?\A#4O^OA?_14=;%8\7_(0U+_`*^%_P#14=`%BBBB@#A_'1=K
MRU0C*>62H]\\FI[+5[+3?"`2W<"Z*E2G\6\]3BMOQ!I4>IZ>072*6,[DD?H/
M4'V-<&VGR1S&,2V[,.-RRC'YTQ#M&TM=3U1+>7<$(+2'O@=@:T/$VBV>ER6_
MV)67S`=REL]._-:GAX:?I4;R7%[`;A^/E.0H],UE>(YC>ZEYL<L4L6`J%6S@
M>X^M%Q&KX;8M:0@YW!=HSZ`G%;MRO^AS`]!&S'GVXK*T>)88(5CE5EP`6!X)
MQR1^M:]R0;.?T$;$^YQP*!F[1112&%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!61%_R$-2_Z^%_]%1UKUD1?\A#4O\`KX7_`-%1T(">BFS.8X9'
M5=Q520OKQTKF?^$N?<1]C&/9Z=A7(_%\TIF@@!81;=Q'8G-9=AX?N[ZW$\7E
MA"<`L>3CO5G5]7&J6ZQFUV.AR'W=!WIND:W-IL3P^6)8R<J,XVGO0(>?"=^1
MC?#@>_6D'A2_`Y>$`=]U7V\6R`9^Q#\7IK>*I)(V46@7(QG?F@-"WI<+06L2
M-M;;@$CZUIW0_P!#FS]U8VSGNV*SK"7SK1)!&0Q7.!ZC%7KL#['+YI&?+8(@
M/MUH*-^BBBD`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%9$/_(0
MU+_KX7_T5'6O65!_Q_ZE_P!?"_\`HJ.F@L35C#PQIP[2_P#?=;=%4/E,7_A&
MM.QC;)C_`'Z/^$9T[^[+_P!]ULLP7W/8"F/DK\QVK]:0N5&.?#NF[L;)21V#
M]*IW6B64,Z1H&R>2I<GBND4?+\@VCU-9,A$MX[@-)@X#>@'6D*PMO#Y5LL<>
M40*1EN3C@XJ><J+.X*_/(8VW-Z<>M(`/D#L,\X7\.IJ2?<=,EV`(OEL3D<GB
M@9N4444@"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K*@_X_]2_Z
M^%_]%1UJUD1$_P!H:D%&3]H7K_URCIH:+1(`R33`Q8$XVKZFD)&X#&YOY4IZ
M?,<GT%,8BXR=@Y[L:#@-W=O3L*7DC+84>E"YQ\J[5]?6@17OI3#;DLP!;A15
M&")Q$1C:"#COFGW!^T795!O$9QSZU(%79N8DAL`(._/\J0APVJZD`L=Q!;^]
M[?2EN@?L,A<\^4<*.`..]/4.TJ;%"@,<L>WL!4<P464Q`S^[;GJ3Q^E`&[11
M12`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"LB+_C_U(EL+]H7_
M`-%1UKUD1'&H:C@%C]H7\/W4=-`B<9/0;5_G2#!.4')ZL:<1@Y))/H*.3@L<
M>PIE"<9Q]YJJWTS0PA=^&<X!]/6K$DHCC+-\J`=>Y^E9<;M-(THRSG@*W:D)
MCH(W\OIM'?U/^>:L952H0%\/C=ZG'K0BA6"NP)W8VGD<?_7IZ;GV[?D4[CN(
MY/T%`A2``GFGG<?D4X`J.=O]`G5%W'8W'0#@U(-J^60,?,?=CUIDWF-9W&5$
M:;7QZXP:`-NBBBD`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%9$
M6?M^H\A5\]>?^V4=:]94`7^T-1ZD_:%P/^V4=-`3`8X48'K2,RQH6)X`Y8TY
MW5`7F;"CG`K,N;HW8`3*6X^\",%J!L9+,UU/AB3&#E`!U/K5A02N7.%'/!Y_
M^M6%J/BC0]&C(GOXT?H54[F]^!S7,:I\6]*MHBUC:3W4N>!*/+C`'3W/Y5G*
MM".[.NCE^*K*\(.W?9?>ST8`PKE$#%5^\3P/\:=@1L#(ZY"=3T_`5\ZZMX^\
M0^)[LB6Z-M8IRT,!VJ?3/<UWOPR^(%A>62Z7>RL]RKF.WFD/!'923T/I[$5E
M'$Q<^7\3MJ9)7AA_;73=WHM[+=KO;J>GKPL9C0$G^)ACM44\8^R7)9S(VUL>
M@XJ4!G,08]!T49'3UJ.Z*+:W6YU4[6XZD\5TGC&U1112`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"LA95AN=2D=U11<+DG_KE'6O7*W*B76=11
MCO`F7"#M^ZCIH":6=[Q@JJR1`YS_`'JY'XE))'X-N+N*XD1K:1&<QG&Y<[2/
MR.?J*[%%^49;'HH_STK,\3Z=_:OA+5+.*(9FM76//))QD?J*F:YHM&N'J.G5
MC-=&F?/)((!'.><UGWLVT8'6JNGWY"O:R?>C'RD]Q4T>UYS+*<1Q#>?<]A7C
MJFX/4_1)8N.(IIP=K_AW^X9=LUE8BV!_>S\N?[HK/@:?3YEN+9\'^)<\&M:2
MX6:R^UO;Q22>9L^;H!59YWD7")$G^XE;4V[-->IY^-A%U(SC.UDN6R=TOPU>
MMSWWX;_$*U\365OIU[<&"_@CVD,P_>X]_7'YUWTAC%K=>7'GY&Y/TKY%C$M@
MMGJ=C*8+E>K*>K`]?TKZ(\!_$:T\8Z+<6\RK!J\,1\Z#/#@+]]?;V[5V4:MU
M8^>S+!.G+G2LVKOMJKW7WZKITTV]+HHHK<\<****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"N>*@ZKJ7(3]\N7[_ZJ.NAKE-2LIKN[U(07\MLXF7"H
M`0Q\J/K0!=+*&QQN[EVZ#\*HW>OZ9;*QGO%?'`13G/'H*XC5=/UJQ+&^,S(>
ML@<LI_PK'^@JK"N>3^([067BR_2SW>4LS&-7&#M/(_0XHMHY6(26(A7^8\>E
M=9XWT^$:?_::)BY615=P>J]!^N*Y^VN/.MT<DY(Y^M>=BKP>A]?D?LZZ:DW=
M=.GF0JJC3+E3T20$_I3[2.":"X5(P'7N/I2Q@,UW;Y_UD>X5'8Z??L3);0RR
M*R[6PO!_&N=)R32W/7G.%&<)S2Y;-/;N_P#-'5_#"[M8O%]O:WL$,T+.4VRQ
MAP-PX(![Y_G7T0UG9P6LKP6,2.$?#)$%(R#TXKY<T_1]=L[^WO+.RF-Q$58*
MI&3CGCWKZI>X$FE%RK`M!DJ1@C*]/K7=ATU=-'RN;5(3Y'&5VDU\KW7YV^1J
M4445TGB!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5BH&&HZDQ8`
M>>N/^_4=;58L2YU74FVDXG4#_OU'0!,0H&T)O=NI(_G65?>&-+OY%WVZ1$<D
MPX3-:RD_,[L%'H/2E4".,L%)8\].:8['GGB+X=M>V%U;V,GG)(A4)+@$'V/M
MQ7ELGPI\4Z2EK%';-=-<[FVP](L$?>)X'4=:^F2LH01@;<_C2M$3M5GX!R0.
M*BI!35F=.%Q,\//G@>!6WP6\2GRKJ6[LH901B,N6./<@8KVC2M$MK+3;:&YL
M['[4$"R-%&,$CJ>:U3%&SC."%]3WIR"/>S#;Z9I0IQAL5B,75Q&E3^OZL,\N
M!61%2)0.0`!Q2W;+]CGY'^K;O[5(F#EAU)S3+O\`X\Y_^N;?RJSF+E%%%!`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%8R<W^I\MQ.O`X_Y91UL
MUPVM^(KK2M=OK:&&W=&=')D4DY,:CL1Z4`7?$=_=:;;0?8U"&1L,Y`Z\<$D'
MU)Z9^7BHFUV]@-FTL<3(;>26;^#.'5589['=G!QUZ\5A'QEJ.5_<6O#?W6_^
M*I5\9:AYK-]GM,],[6_^*I@:/_"47-P\A5K6(>4A4M."$.]PS`\!QA1SD`'`
M[YJ4Z]<1^6Z!9E:`L#(A!DP),L,,1@;%SS@[QZBL<>,+T0@?9++D`?<;H>WW
MJD/C._R!]ELL`8`V-_\`%4`=#ILNJ27=LD\MMLFA,S*+?#=1W$A_O=?;I56_
MUN:VC=+>>UF"7$B`A,9V@$18S]XG(![XZ5D_\)IJ&[/V:TX']U__`(JD3QIJ
M*EBL%H,G)PC=?^^J`-J36K\0L\<,/R7Q@`Q\SC"D(`2,G)()'3;TZUT=TF+.
M?#,/W;=/I7!)X[U0MM,%GQS]QO\`XKWJ23QKJ4D;1M!:88$'"-W_`.!4F4C_
!V3,/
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
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-15846: fix when considering contact beams" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="6/24/2022 4:15:45 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End