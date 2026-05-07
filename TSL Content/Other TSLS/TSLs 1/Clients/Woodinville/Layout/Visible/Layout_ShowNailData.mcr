#Version 7
#BeginDescription
mk:working on finding the nailing data
KR: 23-7-04: Show element data in PS
OPM and dialog to select type of information and style.
Make sure to select dimstyle with proper viewport scaling and dimension format.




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

PropString pDimStyle(0,_DimStyles,"hsb-Bom");
pDimStyle.setDescription("Select dimstyle with proper viewport scaling and dimension format.");

String strInformation = T("Information");
String strSubType = T("Subtype");
String strSpacing = T("Stud Spacing");
String strBaseHeight = T("Wall Base Height");
String strFrameThickness= T("Frame Thickness");
String strStudLength= T("Stud Length");
String strNailSpacing = T("Nail Spacing");

String strTypes[] = {strInformation,strSubType,strSpacing,strBaseHeight,strFrameThickness,strStudLength,strNailSpacing};
PropString pType(1,strTypes,"Type of data");

if (_bOnInsert) {
  
  showDialog();
   _Pt0 = getPoint("Select location"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
Element el = vp.element();

// text to be displayed
String strText;

if (pType==strInformation) {
  strText = el.information();
}
else if (pType==strSubType) {
  strText = el.subType();
}
else if (pType==strSpacing) {
  ElementWallSF elWSF = (ElementWallSF) el;
  if (elWSF.bIsValid()) strText.formatUnit(elWSF.spacingBeam(),pDimStyle);
}
else if (pType==strBaseHeight) {
  Wall wll = (Wall) el;
  if (wll.bIsValid()) strText.formatUnit(wll.baseHeight(),pDimStyle);
}
else if (pType==strFrameThickness) {
  strText.formatUnit(el.dBeamWidth(),pDimStyle);
}
else if (pType==strStudLength) {
  Beam bms[0]; // declare new array of beams with arraylength 0
  bms = el.beam(); // get all beams of element
  double dLen = 0; // declare variable dLen
  for (int b=0; b<bms.length(); b++) { // loop over all beams
    //if (bms[b].name("hsbId")=="99") { // take only hsbid 99
    if (bms[b].type()==_kStud) { // take only stud
      dLen = bms[b].dL(); // this length is without the end tools, eg tenon
      break; // stop for loop, we have found one
    }
  }
  strText.formatUnit(dLen,pDimStyle);
}

else if (pType==strNailSpacing) {
  //strText.formatUnit(el.dBeamWidth(),pDimStyle);

Beam arBm[] = el.beam();
NailLine arNl[] = el.nailLine(1); // nail lines of zone 1
ElemZone zn1 = el.zone(1); // get zone info of zone 1
CoordSys csZ1 = zn1.coordSys(); // coordsys located at the bottom surface of zone 1
Point3d ptZnTop = csZ1.ptOrg() + zn1.dH() * zn1.vecZ(); // get a point on the top surface of zone 1
Plane plZ1(ptZnTop,zn1.vecZ()); // define plane on the top surface of zone 1

for (int n=0; n<arNl.length(); n++) { // loop over all nail lines
Beam arBmNl[] = arNl[n].filterGenBeamsBeingNailed(arBm, plZ1, U(1));
if (arBmNl.length()>0) { // at least one beam was found
Beam bmNailed = arBmNl[0];
// do something with this beam
String hsbid = arBmNl[0].name("hsbid");
}
//strText.formatUnit(el.dBeamWidth(),pDimStyle);

}








}

// when debug is on, and the string is empty, replace it with ...
if ( (_bOnDebug) && (strText=="") ) {
    strText = "...";
}

Display dp(-1); // use color of entity
dp.dimStyle(pDimStyle); 

// draw the text at insert point
dp.draw(strText ,_Pt0,_XW,_YW,1,1);












#End
#BeginThumbnail

#End
