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
* Revised: Anno Sportel 041018
* Change:  Round tiles and batten to resp. 10 and 50 mm.
*
* Revised: Anno Sportel 041019
* Change:  Update round tiles and batten to resp. 10 and 50 mm.
*
*/

Unit(1,"mm"); // script uses mm

// modify the next 2 arrays, which hsbId should be translated into which code
String arHsbId[]={"18","10003","10002","140","4","32","80","105","78","84","95","99","85","96","79","94","83","77","70","74","73","68","69","12","66","67","214","86","88","90"};
String arCode[]={"Stijl","Vent","Vent","Vent","Bovenregel","Onderregel","Cripple","Cripple","Header","Header","Jack","Jack","Jack","Jack","Cripple","Cill","Cill","Header","Header","Cripple","Cripple","Jack","Jack","Bridging","Jack","Jack","Jack","Transon","Jack","Jack"};
String arSortId[]={"7","30","30","30","2",   "1","4","5","3","5","5","5","5","5","4","6","6","3","3","4","4","5","5","8","5","5","5","6","5","5"};
String strAlfabet = "ABCDEFGHJKLMNOPQRSTUVWXYZ";
//////////////////////////////////////////////////////////////////////////////////////

PropDouble propDCH(0,1.7,T("Text heigth"));
//PropDouble propDCW(3,2,"character width");

PropInt nColorIndex(0,3,T("Color"));
//PropInt propTextHeight(8,10,"Text height

PropString sHeader(0,T("Change text in OPM"),T("Table header"));

int arNTrueFalse[] = {TRUE, FALSE};
String arSYesNo[] = {T("Yes"),T("No")};

PropString sDisplSh(1,arSYesNo,T("Show sheeting"));
int nDisplSh = arNTrueFalse[arSYesNo.find(sDisplSh,0)];

PropString sDisplTile(2,arSYesNo,T("Show tiles"));
int nDisplTile = arNTrueFalse[arSYesNo.find(sDisplTile,0)];

PropString sDisplTimber(3,arSYesNo,T("Show beams"));
int nDisplTimber = arNTrueFalse[arSYesNo.find(sDisplTimber,0)];

PropString sDisplAngle(4,arSYesNo,T("Show angles"));
int nDisplAngle = arNTrueFalse[arSYesNo.find(sDisplAngle,0)];

String arSDisplMaterial[]={T("Material"),T("Translated ID"),T("ID")};
PropString sDisplMaterial(5,arSDisplMaterial,T("Display material as"),0);

PropString sDefaultMaterial(6,"Vuren C",T("Default material"));

//Used to set the dimensioning layout.
String sArDimLayout[] = {"HSB 30","bema layout","hsbLayout","layout","Assembly2","hsbcad","UniPrefab1-50"};
PropString sDimLayout(7,sArDimLayout,T("Dimension layout"),1);

double DCH =propDCH;//10;
double DCW =propDCH;//10;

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
dp.textHeight(U(DCH ));
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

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

  for (int j=0; j<nNum; j++) {
    //Check if an equal beam is already stored.
    if ( (String(int(bm.dH()+U(0.5)))==arH[j]) &&
         (bm.posnum()==arPos[j]) &&
         (String(int(bm.dW()+U(0.5)))==arW[j]) &&
         (String(int(bm.solidLength()+U(0.5)))==arL[j]) &&
         (String(sMaterial)==arM[j]) &&
         (String(bm.strCutN())==arCN[j]) &&
         (String(bm.strCutP())==arCP[j]) ) {
      bNew = FALSE;
      arCount[j]++;
      break; // out of inner for loop, we have found the equal one
    }
  }

  if (nDisplTimber){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      arW.append(String(int(bm.dW()+U(0.5))));
      if(sMaterial == "TENGEL"){
        arL.append(String( int( 0.02 * int(bm.solidLength()+U(0.5)) ) * 50 ));
      }
      else{
        arL.append(String(int(bm.solidLength()+U(0.5))));
      }
      arPos.append(bm.posnum());
      arH.append(String(int(bm.dH()+U(0.5))));
      arM.append(sMaterial);
      arCN.append(bm.strCutN());
      arCP.append(bm.strCutP());
      nNum++;
    }
  }
}

// sheeting
Sheet arSh[] = el.sheet();
for (int i=0; i<arSh.length(); i++) { // loop over list items
  int bNew = TRUE;
  Sheet sh = arSh[i];
  for (int j=0; j<nNum; j++) {
    if ( sh.myZoneIndex() == 4 &&
         (String( int( 0.02 * int(sh.solidLength()+U(0.5)) ) * 50 )==arL[j]) &&
         (sh.posnum()==arPos[j]) &&
         (String(int(sh.solidWidth()+U(0.5)))==arW[j]) &&
         (String(sh.material())==arM[j]) &&
         (String(int(sh.dH()+U(0.5)))==arH[j]) ) {
      bNew = FALSE;
      arCount[j]++;
      break; // out of inner for loop, we have found the equal one
    }
    else if ( sh.myZoneIndex() == 5 &&
             (String( int( 0.1 * int(sh.solidWidth()+U(0.5)) ) * 10 )==arL[j]) &&
             (sh.posnum()==arPos[j]) &&
             (String(int(sh.solidLength()+U(0.5)))==arW[j]) &&
             (String(sh.material())==arM[j]) &&
             (String(int(sh.dH()+U(0.5)))==arH[j]) ) {
      bNew = FALSE;
      arCount[j]++;
      break; // out of inner for loop, we have found the equal one
    }
    else if ((String(int(sh.solidLength()+U(0.5)))==arL[j]) &&
             (sh.posnum()==arPos[j]) &&
             (String(int(sh.solidWidth()+U(0.5)))==arW[j]) &&
             (String(sh.material())==arM[j]) &&
             (String(int(sh.dH()+U(0.5)))==arH[j]) ) {
      bNew = FALSE;
      arCount[j]++;
      break; // out of inner for loop, we have found the equal one
    }
    else{
    
    }
  }

  if ( nDisplSh && !(sh.myZoneIndex() == 4 || sh.myZoneIndex() ==5) ){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      arW.append(String(int(sh.solidWidth()+U(0.5))));
      arL.append(String(int(sh.solidLength()+U(0.5))));
      arPos.append(sh.posnum());
      arH.append(String(int(sh.dH()+U(0.5))));
      arM.append(String(sh.material()));
      arCN.append("");
      arCP.append("");
      nNum++;
    }
  }// display sheet?

  //Tile check
  if ( nDisplTile && (sh.myZoneIndex() == 4 || sh.myZoneIndex() == 5) ){
    if (bNew) { // a new item for the list is found

     arCount.append(1);
      if( sh.myZoneIndex() == 4 ){
        arW.append(String(int(sh.solidWidth()+U(0.5))));
        arL.append(String( int( 0.02 * int(sh.solidLength()+U(0.5)) ) * 50 ));
      }
      else{ //index == 5
        arL.append(String( int( 0.1 * int(sh.solidWidth()+U(0.5)) ) * 10 ));
        arW.append(String(int(sh.solidLength()+U(0.5))));
      }
      arPos.append(sh.posnum());
      arH.append(String(int(sh.dH()+U(0.5))));
      arM.append(String(sh.material()));
      arCN.append("");
      arCP.append("");
      nNum++;
    }
  }// display tile?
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
  if (nDisplTimber){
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
if(!nDisplAngle){
  nW6 = 0;
  nW7 = 0;
}
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5+ nW6+ nW7 + 16); // coloms width in number of characters

int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*DCW;
double dHT = 2*nNum*propDCH+ 4*DCH; // 4 is the height of the header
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
//pt.vis(); 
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

