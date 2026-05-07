#Version 8
#BeginDescription
/// Version 1.7   th@hsbCAD.de   17.02.2010
/// new option 'NotchDimMode' added






#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary>
/// Consumes any tool of type analyzed analyzed log notch
/// creates several dimrequests in dependency of tool subtype and viewing direction
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showIndividualDepth">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create an individual dimline for the depth of each tool
/// 'showIndividualDepth;0 = at beam end <Default
/// 'showIndividualDepth;1 = closed to tool location'
/// 'showIndividualDepth;2 = do not show
/// </command>

/// <command name="showIndividualWidth">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create an individual dimline for the width of each tool
/// 'showIndividualWidth;0 = at beam end <Default
/// 'showIndividualWidth;1 = closed to tool location'
/// 'showIndividualWidth;2 = do not show
/// </command>

/// <command name="showNotchReverse">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create a reversed dimline for notch location. One can select if the notch should be
/// dimensioned before , centered or after the tool seen in the direction of the dimension line.
/// The previously used stereotypes 'LogNotchReverse' is depreciated. The functionality has been replaced 
/// by the option 'Relative to Offset Direction' in the settings of the stereotype 'LogNotch'. The reversed
/// dimline will be shown on the opposite side.
/// </command>

/// <command name="NotchDimMode">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will toggle between the following dimension modes:
/// 'NotchDimMode;0 = All' <Default
/// 'NotchDimMode;1 = First'
/// 'NotchDimMode;2 = Center'
/// 'NotchDimMode;3 = Last'
/// When using a reversed dimline the same mode will be used reversed.

/// </command>

/// <remark>
/// Uses the following Stereotypes: LogNotch, SectionLeft
/// </remark>

/// History
/// Version 1.7    th@hsbCAD.de   17.02.2010
/// derived from DiagonalNotch

// basics and props
	U(1,"mm");
	double dEps = U(0.1);

// on insert
	if (_bOnInsert) {
		
		_Beam.append(getBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}	
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"showIndividualDepth", "showIndividualWidth", "showNotchReverse","NotchDimMode"};
	String sCustomMapTypes[] = {"int","int","int","int"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sArNotchDimMode[] = {T("|All|"),T("|First Point|"),T("|Center|"),T("|Last Point|")};
		String sArIndividualDepthWidth[] = {T("|at beam head|"),T("|at tool|"),T("|do not show|")};
				
		PropString showIndividualDepth(0,sArIndividualDepthWidth,sCustomMapSettings[0]);// showIndividualDepth
		PropString showIndividualWidth(1,sArIndividualDepthWidth,sCustomMapSettings[1]);// showIndividualWidth
		PropString showNotchReverse(2,sArNY,sCustomMapSettings[2]);// showNotchReverse
		PropString NotchDimMode(3,sArNotchDimMode,sCustomMapSettings[3]);// NotchDimMode

		showIndividualDepth.setDescription(T("|Creates an individual dimline for the depth of each tool closed to tool location.") + " " + 
			T("|Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.|"));
		showIndividualWidth.setDescription(T("|Creates an individual dimline for the width of each tool closed to tool location.") + " " + 
			T("|Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.|"));			
		showNotchReverse.setDescription(T("|Creates a reversed dimline for the notch location.|"));
		NotchDimMode.setDescription(T("|Sets the mode which point along the x-axis will be dimensioned|"));
					
	// find value in _Map, if found, change the property values
		showIndividualDepth.set(sArIndividualDepthWidth[_Map.getString(sCustomMapSettings[0]).atoi()]);
		showIndividualWidth.set(sArIndividualDepthWidth[_Map.getString(sCustomMapSettings[1]).atoi()]);
		showNotchReverse.set(sArNY[_Map.getString(sCustomMapSettings[2]).atoi()]);			
		NotchDimMode.set(sArNotchDimMode[_Map.getString(sCustomMapSettings[3]).atoi()]);	


		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map

		nInd = sArIndividualDepthWidth.find(showIndividualDepth,0); 		if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
		nInd = sArIndividualDepthWidth.find(showIndividualWidth,0); 		if (nInd>0)  _Map.setString(sCustomMapSettings[1],nInd);
		nInd = sArNY.find(showNotchReverse,0); 								if (nInd>0)  _Map.setString(sCustomMapSettings[2],nInd);
		nInd = sArNotchDimMode.find(NotchDimMode,0); 						if (nInd>0)  _Map.setString(sCustomMapSettings[3],nInd);

		return;
	}

