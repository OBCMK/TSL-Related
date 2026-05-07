#Version 8
#BeginDescription
/// Version 3.8   th@hsbCAD.de   24.09.2009
/// - new option to display the dimline in modelspace (default is planview of dimenioning plane)



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine freie Bemassung von Stäben, Platten, Dachflächen, Polylinien, TSL's, Bohrungen
/// </summary>

/// <insert Lang=de>
/// Einfügepunkt und Richtung wählen, anschließend (optional) Punkte und/oder Bemassungsobjekte wählen
/// </insert>

/// <remark Lang=de>
/// bitte beachten Sie die Versionsinformationen in der Dokumenation dieses Befehls
/// </remark>

/// <remark Lang=en>
/// please review the release notes of the documentation
/// </remark>


/// History
/// Version 3.8   th@hsbCAD.de   24.09.2009
/// - new option to display the dimline in modelspace (default is planview of dimenioning plane)
/// Version 3.7   th@hsbCAD.de   30.07.2009
/// - TSL and Drill dimensioning strictly separated.
/// Version 3.6   th@hsbCAD.de   29.05.2009
///    - TSL dimensioning enhanced, new option to choose between tsl's of linked entities and tsl's of a potential
///    linked element
/// Version 3.5   th@hsbCAD.de   25.05.2009
///    - translation
/// Version 3.4   th@hsbCAD.de   23.04.2009
///    - Leserichtung korrigiert
/// Version 3.3   th@hsbCAD.de   23.04.2009
///    - optional filtering vector for auto search tsl's (TSL Name) appended
/// Version 3.2   th@hsbCAD.de   16.04.2009
/// Version 3.1   th@hsbCAD.de   25.03.2009
/// Version 3.0   th@hsbCAD.de   19.09.2008
/// DE   Aliase werden nach 20 Zeichen am nächsten Leerzeichen umgebrochen
/// EN   the description alias will be written in multiple lines if it exceeds 20 characters
/// 
/// DE  erzeugt eine Bemassungslinie
///    - bitte beachten Sie die Versionsinformationen in der Dokumenation dieses Befehls
/// EN  creates a dimension line
///    - please review the release notes of the documentation
/// 
/// 26.03.08  th@hsbCAD.de  linear scale factor introduced, automatic scaling if dependent from one tslInst which contains scalefactor
/// 10.03.08  th@hsbCAD.de  plines from tsl map will be dimensioned
/// 26.10.07  th@hsbCAD.de  automated drill dimensioning included (supported type HSB_ESURFACEDRILL)
///								tsl dimnensioning added
///								drill and tsl dimensioning added to shopdraw
/// 23.10.07  th@hsbCAD.de  group assignment enhanced: the instance will be appended to all groups of selected entities
/// 23.10.07  th@hsbCAD.de  group assignment deleted
/// 30.07.07	th@hsbCAD.de	tsl will be assigned to group of first entity of selection set
/// 26.07.07	th@hsbCAD.de	argument of mirrored read direction forced to be valid
/// 26.07.07	th@hsbCAD.de	bugfix pline
/// 05.07.07	th@hsbCAD.de	executionloops on edit grips = 2
/// 05.12.06	th@hsbCAD.de	entity dependent dimensioning added
/// 27.02.06	th@hsbCAD.de	beams can be dimensioned along it's axis
/// 28.02.06	th@hsbCAD.de	bugfix direct editing

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	String sArDisplayMode[] = {T("|Parallel|"),T("|Perpendicular|"),T("|None|")};
	PropString sDisplayModeDelta(1,sArDisplayMode,T("|Display mode|") + " " + T("|Delta|"));
	PropString sDisplayModeChain(2,sArDisplayMode,T("|Display mode|") + " " + T("|Chain|"));	

	PropString sMirrorDim(3,sArNY,T("|Mirror read direction|"));	
	PropString sDeltaOnTop(7,sArNY,T("|Delta on Top|"));	
	PropString sAlias(4,"",T("|Description Alias|"));
			
	PropInt nColor (0,9,T("|Color|"));	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
		
	int nArDimSide[] = {_kLeft, _kRight, _kLeftAndRight,_kCenter};	
	String sArDimSide[] = {T("|Left|"), T("|Right|"), T("|left And right|"),T("|Center|")};	
	
	PropDouble dLinearScale(0,1,T("|Linear Scale Factor|"));
	
	PropString sTslToDim(5,"",T("|TSL Name|"));	
	sTslToDim.setDescription(T("|Separate multiple TSL entries by|") + " ';'");

	String sArAddDims[] = {T("|None|"),T("|Drills|"),  T("|TSL's|"), T("|TSL's also from linked Element|")};
	PropString sAddDims(6,sArAddDims,T("|additional dimpoints|"));	
	PropString sShowInModel(8,sArNY,T("|Show in Modelspace|"));	
	
	String sSupportedDxfTypes[] = {"HSB_ESURFACEDRILL"};	
	setExecutionLoops(1);
		
