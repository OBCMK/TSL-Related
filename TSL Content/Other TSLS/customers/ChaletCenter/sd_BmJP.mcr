#Version 8
#BeginDescription
Consumes the beam entity
/// Version 2.3   th@hsbCAD.de  05.06.2009
/// reference points added for Kamatsugi, Dovesugi, Ari and housed Dovetails



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes the beam entity and sets reference points of the shopdrawing, 
/// if existant in dependency of a valley cut. Publishes the extreme points
/// to shopdraw tool tsl's
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showContact" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the shopdrawing can be influenced by contacting beams
/// The tsl will collect all beams which have a contact head with the beam
/// and all non parallel beams which are linked by a tsl with the shopdrawed beam and display optional as well as 
/// dimension the contact outline on the beam.
/// Beams which are connected with a tenon, dovetail etc are considered to have a contact if a 20mm extension
/// of the contacting beams intersects with the shopdrawed beam.
/// 'showContact;0' the option is disabled
/// 'showContact;1' the option is enabled (default)
/// </command>

/// <command name="show6Sides" Lang=en>
/// If the user appends the command name to the execution key of the tsl in the ruleset, the collection of the
/// dimpoints will be done for each possible viewing direction. This option should be enabled if you want to show
/// dimensions in more than the default views (front, top, left)
/// If this option is enabled the reverse display of a dimension is turned off. I.e. a contacting beam will then 
/// only be shown if contacting the entity from viewing direction.
/// </command>

/// <command name="showExtremeLength" Lang=en>
/// If the user appends an execution map in the format <command name>;<Off/On> the exxtreme dimpoints
/// will be collected. If this option is deactivated the reference point and the extreme length is considered to
/// be the length without any endtools of the beam.
/// </command>

/// <command name="excludeContactBeam" Lang=en>
/// If the user appends an execution map in the format <command name>;<index> the following conditions will exclude
/// a contacting beam from being displayed.
/// 'excludeContactBeam;0' excludes no beam
/// 'excludeContactBeam;1' excludes male posts on any horizontal beam (default)
/// 'excludeContactBeam;2' excludes male posts on any horizontal or rising beam
/// 'excludeContactBeam;3' excludes male posts on any rising beam
/// 'excludeContactBeam;4' excludes horizontal beams on any rising beam
/// 'excludeContactBeam;5' excludes horizontal beams on any post
/// 'excludeContactBeam;6' excludes horizontal beams on any post or rising beam
/// The stereotypes used for this option are called SectionLeft, SectionRight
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
/// D) The reference points of the beam will be determined by certain end tools. Special refpoints are set for the following tools:
/// Dovetail, Tenon, Infrees, Neda; Tyausu, HousedTenon, Double Housed Tenon, Schwalbstoss, GerbJap, Okkake
///
/// This option will preset this option for all tools which support it.
/// </command>

/// <remark Lang=en>
/// This Tsl sets the following options as default for other tool tsl's
/// - SHOWALLINONELEFT	show all dimpoints of left side in one collective dimline
/// - SHOWALLINONERIGHT	show all dimpoints of right side in one collective dimline
/// - SHOWDRILLAXISVIEW	will display the tool location if the drill axis is perpendicular to the viewing direction
/// - SHOWOFFSETMORTISE		do not show any dimpoints of mortise section 
/// - SHOWOFFSETDRILL		do not show any dimpoints of drill section
/// - SHOWDEPTHMORTISE	do not show any dimpoints of mortise depth
/// - EXCLUDECONTACTBEAM	excludes male posts on any horizontal beam
/// - JAPANESESTYLE	
/// - SHOWCONTACT
/// - HIDEDRILLINSECTION
/// - HIDEANGLESMORTISE
/// - HIDEANGLESCUT
/// - setPreferredViewXDim = 3		x-dim will be on tool dependent side
/// - showOnlyOnePointAtSeat = 7)the center point (horizontal or rising beams) or the last point in dimline
///										direction (vertical beams) with the width as an appendix to the dimpoint (default japanese style)
/// - showSeatDepth=1				hides the depth of all seat cuts
/// - hatchLapJoints=1				hatches lap joints
/// - modeLapPoints=7		the center point (horizontal or rising beams) or the last point in dimline
///                            	direction (vertical beams) with the width as an appendix to the dimpoint (default japanese style)

/// </remark>


