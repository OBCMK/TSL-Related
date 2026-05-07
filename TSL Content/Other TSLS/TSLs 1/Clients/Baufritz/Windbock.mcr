#Version 7
#BeginDescription
erzeugt Windbock
Version 1.3   Datum: 18.08.04   th@hsb-systems.de
   - Rasterstiele werden nicht mehr mittig verschoben
   - Ausfräsung im Obergurt optimiert
Version 1.2   Datum: 10.05.04   Author: TH
   Visualisierung nur in Zone 0 und 1
Version 1.1   Datum: 03.03.04   Author: TH
   erzeugt wahlweise je zwei 50/50er Stützen oder je eine 80er Stütze am Windbock
Version 1.0   Datum: 02.12.03   Author: TH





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
//setExecutionLoops(2);
String sAr0[] = { "50/50", "80"};
double dBB[] = {U(50), U(80)};
PropString s0(0,sAr0,T("Querschnitt"));
if (_bOnInsert) {
	showDialog();
	int n0;
	for(int i = 0; i < sAr0.length(); i++)
	   if(sAr0[i]==s0) n0 = i;
	_Element.append(getElement("\n" + T("Element wählen")));
	_Beam.append(getBeam("\n" + T("linke Stütze wählen")));
	_Beam.append(getBeam("\n" + T("rechte Stütze wählen")));
	Point3d p0,p1;
	Vector3d vx, vy, vz;
	vx = _Element[0].coordSys().vecX();
	vy = _Element[0].coordSys().vecY();
	vz = _Element[0].coordSys().vecZ();
	p0 = _Beam[0].ptCen() - vy * 0.5 * _Beam[0].solidLength();
	p1 = _Beam[1].ptCen() - vy * 0.5 * _Beam[1].solidLength();
	_Beam[0].setD(_Element[0].coordSys().vecX(), dBB[n0]);
	_Beam[0].setColor(32);
	_Beam[1].setD(_Element[0].coordSys().vecX(), dBB[n0]);	
	_Beam[1].setColor(32);
	if (n0 == 0){
		CoordSys cs(p0,vx,vy,vz);
		cs.setToTranslation(0.5 * vx * dBB[n0]);
		//_Beam[0].transformBy(cs);
		//_Beam[1].transformBy(cs);

		cs.setToTranslation(-vx * dBB[n0]);
		Beam bm00, bm11;
		bm00 = _Beam[0].dbCopyShape();
		bm11 = _Beam[1].dbCopyShape();
		bm00.transformBy(cs);
		bm11.transformBy(cs);
	}
}

// use the el element reference further on
Element el[0]; 
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
ElemZone elZo0[0];
for (int i=0; i<el.length(); i++)   elZo0.append(el[i].zone(0));
ElemZone elzo[0];
for (int i=0; i<6; i++)   elzo.append(el[0].zone(i));
for (int i=1; i<6; i++)   elzo.append(el[0].zone(-i));
Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());	vx[0].vis(p0[0],1);
	vy.append(cs[i].vecY());	vy[0].vis(p0[0],3);
	vz.append(cs[i].vecZ());	vz[0].vis(p0[0],150);
}

//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam arBeam[0];
arBeam  = _Element[0].beam();

Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
for (int i = 0; i < arBeam.length(); i++) {
	//find verticals
	if (arBeam[i].vecX().isParallelTo(_ZW)) {
		bmV.append(arBeam[i]);
		//bmV[bmV.length()-1].ptCen().vis(bmV.length()-1);
	}
	else if (arBeam[i].name("beamcode").token(0) == "U" ||
	           arBeam[i].name("beamcode").token(0) == "A") {
		bmH.append(arBeam[i]);
	}
}
//sort verticals
for (int i = 0; i < bmV.length(); i++) {
	for (int j = 0 ; j < bmV.length() - 1; j++) {
		if ( vx[0].dotProduct(bmV[j].ptCen() - p0[0]) > 
		    vx[0].dotProduct(bmV[j+1].ptCen() - p0[0])) {
			bmTemp = bmV [j+1];
			bmV [j+1] = bmV [j];
			bmV [j] = bmTemp;
		}
	}
}
//sort horizontals
for (int i = 0; i < bmH.length(); i++) {
	for (int j = 0 ; j < bmH.length() - 1; j++) {
		if ( vy[0].dotProduct(bmH[j].ptCen() - p0[0]) > 
		    vy[0].dotProduct(bmH[j+1].ptCen() - p0[0])) {
			bmTemp = bmH [j+1];
			bmH [j+1] = bmH [j];
			bmH [j] = bmTemp;
		}
	}
}
//sort top and bottom horizontals
for (int i = 0; i < bmH.length(); i++) {
	if (bmH[i].name("beamcode").token(0) == "U") bmHBot.append(bmH[i]);
	else if (bmH[i].name("beamcode").token(0) == "A") bmHTop.append(bmH[i]);
}
//END find all verical and horizontal beams and sort it from 

