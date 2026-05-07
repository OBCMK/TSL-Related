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
* Revised: Anno Sportel 050309
* Change:  First revision
*
*/

Unit (1,"mm");
double dEps = U(0.05);

PropDouble dIntegrate(0, U(15), "Integrate");

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  showDialogOnce();
}

if(_Element.length()==0 || _bOnElementDeleted){eraseInstance(); return;}

Element el = _Element[0];
_Pt0 = el.ptOrg();


int arNBmType[] = {
  _kStud,
  _kKingStud,
  _kSFStudLeft,
  _kSFStudRight,
  _kSFJackUnderOpening
};

Beam arBm[] = el.beam();

Beam arBmToStretch[0];
Beam arBmTopPlate[0];
Beam arBmBottomPlate[0];
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arNBmType.find(bm.type()) != -1 ){
    arBmToStretch.append(bm);
  }
  else if( bm.type() == _kSFTopPlate ){
    arBmTopPlate.append(bm);
  }
  else if( bm.type() == _kSFBottomPlate ){
    arBmBottomPlate.append(bm);
  }
}

Point3d ptCenZnZero = el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH();
int arNHsbId[] = { 95, 96 };
arBmToStretch = el.vecX().filterBeamsPerpendicularSort(arBmToStretch);
Beam arBmTmp[0];
for(int i=0; i<arBmToStretch.length(); i++){
  Beam bm = arBmToStretch[i];
  //Filter left and right stud
  if( (i==0) || (i==(arBmToStretch.length()-1)) )continue;
  //Filter specific hsbID's
  if( arNHsbId.find(bm.hsbId().atoi()) != -1 )continue;
  //Filter L-connections
  if( (abs(el.vecZ().dotProduct(bm.ptCen() - ptCenZnZero))) > dEps )continue;

  arBmTmp.append(bm);
}
arBmToStretch = arBmTmp;

//Filter point loads

//Select top plate
Beam bmTopPlate;
double dMin;
int nMinSet = FALSE;
for(int i=0;i<arBmTopPlate.length();i++){
  Beam bm = arBmTopPlate[i];
  double dDist = el.vecY().dotProduct(bm.ptCen() - el.ptOrg());
  if( !nMinSet ){
    nMinSet = TRUE;
    dMin = dDist;
    bmTopPlate = bm;
  }
  else{
    if( (dMin - dDist) > dEps ){
      dMin = dDist;
      bmTopPlate = bm;
    }
  }
}

//Select bottom plate
Beam bmBottomPlate;
double dMax;
int nMaxSet = FALSE;
for(int i=0;i<arBmBottomPlate.length();i++){
  Beam bm = arBmBottomPlate[i];
  double dDist = el.vecY().dotProduct(bm.ptCen() - el.ptOrg());
  if( !nMaxSet ){
    nMaxSet = TRUE;
    dMax = dDist;
    bmBottomPlate = bm;
  }
  else{
    if( (dDist - dMax) > dEps ){
      dMax = dDist;
      bmBottomPlate = bm;
    }
  }
}

//Check if topplate is valid
if( !bmTopPlate.bIsValid() || !bmBottomPlate.bIsValid() )return;

Beam arBmStretched[0];
Beam arBmPointLoad[0];
//Stretch (create new beam and erase original)
for(int i=0;i<arBmToStretch.length();i++){
  Beam bm = arBmToStretch[i];

  //Check if cuurent beam is next to a beam that is already stretched.
  int nPointLoad = FALSE;
  for(int j=0;j<arBmStretched.length();j++){
    double dBmW = 0.5 * bm.dD(el.vecX()) + 0.5 * arBmStretched[j].dD(el.vecX());
    if( (abs(el.vecX().dotProduct(bm.ptCen() - arBmStretched[j].ptCen())) - dBmW) < U(0.5) ){
      nPointLoad = TRUE;
      arBmPointLoad.append(bm);
      break;
    }
  }
  if( nPointLoad )continue;

  //Check if cuurent beam is next to a beam that is part of a pointload.
  for(int j=0;j<arBmPointLoad.length();j++){
    double dBmW = 0.5 * bm.dD(el.vecX()) + 0.5 * arBmPointLoad[j].dD(el.vecX());
    if( (abs(el.vecX().dotProduct(bm.ptCen() - arBmPointLoad[j].ptCen())) - dBmW) < U(0.5) ){
      nPointLoad = TRUE;
      arBmPointLoad.append(bm);
      break;
    }
  }
  if( nPointLoad )continue;

  //New beam
  Beam bmNew;
  //New beams only created during insert.
  if(_bOnInsert){
    if(bm.type() == _kSFJackUnderOpening){
      bmNew.dbCreate(bm.ptCen() - el.vecY() * 0.5 * dIntegrate, bm.vecX(), bm.vecY(), bm.vecZ(), bm.dL() + dIntegrate, bm.dW(), bm.dH(), 0,0,0);
    }
    else{
      bmNew.dbCreate(bm.ptCen(), bm.vecX(), bm.vecY(), bm.vecZ(), bm.dL() + 2 * dIntegrate, bm.dW(), bm.dH(), 0,0,0);
    }
    bmNew.setColor(bm.color());
    bmNew.setType(bm.type());
    bmNew.setHsbId(bm.hsbId());
    bmNew.setLabel(bm.label());
    bmNew.setBeamCode(bm.beamCode());
    bmNew.assignToElementGroup(el);
    arBmStretched.append(bm);
  }
  //If beam was already inserted during insert bm is the already inserted beam.
  if( !bmNew.bIsValid() ) bmNew = bm;
  //Use this beam as a cuttingbody
  BeamCut bmCutIntegrate(bmNew.ptCen(), bmNew.vecX(), bmNew.vecY(), bmNew.vecZ(), bmNew.dL(), bmNew.dW(), bmNew.dH(), 0, 0, 0);
  bmTopPlate.addTool(bmCutIntegrate);
  bmBottomPlate.addTool(bmCutIntegrate);
}

//Remove stretched beams.
for(int i=0;i<arBmStretched.length();i++){
  Beam bm = arBmStretched[i];
  bm.dbErase();
}




#End
#BeginThumbnail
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
7`%%%%`!1110`4444`%%%%`!1110!_]D`
`

#End
