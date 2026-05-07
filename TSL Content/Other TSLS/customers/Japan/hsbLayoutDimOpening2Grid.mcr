#Version 7
#BeginDescription
Version 1.1   25.04.2008   th@hsbCAD.de
   - half grid at element edge fixed
Version 1.0   24.04.2008   th@hsbCAD.de
   - creates a horizontal dimension line of the grid and opening relation
   - openings will be dimensioned to the next grid location
   - optional half grid display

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
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	String sArDisplayMode[] = {T("|Parallel|"),T("|Perpendicular|"),T("|None|")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("|Display mode|") + " " + T("|Delta|"));
	PropString sDisplayModeChain(3,sArDisplayMode,T("|Display mode|") + " " + T("|Chain|"));		

	PropString sHalfGrid(1, sArNY, T("|Add Half Grid|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
	PropString sDescAlias(4,"",T("|Description Alias|"));
	PropInt nColor (0,3,T("|Color|"));
		
// on insert
	if (_bOnInsert) 
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
	  Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
	  _Viewport.append(vp);
	  _Pt0 = getPoint();
	  showDialog();
	  return;
	}

// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost
	
	// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;
	
	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();
	CoordSys csEl = el.coordSys();
	Group group=el.elementGroup();
	Grid gr = group.grid();
	
	if (!gr.bIsValid()){
		reportMessage("\n"+T("|No Valid grid found|"));
		return;
	}
	
	
//Vectors in model space
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	Point3d pt[0];
	Line lnMs(el.ptOrg(),vx);
	
// collect extremes of element
	Point3d ptExtr[0];
	Point3d ptOL[]= el.plOutlineWall().vertexPoints(TRUE);
	ptOL= lnMs.projectPoints(ptOL);
	ptOL= lnMs.orderPoints(ptOL);
	LineSeg lsWall;// = el.segmentMinMax();
	/*ptExtr.append(lsWall.ptStart());
	ptExtr.append(lsWall.ptEnd());		
	ptExtr=  lnMs.projectPoints(ptExtr);
	ptExtr= lnMs.orderPoints(ptExtr);*/
	if (ptOL.length() > 1)
	{
		ptExtr.append(ptOL[0]);
		ptExtr.append(ptOL[ptOL.length()-1]);	
		lsWall = LineSeg(ptExtr[0], ptExtr[1]);	
	}
	if (ptExtr.length() < 1)
		return;
	

//Collect all the grid point inside the wall
	Point3d ptAllGrid [] = gr.intersectPoints(lsWall,vx);//all grid points intersect with wall	
	Point3d ptTotalGrid [] = gr.intersectPoints(lnMs,vx);//all grid points in this direction	
	Point3d ptFilteredGrid[0];
	ptAllGrid =  lnMs.projectPoints(ptAllGrid );
	ptAllGrid =  lnMs.orderPoints(ptAllGrid );
	ptFilteredGrid = ptAllGrid;

// collect half grid points
	Point3d ptHalfGrid[0];
	for (int g = 0; g < ptTotalGrid.length()-1;g++)
		ptHalfGrid.append((ptTotalGrid [g]+ptTotalGrid [g+1])/2)	;
// remove half grid points outside of wall
	for(int j =0; j<ptHalfGrid.length(); j++)
	{
		if (vx.dotProduct(ptExtr[0]-ptHalfGrid[j]) > 0 
		 || vx.dotProduct(ptExtr[ptExtr.length()-1]-ptHalfGrid[j])<0)
		{
			ptHalfGrid.removeAt(j);
			j--;
		}
	}			
		
		
		
	int nHalfGrid = sArNY.find(sHalfGrid,1);

// collect extremes of openings
	Point3d ptOp[0];
	Point3d ptOpGrid[0];
	Opening op [] = el.opening();
	for (int o = 0; o < op.length(); o++)
	{
		Point3d ptOpTmp[] = op[o].plShape().vertexPoints(TRUE);
		ptOpTmp = lnMs.projectPoints(ptOpTmp);
		ptOpTmp = lnMs.orderPoints(ptOpTmp);
		//append the extremes
		if (ptOpTmp.length() > 1)
		{
			ptOp.append(ptOpTmp[0]);
			ptOp.append(ptOpTmp[ptOpTmp.length()-1]);	
			
			// remove half grid points if inside opening
			for(int j =0; j<ptHalfGrid.length(); j++)
			{
				if (vx.dotProduct(ptOpTmp[0]-ptHalfGrid[j]) < 0 
				 && vx.dotProduct(ptOpTmp[ptOpTmp.length()-1]-ptHalfGrid[j])>0)
				{
					ptHalfGrid.removeAt(j);
					j--;
				}
			}			
			
			// segment of opening, collect grid points not to use
			LineSeg lsOp(ptOpTmp[0],ptOpTmp[ptOpTmp.length()-1]);
			ptOpGrid.append(gr.intersectPoints(lsOp,vx));//all grid points intersect with opening				
		}
	}


		
				
// remove grid points inside opening
	for (int o = 0; o < ptOpGrid.length(); o++)
	{
		for(int j =0; j<ptFilteredGrid.length(); j++)
		{
			if(Vector3d(ptOpGrid[o]-ptFilteredGrid[j]).length()<= U(0.1))
			{
				ptFilteredGrid.removeAt(j);
				j--;
			}
		}	
	}

// collect all dim points and append from it's nearest grid point
	pt.append(ptOp);
	pt.append(ptExtr);
	Point3d ptDim[0];
	for (int i = 0; i < pt.length();i++)
	{
		Point3d ptNearest;
		double dGridModule;
		double dDimOffset;
		Vector3d vxDir;
		double dMin = U(100000);
		for (int g = 0; g < ptFilteredGrid.length();g++)
		{
			double dDist = Vector3d(ptFilteredGrid[g]-pt[i]).length();
			if (dDist<dMin)
			{
				dMin = dDist;
				ptNearest = ptFilteredGrid[g];	

				// evaluate current grid module			
				vxDir = pt[i]-ptNearest;
				dDimOffset = vxDir.length();
				vxDir.normalize();
				int nDir = 1;
				if (!vxDir.isCodirectionalTo(vx))
					nDir =-1;
				
				// find nearest in ptAllGrid
				int n;
				for (int j = 0; j < ptAllGrid.length();j++)
					if (Vector3d(ptAllGrid[j]-ptNearest).length() < U(0.1))
						n = j;	
				if (n == 0 && nDir == -1)
					nDir = 1;						
				else if (n == ptAllGrid.length()-1 && nDir == 1)
					nDir = -1;						
										
				dGridModule = abs(vx.dotProduct(ptAllGrid[n] - ptAllGrid[n+nDir]));
					
			}
		}
		
		if (ptAllGrid.length()>1)
		{
			ptDim.append(ptNearest);	
			// uncomment if you only want to show half grid from closest
			//if (dDimOffset>dGridModule/2)
			//{
			//	ptDim.append(ptNearest + vxDir*dGridModule/2);
			//}
		}
		

	}

	ptDim.append(ptOp);
	ptDim.append(ptExtr);
	if(nHalfGrid)
		ptDim.append(ptHalfGrid);
	//ptDim = lnMs.orderPoints(ptDim);
		
// transform and vis
	if (_bOnDebug)
	{
		//for (int i = 0; i < ptAllGrid .length();i++)
		//{
			//ptAllGrid [i].transformBy(ms2ps);
			//
		//}	
		for (int i = 0; i < ptHalfGrid.length();i++)
		{
			ptHalfGrid[i].transformBy(ms2ps);
			ptHalfGrid[i].vis(5);
		}		
		for (int i = 0; i < ptDim.length();i++)
		{
			;//ptDim[i].transformBy(ms2ps);
			//ptDim[i].vis(3);
		}

	}	
	
// Display
	Display dp(nColor);
	double dScale = ps2ms.scale();
	dp.dimStyle(sDimStyle,dScale);	

// some ints
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;

// make up a dimline
	DimLine dlX(_Pt0, _XW, _YW);	
				
// declare dim
	for (int i = 0; i < ptDim.length();i++)
	{
		ptDim[i].transformBy(ms2ps);
		ptDim[i].vis(1);
	}
	Dim dimX(dlX,  ptDim, "<>",  "<>",nDispDelta, nDispChain); 	

	dp.draw(dimX);
	dp.draw(sDescAlias, _Pt0, _XW, _YW,-1,0);	

#End
#BeginThumbnail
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
>`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/__9
`

#End
