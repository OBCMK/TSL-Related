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
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 050120
* Change:  First revision
*
*/

//script uses millimeters
Unit(1,"mm");

//Insert
if(_bOnInsert){
  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE("\nSelect a set of elements",Element());
  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 
    // turn the selected set into an array of elements
    for (int i=0; i<ents.length(); i++) {
      // The ents (but also the ssE.set() is an array of type Entity. An Element is always an Entity, but an Entity is not necessarily a Element.
      // So in order to append them to a list of elements, the entity needs to be turned into an element. This is called casting. The entity,
      // if allowed, can be casted into an element. To cast, you need to use the (type) operator.
      Element el = (Element)ents[i]; // cast the entity to a element    
      _Element.append(el);
    }
  }
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

Display dp(-1);
dp.draw(scriptName(), _Element[0].ptOrg(),_XW,_YW,1,1,_kDevice);

//loop over all elements.
for(int i=0; i<_Element.length(); i++){

//For debugging. Which element is wrong
//reportNotice("\nElement nummer:\t"+_Element[i].number());

  //current element
  Element el = _Element[i];

  //Check if tsl is already added to the element.
  int nSkipElement = FALSE;
  TslInst arTsl[] = el.tslInst();
  for(int j=0;j<arTsl.length();j++){
    if(arTsl[j].scriptName() == "UL-Contraklos"){
      nSkipElement = TRUE;
      break;
    }
  }
  if( nSkipElement ) continue;
  
  //Properties of TSL.
  String strScriptName = "UL-Contraklos";
  Vector3d vecUcsX(1,0,0);
  Vector3d vecUcsY(0,1,0);
  Beam lstBeams[0];
  Element lstElements[0];
  lstElements.append(el);
  Point3d lstPoints[0];
  
  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  TslInst unContraklos;
  unContraklos.dbCreate(	strScriptName, vecUcsX,vecUcsY,
								lstBeams, lstElements, lstPoints,
  								lstPropInt, lstPropDouble,lstPropString ); // create new instance
  Map mp;
  mp.setInt("Insert", TRUE);
  unContraklos.setMap(mp);
}
eraseInstance();









#End
#BeginThumbnail

#End
