#Version 8
#BeginDescription
/// Version 1.8   th@hsbCAD.de   20.04.2010
/// drill bugfixes

Stereotypes:Opening, Drill, Beamcut, Extremes












#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes the panel entity and creates dimlines to it
/// </summary>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="addOverAllDim" Lang=en>
/// If the user appends the command name to the execution key of the tsl in the ruleset, the tsl will 
/// append an additional over all dimensioning to the XY view of the panel.
/// </command>

/// <remark Lang=en>
/// Uses the following Stereotypes: Opening, Drill, Beamcut
/// </remark>

/// History
/// Version 1.8   th@hsbCAD.de   20.04.2010
/// drill bugfixes
/// Version 1.7   th@hsbCAD.de   08.02.2010
/// Arc Dimensioning of contour revised
/// drill dimensioning further enhanced
/// Version 1.6   th@hsbCAD.de   11.11.2009
/// Dimensioning of Openings and Drills revised
/// - segments of openings will be dimensioned (radial or linear) (Stereotype Opening)
/// - circles with a radius <= 20mm will be treated as drills (Stereotype Drill)
/// - circles with a radius > 20mm will be treated as openings (Stereotype Opening)
/// Version 1.5   th@hsbCAD.de   02.11.2009
/// bugfix contour cuts
/// Version 1.4   th@hsbCAD.de   09.09.2009
/// bugfix drill and bulge display
/// Version 1.3   th@hsbCAD.de   13.05.2009
/// slight display adjustments
/// Version 1.2   th@hsbCAD.de   08.04.2009
/// display of grain direction has moved to the tsl hsbPanelGrainDirection which can be linked to a 
/// shopdraw view to display the values of potential tsl's attached to the panel
/// Version 1.1   th@hsbCAD.de   23.02.2009
/// dim flags are toggled automatically
/// dimlines of beamcut alike cutouts are displayed only in front view
/// Version 1.0   th@hsbCAD.de   19.11.2008
/// initial



// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	
	
// on insert
	if (_bOnInsert) {
		
		_Sip.append(getSip());
		_Pt0 = getPoint(T("|Select point near tool|"));
		return;
	}	
//end on insert________________________________________________________________________________
	
// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"addOverAllDim"};
	String sCustomMapTypes[] = {"int"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};

		PropString addOverAllDim(0,sArNY,sCustomMapSettings[0]);
		addOverAllDim.setDescription(T("|Adds an overall dimline.|"));
											
	// find value in _Map, if found, change the property values
		addOverAllDim.set(sArNY[_Map.getString(sCustomMapSettings[0]).atoi()]);
		//dimFromStartEndLength.set(_Map.getString(sCustomMapSettings[3]).atof());				

	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map

		nInd = sArNY.find(addOverAllDim,0); 			if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
		//if (dimFromStartEndLength.atof()>0)					  _Map.setString(sCustomMapSettings[3],dimFromStartEndLength);		
		return;
	}
	
	Sip sip;
	if (_Sip.length()>0)
		sip= _Sip[0]; // would be valid if added to a sip in the drawing
	if (!sip.bIsValid() && _Entity.length()>0)
		sip= (Sip)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
		
	if (!sip.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No Sip found. Instance erased.|"));
		eraseInstance();
		return;
	}

// declare the map of options
	Map mapOption;
	

// append user defined map settings to the options map
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}	
	
// ints
	int bAddOverAllDim= mapOption.getInt("addOverAllDim");
	
	
// declare radius for drill / circular openings
	double dMaxDrillRadius = U(20);	

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());

	Vector3d vxSip= sip.vecX();
	Vector3d vySip = sip.vecY();
	Vector3d vzSip = sip.vecZ();	
	
	Vector3d vxGrain = sip.woodGrainDirection();
//	if (!vxGrain.bIsZeroLength() && vxGrain.isParallelTo(vySip))
//	{
//		vxSip = -vySip;
//		vySip = sip.vecX();	
//	}
		
	
		
	Quader qdrSip(sip.ptCenSolid(),vxSip,vySip,vzSip,sip.solidLength(),sip.solidWidth(),sip.solidHeight(),0,0,0);									
	vxSip.vis(_Pt0,1);	
	vySip.vis(_Pt0,3);
	vzSip.vis(_Pt0,150);	
	Point3d ptCen = sip.ptCenSolid();
	
	int nDebugColorCounter = 1;

