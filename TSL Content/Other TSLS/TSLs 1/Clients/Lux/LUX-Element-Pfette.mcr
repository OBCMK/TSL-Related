#Version 8
#BeginDescription
/// Version 1.16   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Fehlerverhalten beim Löschen der Pfette verbessert










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 16
#KeyWords element, plate
#BeginContents
/// History
/// Version 1.16   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Version 1.15   07.01.2009   AL
///       - ToolIndex von 0 auf 3 geä.   --> Maschinenoptimierung
/// Version 1.14   19.06.2008   th@hsbCAD.de
/// Version 1.13   19.06.2008   th@hsbCAD.de
/// Version 1.12   19.06.2008   th@hsbCAD.de
///    - Teilungsverhalten vollständig überarbeitet
/// Version 1.11   05.10.2007   th@hsbCAD.de
///    - Vorgabewerte beim Einfügen geändert
/// Version 1.10   05.10.2007   th@hsbCAD.de
///    - kreuzende Stützen werden ausgefräst oder geteilt
/// Version 1.9   13.08.2007   th@hsbCAD.de
///    - bugFix, Auswirkung bei Pfettenbemassung
/// Version 1.8   8.05.2007   th@hsbCAD.de
///    - Konturberechnung der Fräslinie in Abhängigkeit
///      der Schnittfläche relativ zum Zonenursprung (Verjüngung Pfettenkopf)
/// Version 1.7   3.05.2007   th@hsbCAD.de
///    - Toleranz zur Erkennung eines Auslegersparrens ergänzt
///    - Maschinenbearbeitung auf Wandinnenseite überarbeitet:
///       * bei vorhandener GKB-Zone wird für Innenzonen immer in Zone -2 bearbeitet
///       * bei fehlender GKB-Zone und Überlagerung mit Zone -1 wird in Zone -1  bearbeitet
/// Version 1.6   13.01.2005   th@hsbCAD.de
///    - bugFix Zonenerkennung
/// Version 1.5   09.01.2006   AL
///    - Für die Zone -2 wird zur Bearbeitungstiefe die Zone -1 addiert.
///    - Feste Vorgaben werden in den Eigenschaften nicht mehr angezeigt.
/// Version 1.4   19.12.2005   AL
///    - Vorgabe für Abstand Zone -2 von 20 auf 10 mm geä.
///    - Sägung wurde in Fräsung geä.
/// Version 1.3   16.12.2005   th@hsbCAD.de
///    - automatische Erkennung des gültigen CNC-Bereichs ist nun abhängig von
///      der jeweiligen Zone und deen Material
/// Version 1.2   14.07.2005   AL
///    - Vorgabe "Tooling index" von 5 auf 1 gesetzt
/// Version 1.1   29.10.2004   th@hsb-systems.de
///    - tslFilter-Bemassung ergänzt
///    - schräge Pfetten werden unterstützt, Das Ausschnittsmaß wird auf Außenseite
///      der Zone projiziert
/// Version 1.0   28.10.2004   th@hsb-systems.de
///   - erzeugt eine Element-Pfetten-Verbindung

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	PropDouble dGap_5(0, 0, T("Gap") + " " + T("Zone") + " -5");
	PropDouble dGap_4(1, 0, T("Gap") + " " + T("Zone") + " -4");
	PropDouble dGap_3(2, 0, T("Gap") + " " + T("Zone") + " -3");
	PropDouble dGap_2(3, U(10), T("Gap") + " " + T("Zone") + " -2");
	PropDouble dGap_1(4, U(10), T("Gap") + " " + T("Zone") + " -1");
	PropDouble dGap0(5, U(5), T("Gap") + " " + T("Zone") + " 0");
	PropDouble dGap1(6, U(5), T("Gap") + " " + T("Zone") + " 1");
	PropDouble dGap2(7, 0, T("Gap") + " " + T("Zone") + " 2");
	PropDouble dGap3(8, 0, T("Gap") + " " + T("Zone") + " 3");
	PropDouble dGap4(9, 0, T("Gap") + " " + T("Zone") + " 4");
	PropDouble dGap5(10, 0, T("Gap") + " " + T("Zone") + " 5");

	double dAllGaps[] = {dGap_5,dGap_4,dGap_3,dGap_2,dGap_1,dGap1,dGap2,dGap3,dGap4,dGap5};//,dGap0
	PropInt nColor (1,3,T("Color"));
	
	int nToolingIndex(20, 3, T("Tooling index"));// für Fingerfräser
	int nTurningDirection(22, _kTurnAgainstCourse, T("Turning direction"));
	int nOverShoot(23, _kOverShoot, T("Overshoot"));


	
