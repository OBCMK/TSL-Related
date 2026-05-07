#Version 7
#BeginDescription
Version 1.12   06.04.2006  mk@hsb-cad.com
   -removed hsbid for large split joists
Version 1.11   24.03.2006  hs@hsbcad.de
   -align the x-axis of beams
Version 1.10   11.01.2006   hs@hsbcad.de
   -minor revision (name different type of beams)
Version 1.9   09.01.2006   hs@hsbcad.de
   -minor revision
Version 1.8   06.01.2006   hs@hsbcad.de
   -minor revision
Version 1.7   05.01.2006   hs@hsbcad.de
   -get angled loadbearing wall (mode: wall)
Version 1.6   02.01.2006   hs@hsbcad.de
   -some improvement in beam array
Version 1.5   15.12.2005   hs@hsbcad.de
   -get angled beams
Version 1.4   12.12.2005   hs@hsbcad.de
   -make two plates on first and last beam
Version 1.3   02.12.2005   th@hsbcad.de
   - minor revision
Version 1.2   01.12.2005   hs@hsbcad.de
   -make rubberband during point selection
   -new text for prompt
Version 1.1   29.11.2005   hs@hsbcad.de
   -creating satellite for stretching the bridging, creating packers and alpine
    plates
   -master tsl for 'CH-Alpine Plate and Packing', needs this satellite tsl 
Version 1.0   23.11.2005   hs@hsbcad.de
   -tsl splits joists, adds Alpine plates and bridging












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
//setExecutionLoops(2);
//basics and props
U(1, "mm");

String sArMode[] = {T("Mid Span"), T("Wall")};
PropString sMode (0, sArMode, T("Mode"));
int nMode = sArMode.find(sMode);

double dArBmWidth[] = {U(38), U(44), U(72)};
PropDouble dBmWidthB (1, dArBmWidth, T("Width on B-Side"));

String sArNY[] = { T("No"), T("Yes")};
PropString sPack (1, sArNY, T("Create Packers"), 0);
int nPack = sArNY.find(sPack);

PropString sBridg (2, sArNY, T("Create Bridges"), 0);
int nBridg = sArNY.find(sBridg);

double dPLength = U(300);
double dPHeight = U(219);
double dArPWidth[] = {U(38), U(30)};
PropDouble dPWidth (4, dArPWidth, T("Width of Packer"));

//PropString sLargerSize (3, sArNY, T("Assign TSL 'Split Beam - Larger Size'"), 0);
int nLargerSize = 1;// = sArNY.find(sLargerSize);
//PropString sPacker (4, sArNY, T("Assign TSL to Packer"), 0);
int nPacker = 1;//sArNY.find(sPacker);
//PropString sBridging (5, sArNY, T("Assign TSL to Bridging"), 0);
int nBridging = 1;//sArNY.find(sBridging);

PropString sGrade(6,T(" "),T("Timber Grade"));

double dArPlateLength[] = {U(276), U(350)};
double dArPlateHeigth[] = {U(153), U(186)};
double dArPlateThick[] = {U(1), U(1)};
String sArPlateTag[] = {T("5153"), T("P186")};
String sArPlate[] = {T("276x153"), T("350x186")};
PropString sPlate (7, sArPlate, T("Alpine Plate"));
int nPlate = sArPlate.find(sPlate);

PropString sDimStyle (8, _DimStyles, T("Dimstyle"));
PropInt nColor (1,171,T("Color"));

