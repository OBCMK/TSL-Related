#Version 8
#BeginDescription
/// Version 1.8   th@hsbCAD.de   23.08.2010
/// Jacks under/over opening are now created by hsbDA-ConstructionDirectives with Zone 0
/// Jacks under/over opening will be erased on insert exploded when a beam of the Dynamic Assembly is
/// of the same identification
/// Jacks under/over opening will be stretched to closest possible T-connection
/// New context command to toggle visibility of all hsbDA Tools
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl the basic definition of an opening related dynamic assembly
/// It creates several instances of other required tsl's
/// </summary>

/// <insert=en>
/// The tsl can be inserted in modelspace when setting up a dynamic assembly or it
/// can be inserted in the block editor mode of a collection entity.
/// </insert>

/// <property name="Dynamic Assembly Definition" Lang=en>
/// Sets the collection definition of this dynamic assembly
/// </property>

/// <property name="Display" Lang=en>
/// Toggles the display of this and all associated tsl's between visible and hidden
/// </property>

/// <command name="Store Current Configuration" Lang=en>
/// This command will store all current tools of beams which are t-connected to the frame
/// Only to be used in definition mode.
/// </command>

/// <command name="Update Connections to Frame" Lang=en>
/// This command forces the insertion of contacts and tsl's which are based on the definition.
/// </command>


/// History
/// Version 1.8   th@hsbCAD.de   23.08.2010
/// Jacks under/over opening are now created by hsbDA-ConstructionDirectives with Zone 0
/// Jacks under/over opening will be erased on insert exploded when a beam of the Dynamic Assembly is
/// of the same identification
/// Jacks under/over opening will be stretched to closest possible T-connection
/// New context command to toggle visibility of all hsbDA Tools
/// Version 1.7   th@hsbCAD.de   17.08.2010
/// after building the element construction the display of all hsbDA-xxx will be set to hidden
/// Version 1.6   th@hsbCAD.de   16.08.2010
/// Preparation for Jacks under/over opening
/// DynamicAssembly remains in the drawing when generating construction
/// Version 1.5   th@hsbCAD.de   10.08.2010
/// bugfix
/// Version 1.4   th@hsbCAD.de   10.08.2010
/// TSL renamed, all TSL's of this group abbreviate DynamciAssembly by DA
/// New custom command to add genbeams to the definition of the Dynamic Assembly
///    - when this command is called all connections are also updated. This means that tools which were
///      detected at insertion of this tsl are overwritten. They might not be present anymore if they are
///      not dependent to the genbeams of the selection set
/// Version 1.3   th@hsbCAD.de   09.08.2010
/// It is now possible to define dummies with the Dynamic Assembly. Any GenBeam being flagged as
/// Dummy will be deleted on the exploded insertion and the program will try to replace the link
/// as soon as the construction of the element matches the conditions.
/// This enables you to view and edit the toolings of the dynamic assembly in block editor mode
/// Version 1.2   th@hsbCAD.de   08.08.2010
/// Definitions made with previous Versions are invalid, please insert the tsl again
/// Detection between definition and project mode is controlled by an additional instance of the tsl
/// Custom commands alter with the current mode. (definition or project mode)
/// Version 1.1   th@hsbCAD.de   04.08.2010
/// Requires the following tsl's to be in the search path or loaded in the drawing
///    hsbDynamicAssembly-ConstructionDirectives
///    hsbDynamicAssembly-EdgeRelation
/// new command to update frame link
/// new command to store tooling configuration in collection entity block mode


// basics and props
	U(1,"mm");
	double dEps = U(.1);
	String sArColDef[0];
	sArColDef=CollectionDefinition().getAllEntryNames();
	sArColDef.append("_"+T("|not selected|"));	
	// order style names
	for(int i=0;i<sArColDef.length();i++)	
		for(int j=0;j<sArColDef.length()-1;j++)
			if (sArColDef[j]>sArColDef[j+1])
				sArColDef.swap(j,j+1);	
			
	PropString sColDef(0,sArColDef,T("|Dynamic Assembly Definition|")); 
	String sArDisplay[] = {T("|Definition Visibility|"),T("|Hidden|")};
	String sPropName1 = T("|Display|");
	PropString sDisplay(1,sArDisplay,sPropName1 ); 

// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname;
	
// declare some id's which will always be erased on insert exploded	
	String sArIdToErase[] = {"214","99"};
	
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		Opening op = getOpening();
		_Opening.append(op);
		PrEntity ssRef(T("|Select all genbeams of the Dynamic Assembly|"), GenBeam());
		Entity entsRef[0];
		if (ssRef.go())
			entsRef = ssRef.set();
			
	// append to global array and store private settings (the element link is lost on colEnt exploded)		
		Entity entArToErase[0]; // a list of entities to be erased on insert exploded
		
		for (int i=0;i<entsRef.length();i++)
		{
			GenBeam gb = (GenBeam )entsRef[i];
		// flag dummies and/or jacks to be erased on Insert Exploded
			if (gb.bIsDummy() || sArIdToErase.find(gb.hsbId())>-1) 
			{
				entArToErase.append(entsRef[i]);
			}
			_GenBeam.append(gb);	
		}

	// collect auto insert tsl's failures
		String sMissingTsl[0];
		
	// insert sheeting construction directives
		{
			int bOk = true;
			sScriptname= "hsbDA-ConstructionDirectives";
			int nArZone[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
			entAr.setLength(0);
			entAr.append(op);
			ptAr.setLength(0);
			ptAr.append(op.coordSys().ptOrg());
					
			for (int z=0;z<nArZone.length();z++)
			{
				// for zone 0 append also all genbeams to detect the jack below/above area
				if (nArZone[z]==0)
					gbAr.append(_GenBeam);
				else
					gbAr.setLength(0);
				
				nArProps.setLength(0);
				nArProps.append(nArZone[z]);
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
				if (!tslNew.bIsValid())
					bOk=false;
			}

			if (!bOk)
				sMissingTsl.append(sScriptname);
		}	
		
		
	// insert edge relations
		{
			int bOk = true;
			String sArRelation[] = {T("|Edge|"), T("|Left|"),T("|Bottom|"), T("|Right|"),T("|Top|")};
			// default inserts bounding mode
			sScriptname= "hsbDA-EdgeRelation";
			ptAr.setLength(0);
			sArProps.setLength(2);
			nArProps.setLength(0);
			entAr.setLength(0);
			entAr.append(op);
			for (int i = 1; i < sArRelation.length(); i++)
			{
				//sArProps.setLength(0);
				//sArProps[0]=T("|Definition|");
				sArProps[1]=sArRelation[i];	
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
				if (!tslNew.bIsValid())
					bOk=false;											
			}
			if (!bOk)
				sMissingTsl.append(sScriptname);
		}

	// insert definition flag tsl
		Entity entDefFlag;
		Map mapDefinition;
		{
			// default inserts bounding mode
			sScriptname= scriptName();
			ptAr.setLength(0);
			
			sArProps.setLength(0);
			nArProps.setLength(0);
			dArProps.setLength(0);			
			
			entAr.setLength(0);
			//entAr.append(_ThisInst);
			
			mapTsl = Map();
			mapTsl.setInt("mode",1);
			
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			if (tslNew.bIsValid())
			{
				_Entity.append(tslNew);		
				entDefFlag = tslNew;
				mapDefinition.setEntity("DefinitionFlagTsl", tslNew);
				_Map.setMap("Definition",mapDefinition);
			}		
		}		



		
	// report missing tsl's	
		if (sMissingTsl.length()>0)
		{
			reportNotice("\n*****" + scriptName() + " " + T("|Automation Warning|") + "*****");
			reportNotice(TN("|Please ensure that the following tsl's are in the current search path or loaded into the drawing:|"));			
			for (int i = 0; i < sMissingTsl.length(); i++)
				reportNotice("\n   " + sMissingTsl[i]);
			reportNotice(TN("|Alternative you can also insert the instances as required manually.|")+ "\n");					
		}	


	// guide the insertion of colEnt exploded
		Entity ent = op;
		_Entity.append(op);
	
		// add submap for CollectionEntity behaviour
		Map mpColEntInsert;
		mpColEntInsert.setEntity("entityToGuideInsert",ent);
		mpColEntInsert.setInt("entityToGuideInsertMatchType",TRUE);	
		_Map.setMap("CollectionEntity\\OnInsert", mpColEntInsert);

	// compose submap for mapping the entityToGuideInsert to the drawing entity
		{
			Map mpSub;
			mpSub.setInt("useEntityToGuideInsert",TRUE);	
			mpSub.setInt("processElementAsWell",TRUE); // also map the entity its element, without additional prompting
			_Map.appendMap("CollectionEntity\\OnInsertExploded\\EntityToProcess", mpSub);
		}

	// set entities to erase 
		{
			Map mpSub;
			mpSub.setEntity("entityToProcess",entDefFlag);
			mpSub.setString("action","kETPErase"); // the default action is to map
			
		// this identifies if the instance is in project mode or in definition mode			
			_Map.appendMap("CollectionEntity\\OnInsertExploded\\EntityToProcess", mpSub);

		// map all dummies to be erased on insert
			for (int i=0;i< entArToErase.length();i++)
			{
				mpSub.setEntity("entityToProcess",entArToErase[i]);	
				_Map.appendMap("CollectionEntity\\OnInsertExploded\\EntityToProcess", mpSub);
			}
			
		}	
		return;
	}	
