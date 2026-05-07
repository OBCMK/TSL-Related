#Version 7
#BeginDescription
as@hsb-cad.com

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dTextHeight(0, U(75), T("Text Height"));
PropInt nColor(0,1,T("Color"));
PropString sDimStyle(0, _DimStyles, T("Text Style"));
PropDouble dTextXPosition(1, U(50), T("Text X-Position"));
PropDouble dTextYPosition(2, U(250), T("Text Y-Position"));

String sText1 = "Fix 150mm DPC to L stud/cripple";
String sText2 = "PRZYBIC 150mm DPC do L stud/cripple";

double dRadiusCircel = U(75);

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(dTextHeight);
dp.color(nColor);
//dp.addViewDirection(_ZW);
dp.showInDispRep("Paper");

PLine plCircel(_ZW);
plCircel.createCircle(_Pt0, _ZW, dRadiusCircel );
PLine plLeader(_ZW);
plLeader.addVertex(_Pt0 - el.vecZ() * dRadiusCircel  );
plLeader.addVertex(_Pt0 + el.vecX() * dTextXPosition - el.vecZ() * dTextYPosition);
plLeader.addVertex(_Pt0 + el.vecX() * (dTextXPosition + U(200)) - el.vecZ() * dTextYPosition);


dp.draw(plCircel);
dp.draw(plLeader);
dp.draw(sText1, _Pt0 + el.vecX() * dTextXPosition - el.vecZ() * dTextYPosition, el.vecX(), -el.vecZ(), 1,1.5,_kDevice);
dp.draw(sText2, _Pt0 + el.vecX() * dTextXPosition - el.vecZ() * dTextYPosition, el.vecX(), -el.vecZ(), 1,-1.5,_kDevice);

assignToElementGroup(el,TRUE,0,'I');

#End
#BeginThumbnail


#End
