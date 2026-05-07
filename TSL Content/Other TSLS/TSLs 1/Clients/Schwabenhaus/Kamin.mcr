#Version 6
#BeginDescription
erstellt einen Kamin
# Version 1.3   27.02.2004    th@hsb-systems.de
main XY alignment rotated, exhaust representation enhanced
# Version 1.2   26.02.2004    th@hsb-systems.de
second exhaust added
# Version 1.1   13.02.2004    th@hsb-systems.de
optional selection of one or more roofplanes to detect distance to roofplane or distance to ridge
# Version 1.0   created 12.02.2004   Author: th@hsb-systems.de


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");

String sAr0[] = {"LAS 8", "Ø 12", "Ø14", "Ø16 ", "Ø 18", "LAS 8/18", "Ø12 Ø18", "Ø14 Ø18", T("frei")};
String sAr1[] = {T("links"), T("mittig"), T("rechts")};
String sAr2[] = {T("unten"), T("mittig"), T("oben")};
String sAr3[] = {T("Ja"), T("Nein")};
int nSide[] = {1,2,3,4};

PropString s0(0, sAr0, T("Kamintyp"));
PropString s1(1,sAr1,T("horizontale Ausrichtung"));
PropString s2(2,sAr2,T("vertikale Ausrichtung"));
PropString s3(3,sAr3,T("Wechsel generieren"),1);
PropInt n0(0,nSide, T("Seite Putztüre"));
PropInt n1(1,nSide, T("Seite Rauchabzug"));
PropInt n2(2,nSide, T("Seite Rauchabzug") + " 2");

PropDouble d0(0,0,T("Sockelhöhe"));
PropDouble d1(1,U(1200),T("Abstand Dachfläche"));
PropDouble d2(2,0,T("Durchmesser Rauchabzug"));
PropDouble d3(3,0,T("Höhe Rauchabzug"));
PropDouble d4(4,0,T("Durchmesser Rauchabzug") + " 2");
PropDouble d5(5,0,T("Höhe Rauchabzug") + " 2");
PropDouble d6(6,0,T("Breite") + " " +T("Wechselholz"));
PropDouble d7(7,0,T("Höhe") + " " +T("Wechselholz"));


double dHH[] = { U(280), U(340), U(340), U(360), U(380), U(380), U(380), U(380)};
double dBB[] = { U(280),  U(340),  U(340), U(360),  U(380),  U(620),  U(660),  U(660)};
double dDM[] = { U(80), U(120), U(140), U(160), U(180), U(80), U(120), U(140), U(100)};


if(_bOnInsert){
	
	_Pt0 = getPoint("Einfügepunkt wählen:");
	_PtG.append(getPoint("Richtung wählen:"));
	//_Beam.append(getBeam(T("Stab wählen")));
	String sMsgTxt;
	sMsgTxt = T("Dachfläche(n) wählen") + "," + T("<ESC> um abzubrechen");	
	while (1) {//
   		PrEntity ssE(sMsgTxt,Entity());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Entity.append( (Entity)ents[i]);
	
    		}
    		else {// no proper selection
    			break; // out of infinite while
    }
	showDialogOnce();
}
	return;
}

Entity entRoofplane[0];
int nRoofplaneFound = FALSE;
for (int i = 0; i < _Entity.length(); i++) {
	String sEntName =_Entity[i].typeDxfName();
	if(sEntName  == "HSBROOFPOLYLINE") {
		nRoofplaneFound = TRUE;
		entRoofplane.append(_Entity[i]);
	}
}
if (nRoofplaneFound == FALSE) {
	reportMessage(T("Es wurden keine hsbCAD Dachflächen gewählt"));
	//eraseInstance();
}

_Pt0.setZ(d0);
_PtG[0].setZ(d0);
int nIndex;
for (int i = 0 ; i < sAr0.length(); i++) {
	if (sAr0[i] == s0) {
		nIndex = i;
		break;
	}
}
Vector3d vx, vy, vz;
vx = _PtG[0] - _Pt0;
vx.normalize();
vy = _ZW.crossProduct(vx);
vz = _ZW;

double dx0, dy0;
if (s1 == sAr1[1]) dx0 = dBB[nIndex] / 2;
else if (s1 == sAr1[2]) dx0 = dBB[nIndex];
else dx0 = 0;
if (s2 == sAr2[1]) dy0 = dHH[nIndex] / 2;
else if (s2 == sAr2[2]) dy0 = dHH[nIndex];
else dy0 = 0;
Point3d p0[0];
p0.append(_Pt0 - vx * dx0 - vy * dy0);
p0.append(p0[0] + vx * dBB[nIndex]);
p0.append(p0[0] + + vx * dBB[nIndex] + vy * dHH[nIndex]);
p0.append(p0[0] + + vy * dHH[nIndex]);


//maximal Height on ridge of chimney/roofintersection
double dMaxHeight=0;

