#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and prop
	U(1,"mm");
	
	PropDouble dHeight0(0,U(220),T("|Height|") + " " + T("|main beam|"));
	PropDouble dWidth0(1,U(100),"   " + T("|Width|"));	
	PropDouble dDistribution0(2,U(740),"   " + T("|Distribution offset|"));	
	PropString sMat0(1,"S10", "   " + T("|Material|"));		
	PropDouble dHeight1(3,U(220),T("|Height|") + " " + T("|secondary beam|"));
	PropDouble dWidth1(4,U(40),"   " + T("|Width|") + " ");		
	PropDouble dDistribution1(5,U(420),"   " + T("|Distribution offset|")+" ");	
	PropString sMat1(1,"S10", "   " + T("|Material|") + " ");
	PropDouble dHeight2(6,U(220),T("|Height|") + " " + T("|blocking beam|"));
	PropDouble dWidth2(7,U(80),"   " + T("|Width|") + "  ");		
	PropString sMat2(1,"S10", "   " + T("|Material|") + "  ");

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
		
		return;	
	}// end on insert_______________________________________________________________________________________________

	
// get the contour from entity	
	PLine pl;	
	for (int i=0; i<_Entity.length(); i++) 
	{
		EntPLine epl = (EntPLine)_Entity[i];
		if (epl.bIsValid())
			pl = epl.getPLine();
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
	/*
	Point3d ptOrg;
	ptOrg = el.ptOrg();	
	_Pt0 = ptOrg;*/
	Vector3d vx,vy,vz;	
	vx = _Map.getVector3d("vx");
	vy = vx.crossProduct(-_ZW);
	vz = _ZW;
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

	//assignToElementGroup(el, TRUE,0, 'E');	
	
// declare wall offset
	double dWallOffset;

// the ref point from the zone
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
				double d = (elGr.dPosZOutlineFront()-elGr.dPosZOutlineBack())/2;
				if (dWallOffset<=0 || dWallOffset>d)
					dWallOffset=d;
				//ls.vis(e);
			}
		}
	}

// get all elements of floor
	PlaneProfile ppFloor, ppOutsideWalls;
	if (elSF.length()>0)
	{
		Group grFloor = elSF[0].elementGroup().namePart(0)+"\\" + elSF[0].elementGroup().namePart(1);	
		Entity ents[0];
		ents = grFloor.collectEntities(false,ElementWallSF(), _kModelSpace);
		for (int e=0;e<ents .length();e++)
		{
			ElementWallSF elFloor = (ElementWallSF)ents[e];
			if (elFloor.bIsValid())
			{
				if (ppFloor.area() < U(1)*U(1))
					ppFloor = PlaneProfile (elFloor.plOutlineWall());
				else
					ppFloor.unionWith(PlaneProfile (elFloor.plOutlineWall()));
			}				
		}
		ppOutsideWalls=ppFloor;
		// offset by half elementwidth
		ppFloor.shrink(dWallOffset);
		
	}	
// get biggest ring of floor
	PLine plAllRings[] = ppFloor.allRings();
	int bIsOpening[]= ppFloor.ringIsOpening();
	double dMax;
	PLine plMax;
	for (int i = 0; i < plAllRings.length(); i++)	
	{
		if (plAllRings[i].area()>dMax && !bIsOpening[i])
		{
			plMax = plAllRings[i];
			dMax = plMax.area();			
		}	
	}
	
// redefine ppFloor
	ppFloor = PlaneProfile(plMax);	
	ppFloor.vis(1);
	
// get intersection with selected pline
	PlaneProfile pp(pl);
	PlaneProfile ppSecondary = ppFloor;
	pp.vis(1);
	ppSecondary.intersectWith(pp);	
	ppSecondary.vis(2);

// redefine plMax, get biggest ring 
	plAllRings= ppSecondary.allRings();
	bIsOpening= ppSecondary.ringIsOpening();
	dMax=0;
	for (int i = 0; i < plAllRings.length(); i++)	
	{
		if (plAllRings[i].area()>dMax && !bIsOpening[i])
		{
			plMax = plAllRings[i];
			dMax = plMax.area();			
		}	
	}

