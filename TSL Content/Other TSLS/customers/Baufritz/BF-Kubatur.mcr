#Version 8
#BeginDescription
Version 1.2   04.11.2008   th@hsbCAD.de
   - es sind keine hsbErgänzungsdaten mehr erforderlich
Version 1.1   18.08.2008   th@hsbCAD.de
   - Projektion erfolgt auf Außenkante ACA-Wand
   - Darstellungssatz ergänzt
Version 1.0   04.08.2008   th@hsbCAD.de
   - berechnet die Kubatur eines Projektes
   - es wird das umhüllende Volumen aller Wände gegen vorhandene ACA Dach-/
     Deckenelemente, sowie das Volumen letzterer berrechnet. Optional können manuell beliebige
     Volumen zur Kubaturberrechnung ergänzend hinzugefügt werden
   - das TSL BF-Kubatur aktualisiert sich nur auf Anforderung oder bei  
     den üblichen Ereignissen (Einfügepunkt verschieben, Zeichnung öffnen, Eigenschaften ändern etc)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary>
/// This tsl calculates the total volume of a building
/// </summary>

/// <insert>
/// To insert this tsl select pick an insertion point and declare (optional) a group where to assign it to
/// </insert>

/// <remark>
/// This tsl is dependent from a certain structure of the Drawing. All relevant walls must be grouped in a
/// second level group and all corresponding slabs must be grouped in one of its subgroups
/// </remark>


// basics and props
	U(1,"mm");

	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));

// on insert
	if (_bOnInsert)
	{
		PropString sLayerGroup(1, "", T("|Group, Layername or Zone Character|"));	
		if (insertCycleCount()>1) { eraseInstance(); return; }	
		
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialogOnce();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
			
		_Pt0 = getPoint();
		
	// create a new instance to eliminate the 'X' since qty of properties varies in execution mode
		// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[] = {_Pt0};;
		int nArProps[0];
		double dArProps[0];
		String sArProps[]={sDimStyle};
		Map mapTsl;
		mapTsl.setString("layerGroup", sLayerGroup);
		tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps); // create new in
		eraseInstance();
		return;
	}			
//end on insert________________________________________________________________________________

// assignment
	if (_Map.hasString("layerGroup"))
	{
		String sLayerGroup = _Map.getString("layerGroup");
		Entity ent;
		if (_Entity.length()>0)
			ent = _Entity[0]; // assign your entity here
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
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1 && ent.bIsValid())
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
			}
		// create a new layer and/or assign it to it
			else
				assignToLayer(sLayerGroup);
		}
		//do only once
		_Map.removeAt("layerGroup",true);
	}		

// add triggers
	String sTrigger[] = {T("|Add Solid|"), T("|Remove Solid|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger0: add solid
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssE("|Select a solid to append to the total contour)|", Entity());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();

		for(int i = 0; i <ents.length();i++)
			if (_Entity.find(ents[i])<0)
				_Entity.append(ents[i]);
	}
// trigger1: remove solid
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		Entity ent = getEntity(T("|Select a solid to remove|"));
		int n = _Entity.find(ent);
		if (n>-1)
			_Entity.removeAt(n);
	}

// display
	Display dp(56), dpPlan(2);
	if (!_bOnDebug)
		dp.showInDispRep("Flächen und Massen");
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addViewDirection(_ZW);
	
// map parts
	Map mapParts;
// reset bom and shop
	_Map.removeAt("TslBom",true);
	_Map.removeAt("TslShop",true);	

// the ref point for output
	Point3d ptRef = _Pt0;

