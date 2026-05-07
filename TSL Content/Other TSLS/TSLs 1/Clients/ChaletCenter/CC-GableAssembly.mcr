#Version 8
#BeginDescription
/// Version 1.8   th@hsbCAD.de   26.08.2009
/// robustness for unexpected shapes enhanced, user warning for unexpected shapes added









#End
#Type S
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl collects genbeams of an element and groups them into a subassembly in dependency of
/// of a certain color being selected. The subassembly is then used to generate gable shopdrawings
/// </summary>

/// <insert Lang=en>
/// Select a set of log elements where the desired gable logs have been colored in the selected color.
/// </insert>

/// History
/// Version 1.8   th@hsbCAD.de   26.08.2009
/// robustness for unexpected shapes enhanced, user warning for unexpected shapes added
// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	PropInt nFilterColor(0, 6, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
	
// on insert
	if (_bOnInsert)
	{
		showDialog();
		PrEntity ssE(TN("|Select a set of elements|"),Element());
		if (ssE.go())
			_Element.append(ssE.elementSet());
		
		// declare the tsl props
		TslInst tslNew;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];		
		Map mapTsl;
		nArProps.append(nFilterColor);
		
		for (int e;e<_Element.length();e++)
		{
			mapTsl.setVector3d("vx", _Element[e].vecX());
			mapTsl.setVector3d("vy", _Element[e].vecY());
			entAr[0]=_Element[e];
			bmAr.setLength(0);

			// check if this script is already attached to the element
			TslInst tslList[] = _Element[e].tslInst();
			int bOk = true;
			for (int t = 0; t < tslList.length(); t++)
			{
				String sInstName = tslList[t].scriptName();
				sInstName.makeUpper();
				
				if (sInstName == scriptName().makeUpper() && tslList[t].bIsValid())
					bOk = false;
			}// next t
			
			// create tsl
			if (bOk)			
			{
				Beam bm[]=_Element[e].beam();
				for (int b;b<bm.length();b++)
					if (bm[b].color()==nFilterColor)
						bmAr.append(bm[b]);
			
				// create tsl
				tslNew.dbCreate(scriptName(), _Element[e].vecX(),_Element[e].vecY(),bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			}	
			else
			{
				reportNotice("\n*****************************************************************************"+
				"\n" + scriptName() + ": " + _Element[e].number() + 
				TN("|This element has already a gable subassembly attached|") + 
				TN("|Tool will not be inserted.|") + 
				"\n*****************************************************************************");	
				
			}
		}
		eraseInstance();
		return;
	}
	
//end on insert________________________________________________________________________________


// check element
	if (_Element.length()<1)
	{
		eraseInstance();
		return;	
	}
	Element el = _Element[0];;
	Vector3d vx,vy,vz;
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
// restore cs
	if (_Map.hasVector3d("vx"))
		_XE = 	_Map.getVector3d("vx");
	if (_Map.hasVector3d("vy"))
		_YE = 	_Map.getVector3d("vy");	
	_ZE = _XE.crossProduct(_YE);		
	
	_XE.vis(_Pt0,1);
	_YE.vis(_Pt0,3);	
	_ZE.vis(_Pt0,150);	

// Displays
	Display dp(1);//nFilterColor);
	dp.dimStyle(sDimStyle);

					
// declare the shadow
	PlaneProfile ppShadow();

// int the compare array of all posnums
	int nAllPos[0];
	
