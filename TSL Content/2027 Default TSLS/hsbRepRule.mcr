#Version 8
#BeginDescription
version value="1.21" date="12mar15" author="th@hsbCAD.de"> 
bugfix writing dxx file
debug message disabled 
storing definition update fixed















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 21
#KeyWords 
#BeginContents
/// History
///<version value="1.21" date="12mar15" author="th@hsbCAD.de"> bugfix writing dxx file </version>
///<version value="1.20" date="10feb15" author="th@hsbCAD.de"> debug message disabled </version>
///<version value="1.18" date="24sep14" author="th@hsbCAD.de"> storing definition update fixed </version>
///<version value="1.17" date="16sep14" author="th@hsbCAD.de"> assembly path changed to utilities </version>
///<version value="1.16" date="16sep13" author="th@hsbCAD.de"> custom command to toggle vibilty</version>
///<version value="1.15" date="06sep13" author="th@hsbCAD.de"> supports e-type </version>

// constants
	U(1,"mm");
	double dEps = U(0.1);
	int bDebug = false;
	
	String strAssemblyPath = _kPathHsbInstall +"\\Utilities\\hsbReplicator\\hsbReplicator.dll";
	String strType = "hsbSoft.Tsl.hsbReplicator.TslDialogs";

// categories	
	String sCategoryAlignment = T("|Alignment|");
	String sCategoryTranslation = T("|Transformation|");
	String sCategoryRotation = T("|Rotation|");
	String sCategoryAssignment = T("|Assignment|");	

	String sSelections[0];
	sSelections.append(T("|Insertion Point|"));	
	sSelections.append(T("|E-Type|"));//	1: E-Type, Auswahl 1 GenBeam
	sSelections.append(T("|T-Type|"));//	2: T-Type, Auswahl 2 GenBeams		
	sSelections.append(T("|Element Wall|"));//	3: Wandgrundriss, UK, Auswahl Element		
	sSelections.append(T("|Stud of Element|"));//	4: Stütze UK Element, Auswahl Stütze (Stütze muss zu einem Wandelement gehören)		
	sSelections.append(T("|Beam intersecting Element|"));//	5: 

	//sSelections.append(T("|T-Type|"));//	9: Zone 0 UK Element+FBA, Auswahl Element + Raum			
	//sSelections.append(T("|T-Type|"));//	10: Wandgrundriss, UK Element+FBA, Auswahl Element + Raum
	//sSelections.append(T("|T-Type|"));//	11: Stütze UK+FBA Raum, Auswahl Stütze +Raum					

