#Version 8
#BeginDescription

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};

	String propS[0],propD[0],propN[0];	
	propS.append(T("|Distribution Rule|"));
	String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
	PropString sDistribution(0, sArDistribution, propS[propS.length()-1]);	

	propD.append("   " + T("|Offset|") + " " + T("|Start|"));
	PropDouble dOffsetStart(0,U(350),propD[propD.length()-1]);	

	propD.append("   " + T("|Offset|") + " " + T("|End|"));
	PropDouble dOffsetEnd(1,U(350),propD[propD.length()-1]);	

	propD.append("   " + T("|Offset|") + " " + T("|Axis|"));
	PropDouble dOffsetAxis(6,U(0),propD[propD.length()-1]);	
	
	propD.append("   " + T("|Offset|") + " " + T("|Distribution|"));
	PropDouble dOffsetDistribution(2,U(1000),propD[propD.length()-1]);	

	propD.append(T("|Edge|")+" " +T("|Offset|"));
	PropDouble dOffsetEdge(3,U(10),propD[propD.length()-1]);		
	propD.append(T("|Edge|")+" " +T("|Offset|")+ " " + T("|Length|"));
	PropDouble dOffsetEdgeLength(4,U(20),propD[propD.length()-1]);	
	propD.append(T("|Edge|")+" " +T("|Offset|") + " " + T("|Holes|"));
	PropDouble dOffsetEdgeHole(5,U(10),propD[propD.length()-1]);	
			
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);			
		_Beam.append(getBeam());
		PrEntity ssE(TN("|Select contacting beams|"), Beam());
		Beam bm[0];
		if (ssE.go())
			bm = ssE.beamSet(); 	
		_Beam.append(bm);	

		// allow optional selection
		while (1)
		{
			PrPoint ssP(TN("|Start point|")); 
			if (ssP.go()==_kOk)  // do the actual query
				_PtG.append(ssP.value());
			else
				break; // out of infinite while
		}
		if (_PtG.length()>0)
		{
			while (1)
			{
				PrPoint ssP(TN("|End point|"),_PtG[0]); 
				if (ssP.go()==_kOk)
					_PtG.append(ssP.value());
				else
					break; // out of infinite while	
			}
		}
		if (_PtG.length()<2)
		{
			_PtG.append(_Beam[0].ptCenSolid()-.5*_Beam[0].vecX()*_Beam[0].solidLength());
			_PtG.append(_Beam[0].ptCenSolid()+.5*_Beam[0].vecX()*_Beam[0].solidLength());	
		}
		_Pt0 = _Beam[0].ptCenSolid();	
		return;	
	}
// end on insert_______________________________________________________________________________________________


// coordSys
	Vector3d vx,vy,vz;
	vx = _X0;
	vy = _Y0;
	vz = _Z0;
	
// the beams
	Beam bm[0];
	bm = _Beam;
	Point3d ptCen = bm[0].ptCenSolid();

// make sure we 2 grips
	if (_PtG.length()<2)
	{
		eraseInstance();
		return;	
	}

// ints
	int nDistribution=sArDistribution.find(sDistribution,0);
	
// make sure the grips have an offset
	if (Vector3d(_PtG[0]-_PtG[1]).length()<dEps)
		_PtG[1] = _PtG[0]+vx*dEps;
		
// total length and max iteration steps		
	double dL = Vector3d(_PtG[0]-_PtG[1]).length();
	double dStep = U(1);
	int nMax = dL/dStep;
	
	
// allign vx in respect of the grips
	if (vx.dotProduct(_PtG[1]-_PtG[0])<0)
		vx*=-1;
	
// allign the vectors towards the face of a potential second beam
	if (bm.length()>1)
	{
		Point3d pt = Line(bm[1].ptCenSolid(),bm[1].vecX()).closestPointTo(ptCen);
		vz = bm[0].vecD(pt-ptCen);
		vy = vx.crossProduct(-vz);	
	}		
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);
	Point3d ptRef = ptCen+vy*dOffsetAxis;


// declare beam arrays
	Beam bmArThis[] = {bm[0]};
	Beam bmArOther[0];
	for (int i=1;i<bm.length();i++)
		bmArOther.append(bm[i]);
		
