#Version 8
#BeginDescription
Version 1.9   25.05.2010   th@hsb-systems.de
   - neue Option 'Wandtyp=35'
     Typ 30: Wandtypzuordnung unver‰ndert
     Typ 35: A,B,C,D,E,F = fertige AW
                 J,K,L,Q klein
                 M,N roh groﬂ
     Typ 40: A,B,C = fertige AW
                 D,F,T,E,G IW klein
                 L fertig groﬂ
                 M roh groﬂ
Version 1.8   04.07.2005   th@hsb-systems.de
   - Gruppenzuordnung auf Element1 begrenzt
Version 1.7   07.03.2005   th@hsb-systems.de
   - neue Option 'Wandtyp'
     Typ 30: Wandtypzuordnung unver‰ndert
     Typ 40: A,B,C = fertige AW
                 D,F,T,E,G IW klein
                 L fertig groﬂ
                 M roh groﬂ
Version 1.6   09.06.2004   th@hsb-systems.de
   - Hinweismeldung bei unvollst‰ndiger Analyse erg‰nzt
   - Wandtypen W,Y,X,Z,T erg‰nzt
Version 1.5   09.06.2004   th@hsb-systems.de
   Eigenschaft Anschluﬂholz zeigen erg‰nzt
   Absaugung S‰ge <ja>
Version 1.4   09.06.2004   th@hsb-systems.de
   Ausrichtung S‰gelinie und S‰geindex korrigiert
   Darstellung Beiholz bei Innenwandverbindung unterdr¸ckt
   Griffe f¸r vertikales Verschieben der Maschinenbearbeitung erg‰nzt
Version 1.3   11.05.2004   th@hsb-systems.de
   S‰ge an Abst‰nde angepasst
Version 1.2   11.05.2004   th@hsb-systems.de
   Visualisierung und Abst‰nde als Eigenschaften
Version 1.1   14.04.2004   th@hsb-systems.de
   Zonenerkennung bei Innenw‰nden ge‰ndert
Version 1.0   16-1-04   kr@hsb-cad.com
   Initial version









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
U(1,"mm");

String sArType[] = {"30", "35","40"};
PropString sType(0,sArType,"Wandtyp",1);


PropDouble dNailSetBackTopZone1 (0,U(140),T("Offset") + " " + T("Top") + " " + T("Zone") + " 1");
PropDouble dNailSetBackBotZone1 (1,U(20),T("Offset") + " " + T("Bottom") + " " + T("Zone") + " 1");
PropDouble dNailSetBackTopZone3 (2,U(135),T("Offset") + " " + T("Top") + " " + T("Zone") + " 3");
PropDouble dNailSetBackBotZone3 (3,U(110),T("Offset") + " " + T("Bottom") + " " + T("Zone") + " 3");

PropDouble dBBT(4,U(100), T("Width")+ " " + T("of connecting beam"));

PropDouble dKBB(6,U(70), T("Width") + " " + T("Symbol"));
PropDouble dKHH(5,U(300), T("Height")+ " " + T("Symbol"));




PropInt nColor (1,30,T("Color") + " " + T("Symbol"));

//general string arrays
String sArNY[] = {T("No"), T("Yes")};
String sArCourse[] =  {T("against Course"), T("with Course")};
String sArSide[] = {T("Left"), T("Right")};

//Saw Props
PropInt nToolIndexSaw(10,1,T("Toolindex") + " " + T("Saw"));
PropString sTurnSaw(10,sArCourse,T("Turning Direction") + " " + T("Saw"));
int nTurnSaw = _kTurnAgainstCourse; if (sTurnSaw == sArCourse[1])nTurnSaw = _kTurnWithCourse;
PropString sSideSaw(11,sArSide ,T("Side") + " " + T("Saw"));
int nSideSaw = _kLeft; if (sSideSaw == sArSide[1])nSideSaw = _kRight;
PropString sVacuumSaw(12,sArNY,T("Vacuum") + " " + T("Saw"),1);
int nVacuumSaw = _kNo; if (sVacuumSaw == sArNY[1])nVacuumSaw = _kYes;
PropString sOverShootSaw(13,sArNY,T("Overshoot") + " " + T("Saw"),1);
int nOverShootSaw = _kNo; if (sOverShootSaw == sArNY[1])nOverShootSaw = _kYes;


