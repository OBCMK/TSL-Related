#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
24.03.2008  -  version 0.9


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 9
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 27.02.2008
* version 0.1: Pilot version
*
* date: 28.02.2008
* version 0.2: Show the List of Profiles, grippoints to apply the tool.
*
* date: 07.03.2008
* version 0.3: _Pt0 can be move without effect on the GripPoints.
*
* date: 19.03.2008
* version 0.4: Display the Profile Codes.
* version 0.5: Get the vectors from the Opening TSL.
*
* date: 20.03.2008
* version 0.6: Get the Valid Profiles for a Filling.
*
* date: 23.03.2008
* version 0.7: BugFix with the Origin Point of the Profile.
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.03.2008
* version 0.8: Show code instead of name; align it inside the opening; trigger corner tsl to re-execute
* version 0.9: Store the Information of the Profile on the Map of the beam
*/

Unit (1, "mm");

String sArCode[0];
String sArName[0];
String sArDescription[0];
PLine plArProfile[0];
Map mpAllShapes[0];

String sValidProfiles[0];
if (_Map.hasMap("ValidProfiles"))
{
	Map mp=_Map.getMap("ValidProfiles");
	for (int i=0; i<mp.length(); i++)
	{
		sValidProfiles.append(mp.getString(i));
	}
}

//Read the information of the profiles from the map
Map mpRead;
mpRead.readFromXmlFile(_kPathHsbCompany+"\\hsbOpening\\ProfileCatalog.xml");

String sFilter=""; // Filter that can be use to show only the valid profiles for that filling


for (int i=0; i<mpRead.length(); i++)
{
	if (mpRead.hasMap(i))
	{
		Map mpShape=mpRead.getMap(i);
		if (mpShape.hasString("Code") && mpShape.hasString("Name"))
		{
			String strCode=mpShape.getString("Code");
			if (sValidProfiles.find(strCode, -1)!=-1)
			{
				sArCode.append(strCode);
				sArName.append(mpShape.getString("Name"));
				sArDescription.append(mpShape.getString("Desccription"));
				plArProfile.append(mpShape.getPLine("PLine"));
				mpAllShapes.append(mpShape);
			}
		}
	}
}

if (sArName.length()<1)
{
	eraseInstance();
	return;
}

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

PropString sProfiles (1, sArName, T("Profile Name"));
int nProfile = sArName.find(sProfiles,0);

PropInt nColor (0, 1, T("Color"));


if (_bOnInsert)
{
	_Beam.append(getBeam(T("Select a Beam")));
	_PtG.append(getPoint(T("Select First Point")));
	_PtG.append(getPoint(T("Select Second Point")));
	
	if (_PtG.length()<2)
	{
		reportMessage(T("Not enougth points to Apply the Profile Tool"));
		eraseInstance();
		return;
	}
	
	Line lnX (_Beam[0].ptCen(), _Beam[0].vecX());
	_PtG=lnX.projectPoints(_PtG);
	_Pt0=LineSeg(_PtG[0], _PtG[1]).ptMid();
	_Pt0=lnX.closestPointTo(_Pt0);
	_Map.setPoint3d("ptOrigin", _Pt0, _kAbsolute);
	return;
}

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}
if (_PtG.length()<2)
{
	eraseInstance();
	return;
}

if (_Entity.length()<1)
{
	eraseInstance();
	return;
}
Entity ent=_Entity[0];
setDependencyOnEntity(ent);

Entity arETools[] = _Beam[0].eToolsConnected();
for( int i=0;i<arETools.length();i++ ){
	TslInst tsl = (TslInst)arETools[i];
	if( tsl.bIsValid() ){
		tsl.transformBy(_XW * 0);
		//reportNotice(tsl.scriptName());
	}
}

Vector3d vXOp;
Vector3d vYOp;
Vector3d vZOp;
Vector3d VecNormalTool;
if (_Map.hasVector3d("VecX") && _Map.hasVector3d("VecY") && _Map.hasVector3d("VecZ") && _Map.hasVector3d("VecNormalTool"))
{
	vXOp=_Map.getVector3d("VecX");
	vYOp=_Map.getVector3d("VecY");
	vZOp=_Map.getVector3d("VecZ");
	VecNormalTool=_Map.getVector3d("VecNormalTool");
}
else
{
	eraseInstance();
	return;
}
//Vector3d vZOp=_ZW; // This value need to be get from the Opening TSL.
//Vector3d VecNormalTool=_YW; // This value need to be get from the Opening TSL.