// collect plOpenings
	PLine plOpenings[]=sip.plOpenings();

// loop viewing directions
	Vector3d vxArView[] = {vxSip,-vzSip,vzSip};
	Vector3d vyArView[] = {vySip,vxSip,vySip};


// temporaly cache the drills of a dummy beam
	Beam bm;
	bm.dbCreate(sip.realBody());
	AnalysedTool tools[] = bm.analysedTools();
	bm.dbErase();	

// order drills along x-axis
	Vector3d vxOrder = vxSip;
	// adjust if wall like
	if (vzSip.isPerpendicularTo(_ZW))
		vxOrder = _ZW.crossProduct(vzSip);	
	Vector3d vyOrder = vxSip.crossProduct(-vzSip);	
	AnalysedDrill drills[] = AnalysedDrill ().filterToolsOfToolType(tools);
	for (int i=0;i<drills.length();i++)
		for (int j=0;j<drills.length()-1;j++)
		{
			double d1 = vyOrder.dotProduct(_Pt0-drills[j].ptStart());
			double d2 = vyOrder.dotProduct(_Pt0-drills[j+1].ptStart());
			if (d1>d2)
				drills.swap(j,j+1);	
		}
	for (int i=0;i<drills.length();i++)
		for (int j=0;j<drills.length()-1;j++)
		{
			double d1 = vxOrder.dotProduct(_Pt0-drills[j].ptStart());
			double d2 = vxOrder.dotProduct(_Pt0-drills[j+1].ptStart());
			if (d1>d2)
				drills.swap(j,j+1);	
		}
		

	
