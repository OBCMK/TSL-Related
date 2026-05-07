#Version 7
#BeginDescription
Version 1.1   27.08.2007   th@hsbCAD.de
   - FID drill will only be inserted on bottom side of notch


Version 1.0   23.08.2007   th@hsbCAD.de
   - creates the FID log corner

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  WP-FID
// Description	:  creates the FID log corner
// Author			: 	th@hsbCAD.de
// Date			: 	23.08.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes		:	
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 27.08.07	th@hsbCAD.de	FID drill will only be inserted on bottom side of notch
//
// #########################################################################

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropInt nFrom(1, 1, T("Connect from course"));
	PropInt nTo(2, 0, T("Connect to course (0=last)"));
	PropDouble dDepthDrill(0, U(75), T("Depth Drill"));
	//PropDouble dDepthHouse(2, U(50), T("Depth House"));
	PropDouble dWidthSide(1, U(75), T("Width"));
	PropDouble dDepthBot(2, U(100), T("Depth bottom"));	
	PropDouble dDepthTop(3, U(100), T("Depth top"));
	PropDouble dDepthBotFirst(4, U(100), T("Depth bottom first log"));	
	PropDouble dDepthTopLast(5, U(100), T("Depth top last log"));
	//PropString sXX(0, "hsbCAD", T("String"));	

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	
		
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("|Select two log walls|"), ElementLog());
		Element el[0];
		while (1 && el.length() < 2)
			if (ssE.go())
			{
				Entity ents[] = ssE.set();
				for (int i = 0; i < ents.length(); i++)
				{	
					Element elTmp = (Element) ents[i];
					// do not allow selection of same element twice
					if (el.find(elTmp) < 0)
						el.append(elTmp);
				}
				ssE = PrEntity((2-el.length()) + " " + T("||more to select"), ElementLog());
			}
		_Element.append(el);
		if (_Element.length() < 2)
			eraseInstance();
		if (!_Element[0].vecX().isPerpendicularTo(_Element[1].vecX()))	
		{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("Not implemented for corners which are not perpendicular") + "\n" + 
				"*****************************************************************");
				eraseInstance();		
		}
		return;
	}	
//end on insert________________________________________________________________________________

// limit to positive values
	if (nFrom < 0)
		nFrom.set(abs(nFrom));
	else if (nFrom == 0)
		nFrom.set(1);
	if (nTo < 0)
		nTo.set(abs(nTo));
	
// declare standards
	Element elTmp[0];
	ElementLog el[0];
	if (_Element.length() < 2)
		return;
	//get elements
	elTmp.append(_Element[0]); 
	elTmp.append(_Element[1]);
	
	CoordSys cs[0];
	Vector3d vx[0], vy[0], vz[0];
	Point3d ptOrg[0];
	PLine plOL[0];
	double dBmW[0];

	for (int i=0; i<elTmp.length(); i++)
		el.append((ElementLog)elTmp[i]);
	
		
// identify element with starting full log height
	if (el[0].dHeightFromCourseNr(0)<el[1].dHeightFromCourseNr(0))
		el.swap(0,1);
	
	for (int i=0; i<elTmp.length(); i++)
	{
		cs.append(el[i].coordSys());
		vx.append(el[i].coordSys().vecX());	
		vy.append(el[i].coordSys().vecY());
		vz.append(el[i].coordSys().vecZ());	
		ptOrg.append(el[i].coordSys().ptOrg());	
		ptOrg[i].vis(i);
		dBmW.append(el[i].dBeamWidth());
		plOL.append(el[i].plOutlineWall());	
		assignToElementGroup(el[i], FALSE,0, 'C');
	}	
// identify element with starting full log height
	LogCourse lc[] = el[0].logCourses();		
	if(nTo == 0)
		nTo.set(lc.length());

// get corner points
	Point3d ptX[0];
	PlaneProfile pp(plOL[0]);
	pp.intersectWith(PlaneProfile (plOL[1]));
	//pp.vis(1);
	PLine plPP[] = pp.allRings();
	ptX.append(plPP[0].vertexPoints(TRUE));
	_Pt0.setToAverage(ptX);
	_Pt0.vis(6);

	Point3d ptX1[0];	
//	pp.shrink(dDimZ);
	//pp.vis(2);
	PLine plPP1[] = pp.allRings();
	ptX1.append(plPP1[0].vertexPoints(TRUE));
	
	for (int i=0; i<ptX.length(); i++)
		ptX[i].vis(i);

	for (int i=0; i<ptX1.length(); i++)
		ptX1[i].vis(i);


		
// start and end height
	double dStart = lc[nFrom-1].dYMin();
	double dEnd = lc[nTo-1].dYMax();	
	
	plPP[0].transformBy(vy[0] * dStart);
	Body bd(plPP[0], vy[0] * (dEnd-dStart),1);
	for (int i = 0; i < el.length(); i++)
	{
		LineSeg ls = el[i].segmentMinMax();
		Body bdEl(ls.ptMid(), vx[i], vy[i], vz[i], abs(vx[i].dotProduct(ls.ptStart()-ls.ptEnd())),
			abs(vy[i].dotProduct(ls.ptStart()-ls.ptEnd())),abs(vz[i].dotProduct(ls.ptStart()-ls.ptEnd())),0,0,0);
		bd.intersectWith(bdEl);
	}
	bd.vis(3);	
	Point3d ptExtr[] = bd.extremeVertices(vy[0]);
	
	// reset start / end
	if (ptExtr.length() > 0)
	{
		dStart = ptExtr[0].Z();
		dEnd = ptExtr[1].Z();		
	}	
	
