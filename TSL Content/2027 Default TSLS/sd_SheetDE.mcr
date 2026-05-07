#Version 8
#BeginDescription

value="1.4" date="29may2019" author="nils.gregor@hsbcad.com"> 
Display second point of openings in Y-direction 

Stereotypes:Opening, Drill, Beamcut



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary>
/// Creates all dimensionlines for objects of type sheet
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="showDiameter">
/// If the user appends the command name to the execution key of the tsl in the ruleset, 
/// the tsl will show the diameter as node text.
/// If this option is deactivated all drills will be shown as a radial dimension
/// </command>

/// <remark>
/// Uses the following Stereotypes: Opening, Drill, Beamcut
/// </remark>

/// <version value="1.4" date="29may2019" author="nils.gregor@hsbcad.com"> Display second point of openings in Y-direction </version>
/// Version 1.3   th@hsbCAD.de   08.06.2009
/// Drill dimensioning enhanced
/// Version 1.2   th@hsbCAD.de   20.01.2009
/// Bulges and it's loactions for outer contour added

// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	double dEpsRadius = U(.4);
	double dPi = 3.1415926;
	Sheet sh= _Sheet0; // would be valid if added to a beam in the drawing
	if (!sh.bIsValid() && _Entity.length()>0)
		sh= (Sheet)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
		
	if (!sh.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No sheet found. Instance erased.|"));
		eraseInstance();
		return;
	}

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());

	Vector3d vx= sh.vecX();
	Vector3d vy = sh.vecY();
	Vector3d vz = sh.vecZ();												
	vx.vis(_Pt0,1);	
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);	
	Point3d ptCen = sh.ptCenSolid();
	
	int nDebugColorCounter = 1;

// extreme Points
	Point3d ptExtreme[0];

// declare the map of options
	Map mapOption;
	
// get multipage entity and it's possible data
	Map mapGenerator = _Map.getMap("Generation");
	Entity entCollector = mapGenerator.getEntity("entCollector");
	Map mapMultipage;
	if (entCollector.subMapKeys().find("mapMultipage")>=0) 
	{
		mapMultipage = entCollector.subMap("mapMultipage");
		if(mapMultipage.hasPoint3d("ptMin")) ptExtreme.append(mapMultipage.getPoint3d("ptMin"));
		if(mapMultipage.hasPoint3d("ptMax")) ptExtreme.append(mapMultipage.getPoint3d("ptMax"));
		
		// get options from the map of the multipage
		// settings might well be overwritten by the local execute string of this tsl
		mapOption = entCollector.subMap("Options");
	}	

// check if the tsl will be executed in debug mode within the framework execution
	_kExecuteKey.makeUpper();	
	int n;	
	String sArToken[] = {"showDiameter"};
	String sArTokenUpper[0];
	for (int i=0;i<sArToken.length();i++) 
		sArTokenUpper.append(String(sArToken[i]).makeUpper());
		
	while (_kExecuteKey.token(n)!="")
	{
		String sToken = _kExecuteKey.token(n);
		sToken.trimLeft();
		sToken.trimRight();
		sToken.makeUpper();
		if (sToken .find("DEBUG",0)>-1)
			mapOption.setInt("debug",true);
		else if (sArTokenUpper.find(sToken)>-1 && sArTokenUpper[sArTokenUpper.find(sToken)].length() == sToken.length())
			mapOption.setInt(sArToken[sArTokenUpper.find(sToken)],n+1);	
		n++;	
	}

// ints
	int	bShowDiameter;
	if (mapOption.getInt("showDiameter")>0) bShowDiameter=true;


// get the planeprofile and the bounding box
	PlaneProfile pp = sh.profShape();//realBody().shadowProfile(Plane(ptCen,vz));
	LineSeg lsBox=pp.extentInDir(vx);
	Point3d ptMinMax[] = {lsBox.ptStart(),lsBox.ptEnd()};
	PLine plBox;
	plBox.createRectangle(lsBox,vx,vy);
	PlaneProfile ppBox(plBox);
	pp.vis(2);

