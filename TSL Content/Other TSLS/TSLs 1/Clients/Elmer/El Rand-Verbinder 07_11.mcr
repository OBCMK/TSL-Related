#Version 7
#BeginDescription
Version 1.8   05.03.2006   hs@hsbcad.de
   -mortise substituted by house
Version 1.7   29.11.2005   hs@hsbcad.de
   -Vektoren normalisiert
Version 1.6   29.11.2005   hs@hsbcad.de
   -Verbinder senkrecht zu female beam positioniert
Version 1.5   25.11.2005   hs@hsbcad.de
   -Bitmap gesetzt
   -nur für Beam.bIsValid
Version 1.4   11.10.2005   hs@hsbcad.de
   -aus T-Typ einen O-Typ
Version 1.3   11.10.2005   hs@hsbcad.de
   -die Höhe der Bohrung ist auf beiden Seiten verstellbar
   -der Abstand für diese Verschiebung ist von oben einstellbar
Version 1.2   10.11.2005   hs@hsbcad.de
   -lange Bohrung wird mit seitlichem Versatz verkürzt
   -die Seitenauswahl (Aussenseite) wurde verbessert
Version 1.1   10.11.2005   hs@hsbcad.de
   -Punkte und Vektoren so geändert, dass auch schräge Verbindung möglich ist
Version 1.0   09.11.2005   hs@hsbcad.de
   -fügt an zwei zu einander senkrecht stehenden Balken den Verbinder ein und erzeugt eine Zapfenverbindung
   -erzeugt an zwei zu einander senkrecht stehenden Balken  eine Zapfenverbindung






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
//setExecutionLoops(1);
// props
U (1, "mm");

double dDia = U(31);
double dDia1 = U(14);
double dDisDia = U(65);
double dDepthDia1 = U(41);
double dDepthDia = U(65);
double dDisDia1 = U(44);
//double dDis1Dia1bm = U(40);
double dDis1Dia1bm1 = U(40);
PropDouble dDisMorOut (0, U(36), T("Zapfenabstand außen"));
PropDouble dDisMorInn (1, U(8), T("Zapfenabstand innen"));
PropDouble dDisMorTop (2, U(10), T("Zapfenabstand oben"));
PropDouble dDisMorBot (3, U(10), T("Zapfenabstand unten"));
PropDouble dDepthMor (4, U(25), T("Zapfentiefe"));
//PropDouble dDis1Dia1bm01 (10, U(0), T("Bohrungsabstand male beam"));
PropDouble dDis1Dia1bm11 (12, U(0), T("Bohrungsabstand female beam"));
PropDouble dDisSide (11, U(0), T("seitlicher Versatz"));

String sArName[] = {T("Verbinder 07"), T("Verbinder 11")};

PropString sName (0, sArName, T("Verbindertyp"));

String sArOn[] = {T("Yes"), T("No")};
PropString sOn (1, sArOn, T("Bohrungen fertigen"));

PropString sDimStyle (4, _DimStyles, T("Dimstyle"));
PropInt nColor (1,171,T("Color"));

//restrict color index
if (nColor > 255 || nColor < -1) nColor.set(171);

Point3d pt0;

// _bOnInsert
if (_bOnInsert){
	_Pt0 = getPoint(T("Select point on outer side"));
	Point3d ptOut;
	ptOut = _Pt0;
	_Map.setPoint3d("ptOut", ptOut);
	
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
		
	showDialog();
		
	return;
}
pt0 = _Pt0;
Point3d ptOut;
ptOut = _Map.getPoint3d("ptOut");
ptOut.vis(3);

if (_Beam.length() < 2)	
	eraseInstance();
	
Beam bm, bm1;
bm = _Beam[0];
bm1 = _Beam[1];

// coordSys
Vector3d vx,vy,vz;
CoordSys cs(_Pt0, vx, vy, vz); 

vx = _X0; vx.normal();
vy = _X1; vy.normal();


//define direction from bm.ptCen() to bm1.ptCen()
Vector3d vDirBm = vx;
if (!(bm1.ptCen() - bm.ptCen()).dotProduct(vx))
 	vDirBm = -vx;
vDirBm.vis(_Pt0, 3); vDirBm.normal();

vz = vy.crossProduct(vDirBm);
vz.vis(_Pt0, 150); vz.normal();

//define direction from outside to inside
Vector3d vDir = vz.normal();
if ((bm1.ptCen() - ptOut).dotProduct(vz) < 0)
	vDir = -vz.normal();
vDir.vis(_Pt0, 1);

Vector3d vy1 = bm1.vecX().crossProduct(vDir);
if (vy1.dotProduct(vDirBm)<=0)
	vy1 = -vy1;
vy1.vis(_Pt0, 2); vy1.normal();

//Vector3d vz1 = bm
	
//define direction upwards
Vector3d vUp = vy;
vUp.vis(pt0, 150);

//find cross section of beams
double dWbm = bm.dD(vy);
double dTbm = bm.dD(vz);
double dWbm1 = bm1.dD(vy1);
double dTbm1 = bm1.dD(vDir);

