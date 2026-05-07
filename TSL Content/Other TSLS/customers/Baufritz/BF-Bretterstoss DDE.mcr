#Version 8
#BeginDescription
/// Version 1.3   27.05.2009   th@hsbCAD.de



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary>
/// This tsl joins optional sheetings of a zone and splits along multiple interlacing grips
/// </summary>

/// <insert>
/// Select an element, optional beams and grips to split at
/// </insert>

/// <version  value=”1.3” date=”27may09”></version>

/// History
/// Version 1.3   27.05.2009   th@hsbCAD.de
///    - vollständige Überarbeitung
/// Version 1.1   31.03.2008   th@hsbCAD.de
///    - Auswahl von Wand- oder Dachelementen möglich
/// Version 1.0   12.04.2005   th@hsbCAD.de
///    - teilt Platten einer Zone im Wechsel zu gewählten Stäben
///      oder Punkten senkrecht zur Element X-Achse
///    - als Teilungspunkte können Stäbe (Mittelpunkt) oder freie
///      Punkte gewählt werden

// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	String sArNY[] = {T("|No|"),T("|Yes|")};
	PropInt nZn(0,nArZn, T("|Zone|"),5);
	PropString sMatFilter(2,"",T("|Filter|") + " " + T("|Material|"));	
	PropDouble dThicknessFilter(3,0,T("|Filter|") + " " + T("|Thickness|"));
	
	int nArSplitLevel[]  = {1,2,3};
	PropInt nSplitLevel(2,nArSplitLevel, T("|Split Level|"),1);
	PropDouble dGap(0,0, T("|Gap|"));
	PropDouble dMinL(1,0, T("|min|") + " " + T("|Length|"));
	PropDouble dMaxL(4,0, T("|max|") + " " + T("|Length|"));
	PropString sMergeSource(3,sArNY,T("|Allow merge|"));

	String sArSplitDirection[] = {T("|x-axis|"),T("|y-axis|"),T("|Select direction|")};
	PropString sSplitDirection(1,sArSplitDirection,T("|Direction|"));
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (1,171,T("|Color|"));


// bOnInsert
	if(_bOnInsert){
		
		// make sure insertion is only done once
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		showDialog();		

	//get elements
		Element el[0];
		PrEntity ssEl("|Select element|", ElementWall());
		ssEl.addAllowedClass(ElementRoof());
  		if (ssEl.go())
    		el.append(ssEl.elementSet());
	// invalid input	
		if (el.length()<1)
		{
			eraseInstance();
			return;	
		}		

	// split dir
		int nSplitDirection=sArSplitDirection.find(sSplitDirection);
		Vector3d  vxDir;	
		if(nSplitDirection==0)
			vxDir=el[0].vecX();
		else if(nSplitDirection==1)		
			vxDir=el[0].vecY();
		else	// free split direction
		{
			Point3d ptDir[0];
			PrPoint ssP("\n" + T("|Select distribution point|")); 
		   if (ssP.go()==_kOk)  // do the actual query
				ptDir.append(ssP.value());
		// invalid input	
			if (ptDir.length()<1)
			{
				eraseInstance();
				return;	
			}				
			PrPoint ssP1("\n" + T("|Select distribution direction|"),ptDir[0]); 
		   if (ssP1.go()==_kOk)  // do the actual query
				ptDir.append(ssP1.value());
		// invalid input			
			if (ptDir.length()<2)
			{
				eraseInstance();
				return;	
			}								
			vxDir = ptDir[1]-ptDir[0];
			vxDir.normalize();
			
		}
		_Map.setVector3d("vxDir",vxDir);
		
	// verify valid elements
		for(int e=0;e<el.length();e++)
		{
			if (el[e].vecX().isParallelTo(el[0].vecX()))
				_Element.append(el[e]);	
		}
	
	// collect split beams
		Beam bmSplit[0];
		PrEntity ssE(T("|Select a set of beams to split at intersecting axis|"), Beam());
  		if (ssE.go())
    		bmSplit = ssE.beamSet();

	// filter beams which are parallel to split direction and store center as grip and beam direction
		for(int b=0;b<bmSplit.length();b++)
		{
			if (!bmSplit[b].vecX().isParallelTo(vxDir))
			{
				_Map.setVector3d("vxSplit"+_PtG.length(), bmSplit[b].vecX());
				_PtG.append(bmSplit[b].ptCen());		
			}
		}	

	// allow additional split points
		while (1) {
			PrPoint ssP2("\n" + T("|Select optional split point(s)|")); 
		   if (ssP2.go()==_kOk)  // do the actual query
			{
				_Map.setVector3d("vxSplit"+_PtG.length(), vxDir.crossProduct(-el[0].vecZ()));
				_PtG.append(ssP2.value()); // append the selected points to the list of grippoints _PtG
			}
			else // no proper selection
		   		break; // out of infinite while
		}
	}
