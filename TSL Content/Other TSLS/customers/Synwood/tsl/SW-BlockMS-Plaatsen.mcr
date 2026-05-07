#Version 7
#BeginDescription














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 050111 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 060223 (v1.02)
* Change: Translate tsl
*
*/


Unit(1,"mm"); // script uses mm

PropInt nB0(0,0,T("M10 x 180"));
PropInt nB1(1,0,T("M10 x 200"));
PropInt nB2(2,0,T("M10 x 220"));
PropInt nB3(3,0,T("M10 x 240"));
PropInt nB4(4,0,T("M10 x 260"));
PropInt nB5(5,0,T("M10 x 280"));
PropInt nB6(6,0,T("M10 x 300"));
PropInt nB7(7,0,T("M12 x 320"));
PropInt nB8(8,0,T("M12 x 340"));

PropInt nVP0(9,0,T("Volgplaat 40x40x3"));
PropInt nVP1(10,0,T("Volgplaat 50x100x8"));
PropInt nVP2(11,0,T("Volgplaat ø35 mm"));

//Extra material
PropString sName0(0,"",T("Naam"));
PropInt nAmount0(12,0,T("Aantal"));
PropString sName1(1,"",T("Naam"));
PropInt nAmount1(13,0,T("Aantal"));
PropString sName2(2,"",T("Naam"));
PropInt nAmount2(14,0,T("Aantal"));
PropString sName3(3,"",T("Naam"));
PropInt nAmount3(15,0,T("Aantal"));

//Used to set the dimensioning layout.
PropString sDimLayout(4,_DimStyles,"Dimension layout");

//Insert
if(_bOnInsert){
  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE("\nSelecteer één of meerdere elementen",Element());
  // let the prompt class do its job, keep requesting, until escape or nothing selected
  if (ssE.go()) { 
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
  showDialogOnce();
  return;
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

//loop over all elements.
for(int i=0; i<_Element.length(); i++){

  //For debugging. Which element is wrong
  //Uncommand next line
  //reportNotice("\nElement nummer:\t"+_Element[i].number());

  //current element
  Element el = _Element[i];

  //Properties of TSL.
  Vector3d vecUcsX(1,0,0);
  Vector3d vecUcsY(0,1,0);
  Beam lstBeams[0];
  Element lstElements[0];
  Point3d lstPoints[0];
  
  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  lstElements.append(el);
  
  lstPropInt.append(nB0);
  lstPropInt.append(nB1);
  lstPropInt.append(nB2);
  lstPropInt.append(nB3);
  lstPropInt.append(nB4);
  lstPropInt.append(nB5);
  lstPropInt.append(nB6);
  lstPropInt.append(nB7);
  lstPropInt.append(nB8);

  lstPropInt.append(nVP0);
  lstPropInt.append(nVP1);
  lstPropInt.append(nVP2);

  lstPropInt.append(nAmount0);
  lstPropInt.append(nAmount1);
  lstPropInt.append(nAmount2);
  lstPropInt.append(nAmount3);

  lstPropString.append(sName0);
  lstPropString.append(sName1);
  lstPropString.append(sName2);
  lstPropString.append(sName3);

  lstPropString.append(sDimLayout);

  TslInst tslBlockMs();
  tslBlockMs.dbCreate("SW-BlockMS", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
      lstPropInt, lstPropDouble,lstPropString ); // create new instance
}

eraseInstance();
return;








#End
#BeginThumbnail




#End
