#Version 8
#BeginDescription
V1.0 This tsl places an ITT or MIT joist hanger at a t-connection and stretches the joist to suit
V1.1 LBV and ITB types, height and width of hanger options added
V1.2 Hanger info added to dxa file for cutting schedule export
V1.3 HITB option added. Position toggle of double width hangers added
V1.4 Correct layer for site fit beams
CS-V1.5-26-10-2009: Commented out the assigntolayer as it forces the TSL into a layer that may not be suitable. Printing problem solved in ver 14. and above
CS-28/10/2009-V1.6: Layer assignment corrected
CS-04/12/2009-V1.7: Export to DXI implemented

Last modified by: Alberto Jena (aj@hsb-cad.com)
12.05.2010  -  version 1.8 Assign to Z Sublayer

















#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
//Revision history
// as@hsb-cad.com 20.06.2007 (v1.0)
// Change:	First version
// Change:	LBV and ITB Options, height and width of hanger options added (V1.1) TB 04/03/2008
// Change:	Hanger info added to dxa file for cutting schedule export (V1.2) TB 01.04.08
// Change: HITB option added. Position toggle of double width hangers added (V1.3) TB 22.07.08
// Change: Correct layer for site fit beams (V1.4) TB09.09.08


/// <property Group, Layername or Zone Character Lang=en>
/// This property enables a fleible group or layer control of the tsl
/// Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames
/// or zone characters.
/// If you enter a valid group name the instance will be assigned to this group.
/// Entering a valid zone character (C,I,J,T,Z) will assign the instance to the 
/// designated layer of the group if the linked instance is also assigned to a group.
/// If the entered string is not a valid group name and not a valid zone character it
/// will assign the instance to a new layer with the given name. Invalid characters will
/// be automatically replaced.
/// </property>

//Script uses mm
Unit(1,"mm");

//Properties

String handle=_Beam0.handle();

String arSType[0];					double arDTHanger[0];				double arDDHanger[0];			
arSType.append("ITT");		arDTHanger.append(U(1.2));		arDDHanger.append(U(56));
arSType.append("MIT");		arDTHanger.append(U(1.5));		arDDHanger.append(U(70));
arSType.append("ITB");		arDTHanger.append(U(1.2));		arDDHanger.append(U(56));
arSType.append("HITB");		arDTHanger.append(U(2.0));		arDDHanger.append(U(56));
arSType.append("LBV");		arDTHanger.append(U(2.0));		arDDHanger.append(U(56));

double arDWFlange[0];
arDWFlange.append(U(57));
arDWFlange.append(U(63));
arDWFlange.append(U(55));
arDWFlange.append(U(55));
arDWFlange.append(U(57));

double arDLFlange[0];
arDLFlange.append(U(35));
arDLFlange.append(U(59));
arDLFlange.append(U(35));
arDLFlange.append(U(178));
arDLFlange.append(U(64));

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
double dLFlange = arDLFlange[arSType.find(sType,0)];

//Width of hanger
PropString sWidth(1, arSWidth, T("Width"),0);
double dWHanger = arDWHanger[arSWidth.find(sWidth,0)];

//Height of hanger
PropString sHeight(2, arSHeight, T("Height"),0);
double dHHanger = arDHHanger[arSHeight.find(sHeight,0)];

PropString sLayerGroup(3, "Z", T("|Group, Layername or Zone Character|"));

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

//Create a Body at the Right Flange
Point3d pt1Top = (ptSettingOut + _Y0*dWHanger)+_Z0*dHHanger;
Point3d pt2Top = ptSettingOut+_Z0*dHHanger;
Body bdRFlange(pt2Top -(_X0*dTHanger), _X0, _Y0, _Z0, dLFlange , dWFlange, dTHanger, 1, -1, 1); bdRFlange.vis();

//Create a Body at the Left Flange
Body bdLFlange(pt1Top -(_X0*dTHanger), _X0, _Y0, _Z0, dLFlange , dWFlange , dTHanger, 1, 1, 1); bdLFlange.vis();

//Create a Body at the Right Flange
Body bdRFlange1(pt2Top, _X0, _Y0, _Z0, dTHanger, dWFlange, U(40), -1, -1, -1); bdRFlange1.vis();

//Create a Body at the Left Flange
Body bdLFlange1(pt1Top, _X0, _Y0, _Z0, dTHanger, dWFlange, U(40), -1, 1, -1); bdLFlange1.vis();

//Create a Body at the Right side
Body bdRightFace(ptSettingOut + (_Z0 * U(52)), _X0, _Y0, _Z0, dTHanger, U(32), (dHHanger - 92), -1, -1, 1);bdRightFace.vis();

//Create a Body at the Left side
Body bdLeftFace((ptSettingOut + _Y0*dWHanger) + (_Z0 * U(52)), _X0, _Y0, _Z0, dTHanger, U(32), (dHHanger - 92), -1, 1, 1);bdLeftFace.vis();