// end on insert
	
	int nMerge = sArNY.find(sMergeSource);	
	sSplitDirection.setReadOnly(true);

	if (_Element.length()<1)
	{
		eraseInstance();
		return;
	}
	
	Beam  bm[0];
	bm = _Beam;
	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = _Element[0].coordSys();
	_Pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);

// get spli dir from map
	Vector3d  vxDir = _Map.getVector3d("vxDir");
	Vector3d  vyDir = vxDir.crossProduct(-vz);

// add triggers
	String sTrigger[] = {T("|Select split beams|"), T("|Define split location|"), T("|Filter|") + " " + T("|Material|"), T("|Filter|") + " " + T("|Thickness|"), "________________________", T("|Split|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		

// trigger0 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
	// collect split beams
		Beam bmSplit[0];
		PrEntity ssE(T("|Select a set of beams to split at intersecting axis|"), Beam());
  		if (ssE.go())
    		bmSplit = ssE.beamSet();

	// filter beams which are parallel to split direction and store center as grip and beam direction
		for(int b=0;b<bmSplit.length();b++)
		{
			if (!bmSplit[b].vecX().isParallelTo(vxDir))
			{
				_Map.setVector3d("vxSplit"+_PtG.length(), bmSplit[b].vecX());
				_PtG.append(bmSplit[b].ptCen());		
			}
		}
	}
// trigger1 additional Split points
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		while (1) {
			PrPoint ssP2("\n" + T("|Select optional split point(s)|")); 
		   if (ssP2.go()==_kOk)  // do the actual query
			{
				_Map.setVector3d("vxSplit"+_PtG.length(), vxDir.crossProduct(-vz));
				_PtG.append(ssP2.value()); // append the selected points to the list of grippoints _PtG
			}
			else // no proper selection
		   		break; // out of infinite while
		}
	}
// trigger2 Set Filter Material
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		GenBeam gb = getGenBeam();
		sMatFilter.set(gb.material());
	}	

// trigger3 Set Filter Thickness
	if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{
		GenBeam gb = getGenBeam();
		dThicknessFilter.set(gb.dD(vz));
	}
// trigger4 empty _______
	if (_bOnRecalc && _kExecuteKey==sTrigger[4]) 
	{
		;
	}
// trigger5 split
	int bSplit;
	if (_bOnRecalc && _kExecuteKey==sTrigger[5]) 
	{
		bSplit = true;
	}	
	
// project grips to base line
	Line lnBase(_Pt0,vxDir);
	for(int p=0;p<_PtG.length();p++)
		_PtG[p] = lnBase.intersect(Plane(_PtG[p], _Map.getVector3d("vxSplit"+p).crossProduct(-vz)),0);	


// order grips to and assigned vectors
	for(int q=0;q<_PtG.length();q++)
		for(int p=0;p<_PtG.length()-1;p++)
		{
			double d0 = vxDir.dotProduct(_PtG[p]-_Pt0);
			double d1 = vxDir.dotProduct(_PtG[p+1]-_Pt0);		
			if (d1<d0)
			{
				Vector3d v0 = _Map.getVector3d("vxSplit"+p);
				Vector3d v1 = _Map.getVector3d("vxSplit"+(p+1));
				_Map.setVector3d("vxSplit"+(p), v1);						
				_Map.setVector3d("vxSplit"+(p+1), v0);	
				_PtG.swap(p,p+1);
			}
		}	

