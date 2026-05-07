#Version 7
#BeginDescription
Version 1.2   10.1..2005   th@hsbCAD.de
   - Integration EL-Falzfräser
   - das TSL 'EL-Falzfräser' muss in der Zeichnung importiert sein
   - neue Option 'Falz erzeugen' erzeugt wahlweise einen Falz
Version 1.1   09.1..2005   th@hsbCAD.de
   - erzeugt Glasscheiben zwischen gewählten Bauteilen, wenn diese eine
     Kontaktfläche mit der Ursprungsebene haben
   - BKS muss am Element ausgerichet sein

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	PropDouble dDepth(0, U(29), T("Depth Rabbet"));
	PropDouble dWidth(2, U(20), T("Width Rabbet"));
	PropDouble dThicknessGlass(1, U(36), T("Thickness") + " " + T("Glass"));	
	PropDouble dGapGlass(3, U(5), T("Gap") + " " + T("Glass"));	
			
	String sArNY[] = {T("No"), T("Yes")};
	PropString sCreateTool(0,sArNY, T("Create Rabbet"),1);
	int nCreateTool = sArNY.find(sCreateTool,0);
	double dGap = U(3);

				
//on insert
	if (_bOnInsert){
		showDialog();	
		//_Pt0 = getPoint();
		_Pt0 = _PtU;
		Beam bm[0];
		
		PrEntity ssE(T("Select a set of beams"), Beam());		
  		if (ssE.go()){
	 		Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++) 
				bm.append((Beam)ents[i]);
		}
		
		//standards
		Vector3d vx, vy, vz;
		vx = _XU;
		vy = _YU;
		vz = _ZU;
		
			Plane pn(_Pt0, vz);
			
		// get PP
			PlaneProfile pp, ppContour,ppAllBm[0];
			
			for (int i = 0 ; i < bm.length(); i++){
				PlaneProfile ppBm, ppBmContour;
				ppBm = bm[i].realBody().extractContactFaceInPlane(pn, U(1));
				ppAllBm.append(ppBm);
				ppBmContour= bm[i].realBody().extractContactFaceInPlane(pn, U(1));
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
			//ppContour.vis(3);
		
		// find outer contour
			PLine plContour, plAllContour[0];
			plAllContour = ppContour.allRings();
			
			for (int i = 0 ; i < plAllContour.length(); i++)
				if (plAllContour[i].area() > plContour.area())
					plContour = plAllContour[i];
		
			ppContour = PlaneProfile(plContour);
		
			
		// subtractbeams
			ppContour.subtractProfile(pp);
			ppContour.vis(2);				
		
		// draw sheets

			PLine plPP[0];
			plPP = ppContour.allRings();
			int nRingIsOp[0];	
			nRingIsOp = ppContour.ringIsOpening();
			for (int i = 0 ; i < plPP.length(); i++){
				if (nRingIsOp[i] = TRUE && plPP[i].area() > U(1200)){
					PlaneProfile ppSh(plPP[i]);
					ppSh.shrink(dGapGlass-dWidth);
					ppSh.transformBy(-vz * (dDepth-dGap));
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
					
					// get bounding box of sheet
					Point3d  ptAllX[0], ptAllY[0];
					ptAllX = plSh[0].vertexPoints(TRUE);
					ptAllY = plSh[0].vertexPoints(TRUE);
					ptAllX = Line(ptMid , vx).orderPoints(ptAllX);						
					ptAllY = Line(ptMid , vy).orderPoints(ptAllY);	
					double dXBound, dYBound;
					dXBound = abs(vx.dotProduct(ptAllX[0] - ptAllX[ptAllX.length()-1]));
					dYBound = abs(vy.dotProduct(ptAllY[0] - ptAllY[ptAllY.length()-1]));
										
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
					
					if (nCreateTool){
						// get verteces of sheet and check if in pp of beam
						Point3d pt[] = sh.plEnvelope().vertexPoints(FALSE);
						for (int b = 0; b < ppAllBm.length();b++){
							for (int p = 0; p < pt.length()-1; p++){
								if(ppAllBm[b].pointInProfile((pt[p]+pt[p+1])/2) == _kPointInProfile){
									//if (lstBeams.find(bm[b]) < 0){
										lstBeams.append(bm[b]);
								//	}	
								}	
							}//next p
							}// next	 b
						lstEnts.append(sh);
						lstPoints.append(ptMid);
						lstPropString.append("HSB25");
						lstPropDouble.append(U(3));
						lstPropDouble.append(dGapGlass);
						tsl.dbCreate("EL-Falzfräser", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
						Map mapTsl;
						mapTsl.setDouble("dXBound", dXBound);
						mapTsl.setDouble("dYBound", dYBound);
						tsl.setMap(mapTsl);
					}// end create tool
				}// endif ringIsOP
			
		}
		eraseInstance();
	}// end on insert


#End
#BeginThumbnail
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
=*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__]D`
`

#End
