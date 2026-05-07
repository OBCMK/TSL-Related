#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   29.07.2010
/// debug info entfernt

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
/// Creates the dimensioning on element shopdrawings
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <property name="offsetBaselineBeam" Lang=en>
/// If the user appends an execution map in the format <command name>;<Value> the dimline
/// will be offseted by the given value.
/// One can also use the dialog of the tsl ruleset definition window to set this parameter
/// </property>

/// <property name="offsetBaselineContour" Lang=en>
/// If the user appends an execution map in the format <command name>;<Value> the dimline
/// will be offseted by the given value.
/// One can also use the dialog of the tsl ruleset definition window to set this parameter
/// </property>

/// <property name="offsetBaselineExtremes" Lang=en>
/// If the user appends an execution map in the format <command name>;<Value> the dimline
/// will be offseted by the given value.
/// One can also use the dialog of the tsl ruleset definition window to set this parameter
/// </property>

/// <property name="offsetBaselineSloped" Lang=en>
/// If the user appends an execution map in the format <command name>;<Value> the dimline
/// will be offseted by the given value.
/// One can also use the dialog of the tsl ruleset definition window to set this parameter
/// </property>

/// History
/// Version 1.2   th@hsbCAD.de   29.07.2010
/// debug info entfernt
/// Version 1.1   th@hsbCAD.de   28.07.2010
/// supports Dialog driven setup of options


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
	String sCustomMapSettings[] = {"offsetBaselineBeam", "offsetBaselineContour", "offsetBaselineExtremes", "offsetBaselineSloped"};
	String sCustomMapTypes[] = {"double","double","double","double"};

// on MapIO
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};
		String sArNotchDimMode[] = {T("|All|"),T("|First Point|"),T("|Center|"),T("|Last Point|")};
		String sArIndividualDepthWidth[] = {T("|at beam head|"),T("|at tool|"),T("|do not show|")};
				
		PropDouble offsetBaselineBeam(0,U(200),T("|Offset Dimline|") + " " + T("|to Beam|"));
		offsetBaselineBeam.setDescription(T("|The offset of the dimension line to the dimensioned object|") + " " + T("|(0 = do not show)|"));		
		PropDouble offsetBaselineContour(1,U(800),T("|Offset Dimline|") + " " + T("|to Contour|"));
		offsetBaselineContour.setDescription(T("|The offset of the dimension line to the dimensioned object|") + " " + T("|(0 = do not show)|"));
		PropDouble offsetBaselineExtremes(2,U(1400),T("|Offset Dimline|") + " " + T("|to Extremes|"));
		offsetBaselineExtremes.setDescription(T("|The offset of the dimension line to the dimensioned object|") + " " + T("|(0 = do not show)|"));		
		PropDouble offsetBaselineSloped(3,U(200),T("|Offset Dimline|") + " " + T("|to sloped Edge|"));
		offsetBaselineSloped.setDescription(T("|The offset of the dimension line to the dimensioned object|") + " " + T("|(0 = do not show)|"));	
		//PropString NotchDimMode(3,sArNotchDimMode,sCustomMapSettings[3]);// NotchDimMode


	// make sure the offsets are not set to zero when called the first time
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],String().formatUnit(U(800),2,0));
		if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],String().formatUnit(U(1200),2,0));
		if(!_Map.hasString(sCustomMapSettings[3]))		_Map.setString(sCustomMapSettings[3],String().formatUnit(U(200),2,0));
												
	// find value in _Map, if found, change the property values
		offsetBaselineBeam.set(_Map.getString(sCustomMapSettings[0]).atof());
		offsetBaselineContour.set(_Map.getString(sCustomMapSettings[1]).atof());
		offsetBaselineExtremes.set(_Map.getString(sCustomMapSettings[2]).atof());
		offsetBaselineSloped.set(_Map.getString(sCustomMapSettings[3]).atof());
	
		
		//showIndividualDepth.set(sArIndividualDepthWidth[_Map.getString(sCustomMapSettings[0]).atoi()]);
		
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map
		if (offsetBaselineBeam>=0)			_Map.setString(sCustomMapSettings[0],offsetBaselineBeam);	
		if (offsetBaselineContour>=0)		_Map.setString(sCustomMapSettings[1],offsetBaselineContour);	
		if (offsetBaselineExtremes>=0)	_Map.setString(sCustomMapSettings[2],offsetBaselineExtremes);	
		if (offsetBaselineSloped>=0)		_Map.setString(sCustomMapSettings[3],offsetBaselineSloped);				
		//nInd = sArIndividualDepthWidth.find(showIndividualDepth,0); 		if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
		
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

// properties
	double dOffsetBaselineBeam= mapOption.getDouble(sCustomMapSettings[0]);
	double dOffsetBaselineContour= mapOption.getDouble(sCustomMapSettings[1]);
	double dOffsetBaselineExtremes= mapOption.getDouble(sCustomMapSettings[2]);
	double dOffsetBaselineSloped= mapOption.getDouble(sCustomMapSettings[3]);

