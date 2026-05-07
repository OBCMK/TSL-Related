#Version 7
#BeginDescription
Version 2.5  26.10.2005    th@hsb-systems.de
   - Bearb-Außen Säge unten entfernt
Version 2.4  26.10.2005    th@hsb-systems.de
   - Bearb-Außen Eckfräsung entfernt
   - Seitenkorrektur Eckfräsung in Zone 2
Version 2.3  25.10.2005    th@hsb-systems.de
   - zweite Seite Eckfräsung ergänzt
Version 2.2  21.10.2005    th@hsb-systems.de
   - Seite Eckfräsung korrigiert
Version 2.1  14.09.2005    th@hsb-systems.de
   - Tiefenkorrektur für Zone -2 über alle Öffnungsseiten identisch
   - Option 'Bearbeitung erweitern' hat keine Auswirkung in Zone 3
Version 2.0  28.02.2005    th@hsb-systems.de
   - Sägetiefe Zone 7 immer Zonenstärke -2mm
   - Eckfräsungen für Zone 3 (Fermi) werden nicht mehr ausgeführt
Version 1.9  15.11.2004    th@hsb-systems.de
   - Frässeite Scheibenfräser korrigiert
Version 1.8   15.11.2004    th@hsb-systems.de
   - Fräsungen mit Scheibenfräser werden je Seite über 5 Punkte ausgeführt
   - Sägelinie und Eckfräsung an Brüstungsriegeln ergänzt
Version 1.7   28.09.2004    th@hsb-systems.de
    - Fräslinien Zone 0 werden unterstützt
    - Ausführung der CNC Bearbeitung kann je Seite einzelnd gesteuert werden
      HINWEIS: diese Option steht bei Verwendung der Erweitereung der Berabeitung
      nicht zur Verfügung
    - Werkzeugindex kann über Eigenschaften geändert werden
Version 1.6   23.09.2004    th@hsb-systems.de
   - Überschnitt/Unterschnitt wird berücksichtigt
Version 1.5   21.09.2004    th@hsb-systems.de
   - ersetzt HuS Fenstersäge
   - Kollisionsprüfung
   - Freistich an Ecken durch Fingerfräser
Version 1.4   31.08.2004    th@hsb-systems.de
   - die Erweiterung um Sturz und/oder Brüstung ist nun auch bei mehreren Öffnungen
     übereinander möglich. Dazu muss die Option 'Erkennung über hsbID' ausgeschaltet
     sein. Es werden dann nur Bauteile erkannt, die nicht weiter als 80mm vom Rand der Öffnung
     entfernt sind.
Version 1.3   19.08.2004    th@hsb-systems.de
   - Erweiterung des Fensterbereichs um Sturz und/oder Brüstungsriegel möglich
Version 1.2   19.08.2004    th@hsb-systems.de
   - bugfixes
   - Planfräsung ergänzt
   - Sperrflächen ergänzt
Version 1.1   10.08.2004    th@hsb-systems.de
   - Parameterliste ergänzt
   - mehrfaches Einfügen an gleicher Öffnung blockiert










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
// basics and props
	U(1,"mm");

	String sArNY[] = {T("No"), T("Yes")};
	PropString sOverShootInside(0,sArNY,T("inside zones with overshoot"),0);
	PropString sOverShootOutside(1,sArNY,T("outside zones with overshoot"),1);
	PropString sCombineInside(2,sArNY,T("combine inside zones"),1);
	PropString sCombineOutside(3,sArNY,T("combine outside zones"),0);
	int nArToolZn0[] = {1,2,3,4,5,-1, -2, -3, -4, -5};
	PropInt nSawZn0(0,nArToolZn0,T("Saw zone 0 in zone"),2);
	PropInt nMillZn0(1,nArToolZn0,T("Mill zone 0 in zone"),5);
	PropString sMillOverShoot(9,sArNY, T("milling with overshoot"),1);
	PropInt nMill0ToolIndex(2, 5, T("tooling index milling zone 0"));
	PropInt nToolIndexCornerMill(3, 1, T("tooling index corner milling"));
	PropString sCreateNN(4,sArNY,T("create NoNail Area"),1);
	String sArExtendTool[] = { T("None"), T("Sill"), T("Header"), T("Sill & Header")} ;
	String sArhsbID[] = {"","94", "78", "78 94"};
	PropString sExtendTool(5,sArExtendTool,T("extend tool"),2);
	PropString sAutoDetectWindowBeams(6, sArNY, T("Detect from hsbID"),1);
	PropString sShowCollisions(7, sArNY, T("Highlight collisions"),0);

	String sArCreateTool[] = {T("None"), T("Saw"), T("Mill"), T("Saw & Mill")};
	PropString sCreateToolBot(10, sArCreateTool, T("Create tool") + " " + T("bottom"),3);
	PropString sCreateToolRight(11, sArCreateTool, T("Create tool") +  " " + T("right"),3);
	PropString sCreateToolTop(12, sArCreateTool, T("Create tool") +  " " + T("top"),3);
	PropString sCreateToolLeft(13, sArCreateTool, T("Create tool") +  " " + T("left"),3);
	

//	PropDouble z0_bot(0,U(20), T("Zone") + " 0: " + T("bottom"));
	PropDouble z1_bot(1,U(0), T("Zone") + " 1: " + T("bottom"));
	PropDouble z2_bot(2,U(10), T("Zone") + " 2: " + T("bottom"));
	PropDouble z3_bot(3,U(10), T("Zone") + " 3: " + T("bottom"));
	PropDouble z4_bot(4,U(0), T("Zone") + " 4: " + T("bottom"));
	PropDouble z5_bot(5,U(0), T("Zone") + " 5: " + T("bottom"));
	PropDouble z6_bot(6,U(-80), T("Zone") + " -1: " + T("bottom"));
	PropDouble z7_bot(7,U(-31), T("Zone") + " -2: " + T("bottom"));
	PropDouble z8_bot(8,U(10), T("Zone") + " -3: " + T("bottom"));
	PropDouble z9_bot(9,U(0), T("Zone") + " -4: " + T("bottom"));
	PropDouble z10_bot(10,U(0), T("Zone") + " -5: " + T("bottom"));