/*
//Mill Props
PropInt nToolIndexMill(20,1,T("Toolindex") + " " + T("Mill"));
PropString sTurnMill(20,sArCourse,T("Turning Direction") + " " + T("Mill"));
int nTurnMill = _kTurnAgainstCourse; if (sTurnMill == sArCourse[1])nTurnMill = _kTurnWithCourse;
PropString sSideMill(21,sArSide ,T("Side") + " " + T("Mill"));
int nSideMill = _kLeft; if (sSideMill == sArSide[1])nSideMill = _kRight;
PropString sVacuumMill(22,sArNY,T("Vacuum") + " " + T("Mill"));
int nVacuumMill = _kNo; if (sVacuumMill == sArNY[1])nVacuumMill = _kYes;
PropString sOverShootMill(23,sArNY,T("Overshoot") + " " + T("Mill"),1);
int nOverShootMill = _kNo; if (sOverShootMill == sArNY[1])nOverShootMill = _kYes;
*/

// NailProps
PropInt nToolIndexNail(30,1,T("Toolindex") + " " + T("nailingline"));
PropInt nColorNail (31,11,T("Color") + " " + T("nailingline"));
PropDouble dNailSpacing(32, U(120), T("Spacing nailingline"));


PropString sShowConnection (14,sArNY,T("Anschlussholz zeigen"),1);
if (_bOnInsert) {
	_Element.append(getElement(T("Element 0 w‰hlen")));
	_Element.append(getElement(T("Element 1 w‰hlen")));
	showDialog();
}


// Define list of wall types
String arWTAusFertig[0];
String arWTAusRoh[0];
String arWTInKlein[0];
String arWTInGross[0];
String arWTInNoPlatten[0]; // means do not cut zone 3 of ausFertig, do not nail zone 1 of ausFertig

if (sType == "30") {
	//arWTAusFertig
	arWTAusFertig.append("A");
	arWTAusFertig.append("J");
	arWTAusFertig.append("H");
	arWTAusFertig.append("W");
	arWTAusFertig.append("Y");
	//arWTAusRoh[] = {"B","I","K", "X", "Z"};
	arWTAusRoh.append("B");
	arWTAusRoh.append("I");
	arWTAusRoh.append("K");
	arWTAusRoh.append("X");
	arWTAusRoh.append("Z");
	//arWTInKlein[] = {"D","F","E","G"};
	arWTInKlein.append("D");
	arWTInKlein.append("F");
	arWTInKlein.append("E");
	arWTInKlein.append("G");
	//arWTInGross[] = {"L","M", "T"};
	arWTInGross.append("L");
	arWTInGross.append("M");
	arWTInGross.append("I");
	//arWTInNoPlatten[] = {"E","G","M"}; // means do not cut zone 3 of ausFertig, do not nail zone 1 of ausFertig
	arWTInNoPlatten.append("E");
	arWTInNoPlatten.append("G");
	arWTInNoPlatten.append("M");
}
else if (sType == "35"){
	//arWTAusFertig
	arWTAusFertig.append("A");
	arWTAusFertig.append("B");
	arWTAusFertig.append("C");
	arWTAusFertig.append("D");
	arWTAusFertig.append("E");
	arWTAusFertig.append("F");

	arWTInKlein.append("J");
	arWTInKlein.append("K");
	arWTInKlein.append("L");
	arWTInKlein.append("Q");

	arWTInGross.append("M");
	arWTInGross.append("N");	
}
else if (sType == "40"){
	//arWTAusFertig
	arWTAusFertig.append("A");
	arWTAusFertig.append("B");
	arWTAusFertig.append("C");
	//arWTInKlein[]
	arWTInKlein.append("D");
	arWTInKlein.append("F");
	arWTInKlein.append("T");
	arWTInKlein.append("E");// 'rohe zwischenwand klein wand' zuordnung unklar
	arWTInKlein.append("G");// 'rohe zwischenwand klein wand' zuordnung unklar
	//arWTInGross[]
	arWTInGross.append("L");
	//arWTInNoPlatten[]// means do not cut zone 3 of ausFertig, do not nail zone 1 of ausFertig
	arWTInNoPlatten.append("M");
}


String arWTAusAll[0];
arWTAusAll.append(arWTAusFertig);
arWTAusAll.append(arWTAusRoh);


