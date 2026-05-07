#Version 7
#BeginDescription
Version 1.5   21.04.2006   th@hsbCAD.de
   - bugFix
Version 1.4   20.04.2006   th@hsbCAD.de
   - neue Option 'Material' Stellbrett
   - bugFix untere Fräsung
   - Höhe Stellbrett wird immer aus Senkelmaß des Sparrens berechnet
Version 1.3   20.04.2006   th@hsbCAD.de
   - neue Option 'gültige Bauteile' gestattet die Auswahl der gültigen Bauteiltypen
    bei der Verwendung der gewählten Bearbeitung
   - neue Optionen für unteres Blatt. Die Lage und Breite dieser Ausfräsung kann
     nun getrennt gesteuertwe werden
Version 1.2   29.02.2006   th@hsbCAD.de
   - Fräsung UK Sparren ergänzt
Version 1.1   14.02.2006   th@hsbCAD.de
   - erzeugt Füllhölzer und Stellbretter
   - folgende TSL's werden in der Zeichnung benötigt:
     * hsbTslDummy
     * hsbStellbrettnut
Version 1.0   24.01.2006   th@hsbCAD.de
   - filtert elementweise alle Sparren und erzeugt in Abhängigkeit einer zu
     wählenden Pfette Bearbeitungen am First
   - verwendet SatellitenTSL 'hsbTslDummy'


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	int nDebugMaster = 0;
	U(1,"mm");
	PropDouble dHeightHead(0,U(120), T("Height of Head"));
	PropDouble dYOffsetCut(1,U(74), T("Horizontal Offset Cut"));
	
	PropDouble dYOffsetBlocking(2,U(64),   "A  " + T("Stellbrett") + "    " + T("Horizontal Offset"));
	PropDouble dThicknessBlocking(3,U(25), "       " + T("Thickness Blocking") + " " + T("(0 = none)"));
	PropDouble dGapLengthSB(12, U(5),"       " +  +   T("Gap Depth"));		
	PropDouble dGapBlocking(4,U(1), "       " +  + T("Gap Blocking"));
	PropDouble dDepthBlockingGroove(5,U(4), "       " +  + T("Depth Blocking Groove"));
	PropString dBlockingMat(2,"", "       " +  + T("Material"));
			
	PropDouble dThicknessBlocking2(7,U(50), "B  " + T("Füllholz") + "    " +T("Thickness") + " " + T("(0 = none)"));	
	PropDouble dHeightBlocking2(8,U(195),"       "  +   T("Height") + " " + T("Füllholz"));		
	// ToolB
	String sToolB = "hsbStellbrettnut";
	String sArValidBeams[] = {T("Rafter"), T("Hidden Rafter"), T("Sloped Rafter"),T("Rafter") + " & "  + T("Hidden Rafter"),
		T("Rafter") + " & "  + T("Sloped Rafter"),T("Hidden Rafter") + " & "  + T("Sloped Rafter"), T("All")};
	PropString sValidBeams(1, sArValidBeams,"       "  +    T("Valid Beams for Tool"));
	
	PropDouble dDepth(9, U(5),"       "  +   T("Depth"));	
	PropDouble dGapLength(10, U(5),"       "  +   T("Gap Depth"));	
	PropDouble dGapSide(11, U(2),"       "  +   T("Gap Side"));	

	PropDouble dDepthBottomGroove(6,U(30), "C  " +  T("Bottom Groove Depth"));
	PropDouble dWidthBottomGroove(13,U(27), "       "  +   T("Width Bottom Groove"));
	PropDouble dLateralOffsetBottomGroove(14,U(0), "       "  +   +  T("Lateral Offset Bottom Groove"));	
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,106,T("Color"));

// bOnInsert
	if(_bOnInsert)
	{	
		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);


		PrEntity ssE(T("Select beams to exclude"), Beam());
  		if (ssE.go()) 
   		_Beam = ssE.beamSet();
		for (int i = 0; i < _Beam.length(); i++)
			_Map.setEntity("bmExclude"+i, _Beam[i]);
	
		Beam bmPlate = getBeam(T("Select Plate"));
		// add map if different
		if (_Beam.find(bmPlate) < 0)
		{
			_Map.setEntity("bmPlate", bmPlate);
			_Entity.append(bmPlate);
		}
		
		//_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(106);

	int nValidBeam = sArValidBeams.find(sValidBeams);
	
