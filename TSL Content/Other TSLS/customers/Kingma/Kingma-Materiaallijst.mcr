#Version 7
#BeginDescription
Doel:
--------
Het plaatsen van een materiaallijst.

Werking
--------------
Deze tsl plaatst een materiaallijst op een aangegeven plek. In deze lijst wordt materiaal, nummer, aantal, breedte, hoogte, lengte, hoekL en hoekR weergegeven van de balken en platen in het element dat in de viewport staat.
In het properties scherm kunnen platen, panlatten en balken uitgezet worden.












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
* Revised: Kris Riemslagh 030829
* Change:  First revision
*
* Revised: Kris Riemslagh 030923
* Change:  Modified to use beams and all sheetings + sort on posnum + added color prop + added material
*
* Revised: Arnoud Pol 040324
* Change:  Add filter function for beams,sheet. Size is now controlled by one setting. Add angles.
*
* Revised: Arnoud Pol 040409
* Change:  Add Beamnames based on HsbID.
*
* Revised: Anno Sportel 040409
* Change:  Add dimstyle property.
*
* Revised: Anno Sportel 040915
* Change:  Redesign BOM. Correct '1 mmm-error'. Make string translatable.
*
* Revised: Anno Sportel 040916
* Change:  Make header always visible.
*
* Revised: Anno Sportel 050302
* Change:  Update textheight calculation
*
* Revised: Anno Sportel 050429
* Change: Check if element is a wall
*
* Revised: Anno Sportel 050526
* Change: Switch length/width when material is horizontal
*
* Revised: Anno Sportel 051006
* Change: Align pos. and neg. cuttingBodywith element vx and element vy
*
*/

Unit(1,"mm"); // script uses mm

String arSMaterial[] = {
	"BEKLEDING HORIZONTAAL",
	"BEKL. H"
};

// modify the next 2 arrays, which hsbId should be translated into which code
String arHsbId[]={"18","10003","10002","140","4","32","80","105","78","84","95","99","85","96","79","94","83","77","70","74","73","68","69","12","66","67","214","86","88","90"};
String arCode[]={"Stijl","Vent","Vent","Vent","Bovenregel","Onderregel","Cripple","Cripple","Header","Header","Jack","Jack","Jack","Jack","Cripple","Cill","Cill","Header","Header","Cripple","Cripple","Jack","Jack","Bridging","Jack","Jack","Jack","Transon","Jack","Jack"};
String arSortId[]={"7","30","30","30","2",   "1","4","5","3","5","5","5","5","5","4","6","6","3","3","4","4","5","5","8","5","5","5","6","5","5"};
String strAlfabet = "ABCDEFGHJKLMNOPQRSTUVWXYZ";
//////////////////////////////////////////////////////////////////////////////////////

//PropDouble propDCH(0,1.7,T("Text heigth"));
//PropDouble propDCW(3,2,"character width");

PropInt nColorIndex(0,3,T("Color"));
//PropInt propTextHeight(8,10,"Text height

PropString sHeader(0,T("Change text in OPM"),T("Table header"));

int arNTrueFalse[] = {TRUE, FALSE};
String arSYesNo[] = {T("Yes"),T("No")};

int arNZone[0];
int arBZone[] = {TRUE, FALSE};
String arSZone[] = {T("Yes"), T("No")};
PropString sZn00(1, arSZone, T("Zone 0"));
PropString sZn01(2, arSZone, T("Zone 1"));
PropString sZn02(3, arSZone, T("Zone 2"));
PropString sZn03(4, arSZone, T("Zone 3"));
PropString sZn04(5, arSZone, T("Zone 4"));
PropString sZn05(6, arSZone, T("Zone 5"));
PropString sZn06(7, arSZone, T("Zone 6"));
PropString sZn07(8, arSZone, T("Zone 7"));
PropString sZn08(9, arSZone, T("Zone 8"));
PropString sZn09(10, arSZone, T("Zone 9"));
PropString sZn10(11, arSZone, T("Zone 10"));
int bZn00 = arBZone[arSZone.find(sZn00,0)];
int bZn01 = arBZone[arSZone.find(sZn01,0)];
int bZn02 = arBZone[arSZone.find(sZn02,0)];
int bZn03 = arBZone[arSZone.find(sZn03,0)];
int bZn04 = arBZone[arSZone.find(sZn04,0)];
int bZn05 = arBZone[arSZone.find(sZn05,0)];
int bZn06 = arBZone[arSZone.find(sZn06,0)];
int bZn07 = arBZone[arSZone.find(sZn07,0)];
int bZn08 = arBZone[arSZone.find(sZn08,0)];
int bZn09 = arBZone[arSZone.find(sZn09,0)];
int bZn10 = arBZone[arSZone.find(sZn10,0)];
if(bZn00)arNZone.append(0);
if(bZn01)arNZone.append(1);
if(bZn02)arNZone.append(2);
if(bZn03)arNZone.append(3);
if(bZn04)arNZone.append(4);
if(bZn05)arNZone.append(5);
if(bZn06)arNZone.append(-1);
if(bZn07)arNZone.append(-2);
if(bZn08)arNZone.append(-3);
if(bZn09)arNZone.append(-4);
if(bZn10)arNZone.append(-5);

