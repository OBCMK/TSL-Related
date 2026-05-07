#Version 8
#BeginDescription
/// Version 1.3   th@hsbCAD.de   27.04.2009
/// DE unterstützt mehrfaches Einfügen auch im statischen Modus
/// EN supports multiple insertion in static mode
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates multiple beamcuts derived from a closed polyline or from the real
/// shape of a beam
/// </summary>

/// <insert Lang=en>
/// Select a tooling beam or a polyline, then select one or multiple beams which need to be processed
/// </insert>

/// <property name="Static Tools" Lang=en>
/// Toggles if the tools are to be static or dynamic. If a tool is static and derived from a polyline
/// the polyline will be erased by this command
/// </ property >

/// <property name="Show incomplete Tools" Lang=en>
/// In case the geometry can not be processed by beamcuts the left over areas will be displayed. However
/// the beam will show the true shape, but some cnc operations might be missing.
/// </ property >

/// <property name="Tool Axis (Beam Tools Only)" Lang=en>
/// In case the tooling entity is of type beam, you can select wether the tooling axis is taken from the
/// beam axis (default) or from the quader axis of the beam which is most aligned with the UCS Z-axis at
/// time of insertion.
/// </ property >

/// <remark Lang=en>
/// If a Tool Axis is intersecting the beam with a small angle the tooling might be incomplete.
/// </remark>

/// <version  value=”1.2” date=”24february09”></version>

/// History
/// Version 1.3   th@hsbCAD.de   27.04.2009
/// DE unterstützt mehrfaches Einfügen auch im statischen Modus
/// EN supports multiple insertion in static mode
/// Version 1.2   th@hsbCAD.de   24.02.2009
/// DE unterstütztz nun auch Polylinien senkrecht zur Stabachse
/// automatisches schließen der Poyllinie ergänzt
/// EN supports now plines which have their normal parallel to the the beam axis
/// automatic closing of non closed plines added
/// Version 1.1   th@hsbCAD.de   31.10.2008
/// DE   erzeugt mehrfach Ausblattungen an einem Stab aus einer Polylinie oder aus der realen Geometrie eines anderen Stabes
/// EN   This tsl creates multiple beamcuts derived from a closed polyline or from the real


// basics and prop
	U(1,"mm");
	double dEps = U(.01);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropString sToolStatic(0,sArNY,T("|Static Tools|"));
	PropString sShowIncomplete(1,sArNY,T("|Show incomplete Tools|"));
	String sArToolAxis[] = {T("|Beam Axis|"), T("Closest to UCS Z-Axis")};
	PropString sToolAxis(2,sArToolAxis,T("|Tool Axis (Beam Tools Only)|"));
	PropInt nColor(0,3,T("|Color|"));	

	
