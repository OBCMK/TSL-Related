#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
22.07.2008  -  version 1.2




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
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
* date: 07.02.2008
* version 0.1: Pilot version
* date: 08.02.2008
* version 0.2: Add the 'Delete Combination' to the context menu
* date: 27.03.2008
* version 0.3: Layout change
* date: 06.06.2008
* version 1.0: Update
* date: 30.06.2008
* version 1.1: Update after testing UN
* date: 22.07.2008
* version 1.2: 	Update during test on location 21.7.2008
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Row height
PropDouble dRowHeight(0, U(100), T("Row height"));
dRowHeight.setReadOnly(TRUE);
//Column width
PropDouble dColumnWidth(1, U(1000), T("Column width"));
dColumnWidth.setReadOnly(TRUE);

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
sDimStyle.setReadOnly(TRUE);

//Color
PropInt nContentColor(0, -1, T("Content color"));
nContentColor.setReadOnly(TRUE);

//Display
Display dp(nContentColor);
dp.dimStyle(sDimStyle);

//Read _Map
//Get ptOrg
if( _Map.hasPoint3d("ptOrg") ){
	_Pt0 = _Map.getPoint3d("ptOrg");
}
//Get combination tsl
TslInst tslCombination;
if( _Map.hasEntity("Combination") ){
	Entity ent = _Map.getEntity("Combination");
	tslCombination = (TslInst)ent;
}
TslInst tslTable;
if( _Map.hasEntity("Table") ){
	Entity ent = _Map.getEntity("Table");
	tslTable = (TslInst)ent;
}
//Check if we have a valid combination tsl
if( !tslCombination.bIsValid() ){
	eraseInstance();
	return;
}

//Add recalc trigger to the context menu.
String sDeleteCombination = T("Delete Combination");
addRecalcTrigger(_kContext, sDeleteCombination );
if( _kExecuteKey == sDeleteCombination ){
	//Delete combination
	tslCombination.dbErase();
	
	//Trigger table
	tslTable.transformBy(_XW * 0);
	
	//Delete this instance
	eraseInstance();
	return;
}

//Get mpa of combination tsl
Map mapCombination = tslCombination.map();
Point3d ptTxt = _Pt0 - _YW * .5 * dRowHeight;
dp.draw(mapCombination.getString("Combination type"), ptTxt + _XW * 0.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getString("Element 1"), ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getString("Element 2"), ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getDouble("Width"), ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getDouble("Optimized Width"), ptTxt + _XW * 4.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getDouble("Length"), ptTxt + _XW * 5.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(mapCombination.getDouble("Optimized Length"), ptTxt + _XW * 6.5 * dColumnWidth, _XW, _YW, 0, 0);






#End
#BeginThumbnail





#End
