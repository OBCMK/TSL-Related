#Version 8
#BeginDescription
Version 1.13   21.01.2010   th@hsbCAD.de  
- Übersetzung korrigiert
Version 1.12   13.11.2009   th@hsbCAD.de   
- Abhängigkeiten werden im Debug Mode angezeigt
Version 1.11   13.03.2008   th@hsbCAD.de   
- neue Option 'Ansichtsrichtung' ermöglicht erweiterte Detail-Darstellung
Version 1.10   14.02.2008   th@hsbCAD.de
   - bugFix Update Details
Version 1.9   01.02.2008   th@hsbCAD.de
Version 1.7   31.01.2008   th@hsbCAD.de
Version 1.6   25.01.2008   th@hsbCAD.de
Version 1.5   25.01.2008   th@hsbCAD.de
Version 1.4   25.01.2008   th@hsbCAD.de
Version 1.3   10.01.2008   th@hsbCAD.de








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 13
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nDebug = false;
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropString sDetailName(1, "", T("|Detailname|"));	
	String sArView[] = { "XZ", "YZ"};
	PropString sView(3,sArView,T("|Detail View|"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));		
	PropString sPassword(2,"",T("|Administrator Password|"));	

	String sPw = "hsb";
	int nAdmin;
	PropDouble dVisThick(0,U(220), T("|Visible Thickness Beams|"));

// check password for admin mode
	if (sPw == sPassword)
		nAdmin=TRUE;		
	
// sheeting zones
	int nShZones[] = {1,2,3,4,5};
	
// query catalogs
	String sPath= _kPathHsbWallDetail+ "\\\\LUX-DetailCatalog.xml";		
	String sProjectPath = dwgFullName().left(dwgFullName().length() - dwgName().length()-5)+ "\LUX-ProjectDetailCatalog.xml";
	
	Map mapProj, mapComp;
	mapProj.readFromXmlFile(sProjectPath);	
	mapComp.readFromXmlFile(sPath);	
		
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }

		showDialog();	

		if (sPw == sPassword)
				nAdmin=TRUE;
				
		Map map2Add;
		if(nAdmin)
			map2Add = mapComp;	
		else
			map2Add = mapProj;
			
		// append map entries to global map, if entry is already in map ignore
		for (int i=0; i < map2Add.length();i++)
		{
			// if the entry at this index is of type (map,dbl...)  and the global map does not have this
			if (map2Add.hasMap(i) && !_Map.hasMap(map2Add.keyAt(i)))
				_Map.setMap(map2Add.keyAt(i),map2Add.getMap(i));		
			if (map2Add.hasInt(i) && !_Map.hasInt(map2Add.keyAt(i)))
				_Map.setInt(map2Add.keyAt(i),map2Add.getInt(i));	
			if (map2Add.hasDouble(i) && !_Map.hasDouble(map2Add.keyAt(i)))
				_Map.setDouble(map2Add.keyAt(i),map2Add.getDouble(i));	
			if (map2Add.hasString(i) && !_Map.hasString(map2Add.keyAt(i)))
				_Map.setString(map2Add.keyAt(i),map2Add.getString(i));									
			if (map2Add.hasEntity(i) && !_Map.hasEntity(map2Add.keyAt(i)))
				_Map.setEntity(map2Add.keyAt(i),map2Add.getEntity(i));	
		}


		// check password for admin mode
		if (sPw == sPassword)
			nAdmin=TRUE;
