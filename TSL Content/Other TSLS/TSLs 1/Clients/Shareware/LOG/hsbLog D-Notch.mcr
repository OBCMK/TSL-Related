#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   02.06.2010
/// milling contour fixed

/// This Tsl creates an D-Log connection between two log elements and/or two logs
/// In log mode it analyzes the extrusion profile of the logs and assumes that the greatest
/// arc of the bounding polyline is considered to be the D-Log profile.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates an D-Log connection between two log elements and/or two logs
/// In log mode it analyzes the extrusion profile of the logs and assumes that the greatest
/// arc of the bounding polyline is considered to be the D-Log profile.
/// </summary>

/// <insert=en>
/// Insertion is supported in two different ways:
/// 1) One can select multiple elements and for each potential connection a wall/wall connector will be inserted.
///    This connector will trigger the insertion of all log/log tsl's which will perform the notching itself.
/// 2) Pressing <Enter> without selecting elements will allow the selection of two logs to insert a log/log instance
/// </insert>

/// <command name="Flip Side" Lang=en>
/// The context command allows to flip the orientation of the connection. The element or log which is selected at first
/// is considered to be the D-Log tool for the other part of the connection
///</command>

/// History
/// Version 1.1   th@hsbCAD.de   02.06.2010
/// milling contour fixed
/// Version 1.0   th@hsbCAD.de   17.03.2010
/// initial version


// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	
	String propS[0],propD[0],propN[0];
	
	propD.append(T("|Depth|") + " " + T("|Front|"));	
	PropDouble dDepthFront(0, U(0),propD[propD.length()-1]);	
	dDepthFront.setDescription(T("|Defines the depth on the side of the profile|"));

	propD.append(T("|Width|") + " " + T("|Side|"));	
	PropDouble dWidthSide(1, U(0),propD[propD.length()-1]);		
	dWidthSide.setDescription(T("|Defines the width of the beamcut on the back side of the profile|"));
		
	propD.append(T("|Depth|") + " " + T("|Back|"));	
	PropDouble dDepthBack(2, U(5),propD[propD.length()-1]);	
	dDepthBack.setDescription(T("|Defines the depth on the back side of the profile|"));
	
	propD.append(T("|Depth|") + " " + T("|Bottom|"));	
	PropDouble dDepthBottom(3, U(30),propD[propD.length()-1]);	
	dDepthBottom.setDescription(T("|Defines the depth of the beamcut on the lower side of the beam|"));
	
	propD.append(T("|Depth|") + " " + T("|Top|"));	
	PropDouble dDepthTop(4, U(40),propD[propD.length()-1]);	
	dDepthTop.setDescription(T("|Defines the depth of the beamcut on the upper side of the beam|"));

	PropString sLayerGroup(1, "T", T("|Group, Layername or Zone Character|"));	
		
	propS.append(T("|Dimstyle|"));	
	PropString sDimStyle(0,_DimStyles,propS[propS.length()-1]);	

	propN.append(T("|Color|"));	
	PropInt nColor(0, 3, propN[propN.length()-1]);	


// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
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
		PropDouble dStartHeight(5,U(0), T("|Start at Height|"));
		dStartHeight.setDescription(T("|Logs intersecting this start height will be taken for connection|"));	
		PropDouble dEndHeight(6,U(0), T("End at Height") + " " + T("(0 = full height)"));
		dEndHeight.setDescription(T("|Logs intersecting this end height will be taken for connection|"));	
		
		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);			
		
		PrEntity ssE(T("|Select elements|") + ", " + T("|<Enter> to select individual logs|"), ElementLog());
		Element el[0];
		if (ssE.go())
			_Element = ssE.elementSet(); 		

		// select beams
		if (_Element.length()<1)
		{
			_Beam.append(getBeam(T("Select first log")));
			_Beam.append(getBeam(T("Select second log")));	
		}
		else
		{
			// loop all elements to find intersecting	
			for (int i=0;i<_Element.length()-1;i++)
				for (int j=i+1;j<_Element.length();j++)
				{
					// test intersection
					PlaneProfile pp1(_Element[i].plOutlineWall());
					PlaneProfile pp2(_Element[j].plOutlineWall());
					pp1.intersectWith(pp2);
					if (pp1.area()>pow(dEps,2) && _Element[i].vecX().isPerpendicularTo(_Element[j].vecX()))	
					{
						entAr.setLength(0);
						entAr.append(_Element[i]);
						entAr.append(_Element[j]);
						ptAr.setLength(0);
						ptAr.append(pp1.extentInDir(_XW).ptMid());
					// create tsl
						tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance													
					}
				}
			eraseInstance();	
		}
		return;	
	}
