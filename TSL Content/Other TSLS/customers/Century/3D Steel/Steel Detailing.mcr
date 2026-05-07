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
String Steel = T("Steel");
String Shotfix = T("Shotfix");
String Baseplate = T("Baseplate");
String Topplate = T("Top Plate");
String Types[] = {Steel,Shotfix,Baseplate,Topplate};
PropString beamtypes(1,Types,"Select Beam Type");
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

if (beamtypes==Steel){
  bmSource.setColor(1); 
bmSource.setHsbId(53355);bmSource.setType(_kLog);}
if (beamtypes==Shotfix){
  bmSource.setColor(32); 
bmSource.setHsbId(53356);bmSource.setType(_kPanelTopPlate);}
if (beamtypes==Baseplate){
  bmSource.setColor(4); 
bmSource.setHsbId(53357);bmSource.setType(_kPanelPressureTreatedPlate);}
if (beamtypes==Topplate){
  bmSource.setColor(4); 
bmSource.setHsbId(53358);bmSource.setType(_kOpeningWrap);}
}


  return;
}



#End
#BeginThumbnail

#End