// some ints on dim props			
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;		

	int bDeltaOnTop = sArNY.find(sDeltaOnTop);
	int nAddDims = sArAddDims.find(sAddDims);
	
// bOnInsert
	if(_bOnInsert)
	{
		_Pt0 = getPoint(T("select insertion point"));
		while (1) {
			PrPoint ssP("\n" + T("Next point") + " " + T("(Defines Direction)"),_Pt0); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point
			break;	
		}
		
		Vector3d vx = _PtG[0] - _Pt0;
		vx.normalize();
		_Map.setVector3d("vx", vx);
		
		if (_PtG.length() < 1)
		{
			eraseInstance();
			return;				
		}
		
		
		_PtG.setLength(0);
		while (1) {
			PrPoint ssP2("\n" + T("Select dim point")); 
			if (ssP2.go()==_kOk) // do the actual query
				_PtG.append(ssP2.value()); // retrieve the selected point	
			else // no proper selection
				break; // out of infinite while	
		}	
		
		
	// store all grips in map
		for (int i = 0; i < _PtG.length(); i++)
			_Map.setVector3d("v" + i, _PtG[i] - _PtW);

	// collect entities
		while (1)
		{
			PrEntity ssE(T("Select entities") + " " + T("(optional)"), Beam());
			ssE.addAllowedClass(Sheet());
			ssE.addAllowedClass(ERoofPlane());				
			ssE.addAllowedClass(Sip());			
			ssE.addAllowedClass(EntPLine());			
			ssE.addAllowedClass(TslInst());
			Entity ents[0];
			if (ssE.go()) 
				ents= ssE.set();
			_Entity.append(ents);

			if (ents.length()>0)
			{
			
				//assignToGroups(ents[0]);
				int nRetVal = getInt(T("Dimpoints of entities on") + " " + sArDimSide + " " + T("(Default = 2)"));
				if (nRetVal < 0 || nRetVal > 3)
					nRetVal = 2;
			

			}
			else
				break;
		}



	// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);

		return;	
	}// end bOnInsert
	//_________________________________________________________________________________________________________________________

// declare standards		
	Vector3d vx, vy, vz;
	vx = _Map.getVector3d("vx");
	vz = _ZE;
	vy = vz.crossProduct(vx);
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);	


// ints
	int nShowInModel =sArNY.find(sShowInModel);
	 
// control scale factor if only one entity determines dependecy
	if (_Entity.length()==1)
	{
		Entity ent = _Entity[0];
		if (ent.bIsKindOf(TslInst()))
		{
			TslInst tsl = (TslInst)ent;
			Map map = tsl.map();
			if (map.hasDouble("scale"))
				dLinearScale.set(map.getDouble("scale"))	;
		}	
	}


// control scale factor
	if (dLinearScale<=0)
		dLinearScale.set(1);