// assign grips to interlaced grips
	Point3d ptSplit0[0],ptSplit1[0],ptSplit2[0];
	for(int p=0;p<_PtG.length();p++)
	{
		if (nSplitLevel==2)
		{
			if (p%2==0) ptSplit0.append(_PtG[p]);
			else ptSplit1.append(_PtG[p]);			
		}
		else if (nSplitLevel==3)
		{
			double dh = p%3;
			if (p%3==0) ptSplit0.append(_PtG[p]);
			else if (p%3==1)ptSplit1.append(_PtG[p]);	
			else ptSplit2.append(_PtG[p]);			
		}			
	}		
	


// vis
	//for(int q=0;q<_PtG.length();q++)	
	//	_Map.getVector3d("vxSplit"+q).vis(_PtG[q],q);
		
		
// collect genbeams to be splitted
	GenBeam gbAll[0],gb[0];
	for(int e=0;e<_Element.length();e++)
		gbAll.append(_Element[e].genBeam(nZn));	
		
// filter conditions
	for(int i=0;i<gbAll.length();i++)	
	{
		int bOk = true;
		if (dThicknessFilter>0 && abs(dThicknessFilter-gbAll[i].dD(vz))>dEps)	
			bOk = false;
		if (sMatFilter!="" && gbAll[i].material().makeUpper() != sMatFilter.makeUpper())	
			bOk = false;			
		if (bOk)
			gb.append(gbAll[i]);
	}		
	
// nil
	if (gb.length()<1)
	{
		reportNotice("\n************************************\n"+scriptName()+"\n" + T("|Nothing to split|") + 
			" " + T("|Tool will be erased|")+"\n************************************");
		eraseInstance();
		return;
	}	
	
// order genbeams by center point
	for(int i=0;i<gb.length();i++)
		for(int j=0;j<gb.length()-1;j++)
		{	
			double d0 = vyDir.dotProduct(gb[j].ptCen()-_Pt0);
			double d1 = vyDir.dotProduct(gb[j+1].ptCen()-_Pt0);	
			if (d1<d0)
				gb.swap(j,j+1);			
		}	

// loop genbeams for merge
	
	if (nMerge && gb.length()>1)
	{
		for(int i=gb.length()-2;i>=0;i--)
		{
			Sheet shThis;
			double gHH = vyDir.dotProduct(gb[i].ptCen()-gb[i+1].ptCen());
			if (i<gb.length()-2 && abs(vyDir.dotProduct(gb[i].ptCen()-gb[i+1].ptCen()))<dEps)	
			{
				Sheet shPrev = (Sheet)gb[i+1];
				shThis = (Sheet)gb[i];	
				if (shThis.bIsValid() && shPrev.bIsValid())
				{
					shThis.realBody().vis(2);
					shThis.dbJoin(shPrev);
					gb.removeAt(i+1);	
				}
			}
				
		}
		setExecutionLoops(2);
		sMergeSource.set(sArNY[0]);
	}

	
