#Version 7
#BeginDescription
Version 1.0    19.01.2005    th@hsb-systems.de
   erzeugt eine Ausklinkung am Unterzug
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
U(1,"mm");

	PropDouble dGap_5(0, 0, T("Gap") + " " + T("Zone") + " -5");
	PropDouble dGap_4(1, 0, T("Gap") + " " + T("Zone") + " -4");
	PropDouble dGap_3(2, 0, T("Gap") + " " + T("Zone") + " -3");
	PropDouble dGap_2(3, 0, T("Gap") + " " + T("Zone") + " -2");
	PropDouble dGap_1(4, 0, T("Gap") + " " + T("Zone") + " -1");
	PropDouble dGap0(5, 0, T("Gap") + " " + T("Zone") + " 0");
	PropDouble dGap1(6, 0, T("Gap") + " " + T("Zone") + " 1");
	PropDouble dGap2(7, 0, T("Gap") + " " + T("Zone") + " 2");
	PropDouble dGap3(8, 0, T("Gap") + " " + T("Zone") + " 3");
	PropDouble dGap4(9, 0, T("Gap") + " " + T("Zone") + " 4");
	PropDouble dGap5(10, 0, T("Gap") + " " + T("Zone") + " 5");

	PropDouble dGapBm(11,U(20), T("Auflagerverstärkung"));


	double dAllGaps[] = {dGap_5,dGap_4,dGap_3,dGap_2,dGap_1,dGap0,dGap1,dGap2,dGap3,dGap4,dGap5};
	PropInt nColor (1,3,T("Color"));
	
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"),3);


	PropInt nToolingIndex(21, 1, T("Tooling index"));
	PropInt nTurningDirection(22, _kTurnAgainstCourse, T("Turning direction"));
	PropInt nOverShoot(23, _kOverShoot, T("Overshoot"));


// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Beam.append(getBeam(T("Select plate")));
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(3);


// declare standards for element
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	// show some of the declared vecs and points
	pt0.vis(117);
	vx.vis(pt0,1);
	vy.vis(pt0,3);
	vz.vis(pt0,150);

// declare some standards of plate
  	Beam bmPlate = _Beam[0];
	Vector3d vxBm, vyBm, vzBm;
	vxBm = bmPlate.vecX();
	vyBm = bmPlate.vecY();
	vzBm = bmPlate.vecZ();
	Point3d ptCenBm = bmPlate.ptCen();
	double dHBm = bmPlate.dH();
	double dWBm = bmPlate.dW();

// assigning
	assignToElementGroup(el,TRUE, 0, 'E');


// invalid plate
	if (vxBm.isParallelTo(vx) || vxBm.isParallelTo(vy)){
		eraseInstance();
		return;
	}

// allign x vector of plate with vz
	if (vz.dotProduct((pt0 - vxBm * U(1000)) - pt0) < 0)
			//pt0 - vxBm * U(1000)  							:	das ist ein neuer punkt
			//pt0 - vxBm * U(1000)) - pt0						:	das ist ein vektor
			//vz.dotProduct((pt0 - vxBm * U(1000)) - pt0)	:  das ergibt eine double, die kleiner 0 ist, wenn vxBm
			//														   nicht in die gleiche richtung zeigt wie vz
		vxBm = -vxBm;											//	:	wenn TRUE, dann drehe die richtung des vektors um
	vxBm.vis(_Pt0,1);

// get some interesting points
	Line lnPlate(ptCenBm, vxBm);
	Plane pn0(pt0,vz);
	// relocate _Pt0 to intersection of plate with element
	_Pt0= lnPlate.intersect(pn0,0);

	//Point3d ptA = ptCenBm - vxBm * 0.5 * bmPlate.dL();
	//ptA.vis(2);
	
	//Point3d ptOL[] = el.plOutlineWall().intersectPoints(ptCenBm,vxBm);
	//nun in kleinen schritten:
	PLine plOL;
	plOL = el.plOutlineWall();// die grundrisslinie des elementes
	Line lnOL(ptCenBm,vxBm);// eine linie entlang der achse der pfette
	Point3d ptOL[0];
	ptOL = plOL.intersectPoints(lnOL);// die schnittpunkte von plOL mit dieser linie

	ptOL = lnPlate.orderPoints(ptOL);// sortiere diese punkte in richtung von der linie

// grip
	if (_PtG.length() <= 0)// prüfen ob die anzahl der griffe <= 0 ist
		_PtG.append(_Pt0 + vx * (0.5 * bmPlate.dD(vx) + U(20)));// wenn ja, dann ergänze einen griff zum globalen griff-array _PtG


