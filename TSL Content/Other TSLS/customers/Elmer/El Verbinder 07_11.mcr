#Version 7
#BeginDescription
Version 1.8   05.03.2006   hs@hsbcad.de
   -mortise substituted by house
Version 1.7   16.01.2006   hs@hsbcad.de
   .minor revision
Version 1.6   07.12.2005   hs@hsbcad.de
   -stirnseitige Bohrung ausgerichtet
Version 1.5   07.11.2005   hs@hsbcad.de
   -Bohrungen verlaufen immer senkrecht zu Steher
Version 1.4   25.11.2005   hs@hsbcad.de
   -Ausrichtung der Bohrungen und Zapfen besser ausgerichtet (vDirBm, vDirBm1)
Version 1.3   11.11.2005   hs@hsbcad.de
   -Vectoren gegen vertauschen gesichert (Achsenwechsel)
Version 1.2   11.11.2005   hs@hsbcad.de
   -die Bohrung und der Verbinder werden immer horizontal eingefügt 
    und können vertikal verschoben werden
Version 1.1   10.11.2005   hs@hsbcad.de
   -Punkte und Vektoren so verändert, dass auch schräge Verbindung möglich ist
Version 1.0   09.11.2005   hs@hsbcad.de
   -fügt ein Spannschloß ein und nimmt die nötigen Fräsungen vor
   -für eine Kreuzverbindung
   -nimmt an beiden Horizontalen Balken eine Zapfenverbindung vor







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
setExecutionLoops(2);
// props
U (1, "mm");

double dDia = U(31);
double dDia1 = U(14);
double dDisDia = U(65);
double dDepthDia1 = U(41);
double dDepthDia = U(65);
double dDisDia1 = U(44);
double dDis1Dia1bm = U(0);
double dDis1Dia1bm1 = U(0);
PropDouble dDisMorOut (0, U(36), T("Zapfenabstand außen"));
PropDouble dDisMorInn (1, U(8), T("Zapfenabstand innen"));
PropDouble dDisMorTop (2, U(10), T("Zapfenabstand oben"));
PropDouble dDisMorBot (3, U(10), T("Zapfenabstand unten"));
PropDouble dDepthMor (4, U(25), T("Zapfentiefe"));
PropDouble dDisMorOut1 (5, U(36), T("Zapfenabstand außen 1"));
PropDouble dDisMorInn1 (6, U(8), T("Zapfenabstand innen 1"));
PropDouble dDisMorTop1 (7, U(10), T("Zapfenabstand oben 1"));
PropDouble dDisMorBot1 (8, U(10), T("Zapfenabstand unten 1"));
PropDouble dDepthMor1 (9, U(25), T("Zapfentiefe 1"));
PropDouble dDis1Dia1bm01 (10, U(0), T("Bohrungsabstand oben, rechts"));
//PropDouble dDis1Dia1bm11 (11, U(0), T("Bohrungsabstand oben, links"));
PropDouble dDisSide (12, U(0), T("seitlicher Versatz"));
PropDouble dAdd (13, U(0), T("Tiefen-Addition"));

String sArName[] = {T("Verbinder 07"), T("Verbinder 11")};

PropString sName (0, sArName, T("Verbindertyp"));

String sArOn[] = {T("Yes"), T("No")};
PropString sOn (1, sArOn, T("Bohrungen fertigen"));

PropString sDimStyle (4, _DimStyles, T("Dimstyle"));
PropInt nColor (1,171,T("Color"));

//restrict color index
if (nColor > 255 || nColor < -1) nColor.set(171);

// _bOnInsert
if (_bOnInsert){
	_Pt0 = getPoint(T("Select point on outer side"));
  	PrEntity ssE(T("Select three beams"), Beam());
  	if (ssE.go() == _kOk && _Beam.length()<4) {
		Entity ents[0];
		ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
		_Beam.append((Beam)ents[i]);
	}
		
	showDialog();
		
	return;
}

if (_Beam.length() < 3){
	reportNotice(T("\n zu wenig Balken ausgewählt"));
	eraseInstance();
}

Beam bm, bm1, bm2;
if (_Beam[0].bIsValid())
	bm = _Beam[0];
if (_Beam[1].bIsValid())
	bm1 = _Beam[1];
if (_Beam[2].bIsValid())
	bm2 = _Beam[2];

// find horizontal beams
if (bm.vecX().isParallelTo(bm1.vecX())){
	bm = _Beam[0];
	bm1 = _Beam[1];
	bm2 = _Beam[2];
}
if (bm.vecX().isParallelTo(bm2.vecX())){
	bm = _Beam[0];
	bm1 = _Beam[2];
	bm2 = _Beam[1];
}
if (bm1.vecX().isParallelTo(bm2.vecX())){
	bm = _Beam[1];
	bm1 = _Beam[2];
	bm2 = _Beam[0];
}
	
Vector3d vx, vy, vz, vx1, vy1, vz1, vx2, vy2, vz2;
vx = bm.vecX();
vy = bm.vecY();
vz = bm.vecZ();
vx1 = bm1.vecX();
vy1 = bm1.vecY();
vz1 = bm1.vecZ();
vx2 = bm2.vecX();
vy2 = bm2.vecY();
vz2 = bm2.vecZ();

//find vector in vx2-direction and in upward direction
Vector3d vUp = vx2;
if (vUp.dotProduct(_ZW ) < 0)
	vUp = -vx2;
vx2.vis(bm2.ptCen(),1);
vUp.vis(_Pt0, 3);

//line up vectors vx and vx1 in the same direction
if (!vx.dotProduct(vx1) <= 0)
	vx1 = -vx1;

//set vector vy2, vz2
if (!vz2.isParallelTo(vx)){
	vy2 = bm2.vecZ();
	vz2 = bm2.vecY();
}


//set vector vy, vz
if (!vy.isParallelTo(vx2)){
	vy = bm.vecZ();
	vz = bm.vecY();
}

//set vector vy1, vz1
if (!vy1.isParallelTo(vx2)){
	vy1 = bm1.vecZ();
	vz1 = bm1.vecY();
}

vy2 = vx.crossProduct(vUp);

//find cross section of beams
double dWbm = bm.dD(vy);
double dTbm = bm.dD(vz);
double dWbm1 = bm1.dD(vy1);
double dTbm1 = bm1.dD(vz1);
double dWbm2 = bm2.dD(vy2);
double dTbm2 = bm2.dD(vz2);

//check beamWidth bm and bm1: if > 80 then dDis1Dia1 is working
if (dWbm > U(80) || dWbm1 > U(80))
	dDis1Dia1bm = dDis1Dia1bm01 - dWbm/2;

//find vector in direction to inner side
Vector3d vDir = vy2;
if ((bm2.ptCen()-_Pt0).dotProduct(vy2) < 0)
	vDir = -vy2;
	
vDir.normalize(); vDir.vis(_Pt0, 3);
vy2.vis(bm2.ptCen(), 2);

vz2 = vUp.crossProduct(vDir); vz2.normalize();

vx.vis(bm.ptCen(), 1);

//define _Pt0 on outside of wall
_Pt0 = bm2.ptCen() - dWbm2/2 * vDir;

//plane on outside of wall
Plane pn (_Pt0, vDir);

//plane deviding bm2
Plane pnMid (bm2.ptCen(), vz2);

Line lnVx (bm.ptCen(), vx);
Point3d ptM = lnVx.intersect(pnMid, U(0));
Line lnVx1 (bm1.ptCen(), vx1);
Point3d ptM1 = lnVx1.intersect(pnMid, U(0));

Line lnVy20 (ptM, vy2);
Point3d pt0 = lnVy20.intersect(pn, U(0));
Line lnVy21 (ptM1, vy2);
Point3d pt1 = lnVy21.intersect(pn, U(0));

_Pt0 = pt0;pt0.vis(2);

//origin point for cut for bm
Vector3d vDirBm = vx;
if ((bm.ptCen()-pt0).dotProduct(vx) <= 0)
	vDirBm = -vx;
vDirBm.vis(bm.ptCen(), 2);