if (_Element.length()<2) { // need at least 2 elements
  eraseInstance();
  return;
}

if (nColor > 255 || nColor < 0) nColor.set(11);
if (nColorNail > 255 || nColorNail < 0) nColorNail.set(11);

// define elements
Element el0 = _Element[0];
Element el1 = _Element[1];

Vector3d  vx1 = el1.coordSys().vecX();
Vector3d  vy1 = el1.coordSys().vecY();
Vector3d  vz1 = el1.coordSys().vecZ();
Point3d p1 = el1.coordSys().ptOrg();

// define wall types and coordSys
String typeE0 = el0.code(); // the |
String typeE1 = el1.code(); // the -
CoordSys csE0 = el0.coordSys(); // the |
CoordSys csE1 = el1.coordSys(csE0.ptOrg()); // the -

//detremine if wallconnection is of type inside
int bIsInsideConnection = FALSE;
if ((typeE0 == "D" || typeE0 == "E" ||typeE0 == "F"||typeE0 == "G"||typeE0 == "L"||typeE0 == "M") &&
	 (typeE1 == "D" || typeE1 == "E" ||typeE1 == "F"||typeE1 == "G"||typeE1 == "L"||typeE1 == "M"))
	bIsInsideConnection = TRUE;

// locate the _Pt0 of the tsl
_Pt0 = csE1.ptOrg();

// assign to the E zone of element 1, to draw nailing lines correctly on E1
assignToElementGroup(el1,TRUE,0,'E');

// determine the zone 1 and zone 3 of E1 on the side of E0
int nZn1E1 = 0; // not defined by default
int nZn3E1 = 0; // not defined by default
ElemZone zn1E1, zn3E1;
PLine plZn1E1,plZn3E1;

// use E1 zone 1 and 3
if (csE1.vecZ().dotProduct(csE0.ptOrg()-csE1.ptOrg()) > U(0.01)) { //TH: ...ptOrg()) > 0)
  zn1E1 = el1.zone(1);
  zn3E1 = el1.zone(3);
  if (zn1E1.dH()>U(0.1)) nZn1E1 = 1;
  if (zn3E1.dH()>U(0.1)) nZn3E1 = 3;
}
else { // use E1 zone -1 and -3  
  zn1E1 = el1.zone(-1);
  zn3E1 = el1.zone(-3);
double dGG = zn3E1.dH();
  if (zn1E1.dH()>U(0.1)) nZn1E1 = -1;//TH: <U(-0.1)
  if (zn3E1.dH()>U(0.1)) nZn3E1 = -3;//TH: <U(-0.1)
}
plZn1E1 = el1.plEnvelope(); plZn1E1.vis(1);
plZn3E1 = el1.plEnvelope();

// determine the element zones of E0
ElemZone zn1E0 = el0.zone(1);
ElemZone zn6E0 = el0.zone(-1);
ElemZone zn5E0 = el0.zone(5); // just used for outside of element 0
ElemZone zn10E0 = el0.zone(-5);

// determine the extreme points of the E0 on the axis of E1 
double dXE1MinE0= csE1.vecX().dotProduct( zn5E0.ptOrg() - csE1.ptOrg() ); 
double dXE1MaxE0= csE1.vecX().dotProduct( zn10E0.ptOrg() - csE1.ptOrg() ); 
if (dXE1MinE0>dXE1MaxE0) {
  double dTemp = dXE1MinE0; dXE1MinE0 = dXE1MaxE0; dXE1MaxE0 = dTemp;
}

// determine the sheeting of element 1 on zone 1
Sheet arShE1Z1[0];
if (nZn1E1!=0) arShE1Z1 = el1.sheet(nZn1E1);

// determine the sheeting of element 1 on zone 3
Sheet arShE1Z3[0];
if (nZn3E1!=0)arShE1Z3 = el1.sheet(nZn3E1);


// determine Z-Values of frame
Beam bm[] = el1.beam();
Beam bmTop[0], bmBot[0];
for (int i = 0; i < bm.length(); i++){
	if (bm[i].name("hsbId") == "4") bmTop.append(bm[i]) ;
	if (bm[i].name("hsbId") == "32") bmBot.append(bm[i]) ;
}
double dOKBot, dUKTop=U(200000);
for (int i = 0; i < bmTop.length(); i++)
	if (dUKTop > bmTop[i].ptCen().Z() - 0.5 * bmTop[i].dD(csE1.vecY())-_Pt0.Z())
		dUKTop = bmTop[i].ptCen().Z() - 0.5 * bmTop[i].dD(csE1.vecY())-_Pt0.Z();

