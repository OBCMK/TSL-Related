#Version 8
#BeginDescription
/// Version 1.10   AL   23.03.2010
/// Hilfsstichbreite ändert sich von 40 auf 60 mm! 

Hinweise:
- Die Geschoßkontur wird automatisch ermittelt. Dabei werden Wände mit einem bestimmten Wandcode gefiltert,
  welche unterhalb des gewählten Deckenelementes liegen. Für eine einwandfreie Funktionalität ist es unbedingt
  notwendig, dass innerhalb einer Etagengruppe nur eine Außenkontur gezeichnet wird - ungültig wäre z.B. das Zeichnen
  zweier Reihenhäuser oder eines Hauses und einer Garage in einer Gruppe.
- dieses TSL verwendet folgende TSL's
    * LUX-T-LattenAnschluss
    * LUX-T-AnschlussStahlträger
    * LUX-Balkonausklinkung







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Diese TSL fügt eine Geschossverschraubung einschließlich der Deckenbalkenaussparung ein
/// Betroffene Bauteile werden automatisch geteilt, bzw. ausgeblattet. Die Lage kann über den
/// Griff beeinflußt werden.
/// </summary>

/// History
/// Version 1.9   AL   03.03.2010
/// Vorgaben Deckenbalkenhöhe auf 24 geä.
/// Version 1.8   th@hsbCAD.de   04.02.2010
/// Ausrichtung 
/// Version 1.7   th@hsbCAD.de   29.01.2010
/// Füllholzausrichtung unabhängig von Balkonseite und Art der Richtungsbestimmung
/// Lattungen korrigiert
/// Version 1.6   th@hsbCAD.de   22.01.2010
/// Ausrichtung korrigiert
/// Version 1.5   th@hsbCAD.de   14.08.2008
///    - bugFix Zeichnungsrichtung
/// Version 1.4   th@hsbCAD.de   14.08.2008
///    - Balken des Elementes werden auf Balkonkontur gefiltert
///    - bugFixes
///    - Platten Zone 1
///    - Füllhözer Abstand = 80mm
/// Version 1.3   th@hsbCAD.de   14.08.2008
/// Version 1.2   th@hsbCAD.de   13.08.2008
///    - Vorschau ergänzt
///    - Latten
/// Version 1.1   th@hsbCAD.de   08.08.2008
///    - Randbalken bei 'über Erker' ergänzt
/// Version 1.0   th@hsbCAD.de   08.08.2008
///    - erzeugt einen Balkon aus einer Polylinie und zugeordneten Dachelementen
/// 
/// Hinweise:
/// - Die Geschoßkontur wird automatisch ermittelt. Dabei werden Wände mit einem bestimmten Wandcode gefiltert,
///   welche unterhalb des gewählten Deckenelementes liegen. Für eine einwandfreie Funktionalität ist es unbedingt
///   notwendig, dass innerhalb einer Etagengruppe nur eine Außenkontur gezeichnet wird - ungültig wäre z.B. das Zeichnen
///   zweier Reihenhäuser oder eines Hauses und einer Garage in einer Gruppe.
/// - dieses TSL verwendet folgende TSL's
///     * LUX-T-LattenAnschluss
///     * LUX-T-AnschlussStahlträger
///     * LUX-Balkonausklinkung




// basics and prop
	U(1,"mm");
	double dEps = U(.01);
	String sNameBeam[] = {"Balkonstich","Balkonhilfsstich"};

	String sArType[] = {"frei auskragend", "mit Abdichtung (vormals über Erker)"};
	PropString sType (0, sArType, T("|Type|"));
	PropDouble dHeightMain(0,U(240),T("|Height|") + " " + sNameBeam[0]);
	PropDouble dWidthMain(1,U(100),"   " + T("|Width|"));	
	PropDouble dDistributionMain(2,U(740),"   " + T("|Distribution offset|"));	
	PropString sMatMain(1,"DUO_NH", "   " + T("|Material|"));		
	PropDouble dHeightSecondary(3,U(240),T("|Height|") + " " + sNameBeam[1]);
	PropDouble dWidthSecondary(4,U(60),"   " + T("|Width|") + " ");		
	PropDouble dDistributionSecondary(5,U(420),"   " + T("|Distribution offset|")+" ");	
	PropString sMatSecondary(2,"S10_NH", "   " + T("|Material|") + " ");
	PropDouble dHeightBlocking(6,U(240),T("|Height|") + " " + T("|blocking beam|"));
	PropDouble dWidthBlocking(7,U(80),"   " + T("|Width|") + "  ");		
	PropString sMatBlocking(3,"S10_NH", "   " + T("|Material|") + "  ");
	PropDouble dHeightBorder(8,U(240),T("|Height|") + " " + "Randbalken");
	PropDouble dWidthBorder(9,U(100),"   " + T("|Width|") + "   ");		
	PropString sMatBorder(4,"S10_NH", "   " + T("|Material|") + "   ");
	PropDouble dHeightLath(10,U(60),T("|Height|") + " " + T("|Lath|"));
	PropDouble dWidthLath(11,U(40),"   " + T("|Width|") + "    ");		
	PropString sMatLath(5,"S10_NH", "   " + T("|Material|") + "    ");

	PropString sDimStyles(6,_DimStyles, T("|Dimstyle|"));	
	
	String sMatBeam[] = {sMatMain,sMatSecondary};
	int nColorBeam[] = {32,32};
	
	int nDebug = 0;
	
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		
		EntPLine pl = getEntPLine();
		_Entity.append(pl);
	
		_Pt0 = getPoint(T("|Select insertion point|"));
		
		PrPoint ssP("\n" + T("|Select second point (defines distribution direction)|"),_Pt0); 
		Point3d ptNext[0];
		while(ptNext.length()<1)
			if (ssP.go()==_kOk)  // do the actual query
				ptNext.append(ssP.value());
		
		if (ptNext.length()<1)
			eraseInstance();
		else
		{
			Vector3d vx = ptNext[0]-_Pt0;
			vx.normalize();
			_Map.setVector3d("vx", vx);	
		}	
		
		PrEntity ssE(T("|Select floor elements|"), ElementRoof());
		if (ssE.go())
			_Element = ssE.elementSet();
		if (_Element.length()>0)
			_Pt0.setZ(_Element[0].ptOrg().Z());			
		setExecutionLoops(2);
		return;	
	}// end on insert_______________________________________________________________________________________________

// type
	int nType = sArType.find(sType,0);


