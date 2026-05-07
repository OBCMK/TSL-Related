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
Unit DuPerMm(1,"mm");
String G1 = T("GR-Default 2x4 FNGR JOINT STUD KD");
String G2 = T("GR-Default 2x4 SOLID DF");
String G3 = T("GR-Default 2x4 SOLID HF");
String G4 = T("GR-Default 2x6 FNGR JOINT STUDS");
String G5 = T("GR-Default 2x6 SOLID DF");
String G6 = T("GR-Default 2x6 SOLID HF");
String G7 = T("GR-Default 2x8 SOLID HF");
String G8 = T("GR-Default 2x10 SOLID HF");
String G9 = T("GR-Default 2x12 SOLID HF");
String G10 = T("GR-2x4 3X TREATED-BP  SOLID HF");
String G11 = T("GR-2x4 3X-TREATED-BP  SOLID DF");
String G12 = T("GR-2x4 TREATED-BP  FNGR JOINT STUD KD");
String G13 = T("GR-2x4 TREATED-BP  SOLID DF");
String G14 = T("GR-2x4 TREATED-BP  SOLID HF");
String G15 = T("GR-2x6 3X-TREATED-BP  SOLID DF");
String G16 = T("GR-2x6 TREATED-BP  FNGR JOINT STUDS");
String G17 = T("GR-2x10 TREATED-BP SOLID HF");
String G18 = T("GR-2x12 TREATED-BP SOLID HF");
String Types[] = {G1,G2,G3,G4,G5,G6,G7,G8,G9,G10,G11,G12,G13,G14,G15,G16,G17,G18};
PropString tslGradename(1,Types,"Select Grade TSL:");



String strInit = "TM";
PropString QTM(2,strInit,"Enter the Grade for 3X Material"); 
String strInit1 = "FM";
PropString QFM(3,strInit1,"Enter the Grade for 4X Material"); 
String strInit2 = "SM";
PropString QSM(4,strInit2,"Enter the Grade for 6X Material"); 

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
lstPropString.append(QTM); // transfer value pS into the property PropString with index 0 of the child Tsl
lstPropString.append(QFM); // transfer value pS into the property PropString with index 0 of the child Tsl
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