//origin point for cut for bm1
Vector3d vDirBm1 = vx1;
if ((bm1.ptCen()-pt1).dotProduct(vx1) <= 0)
	vDirBm1 = -vx1;
vDirBm1.vis(bm1.ptCen(), 3);

if (vz2.dotProduct(vDirBm1) < 0)
	vz2 = -vz2;
vz2.vis(_Pt0, 150);

Point3d ptbm = pt0 + vDir * dTbm/2 - vz2 * dTbm2/2;
Point3d ptbm1 = pt1 + vDir * dTbm1/2 + vz2 * dTbm2/2;
pt1.vis(1);
ptbm.vis(3);
ptbm1.vis(2);

//Cut for Mortise
Cut ctbm (ptbm + vz2 * dDepthMor, vz2);
Cut ctbm1 (ptbm1 - vz2 * dDepthMor1, -vz2);
bm.addTool(ctbm, 1);
bm1.addTool(ctbm1, 1);

Point3d ptTest1 = ptbm+dDepthMor/2*vz2+((dTbm-dDisMorInn-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir;
ptTest1.vis(2);

//Mortise
/*Mortise mbm(ptbm+dDepthMor/2*vz2+((dTbm-dDisMorInn-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vz2,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kMaleEnd,_kRound);
Mortise mbm01(ptbm+dDepthMor/2*vz2+((dTbm-dDisMorInn-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vz2,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kFemaleSide,_kRound);
		
CoordSys move; 
move.setToTranslation(dDisMorBot/2 * -vUp);
mbm.transformBy(move);
mbm01.transformBy(move);
move.setToTranslation(dDisMorTop/2 * vUp);
mbm.transformBy(move);
mbm01.transformBy(move);

bm.addTool(mbm);
bm2.addTool(mbm01);



Point3d ptTest2 = ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir;
//ptTest2.vis(2);

Mortise mbm1(ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn1-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir,vDir,vy1,
		-vz2,dTbm1-(dDisMorInn1+dDisMorOut1),dWbm1-dDisMorTop1-dDisMorBot1,dDepthMor1,U(0),U(0),U(0),_kMaleEnd,_kRound);
Mortise mbm11(ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn1-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir,vDir,vy1,
		-vz2,dTbm1-(dDisMorInn1+dDisMorOut1),dWbm1-dDisMorTop1-dDisMorBot1,dDepthMor1,U(0),U(0),U(0),_kFemaleSide,_kRound);
							
CoordSys move1; 
move1.setToTranslation(dDisMorBot1/2 * -vUp);
mbm1.transformBy(move1);
mbm11.transformBy(move1);
move1.setToTranslation(dDisMorTop1/2 * vUp);
mbm1.transformBy(move1);
mbm11.transformBy(move1);

bm1.addTool(mbm1);
bm2.addTool(mbm11);*/

//House
House hs(ptbm+dDepthMor/2*vz2+((dTbm-dDisMorInn-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vz2,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kMaleEnd,_kRound);
House hs01(ptbm+dDepthMor/2*vz2+((dTbm-dDisMorInn-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vz2,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kFemaleSide,_kRound);
		
CoordSys move; 
move.setToTranslation(dDisMorBot/2 * -vUp);
hs.transformBy(move);
hs01.transformBy(move);
move.setToTranslation(dDisMorTop/2 * vUp);
hs.transformBy(move);
hs01.transformBy(move);

bm.addTool(hs);
bm2.addTool(hs01);



Point3d ptTest2 = ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir;
//ptTest2.vis(2);

House hs1(ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn1-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir,vDir,vy1,
		-vz2,dTbm1-(dDisMorInn1+dDisMorOut1),dWbm1-dDisMorTop1-dDisMorBot1,dDepthMor1,U(0),U(0),U(0),_kMaleEnd,_kRound);
House hs11(ptbm1-dDepthMor1/2*vz2+((dTbm1-dDisMorInn1-(dTbm1-dDisMorInn1-dDisMorOut1)/2)-dTbm1/2)*vDir,vDir,vy1,
		-vz2,dTbm1-(dDisMorInn1+dDisMorOut1),dWbm1-dDisMorTop1-dDisMorBot1,dDepthMor1,U(0),U(0),U(0),_kFemaleSide,_kRound);
							
CoordSys move1; 
move1.setToTranslation(dDisMorBot1/2 * -vUp);
hs1.transformBy(move1);
hs11.transformBy(move1);
move1.setToTranslation(dDisMorTop1/2 * vUp);
hs1.transformBy(move1);
hs11.transformBy(move1);

bm1.addTool(hs1);
bm2.addTool(hs11);

//Drills
if (sOn == sArOn[0]){

	//origin points for big drills
	//Point3d ptDriBm = pt0 + (dTbm2/2 + dDisDia) * vDirBm + dDis1Dia1bm * vUp + dDisSide * vDirBm;
	//Point3d ptDriBm1 = pt0 + (dTbm2/2 + dDisDia) * vDirBm1 + dDis1Dia1bm * vUp + dDisSide * vDirBm;
	//Point3d ptDriBm1 = ptDriBm + U(210) * vDirBm1;
	Point3d ptDriBm = pt0 - (dTbm2/2 + dDisDia) * vz2 + dDis1Dia1bm * vUp + dDisSide * vz2; ptDriBm.vis(2);
	Point3d ptDriBm1 = ptDriBm + U(210) * vz2;

	//big drills
	Drill drbm (ptDriBm, vDir, dDepthDia, dDia/2);
	bm.addTool(drbm);
	Drill drbm1 (ptDriBm1, vDir, dDepthDia, dDia/2);
	bm1.addTool(drbm1);

	//origin points for long drill
	Vector3d vDrill = ptDriBm - ptDriBm1;
	vDrill.normalize();
	Plane pn1 (bm2.ptCen() - dTbm2/2 * vz2, -vz2);
	Line ln1 (ptDriBm, vDrill);
	Point3d ptDriBm2 = ln1.intersect(pn1, U(0));
	Point3d ptDriLongBm2 = ptDriBm2 + dDisDia1 * vDir;
	//Point3d ptDriLongBm1 = pt0 + (dTbm2/2-dDepthMor) * vDirBm1 + dDisDia1 * vDir + dDis1Dia1bm1 * vUp; 
	//Point3d ptDriLongBm = pt0 + (dTbm2/2-dDepthMor) * vDirBm + dDisDia1 * vDir + dDis1Dia1bm * vUp;
	ptDriLongBm2.vis(1);
	
	Plane pnDrill (bm2.ptCen() - (dTbm2/2 - dDepthMor) * vz2, vz2);
	Plane pnDrill1 (bm2.ptCen() + (dTbm2/2 - dDepthMor1) * vz2, -vz2);
	Line lnDriBm (ptDriBm, vDrill);
	Line lnDriBm1 (ptDriBm1, vDrill);
	
	Point3d ptDriBm01 = lnDriBm.intersect(pnDrill, U(0)) + dDisDia1 * vDir - U(2) * vDrill;
	Point3d ptDriBm11 = lnDriBm1.intersect(pnDrill1, U(0)) + dDisDia1 * vDir + U(2) * vDrill;
	ptDriBm01.vis(3);
	ptDriBm11.vis(150);
	
	//long drill
	Drill drLongbm2 (ptDriLongBm2, -vDrill, dTbm2 + dAdd, dDia1/2);
	bm2.addTool(drLongbm2);
	Drill drLongbm1 (ptDriBm01, vDrill, dDepthDia1, dDia1/2);
	bm.addTool(drLongbm1);
	Drill drLongbm (ptDriBm11, -vDrill, dDepthDia1, dDia1/2);
	bm1.addTool(drLongbm);

	//Metallparts
	MetalPart mp1 (ptDriBm + dDisDia1 * vDir, ptDriBm1 + dDisDia1 * vDir, dDia1/2);
	MetalPart mp2 (ptDriBm, ptDriBm + dDepthDia * vDir, dDia/2);
	MetalPart mp3 (ptDriBm1, ptDriBm1 + dDepthDia * vDir, dDia/2);

	//hardware
	Hardware( T("Spannschloss"), sName , 0, 0, dDia1, 1, T("Steel"));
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H4GH#^5.S'9B[6_NG\J+
M,.5]@VM_=/Y468<K[!M;^Z?RHLPY7V#:W]T_E19AROL&UO[I_*BS#E?8-K?W
M3^5%F'*^P;6_NG\J+,.5]@VM_=/Y468<K[!M/?CZG%%F%F&T^WYBBP6_JZ#:
M?;\Q18+?U=!M/M^8HL%OZN@VGV_,46"W]70;3[?F*+!;^KH-I]OS%%@M_5T&
MT^WYBBP6_JZ#Y?4_E_\`7HT#3^O^'#Y?4_E_]>C0-/Z_X</E]3^7_P!>C0-/
MZ_X</E]#^?\`]:C0-/Z_X8/E]#^?_P!:C0-/Z_X8/E]#^?\`]:C0-/Z_X8/E
M]#^?_P!:C0-/Z_X8/E]#^?\`]:C0-/Z_X8/E]#^?_P!:C0-/Z_X8/E]#^?\`
M]:C0-/Z_X8/E]#^?_P!:C0-/Z_X8/E]#^?\`]:C0-/Z_X8,C^Z*+A==@R/[H
M_6BX7\OS#(_NC]:+A?R_,,C^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,,
MC^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,-WH!^5%PN&X^WY"BX7_`*L@
MW'V_(47"_P#5D&X^@_(47"[_`*2'`CIP2?:GY%7Z$=20%`!0`4`%`!0`4`%`
M!0`4`%`"@9H`<IZA>..M4GV*3[";F_O'\Z5V+F?<-S?WC^=%V',^X;F_O'\Z
M+L.9]PW-_>/YT78<S[B$YZTA"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H&:`
M%)`Z?B:?H/;81?O#ZT+<%N)2$%`!0`4`%`!0`4`%`!0`4`*!GDG`IV&D!/;M
MZ47"XJ_>`]>*%N$=QM(04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H&
M:``D8P/_`-=.X[]@`+'`&:$K@DWL.\I_3]:?*RN20K1L6)`[TW%W!P=Q/*?T
M_6ERL.20&-AU'ZT<K%R,:012L)JPE(04`%`#E7/<#ZTTKC2N+Y?^TOYT^7S1
M7)YH41^K+^='+YAR]VA"F?XE_.BWF@Y?-`4P,[EHY?,3C;JAOW6'MS2V8MF!
M&"1Z4/0&K,2D(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`';6
M_NG\J=F/E?8-K?W3^5%F'*^P;6_NG\J+,.5]@VM_=/Y468<K[!M;^Z?RHLPY
M7V#:W]T_E19AROL&UO[I_*BS#E?8-K?W3^5%F'*^P;3[?G18+,-I]OS%%@M_
M5T&T^WYBBP6_JZ#:?;\Q18+?U=!M/M^8HL%OZN@VGV_,46"W]70;3[?F*+!;
M^KH-I]OS%%@M_5T&T^WYBBP6_JZ#;ZL*+!;S#`_O#]:+!;S_`##`_O#]:+!;
MS_,,#^\/UHL%O/\`,`H/\0HL.WF(3G@#`HN)L2D(=P%&2>>>E5I8K2PHVD<D
MG'M1H-6MU%;9GG=T%-\OF#Y?,3]W_M4O=\P]WS`[0O`//O1I8'9+J)P5(`/K
MUHTL+1H;4DA0`4`/.!@8/3UJG8IVV%4KM)VYV^IIJUBE:U[;"%E/5/UI77;\
M1<R[?B&Y/[GZT778+Q[?B*648&S]:;:[`VNWXB$J5SM(QQUI730-IK8&(W?=
M'/-#>HFU?83(_NC]:5Q7\OS#(_NC]:+A?R_,,C^Z/UHN%_+\PR/[H_6BX7\O
MS#(_NC]:+A?R_,,C^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,-WH`/PHN
M%PW'V_(47"_]60;C[?D*+A?^K(-Q]OR%%PO_`%9!N/M^0HN%_P"K(-Q]OR%%
MPO\`U9!N/M^0HN%_ZL@W'V_(47"_]60;C[?D*+A?^K(-Q[''TXHNPYF&YO[Q
M_.B[#F?<-S?WC^=%V',^X;6_NG\J+,.5]@VGV_,46"W]70;3[?F*+!;^KH-I
M]OS%%@M_5T&T^WYBBP6_JZ#:?;\Q18+?U=!M/M^8HL%OZN@VGV_,46"W]70;
M3[?F*+!;^KH-I]OS%%@M_5T&!_>%%@MYA@?WA^M%@MY_F&!_>'ZT6"WG^88'
M]X?K18+>?YA@?WA^M%@MY_F&!_>'ZT6"WG^88']X?K18+>?YA@?WA^M%@MY_
MF&!_>'ZT6"WG^887U/X"C0-`^7U/Y?\`UZ-`T_K_`(<5=NX<G\O_`*]-6N-6
MO_7^8GR^I_+_`.O2T%I_7_#BA01G)_$=:=AV0,!Q\P'`H:!H%`SC<,8H2&DN
MXI5<#Y^WI3:7<&EW_`3:G]_/X4K+N%H]P;:,#!X'K_\`6H=@=OZ_X8%QDX!Z
M'O0K"5OS_(94DA0`4`/;;N/)Z^G_`->J=KE.U_Z_S%CQ\W)QCGBG&VI4;:^@
MG[O_`&J7N^8O=\QP$8]3QTIVB-*(C,NXY3OZT-J^PFU?;\0!4@X7''K2NNP7
M7;\1&V\'!Y'K_P#6H=A.W]?\,)\OH?S_`/K4M!:?U_PP9']T?C1=!==@R/[H
M_6BX7\OS#(_NC]:+A?R_,,C^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,,
MC^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,`2?NJ/RS3UZ#5^B%^?^[_X[
M1KV_`?O=OP#Y_P"[_P".T:]OP#WNWX!\_P#=_P#':->WX![W;\`^?^[_`..T
M:]OP#WNWX!\_]W_QVC7M^`>]V_`/G_N_^.T:]OP#WNWX!\_]W_QVC7M^`>]V
M_`/G_N_^.T:]OP#WNWX!\_\`N_I1K_6@>]Z?@)M/M^8I6)M_5T&!_>%%@MYA
M@?WA^M%@MY_F&!_>'ZT6"WG^88']X?K18+>?YA@?WA^M%@MY_F&!_>'ZT6"W
MG^88']X?K18+>?YA@?WA^M%@MY_F&!_>'ZT6"WG^887U/X"C0-`^7U/Y?_7H
MT#3^O^'#Y?4_E_\`7HT#3^O^'#Y?4_E_]>C0-/Z_X</E]3^7_P!>C0-/Z_X<
M/E]3^7_UZ-`T_K_AP^7U/Y?_`%Z-`T_K_AP^7U/Y?_7HT#3^O^'#Y?4_E_\`
M7HT#3^O^'#Y?<_I1H&@?+Z'\_P#ZU&@:?U_PP`J"#@\>_P#]:BZ&FE_7_`%(
M52<@_3--I(;27]?\``1G<0?SHTW#3<&4DC`/0=J&F)I_E^0*K;A\IZ^E"3N"
M3N!4[1TS]:+:!9V$VGV_,4K"M_5T#]?P'\J&$M_N_($^^OUH6X1W0VD(*`"@
M![*=QZ=?6J:U*:U_X(L:_.,XQ]:(K4<5J&PCZ_0T^6W],?+;^F`0CZ_0_P"%
M'*T'*U_3_P`@;=N.%[_W:'>__`$[WV_`%W9^[V/\-"O_`$@5^WX`=V!P!]0!
M1K_5@=[?\,)\W^S^E+7R_`-?+\`^;L0/H0*-0U_IH/G_`+W_`(]1KW_$/>[_
M`(A\_P#>_P#'J->_XA[W?\0^?^]_X]1KW_$/>[_B'S_WO_'J->_XA[W?\0^?
M^]_X]1KW_$/>[_B'S_WO_'J->_XA[W?\0RW=\?C1KW_$->_XAD_\]/YT7??\
MPN^_YB'GJX/YT;]?S$]>OYA@?WA^M*PK>?YA@?WA^M%@MY_F&!_>'ZT6"WG^
M88']X?K18+>?YA@?WA^M%@MY_F&!_>'ZT6"WG^88']X?A19!9=P^7U/Y?_7H
MT#3^O^'#Y?4_E_\`7HT#3^O^'#([+^9HN@NNP9']T?K1<+^7YAD?W1^M%POY
M?F&1_='ZT7"_E^89']T?K1<+^7YAD?W1^M%POY?F&1_='ZT7"_E^89']T?K1
M<+^7YAD?W1^M%POY?F&X^@_*BX7#<?;\A1<+_P!60;C[?D*+A?\`JR#<?;\A
M1<+_`-60;C[?D*+A?^K(-Q]OR%%PO_5D&X^WY"BX7_JR#<?;\A1<+_U9`"QZ
M#GV%%WT'=O87]Y_M4_>\Q^]YA^\_VJ/>\P][S#]Y_M4>]YA[WF'[S_:H][S#
MWO,3&/O=?2EZD^HA.:0A6['U%-C8@.#D4A#F'!'HW^?Y53_4I_K_`%^0RI)'
M-V/J*;&QM(0K?>/UIO<;W$I""@!S?>^O--[C>X)]\?6A;A'<7:5Z$9^M.UBK
M-?\`#B;3[?F*5B;?U="LISV_.FT-K7_@@JG<.G7UH2U!+7_@AM^49(Z^M%M`
MMH)@?WA^M*PK>?YA@?WA^M%@MY_F&!_>'ZT6"WG^88']X?K18+>?YA@?WA^M
M%@MY_F&!_>'ZT6"WG^88']X?K18+>?YA@?WA^M%@MY_F&!_>'X46067</E]3
M^7_UZ-`T_K_AP^7U/Y?_`%Z-`T_K_AP^7U/Y?_7HT#3^O^'#Y?4_E_\`7HT#
M3^O^'#Y?4_E_]>C0-/Z_X</E]3^7_P!>C0-/Z_X</E]3^7_UZ-`T_K_AP^7U
M/Y?_`%Z-`T_K_AP^7U/Y4:!H'R^A_/\`^M1H&G]?\,'R^A_/_P"M1H&G]?\`
M#!N/M^0HN%_ZL@W'V_(47"_]60;C[?D*+A?^K(-Q]OR%%PO_`%9!N/M^0HN%
M_P"K(-Q]OR%%PO\`U9!N/M^0HN%_ZL@W'V_(47"_]60;CV./IQ1=AS,-S?WC
M^=%V',^X;F_O'\Z+L.9]PW-_>/YT78<S[AN;^\?SHNPYGW#<W]X_G1=AS/N&
MYO[Q_.B[#F?<-S?WC^=%V',^X;F_O'\Z+L.9]Q"Q/4DT787;$I""@`H`*`'-
MV/J*;&QM(0X_=7\J;V&]D-I"'GG=^!_S^=4_^#_7WEOK\G_7WC*D@<?N@_A3
MZ#>PVD(<WWOKS3>XWN-I""@!S=CZBFQL0'!R*0A9!AS52W*GHQM22.;L?44V
M-C:0A[?Q?[W^-4^OK_F4^OK_`)C*DD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@!Q^ZOY4WL-[(;2$._@'L:?0?0;2$/ZCZK_+_P#55?Y?U^1?^7Y?\,,J
M2!W\'T-/H/H-I"'-V/J*;&QM(04`./W5_*F]AO9#:0A\GWLGN`:J6]RI;W&5
M)(X_=!_"GT&]AM(0\_Q>X!_E5=_Z[%OKZ?Y#*D@*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@!W\`^M/H/H-I"'#[A^HI]!]!M(0\=OH1_G\ZI?YEK_`#_K
M\1E20.'W3^=/H/H-I"''[H/X4^@WL-I""@!Q^X/J?Z4^@^G]>0VD(>_(4^V*
MI]"I;)^0RI)'?P?0T^@^@VD(?W'NM5_D7_D,J2`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`'#[A^H_K3Z#Z?UYC:0AR]&^G]::&NO]=1M(0]?X?9JI=/4
MM=/494D#EZ-]*:&NHVD(=_!]#3Z#Z#:0@H`</N'ZC^M/H/I_7F-I"'L?W:_C
M5/9%/X5\QE22.'W3^=/H/H-I"'CG;^7^?SJET^[^OO+73[OZ^\94D!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.'1OI30ULQM(0Y>OX'^5-#7^?Y#:0AP
M^X?J*?0?0'^^WUH>X2W8+U_`_P`J$"_S_(;2$.'W#]13Z#Z#:0@H`>$^0DD`
M'UH3W*2T$VC^^OZ_X4KBL.P/+QN'7W_PJK^[\ROL_,;M']]?U_PJ;DV%51AO
MF'3W_P`*:ZC2W$VC^^OZ_P"%*XK#@``#N'!SW_SVJKZ?,I:?>(0H."QX]O\`
MZ])W3):2$PG]YOR_^O2U#0,)_>;\O_KT:AH&$_O-^7_UZ-0T#"?WF_+_`.O1
MJ&@H52<`L3_N_P#UZ+L+(1U"D8.<BA.X-6&TQ!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y>I
M'L::&AM(0Y/OCZTUN..XVD(<O1OI_6FAKK_74&Z_@*&#W!/OK]:%N$=T-I"'
M+T;Z?UIH:Z_UU&]>E(0[[O\`O?R_S_GGHMQ[#EY1L^O_`-?^E-;_`"_(:V_K
M^NA'02/7_5O^%4MF4OA?R&5)(Y>OX'^5-#7^?Y#:0AP^X?J*?0?0'^\??FA[
MA+<;2$%`!0`H&:`%)`&%Z=SZTA@?]6OU/]*.H=!M,04`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`.7[P'KQ36XX[C:0A0<$'TH!:`PPQ'H:;W&]&*O7\#_*A`O\_P`@;H#[4,'T
M$!P<BD(&&&('K3>XWN*G+?@:$$=_O_(,@<+SZFI`;3$/CY##_/I_6A;K[BH_
MU^7ZC*"1R#.[Z52Z^A4=;^@VI)')]\?6FMQQW&TA#EZ-]/ZTT-=?ZZ@W4'V%
M#!C:0@H`4+GD\"E<8%L\#@46`2F(=_RS/L?\_P`J74?0;3$%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*%)Z4TFP%V
M<XR/SI\OF@_KH(5(ZBDXM`)2`*`"@`H`53A@3ZTUN-;@1@X-(0E`#F^\3Z\T
MWN.6X)]\?6A;A'<#]T?E1T![#:0AQ&6_4TY%/<4$;@%&!GGWI16NH+<902%`
M#XC\Q^G\N?Z4=4_,J.XTC!P:"14Y;`[@U4=RH[V&U)(H.#D4`###$#UIO<;W
M%7K^!_E0@7^?Y`W1?I_6A@^G]=1M(0X`8RW3M[TAB$YIB$H`*`'#E&'T/^?S
MI=1]!M,0H&?84TKBN.^4=LU7NH?]?U_2`$?Q`8H3[AH)@'[I_"E9/8+#:D`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!P&.2/PJTK:L0
M%CZTG(=^@G3ZTMA"AF]::;[CO8",C([=:'KJ@&U(!0`4`%`#G^^?K3>XY;C:
M0AS=CZBFQL0'!R*0AS#@@=F_S_*J?ZE/]?Z_(:%SR>!ZU%Q6'.<@>F.E4^XV
M-!P<BD2###$#UIO<;W$I"')]['J"*3V&@?[Y^M4]PEN"'#CZT1W''<0C!P:1
M(E`#F^]]>:;W&]P3[X^M"W".X'[@^I_I1T#I_7D&-O7KZ?Y_E^=3N&PA.3DT
MQ"4`%`!0`Y/XAZC_`.O28T`'<U:75DMBO@$#T'2JE9!8;[FH\V`=31N,.G3K
M1L(4\KGN.*>ZN,;4@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`#@,'W_E5I6_K80K9P`._/UIOL@Z:C>GUJ-@`>]`PY/04:O80Y01USS[5230
MTQI4YZ&DXNXKAM/H:7*^P70;3Z&CE?8+H-I]*?*PN.9&)X'84W%EM/\`+\A/
M+;^[2Y&*S[/[A2C8'':FXL;3LM']PFQO2ER,EZ;C]N02>Y!IN,BFU:XTJQ[4
MN1DWN!1B!@4W!CW2M_7]7$V-Z4<DB;H5E).<=:'!C<E<38:.1BNARH0P)QP:
M'3=@4D!C)/;H*;@QMW?R7Y`(V!!R./>CD8UI_P`.O\P:,EB<CKZT.#;"6[_S
M7^8GEMZC\Z/9L7];K_,5D)P>.E#@P<OZ_`0(P.011[-BYAVW`.WKGCVH=-L?
M.N@WRSZBCV;%<-H_O"ERKO\`U]XKAM']X4^1=PNPVC^\*.1=PNPVC^\*.1=P
MNQ57#<'FGR(+L0GYL#KZT-ZV_$.@C?>)/Y&H>]V4]Q.II;@'THOV`,8ZT6[@
M*N2?7/!JHW;#8;4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H&3Q
M0E<!V-O7CWK2RC_G_E_F+4"I]L>U#5_0+-"-TR/I2D"0GN:D8=31N`HP!U_2
MJ5DON$/!R!R>:M.Z_P"&%8">>O\`*FWK_P`,*W]:B;O<_I2YO/\`(+?UJ+S[
M_I3U\_P`0@^_YTFGY_>@T''T]J?]=325OP_(;^!_,TOZZ_Y&8O\`#T/7U-']
M=2OL_,3\#^9H_KK_`)"_KH._PH7];_Y!;^M!/T^I-%_ZNPZBY&WJ/SIW_JY7
M3_@=[?\`!$R,`\?G2NOZ;)_K87C/)[=C2O\`US,+?U83:O4'/X?_`%ZGKT^^
M_P"8^G7[A,CT'^?QJKKR_#_,0]ADX`R2?2BZMT_#_,N6RW_KY#20#G@'KFBZ
MZV^[_@DN]_Z_R!RI;.1^(HNO+[ARO?[OR$RO^S_WS1>/E]Q*NAVY<`G'Y4[Q
M_I&G,[?\-_D)N3T'Y?\`UJ+P_I"YO+\O\AQ9><CW-"</Z0^9]OR_R$)7)'>B
M\=OT$]^OWC0?0Y^@_P#K4D^WX+_@$!D_[7Y4[^OW(5O0,G_:_*B_K]R"WH.Z
M=<GVJMNX[+K_`%_E_6@`DL,`XSWJ7)]F-+4:2/<?6DW\OZ_K_AQV73^OZ_IB
M,O<_C4RCU8#2?RJ;@'3ZT;"#W-'FQCE/4],#BJCW[`,J`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`?G9P*TORZ!M_7Y#3ZFI\V(`3G.:2[CO;8<&
MSP1]*M2OH,;@DG/;K46;)#/&!1?HACEXSZ^E5'03W'#WS6B\[_B2)^!_,TOZ
MZ_Y!_70/P/YFC^NO^0?UT#`]!^=*R\OO8]1,#MM_.BRZ6^\+DAQGI^-7;R+;
M7GU_K;S#:OH*++R%[O?\7_\`(B[4"GIUJ-6[))>J_KN/W;;]>_\`P`VIZ?Y_
M*GROR^[_`((O=[_B_P#(`!UVX&#U_P`BHE?^DNOWC5OZ?_#"%0%SM'TV_P#U
MZF-V]?R3_0'9+^O\P`!4\`8]%JOA:_5?\`2U7^7_``XTXP.!CZ55OZL3?^KB
ME3@?+_X[4J4>Z^X=GY@5PWTZ`BG%-ZJWR7ZV!Z:"8;U_S^5:6E_7_#$Z$@^Y
MG`]*S?-S6_R\]=C31Q_K_,4[02-OTYJ4YNSOVZ=P:CM882>,#'Y?UK1IOO\`
M@B6]MMOU8B@D]2!ZG%$K[:_@);]!3DCC/7VI*ZT=_P`"FM.GWB8/O^E5KY_@
M+E]/O#!_3VHU\_P#E]/O`YR>M/7S_`'H^GYB`>Y_&DEZ_P!>C)N&#_DT[/\`
MIL!0.O\`C1;^KL:[ACU_G1;^KL0A&1T''O2<;K_AP3&R'#G'6LKVMZ?UN5N(
MG.1V/%$>P]Q=N/N\T[6V#<;C'6IMW`4*6YQQ32;U"P,<#&<_2AOH`VI`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`')][/IS51WN"W$Z=>M+;<-P]S1Y
ML`)H;`.GUHV$/SN`)&:N]T4WU_K^O\Q,+SM)!'K2LNG]?U_PPG_7_#@`%'K3
M22$]0\P^@H]HQ<H>8?:CVC#E0>8?:CVC#E0>8?:CVC#E0F\TO:,?*AP+%>#T
M-'.[%):?UU`R$#`/XU/-)[BT6P*S8;GM_44.;T_KHP26H;F!YY/I1[27<++J
M/5CN7D$EL$CM4MMQL4EK?K<8KL5;GH/ZBJ<W=$V!7;:W/;^HH<W=?UT8):!^
M]QC#?E1[36]U^`<HN)-H^4YSSQ1[1WW_`"#D\AI$A[-^5'/YARAROWB<^G^?
M\_SI<S>S"R6Y*=WE#Y26Z]/K4\VN_P#6A;7NVL-P_FJ<-CC/Z4<WNVOW%;6_
MH(1A5+%AZCO5\SMH#2LKC"Q/0D#ZT7?<D4$[#R>HHYF/H-W'U-',^Y-D/!)"
M\]<C\?\`)HC)WM<I)#-Q]31S/N39"4AA0`\8V<^M6K<OS#^OS&\DU.K#8,XX
M'YT7ML(<_P![)]!_*E%:%/<;U-/<0XGG/.XU;?5;BU>X=>O)HWWU_KJ(0MQ@
M4G+HAV&U`PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`')U],BJCN`F
M,=?RI6MN`<DT:L`Z=.M&P@QZT6[C'`97ZFJ2N@>FH=!3V7]?U\_N)&DYJ&[E
M"4@"@`H`*`"@!ZDA&P2#P?\`/YTGN-;";W_OM^=%D%V/BD;>,L2!GO[4I)6&
MF[C5!63'?D?TIO5"6C%$C["=QSD=_K2Y4.[L+O;S'&XXY[T65KA=W^\1'8G[
MQZ'O[4-($V1U1(X?ZMOJ/ZTNH^@VF(<_\)]1_P#6_I20V2M@QL3U//\`(_UJ
M5_7X_P"2*>W]?UU(FZ(>^/ZFJ74ECI`-IQV<\4E?\$-_J1U1(Y>C?3^HHM<:
MZC:!#U/RJ?1N?\_A0M)%+IZC2,'!H)$H`*`')@Y![U4==`6XA]*3[`'3ZT;"
M%89VGU'-)7;&Q.O`I[Z(![8S].,UII_P12W&$YX'2H;N%A*D84`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.89^8?C5-7U0-B>PI`'3K1MN`=>
M31YL![$``>W2K;27Z`QA.3S6;=P$H`*`"@`H`*`"@!R<AA[4F-#:8AT?WU'J
M<4GL-;CB<39/3=G\*70?4:!C>#U`_J*J_P"(NX\\S>F[^HJ>G]=!O<9'_K%^
MM-["6XVF(<OW7^G]128T-IB'-RJG\/\`/YTEN/H2C#1G/]W_`#_Z#4]?Z[_\
M$K=?U_70B/**?J/\_G5=2>@]AD.WT)_&A.RM_6@WL_D14R1R?>_`_P`J3&AM
M,0X?ZMOJ/ZTNH^@/]\_6J>X2W&TA!0`4`/\`O<C`:KWU6_\`6P;C=I'7BIL#
MT'$%D7'KC_/YT*[=D`?=Y/'MWJMOZU8;#22:ENXDK"4AA0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*"133L`H*GV/YTU;^M0T``9R31;JV
M(4L!]T?C3;70?I_7]?TQE0`4`%`!0`4`%`!0`4`.CY;CT/\`*DQH;3$*#@@C
MM0`^8;9".V!BIB[HJ6C`\2N,>M-:H.K^8$@,C>P_3_\`51TL'9C.4;W!HW0M
MA7&'8#H#0M@>X)]X_0_RH8(;3$._Y9CV)_I2ZCZ$L8W*`/0_U_Q%2]_Z_KH4
ME?\`KU_S(NL?T/\`/_\`55=2>@[!()'=/Y?_`*J$/_(CIDCD^^ON:-M6-;C:
M!#E^Z_T_J*3&@;K^`_E5,'_E^0VD(*`"@`H`<'(XZCTJN9@M!0?DR.,''Y__
M`*J7,]D%M!E(`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`='_K%^HI/8:W&TQ!0!)-U4^HS^9-
M3$J0?\M5'J`/THZ?>'41L;$/U'^?SIH3V0DGWV/J<T+8'N#_`'B?7G\Z%L#W
M"/\`UB_7%#V!;C:8AP_U9^H_K2ZCZ$D/10.I/^%3+^OQ*C_7X$8^XP[C!_I_
M6JZD]!RG@>FTC^M*U_S&O\R.J)%!P01U%``V`Y`Z9HVW&]Q4ZGZ'^5)@@;HO
MTJF#Z#:0@H`*`"@`H`<.8V]L'_/YTNH^@VF(*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%!P<C
MJ*`%?AVQZFDMAO<;3$22?<0^O_UJE;LI["$XV'OC^IIK1BVLQ74!"`>C$?Y_
M*A=_0;6GS&OU'T'\J$)@_P#"?4#_``_I0@8@."".U,0,,,0.QI+8;%7[K_3^
MHH8(=$<*Q'^>#2>_]=T./]?B!^_(/7/\Z.B#JPC/W<=FQ^=/9ZA'IZD=,D*`
M'2??)'?G\Z2&]PC^^H]3BA[`MP/W1^55T#H-I""@`H`*`"@!R]&^G]128T-I
MB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`=)]_/J`:2&]QM,1(W,*^W_P!?_P"M4K?^O(KH
M-/W%/N13ZBZ#FY#GU(/YYH7]?@-]1K?=3Z?U-"$P;[JGVQ^M"W!C:8ATGWR?
M7G\Z2V&]P3J?H?Y4,$.A^]^7\Q2E_7W#B*?FE.!U7I^%'3Y_J&[_`*[#4.%)
M]&!_G3>XD-;[Y^M4]&#W$I"'/V/J/_K4#8@."".U`AS#&X?W6_S_`"H6J*>W
MS_K\AE!(4`%`!0`4`.3[Q^A_E28T-IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<_\)]1_
M]:DAL;3$2#F$CWS_`"_QJ?M?UYE=!O6/Z'^?_P"JGU%T'<E6QT*C],"E_F/_
M`"&G_5CZG^E/J+H!_P!6/J?Z4=0Z#:8AS]CZ@?X4D-A']]1ZG%#V!;@G4_0_
MXT,$2/CSUQZC^>/Z5*^$I_$1K]U_I_453)0LF-Y(Z'FF$MQE`AS?=7Z8_6BP
MWL-H$/;DM[X;_/YT1V_KT*[_`'_U]XR@D*`"@`H`*`'1_P"L7ZBD]AK<;3$%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`]A\B'/J/\_G2ZC>R&4Q$B?ZMQZ__7/]*E[HI;,:
MO*,/H?\`/YTWN+H.7H,=-I!_4_X47&OT8W_EF?8_Y_E1U%T`?ZL_4?UHZAT&
MTQ#F^ZI]L?K26XV(#@@CM3$/4`3;>V2/Z5+VN5U%E_@8'G'Z]?ZT1_K\@ET8
MG_+5QVYHZ+Y!U^\:^/E([BJO=_UV$QM`AQ_U8^I_I2ZCZ#:8AYY_%?Y?_JHC
MU7]=RO\`(902%`!0`4`%`!TZ4`.?AVQZFDMAO<;3$%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M#B/W0/H3_2EU'T&TQ$D7\0]5X^O2ID5$:O1AZBFQ(=&<;/\`>Q^>*'IK_6@X
M]/4:O*L/Q_S^=#W%T!?NO]/ZBA@AM,0X_P"K'U/]*74?0;3$2,0)MW;(/]:E
M;6*ZBRKA%^I']/Z4HO4)+03_`);#WQG\>M/H'4:WW%/X55A/9#:!#A_JS]1_
M6EU'T&TQ#QT7Z$?CS_C1'?\`KL4O\QE!(4`%`!0`4`%`#G^]GU`-);#8VF(*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`'#_5M]1_6EU'T&TQ$D/^L&>G?^=3+8J.XU.&QWP1^E
M-["0Y"%4DC.&']:3U&A?EWNN#W[^G/I[4.[U#2[$0KD\'H>__P!:AW!6&Y3^
MZWY__6IZBT%X\LX!'(ZGZT=0Z#*8AS]0?4"DALDEY0GMN_Q/]:F._P#7D4]A
MA."C=\?RX_I5=T3YBLJJIR"0&(ZT78WM\QN4_NM^?_UJ-1:#E*X;"]NY]Q]*
M5F-#=P_N+^O^-.PKC@<A,`#YNWX4X_%]PUT]2.@D*`"@`H`*`"@!S_PGU'_U
MOZ4D-C:8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`<I^5Q[?U%)_U^(ULQM,0Z/[X'KQ^=)[#
M6X_8WGYVG&[KCWJ;KE^0[._S$6-BA!&WD=1]:;:N"3L/,8,I(9><\9]12OIL
M^A36HU(\,/G0_C0Y:;,E+T&;1_?7]?\`"JN*PN`(S@@\CI^-'4.@RF(<WW5^
MG]320V2GYHR!CH#S^'_UZG9_UYE=/Z\AC(2J\CCCJ/\`'WIIZBMH2,H*'<<`
MG=Z]:$]/Z\RK:?,CV1_\]?\`QVB[[$V7<5509Q)G@\;:3;[`DNXS"?WF_+_Z
M]5J+05L!%P3U/4?2A;@]A'^^WUJGN$MV-I""@`H`*`"@!S<JI_#_`#^=);CZ
M#:8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`';6_NG\J=F/E?8-K?W3^5%F'
M*^P;6_NG\J+,.5]@VM_=/Y468<K[!M;^Z?RHLPY7V#:W]T_E19AROL&UO[I_
M*BS#E?8-K?W3^5%F'*^P;6_NG\J+,.5]@VGV_.BP68;3[?F*+!;^KH-I]OS%
M%@M_5T&T^WYBBP6_JZ#:?;\Q18+?U=!M/M^8HL%OZN@VGV_,46"W]70;3[?F
M*+!;^KH-I]OS%%@M_5T&WU846"WF&!_>'ZT6"WG^8Y."?F'(/K2>WW?F->OY
MC<#^\/UIV%;S_,55(.X$''-'+=#2ZCI8VWG"D@8[>U1%JP-.XK1NV["]6/\`
M];^M)22^X;3_`!%\IO,0XX&,\T<RM]X^75#/)D'1?UI\R)Y6#H0YZ#VR*$]`
M:U$8;4`XY.>O^?>FM6)Z(93$./\`JQ]3_2EU'T)%^XH]?TZC^M2]_P"O(:V_
MKS&E#L`XR"<\BG?4+:$C*2,%E'R@=?2DGO\`?_7WE6T(_*_Z:)^=/F\F3R^:
M')'AN77WP:K==1J(W8@ZR?\`CIHNO/\`#_,5EW_`1PH(&3P,=*%;^O\`AP=@
M;;GJ>?;_`.O5.P.U_P"O\Q/E]3^7_P!>EH+3^O\`AP^7T)_&C0-`^7T/Y_\`
MUJ-`T_K_`(8/E]#^?_UJ-`T_K_A@^7T/Y_\`UJ-`T_K_`(87Y=@X/!]:6E_Z
M_P`AZ6_K_(3Y?0_G_P#6IZ"T_K_A@^7T/Y__`%J-`T_K_A@^7T/Y_P#UJ-`T
M_K_A@^7T/Y__`%J-`T_K_A@R.R_F:+H+KL&1_='ZT7"_E^89']T?K1<+^7YA
MD?W1^M%POY?F&1_='ZT7"_E^89']T?K1<+^7YAD?W1^M%POY?F+^\_VJ?O>9
M7O>8?O/]JCWO,/>\P_>?[5'O>8>]YA^\_P!JCWO,/>\Q-I]OSI6)LPVGV_,4
M6"W]70;3[?F*+!;^KH-I]OS%%@M_5T&T^WYBBP6_JZ#:?;\Q18+?U=!M/M^8
MHL%OZN@VGV_,46"W]70;3[?F*+!;^KH-OJPHL%O,,#^\/UHL%O/\PP/[P_6B
MP6\_S#`_O#]:+!;S_,,#^\/UHL%O/\PP/[P_6BP6\_S#`_O#]:+!;S_,,#^\
M/UHL%O/\PP/[P_6BP6\_S#"]V_(4:!9!\OJ?R_\`KT:!I_7_``XZ/:)%Y)[=
M*3M8:M<3"CDD_E5674++K<!C.[)P/;_Z]&FXU;?^OS%;:54L2#CL*S5Q#G\K
M/._H/2DN;R!V\P81;5)WXQQTI^]Y#=K"/Y6]L[\Y]J2YK=!.U^HC&+:``YQT
MZ4US>0:#&.3[=JI$B4`.'^K/U']:74?0</\`4G\?_9:77^O,?3^O(57&"Q7)
M!!Z_K_GO0UT!,<K+QA.JGO\`7BEKK\OT*378:6C&/W?_`(]56:ZBNET`L@_@
MY_WJ:36["Z0UG4G(09]SFA?UO_F*Z[";L]5'Z_XT[^0K^7Y_YCCD@$)GCWI[
M]"M];?F)@_\`//\`G19]OS"S[?F&&[)C\*->WX!KV_`/G_N_^.T:]OP#WNWX
M``Y_A_046?\`2"TGT_!"[9/[H_(4[2_JP^67;\A=K[3P,Y'8>]*TK_\`#!:7
M]6$VR?W1^0IVE_5@Y9=OR#;)_='Y"BTOZL'++M^0;9/[H_(46E_5@Y9=OR#:
M_P#='Y"BTOZL%I?U83YNQ`^A`I:_U86O]6#Y_P"]_P"/4:]_Q#WN_P"(H#?\
M]`/^!4]>_P"(:]_Q##?\]!_WU19]_P`1V??\0PW_`#T'_?5%GW_$+/O^(8;_
M`)Z#_OJBS[_B%GW_`!##?\]!_P!]46??\0L^_P"(G[O_`&OPI>[YB]WS#]W_
M`+5'N^8>[YA^[_VJ/=\P]WS#]W_M4>[YA[OF'[O_`&J/=\P]WS#]W_M4>[YA
M[OF'[OMG\:/=#W?,,IZ?I_\`7HT_K_APO'^O^'#*>GZ?_7HT_K_APO'^O^'#
M*>F?\_6BZ_K_`(<+Q_K_`(<-R?W/UHNNP7CV_$-R?W/UHNNP7CV_$-R?W/UH
MNNP7CV_$-R?W/UHNNP7CV_$-R?W/UHNNP7CV_$-R]D_6BZ[!==@WC^[_`"_P
MHNOZM_D',OZM_D&__97\J.;R0<WD@W_["_E1S>2#F\D&_P#V%_*CF\D'-Y(-
M_P#L+^5'-Y(.;R0;_P#87\J.;R0<WDA"Y/91^%*XN;T^X-Q]OR%%Q7_JR`.0
M0>./:ANX<S_I#F)5CECP>!FA-VNRFVNHTNQ[G\Z.9BYF*6;8IW'J1UI7=PN[
M"DG"L6."/7\*:;'=[B,Q9%SZG^E)N[_KS$W="/\`>'T'\J2$QM,04`%`#E^Z
MX]L_K2>Z&AT?W#[?X&D]_P"NZ&MOZ[#5^Z_T_J*;$AR?P?[Q'\J3TOZ?YC70
M/G']XFM?>\RO>7<3]Y_M4O>\Q>]YA^\_VJ/>\P][S%_>#GYB:?O+N/WEW$R_
M=L?CBEJ+WOZ8FT^WYBE8FW]70;3[?F*+!;^KH-I]OS%%@M_5T&T^WYBBP6_J
MZ#:?;\Q18+?U="JIPW3IZ^XI-?U<:7]7$VGV_,4["M_5T&T^H_.BP6#`_O#]
M:+!;S_,,#^\/UHL%O/\`,,#^\/UHL%O/\PP/[P_6BP6\_P`PP/[P_6BP6\_S
M#`_O#]:+!;S_`##`_O#]:+!;S_,,#^\/UHL%O/\`,,#NWY"BR"R[A\OH?S_^
MM1H&G]?\,'R^A_/_`.M1H&G]?\,&1_='XT70778,C^Z/UHN%_+\PR/[H_6BX
M7\OS#(_NC]:+A?R_,,C^Z/UHN%_+\PR/[H_6BX7\OS#(_NC]:+A?R_,,C^Z/
MUHN%_+\PR/[H_6BX7\OS#=Z`#\*+A<-Q]OR%%PO_`%9!N/M^0HN%_P"K(-Q]
MOR%%PO\`U9!N/M^0HN%_ZL@W'V_(47"_]60;C[?D*+A?^K(-Q]OR%%PO_5D&
MX^WY"BX7_JR#<>QQ].*+L.9AN;^\?SHNPYGW#<W]X_G1=AS/N&YO[Q_.B[#F
M?<-S?WC^=%V',^X2??.._/YU*![C:8A^/W?/8]/K_P#JHV97341CE5/U'^?S
MI=1/4!_JS]1_6CJ'0&Z+]/ZFA`QM,04`%`#D[CU!_P`:3&AT7)([<?X?UI2'
M$:GWC]#_`"IL2%0[5SZ,#_.A[@AK##$#L:%L#`#/2F(7[O3KZT]A[#:0@H`*
M`"@`H`*`"@!R=3]#_*DQH;3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^0<@^JBDM/Z^8V
M)PO49/\`*JV#8!RC>O!_S^=2]P#K']#_`#__`%4=0Z`OW''X_P"?SH>X+8#]
MQ3[D4=0Z#:8@H`*`'1_?`]>/SI/8:W%C."<>G\N?Z4,$*HVS8'3=BD]4-:,:
MOW6^G]138D*XS(<=#S^=-(;6HTGL*8K]A*0@H`*`"@`H`*`"@`H`=']]1ZG%
M)[#6XVF(*`"@`H`*`"@`H`*`"@`H`*`';6_NG\J=F/E?8-K?W3^5%F'*^P;3
MW&/KQ19ARL-I]OS%%@M_5T&T^WYBBP6_JZ#:?;\Q18+?U=!M/M^8HL%OZN@V
MGV_,46"W]70;3[?F*+!;^KH-I]OS%%@M_5T&T^WYBBP6_JZ#;ZD#\:+!8,#^
M\/UHL%O/\PP/[P_6BP6\_P`PP/[P_6BP6\_S#`_O#]:+!;S_`##`_O#]:+!;
MS_,,#^\/UHL%O/\`,,#^\/UHL%O/\PP/[P_6BP6\_P`PP/[P_"BR"R[A\OJ?
MR_\`KT:!I_7_``X?+ZG\O_KT:!I_7_#A\OJ?R_\`KT:!I_7_``X?+ZG\O_KT
M:!I_7_#BL<*I7TQFDM&QWML,H)'+T8>HI,:`?<8>X-'4.@)_$/4?_7_I0P0=
M8_H?Y_\`ZJ.H=!M,04`%`"J<,">QI/8:'*,2;>_(_I0]K@MP8XDW#_>_K0MK
M`][B@8=U[8(_+_\`52Z)CZV!VX7@$8'K]*I/2P-C<C^Z/UIW%?R_,,C^Z/UH
MN%_+\PR/[H_6BX7\OS#=Z**+A?R#<?;\A1<+_P!60;C[?D*+A?\`JR#<?;\A
M1<+_`-60;C[?D*+A?^K(-Q]OR%%PO_5D`<@@\<>U%_ZL@YG_`$A6.&(&.#Z"
MDI:#;_JR$W'V_(4[BO\`U9!N/M^5%PNPW-_>/YT78<S[AN;^\?SHNPYGW#<W
M]X_G1=AS/N&YO[Q_.B[#F?<-S?WC^=%V',^X;F_O'\Z+L.9]PW-_>/YT78<S
M[AN;^\?SHNPYGW&TA!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`#C_`*L?4_TI=1]!M,0Y/O?@?Y4F-`G(?Z?U%#Z`@3[P'KQ^
M=#V!;@.48?0_Y_.CJ'0;3$%`!0`4`2?\M\]MV:G[)74208(SZ?RX_I30F+_R
MV_WOZ_\`ZZ73^N@^O]=1K?=7Z?U--"8VF(*`"@`H`*`"@`H`*`"@`H`=)]\G
MUY_.DMAO<;3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#A_JS]1_6EU'T&TQ#H_\`6+]12>PU
MN"?>/T/\J&"!#AU)Z`T/8%N*!C>IZXH?0!E,04`%`!0`Y^H^@_E20V.F^]GW
M(_6E$<A,X=&[<?IQ_2CHT+K<&&%`/9C_`$IK<&,IB"@`H`*`"@`H`*`"@`H`
M*`'/U!]0*2&QM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.7[K?3^HI,:&TQ!TZ4`2?\O'_`
MOZU/V?D5]KYD=422?\MF]\XJ>GW%=2.J)"@`H`*`'-]U/I_4TD-CI/NK_GL*
M2W_KNQO^ON0UONH?;'ZTUNQ,<_1SZL#_`#I+H-D=42%`!0`4`%`!0`4`%`!0
M`4`.;[J_3^II(;&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y.I'J#28T-IB"@!['#Y'7@_
MC26PWN(XP[`=`:%L#W'#_7)_P'^E+H_F/K]Q'5$A0`4`%`#C_JU^I_I2ZCZ#
MF_U0_#^M);_UY#Z?UYC3_JQ]3_2GU%T''HWIM']*7^;'_D1U1(4`%`!0`4`%
M`!0`4`%`!0`X_P"K'U/]*74?0;3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#H_O@>O'YTGL-
M;C:8@H`<_P#"?4?_`%J2&P?[Q/KS^="V![@W1?I_4T(&$G^L;ZFA;`]QM,04
M`%`#O^69]C_G^5+J/H.',1_SW'^)I=?Z\Q]!H_U9^H_K3ZBZ#AT`]4/]32_S
M'_D1U1(4`%`!0`4`%`!0`4`%`!0`X?ZL_4?UI=1]!M,04`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`*IPP)[&D]AH&&UB/0XIK43$H`<>44_4?Y_.EU'T!_X3Z@?X?TH0,#]Q3[
MD4=0Z`_WL^H!H6P,;3$%`!0`Y>58?C_G\Z3W'T')S&1Z9_E_]:D]_P"OZZC6
MW]?UT&K]UOI_44V)#DZ+[DC_`#^=)C1'5$A0`4`%`!0`4`%`!0`4`%`#E^ZW
MT_J*3&AM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#I/OL?4YI+8;W&TQ#NL?T/\__`-5+
MJ/H#?=4^V/UH6X,.L?T/\_\`]5'4.@/_``GU'_UJ$#&TQ!0`4`.3^(>H_P#K
M_P!*3&AT7.1]/\/ZTI?U^?Z#B-3J1Z@TV)"H<`$_PL/\_I2?Z`AI&"0>U4(2
M@`H`*`"@`H`*`"@`H`*`')W'J#_C28T-IB"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<_4?
M0?RI(;&TQ#A_JV^H_K2ZCZ`?]6/J?Z4=0Z`.48?0_P"?SHZAT`\HI^H_S^='
M4.@VF(*`"@!R?>QZ@BD]AH6(X8_YZ$&E($"#$NT^N/Z4WM<%N(O*L/Q_S^=#
MW#H$GWV/J<T+8'N-IB"@`H`*`"@`H`*`"@`H`=']\#UX_.D]AK<;3$%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`YONI]/ZFDAL;3$.7[K_3^HI,:`?ZL_4?UHZAT!>C#U%#
M!!UC^A_G_P#JHZAT&TQ!0`4`.3AUSZBD]AK<$X;'?!'Z4/8$*3B;=VSFETL'
M4`,%E/H?TY_I3\P\A'ZCZ#^5"!C:8@H`*`"@`H`*`"@`H`*`%4X8$]C2>PT!
M&"0>U,0E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`X_ZL?4_TI=1]!M,0Y/O'Z'^5)C0+]U_
MI_44,$"?>_`_RH8(!]QA[@T=0Z#:8@H`*`"@"3_EX_X'_6I^S\BOM?,:_4?0
M?RIH3'=9C_M9Q^/2ET'U&M]U/I_4TT)C:8@H`*`"@`H`*`"@`H`*`"@!TGWV
M/J<TEL-[C:8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`=_P`LS[$?UI=1]!M,0Z/_`%B_6D]A
MK<$ZGZ'^5#!!'_K%^HH>P+<%^Z_T_J*&"&TQ!0`4`%`#G^\/H/Y4D-CIOO?G
M_,TH[?UV'+^OO#_EJA[<4='\PZ_<-/W!GKDC^5/J+H-IB"@`H`*`"@`H`*`"
M@`H`*`'/]X?0?RI(;&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y>58?C_G\Z3W'T&TQ"@X
M((ZB@!X&)MHZ9Q_2IZ%=2.J))#_KG_X%_6IZ+Y%=?O(ZHD*`"@`H`<W1?I_4
MTD-CI>5!]>?T%*/]?>QO^OP&M]U/I_4TT)CG_C]G_P`?\*2Z>@W^I'5$A0`4
M`%`!0`4`%`!0`4`%`#F^ZGT_J:2&QM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.3^(>H_\`
MK_TI,:&TQ!0`]CB0-]#_`%I+:P^MQK#:Q'H<4UJ)C_\`ELOOC-3T^\KJ1U1(
M4`%`!0`X\QK[9'^?SI=1]!S<Q@_3^H_H*2W_`*_KJ-[#3_JU^I_I3ZBZ#FY#
M#_9!_E_C27^8_P#@$=42%`!0`4`%`!0`4`%`!0`4`./^K7ZG^E+J/H-IB"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@!R?>`]>/SI/8:W&TQ!0`Y^Q]0/\`"DAL)/OD^O/YT+8'
MN*QP58=<?RX_I0NP".,.P'0&A;`]QM,04`%`#NL?T/\`/_\`52ZCZ#NL7T_Q
M_P#KTNO]?UT'T_K^NHW_`)9GV/\`G^5/J+H.'(QZI_(__6I?YC_R(ZHD*`"@
K`H`*`"@`H`*`"@`H`=_RS/L?\_RI=1]!M,04`%`!0`4`%`!0`4`%``#_V0"@
`








#End
