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
* Revised: Anno Sportel 050429
* Change:  First revision
*
*/

Unit(1,"mm");

String arSBlockOnAfw[] = {
	"AL1A",
	"AL2A",
	"AL3A",
	"AL1B",
	"AL2B",
	"AL3B",
	"AL1C",
	"AL2C",
	"AL3C",
	"AS1A",
	"GP1A",
	"KK1A",
	"LW1A",
	"SC1A",
	"ZL1A",
	"PL1A"
};

String arSBlockOnBew[] = {
	"Plaats hier een lijstje"
};

String arSBlockOnBoth[] = {
	"BB1A",
	"FS1A",
	"HK1A",
	"KL1A",
	"KS1A",
	"MP1A",
	"NK1A",
	"OR1A",
	"WS1A",
	"MP1B",
	"MP2A",
	"KS1B",
	"MP3A"
};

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
}

if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

//Loop over all elements and store beams with specific beamcode.
for(int i=0; i<_Element.length(); i++){
  Element el = _Element[i];
  Beam arBm[] = el.beam();

  for(int j=0;j<arBm.length();j++){
	Beam bm = arBm[j];
	
	if( arSBlockOnAfw.find(bm.name("beamcode").token(0)) != -1 ){
		bm.setType(_kKingStud);
	}
	else if( arSBlockOnBew.find(bm.name("beamcode").token(0)) != -1 ){
		bm.setType(_kKingPost);
	}
	else if( arSBlockOnBoth.find(bm.name("beamcode").token(0)) != -1 ){
		bm.setType(_kStud);
	}		
  }
}







#End
#BeginThumbnail








#End