// add triggers
	String sTrigger[] = {T("|Add Main Beam|"), T("|Remove Main Beam|"), "______________", T("|Generate Construction|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// get the contour from entity	
	PLine pl;	
	for (int i=0; i<_Entity.length(); i++) 
	{
		EntPLine epl = (EntPLine)_Entity[i];
		if (epl.bIsValid())
		{
			pl = epl.getPLine();
			setDependencyOnEntity(_Entity[i]);	
		}
	}
	
// err
	if (pl.vertexPoints(TRUE).length()<3)
	{
		reportNotice("\n"+T("|Invalid pline, tool will be deleted|"));
		eraseInstance();
		return;	
	}	
	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el[0];
	el = _Element;
	_Pt0.setZ(el[0].ptOrg().Z());
	Plane pnBalcony(_Pt0,_ZW);
	pl.projectPointsToPlane(pnBalcony,_ZW);

	Vector3d vx,vy,vz;	
	vx = _Map.getVector3d("vx");
	vy = vx.crossProduct(-_ZW);
	vz = _ZW;


// test if balcony is left or right of vy, vy should always point to outside
	Point3d ptBalcony[]=pl.vertexPoints(true);
	Point3d ptElement[0];
	PlaneProfile ppAllEl;
	for (int e=0;e<el.length();e++)
	{
		ptElement.append(el[e].plEnvelope().vertexPoints(true));
		if (ppAllEl.area()>pow(dEps,2))
			ppAllEl = PlaneProfile(el[e].plEnvelope());
		else
			ppAllEl.unionWith(PlaneProfile (el[e].plEnvelope()));	
	}
	ppAllEl.vis(1);
	ptBalcony = Line(_Pt0,vy).orderPoints(ptBalcony);	
	ptElement= Line(_Pt0,-vy).orderPoints(ptElement);	
	if (ptBalcony.length()>0 && ptElement.length()>0)
	{
		Point3d ptThis=ptBalcony[0];
		// find a vertex of the balcony which is not inside the element contour
		for (int i=0;i<ptBalcony.length();i++)
		{
			if (ppAllEl.pointInProfile(ptBalcony[i])==_kPointOutsideProfile)
			{
				ptThis = ptBalcony[i];
				break;	
			}	
			
		}
		
		ptThis.vis(6);
		if (el[0].vecX().dotProduct(ptThis-ptElement[0])>dEps)
		{
			vx*=-1;
			vy*=-1;
		}		
	}	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

// flag construction mode
	int bGenerateConstruction;

// trigger0: add main beam 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Point3d ptNew = getPoint(T("|Select Point on Axis|"));
		Point3d ptAllGrips[0];
		ptAllGrips.append(_PtG);
		int bAdd=true;
		for (int p=0;p<ptAllGrips.length();p++)
			if (abs(vx.dotProduct(ptNew-ptAllGrips[p]))<dWidthMain)
				bAdd=false;
		if (bAdd)
			_PtG.append(ptNew);	
	}
// trigger1: remove main beam 
	else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		Point3d ptRemove = getPoint(T("|Select a point closed to the removal point|"));
		int nClosest=-1;
		double dDist = U(10000);
		for (int p=0;p<_PtG.length();p++)
		{
			if (abs(vx.dotProduct(ptRemove -_PtG[p]))<dDist)
			{
				dDist = abs(vx.dotProduct(ptRemove -_PtG[p]));
				nClosest=p;
			}
		}
		_PtG.removeAt(nClosest);
	}	
// trigger3: generate construction
	else if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{
		bGenerateConstruction=true;
	}
	
// the balcony contour
	PlaneProfile ppBalcony(CoordSys(_Pt0,vx,vy,vz));
	ppBalcony.joinRing(pl,_kAdd);

// collect beams
	Beam bmAll[0];
	for (int e=0;e<el .length();e++)
		bmAll.append(el[e].beam());
		
// filter beams inside balcony contour
	Beam bmBalcony[0];
	ppBalcony.shrink(-U(1));
	for (int b=0;b<bmAll.length();b++)
	{
		PlaneProfile ppBm = bmAll[b].envelopeBody().shadowProfile(pnBalcony);
		ppBm.intersectWith(ppBalcony);
		if (ppBm.area() > U(1)*U(1))		
			bmBalcony.append(bmAll[b]);
	}
	ppBalcony.shrink(U(1));
	Beam bmX[0];
	bmX = 	vy.filterBeamsPerpendicularSort(bmBalcony);
	for (int e=0;e<bmX.length();e++)
		;//bmX[e].realBody().vis(3);	

		
// declare wall offset
	double dWallOffset = U(80);

// the ref point from the bottom zone
	Point3d ptRef = el[0].zone(-5).ptOrg();
	ptRef.vis(2);

// find all wall elements interfering
	String sExtCode[] = {"A","B","C","D","E","F","G","H"};
	Group grElements [] = Group().allElementGroups();
	Element elSF[0];
	for (int e=0;e<grElements .length();e++)
	{
		Element elGr = grElements[e].elementLinked();
		if (elGr.bIsKindOf(ElementWallSF()))
		{
			//elGr.plOutlineWall().vis(e);
			LineSeg ls = PlaneProfile(elGr.plEnvelope()).extentInDir(elGr.vecX());
			Point3d pt[0];
			pt.append(ls.ptStart());
			pt.append(ls.ptEnd());
			pt = Line(_Pt0,elGr.vecY()).orderPoints(pt);
			double dDistBottom, dDistTop;
			dDistBottom = elGr.vecY().dotProduct(pt[0]-ptRef);
			dDistTop = elGr.vecY().dotProduct(pt[1]-ptRef);
			if (dDistBottom < 0 && dDistTop>-U(10) && 
				(sExtCode.find(elGr.code())>-1 ))//&& elGr.vecX().isParallelTo(vy)          +el.dBeamWidth()
			{
				elSF.append(elGr);
				//double d = (elGr.dPosZOutlineFront()-elGr.dPosZOutlineBack())/2;
				//if (dWallOffset<=0 || dWallOffset>d)
				//	dWallOffset=d;
				//ls.vis(e);
			}
		}
	}

