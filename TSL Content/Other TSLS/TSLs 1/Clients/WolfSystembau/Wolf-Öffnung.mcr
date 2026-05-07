#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  Wolf-÷ffnung
// Description	:  generiert st‰be um eine hsb÷ffnung ohne anwendung der hsbRoutinen
// Author		: 	th@hsbCAD.de
// Date			: 14.11.2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dWidth(0, U(100), T("Width"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	
	
// on insert
	if (_bOnInsert){
		showDialog();
		
		_Opening.append(getOpening());	
	}// end on insert	
	
	
// declare standards
	if (_Opening.length() < 1)
	{
		eraseInstance();
		return;
	}
	Opening op = _Opening[0];
	Element el =op.element();
	if (!el.bIsValid()) return;	

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	PLine plOl = el.plOutlineWall();
	plOl.vis(4);

	PLine plEL = el.plEnvelope();
	plEL.vis(1);	
	
	assignToElementGroup(el, TRUE,0, 'E');	
	
// detect opening contour
	int nType; //0 = rechteckig, 1 = trapez, 2 = pentagon, 3 = triangle
	PLine pl = op.plShape();
	Point3d ptOp[] = pl.vertexPoints(TRUE);
	
	if (ptOp.length() == 5)// pentagon
		nType = 2;
	else if(ptOp.length() == 3)	//triangle: !! gleichseitig und rechtwinklig pr¸fen !!
		nType = 3;		
	else if(ptOp.length() == 4 && op.rise() != 0)	//trapecoid
		nType = 1;
	else // all undefined or squared
		nType = 0;	
	
	pl.vis(3);
	
// geometrical mid of opening contour, projected to ptOrg.z
	Point3d ptMid;
	ptMid.setToAverage(ptOp);
	ptMid.setZ(ptOrg.Z());
	// reposition ptMid to frame
	ptMid = ptMid- vz * vz.dotProduct(ptMid - ptOrg);
	ptMid.vis(3);		
		
// Display
	Display dp(1);
	dp.draw(scriptName(),op.coordSys().ptOrg(), vx, vy, 0,0);	
	
// 	get beams from element
	Beam bm[0], bmV[0], bmNotV[0];
	bm = el.beam();
	bmV = vx.filterBeamsPerpendicularSort(bm);

// get beams not vertical	
	for(int i = 0; i < bm.length(); i++)
	{
		if (bmV.find(bm[i]) < 0)
		{
			bmNotV.append(bm[i]);	
			bm[i].ptCen().vis(1);
		}
		else
			bm[i].ptCen().vis(2);
	}	// next i

// sort vertices
	Point3d ptOpSortedX[0];
	ptOpSortedX = Line(ptOrg,vx).orderPoints(ptOp);	
	
// loop left + right
	Beam bmLR[0];
	if (ptOpSortedX.length() < 1)
		return;
	Point3d ptX = ptOpSortedX[0];
	int nSide = -1;
	for(int i = 0; i < 2; i++)
	{
		// declare indices
		int nIndex[0];
		double dPosZ[0];
		// reposition ptX to frame
		ptX = ptX - vz * vz.dotProduct(ptX - ptOrg);
		Body bd(ptX,vy, vx, vz, U(30000),U(1), el.dBeamWidth(),0, nSide, -1);
		bd.vis(6);
		for(int b = 0; b < bmNotV.length(); b++)
		{
			Body bdInt = bmNotV[b].envelopeBody();
			bdInt.intersectWith(bd);
			if (bdInt.volume() > U(10))
			{
				bdInt.vis(5);
				nIndex.append(b);
				dPosZ.append(bdInt.ptCen().Z());	
			}
		}
		
		for(int b = 0; b < nIndex.length(); b++)
		{
			for(int d = 0; d < nIndex.length()-1; d++)
			{
				if(dPosZ[d] > dPosZ[d+1])
				{
					double dTmp = dPosZ[d];
					dPosZ[d] = dPosZ[d+1];
					dPosZ[d+1] = dTmp;
					int nTmp = nIndex[d];
					nIndex[d] = nIndex[d+1];
					nIndex[d+1] = nTmp;					
				}
			}			
		}
		
	// Beam creation vertical
		Beam bmPost;
		bmPost.dbCreate(ptX,vy, vx, vz, U(200),dWidth, el.dBeamWidth(),0, nSide, -1);
		bmPost.setMaterial("NH S10");
		bmPost.setColor(20);
		bmPost.assignToElementGroup(el, TRUE, 0, 'Z');
		bmLR.append(bmPost);
		if (nIndex.length() > 0)
			bmPost.stretchDynamicTo(bmNotV[nIndex[0]]);		
		if (nIndex.length() > 1)
			bmPost.stretchDynamicTo(bmNotV[nIndex[nIndex.length()-1]]);			
		
		ptX.vis(i);
		ptX = ptOpSortedX[ptOpSortedX.length()-1];
		nSide = 1;
	}// next i : loop left + right
	