// collect tsl entries to array
	String sTslNames[0],sList;
	sList = sTslToDim;
	sList.trimLeft();
	sList.trimRight();	
	while (sList.length()>0 || sList.find(";",0)>-1)
	{
		String sToken = sList.token(0);	
		sToken.trimLeft();
		sToken.trimRight();		
		sToken.makeUpper();
		sTslNames.append(sToken);
		int x = sList.find(";",0);
		sList.delete(0,x+1);
		sList.trimLeft();	
		if (x==-1)
			sList = "";	
	}
	

// add triggers
	String sTrigger[] = {T("|Add Points|"),"   " + T("|Delete Points|"),"   " + T("|Set reference point|"),"   " + T("Mirror Read Direction"), 
		T("|Add entities|"), "   " + T("|Add beams|"),"   " +  T("|Add sheets|"),"   " +  T("|Add roofplanes|"), "   " + T("|Add sips|"), 
		"   " + T("|Add plines|"),"   " + T("|Add Tsl's|"),T("|Remove entities|"),T("|Edit points of entities|")};//, T("Remove Point")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// trigger0: add dim point
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		int nStartGrip = _PtG.length();
		while (1) {
			PrPoint ssP2("\n" + T("Select dim point")); 
			if (ssP2.go()==_kOk) // do the actual query
				_PtG.append(ssP2.value()); // retrieve the selected point	
			else // no proper selection
				break; // out of infinite while	
		}
		// store all grips in map
		for (int i = nStartGrip; i < _PtG.length(); i++)
			_Map.setVector3d("v" + i, _PtG[i] - _PtW);
	}
// trigger1: delete point
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		Point3d ptDelete[0];
		while (1) {
			PrPoint ssP("\n" + T("Select points")); 	
			if (ssP.go()==_kOk) // do the actual query
			{
				Point3d ptRef = ssP.value();
				int n;
				double dDist = U(100000);
				for (int i = 0; i < _PtG.length(); i++)
					if (abs(vx.dotProduct(_PtG[i]-ptRef ))< dDist )
					{
						n=i;
						dDist = abs(vx.dotProduct(_PtG[i]-ptRef));
					}	
				if (dDist < U(1000))
				{
					_Map.removeAt("v"+n, TRUE);
					_PtG.removeAt(n);
				}
			}
			else
				break;
		}
	}

// trigger2: set ref point
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		Point3d ptRef = getPoint(T("|Set reference point|"));
		_Map.setPoint3d("ptRef", ptRef );
	}
	
// trigger3: mirror readdirection
	if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{
		if (sMirrorDim == sArNY[0])
			sMirrorDim.set(sArNY[1]);
		else
			sMirrorDim.set(sArNY[0]);			
	}


// trigger4-10: add entities
	if (_bOnRecalc && (_kExecuteKey==sTrigger[4] || _kExecuteKey==sTrigger[5] || _kExecuteKey==sTrigger[6] || _kExecuteKey==sTrigger[7] || _kExecuteKey==sTrigger[8] || _kExecuteKey==sTrigger[9] || _kExecuteKey==sTrigger[10])) 
	{
		PrEntity ssE;
		if (_kExecuteKey==sTrigger[4])
		{
			ssE = PrEntity(T("Select entities"), Beam());
			ssE.addAllowedClass(Sheet());
			ssE.addAllowedClass(ERoofPlane());				
			ssE.addAllowedClass(Sip());			
			ssE.addAllowedClass(EntPLine());			
			ssE.addAllowedClass(TslInst());	
		}
		if (_kExecuteKey==sTrigger[5])
			ssE = PrEntity(T("Select beams"), Beam());
		else if (_kExecuteKey==sTrigger[6])
			ssE = PrEntity(T("Select sheets"), Sheet());
		else if (_kExecuteKey==sTrigger[7])
			ssE = PrEntity(T("Select roofplanes"), ERoofPlane());
		else if (_kExecuteKey==sTrigger[8])
			ssE = PrEntity(T("Select sips"), Sip());
		else if (_kExecuteKey==sTrigger[9])
			ssE = PrEntity(T("Select plines"), EntPLine());
		else if (_kExecuteKey==sTrigger[10])
			ssE = PrEntity(T("Select Tsl's"), TslInst());

		Entity ents[0];
		if (ssE.go()) 
			ents= ssE.set();		

		_Entity.append(ents);
		if (ents.length()>0)
		{
			//assignToGroups(ents[0]);
			int nRetVal = getInt(T("|Dimpoints of entities on|") + " " + sArDimSide + " " + T("|(Default = 2)|"));
			if (nRetVal < 0 || nRetVal > 3)
				nRetVal = 2;
		
			for (int i = 0; i < ents.length(); i++)
			{
				_Map.setInt("dimSide_" + ents[i].handle(), nRetVal);//TH 25.03.2009  nArDimSide[nRetVal]);
				Group grEnt[0];
				grEnt = ents[i].groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ents[i].myZoneIndex(),'D');
		}
		}	
	}
		
