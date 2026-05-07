#Version 6
#BeginDescription
#Version 1.1   30.01.2004   Author TH
erzeugt Aussparungsbemassungen im Layout









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
Unit(1,"mm"); // script uses mm
PropDouble dDimOff(0,U(300),T("Abstand Bemassungslinie"));

String sAr0[] = {T("Ursprung"),T("Zone")};
PropString s0(0,sAr0,T("Referenzpunkt"));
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

//String sAr3[]={T("Element"),T("÷ffnungen"),T("Zone"),T("Alle"), T("Filter"), T("Raummaﬂe")};
//PropString s3(3,sAr3,T("Bemassungsobjekt"));

String sArSide[]={T("Links"),T("Mittig"),T("Rechts"), T("Links + Rechts")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString s4(4,sArSide,T("Bemassungsseite"));
int nSide = nArSide[sArSide.find(s4,0)];
///int nSide = sArSide.find(s4,0);

//PropString s5(5,"","Filter nach Name");

String sAr6[] = {"BEM10","BEM15","BEM20","BEM25","BEM33","BEM50", "hsbLayout", "hsbLayout50"};
PropString s6(6,sAr6,"Bemassungsstil",7);

String sArChainMode[]={T("Keine"),T("Delta"),T("Kette"), T("Beide")};
int nArChainMode[]={_kNone, _kDimDelta, _kDimCumm, _kDimBoth};

String sArTextDir[]={T("Keine"),T("Parallel"),T("Lotrecht")};
int nArITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,T("Zone Bemassungsobjekt"),5); // index 5 is default
PropInt nZoneRef(1,arZone,T("Zone Referenzpunkt"),5); // index 5 is default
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
if (n1 < 2) { vDimX = -_YW; vDimY = _XW;}
else if (n1 < 4) { vDimX = _XW; vDimY = _YW;}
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


pel0.transformBy(ms2ps);
if (dDimOff == 0) pel0=_Pt0;



DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

Point3d pntsMs[0]; // define array of points in MS
//Point3d pntsMsRef[0]; // define array of refpoints in MS
if (n0 == 1) {
	GenBeam gh[0];
	for (int i = 0; i < arGBeams.length(); i++) {	
		if (arGBeams[i].myZoneIndex() == nZoneRef) 
			gh.append(arGBeams[i]);
	}
	Point3d pBodies[0];
	for (int i = 0; i < gh.length(); i++) {
		Body bd0 = gh[i].realBody();
		Point3d pBd0[] = bd0.extremeVertices(vDimX);
		for (int j = 0; j < pBd0.length(); j++) pBodies.append(pBd0[j]);
	}
	Line lnBodies (pel0, vDimX);
	lnBodies.transformBy(ps2ms);
	pBodies = lnBodies.orderPoints(pBodies);
	if (pBodies.length() == 0) pBodies.append(el.ptOrg());
	pntsMs.append(pBodies[0]);
}
else
	pntsMs.append(el.ptOrg()); // append origin of element as reference point


TslInst tslList[] = el.tslInstAttached();
int bFound = FALSE;
for (int i = 0; i < tslList.length(); i++) {
	String sTslName=tslList[i].scriptName();
	sTslName.makeUpper();
	if (sTslName == "LUX_AUSSPARUNG") {
		if (bFound == FALSE) {
			dp.textHeight(U(3));
			dp.draw(T("Aussparungen"),_Pt0,_XW,_YW,-1,0);
			pntsMs = el.plEnvelope().vertexPoints(TRUE);
			bFound = TRUE;
		}
		pntsMs.append(tslList[i].ptOrg());
		pntsMs.append(tslList[i].gripPoint(0));
		
	}
}
//if (bFound == TRUE) {
	Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dp.draw(dim); 
//}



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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"@$YP.E%PN`4GI1<5P`)Z4#$H`4
M@@X/6@!*`"@`H`*`"@`H`*`"@!RKN.*3=A-V&TQA0`H!/0$T7"]@P<X[T`!!
M'4$47"]PP?0T7"XE`"E2.H(HN*Z``GH":+CN&".M`"4`+@XS@\47"X`$G`YH
M`"".HQ0``$C(!Q1<+A@GI0`$$=1B@!*`"@`H`*`%498#UH8/02@`H`*`"@`H
M`*`"@`H`*`'+U_`_RI,3%7!7G&,^M#$Q0P).1UR>M*P-,9CC-44*W7\!_*DA
M(;3&%`!0`4`%`!0`4`%`#N`H!)&>>!2ZBZB_\M5/J<TN@N@B=3]#_*FQL,C`
M!!^M`!T([C'Z4`'8[?Q!H#U!R<CKT&*$"%/#'UQ_2ET%T$7[K?3^M-C?0&/R
MJ/;^M"W!;L/X!]31U#J#=%^G]30@74<3F;\<4N@OLC?X./7FGU'U`_<'U/\`
M2CJ'44E0W0\=.?\`ZU)7$D[!G"M@8Y_QIAU0G\!^HHZCZC:8PH`*`"@!\1Q(
M./:E+8F2T$+#/W!^M%AV\PW#^Z/U_P`:+!8-P_NC]?\`&BP6#</[H_7_`!HL
M%@W#^Z/U_P`:+!8-P_NC]?\`&BP6#</[H_7_`!HL%@W#^Z/U_P`:+!8-P_NC
M]?\`&BP6#</[H_7_`!HL%@W#^Z/U_P`:+!8-P_NC]?\`&BP6#</[H_7_`!HL
M%@W#^Z/U_P`:+!8-P_NC]?\`&BP6#</[H_7_`!HL%@W#^Z/U_P`:+!8-P_NC
M]?\`&BP6&TQA0`4`%`"DYZT`&3Q[4`+N/K2L*R$#$?2G8+!DYSDY]:+#L!8G
MZ46%84L<\'L*5@L-IC';B1C/6E85D)GI[4Q@"10%@))ZT`&3NSWZT!;H"]>N
M*3$Q6.0!G/TH0)"!B!P:+!8,\8IC#/&*`$H`*`"@`H`*`"@`H`*`"@`H`*`"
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
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
,`H`*`"@`H`*``/_9
`

#End
