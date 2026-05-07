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
* Revised: Anno Sportel 041216
* Change:  First revision
*
*/

Unit(1,"mm");

double dEps = U(0.05);

PropDouble dSplitL(0, U(1500), T("Split length"));

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));

  showDialog();
  return;
}

//Check if there is an element selected.
if(_Element.length()==0) return;

//Assign selected element to el
Element el = _Element[0];
ElementWallSF elWallSF = (ElementWallSF)el;
double d = elWallSF.spacingBeam();
if(elWallSF.spacingBeam() > dSplitL){
  reportNotice("Split Length is increased because it is less than the spacing value of the distribution.");
  dSplitL.set(elWallSF.spacingBeam());
}

//Place _Pt0 to origin point of the element
_Pt0 = el.ptOrg();

//Define a coordsys of the element
CoordSys csEl = el.coordSys();
//Create a useful set of vectors.
Vector3d vx = csEl.vecX(); vx.vis(_Pt0,1);
Vector3d vy = csEl.vecY(); vy.vis(_Pt0,3);
Vector3d vz = csEl.vecZ(); vz.vis(_Pt0,150);

//Collect all the beams of the element
Beam arBm[] = el.beam();
if(_bOnDebug){
  Display dp(32);
  for(int i=0;i<arBm.length();i++){
    dp.draw(Body(arBm[i].realBody()));
  }
}
//Loop over all beams in this array.
//Find the beams with beamType: TopPlate. --> Split them.
Beam arBmToSplit[0];
Beam arBmStud[0];
for(int i=0; i<arBm.length(); i++){
  Beam bm = arBm[i];
  //Find the topplates
  if( bm.type() == _kSFTopPlate || bm.type() == _kSFBottomPlate ){
    arBmToSplit.append(bm);
  }
  else if( 	bm.type() == _kStud || 
				bm.type() == _kKingStud || 
				bm.type() == _kSFJackOverOpenig || 
				bm.type() == _kSFJackUnderOpening || 
				bm.type() == _kSFSupportingBeam ||
              bm.type() == _kHeader){
    arBmStud.append(bm);
  }
}

//Sort beams to split. Place upper-top plate on the first spot.
for(int i=0;(i+1)<arBmToSplit.length();i++){
  Beam bm = arBmToSplit[i];
  Beam bmNext = arBmToSplit[i+1];
  if( vy.dotProduct(bm.ptCen() - el.ptOrg()) < vy.dotProduct(bmNext.ptCen() - el.ptOrg()) ){
    arBmToSplit.swap(i,i+1);
    i = -1;
  }
}

int nSplitFrom = _kLeft;
for(int i=0; i<arBmToSplit.length(); i++){
  Beam bm = arBmToSplit[i];
 
  int nSplitDirSet = FALSE;
  //Check length, it should be longer them the split length.
  //If beamLength is less then the split Length --> continue to next beam.
  if((bm.dL() - dSplitL) < dEps) continue;

  //Find starting point of the beam.
  Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();  
  Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();  

  Point3d ptSt = ptMin;
  double dNrOfSplits = bm.dL()/dSplitL;
  double dLeftOver = dSplitL * (dNrOfSplits - int(dNrOfSplits));
  if(nSplitFrom == _kRight){
    ptSt = ptMax;
  }

  //Split the beam.
  Beam bmRes = bm;
  for(int j=1; (bmRes.dL() - dSplitL) > dEps; j++){
    Point3d ptSplit = ptSt - bm.vecX() * dSplitL * j * nSplitFrom;
    //check if ptSplit is above a stud.
    double dMin;
    int nMinSet = FALSE;
    for(int k=0;k<arBmStud.length();k++){
      Point3d ptMin = arBmStud[k].ptRef() + arBmStud[k].vecX() * arBmStud[k].dLMin();
      Point3d ptMax = arBmStud[k].ptRef() + arBmStud[k].vecX() * arBmStud[k].dLMax();
      double dMinBm = vy.dotProduct(ptSplit - ptMin);
      double dMaxBm = vy.dotProduct(ptSplit - ptMax);
      if(arBmStud[k].type() == _kHeader){
        double dDistHeader = vy.dotProduct(ptSplit - (arBmStud[k].ptCen() + arBmStud[k].vecZ() * 0.5 * arBmStud[k].dH()));
        if( 	((abs(dDistHeader) - 0.5*bm.dW()) < dEps) && 
				(vx.dotProduct(ptSplit - ptMin) * vx.dotProduct(ptSplit - ptMax) < 0) ){
          dMin = 0;
          break;
        }
        else{
          continue;
        }
      }
      double dDist = (-vx * nSplitFrom).dotProduct(arBmStud[k].ptCen() - ptSplit);
      if(dDist>0 || ( (abs(dMinBm) - 0.5*bm.dW()) > dEps && (abs(dMaxBm) - 0.5*bm.dW()) > dEps) )continue;
        
      if( !nMinSet ){
        nMinSet = TRUE;
        dMin = dDist;
      }
      else{
        if( (dDist - dMin) > dEps ){
          dMin = dDist;
        }
      }
    }
ptSplit.vis(3);
    if( abs(abs(dMin) - dSplitL) < dEps || (abs(dMin) - dSplitL) > dEps ) {
      dMin = 0;
    }
    ptSplit = ptSplit - vx * dMin * nSplitFrom;
    ptSt = ptSt - vx * dMin * nSplitFrom;
ptSplit.vis(1);
//return;
    if(nSplitFrom == _kLeft){
      bmRes = bmRes.dbSplit(ptSplit,ptSplit);
    }
    else{
      bmRes.dbSplit(ptSplit, ptSplit);
    }    
  }
  if( !nSplitDirSet ){
    nSplitDirSet = TRUE;
    if( nSplitFrom == _kLeft ){
      nSplitFrom = _kRight;
    }
    else{
      nSplitFrom = _kLeft;
    }
  }      
}








#End
#BeginThumbnail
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
.**`-FBBB@`HHHH`__]D`
`

#End
