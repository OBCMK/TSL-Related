#Version 8
#BeginDescription
Version 1.2   th@hsbCAD.de   14.05.2008
   - SF Top Plates will not to be named
AP : First version 070410
AP : V1.1 070411 : - If type is not in _elementTypes, it's blocking
                               - Change profile to Beam and back to profile to give it a name







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*/

// ########################################################################
// Script			:  HH-beamCode
// Description	:  writes beamtypes to name of beam
// Author			: 	AP
// Date			: 	070410
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes		:	
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// Revised: Arnoud Pol 070411
// Revised: th@hsbCAD.de 080514   SF Top Plate not to be named, request from yuki@okikikai.com
//
// #########################################################################

Unit DuPerMm(1,"mm");

//Property for all my styles.
PropString sDimStyle(0, _DimStyles, "Dimstyle");
int arBeamUsed[0];

if (_bOnInsert) {
  PrEntity ssE("\nSelect a set of elements",Element());

  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) 
  { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    ents = ssE.set();  // copy the list of selected entities to a local array: for performance and readability
    for (int i=0; i<ents.length(); i++) {

       Element el = (Element)ents[i]; // cast the entity to a element
       if (!el.bIsValid()) continue; // go on with the next one

		//Select all beams of this element and put them in an aray.
		Beam arBm[] = el.beam();
	
		for(int j=0;j<arBm.length();j++)
		{
			//add blocking
			if (arBm[j].type()==_BeamTypes.length()){
				arBm[j].setType(10);
			}//if type
			
			//add profile name
			if(arBm[j].extrProfile() != "Rectangular"){
				String sProfile (arBm[j].extrProfile());
				arBm[j].setExtrProfile("Rectangular");
				arBm[j].setExtrProfile(sProfile )';
			}
		   if(arBm[j].type() != 24) // th 14.05.2008 no SF Top Plate to be named
			     arBm[j].setName(T(arBm[j].name("type")));
		}//for j
	}//for i
  }// while selecting
eraseInstance();
return;

}//if on insert










#End
#BeginThumbnail










#End
