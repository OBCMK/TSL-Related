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
Unit(1,"inch");

String arHsbIdHeader[] = {"86"};
String arHsbIdSill[] = {"94"};
String arHsbIdCripple[] = {"99","95","96"};
String arHsbIdCripple1[] = {"214","88","90"};

PropDouble pStrapL(0,U(36),"Length strap");
PropDouble pStrapH(1,U("1 1/2"),"Height strap");
PropDouble pBlockH(2,U("1 1/2"),"Blocking piece height");

int arColors[] = {1,2};
PropInt pColor(0,arColors,"Color for opening",2);

if (_bOnInsert) {
  // gets executed only during insert
  Opening op = getOpening("Select an opening please");
  _Opening.append(op);
  _Pt0 = op.coordSys().ptOrg();
  _Element.append(op.element());
  showDialog();
}

// this part gets executed only after appended to the database of Autocad.
if (_Opening.length()==0) {
  eraseInstance();
  return;
}

Opening op = _Opening[0];
Element el = op.element();
if (!el.bIsValid()) {
 reportMessage("\nNo valid element found.");
 return;
}
CoordSys csEl = el.coordSys();


Beam arBm[] = el.beam();

Beam arBmHeader[0];
Beam arBmSill[0];
for (int b=0; b<arBm.length(); b++) {
  Beam bm = arBm[b];
  if ( arHsbIdHeader.find(bm.hsbId()) != -1) {
    arBmHeader.append(bm);
  }
  if ( arHsbIdSill.find(bm.hsbId()) != -1) {
    arBmSill.append(bm);
  }
}

Point3d arPtOpening[] = op.plShape().vertexPoints(TRUE);
Line ln(csEl.ptOrg(), csEl.vecX());
arPtOpening = ln.projectPoints(arPtOpening);
arPtOpening = ln.orderPoints(arPtOpening);

if (arPtOpening.length()<2) {
 reportNotice("\nNo not enough opening points found.");
 return;
}
 
Point3d ptMin = arPtOpening[0];
Point3d ptMax = arPtOpening[arPtOpening.length()-1];
ptMin.vis(1);
ptMax.vis(2);
double dMin = csEl.vecX().dotProduct(ptMin-csEl.ptOrg());
double dMax = csEl.vecX().dotProduct(ptMax-csEl.ptOrg());

Beam arBmHeaderKeep[0];
for (int b=0; b<arBmHeader.length(); b++) {
  Beam bm = arBmHeader[b];
  Vector3d vec = bm.ptCen() - csEl.ptOrg();
  double dd = csEl.vecX().dotProduct(vec);

  if (dd>dMin && dd<dMax) {
    arBmHeaderKeep.append(bm);
  }
}

Beam arBmSillKeep[0];
for (int b=0; b<arBmSill.length(); b++) {
  Beam bm = arBmSill[b];
  Vector3d vec = bm.ptCen() - csEl.ptOrg();
  double dd = csEl.vecX().dotProduct(vec);

  if (dd>dMin && dd<dMax) {
    arBmSillKeep.append(bm);
  }
}

// sort the array of beams using the up pointing wall element vector
arBmHeaderKeep = csEl.vecY().filterBeamsPerpendicularSort(arBmHeaderKeep);
if (arBmHeaderKeep.length()==0) return;

if (arBmSillKeep.length()==0) return;

// we have the header
Beam bmHeader = arBmHeaderKeep[0];
    Body bd = bmHeader .envelopeBody();
    bd.vis(1);

Point3d ptHdLow = bmHeader.ptCen() - 0.5*bmHeader.dD(csEl.vecY())*csEl.vecY();
//ptHdLow.vis(2);

// we have the header
Beam bmSill = arBmSillKeep[0];
    bd = bmSill .envelopeBody();
    bd.vis(2);

Point3d ptSillHigh = bmSill.ptCen() - 0.5*bmSill.dD(csEl.vecY())*csEl.vecY();
ptSillHigh.vis(4);

Point3d ptSillHigh1 = bmHeader.ptCen() - 0.5*bmHeader.dD(csEl.vecY())*csEl.vecY();
ptSillHigh1.vis(4);

