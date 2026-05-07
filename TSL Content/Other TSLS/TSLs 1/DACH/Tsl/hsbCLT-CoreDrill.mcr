#Version 8
#BeginDescription
version  value="1.0" date="14oct14" author="th@hsbCAD.de">initial

DACH
Dieses TSL erzeugt eine Kernbohrung an der Schmalseite eines CLT Panels.

EN
This tsl creates a core drill on the edge of a sip/clt panel
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Kernbohrung an der Schmalseite eines CLT Panels.
/// </summary>

/// <summary Lang=en>
/// This tsl creates a drill on the edge of a sip/clt panel
/// </summary>

/// <insert Lang=en>
/// Select one or multiple defining tsl's to reference to or select a point and a panel to insert an individual instance
/// </insert>



/// History
///<version  value="1.0" date="14oct14" author="th@hsbCAD.de">initial </version>



// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	
	String sDiameterName= T("|Diameter|");
	PropDouble dDiameter (nDoubleIndex++, U(30),sDiameterName);

	String sMaxDepthName= T("|Max Depth|");
	PropDouble dMaxDepth (nDoubleIndex++, U(1800),sMaxDepthName);	

	String sZOffsetName= T("|Z Offset|");
	PropDouble dZOffset (nDoubleIndex++, U(0),sZOffsetName);		

	String sDirectionName= T("|Direction|");
	String sDirections[] = {T("|Bottom/(Left)|"), T("|Top/(Right)|"), T("|Both|")};
	PropString sDirection(nStringIndex++, sDirections,sDirectionName);
	
	String sAlignmentName= T("|Alignment|");
	String sAlignments[] = {T("|Vertical|"), T("|Horizontal|")};//, T("|Perpendicular|")};
	PropString sAlignment(nStringIndex++, sAlignments,sAlignmentName);
	sAlignment.setDescription(T("|The alignment is seen relative to the panel alignment|") + " " + 
		T("|Panels which are not parallel or perpendicular to world Z-axis will use the panel coordinate system.|"));	
	

// the map entry which determines if a tsl is supported
	String sKeyAllowsEdgeDrill = "AllowsEdgeDrill";
	

	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
	
	// set properties from catalog
		if (_kExecuteKey!="")
			setPropValuesFromCatalog(_kExecuteKey);			
		else
			showDialog();
		
		PrEntity ssE(T("|Select supported tsl tools|") + " " +  T("|<Enter> to pick a point)|"), TslInst());
		Entity ents[0];
		if (ssE.go()) 
			ents= ssE.set();

	// insert per selected tool
		// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		GenBeam gbAr[1];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[] = {dDiameter ,dMaxDepth,dZOffset  };
		String sArProps[]={sDirection,sAlignment};
		Map mapTsl;
		String sScriptname = scriptName();

		if (ents.length()<1)
		{

			gbAr[0] = getSip(T("|Select panel|"));
			ptAr[0] = getPoint();		
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		}	

	
	// collect valid entities
		for (int e =0;e<ents.length();e++)
		{
			TslInst tsl = (TslInst)ents[e];
			if (tsl.bIsValid() && tsl.map().getInt(sKeyAllowsEdgeDrill))
			{
			// the first sip is taken as reference
				GenBeam genBeams[] = tsl.genBeam();
				Sip sip;
				for (int i=0;i<genBeams.length();i++)
					if(genBeams[i].bIsKindOf(Sip()))
					{
						sip = (Sip)genBeams[i];
						break;
					}
				if (sip.bIsValid())
				{
					Point3d ptRef = tsl.ptOrg();
					Map map = tsl.map();
					if (map.hasPoint3d("ptEdgeDrillRef"))
						ptRef =map.getPoint3d("ptEdgeDrillRef");
					ptAr[0] = ptRef;
					entAr.setLength(0);
					gbAr[0]=sip;
					entAr.append(tsl);
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
				}
			}
		}
		
		eraseInstance();
		return;
	}
// end on insert
	setEraseAndCopyWithBeams(_kBeam0);
	
// validate sset
	if (_Sip.length()<1)
	{
		reportMessage("\nselection set invalid");
		eraseInstance();
		return;
	}	
	Sip sip = _Sip[0];
	assignToGroups(sip);	

// trigger select tool ref
	String sSelectRefTrigger = T("|Select Tool Reference|");
	addRecalcTrigger(_kContext, sSelectRefTrigger );
	if (_bOnRecalc && _kExecuteKey==sSelectRefTrigger ) 
	{
		PrEntity ssE(T("|Select supported tsl tool|"), TslInst());
		Entity ents[0];
		if (ssE.go()) 
			ents= ssE.set();
		for (int e =0;e<ents.length();e++)
		{
			TslInst tsl = (TslInst)ents[e];
			if (tsl.bIsValid() && tsl.map().getInt(sKeyAllowsEdgeDrill))
			{
				_Entity.setLength(0);
				_Entity.append(tsl);	
			}	
		}
		setExecutionLoops(2);					
	}
// trigger release tool ref
	String sReleaseRefTrigger = T("|Release Tool Reference|");
	addRecalcTrigger(_kContext, sReleaseRefTrigger );
	if (_bOnRecalc && _kExecuteKey==sReleaseRefTrigger ) 
	{
		_Entity.setLength(0);
		setExecutionLoops(2);					
	}

	
