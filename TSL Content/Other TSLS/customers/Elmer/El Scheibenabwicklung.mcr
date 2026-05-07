#Version 7
#BeginDescription
Version 1.4   29.11.2005   hs@hsbcad.de
   -nur noch 1 Bemassungskette pro Sheet und Richtung
   -Vektoren durch zweiten Auswahlpunkt in bOnInsert gefestigt
Verison 1.3   25.11.2005   hs@hsbcad.de
   -Bemassung bzw. Grippoints nach rechts oben verschoben
Version 1.2   11.11.2005   hs@hsbcad.de
   -Flächenberechnung wurde um Dezimalstelle korrigiert
Version 1.1   11.11.2005   hs@hsbcad.de
   -die Vektoren zum Transformieren des cs sind neu ausgerichtet (vy => Richtung _ZW)
Version 1.0   09.11.2005   hs@hsbcad.de
   -Auswahl in der Draufsicht und anschließende Abwicklung von Scheiben(Platten)
   -automatische Bemassung der abgewickelten Platten








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// props
U (1, "mm");

PropInt nColor (0,3,T("Color"));

String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
PropString sDisplayModeDelta(0,sArDisplayMode,T("Display mode") + " " + T("Delta"));
PropString sDisplayModeChain(1,sArDisplayMode,T("Display mode") + " " + T("Chain"));	

PropString sDimStyle(2,_DimStyles,T("Dimstyle"));
//PropInt nColorDimStyle (1,171,T("Color") + " " + T("Dimstyle"));

String sArDisplayArea[] = {T("Yes"), T("No")};
PropString sDisplayArea (3, sArDisplayArea, T("m², lfm ausblenden"), 0);

//restrict color index
if (nColor > 255 || nColor < -1) nColor.set(171);

// some ints on dim props			
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	

// _bOnInsert
if (_bOnInsert){
  	PrEntity ssE(T("Select sheets"), Sheet());
  	if (ssE.go() == _kOk && _Sheet.length()<4) {
		Entity ents[0];
		ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
		_Sheet.append((Sheet)ents[i]);
	}
	
	Point3d ptPtG[0];
	ptPtG.append(getPoint(T("Select point for inner side"))); 
	_Map.setPoint3d("Point3d", ptPtG[0]);
	
	_Pt0 = getPoint(T("Select point for shop drawing"));
		
	showDialog();
		
	return;
}

//get PLine of Sheets
PLine plSheet[0];
for (int i = 0; i < _Sheet.length(); i++){
	plSheet.append(_Sheet[i].plEnvelope()); 
}

//get points for transformation
Point3d ptSheet[0];
ptSheet.append(plSheet[0].vertexPoints(true)); 
ptSheet[0].vis(1);
ptSheet[1].vis(2);
ptSheet[2].vis(3);

//get vectors for coordsys

Point3d ptPtg = _Map.getPoint3d("Point3d");

Vector3d vx,vy,vz,vx1,vy1,vz1;
vx = ptSheet[0]-ptSheet[1];
vy = ptSheet[2]-ptSheet[1];
double ddddd = vy.dotProduct(_ZW);
if (!vy.dotProduct(_ZW) <= 0){
	vx = ptSheet[2]-ptSheet[1];
	vy = ptSheet[0]-ptSheet[1];
}
 ddddd = vy.dotProduct(_ZW);
vz = vx.crossProduct(vy);

if (vz.dotProduct(ptPtg - ptSheet[0]) < 0)
	vx = -vx;

vz = vx.crossProduct(vy);

vx.normalize();
vy.normalize();
vz.normalize();
vx1 = _XW;
vy1 = _YW;
vz1 = _ZW;
vx.vis(ptSheet[0], 1);
vy.vis(ptSheet[0], 3);

CoordSys cs;
cs.setToAlignCoordSys(ptSheet[0],vx,vy,vz,_Pt0,-vx1,vy1,vz1);


//display
Display dp(nColor);


//get outershape of plines and the corner point (right and up)
PlaneProfile pp;
for (int i = 0; i < _Sheet.length(); i++){
	plSheet[i].transformBy(cs);	
	dp.draw(plSheet[i]);
	pp.joinRing(plSheet[i], FALSE);
}

pp.shrink(U(-100));
pp.unionWith(pp);
pp.shrink(U(100));

int nRings = pp.numRings();
PLine plL[] = pp.allRings();

//points from PlaneProfile
Point3d ptPp[0];
ptPp.append(plL[0].vertexPoints(true));
	
//project points on horizontal and vertikal line to sort out
Point3d ptV[0];
Point3d ptH[0];
Line lnV (_Pt0, vy1);
Line lnH (_Pt0, -vx1);
for (int z = 0; z < ptPp.length(); z++){
	ptV.append(lnV.closestPointTo(ptPp[z]));
	ptH.append(lnH.closestPointTo(ptPp[z]));
}
	
Point3d ptV1[0];
ptV1 = lnV.orderPoints(ptV);
Point3d ptH1[0];
ptH1 = lnH.orderPoints(ptH);
	
//find grip points
Line lnGrip (ptV1[ptV1.length()-1], vx1);
Point3d ptCor = lnGrip.closestPointTo(ptH1[0]);
ptCor.vis(1);

