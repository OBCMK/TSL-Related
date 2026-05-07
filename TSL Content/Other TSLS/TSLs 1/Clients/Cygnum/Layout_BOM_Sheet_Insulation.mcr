#Version 7
#BeginDescription
KR: 25-11-2003: fourth sample of BOM in PS layout
Uses a dimstyle to be set as property in the OPM, default: HSB-BOM
Uses sheetings + sort on posnum + added color prop + added material.

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(1/Feb/2007) 
version 1.1

Modified by: Anno Sportel (as@hsb-cad.com)
date:(15/Feb/2007) 
version 1.2

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(31/Jan/2007) 
version 1.0



 COPYRIGHT
*  ---------

*  Copyright (C) 2006 by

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

 




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents

Unit(1,"mm"); // script uses mm
double dEps(U(0.1));


PropString strDimStyle(0,_DimStyles,"Dim style");
PropString propHeader(1,"Text can be changed in the OPM","Table header");
PropInt nColorIndex(0,3,"Header color");

String arAllZones[]={"Use zone index","All"};
PropString strAllZones(2,arAllZones,"Zones to use");

int arZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone(1,arZone,"Zone index",5); // index 5 is default

String strNumPanel[]={T("Start"),T("End")};
PropString prNumPanel(3,strNumPanel,T("Numbering Panel"));
int nOrdering=strNumPanel.find(prNumPanel);

PropInt nXpos(2,3,"Num X position");
PropInt nYpos(3,3,"Num Y position");


if (_bOnInsert) {
  
   _Pt0 = getPoint("Select upper left point of rectangle"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);
showDialog();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(nColorIndex); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
double dCH = dp.textHeightForStyle("O",strDimStyle); // character height
double dCW =  dp.textLengthForStyle("OK",strDimStyle)/2; // character width

if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0)return; // _Viewport array has some elements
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
String arT[0]; // thickness
String arPos[0]; // posnum
String arH[0]; // height
String arM[0]; // material
String arNumSheet[0];//numero sheets        //sr

String arCN[0];//  CN
String arCP[0];//  CP
//String arNumSheet[0];//sheet num

