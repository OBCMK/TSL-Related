#Version 7
#BeginDescription
Doel:
 
Variabelen in OPM:

Werking:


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
* Revised: Anno Sportel 040907
* Change:  First revision
*
*/

//script uses millimeters
Unit(1,"mm");

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  return;
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){
  int nHasIndex = TRUE;
  for(int i=0;nHasIndex == TRUE; i++){
    if( !_Map.hasEntity(i+1) ){
      nHasIndex = FALSE;
    }
    Entity ent = _Map.getEntity(i);
    ent.dbErase();
  }
  eraseInstance();
  return;
}

//current element
Element el = _Element[0];
//all beams of the element
Beam arBm[] = el.beam();
//loop over all beams.
for(int i=0;i<arBm.length();i++){
  if( arBm[i].beamCode() == "MP1A" ||
      arBm[i].beamCode() == "MP1B" ||
      arBm[i].beamCode() == "MP2A" ||
      arBm[i].beamCode() == "KS1A" ||
      arBm[i].beamCode() == "NK1A" ){
    arBm[i].assignToElementFloorGroup(el,TRUE,0,'Z');
    _Map.setEntity("Beam"+i,arBm[i]);
  }
  else{
    continue;
  }
}

_Pt0 = el.ptOrg();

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
    dp.draw(Body(arS1[s].realBody()));
  }
  Sheet arS6[] = el.sheet(4);
  dp.color(5);
  for(int s =0;s<arS6.length();s++){
    dp.draw(Body(arS6[s].realBody()));
  }
  Sheet arS4[] = el.sheet(4);
  dp.color(6);
  for(int s =0;s<arS4.length();s++){
   dp.draw(Body(arS4[s].realBody()));
  }
  Sheet arS5[] = el.sheet(5);
  dp.color(3);
  for(int s =0;s<arS5.length();s++){
    dp.draw(Body(arS5[s].realBody()));
  }
}



#End
#BeginThumbnail


#End
