#Version 8
#BeginDescription
erzeugt Bemassungen im Layout
Version 2.54   05.08.2010   th@hsbCAD.de
- 'verwendete Zonen' nun auch für Raummaße etc
Version 2.53   05.08.2010   th@hsbCAD.de
- neue Option der Refernz: verwendete Zonen. Diese Option verwendet die auf die verwendeten Zoneen reduzierte 
   Wandhülle zur Ermittlung der Referenzpunkte
Version 2.52   07.05.2009   th@hsbCAD.de
   - Leserichtung geneigte Bauteile links korrigiert
Version 2.51   17.11.2006   th@hsbCAD.de
   - Anschlußwände verursachen in Multiwänden keine Warnung
Version 2.50   29.06.2006   th@hsb-systems.de
   - Option 'Bauteile nach Farbe ausschließen' für Maximalmaße verbessert
Version 2.49   06.07.2005   th@hsbCAD.de
   - Option 'Wandachsen' für versetzte Wände erweitert
Version 2.48   15.12.2004   th@hsb-systems.de
   - tslFilter verbessert
Version 2.47   15.12.2004   th@hsb-systems.de
   - Option 'Bauteile nach Farbe ausschließen' ergänzt.
     Diese Option ist als Vorgabe auf den Wert -2 eingestellt, d.h.
     alle Bauteile werden nach den gewählten Optionen vermaßt.
     Bauteile, welche in der gleichen Farbe wie die Ausschlußfarbe
     (Farbcode -1 bis 255)  gezeichnet sind werden nicht vermaßt.
Version 2.46   02.12.2004   th@hsb-systems.de
   - Option 'tslFilter' interpretiert jetzt beliebig viele Punkte des gefilterten TSL's
     Die Punkte des gefilterten TSLs müssen im Map des TSL's mit der Syntax
     'ptExtraDim<n>'
     gespeichert werden (n ist der fortlaufende Zähler beginnend bei 0)
Version 2.45   29.10.2004   th@hsb-systems.de
   - neue Eigenschaft 'Alias-Beschreibunng' ergänzt. Überschreibt die automatische
     Beschriftung der Maßkette, wenn ein Text eingegeben wird
Version 2.44   17.08.2004   th@hsb-systems.de
   - die Option  'tslFilter' verwendet nur die voreingestllten Referenzpunkte
Version 2.43   02.07.2004   th@hsb-systems.de
  Option "Referenz + ADT-Hülle bei Gehrungen"  weiter verbessert
Version 2.42   01.07.2004   th@hsb-systems.de
  Option "Referenz + ADT-Hülle bei Gehrungen"  verbessert
Version 2.41   17.05.2004   th@hsb-systems.de
  Option "Referenz + ADT-Hülle bei Gehrungen" unabhängig von Zeichnungsrichtung
Version 2.40   13.05.2004   th@hsb-systems.de
   Option "Referenz + ADT-Hülle bei Gehrungen"  weiter verbessert
Version 2.39   13.05.2004   th@hsb-systems.de
   Option "Referenz + ADT-Hülle bei Gehrungen"  verbessert
Version 2.38   10.05.2004   th@hsb-systems.de
   Option "untere und obere Filtergrenze" kann nun auch für Plattenzonen verwendet werden
   Die Option ist begrenzt auf das Bemassungsobjekt 'Zone'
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
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 54
#KeyWords elements; dimensioning; layout
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
*  hsb SYSTEMS gmbh
*  Germany
*
*  The program may be used and/or copied only with the written
*  permission from hsb SYSTEMS gmbh, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Thorsten Huck 050706

*
*/




Unit(1,"mm"); // script uses mm
double dEps = U(.1);
PropDouble dDimOff(0,U(300),T("Abstand Bemassungslinie"));
PropDouble d1(1,U(0),T("untere") + " " +  T("Filtergrenze"));
PropDouble d2(2,U(0),T("obere") + " " +  T("Filtergrenze"));

String sAr0[] = {T("Ursprung") + " + " + T("ADT-Wandhülle"),T("Ursprung Zone") + " + " + T("ADT-Wandhülle"), T("Ursprung") + " + " + T("Referenz-Zone"),T("Ursprung Zone") + " + " + T("Referenz-Zone"), T("Referenz + ADT-Hülle bei Gehrungen"),T("|verwendete Zonen|")};
PropString s0(0,sAr0,T("Referenz"));
int n0 = sAr0.find(s0,0);

String sAr1[] = {T("vertikal") + " " + T("links"),T("vertikal") + " " + T("rechts"), T("horizontal") + " "  + T("unten"), T("horizontal") + " " + T("oben")};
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

