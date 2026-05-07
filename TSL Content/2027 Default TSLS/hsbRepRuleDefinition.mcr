#Version 8
#BeginDescription








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
// basics and prop
	U(1,"mm");
	double dEps = U(0.1);

	String sSelections[0];
	sSelections.append(T("|Insertion Point|"));	
	sSelections.append(T("|E-Type|"));//	1: E-Type, Auswahl 1 GenBeam
	sSelections.append(T("|T-Type|"));//	2: T-Type, Auswahl 2 GenBeams		
	sSelections.append(T("|Element Wall|"));//	3: Wandgrundriss, UK, Auswahl Element		
	sSelections.append(T("|Stud of Element|"));//	4: Stütze UK Element, Auswahl Stütze (Stütze muss zu einem Wandelement gehören)		

	//sSelections.append(T("|T-Type|"));//	9: Zone 0 UK Element+FBA, Auswahl Element + Raum			
	//sSelections.append(T("|T-Type|"));//	10: Wandgrundriss, UK Element+FBA, Auswahl Element + Raum
	//sSelections.append(T("|T-Type|"));//	11: Stütze UK+FBA Raum, Auswahl Stütze +Raum					

	PropString sSelection(0,sSelections,T("|Selection Method|"));
	sSelection.setDescription(T("|Specifies the selection method of dependent entities.|"));

	String sPropNamesD[0];
	sPropNamesD.append( "X-" +T("|Offset|"));		PropDouble dX(0,0,sPropNamesD[sPropNamesD.length()-1]);
	sPropNamesD.append( "Y-" +T("|Offset|"));		PropDouble dY(1,0,sPropNamesD[sPropNamesD.length()-1]);
	sPropNamesD.append( "Z-" +T("|Offset|"));		PropDouble dZ(2,0,sPropNamesD[sPropNamesD.length()-1]);
	sPropNamesD.append( "X-" +T("|Angle|"));		PropDouble dAngleX(3,0,sPropNamesD[sPropNamesD.length()-1]);
	sPropNamesD.append( "Y-" +T("|Angle|"));		PropDouble dAngleY(4,0,sPropNamesD[sPropNamesD.length()-1]);
	sPropNamesD.append( "Z-" +T("|Angle|"));		PropDouble dAngleZ(5,0,sPropNamesD[sPropNamesD.length()-1]);			

	String sHAligns[] = {T("|Bottom|"), T("|Center|"), T("|Top|")};
	String sHAlignName = T("|horizontal Alignment|");
	PropString sHAlign(1,sHAligns,sHAlignName);
	sHAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));

	String sVAligns[] = {T("|Left|"), T("|Center|"), T("|Right|")};
	String sVAlignName = T("|verttical Alignment|");
	PropString sVAlign(2,sVAligns,sVAlignName);
	sVAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));

		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		
		
		showDialog();	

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

	// select optional tooling entities
		PrEntity ssDef(T("|Select tool entity(s)|") + " " + T("|(optional)|"), Entity());
		Entity entsDef[0];
		if (ssDef.go())
			entsDef.append(ssDef.set());

		
		_Pt0 = getPoint();			
		
		return;	
	}	
// END onInsert________________________________________________________________________________________________________________________________________________	