PropString sDisplAngle(12,arSYesNo,T("Show angles"));
int nDisplAngle = arNTrueFalse[arSYesNo.find(sDisplAngle,0)];

String arSDisplMaterial[]={T("Material"),T("Translated ID"),T("ID")};
PropString sDisplMaterial(13,arSDisplMaterial,T("Display material as"),0);

PropString sDefaultMaterial(14,"Vuren C",T("Default material"));

//Used to set the dimensioning layout.
PropString sDimLayout(15,_DimStyles,T("Dimension layout"),1);

if (_bOnInsert) {
    _Pt0 = getPoint(T("Select upper left point of rectangle")); // select point
  Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(-1); // use color of entity for frame
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight
double DCH =dp.textHeightForStyle("Textheight",sDimLayout);
double DCW =dp.textHeightForStyle("Textlength",sDimLayout);



if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();

int bElIsWall = FALSE;
ElementWall elW = (ElementWall)el;
if(elW.bIsValid()) bElIsWall = TRUE;

int nZoneIndex = vp.activeZoneIndex();

// build lists of items to display
int nNum = 0; // number of different items; make sure nNum is always the size of the arrays
int arCount[0]; // counter of equal
String arW[0]; // width
String arL[0]; // length or height
int arPos[0]; // posnum
String arH[0]; // height
String arM[0]; // material
String arCN[0];// Cut1
String arCP[0];// Cut2

// collect the items
// beams
Beam arBm[0]; 
arBm  = el.beam();
for (int i=0; i<arBm.length(); i++) {// loop over list items
  int bNew = TRUE;
  Beam bm  = arBm[i];
  
  String sId = bm.name("hsbId");
  String sMaterial = bm.material();
  if (sDisplMaterial == arSDisplMaterial[0]) { // show material
    if(sMaterial == ""){
      sMaterial = sDefaultMaterial;
    }
  }
  else if (sDisplMaterial == arSDisplMaterial[1]) { // show translated ID
    sMaterial = arCode[ arHsbId.find(sId,0) ];
  }
  else {// show ID
    sMaterial = sId;
  }

  //CutN & CutP
  String sCutN = bm.strCutN();
  String sCutP = bm.strCutP();
  double dBmX = el.vecX().dotProduct(bm.vecX());
  double dBmY = el.vecY().dotProduct(bm.vecX());
  if( abs(dBmY) > abs(dBmX) ){
    if( dBmY < 0 ){
      String sTmp = sCutP;
      sCutP = sCutN;
      sCutN = sTmp;
      Point3d p = bm.ptRef() + bm.vecX() * bm.dLMin();p.transformBy(ms2ps);p.vis(1);
    }
  }
  else{
    if( dBmX < 0 ){
      String sTmp = sCutP;
      sCutP = sCutN;
      sCutN = sTmp;
      Point3d p = bm.ptRef() + bm.vecX() * bm.dLMin();p.transformBy(ms2ps);p.vis(3);
    }
  }

  for (int j=0; j<nNum; j++) {
    //Check if an equal beam is already stored.
    if ( (String(int(bm.dH()+U(0.5)))==arH[j]) &&
         (bm.posnum()==arPos[j]) &&
         (String(int(bm.dW()+U(0.5)))==arW[j]) &&
         (String(int(bm.solidLength()+U(0.5)))==arL[j]) &&
         (String(sMaterial)==arM[j]) &&
         (String(sCutN)==arCN[j]) &&
         (String(sCutP)==arCP[j]) ) {
      bNew = FALSE;
      arCount[j]++;
      break; // out of inner for loop, we have found the equal one
    }
  }

  if (arNZone.find(0) != -1){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      arW.append(String(int(bm.dW()+U(0.5))));
      arL.append(String(int(bm.solidLength()+U(0.5))));
      arPos.append(bm.posnum());
      arH.append(String(int(bm.dH()+U(0.5))));
      arM.append(sMaterial);
      arCN.append(sCutN);
      arCP.append(sCutP);
      nNum++;
    }
  }
}

