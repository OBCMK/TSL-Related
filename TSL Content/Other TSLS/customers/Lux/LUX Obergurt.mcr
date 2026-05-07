#Version 6
#BeginDescription
#Version1.0 17.07.03  TH
TSL erzeugt Ausfräsungen im Obergurt (für Winkel 100x 100 x 625 x 3)
Ausgewählt wird eine AW

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");
int nNumAr[] = {1,2,3,4};
PropInt nAnz(0,nNumAr,T("Anzahl Fräsungen"),2);
String sS1[] = {T("Iconseite"),T("Gegenseite")};
PropString sSeite(0,sS1,T("Seite"),1);

double dBr = U(700);//Breite
double dTi = U(100);//Tiefe
double dHo = U(8);//Höhe
double dRa = U(1350);//Randoffset
PropDouble dElLength(16,0);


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
		_PtG[2] = _PtG[2] + cs[0].vecX() * (dElLength/2 - U(50));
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
}
//Koordinatensysteme der elemente
CoordSys cs[0]; // all are refered to the element[0] its orientation
cs.append(_Element[0].coordSys());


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
pLinks = _Beam[0].ptCen()+cs[0].vecX()*_Beam[0].solidLength()*0.5;
pRechts = _Beam[0].ptCen()-cs[0].vecX()*_Beam[0].solidLength()*0.5;
pLinks.vis(3);
pRechts.vis(3);

Display dpPlan(1);
dpPlan.addViewDirection(_ZW);
//declare Dimension
DimLine dlPlan(_PtG[4],cs[0].vecX(),-cs[0].vecZ());
Dim dim1(dlPlan,pLinks,pRechts);
//dim1.append(cs[0].ptOrg());
for (int i = 0; i < nAnz; i++){
	dim1.append(_PtG[i] - cs[0].vecX() * 0.5 * dBr);
	dim1.append(_PtG[i] + cs[0].vecX() * 0.5 * dBr);
}
dpPlan.draw(dim1);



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
	BeamCut bc1 (_PtG[i], _Beam[0].vecX(),_Beam[0].vecY(),_ZW,dBr,dTi*2,dHo,0,0,-1);
	_Beam[0].addTool(bc1);
	//MetalPart mp1(_PtG[i] - _ZW * (dHo - U(3)), cs[0].vecX(),cs[0].vecZ(),_ZW,U(620),U(100),U(3),0,nSeite,-1);
	//MetalPart mp2(_PtG[i] - _ZW * (dHo), cs[0].vecX(),cs[0].vecZ(),_ZW,U(620),U(3),U(100),0,nSeite,1);

	_PtG[i].vis(i);
}

Display dpElement(1);
dpElement.addViewDirection(cs[0].vecZ());
//declare Dimension

//_PtG[4].setZ(_Beam[0].ptCen().Z() + U(200) );
DimLine dlElement(_PtG[4],cs[0].vecX(),_ZW);
Dim dim2(dlElement,pLinks,pRechts);//cs[0].ptOrg()+cs[0].vecX() * dElLength);
dim2.append(pRechts);
for (int i = 0; i < nAnz; i++){
	dim2.append(_PtG[i] - cs[0].vecX() * 0.5 * dBr);
	dim2.append(_PtG[i] + cs[0].vecX() * 0.5 * dBr);
}
dpElement.draw(dim2);

assignToElementGroup (_Element[0],TRUE);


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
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
@*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`

#End
