#Version 7
#BeginDescription
Version 1.2   16.09.2004   th@hsb-systems.de
   - Visualisierung erweitert
   - bugFixes
Version 1.1   10.09.2004   th@hsb-systems.de
   initiale Version

erzeugt Aussparungen in einem Element.
Das TSL LUX_Grifftasche wird zur Bearbeitung der 
Plattenzonen verwendet.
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
U(1,"mm");

PropDouble dInsHeight(3,U(0), T("Insertion Height"));
PropDouble dDepth(4,U(0), T("Depth") + " " + T("(0 = complete)"));
PropDouble dOffsetFromOrigin(5,U(0), T("Offset from Origin") + " " + T("(0 = free)"));

String sArVertAlign[] = {T("Left"), T("Middle"), T("Right")};
PropString sVertAlign(2, sArVertAlign, T("Horizontal Alignment"),2);

String sArHorAlign[] = {T("Bottom"), T("Middle"), T("Top")};
PropString sHorAlign(1, sArHorAlign, T("Vertical Alignment"),2);

String sArNY[] = {T("No"), T("Yes")};
PropString sRabbet(0,sArNY,T("With")+" "+T("Rabbet"),0);

PropDouble dHeight(1,U(0), T("Height"));
PropDouble dWidth(0,U(0), T("Width"));
PropDouble dAngle(2,U(0), T("Angle"));

String sArZoneMode[] = {  T("all"),T("Frame"), T("Iconside"), T("opposite Iconside")};
PropString sZoneMode(3,sArZoneMode, T("Mode"));

String sArBeamAction[] = {T("None"), T("Option 1"), T("Option 2")};
PropString sBeamAction(4,sArBeamAction, T("create construction"));


PropString sKeepLink(5,sArNY, T("Keep link to GT"),1);

PropInt nColor(0, 3, T("Color"));
PropInt nToolingIndex(1,0,T("Tooling index"));
int nZone = 1;

setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Element.append(getElement());

		Element el = _Element[0];
		if (!el.bIsValid()) return;	
		CoordSys cs;
		Point3d p0;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		p0 = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();

		_Pt0 = getPoint();
		if (dOffsetFromOrigin!=0)
			_Pt0 = p0 + vx * dOffsetFromOrigin;
		_Pt0.setZ(p0.Z());
		_Pt0 = _Pt0 + vy * dInsHeight;


		if (sZoneMode == sArZoneMode[0] && dDepth <= 0)
			dDepth.set(_Element[0].dPosZOutlineFront() - _Element[0].dPosZOutlineBack());
		else if (sZoneMode == sArZoneMode[1] && dDepth <= 0)
			dDepth.set(_Element[0].zone(0).dH());
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// some ints
	int nZoneMode;
	for (int i = 0; i < sArZoneMode.length(); i++)
		if (sArZoneMode[i] == sZoneMode)
			nZoneMode = i;

	int nBeamAction;
	for (int i = 0; i < sArBeamAction.length(); i++)
		if (sArBeamAction[i] == sBeamAction)
			nBeamAction= i;
			
	int nVertAlign;
	for (int i = 0; i < sArVertAlign.length(); i++)
		if (sArVertAlign[i] == sVertAlign)
			nVertAlign= i-1;

	int nHorAlign;
	for (int i = 0; i < sArHorAlign.length(); i++)
		if (sArHorAlign[i] == sHorAlign)
			nHorAlign= i-1;


// relocate _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - p0);
	if (_kNameLastChangedProp == T("Insertion Height"))
		_Pt0 = _Pt0 - vy * (vy.dotProduct(_Pt0 - p0) - dInsHeight);
	else if(_kNameLastChangedProp == T("Offset from Origin") + " " + T("(0 = free)"))
		_Pt0 = p0 + vx * dOffsetFromOrigin;
	else if(_kNameLastChangedProp == "_Pt0"){
		dInsHeight.set(vy.dotProduct(_Pt0 - p0));
		dOffsetFromOrigin.set(vx.dotProduct(_Pt0 - p0));
	}

