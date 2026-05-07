#Version 7
#BeginDescription
Version 1.0   01.08.2005   hs@hsbcad.de
   -sucht gültige Verteilungspunkte für Bohrungen für die Verschraubungen

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
	setExecutionLoops(2);
	
	U(1,"mm");
	
	PropDouble dRand (0, U(270), T("Distance") + " " + T("Wallend"));
	PropDouble dFeld (1, U(140), T("Minimal") + " " + T("Space"));
	PropDouble dAbst (2, U(1250), T("Maximal") + " " + T("Space"));
	PropDouble dStae (3, U(100), T("Distance") + " " + T("Stud"));
	
	PropDouble dSillHeadHeight (4, U(500), T("Sill Height"));
	
	PropDouble dOffsetDrill (5, U(0), T("Offset") + " " + T("Drill"));
	
	String sArBotTop[] = { T("Bottom"), T("Top")};
	PropString sBotTop (7, sArBotTop, T("Insertion"), 0);
	
	
	//TSL
	String sArKeepLink[] = { T("All"), T("GT"), T("Drill"), T("None")};
	PropString sKeepLink(6,sArKeepLink, T("Keep link to "),0);
	
	//LUX-GT
	double dStandardWidth = U(137);
	PropDouble dWidth(6,dStandardWidth , T("Width") + " (1/-1)");
	double dStandardHeight = U(474);	
	PropDouble dHeight(7,dStandardHeight , T("Height") + " (1/-1)");	
	
	PropDouble dMillingWidth(8,U(10),T("Width Rabbet"));
	PropDouble dMillingDepth(9,U(8),T("Depth Rabbet"));	

	String sArNY[] = {T("No"), T("Yes")};
	PropString sRabbet(0,sArNY ,T("With")+ " " +T("Rabbet") + " (1/-1)",1);
	
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(1,sArSide,T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	
	int nArZn[] = {1,2,3,4,5};
	PropInt nZone(0,nArZn,T("Zone"),0);
	
	PropInt nTI1(1,0,T("Tooling index") + " 1");
	PropInt nTI2(2,0,T("Tooling index") + " 2");
	PropInt nTI3(3,0,T("Tooling index") + " 3");
	PropInt nTI4(4,0,T("Tooling index") + " 4");
	PropInt nTI5(5,0,T("Tooling index") + " 5");
	
	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(2,sArTurn,T("Turning direction"), 0);
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	int nArOShoot[]={_kNoOverShoot, _kOverShoot};
	PropString sOShoot(3,sArNY ,T("Overshoot") + " (1/-1)",0);
	int nOShoot = nArOShoot[sArNY.find(sOShoot,0)];

	PropString sCompleteMill(4,sArNY,T("complete milling")+ " (1/-1)",0);
	
	//LUX-Balkenbohrung
	PropDouble dDiam(10,U(16), T("Diameter"));
	PropDouble dDepth(11,U(0), T("Depth"));
	PropDouble dDiamSink(12,U(0), T("Diameter") + " " + T("Sinkhole"));
	PropDouble dDepthSink(13,U(0), T("Depth") + " " + T("Sinkhole"));
	
	
	PropString sDimStyle(5,_DimStyles,T("Dimstyle"));
	PropInt nColor (6,171,T("Color"));
	
// bOnInsert
	if (_bOnInsert){
		//_Pt0 = getPoint();
  		PrEntity ssE(T("select one element"), Element());
  		if (ssE.go() && _Element.length() < 1)
			_Element.append(ssE.elementSet());
		_Element.setLength(1);

		showDialog();
		//return;
	}

// insertion bottom or top
	int nIns = 1;
	if (sBotTop == T("Top"))
		nIns = -1;

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// declare standards
	Element el[0];
	el = _Element;
	if (el.length() < 1) 
		return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	PLine plOL;
	
	cs = el[0].coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,150);
	vz.vis(ptOrg,3);
	
// get openings
	Opening op[0];
	op.append(el[0].opening()); 
	
	Point3d pt1[0], pt2[0];
	
	for (int i = 0; i < op.length(); i++){
		op[i].sillHeight();
		double dHeight_Pt0 = _Pt0.Z();
		double dSillHeight = op[i].sillHeight() - dHeight_Pt0;
		double dFloorHeight = el[0].dFloorGroupHeight();
		double dHeadHeight = dFloorHeight - (op[i].headHeight() - dHeight_Pt0);
		if((dSillHeight < dSillHeadHeight) || (dHeadHeight < dSillHeight)){
			PLine plOp = op[i].plShape(_Pt0);
			Point3d ptOp[] = plOp.vertexPoints(TRUE);
			int nNumPtOp = ptOp.length();
			//setDependencyOnEntity(op[i]);
	
			Plane pn (_Pt0, vy * nIns);
			PLine plPr = plOp;
			plPr.projectPointsToPlane(pn, vy * nIns);
			Point3d ptPr[] = plPr.vertexPoints(TRUE);
			ptPr = Line (_Pt0, vx).orderPoints(ptPr);
			pt1.append(ptPr[0]);
			pt2.append(ptPr[ptPr.length() - 1]);	
			//pt1[i].vis();
			//pt2[i].vis();
		}			
	}
	
