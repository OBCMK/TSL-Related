#Version 7
#BeginDescription
#Version 2.22   30.01.2004   Author TH
erzeugt Elementbemassungen im Layout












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

String sAr0[] = {T("Ursprung") + " + " + T("ADT-Wandhülle"),T("Ursprung Zone") + " + " + T("ADT-Wandhülle"), T("Ursprung") + " + " + T("Referenz-Zone"),T("Ursprung Zone") + " + " + T("Referenz-Zone")};
PropString s0(0,sAr0,T("Referenz"));
int n0 = sAr0.find(s0,0);

String sAr1[] = {T("vertikal") + " " + T("links"),T("vertikal") + " " + T("rechts"), T("horizontal") + " "  + T("unten"), T("horizontal") + " " + T("oben"),T("ausgerichtet links"),T("ausgerichtet rechts")};
PropString s1(1,sAr1,T("Ausrichtung"));
int n1 = sAr1.find(s1,0);

String sAr2[] = {T("Delta lotrecht"),T("Delta parallel"),T("Kette lotrecht"),T("Kette parallel"), T("Beide lotrecht"),T("Beide parallel"), T("Delta parallel, Kette lotrecht"), T("Delta lotrecht, Kette parallel")};
PropString s2(2,sAr2,T("Bemassungsart"));
int nAr2Delta[] = {_kDimPerp, _kDimPar,0,0,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nAr2Cum[] = {0,0,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int n2Delta = nAr2Delta[sAr2.find(s2,0)];
int n2Cum = nAr2Cum[sAr2.find(s2,0)];

String sAr3[]={T("Element"),T("Öffnungen"),T("Zone"),T("Alle"), T("Filter"), T("Raummaße"), T("Elektro")};
PropString s3(3,sAr3,T("Bemassungsobjekt"));

String sArSide[]={T("Links"),T("Mittig"),T("Rechts"), T("Links + Rechts")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString s4(4,sArSide,T("Bemassungsseite"));
int nSide = nArSide[sArSide.find(s4,0)];
///int nSide = sArSide.find(s4,0);

PropString s5(5,"","Filter nach Name");

String sAr6[] = {"BEM10","BEM15","BEM20","BEM25","BEM33","BEM50", "hsbLayout", "hsbLayout50"};
PropString s6(6,sAr6,"Bemassungsstil",7);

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
   //_Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport, you can add others later on with the HSB_LINKTOOLS command."); // select viewport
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
ElementWall elWall = (ElementWall) el;
if (!elWall.bIsValid()) return;

Vector3d vx = el.coordSys().vecX();
Vector3d vy = el.coordSys().vecY();
Vector3d vz = el.coordSys().vecZ();

Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

int nZoneIndex = vp.activeZoneIndex();
GenBeam arGBeams[] = el.genBeam(); // collect all 

// direction of dim 
Vector3d  vDimX, vDimY;
int bDeltaOnTop = TRUE;
if (n1 == 0) { vDimX = _YW; vDimY = -_XW;}
else if (n1 == 1) { vDimX = _YW; vDimY = _XW;}
else if (n1 == 2) { vDimX = _XW; vDimY = _YW;}
else if (n1 == 3) { vDimX = -_XW; vDimY = -_YW; bDeltaOnTop=FALSE;}
else  { vDimX = _XW; vDimY = _YW;}

//draw description

//move insertion point to offset of element
Point3d pEl[] = el.plOutlineWall().vertexPoints(1);
double dElemLength = (pEl[0] - pEl[1]).length();
double dxOff[] = { -dDimOff, dDimOff + dElemLength, 0,0,-dDimOff, dDimOff + dElemLength};
double dyOff[] = { 0, 0,-dDimOff, dDimOff, -dDimOff, dDimOff};
Point3d pel0 = el.coordSys().ptOrg() + 
		el.coordSys().vecX() * dxOff[n1] +  
		el.coordSys().vecY() * dyOff[n1];




Line lnMSSort (pel0,-vDimX);




pel0.transformBy(ms2ps);
if (dDimOff == 0) pel0=_Pt0;

//START description of dimline
String sDescText = s3;
if (s3 == sAr3[2]) sDescText = el.zone(nZone).material();
if (sDescText == "") sDescText = T("Zone") + " " + nZone;
if (nZone == 0 && s3 == sAr3[2]) sDescText = T("Stiele");

dp.textHeight(U(3));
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
	else 			dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1,0);//ausgerichtet
}
// END description dimline

DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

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
// get max dists from envelope
if (n0 == 0 || n0 == 1){
		pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
		for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);      
}


if (s3==sAr3[0] && n0 < 1) {//Element
		pTmpCollect= el.plEnvelope().vertexPoints(TRUE);
		for (int i = 0; i < pTmpCollect.length(); i++) pntsMs.append(pTmpCollect[i]);      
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
	 pTmpCollect.append(lnMs.collectDimPoints(arBeams,nSide)); 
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

Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(bDeltaOnTop);
dp.draw(dim); 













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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"W0`4`%`!0`4`%`!0`4`%`
M!0`4`%`",P49)P*&[";L'+>PI;AN(HP2/QH0+0=3&(.&(]>:74746F,*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`$VK_`'1^5*R%9!A5YHT0:(-W."",T7"X
M-TSZ<T,'W%IC"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0_>7TI"8/]W^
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
E@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V30`
`





#End
