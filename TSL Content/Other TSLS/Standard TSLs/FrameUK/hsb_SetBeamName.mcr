#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
17.01.2011  -  version 1.25
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 25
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
* date: 27.05.2008
* version 1.0: Release Version
*
* date: 27.05.2008
* version 1.1: allow to set the color
*
* date: 17.09.2008
* version 1.2: allow to set the color
*
* date: 09.10.2008
* version 1.3: bugfix
*
* date: 17.10.2008
* version 1.4: Set the Grade an the Matarial of the Beams... except Header
*
* date: 29.06.2009
* version 1.5: Set the Grade of All the timbers... except Header
*
* date: 20.07.2009
* version 1.6: Always set the module names and dont set the color if it's not
*
* date: 01.09.2009
* version 1.7: Exclude the locating plate from the list and set it as typenotset
*
* date: 11.09.2009
* version 1.8: Set beams with id 91&92 to be supporting beam type
*
* date: 01.10.2009
* version 1.9: Add beam Type Locating Plate and BugFix when it's insert on model space and one of the walls it's not frame.
*
* date: 12.11.2009
* version 1.10: Packer type added and added the sequence number for automatic execution
*
* date: 11.03.2010
* version 1.11: Add Compatibility for superframe
*
* date: 18.05.2010
* version 1.13: Fix with Sequence and erase Instance
*
* date: 16.07.2010
* version 1.14: Set the Grade only to the beams that doesnt have it assign.
*
* date: 25.07.2010
* version 1.15: Set the Information only to the beams that doesnt have it assign.
*
* date: 27.07.2010
* version 1.16: Bugfix
*
* date: 05.08.2010
* version 1.18: Add beam Type Vent
*
* date: 13.09.2010
* version 1.19: Set Diferent Names base on Codes
*
* date: 19.10.2010
* version 1.20: Set the sublabel of the beam with the group of the element
*
* date: 08.11.2010
* version 1.21: Add Beam type _kSFVeryTopPlate to the beam with code V
*
* date: 15.11.2010
* version 1.22: Match the name properties with the name by code
*
* date: 16.11.2010
* version 1.23: Add the option to add the wall type to the sublabel fild of the beams
*
* date: 17.01.2011
* version 1.25: Add and array that allow us to exclude some beams by code
*/

_ThisInst.setSequenceNumber(100);

Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};

PropString sColor(0, sArNY, T("Set Default Color"),0);
sColor.setDescription(T("Set All the beam with Default Color"));
int bColor = sArNY.find(sColor,0);

PropString sModule(1, sArNY, T("Set Module Beam with Default Color"),0);
sModule.setDescription(T("Overwrite the Module Beam Color"));
int bModule = sArNY.find(sModule,0);

PropString sSetInfo(23, sArNY, T("Set Information Field"),1);
sSetInfo.setDescription(T("Set the information field if it doesnt have any"));
int bSetInfo = sArNY.find(sSetInfo,0);

PropString sSetLabel(26, sArNY, T("Set subLabel with Group Name"),1);
sSetLabel.setDescription(T("Set the sublabel field with the name of the group that the wall belongs to"));
int bSetLabel = sArNY.find(sSetLabel,0);

PropString sWallType(27, sArNY, T("Append Wall Type to subLabel"),1);
sWallType.setDescription(T("Append the wall type after the group to the sublabel field of every beam"));
int bWallType = sArNY.find(sWallType,0);

PropInt nColorDef (0, 7, T("Default Color"));
nColorDef.setDescription("");

int nBmType[0];
String sBmName[0];
int nColor[0];