if(nDebug) reportNotice("\nadmin: " + nAdmin);		
		// modify detailname if project detail
		String sTest = sDetailName;
		sTest.makeUpper();
		if (!nAdmin && sTest.left(6) != "PROJ: ")
			sDetailName.set("Proj: " + sDetailName);
			
		int bUseMapValues = FALSE;
		// check if entry exists
		if (_Map.hasMap(sDetailName))	
		{
if(nDebug) reportNotice("\nhas detailname");			
			String sNoYes = getString(T("|The entry exists already. Overwrite?|") + " " + "<" + T("|Yes|") + ">, " + T("|No|")).makeUpper();
			String sChar[0];
			String sMyChar = T("|No|");	sMyChar = sMyChar.left(1).makeUpper();
			sChar.append(sMyChar);
			sMyChar = T("|Yes|");	sMyChar = sMyChar.left(1).makeUpper();
			sChar.append(sMyChar);
			
			if (sChar.find(sNoYes) == 0)
			{
				eraseInstance();
				return;	
			}
//			bUseMapValues = TRUE;
		}
		
		_Pt0 = getPoint();
		PrEntity  ssE("\n" + T("|Select an element|"),Element());
		if (ssE.go() && _Element.length() < 1)
			_Element.append(ssE.elementSet());
		
		Vector3d vx,vy,vz;
		vx = _XW;
		vy = _ZW;
		vz = -_YW;
		
		Map mapDetail,mapZone;
		
		// write map values
		if (!bUseMapValues)
		{	
if(nDebug) reportNotice("\ndon't use map values");				
			// store zone 0
			double dBmHeight = dVisThick;
			if (_Element.length() > 0)
				dBmHeight = abs(_Element[0].dBeamWidth());
			double dVal = dBmHeight;		
			int nZn = 0;	
			Point3d ptRef = _Pt0;
			mapZone.setDouble("Thickness", dVal);
			mapZone.setDouble("dX", 0);
			mapZone.setInt("Color", 32);
			_PtG.append(ptRef);
			mapZone.setInt("Grip", _PtG.length()-1);
			mapDetail.setMap("Zone"+nZn,mapZone);	
			// store sheet values	
			int nSide = 1;
			double dSumD = 0;
			for (int j = 0 ; j < 2; j++)//inside/outside
			{
				for (int i = 0 ; i < nShZones.length(); i++)
				{
					Map mapZone;
					nZn = nSide * nShZones[i];
					dVal = U(10);
					int nColor = abs(nZn);
					double dZnOffset = dSumD;
					
					if (_Element.length() > 0)
					{
						dVal = _Element[0].zone(nZn).dH();
						nColor = _Element[0].zone(nZn).color();
						dZnOffset = abs(_Element[0].vecZ().dotProduct(_Element[0].zone(nZn).ptOrg() - _Element[0].ptOrg()));
					}
					mapZone.setDouble("Thickness", dVal);
					mapZone.setDouble("dX", 0);
					mapZone.setInt("Color", nColor);
					if (dVal > 0)
					{
						Point3d ptZn = _Pt0 + vz*nSide*dSumD + vx*mapZone.getDouble("dX");
						_PtG.append(ptZn);
						mapZone.setInt("Grip", _PtG.length()-1);
					}
					mapDetail.setMap("Zone"+nZn,mapZone);
					
					dSumD += dVal;
				}
				mapDetail.setDouble("Outline"+nSide, dSumD);
				nSide = -1;
				dSumD  = dBmHeight;
			}
			mapDetail.setString("View", sView);
			
		}// end write map values
		
		// use map values
		else
		{
if(nDebug) reportNotice("\nuse map values");			
			mapDetail = _Map.getMap(sDetailName);
			
			// zone 0
			int nZn = 0;
			mapZone = mapDetail.getMap("Zone"+nZn);
			if (mapZone.hasInt("Grip"))
				_PtG.append(_Pt0 - vz*0.5*mapZone.getDouble("Thickness"));

			int nSide = 1;
			double dSumD;
			for (int j = 0 ; j < 2; j++)//inside/outside
			{	
				for (int i = 0 ; i < nShZones.length(); i++)
				{
					nZn = nSide * nShZones[i];
					mapZone = mapDetail.getMap("Zone"+nZn);
					
					if (mapZone.hasInt("Grip"))
					{
						Point3d pt;
						pt = _Pt0 + vz*(nSide*dSumD + 0.5*mapZone.getDouble("Thickness")) + vx*mapZone.getDouble("dX");
						_PtG.append(pt);
					}
					dSumD += 	mapZone.getDouble("Thickness");
				}
				dSumD = mapDetail.getMap("Zone0").getDouble("Thickness");
				nSide = -1;
			}	
		}
		_Map.setMap(sDetailName,mapDetail);
		
		// store current detailname in map
		_Map.setString("lastUsedDetail", sDetailName);
		
		// Start write map to xml___________________________________________xml start
		if (nAdmin)
		{
if(nDebug) reportNotice("\nwriting in admin mode");			
			_Map.setString("UsedPath", sPath);
			// remove all project submaps
			for (int i = 0; i < _Map.length();i++)
				if (_Map.hasMap(i) && _Map.keyAt(i).left(6) == "Proj: ")
					_Map.removeAt(i,false);	
			_Map.writeToXmlFile(sPath);
		}	
		else
		{
if(nDebug) reportNotice("\nwriting project mode");			
			_Map.setString("UsedPath", sProjectPath);
			// remove all non project submaps
			for (int i = 0; i < _Map.length();i++)
				if (_Map.hasMap(i) && _Map.keyAt(i).left(6) != "Proj: ")
					_Map.removeAt(i,false);				
			_Map.writeToXmlFile(sProjectPath);	
		}
		// END write map to xml___________________________________________xml end
		return;
	}	
