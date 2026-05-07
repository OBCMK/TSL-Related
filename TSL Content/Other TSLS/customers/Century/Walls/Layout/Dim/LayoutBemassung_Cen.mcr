#Version 7
#BeginDescription
erzeugt Bemassungen im Layout
Version 2.40   24.06.2004   kr@hsb-cad.com
    Added the adt wall shape points to the dimline for the 5th reference option
Version 2.39   24.06.2004   kr@hsb-cad.com
   Also added the option for the reference point to be the extreme point of the _kSFBottomPlate
Version 2.39   23.06.2004   kr@hsb-cad.com
   When dimensioning the openings, the left and right side of the opening are taken from the location of the left and right side of the timber,
   and not from the dimensions of the opening itself.
Version 2.38   14.04.2004   th@hsb-systems.de
   bei optionaler Öffnungsbeschriftung wird nun die ADT-und/oder hsbCAD-Eigenschaft 'Beschreibung'
   mit angeben
Version 2.37   14.04.2004   th@hsb-systems.de
   Option "untere und obere Filtergrenze" verwendet nur Maßpunkte die innerhalb des angebenen Bereiches
   (senkrecht zur Maßkette) liegen. Die Anwendung ist für horizontale Maßketten optimiert.
Version 2.36   02.04.2004   th@hsb-systems.de
   Option "Referenz + ADT-Hülle bei Gehrungen" vermaßt nun auch Wände ohne Gehrung
Version 2.35   01.04.2004   th@hsb-systems.de
   neue Option "Referenz + ADT-Hülle bei Gehrungen" bei Eigenschaft "Referenz"
   diese Option vermaßt Elementgehrungen mit der maximalen Elementlänge an der
   Gehrung, Elementseiten ohne Gehrung werden auf die Referenzzone bezogen vermaßt.
   Die Anwendung dieser Option sollte sich auf horizontale Maßketten begrenzen.
Version 2.34   03.03.2004   th@hsb-systems.de
   bugFix  bei Plattenvermassung
Version 2.33   03.03.2004   th@hsb-systems.de
   automatische Sichtbarkeit bei 'geneigten Bauteilen' ergänzt
Version 2.32   08.03.2004  as@hsb-cad.com
   Genauigkeit bei 'ausgerichteten Bauteilen' angepaßt
   accuracy for aligned dim adjusted
Version 2.31   03.03.2004   th@hsb-systems.de
   optionale Einzelmaßkette bei Öffnungen ergänzt, Option "Öffnung mit Beschriftung"
   optional single dimline for each opening added, option "opening with description"
Version 2.30   03.03.2004   th@hsb-systems.de
   Bemassungsseite "Maximum" ergänzt, bemaßt nur maximale Abmessungen der gewählten Zone
   dimside "Maximum" added, sets dimensioning only for extreme vertices of selected zone
Version 2.29   26.02.2004   th@hsb-systems.de
   connecting walls do not dim the wall envelope if origin + refernce zone is selected
Version 2.28   20.02.2004   th@hsb-systems.de
   dimstyle added, enhancement for extradim
Version 2.27   19.02.2004   th@hsb-systems.de
   optional ExtraDim.mcr points will be interpreted
Version 2.26   18.02.2004   th@hsb-systems.de
   optional opening description added
Version 2.25   18.02.2004   th@hsb-systems.de
  Property tslFilter added: the filter will set a dimline for all tsl's which have the name of the property 'flter by name'. Those tsls need to   have a map with  Point3d and the name convention 'pLayoutDimX' (replace X with L,M,R,U,O for the alignment left, right etc.) 
Version 2.24   11.02.2004   Author AS
   loop over all beams, instead of diagonal ones only.
Version 2.23   10.02.2004   Author AS
  add diagonal.
Version 2.22   30.01.2004   Author TH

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
Unit(1,"mm"); // script uses mm
PropDouble dDimOff(0,U(300),T("Abstand Bemassungslinie"));
PropDouble d1(1,U(0),T("untere") + " " +  T("Filtergrenze"));
PropDouble d2(2,U(0),T("obere") + " " +  T("Filtergrenze"));

String sAr0[] = {T("Ursprung") + " + " + T("ADT-Wandhülle"),
	T("Ursprung Zone") + " + " + T("ADT-Wandhülle"), 
	T("Ursprung") + " + " + T("Referenz-Zone"),
	T("Ursprung Zone") + " + " + T("Referenz-Zone"), 
	T("Referenz + ADT-Hülle bei Gehrungen"),
	T("Stick frame bottom plate") + " + " + T("ADT-Wandhülle")
};
PropString s0(0,sAr0,T("Referenz"));
int n0 = sAr0.find(s0,0);

String sAr1[] = {T("vertikal") + " " + T("links"),
	T("vertikal") + " " + T("rechts"), 
	T("horizontal") + " "  + T("unten"), 
	T("horizontal") + " " + T("oben")};