// properties
	PropString sModel(3,dwgName(),T("|Model|"));
	sModel.setReadOnly(true);	

	PropString sSelection(0,sSelections,T("|Selection Method|"));
	sSelection.setDescription(T("|Specifies the selection method of dependent entities.|"));


	String sHAligns[] = {T("|Left|"), T("|Center|"), T("|Right|")};
	String sHAlignName = T("|horizontal|");
	PropString sHAlign(1,sHAligns,sHAlignName);
	sHAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));
	sHAlign.setCategory(sCategoryAlignment);
	
	String sVAligns[]= {T("|Bottom|"), T("|Center|"), T("|Top|")};
	String sVAlignName = T("|vertical|");
	PropString sVAlign(2,sVAligns,sVAlignName);
	sVAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));
	sVAlign.setCategory(sCategoryAlignment);

	String sPropNamesD[0];
	sPropNamesD.append( "X-" +T("|Offset|"));		PropDouble dX(0,0,sPropNamesD[sPropNamesD.length()-1]);	dX.setCategory(sCategoryTranslation );
	sPropNamesD.append( "Y-" +T("|Offset|"));		PropDouble dY(1,0,sPropNamesD[sPropNamesD.length()-1]);	dY.setCategory(sCategoryTranslation );
	sPropNamesD.append( "Z-" +T("|Offset|"));		PropDouble dZ(2,0,sPropNamesD[sPropNamesD.length()-1]);	dZ.setCategory(sCategoryTranslation );
	sPropNamesD.append( "X-" +T("|Angle|"));		PropDouble dAngleX(3,0,sPropNamesD[sPropNamesD.length()-1]);	dAngleX.setCategory(sCategoryRotation);
	sPropNamesD.append( "Y-" +T("|Angle|"));		PropDouble dAngleY(4,0,sPropNamesD[sPropNamesD.length()-1]);	dAngleY.setCategory(sCategoryRotation);
	sPropNamesD.append( "Z-" +T("|Angle|"));		PropDouble dAngleZ(5,0,sPropNamesD[sPropNamesD.length()-1]);	dAngleZ.setCategory(sCategoryRotation);			

		
	String sLayerChars[] = {'I', 'E','J','T','Z'};
	String sLayers[] = { "I - " + T("|Info|"),"E - " + T("|Element|"), "J - " + T("|Wall-Info|"), "T - " + T("|Tool|"),"Z - " + T("|Zone|")};	
	PropString sLayer(4,sLayers,T("|Sub-Layer|"));
	sLayer.setCategory(sCategoryAssignment);
		
	String sAddToGroupName =T("|add to Group|");
	PropString sAddToGroup(5,"",sAddToGroupName );
	sAddToGroup.setDescription(T("|Specifies an additional group assignment. At least one group must contain the given string in the same level as the main dependent group assignment.|"));
	sAddToGroup.setCategory(sCategoryAssignment);
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// consume execute key
		String sExeKey = _kExecuteKey;
		sExeKey.makeUpper();
		if (sExeKey.find("SHOWMANAGER",0)>-1)
		{
			ModelMapComposeSettings mmComposeFlags;
			ModelMap mm;
			mm.dbComposeMap(mmComposeFlags);		
			Map mapIn = mm.map();
			
			String sArgument = sExeKey; // need to be in format SHOWMANAGER?<FamilyName>
			String sArguments[0]; 
			while (sArgument.length()>0 || sArgument.find("?",0)>-1)
			{
				String sToken = sArgument.token(0,"?");	
				sToken.trimLeft().trimRight();
				sArguments.append(sToken);
				
				int x = sArgument.find("?",0);
				sArgument.delete(0,x+1);
				sArgument.trimLeft();	
				if (x==-1)
					sArgument = "";	
			}			
			if (sArgument.length()>1)
				mapIn.setString("FamiliyName", sArguments[1]);
				
			Map mapOut = callDotNetFunction2(strAssemblyPath, strType, "RepManager", mapIn);
			//mapOut.writeToDxxFile(_kPathDwg+"\\manager.dxx" );
			eraseInstance();
			return;
		}	
		else
		{
		// load the entry which is given or the lastinserted
			String sEntryName = T("|_LastInserted|");
			if (sEntryName!=_kExecuteKey && _kExecuteKey.length()>0)
				sEntryName=_kExecuteKey;
			setPropValuesFromCatalog(sEntryName);
			sModel.set(dwgName());
			setCatalogFromPropValues(sEntryName);
			showDialog("");	
	
		// get the selection type
			int nSelection = sSelections.find(sSelection);
	
	
		// special selection type selection
			Point3d ptRef;
			if (nSelection == 1)// E-Type
			{
				_Beam.append(getBeam());
				_PtG.append(getPoint(T("|Select reference point|")));				
			}
			else if (nSelection == 2)// T-Type
			{
				_Beam.append(getBeam(T("|Select male beam|")));
				_Beam.append(getBeam(T("|Select female beam|")));			
			}
				
		// select the model entities
			PrEntity ssE(T("|Select model entity(s)|"), Entity());
			if (ssE.go())
				_Entity.append(ssE.set());
			if (_Entity.length()<1)
			{
				reportMessage(T("|You have to select at least one entity which will be displayed in model.|") + " " + T("|Please try again.|"))	;
				eraseInstance();
				return;
			}
	
		//// select optional tooling entities
			//PrEntity ssDef(T("|Select tool entity(s)|") + " " + T("|(optional)|"), Entity());
			//Entity entsDef[0];
			//if (ssDef.go())
				//entsDef.append(ssDef.set());
			//_Entity.append(entsDef);	
		}
		// END definition mode
		_Pt0 = getPoint();	
		
				
		return;	
	}	
