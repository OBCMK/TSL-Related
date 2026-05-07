#Version 7
#BeginDescription
TSL erzeugt Ausfräsungen im Obergurt (für Winkel 100 x 100 x 625 x 3)  -  Ausgewählt wird eine AW
Version 1.4   15.09.2005   th@hsbCAD.de
   - Layerzuordnung geändert
Version 1.3   14.03.2005    AL
   - Ausfräsungstiefe von 110 auf 85 mm geä.! WBZ kann jetzt seitlich fräsen!
Version 1.2   12.11.2004    th@hsb-systems.de
   - Ausrichtung korrigiert
   - Tiefe als Eigenschaft

TSL erzeugt Ausfräsungen im Obergurt (für Winkel 100 x 100 x 625 x 3)  -  Ausgewählt wird eine AW
# Version 1.1 last updated 05.03.04 AL
# Version 1.2 last updated 10.02.04 TH
# created 16.10.03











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
U(1,"mm");
int nNumAr[] = {1,2,3,4};
PropInt nAnz(0,nNumAr,T("Anzahl Fräsungen"),1);// 2 Auskl. als Vorgabe
String sS1[] = {T("Iconseite"),T("Gegenseite")};
PropString sSeite(0,sS1,T("Seite"),1);
String sYN[]={T("nein"),T("ja")};
PropString sPropBem(1,sYN,T("Bemassung"),1);

double dBr = U(700);//Breite
PropDouble dTi(0,U(85),T("Depth"));//Tiefe
double dHo = U(8);//Höhe
double dRa = U(1000);//Randoffset
PropDouble dElLength(16,0);

setExecutionLoops(2);

if (_bOnInsert) {
	_Element.append(getElement(T("Wand wählen")));
	//Koordinatensysteme der elemente
	CoordSys cs[0]; // all are refered to the element[0] its orientation
	cs.append(_Element[0].coordSys());

	PLine pl0 = _Element[0].plOutlineWall();
	// outside point opposite icon
	Point3d pOutOrg = cs[0].ptOrg()+_Element[0].dPosZOutlineBack() * cs[0].vecZ();
	Point3d pVP[] = pl0.vertexPoints(TRUE);
	Point3d pnts[0];
	//get points which are on pline but opposite icon - needed for el-length
	for (int i = 0; i < pVP.length(); i++){
		if (cs[0].vecZ().dotProduct(pVP[i] - pOutOrg)==0){
			pVP[i].vis(2);
			pnts.append(pVP[i]);
		}
	}
	//length of element, stored in propdouble 16
	dElLength.set(Vector3d(pVP[0]-pVP[1]).length());

	for (int i = 0; i < 5; i++) _PtG.append(pOutOrg);
	//predefine grip location
	if (nAnz == 1 ){
		_PtG[0] = _PtG[0] + cs[0].vecX() * dElLength/2;
		_PtG[1] = _PtG[1] + cs[0].vecX() * (dElLength/2 + U(50));	
		_PtG[2] = _PtG[2] + cs[0].vecX() * (dElLength/2 + U(100));
		_PtG[3] = _PtG[3] + cs[0].vecX() * (dElLength/2 + U(150));
	}
	if (nAnz == 2 ){
		_PtG[0] = _PtG[0] + cs[0].vecX() * dRa;
		_PtG[1] = _PtG[1] + cs[0].vecX() * (dElLength - dRa);	
		_PtG[2] = _PtG[2] + cs[0].vecX() * (dElLength/2 - U(0));
		_PtG[3] = _PtG[3] + cs[0].vecX() * (dElLength/2 + U(50));
	}
	if (nAnz == 3){
		_PtG[0] = _PtG[0] + cs[0].vecX() * dRa;
		_PtG[1] = _PtG[1] + cs[0].vecX() * dElLength/2;
		_PtG[2] = _PtG[2] + cs[0].vecX() * (dElLength - dRa);	
		_PtG[3] = _PtG[3] + cs[0].vecX() * (dElLength/2 + U(50));
	}
	if (nAnz == 4 ){
		_PtG[0] = _PtG[0] + cs[0].vecX() * dRa;
		_PtG[1] = _PtG[0] + cs[0].vecX() * (dElLength-dRa)/3;
		_PtG[2] = _PtG[0] + cs[0].vecX() * 2 * (dElLength-dRa)/3;
		_PtG[3] = _PtG[3] + cs[0].vecX() * (dElLength - dRa);	
	}
	//Grip of dimline
	_PtG[4] = _PtG[4] - cs[0].vecZ() * U(200) + _ZW * U(3500);
	showDialog();
}


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;
	
	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

