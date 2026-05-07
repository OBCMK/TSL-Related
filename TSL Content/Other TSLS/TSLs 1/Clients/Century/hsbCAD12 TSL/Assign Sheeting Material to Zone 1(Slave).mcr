#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

String sPly = T("Plywood");
String sOSB = T("OSB");
String sOSB3 = T("OSB3");
String Types[] = {sPly,sOSB,sOSB3   };
PropString sMat(0,Types,"Select Material Type");
double ardThickness[] = {9,9.5,10,12,15,18};
PropDouble dThick(0,ardThickness,T("Thickness"));
double ardWidth[] = {1200,1220};
PropDouble dWidth(1,ardWidth,T("Width"));
double ardHeight[] = {2400,2440,2700};
PropDouble dHeight(2,ardHeight,T("Height"));
//PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,3,T("Color"));


if (_bOnInsert) {
  	_Element.append(getElement());
	showDialog();
  	return;
	}

	if (_Element.length()==0) { eraseInstance(); return; }
	Element el = _Element[0];

	ElemZone ez;
		ez.setCode("HSB-PL02");
		ez.setDH(U(dThick));
		ez.setMaterial(sMat);
		ez.setColor(nColor);
		ez.setDVar(5,U(2400)); // set double value by index
		ez.setStrVar("Width",dWidth); // set variable by string value
		ez.setStrVar("height sheet",dHeight); // set variable by string value
		el.setZone(1,ez);
#End
#BeginThumbnail

#End
