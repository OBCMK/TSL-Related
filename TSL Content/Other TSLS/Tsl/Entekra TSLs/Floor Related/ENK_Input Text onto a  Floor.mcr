#Version 8
#BeginDescription
This TSL allows the user to input up to 5 lines of text onto a wall which can then be viewed on the layout. 

Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 18.10.2018 Version: 1.1
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*date: 02.10.2018
*version 1.1: Modifed to set defalt text height to 1inch, distance between lines has increased. 
*date: 18.10.2018
*version 1.2: Defaul Zone is now set to 10
*/

Unit(1,"mm"); // script uses mm
PropDouble dTextHeigth(0,U(25.4),T("Set Text Height"));
PropString strText1(1," ",T("Line 1"));
PropString strText2(2," ",T("Line 2"));
PropString strText3(3," ",T("Line 3"));
PropString strText4(4," ",T("Line 4"));
PropString strText5(5," ",T("Line 5"));
PropString strText6(6," ",T("Line 6"));
PropString strText7(7," ",T("Line 7"));
PropString strText8(8," ",T("Line 8"));
PropString strText9(9," ",T("Line9"));
PropString strText10(10," ",T("Line 10"));
PropString strText11(11," ",T("Line 11"));
PropString strText12(12," ",T("Line 12"));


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
assignToElementGroup(el,TRUE,3,'I');
Display dp(7);

dp.textHeight(dTextHeigth);
dp.draw("Framing Notes:", _Pt0,csEl.vecX(),csEl.vecY(),1,-6);
dp.draw(strText1, _Pt0,csEl.vecX(),csEl.vecY(),1,-9);
dp.draw(strText2, _Pt0,csEl.vecX(),csEl.vecY(),1,-12);
dp.draw(strText3, _Pt0,csEl.vecX(),csEl.vecY(),1,-15);
dp.draw(strText4, _Pt0,csEl.vecX(),csEl.vecY(),1,-18);
dp.draw(strText5,_Pt0, csEl.vecX(),csEl.vecY(),1,-21);
dp.draw(strText6,_Pt0, csEl.vecX(),csEl.vecY(),1,-24);
dp.draw(strText7,_Pt0, csEl.vecX(),csEl.vecY(),1,-27);
dp.draw(strText8,_Pt0, csEl.vecX(),csEl.vecY(),1,-30);
dp.draw(strText9,_Pt0, csEl.vecX(),csEl.vecY(),1,-33);
dp.draw(strText10,_Pt0, csEl.vecX(),csEl.vecY(),1,-36);
dp.draw(strText11,_Pt0, csEl.vecX(),csEl.vecY(),1,-39);
dp.draw(strText12,_Pt0, csEl.vecX(),csEl.vecY(),1,-42);







#End
#BeginThumbnail

#End