Point3d ptPlane = bm1.ptCen() - dWbm1/2 * vy1; ptPlane.vis(3);

//find original _Pt0
Plane pnPt0 (ptPlane, vy1);
Line lnPt0 (bm.ptCen(), bm.vecX()); bm1.ptCen().vis(3);
_Pt0 = lnPt0.intersect(pnPt0, U(0)); _Pt0.vis(150);

//origin point for cut for bm
Point3d ptbm = _Pt0 + vy1 * dDepthMor;


//Cut for Mortise
Cut ctbm (ptbm, vy1);
bm.addTool(ctbm, 1);
ptbm.vis(0);

//Mortise
/*Mortise mbm(_Pt0+dDepthMor/2*vy1-((dTbm-dDisMorOut-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vy1,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kMaleEnd,_kRound);
Mortise mbm1(_Pt0+dDepthMor/2*vy1-((dTbm-dDisMorOut-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vy1,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kFemaleSide,_kRound);
	
CoordSys move; 
move.setToTranslation(dDisMorBot/2 * -vUp);
mbm.transformBy(move);
mbm1.transformBy(move);
move.setToTranslation(dDisMorTop/2 * vUp);
mbm.transformBy(move);
mbm1.transformBy(move);

bm.addTool(mbm);
bm1.addTool(mbm1);*/

//House
House hs(_Pt0+dDepthMor/2*vy1-((dTbm-dDisMorOut-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vy1,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kMaleEnd,_kRound);
House hs1(_Pt0+dDepthMor/2*vy1-((dTbm-dDisMorOut-(dTbm-dDisMorInn-dDisMorOut)/2)-dTbm/2)*vDir,vDir,vy
		,vy1,dTbm-(dDisMorInn+dDisMorOut),dWbm-dDisMorTop-dDisMorBot,dDepthMor,U(0),U(0),U(0),_kFemaleSide,_kRound);
	
CoordSys move; 
move.setToTranslation(dDisMorBot/2 * -vUp);
hs.transformBy(move);
hs1.transformBy(move);
move.setToTranslation(dDisMorTop/2 * vUp);
hs.transformBy(move);
hs1.transformBy(move);

bm.addTool(hs);
bm1.addTool(hs1);

//check input
dDis1Dia1bm1 = U(0);
if (!dDis1Dia1bm11 == 0)
	dDis1Dia1bm1 = dDis1Dia1bm11 - dWbm/2;


//Drills
if (sOn == sArOn[0]){

	//origin points for big drills
	Point3d ptDriBm = _Pt0 - dDisDia * vy1 - dDis1Dia1bm1 * vUp + dDisSide * vy1 - dTbm/2 * vDir;
	Point3d ptDriBm1 = _Pt0 + dDisDia * vy1 - dDis1Dia1bm1 * vUp + dDisSide * vy1 - dTbm/2 * vDir;

	//big drills
	Drill drbm (ptDriBm, vDir, dDepthDia, dDia/2);
	bm.addTool(drbm);
	Drill drbm1 (ptDriBm1, vDir, dDepthDia, dDia/2);
	bm1.addTool(drbm1);
	
	//origin points for long drill
	Vector3d vDrill = ptDriBm - ptDriBm1;
	vDrill.normalize();
	Plane pn1 (_Pt0, vy1);
	Plane pn2 (_Pt0 + dDepthMor * vy1, vy1);
	Line ln1 (ptDriBm, vDrill);
	Line ln2 (ptDriBm1, vDrill);
	Point3d pt1 = ln1.intersect(pn1, U(0)) + dDisDia1 * vDir;
	Point3d pt2 = ln2.intersect(pn2, U(0)) + dDisDia1 * vDir;
	pt1.vis(2);
	pt2.vis(1);
	Point3d ptDriLongBm1 = _Pt0 + (dDisDia1-dTbm/2) * vDir + dDis1Dia1bm1 * vUp;
	Point3d ptDriLongBm = _Pt0 + dDepthMor * vy1 + (dDisDia1-dTbm/2) * vDir + dDis1Dia1bm1 * vUp;
	ptDriLongBm.vis(1);
	ptDriLongBm1.vis(3);

	//long drill
	Drill drLongbm1 (pt1, -vDrill, dDisDia + dDisSide , dDia1/2);
	bm1.addTool(drLongbm1);
	Drill drLongbm (pt2, vDrill, dDepthDia1, dDia1/2);
	bm.addTool(drLongbm);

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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`.;E5/X?Y_.DMQ]!M
M,04`%`!0`4`%`!0`Y_O$^O/YTEL-[C:8@H`*`"@`H`*`"@`H`*`%4[6!]#FA
MZ@@8;6(]#BA:@Q*`''[BGW(I=1]!M,0X_<4^Y%+J/H"=2/4&A@AM,04`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`.ZQ_0_S_P#U4NH^@VF(*`"@`H`*`"@`H`<W13ZBDAL;3$%`
M!0`4`%`!0`4`%`!0`4`.?[Q/KS^=);#>XVF(</\`5GZC^M+J/H-IB'#_`%9^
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
@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]D!
`




#End
