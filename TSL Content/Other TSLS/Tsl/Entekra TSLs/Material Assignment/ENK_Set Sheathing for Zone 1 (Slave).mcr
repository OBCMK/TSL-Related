#Version 8
#BeginDescription
Assign the Sheathing  Material, Thickness, Width, Height and Colour for Zone 1

Created by Mick Kelly (mick.kelly@entekra.com)
Date: 05.06.2020 Version 1.2
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
Revision History
*
* Date 15.05.2020  : Mick Kelly
* Version 1.1 : Initial Version
*
* Date 05.06.2020  : Mick Kelly
* Version 1.2 : Change of material. Flame Block to LP Flame Block
*/

Unit(1,"inch");

String sPlyC = T("Plywood (CDX)");
String sPlyU = T("Plywood (Utility)");
String sPly5 = T("Plywood (5 Ply)");
String sPly4C = T("Plywood (4 Ply CDX)");
String sPly5C = T("Plywood (5 Ply CDX)");
String sPlyCTG = T("Plywood (CDX) T&G");
String sPly3P = T("Plywood 3 Ply ACX SE FS/TS");
String sOSB = T("OSB");
String sOSBS1 = T("OSB Struct1");
String sOSBRB = T("OSB Radient Barr");
String sOSBTG = T("OSB T&G");
String sOSBSE = T("OSB SE");
String sFlameB = T("LP Flame Block");
String sTechshield = T("Techshield");
String sThermoply = T("Thermoply");
String sDenglass = T("Denglass");

String Types[] = {sOSB,sOSBS1,sOSBTG,sOSBRB,sFlameB,sDenglass,sTechshield,sThermoply,sPlyC,sPlyU,sPly5,sPly4C,sPly5C,sPlyCTG,sPly3P};
PropString sMat(0,Types,"Select Material Type");




double ardThicknessTag[] ={ .125, .25, .375, .46875, .5, .625, .71875};
String ardThickness[] = {"1/8", "1/4", "3/8", "15/32", "1/2", "5/8", "23/32"};
PropString dThick(1,ardThickness,T("Thickness"));
int nThick = ardThickness.find(dThick);

double ardWidthTag[] = {1219.2};
String ardWidth[] = { "4'"};
PropString dWidth1(2,ardWidth,T("Width"));
int nWidth = ardWidth.find(dWidth1);


double ardHeightTag[] = {2438.4,2743.2,3048};
String ardHeight[] ={"8'","9'","10'" };
PropString dHeight(3,ardHeight,T("Height"));
int nHeight = ardHeight.find(dHeight);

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
		ez.setDH(U(ardThicknessTag[nThick]));
		ez.setMaterial(sMat);
		ez.setColor(nColor);
		ez.setDVar(5,U(2400)); // set double value by index
		ez.setDVar("Gap",U(.125)); // set double value by index
		ez.setStrVar("Width",ardWidthTag[nWidth]); // set variable by string value
		ez.setStrVar("height sheet",ardHeightTag[nHeight]); // set variable by string value
		el.setZone(1,ez);
#End
#BeginThumbnail




#End