#Version 8
#BeginDescription
/// Version 1.9   th@hsbCAD.de   19.08.2009
///    - bugFix Längenausgabe (hoffentlich der letzte ;-))








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL berechnet die Länge einer Sockelschiene und die Anzahl der benötigten Ecken.
/// </summary>

/// <remark Lang=de>
/// Das Tsl sollte als Vorgabe bestimmten Details der Bibliothek zugeordnet werden um eine 
/// automatische Erzeugung des Tsl's festzulegen.
/// In Sonderfällen kann es amnuell einzelnen Wänden zugewiesen werden.
/// Die Eckausbildung kann durch das Verschieben des entsprechenden Griffpunktes verändert werden.
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.9   th@hsbCAD.de   19.08.2009
///    - bugFix Längenausgabe (hoffentlich der letzte ;-))
/// Version 1.8   th@hsbCAD.de   18.08.2009
///    - weiterer bugFix Längenausgabe
/// Version 1.7   th@hsbCAD.de   16.07.2009
///    - bugFix Längenausgabe
/// Version 1.6   th@hsbCAD.de   27.03.2009
///    - bei einem Wandende wird geprüft, ob ein anschließendes Element vorhanden ist. In diesem Fall wird die Darstellung der 
///      Ecken aktiviert. Handelt es sich um ein Wandende ohne Anschlußelement, so wird keine Ecke dargestellt, der Griff wird
///      jedoch etwas versetzt um eine manuelle Änderung leicht durchführen zu können.
///	      Ist der Endgriff näher als 50mm an der Innenseite von Zone 1, so wird diese Ecke ohne Sockelschienenecke ausgeführt. 
/// Version 1.5   AL   16.03.2009
///    - Auswahl-Text von floor in waal geändert
/// Version 1.4   th@hsbCAD.de   04.12.2008
///    - offene Ecken
/// Version 1.3   th@hsbCAD.de   04.12.2008
///    - Kompatibilität R12
/// Version 1.2   th@hsbCAD.de   01.12.2008
///    - Korreektur für AW Innenecken
///    - Mehrfachauswahl möglich, doppelte Auswahl wird ignoriert
/// Version 1.1   th@hsbCAD.de   20.11.2008
///    - berechnet die Länge einer Sockelschiene und die Anzahl der benötigten Ecken
// basics and props
	U(1,"mm");
	double dEps = U(.01);
	String sArNY[] = { T("|No|"), T("|Yes|")};

	String sArPatterns[0];
	sArPatterns.append(T("|None|"));
	sArPatterns.append (_HatchPatterns);
	PropString sPatterns(0,sArPatterns,T("|Hatch pattern|"),16);
	PropDouble dPatternScale(0, U(20), "   " + T("|Pattern Scale|"));
	PropDouble dAngleInDegrees(1, 0, "   " + T("|Pattern Rotation|"));
	PropInt nColor(0, 56, T("|Color|"));


	String sArValidCodes[] = {"A","B","C","D","E","F","G","H"};	
	
			
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }	

		PrEntity ssE(T("|Select wall elements|"), ElementWallSF());
		Element el[0];
		if (ssE.go())
			el = ssE.elementSet(); 		
		
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();
		sScriptname.makeUpper();
		dArProps.append(dPatternScale);
		dArProps.append(dAngleInDegrees);
		nArProps.append(nColor);	

		for (int e = 0;e<el.length();e++)
		{
			if (sArValidCodes.find(el[e].code())<0) continue;
			entAr[0] =el[e];
			ptAr[0] =el[e].ptOrg();
			vUcsX = el[e].vecX();
			vUcsY = -el[e].vecZ();

			// check if this script is already attached to the element
			TslInst tslList[] = el[e].tslInst();
			int bOk = true;
			for (int t = 0; t < tslList.length(); t++)
			{
				String sInstName = tslList[t].scriptName();
				sInstName.makeUpper();
				
				if (sInstName == sScriptname && tslList[t].bIsValid())
					bOk = false;
			}// next t
			
			// create tsl
			if (bOk)
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
		}

		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________
	

// set props from execute key
	if ((_bOnDbCreated || _bOnElementConstructed) && _kExecuteKey != "")
		setPropValuesFromCatalog(_kExecuteKey);

// ints
	int nPattern = sArPatterns.find(sPatterns);
		
// get the the linked element
	if (_Element.length()<1) { eraseInstance(); return; }
	Element el = _Element[0];
	Point3d ptOrg = el.ptOrg();
	Vector3d vx,vy,vz,vxOp;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();

	LineSeg ls = el.segmentMinMax();
	LineSeg lsOl = PlaneProfile(el.plOutlineWall()).extentInDir(vx);
	