// Here we add the no nailzones
double dWOp = op.width();
Point3d ptHdLeft = ptHdLow - .5*dWOp*csEl.vecX()+1.5*csEl.vecY();
Point3d ptHdRight = ptHdLow + 0.5*dWOp*csEl.vecX()+1.5*csEl.vecY();
Point3d ptHdLeft1 = ptHdLow - 0.5*dWOp*csEl.vecX();
Point3d ptHdRight1 = ptHdLow + 0.5*dWOp*csEl.vecX();
ptHdLeft .vis();
ptHdRight .vis();
ptHdLeft1 .vis();
ptHdRight1 .vis();
if (dWOp <pStrapL) { // we need a continuous strap
	Point3d pt1 = ptHdLeft - 0.5*pStrapL*csEl.vecX();
	Point3d pt2 = ptHdRight + 0.5*pStrapL*csEl.vecX();
	Vector3d vecUp = pStrapH*csEl.vecY();
	PLine pl(pt1,pt2,pt2+vecUp,pt1+vecUp);
	//pl.vis();
      ElemNoNail nn(1,pl);
	el.addTool(nn);
}
if (dWOp <pStrapL) { // we need a continuous strap
	Point3d pt1 = ptHdLeft1 + 0.5*pStrapL*csEl.vecX();
	Point3d pt2 = ptHdRight1 + 0.5*pStrapL*csEl.vecX();
	Vector3d vecUp = pStrapH*csEl.vecY();
	PLine pl(pt1,pt2,pt2+vecUp,pt1+vecUp);
	//pl.vis();
      ElemNoNail nn(1,pl);
	el.addTool(nn);
}
else { // 2 traps are needed
	Point3d pt1 = ptHdLeft - 0.5*pStrapL*csEl.vecX();
	Point3d pt2 = ptHdLeft + 0.5*pStrapL*csEl.vecX();
	Vector3d vecUp = pStrapH*csEl.vecY();
	PLine pl1(pt1,pt2,pt2+vecUp,pt1+vecUp);
	pl1.vis();
      ElemNoNail nn1(1,pl1);
	el.addTool(nn1);
	pt1 = ptHdRight - 0.5*pStrapL*csEl.vecX();
	pt2 = ptHdRight + 0.5*pStrapL*csEl.vecX();
	PLine pl2(pt1,pt2,pt2+vecUp,pt1+vecUp);
 	pl2.vis();
      ElemNoNail nn2(1,pl2);
	el.addTool(nn2);
}


// Here we add the no nailzones
 dWOp = op.width();
ptHdLeft = ptSillHigh - 0.5*dWOp*csEl.vecX(); 
ptHdRight = ptSillHigh + 0.5*dWOp*csEl.vecX();
ptHdLeft1 = ptSillHigh1 - 0.5*dWOp*csEl.vecX(); 
ptHdRight1 = ptSillHigh1 + 0.5*dWOp*csEl.vecX();
ptHdLeft .vis();
ptHdRight .vis();
if (dWOp <pStrapL) { // we need a continuous strap
	Point3d pt1 = ptHdLeft - 0.5*pStrapL*csEl.vecX();
	Point3d pt2 = ptHdRight + 0.5*pStrapL*csEl.vecX();
	Vector3d vecUp =- pStrapH*csEl.vecY();
	PLine pl(pt1,pt2,pt2+vecUp,pt1+vecUp);
	//pl.vis();
      ElemNoNail nn(1,pl);
	el.addTool(nn);
}
else { // 2 traps are needed
	Point3d pt1 = ptHdLeft - 0.5*pStrapL*csEl.vecX();
	Point3d pt2 = ptHdLeft + 0.5*pStrapL*csEl.vecX();
	Vector3d vecUp =- pStrapH*csEl.vecY();
	PLine pl1(pt1,pt2,pt2+vecUp,pt1+vecUp);
	pl1.vis();
      ElemNoNail nn1(1,pl1);
	el.addTool(nn1);
	pt1 = ptHdRight - 0.5*pStrapL*csEl.vecX();
	pt2 = ptHdRight + 0.5*pStrapL*csEl.vecX();
	PLine pl2(pt1,pt2,pt2+vecUp,pt1+vecUp);
 	pl2.vis();
      ElemNoNail nn2(1,pl2);
	el.addTool(nn2);
}

// now go for adding blocking pieces
Beam arBmStud[0];
// filter all vertical oriented beams, so use vecX
arBmStud= csEl.vecX().filterBeamsPerpendicularSort(arBm); // start from all beams of the element