//	PropDouble z0_left(11,U(20), T("Zone") + " 0: " + T("left"));
	PropDouble z1_left(12,U(0), T("Zone") + " 1: " + T("left"));
	PropDouble z2_left(13,U(0), T("Zone") + " 2: " + T("left"));
	PropDouble z3_left(14,U(0), T("Zone") + " 3: " + T("left"));
	PropDouble z4_left(15,U(0), T("Zone") + " 4: " + T("left"));
	PropDouble z5_left(16,U(0), T("Zone") + " 5: " + T("left"));
	PropDouble z6_left(17,U(-80), T("Zone") + " -1: " + T("left"));
	PropDouble z7_left(18,U(-31), T("Zone") + " -2: " + T("left"));
	PropDouble z8_left(19,U(20), T("Zone") + " -3: " + T("left"));
	PropDouble z9_left(20,U(0), T("Zone") + " -4: " + T("left"));
	PropDouble z10_left(21,U(0), T("Zone") + " -5: " + T("left"));

//	PropDouble z0_top(22,U(20), T("Zone") + " 0: " + T("top"));
	PropDouble z1_top(23,U(0), T("Zone") + " 1: " + T("top"));
	PropDouble z2_top(24,U(0), T("Zone") + " 2: " + T("top"));
	PropDouble z3_top(25,U(0), T("Zone") + " 3: " + T("top"));
	PropDouble z4_top(26,U(0), T("Zone") + " 4: " + T("top"));
	PropDouble z5_top(27,U(0), T("Zone") + " 5: " + T("top"));
	PropDouble z6_top(28,U(-80), T("Zone") + " -1: " + T("top"));
	PropDouble z7_top(29,U(-95), T("Zone") + " -2: " + T("top"));
	PropDouble z8_top(30,U(-95), T("Zone") + " -3: " + T("top"));
	PropDouble z9_top(31,U(0), T("Zone") + " -4: " + T("top"));
	PropDouble z10_top(32,U(0), T("Zone") + " -5: " + T("top"));

//	PropDouble z0_right(33,U(20), T("Zone") + " 0: " + T("right"));
	PropDouble z1_right(34,U(0), T("Zone") + " 1: " + T("right"));
	PropDouble z2_right(35,U(0), T("Zone") + " 2: " + T("right"));
	PropDouble z3_right(36,U(0), T("Zone") + " 3: " + T("right"));
	PropDouble z4_right(37,U(0), T("Zone") + " 4: " + T("right"));
	PropDouble z5_right(38,U(0), T("Zone") + " 5: " + T("right"));
	PropDouble z6_right(39,U(-80), T("Zone") + " -1: " + T("right"));
	PropDouble z7_right(40,U(-31), T("Zone") + " -2: " + T("right"));
	PropDouble z8_right(41,U(20), T("Zone") + " -3: " + T("right"));
	PropDouble z9_right(42,U(0), T("Zone") + " -4: " + T("right"));
	PropDouble z10_right(43,U(0), T("Zone") + " -5: " + T("right"));

	double dAllBot[] = { z1_bot, z2_bot, z3_bot, z4_bot, z5_bot, z6_bot, z7_bot, z8_bot, z9_bot, z10_bot};
	double dAllLeft[] = { z1_left, z2_left, z3_left, z4_left, z5_left, z6_left, z7_left, z8_left, z9_left, z10_left};
	double dAllRight[] = { z1_right, z2_right, z3_right, z4_right, z5_right, z6_right, z7_right, z8_right, z9_right, z10_right};
	double dAllTop[] = { z1_top, z2_top, z3_top, z4_top, z5_top, z6_top, z7_top, z8_top, z9_top, z10_top};

	/*PropDouble dMinBot(50, U(0), T("maximal offset from") + " " + T("bottom"));
	PropDouble dMinLeft(51, U(0), T("maximal offset from") + " " + T("left"));
	PropDouble dMinTop(52, U(0), T("maximal offset from") + " " + T("top"));
	PropDouble dMinRight(53, U(0), T("maximal offset from") + " " + T("right"));

	double dAllMin[] = {dMinBot, dMinRight, dMinTop, dMinLeft};*/

	//setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		TslInst tslList[0];
		tslList = _Opening[0].tslInstAttached();
		for (int i = 0; i < tslList.length();i++)
			if (tslList[i].scriptName() == scriptName()){
				reportNotice("\n\n" + T("WARNING") + "\n" + T("This opening has already the same tsl linked to it!") + "\n" +
						T("The command will be terminated now"));
				eraseInstance();
				return;			
			}
		showDialog();
		return;
	}	


// declare standards
	Element el;
 	el = _Opening[0].element();
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();



// declare opening standards
	OpeningSF opSF = (OpeningSF) _Opening[0];
	if (!opSF.bIsValid()){
		reportNotice("\n" + T("No hsbData is linked to the opening.") + "\n" +
			T("Please add hsbData to it and try again."));
		eraseInstance();
		return;
	}


	CoordSys csOp;
	Vector3d vxOp,vyOp,vzOp;

	csOp = opSF.coordSys();

	vxOp=csOp.vecX();
	vyOp=csOp.vecY();
	vzOp=csOp.vecZ();

// set some ints
	int nOverShootInside = _kNoOverShoot;
	if (sOverShootInside == sArNY[1]) nOverShootInside =_kOverShoot;

	int nOverShootOutside = _kNoOverShoot;
	if (sOverShootOutside == sArNY[1]) nOverShootOutside =_kOverShoot;

	int nCombineInside= FALSE;
	if (sCombineInside== sArNY[1]) nCombineInside=TRUE;

	int nCombineOutside= FALSE;
	if (sCombineOutside== sArNY[1]) nCombineOutside=TRUE;

	int nExtendTool;
	for (int i = 0; i < sArExtendTool.length(); i++)
		if (sExtendTool == sArExtendTool[i])
			nExtendTool = i;

	int nMillSide =_kLeft;

	int nMillOverShoot= _kNoOverShoot;
	if (sMillOverShoot== sArNY[1]) nMillOverShoot=_kOverShoot;