// get erp and pl from entity	
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++)
	{
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
	}

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
		
// query beam as entity from map
	Beam bmPlate, bmExclude[0];
	// exclusion beams
	for (int i = 0; i < _Map.length(); i++)
	{
		if (_Map.hasEntity("bmExclude"+i))
		{
			Entity ent;
			ent = _Map.getEntity("bmExclude"+i);
			// cast entity to beam
			bmExclude.append((Beam)ent);	
		}
	}			
	
	// plate
	if (_Map.hasEntity("bmPlate"))
	{
		Entity ent;
		ent = _Map.getEntity("bmPlate");
		// cast entity to beam
		bmPlate = (Beam)ent;	
	}	
	
	
// error trap no plate
	if (!bmPlate.bIsValid())
	{
		eraseInstance();
		reportMessage(T("No valid beam found!") + " " + T("Tool will be deleted"));
		return;
	}

	
// projected vector and width of plate
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
	Vector3d vzN = vx.crossProduct(vyN);
	vyN.normalize();
	vzN.normalize();
	double dWPlate = 	bmPlate.dD(vyN);
	double dHPlate = 	bmPlate.dD(vzN);
	Plane pn(bmPlate.ptCen(), vyN);
	
// relocate _Pt0
	_Pt0 = bmPlate.ptCen() + vyN * 0.5 * bmPlate.dD(vyN);
	vyN.vis(_Pt0,3);	
	vzN.vis(_Pt0,150);

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);
	
		
// query beams from roofplane	
	ToolEnt tent = (ToolEnt)erp;
	Beam bmAll[0], bmRafterW[0];

	if (tent.bIsValid()){
		bmAll = tent.beam();	
	}

// collect elements from beams
	Element el[0];
	for (int i = 0; i < bmAll.length(); i++)
	{
		Element elBm = bmAll[i].element();
		if (elBm.bIsValid() && el.find(elBm)<0)
			el.append(elBm);
	}


// declare tsl props
	TslInst tsl;

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];	