// find the left studs
Beam arBmStudKeep[0];
Beam arBmStudKeepR[0];
Beam arBmCrippleKeep[0];
Beam arBmCrippleKeep1[0];
for (int b=0; b<arBmStud.length(); b++) {
  Beam bm = arBmStud[b];
  Vector3d vec = bm.ptCen() - csEl.ptOrg();
  double dd = csEl.vecX().dotProduct(vec);

  if (dd<dMin) { // use dMin for left side and dMax for right side
    arBmStudKeep.append(bm);
    //Body bd = bm.envelopeBody();
    //bd.vis(1);
  }
  if (dd>dMax) { // use dMin for left side and dMax for right side
    arBmStudKeepR.append(bm);
    //Body bd = bm.envelopeBody();
    //bd.vis(1);
  }
  if (dMin<dd && dd<dMax && arHsbIdCripple.find(bm.hsbId()) != -1){
	arBmCrippleKeep.append(bm);
  }
  if (dMin<dd && dd<dMax && arHsbIdCripple1.find(bm.hsbId()) != -1){
	arBmCrippleKeep1.append(bm);
  }
}

// now loop in reversed direction (for left), and find the studs to include blocking in between
Beam arBmStudTemp[0];
int nFoundFirstOver = FALSE;
for (int b=arBmStudKeep.length()-1; b>=0; b--) {
  Beam bm = arBmStudKeep[b];
  Vector3d vec = bm.ptCen() - ptMin; // use ptMin as reference point here
  double dd = csEl.vecX().dotProduct(-vec); // use -vec for left

  if (dd<0.5*pStrapL) { // 0.5* strap length
    arBmStudTemp.append(bm);
    Body bd = bm.envelopeBody();
    bd.vis(1);
  }
  else {
    arBmStudTemp.append(bm);
    nFoundFirstOver = TRUE;
    Body bd = bm.envelopeBody();
    bd.vis(1);
    break; // just add one
  }
}
arBmStudKeep = arBmStudTemp;

// make sure the list is ordered in vecX direction
arBmStudKeep = csEl.vecX().filterBeamsPerpendicularSort(arBmStudKeep);



Beam arBmStudTempR[0];
 nFoundFirstOver = FALSE;
for (int b=0; b<arBmStudKeepR.length(); b++) {
  Beam bm = arBmStudKeepR[b];
  Vector3d vec = bm.ptCen() - ptMax; // use ptMax as reference point here
  double dd = csEl.vecX().dotProduct(vec); // use -vec for left

  if (dd<0.5*pStrapL) { // 0.5* strap length
    arBmStudTempR.append(bm);
    Body bd = bm.envelopeBody();
    bd.vis(4);
  }
  else {
    arBmStudTempR.append(bm);
    nFoundFirstOver = TRUE;
    Body bd = bm.envelopeBody();
    bd.vis(4);
    break; // just add one
  }
}
arBmStudKeepR = arBmStudTempR;

// make sure the list is ordered in vecX direction
arBmStudKeepR = csEl.vecX().filterBeamsPerpendicularSort(arBmStudKeepR);



