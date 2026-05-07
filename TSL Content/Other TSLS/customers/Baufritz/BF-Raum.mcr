#Version 8
#BeginDescription
/// Version 2.3   th@hsbCAD.de   12.05.2009
/// Berechnung der Bruttoflächen bei komplexeren Grundrissen verbessert
/// Version 2.2   th@hsbCAD.de   11.05.2009
/// - Subtraktions- und Additionsflächen für Deckenflächen korrigiert
/// - bleiben die definierenden Polylininien in der Zeichnung erhalten, so können diese für weitere Änderungen mittels Griffen
/// editiert werden. Werden diese Instanzen gelöscht, bleibt die Subtraktions-oder Additionsfläche in dem letzten Zusatand
/// erhalten.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl calcualtes the projected wall and ceiling areas of an ACA room
/// </summary>

/// <summary Lang=de>
/// Diese Tsl erstellt Raumdefiinitionen in Abhängigkeit von ACA-Räumen, Deckenelementen und hsbDachflächen
/// </summary>

///
/// <insert>
/// Select one or multiple ACA rooms
/// </insert>

/// <command name="Add/Subtract Polyline">
/// You can define a subtraction or addition area to modify the calculated areas in the projection of
/// the corresponding area
/// </command>

/// <command name="Flächen neu berechnen" Lang=de>
/// Dieser Befehl berechnet die bezogenen Decken-, Dach- und Wandflächen erneut und löscht alte Referenzen.
/// </command>

/// <command name="Raum neu berechnen" Lang=de>
/// Dieser Befehl erzeugt aus dem verbundenen ACA-Raum einen neuen BF-Raum, berechnet die bezogenen Decken-,
/// Dach- und Wandflächen erneut und löscht alte Referenzen.
/// </command>

/// <remark>
/// Baufritz design copyright applies.
/// This tsl is dependent from user defined property data sets and requires the custom dll BF_AecSpace.dll
/// in the folder <hsbCAD>\Custom
/// </remark>

/// <remark>
/// This tsl and it's dll is dependent from the current ACA Version (2009)
/// </remark>

/// History
/// Version 2.3   th@hsbCAD.de   12.05.2009
/// Berechnung der Bruttoflächen bei komplexeren Grundrissen verbessert
/// Version 2.2   th@hsbCAD.de   11.05.2009
/// - Subtraktions- und Additionsflächen für Deckenflächen korrigiert
/// - bleiben die definierenden Polylininien in der Zeichnung erhalten, so können diese für weitere Änderungen mittels Griffen
/// editiert werden. Werden diese Instanzen gelöscht, bleibt die Subtraktions-oder Additionsfläche in dem letzten Zusatand
/// erhalten.
/// Version 2.1   th@hsbCAD.de   23.02.2009
/// - Flächenberechnung bei Wandprojektionen weiter verbessert. Es werden nun auch 
///   Fenster an Wandenden erkannt
/// - Kontextbefehle erweitert: Flächen neu berechnen / Raum neu berechnen
/// Version 2.0   th@hsbCAD.de   18.02.2009
/// - korrekte Flächenerkennung bei horizontal geteilten Wänden
/// Version 1.9   th@hsbCAD.de   10.12.2008
/// - es werden nun auch Türen < 2,5m² übermessen
/// Version 1.8   th@hsbCAD.de   08.12.2008
/// - Öffnungen < 2,5m² werden übermessen
/// Version 1.7   th@hsbCAD.de   03.11.2008
/// Version 1.6   th@hsbCAD.de   20.10.2008
/// Version 1.3   th@hsbCAD.de   05.08.2008
/// - Auswahl mehrerer Räume möglich
/// - Projektion erfolgt auf Außenkante ACA-Wand
/// - erfordert <hsbCAD>\Custom\BF_AecSpace.dll
/// Version 1.2   th@hsbCAD.de   31.07.2008
/// - Flächenauswertung gegen ACA Deckenelemente ergänzt
/// Version 1.1   th@hsbCAD.de   31.07.2008
/// - katalogbasierte Dialogunterdrückung ergänzt
/// - manuelle Additions- und Subtraktionsflächen via Kontext für
///    Wand und Deckenflächen verfügbar
 



// basics and props
	U(1,"mm");
	double dEps = U(.001);
	int nDebug = 0;	
	
	String sArNY[] = { T("|No|"), T("|Yes|")};
		
	PropDouble dMaxHeight(0, 0, T("|max. Height|"));

	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
	PropString sLayerGroup(1, "", T("|Group, Layername or Zone Character|"));	
	String sPatterns[] ={T("|None|")};
	sPatterns.append(_HatchPatterns);
	PropString sHatch(2,sPatterns,T("|Hatch pattern|"));	
	PropDouble dHatchScale(1,U(70),T("Hatch scale"));
	PropString sShowTag(3,sArNY,T("|Show Tag|"));
		
	String sPropSetRoom = "Raum";	
	String sArType[] = {"WallArea","CeilingArea"};
	

	
	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\BF_AecSpace.dll";
	String strType = "hsbSoft.Tsl.BFAecSpace.BFSpace";
	String strFunction = "GetSpaceProfile";
	Map mapIn, mapOut;	
	