// loop over all elements
	for (int e = 0; e < el.length(); e++)
	{
	// declare standards
		CoordSys csE;
		Point3d ptOrgE;
		Vector3d vxE,vyE,vzE;

		csE = el[e].coordSys();
		ptOrgE = csE.ptOrg();
		vxE=csE.vecX();
		vyE=csE.vecY();
		vzE=csE.vecZ();
		csE.vis(e);

		
	
	// derive element width from outline
		Point3d ptOL[] =el[e].plEnvelope().vertexPoints(TRUE);
		ptOL = Line(ptOrgE, vxE).orderPoints(ptOL);
		double dElLength = vxE.dotProduct(ptOL[ptOL.length()-1] - ptOL[0]);		
		
	// collect rafters from type
		Beam bmEl[0], bmRafter[0];
		bmEl = el[e].beam();
		int nValidTypes[] = {_kRafter, _kHiddenRafter, _kSlopedRafter};
		for (int i = 0; i < bmEl.length(); i++)
			if (nValidTypes.find(bmEl[i].type())> -1  && bmExclude.find(bmEl[i]) < 0)
			{
				bmRafter.append(bmEl[i]);
				// append to array of all elements, needed for stellbrett
				if (bmEl[i].type() != _kHiddenRafter)
					bmRafterW.append(bmEl[i]);
			}
		
	
	// sort rafters
		for (int i = 0; i < bmRafter.length(); i++)
		{
			for (int r = 0; r < bmRafter.length()-1; r++)
			{
				Beam bmAux;
				double dDist0 = vx.dotProduct(bmRafter[r].ptCen() - ptOrgE);
				double dDist1 = vx.dotProduct(bmRafter[r+1].ptCen() - ptOrgE);
				if (dDist0 > dDist1)
				{
					bmAux = bmRafter[r];
					bmRafter[r] = bmRafter[r+1];
					bmRafter[r+1] = bmAux;
				}
			}		
		}
		

	

//__// create blocking__________________________________________________________start blocking 2_____________

	// initialize some properties for tooling tsl
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		lstPoints.append(_Pt0 + vyN * U(100));
				
		lstPropDouble.setLength(0);
		lstPropDouble.append(dDepth);
		lstPropDouble.append(dGapLength);
		lstPropDouble.append(dGapSide);
						
		lstPropString.setLength(0);


		if (dThicknessBlocking2 > 0 && dHeightBlocking2 > 0 && _Map.getInt("bBlockingInserted")==FALSE){
		for (int r = 0; r < bmRafter.length()-1; r++)
		{		
			double dDist = vx.dotProduct(bmRafter[r+1].ptCen() - bmRafter[r].ptCen());
			dDist = dDist - 0.5 * (bmRafter[r+1].dD(vx)+bmRafter[r].dD(vx));
			
			if (dDist > U(20))
			{
				Point3d ptBlockingCen = (bmRafter[r].ptCen() + bmRafter[r+1].ptCen())/2;
				ptBlockingCen.transformBy(vyN * vyN.dotProduct(_Pt0 - ptBlockingCen));
				ptBlockingCen.transformBy(vzN * (vzN.dotProduct(_Pt0 - ptBlockingCen) + 0.5 * dHPlate));
				
				if (nDebugMaster)
				{
					Body bdBlocking(ptBlockingCen, vx, vyN, vzN, dDist, dThicknessBlocking2, dHeightBlocking2,0,-1,1);
					dp.draw(bdBlocking);
				}
				else
				{
					Beam bmBlocking;
					bmBlocking.dbCreate(ptBlockingCen, vx, vyN, vzN, dDist, dThicknessBlocking2, dHeightBlocking2,0,-1,1);
					bmBlocking.setColor(32);
					bmBlocking.setName("Füllholz");
					bmBlocking.assignToElementGroup(el[e], TRUE, 0, 'Z');
					bmBlocking.setMaterial("NH");

					if (dDepth == 0)// stretch
					{
						bmBlocking.stretchDynamicTo(bmRafter[r]);
						bmBlocking.stretchDynamicTo(bmRafter[r+1]);
					}
					else// use ToolB
					{
						for(int t = r; t < r+2; t++)// left and right
						{
							if(((nValidBeam == 0 || nValidBeam == 3 || nValidBeam == 4) && bmRafter[t].type() == _kRafter) ||
								((nValidBeam == 1 || nValidBeam == 3 || nValidBeam == 5) && bmRafter[t].type() == _kHiddenRafter) ||
								((nValidBeam == 2 || nValidBeam == 4 || nValidBeam == 5) && bmRafter[t].type() == _kSlopedRafter) ||
								nValidBeam == 6)
							{
								lstBeams.setLength(0);
								lstBeams.append(bmBlocking);
								lstBeams.append(bmRafter[t]);
								tsl.dbCreate(sToolB, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString );	
							}
						}
					}// end ToolB
				}// end else beam creation
				//bmRafter[r].ptCen().vis(r);	
			}//end if // distance > 20mm
		}// next r rafter
		


		}// height and width > 0
//_________________________________________________________________________end blocking 2____________


	// reset tsl props
		lstPoints.setLength(0);
		lstEnts.setLength(0);
		lstBeams.setLength(0);
		lstPropInt.setLength(0);						
		lstPropDouble.setLength(0);	
		lstPropString.setLength(0);								
	// bottom groove beamcut	
		BeamCut bc;	
		if (bmRafter.length() > 0)
		{
			Line lnBc(bmRafter[0].ptCen() - 0.5 * vz * bmRafter[0].dD(vz), vy);
			lnBc.vis(2);
			Point3d ptBc = lnBc.intersect(pn,dYOffsetBlocking + 0.5 * dWPlate);
			ptBc = ptBc - bmPlate.vecX() * bmPlate.vecX().dotProduct(ptBc - ptOrgE);
			ptBc.vis(3);
			bc = BeamCut (ptBc, bmPlate.vecX(),bmPlate.vecD(vyN),bmPlate.vecD(_ZW), dElLength + U(400) , dThicknessBlocking + dGapBlocking, dDepthBottomGroove * 2, 1,-1,0);
			if (nDebugMaster)
				bc.cuttingBody().vis(e);
			lstPoints.append(ptBc + vxE * (0.5 * dElLength + U(300))+ vyN * dLateralOffsetBottomGroove);			
			lstPoints.append(ptBc - vxE * U(150)+ vyN * dLateralOffsetBottomGroove);
			lstPoints.append(ptBc + vxE * dElLength + vyN * dLateralOffsetBottomGroove);					
		}
				
	// do for all rafters

		for (int i = 0; i < bmRafter.length(); i++)
		{	
			Point3d ptStart, ptEnd;
			Line ln(bmRafter[i].ptCen() - 0.5 * vz * bmRafter[i].dD(vz), vy);	
			ptStart = ln.intersect(pn,0.5 * dWPlate + dYOffsetCut);
			//ptStart.vis(2);
			ptEnd = bmRafter[i].ptCen() + 0.5 * (vy * bmRafter[i].dL() + vz * bmRafter[i].dD(vz));
			ptEnd = ptEnd - _ZW * dHeightHead;
			//ptEnd.vis(1);	
			
			Vector3d vxC, vyC, vzC;
			vxC = ptStart - ptEnd;
			vxC.normalize();
			vyC = vx.crossProduct(vxC);
			vyC.vis(ptEnd, e);
			
			if (bmRafter[i].type() == _kRafter || bmRafter[i].type() == _kSlopedRafter)
			{
				Cut ct(ptEnd, vyC);
				bmRafter[i].addTool(ct,0);	
			}
			
			if (i==0)// add cutfor excludebeams
				for (int x = 0; x < bmExclude.length(); x++)
				{
					Cut ct(ptEnd, vyC);
					bmExclude[x].addTool(ct,0);					
				}
			
			
			//do bottom groove
			if (bmExclude.find(bmRafter[i]) < 0)
			{
				lstBeams.append(bmRafter[i]);
				//bmRafter[i].addTool(bc);
			}
		}// next i
	
		
		lstPropDouble.append(dDepthBottomGroove * 2);		//Height
		lstPropDouble.append(dWidthBottomGroove);				//Width
		lstPropDouble.append(dElLength + U(300));				//Length
		lstPropDouble.append(0);									//Rotation

		lstPropString.append(sDimStyle);							//Dimstyle									
		lstPropString.append(T("Middle"));						//Vertical alignment	
		lstPropString.append(T("Left"));							//Horizontal alignment	
		lstPropString.append(T("Middle"));							//Longitudinal alignment
	
		lstPropInt.append(nColor );								//Color		
		
		if (!nDebugMaster && !_Map.getInt("bInserted"))// && 
		{
		
			tsl.dbCreate("hsbTslDummy", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString );
					
		}				
	}// next e element
	
	// set flag that blockings and grooves are created
	if(!nDebugMaster)
	{
		_Map.setInt("bInserted",TRUE);
		_Map.setInt("bBlockingInserted", TRUE);
	}
			