// relocate if outside of element
	PlaneProfile pp0(el.plEnvelope());
	if (pp0.pointInProfile(_Pt0 ) != _kPointInProfile){
		Point3d pNext;
		pNext = el.plEnvelope().closestPointTo(_Pt0);
		_Pt0 = _Pt0 - vx * vx.dotProduct(_Pt0 - pNext);
		_Pt0 = _Pt0 - vy * vy.dotProduct(_Pt0 - pNext);
	}
	_Pt0.vis(1);



// get midpoint of element	and relocate to center of zone 0
	Point3d pOl[] = el.plOutlineWall().vertexPoints(TRUE);
	Point3d pMid;
	pMid.setToAverage(pOl);
	pMid.vis(5);

// wall thickness
	double dWallThickness = vz.dotProduct(pOl[0] - pOl[2]);

// make sure height, width and depth are not zero
	if ( dDepth <= 0)
		if (nZoneMode == 1)
			dDepth.set(el.zone(0).dH());
		else
			dDepth.set(dWallThickness);

	if ( dHeight <= 0 || dWidth <= 0){
		Display dpError(1);
		dpError.textHeight(U(30));
		dpError.draw(scriptName() + ": " + T("out of range"), _Pt0,vx, vy, 0,0, _kDeviceX);// 
		return;
	}

// set insertion point	
	int nFlip = -1;
	if (nZoneMode == 2) nFlip =1;
	Vector3d vT = vz * nFlip;
	Point3d pIns = _Pt0 - vz * vz.dotProduct(_Pt0 - pMid) + vT * 0.5 * dWallThickness;
	if (nZoneMode == 1)
		pIns.transformBy(vz * el.dPosZOutlineFront());

	vT.vis(pIns,2);

// set BeamCut
	BeamCut bc0 (pIns, vT, vx, vy, dDepth + U(0.3) , dWidth, dHeight,-1,nVertAlign,nHorAlign);

	//for (int i = 0; i < sh.length(); i++) 
	//	sh[i].setColor(nZoneMode +1);
	//bc0.addMeToGenBeamsIntersect(sh); //obsolete: will be done by LUX_Grifftasche


// declare tsl props
	String strScriptName = "LUX_Grifftasche"; // name of the script
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstElements.append(el);
	lstPoints.append(pIns);
	lstPropInt.append(nZone);
	lstPropDouble.append(dWidth);
	lstPropDouble.append(dHeight);
	lstPropDouble.append(dAngle);
	lstPropString.append(sRabbet);
  	lstPropString.append(sHorAlign);
	lstPropString.append(sVertAlign);

	// set prop for opposite zone if ALL is selected
	int lstPropInt2[0];
	lstPropInt2.append(-nZone);


// create tsl GT
	TslInst tslGT, tslGT2;
  	if (_bOnInsert && nZoneMode != 1){ // createGT's only on insert, but not for mode FRAME
		tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    		lstPropInt, lstPropDouble,lstPropString ); // create new instance
		_Map.setEntity("GT",tslGT);

		// create second GT if ALL zones to be manipulated
		if (nZoneMode == 0){
		tslGT2.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    		lstPropInt2, lstPropDouble,lstPropString ); // create new instance
		_Map.setEntity("GT2",tslGT2);
		}
	}

// set Props of TSL on execution after bOnInsert
	if (sKeepLink == sArNY[1] && _Map.hasEntity("GT")) {
		Entity ent;
		ent = _Map.getEntity("GT");
		tslGT = (TslInst)ent;
		tslGT.setPtOrg(pIns);
	}
	if (sKeepLink == sArNY[1] && _Map.hasEntity("GT2")) {
		Entity ent;
		ent = _Map.getEntity("GT2");
		tslGT2 = (TslInst)ent;
		tslGT2.setPtOrg(pIns);
	}