// set plaster namme
	String sPlaster = "PUTZ";
	
// bOnInsert
	if(_bOnInsert){
		setPropValuesFromCatalog(T("|_Default|")); 
		_Element.append(getElement());
		_Beam.append(getBeam(T("Select plate")));
		return;
	}	



// restrict color index
	if (nColor > 255 || nColor < 0) nColor.set(3);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid() || _Beam.length()<1)
	{
		eraseInstance();
		return;
	}

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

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
	if (vz.dotProduct((p0 - vxBm * U(1000)) - p0) < 0)
		vxBm = -vxBm;
	vxBm.vis(_Pt0,1);


// get some interesting points
	Line lnPlate(ptCenBm, vxBm);
	Plane pn0(p0,vz);
	_Pt0= lnPlate.intersect(pn0,0);

	Point3d ptA = ptCenBm - vxBm * 0.5 * bmPlate.dL();
	ptA.vis(2);
	Point3d ptOL[] = el.plOutlineWall().intersectPoints(ptCenBm,vxBm);
	ptOL = lnPlate.orderPoints(ptOL);

// grip
	if (_PtG.length() <= 0)
		_PtG.append(_Pt0 + vx * (0.5 * bmPlate.dD(vx) + U(20)));

// check status
	int nStatus;
	String sStatusTxt[] = {"","o.AS","m.AS"};
	if (ptOL.length() > 0){
		double dDistA = vz.dotProduct(ptA - ptOL[0]);
		double dDistB = vz.dotProduct(ptA - ptOL[1]);

		if (dDistA > dEps)// it's with auslegersparren
			nStatus = 2;
		else if (dDistA <= 0 && dDistB > 0)// it's without auslegersparren
			nStatus = 1;	
		else// it's outside of wall
			nStatus = 0;						
	}
	
// collect corner points
	Plane pnPlateX(ptCenBm, bmPlate.vecD(vx));
	Line ln0(_Pt0, vx);
	Point3d ptCorner[0];
	ptCorner.append(ln0.intersect(pnPlateX,-0.5 * dWBm) - vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,0.5 * dWBm) - vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,0.5 * dWBm) + vzBm * 0.5 * dHBm);
	ptCorner.append(ln0.intersect(pnPlateX,-0.5 * dWBm) + vzBm * 0.5 * dHBm);

	//for (int i = 0; i < ptCorner.length(); i++) ptCorner[i].vis(i);
// Display
	Display dp(nColor);
	dp.elemZone(el,0,'I');

// define pline cross
	PLine plPlate(vz);
	plPlate.addVertex(ptCorner[0]);
	plPlate.addVertex(ptCorner[1]);
	plPlate.addVertex(ptCorner[2]);
	plPlate.addVertex(ptCorner[3]);

	PLine plHatch(vz);
	PLine plCross = plPlate;
	if (nStatus == 0) {
		plCross.addVertex(ptCorner[0]);
		plCross.addVertex(ptCorner[2]);
		plCross.addVertex(ptCorner[3]);
		plCross.addVertex(ptCorner[1]);
	}
	else if (nStatus == 1)
		plCross.close();
	else if (nStatus == 2){
		plCross.close();
		double dHatchDensity = U(10);
		Vector3d vxHatch = ptCorner[0] - ptCorner[2];
		double dDist = vxHatch.length() - dHatchDensity;
		vxHatch.normalize();
		Vector3d vyHatch = -vx + vy;//vz.crossProduct(vxHatch);
		vyHatch .normalize();
		int nHatchLines = dDist/dHatchDensity ;
		Point3d ptCenHatch = ptCorner[2] + vxHatch * dHatchDensity;
		for (int i = 0; i < nHatchLines ; i++) {
			Point3d ptHatch[0];
			ptHatch = plCross.intersectPoints(ptCenHatch ,vyHatch);	
			dp.draw(PLine(ptHatch[0],ptHatch[1]));
			ptCenHatch.transformBy(vxHatch * dHatchDensity);
		}// next i
	}

	plPlate.close();

// Display crossSection in element
	dp.draw(plCross);
	dp.draw(sStatusTxt[nStatus], _PtG[0], vx, vy, 1, 0);
 