//end on insert____________________________________________________________________________________________________________________________________________
// ________________________________________________________________________________________________________________________________________________________



// modes
	// this tsl supports 2 modes
	// mode 0 : the default mode
	// mode 1 : definition flag mode to distinguish between definition and project mode
	int nMode = _Map.getInt("mode");


// the definition flag mode
	if (nMode==1)
	{
		setOPMKey("Definition");
		Point3d pt = _Map.getPoint3d("ptOrg");
		Vector3d vx = _Map.getVector3d("vx");
		Vector3d vy = _Map.getVector3d("vy");
	
		Display dp(20);
		dp.textHeight(U(20));
		dp.draw(T("|Definition|"),pt,vx,vy,0,-4.5,_kDevice);		
		return;
		
	}	



// validate
	if (_Opening.length()<1 || _GenBeam.length()<1)
	{
		eraseInstance();
		return;				
	}
	Opening op = _Opening[0];	
	_Pt0 = op.coordSys().ptOrg();
	
// standards
	Vector3d vx,vy,vz;

// valdiate element
	Element el;
	el = op.element();
	if (!el.bIsValid())
	{
		reportNotice("\nwarning: no element found");
		eraseInstance();
		return;				
	}	

	vx = op.coordSys().vecX();
	vy = op.coordSys().vecY();
	vz = op.coordSys().vecZ();

	vx.vis(op.coordSys().ptOrg(),1);
	vy.vis(op.coordSys().ptOrg(),3);
	vz.vis(op.coordSys().ptOrg(),150);	

// assigning
	if (_Entity.find(el)<0)
		_Entity.append(el);
	for (int i=0;i<_Entity.length();i++)		
		setDependencyOnEntity(_Entity[i]);
	assignToElementGroup(el,true,0,'E');


// distinguish if the tsl is executed in definition or project mode
	int bIsDefinitionMode;
	Map mapDefinition = _Map.getMap("Definition");
	Entity entDefFlag = mapDefinition.getEntity("DefinitionFlagTsl");
	if (entDefFlag.bIsValid())
	{
		bIsDefinitionMode = true;
	}


	int bUpdateProject;
	