PropString s1(1,sAr1,T("Ausrichtung"));
int n1 = sAr1.find(s1,0);

String sAr2[] = {T("Delta lotrecht"),T("Delta parallel"),T("Kette lotrecht"),T("Kette parallel"), T("Beide lotrecht"),T("Beide parallel"), T("Delta parallel, Kette lotrecht"), T("Delta lotrecht, Kette parallel")};
PropString s2(2,sAr2,T("Bemassungsart"));
int nAr2Delta[] = {_kDimPerp, _kDimPar,0,0,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nAr2Cum[] = {0,0,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int n2Delta = nAr2Delta[sAr2.find(s2,0)];
int n2Cum = nAr2Cum[sAr2.find(s2,0)];

String sAr3[]={T("Element"),T("Öffnungen"),T("Zone"),T("Alle"), T("Filter"), T("Raummaße"), T("tslFilter"), T("geneigte Bauteile")};
PropString s3(3,sAr3,T("Bemassungsobjekt"));
int n3 = sAr3.find(s3,0);
int nAlignedObj = FALSE;

String sArSide[]={T("Links"),T("Mittig"),T("Rechts"), T("Links + Rechts"), T("Maximum")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight,_kLeftAndRight};
PropString s4(4,sArSide,T("Bemassungsseite"));
int nSide = nArSide[sArSide.find(s4,0)];
///int nSide = sArSide.find(s4,0);

PropString s5(5,"",T("Filter nach Name"));

String sAr6[] = {"hsb-vp-high","hsbLayout15","hsbLayout20", "hsbLayout25", "hsbLayout33", "hsbLayout50", "hsbLayout100"};
PropString s6(6,sAr6,"Bemassungsstil",5);

String sAr7[] = {T("Ja"), T("Nein"), T("Ja") + " + " + T("Einzelmaßkette"), T("Nein") + " + " + T("Einzelmaßkette")};
PropString s7(7, sAr7, T("Öffnungen mit Beschriftung"),1);

//String sAr8[]={T("unchanged"), T("Side of description"), T("Alignment delta/chain")};
//PropString s8(8,sAr8, T("Switch"),0);

String sArChainMode[]={T("Keine"),T("Delta"),T("Kette"), T("Beide")};
int nArChainMode[]={_kNone, _kDimDelta, _kDimCumm, _kDimBoth};

String sArTextDir[]={T("Keine"),T("Parallel"),T("Lotrecht")};
int nArITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,T("Zone Bemassungsobjekt"),5); // index 5 is default
PropInt nZoneRef(1,arZone,T("Referenz-Zone"),5); // index 5 is default
PropInt nDimColor(2,92,"Farbe");
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0); 


showDialog();
if (_bOnInsert) {
  _Pt0 = getPoint(T("Einfügepunkt der Bemassung")); // select point
  Viewport vp = getViewport(T("Select a viewport")); // select viewport
  _Viewport.append(vp);
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(nDimColor);
dp.dimStyle(s6); // dimstyle was adjusted for display in paper space, sets textHeight

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
//if (!vp.element().bIsValid()) return;




CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
ElementWall elWall = (ElementWall) el;
//if (!elWall.bIsValid()) return;

Vector3d vx = el.coordSys().vecX();
Vector3d vy = el.coordSys().vecY();
Vector3d vz = el.coordSys().vecZ();

Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

int nZoneIndex = vp.activeZoneIndex();
GenBeam arGBeams[] = el.genBeam(); // collect all 

// ***
// Start finding the points for diagonal dimensioning.
// ***
Beam arBms[] = el.beam();
Body arBd[0];
for(int i=0;i<arBms.length();i++){
  //if(! (arBms[i].vecX().isPerpendicularTo(vx) || arBms[i].vecX().isPerpendicularTo(vy)) ){
    arBd.append(arBms[i].realBody());// collect diagonal beams.
  //}
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinX;
double dMaxX;
double dMinY;
double dMaxY;

int boundXSet = FALSE;  
int boundYSet = FALSE;
for (int i=0; i<arBd.length();i++){
  /*  
  if (_bOnDebug) {
    Body drBd = arBd[i];
    drBd.transformBy(ms2ps);
    dp.color(3);
    dp.draw(drBd);
  }
  */
  Point3d pts[] = arBd[i].allVertices();
  for (int j=0;j<pts.length();j++){
    //Place all points in the same plane
    double dCorr = vz.dotProduct(pts[j]-el.ptOrg());
    pts[j] = pts[j]-dCorr*vz;
    
    double dDist = vx.dotProduct(pts[j]-el.ptOrg());
    if(!boundXSet){
      boundXSet = TRUE;
      dMinX = dDist;
      dMaxX = dDist;
      ptsMinX.append(pts[j]);
      ptsMaxX.append(pts[j]);
    }
    else{
      if( (dDist - dMinX)<=0.5 && (dDist - dMinX)>=-0.5 ){ //is dDist between -0.5 and 0.5?
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)<=0.5 && (dDist -dMaxX)>=-0.5 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinX)<-0.5 ){
        dMinX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)>0.5 ){
        dMaxX = dDist;
        ptsMaxX.setLength(0);
        ptsMaxX.append(pts[j]);
      }
      else{
      }
    }
  
    dDist = vy.dotProduct(pts[j]-el.ptOrg());
    if(!boundYSet){
      boundYSet = TRUE;
      dMinY = dDist;
      dMaxY = dDist;
      ptsMinY.append(pts[j]);
      ptsMaxY.append(pts[j]);
    }
    else{
      if( (dDist - dMinY)<=0.5 && (dDist - dMinY)>=-0.5 ){
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)<=0.5 && (dDist - dMaxY)>=-0.5 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinY)<-0.5 ){
        dMinY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)>0.5 ){
        dMaxY = dDist;
        ptsMaxY.setLength(0);
        ptsMaxY.append(pts[j]);
      }
      else{
      }
    }
  }
}
Point3d ptMinXMinY;
Point3d ptMinXMaxY;