// on insert
	if(_bOnInsert) 
	{	
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();		
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);

		int nToolAxis=sArToolAxis.find(sToolAxis,0);
		int nToolStatic = sArNY.find(sToolStatic,0);
		
	// declare the tsl props
		TslInst tslNew;
		Beam bmAr[1];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();
		sArProps.append(sToolStatic);
		sArProps.append(sShowIncomplete);
		sArProps.append(sToolAxis);		
		
		nArProps.append(nColor);

		Entity ents[0];
		PrEntity ssE(T("|Select a tool shape (Beam or PLine)|"), Beam());
		ssE.addAllowedClass(EntPLine());
  		if (ssE.go())
    		ents = ssE.set();

		// the normal of the tool
		Vector3d vz;

		// loop the entities and get the pp of it
		PLine pl;
		Beam bmTool;
		int nMode;// 1 for GenBeam dependent
		for (int e=0;e<ents.length();e++)
		{
			if (ents[e].bIsKindOf(EntPLine()))
			{
				entAr.append(ents[e]);
				EntPLine epl = (EntPLine)ents[e];
				pl = epl.getPLine();	
				vz =pl.coordSys().vecZ();
				break;
			}	
			else if (ents[e].bIsKindOf(Beam()))
			{
				entAr.append(ents[e]);
				bmTool= (Beam)ents[e];
				if (nToolAxis==0)
					vz =bmTool.vecX();
				else
					vz =bmTool.quader().vecD(_ZU);					
				nMode=1;
				
				break;
			}				
		}	
		mapTsl.setInt("mode",nMode);
		
		PlaneProfile ppPl(pl);
		Beam bm[0];
		PrEntity ssBm(T("Select a set of beams "), Beam());
  		if (ssBm.go())
    		bm = ssBm.beamSet();

		for (int b = 0;b<bm.length();b++)
		{
			// flag the pline to be erased when in static mode
			if (b==bm.length()-1 && nToolStatic==true)
				mapTsl.setInt("erasePLine",true);
			
			Vector3d vx,vy;
			vx = bm[b].vecX();
			
			// do not allow beamcuts perp to beam axis
			if (vz.isParallelTo(vx))
			{
				vx =  bm[b].vecZ();
				
			}// continue;
			vy = vx.crossProduct(-vz);
			
			// redefine ppPl if dependent from GenBeam
			if (nMode==1)
			{
				Point3d ptRef = Line(bmTool.ptCen(), bmTool.vecX()).intersect(Plane(bm[b].ptCen(),bm[b].vecD(bmTool.vecX())),0);
				ppPl = bmTool.realBody().getSlice(Plane(ptRef,vz));
			}
			
			PlaneProfile pp = bm[b].realBody().shadowProfile(Plane(bm[b].ptCen(),vz));
			pp.intersectWith(ppPl);
			if (pp.area() > pow(dEps,2))
			{
				LineSeg ls = pp.extentInDir(vx);
				ptAr[0] = ls.ptMid();
				bmAr[0] = bm[b];
				// create tsl
				tslNew.dbCreate(sScriptname, vx,vy,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
			}
			
		}
		return;
	}
//end on insert________________________________________________________________________________

// ints
	int nToolStatic = sArNY.find(sToolStatic,0);
	int nMode = _Map.getInt("mode");
	int nShowIncomplete= sArNY.find(sShowIncomplete,0);
	int nToolAxis=sArToolAxis.find(sToolAxis,0);

// declare standards
	Vector3d vx,vy,vz;
	Beam bm = _Beam[0];
					
// get tooling entity
// get the contour from entity	
	PLine pl;	
	int bOk;
	EntPLine epl;
	Beam bmTool;
	for (int i=0; i<_Entity.length(); i++) 
	{
		epl = (EntPLine)_Entity[i];
		if (epl.bIsValid())
		{
			pl = epl.getPLine();
			pl.close();
			setDependencyOnEntity(_Entity[i]);	
			bOk = true;
			
			vz =pl.coordSys().vecZ();
			vx = _X0;
			
			pl.vis(1);
			vz =pl.coordSys().vecZ();
			vx = _X0;
			
			if (vx.isParallelTo(vz))
				vx = _Z0;	
			break;
		}
		else if(_Entity[i].bIsKindOf(Beam()))
		{
			
			bmTool = (Beam)_Entity[i];
			setDependencyOnEntity(_Entity[i]);
			bOk = true;
			_ZU.vis(_Pt0,33);
			if(nToolAxis==0)
				vz = bmTool.vecX();
			else
				vz = bmTool.quader().vecD(_ZU);	
			vx = _X0;
			if (vx.isParallelTo(vz))
				vx = _Z0;				
			PlaneProfile ppTool;
			ppTool=bmTool.realBody().getSlice(Plane(bmTool.ptCen(),vz));
/*			if(nToolAxis==0)
				ppTool=bmTool.realBody().getSlice(Plane(_Pt0,bmTool.vecX()));
			else
				ppTool=bmTool.realBody().getSlice(Plane(_Pt0,_ZE));	
	*/
			// get biggest ring of intersection
			PLine plAllRings[] = ppTool.allRings();
			int bIsOp[] = ppTool.ringIsOpening();
			for (int r=0; r<plAllRings.length(); r++)
				if (!bIsOp[r] && pl.area()<plAllRings[r].area())
					pl = plAllRings[r];
			break;						
		}
	}
	
// ok
	if (!bOk)
	{
		eraseInstance();
		return;	
	}		