//end on insert________________________________________________________________________________


// add triggers
	String sTrigger[] = {T("Update")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// display length: DO NOT MODIFY unless you want to update all stored details
	double dDisplayLength = U(600);
	double dDisplayBeamWidth = U(60);
	
// check password for admin mode
	if (sPw == sPassword)
		nAdmin=TRUE;
				
	Map map2Add;
	if(nAdmin)
		map2Add = mapComp;	
	else
		map2Add = mapProj;
		
	// append map entries to global map, if entry is already in map ignore
	for (int i=0; i < map2Add.length();i++)
	{
		// if the entry at this index is of type (map,dbl...)  and the global map does not have this
		if (map2Add.hasMap(i) && !_Map.hasMap(map2Add.keyAt(i)))
			_Map.setMap(map2Add.keyAt(i),map2Add.getMap(i));		
		if (map2Add.hasInt(i) && !_Map.hasInt(map2Add.keyAt(i)))
			_Map.setInt(map2Add.keyAt(i),map2Add.getInt(i));	
		if (map2Add.hasDouble(i) && !_Map.hasDouble(map2Add.keyAt(i)))
			_Map.setDouble(map2Add.keyAt(i),map2Add.getDouble(i));	
		if (map2Add.hasString(i) && !_Map.hasString(map2Add.keyAt(i)))
			_Map.setString(map2Add.keyAt(i),map2Add.getString(i));									
		if (map2Add.hasEntity(i) && !_Map.hasEntity(map2Add.keyAt(i)))
			_Map.setEntity(map2Add.keyAt(i),map2Add.getEntity(i));	
	}





	
// modify detailname if project detail
	if (_kNameLastChangedProp == T("|Administrator Password|"))
	{
		String sTest = sDetailName;
		sTest.makeUpper();
		int bCopyMap;
		if (!nAdmin && sTest.left(6) != "PROJ: ")
		{
			sDetailName.set("Proj: " + sDetailName);
			bCopyMap = TRUE;	
		}
		if (nAdmin && sTest.left(6) == "PROJ: ")
		{
			sDetailName.set(sDetailName.right(sDetailName.length()-6));	
			bCopyMap = TRUE;				
		}		
		
	// copy the existing map if admin mode changes	
		if (bCopyMap)
		// see commented code below
		{
			Map copyDetail = _Map.getMap(_Map.getString("lastUsedDetail")	);
			_Map.setMap(sDetailName, copyDetail);
			_Map.setString("lastUsedDetail", sDetailName);	
			
			// Start write map to xml___________________________________________xml start
			if (nAdmin)
			{
				_Map.setString("UsedPath", sPath);
				// remove all project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) == "Proj: ")
						_Map.removeAt(i,false);	
				_Map.writeToXmlFile(sPath);
			}	
			else
			{
				_Map.setString("UsedPath", sProjectPath);
				// remove all non project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) != "Proj: ")
						_Map.removeAt(i,false);				
				_Map.writeToXmlFile(sProjectPath);	
			}
			// Start write map to xml___________________________________________xml end
		}		
	}
	
	
// copy map to new detailname
	if (_kNameLastChangedProp == T("|Detailname|"))
	{
		//NOTE prompt class not available on property change, remove comments if implemented
		/*
		// check if detail exisats
		int bWrite =TRUE;

		if (_Map.hasMap(_Map.getString("lastUsedDetail")))	
		{
			String sNoYes = getString(T("|The entry exists already. Overwrite?|") + " " + "<" + T("|Yes|") + ">, " + T("|No|"));
			sNoYes.makeUpper();
			String sChar[0];
			String sMyChar = T("|No|");	sMyChar = sMyChar.left(1).makeUpper();
			sChar.append(sMyChar);
			sMyChar = T("|Yes|");	sMyChar = sMyChar.left(1).makeUpper();
			sChar.append(sMyChar);
			
			// no, reset detail name
			if (sChar.find(sNoYes) == 0)
			{
				sDetailName.set(_Map.getString("lastUsedDetail"));	
				bWrite = FALSE;		
			}
		}
		// copy and write the map
		if (bWrite)
		{*/		
			Map copyDetail = _Map.getMap(_Map.getString("lastUsedDetail")	);
			_Map.setMap(sDetailName, copyDetail);
			_Map.setString("lastUsedDetail", sDetailName);	
			// Start write map to xml___________________________________________xml start
			if (nAdmin)
			{
				_Map.setString("UsedPath", sPath);
				// remove all project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) == "Proj: ")
						_Map.removeAt(i,false);	
				_Map.writeToXmlFile(sPath);
			}	
			else
			{
				_Map.setString("UsedPath", sProjectPath);
				// remove all non project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) != "Proj: ")
						_Map.removeAt(i,false);				
				_Map.writeToXmlFile(sProjectPath);	
			}
			// END write map to xml___________________________________________xml end	
		//}
	}	
	
// Maps	
	Map mapDetail,mapZone;
	mapDetail = _Map.getMap(sDetailName);
	mapDetail.setEntity("ent",_ThisInst);
	mapDetail.setString("handle",_ThisInst.handle());// store the handle as string as the entity will not be available in another dwg
	// set the view direction of the detail
	mapDetail.setString("View",sView);
	_Map.setMap(sDetailName,mapDetail);
	
	
// the view
	int nView = sArView.find(sView);
		
// standards
	Vector3d  vx, vy, vz;
	vx = _XW;
	vy = -_ZW;
	vz = _YW;
	
// display
	Display dp(0);
	dp.dimStyle(sDimStyle);	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0);
	double dTxtH = dp.textHeightForStyle("O", sDimStyle);	
	PLine plZone(vy);
		