// on element constructed
	if (_bOnElementConstructed && !bIsDefinitionMode)
	{
		bUpdateProject=true;
		sDisplay.set(sArDisplay[1]);			
	}


// ints
	int nDisplay =sArDisplay.find(sDisplay);
	
// add triggers
	String sTriggerDefinition[] = {T("|Store Current Configuration|"), T("|Add Genbeam to Assembly|")};//,T("|Delete all DynamicAssembly Tools|")};
	String sTriggerProject[] = {T("|Update Connections to Frame|"),"---" , T("|Erase DynamicAssembly|"), T("|Toggle Visibility|")};//,T("|Delete all DynamicAssembly Tools|")};
	String sTrigger[0];
	if (bIsDefinitionMode)
		sTrigger = sTriggerDefinition;
	else
		sTrigger = sTriggerProject;	
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


//Trigger 1 in Definition Mode: Add Genbeam to Assembly	
	int bExecuteDefinitionTrigger0;
	if (bIsDefinitionMode && (_bOnRecalc && _kExecuteKey==sTrigger[1]))
	{	
		PrEntity ssRef(T("|Select all genbeams of the Dynamic Assembly|"), GenBeam());
		Entity entsRef[0];
		if (ssRef.go())
			entsRef = ssRef.set();
	
	// append to global array and store private settings (the element link is lost on colEnt exploded)		
		GenBeam gbArDummy[0]; // a list of genbeams to be erased on insert exploded
		for (int i=0;i<entsRef.length();i++)
		{
			GenBeam gb = (GenBeam )entsRef[i];
		// flag dummies and/or jacks to be erased on Insert Exploded
			if (gb.bIsDummy() || sArIdToErase.find(gb.hsbId())>-1) 
			{
				gbArDummy.append(gb);
			}
			_GenBeam.append(gb);	
		}
	
	// set entities to erase 

	// get all entities which are to be erased on Insert Exploded from map
		Map mapOnInsertExploded = _Map.getMap("CollectionEntity\\OnInsertExploded");
		Entity entArTPErase[0];
		for (int i=mapOnInsertExploded.length()-1;i>=0;i--)
		{
			if (mapOnInsertExploded.hasMap(i) && mapOnInsertExploded.keyAt(i)=="EntityToProcess")	
			{
				Map mapETP = mapOnInsertExploded.getMap(i);
				Entity entTP = mapETP.getEntity("entityToProcess");	
				GenBeam gbTP = (GenBeam) entTP;
			// the user has changed dummy state of an entity which is marked to be deleted: remove from the list of ents to be processed
				if (gbTP.bIsValid() && !gbTP.bIsDummy() && mapETP.getString("action")=="kETPErase")
				{
					reportMessage("\n" + gbTP.posnum() + " " + T("|will not be erased on insert|"));
					mapOnInsertExploded.removeAt(i,true);	
				}
				else if (gbTP.bIsValid() && gbTP.bIsDummy() && mapETP.getString("action")=="kETPErase")
				{
					entArTPErase.append(entTP);	
				}
			}
		}
		_Map.setMap("CollectionEntity\\OnInsertExploded",mapOnInsertExploded);	
				
	// append all dummies which are not already in the list of entities to erased
		for (int i=0;i<gbArDummy.length();i++)
		{
			if (entArTPErase.find(gbArDummy[i])>-1) 
			{
				continue;
			}
			reportMessage("\n" + gbArDummy[i].posnum() + " " + T("|will be erased on insert|"));
			Map mpSub;
			mpSub.setEntity("entityToProcess",gbArDummy[i]);
			mpSub.setString("action","kETPErase"); // the default action is to map				
			_Map.appendMap("CollectionEntity\\OnInsertExploded\\EntityToProcess", mpSub);								
		}

		bExecuteDefinitionTrigger0=true;
	}
//Trigger 1 END in Definition Mode: Add Genbeam to Assembly	


	
// the shadow of all beams
	PlaneProfile ppBmShadow;	
	
