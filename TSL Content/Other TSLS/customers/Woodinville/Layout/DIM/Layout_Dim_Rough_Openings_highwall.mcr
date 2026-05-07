#Version 7
#BeginDescription
KR:1-4-04: added OpeningSF::dGapSide/dGapTop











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


String arDir[]={"Horizontal","Vertical"};
PropString strDir(0,arDir,"Direction");

int kNone = _kLeft-1;
String arSide[]={"None","Left","Center","Right", "Left and right"};
int arISide[]={kNone,_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString strSide(1,arSide,"Side of points",4);
int nSide = arISide[arSide.find(strSide,0)];

String arType[]={"None","Delta","Cumm","Both"};
int arIType[]={_kDimNone,_kDimDelta, _kDimCumm, _kDimBoth};
PropString strType(2,arType,"Chain type",2);
int nType = arIType[arType.find(strType,2)];



if (_bOnInsert) {
  
  reportMessage("\nAfter inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport, you can add others later on with the HSB_LINKTOOLS command."); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(1); // use color red
dp.dimStyle("HSB-vp-highwall"); // dimstyle was adjusted for display in paper space, sets textHeight

if (_bOnDebug) {
  // draw the scriptname at insert point
  dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;


CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

DimLine lnPs; // dimline in PS (Paper Space)
Vector3d vecDimDir, vecDimRead;
if (strDir=="Horizontal") {
  vecDimDir = _XW;
  vecDimRead = _YW;
}
else {
  vecDimDir = _YW;
  vecDimRead = -_XW;
}
 
lnPs = DimLine(_Pt0, vecDimDir, vecDimRead );

DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)
Vector3d vecDDMs = vecDimDir; vecDDMs.transformBy(ps2ms); vecDDMs.normalize();
Vector3d vecDRMs = vecDimRead; vecDRMs.transformBy(ps2ms); vecDRMs.normalize();
 
Point3d pntsMs[0]; // define array of points in MS

// find out the origin point for the dimensioning, and the frame its extrema.
// For that, take the timber perpendicular to the dimline, in most negative direction
Beam arBeams[] = el.beam(); // collect all beams
Beam arRef[] = vecDDMs.filterBeamsPerpendicularSort(arBeams);
if (arRef.length()>0) { // at least one beam in the array
  Beam arLeft[1]; // constuct array with 1 elem
  arLeft[0] = arRef[0]; // take first beam
  pntsMs.append(lnMs.collectDimPoints(arLeft,_kLeft));
  Beam arRight[1]; // constuct array with 1 elem
  arRight[0] = arRef[arRef.length()-1]; // take last beam
  pntsMs.append(lnMs.collectDimPoints(arRight,_kRight));
}
else { // did not find any beam as a reference
  pntsMs.append(el.ptOrg()); // append origin of element as reference point
}

if (nSide!=kNone) {
  Opening arOpenings[] = el.opening(); // collect all openings 

  if (1) { // include the opening gaps
    for (int op=0; op<arOpenings.length(); op++) {
      Opening opng = arOpenings[op];

      OpeningSF opngSF = (OpeningSF) opng;
      double dOffsetDD = 0;
      int nBothSides = FALSE;
      if (opngSF.bIsValid()) { // it is stickframing
        // find out if we have a horizontal dimension line
        if (abs(opng.coordSys().vecX().dotProduct(vecDDMs))>0.5) {
          dOffsetDD = opngSF.dGapSide();
          nBothSides = TRUE; // apply offset to both sides
        }
        else {
          dOffsetDD = opngSF.dGapTop();  
        }
      }

      // now convert the opning to a polyline, then collect the 
      // left dimpoint, and offset in the correct direction,
      // then the right dimpoint
	PLine plOp= opng.plShape();
      if ((nSide==_kLeft)||(nSide==_kLeftAndRight)) {
        Point3d pntOp[] = lnMs.collectDimPoints(plOp,_kLeft);
        if (pntOp.length()>0) {
          Point3d ptD = pntOp[0]-nBothSides*dOffsetDD*vecDDMs;
          pntsMs.append(ptD);
        }
      }
      if ((nSide==_kRight)||(nSide==_kLeftAndRight)) {
        Point3d pntOp[] = lnMs.collectDimPoints(plOp,_kRight);
        if (pntOp.length()>0) {
          Point3d ptD = pntOp[0]+dOffsetDD*vecDDMs;
          pntsMs.append(ptD);
        }
      }
      if (nSide==_kCenter) {
        pntsMs.append(lnMs.collectDimPoints(plOp,_kCenter));
      }
    }
  }
  else { // the old way, without the opening gaps
    // turn openings into plines
    PLine arPlines[0]; // array to collect all the polylines
    // now get the polylines of the openings
    for (int op=0; op<arOpenings.length(); op++) 
      arPlines.append(arOpenings[op].plShape());
    pntsMs.append(lnMs.collectDimPoints(arPlines,nSide));
  }
}

// modify the points such that only the maximum value in the vecDimRead direction is used
double dMax;
// find the maximum value
for (int i=0; i<pntsMs.length(); i++) {
  double dD = vecDRMs.dotProduct(pntsMs[i]);
  if (i==0) dMax = dD;
  if (dMax<dD) dMax = dD;
}
// use the maximum value
for (int i=0; i<pntsMs.length(); i++) {
  double dD = vecDRMs.dotProduct(pntsMs[i]);
  pntsMs[i] += (dMax-dD)*vecDRMs;
}


Dim dim(lnMs,pntsMs,"<>","<>",nType); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dim); 











#End
#BeginThumbnail

#End