// draw zone 0
	int nZn = 0;
	mapZone = mapDetail.getMap("Zone"+nZn);
	// update thickness in map
	if(_kNameLastChangedProp == T("|Visible Thickness Beams|"))
	{
		mapZone.setDouble("Thickness",dVisThick);	
		mapDetail.setMap("Zone"+nZn,mapZone);
		_Map.setMap(sDetailName,mapDetail);
	}

	double dH = mapZone.getDouble("Thickness");
	Point3d ptZn = _Pt0;
	
	// relocate grip
	if (mapZone.hasInt("Grip"))
	{
		int nGrip = mapZone.getInt("Grip");
		double dZ = vz.dotProduct(_PtG[nGrip]-ptZn)+ 0.5*dH;
		double dDisplayWidthLength = dDisplayLength;
		// draw the beam as section
		if (nView)	dDisplayWidthLength = dDisplayBeamWidth;
		_PtG[nGrip] = _PtG[nGrip]- vz * dZ;	
		plZone.addVertex(_PtG[nGrip] -vx*dDisplayWidthLength + vz*0.5*dH);
		plZone.addVertex(_PtG[nGrip]+ vz*0.5*dH);	
		plZone.addVertex(_PtG[nGrip]- vz*0.5*dH);
		plZone.addVertex(_PtG[nGrip]- vx*dDisplayWidthLength - vz*0.5*dH);
		if (nView)
		{
			plZone.addVertex(_PtG[nGrip]+ vz*0.5*dH);
			plZone.addVertex(_PtG[nGrip]- vz*0.5*dH);
			plZone.addVertex(_PtG[nGrip] -vx*dDisplayWidthLength + vz*0.5*dH);
			plZone.addVertex(_PtG[nGrip]- vx*dDisplayWidthLength - vz*0.5*dH);
		}
		plZone.vis(2);
		dp.color( mapZone.getInt("Color"));
		dp.draw(plZone);	
			
		// update map
		if (_kNameLastChangedProp == ("_PtG" + nGrip))
		{
			double dX = vx.dotProduct(_PtG[nGrip]-_Pt0);
			mapZone.setDouble("dX",dX);
			mapDetail.setMap("Zone"+nZn, mapZone);
			_Map.setMap(sDetailName,mapDetail);
			// Start write map to xml___________________________________________xml start
			if (nAdmin)
			{
				_Map.setString("UsedPath", sPath);
				// remove all project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) == "Proj: ")
						_Map.removeAt(i,false);	
//				_Map.writeToXmlFile(sPath);
			}	
			else
			{
				_Map.setString("UsedPath", sProjectPath);
				// remove all non project submaps
				for (int i = 0; i < _Map.length();i++)
					if (_Map.hasMap(i) && _Map.keyAt(i).left(6) != "Proj: ")
						_Map.removeAt(i,false);				
//				_Map.writeToXmlFile(sProjectPath);	
			}
			// END write map to xml___________________________________________xml end					
		}			
	}


	
	
