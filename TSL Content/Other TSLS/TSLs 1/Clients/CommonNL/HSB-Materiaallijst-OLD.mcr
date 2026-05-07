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
* Revised: Anno Sportel 050728
* Change: Add check on tiles
*
* Revised: Anno Sportel 051026
* Change: Filter dummy beams
*
*/

Unit(1,"mm"); // script uses mm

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
PropString sDimLayout(7,_DimStyles,T("Dimension layout"),1);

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
Beam arBmTmp[] = el.beam();
for(int i=0;i<arBmTmp.length();i++){
	if( !arBmTmp[i].bIsDummy() ){
		arBm.append(arBmTmp[i]);
	}
}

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
      arL.append(String(int(bm.solidLength()+U(0.5))));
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
    if( sh.myZoneIndex() == 5 ){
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
    else{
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
  }


  if ( nDisplSh ){
    if( bElIsWall || !(sh.myZoneIndex() == 4 || sh.myZoneIndex() ==5) ){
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
    }
  }// display sheet?

  //Tile check
  if ( !bElIsWall && nDisplTile && (sh.myZoneIndex() == 4 || sh.myZoneIndex() == 5) ){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      if(sh.myZoneIndex() == 4){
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
  pt =pt+ 1*DCW*_XW ; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,1,-1); // right
  //pt = pt + 2*DCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left
  pt = pt + 2*DCW*_XW+ nW0*DCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW1*DCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*DCW*_XW + nW2*DCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW3*DCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW4*DCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,1,-1); 
  if (nDisplTimber){
    if (nDisplAngle){
      pt = pt + 2*DCW*_XW + nW5*DCW*_XW; 	pt.vis(); dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
      pt = pt + 2*DCW*_XW + nW6*DCW*_XW; 	pt.vis(); dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
    }
  }
}
































#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#DG*S(K)#DR+S)!/3E$5I!>5D]/5K%^A6B0T;C<V<ZX
MRL?G____Y_;_^<?*____________X/____________\!/4%!5DQ6JEY>JO_N
MRN[_________________________________________________________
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
M`P$``A$#$0`_`-'`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`
M]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8
M'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#
M`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`
M8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`
M#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0`8'H*`#`]!0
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
)H`*`"@`H`__9
`











#End
