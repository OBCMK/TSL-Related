#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   13.07.2010

/// <summary Lang=en>
/// This tsl converts any genbeam to a beam and applies a rabbet to a potential connection
/// between two beams.
/// During insert the program validates a connection if at least 25% of the corresponding edge length
/// intersects with the other potential genbeam.
/// Corners which resolve to multiple edges will receive an additional beamcut at the corner if the edge
/// orientation varies.
/// </summary>

/// <insert Lang=de>
/// Select a set of elements or select a set of intersecting genbeams
/// </insert>

/// <property "Side" Lang=en>
/// One can toggle the sides of the connection. It is the user's responsibility to validate the connections
/// after flipping sides.
/// </property>

/// <remark Lang=en>
/// The genbeams must intersect prior insertion
/// </remark>

/// <remark Lang=en>
/// The tool supports only single edges at the main faces of a genbeam. the genbeams must be of same thickness and
/// must be located in the same plane.
/// </remark>
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl converts any genbeam to a beam and applies a rabbet to a potential connection
/// between two beams.
/// During insert the program validates a connection if at least 25% of the corresponding edge length
/// intersects with the other potential genbeam.
/// Corners which resolve to multiple edges will receive an additional beamcut at the corner if the edge
/// orientation varies.
/// </summary>

/// <insert Lang=de>
/// Select a set of elements or select a set of intersecting genbeams
/// </insert>

/// <property "Side" Lang=en>
/// One can toggle the sides of the connection. It is the user's responsibility to validate the connections
/// after flipping sides.
/// </property>

/// <remark Lang=en>
/// The genbeams must intersect prior insertion
/// </remark>

/// <remark Lang=en>
/// The tool supports only single edges at the main faces of a genbeam. the genbeams must be of same thickness and
/// must be located in the same plane.
/// </remark>