// find the verteces where blockings need to be placed
// get intersection with outside walls
	ppOutsideWalls.intersectWith(ppSecondary);
	//ppOutsideWalls.shrink(dWallOffset);
	ppOutsideWalls.vis(211);
	Point3d ptBlocking[0];
	
	// assuming this planeprofile has only one ring
	PLine plOutsideRings[0];
	plOutsideRings=ppOutsideWalls.allRings();
	if (plOutsideRings.length() >0)
	{
		Point3d pt[] = plOutsideRings[0].vertexPoints(true);
		for (int i = 0; i < pt.length(); i++)
			if (plMax.isOn(pt[i]))
				ptBlocking.append(pt[i]);
	}
	// remove first and last if on same x-location
	if (ptBlocking.length()>1)// first
		if (vx.dotProduct(ptBlocking[0]-ptBlocking[1]) < U(0.01))
			ptBlocking.removeAt(0);	
	if (ptBlocking.length()>1)// last
		if (vx.dotProduct(ptBlocking[ptBlocking.length()-1]-ptBlocking[ptBlocking.length()-2]) < U(0.01))
			ptBlocking.removeAt(ptBlocking.length()-1);	
	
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
	int nNum = (dMaxWidth-dWidth0)/dDistribution0+1;
	double dOffset = (dMaxWidth-dWidth0)/nNum;
	Point3d ptRefPl = ptMid-vx * .5*(dMaxWidth-dWidth0);
	Point3d ptMain[0];
	for (int i = 0; i < nNum+1; i++)
	{
		ptMain.append(ptRefPl );
		ptRefPl .vis(i);
		ptRefPl .transformBy(vx*dOffset);	
	}
	
// distibute secondary beams	
	Point3d ptSecondary[0];
	for (int i = 0; i < ptMain.length()-1; i++)
	{
		double dMaxWidth1 = abs(vx.dotProduct(ptMain[i+1]-ptMain[i]));
		int nNum1 = dMaxWidth1/dDistribution1+1;
		double dOffset1 = (dMaxWidth1)/nNum1;
		Point3d ptRefPl = ptMain[i] + vx * dOffset1;
		for (int i = 0; i < nNum1-1; i++)
		{
			ptSecondary.append(ptRefPl);
			ptRefPl.vis(2);
			ptRefPl.transformBy(vx*dOffset1);	
		}
	}	
	