// loop for display and split	
	int nCourse;
	Point3d ptCourse[0];
	Line lnCourse;
	for(int i=0;i<gb.length();i++)
	{
	// get shape
		PlaneProfile pp = gb[i].realBody().shadowProfile(Plane(gb[i].ptCen(),vz));		
		
		if (i==0)	lnCourse = Line(gb[i].ptCen(),vxDir);
	//increase course
		if (i>0 && vyDir.dotProduct(gb[i].ptCen()-gb[i-1].ptCen())>dEps)
		{
			
		// before the course gets increased we validate minmal length
			ptCourse = Plane(lnCourse.ptOrg(),vyDir).projectPoints(ptCourse);	
			ptCourse = Line(_Pt0,vxDir).orderPoints(ptCourse);	
			for(int p=0;p<ptCourse.length()-1;p++)
			{
				PLine plMinMax();
				plMinMax.createRectangle(LineSeg(ptCourse[p]+ vyDir * U(20),ptCourse[p+1]- vyDir * U(20)),vxDir,vyDir);
				if (dMinL >0 && abs(vxDir.dotProduct(ptCourse[p+1]-ptCourse[p]))<dMinL)
				{
					dp.color(10);
					PlaneProfile ppMin(plMinMax);
					dp.draw(ppMin,_kDrawFilled);		
				}
				else if (dMaxL >0 && abs(vxDir.dotProduct(ptCourse[p+1]-ptCourse[p]))>dMaxL)
				{
					dp.color(20);
					PlaneProfile ppMin(plMinMax);
					dp.draw(ppMin,_kDrawFilled);		
				}
			}
			lnCourse = Line(gb[i].ptCen(),vxDir);
			ptCourse.setLength(0);
			nCourse++;
		}
		
	// append extremes to the course points
		ptCourse.append(gb[i].realBody().extremeVertices(vxDir));	
	
	// get rings
		PLine plRings[]=pp.allRings();
		PLine pl;
		int bIsOp[] = pp.ringIsOpening();
		for(int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plRings[r].area()>pl.area())
				pl=plRings[r];
		pl.vis(nCourse%2);
	
	// set color
		dp.color(nColor);

	// show split preview	
		for(int p=0;p<_PtG.length();p++)
		{
			Point3d ptSplit;
			if (nSplitLevel==1)
				ptSplit=_PtG[p];
			else if (nSplitLevel==2)
			{
				if ((p%2==0 && nCourse%2==0) || (p%2==1 && nCourse%2==1))
					ptSplit=_PtG[p];
				else 
					continue;	
			}
			else if (nSplitLevel==3)
			{
				if ((p%3==0 && nCourse%3==0) || (p%3==1 && nCourse%3==1) || (p%3==2 && nCourse%3==2))
					ptSplit=_PtG[p];
				else 
					continue;
			}
			
		// split or display
			Plane pnSplit(_PtG[p], _Map.getVector3d("vxSplit"+p).crossProduct(-vz));
			Point3d ptInt[] = pl.intersectPoints(pnSplit);
			if(ptInt.length()>1)
			{	
				Point3d ptMid = (ptInt[0]+ptInt[1])/2;
				ptCourse.append(ptMid);		
				if (bSplit)
				{
					// only sheet splitting supported yet
					if (gb[i].bIsKindOf(Sheet()))
					{
						Sheet sh = (Sheet)gb[i];
						sh.dbSplit(pnSplit,dGap);
					}
				}
				else
				{	
						PLine plSplit(ptInt[0],ptInt[1]);
						dp.draw(plSplit);
				}	
			}			
		}// next p _PtG				
	}// next i gb	
	
// return after splitting
	if (bSplit)
	{
		eraseInstance();
		return;	
	}	
	
// show the min max of the last course
	ptCourse = Plane(lnCourse.ptOrg(),vyDir).projectPoints(ptCourse);	
	ptCourse = Line(_Pt0,vxDir).orderPoints(ptCourse);	
	for(int p=0;p<ptCourse.length()-1;p++)
	{
		PLine plMinMax();
		plMinMax.createRectangle(LineSeg(ptCourse[p]+ vyDir * U(20),ptCourse[p+1]- vyDir * U(20)),vxDir,vyDir);
		if (dMinL >0 && abs(vxDir.dotProduct(ptCourse[p+1]-ptCourse[p]))<dMinL)
		{
			dp.color(10);
			PlaneProfile ppMin(plMinMax);
			dp.draw(ppMin,_kDrawFilled);		
		}
		else if (dMaxL >0 && abs(vxDir.dotProduct(ptCourse[p+1]-ptCourse[p]))>dMaxL)
		{
			dp.color(20);
			PlaneProfile ppMin(plMinMax);
			dp.draw(ppMin,_kDrawFilled);		
		}
	}
	
			
#End
#BeginThumbnail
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
8&Z<+&7<I?4;IU5@VUECP<'/.$!I,:/_9
`

#End