for (int i = 0; i < bmBot.length(); i++)
	if (dOKBot < bmBot[i].ptCen().Z() + 0.5 * bmBot[i].dD(csE1.vecY())-_Pt0.Z())
		dOKBot = bmBot[i].ptCen().Z() + 0.5 * bmBot[i].dD(csE1.vecY())-_Pt0.Z();




// place nailing lines on element 1
int arZnE1[0]; // list of zones to nail
double arDistE1[0]; // list of nailing distances
Point3d arPtXE1[0]; // list of points determining the X positions of nailing lines

if (arShE1Z1.length()>0) { // zone 1 has sheeting on

  // nailing for placing an extra positioning holz on top of zone 1 of E1
  // only in case the E0 is innen klein and E1 is not aus
  if ( ( arWTInKlein.find(typeE0)>=0 ) && ( arWTAusAll.find(typeE1)<0 )) { // found E0 and not E1
    // nail on the outside of zone 0
    arZnE1.append(nZn1E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn1E0.ptOrg()); // on bottom surface of zone 1, so on the beams
    arZnE1.append(nZn1E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn6E0.ptOrg());
  }

  // nailing of the outer side of E0 on E1 zone 1 should always be done, 
  // except for E1 an ausFertig, and E0 an arWTInNoPlatten
  else if (!(( arWTInNoPlatten.find(typeE0)>=0 ) && ( arWTAusFertig.find(typeE1)>=0 ))) { // found E0 and E1
    // nail on the outside of element 0
    arZnE1.append(nZn1E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn5E0.ptOrg()); // on outside surface of E0
    arZnE1.append(nZn1E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn10E0.ptOrg()); // on outside surface of E0
  }
  
}

if (arShE1Z3.length()>0) { // zone 3 has sheeting on

  // nailing of the outer side of E0 on E1 zone 3 should only be done, 
  // for E1 an ausFertig, and E0 an arWTInNoPlatten
  if (( arWTInNoPlatten.find(typeE0)>=0 ) && ( arWTAusFertig.find(typeE1)>=0 )) { // found E0 and E1
    // nail on the outside of element 0
    arZnE1.append(nZn3E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn5E0.ptOrg()); // on outside surface of E0
    arZnE1.append(nZn3E1);
    arDistE1.append(U(500));
    arPtXE1.append(zn10E0.ptOrg()); // on outside surface of E0
  }
}


// now do the nailing lines
for (int n=0; n<arZnE1.length(); n++) {
    ElemZone znE1 = el1.zone(arZnE1[n]);
    double dPosZTop = znE1.dPosZ() + znE1.dH();
    double dPosZPt = csE1.vecZ().dotProduct(arPtXE1[n]-csE1.ptOrg());
    // move point to the surface
    arPtXE1[n] += (dPosZTop-dPosZPt)*csE1.vecZ();
    Point3d pt = arPtXE1[n]; pt.vis();
    // find the starting and ending point of the nailing line
    Point3d pnts[] = plZn1E1.intersectPoints(arPtXE1[n],csE1.vecY());
    if (pnts.length()<2) continue;
    double dNailSetBackBot = dNailSetBackBotZone1;
    double dNailSetBackTop = dNailSetBackTopZone1;
    if (arZnE1[n]!=nZn1E1) { // zone is not 1, so take the other SetBack values
        dNailSetBackBot = dNailSetBackBotZone3;
        dNailSetBackTop = dNailSetBackTopZone3;
    }
    Point3d ptStart = pnts[0] + dNailSetBackBot *csE1.vecY();
    Point3d ptEnd = pnts[1] - dNailSetBackTop *csE1.vecY();
	 if (_PtG.length() <= n){
		_PtG.append(arPtXE1[1]);
		_PtG[_PtG.length()-1].setZ(ptStart.Z());
		_PtG.append(arPtXE1[1]);
		_PtG[_PtG.length()-1].setZ(ptEnd.Z());
	 }
	 ptStart.setZ(_PtG[0].Z());
	 ptEnd.setZ(_PtG[1].Z());
    ptStart.vis(); ptEnd.vis();
    ElemNail nl( arZnE1[n], ptStart, ptEnd, arDistE1[n], nToolIndexNail);
    el1.addTool(nl);
}



