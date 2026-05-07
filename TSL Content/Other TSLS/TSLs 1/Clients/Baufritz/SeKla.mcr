#Version 8
#BeginDescription
/// Version 1.7   11.05.2010   th@hsbCAD.de
///    Multiwand-Erkennung: Elementabstände und Öffnung erhalten Sperrflächen nach Zone 0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords Baufritz; elements; CNC
#BeginContents
/// <summary>
/// Creates nonail areaas upon any beam and/or opening and evaluates areas

/// <insert>
/// Select a wall element
/// </insert>

/// <remark>
/// 
/// </remark>

/// History
/// Version 1.7   11.05.2010   th@hsbCAD.de
///    Multiwand-Erkennung: Elementabstände und Öffnung erhalten Sperrflächen nach Zone 0
/// Version 1.6   19.04.2010   th@hsbCAD.de
///    Multiwand-Erkennung: Elementabstände und Öffnung erhalten Sperrflächen
/// Version 1.5   07.10.2008   th@hsb-systems.de
///    Erweiterung der Sperrflächen je Typ möglich
/// Version 1.4   14.06.2004   th@hsb-systems.de
///    Anpassung für Multiwände
/// Version 1.3   11.05.2004   th@hsb-systems.de
///    oberste Nagelreihe wird oben gemessen
/// Version 1.2   10.05.2004   th@hsb-systems.de
///    Werkzeugindex auf 17 voreingestellt
/// Version 1.1   10.05.2004   th@hsb-systems.de
///    neue Optionen verfügbar:
///    - horizontale Nagelreihen werden erzeugt, der Abstand und die Anzahl ist frei wählbar
///    - Kontaktabstand, Vorgabe ist Stärke der Zone 0
/// 
/// Version 1.0   15.04.2004   th@hsb-systems.de
///    erzeugt Sperrflächen über allen Bauteilen und/oder Fenstern und gibt die Flächen aller Öffnungen,
///    Stäbe und Zwischenräume aus
/// 
/// 

	U(1,"mm");
	double dEps=U(.1);
	
	PropDouble dDepth(0,U(50),T("|Depth of contact|"));
	PropDouble dD1(1,U(700),T("|Offset|") + " " + T("|nailingline|") + " 1");
	PropDouble dD2(2,U(625),T("|Offset|") + " " + T("|nailingline|") + " 2");
	PropDouble dD3(3,U(625),T("|Offset|") + " " + T("|nailingline|") + " 3");
	PropDouble dSpacing(4, U(100), T("|Maximum spacing between the nails|"));
	
	
	String arSYN[]={T("|No|"), T("|Yes|")};
	String arSType[] = {T("|Beams|"), T("|Openings|"),T("|Beams|") + " + " + T("|Openings|")};
	PropString sType(0,arSType,T("|Type|"),2);
	PropString sCreateNN(1,arSYN,T("|create NoNail Area|"),1);
	PropDouble dNNOffsetBeam(5,U(0),T("|Offset NoNail Area Beams|"));
	PropDouble dNNOffsetOpening(6,U(0),T("|Offset NoNail Area Openings|"));
			
	PropString sShowAreas(2,arSYN,T("|Show Areas|"),´0);
	String sTxtAllignment[] = {T("|Screen|"), T("|Element|")};
	PropString sDisplayDir(3,sTxtAllignment,T("|Display|"),1);
	
	int arNZn[] = {1,2,3,4,5,-1,-2,-3,-4,-5};
	PropInt nZn(0,arNZn,T("|Zone|"));
	PropInt nColor (1,11,T("|Color|"));
	//PropInt nColorNail (2,11,T("Color") + " " + T("nailingline"));
	PropInt nNumNailLines (3,4,T("|Amount of nailinglines|")); 
	PropInt nToolingIndex (10,17,T("|Tooling index|")); 

// on insert
	if (_bOnInsert){
	//   _Pt0 = getPoint ();
	   _Element.append(getElement(T("|Select element|")));
		Element el = _Element[0];
		dDepth.set(el.zone(0).dH());
		Vector3d vx, vy, vz;
		vx = el.coordSys().vecX();
		vy = el.coordSys().vecY();
		_Pt0 = _Element[0].coordSys().ptOrg() - vx * U(200) - vy * U(200);
		showDialog();
	   return;
	}