// cast entities of the dynamic assembly to type arrays
	Beam bmThis[0];
	Point3d ptXtremes[0];
	GenBeam gbArDummy[0];
	for (int i=0;i<_GenBeam .length();i++)	
	{
		GenBeam gb = _GenBeam[i];
	// prevent this genBeam to be removed on element construction
		gb.setPanhand(op);


							
	// collect dummies 
		if (gb.bIsDummy())
		{	
			gb.ptCen().vis(6);			
			gbArDummy.append(gb);
			continue;	
		}
		if (gb.bIsKindOf(Beam()))
		{
			gb.ptCen().vis(3);
			bmThis.append((Beam)gb);
			ptXtremes.append(gb.realBody().extremeVertices(el.vecX()));
			
			if (gb.myZoneIndex()==0)
			{
				PlaneProfile pp = gb.realBody().shadowProfile(Plane(_Pt0,vz));
				if (ppBmShadow.area()<pow(dEps,2))
					ppBmShadow=pp;
				else
					ppBmShadow.unionWith(pp);
			}			
		}
	}

	
// filter all not dynamics and cast to type arrays and find portential jacks under/above openings by hsbID
	GenBeam gbAll[0],gbNotThis[0];
	Beam bmAllFrame[0],bmAll[0];
	Beam bm1114[0];
	gbAll = el.genBeam();
	for (int i=0;i<gbAll .length();i++)
	{
		Beam bm = (Beam)gbAll[i];
		if (_GenBeam.find(gbAll[i])<0)
		{
			gbNotThis.append(gbAll[i]);
			if (bm.bIsValid())
			{
				bmAllFrame.append(bm);
				if (bm.hsbId() == "1114")
					bm1114.append(bm);
			}
		}
		if (bm.bIsValid())
			bmAll.append(bm);
	}
	
// try to stretch jacks against closest contact
	if (_bOnElementConstructed)
	{
		for (int i=0;i<bm1114.length();i++)	
		{
			Beam bmT[] = bm1114[i].filterBeamsTConnection(bmAll,0,true);	
			bmT = bm1114[i].vecX().filterBeamsPerpendicularSort(bmT);
			for (int t=0;t<bmT.length();t++)	
			{
	//			bmT[t].realBody().vis(i);
				bm1114[i].stretchDynamicTo(bmT[t]);	
			}
		}	
	}
	
// append dummies to all array
	for (int i=0;i<gbArDummy.length();i++)	
		if (gbArDummy[i].bIsKindOf(Beam()))
			bmAllFrame.append((Beam)gbArDummy[i]);
	

// set no stud range
	Point3d pt1, pt2;
	ptXtremes = Line(_Pt0,el.vecX()).orderPoints(ptXtremes);
	if (ptXtremes.length()>0)
	{
		pt1= ptXtremes[0];	
		pt2= ptXtremes[ptXtremes.length()-1];

		el.setRangeNoDistributionStud(pt1,pt2);	
		el.setOpeningOverwrite(op,0);	
	}		

		
// detect all t-connections to be maintained against the frame
	// concept: 
	//   - find all beams which t-connected to the frame, 
	//   - calculate a cut by a point and a vector as default or replace and enrich it by tsl  and property data
	//   - store all connections of each beam in it's submap for further processing (_bOnElementConstructed or _bOnDbCreated)
	CoordSys csOp2World;
	csOp2World.setToAlignCoordSys(op.coordSys().ptOrg(),vx,vy,vz,_PtW,_XW,_YW,_ZW);
	CoordSys csWorld2Op=csOp2World;
	csWorld2Op.invert();


