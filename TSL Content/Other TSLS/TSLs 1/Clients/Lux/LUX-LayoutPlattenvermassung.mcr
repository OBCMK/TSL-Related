#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   02.12.2009
/// neue Eigenschaften 'Ausrichtung', 'Abstand'
/// Aussparungen der Geschossverschraubung werden ausgefiltert
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine oder mehrere Maßketten im Layout. Es werden Platten und Stäbe vermaßt, welche dem Zonen-
/// kriterium entsprechen und eine nicht rechteckige Kontur oder Öffnungen haben
/// </summary>

/// <property Zonen Lang=de>
/// Es kann eine oder mehrere Zone gewählt werden. Mehrfachzonen müssen mit einem Semikolon getrennt werden. Bei Leereingabe werden alle 
/// Objekte dargestellt.
/// </property>

/// <property Delta/Ketten Modus Lang=de>
/// Die Ausrichtung und Kombination der Maßtexte kann für beide Maßlinien gesteuert werden.
/// </property>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.1   th@hsbCAD.de   02.12.2009
/// neue Eigenschaften 'Ausrichtung', 'Abstand'
/// Aussparungen der Geschossverschraubung werden ausgefiltert
/// Version 1.0   th@hsbCAD.de   27.11.2009



//basics and props
	Unit(1,"mm"); // script uses mm
	double dEps=U(.1);
	
	PropString sZones(0, "0", T("|Zones|") + " " +  T("|Separate multiple entries by|")+ "' ;'");
	PropDouble dOffsetHor(0, U(10), T("|Offset between dimensions|") + " " + T("|Horizontal|"));
	PropDouble dOffsetVer(1, U(10), T("|Offset between dimensions|") + " " + T("|Vertical|"));
	double dOffset[]={dOffsetHor,dOffsetVer};
	PropInt nColor(0, -1, T("|Color|"));
	String sArMode[] = {T("|parallel|") +" / "+ T("|None|"),T("|None|")+" / "+ T("|parallel|"),T("|parallel|")+" / "+T("|parallel|"),
							T("|perpendicular|") +" / "+T("|None|"),T("|None|")+" / "+ T("|perpendicular|"),T("|perpendicular|")+" / "+T("|perpendicular|"),
							T("|parallel|") +" / "+ T("|perpendicular|"),T("|perpendicular|") +" / "+ T("|parallel|")};
	PropString sDimModeHor(2, sArMode, T("|Delta/Chain Mode|") + " " + T("|Horizontal|"));	
	PropString sDimModeVer(3, sArMode, T("|Delta/Chain Mode|") + " " + T("|Vertical|"));	

	int nArDeltaModes[] = {_kDimPar,_kDimNone,_kDimPar,_kDimPerp,_kDimNone,_kDimPerp,_kDimPar,_kDimPerp};
	int nArChainModes[] = {_kDimNone,_kDimPar,_kDimPar,_kDimNone,_kDimPerp,_kDimPerp,_kDimPerp,_kDimPar};
	
	
	
	
	PropString sDimStyle(1, _DimStyles, T("|Dimstyle|"));
	int nDebug = 0;
	
	if (_bOnInsert) {
		
		Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  		_Viewport.append(vp);
		_Pt0 = getPoint(); // select point
		showDialog(T("|_Default|"));
		return;
	}	

// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));
		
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
	
	double dScale = vp.dScale();
	
// modelspace dimvectors
	Vector3d vxModel=_XW, vyModel=_YW;
	vxModel.transformBy(ps2ms);
	vyModel.transformBy(ps2ms);
			
	
// ints
	int nDimModeHor = sArMode.find(sDimModeHor,0);
	int nDimModeVer = sArMode.find(sDimModeVer,0);
	


	int nZones[0];
	// append multi zones
	for (int i = 0; i < 11; i++)
	{			
		String sToken = sZones.token(i, ";")	;
	
		if (sToken != "")
		{
			sToken.trimLeft();
			sToken.trimRight();				
			int nZn = sToken.atoi();
			if (nZn > -6 && nZn < 6)
				nZones.append(nZn);
		}
	}	

//Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	//dp.textHeight(1/dScale);
	
	
// collect all sheets
	GenBeam gbAll[] = el.genBeam();
	
	for (int i = 0; i < nZones.length(); i++)
	{
	// collect genBeams of zone
		GenBeam gb[0];
		for (int g = 0; g< gbAll.length(); g++)
			if(gbAll[g].myZoneIndex()==nZones[i])
				gb.append(gbAll[g]);
		
	// loop x and y
		Vector3d vxDim[]={_XW,_YW}, vyDim[]={_YW,-_XW};
		
	// the dim location
		Point3d ptDimRef = _Pt0;
		int nDimMode = nDimModeHor;
		int nFlip=1;
		for (int v = 0; v< vxDim.length(); v++)
		{

			if(nDebug) reportNotice("\nview "+v);
			
			
		// order vector
			Vector3d vOrder = vyDim[v];
			if (v==1)vOrder*=-1;
			vOrder.transformBy(ps2ms);
		
		// the protection area to avoid dim collisions and to create dim offsets
			PlaneProfile ppProtect(CoordSys(ptOrg,vx,vy,vz));
			
								
		// order along vxModel
			for (int g = 0; g< gb.length(); g++)
				for (int h = 0; h< gb.length()-1; h++)
				{
					double d1 = vOrder.dotProduct(gb[h].ptCen()-el.ptOrg());
					double d2 = vOrder.dotProduct(gb[h+1].ptCen()-el.ptOrg());
					if (d1>d2)
						gb.swap(h,h+1);	
				}					
				
		// test the contour for non rectangular and openings
			for (int g = 0; g< gb.length(); g++)	
			{
				PlaneProfile pp = gb	[g].realBody().shadowProfile(Plane(ptOrg,vz));
				LineSeg ls = pp.extentInDir(vx);
				PLine plRec;
				plRec.createRectangle(ls,vx,vy);
				PLine plRings[] =pp.allRings();
				int bIsOp[] =pp.ringIsOpening();
				int bDim;
				
				// reset the dimref for the next dim
				ptDimRef = _Pt0;
				
				
			// collect dimpoints to be removed
				String sRemovalList[] = {"LUX-DE_GeschossVerschraubung"};
				Entity eToolsConnected[] = gb[g].eToolsConnected();
				Point3d ptRemove[0];
				for (int t=0; t< eToolsConnected.length();t++)
				{
					Entity ent = eToolsConnected[t];
					TslInst tsl = (TslInst)ent;
					
					for (int r=0; r< sRemovalList.length();r++)
						if (tsl.bIsValid() && tsl.scriptName().makeUpper() == sRemovalList[r].makeUpper())
						{
							Map map = tsl.map();
							for (int m=0; m< map .length();m++)
								if (map.hasPoint3d("ptExtraDim"+m))
								{
									Point3d pt = map.getPoint3d("ptExtraDim"+m);
									pt.transformBy(ms2ps);
									ptRemove.append(pt);	
								}						
						}
				}

			// the contour has openings
				for (int r=0; r< bIsOp.length();r++)
				{
					if (bIsOp[r])
						bDim=true;
					else if(abs(plRec.area()-plRings[r].area())>pow(U(10),2))
						bDim=true;
				}
				
			// append all vertices
				Point3d ptDim[0];
				for (int r=0; r< plRings.length();r++)
				{
					// collect also openings with an area > 0.01m²
					if (plRings[r].area()>pow(U(100),2) && bDim)//!bIsOp[r]
					{
						plRings[r].transformBy(ms2ps);	
						Point3d ptVerteces[0];
						ptVerteces = plRings[r].vertexPoints(true);
						
					// remove verteces which come from a tsl which is declared not to use the published dimpoints (removal list)	
						for (int s=0; s< ptVerteces.length();s++)
						{
							int bAdd=true;
							for (int q=0; q< ptRemove.length();q++)
								if (Vector3d(ptRemove[q]-ptVerteces[s]).length()<dEps)
									bAdd=false;
							if (bAdd)		
								ptDim.append(	ptVerteces[s]);
						}
					}
				}
				
			// 	test rectangular
				if (ptDim.length()==4)
				{ 
					double dX, dY;
					dX = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
					dY = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
					
					if (plRec.area()-(dX*dY)<pow(dEps,2))
						continue;
				}
				
				
			// order dim points and build a protection area
				ptDim = Line(_Pt0,vxDim[v]).orderPoints(ptDim);
				if (ptDim.length()>0)
				{	
					PLine plProtect(vz);
					Point3d ptProtect[0];
					ptProtect=ptDim;
					for (int p=0; p< ptProtect.length();p++)
						ptProtect[p] = ptProtect[p]-vyDim[v]*vyDim[v].dotProduct(ptProtect[p]-_Pt0);
					plProtect.createRectangle(LineSeg(ptProtect[0], ptProtect[ptProtect.length()-1]+nFlip*vyDim[v]*dOffset[v]),vxDim[v],vyDim[v]);			
					//plProtect.vis(5);
					
					PlaneProfile ppThis(plProtect);
					ppThis.shrink(-U(.5));
					if (ppProtect.area()<pow(dEps,2))
						ppProtect = ppThis;
					else
					{
						// test
						PlaneProfile ppTest = ppProtect;
						ppTest.intersectWith(ppThis);
						
						int nCnt;
						while (ppTest.area()>pow(dEps,2) && nCnt<10)
						{
							// shift the loaction if interference with previous dim
							//if (ppTest.area()>pow(dEps,2))
							{
								ppThis.transformBy(nFlip*vyDim[v]*(dOffset[v]+U(2)));
								ppThis.vis(g);
								ptDimRef.transformBy(nFlip*vyDim[v]*(dOffset[v]+U(2)));
								if(nDebug) reportNotice("\ntransforming for "+gb[g].posnum());
								ppTest.intersectWith(ppThis);
							}							
							nCnt++;
							
						}
						ppProtect.unionWith(ppThis);						
					}

					
					DimLine dl(ptDimRef ,vxDim[v],vyDim[v]);
					Dim dim(dl, ptDim, "<>","<>", nArDeltaModes[nDimMode],nArChainModes[nDimMode]); 
					dim.setReadDirection(_YW-_XW);
					dp.draw(dim);
				}
			}	
			nFlip*=-1;
			nDimMode = nDimModeVer;
		}// next v view	
	}// next zone
	
			
		
#End
#BeginThumbnail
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
=:3K*C%.`P)Y%;8;+<:JT&Z,MU]E]_03G&VY__]F/
`

#End