String sAr6[] = {"hsbLayout10","hsbLayout15","hsbLayout20", "hsbLayout25", "hsbLayout33", "hsbLayout50", "hsbLayout100"};
PropString s6(6,sAr6,"Bemassungsstil",5);

String sAr7[] = {T("Ja"), T("Nein"), T("Ja") + " + " + T("Einzelmaßkette"), T("Nein") + " + " + T("Einzelmaßkette")};
PropString s7(7, sAr7, T("Öffnungen mit Beschriftung"),1);
PropString sDescAlias(8,"",T("Description Alias"));
//String sAr8[]={T("unchanged"), T("Side of description"), T("Alignment delta/chain")};
//PropString s8(8,sAr8, T("Switch"),0);

String sArChainMode[]={T("Keine"),T("Delta"),T("Kette"), T("Beide")};
int nArChainMode[]={_kNone, _kDimDelta, _kDimCumm, _kDimBoth};

String sArTextDir[]={T("Keine"),T("Parallel"),T("Lotrecht")};
int nArITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,T("Zone Bemassungsobjekt"),5); // index 5 is default
PropInt nZoneRef(1,arZone,T("Referenz-Zone"),5); // index 5 is default
PropInt nDimColor(2,92,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0); 

PropInt nExcludeColor(3,-1,T("Exclude entities with color (-2 = none)"));
if (nExcludeColor< -2 || nExcludeColor> 255) nExcludeColor.set(-2); 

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
	if (arBms[i].color() != nExcludeColor){
   		arBd.append(arBms[i].realBody());// collect diagonal beams.
//arBd[arBd.length()-1].vis(i);
	}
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

//show outline on debug
if (_bOnDebug){
	Point3d pOutlineVertices[] = el.plOutlineWall().vertexPoints(TRUE);
	for (int i = 0; i <pOutlineVertices.length();i++) {
		pOutlineVertices[i].transformBy(ms2ps);
		pOutlineVertices[i].vis(i);
	}
}



//analyze element outline pline for mitre intersections
int bLeftIsMitre, bRightIsMitre;
Point3d pOutline[] = el.plOutlineWall().vertexPoints(TRUE);


if (pOutline.length() == 4) {
	
	Point3d pSortX[0];
	pSortX = Line(pel0,vx).orderPoints(pOutline);
	int nMitreType = pSortX.length();

	if (nMitreType == 3) {
	//has one mitre
		double dDistAB = Vector3d(pSortX[0] - pSortX[1]).length();
		double dDistBC = Vector3d(pSortX[1] - pSortX[2]).length();

		if (dDistAB < dDistBC) bLeftIsMitre  = TRUE;
		else if (dDistAB > dDistBC) bRightIsMitre  = TRUE;
	}

	else if (nMitreType == 4){
	//has eventually two mitres
		double dDistAB = abs(vx.dotProduct(pSortX[0] - pSortX[1]));
		double dDistCD = abs(vx.dotProduct(pSortX[2] - pSortX[3]));

		if (dDistAB > U(0.01)) bLeftIsMitre  = TRUE;
		if (dDistCD > U(0.01)) bRightIsMitre  = TRUE;	
	}


/*	//swap points if element is drawn counterclockwise
	double d1 = vx.dotProduct(pel0-pOutline[3]);
	double d2 = vx.dotProduct(pel0-pOutline[2]);
	if (d1 < d2){
		pOutline.swap(0,1);
		pOutline.swap(2,3);
		pOutline.swap(0,3);
		pOutline.swap(2,1);
	}

	//find out if there are mitres
	if (abs(vx.dotProduct(pOutline[1]-pOutline[2])) > U(0.01))
		bLeftIsMitre  = TRUE;
	if (abs(vx.dotProduct(pOutline[0]-pOutline[3])) > U(0.01))
		bRightIsMitre = TRUE;
*/
}

Point3d pntsMs[0]; // define array of points in MS
Point3d pOrigin;
Point3d pTmpCollect[0]; //temp collection of points