// compute the common profile
	PlaneProfile ppThis(CoordSys(ptCen,vx,vy,vz)),ppOther(CoordSys(ptCen,vx,vy,vz));
	Beam bmTest[0];
	bmTest = bmArThis;
	for (int k=0;k<2;k++)
	{
	// get brutto
		PlaneProfile pp;
		for (int i=0;i<bmTest.length();i++)
		{
			PlaneProfile ppTest = bmTest[i	].realBody().shadowProfile(Plane(ptCen,vz));	
			if (pp.area()<pow(dEps,2))
				pp=ppTest;
			else
				pp.unionWith(ppTest);
		}

	// scale to netto
		PLine plRings[]=pp.allRings();
		int bIsOp[] = pp.ringIsOpening();
		for(int r=0;r<plRings.length();r++)
			if (!bIsOp[r])
			{
			// scale the contour due to edge offsets
				PlaneProfile ppTmp(plRings[r]);
				ppTmp.shrink(dOffsetEdge);
				LineSeg ls = ppTmp.extentInDir(vx);
				double dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
				CoordSys cs;
				cs.setToAlignCoordSys(ls.ptMid(),vx,vy,vz,ls.ptMid(),vx*(dL+2*(dOffsetEdge-dOffsetEdgeLength))/dL,vy,vz);
				ppTmp.transformBy(cs);	
				if(k==0)
					ppThis.unionWith(ppTmp);	
				else
					ppOther.unionWith(ppTmp);										
			}
		
	// subtract all scaled holes
		for (int r=0;r<bIsOp.length();r++)
		{
			if (bIsOp[r])
			{
				PlaneProfile ppOp(plRings[r]);
				ppOp.shrink(-	dOffsetEdgeHole);
				if(k==0)
					ppThis.subtractProfile(ppOp);
				else
					ppOther.subtractProfile(ppOp);					
			}
		}	
		bmTest = bmArOther;
	}// next k
	
// the netto profile
	PlaneProfile ppNetto = ppThis;
	if (bm.length()>1)
		ppNetto.intersectWith(ppOther);
	
// Display
	Display dp(85);
	dp.draw(ppNetto,_kDrawFilled);	
	
	
	
	
		
// the tooling area
	double dXTool = U(20), dYTool=U(10);
	PLine plRec(vz);
	plRec.createRectangle(LineSeg(ptRef-vx*U(20000)+vy*(.5*dYTool+dEps),ptRef+vx*U(20000)-vy*(.5*dYTool+dEps)),vx,vy);
	ppNetto.intersectWith(PlaneProfile(plRec));			

	
// place start and end tool
	Point3d ptTool[0];
	Point3d ptStart = _PtG[0]+vy*dOffsetAxis+vx*dOffsetStart, ptEnd = _PtG[1]+vy*dOffsetAxis-vx*dOffsetEnd;
	
	Vector3d vxDistr = vx;
	Point3d pt = ptStart;
	for (int k=0;k<2;k++)
	{
		int n;
		plRec.createRectangle(LineSeg(ptRef-.5*(vx*dXTool+vy*dYTool),ptRef+.5*(vx*dXTool+vy*dYTool)),vx,vy);
		plRec.transformBy(pt-ptRef);
		PlaneProfile ppTest = ppNetto;
		ppTest.joinRing(plRec,_kSubtract);
		double dArea = ppNetto.area()-plRec.area();
		double dAreaTest = ppTest.area();	
		while (n<nMax && abs(dAreaTest-dArea)>dEps)
		{
			plRec.transformBy(vxDistr*dStep);
			n++;
			ppTest = ppNetto;
			ppTest.joinRing(plRec,_kSubtract);
			dAreaTest = ppTest.area();
		}
		
		dp.color(1);
		dp.draw(PlaneProfile(plRec),_kDrawFilled);
		
	// subtract increased from netto
		PlaneProfile ppRec(plRec);
		ppRec.shrink(-dOffsetEdgeHole);
		ppNetto.subtractProfile(ppRec);
	// collect tool point
		ptTool.append(PlaneProfile(plRec).extentInDir(vx).ptMid());	
		pt=ptEnd;
		vxDistr *=-1;
	}
	vxDistr = vx;
	