// end on insert_______________________________________________________________________________________________
			
// detect mode from linked entities
	int nMode;
	if (_Element.length() > 1)	
		nMode = 1;
	else if (_Beam.length() > 1)
		nMode = 2;
	else
	{
		eraseInstance();
		return;	
	}			

// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}

// assignment
	if (sLayerGroup != "")
	{
		Entity ent;
		if(nMode==1) ent = _Element[0]; // assign your entity here
		else if(nMode==2) ent = _Beam[0];
		// find group name
		int bFound;
		Group grAll[] = Group().allExistingGroups();
		for (int i=0;i<grAll.length();i++)
			if (grAll[i].name() == sLayerGroup)
			{
				bFound=true;
				grAll[i].addEntity(_ThisInst,TRUE,0,'T');
				break;	
			}
	
		// no valid groupname found, assuming it is a layername
		if (!bFound)
		{
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	
		// group assignment via entity
			String sGroupChars[] = {	'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
			}
		// create a new layer and/or assign it to it
			else
				assignToLayer(sLayerGroup);
		}
	}


	
// ints	
	int bFlipDir = _Map.getInt("flipDir");

// add triggers
	String sTrigger[] = {T("|Flip Side|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 flip side
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		if (bFlipDir) bFlipDir=false;
		else bFlipDir=true;
		_Map.setInt("flipDir",bFlipDir);
	}

// mode 1: element mode
	if(nMode==1)
	{
		PropDouble dStartHeight(5,U(0), T("|Start at Height|"));
		dStartHeight.setDescription(T("|Logs intersecting this start height will be taken for connection|"));	
		PropDouble dEndHeight(6,U(0), T("End at Height") + " " + T("(0 = full height)"));
		dEndHeight.setDescription(T("|Logs intersecting this end height will be taken for connection|"));	
				

	// test intersection
		PlaneProfile pp1(_Element[0].plOutlineWall());
		PlaneProfile pp2(_Element[1].plOutlineWall());
		pp1.intersectWith(pp2);		
		_Pt0 = pp1.extentInDir(_XW).ptMid();

	// standards
		Element el[0];
		el = _Element;
		if(bFlipDir)el.swap(0,1);
		
	// coordSys
		Vector3d vx,vy,vz;
		vx = el[0].vecX();
		vy = el[0].vecY();
		vz = el[0].vecZ();
		vx.vis(_Pt0, 1);
		vy.vis(_Pt0, 3);
		vz.vis(_Pt0, 150);
	
	// Display
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		
	// intersection body
		PLine plThis(vy);
		PLine plRings[]=pp1.allRings();
		int bIsOp[] = pp1.ringIsOpening();
		for(int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plThis.area()<plRings[r].area())
				plThis=plRings[r];	
		plThis.transformBy(vy*dStartHeight);
		Body bdInt(plThis,vy*U(10000),1);
		if (dEndHeight>0)
			bdInt.addTool(Cut(_Pt0+vy*dEndHeight,vy),0);
		bdInt.vis(6);

	// creation flag for clones
		int bCreated = _Map.getInt("created");
		if (_bOnElementDeleted || _bOnElementDeleted || _bOnDbCreated)
		{
			bCreated = false;	
			_Map.setInt("created",bCreated);		
		}

	// wait until the logs are present for both elements
		Beam bm0[0], bm1[0];
		bm0 = el[0].beam();
		bm1 = el[1].beam();
		if (bm0.length()<1 || bm1.length()<1)
		{
			
			LineSeg ls = pp1.extentInDir(vx);
			double dTxtH =.75*abs(vz.dotProduct(ls.ptStart()-ls.ptEnd())); 
			dp.textHeight(dTxtH);			
			dp.draw("D",_Pt0,vx,-vz,-0.2,0);
			return;			
		}
	// filter beams intersecting the bdInt
		Beam bmThis[0], bmOther[0];
		for(int i=0;i<bm0.length();i++)
			if (bm0[i].envelopeBody().hasIntersection(bdInt))
				bmThis.append(bm0[i]);	
		for(int i=0;i<bm1.length();i++)
			if (bm1[i].envelopeBody().hasIntersection(bdInt))
				bmOther.append(bm1[i]);			
	
	// connect every bmThis with the other above and below
		if (!bCreated)
		{
			for(int i=0;i<bmThis.length();i++)
			{
				Beam bmThisOther[0];	
				bmThisOther.append(bmThis[i].filterBeamsCapsuleIntersect(bmOther));
				for(int b=0;b<bmThisOther.length();b++)
				{
					entAr.setLength(0);	
					bmAr.setLength(0);
					bmAr.append(bmThis[i]);
					bmAr.append(bmThisOther[b]);
				// create tsl
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new inst	
					bCreated = true;	
					_Map.setInt("created",bCreated);		
				}// next b
			}// next i
		}
				
	// draw
		// display silent when created
		if (!bCreated)
			dp.draw("D",_Pt0,vx,-vz,0,0);			
	}
	
// mode 2: log mode
	else if(nMode==2)
	{
	// get the beams
		Beam bmThis, bmOther, bm[0], bmOthers[0];
		bm = _Beam;//_ZW.filterBeamsPerpendicularSort(_Beam);
		if (bm.length()<2)
		{
			reportMessage("\n" + T("|No valid selection set.|") + " " + T("|Tool will be deleted.|"));
			eraseInstance();
			return;				
		}
	
		bmThis = _Beam[0];
		for(int i=1;i<bm.length();i++)
			if (!bmThis.vecX().isParallelTo(bm[i].vecX()))
				bmOthers.append(bm[i]);
	// filter intersecting beams
		bm = bmThis.filterBeamsCapsuleIntersect(bmOthers);	
		if (bm.length()<1)
		{
			reportMessage("\n" + T("|No intersection found.|") + " " + T("|Tool will be deleted.|"));
			eraseInstance();
			return;				
		}
		bmOther = bm[0];
	
	// store in array
		bm.setLength(0);
		bm.append(bmThis);
		bm.append(bmOther);
		
	// flip orientation
		if(bFlipDir) bm.swap(0,1);	
		
		_Pt0 = Line(bm[0].ptCenSolid(),bm[0].vecX()).intersect(Plane(bm[1].ptCenSolid(),bm[1].vecD(bm[0].vecX())),0);
	// collect arcs and direction of arcs
		PLine plArArcs[2];
		Vector3d vxArArcs[2];
		PlaneProfile ppArExtr[0];
		
		int nIndex[] = {0,1};
		for(int i=0;i<2;i++)
		{
			Vector3d vx,vy,vz;
		// vz points always to the connection	
			vz = bm[0].vecD(_ZW);
			if (vz.dotProduct(bm[nIndex[1]].ptCen()-bm[nIndex[0]].ptCen())<0)
				vz*=-1;

			vy = vz.crossProduct(bm[i].vecX());
			vx = bm[i].vecX();

			//vx.vis(bm[i].ptCen(), 1);
			//vy.vis(bm[i].ptCen(), 3);
			//vz.vis(bm[i].ptCen(), 150);
					
		// get the profile and build a vector which points to it's side
			ExtrProfile extr(bmOther.extrProfile());
			PlaneProfile ppExtr = extr.planeProfile();
			ppExtr.transformBy(CoordSys(bm[i].ptCen(),bm[i].vecY(),bm[i].vecZ(),bm[i].vecX()));	
			//ppExtr.vis(i);

		// get biggest ring	
			PLine plThis(vy);
			PLine plRings[]=ppExtr.allRings();
			int bIsOp[] = ppExtr.ringIsOpening();
			for(int r=0;r<plRings.length();r++)
				if (!bIsOp[r] && plThis.area()<plRings[r].area())
					plThis=plRings[r];				
			//plThis.vis(i);		

		// find arc segments of this pline
			Point3d ptEnvelope[] = plThis.vertexPoints(false);
		// collect linesegments which are not on box and/or bulges of contour
			PLine plArcs[0];
			Point3d ptArCenter[0];
			double dArRadius[0];
							
			for (int j=0;j<ptEnvelope.length()-1;j++)
			{
				Vector3d vxSeg, vySeg;
				Point3d pt[0],ptAver,pt3;
				pt.append(ptEnvelope[j]);
				pt.append(ptEnvelope[j+1]);		
				ptAver = (pt[0]+pt[1])/2;

				
				vxSeg = pt[0]-pt[1];
				//ls.ptStart()-ls.ptEnd();
				double dL = vxSeg.length();
				vxSeg.normalize();
				
				double d1, d2;
				d1 = plThis.getDistAtPoint(pt[0]);
				d2 = plThis.getDistAtPoint(pt[1]);
				if (j == ptEnvelope.length()-2)		
					d2 = plThis.length();
					
				double dDist = (d1+d2)/2;
				pt3 = plThis.getPointAtDist(dDist);	
				
				if (Vector3d(pt3 - ptAver).length() > dEps)
				{
				   Vector3d vec12 = pt[1]-pt[0];
				   Vector3d vec13 = pt3-pt[0];
				   Vector3d vec23 = pt3-pt[1];
				   double dDist12 = vec12.length(); // if (dDist12<dEps) return 0d; // 0 means straight line
				   double dDist13 = vec13.length();  //if (dDist13<dEps) return 0d; // 0 means straight line
				   double dDist23 = vec23.length();  //if (dDist23<dEps) return 0d; // 0 means straight line
					vec12.normalize();
					vec23.normalize();	 
					double dCross = vec12.crossProduct(vec23).length(); // vectors are normalized, so dCross is signed sin.
		
					if (dDist12>dEps && dDist13>dEps && dDist23>dEps && abs(dCross)>dEps) 
					{
						double dSignedRadius = (0.5*dDist13)/dCross; 
						Vector3d vCenter = ptAver-pt3; vCenter.normalize();
						
					// determine concave/convex: default concave = 1
						Point3d ptCenter = pt3+vCenter*dEps;
						int nFlip = 1;
						if (PlaneProfile(plThis).pointInProfile(ptCenter)== _kPointInProfile)	
							 nFlip *=-1;			
						ptCenter =pt3+vCenter*dSignedRadius;
						
					// big circle	
						PLine plCirc(vx);
						plCirc.createCircle(pt3+vCenter*dSignedRadius,vx,dSignedRadius);
						//plCirc.vis(nFlip);	
	
					// arc
						double dToolDiam = U(40);
						Point3d ptClosest = plCirc.closestPointTo(ptAver);
						Vector3d vxArc = ptClosest-ptCenter;
						vxArc.normalize();
						PLine plArc(vx);
						//plArc.addVertex(pt[0]-vxArc*dToolDiam);
						plArc.addVertex(pt[0]);
						plArc.addVertex(pt[1], ptClosest);
						//plArc.addVertex(pt[1]-vxArc*dToolDiam);
						//plArc.close();
						//plArc.vis(4);

	
					// store the radius
						ptCenter.vis(1);
						ptArCenter.append(ptCenter);
						dArRadius.append(dSignedRadius);
						plArcs.append(plArc);
					}	
				}// end if not straight segment			
			}// next j point on plThis	
			
		// get the biggest arc
			PLine plArc;
			for (int j=0;j<plArcs.length();j++)	
				if (plArc.area()<plArcs[j].area())
					plArc = plArcs[j];
			//plArc.vis(4);	
			Point3d ptArc[0];
			ptArc= plArc.vertexPoints(true);	

		// the direction of the arc
			Point3d ptClosest;
			ptClosest.setToAverage(ptArc);
			ptClosest = plArc.closestPointTo(ptClosest);
			Vector3d vxArc = bm[i].vecD(ptClosest-bm[i].ptCen());
			// align to the arc and make sure it's orthogonal
			if (vxArc.dotProduct(vy)<0)
			{
				vy*=-1;
				vx*=-1;
			}

				
		// subtract from ppExtr
			ppExtr.joinRing(plArc,_kSubtract);			
			ppExtr.vis(6);

		// store arrays
			vxArc.vis(bm[i].ptCen(),3);		
			//plArc.vis(i);
			plArArcs[i] =plArc;
			vxArArcs[i]= vxArc;
			ppArExtr.append(ppExtr);
		// swap the index
			nIndex.swap(0,1);		
		}// next i
	
// start tooling	
		Vector3d vx,vy,vz, vzC;
		// vx points towards this profile
		// vy points towards other profile
		if (vxArArcs[0].bIsZeroLength())
			vx = bm[0].vecY();
		else
			vx = vxArArcs[0];
		vy = bm[0].vecX();
		if (vy.dotProduct(vxArArcs[1])<0)
			vy*=-1;	
		vz = vx.crossProduct(vy);
		
		vzC = vz;
		if (vzC.dotProduct(bm[1].ptCenSolid()-bm[0].ptCenSolid())<0)
			vzC*=-1;
		vx.vis(bm[0].ptCen(), 1);
		vy.vis(bm[0].ptCen(), 3);
		vz.vis(bm[0].ptCen(), 150);
		vzC.vis(bm[0].ptCen()+vy*U(20), 20);		
		
	// collect extremes, index 0 is closest to connection
		Point3d ptExtremeThis[0],ptExtremeOther[0];
		ptExtremeThis.append(bm[0].realBody().extremeVertices(-vzC));
		ptExtremeOther.append(bm[1].realBody().extremeVertices(vzC));
		if (ptExtremeOther.length()<1 || ptExtremeThis.length()<1)return; // should not happen
		ptExtremeOther[1].vis(6);
		ptExtremeThis[0].vis(211);		
		
	// the ref point on the d-profile	
		Point3d ptRef = _Pt0 + vy*.5*bm[1].dD(vy);
		//ptRef.vis(2);	

	// d-log profile on other beam
		if (dDepthFront>0 && plArArcs[0].vertexPoints(true).length()>1)
		{
			// redefine the arc with a start and end segment
			PLine plArc = plArArcs[0];
			Point3d ptArc[0];
			ptArc= plArc.vertexPoints(true);	
			Point3d ptClosest;
			ptClosest.setToAverage(ptArc);
			ptClosest = plArc.closestPointTo(ptClosest);
			plArc = PLine(-vy);
			double dToolDiam=U(40);
			plArc.addVertex(ptArc[0]-vx*(dToolDiam+dEps));
			plArc.addVertex(ptArc[0]);
			plArc.addVertex(ptArc[1],ptClosest);			
			plArc.addVertex(ptArc[1]-vx*(dToolDiam+dEps));
			plArc.close();
			plArc.vis(2);

			Point3d pnts[0];
			plArc.transformBy(vy*vy.dotProduct(ptRef-plArc.ptStart()));
			plArc.close();
			plArc.vis(0);

			FreeProfile fp(plArc, pnts );
			fp.transformBy(vy*vy.dotProduct(ptRef-plArc.ptStart()));
			fp.setCncMode(_kFingerMill);
			fp.setDepth(dDepthFront);
			bm[1].addTool(fp);
		}
	// get reaimimg profile			
		if (ppArExtr[0].area()>pow(dEps,2))
		{
			LineSeg lsExtr= ppArExtr[0].extentInDir(vx);
			lsExtr.vis(2);
				
		// size of tools
			double dX, dY, dZ;
			dX = abs(vx.dotProduct(lsExtr.ptStart()-lsExtr.ptEnd()));
			dZ = abs(vz.dotProduct(lsExtr.ptStart()-lsExtr.ptEnd()));			
			dY = 2*dDepthFront;			

		// test amount of these tools on this to decide if the tools need to be applied as beamcuts
			Entity entToolsThis[0];
			entToolsThis= bm[0].eToolsConnected();
			int bAddBeamcutThis;
			for (int i=0;i<entToolsThis.length();i++)
			{
				TslInst tsl = (TslInst)entToolsThis[i];
				if (tsl.bIsValid() && tsl.scriptName() == scriptName() && 
					tsl != _ThisInst && vx.dotProduct(_Pt0-tsl.ptOrg())<dEps)
				{
					bAddBeamcutThis=true;
					break;
				}
			}

		// test amount of these tools on other to decide if the tools need to be applied as beamcuts
			Entity entTools[0];
			entTools= bm[1].eToolsConnected();
			int bAddBeamcutOther;
			for (int i=0;i<entTools.length();i++)
			{
				TslInst tsl = (TslInst)entTools[i];
				if (tsl.bIsValid() && tsl.scriptName() == scriptName() && 
					tsl != _ThisInst && vx.dotProduct(_Pt0-tsl.ptOrg())<dEps)
				{
					bAddBeamcutOther=true;
					break;
				}
			}
			if (_bOnDebug)
				reportNotice("\n Add Beamcuts this:" + bAddBeamcutThis + " other:" + bAddBeamcutOther );
		// apply beamcut for halflog being involved	
			if (abs(vzC.dotProduct(ptExtremeThis[0]-ptExtremeOther[1]))<dEps ||
				abs(vzC.dotProduct(ptExtremeThis[1]-ptExtremeOther[0]))<dEps)
				bAddBeamcutOther=true;
			
			
		// ref points	
			Point3d ptHsFront = lsExtr.ptMid()+vy*vy.dotProduct(ptRef-lsExtr.ptMid())-vy*dDepthFront;
			ptHsFront .vis(2);
			Point3d ptHsBack = lsExtr.ptMid()+vy*vy.dotProduct(ptRef-lsExtr.ptMid())-vy*(bm[1].dD(vy)-dDepthBack);
			ptHsBack .vis(2);		
			
			if (bAddBeamcutOther)
			{	
			// Beamcut front side other				
				dZ = U(2000);				
				if (dX>0 && dY>0 && dZ>0)
				{
					BeamCut bc(ptHsFront, vx, vzC, -vy, dX, dZ, dY,0,0,-1);
					bc.cuttingBody(4);
					bm[1].addTool(bc);
				}	
			// Beamcut back side other
				dY = 2*dDepthBack;				
				if (dX>0 && dY>0 && dZ>0)
				{
					BeamCut bc(ptHsBack , vx, vzC, vy, dX, dZ, dY,0,0,-1);
					bc.cuttingBody(4);
					bm[1].addTool(bc);
				}					
			}
			else
			{
			// Housing front side other	
				if (dX>0 && dY>0 && dZ>0)
				{
					House hsFront(ptHsFront , vx, vzC, -vy, dX, dZ, dY+dEps,0,0,-1);
					hsFront.setEndType(_kFemaleSide);
					hsFront.setRoundType(_kRounded);
					//hsFront.cuttingBody().vis(6);
					bm[1].addTool(hsFront);
				}		
	
			// Housing back side other
				dY = 2*dDepthBack;				
				if (dX>0 && dY>0 && dZ>0)
				{
					House hs(ptHsBack , vx, vzC, vy, dX, dZ, dY+dEps,0,0,-1);
					hs.setEndType(_kFemaleSide);
					hs.setRoundType(_kRounded);
					bm[1].addTool(hs);
				}
			}

		// Beamcut
			Point3d ptBc =(ptHsFront+ptHsBack)/2+vx*.5*dWidthSide;
			ptBc.transformBy(vzC*(vzC.dotProduct(bm[1].ptCenSolid()-ptBc)-.5*bm[1].dD(vzC)));
			ptBc.vis(2);
			dX -= dWidthSide;
			dY = U(1000);
			dZ = 2*dDepthBottom;
			if (!vz.isCodirectionalTo(vzC)) dZ = 2*dDepthTop;				
			if (dX>0 && dY>0 && dZ>0)
			{
				BeamCut bc(ptBc, vx, vzC, vy, dX, dZ, dY+dEps,0,0,0);
				bm[1].addTool(bc);
				
				BeamCut bc2(ptBc+vzC*.5*dZ, vy, vzC, vx, dX, dZ, dY,0,1,0);
				bm[0].addTool(bc2);								
			}

		// house or beamcut: dependent from qty of linked others
			Point3d ptHsFrontThis = ptHsFront +vx*(vx.dotProduct(_Pt0-ptHsFront)+.5*bm[0].dD(vx)-dDepthFront);
			ptHsFrontThis.transformBy(vz*(vz.dotProduct(ptExtremeOther[0]-ptHsFrontThis)));
			ptHsFrontThis.vis(2);	
			
			Point3d ptHsBackThis = ptBc -vx*(vx.dotProduct(ptBc-_Pt0)+.5*bm[0].dD(vx)-dDepthBack);
			ptHsBackThis .transformBy(vz*vz.dotProduct(ptExtremeOther[0]-ptHsBackThis ));	
			
			if (bAddBeamcutThis)//bmOthers.length()>1)
			{
			// Beamcut front side this				
				dX = 2*dDepthFront+dEps;
				dY = bm[1].dD(vy)-dDepthFront;
				dZ = U(2000);				
				if (dX>0 && dY>0 && dZ>0)
				{
					BeamCut bc(ptHsFrontThis, vy, vzC, -vx, dY, dZ, dX,-1,0,-1);
					bm[0].addTool(bc);
				}	

			// Beamcut back side this
				dX = dDepthBack*2+dEps;
				dY = abs(vy.dotProduct(ptHsFront-ptHsBack));	
				dZ = U(2000);		
				if (dX>0 && dY>0 && dZ>0)
				{
					BeamCut bc(ptHsBackThis, vy, vzC, vx, dY, dZ, dX,0,0,-1);
					//bc.cuttingBody().vis(5);
					bm[0].addTool(bc);	
				}							
			}
			else
			{
			// Housing front side this
				dX = 2*dDepthFront;
				dY = bm[1].dD(vy)-dDepthFront;
				dZ = bm[1].dD(vz);
				if (dX>0 && dY>0 && dZ>0)
				{
					House hsFront(ptHsFrontThis, vy, vzC, -vx, dY, dZ, dX+dEps,-1,1,-1);
					hsFront.setEndType(_kFemaleSide);
					hsFront.setRoundType(_kRounded);
					//hsFront.cuttingBody().vis(6);
					bm[0].addTool(hsFront);
				}	
				
			// Housing back side this
				Point3d ptHsBackThis = ptBc -vx*(vx.dotProduct(ptBc-_Pt0)+.5*bm[0].dD(vx)-dDepthBack);
				ptHsBackThis .transformBy(vz*vz.dotProduct(ptExtremeOther[0]-ptHsBackThis ));
				dX = 2*dDepthBack;
				dY = abs(vy.dotProduct(ptHsFront-ptHsBack));	
				dZ = bm[1].dD(vz);			
				if (dX>0 && dY>0 && dZ>0)
				{
					House hs(ptHsBackThis, vy, vzC, vx, dY, dZ, dX,0,1,-1);
					hs.setEndType(_kFemaleSide);
					hs.setRoundType(_kRounded);
					//hs.cuttingBody().vis(6);
					bm[0].addTool(hs);
				}	
			}
			
		// Display
			Display dp(nColor);
			dp.dimStyle(sDimStyle);
			dp.draw("D",_Pt0+.25*vzC*bm[0].dD(vzC),vx,vy,0,0);				
		}
		
	}
// END mode 2: log mode	
	

	
	
			
#End
#BeginThumbnail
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
-BB@`HHHH`****`/_V8HH
`

#End
