#Version 7
#BeginDescription
This tsl inserts UN-Frees-01, UN-Frees-02, ....UN-Frees-05. After that this tsl is erased.
This tsl is called bij the DSP-details.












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
* Change:  Solve problem of insertion of Mill-SC at KS
*
* Revised: Anno Sportel 050407
* Change: Add mill at places where no beam with beamcode is specified
*
* Revised: Anno Sportel 050503
* Change: Add dimensioning for mill AS.
*
* Revised: Anno Sportel 050511
* Change: Add AL1A, AL2A, AL3A, AL1B, AL2B, ... AL3C.
*/

Unit(1,"mm");

PropDouble dAngle1(0,U(270),"Angle1");
PropDouble dAngle2(1,U(180),"Angle2");

PropDouble dWidthX(2,U(0),"WidthX");
PropDouble dWidthY(3,U(60), "WidthY");

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a point."));
  _PtG.append(getPoint(T("Select a second  point.")));
  return;
}

if(_Element.length()==0){eraseInstance(); return;}

if(_bOnElementDeleted){eraseInstance();return;}

Element el = _Element[0];
CoordSys csEl = el.coordSys();
_PtG.setLength(2);

int nSide = -1;
if( csEl.vecX().dotProduct(_PtG[0] - _Pt0) > 0 ) nSide = 1;

_PtG[1] = _Pt0 - nSide * csEl.vecY() * dWidthX + csEl.vecZ() * dWidthY; 

Vector3d vZ = nSide * csEl.vecY().rotateBy(dAngle1, -nSide * csEl.vecX());vZ.vis(_Pt0,1);
Vector3d vDir = _PtG[1] - _Pt0;
vDir.normalize();
_Pt0.vis();
_PtG[1].vis();
String strScriptName; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);

Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];

int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

int nMillPlaced = FALSE;

