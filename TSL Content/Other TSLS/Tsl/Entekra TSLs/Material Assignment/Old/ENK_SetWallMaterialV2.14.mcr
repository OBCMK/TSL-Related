#Version 8
#BeginDescription
Set the material and beam type of the beams that are draw in a Wall

Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 15.07.2020  -  version 2.14











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 14
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT IRELAND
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
* date: 30.04.2012
* version 1.1: First version
*
* date: 31.05.2012
* version 1.2: Add Name and grade as a property
*
* date: 03.08.2012
* version 1.4: Add beam type _kSupportingCrossBeam
*
* date: 10.10.2012
* version 1.5: Removed check for grade to see if it is empty.  If property is empty it will overwrite the grade to empty
*
* date: 10.09.2015
* version 1.6: Fixed tsl to work from tool palettes
*
* date: 10.09.2015
* version 1.7: Added furrings to the list of types
*
*date: 19.09.2018
*version 2.0: inclusion of default colours and ability to define EWP objects.
*
*date: 24.09.2018
*version 2.1: inclusion of Treatment option and removal of solid under information
*
*date: 27.09.2018
*version 2.2: Split out blocking to Top/Bottom/Full depth and assigning beam codes to work with the hsb_hatchbeams TSL.
*
*date: 02.10.2018
*version 2.3: Inclusion of code to handle the rebuilding of the beamcode
*
*date: 16.10.2018
*version 2.4: Inclusion of Critical Stud & Post
*
*date: 24.10.2018
*version 2.5: change of the default blocking colours.
*
*date: 09.11.2018
*version 2.6: inclusion of blocking subtypes
*
*date: 28.12.2018
*version 2.7: Removing space from null entries ie remove the space between the " "
*
*date: 07.03.2019
*version 2.8: Inclusion of Real Post. 
*
*date: 19.06.2019
*version 2.9: Inclusion of Hardy Frame-Strong Wall
*
*date: 27.06.2019
*version 2.10: Hardy Frame-Strong Wall Broken into 2
*
*date: 08.01.2020
*version 2.11: Change made so that treatments are pulled from the treatment XML
*
*date: 21.04.2020
*version 2.12: Change made so that the Notching label is included and pulled from the ENKLabel.xml
*
*date: 27.04.2020
*version 2.13: Change made so that the Machining label is included and pulled from the ENKLabel.xml
*
*date: 15.07.2020
*version 2.14: Inclusion of Angle Fillet
*/

Unit (1, "mm");

///////////////////////////////////////////////////////////////////////////////////////////////////// Read BottomPlate Treatment XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathBPT= _kPathHsbCompany+"\\Abbund\\ENKTimberTreatment.xml";

String sFindBPT=findFile(sPathBPT);

if (sFindBPT=="")
{
	reportNotice("\n ENK Treatment List does not exist.");
	eraseInstance();
	return;
}

Map mpBPT;
mpBPT.readFromXmlFile(sPathBPT);

String sBPT[0];

if (mpBPT.hasMap("Treatment[]"))
{
	Map mpBPTs=mpBPT.getMap("Treatment[]");
	for(int i=0; i<mpBPTs.length(); i++)
	{
		Map mpBPT=mpBPTs.getMap(i);
		if (mpBPT.getString("Treatment")!="Treatment List")
			sBPT.append(mpBPT.getString("Treatment"));
	}
}

