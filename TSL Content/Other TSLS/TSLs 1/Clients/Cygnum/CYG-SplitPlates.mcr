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

if (_bOnInsert || _bOnRecalc || _bOnElementConstructed) {  showDialog();
  _Element.append(getElement(T("Select an element")));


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
#!__9
`

#End
