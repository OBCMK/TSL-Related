#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
27.06.2008  -  version 1.0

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
*  Copyright (C) 2008 by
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
* date: 27.06.2008
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

PropString sDimStyleOutside(0, _DimStyles, T("Dimension Style"));
PropDouble dOffset (0, U(50), "Offset");

PropString sGrpNm1(1, "00_GF-Soleplates", T("House Level group name"));
sGrpNm1.setDescription("");
PropString sGrpNm2(2, "GF-Soleplates", T("Floor Level group name"));
sGrpNm2.setDescription("");
PropString sDispRepOp(3, "", T("Show Opening Dim in Disp Rep"));

if (_bOnInsert) {
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	_Pt0=getPoint("Select First Point");
	Point3d ptLast = _Pt0;
	while (1)
	{  	
		PrPoint ssP2("\nSelect next point",ptLast);  	
		if (ssP2.go()==_kOk)
		{ // do the actual query  	
			ptLast = ssP2.value(); // retrieve the selected point
			_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG  	
		}  	
		else { // no proper selection  	
			break; // out of infinite while  	
		} 
	} 	
	return;
}


//-----------------------------------------------------------------------------------------------------------------------
//                                                 Add selected beams to local array arBm

if (_PtG.length()<1)
{
	eraseInstance();
	return;
}

Vector3d vx=_XW;
Vector3d vy=_YW;
Vector3d vz=_ZW;
Vector3d vText=_YW;

if (_Map.hasVector3d("vx"))
	vx=_Map.getVector3d("vx");
if (_Map.hasVector3d("vy"))
	vy=_Map.getVector3d("vy");
if (_Map.hasVector3d("vz"))
	vz=_Map.getVector3d("vz");
if (_Map.hasVector3d("vText"))
	vText=_Map.getVector3d("vText");

Point3d ptToDim[0];
ptToDim.append(_Pt0);
ptToDim.append(_PtG);

Display dp(-1);
dp.dimStyle(sDimStyleOutside);

Vector3d vecRead =vx+vy;
vecRead.normalize();

DimLine dimLine(_Pt0+vy*dOffset, vx, vText);
Dim dim(dimLine, ptToDim, "<>", "<>", _kDimDelta);
dim.setDeltaOnTop(TRUE);
dp.draw(dim);

//String strLevelName=sGrpNm2+"_1";
Group grpSolePlate(sGrpNm1 + "\\" + sGrpNm2);
grpSolePlate.addEntity(_ThisInst, TRUE);





#End
#BeginThumbnail


#End