// Do some graphics representation
if (nZn1E1!=0) {
  Display dp(6);
  Point3d ptL0 = csE1.ptOrg() + 5*csE1.vecX()*zn1E1.dH();
  Point3d ptL1 = csE1.ptOrg() -  5*csE1.vecX()*zn1E1.dH();
  Point3d ptL2 = csE1.ptOrg();
  Point3d ptL3 = csE1.ptOrg() + 10*zn1E1.vecZ()*zn1E1.dH();
  PLine pl1(ptL0,ptL1);
  dp.draw(pl1);
  PLine pl2(ptL2,ptL3);
  dp.draw(pl2);
}


// cut the sheeting of zone 3 of E1, but only if the E1 is of type arWTAusFertig
// and E0  is not in arWTInNoPlatten
// in this case also add some saw line, and some extra nailing lines on zone 3
if ((arWTAusFertig.find(typeE1)>=0) && ( arWTInNoPlatten.find(typeE0)<0 )) { // found not E0 and E1

  Point3d pnts[0]; // points where the vertical lines should go
  pnts.append(zn5E0.ptOrg()); // on outside surface of E0
  pnts.append(zn10E0.ptOrg()); // on outside surface of E0

  if (arShE1Z3.length()>0) { // zone 3 has sheeting on

    pnts = Line( csE1.ptOrg(), csE1.vecX() ).orderPoints(pnts);
    Plane plZone(zn3E1.ptOrg()+zn3E1.vecZ()*zn3E1.dH(),zn3E1.vecZ());
    pnts = plZone.projectPoints(pnts);
    
    // find the points on the plOutlineWall on E0
    PLine plOutlineE0 = el0.plOutlineWall();
    Point3d pt0E0Base = plOutlineE0.closestPointTo(pnts[0]);
    Point3d pt1E0Base = plOutlineE0.closestPointTo(pnts[1]);

pt0E0Base.vis(33);
pt1E0Base.vis(44);

	Point3d arPtSh0[0];
	double dMin0 = p1.Z(), dMax0 = p1.Z(),dMin1, dMax1;
	//check if sheet intersects base point
	for (int i = 0; i < arShE1Z3.length(); i++) {
		// check at base0
		double dDist = abs(vx1.dotProduct(pt0E0Base-p1));
		double dDist1 = abs(vx1.dotProduct((arShE1Z3[i].ptCen()- vx1 * 0.5 * arShE1Z3[i].solidWidth() ) - p1));//
		double dDist2 = abs(vx1.dotProduct((arShE1Z3[i].ptCen() + vx1 * 0.5 * arShE1Z3[i].solidWidth()) - p1));
		if (dDist > dDist1 && dDist <= dDist2 ||
			 dDist > dDist2 && dDist <= dDist1){
			PlaneProfile pp = arShE1Z3[i].profShape(pt0E0Base);
			PLine plSh[]= pp.allRings();
			arPtSh0 = plSh[0].intersectPoints(pt0E0Base, vy1);
			if (arPtSh0.length()>0){
				if (dMin0 > arPtSh0[0].Z()) dMin0 = arPtSh0[0].Z();
				if (dMax0 < arPtSh0[arPtSh0.length()-1].Z()) dMax0 = arPtSh0[arPtSh0.length()-1].Z();
			}
			else{
				reportNotice("\n"+ scriptName() + ": \n" + "Unvollst‰ndige Berechnung, bitte Verbindung zwischen Wand " + 
						el0.number() + " und " + el1.number() + " kontrollieren!");
			}

		// check at base1
		dDist = abs(vx1.dotProduct(pt1E0Base-p1));
		if (dDist > dDist1 && dDist <= dDist2 ||
			 dDist > dDist2 && dDist <= dDist1){
			PlaneProfile pp = arShE1Z3[i].profShape(pt0E0Base);
			PLine plSh[]= pp.allRings();
			arPtSh0 = plSh[0].intersectPoints(pt0E0Base, vy1);
			if (arPtSh0.length()>0){
				if (dMin1 > arPtSh0[0].Z()) dMin1 = arPtSh0[0].Z();
				if (dMax1 < arPtSh0[arPtSh0.length()-1].Z()) dMax1 = arPtSh0[arPtSh0.length()-1].Z();
			}
		}
		}
	}//end for arShE1Z3.length()


    // find the intersection points of the plEnvelope of E0 with a vertical line through these points
    Point3d arPt0[] = el0.plEnvelope(pt0E0Base).intersectPoints( pt0E0Base , csE1.vecY() );
	 arPt0 = plZone.projectPoints(arPt0);
    Point3d arPt1[] = el0.plEnvelope(pt1E0Base).intersectPoints( pt1E0Base, csE1.vecY() );
    arPt1 = plZone.projectPoints(arPt1);
	 if (dMax0 !=0) {
		arPt0[0].setZ(dMin0);
		arPt0[1].setZ(dMax0);
	 }
	 if (dMax1 !=0){
		arPt1[0].setZ(dMin1);
		arPt1[1].setZ(dMax1);
	 }
    // move the points 3mm away
    for (int p=0; p<2; p++) {
      arPt0[p] -= U(3)*csE1.vecX();
      arPt1[p] += U(3)*csE1.vecX();
    }

	 if (_PtG.length() <= 2){
		_PtG.append(arPt0[0]);
		_PtG[_PtG.length()-1].setZ(arPt0[0].Z());
		_PtG.append(arPt0[1]);
		_PtG[_PtG.length()-1].setZ(arPt0[1].Z());
	 }
	 arPt0[0].setZ(_PtG[2].Z());
	 arPt1[0].setZ(_PtG[2].Z());
	 arPt0[1].setZ(_PtG[3].Z());
	 arPt1[1].setZ(_PtG[3].Z());

    // these points define the cutout of the sheeting of the zone 3
    if ( (arPt0.length()>=2) && (arPt1.length()>=2) ) {

      // do the cutout of the sheetings
      PLine plCut( arPt0[0], arPt1[0], arPt1[1], arPt0[1] );
      plCut.close();
      plCut.setNormal(zn3E1.vecZ()); // look at zone
      plCut.vis(11);

      Body bdCut(plCut, 4*zn3E1.dH()*zn3E1.vecZ(), 0 );
      bdCut.vis(170);
      SolidSubtract ss(bdCut);
      for (int s=0; s<arShE1Z3.length(); s++) {
        arShE1Z3[s].addTool(ss);
      }
    }
    
    // do the sawline on the E1 for zone 3
	 PLine plSl0(csE1.vecZ());
	 plSl0.addVertex(arPt0[0]+ dNailSetBackBotZone3 * csE1.vecY());
	 plSl0.addVertex(arPt0[1]);
    ElemSaw sl0(nZn3E1, plSl0 , U(19), 0, nSideSaw * -1, nTurnSaw, nOverShootSaw );
	 sl0.setVacuum(nVacuumSaw);
    el1.addTool(sl0);
	 
	 plSl0.transformBy(Vector3d(arPt1[0]-arPt0[0]));
    ElemSaw sl1(nZn3E1, plSl0, U(19), 0, nSideSaw  , nTurnSaw, nOverShootSaw );
	 sl1.setVacuum(nVacuumSaw);
    el1.addTool(sl1);


    // do the nailing line on the E1 for zone 3
    for (int p=0; p<2; p++) {
      arPt0[p] -= U(30)*csE1.vecX();
      arPt1[p] += U(30)*csE1.vecX();
    }
    ElemNail nl0(nZn3E1, arPt0[0] + dNailSetBackBotZone3 * csE1.vecY(), arPt0[1], dNailSpacing, nToolIndexNail);
    el1.addTool(nl0);
    ElemNail nl1(nZn3E1, arPt1[0] + dNailSetBackBotZone3 * csE1.vecY(), arPt1[1], dNailSpacing, nToolIndexNail);
    el1.addTool(nl1);


  }
}