// get the standards


	
// check perpendicular pline to beam axis
	vy = vx.crossProduct(-vz);	
	
	Point3d ptPl[]=pl.vertexPoints(true);
	Point3d ptMid;
	ptMid.setToAverage(ptPl);
	if (vy.dotProduct(ptMid-bm.ptCen())<0)
	{
		vx*=-1;
		vy*=-1;	
	}
	
	vx.vis(_Pt0,1);	

	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);	
	
	pl.vis(93);	

// Display
	Display dpIncomplete(1);
	dpIncomplete.lineType(T("|Hidden|"));
	Display dp(nColor);

// get intersecting contour
	PlaneProfile ppPl(pl);
	PlaneProfile ppBm;
	ppBm = bm.envelopeBody().shadowProfile(Plane(_Pt0,vz));	
	PlaneProfile ppBmModified = bm.realBody().shadowProfile(Plane(_Pt0,vz));
	PlaneProfile pp = ppBm;
	pp.intersectWith(ppPl);
	PlaneProfile ppRealShape = ppBm;
	ppRealShape.subtractProfile(pp);	

// get biggest ring of intersection
	PLine plInt(vz);
	PLine plAllRings[] = pp.allRings();
	int bIsOp[] = pp.ringIsOpening();
	for (int r=0; r<plAllRings.length(); r++)
		if (!bIsOp[r] && plInt.area()<plAllRings[r].area())
			plInt = plAllRings[r];

// find segments which are not on outline			
	Point3d pt[] = plInt.vertexPoints(false);
	PLine plSeg;
	for (int p=0; p<pt.length()-1;p++)
	{
		if (ppBm.pointInProfile(pt[p])== _kPointInProfile ||
			ppBm.pointInProfile(pt[p+1])== _kPointInProfile ||
			ppBm.pointInProfile((pt[p]+pt[p+1])/2)== _kPointInProfile)
		{
			// add the first vertex only once
			if (plSeg.vertexPoints(true).length()<1)
				plSeg.addVertex(pt[p]);	
			// add the secon vertex	
			plSeg.addVertex(pt[p+1]);	
		}
	}		
	plSeg.vis(3);
	
// analyze segments
	int bToolingRemainsIncomplete;
	Point3d ptSeg[] = plSeg.vertexPoints(true);
	
// add cut, only one segment
	if (ptSeg.length()==2)
	{
		LineSeg ls(ptSeg[0],ptSeg[1]);
		Vector3d vxCut,vyCut;
		vxCut = ptSeg[1]-ptSeg[0];
		vxCut.normalize();
		vyCut = vxCut.crossProduct(-vz);
		if (pp.pointInProfile(ls.ptMid()+vyCut*dEps)!= _kPointInProfile)
			vyCut *=-1;
			
		Cut ct(ls.ptMid(),vyCut);
		if (nToolStatic)
			bm.addToolStatic(ct,0);
		else
			bm.addTool(ct,0);
		dp.draw(ls);	
		return;
	}
	
// prepare beamcuts, multiple segments
	Vector3d  vxSeg[0], vySeg[0];
	Point3d ptBc[0];
	for (int p=0; p<ptSeg.length()-1;p++)
	{
		LineSeg ls(ptSeg[p],ptSeg[p+1]);
		Vector3d vxCut,vyCut;
		vxCut = ptSeg[p+1]-ptSeg[p];
		// store the unaligned vx
		vxSeg.append(vxCut);
		vxCut.normalize();		
		vyCut = vxCut.crossProduct(-vz);
		if (pp.pointInProfile(ls.ptMid()+vyCut*dEps)!= _kPointInProfile)
			vyCut *=-1;
		// store the corresponding alligned vy	
		vyCut.vis(ls.ptMid(),77);				
		vySeg.append(vyCut);	
		ptBc.append(ls.ptMid());	
		
	}
	
	
// loop segments and test x-parallel segments
	int bIsParallel[ptBc.length()];		
	for (int p=0; p<ptBc.length();p++)
	{
		if (vxSeg[p].isParallelTo(vx))
		{
			bIsParallel[p] = true;
		}
	}