// collect level 1 groups
	Body bdTotal;
	String sKey[0], sValue[0];
	Group grHouses[] = Group().subGroups(FALSE); 
	for (int h=0; h<grHouses.length(); h++) 
	{
		Body bdHouse;
		Group grFloors[] = grHouses[h].subGroups(FALSE); // returns all floors of this level
		int nSubPos;
		for (int f=0; f<grFloors.length(); f++) 
		{
			Body bdFloor, bdSlab, bdSlabSub;
			
			if (grFloors[f].namePart(2) == "" && grFloors[f].collectEntities(true,Wall(),_kModelSpace).length()>0)//(grFloors[f].bIsDeliverableContainer())
			{
				//reportNotice("\ncontainer " +grFloors[f].namePart(1) );
				Group grElem[] = grFloors[f].subGroups(FALSE); // returns all third level groups of this level
				// collect all walls in subgroups
				Point3d ptOrg = _Pt0;
				ptOrg.setZ(grFloors[f].dFloorHeight());
				PlaneProfile pp(CoordSys(ptOrg, _XW,_YW,_ZW));
				double dMaxHeight=0;
				for (int e=0; e<grElem.length(); e++) 
				{
				// collect all walls in floor group
					
					Entity entWall[] = grElem[e].collectEntities(true,Wall(),_kModelSpace);
					for (int i=0;i<entWall.length();i++)
					{
						Wall wall=(Wall)entWall[i];	
						CoordSys csWall = wall.coordSys();
						Point3d ptOrgWall = csWall.ptOrg();
						Body bdWall = entWall[i].realBody();
						
					// get the outline of the wall
						PlaneProfile ppShadow = bdWall.shadowProfile(Plane(ptOrgWall,csWall.vecY()));
						PLine plShadow[] = ppShadow.allRings();
						int bIsOp[] = ppShadow.ringIsOpening();
						for (int i=0; i<plShadow.length(); i++) 
							if (!bIsOp[i])
								pp.joinRing(plShadow[i],_kAdd);
						double d = bdWall.lengthInDirection(csWall.vecY());
						if (dMaxHeight<d)
							dMaxHeight=d;
					}// next i wall ent

				}// next e
				if(dMaxHeight <=0)
					dMaxHeight = U(3000);
					
				// get biggest (outside) ring
				//pp.vis(f);
				PLine plBiggest;
				PLine plRings[] = pp.allRings();
				int bIsOp[] = pp.ringIsOpening();
				double dAreaMax;
				for (int r=0;r<plRings.length();r++)
					if (!bIsOp[r] && plRings[r].area()>dAreaMax)
					{
						dAreaMax = plRings[r].area();
						plBiggest= plRings[r];
					}
				if (plBiggest.vertexPoints(true).length()<3)
					continue;	
				pp = PlaneProfile(plBiggest);
				pp.vis(6);
				
			// create a floor body and declare possible slab body
				bdFloor = Body(plBiggest, _ZW*dMaxHeight,1);
				
			// trim the floor body to slabs and collect the total slab body
				Entity entSlab[] = grFloors[f].collectEntities(TRUE,Slab(),_kModelSpace);
				PlaneProfile ppSlab[0];
				for (int i=0;i<entSlab.length();i++)	
				{
					//reportNotice("\nslab "+ i);
					Slab slab = (Slab)entSlab[i];
					CoordSys csSlab = slab.coordSys();
					Point3d ptSlabOrg, ptSlabCen;
					ptSlabOrg=csSlab.ptOrg();
					ptSlabCen=slab.realBody().ptCen();
					int nSwapSlabDir=1;
					if (csSlab.vecY().dotProduct(ptSlabCen-ptSlabOrg)<0)
						nSwapSlabDir*=-1;
					csSlab.vecY().vis(ptSlabOrg,1);		
					
					// collect only slabs which are above floor level
					if (1)//_ZW.dotProduct(csSlab.ptOrg()-_PtW)>grFloors[f].dFloorHeight())
					{
						// slab thickness in world Z
						double dThickSlab = slab.realBody().lengthInDirection(csSlab.vecY());
						if (!csSlab.vecY().isPerpendicularTo(_ZW))
						{
							Point3d ptOrgTop = Line(csSlab.ptOrg(),_ZW).intersect(Plane(csSlab.ptOrg(),csSlab.vecY()), dThickSlab);
							dThickSlab = abs(_ZW.dotProduct(csSlab.ptOrg()-ptOrgTop));
						}
						// subtract the extruded boundary of the slab
						Plane pnSlab(csSlab.ptOrg(),csSlab.vecY());
						PlaneProfile ppSlab = slab.realBody().extractContactFaceInPlane(pnSlab,U(1));
						PLine plSlabRings[] = ppSlab.allRings();
						int bSlabIsOp[] = ppSlab.ringIsOpening();
						for (int r=0;r<plSlabRings.length();r++)
						{
							if (!bSlabIsOp[r])
							{
								// don't do for slabs wich are horizontal and below floor group height
								if (!csSlab.vecY().isParallelTo(_ZW) && 
									!csSlab.ptOrg().Z()<grFloors[f].dFloorHeight())
								{
									Body bdSub(plSlabRings[r],_ZW*dMaxHeight,1);
									//bdSub.vis(3);
									bdFloor.subPart(bdSub);	
								}
			
								PlaneProfile ppSlabSingle(plSlabRings[r]);
							
								PLine plProjected = plBiggest;
								plProjected.projectPointsToPlane(pnSlab,_ZW);
								PlaneProfile ppFloorProjected(plProjected);
					//ppFloorProjected.vis(5);			
								ppSlabSingle.intersectWith(ppFloorProjected);
													
								// get the extrude body of each non opening
								PLine plSlabSingleRings[] = ppSlabSingle.allRings();
								int bSlabSingleIsOp[] = ppSlabSingle.ringIsOpening();								
								for (int s=0;s<plSlabSingleRings.length();s++)
									if (!bSlabSingleIsOp[s])
									{
										bdSlab.addPart(Body(plSlabSingleRings[s],nSwapSlabDir*_ZW*dThickSlab,1));	
										//bdSlab.vis(1);		
										// add a subtract body on top of the slab (for versetztes pult slabs)	
										if (!csSlab.vecY().isParallelTo(_ZW))
										{
											PLine plSub = plSlabSingleRings[s];
											plSub.transformBy(_ZW * dThickSlab);
											bdSlabSub.addPart(Body(plSub,_ZW*U(10000),1));	
										}
									}
								ppSlabSingle.vis(2);
							}	
						}// next r		
					}
				}				
				bdSlab.subPart(bdSlabSub);
				bdSlabSub.vis(4);
			//	bdSlab.vis(3);
			//	bdFloor.vis(2);
				bdHouse.addPart(bdSlab);
				bdHouse.addPart(bdFloor);				
			
			}
			// bom
			Map mapPart;
			if (bdFloor.volume()>0)
			{
				mapPart.setInt("Qty",1);
				mapPart.setDouble("Volume",bdFloor.volume());
				mapPart.setString("Name", grFloors[f].namePart(1));
				mapPart.setString("Description",T("|Wall|"));	
				mapPart.setInt("subPosNum",nSubPos++);	
				mapParts.appendMap("parts", mapPart);
			}			
			if (bdSlab.volume()>0)
			{
				mapPart.setInt("Qty",1);
				mapPart.setDouble("Volume",bdSlab.volume());
				mapPart.setString("Name", grFloors[f].namePart(1));
				mapPart.setString("Description",T("|Ceiling/Roof|"));	
				mapPart.setInt("subPosNum",nSubPos++);		
				mapParts.appendMap("parts", mapPart);		
			}				
		}// next f

		dp.draw(bdHouse);
		bdTotal.addPart(bdHouse);
		// append house level data
		if (bdHouse.volume()>0)
		{
			sKey.append(grHouses[h].namePart(0));
			sValue.append(String().formatUnit(bdHouse.volume()/ (U(1000)*U(1000)*U(1000)),2,2));
		}
		Map mapPart;
		mapPart.setDouble("Volume",bdHouse.volume());
		mapPart.setString("Name", grHouses[h].namePart(0));
		mapPart.setString("Description",T("|House|"));	
		_Map.setMap("TslBom",mapPart);		
	}// next h

