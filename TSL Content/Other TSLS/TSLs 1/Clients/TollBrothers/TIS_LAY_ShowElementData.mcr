#Version 8
#BeginDescription
Verison 1.0 Hardcoded some data to show wall width and set correct dimstyle
KR: 23-7-04: Show element data in PS
OPM and dialog to select type of information and style.
Make sure to select dimstyle with proper viewport scaling and dimension format.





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
Unit(1,"inch"); // script uses mm

PropString pDimStyle(0,_DimStyles,"hsb-Bom");
pDimStyle.setDescription("Select dimstyle with proper viewport scaling and dimension format.");

if(_DimStyles.find("hsb-vp-Block")>-1)pDimStyle.set("hsb-vp-Block");


String strInformation = T("Information");
String strSubType = T("Subtype");
String strSpacing = T("Stud Spacing");
String strBaseHeight = T("Wall Base Height");
String strFrameThickness= T("Frame Thickness");
String strStudLength= T("Stud Length");

String strTypes[] = {strInformation,strSubType,strSpacing,strBaseHeight,strFrameThickness,strStudLength};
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

// when debug is on, and the string is empty, replace it with ...
if ( (_bOnDebug) && (strText=="") ) {
    strText = "...";
}

Display dp(-1); // use color of entity
dp.dimStyle(pDimStyle); 

// draw the text at insert point
dp.draw(strText ,_Pt0,_XW,_YW,1,1);



Point3d ptWallWidth(U(6),U(-1.28125),U(0));
String strElW;strElW.formatUnit(el.dBeamWidth(),pDimStyle);
dp.draw("WALL WIDTH: " + strElW,ptWallWidth,_XW,_YW,-1,1);







#End
#BeginThumbnail






#End