// set display and draw cross
	if (nColor > 255) nColor.set(3);
	Display dp(nColor);
	Body bd0 (pIns, vT, vx, vy, dDepth, dWidth, dHeight,-1,nVertAlign,nHorAlign);
	Point3d pCross[0];
	pCross.append(pIns - vx * 0.5 * dWidth - vy * 0.5 * dHeight);
	pCross.append(pCross[pCross.length()-1] + vx * dWidth);
	pCross.append(pCross[pCross.length()-1] + vy * dHeight);
	pCross.append(pCross[pCross.length()-1] - vx * dWidth);
	pCross.append(pCross[0] - vT * dDepth);
	pCross.append(pCross[1] - vT * dDepth);
	pCross.append(pCross[2] - vT * dDepth);
	pCross.append(pCross[3] - vT * dDepth);

	PLine plCross1, plCross2, plBox(vz);
	plCross1.addVertex(pCross[0]);
	plCross1.addVertex(pCross[6]);
	plCross1.addVertex(pCross[2]);
	plCross1.addVertex(pCross[4]);
	plCross1.close();

	plCross2.addVertex(pCross[1]);
	plCross2.addVertex(pCross[7]);
	plCross2.addVertex(pCross[3]);
	plCross2.addVertex(pCross[5]);
	plCross2.close();

	plBox.addVertex(pCross[0]);
	plBox.addVertex(pCross[1]);
	plBox.addVertex(pCross[2]);
	plBox.addVertex(pCross[3]);
	plBox.close();

	dp.draw(plCross1);
	dp.draw(plCross2);
	dp.draw(plBox);
	plBox.transformBy(- vT * dDepth);
	dp.draw(plBox);
	

// join beams if they were split by a former execution
	int nBmsSplitted;
	for (int i = 0; i < _Map.length(); i++) {
		if(_Map.hasEntity("bm0_" + i) && _Map.hasEntity("bm1_" + i))
			nBmsSplitted ++;
	}
	reportMessage("\n" + nBmsSplitted + " split-pairs found");

	for (int i = 0; i < nBmsSplitted; i++){
		if(_Map.hasEntity("bm0_" + i) && _Map.hasEntity("bm1_" + i)){

			Entity ent;
			ent = _Map.getEntity("bm0_" + i);
			Beam bm0, bm1;
			bm0 = (Beam)ent;
			ent = _Map.getEntity("bm1_" + i);
			bm1 = (Beam)ent;
			if(_bOnDebug) reportNotice("\n\n" + T("...joining pair " + (i+1)));
			bm0.dbJoin(bm1);
			_Beam.append(bm0);
		}
	}

// collect sheets and beams
	Beam bm[0];
	Sheet sh[0];
	bm = el.beam();
	_Beam = bm;
	if (nZoneMode == 0)// all
		sh = el.sheet();

	else if (nZoneMode == 2)//inside
		sh = el.sheet(1);

	else if (nZoneMode == 3){// outside
		sh = el.sheet(-1);
		nZone = -1;
	}



// filter beams intersecting the body
	Beam bmInter[0];
	if (_bOnDebug) reportNotice("\nChecking " + bm.length() + " beam(s) for interferences");
	for (int i = 0; i < bm.length(); i++) {
		if ( bm[i].envelopeBody().hasIntersection(bd0)){		
			bmInter.append(bm[i]);
			bm[i].setColor(1);
		}
		else
			bm[i].setColor(32);
			
	}
	if (_bOnDebug) reportNotice("\n..." + bmInter.length() + " found");

