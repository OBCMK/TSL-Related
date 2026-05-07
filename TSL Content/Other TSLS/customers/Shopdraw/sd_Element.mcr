#Version 8
#BeginDescription
/// Version 1.2    th@hsbCAD.de   22.03.2010
/// supports now beams, sheets, and sips
/// appropriate zones to be given as property on setup



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary>
/// Consumes elements
/// creates several dimrequests in dependency of tool subtype and viewing direction
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="xxx Zone">
/// The user can specify the zones of the designated object to be included in the dimensioning.
/// Multiple entries to be separated by a ","
/// </command>

/// <command name=""Concave Tolerance"">
/// The concave tolerance will will eliminate tolerance issues for any concave corner. This can be used
/// to ignore slight tolerances
/// </command>

/// <command name=""Convexe Tolerance"">
/// The convexe tolerance will will eliminate tolerance issues for any convexe corner. This can be used
/// to ignore slight tolerances
/// </command>

/// <remark>
/// Uses the following Stereotypes: Contour, Beam
/// </remark>

/// History
/// Version 1.2    th@hsbCAD.de   22.03.2010
/// supports now beams, sheets, and sips
/// appropriate zones to be given as property on setup

// basics and props
	U(1,"mm");
	double dEps = U(0.1);

// on insert
	if (_bOnInsert) {
		// when this tsl is inserted as entity in the drawing (so not in shopdraw ruleset)
		Element elem = getElement();
		_Element.append(elem);
		_Pt0 = elem.ptOrg();
		return;
	}	
//end on insert________________________________________________________________________________

// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"beamZone", "sheetZone", "sipZone", "Concave Tolerance","Convex Tolerance", "Offset Element Dimension Chain"};
	String sCustomMapTypes[] = {"string","string","string", "double", "double", "double"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		int nArZone[] = {0,-5,-4,-3,-2,-1,1,2,3,4,5};
		
		PropString beamZone(0,"0",sCustomMapSettings[0]);
		PropString sheetZone(1,"",sCustomMapSettings[1]);
		PropString sipZone(2,"",sCustomMapSettings[2]);

		PropDouble ConcaveTolerance(0,U(30),T("|"+sCustomMapSettings[3]+"|"));
		PropDouble ConvexTolerance(1,dEps*10,T("|"+sCustomMapSettings[4]+"|"));		

		PropDouble OffsetElementChain(2,U(400),T("|"+sCustomMapSettings[5]+"|"));			
		
		beamZone.setDescription(T("|The zone of beams.")); 
		
	// find value in _Map, if found, change the property values
		//beamZone.set(nArZone[_Map.getString(sCustomMapSettings[0]).atoi()]);
		beamZone.set(_Map.getString(sCustomMapSettings[0]));
		sheetZone.set(_Map.getString(sCustomMapSettings[1]));
		sipZone.set(_Map.getString(sCustomMapSettings[2]));

		ConcaveTolerance.set(_Map.getString(sCustomMapSettings[3]).atof());
		ConvexTolerance.set(_Map.getString(sCustomMapSettings[4]).atof());
		OffsetElementChain.set(_Map.getString(sCustomMapSettings[5]).atof());
			
	// if all zones are not set, assume that beams are requested
		if (beamZone=="" && sheetZone=="" && sipZone=="" )
			beamZone.set("0");
			
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map
		//nInd = sArIndividualDepthWidth.find(showIndividualDepth,0); 	 if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
	
			
		_Map.setString(sCustomMapSettings[0],beamZone);
		_Map.setString(sCustomMapSettings[1],sheetZone);
		_Map.setString(sCustomMapSettings[2],sipZone);				

		if (ConcaveTolerance>0)	_Map.setString(sCustomMapSettings[3],ConcaveTolerance);		
		if (ConvexTolerance>0)	_Map.setString(sCustomMapSettings[4],ConvexTolerance);						
		if (OffsetElementChain>0)	_Map.setString(sCustomMapSettings[5],OffsetElementChain);
		return;
	}

// on debug or if the shopdrawing is generated
	if (_bOnDebug || _bOnGenerateShopDrawing) 
	{
		int nEnts = _Entity.length();
		String strRep = scriptName()+" reports "+nEnts+" entities.";
		for (int e=0; e<_Entity.length(); e++) 
		{
			Entity entE = _Entity[e];
			String strEnt = entE.typeName();
			strRep += "\n" + strEnt;
		}
		reportMessage("\n"+strRep );
	}
	
