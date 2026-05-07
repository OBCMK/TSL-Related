#Version 8
#BeginDescription
/// Version 1.10   02.09.09   AL
///    - Stabausklinkungstiefe abhängig vom Wandtyp Z.222







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Heizkörper und Bearbeitungen in der Wand
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.10   02.09.09   AL
///    - Stabausklinkungstiefe abhängig vom Wandtyp Z.222
/// Version 1.9   08.01.09   AL
///    - Fräsindex von 1 auf 3 geä. Z.360   --> Maschinenoptimierung
/// Version 1.8   04.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 1.7  24.07.2007  AL
///    -  Vorgabeeinstellungen geä.
/// Version 1.6  02.02.2007  AL
///    -  HK-Typen aktualisiert
/// Version 1.5  08.01.2007  AL
///    -  HK-Typ kann jetzt ausgewählt werden - die HK-Tiefe wird automatisch ermittelt.
///    -  Vorgabe Wandabstand von 30 auf 60 mm geä.
///    -  Eigenschafte "Ausrichtung" auf 4 Positionen erweitert, um "kleine Pfeile" zu vermeiden!
/// Version 1.4  23.11.2006  AL
///    -  Fräsung im UG gedreht und Tiefe auf 43 mm geä.
/// Version 1.3  18.10.2006  AL
///    -  Frästiefe überabreitet - GKB wird berücksichtigt
/// Version 1.2  11.10.2006 AL
///    -  Größen ergänzt/geändert
/// Version 1.1  30.06.2006 TH
///    -  Elementverschiebung Giebeldefinition wird erkannt
/// Version 1.0   29.06.2006
///    - erzeugt Heizkörper und Bearbeitungen in der Wand
///    - ist der Abstand der Anschlüsse = 0, dann wird automatsich die 
///      halbe Breite des Heizkörpers angenommen

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	
	double dArWidth[] = {U(0), U(400), U(500), U(600), U(700), U(800), U(900), U(1000), U(1100), U(1200), U(1300), U(1400), U(1600), U(1800), U(2000), U(2300), U(2600), U(3000)};	
	PropDouble dWidth(0, dArWidth, T("Länge HK [mm]"),5);
	double dArHeight[] = {U(0), U(300), U(400), U(500), U(600), U(900)};
	PropDouble dHeight(1, dArHeight, T("Höhe HK [mm]"),4);	
	//double dArDepth[] = {U(0), U(61), U(64), U(100), U(155)};
	//PropDouble dDepth(2, dArDepth, T("Tiefe HK"));

	
	String sArDepth[] = {T("10 / 65"), T("11 / 65"), T("20 / 100"), T("21/ / 66"), T("22/ / 100"), T("30 / 155"), T("33 / 155")};
	PropString sDepth(10,sArDepth,T("HK-Typ / Tiefe [mm]"),3);		
	int nHeadX = 0;
	
	double dArDepth[] = {U(65), U(65), U(100), U(66), U(100), U(155), U(155)};
	for (int i=0; i<sArDepth.length(); i++) { if ( sArDepth[i] == sDepth) { nHeadX = i;} }
	double dDepth = dArDepth[nHeadX];



	
	String sArAlignCon[] = {T("Left"), T("Center"), T("Right"), T("Left & Right")};
	PropString sAlignCon(2,sArAlignCon,T("Anschluss-Seite"),0);		
	String sArAlignVent[] = {T("Left"), T("None"), T("Right"), T("")};	
	PropString sAlignVent(3,sArAlignVent,T("Alignment") + " " + T("Thermostatkopf"),0);	
	String sArAlign[] = {T("Left"), T("Center"), T("Right"), T("")};	
	PropString sAlignRef(1,sArAlign,T("Alignment") + " " + T("bez. Einfügepunkt"),1);		
	
	PropDouble dOffsetRFB(3, U(300), T("Abstand zu RFB"));	
	PropDouble dOffsetWall(4, U(60), T("Abstand zur Wand"));	

	PropDouble dPOffsetRev(8, U(0), T("Offset") + " " + T("Anschlüsse"));
	dPOffsetRev.setDescription("0 = 1/2 Breite des Heizkörpers");	
	PropDouble dWidthMill(5, U(114), T("Width") + " " + T("Ausfräsung"));
	PropDouble dHeightMill(6, U(80), T("Height") + " " + T("Ausfräsung"));

	PropDouble dHeightDrill(7, U(270), T("Height Drill"));
	double dDrillOffset = U(50);
	double dDrillDiam = U(30);
				
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));		
	
	double dCompleteMillOffset = U(0);