// on mapIO
	if (_bOnMapIO)
	{
		int bDebugIO=true;
		//if (bDebugIO)reportMessage("\n" + scriptName() + " mapIO call...");
		Map mapOut,mapIOIn=_Map;	
		
		int nFunction = mapIOIn.getInt("Function");// 0 = default block query
		if (bDebugIO)reportMessage("\nFunction call " +nFunction);
		
	// function 0: collect members and selected member
		if (nFunction ==0)
		{
/*			
		// compose an empty ModelMap
			Map mapIn, mapOut;	
			ModelMapComposeSettings mmComposeFlags;
			ModelMap mm;
			mm.dbComposeMap(mmComposeFlags);			
			mapIn=mm.map();
		
		// the argument(executekey) can contain the family name and optional the member and catalog name
			String sArgument = mapIOIn.getString("Argument"); // need to be in format <FamilyName>?<MemberName>?<CatalogEntryName>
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
			if (sArguments.length()>1) 
			{
				sFamilyName= sArguments[0];
				sThisMember = sArguments[1];
			}
			//if (bDebug)reportNotice("\nFamily Name:" + sFamilyName);	
	
		// collect members of the family, if no valid family name is given it will collect all
			mapIn.setString("familyName",sFamilyName);
			mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
			//if(1)mapOut.writeToDxxFile(_kPathDwg+"\\" + dwgName() + ".dxx");
			// TODO: filter members which do not match the current member insert type
			
			
		// get members	
			if (mapOut.hasMap(sMemberKey))	
			{
				Map map = mapOut.getMap(sMemberKey);
				_Map.setMap(sMemberKey ,map);
				for (int i=0;i<map.length();i++)
				{
					String s = map.getString(i);
				// avoid duplicates and empty strings
					if (s.length()>0 && sMembers.find(s)<0)
						sMembers.append(s);	
				}
			// redeclare the array of the property and set it if available		
				sMember = PropString(0,sMembers, T("|Model|"));
				if (sMembers.find(sThisMember)>-1)
					sMember.set(sThisMember);
				
				if (bDebug)reportNotice("\nMember "+ sMember + " of collected members:" + sMembers);			
			}
			else
			{
				reportMessage("\n" + T("|Could not collect members.|"));
				eraseInstance();
				return;	
			}	

*/
			
		}// END  function 0			
		
		_Map=mapOut;
		if (bDebugIO)reportMessage("\n   Function " +nFunction + " reports "  + _Map);
		return;		
	}
// end mapIO	____________________________________________________________________________________________________   end mapIO


// the display size
	double dTxtH = U(30);

// declare some potential variables
	Beam bm0 , bm1;


// get the selection type
	//sSelection.setReadOnly(true);
	int nSelection = sSelections.find(sSelection);
	if (nSelection ==1)// E-Type________________________________________________________________________________________________E-Type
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

		vxBlock.vis(ptRef,1);
		vyBlock.vis(ptRef,3);
		vzBlock.vis(ptRef,150);
		
	// store the vecs and points in relation to wcs
		CoordSys cs2world;
		cs2world.setToAlignCoordSys(ptRef,vxBlock,vyBlock, vzBlock,_PtW, _XW,_YW,_ZW);
		vxBlock.transformBy(cs2world);
		vyBlock.transformBy(cs2world);
		vzBlock.transformBy(cs2world);
		ptRef.transformBy(cs2world);
		
		vxBlock.normalize();
		vyBlock.normalize();
		vzBlock.normalize();	
		
		vxBlock.vis(ptRef,1);
		vyBlock.vis(ptRef,3);
		vzBlock.vis(ptRef,150);

		
	// publish vectors and cut location
		_Map.setVector3d("vx", -vxBlock);
		_Map.setVector3d("vy", -vyBlock);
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
	
	
// write mm on double click
	String sDoubleClick= "TslDoubleClick";
	//if (bSnap) sTriggerSnap= T("|Do not snap to edge|");
	//addRecalcTrigger(_kContext, sTriggerSnap);
	//if (_bOnRecalc && _kExecuteKey==sDoubleClick) 
	{
	// compose ModelMap
		ModelMapComposeSettings mmComposeFlags;
		mmComposeFlags.addSolidInfo(TRUE); // default FALSE
		//mmComposeFlags.addAnalysedToolInfo(TRUE); // default FALSE
		//mmComposeFlags.addElemToolInfo(TRUE); // default FALSE
		//mmComposeFlags.addConstructionToolInfo(TRUE); // default FALSE
		mmComposeFlags.addHardwareInfo(TRUE); // default FALSE
		//mmComposeFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); // default FALSE
		mmComposeFlags.addCollectionAndBlockDefinitions(TRUE); // default FALSE
			
		ModelMap mm;
		mm.setEntities(Group().collectEntities(true, Entity(),_kModelSpace));
		mm.dbComposeMap(mmComposeFlags);			
	// write modelmap to dxx file
		String sFileName = _kPathDwg + "\\" + dwgName() + ".dxx";
		mm.writeToDxxFile(sFileName);
	}	







#End
#BeginThumbnail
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
$OO/_V4MQ
`







#End
