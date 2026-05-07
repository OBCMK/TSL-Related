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
String BP = T("Bottom Plate");
String TP = T("Top Plate");
String Blocking = T("Blocking");
String BlockFront = T("Front Blocking");
String BlockBACK = T("Back Blocking");
String Stud = T("Stud");
String DT = T("Double Top");
String StudL = T("Stud - Panel Left");
String StudR = T("Stud - Panel Right");
String HDR = T("Header");
String TPL = T("Splayed Top Plate - Left");
String TPR = T("Splayed Top Plate - Right");
String Sill = T("Sill");
String Transom = T("HDR Sill");
String JackU = T("Sill Cripple");
String JackO = T("HDR Cripple"); 
String HDRSUPPORT = T("Trimmers");
String Post = T("Post");
String Vent = T("Vent");
String Strapping = T("Strapping");
String Shear = T("Shear Stud");
String ShearFiller = T("Shear Filler");
String Types[] = {BP,TP,DT,TPL,TPR,Stud,StudL,StudR,Sill,Transom,HDR,HDRSUPPORT,JackU,JackO,Shear,ShearFiller,Blocking,BlockFront,BlockBACK,Post,Vent,Strapping};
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


if (beamtypes==BP){
  bmSource.setColor(32); 
bmSource.setHsbId(32);}

else  
if (beamtypes==Blocking){
  bmSource.setColor(32); 
bmSource.setHsbId(12);}

else  
if (beamtypes==BlockFront){
  bmSource.setColor(32); 
bmSource.setHsbId(413);}

else  
if (beamtypes==BlockBACK){
  bmSource.setColor(32); 
bmSource.setHsbId(412);}

else  
if (beamtypes==TP){
  bmSource.setColor(32); 
bmSource.setHsbId(4);}

else  
if (beamtypes==TPL){
  bmSource.setColor(32); 
bmSource.setHsbId(3);}

else  
if (beamtypes==TPR){
  bmSource.setColor(32); 
bmSource.setHsbId(5);}

else  
if (beamtypes==Stud){
  bmSource.setColor(32); 
bmSource.setHsbId(114);}

else  
if (beamtypes==DT){
  bmSource.setColor(32); 
bmSource.setHsbId(75000);}

else  
if (beamtypes==StudL){
  bmSource.setColor(32); 
bmSource.setHsbId(18);}

else  
if (beamtypes==StudR){
  bmSource.setColor(32); 
bmSource.setHsbId(24);}

else  
if (beamtypes==HDR){
  bmSource.setColor(32); 
bmSource.setHsbId(78);}

else  
if (beamtypes==Sill){
  bmSource.setColor(32); 
bmSource.setHsbId(94);}

else  
if (beamtypes==Transom){
  bmSource.setColor(32); 
bmSource.setHsbId(86);}

else  
if (beamtypes==JackU){
  bmSource.setColor(32); 
bmSource.setHsbId(96);}

else  
if (beamtypes==JackO){
  bmSource.setColor(32); 
bmSource.setHsbId(105);}

else  
if (beamtypes==HDRSUPPORT){
  bmSource.setColor(32); 
bmSource.setHsbId(79);}

else  
if (beamtypes==Strapping){
  bmSource.setColor(32); 
bmSource.setHsbId(111);}

else  
if (beamtypes==Post){
  bmSource.setColor(32); 
bmSource.setHsbId(138);}

else  
if (beamtypes==Vent){
  bmSource.setColor(32); 
bmSource.setHsbId(139);}

else  
if (beamtypes==Shear){
  bmSource.setColor(2); 
bmSource.setHsbId(78000);}
else  
if (beamtypes==ShearFiller){
  bmSource.setColor(2); 
bmSource.setHsbId(78001);}


}


  return;
}





#End
#BeginThumbnail


#End