// END onInsert________________________________________________________________________________________________________________________________________________	

	
// on mapIO
	if (_bOnMapIO)
	{
		int bDebugIO=false;
		//if (bDebugIO)reportMessage("\n" + scriptName() + " mapIO call...");
		Map mapIn, mapOut,mapIOIn=_Map;	
		
		int nFunction = mapIOIn.getInt("Function");// 0 = default block query
		if (bDebugIO)reportMessage("\nFunction call " +nFunction);
		
	// function 0: collect members and selected member
		if (nFunction ==0)
		{		
		// compose an empty ModelMap
			;	
			ModelMapComposeSettings mmComposeFlags;
			ModelMap mm;
			mm.dbComposeMap(mmComposeFlags);			
			mapIn=mm.map();
		
		// the argument(executekey) can contain the family name and optional the member and catalog name
			String sArgument = mapIOIn.getString("Argument"); // need to be in format <FamilyName>?<MemberName>?[optional]<CatalogEntryName>?[optional]SelectionMethodIndex
			String sArguments[0]; 
			while (sArgument.length()>0 || sArgument.find("?",0)>-1)
			{
				String sToken = sArgument.token(0,"?");	
				sToken.trimLeft().trimRight();
				sArguments.append(sToken);
				
				int x = sArgument.find("?",0);
				sArgument.delete(0,x+1);
				sArgument.trimLeft();	
				if (x==-1)
					sArgument = "";	
			}
	
		// set family, member and entry name	
			String sFamilyName,sThisMember, sEntryName,sOpmScriptName;
			int nSelection=-1;
			if (sArguments.length()>0) sFamilyName= sArguments[0];
			if (sArguments.length()>1) sThisMember= sArguments[1];
			if (sArguments.length()>2) sEntryName= sArguments[2];
			if (sArguments.length()>3) nSelection= sArguments[3].atoi();

			if (bDebugIO)reportMessage("\n   " + scriptName() + " reports\n      Family Name:" + sFamilyName +"\n      Member Name:" + sThisMember+ "\n      Entry Name:" + sEntryName+ "\n      Selection:" + nSelection);	
	
		// collect members of the family, if no valid family name is given it will collect all
			mapIn.setString("familyName",sFamilyName);
			mapOut = callDotNetFunction2(strAssemblyPath, strType, "GetFamilyBlocks", mapIn);
			mapOut.setString("MemberName",sThisMember);
			mapOut.setInt("SelectionType",nSelection);
			
		}// END  function 0			
		
		_Map=mapOut;
		//if (bDebugIO)reportMessage("\n   Function " +nFunction + " reports "  + _Map.getMap("Memnber[]"));
		return;		
	}
// end mapIO	____________________________________________________________________________________________________   end mapIO


	if (_bOnDbCreated)setExecutionLoops(2);

// the selection type may not be changed when inserted
	sSelection.setReadOnly(true);
	
// the display size
	double dTxtH = U(30);


// trigger add entities	
	String sTriggerAddEntity= T("|Add entity(s)|");
	addRecalcTrigger(_kContext, sTriggerAddEntity);
	if (_bOnRecalc && _kExecuteKey==sTriggerAddEntity)
	{
	// collect linekd entities
		Entity entsThis[] = _ThisInst.entity();
		GenBeam gbsThis[]=_ThisInst.genBeam();
		for (int e=0;e<gbsThis.length();e++)entsThis.append(gbsThis[e]);	
		
	// prompt user		
		PrEntity ssE(T("|Select entity(s)|"), Entity());
		Entity ents[0];  		
		if (ssE.go())
	    	ents = ssE.set();
	
	// assign entities
		for (int e=0;e<ents.length();e++)
		{
			int n = entsThis.find(ents[e]);
			if (n<0)
			{
				if (ents[e].bIsKindOf(Beam()))
					_Beam.append((Beam)ents[e]);
				else if (ents[e].bIsKindOf(Sheet()))
					_Sheet.append((Sheet)ents[e]);
				else if (ents[e].bIsKindOf(Sip()))
					_Sip.append((Sip)ents[e]);
				else 
					_Entity.append(ents[e]);					
			}		
		}// next e ent
		setExecutionLoops(2);
	}

