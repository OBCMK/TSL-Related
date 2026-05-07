#Version 7
#BeginDescription
verschiebt Plattenstöße um ein gewähltes Mass über Griffe. 
Wird ein Griff auf einen Balken verschoben, so wird die Balkenachse als Streckpunkt angenommen.
Version 1.2   15.10.2007   th@hsbCAD.de
   - Griffe schräge Platten korrigiert
Version 1.1   15.10.2007   th@hsbCAD.de
   - Z-Position korrigiert
Version 1.0   15.10.2007   th@hsbCAD.de



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0, nArZn, T("|Zone|"));
	int nColor = 1;//(1, 1, T("|Color|"));
//	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	double dEps = U(0.1);
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
	
		PrEntity ssE(T("|Select sheets, press enter to select all sheets from zone|") , Sheet());	
		if(ssE.go()==_kOk)
			_Sheet = ssE.sheetSet();
		if (_Sheet.length() > 0)
		{
			int bZoneIsSet = false;
			// get element from sheet
			for (int i=0; i<_Sheet.length(); i++)
			{
				Element elTest = _Sheet[i].element();
				if (elTest.bIsValid())
				{
					// set zone only once
					if (!bZoneIsSet)
					{
						nZn.set(_Sheet[i].myZoneIndex());
						bZoneIsSet = true;
					}
					_Element.append(elTest);	
					break;	
				}
			}// next i						
		}
		
		// make sure we have the first element
		if (_Element.length() < 1)
		{
			showDialog();				
			_Element.append(getElement(T("|Select element|")));
			_Sheet.append(_Element[0].sheet(nZn));		
		}
		//_Element.append(getElement(T("|Select reference element|")));

		return;
	}	
//end on insert________________________________________________________________________________


// declare standards
	if (_Element.length() < 1)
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
		assignToElementGroup(el, FALSE,0, 'E');

	LineSeg lsEl = el.segmentMinMax();
	double dElHeight = abs(vy.dotProduct(lsEl.ptStart() - lsEl.ptEnd()));
	_Pt0 = ptOrg;
	
// sheets
	Sheet sh[0];

	if (_Sheet.length() < 1)
	{
		eraseInstance();
		return;	
	}
	else
	{
		// append only sheets of the selection set which belong to the same zone and do it only for one zone
		int bZoneIsSet = false;
		for (int i=0; i<_Sheet.length(); i++)
		{
			Element elTest = _Sheet[i].element();
			if (elTest.bIsValid())
			{
				// set zone only once
				if (!bZoneIsSet)
				{
					nZn.set(_Sheet[i].myZoneIndex());
					bZoneIsSet = true;
				}
				if (_Sheet[i].myZoneIndex() == nZn)
					sh.append(_Sheet[i]);
			}
		}// next i	
	}

// stop if no valid sheets found
	if (sh.length() < 1)
	{
		eraseInstance();
		return;	
	}

// get sheet max parameters from zone
	double dX, dY;
	dX = el.zone(nZn).dVar(2);
	dY = el.zone(nZn).dVar(5);
				
// order sheets
	Sheet shTmp;
	for (int i=0; i<sh.length(); i++)		
	{
	for (int j=0; j<sh.length()-1; j++)		
	{
		double dDist0 = vx.dotProduct(ptOrg - sh[j].ptCen());
		double dDist1 = vx.dotProduct(ptOrg - sh[j+1].ptCen());
		if (dDist0  < dDist1 ) 
		{
			shTmp= sh[j+1];
			sh[j+1] = sh[j];
			sh[j] = shTmp;
		}
	}}	

	