// draw sheeting zones
	int nSide = 1;
	double dSumD;
	for (int j = 0 ; j < 2; j++)//inside/outside
	{
		for (int i = 0 ; i < nShZones.length(); i++)	
		{
			nZn = nShZones[i] * nSide;
			mapZone = mapDetail.getMap("Zone"+nZn);
			dH = mapZone.getDouble("Thickness");
			if (dH <= 0) dH=U(10);
			ptZn = _Pt0 + vz*nSide*dSumD + vx*mapZone.getDouble("dX");
			dSumD += dH;
			ptZn.vis(i);	
			//dp.textHeight(U(10));dp.draw(nZn,ptZn,vx,vy,abs(nZn * 3) + 2,0,_kDevice);
			
			// relocate grip
			if (mapZone.hasInt("Grip"))
			{
				int nGrip = mapZone.getInt("Grip");
				if (nGrip>=_PtG.length())
					continue;
				
				double dZ = vz.dotProduct(_PtG[nGrip]-ptZn)- nSide *0.5*dH;
				_PtG[nGrip] = _PtG[nGrip]- vz *  dZ;
				LineSeg ls(_PtG[nGrip] - vz * nSide *0.5*dH, _PtG[nGrip] - vx*2/3*dDisplayLength+ vz * nSide *0.5*dH);
				plZone.createRectangle(ls, vx, nSide * vz);//
				dp.color( mapZone.getInt("Color"));
				dp.draw(PlaneProfile(plZone),_kDrawFilled);	
				
				
				// update map
				if (_kNameLastChangedProp == ("_PtG" + nGrip))
				{
					double dX = vx.dotProduct(_PtG[nGrip]-_Pt0);
					mapZone.setDouble("dX",dX);
					mapZone.setDouble("Thickness",dH);
					mapDetail.setMap("Zone"+nZn, mapZone);
					_Map.setMap(sDetailName,mapDetail);
				// Start write map to xml___________________________________________xml start
					if (nAdmin)
					{
						_Map.setString("UsedPath", sPath);
						// remove all project submaps
						for (int i = 0; i < _Map.length();i++)
							if (_Map.hasMap(i) && _Map.keyAt(i).left(6) == "Proj: ")
								_Map.removeAt(i,false);	
//						_Map.writeToXmlFile(sPath);
					}	
					else
					{
						_Map.setString("UsedPath", sProjectPath);
						// remove all non project submaps
						for (int i = 0; i < _Map.length();i++)
							if (_Map.hasMap(i) && _Map.keyAt(i).left(6) != "Proj: ")
								_Map.removeAt(i,false);				
//						_Map.writeToXmlFile(sProjectPath);	
					}
				// end write map to xml___________________________________________xml end
				}
			}		
		}// next i
		dSumD = mapDetail.getMap("Zone0").getDouble("Thickness");
		nSide = -1;
	}// next j	
	