// Compose a _Map from the beam, in case the Tsl is appended to the database.
// The contents of the Map should be equal to the _Map generated by the shopdraw machine.
	if (_ThisInst.handle()!="") { // if handle is not empty, then instance is database resident
		reportMessage("\nRecompose map from beam entity");
		Beam bm = _Beam0; // should always be valid for an E-type 
			
		// get a relevant tool, and store it inside the _Map->ToolList
		AnalysedTool tools[] = bm.analysedTools(_bOnDebug); // 1 means verbose reportMessage 
		AnalysedLogNotch alns[]= AnalysedLogNotch().filterToolsOfToolType(tools);
		int nIndClosest = AnalysedLogNotch().findClosest(alns,_Pt0);
		if (nIndClosest>=0)
		{
			// found a close tool. Compose _Map as if it was coming from the shopdraw machine
			Map mpToolList = AnalysedTool().convertToMap(alns[nIndClosest]);
			_Map.setMap(_kAnalysedTools,mpToolList);
		}
		else 
		{
			reportMessage("\nNo tool found. Instance erased.");
			eraseInstance(); // no appropriate tool found
			return;
		}
	}
	
// get the tools from _Map
	AnalysedTool tools[] = AnalysedTool().convertFromSubMap(_Map,_kAnalysedTools,_bOnDebug); // 2 means verbose reportNotice 
	AnalysedLogNotch alns[]= AnalysedLogNotch().filterToolsOfToolType(tools);
	int nIndClosest = AnalysedLogNotch().findClosest(alns,_Pt0);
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
	int nNotchDimMode = mapOption.getInt("NotchDimMode");
	
// the tool	
	AnalysedLogNotch aln = alns[nIndClosest];	
	String sToolSubtype = aln.toolSubType();
		
// the manipulated genbeam
	GenBeam gb = aln.genBeam();
	Beam bm =(Beam)gb;

// the bm coordsys (aligned for hip and valley rafters for aligned projected views
	Vector3d vxBm,vyBm,vzBm;
	vxBm = bm.vecX();
	vyBm = bm.vecY();
	vzBm = bm.vecZ();	
	if (!vxBm.isPerpendicularTo(_ZW) && !vxBm.isPerpendicularTo(_XW) && vxBm.dotProduct(_ZW)<0 &&
	 (bm.type()==_kHipRafter || bm.type()==_kValleyRafter))
	{
		vxBm*=-1;
		vyBm*=-1;	
	}	
	vxBm.vis(_Pt0,2);vyBm.vis(_Pt0,3);vzBm.vis(_Pt0,150);							
	Point3d ptCen = bm.ptCenSolid();
	double dLenSolid = bm.solidLength();

// subtype cases
	int bShowXLocation;
	int bShowDepth;
	int bShowWidth;
	
	String sArType[] = {_kALNPerpendicular, _kALN5Axis};
	int nType = sArType.find(sToolSubtype);	
	if (nType ==0)//_kADPerpendicular)
	{
		bShowXLocation=true;
		bShowDepth=true;
		bShowWidth=true;	
	}
	
	if (mapOption.getInt(sCustomMapSettings[0])==2) bShowDepth = false;
	if (mapOption.getInt(sCustomMapSettings[1])==2) bShowWidth = false;
				
// parent key and debug color
	String strParentKey = String(aln.ptOrg()) + sToolSubtype ; // unique key for the tool
	int nDebugColorCounter = 1;	
	
// possible view directions in length
	Vector3d vArView[] = {vyBm, -vzBm};//
	Vector3d vxView,vyView,vzView;
	vxView = vxBm;


	
	