if (sBPT.length()==0)
{
	reportNotice("\n ENKTimberTreatment.xml not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read Notched Label XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathLAB= _kPathHsbCompany+"\\Abbund\\ENKLabel.xml";

String sFindLAB=findFile(sPathLAB);

if (sFindLAB=="")
{
	reportNotice("\n ENK Label List does not exist.");
	eraseInstance();
	return;
}

Map mpLAB;
mpLAB.readFromXmlFile(sPathLAB);

String sLAB[0];

if (mpLAB.hasMap("Label[]"))
{
	Map mpLABs=mpLAB.getMap("Label[]");
	for(int i=0; i<mpLABs.length(); i++)
	{
		Map mpLAB=mpLABs.getMap(i);
		if (mpLAB.getString("Label")!="Label List")
			sLAB.append(mpLAB.getString("Label"));
	}
}

if (sLAB.length()==0)
{
	reportNotice("\n ENKLabel.xml not exist.");
	eraseInstance();
	return;
}


///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

String sBmName[0];
int nBeamType[0];
int nBeamColor[0];
String sBmInfo[0];
String sBmBlock[0];
String sBmTreatment[0];
String sBmBeamCode[0];
String sBmNail[0];
String sBmLabel[0];



sBmName.append("Bottomplate");				nBeamType.append(_kSFBottomPlate);			nBeamColor.append(32);	 sBmBeamCode.append(""); 			sBmNail.append("Yes");
sBmName.append("Topplate");					nBeamType.append(_kSFTopPlate);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Very Topplate");				nBeamType.append(_kSFVeryTopPlate);			nBeamColor.append(32);	sBmBeamCode.append("VTP");		sBmNail.append("Yes");
sBmName.append("Stud");						nBeamType.append(_kStud);						nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Critical Stud");				nBeamType.append(_kPost);						nBeamColor.append(6);		sBmBeamCode.append("Critical");	sBmNail.append("Yes");
sBmName.append("Post");						nBeamType.append(_kStud);						nBeamColor.append(6);		sBmBeamCode.append("Post");		sBmNail.append("Yes");
sBmName.append("King Stud");					nBeamType.append(_kKingStud);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Trimmer");					nBeamType.append(_kSFSupportingBeam);		nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header");					nBeamType.append(_kHeader);					nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header Cap");				nBeamType.append(_kSFTransom);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header Cripple");				nBeamType.append(_kSFJackOverOpening);		nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Window Sill");				nBeamType.append(_kSill);						nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Sill Cripple");					nBeamType.append(_kSFJackUnderOpening);	nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Blocking Front");				nBeamType.append(_kBlocking);				nBeamColor.append(21);	sBmBeamCode.append("TB");		sBmNail.append("No");
sBmName.append("Blocking Back");				nBeamType.append(_kSFBlocking);				nBeamColor.append(171);	sBmBeamCode.append("BB");		sBmNail.append("No");
sBmName.append("Blocking Full Depth");		nBeamType.append(_kCantileverBlock);			nBeamColor.append(171);	sBmBeamCode.append("BLOCKING");sBmNail.append("No");
sBmName.append("Packers");					nBeamType.append(_kExtraBlock);				nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Ledger"); 					nBeamType.append(_kLedger);					nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Angle Fillet"); 				nBeamType.append(_kTRWedge);				nBeamColor.append(7); 	       sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Beam"); 						nBeamType.append(_kBeam);					nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Furring"); 					nBeamType.append(_kRisingBeam);				nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Real Post"); 					nBeamType.append(_kPost);						nBeamColor.append(4); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Hardy Frame"); 				nBeamType.append(_kPost);						nBeamColor.append(6); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Strong Wall"); 				nBeamType.append(_kPost);						nBeamColor.append(6); 		sBmBeamCode.append("");			sBmNail.append("No");


sBmTreatment.append("");
sBmTreatment.append("Treated");


sBmInfo.append("");
sBmInfo.append("EWP");

sBmBlock.append("");
sBmBlock.append("Shower Blocking");
sBmBlock.append("Bath Blocking");
sBmBlock.append("Towel Rail Blocking");
sBmBlock.append("Toilet Roll Blocking");
sBmBlock.append("Stair Flat Blocking");
sBmBlock.append("Stair Sloped Blocking");
sBmBlock.append("Handrail Blocking");
sBmBlock.append("Roof Backing Blocking");
sBmBlock.append("Stapping Blocking");
sBmBlock.append("Drop Soffit Blocking");

sBmLabel.append("");
sBmLabel.append("Machined");


PropString sBeamUse(0, sBmName, T("Beam Use"));


