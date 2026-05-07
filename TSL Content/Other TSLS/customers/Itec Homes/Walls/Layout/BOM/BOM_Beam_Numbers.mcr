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
//int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
//int nPrec = 3; // precision (only used for beam length, others depend on hsb_settings)

String arHsbIdExclude[]={};

String strAlfabet = "ABCDEFGHJKLMNOPQRSTUVWXYZ";

String arHsbId[0];
String arCode[0];
String arSortId[0];

PropString strDimStyle(0,"HSB-BOM","Dim style");
PropString propHeader(1,"Timber Cut List","Table header");
PropInt nColorIndex(2,7,"Header color");
String arTranslateId[]={"Yes","No"};PropString strTranslateId(3,arTranslateId,"Translate hsbId");
PropString All(6,T("Unknown"),T("All Other Beams"));
PropString BP(7,T("Bottom Plate"),T("Bottom Plate"));
PropString TP(8,T("Top Plate"),T("Top Plate"));
PropString DTP(9,T("Double Top"),T("Double Top Plate"));
String arTransSTUDL[]={"Stud","Grounds"};PropString StudL(10,arTransSTUDL,T("Studs on Left End of Panel"));
String arTransSTUDR[]={"Stud","Grounds"};PropString StudR(11,arTransSTUDR,T("Studs on Right End of Panel"));
PropString Stud(12,T("Stud"),T("Studs"));
PropString TrimStud(13,T("Trim Stud"),T("Trim Stud"));
PropString HDR(14,T("Lintel"),T("Header"));
PropString Jack(15,T("UnderStud"),T("Supporting Beam"));
PropString Sill(16,T("Header"),T("Window Rail"));
PropString HDRC(17,T("Top Jack"),T("Jack Over Ope"));
PropString HDRS(18,T("Header Sill"),T("Frame Rail"));
PropString SILLC(19,T("Bottom Jack"),T("Jacks under Ope"));
PropString BLOCKING(20,T("Blocking"),T("Blocking"));
PropString BLOCKINGUP(21,T("Blocking UP"),T("Blocking Up"));
PropString BLOCKINGDN(22,T("Blocking DN"),T("Blocking DN"));
PropString Ladder(23,T("Nogging"),T("Ladder on T-Junction"));
PropString Post(24,T("Post"),T("Post"));
PropString Strapping(25,T("Strapping"),T("Strapping"));
PropString ShST(26,T("Shear Stud"),T("Shear Stud"));
PropString ShSTF(27,T("Shear Filler"),T("Shear Filler"));
PropString Packer(28,T("Packer"),T("Packer"));
PropString TM(29,T("2x2 Block"),T("2x2 Block"));
PropString FM(30,T("2x4 Block"),T("2x4 BLock"));



