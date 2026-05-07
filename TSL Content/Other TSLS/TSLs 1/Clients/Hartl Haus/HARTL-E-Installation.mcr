#Version 7
#BeginDescription
erzeugt einzelne Elektroinstallationen
Version 1.1   01.06.2007   th@hsbCAD.de


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// COPYRIGHT
//  ---------
//  Copyright (C) 2007 by
//  hsb SYSTEMS gmbh
//  Germany
//
//  The program may be used and/or copied only with the written
//  permission from hsb SYSTEMS gmbh., or in accordance with
//  the terms and conditions stipulated in the agreement/contract
//  under which the program has been supplied.
//
//  All rights reserved.
//  System requirements : ADT7, <hsbCAD>\custom\hsbHartl.dll, <hsbCAD>\custom\hsbGeoLib.dll, hsbHartl.chm	



// basics and props
	U(1,"mm");
	String sCatRef = "HARTL-E-INSTALLATION";// reference to the stored category
	PropString sPath(2,_kPathHsbCompany  + "\\hsbSymbolRecords.xml",T("|Path of symbol library|"));
	// read symbol def from map and append to property
	Map mapSym;	

	if (_Map.hasMap("mapSym"))
		mapSym = _Map.getMap("mapSym");
	else
	{
		mapSym.readFromXmlFile(sPath);
		_Map.setMap("mapSym", mapSym);
	}
	String sArInstall[0];
	for (int i = 0; i < mapSym.length();i++)
		if (mapSym.hasMap(i))
		{
			Map map = 	mapSym.getMap(i);
			String sCatName = map.getString("Cat");
			sCatName.makeUpper();
			if (sCatName == sCatRef)
				sArInstall.append(mapSym.keyAt(i));
		}
	
	
	PropString sInstall(1, sArInstall, T("|Installation|"));

	PropString sNumber1(3, "", T("|Installation index|") + " 1");
	PropString sNumber2(4, "", T("|Installation index|") + " 2");
	String sAllNumbers[] ={sNumber1,sNumber2};
	PropDouble dScale(0,1,T("|Scale factor|"));	
	PropDouble dTxtH(1,U(40),T("|Text Height|"));	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));

	
// on insert
	if (_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }
	// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);	
		showDialog(T("|_Default|"));
		
		_Pt0 = getPoint();
		
		PrEntity ssE(T("|Select any element to assign the tsl to the corresponding group (optional)|"), Element());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		if (ents.length() > 0) _Element.append((Element)ents[0]);
		mapSym.readFromXmlFile(sPath );	
		
		// get size of symbol			
		double dHalfBound;
		if (mapSym.hasMap(sInstall))
		{
			PlaneProfile ppSym(Plane(_PtW,_ZW));
			PLine pl[0];
			
			Vector3d  vx = _XW, vy = _YW;
			Map map = mapSym.getMap(sInstall);
			String sCatName = map.getString("Cat");
			sCatName.makeUpper();
			if (sCatName == sCatRef)
			{
				// coordsys of symbol at time of definition
				Vector3d vxSym, vySym, vzSym;
				vxSym = map.getVector3d("vx");
				vySym = map.getVector3d("vy");
				vzSym = map.getVector3d("vz");
				Point3d ptOrgSym = map.getPoint3d("ptOrg");		
				//if (map.hasInt("Color"))
				//	nColorSym = map.getInt("Color");
				
				
				// collect planeprofiles
				
				for (int k = 0; k < map.length(); k++)
					if (map.hasPLine("pl"+k))
					{
						PLine plSym = map.getPLine("pl"+k);
						// align to world
						CoordSys cs;
						cs.setToAlignPlaneToWorld(Plane(ptOrgSym,vzSym));
						plSym.transformBy(cs);
						cs.setToAlignCoordSys(_PtW , _XW,_YW,_ZW, _Pt0 , vx * dScale,vy * dScale,_ZW * dScale);
						plSym.transformBy(cs);
						pl.append(plSym);
						//dpPlan.draw(plSym);
						
						
						PlaneProfile pp(plSym);
						Point3d pt[] = plSym.vertexPoints(TRUE);
						// the pline describes a line
						if(pp.area() < U(1) && pt.length() > 0)
						{
							pt = Line(_PtW,vx).orderPoints(pt);
							double dX = 0.5 * abs(vx.dotProduct(pt[0]-pt[pt.length()-1]));
							if (dX <= U(1)) dX = U(1);
							pt = Line(_PtW,vy).orderPoints(pt);
							double dY = 0.5 * abs(vy.dotProduct(pt[0]-pt[pt.length()-1]));
							if (dY <= U(1)) dY = U(1);
							Point3d ptMidLs = (pt[0]+pt[pt.length()-1])/2;
							LineSeg lsStraight(ptMidLs - vx * dX - vy * dY,ptMidLs + vx * dX + vy * dY);							
							PLine pl(_ZW);
							pl.createRectangle(lsStraight,vx,vy);
							pp=PlaneProfile(pl);
						}
						if (ppSym.area() < U(1))
							ppSym = pp;
						else
							ppSym.unionWith(pp);
					}	
				LineSeg ls = ppSym.extentInDir(_XW);
				dHalfBound = abs(_XW.dotProduct(ls.ptStart()-ls.ptEnd()));	
				}	
			}// end if cat
		
		
		_PtG.append(_Pt0 - (_XW - _YW)* 0.5 *dHalfBound );
		_PtG.append(_Pt0 - (_XW + _YW)* 0.5 *dHalfBound );

		return;
	}