// check if body would split the beam
	double dSplitVolume = U(100);
	int bSplitBm[bmInter.length()];
	for (int i = 0; i < bmInter.length(); i++) {
		Body bd1, bd2,bd3;
		bd1 = bmInter[i].realBody();
		bd2 = bd1 - bd0;
		Cut ct1(pIns - vx * 0.5 * dWidth, -vx);
		Cut ct2(pIns + vy * 0.5 * dHeight, vy);
		Cut ct3(pIns + vx * 0.5 * dWidth, vx);
		Cut ct4(pIns - vy * 0.5 * dHeight, -vy);
		if (bmInter[i].vecX().isParallelTo(vx)){
			bd2.addTool(ct1,0);
			bd2.addTool(ct3,0);
		}
		else{
			bd2.addTool(ct2,0);
			bd2.addTool(ct4,0);
		}

		if (dSplitVolume < bd2.volume())
			bSplitBm[i] = FALSE;
		else
			bSplitBm[i] = TRUE;


		if (_bOnDebug) {
			reportNotice("\nVolume of body" + i + " = " + bd2.volume() + "       Split:" + bSplitBm[i]);
			dp.draw(bd2);
		}

	}//next for


// split/cut/beamcut beams
	if (_bOnDebug) reportNotice("\nChecking " + bmInter.length() + " beam(s) for splitting/cutting");
	for (int i = 0; i < bmInter.length(); i++) {
		if (bSplitBm[i] == TRUE){
			Vector3d vxBm = bmInter[i].vecX();
			Line lnBm(bmInter[i].ptCen(), vxBm);
			PLine plOp(vT);
			for(int j = 0; j < 4; j++)
				plOp.addVertex(pCross[j]);
			plOp.close();

 			Point3d pSplit[0];
			pSplit = plOp.intersectPoints(lnBm);
			pSplit = lnBm.orderPoints(pSplit);
			for(int j = 0; j < pSplit.length(); j++)
				pSplit[j].vis(j);

			//check if beam is below or above
  				Point3d ptMinBm = bmInter[i].ptRef() + bmInter[i].dLMin()*vxBm ; ptMinBm.vis(2);
  				Point3d ptMaxBm = bmInter[i].ptRef() + bmInter[i].dLMax()*vxBm ; ptMaxBm.vis(3);
  				double dBYMin = vy.dotProduct(ptMinBm -_Pt0);
  				double dBYMax = vy.dotProduct(ptMaxBm -_Pt0);
				if (_bOnDebug){
					reportNotice("\ncheck if beam" + i + " is below:");
					reportNotice("\n   dBYMin:" + dBYMin);
					reportNotice("   dBYMax:" + dBYMax);
				}
  				if ( dBYMin*dBYMax>0 ){
					Cut ctBm;
					if ((dBYMin + dBYMax)/2 > 0)
						ctBm = Cut(pSplit[1], - vxBm);
					else
						ctBm = Cut(pSplit[0], vxBm);					
					bmInter[i].addTool(ctBm,1);
    				continue;
				}

			Beam bmSplit;
			bmSplit = bmInter[i].dbSplit(pSplit[1], pSplit[0]);
			bmSplit.assignToElementGroup(el,TRUE,0, 'Z');
			//_Beam.append(bmSplit);
			//_Beam.append(bmInter[i]);
			_Map.setEntity("bm0_" + i, bmInter[i]);
			_Map.setEntity("bm1_" + i, bmSplit);	
		}
		else
			bmInter[i].addTool(bc0);
			if (_bOnDebug) reportNotice("\nWill beamcut body" + i + " now");
	}


// assign to element
	assignToElementGroup(el,TRUE,0,'E');

	//if (_bOnDebug) reportNotice("\n" + _Beam.length() + "in the el");
	//for (int i = 0; i < _Beam.length(); i++)
	//	setDependencyOnBeamLength(_Beam[i]);