// trigger remove entities	
	String sTriggerRemoveEntity= T("|Remove entity(s)|");
	addRecalcTrigger(_kContext, sTriggerRemoveEntity);
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveEntity)
	{
	// prompt user		
		PrEntity ssE(T("|Select entity(s)|"), Entity());
		Entity ents[0];  		
		if (ssE.go())
	    	ents = ssE.set();
	
	// remove entities
		for (int e=0;e<ents.length();e++)
		{
			
			int n;
			n= _Beam.find(ents[e]);
			if (n>-1){	_Beam.removeAt(n);	continue;}

			n= _Sheet.find(ents[e]);	
			if (n>-1){	_Sheet.removeAt(n);	continue;}
			
			n= _Sip.find(ents[e]);
			if (n>-1){	_Sip.removeAt(n);	continue;}
						
			n= _Entity.find(ents[e]);
			if (n>-1){	_Entity.removeAt(n);	continue;}
		}// next e ent
		setExecutionLoops(2);
	}
	addRecalcTrigger(_kContext, "____________________");

// define double click action execute key
	String sDoubleClickAction = "TslDoubleClick";
	
// trigger show only linekd entities	
	String sTriggerShowLinked = T("|Show only linked entities|");
	addRecalcTrigger(_kContext, sTriggerShowLinked);
	
	if (_bOnRecalc && ( _kExecuteKey==sTriggerShowLinked ||  _kExecuteKey==sDoubleClickAction))
	{
		Entity ents[] = Group().collectEntities(true, Entity(),_kModelSpace);
		Entity entsThis[] = _ThisInst.entity();
		GenBeam gbsThis[]=_ThisInst.genBeam();
		for (int e=0;e<gbsThis.length();e++)entsThis.append(gbsThis[e]);		
		Entity entsRules[0];
		String sMyScriptName = _ThisInst.scriptName();
		for (int e=0;e<ents.length();e++)
			if (ents[e].bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)ents[e];
				if (tsl.scriptName() == sMyScriptName)	
					entsRules.append(ents[e]);
			}
	
	// loop all entities and set visibilty: rules will be visible and if morre than rule exists only entities of thisInst rule will be visible	
		for (int e=0;e<ents.length();e++)
		{
			if (entsThis.find(ents[e])>-1 || entsRules.find(ents[e])>-1)
				ents[e].setIsVisible(true);
			else
				ents[e].setIsVisible(false);			
		}
	}

// trigger show all entities	
	String sTriggerShowAll= T("|Show all entities|");
	addRecalcTrigger(_kContext, sTriggerShowAll);
	if (_bOnRecalc && _kExecuteKey==sTriggerShowAll)
	{
		Entity ents[] = Group().collectEntities(true, Entity(),_kModelSpace);	
		for (int e=0;e<ents.length();e++)
			ents[e].setIsVisible(true);
	}

// declare some potential variables
	Beam bm0 , bm1;

// set the model by dwg name	
	if (sModel != dwgName())sModel.set(dwgName());

// relocate grips independent from _Pt0
	if (_kNameLastChangedProp == "_Pt0")
	{
		for (int i=0;i<_PtG.length();i++)
			if (_Map.hasVector3d("vecPtG"+i))
				_PtG[i] = _PtW+ _Map.getVector3d("vecPtG"+i);
	}

// store the layer char in map
	int nLayer = sLayers.find(sLayer,0);
	_Map.setString("LayerChar", sLayerChars[nLayer]);
	
