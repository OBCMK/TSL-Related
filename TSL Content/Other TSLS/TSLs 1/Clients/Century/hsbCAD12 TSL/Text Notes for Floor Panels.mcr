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
*  hsbSOFT Ltd.
*  Ireland
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT Ltd, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 041110
* Change:  First revision
*
* Revised: Mick Kelly 190105
 Change:  added 12 options for standard notes and 10 options for text.

*/

Unit(1,"mm"); // script uses mm

PropInt nB0(0,0,T("Standard Text 1"));
PropInt nB1(1,0,T("Standard Text 2"));
PropInt nB2(2,0,T("Standard Text 3"));
PropInt nB3(3,0,T("Standard Text 4"));
PropInt nB4(4,0,T("Standard Text 5"));
PropInt nB5(5,0,T("Standard Text 6"));
PropInt nB6(6,0,T("Standard Text 7"));
PropInt nB7(7,0,T("Standard Text 8"));
PropInt nB8(8,0,T("Standard Text 9"));
PropInt nVP0(9,0,T("Standard Text  10"));
PropInt nVP1(10,0,T("Standard Text 11"));
PropInt nVP2(11,0,T("Standard Text 12"));

//Extra material
PropString sName0(0,"",T("Text Line 1"));
PropInt nAmount0(12,0,T("Show - 1 for on"));
PropString sName1(1,"",T("Text Line 2"));
PropInt nAmount1(13,0,T("Show - 1 for on"));
PropString sName2(2,"",T("Text Line 3"));
PropInt nAmount2(14,0,T("Show - 1 for on"));
PropString sName3(3,"",T("Text Line 4"));
PropInt nAmount3(15,0,T("Show - 1 for on"));
PropString sName4(4,"",T("Text Line 5"));
PropInt nAmount4(16,0,T("Show - 1 for on"));
PropString sName5(5,"",T("Text Line 6"));
PropInt nAmount5(17,0,T("Show - 1 for on"));
PropString sName6(6,"",T("Text Line 7"));
PropInt nAmount6(18,0,T("Show - 1 for on"));
PropString sName7(7,"",T("Text Line 8"));
PropInt nAmount7(19,0,T("Show - 1 for on"));
PropString sName8(8,"",T("Text Line 9"));
PropInt nAmount8(20,0,T("Show - 1 for on"));
PropString sName9(9,"",T("Text Line 10"));
PropInt nAmount9(21,0,T("Show - 1 for on"));




//Used to set the dimensioning layout.
PropString sDimLayout(10,_DimStyles,"Dimension layout");

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  
  showDialogOnce();
  return;
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

//current element
Element el = _Element[0];

CoordSys csEl = el.coordSys();

//Assign to element group Zone 5 Information layer
assignToElementGroup(el, TRUE, 5, 'I');

//Define _Pt0
_Pt0 = el.ptOrg();

int arNAmount[0];
String arSText[0];

_Map = Map();
 
for (int p=0; p<12; p++) {
  PropInt pInt;
  String sName;
  if (p==0){
    pInt = nB0;
    sName = "Standard Text 1";
  }
  else if (p==1){
    pInt = nB1;
    sName = "Standard Text 2";
  }
  else if (p==2){
    pInt = nB2;
    sName = "Standard Text 3";
  }
  else if (p==3){
    pInt = nB3;
    sName = "Standard Text 4";
  }
  else if (p==4){
    pInt = nB4;
    sName = "Standard Text 5";
  }
  else if (p==5){
    pInt = nB5;
    sName = "Standard Text 6";
  }
  else if (p==6){
    pInt = nB6;
    sName = "Standard Text 7";
  }
  else if (p==7){
    pInt = nB7;
    sName = "Standard Text 8";
  }
  else if (p==8){
    pInt = nB8;
    sName = "Standard Text 9";
  }
  else if (p==9){
    pInt = nVP0;
    sName = "Standard Text 10";
  }
  else if (p==10){
    pInt = nVP1;
    sName = "Standard Text 11";
  }
  else if (p==11){
    pInt = nVP2;
    sName = "Standard Text 12";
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
  itemMap.setString("ARTIKELNUMMER","");
  ElemItem item(1, sName, _Pt0, el.vecZ(), itemMap);
  item.setShow(_kYes);
  el.addTool(item);
  _Map.setInt(sName, pInt);
}

if(sName0 != "" && nAmount0 > 0){
  _Map.setInt(sName0, nAmount0);
  arNAmount.append(nAmount0);
  arSText.append(sName0);
}
if(sName1 != "" && nAmount1 > 0){
  _Map.setInt(sName1, nAmount1);
  arNAmount.append(nAmount1);
  arSText.append(sName1);
}
if(sName2 != "" && nAmount2 > 0){
  _Map.setInt(sName2, nAmount2);
  arNAmount.append(nAmount2);
  arSText.append(sName2);
}
if(sName3 != "" && nAmount3 > 0){
  _Map.setInt(sName3, nAmount3);
  arNAmount.append(nAmount3);
  arSText.append(sName3);
}
if(sName4 != "" && nAmount4 > 0){
  _Map.setInt(sName4, nAmount4);
  arNAmount.append(nAmount4);
  arSText.append(sName4);
}
if(sName5 != "" && nAmount5 > 0){
  _Map.setInt(sName5, nAmount5);
  arNAmount.append(nAmount5);
  arSText.append(sName5);
}
if(sName6 != "" && nAmount6 > 0){
  _Map.setInt(sName6, nAmount6);
  arNAmount.append(nAmount6);
  arSText.append(sName6);
} 
if(sName7 != "" && nAmount7 > 0){
  _Map.setInt(sName7, nAmount7);
  arNAmount.append(nAmount7);
  arSText.append(sName7);
} 
if(sName8 != "" && nAmount8 > 0){
  _Map.setInt(sName8, nAmount8);
  arNAmount.append(nAmount8);
  arSText.append(sName8);
} 
if(sName9 != "" && nAmount9 > 0){
  _Map.setInt(sName9, nAmount9);
  arNAmount.append(nAmount9);
  arSText.append(sName9);
} 





double dTextHeight = U(40);
double dBetweenLns = U(10);
Display dpMs(7);
dpMs.textHeight(dTextHeight);
dpMs.addHideDirection(csEl.vecY());
Point3d ptStartMs = _Pt0 + el.vecY() * arSText.length() * (dTextHeight + dBetweenLns);
for(int q=0;q<arNAmount.length();q++){
  Point3d ptTextMs = ptStartMs - el.vecY() * q * (dTextHeight + dBetweenLns);
  dpMs.draw(arSText[q], ptTextMs, el.vecX(), el.vecY(),1,0);
 // dpMs.draw(arNAmount[q], ptTextMs + el.vecX() * U(800), el.vecX(), el.vecY(),1,0);
  //dpMs.draw("Stuks", ptTextMs + el.vecX() * U(900), el.vecX(), el.vecY(),1,0);
}  



#End
#BeginThumbnail






#End
