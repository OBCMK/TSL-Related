#Version 8
#BeginDescription
/// Version 1.6   th@hsbCAD.de   14.05.2009
/// supports Dialog driven setup of options
/// display of local chain dimensions enhanced




#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary>
/// Consumes any tool of type analyzed log notch
/// creates several dimrequests in dependency of tool subtype and viewing direction
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showIndividualDepth">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create an individual dimline for the depth of each tool closed to tool location.
/// Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.
/// </command>

/// <command name="showIndividualWidth">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create an individual dimline for the width of each tool closed to tool location.
/// Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.
/// </command>

/// <command name="showNotchReverse">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will create a reversed dimline for notch location.
/// The previously used stereotypes 'LogNotchReverse' is depreciated. The functionality has been replaced 
/// by the option 'Relative to Offset Direction' in the settings of the stereotype 'LogNotch'. The reversed
/// dimline will be shown on the opposite side.
/// </command>

/// <command name="showNotchAxis">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will only dimension the tool axis. This behaviour used to be the default in previous releases
/// of this tsl and should be activated as an option from now on.
/// </command>

/// <remark>
/// Uses the following Stereotypes: LogNotch, LogNotchReverse, SectionLeft
/// </remark>

/// <version  value="1.6" date="16march09"></version>

/// History
/// Version 1.6   th@hsbCAD.de   14.05.2009
/// bugfix depth side
/// Version 1.5   th@hsbCAD.de   14.05.2009
/// supports Dialog driven setup of options
/// display of local chain dimensions enhanced
/// Version 1.4   th@hsbCAD.de   16.03.2009
/// The previously used stereotypes 'LogNotchReverse' is depreciated. The functionality has been replaced 
/// by the option 'Relative to Offset Direction' in the settings of the stereotype 'LogNotch'. The reversed
/// dimline will be shown on the opposite side.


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
	String sCustomMapSettings[] = {"showIndividualDepth", "showIndividualWidth", "showNotchReverse", "showNotchAxis"};
	String sCustomMapTypes[] = {"int","int","int","int"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		
		PropString showIndividualDepth(0,sArNY,sCustomMapSettings[0]);// showIndividualDepth
		PropString showIndividualWidth(1,sArNY,sCustomMapSettings[1]);// showIndividualWidth
		PropString showNotchReverse(2,sArNY,sCustomMapSettings[2]);// showNotchReverse
		PropString showNotchAxis(3,sArNY,sCustomMapSettings[3]);// showNotchAxis

		showIndividualDepth.setDescription(T("|Creates an individual dimline for the depth of each tool closed to tool location.") + " " + 
			T("|Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.|"));
		showIndividualWidth.setDescription(T("|Creates an individual dimline for the width of each tool closed to tool location.") + " " + 
			T("|Otherwise all relevant dimpoints will be collected in one dimline at the head of the beam.|"));			
		showNotchReverse.setDescription(T("|Creates a reversed dimline for the notch location.|"));
		showNotchAxis.setDescription(T("|Dimensions only the tool axis.|"));
			
	// find value in _Map, if found, change the property values
		showIndividualDepth.set(sArNY[_Map.getString(sCustomMapSettings[0]).atoi()]);
		showIndividualWidth.set(sArNY[_Map.getString(sCustomMapSettings[1]).atoi()]);
		showNotchReverse.set(sArNY[_Map.getString(sCustomMapSettings[2]).atoi()]);
		showNotchAxis.set(sArNY[_Map.getString(sCustomMapSettings[3]).atoi()]);				

		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values

		// interpret the properties, and fill _Map
		_Map.setString(sCustomMapSettings[0],sArNY.find(showIndividualDepth,0));
		_Map.setString(sCustomMapSettings[1],sArNY.find(showIndividualWidth,0));
		_Map.setString(sCustomMapSettings[2],sArNY.find(showNotchReverse,0));
		_Map.setString(sCustomMapSettings[3],sArNY.find(showNotchAxis,0));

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



// check if the tsl will be executed in debug mode within the framework execution
	/*_kExecuteKey.makeUpper();	
	int n;	

	String sCustomMapSettingsUpper[0];
	for (int i=0;i<sCustomMapSettings.length();i++) 
		sCustomMapSettingsUpper.append(String(sCustomMapSettings[i]).makeUpper());
		
	while (_kExecuteKey.token(n)!="")
	{
		String sToken = _kExecuteKey.token(n);
		sToken.trimLeft();
		sToken.trimRight();
		sToken.makeUpper();
		if (sToken .find("DEBUG",0)>-1)
			mapOption.setInt("debug",true);
		else if (sCustomMapSettingsUpper.find(sToken)>-1 && sCustomMapSettingsUpper[sCustomMapSettingsUpper.find(sToken)].length() == sToken.length())
		{
			mapOption.setInt(sCustomMapSettings[sCustomMapSettingsUpper.find(sToken)],n+1);	
			//reportNotice("\n" + sCustomMapSettings[sCustomMapSettingsUpper.find(sToken)] +"= " + n+1);	
		}
		n++;	
	}*/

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
	
// dimside settings, default center
	int nSideOfDim = 1;
	nSideOfDim = mapOption.getInt("SideOfDim");	
	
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
		
		double dWH = bm.solidWidth();
		if (bm.vecD(vyView).isParallelTo(bm.vecZ()))
			dWH = bm.solidHeight();
		Point3d ptAdd;
		Point3d ptDim[0];
		ptDim.append(ptExtreme);	
		
		if (bShowXLocation && aln.vecSide().isPerpendicularTo(vzView))		
		{

			if(mapOption.getInt("showNotchAxis")>0)
				ptDim.append(aln.ptOrg());	
			else
			{
				ptDim.append(aln.ptOrg()-vxView * .5*aln.dXWidthInterior());
				ptDim.append(aln.ptOrg()+vxView * .5*aln.dXWidthInterior());	
				// check symmetry
				if (aln.nShoulderType() ==_kForward)
					ptDim.append(aln.ptOrg()-vxView * (aln.dXWidthSide()-.5*aln.dXWidthInterior()));
				else if (aln.nShoulderType() ==_kBackward)
					ptDim.append(aln.ptOrg()+vxView * (aln.dXWidthSide()-.5*aln.dXWidthInterior()));						
			}

			ptDim = Line(_Pt0,vxView).orderPoints(ptDim);	
			for (int p = 0; p < ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey , ptDim[p], vxView, vyView);
				dr.setStereotype("LogNotch");//
				dr.setNodeTextCumm("<>");// + sTxtPostFix);	
				dr.addAllowedView(vzView, TRUE); //vecView
				//dr.vis(nDebugColorCounter++); // visualize for debugging 
				if (p==0)
					dr.setIsChainDimReferencePoint(true);					
				addDimRequest(dr); // append to shop draw engine collector		
			}	
			
			// show also a reversed dimline of the notches
			if (mapOption.getInt("showNotchReverse")>0)
			{		
				ptDim = Line(_Pt0,-vxView).orderPoints(ptDim);
				for (int p = 0; p < ptDim.length();p++)
				{
					DimRequestPoint drReverse(strParentKey , ptDim[p], vxView, -vyView);
					drReverse.setStereotype("LogNotch");//
					drReverse.setNodeTextCumm("<>");// + sTxtPostFix);	
					drReverse.addAllowedView(vzView, TRUE); //vecView
					drReverse.vis(nDebugColorCounter++); // visualize for debugging 
					if (p==0)
						drReverse.setIsChainDimReferencePoint(true);				
					
					addDimRequest(drReverse); // append to shop draw engine collector	
	
				}	
			}			
			
		}
		if (bShowDepth && aln.vecSide().isPerpendicularTo(vzView))		
		{
			Line ln(aln.ptOrg(),bm.vecD(vyView));
			Point3d ptDim[0];			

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
			if (mapOption.getInt("showIndividualDepth")>0)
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
				dr.setMinimumOffsetFromDimLine(aln.dYWidthBeam());	
				addDimRequest(dr);
			}	
			// dump all depth's in one dimline			
			else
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

			ptAdd = ln.closestPointTo(bm.ptCen()-.5*bm.vecD(vyView)*dWH);
			ptAdd.vis(6);
			// filter on half logs
			if (abs(vyView.dotProduct(ptCen-ptAdd))<=.5*dWH+dEps)
				ptDim.append(ptAdd);		
			ptDim.append(ptDim[ptDim.length()-1]+bm.vecD(vyView)*aln.dYDepthHouse());	
			ptDim[ptDim.length()-1].vis(5);					
			ptAdd =ln.closestPointTo(bm.ptCen()+.5*bm.vecD(vyView)*dWH);
			// filter on half logs
			if (abs(vyView.dotProduct(ptCen-ptAdd))<=.5*dWH+dEps)
				ptDim.append(ptAdd);					
			ptDim.append(ptDim[ptDim.length()-1]-bm.vecD(vyView)*aln.dYDepthHouse());
			
			// show an indiviual depth dimline for each notch
			if (mapOption.getInt("showIndividualWidth")>0)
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
				dr.setMinimumOffsetFromDimLine(aln.dYWidthBeam());				
				addDimRequest(dr);
			}	
			// dump all depth's in one dimline			
			else
			{
				for (int p = 0; p < ptDim.length();p++)
				{
					DimRequestPoint dr(strParentKey , ptDim[p], -vyView, -vxView);
					dr.setStereotype("SectionLeft");//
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
				addDimRequest(dr);					
	
			}
					
		}// end showDepth				
	}// next v		




#End
#BeginThumbnail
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
110`4444`%%%%`!1110!__]E%
`

#End