for (int i = 0; i < _PtG.length(); i++){
	_PtG[i] = _PtG[i] - csE1.vecZ().dotProduct(_PtG[i]-_Pt0) * csE1.vecZ();
}

// do the following part only on these events
if (_bOnElementConstructed || _bOnInsert || _bOnRecalc || _bOnDebug) {

  // if the E1 is of type arWTAusFertig
  // and E0  is not in arWTInNoPlatten
  // add some beiholz, and possibly change the studwidth from 60 to 80
  if ((arWTAusFertig.find(typeE1)>=0) && 
    (arWTInNoPlatten.find(typeE0)<0 ) ) 
  {
    // determine the beams of element 1
    Beam arBmE1[] = el1.beam();
   
    // loop over the beams and find the studs that are placed at the connection with E0
    // find the most left, and most right one, in the E1 vecX direction
    // use the dXE1MinE0 and dXE1MaxE0 for that
    Beam bmE1L,bmE1R;
    double dXE1L = dXE1MaxE0; // initialize with the maximum value it could ever be
    double dXE1R = dXE1MinE0; // initialize with the minimum value it could ever be
    for (int b=0; b<arBmE1.length(); b++) {
      Beam bm = arBmE1[b];
      // project the centerpoint of the beam on the vecX of E1
      double dDot = csE1.vecX().dotProduct(bm.ptCen()-csE1.ptOrg());
      if ((dDot>=dXE1MinE0)&&(dDot<=dXE1MaxE0)) { // the point is in the range of the E0
        if (dDot<=dXE1L) { // we have a new left beam
           dXE1L = dDot; bmE1L = bm;
        }
        if (dDot>=dXE1R) { // we have a new right beam
           dXE1R = dDot; bmE1R = bm;
        }
      }
    }

    // if E0 is in arWTInKlein, change the studwidth from 60 to 80
    if (arWTInKlein.find(typeE0)>=0) { // found it
      // just check that we have only one beam.
      // If more then one is found, do nothing
      if ((bmE1L.bIsValid())&&(bmE1L==bmE1R)) { // most left and most right are the same, so only one
        reportMessage("\n" + T("Changed width of beam to 80."));
        bmE1L.setD(csE1.vecX(),U(80)); // change the dimension in the csE1.vecX direction
        bmE1L.setColor(1);
      }
    }

    if (0) { // not in use yet
      // loop over beams, determine the top and bottom plate
      Beam bmE1Top,bmE1Bot;
      for (int b=0; b<arBmE1.length(); b++) {
        if (arBmE1[b].beamCode()=="A") bmE1Top = arBmE1[b];
        if (arBmE1[b].beamCode()=="U") bmE1Bot = arBmE1[b];
      }
    }
  }
}


