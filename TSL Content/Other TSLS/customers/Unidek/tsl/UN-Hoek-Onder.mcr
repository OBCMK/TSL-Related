#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
30.06.2008  -  version 1.0

Doel:
 
Variabelen in OPM:

Werking
De TSL wordt in de template geplaatst, en aan een viewport gekoppeld. Voor het plaatsen van de TSL moet er een viewport geselecteerd worden.









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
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
* Revised: Anno Sportel 040924
* Change:  First revision
*
* Revised: Anno Sportel 041020
* Change:  Add angle on the bottom of the element
*
* Revised: Anno Sportel 041104
* Change:  Adjust angles. Place angle for removed material 
*
* Revised: Anno Sportel 050530
* Change: Add angles as absolute values 
*
* modified by Anno Sportel
* date: 30.06.2008
* version 1.0: 	Update for MultiElements
*
*/

Unit(1,"mm");

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,T("Dimension layout"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);
  showDialog();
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
CoordSys csEl = el.coordSys();

Beam arBmTmp[] = el.beam();
Sheet arShTmp[] = el.sheet();
TslInst arTslInstTmp[] = el.tslInst();

String sElNumber = el.number();
CoordSys csPreTransformation;
Element elPreTransformation = el;
if( sElNumber.token(0, "-") == "ME" ){
	TslInst arTsl[] = el.tslInst();
	Element arSubElements[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		if( tsl.scriptName() == "UN_Cmb-MultiElement" ){
			Entity arEnt[] = tsl.entity();
			for( int j=0;j<arEnt.length();j++ ){
				Entity ent = arEnt[j];
				Element elSub = (Element)ent;
				if( elSub.bIsValid() ){
					arSubElements.append(elSub);
					if( arSubElements.length() == 1 ){
						csEl = elSub.coordSys();
						elPreTransformation = elSub;
						
						arBmTmp.setLength(0);
						arShTmp.setLength(0);
						arTslInstTmp.setLength(0);
					}
					arBmTmp.append(elSub.beam());
					arShTmp.append(elSub.sheet());
					arTslInstTmp.append(elSub.tslInst());
				}
			}
		}
	}
}
csPreTransformation.setToAlignCoordSys(
	elPreTransformation.ptOrg(), 
	elPreTransformation.vecX(), elPreTransformation.vecY(), elPreTransformation.vecZ(), 
	el.ptOrg(), 
	el.vecX(), el.vecY(), el.vecZ()
);
csPreTransformation.transformBy(ms2ps);

//set a display
Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Vector3d vxps = _XW;// vxps.transformBy(csPreTransformation);
Vector3d vyps = _YW;// vyps.transformBy(csPreTransformation);
Vector3d vzps = _ZW;// vzps.transformBy(csPreTransformation);

Beam arBm[0]; 
arBm.append(arBmTmp);
Sheet arSh[0]; 
arSh.append(arShTmp);
TslInst arTsl[0];
arTsl.append(arTslInstTmp);

if(arBm.length() == 0) return;

Point3d arPtBmAngleTop[0];
double arDAngleTop[0];
Point3d arPtBmAngleBottom[0];
double arDAngleBottom[0];

for(int i=0;i<arBm.length();i++){
  if( !arBm[i].vecX().isPerpendicularTo(csEl.vecX()) ){
    continue;
  }
  //vertical beam
  String sCutP;
  String sAngleP;
  double dAngleP;
  String sAngleSndP;
  double dAngleSndP;
  String sCutN;
  String sAngleN;
  double dAngleN;
  String sAngleSndN;
  double dAngleSndN;
//if( arBm[i].vecX().isCodirectionalTo(vy) ){
  //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
  sCutP = arBm[i].strCutP() + ">";
  //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  sAngleP = sCutP.token(0,">");
  //Convert angle to double
  dAngleP = sAngleP.atof();
  //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  sAngleSndP = sCutP.token(1,">");
  //Convert angle to double
  dAngleSndP = sAngleSndP.atof();

  if(abs(dAngleP) > 0 && dAngleSndP == 0 && arBm[i].vecX().isCodirectionalTo(vy)){
    Point3d ptBmMax =	arBm[i].ptRef() +
							arBm[i].vecX() * arBm[i].dLMax() + 
							arBm[i].vecZ() * 0.5 * arBm[i].dH();
    ptBmMax = ptBmMax + vx * vx.dotProduct(csEl.ptOrg() - ptBmMax);
    arPtBmAngleTop.append(ptBmMax);
    arDAngleTop.append(abs(dAngleP));
  }
  else if(abs(dAngleP) > 0 && dAngleSndP == 0 && !arBm[i].vecX().isCodirectionalTo(vy)){
    Point3d ptBmMax =	arBm[i].ptRef() +
							arBm[i].vecX() * arBm[i].dLMax() + 
							arBm[i].vecZ() * 0.5 * arBm[i].dH();
    ptBmMax = ptBmMax + vx * vx.dotProduct(csEl.ptOrg() - ptBmMax);
    arPtBmAngleBottom.append(ptBmMax);
    arDAngleBottom.append(abs(dAngleP));
  }
//else{
  //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
  sCutN = arBm[i].strCutN() + ">";
  //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  sAngleN = sCutN.token(0,">");
  //Convert angle to double
  dAngleN = sAngleN.atof();
  //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  sAngleSndN = sCutN.token(1,">");
  //Convert angle to double
  dAngleSndN = sAngleSndN.atof();

  if(abs(dAngleN) > 0 && dAngleSndN == 0 && !arBm[i].vecX().isCodirectionalTo(vy)){
    Point3d ptBmMin =	arBm[i].ptRef() +
							arBm[i].vecX() * arBm[i].dLMin() +
							arBm[i].vecZ() * 0.5 * arBm[i].dH();
    ptBmMin = ptBmMin + vx * vx.dotProduct(csEl.ptOrg() - ptBmMin);
    arPtBmAngleTop.append(ptBmMin);
    arDAngleTop.append(abs(dAngleN));
  }
  else if(abs(dAngleN) > 0 && dAngleSndN == 0 && arBm[i].vecX().isCodirectionalTo(vy)){
    Point3d ptBmMin =	arBm[i].ptRef() +
							arBm[i].vecX() * arBm[i].dLMin() +
							arBm[i].vecZ() * 0.5 * arBm[i].dH();//Point3d p=ptBmMin;p.transformBy(csPreTransformation);p.vis(3);
    ptBmMin = ptBmMin + vx * vx.dotProduct(csEl.ptOrg() - ptBmMin);
    arPtBmAngleBottom.append(ptBmMin);
    arDAngleBottom.append(abs(dAngleN));
  }
}