// flag dims for view	
	int bAddEveryAngle[] = {true,false,false};
	int bAddXLinear[] = {bAddOverAllDim,true,true};
	int bAddYLinear[] = {bAddOverAllDim,false,false};		
	int bAddPointRequest[] = {true,false,false};
			
	
	for (int v=0;v<vxArView.length();v++)
	{		
		Vector3d vx,vy,vz;
		vx = vxArView[v];
		vy = vyArView[v];
		vz = vx.crossProduct(vy);

	// flag if seen in vz
		int bIsNormal;
		if (vz.isParallelTo(sip.vecZ()))
			bIsNormal = true;
			
	// get the planeprofile and the bounding box
		PlaneProfile pp;
		// Version 1.5   th@hsbCAD.de   02.11.2009
		/*if (bIsNormal)
		{
			// rebuild the pp since the model from sip is not accurate
			pp = PlaneProfile(sip.plEnvelope());
			PLine plOp[] = sip.plOpenings();
			for (int o=0;o<plOp.length();o++)
				pp.joinRing(plOp[o],_kSubtract);
		}
		else*/
		
		// up to version 16.0.10.0 there seems to be a problem with shadowProfile for a certain complexity of realbodies
		if (v==0)
			pp = sip.realBody().extractContactFaceInPlane(Plane(sip.ptCen()+vz*.5*sip.dD(vz),vz), dEps);		
		else
			pp = sip.realBody().shadowProfile(Plane(sip.ptCenSolid(),vz));
		//sip.realBody().vis(1);
		pp.vis(3);
		LineSeg lsBox=pp.extentInDir(vx);
		Point3d ptMinMax[] = {lsBox.ptStart(),lsBox.ptEnd()};
		PLine plBox;
		plBox.createRectangle(lsBox,vx,vy);
		PlaneProfile ppBox(plBox);
		ppBox.vis();
	
	// declare lines of the bounding box
		Line lnBox[0];
		lnBox.append(Line(lsBox.ptMid()-.5*vy*abs(vy.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vx));
		lnBox.append(Line(lsBox.ptMid()-.5*vx*abs(vx.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vy));
		lnBox.append(Line(lsBox.ptMid()+.5*vy*abs(vy.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vx));
		lnBox.append(Line(lsBox.ptMid()+.5*vx*abs(vx.dotProduct(lsBox.ptStart()-lsBox.ptEnd())),vy));			
	
		
	// build total dim xy
		PLine plEnvelope;
		// Version 1.7
		// use the predefined contour
		if (bIsNormal)
			plEnvelope=sip.plEnvelope();
		// collect from body
		else
		{
			PLine plRings[]=pp.allRings();
			int bIsOp[] = pp.ringIsOpening();
			for (int i=0;i<plRings.length();i++)
				if (!bIsOp[i] && plRings[i].area()>plEnvelope.area())
					plEnvelope=plRings[i];	
		}
	
		plEnvelope.vis(2);
		
		Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
		LineSeg lsNotOnBox[0], lsAll[0];
	
	// collect linesegments which are not on box and/or bulges of contour
		double dRadiusOnEnvelope[0];
		Point3d ptRadiusCenter[0];	
		double dDiam[0];
						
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
			d1 = plEnvelope.getDistAtPoint(pt[0]);
			d2 = plEnvelope.getDistAtPoint(pt[1]);
			if (j == ptEnvelope.length()-2)		
				d2 = plEnvelope.length();
				
			double dDist = (d1+d2)/2;
			pt3 = plEnvelope.getPointAtDist(dDist);	
			//if(_bOnDebug)reportNotice("\nLine 224 Length:" + Vector3d(pt3 - ptAver).length());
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
					if (PlaneProfile(plEnvelope).pointInProfile(ptCenter)== _kPointInProfile)	
						 nFlip *=-1;			
					ptCenter =pt3+vCenter*dSignedRadius;
					
				// big circle	
					PLine plCirc(vz);
					plCirc.createCircle(pt3+vCenter*dSignedRadius,vz,dSignedRadius);
					plCirc.vis(6);	

				// store the radius
					ptCenter.vis(1);
					ptRadiusCenter.append(ptCenter);
					dRadiusOnEnvelope.append(dSignedRadius);
					
				// add radial dimension to drill
					//if (ptRadiusCenter.length()>0)//bIsCircle && 
					{
						Vector3d vxRadial = (pt[0]-ptCenter)+(pt[1]-ptCenter);
						vxRadial .normalize();
						
						DimRequestRadial drRad(strParentKey,ptCenter,ptCenter+vxRadial *dSignedRadius);
						drRad.addAllowedView(vz, TRUE); //vecView
						addDimRequest(drRad);
						drRad.vis(6);
					}	
					
				}	
			}// end if not straight segment

			else// straight
			{					
				vySeg = vxSeg.crossProduct(vz);
				// test dir
				if (pp.pointInProfile((pt[0]+pt[1])/2+vySeg*U(1)) == _kPointInProfile)
				{
					vySeg*=-1;	
					pt.swap(0,1);	
				}
				LineSeg ls(pt[0],pt[1]);
				if (!plBox.isOn(ls.ptMid()) && !plBox.isOn(pt[0]))
				{
					lsNotOnBox.append(ls);
					ls.vis(5);
					vySeg.vis((pt[0]+pt[1])/2,5);
				}
				lsAll.append(ls);
			}
		}
		
	// test if dimensions need to be 4 sided	
		int nSides=1;
		Line lnX[0], lnY[0];
		Vector3d vxDim[0], vyDim[0];
		vxDim.append(vx);
		vyDim.append(vy);
		vxDim.append(vy);
		vyDim.append(-vx);
		lnX.append(Line(ptCen - vy * .5*qdrSip.dD(vy),vx));
		lnY.append(Line(ptCen - vx * .5*qdrSip.dD(vx),vy));
		if (ptEnvelope.length()>5)	
		{
			vxDim.append(vx);
			vyDim.append(-vy);
			vxDim.append(vy);
			vyDim.append(vx);
			nSides=2;
			// override flag to dim
			bAddPointRequest[v] = true;
		}
	
		
	// build dimrequests
		Point3d ptX[0], ptY[0];
		ptX = Line(ptCen,vx).orderPoints(ptEnvelope);
		ptY = Line(ptCen,vy).orderPoints(ptEnvelope);	
		
		if (ptX.length()<1 || ptY.length()<1)
			return;
		
		int n=-1;	
		for(int i=0; i<lnX.length();i++)
		{
			Point3d pt1,pt2;
			if (bAddXLinear[v])
			{
				pt1 = lnX[i].closestPointTo(ptX[0]);
				pt2 = lnX[i].closestPointTo(ptX[ptX.length()-1]);
		
				DimRequestLinear dr(strParentKey,pt1, pt2,n*vy);
				dr.addAllowedView(vz, TRUE); 
				dr.setMinimumOffsetFromDimLine(U(800)); 
				addDimRequest(dr);
			}
			if (bAddYLinear[v])
			{
				pt1 = lnY[i].closestPointTo(ptY[0]);
				pt2 = lnY[i].closestPointTo(ptY[ptY.length()-1]);
		
				DimRequestLinear dr(strParentKey,pt1, pt2,n*vx);			
				dr.addAllowedView(vz, TRUE); 
				dr.setMinimumOffsetFromDimLine(U(800)); 
				addDimRequest(dr);
			}
			n=1;
		}
	
	
	// collect all dimpoints which are on outer contour
		for(int k=0; k<vxDim.length();k++)
		{
			// collect the dim points
			Point3d ptDim[0];
			for(int i=0; i<ptEnvelope.length()-1;i++)
			{
				double dY = vyDim[k].dotProduct(ptEnvelope[i]-ptCen);	
				double dDistToBox = Vector3d(ptEnvelope[i]-plBox.closestPointTo(ptEnvelope[i])).length();
				if (dDistToBox<dEps && (nSides==1 || (nSides>1 && dY>0)))//plBox.isOn(ptEnvelope[i])
				{
					ptDim.append(ptEnvelope[i]);	
					ptEnvelope[i].vis(k);	
				}
			}
			
			// append potential center points of arc segments
			ptDim.append(ptRadiusCenter);
			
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
			if (ptDim.length()>2 && bAddPointRequest[v])
				for(int i=0; i<ptDim.length();i++)
				{
					DimRequestPoint dr(strParentKey,ptDim[i], vxDim[k], vyDim[k]);
					dr.addAllowedView(vz, TRUE); //vecView
					//dr.setStereotype(j+"_"+k);
					dr.setNodeTextCumm("<>");
					dr.vis(k);// visualize for debugging
					dr.setStereotype("Extremes"); 
					addDimRequest(dr); // append to shop draw engine collector 
				}
		}
	
	// collect openings and drills
		Vector3d vxOp[0],vyOp[0];
		vxOp.append(vx);
		vyOp.append(vy);
		vxOp.append(-vy);
		vyOp.append(vx);			
		PLine plRings[0];
		int bIsOp[] = pp.ringIsOpening();		
		plRings=pp.allRings();

	// replace rings if normal
		if (bIsNormal)
			plRings=sip.plOpenings();

	// run tests
		dRadiusOnEnvelope.setLength(0);
		ptRadiusCenter.setLength(0);	
		for (int i=0;i<plRings.length();i++)
		{
			//if(_bOnDebug)reportNotice("\nLine 415 i:"+ i);
			if (bIsOp[i] || bIsNormal)
			{
				//if(_bOnDebug)reportNotice("\nLine 417 isNormal");
				
				Point3d ptDim[0];
				
				// collect linesegments which are not on box and/or bulges of contour
				PLine plEnvelope = plRings[i];
				Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
				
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
					d1 = plEnvelope.getDistAtPoint(pt[0]);
					d2 = plEnvelope.getDistAtPoint(pt[1]);
					if (j == ptEnvelope.length()-2)		
						d2 = plEnvelope.length();
						
					double dDist = (d1+d2)/2;
					pt3 = plEnvelope.getPointAtDist(dDist);	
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
							if (PlaneProfile(plEnvelope).pointInProfile(ptCenter)== _kPointInProfile)	
								 nFlip *=-1;			
							ptCenter =pt3+vCenter*dSignedRadius;
							
						// big circle	
							PLine plCirc(vz);
							plCirc.createCircle(pt3+vCenter*dSignedRadius,vz,dSignedRadius);
							plCirc.vis(nFlip);	
		
						// store the radius
							ptCenter.vis(1);
							ptRadiusCenter.append(ptCenter);
							dRadiusOnEnvelope.append(dSignedRadius);
							
						}	
					}// end if not straight segment
					else
					{
						ptDim.append(ptEnvelope[j]);
						ptDim.append(ptEnvelope[j+1]);						

					}	


					// test opening for circle
					int bIsCircle, bIsDrill;
					PlaneProfile ppCircle(plRings[i]);
					LineSeg lsCircle=ppCircle.extentInDir(vx);
					PLine plCircle;
					double dRadius = abs(vx.dotProduct(lsCircle.ptStart()-lsCircle.ptEnd()))/2;
					plCircle.createCircle(lsCircle.ptMid(),vz,dRadius);
					//plCircle.vis(6);
					//if(_bOnDebug)reportNotice("\nLine 492 test circle...i:"+i + " j:" + j + "radius: " + dRadius+ " area: " + abs(plCircle.area()-ppCircle.area()));

					if (abs(plCircle.area()-ppCircle.area())<pow(dEps,2))
					{
						bIsCircle=true;
						// append circle data
						//if(ptRadiusCenter.length()<1)
						{
							ptRadiusCenter.append(lsCircle.ptMid());
							dRadiusOnEnvelope.append(dRadius );	
						}
					}




					// dimpoints of circular openings and drills need to link to different stereotypes
					if (bIsCircle && dMaxDrillRadius>=dRadius)
						bIsDrill=true;

					// add extents if straight segments were detected
					if (ptDim.length()>0 && !bIsDrill)
					{
						ptDim.append(lsCircle.ptStart());
						ptDim.append(lsCircle.ptEnd());
					}
					
					// add the min max
					for(int m=0; m<ptMinMax.length();m++)
						ptDim.append(ptMinMax[m]);
						
					// add to x and y dimline of openings	
					for(int m=0; m<ptDim.length();m++)
						for(int k=0; k<vxOp.length();k++)
						{
							DimRequestPoint dr(strParentKey,ptDim[m], vxOp[k], vyOp[k]); 
							dr.addAllowedView(vz, TRUE); //vecView
							dr.setStereotype("Opening");
							dr.setNodeTextCumm("<>");
							dr.vis(4);// visualize for debugging 
							addDimRequest(dr); // append to shop draw engine collector 
						}
						
					// add radial dimension to drill
					/*if (ptRadiusCenter.length()>0)//bIsCircle && 
					{
						Vector3d vxRadial = vx-vy;
						vxRadial.normalize();
						DimRequestRadial drRad(strParentKey,ptRadiusCenter[0],ptRadiusCenter[0]+vxRadial*dRadiusOnEnvelope[0]);
						drRad.addAllowedView(vz, TRUE); //vecView
						addDimRequest(drRad);
						drRad.vis(6);
					}
					*/
					
					// add drill location
					if (ptRadiusCenter.length()>0)
					{
						Point3d ptDrill[0];
						ptDrill = ptMinMax;
						ptDrill.append(ptRadiusCenter[ptRadiusCenter.length()-1]);
						//if(_bOnDebug)reportNotice("\nLine 557 drills " + ptDrill.length());
						for(int m=0; m<ptDrill.length();m++)
						{
							for(int k=0; k<vxOp.length();k++)
							{
								DimRequestPoint dr(strParentKey,ptDrill[m], vxOp[k], vyOp[k]); 
								dr.addAllowedView(vz, TRUE); //vecView
								if (bIsDrill)
									dr.setStereotype("Drill");
								dr.setNodeTextCumm("<>");
								//dr.vis(5);// visualize for debugging 
								addDimRequest(dr); // append to shop draw engine collector 
							}
						}
					}
				}// end opening pline			
			}	
		}	
	
	// add all drills coming from analysed tools
		if(_bOnDebug) reportNotice("\ndrills"+drills.length());
		int bAddRadius=true;
		AnalysedDrill adLast;
		for(int i=0;i<drills.length();i++)
		{
		// add radius' only to drills which are not on same x-pos and vary in diameter	
			if (i==0) 
				adLast = drills[i];
			else if(vxOrder.dotProduct(adLast.ptStart()-drills[i].ptStart())<dEps && abs(adLast.dRadius()-drills[i].dRadius())<dEps) 
				bAddRadius=false;
			else
			{
				bAddRadius=true;
				adLast = drills[i];
			}
			
			if (drills[i].vecZ().isParallelTo(vz) && bAddRadius)
			{
				Vector3d vxRadial = vx-vy;
				vxRadial.normalize();
				DimRequestRadial drRad(strParentKey,drills[i].ptStart(),drills[i].ptStart()+vxRadial*drills[i].dRadius());
				drRad.addAllowedView(vz, TRUE); //vecView
				addDimRequest(drRad);				
			}
			
		// 	add location
			Vector3d vDir = vxSip;
			for(int xy=0;xy<2;xy++)
			{
			// determine direction
				Point3d ptInt[0];
				ptInt =sip.plEnvelope().intersectPoints(Plane(drills[i].ptStart(),vDir));
				double d1, d2;
				Vector3d vyDim = vDir;
				if (ptInt.length()>1)
				{
					d1 = abs(vDir.dotProduct(ptInt[0]-drills[i].ptStart()));
					d2 = abs(vDir.dotProduct(ptInt[1]-drills[i].ptStart()));
					if (d1<d2)
						vyDim *=-1;
				}
				Vector3d vxDim = vyDim.crossProduct(-vz);
				
				Point3d ptDrill[0];
				ptDrill = ptMinMax;	
				ptDrill.append(drills[i].ptStart());			
				for(int m=0; m<ptDrill.length();m++)
				{
					DimRequestPoint dr(strParentKey,ptDrill[m], vxDim, vyDim); 
					dr.addAllowedView(vz, TRUE); //vecView
					dr.setStereotype("Drill");
					dr.setNodeTextCumm("<>");
					//dr.vis(5);// visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector 
				}				
				vDir=vySip;
			}
		}
		
	// add all radials
		// add radial dimension to drill
		for(int i=0;i<dRadiusOnEnvelope.length();i++)
		{
			// ignore doublettes
			if (i>0 && dRadiusOnEnvelope[i] == dRadiusOnEnvelope[i-1] && (ptRadiusCenter[i]-ptRadiusCenter[i-1]).length()<dEps )
				continue;
			Vector3d vxRadial = vx-vy;
			vxRadial.normalize();
			DimRequestRadial drRad(strParentKey,ptRadiusCenter[i],ptRadiusCenter[i]+vxRadial*dRadiusOnEnvelope[i]);
			drRad.addAllowedView(vz, TRUE); //vecView
			addDimRequest(drRad);
			//drRad.vis(6);
		}		

		
		
	// add beamcut like cutouts depth dimension
		for(int i=0;i<lsNotOnBox.length();i++)
		{
			
			LineSeg ls = 	lsNotOnBox[i];
			Vector3d vxSeg = ls.ptEnd()-ls.ptStart();
			vxSeg.normalize();
			vxSeg.vis(ls.ptMid(),1);
			if (vxSeg.isParallelTo(vx) || vxSeg.isParallelTo(vy))
				{
				Vector3d vySeg = vxSeg.crossProduct(-vz);
				vySeg.vis(ls.ptMid(),3);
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
						ptInt = plEnvelope.intersectPoints(Plane(ls.ptMid(),vxSeg));
						ptInt = Line(ls.ptMid(),vyToBoxEdge).orderPoints(ptInt);
						Point3d ptInt2Edge[0];
						for (int j=0;j<ptInt.length();j++)
							if (vyToBoxEdge.dotProduct(ptInt[j]-ls.ptMid())>dEps)
								ptInt2Edge.append(ptInt[j]);
						
						
						
						/*DimRequestChain dr(strParentKey, vySeg, vySeg.crossProduct(-vz), _kDimPar, _kDimNone); 
						dr.addNode(ls.ptMid());
						dr.addNode(lnMyEdge.closestPointTo(ls.ptMid()));
						if (ptInt2Edge.length()>0)	
							dr.addNode(ptInt2Edge[0]);				
						// add min max if points not on edge of bounding box
						//DimRequestLinear dr(strParentKey,ls.ptMid(), lnMyEdge.closestPointTo(ls.ptMid()),vxSeg);			
						dr.addAllowedView(-vz, false); 
						dr.setStereotype("Beamcut");
						dr.setMinimumOffsetFromDimLine(0);	
						addDimRequest(dr);*/
						
						Point3d ptDim[0];
						ptDim.append(ls.ptMid());
						ptDim.append(lnMyEdge.closestPointTo(ls.ptMid()));
						for (int p=0;p<ptDim.length();p++)
						{
							DimRequestPoint dr(strParentKey,ptDim[p], vySeg, vySeg.crossProduct(-vz)); 
							dr.addAllowedView(vz, TRUE); //vecView
							dr.setStereotype("Beamcut");
							dr.setNodeTextCumm("<>");			
							addDimRequest(dr);
							dr.vis(66);
						}
	
					}
				}
			}
		}
	// END add beamcut like cutouts depth dimension
	
	// store angled dims
		int bAngleAdded[lsAll.length()];
	// angles on outer contour
		for (int i=0;i<lsAll.length();i++)
		{
			Vector3d vx0,vx1;
			LineSeg ls0,ls1;
			if (i < lsAll.length()-1)
			{
				ls0 = lsAll[i];
				ls1 = lsAll[i+1];
			}
			else
			{
				ls0 = lsAll[i];
				ls1 = lsAll[0];
			}
			vx0 = ls0.ptStart()-ls0.ptEnd();
			vx1 = ls1.ptStart()-ls1.ptEnd();	
			if (vx0.isParallelTo(vx1))
				continue;

			if (!vx0.isPerpendicularTo(vx1))
			{
				if (!bAddEveryAngle[v] && i>0 && bAngleAdded[i-1]) continue;
				Point3d ptX = Line(ls0.ptStart(),vx0).intersect(Plane(ls1.ptMid(),vx1.crossProduct(vz)),0);
				vx0 = ptX-ls0.ptMid();		vx0.normalize();
				vx1 = ptX-ls1.ptMid();		vx1.normalize();
				
			// on sectional views neighbouring angles are not dimensioned
				if (!bAddEveryAngle[v])
				{
					// if one of the vectors appears to be parallel the vy dir, try to replace by a horizontal (vx)
					if(vx0.isParallelTo(vy) && !vx1.isParallelTo(vx))	
						vx0 = vx;
					else if(vx1.isParallelTo(vy) && !vx0.isParallelTo(vx))	
						vx1 = vx;		
				}				
				
				
				double dAngularOffset = U(150);
				Point3d pt0(ptX-vx0*dAngularOffset );
				Point3d pt1(ptX-vx1*dAngularOffset );
				DimRequestAngular dr(strParentKey, ptX,pt0 , pt1 ,  (pt0+pt1)/2); 
				dr.addAllowedView(vz, TRUE); 
				addDimRequest(dr);
				bAngleAdded[i]=true;
			}
			
		}// next i
	}// next v

