#Version 8
#BeginDescription
Last modified by: 
Mick Kelly (mk@hsb-cad.com)
01.07.2008  -  version 1.1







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
* date: 01.07.2008
* version 1.0: Release Version
*
* Created by: Mick Kelly (mk@hsb-cad.com)
* date: 01.07.2008
* version 1.1: Release Version
*
*/

Unit (1, "mm");

String strLevel[0];
double dHeight[0];

PropString sHouse0(0, "00_GF-Joists", T("GF Floor Joists"));strLevel.append(sHouse0);
PropDouble dHeight0 (0, 0, T("Height 1"));dHeight.append(dHeight0);

PropString sHouse1(1, "00_GF-Soleplates", T("GF Soleplate"));strLevel.append(sHouse1);
PropDouble dHeight1 (1, 0, T("Height 2"));dHeight.append(dHeight1);

PropString sHouse2(2, "00_GF-Layouts", T("GF Walls"));strLevel.append(sHouse2);
PropDouble dHeight2 (2, 0, T("Height 3"));dHeight.append(dHeight2);

PropString sHouse3(3, "00_GF-Headbinder", T("GF Headbinder"));strLevel.append(sHouse3);
PropDouble dHeight3 (3, 0, T("Height 4"));dHeight.append(dHeight3);

PropString sHouse4(4, "00_GF-Spandrals", T("GF Spandrals"));strLevel.append(sHouse4);
PropDouble dHeight4 (4, 0, T("Height 5"));dHeight.append(dHeight4);

PropString sHouse5(5, "01_1F-Joists", T("1F Floor Joists"));strLevel.append(sHouse5);
PropDouble dHeight5 (5, 0, T("Height 6"));dHeight.append(dHeight5);

PropString sHouse6(6, "01_1F-Locating Plate", T("1F Locating Plate"));strLevel.append(sHouse6);
PropDouble dHeight6 (6, 0, T("Height 7"));dHeight.append(dHeight6);

PropString sHouse7(7, "01_1F-Layout", T("1F Walls"));strLevel.append(sHouse7);
PropDouble dHeight7 (7, 0, T("Height 8"));dHeight.append(dHeight7);

PropString sHouse8(8, "01_1F-Headbinder", T("1F Headbinder"));strLevel.append(sHouse8);
PropDouble dHeight8 (8, 0, T("Height 9"));dHeight.append(dHeight8);

PropString sHouse9(9, "01_1F-Spandrals", T("1F Spandrals"));strLevel.append(sHouse9);
PropDouble dHeight9 (9, 0, T("Height 10"));dHeight.append(dHeight9);

PropString sHouse10(10, "02_2F-Joists", T("2F Floor Joists"));strLevel.append(sHouse10);
PropDouble dHeight10 (10, 0, T("Height 11"));dHeight.append(dHeight10);

PropString sHouse11(11, "02_2F-Locating Plate", T("2F Locating Plate"));strLevel.append(sHouse11);
PropDouble dHeight11 (11, 0, T("Height 12"));dHeight.append(dHeight11);

PropString sHouse12(12, "02_2F-Layout", T("2F Walls"));strLevel.append(sHouse12);
PropDouble dHeight12 (12, 0, T("Height 13"));dHeight.append(dHeight12);

PropString sHouse13(13, "02_2F-Headbinder", T("2F Headbinder"));strLevel.append(sHouse13);
PropDouble dHeight13 (13, 0, T("Height 14"));dHeight.append(dHeight13);

PropString sHouse14(14, "02_2F-Spandrals", T("2F Spandrals"));strLevel.append(sHouse14);
PropDouble dHeight14 (14, 0, T("Height 15"));dHeight.append(dHeight14);

PropString sHouse15(15, "03_3F-Joists", T("3F Floor Joists"));strLevel.append(sHouse15);
PropDouble dHeight15 (15, 0, T("Height 16"));dHeight.append(dHeight15);

PropString sHouse16(16, "03_3F-Locating Plate", T("3F Locating Plate"));strLevel.append(sHouse16);
PropDouble dHeight16 (16, 0, T("Height 17"));dHeight.append(dHeight16);

PropString sHouse17(17, "03_3F-Layout", T("3F Walls"));strLevel.append(sHouse17);
PropDouble dHeight17 (17, 0, T("Height 18"));dHeight.append(dHeight17);

PropString sHouse18(18, "03_3F-Headbinder", T("3F Headbinder"));strLevel.append(sHouse18);
PropDouble dHeight18 (18, 0, T("Height 19"));dHeight.append(dHeight18);

PropString sHouse19(19, "03_3F-Spandrals", T("3F Spandrals"));strLevel.append(sHouse19);
PropDouble dHeight19 (19, 0, T("Height 20"));dHeight.append(dHeight19);

PropString sHouse20(20, "Roof Plane Input", T("Roof Planes"));strLevel.append(sHouse20);
PropDouble dHeight20 (20, 0, T("Height 21"));dHeight.append(dHeight20);

/*
PropDouble dTh (0, U(2), T("Thickness"));
PropDouble dWi (1, U(36), T("Width"));
PropDouble dLe (2, U(100), T("Length"));
PropInt nQty (0, 1, T("Quantity"));

PropString sDispRep(0, "", T("Show in Disp Rep"));

String strAnchorModels[]={"SP240", "SP90","SPU90","SPU96","SPU240","SPA38","SPA50"};
PropString sModel(1, strAnchorModels,T("Model Type"));
*/

if (_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

Group grAll[] = Group().subGroups(TRUE); // if called from Group() with arg TRUE, returns all groups
//for (int a=0; a<grAll.length(); a++)
//{
	//reportNotice("\n" + grAll[a].name() );
//}
//reportNotice("\n"); 
Group grHouses[] = Group().subGroups(FALSE); // if called from Group() with arg FALSE, returns all house level groups
for (int h=0; h<grHouses.length(); h++)
{
	String strName = grHouses[h].name();
	int nLocation=-1;
	nLocation=strLevel.find(strName, -1);
	if (nLocation>-1)
	{
	double dHeightGroup=dHeight[nLocation];
	//reportNotice("\n" + grHouses[h].name() );
	//reportNotice(" -- "+grHouses[h].dFloorHeight());
	
	
		Group grFloors[] = grHouses[h].subGroups(FALSE); // returns all floors of this level
		//reportNotice(" -- "+grHouses[h].dFloorHeight());
		for (int f=0; f<grFloors.length(); f++)
		{
			grFloors[f].setDFloorHeight(dHeightGroup);
			//reportNotice("\n   "+grFloors[f].name() );
			//reportNotice(" -- "+grFloors[f].dFloorHeight());
			//Group grElem[] = grFloors[f].subGroups(FALSE); // returns all third level groups of this level
			//for (int e=0; e<grElem.length(); e++)
			//{
				//reportNotice("\n   "+grElem[e].namePart(2) );
				//if (grElem[e].elementLinked().bIsValid())
				//{
					// it is an element
				//	reportNotice("***");
				//}
			//}
		}
	}
}

//eraseInstance(); // do not add this on to the DB
//return;




#End
#BeginThumbnail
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
"_]D`
`

#End