// on insert
	if (_bOnInsert)
	{
		//if (insertCycleCount()>1) { eraseInstance(); return; }
		
		PropString sMatWall(4,"",T("|Material Wall|"));	
		PropString sMatCeiling(5,"",T("|Material Ceiling|"));	
		PropString sMatRoof(6,"",T("|Material Roof interior Face|"));
		
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialogOnce();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		setCatalogFromPropValues(T("|_Default|"));
	
		PrEntity ssE("|Select rooms|", Entity());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();

		Entity entErase[0];	
		for (int i=0;i<ents.length();i++)
		{
			if (ents[i].typeDxfName() == "AEC_SPACE")
				_Entity.append(ents[i]);
			else if (ents[i].bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst) ents[i];
				if (tsl.scriptName() == scriptName())
					entErase.append(ents[i]);
			}
		}
		// erase
		for (int i=0;i<entErase.length();i++)
			entErase[i].dbErase();

	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
	
		dArProps.append(dMaxHeight);
		dArProps.append(dHatchScale);		
		sArProps.append(sDimStyle);
		sArProps.append(sLayerGroup);
		sArProps.append(sHatch);
		sArProps.append(sShowTag);		
		
		for (int i=0;i<_Entity.length();i++)
		{
			
			Map mapTsl;	
			entAr.setLength(0);
			entAr.append(_Entity[i]);
			mapIn.setEntity("HANDLE", _Entity[i]);
			mapTsl= callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
			mapTsl.setInt("roomMode",0);
			
			reportNotice("\n" + T("|Create room|")  + " " + mapTsl.getString("roomName") + "...");
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
		}
		
		if (_Entity.length()>0)
			reportNotice("\n" + T("|Completed|"));
		else
			reportNotice("\n" + T("|No success because no ACA rooms were in selection set|"));			
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________

// max height
	double dMaximalHeight = dMaxHeight;
	if (dMaximalHeight <=0) dMaximalHeight =U(20000);
	
// tag
	int nShowTag = sArNY.find(sShowTag);	

