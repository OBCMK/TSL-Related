#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.08.2008  -  version 1.0

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 0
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
* date: 25.05.2009
* version 1.0:	Pilot version
*
*/

PropDouble dWidthBmCut(0, U(8,.3), T("Width"));
PropDouble dDepthBmCut(1, U(30,1.2), T("Depth"));

if( _bOnDbCreated ){
	_Element.append(_Beam0.element());
}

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


#End
#BeginThumbnail




#End
