#Version 8
#BeginDescription
The purpose of this TSL is to allow the user to assign data into the SubLabel2 field. 

Created by: Mick Kelly [mick.kelly@entekra.com]
Date: 19.10.2020 Version: 1.2
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*Created by: Mick Kelly [mick.kelly@entekra.com]
*Date: 09.11.2018 Version: 1.0 : Intial Version
*
*Modified by: Mick Kelly [mick.kelly@entekra.com]
*Date: 18.10.2020 Version: 1.1 : Addition of option to identify Seam Blocking
*
*Modified by: Mick Kelly [mick.kelly@entekra.com]
*Date: 19.10.2020 Version: 1.2 : Addition of catalog option
*
*/


Unit(1,"inch"); // script uses mm
String arYN[]={"No","Yes"};

String sBmSubLabel2[]={"Shower Blocking", "Bath Blocking", "Towel Rail Blocking", "Toilet Roll Blocking", "Stair Flat Blocking", "Stair Sloped Blocking", "Handrail Blocking", "Roof Backing Blocking", "Strapping Blocking", "Drop Soffit Blocking","Seam Blocking", "Other"};

PropString sId (0, sBmSubLabel2, T("Assign Blocking SubType"));
PropString sSeam (1, arYN, T("Set Seam Blocking to Nail"));

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

if (insertCycleCount()>1) { eraseInstance(); return; }



if( _bOnInsert ){

	if (insertCycleCount()>1) { eraseInstance(); return; }

	if (_kExecuteKey=="")

		showDialogOnce();

	PrEntity ssE(T("|Select a set of beams|"), Beam());

	if (ssE.go()) {

		_Beam.append(ssE.beamSet());

	}

	

	return;

}



String strId=sId;

strId.trimLeft();

strId.trimRight();



for (int i=0; i<_Beam.length(); i++)

{

	

	_Beam[i].setSubLabel2(strId);
	_Beam[i].setName("Blocking");
	

}

if(sSeam==arYN[1])

{
	for (int i = 0; i < _Beam.length(); i++)
	{
		
		
		_Beam[i].setHsbId("414");
		_Beam[i].setBeamCode("BLOCKING;;;;;;;;;");
		
		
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