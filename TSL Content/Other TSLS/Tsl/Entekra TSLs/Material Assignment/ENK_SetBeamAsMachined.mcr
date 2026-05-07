#Version 8
#BeginDescription
Created by: Mick Kelly [mick.kelly@entekra.com]
Date: 24.02.2021  -  version 1.1











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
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
*Created by mick.kelly@entekra.com
*date: 21.04.2020
*version 1.0: Creation of TSL
*date: 24.02.2021
*version 1.1: Addition of Manufactured Compnent
*/

Unit (1, "mm");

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


String sBmLabel[0];



sBmLabel.append("");
sBmLabel.append("Machined");
sBmLabel.append("Manufactured Component");




PropString sBeamLabel(0, sBmLabel, T("Set Timber as Machined"));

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

String sLabel = sBeamLabel;


sLabel.trimLeft();
sLabel.trimRight();

for (int i = 0; i < _Beam.length(); i++)
{
		Beam bm = _Beam[i];
	
	{
		
		bm.setLabel(sBeamLabel);
		bm.setColor(5);
		//bm.setBeamCode(sBmBeamCode[nLocation]);
		//Recreate the beam code
		
		
		
		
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