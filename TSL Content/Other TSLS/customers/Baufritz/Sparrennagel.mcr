#Version 6
#BeginDescription
Version 1.1   31.03.2004   th@hsb-systems.de
   TSL-Typ auf 'X' geändert
Version 1.0   12.06.2003   th@hsb-systems.de
   erzeugt Stücklisteneintrag für Sparrennägel

Eigenschaften:
Absatz Sparrennagel





#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
U(1,"mm");

PropDouble dSPNOffset(3,U(10),"Absatz Sparrennagel");

double dHPfette,dHSparren;
double dNagelLaenge;
double dDM;

if (_Beam0.dH()>=U(200)){
	dNagelLaenge=U(320);
	dDM=U(10);
}
else{
	dNagelLaenge=U(210);
	dDM=U(7);
}
Hardware( "Nagel", "Sparrennagel", "Sparrennagel", dNagelLaenge, dDM, 1, "Stahl", "Baustelle");

setCompareKey ("Sparrennagel" +dNagelLaenge + dDM);


//Vektorensystem am Sparren parallel zu WKS
Plane plWelt(_PtW,_ZW);
Vector3d vecRX,vecRY,vecRZ;
vecRX=_Beam[0].vecX().projectVector(plWelt);
vecRY=_ZW.crossProduct(vecRX);
vecRZ=vecRX.crossProduct(vecRY);
vecRX.normalize();
vecRY.normalize();
vecRZ.normalize();
vecRX.vis(_Pt0,1);
vecRY.vis(_Pt0,3);
vecRZ.vis(_Pt0,150);

//Vektoren am Sparren in Richtung First
Point3d pSp1,pSp2;
Vector3d vecSpX, vecSpY,vecSpZ;
pSp1=_Beam0.ptCen()-_Beam0.vecX()*1;
pSp2=_Beam0.ptCen()+_Beam0.vecX()*1;
if (_ZW.dotProduct(pSp1)< _ZW.dotProduct(pSp2)) {
	vecSpX=_Beam0.vecX();
}
else
	vecSpX=-_Beam0.vecX();

vecSpY=_ZW.crossProduct(vecSpX);
vecSpZ=vecSpX.crossProduct(vecSpY);
vecSpX.normalize();
vecSpY.normalize();
vecSpZ.normalize();
//vecSpX.vis(_Beam0.ptCen(),1);
//vecSpY.vis(_Beam0.ptCen(),3);
//vecSpZ.vis(_Beam0.ptCen(),150);


if(_Beam1.vecY().isParallelTo(_ZW)){
	dHPfette=_Beam1.dW();
}
else if(_Beam1.vecZ().isParallelTo(_ZW)){
	dHPfette=_Beam1.dH();
}
else {
	reportMessage("\n--> Die Ausrichtung der Pfette ist ungeeignet.\nDie Ausblattung wird nicht eingefügt");
	return;
}

Point3d p1;
Line lSparrenUK(_Beam0.ptCen()-vecSpZ*0.5*_Beam0.dH(),_Beam0.vecX());

//if (sSPN_YN == "ja") {
Line lnPfette (_Beam1.ptCen()+(0.5*dHPfette) * _ZW - vecRX * 0.5 * _Beam1.dD(vecRX),_Beam1.vecX());
Point3d p2 = lnPfette.closestPointTo(_Beam0.ptCen()) + dSPNOffset * vecSpX;
//p2.vis(3);
Plane pnSPN (p2,vecSpX);
Point3d pdr1 = lSparrenUK.intersect(pnSPN,0);
//pdr1.vis(2);
Drill dr1(pdr1,pdr1+vecSpZ * _Beam0.dD(vecSpZ),dDM/2);
_Beam0.addTool(dr1);
//© 2003 hsb SYSTEMS gmbh Thorsten Huck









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
M!0`4`.1&<X44FTAI7+<<"IR?F/K63DV6E8EJ1A0`4`%`!0`4`%`%:YB_C7\:
MTA+H3)=2M6A`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!UZ4`6(K<GE^!Z5FY]BU'N60`HP!@5!0M(
M`H`*`"@`H`*`"@`H`*`*4\7EMD?=/Z5M%W(DK$542%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.1=[!<XS2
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
E(UIO06I+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V8`*
`

#End
