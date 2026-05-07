#Version 8
#BeginDescription
Set the material and beam type of the beams that are draw in a Stairs











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 10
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
*version 2.3: Changes made to include code for the rebuilding of the beamcode
*
*date: 24.10.2018
*version 2.4: Changes made to default colours of floor blocking
*
*date: 01.11.2018
*version 2.5: Trimmer Default colour changed to Magenta. 
*
*date: 20.11.2018
*version 2.6: SFPacker updated
*
*date: 03.12.2018
*version 2.7: Inclusion of Floor Truss
*
*date: 20.05.2020
*version 2.8: Inclusion of Landing materials
*
*date: 17.11.2020
*version 2.9: Change for inclusion of treatment xml
*
*date: 18.07.2022
*version 2.10: Inclusion of Machined Flag for ripped timbers
*/

Unit (1, "mm");

///////////////////////////////////////////////////////////////////////////////////////////////////// Read Treatment XML /////////////////////////////////////////////////////////////////////////////////////////////////////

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
}////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// /////////////////////////////////////////////////////////////////////////////////////////////////////

String sBmName[0];
int nBeamType[0];
int nBeamColor[0];
String sBmInfo[0];
String sBmTreatment[0];
String sBmBeamCode[0];



sBmName.append("Stringer");			nBeamType.append(_kStringer);			nBeamColor.append(32);	 sBmBeamCode.append(" ");
sBmName.append("Tread");			nBeamType.append(_kTread);			nBeamColor.append(3);	 sBmBeamCode.append(" ");
sBmName.append("Riser");			nBeamType.append(_kRiser);			nBeamColor.append(1);	 sBmBeamCode.append(" ");
sBmName.append("RimBoard");			nBeamType.append(_kRimBeam);				nBeamColor.append(3); 		sBmBeamCode.append("RIMBOARD");
sBmName.append("Joist");				nBeamType.append(_kJoist);						nBeamColor.append(32); 	sBmBeamCode.append("JOIST");
sBmName.append("Floor Truss"); 		nBeamType.append(_kLog);						nBeamColor.append(8);		sBmBeamCode.append("FloorTruss");
sBmName.append("Trimmer");			nBeamType.append(_kFloorBeam);				nBeamColor.append(6); 		sBmBeamCode.append("TRIMMER");
sBmName.append("Packers");			nBeamType.append(_kSFPacker);				nBeamColor.append(4);		sBmBeamCode.append("PACKER");
sBmName.append("Ledger"); 			nBeamType.append(_kLedger);					nBeamColor.append(6);		sBmBeamCode.append("LEDGER");
sBmName.append("Beam"); 				nBeamType.append(_kBeam);					nBeamColor.append(6);		sBmBeamCode.append("BEAM");
sBmName.append("Furring"); 			nBeamType.append(_kRisingBeam);				nBeamColor.append(4);		sBmBeamCode.append("FURRING");
sBmName.append("Bottomplate");		nBeamType.append(_kSFBottomPlate);			nBeamColor.append(32);	 sBmBeamCode.append(" ");
sBmName.append("Topplate");			nBeamType.append(_kSFTopPlate);				nBeamColor.append(32);	sBmBeamCode.append(" ");
sBmName.append("Landing Joist");		nBeamType.append(_kJoist);						nBeamColor.append(32); 	sBmBeamCode.append("LANDINGJOIST");
sBmName.append("Landing Decking");	nBeamType.append(_kSheeting);				nBeamColor.append(32); 	sBmBeamCode.append("LANDINGDECKING");



sBmTreatment.append(" ");
sBmTreatment.append("Treated");


sBmInfo.append(" ");
sBmInfo.append("EWP");

String arYNO[]={"No","Yes"};

PropString sBeamUse(0, sBmName, T("Beam Use"));
sBeamUse.setCategory("Properties");


PropString sBeamName(1, "", T("Beam Name"));
sBeamName.setCategory("Properties");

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
sBeamMaterial.setCategory("Properties");

PropString sBeamTreatment(3, sBPT, T("Set Treatment"));
sBeamTreatment.setDescription(T("|Set Treatment of timber|"));
sBeamTreatment.setCategory("Properties");

PropString sBeamLabel(6, arYNO, T("Send to Machine center?"));
sBeamLabel.setDescription(T("|By setting a label type within this option, you will be adding the Machined value to the Label field which sends the timber to the BeamTeq saw.|"));
sBeamLabel.setCategory("Assignments");
int bsBeamLabel = arYNO.find(sBeamLabel, 0);


PropString sBeamInfoEWP(4, sBmInfo, T("Set EWP Timber"));
sBeamInfoEWP.setDescription(T("|Set as EWP in order to use the Engineered timber sizes in the BOM|"));
sBeamInfoEWP.setCategory("Assignments");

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
		if (sBeamMaterial.find("DF",0)==-1 )
		{ 
			bm.setInformation("EWP");
		}
		else 
		{
			bm.setInformation("Nominal");
		}
		
		bm.setType(nBeamType[nLocation]);
		bm.setMaterial(sBeamMaterial);
		
		bm.setGrade(sTreatment);
		//bm.setInformation(sInfo);
		
		bm.setColor(nBeamColor[nLocation]);
		
		if (bsBeamLabel)
		{ 
			bm.setLabel("Machined");
		}
		else 
		{
			bm.setLabel("");
		}
		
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
			else if (sToken != "")
			{
				sNewBeamCode += sToken;
			}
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
					sNewBeamCode += "YES";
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
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End