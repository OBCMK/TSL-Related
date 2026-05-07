#Version 7
#BeginDescription
Doel:
Deze TSL zorgt ervoor dat meerdere TSL’s in één keer ingevoegd kunnen worden.
 
Variabelen in OPM:
Lijst met namen van de TSL’s die ingevoegd worden en de mogelijkheid om bepaalde TSL’s wel of niet automatisch in te laten voegen.
Bijv.:	UN-Boringen-Plaatsen	:Aan
	UN-F-Ankers-Plaatsen	:Uit
	UN-etc. 
 
Werking:
Selecteer één of meerdere elementen. De TSL wordt uitgevoerd op de geselecteerde elementen.
Vervolgens moet er in het dialoogvenster, dat automatisch verschijnt, aangegeven worden welke TSL’s wel en welke TSL’s niet ingevoegd moeten worden.
Mocht er, bij één van de TSL’s die ingevoegd wordt, de mogelijkheid zijn om variabelen in te geven zal er, per TSL, een dialoogvenster verschijnen waarin dit mogelijk is.
 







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
* Revised: Anno Sportel 040715
* Change:  First revision
*
* Revised: Anno Sportel 050429
* Change: Add beamtype tsl
*
*/

Unit(1,"mm");

int arNTrueFalse[] = {TRUE,FALSE};
String arSYesNo[] = {T("Yes"),T("No")};

String arSInsDel[] = {T("Insert"), T("Remove")};
PropString sInsDel(0,arSInsDel,T("Insert or Remove tsl's")); 

PropString sUnPbaZagenPlaatsen(1,arSYesNo,"Pba-Zagen plaatsen");
PropString sUnBoringenPlaatsen(2,arSYesNo,"Boringen plaatsen");
PropString sUnFAnkersPlaatsen(3,arSYesNo,"F-Ankers plaatsen");
PropString sUnVerklikpuntenPlaatsen(4,arSYesNo,"Verklikpunten plaatsen");
PropString sUnBeams2Project(5,arSYesNo,"Balken naar project");
PropString sUnSetBeamType(6,arSYesNo,"Filter balken voor bewerking/afwerking");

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
  
  showDialog();
  int nUnPbaZagenPlaatsen = arNTrueFalse[arSYesNo.find(sUnPbaZagenPlaatsen,0)];
  int nUnBoringenPlaatsen = arNTrueFalse[arSYesNo.find(sUnBoringenPlaatsen,0)];
  int nUnFAnkersPlaatsen = arNTrueFalse[arSYesNo.find(sUnFAnkersPlaatsen,0)];
  int nUnVerklikpuntenPlaatsen = arNTrueFalse[arSYesNo.find(sUnVerklikpuntenPlaatsen,0)];
  int nUnBeams2Project = arNTrueFalse[arSYesNo.find(sUnBeams2Project,0)];
  int nUnSetBeamType = arNTrueFalse[arSYesNo.find(sUnSetBeamType,0)];

  int nInsDel = arNTrueFalse[arSInsDel.find(sInsDel,0)];

  Vector3d vecUcsX(1,0,0);
  Vector3d vecUcsY(0,1,0);
  Beam lstBeams[0];
  //  Element lstElements[] = _Element;
  Point3d lstPoints[0];

  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  if( nInsDel ){
    if(nUnPbaZagenPlaatsen){
      TslInst unPbaZagenPlaatsen;
      String strScriptName = "UN-Pba-Zagen-Plaatsen"; // name of the script
      unPbaZagenPlaatsen.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      reportMessage("\nUN-Pba-Zagen-Plaatsen wordt ingevoegd.");
      unPbaZagenPlaatsen.dbErase();
    }

    if(nUnBoringenPlaatsen){
      TslInst unBoringenPlaatsen;
      String strScriptName = "UN-Boringen-Plaatsen"; // name of the script
      unBoringenPlaatsen.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      if(unBoringenPlaatsen.bIsValid()){
        reportMessage("\nUN-Boringen-Plaatsen wordt ingevoegd.");
        unBoringenPlaatsen.showDialog();
        Map mp;
        mp.setString("Insert","TRUE");
        unBoringenPlaatsen.setMap(mp);
      }
      unBoringenPlaatsen.dbErase();
    }

    if(nUnFAnkersPlaatsen){
      TslInst unFAnkersPlaatsen;
      String strScriptName = "UN-F-Ankers-Plaatsen"; // name of the script
      unFAnkersPlaatsen.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      if(unFAnkersPlaatsen.bIsValid()){
        reportMessage("\nUN-F-Ankers-Plaatsen wordt ingevoegd.");
        unFAnkersPlaatsen.showDialog();
        Map mp;
        mp.setString("Insert","TRUE");
        unFAnkersPlaatsen.setMap(mp);
      }
      unFAnkersPlaatsen.dbErase();
    }

    if(nUnVerklikpuntenPlaatsen){
      TslInst unVerklikpuntenPlaatsen;
      String strScriptName = "UN-Verklikpunten-Plaatsen"; // name of the script
      unVerklikpuntenPlaatsen.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      reportMessage("\nUN-Verklikpunten-Plaatsen wordt ingevoegd.");
      unVerklikpuntenPlaatsen.dbErase();
    }

    if(nUnBeams2Project){
      TslInst unBeams2Project;
      String strScriptName = "UN-Beams2Project-Master"; // name of the script
      unBeams2Project.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      reportMessage("\nUN-Beams2Project-Master wordt ingevoegd.");
      unBeams2Project.dbErase();
    }

    if(nUnSetBeamType){
      TslInst unSetBeamType;
      String strScriptName = "UN-SetBeamType"; // name of the script
      unSetBeamType.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
      reportMessage("\nUN-SetBeamType wordt ingevoegd.");
    }
  }
  else{
    for(int i=0;i<_Element.length();i++){
      TslInst arTsl[] = _Element[i].tslInst();
      String sScriptName;
      for(int j=0;j<arTsl.length();j++){
        sScriptName = arTsl[j].scriptName();
        if( nUnPbaZagenPlaatsen && (sScriptName == "UN-Pba-Zaag" || sScriptName == "UN-Pba-Zagen-Plaatsen") ){
          arTsl[j].dbErase();
        }
        else if( nUnBoringenPlaatsen && (sScriptName == "UN-Boring-KS" || sScriptName == "UN-Boring-MP" || sScriptName == "UN-Boring-NK" || sScriptName == "UN-Boringen-Plaatsen") ){
          arTsl[j].dbErase();
        }
        else if( nUnFAnkersPlaatsen && (sScriptName == "UN-F-Anker" || sScriptName == "UN-F-Ankers-Plaatsen") ){
          arTsl[j].dbErase();
        }
        else if( nUnVerklikpuntenPlaatsen && (sScriptName == "UN-Verklikpunt" || sScriptName == "UN-Verklikpunten-Plaatsen") ){
          arTsl[j].dbErase();
        }
        else if( nUnBeams2Project && sScriptName == "UN-Beams2Project-Master" ){
          arTsl[j].dbErase();
        }
        else if( nUnSetBeamType && sScriptName == "UN-SetBeamType" ){
          arTsl[j].dbErase();
        }
      }
    }
  }
  //Job done
  eraseInstance();
}






#End
#BeginThumbnail








#End