// do parallel beamcuts
	for (int p=0; p<ptBc.length();p++)
	{
		// search parallel beamcut locations and extent towards next deeper beamcut
		if (bIsParallel[p])
		{
			double dX,dY,dZ;
			Point3d ptRef;
			dX = vxSeg[p].length();
			// beam mode
			if (nMode)
			{
				dZ = bmTool.quader().dD(vz);
				dY = bmTool.quader().dD(vySeg[p]);
				ptRef = bmTool.quader().coordSys().ptOrg();
			}
			else
			{
				dZ = bm.quader().dD(vz);//
				dY = abs(vySeg[p].dotProduct(ppPl.extentInDir(vySeg[p]).ptStart()-ppPl.extentInDir(vySeg[p]).ptEnd()));
				ptRef = ptBc[p];		
			}
			

			// look backwards, find possible beamcut extensions
			for (int q=p-1; q>-1;q--)
			{
				double dYPQ = vySeg[p].dotProduct(ptBc[q]-ptBc[p]);
				if (dYPQ>=0)
					break;
				if (bIsParallel[q])
				{
					if (dYPQ>=0)
						break;
					Vector3d vxPQ = ptSeg[q+1]-(ptSeg[p]+vySeg[p]*dYPQ);
					double dDX = vxPQ.length();
					vxPQ.normalize();
					dX+=dDX;
					ptBc[p].transformBy(vxPQ*.5*dDX);
					vxPQ.vis(ptBc[p],3);	
				}
			}
			// look forward, find possible beamcut extensions
			for (int q=p+1; q<ptBc.length();q++)
			{
				double dYPQ = vySeg[p].dotProduct(ptBc[q]-ptBc[p]);
				if (dYPQ>=0)
					break;
				if (bIsParallel[q])
				{
					if (dYPQ>=0)
						break;
					Vector3d vxPQ = ptSeg[q]-(ptSeg[p+1]+vySeg[p]*dYPQ);
					double dDX = vxPQ.length();
					vxPQ.normalize();
					dX+=dDX;
					ptBc[p].transformBy(vxPQ*.5*dDX);
					vxPQ.vis(ptBc[p],4);	
				}
			}

			if (dX<=dEps||dY<=dEps||dZ<=dEps)		continue;
			Vector3d vxBc = vySeg[p].crossProduct(vz);	
			BeamCut bc(ptBc[p],vxBc, vySeg[p],vz,dX,dY,dZ,0,1,0);
			bc.transformBy(vz*vz.dotProduct(ptRef-ptBc[p]));			
			Body bdBc = bc.cuttingBody();
			
			PlaneProfile ppBc = bdBc.extractContactFaceInPlane(Plane(ptBc[p],vz),dZ);

		// shorten beamcut if intersecting with remaining contour
			ppBc.intersectWith(ppRealShape);
			if (ppBc.area()>pow(dEps,2))
			{
				// draw the incomplete 
				if(nShowIncomplete)
				{
					PLine plRec;
					plRec.createRectangle(ppBc.extentInDir(vx),vx,vy);
					PlaneProfile ppIncomplete(plRec);
					ppIncomplete.subtractProfile(ppBc);
					dpIncomplete.draw(ppIncomplete,_kDrawFilled);
					ppIncomplete.vis(1);
				}
				
				LineSeg ls=ppBc.extentInDir(vxBc);
				Vector3d  vxShort = vxBc;
				if (vxShort.dotProduct(ls.ptMid()-ptBc[p])>0)
					vxShort*=-1;				
				
				double dDX =	abs(vxShort.dotProduct(ls.ptStart()-ls.ptEnd()));
				dX-=dDX;

				vxShort.vis(ls.ptMid(),7);	
				ptBc[p].transformBy(.5*dDX*vxShort);
				
				if (dX<=dEps||dY<=dEps||dZ<=dEps)	continue;
				bc = BeamCut(ptBc[p], vxBc,vySeg[p],vz, dX, dY, dZ,0,1,0);
				bdBc = bc.cuttingBody();
				ppBc = bdBc.extractContactFaceInPlane(Plane(ptBc[p],vz),dZ);
				bToolingRemainsIncomplete=true;
			}	
			else
				ppBc = bdBc.extractContactFaceInPlane(Plane(ptBc[p],vz),dZ);		

		// don't add tool if is not intersecting the beam contour
			PlaneProfile ppTest = ppBm;
			ppTest.intersectWith(ppBc);
			
			if (ppTest.area()<pow(dEps,2)) continue;
		
		// add the tool
			if (nToolStatic)
				bm.addToolStatic(bc);			
			else
				bm.addTool(bc);	
			bc.cuttingBody().vis(1);
					
		// subtract tool from ppModified
			ppBc.vis(171);
			ppBmModified.subtractProfile(ppBc);
		}	
	}	
	
	
