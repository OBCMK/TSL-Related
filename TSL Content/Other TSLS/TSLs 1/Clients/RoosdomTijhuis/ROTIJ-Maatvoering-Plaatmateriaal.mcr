#Version 7
#BeginDescription



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050419 (v 1.01)
* Change: First revision
*
* Revised: Anno Sportel 060313 (v 1.02)
* Change: Order points and filter out 0 values.
*
*/


Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

String arSRefBmCode[] = {
  "GP"
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(2,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(3,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(4,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

String arSAlignment[] = {T("Left"), T("Right")};
int arNAlignment[] = {0,1};
PropString sAlignment(5, arSAlignment, T("Alignment"));
int nAlignment = arNAlignment[arSAlignment.find(sAlignment,0)];

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimStyle(6,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(7,_DimStyles,"Dimension layout");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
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
CoordSys csEl = el.coordSys();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Set vectors
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//Vectors are set.
Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

//Calculate reference point in vy direction.
Beam arBm[] = el.beam();
Point3d ptMaxY, ptMinY;
double dMaxY, dMinY;
int nYSet = FALSE;

Point3d arPt[0];
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arSRefBmCode.find(bm.name("beamcode").token(0)) != -1){
    if(vz.dotProduct(bm.ptCen() - el.ptOrg()) > 0) continue;
    arPt.append(Body(bm.realBody()).allVertices());
  }
}
for(int i=0;i<arPt.length();i++){
  Point3d pt = arPt[i];
  double dDistY = vy.dotProduct(pt - el.ptOrg());
  if( !nYSet ){
    nYSet = TRUE;
    dMaxY = dDistY;
    dMinY = dDistY;
  }
  else{
    if( (dDistY - dMaxY) > dEps ){
      dMaxY = dDistY;
    }
    else if( (dMinY - dDistY) > dEps ){
      dMinY = dDistY;
    }
  }
}

//Calculate extreme points in vz direction.
GenBeam arGBm[] = el.genBeam();
Point3d ptMaxZ, ptMinZ;
double dMaxZ, dMinZ;
int nZSet = FALSE;

Point3d arPtExtr[0];
for(int i=0;i<arGBm.length();i++){
  GenBeam gBm = arGBm[i];
  arPtExtr.append(Body(gBm.realBody()).allVertices());
}
for(int i=0;i<arPtExtr.length();i++){
  Point3d pt = arPtExtr[i];
  double dDistZ = vz.dotProduct(pt - el.ptOrg());
  if( !nZSet ){
    nZSet = TRUE;
    dMaxZ = dDistZ;
    dMinZ = dDistZ;
  }
  else{
    if( (dDistZ - dMaxZ) > dEps ){
      dMaxZ = dDistZ;
    }
    else if( (dMinZ - dDistZ) > dEps ){
      dMinZ = dDistZ;
    }
  }
}

ptMaxY = el.ptOrg() + vy * dMaxY + vz * dMaxZ;
ptMinY = el.ptOrg() + vy * dMinY + vz * dMaxZ;
ptMaxZ = el.ptOrg() + vz * dMaxZ + vy * dMinY;
ptMinZ = el.ptOrg() + vz * dMinZ + vy * dMinY;
//extreme points calculated

Point3d ptInsert;
if(nAlignment == 0){
  ptInsert = el.ptOrg() + vy * dMinY + vz * (dMaxZ + dDimOff);
}
else{
  ptInsert = el.ptOrg() + vy * dMinY + vz * (dMinZ - dDimOff);
}

Point3d arPtDim[0];

Sheet arSh[] = el.sheet();
Sheet arShToDim[0];
for(int i=0;i<arSh.length();i++){
  Sheet sh = arSh[i];
  if( sh.myZoneIndex() == -1 )arShToDim.append(sh);
}

Point3d arPtShMinMax[0];
for(int i=0;i<arShToDim.length();i++){
  Sheet sh = arShToDim[i];
  PLine plSh = sh.plEnvelope();
  Point3d arPtSh[] = plSh.vertexPoints(FALSE);
  if(arPtSh.length() < 3)return;

  arPtShMinMax.append(arPtSh);

  for(int j=0;j<(arPtSh.length() - 1);j++){
    Point3d ptPrev;
    if(j==0){
      ptPrev = arPtSh[arPtSh.length() - 2];
    }
    else{
      ptPrev = arPtSh[j - 1];
    }
    Point3d ptThis = arPtSh[j];
    Point3d ptNext = arPtSh[j+1];
    Vector3d vFrom(ptPrev - ptThis);
    vFrom.normalize();
    Vector3d vTo(ptNext - ptThis);
    vTo.normalize();
    if( abs((vTo.crossProduct(vFrom)).length() - 1) < dEps )arPtDim.append(ptThis);
    
  }
}

Line lnSort(ptInsert, vy*nStartDim);

arPtShMinMax = lnSort.projectPoints(arPtShMinMax);
arPtShMinMax = lnSort.orderPoints(arPtShMinMax);
if(arPtShMinMax.length() == 0)return;
arPtDim.append(arPtShMinMax[0]);
arPtDim.append(arPtShMinMax[arPtShMinMax.length() - 1]);

Vector3d vDimX = vy;
Vector3d vHeadUp = vz;

arPtDim = lnSort.orderPoints(arPtDim);
arPtDim = lnSort.projectPoints(arPtDim);
Point3d arPtDimTmp[0];
for(int i=0; i<(arPtDim.length() - 1);i++){
	if(i==0){
		arPtDimTmp.append(arPtDim[i]);
	}
	double dBetweenPoints = (arPtDim[i+1] - arPtDim[i]).length();
	if( dBetweenPoints > dEps ){
		arPtDimTmp.append(arPtDim[i+1]);
	}
}
arPtDim = arPtDimTmp;



DimLine dimLine(ptInsert, vDimX, vHeadUp);
Dim dim(dimLine, arPtDim,"<>","{<>}",nDimStyleDelta,nDimStyleCum);
dim.setReadDirection(vy+vz);
dim.transformBy(ms2ps);
dim.setDeltaOnTop(nDeltaOnTop);

dp.draw(dim);

Point3d ptText;
if( nTextSide == -1 ){
  ptText = ptInsert - vy * nTextSide * (dTextOff + dMaxY);
}
else{
  ptText = ptInsert - vy * nTextSide * dTextOff;
}
ptText.transformBy(ms2ps);
dp.draw(el.zone(-1).material(), ptText, vyps, vzps, -nTextSide, 0);

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
    dpDebug.draw( bd );
  }
}





#End
#BeginThumbnail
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
/`%%%%`!1110`4444`?_9
`

#End