//display of symbols
Display dpE1(nColor);


Point3d pX = (arPtXE1[0] + arPtXE1[1])/2;
pX.vis(66);
Point3d pXK[0];
pXK.append(pX);
pXK.append(pX - dKBB * csE1.vecX());
pXK.append(pX - dKBB * csE1.vecX() + dKHH * csE1.vecY());
pXK.append(pX + dKHH * csE1.vecY());

double dXX,dYY[3];
dXX = dBBT / 2 ;
dYY[0] = dOKBot;
dYY[1] = dUKTop/2  - 0.5 * (dKHH + dOKBot);
dYY[2] = dUKTop  - dYY[1] - dKHH - dYY[0];

// draw beiholz
if (bIsInsideConnection == FALSE && sShowConnection == sArNY[1]) {
for (int j = 0; j < 3; j++){
	for (int i = 0; i < pXK.length(); i++) pXK[i].transformBy(-dXX * csE1.vecX());
	for (int i = 0; i < pXK.length(); i++)	pXK[i].transformBy(dYY[j] * csE1.vecY());	
	for (int k = 0; k < 2; k++){	
		PLine plKlotz(csE1.vecZ());
		plKlotz.addVertex(pXK[0]);
		plKlotz.addVertex(pXK[1]);
		plKlotz.addVertex(pXK[2]);
		plKlotz.addVertex(pXK[3]);
		plKlotz.close();
		dpE1.draw(plKlotz);
		if (k == 0)
			for (int i = 0; i < pXK.length(); i++) pXK[i].transformBy((2*dXX + dKBB)* csE1.vecX());
	}
	for (int i = 0; i < pXK.length(); i++) pXK[i].transformBy((-dXX - dKBB)* csE1.vecX());
}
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`"`Y`-`D[JXM`Q"<"@3=A:!A0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`(OW1]*;%'9"TAB-T_$4T*6WW?F+2&%`!0`4`%`!0`4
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
>`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``/_9
`






#End