Beam arBm[] = el.beam();
for(int i=0; i<arBm.length(); i++){
  String sBmCode = arBm[i].name("beamcode").token(0);
  if( sBmCode == "SC1A" ){
    strScriptName = "UN-Frees-SC";
  }
  else if( sBmCode == "NK1A" ){
    strScriptName = "UN-Frees-NK";
  }
  else if( sBmCode == "MP1A" || sBmCode == "MP1B" || sBmCode == "MP2A" ){
    strScriptName = "UN-Frees-MP";
  }
  else if( sBmCode == "KS1A" ){
    strScriptName = "UN-Frees-KS";
  }
  else if( sBmCode == "AL1A" ){
    strScriptName = "UN-Frees-AL1A";
  }
  else if( sBmCode == "AL1B" || sBmCode == "MP3A" ){
    strScriptName = "UN-Frees-AL1B";
  }
  else if( sBmCode == "AL1C" || sBmCode == "KL1A" || sBmCode == "KS1B"){
    strScriptName = "UN-Frees-AL1C";
  }
  else if( sBmCode == "AL2A" ){
    strScriptName = "UN-Frees-AL2A";
  }
  else if( sBmCode == "AL2B" || sBmCode == "MP3A" ){
    strScriptName = "UN-Frees-AL2B";
  }
  else if( sBmCode == "AL2C" || sBmCode == "KL1A" || sBmCode == "KS1B" ){
    strScriptName = "UN-Frees-AL2C";
  }
  else if( sBmCode == "AL3A" ){
    strScriptName = "UN-Frees-AL3A";
  }
  else if( sBmCode == "AL3B" || sBmCode == "MP3A" ){
    strScriptName = "UN-Frees-AL3B";
  }
  else if( sBmCode == "AL3C" || sBmCode == "KL1A" || sBmCode == "KS1B" ){
    strScriptName = "UN-Frees-AL3C";
  }
  else if( sBmCode == "AS1A" ){
    strScriptName = "UN-Frees-AS";
  }
  else{
    continue;
  }
  
  if( vDir.dotProduct(_Pt0 - arBm[i].ptCen()) * vDir.dotProduct(_PtG[1] - arBm[i].ptCen()) < 0 ){//||
//      arBm[i].vecY().dotProduct(_Pt0 - arBm[i].ptCen()) * arBm[i].vecY().dotProduct(_PtG[1] - arBm[i].ptCen()) < 0){
    
    lstElements.append(el);    

    lstPoints.append(_Pt0);
    lstPoints.append(_PtG[0]);
    lstPoints.append(_PtG[1]);

_Pt0.vis(2);
_PtG[0].vis(4);
_PtG[1].vis(5);

    lstPropDouble.append(dAngle1);
    lstPropDouble.append(dAngle2);

    String arSNoMill[] = {
      "MP1B",
      "MP3A",
      "KL1A",
      "KS1B"
    };
    if( arSNoMill.find(arBm[i].beamCode()) == -1 ){
      //Remove existing UN-Frees-XX TSL's on the current element if they are on the same spot.
      TslInst existingUnFreesXX[] = el.tslInst();
      for(int j=0; j<existingUnFreesXX.length(); j++){
        if(	existingUnFreesXX[j].scriptName() == strScriptName && 
  	     		abs(Vector3d(_Pt0 - existingUnFreesXX[j].ptOrg()).length()) < U(0.5) ){
          existingUnFreesXX[j].dbErase();
        }
      }

      TslInst unFreesXX;
      unFreesXX.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
                         lstPropInt, lstPropDouble, lstPropString ); // create new instance
    }

    //Place cut on left and right side of the beam.
    lstBeams.setLength(0);
    lstElements.setLength(0);
    lstPoints.setLength(0);
    lstPropDouble.setLength(0);
    
    strScriptName = "UN-Cut";

    
    lstBeams.append(arBm[i]);

    Point3d ptCut01 = _Pt0;
    Point3d ptCut02 = _PtG[0] + el.vecY() * el.vecY().dotProduct(_Pt0 - _PtG[0]) + el.vecZ() * el.vecZ().dotProduct(_Pt0 - _PtG[0]);

    Point3d lstPts[0];
    lstPts.append(ptCut01);
    lstPts.append(ptCut02);
    
    //Remove existing UN-Cut TSL's on the current element if they are on the same spot.
//    TslInst existingUnCut[] = el.tslInst();
//    for(int j=0; j<existingUnCut.length(); j++){
//      if(	existingUnCut[j].scriptName() == strScriptName && 
//			abs(Vector3d(_Pt0 - existingUnCut[j].ptOrg()).length()) < U(0.5) ){
//        existingUnCut[j].dbErase();
//      }
//    }

    TslInst unCutLeft;
    unCutLeft.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPts, 
                 lstPropInt, lstPropDouble, lstPropString ); // create new instance

    ptCut01 = _PtG[0];
    ptCut02 = _Pt0 + el.vecY() * el.vecY().dotProduct(_PtG[0] - _Pt0) + el.vecZ() * el.vecZ().dotProduct(_PtG[0] - _Pt0);

    lstPts.setLength(0);
    lstPts.append(ptCut01);
    lstPts.append(ptCut02);

//    for(int j=0; j<existingUnCut.length(); j++){
//      if(	existingUnCut[j].scriptName() == strScriptName && 
//			abs(Vector3d(_PtG[0] - existingUnCut[j].ptOrg()).length()) < U(0.5) ){
//        existingUnCut[j].dbErase();
//      }
//    }

    TslInst unCutRight;
    unCutRight.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPts, 
                 lstPropInt, lstPropDouble, lstPropString ); // create new instance
    nMillPlaced = TRUE;
  }
}

/*
if( !nMillPlaced ){
  strScriptName = "UN-Frees";

  lstElements.append(el);    

  lstPoints.append(_Pt0);
  lstPoints.append(_PtG[0]);
  lstPoints.append(_PtG[1]);

_Pt0.vis(2);
_PtG[0].vis(4);
_PtG[1].vis(5);

  lstPropDouble.append(dAngle1);
  lstPropDouble.append(dAngle2);

  //Remove existing UN-Frees-XX TSL's on the current element if they are on the same spot.
  TslInst existingUnFreesXX[] = el.tslInst();
  for(int j=0; j<existingUnFreesXX.length(); j++){
    if(	existingUnFreesXX[j].scriptName() == strScriptName && 
    		abs(Vector3d(_Pt0 - existingUnFreesXX[j].ptOrg()).length()) < U(0.5) ){
      existingUnFreesXX[j].dbErase();
    }
  }

  TslInst unFreesXX;
  unFreesXX.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
                         lstPropInt, lstPropDouble, lstPropString ); // create new instance
}
*/

//Display dp(-1);
//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0);
//job done.
eraseInstance();











#End
#BeginThumbnail












#End