// declare ints at each edge of opening for kind of machining to be processed
	int bAllOff = TRUE; // set a flag if everything is turned off
	int nCreateTool[4];//0 = bot, 1 = right, 2 = top, 3 = left
	String sAllCreateTools[] = {sCreateToolBot, sCreateToolRight, sCreateToolTop, sCreateToolLeft};
	for ( int i = 0; i < sAllCreateTools.length(); i++){
		if (sAllCreateTools[i] == sArCreateTool[0]) // none
			nCreateTool[i] = 0; 
		else if (sAllCreateTools[i] == sArCreateTool[1]){ // saw
			nCreateTool[i] = 1;
 			bAllOff = FALSE;
		}
		else if (sAllCreateTools[i] == sArCreateTool[2]){ // mill
			nCreateTool[i] = 2;
 			bAllOff = FALSE;
		}
		else{ // saw & mill
			nCreateTool[i] = 3;
 			bAllOff = FALSE;
		} 
	}// next i





// everything is turned off
	if (bAllOff){
		Display dp(-1);
		dp.draw(scriptName(), p0, vx, vy, 0,0,_kDeviceX);
	}

// get shape
	PLine plOp= opSF.plShape();
	Point3d pOp[] = plOp.vertexPoints(TRUE);
	Point3d pOpMid;
	pOpMid.setToAverage(pOp);	

// _Pt0 is always on left side and vxOp is always aligned with element x
	if (!vxOp.isCodirectionalTo(vx)){
		pOp.swap(0,1);
		pOp.swap(2,3);
		vxOp = - vxOp;
		nMillSide = _kRight;
		
	}


	vx.vis(pOpMid,2);
	vxOp.vis(pOpMid,1);

	//for (int i = 0; i < pOp.length(); i++) pOp[i].vis(i);
	_Pt0 = pOp[0];
	vxOp.vis(_Pt0,1);
	vyOp.vis(_Pt0,3);
	vzOp.vis(_Pt0,150);

// collect normal vectors between opening vertices
	Vector3d vxN[0], vyN[0];
	for (int i = 0; i < pOp.length(); i++){
		int n = i+1;
		if (i == pOp.length()-1) n = 0;
		vxN.append(pOp[n] - pOp[i]);
		vxN[vxN.length() -1].normalize();
		vyN.append(vz.crossProduct(vxN[vxN.length() -1]));
		//vxN[vxN.length() -1].vis(pOp[i],i);
		//vyN[vxN.length() -1].vis(pOp[i],i);
	}

// find max zone inside and outside
	int nMaxZnInside, nMaxZnOutside;
	double dDepthInside, dDepthOutside;
	for (int z = 1; z <= 10; z++)	{
		int nZn = nArToolZn0[z-1];
		if (el.zone(nZn).dH() > 0) {
			if (z < 6){	
				nMaxZnInside++;
				dDepthInside = dDepthInside + el.zone(z).dH();
			}
			else{
				nMaxZnOutside++;
				dDepthOutside = dDepthOutside + el.zone(5-z).dH();
			}
		}
	}


assignToElementGroup(el,TRUE,0,'E');





// collectbeams of element
	Beam bm[0];
	bm = el.beam();
	Display dpInter(5);


