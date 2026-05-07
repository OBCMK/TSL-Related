#Version 7
#BeginDescription
mk:2-9-04:added the first and last perp beam to the dim array and also only dim hsbid 53334 which is set to bridging
KR:10-10-2003: added the perpendicular text possibility
KR:1-6-2004: origin is now most "left" point of dimension line, and not the startpoint of the timbers on zone 0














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
String arHsbId[] = {"53333","53334","41147","53340","53341","53342","41143","4101","41144","41146","41145","53335","53336","53337","53338","53339","130","5000","4113","66","67","68","69","74","84","85","88","90","73","105","214"};//these timber ids will not appear in the dim lineType
/////

Unit(1,"mm"); // script uses mm

String arDir[]={"Horizontal","Vertical"};
PropString strDir(0,arDir,"Direction");

String arSide[]={"Left","Center","Right", "Left and right"};
int arISide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString strSide(1,arSide,"Side of beams/sheets");
int nSide = arISide[arSide.find(strSide,0)];

String arAllZones[]={"Use zone index","All"};
PropString strAllZones(2,arAllZones,"Zones to use");

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,"Zone index",5); // index 5 is default


String arTextDir[]={"None","Parallel","Perpendicular"};
int arITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

PropString strTextDirD(3,arTextDir,"Delta text direction");
int nTextDirD = arITextDir[arTextDir.find(strTextDirD,0)];

PropString strTextDirC(4,arTextDir,"Cumm text direction",1);
int nTextDirC = arITextDir[arTextDir.find(strTextDirC,1)];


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
dp.dimStyle("HSB-VP_floor"); // dimstyle was adjusted for display in paper space, sets textHeight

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
Vector3d vecDimDir; 
if (strDir=="Horizontal") {
  lnPs = DimLine(_Pt0, _XW, _YW );
  vecDimDir = _XW;
}
else {
  lnPs = DimLine(_Pt0, _YW, -_XW );
  vecDimDir = _YW;
}
 
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

Vector3d vecDDMs = vecDimDir; vecDDMs.transformBy(ps2ms);

Point3d pntsMs[0]; // define array of points in MS

Beam arBeams[] = el.beam(); // collect all beams

// find out the origin point for the dimensioning. 
// For that, take the timber perpendicular to the dimline, in most negative direction
Beam arRef[] = vecDDMs.filterBeamsPerpendicularSort(arBeams);
if (arRef.length() == 0) return;
Beam arFirst[0];
arFirst.append(arRef[0]);
pntsMs.append(lnMs.collectDimPoints(arFirst,_kLeft));
Beam arLast[0];
arLast.append(arRef[arRef.length()-1]);
pntsMs.append(lnMs.collectDimPoints(arLast,_kRight));


/////////
// AS
/////////
for(int i=0;i<arBeams.length();i++){
  if( !arBeams[i].vecX().isParallelTo(el.vecY()) )continue; //only use vertical beams
  //Extreme points of this beam
  Point3d ptMinBmVert = arBeams[i].ptRef() + arBeams[i].vecX() * arBeams[i].dLMin();
  Point3d ptMaxBmVert = arBeams[i].ptRef() + arBeams[i].vecX() * arBeams[i].dLMax();
  //Flag, if true point is dimmed
  int nDimPtMinBmVert = TRUE;
  int nDimPtMaxBmVert = TRUE;

  //Loop over all beams
  for(int j=0;j<arBeams.length();j++){
    //Only use horizontal beams
    if( arBeams[j].vecX().isParallelTo(el.vecY()) )continue;
    //calculate extremepoints of this beam
    Point3d ptMinBmHor = arBeams[j].ptRef() + arBeams[j].vecX() * arBeams[j].dLMin();
    Point3d ptMaxBmHor = arBeams[j].ptRef() + arBeams[j].vecX() * arBeams[j].dLMax();
    //only use horizontal beams with extreme points on both sides of the vertical beam
    if( arBeams[j].vecX().dotProduct(arBeams[i].ptCen() - ptMinBmHor) *
        arBeams[j].vecX().dotProduct(arBeams[i].ptCen() - ptMaxBmHor) > 0 ) continue;
    //Check if the vertical beam has a t-connection with a horiozontal beam on the bottom of the vertical beam.
    if( (abs(arBeams[i].vecX().dotProduct(ptMinBmVert - arBeams[j].ptCen())) - 0.5 * arBeams[j].dH()) < U(0.5) ){
      //If so pointis not dimmed
      nDimPtMinBmVert = FALSE;
    }
    //Check if the vertical beam has a t-connection with a horizontal beam on the top of the vertical beam
    if( (abs(arBeams[i].vecX().dotProduct(ptMaxBmVert - arBeams[j].ptCen())) - 0.5 * arBeams[j].dH()) < U(0.5) ){
      //If so pointis not dimmed
      nDimPtMaxBmVert = FALSE;
    }
  }

  //Dim points.  
  if( nDimPtMinBmVert ){
    pntsMs.append(ptMinBmVert);
  }
  if( nDimPtMaxBmVert ){
    pntsMs.append(ptMaxBmVert);
  }
}
/////////
// AS
/////////
Line ln(el.ptOrg(), el.vecY());
pntsMs = ln.orderPoints(pntsMs);


 //pntsMs.append(el.ptOrg()); // append origin of element as reference point







if (strAllZones=="All") {
    GenBeam arGBeams[] = el.genBeam(); // collect all 
    pntsMs.append(lnMs.collectDimPoints(arGBeams,nSide));
}
else {
  if (nZone==0) { // we only take the beams
    Beam arBmFl[0];
    for (int b=0; b<arBeams.length(); b++) {
      String strId = arBeams[b].name("hsbId");
      if (arHsbId.find(strId)==-1) {
        arBmFl.append(arBeams[b]);
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arBmFl,nSide));
  }
  else { // take the sheeting from a zone
    Sheet arSheets[] = el.sheet(nZone); // collect all sheet from the correct zone element 
    pntsMs.append(lnMs.collectDimPoints(arSheets,nSide));
  }
}


Dim dim(lnMs,pntsMs,"<>","<>",nTextDirD,nTextDirC); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(_XW+_YW);
dp.draw(dim); 














#End
#BeginThumbnail

#End
