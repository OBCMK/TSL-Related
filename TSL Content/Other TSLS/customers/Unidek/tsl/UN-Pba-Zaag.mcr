#Version 7
#BeginDescription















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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 040901
* Change:  First revision
*
* Revised: Anno Sportel 050207
* Change:  Filter zone 4 and 5.
*
* Revised: Anno Sportel 050511
* Change: Add new way of sawing.
*
* Revised: Anno Sportel 050519
* Change: place saw 0.1 mm inside element
*
*/

Unit(1,"mm");
double dEps = U(0.1);

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  return;
}

if(_Element.length()==0){eraseInstance(); return;}

if(_bOnElementDeleted )eraseInstance();

//set marble diamter
setMarbleDiameter(U(1));

//Current element
Element el = _Element[0];
//Coordsys of current element
CoordSys csEl = el.coordSys();
  
//Array of tsl's attached to the elements
TslInst arTsl[] = el.tslInst();
//Step to next element if no tsl's attached
if(arTsl.length()==0) return;

//Name of scriptwe arelooking for
String sTslName = "CNC_PBA ZAAG";

//Array to store the points of PBA ZAAG. 3 points per PBA ZAAG
Point3d arPtPbaZaagFrom[0];
Point3d arPtPbaZaagTo[0];
Point3d arPtPbaZaagDir[0];

//Loop over all tsl's
for(int j=0;j<arTsl.length();j++){
  //Step to next tsl if name isn't the name we are looking for.
  if(arTsl[j].scriptName() != sTslName) continue;
  //tsl = CNC_PBA ZAAG

  //Add points to array
  arPtPbaZaagFrom.append(arTsl[j].ptOrg());
  arPtPbaZaagTo.append(arTsl[j].gripPoint(0));
  arPtPbaZaagDir.append(arTsl[j].gripPoint(1));
}

//Find vertexpoints of sheet in zone 1
//Retrieve all sheets from the element
Sheet arSh[] = el.sheet();
PLine arPlPProf[0];
int arBRingIsOpening[0];
//Loop over all sheets
for(int i=0; i<arSh.length(); i++){
  //Step to next sheet if sheet is not from zone 1
  if( arSh[i].myZoneIndex() != 1 ) continue;
  //Sheet is from zone 1
  Body bdSh = arSh[i].realBody();
  // Create a planeProfile of body (representing sheet) 
  PlaneProfile pProf = bdSh.extractContactFaceInPlane(Plane(el.ptOrg(),csEl.vecZ()),U(1000));

  arPlPProf.append(pProf.allRings());
  arBRingIsOpening.append(pProf.ringIsOpening());

  //Sheet in zone 1 found break out of for-loop
  break;
} 

//Three points describing the PBA ZAAG
//Starting point
Point3d ptFrom;
//Updated startingpoint
Point3d ptStartBC;
//End point
Point3d ptTo;
//Updated endpoint
Point3d ptEndBC;
//Point for direction.
Point3d ptDir;
//Updated point for direction
Point3d ptDirBC;

//Points for beamcuts.
Point3d arPtBC[0];

int bSolidSubtract = TRUE;
Body bdSoSuOriginal(el.ptOrg(),el.vecX(), el.vecY(), el.vecZ(), U(20000), U(20000), U(1000),0,0,0);
Body bdSoSu = bdSoSuOriginal; bdSoSu.vis(1);

//Zones that will not be sawn
int arNInvalidZones[] = {-2, -3, 4, 5};

