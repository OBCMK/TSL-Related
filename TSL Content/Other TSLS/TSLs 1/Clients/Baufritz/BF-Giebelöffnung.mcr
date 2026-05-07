#Version 7
#BeginDescription
Version 1.5   23.08.2006   th@hsbCAD.de
   - Rasterstiele über Öffnung korrigiert
Version 1.4   28.02.2005   th@hsbCAD.de
   - Lage Zargenständer von den Parametern der Basisöffnung abhängig
   - die Lage der Zargenständer und des oberen Öffnungsrahmenholzes
     wird nur bei der Neuberechnung des Elementes berechnet
Version 1.3   28.02.2005   th@hsbCAD.de
   - Ausrichtung Säge korrigiert
   - Lage Zarge korrigiert
Version 1.2   27.02.2005   th@hsbCAD.de
   - Zone -3 wird bei Bedarf mit berechnet
Version 1.1   27.02.2005   th@hsbCAD.de
   - erzeugt Rahmenwerk im Giebelelement
   - verfolgt Öffnungskontur aus Basisöffnung
   - Eigenschaften nur änderbar über Basisöffnung
Version 1.0   05.09.2005   th@hsbCAD.de
   - betaversion




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Opening.append(getOpening());
		showDialog();
		
		Element el = _Element[0];
		for (int i = -5 ; i < 6; i++){
			if (i!=0 && el.zone(i).dH() > 0){
				PLine pl = el.plEnvelope(el.zone(i).ptOrg());
				PlaneProfile ppEnv(pl);
				PlaneProfile ppOp(_Opening[0].plShape(el.zone(i).ptOrg()));
				ppOp.intersectWith(ppEnv);
				PLine plOp[] = ppOp.allRings();
				_Map.setPLine("pl" + i, plOp[0], _kAbsolute);
			}
		}
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	Opening op = _Opening[0];
	
	_Pt0 = ptOrg;
	assignToElementGroup(el, TRUE, 0, 'E');

	
