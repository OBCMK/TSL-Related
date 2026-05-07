#Version 8
#BeginDescription
version value="1.4" date="24sep14" author="th@hsbCAD.de"> 
debug messages deactivated

This tsl defines an E-Type Replicator Object




#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl defines an E-Type Replicator Object
/// </summary>

/// <insert Lang=en>
/// Select a genbeam and location
/// </insert>


/// History
///<version value="1.4" date="24sep14" author="th@hsbCAD.de"> debug messages deactivated </version>
///<version value="1.3" date="16sep14" author="th@hsbCAD.de"> assembly path changed to utilities </version>


// basics and props
	U(1,"mm");	
	double dEps =U(.1);
	int bDebug=false;

	String strAssemblyPath = _kPathHsbInstall +"\\Utilities\\hsbReplicator\\hsbReplicator.dll";
	String strType = "hsbSoft.Tsl.hsbReplicator.TslDialogs";
	
	String sMembers[0];
	String sMemberKey = "Member[]";
	if (_Map.hasMap(sMemberKey))
	{
		Map map = _Map.getMap(sMemberKey);
		for (int i=0;i<map.length();i++)
			sMembers.append(map.getString(i));
	}
	
	String  sMemberPropName= T("|Model|");
	PropString sMember(0,sMembers,sMemberPropName);
	
	String sDxName= "X-" +T("|Offset|");
	String sDyName= "Y-" +T("|Offset|");
	String sDzName= "Z-" +T("|Offset|");	
	PropDouble dX(0,0, sDxName);
	PropDouble dY(1,0, sDyName);
	PropDouble dZ(2,0, sDzName);
	
	String sAngleXName= "X-" +T("|Angle|");
	String sAngleYName= "Y-" +T("|Angle|");
	String sAngleZName= "Z-" +T("|Angle|");	
	PropDouble dAngleX(3,0, sAngleXName);
	PropDouble dAngleY(4,0, sAngleYName);
	PropDouble dAngleZ(5,0, sAngleZName);

	String sHAligns[] ={T("|Left|"), T("|Center|"), T("|Right|")};
	String sHAlignName = T("|horizontal Alignment|");
	PropString sHAlign(1,sHAligns,sHAlignName,1);
	sHAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));

	String sVAligns[] =  {T("|Bottom|"), T("|Center|"), T("|Top|")};
	String sVAlignName = T("|verttical Alignment|");
	PropString sVAlign(2,sVAligns,sVAlignName);
	sVAlign.setDescription(T("|Specifies the alignment in the defined XY Plane.|"));
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }

	// get family content
		Map mapIO;	
		mapIO.setInt("Function",0);	
		mapIO.setString("Argument",_kExecuteKey);
		TslInst().callMapIO("hsbRepRule", mapIO);		
		if(bDebug)reportMessage("\nIO reports: " + mapIO);

	// set family, member and entry name	
		String sBasePath, sFamilyName,sMemberName, sEntryName,sOpmScriptName, sMembers[0];
		sBasePath = mapIO.getString("basePath"); //reportMessage ("\n" + scriptName() + " basePath: " + sBasePath + "\n\n");
		sFamilyName= mapIO.getString("familyName");
		sMemberName= mapIO.getString("MemberName");
		sEntryName= mapIO.getString("entryName");
		int nSelectionMethod= mapIO.getInt("SelectionMethod");

	// get members and validate member in members
		if (mapIO.hasMap(sMemberKey))	
		{	
			Map map = mapIO.getMap(sMemberKey);		
			_Map.setMap(sMemberKey ,map);
			for (int i=0;i<map.length();i++)
			{
				String s = map.getString(i);
			// avoid duplicates and empty strings
				if (s.length()>0 && sMembers.find(s)<0)
					sMembers.append(s);	
			}
		}
			
	// redeclare the array of the member property...
		if (sMembers.length()>0) 		sMember = PropString(0,sMembers, T("|Model|"));
		
	///... and set it if available		
		if (sMembers.find(sMemberName)>-1)
		{
			sMember.set(sMemberName);
		// opm and catalog stuff
			setOPMKey(sMember );
			sOpmScriptName = scriptName() +"-" + sMember; if (bDebug)reportNotice("\nsOpmScriptName :" + sOpmScriptName );		
		}

	// set catalog if received from command or use default
		String sEntryNames[] = TslInst().getListOfCatalogNames(sOpmScriptName);	
	// if the catalog contains 1 entry use it, else try to find the the appropriate one
		// try to generate one
		if (sEntryNames.length()<1)
		{
			
			setCatalogFromPropValues(T("|_Default|"));
			sEntryName = T("|_Default|");
			if (sEntryNames.find(sEntryName)<0)sEntryNames.append(sEntryName);
		}
		else if (sEntryNames.length()==1)
			sEntryName = sEntryNames[0];
		else if (sEntryName.length()>0)
		{
		// validate given entry name with available entries
			if (sEntryNames.find(sEntryName)<0)
			{
				reportMessage("\n" + T("|Configuration Error|") + 
				"\n	" + T("|Family Name|") + " " + sFamilyName+ 
				"\n	" + sMemberPropName + " " +  sMember+
				"\n " + T("|Catalog Entry|") + " " + sEntryName + " " + T("|not found|") + 
				"\n	" + T("|Available Entries|") + ": " + sEntryNames +
				"\n" + T("|Please correct command arguments or contact your administrator.|"));
				sEntryName = T("|_Default|");
			}		
		}
		// set the opm key to member name and collect available catalog entries of this
		
	// set property by catalog entry		
		if (sEntryNames.find(sEntryName)>-1)	
		{			
			setPropValuesFromCatalog(sEntryName);
			sMember.set(sMemberName);		
		}
			
	// show dialog if members were found
		if (sMember.length()<1)	
		{
			showDialog();		
			setOPMKey(sMember);			
		}

		if (sMembers.find(sMember)<0)	
		{
			reportMessage("\n" + T("|Could not collect members.|"));
			reportMessage("\n" + T("|The given family name or catalog entry name is invalid.|") + " "+ T("|Tool will be deleted.|"));
			eraseInstance();
			return;	
		}

	// preload the block into the dwg
		String sFile = sBasePath +"\\" + sMember+".dwg";
		String path=findFile(sFile);	
		if (bDebug)reportMessage("\n1: " +  sBasePath + "\n2: " + sFile+ "\n2: " + path);
		if (path.length()>0)
		{
			Block block(path);
			LineSeg seg = block.getExtents();// do something with the block such that it gets loaded
		}		

	// get selection type map
		Map mapIn;	
		mapIn.setString("filePath", sBasePath +"\\" + sMember + ".dxx");
		if (nSelectionMethod>-1)mapIn.setInt("SelectionMethod", nSelectionMethod); // pass in the optional preset selection type
		//mapIn .writeToDxxFile(_kPathDwg+"\\InputSelection" + dwgName() + ".dxx");
		Map mapSelections  = callDotNetFunction2(strAssemblyPath, strType, "GetSelectionTypes", mapIn);	
		//mapSelections.writeToDxxFile(_kPathDwg+"\\Selection" + dwgName() + ".dxx");
		
	// get selection method and collect entities respectivly
		if (mapSelections.hasInt("SelectionMethod"))	nSelectionMethod = mapSelections.getInt("SelectionMethod");
		if (bDebug)reportMessage("\n   Selection: " + nSelectionMethod + "(" + scriptName() + ")");
		
	// supported selection method
		if (nSelectionMethod==1)// e-type	
		{
			_Beam.append(getBeam());
			_Pt0 = getPoint();
		}
		else
		{
			reportMessage("\ninvalid selection method" + " " + nSelectionMethod);
			eraseInstance();	
		}
		return;	
	}	
