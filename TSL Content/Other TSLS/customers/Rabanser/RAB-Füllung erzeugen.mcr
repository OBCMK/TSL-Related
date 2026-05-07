#Version 7
#BeginDescription
Version 1.1   25.07.2006   th@hsbCAD.de
   - bugFix
Version 1.0   03.07.2006   th@hsbCAD.de
   - erzeugt eine Füllung zwischen gewählten Balken
   - die Z-Achse des aktuellen BKS beschreibt die Normale der
     Füllung
   - die Referenzachse der erzeugten Platte(n) ist die Achse des zuerst
     gewählten Balkens

   - Füllungen werden nur erzeugt, wenn alle Balken mindestens
     einen Bereich umschließen
   - es können mehrere Füllungen zur gleiche Zeit erzeugt werden
   - verwendet "RAB-Nutfräser" als verbindende Bearbeitung
   -  "RAB-Nutfräser" muss in der Zeichnung vorhanden sein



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
//basics and props
	U(1,"mm");
	PropDouble dDepth(0, U(29), T("Depth Daddo"));
	PropDouble dWidth(2, U(20), T("Width Daddo"));
	PropDouble dThicknessGlass(1, U(36), T("Thickness") + " " + T("Sheet"));	
	PropDouble dGapGlass(3, U(5), T("Gap Depth") + " " + T("Sheet"));	
	PropDouble dGapGlassThick(4, U(5), T("Gap Thickness") + " " + T("Sheet"));	
	PropDouble dOffset(5, 0, T("Offset") + " " + T("Beam Axis"));				
	String sArNY[] = {T("No"), T("Yes")};

	PropString sCreateTool(1,sArNY, T("Create Daddo"),1);
	PropString sOverShoot(2,sArNY,T("Overshoot"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
		
//on insert
	if (_bOnInsert){
		showDialog();	
		//_Pt0 = getPoint();
		_Pt0 = _PtU;
		Beam bm[0];
		
		PrEntity ssE(T("Select a set of beams"), Beam());		
  		if (ssE.go())
		{
	 		Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++) 
				_Beam.append((Beam)ents[i]);
		}
		return;
	}
	
// createtool
	int nCreateTool = sArNY.find(sCreateTool,0);
		
		
//standards
	Vector3d vx, vy, vz;
	vx = _XU;
	vy = _YU;
	vz = _ZU;
		
		
	Beam bm[0];
	bm = _Beam;
	if (bm.length()<3)
	{
		eraseInstance();
		return;
			
	}
		
	Plane pn(bm[0].ptCen(), vz);	
	
// get PP
	PlaneProfile pp, ppContour,ppAllBm[0];
	for (int i = 0 ; i < bm.length(); i++){
		PlaneProfile ppBm, ppBmContour;
		ppBm = bm[i].realBody().getSlice(pn);
		ppAllBm.append(ppBm);
		ppBmContour= bm[i].realBody().getSlice(pn);
		if (pp.area() < U(10))
			pp = ppBm;
		else
			pp.unionWith(ppBm);
		if (ppContour.area() < U(10)){
			ppBmContour.shrink(- U(10));
			ppContour= ppBmContour;
		}
		else{
			ppBmContour.shrink(- U(10));
			ppContour.unionWith(ppBmContour);	
		}
	}
	ppContour.shrink(U(10));
	ppContour.vis(3);
	
	
// find outer contour
	PLine plContour, plAllContour[0];
	plAllContour = ppContour.allRings();
			
	for (int i = 0 ; i < plAllContour.length(); i++)
		if (plAllContour[i].area() > plContour.area())
			plContour = plAllContour[i];
	ppContour = PlaneProfile(plContour);
		
			
// subtractbeams
	ppContour.subtractProfile(pp);
	ppContour.vis(1);
			
// draw sheets
	PLine plPP[0];
	plPP = ppContour.allRings();
	int nRingIsOp[0];	
	nRingIsOp = ppContour.ringIsOpening();
	for (int i = 0 ; i < plPP.length(); i++){
		if (nRingIsOp[i] = TRUE && plPP[i].area() > U(1200)){
			PlaneProfile ppSh(plPP[i]);
			ppSh.shrink(dGapGlass-dDepth);
			ppSh.transformBy(vz * dOffset);
			PLine plSh[0];
			plSh=ppSh.allRings();
			
			// get verteces of shape and its center
			Point3d ptSh[0];
			ptSh = plSh[0].vertexPoints(TRUE);
			Point3d ptMid;
			ptMid.setToAverage(ptSh);
			
			// create sheet
			Sheet sh;
			sh.dbCreate(ptMid,vy, vx, vz, U(10), U(10), dThicknessGlass, 0,0,1);		
			sh.joinRing(plSh[0], FALSE);
			sh.setColor(4);
			
			if (bm.length()>0)
				sh.assignToGroups(bm[0]);
			
			/* get bounding box of sheet
			Point3d  ptAllX[0], ptAllY[0];
			ptAllX = plSh[0].vertexPoints(TRUE);
			ptAllY = plSh[0].vertexPoints(TRUE);
			ptAllX = Line(ptMid , vx).orderPoints(ptAllX);						
			ptAllY = Line(ptMid , vy).orderPoints(ptAllY);	
			double dXBound, dYBound;
			dXBound = abs(vx.dotProduct(ptAllX[0] - ptAllX[ptAllX.length()-1]));
			dYBound = abs(vy.dotProduct(ptAllY[0] - ptAllY[ptAllY.length()-1]));
			*/	
							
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
			
			lstPropString.append(sDimStyle);
			lstPropString.append(sOverShoot);
			lstPropInt.append(nColor);

			lstPropDouble.append(dGapGlass);
			lstPropDouble.append(dGapGlassThick);
			
			if (nCreateTool){
				// get verteces of sheet and check if in pp of beam
				Point3d pt[] = sh.plEnvelope().vertexPoints(FALSE);
				for (int b = 0; b < ppAllBm.length();b++){
					lstBeams.setLength(0);
					lstEnts.setLength(0);					
					lstPoints.setLength(0);
					for (int p = 0; p < pt.length()-1; p++){
						if(ppAllBm[b].pointInProfile((pt[p]+pt[p+1])/2) == _kPointInProfile){
							//if (lstBeams.find(bm[b]) < 0){
								lstBeams.append(bm[b]);
								lstEnts.append(sh);
								lstPoints.append(ptMid);
								tsl.dbCreate("RAB-Nutfräser", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString );
						//	}	
						}	
					}//next p
				}// next	 b
			}// end create tool
		}// endif ringIsOP
			
	}
	eraseInstance();	



#End
#BeginThumbnail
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
D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/__9
`



#End