double arDDimTop[0];
Point3d arPtDimTop[0];
double arDAngTop[0];
for(int i=0;i<arPtBmAngleTop.length();i++){
  double dDist = abs(int(vy.dotProduct(arPtBmAngleTop[i] - csEl.ptOrg())));
  if( arDDimTop.find(dDist) == -1 ){
    arDDimTop.append(dDist);
    arPtDimTop.append(arPtBmAngleTop[i]);
    arDAngTop.append(arDAngleTop[i]);
  }
}

double arDDimBottom[0];
Point3d arPtDimBottom[0];
double arDAngBottom[0];
for(int i=0;i<arPtBmAngleBottom.length();i++){
  double dDist = abs(int(vy.dotProduct(arPtBmAngleBottom[i] - csEl.ptOrg())));
  if( arDDimBottom.find(dDist) == -1 ){
    arDDimBottom.append(dDist);
    arPtDimBottom.append(arPtBmAngleBottom[i]);
    arDAngBottom.append(arDAngleBottom[i]);
  }
}

double dLineL = U(350);
double dText = U(400);

for(int i=0; i<arPtDimTop.length(); i++){
  PLine plAng1(arPtDimTop[i] - vz * (dLineL + U(50)), arPtDimTop[i] - vz * (dLineL - U(50)));
  plAng1.transformBy(csPreTransformation);
  Vector3d vAngle = vy.rotateBy(90 - arDAngTop[i],vx);
  PLine plAng2(arPtDimTop[i] - vAngle * (dLineL + U(50)), arPtDimTop[i] - vAngle * (dLineL - U(50)));
  plAng2.transformBy(csPreTransformation);
  PLine plArc(vx);
  plArc.addVertex(arPtDimTop[i] - vz * dLineL);
  plArc.addVertex(arPtDimTop[i] - vAngle * dLineL, dLineL, _kCWise);
  plArc.transformBy(csPreTransformation);
  Vector3d vText = vz.rotateBy(0.5*(arDAngTop[i]),-vx);
  String sAng = int(arDAngTop[i] + U(0.5)) + "°";
  Point3d ptText = arPtDimTop[i] - vText * dText;
  ptText.transformBy(csPreTransformation);
  Vector3d vTextPerp = vx.crossProduct(-vText);
  vText.transformBy(csPreTransformation);
  vTextPerp.transformBy(csPreTransformation);

  dp.color(6);
  dp.draw(plAng1);
  dp.draw(plAng2);
  dp.color(1);
  dp.draw(plArc);
  dp.color(7);
  dp.draw(sAng, ptText, vTextPerp, -vText, 0, 0);
}

for(int i=0; i<arPtDimBottom.length(); i++){
  PLine plAng1(arPtDimBottom[i] - vz * (dLineL + U(50)), arPtDimBottom[i] - vz * (dLineL - U(50)));
  plAng1.transformBy(csPreTransformation);
  Vector3d vAngle = vy.rotateBy(90 - arDAngBottom[i],-vx);
  PLine plAng2(arPtDimBottom[i] + vAngle * (dLineL + U(50)), arPtDimBottom[i] + vAngle * (dLineL - U(50)));
  plAng2.transformBy(csPreTransformation);
  PLine plArc(vx);
  plArc.addVertex(arPtDimBottom[i] - vz * dLineL);
  plArc.addVertex(arPtDimBottom[i] + vAngle * dLineL, dLineL, _kCCWise);
  plArc.transformBy(csPreTransformation);
  Vector3d vText = -vz.rotateBy(0.5*(arDAngBottom[i]),vx);
  String sAng = int(arDAngBottom[i] + U(0.5)) + "°";
  Point3d ptText = arPtDimBottom[i] + vText * dText;
  ptText.transformBy(csPreTransformation);
  Vector3d vTextPerp = vx.crossProduct(vText);
  vText.transformBy(csPreTransformation);
  vTextPerp.transformBy(csPreTransformation);

  dp.color(6);
  dp.draw(plAng1);
  dp.draw(plAng2);
  dp.color(1);
  dp.draw(plArc);
  dp.color(7);
  dp.draw(sAng, ptText, vTextPerp, vText, 0, 0);
}