// generate beams
	if(_bOnDbCreated || _bOnRecalc)
	{
		// initialize varias for main
		LineSeg ls2Use[0];
		Point3d pt2Use[0];
		ls2Use = lsCuts;
		pt2Use = ptMain;
		PLine pl2Use = pl;
		double dWidth2Use, dHeight2Use;
		dWidth2Use = dWidth0;
		dHeight2Use= dHeight0;
		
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
					ptTmp = pl2Use.intersectPoints(Plane(pt2Use[i]+ n*.5*vx*dWidth0, vx));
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
				if (dWidth2Use>0 && dHeight2Use>0)
				{
					bm.dbCreate(ptBm,vy, -vx, vz, U(300), dWidth2Use, dHeight2Use,1,0,-1);
					bm.setMaterial(sMat0);
					bm.setColor(22);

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
						
				// collect shadow
					PlaneProfile ppNew = bm.realBody().shadowProfile(Plane(_Pt0,_ZW));
					if (ppM.area() < U(1)*U(1))
						ppM= ppNew ;
					else
						ppM.unionWith(ppNew );		
				}// end if valid section values	
			}// next i		
			// initialize varias for secondary
			ls2Use = lsCuts1;
			pt2Use = ptSecondary;
			pl2Use = plMax;	
			dWidth2Use = dWidth1;
			dHeight2Use= dHeight1;			
		}// next k	

	
	// create blockings	
		PlaneProfile ppB;
		Beam bmBlock[0];
		
		// create rough blockings
		for (int i = 0; i < ptBlocking.length()-1; i++)	
		{
			ptBlocking[i].vis(i);	
			// get vecs of blocking
			Vector3d vxBlock = ptBlocking[i+1]-ptBlocking[i];	
			double dL = vxBlock.length();
			vxBlock .normalize();
			vxBlock .vis((ptBlocking[i+1]+ptBlocking[i])/2,1);	
			Vector3d vyBlock = vxBlock.crossProduct(-_ZW);
			// test inside/outside, flip normal of blocking
			if (PlaneProfile(pl).pointInProfile((ptBlocking[i+1]+ptBlocking[i])/2+vyBlock*U(1))==_kPointInProfile)
				vyBlock *=-1;
			vyBlock .vis((ptBlocking[i+1]+ptBlocking[i])/2,3);		
			Beam bm;
			bm.dbCreate(ptBlocking[i], vxBlock, vyBlock, _ZW, dL, dWidth2, dHeight2,1,-1,-1 );
			bmBlock.append(bm);						
		}
		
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
				PlaneProfile ppBlock = bmBlock[i].realBody().shadowProfile(Plane(_Pt0,_ZW));
				if (ppB.area() < U(1)*U(1))
					ppB = ppBlock;
				else
					ppB.unionWith(ppBlock);
			}	
			if (i== bmBlock.length()-2 && !vx1.isPerpendicularTo(vx))
			{
				PlaneProfile ppBlock = bmBlock[i+1].realBody().shadowProfile(Plane(_Pt0,_ZW));
				if (ppB.area() < U(1)*U(1))
					ppB = ppBlock;
				else
					ppB.unionWith(ppBlock);
			}			
			
			
		}
		//ppM.vis(5);
		//ppB.vis(4);
		
		// collect split points from intersectings linesegs
		ppB.intersectWith(ppM);
		PLine plInt[] = ppB.allRings();
		Point3d ptSplit[0];
		int bIsOp[] = ppB.ringIsOpening();
		for (int p = 0; p<plInt.length();p++)
			if (!bIsOp[p])
			{
				LineSeg ls = PlaneProfile(plInt[p]).extentInDir(vx);
				ls.vis(3);
				ptSplit.append(ls.ptStart());
				ptSplit.append(ls.ptEnd());
			}
			
		// filter split points for each non vertical beam
		for (int i = 0; i < bmBlock.length(); i++)
		{
			Point3d ptSplitBlock[0];
			ptSplitBlock.append(bmBlock[i].ptCen()-bmBlock[i].vecX() * .5*bmBlock[i].dL());
			ptSplitBlock.append(bmBlock[i].ptCen()+bmBlock[i].vecX() * .5*bmBlock[i].dL());			
			if (!bmBlock[i].vecX().isPerpendicularTo(vx))
			{
				PlaneProfile ppBlock = bmBlock[i].realBody().shadowProfile(Plane(_Pt0,_ZW));
				ppBlock.vis(1);
				for (int p = 0; p<ptSplit.length();p++)
				{
					if (ppBlock.pointInProfile(ptSplit[p]) != _kPointOutsideProfile)
						ptSplitBlock.append(ptSplit[p]);
				}
			}
			Beam bmNew;
			bmNew = bmBlock[i];
			ptSplitBlock = Line(_Pt0,bmBlock[i].vecX()).orderPoints(ptSplitBlock);
			for (int p = 0; p<ptSplitBlock.length()-1;p++)
			{
				// do not split very short beams	
				if (Vector3d(ptSplitBlock[p]-ptSplitBlock[p+1]).length() > U(1))
				{
					Beam bmSplit = bmNew;
					bmNew = bmSplit.dbSplit(ptSplitBlock[p+1],ptSplitBlock[p]);
				}
				ptSplitBlock[p].vis(i);
				
			}
		}
		
		
				
	}// end bOnDbCreated	
				


#End
#BeginThumbnail


#End