// get all elements of floor
	PLine plMax;
	PlaneProfile ppFloor(CoordSys(_Pt0,vx,vy,vz)), ppOutsideWalls(CoordSys(_Pt0,vx,vy,vz));
	if (elSF.length()>0)
	{
		Group grFloor = elSF[0].elementGroup().namePart(0)+"\\" + elSF[0].elementGroup().namePart(1);	
		Entity ents[0];
		ents = grFloor.collectEntities(false,ElementWallSF(), _kModelSpace);
		for (int e=0;e<ents .length();e++)
		{
			ElementWallSF elFloor = (ElementWallSF)ents[e];
			if (elFloor.bIsValid() && sExtCode.find(elFloor.code())>-1)
			{
				PLine plWall=elFloor.plOutlineWall();
				plWall.projectPointsToPlane(Plane(_Pt0,vz),vz);
				//plWall.vis(1);
				if (ppFloor.area() < U(1)*U(1))
					ppFloor = PlaneProfile (plWall);
				else
					ppFloor.unionWith(PlaneProfile (plWall));
			}				
		}
		ppOutsideWalls=ppFloor;
		//ppFloor.vis(2);
		
		// get biggest ring of floor
		PLine plAllRings[] = ppFloor.allRings();
		int bIsOpening[]= ppFloor.ringIsOpening();
		double dMax;
		for (int i = 0; i < plAllRings.length(); i++)	
		{
			if (plAllRings[i].area()>dMax && !bIsOpening[i])
			{
				plMax = plAllRings[i];
				dMax = plMax.area();			
			}	
		}
		ppFloor = PlaneProfile(plMax);	
		// offset by half elementwidth
		ppFloor.shrink(dWallOffset);
		ppFloor.vis(6);
	}	
	PLine plOutsideMax = plMax;
	
// verify detected contour
	if (ppFloor.area() < U(1)*U(1))
	{
		reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("|The floor outline could not be detected.|") + "\n" + 
			T("|Ensure a closed outline wall contour.|") + "\n" + 
			T("|Tool will be deleted.|") + "\n" +
			"*****************************************************************");
		eraseInstance();
		return;
	}	

// preview dim
	Display dp(3);
	DimLine dl(_Pt0,vx,vy);
	Point3d ptDim[0];
	ptDim.append(dl.collectDimPoints(pl,_kLeftAndRight));
	for (int p=0;p<_PtG.length();p++)
	{
		ptDim.append(_PtG[p]-vx*.5*dWidthMain);
		ptDim.append(_PtG[p]+vx*.5*dWidthMain);
	}
	Dim dim(dl,ptDim,"<>","<>",_kDimPerp,_kDimNone);
	dim.setReadDirection(_YW-_XW);
	dp.draw(dim);
		
// get intersection with selected pline
	PlaneProfile pp(CoordSys(_Pt0,vx,vy,vz));
	pp.joinRing(pl,_kAdd);
	PlaneProfile ppSecondary(CoordSys(_Pt0,vx,vy,vz));
	ppSecondary = ppFloor;
	pp.vis(1);
	ppSecondary.intersectWith(pp);	
	//ppSecondary.vis(2);

// redefine plMax, get biggest ring 
	PLine plAllRings[]= ppSecondary.allRings();
	int bIsOpening[]= ppSecondary.ringIsOpening();
	double dMax=0;
	for (int i = 0; i < plAllRings.length(); i++)	
	{
		if (plAllRings[i].area()>dMax && !bIsOpening[i])
		{
			plMax = plAllRings[i];
			dMax = plMax.area();			
		}	
	}
	plMax.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);

// find the verteces where blockings need to be placed
// get intersection with outside walls
	ppOutsideWalls.intersectWith(ppSecondary);
	//ppOutsideWalls.shrink(dWallOffset);
	ppOutsideWalls.vis(211);
	Point3d ptBlocking[0];
		
	// assuming this planeprofile has only one ring
	PLine plOutsideRings[0], plOutsideRing;
	plOutsideRings=ppOutsideWalls.allRings();
	if (plOutsideRings.length() >0)
	{
		plOutsideRing=plOutsideRings[0];
		plOutsideRing.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		Point3d pt[] = plOutsideRing.vertexPoints(true);
		for (int i = 0; i < pt.length(); i++)
			if (plMax.isOn(pt[i]))
				ptBlocking.append(pt[i]);
	}
	ptBlocking=Line(_Pt0,vx).orderPoints(ptBlocking);
	// remove first and last if on same x-location
	if (ptBlocking.length()>1)// first
		if (vx.dotProduct(ptBlocking[0]-ptBlocking[1]) < U(0.01))
			ptBlocking.removeAt(0);	
	if (ptBlocking.length()>1)// last
		if (vx.dotProduct(ptBlocking[ptBlocking.length()-1]-ptBlocking[ptBlocking.length()-2]) < U(0.01))
			ptBlocking.removeAt(ptBlocking.length()-1);	
	// project blocking points to contour		
	for (int i = 0; i < ptBlocking.length(); i++)
	{
		ptBlocking[i] = ppFloor.closestPointTo(ptBlocking[i]);
		//ptBlocking[i].vis(i);
	}
		
// analyze contour
	pl.projectPointsToPlane(Plane (_Pt0,_ZW), _ZW); 
	Point3d ptMid, ptPl[0];
	LineSeg ls = pp.extentInDir(vx);
	ptMid = ls.ptMid();																	ptMid.vis(3);
	double dMaxWidth = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
		


// collect all cutting line segs of the pline
	ptPl = pl.vertexPoints(false);
	LineSeg lsCuts[0];
	for (int i = 0; i < ptPl.length()-1; i++)	
	{
		LineSeg lsCut(ptPl[i],ptPl[i+1]);
		if (!Vector3d(ptPl[i]-ptPl[i+1]).isParallelTo(vy))	
			lsCuts.append(lsCut);	
	}
	ptPl = Line(ptMid,vx).orderPoints(ptPl);

// collect all cutting line segs of the plMax / floor pline
	Point3d ptPl1[] = plMax.vertexPoints(false);
	LineSeg lsCuts1[0];
	for (int i = 0; i < ptPl1.length()-1; i++)	
	{
		LineSeg lsCut(ptPl1[i],ptPl1[i+1]);
		if (!Vector3d(ptPl1[i]-ptPl1[i+1]).isParallelTo(vy))	
			lsCuts1.append(lsCut);	
	}
	ptPl1 = Line(ptMid,vx).orderPoints(ptPl1);
	