// Beam creation horizontal
	Beam bmHor;
	// Header/Sturz
	bmHor.dbCreate(ptMid,vx, vy, vz, U(200),dWidth, el.dBeamWidth(),0, 1, -1);
	bmHor.setMaterial("NH S10");
	bmHor.setColor(20);	
	bmHor.assignToElementGroup(el, TRUE, 0, 'Z');	
	if (bmLR.length() > 0)
		bmHor.stretchDynamicTo(bmLR[0]);	
	if (bmLR.length() > 1)
		bmHor.stretchDynamicTo(bmLR[1]);	
	bmHor.transformBy(vy * op.headHeight());
		
	// Sill/Br¸stung	
	bmHor.dbCreate(ptMid,vx, vy, vz, U(200),dWidth, el.dBeamWidth(),0, -1, -1);
	bmHor.setMaterial("NH S10");
	bmHor.setColor(20);	
	bmHor.assignToElementGroup(el, TRUE, 0, 'Z');	
	if (bmLR.length() > 0)
		bmHor.stretchDynamicTo(bmLR[0]);	
	if (bmLR.length() > 1)
		bmHor.stretchDynamicTo(bmLR[1]);	
	bmHor.transformBy(vy * op.sillHeight());	
	
// 	delete beams inside opening
	PlaneProfile pp(pl);
	for(int b = 0; b < bmNotV.length(); b++)
	{
		Point3d ptStart, ptEnd;
		ptStart = bmNotV[b].ptCen() - bmNotV[b].vecX() * 0.5 * bmNotV[b].dL();	
		ptEnd = bmNotV[b].ptCen() + bmNotV[b].vecX() * 0.5 * bmNotV[b].dL();
		if (pp.pointInProfile(ptStart) != _kPointOutsideProfile && pp.pointInProfile(ptEnd) != _kPointOutsideProfile)
			bmNotV[b].dbErase();
	}
	
// 	split vertical beams coincident with opening
	pp.shrink(-dWidth);
	pp.vis(6);
	for(int b = 0; b < bmV.length(); b++)
	{
		PlaneProfile ppBm = bmV[b].envelopeBody().shadowProfile(Plane(ptOrg,vz));
		ppBm.intersectWith(pp);
		ppBm.vis(3);
		if (ppBm.area() > U(10))
		{
			LineSeg ls = ppBm.extentInDir(vy);
			ls.vis(2);
			Point3d ptStartEnd[0];
			ptStartEnd.append(ls.ptStart());
			ptStartEnd.append(ls.ptEnd());
			if (!vy.isCodirectionalTo(bmV[b].vecX()))
				ptStartEnd.swap(0,1);
			
			ptStartEnd[0].vis(1);	
			
			Beam bmSplit;
			bmSplit = bmV[b].dbSplit(ptStartEnd[0], ptStartEnd[1]);
			bmSplit.assignToElementGroup(el, TRUE, 0, 'Z');	 
		}
		
	}	
	eraseInstance();
	
	
	
	
	
	
	
		
#End
#BeginThumbnail

#End
