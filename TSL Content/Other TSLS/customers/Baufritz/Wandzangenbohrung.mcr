#Version 7
#BeginDescription
Version 1.4   24-05-2004   th@hsb-systems
   Abstandsmaß von Stabkante ergänzt
Version 1.3   05-04-2004   th@hsb-systems
   TSL-Typ geändert
   Bohrungsrichtung wird mit Kreis visualisiert
   die erste Bohrung ist verschiebbar
Version 1.2   31-03-2004   th@hsb-systems
   zusätzliche Eigenschaft Langloch   //   elongated drill added
   Verbindungsmittel ergänzt  // Hardware added
   Bohrungen können nun senkrecht zur Bohrungsachse beliebig verschoben werden  // Drills/Grips may be moved perpendicular to the drill axis
Version 1.1   16-01-2004   as@hsb-cad.com
Version 1.0   14-01-2004   as@hsb-cad.com

**************
How to use.
**************
This TSL requires a beam, 2 points and an number of drills

On insert:
1. select the beam.
2. select a starting point. (point is projected to the x-axis of the beam.)
3. select an end point. (point is projected to the x-axis of the beam.)
4. enter properties in the dialog

The TSL creates the number of drills on equal distances from each other. The first drill is at the starting point and the last one at the end point.
When the TSL is selected in the drawing the drills can be moved, because they all have grippoints. When the starting point is moved all the other drills are moved as well. The drills are always projected to the xy plane of the beam.

Properties:

- Drill diameter: The property "Drill diameter" allows the user to set the drill diameter.
***********




#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");
PropDouble pDDiam(0,U(18,"mm"),T("Drill diameter"));
PropDouble pDDist(1,U(70),T("Drill offset"));
int nSideAr[] = {1,2,3,4};
PropInt nSide (1,nSideAr,T("Side"));
PropInt nr(20,2, T("Number of drills (at least two)"));
String sYN[] = { T("Yes"), T("No")};

//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
String sHWType[] = { T("Screw"), T("Bolt"), T("Bolt")};//Typ
String sHWDesc[] = { T("Schlüsselschraube"), T("Stehbolzen kurz"), T("Stehbolzen lang")};//Beschreibung 
String sHWModel[] = { T("16 x 220"), T("kurz"), T("lang")};//Model
String sHWMaterial[] = { T("Steel"), T("Steel"), T("Steel")};//Material
String sHWNotes[] = { T("Montage"), T("Montage"), T("Montage")};//Notizen
double dHWLength[] = { U(220), U(220), U(220)};//Länge
double dHWDiam[] = { U(16), U(16), U(16)};//Durchmesser
//Ende Listen

PropString s0 (0, sYN, T("elongated drill"),1);
PropString s1 (1, sHWDesc, T("Hardware"));

if(_bOnInsert){
  Beam bm = getBeam(T("Select a beam"));
  _Beam.append(bm);
  _Pt0 = getPoint(T("Select a starting point"));
  _Pt0 = Line(bm.ptCen(), bm.vecX()).closestPointTo(_Pt0);
  Point3d ptEnd = getPoint(T("Select an end point"));
  showDialog();
  // Project ptEnd to the x-axis of the beam.
  ptEnd = Line(bm.ptCen(), bm.vecX()).closestPointTo(ptEnd);
  //int nr = getInt(T("Number of drills (at least two)?"));
  if(nr<2) nr.set(2);
  // Calculate the distance between the holes. 
  // dotProduct returns the length of the vector (ptGrip-_Pt0) in the direction bm.vecX()
  // division by the number of drills minus 1 results in the distance between the drills.
  double dDistance = bm.vecX().dotProduct(ptEnd-_Pt0)/(nr-1);
  // Place the points, were to drill, in the array of grippoints (_PtG) exept _Pt0.
  // _Pt0 is already a grippoint.
  for (int i = 1; i<(nr); i++){
    _PtG.append(_Pt0+dDistance*i*bm.vecX());
  }
  return;
}

int nHWIndex;
for (int i = 0 ; i < sHWDesc.length() ; i++)
	if (sHWDesc[i] == s1)
		nHWIndex = i;

if(nr<2) nr.set(2);

Vector3d vx, vy, vz;
vx = _X0;
vy = _Y0;
vz = _Z0;

if (nSide == 2) {
	vy = -_Z0;
	vz = _Y0;
}
else if (nSide == 3) {
	vy = -_Y0;
	vz = -_Z0;
}
if (nSide == 4) {
	vy = _Z0;
	vz = -_Y0;
}
_Pt0 = _Pt0 + vz.dotProduct(_Beam0.ptCen() - _Pt0) * vz +  vy * (0.5 *_Beam0.dD(vy) - pDDist);
vx.vis(_Pt0,1);
vy.vis(_Pt0,3);
vz.vis(_Pt0,150);
Display dp(3);


// Grippoints are always on the x-axis of the beam.
for (int i=0;i<_PtG.length();i++){
	_PtG[i] = _PtG[i] - vz.dotProduct(_PtG[i] - _Pt0) * vz+  vy * (0.5 *_Beam0.dD(vy) - pDDist);
  //_PtG[i] = Line(_Beam0.ptCen(), _X0).closestPointTo(_PtG[i]);
}
// Place grippoints in a new array because _Pt0 is not in _PtG.
Point3d ptGrips[0];
// This array must also contain _Pt0.
ptGrips.append(_Pt0);
// And the points that were already in _PtG.
ptGrips.append(_PtG);
for(int i=0;i<ptGrips.length();i++){
  // Drill holes.

  Drill dr(ptGrips[i]- _Beam0.dD(vz) *0.5*vz,ptGrips[i]+_Beam0.dD(vz)*0.5*vz,pDDiam*0.5);
  _Beam0.addTool(dr);
  if (s0 == sYN[0]){
		dr.transformBy(_X0 * 0.5 * pDDiam);
		_Beam0.addTool(dr);
		dr.transformBy(-_X0 * pDDiam);
		_Beam0.addTool(dr);
  }

  PLine plArrow(vz);
  plArrow.addVertex(ptGrips[i] - 0.5 * vz * _Beam0.dD(vz) + 0.6 * pDDiam * vy ,1);
  plArrow.addVertex(ptGrips[i] - 0.5 * vz * _Beam0.dD(vz) - 0.6 * pDDiam * vy, 1);
  plArrow.addVertex(ptGrips[i] - 0.5 * vz * _Beam0.dD(vz) + 0.6 * pDDiam * vy, 1);
  dp.draw(plArrow);

}

Hardware( sHWType[nHWIndex], sHWDesc[nHWIndex], sHWModel[nHWIndex], dHWLength[nHWIndex], dHWDiam[nHWIndex], nr, sHWMaterial[nHWIndex], sHWNotes[nHWIndex]);
setCompareKey(sHWDesc[nHWIndex] + sHWModel[nHWIndex]);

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
M`%`!0`4`%`$T<70M^5-(SE+L2TR`H`*`"@`H`J5)N%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`*!GI0!-''MY/7^54D92E?8DH)"@`H`*`"@`H`J5)N%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
2`!0`4`%`!0`4`%`!0`4``/_9
`


#End
