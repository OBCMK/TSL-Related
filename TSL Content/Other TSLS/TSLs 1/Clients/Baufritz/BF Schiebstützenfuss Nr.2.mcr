#Version 7
#BeginDescription
Version 1.3   08.08.2006   Baufritz MN
   - Durchmesser der "buttomplate in beam" wurde von 101 auf 103mm geändert	
Version 1.2   28.10.2005   hs@hsbcad.de
   -an den Ecken der Ausblattung sind vier Bohrungen angebracht worden
Version 1.1   28.10.2005   hs@hsbcad.de
   -Orientierungsbohrung auf Tiefe 2mm eingestellt
   -Dübelbohrung wird 40mm von OK Unterzug eingefügt und ist in der Höhe frei verschieblich
Version 1.0   27.10.2004   hs@hsbcad.de
   -erzeugt Schiebestützenfuss, die verwendeten Stabdübel werden in die Stahlteileliste exportiert




#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dHH(0,U(113),T("Height"));
String sArOrient[] = {T("Yes"), T("No")};
PropString sOrient( 0, sArOrient, T("Switch"));
double dTT = U(70);
double dLL = dHH + dTT;
double dDiam = U(43);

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
pl0.addVertex(_Pt0 - _X0 * (dHH + 7) - _X1 * U(50));
pl0.addVertex(_Pt0 - _X0 * (dHH + 7) + _X1 * U(50));
pl0.addVertex(_Pt0 - _X0 * (dHH - 17) + _X1 * U(50));
pl0.addVertex(_Pt0 - _X0 * (dHH - 17) + _X1 * U(30));
pl0.addVertex(_Pt0 - _X0 * (dHH - 12) + _X1 * U(30));
pl0.addVertex(_Pt0 - _X0 * (dHH - 12) + _X1 * U(44));
pl0.addVertex(_Pt0 - _X0 * dHH + _X1 * U(44));
pl0.addVertex(_Pt0 - _X0 * dHH - _X1 * U(44));
pl0.addVertex(_Pt0 - _X0 * (dHH - 12) - _X1 * U(44));
pl0.addVertex(_Pt0 - _X0 * (dHH - 12) - _X1 * U(30));
pl0.addVertex(_Pt0 - _X0 * (dHH - 17) - _X1 * U(30));
pl0.addVertex(_Pt0 - _X0 * (dHH - 17) - _X1 * U(50));
pl0.close();
//Display dp(-1);
//dp.draw(pl0);

_X0.vis(_Beam0.ptCen());
_Y0.vis(_Beam0.ptCen());
_Z0.vis(_Beam0.ptCen());
_X1.vis(_Beam1.ptCen());
_Y1.vis(_Beam1.ptCen());
_Z1.vis(_Beam1.ptCen());

//Declare Metalparts
MetalPart mp0 (pl0, _Y1 * U(100), 0);														//shapeplate
MetalPart mp1 (p1, _X0, _Y0, _Z0, U(8), U(80), U(80),1,0,0);						//topplate
MetalPart mp2 (p2, p1 + _X0 * 8, dDiam/2);												//cylinder
MetalPart mp21 (p2, p1 + _X0 * 8, dDiam/2);	
MetalPart mp22 (p2, p1 + _X0 * 8, dDiam/2);	
MetalPart mp3 (p1 + _X0 * dHH, _X0, _Y0, _Z0, U(5), U(68), U(68), -1,0,0);		//bottomplate
mp3.subPart(mp21);
MetalPart mp4 (p1 + _X0 * dHH, p1 + _X0 * (dHH + U(8)), U(103) * 0.5);		//bottomplate in _Beam1
mp4.subPart(mp22);
									
// main Drill
Drill dr1(p2 - dTT * _X0, p2 + _X0 * U(10),  dDiam/2);
_Beam1.addTool(dr1);

