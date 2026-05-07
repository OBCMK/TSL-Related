#Version 7
#BeginDescription
To use this TSl, you must do the following:

1).When you called 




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
PropDouble dTextHeigth(0,U(30),T("Set Text Height"));
PropString strText4(1," ",T("Line 1"));
PropString strText3(2," ",T("Line 2"));
PropString strText2(3," ",T("Line 3"));
PropString strText1(4," ",T("Line 4"));
PropString strText(5," ",T("Line 5"));

if (_bOnInsert) {

showDialog();
	_Element.append(getElement(T("Select Element")));

  	
  	return;
}

Element el= _Element0; 
CoordSys csEl=el.coordSys();
_Pt0 = el.ptOrg();
//align Pt0 to element
//_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());
_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());
assignToElementGroup(el,TRUE,4,'I');
Display dp(7);

dp.textHeight(dTextHeigth);
dp.draw(strText, _Pt0,csEl.vecX(),-csEl.vecZ(),1,-21);
dp.draw(strText1, _Pt0,csEl.vecX(),-csEl.vecZ(),1,-18);
dp.draw(strText2, _Pt0,csEl.vecX(),-csEl.vecZ(),1,-15);
dp.draw(strText3, _Pt0,csEl.vecX(),-csEl.vecZ(),1,-12);
dp.draw(strText4,_Pt0, csEl.vecX(),-csEl.vecZ(),1,-9);







#End
#BeginThumbnail





#End