// distibute main beams
	int nNum = (dMaxWidth-dWidthMain)/dDistributionMain+1;
	double dOffset = (dMaxWidth-dWidthMain)/nNum;
	Point3d ptRefPl = ptMid-vx * .5*(dMaxWidth-dWidthMain);
	Point3d ptMain[0];
	if(_bOnDbCreated) //|| _bOnRecalc
	{
		_PtG.setLength(0);	
		for (int i = 0; i < nNum+1; i++)
		{
			_PtG.append(ptRefPl);
			ptRefPl.transformBy(vx*dOffset);	
		}
		Point3d ptGrips[] = _Map.getPoint3dArray("userGrips");
		for (int i = 0; i < ptGrips.length(); i++)
			_PtG.append(ptGrips[i]);
		setExecutionLoops(2);	
	}
	
	LineSeg lsOutsideWalls = ppOutsideWalls.extentInDir(vx);
	lsOutsideWalls .vis(1);
	for (int i = 0; i < _PtG.length(); i++)
	{
		_PtG[i] = _PtG[i]- vy*vy.dotProduct(_PtG[i]-lsOutsideWalls.ptMid());
		ptMain.append(_PtG[i]);//ptRefPl);
		//ptRefPl .vis(i);
		
	//{
			
			
		//}
		//ptRefPl.transformBy(vx*dOffset);	
	}
	ptMain = Line(_Pt0,vx).orderPoints(ptMain);	
	
// distibute secondary beams	
	Point3d ptSecondary[0];
	for (int i = 0; i < ptMain.length()-1; i++)
	{
		double dMaxWidth1 = abs(vx.dotProduct(ptMain[i+1]-ptMain[i]));
		int nNum1 = dMaxWidth1/dDistributionSecondary+1;
		double dOffset1 = (dMaxWidth1)/nNum1;
		Point3d ptRefPl = ptMain[i] + vx * dOffset1;
		for (int i = 0; i < nNum1-1; i++)
		{
			ptSecondary.append(ptRefPl);
			ptRefPl.vis(2);
			ptRefPl.transformBy(vx*dOffset1);	
		}
	}	

// generate sheets ________________________________________________________________________________________________________
// ______________________________________________________________________________________________________________________
// for type 1: mit Abdichtung (vormals über Erker)
	if (nType == 1)
	{
		double dL, dW, dH;
		dL = U(5000);
		dW = U(2550);
		dH = el[0].zone(1).dH();
		String sMat = el[0].zone(1).material();
		// collect sheets of zone 1
		PlaneProfile ppSh;
		Sheet sh[0];
		for(int e=0;e<el.length();e++)
			sh.append(el[e].sheet(1));	
		for(int s=0;s<sh.length();s++)
		{
			if (ppSh.area() < U(1)*U(1))
				ppSh = PlaneProfile(sh[s].plEnvelope());
			else
				ppSh.unionWith(PlaneProfile(sh[s].plEnvelope()));
		}
		PlaneProfile ppNewShape(CoordSys(_Pt0,vx,vy,vz));
		ppNewShape=ppBalcony;
		ppNewShape.transformBy(-vy*U(50));
		double dZ = vz.dotProduct(ppSh.coordSys().ptOrg()-ppNewShape.coordSys().ptOrg());
		ppNewShape.subtractProfile(ppSh);	
		ppNewShape.transformBy(el[0].vecZ()*vz.dotProduct(ppSh.coordSys().ptOrg()-ppNewShape.coordSys().ptOrg()));
		ppNewShape.vis(2);
		LineSeg lsNew = ppNewShape.extentInDir(vx);
		
		double dXMax,dYMax;
		dXMax = abs(vx.dotProduct(lsNew.ptStart()-lsNew.ptEnd()));
		dYMax = abs(vy.dotProduct(lsNew.ptStart()-lsNew.ptEnd()));
		
		int nXNum,nYNum;
		nXNum = dXMax/dL+1;
		nYNum = dYMax/dW+1;	
		
		//default pline
		PLine plRec(vz);
		plRec.createRectangle(LineSeg(lsNew.ptEnd(),lsNew.ptEnd()-vx*dL-vy*dW),vx,vy);
		plRec.vis(81);	

		for (int j=0;j<nYNum;j++)
		{		
			for (int i=0;i<nXNum;i++)
			{
				PlaneProfile ppNewSh(plRec);
				ppNewSh.intersectWith(ppNewShape);
				if (bGenerateConstruction)
				{
					Sheet shNew;
					shNew.dbCreate(ppNewSh, dH,1);
					shNew.setMaterial(sMat);
					shNew.setColor(el[0].zone(1).color());
					shNew.assignToElementGroup(el[0], TRUE,1,'Z');
				}
				ppNewSh.vis(40);
				plRec.transformBy(-vx*dL);		
			}	
			plRec.transformBy(vx*dL*nXNum);
			plRec.transformBy(-vy*dW);	
		}			
	}

	
// generate beams________________________________________________________________________________________________________
// ______________________________________________________________________________________________________________________
	Beam bmMain[0], bmSecondary[0], bmMainSec[0], bmOuterBorder[0];
	Body bdOuterBorder[0];
	
