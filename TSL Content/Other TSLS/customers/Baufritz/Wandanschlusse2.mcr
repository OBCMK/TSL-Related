#Version 7
#BeginDescription
Version 1.1   14.-04.2004   th@hsb-systems.de
   Zonenerkennung bei Innenwänden geändert
Version 1.0   16-1-04   kr@hsb-cad.com
   Initial version



#End
#GroupKeyList Baufritz\Wand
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

double dNailSetBackTopZone1 = U(100);
double dNailSetBackBotZone1 = U(100);
double dNailSetBackTopZone3 = U(300);
double dNailSetBackBotZone3 = U(200);

// Define list of wall types
String arWTAusFertig[] = {"A","J","H"};
String arWTAusRoh[] = {"B","I","K"};
String arWTInKlein[] = {"D","F","E","G"};
String arWTInGross[] = {"L","M"};
String arWTInNoPlatten[] = {"E","G","M"}; // means do not cut zone 3 of ausFertig, do not nail zone 1 of ausFertig

String arWTAusAll[0];
arWTAusAll.append(arWTAusFertig);
arWTAusAll.append(arWTAusRoh);


if (_bOnInsert) {
	_Element.append(getElement(T("Element 0 wählen")));
	_Element.append(getElement(T("Element 1 wählen")));
}

if (_Element.length()<2) { // need at least 2 elements
  eraseInstance();
  return;
}

// define elements
Element el0 = _Element[0];
Element el1 = _Element[1];

// define wall types and coordSys
String typeE0 = el0.code(); // the |
String typeE1 = el1.code(); // the -
CoordSys csE0 = el0.coordSys(); // the |
CoordSys csE1 = el1.coordSys(csE0.ptOrg()); // the -

// locate the _Pt0 of the tsl
_Pt0 = csE1.ptOrg();

// assign to the E zone of element 1, to draw nailing lines correctly on E1
assignToElementGroup(el1,FALSE,0,'E');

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
plZn1E1 = el1.plEnvelope(); plZn1E1.vis();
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
if (nZn3E1!=0) arShE1Z3 = el1.sheet(nZn3E1);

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
    ptStart.vis(); ptEnd.vis();
    ElemNail nl( arZnE1[n], ptStart, ptEnd, arDistE1[n], 0);
    el1.addTool(nl);
}