// collect the items
{ // sheeting
Sheet arSh[0]; 
/////////////

Line lnVecX (el.ptOrg(), el.vecX());

Point3d ptOrigen=el.ptOrg();
//ptOrigen.transformBy(ms2ps);
//ptOrigen.vis(1);

Point3d ptOrd;
Point3d ptEndOrd;
Vector3d vecOrd;
Vector3d vecXdir;

//	PLine plEnv=el.plEnvelope();
PlaneProfile ppEl= el.profNetto(0);
PLine plRings[]=ppEl.allRings();
		
//PLine plEnv=plRings[0];
//plEnv.transformBy(ms2ps);
//plEnv.vis(1);
		
//PLine plEnv=el.plEnvelope();
//Point3d ptEnv[]= plEnv.vertexPoints(1);
//Line Ln(el.ptOrg(),el.vecX());
//Point3d ptOrgi[]=Ln.projectPoints(ptEnv);
//Point3d ptOrgDef[]=Ln.orderPoints(ptOrgi);

if(nOrdering==0)
{
	ptOrd=el.ptOrg();//ptOrgDef[0];
	ptEndOrd=el.ptOrg()+el.vecX()*U(10000);//ptOrgDef[0]+el.vecX()*U(10000);
}
else
{
	ptOrd=el.ptOrg()+el.vecX()*U(10000);//ptOrgDef[0]+el.vecX()*U(10000);
	ptEndOrd=el.ptOrg();//ptOrgDef[0];
}
//el.vecX().transformBy(ms2ps);
//el.vecX().vis(el.ptOrg(),6);
//ptOrd.transformBy(ms2ps);
//ptOrd.vis(1);
//ptEndOrd.transformBy(ms2ps);
//ptEndOrd.vis(1);


Group gGro=el.elementGroup();
String strFlor=gGro.namePart(0);

Opening op[]=el.opening();

double dop=op.length();

vecOrd=(ptEndOrd-ptOrd);
vecOrd.normalize();

if ((strAllZones==arAllZones[0])&&(nZone!=0)) arSh  = el.sheet(nZone);
  else arSh  = el.sheet(); // all sheeting

double dVari=U(10000);
Sheet ShAux;

//////////////
for(int i=0;i<arSh.length()-1;i++)
	for(int j=i+1;j< arSh.length(); j++)
	{
		if(   abs(vecOrd.dotProduct (arSh[i].ptCen()-ptOrd)  )> abs(   vecOrd.dotProduct(  arSh[j].ptCen()-ptOrd) ))
		{
			arSh.swap(i,j);
		}
	}

int nIndex=0;
double dYAux1=0;
double dYAux2=0;
double dYAux3=0;

String strText1;
String strText2;
String strTextlst;
String strSheetNum[0];      

String strSheetCN[0];
String strSheetCP[0];				

Display dpl(1); // use color red
dpl.textHeight(1);

Point3d ptLeft=el.ptOrg()+el.vecX()*U(10000);
Point3d ptRight=el.ptOrg();
Point3d ptTop=el.ptOrg();
Point3d ptBottom=el.ptOrg()+el.vecY()*U(10000);

double minH=10000, maxH=0;
double minV=10000, maxV=0;

for (int i=0;i<arSh.length()-1;i++)
{
	Point3d  ptExt[]=arSh[i].envelopeBody().allVertices();
	for (int j=0; j<ptExt.length(); j++)
	{
		if(abs(el.vecX().dotProduct(ptExt[j]-el.ptOrg()))<minH)
		{
			minH=abs(el.vecX().dotProduct(ptExt[j]-el.ptOrg()));
			ptLeft=ptExt[j];
		}
		if(abs(el.vecX().dotProduct(ptExt[j]-el.ptOrg()))>maxH)
		{
			maxH=abs(el.vecX().dotProduct(ptExt[j]-el.ptOrg()));
			ptRight=ptExt[j];
		}
		if(abs(el.vecY().dotProduct(ptExt[j]-el.ptOrg()))<minV)
		{
			minV=abs(el.vecY().dotProduct(ptExt[j]-el.ptOrg()));
			ptBottom=ptExt[j];
		}
		if(abs(el.vecY().dotProduct(ptExt[j]-el.ptOrg()))>maxV)
		{
			maxV=abs(el.vecY().dotProduct(ptExt[j]-el.ptOrg()));
			ptTop=ptExt[j];
		}
	}
}

Point3d ptDiag[0];
ptDiag.append(Line (ptBottom, el.vecX()).closestPointTo(Line (ptLeft, el.vecY())));
ptDiag.append(Line (ptTop, el.vecX()).closestPointTo(Line (ptRight, el.vecY())));

Point3d ptEl;
ptEl.setToAverage(ptDiag);
double dPtElY=abs(el.vecY().dotProduct(el.ptOrg()-ptEl));

if(strFlor!="Floor")
{
	int j=0;
	for (j=0;j<arSh.length();j++)
	{
		Point3d ptCen1=arSh[j].ptCen();
		dpl.color(nColorIndex);
		
		String strText1=arSh[j].label();
		
		if(strText1=="")
		{
			arSh[j].setLabel(T("no Label"));
		}
		
		strSheetNum.append(strText1);

		ptCen1.transformBy(ms2ps);
		dp.draw(strText1, ptCen1-_YW+_XW,_XW,_YW,0,0);		
	}
}

Beam arBm[] = el.beam();
//CP &&  CN
for (int j=0;j<arSh.length();j++)
{
	PLine plEnvSh (arSh[j].plEnvelope());plEnvSh.vis();
	Point3d ptVerPts[]=plEnvSh.vertexPoints(TRUE);
	
	Point3d ptShCen = arSh[j].ptCen();
	Line lnElY(ptShCen, el.vecY());
	
	String strCP;
	String strCN;
	if( nZone == -5 ){
		double dTop;
		double dBottom;
		double dAngleTop = 0;
		double dAngleBottom = 0;
		int bTopSet = FALSE;
		int bBottomSet = FALSE;
		for( int k=0;k<arBm.length();k++ ){
			Beam bm = arBm[k];
			if( bm.vecX().isParallelTo(el.vecY()) )continue;
			Point3d ptLeft = bm.ptRef() + bm.vecX() * bm.dLMin();
			Point3d ptRight = bm.ptRef() + bm.vecX() * bm.dLMax();		
			
			Point3d ptIntersect = lnElY.intersect(Plane(bm.ptCen(), el.vecZ().crossProduct(bm.vecX())),0);
			
			if( (el.vecX().dotProduct(ptLeft - ptIntersect) * el.vecX().dotProduct(ptRight - ptIntersect)) > 0 )continue;
			
			double dDist = el.vecY().dotProduct(ptIntersect - ptShCen);
			if( dDist > 0 ){
				//Top
				if( !bTopSet ){
					bTopSet = TRUE;
					dTop = dDist;
					dAngleTop = atan( abs(tan(el.vecX().angleTo(bm.vecX()))) );
				}
				else{
					if( (dTop - dDist) > dEps ){
						dTop = dDist;
						dAngleTop = atan( abs(tan(el.vecX().angleTo(bm.vecX()))) );
					}
				}			
			}
			else{
				//Bottom
				if( !bBottomSet ){
					bBottomSet = TRUE;
					dBottom = dDist;
					dAngleBottom = atan( abs(tan(el.vecX().angleTo(bm.vecX()))) );
				}
				else{
					if( (dDist - dBottom) > dEps ){
						dBottom = dDist;
						dAngleBottom = atan( abs(tan(el.vecX().angleTo(bm.vecX()))) );
					}
				}
			}		
		}
		strCP.formatUnit(dAngleTop,2,2);
		strCN.formatUnit(dAngleBottom,2,2);
	}
	else{
		Point3d ptAngled[0];
		for (int p=0; p<ptVerPts.length(); p++)
		{
			int pN = p==ptVerPts.length()-1 ? 0 : p+1;
			
			if (!(abs((ptVerPts[p]-ptVerPts[pN]).dotProduct(el.vecX()))<0.02 || abs((ptVerPts[p]-ptVerPts[pN]).dotProduct(el.vecY()))<0.02))
			{
				ptAngled.append(ptVerPts[p]);
				ptAngled.append(ptVerPts[pN]);
			}
		}
		
	
		
		if(ptAngled.length()==0)
		{	
			strCP=("0.00");
			strCN=("0.00");
		}
		else
		{
			double dAngle;
			double dAngleCN;
			for (int i=0; i<ptAngled.length()-1; i+=2)
			{
				Point3d ptDim[0];
				ptDim.append(ptAngled[i]);
				ptDim.append(ptAngled[i+1]);
				Vector3d vecLine (ptAngled[i]-ptAngled[i+1]);
				vecLine.normalize();
				if (vecLine.dotProduct(el.vecY())<0)
					vecLine=-vecLine;
					
				if(vecLine.dotProduct(el.vecX())>0)
				{
		
					dAngle=vecLine.angleTo(el.vecX());
			
					if (dAngle > 90) 
						dAngle-=90;
					
					dAngleCN=90-dAngle;
					String strAngle= dAngleCN;
					String strAngleCN=dAngle;
				}
				else
				{
					dAngle=vecLine.angleTo(el.vecX());
			
					if (dAngle > 90) 
						dAngle-=180;
					
					dAngleCN=-90-dAngle;
					String strAngle= dAngleCN;
					String strAngleCN=dAngle;
				}
				
			}
			
			strCP=(dAngle);
			strCN=(dAngleCN);
		}
	}
	strSheetCP.append(strCP);	
	strSheetCN.append(strCN);
}


double asd=strSheetNum.length();
double asdcn=strSheetCN.length();
double asdcp=strSheetCP.length();


////////////////

  for (int i=0; i<arSh.length(); i++) {
    // loop over list items
    int bNew = TRUE;
    Sheet bm = arSh[i];
    for (int l=0; l<nNum; l++) {
      String strLength; 
	strLength.formatUnit(bm.solidLength(),strDimStyle);
	
      String strWidth; 
	strWidth.formatUnit(bm.solidWidth(),strDimStyle);
	
      String strHeight; 
	strHeight.formatUnit(bm.dH(),strDimStyle);
	
      if ( (strLength==arH[l])
           && (String(bm.posnum())==arPos[l])
           && (strWidth==arW[l])
           && (strHeight==arT[l])
           && (String(bm.material())==arM[l])
           ) {
      //  bNew = FALSE;    										//sr 
   //     arCount[l]++;
        break; // out of inner for loop, we have found the equal one
      }
    }

    if (bNew) { // a new item for the list is found
      String strLength;
	 strLength.formatUnit(bm.solidLength(),strDimStyle);
	
      String strWidth; 
	strWidth.formatUnit(bm.solidWidth(),strDimStyle);
	
      String strHeight;
	strHeight.formatUnit(bm.dH(),strDimStyle);
	
      arCount.append(1);
      arW.append(strWidth);
      arPos.append(String(bm.posnum()));
      arH.append(strLength);
      arT.append(strHeight);
      arM.append(String(bm.material()));
      arL.append("");
	arNumSheet.append(arSh[i].label());  //sr
	
	arCN.append(strSheetCN[i]);
	arCP.append(strSheetCP[i]);
	
      nNum++;
    }
  }
}

