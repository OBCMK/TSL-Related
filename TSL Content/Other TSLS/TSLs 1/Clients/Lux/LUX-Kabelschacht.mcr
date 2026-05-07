#Version 6
#BeginDescription
# Version 1.07  as@hsb-cad.com
# 24-03-2004 Add Text: Kabelschacht ads/geg.
# Version 1.06  as@hsb-cad.com
# 24-03-2004 Add OPM prop Type
# Version 1.05  as@hsb-cad.com
# 22-03-2004 Make the beamcut work properly
# Version 1.04  as@hsb-cad.com
# 02-03-2004 Add housing in beams
# Version 1.03  as@hsb-cad.com
# 02-03-2004 Add uper and lower GT
# Version 1.02
# Date created: 11-02-2004
# Author: as@hsb-cad.com



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#BeginContents
PropDouble dWidth(0,U(320),T("Width"));
PropDouble dHeight(1,U(1300),T("Height"));
PropDouble dHeightGT(2,U(560),T("Height Grifftasche"));

// PropString
// Define which type of Kabelschacht.
String arSType[] = {"GT3","GT4"};
PropString sType(0,arSType,T("Type"),0);

// PropInt's
// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nZne(0,arZones,T("Zone"),0);
int nZone = nZne;
if (nZone>5)nZone = -nZone+5;

// Factor used to switch vector if Kableschacht is on the back of the element.
int factor = nZone/abs(nZone); //factor = 1 or -1

// Insert select element and two points.
if(_bOnInsert){
  _Element.append(getElement(T("Select") +" "+ T("element")));
  _PtG.append(getPoint(T("Select") +" "+ T("reference") + " " + T("point")));
  _Pt0 = getPoint(T("Select") +" "+ T("insertion") + " " + T("point"));
}

// Check if element and points are selected
if(_Element.length() == 0){eraseInstance(); return;}
if(_PtG.length() == 0){eraseInstance(); return;}

Element el = _Element[0];


//Place _Pt0 and _PtG[0] on the bottom of the element, on zone 0, on the side of the zone which is selected.
double dBeamW = el.dBeamWidth();
if(nZone>0) dBeamW = 0;
Vector3d vProj = (el.ptOrg()-dBeamW*el.vecZ()) - _Pt0;
double dProjZ = el.vecZ().dotProduct( vProj );
double dProjY = el.vecY().dotProduct( vProj );
_PtG[0] = _PtG[0] + dProjY*el.vecY() + dProjZ*el.vecZ();_PtG[0].vis(1);
_Pt0 = _Pt0 + dProjY*el.vecY() + dProjZ*el.vecZ();_Pt0.vis(3);

// Set OPM props
showDialogOnce();

