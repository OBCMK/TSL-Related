#Version 7
#BeginDescription
mk:12-9-04:added dialog box to beam names.
mk:2-9-04:Floor ID's added and also the labels are removed and the BOM colums are rearranged.
mk:13-8-04:Blocking is removed from this BOM
KR: 25-11-2003: fourth sample of BOM in PS layout
Uses a dimstyle to be set as property in the OPM, default: HSB-BOM
Uses beam + sort on posnum + added color prop.
The lunit and precision value of the length of the beams is set to 4 and 1, see first script lines.
Added the hsbId, translated or not.




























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
int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2; // precision (only used for beam length, others depend on hsb_settings)

String arHsbIdExclude[]={};

String strAlfabet = "ABCDEFGHJKLMNOPQRSTUVWXYZ";

String arHsbId[0];
String arCode[0];
String arSortId[0];

PropString strDimStyle(0,"HSB-BOM","Dim style");
PropString propHeader(1,"Timber Cut List","Table header");
PropInt nColorIndex(2,1,"Header color");
String arTranslateId[]={"Yes","No"};PropString strTranslateId(3,arTranslateId,"Translate hsbId");

PropString All(6,T("Unknown"),T("All Other Beams"));
PropString BP(7,T("Bottom Plate"),T("Bottom Plate"));
PropString TP(8,T("Top Plate"),T("Top Plate"));
PropString HDR(9,T("Lintel"),T("Header"));
PropString Jack(10,T("Jack"),T("Supporting Beam"));
PropString Sill(11,T("Window Shelf"),T("Window Rail"));
PropString HDRC(12,T("Filler"),T("Jack Over Ope"));
PropString HDRS(13,T("Header"),T("Frame Rail"));
PropString SILLC(14,T("Cripple"),T("Jacks under Ope"));
PropString BLOCKING(15,T("Girder"),T("Blocking"));
PropString StudL(16,T("Stud"),T("Studs on Left End of Panel"));
PropString StudR(17,T("Stud"),T("Studs on Right End of Panel"));
PropString Stud(18,T("Stud"),T("Studs"));
PropString Ladder(19,T("Nogging"),T("Ladder on T-Junction"));
PropString Post(20,T("Post"),T("Post"));