// draw contour
	PLine plContour(vy);
	plContour.addVertex(_Pt0 + vz*mapDetail.getDouble("Outline1") - vx*dDisplayLength);
	plContour.addVertex(_Pt0 + vz*mapDetail.getDouble("Outline1"));
	plContour.addVertex(_Pt0 - vz*mapDetail.getDouble("Outline-1"));
	plContour.addVertex(_Pt0 - vz*mapDetail.getDouble("Outline-1") - vx*dDisplayLength);
	dp.color(4);
	dp.draw(plContour);

	PLine plArrow(vy);	
	dp.color(251);
	plArrow.addVertex(_Pt0 - vz*mapDetail.getDouble("Outline-1") - vx*0.5*dDisplayLength);	
	plArrow.addVertex(_Pt0 - vz*mapDetail.getDouble("Outline-1") - vx*0.6*dDisplayLength - vz*dDisplayLength*0.1);	
	plArrow.addVertex(_Pt0 - vz*mapDetail.getDouble("Outline-1") - vx*0.4*dDisplayLength - vz*dDisplayLength*0.1);	
	plArrow.close();
	dp.draw(PlaneProfile(plArrow),_kDrawFilled);	
	
	dp.draw(sDetailName, _Pt0 - vz*mapDetail.getDouble("Outline-1") - vx*0.5*dDisplayLength - vz*dDisplayLength*0.15, vx,vz,0,-1);



		// write map values



// trigger0: update
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		

		
	 	reportMessage("\n" + T("|Updating|" + " " + scriptName() + " "  + sDetailName + "..."));
		Map mapDetail = _Map.getMap(sDetailName);
		int nSide = 1;
		for (int j = 0 ; j < 2; j++)//inside/outside
		{
			//reportNotice("\nside " + nSide);	
			for (int i = 0 ; i < nShZones.length(); i++)	
			{
				int nZn = (nShZones[i]*nSide);
				//reportNotice("\nzone " + (nShZones[i]*nSide));
				Map mapZone = mapDetail.getMap("Zone"+nZn);
				//if (mapZone.getDouble("Thickness")<=0)mapZone.setDouble("Thickness",U(10));
				// query all submaps and verify if entities do exist
				for (int m = 0 ; m < mapZone.length(); m++)
				{
					Map mapDetailEntity = mapZone.getMap(m);
					if (mapDetailEntity.hasEntity("ent"))
					{
						Entity ent = mapDetailEntity.getEntity("ent");
						if (!ent.bIsValid())
						{
							reportMessage("\n...Zone " + nZn + ": " + mapDetailEntity + " " + T("|removed|"));
							mapZone.removeAt(m,false);	
							mapDetail.setMap("Zone"+nZn, mapZone);
						}
						else
							reportMessage("\n...Zone " + nZn + ": "  + mapDetailEntity.getString("scriptName") + " " + T("|validated|"));
						
					}
				}
		
			}
			
			nSide = -1;
			nShZones.append(0);
		}
		// remove all main details which are linked to the same instance
		for (int m = 0 ; m < _Map.length(); m++)
		{
			if (_Map.hasMap(m))
			{
				Map map = _Map.getMap(m);
				Entity ent = map.getEntity("ent");
				if ((_Map.keyAt(m) != sDetailName && ent == _ThisInst) || !ent.bIsValid())
				{
					reportMessage("\n...Detail " + _Map.keyAt(m)  + " " + T("|removed|"));					
					_Map.removeAt(m,true);

				}
			}
		}
		


		// read map from file
		String sMyPath = sPath;
		if (!nAdmin) sMyPath = sProjectPath;
		_Map.readFromXmlFile(sMyPath);

		// set the detail
		_Map.setMap(sDetailName,mapDetail);

		_Map.writeToXmlFile(sMyPath);
		reportMessage("\n" + sMyPath + " " + T("|written|"));	
	}

