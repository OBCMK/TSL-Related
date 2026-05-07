#Version 7
#BeginDescription
Version 1.3   14.06.2006   hs@hsbcad.de
   -minor revision
Version 1.2   14.02.2006   hs@hsbcad.de
   -show in dialog: longest beam length, length piece 1
Version 1.1  08.02.2006   hs@hsbcad.de
   -input a length or input a line for splitting rafters
   -bigger selection of plates
Version 1.0   20.01.2006   hs@hsbcad.de
   -split rafters and assign plates to joint
   -you need satellite tsl 'CH-Alpine Plate' for this master tsl




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//setExecutionLoops(2);
//basics and props
U(1, "mm");

String sArNY[] = { T("No"), T("Yes")};

PropString sInput(0, sArNY, T("Set Length by drawing line"), 0);

PropString sGrade(1,T(" "),T("Timber Grade"));

double dArPlateLength[] = {U(276), U(350), U(368), U(322), U(322), U(350), U(350), U(250), U(200), U(200), U(150)};
double dArPlateHeight[] = {U(153), U(186), U(81), U(117), U(189), U(158), U(132), U(158), U(80), U(132), U(67)};
double dArPlateThick[] = {U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1)};
String sArPlateTag[] = {T("5153"), T("P186"), T("7081"), T("6117"), T("6189"), T("158/350"), T("132/350"), T("K158"), T("H80"), T("H132"), T("F67")};
String sArPlate[] = {T("276x153"), T("350x186"), T("368x81"), T("322x117"), T("322x189"), T("350x158"), T("350x132"), T("250x158"), T("200x80"), T("200x132"), T("150x67")};
PropString sPlate (2, sArPlate, T("Alpine Plate"));
int nPlate = sArPlate.find(sPlate);