// collect sheets and grips
	//_PtG.setLength(0);
	PlaneProfile pp[0], ppAll;
	for (int i=0; i<sh.length(); i++)	
	{
		PlaneProfile ppSh = sh[i].profShape();
		LineSeg ls = ppSh.extentInDir(vx);
		double dShWidth = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
		if (_bOnDbCreated)
		{
			_PtG.append(sh[i].ptCen() - vx * 0.5 * dShWidth);
			_PtG.append(sh[i].ptCen() + vx * 0.5 * dShWidth);
			
			// get point array
			Point3d pt[0];
			pt = _Map.getPoint3dArray("pt");
			pt.append(sh[i].ptCen() - vx * 0.5 * dShWidth);
			pt.append(sh[i].ptCen() + vx * 0.5 * dShWidth);
			// store all original grips in map
			_Map.setPoint3dArray("pt", pt);
		}
		pp.append(sh[i].profShape());	
		
		if (ppAll.area() < U(10))
			ppAll = pp[i];
		else
			ppAll.unionWith(pp[i]);
	}
	
// get stored ref points
	Point3d pt[] = 	_Map.getPoint3dArray("pt");
	
// Draw
	Display dp(nColor);
	for (int i=0; i<pp.length(); i++)	
	{
		dp.draw(pp[i]);
		Point3d pt0, pt1;
		LineSeg lsDraw = pp[i].extentInDir(vx);
		pt0 = lsDraw.ptStart();
		pt1 = lsDraw.ptEnd();
		pt0 = pp[i].closestPointTo(pt0);
		pt1 = pp[i].closestPointTo(pt1);
		dp.draw(PLine(pt0,pt1));
	}

// collect all beams
	Beam bm[0];
	bm = el.beam();
	PlaneProfile ppBm[0];
	for (int i=0; i<bm.length(); i++)	
	{
		ppBm.append(bm[i].envelopeBody().shadowProfile(Plane(ptOrg, _ZU)));
		//ppBm[i].vis(i);	
	}
	
	
// eraser flag
	int bEraseMe = false;		
		
// identify grip
	double dMove;
	for (int i=0; i<_PtG.length(); i++)	
	{
		if (pt.length()>i)
			pt[i].vis(i);
		
		if (_kNameLastChangedProp == "_PtG" +i)
		{
			int bBeamSnapFound = false;
			for (int b=0; b<ppBm.length(); b++)
			{
				if (ppBm[b].pointInProfile(_PtG[i]) != _kPointOutsideProfile)
				{
					LineSeg ls = ppBm[b].extentInDir(vx);
					_Map.setDouble("dMove",vx.dotProduct(ls.ptMid() - pt[i]));
					// set grip to grid
					_PtG[i] = pt[i] + vx * _Map.getDouble("dMove");
					//reportNotice ("in beam " + b);	
					bBeamSnapFound = true;
					break;
				}
				
			}// next b
			
			if (bBeamSnapFound == false)
				_Map.setDouble("dMove",vx.dotProduct(_PtG[i] - pt[i]));	
			bEraseMe = true;
		}
	}	// next i		
	dMove = _Map.getDouble("dMove");
	
	ppAll.vis(3);	

// identify direction and properties of first/last sheet
	int nDir = 1;
	if (dMove < 0)
		nDir = -1;
	int bCreateAdditional = false;
	int nModifyFirstLast = 0;
	if (nDir == 1)
	{
		PlaneProfile ppTmpSh = sh[0].profShape();
		LineSeg ls = ppTmpSh.extentInDir(vx);
		double dShWidth = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
		if((dShWidth  + dMove) > dX)
			bCreateAdditional = true;
		else if((dShWidth  + dEps) < dX)
			nModifyFirstLast = -1;
	}			
	if (nDir == -1)
	{
		PlaneProfile ppTmpSh = sh[sh.length()-1].profShape();
		LineSeg ls = ppTmpSh.extentInDir(vx);
		double dShWidth = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));		
		
		if((dShWidth  -dMove) > dX)
			bCreateAdditional = true;
		else if((dShWidth  + dEps) < dX)
			nModifyFirstLast = 1;
	}	
		
