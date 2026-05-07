#Version 7
#BeginDescription
Version 1.2   16.01.2008   th@hsbCAD.de
    - Variablen "Horizontal" = (links,mitte,rechts), "Vertikal" = "unten,mitte,oben"
    - Variablen H= Höhe "B" = Breite
    - Eigenschaften aus Detailbibilothek abgeleitet
Version 1.1   16.01.2008   th@hsbCAD.de
   - vertikale Staffeln werden ausgeklinkt
   - Lage kann in Detailbibliothek vordefiniert werden
   - TSL wird bei Definition in der Detailbibliothek bei der Elementberechnung
      automatisch eingefügt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropInt nColor(0, 3, T("|Color|"));
	PropDouble dHeight(0, U(1000), T("Height"));
	PropDouble dWidth(1, U(100), T("Width"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	//PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	
// on insert
	if (_bOnInsert)
	{
		// make sure insertion is only done once
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		_Element.append(getElement());	
		_Pt0 = getPoint(T("|Select start point|"));
		_PtG.append(getPoint(T("|Select end point|")));
	}	
//end on insert________________________________________________________________________________


// declare standards and behaviour on dbCreate (build element construction)
	if (_Element.length() < 1 || _PtG.length() < 1 || _bOnElementDeleted)
	{
		eraseInstance();
		return;
	}
	
	
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	
	

		
	
// show start , end
	_Pt0.vis(1);
	_PtG[0].vis(2);
// limit the movement of the grip: only movement along element x-axis	
	_PtG[0] = _PtG[0] - vz * vz.dotProduct(_PtG[0]-_Pt0);		//limits z movement
	_PtG[0] = _PtG[0] - vy * vy.dotProduct(_PtG[0]-_Pt0);		//limits y movement
	
//	collect the beams   +++NOTE: .beam() and .sheet() are expensive (take a lot of computer resources) to execute. Please use with care.
	Beam bm[] = el.beam();
		
// collect the sheets
	//collect of a particular zone
	// Sheet shZn[] = el.sheet(nZn);
	
	// collect all sheets
	//Sheet sh[] = el.sheet(nZn);	

// get new x-vector from grips
	Vector3d vxT = _PtG[0] - _Pt0;
	double dLength = vxT.length();
	if (dLength <= 0)
	{
		eraseInstance();
		return;
	}
	vxT.normalize();


	
// order and filter studs
	Beam bmVertical[0];
	bmVertical= vx.filterBeamsPerpendicularSort(bm);

// align after read map values
	int nAlignVer, nAlignHor;
	
	String sVer = _Map.getString("Vertikal");	
	String sHor = _Map.getString("Horizontal");
	// make sure all characters are capital
	sHor.makeUpper();
	sVer.makeUpper();	
		
	String sArVer[] = {"RECHTS", "MITTE", "LINKS"};		
	String sArHor[] = {"UNTEN", "MITTE", "OBEN"};

	// find values from detail in array
	nAlignVer = sArVer.find(sVer)-1;
	nAlignHor = sArHor.find(sHor)-1;	
	
	// make sure valid values are set
	if (nAlignVer <-1)
		nAlignVer = 1;
	if (nAlignHor<-1)
		nAlignHor= 1;		

// set height and width from map
	String sHeight = _Map.getString("H");
	String sWidth = _Map.getString("B");
	
	if (_bOnDbCreated && _Map.hasString("H"))
		dHeight.set(sHeight.atof());
	if (_bOnDbCreated && _Map.hasString("B"))
		dWidth.set(sWidth.atof());
	
	
	if (dHeight <= 0)
		dHeight.set(U(1000));
	if (dWidth <= 0)
		dWidth.set(el.dBeamWidth());		
		
// create beamcut
	BeamCut bc(_Pt0,vxT,vy,vz, dLength,dHeight, dWidth,1,nAlignVer ,nAlignHor );
	//bc.cuttingBody().vis(6);	
	
// addTool
	bc.addMeToGenBeamsIntersect(bmVertical);	
		
// create something to show the tool
	PLine pl(vy);
	pl.addVertex(_Pt0);
	pl.addVertex(_PtG[0]);	
	pl.addVertex(_PtG[0] + vz * dWidth);
	pl.addVertex(_Pt0 + vz * dWidth);	
	pl.close();
	PlaneProfile ppPl(pl);
	ppPl.vis(3);
			
// create shadow profile from all beams
	PlaneProfile ppShadow(CoordSys(_Pt0, vx,vy,vz));
	for(int i = 0; i < bmVertical.length();i++)
	{
		PlaneProfile pp = bmVertical[i].envelopeBody().shadowProfile(Plane(_Pt0,vy));
		if (ppShadow.area() < U(1)*U(1))
			ppShadow=pp;
		else	
			ppShadow.unionWith(pp);	
		
	}

	ppShadow.intersectWith(ppPl);
	 
	ppShadow.vis(6);
		
// Display
	Display dp(nColor);
	dp.draw(ppShadow);
	
// draw start symbol
	PLine plRect(vy);
	plRect.createRectangle(LineSeg(_Pt0 + (vx + vz) * U(20),_Pt0 - (vx + vz) * U(20)),vx,vz);
	CoordSys csRot;
	csRot.setToRotation(45,vy,_Pt0);
	plRect.transformBy(csRot);
	PlaneProfile ppRect(plRect);
	ppRect.intersectWith(ppShadow);

	dp.draw(ppRect,_kDrawFilled);	
	
	CoordSys csMirr;
	csMirr.setToMirroring(Line(_Pt0 + vz * 0.5 * dWidth, vx));
	plRect.transformBy(csMirr);	
	ppRect = PlaneProfile(plRect);
	ppRect.intersectWith(ppShadow);		
	dp.draw(ppRect,_kDrawFilled);		
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	
	



#End
#BeginThumbnail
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
0H`****`"BBB@`HHHH`__V74_
`

#End