//loop over all zones and collect & display collisions
	Body bdInter[0];
	Beam bmInter[0];
	Point3d ptZnOrg[0];
	for (int z = 1; z <= 10; z++){
		int nZn = nArToolZn0[z-1];
		int nFlipDir = 1;
		if (z > 5) {
			nFlipDir = -1;
		}
		ptZnOrg.append(el.zone(nZn).ptOrg());
		double dZoneD = el.zone(nZn).dH();
		if (dZoneD > U(1)){
			dpInter.elemZone(el,nZn, 'I');
			PLine plZone = el.plEnvelope(ptZnOrg[z-1]);
			Body bdZone(plZone, vz * nFlipDir * dZoneD );
			bdZone.transformBy(vz * nFlipDir * U(1));
			//bdZone.vis(z);
			for (int i = 0; i < bm.length(); i++){
				String sToken = bm[i].name("beamcode").token(5);
				if (sToken != "NO" && bm[i].envelopeBody().hasIntersection(bdZone)){
					Vector3d vyBd = bm[i].vecX().crossProduct(vz);
					Beam bmBd;
					bmBd = bm[i].dbCopy();
					bmBd.setD(vyBd, bmBd.dD(vyBd) + U(250));
					bdInter.append(bmBd.envelopeBody());
					bmBd.dbErase();
					bmInter.append(bm[i]);
					int nDx = bdInter.length()-1;
					bdInter[nDx].intersectWith(bdZone);
					dpInter.elemZone(el, nZn, 'I');
					if (sShowCollisions == sArNY[1])
						dpInter.draw(bdInter[nDx]);
					//dpInter.textHeight(U(30));
					//dpInter.draw(T("Collision in Zone") + " " + nZn, bdInter[nDx].ptCen(), vx, vy, 0,0, _kDevice);
				}
			}//next i	
		}// end zone
	}// next z


	// calculate extension areas in zone 0
	PLine plExtend(vz);
	Point3d ptExtend[0];
	Point3d pLeftTop[4] ;
	Point3d pRightTop[4] ;
	Point3d pLeftBot[4];
	Point3d pRightBot[4];

	for (int i = 0; i < 4; i++) {
		pLeftTop[i] = pOp[3];
		pRightTop[i]= pOp[2];
		pLeftBot[i]= pOp[0];
		pRightBot[i]= pOp[1];
	}
	
	if (nExtendTool != 0) {
		Beam bmExtend[0];
		//if(_bOnDebug)
		//	reportNotice("\n starting from pline extension");
		
		// find intersection with dummy
		Body bdInter(_Pt0, vy, vx, vz, U(10000), U(20), U(1000), 0,0,0);
		for (int i = 0; i < bm.length(); i++){
			//LineBeamIntersect lbi(_Pt0, vy, bm[i]);
			double dMaxOffsetFromOpening = U(120) + 0.5 * (opSF.height() + bm[i].dD(vy)) ;
			//if (lbi.nNumPoints() > 0 && lbi.bHasContact()){
				
			Body bdBm = bm[i].realBody();
			if (bdInter.hasIntersection(bdBm)){
				bdInter.vis(2);
				// check if beam code is valid
				String shsbId = bm[i].name("hsbId");
				// take only beams with valid ID or every intersecting beam if autodetect is turned off
				if ((sArhsbID[nExtendTool].find(shsbId,0) != -1) || (sAutoDetectWindowBeams == sArNY[0])){
					double dOffsetFromOpening = vy.dotProduct(bm[i].ptCen() - pOpMid);
					if (abs(dOffsetFromOpening)  <= abs(dMaxOffsetFromOpening) && 
						bm[i].vecX().dotProduct(vy) != 1){
						bmExtend.append(bm[i]);
					}
				}
			}
		}

		for (int i = 0; i < bmExtend.length(); i++){
			// add the planeprofile to it
				PlaneProfile pp0;
				Body bdBm = bmExtend[i].realBody();

				String shsbId = bmExtend[i].name("hsbId");
				double dOffsetFromOpening = vy.dotProduct(bmExtend[i].ptCen() - pOpMid);
				pp0 = bdBm.extractContactFaceInPlane(Plane(_Pt0, vz), U(1000));
				PLine plPP0[] = pp0.allRings();

			// vectors of the beam oriented on ecs
				Vector3d vxBm, vyBm, vzBm;
				vyBm = bmExtend[i].vecD(vy);
				vzBm = bmExtend[i].vecD(vz);
				vxBm = vyBm.crossProduct(vzBm);
				double dMoveDist;
				double dOffset =  0.5 * bmExtend[i].dL();

			// collect points for header
				// collect intersecting points left
				if (nExtendTool >= 2 &&
					(shsbId == sArhsbID[2] ||	(sAutoDetectWindowBeams == sArNY[0] && dOffsetFromOpening > 0))){ // header or sill & header
bdBm.vis(6);
					Point3d pLeft[] = plPP0[0].intersectPoints(pOp[0],  vy);
					if (pLeft.length() <= 0) {
						pLeft= plPP0[0].intersectPoints(pOpMid,  vy);
						pLeft[0] = pLeft[0] - vxBm * dOffset;
					}
					pLeftTop[0] = pLeft[0];	          //pLeftTop[0].vis(1);
					pLeftTop[1] = pLeft[1]; 			//pLeftTop[1].vis(2);

					//move points to edge of beam
					dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pLeftTop[0]) - dOffset ;
					pLeftTop[2] = pLeftTop[0] + vxBm  * dMoveDist ;
					dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pLeftTop[1]) - dOffset ;
					pLeftTop[3] = pLeftTop[1] + vxBm  * dMoveDist ;


					// collect intersecting points right
					Point3d pRight[] = plPP0[0].intersectPoints(pOp[1],  vy);
					if (pRight.length() <= 0) {
						pRight = plPP0[0].intersectPoints(pOpMid,  vy);
						pRight[0]= pRight[0]- vxBm * dOffset;
					}
					pRightTop[0] = pRight[0];			//pRightTop[0].vis(1);
					pRightTop[1] = pRight[1];			//pRightTop[1].vis(2);

					//move points to edge of beam
					dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pRightTop[0]) + dOffset ;
					pRightTop[2] = pRightTop[0] + vxBm  * dMoveDist ;
					dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pRightTop[1]) + dOffset ;
					pRightTop[3] = pRightTop[1] + vxBm  * dMoveDist ;							
				}// end header or sill

				// collect points for sill
					// collect intersecting points left
					if ((nExtendTool == 1 || nExtendTool == 3) && 
						(shsbId == sArhsbID[1] || (sAutoDetectWindowBeams == sArNY[0] && dOffsetFromOpening < 0))){ // sill or sill & header
bdBm.vis(3);
						Point3d pLeft[] = plPP0[0].intersectPoints(pOp[0],  -vy);
						if (pLeft.length() <= 0) {
							pLeft= plPP0[0].intersectPoints(pOpMid,  -vy);
							pLeft[0] = pLeft[0] - vxBm * dOffset;
						}
						pLeftBot[0] = pLeft[0];	          //pLeftBot[0].vis(1);
						pLeftBot[1] = pLeft[1]; 			//pLeftBot[1].vis(2);

						//move points to edge of beam
						dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pLeftBot[0]) - dOffset ;
						pLeftBot[2] = pLeftBot[0] + vxBm  * dMoveDist ;
						dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pLeftBot[1]) - dOffset ;
						pLeftBot[3] = pLeftBot[1] + vxBm  * dMoveDist ;		


						// collect intersecting points right
						Point3d pRight[] = plPP0[0].intersectPoints(pOp[1],  -vy);
						if (pRight.length() <= 0) {
							pRight = plPP0[0].intersectPoints(pOpMid,  -vy);
							pRight[0]= pRight[0]+ vxBm * dOffset;
						}
						pRightBot[0] = pRight[0];			pRightBot[0].vis(4);
						pRightBot[1] = pRight[1];			pRightBot[1].vis(55);

						//move points to edge of beam
						dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pRightBot[0]) + dOffset ;
						pRightBot[2] = pRightBot[0] + vxBm  * dMoveDist ;
						dMoveDist = vxBm.dotProduct(bmExtend[i].ptCen() - pRightBot[1]) + dOffset ;
						pRightBot[3] = pRightBot[1] + vxBm  * dMoveDist ;		
					}
		}//next i

		ptExtend.append(pOp[0]);
		ptExtend.append(pLeftBot[0]);
		ptExtend.append(pLeftBot[2]);
		ptExtend.append(pLeftBot[3]);

		ptExtend.append(pRightBot[3]);
		ptExtend.append(pRightBot[2]);
		ptExtend.append(pRightBot[0]);

		ptExtend.append(pOp[1]);
		ptExtend.append(pOp[2]);

		ptExtend.append(pRightTop[0]);
		ptExtend.append(pRightTop[2]);
		ptExtend.append(pRightTop[3]);

		ptExtend.append(pLeftTop[3]);
		ptExtend.append(pLeftTop[2]);
		ptExtend.append(pLeftTop[0]);

		ptExtend.append(pOp[3]);


		plExtend.addVertex(pOp[0]);
		plExtend.addVertex(pLeftBot[0]);
		plExtend.addVertex(pLeftBot[2]);
		plExtend.addVertex(pLeftBot[3]);

		plExtend.addVertex(pRightBot[3]);
		plExtend.addVertex(pRightBot[2]);
		plExtend.addVertex(pRightBot[0]);

		plExtend.addVertex(pOp[1]);
		plExtend.addVertex(pOp[2]);

		plExtend.addVertex(pRightTop[0]);
		plExtend.addVertex(pRightTop[2]);
		plExtend.addVertex(pRightTop[3]);

		plExtend.addVertex(pLeftTop[3]);
		plExtend.addVertex(pLeftTop[2]);
		plExtend.addVertex(pLeftTop[0]);

		plExtend.addVertex(pOp[3]);
		plExtend.close();
	}
	else{
		//if(_bOnDebug)
		//	reportNotice("\n starting from opening pline");
		plExtend = plOp;
	}// end if nExtendTool
	

