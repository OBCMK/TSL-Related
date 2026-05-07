#Version 7
#BeginDescription
Version 1.2   16. Mar 2006
   - new option 'first increment' will set the first increment independent from
     the regular increment
Version 1.1   11. Jan 2006
   - bugFix
Version 1.0   10. Jan 2006
   - labels loose material based on the name, section and incremental length of the beam





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	PropDouble dFirstIncr(1, U(250), T("First Increment Stocklength"));
	dFirstIncr.setDescription(T("Defines the first increment of the stocklength.") + " " + T("Valid Beams within the same range of an increment will receive the same label"));	
		
	PropDouble dIncr(0, U(300), T("Increment Stocklength"));
	dIncr.setDescription(T("Defines the increment of the stocklength.") + " " + T("Valid Beams within the same range of an increment will receive the same label"));	
	String sArMode[] = { T("all"), T("select type")};
	//PropString sMode(3,sArMode,T("Mode"),1);
	int nMode = 1;//sArMode.find(sMode);
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	sDimStyle.setDescription(T("Sets the dimstyle of the text display"));	
	//PropInt nColor (0,171,T("Color"));
	

	String sNameList[0];	
	String sLabelNameList[0];
	int nArColor[0], nColor = -2;
		
	String sArNY[] = {T("No"), T("Yes")};
	PropString sChangeColor(2,sArNY,T("Assign Color"));
	sChangeColor.setDescription(T("If enabled the color of all valid beams will be set to default color of referenced type"));
	int nChangeColor = sArNY.find(sChangeColor);
			
	PropString sUpdate(1,sArNY, T("Update from xml"),1);
	sUpdate.setDescription(T("Rereads the xml definition, enabled on insert"));
	String sPath = _kPathHsbCompany + "\\hsbName2Label.xml";
	
	Map mapTmp = _Map.getMap("Extended");
	if (sUpdate == sArNY[1])
		_Map.readFromXmlFile(sPath);
	_Map.setMap("Extended",mapTmp);

	for (int i=0; i<_Map.length(); i++) {
		if (_Map.hasString(i)) { //&& (_Map.keyAt(i)=="Key")
			sNameList.append(_Map.keyAt(i));
			sLabelNameList.append(_Map.getString(i));
			nArColor.append(_Map.getInt(_Map.keyAt(i) + "_Color"));
		}
	}
	
		
		
//on insert
	if(_bOnInsert){
		showDialog();
		/*Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of beams and/or sheets"),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			_GenBeam.append((GenBeam)ents[i]);*/
			
		String sCurrent = _kCurrentGroup.name();
		if (sCurrent == ""){
			reportNotice("\n" + T("Set group current at floor level."));		
			eraseInstance();
			return;
		}				
		//nMode = sArMode.find(sMode);
		if (nMode == 1){
			Beam bmType = getBeam(T("Select beam of desired type"));
			Map mapSub;
			mapSub.setString("hsbBeamTypeName", 	bmType.name());
			mapSub.setString("currentGroup", _kCurrentGroup);
			_Map.setMap("Extended", mapSub);
			
		}
	
		//_Pt0 = getPoint();
		//return;
	}

// restrict color index
	//if (nColor > 255 || nColor < -1) nColor.set(171);


	
// get all groups
	Group grAll[] = Group().allExistingGroups();
	String sCurrent;// = _kCurrentGroup.name();

// get beamtype for query
	String sBeamType = ""; //all types
	if (_Map.hasMap("Extended")){
		Map mapSub = _Map.getMap("Extended");
		sBeamType = mapSub.getString("hsbBeamTypeName");
		
		if (mapSub.hasString("currentGroup"))
			sCurrent = mapSub.getString("currentGroup");	
	}	

// assigning
	Group grCurrent(sCurrent);
	grCurrent.addEntity(_ThisInst,TRUE,0,'I');
	
// collect first level groups
	String sFirstLevel[0];
	for (int g = 0; g < grAll.length(); g++){
		String sNamePart = grAll[g].namePart(0);
		if (sFirstLevel.find(sNamePart)<0)
		 sFirstLevel.append( sNamePart );
	}
	