// debug values
	if (_bOnDebug)
	{
		dOffsetBaselineBeam=U(200);
		dOffsetBaselineContour=U(800);
		dOffsetBaselineExtremes=U(1200);
		dOffsetBaselineSloped=U(200);
	}


// parentKey and debug color
	String strParentKey = String("Dim "+scriptName());
	int nDebugColorCounter = 1;
		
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
	// the zonesare hardcoded by now
	nZonesBeam.append(0);
	//nZonesSheet.append(1); // Sheet zones
	//nZonesSip.append(0); // Sip zones
	
// collect genbeams and derived classes
	GenBeam gbAll[] = el.genBeam();
	Beam bm[0];
	Sheet sh[0];
	Sip sip[0];	
	for (int i=0;i<gbAll.length();i++)
	{
		int nZn = gbAll[i].myZoneIndex();
		// beam
		if (nZonesBeam.find(nZn)>-1)
			bm.append((Beam)gbAll[i]);	
		// sheet
		else if (nZonesSheet.find(nZn)>-1)
			sh.append((Sheet)gbAll[i]);	
		// sip
		else if (nZonesSip.find(nZn)>-1)
			sip.append((Sip)gbAll[i]);	
	}
	
// get a pp of all beams in element view
	PlaneProfile ppBm;
	for (int i=0;i<bm.length();i++)
	{
		PlaneProfile pp = bm[i].realBody().shadowProfile(Plane(bm[i].ptCen(),vz));
		pp.vis(32);
		if(ppBm.area()<pow(dEps,2))
			ppBm = pp;
		else
			ppBm.unionWith(pp);
		
	}		
	
// eliminate tolerances
	double dConcaveTol =U(15) ,dConvexTol=10*dEps;
	ppBm.shrink(dConvexTol);
	ppBm.shrink(-dConvexTol);	
	ppBm.shrink(-dConcaveTol );
	ppBm.shrink(dConcaveTol );	
	//ppBm.vis(1);
	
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
			
			
			ppSeg.transformBy(vz*U(200));
			ppSeg.vis(3);
			ppSeg.transformBy(-vz*U(200));
			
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
			}
		
			for (int p = 0; p < ptDim.length();p++)
			{
				DimRequestPoint dr(strParentKey , ptDim[p], vxView, vyView);
				dr.setStereotype("Beam");//
				if(p==0)
					dr.setNodeTextCumm("");				
				else
					dr.setNodeTextCumm("<>");// + sTxtPostFix);	
				dr.addAllowedView(vz, TRUE); //vecView
				dr.vis(nDebugColorCounter++); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector		
			}
			
			//reportNotice("\ni: " + i + " added");
			
			/*
			DimRequestChain dr(strParentKey, vxView, vyView, _kDimPar, _kDimNone); 
			dr.setStereotype("Beam");				
			for (int p = 0; p < ptDim.length();p++)
			{
				// suppress the '0' for chain's and deltas
				if (p==0)	dr.addNode(ptDim[p],"","");	
				else		dr.addNode(ptDim[p],"<>","<>");
			}
			dr.addAllowedView(vz, TRUE); 
			dr.setDeltaOnTop(true);
			dr.setMinimumOffsetFromDimLine(dOffsetBaselineSloped);	
			addDimRequest(dr);	
			*/
			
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

		// beam location
			if (dOffsetBaselineBeam>0)
			{
			// dim points	
				Point3d ptDim[0];
				ptDim = ptExtreme;
				
			// filter beams
				Beam bmFilter[0];					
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
			// collect dimpoints		
				for(int b=0;b<bmFilter.length();b++)	
				{
					Point3d ptCen =bmFilter[b].ptCenSolid();
					ptDim.append(ptCen-vxDim*.5*bmFilter[b].dD(vxDim));
					ptDim.append(ptCen+vxDim*.5*bmFilter[b].dD(vxDim));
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
				dr.setMinimumOffsetFromDimLine(dOffsetBaselineBeam);	
				//dr.vis(nDebugColorCounter++); // visualize for debugging 
				addDimRequest(dr);				
				
						
			}
			
		//	horizontal and vertical frame dimensioning
			if (dOffsetBaselineContour>0)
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
					else			dr.addNode(ptDim[p],"<>","<>");
				}
				dr.addAllowedView(vz, TRUE); 
				dr.setDeltaOnTop(true);
				dr.setMinimumOffsetFromDimLine(dOffsetBaselineContour);	
				addDimRequest(dr);
			}// END horizontal / vertical frame dimensioning
		}// next view
	}
// END Beam Dimensioning	






#End
#BeginThumbnail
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
$@#__V:*`
`

#End