// create bordering beam for type 1: mit Abdichtung (vormals über Erker)
	if (nType == 1)
	{
		for (int i = 0; i < lsCuts.length(); i++)	
		{
			LineSeg ls = lsCuts[i];						if (_bOnDebug){ls.transformBy(_ZW*U(1300)); ls.vis(i);ls.transformBy(-_ZW*U(1300));}
			Vector3d vxLs = ls.ptStart()-ls.ptEnd();
			double dL,dW,dH;
			dL = vxLs.length();
			dW = dWidthBorder;
			dH = dHeightBorder;
			if (vx.dotProduct(vxLs)<0)
				vxLs*=-1;
			vxLs.normalize();
			if (ppFloor.pointInProfile(ls.ptMid())==_kPointOutsideProfile && !vxLs.isParallelTo(vy) &&
				dL>0 && dH>0 && dW>0)
			{
				if (bGenerateConstruction)
				{					
					Beam bmNew;
					bmNew.dbCreate(ls.ptMid(), vxLs,vxLs.crossProduct(-vz),vz,dL,dW,dH,0,-1,1);
					bmNew.setMaterial(sMatBorder);
					bmNew.setName("Randbalken");
					bmNew.setColor(32);
					bmNew.assignToElementGroup(el[0],TRUE,0,'Z');
					bmOuterBorder.append(bmNew);
				}
				else
				{
					Body bd(ls.ptMid(), vxLs,vxLs.crossProduct(-vz),vz,dL,dW,dH,0,-1,1);
					bdOuterBorder.append(bd);
					dp.color(33);
					dp.draw(bd);	
				}	
			}					
		}// next i
	}// end bordering beam of type 1
	

	// initialize varias for main
	LineSeg ls2Use[0];
	Point3d pt2Use[0];
	ls2Use = lsCuts;
	pt2Use = ptMain;
	PLine pl2Use = pl;
	double dWidthBlockingUse, dHeightBlockingUse;
	dWidthBlockingUse = dWidthMain;
	dHeightBlockingUse= dHeightMain;

	// beam collectors
	PlaneProfile ppM;
	for (int k = 0; k < 2; k++)
	{		
		for (int i = 0; i < pt2Use.length(); i++)
		{
			// collect cuts
			Point3d ptInt[0],ptTmp[0];
			int nSide[0];
			int n=-1; // left side of the beam
			// loop left and right
			for (int s = 0; s < 2; s++)
			{
				ptTmp = pl2Use.intersectPoints(Plane(pt2Use[i]+ n*.5*vx*dWidthMain, vx));
				// append all intersection points and it's source side
				for (int j = 0; j < ptTmp.length(); j++)
				{
					ptInt.append(ptTmp[j]);	
					nSide.append(n);
				}
				// right side of the beam
				n=1; 
			}
		
			Cut ctStart[0], ctEnd[0];
			Vector3d vxStart[0], vxEnd[0]; // collect alligned distribution vectors to determine doublecuts or double single cuts
			Vector3d vyStart[0], vyEnd[0]; // collect normals to avoid cuts with same normal		
			for (int j = 0; j < ptInt.length(); j++)
				for (int p = 0; p < ls2Use.length(); p++)
				{
					// get pline from lineseg
					PLine plCut(ls2Use[p].ptStart(),ls2Use[p].ptEnd());
					if (plCut.isOn(ptInt[j]))
					{
						// get vecs of cut
						Vector3d vxCut = ls2Use[p].ptEnd()-ls2Use[p].ptStart();	vxCut.normalize();
						vxCut.vis(ls2Use[p].ptMid(),1);	
						Vector3d vyCut = vxCut.crossProduct(-_ZW);
						// test inside/outside, flip normal of cut
						if (PlaneProfile(pl).pointInProfile(ls2Use[p].ptMid()+vyCut*U(1))==_kPointInProfile)
							vyCut *=-1;
						
						// determine side of cut (start/end of beam)
						// on start
						if (vyCut.dotProduct(vy)<0)
						{
							int bNormalFound;
							for (int v = 0; v < vyStart.length(); v++)
								if (vyStart[v].isCodirectionalTo(vyCut))
									bNormalFound=true;
							if(!bNormalFound)	
							{
								ctStart.append(Cut(ls2Use[p].ptMid(),vyCut));			vyCut.vis(ls2Use[p].ptMid(),2);
								// collect flipped/unflipped distribution vector to determine doublecuts or double single cuts
								vxStart.append(nSide[j]*vx);
								vyStart.append(vyCut);
							}
						}
						// on end
						else
						{
							int bNormalFound;
							for (int v = 0; v < vyEnd.length(); v++)
								if (vyEnd[v].isCodirectionalTo(vyCut))
									bNormalFound=true;
							if(!bNormalFound)
							{						
								ctEnd.append(Cut(ls2Use[p].ptMid(),vyCut));				vyCut.vis(ls2Use[p].ptMid(),20);
								// collect flipped/unflipped distribution vector to determine doublecuts or double single cuts
								vxEnd.append(nSide[j]*vx);							
								vyEnd.append(vyCut);
							}								
						}					
					}
				}
			// next j
			
			// project the pt2Use to the start side of the pline
			Point3d ptBm = pt2Use[i];
			Point3d ptBmPl[] = pl2Use.intersectPoints(Plane(ptBm,vx));
			if (ptBmPl.length() >0)	ptBm = ptBmPl[0];
			
			Beam bm;
			Body bd;
			if (dWidthBlockingUse>0 && dHeightBlockingUse>0)
			{
				double dL,dW,dH;
				dL = U(300);
				dW = dWidthBlockingUse;
				dH = dHeightBlockingUse;
				if (dL<=0 || dH<=0 || dW<=0)
					continue;

				if (bGenerateConstruction)
				{
					bm.dbCreate(ptBm,vy, -vx, vz,dL, dW, dH,1,0,-1);
					bm.assignToElementGroup(el[0],TRUE,0,'Z');
					if (k==0)
						bmMain.append(bm);
					else if (k==1)
						bmSecondary.append(bm);	
					bmMainSec.append(bm);						
					bm.setMaterial(sMatBeam[k]);
					bm.setName(sNameBeam[k]);
					bm.setColor(nColorBeam[k]);
				
					// cut first side
					int nQtyCuts = ctStart.length();
					if (nQtyCuts>1)
					{
						// check cut type
						double d1 = vxStart[0].dotProduct(vyStart[0]);
						double d2 = vxStart[vxStart.length()-1].dotProduct(vyStart[vyStart.length()-1]);	
						if (d1<0 && d2<0)		
							bm.addToolStatic(DoubleCut(ctStart[0], ctStart[nQtyCuts-1]),1);
						else
						{
							bm.addToolStatic(ctStart[0],1);
							bm.addToolStatic(ctStart[nQtyCuts-1],0);
						}
					}
					else if (nQtyCuts==1)
						bm.addToolStatic(ctStart[nQtyCuts-1],1);
					
					// cut other side
					nQtyCuts = ctEnd.length();
					if (nQtyCuts>1)
					{
						// check cut type
						double d1 = vxEnd[0].dotProduct(vyEnd[0]);
						double d2 = vxEnd[vxEnd.length()-1].dotProduct(vyEnd[vyEnd.length()-1]);	
						if (d1<0 && d2<0)		
							bm.addToolStatic(DoubleCut(ctEnd[0], ctEnd[nQtyCuts-1]),1);
						else
						{
							bm.addToolStatic(ctEnd[0],1);
							bm.addToolStatic(ctEnd[nQtyCuts-1],0);
						}
					}
					else if (nQtyCuts==1)
						bm.addToolStatic(ctEnd[0],1);	
				}// end if bGenerateConstruction	
				else
				{

					if (ptBmPl.length()>1)
					{
						dL = Vector3d(ptBmPl[0]-ptBmPl[1]).length();
						ptBm =( ptBmPl[0]+ptBmPl[1])/2;	
					}
					bd = Body(ptBm,vy, -vx, vz,dL, dW, dH,0,0,-1);
					dp.color(33);
					dp.draw(bd);	
				}
					
			// collect shadow
				PlaneProfile ppNew;
				if (bGenerateConstruction)
					ppNew = bm.realBody().shadowProfile(Plane(_Pt0,_ZW));
				else
					ppNew = bd.shadowProfile(Plane(_Pt0,_ZW));
				if (ppM.area() < U(1)*U(1))
					ppM= ppNew ;
				else
					ppM.unionWith(ppNew);	
		
			}// end if valid section values	
		}// next i	
		
		// initialize varias for secondary
		if (nType==0)
		{
			ls2Use = lsCuts1;
			pl2Use = plMax;
		}
		pt2Use = ptSecondary;	
		dWidthBlockingUse = dWidthSecondary;
		dHeightBlockingUse= dHeightSecondary;			
	}// next k	


