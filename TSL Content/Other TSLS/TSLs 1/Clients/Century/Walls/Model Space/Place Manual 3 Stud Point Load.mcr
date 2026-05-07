#Version 7
#BeginDescription
KR: 27-1-2005: on element constructed, the point load beams are regenerated.
    As a source for that, a stud of the element is choosen.
mk:12-9-04:added third beam and changed insertion to center of middle stud
KR: 16-9-2003: This script requires the selection of 1 beam and an insert location:
    The one beam will be copied to the insert location.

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
Unit(1,"mm"); // script uses mm

Beam bmSource;
if (_bOnInsert) {

  bmSource = getBeam("Select a beam from the element that can be copied");
 _Element.append(bmSource.element()); // take the element from the bmSource
  _Pt0 = getPoint("Select the insertion point to place the copied beam");
}

// check implementation requirements
if (_Element.length()==0) return; // not attached to an element
_Element[0] = _Element[_Element.length()-1]; // take the last element as the one


if ( _bOnElementConstructed || _bOnRecalc) {

  // check if there exist still some beams of me, if there are, delete them
  // This could be the case on recalc
  for (int b=0; b<_Beam.length(); b++) {
    _Beam[b].dbErase();
  }
  _Beam.setLength(0); 


 if (!bmSource.bIsValid()) {
    // we have to find a suitable beam to copy
    // for that loop over the beams of the element, and find a stud
    Beam arBm[] = _Element[0].beam();
    for (int b=0; b<arBm.length(); b++) {
      if (arBm[b].type()==_kStud) {
        // we have found a good candidate to copy
        bmSource = arBm[b];
        break; // out of for loop
      }
    }
 }

}

if (_bOnInsert || _bOnElementConstructed || _bOnRecalc) {

if (!bmSource.bIsValid()) {
  reportMessage("\n"+scriptName()+" for element "+_Element[0].number()+" did not find a source beam to copy.");
  reportMessage("\nPlease correct manually.");
  return;
}


// now create new beams
 Vector3d vecXEl = _Element[0].vecX();
 Vector3d vecYEl = _Element[0].vecY();

  Beam bmNew = bmSource.dbCopy(); // copy the beam in the database
bmNew.setColor(2); // change the color of the copied beam
_Beam.append(bmNew); // will become _Beam0
bmNew.setHsbId(01);
String strModuleHandle = bmNew.handle();
bmNew.setModule(strModuleHandle);


  // take second copy
bmNew = bmSource.dbCopy(); // copy the beam in the database
bmNew.setColor(2); // change the color of the copied beam
_Beam.append(bmNew); // will become _Beam1
bmNew.setHsbId(02);
bmNew.setModule(strModuleHandle);

  // take second copy
bmNew = bmSource.dbCopy(); // copy the beam in the database
bmNew.setColor(2); // change the color of the copied beam
_Beam.append(bmNew); // will become _Beam2
bmNew.setHsbId(03);
bmNew.setModule(strModuleHandle);


} 


if (_Beam.length()<3) return; // now 2 is a valid index
Beam bm0 = _Beam[0];
Beam bm1 = _Beam[1];
Beam bm2 = _Beam[2];

// Make sure that the copied beam stays at the location where the _Beam0 hits the wall.
// Will only work for a perpendicular beam.
CoordSys cs = _Element[0].coordSys(_Pt0);
_Pt0 = cs.ptOrg(); // relocate the tsl insertion point
_Pt0.vis();


// Move the copied beam to the location of the point.
// Do this by adding a control point to the copied one.
// Locate the control point at the center of zone 0.
Vector3d vecXEl = cs.vecX();
double dBeamSize = bm0.dD(vecXEl);
ElemZone ez0 = _Element[0].zone(0);
double dZone0Thickness = ez0.dH();
double dZone0Pos = ez0.dPosZ();
Point3d ptCtrl0 = _Pt0 + (dZone0Pos + 0.5*dZone0Thickness)*cs.vecZ() +1*dBeamSize*vecXEl;
bm0.setPtCtrl(ptCtrl0,bm0.vecX());
ptCtrl0.vis();
Point3d ptCtrl1 = _Pt0 + (dZone0Pos + 0.5*dZone0Thickness)*cs.vecZ() +0 *dBeamSize*vecXEl;
bm1.setPtCtrl(ptCtrl1,bm1.vecX());
ptCtrl1.vis();
Point3d ptCtrl2 = _Pt0 + (dZone0Pos + 0.5*dZone0Thickness)*cs.vecZ() -1*dBeamSize*vecXEl;
bm2.setPtCtrl(ptCtrl2,bm2.vecX());
ptCtrl2.vis();

// add the script entity to the element group itself
assignToElementGroup(_Element[0],TRUE,0,'E');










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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`R3_5/]#294=UZF?4G0%`!0
M`4`%`!0`4`.CZGZ5+,,1\*]?T9)4G(%`!0`4`%`!0`4`12?ZU/P_G5K8N.S-
M$#`P*T-1:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`9)_JG^AI,J.Z]3/J3H"@`H`*`"@`H`*`'1]3]*EF&(^%>OZ,D
MJ3D"@`H`*`"@`H`*`(W_`-:GX?SJULRE\+-&M#8*`"@`H`*`"@`H`*`"@`H`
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
A!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`




#End