// Do some graphics representation
if (nZn1E1!=0) {
  Display dp(-1);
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

    // find the intersection points of the plEnvelope of E0 with a vertical line through these points
    Point3d arPt0[] = el0.plEnvelope(pt0E0Base).intersectPoints( pt0E0Base , csE1.vecY() );
    arPt0 = plZone.projectPoints(arPt0);
    Point3d arPt1[] = el0.plEnvelope(pt1E0Base).intersectPoints( pt1E0Base, csE1.vecY() );
    arPt1 = plZone.projectPoints(arPt1);

    // move the points 3mm away
    for (int p=0; p<2; p++) {
      arPt0[p] -= U(3)*csE1.vecX();
      arPt1[p] += U(3)*csE1.vecX();
    }

    // these points define the cutout of the sheeting of the zone 3
    if ( (arPt0.length()>=2) && (arPt1.length()>=2) ) {

      // do the cutout of the sheetings
      PLine plCut( arPt0[0], arPt1[0], arPt1[1], arPt0[1] );
      plCut.close();
      plCut.setNormal(zn3E1.vecZ()); // look at zone
      plCut.vis(1);

      Body bdCut(plCut, 4*zn3E1.dH()*zn3E1.vecZ(), 0 );
      bdCut.vis();
      SolidSubtract ss(bdCut);
      for (int s=0; s<arShE1Z3.length(); s++) {
        arShE1Z3[s].addTool(ss);
      }
    }
    
    // do the sawline on the E1 for zone 3
    ElemSaw sl0(nZn3E1, arPt0[0], arPt0[1], U(19), 0, _kRight, _kTurnAgainstCourse, _kYes);
    el1.addTool(sl0);
    ElemSaw sl1(nZn3E1, arPt1[0], arPt1[1], U(19), 0, _kLeft, _kTurnAgainstCourse, _kYes);
    el1.addTool(sl1);

    // do the nailing line on the E1 for zone 3
    for (int p=0; p<2; p++) {
      arPt0[p] -= U(30)*csE1.vecX();
      arPt1[p] += U(30)*csE1.vecX();
    }
    ElemNail nl0(nZn3E1, arPt0[0], arPt0[1], U(120), 1);
    el1.addTool(nl0);
    ElemNail nl1(nZn3E1, arPt1[0], arPt1[1], U(120), 1);
    el1.addTool(nl1);


  }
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
        reportMessage("\nChanged width of beam to 80.");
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
M!0`4`%`!0`4`%`!0`4`%`!0`^;_7.>Q.1]#S0`R@`H`*`'P_ZU1_>.W\^*`&
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/E^^/\`=7^0H`90`4`%`#XB%E1C
MT#`F@!K`JQ4]0<&@!*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?)]V,]RO]30`
MR@`H`*`"@!\W^OD_WC_.@!E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/;F)#Z9
M7^O]:`&4`%`!0`4`/F^_]5!_04`,H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!Y
M_P!0OLQS^0H`90`4`%`!0`^7DJW8J/TX_I0`R@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`'C_4-_O#^1H`90`4`%`!0`^3[D?\`N_U-`#*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`>G,<@]`&_7']:`&4`%`!0`4`//^H7_>/\A0`R@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`'Q\B0=RO'X$'^0H`90`4`%`!0`_K`?\`9;C\1_\`
M6H`90`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#XOOG_`'6_D:`&4`%`!0`4`/7F
M%QW!!_#D?U%`#*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?#_KD]V`H`90`4`%
M`!0`^/[DG^[_`%%`#*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<C;'5L9P<T`#
MKL=ESG!Q0`V@`H`*`'Q<EAV*G/X#/\Q0`R@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@!\W^N?W8F@!E`!0`4`/A_U@']X%?S&*`&4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`*%)]AZF@3=A*!A0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`^7[X_W5_D*`&4`%`!0`^'_7Q_[P_G0`R@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4#)P*`%PJ]>3Z`\?G_GZTQ:O80L6
MZG\*0)6$H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#Y.1&>
MY7G\"1_(4`,H`*`"@`H`DN`5GD!_O$T`1T`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`X+QEC@?K0*_8"V!A>!^M`6[C:!A0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`#WYCC/8`C\<D_U%`#*`"@`H`*`))R6E+'^(`_
MF*`(Z`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%`+'B@3=A<JO3D^I''Y?Y^E,-7
MN(22<DY/O2'L)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`//^H7_`'C_`"%`#*`"@`H`*`'R_>![%1_(4`,H`*`"@`H`*`"@`H`*
M`"@`H`*`"@!VT+]_KZ#_`#Q3%>^P%B1CH/04@2L-H&%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`2JA-L[=E8?_7_I0!%0`4`%
M`!0`^3[D?^[_`%-`#*`"@`H`*`"@`H`*`"@`H`*`'!<C)X'K0)L-VW[G'OW_
M`/K4PM?<;2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`]>8G'IAOZ?UH`90`4`%`!0`]N84/<$C\.#_4T`,H`*`"@`H`
M*`"@`H`*`%`).!0`ORK[M^@_Q_SUIBU?]?U;^MA"2QY.:0)6$H&%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/C^[(.
MY7^HH`90`4`%`!0`\\P#V8Y_$#'\C0`R@`H`*`"@`H`*`"@!P4`9;CV'7_ZU
M`K]@+'&!P/3_`!]:`L-H&%`!0`4`%`!0`4`%`"@%CP,T";L+E5Z?,?7M_G_.
M*8:L;2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#XOOG_=;^
M1H`90`4`%`!0`\?ZAO\`>'\C0`R@`H`*`"@`H`4*3[#U-`F["[@OW.OJ?\\4
MPM?<0G)R:0Q*`"@`H`*`"@`H`*`"@!VT+]_K_=[TQ7OL!8D8Z#T%($AM`PH`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'P_ZY!V)P?H>#0`R
M@`H`*`"@!Z?<D_W<_J*`&4`%`!0`H&3@4`+A5Z\GT!X_/_/UIBU>PA8MU/X4
M@2L)0,*`"@`H`*`"@`H`*`'!21GH/4T";#<%^YP?7O\`_6_SS3"U]QM(84`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.C8+(K'H"#0`
MC*58J>H.*`$H`*`"@!\7.]?53^G/]*`&4`%`#@O&6.!^M`K]@+8&%X'ZT!;N
M-H&%`!0`4`%`!0`4`%`"@$G`&3[4!L+\J]?F/Z?Y_P`\TQ:L0DL>3FD"5A*!
MA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#YO]
M?)_O'^=`#*`"@`H`?%]\_P"ZW\C0`T`L>*!-V%RJ].3ZD<?E_GZ4PU>XA))R
M3D^](>PE`!0`4`%`!0`4`%`!0`X+@9;@>G<_Y_SF@5^P%N,#@>GK]:`L-H&%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M^7[X_P!U?Y"@!E`!0`4`2PJ%F3=UW#@?U_S^5`KWV&%B1CH/04`E8;0,*`"@
M`H`*`"@`H`*`%"D_0=3Z4";L+D+]WD_WO\/\_E3"U]Q"<G)I#$H`*`"@`H`*
M`"@`H`*`%"EN@)^E%[";2$Z=:!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`#Y>=C>JC]./Z4`,H`<%R,G@>M`FPW;?N<>_?_P"M3"U]Q%8JP8=0
M<TABR*%D91T!(H`;0`4`%`!0`4`%`"@9.!0`N`OWN3Z>GU_S^5,5[["%B?H.
M@]*0)6$H&%`!0`4`%`!0`4`%`!0`4`2/F0D@EO;N/\^U2M"5IN-W=FY%.P[=
M@V@_=/X'K_G_`#BB_<+VW&].M,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`2,"RQX_ND?J:`&_*ONWZ#_'_`#UIBU?]?U;^MA"2QY.:0)6$H&%`"DDG
M).2:`$H`*`"@`H`*`'!>,G@>OK]*!7`M@848'UY-`6[C:!A0`4`%`!0`4`%`
M!0`4`%`!0`4`%`#MV?O#/OWI6["MV#;G[IS[=Z+]POW#=V;D46"W8-H/W3^!
MZ_Y_SBB_<+VW&].M,84`*HR?;O0Q-BX4]&_,?_KI:A=B$8IC$H`*`"@`H`*`
M"@`H`*`"@!P4`9;CV'7_`.M0*_8>S?N%`X&X\?E0%B*@84`%`!0`4`%`!0`4
M`*`6/`S0)NPN57I\Q]>W^?\`.*8:L0DDY)R?>D/82@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!V[/WAGW[TK=A6[!MS]TY]N]%^X7[AN[-R*+!;L&T'[
MI_`]?\_YQ1?N%[;@#C(/?K0`A&*8P!['I_*D(",4QB4`%`!0`4`%`!0`H4GV
M'J:!-V'#KB,<^I_SQ]?Y4PM?<:PPQR<GUI#'#F`^S#'X@Y_D*`&4`%`!0`4`
M%`!0`4`.VA?O]?[O>F*]]@+$C'0>@I`D-H&%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`*%+=`3]*+V$VD+NS]X9]^]*W8+=@V]U.?YT7"_<-Q[X
M/IG_`#_]:BP6$)).2<FF,2@!P/&T]/7TI"?<0C!P:8Q*`"@`H`4#)P*`%PJ]
M>3Z`\?G_`)^M,6KV'$$@&1L#LHZ_EV_'Z\T@2L(7)&U?E7T'?Z^O^<8H&,H`
M*`"@`H`*`"@`H`<%)&>@]30)L-P7[G!]>_\`];_/-,+7W&TAA0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y"`W.,>XS28FM!6#GDY8#OG-"L)
M-";V[G/UYHLA\J`L2,#@>@HL%AM,84`%`!0`Y?FPI_`^E)Z:B>FHVF,*`'!>
M,L<#]:!7[#E#-P@VKW)/\S_G\Z`MW`_NC@*=X_B/;Z#_`!^O%`QA))R3DF@!
M*`"@`H`*`"@`H`4`DX`R?:@-AY54^]\S>@/`^O\`]:F3=O80OO/SCZ8[?Y_R
M:+@HVV$*<94[A[=O\_E[TAW[C:!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`'3I0`[>W<Y^O-*R%RH-P/5?RXHL%F&%/0D?7_/]*-0U_K^
MOU#9Z%3^./YT7"XA4KU!'UIWN":8H1B,A21]*5T%T*%*Y)XXZ9YHO<3=QH!8
M\4QMV'#`.%&YOI_3_/TIAJ]Q2-IS(<M_=S_/T^G7Z4A[#68MCH`.@'^?_KT`
M*)"!@X9?0_YX_"@`VJWW&P?1C_7I^>/QH`:05.&!!]#0`E`!0`4`%`#U3@,Y
MVK^I^E.Q+ET0%^-J#:._/)^M%PY>K&4B@H`4'!R*`%W!OO#\1U_^O_/WIBM;
M;^OZ_I`4XRIW#V[?Y_+WI!?N-H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`H8KT)'THM<328$DG).30,7:%^]^0Z__`%OYTQ7O
ML.&6&20J#_/`[G_)-($K"%P!A!@'J3U/^'T_,F@8R@`H`*`"@!XD(&#AE]#_
M`)X_"@`VJWW&P?1C_7I^>/QH`:05.&!!]#0`J(7/'XGL*!-I#MR)C9\S>IZ#
MZ?\`UZ9-F]]AA))R3D^](O82@`H`*`"@`H`4'!R*`%W!OO#\1U_^O_/WIBM;
M;^OZ_I`4XRIW#V[?Y_+WI!?N-H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`."Y&<@#U-`FPW;?N<>_?_P"M3"U]QM(84`%`!0`4`%`!
M0`4`*!DX%`$R_+'^\^91_#Z?X?UIV(<F]%_7IW&L1(`%;:!T0GC\^GYX_&D4
MDD1D%3A@0?0T#$H`*`"@`H`*`"@`H`*`%!P<B@!=P;[P_$=?_K_S]Z8K6V_K
M^OZ0%.,J=P]NW^?R]Z07[C:!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`*`2<"@!>%_VC^@_Q_E]:8M6(26/)S2!*PE`PH`*`"@`H`*`"@`H`<%XR
M>!Z^OTH%<"V!A1@?7DT!;N("0<@X/M0/<7*M]X8/J/\`#_\`53%9K84[MF,[
ME'IV_P`/ZT@N,H&%`!0`4`%`!0`4`%`!0`4`*#@Y%`"[@WWA^(Z__7_G[TQ6
MMM_7]?T@V9^X=WMW_P`_3-`7[C:0PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`'!<#+''MW/^??\`6@5^P%CC`X'I_CZT!8;0,*`"@`H`*`"@`H`*`%`+'@9H
M$W87Y5Z?,?T_S_GFF&K$)).2<GWI#V$H`*`"@!02#D'!]J`W%RK?>&#ZC_#_
M`/53%9K8"I`R.1ZBD%QM`PH`*`"@`H`*`"@`H`*`"@`H`=OS]\;O?O\`Y^N:
M8K=@V9^X=WMW_P`_3-`7[C:0PH`*`"@`H`*`"@`H`*`"@`H`4*3[#U-`F["Y
M"_=Z^O\`A_G/TIA:^XA.3DTAB4`%`!0`4`%`!0`4`%`#MH7[_!]._P#];_/%
M,5[[`6)&.@]!2!(;0,*`"@`H`*`"@`H`4$@Y!P?:@-Q<JWWA@^H_P_\`U4Q6
M:V`J0,CD>HI!<;0,*`"@`H`*`"@`H`*`"@`H`*`';\_?&[W[_P"?KFF*W8-F
M?N'=[=_\_3-`7[C:0PH`*`"@`H`*`"@!0,G`H`7`7[W)]`?\_I^E,6KV$+%N
MI_"D"5A*!A0`4`%`!0`4`%`!0`X*2,]!ZF@38;@OW.O][O3"U]QM(84`%`!0
M`4`%`!0`4`%`!0`4`*"0<@X/M0&XN5;[PP?4?X?_`*J8K-;`5(&1R/44@N-H
M&%`!0`4`%`!0`4`%`!0`4`%`#M^?OC=[]_\`/US3%;L&S/W#N]N_^?IF@+]Q
MM(84`%`!0`X+QDG`_P`_Y]*!7`M@87@?K0%NXV@84`%`!0`4`%`!0`4`*`2<
M`9/M0&PN%7K\Q].W^?\`.:8M6(26/)S2!*PE`PH`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`4$@Y!P?:@-Q=P;[P_$=?_K_S]Z8K6V_K^OZ0%.,J=P]NW^?R]Z07
M[C:!A0`4`%`!0`4`%`!0`4`%`!0`[?G[XW>_?_/US3%;L&S/W3GVZ'_/TS0%
M^X@!8\4@;L+D+T^8^O;_`#_GWIAJQ"23DG)]Z0]A*`"@`H`*`"@`H`*`"@!P
M7`RQP/IR:!7[`6XP.!Z>OUH"PV@84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`"@X.10`NX-]X?B.O_`-?^?O3%:VW]?U_2`IQE3N'MV_S^7O2"_<;0
M,*`"@`H`*`"@`H`*`"@`H`*`'%B1CH/04"2L-H&%`!0`4`%`!0`4`%`"A2?H
M.I]*!-V%R%^[R?7T^G^?RIA:^XA.3DTAB4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`H.#D4`+N#?>'XCK_\`7_G[TQ6MM_7]?T@*<94[
MA[=O\_E[T@OW&T#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%`R<"@!<!?
MO<G^[_C_`)_*F*]]A"Q/T'0>E($K"4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`%!P<B@!=P;[P_$=?_`*_\_>F*UMOZ_K^D
M!3C*G</;M_G\O>D%^XV@84`%`!0`4`%`!0`4`%`!0`4`%`!0`X+QD\#U]?I0
M*X%L#"\#U[G_`#_G-`6[C:!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H.#D4`+N!^\,^XX/^?UIBM;8-F?N'=[
M=_\`/TS0%^XVD,*`"@`H`*`"@`H`*`"@!0"QX&:!-V%^5>GS']/\_P">:8:L
M0DDY)R?>D/82@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`';\_?&[W[_Y^N:8K=@V9^X=WMW_S],T!
M?N-I#"@`H`*`"@`H`=M"_?X/IW_^M_GBF*]]@+$C'0>@I`D-H&%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`.WY^^-WOW_`,_7-,5NP;,_<.[V[_Y^F:`OW&TAA0`X*2,]
M!ZF@38;@OW.O][O3"U]QM(84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.WY^
M^-WOW_S]<TQ6[!A5Z_,?3M_G_.:`U8A)8\G-($K"4#"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
&`H`*`/_9
`

#End
