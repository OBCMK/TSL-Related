#Version 6
#BeginDescription
# Version 1.6
# created 27.10.2003
# last updated 04.02.2004
# Author TH
erzeugt JANE-TU und JANE-TUS Einhängeträger

Stirnblatt oben offen = ja ( nein, kein)






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
U(1,"mm");

String s0[]={T("Ja"),T("Nein")};
PropString sSicht(1,s0,"sichtbar",1);//Schlitz nicht durchgehend

String BlattYesNo[]={T("Kein"),T("Ja"),T("Nein")};
PropString sJN(2,BlattYesNo,T("Stirnblatt oben offen"),0);//Art des Stirnblattes

String s2[] = { T("Seite") + " 1",T("Seite") + " 2"}; //Ausrichtung Stabdübelbohrung
PropString sDr1(3,s2,T("Ausrichtung Bohrung"));

String MarkList[]={T("Riß"),T("Riß mit Bezeichnung"),T("Riß mit Stabnummer"),T("keine")};//Markierung
PropString Markierung(4,MarkList,T("Markierung"));

//Jane Eigenschaftslist
String s1[] = {"JANE-TU 12","JANE-TU 16","JANE-TU 20","JANE-TU 24","JANE-TU 28"};
PropString sTyp(0,s1,"Typ",1);

PropDouble d0 (0,U(20),"Luft");

double dA[] = {U(96),U(134),U(174),U(214),U(254)};
double dB[] = {U(96), U(116), U(156),U(196),U(236)};
double dC[] = {U(40), U(60), U(60),U(60),U(60)};
double dDD[] = {U(102.3), U(106.8), U(106.8),U(106.8),U(106.8)};//hier vorgabewerte für stirnseitiger abstand
double dDMPegs[] = {U(8), U(12), U(12),U(12),U(12)};
double dSlB[] = {U(6),U(8.5),U(8.5),U(8.5),U(8.5)};
int nPegs[] = {4,3,4,5,6};
int nNails[] = {6,18,22,26,30};
double dPegL = U(90);

Beam bm0, bm1;
bm0 = _Beam[0];
bm1 = _Beam[1];

int nX;
for (int i = 0; i <= 4; i++) {
   if (sTyp == s1[i]) {
	nX = i;
	break;}
}

//flip side wenn Einsteckrichtung ungünstig
if ( _Y0.dotProduct(_Z1) <= 0) s2.swap(0,1);
 
Point3d p0,p2;
//define Cut
if ( sJN ==  BlattYesNo[0]) {p0=_Pt0 - U(8) * _Z1;}
else {p0 = _Pt0;}
Cut ct1(p0,_Z1);
bm0.addTool(ct1,1);

Point3d p1 = _Pt0 + 0.5 * bm0.dD(_Z0) * _Z0;
//Schlitzblech
MetalPart mp1 (_Pt0 - U(1.5) * _Z1 , _X0,_Y0,_Z0, dDD[nX], U(3.5), dB[nX], -1,0,0); 
//Grundplatte
MetalPart mp2 (_Pt0, _Z1,_X1,_Z0, U(3.5), dC[nX], dA[nX], -1,0,0); 

p1.vis(2);
Slot sl1;
if (sSicht == s0[1]) {
	sl1 = Slot(p1, _X0,_Y0,-_Z0, (dDD[nX] + U(10))*2+ d0, U(10), bm0.dD(_Z0) , 0,0,1); }
else {
	sl1 = Slot(p1, _X0,_Y0,-_Z0, (dDD[nX] + U(10))*2+ d0, U(10),  0.5 * (dB[nX] + bm0.dD(_Z0)), 0,0,1);}
bm0.addTool(sl1);

