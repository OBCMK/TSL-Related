#Version 8
#BeginDescription
This TSL allows the user to input up to 5 lines of text onto a wall which can then be viewed on the layout. 

Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 02.10.2018 Version: 1.1
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*date: 02.10.2018
*version 1.1: Modifed to set defalt text height to 1inch, distance between lines has increased. 
*date: 15.10.2018
*version 2.0: New variation created to allow the user to define one standout piece of text. 
*/

Unit(1,"inch"); // script uses mm
PropDouble dTextHeigth(0,U(25.4),T("Set Text Height"));
PropString strText1(1," ",T("StandOut Information"));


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
assignToElementGroup(el,TRUE,10,'I');
Display dp(1);
dp.textHeight(dTextHeigth);
dp.draw(strText1,_Pt0, csEl.vecX(),-csEl.vecZ(),1,-3);







#End
#BeginThumbnail


#End