double dMin;
double dMax;
 
int boundSet = FALSE;
for(int i=0;i<ptsMinX.length();i++){
  double dDist = ptsMinX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinXMinY = ptsMinX[i];
    ptMinXMaxY = ptsMinX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinXMinY = ptsMinX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinXMaxY = ptsMinX[i];
    }
    else{
    }
  }
}

Point3d ptMaxXMinY;
Point3d ptMaxXMaxY; 
boundSet = FALSE;
for(int i=0;i<ptsMaxX.length();i++){
  double dDist = ptsMaxX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxXMinY = ptsMaxX[i];
    ptMaxXMaxY = ptsMaxX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxXMinY = ptsMaxX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxXMaxY = ptsMaxX[i];
    }
    else{
    }
  }
}

Point3d ptMinYMinX;
Point3d ptMinYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMinY.length();i++){
  double dDist = ptsMinY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinYMinX = ptsMinY[i];
    ptMinYMaxX = ptsMinY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinYMinX = ptsMinY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinYMaxX = ptsMinY[i];
    }
    else{
    }
  }
}

Point3d ptMaxYMinX;
Point3d ptMaxYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMaxY.length();i++){
  double dDist = ptsMaxY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxYMinX = ptsMaxY[i];
    ptMaxYMaxX = ptsMaxY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxYMinX = ptsMaxY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxYMaxX = ptsMaxY[i];
    }
    else{
    }
  }
}
// ***
// End of finding points for diagonal dimensioning.
// ***



// direction of dim 
Vector3d  vDimX, vDimY;
int bDeltaOnTop = TRUE;
if (n1 == 0) { vDimX = _YW; vDimY = -_XW;}
else if (n1 == 1) { vDimX = _YW; vDimY = _XW;}
else if (n1 == 2) { vDimX = _XW; vDimY = _YW;}
else if (n1 == 3) { vDimX = -_XW; vDimY = -_YW; bDeltaOnTop=FALSE;}
else  { vDimX = _XW; vDimY = _YW;}

//draw description



Point3d pel0 = _Pt0;

DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)


//analyze element outline pline for mitre intersections
int bLeftIsMitre, bRightIsMitre;
Point3d pOutline[] = el.plOutlineWall().vertexPoints(TRUE);
if (pOutline.length() == 4) {
	if (abs(vx.dotProduct(pOutline[1]-pOutline[2])) > U(0.01)) bLeftIsMitre  = TRUE;
	if (abs(vx.dotProduct(pOutline[0]-pOutline[3])) > U(0.01)) bRightIsMitre = TRUE;
}

Point3d pntsMs[0]; // define array of points in MS
Point3d pOrigin;
Point3d pTmpCollect[0]; //temp collection of points


//set reference to origin of zone
if (n0 == 1 || n0 == 3) {
	GenBeam gh[0];
	for (int i = 0; i < arGBeams.length(); i++) {	
		if (arGBeams[i].myZoneIndex() == nZoneRef) 
			gh.append(arGBeams[i]);
	}
	Point3d pBodies[0];
	for (int i = 0; i < gh.length(); i++) {
		Body bd0 = gh[i].realBody();
		Point3d pBd0[] = bd0.allVertices();//extremeVertices(vDimX);
		for (int j = 0; j < pBd0.length(); j++) pBodies.append(pBd0[j]);
	}
	Line lnBodies (pel0, vDimX);
	lnBodies.transformBy(ps2ms);
	pBodies = lnBodies.orderPoints(pBodies);
	if (pBodies.length() == 0)
		pBodies.append(el.ptOrg());
	pntsMs.append(pBodies[0]);
	pOrigin = pBodies[0];
}