// get the selection type
	//sSelection.setReadOnly(true);
	int nSelection = sSelections.find(sSelection);

	if (nSelection ==1)// E-Type________________________________________________________________________________________________E-Type
	{
	// get X0 equivalent	
		bm0 = _Beam[0];
		Vector3d vecX0 = bm0.vecX();
		Vector3d vecZ0 = bm0.vecZ();
		if (vecX0.dotProduct(_PtG[0]-bm0.ptCen())<0)
			vecX0*=-1;	
		Vector3d vecY0 = vecX0.crossProduct(-vecZ0);
		_PtG[0] = Line(bm0.ptCen(), vecX0).closestPointTo(_PtG[0]);

		if (_bOnDebug)
		{
			CoordSys cs(_PtG[0], vecX0, vecY0, vecZ0);
			cs.vis(2);	
		}

		_Map.setPoint3d("Pt0", _PtG[0]);		
		_Map.setVector3d("X0", vecX0);
		_Map.setVector3d("Y0", vecY0);
		_Map.setVector3d("Z0", vecZ0);
			
		//Vector3d vecX0 = _Map.getVector3d("X0");

		/*
	// query ECS Marker	
		Entity ents[] = Group().collectEntities(true, EcsMarker(),_kModelSpace);
		EcsMarker ecs;
		for (int e=0;e<ents.length();e++)
			if (ents[e].bIsKindOf(EcsMarker()))
			{
				ecs = (EcsMarker)ents[e];
				break;	
			}
		
	// if no ECS marker found add one corresponding to the _X0/_Z= of E-Type
		if (!ecs.bIsValid())
		{
			bm0 = _Beam[0];
			Vector3d vecX0 = bm0.vecX();
			Vector3d vecZ0 = bm0.vecZ();
			if (vecX0.dotProduct(_PtG[0]-bm0.ptCen())<0)
				vecX0*=-1;	
			Vector3d vecY0 = vecX0.crossProduct(-vecZ0);
			_PtG[0] = Line(bm0.ptCen(), vecX0).closestPointTo(_PtG[0]);
			CoordSys cs(_PtG[0], vecX0, vecY0, vecZ0);
			ecs.dbCreate(cs);
		}	
		
		*/	
	
		_Beam[0].vecZ().vis(_Beam[0].ptCen(),150);	
	}
	else if (nSelection ==2)// T-Type________________________________________________________________________________________________T-Type
	{
	// get X0 equivalent	
		bm0 = _Beam[0];
		bm1 = _Beam[1];
		
		Vector3d vecX0 = bm0.vecX();
		Vector3d vecX1 = bm1.vecX();
		Vector3d vecZ1 = bm1.vecD(vecX0);
		Line ln0(bm0.ptCen(),vecX0);
		Plane pn1(bm1.ptCen(), vecZ1);
	// validate alignment	
		if (vecX0.isParallelTo(vecX1))
		{
			reportMessage(T("|Beams may not be parallel.|") + " " + T("|Tool will be deleted.|"));
			eraseInstance();
			return;				
		}
		Point3d ptClosest = ln0.intersect(pn1,0);
		if (vecX0.dotProduct(ptClosest-bm0.ptCen())<0)
		{
			vecX0*=-1;
			vecZ1*=-1;
			ln0 = Line(bm0.ptCen(),vecX0);
			pn1=Plane(bm1.ptCen(), vecZ1);	
		}
		
		Vector3d vecY1 = vecX1.crossProduct(-vecZ1);
		Vector3d vecZ0 = bm0.vecD(_ZU);
		Vector3d vecY0 = vecX0.crossProduct(-vecZ0);
		Point3d pt0= ln0.intersect(pn1,-.5*bm1.dD(vecZ1));
		
		if (_bOnDebug)
		{
			vecX0.vis(pt0,1);
			vecY0.vis(pt0,3);
			vecZ0.vis(pt0,150);
			
			vecX1.vis(pt0+vecZ1*bm1.dD(vecZ1),1);
			vecY1.vis(pt0+vecZ1*bm1.dD(vecZ1),3);
			vecZ1.vis(pt0+vecZ1*bm1.dD(vecZ1),150);
			
			
			
		}

		_Map.setPoint3d("Pt0", pt0);		
		_Map.setVector3d("X0", vecX0);
		_Map.setVector3d("Y0", vecY0);
		_Map.setVector3d("Z0", vecZ0);

		_Map.setVector3d("X1", vecX1);
		_Map.setVector3d("Y1", vecY1);
		_Map.setVector3d("Z1", vecZ1);	

	}


	if (0 && nSelection ==1)// E-Type________________________________________________________________________________________________E-Type
	{
		dX.setReadOnly(true);
		dX.set(_ZW.dotProduct(_PtG[0]-_Pt0));		
		
	// validate prerequisites
		if (_Beam.length()<1)
		{
			reportMessage(T("|This selection set requires one beam.|") + " " + T("|Tool will be deleted.|"));
			eraseInstance();
			return;	
		}	
		if (_PtG.length()<1)_PtG.append(getPoint(T("|Select reference point|")));
		
		bm0 = _Beam[0];
		Vector3d vxBlock = bm0.vecX();
		Vector3d vyBlock = bm0.vecY();
		if (vxBlock.dotProduct(_PtG[0]-bm0.ptCen())<0)
		{
			vxBlock*=-1;	
			vyBlock *=-1;				
		}
		Vector3d vzBlock = vxBlock.crossProduct(vyBlock);		

		_PtG[0] = Line(bm0.ptCen(), vxBlock).closestPointTo(_PtG[0]);

	// add cut
		Point3d ptRef = _PtG[0];
		bm0.addTool(Cut(ptRef,vxBlock),1);

	// special display
		Display dp(1);
		PLine pl(ptRef-(vxBlock+.5*vyBlock )*.5*dTxtH, ptRef, ptRef-vxBlock*dTxtH*2);
		CoordSys csRot;
		csRot.setToRotation(45,ptRef,vxBlock);
		for (int i=0;i<8;i++)
		{
			dp.draw(pl);
			pl.transformBy(csRot);	
		}

	// store the vecs and points in relation to wcs
		CoordSys cs2world;
		cs2world.setToAlignCoordSys(ptRef,vxBlock,vyBlock, vzBlock,_PtW, _XW,_YW,_ZW);
		ptRef.transformBy(cs2world);
		
		vxBlock.normalize();
		vyBlock.normalize();
		vzBlock.normalize();	
		
		vxBlock.vis(ptRef,1);
		vyBlock.vis(ptRef,3);
		vzBlock.vis(ptRef,150);

		
	// publish vectors and cut location
		_Map.setVector3d("vx", vxBlock);
		_Map.setVector3d("vy", vyBlock);
		_Map.setVector3d("vz", vxBlock.crossProduct(vyBlock));
		_Map.setPoint3d("Pt0", ptRef);
		
	}

