#Version 7
#BeginDescription
#Version 1.00  26.02.2004   Author as@hsb-cad.com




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
PropDouble dDimOff(0,U(300),T("Distance dimensionline"));

String sAr0[] = {T("Origin") + " + " + T("ADT-Wall envelope"),T("Origin zone") + " + " + T("ADT-Wall envelope"), T("Origin") + " + " + T("Reference-zone"),T("Origin zone") + " + " + T("Reference-zone")};
PropString s0(0,sAr0,T("Reference"));
int n0 = sAr0.find(s0,0);

String sAr1[] = {T("Vertical") + " " + T("left"),T("Verticall") + " " + T("right"), T("Horizontal") + " "  + T("bottom"), T("Horizontal") + " " + T("top"),T("Aligned")};
PropString s1(1,sAr1,T("Alignment"));
int n1 = sAr1.find(s1,0);

String sAr2[] = {T("Delta perpendicular"),T("Delta parallel"),T("Cummulative perpendicular"),T("Cummalative parallel"), T("Both perpendicular"),T("Both parallel"), T("Delta parallel, Kette lotrecht"), T("Delta lotrecht, Kette parallel")};
PropString s2(2,sAr2,T("Dimension style"));
int nAr2Delta[] = {_kDimPerp, _kDimPar,0,0,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nAr2Cum[] = {0,0,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int n2Delta = nAr2Delta[sAr2.find(s2,0)];
int n2Cum = nAr2Cum[sAr2.find(s2,0)];

String sAr3[]={T("Element"),T("Openings"),T("Zone"),T("Alle"), T("Filter"), T("Outline"), T("Electro"), T("Sloped parts")};
PropString s3(3,sAr3,T("Dimension object"));

String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString s4(4,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(s4,0)];
///int nSide = sArSide.find(s4,0);

PropString s5(5,"","Filter by name");

String sAr6[] = {"Alouettetsl-dim","BEM10","BEM15","BEM20","BEM25","BEM33","BEM50", "hsbLayout", "hsbLayout50"};
PropString s6(6,sAr6,"Dimension layout",7);

String sArChainMode[]={T("None"),T("Delta"),T("Cummulative"), T("Both")};
int nArChainMode[]={_kNone, _kDimDelta, _kDimCumm, _kDimBoth};

String sArTextDir[]={T("None"),T("Parallel"),T("Perpendicular")};
int nArITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,T("Zone Dimensioning object"),5); // index 5 is default
PropInt nZoneRef(1,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(2,92,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0); 

showDialog();
if (_bOnInsert) {
   //_Pt0 = getPoint(); // select point
  Viewport vp = getViewport(T("Select a viewport, you can add others later on with the HSB_LINKTOOLS command.")); // select viewport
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
if (!vp.element().bIsValid()) return;




CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
//ElementWall elWall = (ElementWall) el;
//if (!elWall.bIsValid()) return;

Vector3d vx = el.coordSys().vecX();
Vector3d vy = el.coordSys().vecY();
Vector3d vz = el.coordSys().vecZ();

Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

int nZoneIndex = vp.activeZoneIndex();
GenBeam arGBeams[] = el.genBeam(); // collect all 

Beam arBm[] = el.beam(); // collect all beams
Sheet arShs4[] = el.sheet(4);
Sheet arShs5[] = el.sheet(5);
Sheet arShs6[] = el.sheet(-1);
if(_bOnDebug){
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs4.length();i++){
    Body bdSh4 = arShs4[i].realBody();
    bdSh4.transformBy(ms2ps);
    dp.color(40);
    dp.draw(bdSh4);
  }
  for(int i=0;i<arShs5.length();i++){
    Body bdSh5 = arShs5[i].realBody();
    bdSh5.transformBy(ms2ps);
    dp.color(52);
    dp.draw(bdSh5);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(96);
    dp.draw(bdSh6);
  }
  dp.color(1);
}   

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
      if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinX)<-0.05 ){
        dMinX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)>0.05 ){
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
      if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinY)<-0.05 ){
        dMinY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)>0.05 ){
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
else if (n1 == 4) { vDimX = _YW; vDimY = -_XW;}
else  { vDimX = _XW; vDimY = _YW;}

//draw description

//move insertion point to offset of element
//Point3d pEl[] = el.plOutlineWall().vertexPoints(1);
Point3d pEl[0];
pEl.append(ptsMinX);
pEl.append(ptsMaxY);
pEl.append(ptsMaxX);
pEl.append(ptsMinY);
double dElemLength = (pEl[0] - pEl[1]).length();
double dxOff[] = { -dDimOff, dDimOff + dElemLength, 0,0, dDimOff + dElemLength};
double dyOff[] = { 0, 0,-dDimOff, dDimOff, -dDimOff, dDimOff};
Point3d pElZero = el.coordSys().ptOrg() + 
		el.coordSys().vecX() * dxOff[n1] +  
		el.coordSys().vecY() * dyOff[n1];

Line lnMSSort (pElZero,-vDimX);

Point3d pel0 = pElZero;
pel0.transformBy(ms2ps);

if (dDimOff == 0) pel0=_Pt0;

//START description of dimline
String sDescText = s3;
if (s3 == sAr3[2]) sDescText = el.zone(nZone).material();
if (sDescText == "") sDescText = T("Zone") + " " + nZone;
if (nZone == 0 && s3 == sAr3[2]) sDescText = T("Beams");

if (s3==sAr3[6]) dp.color(6);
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

DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

// END description dimline



Point3d pntsMs[0]; // define array of points in MS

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
}

