#Version 7
#BeginDescription














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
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
* Revised: Anno Sportel 041110 (v1.01)
* Change:  First revision
*
* Revised: Anno Sportel 050111 (v1.02)
* Change:  Make this tsl a child tsl of SW-BlockMS-Plaatsen
*
* Revised: Anno Sportel 050412 (v1.03)
* Change: Change description of one of the materials
*
* Revised: Anno Sportel 060131 (v1.04)
* Change: Add article numbers for extra materials.
*
* Revised: Anno Sportel 060223 (v1.05)
* Change: Add article numbers.
*
*/


Unit(1,"mm"); // script uses mm

String arSArt[0];

PropInt nB0(0,0,T("M10 x 180"));					arSArt.append("910180");
PropInt nB1(1,0,T("M10 x 200"));					arSArt.append("910200");
PropInt nB2(2,0,T("M10 x 220"));					arSArt.append("910220");
PropInt nB3(3,0,T("M10 x 240"));					arSArt.append("910240");
PropInt nB4(4,0,T("M10 x 260"));					arSArt.append("910260");
PropInt nB5(5,0,T("M10 x 280"));					arSArt.append("910280");
PropInt nB6(6,0,T("M10 x 300"));					arSArt.append("910300");
PropInt nB7(7,0,T("M12 x 320"));					arSArt.append("912320");
PropInt nB8(8,0,T("M12 x 340"));					arSArt.append("912340");

PropInt nVP0(9,0,T("Volgplaat 40x40x3"));			arSArt.append("900050");
PropInt nVP1(10,0,T("Volgplaat 40x100x8"));			arSArt.append("900020");
PropInt nVP2(11,0,T("Volgplaat ø35 mm"));			arSArt.append("900010");

//Extra material
PropString sName0(0,"",T("Naam"));	
PropInt nAmount0(12,0,T("Aantal"));				arSArt.append("900000");
PropString sName1(1,"",T("Naam"));
PropInt nAmount1(13,0,T("Aantal"));				arSArt.append("900000");
PropString sName2(2,"",T("Naam"));
PropInt nAmount2(14,0,T("Aantal"));				arSArt.append("900000");
PropString sName3(3,"",T("Naam"));
PropInt nAmount3(15,0,T("Aantal"));				arSArt.append("900000");

//Used to set the dimensioning layout.
PropString sDimLayout(4,_DimStyles,"Dimension layout");

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Selecteer een element")));
  
  showDialogOnce();
  return;
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

//current element
Element el = _Element[0];

CoordSys csEl = el.coordSys();

//Assign to element group Zone -5 Information layer
assignToElementGroup(el, TRUE, -5, 'I');

//Define _Pt0
_Pt0 = el.ptOrg();

int arNAmount[0];
String arSText[0];

_Map = Map();
 
for (int p=0; p<16; p++) {
  PropInt pInt;
  String sName;
  if (p==0){
    pInt = nB0;
    sName = "M10 x 180";
  }
  else if (p==1){
    pInt = nB1;
    sName = "M10 x 200";
  }
  else if (p==2){
    pInt = nB2;
    sName = "M10 x 220";
  }
  else if (p==3){
    pInt = nB3;
    sName = "M10 x 240";
  }
  else if (p==4){
    pInt = nB4;
    sName = "M10 x 260";
  }
  else if (p==5){
    pInt = nB5;
    sName = "M10 x 280";
  }
  else if (p==6){
    pInt = nB6;
    sName = "M10 x 300";
  }
  else if (p==7){
    pInt = nB7;
    sName = "M12 x 320";
  }
  else if (p==8){
    pInt = nB8;
    sName = "M12 x 340";
  }
  else if (p==9){
    pInt = nVP0;
    sName = "Volgplaat 40x40x3";
  }
  else if (p==10){
    pInt = nVP1;
    sName = "Volgplaat 40x100x8";
  }
  else if (p==11){
    pInt = nVP2;
    sName = "Volgplaat ø35 mm";
  }
  else if (p==12){
    if( sName0 == "" || nAmount0 == 0 )continue;
    pInt = nAmount0;
    sName = sName0;
  }
  else if (p==13){
    if( sName1 == "" || nAmount1 == 0 )continue;
    pInt = nAmount1;
    sName = sName1;
  }
  else if (p==14){
    if( sName2 == "" || nAmount2 == 0 )continue;
    pInt = nAmount2;
    sName = sName2;
  }
  else if (p==15){
    if( sName3 == "" || nAmount3 == 0 )continue;
    pInt = nAmount3;
    sName = sName3;
  }
  //reportNotice("\n"+pInt);
   
  //Step to next item
  if(pInt == 0) continue;

  arNAmount.append(pInt);
  arSText.append(sName);

  Map itemMap = Map();
  itemMap.setString("OMSCHRIJVING", sName);
  itemMap.setString("LENGTE", "");
  itemMap.setString("BREEDTE", "");
  itemMap.setString("DIKTE","");
  itemMap.setString("DIAMETER","");
  itemMap.setString("AANTAL", pInt); 
  itemMap.setString("MATERIAAL","");
  itemMap.setString("ARTIKELNUMMER", arSArt[p]);
  ElemItem item(1, sName, _Pt0, el.vecZ(), itemMap);
  item.setShow(_kNo);
  el.addTool(item);
  _Map.setInt(sName, pInt);
}
  
double dTextHeight = U(40);
double dBetweenLns = U(10);
Display dpMs(54);
dpMs.textHeight(dTextHeight);
dpMs.addHideDirection(csEl.vecY());
Point3d ptStartMs = _Pt0 + el.vecY() * 0.5 * arSText.length() * (dTextHeight + dBetweenLns);
for(int q=0;q<arNAmount.length();q++){
  Point3d ptTextMs = ptStartMs - el.vecY() * q * (dTextHeight + dBetweenLns);
  dpMs.draw(arSText[q], ptTextMs, el.vecX(), el.vecY(),1,0);
  dpMs.draw(arNAmount[q], ptTextMs + el.vecX() * U(800), el.vecX(), el.vecY(),1,0);
  dpMs.draw("Stuks", ptTextMs + el.vecX() * U(900), el.vecX(), el.vecY(),1,0);
}  




#End
#BeginThumbnail







#End
