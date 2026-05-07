#Version 8
#BeginDescription
The purpose of this TSL is to allow the user to assign data into the SubLabel2 field. 

Created by: Mick Kelly [mick.kelly@entekra.com]
Date: 10.12.2018 Version: 1.0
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
*Created by: Mick Kelly [mick.kelly@entekra.com]
*Date: 09.11.2018 Version: 1.0 : Intial Version
*
*Modified by: Mick Kelly [mick.kelly@entekra.com]
*Date: 10.12.2018 Version: 1.1 : Resolved Catalog Entry issue
*/


Unit(1,"inch"); // script uses mm

String sBmSubLabel2[]={"Shower Blocking", "Bath Blocking", "Towel Rail Blocking", "Toilet Roll Blocking", "Stair Flat Blocking", "Stair Sloped Blocking", "Handrail Blocking", "Roof Backing Blocking", "Strapping Blocking", "Drop Soffit Blocking", "Other"};

PropString sId (0, sBmSubLabel2, T("Assign Blocking SubType"));

// Load the values from the catalog
if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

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



eraseInstance();

return;
#End
#BeginThumbnail



#End