Point3d ptCorner1[0];
for (int i = 0; i < _Sheet.length(); i++){
	//points from plSheet
	Point3d ptPline1[0];
	ptPline1.append(plSheet[i].vertexPoints(true));
	
	//project points on horizontal and vertikal line to sort out
	Point3d ptVer1[0];
	Point3d ptHor1[0];
	Line lnVer1 (_Pt0, vy1);
	Line lnHor1 (_Pt0, -vx1);
	for (int z = 0; z < ptPline1.length(); z++){
		ptVer1.append(lnVer1.closestPointTo(ptPline1[z]));
		ptHor1.append(lnHor1.closestPointTo(ptPline1[z]));
	}
	
	Point3d ptVer11[0];
	ptVer11 = lnVer1.orderPoints(ptVer1);
	Point3d ptHor11[0];
	ptHor11 = lnHor1.orderPoints(ptHor1);
	
	//find grip points
	Line lnGrip1 (ptVer11[ptVer11.length()-1], vx1);
	ptCorner1.append(lnGrip1.closestPointTo(ptHor11[0]));
	ptCorner1[i].vis(1);
}

Point3d ptV11[0];
Point3d ptH11[0];
Line lnV1 (_Pt0, vy1);
Line lnH1 (_Pt0, -vx1);
for (int z = 0; z < ptCorner1.length(); z++){
	ptV11.append(lnV1.closestPointTo(ptCorner1[z]));
	ptH11.append(lnH1.closestPointTo(ptCorner1[z]));
}

Point3d ptH12[0];
ptH12 = lnH1.orderPoints(ptH11);
int nHor = ptH12.length();

//Point3d ptV12[0];
//ptV12 = lnV1.orderPoints(ptV11);
//int nVer = ptV12.length();
int nVer = _Sheet.length()/nHor;

//project PLines on bottom of world-coordsys 
for (int i = 0; i < _Sheet.length(); i++){
	//plSheet[i].transformBy(cs);	
	//dp.draw(plSheet[i]);
	
	//points from plSheet
	Point3d ptPline[0];
	ptPline.append(plSheet[i].vertexPoints(true));
	
	//project points on horizontal and vertikal line to sort out
	Point3d ptVer[0];
	Point3d ptHor[0];
	Line lnVer (_Pt0, vy1);
	Line lnHor (_Pt0, -vx1);
	for (int z = 0; z < ptPline.length(); z++){
		ptVer.append(lnVer.closestPointTo(ptPline[z]));
		ptHor.append(lnHor.closestPointTo(ptPline[z]));
	}
	
	Point3d ptVer1[0];
	ptVer1 = lnVer.orderPoints(ptVer);
	Point3d ptHor1[0];
	ptHor1 = lnHor.orderPoints(ptHor);
	
	//find grip points
	Line lnGrip (ptVer1[ptVer1.length()-1], vx1);
	Point3d ptCorner = lnGrip.closestPointTo(ptHor1[0]);
	/*if (_PtG.length() <= i)
		_PtG.append(ptCorner + U(200) * vx1 + U(200) * vy1);*/
	ptCorner.vis(2);
	if (_PtG.length() <= i){
		for (int t = nHor; t >= 1; t--){
			if (i <= (_Sheet.length()/nVer*t)){
				for (int r = 1; r <= nVer; r++){
					if (i <= (_Sheet.length()/nHor*r)){
						_PtG.append(ptCor + t * U(200) * vx1 + r * U(200) * vy1);
					}
				}
			}
		}
	}
	
	String sPeri;
	Point3d ptPl[] = plSheet[i].vertexPoints(FALSE);

	Point3d ptDimAll[0];	
	double dPeri;
	for (int i = 0; i < ptPl.length()-1; i++){
		dPeri = dPeri + Vector3d(ptPl[i] - ptPl[i+1]).length();
		ptDimAll.append(ptPl[i]);

	}
	dPeri = dPeri/1000;

	Display  dp1(-1);
	dp1.dimStyle(sDimStyle);
	String sArea;
	sArea.formatUnit(plSheet[i].area() * 10e-7 ,2,2);

	sPeri.formatUnit(dPeri ,2,2);
	
	// make up a dimline
	DimLine dlX(_PtG[i] + _YW * U(100), _XW, _YW);
	DimLine dlY(_PtG[i] + _XW * U(100), _YW, -_XW);	

	DimLine dlX1(_PtG[i], _XW, _YW);
	DimLine dlY1(_PtG[i], _YW, -_XW);		
	
	Point3d ptDim1[0], ptDim2[0];
	ptDim1 = dlX.collectDimPoints(plSheet[i], _kLeftAndRight);
	ptDim2 = dlY.collectDimPoints(plSheet[i], _kLeftAndRight);	
	
	if (sDisplayArea == sArDisplayArea[1]){
		dp1.draw(sArea + " m²", _PtG[i], _XW, _YW, 1,-2,_kDeviceX);
		dp1.draw(sPeri + " m", _PtG[i], _XW, _YW, 1,2,_kDeviceX);	
	}

	// create the dim
	Dim dim1(dlX,  ptDim1, "<>",  "<>",nDispDelta, nDispChain); 			
	Dim dim2(dlY,  ptDim2, "<>",  "<>",nDispDelta, nDispChain); 
		
	Dim dim1All(dlX1,  ptDimAll, "<>",  "<>",nDispDelta, nDispChain); 			
	Dim dim2All(dlY1,  ptDimAll, "<>",  "<>",nDispDelta, nDispChain); 	
			
	// draw the display of the dim
	/*if (ptHor1.length() > 2)
		dp1.draw(dim1);
	if (ptVer1.length() > 2)	
		dp1.draw(dim2);*/
	dp1.draw(dim1All);	
	dp1.draw(dim2All);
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
2%`!0`4`%`!0`4`%`!0`4`/_9
`






#End