PropString sDimStyle (3, _DimStyles, T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

// bOnInsert
if (_bOnInsert){
	
	PrEntity ssE(T("Select rafters"), Beam());
	if (ssE.go()==_kOk){
		Entity ents[0];
		ents = ssE.set();
		for (int i = 0; i<ents.length(); i++)
			_Map.setEntity("bmRafter"+i, (Beam)ents[i]);	
	}
	
	Beam bmRafter[0];
	for (int t = 0; t < _Map.length(); t++){
		Entity ent;
		ent = _Map.getEntity("bmRafter"+t);
		if (ent.bIsValid())
			bmRafter.append((Beam)ent);
	}
	
	if (bmRafter.length() < 1){
		reportNotice("\n No rafters selected");
		eraseInstance();
	}
	
	double dLength = U(0);
	for (int i = 0; i < bmRafter.length(); i++){
		if (bmRafter[i].solidLength() > dLength)
			dLength = bmRafter[i].solidLength();
	}
	
	PropDouble dLenLongest (0, dLength, T("Longest Beam Length"));
	
	double dLength1 = U(0);
	PropDouble dLen (1, dLength1, T("Length Piece 1"));
	_Map.setDouble("dLen", dLength1);
	
	int nh = 0;
	
	showDialog();
	
	int nInput = sArNY.find(sInput);
	
	//double dLength2 = dLength - dLen;	
	//reportNotice ("\n Length Piece 2: " + dLength2);
	
	if (nInput){													//if customer wants to select two points to define the cut position
	
		_Pt0 = getPoint(T("Select first point"));

  		Point3d ptLast = _Pt0;
  		PrPoint ssP2("\n" + T("Select second point"),ptLast); 
 		 if (ssP2.go()==_kOk && !_Map.hasInt("One Time")) { // do the actual query
  	    		ptLast = ssP2.value(); // retrieve the selected point
     	 		_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
			_Map.setInt("One Time", 1);
   		}

		_PtG.setLength(1);
		
		//get vectors
		Vector3d vx, vy, vz;
		vx = bmRafter[0].vecX(); 
		if (vx.dotProduct(_ZW) < 0)
			vx = -vx;
		vx.vis(bmRafter[0].ptCen(), 1);

		vz = bmRafter[0].vecZ();
		if (vz.dotProduct(_ZW) < 0)
			vz = -vz;
		vz.vis(bmRafter[0].ptCen(), 3);

		vy = vx.crossProduct(vz);
		vy.vis(bmRafter[0].ptCen(), 150);	

		//get beam section
		double dH = bmRafter[0].dD(vz);
		double dW = bmRafter[0].dD(vy);

		//projection of Line on roof plane
		Plane pnRoof (bmRafter[0].ptCen() + dH/2 * vz, vz);

		Line lnpt0 (_Pt0, _ZW);
		Line lnpt1 (_PtG[0], _ZW);
		Point3d pt0, pt1;
		pt0 = lnpt0.intersect(pnRoof, U(0)); pt0.vis(2);
		pt1 = lnpt1.intersect(pnRoof, U(0)); pt1.vis(2);
		Vector3d vLine = pt1 - pt0;
		double dLineLength = vLine.length();
	
		vLine = vLine.normal(); vLine.vis(pt0, 1);
		Line ln (pt0 - dH/2 * vz, vLine);
	
		//get direction vectors
		Vector3d vBm;
		vBm = vz.crossProduct(vLine);
		if (vBm.dotProduct(_ZU) < 0)
			vBm = -vBm;
		vBm.normal(); vBm.vis(pt0, 2);
	
		//intersection body
		Point3d ptLineMid = pt0 + dLineLength/2 * vLine; ptLineMid.vis(1);
		Body bdLine (ptLineMid, vLine, vBm, vz, dLineLength, U(2), U(1000), 0, 0, 0);
	
		Beam bmIntersect[] = bdLine.filterGenBeamsIntersect(bmRafter);
	
		_Map.setInt("nBeams", bmIntersect.length());
	
		for (int r = 0; r < bmIntersect.length(); r++){
		
			//get direction of beams fixed for splitting beams
			Vector3d vBmI = bmIntersect[r].vecX();
			if (vBmI.dotProduct(_ZU) < 0)
				vBmI = -vBmI;
				
			Plane pn (pt0, vBm);
			Line ln (bmIntersect[r].ptCen(), vBmI);
			Point3d ptCut = ln.intersect(pn, U(0));
			_Map.setPoint3d("ptCut"+r, ptCut);
			
			//set beams in _Map for use after bOnInsert
			Beam bmSplit;
			bmSplit = bmIntersect[r].dbSplit(ptCut, ptCut);
			_Map.setEntity("Split"+r, bmSplit);
			_Map.setEntity("Intersect"+r, bmIntersect[r]);
		}
	}
	
	else{																	//if customer wants to define the cut position by inputting a length
		Beam bmIntersect[0];
		for (int e = 0; e < bmRafter.length(); e++){
			bmIntersect.append(bmRafter[e]);
		}
		
		_Map.setInt("nBeams", bmIntersect.length());
		
		for (int r = 0; r < bmIntersect.length(); r++){
			
			//get direction of beams fixed for splitting beams
			Vector3d vBmI = bmIntersect[r].vecX();
			if (vBmI.dotProduct(_ZU) < 0)
				vBmI = -vBmI;
			
			Point3d ptCut = bmIntersect[r].ptCen() - (bmIntersect[r].solidLength()/2 - dLen) * vBmI;
			_Map.setPoint3d("ptCut"+r, ptCut);
			
			//set beams in _Map for use after bOnInsert
			Beam bmSplit;
			bmSplit = bmIntersect[r].dbSplit(ptCut, ptCut);
			_Map.setEntity("Split"+r, bmSplit);
			_Map.setEntity("Intersect"+r, bmIntersect[r]);
		}
		
	}
}

int nInput = sArNY.find(sInput);

//get beams
Beam bmRafter[0];
for (int t = 0; t < _Map.length(); t++){
	Entity ent;
	ent = _Map.getEntity("bmRafter"+t);
		if (ent.bIsValid())
		bmRafter.append((Beam)ent);
}

//get vectors
Vector3d vx, vy, vz;
vx = bmRafter[0].vecX(); 
if (vx.dotProduct(_ZW) < 0)
	vx = -vx;
vx.vis(bmRafter[0].ptCen(), 1);

vz = bmRafter[0].vecZ();
if (vz.dotProduct(_ZW) < 0)
	vz = -vz;
vz.vis(bmRafter[0].ptCen(), 3);

vy = vx.crossProduct(vz);
vy.vis(bmRafter[0].ptCen(), 150);

//get beam section
double dH = bmRafter[0].dD(vz);
double dW = bmRafter[0].dD(vy);

//projection of Line on roof plane
Plane pnRoof (bmRafter[0].ptCen() + dH/2 * vz, vz);

Vector3d vBm, vLine;

if (nInput){

	Line lnpt0 (_Pt0, _ZW);
	Line lnpt1 (_PtG[0], _ZW);
	Point3d pt0, pt1;
	pt0 = lnpt0.intersect(pnRoof, U(0)); pt0.vis(2);
	pt1 = lnpt1.intersect(pnRoof, U(0)); pt1.vis(2);
	vLine = pt1 - pt0;
	double dLineLength = vLine.length();
	
	vLine = vLine.normal(); vLine.vis(pt0, 1);
	Line ln (pt0 - dH/2 * vz, vLine);

	//get direction vectors
	vBm = vz.crossProduct(vLine);
	if (vBm.dotProduct(_ZU) < 0)
		vBm = -vBm;
	vBm.normal(); vBm.vis(pt0, 2);

	//intersection body
	Point3d ptLineMid = pt0 + dLineLength/2 * vLine; ptLineMid.vis(1);
	Body bdLine (ptLineMid, vLine, vBm, vz, dLineLength, U(2), U(1000), 0, 0, 0);

	//Display
	Display dp(nColor);
	PLine plLine (pt0, pt1);
	dp.draw(plLine);
	//dp.draw(bdLine);
}
else{
	vBm = bmRafter[0].vecX();
	if (vBm.dotProduct(_ZU) < 0)
		vBm = -vBm;
	
	vLine = vBm.crossProduct(_ZU);
	
	Display dp(nColor);
	Point3d pt5 = bmRafter[0].ptCen() + vLine * U(400);
	PLine plLine (bmRafter[0].ptCen(), pt5);
	//dp.draw(plLine);
}

Beam bmRight[0];
Beam bmLeft[0];
int nBeam = _Map.getInt("nBeams");
for (int e = 0; e < nBeam; e++){
	Entity ent;
	ent = _Map.getEntity("Intersect"+e);
		if (ent.bIsValid()){
			bmRight.append((Beam)ent);
		}
	Entity ent1;
	ent1 = _Map.getEntity("Split"+e);
	if (ent1.bIsValid()){
		bmLeft.append((Beam)ent1);
	}
}


// loop over all beams and create satellite tsl for hardware
if (bmLeft.length() > 0){
		
	for (int z = 0; z < bmLeft.length(); z++){
		
		//Create satellite right side
		if (!_Map.hasInt("CH-Alpine Plate1"+z)){	
			
			Map mapTSL;
			
			mapTSL.setInt("nRight", 1);
			mapTSL.setInt("nPlate", nPlate);
			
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
			lstPropInt.append(nColor);
			lstBeams[0] = bmRight[z];
			//lstPoints.append(bmRight[z].ptCen() + bmRight[z].solidLength()/2 * vx);
			Point3d ptCut = _Map.getPoint3d("ptCut"+z);
			lstPoints.append(ptCut);

			tsl.dbCreate("CH-Alpine Plate", vBm, vLine, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			
			tsl.setMap(mapTSL); // transfer the map to the newly created one
			
			_Map.setInt("CH-Alpine Plate1"+z, 1);	
		}	
		
		//Create satellite left side
		if (!_Map.hasInt("CH-Alpine Plate2"+z)){	
			
			Map mapTSL;
			
			mapTSL.setInt("nPlate", nPlate);
			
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
			lstPropInt.append(nColor);
			lstBeams[0] = bmRight[z];
			//lstPoints.append(bmRight[z].ptCen() + bmRight[z].solidLength()/2 * vx);
			Point3d ptCut = _Map.getPoint3d("ptCut"+z);
			lstPoints.append(ptCut);
			
			tsl.dbCreate("CH-Alpine Plate", vBm, vLine, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			
			tsl.setMap(mapTSL); // transfer the map to the newly created one
			
			_Map.setInt("CH-Alpine Plate2"+z, 1);	
		}
	}
}
sPlate.setReadOnly(TRUE);

//eraseInstance();

if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		for (int i = 0; i < bmRight.length(); i++){
			bmDebug.append(bmRight[i]);
			bmDebug.append(bmLeft[i]);			
		}
		for (int i = 0; i < bmRafter.length(); i++){
			bmDebug.append(bmRafter[i]);		
		}

		dpDebug.color(40);

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`$BQ,>O`J7)%*+'[0A&!QZU-[CM8A(P2/2M"``+'
M`HO8"9$"\]_6LV[EI6'4AA0`H%`"X%(8'&/2@!M,0H-``PR,4(9%5$!0`H!/
M2@8X*!UYI7"PM(84`-9PM-*XFR(L3[`=*NQ-R5&W+GOWJ&K%)W'4ACA0,@E3
M:<CH:N+N1)6(ZHD*`"@`H`*`"@`H`?&VT\]#2:N-.Q-698`XH`5E##!H3L-J
MY6(*D@]JU,A*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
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
+H`*`"@`H`*``_]FQ
`




#End