// add extra solids volume
	for(int i = 0; i < _Entity.length();i++)
	{
		Body bdInt= _Entity[i].realBody();
		Body bdInverse = bdInt;
		bdInverse.intersectWith(bdTotal);
		bdInt.subPart(bdInverse);
		// append extra volume
		if (bdInt.volume()>0)
		{
			sKey.append(T("|Solid|") + " " + (i+1));
			sValue.append(String().formatUnit(bdInt.volume()/ (U(1000)*U(1000)*U(1000)),2,2));
			bdTotal.addPart(bdInt);
			dp.draw(bdInt);
		}					
	}

// row total
	if (sKey.length()>1)
	{
		sKey.append(T("|Sum|"));
		sValue.append(String().formatUnit(bdTotal.volume()/ (U(1000)*U(1000)*U(1000)),2,2));
	}
	// draw table
	double dMaxWidth,dMaxWidth2;
	for (int i=0; i<sKey.length(); i++)
	{
		double dMax = dp.textLengthForStyle(sKey[i] + ":", sDimStyle);
		if (dMaxWidth<dMax)
			dMaxWidth = dMax;
		dMax = dp.textLengthForStyle(sValue[i] + "m³", sDimStyle);
		if (dMaxWidth2<dMax)
			dMaxWidth2 = dMax;		
	}
	
	double dTxtH =  dp.textHeightForStyle("O", sDimStyle);
	dpPlan.draw(T("|Kubatur|"),ptRef, _XW,_YW,1,0);
	dpPlan.draw(PLine(ptRef-_YW*.75*dTxtH,ptRef+_XW*(dMaxWidth+dMaxWidth2)-_YW*.75*dTxtH));
	ptRef.transformBy(-_YW * dTxtH*1.5);
	for (int i=0; i<sKey.length(); i++)
	{
		// don't draw totals if only one grhouse group
		//if (sKey.length()<2)
		//	continue;
	
		dpPlan.draw(sKey[i],ptRef, _XW,_YW,1,0);
		dpPlan.draw(sValue[i],ptRef+_XW*(dMaxWidth+dMaxWidth2), _XW,_YW,-1,0);
		ptRef.transformBy(-_YW *dTxtH*1.5);
	}

	
// map export disabled
	Map mapShop;
	mapShop.setMap("parts",mapParts);
	_Map.setMap("TslShop",mapShop);
	String sCompare;
	sCompare = _ThisInst.handle();

						


#End
#BeginThumbnail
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
BH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#__V0``
`


#End