// stop
	if (_Element.length() <= 0) return
	
	if (nColor > 255 || nColor < 0) nColor.set(11);

	int nDisplayDir = _kDevice;
	if ( sTxtAllignment[0] == sDisplayDir) {
		nDisplayDir = _kDeviceX;
	}

// standard
	Element el = _Element[0];
	Vector3d vx, vy, vz;
	vx = el.coordSys().vecX(); 
	vy = el.coordSys().vecY(); 
	vz = el.coordSys().vecZ(); 
	Point3d p0 = el.coordSys().ptOrg();
	vx.vis(p0,1); vy.vis(p0,3);vz.vis(p0,150);
	//_Pt0.vis(1);
	p0.vis(4);
	el.zone(nZn).ptOrg().vis(1);

	Beam bm[] = _Element[0].beam();
	Opening op[] = _Element[0].opening();
	PLine plOp[0];
	for (int i = 0 ; i < op.length(); i++)
		plOp.append(op[i].plShape());
	
	double dAreaBrutto = el.plEnvelope().area()/(U(1000)*U(1000));
	double dAreaNetto = dAreaBrutto ;
	double dAreaInsulate = dAreaBrutto ;
	double dAreaBeams;
	
	Plane pnEl (el.zone(nZn).ptOrg(),vz);
	
	PlaneProfile ppAllBm(CoordSys(p0,vx,vy,vz));
	PlaneProfile ppAllOp(CoordSys(p0,vx,vy,vz));
	PLine plNNBeams[0];
	PLine plNNOpenings[0];
	PLine plAll[0];
	
	Point3d pExtremeBeam[0];//extreme vertices of all beams to find max Z
	assignToElementGroup(el,TRUE,0,'E');