// collect corner points of section
	Plane pnPlateX(ptCenBm, bmPlate.vecD(vx));
	Line ln0(_Pt0, vx);
	Point3d ptCorner[0];
	ptCorner.append(ln0.intersect(pnPlateX,-0.5 * dWBm) - vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,0.5 * dWBm) - vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,0.5 * dWBm) + vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,-0.5 * dWBm) + vzBm * 0.5 * dHBm);

	for (int i = 0; i < ptCorner.length(); i++) ptCorner[i].vis(i);


// define pline cross
	PLine plCross(vz), plBox;
	for (int i = 0; i < ptCorner.length(); i++)
		plBox.addVertex(ptCorner[i]);

	plCross = plBox;

	plCross.addVertex(ptCorner[1]);
	plCross.addVertex(ptCorner[2]);
	plCross.addVertex(ptCorner[0]);
	plCross.addVertex(ptCorner[3]);
	plCross.addVertex(ptCorner[1]);

	plBox.close();

// Display
	Display dp(nColor);
	dp.elemZone(el,0,'I');
	dp.dimStyle(sDimStyle);

// Display crossSection in element
	dp.draw(plCross);
	dp.draw("UZ" + dHBm + "/" + (dWBm + dGap0), _PtG[0], vyBm, vzBm, 1,0, _kDeviceX);





// collect zones  with intersection to the plate and points bottom/top
	int nZn[0];
	/*
	Verschneidung mit genBeam		Punkte an Pfette
	A---B								3---2
	----								-----
	C---D								0---1
	*/
	Point3d ptA[0]; //collection of points intersecting on left side with top beam 
	Point3d ptB[0]; //punkte sammlung rechts an höchstem bauteil
	Point3d ptC[0]; //collection of points intersecting on left side with bot beam 
	Point3d ptD[0]; //punkte sammlung rechts an niedrigstem bauteil

	double dGap[0];
	int nCase[0];

	Body bdPlate = bmPlate.envelopeBody();
	for (int i = -5; i < 6; i++){
		ElemZone elZo = el.zone(i);
		if (elZo.dH() > 0) {
			//Body bdZn(el.plEnvelope(elZo.ptOrg()), elZo.vecZ() * elZo.dH(), 1);
			// in kleinen schritten:
			PLine plZo = el.plEnvelope(elZo.ptOrg());
			Body bdZn(plZo, elZo.vecZ() * elZo.dH(),1);
			bdZn.intersectWith(bdPlate);
			if (bdZn.volume() > U(1000)){
				nZn.append(i);
				dGap.append(dAllGaps[i+5]);

				nCase.append(0);// annahme: ausschnitte in allen zonen ungültig
				// find beams at bottom and top (left and right)// finde stäbe unten und oben / rechts und links
				GenBeam gBmAll[0];
				gBmAll = el.genBeam(i);//sammle alle stäbe und platten des elements

				// loop over left and right
				int nFlip = 1;
				for (int k = 0;k < 2; k++){
					Point3d ptRef;				
					ptRef = ptCorner[k] - vx * nFlip * dAllGaps[i+5];
					//find points A-D
					Body bdVer(ptRef, vy, vx,vz, U(20000),U(0.1),U(1000),0,0,0);
					//bdVer.vis(2);
				
					Point3d ptExtremes[0];
					for (int j = 0; j< gBmAll.length(); j++){
						Body bdVer2 = bdVer;
						if (bdVer2.intersectWith(gBmAll[j].envelopeBody()))
							ptExtremes.append(bdVer2.extremeVertices(vy));
					}//next j

					ptExtremes = Line(ptRef, vy).orderPoints(ptExtremes);
					
					if (k==0){
						ptC.append(ptExtremes[0]);
						ptA.append(ptExtremes[ptExtremes.length()-1]);
					}
					else{
						ptD.append(ptExtremes[0]);
						ptB.append(ptExtremes[ptExtremes.length()-1]);
					}	
					nFlip = -1;					
				}
			}
		}// end if zone.dH
	}// next i


// fallerkennung wo pfette liegt
	for (int i = 0; i < nZn.length(); i++){
		double dDist0C = vy.dotProduct(ptC[i] - ptCorner[0]);
		double dDist1D = vy.dotProduct(ptD[i] - ptCorner[1]);
		double dDist2B = vy.dotProduct(ptB[i] - ptCorner[2]);
		double dDist3A = vy.dotProduct(ptA[i] - ptCorner[3]);
		
		if (dDist0C < 0 && dDist1D < 0 && dDist2B > 0 && dDist3A > 0)
			nCase[i] = 1;
		else if (dDist0C < 0 || dDist1D < 0 && dDist2B < 0 || dDist3A < 0)
			nCase[i] = 2;
		else if (dDist0C >= 0 && dDist1D >= 0 && dDist2B > 0 && dDist3A > 0)
			nCase[i] = 3;

	}// next i