// group double properties and it's descriptions
	double dProps[] = {dX,dY,dZ,dAngleX,dAngleY,dAngleZ};// should match sPropNamesD.length
	
// Display
	Display dp(0);
	String sDimStyle;
	if (_DimStyles.length()>0)sDimStyle=_DimStyles[0];
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	double dFactor = 1;
	if (dp.textHeightForStyle("O",sDimStyle)>0)dFactor=dTxtH / dp.textHeightForStyle("O",sDimStyle);	

// define display texts
	String sColumns0[0],sColumns1[0];
	double dIndentations[0];		
	sColumns0.append(T("|Selection Method|") );		sColumns1.append(sSelection);		dIndentations.append(0);
	
	// offsets and angles
	sColumns0.append(T("|Offsets and Angles|") );		sColumns1.append( "");		dIndentations.append(0);
	for(int i=0;i<dProps.length();i++)
	{
		sColumns0.append(sPropNamesD[i]);
		sColumns1.append(dProps[i]);
		dIndentations.append(dTxtH);
	}
	
	// alignment
	sColumns0.append(T("|Alignment|") );		sColumns1.append( "");		dIndentations.append(0);
	sColumns0.append(sHAlignName );			sColumns1.append(sHAlign);	dIndentations.append(dTxtH);
	sColumns0.append(sVAlignName );			sColumns1.append(sVAlign);	dIndentations.append(dTxtH);
	

	sColumns0.append(T("|Display + Group|") );		sColumns1.append( "");			dIndentations.append(0);	
	sColumns0.append(T("|Layer|") );					sColumns1.append(sLayer);		dIndentations.append(dTxtH);	
	if (sAddToGroup !="")
	{
		sColumns0.append(sAddToGroupName);			sColumns1.append(sAddToGroup);	dIndentations.append(dTxtH);	
	}
	// hardware
	HardWrComp hwComps[] = _ThisInst.hardWrComps();
	sColumns0.append(T("|Hardware|") );		
	if (hwComps.length()<1)
	{
		sColumns1.append( T("|not defined|"));		dIndentations.append(0);
	}
	else 	
	{
		sColumns1.append("");			dIndentations.append(0);
		for(int i=0;i<hwComps.length();i++)
		{
			sColumns0.append(T("Model"));
			sColumns1.append(hwComps[i].description());
			dIndentations.append(dTxtH);
		}
	}