// sheeting
Sheet arSh[] = el.sheet();
for (int i=0; i<arSh.length(); i++) { // loop over list items
  int bNew = TRUE;
  Sheet sh = arSh[i];
  String sMaterial = sh.material();
  sMaterial.makeUpper();

  for (int j=0; j<nNum; j++) {
    if( arSMaterial.find(sMaterial) == -1 ){
      if ( (String(int(sh.solidLength()+U(0.5)))==arL[j]) &&
           (sh.posnum()==arPos[j]) &&
           (String(int(sh.solidWidth()+U(0.5)))==arW[j]) &&
           (String(sh.material())==arM[j]) &&
           (String(int(sh.dH()+U(0.5)))==arH[j]) ) {
        bNew = FALSE;
        arCount[j]++;
        break; // out of inner for loop, we have found the equal one
      }
    }
    else{
      if ( (String(int(sh.solidLength()+U(0.5)))==arW[j]) &&
           (sh.posnum()==arPos[j]) &&
           (String(int(sh.solidWidth()+U(0.5)))==arL[j]) &&
           (String(sh.material())==arM[j]) &&
           (String(int(sh.dH()+U(0.5)))==arH[j]) ) {
        bNew = FALSE;
        arCount[j]++;
        break; // out of inner for loop, we have found the equal one
      }
    }
  }


  if ( arNZone.find(sh.myZoneIndex()) != -1 ){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
	if( arSMaterial.find(sMaterial) == -1 ){
        arW.append(String(int(sh.solidWidth()+U(0.5))));
        arL.append(String(int(sh.solidLength()+U(0.5))));
      }
      else{
        arL.append(String(int(sh.solidWidth()+U(0.5))));
        arW.append(String(int(sh.solidLength()+U(0.5))));
      }
      
      arPos.append(sh.posnum());
      arH.append(String(int(sh.dH()+U(0.5))));
      arM.append(String(sh.material()));
      arCN.append("");
      arCP.append("");
      nNum++;
    }
  }
  // display sheet?
}

// here is the time to sort
// bubble sort on posnum
// sort on materialname then on number
int nD;
String sD;
for (int b1=1; b1<nNum; b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arM[lb1]<arM[b2]) {
      nD = arPos[b2]; arPos[b2] = arPos[lb1];  arPos[lb1] = nD;
      nD = arCount[b2]; arCount[b2] = arCount[lb1];  arCount[lb1] = nD;
      sD = arW[b2]; arW[b2] = arW[lb1];  arW[lb1] = sD;
      sD = arH[b2]; arH[b2] = arH[lb1];  arH[lb1] = sD;
      sD = arL[b2]; arL[b2] = arL[lb1];  arL[lb1] = sD;
      sD = arM[b2]; arM[b2] = arM[lb1];  arM[lb1] = sD;
      sD = arCN[b2]; arCN[b2] = arCN[lb1];  arCN[lb1] = sD;
      sD = arCP[b2]; arCP[b2] = arCP[lb1];  arCP[lb1] = sD;
      lb1=b2;
    }//if
  }//for
}//for

for (int b1=1; b1<nNum; b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (String(arM[lb1])==String(arM[b2])&&arPos[lb1]<arPos[b2]) {
      nD = arPos[b2]; arPos[b2] = arPos[lb1];  arPos[lb1] = nD;
      nD = arCount[b2]; arCount[b2] = arCount[lb1];  arCount[lb1] = nD;
      sD = arW[b2]; arW[b2] = arW[lb1];  arW[lb1] = sD;
      sD = arH[b2]; arH[b2] = arH[lb1];  arH[lb1] = sD;
      sD = arL[b2]; arL[b2] = arL[lb1];  arL[lb1] = sD;
      sD = arM[b2]; arM[b2] = arM[lb1];  arM[lb1] = sD;
      sD = arCN[b2]; arCN[b2] = arCN[lb1];  arCN[lb1] = sD;
      sD = arCP[b2]; arCP[b2] = arCP[lb1];  arCP[lb1] = sD;
      lb1=b2;
    }//if
  }
}

// make lists to display
String arL1[] = {T("Number")};
String arL2[] = {T("Amount")};
String arL3[] = {T("Width")};
String arL4[] = {T("Height")};
String arL5[] = {T("Length")};
String arL0[] = {T("Material")};
String arL6[] = {T("AngleL")};
String arL7[] = {T("AngleR")};

for (int l=0; l<nNum; l++) {
  int nD = arPos[l];
  if (nD<0) {
    arL1.append("");
  }
  else if (nD<10) {
    arL1.append("00" + String(nD));
  }
  else if (nD<100) {
    arL1.append("0" + String(nD));
  }
  else {
    arL1.append(String(nD));
  }
  arL2.append(String(arCount[l]));
  arL3.append(arW[l]);
  arL4.append(arH[l]);
  arL5.append(arL[l]);
  arL0.append(arM[l]);
  arL6.append(arCN[l]);
  arL7.append(arCP[l]);
}
nNum++; // added the labels

// find out colomn widths
int nW0 = arL0[0].length();
int nW1 = arL1[0].length();
int nW2 = arL2[0].length();
int nW3 = arL3[0].length();
int nW4 = arL4[0].length();
int nW5 = arL5[0].length();
int nW6 = arL6[0].length();
int nW7 = arL7[0].length();