// reset properties on dbCreated
	if (_bOnDbCreated)
		{	
		// find from
		for(int i = 0; i < lc.length(); i++)
		{
			if (lc[i].dYMin() >= dStart)
			{
				nFrom.set(i);
				break;
			}	
		}

		// find to
		for(int i = 0; i < lc.length(); i++)
		{
			nTo.set(i+1);
			if (lc[i].dYMax() > dEnd)
				break;
		}
	}
	
	Beam bm[0];
	
// filter beams
	Beam bm0[0], bm1[0];
	for (int i = 0; i < el.length();i++)
	{
		bm = el[i].beam();	
		for (int b = 0; b < bm.length();b++)
		{	
			if (bm[b].envelopeBody().hasIntersection(bd))
			{
				if (i == 0)
					bm0.append(bm[b]);
				else if (i == 1)
					bm1.append(bm[b]);		
			}	
		}
	}
// calc which element has bot/top most log
	int nBotMost,nTopMost;
	if (bm0[0].ptCen().Z() > bm1[0].ptCen().Z())
	{
		nBotMost = 1;
		//bm1[0].envelopeBody().vis(1);
	}
	if (bm0[bm0.length()-1].ptCen().Z() < bm1[bm1.length()-1].ptCen().Z())
	{
		nTopMost = 1;
		bm1[bm1.length()-1].envelopeBody().vis(3);
	}	
		
// drill 1, lognotch 0
	Plane pn0(_Pt0, vz[0]);
	Point3d pt0[] = plOL[1].intersectPoints(pn0);
	for (int b = 0; b < bm0.length();b++)	
	{	
		Point3d ptLn = _Pt0;
		ptLn.setZ(bm0[b].ptCen().Z());
		double dMyDepthTop = dDepthTop, dMyDepthBot = dDepthBot;
		if (b == 0 && nBotMost == 0)
			dMyDepthBot = dDepthBotFirst;
		else if (b == bm0.length()-1 && nTopMost == 0)
			dMyDepthTop = dDepthTopLast;		
		LogNotch ln(ptLn, vx[0], vz[0], vy[0], bm0[b].dD(vx[0]), bm0[b].dD(vy[0]), dWidthSide, dMyDepthTop , dMyDepthBot,dWidthSide, dDepthDrill, _kCenter, vx[0]*0);
		bm0[b].addTool(ln);

		for (int p = 0; p < pt0.length();p++)
		{	
			Point3d ptDr = pt0[p];
			ptDr.setZ(_Pt0.Z());
			Vector3d vxDr = _Pt0 - ptDr;
			vxDr.normalize();
			ptDr.setZ(bm0[b].ptCen().Z());
			Drill dr(ptDr, ptDr + vxDr * dDepthDrill, bm0[b].dD(vy[0])/2);
			//dr.cuttingBody().vis(3);
			Beam bmDr[0];
			for (int c = 0; c < bm1.length(); c++)
			{
				if (ptDr.Z()<bm1[c].ptCen().Z())
					bmDr.append(bm1[c]);
			}
			dr.addMeToGenBeamsIntersect(bmDr);
		}	
	}

// drill 0, lognotch 1
	Plane pn1(_Pt0, vz[1]);
	Point3d pt1[] = plOL[0].intersectPoints(pn1);
	for (int b = 0; b < bm1.length();b++)	
	{	
		Point3d ptLn = _Pt0;
		ptLn.setZ(bm1[b].ptCen().Z());
		
		double dMyDepthTop = dDepthTop, dMyDepthBot = dDepthBot;
		if (b == 0 && nBotMost == 1)
			dMyDepthBot = dDepthBotFirst;
		else if (b == bm1.length()-1 && nTopMost == 1)
			dMyDepthTop = dDepthTopLast;
					
		LogNotch ln(ptLn, vx[1], vz[1], vy[1], bm1[b].dD(vx[1]), bm1[b].dD(vy[1]),dWidthSide, dMyDepthTop, dMyDepthBot,dWidthSide, dDepthDrill, _kCenter, vx[1]*0);
		bm1[b].addTool(ln);

		for (int p = 0; p < pt1.length();p++)
		{	
			Point3d ptDr = pt1[p];
			ptDr.setZ(_Pt0.Z());
			Vector3d vxDr = _Pt0 - ptDr;
			vxDr.normalize();
			ptDr.setZ(bm1[b].ptCen().Z());
			Drill dr(ptDr, ptDr + vxDr * dDepthDrill, bm1[b].dD(vy[1])/2);
			//dr.cuttingBody().vis(3);
			Beam bmDr[0];
			for (int c = 0; c < bm0.length(); c++)
			{
				if (ptDr.Z()<bm0[c].ptCen().Z())
					bmDr.append(bm0[c]);
			}
			dr.addMeToGenBeamsIntersect(bmDr);
		}	
	}	

		
// display
	Display dp(nColor);
	pp.shrink(dDepthDrill);
	dp.draw(pp);	
	
	
	

#End
#BeginThumbnail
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
.`*`"@`H`*`"@`H`__]D`
`

#End