//   create stellbrett___________________________________________________start create stellbrett_____
// create stellbrett 1
	Line lnS(ptOrg - vx * vx.dotProduct(ptOrg - _Pt0),vy);
	// inner reference point
	Point3d ptX = lnS.intersect(pn,0.5 * dWPlate + dYOffsetBlocking - dThicknessBlocking - 0.5 * dGapBlocking);
	ptX.vis(4);
	pn.vis(8);
	//create dummybody to collect rafters
	Body bdDummy(ptX, bmPlate.vecX(), vyN, vzN, bmPlate.dL()*2,dThicknessBlocking + dGapBlocking, U(1000),0,1,-1 );
// sort rafters
	for (int i = 0; i < bmRafterW.length(); i++)
	{
		for (int r = 0; r < bmRafterW.length()-1; r++)
		{
			Beam bmAux;
			double dDist0 = vx.dotProduct(bmRafterW[r].ptCen() - ptOrg);
			double dDist1 = vx.dotProduct(bmRafterW[r+1].ptCen() - ptOrg);
			if (dDist0 > dDist1)
			{
				bmAux = bmRafterW[r];
				bmRafterW[r] = bmRafterW[r+1];
				bmRafterW[r+1] = bmAux;
			}
		}		
	}	


	/*for (int i = 0; i < bmRafterW.length(); i++)
		// calculate stellbrett height
		if (bmRafterW.length() > 0)	
			lnS.transformBy(-vz * bmRafterW[0].dD(vz));
	Point3d ptX2 = lnS.intersect(pn,0.5 * dWPlate + dYOffsetBlocking - 0.5 * dGapBlocking);
	ptX2.vis(1);*/
	Body bdX;
	if (bmRafterW.length() > 0)
		bdX =Body (bmRafterW[0].realBody());
	bdX.intersectWith(bdDummy);
	Point3d ptExtr[] = bdX.extremeVertices(_ZW);
	double dHeightSB = vzN.dotProduct(ptExtr[1]-ptExtr[0]);
	
	