// declare predefines for tsl function 'calculate valid tooling area'
	int nAllToolingIndex[3];
	int nOShoot[0];
	for (int i = 0; i < 11; i++){
		nAllToolingIndex.append(nToolingIndex);
		nOShoot.append(nOverShoot);
	}
	int bAddTool[0];// flag if tool needs to be generated
	for (int z = -5 ; z < 6; z++){
		
		int nZn = z;
		if (el.zone(nZn).dH() <= 0 || el.zone(nZn).material().makeUpper()==sPlaster ){
			bAddTool.append(FALSE);
			continue;
		}
		int nBodySide = 1;
		if (nZn < 0)
			nBodySide = -1;
		Body bdInt(el.zone(nZn).ptOrg(), vx, vy, vz, U(30000), U(20000),el.zone(nZn).dH(),0,0,nBodySide ) ;

		if (nZn !=0){
			// calculate a tolerance volume of the plate intersection
			double dIntVolMin = bmPlate.dH() * bmPlate.dW() * dEps;
			bdInt.intersectWith(bmPlate.realBody());
			double dIntVol = bdInt.volume();
			// add tool only for intersecting zones and if zone exists
			if (dIntVol > dIntVolMin)
				bAddTool.append(TRUE);
			else
				bAddTool.append(FALSE);	
		}	
	}

// collect ppGlobals
	Element elToUse = el;
	Vector3d vzToUse = vz;
	Sheet shGlobal[0];

	PlaneProfile ppGlobal[10];
	int x = 0;
	for (int i = -5 ; i < 6; i++){	
		Sheet shZn[0];
		if (i != 0){
			shZn = elToUse.sheet(i);
			_Sheet.append(shZn);
			for(int s = 0; s < shZn.length(); s++){
				// only add sheets of ez
				ElemZone ez = elToUse.zone(i);
				if (shZn[s].material() == ez.material()){
					PlaneProfile ppSh = shZn[s].profShape();	
					ppSh.shrink(-U(5));
					if (ppGlobal[x].area() < U(100))
						ppGlobal[x]= ppSh;
					else
						ppGlobal[x].unionWith(ppSh);
				}
			}// next s
			ppGlobal[x].shrink(U(5));		
			//ppGlobal[x].vis(i+5);
			x++;
		}
	}// next i

		
	// get biggest ring
	PLine plGlobal[0], plZone[10];	
	x=0;		
	for (int z = -5 ; z < 6; z++){	
		if (z != 0){
			plGlobal = ppGlobal[x].allRings();
			for(int i = 0; i < plGlobal.length(); i++)
				if (plGlobal[i].area() > plZone[z].area())
					plZone[x] = plGlobal[i];
			if (plZone[x].area() < U(1))
				plZone[x] = elToUse.plEnvelope(elToUse.zone(z).ptOrg());	
		}
	}

	PLine plC[0];
	x=0;
	for (int z = -5 ; z < 6; z++){
		if (z != 0){
			//PlaneProfile ppC(plCross);//08.05.2007 th
			PlaneProfile ppC = bmPlate.realBody().getSlice(Plane(elToUse.zone(z).ptOrg(),vzToUse));
			ppC.shrink(-dAllGaps[x]);
			PLine plPPC[0];
			plPPC = ppC.allRings();
			if (plPPC.length() > 0)
				plC.append(plPPC[0]);
			else
				plC.append(PLine());
			x++;	
		}
	}


	
	// 
	int nGkbTool = 0;
	
		// calculate valid tooling area
	x=0;
	for (int z = -5 ; z < 6; z++){
		if (z != 0){
		PLine plMill = plC[x];
		int nZn = z;
		double dDepthZone = elToUse.zone(nZn).dH();
		// enlarge tool depth if gkb and tool -1
		if (nZn == -2 && bAddTool[4])
		{
			dDepthZone += elToUse.zone(-1).dH();	
			// flag to insert tool in zone -2
			nGkbTool = 1;
		}
		else if (nZn == -1 && bAddTool[3])
			dDepthZone += elToUse.zone(-2).dH();	
// ARMIN		
//			if (nZn == -2 && elToUse.zone(-2).dH() > 0)
//				dDepthZone = elToUse.zone(nZn).dH() + elToUse.zone(-1).dH();
			
//			if (nZn == -1 && elToUse.zone(-2).dH() > 0) 
//				dDepthZone = elToUse.zone(nZn).dH() + elToUse.zone(-1).dH();
			
		if (dDepthZone > 0 && bAddTool[x] && nZn != 0){
			PlaneProfile ppMill(plMill);
			ppMill.intersectWith(ppGlobal[x]);

		// get biggest ring	
			PLine plPPMill[0];
			plPPMill = ppMill.allRings();
			double dMillArea;
			for(int i = 0; i < plPPMill.length(); i++)
				if (plPPMill[i].area() > dMillArea){
					plMill= plPPMill[i];
					dMillArea = plMill.area();
					//reportNotice("\ nZn: " + nZn + "Area " + plMill );
				}
			//plMill.vis(z+3);
				
		// find starting segment
			Point3d ptMill[] = plMill.vertexPoints(FALSE);	
			LineSeg lsMill[0];
			int nStartSeg;// will be 0 if milling area is not intersecting
			for(int p = 0; p < ptMill.length()-1; p++){
				if (ppGlobal[x].pointInProfile(ptMill[p]) == _kPointOnRing &&
					 ppGlobal[x].pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
				nStartSeg = p;	
			}
		
		// reset pline
			plMill = PLine();
	
		// Parameters used for peninsula elemtooling	
			int bMillAsPeninsula= false;
			double dPeninsulaOffset = 0;
	
		// loop over all points
			for(int p = 0; p < ptMill.length()-1; p++){
				int n,m;
				n = (p + nStartSeg) % (ptMill.length()-1);
				m = (p + nStartSeg + 1) % (ptMill.length()-1);
				//ptMill[n].vis(z);
				int nOnRing0, nOnRing1;
				nOnRing0 = ppGlobal[x].pointInProfile(ptMill[n]);
				nOnRing1 = ppGlobal[x].pointInProfile(ptMill[m]);	
				
				if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile) && nOnRing1 == _kPointInProfile){
					if (bMillAsPeninsula) {
						Vector3d vxMill = ptMill[m]-ptMill[n];
						vxMill.normalize();
						plMill.addVertex(	ptMill[n] + vxMill * dPeninsulaOffset);
					}
					else
						plMill.addVertex(	ptMill[n]);
					plMill.addVertex(	ptMill[m]);	
				}				
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointInProfile)
					plMill.addVertex(	ptMill[m]);	
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointOnRing )
					plMill.addVertex(	ptMill[m]);
			}
			//reportNotice("\nz:" + z + " nZn: " + nZn);
			plMill.setNormal(vz);

			// reminder to tool in zone -2
			if (plMill.area() < U(100) && nZn == -2)
				nGkbTool++; 	
			// force to zone -2	
			if (nGkbTool > 1 && nZn == -1)
				nZn = -2;

			//plMill.vis(4);	
			vzToUse.vis(_Pt0, 1);
