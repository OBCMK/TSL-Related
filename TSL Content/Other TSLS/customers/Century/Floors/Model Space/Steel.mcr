#Version 7
#BeginDescription
Using this TSL, you can select a beam and change its colour and also set its hsbID using the Beam Name.

Working in Conjunction BOM_Beam_Numbers. Also allows you to assign a specific Timber Grade.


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
String J = T("Sample");
String J2 = T("Sample2");
String Types[] = {J,J2};
PropString beamtypes(1,Types,"Select Beam Type");
PropString Grade(2,T(" "),T("Enter Timber Grade"));
PropString Infor(3,T(" "),T("Enter Information"));
if (_bOnInsert) {
showDialog();
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array
//Beam bmSource = getBeam("Select a beam to assign Values");

if (beamtypes==J){
  bmSource.setColor(1); 
bmSource.setHsbId(53336);
bmSource.setGrade(Grade);
bmSource.setType(_kSFTransom);
bmSource.setExtrProfile("Sample");
bmSource.transformBy(Vector3d(0,0,0)); // trigger beam for recalculation

}
if (beamtypes==J2){
  bmSource.setColor(1); 
bmSource.setHsbId(53336);
bmSource.setGrade(Grade);
bmSource.setType(_kSFTransom);
bmSource.setExtrProfile("Sample2");bmSource.transformBy(Vector3d(0,0,0)); // trigger beam for recalculation
}
}


  return;
}


#End
#BeginThumbnail

#End
