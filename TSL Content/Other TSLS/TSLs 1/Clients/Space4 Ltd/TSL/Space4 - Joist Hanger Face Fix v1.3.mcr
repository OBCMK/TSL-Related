#Version 7
#BeginDescription
V1.0 This tsl places a face-fix IUT, MIU, U, or HU joist hanger at a t-connection and stretches the joist to suit. Data appears in dxa file.
V1.1 Assign hanger to correct cassette group
V1.2 Position toggle of double width hangers added
V1.3 Correct layer for site fit beams






















#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Revision history
// TB 04.02.2008 
// Change:	First version
// Hanger info added to dxa file for cutting schedule export TB 01.04.08 (V1.0)
// Assign hanger to correct cassette group TB 17.06.08 (V1.1)
// Position toggle of double width hangers added TB 22.07.08 (V1.2)
// Correct layer for site fit beams TB 09.09.08 (V1.3)

//Script uses mm
Unit(1,"mm");

//Properties

String handle=_Beam0.handle();

String arSType[0];					double arDTHanger[0];				double arDDHanger[0];			
arSType.append("IUT");		arDTHanger.append(U(1.2));		arDDHanger.append(U(56));
arSType.append("MIU");		arDTHanger.append(U(1.5));		arDDHanger.append(U(70));
arSType.append("U");			arDTHanger.append(U(1.5));		arDDHanger.append(U(63));
arSType.append("HU");		arDTHanger.append(U(2.0));		arDDHanger.append(U(63));

double arDWFlange[0];
arDWFlange.append(U(20));
arDWFlange.append(U(30));
arDWFlange.append(U(30));
arDWFlange.append(U(30));

String arSHeight[0];				double arDHHanger[0];
arSHeight.append("BEAM 1");	arDHHanger.append(_H0);
arSHeight.append("BEAM 2");	arDHHanger.append(_W1);

String arSWidth[0];				double arDWHanger[0];			double arDSOffset[0];
arSWidth.append("Single");		arDWHanger.append(_W0);		arDSOffset.append(U(0));
arSWidth.append("Double-L");	arDWHanger.append(_W0*2);	arDSOffset.append(U(0));
arSWidth.append("Double-R");	arDWHanger.append(_W0*2);	arDSOffset.append(_W0*-1);

//Type of hanger
PropString sType(0, arSType, T("Hanger Type"),0);
double dTHanger = arDTHanger[arSType.find(sType,0)];
double dDHanger = arDDHanger[arSType.find(sType,0)];
double dWFlange = arDWFlange[arSType.find(sType,0)];

//Height of hanger
PropString sHeight(1, arSHeight, T("Height"),0);
double dHHanger = arDHHanger[arSHeight.find(sHeight,0)];

//Width of hanger
PropString sWidth(2, arSWidth, T("Width"),0);
double dWHanger = arDWHanger[arSWidth.find(sWidth,0)];

//Offset of setting out point
double dSOffset = arDSOffset[arSWidth.find(sWidth,0)];

//Extra gap between joist and wallplate, natural gap is the thickness of the hanger.
double dExtraGap = U(0);

//Define a cut through _Pt0 (with gap applied) _Z1 is normal (perpendicular) to cutting plane
Cut ct(_Pt0 - _Z1 * (dTHanger + dExtraGap), _Z1);
//apply cut to beam0, override natural cut when the tsl is inserted
_Beam0.addTool(ct,_kStretchOnInsert);

_X0.vis(_Pt0, 1);
_Z1.vis(_Pt0, 4);
_Y0.vis(_Pt0, 3);
_Z0.vis(_Pt0, 150);

_Pt1.vis();
_Pt2.vis();
_Pt3.vis();
_Pt4.vis();

//Check if vectors _X0 and _Z1 are co-directional
//if NOT: Stop executing script
if( !_X0.isCodirectionalTo(_Z1) ){
	reportMessage("\nBeams are not perpendicular, tsl stops executing!");
	return;
}

//Setting out point Offset
Point3d ptSettingOut = _Pt3 + _Y0 * dSOffset;

//Create a Body at the bottom
Point3d ptBottom = ptSettingOut - _Y0 * dTHanger;
Body bdBottom(ptBottom, _X0, _Y0, _Z0, dDHanger, dWHanger + 2*dTHanger, dTHanger, -1, 1, -1);bdBottom.vis();

//Create a Body at the Right side
Body bdRight(ptSettingOut, _X0, _Y0, _Z0, dDHanger, dTHanger, dHHanger, -1, -1, 1);bdRight.vis();

//Create a Body at the Left side
Body bdLeft(ptSettingOut + _Y0*dWHanger, _X0, _Y0, _Z0, dDHanger, dTHanger, dHHanger, -1, 1, 1);bdLeft.vis();


//Create a Body at the Right side
Body bdRightFace(ptSettingOut + (_Z0 * U(50)), _X0, _Y0, _Z0, dTHanger, dWFlange, (dHHanger - 50), -1, -1, 1);bdRightFace.vis();

//Create a Body at the Left side
Body bdLeftFace((ptSettingOut + _Y0*dWHanger) + (_Z0 * U(50)), _X0, _Y0, _Z0, dTHanger, dWFlange, (dHHanger - 50), -1, 1, 1);bdLeftFace.vis();

//Define body to subtract from both sides
Body BdCutSides(_Pt0 - (_X0 * (dDHanger - 25)) - (_Z0 * ((.5 * _H0 )-52)), _X0, _Y0, _Z0, U(1000), U(1000), U(1000), -1, 0, 1);

//Subtract BdCutSides2 from both sides
bdRight.subPart (BdCutSides); bdRight.vis();
bdLeft.subPart (BdCutSides); bdLeft.vis();


//Unite all bodys
bdBottom.addPart (bdRight);
bdBottom.addPart (bdLeft);
//bdBottom.addPart (bdRFlange);
//bdBottom.addPart (bdLFlange);
//bdBottom.addPart (bdRFlange1);
//bdBottom.addPart (bdLFlange1);
bdBottom.addPart (bdRightFace);
bdBottom.addPart (bdLeftFace);

//Create metalpart from body
MetalPart mpHanger(bdBottom);

//Assign to elementlayer and group
Element el = _Beam0.element();
if( el.bIsValid() ){
      assignToElementGroup(el, TRUE, 0, 'E');
}
else{
      assignToGroups(_Beam0);
      assignToLayer("E0");
}

Display dp(-1);
dp.textHeight(U(75));
dp.draw(sType, ptSettingOut, _X0, _Y0, -2, -2, _kDevice);

//Map properties to dxa file
Map itemMapFixing= Map();
itemMapFixing.setString("WIDTH", dWHanger);
itemMapFixing.setString("HEIGHT", dHHanger);
itemMapFixing.setString("TYPE", sType);
itemMapFixing.setString("BEAM", handle);
ElemItem itemFixing(1, "SP4HANGER", _Pt0, el.vecZ(), itemMapFixing);
itemFixing.setShow(_kNo);
el.addTool(itemFixing);






















#End
#BeginThumbnail





















#End