// START room mode__________________________________START room mode__________________________START room mode________________
	if (_Map.getInt("roomMode") == 0)	
	{
		PropString sMatWall(4,"",T("|Material Wall|"));	
		PropString sMatCeiling(5,"",T("|Material Ceiling|"));	
		PropString sMatRoof(6,"",T("|Material Roof interior Face|"));

	// set properties from catalog
		if (_bOnDbCreated)
			setPropValuesFromCatalog(T("|_Default|"));
			
	// Display
		Display dp(144);
		dp.showInDispRep("Flächen und Massen");

		
	// declare the room
		Entity room;
		PLine plRoom;
		TslInst tslArea[0];
	
	// loop entities to find room
		for (int i=0;i<_Entity.length();i++)
		{
			setDependencyOnEntity(_Entity[i]);
			Entity ent = _Entity[i];
			if (ent.typeDxfName() == "AEC_SPACE" && !room.bIsValid())
			{
				room = _Entity[i];
				break;
			}
		}
		
	// now since the room should have been found look for attached area tsl's, but make sure that they are linked to same room
		for (int i=0;i<_Entity.length();i++)
		{
			Entity ent = _Entity[i];
			if (ent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst) ent;
				Entity entsTsl[] = tsl.entity();
				for (int e=0;e<entsTsl.length();e++)
				{
					if (entsTsl[e].typeDxfName() == "AEC_SPACE" && room == entsTsl[e] &&
					 (tsl.scriptName() == scriptName() || (_bOnDebug && tsl.scriptName()=="BF-Raum"))
					 && tsl.bIsValid())
					{
						setDependencyOnEntity(_Entity[i]);
						tslArea.append(tsl);
					}
				}
			}
		}		
		
	// stop
		if (!room.bIsValid())
		{
			eraseInstance();
			return;	
		}	

	// add triggers
		String sTrigger[] = {T("|Add PLine|"), T("|Recalculate Areas|"), T("|Recalculate Room|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
	
	// trigger0: addpline
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			EntPLine epl = getEntPLine();
			if (_Entity.find(epl)<0)
				_Entity.append(epl);
			setExecutionLoops(2);
		}

	// trigger1: recalc areas
		if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		{
			// info to the user
			reportNotice("\n" + tslArea.length() + " " + T("|Dependecies will be removed|") + "...");
			// erase all linked atslArea.length()rea tsl's
			for (int i=0;i<tslArea.length();i++)
				tslArea[i].dbErase();
			tslArea.setLength(0);
			reportNotice(T("|done|"));
			
			_Map.setInt("segmentModeCreated",false);
			_Map.setInt("roofModeCreated",false); 
			
			setExecutionLoops(2);
		}		
	// trigger2: recalc room
		if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
		{
		// declare the tslProps
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[0];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
		
			dArProps.append(dMaxHeight);
			dArProps.append(dHatchScale);		
			sArProps.append(sDimStyle);
			sArProps.append(sLayerGroup);
			sArProps.append(sHatch);
			sArProps.append(sShowTag);		

			Map mapTsl;	
			entAr.setLength(0);
			entAr.append(room);
			mapIn.setEntity("HANDLE", room);
			mapTsl= callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
			mapTsl.setInt("roomMode",0);
			
			reportNotice("\n" + T("|Create room|")  + ": " + mapTsl.getString("roomName") + "...");
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
			
			if (room.bIsValid())
			{
				// erase all area tsl's which are linked to previous room tsl
				for (int i=0;i<tslArea.length();i++)
					tslArea[i].dbErase();
				tslArea.setLength(0);
				eraseInstance();
				return;
			}
			else
				reportNotice("\n" + T("|No success because no ACA rooms were in selection set|"));			
			
		}		
				
	// get the outline of the room from the map
		PLine plArRoom[0];
		Map mapProfiles = _Map.getMap("PROFILE[]");
		for (int i=0;i<mapProfiles .length();i++)
		{
			Map mapProfile = mapProfiles.getMap("PROFILE");	
			if (mapProfile.hasPLine(0))
			{
				plArRoom.append(mapProfile.getPLine(0));
				int bIsOp = mapProfile.getInt("VOID");
			}
		}
		// temporarly catch the first one, as the rings are not exported by the .net app
		if (plArRoom.length()> 0)
			plRoom = plArRoom[0];
		
	// assignment
		if (sLayerGroup != "")
		{
			// find group name
			int bFound;
			Group grAll[] = Group().allExistingGroups();
			for (int i=0;i<grAll.length();i++)
				if (grAll[i].name() == sLayerGroup)
				{
					bFound=true;
					grAll[i].addEntity(_ThisInst,TRUE,0,'T');
					break;	
				}
	
			// no valid groupname found, assuming it is a layername
			if (!bFound)
			{
				String sLayer = sLayerGroup;
				sLayer.makeUpper();
	
			// group assignment via entity
				String sGroupChars[] = {	'T', 'I','J','Z','C'};
				if (sLayer.length()==1 && sGroupChars.find(sLayer)>-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
				{
					Entity ent = room; // assign your entity here
					Group grEnt[0];
					grEnt = ent.groups();
					for (int g = 0; g < grEnt.length(); g++)	
						grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
				}
				else
					assignToLayer(sLayerGroup);
			}
		}	
	// room data and geometry
		//PLine plRoom = room.getPLine();
		plRoom.vis(4);		
	
	// return if pline is invalid
		if(plRoom.vertexPoints(true).length()<3)
		{
			dp.color(1);
			dp.draw(scriptName() + ": " + T("|Append Polylinie|"), _Pt0,_XW,_YW,0,0,_kDeviceX);
			return;			
		}
	
	// get floor group
		Group grRoom[] = room.groups();
		Group grFloor;
		String sFloorName;
		for (int i=0;i<grRoom.length();i++)
		{
			Group gr;
			gr.setName(grRoom[i].namePart(0)+"\\"+grRoom[i].namePart(1));
			if (gr.bIsDeliverableContainer())
			{
				grFloor = gr;
				sFloorName=grRoom[i].namePart(0)+"\\"+grRoom[i].namePart(1);
				plRoom.projectPointsToPlane(Plane(_PtW+_ZW*grFloor.dFloorHeight(), _ZW),_ZW);
				_Pt0 = plRoom.ptStart();
				break;	
			}
		}
	
	// get element groups of floor
		Group grAllEl[] = grFloor.allElementGroups();
		Group grEl[0];
		for (int i=0;i<grAllEl.length();i++)	
			if (sFloorName == grAllEl[i].namePart(0)+"\\"+grAllEl[i].namePart(1))
				grEl.append(grAllEl[i]);
	
	// collect all walls in floor group
		Wall wallFloor[0];
		Entity entWall[] = grFloor.collectEntities(true,Wall(),_kModelSpace);
		for (int i=0;i<entWall.length();i++)
			wallFloor.append((Wall)entWall[i]);
			
	// room pp's
		PlaneProfile ppRoom, ppRoom2;
		ppRoom = PlaneProfile(plRoom);
		ppRoom2 = ppRoom;
		ppRoom2.shrink(-U(1));
		
	// find adjacent elements to room
		Element elRoom[0];
		Wall wallRoom[0];
		LineSeg lsEl[0];
		Point3d ptRoom[] = plRoom.vertexPoints(false);
		int nCol;
		for (int i=0;i<ptRoom.length()-1;i++)		
		{
			Vector3d vxSeg, vySeg;
			vxSeg = ptRoom[i+1]-ptRoom[i];
			vxSeg.normalize();
			vySeg = vxSeg.crossProduct(-_ZW); 	
			LineSeg ls(ptRoom[i]+vySeg*U(1),ptRoom[i+1]-vySeg*U(1));
			PLine pl;
			pl.createRectangle(ls,vxSeg,vySeg);
			PlaneProfile ppSeg(pl);
			
			for (int e=0;e<wallFloor.length();e++)
			{
				// -replace hsbData elemenet approach
				// -replace Element el =grEl[e].elementLinked();
				// -replace if (el.bIsKindOf(ElementWall()))
				Wall wall = wallFloor[e];
				{
					// outline approach
						//PlaneProfile ppEl(el.plOutlineWall());
					// -replace PlaneProfile ppEl(CoordSys(el.ptOrg(), el.vecX(), -el.vecZ(), -el.vecY()));	
					PlaneProfile ppEl();//wall.coordSys());
					// -replace Body bdEl = el.realBody();
					Body bdEl = wall.realBody(); 
			
					PlaneProfile ppShadow = bdEl.shadowProfile(Plane(wall.coordSys().ptOrg(),wall.coordSys().vecY()));
					//ppShadow.vis(5);	
					PLine plShadow[] = ppShadow.allRings();
					int bIsOp[] = ppShadow.ringIsOpening();
					for (int r=0; r<plShadow.length(); r++) 
						if (!bIsOp[r])
							ppEl.joinRing(plShadow[r],_kAdd);
					//ppSeg.vis(1);
					//ppEl.vis(2);	
					ppEl.intersectWith(ppSeg);
					
					if (ppEl.area()>U(1)*U(1))
					{
						// calc adjacent segment		
						ppEl = PlaneProfile();//wall.coordSys());	
						for (int r=0; r<plShadow.length(); r++) 
							if (!bIsOp[r])
							{
								ppEl.joinRing(plShadow[r],_kAdd);	
								//plShadow[r].vis(1);	
							}	
						ppEl.vis(1);
						ppEl.shrink(-U(1));
						ppEl.intersectWith(ppRoom2);
						ppEl.intersectWith(ppRoom);
						ls = ppEl.extentInDir(vxSeg);
						PLine plSeg (ptRoom[i],ptRoom[i+1]);
						Point3d pt1 = plSeg.closestPointTo(ls.ptStart());
						Point3d pt2 = plSeg.closestPointTo(ls.ptEnd());
						ls = LineSeg(pt1,pt2);
						ls.vis(e);
						// append adjacent element and segment
						// -replace elRoom.append(el);
						wallRoom.append(wall);
						//wall.realBody().vis(2);	
						lsEl.append(ls);
					}
				}
			}// next e	
		}// next i

	// collect potential slabs
		Entity entSlab[] = grFloor.collectEntities(TRUE,Slab(),_kModelSpace);
		Slab slabs[0];
		PlaneProfile ppSlab[0];
		for (int i=0;i<entSlab.length();i++)	
		{
			Slab slab = (Slab)entSlab[i];
			CoordSys csSlab = slab.coordSys();
			csSlab.vecY().vis(csSlab.ptOrg(),1);		
			
			// collect only slabs which are above floor level
			if (_ZW.dotProduct(csSlab.ptOrg()-_PtW)>grFloor.dFloorHeight())
			{
				PlaneProfile pp = slab.realBody().extractContactFaceInPlane(Plane(csSlab.ptOrg(),csSlab.vecY()),U(1));
				pp.intersectWith(ppRoom);
				if (pp.area() > U(1)*U(1))
					slabs.append(slab);
				//pp.vis(2);
				//slab.realBody().vis(89);
			}
		}
		
	// calculate the room body
		Body bdRoom(plRoom,_ZW*dMaximalHeight,1);
	
	// trim the room body by intersecting slabs
		for (int i=0;i<slabs.length();i++)
		{	
			CoordSys csSlab = slabs[i].coordSys();
			// subtract the extruded boundary of the slab
			PlaneProfile pp = slabs[i].realBody().extractContactFaceInPlane(Plane(csSlab.ptOrg(),csSlab.vecY()),U(1));
			// project plRoom to slab
			PLine plRoomSlab = plRoom;
			plRoomSlab.projectPointsToPlane(Plane(csSlab.ptOrg(), csSlab.vecY()),_ZW);
			pp.intersectWith(PlaneProfile(plRoomSlab));
			PLine plRings[] = pp.allRings();
			int bIsOp[] = pp.ringIsOpening();
			for (int r=0;r<plRings.length();r++)
			{
				if (!bIsOp[r])
				{
					Body bdSub(plRings[r],_ZW*dMaximalHeight,1);
					bdRoom.subPart(bdSub);	
				}	
			}// next r			
		}		
	
	//trim the room body by intersecting roofplanes
		Entity entErp[] = grFloor.collectEntities(TRUE,ERoofPlane(),_kModelSpace);
		ERoofPlane erps[0];
		PlaneProfile ppErp[0];
		for (int i=0;i<entErp.length();i++)	
		{	
			ERoofPlane erp = (ERoofPlane)entErp[i];
			CoordSys csErp = erp.coordSys();
			csErp.vecZ().vis(csErp.ptOrg(),1);			
	
			// subtract the extruded boundary of the slab
			PlaneProfile pp(erp.plEnvelope());
			// project plRoom to roofplane
			PLine plRoomRoofplane = plRoom;
			plRoomRoofplane.projectPointsToPlane(Plane(csErp.ptOrg(), csErp.vecZ()),_ZW);
			pp.intersectWith(PlaneProfile(plRoomRoofplane));
			// collect potential roofplanes
			if (pp.area() > U(1)*U(1))
				erps.append(erp);	
			else
				continue;
	
			PLine plRings[] = pp.allRings();
			int bIsOp[] = pp.ringIsOpening();
			for (int r=0;r<plRings.length();r++)
			{
				if (!bIsOp[r])
				{
					Body bdSub(plRings[r],_ZW*dMaximalHeight,1);
					bdRoom.subPart(bdSub);	
				}	
			}// next r			
		}	
		bdRoom.vis(3);

	
	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
	
		dArProps.append(dMaximalHeight);
		dArProps.append(dHatchScale);
			
		sArProps.append(sDimStyle);
		sArProps.append(sHatch);

	// room volume on creation since the room tsl is still open
		Beam bmRoom;
		if (_bOnDbCreated)
		{
			bmRoom.dbCreate(bdRoom);
			bmAr.append(bmRoom);
		}
			
		Map mapTsl;
		mapTsl.setString("layer", _ThisInst.layerName());
	
	// flag which modes to be created
		int bCreateSegmentMode, bCreateRoofMode;
		if (!_Map.getInt("segmentModeCreated") && plRoom.vertexPoints(true).length()>2)
			bCreateSegmentMode=true;
		if (!_Map.getInt("roofModeCreated") && plRoom.vertexPoints(true).length()>2)
			bCreateRoofMode=true;	
					
	// project wall area
		if (_bOnDbCreated ||  (_bOnRecalc && _kExecuteKey==sTrigger[1]) ) reportNotice("\n   " + T("|creating wall projections|") + "...");
		for (int e=0;e<wallRoom.length();e++)
		{
			Vector3d vxSeg, vySeg;;
			vxSeg= lsEl[e].ptEnd()-lsEl[e].ptStart();
			vxSeg.normalize();
			vySeg = vxSeg.crossProduct(-_ZW);
			
			//LineSeg lsMinMax =  elRoom[e].segmentMinMax();
			vySeg.vis(lsEl[e].ptMid(),3);
			//Point3d pt1 = lsMinMax.ptStart();
			//Point3d pt2 = lsMinMax.ptEnd();
			//Body bd (lsMinMax.ptMid(),elRoom[e].vecX(),elRoom[e].vecY(),elRoom[e].vecZ(), 
			//	abs(elRoom[e].vecX().dotProduct(pt2-pt1)), 
			//	abs(elRoom[e].vecY().dotProduct(pt2-pt1)),
			//	abs(elRoom[e].vecZ().dotProduct(pt2-pt1)),0,0,0);
			
			//Body bd = elRoom[e].realBody();	
			//bd.vis(2);
			
			Body bd = wallRoom[e].realBody();
			
			PlaneProfile ppProf = bd.extractContactFaceInPlane(Plane(lsEl[e].ptMid(),vySeg), U(1));
			PlaneProfile ppProfRoom = bdRoom.extractContactFaceInPlane(Plane(lsEl[e].ptMid(),vySeg), U(1));
			ppProf.intersectWith(ppProfRoom);
			ppProf.vis(e);	
			
			if (bCreateSegmentMode)
			{
				mapTsl.setInt("roomMode",1);// wall seg mode
				mapTsl.setVector3d("vxSeg",vxSeg);
				mapTsl.setVector3d("vySeg",vySeg);
				mapTsl.setEntity("room",_ThisInst);
				mapTsl.setString("matWall", sMatWall);
				ptAr.setLength(0);
				ptAr.append(lsEl[e].ptMid());
				ptAr.append(lsEl[e].ptStart());			
				ptAr.append(lsEl[e].ptEnd());
				entAr.setLength(0);
				entAr.append(wallRoom[e]);//entAr.append(elRoom[e]);
				entAr.append(room);
				sArProps.setLength(3);
				sArProps[1] = sMatWall;
				sArProps[2] = sHatch;
				tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
				tslNew.transformBy(Vector3d());
				_Entity.append(tslNew);
				//reportNotice("\n"+T("|Segment|") + " " + e + " " +  T("|has been created.|"));
			}
		}
		if (bCreateSegmentMode)
			_Map.setInt("segmentModeCreated",true);
		if (_bOnDbCreated)reportNotice(" " + T("|done|"));
	// project roofplanes area
		int bCeilingsDone;
		if (bCreateRoofMode)
		{
			if (_bOnDbCreated ||  (_bOnRecalc && _kExecuteKey==sTrigger[1]) ) reportNotice("\n   " + T("|creating ceiling projections|") + "...");			
			Entity entRoofSlab[0];
			// start with roofplane
			for (int j=0;j<erps.length();j++)
				entRoofSlab.append(erps[j]);
			for (int k=0;k<2;k++)
				{
				
				for (int e=0;e<entRoofSlab.length();e++)
				{			
					// verify if roofplane or slab makes contact with room body
					CoordSys cs;
					Vector3d vz;
					if (entRoofSlab[e].bIsKindOf(ERoofPlane()))
					{
						cs = ((ERoofPlane)entRoofSlab[e]).coordSys();
						vz = cs.vecZ();	
					}
					else if (entRoofSlab[e].bIsKindOf(Slab()))
					{
						cs = ((Slab)entRoofSlab[e]).coordSys();
						vz = cs.vecY();
					}
					
					
					//if (entRoofSlab[e].bIsKindOf(Slab())) vz = cs.vecY();
					vz.vis(cs.ptOrg(),2);
					PlaneProfile pp= bdRoom.extractContactFaceInPlane(Plane(cs.ptOrg(), vz), U(1));
					if (nDebug == 1)reportNotice("\npp area = " + pp.area() + " " + entRoofSlab[e].typeDxfName());
					pp.vis(1);
					if (pp.area() > U(1)*U(1))
					{
						mapTsl.setInt("roomMode",2);// roofplane mode
						mapTsl.setEntity("roomTsl",_ThisInst);
						mapTsl.setString("matCeiling", sMatCeiling);
						entAr.setLength(0);
						entAr.append(entRoofSlab[e]);
						entAr.append(room);
						ptAr.setLength(0);
						ptAr.append(pp.extentInDir(cs.vecX()).ptMid());
						sArProps.setLength(3);
						
						if (k==0)
							sArProps[1] = sMatRoof;	
						else if (k==1)
							sArProps[1] = sMatCeiling;		
						sArProps[2] = sHatch;							
						tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
						tslNew.transformBy(Vector3d());
						_Entity.append(tslNew);
						tslArea.append(tslNew);
						bCeilingsDone=true;
					}
				}// next slab or roofplane
			// switch to slab
			entRoofSlab.setLength(0);
			for (int j=0;j<slabs.length();j++)
				entRoofSlab.append(slabs[j]);
			}// next k
		}// end if bCreateRoofMode
		
		if (bCreateRoofMode && bCeilingsDone)
		{
			_Map.setInt("roofModeCreated",true);
			if (_bOnDbCreated ||  (_bOnRecalc && _kExecuteKey==sTrigger[1]) )reportNotice(" " + T("|done|"));	
		}
		
	// draw
		dp.draw(bdRoom);
		PlaneProfile ppFloorSurface = bdRoom.extractContactFaceInPlane(Plane(_Pt0,_ZW),U(10000));
		Hatch hatch(sHatch,dHatchScale);	
		hatch.setAngle(22.5);
		dp.draw(ppFloorSurface, hatch);	
		
	// get the extended property set
		Map mapSet = room.getAttachedPropSetMap(sPropSetRoom );
	
	// collect the data from the associated wall area tsl's
		double dWallAreaNet, dWallAreaBrut,dCeilingAreaNet, dCeilingAreaBrut;
		String sWallMat,sCeilingMat;
		for (int i=0;i<tslArea.length();i++)
		{	
			//retrigger the areas
			//tslArea[i].setPtOrg(Vector3d());
			double dAreaNet, dAreaBrut;
			String sAreaMat, sAreaType;
			// take the same group assignment as the room
			if (_bOnDbCreated)
				tslArea[i].assignToGroups(_ThisInst);
			dAreaNet = tslArea[i].map().getMap("TSLBOM").getDouble("netArea");
			dAreaBrut = tslArea[i].map().getMap("TSLBOM").getDouble("brutArea");
			sAreaMat = tslArea[i].map().getMap("TSLBOM").getString("Mat");
			sAreaType = tslArea[i].map().getMap("TSLBOM").getString("Type");

			int nType = sArType.find(sAreaType);
			// wall based
			if (nType == 0)
			{
				dWallAreaNet += 	dAreaNet;
				dWallAreaBrut += dAreaBrut;
				if (sWallMat == "")	sWallMat = sAreaMat ;
				else if (sWallMat != sAreaMat)	 sWallMat = T("|varies|");	
			}
			// roof based
			else if (nType == 1)
			{		
				dCeilingAreaNet+= 	dAreaNet;
				dCeilingAreaBrut+= dAreaBrut;
				if (sCeilingMat== "")	sCeilingMat= sAreaMat ;
				else if (sCeilingMat!= sAreaMat)	 sCeilingMat= T("|varies|");	
			}
		}
		
	// output the room volume
		double dVol = bdRoom.volume()/(U(1000)*U(1000)*U(1000));
		mapSet.setDouble("hsbRaum_Volumen",bdRoom.volume(),_kVolume);
	
		mapSet.setDouble("hsbWand_Bruttofläche",dWallAreaBrut,_kArea);	
		mapSet.setDouble("hsbWand_Nettofläche",dWallAreaNet,_kArea);
		mapSet.setString("hsbWand_Material",sWallMat);		
	
		mapSet.setDouble("hsbDecke_Bruttofläche",dCeilingAreaBrut,_kArea);
		mapSet.setDouble("hsbDecke_Nettofläche",dCeilingAreaNet,_kArea);
		mapSet.setString("hsbDecke_Material",sCeilingMat);		
		int nRet = room.setAttachedPropSetFromMap(sPropSetRoom,mapSet);

	// erase tmp room beam since tsl room was open for write
		if (bmRoom.bIsValid())
			bmRoom.dbErase();	
	}		
// END room mode__________________________________END room mode__________________________END room mode________________



// START wall segment mode________________________START wall segment mode________________START wall segment mode______
	else if (_Map.getInt("roomMode") == 1)// wall segment mode		
	{
		double dMinArea = U(2500000); // the min area (2,5m²) to ignore openings
		
		//setExecutionLoops(2);
		setOPMKey(sArType[0]);
		PropDouble dStartHeight(2, 0, T("|Start at Height|"));
		PropString sMat(1, "", T("|Material|"));	
		//PropString sHatch(2,_HatchPatterns,T("|Hatch pattern|"));	
		//PropDouble dHatchScale(2,U(70),T("Hatch scale"));
		// set properties from catalog
		if (_bOnDbCreated)
			setPropValuesFromCatalog(T("|_Default|"));

	// assignment
		if(_Map.getString("layer")!="")
			assignToLayer(_Map.getString("layer"));
			
	//Display
		Display dp(116);
		dp.showInDispRep("Flächen und Massen");
		dp.dimStyle(sDimStyle);
		Hatch hatch(sHatch,dHatchScale);	
				
	// declare the room and the wall
		Entity room;
		Wall wl;
	
	// add triggers
		String sTrigger[] = {T("|Add PLine|"), T("|Subtract PLine|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
			
	// trigger0: addpline
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			EntPLine epl = getEntPLine();
			PLine pl = epl.getPLine();
			Map map = _Map.getMap("add");
			int bFound;
			for (int i = 0; i< map.length();i++)
				if (map.keyAt(i) == epl.handle())
					bFound=true;
			if (!bFound)
			{
				map.setPLine(epl.handle(),pl);
				_Entity.append(epl);	
			}
			_Map.setMap("add",map);	
		}
	// trigger1: sub pline
		else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		{
			EntPLine epl = getEntPLine();
			PLine pl = epl.getPLine();
			Map map = _Map.getMap("sub");
			int bFound;
			for (int i = 0; i< map.length();i++)
				if (map.keyAt(i) == epl.handle())
					bFound=true;
			if (!bFound)
			{
				map.setPLine(epl.handle(),pl);
				_Entity.append(epl);	
			}
			_Map.setMap("sub",map);	
		}
	
		
	// loop entities
		for (int i=0;i<_Entity.length();i++)
		{
			Entity ent = _Entity[i];
			if (ent.typeDxfName() == "AEC_SPACE" && !room.bIsValid())
				room = _Entity[i];
			else if (ent.typeDxfName() == "AEC_WALL" && !wl.bIsValid())
				wl = (Wall)_Entity[i];
		}	
		
	// get the room Body
		Entity entRoom = _Map.getEntity("room");
		TslInst tslRoom = (TslInst)entRoom;
		Body bdRoom;
		if (_Beam.length()>0)
			bdRoom = _Beam[0].realBody();		
		else
			bdRoom = tslRoom.realBody();
		//bdRoom.vis(3);

		
	// stop
		if (!wl.bIsValid() || _PtG.length()<2 || !tslRoom.bIsValid() || !room.bIsValid())
		{
			eraseInstance();
			return;
		}
		
	// get the extended property set
		Map mapSet = room.getAttachedPropSetMap(sPropSetRoom );
		
		// declare standards	
		Point3d ptOrg;
		Vector3d vx,vy,vz;
		ptOrg = wl.coordSys().ptOrg();	
		vx=wl.coordSys().vecX();
		vy=wl.coordSys().vecY();
		vz=wl.coordSys().vecZ();
		
		Vector3d vxSeg, vySeg, vzSeg;
		vxSeg= _Map.getVector3d("vxSeg");
		vySeg= _Map.getVector3d("vySeg");
		vzSeg = vxSeg.crossProduct(vySeg);
		vySeg.vis(_Pt0,3);
		vzSeg.vis(_Pt0,150);

		//_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);
		for (int i=0;i<2;i++)
			_PtG[i] = _PtG[i] - vySeg*vySeg.dotProduct(_PtG[i]-_Pt0)- _ZW*_ZW.dotProduct(_PtG[i]-_Pt0);	
	
	// the segmented wall body
		Body bdWall = wl.realBody();
		//bdWall.vis(4);
		
	// the segment
		LineSeg ls(_PtG[0],_PtG[1]);
		ls.ptMid().vis(1);
		//bdRoom.vis(2);
	
	// the outer contour derived from room projection	
		PlaneProfile ppProfRoom = bdRoom.extractContactFaceInPlane(Plane(ls.ptMid(),vySeg), U(100));
		PlaneProfile ppProfRoomNet;
	
	// since the wall might be splitted horizontal subtract anything below the baseline
		PLine plBaseLine();
		Point3d ptBaseMid = (wl.ptStart()+wl.ptEnd())/2;
		double dBaseWidth = abs(vxSeg.dotProduct(wl.ptStart()-wl.ptEnd()));
		plBaseLine.createRectangle(LineSeg(ptBaseMid-.5*vxSeg*dBaseWidth,ptBaseMid+.5*vxSeg*dBaseWidth-_ZW*U(5000)),vxSeg,_ZW);
		PlaneProfile ppBaseLine(plBaseLine);
		ppProfRoom.subtractProfile(ppBaseLine);
		//reportNotice("\n"+dBaseWidth);

		
	// build an increased inversed	
		PlaneProfile ppInverse = ppProfRoom;
		ppInverse.shrink(-U(200));
		ppInverse.subtractProfile(ppProfRoom);
		//ppInverse.vis(2);
				
	// merge the wall body projection with the increased to achieve solutions for potential openings at edges
		PlaneProfile ppWall(bdWall.extractContactFaceInPlane(Plane(ls.ptMid(),vySeg), U(100)));
		ppWall.unionWith(ppInverse);
		//ppWall.vis(3);
		
	//redefine the pp by it's outline
		PLine plRings[] = ppWall.allRings();
		int bIsOp[] = ppWall.ringIsOpening();	
			
	// rebuild and get outer wall shape
		ppWall=PlaneProfile ();
		for (int r=0;r<plRings.length();r++)
		{
			if (!bIsOp[r] && ppWall.area() < pow(dEps,2))
				ppWall= PlaneProfile(plRings[r]);
			if (!bIsOp[r] && ppWall.area() >= pow(dEps,2))
				ppWall.unionWith(PlaneProfile(plRings[r]));
		}
		
		ppWall.intersectWith(ppProfRoom);
		ppWall.subtractProfile(ppInverse);

		ppProfRoom = ppWall;
		
	// add valid openings (> 2,5m²)	
		for (int r=0;r<plRings.length();r++)
		{
			PlaneProfile ppThis = ppWall;
			ppThis.intersectWith(PlaneProfile(plRings[r]));
			double dIntersectThis =ppThis.area(); 
			if (bIsOp[r] && plRings[r].area() >=dMinArea && dIntersectThis>pow(dEps,2))
			{
				ppWall.joinRing(plRings[r],_kSubtract);
				//plRings[r].vis(1);
			}
		}			
	
	// subtrract everything outside (left and right )of the wall
		Point3d ptStartEnd[] = {_PtG[0],_PtG[1]};
		ptStartEnd = Line(_Pt0,vxSeg).orderPoints(ptStartEnd);
		PLine plRec;
		plRec.createRectangle(LineSeg(ptStartEnd[0],ptStartEnd[0]-vxSeg*U(20000)+vy*U(10000)),vxSeg,vy);
		ppWall.joinRing(plRec,_kSubtract);
		ppProfRoom.joinRing(plRec,_kSubtract);
		plRec.createRectangle(LineSeg(ptStartEnd[1],ptStartEnd[1]+vxSeg*U(20000)+vy*U(10000)),vxSeg,vy);
		ppWall.joinRing(plRec,_kSubtract);
		ppProfRoom.joinRing(plRec,_kSubtract);
		ppProfRoomNet	= ppWall;
		ppProfRoomNet.vis(4);	

	// collect all additional pline based openings
		Map map;
		map = _Map.getMap("add");		
		for (int i=0;i<map.length();i++)
		{
			if (_bOnDebug)reportNotice("\nadding custom pline " + i);
			PLine pl = map.getPLine(i);
			pl.projectPointsToPlane(Plane(_Pt0,vySeg),vySeg);
			ppProfRoom.unionWith(PlaneProfile(pl));	
		}
		
	// brut area
		double dAreaBrut = ppProfRoom.area();	
		
	// collect all additional pline based openings
		map = _Map.getMap("sub");		
		for (int i=0;i<map.length();i++)
		{
			if (_bOnDebug)reportNotice("\nsubtracting custom pline " + i);
			PLine pl = map.getPLine(i);
			pl.projectPointsToPlane(Plane(_Pt0,vySeg),vySeg);
			ppProfRoomNet.subtractProfile(PlaneProfile(pl));	
		}
		double dAreaNet = ppProfRoomNet.area();	
	
			
	// bom
		Map mapPart;
		String sCompare;	
		mapPart.setInt("Qty",1);
		mapPart.setDouble("Length",Vector3d(_PtG[1]-_PtG[0]).length());
		mapPart.setDouble("NetArea",dAreaNet );
		mapPart.setDouble("BrutArea",dAreaBrut);
		mapPart.setString("Mat",sMat);
		//mapPart.setString("Information",el.number());
		mapPart.setString("Type",sArType[0]);
		mapPart.setString("Name", mapSet.getString("Name"));
		sCompare = _ThisInst.handle();					
		_Map.setMap("TslBOM",mapPart);	
	
	// grip for text
		if (_PtG.length() < 3)
			_PtG.append(ppProfRoomNet.extentInDir(vxSeg).ptMid() + vySeg * dp.textHeightForStyle("O",sDimStyle)*5);	
	// draw	
		if (nShowTag)
		{
			String sOut;
			sOut = mapSet.getString("Name");
			dp.draw(T("|Wall Area|") + ": " +sOut,_PtG[2] ,vxSeg,vySeg,0,3,_kDevice);		
			sOut.formatUnit(dAreaBrut/U(1000000),2,2);
			dp.draw(T("|Brutto|") + ": " +sOut + " m²",_PtG[2],vxSeg,vySeg,0,0,_kDevice);	
			sOut.formatUnit(dAreaNet/U(1000000),2,2);
			dp.draw(T("|Netto|") + ": " +sOut + " m²",_PtG[2],vxSeg,vySeg,0,-3,_kDevice);	
		}
		dp.draw(ppProfRoomNet, hatch);
		dp.draw(ppProfRoomNet);		

	}
	

// END wall segment mode__________________________END wall segment mode__________________END wall segment mode______		





// START roof segment mode________________________START roof segment mode________________START roof segment mode______
	else if (_Map.getInt("roomMode") == 2)// ceiling mode		
	{
		//setExecutionLoops(2);
		setOPMKey(sArType[1]);
		PropString sMat(1, "", T("|Material|"));	
		//PropString sHatch(2,_HatchPatterns,T("|Hatch pattern|"));	
		//PropDouble dHatchScale(2,U(70),T("Hatch scale"));
		if (_bOnDbCreated)
			sMat.set(_Map.getString("matCeiling"));
				
		if (nDebug == 1)reportNotice("\n" + sArType[1]);


	// assignment
		if(_Map.getString("layer")!="")
			assignToLayer(_Map.getString("layer"));
	
	// add triggers
		String sTrigger[] = {T("|Add PLine|"), T("|Subtract PLine|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
	
	// trigger0/1: add or sub a pline
		if (_bOnRecalc && (_kExecuteKey==sTrigger[0] || _kExecuteKey==sTrigger[1])) 
		{
			String sSubAdd = "add";
			if (_kExecuteKey==sTrigger[1])
				sSubAdd = "sub";
			EntPLine epl = getEntPLine();
			PLine pl = epl.getPLine();
			Map map = _Map.getMap("add");
			map.setPLine(epl.handle(),pl);
			_Entity.append(epl);	
			_Map.setMap("add",map);	
		}
		
	// declare the room
		Entity room;
		ERoofPlane erp;
		Slab slab;
	
	// loop entities
		for (int i=0;i<_Entity.length();i++)
		{
			setDependencyOnEntity( _Entity[i]);
			Entity ent = _Entity[i];
			if (ent.typeDxfName() == "AEC_SPACE" && !room.bIsValid())
				room = _Entity[i];
			else if(ent.bIsKindOf(ERoofPlane()))
				erp =(ERoofPlane)ent;	
			else if(ent.bIsKindOf(Slab()))
				slab =(Slab)ent;	
		}	
	
	// get the room Body
		Entity entTslRoom = _Map.getEntity("roomTsl");
		TslInst tslRoom = (TslInst)entTslRoom ;
		Body bdRoom;
		if (_Beam.length()>0)
			bdRoom = _Beam[0].realBody();		
		else
			bdRoom = tslRoom.realBody();
		bdRoom.vis(3);
	
	// stop
		if ((!slab.bIsValid() && !erp.bIsValid()) || !tslRoom.bIsValid() || !room.bIsValid())
		{
			eraseInstance();
			return;
		}

	// get the extended property set
		Map mapSet = room.getAttachedPropSetMap(sPropSetRoom );	
		
		CoordSys cs;
		Vector3d vx,vy,vz;
		
	// detect roofplane or slab's coordsys
		if (erp.bIsValid())
		{
	 		cs = erp.coordSys();
			vz = cs.vecZ();
			if (nDebug == 1)
				reportNotice("\neroofplane" + erp.groups());
		}
		else if (slab.bIsValid())
		{
	 		cs = slab.coordSys();
			vz = cs.vecY();
			if (nDebug == 1)
				reportNotice("\nslab" + " " + slab.groups());
		}

		vx = cs.vecX();
		vy = vx.crossProduct(-vz);
		
	// the contacting profile
		PlaneProfile pp= bdRoom.extractContactFaceInPlane(Plane(cs.ptOrg(),vz),U(1));
	
	// get all sub and add plines, project to erp and add or subtract
		for (int k=0;k<2;k++)
		{

			Map map;
			if(k==1) map = _Map.getMap("add");
			if(k==0) map = _Map.getMap("sub");				
			for (int i=0;i<map.length();i++)
			{
				if (map.hasPLine(i))
				{
					PLine pl = map.getPLine(i);	
					String sHandle = map.keyAt(i);
					
					// check if the entPline can be found. take values from it
					for (int j=0;j<_Entity.length();j++)
						if (_Entity[j].handle()==sHandle)
						{
							EntPLine epl = (EntPLine) _Entity[j];
							pl = epl.getPLine();
							
							// re-store the pline as it might have changed since being prompted for it
							map.setPLine(sHandle,pl);
						}

					pl.projectPointsToPlane(Plane(cs.ptOrg(),vz),_ZW);//cs.vecZ()
					if(k==1) pp.unionWith(PlaneProfile(pl));	
					if(k==0) pp.subtractProfile(PlaneProfile(pl));	
				}
			}
			if (k==1) _Map.setMap("add",map);
			else if (k==0) _Map.setMap("sub",map);			
		}
		pp.vis(5);	
		//_Pt0 = pp.extentInDir(cs.vecX()).ptMid();
	
	// brut/net area
		double dAreaBrut = pp.area();
		double dAreaNet;		
		PLine plRings[] = pp.allRings();
		int bIsOp[] = pp.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r])
				dAreaNet+= PlaneProfile(plRings[r]).area();	

	// bom
		Map mapPart;
		String sCompare;	
		mapPart.setInt("Qty",1);
		mapPart.setDouble("NetArea",dAreaNet);
		mapPart.setDouble("BrutArea",dAreaBrut);
		mapPart.setString("Mat",sMat);
		mapPart.setString("Name", mapSet.getString("Name"));
		mapPart.setString("Type",sArType[1]);	
		sCompare = _ThisInst.handle();					
		_Map.setMap("TslBOM",mapPart);		
		
	//Display
		Display dp(224);
		dp.showInDispRep("Flächen und Massen");
		dp.dimStyle(sDimStyle);
		Hatch hatch(sHatch,dHatchScale);	
		hatch.setAngle(45);
	
	// draw	
		if (nShowTag)
		{
			String sOut;
			sOut = mapSet.getString("Name");
			dp.draw(T("|Ceiling Area|") + ": " +sOut,_Pt0 ,cs.vecX(),cs.vecY(),0,3,_kDeviceX);		
			sOut.formatUnit(dAreaBrut/U(1000000),2,2);
			dp.draw(T("|Brutto|") + ": " +sOut + " m²",_Pt0,cs.vecX(),cs.vecY(),0,0,_kDeviceX);	
			sOut.formatUnit(dAreaNet/U(1000000),2,2);
			dp.draw(T("|Netto|") + ": " +sOut + " m²",_Pt0,cs.vecX(),cs.vecY(),0,-3,_kDeviceX);	
		}
		dp.draw(pp, hatch);	
		dp.draw(pp);
}		











#End
#BeginThumbnail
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
##__9
`









#End