// get beam
	Beam bmAll[] = el[0].beam();
	Beam bm[0], bmH[0];
		bm.append(vx.filterBeamsPerpendicularSort(bmAll));
		bmH.append((vy * nIns).filterBeamsPerpendicularSort(bmAll));
	
// setDependencyOn beam
	for (int i = 0; i < bmAll.length(); i++)
		setDependencyOnEntity(bmAll[i]);

// get points of beams
	Point3d ptBm[0];
	for(int i = 0; i < bm.length(); i++)
		ptBm.append(bm[i].ptCen());

// start and end point if insertion top
	PLine plElement = el[0].plEnvelope();
	Point3d ptElement[] = plElement.vertexPoints(TRUE);
	ptElement = Line (_Pt0, vx).orderPoints(ptElement);
	Point3d ptElementStart, ptElementEnd;
	ptElementStart = ptElement[2];
	ptElementEnd = ptElement[3];
	ptElementStart.vis(1);
	ptElementEnd.vis(1);

// Start and end points of big fields
	Point3d ptStart[0], ptEnd[0];
	
	if (pt1.length() > 0){
		for (int i = 0; i < (pt1.length() + 1); i++){			
			if (i == 0){
				if (nIns == -1){
					ptStart.append(ptElementStart);
					ptEnd.append(pt1[0]);
				}
				else if (nIns == 1){
					ptStart.append(ptBm[0] - bm[0].dD(vx)/2 * vx);
					ptEnd.append(pt1[0]);
				}	
			}	
			else if (i > 0 && i < pt1.length()){
				ptStart.append(pt2[i - 1]);
				ptEnd.append(pt1[i]);
			}
			else if (i == pt1.length()){
				if (nIns == -1){
					ptStart.append(pt2[i - 1]);
					ptEnd.append(ptElementEnd);
				}
				else if (nIns == 1){
					ptStart.append(pt2[i - 1]);
					ptEnd.append(ptBm[bm.length() - 1] + bm[0].dD(vx)/2 * vx);
				}
			}
			ptStart[i].vis(i);
			ptEnd[i].vis(i);
		}
	}
	
	if (pt1.length() <= 1){
		ptStart.append(ptBm[0] - bm[0].dD(vx)/2 * vx);
		ptEnd.append(ptBm[bm.length() - 1] + bm[0].dD(vx)/2 * vx);
	}

