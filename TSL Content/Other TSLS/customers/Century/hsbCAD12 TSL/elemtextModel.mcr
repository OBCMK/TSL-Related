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
U(1,"mm");

if (_bOnInsert) {
  _Element.append(getElement());
_Pt0 = getPoint();

  return;
}

if (_Element.length()==0) return;
Element el = _Element[0];
CoordSys csEl = el.coordSys();

// Get the list of all the elemtexts from the element, and store it in a local variable
// called elTexts, which is an array.
ElemText elTexts[] = el.elemTexts();

if (_bOnDebug) reportNotice("\n\n");
// loop over the array, and decide if we want to display a particular text
for (int t=0; t<elTexts.length(); t++) {

  ElemText elTxt = elTexts[t];
  String strCode = elTxt.code();
  String strSubCode = elTxt.subCode();
  String strTxt = elTxt.text();
  if (_bOnDebug)  
    reportNotice("\ncode:"+strCode+", subcode:"+strSubCode+", text:"+strTxt);

  if ((strCode=="DETAIL")&&(strSubCode=="1")) {
    Display dp(-1); // use default color
    //dp.draw(strTxt,_Pt0,_XW,_YW,0,6);
dp.draw(strTxt,_Pt0,- csEl.vecX(), csEl.vecZ(),0,6);
  }
}




#End
#BeginThumbnail



#End
