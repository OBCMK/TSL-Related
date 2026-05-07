#Version 8
#BeginDescription
16-3-04 kr@hsb-cad.com, initial version.
Select first a master beam, then a set of other beams. This script will keep the relative position
of the center points of all the other beams to the master beam center point fixed.
If you delete one of the beams, the TSL is deleted with it.
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

if (_bOnInsert) {
  _Beam.append(getBeam("\nSelect master beam"));
   
  PrEntity ssE("\nSelect a set of beams to be joined",Beam());

  if (ssE.go()) { // let the prompt class do its job, only one run
    int nNumAll = 0;
    Point3d ptCenAll(0,0,0);
    Entity eSet[] = ssE.set();
    for (int e=0; e<eSet.length(); e++) {
      Beam gb = (Beam)eSet[e];
      if (gb.bIsValid()) {
        if (gb==_Beam[0]) continue;
        _Beam.append(gb);
        nNumAll++;
        ptCenAll+=gb.ptCen();
      }
    } 
    if (nNumAll==0) {
      reportMessage("\nNo beams or sheets selected to be joined. Ending insert." );
      eraseInstance();
      return;
    }
    _Pt0 = (1/double(nNumAll))*ptCenAll;
  }

  // store in my _Map the number of additional beams
  _Map.setInt("nBeamLength",_Beam.length());
  for (int g=0; g<_Beam.length(); g++) {
      _Map.setPoint3d("ptCen"+g,_Beam[g].ptCen());
  }
  return;
}

reportMessage("\nNumber of elements in _Beam array: "+ _Beam.length() );
reportMessage("\nNumber stored in nBeamLength: "+ _Map.getInt("nBeamLength") );
if (_Map.getInt("nBeamLength")!=_Beam.length()) {
  // one of mybeams was deleted, but I do not know which one.
  eraseInstance(); // erase myself
  return;
}

// Move all the beams correctly
Point3d ptCen0 = _Map.getPoint3d("ptCen0");
Point3d ptCen0Now = _Beam0.ptCen();
for (int g=1; g<_Beam.length(); g++) {
  Point3d ptTarget = ptCen0Now  + _Map.getPoint3d("ptCen"+g) - ptCen0;
  Vector3d vecMove = ptTarget - _Beam[g].ptCen();
  _Beam[g].transformBy(vecMove);
}




#End
#BeginThumbnail


#End
#BeginMapX

#End