// drill points
	Point3d ptDrillGen[0];
		
	// get all drill points
	for (int i = 0; i < (pt1.length() + 1); i++){
		Point3d ptDrill[0];
		Point3d ptDrillStaEnd[2];
		Point3d ptBmField[0];
		Beam bmField[0];
		double dDist[0];
			for (int l = 0; l < ptBm.length(); l++){
		//ptBm[l].vis(l);
			//double dadaf = (ptBm[l] - ptStart[i]).dotProduct(vx);
			//double daddd = (ptBm[l] - ptEnd[i]).dotProduct(-vx);
			
			if ((ptBm[l] - ptStart[i]).dotProduct(vx) > 0 && (ptBm[l] - ptEnd[i]).dotProduct(-vx) > 0){
				ptBmField.append(ptBm[l]);
				bmField.append(bm[l]);
				//ptBmField[l].vis(l);
			}
		}
		
		//start and end points of valid small fields
		Point3d ptStartField[0], ptEndField[0];
		for (int s = 0; s < (ptBmField.length() - 1); s++){
			double dasdfaa = bmField[s].dD(vx) * 0.5;
			double dsasdaf = (ptBmField[s] - ptBmField[s + 1]).dotProduct(-vx);
			dDist.append((ptBmField[s] - ptBmField[s + 1]).dotProduct(-vx) - bmField[s].dD(vx)/2 - bmField[s + 1].dD(vx)/2);
			if (dDist[s] > dFeld || dDist[s] == dFeld){
				ptStartField.append((ptBmField[s] + bmField[s].dD(vx)/2  * vx));
				ptEndField.append((ptBmField[s +1] - bmField[s +1].dD(vx)/2  * vx));
			}
		}
		/*for (int n = 0; n < ptStartField.length(); n++)
			ptStartField[n].vis(2);
		for (int n = 0; n < ptEndField.length(); n++)
			ptEndField[n].vis(3);*/
					
		
		// set drillpoiint on start and end of wall of big field 1
		if (i == 0){
			ptDrillStaEnd[0] = ptStart[0] + dRand * vx;
			ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 1] - dStae * vx;
			
			// collision of ptDrillStaEnd[0] with stud
			if ((ptDrillStaEnd[0] - (ptStartField[0] + dStae * vx)).dotProduct(-vx) > 0)
				ptDrillStaEnd[0] = ptStartField[0] + dStae * vx;
			if ((ptDrillStaEnd[0] - (ptEndField[0] - dStae * vx)).dotProduct(vx) > 0 && 
				 (ptDrillStaEnd[0] - (ptStartField[1] + dStae * vx)).dotProduct(-vx) > 0){
				//double dsaffa = ((ptStartField[1] + dStae * vx) - ptStart[0]).dotProduct(vx);
				if (((ptStartField[1] + dStae * vx) - ptStart[0]).dotProduct(vx) <= dRand)
					ptDrillStaEnd[0] = ptStart[0] + dRand * vx;
				else if (((ptStartField[1] + dStae * vx) - ptStart[0]).dotProduct(vx) > dRand) 
					ptDrillStaEnd[0] = ptStartField[1] + dStae * vx;
			}	
			
			// collision of ptDrillStaEnd[1] with stud
			if ((ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 1] - dStae * vx)).dotProduct(vx) > 0)
				ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 1] - dStae * vx;
			if ((ptDrillStaEnd[1] - (ptStartField[ptStartField.length() - 1] + dStae * vx)).dotProduct(-vx) > 0 && 
				 (ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 2] - dStae * vx)).dotProduct(vx) > 0)
					ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 2] - dStae * vx;
		}
		
		// set drillpoint on start and end of wall
		if (i > 0 && i < pt1.length()){
			ptDrillStaEnd[0] = ptStartField[0] + dStae * vx;
			ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 1] - dStae * vx;
			
			// collision of ptDrillStaEnd[0] with stud
			if ((ptDrillStaEnd[0] - (ptStartField[0] + dStae * vx)).dotProduct(-vx) > 0)
				ptDrillStaEnd[0] = ptStartField[0] + dStae * vx;
			if ((ptDrillStaEnd[0] - (ptEndField[0] - dStae * vx)).dotProduct(vx) > 0 && 
				 (ptDrillStaEnd[0] - (ptStartField[1] + dStae * vx)).dotProduct(-vx) > 0) 
					ptDrillStaEnd[0] = ptStartField[1] + dStae * vx;
			
			// collision of ptDrillStaEnd[1] with stud
			if ((ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 1] - dStae * vx)).dotProduct(vx) > 0)
				ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 1] - dStae * vx;
			if ((ptDrillStaEnd[1] - (ptStartField[ptStartField.length() - 1] + dStae * vx)).dotProduct(-vx) > 0 && 
				 (ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 2] - dStae * vx)).dotProduct(vx) > 0)
					ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 2] - dStae * vx;
		}
		
		// set drillpoint on start and end of wall of last big field
		if (i > 0 && i == pt1.length()){
			ptDrillStaEnd[0] = ptStartField[0] + dStae * vx;
			ptDrillStaEnd[1] = ptEnd[ptEnd.length() - 1] - dRand * vx;
			//ptDrillStaEnd[1].vis(3);
			
			// collision of ptDrillStaEnd[0] with stud
			if ((ptDrillStaEnd[0] - (ptStartField[0] + dStae * vx)).dotProduct(-vx) > 0)
				ptDrillStaEnd[0] = ptStartField[0] + dStae * vx;
			if ((ptDrillStaEnd[0] - (ptEndField[0] - dStae * vx)).dotProduct(vx) > 0 && 
				 (ptDrillStaEnd[0] - (ptStartField[1] + dStae * vx)).dotProduct(-vx) > 0) 
					ptDrillStaEnd[0] = ptStartField[1] + dStae * vx;
			
			// collision of ptDrillStaEnd[1] with stud
			if ((ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 1] - dStae * vx)).dotProduct(vx) > 0)
				ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 1] - dStae * vx;
			if ((ptDrillStaEnd[1] - (ptStartField[ptStartField.length() - 1] + dStae * vx)).dotProduct(-vx) > 0 && 
				 (ptDrillStaEnd[1] - (ptEndField[ptEndField.length() - 2] - dStae * vx)).dotProduct(vx) > 0){
				//double dsaffa = ((ptStartField[1] + dStae * vx) - ptStart[0]).dotProduct(vx);
				if (((ptEndField[ptEndField.length() - 2] - dStae * vx) - ptEnd[ptEnd.length() - 1]).dotProduct(-vx) <= dRand)
					ptDrillStaEnd[1] = ptEnd[ptEnd.length() - 1] - dRand * vx;
				else if (((ptEndField[ptEndField.length() - 2] - dStae * vx) - ptEnd[ptEnd.length() - 1]).dotProduct(-vx) > dRand) 
					ptDrillStaEnd[1] = ptEndField[ptEndField.length() - 2] - dStae * vx;
			}
		}			
		
		//ptDrillStaEnd[0].vis(3);
		//ptDrillStaEnd[1].vis(3);
		
		// get next Drillpoints
		double dDist1 = (ptDrillStaEnd[1] - ptDrillStaEnd[0]).dotProduct(vx);
		if (dDist1 > dAbst || dDist1 == dAbst){
			double dNum = dDist1/dAbst;
			int nNum;
			
			//round dNum
			int m = (int)dNum + 1;
			if ((m - 1) == dNum)
				nNum = dNum;
			else
				nNum = m;
			
			// spacing of drillpoints
			double dSpace = dDist1/(nNum);
							
			//set rest of drillpoints
			ptDrill.append(ptDrillStaEnd[0] + dSpace * vx);
			for (int l = 0; l < (nNum - 2); l++)
				ptDrill.append(ptDrill[ptDrill.length() - 1] + dSpace * vx);
			
			// collision with stud
			for (int z = 0; z < ptDrill.length(); z++)
				for (int n = 0; n < (ptEndField.length() - 1); n++){
					//double daaf = (ptDrill[z] - (ptEndField[n] - dStae * vx)).dotProduct(vx);
					//double dass = (ptDrill[z] - (ptStartField[n + 1] + dStae * vx)).dotProduct(-vx);
					if ((ptDrill[z] - (ptEndField[n] - dStae * vx)).dotProduct(vx) > 0 && 
					(ptDrill[z] - (ptStartField[n + 1] + dStae * vx)).dotProduct(-vx) > 0)
						ptDrill[z] = ptStartField[n + 1] + dStae * vx;
				}
		}
		
		for (int n = 0; n < ptDrillStaEnd.length(); n++){
			ptDrillGen.append(ptDrillStaEnd[n]);
			//ptDrillGen[n].vis(1);
		}
		for (int n = 0; n < ptDrill.length(); n++){
			ptDrillGen.append(ptDrill[n]);
			//ptDrill[n].vis(1);
		}
	}