//set reference to origin of element
else if (n0 == 0 || n0 == 2){
	pntsMs.append(el.ptOrg()); // append origin of element as reference point
	pOrigin = el.ptOrg();
}
//set reference and max dim dependent of mitre to origin of element or to frame
else if (n0 == 4){
	int nFlipDir = 1;
	if (n1 == 3) nFlipDir = -1; 					// flip ordering of points if alignment is "horizontol top"
	if (bLeftIsMitre) {
		Point3d pAverage;
		pAverage.setToAverage(pOutline);
		double dDist1 = abs(vx.dotProduct(pOutline[1] - pAverage));
		double dDist2 = abs(vx.dotProduct(pOutline[2] - pAverage));
		if (dDist1 >= dDist2) 		pntsMs.append(pOutline[1]); 
		else 								pntsMs.append(pOutline[2]);		
	}

	if (!bRightIsMitre){								//add reference to zone if on right side has no mitre
			GenBeam gh[0];
			for (int i = 0; i < arGBeams.length(); i++) {	
				if (arGBeams[i].myZoneIndex() == nZoneRef) 
					gh.append(arGBeams[i]);
			}
			Point3d pBodies[0];
			for (int i = 0; i < gh.length(); i++) {
				Body bd0 = gh[i].realBody();
				Point3d pBd0[] = bd0.allVertices();
				for (int j = 0; j < pBd0.length(); j++) pBodies.append(pBd0[j]);
			}
			Line lnBodies (pel0, vDimX * nFlipDir);
			lnBodies.transformBy(ps2ms);
			pBodies = lnBodies.orderPoints(pBodies);
			if (pBodies.length() == 0)
				pBodies.append(el.ptOrg());
			pntsMs.append(pBodies[pBodies.length()-1]);
	}

	if (!bLeftIsMitre) { 							//add reference to zone if on left side has no mitre
			GenBeam gh[0];
			for (int i = 0; i < arGBeams.length(); i++) {	
				if (arGBeams[i].myZoneIndex() == nZoneRef) 
					gh.append(arGBeams[i]);
			}
			Point3d pBodies[0];
			for (int i = 0; i < gh.length(); i++) {
				Body bd0 = gh[i].realBody();
				Point3d pBd0[] = bd0.allVertices();
				for (int j = 0; j < pBd0.length(); j++) pBodies.append(pBd0[j]);
			}
			Line lnBodies (pel0, vDimX * nFlipDir);
			lnBodies.transformBy(ps2ms);
			pBodies = lnBodies.orderPoints(pBodies);
			if (pBodies.length() == 0)
				pBodies.append(el.ptOrg());
			pntsMs.append(pBodies[0]);//pBodies.length()-1
	}

	if (bRightIsMitre) {
		Point3d pAverage;
		pAverage.setToAverage(pOutline);
		double dDist0 = abs(vx.dotProduct(pOutline[0] - pAverage));
		double dDist3 = abs(vx.dotProduct(pOutline[3] - pAverage));
		if (dDist0 >= dDist3) 		pntsMs.append(pOutline[0]); 
		else 								pntsMs.append(pOutline[3]);
	}

	if (nFlipDir == -1) pntsMs.swap(0,1);
	if (!bRightIsMitre && !bLeftIsMitre) pntsMs.swap(0,1);

}
//set max dim from zone
if (n0 == 2 || n0 == 3) {
	GenBeam gh[0];
	for (int i = 0; i < arGBeams.length(); i++) {	
		if (arGBeams[i].myZoneIndex() == nZoneRef) 
			gh.append(arGBeams[i]);
	}
	Point3d pBodies[0];
	for (int i = 0; i < gh.length(); i++) {
		Body bd0 = gh[i].realBody();
		Point3d pBd0[] = bd0.allVertices();
		for (int j = 0; j < pBd0.length(); j++) pBodies.append(pBd0[j]);
	}
	Line lnBodies (pel0, vDimX);
	lnBodies.transformBy(ps2ms);
	pBodies = lnBodies.orderPoints(pBodies);
	if (pBodies.length() == 0)
		pBodies.append(el.ptOrg());
	pntsMs.append(pBodies[pBodies.length()-1]);
}
// Added by KR 24.06.2004
// get the reference point from the extreme point of the _kSFBottomPlate
// Also add the other extreme point as dimpoint.
if (n0==5) {
	Beam arBottom[0];
	for (int b=0;b<arBms.length(); b++){
		if (arBms[b].type()==_kSFBottomPlate){
			arBottom.append(arBms[b]);
		}
	}

	// first go for the origin point
	Vector3d vecDir = -lnMs.vecX();
	Beam arBottomP[0];
	arBottomP = vecDir.filterBeamsParallelUnique(arBottom);
	if (arBottomP.length()==0) reportNotice("\nNo Bottom Beams found");
	else{
		Beam bmBottom = arBottomP[0];
		double dd;
		if (bmBottom.vecX().dotProduct(vecDir)>0) dd = bmBottom.dLMax();
		else dd = bmBottom.dLMin();

     		Point3d ptOO = bmBottom.ptRef() + dd*bmBottom.vecX();
		pntsMs.append(ptOO);
		pOrigin = ptOO;

		ptOO.transformBy(ms2ps);
		ptOO.vis(1);
		vecDir.transformBy(ms2ps);
		vecDir.vis(ptOO);
	}

	// first go for the other extreme point
	vecDir = lnMs.vecX();
	Beam arBottomN[0];
	arBottomN = vecDir.filterBeamsParallelUnique(arBottom);
	if (arBottomN.length()==0) reportNotice("\nNo Bottom Beams found");
	else{
		Beam bmBottom = arBottomN[0];
		double dd;
		if (bmBottom.vecX().dotProduct(vecDir)>0) dd = bmBottom.dLMax();
		else dd = bmBottom.dLMin();

     		Point3d ptOO = bmBottom.ptRef() + dd*bmBottom.vecX();
		pntsMs.append(ptOO);
	}

}