int nSeite;
if (sSeite == T("Gegenseite")) nSeite = 1;
else nSeite = -1;


Beam bmAll[] = _Element[0].beam();
	for (int i = 0; i < bmAll.length();i++)
		if (bmAll[i].name("beamcode").token(0)=="O")
			_Beam.append(bmAll[i]);

if (_Beam.length() <=0) {
	reportMessage(T("Kein gültiges Bauteil gefunden"));
	return;
}

//2 Punkte werden definiert -> Wandenden
	Point3d pLinks,pRechts;
	pLinks = _Beam[0].ptCen()+cs.vecX()*_Beam[0].solidLength()*0.5;
	pRechts = _Beam[0].ptCen()-cs.vecX()*_Beam[0].solidLength()*0.5;
	pLinks.vis(3);
	pRechts.vis(3);


Display dpPlan(1);
dpPlan.addViewDirection(_ZW);
if (sPropBem==T("ja")){
//declare Dimension
DimLine dlPlan(_PtG[4],cs.vecX(),-cs.vecZ());
Dim dim1(dlPlan,pLinks,pRechts);
//dim1.append(cs.ptOrg());
for (int i = 0; i < nAnz; i++){
	dim1.append(_PtG[i] - cs.vecX() * 0.5 * dBr);
	dim1.append(_PtG[i] + cs.vecX() * 0.5 * dBr);
}
dpPlan.draw(dim1);
}
else{
//Pfeil als Griff einfügen
//_Pt0=_Beam0.ptCen();
Block blGriff("BPfeil");
dpPlan.draw(blGriff,_Pt0);
}


for (int i = 0; i < 4; i++) {
	//fix grip along y
	_PtG[i] = _PtG[i]-_Beam[0].vecY().dotProduct (_PtG[i]-_Beam[0].ptCen())*_Beam[0].vecY();
	//fix grip along z
	_PtG[i] = _PtG[i]-_Beam[0].vecZ().dotProduct (_PtG[i]-_Beam[0].ptCen())*_Beam[0].vecZ();
	//fix on left or right side
	_PtG[i] = _PtG[i] + _Y0 * _Beam[0].dD(_Y0) * 0.5 * nSeite;
	// fix on top face
	_PtG[i] = _PtG[i] + _ZW * 0.5 * _Beam[0].dD(_ZW);
}
_Pt0 = _Beam[0].ptCen() + _Y0  * _Beam[0].dD(_Y0);
_Pt0.vis(4);

for (int i = 0; i < nAnz; i++){
	BeamCut bc1 (_PtG[i] - nSeite * vz * 0.5 * el.zone(0).dH(), vx,vz,vy,dBr,dTi,dHo,0,nSeite,-1);
	_Beam[0].addTool(bc1);
	//MetalPart mp1(_PtG[i] - _ZW * (dHo - U(3)), cs.vecX(),cs.vecZ(),_ZW,U(620),U(100),U(3),0,nSeite,-1);
	//MetalPart mp2(_PtG[i] - _ZW * (dHo), cs.vecX(),cs.vecZ(),_ZW,U(620),U(3),U(100),0,nSeite,1);

	_PtG[i].vis(i);
}

Display dpElement(1);
dpElement.addViewDirection(cs.vecZ());
//declare Dimension

//_PtG[4].setZ(_Beam[0].ptCen().Z() + U(400));
pLinks.setZ(_PtG[4].Z());
DimLine dlElement(_PtG[4],cs.vecX(),_ZW);
Dim dim2(dlElement,pLinks,pRechts);//cs.ptOrg()+cs.vecX() * dElLength);
dim2.append(pRechts);
for (int i = 0; i < nAnz; i++){
	dim2.append(_PtG[i] - cs.vecX() * 0.5 * dBr);
	dim2.append(_PtG[i] + cs.vecX() * 0.5 * dBr);
}
dpElement.dimStyle("INSTA"); 
dpElement.draw(dim2);

dpElement.color(92); // change the color to colorindex 92
String str1 = "OG-Aussparung 70/12/0,8 cm";
//dpElement.draw(str1,_PtG[4],_XU,_ZU,1,0);
dpElement.draw(str1,pLinks,cs.vecX(),_ZW,1.1,0);


assignToElementGroup (_Element[0],TRUE, 0, 'D');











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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`"$@#)X`H`JS7);B/('<^O^?SJ6RDBO4C"@`H`*`"@`H`*`-.M"`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`9)(L:Y8_AZT`4Y9FE/HOI4-E)$=(84`%`!0`4`%`!0`4`:=
M:$!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
:@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`




#End