// here is the time to sort
// bubble sort on posnum
int nD;
String sD;
for (int b1=1; b1<nNum; b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arPos[lb1]<arPos[b2]) {
      sD = arPos[b2];
	 arPos[b2] = arPos[lb1];  
	arPos[lb1] = sD;
      nD = arCount[b2]; 
	arCount[b2] = arCount[lb1]; 
	 arCount[lb1] = nD;
      sD = arW[b2]; 
	arW[b2] = arW[lb1]; 
	arW[lb1] = sD;
      sD = arH[b2]; 
	arH[b2] = arH[lb1];  
	arH[lb1] = sD;
      sD = arL[b2];
	arL[b2] = arL[lb1]; 
	arL[lb1] = sD;
      sD = arT[b2]; 
	arT[b2] = arT[lb1];  
	arT[lb1] = sD;
      sD = arM[b2]; 
	arM[b2] = arM[lb1];  
	arM[lb1] = sD;
      lb1=b2;
    }
  }
}


// make lists to display
String arL5[]={"Sheet Nº"};//sr
String arL0[] = {"Material"};
//String arL1[] = {"Qty"};
String arL2[] = {"Width"};
String arL3[] = {"Height"};
String arL4[] = {"Thickness"};

String arL6[]={"CN"};
String arL7[]={"CP"};

