#Version 8
#BeginDescription
/// Version 2.96    03.02.2009   th@hsb-systems.de
///    - TSL baiserte Sperrflächen von anderen gelisteten TSL's werden berücksichtigt














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 96
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt auf dem äußeren Rahmenwerk, sowie auf den Fensterhölzern Nagelreihen auf der Plattenzone n-1.
/// Auf der gewählten Zone n werden vertikale Nagelreihen im eingestllten raster erzeugt.
/// Die Nagelreihen auf dem äußeren Rahmenwerk können frei editiert werden, die Nagelreihen Platte/Platte
/// können über die hsbEigenschaften des TSL's editiert werden.
/// </summary>

/// <insert Lang=de>
/// Wählen Sie ein oder mehrere Elemente.
/// </insert>

/// <remark>
/// Huber & Sohn design copyright applies
/// </remark>

/// <version  value=”2.96” date=”03february09”></version>

/// History
/// Version 2.96    03.02.2009   th@hsb-systems.de
///    - TSL baiserte Sperrflächen von anderen gelisteten TSL's werden berücksichtigt
/// Version 2.95    25.01.2006   th@hsb-systems.de
///    - bugFix horizontale und Fenster-Nagelreihen
/// Version 2.94    14.09.2005   th@hsb-systems.de
///    - Nagelreihen unterhalb der Elementbasislinie werden nicht erzeugt.
/// Version 2.93    28.02.2005   th@hsb-systems.de
///    - Berechnung der vertikalen Nagelreihen geändert, der vertikale
///      Abstand gibt das Maximalmaß vor, das tatsächliche Maß kann
///      kleiner oder gleich diesem Wert sein
///    - Geschwindigkeitsverbesserung bei der Berechnung
/// Version 2.92    25.11.2004   th@hsb-systems.de
///    - Korrektur bei horizontalen Nagelreihen
/// Version 2.91    22.11.2004   th@hsb-systems.de
///    - Auskommentierung Eigenschaftsbeschreibung
/// Version 2.9    22.11.2004   th@hsb-systems.de
///    - Vorhabewerte geändert
///    - Nagelreihen auf Plattenkanten unterbunden
///    - keine Nagelung um Öffnungen Fermacell
///    - Nagelung um Öffnung OSB
/// Version 2.8    19.08.2004   th@hsb-systems.de
///    - Fräsungen und Sperrflächen werden nicht mehr über dieses TSL ausgeführt, 
///      sondern nun durch das TSL 'HuS Fenstersäge' eingesetzt
/// Version 2.7    19.08.2004   th@hsb-systems.de
///    - Seite der Fräsung am Fenster ist unabhängig von Zeichenrichtung der Öffnung
/// Version 2.6    12.08.2004   th@hsb-systems.de
///    Scheibenfräser Ausrichtung gewechselt
/// Version 2.5    10.08.2004   th@hsb-systems.de
/// Version 2.4    10.08.2004   th@hsb-systems.de
///    - Nagelabstand als Eigenschaft
///    - Zonenzuordnung der Nagelreihen geändert
///    - Sperrflächen
/// Version 2.3    06.08.2004   th@hsb-systems.de
///    Auswahl mehrer Elemente möglich
///    Vorgabezone = 3
///    Fensterfräsung mit Index 110, Tiefe 3mm, Zone 6
/// Version 2.2    05.08.2004   th@hsb-systems.de
///    vertikale Rasternagelung in Zone 1 ergänzt
/// Version 2.1    04.08.2004   th@hsb-systems.de
///    virtuelle Platte neu definiert
/// Version 2.0    06.07.2004   th@hsb-systems.de
///    neue Definition
/// Version 1.0    21.06.2004   th@hsb-systems.de







