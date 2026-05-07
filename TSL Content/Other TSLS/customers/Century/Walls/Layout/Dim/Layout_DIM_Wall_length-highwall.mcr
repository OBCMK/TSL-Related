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
dp.dimStyle("HSB-vp-high"); // dimstyle was adjusted for display in paper space, sets textHeight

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
arRef.setLength(1); // reduce the list to the first only
//pntsMs.append(lnMs.collectDimPoints(arRef,_kLeft));
// pntsMs.append(el.ptOrg()); // append origin of element as reference point
//

Beam arBottom[0];
for (int b=0;b<arBeams.length(); b++){
	if (arBeams[b].type()==_kSFBottomPlate){
		arBottom.append(arBeams[b]);
	}
}

Vector3d vecDir = -vecDDMs;
arBottom = vecDir.filterBeamsParallelUnique(arBottom);
if (arBottom.length()==0) {
	reportNotice("\nNo Bottom Beams found");
}
else{
	Beam bmBottom = arBottom[0];
	double dd, dd2;
	if (bmBottom.vecX().dotProduct(vecDir)>0) { dd = bmBottom.dLMax(); dd2 =  bmBottom.dLMin(); }
	else { dd = bmBottom.dLMin(); dd2 =  bmBottom.dLMax(); }

      Point3d ptOO = bmBottom.ptRef() + dd*bmBottom.vecX();
	pntsMs.append(ptOO);

      Point3d ptEE = bmBottom.ptRef() + dd2*bmBottom.vecX();
	pntsMs.append(ptEE);

	ptOO.transformBy(ms2ps);
      ptOO.vis(1);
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