// create blockings	
	PlaneProfile ppB;
	Beam bmBlock[0];
	Body bdBlock[0];
	
	// create rough blockings
	for (int i = 0; i < ptBlocking.length()-1; i++)	
	{
		ptBlocking[i].vis(i);	
		// get vecs of blocking
		Vector3d vxBlock = ptBlocking[i+1]-ptBlocking[i];	
		
		double dL,dW,dH;
		dL = vxBlock.length();
		dW = dWidthBlocking;
		dH = dHeightBlocking;
		if (dL<=0 || dH<=0 || dW<=0)
			continue;			
			 
		vxBlock .normalize();
		vxBlock .vis((ptBlocking[i+1]+ptBlocking[i])/2,1);	
		Vector3d vyBlock = vxBlock.crossProduct(-_ZW);
		
		// test inside/outside, flip normal of blocking
		if (PlaneProfile(pl).pointInProfile((ptBlocking[i+1]+ptBlocking[i])/2+vyBlock*U(1))==_kPointInProfile)
			vyBlock *=-1;
		vyBlock .vis((ptBlocking[i+1]+ptBlocking[i])/2,3);		
		if (bGenerateConstruction)
		{
			Beam bm;
			bm.dbCreate(ptBlocking[i], vxBlock, vyBlock, _ZW, dL, dW, dH,1,1,-1 );
			bm.assignToElementGroup(el[0],TRUE,0,'Z');
			bm.setColor(25);
			bmBlock.append(bm);	
		}	
		else
		{
			Body bd(ptBlocking[i], vxBlock, vyBlock, _ZW, dL, dW, dH,1,1,-1 );
			dp.color(61);
			dp.draw(bd);
			bdBlock.append(bd);
		}				
	}



if (!bGenerateConstruction)
	return;
	
		
// append mitre cuts and stretch verticals, also collect resulting shadow
	for (int i = 0; i < bmBlock.length()-1; i++)
	{
		Vector3d vx0,vx1, vy0, vy1;
		vx0 = bmBlock[i].vecX();
		vx1 = bmBlock[i+1].vecX();
		vy0 = bmBlock[i].vecY();
		vy1 = bmBlock[i+1].vecY();
		
		// mitre
		if 	(!vx0.isPerpendicularTo(vx1))
		{
			Point3d ptCut = ptBlocking[i+1];
			Cut ct(ptCut,(vy0+vy1).crossProduct(_ZW));	
			bmBlock[i].addToolStatic(ct,1);
			Cut ct1(ptCut,(vy0+vy1).crossProduct(-_ZW));	
			bmBlock[i+1].addToolStatic(ct1,1);				
		}
		else
		{
			// stretch all vy alligned beams to next
			if (vx0.isParallelTo(vy))
				bmBlock[i].stretchDynamicTo(bmBlock[i+1]);	
			else if (vx1.isParallelTo(vy))
				bmBlock[i+1].stretchDynamicTo(bmBlock[i]);						
		}
		
		// collect shadow
		if (!vx0.isPerpendicularTo(vx))
		{
			PlaneProfile ppBlock = bmBlock[i].realBody().shadowProfile(pnBalcony);
			if (ppB.area() < U(1)*U(1))
				ppB = ppBlock;
			else
				ppB.unionWith(ppBlock);
		}	
		if (i== bmBlock.length()-2 && !vx1.isPerpendicularTo(vx))
		{
			PlaneProfile ppBlock = bmBlock[i+1].realBody().shadowProfile(pnBalcony);
			if (ppB.area() < U(1)*U(1))
				ppB = ppBlock;
			else
				ppB.unionWith(ppBlock);
		}			
	}
	
// collect block shadow if only one block generated
	if (bmBlock.length()==1)
		ppB = bmBlock[0].realBody().shadowProfile(Plane(_Pt0,_ZW));
				
	//ppM.vis(5);
	//ppB.vis(4);
	
