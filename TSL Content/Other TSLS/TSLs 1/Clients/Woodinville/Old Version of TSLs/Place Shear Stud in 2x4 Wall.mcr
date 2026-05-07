#Version 7
#BeginDescription
Select the Wall First
Pick the Stud to Replace 
Pick Midpoint of Stud



mk1-10-04: Added Set to hsbID 78000 for Shear Stud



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
if (_bOnInsert) {

  Beam bmSource = getBeam("Select a beam from the element that can be copied");
 _Element.append(bmSource.element()); // take the element from the bmSource

  _Pt0 = getPoint("Select the insertion point to place the copied beam");

  //_____Vector3d vecXEl = _Element[0].vecX();
  Vector3d vecZEl = _Element[0].vecZ();


CoordSys rot;
rot.setToRotation( 90, bmSource.vecX(), bmSource.ptCen() );
bmSource.transformBy(rot);



  Beam bmNew = bmSource.dbCopy(); // copy the beam in the database
  // bmNew.setD(vecXEl ,2*bmNew.dD(vecXEl )); // double the dimension in the vecXEl direction
  bmNew.setColor(7); // change the color of the copied beam
  _Beam.append(bmNew); // will become _Beam0

  // take second copy
  bmNew = bmSource.dbCopy(); // copy the beam in the database
  bmNew.setColor(7); // change the color of the copied beam
  _Beam.append(bmNew); // will become _Beam1
  // take second copy
   bmNew = bmSource.dbCopy(); // copy the beam in the database
   bmNew.setColor(7); // change the color of the copied beam
  _Beam.append(bmNew); // will become _Beam2
 bmSource.dbErase();

  return;
} // if (_bOnInsert)

// check implementation requirements
if (_Element.length()==0) return; // not attached to an element
_Element[0] = _Element[_Element.length()-1]; // take the last element as the one
if (!_Beam0.bIsValid()) return; // the copied beam was deleted
if (!_Beam1.bIsValid()) return; // the copied beam was deleted

// Make sure that the copied beam stays at the location where the _Beam0 hits the wall.
// Will only work for a perpendicular beam.
CoordSys cs = _Element[0].coordSys(_Pt0);
_Pt0 = cs.ptOrg(); // relocate the tsl insertion point
_Pt0.vis(2);


// Move the copied beam to the location of the point.
// Do this by adding a control point to the copied one.
// Locate the control point at the center of zone 0.
//_____Vector3d vecXEl = cs.vecX();
Vector3d vecZEl = cs.vecZ();
Vector3d vecXEl = cs.vecX();

double dBeamSize = _Beam0.dD(vecZEl);
ElemZone ez0 = _Element[0].zone(0);
double dZone0Thickness = ez0.dH();
double dZone0Pos = ez0.dPosZ();

Point3d ptBack = _Pt0 - dZone0Thickness*vecZEl;ptBack.vis(3);
double dBeamSmall = dZone0Thickness - dBeamSize*2;

Point3d ptCtrl0 = _Pt0 - 0.5*dBeamSize*vecZEl;
_Beam0.setPtCtrl(ptCtrl0,_X0);
ptCtrl0.vis();
_Beam0.setHsbId(78000);
Point3d ptCtrl1 = _Pt0 - 1.5*dBeamSize*vecZEl;
_Beam1.setPtCtrl(ptCtrl1,_X1);
ptCtrl1.vis(1);
_Beam1.setHsbId(78000);
Point3d ptCtrl2 = _Pt0 - 2*dBeamSize*vecZEl - 0.5 * dBeamSmall*vecZEl ;
//Cut cutBack (ptBack, -vecZEl);
//_Beam2.addTool(cutBack);
_Beam2.setD(vecZEl, dBeamSmall);
_Beam2.setPtCtrl(ptCtrl2,_X2);
ptCtrl2.vis();
_Beam2.setHsbId(78000);


// add the script entity to the element group itself
assignToElementGroup(_Element[0],TRUE,0,'E');





#End
#BeginThumbnail




#End