// on insert
	if (_bOnInsert){
		//showDialog();
		showDialog(T("|_Default|")); 
		_Element.append(getElement(T("Select Main Element")));	
		_Pt0 = getPoint(T("Select insertion point"));
		return;
	}
	
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(5);
	
// ints
	int nAlignRef = sArAlign.find(sAlignRef)-1;
	int nAlignCon = sArAlignCon.find(sAlignCon)-1;	
	int nAlignVent = sArAlignVent.find(sAlignVent)-1;	
	// 1 or 2 tube outlets
	int nQty = 1;
	if (nAlignCon == 2)
		nQty = 2;	
	
	double dOffsetRev = dPOffsetRev;
	if (dPOffsetRev == 0)
		dOffsetRev = 0.5 * dWidth;
			
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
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
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);


// loop linked tsl's	
	double dElemOffset;
	int bIsGable = FALSE;
	TslInst tslList[] = el.tslInst();
	for (int j = 0; j < tslList.length(); j++){
		String sTSLName = tslList[j].scriptName();
		sTSLName.makeUpper();
		if (sTSLName == "LUX-GIEBELDEFINITION"){
			bIsGable = TRUE;
			Map mapGable = tslList[j].map();
			_Entity.append(tslList[j]);
			if (mapGable.hasDouble("dElemOffset"))
				if (mapGable.getDouble("dElemOffset") != 0)
					dElemOffset= mapGable.getDouble("dElemOffset");
		}
	}
			
// get outline and snap pt0 to it
	PLine plOl = el.plOutlineWall();
	_Pt0 = plOl.closestPointTo(_Pt0);
	Point3d ptOl[] = plOl.vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(plOl.vertexPoints(TRUE));		
	
	
// iconside
	int nOnIcon = -1;
	if (vz.dotProduct(ptOrg - _Pt0)< U(1))
		nOnIcon = 1;
			
// Display
	Display dp(nColor), dpTxt(nColor);;
	dp.dimStyle(sDimStyle);	
	dpTxt.dimStyle(sDimStyle);	
	dpTxt.addViewDirection(vz);
	dpTxt.addViewDirection(vy);					
	
// Toolvector
	Vector3d vxT, vyT;
	vxT = vz;
	if (vz.dotProduct(_Pt0 - ptMid) < 0)
		vxT = -vxT;
	// offset _Pt0 from the outline
	Point3d ptRef = _Pt0;	
	_Pt0 = _Pt0 + vxT * dOffsetWall;

// move ptRef to frame
	if (nOnIcon == 1)
		ptRef = ptRef - vz * vz.dotProduct(ptRef - ptOrg);
	else
		ptRef = ptRef - vz * (vz.dotProduct(ptRef - ptOrg)+el.dBeamWidth());
			
	vxT.vis(_Pt0,1);
	vyT = vxT.crossProduct(vy);
	vyT.vis(_Pt0,3);

// declare HK-Body
	double dXX, dYY, dZZ;
	dXX = nAlignRef * 0.5 * dWidth;
	ptRef.transformBy(vx * dXX );

	dYY = dOffsetRFB + dElemOffset;
	dZZ = dOffsetWall;

	Body bd(ptRef, vx, vy, vxT, dWidth, dHeight, dDepth, 0,1,1);
	bd.transformBy(vy * dYY + vxT * dZZ);	
	bd.vis(1);		
	Body bdVent(ptRef + vx * nAlignVent * U(20), ptRef + vx * nAlignVent * U(100), U(25));
	bdVent.combine(Body(ptRef, ptRef + vx * nAlignVent * U(20), U(10)));
	bdVent.transformBy(nAlignVent * vx * 0.5 * dWidth + vy * (dYY + dHeight - U(50)) + vxT * (dZZ + 0.5 * dDepth));	
	bdVent.vis(1);

// declare ref pointfor tooling
	Point3d ptRefTool = ptRef + vy * dElemOffset;
	if (nAlignCon < 2)
		ptRefTool.transformBy(vx * nAlignCon * (dOffsetRev - 0.5 *dWidthMill));
	else
		ptRefTool.transformBy(-vx  * (dOffsetRev - 0.5 * dWidthMill));


			
						