for(int i=0; i<arTsl.length(); i++){
  if(arTsl[i].scriptName() == "UN-Frees-KS"){
    Point3d arPtMillKS[0];
    arPtMillKS.append(arTsl[i].ptOrg());
    arPtMillKS.append(arTsl[i].gripPoint(1));
    Plane pn(arTsl[i].gripPoint(1), Vector3d(arTsl[i].ptOrg() - arTsl[i].gripPoint(1)));
    Line ln(arTsl[i].ptOrg(), vy);
    arPtMillKS.append(ln.intersect(pn,0));
    for(int j=0; j<arPtMillKS.length(); j++){
      arPtMillKS[j] = arPtMillKS[j] + vx * vx.dotProduct(csEl.ptOrg() - arPtMillKS[j]);
    }

    PLine plMid(arPtMillKS[1], arPtMillKS[1] - vz * dLineL);
    plMid.transformBy(csPreTransformation);
    PLine plDimMid(arPtMillKS[1] - vz * (dLineL - U(50)), arPtMillKS[1] - vz * (dLineL + U(50)));
    plDimMid.transformBy(csPreTransformation);
    Vector3d vAngLeft = arPtMillKS[2] - arPtMillKS[1];
    vAngLeft.normalize();
    Vector3d vAngRight = arPtMillKS[0] - arPtMillKS[1];
    vAngRight.normalize();
    PLine plDimLeft(arPtMillKS[1] + vAngLeft * (dLineL - U(50)), arPtMillKS[1] + vAngLeft * (dLineL + U(50)));
    plDimLeft.transformBy(csPreTransformation);
    PLine plDimRight(arPtMillKS[1] + vAngRight * (dLineL - U(50)), arPtMillKS[1] + vAngRight * (dLineL + U(50)));
    plDimRight.transformBy(csPreTransformation);
    PLine plArcLeft(vx);
    plArcLeft.addVertex(arPtMillKS[1] - vz * dLineL);
    plArcLeft.addVertex(arPtMillKS[1] + vAngLeft * dLineL, dLineL, _kCWise);
    plArcLeft.transformBy(csPreTransformation);
    PLine plArcRight(vx);
    plArcRight.addVertex(arPtMillKS[1] - vz * dLineL);
    plArcRight.addVertex(arPtMillKS[1] + vAngRight * dLineL, dLineL, _kCCWise);
    plArcRight.transformBy(csPreTransformation);
    double dAngLeft = vAngLeft.angleTo(-vz, vx);
    String sAngLeft = int(dAngLeft + U(0.5)) + "°";
    Vector3d vTextLeft = -vz.rotateBy(0.5 * dAngLeft, -vx);
    Vector3d vTextLeftPerp = vx.crossProduct(-vTextLeft);
    Point3d ptTextLeft = arPtMillKS[1] + vTextLeft * dText;
    vTextLeft.transformBy(csPreTransformation);
    vTextLeftPerp.transformBy(csPreTransformation);
    ptTextLeft.transformBy(csPreTransformation);
    double dAngRight = vAngRight.angleTo(-vz, -vx);
    String sAngRight = int(dAngRight + U(0.5)) + "°";
    Vector3d vTextRight = -vz.rotateBy(0.5 * dAngRight, vx);
    Vector3d vTextRightPerp = vx.crossProduct(-vTextRight);
    Point3d ptTextRight = arPtMillKS[1] + vTextRight * dText;
    vTextRight.transformBy(csPreTransformation);
    vTextRightPerp.transformBy(csPreTransformation);
    ptTextRight.transformBy(csPreTransformation);

    dp.color(1);
    dp.draw(plMid);
    dp.draw(plArcLeft);
    dp.draw(plArcRight);
    dp.color(6);
    dp.draw(plDimMid);
    dp.draw(plDimLeft);
    dp.draw(plDimRight);
    dp.color(7);
    dp.draw(sAngLeft, ptTextLeft, -vTextLeftPerp, vTextLeft, 0, 0);
    dp.draw(sAngRight, ptTextRight, -vTextRightPerp, vTextRight, 0, 0);
  }
}


// Debug only
if(_bOnDebug){
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(csPreTransformation);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arSh.length();i++){
    Body bdSh = arSh[i].realBody();
    bdSh.transformBy(csPreTransformation);
    dp.color(arSh[i].color());
    dp.draw(bdSh);
  }
  dp.color(1);
}   

















#End
#BeginThumbnail






#End
