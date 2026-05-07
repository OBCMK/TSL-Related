#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
29.11.2007  -  version 1.0 Release
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 29.11.2007
* version 1.0: Release Version
*
*/

//on insert
if(_bOnInsert)
{
	PrEntity ssE("\n" + T("Select a set of Elements"),ElementWall());
	
	if (ssE.go())
		_Element = ssE.elementSet();
		
	// declare tsl props
	TslInst tsl;
	
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
			
	for (int i = 0; i < _Element.length(); i++){	
		lstEnts[0] = _Element[i];	
		tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString );
	}	
		
	eraseInstance();
	return;
}


// declare standards
if (_Entity.length() < 1)
{
	eraseInstance();
	return;	
}
	
Entity ent = _Entity[0];
ElementWall el = (ElementWall)ent;
if (!el.bIsValid()) return;

CoordSys cs;
Point3d ptOrg;
Vector3d vx,vy,vz;

cs = el.coordSys();
_Pt0 = ptOrg = cs.ptOrg();
vx=cs.vecX();
vy=cs.vecY();
vz=cs.vecZ();

PLine plOut=el.plOutlineWall();

Display dp(-1);
dp.draw(plOut);

Map mp = Map();
 
plOut.convertToLineApprox(0.1);
Point3d points[] = plOut.vertexPoints(FALSE);
mp.setPoint3dArray("COORD3", points);

dxaExportObject("TRACK",mp,el,FALSE);


ElemItem itemTRACK(1, "TRACK", _Pt0, _ZW, mp);
itemTRACK.setShow(_kNo);
el.addTool(itemTRACK);
	
_ThisInst.assignToElementGroup(el, FALSE, 0, 'T');


#End
#BeginThumbnail


#End