// trigger11: remove entities
	if (_bOnRecalc && _kExecuteKey==sTrigger[11]) 
	{
		PrEntity ssE(T("|Select entities|"), Beam());
		ssE.addAllowedClass(Sheet());
		ssE.addAllowedClass(ERoofPlane());		
		ssE.addAllowedClass(Sip());			
		ssE.addAllowedClass(EntPLine());				
		Entity ents[0];
		if (ssE.go()) 
			ents= ssE.set();
		for (int i = 0; i < ents.length(); i++)
		{
			// remove the dimside entry
			if (_Map.hasInt("dimSide_" + ents[i].handle()))
				_Map.removeAt("dimSide_" + ents[i].handle(),TRUE);
			// remove the entity itself
			int n = _Entity.find(ents[i]);		
			if (n>-1)	
				_Entity.removeAt(n);	
		}
	}	
		
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(6);


// ints
	int nMirrorDim = sArNY.find(sMirrorDim);
	// force a valid setting if arguments have not been send proper by optional master tsl
	if (nMirrorDim < 0)
	{
		nMirrorDim = 0;
		sMirrorDim.set(sArNY[0]);		
	}
	
// Display
	Display dp(nColor);
	if (!nShowInModel)
		dp.addViewDirection(vz);	
	dp.dimStyle(sDimStyle, 1/dLinearScale);	


// relocate grip if _Pt0 has moved
	if (_kNameLastChangedProp == "_Pt0")
		for (int i = 0; i < _Map.length(); i++)
			if (_Map.hasVector3d("v" +i) && _PtG.length() > i)
				_PtG[i] =  _PtW + _Map.getVector3d("v" +i);


// store all vectors to grips in map
	for (int i = 0; i < _PtG.length(); i++)
		if (_kNameLastChangedProp == "_PtG" + i)
			_Map.setVector3d("v" + i, _PtG[i] - _PtW);

// check pts in map - if point has been added by hsbTslDimLineAddPoint
	Point3d ptMap[0];
	ptMap = _Map.getPoint3dArray("pts");
	// loop all grips but not _Pt0
	for (int i = 1; i < ptMap.length(); i++)
		if (i > _PtG.length())
		{
			_Map.setVector3d("v" + (i-1), ptMap[i] - _PtW);
			_PtG.append(ptMap[i]);				
		}	
		
// check map if there are points to be removed
	if (_Map.hasPoint3dArray("pts"))
	{
		//delete all grips
		_PtG.setLength(0);
		for (int i = 1; i < ptMap.length(); i++)	
		{
			// remove map entryand referenced vector
			if(_Map.hasInt("remove"+i))
			{
				_Map.removeAt("remove"+i, TRUE);	
				_Map.removeAt("v"+i, TRUE);	
			}
			// append grip and vector to origin
			else
			{
				_Map.setVector3d("v" + (i-1), ptMap[i] - _PtW);
				_PtG.append(ptMap[i]);				
			}	
		}	
		// remove all map grips
		_Map.removeAt("pts", TRUE);		
	}