// orientation Drill
Vector3d  vOrient = _Beam0.vecD(-_X1);
if (sOrient == sArOrient[1]) vOrient = _Beam0.vecD(_X1);
Point3d p3 = p1  + vOrient * U(20); p3.vis(3);
Drill dr2(p3, p3 - _X0 * U(9),  U(20));
_Beam0.addTool(dr2);

// fixing drills
int nOrient = -1;
if (sOrient == sArOrient[1]) nOrient = 1;
Point3d p4 = p1 - nOrient * vy * _Beam1.dD(_Y1) * 0.5 + _X0 * (dHH + U(40));	p4.vis(4);
if (_PtG.length() < 1) _PtG.append(p4);
Line ln (p4, _Z1);
Point3d pt = ln.closestPointTo(_PtG[0]);
_PtG[0] = pt;	
Drill dr3(_PtG[0], _PtG[0] + nOrient * vy * (_Beam1.dD(vy) - U(15)), U(6));
_Beam1.addTool(dr3);

// housing for shapeplate
House hs (p1, _Y0, _Z0, -_X0, U(100), U(100), U(7),0,0,1, _kFemaleEnd, _kNotRound);
_Beam0.addTool(hs);
Point3d ptDr1, ptDr2, ptDr3, ptDr4;
ptDr1 = p1 + _Y0 * 35.8578644 - _Z0 * 35.8578644;
ptDr2 = p1 + _Y0 * 35.8578644 + _Z0 * 35.8578644;
ptDr3 = p1 - _Y0 * 35.8578644 - _Z0 * 35.8578644;
ptDr4 = p1 - _Y0 * 35.8578644 + _Z0 * 35.8578644;
Drill dr5(ptDr1, ptDr1 - _X0 * U(7), U(20));
Drill dr6(ptDr2, ptDr2 - _X0 * U(7), U(20));
Drill dr7(ptDr3, ptDr3 - _X0 * U(7), U(20));
Drill dr8(ptDr4, ptDr4 - _X0 * U(7), U(20));
_Beam0.addTool(dr5);
_Beam0.addTool(dr6);
_Beam0.addTool(dr7);
_Beam0.addTool(dr8);

// bottomplate _Beam1 drill
Drill dr4(_Pt0, _Pt0 + _X0 * U(9), U(51.5));
_Beam1.addTool(dr4); 