double dHBot, dHTop;
dHBot = bmHBot[0].dD(vy[0]);
dHTop = bmHTop[0].dD(vy[0]);

_Pt0 = ( _Beam[0].ptCen() + _Beam[1].ptCen() ) / 2;
_Pt0 = _Pt0 - vz[0].dotProduct(_Pt0 - p0[0]) * vz[0];

Point3d pX[0];
pX.append(_Beam[0].ptCen() - (0.5 * _Beam[0].solidLength() + dHBot) * vy[0] + vx[0] * U(35) - vz[0] * vz[0].dotProduct(_Beam[0].ptCen() - p0[0]));
pX.append(_Beam[0].ptCen() + (0.5 * _Beam[0].solidLength() + dHTop) * vy[0]+ vx[0] * U(15) - vz[0] * vz[0].dotProduct(_Beam[0].ptCen() - p0[0]));
pX.append(_Beam[1].ptCen() + (0.5 * _Beam[1].solidLength() + dHTop) * vy[0]- vx[0] * U(15) - vz[0] * vz[0].dotProduct(_Beam[1].ptCen() - p0[0]));
pX.append(_Beam[1].ptCen() - (0.5 * _Beam[1].solidLength() + dHBot) * vy[0] - vx[0] * U(35) - vz[0] * vz[0].dotProduct(_Beam[1].ptCen() - p0[0]));


Point3d pY0 = pX[0]  + vy[0] * U(320);
Vector3d vxb0 = pX[2] -pY0;
double dMP4length = vxb0.length();
vxb0.normalize();
Vector3d vyb0 = vxb0.crossProduct(vz[0]);
double dMP4width = abs(vyb0.dotProduct(pX[0]-pY0));
dMP4length = dMP4length + abs(vxb0.dotProduct(pX[0]-pY0));

Point3d pY1 = pX[3]  + vy[0] * U(320);
Vector3d vxb1 = pX[1] -pY1;
vxb1.normalize();
Vector3d vyb1 = vxb1.crossProduct(vz[0]);

assignToElementGroup(el[0],TRUE,0,'E');

Body bd0 (pX[0], vx[0],vy[0],vz[0],U(215), U(320), U(8), -1,1,-1);
Body bd1 (pX[1], vx[0],vy[0],vz[0],U(215), U(320), U(8), -1,-1,-1);
Body bd2 (pX[2], vx[0],vy[0],vz[0],U(215), U(320), U(8), 1,-1,-1);
Body bd3 (pX[3], vx[0],vy[0],vz[0],U(215), U(320), U(8), 1,1,-1);

Body bd4 (pX[0], vxb0,vyb0,vz[0],dMP4length, dMP4width, U(8), 1,-1,-1);
Body bd5 (pX[3], vxb1,vyb1,vz[0],dMP4length, dMP4width, U(8), 1,1,-1);

bd0.addPart(bd1);
bd0.addPart(bd2);
bd0.addPart(bd3);
bd0.addPart(bd4);
bd0.addPart(bd5);
BeamCut bc0 (_Beam[0].ptCen() + 0.5 * _Beam[0].solidLength() * vy[0] + vx[0] * U(100) - vz[0] * (vz[0].dotProduct(_Beam[0].ptCen() - p0[0])+U(8)), 
	vx[0],vy[0],vz[0],U(270), U(1000), U(80), -1,1,1);