// orig				ElemSaw elSaw(nZn, plMill, dDepthZone , nAllToolingIndex[x], _kLeft, _kTurnAgainstCourse, nOShoot[x]);				
			
 
			ElemMill elmill(nZn, plMill, dDepthZone , nAllToolingIndex[x], _kLeft, _kTurnAgainstCourse, nOShoot[x]);
			elmill.setVacuum(TRUE);
		if (_bOnDebug) reportNotice("\nZone " + (nZn+5));			
				if ((nZn < 0 && bAddTool[nZn + 5]) || (nZn > 0 && bAddTool[nZn+4]))
				{
					if (_bOnDebug) reportNotice("\nElemeMill added for zone " + nZn);	
					elToUse.addTool(elmill);
				}
									
			}// end if zone depth
		x++;		
		}

	}//next for		



// add TSL-Filter dimensioning
	_Map.setPoint3d("pLayoutDimL", ptCorner[0]);
	_Map.setPoint3d("pLayoutDimR", ptCorner[2]);
	//_Map.setPoint3d("pLayoutDimM", _Pt0);	
	_Map.setPoint3d("pLayoutDimO", ptCorner[1]);
	_Map.setPoint3d("pLayoutDimU", ptCorner[3]);


// split/ mill intersecting studs
	Beam bm[] = el.beam();
	Beam bmStud[0], bmHor[0];
	Body bdPlate = bmPlate.envelopeBody();
		
	for (int i = 0; i < bm.length();i++)
	{	
		Body bdEnv(bm[i].ptCen(), bm[i].vecX(),bm[i].vecY(), bm[i].vecZ(), bm[i].solidLength(), bm[i].dD(bm[i].vecY()), bm[i].dD(bm[i].vecZ()),0,0,0);
		if (bdPlate.hasIntersection(bdEnv))
		{
			bmStud.append(bm[i]);
			bdEnv.vis(1);
		}
	}
	
