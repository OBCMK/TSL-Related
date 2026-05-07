#Version 7
#BeginDescription
Version 1.0   12.09.2007   th@hsbCAD.de
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0, nArZn, T("|Zone|"));


	PropDouble dOffBot(0, U(80), T("|Offset bottom|"));	
	PropDouble dOffTop(1, U(25), T("|Offset top|"));
	PropDouble dOffLeft(2, U(25), T("|Offset left|"));
	PropDouble dOffRight(3, U(30), T("|Offset right|"));	

	PropDouble dOffBotOp(4, U(80), T("|Offset bottom Opening|"));	
	PropDouble dOffTopOp(5, U(25), T("|Offset top Opening|"));
	PropDouble dOffLeftOp(6, U(25), T("|Offset left Opening|"));
	PropDouble dOffRightOp(7, U(30), T("|Offset right Opening|"));	

	PropDouble dShWidth(8, U(100), T("|Width|"));		
	PropDouble dShThick(9, U(27), T("|Thickness|"));
	PropDouble dModule(10, U(120), T("|Module|"));	
	String sArAlign[] = {T("Horizontal"),T("Vertical")};	
	PropString sAlign(0,sArAlign,T("Alignment"));
				
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		_Element.append(getElement());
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
	_Pt0 = ptOrg;
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	
	
// raw contour
	PLine plContour = el.plEnvelope(el.zone(nZn).ptOrg());
	plContour.vis(1);
	Point3d pt[] = plContour.vertexPoints(TRUE);	
	Point3d ptMid;
	ptMid.setToAverage(pt);		ptMid.vis(88);
	pt = plContour.vertexPoints(FALSE);

	LineSeg ls[0];
	for(int p = 0; p < pt.length()-1; p++)
	{
		Vector3d vxP = pt[p+1] - pt[p];
		double dL = vxP.length();
		double dW;
		vxP.normalize();
		Vector3d vyP = vxP.crossProduct(vz);
		
		// bot or top
		if (vx.isParallelTo(vxP))	
		{
			// top
			if (vy.dotProduct(pt[p]-ptMid) > 0)
				dW = dOffTop;
			// bot
			else
				dW = dOffBot;				
		}
		// left or right
		else if (vx.isParallelTo(vyP))	
		{
			// right
			if (vx.dotProduct(pt[p]-ptMid) > 0)
				dW = dOffRight;
			// left
			else
				dW = dOffLeft;			
		}
		// sloped
		else
			dW = dOffTop;
		//vxP.vis(pt[p],1);
		//vyP.vis(pt[p],3);		
		
		ls.append(LineSeg(pt[p] - vyP * dW,pt[p+1] - vyP * dW));
	}
	
// collect intersection points	
	PLine plSh(el.zone(nZn).vecZ());
	for(int p = 0; p < ls.length(); p++)
	{
		LineSeg lsTmp;
		if (p==ls.length()-1)
			lsTmp = ls[0];
		else
			lsTmp = ls[p+1];	
		Line ln(ls[p].ptMid(), ls[p].ptEnd()-ls[p].ptStart());
				
		Vector3d vxP = lsTmp.ptEnd() - lsTmp.ptStart();
		vxP.normalize();
		vxP.vis(lsTmp.ptMid(),1);
		Vector3d vyP = vxP.crossProduct(vz);	
		Plane pn(lsTmp.ptMid(), vyP);
		plSh.addVertex(ln.intersect(pn,0));
	}
	plSh.close();	
	plSh.vis(5);
	
// the planeprofile
	PlaneProfile pp(CoordSys(ptOrg,vx,vy,vz));
	pp.joinRing(plSh,_kAdd);
	
	
// collect openings
	Opening op [] = el.opening();

	for (int o = 0; o < op.length(); o++)
	{
	// raw contour
		PLine plContourOp = op[o].plShape(el.zone(nZn).ptOrg());
		plContourOp.vis(1);
		Point3d ptOp[] = plContourOp.vertexPoints(TRUE);	
		Point3d ptMidOp;
		ptMidOp.setToAverage(pt);
		ptOp = plContourOp.vertexPoints(FALSE);
	
		LineSeg lsOp[0];
		for(int p = 0; p < ptOp.length()-1; p++)
		{
			Vector3d vxP = ptOp[p+1] - ptOp[p];
			double dL = vxP.length();
			double dW;
			vxP.normalize();
			Vector3d vyP = vxP.crossProduct(vz);
			
			// bot or top
			if (vx.isParallelTo(vxP))	
			{
				// top
				if (vy.dotProduct(ptOp[p]-ptMid) > 0)
					dW = dOffTopOp;
				// bot
				else
					dW = dOffBotOp;				
			}
			// left or right
			else if (vx.isParallelTo(vyP))	
			{
				// right
				if (vx.dotProduct(ptOp[p]-ptMid) > 0)
					dW = dOffRightOp;
				// left
				else
					dW = dOffLeftOp;			
			}
			// sloped
			else
				dW = dOffTopOp;	
			lsOp.append(LineSeg(ptOp[p] + vyP * dW,ptOp[p+1] + vyP * dW));
		}// next p
		
	// collect intersection points	
		PLine plOp(el.zone(nZn).vecZ());
		for(int p = 0; p < lsOp.length(); p++)
		{
			LineSeg lsTmp;
			if (p==lsOp.length()-1)
				lsTmp = lsOp[0];
			else
				lsTmp = lsOp[p+1];	
			Line ln(lsOp[p].ptMid(), lsOp[p].ptEnd()-lsOp[p].ptStart());
					
			Vector3d vxP = lsTmp.ptEnd() - lsTmp.ptStart();
			vxP.normalize();
			vxP.vis(lsTmp.ptMid(),1);
			Vector3d vyP = vxP.crossProduct(vz);	
			Plane pn(lsTmp.ptMid(), vyP);
			plOp.addVertex(ln.intersect(pn,0));
		}// next p
		plOp.close();
		plOp.vis(5);
		pp.subtractProfile(PlaneProfile(plOp));	
		
	}//next o		

	pp.vis(3);	
	
// get distribution start
	LineSeg lsBound = pp.extentInDir(vx);
	Point3d ptDistr = lsBound.ptStart();	

	if (vy.dotProduct(lsBound.ptStart()-lsBound.ptEnd())>0)
		ptDistr.setZ(lsBound.ptEnd().Z())	;
	ptDistr.vis(88);	


// distribution vecs
	Vector3d vxD, vyD;
	vxD = vx;
	vyD = vy;
	if (sArAlign.find(sAlign) == 1)
	{
		vxD = vy;
		vyD = vx;
	}
	
// num boards
	int nNumBoards = abs(vx.dotProduct(lsBound.ptStart()-lsBound.ptEnd()))/dShWidth;
	
// loop boards
	for(int i = 0; i < nNumBoards; i++)
	{
		Point3d ptSh = ptDistr + vx * i * dModule;
		PlaneProfile ppRec(CoordSys(ptOrg,vx,vy,vz));
		PLine plRec;
		plRec.createRectangle(LineSeg(ptSh - vy * U(1000), ptSh + vx * dShWidth + vy * U(10000)), vx, vy);	

		ppRec.joinRing(plRec,_kAdd);
		ppRec.intersectWith(pp);	
		
		// collect rings
		PLine plSh[] = ppRec.allRings();
		for(int s= 0; s<plSh.length(); s++)
		{
			Sheet sh;
			if (!_bOnDebug)
				sh.dbCreate(PlaneProfile(plSh[s]),dShThick);
		}
	}

// kill me
	if (!_bOnDebug)	
		eraseInstance();	
			
	
#End
#BeginThumbnail

#End