if (nDisplTimber){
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
  pt =pt+ 1*DCW*_XW ; 	//pt.vis(); 
  dp.draw(arL0[l],pt,_XW,_YW,1,-1); // right
  //pt = pt + 2*DCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left
  pt = pt + 2*DCW*_XW+ nW0*DCW*_XW ;// 	pt.vis();
  dp.draw(arL1[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW1*DCW*_XW;// 	pt.vis();
  dp.draw(arL2[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW2*DCW*_XW;// 	pt.vis();
  dp.draw(arL3[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW3*DCW*_XW;// 	pt.vis();
  dp.draw(arL4[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW4*DCW*_XW;// 	pt.vis();
  dp.draw(arL5[l],pt,_XW,_YW,1,-1); 
  if (nDisplTimber){
    if (nDisplAngle){
      pt = pt + 2*DCW*_XW + nW5*DCW*_XW;// 	pt.vis();
      dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
      pt = pt + 2*DCW*_XW + nW6*DCW*_XW;// 	pt.vis();
      dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
    }
  }
}
























#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`"D<'R0?&BDD(20N+"DQ/FA#/CDY/G];8$MHEH2>G)2$
MD8^FN^_*IK#BLX^1T/_2XO?^____H<C______^____\!+"XN/C8^>D-#>O^K
MD:O_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`4T""@,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`-C:/04`&T>@H`-H]!0`;1Z"@`VCT%`!M'H*`#:/04`&T>@H
M`-H]!0`;1Z"@`VCT%`!M'H*`#:/04`&T>@H`-H]!0`;1Z"@`VCT%`!M'H*`#
M:/04`&T>@H`-H]!0`;1Z"@`VCT%`!M'H*`#:/04`&T>@H`-H]!0`;1Z"@`VC
MT%`!M'H*`#:/04`&T>@H`-H]!0`;1Z"@`VCT%`";1Z"@`VCT%`!M'H*`#:/0
M4`&T>@H`-H]!0`;1Z"@`VCT%`!M'H*`#:/04`&T>@H`-H]!0`;1Z"@`VCT%`
M!M'H*`#:/04`&T>@H`-H]!0`;1Z"@`VCT%`!M'H*`#:/04`&T>@H`-H]!0`;
M1Z"@`VCT%`!M'H*`#:/04`&T>@H`-H]!0`;1Z"@!U`!0`4`%`!0`4`%`!0`4
M`%`#))$B0M(P51W-`&3=ZN3E;88_VS_A5*(BC#>W$,A<2%L]0W.:=@-BTU.&
MXPK?NW]#WJ;#+](`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$Z4`9UWJL465A_>/Z_PBFD!2^V1
MW;JMXN%"D;E]>.:4E)+W01'<:>Z#?`?-C/IUJ8U4]):#:*5;$A0!>M-2FM\*
MW[R/T/44F@-FVNX;I?W;<]U/45%AEF@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#*OH[BY>5(Y/EC(&
MSIG@&I<U%ZA8QG1HV*NI5AV-:IWV$-I@36]U+;G,;<?W3TJ904MQWL7=]I??
M?`AF]?6L;3I[:H>C*MS9RVQ^897^\.E:QJ1D)JQ6JQ&AI-L9KD2'(2/G\:3`
MZ"H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`5(_^/FX_P!\?^@BL*VZ*B$\$<Z[9%!]^XK.,G'8=C*N
MM,DBRT7[Q?3N*Z85D]R7$SZV)"@#2TNXD:80,VZ,@\&L*L5;F*BRI-&6O'CC
M7DR$*!]:UC\*).BM+<6UNL8ZCJ?4U(R>@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"I'_Q\W'^^/_01
M6%;=%1)*Q*"@"I>VD4L3N5PZJ3N%:TYR3L2T8-=A!;TUUCO%+D*,'DUG55XZ
M#6YI:?:_Z5/<N/XV"?GUH3]U`:=`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!4C_X^;C_`'Q_Z"*P
MK;HJ(33QP+ND8*/YUG&+EL,BM[Z&<[5;:WHW>JE2E$29+<?\>\O^X?Y5,?B0
MV<U7>9EO35+7:@$KP>16=27+&XT:5OJ42.8)@$*-M!4?*?\`"FE=7`T58,H*
MD$'N*0#J`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`,ZY^T1S2"%5S*=RDGI@`5$XQWD-&+/YOFGS]V_
M_:K6-K>Z2150&O9/-)8SF1MRA2%SUZ5S5%%25BEL9%=))=TK_C]7Z&LJWPCC
MN07(+7DH49/F-P/K5P^%`S4TVRN8B'>0QIUV>M#8&M4@%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5KC
M_CX@_P"!5G4^$:W&7$,<T1$BAL#CVK",G%Z%,YU%+N%'4G%=[T,SH#$L-BT:
M]%C/\JX;\T[FG0YVNXS-+3+*1Y1*Z$1XX.<'\*F0&M!:10$LJY<]7/4U(RQ0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`5;DA9X23@?,*BI\(UN.?_5M]*YEN69>C6HD9Y9`"H^4`
M]Z[F9&A+;.$98&&UAC8_0?0UDX)NY5R.TTN&##2?O']3T%:-B-"D`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`UT5U*N`RGJ#0!6>"2,'R3N4_P`#'I]#42IICN2VT(M[=(E_
MA'/N:L1-0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`%*ZG>WNX69OW#_*P]#3`AAO95A\YU#^8QV`L%PO]
M:+`/&I;EB*0EFD!(&[IBBP%B&X\^S\Y1MRIX]*0&;;7T\\D,32E,YW/M'S'T
MJK"+0U-3+M$?R;]F[=SGZ>E*PP&HYCDD,)"(=N=W5O2BP"7=W<);,QC,+JPY
MR&R*$@&37[O;^;`-H\T*#G)8?3M18"7^T<(VZ$B02>6$W=3]:+``U$;@)(BF
M'V.=W"FBP##JGRIB'E@6`+XXHL`Y]2^[Y<);,>_EL8]?Y46`F><OI[3I\I\L
ML/;B@"E:7=R6#L7DC$99LI@`^QIM`3?VB1"CM#M\PX0%^O\`A2L!%/?RRI$(
M%*%I-AY'7T%.P$YU`).(FCX+;-P<$_E2L!%;W\BLPF4LAF,8?(^7T&*+`:E(
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`BG@CN(]DHRN<
MXH`C:SA(C&"/+&%PQ'%%P!+*",IM4_)G;SZ]:=P)(H$AA$*#"<C&:0$1L8#"
MD>T[4.5YY%.X#ELX5DWJ&'S;MH8XSZXI7`!:0B%XMF4=MQ!/>BX#/[/M]K*5
M9MV,DL23BG<!QLH&+$J?F8,1GO1<`>S@8/E?OMN//>E<`^Q0>4T14E6.YLGD
MGZT[@*]G"^WAE*+M!5B./2E<`-I"6W%3G9LZGI0`\0((/(`^3;MQGM0`+"BP
M>2!\F-N/:@!C6D+1)'M("?=(/(_&BX!]DBP@(8[&W`EB>:+@-%A;@Y"MPV\#
M<<`T[@`L+<2!PAR&W?>.,T7`M4@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`(V?:V`I/&>*`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/
M\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`
MSR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`
M#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;
M]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`W
MO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\
M:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#S
MR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#
M>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]
M/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__
M`#R;]/\`&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`
M&@`WO_SR;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR
M;]/\:`#>_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`#>
M_P#SR;]/\:`#>_\`SR;]/\:`#>__`#R;]/\`&@`WO_SR;]/\:`'!L@$=#0`Z
M@`H`C'^N;_=']:`(9KQ891'L=F(S\HS51@W'F%<6*Z21RFUU(&3N&,4.#2N,
M>9X@`3(H!Z'/6IY7V`598W.%=3CG@TVF@$\Z(`$NN#P#GK2Y7V`8UW"LD:;@
M=_0@\52IR:;"Y)YT>"=ZX7J<]*GE8"HZ.,HP(Z<&AIK<!AGBV[O,4@]/F'-/
ME>U@%CG1U0[@-WW03R:'%H`\^+)'FID=?FZ4<K[`(9XE`)E0`],MUHY7V`<T
MT:D*74%N@)ZTK,`6:)SA)%)]`:.5QZ`2T`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0!'%_JD_W10!)0`4`1C_7-_NC^M`%"]M99K@2(
MBLH7&&.*WIU%&%F)H:]E,Z,#M3**O!XXH52,0L(+&8^7NVG#,2,],T_:P5[!
M81-/FVA<JO[LJ2#WSFFZT0L$=A,"A?!_>`L,]J)5E]D+"Q64Z>3G;E<@\]`:
M)58.X6&C3YDAE4L"6``&>O-/V\;H+%A;)MTH$C1*S;AM-9.JK+2X<HU+%EG)
MW9C`)7/J:;JKE\PL1-ITI\KYP-H`;GI6BKQ5PL/>R=XYN%WM*67GM41K14EZ
M!RD<EO,'@CPA;:PZ<52E&S8"S6-P0BIL.%'.<'(HA5AU"PZ&SE25'(`Q(2>>
MQQ4RJQ::"QJU@,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@".+_5)_NB@"2@`H`A*DS-AB/E7I^-`#MC_P#/5OT_PH`-C_\`/5OT_P`*
M`#8__/5OT_PH`-C_`//5OT_PH`-C_P#/5OT_PH`-C_\`/5OT_P`*`#8__/5O
MT_PH`-C_`//5OT_PH`8@8C.]NI';UH`?L?\`YZM^G^%`!L?_`)ZM^G^%`!L?
M_GJWZ?X4`&Q_^>K?I_A0`;'_`.>K?I_A0`;'_P">K?I_A0`R/<T:DNW(SVH`
M?L?_`)ZM^G^%`!L?_GJWZ?X4`&Q_^>K?I_A0`;'_`.>K?I_A0`;'_P">K?I_
MA0`;'_YZM^G^%`#(]S1J2[<C/:@!^Q_^>K?I_A0`;'_YZM^G^%`!L?\`YZM^
MG^%`!L?_`)ZM^G^%`!L?_GJWZ?X4`,CW-&I+MR,]J`'['_YZM^G^%`!L?_GJ
MWZ?X4`&Q_P#GJWZ?X4`&Q_\`GJWZ?X4`&Q_^>K?I_A0`;'_YZM^G^%`#(]S1
MJ2[<C/:@!^Q_^>K?I_A0`;'_`.>K?I_A0`;'_P">K?I_A0`;'_YZM^G^%`!L
M?_GJWZ?X4`&Q_P#GJWZ?X4`,CW-&I+MR,]J`'['_`.>K?I_A0`;'_P">K?I_
MA0`;'_YZM^G^%`!L?_GJWZ?X4`&Q_P#GJWZ?X4`&Q_\`GJWZ?X4`&Q_^>K?I
M_A0`;'_YZM^G^%`#"&WA=[<@GM0`_8__`#U;]/\`"@`V/_SU;]/\*`#8_P#S
MU;]/\*`#8_\`SU;]/\*`#8__`#U;]/\`"@`V/_SU;]/\*`#8_P#SU;]/\*`#
M8_\`SU;]/\*`#8__`#U;]/\`"@`V/_SU;]/\*`"+_5)_NB@"2@`H`C'^N;_=
M']:`*%W</#>H%)\L*"P_'%;4X*4'W$QEI=NL3/*=Q+`#)QVJJE-7L@N.6_=I
M=^S$?EEMN??&:3I12MUN%QXOR8P?).XL%QGU]Z3HI/<+C8[QH_.+KDB0C!;I
M3=)2M8+CK6Y:XN^I"&+.WT.:4Z:C#YA<T:Q&%`$<7W?^!-_.@#)%W+@J2<F7
M"G^8KK]E&]_(FY=%YF0)L_Y:F/KZ=ZY_9:7\AW(1J3%0?(Z@D?-Z5I[%=PN#
MWKK(T@4M'Y:MC.,9I*DI*P7)!?@S%!&Q49&[W%+V7NWN%R>TG:XBWE-H/3G-
M1./*[#)(O]4G^Z*D#,BO'-]S)F)G*@9Z>AKHE37)YBN2G47S@6^<DA?FZXZU
M*I1_F"XXZAQE(F8!-S<XQ2]C_,PN(=1&XXCR`P7.>N<_X4U2Z7"XAU`EL"'&
M20#N[BCV*[A<L64CRVR/)U/?UJ*B4960T/4$VR@'!*\'\*E;@9HOI-T3Y.Q%
M`D'OS_A71[.-VA7%CNV@PTA9OW0.">I)HE24MNX7'&ZN-QX_Y;!<9Z>U'LX6
M^0"VEX^\1RJ3OD(!)Z>U*I25KH$S5KG&1Q?ZI/\`=%`&4+N;:5^<_O<;^P'I
M75[.-_D3<L-?;O-0(0`&PP/H*S]E:S'<;]O9(A^Z+E54L2V.2*2HW>X7%6\=
M+IXRI8&3:.>E/V:<;A<ETV62:W+2<G/6E6BHNR!%VLAD<7^J3_=%`%2QF;["
M9923C))K6K#W[(2&C4"8RWDG.1@9ZYINC9VN%Q1>D@+Y/[W<5V[O3KS4^S7?
M0+D8O)I7C*)A64G&:MTHQ3N%R2QNFDVQ.IW>7NW9ZU-2"6J!&A60R.+_`%2?
M[HH`S(;QVO<F3,3L5"YZ>AKHG22A;J*Y+'J0;&^/:I!(.<]*ET+:)A<BFOW>
M&0!-C!0P(;/<?XU4:2307)A?Y)C5"<#&_P!\5/LNH7)M/=I+1'<Y8YY_&HJI
M*32!%NH&%`!0!&?]<O\`NG^E`%?4)C%!A&VLQ`!]*TIQNQ,KPWS+!&"/,D+[
M#S5RI1;?1!<<-2W1@I%EMI9AGH!2]CROWF%R,7Y$QD8'9Y60N>^:KV/NV7<.
M8;=7CMY10M%R0V.?2G3I)7OJ%RYITDDEOND.>>#[5E52C*R!%RLQA0`4`%`$
M<7^J3_=%`$E`!0!`=WG-M`/RCJ<>M`$,T*NY:41[BNWE^V<^E4I-;!81[:,?
M,R*,L#G>1S1[206$%G""!L4L!T+GI5>UF%@6VB`4(B\-N'SD\BI]I*6X6%-K
M'D[D7+-NYD/6CGDM@L)#`EL^Y=@;&/FD[?E3E4<M&%BWF7^ZG_?7_P!:H`,R
M_P!U/^^O_K4`,C,NT_*GWC_%[_2@"'[&NS9L7&[=][O^55[25[A8/LB^9Y@C
M`;.[_6'K1SRM8+""T`4*%&`I7[_8_A1SR"PALT8@M&IP`/OGM^%-5)+8+$AM
M5,AD\M=Y_P!LTN>7+8+#X8GAC"(JX'^U_P#6I2;D[L`A\SR4^5/NC^+_`.M2
M`A-LGEB+RXP%Y^]S_*K]K.]PL"VZMM**IVD])/7KVHYF%A#9QD*#`AV\??/^
M%/VLPL+):+))YC1+NR#PY_PI*K-*P6`62A@=B\$G[WK^%'M)!8EAA,*;8T"C
M.?O$U,I.3NP'1&7RD^5/NC^+_P"M2`@-JK1NFQ0K-DX?O^55[22:86&M!&"&
M9$P5V\R<8'X4*I)!846L.S:%7:6R/G/6G[25[A85;0(RD*,JQ8?/W/X4G.3"
MQ:S+_=3_`+Z_^M4@,B,OE)\J?='\7_UJ`(1:KL,85<;MQ&_O^57SN]PL'V6,
MLY"+E@0<.>_6ESR"Q!-I[R2KM90@4+UYXK6%910K%@V@,F\HN[=N^]W_`"K/
MG=K#L/B@\D$1HJ@G/WC4N3E\0$N9?[J?]]?_`%J0#(C+Y2?*GW1_%_\`6H`J
MI81QN&"KD=B__P!:M77F]!<H\6D6TA8UP3GB0]JGVDAV([BP9Q\@C&6+'<2>
M350J\NXK#X[/;'&K*&9,X.XBI=5ML=B2.V\MPZ(NX+M'S]ORJ7-O1@3YE_NI
M_P!]?_6I`1*LC0!=JX*X^]_]:A:`1FS4QK&8E"KR"&Y_E5^TE>X6&?80$`55
M!`(!W9Z_A3]K+J*Q';Z<5#^:$.X8P&/%5*NW:P<I-]D7S/,\E<_[Y_PJ/:SM
M8=A(;%89`Z(,CUD_^M3E5E)686+>9?[J?]]?_6K,`S+_`'4_[Z_^M0`9E_NI
M_P!]?_6H`83+YR_*GW3_`!?3VH`9)!YCK(R(2O0;N/Y52DXJR`C-FIE\W8H;
M(;`;C(_"G[25K!8AGTUG""+:BKZG-:1K-;BL2I9JHP8PWR[3ES_A4.K(=@6T
M5"A6,90Y'SG_``I.K)W"Q+#"T`81HH!.<;O_`*U)R<MP)LR_W4_[Z_\`K5(!
MF7^ZG_?7_P!:@`S+_=3_`+Z_^M0`9E_NI_WU_P#6H`(O]4G^Z*`)*`"@",?Z
MYO\`=']:`,Z^@-Q?A$5"?*S\Y..OM0-$%U$Y$=L@:7R5RV/4]*`!II9;J&:/
M[XBR1ZX)R*`"TF2`6KRG"['YQ[T`%X[74YDA5F6-1AE'0]:`'SQQ7%Q:2!<^
M=]_GKC%`&NJA5`'04"'4`1Q?=_X$W\Z`)*`"@`H`*`"@`H`CB_U2?[HH`R)(
MBES/&9'D/D<DC)ZB@99TGA)54`H&X?;C=0#-*@04`%`!0!%'_P`>ZY./EZT`
M8A*-%.T!*C9@+G);GDFD42`1?9';R%SNVQMS@Y[\T""[B\F6.+:&18QM4Y^8
MYYZ=Z!FT.E,D=0!'%_JD_P!T4`8ZM&+EWM>2H(`)R9"?Z4AEC2"^9PX.[=\Q
M/K3!FI0(*`"@`H`BC.+=3C/RT`8I:<S7+,I$IB.0>PR/Z4BBYI.W=-L_U>5Q
M_O8YIB9IT""@`H`*`(XO]4G^Z*`)*`"@`H`*`"@`H`*`"@",_P"N7_=/]*`)
M*`"@`H`*`"@`H`*`"@`H`*`(XO\`5)_NB@"2@`H`A*DS-AB/E7I^-`%>>ZCM
MWV/++GV4?X4#&&^B!V^;-N]-@_PH"P];N,HY\Q_W8RRD#-`"2W<43`/.^2,\
M`'`_*@!9;E(V4&64[EW#:H/'Y4`/BE$K[5EDSC/('^%`B?8__/5OT_PH`-C_
M`//5OT_PH`9&K;3\[?>/IZT`/V/_`,]6_3_"@`V/_P`]6_3_``H`-C_\]6_3
M_"@`V/\`\]6_3_"@`V/_`,]6_3_"@`V/_P`]6_3_``H`9$K>4GSM]T>E`$,5
MQ'+(T:3L6'L.?TH&6=C_`//5OT_PH$&Q_P#GJWZ?X4`&Q_\`GJWZ?X4`&Q_^
M>K?I_A0`;'_YZM^G^%`$<2D0H?-8#:/2@"!;V!PQ6X<A1D_+_P#6H'8DMY5G
M4F.5^#@A@`1^E`B?8_\`SU;]/\*`#8__`#U;]/\`"@`V/_SU;]/\*`&1*WE)
M\[?='I0`Q9HVF:,2DLHR3Q@4`$$JSAO+F8[3@G`H`FV/_P`]6_3_``H`-C_\
M]6_3_"@`V/\`\]6_3_"@`V/_`,]6_3_"@!D2MY2?.WW1Z4`1-.J2.C3-F-=Q
MX%`R/[9'Y7F>=*!G`^49/Z4!8?)<11PB4W#;6Z$`9/Z4`6=C_P#/5OT_PH$&
MQ_\`GJWZ?X4`&Q_^>K?I_A0`R)6\I/G;[H]*`'['_P">K?I_A0`;'_YZM^G^
M%`!L?_GJWZ?X4`&Q_P#GJWZ?X4`&Q_\`GJWZ?X4`&Q_^>K?I_A0`;'_YZM^G
M^%`!L?\`YZM^G^%`#"K><OSM]T^GM0`_8_\`SU;]/\*`#8__`#U;]/\`"@`V
M/_SU;]/\*`#8_P#SU;]/\*`#8_\`SU;]/\*`#8__`#U;]/\`"@`V/_SU;]/\
M*`#8_P#SU;]/\*`#8_\`SU;]/\*`#8__`#U;]/\`"@`B_P!4G^Z*`)*`"@",
M?ZYO]T?UH`@O(GE,&P9VRJQ^E`%.XM93>2R+`SHV,;9`O:@8UK*=O.DV,KMC
M:NX'([B@+CWMYXWD\I=PE4`\@%?_`*U`!+:SAXSY1EQ%M.U]O.:`'H+F*;>E
MMN!C"X,@XQ0!HKG`R,'TH$.H`CB^[_P)OYT`24`%`!0`4`%`!0!'%_JD_P!T
M4`4+"WG@FPV1&JD?>R"<^G:@;-.@04`%`!0`4`1P_P"I3_=%`&>D=R))97C4
MLR8VY!!.>*!DUA')&C^;&5=CDL2#D_A0#+U`@H`*`(XO]4G^Z*`*HM%6\8B,
M"%HMI]SF@8MC;M"UQE=JM)E<>E`%V@04`%`!0!%'G[.N.NV@#+%C<!I`VU@T
M?WCW.<_6@=QRVDWED>65`<%5#\KZD&@!9+!_[/6,(&F'OTH"YK4""@`H`CB_
MU2?[HH`DH`*`"@`H`*`"@`H`*`(S_KE_W3_2@"2@`H`*`"@`H`*`"@`H`*`"
M@".+_5)_NB@"2@`H`@V*\S;E!^5>H^M`%=YHX[AXWB0(L>X-CK0,8EU;B/,L
M:JP4,0%['_\`70!(+FTWNI4#:,DE.*``W-H(UDVC:6P/DZ&@!\DD"VIG"*4Q
MD<=:`(K=W=P);55#C((&?SH`N>5'_<7\J!!Y4?\`<7\J`&1Q1[3\B_>/;WH`
MS_MZ;RS6Z^6<[6'5L4#L`O5V$M!&'RN...1F@+%VWVS0AVBC&?[N"#0(F\J/
M^XOY4`'E1_W%_*@`\J/^XOY4`,BBC\I/D7[H[4`5;>7S+EH9;>-649XYQ0,N
M^5'_`'%_*@0>5'_<7\J`#RH_[B_E0`>5'_<7\J`#RH_[B_E0!'%''Y*'8I^4
M=J`*D=PQ,L;6BAXQG:N#0,ELW6X$@>&-61MIQR#0!:\J/^XOY4"#RH_[B_E0
M`>5'_<7\J`&111^4GR+]T=J`*1ND\R55MQMCC+#<,;N?Y4#&B]0PL3%%O4KC
MTYH"Q=M@DT`<K$<_W1Q0(E\J/^XOY4`'E1_W%_*@`\J/^XOY4`,BBC\I/D7[
MH[4`4X[N%I7#1!46/?EE^8T#&?;5^S^9Y,8/F[0".@]30%B[;+'+"K[(CG^X
M.*!$OE1_W%_*@`\J/^XOY4`'E1_W%_*@"-8XUMPQC7A<]*`*MG<+.X5X$7*;
ME^F<4#&F[07)0P+L#E-W?-`"1WBD_O+88*;AL&>,XH`?)=0D*+>-'D=MN",8
M^M`#OM$?]G_:O)7_`'<=\XH`C^U?\L_L\?G;MFWM0!;M#'<6ZR^4JY[8H$2^
M5'_<7\J`&&*/SE^1?NGM]*`(+R58#&J0HSOG`(]*!C7N(5LA<B)3GMCO0!";
ML8""WC,NYE*]N*`)([NV(7S(3&I`PS+Q^=`!]J0W`3R4\HOY>_WH`+JX2WE*
MB!6"H&8_CB@!%N5:YV>0GEF0QA_>@"_Y4?\`<7\J!!Y4?]Q?RH`/*C_N+^5`
M!%_JD_W10!)0`4`0%@)FR#]T=!GUH`K7MNET%Y9"O?8>E`QEU9B:0NLC1@J%
M(\HF@`-DA29"[8DQCY#\N*`N+%9JFSYV.QMQ_=8W4`21PHMG]G8LPP1G:10`
MVV@,4@:2:63`P!L(`%`%SS!Z-_WR:!!Y@]&_[Y-`#(Y!M/#?>/\`"?6@"C]@
MBW'+OLP=J;#\N:!W%6S41$&5B^5(;RCQ@8'%`7+5LBV\6S=(W.2Q4T")O,'H
MW_?)H`/,'HW_`'R:`#S!Z-_WR:`&12#RDX;[H_A-`%>&W$=P9'DDD(&%W(<C
M\>]`RWY@]&_[Y-`@\P>C?]\F@`\P>C?]\F@`\P>C?]\F@`\P>C?]\F@".*0>
M2@PWW1_`:`*B6K+N;SY2Y78K%#E1F@9-9Q&U0JTA=>W[O;B@"SY@]&_[Y-`@
M\P>C?]\F@`\P>C?]\F@!D4@\I.&^Z/X30!"\0:X,NYAF+R\!#Z]:!D4=H$C;
M;-('8@[A&1T]J`)[6-+:$1C<>Y;:>30(G\P>C?\`?)H`/,'HW_?)H`/,'HW_
M`'R:`&12#RDX;[H_A-`%:6UCFG:1S(0RXVA30,8EH(E<133*Q;<"$/Y'UH`L
MVJ+;0+&-QQWV'F@1-Y@]&_[Y-`!Y@]&_[Y-`!Y@]&_[Y-`$4;*T"@AN5Q]TT
M`58K0P[BDS[@NQ#Y7W1G/XT#`6:><9&DD92V[9L/WO6@`CLU7.Z65N-HPI&%
MSTH"XZ6TAVJ(0T3(<A@A-`"&T'DBW$KB+;@C9U.<YS0`GV(>7GS9/.W[_,\L
M_P`J`+5N$@A6)=Y"_P"P:!$OF#T;_ODT`,,@\Y>&^Z?X3[4`07D`N-A#,CIG
M!\LF@8Q[4-%Y1D<1A=H79T/K0`PV8V!EED$H8L9/*/.>O%`$J6=N`NX.^T8`
M8$@?A0`P6BK.9!(X7<6";#@-ZT`-DL_,*L\SDD;7_=?>&<_A0`];54N=^^3;
MN+A/+/7ZT`7?,'HW_?)H$'F#T;_ODT`'F#T;_ODT`$7^J3_=%`$E`!0!&/\`
M7-_NC^M`%*YN'MKIBS9C:,E0>S"@9%]MD@0QD;F2(,2>Y)'^-`6)#J++YI,8
MVQ[>,\DF@+`+]W6/9&&9G*E<T!8D:\9M,-PJX;'3TYQ0`RT=_-7==+*&7)4]
M<^U`&C0(*`(XON_\";^=`&7;W,TEPF&SYF_Y#T7'2@8JS7!CF7S,R><%SD#\
MLT`7+&3S;<'+9R0=YR:!,MT`%`!0!'%_JD_W10!0L9)6G`F9BS*6&&!7K[4#
M9IT""@`H`*`"@"*/BW7G'R]Z`,^)YO-DB-R"/+WJY`(Z]:!D^G/))&Y<L4W?
M(S#DB@&7J!!0`4`1Q?ZI/]T4`9[R7*W,H++GR2RJ.@Y_G0,BBN)FC>(,V[<H
MRQ`//6@"]82>9;!LL3G!W')H$RW0`4`%`$41VPH3T""@#*.HR-),Z?<"?*OX
M]:!V$^T3%-@F<-O5=K8W<^AH`:UW<O&A$N2$+''&.<<TAFS$V^)&SG*@TR22
M@`H`@4[;4,.R9_2@"C87+F51+)N5HMQSV.[%`V1F[F%TQ#;D$I3;VQ0`1W5P
MN"TRD-%YG[S@=<8H`>]W+.L*@-#ODVEO7Z4`/^UO_9/F[OWN.OXXS0'4B$\V
M_P"S^<<>9CS.^,4`7=/D:6SCD<Y8YR?QH$RW0!&?]<O^Z?Z4`4]3NS;Q*J'#
MOT/H*!HK-<RLL<GF-Y8C7?M89SW.*`+-]*Q>***39OW[B/84`BH][<,GF>9M
M\M%.W'WR:06+*7LHD>-D63&?FCY`^M,+#+">0S*)9-P:+S.>QSB@&,:YF69W
M#Y59'7R^V`*`)-.GE><(\FX-%OY['-`,U*!!0!'%_JD_W10!)0`4`0'=YS;0
M#\HZG'K0!'*J7!V2+&Y4YV[^10`U[>&Z^<Q1R9_B#?X4#'"V4!P(DQ)C=EB=
MU`A%M40*$B0;3N7YCUH&/CB\N+REA39Z%B?Z4"&6\4*,S0)$&Z':V:!EC,O]
MU/\`OK_ZU`@S+_=3_OK_`.M0`R,R[3\J?>/\7O\`2@"*-4$S%(X?,[X;G^5`
MQC);;7#"+#-ELR]Z`)K<CRPL`B,8X^5LT")<R_W4_P"^O_K4`&9?[J?]]?\`
MUJ`#,O\`=3_OK_ZU`#(C+Y2?*GW1_%_]:@".%(XY&\J.(-_'AN10,GS+_=3_
M`+Z_^M0(,R_W4_[Z_P#K4`&9?[J?]]?_`%J`#,O]U/\`OK_ZU`!F7^ZG_?7_
M`-:@!D1E\I/E3[H_B_\`K4`5UMH0)%6.(`_?Q(>/\*!CK:".,$VZ(%;J1(6S
M0!9S+_=3_OK_`.M0(,R_W4_[Z_\`K4`&9?[J?]]?_6H`9$9?*3Y4^Z/XO_K4
M`1E4:<@JA<KM(W_P_2@!GDV_V<J$A\K//S_UH&31*5C`B2,(.F&_^M0(DS+_
M`'4_[Z_^M0`9E_NI_P!]?_6H`,R_W4_[Z_\`K4`,B,OE)\J?='\7_P!:@"+;
M&\\C;8R^-K?/GCW%`R/RK;R"-D'E9Y._O]:`%>WM\1!XHL#A=S_YS0!;S+_=
M3_OK_P"M0(,R_P!U/^^O_K4`&9?[J?\`?7_UJ`(XO,\I/E7[H_B_^M0!"L$+
M(Z)'$P)^8*U`QRQHDV5BA$F/[W/\J`"*.,%O*BAR#S@]#^5`#IP&C_TB.+;_
M`+3=/TH$,-O&<,T,>`NW[W&*!B>5;_9\;(/)ZYW<?G0!.@95`2.-5[;6_P#K
M4"'YE_NI_P!]?_6H`83+YR_*GW3_`!?3VH`2<[HBLH38W!RV*`(VMXQL8PIA
M!@$MT%`QC16^UF9(2K'=N+\$T`2M;JQ5C;Q$KTY_^M0(<K%3Y82('KM#?_6H
M`B:WA561HHU#GINQF@8+'&DWRQ0^;C^]S_*@"2*`0DF*&-,]=K?_`%J!$N9?
M[J?]]?\`UJ`#,O\`=3_OK_ZU`!%_JD_W10!)0`4`1C_7-_NC^M`&?J.;>83(
M/]8AC/'?M0-$%R\MIF)695$0"XZ9R,_UH`=YUP1<LCL2F`JCW[T`)'//-'$I
M=EWR$!N^,4`6%::?1]P),I!Z=^?\*`ZC-/$)E5HH9%(7#-VH!FK0(*`(XON_
M\";^=`&3;Q.UTH*NDGS>8X&.O2@8L92.WO"ZA]DAV[AGGH*`-"R@%O;*@'/4
M_6@19H`*`"@".+_5)_NB@#,L6A:]8QL`%!`'=O<F@;->@04`%`!0`4`11?ZE
M,]-@H`Q28I$G\I2/EVJB@Y(SG)I%%W25(24X.TMD-C`/X4Q,TJ!!0`4`1Q?Z
MI/\`=%`&>8TAOY`[,RFW+,6/O0,J*8S'N4''F*7C4$X4>M(9I::C);8(P-Q*
M@^E,3+M`@H`*`(XO]4G^Z*`,>-[3SY3G;&%(P,Y;GKF@81&W:&9SG#$<*O$7
MH:`&.A:--\3G]SA>"?FS2&;46X1('^]M&?K3)):`"@"$9^S#'79Q^5`&59,M
MLYE*.J+%MDR/XLT##;(;TNBL)/,)#$?PXI`)`F"-L<J@1@/Y8P=V:`)9EG$<
M)NQN19,MCG`]Z8#2S#3/LI#><4W`8[;J`(@HZE&^R^;NVX/I2&:6FJR64:N"
M&&<@_6F)ER@1&?\`7+_NG^E`%#50<PEE)C!.[`S]*!HAED9M.6V`8RA`6`';
M_.*`(F7A69&-N7<K@=B.*0R>".Y`01"1&``;S&^7IZ4Q$:*XOLE#O$I8G'\%
M`#;Q_M,QD16*LJB(X[Y__72&/C1OM_W6\T3DEL?P4Q&U0(*`"@".+_5)_NB@
M"2@`H`A*DS-AB/E7I^-`$1F'GM"7<,J[\X&"*`%BE66%9%E901G!QF@"3C./
M..?PH`3MGSC@_2@!'^2,R-,P0#.?E_PH`AM[R*XDV+)(&ZC(`S0,M;'_`.>K
M?I_A0(-C_P#/5OT_PH`9&K;3\[?>/IZT`5Q=QF5T\V1<9Y(&#CKB@8T7T94L
M&EXQ\NT9;/3%`6+,+_:(Q)'*VT^PH$2;'_YZM^G^%`!L?_GJWZ?X4`&Q_P#G
MJWZ?X4`,B5O*3YV^Z/2@")+B.6<PQR,6`SE<8H&6-C_\]6_3_"@0;'_YZM^G
M^%`!L?\`YZM^G^%`!L?_`)ZM^G^%`!L?_GJWZ?X4`1Q*WDH=[?='I0!%;W23
MLP61P5_O`#B@8ZVF%RI>*1\`XY`H$3['_P">K?I_A0`;'_YZM^G^%`!L?_GJ
MWZ?X4`,B5O*3YV^Z/2@"'[5'YKIYK?NUW%N,4#&B]0Q,^Z7@CY<#//2@+$\+
M-+'NS*OLZ@&@1)L?_GJWZ?X4`&Q_^>K?I_A0`;'_`.>K?I_A0`R)6\I/G;[H
M]*`*RWD;,_[R0!06R0,,/:@=A!>@JS!;D@'D!!Q0%A#?H%5MTW/.W:,X]:`L
M7`&(!$K8/T_PH$.V/_SU;]/\*`#8_P#SU;]/\*`(XE(A0^:P&T>E`$5M=)<,
M0DDF5YY`&1ZT##[2GVCR?-?=G&<#&?2@!L-Y'(2#,Z<<;P!D>M`$EQ.MNBLT
MLAR<`*`2:!!YR?9_/\]]F,YVC_"@"+[;'Y/F;Y,9V[<#=F@=BQ$1-&'CF<J>
MG`_PH$2;'_YZM^G^%`#"K><OSM]T^GM0!'<3+;(#)+)ST``)H`5I%6#SC.^S
M&<X'^%`$)O8UB$A>3YFV[0!D'O0.Q-%*DO\`JYR3C.WC-`AGVI/M/D^8^[IG
M`QGTH&$URD$BH\C[CR<`<#U-`""[C^T>2)'W;L9P,9]*`+6Q_P#GJWZ?X4"#
M8_\`SU;]/\*`#8__`#U;]/\`"@`B_P!4G^Z*`)*`"@",?ZYO]T?UH`IZC;RR
ME'A&6P5/..#0-$-U93%W\E0R&,(.<8P1_A0%QOV&9Q<_*%=MNTGOZT!<<EG(
M4B#Q_+YA9E8C@4!<EAMG.E_9W^5\'O[T!U)+5;H$"98U11CY>IH`NT""@".+
M[O\`P)OYT`9L=K<0R*ZJK+%N*<_>S0,6*&Y,<@DA'F2?>9V^\/3CI0!;LHGA
MME20C/H.WM0(M4`%`!0!'%_JD_W10!5BMC'J#.B*L?EX&/6@9>H$%`!0`4`%
M`$</^I3_`'10!GK:W$CRF1U02+M)'.[G_#B@9+IEO)!&XE`&YL@4`R_0(*`"
M@".+_5)_NB@"H]L?M3E(UV&`K[$YH&5X[&41,61"Q*G86/04!<NV$+P6JHYR
M?3TH$RU0`4`%`$<7^J3_`'10!F?9KB=Y3-%M++A6W#"CTQ0,5;6X6TFC48\P
MC:N[.WUH`?=V3LZF%1M$>P<XV\]:`N:"`J@!.X@=?6@0^@`H`A4;K95]4Q^E
M`%"&"YA/F;$9HX_+10>O/6@8@L)FN"7VA"YDSG]*`N$5G<?Q>6NV/8-WS9YS
MF@+CS8/$B&%B[(V[:QP#]/2@+C3:S_9/L@5<%,F3/?=G%`""UN`WG[5,OF;]
MN?:@"[9PFWM4B8@LO7'UH$6:`(S_`*Y?]T_TH`J7]O)(T3Q`$IG@G&<T#1#+
M;7#VJVH5=JJ#NSU/I0`W['<9$RHOF%F8J3P,T`2)IS-L$L@`4#&P<_G0%Q!9
MS+<$_*8UD,H.>2?2@+C)K:ZN'+[54R)L89^[S_\`6H`D2TE6Z!^3REE+AL\\
M]J`-.@04`%`$<7^J3_=%`$E`!0!!L5YFW*#\J]1]:`*TDBQ73))&FSR]RG'/
M':@9&MU%%'^^A&\1AVVJ,<G_`.O0!)]KMLN#$0J#D[.*``W5N(U;RB<DC&WD
M$>M`$CR0+:&X2-2H&1\M`#+9I9'7S;:-4(R"O:@"WY4?]Q?RH$'E1_W%_*@!
MD<4>T_(OWCV]Z`*$5WOD`6W0K)GR\=21ZT#$^TLJR*\,.X,J[A]P9]?I0!:L
M9([F'S/*0,#@X%`%GRH_[B_E0(/*C_N+^5`!Y4?]Q?RH`9%%'Y2?(OW1VH`J
MV\T<UVT2QIL"Y!QUYH&7?*C_`+B_E0(/*C_N+^5`!Y4?]Q?RH`/*C_N+^5`!
MY4?]Q?RH`CBBC\E/W:D[1VH`J1RR,\L9MX3*@R`.]`R6R=9U??''F-L94?*?
MI0!:\J/^XOY4"#RH_P"XOY4`'E1_W%_*@!D44?E)\B_=':@"B9I8Y&6:*!EC
M7<WECIZ=:!DMG*LY99(HPP"G@=F&:`+GE1_W%_*@0>5'_<7\J`#RH_[B_E0`
M>5'_`'%_*@!D44?E)\B_=':@"FMTCSNJPJR*F1M7EN<<4#$2=W@9Q#$&60J=
MW`4>]`%FT*SVZR-"BD]L4`3^5'_<7\J!!Y4?]Q?RH`/*C_N+^5`$:K&L`8HO
M"YZ4`5;.<32!)847<F]<#MF@8PW:"Y*M"GEAS'NQSF@`BNLM^\ME;*;U$:Y.
M,XH`=)=Q,J+;QHTCMMVLN,?6@!_VB/\`L\W0A7(_AQWSB@"'[0_^J\B'[1OV
M=/EZ4`7+4QW%NLGE*,]L4")O*C_N+^5`##%'YR_(OW3V^E`%:\D6#8D<49=\
MXW#CB@8CW,2V(N1$ISVQWH`A-TW$:0Q>=N93\O'%`$JWD`16EA*!@/F*Y6@!
M%NE-P!Y,?E&3RPV.<T`%W<)!-M6%"JJ&;([9QQ^=`"I<!KK888Q&9"@..<B@
M"]Y4?]Q?RH$'E1_W%_*@`\J/^XOY4`$7^J3_`'10!)0`4`0%@)FR#]T=!GUH
M`ANH([D+N+J5Z$*:!D=Q:)/(7#R)E=I`0]*`#[)$5E1F<B7'\!XQ0`1VL:"/
M#-N1MW^KQG]*`)$AC2T^S'>RX/.TT`-M[=(9/,:25V"X&X'Y10!;\P>C?]\F
M@0>8/1O^^30`R.0;3PWWC_"?6@"HMG&CEE>0==HVGY<T#".V5(O*6>4*#D8C
MQ_3F@"Q;JEO&(QO/<L5/)H$3>8/1O^^30`>8/1O^^30`>8/1O^^30!%&RM"J
MD-@KC[IH`A@M8()_-C$@XQC:U`RWY@]&_P"^30(/,'HW_?)H`/,'HW_?)H`/
M,'HW_?)H`/,'HW_?)H`9%(/*3AONC^$T`5!:(N[]Y,69=@)4G`S0,FM8_LZ;
M-[LO8>7C'Z4`6/,'HW_?)H$'F#T;_ODT`'F#T;_ODT`,BD'E)PWW1_":`(?(
M0K,K%R)CS\IXH&%K`EONP9&+8Y*GH.E`%GS!Z-_WR:!!Y@]&_P"^30`>8/1O
M^^30`>8/1O\`ODT`11LK0JI#8*X^Z:`(8+6""?S8Q(.,8VM0,;):H\;IO<!Y
M#(?D-`%F$^6@5BS8[[,4")/,'HW_`'R:`#S!Z-_WR:`#S!Z-_P!\F@"*-E:%
M5(;!7'W30!6CM$B!,<LRL!M!V]!G/I0,46D8F\PM*1NW;=K=:`$6RA'#/,WR
M[1E2/E].E`7'R6L!15C#1%6W`JIZT`--HGDB'?)Y6W;MVGKG.:`$%F@3`DEW
M[M^_:U`%JW"00K$F_`]5-`B3S!Z-_P!\F@!AD'G+PWW3_"?:@"&Z@2YVDM(K
M+G!"F@9&]JC1>47DV!0H&T\'UH`1K1-H'F2!PQ;=M/.>M`#TM+=6#,CL0`!N
M!.*`&BTC$YE#2#YBV-IX-`#6LT<J6EE)(PWRGYAG-`7'BVC%QYN^7&XOMVG&
M:`+GF#T;_ODT"#S!Z-_WR:`#S!Z-_P!\F@`B_P!4G^Z*`)*`"@",?ZYO]T?U
MH`HW4[6UT7+$H\9VC/`84#(C=S6RF+ABD8;+9)))'^-`#S?RJ)FVQE8\>N<F
M@+"B]G:.,"-5D9BI#`@'Z4!8D:[9M+-RHVOC\N<4`,M#^^3_`$MI2R9*GG_]
M5`&E0(*`(XON_P#`F_G0!D0W$IF4O,5$FX,O79B@8HDE$<D8N';$B\[N2I]#
MZT`7=-D>2US)DL"1D]Z`9=H$%`!0!'%_JD_W10!1MVG_`+19)W!_=Y"KT'(H
M&:5`@H`*`"@`H`BC_P"/=>WRT`94=T;=I#YS2H5W+ELYYQ^%`RQI4YEBDWN6
M8-GGT_SF@&:5`@H`*`(XO]4G^Z*`*"B9[UXYI"`8LCRSC'/\Z!E=6E$`D$TH
M6:4(NYLD+ZT`7M.=Y+?YSNPQ`)[B@&7:!!0`4`1Q?ZI/]T4`9D9E\Z4+<N55
M2'=QP&SV%`Q(S*8'S<2JK']V7;!;\>U`$;7,KHI6=AMAW>F3NQ2`UXF+Q(S#
M#$`D4Q$M`!0!`#BV!'4)_2@"AI\[^:`\I96BW$L>AW8H&R,W<WVMRK%@)"@7
MMB@!8KJ5&R9U.Z+>2_(!SC'%`#I+N:98D8-`&?!8=Q[4`/\`M3_V1YN[$FWK
MW/.,T!U(1-(6^S^>VWS,>9GG&*`+^G2-+91NYRQSD_C0)EN@",_ZY?\`=/\`
M2@"EJ,LBO#&CE5<G++UXH&ADMVXTQ75@)2HSZ_6@.I`9I"1#YSA1)(N_=R<#
MCF@"2._F'EC"RD@;E53N']*`L"7,ANP2Y_UIC\OL!0`7MQ(MP_ER85%#C'0G
M<!S0""*>4W>6D8YG,?E]@*`->@04`%`$<7^J3_=%`$E`!0!!\WG-M('RKU'U
MH`8ZI,=CM$Y7G&WI^M`"/!'<X=O*D]#M_P#KT#'?9AAQMCP_WOD^]^M`A%M5
M3&Q8UP<CY>_YT`/6(I'L41JOILX_G0!%;I$I/V=H<]]B_P#UZ!EC$O\`>3_O
MG_Z]`@Q+_>3_`+Y_^O0`R,2[3\R?>/\`#[_6@"%8XC,VUH3*?O#;S_.@8GE0
M+$Z[H!&#\PV]#^=`$L/^K`ADB*#@;5X_G0(EQ+_>3_OG_P"O0`8E_O)_WS_]
M>@`Q+_>3_OG_`.O0`R(2^4GS)]T?P_\`UZ`&!5^T$AHO-QS\O./SH`FQ+_>3
M_OG_`.O0`8E_O)_WS_\`7H`,2_WD_P"^?_KT`&)?[R?]\_\`UZ`#$O\`>3_O
MG_Z]`#(A+Y2?,GW1_#_]>@"*W2)2QMWAS_%L7_Z]`QT"JH80-%C/.U>_YT")
ML2_WD_[Y_P#KT`&)?[R?]\__`%Z`#$O]Y/\`OG_Z]`#(A+Y2?,GW1_#_`/7H
M`844S$EXO,*X/R\X_.@!F(F@V^9`8AQTX'ZT#)8E*Q@1-'L[;5X_G0(DQ+_>
M3_OG_P"O0`8E_O)_WS_]>@`Q+_>3_OG_`.O0`R(2^4GS)]T?P_\`UZ`*Z6UL
M2RIY#'N`/_KT#&B.U6,_/;;6/X?SH`<4MG5-SVY4<+\O_P!>@"WB7^\G_?/_
M`->@08E_O)_WS_\`7H`,2_WD_P"^?_KT`,B$OE)\R?='\/\`]>@"!(86#I'Y
M+9^\%7_Z]`QPCB6?(:$38_N\_P`Z`"!(E9O(:'=GG:O_`->@!TZJ8\7#Q;/]
MM?\`Z]`AOD)M#_N<!<;MG&/SH&-V6_V;;OM_)SZ?+G\Z`)XPRQ@1M'L[;5X_
MG0(?B7^\G_?/_P!>@!A$OG+\R?=/\/T]Z`&7"(Z?Z0T6T'/SK_\`7H`:;=,%
MSY6W;MSMXQ^=`QI2#[.%+V_E9XX^7/YT`6%5P!L,8'LG_P!>@1#Y<?GD[H?.
M(_N\_P`Z!C6@A4HK>2I'W0R__7H`>$C^T;@\/G?[OS?SH`GQ+_>3_OG_`.O0
M(,2_WD_[Y_\`KT`&)?[R?]\__7H`(O\`5)_NB@"2@`H`C'^N;_=']:`*&H*\
M4HFB4DR*8SC]*!HKW(FMV,<9D`$:A=N<9R/_`*]`#MUR!<.&D)0+M&>.>M`"
MI]IDBA1I)!F0C<,YQCO0!,GFS:2<Y,I4_4\T!U&V2H9D,=LT>U,%R,<_UH!F
MI0(*`(XON_\``F_G0!BQI<+,/+C)F7=O)XW9I%!$CB*1)4EP)06*\F@#3T\N
M;9?,ZY..,9%,3+=`@H`*`(XO]4G^Z*`*-O!Y.I,!O(\K[SG.3D4#Z&E0(*`"
M@`H`*`(H_P#CW7O\M`&2@F\V0VL#)E<8;C;SVH&6M)5DCD5D*C?QDT`S1H$%
M`!0!'%_JD_W10!GM$D5Y+N$CH8"S9)YYZ4#*R@,I?RV'[Q"T8!X4<?C2&:&F
MJR6YW#:"Q(&,8%,3+M`@H`*`(XO]4G^Z*`,8QF6240(T>%*J,?>YYYI%#XMP
MM)B(LDX"DIC-,0MW`8758T+*(M@^7.3F@#6C&(U&W;QT]*!#Z`"@"``_9@!U
MV8'Y4`9MCF%_,:-D6./:W'5LT#&"*5KQL(RN9"P8C^&@!(HF;[D4F4C"D#Y3
MNSZTADTL5RD<1N<RQI("0.2![^M,0F'&E_9BK&4KN"X[;J`ZD>S_`);>4WD>
M;NV8]J0&CIZM'91(PP<=#]:8,MT"(S_KE_W3_2@"AJ@.^%MA>,9W8&:!HBGW
MG3%@`8R!`QX[4`1%#Q*8V,+22$+CID<<4ADL-O=`)Y(:(X&YF;@\>E,0U8W6
M]Y0B02ER^/X*`&W8>>9G6-B)$58V([Y'Y=Z`'QQ-]MP8V\P3ER^.-M`&S0(*
M`"@".+_5)_NB@"2@`H`@*@S-DD?*.AQZT`1>;$)VB.\%5W9+'!%`P2>!XPQD
M*9&<-)@@?G0!('A+;5F!8=M]`A"T(`)FP#T._K0`KM&L1E+-L`SD,:`((+B&
M9]@$R$C(W$C</;F@9;\L>K?]]&@0>6/5O^^C0`R.,;3RWWC_`!'UH`KQW$,D
MWE+YH/."6.#C\:!@+J`HS#S6`;8,,?F/MS0!-"R31[AY@]B3D4")?+'JW_?1
MH`/+'JW_`'T:`#RQZM_WT:`&11CRDY;[H_B-`$,-Q!-.8XW=B!G.XXH&6?+'
MJW_?1H$'ECU;_OHT`'ECU;_OHT`'ECU;_OHT`'ECU;_OHT`1Q1CR4.6^Z/XS
M0!##/%*[)B:,H,G>2./SH&/M9(KE"\?F8!QRQH$3^6/5O^^C0`>6/5O^^C0`
M>6/5O^^C0`R*,>4G+?='\1H`K?:HP^QXYT.TMEF[?G0,D@FBGW;?,4KC(8D=
M>E`%CRQZM_WT:!!Y8]6_[Z-`!Y8]6_[Z-`!Y8]6_[Z-`#(HQY2<M]T?Q&@"$
MW$`E="SYC7<3N.*!D9NH0N2LP)(`4DY.?QH`0WMLJJ1YI!&[@G@=/6@+%Q45
ME#`L0>1\QH$.\L>K?]]&@`\L>K?]]&@".-%$*DEON_WC0!!;SPW+;$$H.-PW
M,>1T]:!B_:H/M'E9DX.-V3C=Z4`-2[MV.&:2/`R"Q(R*`))I8841LR/O.%VN
M3G]:`%\Z'[-]HR^S']XT`0_:X?+W;9L[MNW)W?SH`LP&.:(2(6VG_:-`B3RQ
MZM_WT:`&&,><O+?=/\1]J`$N'CMXC(Y?`_VCS0!7^U1[E41S,64,`K>OXT#)
M+F6*W"A_-8MT56.?YT`1->6ZE.92"`=P8X7Z\T!8GCD@D#;)2VWK\YXH$16\
M\-RVQ!*#C<-S'D=/6@8GVJ#SS%^]R"5W;CMS^=`"V]Q#<N53S00,_,QY'YT`
M6_+'JW_?1H$'ECU;_OHT`$7^J3_=%`$E`!0!!O5)FW,!\J]3]:`*M_$9BK0R
M(&P5;)[&@:(+FU+.YADBV&,)@MC&"/\`"@!?LA9+A6DC!DV[#N]*`$2V.(UE
M>-E$A<C?T%`$R0#^S?LSNH;!_B]\B@!;4S)(/.FAV*N`$/6@"[YL?]]?SH$'
MFQ_WU_.@!D<L>T_.OWCW]Z`,X6/S*OVE!&F<$'YN:!W&K9L$9?-CPLFX`G@_
MX4!<O6:B&`(\JDY['@>U`%CS8_[Z_G0(/-C_`+Z_G0`>;'_?7\Z`&12Q^4GS
MK]T=Z`*\:*M^TH:,1^7M&#0,M^;'_?7\Z!!YL?\`?7\Z`#S8_P"^OYT`'FQ_
MWU_.@`\V/^^OYT`1Q2Q^2@\Q0=H[T`41:M([F6XC7<,'RS][GO0,FT^/[,KK
M)(@W-D#(H!ESS8_[Z_G0(/-C_OK^=`!YL?\`?7\Z`&12Q^4GSK]T=Z`*C1"0
MW)DDC!D^53GH*!BV,0A+M*\>XA5X;L!B@&7?-C_OK^=`@\V/^^OYT`'FQ_WU
M_.@`\V/^^OYT`1QR1B%1YB@[?6@#/-D-[KYZE&3&XL,YSF@=QHM7$9`EAQN!
MV;N#B@`-F0L:K-$V$QR_W3G.10%S322-$4-*IP,9SUH$/\V/^^OYT`'FQ_WU
M_.@")7C-NJ;U&5QU]J`*4,,D7[P2PL\:;%P>#SWH&(+3,Y+S1%"YD^4\YH`(
M[9QC=-"N$V`#G(SGO0`]K1(@AMI5WHVX[VZT`,,#BT^RB6+RRN2^>^<T`'V=
M]WG>=%YV[?C/R]*`+EH$M[=8C*I([YH`G\V/^^OYT"&&6/SE^=?NGO\`2@"K
M?PK<H-LZY4?*N1@F@:(&M2ZQJTD/"@%]WS+CTH`DF6::59-\(V%@HSU!XH`B
M>Q.W8D\6U@`Q)]*`N3_987D\V6=2W\.T``?XT`1PPR0_,)(2ZQ^6HSP1G/-`
M"?92[D22Q>679N#SDCI0!)9P^1+YDLL7">6-IH`O^;'_`'U_.@0>;'_?7\Z`
M"+_5)_NB@"2@`H`C'^N;_=']:`*LMRUO<LKE3&8RR?4=J!C([Y8XOWH8N$#M
M@>I_^O0%B3^T(@7RDF$')V\4!81KZ,1A@CG+%,`<@T!8>UVGV$W*J2N.`?RH
M$-M9+HR#SD38R[@5_A]J!EV@04`1Q?=_X$W\Z`,Y=0E+[MH,;AM@`YXH'81+
MR?R\%E,I=5"E,;<T!8N64QN(=SXW!BIQ0(M4`%`!0!'%_JD_W10!4M[J66]:
M)X_+4)D*>M`R_0(*`"@`H`*`(H>(4)_NB@#/^W2.;EHQD*H\M<?K0.Q9L)7E
MC8O(&8'!`&,4`RY0(*`"@".+_5)_NB@"BU[*L\N]-J+&64'J><4#L1B^F:)A
MA?-^7&P$\'GI0%B[92-+`':02$]PN*!%F@`H`*`(XO\`5)_NB@#/>]G@>42(
MG"[E"]N<#-`[`MU<26TDBR0CRS\WRF@!CWMQ&J!VC#%=Y+`^O3B@+&JIR`>/
MPH$.H`*`(5.VW5O1,_I0!4LKN664+,%&]-ZX^N*!C3J#K=$,H\H.8_?-`6$M
M[RX9L/&)-R[U"\$#.*`L.DU`R+&MM_K&;:0P^[0%A_VQO[--SM&\=NV<XH"Q
M"+R?_4X7SO,VY[=*`L7;.8W%LDI&"W7%`BQ0!&?]<O\`NG^E`%:^N7A,:1!=
M[YY;IQ0-#7O2NGBX`!8CIVS0%B`WUQ@1*$\X,P8]N*`L3)?A8T>:-D5@,,.1
M0%A!?2&Z`PODF3RQZYH"PE[>O#.50`A%#-GOSC^M`6!+R9KH#">29"@]>.]`
M6-*@04`%`$<7^J3_`'10!)0`4`0EBLS84GY5Z?C0!!=V_P!J50R2#:>HQ_C0
M,9<62W#EB)58C!P1B@`^Q)B4,KE9,9Z<8H"X1V21[-JR91MW;F@+CXH/+M/L
MYC=EP1GC_&@!+>U$#[P)6(&T;B.!0!:WO_SR;]/\:!!O?_GDWZ?XT`,C9MI^
M1OO'T]:`*XLT61GVRY.<+N&%SUQ0,:MD@4@B8LQ!W$C<,=*`N6($$$8C1'QZ
MDC)H$2[W_P">3?I_C0`;W_YY-^G^-`!O?_GDWZ?XT`,B9O*3Y&^Z/2@"+RB+
MLW&Q\E=N./\`&@98WO\`\\F_3_&@0;W_`.>3?I_C0`;W_P">3?I_C0`;W_YY
M-^G^-`!O?_GDWZ?XT`1*=\"JT;$%<'I0!7%C&KNPBD`<8VJ0,?K0.Y-;PBW#
M;5<ECDLQ&30(GWO_`,\F_3_&@`WO_P`\F_3_`!H`-[_\\F_3_&@!D3-Y2?(W
MW1Z4`0R0"69I&C?#1^61D>OUH&,6R58R@,V6(.[(R,=*`)K>,6\0C1'P.Y(Y
MH$3;W_YY-^G^-`!O?_GDWZ?XT`&]_P#GDWZ?XT`,B9O*3Y&^Z/2@"K'9E#)N
M:5A)G<..:!A]B3RG3$I#$%B2,MCM0%R2>U6=@[+(IVX.TCD>E`$X+*`%B<`?
M3_&@0[>__/)OT_QH`-[_`//)OT_QH`BC),*@HQ&WVH`KI9A%8)YRDC`.X?*,
MYXH'<<ME&LOF%9#SG!(QGUH`:MC&,Y25AMP`S#@>E`7)9;:.1$18VCVG<I3`
MP:`(C:*4";9?*"[=NX8ZYSUH`462"/;B;=G=OR,YH"Y8A3R(Q''$VT>XH$2;
MW_YY-^G^-`#"S><OR-]T^GM0!%<6XN0NY74K]TJ10,C:S#+L/G>7MV!<CCWH
M`/L2L@4^;N4D[P5R2>M`7'QV\:.&6W)(``)P<?K0`S[(GG&4+*K%B<9&`?6@
M!&L@VW?YI(&&)(^89SS0%QXM$$_G;),[MVW(QN]:`+6]_P#GDWZ?XT"#>_\`
MSR;]/\:`#>__`#R;]/\`&@`B_P!4G^Z*`)*`"@",?ZYO]T?UH`H7DIMKHRY.
MV2,K]"*!D;W4MHIBPI,<8;GJ3D9_F:`'&_F'G-LCVQX['.30%APOIF2,*D>]
MI"GM0%B1KEWTHSJ-KD=NW.*`ZD5DRB5`EU)*67+*>1_]:@&:E`@H`CB^[_P)
MOYT`8XFE\POYA#L)-RD\+CI2*'V9D\J=8Y!O`!+Y)&,?SIB+FEDFPB).3S_,
MT`R[0(*`"@".+_5)_NB@"A;><-399Y-Q\K/'0<B@?0TZ!!0`4`%`!0!%#_J4
M_P!P4`9L).9<7+^5MY<MR3GJ/PH&6-,9S$Y+$J6^0,V2!0#+]`@H`*`(XO\`
M5)_NB@"@JN;]TGDW!H<Y'``S0,KI&WV-I!(R"60`;FZ#-`%[36#V@(!`R<Y.
M:`9=H$%`!0!'%_JD_P!T4`9#-)&T[0RO($7#%CU.>WTH&-4@VLQ8N2I&`),@
MDT@%G$EL$C>1\"/<</CG/ZT`;,9S&IYZ=^M,0^@`H`@4D6JD=0F?TH`SM/F*
MR@O*61H][%FZ'.*!L9]HE^V%ED9CYA0)NXQ]*`$BG:+D7!.Z,,2?F^;/2@"6
M6>>1(EF5H5:0`L&QG_"@!3=L-)R9,3;>.>2-V,T!U(1(Q_<>:_D^;C?NYQCI
M0!H::S26<;N26.<D_6@&7*!$9_UR_P"Z?Z4`4=3D8-#&KE%;.2&QTH&B.6Z<
M:8A#XF*C//./6@.I"9&(6(RL(A)(`^[J`..:0$L5Y/A57]\<#<@4@C\:86$2
M>0WV6D;=YI4H3P%H`2]N',Y:.7Y50-'M/!.['X]Z`0L<LAO03(VXRE#'GC%`
M&Q0(*`"@".+_`%2?[HH`DH`*`(6;;*Q(/*CH,^M`".8W`#*6P<\QDT`)(D+G
M,D(<^K1YH`3;#@CR?O=?DZT`*%A3&(L8.1B/I0`Y3&B[54A?01F@!(Q%'G8F
MW/I&10`_S!Z-_P!\F@`\P>C?]\F@!B.`.C=3_"?6@`'E*Y=8R&;J?+.30`BB
M)`0L9"GJ!&>:`'(8XUVHI51V"&@!WF#T;_ODT`'F#T;_`+Y-`!Y@]&_[Y-`#
M(W"HH(;(']TT`&4W;]IWXQGRSF@!_F#T;_ODT`'F#T;_`+Y-`!Y@]&_[Y-`!
MY@]&_P"^30`>8/1O^^30`R-@(E5E;I@C::`&>3;?\^Z_]^O_`*U`#HEABSY<
M>W/7;&10!)Y@]&_[Y-`!Y@]&_P"^30`>8/1O^^30`R-PJ*"&R!_=-``3'NWE
M3NQC.P]*`$Q%Y?E^7\OIY9Q0`Y61%"HK!1V"&@!WF#T;_ODT`'F#T;_ODT`'
MF#T;_ODT`,C<*B@AL@?W30`Q8K=3E80I_P!F+_ZU`"A80FT0X7KC90`Y_*<@
MLF2.F8S0`_S!Z-_WR:`#S!Z-_P!\F@`\P>C?]\F@!D;A44$-D#^Z:`&[(,$>
M2,'J/+Z_I0`H6$-O6/#>OEG-``BPQDE(R,^D9H`60QNN&0LOH8R:`&[8<Y\G
MMC[G:@!=D.SR_)^3TV<4`/#*HPH8`=@AH`7S!Z-_WR:`&%QYH.&QM/\`"?:@
M`E\N1=LB;AZ&,F@!NV'_`)Y=5Q]SMZ4`+L@V;/*&P=O+XH`>&5>@8?\``#0`
MS;#O+^6=Q[^6<T`)LM^/W(^7I^ZZ?I0`[$6_S/+^;U\LYH`?Y@]&_P"^30`>
M8/1O^^30`>8/1O\`ODT`$0Q$@/4**`)*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
A@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`

#End
