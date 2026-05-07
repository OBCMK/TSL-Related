#Version 7
#BeginDescription
Doel:
Deze TSL plaatst een boring in een element op een aangegeven plek.
De diameter van de boring kan in de OPM aangepast worden.
Als de boring zich binnen 30 mm van een panlat/tengel bevindt, krijgt de panlat/tengel een lichtere kleur en het label ‘LOS/VAST’.
 
Variabelen in OPM:
-. Diameter van boring (standaard: Ø 8 mm)

Werking:
Deze TSL wordt automatisch ingevoegd door UN-Boringen-Plaatsen, maar kan echter handmatig ingevoerd worden.
Bij handmatig invoegen dienen de volgende handelingen uitgevoerd te worden:
Selecteer een element, selecteer een punt. De TSL wordt uitgevoerd op het geselecteerde element op de aangegeven plek.
Vervolgens kan er in het dialoogvenster, dat automatisch verschijnt, een wijziging aangebracht worden in een van de variabelen.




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
* Revised: Anno Sportel 040714
* Change:  First revision
*
* Revised: Anno Sportel 050207
* Change:  Apply drill to zone -5 too
*
*/

Unit(1,"mm");

//Property for radius of drill hole
PropDouble dRadius(0,U(8),T("Diameter"));

//Insert Element and point needed.
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a point"));
  return;
}

//Check number of elements. If 0 eraseInstance
if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

//set marble diamter
setMarbleDiameter(U(1));

//Element
Element el = _Element[0];
//UCS of element
CoordSys csEl = el.coordSys();

//Calculate insert point
Point3d ptInsert = _Pt0 + csEl.vecZ() * ( csEl.vecZ().dotProduct(el.ptOrg() - _Pt0) + el.zone(1).dH() );
ptInsert.vis(1);
//assign this tsl to the element. 
assignToElementGroup(el);

//depth of drillholes
double dElH = el.zone(0).dH() + el.zone(1).dH() + el.zone(-1).dH();

//Place drill-hole
//Sheets of element
Sheet arSh[] = el.sheet();
//Beams of element
Beam arBmAll[] = el.beam();
//array used to filter beams with specific beamcodes
Beam arBm[0];
//filter beams with specific beamcodes.
for(int i=0; i<arBmAll.length(); i++){
  if(arBmAll[i].beamCode() == "MP1A" || arBmAll[i].beamCode() == "MP1B" || arBmAll[i].beamCode() == "MP2A") continue;
  arBm.append(arBmAll[i]);
}
//create drill
Drill drill(ptInsert, -csEl.vecZ(), dElH, dRadius);
//add drill to genbeams (zone -1, 0 and 1) which have intersection with drillholes.
int nBeams = drill.addMeToGenBeamsIntersect(arBm);
//Loop over all sheets. add drills and put label on sheets in zone 5 if interfering with drill 
for(int i=0;i<arSh.length();i++){
  //Add drill to sheets in zone 1 and -1
  if(arSh[i].myZoneIndex() == 1 || arSh[i].myZoneIndex() == -1 || arSh[i].myZoneIndex() == -5){
    arSh[i].addTool(drill);
  } 
  //Put label and recolor sheet in zone 5
  else if(arSh[i].myZoneIndex() == 5 && arSh[i].label() != "LOS/VAST"){
    if( abs(csEl.vecY().dotProduct(arSh[i].ptCen() - _Pt0)) < U(30) ){
      arSh[i].setColor(61);
      arSh[i].setLabel("LOS/VAST");
    } 
  }
}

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