// do the same for perpendicular beamcuts
	for (int p=0; p<ptBc.length();p++)
	{
		if (vxSeg[p].isPerpendicularTo(vx))
		{

			double dX,dY,dZ;
			Point3d ptRef;
			dX = vxSeg[p].length();
			// test relevant previous/next segment for tool dY
			// next
			if (p==0)
				dY = vxSeg[p+1].length();
			// previous	
			else if (p==ptBc.length()-1)
				dY = vxSeg[p-1].length();
			// previous	
			else if (vy.dotProduct(ptBc[p+1]-ptBc[p])>0)
				dY = vxSeg[p-1].length();
			// next	
			else
				dY = vxSeg[p+1].length();

			// beam mode
			if (nMode)
			{
				dZ =  bm.quader().dD(vz);;//bmTool.quader().dD(vz);
				ptRef = bm.quader().coordSys().ptOrg();
			}
			else
			{
				dZ = bm.quader().dD(vz);
				ptRef = ptBc[p];		
			}
			vxSeg[p] = vySeg[p].crossProduct(vz);			
			BeamCut bc(ptBc[p],vxSeg[p], vySeg[p],vz,dX,dY,dZ,0,1,0);
			bc.transformBy(vz*vz.dotProduct(ptRef-ptBc[p]));			
			Body bdBc = bc.cuttingBody();
			PlaneProfile ppBc = bdBc.shadowProfile(Plane(ptBc[p],vz));//,dZ);
			
		// don't add tool if is not intersecting the beam contour
			PlaneProfile ppTest = ppBm;
			ppTest.intersectWith(ppBc);
			if (ppTest.area()<pow(dEps,2)) continue;

		// add the tool
			if (nToolStatic)
				bm.addToolStatic(bc);			
			else
				bm.addTool(bc);	
			bc.cuttingBody().vis(2);
		// subtract tool from ppModified
			ppBmModified.subtractProfile(ppBc);
		}// end if perp		
	}// next p	
	
	