//get max dists from envelope
if (n0 == 0 || n0 == 1|| n0 == 5){
		pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
		for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);      
}


if (s3==sAr3[0]) {//Element
	if(n0 < 1){
		pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
		for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
	}
	// Also add points for diagonal dimensioning
	//Left side
	if(!( Vector3d(ptMinXMaxY-ptMaxYMinX).length()==0 )){
		pntsMs.append(ptMinXMaxY);		
		pntsMs.append(ptMaxYMinX);
	}
	//Right side
	if(!( Vector3d(ptMaxXMaxY-ptMaxYMaxX).length()==0 )){
		pntsMs.append(ptMaxXMaxY);		
		pntsMs.append(ptMaxYMaxX);
	}
}
else if (s3==sAr3[1]) {//Öffnung
		if (n0 <= 1) {
			pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
			for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
		}
      Opening op[0];
      op = el.opening();
		if ( op.length()<= 0) return; //stop execution if no openings found
		Point3d pRef[0];
		pRef = pntsMs;
      for (int i = 0; i < op.length(); i++) {
			PLine plop = op[i].plShape();
			Point3d pOp[0];
			pOp = plop.vertexPoints(TRUE);
			OpeningSF openSF = (OpeningSF) op[i];
			String opDesc;
			if (openSF.bIsValid()) opDesc=openSF.descrSF();

			//START Opening Description
			if(s7 == sAr7[0] || s7 == sAr7[2]) {
				//PLine plOpSym(pOp[0],pOp[2]);//symbollinie an öffnung
				Vector3d vSym = pOp[2] - pOp[0];
				vSym.normalize();
				//plOpSym.transformBy(ms2ps);
				Point3d pTxt = (pOp[2] + pOp[0])/2;// - vSym * U(200);
				vSym.transformBy(ms2ps);
				pTxt.transformBy(ms2ps);
				dp.draw(T("BRH:") + op[i].sillHeight() + "/" + T("Sturz:") + op[i].headHeight(),pTxt - vyps * U(200),_XW,_YW,0,0);//vSym,-vSym.crossProduct(_ZW)
				dp.draw(op[i].description() + " " + opDesc,pTxt + vyps * U(200),_XW,_YW,0,0);
				dp.draw(op[i].height() + "/" + op[i].width(),pTxt,_XW,_YW,0,0);
				//dp.draw(plOpSym);
			}
			if(s7 == sAr7[2] || s7 == sAr7[3]) {
				//pOp.transformBy(ms2ps);
				Point3d pOpRef[0];
				pOpRef.append(pRef);
				pOpRef.append(pOp);
				Vector3d vxOp, vyOp;
				vxOp = vDimX;				vyOp = vDimY;
				vxOp.transformBy(ps2ms); vyOp.transformBy(ps2ms);
				DimLine lnOpMs(op[i].coordSys().ptOrg() + vx * U(100)+ vy * U(100), vxOp, vyOp);
			
				Display dpOp(nDimColor);
				dpOp.dimStyle(s6);
				Dim dimOp(lnOpMs,pOpRef,"<>","<>",n2Delta,n2Cum); // def in MS
				dimOp.transformBy(ms2ps); // transfrom the dim from MS to PS
				dimOp.setReadDirection(-_XW + _YW);
				dimOp.setDeltaOnTop(bDeltaOnTop);
				dpOp.draw(dimOp); 				
			}
			//END  Opening Description

			// now calculate the left and right stud of the opening
			if (0) { // or just add all points
				for (int j=0; j <  pOp.length(); j++) {
					pntsMs.append(pOp[j]);
				}
			}
			else {
				Beam bmVer[0];
				Vector3d vecDir = lnMs.vecX();
				bmVer = vecDir.filterBeamsPerpendicularSort(arBms);
				Point3d ptAve; ptAve.setToAverage(pOp);

				// now loop over the beams, and only take those that cross the point in the vecY dir of the dimline
				{
					Vector3d vecY = lnMs.vecY();
					Beam bmKeep[0];
					for (int b=0; b<bmVer.length(); b++) {
						double dPtAve = bmVer[b].vecX().dotProduct(ptAve-bmVer[b].ptRef());
						if ( dPtAve>bmVer[b].dLMin() && dPtAve<bmVer[b].dLMax() ) bmKeep.append(bmVer[b]);
					}
					bmVer = bmKeep;
				}
				
				// now loop over the beams again, and find the 2 beams left and right from the point
				{
					Beam bmKeep[0];
					for (int b=1; b<bmVer.length(); b++) {
						double dDot0 = vecDir.dotProduct(bmVer[b-1].ptCen()-ptAve);
						double dDot1 = vecDir.dotProduct(bmVer[b].ptCen()-ptAve);
						if (dDot0*dDot1<0) {
							bmKeep.append(bmVer[b-1]);
							bmKeep.append(bmVer[b]);
							break;
						}
					}
					bmVer = bmKeep;
				}

				// we have found the beams on the left and right side of the opening
				if (bmVer.length()!=2) {
					reportNotice("\nDid not find left and right beam on opening");
				}
				else {
					// collect the dimpoints
					{ // the right one
						Beam bmKeep[0]; bmKeep.append(bmVer[0]);
						Point3d pnts[] = lnMs.collectDimPoints(bmKeep,_kRight);
					 	for (int i = 0; i < pnts.length(); i++) pntsMs.append(pnts[i]);
					}
					{ // the left one
						Beam bmKeep[0]; bmKeep.append(bmVer[1]);
						Point3d pnts[] = lnMs.collectDimPoints(bmKeep,_kLeft);
					 	for (int i = 0; i < pnts.length(); i++) pntsMs.append(pnts[i]);
					}
				}
			}
      }
}