// collect beams which belong to subassembly by element
	Beam bm[]=el.beam();
	bm = vy.filterBeamsPerpendicularSort(bm);
	
	for (int b;b<bm.length();b++)
		if (bm[b].color()==nFilterColor)
		{
			nAllPos.append(bm[b].posnum());
			_GenBeam.append(bm[b]);
			//PlaneProfile pp = bm[b].realBody().shadowProfile(Plane(_Pt0,vz));
			// get the shadow from the envelope body + endcuts
			Body bd = bm[b].realBody();
			// it appears that the envelopeBody would cause some trouble
			bd = Body(bm[b].ptCenSolid(), bm[b].vecX(),bm[b].vecY(),bm[b].vecZ(),
				bd.lengthInDirection(bm[b].vecX()),bd.lengthInDirection(bm[b].vecY()),bd.lengthInDirection(bm[b].vecZ()),0,0,0);
			AnalysedTool tools[] = bm[b].analysedTools();
			AnalysedCut ac[] = AnalysedCut ().filterToolsOfToolType(tools); 
			
			// add all cuts to the envelope body
			for (int c;c<ac.length();c++)
			{
			if (ac[c].toolSubType()!=_kACHip)
			{
					Cut ct(ac[c].ptOrg(),ac[c].normal());
					bd.addTool(ct,0);
				}
			}
			
			PlaneProfile pp = bd.shadowProfile(Plane(_Pt0,vz));
			
			if (ppShadow.area()<pow(dEps,2))
			{
				ppShadow = pp;
			}
			else
			{
				ppShadow.unionWith(pp);	
			}
		}
	//ppShadow.vis(2);
// get the bounding contour from the shadow
	//the shadow might have multiple verteces along each segment, try to reduce verteces

	// get the outline from the shadow
	PLine plRings[]=ppShadow.allRings();
	PLine plContour(vz);
	int bIsOp[] = ppShadow.ringIsOpening();
	for(int i = 0;i <plRings.length();i++)
		if (!bIsOp[i] && plContour.area()<plRings[i].area())
			plContour= plRings[i];	
		
	// get the vertices of the contour
	Point3d pt[] = plContour.vertexPoints(false);
	plContour.createConvexHull(Plane(_Pt0,vz),pt);
	pt = plContour.vertexPoints(false);


// store trinage shape
	int bIsTriangle;
	PLine plTriangle;
	if (pt.length()==4)
	{
		bIsTriangle=true;
		plTriangle= plContour;	
		
	}


// we don't knwo where the contour starts, so build segments, filter and sort them to rebuild the point collection
	LineSeg lsPresort[0];
	// ignore horizontals
	for(int p = 0;p <pt.length()-1;p++)	
	{
		if (!(pt[p]-pt[p+1]).isParallelTo(vx))
			lsPresort.append(LineSeg(pt[p+1],pt[p]));
		
	}

// order linesegments
	for(int i=0;i<lsPresort.length();i++)
		for(int j=0;j<lsPresort.length()-1;j++)
			if (vx.dotProduct(lsPresort[j+1].ptMid()-lsPresort[j].ptMid())<0)
				lsPresort.swap(j,j+1);	