// basics and props
	Unit(1,"mm");
	double dEps = U(0.01);
	setExecutionLoops(2);
	int nColorIndex = 4; // cyan
	String sArHsbId[] = {"4", "3", "18", "5", "24", "32", "94", "71"};
	int nArZone[]={-5,-4,-3,-2,2,3,4,5};
	PropInt nZone(0,nArZone,T("Sheeting zone to nail"),5); // default is zone 2
	//nZone.setDescription(T("describes the outer zone of two zones where to nail Line on"));
	
	PropDouble dNailDist1(0,U(65),T("Distance between nails") + " 1"); // default to 100 mm or 4 inch
	PropDouble dNailDist2(1,U(70),T("Distance between nails") + " 2"); // default to 100 mm or 4 inch
	PropDouble dShrinkDistSheet(2, U(20),T("distance nailing to edge of sheet"));
	
	PropDouble dHorOffsetBot(3,U(120),T("offset") + " " + T("horizontal bottom"));
	PropDouble dHorOffsetTop(4,U(180),T("offset") + " " + T("horizontal top"));
	PropDouble dHorOffset(5,U(700),T("offset") + " " + T("horizontal"));
	//next release:dHorOffsetBot.setFormat(_kLength);
	
	
	//PropDouble dVerOffsetL(3, U(40),T("offset") + " " + T("vertical left"));
	PropDouble dVerOffset(6, U(625),T("max") + " " + T("offset") + " " + T("vertical"));
	//PropDouble dVerOffsetR(3, U(40),T("offset") + " " + T("vertical right"));
	
	
	PropDouble dWinOffsetA(7,U(30),T("window offset") + " " + T("Zone") + " A");
	PropDouble dWinOffsetB(8,U(40),T("window offset") + " " + T("Zone") + " B");
	
	PropInt nToolingIndex (10,2,T("Tooling index") + " 1"); 
	PropInt nToolingIndex2 (11,2,T("Tooling index") + " 2"); 
	PropInt nNumAppendedElements (12,0,T("Appended Elements")); 
	//next release:nNumAppendedElements.setReadOnly(TRUE);
	
	String sTslList[] = {"HUS AUFHÄNGUNG"};
	
	//String arSYN[]={T("No"), T("Yes")};
	//PropString sCreateNN(1,arSYN,"create NoNail Area",1);


// on insert
	if (_bOnInsert) {
		String sMsgTxt;
		sMsgTxt = T("Select Elements") + "," + T("<ESC> to cancel");	
		while (_Element.length()<1) {//
	   		PrEntity ssE(sMsgTxt,Element());
	    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) 
					if (ents[i].bIsKindOf(Element()))
						_Element.append((Element)ents[i]);	
	    		}
	    		else {// no proper selection
	    			break; // out of infinite while
				}
	    	}
	   nNumAppendedElements.set(_Element.length());
	   showDialog();
	   return;
	}
// end on insert

Vector3d vx[0], vy[0], vz[0];
CoordSys cs[0];
Element el[0];
Point3d p0[0];

for (int i = 0; i < _Element.length(); i++){
	el.append(_Element[i]);
	cs.append(_Element[i].coordSys());
}
for (int i = 0; i < el.length(); i++){
	vx.append(el[i].coordSys().vecX());
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());
	p0.append(el[i].coordSys().ptOrg());
}

if (el.length()==0) return;
_Pt0 = p0[0];

/*
if (_bOnInsert || _bOnElementConstructed) {
	double dMaxX, dMaxY;

	Point3d pEnvl[] = _Element[0].plEnvelope().vertexPoints(TRUE);
	Line lnX (_Element[0].coordSys().ptOrg(), vx);
	pEnvl = lnX.orderPoints(pEnvl);
	dMaxX = abs(vx.dotProduct(pEnvl[0] - pEnvl[pEnvl.length()-1]));
	
	pEnvl = _Element[0].plEnvelope().vertexPoints(TRUE);
	Line lnY (_Element[0].coordSys().ptOrg(), vy);
	pEnvl = lnY.orderPoints(pEnvl);
	dMaxY = abs(vy.dotProduct(pEnvl[0] - pEnvl[pEnvl.length()-1]));
	
	Sheet shVirt;


	shVirt.dbCreate(_Element[0].zone(nZone-1).ptOrg(), vx, vy, vz, dMaxX, dMaxY, U(0.1), 1,1,1);
	shVirt.setMaterial(T("virtual sheet"));
	int nZn = nZone -1;
	shVirt.assignToElementGroup(_Element[0], TRUE,nZn, 'Z');
	_Sheet.append(shVirt);
}
*/

