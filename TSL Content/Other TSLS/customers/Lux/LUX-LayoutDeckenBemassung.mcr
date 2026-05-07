#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   11.02.2010
/// Benutzerdefinierte Griffe und Ausschluﬂfarbe erg‰nzt
/// Referenzpunkt/Leserichtung vertauscht

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine horizontale Sparlattungsbemassung
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.1   th@hsbCAD.de   11.02.2010
/// Benutzerdefinierte Griffe und Ausschluﬂfarbe erg‰nzt
/// Version 1.0   th@hsbCAD.de   11.02.2010
/// abgeleitet von LUX-LayoutSparlattungsBemassung
/// bemaﬂt die Deckenbalken in Abh‰ngigkeit der Elementkontur oder des Rahmens


//basics and props
	Unit(1,"mm"); // script uses mm
	double dEps=U(.1);
	PropString sZones(0, "0", T("|Zones|") + " " +  T("|Separate multiple entries by|")+ "' ;'");
	PropInt nColor(0, -1, T("|Color|"));
	String sArMode[] = {T("|parallel|") +" / "+ T("|None|"),T("|None|")+" / "+ T("|parallel|"),T("|parallel|")+" / "+T("|parallel|"),
							T("|perpendicular|") +" / "+T("|None|"),T("|None|")+" / "+ T("|perpendicular|"),T("|perpendicular|")+" / "+T("|perpendicular|"),
							T("|parallel|") +" / "+ T("|perpendicular|"),T("|perpendicular|") +" / "+ T("|parallel|")};
	PropString sDimModeHor(2, sArMode, T("|Delta/Chain Mode|") + " " + T("|Horizontal|"));	
	String sArSort[] = {"->", "<-"};
	PropString sSort(4, sArSort, "Sortierung");	
	String sArRef[] = {"Rahmen", "Elementkontur"};
	PropString sRef(5, sArRef, T("|Reference to|"));	
		
	
	PropString sDimAlias(3, "", T("|Description|"));


	int nArDeltaModes[] = {_kDimPar,_kDimNone,_kDimPar,_kDimPerp,_kDimNone,_kDimPerp,_kDimPar,_kDimPerp};
	int nArChainModes[] = {_kDimNone,_kDimPar,_kDimPar,_kDimNone,_kDimPerp,_kDimPerp,_kDimPerp,_kDimPar};

	PropInt nExcludeColor(1, 5, T("|Exclude Color|") + " (-2=" + T("|none|") + ")");
	
	PropString sDimStyle(1, _DimStyles, T("|Dimstyle|"));
	int nDebug = 0;
	
	if (_bOnInsert) {
		
		Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  		_Viewport.append(vp);
		_Pt0 = getPoint(); // select point
		showDialog(T("|_Default|"));
		return;
	}	

// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));
		
// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	setDependencyOnEntity(el);

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	vx.vis(_Pt0,1);	
	
	double dScale = vp.dScale();
	
// modelspace dimvectors
	Vector3d vxModel=_XW, vyModel=_YW, vzModel=_ZW;
	vxModel.transformBy(ps2ms);vxModel.normalize();
	vyModel.transformBy(ps2ms);vyModel.normalize();
	vzModel.transformBy(ps2ms);vzModel.normalize();		
	
// ints
	int nDimModeHor = sArMode.find(sDimModeHor,0);
	int nSort = sArSort.find(sSort,0);
	int nRef = sArRef.find(sRef,0);	

	int nZones[0];
	// append multi zones
	for (int i = 0; i < 11; i++)
	{			
		String sToken = sZones.token(i, ";")	;
	
		if (sToken != "")
		{
			sToken.trimLeft();
			sToken.trimRight();				
			int nZn = sToken.atoi();
			if (nZn > -6 && nZn < 6)
				nZones.append(nZn);
		}
	}	

//Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	//dp.textHeight(1/dScale);


// CODE SNIPPET to allow user defined grips with a layout dim________________________________________________________________	
// user defined points
	Map mapUserPoints = _Map.getMap("userPoints");
	Map mapGrips = mapUserPoints.getMap(el.number());
	