// dim point collection
	Point3d ptDim[0], ptDimEnts[0], ptDrill[0], ptTsl[0];
	ptDim.append(_PtG);
//Ø

			
// make up a dimline
	DimLine dl(_Pt0, vx, vy);	
	
// collect dimpoints from entities
	for (int i = 0; i < _Entity.length(); i++)
	{
		setDependencyOnEntity(_Entity[i]);
		Entity ent = _Entity[i];
		int n = 2;
		String sHandle = ent.handle();
		// check mapped dimside
			if (_Map.hasInt("dimSide_"+sHandle ))
				n = _Map.getInt("dimSide_"+sHandle);
		
		if (ent.bIsKindOf(Beam()))
		{
			Beam bmDim[0];	
			bmDim.append((Beam)ent);
			if (bmDim.length() > 0)
			{
				if (bmDim[0].vecX().isParallelTo(vx))
				{
					Point3d ptExtr[] = bmDim[0].realBody().extremeVertices(vx);	
					if ((n == 0 || n==2) && ptExtr.length() >0)// left or leftandright
						ptDimEnts.append(ptExtr[0]);	
					if ((n == 1 || n==2) && ptExtr.length() >0)// left or leftandright
						ptDimEnts.append(ptExtr[ptExtr.length()-1]);
					if ((n == 3) && ptExtr.length() >0)// left or leftandright
						ptDimEnts.append((ptExtr[0] + ptExtr[ptExtr.length()-1])/2);
				}				
				else
				{
					if (n > 3)´
					{
						ptDimEnts.append(dl.collectDimPoints(bmDim, 2));	
						ptDimEnts.append(dl.collectDimPoints(bmDim, 3));	
					}
					else
						ptDimEnts.append(dl.collectDimPoints(bmDim, n));	
					
				}
			}
		}	
		else if (ent.bIsKindOf(Sheet()))
		{
			Sheet shDim[0];	
			shDim.append((Sheet)ent);
			ptDimEnts.append(dl.collectDimPoints(shDim, n));
		}			
		else if (ent.bIsKindOf(Sip()))
		{
			Sip sipDim[0];	
			sipDim.append((Sip)ent);
			ptDimEnts.append(dl.collectDimPoints(sipDim, n));
		}	
		else if (ent.bIsKindOf(ERoofPlane()))
		{
			ERoofPlane erp=(ERoofPlane)ent;
			PLine plDim[0];
			plDim.append(erp.plEnvelope());	
			ptDimEnts.append(dl.collectDimPoints(plDim, n));
		}	
		else if (ent.bIsKindOf(EntPLine()))
		{
			EntPLine epl=(EntPLine)ent;
			PLine plDim[0];
			plDim.append(epl.getPLine());	
			ptDimEnts.append(dl.collectDimPoints(plDim, n));
		}	
		else if (ent.bIsKindOf(TslInst()))
		{
			TslInst tsl=(TslInst)ent;
			Map map = tsl.map();
			Map mapPl = map.getMap("plines");
			PLine plDim[0];
			for (int p = 0; p < mapPl.length();p++)
				if (mapPl.hasPLine("pline"+p))
					plDim.append(mapPl.getPLine("pline"+p));	
	
			ptDimEnts.append(dl.collectDimPoints(plDim, n));
		}	
		else if (ent.typeDxfName() == "3DSOLID")
		{
			Point3d ptExtr[] = ent.realBody().extremeVertices(vx);	
			if ((n == 0 || n==2) && ptExtr.length() >0)// left or leftandright
				ptDimEnts.append(ptExtr[0]);	
			if ((n == 1 || n==2) && ptExtr.length() >0)// left or leftandright
				ptDimEnts.append(ptExtr[ptExtr.length()-1]);
			if ((n == 3) && ptExtr.length() >0)// left or leftandright
				ptDimEnts.append((ptExtr[0] + ptExtr[ptExtr.length()-1])/2);
		}
		
		
				
		if (ent.bIsKindOf(GenBeam()))
		{	
			GenBeam gb = (GenBeam)ent;
			TslInst tsl[0];
			// collect drill dimpoints from toolents
			Entity entTool[] = gb.eToolsConnected();
			for(int t=0; t<entTool.length(); t++)
			{
				String sToolDxfName = entTool[t].typeDxfName();	
				if (sSupportedDxfTypes.find(sToolDxfName)>-1 && nAddDims==1)
				{
					ToolEnt tent = (ToolEnt)entTool[t];
					if (tent.bIsValid())
						ptDrill.append(tent.ptOrg());
					Map map = entTool[t].getAutoPropertyMap();
					dp.showInShopDraw(ent);
				}
				else if (entTool[t].bIsKindOf(TslInst()))
					tsl.append((TslInst)entTool[t]);
			}
					
			// collect also tsl's which are linked to a linked element
			Element elTest = gb.element();
			if (elTest.bIsValid() && nAddDims==3)
				tsl.append(elTest.tslInstAttached());
			for(int t=0; t<tsl.length(); t++)
			{
				String myName = tsl[t].scriptName();	
				myName.makeUpper();
				for(int s=0; s<sTslNames.length(); s++)
				{
					if (sTslNames[s]==myName)
					{
						if (tsl[t].map().hasVector3d("normal"))
						{
							Vector3d vecNormal;
							vecNormal=	tsl[t].map().getVector3d("normal");
							if (!vecNormal.isParallelTo(vy))
								continue;	
						}
						ptTsl.append(tsl[t].ptOrg());
						dp.showInShopDraw(ent);
					}
				}
			}
		}
				
		if (_bOnDbCreated)
		{
			Group grEnt[0];
			grEnt = ent.groups();
			for (int g = 0; g < grEnt.length(); g++)	
				grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),'D');
		}
		
	}	
	