//set reference to origin of element
if (n0 == 0 || n0 == 2){
	pntsMs.append(el.ptOrg()); // append origin of element as reference point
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
//get max dists from envelope
if (n0 == 0 || n0 == 1){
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
      for (int i = 0; i < op.length(); i++) {

		PLine plop = op[i].plShape();
		Point3d pOp[0];
		pOp = plop.vertexPoints(TRUE);
/*		//START Opening Description
		PLine plOpSym(pOp[0],pOp[2]);//symbollinie an öffnung
		Vector3d vSym = pOp[2] - pOp[0];
		vSym.normalize();
		plOpSym.transformBy(ms2ps);
		Point3d pTxt = (pOp[2] + pOp[0])/2 - vSym * U(200);
		vSym.transformBy(ms2ps);
		pTxt.transformBy(ms2ps);
		dp.draw(op[i].height() + "/" + op[i].width(),pTxt,_XW,_YW,0,0);//vSym,-vSym.crossProduct(_ZW)
		dp.draw(plOpSym);
		//END  Opening Description*/
		for (int j=0; j <  pOp.length(); j++) {
			pntsMs.append(pOp[j]);
		}
      }
}

else if (s3==sAr3[2]) { //zoneindex
  if (nZone==0) { // we only take the beams
    Beam arBeams[] = el.beam(); // collect all beams
    Beam arBmsFilter[0];
    for(int i=0;i<arBeams.length();i++){

      if( arBeams[i].beamCode().token(0)!="G" ||
          arBeams[i].beamCode().token(0)!="Gootklos" ||
          arBeams[i].beamCode().token(0)!="H" ||
          arBeams[i].beamCode().token(0)!="I"){
        arBmsFilter.append(arBeams[i]);
      }
    }
    pTmpCollect.append(lnMs.collectDimPoints(arBmsFilter,nSide));
    for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
  }
  else { // take the sheeting from a zone
    Sheet arSheets[] = el.sheet(nZone); // collect all sheet from the correct zone element 
    pTmpCollect.append(lnMs.collectDimPoints(arSheets,nSide));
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
reportNotice(T("Raummaße")+" unavailable");
/*
	pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
	for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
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
		}
	}
*/
    //pntsMs.append(lnMs.collectDimPoints(arFilterBeams,nSide)); 
}
else if (s3==sAr3[6]) {//Elektro
	dp.dimStyle("hsbElektro50");

	TslInst tslList[] = el.tslInstAttached();
	if (tslList.length()<= 0) return;
	
	pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
	for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);
 
	for (int i = 0; i < tslList.length(); i++) {
		if (tslList[i].scriptName() == "LUX_Elektroinstallation") {
			setDependencyOnEntity(tslList[i]);
			for (int j = 1; j <=5; j++)
			   if (tslList[i].propDouble(j) > 0)
			      pntsMs.append(tslList[i].ptOrg() + (tslList[i].propDouble(0) + tslList[i].propDouble(j)) * _ZW);
		}
	}
}

else if (s3==sAr3[7]) {//geneigte Bauteile
	Vector3d vDiagLeftTop = ptMaxYMinX - ptMinXMaxY;
	vDiagLeftTop.normalize();
	if(!( vDiagLeftTop.length()==0 )){
		Point3d ptInsLeftTop = ptMinXMaxY - dDimOff*vDiagLeftTop.crossProduct(vz);

		Point3d pntsMsLeftTop[0];
		pntsMsLeftTop.append(ptMinXMaxY);		
		pntsMsLeftTop.append(ptMaxYMinX);

		DimLine lnMsLeftTop;
		 // dimline in MS (Model Space)		
		lnMsLeftTop = DimLine(ptInsLeftTop, vDiagLeftTop, -vDiagLeftTop.crossProduct(vz) );
		
		Dim dimLeftTop(lnMsLeftTop,pntsMsLeftTop,"<>","<>",_kDimPar,_kDimNone); // def in MS
		dimLeftTop.transformBy(ms2ps); // transfrom the dim from MS to PS
		dimLeftTop.setReadDirection(-_XW + _YW);
		dimLeftTop.setDeltaOnTop(bDeltaOnTop);
		dp.color(1);
		dp.draw(dimLeftTop);
	}
	Vector3d vDiagRightTop = ptMaxXMaxY-ptMaxYMaxX;
	vDiagRightTop.normalize();
	if(!( vDiagRightTop.length()==0 )){
		Point3d ptInsRightTop = ptMaxXMaxY - dDimOff*vDiagRightTop.crossProduct(vz);

		Point3d pntsMsRightTop[0];
		pntsMsRightTop.setLength(0);
		pntsMsRightTop.append(ptMaxXMaxY);		
		pntsMsRightTop.append(ptMaxYMaxX);

		DimLine lnMsRightTop;
		 // dimline in MS (Model Space)		
		lnMsRightTop = DimLine(ptInsRightTop, vDiagRightTop, -vDiagRightTop.crossProduct(vz) );
		
		Dim dimRightTop(lnMsRightTop,pntsMsRightTop,"<>","<>",_kDimPar,_kDimNone); // def in MS
		dimRightTop.transformBy(ms2ps); // transfrom the dim from MS to PS
		dimRightTop.setReadDirection(-_XW + _YW);
		dimRightTop.setDeltaOnTop(bDeltaOnTop);
		dp.color(1);
		dp.draw(dimRightTop);
	}	
	Vector3d vDiagLeftBot = ptMinXMinY - ptMinYMinX;
	vDiagLeftBot.normalize();
	if(!( vDiagLeftBot.length()==0 )){
		Point3d ptInsLeftBot = ptMinXMinY + dDimOff*vDiagLeftBot.crossProduct(vz);

		Point3d pntsMsLeftBot[0];
		pntsMsLeftBot.append(ptMinXMinY);		
		pntsMsLeftBot.append(ptMinYMinX);

		DimLine lnMsLeftBot;
		 // dimline in MS (Model Space)		
		lnMsLeftBot = DimLine(ptInsLeftBot, vDiagLeftBot, -vDiagLeftBot.crossProduct(vz) );
		
		Dim dimLeftBot(lnMsLeftBot,pntsMsLeftBot,"<>","<>",_kDimPar,_kDimNone); // def in MS
		dimLeftBot.transformBy(ms2ps); // transfrom the dim from MS to PS
		dimLeftBot.setReadDirection(-_XW + _YW);
		dimLeftBot.setDeltaOnTop(bDeltaOnTop);
		dp.color(1);
		dp.draw(dimLeftBot);
	}
	Vector3d vDiagRightBot = ptMinYMaxX-ptMaxXMinY;
	vDiagRightBot.normalize();
	if(!( vDiagRightBot.length()==0 )){
		Point3d ptInsRightBot = ptMinYMaxX + dDimOff*vDiagRightBot.crossProduct(vz);

		Point3d pntsMsRightBot[0];
		pntsMsRightBot.setLength(0);
		pntsMsRightBot.append(ptMinYMaxX);		
		pntsMsRightBot.append(ptMaxXMinY);

		DimLine lnMsRightBot;
		 // dimline in MS (Model Space)		
		lnMsRightBot = DimLine(ptInsRightBot, vDiagRightBot, -vDiagRightBot.crossProduct(vz) );
		
		Dim dimRightBot(lnMsRightBot,pntsMsRightBot,"<>","<>",_kDimPar,_kDimNone); // def in MS
		dimRightBot.transformBy(ms2ps); // transfrom the dim from MS to PS
		dimRightBot.setReadDirection(-_XW + _YW);
		dimRightBot.setDeltaOnTop(bDeltaOnTop);
		dp.color(1);
		dp.draw(dimRightBot);
	}
}

if(!(n1==4)){ // Draw if ausrichtung isn't ausgerichted
	Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dim.setReadDirection(-_XW + _YW);
	dim.setDeltaOnTop(bDeltaOnTop);
	dp.draw(dim); 
}
else{
	if(!( Vector3d(ptMaxXMaxY-ptMaxYMaxX).length()==0 )){
		Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
		dim.transformBy(ms2ps); // transfrom the dim from MS to PS
		dim.setReadDirection(-_XW + _YW);
		dim.setDeltaOnTop(bDeltaOnTop);
		dp.draw(dim);
	}
	else{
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"6H("@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`>GW%^E2:BT`$7^K7Z4D#W$E^X/J*.HAT7^J3_=
M%;"'T`%`!0`4`%`!0`A.!D`GV%`#-[?\\G_,?XT`!E*C)B?KCM_C0!)0`PL0
M<"-C[C'^-`";V_YY/^8_QH`#*5&3$^/P_P`:`)*`&,^&VA&8@9XQ_4CTH`3>
MW_/)_P`Q_C0`Y6+9RA7ZX_H30`Z@`H`*`"@`H`KU!`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`#T^XOTJ346@`B_U:_2D@>XDOW!]11U$.B_U2?[H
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
-%`!0`4`%`!0`4`#_V0%`
`



#End
