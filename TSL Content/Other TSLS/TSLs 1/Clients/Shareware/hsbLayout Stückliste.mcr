#Version 7
#BeginDescription
Version 1.0 TH: 24-4-2004
TH: 24-4-2004
   Zonensteuerung ergänzt
TH: 24-4-2004   translated
KR: 29-8-2003: second sample of BOM in PS layout
Dimension style used can be set in Hsb_Settings -> dimension -> TSL
Since currently the textsize cannot be determined from the style, it need to be hardcoded inside the script: see line 2 and 3.
KR: 15-9-2003: modified to use beams
KR: 23-9-2003: modified to use beams and all sheetings + sort on posnum + added color prop + added material
AP: 24-3-2004: Add filter function for beams,sheet. Size is now controlled by one setting. Add angles.
AP:  9-4-2004: Add Beamnames based on HsbID.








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
Unit(1,"mm"); // script uses mm

//double dCH = 1.7; // character height
//double dCW = 2; // character width


// modify the next 2 arrays, which hsbId should be translated into which code
String arHsbId[]={"18","10003","10002","140","4","32","80","105","78","84","95","99","85","96","79","94","83","77","70","74","73","68","69","12","66","67","214","86","88","90"};
String arCode[]={T("Stud"),T("Vent"),T("Vent"),T("Vent"),T("Top Plate"),T("Bottom Plate"),T("Cripple"),T("Cripple"),T("Header"),T("Header"),T("Jack"),T("Jack"),T("Jack"),T("Jack"),T("Cripple"),T("Cill"),T("Cill"),T("Header"),T("Header"),T("Cripple"),T("Cripple"),T("Jack"),T("Jack"),T("Bridging"),T("Jack"),T("Jack"),T("Jack"),T("Transon"),T("Jack"),T("Jack")};
String arSortId[]={"7","30","30","30","2",   "1","4","5","3","5","5","5","5","5","4","6","6","3","3","4","4","5","5","8","5","5","5","6","5","5"};
String strAlfabet = "ABCDEFGHJKLMNOPQRSTUVWXYZ";
//////////////////////////////////////////////////////////////////////////////////////

PropDouble propDCH(2,1.7,T("character size"));
//PropDouble propDCW(3,2,"character width");
//String sSheet[]={T("Yes"),T("No")};

PropString propHeader(1,T(""),T("Table header"));
String sTile[]={T("Yes"),T("No")};
PropString propTile(5,sTile,T("Show tilelath"),0);
String sTimber[]={T("Yes"),T("No")};
PropString propTimber(6,sTimber,T("Show timber"),0);
String sAngle[]={T("Yes"),T("No")};
PropString propAngle(7,sAngle,T("Show angles"),0);
String arTranslateId[]={T("Yes"),T("No")};
PropString strTranslateId(8,arTranslateId,T("Translate hsbId"));

int nArZone[] = {5,4,3,2,1,0,-1,-2,-3,-4,-5};
PropInt nZone(0,nArZone,T("Zone"),0);
PropInt nColor (1,8,T("Header Color"));
PropInt nColorIndex(2,11,T("Color"));
//PropInt propTextHeight(8,10,"Text height




double DCH =propDCH;//10;
double DCW =propDCH;//10;

if (_bOnInsert) {
    _Pt0 = getPoint(T("Select upper left point of rectangle")); // select point
  Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
   showDialog();
  _Viewport.append(vp);
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

if (nColor > 255 || nColor < 0) nColor.set(93);
if (nColorIndex > 255 || nColorIndex < 0) nColorIndex.set(12);

Display dp(nColor); // use color of entity for frame
dp.textHeight(U(DCH ));
//dp.dimStyle("ISO-25"); // dimstyle was adjusted for display in paper space, sets textHeight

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

/////////////////////////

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
{ // beams
  Beam arBeam[0]; 
  arBeam  = el.beam();
  for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bNew = TRUE;
    Beam bm = arBeam[i];
    for (int l=0; l<nNum; l++) {
      //String strTim = String(bm.material());

	String strTim = bm.name("hsbId");
      if (strTranslateId==arTranslateId[0]) { // yes translate the id
        strTim = arCode[ arHsbId.find(strTim,0) ];
      }
	else if (strTim=="") {strTim = "---";
	

}

     // if (strTim=="") strTim = "Timber";
      if ( (String(int(bm.dH()))==arH[l])
           && (bm.posnum()==arPos[l])
           && (String(int(bm.dW()))==arW[l])
           && (String(int(bm.solidLength()))==arL[l])
           && (String(strTim)==arM[l])
		&&(String(bm.strCutN())==arCN[l])
		&&(String(bm.strCutP())==arCP[l])
           ) {
        bNew = FALSE;
        arCount[l]++;
        break; // out of inner for loop, we have found the equal one
      }
    }
	if (propTimber==T("Yes")){
    if (bNew) { // a new item for the list is found
      String strTim = bm.name("hsbId");
      if (strTranslateId==arTranslateId[0]) { // yes translate the id
        strTim = arCode[ arHsbId.find(strTim,0) ];
      }
	else if (bm.name("name")!="") 
		strTim = bm.name("name");		
	else
		strTim = T("Timber");



      arCount.append(1);
      arW.append(String(int(bm.dW())));
      arL.append(String(int(bm.solidLength())));
      arPos.append(bm.posnum());
      arH.append(String(int(bm.dH())));
      arM.append(strTim);
	arCN.append(bm.strCutN());
	arCP.append(bm.strCutP());
      nNum++;
    }
}
  }
}

