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
Unit(1,"mm"); // script uses mm
PropDouble dTextHeigth(0,U(100),T("Set Text Height"));
PropString strText(1," ",T("Line 1"));
PropString strText1(2," ",T("Line 2"));
PropString strText2(3," ",T("Line 3"));
PropString strText3(4," ",T("Line 4"));
PropString strText4(5," ",T("Line 5"));

if (_bOnInsert) {

showDialog();
	_Element.append(getElement(T("Select Element")));
  	_Pt0 = getPoint(T("InsertPoint")); // select point
  	return;
}

Element el= _Element0; 
CoordSys csEl=el.coordSys();

//align Pt0 to element
_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());

assignToElementGroup(el,TRUE,5,'I');
Display dp(1);

dp.textHeight(dTextHeigth);
dp.draw(strText, _Pt0,_XU,_YU,0,12);
dp.draw(strText1, _Pt0,_XU,_YU,0,9);
dp.draw(strText2, _Pt0,_XU,_YU,0,6);
dp.draw(strText3, _Pt0,_XU,_YU,0,3);
dp.draw(strText4, _Pt0,_XU,_YU,0,0);




#End
#BeginThumbnail


#End