//set reference to origin of zone
if (n0 == 1 || n0 == 3) {
	GenBeam gh[0];
	for (int i = 0; i < arGBeams.length(); i++) {
		if (arGBeams[i].myZoneIndex() == nZoneRef && arGBeams[i].color() != nExcludeColor) {
			gh.append(arGBeams[i]);
		gh[gh.length()-1].realBody().vis(i);	
		}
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
		double dDistPP[0];
		// collect distance from each outline vertice to mid point
			for (int i = 0; i < 4; i++) dDistPP.append(vx.dotProduct(pOutline[i] - pAverage));
			int nIndexMin;
			double dDistMin = dDistPP[0];
		// find most left index
			for (int i = 0; i < 4; i++)
				if (dDistPP[i] < dDistMin ) {
					dDistMin = dDistPP[i];
					nIndexMin = i;
				}
		pntsMs.append(pOutline[nIndexMin]);
		
	}

	if (!bRightIsMitre){								//add reference to zone if on right side has no mitre
			GenBeam gh[0];
			for (int i = 0; i < arGBeams.length(); i++) {	
				if (arGBeams[i].myZoneIndex() == nZoneRef && arGBeams[i].color() != nExcludeColor) 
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
				if (arGBeams[i].myZoneIndex() == nZoneRef && arGBeams[i].color() != nExcludeColor) 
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
			pntsMs.append(pBodies[0]);//
	}

	if (bRightIsMitre) {
		Point3d pAverage;
		pAverage.setToAverage(pOutline);
		// collect distance from each outline vertice to mid point
			double dDistPP[0];
			for (int i = 0; i < 4; i++) dDistPP.append(vx.dotProduct(pOutline[i] - pAverage));
			int nIndexMax;
		// find most right index
			double dDistMax = dDistPP[0];
			for (int i = 0; i < 4; i++)
				if (dDistPP[i] > dDistMax ) {
					dDistMax = dDistPP[i];
					nIndexMax = i;
				}
		pntsMs.append(pOutline[nIndexMax]);
	}

	if (nFlipDir == -1) pntsMs.swap(0,1);
	if (!bRightIsMitre && !bLeftIsMitre) pntsMs.swap(0,1);

}
//set max dim from zone
if (n0 == 2 || n0 == 3) {
	GenBeam gh[0];
	for (int i = 0; i < arGBeams.length(); i++) {	
		if (arGBeams[i].myZoneIndex() == nZoneRef && arGBeams[i].color() != nExcludeColor) 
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
//get max dists from envelope
if (n0 == 0 || n0 == 1){
		pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
		for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);      
}




// collect ref points from used zones
	if(n0 == 5)
	{
		// get the grip points of the profile
		PlaneProfile profMod(el.plOutlineWall());
		profMod.vis(20);
		LineSeg ls = profMod.extentInDir(vx);
		Point3d ptMid = ls.ptMid();
		
	// get the offsets
		int n = 1;
		for (int j=0;j<2;j++)
		{
			double dMove;
			for (int i=1;i<6;i++)
				dMove = dMove+el.zone(i*n).dH();	
				
			if (j==0)
				dMove = el.dPosZOutlineFront()-dMove;
			else
				dMove =el.dPosZOutlineBack()+el.dBeamWidth()+dMove;
		
		
		// modify the contour
			Point3d pnts[0];
			pnts = profMod.getGripEdgeMidPoints(); // get all the mid edge grip points	
			
		// determine which point is closest to the ref
			Point3d ptRef = ptMid+n*vz*.5*abs(vz.dotProduct(ls.ptStart()-ls.ptEnd()));
			ptRef.vis(3);		
		
			int nInd = -1;
			double dDistMin = 0;
			for (int p=0; p<pnts.length(); p++)
			{
				Point3d pt = pnts[p];
				pt.vis();
				double dDist = Vector3d(ptRef-pt).length();
				if (p==0 || dDist<dDistMin) 
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			
			// move a grip point with a vector towards _PtG[0]
			if (nInd>=0 && abs(dMove)>dEps)
				profMod.moveGripEdgeMidPointAt(nInd, ptRef-pnts[nInd]-vz*dMove);
			
			n*=-1;
		}// next j	
		//profMod.transformBy(ms2ps);
		profMod.vis(2);
		
	// collect the vertices
		PLine pl[]=profMod.allRings();
		Point3d pt[0];
		for (int i=0;i<pl.length();i++)
			pt.append(pl[i].vertexPoints(true)); 

	// orderX
		pt = Line(_Pt0,el.vecX()).orderPoints(pt);
		if (pt.length()>0)
		{
			pntsMs.append(pt[0]);
			pntsMs.append(pt[pt.length()-1]);
		}		
	}
// END collect ref points from used zones	
	
	
	
//Element
if (s3==sAr3[0]) 
{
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
			for (int j=0; j <  pOp.length(); j++) {
				pntsMs.append(pOp[j]);
			}
      }
}

else if (s3==sAr3[2]) { //zoneindex
  if (nZone==0) { // we only take the beams
   	Beam bmAll[] = el.beam(); // collect all beams
	Beam arBeams[0];
	for (int i = 0; i < bmAll.length(); i++)
		if(bmAll[i].color() != nExcludeColor)
			arBeams.append(bmAll[i]);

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
    Sheet shAll[] =  el.sheet(nZone); // collect all sheet from the correct zone element 
	 Sheet arSheets[0];
	 for (int i = 0; i < shAll.length(); i++)
	 	if(shAll[i].color() != nExcludeColor)
			arSheets.append(shAll[i]);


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
	if (arBeams[j].name() == s5 && arBeams[j].color() != nExcludeColor) {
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
	if (elWall.bIsValid())
	{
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
	}

	// check attached tsl's
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();
		String sTSLNameToCheck = "WandverschraubungT";
		sTSLNameToCheck.makeUpper();
		if (sTSLName == sTSLNameToCheck){
			if (tslList[i].map().hasPoint3d("ptExtraDim0"))
				pntsMs.append(tslList[i].map().getPoint3d("ptExtraDim0"));
			if (tslList[i].map().hasPoint3d("ptExtraDim1"))
				pntsMs.append(tslList[i].map().getPoint3d("ptExtraDim1"));
		}
	}// next i




    //pntsMs.append(lnMs.collectDimPoints(arFilterBeams,nSide)); 
}
else if (s3==sAr3[6]) {//tslFilter

	TslInst tslList[] = el.tslInstAttached();
	if (tslList.length()<= 0) return;//stop execution if no tsls found
	//pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
	//for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);

	int bDoNotDisplay = TRUE; 
	for (int i = 0; i < tslList.length(); i++) {
		if (tslList[i].scriptName() == s5) {
			bDoNotDisplay=FALSE;
			setDependencyOnEntity(tslList[i]);
			if (s1 == sAr1[0] || s1 == sAr1[1]) { //vertical
				if (s4 == sArSide[0] || s4 == sArSide[3])
					if (tslList[i].map().hasPoint3d("pLayoutDimU"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimU"));
				if (s4 == sArSide[1])
					if (tslList[i].map().hasPoint3d("pLayoutDimM"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimM"));
				if (s4 == sArSide[2] || s4 == sArSide[3])
					if (tslList[i].map().hasPoint3d("pLayoutDimO"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimO"));
			} 
			else if (s1 == sAr1[2] || s1 == sAr1[3]) { //horizontal
				if (s4 == sArSide[0] || s4 == sArSide[3])
					if (tslList[i].map().hasPoint3d("pLayoutDimL"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimL"));
				if (s4 == sArSide[1])
					if (tslList[i].map().hasPoint3d("pLayoutDimM"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimM"));
				if (s4 == sArSide[2] || s4 == sArSide[3])
					if (tslList[i].map().hasPoint3d("pLayoutDimR"))
						pntsMs.append(tslList[i].map().getPoint3d("pLayoutDimR"));
			}
			for (int j = 0; j <tslList[i].map().length(); j++)
				if (tslList[i].map().hasPoint3d("ptExtraDim" + j))
					pntsMs.append(tslList[i].map().getPoint3d("ptExtraDim" + j));	 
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
			dimRight.setReadDirection(_XW + _YW);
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
 
	GenBeam arGenBeams[] = el.genBeam(); // collect all 
	GenBeam arGenB[0];
		for (int i = 0; i < arGBeams.length(); i++) {	
			if (arGenBeams[i].myZoneIndex() == nZone) 
				arGenB.append(arGenBeams[i]);
		}
	for (int i = 0 ; i < arGenB.length(); i++) {
		Point3d pTmpCollect[0];
		GenBeam gbTmp[0];
		gbTmp.append(arGenB[i]);
		//Body bd0 = arGenB[i].realBody();
		pTmpCollect.append(lnMs.collectDimPoints(gbTmp,nSide));//bd0.extremeVertices(vFilter));//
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
if (sDescAlias != "")
	sDescText = sDescAlias;
else{
	if (s3 == sAr3[2])
		sDescText = el.zone(nZone).material();
	else if (s3 == sAr3[6])
		if (s5 == "") 
			sDescText = T("Filter nach Name");
		else 
			sDescText = s5;
	if (sDescText == "")	
		sDescText = T("Zone") + " " + nZone;
	if (nZone == 0 && s3 == sAr3[2])
		sDescText = T("Stiele");
	}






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


// debug display
	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(-1);

			dpDebug.color(40+k);
			for (int i = 0; i < shDebug .length(); i++){
				Body bdDebug = shDebug [i].realBody();
				bdDebug.transformBy(ms2ps);
				dpDebug.draw(bdDebug);
			}
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) {
				Body bdDebug = bmDebug [i].realBody();
				bdDebug.transformBy(ms2ps);
				dpDebug.draw(bdDebug);
			}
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`G09-`#"2W
MJ!^50V583;[M_P!]&E=@&WW;_OHT78!M]V_[Z-%V`;?=O^^C1=@&WW;_`+Z-
M%V`;?=O^^C1=@2UH2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M`%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
>`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`









#End