/// History
/// Version 1.0   th@hsbCAD.de   13.07.2010
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(.1);
	
	String sArNY[] = { T("|No|"), T("|Yes|")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dAngle(0, 5, T("|Angle|"),_kAngle);
	PropDouble dOffsetAxis(1, U(0), T("|Offset from Axis|"));
	String sArSide[] = {T("|reference side|"), T("|opposite side|")};
	PropString sSide(0, sArSide, T("|Side|"));	
	//String sArConvert[]={T("|Beam|")};
	//Entity entArConvert[] = {Beam()};
		

// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();


// on insert
	if (_bOnInsert)
	{
		int nArZone[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
		PropInt nZone(0, nArZone, T("|Zone (Element selection only)|"),6);
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	

		PrEntity ssEl(T("|Select Elements or <Enter> to select genbeams|"), Element());
		Element el[0];
		if (ssEl.go())
			el = ssEl.elementSet(); 
		
		Entity ents[0];	
		if (el.length()<1)
		{	
			PrEntity ssE(T("|Select Beams, Sheets and/or Panels|"), GenBeam());
			if (ssE.go())
				ents = ssE.set(); 		
		}		

		Beam bmAll[0];
		Entity entsThis[0];
		int nQtyGroups = el.length();
		
		if (el.length()<1)
		{
			entsThis = ents;
			nQtyGroups =1;	
		}
		for (int g=0;g<nQtyGroups;g++)
		{
			if (el.length()>0)
			{
				GenBeam gbThis[]= el[g].genBeam(nZone);
				entsThis.setLength(0);
				for (int i=0;i<gbThis.length();i++)
					entsThis.append(gbThis[i]);	
			}
					
			// loop through entities and convert solid if required
			for (int i=0;i<entsThis.length();i++)
			{
				if (!entsThis[i].bIsKindOf(Beam()))
				{
					GenBeam gb = (GenBeam)entsThis[i];
					Vector3d vx,vy,vz;
					vx=gb.vecX();
					vy=gb.vecY();
					vz=gb.vecZ();
					
					Beam bmNew;
					bmNew.dbCreate(gb.realBody(),vx,vy,vz);
					bmNew.assignToGroups(gb);
					bmNew.setColor(gb.color());
					bmNew.setMaterial(gb.material());
					bmNew.setLabel(gb.label());
					bmNew.setSubLabel(gb.subLabel());
					bmNew.setGrade(gb.grade());
					
					entsThis[i] = bmNew;
					gb.dbErase();
					bmAll.append(bmNew);
				}
				else
				{
					Beam bm = (Beam)entsThis[i];
					bmAll.append(bm);
				}
			}

		
		// stopp
			if (bmAll.length()<2)
			{
				eraseInstance();
				return;			
			}	
			
		// set sorting direction from first genbeam
			Vector3d vx,vy,vz;
			vx=bmAll[0].vecX();
			vy=bmAll[0].vecY();
			vz=bmAll[0].vecZ();
			
			if (el.length()>0)
			{
				vx = el[g].vecX();
				vy = el[g].vecY();
				vz = el[g].zone(nZone).vecZ();	
			}
			
			
		// loop over all beams and both directions, an intersection is considered to be valid if it intersects in 25% width at axis line
			Vector3d vxView = vx;
			Vector3d vyView = vy;
			for(int n = 0;n <2;n++)	
			{
				for(int i = 0;i <bmAll.length()-1;i++)	
				{		
					PLine plRec(vz);
					Quader qdr = bmAll[i].quader();
					LineSeg lsQdr(qdr.ptOrg()-vxView*.5*qdr.dD(vxView)-vyView*.125*qdr.dD(vyView),qdr.ptOrg()+vxView*.5*qdr.dD(vxView)+vyView*.125*qdr.dD(vyView));
					plRec.createRectangle(lsQdr,vxView,vyView);
		
					//EntPLine epl0;
					//epl0.dbCreate(plRec);
					//epl0.setColor(1);
						
					PlaneProfile pp0(plRec);
					for(int j = i+1;j<bmAll.length();j++)	
					{
						if (i==j) continue;
						qdr = bmAll[j].quader();
						lsQdr= LineSeg( qdr.ptOrg()-vxView*.5*qdr.dD(vxView)-vyView*.125*qdr.dD(vyView),qdr.ptOrg()+vxView*.5*qdr.dD(vxView)+vyView*.125*qdr.dD(vyView));
						plRec.createRectangle(lsQdr,vxView,vyView);
						
						//EntPLine epl;
						//epl.dbCreate(plRec);
						
						PlaneProfile pp1(plRec);
						pp1.intersectWith(pp0);
			
						if (pp1.area()<dEps) continue;
						
						gbAr.setLength(0);
						gbAr.append(bmAll[i]);
						gbAr.append(bmAll[j]);
						
						if (vxView.dotProduct(gbAr[1].ptCen()-gbAr[0].ptCen())<0)
							gbAr.swap(0,1);
						
						
						tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance					
						
					}//next j
				}// next i
				vxView = vy;
				vyView = -vx;		
			}// next n	

		}// next g		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}

// validate
	if (_GenBeam.length()<2)
	{
		eraseInstance();
		return;	
	}
	
// swap side
	if (_kNameLastChangedProp == T("|Side|"))	
		_GenBeam.swap(0,1);
// flag static cut to be inserted
	int bInsertStaticCut;
	if (_kNameLastChangedProp ==  T("|Angle|") && dAngle == 0)	
		bInsertStaticCut=true;
	
	
		
	GenBeam gb[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];	
	for(int i = 0;i <_GenBeam.length();i++)
	{
		gb.append(_GenBeam[i]);
		ptOrg.append(gb[i].ptCen());	
		vx.append(gb[i].vecX());
		vy.append(gb[i].vecY());		
		vz.append(gb[i].vecZ());
		vx[i].vis(ptOrg[i], i);
		vy[i].vis(ptOrg[i], 3);
		vz[i].vis(ptOrg[i], 150);	
	}
	
// the refernce side
	int nArSide[] = {-1,1};
	int nSide = nArSide[sArSide.find(sSide)];	
	//int nOs = sArOs.find(sOs);
	
// validate axis offset
	if (.5*gb[0].dD(vz[0])-dOffsetAxis < dEps)
	{
		dOffsetAxis.set(0);
		reportMessage(TN("|Invalid offset.|") + " " + T("|The offset has been changed to|") + " " + dOffsetAxis);
	}	

// declare rings and openings
	PLine plRings[0];
	int nIsOp[0];
				
// get the shadow of genbeams
	PlaneProfile ppShadow[0];
	PLine plShadow[0];
	for(int i = 0;i <gb.length();i++)
	{
		PlaneProfile pp = gb[i].realBody().shadowProfile(Plane(ptOrg[0], vz[0]));
		
	// get bounding plines of genbeams and create pp from hull	
		PLine pl;
		double dMax;	
		plRings=pp.allRings();
		nIsOp=pp.ringIsOpening();
		dMax=0;	
		for(int r= 0;r<plRings.length();r++)
			if(dMax<plRings[r].area() && nIsOp[r] != TRUE)
			{
				dMax = plRings[r].area();
				pl = plRings[r]; 
			}
			
	// use the hull to respect toolings / realBody shape
		pl.createConvexHull(Plane(_Pt0,vz[0]),pl.vertexPoints(true));		
		
	// append to shadows	
		plShadow.append(pl);	
		ppShadow.append(PlaneProfile(pl));				
	}

// the amount of shadwos should match the amount genbeams
	if (ppShadow.length()<2) return;
	
// the main intersection should be found between genbeam 0 and genbeam 1		
	PlaneProfile ppInt=ppShadow[0];
	ppInt.intersectWith(ppShadow[1]);	
	
// Point on edge
	LineSeg ls = ppInt.extentInDir(vx[0]);
	Point3d pt =  plShadow[0].closestPointTo(ls.ptMid());	
	
// enlarge the contour to get a perp point
	PlaneProfile pp2=ppShadow[1];
	pp2.shrink(-U(1));
	PLine pl2, plRings2[] = pp2.allRings();
	if (plRings2.length() > 0)
	{
		pl2 = plRings2[0];
		//pl2.vis(3);	
	}
	else
	{
		reportNotice("\nError while computing the orientation");
		return;;
	}
						
// a Point on the outer edge to get the edge vectors
	Point3d pt2 =  pl2.closestPointTo(pt);
	//pt2.vis(56);
	
	Vector3d vyC = pt -pt2;	vyC.normalize();	vyC.vis(pt,2);
	Vector3d vxC = vz[0].crossProduct(vyC);	vxC.vis(pt,1);	
	Vector3d vzC =vxC.crossProduct(vyC);		vzC.vis(pt,150);
	pt.vis(3);	

	pt = pt-vz[0]*(vz[0].dotProduct(pt-ptOrg[0])-.5*gb[0].dD(vz[0]));
	pt.vis(1);	
	

// axis of intersection
	LineSeg lsAxis = ppInt.extentInDir(vxC);
	_Pt0 = lsAxis.ptMid();
	lsAxis.vis(5);

// get width
	double dX = abs(vxC.dotProduct(lsAxis.ptStart()-lsAxis.ptEnd()));
	double dY = abs(vyC.dotProduct(lsAxis.ptStart()-lsAxis.ptEnd()));
	double dZ = gb[0].dD(vz[0]);

	// rotation
	CoordSys csRot;
	csRot.setToRotation(dAngle,vxC,pt);
		
	Vector3d vzCut = vyC;
	vzCut.transformBy(csRot);
	//vzCut.vis(_Pt0,23);
	
	// the beamcut point
	Point3d ptBc = pt - vyC*.5*dY-vz[0]*gb[0].dD(vz[0])/2;
	ptBc.transformBy(vz[0]*dOffsetAxis);
	dY = abs(vzCut.dotProduct(pt-ptBc))*2;
	//ptBc.vis(20);

	if (dX>0 && dY>0 && dZ>0)
	{
		csRot.setToRotation(dAngle,vxC,ptBc);
		BeamCut bc(ptBc,vxC,vyC,vz[0], dX, dY, dZ,0,0,1);
		bc.transformBy(csRot);
		//bc.cuttingBody().vis(3);	
		gb[1].addTool(bc);
		if (bInsertStaticCut)
			gb[1].addToolStatic(Cut(pt-vzCut*dY,-vzCut),0);				
		else if (dAngle !=0)
			gb[1].addTool(Cut(pt-vzCut*dY,-vzCut),0);
		
		bc = BeamCut (ptBc,vxC,vyC,vz[0], dX, dY, dZ,0,0,-1);
		bc.transformBy(csRot);
		//bc.cuttingBody().vis(4);
		gb[0].addTool(bc);
		if (bInsertStaticCut)
			gb[0].addToolStatic(Cut(pt,vzCut),0);				
		else if (dAngle !=0)
			gb[0].addTool(Cut(pt,vzCut),0);		
	}
	
	Display dp(3);
	PLine plSymbol(vxC);
	plSymbol.addVertex(pt);
	plSymbol.addVertex(pt-vzC*vzC.dotProduct(pt-ptBc));
	plSymbol.addVertex(pt-vzC*vzC.dotProduct(pt-ptBc)-vzCut*dY);
	plSymbol.addVertex(pt-vzC*2*vzC.dotProduct(pt-ptBc)-vzCut*dY);
	dp.draw(plSymbol);
		

// publish edge info to others
	Map mapEdge;
	PLine plRec(vzC);
	plRec.createRectangle(lsAxis,vxC,vyC);
	mapEdge.setEntity("gb0",gb[0]);
	mapEdge.setEntity("gb1",gb[1]);
	mapEdge.setPoint3d("ptRef", pt);
	mapEdge.setVector3d("vxC", vxC);
	mapEdge.setVector3d("vyC", vyC);
	mapEdge.setVector3d("vzC", vzC);	
	mapEdge.setPoint3d("ptStart", lsAxis.ptStart());	
	mapEdge.setPoint3d("ptEnd", lsAxis.ptEnd());		
	mapEdge.setPLine("plInt", plRec);	
	_Map.setMap("thisEdge", mapEdge);	
	
// collect edges from others, loop both beams
	for(int i = 0;i <2;i++)		
	{
		Entity entTools[] = gb[i].eToolsConnected();
		for(int t = 0;t<entTools.length();t++)
		{
			if (!entTools[t].bIsKindOf(TslInst()))continue;
			TslInst tsl = (TslInst)entTools[t];
			if ((tsl.scriptName()!=scriptName() && !_bOnDebug) || tsl == _ThisInst) {continue;}	
			tsl.ptOrg().vis(211);
			
		// test for interference with stored edge data
			Map mapOtherEdge = tsl.map().getMap("thisEdge");
			PlaneProfile ppOther(mapOtherEdge.getPLine("plInt"));
			ppOther.intersectWith(PlaneProfile(plRec));
			ppOther.vis(6);
			
		// see if both transformed ref points are within this contour
			int bIsInThis, bIsInOther;
			if (ppShadow[i].pointInProfile(pt+vyC*dEps)==_kPointInProfile)	bIsInThis=true;
			if (ppShadow[i].pointInProfile(mapOtherEdge.getPoint3d("ptRef")+mapOtherEdge.getVector3d("vyC")*dEps)==_kPointInProfile)	bIsInOther=true;
			if (bIsInThis==bIsInOther)	{continue;}
		
			
			//Vector3d vzOther = mapOtherEdge.getVector3d("vzC")*nSide;
			//if (vzOther.isCodirectionalTo(vzC)) continue;
	
			LineSeg lsOther = ppOther.extentInDir(vxC);
			lsOther .vis(1);			
		// test shape of intersection
			PLine plTest(vzC);
			plTest.createRectangle(lsOther,vxC,vyC);
			PlaneProfile ppTest(plTest);
			ppTest.unionWith(ppOther);
			// squared
			if (abs(ppTest.area()-ppOther.area())<dEps)
			{
				// build vectors from intersection direction to enlarge the beamcut over the extents of the genbeam
				Vector3d vxBc,vyBc;
				vxBc = vxC;
				vyBc = mapOtherEdge.getVector3d("vxC");
				if (vxBc.dotProduct(lsOther.ptMid()-pt)<0) vxBc*=-1;
				if (vyBc.dotProduct(lsOther.ptMid()-mapOtherEdge.getPoint3d("ptRef"))<0) vyBc*=-1;
				vxBc.vis(lsOther.ptMid(),1);
				vyBc.vis(lsOther.ptMid(),3);
					
				dX = abs(vxBc.dotProduct(lsOther .ptStart()-lsOther .ptEnd()));
				dY = abs(vyBc.dotProduct(lsOther .ptStart()-lsOther .ptEnd()));			
				dZ = U(10000);
				if (dX>0 && dY>0 && dZ>0)
				{
					BeamCut bc(lsOther.ptMid(),vxBc,vyBc,vz[0], dX*2, dY*2, dZ,0,0,0);
					bc.transformBy(vxBc*.5*dX + vyBc*.5*dY);

					bc.cuttingBody().vis(167);
					gb[i].addTool(bc);
				}	
			}
			// other shape
			else
			{
				plRings = ppTest.allRings();
				nIsOp = ppTest.ringIsOpening();
				double dMax;
				PLine plFp;	
				for(int r= 0;r<plRings.length();r++)
					if(dMax<plRings[r].area() && nIsOp[r] != TRUE)
					{
						dMax = plRings[r].area();
						plFp= plRings[r]; 
					}				
				FreeProfile fp(plFp,ppOther.extentInDir(vxC).ptMid());
				gb[i].addTool(fp);
			}
			assignToGroups(gb[i]);				
		}		
		
		
	}
	

#End
#BeginThumbnail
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
%HH`__]FB
`

#End