arHsbId.append(""); arCode.append(All);arSortId.append("9"); //any timbers not picked up in the list below.
arHsbId.append("32"); arCode.append(BP);arSortId.append("1"); //BOTTOM PLATE
arHsbId.append("4"); arCode.append(TP);arSortId.append("1"); //TOP PLATE
arHsbId.append("71"); arCode.append(HDR);arSortId.append("2");//HEADER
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
arHsbId.append("83"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("86"); arCode.append(HDRS);arSortId.append("3");//HDR SILL
arHsbId.append("73"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("74"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("79"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("80"); arCode.append(Jack);arSortId.append("4");//JACK
arHsbId.append("95"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("96"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("99"); arCode.append(SILLC);arSortId.append("5");//SILL CRIPPLE
arHsbId.append("130"); arCode.append(Post);arSortId.append("9");//Post
arHsbId.append("105"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("214"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("84"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("85"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("88"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("90"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("66"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("67"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("68"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("69"); arCode.append(HDRC);arSortId.append("6");//HDR CRIPPLE
arHsbId.append("81"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("82"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("131"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("133"); arCode.append(Stud);arSortId.append("8");//KING STUD
arHsbId.append("412"); arCode.append(BLOCKING);arSortId.append("9");//Blocking Up
arHsbId.append("12"); arCode.append(BLOCKING);arSortId.append("9");//BLOCKING
arHsbId.append("2023"); arCode.append(Ladder);arSortId.append("9");//Ladder
arHsbId.append("138"); arCode.append(Post);arSortId.append("9");//Post


if (_bOnInsert) {
  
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
    int nIndexInExcludelistOfId = arHsbIdExclude.find(strHsbIdOfBeamI);//when we use the int, then we arelooking to return a integner number 0, 1, 2 or-1.
  //in this particular sample we arelooking for a particular idin the exclusion list and then if the idof beam i(the current beam being seached) is not in the list, it will return a value -1. If it is in the list, it returns 0 and this makes the statement false and hence it will  continue.

  if (nIndexInExcludelistOfId >= 0) { //  found in list
      continue; // continue with the next beam, stop body loop for this beam i
    }

      String strPos = String(bm.posnum());
	if (strPos=="-1") strPos = "";
  if (strTranslateId==arTranslateId[0]) { // yes translate the id
        strTim = arCode[ arHsbId.find(strTim,0) ];
    
      }
      String strLength; strLength.formatUnit(bm.solidLength(),nLunit,nPrec);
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

      String strLength; strLength.formatUnit(bm.solidLength(),nLunit,nPrec);
      String strWidth; strWidth.formatUnit(bm.dW(),strDimStyle);
      String strHeight; strHeight.formatUnit(bm.dH(),strDimStyle);
      arCount.append(1);
      arW.append(strWidth);
      arL.append(strLength);
      arPos.append(strPos);
      arH.append(strHeight);
      arM.append(strTim);
	arGrade.append(bm.name("profile"));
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

 	
 // if (1== abs(bm.vecX().dotProduct(el.vecY()))){
    arSL.append(dBmLength);
//	}
//	else{
//     arSL.append("---");

//  }	


  


	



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


// make lists to display
String arL0[] = {"HsbId"};
if (strTranslateId==arTranslateId[0]) { // yes translate the id
      arL0[0] = "Name";}
String arL1[] = {"No."};
String arL2[] = {"W"};
String arL3[] = {"H"};
String arL4[] = {"L"};
String arL5[] = {"QTY"};
String arL6[] = {"CN"};
String arL7[] = {"CP"};
//String arL8[] = {"Profile"};



for (int l=0; l<nNum; l++) {
/*
  int nD = arPos[l];
  if (nD<0)  arL0.append("");
  else if (nD<10) arL0.append("00" + String(nD));
  else if (nD<100) arL0.append("0" + String(nD));
  else arL0.append(String(nD));
*/
  arL0.append(arM[l]);
  arL5.append(String(arCount[l]));
  arL2.append(arW[l]);
  arL3.append(arH[l]);
  arL4.append(arL[l]);
  arL1.append(arPos[l]);
  arL6.append(arCN[l]);
  arL7.append(arCP[l]);
  //arL8.append(arGrade[l]);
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
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5 + nW6 + nW7 + nW8 + 20); // coloms width in number of characters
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
//vecMove = 2*dCW*_XW + nW7*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);


// ------- Draw text -------------
ptL0 = ptUL - 4*dCH*_YW; // start from upper left, subtract header
for (int l=0; l<nNum; l++) { // loop over each line.
  if (l==0) dp.color(nColorIndex);
  else dp.color(-1);

  Point3d ptL = ptL0 - 2*dCH*l*_YW;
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

CoordSys csVp = _Viewport[0].coordSys();


for (int i=0; i<arPtOrg.length(); i++) {

    test = arPtOrg[i];
    test.transformBy(csVp);	
    
    int OK = 1;
    for (j=0;j<arPtDraw.length();j++) {
		Vector3d dAfstand(arPtDraw[j]-test);
		if (dAfstand.length() < dCH*3) {
			OK =0;
            }
    }
	
    if (OK==0){
	   test = arPtOrgA[i]; 
  	   test.transformBy(csVp);	
    		int OK = 1;
            for (j=0;j<arPtDraw.length();j++) {
		    Vector3d dAfstand(arPtDraw[j]-test);
	      	if (dAfstand.length() < dCH*3) {
			     OK =0;
                  }
            }
		if (OK==0){

	  		 test = arPtOrgB[i]; 
  			   test.transformBy(csVp);	

		}
  }	

    arPtDraw.append(test);

   // dp.draw(arLabel[i],test,_XW,_YW,0,1   );	

  //  double dHa= dCH ;
  //  ptLL = test - dHa *_YW - dHa*_XW;
   // ptUR =  test + dHa*_YW + dHa*_XW;
  //  ptLR = test + dHa*_YW - dHa*_XW;
   // ptUL = test - dHa*_YW + dHa*_XW;

    //PLine plBorder(ptLL,ptLR,ptUR,ptUL);
   // plBorder.addVertex(ptLL);
   // dp.draw(plBorder);



}
























#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$?FKZ/
M_P!\'_"@`\U?1_\`O@_X4`'FKZ/_`-\'_"@`\U?1_P#O@_X4`'FKZ/\`]\'_
M``H`/-7T?_O@_P"%`!YJ^C_]\'_"@`\U?1_^^#_A0`>:OH__`'P?\*`#S5]'
M_P"^#_A0`>:OH_\`WP?\*`#S5]'_`.^#_A0`>:OH_P#WP?\`"@`\U?1_^^#_
M`(4`'FKZ/_WP?\*`#S5]'_[X/^%`!YJ^C_\`?!_PH`/-7T?_`+X/^%`!YJ^C
M_P#?!_PH`/-7T?\`[X/^%`!YJ^C_`/?!_P`*`#S5]'_[X/\`A0`>:OH__?!_
MPH`/-7T?_O@_X4`'FKZ/_P!\'_"@`\U?1_\`O@_X4`'FKZ/_`-\'_"@`\U?1
M_P#O@_X4`'FKZ/\`]\'_``H`/-7T?_O@_P"%`!YJ^C_]\'_"@`\U?1_^^#_A
M0`>:OH__`'P?\*`#S5]'_P"^#_A0`>:OH_\`WP?\*`#S5]'_`.^#_A0`>:OH
M_P#WP?\`"@`\U?1_^^#_`(4`'FKZ/_WP?\*`#S5]'_[X/^%`!YJ^C_\`?!_P
MH`/-7T?_`+X/^%`#E</G&>#@Y&*`'4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`$<?WY/][^@H`DH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
&H`*``/_9
`















#End