// finally catch all sloped segments
	Plane pn(bm.ptCen()+.5*vy*bm.dD(vy),vy);
	for (int p=0; p<ptBc.length();p++)
	{
		if (!vxSeg[p].isPerpendicularTo(vx) && !vxSeg[p].isParallelTo(vx))
		{
			double dX,dY,dZ;
			Point3d ptRef;
			dX = vxSeg[p].length();
			if (nMode)
			{
				dZ = bm.quader().dD(vz);
				ptRef = bm.quader().coordSys().ptOrg();
			}
			else
			{
				dZ = bm.quader().dD(vz);
				ptRef = ptBc[p];		
			}
			Vector3d vxBc = vySeg[p].crossProduct(vz);	
			Point3d ptOnSurface = Line(ptBc[p],vySeg[p]).intersect(pn,0);
			
			Point3d ptOnSurfaces[0];
			ptOnSurfaces = pl.intersectPoints(Plane(ptBc[p],vxBc));
			ptOnSurfaces = Line(_Pt0,-vySeg[p]).orderPoints(ptOnSurfaces);
			if (ptOnSurfaces.length()>0)
				ptOnSurface=ptOnSurfaces[0];
			ptOnSurface.vis(5);	
			dY = abs(vySeg[p].dotProduct(ptBc[p]-ptOnSurface));
						
			if (dX<=dEps||dY<=dEps||dZ<=dEps)		continue;
			
			BeamCut bc(ptBc[p],vxBc, vySeg[p],vz,dX,dY,dZ,0,1,0);
			bc.transformBy(vz*vz.dotProduct(ptRef-ptBc[p]));			
			Body bdBc = bc.cuttingBody();
			PlaneProfile ppBc = bdBc.extractContactFaceInPlane(Plane(ptBc[p],vz),dZ);

		// don't add tool if is not intersecting the beam contour
			PlaneProfile ppTest = ppBm;
			ppTest.intersectWith(ppBc);
			if (ppTest.area()<pow(dEps,2)) continue;

		// test for intersecting the supposed result contour
			ppTest = ppRealShape;
			ppTest.intersectWith(ppBc);
			if (ppTest.area()>pow(dEps,2))
			{
				// try to beamcut from vxSeg direction
				// test relevant previous/next segment for tool dY
				// next
				if (p==0)
					dX = vxSeg[p+1].length();
				// previous	
				else if (p==ptBc.length()-1)
					dX = vxSeg[p-1].length();
				// previous	
				else if (vy.dotProduct(ptBc[p+1]-ptBc[p])>0)
					dX = vxSeg[p-1].length();
				// next	
				else
					dX = vxSeg[p+1].length();
					
				dY = abs(vySeg[p].dotProduct(ptBc[p]-ptOnSurface))*2;	
				//dY = vxSeg[p].length();
				
				if (dX<=dEps||dY<=dEps||dZ<=dEps)		continue;
				Vector3d vxBc = vySeg[p];	
				
				Vector3d vyBc = vySeg[p].crossProduct(vz);
				if (vy.dotProduct(vyBc)<0)vyBc*=-1;
				vyBc.vis(ptBc[p],1);
				bc =BeamCut (ptBc[p],vxBc, vyBc,vz,dX,dY,dZ,1,1,0);
				bc.transformBy(vz*vz.dotProduct(ptRef-ptBc[p]));
				bc.transformBy(-vyBc*.5*vxSeg[p].length());			
				bdBc = bc.cuttingBody();
				ppBc=bdBc.extractContactFaceInPlane(Plane(ptBc[p],vz),dZ);				
				bdBc .vis(1);
				// test again for intersecting the supposed result contour
				ppTest = ppRealShape;
				ppTest.intersectWith(ppBc);
				if (ppTest.area()>pow(dEps,2))
				{
					bToolingRemainsIncomplete=true;
					continue;
				}
			}

			ppBc.vis(2);		
		// add the tool
			if (nToolStatic)
				bm.addToolStatic(bc);			
			else
				bm.addTool(bc);	
			bc.cuttingBody().vis(3);
		// subtract tool from ppModified
			ppBmModified.subtractProfile(ppBc);				

		}// end if perp		
	}// next p				

// do a solid subtract if tooling remains incomplete
	if(bToolingRemainsIncomplete)
	{
		if (_bOnDbCreated)	//_kExecutionLoopCount==0 && 
			reportNotice("\n" + T("|CNC Tooling remains incomplete|"));	
			
		Body bd(pl,vz*bm.dD(vz)*2,0);
		bd.transformBy(vz*vz.dotProduct(bm.ptCen()-pl.coordSys().ptOrg()));
		SolidSubtract sosu(bd,_kSubtract);
		if (nToolStatic)
			bm.addToolStatic(sosu);		
		else
			bm.addTool(sosu);
	}


// static tool
	if (nToolStatic)
	{
		// erase the pline if flagged
		if (epl.bIsValid() && _Map.getInt("erasePLine"))
			epl.dbErase();
		eraseInstance();
		return;	
	}	
	
// draw the tool symbol
	PlaneProfile ppSym1(pl), ppSym2=ppBmModified;
	//ppSym1.shrink(-U(1));
	ppSym2.shrink(-U(1));
	ppSym1.intersectWith(ppSym2);
	ppSym1.vis(6);
	ppSym1.transformBy(vz*vz.dotProduct(_Pt0-ppSym1.closestPointTo(_Pt0)));	
	dp.draw(ppSym1,_kDrawFilled);		




#End
#BeginThumbnail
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
70`4`%`!0`4`%`!0`4`%`!0`4`%`'_]D`
`




#End
