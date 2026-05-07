#Version 8
#BeginDescription
This TSL places a groove on both sides of a split in a beam of an element.
Use it in combination with the 'Log split Wall' command, select 'TSL (macro)' in the 'Automatic wall splitting' tab and load this TSL in the 'TSL connections' tab.

#End
#Type E
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 28.08.2008
* version 1.0:	Pilot version
* date: 25.03.2009
* version 1.1:	Add output for database
*Changed by: Joanne Simpson (js@hsb-cad.com)
*date: 10.06.2009
* version 1.2:	Changed TSL type to E due to changes made in hsbCAD14.1
*adding the correct type of TSL instance
*/

PropDouble dWidthBmCut(0, U(8,.3), T("Width"));
PropDouble dDepthBmCut(1, U(20,1.2), T("Depth"));

if( _Beam.length() != 2 ){
	eraseInstance();
	return;
}

//Selected beams
Beam bmLeft = _Beam[0];
Beam bmRight = _Beam[1];

//CoordSys
CoordSys csBm = bmLeft.coordSys();
Vector3d vxBm = bmLeft.vecX();
Vector3d vzBm = _ZW;
Vector3d vyBm = vzBm.crossProduct(vxBm);

//beamHeight
double dBmH = bmLeft.dD(vzBm);

//Apply beamcut to both beams
BeamCut bmCut(_Pt0 - vxBm * dDepthBmCut, vxBm, vyBm, vzBm, 2 * dDepthBmCut, dWidthBmCut, 2 * dBmH, 1, 0, 0);
bmLeft.addTool(bmCut);
bmRight.addTool(bmCut);

//Display
Display dp(-1);
dp.draw(PLine(_Pt0 - vzBm * .5 * dBmH, _Pt0 + vzBm * .5 * dBmH));

if( bmLeft.element().bIsValid() ){
	Element el=bmLeft.element();
	
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", "Groove used to calculate the silicone");
	itemMapFixing.setString("POSNUM", "");
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",1); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER","");
	ElemItem itemFixing(1, "Groove", _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}




#End
#BeginThumbnail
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
#/__9
`


#End