else if (s3==sAr3[2]) { //zoneindex
  if (nZone==0) { // we only take the beams
    Beam arBeams[] = el.beam(); // collect all beams 
	 pTmpCollect.append(lnMs.collectDimPoints(arBeams,nSide));
	 
	if(_bOnDebug){
		Point3d pHx[0];
		for (int hh = 0; hh < pTmpCollect.length(); hh++){
			pHx.append(pTmpCollect[hh]);
			pHx[pHx.length()-1].transformBy(ms2ps);
			pHx[pHx.length()-1].vis(hh);
			}
	}
	 if (s4 == sArSide[4]) {
		Line lnEl(elWall.coordSys().ptOrg(),elWall.coordSys().vecX());
		//order points if filter is not in use
		if (d1 == d2)	lnEl.orderPoints(pTmpCollect);
		pntsMs.append(pTmpCollect[0]);
		pntsMs.append(pTmpCollect[pTmpCollect.length()-1]);
	 }
	 else
	 	for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
  }
  else { // take the sheeting from a zone
    Sheet arSheets[] = el.sheet(nZone); // collect all sheet from the correct zone element 
    pTmpCollect.append(lnMs.collectDimPoints(arSheets,nSide));
	 if (s4 == sArSide[4]) {
		Point3d pBodies[0];
		for (int i = 0; i < arSheets.length(); i++) {
			Body bd0 = arSheets[i].realBody();
			pBodies.append(bd0.allVertices());
		}
		Line lnBodies (pel0, vDimX);
		lnBodies.transformBy(ps2ms);
		pBodies = lnBodies.orderPoints(pBodies);
		if (pBodies.length() > 0) {
			pntsMs.append(pBodies[0]);
			pntsMs.append(pBodies[pBodies.length()-1]);
		}
	 }
	 else
	 	for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
  }
}

else if (s3==sAr3[3]) {//All
    
    pTmpCollect.append(lnMs.collectDimPoints(arGBeams,nSide));
	 for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
}

else if (s3==sAr3[4]) {//Filter
    Beam arBeams[] = el.beam(); // collect all beams
    Beam arFilterBeams[0];
    for (int j = 0 ; j< arBeams.length(); j++) {
	if (arBeams[j].name() == s5) {
		arFilterBeams.append(arBeams[j]);
	}
    }
    pTmpCollect.append(lnMs.collectDimPoints(arFilterBeams,nSide)); 
	 for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
}

