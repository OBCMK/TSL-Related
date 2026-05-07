#Version 8
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit DuPerMm(1,"mm");
String G1 = T("GR-Treated");
String G2 = T("GR-White");
String G3 = T("GR-LGS");
String Types[] = {G1,G2,G3};
PropString tslGradename(1,Types,"Select Grade TSL:");

if (_bOnInsert) {
  showDialog();

  // scriptname of TSL to be replaced/inserted
  String strScriptName = tslGradename; 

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
//tsl.showDialog(); // allows the user to input the values of the newly created tsl

        reportMessage("\nWall "+el.number()+" new TSL attached: "+strScriptName );
    }
  }


  eraseInstance();
  return;
}




















#End
#BeginThumbnail









#End