// move and show dummies
	PlaneProfile ppDummy[0], ppDummyAll;

	for (int i=0; i<sh.length(); i++)	
	{
		LineSeg ls = sh[i].profShape().extentInDir(vx);
		Point3d ptLs[0];
		ptLs.append(ls.ptStart());
		ptLs.append(ls.ptEnd());
		ptLs = Line(_Pt0, vx).orderPoints(ptLs);

		if (ptLs.length() < 2)
			continue;

		// set index 0 to lower
		double dLs01 = vy.dotProduct(ptLs[1]-ptLs[0]);
		if (dLs01 < 0)
		{
			ptLs[0].transformBy(dLs01 * vy);	//ptLs[0].vis(1);	
			ptLs[1].transformBy(-dLs01 * vy);	//ptLs[1].vis(2);	
		}
		
		// stretch by elementheight
		ptLs[1].transformBy(dElHeight* vy);
		PLine pl(vz);
		ls = LineSeg(ptLs[0],ptLs[1]);
		ls.transformBy(vx * dMove);		
		pl.createRectangle(ls, vx, vy);
		//dp.draw(i, sh[i].ptCen() + vx * nDir * dMove, vx, vy, 0,0);
		
		
		// create eadditional start/end sheet
		if((i==0 || i== sh.length()-1) && bCreateAdditional==true)
		{
			PLine plAdd = pl;
			plAdd.transformBy(-nDir * vx * dX);
			plAdd.vis(6);
			ppDummy.append(PlaneProfile(plAdd));
			ppDummy[ppDummy.length()-1].intersectWith(ppAll);
			
			
			if (ppDummyAll.area() < U(10))
				ppDummyAll= PlaneProfile(plAdd);
			else
				ppDummyAll.unionWith(PlaneProfile(plAdd));
		}
		
		// modify first/last if width is not zone width
		if((i==0 && nModifyFirstLast ==-1) || (i== sh.length()-1 && nModifyFirstLast ==1))
		{
			ptLs[0].transformBy(vx * dMove);	ptLs[0].vis(3);
			ptLs[1].vis(2);
			ls = LineSeg(ptLs[0],ptLs[1]);	
			pl.createRectangle(ls, vx, vy);
		}		
		pl.vis(i);
		if (ppDummyAll.pointInProfile(sh[i].ptCen() + vx * dMove) == _kPointOutsideProfile)
		{
			ppDummy.append(PlaneProfile(pl));
			ppDummy[ppDummy.length()-1].intersectWith(ppAll);
			ppDummy[ppDummy.length()-1].vis(6);
			
			if (ppDummyAll.area() < U(10))
				ppDummyAll= PlaneProfile(pl);
			else
				ppDummyAll.unionWith(PlaneProfile(pl));
		}
	}
	
	

	if (bEraseMe)
	{
		// generate
		for (int i=0; i<ppDummy.length(); i++)	
		{	
			
			PLine plRings[] = ppDummy[i].allRings();
			int nIsOp[] = ppDummy[i].ringIsOpening();
			for (int r=0; r<plRings.length(); r++)
			{
				Sheet shNew;
				// create a pp with defined coordsys to generate proper sheetings
				PlaneProfile ppNew(CoordSys(el.zone(nZn).coordSys()));
				if (!nIsOp[r])
				{
					ppNew.joinRing(plRings[r], _kAdd);
					for (int q=0; q<nIsOp.length(); q++)
						if (nIsOp[q])
							ppNew.joinRing(plRings[q], _kSubtract);
					shNew.dbCreate(ppNew,el.zone(nZn).dH(),1);
					shNew.setMaterial(el.zone(nZn).material());	
					shNew.setColor(el.zone(nZn).color());	//
					shNew.assignToElementGroup(el,TRUE,nZn,'Z');					
				}	
			}		
			
			
		}
		
	//erase source sheets
		for (int i=0; i<sh.length(); i++)	
			sh[i].dbErase();		
			
		eraseInstance();		
		return;		
	}	

			


#End
#BeginThumbnail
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
1M`1@G20`````245.1*Y"8((`
`


#End