// stop condition	
	if (_Entity.length()==0) return;

// parentKey and debug color
	String strParentKey = String("Dim "+scriptName());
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
			
// cast entity to element	
	Element el = (Element) _Entity[0];
	if (!el.bIsValid()) return;
	
// standards	
	CoordSys csEl = el.coordSys();
	Vector3d vx,vy,vz;
	vx = csEl.vecX();
	vy = csEl.vecY();
	vz = csEl.vecZ();

// zones and types to maintain
	int nZonesBeam[0],nZonesSheet[0],nZonesSip[0];
	for(int i=0;i<3;i++)
	{
		String sOptionZones;
		sOptionZones = mapOption.getString(sCustomMapSettings[i]);
		int nToken;
		String s=sOptionZones.token(nToken,",");
		while (s.length()>0)
		{
			int n = s.atoi();
			if ((String)n==s && (n>-6 && n<6))
			{
				if (i==0)	nZonesBeam.append(n);
				else if (i==1)	nZonesSheet.append(n);
				else if (i==2)	nZonesSip.append(n);								
			}
			nToken++;
			s=sOptionZones.token(nToken,",");
		}
	}
	
	if (_bOnDebug)
		nZonesSip.append(0);
	
// collect genbeams and derived classes
	GenBeam gbAll[] = el.genBeam();
	Beam bm[0];
	Sheet sh[0];
	Sip sip[0];	
	GenBeam gb[0];
	
	for (int i=0;i<gbAll.length();i++)
	{
		int nZn = gbAll[i].myZoneIndex();
		// beam
		if (nZonesBeam.find(nZn)>-1  && gbAll[i].bIsKindOf(Beam()))
		{
			bm.append((Beam)gbAll[i]);	
			gb.append((GenBeam)gbAll[i]);	
		}
		// sheet
		else if (nZonesSheet.find(nZn)>-1  && gbAll[i].bIsKindOf(Sheet()))
			sh.append((Sheet)gbAll[i]);	
		// sip
		else if (nZonesSip.find(nZn)>-1 && gbAll[i].bIsKindOf(Sip()))
		{
			sip.append((Sip)gbAll[i]);	
			gb.append((GenBeam)gbAll[i]);	
		}		
	}

	
// get a pp of all genbeams in zone 0 in element view
	PlaneProfile ppBm;
	for (int i=0;i<gb.length();i++)
	{
		PlaneProfile pp = gb[i].realBody().shadowProfile(Plane(gb[i].ptCen(),vz));
		pp.vis(32);
		if(ppBm.area()<pow(dEps,2))
			ppBm = pp;
		else
			ppBm.unionWith(pp);
		
	}		
	
// eliminate tolerances
	double dConcaveTol =mapOption.getDouble(sCustomMapSettings[3]) ,dConvexTol=mapOption.getDouble(sCustomMapSettings[4]);
	if (_bOnDebug)
	{
		dConcaveTol = U(30);
		dConvexTol = U(1);
	}
	ppBm.shrink(dConvexTol);
	ppBm.shrink(-dConvexTol);	
	ppBm.shrink(-dConcaveTol );
	ppBm.shrink(dConcaveTol );	
	ppBm.vis(1);

// get contour
	PLine plEnvelope = el.plEnvelope();
	plEnvelope.vis(4);
	Point3d ptCenElement = Body(plEnvelope,vz*U(10),0).ptCen();
	ptCenElement.vis(3);
	