// collect split points from intersectings linesegs
	ppB.intersectWith(ppM);
	ppB.vis(4);
	PLine plInt[] = ppB.allRings();
	PlaneProfile ppInt; // collect all intersecting pp's to determine later on if  the average of 2 split points would lay within = invalid
	Point3d ptSplit[0];
	int bIsOp[] = ppB.ringIsOpening();
	for (int p = 0; p<plInt.length();p++)
		if (!bIsOp[p])
		{
			
			if (ppInt.area() < U(1)*U(1))
				ppInt = PlaneProfile(plInt[p]);
			else
				ppInt.unionWith(PlaneProfile(plInt[p]));
			LineSeg ls = PlaneProfile(plInt[p]).extentInDir(vx);
			ls.vis(2);
			ptSplit.append(ls.ptStart());
			ptSplit.append(ls.ptEnd());
		}
	//ptSplit=Line(_Pt0,vx).orderPoints(ptSplit);	
	//ppInt.vis(211);	

	// filter split points for each non vertical beam
	Beam bmBlocks2Stretch[0];
	for (int i = 0; i < bmBlock.length(); i++)
	{
		//reportNotice ("\n   split No. " + i);	
		Point3d ptSplitBlock[0];
		ptSplitBlock.append(bmBlock[i].ptCen()-bmBlock[i].vecX() * .5*bmBlock[i].solidLength());
		ptSplitBlock.append(bmBlock[i].ptCen()+bmBlock[i].vecX() * .5*bmBlock[i].solidLength());			
		if (!bmBlock[i].vecX().isPerpendicularTo(vx))
		{
			PlaneProfile ppBlock = bmBlock[i].realBody().shadowProfile(pnBalcony);
			ppBlock.vis(1);
			for (int p = 0; p<ptSplit.length()-1;p++)
			{
				if (ppBlock.pointInProfile((ptSplit[p]+ptSplit[p+1])/2) != _kPointOutsideProfile)
					ptSplitBlock.append(ptSplit[p]);
			}
		}
		Beam bmNew;
		bmNew = bmBlock[i];
		ptSplitBlock = Line(_Pt0,bmBlock[i].vecX()).orderPoints(ptSplitBlock);
		
for (int p = 0; p<ptSplitBlock.length();p++)
	Point3d (ptSplitBlock[p]-_XW * U(300)).vis(p);		
		
		for (int p = 0; p<ptSplitBlock.length()-1;p++)
		{
		
			Vector3d vxBm = bmNew.vecX();
			double dP1P2 = vxBm.dotProduct(ptSplitBlock[p]-ptSplitBlock[p+1]);
			
			int bDoSplit = true;
		// check if split mid point is within splitting entity
			Point3d ptTestMid =  (ptSplitBlock[p]+ptSplitBlock[p+1])/2;
			if (ppInt.pointInProfile(ptTestMid) != _kPointInProfile)
			{
				bDoSplit = false;
				//dp.draw("not in",(ptSplitBlock[p]+ptSplitBlock[p+1])*.5, _XW,_YW,0,0);	
			}	
			
			// do not split very short beams	
			if (abs(dP1P2) < U(1))
			{						
				bDoSplit = false;
				//dp.draw("no split: p1-p2="+abs(dP1P2),(ptSplitBlock[p]+ptSplitBlock[p+1])*.5, _XW,_YW,0,0);	
			}				
			
			if (bDoSplit)
			{
				if (dP1P2<0)
					ptSplitBlock.swap(p+1,p);

				Beam bmSplit = bmNew;
				bmNew = bmSplit.dbSplit(ptSplitBlock[p],ptSplitBlock[p+1]);
				if (p==0)
				{
					if(bmBlock[i].solidLength()> U(20000))
						bmBlock[i].dbErase();
					else
						bmBlocks2Stretch.append(bmBlock[i]);
				}
					
				if (bmNew.solidLength()> U(20000))
					bmNew.dbErase();
				else
					bmBlocks2Stretch.append(bmNew);

				if(bmSplit.bIsValid() && bmSplit.solidLength()> U(20000))
					bmSplit.dbErase();
				else
					bmBlocks2Stretch.append(bmSplit);						
			}
			//ptSplitBlock[p].vis(p);
		}// next p
	}// next i
	
// stretch blockings to balcony beams
	for (int i = 0; i < bmBlocks2Stretch.length(); i++)	
	{
		double dRange = U(5);
		if (!bmBlocks2Stretch[i].vecX().isParallelTo(vx))
			dRange = dWidthBlocking/2;
		Beam bmTConnect[] = 	bmBlocks2Stretch[i].filterBeamsTConnection(bmMainSec,dRange,false);
		for (int t = 0; t < bmTConnect.length(); t++)
				bmBlocks2Stretch[i].stretchDynamicTo(bmTConnect[t]);
	}
	
// filter vertical and horizontal blo9ckings and find corner
	Beam bmBlockVertical[0],bmBlockHorizontal[0];
	bmBlockVertical = vx.filterBeamsPerpendicularSort(bmBlock);
	bmBlockHorizontal = vy.filterBeamsPerpendicularSort(bmBlocks2Stretch);		
	// test for capsule
	for (int i = 0; i < bmBlockVertical.length(); i++)		
	{
		Body bdV = bmBlockVertical[i].realBody();
		Beam bmV =  bmBlockVertical[i];
		CoordSys cs;
		cs.setToAlignCoordSys(bmV.ptCen(), bmV.vecX(), bmV.vecY(), bmV.vecZ(),bmV.ptCen(), bmV.vecX()*1.1, bmV.vecY(), bmV.vecZ());
		bdV.transformBy(cs);
		for (int t = 0; t < bmBlockHorizontal.length(); t++)
		{
			Body bdH = bmBlockHorizontal[t].realBody();
			Beam bmH =  bmBlockHorizontal[t];
			CoordSys csH;
			csH.setToAlignCoordSys(bmH.ptCen(), bmH.vecX(), bmH.vecY(), bmH.vecZ(),bmH.ptCen(), bmH.vecX()*1.1, bmH.vecY(), bmH.vecZ());
			bdH.transformBy(csH);
			
			// finally a corner found
			if (bdH.intersectWith(bdV))
			{
				// determine stretch dir
				Vector3d vxStretch = bmH.vecX();
				if (vxStretch .dotProduct(bmV.ptCen()-bmH.ptCen())<0)
					vxStretch *=-1;
				bmH.addToolStatic(Cut(bmV.ptCen()+vxStretch*(.5*dWidthBlocking), vxStretch),1);	
			}
		}
	}