//get data
if (_bOnInsert){
	_Pt0 = getPoint(T("Select first point"));

  	Point3d ptLast = _Pt0;
   PrPoint ssP2("\n" + T("Select second point"),ptLast); 
   if (ssP2.go()==_kOk && !_Map.hasInt("One Time")) { // do the actual query
      ptLast = ssP2.value(); // retrieve the selected point
      _PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		_Map.setInt("One Time", 1);
   }

	_PtG.setLength(1);
	
	PrEntity ssE(T("Select elements"), Element());
  	if (ssE.go()==_kOk) {
		Entity ents[0]; 
		ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			if (ents[i].bIsValid() && ents[i].typeName() == "Hsb_DbElement") 	
				_Element.append( (Element)ents[i]);
	}
	
	PrEntity ssE2(T("Select angled beams"), Beam());
	if (ssE2.go()==_kOk){
		Entity ents[0];
		ents = ssE2.set();
		for (int i = 0; i<ents.length(); i++)
			_Map.setEntity("bmAngle"+i, (Beam)ents[i]);	
	}	
	
	PrEntity ssE1(T("Select beams with no packers"), Beam());
	if (ssE1.go()==_kOk){
		Entity ents[0];
		ents = ssE1.set();
		for (int i = 0; i<ents.length(); i++)
			_Map.setEntity("bmDetail"+i, (Beam)ents[i]);	
	}
	
	if (_Element.length() < 1)
	eraseInstance();
	
	showDialog();
	
	for (int i = 0; i < _Element.length(); i++){//
	
		Element el = _Element[i];
	
		//CoordSys
		CoordSys cs = el.coordSys();
 	  	Point3d ptOrg = cs.ptOrg(); 
 	  	Vector3d vx = cs.vecX().normal(); vx.vis(ptOrg, 1);
  		Vector3d vy = cs.vecY().normal(); vy.vis(ptOrg, 3);
  	 	Vector3d vz = cs.vecZ().normal(); vz.vis(ptOrg, 150); 
	
		//Display
		Display dp(nColor);

		//projection of Line on Elementplane
		Plane pnElement (ptOrg, vz);
	
		Line lnpt0 (_Pt0, vz);
		Line lnpt1 (_PtG[0], vz);
		Point3d pt0, pt1;
		pt0 = lnpt0.intersect(pnElement, U(0)); pt0.vis(2);
		pt1 = lnpt1.intersect(pnElement, U(0)); pt1.vis(2);
		Vector3d vLine = pt1 - pt0;
		double dLineLength = vLine.length();
	
		int nMode = sArMode.find(sMode);
	
		//set pt1 rectangular to beams
		if (!nMode){
			pt1 = pt0 + vLine.dotProduct(vx) * vx;
			vLine = pt1 - pt0;
			dLineLength = vLine.length();
			_PtG[0] = pt1;
		}
	
		vLine = vLine.normal(); vLine.vis(pt0, 1);
	
		//get direction vectors
		Vector3d vBm;
		vBm = _ZW.crossProduct(vLine); vBm.vis(pt0, 3);

		//intersection body
		Point3d ptLineMid = pt0 + dLineLength/2 * vLine; ptLineMid.vis(1);
		Body bdLine (ptLineMid, vLine, vy, vz, dLineLength, U(2), U(1000), 0, 0, 0);

		//get relevant beams	
		Beam bm[] = el.beam();
		Beam bmRect[] = vx.filterBeamsPerpendicularSort(bm);
		
		Beam bmAngle[0];
		for (int t = 0; t < _Map.length(); t++){
			Entity ent;
			ent = _Map.getEntity("bmAngle"+t);
				if (ent.bIsValid())
				bmAngle.append((Beam)ent);
		}
		for (int o = 0; o < bmAngle.length(); o++){
			Element el1;
			el1 = bmAngle[o].element();
			if (el1 == el){
				bmRect.append(bmAngle[o]);
			}
		}
		
		Beam bmIntersect[] = bdLine.filterGenBeamsIntersect(bmRect);
		
	// now sort them
		Beam bmTmp;
		for (int i=0; i<bmIntersect.length(); i++) {
			for (int j=0; j<bmIntersect.length()-1; j++) {
				double dDist0 = vx.dotProduct(pt1 - bmIntersect[j].ptCen());
				double dDist1 = vx.dotProduct(pt1 - bmIntersect[j+1].ptCen());
				if (vx.dotProduct(vLine) < 0){
					if (dDist0  < dDist1 ) {
						bmTmp = bmIntersect[j+1];
						bmIntersect[j+1] = bmIntersect[j];
						bmIntersect[j] = bmTmp;
					}
				}
				if (vx.dotProduct(vLine) > 0){
					if (dDist0  > dDist1 ) {
						bmTmp = bmIntersect[j+1];
						bmIntersect[j+1] = bmIntersect[j];
						bmIntersect[j] = bmTmp;
					}
				}
  	 		}
		}	
		
		_Map.setInt("nBeams"+i, bmIntersect.length());
		
		for (int r = 0; r < bmIntersect.length(); r++){
		
			//get direction of beams fixed for splitting beams
			Vector3d vBmI = bmIntersect[r].vecX();
				
			Plane pn (pt0, vBm);
			Line ln (bmIntersect[r].ptCen(), vBmI);
			Point3d pt = ln.intersect(pn, U(0));
			
			//set beams in _Map for use after bOnInsert
			Beam bmSplit;
			bmSplit = bmIntersect[r].dbSplit(pt, pt);
			
			Beam bmSplit1, bmIntersect1;
			
			//set X-Direction of beams
			Vector3d vbmx = bmIntersect[r].vecX();
			if (vLine.dotProduct(vx) > 0){
				if (vbmx.dotProduct(vBm) < 0)	{
					bmSplit1 = bmIntersect[r];
					bmIntersect1 = bmSplit;
				}
				else{
					bmSplit1 = bmSplit;
					bmIntersect1 = bmIntersect[r];
				}
			}
			else{	
				if (vbmx.dotProduct(vBm) > 0)	{
					bmSplit1 = bmIntersect[r];
					bmIntersect1 = bmSplit;
				}
				else{
					bmSplit1 = bmSplit;
					bmIntersect1 = bmIntersect[r];
				}
			}
				
							
			_Map.setEntity("Split"+r+i, bmSplit1);
			_Map.setEntity("Intersect"+r+i, bmIntersect1);
			
			//change sides if beam-vectors are not codirectional to vBm
			if (vLine.dotProduct(vx) < 0)
				_Map.setInt("Change Sides", 1);
		}
	}
	
	return;
}// end boninsert