if (_bOnInsert || _bOnElementConstructed) {



 						Beam bmNew1=bmSill .dbCopy();
		
						Vector3d vcMove = -csEl.vecY()*bmSill.dD(csEl.vecY()) ;	
						bmNew1.transformBy(vcMove);
                                    bmNew1.assignToElementGroup(el,true);
  bmNew1.setType(_kSFVent);
bmNew1.setHsbId("78008");
Beam bmNew2=bmHeader .dbCopy();
	Vector3d vcMove1 = csEl.vecY()*bmHeader.dD(-csEl.vecY()) ;	
						bmNew2.transformBy(vcMove1);
                                    bmNew2.assignToElementGroup(el,true);
  bmNew2.setType(_kSFVent);
bmNew2.setHsbId("78009");

for (int b = 0 ; b<arBmCrippleKeep.length();b++){
	arBmCrippleKeep[b].stretchDynamicTo(bmNew1);
  bmNew1.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
}

for (int b = 0 ; b<arBmCrippleKeep1.length();b++){
	arBmCrippleKeep1[b].stretchDynamicTo(bmNew2);
  bmNew2.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
}

// loop from one beam to the next, (the list is ordered in X direction), and add the blocking
for (int b=1; b<arBmStudKeep.length(); b++) { // start loop from 1
  Beam bm0 = arBmStudKeep[b-1];
  Beam bm1 = arBmStudKeep[b];
  Point3d ptStart = bm0.ptCen() + 0.5*bm0.dD(csEl.vecX())*csEl.vecX();
  Point3d ptEnd = bm1.ptCen() - 0.5*bm1.dD(csEl.vecX())*csEl.vecX();
  // make sure points are in XY plane of element
  ptStart -= csEl.vecZ().dotProduct(ptStart-csEl.ptOrg())*csEl.vecZ();
  ptEnd -= csEl.vecZ().dotProduct(ptEnd-csEl.ptOrg())*csEl.vecZ();
  // make sure points are at the correct height
  ptStart += csEl.vecY().dotProduct(ptHdLow- ptStart)*csEl.vecY();
  ptEnd += csEl.vecY().dotProduct(ptHdLow- ptEnd)*csEl.vecY();
  ptStart.vis(1);
  ptEnd.vis(1);
  Vector3d vecL = ptEnd-ptStart;
  if (csEl.vecX().dotProduct(vecL)<U(0.01)) // check if the length of the beam is bigger than 0.01 inch, in the positive X direction.
    continue;
  Vector3d vecH = pBlockH*csEl.vecY(); // property
  Vector3d vecT = el.dBeamWidth()*csEl.vecZ(); // full thickness of zone0 
  //Body bmBlock(ptStart,vecL,vecH,vecT,1,1,1,1,1,-1);
  //bmBlock.vis(1);
  Beam bmBlock; bmBlock.dbCreate(ptStart,vecL,vecH,vecT,1,1,1,1,3,-1);
  bmBlock.setHsbId("112211");
  bmBlock.setColor(pColor);
  bmBlock.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element

  ptStart += csEl.vecY().dotProduct(ptSillHigh- ptStart)*csEl.vecY();
  ptEnd += csEl.vecY().dotProduct(ptSillHigh- ptEnd)*csEl.vecY();
  ptStart.vis(2);
  ptEnd.vis(2);
  //Body bmBlock(ptStart,vecL,vecH,vecT,1,1,1,1,1,-1);
  //bmBlock.vis(1);
  bmBlock.dbCreate(ptStart,vecL,vecH,vecT,1,1,1,1,-1,-1);
  bmBlock.setHsbId("112211");
  bmBlock.setColor(pColor);
  bmBlock.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element


}

for (int b=1; b<arBmStudKeepR.length(); b++) { // start loop from 1
  Beam bm0 = arBmStudKeepR[b-1];
  Beam bm1 = arBmStudKeepR[b];
  Point3d ptStart = bm0.ptCen() + 0.5*bm0.dD(csEl.vecX())*csEl.vecX();
  Point3d ptEnd = bm1.ptCen() - 0.5*bm1.dD(csEl.vecX())*csEl.vecX();
  // make sure points are in XY plane of element
  ptStart -= csEl.vecZ().dotProduct(ptStart-csEl.ptOrg())*csEl.vecZ();
  ptEnd -= csEl.vecZ().dotProduct(ptEnd-csEl.ptOrg())*csEl.vecZ();
  // make sure points are at the correct height
  ptStart += csEl.vecY().dotProduct(ptHdLow- ptStart)*csEl.vecY();
  ptEnd += csEl.vecY().dotProduct(ptHdLow- ptEnd)*csEl.vecY();
  ptStart.vis(1);
  ptEnd.vis(1);
  Vector3d vecL = ptEnd-ptStart;
  if (csEl.vecX().dotProduct(vecL)<U(0.01)) // check if the length of the beam is bigger than 0.01 inch, in the positive X direction.
    continue;
  Vector3d vecH = pBlockH*csEl.vecY(); // property
  Vector3d vecT = el.dBeamWidth()*csEl.vecZ(); // full thickness of zone0 
  //Body bmBlock(ptStart,vecL,vecH,vecT,1,1,1,1,1,-1);
  //bmBlock.vis(1);
  Beam bmBlock; bmBlock.dbCreate(ptStart,vecL,vecH,vecT,1,1,1,1,3,-1);
  bmBlock.setHsbId("112211");
  bmBlock.setColor(pColor);
  bmBlock.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element

  ptStart += csEl.vecY().dotProduct(ptSillHigh- ptStart)*csEl.vecY();
  ptEnd += csEl.vecY().dotProduct(ptSillHigh- ptEnd)*csEl.vecY();
  ptStart.vis(2);
  ptEnd.vis(2);
  //Body bmBlock(ptStart,vecL,vecH,vecT,1,1,1,1,1,-1);
  //bmBlock.vis(1);
  bmBlock.dbCreate(ptStart,vecL,vecH,vecT,1,1,1,1,-1,-1);
  bmBlock.setHsbId("112211");
  bmBlock.setColor(pColor);
  bmBlock.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element











}





}

Display dp(-1);
dp.dimStyle("Gradetsl");
String str = "Strapping Applied";
Point3d pt = _Pt0;
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 0,-14 );
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,5,'I');







#End
#BeginThumbnail




#End