// get pline from map
	int nZones[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	int nShZones[0];
	PLine pl[10];
	SolidSubtract sosu;
	PlaneProfile ppZone[10];
	for (int z = 0; z < nZones.length(); z++)
	{
		if (_Map.hasPLine("pl" + nZones[z])){
			pl[z] = _Map.getPLine("pl" + nZones[z]);

			Sheet sh[] = el.sheet(nZones[z]);
			for (int i = 0; i < sh.length(); i++)
				sh[i].joinRing(pl[z], _kSubtract);
		}
	}

	for (int z = 0; z < ppZone.length(); z++){
		ppZone[z] = PlaneProfile(pl[z]);
		
		ppZone[z].intersectWith(PlaneProfile(el.plEnvelope(el.zone(nZones[z]).ptOrg())));//
		PLine plZone[0];
		plZone = ppZone[z].allRings();
		//get biggest ring
		double dZoneArea;
		int nMyRing;
		for (int p = 0; p < plZone.length(); p++)
			if (dZoneArea < plZone[p].area())
			{
				dZoneArea = plZone[p].area();
				nMyRing = p;
			}
		
		if (plZone.length() > 0)
		{
			if (plZone[nMyRing].area() > U(100))
			{	
				Point3d ptOpZn[] = plZone[nMyRing].vertexPoints(TRUE);
				// find starting point
				double dDistToOrg;
				int nMyStart;
				for (int p = 0; p < ptOpZn.length(); p++)
				{
					if (dDistToOrg < vx.dotProduct(ptOpZn[p] - ptOrg) &&  vy.dotProduct(ptOpZn[p] - ptOrg) < U(1))
					{
						dDistToOrg = vx.dotProduct(ptOpZn[p] - ptOrg);
						nMyStart = p;
					}
				}
				ptOpZn[nMyStart].vis(z);
				
				PLine plSaw;
				for (int p = 0; p < ptOpZn.length(); p++)
				{
					int n,m;
					if (z >=5)
					{
						n = nMyStart + p;
						if (n >=  ptOpZn.length())
							n = nMyStart + p - ptOpZn.length();
						//reportNotice("\nz+:" + z + " p:" + p + " n:" + n);	
					}
					else
					{
						n = nMyStart - p;
						if (n < 0)
							n = nMyStart - p + ptOpZn.length();
						//reportNotice("\nz-:" + z + " p:" + p + " n:" + n);	
					}					
					ptOpZn[n].vis(p+1);
					plSaw.addVertex(ptOpZn[n]);
				}
				ElemSaw elSaw;
				if (plSaw.coordSys().vecZ().isCodirectionalTo(vz))
					elSaw = ElemSaw(nZones[z], plSaw, el.zone(nZones[z]).dH() ,1,_kLeft,_kTurnAgainstCourse, _kOverShoot);//+ dAllCNCDepth[z],nAllToolingIndex[z],nSawSide					
				else
					elSaw = ElemSaw(nZones[z], plSaw, el.zone(nZones[z]).dH() ,1,_kRight,_kTurnAgainstCourse, _kOverShoot);//+ dAllCNCDepth[z],nAllToolingIndex[z],nSawSide					

				el.addTool(elSaw);
				
			}// end if area				
		}// endif plZone exists	
	} // next z


	
	
	
// beam action
	PLine pl0;
	if (_Map.hasPLine("pl0")){
		pl0 = _Map.getPLine("pl0");
		pl0.projectPointsToPlane(Plane(ptOrg, vz),vz);
		
		
		PlaneProfile ppOp(pl0);
		PlaneProfile pp0(el.plEnvelope());
		ppOp.intersectWith(pp0);
		ppOp.vis(6);
		Display dp(nColor);
		dp.draw(ppOp);
		PLine pl0Op[] = ppOp.allRings();

		Point3d pt0[0];
		if (pl0Op.length() > 0){
			pt0 = pl0Op[0].vertexPoints(TRUE);
			pt0 = Line(ptOrg, vx).orderPoints(pt0);
			pt0[0].vis(1);
			pt0[pt0.length() -1].vis(3);			
		}

		// get average midpoint
		Point3d ptMid;
		ptMid.setToAverage(pt0);
		ptMid.vis(6);


		Beam bmNew, bmH[0], bmV[0], bmLExtr[0], bmRExtr[0];
		if (_bOnElementConstructed || _bOnDebug)//!_Map.hasInt("BeamAction")){
		{
			_Beam = el.beam();
			Beam bm[0];
			
			// collect all beams intersecting the opening
			Body bd(pl0, vz * U(2000), 0);
			Body bdArLX[0], bdArRX[0];
			Body bdLX (pt0[0], vy, vx, vz, U(20000), U(60), U(1000), 0,1,0);
			Body bdRX (pt0[pt0.length()-1], vy, vx, vz, U(20000), U(10), U(1000), 0,0,0);
			bdLX.vis(2);
			for (int b = 0; b < _Beam.length(); b++)
			{
				if (_Beam[b].envelopeBody().hasIntersection(bd))
					bm.append(_Beam[b]);
				if (_Beam[b].envelopeBody().hasIntersection(bdLX) && !_Beam[b].vecX().isParallelTo(vy))
				{
					bdArLX.append(bdLX);  
					bdArLX[bdArLX.length()-1].intersectWith(_Beam[b].envelopeBody());
					bmLExtr.append(_Beam[b]);	
				}
				if (_Beam[b].envelopeBody().hasIntersection(bdRX) && !_Beam[b].vecX().isParallelTo(vy))
				{
					bdArRX.append(bdRX);  
					bdArRX[bdArRX.length()-1].intersectWith(_Beam[b].envelopeBody());
					bmRExtr.append(_Beam[b]);						
					
				}
			}
			
			// collect all top and bottom beams at extremes of opening______________________________________
			// sort intersectional beams left
			for (int b = 0; b < bmLExtr.length(); b++)
			{
				for (int c = 0; c < bmLExtr.length()-1; c++)
				{
					if (vy.dotProduct(bdArLX[c].ptCen() - ptOrg) > vy.dotProduct(bdArLX[c+1].ptCen() - ptOrg))
					{
						bdArLX.swap(c, c+1);
						bmLExtr.swap(c, c+1);	
					}
				}				
			}	

			// sort intersectional beams right
			for (int b = 0; b < bmRExtr.length(); b++)
			{
				for (int c = 0; c < bmRExtr.length()-1; c++)
				{
					if (vy.dotProduct(bdArRX[c].ptCen() - ptOrg) > vy.dotProduct(bdArRX[c+1].ptCen() - ptOrg))
					{
						bdArRX.swap(c, c+1);
						bmRExtr.swap(c, c+1);	
					}
				}				
			}	
			
			
							
			bmV = vx.filterBeamsPerpendicularSort(bm);
			bmH = vy.filterBeamsPerpendicularSort(bm);			
			for (int b = 0; b < bmV.length(); b++)
				bmV[b].envelopeBody().vis(1);
			for (int b = 0; b < bmH.length(); b++){
				pt0 = Line(ptOrg, bmH[b].vecX()).orderPoints(pt0);
				//bmH[b].dbSplit(pt0[0], pt0[pt0.length()-1]);//envelopeBody().vis(3);
			}
		//	_Map.setInt("BeamAction", FALSE);		
		//}
		
				
		LineSeg lsOp[0];
		Point3d ptPP[] = pl0Op[0].vertexPoints(FALSE);
		for (int p = 0; p < ptPP.length()-1; p++)
		{
			//ptPP[p] = ptPP[p] - vz * (vz.dotProduct(ptOrg - ptPP[p]) - 0.5 * el.dBeamWidth());
			LineSeg ls(ptPP[p], ptPP[p+1]);
			if (pl0.isOn(ls.ptMid()))
			{
				ls.transformBy(-vz * 0.5 * el.dBeamWidth());
				lsOp.append(ls);
				
			}
		}		
		//reportNotice("\ncreate:" + lsOp.length() + "//" + bmRExtr.length());	
		for (int p = 0; p < lsOp.length(); p++){
			// analyze  ls
			Vector3d vxLs = lsOp[p].ptEnd() - lsOp[p].ptStart();
			Vector3d vyLs;
			vxLs.normalize();
			String sBmName;
			
			
			// vertical seg (side)
			if (vxLs.isParallelTo(vy))
				//Left
				if (vx.dotProduct(lsOp[p].ptMid() - ptMid) < 0){
					sBmName = "bmL";
					vxLs.vis(lsOp[p].ptMid(),1);
				}
				//right
				else{
					sBmName = "bmR";					
					vxLs.vis(lsOp[p].ptMid(),2);
				}
			// horizontal
			else if (vxLs.isParallelTo(vx))	{
				sBmName = "bmB";	
				vxLs.vis(lsOp[p].ptMid(),90);
			}	
			// triangle side etc.
			else{
				if (lsOp[p].ptEnd().Z() < lsOp[p].ptStart().Z())
					vxLs = -vxLs;
				
				vyLs.vis(lsOp[p].ptMid(),3);
				
				//Left
				if (vx.dotProduct(vxLs) > 0){
					vxLs.vis(lsOp[p].ptMid(),4);
					sBmName = "bmLT";
				}
				//Right
				else{
					vxLs.vis(lsOp[p].ptMid(),5);
					sBmName = "bmRT";
				}				
			}
			vyLs = vxLs.crossProduct(vz);
			double dBmL, dBmW, dBmH;
			dBmL = Vector3d(lsOp[p].ptEnd() - lsOp[p].ptStart()).length();
			//if (!_Map.hasEntity(sBmName)){
				//reportNotice("\ncreate:");
				if (sBmName == "bmLT")
					bmNew.dbCreate(lsOp[p].ptMid(), vxLs, vyLs, vz,dBmL , el.dBeamHeight(), el.zone(0).dH(), 0,-1, 0);
				else
					bmNew.dbCreate(lsOp[p].ptMid(), vxLs, vyLs, vz,dBmL , el.dBeamHeight(), el.zone(0).dH(), 0,1, 0);
				_Beam.append(bmNew);
				bmNew.assignToElementGroup(el,TRUE,0,'Z');
				bmNew.setColor(32);
				bmNew.setLabel(sBmName);
				_Map.setEntity(sBmName, bmNew);		
			//}// end if has entity
						
			
		}// next p
		
		
		
		Beam bmL, bmR, bmLT, bmRT;
		Entity ent;
		ent = _Map.getEntity("bmL");
		bmL = (Beam)ent;
		ent = _Map.getEntity("bmLT");
		bmLT = (Beam)ent;
		ent = _Map.getEntity("bmR");
		bmR = (Beam)ent;
		ent = _Map.getEntity("bmRT");
		bmRT = (Beam)ent;		
		
		// stretch opening rails				
		if (bmL.bIsValid() && bmLExtr.length() > 1)
		{
			bmL.transformBy(-vx * _Map.getDouble("z0Left"));
			bmL.stretchDynamicTo(bmLExtr[0]);
			bmL.stretchDynamicTo(bmLExtr[bmLExtr.length()-1]);
		}
		if (bmL.bIsValid() && bmRT.bIsValid() && bmLExtr.length() > 0)
		{
			bmRT.transformBy(bmRT.vecX().crossProduct(vz)* _Map.getDouble("z0Top"));
			bmRT.stretchDynamicTo(bmLExtr[0]);
			bmRT.stretchDynamicTo(bmL);
		}
		if (bmR.bIsValid() && bmLExtr.length() > 1)
		{
			bmR.transformBy(vx * _Map.getDouble("z0Right"));			
			bmR.stretchDynamicTo(bmRExtr[0]);
			bmR.stretchDynamicTo(bmRExtr[bmRExtr.length()-1]);
		}				
		if (bmR.bIsValid() && bmLT.bIsValid() && bmRExtr.length() > 0)
		{
			bmLT.transformBy(bmLT.vecX().crossProduct(-vz)* _Map.getDouble("z0Top"));			
			bmLT.stretchDynamicTo(bmRExtr[0]);
			bmLT.stretchDynamicTo(bmR);
		}	
		
		
		// stretch studs intersecting the opening to top opening rail
		for(int b = 0; b < bmV.length(); b++)
		{
			if (bmL.bIsValid())
			{
				if(abs(vx.dotProduct(bmV[b].ptCen() - bmL.ptCen()) < el.dBeamHeight()))
					bmV[b].dbErase();
				else if (bmRT.bIsValid())
				{
					// define static cut on upper surface of RT
					Cut ctRT(bmRT.ptCen() + 0.5 * bmRT.vecD(vy) * bmRT.dD(vy), bmRT.vecD(-vy));
					bmV[b].addToolStatic(ctRT,1);
				}
			}

			else if (bmR.bIsValid())
			{
				double dX = abs(vx.dotProduct(bmV[b].ptCen() - bmL.ptCen()));
				if( dX < el.dBeamHeight())
					bmV[b].dbErase();
				else if (bmLT.bIsValid())
				{
					// define static cut on upper surface of LT
					Cut ctLT(bmLT.ptCen() + 0.5 * bmLT.vecD(vy) * bmLT.dD(vy), bmLT.vecD(-vy));
					bmV[b].addToolStatic(ctLT,1);
				}
			}	
			;	
		}// next b	
		}// end bOnConstructed	
	}




#End
#BeginThumbnail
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
?)$5U,3<,,CI0!PO@MF-E,I8D*_`STXH`WZ`"@#__V0``
`


#End