//Loop over all PBA ZAAG points (three per PBA ZAAG)
for(int i=0;i<arPtPbaZaagFrom.length();i++){
  ptFrom = arPtPbaZaagFrom[i]; ptFrom.vis(i);
  ptTo = arPtPbaZaagTo[i]; ptTo.vis(i);
  ptDir = arPtPbaZaagDir[i];  

  //Direction of beamcut
  Vector3d vBC(ptTo - ptFrom);
  vBC.normalize();

  int nMinFromSet = FALSE;
  double dMinFrom;
  int nIndexPlFrom = -1;
  int nIndexFrom = -1;
  int nMinToSet = FALSE;
  double dMinTo;
  int nIndexPlTo = -1;
  int nIndexTo = -1;

  for(int j=0;j<arPlPProf.length();j++){
    if(arBRingIsOpening[j]){
      //check if pline isn't a drill
      String arTslName[] = {
        "UN-Boring-AL",
        "UN-Boring-MP",
        "UN-Boring-KS",
        "UN-Boring-NK"
      };
      PlaneProfile ppPline = arPlPProf[j];
      TslInst arTsl[] = el.tslInst();
      int bPlineIsDrill = FALSE;
      for(int k=0;k<arTsl.length();k++){
        if( arTslName.find(arTsl[k].scriptName()) != -1 ){
	    if( ppPline.pointInProfile(arTsl[k].ptOrg()) == _kPointInProfile ){
            bPlineIsDrill = TRUE;
            break;
          }
        }
      }
      if( bPlineIsDrill )continue;
    }

    Point3d arPtVertexPlSh[] = arPlPProf[j].vertexPoints(TRUE);
    for(int k=0;k<arPtVertexPlSh.length();k++){
      double dDistFrom = abs(Vector3d(arPtVertexPlSh[k] - ptFrom).length());
      double dDistTo = abs(Vector3d(arPtVertexPlSh[k] - ptTo).length());

      if( !nMinFromSet ){
        nMinFromSet = TRUE;
        dMinFrom = dDistFrom;
        nIndexPlFrom = j;
        nIndexFrom = k;
      }
      else{
        if( (dDistFrom - dMinFrom) < -0.5 ){
          dMinFrom = dDistFrom;
          nIndexPlFrom = j;
          nIndexFrom = k;
        }
      }
     
      if( !nMinToSet ){
        nMinToSet = TRUE;
        dMinTo = dDistTo;
        nIndexPlTo = j;
        nIndexTo = k;
      }
      else{
        if( (dDistTo - dMinTo) < -0.5 ){
          dMinTo = dDistTo;
          nIndexPlTo = j;
          nIndexTo = k;
        } 
      }
    }
  }
  if( nIndexPlFrom == -1 || nIndexFrom == -1 || nIndexPlTo == -1 || nIndexTo == -1 ){
    reportWarning("\n"+"No closest point found for 'UN-Pba-Zaag '"+i+"\nIn element: "+el.number());
    return;
  }
  Point3d arPtVertexSh[] = arPlPProf[nIndexPlFrom].vertexPoints(TRUE);
     
  Point3d ptClFrom = arPtVertexSh[nIndexFrom];
  Point3d ptPrevFrom;
  Point3d ptNextFrom;
  if( nIndexFrom == 0 ){
    ptPrevFrom = arPtVertexSh[arPtVertexSh.length() - 1];
  }
  else{
    ptPrevFrom = arPtVertexSh[nIndexFrom - 1];
  }
  if( nIndexFrom == (arPtVertexSh.length() - 1) ){
    ptNextFrom = arPtVertexSh[0];
  }
  else{
    ptNextFrom = arPtVertexSh[nIndexFrom + 1];
  }

  Point3d ptClTo = arPtVertexSh[nIndexTo];
  Point3d ptPrevTo;
  Point3d ptNextTo;
  if( nIndexTo == 0 ){
    ptPrevTo = arPtVertexSh[arPtVertexSh.length() - 1];
  }
  else{
    ptPrevTo = arPtVertexSh[nIndexTo - 1];
  }
  if( nIndexTo == (arPtVertexSh.length() - 1) ){
    ptNextTo = arPtVertexSh[0];
  }
  else{
    ptNextTo = arPtVertexSh[nIndexTo + 1];
  }

  Vector3d vLnFromPrev = ptClFrom - ptPrevFrom; vLnFromPrev.normalize();
  Vector3d vPerpFromPrev = csEl.vecZ().crossProduct(vLnFromPrev); vPerpFromPrev.normalize();
  Vector3d vLnFromNext = ptNextFrom - ptClFrom; vLnFromNext.normalize();
  Vector3d vPerpFromNext = csEl.vecZ().crossProduct(vLnFromNext); vPerpFromNext.normalize();

  Vector3d vLnToPrev = ptClTo - ptPrevTo; vLnToPrev.normalize();
  Vector3d vPerpToPrev = csEl.vecZ().crossProduct(vLnToPrev); vPerpToPrev.normalize();
  Vector3d vLnToNext = ptNextTo - ptClTo; vLnToNext.normalize();
  Vector3d vPerpToNext = csEl.vecZ().crossProduct(vLnToNext); vPerpToNext.normalize();

  int bInnerAngleInvolved = FALSE;

  //Update ptFrom
  if( csEl.vecZ().dotProduct(vPerpFromPrev.crossProduct(vPerpFromNext)) < 0 ){
    //Inner angle
    ptStartBC = ptFrom;
    ptDirBC = ptDir;
    bInnerAngleInvolved = TRUE;
  }
  else{
    //Outer angle
    ptStartBC = ptFrom - vBC * U(500);
    ptDirBC = ptDir - vBC * U(500);
  }

  //Update ptTo
  if( csEl.vecZ().dotProduct(vPerpToPrev.crossProduct(vPerpToNext)) < 0 ){
    //Inner angle
    ptEndBC = ptTo;
    bInnerAngleInvolved = TRUE;
  }
  else{
    //Outer angle
    ptEndBC = ptTo + vBC * U(500);
  }

  //Check if innerangle is not involved with first index
  //If so: rearrange points in arrays. 
  if(i==0 && bInnerAngleInvolved){
    Point3d arPtTempFrom[0];
    Point3d arPtTempTo[0];
    Point3d arPtTempDir[0];
    for(int j=1;j<arPtPbaZaagFrom.length();j++){
      arPtTempFrom.append(arPtPbaZaagFrom[j]);
      arPtTempTo.append(arPtPbaZaagTo[j]);
      arPtTempDir.append(arPtPbaZaagDir[j]);
    }
    arPtTempFrom.append(arPtPbaZaagFrom[0]);
    arPtTempTo.append(arPtPbaZaagTo[0]);
    arPtTempDir.append(arPtPbaZaagDir[0]);

    arPtPbaZaagFrom = arPtTempFrom;
    arPtPbaZaagTo = arPtTempTo;
    arPtPbaZaagDir = arPtTempDir; 

    i = -1;
    continue;
  }

  //If inner angle is involved: Change body to subtract from sheeting.
  if( bInnerAngleInvolved ){
    bSolidSubtract = FALSE;
    Vector3d vxSoSu = ptEndBC - ptStartBC;
    vxSoSu.normalize();
    Vector3d vySoSu = ptDirBC - ptStartBC;
    vySoSu.normalize();
    Vector3d vzSoSu = -vxSoSu.crossProduct(vySoSu);
    vzSoSu.normalize();

    vxSoSu.vis(ptStartBC,1);
    vySoSu.vis(ptStartBC,3);
    vzSoSu.vis(ptStartBC,150);
    ptStartBC = ptStartBC - vzSoSu * dEps;

    Body bd(ptStartBC, vxSoSu, vySoSu, vzSoSu, U(100000), U(100000), U(100000), 0,0,1);//bd.vis(4);
    bdSoSu.subPart(bd);
  }
  else{
    arPtBC.append(ptStartBC);
    arPtBC.append(ptEndBC);
    arPtBC.append(ptDirBC);
  }
 
  //If no inner angle is involved and the previous one was: Subtract body from sheeting.
  if( (!bInnerAngleInvolved && !bSolidSubtract) || ( i==(arPtPbaZaagFrom.length()-1) && !bSolidSubtract) ){
    SolidSubtract soSu(bdSoSu);
    Sheet arSh[] = el.sheet();
    for(int j=0; j<arSh.length(); j++){
      if( arNInvalidZones.find(arSh[j].myZoneIndex()) != -1 )continue;
      if( bdSoSu.hasIntersection(Body(arSh[j].envelopeBody())) ){
        arSh[j].addTool(soSu);
      }
    }
    bdSoSu = bdSoSuOriginal;
    bSolidSubtract = TRUE;
  } 
}