for(int i = 0; i < ptExtend.length(); i++)
	ptExtend[i].vis(1);
	//plExtend.vis(6);	


// find points & plines for saw lines and offset points for each zone
	Point3d ptZn[0];

	for (int z = 1; z <= 10; z++){
		int nZone = nArToolZn0[z-1];
		int nOverShoot = nOverShootInside;
		double dSawDepth = dDepthInside;
		if ( z > 5) {
			nOverShoot = nOverShootOutside;
			dSawDepth = dDepthOutside;
		}

		Point3d pOffset[0];

		if (el.zone(nZone).dH() > 0) {
			double dxN[0];
			dxN.append(dAllBot[z-1]);
			dxN.append(dAllRight[z-1]);
			dxN.append(dAllTop[z-1]);
			dxN.append(dAllLeft[z-1]);

		// find offsetted points
			for (int i = 0; i < pOp.length(); i++){
				int n = i-1;
				if (i == 0 ) n = pOp.length()-1;
				Line lnxN(pOp[i] + vyN[i] * dxN[i], vxN[i]);
				Plane pnyN(pOp[i], vyN[n]);
				pOffset.append(lnxN.intersect(pnyN, dxN[n]));
			}//next i

		// loop over all offseted points
			for (int i = 0; i < pOffset.length(); i++){
				ptZn.append(pOffset[i]);

				//pOffset[i].vis(z);
				int n = i+1;
				if (i == pOffset.length()-1) n = 0;

			/* find distance to edge of envelope at zone
				Point3d pAtEdge[] = el.plEnvelope(el.zone(nZone).ptOrg()).intersectPoints(pOffset[i], vyN[i]);
				pAtEdge = Line(pOffset[i], vyN[i]).orderPoints(pAtEdge);
				double dDistToEdge;
				if (pAtEdge.length() > 0){
					//pAtEdge[0].vis(i);
					dDistToEdge = vyN[i].dotProduct(pOffset[i] - pAtEdge[0]);
				}
			*/

			// check if collision exists with one of the collision bodies
				// create body between points
				double dSecureOffset = U(250);
				double dZoneOffset = vz.dotProduct(pOffset[i] - el.zone(nZone).ptOrg());
				double dSawLength = vxN[i].dotProduct(pOffset[n] - pOffset[i]);
				Point3d ptSawInsert = pOffset[i] - vz * dZoneOffset ;
				Body bdSawLine(ptSawInsert  , vxN[i], vyN[i], vxN[i].crossProduct(vyN[i]),
						dSawLength , dSecureOffset , U(10) , 1,0,-1);
				//bdSawLine.vis(i);



			/* do elemtooling if within valid range
				if (dAllMin[i] <= dDistToEdge) {
					ElemSaw saw0;
					PLine plSaw0(vz);
					plSaw0.addVertex(pOffset[i]);
					plSaw0.addVertex(pOffset[n]);

					// combine saw inside
					if (nZone > 1 && nCombineInside && z == nMaxZnInside){
						
						saw0 = ElemSaw( nZone, plSaw0, dDepthInside, 1, _kLeft, _kTurnAgainstCourse, nOverShoot);
						//el.addTool(saw0);
					}
				// combine saw outside
					else if (nZone < -1 && nCombineOutside && z == nMaxZnOutside){
						saw0 = ElemSaw( nZone, plSaw0, dDepthOutside, 1, _kLeft, _kTurnAgainstCourse, nOverShoot);
						//el.addTool(saw0);
					}
				// single saw every zone != 1 && -1
					else if ((nZone > 1 && !nCombineInside) || (nZone < -1 && !nCombineOutside)){
						saw0 = ElemSaw( nZone, plSaw0, el.zone(nZone).dH(), 1, _kLeft, _kTurnAgainstCourse, nOverShoot);
						//el.addTool(saw0);
					}
				// saw zone 0 in zone nSawZn0
					else if (nZone == nSawZn0){	 
						saw0 = ElemSaw( nZone, plSaw0, el.zone(0).dH(), 1, _kLeft, _kTurnAgainstCourse, nOverShoot);
						// do not saw top if tool is extended
						if (nExtendTool <= 2 && i != 2)
							;//el.addTool(saw0);
					}

				}*/
			}// next i
		}// end if dH
		else
			for (int i = 0; i < pOp.length(); i++)
				ptZn.append(pOp[i]);
	}//next z