// element extents
	double dElWidth = abs(vz.dotProduct(ls.ptStart()-ls.ptEnd()));	
	double dElHeight = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dElLength = abs(vx.dotProduct(lsOl .ptStart()-lsOl .ptEnd()));
	
// check if this script is already attached to the element
	TslInst tslList[] = el.tslInstAttached();
	int bOk = true;
	String sScriptName, sInstName;
	sScriptName = scriptName();
	sScriptName.makeUpper();
	for (int t = 0; t < tslList.length(); t++)
	{
		sInstName = tslList[t].scriptName();
		sInstName.makeUpper();
		if (sInstName == sScriptName && tslList[t] != _ThisInst)
			bOk = false;
	}// next t
		
	if (!bOk)
	{
		eraseInstance();
		return;
	}
// end already attached	
	
// flag validity
	int bIsValid = true;
	if (sArValidCodes.find(el.code())<0)bIsValid=false;

// build a pp of the element
	PlaneProfile ppEl(el.plOutlineWall());
// calculate the contour from floor
	if (_bOnDbCreated || _bOnElementConstructed)
	{
	// collect connected elements of valid code
		Group gr = el.elementGroup();
		Group grFloor(gr.namePart(0)+"\\"+ gr.namePart(1));
		Group grEl[] = grFloor.subGroups(true);
	
		PlaneProfile ppFloor(CoordSys(ptOrg,vx,vy,vz));
		for(int g=0;g<grEl.length();g++)
		{
			Element elTmp = grEl[g].elementLinked();
			if(sArValidCodes.find(elTmp.code())>-1)
			{
				if (ppFloor.area()<dEps*dEps)
					ppFloor = PlaneProfile(elTmp.plOutlineWall());
				else
					ppFloor.joinRing(elTmp.plOutlineWall(),_kAdd);	
			}	
		}
		
		// eliminate open corners
		ppFloor.shrink(-dElWidth );
		ppFloor.shrink(dElWidth );		
		//ppFloor.vis(2);
		
	// get outer ring
		PLine plFloor;
		PLine plAll[] = ppFloor.allRings();
		int bIsOp[] = ppFloor.ringIsOpening();
		for(int r=0;r<plAll.length();r++)
		{
			if (!bIsOp[r] && plFloor.area()<plAll[r].area())
				plFloor  = plAll[r];	
		}
		plFloor.projectPointsToPlane(Plane(ptOrg,vy),vy);
		//plFloor.vis(3);
		
	// build a subtraction pp of the element
		PlaneProfile ppSub(plFloor);	
		ppSub.shrink(el.zone(1).dH());
	
		// enlarge subtraction pp to avoid closed heads on single wall ends
		LineSeg lsSub = ppSub.extentInDir(vz);
		Point3d ptSub = lsSub.ptMid() - vz*vz.dotProduct(lsSub.ptMid()-ptOrg);
		ptSub.vis(5);
		CoordSys csSub;
		csSub.setToAlignCoordSys(ptSub,vx,vy,vz,ptSub,vx,vy,3*vz);
		ppSub.transformBy(csSub);
		//ppSub.vis(1);	
		ppEl.subtractProfile(ppSub);
		
		//ppEl.transformBy(vz * U(200));
		ppEl.vis(5);	
		//ppEl.transformBy(-vz * U(200));
		
	// 	get the outer ring, should be 1 anyway
		plAll= ppEl.allRings();
		bIsOp= ppEl.ringIsOpening();
		PLine plContour(vy);
		for(int r=0;r<plAll.length();r++)
		{
			if (!bIsOp[r] && plContour.area()<plAll[r].area())
				plContour= plAll[r];	
		}
	
		plContour.vis(20);	

	// now we have the assumed shape, allow modifications by the user by generating grips
		if (_PtG.length()<2)
		{
			_PtG.setLength(2);
			
			// get connected elements
			ElementWall elWall = (ElementWall)el;
			Element elConnected[0];
			if (elWall.bIsValid())
				elConnected=elWall.getConnectedElements();
			
			PLine plRec;		
			plRec.createRectangle(LineSeg(lsOl.ptMid()-vx*U(10)-vz*(.5*dElWidth+U(10)),lsOl.ptMid()+vx*U(10)+vz*(.5*dElWidth+U(10))),vx,vz);
			PlaneProfile ppCorner;
			
			
		// filter left
			plRec.transformBy(-vx*.5*dElLength );
			ppCorner =PlaneProfile (plRec);
			Line ln(ppCorner.extentInDir(vz).ptMid(),vz);
			ppCorner.intersectWith(ppEl);
			if (ppCorner.area() < dEps*dEps)
				ppCorner = ppEl;
				
			LineSeg ls = ppCorner.extentInDir(vz);
			Point3d pt[2];
			pt[0] = ln.closestPointTo(ls.ptStart());
			pt[1] = ln.closestPointTo(ls.ptEnd());
			pt = ln.orderPoints(pt);
			pt[0].vis(6);
			pt[1].vis(1);	
		
		// check if left end has a connected element			
			int bHasConnection;
			for (int p=0;p<pt.length();p++)
			{
				for (int e=0;e<elConnected.length();e++)
					if (elConnected[e].plOutlineWall().isOn(pt[p]))
					{
						bHasConnection=true;
						break;	
					}		
				if(bHasConnection) break;
			}// next p
			
		// it is a head with a connected element
			if (abs(vz.dotProduct(pt[0]-pt[1]))>el.zone(1).dH() && bHasConnection)
				_PtG[0] = pt[0];
		// it is a head. we don't want a corner piece, but we want a slight offset of the grip in order that the user could modify it		
			else if (abs(vz.dotProduct(pt[0]-pt[1]))>el.zone(1).dH())
				_PtG[0] = pt[1]-vz*(el.zone(1).dH()+U(49));
		// no corner piece		
			else
				_PtG[0] = pt[1];			
	
	
		// filter right
			plRec.transformBy(vx*dElLength );
			ppCorner =PlaneProfile (plRec);
			ln = Line (ppCorner.extentInDir(vz).ptMid(),vz);
			ppCorner.intersectWith(ppEl);			
			if (ppCorner.area() < dEps*dEps)
				ppCorner = ppEl;
			ppCorner.vis(2);		

			ls = LineSeg(ppCorner.extentInDir(vz));
			pt[0] = ln.closestPointTo(ls.ptStart());
			pt[1] = ln.closestPointTo(ls.ptEnd());
			pt = ln.orderPoints(pt);
			
			bHasConnection=false;
			for (int p=0;p<pt.length();p++)
			{
				for (int e=0;e<elConnected.length();e++)
					if (elConnected[e].plOutlineWall().isOn(pt[p]))
					{
						bHasConnection=true;
						break;	
					}		
				if(bHasConnection) break;
			}// next p			

		// it is a head with a connected element
			if (abs(vz.dotProduct(pt[0]-pt[1]))>el.zone(1).dH() && bHasConnection)
				_PtG[1] = pt[0];
		// it is a head. we don't want a corner piece, but we want a slight offset of the grip in order that the user could modify it		
			else if (abs(vz.dotProduct(pt[0]-pt[1]))>el.zone(1).dH())
				_PtG[1] = pt[1]-vz*(el.zone(1).dH()+U(49));
		// no corner piece					
			else
				_PtG[1] = pt[1];	

			//plRec.transformBy(vx*dElLength);
			//ppCorner.joinRing(plRec,_kAdd);
			ppCorner.vis(2);		
		}	
		_Map.setPLine("Contour",plContour);
		_Map.setPLine("Floor",plFloor);	
	}
	else
		ppEl = PlaneProfile(_Map.getPLine("Contour"));