PropString sbmName00(2, "LINTOL PACKERS", T("Jack Over Opening"));
PropString sbmName01(3, "SILL STUDS", T("Jack Under Opening"));
PropString sbmName02(4, "CRIPPLE", T("Cripple Stud"));
PropString sbmName03(5, "HEADER PLATE", T("Transom"));
PropString sbmName04(6, "STUD", T("King Stud"));
PropString sbmName05(7, "SILL", T("Sill"));
PropString sbmName06(8, "TOP PLATE", T("Angled TopPlate Left"));
PropString sbmName07(9, "TOP PLATE", T("Angled TopPlate Right"));
PropString sbmName08(10, "TOP PLATE", T("TopPlate"));
PropString sbmName09(11, "BOTTOM PLATE", T("Bottom Plate"));

PropString sbmName10(12, "BLOCKING", T("Blocking"));
PropString sbmName11(13, "CRIPPLE", T("Supporting Beam"));
PropString sbmName12(14, "STUD", T("Stud"));
PropString sbmName13(15, "STUD", T("Stud Left"));
PropString sbmName14(16, "STUD", T("Stud Right"));
PropString sbmName15(17, "LINTOL", T("Header"));
PropString sbmName16(18, "BRACE", T("Brace"));
PropString sbmName17(19, "LOCATING PLATE", T("Locating Plate"));
PropString sbmName18(20, "PACKER", T("Packer"));
PropString sbmName19(21, "SOLEPLATE", T("SolePlate"));

PropString sbmName20(24, "VERY TOP PLATE", T("HeadBinder/Very Top Plate"));
PropString sbmName21(25, "VENT", T("Vent"));

PropString sGradeToSet(22, "C16", T("Grade"));;

if(_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialogOnce();
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


nBmType.append(_kSFJackOverOpening);			sBmName.append(sbmName00);				nColor.append(32);
nBmType.append(_kSFJackUnderOpening);			sBmName.append(sbmName01);				nColor.append(32);
nBmType.append(_kCrippleStud);					sBmName.append(sbmName02);				nColor.append(32);
nBmType.append(_kSFTransom);						sBmName.append(sbmName03);				nColor.append(32);
nBmType.append(_kKingStud);						sBmName.append(sbmName04);				nColor.append(32);
nBmType.append(_kSill);								sBmName.append(sbmName05);				nColor.append(32);
nBmType.append(_kSFAngledTPLeft);				sBmName.append(sbmName06);				nColor.append(32);
nBmType.append(_kSFAngledTPRight);				sBmName.append(sbmName07);				nColor.append(32);
nBmType.append(_kSFTopPlate);						sBmName.append(sbmName08);				nColor.append(32);
nBmType.append(_kSFBottomPlate);					sBmName.append(sbmName09);				nColor.append(32);

nBmType.append(_kSFBlocking);						sBmName.append(sbmName10);				nColor.append(32);
nBmType.append(_kSFSupportingBeam);			sBmName.append(sbmName11);				nColor.append(32);
nBmType.append(_kStud);							sBmName.append(sbmName12);				nColor.append(32);
nBmType.append(_kSFStudLeft);						sBmName.append(sbmName13);				nColor.append(32);
nBmType.append(_kSFStudRight);					sBmName.append(sbmName14);				nColor.append(32);
nBmType.append(_kHeader);							sBmName.append(sbmName15);				nColor.append(32);
nBmType.append(_kBrace);							sBmName.append(sbmName16);				nColor.append(32);
nBmType.append(_kLocatingPlate);					sBmName.append(sbmName17);				nColor.append(32);
nBmType.append(_kSFPacker);						sBmName.append(sbmName18);				nColor.append(32);
nBmType.append(_kSFSolePlate);					sBmName.append(sbmName19);				nColor.append(32);

nBmType.append(_kTopPlate);						sBmName.append(sbmName20);				nColor.append(32);
//nBmType.append(_kSFVeryTopPlate);				sBmName.append(sbmName20);				nColor.append(32);
nBmType.append(_kSFVent);							sBmName.append(sbmName21);				nColor.append(32);
//nBmType.append(_kBlocking);						sBmName.append("BLOCKING");				nColor.append(32);
nBmType.append(_kLog);								sBmName.append("BOX BLOCK");			nColor.append(6);

String sBmID[0];
int nBmTypeByID[0];
sBmID.append("91");					nBmTypeByID.append(_kSFSupportingBeam);
sBmID.append("92");					nBmTypeByID.append(_kSFSupportingBeam);
sBmID.append("93");					nBmTypeByID.append(_kSill);
sBmID.append("142");				nBmTypeByID.append(_kSFPacker);
sBmID.append("7102");				nBmTypeByID.append(_kSFTransom);
sBmID.append("102");				nBmTypeByID.append(_kSFTransom);
sBmID.append("7103");				nBmTypeByID.append(_kSFTransom);

String sbmCode[0];
int nBmTypeByCode[0];
String nBmNameByCode[0];
sbmCode.append("V");				nBmTypeByCode.append(_kTopPlate);			nBmNameByCode.append(sbmName20);
sbmCode.append("D");				nBmTypeByCode.append(_kSFBlocking);		nBmNameByCode.append(sbmName10);
sbmCode.append("H");				nBmTypeByCode.append(_kHeader);				nBmNameByCode.append(sbmName15);

String sBmCodeExclude[0];
//sBmCodeExclude.append("H");

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),ElementWall());
 	if (ssE.go())
	{
 		Element ents[0];
 		ents = ssE.elementSet();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			ElementWall el = (ElementWall) ents[i];
 			_Element.append(el);
 		 }
 	}
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