/* debug display
	if (_bOnDebug){
		dp.color(40);
		for (int i = 0; i < sh.length(); i++) 
			dp.draw(sh[i].realBody());
		dp.color(32);
		for (int i = 0; i < bm.length(); i++) 
			dp.draw(bm[i].realBody());
	}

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`6K:/8OF,.3]T5E-WT*BB2I-`H`*`"@`H`5
M1DY/04F)LCD?>WL.E4E8D;5""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@"M6A(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!+!%YC\_='6HG
M*R&E<M,<G-9(U0E,`H`*`"@``R<"@`E;;\B_C1%7U9#9%5B"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`K5H2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`JJ78*.II-V5P+H`1`B]NI]36-[NYJD%`PH`*`"@`H`<3Y:9[G
MI2W9+9!5DA3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6A(4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%R"/RDW'.]NWI6,GS.Q<4.I%A
M0`4`%`!0`Y0/O'H*3[";(78NV35I6($I@%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`5JT)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@">WB
MWG>V-J_K43E;1#2N6"<G-9&HE,`H`*`"@!0,G`I`-E?^%>@IQ74AD=6(*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*U:$A0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`#HT,CA1_^JDW97!%TX4!%Z+6&^IJD)3&%`!0`4`%`
M"N?+3'\1_2DM62V0UH2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0!6K0D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`NQ1^4G(^=NOM6$G
MS/R-(H6@H*`"@`H`*`'+A1N;\*3UT$V0L2Q)-6E8@2F`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%:M"0H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`+%M&/]8W0=!ZUG.71%11,3DY-0:!0`4`%`!0`JC<<4F[`QDK[C@=!
M515B&,JA!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%:M
M"0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`DBC,KX'3N:F4K(:5RV<<`?='`K$T
M2$IC"@`H`*`"@`D;:NP=3UH2OJ0V158@H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`K5H2%`!0`4`%`!0`4`%`!0`4`%`!0`4`*!DX%
M`%U$$4>WC<?O&L&^9W-(H*"@H`*`"@`H`=G8NX]>U+=V$V0$DG)ZU9`4P"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6A(4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!:MH]@\QAR?NBLIN^B*BB2I-`H`*`"@`H`51DY/0
M4F#(Y'WMGMVJDK&8VJ`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@"M6A(4`%`!0`4`%`!0`4`%`!0`4`%`$L$7F/S]T=:B<K(:5R
MT3GIP!T%9&J0E,`H`*`"@``R<"@!)6`&Q?QHBNI#9'5B"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*U:$A0`4`%`!0`4`%`!0
M`4`%`!0`JJ78*.II-V5P+H41H$'XGUK&]W<U2"@84`%`!0`4`*3Y:9_B/2EN
MR6R&K)"F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0!6K0D*`"@`H`*`"@`H`*`"@`H`*`+=NGEIO/WFZ?2L9N[L7%#Z184`%`
M!0`4`.4#[QZ"D^PFR%F+-DU:5B!*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0!6K0D*`"@`H`*`"@`H`*`"@`H`FMH@[;F
M^ZOZU$Y6T0TKEDG)S61J)3`*`"@`H`4#)Q2`;*_.U>@IQ74AD=6(*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6A(4`%
M`!0`4`%`!0`4`%`#HT,CA1_^JDW97!%W`50B]!6&^K-4A*8PH`*`"@`H`5SY
M:X_B/Z4DKLELAK0D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`K5H2%`!0`4`%`!0`4`%`!0!<BC\E.<;V_05C)\S\B
MXH=2+"@`H`*`"@!1A1N;H.E+?039$Q+$DU:5B!*8!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%:M"0H`*`"@`H`*`"
M@`H`L6T?/F-T'3WK.<NB*BB8DDY-0:!0`4`%`!0`JC<<4F[`QDK[C@=!515B
M&,JA!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0!6K0D*`"@`H`*`"@`H`?%&9)`HZ=_I4R=E<:5RX2.`.@X%8FB0E
M,84`%`!0`4`$AVKM'4]:$KZD-D56(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6A(4`%`!0`4`%`"@9.!0!=
M1!%'M_B/4U@WS.YI%!04%`!0`4`%`"YV+N/7M2W=A-D)))R>M60%,`H`*`"@
M`H`*`"@`H`*`"@`H`7:>XQ]>*5P$(P:`"F`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`5JT)"@`H`*`"@`H`M6T>T>:P.?X164Y7T1442=>M2:!0`4`%
M`!0`JC)YZ#K28,CD?>V>W:J2L9C:H`H`*`"@`H`*`"@`H`7:2,XX]:5P$.!U
M/Y4"<D@W`=!GZFBQ/.)N.>./I3L2Y,2@0]NH^@_E21LMA*8!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0!6K0D*`"@`H`*`)8(O,?G[HZU,I60TKEHG/3
M@#I6)JD)3`*`"@`H`!R<4`)*P`V+^-$5U(;(ZL04`%`!0`4``!/0$T@%P!U8
M?SH%=(3*CL3^E&I/.(6]@*=B7)L0DDY/-`@H`*`"@`H*3:B[=U^H]NH^@I(U
M4G;<2F%WU"@&%`+K_74*!!0-!0%WT"@>X4$A0`4`%`!0`4`%`!0`4`%`%:M"
M0H`*`"@!54LP"C)-#=@+H41H$'XGUK"]W<U2"@84`%`!0`4`*3Y:9[GI2W9+
M9#5DA3`*`#'&2<"D#=@R,\\_2F1SAN]`!^M*PN=C<GUIDW"@`H`*`"@`H`*`
M"@`H*7POU7ZCVZCZ#^5)&BV$ICM<*`>X4#5M?Z_0*!.P4`M@H$%`!0-[A0(*
M`"@`H`*`"@`H`*`"@"M6A(4`%`!0!;MXPB>8P^8]/I6,W=V+BA](L*`"@`H`
M*`%4#J>@I,39'(27.:I;$#:H`H`*`!ON#ZG^E);D3&TR`H`*`"@`H`*`"@`H
M`*`"@`H*3M%^J_4>>WT%(U4M/^`A*87"@04#77^NH4""@?0*!!0`4#>X4""@
M`H`*`"@`H`*`"@`H`K5H2%`!0!-;Q;VW-]U?UJ)RMH-*Y9)R<UDC5"4P"@`H
M`*`%`R<"D`V5OX1T%.*ZD,8_WV^M4MA"4P"@`H`&^X/J:74B8VF0%`!0`4`%
M`!0`4`%`!0`4`%!2^%^J_4>?NK]/ZFD7'82F,*`"@:"@+-!0""@.5A0.UM0H
M)"@`H`*`"@`H`*`"@`H`*0%:M20H`<B-(P51S2;25V!=P$4(O05AOJS5(2F,
M*`"@`H`*`%8^6N/XC^E)*[);(:T)%?[[?6DM@$I@%`!0`'[A^H_K2ZDSV&TS
M,*`"@`H`*`%&WOGZC_/]:-1JW47"GHV/J/\`#-+4JZ[+\?\`,-A[8/T-%P^2
M_'_,0J5Z@CZT[W%?R7X_YB4";OT_/_,*!#S]U?I_4TC6.PE,84`%`!0`4`%`
M!0`4`%`"A21D8QW]J5P$(P2#U%`!3`*`"@`H`*`"@"M6A(4`7(4\J/)^^WZ"
ML9/F?D7%#J184`%`!0`4`*,`;FZ#I2\A-D3$L235I6($I@*W7\!_*D@$I@%`
M!0`'[A^H_K2ZDSV&TS,*`"@`H`*`"@`H`*`%#%>A(^AHM<+B[SWP?J/\FE8+
MAN4]4_(__KHLP'';M7DCCTSW_"EJ:QV#;Z,I_3^=.XPV-V&?IS1=`-I@%`!0
M`4`%`!0`N`.6_*D`;CGTQ18!Q&]=R]0.12VT`95`%`!0`IY`(^A_S_GO2`2F
M`K\''IQ20%6M22Q;19_>-G`Z>]9SET121.3DY-9F@E,`H`*`"@!5&3BDP8R1
MMQP.@JDK$,95""@!6Z_@/Y4D`E,`H`*``_</U']:74F>PVF9A0`4`%`!0`4`
M%`!0`4`%`!0`\_=7Z?U-(UCL)3&%`#M[=V)^O-*R`-WJJG]/Y46`,KZ$?C1J
M`84]&_,?_KHU`-A[$'\:+@*JL#D@C@]O:DV@&=:8!3`53M;/:DU<!6&3@\'U
M]:2`;TI@%,!R\Y7UZ?6D^X`G!W>G\^U#[`-I@0Q1F5]H_$U<G97$E<N'``51
MA1TK#S9HD)3&%`!0`4`%`!(=J[1U/6A*^I+9%5DA0`4`*W7\!_*D@$I@%`!0
M`'[A^H_K2ZDSV&TS,*`"@`H`*`"@`H``"3@#-`#MA[X'UI7'RL-H'?-%RN07
M('11_.@JR$))ZT#"F`4`%`!0`4`%`!0`^+.[@XXQUJ9`'S]RI^I!HT_JX!M/
M>(_AG_Z]%_,!1'D\JX_"E?T`78Y)[Y[8./UHN@#9OXQCWZC\Q_7IZT7L!&RE
M3AA@U2=P$I@.9LCCJ>3_`)_SUJ4@&U0$D:>5'C^(\FH;YF5%"T%!0`4`%`!0
M`H(1=Q_"EOH)LA)).3UJR`I@%`!0`K=?P'\J2`2F`4`%`"_PM]*0I;#*9D%`
M!0`4`.",1G&/KQ1=#LP"C')_(4KC4.X<8Z?G05RH7)QC/%%BK"4P"@`H`*`"
M@`H`*`"@`H`*`"@!T?\`K%^HI/8!M,`H`=T3W/\`*EU`0`GI1<!V\C^)F/U.
M/\_E2L`UF9CECFFDD`E,`H`*`)3R<U!H%`!0`4`%`"J,GGH.M)@V1R-N;V'2
MJ2L9C:H`H`*`"@!6Z_@/Y4D`E,`H`*`%'W6^G]12%+8:%)Z`T[F238NW'4BE
M<KE884=B?K_G^M&I7*A<G.1Q]*"K6$H`*8!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0``X(/I2`=E>ZG\#1J`!0W0GZD<4KV`5BO;YL<#TH5P&DD]:=@$I@%`!0
M`4`%`$M0:!0`4`%`!UZ4`$K8&P?C1%=2&R*K$%`!0`4`%`"GHOT_K20"4P"@
M`H``2.E(`SF@`I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M2`*8!0`4`%`!0`4`%`$M0:!0`4`%`"D[$SW/2ENR6R&K)"F`4`%`!0`4`*>B
M_3^M)`)3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@"6H-`H`*`%4#J>@I,39$[%VR:M*Q`E,`H`*`"
M@`H`*`%/1?I_6D@$I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!+4&@4`*!DX%(!LC?PKT%.*ZD-D=
M6(*`"@`H`*`"@`H`4]%^G]:2`2F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$M0:!0`K'8O^T?TI+5
MDMD-:$A0`4`%`!0`4`%`!0`IZ+]/ZTD`E,`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`):@T%&`-QZ"
MD^PFR)F+')JTK$"4P"@`H`*`"@`H`*`"@!3]P?4_TI=0$I@%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0!,!DXK-FC&2/N.!T%4D0QE4(*`"@`H`*`"@`H`*`"@!3]P?4_TI=0$I@%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0!*[;%V@\GK4)7U*;(JLD*`"@`H`*`"@`H`*`"@`H`4_<'U/\`
M2EU`2F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%``22<GK2`*8!0`4`%`!0`4`%`!0`4`%`"G[@^I_I
M2Z@)3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%/W!]3_2EU`2F`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*/N'ZC^M+J`E,`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4?</U']:74!*8!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`H^X?J/ZTNH"4P"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@!1]P_4?UI=0$I@%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`"C[A^H_K2Z@)3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`%'1OI2`2F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*
M.C?3^M)@)3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%'1OI_6DP
M$I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"CHWT_K28"4P"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!1T;Z?UI,!*8!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
$4`#_V0%`
`

#End
