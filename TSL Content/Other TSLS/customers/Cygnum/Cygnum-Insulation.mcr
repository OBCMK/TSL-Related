#Version 7
#BeginDescription
This tsl takes care of the insulation. It inserts a tsl (hsbInsulation) for each element.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 070220 (v1.0)
* Change: First revision
*
*/


U(1,"mm");

//Properties
double dArThick[0];
for (int i = 0; i < 17; i++)
	dArThick.append(U(20) + i * U(5));
	
PropDouble dThick(0,dArThick,T("Insulation Thickness"));
PropDouble dMinWidth(1,U(20),T("Minimal Width"));
	
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

PropDouble dWDecrease(2,0,T("Decrease overall width of all insulation sheets"));
PropDouble dHDecrease(3,0,T("Decrease overall height of all insulation sheets"));

//Declare tsl props
TslInst tsl;
	
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[1];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
		
lstPropDouble.append(dThick);
lstPropDouble.append(dMinWidth);		
lstPropDouble.append(dWDecrease);
lstPropDouble.append(dHDecrease);
lstPropInt.append(nColor);
lstPropString.append(sDimStyle);	

//Create tslInst's
for (int i = 0; i < _Element.length(); i++){	
	lstEnts[0] = _Element[i];	
	tsl.dbCreate("hsbInsulation", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
		lstPropInt, lstPropDouble,lstPropString );
}	


#End
#BeginThumbnail

#End