// trigger in definition mode						trigger in definition mode        					trigger in definition mode
	if (bIsDefinitionMode && (_bOnRecalc && _kExecuteKey==sTrigger[0] || _bOnDbCreated || bExecuteDefinitionTrigger0))
	{
		// if one tries to do this in block editor mode it might not find the bounding frame
		// one can draw a dummy beam to achieve this
		if (bmAllFrame.length()<1)
			bmAllFrame.append(getBeam());
		
		for (int i=0;i<bmThis.length();i++)	
		{
			Map map;		
			Beam bmT[] = bmThis[i].filterBeamsTConnection(bmAllFrame,U(100),true);
			if (bmT.length()>0)
			{				
				Map mapConnections;
				Map mapConnection;
				// collect all toolEnts of this
				Entity entToolsThis[] = bmThis[i].eToolsConnected();
				
				// take a look to all connected beams
				for (int t=0;t<bmT.length();t++)	
				{
					// get the connection direction
					Point3d ptRef = Line(bmThis[i].ptCen(),bmThis[i].vecX()).intersect(Plane(bmT[t].ptCen(),bmT[t].vecD(bmThis[i].vecX())),0);
					Vector3d vxDir= bmThis[i].vecX();
					if (vxDir.dotProduct(ptRef-bmThis[i].ptCen())<0)
						vxDir*=-1;
					ptRef=Line(bmThis[i].ptCen(),vxDir).intersect(Plane(bmT[t].ptCen(),bmT[t].vecD(vxDir)),-.5*bmT[t].dD(vxDir));
					//vxDir.transformBy(csOp2World);
					//ptRef.transformBy(csOp2World);				
					
					mapConnection.setVector3d("vxDir", vxDir);
					mapConnection.setPoint3d("_Pt0", ptRef);				
					
					// collect all toolEnts of the other
					Entity entToolsOther[] = bmT[t].eToolsConnected();	
					for (int e=0;e<entToolsOther.length();e++)
					{
						if (!entToolsOther[e].bIsKindOf(TslInst()) || entToolsOther[e].handle()==_ThisInst.handle())
							{continue;}
	
						if (entToolsThis.find(entToolsOther[e])>-1)
						{
							TslInst tsl = (TslInst)entToolsOther[e];
							Vector3d vxTsl = bmThis[i].vecX();
							if (vxTsl.dotProduct(tsl.ptOrg()-bmThis[i].ptCen())<0)
								vxTsl*=-1;						
							vxTsl.transformBy(csOp2World);
			 				mapConnection.setVector3d("vxDir", vxTsl);
			 				//mapConnection.setVector3d("_Pt0", tsl.ptOrg());
							
							mapConnection.setString("scriptName", tsl.scriptName());
							mapConnection.setMap("properties", tsl.mapWithPropValues());						
							
							break; // the previously set direction vxDir is replaced
						}
					}
					mapConnections.appendMap("Connection",mapConnection);
					mapConnection.getVector3d("vxDir").vis(ptRef,5);
				}		
				map.setMap("Connection[]" ,mapConnections);
			}// end if filterer t beams
			
		// store some definition data (zone index and thickness is lost on coEntExploded	
			Map mapDefinition;
			mapDefinition.setInt("myZoneIndex",bmThis[i].myZoneIndex());
			mapDefinition.setDouble("dDZ",bmThis[i].dD(_Opening[0].coordSys().vecZ()));				
			map.setMap("Definition" ,mapDefinition);	
			bmThis[i].setSubMap("DynamicAssembly",map);

		}// next i bmThis	
	}
	
// END trigger in definition mode						END trigger in definition mode        					END trigger in definition mode