// extract max column width per column
	double dWidths[2];
	for(int i=0;i<sColumns0.length();i++)
	{
		double d0 = dp.textLengthForStyle(sColumns0[i],sDimStyle);
		if (d0>dWidths[0])dWidths[0]=d0*dFactor + 3*dTxtH;
		double d1 = dp.textLengthForStyle(sColumns1[i],sDimStyle);
		if (d1>dWidths[1])dWidths[1]=d1*dFactor+ dTxtH;
	}
	
// draw data
	Point3d pt = _Pt0;
	Vector3d vx=_XE,vy=_YE;
	// draw header
	dp.draw(T("|Replication Rule Definition|"), pt,vx,vy, 1,-1);
	pt.transformBy(vx*.5*dTxtH-vy*1.5*dTxtH);
	for(int i=0;i<sColumns0.length();i++)
	{
		Point3d pt1=pt+vx*dIndentations[i];
		Point3d pt2=pt+vx*(dWidths[0]+dIndentations[i]);
		dp.draw(sColumns0[i], pt1,vx,vy, 1,-1);
		dp.draw(sColumns1[i], pt2,vx,vy, 1,-1);
		pt.transformBy(-vy*1.5*dTxtH);
	}
	
	dp.color(252);
	dp.textHeight(dTxtH*.5);
	dp.draw(T("|(Please hide this TSL in the block definition.)|"), pt,vx,vy, 1,-1);		

// flag this to be a ruleDefinition and publish selection method
	_Map.setInt("isReplicatorRuleDefinition",true);
	_Map.setInt("SelectionMethod",nSelection );
	
	
// store grip locations indendent from _Pt0
	for (int i=0;i<_PtG.length();i++)
		_Map.setVector3d("vecPtG"+i, _PtG[i]-_PtW);	
	
	
// store data
	String sDoubleClick= "TslDoubleClick";
	String sEventList [] = {sTriggerAddEntity, sTriggerRemoveEntity, "_Pt0"};
	//if (bSnap) sTriggerSnap= T("|Do not snap to edge|");
	//addRecalcTrigger(_kContext, sTriggerSnap);
	if (_bOnDbCreated || sEventList.find( _kNameLastChangedProp)>-1 || (_bOnRecalc && _kExecuteKey==sDoubleClick)) 
	{
	// compose ModelMap
		ModelMapComposeSettings mmComposeFlags;
		mmComposeFlags.addSolidInfo(TRUE); // default FALSE
		mmComposeFlags.addHardwareInfo(TRUE); // default FALSE
		mmComposeFlags.addCollectionAndBlockDefinitions(TRUE); // default FALSE

	// collect the entities which need to be storted in dxx
		Entity ents[0];ents = _Entity;
		ents.append(Group().collectEntities(true, Entity(),_kModelSpace));
	
	// compose a modelmap		
		ModelMap mm;
		mm.setEntities(ents);
		mm.dbComposeMap(mmComposeFlags);	
		
	// prepare data
		String sFilePath = _kPathDwg + "\\" + dwgName() + ".dxx";		
		Map mapIn = mm.map();
		mapIn.setString("filePath", sFilePath );
		//reportMessage("\n" + sFilePath );
		if (bDebug)
		{
			mapIn.setInt("debug", true);
			reportMessage("\ndwg: " + _kPathDwg + "\\" + dwgName() + "\nAssembly "+ strAssemblyPath + "\n strType: " + strType);
		}
		mapIn.writeToDxxFile(sFilePath);		
		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, "WriteReplicatorDxx", mapIn);
		//mapOut.writeToDxxFile(_kPathDwg + "\\" + dwgName()+"_out.dxx");		
		reportMessage("\n" + dwgName() + " " + T("|has been updated|") + ".");
	}	



















#End
#BeginThumbnail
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
=06\20Q`<)&H4?I45JU2-DW]W]?Y%TZ<'JOQ/_]G6
`















#End