//output hardware to AXE file
int nHWIndex = 0;
if (_Beam1.dD(_Y1) >= U(150))nHWIndex =1;
Hardware( sHWType[nHWIndex], sHWDesc[nHWIndex], sHWModel[nHWIndex], dHWLength[nHWIndex], dHWDiam[nHWIndex], 1, sHWMaterial[nHWIndex], sHWNotes[nHWIndex]);
setCompareKey(sHWDesc[nHWIndex] + sHWModel[nHWIndex] + nHWIndex);
model("Schiebestüzenfuß Nr.2");//Artikelnummer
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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0!3Q@X/:H+`]*`$%`!0`AH`.U`"]J`"@8HH$'>@!3TH`3M0`HH`0
MT`)VH`4=*`$H`7M0`@ZT`*:8"CI2`0T`(*8`:`%%(!>U`""@`/6@`[4`)0`[
MM0`V@!\)Q(*:W$]BU5$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`5'^^WUJ2PI`-%`!WH`0T`%`"CI0`4#%%`@[T`*>E
M`"4``H`#0`E`"CI0`G>@`'2@`'44`*:8`.E(`-`""@`/2F`HI`+0`@H`#0`"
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
M%`!0`4`&*`"@`H`*`"@`H`*`"@84""@8E`!0`M`@YH`*`"@`H`*`"@`H`*`"
M@`H`*`"@!*`"@`H`*`"@`H`6@`H`*`"@`H`*`"@`H`.:8!0`4`%(`XH`*`$I
M@%`!BD`4`%`!0`4`&*`#%,`Q0`4`%`!0`4`%`!2`,^]`!F@`S0`N:`#-`!Q0
M`<4`'XT`%`!S0`E`!F@`S0`9H`7-`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M<4`&*`#-`!F@`S0`M`!0`4`%`!0`4`)0`4`%`!3`*`"@`H`*0!0`4P"@`Q0`
M8H`,4`%(!*8!2`*`"@`I@%`!0`4`&*`#%`!0`4`'-`"<T`%`!0`9H`7-(`S0
M`9H`,B@`H`.*`#B@`_&@`Q0`8H`,&@`YH`.:`#F@!,T`&:`%S0`E`!0`M`!0
M`4`&:`#-`!F@!<T`&:`#-`!F@!:`"@`H`*`"@`H`2@`H`*`"@`H`*`"@`H`,
MTP"@`XH`.*0!Q0`8%`!B@`Q0`8H`3%`!B@`Q0`4`%,`H`*`"@`H`*`#%`"8H
M`,4`%`"4`'-`!S0`9I`+0`9]Z`#-`"Y-`!F@`S0`4`'%`!0,6@04`%`!B@!,
M4`&*`#%`!B@`H`*`"@`H`,T`+F@`S0`9H`*`%H`*`"@`H`2@`H`*`"@`H`*`
M"@`Q0`8H`,4`%,`YH`*0!^%`!0`9H`,T`&:`"@`H`*`"@!*`"@`Q3`*`"@`H
M`2@`H`*`"@`Q0`8I`%`!0`<T`%`!0`^F`4`%`!2`2@`H`,4`%`!0`4`'X4`)
M^%`!0`4`%`!0`4`+0`4`%`!0`9H`,T`%`"T`%`!0`4`%`!0`4`%`"4`%`!0`
M4`%`!0`F*`#%`!B@`Q0`8H`.:`#F@`H`/PH`,T`&:`#B@`XH`.*`#`H`-M`!
MMH`,&@!,&F`8-`!2`*`'T`%`!0`4`%`!3`*`"@`I`%`!0`4`%`"4`%`!0`4`
M&*`#%`!B@`H`*`"@`H`*`"@`H`,T`&:`#-`"YH`*`"@`H`*`"@`H`*`$H`*`
M"F`4@"@`H`*`"@`H`2@`H`.*`"@`H`*`"@!:`"@`H`*`"@`_"F`F*0!0`<^M
M`!DT`&30`N:`#-`!F@!<T`&:`#-,`I`%,`H`*`"@`I`%`!0`4`%`!0`F*`#%
M,`H`*0!0`4`%`!0`4`)0`M`!^=`!^-`!^-`!S0`9H`,T`&:`%S0`4`%`!0`4
M`%`!0`E`!B@`Q0`8H`,4`)B@`H`*`"@`H`*`"@`H`6@`H`*`"@`H`,4`&*8"
M8H`,4`&*`"D`<T`&30`9H`7-`!F@`S0`N:`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`Q0`F*`#%`!B@`H`,4`&*`"@`H`*`#)H`,T`&:`#-`!F@`R*`#-`"T`
M%`!0`4`%`!0`4`%`!B@`Q0`F*`#%`!0`<T`&30`9H`,T`&10,,B@0M`!0`E`
M!B@`Q0`8H`,4`)0`8H`*`"@`H`.:`#)H`,T`&:`%S0`9H`,T`&:`%S0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`E`!B@`H`*`"@`Q0`8H`3%`!B@`H`*`#-`!F@
M!<T`&:`#-`!F@`S0`M`!0`4P$H`*`"D`4`%`"4`%`!0`4`+S0`9-`!D^E`!F
M@`S0`9H`*`"@`H`,4`&*`#%`!B@!,4`&*`#%`!B@!*`%H`,F@`S0`9H`,T`+
MF@`S0`9H`,T`+F@`H`*`"@`H`*`"@`H`,4`&*`#%`"8H`,4`&*`#%`!0`4`)
/B@`Q0`8H`*`"F`4@`/_9
`




#End