// START trigger in project mode						START trigger in project mode       					START trigger in project mode		
// trigger0: update connections
	if (!bIsDefinitionMode && (_bOnRecalc && _kExecuteKey==sTrigger[0] || bUpdateProject))
	{
		//reportNotice("\nUpdating project data...");
		//sDisplay.set(sArDisplay[1]);
		for (int i=0;i<_GenBeam.length();i++)	
		{
			Beam bm = (Beam)_GenBeam[i];
			Map map =_GenBeam[i].subMap("DynamicAssembly");
			Map mapDefinition =map.getMap("Definition");
			
		// assign if frame is found
			if (gbAll.length()>0)	
				_GenBeam[i].assignToElementGroup(el,true,mapDefinition.getInt("myZoneIndex"),'Z');
			
		// continue loop only for beams
			if (!bm.bIsValid())
			{
				continue;	
			}	
			
			
		// scale Z
			if (mapDefinition.hasDouble("dDZ") && abs(bm.dD(vz)-el.dBeamWidth())>dEps)
			{
				bm.setD(vz,el.dBeamWidth());
				Point3d pt0 = 	bm.ptCen()-vz*.5*bm.dD(vz);
				bm.transformBy(vz*vz.dotProduct(el.ptOrg()-pt0));
			}
			
			if (!map.hasMap("Connection[]")) continue;			
			Map mapConnections= map.getMap("Connection[]");
			Map mapConnection;		
			for (int j=0;j<mapConnections.length();j++)
			{
				mapConnection =mapConnections.getMap(j);
				if (mapConnection.hasVector3d("vxDir"))
				{
					Vector3d vxDir = 	mapConnection.getVector3d("vxDir");
					Point3d ptRef = mapConnection.getPoint3d("_Pt0");
					vxDir.transformBy(csWorld2Op);
					ptRef.transformBy(csWorld2Op);
					
					
					Beam bmT[] = bm.filterBeamsTConnection(bmAllFrame,0,true);	

					sScriptname = mapConnection.getString("scriptName");							
					gbAr.setLength(2);
					gbAr[0]=_GenBeam[i];
					
					// do only for those which match in direction
					for (int t=0;t<bmT.length();t++)	
					{	
						Point3d ptRefTest = Line(bm.ptCen(),bm.vecX()).intersect(Plane(bmT[t].ptCen(),bmT[t].vecD(bm.vecX())),0);							
						Vector3d vxDirTest= bm.vecX();
						if (vxDirTest.dotProduct(ptRefTest-bm.ptCen())<0)
							vxDirTest*=-1;
						if (!vxDirTest.isCodirectionalTo(vxDir))	continue;
						
						gbAr[1]=bmT[t];
						if (mapConnection.hasMap("Properties"))
						{
							tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
							if (tslNew.bIsValid())
								tslNew.setPropValuesFromMap(mapConnection.getMap("Properties"));
						}
						else
						{
							bm.stretchDynamicTo(bmT[t]);
							//_GenBeam[i].setColor(4);
						}
					}// next t connecting beam										
				}//END IF has direction vector
			}// next j mapConnections	
		}// next i _Genbeam		

	}
	if (!bIsDefinitionMode && (_bOnRecalc && _kExecuteKey==sTrigger[2]))
	{
		for (int i=_GenBeam.length()-1;i>=0;i--)	
			_GenBeam[i].dbErase();		
	}

	int bToggleDisplay;
	if (!bIsDefinitionMode && (_bOnRecalc && _kExecuteKey==sTrigger[3]))
	{
		if (nDisplay==0)
			sDisplay.set(sArDisplay[1]);	
		else if (nDisplay==1)
			sDisplay.set(sArDisplay[0]);
		bToggleDisplay=true;		
	}

// END trigger in project mode						END trigger in project mode       					END trigger in project mode		


// display
	Display dp(252);
	dp.textHeight(U(20));
	pt1=pt1-el.vecY()*el.vecY().dotProduct(pt1-el.ptOrg());
	pt2=pt2-el.vecY()*el.vecY().dotProduct(pt2-el.ptOrg());
	PLine plRec(vz);
	plRec.createRectangle(LineSeg(pt1-vy*U(10000),pt2+vy*U(10000)),vx,vy);
	PlaneProfile pp(plRec);
	pp.intersectWith(PlaneProfile(el.plEnvelope()));
	dp.draw(scriptName(),(pt1+pt2)/2,vx,vy,0,-1.5,_kDevice);