else if (s3==sAr3[5]) {//Wandachsen
	//pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
	//for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
	
	// get the polyline of this element
	PLine plEl = elWall.plOutlineWall();
	
	// get the other connected wall elements
	Element arEl[] = elWall.getConnectedElements();
	// visualize something
	for (int e=0; e<arEl.length(); e++) {
		Point3d pEl[0];
		CoordSys csOther = arEl[e].coordSys();
		PLine plOther = arEl[e].plOutlineWall();
		Point3d pOther[] = plOther.vertexPoints(TRUE);
		for (int i=0; i<pOther.length(); i++) {
			if (plEl.isOn(pOther[i])) {
				pEl.append(pOther[i]);
			}
		}

		Line lnEl(elWall.coordSys().ptOrg(),elWall.coordSys().vecX());
		lnEl.orderPoints(pEl);
		if (pEl.length() != 0) {
		if (s4 == sArSide[0])
			{ pntsMs.append(pEl[0]);} //links
		else if (s4 == sArSide[1])
			{ pntsMs.append((pEl[0] + pEl[1]) / 2 );} //mitte
		else if (s4 == sArSide[2])
			{ pntsMs.append(pEl[1]);} //rechts
		else if (s4 == sArSide[3])
			{ pntsMs.append(pEl[0]);
			  if (pEl.length() > 1) pntsMs.append(pEl[1]);} //links und rechts
		else if (s4 == sArSide[4])
			{ pntsMs.append(pEl[0]);
			  if (pEl.length() > 1) pntsMs.append(pEl[1]);} //Maximum
		}
	}

    //pntsMs.append(lnMs.collectDimPoints(arFilterBeams,nSide)); 
}
else if (s3==sAr3[6]) {//tslFilter

	TslInst tslList[] = el.tslInstAttached();
	if (tslList.length()<= 0) return;//stop execution if no tsls found
	pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
	for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);

	int bDoNotDisplay = TRUE; 
	for (int i = 0; i < tslList.length(); i++) {
		if (tslList[i].scriptName() == s5) {
			bDoNotDisplay=FALSE;
			setDependencyOnEntity(tslList[i]);
			if (s1 == sAr1[0] || s1 == sAr1[1]) { //vertical
				if (s4 == sArSide[0] || s4 == sArSide[3])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimU"));
				if (s4 == sArSide[1])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimM"));
				if (s4 == sArSide[2] || s4 == sArSide[3])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimO"));
			} 
			else if (s1 == sAr1[2] || s1 == sAr1[3]) { //horizontal
				if (s4 == sArSide[0] || s4 == sArSide[3])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimL"));
				if (s4 == sArSide[1])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimM"));
				if (s4 == sArSide[2] || s4 == sArSide[3])
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimR"));
			} 			 
			//for (int j = 1; j <=5; j++)
			//   if (tslList[i].propDouble(j) > 0)
			//      pntsMs.append(tslList[i].ptOrg() + (tslList[i].propDouble(0) + tslList[i].propDouble(j)) * _ZW);
		}
	}
	if (bDoNotDisplay == TRUE) return; // stop execution if no tsls tobe filtered found
}

else if (s3==sAr3[7]) {//geneigte Bauteile
	Vector3d vDiagLeft = ptMaxYMinX - ptMinXMaxY;
   if (abs(vDiagLeft.length()) >= U(0.1) )nAlignedObj = TRUE;
	vDiagLeft.normalize();
	if(!( vDiagLeft.length()==0 )){
		Point3d ptInsLeft = ptMinXMaxY - dDimOff * vDiagLeft.crossProduct(vz);

		Point3d pntsMsLeft[0];
		pntsMsLeft.append(ptMinXMaxY);		
		pntsMsLeft.append(ptMaxYMinX);

		DimLine lnMsLeft;
		 // dimline in MS (Model Space)		
		lnMsLeft = DimLine(ptInsLeft, vDiagLeft, -vDiagLeft.crossProduct(vz) );
		
		Dim dimLeft(lnMsLeft,pntsMsLeft,"<>","<>",_kDimPar,_kDimNone); // def in MS
		dimLeft.transformBy(ms2ps); // transfrom the dim from MS to PS
		dimLeft.setReadDirection(-_XW + _YW);
		dimLeft.setDeltaOnTop(bDeltaOnTop);
		dp.color(nDimColor);
		dp.draw(dimLeft);
	}
	Vector3d vDiagRight = ptMaxXMaxY-ptMaxYMaxX;
	if (abs(vDiagRight.length()) >= U(0.1) || nAlignedObj == TRUE)nAlignedObj = TRUE;
	vDiagRight.normalize();
	if(!( vDiagRight.length()==0 )){
		Point3d ptInsRight = ptMaxXMaxY - dDimOff*vDiagRight.crossProduct(vz);

		Point3d pntsMsRight[0];
		pntsMsRight.setLength(0);
		pntsMsRight.append(ptMaxXMaxY);		
		pntsMsRight.append(ptMaxYMaxX);
		
		//suppress right dim if tiny
		if (abs(Vector3d(ptMaxXMaxY - ptMaxYMaxX).length()) > U(0.1)){
			DimLine lnMsRight;
		 	// dimline in MS (Model Space)		
			lnMsRight = DimLine(ptInsRight, vDiagRight, -vDiagRight.crossProduct(vz) );
		
			Dim dimRight(lnMsRight,pntsMsRight,"<>","<>",_kDimPar,_kDimNone); // def in MS
			dimRight.transformBy(ms2ps); // transfrom the dim from MS to PS
			dimRight.setReadDirection(-_XW + _YW);
			dimRight.setDeltaOnTop(bDeltaOnTop);
			dp.color(nDimColor);
			dp.draw(dimRight);
		}//END suppress right dim 
	}
}