// create beams on insert
	
	// finde schwelle und rähm als streckobjekt
		Beam  bmAll[0];
		Beam bmTopL, bmTopR;
		bmAll = el.beam();

		// loop over left and right
		int nFlip = 1;
		for (int k = 0;k < 2; k++){
			Beam bmX[0];
			Beam bm;
			Point3d ptRef;
			ptRef = ptCorner[k] - vx * nFlip;
			Body bdVer(ptRef, vy, vx,vz, U(20000),U(0.1),U(1000),0,0,0);
			for (int j = 0; j< bmAll.length(); j++){
				if (bdVer.hasIntersection(bmAll[j].envelopeBody()))
					bmX.append(bmAll[j]);
			}//next j
		
			// suche schräge stäbe
			for (int j = 0; j< bmX.length(); j++)
				if (!bmX[j].vecX().isParallelTo(vy) &&
					 !bmX[j].vecX().isParallelTo(vx) ){
					if(k==0) bmTopL = bmX[j];
					else if(k==1) bmTopR = bmX[j];
				}
			bmX = vy.filterBeamsPerpendicularSort(bmX);


			Point3d ptBm = _Pt0 - vy * (dGapBm + 0.5 * bmPlate.dD(vy));
			if (_bOnInsert){
				bm.dbCreate(ptBm, -vy, vz, vx, U(100), el.zone(0).dH(), U(50),1,-1,-nFlip);
				bm.setName("KVH" + U(50)+  "/"+ el.zone(0).dH()+"/FI");
				bm.setColor(1);
				bm.setLabel(_ThisInst.handle() + "_" + k);
				bm.assignToElementGroup(el,TRUE,0,'Z');
				if (bmX.length()>0) 
					bm.stretchDynamicTo(bmX[0]);
				_Beam.append(bm);
			}
			nFlip = -1;
		} //next k end of left/right
		
		if (bmTopL.bIsValid() && bmTopR.bIsValid()){
			if (bmTopL == bmTopR)
				reportNotice("\n" + T("You must split the top beam"));
			else{
				Cut ctL(ptCorner[0] - vx * dGap0, vx);
				Cut ctR(ptCorner[1] + vx * dGap0, -vx);
				bmTopL.addTool(ctL,0);
				bmTopR.addTool(ctR,0);
			}
		}




					


// angle between element and plate
	double dBeta = vxBm.angleTo(-vz);

// create tools
	for (int i = 0; i < nZn.length(); i++){
		PLine pl00 = plBox;
		
		if (nZn[i] != 0){// die nächsten schritte nur für platten
			// visual tool for sheets
				BeamCut bc0(ptCenBm, vxBm, vyBm, vzBm, bmPlate.dL(),bmPlate.dD(vyBm) + dGap[i], bmPlate.dD(vzBm) + dGap[i],0,0,0);
				bc0.excludeMachineForCNC(_kAnyMachine);
				Sheet shZn[0];
				shZn = el.sheet(nZn[i]);
				for (int j=0; j<shZn.length(); j++)
					shZn[j].addTool(bc0);
	
			ElemZone elZo = el.zone(nZn[i]);
			// calculate distance from outside of zone to pt0
			double dDist1 = vz.dotProduct((elZo.ptOrg() + elZo.vecZ() * elZo.dH()) - _Pt0);
			pl00.transformBy(-vxBm * dDist1/cos(dBeta));
			PlaneProfile pp(pl00);
			pp.shrink(-dGap[i]);
			PLine pl0[0];
			pl0 = pp.allRings();
			if (pl0.length() > 0){
				ElemNoNail elemNN(nZn[i], pl0[0]);
				el.addTool(elemNN);

				ElemSaw elemSaw(nZn[i], pl0[0], el.zone(nZn[i]).dH(), nToolingIndex, _kLeft, nTurningDirection, nOverShoot);
				el.addTool(elemSaw);
			}
		}
	}

for (int i = 0; i < ptA.length(); i++){
	ptA[i].vis(i);
	ptB[i].vis(i);
	ptC[i].vis(i);
	ptD[i].vis(i);
}


String sTest = _ThisInst.handle();


#End
#BeginThumbnail

#End
