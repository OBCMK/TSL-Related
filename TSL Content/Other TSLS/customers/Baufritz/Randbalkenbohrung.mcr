#Version 6
#BeginDescription
#Version 1.0   27.10.2003   Author: TH
erzeugt Randbalkenbohrung

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");
PropInt nAnz(0,4,T("Anzahl"));
PropDouble dx(0,U(0),T("seitlicher Abstand"));
PropDouble ddr1(1,U(18),T("Durchmesser Bohrung"));
PropDouble ddr2(2,U(0),T("Durchmesser Sackloch"));
PropDouble dTdr2(3,U(0),T("Tiefe Sackloch"));
setExecutionLoops(1);
//PropDouble dDimOffset(4,U(300),T("Abstand Bemassungslinie"));
//String arChainMode[]={T("Keine"),T("Delta"),T("Kette"), T("Beide")};
//int arIChainMode[]={_kNone, _kDimDelta, _kDimCumm, _kDimBoth};
//String arTextDir[]={T("Keine"),T("Parallel"),T("Lotrecht")};
//int arITextDir[]={_kDimNone,_kDimPar, _kDimPerp};
//PropString strTextDirD(6,arTextDir,"Delta Richtung");
//int nTextDirD = arITextDir[arTextDir.find(strTextDirD,0)];
//PropString strTextDirC(7,arTextDir,"Kette Richtung",1);
//int nTextDirC = arITextDir[arTextDir.find(strTextDirC,1)];
showDialog();
if (_bOnInsert) {
	_Beam.append(getBeam("Bauteil wählen"));
	_Pt0 = _Beam[0].ptCen() - _Beam[0].vecX() *( 0.5 * _Beam[0].solidLength() - U(250));
	_PtG.append( _Beam[0].ptCen() + _Beam[0].vecX() *( 0.5 * _Beam[0].solidLength() - U(250)));
	//_Pt0 = getPoint("Startpunkt wählen");
	//_PtG.append(getPoint("Endpunkt wählen"));
}
Beam bm  = _Beam[0];
// bring pt0 to offset axis of bm
_Pt0 = Line (bm.ptCen(), bm.vecX()).closestPointTo(_Pt0) + bm.vecY() * dx;
_Pt0 = _Pt0 + bm.vecZ() * 0.5 * bm.dD(bm.vecZ());
//align ptg0 with pt0
_PtG[0] = _PtG[0] - bm.vecY().dotProduct(_PtG[0] - _Pt0) * bm.vecY();
_PtG[0] = _PtG[0] - bm.vecZ().dotProduct(_PtG[0] - _Pt0) * bm.vecZ();

Vector3d vx = _PtG[0] - _Pt0;
double dDist = vx.length();
double ddrDist = dDist / ( nAnz -1);
vx.normalize();
vx.vis(_PtG[0],0);

for ( int i = 0; i < nAnz-1; i++) {
	Drill dr0 (_Pt0 + vx * i * ddrDist, _Pt0 + vx * i * ddrDist - bm.vecZ() * bm.dD(bm.vecZ()), ddr1/2);
	Drill dr1 (_Pt0 + vx * i * ddrDist, _Pt0 + vx * i * ddrDist - bm.vecZ() * dTdr2, ddr2/2);
	bm.addTool(dr0);
	if (ddr2 > 0 )bm.addTool(dr1);
	//pDim.append(_PtG[i]);
}

Drill dr0 (_Pt0, _Pt0 - bm.vecZ() * bm.dD(bm.vecZ()), ddr1/2);
Drill dr1 (_Pt0, _Pt0 - bm.vecZ() * dTdr2, ddr2/2);
bm.addTool(dr0);
bm.addTool(dr1);
dr0 = Drill(_PtG[0], _PtG[0] - bm.vecZ() * bm.dD(bm.vecZ()), ddr1/2);
dr1 = Drill(_PtG[0], _PtG[0] - bm.vecZ() * dTdr2, ddr2/2);
bm.addTool(dr0);
bm.addTool(dr1);

//berechne gerundete Schrittweite der Nagellänge
double dLNail = bm.dD(bm.vecZ());
double dNailInkr = dLNail / U(20);
if (dNailInkr <= int (dNailInkr+0.5)) {dLNail = int (dNailInkr+0.5) * U(20);}
else {dLNail = int(dNailInkr) * U(20);}

Hardware( "Nagel", "Nagel " + dLNail + " x 8,8", "Nagel", dLNail, U(8.8), nAnz, "Stahl, verzinkt", "Montage");

for ( int i = 0; i < _PtG.length(); i++) {
_PtG[i].vis(i);          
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"">`PMZJ>AJ(RY@(:L`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`UR`1@\BN0HH7-N8SN7E/Y5O
M"=]&(KUH(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`UZXR@(!&#R*8%
M&XM2@+IROIZ5M"I?1BL5JU$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
F`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`

#End