// insert balcony beamcut for main beams on 'frei auskragend'
	if (nType==0)
	{

		
		
		// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		
		dArProps.append(U(50));
		dArProps.append(U(40));
		dArProps.append(U(30));				
		Map mapTsl;
		String sScriptname = "LUX-Balkonausklinkung";
		for (int i = 0; i < bmMain.length(); i++)	
		{		
			Beam bm=bmMain[i];
				
			// outside direction
			Vector3d  vxOut = vy;
			Point3d ptOut = bm.ptCen()+.5*vxOut*bm.solidLength();
			if (PlaneProfile(plOutsideMax).pointInProfile(ptOut)!=_kPointOutsideProfile)
				vxOut*=-1;

			bmAr.setLength(0);
			bmAr.append(bm);			
					
			Body bd = bm.realBody();
			CoordSys cs;
			cs.setToAlignCoordSys(bm.ptCen(),vx,vy,vz,bm.ptCen(),vx*1.1,vy,vz);
			bd.transformBy(cs);
			ptAr[0] = bm.ptCen()+.5*vxOut*bm.solidLength();
			
			for (int b=0; b< bmBlocks2Stretch.length();b++)
				if (bd.hasIntersection(bmBlocks2Stretch[b].realBody()))	
					bmAr.append(bmBlocks2Stretch[b]);	
			if (bmAr.length()>1)
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
		}	
	}
	else if (nType == 1)// type über erker
	{
		if (bmOuterBorder.length()>0)
			for (int b=0; b< bmMainSec.length();b++)	
			{
				bmMainSec[b].stretchDynamicTo(bmOuterBorder[0]);	
			}
	}	
	
	// generate laths and connections on last bodering beam
	if (bmX.length()>0)
	{
		int bIsExtrProf;
		String sExtrProfName = bmX[0].extrProfile();		sExtrProfName.makeUpper();
		String sRectProfName = T("|Rectangular|");			sRectProfName.makeUpper();
		if (sRectProfName  != sExtrProfName)					bIsExtrProf=TRUE;
		
		// create laths
		Point3d ptLath;
		Beam bmLath[0];
		double dL,dW,dH;
		
		PlaneProfile ppX = bmX[0].envelopeBody().shadowProfile(pnBalcony);
		PlaneProfile ppTest = ppBalcony;
		ppTest.transformBy(-vy*U(1));
		ppX.intersectWith(ppTest);
		LineSeg ls = ppX.extentInDir(vx);
		dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
		dW = dWidthLath;
		dH = dHeightLath;		
		ptLath = Line(bmX[0].ptCen(),bmX[0].vecX()).closestPointTo(ls.ptMid());
		ptLath.transformBy(vy*.5*(bmX[0].dD(vy)+dW) + vz*.5*(bmX[0].dD(vz)-dH));

		if (dL>0 && dH>0 && dW>0)
		{ 
			//on upper face
			Beam bm;
			bm.dbCreate(ptLath,bmX[0].vecX(), -bmX[0].vecX().crossProduct(bmX[0].vecD(vz)), bmX[0].vecD(vz),dL, dW, dH,0,0,0);
			bm.setMaterial(sMatLath);
			bm.setName("Latte");
			bm.setColor(146);
			bm.assignToElementGroup(el[0],TRUE,0,'Z');
			bmLath.append(bm);
			
			// on lower face for rectangular beam
			if (!bIsExtrProf)
			{
				ptLath = Line(bmX[0].ptCen(),bmX[0].vecX()).closestPointTo(ls.ptMid());
				ptLath.transformBy(vy*.5*(bmX[0].dD(vy)+dW) - vz*.5*(bmX[0].dD(vz)-dH));
				bm.dbCreate(ptLath,bmX[0].vecX(), -bmX[0].vecX().crossProduct(bmX[0].vecD(vz)), bmX[0].vecD(vz),dL, dW, dH,0,0,0);
				bm.setMaterial(sMatLath);
				bm.setName("Latte");
				bm.setColor(146);
				bm.assignToElementGroup(el[0],TRUE,0,'Z');
				bmLath.append(bm);					
			}	
		}

		// connection for non rectangular beam
		if (bIsExtrProf)
		{
			// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[2];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			
			dArProps.append(U(5));
			dArProps.append(U(5));
			dArProps.append(U(20));				
			Map mapTsl;
			String sScriptname = "LUX-T-AnschlussStahlträger";
			
			bmAr[1] = bmX[0];
			// append lath if valid
			if (bmLath.length() > 0)
				bmAr.append(bmLath[0]);
			for (int i = 0; i < bmMainSec.length(); i++)	
			{		
				bmAr[0] = bmMainSec[i];			
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
			}			
		}
		// rectangular bordering beam
		else
		{
			// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[2];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
		
			Map mapTsl;
			String sScriptname = "LUX-T-LattenAnschluss";
			
			bmAr[1] = bmX[0];
			// append lath if valid
			for (int i = 0; i < bmLath.length(); i++)
				bmAr.append(bmLath[i]);
			for (int i = 0; i < bmMainSec.length(); i++)	
			{				
				bmAr[0] = bmMainSec[i];	
				if (bmAr.length()>2)		
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
			}			
		}	
		
	// create lath on first and last main beam
		if (bmMain.length()>0)
		{
			int nMainDir= 1;
			// loop first and last bmMain
			for (int b=0; b<2; b++)
			{
				Beam bmSideMain = bmMain[0];
				if (b==1) bmSideMain = bmMain[bmMain.length()-1];
					
				PlaneProfile ppTest(plOutsideMax);// = ppOutsideWalls;
				ppTest.shrink(U(75));	
				ppTest.intersectWith(pp);
				ppTest.intersectWith(bmSideMain.envelopeBody().shadowProfile(Plane(_Pt0,vz)));
				LineSeg ls = ppTest.extentInDir(vy);
				ls.vis(2);
				

				double dL,dW,dH;
				dL = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
				dW = dWidthLath;
				dH = dHeightLath;
				if (dL>0 && dH>0 && dW>0)
				{ 
					// declare the tsl props
					TslInst tslNew;
					Vector3d vUcsX = _XW;
					Vector3d vUcsY = _YW;
					Beam bmAr[2];
					Entity entAr[0];
					Point3d ptAr[0];
					int nArProps[0];
					double dArProps[0];
					String sArProps[0];
				
					Map mapTsl;
					String sScriptname = "LUX-T-LattenAnschluss";
				
					// the array of beams to be lath connected
					Beam bmLath1[0], bmLaths[0];
				
					// loop lower and upper lath
					int nLathDir = -1;//on upper face
					for (int u=0; u<2; u++)
					{
						Point3d ptLath = bmSideMain.ptCen() -nMainDir*vx*.5*bmSideMain.dD(vx)-vz*nLathDir*.5*bmSideMain.dD(vz);
						ptLath = Line(ptLath,bmSideMain.vecX()).closestPointTo(ls.ptMid());
							
						// create the lath
						Beam bm;
						bm.dbCreate(ptLath,vy, -vx,vz,dL, dW, dH,0,nMainDir,nLathDir);
						bm.setMaterial(sMatLath);
						bm.setName("Latte");
						bm.setColor(146);
						bm.assignToElementGroup(el[0],TRUE,0,'Z');
						bmLath.append(bm);
						bmLaths.append(bm);
						
						// detect the stretchTo beam of the lath
						Beam bmT[0];
						bmT = bm.filterBeamsCapsuleIntersect(bmX);//, U(200),true);
						bmT = (-vy).filterBeamsPerpendicularSort(bmT);
						if (bmT.length()>0 && bmMain.length()>1)
							bm.addToolStatic(Cut(bmT[0].ptCen()+vy*.5*bmT[0].dD(vy),vy),1);
						
						// detect the beams to lath connected										
						for (int x=0; x<bmT.length()-1; x++)	
							if (bmLath1.find(bmT[x])<0)
								bmLath1.append(bmT[x]);
						nLathDir=1;	
					}// next u
					
					// beam 0
					bmAr.append(bmSideMain);
					for (int u=0; u<bmLaths.length(); u++)
						bmAr.append(bmLaths[u]);	
					for (int u=0; u<bmLath1.length(); u++)
					{
						bmAr[1]=bmLath1[u];
						tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
					}
					
												
				}// valid section
				nMainDir = -1;
			}// next b main beam
		}				
	}
	
	if (nDebug <1)
		eraseInstance();









#End
#BeginThumbnail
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
&*`"@#__9
`










#End