// control display of definition flag
	if (entDefFlag.bIsValid())
	{
		TslInst tslChild = (TslInst)entDefFlag;
		mapTsl = tslChild.map();
		mapTsl .setPoint3d("ptOrg",(pt1+pt2)/2);
		mapTsl .setVector3d("vx",vx);
		mapTsl .setVector3d("vy",vy);	
		tslChild.setMap(mapTsl );	
	}


	if (nDisplay)
	{	
		dp.draw(pp);
	}
// control childs to be in silent display	
	if (_kNameLastChangedProp == sPropName1 || _bOnElementConstructed || bToggleDisplay)
	{	
	// collect all tsl's from the colDef
		CollectionDefinition collectionDefinition(sColDef);
		String sTslNames[0];
		TslInst tslDef[] = collectionDefinition.tslInst();
		for (int i=0;i<tslDef.length();i++)
			sTslNames.append(tslDef[i].scriptName());
			
	// for all linked tsl to the element with a property called display...	
		Entity ents[]= el.elementGroup().collectEntities(true,TslInst(),_kModelSpace);
		for (int i=0;i<ents.length();i++)
		{
			if (!ents[i].bIsKindOf(TslInst()))continue;
			TslInst tsl = (TslInst)ents[i];
			if (sTslNames.find(tsl.scriptName())<0)continue;		
			String sArPropNames[] = tsl.getListOfPropNames();
			if (sArPropNames.find(sPropName1)<0)continue;
			tsl.setPropString(sPropName1, sDisplay);
		}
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
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`JM?:A::9;&XO9TAA'!=S@5
M9KY__:%\121W%CHT3NJ@%Y=K8SD#%`&SXG_:!TG3KAK?1;9KXJ<-(V47\,CF
MI-'_`&@M#NS#'>VD\$A0;V&"H;'/?U]J^9I9/,<D#"]%'H*90!]X:1J]GK>G
MQWMC)OAD&0<$5?KYU_9\\4/'J%SH4[L4D7?"">`>_P"@KZ*H`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`&LVU2<$X["OF7]
MH6V">++:X$<@\R$98@;3CCCGV-?3E<MXT\":5XUL4@ODVRQG,<JCE:`/BFBO
M4]?^!/B?3)Y6L%CO+9<E2I.['OQ6?X;^#OBC7;A?.M#9V_4R2X_+%`&K\!_#
M]]>^,X]7CC/V.SSO?<!R01C'4]:^IZY?P-X,L_!6A)8VPW2MAII.[M744`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M!'-((8'E8X5`6/'85S_ACQ1'XEN=1^S#-M:RF)9.F3]#S^E=#*@DB=#T92*\
MP\$#^Q/B5XCT<_+%,1<1C\%']30!ZE1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7EEZ"?CC`EN1&_V)O,\W@,
M.#\I&?;K7J=>3?$ECH?C;0]=3@,&@D/L<`4`>LT57LKA+JQAGC.5=`0:L4`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%,DD2&-I)&"HHR2>U`#Z*X;
M4_B)96US)%;;I=F<%5X8^G^?2N+U#QIK]U(Q@O98$)^Z,=*XZF.HPZW-X8:I
M(]LR/6EKP2U\6>(+"[2X^VR2A,Y1\8/&/2NQTKXI6Q*IJ:R(2<$H@P**6.I3
M\@GAYQ/2J*JV&HVFIVJW%G,LL3="IS5AW2-"[L%4#))[5V)W,!U96K^)-'T)
M`VI7\-N#TWM7F_B;XCZG>ZQ+I_A2WFNDB!C>:-/E\P].?;!]JM^%?A>90VI^
M+PNH:A-\Q65]VS\N*`+[?&+P]]I*Q1W4ULI(>XCCW*OITYY.!T[US_B_QWX4
M\5:0]C<6]]L#!HYA;OPP_P"`UZM%I&G0VHM8[*%8./DV#'%._LNPV[?LD.WT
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
>***`"BBB@`HHHH`****`"BBB@`HHHH`****`/__9
`



#End