//end on insert________________________________________________________________________________

// on creation
	if (_bOnDbCreated)
		_Map.setMap("mapSym",mapSym);	

// assignment
	if (_Element.length() > 0)
		assignToElementGroup(_Element[0], TRUE, 0, 'C'); 

// setReadOnly if link is added by other installation
	if (_Map.getInt("LockNumber1"))
	{
		sNumber1.setReadOnly(TRUE);
		sNumber1.setDescription(T("|This property is locked as the number is controled by another device|"));
	}
	else
		sNumber1.setDescription(T("|This number indicates the name of the device and may be transferred to other devices by the context menu|"));
	if (_Map.getInt("LockNumber2"))
	{
		sNumber2.setReadOnly(TRUE);
		sNumber2.setDescription(T("|This property is locked as the number is controled by another device|"));
	}
	else
		sNumber2.setDescription(T("|This number indicates the name of the device and may be transferred to other devices by the context menu|"));

// declare vectors
	Vector3d vx, vy;
	vx = _XW;
	vy = _YW;
	if (_Map.hasVector3d("vx") && _Map.hasVector3d("vy"))
	{
		 vx = _Map.getVector3d("vx");
		 vy = _Map.getVector3d("vy");	
	}
	
// reset origin
	if (_Map.hasPoint3d("Pt0"))
		_Pt0 = _Map.getPoint3d("Pt0");	
	
// Display 
	Display dp(nColor), dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);	
	double dXTxt = dTxtH / dpPlan.textLengthForStyle("W", sDimStyle);
	double dYTxt = dTxtH / dpPlan.textHeightForStyle("W", sDimStyle);	
	dpPlan.textHeight(dTxtH);
	//dpPlan.addHideDirection(vx.crossProduct(vy));	
	//dpPlan.elemZone(el, 0, 'J');

	//dpPlan.draw(scriptName(),_Pt0, vx, vy, 0,0);	