// show grain direction if existant
	/*Entity entTool[] = sip.eToolsConnected();
	for (int i=0;i<entTool.length();i++)
	{
		TslInst tsl = (TslInst)entTool[i];
		if (tsl.bIsValid() && tsl.scriptName().makeUpper() == "HSBPANELGRAINDIRECTION" && !vxGrain.bIsZeroLength())
		{
			double dScale = tsl.propDouble(0);
			int nColor= tsl.propInt(0);
			double dLL = U(200);
			
			Vector3d vyGrain = vxGrain.crossProduct(-vzSip);

			PLine pl(vzSip);
			pl.addVertex(tsl.ptOrg() + dScale * (vxGrain*.5*dLL - vyGrain*dLL/5));
			pl.addVertex(tsl.ptOrg() + dScale * (vxGrain*dLL));	
			pl.addVertex(tsl.ptOrg() + dScale * (-vxGrain*dLL));	
			pl.addVertex(tsl.ptOrg() + dScale * (-vxGrain*.5*dLL + vyGrain*dLL/5));
			
			DimRequestPLine dr(strParentKey, pl, nColor); 
			dr.addAllowedView(vzSip, TRUE); 
			addDimRequest(dr);
			
			if (tsl.propString(0)!="" || tsl.propString(1)!="")
			{
				Point3d ptLocation= tsl.ptOrg() + vyGrain * 2.5*dScale * dLL/5;
				String sTxt = tsl.propString(0)+" ("+tsl.propString(1)+")";
				DimRequestText drTxt(strParentKey, sTxt, ptLocation, vxGrain, vyGrain); 
				drTxt.addAllowedView(vzSip, true); 
				addDimRequest(drTxt);
			}
						
			break;	
		}
	}*/

	












#End
#BeginThumbnail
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
!V3,/
`





#End
