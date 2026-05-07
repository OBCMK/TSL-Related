#Version 7
#BeginDescription
Version 1.0 beta   10.1..2005   th@hsbCAD.de
   - erzeugt Elemente in Abhängigkeit gewählter Bauteile
   - der Bereich unterhalb des gewählten Einfügepunktes wird von der
     Form abgezogen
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
	String sArType[] = {T("Hebe/Schiebe"), T("Haustürschiene"), T("Fenster")}	;
	PropString sType(3, sArType, T("Type"));	
	
	


	String sArProfiles[] = {"Profil1", "Profil2"};
	PropString sProfiles(2, sArProfiles, T("Profile"));	
				
	String sArNY[] = {T("No"), T("Yes")};
	PropString sCreateTool(0,sArNY, T("Create Rabbet"),1);
	int nCreateTool = sArNY.find(sCreateTool,0);
	double dGap = U(3);

	PropInt nColor (0,171,T("Color"));
	PropString sPath (1, "", T("Path"));				
//on insert
	if (_bOnInsert){
		showDialog();	
		_Pt0 = getPoint(T("Select Reference Point"));
		Beam bm[0];
		
		PrEntity ssE(T("Select a set of beams"), Beam());		
  		if (ssE.go()){
	 		Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++) 
				_Beam.append((Beam)ents[i]);
		}
		
	}// end on insert

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(5);
	
// declare standards
	Beam bm[0];
	bm = _Beam;

	//standards
	Vector3d vx, vy, vz;
	vx = _XU;
	vy = _YU;
	vz = _ZU;	
	vx.vis(_Pt0, 1);

// collect profiles from map
	Map mapExtr;
	PLine plExtr;
	mapExtr.readFromXmlFile(sPath);
	if (mapExtr.hasPLine(sProfiles))
		plExtr = mapExtr.getPLine(sProfiles);



// relocate _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - _PtU);
	
			
// ref plane
	Plane pn(_Pt0, vz);
	Display dp(1);
	dp.textHeight(U(20));
			
// get PP
	PlaneProfile pp, ppContour,ppAllBm[0];
			
	for (int i = 0 ; i < bm.length(); i++){
		PlaneProfile ppBm, ppBmContour;
		Body bdBm(bm[i].ptCen(), bm[i].vecX(),bm[i].vecY(),bm[i].vecZ(), bm[i].dL() * 1.1, bm[i].dW(), bm[i].dH(), 0,0,0);
		ppBm = bdBm.extractContactFaceInPlane(pn, U(100));
		if (pp.area() < U(10)){
			pp = ppBm;
		}
		else{
			pp.unionWith(ppBm);
		}
	}
		
// find outer contour
	PLine plContour, plAllContour[0];
	plAllContour = pp.allRings();
		
	for (int i = 0 ; i < plAllContour.length(); i++)
		if (plAllContour[i].area() > plContour.area())
			plContour = plAllContour[i];
		
	ppContour = PlaneProfile(plContour);
	//ppContour.vis(2);

// get ptMid of Contour
	Point3d ptMid;
	ptMid.setToAverage(plContour.vertexPoints(TRUE));
	ptMid.vis(3);
	_Pt0.vis(2);

// get bounding box of contour
	Point3d  ptAllX[0], ptAllY[0];
	ptAllX = plContour.vertexPoints(TRUE);
	ptAllY = plContour.vertexPoints(TRUE);
	ptAllX = Line(ptMid , vx).orderPoints(ptAllX);						
	ptAllY = Line(ptMid , vy).orderPoints(ptAllY);	
	double dXBound, dYBound;
	dXBound = abs(vx.dotProduct(ptAllX[0] - ptAllX[ptAllX.length()-1]));
	dYBound = abs(vy.dotProduct(ptAllY[0] - ptAllY[ptAllY.length()-1]));
						
// subtractcontour below
	PLine plBelow(vz);
	plBelow.addVertex(ptMid - vx * 0.5 * dXBound - vy * dYBound);
	plBelow.addVertex(ptMid - vx * 0.5 * dXBound + vy * dYBound);
	plBelow.addVertex(ptMid + vx * 0.5 * dXBound + vy * dYBound);
	plBelow.addVertex(ptMid + vx * 0.5 * dXBound - vy * dYBound);
	plBelow.close();
	plBelow.transformBy(-vy * (dYBound + vy.dotProduct(ptMid- _Pt0)));
	//plBelow.vis(6);
						
// subtract beams and below area
	ppContour.subtractProfile(pp);
	ppContour.subtractProfile(PlaneProfile (plBelow));	

	ppContour.vis(2);				
	//dp.draw(ppContour,_kDrawFilled);
	//dp.draw(ppContour);
	dp.draw(scriptName(), _Pt0, _XW,_YW, 0,0,_kDeviceX);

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
			dp.draw(PlaneProfile(plPP[i]));//,_kDrawFilled);
			dp.color(2);					
			dp.draw(PlaneProfile(plSh[0]));//,_kDrawFilled);
			// get verteces of shape and its center
			Point3d ptSh[0];
			ptSh = plSh[0].vertexPoints(TRUE);
			Point3d ptMid;
			ptMid.setToAverage(ptSh);


			// loop over verteces
			Point3d pt[0];
			pt = plPP[i].vertexPoints(FALSE);
			Vector3d vxF[0], vyF[0], vzF[0];
			Point3d ptF[0];
			double dLF[0];
			for (int i = 0; i < pt.length()-1;i++){
				Vector3d vxDD, vyDD, vzDD;
				vxDD = pt[i+1] - pt[i];
				vzDD = vz;
				vyDD = vxDD.crossProduct(vzDD);
				double dDDLength =vxDD.length();
				vxDD.normalize();
				vyDD.normalize();
				Point3d ptRef = (pt[i] + pt[i+1])/2;
				vxDD.vis(ptRef ,1);
				vyDD.vis(ptRef ,3);
				vzDD.vis(ptRef ,150);
				
				vxF.append(vxDD);
				vyF.append(vyDD);
				vzF.append(vzDD);
				ptF.append(ptRef);
				dLF.append(dDDLength );
				
			}
			Vector3d vxC[0];
			for (int i = 0; i < vxF.length();i++){	
				int m,n,o;
				m = (i+vxF.length() - 1)% vxF.length();
				Vector3d v1 = -vxF[i]+vxF[m];
				vxC.append(vz.crossProduct(v1));
				vxC[vxC.length()-1].vis(pt[i],i);
				(-vxF[i]).vis(pt[i],5);
				vxF[m].vis(pt[i],6);
			}
			for (int i = 0; i < vxF.length();i++){								
				CoordSys cs;
				cs.setToAlignCoordSys(_PtW, _XW, _YW, _ZW, ptF[i], -vyF[i], -vzF[i], vxF[i]); 
				PLine plExtrLoc = plExtr;
				plExtrLoc.transformBy(cs);
				dp.color(nColor);
				Body bdFrame(plExtrLoc, vxF[i] * dLF[i], 0);
				int m,n,o;
				m = (i+ 1)% vxF.length();	
				//vxC[n].vis(pt[n],i);
				Cut ct0(pt[i],-vxC[i]);	
				Cut ct1(pt[m],vxC[m]);	
				bdFrame.addTool(ct0);	
				bdFrame.addTool(ct1);
				dp.draw(bdFrame);
			}


		}// endif ringIsOP
		
	}
	
#End
#BeginThumbnail

#End