// trigger12: edit points of entities
	if (_bOnRecalc && _kExecuteKey==sTrigger[12]) 
	{
		// convert all entity dimpoints to grips
		for (int i = 0; i < ptDimEnts.length();i++)
		{
			_PtG.append(ptDimEnts[i]);
			_Map.setVector3d("v" + _PtG[_PtG.length()-1], _PtG[_PtG.length()-1] - _PtW);
		}
		//ptDimEnts.setLength(0);
		
		// remove all entities
		Entity ents[0];
		ents = _Entity;
		for (int i = 0; i < ents.length(); i++)
		{
			// remove the dimside entry
			if (_Map.hasInt("dimSide_" + ents[i].handle()))
				_Map.removeAt("dimSide_" + ents[i].handle(),TRUE);
			// remove the entity itself
			int n = _Entity.find(ents[i]);		
			if (n>-1)	
				_Entity.removeAt(n);	
		}
		
		// ensure that it will be updated
		setExecutionLoops(2);
	}	
// end trigger 12

	
// append all entity dimpoins	
	ptDim.append(ptDimEnts);
	
	
// order dim points if no grips are given
	if (_PtG.length() < 1 && !_Map.hasPoint3d("ptRef"))
		ptDim = Line(_Pt0,vx).orderPoints(ptDim);	
	// reference point is given
	else if(_Map.hasPoint3d("ptRef") && ptDim.length() > 0)
	{
		Point3d ptRef = _Map.getPoint3d("ptRef");
		int n;
		double dDist = U(100000);
		for (int i = 0; i < ptDim.length(); i++)
			if (abs(vx.dotProduct(ptDim[i]-ptRef))< dDist )
			{
				n=i;
				dDist = abs(vx.dotProduct(ptDim[i]-ptRef));
			}
		Point3d ptTmp = ptDim[0];
		ptDim[0] = ptDim[n];
		ptDim[n] = ptTmp ;		
	}

// append drills and tsl's
	if(nAddDims == 1 || nAddDims == 2)
		ptDim.append(ptDrill);	
	if(nAddDims == 2 || nAddDims == 3 || nAddDims == 4)
		ptDim.append(ptTsl);		
	