Vector3d vX = el.vecX();
Vector3d vY = el.vecY();
Vector3d vZ = el.vecZ();
// ***
// Find upper and lower beam.
// ***
Beam arBms[] = el.beam();
Beam arBottomBms[0];
Beam arTopBms[0];
for(int i = 0;i<arBms.length();i++){
  if(arBms[i].beamCode().token(0)=="U") arBottomBms.append(arBms[i]);
  if(arBms[i].beamCode().token(0)=="O") arTopBms.append(arBms[i]);
}
if(arBottomBms.length()==0) {reportNotice("No beam with beamcode 'O' found !"); return;}
if(arTopBms.length()==0) {reportNotice("No beam with beamcode 'U' found !"); return;}
// ***
// End find upper and lower beam.
// ***
// Create beams.
// ***
if(_bOnInsert){
  Beam bmLeft;
  Point3d ptIns = _Pt0 + el.dBeamHeight()*vX + dHeightGT*vY;
  bmLeft.dbCreate(ptIns , vY, vZ, vX, dHeightGT, el.dBeamWidth(), el.dBeamHeight(), 0, -1*factor, -1);
  bmLeft.assignToElementGroup(el,TRUE);
  bmLeft.setColor(32);
  for(int i=0;i<arTopBms.length();i++){
    // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
    // of the center of the opening, otherwise it is not considered
    Point3d ptMinBm = 	arTopBms[i].ptRef() +
						arTopBms[i].dLMin()*arTopBms[i].vecX();
    Point3d ptMaxBm =	arTopBms[i].ptRef() +
						arTopBms[i].dLMax()*arTopBms[i].vecX();
    double dBXMin = vX.dotProduct(ptMinBm - bmLeft.ptCen());
    double dBXMax = vX.dotProduct(ptMaxBm - bmLeft.ptCen());
    if(dBXMin*dBXMax < 0){
      bmLeft.stretchDynamicTo(arTopBms[i]);
      break;
    }
  }
  for(int i=0;i<arBottomBms.length();i++){
    // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
    // of the center of the opening, otherwise it is not considered
    Point3d ptMinBm =	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMin()*arBottomBms[i].vecX();
    Point3d ptMaxBm =	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMax()*arBottomBms[i].vecX();
    double dBXMin = vX.dotProduct(ptMinBm - bmLeft.ptCen());
    double dBXMax = vX.dotProduct(ptMaxBm - bmLeft.ptCen());
    if(dBXMin*dBXMax < 0){
      bmLeft.stretchDynamicTo(arBottomBms[i]);
      break;
    }
  }

  Beam bmRight;
  ptIns = ptIns + dWidth*vX;
  bmRight.dbCreate(ptIns, vY, vZ, vX, dHeightGT, el.dBeamWidth(), el.dBeamHeight(), 0, -1*factor, 1);
  bmRight.assignToElementGroup(el,TRUE);
  bmRight.setColor(32);
  for(int i=0;i<arTopBms.length();i++){
    // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
    // of the center of the opening, otherwise it is not considered
    Point3d ptMinBm =	arTopBms[i].ptRef() +
						arTopBms[i].dLMin()*arTopBms[i].vecX();
    Point3d ptMaxBm =	arTopBms[i].ptRef() +
						arTopBms[i].dLMax()*arTopBms[i].vecX();
    double dBXMin = vX.dotProduct(ptMinBm - bmLeft.ptCen());
    double dBXMax = vX.dotProduct(ptMaxBm - bmLeft.ptCen());
    if(dBXMin*dBXMax < 0){
      bmRight.stretchDynamicTo(arTopBms[i]);
      break;
    }
  }
  for(int i=0;i<arBottomBms.length();i++){
    // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
    // of the center of the opening, otherwise it is not considered
    Point3d ptMinBm =	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMin()*arBottomBms[i].vecX();
    Point3d ptMaxBm =	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMax()*arBottomBms[i].vecX();
    double dBXMin = vX.dotProduct(ptMinBm - bmLeft.ptCen());
    double dBXMax = vX.dotProduct(ptMaxBm - bmLeft.ptCen());
    if(dBXMin*dBXMax < 0){
      bmRight.stretchDynamicTo(arBottomBms[i]);
      break;
    }
  }
}
// ***
// End create beams.
// ***
// Start creating GT
// ***
// General settings for GT
TslInst tslGT;
String strScriptName = "LUX_Grifftasche_noDialog"; // name of the script
Vector3d vecUcsX = vX;
Vector3d vecUcsY = vY;
Beam lstBeams[0];
Element lstElements[] = { el }; // will become _Element0
Point3d lstPoints[0];

int lstPropInt[] = { nZne }; // use zone given in OPM.
double lstPropDouble[0];
double dGTW = U(237);
double dGTH = U(137);
double dGTRot = 0;
double dGTMillW = U(10);
double dGTMillD = U(8);
String lstPropString[0];
// End general settings
// Settings for GT on top
lstPropDouble.setLength(0);
lstPropString.setLength(0);
lstPropString.append(T("Yes"));
lstPropString.append(T("Middle"));
lstPropString.append(T("Bottom"));

lstPoints.setLength(0);
for(int i=0;i<arTopBms.length();i++){
  // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
  // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = 	arTopBms[i].ptRef() +
						arTopBms[i].dLMin()*arTopBms[i].vecX();
  Point3d ptMaxBm =	arTopBms[i].ptRef() +
						arTopBms[i].dLMax()*arTopBms[i].vecX();
  double dBXMin = vX.dotProduct( ptMinBm - (_Pt0 + (el.dBeamHeight()+0.5*dWidth)*vX) );
  double dBXMax = vX.dotProduct( ptMaxBm - (_Pt0 + (el.dBeamHeight()+0.5*dWidth)*vX) );
  if(dBXMin*dBXMax < 0){
    double dEl = vY.dotProduct( ( arTopBms[i].ptCen()+0.5*arTopBms[i].dW()*vY )  -_Pt0 );
    lstPoints.append(_Pt0 + (el.dBeamHeight() + 0.5*dWidth)*vX + dEl*vY);
        
    Body body(lstPoints[0]-0.5*arTopBms[i].dW()*vY,vX,vY,vZ,
                      dWidth,2*arTopBms[i].dW(),U(30),0,0,-1*factor);
//    Display displ(1);
//    displ.draw(body);
    BeamCut bcTop(lstPoints[0]-0.5*arTopBms[i].dW()*vY,vX,vY,vZ,
                              dWidth,2*arTopBms[i].dW(),U(30),0,0,-1*factor);
    arTopBms[i].addTool(bcTop);
    break;
  }
}
Point3d ptTop = lstPoints[0];ptTop.vis(3);