// end on insert____________________________________________________________________________________________________________________________________________________________________
	
// get selection method and set opm key
	int nSelectionMethod = _Map.getInt("selectionType");
	setOPMKey(sMember );
	
// validate and declare standards
	if (sMember=="")
	{
		eraseInstance();
		return;
	}

	Beam bm = _Beam[0];
	Vector3d vx=_X0,vy=_Y0,vz=_Z0;
	Point3d ptOrg=_Pt0;
	
	vx.vis(bm.ptCen(), 1);
	vy.vis(bm.ptCen(), 3);
	vz.vis(bm.ptCen(), 150);

// more ints
	int nVAlign = sVAligns.find(sVAlign);
	int nHAlign = sHAligns.find(sHAlign);
	double dVAlign,dHAlign;
	if(nVAlign!=1) dVAlign= bm.dD(vy)*(nVAlign-1)*.5;
	if(nHAlign!=1) dHAlign= bm.dD(vz)*(nHAlign-1)*.5;
	
	
// coordSys on tool side
	Vector3d vxC = vx;
	Vector3d vyC = vy;
	Vector3d vzC = vz;

// set the block
	Block block(sMember);
	Point3d ptRef = _Pt0;	


	
// clone found hardware
	if (_bOnDbCreated ||(_bOnDebug && _bOnRecalc) || _kNameLastChangedProp==sMemberPropName)
	{
	// collect tsl's from block
		TslInst tsls[] = block.tslInst();	
			
		HardWrComp hwComps[0];
		for (int i=0;i<tsls.length();i++)
			hwComps.append(tsls[i].hardWrComps());
		if (hwComps.length()>0)_ThisInst.setHardWrComps(hwComps);
	}	