// add triggers
	String sTrigger[] = {T("|Link installation|") + " 1",T("|Link installation|") + " 2", T("|Release link|") + "_1", T("|Release link|") + "_2", T("|Show/Hide dependency|"), "___________________", T("|Reload Symbols|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);		
		
// trigger0: Link installation 1 || 2
	if (_bOnRecalc && (_kExecuteKey==sTrigger[0] || _kExecuteKey==sTrigger[1])) 
	{
		int n = sTrigger.find(_kExecuteKey);
		if (_Map.getInt("LockNumber"+(n+1)))
		{
			reportNotice("\n*****************************************************************************\n" + 
			scriptName() + "\n" + T("|This function is locked as the number is controled by another device|") + "\n" + 
			"*****************************************************************************");	
		}
		else
		{
			Map mapNumber = _Map.getMap("LinkNumber"+(n+1));

			PrEntity ssE(T("|Select the installation to be linked|"), TslInst());
			Entity ents[0];
			if (ssE.go())
				ents = ssE.set();
				
			for (int i = 0; i < ents.length(); i++)
			{
				// find next free index
				int nFree = 0;
				String sBaseKey = "tslLink_";
				for(int m = 0; m < mapNumber.length(); m++)
				{
					int nNotFree = mapNumber.keyAt(m).token(1,"_").atoi();
					if (m == nNotFree)
						nFree++;
					else
						break;
				}
				
				TslInst tslTmp = (TslInst)ents[i];
				if (tslTmp.scriptName() == scriptName())
				{
					// check the linked tsl
					Map mapLinkedTsl = tslTmp.map();
					if (mapLinkedTsl.getInt("LockNumber" + (n+1)) &&
						tslTmp.propString(n+3) != sAllNumbers[n])
					{
						reportNotice("\n*****************************************************************************\n" + 
						scriptName() + "\n" + T("|Different link already attached. Remove other link first|") + "\n" + 
						"*****************************************************************************");	
					}						
					else
					{
						// control the linked tsl
						tslTmp.setPropString(n+3, sAllNumbers[n]);
						mapLinkedTsl.setInt("LockNumber" + (n+1), TRUE);
						tslTmp.setMap(mapLinkedTsl);
				
						// store ref to linked tsl in global map
						mapNumber.setEntity(sBaseKey + nFree, tslTmp);
						if (_bOnDebug)reportNotice("\n    " + sBaseKey + nFree + " stored");
					}
				}
			}
			if (_bOnDebug)reportNotice("\nstored in LinkNumber"+(n+1));
			_Map.setMap("LinkNumber"+(n+1),mapNumber);
		}//endif
	}	// end trigger: Link installation 1	|| 2

// trigger2 || 3: release link 1 || 2
	if (_bOnRecalc && (_kExecuteKey==sTrigger[2] || _kExecuteKey==sTrigger[3])) 
	{
		int n = sTrigger.find(_kExecuteKey);

		Map mapNumber = _Map.getMap("LinkNumber"+(n-1));
		if (_bOnDebug)reportNotice("\nTrigger " + n + ": mapname = LinkNumber"+(n-1));

		PrEntity ssE(T("|Select the installation to be released|"), TslInst());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		for (int i = 0; i < mapNumber.length(); i++)	
		{
			Entity entMap = mapNumber.getEntity(i);
			if (mapNumber.hasEntity(i))
			{
				if (_bOnDebug)reportNotice("\ni: " + i + " ent / map has entity " + entMap.handle() + "/" + mapNumber.getEntity(i));
				if (ents.find(mapNumber.getEntity(i))>-1)
				{
					TslInst tslTmp = (TslInst)entMap;
					// control the linked tsl
					tslTmp.setPropString(n+1, "");
					Map mapLinkedTsl = tslTmp.map();
					mapLinkedTsl.setInt("LockNumber" + (n-1), TRUE);
					tslTmp.setMap(mapLinkedTsl);
					mapNumber.removeAt(i,FALSE);
				}
			}					
		}	
		_Map.setMap("LinkNumber"+(n-1),mapNumber);	
	}

// trigger4: show dependencies
	if (_bOnRecalc && _kExecuteKey==sTrigger[4]) 
	{
		if (_Map.getInt("showDepends")==0)
			_Map.setInt("showDepends",1);	
		else
			_Map.setInt("showDepends",0);	
	}

// trigger6: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[6]) 
	{
		Map mapAllInstall;
		if (_Map.hasMap("AllInstall"))
			mapAllInstall = _Map.getMap("AllInstall");
		int nShowDepends = _Map.getInt("showDepends");
		_Map.readFromXmlFile(sPath);
		_Map.setInt("showDepends",nShowDepends);
		_Map.setMap("AllInstall",mapAllInstall);
	}


// read symbol	
	int nErr, nColorSym = nColor;
	PlaneProfile ppSym(Plane(_PtW,_ZW));
	PLine pl[0];
	
	if (_Map.hasMap("mapSym"))
		mapSym = _Map.getMap("mapSym");
	else
	{
		mapSym.readFromXmlFile(sPath );	
		_Map.setMap("mapSym", mapSym);
	}
	
	if (mapSym.hasMap(sInstall))
	{
		Map map = mapSym.getMap(sInstall);
		String sCatName = map.getString("Cat");
		sCatName.makeUpper();
		if (sCatName == sCatRef)
		{
			// coordsys of symbol at time of definition
			Vector3d vxSym, vySym, vzSym;
			vxSym = map.getVector3d("vx");
			vySym = map.getVector3d("vy");
			vzSym = map.getVector3d("vz");
			Point3d ptOrgSym = map.getPoint3d("ptOrg");		
			if (map.hasInt("Color"))
				nColorSym = map.getInt("Color");
			
			
			// collect planeprofiles
			
			for (int k = 0; k < map.length(); k++)
				if (map.hasPLine("pl"+k))
				{
					PLine plSym = map.getPLine("pl"+k);
					// align to world
					CoordSys cs;
					cs.setToAlignPlaneToWorld(Plane(ptOrgSym,vzSym));
					plSym.transformBy(cs);
					cs.setToAlignCoordSys(_PtW , _XW,_YW,_ZW, _Pt0 , vx * dScale,vy * dScale,_ZW * dScale);
					plSym.transformBy(cs);
					pl.append(plSym);
					//dpPlan.draw(plSym);
					
					
					PlaneProfile pp(plSym);
					Point3d pt[] = plSym.vertexPoints(TRUE);
					// the pline describes a line
					if(pp.area() < U(1) && pt.length() > 0)
					{
						pt = Line(_PtW,vx).orderPoints(pt);
						double dX = 0.5 * abs(vx.dotProduct(pt[0]-pt[pt.length()-1]));
						if (dX <= U(1)) dX = U(1);
						pt = Line(_PtW,vy).orderPoints(pt);
						double dY = 0.5 * abs(vy.dotProduct(pt[0]-pt[pt.length()-1]));
						if (dY <= U(1)) dY = U(1);
						Point3d ptMidLs = (pt[0]+pt[pt.length()-1])/2;
						LineSeg lsStraight(ptMidLs - vx * dX - vy * dY,ptMidLs + vx * dX + vy * dY);							
						PLine pl(_ZW);
						pl.createRectangle(lsStraight,vx,vy);
						pp=PlaneProfile(pl);
					}
					if (ppSym.area() < U(1))
						ppSym = pp;
					else
						ppSym.unionWith(pp);
				}		
		}// end if cat
		else
			nErr = 2;
	}// end if mapSym
	else
		nErr = 1;
	
// errors
	if (nErr == 1) // installation not found in map
		{
			dpPlan.color(1);
			dpPlan.textHeight(U(10));
			dpPlan.draw(T("|Error:|") + " " + sInstall + T("|not found|"),_Pt0,vx,vy,0,0);	
			return;
		}		
	else if (nErr == 2) // no category found
		{
			dpPlan.color(1);
			dpPlan.textHeight(U(10));
			dpPlan.draw(T("|Error:|") + " " + T("|Category|") + " " + sCatRef + " " + T("|not found|"),_Pt0,vx,vy,0,0);	
			return;
		}		



	
		
// draw symbol
	dpPlan.color(nColorSym);
	for (int i = 0; i < pl.length(); i++)	
		dpPlan.draw(pl[i]);

// get size of symbol and store as pline in map
	double dBoundX, dBoundY;
	LineSeg ls = ppSym.extentInDir(vx);
	dBoundX = abs(vx.dotProduct(ls.ptStart() - ls.ptEnd()));
	dBoundY = abs(vy.dotProduct(ls.ptStart() - ls.ptEnd()));
	PLine plBox(_ZW);
	plBox.createRectangle(LineSeg(_Pt0 - 0.5 *(vx * dBoundX  - vy * dBoundY ),
										_Pt0 + 0.5 *(vx * dBoundX  - vy * dBoundY)),vx,vy );
	plBox.vis(5);
	_Map.setPLine("Box", plBox);


// refresh link numbers and show depends
	dpPlan.color(nColor);
	for (int x = 0; x < _PtG.length(); x++)
	{
		// get size of number and store as boxed pline in map
		if (sAllNumbers[x] != "")
		{
			PLine plBox(_ZW);
			double dX = dpPlan.textLengthForStyle(sAllNumbers[x], sDimStyle) * dXTxt ;
			double dY = dpPlan.textHeightForStyle(sAllNumbers[x], sDimStyle) * dYTxt ;
			Point3d pt = _PtG[x] - vx * 0.5 * dX;
			dpPlan.draw(sAllNumbers[x], pt, vx, vy, 0,0);	
			plBox.createRectangle(LineSeg(pt - 0.55 * vx * dX  - 0.55 *vy * dY,
											pt + 0.55 * vx * dX  + 0.55 * vy * dY),vx,vy );			
			plBox.vis(66);
			_Map.setPLine("Box"+(x+1), plBox);
		}
		
		
		if (_Map.hasMap("LinkNumber" + (x+1)))
		{
			Map mapNumber = _Map.getMap("LinkNumber" + (x+1));
			for (int i = 0; i < mapNumber.length(); i++)
			{
				if (mapNumber.hasEntity(i))
				{
					Entity ent = mapNumber.getEntity(i);
					TslInst tslTmp = (TslInst)ent;
					if (!tslTmp.bIsValid()) continue;
					if (tslTmp.scriptName() == scriptName())
					{
						// set dependency
						_Entity.append(tslTmp);
						setDependencyOnEntity(_Entity[_Entity.length()-1]);

						// on opm change
						if (_kNameLastChangedProp == T("|Installation index|") + " " + (x+1))
							tslTmp.setPropString(x+3, sAllNumbers[x]);
						if (_Map.getInt("showDepends") == TRUE)
						{
							
							Point3d ptStart = _PtG[x];							
							Point3d ptEnd = tslTmp.gripPoint(x);
							Point3d ptMidDepends = (_PtG[x] + tslTmp.ptOrg() )/2;
							
							// snap to closest point of bounding text box
							if (tslTmp.map().hasPLine("Box"+(x+1)))
							{
								ptEnd.transformBy(vx * vx.dotProduct(ptMidDepends - ptEnd ));
								ptEnd=tslTmp.map().getPLine("Box"+(x+1)).closestPointTo(ptEnd);
							}
							if (_Map.hasPLine("Box"+(x+1)))
							{
								ptStart.transformBy(vx * vx.dotProduct(ptMidDepends - ptStart ));
								ptStart = _Map.getPLine("Box"+(x+1)).closestPointTo(ptStart);
							}
							
							// draw dependency pline
							PLine plDepends();
							plDepends.addVertex(ptStart );
							Point3d pt = ptStart  + vx * vx.dotProduct(ptMidDepends - ptStart );
							plDepends.addVertex(pt);
							dp.draw(plDepends);
							plDepends = PLine();
							plDepends.addVertex(pt);
							pt.setZ(ptEnd.Z());
							plDepends.addVertex(pt);
							dp.draw(plDepends);
							plDepends = PLine();	
							plDepends.addVertex(pt);
							plDepends.addVertex(ptEnd + vx * vx.dotProduct(ptMidDepends - ptEnd ));
							plDepends.addVertex(ptEnd );
							dp.draw(plDepends);
						}							
					}//is identic tsl
				}// is tsl
			}// next i
		}//end hasMap("LinkNumber"
	}// next x

//_Map.writeToXmlFile("c:\\temp\\aarw.xml");



			


#End
#BeginThumbnail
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
9IR^1%FJY458B8_A@?3I5+ITLRXJUO4__V0``
`


#End