{ // sheeting
  Sheet arBeam[0]; 
  arBeam  = el.sheet(nZone);
  for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bNew = TRUE;
    Sheet bm = arBeam[i];
    for (int l=0; l<nNum; l++) {
      if ( (String(int(bm.solidLength()))==arH[l])	&& (bm.posnum()==arPos[l])
           	&& (String(int(bm.solidWidth()))==arW[l])    && (String(bm.material())==arM[l])
		&&(String(int(bm.dH()))==arH[l])
          ) {
        	bNew = FALSE;
       	 arCount[l]++;
       	 break; // out of inner for loop, we have found the equal one
      }
    }

if (nZone!=0 &&String(bm.material())!=T("TENGEL")&&String(bm.material())!=T("PANLAT")){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      arW.append(String(int(bm.solidWidth())));
	 arL.append(String(int(bm.solidLength())));
      arPos.append(bm.posnum());
      arH.append(String(int(bm.dH())));

      arM.append(String(bm.material()));
	arCN.append("");
	arCP.append("");
     nNum++;
    }
 }//nZone

//Tile check
if (propTile==T("Yes")&&String(bm.material())==T("TENGEL") ||String(bm.material())==T("PANLAT")){
    if (bNew) { // a new item for the list is found
      arCount.append(1);
      arW.append(String(int(bm.solidWidth())));
	 arL.append(String(int(bm.solidLength())));
      arPos.append(bm.posnum());
      arH.append(String(int(bm.dH())));

      arM.append(String(bm.material()));
	arCN.append("");
	arCP.append("");
     nNum++;
    }
  }// propsheet

}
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
String arL2[] = {T("Qty")};
String arL3[] = {T("Width")};
String arL4[] = {T("Height")};
String arL5[] = {T("Length")};
String arL0[] = {T("Description")};
String arL6[] = {T("CutN")};
String arL7[] = {T("CutP")};

for (int l=0; l<nNum; l++) {
  int nD = arPos[l];
  if (nD<0)  arL1.append("");
  else if (nD<10) arL1.append("00" + String(nD));
  else if (nD<100) arL1.append("0" + String(nD));
  else arL1.append(String(nD));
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
int nW0 = 0,nW1 = 0,nW2 = 0,nW3 = 0,nW4 = 0,nW5 = 0,nW6 = 0,nW7 = 0;
for (int l=0; l<nNum; l++) {
  if (nW0<arL0[l].length()) nW0 = arL0[l].length();
  if (nW1<arL1[l].length()) nW1 = arL1[l].length();
  if (nW2<arL2[l].length()) nW2 = arL2[l].length();
  if (nW3<arL3[l].length()) nW3 = arL3[l].length();
  if (nW4<arL4[l].length()) nW4 = arL4[l].length();
if (nW5<arL5[l].length()) nW5 = arL5[l].length();
if (propTimber==T("Yes")){
  
if (propAngle==T("Yes")){
  if (nW6<arL6[l].length()) nW6 = arL6[l].length();
  if (nW7<arL7[l].length()) nW7 = arL7[l].length();
}

}
}

//if (nW7>nW6) nW7=nW6;
//reportNotice(nW7);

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
int nWH = propHeader.length() + 2; // header width in number of characters
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5+ nW6+ nW7+16); // coloms width in number of characters

int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*DCW;
double dHT = 2*nNum*propDCH+ 4*DCH; // 4 is the height of the header
Point3d ptLL = _Pt0 - dHT*_YW;
Point3d ptUR = _Pt0 + dWT*_XW;
Point3d ptLR( ptUR.X(), ptLL.Y(), 0 );
Point3d ptUL( ptLL.X(), ptUR.Y(), 0 );
PLine plBorder(ptLL,ptLR,ptUR,ptUL);
plBorder.addVertex(ptLL);
dp.draw(plBorder);

// ------- Draw header -------------
Point3d ptL0 = ptUL; // start from upper left
Point3d pt = ptL0 + DCW*_XW - DCH*_YW; 	
pt.vis(); 
dp.color(nColor);
String sHeaderTxt = propHeader;
if (propHeader != "" && nZone !=0) sHeaderTxt  = propHeader  + " " +T("Zone") +" " + nZone;
dp.draw(sHeaderTxt  ,pt,_XW,_YW,1,-1);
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

if (propTimber==T("Yes")){
if (propAngle==T("Yes")){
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
if (propTimber==T("Yes")){
  
if (propAngle==T("Yes")){
  pt = pt + 2*DCW*_XW + nW5*DCW*_XW; 	pt.vis(); dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*DCW*_XW + nW6*DCW*_XW; 	pt.vis(); dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
}

}
}


















#End
#BeginThumbnail

#End