// dimension sloped edges
	int bDimSloped = true;
	Point3d ptSlopedContour[0];
	if (bDimSloped)
	{
		Point3d pt[] = plEnvelope.vertexPoints(false);
		for (int i=0;i<pt.length()-1;i++)
		{
			Vector3d vxView,vyView;
			vxView = pt[i+1]-pt[i];
			vxView.normalize();

			//only sloped
			if (vxView.isParallelTo(vx) || vxView.isParallelTo(vy)) continue;
			Point3d ptMid =(pt[i+1]+pt[i])/2;
			// get the vector pointing outside
			vyView = vxView.crossProduct(-vz);
			if (PlaneProfile(plEnvelope).pointInProfile(ptMid+vyView*dEps) != _kPointOutsideProfile)
				vyView*=-1;
			vxView = vyView.crossProduct(vz);
			
			//vxView.vis(ptMid,1);
			//vyView.vis(ptMid,3);
			//vz.vis(ptMid,150);
			
		// get the total length of the beam contour at this segment
			PLine plRec(vz);
			plRec.createRectangle(LineSeg(pt[i]+vyView*dEps,pt[i+1]-vyView*dEps),vxView,vyView);
			PlaneProfile ppSeg(plRec);
			ppSeg.intersectWith(ppBm);
			ppSeg.vis(3);
			
		// collect all vertices which are in the range of the segment
			PLine plAllRings[] = ppSeg.allRings();
			Point3d ptSeg[0];
			for (int r=0;r<plAllRings.length();r++)
			{
				Point3d ptX[] = plAllRings[r].vertexPoints(true);
				for (int p=0;p<ptX.length();p++)
				{
					double d=vyView.dotProduct(ptMid-ptX[p]);
					if (abs(d)<dEps)
						ptSeg.append(ptX[p]);	
				}
			}// next r

		// order segment points and take first and last
			Point3d ptDim[0];
			ptSeg = Line(ptMid,vxView).orderPoints(ptSeg);
			if (ptSeg.length()>0)
			{
				ptDim.append(ptSeg[0]);
				ptDim.append(ptSeg[ptSeg.length()-1]);
				
				DimRequestLinear dr(strParentKey, ptDim[0],ptDim[1], vyView); 
				dr.addAllowedView(vz, TRUE); //vecView
				dr.setStereotype("Contour");
			//	dr.vis(nDebugColorCounter++); // visualize for debugging 
			//	addDimRequest(dr); // append to shop draw engine collector					
			}

			DimRequestChain dr(strParentKey, vxView, vyView , _kDimPar, _kDimNone); 
			dr.setStereotype("Contour");				
			for (int p = 0; p < ptDim.length();p++)
			{
				// suppress the '0' for chain's and deltas
				if (p==0)	dr.addNode(ptDim[p],"","");	
				else		dr.addNode(ptDim[p],"<>","<>");
			}
			dr.addAllowedView(vz, TRUE); 
			dr.setDeltaOnTop(true);
			dr.setMinimumOffsetFromDimLine(0);	
			//addDimRequest(dr);	
			
			for (int p = 0; p < ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey , ptDim[p], vxView, -vyView);
				dr.setStereotype("Contour");//
				if(p==0)
					dr.setNodeTextCumm("");				
				else
					dr.setNodeTextCumm("<>");// + sTxtPostFix);	
				dr.addAllowedView(vz, TRUE); //vecView
				//dr.vis(nDebugColorCounter++); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector		
			}
			// append to global collector
			ptSlopedContour.append(ptDim);	
		}	
		
		
	}	
// end sloped dimensioning


// get outer frame contour
	PLine plFrame(vz);
	PLine plRings[] = ppBm.allRings();
	int bIsOp[] = ppBm.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if(!bIsOp[r] && plFrame.area()<plRings[r].area())
			plFrame = plRings[r];
	plFrame.vis(2);