// collect all loose genbeams
	GenBeam gb[0];	
	for (int g = 0; g < sFirstLevel.length(); g++){
		Entity ents[0];
		ents = Group(sFirstLevel[g]).collectEntities(TRUE, GenBeam(), _kModelSpace);
		for (int s = 0; s < ents.length(); s++){
			GenBeam gbTmp = (GenBeam)ents[s];
			
			// check if loose from name
			int bIsLoose;
			String sGbName = gbTmp.name();
			sGbName.makeUpper();
			if (sGbName.find("LOOSE",0) > -1)
				bIsLoose = TRUE;
			
			// check valid type
			int bTypeIsValid = FALSE;
			if (sBeamType == "" || sBeamType == gbTmp.name())
				bTypeIsValid = TRUE;
				
			if (bIsLoose && bTypeIsValid){
				gb.append((GenBeam)ents[s]);	
			}
		}	
	}


// sort by length
	for (int i = 0; i < gb.length(); i++)	{
		for (int j = 0; j < gb.length()-1; j++)	{	
			double dL0 = gb[j].dL();
			double dL1 = gb[j+1].dL();	
			GenBeam gbTmp;
			if (dL0 < dL1){
				gbTmp = gb[j];
				gb[j] = gb[j+1];
				gb[j+1] = gbTmp;		
			}		
				
		}// next j
	}// next i

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	//dp.draw(scriptName(),_Pt0,_XW,_YW,0,0,_kDeviceX);	


// label it
	double dLow;
	double dMyWidth, dMyHeight;
	int nNameFound;
	String sPreFix; 
	
	if (gb.length() > 0){
		int nSeg = (gb[0].dL()+ dIncr - U(0.1) - dFirstIncr) / dIncr;	
		dLow = (nSeg-1) * dIncr + dFirstIncr;	
		dMyWidth = gb[0].dW();
		dMyHeight = gb[0].dH();		
		
		
		// find name abreviation
		String sName = gb[0].name();
		sName.makeUpper();
		nNameFound = sNameList.find(sName);
		String sErr;
		if (nNameFound < 0){
			sErr = sName + ": " + T("not found in indexing list!");
			sPreFix = sErr;
		}
		else if (_Map.hasInt(sName + "_Color"))	{
			nColor = _Map.getInt(sName + "_Color");
			sPreFix = sLabelNameList[nNameFound];
		}
		dp.color(nColor);
	}
	
	int nPostFix = 1;

	for (int i = 0; i < gb.length(); i++){
		gb[i].ptCen().vis(i);
		double dGbL = gb[i].dL();
		double dGbW = gb[i].dW();
		double dGbH = gb[i].dH();
		if (_bOnDebug) reportNotice("\n" + dGbL);
		if (dGbL  > dLow && dMyWidth == dGbW  && dMyHeight == dGbH )
			gb[i].setLabel(sPreFix  + nPostFix);		
		else{
			nPostFix++;
			gb[i].setLabel(sPreFix  + nPostFix);
			int nSeg = (gb[i].dL()+ dIncr - U(0.1) - dFirstIncr) / dIncr;	
			dLow = (nSeg-1) * dIncr + dFirstIncr;	
			dMyWidth = dGbW ;
			dMyHeight = dGbH ;				
		}
		
		if (nChangeColor)
			gb[i].setColor(nColor);
	}

// declare flag if qty of labeled instances has changed
	int bQtyHasChanged = FALSE;
	if (_Map.hasInt("Qty")){
		if (_Map.getInt("Qty") != gb.length())	
			bQtyHasChanged = TRUE;		
	}
	else
		bQtyHasChanged = TRUE;
	_Map.setInt("Qty", gb.length());


// reset grips if qty of beams to be labeled has changed
	if (bQtyHasChanged)
		_PtG.setLength(0);

// display labels
	for(int i = 0; i < gb.length(); i++){
		if (bQtyHasChanged)
			_PtG.append(gb[i].ptCen() + (_XW + _YW + _ZW)* dp.textHeightForStyle("O", sDimStyle));
		if (_PtG.length() > i)
			dp.draw(gb[i].label() , _PtG[i], _XW, _YW, 0,0,_kDeviceX);//		
	}
	
// set update mode		
	sUpdate.set(sArNY[0]);	





#End
#BeginThumbnail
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
%`H`__]D`
`





#End
