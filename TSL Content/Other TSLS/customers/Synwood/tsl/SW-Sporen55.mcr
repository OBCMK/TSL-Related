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
* Revised: Anno Sportel 041117
* Change:  First revision
*
*/

//script uses millimeters
Unit(1,"mm");

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){
  eraseInstance();
  return;
}

//current element
Element el = _Element[0];

//UCS of current element.
CoordSys csEl = el.coordSys();
//put beams in an array.
Beam arBm[] = el.beam();

_Pt0 = el.ptOrg();

for(int j=0;j<arBm.length();j++){
  //Skip beams without a beamcode.
  if( arBm[j].name("beamcode").token(0) != "" ) continue;
  //Skip beams which are not aligned with element vecY.
  if( !arBm[j].vecX().isParallelTo(el.vecY()) ) continue;
  //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).    
  String sCutP = arBm[j].strCutP() + ">";
//  //filter the angle out of sCutAngle (0.00>30.00>). Get index 0 of the string use ">" as seperation sign.
//  String sAngleP = sCutP.token(0,">");
//  //Convert angle to double
//  double dAngleP = sAngleP.atof();
  //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  String sAnglePSnd = sCutP.token(1,">");
  //Convert angle to double
  double dAnglePSnd = sAnglePSnd.atof();
 
  //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).    
  String sCutN = arBm[j].strCutN() + ">";
//  //filter the angle out of sCutAngle (0.00>30.00>). Get index 0 of the string use ">" as seperation sign.
//  String sAngleN = sCutN.token(0,">");
//  //Convert angle to double
//  double dAngleN = sAngleN.atof();
  //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  String sAngleNSnd = sCutN.token(1,">");
  //Convert angle to double
  double dAngleNSnd = sAngleNSnd.atof();

  PlaneProfile pPr = el.profBrutto(0);
  PLine arPl[] = pPr.allRings();
  if(arPl.length()==0) return;
  PLine plZn0 = arPl[0];

  double dBlockL = U(200);
 
  //Properties of TSL.
  String strScriptName = "SW-Cut";
  Vector3d vecUcsX(1,0,0);
  Vector3d vecUcsY(0,1,0);
  Beam lstBeams[0];
  lstBeams.append(arBm[j]);
  Element lstElements[0];
  Point3d lstPoints[0];
  
  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  if( abs(dAnglePSnd) > 55 ){
    Point3d ptCut = arBm[j].ptRef() + arBm[j].vecX() * (arBm[j].dLMax() - arBm[j].dW() * tan(abs(dAnglePSnd)) - (0.5*arBm[j].dW())/tan(abs(dAnglePSnd)));ptCut.vis();
    Point3d ptReference = ptCut + dAnglePSnd/abs(dAnglePSnd) * el.vecX() * 0.5 * arBm[j].dW(); ptReference.vis(3);
    Vector3d vBlockY = el.vecY().rotateBy(dAnglePSnd, el.vecZ());//vBlockY.vis(ptReference,3);
    Vector3d vBlockX = dAnglePSnd/abs(dAnglePSnd) * el.vecX().rotateBy(dAnglePSnd, el.vecZ());//vBlockX.vis(ptReference,1);

    Point3d ptPl = plZn0.closestPointTo(ptReference);ptPl.vis(2);

    Point3d ptBlock = ptCut + vBlockY * 0.5 * arBm[j].dW()/sin(abs(dAnglePSnd)); ptBlock.vis(4);
    double dPlBlockX = vBlockX.dotProduct(ptPl - ptReference);
    double dPlBlockY = vBlockY.dotProduct(ptPl - ptReference);
    
    Point3d ptTo = ptCut + vBlockX * dBlockL;ptTo.vis(5);
    if( dPlBlockY < 0  && dPlBlockX > 0 && dPlBlockX < dBlockL){
      ptBlock = ptBlock - vBlockX * (arBm[j].dW() *  tan(abs(dAnglePSnd)) + dBlockL);
      ptCut = arBm[j].ptRef() + arBm[j].vecX() * (arBm[j].dLMax() - arBm[j].dW() * tan(abs(dAnglePSnd)));
      ptTo = ptCut + el.vecY() * dBlockL;
    }
    ptBlock.vis(5);

    lstPoints.append(ptCut);
    lstPoints.append(ptTo);
    TslInst swCut;
//    swCut.dbCreate(	strScriptName, vecUcsX,vecUcsY,
//						lstBeams, lstElements, lstPoints,
//  						lstPropInt, lstPropDouble,lstPropString ); // create new instance

//    Beam bmBlock;
//    bmBlock.dbCreate(ptBlock, vBlockX, vBlockY, el.vecZ(), dBlockL, arBm[j].dW(), arBm[j].dH(), 1, -1, 0);
//   bmBlock.assignToElementGroup(el);
//    bmBlock.setColor(32);
//    bmBlock.setBeamCode("BLOCK");
  }
  else if( abs(dAngleNSnd) > 55 ){
Point3d ptTest = arBm[j].ptRef() + arBm[j].vecX() * arBm[j].dLMin();ptTest.vis(1);
    Point3d ptCut = arBm[j].ptRef() + arBm[j].vecX() * (arBm[j].dLMin() + arBm[j].dW() * tan(abs(dAngleNSnd)) + 0.5 * arBm[j].dW() / tan(abs(dAngleNSnd)));ptCut.vis();
    Point3d ptReference = ptCut + dAngleNSnd/abs(dAngleNSnd) * el.vecX() * 0.5 * arBm[j].dW(); ptReference.vis(3);
    Vector3d vBlockY = el.vecY().rotateBy(dAngleNSnd, el.vecZ());vBlockY.vis(ptReference,3);
    Vector3d vBlockX = -dAngleNSnd/abs(dAngleNSnd) * el.vecX().rotateBy(dAngleNSnd, el.vecZ());vBlockX.vis(ptReference,1);

    Point3d ptPl = plZn0.closestPointTo(ptReference);ptPl.vis(2);

    Point3d ptBlock = ptCut - vBlockY * 0.5 * arBm[j].dW()/sin(abs(dAngleNSnd)); ptBlock.vis(4);
    double dPlBlockX = vBlockX.dotProduct(ptPl - ptReference);
    double dPlBlockY = vBlockY.dotProduct(ptPl - ptReference);
    
    Point3d ptTo = ptCut + vBlockX * dBlockL;ptTo.vis(5);
    if( dPlBlockY < 0  && dPlBlockX > 0 && dPlBlockX < dBlockL){
      ptBlock = ptBlock - vBlockX * (arBm[j].dW() *  tan(abs(dAngleNSnd)) + dBlockL);
      ptCut = arBm[j].ptRef() + arBm[j].vecX() * (arBm[j].dLMin() + arBm[j].dW() * tan(abs(dAngleNSnd)));
      ptTo = ptCut - el.vecY() * dBlockL;
    }
    ptBlock.vis(5);

    lstPoints.append(ptCut);
    lstPoints.append(ptTo);
    TslInst swCut;
    swCut.dbCreate(	strScriptName, vecUcsX,vecUcsY,
						lstBeams, lstElements, lstPoints,
  						lstPropInt, lstPropDouble,lstPropString ); // create new instance

    Beam bmBlock;
    bmBlock.dbCreate(ptBlock, vBlockX, vBlockY, el.vecZ(), dBlockL, arBm[j].dW(), arBm[j].dH(), 1, 1, 0);
    bmBlock.assignToElementGroup(el);
    bmBlock.setColor(32);
    bmBlock.setBeamCode("BLOCK");
Body bdBlock = bmBlock.realBody();
bdBlock.vis(1);
  }
  else{
    //Leave it unchanged.
  }
}



eraseInstance();

//debug
if(_bOnDebug){
  Display dp(-1);
  for(int b=0;b<arBm.length();b++){
    dp.color(32);
    dp.draw(Body(arBm[b].realBody()));
  }
  Sheet arS1[] = el.sheet(1);
  dp.color(2);
  for(int s =0;s<arS1.length();s++){
//    dp.draw(Body(arS1[s].realBody()));
  }
  Sheet arS6[] = el.sheet(4);
  dp.color(5);
  for(int s =0;s<arS6.length();s++){
//    dp.draw(Body(arS6[s].realBody()));
  }
  Sheet arS4[] = el.sheet(4);
  dp.color(6);
  for(int s =0;s<arS4.length();s++){
//    dp.draw(Body(arS4[s].realBody()));
  }
  Sheet arS5[] = el.sheet(5);
  dp.color(3);
  for(int s =0;s<arS5.length();s++){
//    dp.draw(Body(arS5[s].realBody()));
  }
}



#End
#BeginThumbnail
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
?`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V0``
`



#End