for (int l=0; l<nNum; l++) {
  if (nW0<arL0[l].length()) nW0 = arL0[l].length();
  if (nW1<arL1[l].length()) nW1 = arL1[l].length();
  if (nW2<arL2[l].length()) nW2 = arL2[l].length();
  if (nW3<arL3[l].length()) nW3 = arL3[l].length();
  if (nW4<arL4[l].length()) nW4 = arL4[l].length();
  if (nW5<arL5[l].length()) nW5 = arL5[l].length();
  if (arNZone.find(0) != -1){
    if (nDisplAngle){
      if (nW6<arL6[l].length()) nW6 = arL6[l].length();
      if (nW7<arL7[l].length()) nW7 = arL7[l].length();
    }
  }
}

if (_bOnDebug) {
  reportMessage("\n");
  for (int l=0; l<nNum; l++) {
    reportMessage("\n");
    reportMessage(arL0[l] + " " );
    reportMessage(arL1[l] + " " );
    reportMessage(arL2[l] + " " );
    reportMessage(arL3[l] + " " );
    reportMessage(arL4[l] + " " );
    reportMessage(arL5[l] + " " );
    reportMessage(arL6[l] + " " );
    reportMessage(arL7[l] + " " );
  }
  reportMessage("\n");
}

// ------- Draw outher border -------------
// calculate the total border width and height
int nWH = sHeader.length() + 2; // header width in number of characters
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5+ nW6+ nW7 + 16); // coloms width in number of characters

int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*DCW;
double dHT = 2*nNum*DCH+ 4*DCH; // 4 is the height of the header
Point3d ptLL = _Pt0 - dHT*_YW;
Point3d ptUR = _Pt0 + dWT*_XW;
Point3d ptLR = ptLL + dWT*_XW;
Point3d ptUL = _Pt0;
PLine plBorder(ptLL,ptLR,ptUR,ptUL);
plBorder.addVertex(ptLL);
dp.draw(plBorder);

// ------- Draw header -------------
Point3d ptL0 = ptUL; // start from upper left
Point3d pt = ptL0 + DCW*_XW - DCH*_YW; 	
pt.vis(); 
dp.color(nColorIndex);
dp.draw(sHeader,pt,_XW,_YW,1,-1);
dp.color(-1);
Point3d ptHL = ptL0 - 3*DCH*_YW;
PLine plHeaderLine(ptHL, ptHL + dWT*_XW ); 
dp.draw(plHeaderLine);

// ------- Draw inner vertical lines -------------
// calculate the total border width and height
Point3d ptT = ptHL;
Point3d ptB = ptLL;
PLine plLineV(ptT,ptB);
Vector3d vecMove(0,0,0);
vecMove = 2*DCW*_XW + nW0*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*DCW*_XW + nW1*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*DCW*_XW + nW2*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*DCW*_XW + nW3*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*DCW*_XW + nW4*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);

if (arNZone.find(0) != -1){
  if (nDisplAngle){
    vecMove = 2*DCW*_XW + nW5*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
    vecMove = 2*DCW*_XW + nW6*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
    //vecMove = 2*DCW*_XW + nW7*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
  }
}

// ------- Draw text -------------
ptL0 = ptUL - 4*DCH*_YW; // start from upper left, subtract header
for (int l=0; l<nNum; l++) { // loop over each line.
  if (l==0) dp.color(nColorIndex);
  else dp.color(-1);

  Point3d ptL = ptL0 - 2*DCH*l*_YW;
  Point3d pt = ptL;

  /* 
  // right alignment
  pt = pt + 1*dCW*_XW + nW0*dCW*_XW; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW1*dCW*_XW; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW2*dCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW3*dCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW4*dCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,-1,-1); 
  pt = pt + 2*dCW*_XW + nW5*dCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,-1,-1); 
  */

  // horizontal line.
  if (l!=0) {
    Point3d ptLn = ptL + 0.4*DCH*_YW;
    PLine plLineH(ptLn, ptLn + dWT*_XW ); 
    dp.draw(plLineH);
  }

  // left alignment
  pt =pt+ 1*DCW*_XW ; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,1,-1); // right
  //pt = pt + 2*DCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left
  pt = pt + 2*DCW*_XW+ nW0*DCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW1*DCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW2*DCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW3*DCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW4*DCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,1,-1); 
  if (arNZone.find(0) != -1){
    if (nDisplAngle){
      pt = pt + 2*DCW*_XW + nW5*DCW*_XW; 	pt.vis(); dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
      pt = pt + 2*DCW*_XW + nW6*DCW*_XW; 	pt.vis(); dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
    }
  }
}
































#End
#BeginThumbnail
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
)HHH`****`/_9
`











#End