//String arL4[] = {"Length"};
//String arL5[] = {"Number"};

for (int l=0; l<nNum; l++) {
/*
  int nD = arPos[l];
  if (nD<0)  arL0.append("");
  else if (nD<10) arL0.append("00" + String(nD));
  else if (nD<100) arL0.append("0" + String(nD));
  else arL0.append(String(nD));
*/  
 arL6.append(arCN[l]);
 arL7.append(arCP[l]);
 arL5.append(arNumSheet[l]);	      //sr
  arL0.append(arM[l]);
//  arL1.append(String(arCount[l]));
  arL2.append(arW[l]);
  arL3.append(arH[l]);
  arL4.append(arT[l]);
	

// arL4.append(arL[l]);
 // arL5.append(arPos[l]);
}
nNum++; // added the labels

// find out colomn widths
int nW0 = 0, nW2 = 0, nW3 = 0,nW4 = 0,nW5 = 0,nW6 = 0, nW7 = 0;
for (int l=0; l<nNum; l++) {       //nNum
  if (nW5<arL5[l].length()) nW0 = arL5[l].length();  //sr
  if (nW0<arL0[l].length()) nW2 = arL0[l].length();
//  if (nW1<arL1[l].length()) nW2 = arL1[l].length();
  if (nW2<arL2[l].length()) nW3 = arL2[l].length();
  if (nW3<arL3[l].length()) nW4 = arL3[l].length();
  if (nW4<arL4[l].length()) nW5 = arL4[l].length();
 
  if (nW6<arL6[l].length()) nW7 = arL6[l].length();
  if (nW7<arL7[l].length()) nW6 = arL7[l].length();
}

if (_bOnDebug) {
  reportMessage("\n");
  for (int l=0; l<nNum; l++) {
    reportMessage("\n");
    reportMessage(arL5[l] + " " ); //sr
    reportMessage(arL0[l] + " " );
   // reportMessage(arL1[l] + " " );
    reportMessage(arL2[l] + " " );
    reportMessage(arL3[l] + " " );
    reportMessage(arL4[l] + " " );


    reportMessage(arL6[l] + " " );
    reportMessage(arL7[l] + " " );
  }
  reportMessage("\n");
}

// ------- Draw outher border -------------
// calculate the total border width and height
int nWH = propHeader.length() + 0; // header width in number of characters
int nWC = (nW0 + nW2 + nW3 + nW4 + 9 +nW5+10+nW6+8+nW7+10); // columns width in number of characters  //sr nW5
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

vecMove = 3*dCW*_XW + nW5*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);//sr
vecMove = 2*dCW*_XW + nW0*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
//vecMove = 7*dCW*_XW + nW1*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);   ///aqui qty
vecMove = 9*dCW*_XW + nW2*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 6*dCW*_XW + nW3*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);

vecMove = 8*dCW*_XW + nW4*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 7*dCW*_XW + nW6*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);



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
   pt = pt + 0*dCW*_XW + nW5*dCW*_XW; /*	pt.vis(); */dp.draw(arL5[l],pt,_XW,_YW,-1,-1);//sr						
  pt = pt + 4*dCW*_XW + nW0*dCW*_XW; /*	pt.vis();*/ dp.draw(arL0[l],pt,_XW,_YW,-1,-1); // right
///  pt = pt + 3*dCW*_XW ; 	/*pt.vis();*/ dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left
  pt = pt + 5*dCW*_XW + nW2*dCW*_XW; /*	pt.vis();*/ dp.draw(arL2[l],pt,_XW,_YW,1,-1);
  pt = pt + 6*dCW*_XW + nW3*dCW*_XW; /*	pt.vis(); */dp.draw(arL3[l],pt,_XW,_YW,1,-1);
  pt = pt + 5*dCW*_XW + nW4*dCW*_XW; /*	pt.vis();*/ dp.draw(arL4[l],pt,_XW,_YW,1,-1); 



  pt = pt + 9*dCW*_XW + nW6*dCW*_XW; /*	pt.vis();*/ dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW7*dCW*_XW; /*	pt.vis();*/ dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
}




#End
#BeginThumbnail


#End