// declare tsl props
	String sScriptName1 = "LUX-GT"; // name of the script1
	String sScriptName2 = "LUX-Balkenbohrung"; // name of the script2
	Vector3d vecUcsX1 = vx;
	Vector3d vecUcsY1 = vy;
	Vector3d vecUcsZ1 = vz;
	Vector3d vecUcsX2 = -vy;
	Vector3d vecUcsY2 = vx;
	Vector3d vecUcsZ2 = -vz;
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt1[0];
	double lstPropDouble1[0];
	String lstPropString1[0];
	int lstPropInt2[0];
	double lstPropDouble2[4];
	String lstPropString2[0];
	
	
// set global tsl props
	lstEnts.append(el[0]);
	/*for (int i = 0; i < ptDrillGen.length(); i++)
		lstPoints.append(ptInsert[i]);//						0-n	ptInsert*/
	lstPropDouble2[0] = dDiam;//				0		dDiam
	//lstPropDouble2[1] = dDepth;//			1		dDepth
	lstPropDouble2[2] = dDiamSink;//			2		dDiamSink
	lstPropDouble2[3] = dDepthSink;//		3		dDepthSink
	lstPropDouble1.append(dWidth);//					0		dWidth
	lstPropDouble1.append(dHeight);//				1		dHeight
	lstPropDouble1.append(0);//						2		dRotation
	lstPropDouble1.append(dMillingWidth);//		3		dMillingWidth
	lstPropDouble1.append(dMillingDepth);//		4		dMillingDepth
	lstPropDouble1.append(0);//						5		dMillWidth2
	lstPropDouble1.append(0);//						6		dMillWidth3
	lstPropDouble1.append(0);//						7		dMillWidth4
	lstPropDouble1.append(0);//						8		dMillWidth5
	lstPropString1.append(sRabbet);//				0		sRabbet
	lstPropString1.append(T("Middle"));//			1		sHorAlign
	if (nIns == -1)
		lstPropString1.append(T("Botton"));//		2		sVerAlign	
	else if (nIns == 1)
		lstPropString1.append(T("Top"));//			2		sVerAlign
	lstPropString1.append(sTurn);//					3		sTurn	
	lstPropString1.append(sOShoot);//				4		sOShoot
	lstPropString1.append(T("Yes"));//				5		sVacuum
	lstPropString1.append(sCompleteMill);//		6		sCompleteMill
	lstPropString1.append("");//						7		----
	lstPropString1.append(sSide);//					8		sSide
	lstPropInt1.append(nZone);//						0		nZone
	lstPropInt1.append(nTI1);//						1		nTI1
	lstPropInt1.append(nTI2);//						2		nTI2
	lstPropInt1.append(nTI3);//						3		nTI3
	lstPropInt1.append(nTI4);//						4		nTI4
	lstPropInt1.append(nTI5);//						5		nTI5
	
	TslInst tslDrill;
	TslInst tslGT;