//Start Stirnblattdefinition
if (sJN==T("Ja")) {
	p2=_Pt0+_Z0 * 0.5 *bm0.dD(_Z0);
	House mStirnblatt(p2,_X1,_Z0,-_Z1, dC[nX]+d0, dA[nX] +  bm0.dD(_Z0), U(10),0,0,1);
	mStirnblatt.setEndType(_kFemaleEnd);
	mStirnblatt.setRoundType(_kRelief);
	_Beam0.addTool(mStirnblatt);
}
else if (sJN==T("Nein")){
	House mStirnblatt(_Pt0,_X1,_Z0,-_Z1, dC[nX]+d0, dA[nX] , U(10),0,0,1);
	mStirnblatt.setEndType(_kFemaleEnd);
	mStirnblatt.setRoundType(_kRelief);
	_Beam0.addTool(mStirnblatt);
}
//END Stirnblattdefinition

Point3d pdr;
double ddH,ddB,dDelta;
ddH = U(26);
ddB = U(18.3);
dDelta = U(40);
if (nX == 0 ) { ddB = U(15.3); ddH=U(12); dDelta = U(24);}
Vector3d vy = _Y0;
if (sDr1 == s2[1]) vy = -_Y0;
pdr =  _Pt0 - _X0 * (dDD[nX] + U(3.5) - ddB) -
	        vy * 0.5 * bm0.dD(vy) -
	        _Z0 * (0.5 * dB[nX] - ddH + U(8));//
for (int i = 1; i <= nPegs[nX]; i++) {
	Drill dr0 (pdr , pdr + vy * (bm0.dD(_Y0)-U(15)), dDMPegs[nX]/2);
	bm0.addTool(dr0);
	mp1.addTool(dr0);
	pdr = pdr + _Z0 * dDelta;
}
BeamCut bc0 (pdr - _Z0 * dDelta, _X0,_Y0,_Z0, dDMPegs[nX], bm0.dD(_Y0), U(50),0,1,1);
mp1.addTool(bc0);

String sModelBez;
double dWinkel =_X0.angleTo(_Z1);


if (dWinkel != 0) {
	sModelBez = "JANE-TU/S " + sTyp.right(2) + " " + dWinkel + "°";
	dxaout("HSBDESC2",T("BMF Nr. 343") + sTyp.right(2) + ".30");//Bezeichnung	
}
else {
	sModelBez = sTyp;
	dxaout("HSBDESC2",T("BMF Nr. 343") + sTyp.right(2));//Bezeichnung
}
model(sModelBez);
setCompareKey(sModelBez);
material(T("Stahl, verzinkt"));
Hardware( T("Schraube"), "BMF Nr. 95540.00",T("Schraube") , U(40), U(5), nNails[nX], T("Stahl, verzinkt"), "Montage");
if (bm0.dD(_Y0) >= U(150)) dPegL = U(120);
Hardware( T("Dübel"), T("Stabdübel"), T("Stabdübel"), dPegL, dDMPegs[nX], nPegs[nX], T("Stahl, verzinkt"), "Montage");


Display dp(8);
dp.textHeight(dC[nX] / 7);
dp.draw(sModelBez, _Pt0 + _Y0 * 0.25 * dC[nX], _Z0, _X1,0,0);

//Markierung
Point3d pM = Line(p1,_X0).intersect(_Plf,0);
Mark mrk; // default constructor
if (Markierung=="Riß")
    mrk = Mark(pM,pM,-_Z1);
else if (Markierung==T("Riß mit Bezeichnung"))
    mrk = Mark(pM,pM,-_Z1, sModelBez);
else if (Markierung==T("Riß mit Stabnummer"))
    mrk = Mark(pM,pM,-_Z1,0); // 0 is index of _Beam0
bm1.addTool(mrk);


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"#S9/^>C?G2&'FR?\`/1OS
MH`/-D_YZ-^=`!YLG_/1OSH`432#^-OSI#'BX;NS?G2LQW0\2L>CG\ZG4>@N]
M_P"\WYT78[(-[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>_P#>;\Z+L+(-
M[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>
M_P#>;\Z+L+(-[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>_P#>;\Z+L+(-
M[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>_P#>;\Z+L+(-[_WF_.B["R#>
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
3`4`%`!0`4`%`!0`4`%`!0`#_V0`H
`



#End
