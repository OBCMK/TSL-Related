#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  Copyright (C) 2007 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Gerrit-Jan Brandriet
* Change:  First revision
*
* Revised: 
* Change:  
*
*/



PropString sDimStyle(0,_DimStyles,T("Dimension style"));


//script uses millimeters
Unit(1,"mm");

//Insert done in script.
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
  
	//Select an set of elements
  	PrEntity ssE("\nSelect a set of elements",Element());
   	if (ssE.go()) 
	{ 
		Entity ents[0];
   	 	ents = ssE.set(); 
     	for (int i=0; i<ents.length(); i++) 
		{
	 		Element el = (Element)ents[i]; 
		 	_Element.append(el); 
		}
	}

  //Return to drawing. _bOnInsert is set to FALSE
  return;
}


Beam lstBeams[0];

//properties
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
lstPropString.append(sDimStyle);


Point3d lstPoints[0];


for (int iElement=0;iElement<_Element.length();iElement++)
{
  		Element el  = _Element[iElement];
		
		Element lstElements[0];
		lstElements.append(el);

 		 TslInst tslSetOp;
     	tslSetOp.dbCreate("Hsb-SetOpeningDescription", el.vecX() , el.vecY() ,lstBeams, lstElements, lstPoints , lstPropInt, lstPropDouble,lstPropString); // create new instance
}

eraseInstance();



  



#End
#BeginThumbnail


#End
