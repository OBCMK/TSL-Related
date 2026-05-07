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
* Revised: Anno Sportel 041110
* Change:  First revision
*
* Revised: Anno Sportel 050111
* Change:  Make this tsl a child tsl of SW-AantalMS-Plaatsen
*
* Revised: Anno Sportel 050412
* Change: Change description of one of the materials
*
* Revised: Anno Sportel 060712
* Change: Check if there is already a tsl with the same name attached to the element. If so: remove the attached one and place this one.
*
*/


Unit(1,"mm"); // script uses mm

String arSArt[0];

PropInt nB0(0,0,T("GETEKEND"));
PropInt nB1(1,0,T("GESPIEGELD"));

//Used to set the dimensioning layout.
PropString sDimLayout(4,_DimStyles,"Dimension layout");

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
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == scriptName() && tsl.handle() != _ThisInst.handle() ){
		tsl.dbErase();
	}
}

CoordSys csEl = el.coordSys();

//Assign to element group Zone -5 Information layer
assignToElementGroup(el, TRUE, -5, 'I');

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
    sName = "GETEKEND";
  }
  else if (p==1){
    pInt = nB1;
    sName = "GESPIEGELD";
  }
  
  //reportNotice("\n"+pInt);
   
  //Step to next item
  if(pInt == 0) continue;

  arNAmount.append(pInt);
  arSText.append(sName);

  Map itemMap = Map();
  itemMap.setString("OMSCHRIJVING", sName);
  itemMap.setString("AANTAL", pInt); 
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
Point3d ptStartMs = _Pt0 + el.vecY() * 3 * arSText.length() * (dTextHeight + dBetweenLns);
for(int q=0;q<arNAmount.length();q++){
  Point3d ptTextMs = ptStartMs - el.vecY() * q * (dTextHeight + dBetweenLns);
  dpMs.draw(arSText[q], ptTextMs, el.vecX(), el.vecY(),1,0);
  dpMs.draw(arNAmount[q], ptTextMs + el.vecX() * U(800), el.vecX(), el.vecY(),1,0);
  dpMs.draw("X", ptTextMs + el.vecX() * U(900), el.vecX(), el.vecY(),1,0);
}  




#End
#BeginThumbnail







#End