setDependencyOnEntity(_Element[0]);

int nErase=TRUE;

for (int e=0; e<_Element.length(); e++)
{
	ElementWall el=(ElementWall) _Element[e];
	if (!el.bIsValid())
		continue;
	Beam bmAll[]=el.beam();
	_Pt0=el.ptOrg();
	
	if (bmAll.length()<1)	
	{
		nErase=FALSE;
		continue;
	}
	
	String sGrade="";
	String sMat="";
	
	String sElType=el.code();
	
	Group groupName=el.elementGroup();
	String sGroupName=groupName.namePart(0)+"\\";
	sGroupName+=groupName.namePart(1);
	
	int nSetMat=TRUE;
	for (int i=0; i<bmAll.length(); i++)
	{
		String sID=bmAll[i].hsbId();
		int nLocationID=sBmID.find(sID, -1);
		
		if (nLocationID!=-1)
		{
			bmAll[i].setType(nBmTypeByID[nLocationID]);
		}
		
		String sCode=bmAll[i].beamCode().token(0);
		int nLocationCode=sbmCode.find(sCode, -1);
		
		if (nLocationCode!=-1)
		{
			bmAll[i].setType(nBmTypeByCode[nLocationCode]);
		}
	}	
	
	for (int i=0; i<bmAll.length(); i++)
	{
		if ((bmAll[i].type()==_kStud || bmAll[i].type()==_kSFStudLeft )&& nSetMat)//|| bmAll[i].type()==_kSFStudLeft || bmAll[i].type()==_kSFStudRight
		{
			sGrade=bmAll[i].grade();
			sMat=bmAll[i].material();
			if (sMat != "" && sGrade!="")
			{
				nSetMat=FALSE;
				break;
			}
		}
	}
	
	if (sGrade=="")
	{
		sGrade=sGradeToSet;
	}

	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nBeamType=bm.type();
		
		String sCode=bmAll[i].beamCode().token(0);
		int nLocationCode=sbmCode.find(sCode, -1);
		
		int nExclude=sBmCodeExclude.find(sCode, -1);
		
		int nLocation=nBmType.find(nBeamType, -1);
		if (nLocation!=-1)
		{
			String sName=bm.name();
			sName.makeUpper();
			sName.trimLeft();
			sName.trimRight();
			if (sName=="LOCATING PLATE")
			{
				bm.setType(_kLocatingPlate);
			}
			else
			{
				if (nExclude==-1)
				{
					//Set the beam Name
					if (nLocationCode!=-1)//By Code
					{
						bm.setType(nBmTypeByCode[nLocationCode]);
					}
					else//By Type
					{
						bm.setName(sBmName[nLocation]);
					}
				}
			}
			if (bm.type()!=_kHeader)
			{
				if (sMat!="")
					bm.setMaterial(sMat);
			}

			//Set the Grade
			String sBmGrade=bm.grade();
			sBmGrade.trimLeft();
			sBmGrade.trimRight();
			if (sBmGrade=="")
				bm.setGrade(sGrade);
			
			//Set the information
			if (bSetInfo)
			{
				String sBmInfo=bm.information();
				sBmInfo.trimLeft();
				sBmInfo.trimRight();
				if (sBmInfo=="")
				{
					bm.setInformation(sBmName[nLocation]);
				}
			}
		
			String sModuleName=bm.module();
			sModuleName.trimLeft();
			sModuleName.trimRight();
			if (sModuleName=="" || bModule)
			{
				if (bColor)
				{
					bm.setColor(nColorDef);
				}
				else
				{
					bm.setColor(nColor[nLocation]);
				}
			}
		}
		else
		{
			
			String sName=bm.beamCode().token(1);
			sName.makeUpper();
			//reportNotice("YES"+sName);
			//if (bm.beamCode().token(0))
			if (sName!="")
				bm.setName(sName);
			if (bm.type()!=_kHeader)
			{
				if (sMat!="")
					bm.setMaterial(sMat);
			}
			
			//Set the Grade
			String sBmGrade=bm.grade();
			sBmGrade.trimLeft();
			sBmGrade.trimRight();
			if (sBmGrade=="")
				bm.setGrade(sGrade);
			
			//Set the information
			if (bSetInfo)
			{
				String sBmInfo=bm.information();
				sBmInfo.trimLeft();
				sBmInfo.trimRight();
				if (sBmInfo=="")
				{
					bm.setInformation(sName);
				}
			}
			
			String sModuleName=bm.module();
			sModuleName.trimLeft();
			sModuleName.trimRight();
			if (sModuleName=="" || bModule)
			{
				if (bColor)
				{
					bm.setColor(nColorDef);
				}
			}
		}
		
		if (bSetLabel)
		{
			bm.setSubLabel(sGroupName);
		}
		
		if (bWallType)
		{
			String sSubLabel=bm.subLabel();
			if (bSetLabel)
				bm.setSubLabel(sSubLabel+" "+sElType);
			else
				bm.setSubLabel(sElType);
		}
	}
	
	Sheet sh1[]=el.sheet(1);
	for (int i=0; i<sh1.length(); i++)
	{
		sh1[i].setName(sh1[i].material());
	}
	Sheet sh6[]=el.sheet(-1);
	for (int i=0; i<sh6.length(); i++)
	{
		sh6[i].setName(sh6[i].material());
	}
	Sheet sh2[]=el.sheet(2);
	for (int i=0; i<sh2.length(); i++)
	{
		sh2[i].setName(sh2[i].material());
	}

	Sheet sh7[]=el.sheet(-2);
	for (int i=0; i<sh7.length(); i++)
	{
		sh7[i].setName(sh7[i].material());
	}
	
	Sheet sh3[]=el.sheet(3);
	for (int i=0; i<sh3.length(); i++)
	{
		sh3[i].setName(sh3[i].material());
	}
	
	Sheet sh8[]=el.sheet(-5);
	for (int i=0; i<sh8.length(); i++)
	{
		sh8[i].setName(sh8[i].material());
	}
	
	Sheet sh4[]=el.sheet(4);
	for (int i=0; i<sh4.length(); i++)
	{
		sh4[i].setName(sh4[i].material());
	}
	
	Sheet sh9[]=el.sheet(-4);
	for (int i=0; i<sh9.length(); i++)
	{
		sh9[i].setName(sh9[i].material());
	}
}

if (nErase)
{
	eraseInstance();
	return;
}






































#End
#BeginThumbnail







































#End