/// <version  value="2.2" date="16april09"></version>
/// History
/// Version 2.3   th@hsbCAD.de  05.06.2009
/// reference points added for Kamatsugi, Dovesugi, Ari and housed Dovetails
/// Version 2.2   th@hsbCAD.de  16.04.2009
/// mode to determine points at lap joints preset
/// Version 2.1   th@hsbCAD.de   08.04.2009
/// optional hatching of potential lap joints enabled
/// Version 2.0   th@hsbCAD.de   08.04.2009
/// one dimlines for contacting beams enhanced
/// Version 1.9   th@hsbCAD.de   18.03.2009
/// preset of showOnlyOnePointAtSeat=7 and  showSeatDepth=1
/// Version 1.8   th@hsbCAD.de   17.03.2009
/// preset of setPreferredViewXDim 
/// the option addContactSection now shows [Width x Height]
/// Version 1.7   th@hsbCAD.de   09.03.2009
/// single contacting beams will display the section in the corresponding view if requested
/// Version 1.5   th@hsbCAD.de   06.03.2009
/// additional features
/// Version 1.0   th@hsbCAD.de   28.02.2009
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	
	int bReportViews = false;  // toggle to true for view dependent debug reports
	
	
	
	
	Beam bm= _Beam0; // would be valid if added to a beam in the drawing
	if (!bm.bIsValid() && _Entity.length()>0)
		bm= (Beam)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
	else
		;//_kExecuteKey = "show6Sides ;addContactTslNameWorldZ";	
	if (!bm.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No beam found. Instance erased.|"));
		eraseInstance();
		return;
	}

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());

// the beam coordSys
	Point3d ptCenSolid = bm.ptCenSolid();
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
		
// declare the map of options
	Map mapOption;
	mapOption.setInt("japaneseStyle",true);
	mapOption.setInt("showContact",true);
	mapOption.setInt("hideDrillInSection",true);
	mapOption.setInt("hideAnglesMortise",true);	
	mapOption.setInt("hideAnglesCut",true);		
	mapOption.setInt("setPreferredViewXDim",3);
	mapOption.setInt("showOnlyOnePointAtSeat",7);	// the center point (horizontal or rising beams) or the last point in dimline
															// direction (vertical beams) with the width as an appendix to the dimpoint (default japanese style)
	mapOption.setInt("showSeatDepth",1);				// do not show any seat depth
	mapOption.setInt("hatchLapJoint",1);
	mapOption.setInt("modeLapPoints",7);				// the center point (horizontal or rising beams) or the last point in dimline
															// direction (vertical beams) with the width as an appendix to the dimpoint (default japanese style)


// check if the tsl will be executed in debug mode within the framework execution
	_kExecuteKey.makeUpper();	
	int n;	
	String sArToken[] = {"addContactPos","addContactName","addContactSection","addContactZElevation",
		"addContactTslName","addClassicDescription","addTslRoofPitch","addContactTslNameInSection",
		"suppressSectionDimlines","drawContactSection", "suppressRoofPitchDegrees"};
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


// declare the user defined map settings to the options map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"SHOWALLINONELEFT","SHOWALLINONERIGHT", "DIMFROMSTARTENDLENGTH","SHOW6SIDES","SHOWDRILLAXISVIEW",
		"SETCOMPASSVIEW","SHOWOFFSETMORTISE","SHOWOFFSETDRILL","SHOWDEPTHMORTISE","EXCLUDECONTACTBEAM","SHOWCONTACT"};
	String sCustomMapTypes[] = {"int","int","double","int","int",
		"int","int","int","int","int","int"};

// preset some optional settings
	mapOption.setInt(sCustomMapSettings[0],true); // SHOWALLINONELEFT	show all dimpoints of left side in one collective dimline
	mapOption.setInt(sCustomMapSettings[1],true); // SHOWALLINONERIGHT	show all dimpoints of right side in one collective dimline
	mapOption.setInt(sCustomMapSettings[4],1); 	// SHOWDRILLAXISVIEW	will display the tool location if the drill axis is perpendicular to the viewing direction
	mapOption.setInt(sCustomMapSettings[6],3); // SHOWOFFSETMORTISE		do not show any dimpoints of mortise section 
	mapOption.setInt(sCustomMapSettings[7],3); // SHOWOFFSETDRILL		do not show any dimpoints of drill section 
	mapOption.setInt(sCustomMapSettings[8],false); // SHOWDEPTHMORTISE	do not show any dimpoints of mortise depth
	mapOption.setInt(sCustomMapSettings[9],1); 	// EXCLUDECONTACTBEAM	excludes male posts on any horizontal beam

	// for all posts activate the compass view and 6 sides
	if(vxBm.isParallelTo(_ZW))
	{
		mapOption.setInt(sCustomMapSettings[3],true); // SHOW6SIDES
		mapOption.setInt(sCustomMapSettings[5],true); // SETCOMPASSVIEW
		
	}