PropString sBeamName(1, "", T("Beam Name"));

String sPath= _kPathHsbCompany+"\\Abbund\\Materials.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}

Map mp;
mp.readFromXmlFile(sPath);

String sMaterial[0];

if (mp.hasMap("MATERIAL[]"))
{
	Map mpMaterials=mp.getMap("MATERIAL[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("MATERIAL")!="DEFAULT")
			sMaterial.append(mpMaterial.getString("MATERIAL"));
	}
}

if (sMaterial.length()==0)
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}


PropString sBeamMaterial(2, sMaterial, T("Material"));

PropString sBeamTreatment(3, sBPT, T("Set Treatment"));
sBeamTreatment.setDescription(T("|Set Treatment of timber|"));


PropString sBeamInfoEWP(4, sBmInfo, T("Set EWP Timber"));
sBeamInfoEWP.setDescription(T("|Set as EWP in order to use the Engineered timber sizes in the BOM|"));

PropString sBeamSubLabel2Block(5, sBmBlock, T("Set Blocking Subtype"));

sBeamSubLabel2Block.setDescription(T("|By setting a blocking type within this option, you will be adding the subtype to the sublabel2 field|"));

PropString sBeamLabel(6, sBmLabel, T("Set Timber as Machined"));

sBeamLabel.setDescription(T("|By setting a label type within this option, you will be adding the Machined value to the Label field|"));

//PropInt nColor(0, 32, T("Color"));

_ThisInst.setSequenceNumber(0);

if (_bOnInsert || _bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	
	if (_kExecuteKey=="")
		showDialog();

	PrEntity ssE("\nSelect one or more beams", Beam());
	if(ssE.go())
	{
		_Beam.append(ssE.beamSet());
	}

	return;
}

if (_Beam.length()==0)
{
	eraseInstance();
	return;
}

String sName=sBeamName;
//String sGrade=sBeamGrade;
String sInfo = sBeamInfoEWP;
String ssublabel2 = sBeamSubLabel2Block;
String sTreatment = sBeamTreatment;
String sLabel = sBeamLabel;


sName.trimLeft();
sName.trimRight();

sTreatment.trimLeft();
sTreatment.trimRight();

for (int i = 0; i < _Beam.length(); i++)
{
	Beam bm = _Beam[i];
	
	int nLocation = sBmName.find(sBeamUse, - 1);
	
	if (nLocation != -1)
	{
		
		
		bm.setType(nBeamType[nLocation]);
		bm.setMaterial(sBeamMaterial);
		
		bm.setLabel(sBeamLabel);
		
		bm.setGrade(sTreatment);
		bm.setInformation(sInfo);
		bm.setSubLabel2(ssublabel2);
		
		bm.setColor(nBeamColor[nLocation]);
		
		if (sName == "")
		{
			bm.setName(sBmName[nLocation]);
		}
		else
		{
			bm.setName(sName);
		}
		
		//bm.setColor(nColor);
		//bm.setBeamCode(sBmBeamCode[nLocation]);
		//Recreate the beam code
		
		
		String sBeamCode = bm.beamCode();
		String sNewBeamCode;
		for (int i = 0; i < 13; i++)
		{
			String sToken;
			sToken = sBeamCode.token(i);
			sToken.trimLeft();
			sToken.trimRight();
			if (i == 0)
			{
				sNewBeamCode += sBmBeamCode[nLocation];
			}
			/*else if (sToken != "")
			{
				sNewBeamCode += sToken;
			}*/
			else
			{
				if (i == 1)
				{
					String sValue = bm.material();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 8)
				{
					sNewBeamCode += sBmNail[nLocation];
				}
				if (i == 9)
				{
					String sValue = bm.grade();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 10)
				{
					String sValue = bm.information();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 11)
				{
					String sValue = bm.name();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
			}
			sNewBeamCode += ";";
		}
		bm.setBeamCode(sNewBeamCode);
		
	}
}

eraseInstance();
return;





#End
#BeginThumbnail











#End