arHsbId.append(""); arCode.append(All);arSortId.append("9"); //any timbers not picked up in the list below.
arHsbId.append("32"); arCode.append(BP);arSortId.append("1"); //BOTTOM PLATE
arHsbId.append("4"); arCode.append(TP);arSortId.append("1"); //TOP PLATE
arHsbId.append("75000"); arCode.append(DTP);arSortId.append("1"); //TOP PLATE
arHsbId.append("71"); arCode.append(HDR);arSortId.append("2");//HEADER
arHsbId.append("70"); arCode.append(HDR);arSortId.append("2");//HEADER
arHsbId.append("78"); arCode.append(HDR);arSortId.append("2");//HEADER
arHsbId.append("77"); arCode.append(HDR);arSortId.append("2");//HEADER
arHsbId.append("18"); arCode.append(StudL);arSortId.append("8");//END OF PANEL SIDE 1
arHsbId.append("24"); arCode.append(StudR);arSortId.append("8");//END OF PANEL SIDE 2
arHsbId.append("114"); arCode.append(Stud);arSortId.append("8");//STUDS IN PANEL
arHsbId.append("25"); arCode.append(Stud);arSortId.append("8");//STUDS under gable IN PANEL
arHsbId.append("26"); arCode.append(Stud);arSortId.append("8");//STUDS under gable IN PANEL
arHsbId.append("3"); arCode.append(TP);arSortId.append("1");//TOP PLATE ANGLED WALL SIDE1
arHsbId.append("5"); arCode.append(TP);arSortId.append("1");//TOP PLATE ANGLED WALL SIDE 2
arHsbId.append("94"); arCode.append(Sill);arSortId.append("3");//SILL
arHsbId.append("78008"); arCode.append(Sill);arSortId.append("3");//SILL
arHsbId.append("83"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("78009"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("86"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("87"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("73"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("74"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("79"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("80"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("95"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("96"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("97"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("98"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("99"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("102"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("130"); arCode.append(Post);arSortId.append("9");//Post
arHsbId.append("105"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("214"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("84"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("85"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("88"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("89"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("90"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("66"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("67"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("68"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("69"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("105"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("10002"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("10003"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("81"); arCode.append(TrimStud);arSortId.append("8");//KING STUD
arHsbId.append("75"); arCode.append(TrimStud);arSortId.append("8");//KING STUD
arHsbId.append("76"); arCode.append(TrimStud);arSortId.append("8");//KING STUD
arHsbId.append("82"); arCode.append(TrimStud);arSortId.append("8");//KING STUD
arHsbId.append("131"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("133"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("412"); arCode.append(BLOCKINGDN);arSortId.append("9");//Blocking Dn
arHsbId.append("413"); arCode.append(BLOCKINGUP);arSortId.append("9");//Blocking Up
arHsbId.append("12"); arCode.append(BLOCKING);arSortId.append("9");//BLOCKING
arHsbId.append("2023"); arCode.append(Ladder);arSortId.append("9");//Ladder
arHsbId.append("138"); arCode.append(Post);arSortId.append("9");//Post
arHsbId.append("3025"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("3026"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("111"); arCode.append(Strapping);arSortId.append("9");//Strapping
arHsbId.append("78000"); arCode.append(ShST);arSortId.append("8"); //Shear Stud
arHsbId.append("78005"); arCode.append(ShST);arSortId.append("8"); //Shear Stud
arHsbId.append("78001"); arCode.append(ShSTF);arSortId.append("8"); //Shear Stud Filler
arHsbId.append("78002"); arCode.append(Stud);arSortId.append("8"); //"L" stud
arHsbId.append("75001"); arCode.append(TM);arSortId.append("9"); //"L" stud
arHsbId.append("75002"); arCode.append(FM);arSortId.append("9"); //"L" stud
arHsbId.append("93"); arCode.append(Packer);arSortId.append("9"); //Strapping Block


///////////////////////////////////////////
//MK:29-1-05
///Here we areadding our header names to be shown in the BOM
String head6 = "Lintel 2x6";
String head8 = "Lintel 2x8";
String head10 = "Lintel 2x10";
String head12 = "Lintel 2x12";
String lvl10 = "Lintel LVL 2x10";
String lvl12 = "Lintel LVL 2x12";

//here we will link the hsbID to the name of the header
arHsbId.append("76000"); arCode.append(head6);arSortId.append("2"); //header
arHsbId.append("76001"); arCode.append(head8);arSortId.append("2"); //header
arHsbId.append("76002"); arCode.append(head10);arSortId.append("2"); //header
arHsbId.append("76003"); arCode.append(head12);arSortId.append("2"); //header
arHsbId.append("76004"); arCode.append(lvl10);arSortId.append("2"); //header
arHsbId.append("76005"); arCode.append(lvl12);arSortId.append("2"); //header

/////////////////////////////////////////


if (_bOnInsert) {
  showDialog();
   _Pt0 = getPoint("Select upper left point of rectangle"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(-1); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

double dCH = dp.textHeightForStyle("OK",strDimStyle); // character height
double dCW =  dp.textLengthForStyle("0>",strDimStyle)/2; // character width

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
String arSL[0];//shortest length
String arPos[0]; // posnum
String arH[0]; // height
String arM[0]; // hsbId
String arS[0]; // sortId
String arGrade[0]; // sortId
String arLabelList[0];//
int j;
Point3d test;
Point3d arPtOrg[0];
Point3d arPtOrgA[0];
Point3d arPtOrgB[0];
Point3d arPtDraw[0];
int intPtDraw = 0;
String arLabel[0];
String	arCN[0];
String  arCP[0];

// collect the items
// beams
{
  Beam arBeam[0]; 
  arBeam  = el.beam();
  for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bNew = TRUE;
    Beam bm = arBeam[i];

    String strTim = bm.name("hsbId");

    String strHsbIdOfBeamI = arBeam[i].name("hsbId");
//String strBCode = arBeam[i].beamCode().token(0);
    int nIndexInExcludelistOfId = arHsbIdExclude.find(strHsbIdOfBeamI);//when we use the int, then we arelooking to return a integner number 0, 1, 2 or-1.
  //in this particular sample we arelooking for a particular idin the exclusion list and then if the idof beam i(the current beam being seached) is not in the list, it will return a value -1. If it is in the list, it returns 0 and this makes the statement false and hence it will  continue.

  if (nIndexInExcludelistOfId >= 0 ) { //  found in list
      continue; // continue with the next beam, stop body loop for this beam i
    }

      String strPos = String(bm.posnum());
	if (strPos=="-1") strPos = "";
  if (strTranslateId==arTranslateId[0]) { // yes translate the id
        strTim = arCode[ arHsbId.find(strTim,0) ];
    
      }
      String strLength; strLength.formatUnit(bm.solidLength(),strDimStyle);
      String strWidth; strWidth.formatUnit(bm.dW(),strDimStyle);
      String strHeight; strHeight.formatUnit(bm.dH(),strDimStyle);

    for (int l=0; l<nNum; l++) {

      if ( (strHeight==arH[l])
           && (strPos==arPos[l])
           && (strWidth==arW[l])
           && (strLength==arL[l])
           && (String(strTim)==arM[l])
           ) {
        bNew = FALSE;
        arCount[l]++;
         j = l;
        break; // out of inner for loop, we have found the equal one
      }
    }
    if (bNew) { // a new item for the list is found

      String strPos = String(bm.posnum());
	if (strPos=="-1") strPos = "";

      String strTim = String(bm.name("hsbId"));
      if (strTranslateId==arTranslateId[0]) { // yes translate the id
        strTim = arCode[ arHsbId.find(strTim,0) ];
      }

      j = nNum;

      String strLength; strLength.formatUnit(bm.solidLength(),strDimStyle);
      String strWidth; strWidth.formatUnit(bm.dW(),strDimStyle);
      String strHeight; strHeight.formatUnit(bm.dH(),strDimStyle);
      arCount.append(1);
      arW.append(strWidth);
      arL.append(strLength);
      arPos.append(strPos);
      arH.append(strHeight);
      arM.append(strTim);
	arGrade.append(bm.name("Grade"));
	arCN.append(bm.strCutN());
	arCP.append(bm.strCutP());


 //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
  String sCutAngle = bm.strCutP() + ">";
  //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  String sAngle = sCutAngle.token(1,">");
  //Convert angle to double
  double dAngle = sAngle.atof();

  String sCutAngleN = bm.strCutN() + ">";
  //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  String sAngleN = sCutAngleN.token(1,">");
  //Convert angle to double
  double dAngleN = sAngleN.atof();

  // Calculate new length of beam
  double dBmLength = bm.solidLength() - abs( bm.dW()*tan(dAngle) )- abs( bm.dW()*tan(dAngleN) );
  // Convert to int.
  dBmLength = dBmLength + 0.5;
  dBmLength = (int)dBmLength;

    arSL.append(dBmLength);

	String strSId = arSortId[ arCode.find(strTim,0) ] ;
	arS.append(arSortId[ arCode.find(strTim,0) ] );
	
	String strLabel =  strAlfabet.getAt(j);
	if (j>24){
		strLabel = "A" + strAlfabet.getAt(j-25);
	}
      arLabelList.append(strLabel);

    arLabelList.append(strAlfabet.getAt(j));
      nNum++;
    }
    arPtOrg.append(bm.ptCen());
    arPtOrgA.append(bm.ptCen()+bm.dL()/4 *bm.vecX());
    arPtOrgB.append(bm.ptCen()-bm.dL()/4 *bm.vecX());
	
	String strLabel =  strAlfabet.getAt(j);
	if (j>24){
		strLabel = "A" + strAlfabet.getAt(j-25);
	}
 
    arLabel.append(strLabel);
  }
}


// here is the time to sort
// bubble sort on id
int nD;
String sD;
for (int b1=1; b1<nNum; b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arS[lb1]<arS[b2]) {
      sD = arPos[b2]; arPos[b2] = arPos[lb1];  arPos[lb1] = sD;
      nD = arCount[b2]; arCount[b2] = arCount[lb1];  arCount[lb1] = nD;
      sD = arW[b2]; arW[b2] = arW[lb1];  arW[lb1] = sD;
      sD = arH[b2]; arH[b2] = arH[lb1];  arH[lb1] = sD;
      sD = arL[b2]; arL[b2] = arL[lb1];  arL[lb1] = sD;
      sD = arSL[b2]; arSL[b2] = arSL[lb1];  arSL[lb1] = sD;
      sD = arM[b2]; arM[b2] = arM[lb1];  arM[lb1] = sD;
	sD = arS[b2]; arS[b2] = arS[lb1];  arS[lb1] = sD;
	sD = arGrade[b2]; arGrade[b2] = arGrade[lb1];  arGrade[lb1] = sD;
	sD = arLabelList[b2]; arLabelList[b2] = arLabelList[lb1];  arLabelList[lb1] = sD;
	sD = arCN[b2]; arCN[b2] = arCN[lb1];  arCN[lb1] = sD;
	sD = arCP[b2]; arCP[b2] = arCP[lb1];  arCP[lb1] = sD;
      lb1=b2;
    }
  }
}
if (nNum==0) dp.showInTslInst(FALSE);//this will turn off the TSL instanceif it does not find the id



// make lists to display
String arL0[] = {"HsbId"};
if (strTranslateId==arTranslateId[0]) { // yes translate the id
      arL0[0] = "No.";}
String arL1[] = {"Name."};
String arL2[] = {"W"};
String arL3[] = {"H"};
String arL4[] = {"L"};
String arL5[] = {"QTY"};
String arL6[] = {"CN"};
String arL7[] = {"CP"};
//String arL8[] = {"Grade"};

for (int l=0; l<nNum; l++) {

  arL1.append(arM[l]);
  arL5.append(String(arCount[l]));
  arL2.append(arW[l]);
  arL3.append(arH[l]);
  arL4.append(arL[l]);
  arL0.append(arPos[l]);
  arL6.append(arCN[l]);
  arL7.append(arCP[l]);
// arL8.append(arGrade[l]);
}
nNum++; // added the labels

// find out colomn widths
int nW0 = 0,nW1 = 0,nW2 = 0,nW3 = 0,nW4 = 0,nW5 = 0,nW6=0,nW7=0,nW8=0;
for (int l=0; l<nNum; l++) {
  if (nW0<arL0[l].length()) nW0 = arL0[l].length();
  if (nW1<arL1[l].length()) nW1 = arL1[l].length();
  if (nW2<arL2[l].length()) nW2 = arL2[l].length();
  if (nW3<arL3[l].length()) nW3 = arL3[l].length();
  if (nW4<arL4[l].length()) nW4 = arL4[l].length();
  if (nW5<arL5[l].length()) nW5 = arL5[l].length();
  if (nW6<arL6[l].length()) nW6 = arL6[l].length();
  if (nW7<arL7[l].length()) nW7 = arL7[l].length();
// if (nW8<arL8[l].length()) nW8 = arL8[l].length();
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
  }
  reportMessage("\n");
}

// ------- Draw outher border -------------
// calculate the total border width and height
int nWH = propHeader.length() + 2; // header width in number of characters
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5 + nW6 + nW7+ 15); // coloms width in number of characters
int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*dCW;
double dHT = 2*nNum*dCH + 4*dCH; // 4 is the height of the header
Point3d ptLL = _Pt0 - dHT*_YW;
Point3d ptUR = _Pt0 + dWT*_XW;
Point3d ptLR( ptUR.X(), ptLL.Y(), 0 );
Point3d ptUL( ptLL.X(), ptUR.Y(), 0 );
PLine plBorder(ptLL,ptLR,ptUR,ptUL);
plBorder.addVertex(ptLL);
dp.draw(plBorder);

// ------- Draw header -------------
Point3d ptL0 = ptUL; // start from upper left
Point3d pt = ptL0 + dCW*_XW - dCH*_YW; 	
pt.vis(); 
dp.color(nColorIndex);
dp.draw(propHeader,pt,_XW,_YW,1,-1);
dp.color(-1);
Point3d ptHL = ptL0 - 3*dCH*_YW;
PLine plHeaderLine(ptHL, ptHL + dWT*_XW ); 
dp.draw(plHeaderLine);

// ------- Draw inner vertical lines -------------
// calculate the total border width and height
Point3d ptT = ptHL;
Point3d ptB = ptLL;
PLine plLineV(ptT,ptB);
Vector3d vecMove(0,0,0);
vecMove = 1*dCW*_XW + nW0*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW1*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW2*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW3*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW4*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW5*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW6*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW7*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);

// ------- Draw text -------------
ptL0 = ptUL - 4*dCH*_YW; // start from upper left, subtract header
for (int l=0; l<nNum; l++) { // loop over each line.
  if (l==0) dp.color(nColorIndex);
  else dp.color(-1);

  Point3d ptL = ptL0 - 2*dCH*l*_YW;
  Point3d pt = ptL;

  // horizontal line.
  if (l!=0) {
    Point3d ptLn = ptL + 0.4*dCH*_YW;
    PLine plLineH(ptLn, ptLn + dWT*_XW ); 
    dp.draw(plLineH);
  }

  // left alignment
    pt = pt + 0*dCW*_XW + nW0*dCW*_XW; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,-1,-1); // right
    pt = pt + 2*dCW*_XW ; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left
    pt = pt + 2*dCW*_XW + nW1*dCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,1,-1);
    pt = pt + 2*dCW*_XW + nW2*dCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,1,-1);
  pt = pt + 2*dCW*_XW + nW3*dCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW4*dCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW5*dCW*_XW; 	pt.vis(); dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW6*dCW*_XW; 	pt.vis(); dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
 // pt = pt + 2*dCW*_XW + nW7*dCW*_XW; 	pt.vis(); dp.draw(arL8[l],pt,_XW,_YW,1,-1); 
}






#End
#BeginThumbnail





#End