// test on insert or recalc if there are any beams which need to be split	
	if (1)//_bOnInsert || _bOnRecalc)
	{
		Beam bmSplit[0];
		PLine plPlate(vz);
		plPlate.createRectangle(LineSeg(bmPlate.ptCen() - vx * .5*bmPlate.dD(vx) - 0.5 * vy * bmPlate.dD(vy),
										 bmPlate.ptCen() + vx * .5*bmPlate.dD(vx) + 0.5 * vy * bmPlate.dD(vy)), vx, vy);
		PlaneProfile ppPlate(plPlate);
		ppPlate.vis(1);
		
		for (int i = 0; i < bmStud.length();i++)
		{
			Vector3d  vxTest = bmStud[i].vecX().crossProduct(-vz);
			Vector3d  vyTest = bmStud[i].vecX();
			
			PLine plStudInfinte(vz);
			plStudInfinte.createRectangle(LineSeg(bmStud[i].ptCen() - vyTest * U(20000)  - 0.5 * vxTest * bmStud[i].dD(vxTest ),
											 bmStud[i].ptCen() + vyTest * U(20000) + 0.5 * vxTest * bmStud[i].dD(vxTest )), vxTest , vyTest );
			PlaneProfile ppInfinite(plStudInfinte);
			ppInfinite.intersectWith(ppPlate);

			PLine plStud(vz);
			plStud.createRectangle(LineSeg(bmStud[i].ptCen() - vyTest *.5*bmStud[i].dL()- 0.5 * vxTest * bmStud[i].dD(vxTest),
											 	 bmStud[i].ptCen() + vyTest *.5*bmStud[i].dL()+ 0.5 * vxTest * bmStud[i].dD(vxTest)), vxTest , vyTest );
			PlaneProfile ppStud =  bmStud[i].envelopeBody().shadowProfile(Plane(bmStud[i].ptCen(),vz));
						
			PLine plTest(vz);
			plTest.createRectangle(LineSeg(bmPlate.ptCen() - vxTest * U(20000)  - 0.5 * vyTest * bmPlate.dD(vyTest ),
											 bmPlate.ptCen() + vxTest * U(20000) + 0.5 * vyTest * bmPlate.dD(vyTest )), vxTest , vyTest );
			PlaneProfile ppTest(plTest);

			ppStud.intersectWith(ppTest);
						
			
			double dDiffArea = abs(ppInfinite.area()-ppStud.area());

			// if the area is the same perform split
			if (dDiffArea <(dEps*dEps))
			{
				Point3d ptSplit[0];
	
				ptSplit.append(bmPlate.ptCen() + bmStud[i].vecX() * (0.5 * bmPlate.dD(bmStud[i].vecX())+dGap0));
				ptSplit.append(bmPlate.ptCen() - bmStud[i].vecX() * (0.5 * bmPlate.dD(bmStud[i].vecX())+dGap0));			
				ptSplit[0].vis(0);
				ptSplit[1].vis(1);
				
				Beam bmSplit;
				bmSplit = bmStud[i].dbSplit(ptSplit[0], ptSplit[1]);	
				bmStud.removeAt(i);
			}
		
		}
	}
	
// milling									
	for (int i = 0; i < bmStud.length();i++)
	{
		_Beam.append(bmStud[i]);
		BeamCut bc	(bmPlate.ptCen(), bmPlate.vecX(),bmPlate.vecY(),bmPlate.vecZ(),bmPlate.dL(),bmPlate.dD(bmPlate.vecY()) + 2* dGap0,bmPlate.dD(bmPlate.vecZ()) + dGap0,0,0,0 );	
		bc.transformBy(vy * 0.5 * dGap0);
		//bc.cuttingBody().vis(6);		
		bmStud[i].addTool(bc);
	}


setDependencyOnBeamLength(bmPlate);

/* on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug [i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(-1);
		dpDebug.color(8);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}
*/











#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!]9&H4`1/'W7\J=Q6(J8@H
M`*`"@!58J00<$4"+D,X<`,<-_.J3$T3TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5:R-0
MH`*`&/&&Y'6BXB$@@X-4(2@`H`*`"@"U#<]I#QZU29+19!R,BF(6@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@"K61J%`!0`4`-9`W6@1`RE3S3$)3`*`"@`H`FAG*'!Y7TIIB:+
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
9A0`4`:"_='TH6P/<6F(*`"@`H`*`"@#_V0"@
`











#End