// collect beams and sheets
	Beam bm[0];
	Sheet sh[0];
	bm = el.beam();
	sh = el.sheet();
	
	// Stabausklinkungstiefe abhängig vom Wandtyp
	double dAuskl = U(43);
	if (el.code() == "F" ) dAuskl = U(73);


	
	// add tool on beam
	if (bm.length() > 0)
	{	
	// bottom mill
		// orig Vector3d vxMill = (ptOrg -vxT * U(60) + vy * U(100))-ptOrg;
		Vector3d vxMill = (ptOrg -vxT * U(0) + vy * U(100))-ptOrg;
		double dMillLength = vxMill.length();	
		vxMill.normalize();
		// orig BeamCut bc(ptRefTool, vxMill, vx, vxMill.crossProduct(vyT), dMillLength + U(1), U(90), U(100),1,0,1);
		BeamCut bc(ptRefTool, vxMill, vx, vxMill.crossProduct(-vyT), dMillLength + U(1), U(90), dAuskl ,1,0,1);
		bc.cuttingBody().vis(6);
		vxMill.vis(ptRef,1);

	// addTool
		bc.addMeToGenBeamsIntersect(bm);
		if (nQty == 2)
		{
			bc.transformBy(vx  * (dWidth-dWidthMill));	
			bc.addMeToGenBeamsIntersect(bm);			
		}
	}// end beam found


	PLine plTool(vxT);
	plTool.addVertex(ptRefTool + vx * 0.5 * dWidthMill);
	plTool.addVertex(ptRefTool + vx * 0.5 * dWidthMill + vy * dHeightMill);
	plTool.addVertex(ptRefTool - vx * 0.5 * dWidthMill + vy * dHeightMill);
	plTool.addVertex(ptRefTool - vx * 0.5 * dWidthMill);	
	plTool.close();
	PlaneProfile ppTool(plTool);
	//ppTool.vis(5);
	
	BeamCut bcSh(ptRefTool, vxT, vx, vy, U(1000), dWidthMill, dHeightMill,0,0,1);#
	
	// add tool on sheets
	int nZones[] = {1,2};
	for (int q = 0; q < nQty; q++)
	{
	// if two outlets move the tool shape to opposite side
		if (q == 1){
			ppTool.transformBy(vx  * (2*dOffsetRev-dWidthMill));
			ptRefTool.transformBy(vx  * (2*dOffsetRev-dWidthMill));			
		}
			
	// the complete zone pp
		PlaneProfile pp, ppZone;
		int nZn;
		for (int z = 0; z < nZones.length(); z++)
		{	
			nZn = nOnIcon * nZones[z];		
			
			
			for (int s = 0; s < sh.length(); s++)
			{
				if (sh[s].myZoneIndex() == nZn)
				{
					PlaneProfile ppSh = sh[s].profShape();
					ppSh.shrink(-U(10));
					if (pp.area() < U(1))
						pp = sh[s].profShape();
					else
						pp.unionWith(sh[s].profShape());
					
					sh[s].addTool(bcSh);
				}// endif in zone
			}// next s	
		}// next z
		pp.shrink(U(10));
		ppZone = pp;
			
	// the intersecting area
		pp.intersectWith(ppTool);
		
	// get all rings
		PLine plAll[] = pp.allRings();
	
	// get biggest ring
		PLine plMill(vxT);
		PLine plPPMill[0];
		plPPMill = pp.allRings();
		double dMillArea;
		for(int i = 0; i < plPPMill.length(); i++)
			if (plPPMill[i].area() > dMillArea){
				plMill= plPPMill[i];
				dMillArea = plMill.area();
			}
		// continue if very small
		if (plMill.area() < U(100))
			continue;
			
	// no nail at beamcut
	//	ElemNoNail elNN(nZn , plMill);
	//	el.addTool(elNN);
				
	// find starting segment
		Point3d ptMill[] = plMill.vertexPoints(FALSE);	
		LineSeg lsMill[0];
		int nStartSeg;// will be 0 if milling area is not intersecting
		for(int p = 0; p < ptMill.length()-1; p++){
			if (pp.pointInProfile(ptMill[p]) == _kPointOnRing &&
				pp.pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
			nStartSeg = p;	
		}
		
	// reset pline
		plMill = PLine();

		int bMillAsPeninsula= FALSE;
			//if ( i == 1)
			//	bMillAsPeninsula = TRUE;// bMillAsPeninsula will keep a bridge to the main sheet
			
	// loop
		for(int p = 0; p < ptMill.length()-1; p++){
			int n,m;
			n = (p + nStartSeg) % (ptMill.length()-1);
			m = (p + nStartSeg + 1) % (ptMill.length()-1);
				
			int nOnRing0, nOnRing1;
			nOnRing0 = ppZone.pointInProfile(ptMill[n]);
			nOnRing1 = ppZone.pointInProfile(ptMill[m]);	
			
			if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile)  && nOnRing1 == _kPointInProfile){
				if (bMillAsPeninsula && p == 0) {
					Vector3d vxMill = ptMill[m]-ptMill[n];
					vxMill.normalize();
					plMill.addVertex(	ptMill[n] + vxMill * dCompleteMillOffset);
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
		
	// the mill
		plMill.vis(1);	
		Point3d ptDr = ptRefTool + vy * dHeightDrill;		
		double dDepthmill = abs(vxT.dotProduct(ptDr - el.zone(nZn).ptOrg())) + el.zone(nZn).dH();
// orig		ElemMill elMill(nZn, plMill, el.zone(nZn).dH() , 1, _kRight, _kTurnAgainstCourse, _kNoOverShoot);
		ElemMill elMill(nZn, plMill, dDepthmill , 3, _kRight, _kTurnAgainstCourse, _kNoOverShoot);
		elMill.setVacuum(TRUE);	
		el.addTool(elMill);	
		//pp.vis(z+2);	
		
	// the drill
		//Point3d ptDr = ptRefTool + vy * dHeightDrill;
		double dDepthDrill = abs(vxT.dotProduct(ptDr - el.zone(nZn).ptOrg())) + el.zone(nZn).dH();
		ptDr = ptDr + vxT * dDepthDrill;
		ElemDrill elDr(nZn, ptDr, -vxT,  dDepthDrill , dDrillDiam, 1);	
		PLine plCirc(vxT);
		plCirc.createCircle(ptDr,vxT, dDrillDiam/2);
		
		// 1 or 2 drills per loaction
		if (nQty == 2){
			el.addTool(elDr);
			if (q == 0)
				dp.color(10);// vorlauf
			else
				dp.color(170);// rücklauf
			dp.draw(plCirc);	
		}
		else
		{
			plCirc.transformBy(-vx * 0.5 * dDrillOffset );
			dp.color(10);// vorlauf
			dp.draw(plCirc);		
			plCirc.vis(10);	
			elDr.transformBy(-vx * 0.5 * dDrillOffset );
			el.addTool(elDr);	

			plCirc.transformBy(vx * dDrillOffset );			
			dp.color(170);// rücklauf
			dp.draw(plCirc);
			plCirc.vis(170);
			
			elDr.transformBy(vx * dDrillOffset );
			el.addTool(elDr);			
		}
	// no nail
		PLine plNN(vxT);
		plNN.addVertex(ptRefTool - vx * 0.6 * (dDrillOffset + dDrillDiam));
		plNN.addVertex(ptRefTool + vx * 0.6 * (dDrillOffset + dDrillDiam));
		plNN.addVertex(ptRefTool + vx * 0.6 * (dDrillOffset + dDrillDiam) + vy * (dHeightDrill + dDrillDiam));
		plNN.addVertex(ptRefTool - vx * 0.6 * (dDrillOffset + dDrillDiam) + vy * (dHeightDrill + dDrillDiam));
		plNN.close();
		for (int z = 0; z < nZones.length(); z++)
		{
			ElemNoNail elNN((z+1) * nOnIcon,plNN);
			el.addTool(elNN);	
		}					
		
	}// next q	

	

// format and draw txt
	String sTxt0,sTxt1;
	sTxt0.formatUnit(dWidth,2,0);
	sTxt1.formatUnit(dHeight,2,0);	
	dpTxt.textHeight(0.8 * dDepth);
	Point3d ptTxt =  ptRef + vxT * (dOffsetWall + 0.5 * dDepth) + vy * (dElemOffset + dOffsetRFB + 0.5 * dHeight);
	dpTxt.draw(sTxt0 + "x" + sTxt1,ptTxt , vx, vy, 0,0, _kDevice);
// draw HK
	dp.color(nColor);
	dp.draw(bd);
// draw ventil
	if (nAlignVent != 0)
	{
		dp.color(254);
		dp.draw(bdVent);
	}
	if (_bOnDebug)
		dp.draw(scriptName(), ptOrg, vx, vy, 0,0, _kDeviceX);			
				



//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"Radiator",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
	}








#End
#BeginThumbnail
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
91U,`-`";?>@!>E`"&DQC2*0Q*`#I0,__V0``
`












#End