// get a potential multio element reference
	ElementMulti elMulti = (ElementMulti) el;
	if (elMulti.bIsValid()) { 
		PLine pl(el.zone(nZn).vecZ());
		pl.createRectangle(elMulti.segmentMinMax(),vx,vy);
		PlaneProfile prof0(pl);
		Beam bmV[0];
		SingleElementRef elRefs[] = elMulti.singleElementRefs();
		for (int i = 0; i < elRefs.length(); i++)
		{
		// subtract the bounding box of the ref from the multi element box
			LineSeg ls = elRefs[i].segmentMinMax();
			CoordSys cs;
			cs.setToAlignCoordSys(ls.ptMid(),vx,vy,vz,ls.ptMid(),vx,vy*2,vz);
			ls.transformBy(cs);
			pl.createRectangle(ls,vx,vy);
			prof0.subtractProfile(PlaneProfile(pl));
			
		//	
			Entity entRef[]=elRefs[i].entitiesFromMultiElementBuild();
			
			for (int e=0; e<entRef.length();e++)
			{
				Opening op;
				op = (Opening)entRef[e];
				if (op.bIsValid())
					plOp.append(op.plShape());
				
				Beam bmThis = (Beam)entRef[e];
				if (bmThis.bIsValid())
					bmV.append(bmThis);	
			}
			
			
		}
		bmV = vx.filterBeamsPerpendicularSort(bmV);
		prof0.vis(20);
		
		PLine plAllRings[] = prof0.allRings();
		int bIsOp[] = prof0.ringIsOpening();
		
	// extend rings to adjacent stud	
		for(int r=0;r<plAllRings.length();r++)
		{
			if (!bIsOp[r])
			{
				LineSeg ls =PlaneProfile(plAllRings[r]).extentInDir(vx);
				Point3d ptMid = ls.ptMid();
				Point3d ptStart = ls.ptStart(), ptEnd = ls.ptEnd();
				ptMid .vis(r);
				// get closest to left
				double dMin;
				Beam bmLeft, bmRight;
				for(int v=0;v<bmV.length();v++)
				{
					double d = vx.dotProduct(bmV[v].ptCen()-ptMid );
					if (d>0 && v>0)
					{
						bmLeft = bmV[v-1];
						Point3d ptLeft = bmLeft.ptCen()+vx*.5*bmLeft.dD(vx);
						ptStart.transformBy(-vx* vx.dotProduct(ptStart-ptLeft));
						
						bmRight= bmV[v];
						Point3d ptRight = bmRight.ptCen()-vx*.5*bmRight.dD(vx);
						ptEnd.transformBy(vx* vx.dotProduct(ptRight-ptEnd));						
						break;	
					}
				}
				ptStart.vis(2);
				ptEnd.vis(3);
				bmLeft.realBody().vis(2);
				bmRight.realBody().vis(3);		
				
			// redefine the pline from segment
				ls = LineSeg(ptStart,ptEnd);
				PLine plRec(vz);
				plRec.createRectangle(ls,vx,vy);
				ElemNoNail elemNN(nZn,plRec);
				el.addTool(elemNN);			
			}
		}	
		
		/*PLine plMax;
		prof0.shrink(-dEps);
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
		if(plMax.area()>0 && sCreateNN == arSYN[1])
		{
			plMax.vis(6);
			ElemNoNail elemNN(nZn,plMax);
			el.addTool(elemNN);
		}*/
	}


	
	//get highest point on zone 0
	Point3d pnts[0];
	for (int i = 0; i < bm.length(); i++)
		pnts.append(bm[i].envelopeBody().allVertices());
	Line lnY(p0,vy);
	pnts = lnY.orderPoints(pnts);
	double dMaxZ = abs(vy.dotProduct(pnts[pnts.length()-1]-p0));

	//Area of Beams
	for (int i = 0 ; i < bm.length(); i++) 
	{
		Body bdBm = bm[i].envelopeBody();
		PlaneProfile prof0 = bdBm.extractContactFaceInPlane(pnEl,dDepth);
		PLine plAllRings[] = prof0.allRings();
		int bIsOp[] = prof0.ringIsOpening();
		PLine plMax;
	// collect the biggest ring for area evaluation
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
		ppAllBm.joinRing(plMax,_kAdd);
		
	// create NN	
		prof0 = PlaneProfile(plMax);
		prof0.shrink(-dNNOffsetBeam);
		plAllRings = prof0.allRings();
		bIsOp = prof0.ringIsOpening();
		plMax = PLine();
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
		if(plMax.area()>0 && sCreateNN == arSYN[1] && (sType == arSType[0] || sType == arSType[2]))
		{
			ElemNoNail elemNN(nZn,plMax);
			el.addTool(elemNN);
		}
	}

	//Area of Openings
	for (int i = 0 ; i < plOp.length(); i++) 
	{
		PlaneProfile ppOp(plOp[i]);
		PLine plAllRings[] = ppOp.allRings();
		int bIsOp[] = ppOp.ringIsOpening();
		PLine plMax;			
		// collect the biggest ring for area evaluation
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
	// collect the biggest ring for area evaluation
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
		ppAllOp.joinRing(plMax,_kAdd);

	// create NN	
		
		ppOp= PlaneProfile(plMax);
		ppOp.shrink(-dNNOffsetOpening);
		plAllRings = ppOp.allRings();
		bIsOp = ppOp.ringIsOpening();
		plMax = PLine();
		for(int j=0;j<bIsOp.length();j++)	
			if (!bIsOp[j] && plAllRings[j].area()>plMax.area())
				plMax = plAllRings[j];
		if(plMax.area()>0 && sCreateNN == arSYN[1] && (sType == arSType[1] || sType == arSType[2]))
		{
			ElemNoNail elemNN(nZn,plMax);
			el.addTool(elemNN);
		}
	}