// Beam Dimensioning_____________________________________________________________________________________________________________________________________
	{	
		Point3d ptExtreme[0];
		LineSeg lsExtreme = ppBm.extentInDir(vx);
		ptExtreme.append(lsExtreme.ptStart());
		ptExtreme.append(lsExtreme.ptEnd());
	
	// test if contour is rectangular
		PLine plRec(vz);
		plRec.createRectangle(lsExtreme,vx,vy);
		int bIsRectangular;
		PlaneProfile ppRec(plRec);
		ppRec.intersectWith(PlaneProfile(plEnvelope));
		if (ppRec.area()<pow(dEps,2))
			bIsRectangular=true;
		
	// standard dimlines	
		Vector3d vxArView[0],vyArView[0];
		vxArView.append(-vx);	vyArView.append(-vy);	//-Y
		vxArView.append(vy);	vyArView.append(-vx);	//-X
	
	// additional dimline directions for non rectangular element shapes
		if (!bIsRectangular)
		{
			vxArView.append(vx);		vyArView.append(vy);	// Y
			vxArView.append(-vy);	vyArView.append(vx);	// X		
		}	
				
		for (int v= 0; v< vxArView.length();v++)
		{
			Vector3d vxDim, vyDim;
			vxDim = vxArView[v];
			vyDim = vyArView[v];

		// genBeam locations
			{
			// dim points	
				Point3d ptDim[0];
				ptDim = ptExtreme;
				
			// beams and sips will be filtered to it's quadrant
				Beam bmFilter[0];	
				Sip sipFilter[0];	
				
				// beams			
				for(int b=0;b<bm.length();b++)
				{
					Point3d ptStart, ptEnd;
					ptStart=bm[b].ptCenSolid()-bm[b].vecX()*.5*bm[b].solidLength();
					ptEnd=bm[b].ptCenSolid()+bm[b].vecX()*.5*bm[b].solidLength();
					
					if ((vyDim.dotProduct(ptStart-ptCenElement)>0 ||
						  vyDim.dotProduct(ptEnd-ptCenElement)>0) && 
						bm[b].vecX().isParallelTo(vyDim))
					{
						bm[b].ptCen().vis(v);
						bmFilter.append(bm[b]);	
					}
				}

				// sips
				for(int b=0;b<sip.length();b++)
				{
					LineSeg ls = PlaneProfile(sip[b].plEnvelope()).extentInDir(vx);
					Point3d ptStart, ptEnd;
					ptStart=ls.ptStart();
					ptEnd=ls.ptEnd();
					
					if ((vxDim.dotProduct(ptStart-ptCenElement)>0 ||
						  vxDim.dotProduct(ptEnd-ptCenElement)>0))
					{
						sip[b].ptCen().vis(v);
						sipFilter.append(sip[b]);	
					}
				}
			// collect dimpoints	 of beams
				for(int b=0;b<bmFilter.length();b++)	
				{
					Point3d ptCen =bmFilter[b].ptCenSolid();
					ptDim.append(ptCen-vxDim*.5*bmFilter[b].dD(vxDim));
					ptDim.append(ptCen+vxDim*.5*bmFilter[b].dD(vxDim));
				}	
				
			// for sips the extremes are collected
				for(int b=0;b<sipFilter.length();b++)	
				{
					LineSeg ls = PlaneProfile(sip[b].plEnvelope()).extentInDir(vx);
					ptDim.append(ls.ptStart());
					ptDim.append(ls.ptEnd());
				}					
					
				DimRequestChain dr(strParentKey, vxDim, vyDim , _kDimPar, _kDimNone); 
				dr.setStereotype("Beam");				
				for (int p = 0; p < ptDim.length();p++)
				{
					// suppress the '0' for chain's and deltas
					if (p==0)	dr.addNode(ptDim[p],"","");	
					else		dr.addNode(ptDim[p],"<>","<>");
				}
				dr.addAllowedView(vz, TRUE); 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(U(200));	
				addDimRequest(dr);				
			}
			
		//	horizontal and vertical frame dimensioning
			{
			// dim points	
				Point3d ptDim[0];
				ptDim = ptExtreme;
				
			// collect additional points of the segmented contour
				Point3d pt[] = plFrame.vertexPoints(false);
				for (int i=0;i<pt.length()-1;i++)
				{
					Vector3d vxSeg,vySeg;
					vxSeg = pt[i+1]-pt[i];
					
				//ignore perp and very short segments
					if (vxSeg.isPerpendicularTo(vxDim) || vxSeg.length()<10*dEps) continue;
					vxSeg.normalize();
					
					Point3d ptMid =(pt[i+1]+pt[i])/2;
				// get the vector pointing outside
					vySeg = vxSeg.crossProduct(-vz);
					if (PlaneProfile(plEnvelope).pointInProfile(ptMid+vySeg*dEps) != _kPointOutsideProfile)
						vySeg*=-1;
					vxSeg = vySeg.crossProduct(vz);
					
				//catch only those segments which are aligned with the dimPerp direction
					if (vySeg.dotProduct(vyDim)<0) continue;				
					
					vxSeg.vis(ptMid,1);
					vySeg.vis(ptMid,v);
					vz.vis(ptMid,150);	
					
					ptDim.append(pt[i]);
					ptDim.append(pt[i+1]);
				}
				
				DimRequestChain dr(strParentKey, vxDim, vyDim , _kDimPar, _kDimNone); 
				dr.setStereotype("Contour");				
				for (int p = 0; p < ptDim.length();p++)
				{
					// suppress the '0' for chain's and deltas
					if (p==0)	dr.addNode(ptDim[p],"","");	
					else		dr.addNode(ptDim[p],"<>","<>");
				}
				dr.addAllowedView(vz, TRUE); 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(mapOption.getDouble(sCustomMapSettings[5]));	
				addDimRequest(dr);
			}// END horizontal / vertical frame dimensioning
		}// next view
	}
// END Beam Dimensioning	








#End
#BeginThumbnail




#End