// create TSL
	Point3d ptIns[0], ptInsert[0];
	Beam bmRef;
	Point3d ptCen;
	Point3d ptRef(0,0,10000000);
	Point3d ptTransfer;
	for (int i = 0; i < ptDrillGen.length(); i++){
		Plane pn1 (_Pt0, vy);
		Plane pn2 (ptBm[0], vz);
		ptIns.append(ptDrillGen[i].projectPoint(pn1, 0));
		ptInsert.append((ptIns[i]).projectPoint(pn2, 0));
		
		// find horizontal beams within range of opening
		Body bdInsert(ptInsert[i], vy, vz, vx, U(100000), U(1000), U(1), 0,0,0);	
		//bdInsert.vis(1);
		// bot
		for (int a = 0; a < bmH.length(); a++){
			if (bdInsert.intersectWith(bmH[a].envelopeBody())){
				ptCen = bdInsert.ptCen();
					if (ptCen.Z() < ptRef.Z()){
						ptRef = ptCen;	
						bmRef = bmH[a];	
					}				
			}	
		}
		
		// transfer ptRef on half of beam-height
		Plane pl3(bmRef.ptCen(), vy);
		ptTransfer = ptCen.projectPoint(pl3, 0) + nIns * bmRef.dD(vy)/2 * vy + dOffsetDrill * vz;
		
		lstPropDouble2[1] = bmRef.dD(vy);//			1		dDepth
		//lstBeams.append(bmRef);
		lstPoints.setLength(0);
		lstPoints.append(ptTransfer);
		ptCen.vis(1);
		if(_bOnInsert || _bOnElementConstructed){
			reportNotice("\n i:" + i);
			tslGT.dbCreate(sScriptName1, vecUcsX1, vecUcsY1, lstBeams, lstEnts, lstPoints,
							lstPropInt1, lstPropDouble1, lstPropString1);
			
			_Map.setEntity("GT"+i,tslGT);
			
			
			tslDrill.dbCreate(sScriptName2, vecUcsX2, vecUcsY2, lstBeams, lstEnts, lstPoints,
							lstPropInt2, lstPropDouble2, lstPropString2);
							
			_Map.setEntity("Drill"+i,tslDrill);
			Map mapTSL;
	     	mapTSL.setVector3d("vxT",-vy * nIns);
			mapTSL.setVector3d("vyT",-vx);
         tslDrill.setMap(mapTSL); // transfer the map to the newly created one
			tslDrill.setPtOrg(ptTransfer);
		}
		
		// set Props of TSL on execution after bOnInsert
		if ( (sKeepLink == sArKeepLink[0] || sKeepLink == sArKeepLink[2]) && _Map.hasEntity("Drill" + i)) {
			Entity ent1;
			ent1 = _Map.getEntity("GT"+i);
			tslGT = (TslInst)ent1;
			tslGT.setPtOrg(ptTransfer);
			
			Entity ent2;
			ent2 = _Map.getEntity("Drill"+i);
			tslDrill = (TslInst)ent2;
			tslDrill.setPtOrg(ptTransfer);	
		}
		
		PLine pl ((ptTransfer - 50 * vx), (ptTransfer + 50 * vx));
		PLine pl1 ((ptTransfer - 50 * vz), (ptTransfer + 50 * vz));
		Display dp(nColor);
		dp.draw(pl);
		dp.draw(pl1);
			
		ptInsert[i].vis(1);
	}
	
	

#End
#BeginThumbnail


#End
