#Version 7
#BeginDescription
Version 1.1  28.04.2004   th@hsb-systems.de
   Zusätzliche Eigenschaft zur Ausrichtung der Orientierungsbohrung ergänzt
Version 1.0   31.03.2004   th@hsb-systems.de
   erzeugt Schiebestützenfuss, die verwendeten Stabdübel werden in die Stahlteileliste exportiert
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dHH(0,U(113),T("Height"));
String sArOrient[] = {T("X-Axis"), T("Y-Axis")};
PropString sOrient( 0, sArOrient, T("Orientation"));
double dTT = U(105);
double dLL = dHH + dTT;
double dDiam = U(44);

//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
String sHWType[] = { T("Bolt"), T("Bolt")};//Typ
String sHWDesc[] = { T("12 x 90"), T("12 x 110")};//Beschreibung 
String sHWModel[] = { T("Peg"), T("Peg") };//Model
String sHWMaterial[] = { T("Steel"), T("Steel"), T("Steel")};//Material
String sHWNotes[] = { T("Werk"), T("Werk")};//Notizen
double dHWLength[] = { U(90), U(110)};//Länge
double dHWDiam[] = { U(12), U(12)};//Durchmesser
//Ende Listen

//define points at bm0 and bm2
Point3d p1,p2;
p1 = _Pt0 - _X0 * dHH;		p1.vis(1);
p2 = _Pt0 + _X0 * dTT;	p2.vis(2);

//stretch beam0 to offset
Cut ct0(p1, _X0);
_Beam0.addTool(ct0);

//get a vector which is always perp to _X0 and _X1
Vector3d  vy = _Beam1.vecD(_Y0);
if (vy.isParallelTo(_Z0) || _Z0.isParallelTo(_Y1)) vy = _Y1;		vy.vis(p1,1);

//draw shape of metalpart2
PLine pl0(_Beam0.vecD(_Y1));
pl0.addVertex(_Pt0 - _X0 * U(85) - _X1 * U(40));
pl0.addVertex(_Pt0 - _X0 * U(55) - _X1 * U(40));
pl0.addVertex(_Pt0 - _X0 * U(55) + _X1 * U(40));
pl0.addVertex(_Pt0 - _X0 * U(85) + _X1 * U(40));
pl0.addVertex(_Pt0 - _X0 * U(85) + _X1 * U(37));
pl0.addVertex(_Pt0 - _X0 * U(58) + _X1 * U(37));
pl0.addVertex(_Pt0 - _X0 * U(58) - _X1 * U(37));
pl0.addVertex(_Pt0 - _X0 * U(85) - _X1 * U(37));
pl0.close();
//Display dp(-1);
//dp.draw(pl0);

//Declare Metalparts
MetalPart mp0 (p2, p1, dDiam/2);												//cylinder
MetalPart mp1 (p1, _X0, _Y0, _Z0, U(4), U(100), U(100),1,0,0);		//groundplate
MetalPart mp2 (pl0, _Y1 * U(100), 0);										//shape

// main Drill
Drill dr1(p2 - dTT * _X0, p2 + _X0 * U(10),  dDiam/2);
_Beam1.addTool(dr1);

// orintation Drill
Vector3d  vOrient = _Beam0.vecD(_Y1);
if (sOrient == sArOrient[0]) vOrient = _Beam0.vecD(_X1);
Point3d p3 = p1  + vOrient * U(20); p3.vis(3);
Drill dr2(p3, p3 - _X0 * U(3),  U(20));
_Beam0.addTool(dr2);

// fixing drills
Point3d p4 = _Pt0 - vy * _Beam1.dD(_Y1) * 0.5 + _X0 * U(30);	p4.vis(4);
Drill dr3(p4, p4 + vy * (_Beam1.dD(vy) - U(15)), U(6));
_Beam1.addTool(dr3);
dr3.transformBy(_X0 * U(60));
_Beam1.addTool(dr3);

//output hardware to AXE file
int nHWIndex = 0;
if (_Beam1.dD(_Y1) >= U(150))nHWIndex =1;
Hardware( sHWType[nHWIndex], sHWDesc[nHWIndex], sHWModel[nHWIndex], dHWLength[nHWIndex], dHWDiam[nHWIndex], 2, sHWMaterial[nHWIndex], sHWNotes[nHWIndex]);
setCompareKey(sHWDesc[nHWIndex] + sHWModel[nHWIndex] + nHWIndex);
model("Schiebestüzenfuß");//Artikelnummer
//dxaout("HSBDESC2","Schiebestüzenfuß");//Bezeichnung
material("Stahl, verzinkt");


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0!<C_U
M:_2L7N:K8=2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!5K4S"@`H
M`*`"@`H`*`"@`H`*`"@`H`:_WORIK83&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`%N(YC7Z5D]S5;#ZD84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%6
MM3,*`"@`H`*`"@`H`*`"@`H`*`"@!LGWOP'\J:V$QM,04`%`!0`4`%`!0`4`
M%`!0`4`%`!0!:A_U0K*6YI'8DJ2@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
M`!0`4`%`!0`4`%`!0`F*`#`I##:*+!<3;18+AMHL%Q-II6"X8-%@N&#0,2@`
MH`*`"@`H`*`"@`H`DJB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`3%`!@4@#:*+#N)
MMHL%PVT6"X;318+B8-*P7'U0@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:Q(''6DQHC&1_%4:E:$H
M.15HD6F(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!&&128T,Q2L.X\#`I
MH0M,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M4`%`!0`4`%`!0`4`%`!0`4`%`"-P#28T1`<YS^518JY(IR*M,ECJ8@H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$/(I`,VU-BKCE&*I"8ZF(*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
J@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`/_9
`

#End