BeamCut bc1 (_Beam[1].ptCen() + 0.5 * _Beam[1].solidLength() * vy[0] - vx[0] * U(100)- vz[0] * (vz[0].dotProduct(_Beam[1].ptCen() - p0[0])+U(8)),
	vx[0],vy[0],vz[0],U(270), U(1000), U(80), 1,1,1);

for (int i = 0 ; i < arBeam.length(); i++) {
	arBeam[i].addTool(bc0);
	arBeam[i].addTool(bc1);
}

PLine plNoNail0(vz[0]);
plNoNail0.addVertex(pX[0]);
plNoNail0.addVertex(pX[0] - U(215) * vx[0]);
plNoNail0.addVertex(pX[0] - U(215) * vx[0] + U(320) * vy[0]);
plNoNail0.addVertex(pX[0] + U(320) * vy[0]);

PLine plNoNail1(vz[0]);
plNoNail1.addVertex(pX[1]);
plNoNail1.addVertex(pX[1] - U(215) * vx[0]);
plNoNail1.addVertex(pX[1] - U(215) * vx[0] - U(320) * vy[0]);
plNoNail1.addVertex(pX[1] - U(320) * vy[0]);

PLine plNoNail2(vz[0]);
plNoNail2.addVertex(pX[2]);
plNoNail2.addVertex(pX[2] + U(215) * vx[0]);
plNoNail2.addVertex(pX[2] + U(215) * vx[0] - U(320) * vy[0]);
plNoNail2.addVertex(pX[2] - U(320) * vy[0]);

PLine plNoNail3(vz[0]);
plNoNail3.addVertex(pX[3]);
plNoNail3.addVertex(pX[3] + U(215) * vx[0]);
plNoNail3.addVertex(pX[3] + U(215) * vx[0] + U(320) * vy[0]);
plNoNail3.addVertex(pX[3] + U(320) * vy[0]);

PLine plNoNail4(vz[0]);
plNoNail4.addVertex(pX[0]);
plNoNail4.addVertex(pX[0] + U(320) * vy[0]);
plNoNail4.addVertex(pX[2]);
plNoNail4.addVertex(pX[2]  - U(320) * vy[0]);

PLine plNoNail5(vz[0]);
plNoNail5.addVertex(pX[3]);
plNoNail5.addVertex(pX[3] + U(320) * vy[0]);
plNoNail5.addVertex(pX[1]);
plNoNail5.addVertex(pX[1]  - U(320) * vy[0]);



ElemNoNail nonail0(1, plNoNail0);
el[0].addTool(nonail0);
ElemNoNail nonail1(1, plNoNail1);
el[0].addTool(nonail1);
ElemNoNail nonail2(1, plNoNail2);
el[0].addTool(nonail2);
ElemNoNail nonail3(1, plNoNail3);
el[0].addTool(nonail3);
ElemNoNail nonail4(1, plNoNail4);
el[0].addTool(nonail4);
ElemNoNail nonail5(1, plNoNail5);
el[0].addTool(nonail5);

if (_PtG.length() <= 0) _PtG.append((pX[0]+pX[3]) / 2 - vy[0] * U(100));
//Display dpTxt(3);
//dpTxt.addViewDirection(vz[0]);
//dpTxt.draw(T("Windbock"),_PtG[0],vx[0],vy[0],0,0);

Display dp1(3);
dp1.elemZone(el[0],1,'I');
dp1.draw(bd0);
dp1.addViewDirection(vz[0]);
dp1.draw(T("Windbock"),_PtG[0],vx[0],vy[0],0,0);
Display dp0(3);
dp0.elemZone(el[0],0,'I');
dp0.draw(bd0);
dp0.addViewDirection(vz[0]);
dp0.draw(T("Windbock"),_PtG[0],vx[0],vy[0],0,0);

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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`A(49)`^M
M`">8G]]?SI70[,1I8UZN/PYHN@LQOGQ?WOTHN@LQ#<Q@]S]!1S!83[5'Z-^5
M+F"PANUSPI-',.PGVO\`V/UHY@L--TV>%&/>BX6#[4_]U:5V%D-^T2D\']*+
ML=D'VB7U_2B["PSS)/[[?G2N%@,DA&"Y_.BX6-"M"`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@!"0HR2!]:`$\Q/[Z_G2NAV8C2QKU<?AS1=!9C?/B_O?I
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
%`%``_]D!
`

#End