// rotate
	vyC = vyC.rotateBy(dAngleX,vxC);
	vzC = vzC.rotateBy(dAngleX,vxC);
	
	vxC = vxC.rotateBy(dAngleY,vyC);
	vzC = vzC.rotateBy(dAngleY,vyC);
	
	vxC = vxC.rotateBy(dAngleZ,vzC);
	vyC = vyC.rotateBy(dAngleZ,vzC);

	vxC.normalize();
	vyC.normalize();
	vzC.normalize();
	
// use offsets
	ptRef.transformBy(vz*dVAlign+vy*dHAlign);
	ptRef.transformBy(vxC*dX+vyC*dY+vzC*dZ);
	
	vxC.vis(ptRef,1);
	vyC.vis(ptRef,3);
	vzC.vis(ptRef,150);

// add a cut at ptRef
	//bm.addTool(Cut(_Pt0,vx),1);


	
// add replication trigger
	int bClear;
	String sEvents[]={ "_Pt0", sMemberPropName,sDxName,sDyName,sDzName,sAngleXName,sAngleYName,sAngleZName,sHAlignName,sVAlignName};
	int bReplicate = (_bOnElementConstructed || _bOnDbCreated || sEvents.find(_kNameLastChangedProp)>-1);
	String sTriggerReplicate= T("|Replicate Block Contents|");
	addRecalcTrigger(_kContext, sTriggerReplicate);
	if ((_bOnRecalc && _kExecuteKey==sTriggerReplicate) || _bOnDebug) 
	{
		bReplicate=true;
	}
	//clear construction when replicating	
	if (bReplicate)bClear=true;


// erase replication
	String sTriggerErase= T("|Delete|");
	addRecalcTrigger(_kContext, sTriggerErase);
	if (_bOnRecalc && _kExecuteKey==sTriggerErase || _bOnElementDeleted) 
	{
		bClear=true;
	}	

// clear
	if (bClear)
	{
	// erase dependent items
		Map map =_Map.getMap("Child[]");
		for (int i=0;i<map.length();i++)
		{
			Entity ent = map.getEntity(i);
			if (ent.bIsValid())ent.dbErase();	
		}
		_Map.removeAt("Child[]", true);		


		map =_Map.getMap("GenBeamClone[]");
		for (int i=0;i<map.length();i++)
		{
			Entity ent = map.getEntity(i);
			if (ent.bIsValid())ent.dbErase();	
		}
		_Map.removeAt("GenBeamClone[]", true);


	// re-join any splitted beam
		Map mapJoins =_Map.getMap("Beam2Join[]");	
		for (int m=0;m<mapJoins.length();m++)
		{
			Map mapJoin = mapJoins.getMap(m);
			Entity ent;
			ent = mapJoin.getEntity("bm0");
			Beam bm0 = (Beam)ent;
			ent = mapJoin.getEntity("bm1");
			Beam bm1 = (Beam)ent;	
			
			if (bm0.bIsValid() && bm1.bIsValid())
				bm0.dbJoin(bm1);
		}
		_Map.removeAt("Beam2Join[]", true);
		
		if (!bReplicate && !_bOnElementDeleted)
		{
			eraseInstance();
			return;	
		}
	}		
	
	