if(_bOnInsert){
  tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    lstPropInt, lstPropDouble,lstPropString ); // create new instance
}  
// Settings for GT on bottom
lstPropDouble.setLength(0);
lstPropString.setLength(0);
lstPropString.append(T("Yes"));
lstPropString.append(T("Middle"));
lstPropString.append(T("Top"));

lstPoints.setLength(0);
for(int i=0;i<arBottomBms.length();i++){
  // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
  // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = 	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMin()*arBottomBms[i].vecX();
  Point3d ptMaxBm =	arBottomBms[i].ptRef() +
						arBottomBms[i].dLMax()*arBottomBms[i].vecX();
  double dBXMin = vX.dotProduct( ptMinBm - (_Pt0 + (el.dBeamHeight()+0.5*dWidth)*vX) );
  double dBXMax = vX.dotProduct( ptMaxBm - (_Pt0 + (el.dBeamHeight()+0.5*dWidth)*vX) );
  if(dBXMin*dBXMax < 0){
    double dEl = vY.dotProduct(
      ( arBottomBms[i].ptCen()-0.5*arBottomBms[i].dW()*vY )  -_Pt0 );
    lstPoints.append(_Pt0 + (el.dBeamHeight() + 0.5*dWidth)*vX - dEl*vY);
        
    Body body(lstPoints[0]+0.5*arBottomBms[i].dW()*vY,vX,vY,vZ,
                      dWidth,2*arBottomBms[i].dW(),U(30),0,0,-1*factor);
//    Display displ(1);
//    displ.draw(body);
    BeamCut bcBottom(lstPoints[0]+0.5*arBottomBms[i].dW()*vY,vX,vY,vZ,
                              dWidth,2*arBottomBms[i].dW(),U(30),0,0,-1*factor);
    arBottomBms[i].addTool(bcBottom);
    break;
  }
}
Point3d ptBottom = lstPoints[0];ptBottom.vis(1);
double dElH = vY.dotProduct(ptTop - ptBottom);

if(_bOnInsert){
  tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    lstPropInt, lstPropDouble,lstPropString ); // create new instance
}
// Settings for GT's in the middle.
if(sType == "GT3"){ //Equals GT3
  lstPropDouble.setLength(0);
  lstPropDouble.append(dWidth); //Width GT
  lstPropDouble.append(dHeightGT); //Height GT
  lstPropString.setLength(0);
  lstPropString.append(T("No")); //Without rabbit.
  lstPropString.append(T("Right"));
  lstPropString.append(T("Top"));

  lstPoints.setLength(0);
  lstPoints.append(_Pt0 + el.dBeamHeight()*vX + dHeight*vY); // will become _Pt0

  if(_bOnInsert){
    tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
      lstPropInt, lstPropDouble, lstPropString ); // create new instance
  }
}
else if(sType == "GT4"){  //Equals GT4
  lstPropDouble.setLength(0);
  lstPropString.setLength(0);
  lstPropString.append(T("Yes"));
  lstPropString.append(T("Middle"));
  lstPropString.append(T("Middle"));

  lstPoints.setLength(0);
  lstPoints.append(ptBottom + vY*1/3*dElH);
  if(_bOnInsert){
    tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
      lstPropInt, lstPropDouble, lstPropString ); // create new instance
  }
  lstPoints.setLength(0);
  lstPoints.append(ptBottom + vY*2/3*dElH);
  if(_bOnInsert){
    tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
      lstPropInt, lstPropDouble, lstPropString ); // create new instance
  }
}
else{
  reportNotice("No type selected.\nSelect a type in the dialog of the TSL.\n");
}
// ***
// End create GT
// ***

Display dp(1);
Point3d ptText = ptBottom + vY*0.5*dElH;
// Place ptText on top of zone that needs to be milled for GT. 
for(int i = 1*factor; i<=nZone; i++){
  // if zone is on the back of the element, also subtract the thickness of zone 0
  if(nZone<0){
    ptText = ptText - el.zone(0).dH()*vZ;
  }
  ptText = ptText + el.zone(i).dH()*vZ*factor;
}
ptText.vis(150);

String sText;
if(nZone<0){
  sText = T("Kabelschacht geg");
}
else{
  sText = T("Kabelschacht ads");
}
dp.textHeight(U(175));
dp.draw(sText,ptText,vY,-vX,0,0);

if(_bOnDebug){
  Beam arBms[] = el.beam();
  dp.color(32);
  for(int i=0;i<arBms.length();i++) dp.draw( Body(arBms[i].realBody()) );
}

#End
#BeginThumbnail




#End