// place these lines at the end of the script
// trigger0: update completed
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
	 	reportMessage("\n" + T("|Updating Completed.|"));
	}


// show dependencies in debug
	if (_bOnDebug)
	{
		for (int i=0;i<mapDetail.length();i++)
		{
			if (mapDetail.hasMap(i))
			{
				Map mapZone =mapDetail.getMap(i);
				for (int j=0;j<mapZone .length();j++)
				{ 
					Map mapSub =mapZone.getMap(j);
					for (int k=0;k<mapSub.length();k++)
					{ 					
						Entity ent= mapSub.getEntity(k);
						TslInst tsl =(TslInst)ent;
						String sDXf= ent.typeDxfName();
						if (tsl.bIsValid())
						{
							Point3d pt = _ThisInst.ptOrg()+_XW*U(100)+_YW*U(20);
							PLine(pt,tsl.ptOrg()).vis(j);	
							dp.color(1);
							dp.textHeight(U(20));
							dp.draw("Linked To",pt,_XW,_YW,1,1.5,_kDevice);
							dp.draw(sDetailName,pt,_XW,_YW,1,-1.5,_kDevice);
						}
					}
				}
			}
			
		}	
	}	



#End
#BeginThumbnail
MB5!.1PT*&@H````-24A$4@```1<```$+"`(```!\I55C````"7!(67,``!!U
M```0=0&8.CC;```#[$E$051XG.W=VTW<0`!`41Q1!Q212JB"FE(%E5`$-.)\
M($4H2FPOUXL?>\X7@M5J)'PU8X\M#^,XW@'!CZT'`(>G(JA4!)6*H%(15"J"
M2D50J0@J%4&E(JA4!)6*H+I?]^N&=;\.MK;D9NW5YJ)!0IS1DJ/:B@XJ%4&U
MVGG1#3[K-PSO6P^!JQD?EG_67`25BJ!2$50J@DI%4*D(JI7O`+HM;UL/@'TP
M%T&E(JA4!)6*H%(15"J"2D50V2\J'K<>`-=SP;,^YB*H5`25BJ!2$50J@DI%
M4*D(*OM%7^?QHA.[:"O07`25BJ!2$50J@DI%4*D(*A5!M;O]HO?!*_ENPL-X
MGI?UF(N@4A%4*H)*15"I"*IAG+M4\OKLHAEG\_/7S&'_^:"?O9@X59%^.+'I
MD"ZJR(H.*A5!-77OPNS:$8[E2B<IYB*H5`25BJ!2$50J@DI%4*D(*A5!I2*H
M5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25
MBJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2
M$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J
M@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%
M4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(
M*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!
MI2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H
M5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$50J@DI%4*D(*A5!I2*H5`25
MBJ!2$50J@DI%4*D(*A5!I2*H5`25BJ!2$53WTW]^?1Z^9QQP7%-SD81@"2LZ
MJ&96='!6[\/D4FL<EW_5,%[R:3Z;^3=P9(^?NI@MQ(H.*A5!I2*H5`25BJ!2
M$53VBX*WK0?`/IB+H%(15"J"2D50J0@J%4&E(JA4!)5=UZ][W'H`[(2Y""H5
M0:4BJ%0$E8J@4A%4*H+*?E'A,3WN[LQ%T*D(*A5!I2*H5`25BJ!2$53VBP(/
M&)W8):_U,A=!I2*H5`25BJ!:\^W(WA7,*7W?VY$EQ,VRHH-*15"MMNNZVMD5
MDYZ>GCY^>'EYV78DI[?\)&7-JPM<VY^$/@AI)ZSH#N.OA/[Y&S:AHF/X7S!"
MV@,5'<!T*D+:G(KV;DDD0MJ6BG9M>1Y"VM!OLVU&Y\>UI*0`````245.1*Y"
"8((`
`








#End