// loop over all zones to create saw lines
	int nPtStart= 0;
	double dSawD; 
	Display dpSaw(4);
	
	// declare corner milling plines for each zone
	PLine plCo1[0],plCo2[0],plCo3[0],plCo4[0],plCo5[0],plCo_1[0],plCo_2[0],plCo_3[0],plCo_4[0],plCo_5[0];
	
	
	for (int z = 1; z <= 10; z++){//________________________________________________________________for z
		int nZn = nArToolZn0[z-1];
		int nFlipDir = 1;
		if ( z > 5) {
			nFlipDir = -1;
		}
		
		if (el.zone(nZn).dH() > 0) {
			dSawD = dSawD + el.zone(nZn).dH();


		// conditions
		int bDoAction = FALSE;
		int nCond;
	//inside
		if (nZn > 0 && nSawZn0 > 0){
			if (!nCombineInside && nZn > nSawZn0){
				dSawD = el.zone(nZn).dH();
				nCond = 1;
				bDoAction = TRUE;
			}
			else if (nCombineInside && nZn > nSawZn0 && nZn == nMaxZnInside){
				nCond = 2;
				bDoAction = TRUE;
			}
		}
		else if (!nCombineInside  && nZn > 1 && nSawZn0 < 0){
				dSawD = el.zone(nZn).dH();
				nCond = 3;
				bDoAction = TRUE;
		}
		else if (nCombineInside  && nZn > 1 && nSawZn0 < 0 && nZn == nMaxZnInside){
				nCond = 4;
				bDoAction = TRUE;
		}
	//outside
		else if (nZn < 0 && nSawZn0 < 0){
			if( !nCombineOutside && abs(nZn) > abs(nSawZn0)){
				dSawD = el.zone(nZn).dH();
				nCond = 5;
				bDoAction = TRUE;
			}
			else if( nCombineOutside  && abs(nZn) == nMaxZnOutside){
				nCond = 6;
				bDoAction = TRUE;
			}
		}
		else if (!nCombineOutside  && abs(nZn) > 1 && nSawZn0 > 0){
				dSawD = el.zone(nZn).dH();
				nCond = 7;
				bDoAction = TRUE;
		}
		else if (nCombineOutside  && abs(nZn) > 1 && nSawZn0 > 0 && abs(nZn) == nMaxZnOutside){
				nCond = 8;
				bDoAction = TRUE;
		}

		
		else if (!nCombineOutside && nZn < -1 && nSawZn0 > 0){
				dSawD = el.zone(nZn).dH();
				nCond = 10;
				bDoAction = TRUE;
		}
	// tooling zone	
		if ((nZn == nSawZn0)){
				dSawD = dSawD + el.zone(0).dH();
				nCond = 9;
				bDoAction = TRUE;
		}



		/*if (_bOnDebug){
			reportNotice("\nZone: " + nZn + " condition" + nCond);
			reportNotice("\n    nCombineInside: " + nCombineInside + "    nCombineOutside: " + nCombineOutside);	
			reportNotice("\n    nSawZn0 : " + nSawZn0);
			reportNotice("\n    nMaxZnInside: " + nMaxZnInside +    "     nMaxZnOutside: " + nMaxZnOutside);
		}*/
			// do not combine inside and zone > sawzone
			if ( bDoAction ){

				dpSaw.elemZone(el, nZn, 'I');
				// loop over all opening edges
				for (int i = nPtStart; i < nPtStart + pOp.length(); i++){
					int n = i+1;
					int bMoveSaw = FALSE;
					if (i == nPtStart + pOp.length()-1 ) n = nPtStart;

					Point3d ptSawStart = ptZn[i];
					Point3d ptSawEnd = ptZn[n];

					// create a temp saw body
						Point3d ptSawMid = (ptZn[n] + ptZn[i])/2;
						Vector3d  vxSaw, vySaw, vzSaw;
						vxSaw = ptZn[n] - ptZn[i];
						double dSawL = vxSaw.length() + 2 * U(250);
						vxSaw.normalize();
						vzSaw = nFlipDir * vz;
						vySaw = vxSaw.crossProduct(vzSaw);
						//vxSaw.vis(ptZn[i],i);
						//vySaw.vis(ptZn[i],i);
						//vzSaw.vis(ptZn[i],i);
						double dBdOffset = vz.dotProduct(ptZnOrg[z-1] - ptZn[i]);

						Body bdSaw;
						bdSaw = Body(ptSawMid + vz * dBdOffset ,vxSaw, vySaw, vzSaw, dSawL, U(1), U(10), 0, 0, 1);
						if (_bOnDebug)dpSaw.draw(bdSaw);

						// check if saw body has intersection with one of global intersection bodies
						for(int j=0; j<bdInter.length();j++){
							if (bdSaw.intersectWith(bdInter[j])){
								/*if (_bOnDebug){
										reportNotice("\nZone: " + nZn);
										reportNotice("\nEdge: " + i);
										reportNotice("\nBody: " + j);						
								}*/
								if (bmInter[j].vecX().isParallelTo(vxSaw)){
								// collision detected parallel to saw line, do not create sawline
									dpSaw.color(1);
									ptSawStart.vis(6);
									Point3d ptBdInterfere[0];
									ptBdInterfere = bdInter[j].extremeVertices(vySaw);
									ptBdInterfere = Line(ptSawMid, vySaw).orderPoints(ptBdInterfere);
									for(int k=0; k<ptBdInterfere.length(); k++)
										ptBdInterfere[k].vis(k);

									double dOff = vySaw.dotProduct(ptBdInterfere[0] - ptSawStart);
									/*if (_bOnDebug){
											reportNotice("\nStart parallel: ");
											reportNotice("\n   dOff: " + dOff);
									}*/
									bMoveSaw = TRUE;
									if (vySaw.dotProduct(ptZn[i] - ptSawStart) == 0)
										ptSawStart.transformBy(vySaw * dOff);
									if (vySaw.dotProduct(ptZn[n] - ptSawEnd) == 0)
										ptSawEnd.transformBy(vySaw *  dOff);
								}
								else{
								// shorten sawline
									Point3d ptBdInterfere[0];
									ptBdInterfere = bdSaw.extremeVertices(vxSaw);
									ptBdInterfere = Line(ptSawMid, vxSaw).orderPoints(ptBdInterfere);
									//for(int k=0; k<ptBdInterfere.length(); k++)
									//	ptBdInterfere[k].vis(k);
									// distance of body to mid of sawline
									double dDist = vxSaw.dotProduct(bdSaw.ptCen() - ptSawMid);

									

									if (dDist <= 0){	
										double dDistM = vxSaw.dotProduct(ptZn[i] - ptSawMid);
										double dDist0 = vxSaw.dotProduct(ptBdInterfere[1] - ptSawMid);
										double dOff = vxSaw.dotProduct(ptBdInterfere[1]-ptSawStart);
										/*if (_bOnDebug){
											reportNotice("\nStart: ");
											reportNotice("\n   dDistM: " + dDistM);
											reportNotice("\n   dDist0: " + dDist0);
											reportNotice("\n   dOff: " + dOff);
										}*/
										if (dOff > 0){
											ptSawStart.transformBy(vxSaw * dOff);
										}
									}
									else{
										double dDistM = vxSaw.dotProduct(ptZn[n] - ptSawMid);
										double dDist0 = vxSaw.dotProduct(ptBdInterfere[0] - ptSawMid);
										double dOff = vxSaw.dotProduct(ptBdInterfere[0]-ptSawEnd);
										/*if (_bOnDebug){
											reportNotice("\nEnd: ");
											reportNotice("\n   dDistM: " + dDistM);
											reportNotice("\n   dDist0: " + dDist0);
											reportNotice("\n   dOff: " + dOff);
										}*/
										
										if (dOff < 0)
											ptSawEnd.transformBy(-vxSaw * (dDistM - dDist0));
									}
									//ptSawStart.vis(3);
									//ptSawEnd.vis(3);
									
									if (_bOnDebug) dpSaw.draw(dDist, ptSawMid, vx, vy, 1,1,_kDeviceX);
									dpSaw.color(1);
								}
								if (_bOnDebug)dpSaw.draw(bdSaw);

							}  
						}


					PLine plSaw(vz);
					plSaw.addVertex(ptSawStart);
					plSaw.addVertex(ptSawEnd);

					if (bMoveSaw){
						PLine  plColl(vz);
						plColl.addVertex(ptSawStart);
						plColl.addVertex(ptSawEnd);
						plColl.addVertex(ptZn[n]);
						plColl.addVertex(ptZn[i]);
						plColl.close();
						PlaneProfile ppColl(plColl);
						dpSaw.color(1);
						dpSaw.draw(ppColl,_kDrawFilled);
					}
					if (abs(vxSaw.dotProduct(ptZn[i]-ptSawStart)) > U(1)){
						PLine  plColl(vz);
						plColl.addVertex(ptSawStart - vySaw * U(20));
						plColl.addVertex(ptSawStart + vySaw * U(20));
						plColl.addVertex(ptZn[i] + vySaw * U(20));
						plColl.addVertex(ptZn[i] - vySaw * U(20));
						plColl.close();
						PlaneProfile ppColl(plColl);
						dpSaw.color(1);
						dpSaw.draw(ppColl,_kDrawFilled);
					}
					if (abs(vxSaw.dotProduct(ptZn[n]-ptSawEnd)) > U(1)){
						PLine  plColl(vz);
						plColl.addVertex(ptSawEnd - vySaw * U(20));
						plColl.addVertex(ptSawEnd + vySaw * U(20));
						plColl.addVertex(ptZn[n] + vySaw * U(20));
						plColl.addVertex(ptZn[n] - vySaw * U(20));
						plColl.close();
						PlaneProfile ppColl(plColl);
						dpSaw.color(1);
						dpSaw.draw(ppColl,_kDrawFilled);
					}

					// SAW
						int nSawOverShoot;
						if (nZn < 0)
							nSawOverShoot = nOverShootOutside;
						else
							nSawOverShoot = nOverShootInside;
						
						// turn off saw tooling if user selects only mill
						if (_bOnDebug) 
							reportNotice("\n Zone: " + nZn + "  i = " + i + "  PtStart = " + (nPtStart) + "   Create Tool: " + (nCreateTool[i - nPtStart]));

						
						if (nCreateTool[i - nPtStart] != 0 && nCreateTool[i - nPtStart] != 2){
							if (z==7 && i == nPtStart)	
								dSawD = dSawD- U(2);
							ElemSaw elSaw0( nZn, plSaw, dSawD, 1, _kLeft, _kTurnAgainstCourse, nSawOverShoot);
							el.addTool(elSaw0);
							dpSaw.textHeight(U(40));
							dpSaw.color(51);
							dpSaw.draw(dSawD,ptSawStart, vx, vy, 0,0,_kDevice);
						}

					// CORNER MILL	
					if ((nZn > 0 && sOverShootInside == sArNY[0]) || 
						 (nZn < 0 && sOverShootOutside == sArNY[0] )){
						// define mill at start
						PLine  plMillCorner0(vz);
						plMillCorner0.addVertex(ptSawStart + vxSaw * U(100));// th 25.10. U(100)
						plMillCorner0.addVertex(ptSawStart);
						
	
						ElemMill elMillCorner(nZn, plMillCorner0, dSawD, nToolIndexCornerMill , _kRight, _kTurnAgainstCourse, _kNoOverShoot);
						
					
						// define mill at end	
						PLine  plMillCorner1(vz);
						plMillCorner1.addVertex(ptSawEnd - vxSaw * U(100));// th 25.10. U(100)
						plMillCorner1.addVertex(ptSawEnd);
						ElemMill elMillCorner1(nZn, plMillCorner1, dSawD, nToolIndexCornerMill , _kLeft, _kTurnAgainstCourse, _kNoOverShoot);
							
						// add tool if not turned off
						if (nCreateTool[i - nPtStart] != 0 && nCreateTool[i - nPtStart] != 2 && z != 3){
							el.addTool(elMillCorner1);
							el.addTool(elMillCorner);
						}
					}
				}//next i
			}// END bDoAction 
		} // end if zone.dH

		// reset depth of saw on change of icon side
		nPtStart = nPtStart + pOp.length(); 
		if(z == 5 || nZn > nSawZn0) dSawD = 0;
	}// next z______________________________________________________________________________________next z


	
