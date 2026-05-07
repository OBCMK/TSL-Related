#Version 7
#BeginDescription
KR: 2-6-2004 Implemented an insert mechanism. All wall elements selected will get a TSL attached with a specific name. Walls with that TSL already attached, will not get a new TSL attached. 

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
String strScriptName = "ElemInfoInPlan_Cen"; // scriptname of TSL to be replaced/inserted
String strScriptName2 = "Place Header Information in Plan"; // scriptname of TSL to be replaced/inserted
String strScriptName3 = "Change Header ID Automatically"; // scriptname of TSL to be replaced/inserted
String strScriptName4 = "Century-Lintel Packing"; // scriptname of TSL to be replaced/inserted






Unit DuPerMm(1,"mm");
if (_bOnInsert) {
  PrEntity ssE("\nSelect a set of elements",ElementWall());

  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) { 

    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    ents = ssE.set();  // copy the list of selected entities to a local array: for performance and readability
    for (int i=0; i<ents.length(); i++) {

        ElementWall el = (ElementWall)ents[i]; // cast the entity to a element
        if (!el.bIsValid()) continue; // go on with the next one

        // find out if the element already has a TSL attached with this name
        TslInst tslAttached[0];
        tslAttached = el.tslInst();
        int bFound = FALSE;
        for (int t=0; t<tslAttached.length(); t++) {
          if (tslAttached[t].scriptName()==strScriptName) {
            bFound = TRUE; break;
          }
        }
        if (bFound) {
          reportMessage("\nWall "+el.number()+" has already TSL attached: "+strScriptName );
           continue; // go on with the next ents
        }

        // calculate the midpoint of the four points defining the wall
        Point3d pt0; pt0.setToAverage(el.plOutlineWall().vertexPoints(TRUE));
    
        Vector3d vecUcsX(1,0,0);
        Vector3d vecUcsY(0,1,0);

        Beam lstBeams[0];
        Element lstElements[0];
        Point3d lstPoints[0];
        int lstPropInt[0];
        double lstPropDouble[0];
        String lstPropString[0];

        lstPoints.append(pt0); // will become _Pt0
        lstElements.append(el); // will become _Element[0]

        // add to the Autcad database another instance of the TSL. Set the position, grippoints, list of beams, properties,...
        TslInst tsl;
        tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
            lstPropInt, lstPropDouble, lstPropString ); // create new instance
        tsl.dbCreate(strScriptName2, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
            lstPropInt, lstPropDouble, lstPropString ); // create new instance
        tsl.dbCreate(strScriptName3, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
            lstPropInt, lstPropDouble, lstPropString ); // create new instance
        tsl.dbCreate(strScriptName4, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
            lstPropInt, lstPropDouble, lstPropString ); // create new instance


        reportMessage("\nWall "+el.number()+" new TSL attached: "+strScriptName );
    }
  }
  eraseInstance();
  return;
}










#End
#BeginThumbnail


#End