if (_Element.length() < 1)
	eraseInstance();  

for (int i = 0; i < _Element.length(); i++){//_Element.length()
	
	Element el = _Element[i];

	//CoordSys
	CoordSys cs = el.coordSys();
   	Point3d ptOrg = cs.ptOrg(); 
   	Vector3d vx = cs.vecX().normal(); vx.vis(ptOrg, 1);
   	Vector3d vy = cs.vecY().normal(); vy.vis(ptOrg, 3);
   	Vector3d vz = cs.vecZ().normal(); vz.vis(ptOrg, 150); 

	//projection of Line on Elementplane
	Plane pnElement (ptOrg, vz);
	
	Line lnpt0 (_Pt0, vz);
	Line lnpt1 (_PtG[0], vz);
	Point3d pt0, pt1;
	pt0 = lnpt0.intersect(pnElement, U(0)); pt0.vis(2);
	pt1 = lnpt1.intersect(pnElement, U(0)); pt1.vis(2);
	Vector3d vLine = pt1 - pt0;
	double dLineLength = vLine.length();
	
	//set pt1 rectangular to beams
	if (!nMode){
		pt1 = pt0 + vLine.dotProduct(vx) * vx;
		vLine = pt1 - pt0;
		dLineLength = vLine.length();
		_PtG[0] = pt1;
	}
	
	vLine = vLine.normal(); vLine.vis(pt0, 1);
	Line ln (pt0 - U(219)/2 * vz, vLine);
	
	//get direction vectors
	Vector3d vBm;
	vBm = _ZW.crossProduct(vLine);
	vBm.normal(); vBm.vis(pt0, 3);

	//Display
	Display dp(nColor);
	PLine plLine (pt0, pt1);
	dp.draw(plLine);
	String sR (T("A"));
	String sL (T("B"));
	Point3d ptLineMid = pt0 + dLineLength/2 * vLine;// ptLineMid.vis(1);
	dp.draw(sR, ptLineMid - vBm * U(100),vBm, -vLine, 0,0,_kModel);
	dp.draw(sL, ptLineMid + vBm * U(100), vBm, vLine, 0,0,_kModel);
	
	//get beams on each side of line
	Beam bmDetail[0];
	for (int t = 0; t < _Map.length(); t++){
		Entity ent;
		ent = _Map.getEntity("bmDetail"+t);
		if (ent.bIsValid())
			bmDetail.append((Beam)ent);
	}
	for (int z = 0; z < bmDetail.length(); z++)
		bmDetail[z].ptCen().vis(150);
	
	Beam bmInterRight[0];
	Beam bmInterLeft[0];
	Beam bmInterRight1[0];
	Beam bmInterLeft1[0];
	Beam bmRight[0];
	Beam bmLeft[0];
	int nBeam = _Map.getInt("nBeams"+i);
	for (int e = 0; e < nBeam; e++){
		Entity ent;
		ent = _Map.getEntity("Intersect"+e+i);
			if (ent.bIsValid()){
				bmInterRight.append((Beam)ent);
				bmRight.append((Beam)ent);
			}
		Entity ent1;
		ent1 = _Map.getEntity("Split"+e+i);
		if (ent1.bIsValid()){
			bmInterLeft.append((Beam)ent1);
			bmLeft.append((Beam)ent1);
		}
	}
	
	if (_Map.hasInt("Change Sides")){
		bmInterRight = bmLeft;
		bmInterLeft = bmRight;
	}
	
	if (!_Map.hasInt("Change Sides")){
		// now sort them
		Beam bmTmp;
		for (int i=0; i<bmInterLeft.length(); i++) {
			for (int j=0; j<bmInterLeft.length()-1; j++) {
				double dDist0 = vx.dotProduct(pt1 - bmInterLeft[j].ptCen());
				double dDist1 = vx.dotProduct(pt1 - bmInterLeft[j+1].ptCen());
				if (dDist0  < dDist1 ) {
					bmTmp = bmInterLeft[j+1];
					bmInterLeft[j+1] = bmInterLeft[j];
					bmInterLeft[j] = bmTmp;
				}
  	 		}
		}
		// now sort them
		Beam bmTmp1;
		for (int i=0; i<bmInterRight.length(); i++) {
			for (int j=0; j<bmInterRight.length()-1; j++) {
				double dDist0 = vx.dotProduct(pt1 - bmInterRight[j].ptCen());
				double dDist1 = vx.dotProduct(pt1 - bmInterRight[j+1].ptCen());
				if (dDist0  < dDist1 ) {
					bmTmp1 = bmInterRight[j+1];
					bmInterRight[j+1] = bmInterRight[j];
					bmInterRight[j] = bmTmp1;
				}
  	 		}
		}
	}
	
	Point3d ptLeft[0];
	if (!_Map.hasInt("Change Sides")){
		for (int z = 0; z < bmInterLeft.length(); z++){
			ptLeft.append(bmInterLeft[z].ptCen());
			bmInterLeft1.append(bmInterLeft[z]);
		}
	}
	else{
		for (int z = bmInterLeft.length() - 1; z >= 0; z--){
			ptLeft.append(bmInterLeft[z].ptCen());
			bmInterLeft1.append(bmInterLeft[z]);
		}
	}
	
	Point3d ptRight[0];
	if (!_Map.hasInt("Change Sides")){
		for (int z = 0; z < bmInterRight.length(); z++){
			ptRight.append(bmInterRight[z].ptCen());
			bmInterRight1.append(bmInterRight[z]);
		}
	}
	else{
		for (int z = bmInterRight.length() - 1; z >= 0; z--){
			ptRight.append(bmInterRight[z].ptCen());
			bmInterRight1.append(bmInterRight[z]);
		}
	} 
	for (int z = 0; z < ptLeft.length(); z++){
		ptLeft[z].vis(2);
		bmInterRight[z].vecX().vis(bmInterRight[z].ptCen(), 3);
	}
		
	Beam bmLarger[0];
	Beam bmPacker[0];
	double d1 = bmInterRight.length(); //reportNotice("\n Right" +d1);
	double d2 = bmInterLeft.length(); //reportNotice("\n Left" +d2);
	
	Plane pnCut (pt0, vBm);
	
	//name the different type of beams
	String sBeam[0];
	
	//reportNotice("\ncontrol ");
	for (int z = 0; z < bmInterLeft1.length(); z++){
		int n = 0;
		if (nMode){
			for (int t = 0; t < bmDetail.length(); t++){
				double d1 = (bmInterLeft1[z].ptCen() - pt0).dotProduct(vx); bmInterLeft1[z].ptCen().vis(1);
				if (d1 < 0)
					d1 = - d1;
				double d2= (bmDetail[t].ptCen() - pt0).dotProduct(vx); bmDetail[t].ptCen().vis(3);
				if (d2 < 0)
					d2 = -d2;
				double ds = -d1 + d2;
				if (ds < 0) 
					ds = -ds;
				double dt = (bmInterLeft1[z].dD(vx)/2 - bmDetail[t].dD(vx)/2);
				if (ds <= dt + 0.1){
					sBeam.append("Detail"+z);
					n = 1;
				}
			}
			if (n == 0){
				bmLarger.append(bmInterLeft1[z]);
				sBeam.append("Large"+z);
			}
		}
		else{
			sBeam.append("Normal"+z);
		}
	}
	//for(int u=0; u<bmInterLeft1.length(); u++)
	//	reportNotice("\n" + sBeam[u]);
	
	//find out if scriptis on second Execution Loop
	//int nLoop = bLastExecutionLoop();
		
	//loop over all beams and create Large beams, packers, bridging and satellite tsl for hardware and to stretch the bridging
	if (bmInterLeft1.length() > 0){
		
		for (int z = 0; z < bmInterLeft1.length(); z++){ 
			
			//for the first beam
			if (z == 0){
				
				Map mapTSL;
				
				//Large beams
				if (sBeam[z] == "Large"+z){
					Vector3d vbmLargey = bmInterLeft1[z].vecY();
					if(vbmLargey.dotProduct(vLine) < 0)
						vbmLargey = - bmInterLeft1[z].vecY();
					double dDelta = dBmWidthB - bmInterLeft1[z].dD(vbmLargey);
					Vector3d vTrans = dDelta * 0.5 * vbmLargey.normal();
					mapTSL.setEntity("Large"+z, bmInterLeft1[z]);
					bmInterLeft1[z].setD(vbmLargey, dBmWidthB);
					bmInterLeft1[z].transformBy(vTrans);
				
					//Packer
					if (nPack){
						mapTSL.setInt("nPack"+z, nPack);
						if (nPacker){
							mapTSL.setInt("nPacker"+z, nPacker);
						}
					}
				}
				
				else{
					mapTSL.setEntity("Normal"+z, bmInterLeft1[z]);
				}
				
				if (nLargerSize){
					bmInterLeft1[z].setColor(32);
					//bmInterLeft1[z].setHsbId(53340);
					bmInterLeft1[z].setGrade(sGrade);
				}
				
				//Bridging
				if (nBridg && bmInterLeft1.length() > 1){
						
					//get insertion point
					Line ln (bmInterLeft1[z].ptCen(), bmInterLeft1[z].vecX());
					Point3d ptBridges1 = ln.intersect(pnCut, U(0));
					Point3d ptBridges = ptBridges1 + (U(2) + bmInterLeft1[z].dD(vLine)/2 + dPWidth) * vLine;
					if (!_Map.hasInt("Bridges1"+i+z)){
						double dMove = (pt0 - bmInterLeft1[z].ptCen()).dotProduct(vBm);
						Beam bmBridges1;
						bmBridges1.dbCreate(ptBridges, vLine.normal(), vy, vz, U(1), U(38), U(219), 0, 0, 0);
						_Map.setEntity("Bridges"+i+z, bmBridges1);
					}
					_Map.setInt("Bridges1"+i+z, 1);
					
					Entity ent;
					ent = _Map.getEntity("Bridges"+i+z);
					Beam bmBridges = ((Beam)ent);
					if (nBridging){
						bmBridges.setColor(55);
						bmBridges.setHsbId(53335);
						bmBridges.setGrade(sGrade);
					}
					bmBridges.assignToElementGroup(el, TRUE, 0, 'Z');	
					bmBridges.stretchDynamicTo(bmInterLeft1[z + 1]);
					bmBridges.stretchDynamicTo(bmInterLeft1[z]);
					mapTSL.setEntity("Bridging"+z, bmBridges);
					
				}
				
				//Create satellite
				if (!_Map.hasInt("CH-Alpine Plate1"+z+i)){
								
				// declare tsl props
				TslInst tsl;
				Vector3d vecUcsX = _XW;
				Vector3d vecUcsY = _YW;
		
				Entity lstElements[0];
				Beam lstBeams[1];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];

				lstPropString.append(sPlate);
				lstPropString.append(sDimStyle);
				lstPropString.append(sGrade);
				lstPropDouble.append(dPWidth);
				lstPropInt.append(nColor);
				lstBeams[0] = bmInterRight1[z];
				lstElements.append(el);
				
				Vector3d vbmInterRight1;
				vbmInterRight1 = bmInterRight1[z].vecX();
				if(vbmInterRight1.dotProduct(vy) < 0)
					vbmInterRight1 = -bmInterRight1[z].vecX();
					
				if (!_Map.hasInt("Change Sides")){
					lstPoints.append(bmInterRight1[z].ptCen() + bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				else{
					lstPoints.append(bmInterRight1[z].ptCen() - bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}

				
				tsl.dbCreate("CH-Alpine Plate and Packing", vBm, vLine, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
				
				if (_Map.hasInt("Change Sides"))
					mapTSL.setInt("Change Sides", 1);
				mapTSL.setVector3d("vDir", vLine);
				mapTSL.setString("First Beam"+z, "First Beam");
				mapTSL.setInt("z", z);
				mapTSL.setInt("nMode", nMode);
				mapTSL.setString("Type", sBeam[z]);// reportNotice("\nfirst " + sBeam[z]);
				tsl.setMap(mapTSL); // transfer the map to the newly created one
				_Map.setInt("CH-Alpine Plate1"+z+i, 1);	
				}
			}
			
			//for the last beam	
			else if (z == bmInterLeft1.length() - 1){
				
				Map mapTSL;
				
				//Large beams
				if (sBeam[z] == "Large"+z){
					Vector3d vbmLargey = bmInterLeft1[z].vecY();
					if(vbmLargey.dotProduct(vLine) < 0)
						vbmLargey = - bmInterLeft1[z].vecY();
					double dDelta = dBmWidthB - bmInterLeft1[z].dD(vbmLargey);
					Vector3d vTrans = dDelta * 0.5 * vbmLargey.normal();
					mapTSL.setEntity("Large"+z, bmInterLeft1[z]);
					bmInterLeft1[z].setD(vbmLargey, dBmWidthB);
					bmInterLeft1[z].transformBy(vTrans);
				
					//Packer
					if (nPack){
						mapTSL.setInt("nPack"+z, nPack);
						if (nPacker){
							mapTSL.setInt("nPacker"+z, nPacker);
						}
					}
				}
				
				else{	
					mapTSL.setEntity("Normal"+z, bmInterLeft1[z]);
				}
				
				if (nLargerSize){
					bmInterLeft1[z].setColor(32);
					//bmInterLeft1[z].setHsbId(53340);
					bmInterLeft1[z].setGrade(sGrade);
				}
				
				//Bridging
				if (nBridg){
					Entity ent;
					ent = _Map.getEntity("Bridges"+i+(z-1));
					mapTSL.setEntity("Bridging"+z, ent);

				}
					
				//Create satellite
				if (!_Map.hasInt("CH-Alpine Plate2"+z+i)){
								
				// declare tsl props
				TslInst tsl;
				Vector3d vecUcsX = _XW;
				Vector3d vecUcsY = _YW;
		
				Entity lstElements[0];
				Beam lstBeams[1];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];

				lstPropString.append(sPlate);
				lstPropString.append(sDimStyle);
				lstPropString.append(sGrade);
				lstPropDouble.append(dPWidth);
				lstPropInt.append(nColor);
				lstBeams[0] = bmInterRight1[z];
				lstElements.append(el);
				
				Vector3d vbmInterRight1;
				vbmInterRight1 = bmInterRight1[z].vecX();
				if(vbmInterRight1.dotProduct(vy) < 0)
					vbmInterRight1 = -bmInterRight1[z].vecX();
					
				if (!_Map.hasInt("Change Sides")){
					lstPoints.append(bmInterRight1[z].ptCen() + bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				else{
					lstPoints.append(bmInterRight1[z].ptCen() - bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				
				tsl.dbCreate("CH-Alpine Plate and Packing", vBm, vLine, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
				
					
				if (_Map.hasInt("Change Sides"))
					mapTSL.setInt("Change Sides", 1);
				mapTSL.setVector3d("vDir", -vLine);
				mapTSL.setString("Last Beam"+z, "Last Beam");
				mapTSL.setInt("z", z);
				mapTSL.setString("Type", sBeam[z]);//reportNotice("\nlast " + sBeam[z]);
				mapTSL.setInt("nMode", nMode);
				tsl.setMap(mapTSL); // transfer the map to the newly created one
				
				_Map.setInt("CH-Alpine Plate2"+z+i, 1);
				}
			}
		
			//all beams except first and last one
			if (z > 0 && z < bmInterLeft1.length() - 1){
				
				Map mapTSL;
				
				//satellite on first side of beam
				
				//Large beams
				if (sBeam[z] == "Large"+z){
					Vector3d vbmLargey = bmInterLeft1[z].vecY();
					if(vbmLargey.dotProduct(vLine) < 0)
						vbmLargey = - bmInterLeft1[z].vecY();
					double dDelta = dBmWidthB - bmInterLeft1[z].dD(vbmLargey);
					Vector3d vTrans = dDelta * 0.5 * vbmLargey.normal();
					mapTSL.setEntity("Large"+z, bmInterLeft1[z]);
					bmInterLeft1[z].setD(vbmLargey, dBmWidthB);
					bmInterLeft1[z].transformBy(vTrans);
				}
				
				else{
					mapTSL.setEntity("Normal"+z, bmInterLeft1[z]);
				}
				if (nLargerSize){
					bmInterLeft1[z].setColor(32);
					//bmInterLeft1[z].setHsbId(53340);
					bmInterLeft1[z].setGrade(sGrade);
				}
				
				//Bridging
				if (nBridg){
					Entity ent;
					ent = _Map.getEntity("Bridges"+i+(z-1));
					mapTSL.setEntity("Bridging"+z, ent);	
				}
				
				//Create satellite
				if (!_Map.hasInt("CH-Alpine Plate3"+z+i)){
								
				// declare tsl props
				TslInst tsl;
				Vector3d vecUcsX = _XW;
				Vector3d vecUcsY = _YW;
		
				Entity lstElements[0];
				Beam lstBeams[1];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];

				lstPropString.append(sPlate);
				lstPropString.append(sDimStyle);
				lstPropString.append(sGrade);
				lstPropDouble.append(dPWidth);
				lstPropInt.append(nColor);
				lstBeams[0] = bmInterRight1[z];
				lstElements.append(el);
				
				Vector3d vbmInterRight1;
				vbmInterRight1 = bmInterRight1[z].vecX();
				if(vbmInterRight1.dotProduct(vy) < 0)
					vbmInterRight1 = -bmInterRight1[z].vecX();
					
				if (!_Map.hasInt("Change Sides")){
					lstPoints.append(bmInterRight1[z].ptCen() + bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				else{
					lstPoints.append(bmInterRight1[z].ptCen() - bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
	
				tsl.dbCreate("CH-Alpine Plate and Packing", -vBm, vLine, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);	
				
				if (_Map.hasInt("Change Sides"))
					mapTSL.setInt("Change Sides", 1);
				mapTSL.setVector3d("vDir", -vLine);
				mapTSL.setInt("z", z);
				mapTSL.setString("Type", sBeam[z]);//reportNotice("\nfirstside " + sBeam[z]);
				mapTSL.setInt("nMode", nMode);
				mapTSL.setString("First Side"+z, "First Side");
				tsl.setMap(mapTSL); // transfer the map to the newly created one
				
				_Map.setInt("CH-Alpine Plate3"+z+i, 1);
				}
				
				//satellite on second side of beam
				
				Map mapTSL1;
				
				//Large beams
				if (sBeam[z] == "Large"+z){
					Vector3d vbmLargey = bmInterLeft1[z].vecY();
					if(vbmLargey.dotProduct(vLine) < 0)
						vbmLargey = - bmInterLeft1[z].vecY();
					double dDelta = dBmWidthB - bmInterLeft1[z].dD(vbmLargey);
					Vector3d vTrans = dDelta * 0.5 * vbmLargey.normal();
					mapTSL1.setEntity("Large"+z, bmInterLeft1[z]);
					bmInterLeft1[z].setD(vbmLargey, dBmWidthB);
					bmInterLeft1[z].transformBy(vTrans);
					
					//Packer
					if (nPack){
						mapTSL1.setInt("nPack"+z, nPack);
						if (nPacker){
							mapTSL1.setInt("nPacker"+z, nPacker);
						}
					}
				}
				
				else{
					mapTSL1.setEntity("Normal"+z, bmInterLeft1[z]);
				}
				
				if (nLargerSize){
				 	bmInterLeft1[z].setColor(32);
					//bmInterLeft1[z].setHsbId(53340);
					bmInterLeft1[z].setGrade(sGrade);
				}
				
				//Bridging
				if (nBridg){
						
					//get insertion point
					Line ln (bmInterLeft1[z].ptCen(), bmInterLeft1[z].vecX());
					Point3d ptBridges1 = ln.intersect(pnCut, U(0));
					Point3d ptBridges = ptBridges1 + (U(2) + bmInterLeft1[z].dD(vLine)/2 + dPWidth) * vLine;
					if (!_Map.hasInt("Bridges1"+i+z)){
						double dMove = (pt0 - bmInterLeft1[z].ptCen()).dotProduct(vBm);
						Beam bmBridges1;
						bmBridges1.dbCreate(ptBridges, vLine.normal(), vy, vz, U(1), U(38), U(219), 0, 0, 0);
						_Map.setEntity("Bridges"+i+z, bmBridges1);
					}
					_Map.setInt("Bridges1"+i+z, 1);
					
					Entity ent;
					ent = _Map.getEntity("Bridges"+i+z);
					Beam bmBridges = ((Beam)ent);
					if (nBridging){
						bmBridges.setColor(55);
						bmBridges.setHsbId(53335);
						bmBridges.setGrade(sGrade);
					}
					bmBridges.assignToElementGroup(el, TRUE, 0, 'Z');
					bmBridges.stretchDynamicTo(bmInterLeft1[z + 1]);
					bmBridges.stretchDynamicTo(bmInterLeft1[z]);	
					mapTSL1.setEntity("Bridging"+z, bmBridges);
				}
				
				//Create satellite
				if (!_Map.hasInt("CH-Alpine Plate4"+z+i)){
								
				// declare tsl props
				TslInst tsl1;
				Vector3d vecUcsX1 = _XW;
				Vector3d vecUcsY1 = _YW;
		
				Entity lstElements1[0];
				Beam lstBeams1[1];
				Point3d lstPoints1[0];
				int lstPropInt1[0];
				double lstPropDouble1[0];
				String lstPropString1[0];
	
				lstPropString1.append(sPlate);
				lstPropString1.append(sDimStyle);
				lstPropString1.append(sGrade);
				lstPropDouble1.append(dPWidth);
				lstPropInt1.append(nColor);
				lstBeams1[0] = bmInterRight1[z];
				lstElements1.append(el);
				
				Vector3d vbmInterRight1;
				vbmInterRight1 = bmInterRight1[z].vecX();
				if(vbmInterRight1.dotProduct(vy) < 0)
					vbmInterRight1 = -bmInterRight1[z].vecX();
					
				if (!_Map.hasInt("Change Sides")){
					lstPoints1.append(bmInterRight1[z].ptCen() + bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				else{
					lstPoints1.append(bmInterRight1[z].ptCen() - bmInterRight1[z].solidLength()/2 * vbmInterRight1 );
				}
				
				tsl1.dbCreate("CH-Alpine Plate and Packing", -vBm, vLine, lstBeams1, lstElements1, lstPoints1, lstPropInt1, lstPropDouble1, lstPropString1);	
				
				if (_Map.hasInt("Change Sides"))
					mapTSL1.setInt("Change Sides", 1);
				mapTSL1.setVector3d("vDir", vLine);
				mapTSL1.setInt("z", z);
				mapTSL1.setString("Type", sBeam[z]);//reportNotice("\n second side " + sBeam[z]);
				mapTSL1.setInt("nMode", nMode);
				mapTSL1.setString("Second Side"+z, "Second Side");
				tsl1.setMap(mapTSL1); // transfer the map to the newly created one
				
				_Map.setInt("CH-Alpine Plate4"+z+i, 1);
				}
				
			}
		}
	}
	//Assign
	assignToElementGroup(el, TRUE, 0, 'E');
		
	if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[] = el.beam();
		Sheet shDebug[0];
		//shDebug = el.sheet(1);

		dpDebug.color(40);
		//for (int i = 0; i < shDebug .length(); i++){
		//	Body bdDebug = shDebug [i].realBody();
		//	dpDebug.draw(bdDebug);
		//}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
	}
	
	sPlate.setReadOnly(TRUE);
	sMode.setReadOnly(TRUE);
	sBridg.setReadOnly(TRUE);
	sPack.setReadOnly(TRUE);
	dPWidth.setReadOnly(TRUE);
	if (!nMode)
		dBmWidthB.setReadOnly(TRUE);
	if (!nPack)
		dBmWidthB.setReadOnly(TRUE);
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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P`JSF"@:=G<97.=H4`%`!0`
M4`(U-"8L?>K@8U>@^M#`*`"@`H`#TJ9;%P=I(96)UA0`4`%`!0`UNM-"'ITK
M2&QSU=QU69!0`4`%`"-TJ)[&M+XAM9'2%`!0`4`%`#3UIB)%^Z*VCL<LU:3%
MID!0`4`%`"-6<S>CU&UF;A0`4`%`!0`RF23#D5LCD:L[!3$%`!0-.SN,KG.T
M*`"@`H`*`$:FA,%H8#:!$J_=%;+8Y9JTF+3)"@`H`*`"@!AZU@]SLB[I!2*"
M@`H`*`$;I0A`GWJN.YG47NDE:G,%`!0`4`%`UH,KG.P*!A0`4`%`"-30F+'U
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
3"25H<X4`%`"-6<S>CU&UF;C_V7K6
`













#End