// do milling
	// milling zone 0  around opening

		// following lines obsolete *********
		// invert milling side if tool will be extended as pline will not be derived from PP anymore
		//if (nExtendTool > 0) nMillSide = nMillSide * -1;
		
		//get line segments of the extension poly
		//ptExtend = plExtend.vertexPoints(FALSE);
		//if (ptExtend.length() > 5){
		//	ElemMill elemMill0(nMillZn0,plExtend,U(3), nMill0ToolIndex, nMillSide , _kTurnAgainstCourse,nMillOverShoot);// 110 = Scheibenfräser
		//	el.addTool(elemMill0);
		//}
		//else{
		//	for (int i = 0; i < ptExtend.length()-1; i++){
		//		PLine plExtendSeg(vz);
		//		plExtendSeg.addVertex(ptExtend[i]);
		//		plExtendSeg.addVertex(ptExtend[i+1]);
		//		ElemMill elemMill0(nMillZn0,plExtendSeg,U(3), nMill0ToolIndex, nMillSide , _kTurnAgainstCourse,nMillOverShoot);// 110 = Scheibenfräser
		//		if (nCreateTool[i] > 1)
		//			el.addTool(elemMill0);				
		//	}
		//}
		//*******end of obsolete

		// create planar milling
		Point3d ptSawBottom[0];

		for (int i = 0; i < pOp.length(); i++){
			Point3d p5;
			if (i < pOp.length()-1)
				p5 = pOp[i+1];
			else
				p5 = pOp[0];
			PLine plOpSeg(vz);
			plOpSeg.addVertex(pOp[i] - vxN[i] * U(40));
			plOpSeg.addVertex(p5 + vxN[i] * U(40));
			plOpSeg.addVertex(p5 + vxN[i] * U(40) - vyN[i] * U(40));
			plOpSeg.addVertex(pOp[i] - vxN[i] * U(40) - vyN[i] * U(40));
			plOpSeg.addVertex(pOp[i] - vxN[i] * U(40) - vyN[i] * U(0.1));
			ElemMill elemMill0(nMillZn0,plOpSeg,U(3), nMill0ToolIndex, nMillSide , _kTurnAgainstCourse,nMillOverShoot);// 5 = Scheibenfräser
			if (nCreateTool[i] > 1)
					el.addTool(elemMill0);


			// create corner milling
			
			if ((nExtendTool == 1 || nExtendTool == 3) && i < 2){
				Point3d ptMillRef = pOp[i] - vy * vy.dotProduct(pOp[i] - pRightBot[1]);
				ptSawBottom.append(ptMillRef);
				PLine  plMillCorner0(vz);
				Vector3d vx5;// vector in mill direction
				if (i == 0)
					vx5 = vxN[vxN.length()-1];
				else
					vx5 = vxN[i-1];
				plMillCorner0.addVertex(ptMillRef  - vx5 * U(100));
				plMillCorner0.addVertex(ptMillRef );
				plMillCorner0.addVertex(ptMillRef  + vxN[i] * U(100));

				// 26.10. 
				ElemMill elMillCorner(nMillZn0, plMillCorner0, U(80), nToolIndexCornerMill , nMillSide , _kTurnAgainstCourse,_kNoOverShoot);
				//el.addTool(elMillCorner);//th 26.10.2005
			}


		}

		// saw at bottom of sill
		if (nExtendTool == 1 || nExtendTool == 3){
			PLine plSawBottom(vz);
			for (int i = 0; i < ptSawBottom.length();i++)
				plSawBottom.addVertex(ptSawBottom[i]);
			ElemSaw elSawBottom( nSawZn0, plSawBottom, U(80), 1, _kLeft, _kTurnWithCourse, _kNoOverShoot);
			//el.addTool(elSawBottom);//th 26.10.2005
		}
	

		
	/* do milling round top toolextension
		if (nExtendTool >= 2){
			PLine plExtendMill(vz);
			plExtendMill.addVertex(pOp[2]);

			plExtendMill.addVertex(pRightTop[0]);
			plExtendMill.addVertex(pRightTop[2]);
			plExtendMill.addVertex(pRightTop[3]);

			plExtendMill.addVertex(pLeftTop[3]);
			plExtendMill.addVertex(pLeftTop[2]);
			plExtendMill.addVertex(pLeftTop[0]);
			
			plExtendMill.addVertex(pOp[3]);

			plExtendMill.vis(1);
			ElemMill elemMillExtension(nMillZn0,plExtendMill,el.zone(0).dH(), nToolPlanarMill, _kLeft , _kTurnAgainstCourse,_kOverShoot);// 110 = Scheibenfräser
			el.addTool(elemMillExtension);
		}
	*/	