// test if tsl based reference is set
// collect valid tool entity
	TslInst tslRef;
	Point3d ptRef=_Pt0;
	for (int e =0;e<_Entity.length();e++)
	{
		TslInst tsl = (TslInst)_Entity[e];
		if (tsl.bIsValid() && tsl.map().getInt(sKeyAllowsEdgeDrill))
		{
			setDependencyOnEntity(tsl);
			ptRef=tsl.ptOrg();
			tslRef = tsl;
			Map map = tsl.map();
			if (map.hasPoint3d("ptEdgeDrillRef"))
				ptRef =map.getPoint3d("ptEdgeDrillRef");
		}
	}

// get ints
	int nAlignment = sAlignments.find(sAlignment);// 0 = vertical, 1 = horizontal
	int nDirection = sDirections.find(sDirection );// 0 = bottom/left, 1 = top/right, 2 = both

	
// the coordSys
	//vecNormal.vis(_Pt0,150);
	Vector3d vecX=sip.vecX(), vecY=sip.vecY(), vecZ=sip.vecZ();
	//vecX.vis(_Pt0,20);
	//vecY.vis(_Pt0,20);
// treat me like a wall in ZW plane
	if (vecZ.isParallelTo(_ZW) && (vecX.isParallelTo(_XW) || vecY.isParallelTo(_XW)))
	{
		vecX=_XW;
		vecY=_YW;	
	}
// treat me like a wall in model
	else if (vecZ.isPerpendicularTo(_ZW) && (vecX.isParallelTo(_ZW) || vecY.isParallelTo(_ZW)))
	{
		if (vecX.isParallelTo(_ZW))
		{
			vecY=_ZW;
			vecX=vecY.crossProduct(vecZ);
		}
		else
		{
			vecX=_ZW;
			vecY=vecX.crossProduct(-vecZ);
		}
	}
	vecX.vis(_Pt0,1);
	vecY.vis(_Pt0,3);
	vecZ.vis(_Pt0,150);

// get intersection direction
	Vector3d vecXDir = vecY;
	if (nAlignment==1)
		vecXDir = vecX;
	Vector3d vecYDir = vecXDir.crossProduct(-vecZ);	

	ptRef.transformBy(vecZ*(vecZ.dotProduct(sip.ptCenSolid()-ptRef)+dZOffset));
	ptRef.vis(1);
	Plane pn(ptRef, vecYDir);
	Line ln(ptRef,vecXDir);
	_Pt0 = ptRef;
	vecXDir.vis(_Pt0+vecZ*U(20),20);
	vecYDir.vis(_Pt0+vecZ*U(20),90);
// get extreme intersections
	Body bdEnv = sip.envelopeBody(false, true);
	Body bdTest(ptRef-vecXDir*U(50000),ptRef+vecXDir*U(50000), dDiameter/2);
	bdTest.intersectWith(bdEnv); //bdTest.vis(3);
	Point3d ptsInt[] = ln.orderPoints(ln.projectPoints(bdTest.extremeVertices(vecXDir)));
	if (ptsInt.length()<2)
	{	
		reportMessage("\ninvalid location");
		eraseInstance();
		return;		
	}	
	
// test max dist and if two drills are required
	double dMaxDist = abs(vecXDir.dotProduct(ptsInt[0]-ptsInt[ptsInt.length()-1]));
	double dDist1 = abs(vecXDir.dotProduct(ptRef-ptsInt[0]));
	double dDist2 = abs(vecXDir.dotProduct(ptRef-ptsInt[ptsInt.length()-1]));
	
	Point3d ptsEnd[0], ptsStart[0];
	int bAdd2 = nDirection==2;

// test if two drills are required
	if (dMaxDist>dMaxDepth)
	{
		//if dMaxDist/2<=dMaxDepth)
		if ((nDirection==0 && dDist1>dMaxDepth) || 
			 (nDirection==1 && dDist2>dMaxDepth))
			bAdd2=true;
	}	
	if (bAdd2)
	{
		Point3d ptEnd = (ptsInt[0]+ptsInt[ptsInt.length()-1])/2;
		int bExceeds;
		if (abs(vecXDir.dotProduct(ptsInt[0]-ptEnd))>dMaxDepth)
			bExceeds=true;		
		
		ptsStart.append(ptsInt[0]);
		if (bExceeds)	ptEnd=ptsInt[0]+vecXDir*dMaxDepth;
		ptsEnd.append(ptEnd);
		
		ptsStart.append(ptsInt[1]);		
		if (bExceeds)	ptEnd=ptsInt[1]-vecXDir*dMaxDepth;
		ptsEnd.append(ptEnd);
	}
	else if (nDirection==0)// bottom/left
	{
		ptsStart.append(ptsInt[0]);
		ptsEnd.append(ptRef);
	}
	else if (nDirection==1)// top/right
	{
		ptsStart.append(ptsInt[1]);
		ptsEnd.append(ptRef);		
	}

// Display
	Display dp(6);
	
// add drills
	for (int i=0;i<ptsStart.length();i++)
	{
		dp.draw(PLine(ptsStart[i], ptsEnd[i]));
		Drill drill(ptsStart[i], ptsEnd[i], dDiameter/2);
		sip.addTool(drill);	
	}	
		
		
		


	
#End
#BeginThumbnail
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
9\/6]ZJ$3R7;HS9Z@*I_F33I1NV%5V2/_V=;I
`

#End