// add triggers
	String sTrigger[] = {T("|Add Point|"),T("|Delete Point|"),T("|Delete all Points|"),T("|Delete all Points of all Elements|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger0:Add Point						
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{	
		Point3d pt = getPoint();
		mapGrips.setPoint3d(mapGrips.length(),pt);
		mapUserPoints.setMap(el.number(),mapGrips);	
		_Map.setMap("userPoints",mapUserPoints);
	}	
	
// trigger1:Delete Point						
	else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{	
		Point3d pt = getPoint();
		double dMin = U(1000000);
		int n=-1;
		for (int i = 0; i < _PtG.length(); i++)
		{
			double d = abs(_XW.dotProduct(pt-_PtG[i]));
			if (d<dMin)
			{
				dMin =d;
				n=i;	
			}
		}
		if (n>-1)
		{
			mapGrips.removeAt(n,true);
		}
	}
		
// trigger2:Delete all Points					
	else if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{	
		mapGrips = Map();
		mapUserPoints.removeAt(el.number(),true);
		_Map.setMap("userPoints",mapUserPoints);
	}	
	
// trigger3:Delete all Points of all Elements					
	else if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{	
		mapGrips = Map();
		mapUserPoints= Map();					
		_Map.removeAt("userPoints",true);
	}			
	
// grip moved
	for (int i = 0; i < _PtG.length(); i++)
	{
		if (_kNameLastChangedProp == "_PtG" + i)	
		{
			reportNotice("\n"+i+" moved");
			mapGrips.setPoint3d(i,_PtG[i]);
			mapUserPoints.setMap(el.number(),mapGrips);	
			_Map.setMap("userPoints",mapUserPoints);
			break;					
		}
	}
		
// restore grips
	_PtG.setLength(0);
	for (int i = 0; i < mapGrips.length(); i++)
	{
		if (mapGrips.hasPoint3d(i))
			_PtG.append(mapGrips.getPoint3d(i));
	}
// END CODE SNIPPET to allow user defined grips with a layout dim______________________________________END CODE SNIPPET 	

			
// collect all lbeams
	GenBeam gbAll[] = el.genBeam();

// collect reference genBeams
	Point3d ptRef[0];
	if (nRef==0)
		for (int g = 0; g< gbAll.length(); g++)
		{
			if(gbAll[g].myZoneIndex()==0 && gbAll[g].color()!=nExcludeColor)
				ptRef.append(gbAll[g].realBody().extremeVertices(vxModel));
		}
	else
	{
		ptRef.append(el.plEnvelope().vertexPoints(true));
	}

		
// loop zones	
	Point3d ptDimAll[0];
	for (int i = 0; i < nZones.length(); i++)
	{
	// collect genBeams of zone
		GenBeam gb[0];
		for (int g = 0; g< gbAll.length(); g++)
		{
			if(gbAll[g].myZoneIndex()==nZones[i] && gbAll[g].vecX().isParallelTo(vxModel) &&  gbAll[g].color()!=nExcludeColor)
				gb.append(gbAll[g]);
		}
	
	// collect extremes
		Point3d ptExtreme[0];		 
		for (int g = 0; g< gb.length(); g++)
		{
			ptExtreme.append(gb[g].realBody().extremeVertices(vxModel));
			gb[g].realBody().vis(3);
		}
		ptExtreme = Line(_Pt0, vxModel).orderPoints(ptExtreme);
		
		Point3d ptDim[0];
		if (ptExtreme.length()>0)
		{
			ptDim.append(ptExtreme[0]);
			ptDim.append(ptExtreme[ptExtreme.length()-1]);
		}
		
		for (int p = 0; p< ptDim.length(); p++)
		{
			ptDim[p].vis(5);	
			ptDim[p].transformBy(ms2ps);
			ptDim[p].vis(1);	
			
		}
		

		ptDimAll.append(ptDim);
	}

// add ref points and sort it
	if (ptRef.length()>0)
	{
		ptRef = Line(_Pt0,vxModel).orderPoints(ptRef);
		Point3d pt = ptRef[0];
		pt.transformBy(ms2ps);
		ptDimAll.append(pt);
		pt = ptRef[ptRef.length()-1];
		pt.transformBy(ms2ps);
		ptDimAll.append(pt);
		
		// sort vec
		Vector3d vxSort=_XW;
		if (nSort==1) vxSort*=-1;
		ptDimAll= Line(_Pt0,vxSort).orderPoints(ptDimAll);
	}	

// add user grips
	ptDimAll.append(_PtG);

// draw the dim
	if (ptDimAll.length()>1)
	{
		DimLine dl(_Pt0 ,_XW,_YW);
		Dim dim(dl, ptDimAll, "<>","<>", nArDeltaModes[nDimModeHor],nArChainModes[nDimModeHor]); 
		dim.setReadDirection(_YW-_XW);
		dp.draw(dim);
	}		
	
	
	
	


// draw alias, swap alignment of alias in relation of the dim points
	int nAliasSide=1;
	if (ptDimAll.length()>0 && vx.dotProduct(_Pt0-ptDimAll[0])<dEps)
		nAliasSide*=-1;
	dp.draw(sDimAlias,_Pt0,_XW,_YW,nAliasSide,0);
	


#End
#BeginThumbnail

#End