// create nonail area
	if (sCreateNN == sArNY[1]) {
		for (int z = 1; z <= 10; z++){
			int nZone = z;
			int nOverShoot = nOverShootInside;
			if ( z > 5)
				nZone = 5 - z;
			// do only if zone exists and is not a virtual tooling zone
			if (el.zone(nZone).dH() > 0 && abs(nZone) > 1 ) {
				// do not extend nonail area for zone 3
				if (nZone == 3)
					plExtend = plOp;
				ElemNoNail elemNN(nZone, plExtend);
				el.addTool(elemNN);
			}
		}
	}	

/*if(_bOnDebug){
	Display dpOO(2);
	dpOO.textHeight(U(4));
	for (int i = 0; i < 4; i++) {
	dpOO.color(i);
		dpOO.draw("LB" + i , pLeftBot[i], vx, vy, 0,0);
		dpOO.draw("RB" + i , pRightBot[i], vx, vy, 0,0);
		dpOO.draw("LT" + i , pLeftTop[i], vx, vy, 0,0);
		dpOO.draw("RT" + i , pRightTop[i], vx, vy, 0,0);
	}
}*/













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
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`28!,P,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`+DTZPD!LDGTI-V$W8K07>W=YF3DY'M4J1*EW+U66%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`5)`LE\JL`0!_2IZD/60DENL<,I(7.<KCL*+`U9$]LX>
M!2!C`QBFMBEL2TQA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,9/F5E"Y!R?RI"L,2-P'#;2
M&?=U[46"Q*``,``#VIC%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
EH`*`"@`H`*`"@`H`*`'Q?ZU/]X4`:-`!0`4`%`!0`4`%`'__V0``
`










#End