//Define body  to subtract for angles on sides
Vector3d vBmCutX = _Y0;
Vector3d vBmCutY = _X0.rotateBy(51,-_Y0);
Vector3d vBmCutZ = vBmCutX.crossProduct(vBmCutY);

//Create body  to subtract for angles on sides
Body BdCutSides(_Pt0 + (_Z0 * (-.5*_H0 + dHHanger )) - (_X0 * 2 * dTHanger), vBmCutX, vBmCutY, vBmCutZ, U(1000), U(1000), U(1000), 0, 0, -1);

//Subtract BdCutSides from both sides
bdRight.subPart (BdCutSides); bdRight.vis();
bdLeft.subPart (BdCutSides); bdLeft.vis();


//Define body to subtract from both sides
Body BdCutSides2(_Pt0 - (_X0 * (dDHanger - 25)) - (_Z0 * ((.5 * _H0 )-52)), _X0, _Y0, _Z0, U(1000), U(1000), U(1000), -1, 0, 1);

//Subtract BdCutSides2 from both sides
bdRight.subPart (BdCutSides2); bdRight.vis();
bdLeft.subPart (BdCutSides2); bdLeft.vis();

//Pick and display points for flange angle to subtract
Point3d pt1 = pt2Top - _Y0*dWFlange; pt1.vis(2);
Point3d pt2 = pt2Top - _Y0*32 -_Z0*40; pt2.vis(2);
Point3d pt3 = pt2 - _Y0*50; pt3.vis(2);

PLine pl1(pt1,pt2,pt3);
pl1.close();

//Create body and subtract from bdRFlange1
Body BdCutFlange(pl1,-_X0*dTHanger);
bdRFlange1.subPart(BdCutFlange);bdRFlange1.vis();

//Pick and display points for flange angle to subtract
Point3d pt4 = pt1Top + _Y0*dWFlange; pt4.vis(2);
Point3d pt5 = pt1Top + _Y0*32 -_Z0*40; pt5.vis(2);
Point3d pt6 = pt5 + _Y0*50; pt6.vis(2);

PLine pl2(pt4,pt5,pt6);
pl2.close();

//Create body and subtract from bdLFlange1
Body BdCutFlange2(pl2,-_X0*dTHanger);
bdLFlange1.subPart(BdCutFlange2);bdLFlange1.vis();

//Unite all bodys
bdBottom.addPart (bdRight);
bdBottom.addPart (bdLeft);
bdBottom.addPart (bdRFlange);
bdBottom.addPart (bdLFlange);
bdBottom.addPart (bdRFlange1);
bdBottom.addPart (bdLFlange1);
bdBottom.addPart (bdRightFace);
bdBottom.addPart (bdLeftFace);

//Create metalpart from body
MetalPart mpHanger(bdBottom);

//Map properties to dxa file
Map itemMapFixing= Map();


//Assign to elementlayer and group
Element el = _Beam0.element();
if( el.bIsValid() ){
      assignToElementGroup(el, TRUE, 0, 'E');
	itemMapFixing.setString("WIDTH", dWHanger);
	itemMapFixing.setString("HEIGHT", dHHanger);
	itemMapFixing.setString("TYPE", sType);
	itemMapFixing.setString("BEAM", handle);
	ElemItem itemFixing(1, "SP4HANGER", _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);

}
else{
	// assignment to a layer
	if (sLayerGroup != "")
	{
		Entity ent = _Beam[0]; // assign your entity here
		// find group name
		int bFound;
		Group grAll[] = Group().allExistingGroups();
		for (int i=0;i<grAll.length();i++)
			if (grAll[i].name() == sLayerGroup)
			{
				bFound=true;
				grAll[i].addEntity(_ThisInst,TRUE,0,'T');
				break; 
			}
	 
		// no valid groupname found, assuming it is a layername
		if (!bFound)
		{
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	 
			// group assignment via entity
			String sGroupChars[] = { 'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++) 
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
			}
			// create a new layer and/or assign it to it
	 		else
			assignToLayer(sLayerGroup);
		}
	}
	
	
	//assignToLayer("");

    //  assignToLayer("0~HSB10Q+E0~");
	itemMapFixing.setString("ITEMNAME", "SP4HANGER");
	itemMapFixing.setString("ZONE", "1");	
	itemMapFixing.setDouble("X",_Pt0.X());
	itemMapFixing.setDouble("Y",_Pt0.Y());	
	itemMapFixing.setString("WIDTH", dWHanger);
	itemMapFixing.setString("HEIGHT", dHHanger);
	itemMapFixing.setString("TYPE", sType);
	itemMapFixing.setString("BEAM", handle);
	
	Map hangerMap = Map();
	hangerMap .appendMap("EXTDATA", itemMapFixing);
	Element el2;
	dxaExportObject("ITEM",hangerMap ,el2,TRUE);
	
}

Display dp(-1);
dp.textHeight(U(75));
dp.draw(sType, ptSettingOut, _X0, _Y0, -2, -2, _kDevice);



























#End
#BeginThumbnail
























#End