// declare lines of the bounding box
	Line lnBox[0];
	lnBox.append(Line(lsBox.ptMid()-.5*vy*abs(vy.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vx));
	lnBox.append(Line(lsBox.ptMid()-.5*vx*abs(vx.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vy));
	lnBox.append(Line(lsBox.ptMid()+.5*vy*abs(vy.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vx));
	lnBox.append(Line(lsBox.ptMid()+.5*vx*abs(vx.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vy));			

	
// build total dim xy
	Point3d ptEnvelope[] = sh.plEnvelope().vertexPoints(false);
	double dRadiusOnEnvelope[0];
	Point3d ptRadiusCenter[0];
	LineSeg lsNotOnBox[0], lsAll[0];


// collect bulges on shape
	for (int j=0;j<ptEnvelope.length()-1;j++)
	{
		dRadiusOnEnvelope.append(0);
		PLine pl = sh.plEnvelope();
		Point3d pt1,pt2,ptAver, pt3;
		pt1 = ptEnvelope[j];
		pt2 = ptEnvelope[j+1];	
		ptAver = (pt1+pt2)/2;
		Vector3d vxDir = pt2-pt1;
		double d12 = vxDir.length();
		vxDir.normalize();
		
		double d1, d2;
		d1 = pl.getDistAtPoint(pt1);
		d2 = pl.getDistAtPoint(pt2);
		if (j == ptEnvelope.length()-2)		
			d2 = pl.length();
			
		double dDist = (d1+d2)/2;
		pt3 = pl.getPointAtDist(dDist);	

		if (Vector3d(pt3 - ptAver).length() > dEps)
		{
		   Vector3d vec12 = pt2-pt1;
		   Vector3d vec13 = pt3-pt1;
		   Vector3d vec23 = pt3-pt2;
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
				if (PlaneProfile(pl).pointInProfile(ptCenter)== _kPointInProfile)	
					 nFlip *=-1;			
				ptCenter =pt3+vCenter*dSignedRadius;
				
			// big circle	
				PLine plCirc(vz);
				plCirc.createCircle(pt3+vCenter*dSignedRadius,vz,dSignedRadius);
				//plCirc.vis(nFlip);	
				
				DimRequestRadial drRad(strParentKey,pt3,pt3+vCenter*nFlip*dSignedRadius);
				drRad.addAllowedView(vz, TRUE); //vecView
				addDimRequest(drRad);
				
			// store the radius
				dRadiusOnEnvelope[j] = 	dSignedRadius;
				ptRadiusCenter.append(ptCenter);
				//ptCenter.vis(1);
			}	
		}// end if not straight segment
	}// next j	


// collect linesegments which are not on box
	for (int j=0;j<ptEnvelope.length()-1;j++)
	{
		Vector3d vxSeg, vySeg;
		Point3d pt[0];
		pt.append(ptEnvelope[j]);
		pt.append(ptEnvelope[j+1]);		
		
		vxSeg = pt[0]-pt[1];
		//ls.ptStart()-ls.ptEnd();
		double dL = vxSeg.length();
		vxSeg.normalize();
		vySeg = vxSeg.crossProduct(vz);
		// test dir
		if (pp.pointInProfile((pt[0]+pt[1])/2+vySeg*U(1)) == _kPointInProfile)
		{
			vySeg*=-1;	
			pt.swap(0,1);	
		}
		LineSeg ls(pt[0],pt[1]);
		if (!plBox.isOn(ls.ptMid()))
		{
			lsNotOnBox	.append(ls);
			//vySeg.vis((pt[0]+pt[1])/2,3);
		}
		lsAll.append(ls);
	}
	
// test if dimensions need to be 4 sided	
	int nSides=1;
	Line lnX[0], lnY[0];
	Vector3d vxDim[0], vyDim[0];
	vxDim.append(vx);
	vyDim.append(vy);
	vxDim.append(vy);
	vyDim.append(-vx);
	lnX.append(Line(ptCen - vy * .5*sh.dW(),vx));
	lnY.append(Line(ptCen - vx * .5*sh.solidLength(),vy));
	if (ptEnvelope.length()>5)	
	{
		vxDim.append(vx);
		vyDim.append(-vy);
		vxDim.append(vy);
		vyDim.append(vx);
		nSides=2;
	}

	
// build dimrequests
	Point3d ptX[0], ptY[0];
	ptX = Line(ptCen,vx).orderPoints(ptEnvelope);
	ptY = Line(ptCen,vy).orderPoints(ptEnvelope);	
	
	if (ptX.length()<0 || ptY.length()<0)
		return;
	
	int m=-1;	
	for(int i=0; i<lnX.length();i++)
	{
		Point3d pt1,pt2;
		{
			pt1 = lnX[i].closestPointTo(ptX[0]);
			pt2 = lnX[i].closestPointTo(ptX[ptX.length()-1]);
	
			DimRequestLinear dr(strParentKey,pt1, pt2,m*vy);
			dr.addAllowedView(vz, TRUE); 
			dr.setMinimumOffsetFromDimLine(U(300)); 
			addDimRequest(dr);
		}
		{
			pt1 = lnY[i].closestPointTo(ptY[0]);
			pt2 = lnY[i].closestPointTo(ptY[ptY.length()-1]);
	
			DimRequestLinear dr(strParentKey,pt1, pt2,m*vx);			
			dr.addAllowedView(vz, TRUE); 
			dr.setMinimumOffsetFromDimLine(U(300)); 
			addDimRequest(dr);
		}
		m=1;
	}


// collect all dimpoints which are on outer contour
	for(int k=0; k<vxDim.length();k++)
	{
		// collect the dim points
		Point3d ptDim[0];
		String sTxt[0];

		for(int i=0; i<ptEnvelope.length()-1;i++)
		{
			double dY = vyDim[k].dotProduct(ptEnvelope[i]-ptCen);	
			double dDistToBox = Vector3d(ptEnvelope[i]-plBox.closestPointTo(ptEnvelope[i])).length();
			if (dDistToBox<dEps && 
				(nSides==1 || (nSides>1 && dY>0))
				&& (dRadiusOnEnvelope.length()>i )//&& dRadiusOnEnvelope[i]<=0)
				)//plBox.isOn(ptEnvelope[i])
			{
				ptDim.append(ptEnvelope[i]);	
				ptEnvelope[i].vis(k);	
			}
		}


		// collect possible center points of a bulges
		for(int i=0; i<ptRadiusCenter.length();i++)
		{
			double dY = vyDim[k].dotProduct(ptRadiusCenter[i]-ptCen);	
			if (dY>0)
			{
				ptDim.append(ptRadiusCenter[i]);	
				ptRadiusCenter[i].vis(k);
				ptDim.append(ptMinMax);	
			}
		}

		
		// add min max if points not on edge of bounding box
		double d1,d2;
		if (ptDim.length()>1 && ptMinMax.length()>1)
		{
			d1 = abs(vxDim[k].dotProduct(ptDim[0]-ptMinMax[0]));
			d2 = abs(vxDim[k].dotProduct(ptDim[1]-ptMinMax[1]));
		}
		if (ptDim.length()==2 && d1>dEps && d2>dEps)
			for(int i=0; i<ptMinMax.length();i++)
				ptDim.append(ptMinMax[i]);
		
		// add dimrequests
		if (ptDim.length()>2)
			for(int i=0; i<ptDim.length();i++)
			{
				DimRequestPoint dr(strParentKey,ptDim[i], vxDim[k], vyDim[k]);
				dr.addAllowedView(vz, TRUE); //vecView
				//dr.setStereotype(j+"_"+k);
				//dr.vis(k);// visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector 
			}
	}

// collect openings and drills
	PlaneProfile ppDrill = sh.realBody().shadowProfile(Plane(ptCen,vz));
	Vector3d vxOp[0],vyOp[0];
	vxOp.append(vx);
	vyOp.append(vy);
	vxOp.append(-vy);
	vyOp.append(vx);			
	PLine plRings[]=ppDrill.allRings();
	int bIsOp[] = ppDrill.ringIsOpening();
	Point3d ptDr[0];
	double dDiam[0];
	int bAllDiamSame = true;//assume that all diameters are the same

	for (int i=0;i<plRings.length();i++)
	{
		if (bIsOp[i])
		{
			// test opening for circle
			int bIsCircle;
			PlaneProfile ppCircle(plRings[i]);
			LineSeg lsCircle=ppCircle.extentInDir(vx);
			PLine plCircle;
			double dRadius = abs(vx.dotProduct(lsCircle.ptStart()-lsCircle.ptEnd()))/2;
			plCircle.createCircle(lsCircle.ptMid(),vz,dRadius);

			double dEpsArea = dPi*dEpsRadius  * (2*dRadius+dEpsRadius);
			//reportNotice("\n" + abs(plCircle.area()-ppCircle.area()) + "//" + dEpsArea);
			if (abs(plCircle.area()-ppCircle.area())<dEpsArea)
			{
				bIsCircle=true;
				
			}
			Point3d ptDim[0];
			for(int i=0; i<ptMinMax.length();i++)
				ptDim.append(ptMinMax[i]);
			
			// append center point
			if (bIsCircle)
			{
				ptDr.append(lsCircle.ptMid());
				dDiam.append(abs(vx.dotProduct(lsCircle.ptStart()-lsCircle.ptEnd())));	
				if (dDiam.length()>1 && abs(dDiam[dDiam.length()-2]-dDiam[dDiam.length()-1])>dEpsRadius )
					bAllDiamSame =false;

			}
			// append non circular openings	
			else
			{
				// filter only extremes
				Point3d ptOpAll[] = plRings[i].vertexPoints(false);
				Point3d ptOp[] = Line(_Pt0,vx).orderPoints(ptOpAll);
			// Version 1.4 get second point of opening in Y-direction
				Point3d ptOpY[] = Line(_Pt0,vy).orderPoints(ptOpAll);

				if (ptOp.length()>1&& ptOpY.length()>1)
				{
					ptDim.append(ptOp[0]);	
					ptDim.append(ptOp[ptOp.length()-1]);	
				// Version 1.4 appended point of opening in Y-direction to the dimension
					ptDim.append(ptOpY[ptOpY.length()-1]);	
				}

				for(int i=0; i<ptDim.length();i++)
				{
					for(int k=0; k<vxOp.length();k++)
					{
						DimRequestPoint dr(strParentKey,ptDim[i], vxOp[k], vyOp[k]); 
						dr.addAllowedView(vz, TRUE); //vecView
						dr.setStereotype("Opening");
						//dr.vis(k);// visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector 
					}
				}	
			}		
		}	
	}	

// add drills
	if (ptDr.length()>0)
	{
		for(int i=0; i<ptMinMax.length();i++)
		{
			ptDr.append(ptMinMax[i]);
			dDiam.append(0);	
			
		}
		if(bAllDiamSame)
			ptDr = Line(_Pt0,vx).orderPoints(ptDr);
			
		for(int i=0; i<ptDr.length();i++)
		{
		// add chain dim to any drill
			for(int k=0; k<vxOp.length();k++)
			{
				DimRequestPoint dr(strParentKey,ptDr[i], vxOp[k], vyOp[k]); 
				dr.addAllowedView(vz, TRUE); //vecView
				dr.setStereotype("Drill");
				
				if (bAllDiamSame && dDiam.length()>2 && i==0)
					dr.setNodeTextCumm(T("|Ø|") +dDiam[1]);
				else if (dDiam[i]>0 && vxOp[k].isParallelTo(vx) && bShowDiameter && !bAllDiamSame)
					dr.setNodeTextCumm("<>" + T("|:Ø|") +dDiam[i]);
				else
					dr.setNodeTextCumm("<>");
				//dr.vis(k);// visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector 
			}
			// add radial dimension to drill
			if (dDiam[i]>0 && !bShowDiameter && !bAllDiamSame)
			{
				Vector3d vxRadial = vx-vy;
				vxRadial.normalize();
				DimRequestRadial drRad(strParentKey,ptDr[i],ptDr[i]+vxRadial*dDiam[i]/2 );
				drRad.addAllowedView(vz, TRUE); //vecView
				addDimRequest(drRad);
			}

		}
	}	 
	
	
// add beamcut like cutouts depth dimension
	for(int i=0;i<lsNotOnBox.length();i++)
	{
		
		LineSeg ls = 	lsNotOnBox[i];
		Vector3d vxSeg = ls.ptEnd()-ls.ptStart();
		vxSeg.normalize();

		if (vxSeg.isParallelTo(vx) || vxSeg.isParallelTo(vy))
			{
			Vector3d vySeg = vxSeg.crossProduct(-vz);
			
			// test offset to the bounding corners
			double d1,d2,d3,d4;
			if (ptMinMax.length()>1)
			{
				d1 = abs(vxSeg.dotProduct(ls.ptStart()-ptMinMax[0]));
				d2 = abs(vxSeg.dotProduct(ls.ptEnd()-ptMinMax[0]));
				d3 = abs(vxSeg.dotProduct(ls.ptStart()-ptMinMax[1]));
				d4 = abs(vxSeg.dotProduct(ls.ptEnd()-ptMinMax[1]));
			}
			
			// append dim only if it's not at corner
			if (d1>dEps && d2>dEps && d3>dEps && d4>dEps)
			{
				// find a parallel line where a very closed test point would be outside of profile
				Line lnMyEdge;
				int bOk;
				for (int j=0;j<lnBox.length();j++)
					if (lnBox[j].vecX().isParallelTo(vxSeg))
					{
						Vector3d vyToBoxEdge = 	(lnBox[j].closestPointTo(ls.ptMid())-ls.ptMid());
						vyToBoxEdge.normalize();
						Point3d ptTest = ls.ptMid()+vyToBoxEdge*dEps;
						if (pp.pointInProfile(ptTest) == _kPointOutsideProfile)
						{
							lnMyEdge = lnBox[j];
							bOk=true;	
						}
					}

				if (bOk)
				{
					Vector3d vyToBoxEdge = 	(lnMyEdge.closestPointTo(ls.ptMid())-ls.ptMid());
					vyToBoxEdge.normalize();
					// test for intersecting points in direction of vyToBoxEdge
					Point3d ptInt[0];
					ptInt = sh.plEnvelope().intersectPoints(Plane(ls.ptMid(),vxSeg));
					ptInt = Line(ls.ptMid(),vyToBoxEdge).orderPoints(ptInt);
					Point3d ptInt2Edge[0];
					for (int j=0;j<ptInt.length();j++)
						if (vyToBoxEdge.dotProduct(ptInt[j]-ls.ptMid())>dEps)
							ptInt2Edge.append(ptInt[j]);
					
					DimRequestChain dr(strParentKey, vySeg, vxSeg, _kDimPar, _kDimNone); 
					dr.addNode(ls.ptMid());
					dr.addNode(lnMyEdge.closestPointTo(ls.ptMid()));
					if (ptInt2Edge.length()>0)	
						dr.addNode(ptInt2Edge[0]);				
					// add min max if points not on edge of bounding box
					//DimRequestLinear dr(strParentKey,ls.ptMid(), lnMyEdge.closestPointTo(ls.ptMid()),vxSeg);			
					dr.addAllowedView(vz, TRUE); 
					dr.setStereotype("Beamcut");
					dr.setMinimumOffsetFromDimLine(0);	
					addDimRequest(dr);

				}
			}
		}
	}
// END add beamcut like cutouts depth dimension

// angles on outer contour
	for (int i=0;i<lsAll.length();i++)
	{
		Vector3d vx0,vx1;
		LineSeg ls0,ls1;
		// flag to determine if a radius is already dimensioned
		int bOk=true;
		if (i < lsAll.length()-1)
		{
			ls0 = lsAll[i];
			ls1 = lsAll[i+1];
			if (dRadiusOnEnvelope[i]>0 || dRadiusOnEnvelope[i+1]>0) bOk=false;
		}
		else
		{
			ls0 = lsAll[i];
			ls1 = lsAll[0];
			if (dRadiusOnEnvelope[0]>0 || dRadiusOnEnvelope[i]>0) bOk=false;			
		}
		vx0 = ls0.ptStart()-ls0.ptEnd();
		vx1 = ls1.ptStart()-ls1.ptEnd();	
		if (vx0.isParallelTo(vx1))
			continue;

		if (!vx0.isPerpendicularTo(vx1) && bOk )
		{
			Point3d ptX = Line(ls0.ptStart(),vx0).intersect(Plane(ls1.ptMid(),vx1.crossProduct(vz)),0);

			vx0 = ptX-ls0.ptMid();		vx0.normalize();
			vx1 = ptX-ls1.ptMid();		vx1.normalize();
			
			double dAngularOffset = U(150);
			Point3d pt0(ptX-vx0*dAngularOffset );
			Point3d pt1(ptX-vx1*dAngularOffset );
			DimRequestAngular dr(strParentKey, ptX,pt0 , pt1 ,  (pt0+pt1)/2); 
			dr.addAllowedView(vz, TRUE); 
			addDimRequest(dr);
		}
		
	}

#End
#BeginThumbnail








#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End