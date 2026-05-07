#Version 7
#BeginDescription
V1.0 This tsl places an ITN joist hanger at a t-connection and stretches the joist to suit
V1.1 Hanger info added to dxa file for cutting schedule export
V1.2 Correct layer for site fit beams









#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Revision history
// as@hsb-cad.com 20.06.2007 (v1.0)
// Change:	First version
// Change:	data added to dxa file for cutting schedule export (V1.1) TB 01.04.2008
// Change:  Correct layer for site fit beams (V1.2) TB 09.09.08

//Script uses mm
Unit(1,"mm");

//Properties

String handle=_Beam0.handle();

String arSType[0];					double arDTHanger[0];
arSType.append("ITN");		arDTHanger.append(U(2));

//Type of hanger
PropString sType(0, arSType, T("Type of hanger"),0);
double dTHanger = arDTHanger[arSType.find(sType,0)];
double dDHanger = U(56);
double dWHanger = _W0;
double dHHanger = _H0;

//Extra gap between joist and wallplate, natural gap is the thickness of the hanger.
double dExtraGap = U(0);

//Define a cut through _Pt0 (with gap applied) _Z1 is normal (perpendicular) to cutting plane
Cut ct(_Pt0 - _Z1 * (dTHanger + dExtraGap), _Z1);
//apply cut to beam0, override natural cut when the tsl is inserted
_Beam0.addTool(ct,_kStretchOnInsert);

_X0.vis(_Pt0, 1);
//_Z1.vis(_Pt0, 4);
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

//Create a metalpart at the bottom
Point3d ptBottom = _Pt3 - _Y0 * dTHanger;
MetalPart mpBottom(ptBottom, _X0, _Y0, _Z0, dDHanger, dWHanger + 2*dTHanger, dTHanger, -1, 1, -1);

//Create a metal part on the right hand side
MetalPart mpRight(_Pt3, _X0, _Y0, _Z0, dDHanger, dTHanger, dHHanger, -1, -1, 1);
//create a metal part for the left hand side
MetalPart mpLeft(_Pt4, _X0, _Y0, _Z0, dDHanger, dTHanger, dHHanger, -1, 1, 1);
//Create afixing plate (top)
MetalPart mpflang1(_Pt1-_X0 *dTHanger,_X0,_Y0,_Z0, U(65), U(20), dTHanger,1,-1,1);
//create a second fixing plate (top)
MetalPart mpflang2(_Pt2-_X0 *dTHanger,_X0,_Y0,_Z0, U(65), U(20), dTHanger,1,1,1);

//Create a internal flag
MetalPart mpflang3(_Pt1,_X0,_Y0,_Z0,   dTHanger,U(30),1*dHHanger,-1,-1,-1);
//create a second internal flang
MetalPart mpflang4(_Pt2,_X0,_Y0,_Z0,   dTHanger,U(30),1*dHHanger,-1,1,-1);
//Add first beam cut to bottom plates
Point3d ptBeamCut = _Pt3 - _X0*40+_Z0*60;
BeamCut bmCut(ptBeamCut ,_X0,_Y0,_Z0, 1000,1000,1000,-1,0,1);
mpLeft.addTool(bmCut);
mpRight.addTool(bmCut);


//Add the second cu to give the angle

Vector3d vX=_X0.rotateBy(30,_Y0);
Vector3d vZ=_Z0.rotateBy(30,_Y0);

BeamCut bmcut(ptBeamCut ,vX,_Y0,vZ,1000,1000,1000,-1,0,-1);
mpLeft.addTool(bmcut);
mpRight.addTool(bmcut);


//Add first beam cut to bottom plates
Point3d ptBeamCut2 = _Pt3 - _X0*10+_Z0*15;
BeamCut bmCut2(ptBeamCut2 ,_X0,_Y0,_Z0, 1000,1000,1000,1,0,-1);
mpLeft.addTool(bmCut2);
mpRight.addTool(bmCut2);
mpBottom.addTool(bmCut2);
mpflang3.addTool(bmCut2);
mpflang4.addTool(bmCut2);


//Add the second cu to give the angle
BeamCut bmcut2(ptBeamCut2 ,vX,_Y0,vZ,100,1000,100,1,0,1);
mpLeft.addTool(bmcut2);
mpRight.addTool(bmcut2);
mpflang3.addTool(bmcut2);
mpflang4.addTool(bmcut2);


Point3d ptBeamCut3 = _Pt1 - _Z0*4;
BeamCut bmcut3(ptBeamCut3 ,_X0,_Y0,_Z0,100,1000,100,-1,0,1);
mpLeft.addTool(bmcut3);
mpRight.addTool(bmcut3);

Point3d ptBeamCut4 = _Pt1 - _Z0*4-_X0*(40-5);
BeamCut bmcut4(ptBeamCut4 ,vX,_Y0,vZ,100,1000,100,-1,0,0);
bmcut4.cuttingBody().vis(3);

mpLeft.addTool(bmcut4);
mpRight.addTool(bmcut4);

//Assign to elementlayer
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
dp.draw("ITN", _Pt3, _X0, _Y0, -2, -2, _kDevice);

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