//the dimline	
	Dim dim= Dim(dl,  ptDim, "<>",  "<>",nDispDelta,nDispChain);
	Vector3d vRead = -vx+vy;

// the reading vectors
	Vector3d vxRead=vx, vyRead=vy;	
	if (_XE.dotProduct(vxRead)<0)vxRead*=-1;
	if (_YE.dotProduct(vyRead)<0)vyRead*=-1;
	vxRead.vis(_Pt0,1);
	vyRead.vis(_Pt0,3);	
	vRead = vxRead+vyRead; 
	
	/*double dX = vx.dotProduct(_XE);
	double dY = vx.dotProduct(_YE);	
	
	if (dX < 0 && dY > 0)
		vRead = vx-vy;
	else if (dX < 0 && dY < 0)
		vRead = -vx-vy;	
	else if (dX > 0 && dY == 0)
		vRead = -vx+vy;	
	else if (dX == 0 && dY == 1)
		vRead = vx+vy;
	else if (dX > 0 && dY > 0)
		vRead = vx+vy;*/
	if (nMirrorDim)
	{
		CoordSys csMirr;
		csMirr.setToMirroring(Line(_Pt0,vx));
		vRead.transformBy(csMirr);
		//vRead = -vRead ;
	}
	vRead.vis(_Pt0,1);
	dim.setReadDirection(vRead);
	dim.setDeltaOnTop(bDeltaOnTop);	
	dp.draw(dim);



// description alias
	int nXAlign=-1, nYAlign=0;
//	if (vx.dotProduct(_Pt0 - _PtG[0]) < 0)
//		nXAlign = 1;
	nXAlign = 1;
	if (sAlias.length()> 0 && sAlias.length()< 20)
		dp.draw(sAlias, _Pt0, vx, vy, nXAlign,0,_kDevice);	
	else
	{
		// separate the string to be displayed in multiple lines
		String sArAlias[0];
		String sRest = sAlias;
		int nChars = 	sRest.length();
		int nMinChar = 20;
		while (nChars>0)
		{
			// find next space
			int nSpace = sRest.find(" ",nMinChar);
			nMinChar = nSpace;
			if (nSpace<0)
			{
				sArAlias.append(sRest);
				sRest = "";
			}
			else
			{
				sArAlias.append(sRest.left(nSpace));
				sRest = sRest.right(sRest.length()-nSpace-1);
			}
			nChars = 	sRest.length();
		}
		
		
		for (int i = 0; i < sArAlias.length(); i++)
		{
			double d = .5*(sArAlias.length()-1)*3-i*3;
			dp.draw(sArAlias[i], _Pt0, vx, vy, nXAlign,d,_kDevice);	
		}
		
		
	}
	
// debug
	for (int p = 0; p < _PtG.length(); p++)
		_PtG[p].vis(p);	
		
		
//assignToMapGroups
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasString("gr"+i))
		{
			Group gr(_Map.getString("gr"+i))	;
			gr.addEntity(_ThisInst, false,0, 'D');	
		}

		
//on debug
	if (_bOnDebug)
	{
		dp.textHeight(U(20));
		dp.color(5);
		dp.draw("X" + vx.dotProduct(_XW), _Pt0 - vx * U(50), _XW,_YW,0,0,_kDeviceX);
		dp.draw("Y" + vx.dotProduct(_YW), _Pt0- vx * U(50), _XW,_YW,0,-3,_kDeviceX);
	}























#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`$M`2P#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`#2X#JO<_P"?Z4`)ORY4(QP<$\8_G0`^@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$)"C)]
M<4`+0`4`%`!0`4`%`!0`4`08D#Q[E7)?)(;V/MZ?Y[T`'R!L(QWE_NEO?GCI
MTSC_`!H`GH`*`"@`H`*`"@`H`*`"@!&(52QZ`9-`"T`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`$<Q`CR3@!E_F*`(VO(5Z$M]!_CB@!(;L2L0RA`!G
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
G%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/_9
`


















#End
