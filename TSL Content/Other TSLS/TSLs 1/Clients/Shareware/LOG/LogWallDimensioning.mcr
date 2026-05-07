#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 1
#KeyWords Dimension, Log
#BeginContents
//AV 21APR2008: correction direction of dimension (adding orderFunction to dimpoints)

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
PropInt nColor (1,171,T("Color"));
PropDouble dOffsetWA(2,U(500),T("Offset Dim Line Wall"));


	
	if (_bOnInsert) {
		_Pt0 = getPoint(T("insertion point")); // select point
		Viewport vp = getViewport(T("Select a viewport")); // select viewport
  		_Viewport.append(vp);
		showDialog();
  		return;
	}	


setMarbleDiameter(U(4));
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	



// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	setDependencyOnEntity(el);
	

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

vx.vis(_Pt0,1);

// modelspace vars
	Point3d pt0ms = _Pt0;
	pt0ms.transformBy(ps2ms);
	
// Display
	Display dp(nColor);
	double dScale = ps2ms.scale();
	dp.dimStyle(sDimStyle,dScale);	
	
	PLine plOutline = el.plEnvelope();
	plOutline.transformBy(ms2ps);
	plOutline.visualize(2);
	
	
	ElementLog elLog = (ElementLog) el;
if (!elLog.bIsValid()) return;
	Point3d DimPoints[0];

	if (TRUE)
	{

// get the log courses from the ElementLog
LogCourse lgCourses[] = elLog.logCourses();

	Point3d ptLogLeft, ptLogRight;
	Point3d ptLogLeftLast, ptLogRightLast;
	int bLeft, bRight;
	bLeft = FALSE;
	bRight = FALSE;
	int bLeftLast, bRightLast;
	bLeftLast = FALSE;
	bRightLast = FALSE;
	Point3d ptDimLeft[0], ptDimRight[0];
	double dLogLeft, dLogRight;

for (int l=lgCourses.length()-1; l>=0; l--) {
	LogCourse lgCourse = lgCourses[l];
	
	Beam logs[] = lgCourse.beam();
	
	if (logs.length()>0){
		Point3d ptTemp[] = logs[0].realBody().extremeVertices(vx);
		ptLogLeft= ptTemp[0];
		if (l == lgCourses.length()-1){
			dLogLeft = ptLogLeft.dotProduct(vx);
		}
		if (bLeft) ptDimLeft.append(ptLogLeft);
		
		else if (dLogLeft < ptLogLeft.dotProduct(vx)){
			bLeft = TRUE;
			ptDimLeft.append(ptLogLeft);
			if (bLeftLast) ptDimLeft.append(ptLogLeftLast);
		}
		else {
			dLogLeft = ptLogLeft.dotProduct(vx);
			ptLogLeftLast = ptLogLeft;
			bLeftLast = TRUE;
		}

		
		Point3d ptTempEnd[] = logs[logs.length()-1].realBody().extremeVertices(vx);
		ptLogRight = ptTempEnd[1];
		if (l == lgCourses.length()-1){
			dLogRight = ptLogRight.dotProduct(vx);
		}
		if (bRight) ptDimLeft.append(ptLogRight );
		
		else if (dLogRight > ptLogRight.dotProduct(vx)){
			bRight= TRUE;
			ptDimRight.append(ptLogRight );
			if (bRightLast) ptDimRight.append(ptLogRightLast );
		}
		else {
			dLogRight = ptLogRight.dotProduct(vx);
			ptLogRightLast  = ptLogRight ;
			bRightLast= TRUE;
		}

}
	

}

	ptDimRight.append(ptLogRight);
	ptDimLeft.append(ptLogLeft);
	
	for (int i = 0; i < ptDimRight.length(); i++)	DimPoints.append(ptDimRight[i]);
	for (int i = 0; i < ptDimLeft.length(); i++)    DimPoints.append(ptDimLeft[i]);

}
	
	if (TRUE)
	{
		Group gr = el.elementGroup();	
		Group grPar = gr.namePart(0) + "\\" + gr.namePart(1);
		Entity ents[0];
		PLine plOl = el.plOutlineWall();
		//DimPoints.append(plOl.vertexPoints(TRUE));
		plOl.vis(3);
		ents = grPar.collectEntities(FALSE,ElementLog(), _kModelSpace);
		// cast to el
		for (int i = 0; i < ents.length(); i++)
		{
			Element elTmp = (Element)ents[i];
			if (el != elTmp)
			{
				PLine plOlTmp = elTmp.plOutlineWall();
				CoordSys cs;
				cs.setToAlignCoordSys(elTmp.ptOrg(), elTmp.vecX(),elTmp.vecY(),elTmp.vecZ(),elTmp.ptOrg(), elTmp.vecX() * (1+U(1)),elTmp.vecY(),elTmp.vecZ());
				plOlTmp.transformBy(cs);
				plOlTmp.transformBy(-elTmp.vecX() * U(1));
				//plOlTmp.vis(i);
				PlaneProfile pp(plOlTmp);
				PLine plPPOlTmp[]= pp.allRings();
				if (plPPOlTmp.length() > 0)
				{ 
					//plPPOlTmp[0].vis(i);
					PlaneProfile ppEl(plOl);
					ppEl.intersectWith(pp);
					ppEl.vis(i);
					LineSeg ls = ppEl.extentInDir(vx);
					DimPoints.append(ls.ptStart());
					DimPoints.append(ls.ptEnd());					
				}
			}	
		}
	}
	
	if (TRUE)
	{
		Opening op[0];
		op = el.opening();
		for (int i = 0; i < op.length(); i++)
		{
			Point3d pointsWindow[] = op[i].plShape().vertexPoints(TRUE);
			for (int i = 0; i < pointsWindow.length(); i++) DimPoints.append(pointsWindow[i]);
			Point3d ptOpMid;
			ptOpMid.setToAverage(pointsWindow);
			ptOpMid.transformBy(ms2ps);
			ptOpMid.vis(3);

			dp.draw(op[i].description(),ptOpMid,_XW,_YW,0,1.5);
			dp.draw(op[i].width() + "x" + op[i].height(),ptOpMid,_XW,_YW,0,-1.5);
			dp.draw(T("Sillheight") + ":" + (op[i].sillHeight() - ptOrg.Z()) ,ptOpMid,_XW,_YW,0,-4.5);
		}
	}

	for (int i = 0; i < DimPoints.length(); i++) DimPoints[i].transformBy(ms2ps);
	
	Point3d ptDim;
	ptDim = el.ptOrg() - dOffsetWA*el.vecY();
	ptDim.transformBy(ms2ps);
	ptDim = ptDim;
	
	DimLine dlX(ptDim, _XW, _YW);
	//_XW.vis(_Pt0,2);
	DimPoints = Line(ptDim, _XW).orderPoints(DimPoints);
	
	Dim dimX(dlX,  DimPoints, "<>",  "<>",_kDimBoth); 
	dp.draw(dimX);






#End
#BeginThumbnail


#End