// initialize some properties for tooling tsl
	lstPropInt.setLength(0);
	lstPoints.setLength(0);
	lstPoints.append(_Pt0);
	lstPoints.append(_Pt0 + vyN * U(100));
			
	lstPropDouble.setLength(0);
	lstPropDouble.append(dDepthBlockingGroove);
	lstPropDouble.append(dGapLengthSB);
	lstPropDouble.append(dGapBlocking);
					
	lstPropString.setLength(0);

	if (dHeightSB  > 0 && _Map.getInt("bSBInserted")==FALSE){
	for (int r = 0; r < bmRafterW.length()-1; r++)
	{	
		double dDist = vx.dotProduct(bmRafterW[r+1].ptCen() - bmRafterW[r].ptCen());
		dDist = dDist - 0.5 * (bmRafterW[r+1].dD(vx)+bmRafterW[r].dD(vx));
		
		if (dDist > U(20))
		{
			Point3d ptBlockingCen = (bmRafterW[r].ptCen() + bmRafterW[r+1].ptCen())/2;
			ptBlockingCen.transformBy(vyN * vyN.dotProduct(ptX - ptBlockingCen));
			ptBlockingCen.transformBy(vzN * (vzN.dotProduct(ptX - ptBlockingCen)));
			ptBlockingCen.vis(r);
			
			/*// generate a body intersection to find extreme vertices
			Body bdX(ptBlockingCen, vx, vyN, vzN, dDist * 2, dThicknessBlocking, dHeightSB ,0,1,-1);
			bdX.intersectWith(bmRafterW[r].realBody());
			Point3d ptExtr[] = bdX.extremeVertices(_ZW);
			if (ptExtr.length() > 1)
			{
				double dExtrOff = _ZW.dotProduct(ptExtr[1] - ptExtr[0]);
				if (dExtrOff > 0)
					dHeightSB = dExtrOff;	
			}*/
			
			if (nDebugMaster)
			{
				Body bdBlocking(ptBlockingCen, vx, vyN, vzN, dDist, dThicknessBlocking, dHeightSB ,0,1,-1);
				dp.draw(bdBlocking);
			}
			else
			{
				Beam bmBlocking;
				bmBlocking.dbCreate(ptBlockingCen, vx, vyN, vzN, dDist, dThicknessBlocking, dHeightSB ,0,1,-1);
				bmBlocking.setColor(48);
				bmBlocking.setMaterial(dBlockingMat);
				bmBlocking.setName("Stellbrett");
				
				// find valid element to assign to
				for(int e = 0; e < el.length();e++)
				{
					PlaneProfile ppEnv = PlaneProfile(el[e].plEnvelope())	;
					if (ppEnv.pointInProfile(ptBlockingCen) == _kPointInProfile)
					{
						bmBlocking.assignToElementGroup(el[e], TRUE, 0, 'Z');
						break;	
					}
				}

				// contact tooling
				if (dDepthBlockingGroove == 0)// stretch
				{
					bmBlocking.stretchDynamicTo(bmRafterW[r]);
					bmBlocking.stretchDynamicTo(bmRafterW[r+1]);
				}
				else// use ToolB
				{
					for(int t = r; t < r+2; t++)// left and right
					{
						lstBeams.setLength(0);
						lstBeams.append(bmBlocking);
						lstBeams.append(bmRafterW[t]);
						tsl.dbCreate(sToolB, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	
					}
				}// end ToolB
			}// end else beam creation
			//bmRafter[r].ptCen().vis(r);	
		}//end if // distance > 20mm
	}// next r rafter
	

	// set flag that blockings are created
	if (!nDebugMaster && _Map.getInt("bSBInserted") == FALSE)
		_Map.setInt("bSBInserted", TRUE);
	}// width > 0
			
//   end create stellbrett________________________________________________ end create stellbrett_____


	
// erase
		//eraseInstance();



#End
#BeginThumbnail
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
I[2>4>N_LB?\`):[#_KVN/_0#6N&_WNCZO_TF0UNC[<K[`U"@`H`__]D`


#End