for (int i=0;i<(arPtBC.length()-2);i=i+3) {
  Vector3d vX = arPtBC[i+1] - arPtBC[i];
  vX.normalize();vX.vis(arPtBC[i], 1);
  Vector3d vY = arPtBC[i+2] - arPtBC[i];
  vY.normalize();vY.vis(arPtBC[i], 3);
  Vector3d vZ = vX.crossProduct(vY);
  vZ.normalize();vZ.vis(arPtBC[i], 150);
  Point3d ptBC = arPtBC[i] - vZ * dEps;

  BeamCut bCut(ptBC, vX, vY, vZ, abs(vX.dotProduct(arPtBC[i+1] - arPtBC[i])), U(1000), U(500), 1, 0, 1);
  Body bdBCut = bCut.cuttingBody();bdBCut.vis(3);
  //int nSh = bCut.addMeToGenBeamsIntersect(el.sheet());
  Sheet arSh[] = el.sheet();
  for(int j=0; j<arSh.length(); j++){
    if( arNInvalidZones.find(arSh[j].myZoneIndex()) != -1 )continue;
    if( bdBCut.hasIntersection(Body(arSh[j].envelopeBody())) ){
      arSh[j].addTool(bCut);
    }
  }
}

_Pt0 = el.ptOrg();

//Display displ(-1);
//displ.textHeight(100);
//displ.draw(scriptName(),_Element[0].ptOrg(),_XW,_YW,0,0);

// Debug only
if(_bOnDebug){
  Display dp(-1);
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int j=0;j<arBm.length();j++){
    Body bd = arBm[j].realBody();
    dp.color(32);
    dp.draw(bd);
  }
  for(int j=0;j<arShs1.length();j++){
    Body bdSh1 = arShs1[j].realBody();
    dp.color(2);
    dp.draw(bdSh1);
  }
  for(int j=0;j<arShs6.length();j++){
    Body bdSh6 = arShs6[j].realBody();
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
}  











#End
#BeginThumbnail










#End