Beam bm=_Beam[0];
Point3d ptCenter=bm.ptCen();

Line lnX (ptCenter, bm.vecX());
_Pt0=lnX.closestPointTo(_Pt0);
_PtG=lnX.projectPoints(_PtG);


if (_Map.hasPoint3d("ptOrigin"))
{
	Point3d ptReference=_Map.getPoint3d("ptOrigin");
	if ((_Pt0-ptReference).length()>U(0.01))
	{
		Vector3d vMove=_Pt0-ptReference;
		for (int i=0; i<_PtG.length(); i++)
		{
			_PtG[i]=_PtG[i]-vMove;
		}
	}
}

_Map.setPoint3d("ptOrigin", _Pt0, _kAbsolute);
//if(_kNameLastChangedProp == "_Pt0")


Point3d pt1=_PtG[0];
Point3d pt2=_PtG[1];

Vector3d vXBeam=pt1-pt2;
double dLen=(pt1-pt2).length();
vXBeam.normalize();

//Vector3d VecNormalTool= -bm.vecY();

Vector3d vXTool=vXBeam.crossProduct(VecNormalTool);

Point3d ptTool=pt2+VecNormalTool*(bm.dD(VecNormalTool)*0.5)-vXTool*(bm.dD(vXTool)*0.5);
ptTool.vis();

PLine plProfile=plArProfile[nProfile];
Point3d ptVertex[]=plProfile.vertexPoints(TRUE);

if (ptVertex.length()<2)
{
	eraseInstance();
	return;
}

ptVertex.append(ptVertex[ptVertex.length()-1]+_YW * U(100));
ptVertex.append(ptVertex[0]+_YW * U(100));

PLine plTool(_ZW);
for (int i=0; i<ptVertex.length(); i++)
{
	plTool.addVertex(ptVertex[i]);
}
plTool.close();

Point3d ptOrgProfile=mpAllShapes[nProfile].getPoint3d("PtStartProfile");
//Point3d ptOrgProfile=mpAllShapes[nProfile].getPoint3d("PtOrigen");
Vector3d vxProfile=mpAllShapes[nProfile].getVector3d("VecX");
Vector3d vyProfile=mpAllShapes[nProfile].getVector3d("VecY");
Vector3d vzProfile=mpAllShapes[nProfile].getVector3d("VecZ");

vXTool.vis(_Pt0, 1);
VecNormalTool.vis(_Pt0, 3);
vXBeam.vis(_Pt0, 150);
CoordSys csTool;
csTool.setToAlignCoordSys(ptOrgProfile, vxProfile, vyProfile, vzProfile, ptTool, vXTool, VecNormalTool, vXBeam);
//Transform by
Body bdProfile(plTool, _ZW * dLen, 1);
bdProfile.transformBy(csTool);
bdProfile.vis(1);
SolidSubtract sosu(bdProfile);
sosu.cuttingBody().vis();
bm.addTool(sosu);

Display dp(nColor);
dp.dimStyle(sDimStyle);
LineSeg ls (_Pt0, _Pt0+VecNormalTool*U(70));
dp.draw(ls);
//dp.draw("ASD", _Pt0, vXOp, vYOp, 1, 0);
int nSignFlagX = 1;
if( VecNormalTool.dotProduct(vXOp) < -.1 ){
	nSignFlagX = -1;
}
int nSignFlagY = 1;
if( VecNormalTool.dotProduct(vYOp) < -.1 ){
	nSignFlagY = -1;
}
dp.draw(sArCode[nProfile], _Pt0+VecNormalTool*U(70), vXOp, vYOp, nSignFlagX * 1.1, nSignFlagY * 1.1, _kDevice);

Map mpToolInfo;
mpToolInfo.setString("Profile", sProfiles);
mpToolInfo.setInt("Color", nColor);
bm.setSubMap("mpToolInfo", mpToolInfo);
#End
#BeginThumbnail



#End