// subtract the interior part of the element for single elements
	PLine plRec;		
	plRec.createRectangle(LineSeg(lsOl.ptMid()-vx*(.5*dElLength-el.zone(1).dH())+vz*.5*dElWidth,lsOl.ptMid()+vx*(.5*dElLength-el.zone(1).dH())-vz*.5*dElWidth),vx,vz);
	plRec.transformBy(-vz * el.zone(1).dH());
	ppEl.joinRing(plRec,_kSubtract);
	plRec.vis(5);
	
// snap to wall end
	_PtG[0] = _PtG[0]-vx*vx.dotProduct(_PtG[0]-(lsOl.ptMid()-vx*.5*dElLength));	
	_PtG[1] = _PtG[1]-vx*vx.dotProduct(_PtG[1]-(lsOl.ptMid()+vx*.5*dElLength));

// modify head
	plRec.createRectangle(LineSeg(ptOrg-vx*el.zone(1).dH(),ptOrg+vx*el.zone(1).dH()-vz*dElWidth),vx,vz);
	if (vz.dotProduct(ptOrg-_PtG[0])< (U(50)))
	{
		Point3d ptRec;
		// snap grip to line
		if (vz.dotProduct(ptOrg-_PtG[0])< dEps)
			_PtG[0] = _PtG[0]-vz*vz.dotProduct(_PtG[0]-ptOrg);
		ptRec  = _PtG[0]-vz*vz.dotProduct(_PtG[0]-ptOrg);
		plRec.transformBy(ptRec  -ptOrg);
		
		ppEl.subtractProfile(PlaneProfile(plRec));
		plRec.transformBy(ptOrg-ptRec);
		plRec.vis(2);
	}	
	if (vz.dotProduct(ptOrg-_PtG[1])< U(50))
	{
		Point3d ptRec;		
		// snap grip to line
		if (vz.dotProduct(ptOrg-_PtG[1])< dEps)
			_PtG[1] = _PtG[1]-vz*vz.dotProduct(_PtG[1]-ptOrg);
		ptRec  = _PtG[1]-vz*vz.dotProduct(_PtG[1]-ptOrg);	
		plRec.transformBy(ptRec-ptOrg);
		plRec.vis(3);
		ppEl.subtractProfile(PlaneProfile(plRec));
	}

