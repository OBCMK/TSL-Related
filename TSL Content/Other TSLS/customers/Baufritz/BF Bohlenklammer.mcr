#Version 7
#BeginDescription
Version 1.0   27.10.2004   th@hsb-systems.de
   erzeugt Nagelreihen am Stoﬂ zweier Bohlen in Zone -1




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dSpacing(0,U(70),T("Nailing distance"));
PropDouble dEdgeDist(1,U(50),T("Distance from edge"));
PropInt nToolingIndex(0,1, T("Tooling index"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		return;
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

	_Pt0 = p0;
// assigning
	assignToElementGroup(el,TRUE, 0, 'E');


// check attached tsl's
	String sTSLtoCheck[] = {"BF Bohlenklammer"};
	int nFound[1];
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();
		// flag list of tsl's to check if aleady attached to element
		int nCnt;
		for (int j = 0; j < sTSLtoCheck.length(); j++){
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				nFound[nCnt]++;
				nCnt++;
			}
		}// next j
	}// next i

	if (nFound[0] > 1){
		reportMessage("\n" +scriptName() + " " + T("already linked to") + " " + el.number());
		eraseInstance();
		return;
	}


// collect sheets
	Sheet sh[0];
	sh = el.sheet(-1);

// correction factor
	double dEps = U(0.1);


// SORTING
	// sort sheets vertical
	Sheet shTmp;
	for (int i=0; i<sh.length(); i++) {
		for (int j=0; j<sh.length()-1; j++) {
			if (sh[j].ptCen().Z() > sh[j+1].ptCen().Z()) {
				shTmp = sh[j+1];
				sh[j+1] = sh[j];
				sh[j] = shTmp;
			}
  	 	}
	}		
	// sort sheets horizontal by course
	for (int i=0; i<sh.length(); i++) {
		for (int j=0; j<sh.length()-1; j++) {
			if (sh[j].ptCen().Z() + dEps >= sh[j+1].ptCen().Z() && sh[j].ptCen().Z() - dEps <= sh[j+1].ptCen().Z()) {
				double dDist0 = vx.dotProduct(sh[j].ptCen() - p0);
				double dDist1 = vx.dotProduct(sh[j+1].ptCen() - p0);
				if(dDist0 > dDist1){
					shTmp = sh[j+1];
					sh[j+1] = sh[j];
					sh[j] = shTmp;
				}
			}
  	 	}
	}	

	// show sorting result in debug mode
	if(_bOnDebug){
		int nDebugColor = 0;	
		for (int i = 0; i < sh.length(); i++){
			sh[i].ptCen().vis(nDebugColor );
			nDebugColor ++;
			if (i < sh.length()-1)
				if (!(sh[i].ptCen().Z()  + dEps >= sh[i+1].ptCen().Z() && sh[i].ptCen().Z() - dEps <= sh[i+1].ptCen().Z()))
					nDebugColor = 0;
		}
	}

// collect all min and max dx-distances
	double dXMin[0], dXMax[0], dXCen[0];
	for (int i = 0; i < sh.length(); i++){
		dXCen.append(vx.dotProduct(sh[i].ptCen() - p0));
		dXMin.append(dXCen[i] - 0.5 * sh[i].dL());
		dXMax.append(dXCen[i] + 0.5 * sh[i].dL());
	}

// declare a pline
	Display dp(3);

	for (int i = 0; i < sh.length()-1; i++){
		// do only for same course
		if (sh[i].ptCen().Z()  + dEps >= sh[i+1].ptCen().Z() && sh[i].ptCen().Z() - dEps <= sh[i+1].ptCen().Z()) {
			if (dXMax[i] + dEps >= dXMin[i+1] && dXMax[i] - dEps <= dXMin[i+1]){
				PLine pl0(vz);
				pl0.addVertex(sh[i].ptCen() + vx * 0.5 * sh[i].solidWidth() - vy * (0.5 * sh[i].solidLength() - dEdgeDist));
				pl0.addVertex(sh[i].ptCen() + vx * 0.5 * sh[i].solidWidth() + vy * (0.5 * sh[i].solidLength() - dEdgeDist));
				ElemNail elemNail(-1, pl0, dSpacing, nToolingIndex);
				el.addTool(elemNail);

				PLine pl1(vz);
				pl1.addVertex(sh[i].ptCen() + vx * (0.5 * sh[i].solidWidth() - U(20)));
				pl1.addVertex(sh[i].ptCen() + vx * (0.5 * sh[i].solidWidth() - U(10)),-.4);
				pl1.addVertex(sh[i].ptCen() + vx * (0.5 * sh[i].solidWidth() ),.4);
				pl1.addVertex(sh[i].ptCen() + vx * (0.5 * sh[i].solidWidth() + U(10)),-.4);
				pl1.addVertex(sh[i].ptCen() + vx * (0.5 * sh[i].solidWidth() + U(20)),.4);
				dp.draw(pl1);
			}
		}
	}



// on debug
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
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}





#End
#BeginThumbnail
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
.`4`%`!0`4`%`!0!__]D`
`

#End