if (el.length() <= 0) return;


//loop over all elements
for (int e = 0; e < el.length(); e++) {
	assignToElementGroup(el[e],FALSE,0,'E');
	Opening op[] = el[e].opening();

	// collect no nail areas by plines from other tsl's
	PlaneProfile ppNNTsl(CoordSys(el[e].ptOrg(),el[e].vecX(),el[e].vecY(),el[e].vecZ()));
	
	TslInst tslEl[] = el[e].tslInst();
	for (int t=0; t< tslEl.length(); t++)
	{
		String s = tslEl[t].scriptName();
		Map map= tslEl[t].map();
		s.makeUpper();
		if (sTslList.find(s)>-1 && map.hasPLine("plNoNail"))
		{
			if (ppNNTsl.area() < dEps*dEps)	
				ppNNTsl = PlaneProfile(map.getPLine("plNoNail"));
			else
				ppNNTsl.joinRing(map.getPLine("plNoNail"),_kAdd); 
		}
	}
	
	ppNNTsl.vis(3);




	/*if (sCreateNN == arSYN[1]) {
		for (int n=0; n<op.length(); n++) {
			ElemNoNail elNN2 (nZone, op[n].plShape());
			el[e].addTool(elNN2);
			ElemNoNail elNN1 (nZone-1, op[n].plShape());
			el[e].addTool(elNN1);
		}
	}*/

	Beam bm[0];
	bm = el[e].beam();

	if (bm.length() <= 0) return;

	Sheet sh2[] = el[e].sheet(nZone);
	Sheet sh1[] = el[e].sheet(nZone-1);

	Display  dp(-1);
	PLine plHor(vz[e]);

	int nFlip = 1;
	if (nZone < 0) nFlip = -1;



	// horizontal nailinglines
		//get highest point on zone 0
		Point3d pnts[0];
		for (int i = 0; i < bm.length(); i++)
			pnts.append(bm[i].envelopeBody().allVertices());
		Line lnY(p0[e],vy[e]);
		pnts = lnY.orderPoints(pnts);
		double dMaxZ = abs(vy[e].dotProduct(pnts[pnts.length()-1]-p0[e]));

		int nNumNailLines;// (3,4,"Amount of nailinglines"); 
		nNumNailLines = (dMaxZ - dHorOffsetBot - dHorOffsetTop) / dHorOffset + 2;
		//if ( nNumNailLines > 1) dHorOffset.set((dMaxZ - dHorOffsetBot - dHorOffsetTop) /(nNumNailLines-1)) ;

	// analyze element for nailing
		double dOffset[0];
		dOffset.append(0);
		dOffset.append(dHorOffsetBot);//dD1
		for (int i = 2; i < nNumNailLines; i++) dOffset.append(dHorOffset);//dD2
		dOffset.append(dHorOffsetTop);


	//loop over naillines_______________________________________________________________________________________________________
		for (int i = 1; i <= nNumNailLines; i++) {
			Sheet shNail[0];
			Sheet shNailOn[0];
			Point3d pOnLine[0];
			dOffset[0] = dOffset[0] + dOffset[i];
		//redim for last nailingline
			if (i == nNumNailLines)	dOffset[0] = dMaxZ - dHorOffsetTop;
			//if(_bOnDebug) reportNotice("\n i:" + i + ": " + dOffset[0]);
			Line lnOnLine(el[e].zone(nZone+1).ptOrg() + dOffset[0] * vy[e], vx[e]);
 			Body bdOnLine(el[e].zone(nZone+1).ptOrg() + dOffset[0] * vy[e], vx[e], nFlip * vz[e], vy[e], U(30000), U(1000), U(60), 0,0,0);
			//bdOnLine.vis(i);

			shNailOn = bdOnLine.filterGenBeamsIntersect(sh1);		
			shNail = bdOnLine.filterGenBeamsIntersect(sh2);


		// generate planeprofile for sheeting zone to be nailed on
			PlaneProfile ppNailOn(cs[e]);
			for (int s = 0; s < shNailOn.length(); s++) {
				Body bdSh = shNailOn[s].realBody();
				Plane pnZn (el[e].zone(nZone).ptOrg(), vz[e]);
				PlaneProfile pp0(cs[e]);
				pp0 = bdSh.extractContactFaceInPlane(pnZn, U(1));
				pp0.shrink(-U(1));
				ppNailOn.unionWith(pp0);
			}
			ppNailOn.shrink(U(1));

		// subtract other tsl no nails	
			ppNailOn.subtractProfile(ppNNTsl);
			
		// generate planeprofile for sheeting zone to be nailed
			PlaneProfile ppNail[0];
			Point3d pN[0];
			for (int s = 0; s < shNail.length(); s++) {
				PlaneProfile pp(cs[e]);
				pp = shNail[s].profShape();
				ppNail.append(pp);
				pp.vis(1);
			}

		// generate planeprofile for nailing
			Point3d pNail = el[e].zone(nZone+1).ptOrg() + dOffset[0] * vy[e];
			pNail.vis(1);
			PLine plNailing(vz[e] * nFlip);
			plNailing.addVertex(pNail - vx[e] * U(20000) + vy[e] * U(1));
			plNailing.addVertex(pNail - vx[e] * U(20000) - vy[e] * U(1));
			plNailing.addVertex(pNail + vx[e] * U(20000) - vy[e] * U(1));
			plNailing.addVertex(pNail + vx[e] * U(20000) + vy[e] * U(1));
			plNailing.close();
			PlaneProfile ppNailing(cs[e]);
			ppNailing.joinRing(plNailing,FALSE);
			
		// subtract other tsl no nails	
			ppNailing.subtractProfile(ppNNTsl);	
			
			ppNailing.vis(1);
			//ppNailing.ptM
	
		//find intersection area of the zones
			LineSeg arSegSh[0];
			for (int p = 0; p < ppNail.length(); p++) {
				ppNail[p].intersectWith(ppNailOn);
				ppNail[p].intersectWith(ppNailing);
				PLine plNailArea[0];
				plNailArea = ppNail[p].allRings();
				for (int q = 0; q < plNailArea.length(); q++) {
					PlaneProfile ppNailArea(plNailArea[q]);
					LineSeg ls = ppNailArea.extentInDir(vy[e]);
					Point3d pLs0, pLs1;
					double dLs = abs(vx[e].dotProduct(ls.ptStart()-ls.ptEnd()));
					pLs0 = ls.ptMid() - vx[e] * (0.5 * dLs - dShrinkDistSheet);
					pLs1 = ls.ptMid() + vx[e] * (0.5 * dLs - dShrinkDistSheet);
//pLs0.vis(0);
//pLs1.vis(1);
					ElemNail elemNail(nZone-1, pLs0, pLs1,  dNailDist1, nToolingIndex);
					el[e].addTool(elemNail);
				}// next q
			}// next p
		}// next i   ____________________________________________________________________________________________________________


	// do nailing around opening
		for (int i = 0; i < op.length(); i++) {
			Point3d pOp[0];
			PlaneProfile ppOp(cs[e]);
			ppOp.joinRing(op[i].plShape(),FALSE);
			ppOp.vis(5);
			//int nMillSide =_kRight; 
			//if (op[i].coordSys().vecX().isCodirectionalTo(vx[e])) nMillSide = _kLeft;
			op[i].coordSys().vecX().vis(op[i].coordSys().ptOrg(),4);
			PLine plOp[0];

		//zone 1
			ppOp.shrink(-dWinOffsetA);
			
		// subtract other tsl no nails	
			ppOp.subtractProfile(ppNNTsl);		
			
			
			plOp= ppOp.allRings();

			PLine plBiggestRing;
			double dMyArea;
			for (int p = 0; p < plOp.length(); p++)
			{
				if (dMyArea < plOp[p].area())
				{
					dMyArea = plOp[p].area();
					plBiggestRing = plOp[p];
				}
				
			}
			// separate pl into segments
			Point3d ptPlOp[] = plBiggestRing.vertexPoints(FALSE);
			LineSeg ls[0]; 
			for (int p = 0; p < ptPlOp.length(); p++){
				int q=p;
				if (p == ptPlOp.length()-1)
					q=0;
				ls.append(LineSeg(ptPlOp[q], ptPlOp[q+1]));
			}	
			for (int p = 0; p < ls.length(); p++){
				ls[p].vis(2);
				ls[p].ptMid().vis(p);
				_Pt0.vis(12);
				//if (ls[p].ptMid().Z() < _Pt0.Z()){
					ElemNail elemNail2(nZone-1, PLine(ls[p].ptStart(), ls[p].ptEnd()),  dNailDist1, nToolingIndex);
					el[e].addTool(elemNail2);
				//}
			}
				
				
			
			//ElemNail elemNail2(nZone-1, plOp[0],  dNailDist1, nToolingIndex);
			//el[e].addTool(elemNail2);
			ppOp.shrink(dWinOffsetA);

		// milling zone 0
			//ElemMill elemMill0(-1,op[i].plShape(),U(3), 110, nMillSide , _kTurnAgainstCourse,_kOverShoot);// 110 = Scheibenfräser
			//el[e].addTool(elemMill0);
		} //next i


	/* split sheets of zone 1
	for (int s = 0; s < sh1.length(); s++) {
		if (sh1[s].solidLength() > U(2500)){
			Sheet shSplit;
			Point3d pSplit;
			pSplit = sh1[s].ptCen() + (0.5 * sh1[s].solidLength() - U(2500)) * vy[e];
			pSplit.vis(3);
			sh1[s].setColor(3);
		}
	}*/

	// do nailing on zone 1 around every sheet and opening of sheet
		for (int s = 0; s < sh1.length(); s++) {
			if (sh1[s].material() != T("virtual sheet")) {
				Body bdSh = sh1[s].realBody();
				Plane pnZn (el[e].zone(nZone-1).ptOrg(), vz[e]);
				PlaneProfile pp0 = bdSh.extractContactFaceInPlane(pnZn, U(1));
			// subtract other tsl no nails	
				pp0.subtractProfile(ppNNTsl);

			// limit shrinkage to min sheet size
				double dMaxShrink = dShrinkDistSheet;
				PLine plSh[0];
				if (sh1[s].solidLength()/2 < dShrinkDistSheet)// sh1[s].solidWidth()/2 < dShrinkDistSheet || 
					//if (sh1[s].solidWidth() < sh1[s].solidLength())
					//	dMaxShrink = sh1[s].solidWidth()/2 + U(0.1);
					//else
						dMaxShrink = sh1[s].solidLength()/2 - U(0.1);

				pp0.shrink(dMaxShrink);
				plSh = pp0.allRings();

				if (plSh.length() > 0){
					// check if it is a small sheet
						if (dMaxShrink != dShrinkDistSheet){
							Point3d pPl0[] = plSh[0].vertexPoints(TRUE);
							// project points of shrinked poly to one line
							for (int p = 0; p < pPl0.length(); p++)
								pPl0[p] = pPl0[p].projectPoint(Plane(sh1[s].ptCen(), vy[e]),0);

							pPl0 = Line(sh1[s].ptCen(),vx[e]).orderPoints(pPl0);
							for (int p = 0; p < pPl0.length(); p++) pPl0[p].vis(p);
							// reduce now to one line segment
							plSh[0] = PLine(pPl0[0], pPl0[pPl0.length()-1]);
					}
					ElemNail elemNail(nZone-1, plSh[0],  dNailDist1, nToolingIndex);
					el[e].addTool(elemNail);
				}
				else
					reportNotice("\n" + el[e].number() + ": " + scriptName()+ " " + T("sheet number") + " " + sh1[s].posnum() + " " + T("of zone 1") +" "+ T("could not be nailed"));
				pp0.shrink(-dMaxShrink );		
			}
			else{
				FreeProfile fp(el[e].plEnvelope(),p0[e] - vy[e] * U(10000));
				sh1[s].addTool(fp);
			}
		}// next s




	// do nailing on zone 2
		for (int s = 0; s < sh2.length(); s++) {
			if (_bOnDebug) sh2[s].setColor(s);
			Body bdSh = sh2[s].realBody();

			Plane pnZn (el[e].zone(nZone).ptOrg(), vz[e]);
			PlaneProfile pp0 = bdSh.extractContactFaceInPlane(pnZn, U(1));
			
			// subtract other tsl no nails	
			pp0.subtractProfile(ppNNTsl);
			
			// limit shrinkage to min sheet size
				double dMaxShrink = dShrinkDistSheet;
				PLine plSh[0];
				if ( sh2[s].solidWidth()/2 < dShrinkDistSheet || sh2[s].solidLength()/2 < dShrinkDistSheet)
					if (sh2[s].solidWidth() < sh2[s].solidLength())
						dMaxShrink = sh2[s].solidWidth()/2-U(0.1);
					else
						dMaxShrink = sh2[s].solidLength()/2-U(0.1);

				pp0.shrink(dMaxShrink);
				plSh = pp0.allRings();

				if (plSh.length() > 0){
					// check if it is a small sheet
						if (dMaxShrink != dShrinkDistSheet){
							Point3d pPl0[] = plSh[0].vertexPoints(TRUE);
							// project points of shrinked poly to one line
							for (int p = 0; p < pPl0.length(); p++)
								pPl0[p] = pPl0[p].projectPoint(Plane(sh2[s].ptCen(), vy[e]),0);

							pPl0 = Line(sh2[s].ptCen(),vx[e]).orderPoints(pPl0);
							// reduce now to one line segment
							plSh[0] = PLine(pPl0[0], pPl0[pPl0.length()-1]);
						}
					ElemNail elemNail(nZone, plSh[0],  dNailDist2, nToolingIndex2);
					el[e].addTool(elemNail);
				}
				else
					reportNotice("\n" + el[e].number() + ": " + scriptName() + " " + T("sheet number ") + sh2[s].posnum() + T("could not be nailed"));
				pp0.shrink(-dMaxShrink );	

			// do vertical module nailing
				
				PLine plVert;
				int nNumSteps;
				Point3d pRef = sh2[s].ptCen() - vx[e] * (0.5 * sh2[s].solidWidth() - dShrinkDistSheet);
				pRef.vis(6);
				double dLengthToNail = (sh2[s].solidWidth() - 2 * dShrinkDistSheet) ;
				nNumSteps = dLengthToNail  / dVerOffset;
				double dModule = dLengthToNail / (nNumSteps+1);
				Body bdShVert = sh2[s].realBody();
				Plane pnVert(el[e].zone(nZone).ptOrg(),vz[e]);
				PlaneProfile ppVert = bdShVert.extractContactFaceInPlane(pnVert, U(1));
				// subtract other tsl no nails	
				ppVert.subtractProfile(ppNNTsl);
				PLine plShVert[0];
				plShVert = ppVert.allRings();

				for (int m = 0; m < nNumSteps; m++) {
					pRef = pRef + vx[e] * dModule;
					pRef.vis(m);
					Line lnVert(pRef, vy[e]);	
				// collect all intersections
					Point3d pInt[0];
					for (int n = 0; n < plShVert.length(); n++)
						pInt.append(plShVert[n].intersectPoints(lnVert));
					pInt = lnVert.orderPoints(pInt);
					if (pInt.length() > 0) {
						for (int n = 0; n < pInt.length()-1; n++) {
							Point3d pLs0, pLs1;
							pLs0 = pInt[n] + dShrinkDistSheet * vy[e];
							pLs1 = pInt[n+1] - dShrinkDistSheet * vy[e];
						// nail if naillength is ok
							if (vy[e].dotProduct(pLs1 - pLs0)> 0){
								ElemNail elemNailVert(nZone, pLs0, pLs1, dNailDist2, nToolingIndex2);
								el[e].addTool(elemNailVert);
							}
							n++;
						}// next n
					}	
				}// next m
			}// next s


} //next e
















#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`H$"N0,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`+=(`H`*`"@`H`A>?9*%P,=S2N)RU)1R,TQBT`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UW5!EV`^M4HM[
M`5GNF?(A7_@1JW&,%>;!)O8C\O<=TC%C6;Q#6D%8T5-=1X``P!BN=MMW98M(
M84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6
MZZ#G"@`H`*`&2OL0GOVH;$W9%!CDDFH,BW;2;DVD_,*I,UB[D],84`%`!0`4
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
@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`











#End