//find height if one roofplane selected 
Vector3d vOffset;
if(entRoofplane.length() == 1) {
	Point3d ptRoofplane[0];
	ptRoofplane = entRoofplane[0].gripPoints();
	Plane pnRoofplane (ptRoofplane[0], ptRoofplane[1], ptRoofplane[2]);
	vOffset = pnRoofplane.vecZ();
	vOffset.normalize();
	Plane pnRefplane(ptRoofplane[0] + vOffset * d1,vOffset); 
	for (int i = 0; i < 4; i++) {
		Line lnPt0(p0[i],_ZW);
		Point3d ptMax = lnPt0.intersect(pnRefplane,0);
		if (dMaxHeight < ptMax.Z()) dMaxHeight = ptMax.Z();
	}
	
}
//find height if more than one roofplane selected 
else if (entRoofplane.length() > 1) {
	Point3d ptRoofplane[0];
	for (int i = 0; i < entRoofplane.length(); i++) {
		ptRoofplane = entRoofplane[i].gripPoints();
		for (int j = 0; j < ptRoofplane.length(); j++)
			if (dMaxHeight < ptRoofplane[j].Z()) dMaxHeight = ptRoofplane[j].Z();
	}
	dMaxHeight = dMaxHeight + d1; 
}
// display box
Display dpPlan(0);
dpPlan.textHeight(U(70));
PLine plPlan(_ZW);
plPlan.addVertex(p0[0]);
plPlan.addVertex(p0[1]);
plPlan.addVertex(p0[2]);
plPlan.addVertex(p0[3]);
plPlan.addVertex(p0[0]);
dpPlan.draw(plPlan);

MetalPart mpChimney(plPlan,_ZW * (dMaxHeight - d0), 1);
Point3d ptChim1, ptChim2;
ptChim1 = (p0[0] + p0[1] + p0[2] + p0[3])/4;
ptChim1.vis(2);
if (nIndex >= 5) {
	ptChim2 = ptChim1 - vx * 0.25 * dHH[nIndex];	
	ptChim1 = ptChim1 + vx * 0.25 * dHH[nIndex];
	Drill dr2 (ptChim2, ptChim2 + _ZW * (dMaxHeight - d0), U(180)/2);
	mpChimney.addTool(dr2);
}
Drill dr1 (ptChim1, ptChim1 + _ZW * (dMaxHeight - d0), dDM[nIndex]/2);
mpChimney.addTool(dr1);


/* display circle
Point3d p1 = p0[0] + + vx * dBB[nIndex] * 0.2  + vy * dHH[nIndex] * 0.5;
PLine plPlan1(_ZW);
plPlan1.addVertex(p1 );
plPlan1.addVertex(p1 + vx * dBB[nIndex] * 0.6,1);
plPlan1.addVertex(p1,1 );
dpPlan.draw(plPlan1);*/

//display text
double dTxtOffset = U(30);
if (n0 == 1)
dpPlan.draw("PT", p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset , vx, vy, 0, -1);
else if (n0 == 2)
	dpPlan.draw("PT", p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset , vy, -vx, 0, -1);
else if (n0 == 3)
	dpPlan.draw("PT", p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset , -vx, -vy, 0, -1);
else if (n0 == 4)
	dpPlan.draw("PT", p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset , -vy, vx, 0, -1);
else{
}


String sRATxt = T("RA");
if (d2 > 0 || d3 > 0) sRATxt = T("RA") + " d:" + d2 + " h:" + d3;
if (n0 == n1) dTxtOffset = U(120);
if (n1 == 1)
dpPlan.draw(sRATxt, p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset, vx, vy, 0, -1);
else if (n1 == 2)
	dpPlan.draw(sRATxt, p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset, vy, -vx, 0, -1);
else if (n1 == 3)
	dpPlan.draw(sRATxt, p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset, -vx, -vy, 0, -1);
else if (n1 == 4)
	dpPlan.draw(sRATxt, p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset, -vy, vx, 0, -1);
else{
}

double dTxtOffset2 = U(120) + dTxtOffset;
String sRATxt2 = T("RA2");
if (d4 > 0 || d5 > 0) sRATxt2 = T("RA2") + " d:" + d4 + " h:" + d5;
if (n0 == n2) dTxtOffset2 = U(120)+ dTxtOffset;
if (d4 > 0 || d5 > 0){
if (n2 == 1)
dpPlan.draw(sRATxt2, p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset2, vx, vy, 0, -1);
else if (n2 == 2)
	dpPlan.draw(sRATxt2, p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset2, vy, -vx, 0, -1);
else if (n2 == 3)
	dpPlan.draw(sRATxt2, p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset2, -vx, -vy, 0, -1);
else if (n2 == 4)
	dpPlan.draw(sRATxt2, p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset2, -vy, vx, 0, -1);
else{
}
}
/*
for (int i = 0 ; i < _Beam.length(); i++) {
	int nFloors = 0;
	String sIndexName = "Index" + i;
	if (_Map.getInt(sIndexName) == 0) {
		_Map.setInt(sIndexName ,TRUE);
		_Map.setEntity("bm" + i, _Beam[i]);
}
*/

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`-*\Y7@_SH
M`4-GM@^AH`6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0KGO@^H
MH`0'G!Z_SH`=0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(0&'(S
M0`@)!PWY_P"?\_RH`=0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"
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
&H`*``/_9
`


#End
