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
* Revised: Anno Sportel 050120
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
  String strScriptName = "UL-Cut";
  Vector3d vecUcsX(1,0,0);
  Vector3d vecUcsY(0,1,0);
  Beam lstBeams[0];
  lstBeams.append(arBm[j]);
  Element lstElements[0];
  Point3d lstPoints[0];
  
  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  if( abs(dAnglePSnd) > 0 ){
    Point3d ptCut = arBm[j].ptRef() + arBm[j].vecX() * (arBm[j].dLMax() - arBm[j].dW() * tan(abs(dAnglePSnd)));ptCut.vis();
        
    Point3d ptReference = ptCut + dAnglePSnd/abs(dAnglePSnd) * el.vecX() * 0.5 * arBm[j].dW(); ptReference.vis(3);
    Vector3d vBlockY = el.vecY().rotateBy(dAnglePSnd, el.vecZ());//vBlockY.vis(ptReference,3);
    Vector3d vBlockX = dAnglePSnd/abs(dAnglePSnd) * el.vecX().rotateBy(dAnglePSnd, el.vecZ());//vBlockX.vis(ptReference,1);

    Point3d ptPl = plZn0.closestPointTo(ptReference);ptPl.vis(2);

    Point3d ptBlock = ptCut - dAnglePSnd/abs(dAnglePSnd) * el.vecX() * 0.5 * arBm[j].dW();ptBlock.vis(4);
    double dPlBlockX = vBlockX.dotProduct(ptPl - ptReference);
    double dPlBlockY = vBlockY.dotProduct(ptPl - ptReference);
    if( dPlBlockY < 0  && dPlBlockX > 0 && dPlBlockX < dBlockL){
      continue;
    }
    ptBlock.vis(5);
    Beam bmBlock;
    bmBlock.dbCreate(ptBlock, -vBlockX, vBlockY, el.vecZ(), dBlockL, arBm[j].dW(), arBm[j].dH(), -1, -1, 0);
    bmBlock.assignToElementGroup(el);
    bmBlock.setColor(32);
    bmBlock.setBeamCode("BLOCK");

    lstPoints.append(ptCut);
    lstBeams.append(bmBlock);
    TslInst ulCutBlock;
    ulCutBlock.dbCreate(	strScriptName, vecUcsX,vecUcsY,
								lstBeams, lstElements, lstPoints,
  								lstPropInt, lstPropDouble,lstPropString ); // create new instance
  }
  else if( abs(dAngleNSnd) > 0 ){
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

#End