// add free ExtraDim if existant
	TslInst tslList[] = el.tslInstAttached();// get a list of all tsls
	if (tslList.length()!= 0) {//only if tsls found
		for (int i = 0; i < tslList.length(); i++) {
			String sTSLName = tslList[i].scriptName();
			sTSLName.makeUpper();
			if (sTSLName == "EXTRADIM") {
				// check if selected style is the same as set in extradim
				String sSelectedStylePoint = tslList[i].propString(3);
				String sSelectedStyleDim = s3;
				sSelectedStylePoint.makeUpper();
				sSelectedStyleDim.makeUpper();
				if (sSelectedStylePoint == sSelectedStyleDim){
					setDependencyOnEntity(tslList[i]);
					pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimM"));
				}
			}
		}
	}

//Filter dimpoints out of range
if (d1 != d2) {

	Vector3d vFilter = vy;
	if (n1 < 2)
		vFilter = vx;

 	Point3d pArTemp[0];
	pArTemp.append(pntsMs[0]);
	Beam arBeams[] = el.beam(); // collect all beams
	
	for (int i = 0 ; i < arBeams.length(); i++) {
		Point3d pTmpCollect[0];
		Beam bmTmp[0];
		bmTmp.append(arBeams[i]);
		//Body bd0 = arBeams[i].realBody();
		pTmpCollect.append(lnMs.collectDimPoints(bmTmp,nSide));//bd0.extremeVertices(vFilter));//
		for (int j = 0 ; j < pTmpCollect.length(); j++) {
			double dFilterDist = abs(vFilter.dotProduct(pTmpCollect[j] - el.coordSys().ptOrg()));
			if (dFilterDist >= d1 && dFilterDist <= d2)
				pArTemp.append(pTmpCollect[j]);
		}
	}
	pntsMs = pArTemp;
}



if(!(n3==7)){ // Draw if no geneigte bauteil
	Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dim.setReadDirection(-_XW + _YW);
	dim.setDeltaOnTop(bDeltaOnTop);
	dp.draw(dim); 
}
else{
	if(nAlignedObj ==TRUE){
		Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
		dim.transformBy(ms2ps); // transfrom the dim from MS to PS
		dim.setReadDirection(-_XW + _YW);
		dim.setDeltaOnTop(bDeltaOnTop);
		dp.draw(dim);
	}
	else{
	}
}


//START description of dimline
String sDescText = s3;
if (s3 == sAr3[2]) sDescText = el.zone(nZone).material();
else if (s3 == sAr3[6])
	if (s5 == "") sDescText = T("Filter nach Name");
	else sDescText = s5;
if (sDescText == "") sDescText = T("Zone") + " " + nZone;
if (nZone == 0 && s3 == sAr3[2]) sDescText = T("Stiele");



//dp.textHeight(U(2));
dp.dimStyle(s6);
if (s3==sAr3[6]) dp.color(6);
if ( (n3==7 && nAlignedObj == TRUE) || n3!=7){
	if (vxps.isCodirectionalTo(vx)) {
		_Pt0 = pel0 + U(2) * vxps;
		if (n1 < 2) 		dp.draw(sDescText,pel0 - U(200) * vyps,_YW,-_XW,-1,0);//vertikal
		else if (n1 < 4)	dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1,0);//horizontal
		//dp.draw(sDescText,_Pt0,vDimX,-vDimY,1,0);
	}
	else{
		if (n1 < 2) 		dp.draw(sDescText,pel0 - U(200) * vyps,_YW,-_XW,-1,0);//vertikal
		else if (n1 < 4)	dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1,0);//horizontal
      	else if (n1 == 4){}
		else 			dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1,0);//ausgerichtet
	}
}
// END description dimline






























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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`U/NGZG^=-C?^7Y#J0@H`I7'^N:H>Y:V(J0PH`*``T`)
M0(E7[@K6.QS3^)_UT%JB`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@"[4'2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-3[I^I_G38W_E^0ZD(
M*`*5Q_KFJ'N6MB*D,*`"@`-`"4")5^X*UCL<T_B?]=!:H@*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`NU!TA0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
J`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`




















#End