// requested distribution
	Point3d ptToolRequested[0];
	if (ptTool.length()>1)
	{
		ptStart = ptTool[0];
		ptEnd = ptTool[1];
		
		double d = abs(Vector3d(ptEnd-ptStart).length());

		int nQty = d/dOffsetDistribution+1;					
		double dMyOffset = dOffsetDistribution;
		if(nDistribution==1)
		{
			if(nQty<=0)nQty=1;
			dMyOffset =d/nQty;
			if(nQty>1) nQty++;
		}
		
		Point3d pt = ptStart;
		for (int p= 0;p<nQty;p++)
		{	
			ptToolRequested.append(pt);
			pt.transformBy(vxDistr*dMyOffset);
		}	
		//for (int i=0;i<ptToolRequested.length();i++)
		//	ptToolRequested[i].vis(94);		
		
		
	// store all holes. the direction flag will be reset if the requested location is not in same hole	
		PLine plRings[]=ppNetto.allRings();
		int bIsOp[] = ppNetto.ringIsOpening();	
		PLine plHoleReminder;
		
	// find closest possibility	
		int nDir; // direction flag
		for (int i=1;i<ptToolRequested.length()-1;i++)		
		{
			PLine plThisHole;
			for (int r=0;r<bIsOp.length();r++)
				if (bIsOp[r] && PlaneProfile(plRings[r]).pointInProfile(ptToolRequested[i])==_kPointInProfile)
					plThisHole = plRings[r];
			
			if (abs(plThisHole.area()-plHoleReminder.area())>dEps)
				nDir=0;	
			plHoleReminder = plThisHole;
			
			int n;
			plRec.createRectangle(LineSeg(ptRef-.5*(vx*dXTool+vy*dYTool),ptRef+.5*(vx*dXTool+vy*dYTool)),vx,vy);
			plRec.transformBy(ptToolRequested[i]-ptRef);
			
			PLine plRec1 = plRec;
			PLine plRec2 = plRec;
			
			PlaneProfile ppTest1 = ppNetto;
			PlaneProfile ppTest2 = ppNetto;
			ppTest1.joinRing(plRec,_kSubtract);
			ppTest2.joinRing(plRec2,_kSubtract);
			
			double dArea = ppNetto.area()-plRec.area();
			double dAreaTest1 = ppTest1.area();	
			double dAreaTest2 = ppTest2.area();
			
		// find closest possibility, preferrable against distribution direction to avoid less distribution points than requested	
			while (n<nMax && (abs(dAreaTest1-dArea)>dEps && abs(dAreaTest1-dArea)>dEps) )
			{
				// allow against distribution only if the last one was'nt against
				if(nDir>-1)
					plRec1.transformBy(-vxDistr*dStep);
				plRec2.transformBy(vxDistr*dStep);
				
				n++;
				ppTest1 = ppNetto;
				ppTest2 = ppNetto;
				ppTest1.joinRing(plRec1,_kSubtract);
				ppTest2.joinRing(plRec2,_kSubtract);
				dAreaTest1 = ppTest1.area();
				dAreaTest2 = ppTest2.area();
				
				if(abs(dAreaTest1-dArea)<dEps)
				{
					plRec = plRec1;
					nDir =-1;
					break;
				}
				else if(abs(dAreaTest2-dArea)<dEps)
				{
					plRec = plRec2;
					nDir=1;
					break;
				}				
			}

			if (_bOnDebug && nDir!=0)
			{
				String s = "against";
				if (nDir==1) s="in";
				reportNotice("\nLocation " + i +" shifted " + s + " distribution direction");
			}		
			
		// 	if the location was shifted against distribution direction the module needs to change as the distance
		// between two locations might be bigger tahn requested -> reposition all following requested grips 
			if (nDir==-1)
			{
				PlaneProfile ppRec(plRec);
				Point3d ptFrom, ptTo;
				ptFrom = ppRec.extentInDir(vx).ptMid();
				ptTo = ptToolRequested[ptToolRequested.length()-1];
				double d = abs(Vector3d(ptTo -ptFrom ).length());

				int nQtyRemain = nQty-i-1;
				if (nQtyRemain>0)
				{
					dMyOffset = d/(nQtyRemain);					
					if (_bOnDebug) reportNotice("\n   offset requested: " + dOffsetDistribution + " now changed to " + dMyOffset);
					
					Point3d pt = ptFrom;
					for (int p= 0;p<nQtyRemain;p++)
					{	
						pt.vis(i);
						ptToolRequested[p+i] = pt;//.vis(5);//.append(pt);
						pt.transformBy(vxDistr*dMyOffset);
					}	
				}
			}// END negative direction
		
		
			PlaneProfile ppRec(plRec);
			ppRec.shrink(-dOffsetEdgeHole);
			ppNetto.subtractProfile(ppRec);
			
			dp.color(1);
			dp.draw(PlaneProfile(plRec),_kDrawFilled);
			//plRec.vis(8);		
		}	// next i tool requested		
	}
// END requested distribution


//		PlaneProfile ppRec(plRec);
//		ppRec.shrink(-dOffsetEdgeHole);
//		ppNetto.subtractProfile(ppRec);

	dp.color(145);
	dp.draw(ppNetto,_kDrawFilled);
// tooling points
	for (int i=0;i<ptTool.length();i++)
		;//ptTool[i].vis(i);
			
	//ppOther.vis(1);

	
					

#End
#BeginThumbnail

#End