// on creation or changing the member
	if (bReplicate)
	{
	// replicate
		Map mapIO;	
		mapIO.setInt("Function",3);
		mapIO.setString("BlockName",sMember);	
		mapIO.setEntity("Parent",_ThisInst);
		mapIO.setEntity("Beam0",bm);
		mapIO.setPoint3d("ptOrg", ptRef);
		mapIO.setVector3d("vecOrg", ptRef-_PtW);
		mapIO.setVector3d("vx", vxC);
		mapIO.setVector3d("vy", vyC);
		mapIO.setVector3d("vz", vzC);
		TslInst().callMapIO("hsbRepRap", mapIO);

		_Map = mapIO;
		_Map.removeAt("isReplicatorRuleDDefinition", true);
		
	// debug map
		if (1)
		{
			String name = "Child[]";
			Map map = mapIO.getMap(name);
			reportMessage("\n"+scriptName() + " " + name + " collection[" + map.length() + "]");
			for (int m=0;m<map.length();m++)	reportMessage("\n   " + map.keyAt(m) + " " + map.getEntity(m).typeDxfName() + " / " + map.getEntity(m).handle());	
		}	
	}	
	
// get X0, Y0, Z0 equivalents from rule definition
	Vector3d vecX0 = _XW;
	Vector3d vecY0 = _XW;
	Vector3d vecZ0 = _XW;
	Point3d pt0 = _PtW;
	if (_Map.hasVector3d("X0") && _Map.hasVector3d("Y0") && _Map.hasVector3d("Z0") && _Map.hasPoint3d("Pt0"))
	{
		vecX0=_Map.getVector3d("X0");
		vecY0=_Map.getVector3d("Y0");
		vecZ0=_Map.getVector3d("Z0");
		pt0 = _Map.getPoint3d("Pt0");		
	}

// set transformation from block to beam
	CoordSys cs2ms;
	cs2ms.setToAlignCoordSys(pt0 ,vecX0,vecY0,vecZ0, ptRef,vx, vy, vz);		

// set transformation from block beam to model beam
	Entity entRuleBeam0 = _Map.getEntity("RuleBeam0");
	Beam bmRule0 = (Beam)entRuleBeam0;
	if (bmRule0.bIsValid())
	{
		Vector3d vecX = bmRule0.vecX();
		Vector3d vecY = bmRule0.vecY();
		Vector3d vecZ = bmRule0.vecZ();
		vecX.transformBy(cs2ms);
		vecY.transformBy(cs2ms);
		vecZ.transformBy(cs2ms);
		vecX.vis(_Pt0+_X0*U(200),1);
		vecY.vis(_Pt0+_X0*U(200),3);
		vecZ.vis(_Pt0+_X0*U(200),150);
		
			
	}

// assign to beam(s)
	Beam beams[] = {bm};

// get block beams and identify dummies to derive toolings	
	Beam beamsBlock[] = block.beam();
	for (int i=0;i<beamsBlock.length();i++)
	{
		Beam bmBlock = beamsBlock[i];
	// get dummies
		if (bmBlock.bIsDummy())
		{
		// tweak as a drill if round
			if (bmBlock.extrProfile()==_kExtrProfRound)
			{
				Drill tool(bmBlock.ptCen()-bmBlock.vecX()*.5*bmBlock.solidLength(),bmBlock.ptCen()+bmBlock.vecX()*.5*bmBlock.solidLength(), bmBlock.solidWidth()/2);
				tool.transformBy(cs2ms);
				tool.cuttingBody().vis(5);
				tool.addMeToGenBeamsIntersect(beams);	
			}
			else
			{
				BeamCut tool(bmBlock.ptCen(), bmBlock.vecX(),bmBlock.vecY(),bmBlock.vecZ(),bmBlock.solidLength(),bmBlock.solidWidth(),bmBlock.solidHeight(),0,0,0);
				tool.transformBy(cs2ms);
				tool.cuttingBody().vis(3);
				tool.addMeToGenBeamsIntersect(beams);							
			}
		}// end if dummy	
	}// next i beamsBlock	

// set block vectors
	Vector3d vxBlock =_XW;
	Vector3d vyBlock =_YW;
	Vector3d vzBlock =_ZW;	
	Point3d ptBlock = _PtW;
	vxBlock.transformBy(cs2ms);
	vyBlock.transformBy(cs2ms);
	vzBlock.transformBy(cs2ms);	
	ptBlock.transformBy(cs2ms);	
// display
	Display dp(-1);	
	dp.draw(block,ptBlock ,vxBlock,vyBlock,vzBlock);	
/*		
	assignToElementGroup(el, TRUE,0, 'E');		






#End
#BeginThumbnail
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
L']RJ*"K?4U);.?)`]14M_I]LGAZVO50B>2[=&;/4;5/\R:=*-VPJNR1__]G*
`

#End