// rebuild point collection
	pt.setLength(0);
	for(int i=0;i<lsPresort.length();i++)
	{
		lsPresort[i].transformBy(vz*U(300));
		lsPresort[i].vis(i);
		lsPresort[i].transformBy(vz*U(-300));
		Point3d ptPre[0];
		ptPre.append(lsPresort[i].ptStart());
		ptPre.append(lsPresort[i].ptEnd());
		ptPre = Line(_Pt0,vx).orderPoints(ptPre);
		if (i==0)
		{
			// it is a vertical segment
			if (vy.isParallelTo(ptPre[0]-ptPre[1]))
			{
				ptPre = Line(ptPre[0],-vy).orderPoints(ptPre);
				pt.append(ptPre[1]);
			}
			pt.append(ptPre[0]);
			// it is not vertical
			if (!vy.isParallelTo(ptPre[0]-ptPre[1]))
			{
				ptPre = Line(ptPre[0],vx).orderPoints(ptPre);
				pt.append(ptPre[1]);
			}			
		}
		else
		{
			// check if the mid of the segment is outside of the source contour
			// this can happen on the Classic style with profiled shapes
			if (ppShadow.pointInProfile(lsPresort[i].ptMid()) == _kPointOutsideProfile)
			{
				// the vecs of the next segment
				if (i<lsPresort.length()-1)
				{
					lsPresort[i].transformBy(vz*U(600));
					lsPresort[i].vis(6);
					lsPresort[i].transformBy(vz*U(-600));
					Vector3d vxNext = lsPresort[i+1].ptEnd()-lsPresort[i+1].ptStart();
					vxNext.normalize();
					Plane pn (lsPresort[i+1].ptMid(), vxNext.crossProduct(vz));
					Vector3d vxPrevious = pt[pt.length()-1]-pt[pt.length()-2];
					
					if (!vxPrevious.isPerpendicularTo(pn.normal()))
						pt.append(Line(pt[pt.length()-1],vxPrevious).intersect(pn,0));
					else
						reportNotice("\n"+scriptName() +" " + T("|Warning|") + "!\n" + T("|The contour could not be completly detected.|"));
					//lsPresort[i].ptMid().vis(6);
				}
			
			}
			else
			{		
				// it is a vertical segment
				if (vy.isParallelTo(ptPre[0]-ptPre[1]))
				{
					ptPre = Line(ptPre[1],-vy).orderPoints(ptPre);
					pt.append(ptPre[0]);
				}
				pt.append(ptPre[1]);		
			}
		}				
	}	
	// treat like vertexPoints(false)
	pt.append(pt[0]);

	// reduce vertices
	LineSeg ls[0];
	for(int p = 0;p <pt.length()-1;p++)
	{
		pt[p].vis(1);
		if (p==0)
			ls.append(LineSeg(pt[p],pt[p+1]));
		else
		{
			LineSeg lsPrev = ls[ls.length()-1];
			Vector3d vxPrev = 	lsPrev.ptEnd()-lsPrev.ptStart(); vxPrev.normalize();
			Vector3d vxThis = 	pt[p+1]-pt[p]; 						vxThis.normalize();
			if (vxPrev.isParallelTo(vxThis))
				ls[ls.length()-1] = LineSeg(ls[ls.length()-1].ptStart(),pt[p+1]);
			else
				ls.append(LineSeg(pt[p],pt[p+1]));
		}
		ls[ls.length()-1].vis(3);
	}
	
	// rebuild contour
	plContour= PLine(vz);
	for(int p = 0;p <ls.length();p++)
	{
		plContour.addVertex(ls[p].ptStart());
		ls[p].ptStart().vis(2);
		ls[p].vis(p);
	}
	plContour.close();
	
	
// it was a trinagle
	if(bIsTriangle)
		plContour=plTriangle;	
	
	plContour.vis(21);
	if (plContour.area() <pow(dEps,2))
		reportNotice(TN("Contour detection is critical: ") + plContour.area());
	
// collect the bounding dimenions
	LineSeg lsBounds = ppShadow.extentInDir(vx);
	_Map.setDouble("dx", abs(vx.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd())));	
	_Map.setDouble("dy", abs(vy.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd())));	
		
// draw the outline
	dp.draw(plContour);
	_Map.setPLine("outline",plContour);	
	
// set the compare key
	// in order to compare the we order all posnums of the beams attached
	String sCompare = _GenBeam.length() + "Color"+nFilterColor;
	{
		for (int i=0;i<nAllPos.length();i++)
			for (int j=0;j<nAllPos.length()-1;j++)
				if (nAllPos[j]>nAllPos[j+1])
					nAllPos.swap(j,j+1);
		for (int i=0;i<nAllPos.length();i++)
			sCompare = sCompare + "_" + nAllPos[i];	
		
		//reportNotice("\n"+sCompare);
	}	
	
// link export
	setCompareKey(sCompare);	
	exportWithElementDxa(el);
	assignToElementGroup(el,true,0,'E');
	setSubAssemblyName(scriptName());	
	
	dp.draw(scriptName() + " " + _ThisInst.posnum(),_Pt0,_XW,_YW,0,0,_kDeviceX);









#End
#BeginThumbnail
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
52-`%5%&`H'0`4!L.H`*`"@`H`__9
`









#End
