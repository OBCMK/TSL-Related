#Version 7
#BeginDescription
# Version 1.02 
# 08-03-04 as@hsb-cad.com
#  Make the tsl also work for profiles where ptCen isn't on the axis of the beam.
# Version 1.01
# Date created: 08-01-2004
# Last edited: 23-01-2004
# Author: as@hsb-cad.com

**************
How to use.
**************
This TSL requires a beam and one or more elements

On insert:
1. select the beam.
2. select the wall-elements with a cross select. (Wall elements should be above each other)

The TSL created a pocket in the wall, on the intersection point of the wall with the beam and a point load in the walls underneath the wall with the pocket. The TSL adds a "Special" (POCKETC) to the 'top'-wall element and a "Special" point load to the elements below.
When the beam changes position or size, the pocket and point load also changes position, or size.
Creation and changes in position or size of the pocket and point load are only visible after reconstruction. 
***********



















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
U(1,"mm");
// ***
// Create properties.
// This part of the scriptcreates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***
PropDouble dSpace(0,U(0,0.5),T("Space"));

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSMill[] = {T("Do not Mill"),T("Apply milling")};
PropString strMill(0,arSMill,T("Milling"),0);

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(1,arSSide,T("Side"),0);
int nSide = arNSide[arSSide.find(strSide,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(2,arSTurn,T("Turning direction"),0);
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(3,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(4,arSVacuum,T("Vacuum"),0);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];
//  ***
//  End of properties. 
//  ***

// ***
// Start insert
// This code is executed when the TSL is inserted.
// ***
if (_bOnInsert) {
  _Beam.append(getBeam("Select a beam"));
  //_Element.append(getElement("Select an element"));

  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE("\nSelect one Wall to apply this to:",Element());

  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 
    // turn the selected set into an array of elements
    for (int i=0; i<ents.length(); i++) {
        // The ents (but also the ssE.set() is an array of type Entity. An Element is always an Entity, but an Entity is not necessarily a Element.
        // So in order to append them to a list of elements, the entity needs to be turned into an element. This is called casting. The entity,
        // if allowed, can be casted into an element. To cast, you need to use the (type) operator.
        Element el = (Element)ents[i]; // cast the entity to a element    
        _Element.append(el);
    }
  }
  return;
}
// ***
// End insert.
// ***

if(_bOnDebug){
  for(int i=0;i<_Element.length(); i++){_Beam.append(_Element[i].beam());}
}

// Check if the beam and element(s) are available. If not return and delete TSL.
if (_Beam.length() == 0) { eraseInstance(); return; }
if (_Element.length() == 0) { eraseInstance(); return; }

//Find the element for the pocket. This should be the element with the largest _PtOrg.Z();
int indexElPC;
if(_bOnElementConstructed){
  //Set initial values to 0.
  indexElPC = 0;
  double dLargestCoordZ = 0;
  
  // walk through the elements and check wheter the _PtOrg().Z() is larger
  // then the one already stored.
  for(int i = 0; i<_Element.length(); i++){
    double dCoordZ = _Element[i].ptOrg().Z();
    // If the _PtOrg().Z() is larger then the one already stored,
    // store it and also store the index of the element in the element array.
    if (dCoordZ > dLargestCoordZ){
      // Store the largest Z coord.
      dLargestCoordZ = dCoordZ;
      // This index is used to place the pocket in the right element.
      // It is also used to remeber in which element the pocket is placed,
      // so no pointload will be placed in that element.
      indexElPC = i;
    }
  }
}


// Make the TSL dependent on the selected beam.
// When the beam changes the TSL is doing a recalc
Beam bm = _Beam[0];
setDependencyOnEntity(bm);

// Use coordinate system from the element.
Element elPC = _Element[indexElPC];
CoordSys csEl = elPC.coordSys();//csEl.vis();
// Assign this TSL to zone E0 of the element with the pocket.
assignToElementGroup(elPC,TRUE,0,'E');

// Determine _Pt0
Vector3d vecBm = bm.vecX();
vecBm.normalize();
Body bd=bm.realBody();
Point3d pts[]=bd.extremeVertices(bm.vecZ());
Point3d ptCBm = pts[0] +
                            bm.vecY() * bm.vecY().dotProduct(bm.ptCen()-pts[0]) + 
                            0.5*bm.vecZ()*bm.dH();ptCBm.vis(0);
Line line(ptCBm, vecBm);line.vis();
Plane plane(csEl.ptOrg(),csEl.vecZ());//plane.vis();
_Pt0 = line.intersect(plane,0);_Pt0.vis();

// Determine the height of the element in point _Pt0
// first get polyline, then find intersection with vertical line
PLine plEnv=elPC.plEnvelope(_Pt0);
Point3d pntsVer[] = plEnv.intersectPoints(_Pt0,csEl.vecY());
// Default value.
double dElHeight = U(1000);
if (pntsVer.length()>0) {
  dElHeight = csEl.vecY().dotProduct(pntsVer[pntsVer.length()-1]-csEl.ptOrg());
}
//if (_bOnDebug) reportNotice("\nHeight of element is "+dElHeight);
// Height of _Pt0
double dPtHeight = csEl.vecY().dotProduct(_Pt0-csEl.ptOrg());


// Add special to element.
double dWidth = bm.dW();
double dHeight = bm.dH();


// Angle between beam and wall element
double angle = abs(90 - csEl.vecX().angleTo(bm.vecX()));
 
Point3d ptUppFL = _Pt0 - dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()-dSpace*csEl.vecX(); //ptUppFL.vis();
Point3d ptUppFR = _Pt0 + dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()+dSpace*csEl.vecX(); //ptUppFR.vis();
Point3d ptLowFL = _Pt0 - dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()-dSpace*csEl.vecX(); //ptLowFL.vis();
Point3d ptLowFR = _Pt0 + dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()+dSpace*csEl.vecX(); //ptLowFR.vis();

Point3d ptUppBL;
Point3d ptUppBR;
Point3d ptLowBL;
Point3d ptLowBR;
if ( csEl.vecZ().angleTo(bm.vecX())>90 )
{
  ptUppBL = _Pt0 + elPC.dBeamWidth()/cos(angle)*bm.vecX()-dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()-dSpace*csEl.vecX(); //ptUppBL.vis();
  ptUppBR = _Pt0 + elPC.dBeamWidth()/cos(angle)*bm.vecX() + dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()+dSpace*csEl.vecX(); //ptUppBR.vis();
  ptLowBL = _Pt0 + elPC.dBeamWidth()/cos(angle)*bm.vecX() - dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()-dSpace*csEl.vecX(); //ptLowBL.vis();
  ptLowBR = _Pt0 + elPC.dBeamWidth()/cos(angle)*bm.vecX() + dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()+dSpace*csEl.vecX(); //ptLowBR.vis();
}
else
{
  ptUppBL = _Pt0 - elPC.dBeamWidth()/cos(angle)*bm.vecX()-dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()-dSpace*csEl.vecX(); //ptUppBL.vis();
  ptUppBR = _Pt0 - elPC.dBeamWidth()/cos(angle)*bm.vecX() + dWidth/2/cos(angle)*csEl.vecX() + (dElHeight-dPtHeight)*csEl.vecY()+dSpace*csEl.vecX(); //ptUppBR.vis();
  ptLowBL = _Pt0 - elPC.dBeamWidth()/cos(angle)*bm.vecX() - dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()-dSpace*csEl.vecX(); //ptLowBL.vis();
  ptLowBR = _Pt0 - elPC.dBeamWidth()/cos(angle)*bm.vecX() + dWidth/2/cos(angle)*csEl.vecX() - dHeight/2*csEl.vecY()+dSpace*csEl.vecX(); //ptLowBR.vis();
}

// Used for creation of pocket.
double dPCWidth;

Sheet shElFront[] = elPC.sheet(1);
Sheet shElBack[] = elPC.sheet(-1);
double dShFrontH = 0;
double dShBackH = 0;
if(_bOnElementConstructed){
  if (shElFront.length()>0) dShFrontH = shElFront[0].dH();
  if (shElBack.length()>0) dShBackH = shElBack[0].dH();   
}

PLine plFront(csEl.vecZ());
PLine plBack(csEl.vecZ());
PLine plPocket(csEl.vecZ());
if ( ( csEl.vecX().angleTo(bm.vecX()) < 90 && csEl.vecZ().angleTo(bm.vecX()) < 90 ) || 
     ( csEl.vecX().angleTo(bm.vecX()) > 90 && csEl.vecZ().angleTo(bm.vecX()) > 90 ) ) {
  plFront.addVertex(ptUppFR+dShFrontH*tan(angle)*csEl.vecX());
  plFront.addVertex(ptLowFR+dShFrontH*tan(angle)*csEl.vecX());
  plFront.addVertex(ptLowFL);
  plFront.addVertex(ptUppFL);

  plBack.addVertex(ptUppBR);
  plBack.addVertex(ptLowBR);
  plBack.addVertex(ptLowBL-dShFrontH*tan(angle)*csEl.vecX());
  plBack.addVertex(ptUppBL-dShFrontH*tan(angle)*csEl.vecX());

  plPocket.addVertex(ptUppFR+dShFrontH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptLowFR+dShFrontH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptLowBL+elPC.dBeamWidth()*csEl.vecZ()-dShFrontH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptUppBL+elPC.dBeamWidth()*csEl.vecZ()-dShFrontH*tan(angle)*csEl.vecX());
  plPocket.close();

  // Determine the width of the pocket.  
  dPCWidth = ( ptLowFR - (ptLowBL+elPC.dBeamWidth()*csEl.vecZ())-dShFrontH*tan(angle)*csEl.vecX() ).length();
}
else {
  plFront.addVertex(ptUppFR);
  plFront.addVertex(ptLowFR);
  plFront.addVertex(ptLowFL-dShBackH*tan(angle)*csEl.vecX());
  plFront.addVertex(ptUppFL-dShBackH*tan(angle)*csEl.vecX());  

  plBack.addVertex(ptUppBR+dShBackH*tan(angle)*csEl.vecX());
  plBack.addVertex(ptLowBR+dShBackH*tan(angle)*csEl.vecX());
  plBack.addVertex(ptLowBL);
  plBack.addVertex(ptUppBL);
 
  plPocket.addVertex(ptUppBR+elPC.dBeamWidth()*csEl.vecZ()+dShBackH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptLowBR+elPC.dBeamWidth()*csEl.vecZ()+dShBackH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptLowFL-dShBackH*tan(angle)*csEl.vecX());
  plPocket.addVertex(ptUppFL-dShBackH*tan(angle)*csEl.vecX());
  plPocket.close();

  // Determine the width of the pocket.
  dPCWidth = ( (ptLowBR + elPC.dBeamWidth()*csEl.vecZ()+dShBackH*tan(angle)*csEl.vecX()) - ptLowFL ).length();
}
//plFront.vis();
//plBack.vis();
//plPocket.vis();

// ***
// Place Special Pocket C (POCKETC)
//
// 
// ***
double dPCHeight = dPtHeight -dHeight/2;
//double dPCBraceheight = elPC.dBeamHeight();
double dPCBraceheight = 0;

String arSPocketCParam[] = {T("Set width & height based on beam"),T("Set width & height manually")};
PropString pStrPocketCParam(5,arSPocketCParam,T("Pocket-C parameters"),0);
PropDouble pDPCHeight(6,U(dPCHeight),T("Pocket-C; Height"));
PropDouble pDPCWidth(7,U(dPCWidth),T("Pocket-C; Width"));
PropDouble pDPCBraceheight(8,U(dPCBraceheight),T("Pocket-C; Braceheight"));
if(pStrPocketCParam == T("Set width & height based on beam")){
  pDPCHeight.set(dPCHeight);
  pDPCWidth.set(dPCWidth);
//  pDPCBraceheight.set(dPCBraceheight);
}
String strA = pDPCHeight;
String strB = pDPCWidth;
String strC = pDPCBraceheight;
elPC.setSpecial("POCKETC",pntsVer[0]-elPC.dBeamWidth()/2*bm.vecX()*cos(angle),strA,strB,strC);
// ***
// Place Special Pocket C (POCKETC)
// ***

// ***
// Subtract from solid
//
// 
// ***
Body bdPocket(plPocket, U(1000)*csEl.vecZ(),0);
//bdPocket.vis();
SolidSubtract soSuPocket(bdPocket,_kSubtract);
elPC.addTool(soSuPocket);

if(strMill == T("Apply milling")){
  Body bdFront(plFront,U(1000)*csEl.vecZ(),0);
 // bdFront.vis();
  SolidSubtract soSuFront(bdFront,_kSubtract);
  for(int i=0;i<shElFront.length();i++) {
    shElFront[i].addTool(soSuFront);
  }
 
  Body bdBack(plBack,U(1000)*csEl.vecZ(),0);
 // bdBack.vis();
  SolidSubtract soSuBack(bdBack,_kSubtract);
  for(int i=0;i<shElBack.length();i++) {
    shElBack[i].addTool(soSuBack);
  }

  if (_Beam.length()>0) {
    ElemMill elMill1(1,plFront,0,nToolingIndex,nSide,nTurn,nOShoot);
    elMill1.setVacuum(nVacuum);
    elPC.addTool(elMill1);

    ElemMill elMill2(-1,plBack,0,nToolingIndex,nSide,nTurn,nOShoot);
    elMill2.setVacuum(nVacuum);
    elPC.addTool(elMill2);
  }
  else { // This is used to make the TSL visible in the drawing when the milling is not applied.
    Display dp(-1);
    // In viewports polyline is only visible in zone 1, or -1
    dp.elemZone(elPC,1,'E');
    dp.draw(plFront);
    dp.elemZone(elPC,-1,'E');
    dp.draw(plBack);
  }
}
else { // This is used to make the TSL visible in the drawing when the milling is not applied.
    Display dp(-1);
    // In viewports polyline is only visible in zone 1, or -1
    dp.elemZone(elPC,1,'E');
    dp.draw(plFront);
    dp.elemZone(elPC,-1,'E');
    dp.draw(plBack);
  }
// ***
// Subtract from solid
// ***

// ***
// Place Special Pointload (BALK)
//
// Calculate number of beams that shall be used in the pointload,
// based on the width of the pocket.
// Point load uses the number of studs used directly under the beam
// and not the supporting studs at the sides of the pocket.
// The width of the beams used in the pointload is equal to the width of the
// beams used in the element ( elPL.dBeamHeight() )
// ***
double dPLNrOfB;
if( (pDPCWidth/elPC.dBeamHeight())>int(pDPCWidth/elPC.dBeamHeight()) ){
  // Calculate number of studs
  dPLNrOfB = int(pDPCWidth/elPC.dBeamHeight())+ 1;
}
else{
  // Calculate number of studs
  dPLNrOfB = pDPCWidth/elPC.dBeamHeight();
}
for(int i =0; i<_Element.length(); i++){
  // element already contains a pocket, pick next one.
  if (i==indexElPC) continue;
  Element elPL = _Element[i];
  // Set the width of the beams used in the pointload.
  double dPLBmWidth = elPL.dBeamHeight();
  String sA = dPLNrOfB;
  String sB = dPLBmWidth;
  // add pointload to the element.
  elPL.setSpecial("BALK",elPL.ptOrg()+csEl.vecX().dotProduct(pntsVer[0]-elPL.ptOrg())*csEl.vecX()-elPL.dBeamWidth()/2*bm.vecX()*cos(angle),sA,sB);
}
// ***
// Place Special Pointload (BALK)
// ***










#End
#BeginThumbnail


#End