// 	get the outer ring, should be 1 anyway
	PLine plAll[]= ppEl.allRings();
	int bIsOp[]= ppEl.ringIsOpening();
	PLine plContour = PLine(vy);
	for(int r=0;r<plAll.length();r++)
	{
		if (!bIsOp[r] && plContour.area()<plAll[r].area())
			plContour= plAll[r];	
	}
	plContour.transformBy(vy*U(25));
	plContour.vis(222);
	plContour.transformBy(-vy*U(25));
	PLine plDebug = plContour;
	plDebug.transformBy(_ZW*U(400));
		plDebug.vis(33);
			
// collect segments which are on floor outline
	LineSeg lsSeg[0];
	Point3d ptSeg[] = plContour.vertexPoints(false);
	for (int p=0;p<ptSeg.length()-1;p++)
	{
		// allow tolerances
		Point3d pt1,pt2;
		PLine plFloor = _Map.getPLine("Floor");
		
		pt1 = plFloor.closestPointTo(ptSeg[p]);
		pt2 = plFloor.closestPointTo(ptSeg[p+1]);


		// get the offset vector of the snap points
		Vector3d vxSeg, vySeg;
		vxSeg = ptSeg[p+1]-ptSeg[p];
		vxSeg.normalize();
		vySeg = vxSeg.crossProduct(-vy);

		plFloor.vis(1);	

		Point3d ptTest1, ptTest2;
		ptTest1 = ptSeg[p]+vxSeg*(el.zone(1).dH()+dEps);
		ptTest2 = ptSeg[p+1]-vxSeg*(el.zone(1).dH()+dEps);
		ptTest1.vis(p);
		ptTest2.vis(p);		


		/*if (p==5)
		{
			double dTest1 = 	abs(vySeg.dotProduct(pt1-ptSeg[p]));
			double dTest2 = 	abs(vySeg.dotProduct(pt2-ptSeg[p+1]));			
			double dTest3 = 	Vector3d(pt2-pt1).length();			
			reportNotice("\n"+dTest1 +"/"+dTest2 +"/"+dTest3);
			
			ptSeg[p].vis(p);
			ptSeg[p+1].vis(p);
		}*/

		if	( abs(vySeg.dotProduct(pt1-ptSeg[p]))>dEps || abs(vySeg.dotProduct(pt2-ptSeg[p+1]))>dEps || Vector3d(pt2-pt1).length()<dEps ||
			!(plFloor.isOn(ptTest1) && plFloor.isOn(ptTest2)))
		{
			continue;
		}
		else
			vySeg.vis((pt1+pt2)/2,3);	
		lsSeg.append(LineSeg(ptSeg[p],ptSeg[p+1]));		
	}	
		
	
// collect data for time management
	double dLength;
	int nQtyCorners;
	for (int i=0;i<lsSeg.length();i++)
	{
		LineSeg ls = lsSeg[i];
		ls.transformBy((_ZW)*U(250));
		ls.vis(i);
		Vector3d  vxSeg = lsSeg[i].ptStart()-lsSeg[i].ptEnd();
		dLength +=vxSeg.length();	
		if (vxSeg.isParallelTo(vz))
			nQtyCorners++;
	}	
		
// Display
	Display dp(nColor);
	if (nPattern>0)
	{
		Hatch hatch (sPatterns, dPatternScale);
		hatch. setAngle(dAngleInDegrees);
		dp.draw(ppEl, hatch);
		
	}	
	else if (nPattern==0 || _bOnDebug)
		dp.draw(lsSeg);	
	


//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setDouble("Length",dLength);
		mapItem.setInt("Quantity",nQtyCorners);
		ElemItem item(0,"Sockelschiene",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
	}
			

	//reportNotice ("\n"+el.number() + " has " + nQtyCorners + " corners and total L = " + dLength);







#End
#BeginThumbnail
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
&0`4`?__9
`









#End