// analyze element for nailing
	double dOffset[0];
	dOffset.append(0);
	dOffset.append(dD1);
	for (int i = 2; i < nNumNailLines; i++) dOffset.append(dD2);
	dOffset.append(dD3);

	int nFlip = 1;
	if (nZn < 0) nFlip = -1;
	
	for (int i = 1; i <= nNumNailLines; i++) {//loop over naillines

		Point3d pOnLine[0];
		dOffset[0] = dOffset[0] + dOffset[i];
		//redim for last nailingline
		if (i == nNumNailLines)	dOffset[0] = dMaxZ - dD3;
		if(_bOnDebug) reportNotice("\n i:" + i + ": " + dOffset[0]);
		Line lnOnLine(el.zone(nZn).ptOrg() + dOffset[0] * vy, vx);
 		Body bdOnLine(el.zone(nZn).ptOrg() + dOffset[0] * vy, vx, nFlip * vz, vy, U(30000), dDepth, U(0.001), 0,-1,0);
		bdOnLine.vis(i);
		for (int j = 0; j < bm.length(); j++) {	//loop all beams and find intersections with nailline
			if (!bm[j].vecX().isParallelTo(vx)) {
				Body bd0 = bm[j].envelopeBody();
				if (bd0.hasIntersection(bdOnLine)) {
					if (_bOnDebug) bm[j].setColor(j);
					Plane pnOnBm(bm[j].ptCen(), bm[j].vecD(vx));
 					// if intersection found append it to point array
					pOnLine.append(lnOnLine.intersect(pnOnBm, 0));
					//pOnLine.append(lnOnLine.intersect(pnOnBm, bm[j].dD(vx) * 0.5));
					//pOnLine.append(lnOnLine.intersect(pnOnBm, -bm[j].dD(vx) * 0.5));
				}
			}
		}
		if (pOnLine.length() > 0) {
		pOnLine = lnOnLine.orderPoints(pOnLine);
		ElemNail nl1(nZn, pOnLine[0], pOnLine[pOnLine.length()-1], dSpacing, nToolingIndex);
		el.addTool(nl1);
			for (int j = 0; j < pOnLine.length(); j++) {
				pOnLine[j].vis(j);
			}
		}
	}




// collect areas
	//for (int i = 0 ; i < plNNOpenings.length(); i++) {
		dAreaNetto = dAreaNetto - ppAllOp.area()/(U(1000)*U(1000));//dAreaNetto - plNNOpenings[i].area()/(U(1000)*U(1000));
	//}
	//for (int i = 0 ; i < plAll.length(); i++) {
		dAreaInsulate = dAreaInsulate - ppAllOp.area()/(U(1000)*U(1000)) - ppAllBm.area()/(U(1000)*U(1000));//plAll[i].area()/(U(1000)*U(1000));
	//}

if (sShowAreas == arSYN[1]) {
	Display dpPlan(nColor);
	String sValue;
	dpPlan.addViewDirection(vy);
	dpPlan.dimStyle("HSB25");
	//dp.addViewDirection(vz);
	dpPlan.draw(T("|Areas of element|") + " " + el.number(),_Pt0, -vx, vz, 1,0,nDisplayDir );
	sValue.formatUnit(dAreaBrutto,2,2);
	dpPlan.draw(T("|brutto|") + ": " + sValue + "m²",_Pt0 - vx * U(800) - vz * U(100), -vx, vz, -1,0,nDisplayDir );
	sValue.formatUnit(dAreaNetto,2,2);
	dpPlan.draw(T("|netto|") + ": " + sValue + "m²",_Pt0 - vx * U(800) - vz * U(200), -vx, vz, -1,0,nDisplayDir );
	sValue.formatUnit(dAreaInsulate,2,2);
	dpPlan.draw(T("|Insulation|") + ": " + sValue + "m²",_Pt0 - vx * U(800)  - vz * U(300), -vx, vz, -1,0,nDisplayDir );
}
//set some outputs
setCompareKey(el.number() + el.code());
dxaout("ElementAreaNR", el.number());
dxaout("ElementAreaCODE", el.code());
dxaout("ElementAreaNet", dAreaNetto );
dxaout("ElementAreaBrut", dAreaBrutto);
dxaout("ElementAreaIns", dAreaInsulate) ;
dxaout("ElementAreaBeams", dAreaBeams) ;







#End
#BeginThumbnail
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
3"BBB@`HHHH`****`"BBB@#__V:*`
`

#End