// loop view directions
	int nSwapSide=1;
	for (int v=0; v<vArView.length(); v++) 
	{
		Vector3d vzView = -vArView[v];
		Vector3d vyView = vxView.crossProduct(vzView);	

		
		
		
		
				
		if (bShowXLocation && aln.vecSide().isPerpendicularTo(vzView))		
		{
			Point3d ptDim[0];
			ptDim.append(ptExtreme);
			if (nNotchDimMode<2)// all or first
				ptDim.append(aln.ptOrg()-vxView * .5*aln.dXWidthInterior());
			if (nNotchDimMode==0 || nNotchDimMode==3)// all or last
				ptDim.append(aln.ptOrg()+vxView * .5*aln.dXWidthInterior());	
			if (nNotchDimMode==2)// center
				ptDim.append((aln.ptOrg()-vxView * .5*aln.dXWidthInterior()+aln.ptOrg()+vxView * .5*aln.dXWidthInterior())/2);
			
			ptDim = Line(_Pt0,vxView).orderPoints(ptDim);	
			for (int p = 0; p < ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey , ptDim[p], vxView, vyView);
				dr.setStereotype("LogNotch");//
				if(p==0)
					dr.setNodeTextCumm("");				
				else
					dr.setNodeTextCumm("<>");// + sTxtPostFix);	
				dr.addAllowedView(vzView, TRUE); //vecView
				dr.vis(nDebugColorCounter++); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector		
			}

			// show also a reversed dimline of the notches
			if (mapOption.getInt("showNotchReverse")>0)
			{	
				// recollect points if not set to ALL	
				if (nNotchDimMode!=0)
				{
					ptDim.setLength(0);	
					ptDim.append(ptExtreme);
					if (nNotchDimMode<2)// all or first
						ptDim.append(aln.ptOrg()+vxView * .5*aln.dXWidthInterior());
					if (nNotchDimMode==0 || nNotchDimMode==3)// all or last
						ptDim.append(aln.ptOrg()-vxView * .5*aln.dXWidthInterior());	
					if (nNotchDimMode==2)// center
						ptDim.append((aln.ptOrg()-vxView * .5*aln.dXWidthInterior()+aln.ptOrg()+vxView * .5*aln.dXWidthInterior())/2);
					
				}
				

				ptDim = Line(_Pt0,-vxView).orderPoints(ptDim);
				for (int p = 0; p < ptDim.length();p++)
				{
					DimRequestPoint drReverse(strParentKey , ptDim[p], vxView, -vyView);
					drReverse.setStereotype("LogNotch");//
					if (p==0)
						drReverse.setIsChainDimReferencePoint(true);					
					if (p==0)
						drReverse.setNodeTextCumm("");
					else
						drReverse.setNodeTextCumm("<>");// + sTxtPostFix);	
					drReverse.addAllowedView(vzView, TRUE); //vecView
					drReverse.vis(nDebugColorCounter++); // visualize for debugging 
				
					
					addDimRequest(drReverse); // append to shop draw engine collector	
	
				}	
			}

		}
		if (bShowDepth && aln.vecSide().isPerpendicularTo(vzView))
		{
			Line ln(aln.ptOrg(),bm.vecD(vyView));
			Point3d ptDim[0];			

			double dWH = bm.solidWidth();
			if (bm.vecD(vyView).isParallelTo(bm.vecZ()))
				dWH = bm.solidHeight();
			Point3d ptAdd;

			ptDim.append(ln.closestPointTo(ptCen-.5*bm.vecD(vyView)*dWH));				
			ptAdd = ptDim[ptDim.length()-1]+bm.vecD(vyView)*aln.dZDepthTop();
			// filter on half logs
			if (abs(vyView.dotProduct(ptCen-ptAdd))<=.5*dWH)
				ptDim.append(ptAdd);	
			ptDim.append(ln.closestPointTo(ptCen+.5*bm.vecD(vyView)*dWH));
			ptAdd = ptDim[ptDim.length()-1]-bm.vecD(vyView)*aln.dZDepthBottom();
			// filter on half logs
			if (abs(vyView.dotProduct(ptCen-ptAdd))<=.5*dWH)
			ptDim.append(ptAdd);			

			
			// show an indiviual depth dimline for each notch
			if (mapOption.getInt("showIndividualDepth")==1)
			{		
				Vector3d vyDimline = vxView;
				if (vxBm.dotProduct(aln.ptOrg()-ptCen)>0) vyDimline *=-1;
				Vector3d vxDimline = vyDimline.crossProduct(vzView);
				
				DimRequestChain dr(strParentKey, vxDimline, vyDimline , _kDimPar, _kDimNone); 
				dr.setStereotype("SectionLeft");				
				for (int p = 0; p < ptDim.length();p++)
				{
					// suppress the '0' for chain's and deltas
					if (p==0)	dr.addNode(ptDim[p],"","");	
					else		dr.addNode(ptDim[p],"<>","<>");
				}
				dr.addAllowedView(vzView, TRUE); 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(dWH);	
				addDimRequest(dr);				
				
			}	
			// dump all depth's in one dimline			
			else if (mapOption.getInt("showIndividualDepth")==0)
			{
				for (int p = 0; p < ptDim.length();p++)
				{
					DimRequestPoint dr(strParentKey , ptDim[p], vyView, -vxView);
					dr.setStereotype("SectionLeft");//
					dr.addAllowedView(vzView, TRUE); //vecView
					addDimRequest(dr); // append to shop draw engine collector		
				}// next p	
			}// end one dimline			
		}// end showDepth	
		if (bShowWidth && aln.vecSide().isParallelTo(vzView))		
		{
			Line ln(aln.ptOrg(),bm.vecD(vyView));
			Point3d ptDim[0];			

			double dWH = bm.solidWidth();
			if (bm.vecD(vyView).isParallelTo(bm.vecZ()))
				dWH = bm.solidHeight();
			Point3d ptAdd;

			ptAdd = ln.closestPointTo(ptCen-.5*bm.vecD(vyView)*dWH);
			// filter on half logs			
			if (abs(vyView.dotProduct(ptAdd-ptCen))<=.5*dWH)
				ptDim.append(ptAdd);
			
			ptDim.append(ptDim[ptDim.length()-1]+bm.vecD(vyView)*aln.dYDepthHouse());	
			
			ptAdd = ln.closestPointTo(ptCen+.5*bm.vecD(vyView)*dWH);
			if (abs(vyView.dotProduct(ptAdd-ptCen))<=.5*dWH)
				ptDim.append(ptAdd);					
			ptDim.append(ptDim[ptDim.length()-1]-bm.vecD(vyView)*aln.dYDepthHouse());
			
			// show an indiviual depth dimline for each notch
			if (mapOption.getInt("showIndividualWidth")==1)
			{
				Vector3d vyDimline = vxView;
				if (vxBm.dotProduct(aln.ptOrg()-ptCen)>0) vyDimline *=-1;
				Vector3d vxDimline = vyDimline.crossProduct(vzView);
				DimRequestChain dr(strParentKey, vxDimline, vyDimline , _kDimPar, _kDimNone); 
				dr.setStereotype("SectionLeft");				
				for (int p = 0; p < ptDim.length();p++)
				{
					// suppress the '0' for chain's and deltas
					if (p==0)	dr.addNode(ptDim[p],"","");	
					else		dr.addNode(ptDim[p],"<>","<>");
				}
				dr.addAllowedView(vzView, TRUE);			 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(0);	
				addDimRequest(dr);
			}
			// dump all depth's in one dimline			
			else if (mapOption.getInt("showIndividualWidth")==0)
			{
				for (int p = 0; p < ptDim.length();p++)
				{
					DimRequestPoint dr(strParentKey , ptDim[p], vyView, -vxView);
					dr.setStereotype("SectionLeft");//
					//dr.setNodeTextCumm("<>");
					dr.addAllowedView(vzView, TRUE); //vecView
					addDimRequest(dr); // append to shop draw engine collector		
				}// next p	
			}// end one dimline	
			
			
			// add asymmetry dim line in plan view
			if (aln.nShoulderType() !=_kCentered)
			{
				Point3d ptDim[0];
				ptDim.append(aln.ptOrg()-vxView * .5*aln.dXWidthInterior());
				ptDim.append(aln.ptOrg()+vxView * .5*aln.dXWidthInterior());
				DimRequestChain dr (strParentKey,-vxView, vyView, _kDimPar, _kDimNone); 
				dr.setStereotype("SectionLeft");

				// check symmetry
				if (aln.nShoulderType() ==_kForward)
					ptDim.append(aln.ptOrg()-vxView * (aln.dXWidthSide()-.5*aln.dXWidthInterior()));
				else if (aln.nShoulderType() ==_kBackward)
					ptDim.append(aln.ptOrg()+vxView * (aln.dXWidthSide()-.5*aln.dXWidthInterior()));

				for (int p = 0; p < ptDim.length();p++)
				{
					// suppress the '0' for chain's and deltas
					if (p==0)	dr.addNode(ptDim[p],"","");	
					else		dr.addNode(ptDim[p],"<>","<>");
				}

				dr.addAllowedView(vzView, TRUE); 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(0);
		//		addDimRequest(dr);					
	
			}





























			
		}// end showDepth				
	}// next v		








#End
#BeginThumbnail


#End
