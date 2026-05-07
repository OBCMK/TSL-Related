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
String strScriptName = "fdw-vloer-gording"; // name of the script

if (_bOnInsert){
  Element el = getElement();
  PrEntity ssE("select a set of beams", Beam());
  int nNumInserts = 0;

  if (ssE.go()) {
    Beam ssBeams[] = ssE.beamSet();
    reportMessage("\nNumber of beams selected:"+ssBeams.length());
    for (int i=0; i<ssBeams.length(); i++) {
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);	
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstBeams.append(ssBeams[i]); // will become _Beam0
	lstElements.append(el); // will become _Beam0
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		lstPropInt, lstPropDouble, lstPropString ); // create new instance
	if (tsl.bIsValid()) nNumInserts++; 

    }
  }
  
  reportMessage("\nNumber of "+strScriptName+" inserted: "+nNumInserts);

  eraseInstance();
  return;
}
#End
#BeginThumbnail


#End