// collect all tsl's which need to be excluded from contact dimensioning
	// this option need to be reworked by a set of tsl's which is linked to the viewplaceholder
	String sExcludeContactTsl[0],sExcludeContactTslName[0];
	for (int i = 0;i<_Map.length();i++)
	{
		if (_Map.keyAt(i).makeUpper()=="EXCLUDECONTACTTSL" && _Map.hasString(i))
			sExcludeContactTsl.append(_Map.getString(i).makeUpper());
		else if (_Map.keyAt(i).makeUpper()=="EXCLUDECONTACTTSLNAME" && _Map.hasString(i))
			sExcludeContactTslName.append(_Map.getString(i).makeUpper());	
		//else if (_Map.keyAt(i).makeUpper()=="STEREOTYPETSL" && _Map.hasString(i))
		//	mapOption.setString("StereotypeTsl",_Map.getString(i)); 			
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


// report all options set
	int nDebug = false;
	if (nDebug)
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


// ints
// flag the japanese style, test dependencies

	int nShowContact = mapOption.getInt("showContact");
	int nDrawContactSection = mapOption.getInt("drawContactSection");
	int nExcludeContactBeam = mapOption.getInt("excludeContactBeam");
	int bJapaneseStyle = mapOption.getInt("japaneseStyle");
	int nJapaneseOrientation; // 0 = not defined, 1 = horizontal, 2 = vertical, 3 = rising
	if (bJapaneseStyle)
	{
		if (bm.vecX().isPerpendicularTo(_ZW))
			nJapaneseOrientation	= 1;		
		else if (bm.vecX().isParallelTo(_ZW))
			nJapaneseOrientation	= 2;
		else
			nJapaneseOrientation	= 3;		
	}
	double dDimFromStartEndLength = mapOption.getDouble("DIMFROMSTARTENDLENGTH");

	
// collect all tools of this beam
	AnalysedTool tools[] = bm.analysedTools(_bOnDebug);
	AnalysedCut acCuts[] = AnalysedCut().filterToolsOfToolType(tools);
	AnalysedHouse aHouses[] = AnalysedHouse().filterToolsOfToolType(tools);	
	AnalysedDove aDoves[] = AnalysedDove ().filterToolsOfToolType(tools);
	AnalysedMortise aMortises[] = AnalysedMortise ().filterToolsOfToolType(tools);
	AnalysedBeamCut aBeamcuts[] = AnalysedBeamCut ().filterToolsOfToolType(tools);
	AnalysedCut aCuts[] = AnalysedCut ().filterToolsOfToolType(tools);
	AnalysedKamatsugi aKS[] = AnalysedKamatsugi ().filterToolsOfToolType(tools);
	AnalysedDovesugi aDS[] = AnalysedDovesugi ().filterToolsOfToolType(tools);

				
// if the length exceeds the length given in the option SHOWREVERSEDFROMLENGTH we will create 2 separate dimlines starting from start and end
	int bSplitLengthDim;
	if(mapOption.getDouble("DIMFROMSTARTENDLENGTH")>=bm.solidLength() && !(tools.length()==2 && acCuts.length()==2))
		bSplitLengthDim = true;



// extreme Points
	Point3d ptExtreme[0];
	ptExtreme.append(bm.ptCenSolid()-vxBm*.5*bm.solidLength());
	ptExtreme.append(bm.ptCenSolid()+vxBm*.5*bm.solidLength());
	int bRefIsSet[2];
	
// subtypes	
	String sArHouseTypes[]={_kAHHeadPerpendicular, _kAHHeadSimpleAngled, _kAHHeadSimpleAngledTwisted, _kAHHeadSimpleBeveled, _kAHHeadCompound, _kAHTenonPerpendicular, _kAHTenonSimpleAngled, _kAHTenonSimpleAngledTwisted, _kAHTenonSimpleBeveled, _kAHTenonCompound};
	String sArDoveTypes[]={ _kADoHeadPerpendicular, _kADoHeadSimpleAngled, _kADoHeadSimpleAngledTwisted, _kADoHeadSimpleBeveled, _kADoHeadCompound, _kADoTenonPerpendicular, _kADoTenonSimpleAngled, _kADoTenonSimpleAngledTwisted, _kADoTenonSimpleBeveled, _kADoTenonCompound};
	String sArMortiseTypes[]={ _kAMHeadPerpendicular, _kAMHeadSimpleAngled, _kAMHeadSimpleAngledTwisted, _kAMHeadSimpleBeveled, _kAMHeadCompound, _kAMTenonPerpendicular, _kAMTenonSimpleAngled, _kAMTenonSimpleAngledTwisted, _kAMTenonSimpleBeveled, _kAMTenonCompound};
	String sArBeamcutTypes[]={_kABCOpenSeatCut};
	String sArKamatsugiTypes[]={ _kAKSMalePerpendicular};
	String sArDovesugiTypes[]={_kADSMalePerpendicular};	
	//_kABCSeatCut, _kABCRisingSeatCut, _kABCOpenSeatCut, _kABCLapJoint, _kABCBirdsmouth, 	_kABCReversedBirdsmouth, _kABCClosedBirdsmouth, _kABCDiagonalSeatCut, _kABCOpenDiagonalSeatCut, _kABCBlindBirdsmouth, 	_kABCHousing, _kABCHousingThroughout, _kABCHouseRotated, _kABCHouseTilted, _kABCJapaneseHipCut, 	_kABCHipBirdsmouth, _kABCValleyBirdsmouth, _kABCRisingBirdsmouth, _kABCHoused5Axis, _kABCSimpleHousing, 	_kABC5Axis};



	
// check if there are any end houses
	for (int i=0;i<aHouses.length();i++)
	{
		String sSubtype = aHouses[i].toolSubType();
		String sToolEntName = aHouses[i].toolEntTypeName().makeUpper();
		
		// continue if is not an endtool
		if (aHouses[i].coordSys().vecZ().isPerpendicularTo(vxBm)) continue;
		
		if (sArHouseTypes.find(aHouses[i].toolSubType())>-1)
		{
		// check side of tool
			Vector3d vxSide = ptCenSolid-Line(ptCenSolid,vxBm).closestPointTo(aHouses[i].ptOrg());
			vxSide.normalize();				
			int nSide;// negative x			
			if (vxBm.dotProduct(ptCenSolid-aHouses[i].ptOrg())<0)
				nSide=1;// positive x				
			
		// flag for a Housed Dovetail
			int bHousedDove;
			
			
			
			
		// check if there are any end houses
			for (int d=0;d<aDoves.length();d++)
			{
				aDoves[d].ptOrg().vis(3);
				String sSubtypeDove = aDoves[d].toolSubType();
				if (sArDoveTypes.find(aDoves[d].toolSubType())>-1)
				{
				// check side of tool
					int nSideDove;// negative x			
					if (vxBm.dotProduct(ptCenSolid-aDoves[d].ptOrg())<0)
						nSideDove=1;// positive x
						
				// it's a housed dovetail				
					if (nSide == nSideDove)	
					{
						bHousedDove=true;	
						break;
					}	
				}
			}
		// housed or double housed tenon
			if(!bHousedDove)
			{
			// continue if side is already set
				if(bRefIsSet[nSide])
				{
					continue;
				}
				else
				{
					aHouses[i].quader().vis(4);
					ptExtreme[nSide] = 	aHouses[i].ptOrg()+vxSide*aHouses[i].quader().dD(vxSide)*.5;
					bRefIsSet[nSide]=true;
				}
			}	
		}
	}

// check if there are any end houses
for (int i=0;i<aDoves.length();i++)
	{
		String sSubtype = aDoves[i].toolSubType();
		String sToolEntName = aDoves[i].toolEntTypeName().makeUpper();
		if (sArDoveTypes.find(aDoves[i].toolSubType())>-1)
		{
		// check side of tool
			int nSide;// negative x			
			if (vxBm.dotProduct(ptCenSolid-aDoves[i].ptOrg())<0)
				nSide=1;// positive x			
		
		// continue if side is already set
			if(bRefIsSet[nSide])
			{
				continue;
			}
			else if (sToolEntName!="HSB_EHOUSEDSCHWALB")
			{
				ptExtreme[nSide] = 	aDoves[i].ptOrg()-aDoves[i].vecSide()*aDoves[i].dZDepth();
			// flag that the side of the tool has been set	
				bRefIsSet[nSide] = true;				
			}

		}
	}	

// check if there are any end mortises
	for (int i=0;i<aMortises.length();i++)
	{
		
		String sSubtype = aMortises[i].toolSubType();
		String sToolEntName = aMortises[i].toolEntTypeName().makeUpper();
		if (sArMortiseTypes.find(aMortises[i].toolSubType())>-1)
		{
		// check side of tool
			int nSide;// negative x			
			if (vxBm.dotProduct(ptCenSolid-aMortises[i].ptOrg())<0)
				nSide=1;// positive x			
			Vector3d vxSide = ptCenSolid-Line(ptCenSolid,vxBm).closestPointTo(aMortises[i].ptOrg());
			vxSide.normalize();	
					
		// continue if side is already set
			if(bRefIsSet[nSide])
			{
				continue;
			}
			else if (sToolEntName=="HSB_EHOUSEDSCHWALB")
			{
				Point3d pt = aMortises[i].quader().pointAt(0,0,0)+vxSide*.5*aMortises[i].quader().dD(vxSide);
				ptExtreme[nSide] = pt;
			}
			else if (sToolEntName=="HSB_ESHOULDERTENON")
			{
				ToolEnt tent = aMortises[i].toolEnt();
				AnalysedCut cut;
				for (int c=0;c<aCuts.length();c++)
				{
					ToolEnt tentCut = aCuts[c].toolEnt();
					if (tentCut == tent)
					{
						cut = 	aCuts[c];
						cut.ptOrg().vis();
						Vector3d vyView = cut.normal().crossProduct(aMortises[i].coordSys().vecZ()).crossProduct(-cut.normal());
						Point3d pt = Line(cut.ptOrg(),vyView).intersect(Plane(bm.ptCen(), bm.vecD(vyView)),.5*bm.dD(vyView));
						ptExtreme[nSide]=pt;
						break;
					}
				}
			}
			
			else if (sToolEntName=="HSB_EKINGPOSTTENON" || sToolEntName=="HSB_ELOCKEDSHOULDERTENON")
			{
				Vector3d vSide = bm.vecD(aMortises[i].coordSys().vecZ());
				Vector3d vyView= vSide.crossProduct(aMortises[i].coordSys().vecZ()).crossProduct(aMortises[i].coordSys().vecZ());
				Point3d pt = aMortises[i].ptOrg()-aMortises[i].coordSys().vecZ()*aMortises[i].dDepth()*.5;
				ptExtreme[nSide]=Line(pt,vyView).intersect(Plane(bm.ptCen(), bm.vecD(vyView)),.5*bm.dD(vyView));
			}			
			else
			{
				ptExtreme[nSide] = 	aMortises[i].ptOrg()-aMortises[i].coordSys().vecZ()*aMortises[i].dDepth()*.5;
			}
		// flag that the side of the tool has been set	
			bRefIsSet[nSide] = true;
		}
	}	

// check if there are any end beamcuts
	for (int i=0;i<aBeamcuts.length();i++)
	{
		String sToolEntName = aBeamcuts[i].toolEntTypeName().makeUpper();
		if (sArBeamcutTypes.find(aBeamcuts[i].toolSubType())>-1)
		{
		// check side of tool
			int nSide;// negative x	
			Vector3d vxSide = ptCenSolid-Line(ptCenSolid,vxBm).closestPointTo(aBeamcuts[i].ptOrg());
			vxSide.normalize();		
			if (vxBm.dotProduct(ptCenSolid-aBeamcuts[i].ptOrg())<0)
				nSide=1;// positive x			
		
		// continue if side is already set or if the tool is not an endtool
			if(bRefIsSet[nSide] || aBeamcuts[i].coordSys().vecZ().isPerpendicularTo(vxBm))
		
			{
				continue;
			}
		// okkake or tyausu
			else if (sToolEntName=="HSB_EOKKAKE")// || sToolEntName=="HSB_ETYAUSU")
			{
				bRefIsSet[nSide] = true;
			}			

			else
			{
				ptExtreme[nSide] = 	aBeamcuts[i].ptOrg()+vxSide*aBeamcuts[i].quader().dD(vxSide)*.5;
			}
		// flag that the side of the tool has been set	
			bRefIsSet[nSide] = true;	
		}
	}	
	
// check if there are any end kamatsugis
	for (int i=0;i<aKS.length();i++)
	{
		String sSubtype = aKS[i].toolSubType();
		if (sArKamatsugiTypes.find(sSubtype)<0) continue;
		
		// check side of tool
			int nSide;// negative x	
			Vector3d vxSide = ptCenSolid-Line(ptCenSolid,vxBm).closestPointTo(aKS[i].ptOrg());
			vxSide.normalize();		
			if (vxBm.dotProduct(ptCenSolid-aKS[i].ptOrg())<0)
				nSide=1;// positive x			
		
		ptExtreme[nSide] = aKS[i].ptOrg();
		// flag that the side of the tool has been set	
			bRefIsSet[nSide] = true;		
		aKS[i].ptOrg().vis(3);		
	}

// check if there are any end dovesugis
	for (int i=0;i<aDS.length();i++)
	{
		String sSubtype = aDS[i].toolSubType();
		if (sArDovesugiTypes.find(sSubtype)<0) continue;
		
		// check side of tool
			int nSide;// negative x	
			Vector3d vxSide = ptCenSolid-Line(ptCenSolid,vxBm).closestPointTo(aDS[i].ptOrg());
			vxSide.normalize();		
			if (vxBm.dotProduct(ptCenSolid-aDS[i].ptOrg())<0)
				nSide=1;// positive x			
		
		ptExtreme[nSide] = aDS[i].ptOrg();
		// flag that the side of the tool has been set	
			bRefIsSet[nSide] = true;		
		aDS[i].ptOrg().vis(3);		
	}	

	ptExtreme[0].vis(171);
	ptExtreme[1].vis(171);

// declare an array of possible views
	Vector3d vArView[] = {vyBm, -vzBm};//	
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


// collect etools
	Entity entTool[] = bm.eToolsConnected();

// show beams which have a contact head connected by a tool
	if(nShowContact>0)
	{
		Beam bmContact[0], bmOther[0],bmOtherTsl[0], bmContactFemale[0];
		
	// collect beams from etool
		for( int i=0;i<entTool.length();i++ )

		{
		   Entity ent = entTool[i];
		   TslInst tsl = (TslInst)ent;
		   	   
			if( tsl.bIsValid() && sExcludeContactTsl.find(tsl.scriptName().makeUpper())<0)
			{
				bmOtherTsl.append(tsl.beam());
			}
			else if (!tsl.bIsValid())
			{
				
				ToolEnt tent = (ToolEnt)ent;
				if (tent.bIsValid())
	       		bmOther.append(tent.beam());
			}
		}

	// filter beams which make a contact head
	// create an extended body on both ends
		//bmContact= bm.filterBeamsContactCut(bmOther);
		// the filterTConnection did not give any result, filter with dummy bodies at end
		for( int i=0;i<bmOther.length();i++ )
		{
			Body bdEnd(bmOther[i].ptCenSolid() + .5 * bmOther[i].vecX()*bmOther[i].solidLength(), bmOther[i].vecX(),bmOther[i].vecY(),bmOther[i].vecZ(),U(40),bmOther[i].dW(),bmOther[i].dH(),0,0,0);
			bdEnd.addPart(Body(bmOther[i].ptCenSolid() - .5 * bmOther[i].vecX()*bmOther[i].solidLength(), bmOther[i].vecX(),bmOther[i].vecY(),bmOther[i].vecZ(),U(40),bmOther[i].dW(),bmOther[i].dH(),0,0,0));	
			if (bm.envelopeBody().hasIntersection(bdEnd))
				bmContact.append(bmOther[i]);		
		
		}	
		for( int i=0;i<bmOtherTsl.length();i++ )
		{
			if(!bmOtherTsl[i].vecX().isParallelTo(bm.vecX()))	
				bmContact.append(bmOtherTsl[i]);	
		}

			
				
	// loop view directions

		for (int v=0; v<vArView.length(); v++) 
		{	
			if (bReportViews) reportNotice("\n\n"+scriptName() + " in view " + v + " " + vArView[v]);

			String sStereotypeInfo = "LeftInfo";
			Vector3d vzView = vArView[v];vzView.normalize();
			Vector3d vxView = vxBm;
			Vector3d vyView = vxView.crossProduct(-vzView);	
			
			Vector3d vxDimline, vyDimline;
			vxDimline = vxView;
			vyDimline = vyView;

		// set a ref point for the info dimline. this point will not be shown with appropriate dimstyle settings
			String sStereotypeLR="LeftInfo";
			int nLR=-1;
			for(int lr=0;lr<2;lr++)
			{
				for(int p=0;p<ptExtreme.length();p++)
				{
					DimRequestPoint drInfo(strParentKey , ptExtreme[0], vxDimline, nLR*vyDimline);//nSwapSide*vyView
					if(p==0) drInfo.setIsChainDimReferencePoint(true);
					drInfo.setStereotype(sStereotypeLR);//
					drInfo.setNodeTextCumm(" ");	
					drInfo.addAllowedView(vzView, bAlsoReverseDirection);
					addDimRequest(drInfo);
				}
				sStereotypeLR="RightInfo";
				nLR*=-1;
			}	
			
		// show each contact in view	
			for( int i=0;i<bmContact.length();i++)
			{
				if (bReportViews) reportNotice("\n    checking potential contact beam" + bmContact[i].posnum());
				int nColor = bmContact[i].color();
				//Plane pn = bm.findPlaneContactCut(bmContact[i]);
				Vector3d vxContact = bmContact[i].vecX();
				if (vxContact.isParallelTo(bm.vecX())) continue;
				Point3d ptTmp = Line(bmContact[i].ptCen(),vxContact).intersect(Plane(bm.ptCen(),bm.vecD(vxContact)),0);
				if (vxContact.dotProduct(ptTmp-bmContact[i].ptCen())<0)
					vxContact *=-1;
								
				Plane pn(bm.ptCen(),bm.vecD(vxContact));//-bm.vecD(vxContact)*.5*bm.dD(vxContact)
				
				// check if the beam of the atool is a possible male or female connection
				int bIsMale;
				if (!pn.normal().isParallelTo(vzView))//
				{
					continue;
				}
				else
				{
					// check if it makes a T
					if (bm.hasTConnection(bmContact[i], U(20), true))
						bIsMale=true;	
								
				if (bReportViews)
				{
					reportNotice("\n   Exclude rule " + nExcludeContactBeam + "   ");
					if (bIsMale) reportNotice("\n   The shopdraw beam is male, the contact is a female");
					else reportNotice("\n   The shopdraw beam is female, the contact is a male");
				}			
				// check exclude condition
				// 'excludeContactBeam;1' excludes male posts on any horizontal beam (default)
					if (nExcludeContactBeam==1 && nJapaneseOrientation==1 && !bIsMale && vxContact.isParallelTo(_ZW)) {continue;}
				// 'excludeContactBeam;2' excludes male posts on any horizontal or rising beam
					else if (nExcludeContactBeam==2 && (nJapaneseOrientation==1 || nJapaneseOrientation==3) && !bIsMale && vxContact.isParallelTo(_ZW)) {continue;}
				// 'excludeContactBeam;3' excludes male posts on any rising beam
					else if (nExcludeContactBeam==3 && (nJapaneseOrientation==3) && !bIsMale && vxContact.isParallelTo(_ZW)) {continue;}
				// 'excludeContactBeam;4' excludes horizontal beams on any rising beam
					else if (nExcludeContactBeam==4 && (nJapaneseOrientation==3) && !bIsMale && (!(vxContact.isParallelTo(_XW) || vxContact.isPerpendicularTo(_ZW)))) {continue;	}									
				// 'excludeContactBeam;5' excludes horizontal beams on any post
					else if (nExcludeContactBeam==5 && (nJapaneseOrientation==2) && !bIsMale && vxContact.isPerpendicularTo(_ZW)) {continue;	}													
				// 'excludeContactBeam;6' excludes horizontal beams on any post or rising beam
					else if (nExcludeContactBeam==6 && (nJapaneseOrientation==2 || nJapaneseOrientation==3) && !bIsMale && vxContact.isPerpendicularTo(_ZW)) {continue;	}									
					
				// alignment invalid	
					if (!pn.normal().isParallelTo(vzView))	{continue;}
					if (!pn.normal().isCodirectionalTo(vzView) && !bIsMale)
						sStereotypeInfo = "RightInfo";	
					else
						sStereotypeInfo = "LeftInfo";						
					
					if (bReportViews) reportNotice("\n   The contact beam is validated");
				}
				
				// contacts do not change posnum, so mirrored beams can have same posnum but different contacts
				// -> this feature can not be added
				//else if (!pn.normal().isCodirectionalTo(vzView))
				//	nColor = 254;
					
			// get the shape of the contacting beam		
				PlaneProfile pp = bmContact[i].realBody().shadowProfile(Plane(pn.ptOrg(), bmContact[i].vecX()));	
				PLine pl[] = pp.allRings();
				int bIsOp[] = pp.ringIsOpening();
				pp = PlaneProfile(CoordSys(pn.ptOrg(), vxView,vyView,vzView));
			// draw each contact ring	
				for (int r=0;r<pl.length();r++)
				{
					if (!bIsOp[r])
					{
						pl[r].projectPointsToPlane(pn, vxContact);//bmContact[i].vecX());
						DimRequestPLine dr(strParentKey,pl[r],nColor);
						dr.addAllowedView(vzView, bAlsoReverseDirection );  
						// draw the request if toggled
						if (nDrawContactSection>0)
							addDimRequest(dr);	
					// recompose the planeprofile for dimensioning	
						pp.joinRing(pl[r],_kAdd);	
					}			
				}
				
			// plane on the surface of the beam
				Plane pnSurface(bm.ptCen()+.5*bm.vecD(vyView)*bm.dD(vyView),bm.vecD(vyView));	
				LineSeg ls = pp.extentInDir(bmContact[i].vecD(vyView));		
				Point3d ptDim[] = {ls.ptStart(),ls.ptEnd()};
			
			// declare the _X0 vector of the tsl
				Vector3d vxTsl;
			
			// build the postfix string
				String sTxtPostFix;
				String sTxtPostFixSection;
				for (int m=0; m<mapOption.length();m++)
				{
					if (!mapOption.hasInt(m)) continue;
					int nIndex = mapOption.getInt(m);
					String sKey = mapOption.keyAt(m);
					if (bReportViews)reportNotice("\n   Option detected "+ sKey + ", " + nIndex);
					
					if (sKey == "addContactPos" && nIndex>0)
						sTxtPostFix =sTxtPostFix + bmContact[i].posnum();
					else if (sKey == "addContactName"&& nIndex>0)
						sTxtPostFix =sTxtPostFix +  bmContact[i].name();
					else if (sKey == "addContactSection"&& nIndex>0)	
					{
						sTxtPostFix=sTxtPostFix+"["+bmContact[i].dW() + "x" + bmContact[i].dH()+"]";
					}
					else if (sKey == "addContactZElevation"&& nIndex>0)
					{
						int nValidTypes[] = {_kTopPlate,_kMidPlate,_kRidge,_kTieBeam,_kBeam};// plates and tie beam are considered to be valid
						if (bmContact[i].vecX().isPerpendicularTo(_ZW) &&
							nValidTypes.find(bmContact[i].type())>-1)
						{
							double dHeight = _ZW.dotProduct(bmContact[i].ptCen()-_PtW);
							sTxtPostFix=sTxtPostFix+T("|Height (abbreviate)|")+ " " + (String)dHeight;
						}
					}
				// add the type of the tsl (if existant) or name to the dimpoint
					else if (sKey == "addContactTslName"&& nIndex>0)	
					{
						// evaluate which tsl is linked to both beams
						Entity entToolContact[] = bmContact[i].eToolsConnected();
						for( int t=0;t<entToolContact.length();t++ )
						{
						   TslInst tslContact = (TslInst)entToolContact[t];
							if( tslContact.bIsValid() && entTool.find(entToolContact[t])>-1 &&

								 sExcludeContactTslName.find(tslContact.scriptName().makeUpper())<0 &&
								 sExcludeContactTsl.find(tslContact.scriptName().makeUpper())<0)
							{
								String s = tslContact.map().getMap("TSLBOM").getString("Type");
								if (s.length()<1) s = tslContact.scriptName();
								sTxtPostFix=sTxtPostFix+s;	
							}		
						}
					}
				// add the type of the tsl (if existant) or name to the dimpoint
					else if (sKey == "addContactTslNameInSection"&& nIndex>0)	
					{
						// evaluate which tsl is linked to both beams
						Entity entToolContact[] = bmContact[i].eToolsConnected();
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
							}		
						}
					}

					sTxtPostFix=sTxtPostFix+" ";	
				}// next m							
	if (bReportViews)reportNotice("\n   Postfix collected = "+ sTxtPostFix);

			// add the point in viewX direction of contact					
				ptDim = Line(_Pt0,-vxView).orderPoints(ptDim);
				
			// add a different point for japanese horizontal or rising beams
				if (nJapaneseOrientation == 1 || nJapaneseOrientation == 3)
				{
					ptDim.setLength(1);
					ptDim[0] = ls.ptMid();		
				}	
				
				
		//---------------------------------						
				if(ptDim.length()>0 )
				{
					/*
					Vector3d  vProject = pn.vecY();
					if (vProject.isPerpendicularTo(pnSurface.normal()))	vProject = pn.vecX();
					ptDim[0] = Line(ptDim[0], vProject).intersect(pnSurface,0);
					*/
					// add extremes to it
					ptDim.setLength(1);
					
					// draw an extra info	
					if (sTxtPostFix.length()>0)
					{
						if (bReportViews)reportNotice("\n   Postfix send to "+sStereotypeInfo );
						int nSwapSides=-1;
						if (sStereotypeInfo=="RightInfo")nSwapSides*=-1;
						DimRequestPoint drInfo(strParentKey , ptDim[0], vxDimline, -vzView*nSwapSides);//nSwapSide*vyView
						drInfo.setStereotype(sStereotypeInfo );//
						drInfo.setNodeTextCumm(sTxtPostFix);	
						drInfo.addAllowedView(vyDimline,false);//bAlsoReverseDirection);
						addDimRequest(drInfo);

						DimRequestPoint drInfo2(strParentKey , ptDim[0]+vxBm*U(.1), vxDimline, -vzView*nSwapSides);//nSwapSide*vyView
						drInfo2.setStereotype(sStereotypeInfo);//
						drInfo2.setNodeTextCumm(" ");	
						drInfo2.addAllowedView(vyDimline,false);//bAlsoReverseDirection);+
						addDimRequest(drInfo2);						
						
						
						
					}						
					
					// dimension non males
					if(!bIsMale)
					{
						String sStereotype = "Left";
						String sStartEnd="Start";
						int nRefPointIndex=-1;
						int nSide=1;
						if (sStereotypeInfo=="RightInfo") 
						{	
							sStereotype = "Right";
							nSide =-1;
						}
						if(dDimFromStartEndLength > dEps && dDimFromStartEndLength <bm.solidLength())
						{
							if (abs(vxDimline.dotProduct(ptDim[0]-ptExtreme[0])) > 
							    abs(vxDimline.dotProduct(ptDim[0]-ptExtreme[1])) )
							{
								sStartEnd="End";
								ptDim.append(ptExtreme[1]);
								nRefPointIndex = ptDim.length()-1;
								
							}
							else
							{
								ptDim.append(ptExtreme[0]);
								nRefPointIndex = ptDim.length()-1;
							}
						}
						else
							ptDim.append(ptExtreme);	
							
						sStereotype = sStereotype +sStartEnd;
						if (bReportViews)reportNotice("\n   dimension non males with stereotype " + sStereotype);
						
						for (int p=0; p<ptDim.length(); p++)
						{ 
							DimRequestPoint dr(strParentKey, ptDim[p], vxDimline, nSide *-vyDimline);
							dr.setStereotype(sStereotype );		
							dr.addAllowedView(vzView, bAlsoReverseDirection);
							dr.setNodeTextCumm("<>");
							if (p==nRefPointIndex)
								dr.setIsChainDimReferencePoint(true);
							addDimRequest(dr); 	
						}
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
	Map mapMultipage;
	Entity entCollector = mapGenerator.getEntity("entCollector");
	if (entCollector.bIsValid()) 
	{
		// extreme points
		
		mapMultipage.setPoint3d("ptMin", ptExtreme[0] ) ;
		mapMultipage.setPoint3d("ptMax", ptExtreme[1]) ;	
		entCollector.setSubMap("mapMultipage",mapMultipage);
		entCollector.setSubMap("Options",mapOption);
	}	
	













#End
#BeginThumbnail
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
!V3,/
`

#End
