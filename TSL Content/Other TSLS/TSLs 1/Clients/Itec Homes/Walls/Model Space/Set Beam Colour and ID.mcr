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
String Blocking = T("Blocking Front/Normal");
String BlockBACK = T("Back Blocking");
String Stud = T("Stud");
String DT = T("Double Top");
String StudL = T("Stud - Panel Left");
String StudR = T("Stud - Panel Right");
String HDR = T("Header");
String TPL = T("Splayed Top Plate - Left");
String TPR = T("Splayed Top Plate - Right");
String Sill = T("Sill");
String Transom = T("Transom");
String JackU = T("Jacks under Ope");
String JackO = T("Jacks over Ope"); 
String HDRSUPPORT = T("Supporting Breams");
String Post = T("Post");
String Vent = T("Vent");
String Strapping = T("Strapping");
String Types[] = {BP,TP,DT,TPL,TPR,Stud,StudL,StudR,Sill,Transom,HDR,HDRSUPPORT,JackU,JackO,Blocking,BlockBACK,Post,Vent,Strapping};
PropString beamtypes(1,Types,"Select Beam Type");
PropString Grade(2,T("Grade Type"),T("Enter Timber Grade"));



if (_bOnInsert) {
showDialog();
Beam bmSource = getBeam("Select a beam to assign Values");

if (beamtypes==BP){
  bmSource.setColor(32); 
bmSource.setHsbId(32);
bmSource.setGrade(Grade);}
else  
if (beamtypes==Blocking){
  bmSource.setColor(32); 
bmSource.setHsbId(12);
bmSource.setGrade(Grade);}
else  
if (beamtypes==BlockBACK){
  bmSource.setColor(32); 
bmSource.setHsbId(412);
bmSource.setGrade(Grade);}

else  
if (beamtypes==TP){
  bmSource.setColor(32); 
bmSource.setHsbId(4);
bmSource.setGrade(Grade);}

else  
if (beamtypes==TPL){
  bmSource.setColor(32); 
bmSource.setHsbId(3);
bmSource.setGrade(Grade);}

else  
if (beamtypes==TPR){
  bmSource.setColor(32); 
bmSource.setHsbId(5);
bmSource.setGrade(Grade);}

else  
if (beamtypes==Stud){
  bmSource.setColor(32); 
bmSource.setHsbId(114);
bmSource.setGrade(Grade);}

else  
if (beamtypes==DT){
  bmSource.setColor(32); 
bmSource.setHsbId(75000);
bmSource.setGrade(Grade);}

else  
if (beamtypes==StudL){
  bmSource.setColor(32); 
bmSource.setHsbId(18);bmSource.setGrade(Grade);}

else  
if (beamtypes==StudR){
  bmSource.setColor(32); 
bmSource.setHsbId(24);bmSource.setGrade(Grade);}

else  
if (beamtypes==HDR){
  bmSource.setColor(32); 
bmSource.setHsbId(78);
bmSource.setGrade(Grade);}

else  
if (beamtypes==Sill){
  bmSource.setColor(32); 
bmSource.setHsbId(94);bmSource.setGrade(Grade);}

else  
if (beamtypes==Transom){
  bmSource.setColor(32); 
bmSource.setHsbId(83);bmSource.setGrade(Grade);}

else  
if (beamtypes==JackU){
  bmSource.setColor(32); 
bmSource.setHsbId(96);bmSource.setGrade(Grade);}

else  
if (beamtypes==JackO){
  bmSource.setColor(32); 
bmSource.setHsbId(105);bmSource.setGrade(Grade);}

else  
if (beamtypes==HDRSUPPORT){
  bmSource.setColor(32); 
bmSource.setHsbId(79);bmSource.setGrade(Grade);}

else  
if (beamtypes==Strapping){
  bmSource.setColor(32); 
bmSource.setHsbId(111);bmSource.setGrade(Grade);}

else  
if (beamtypes==Post){
  bmSource.setColor(32); 
bmSource.setHsbId(138);bmSource.setGrade(Grade);}

else  
if (beamtypes==Vent){
  bmSource.setColor(32); 
bmSource.setHsbId(139);bmSource.setGrade(Grade);}

  return;
} 



#End
#BeginThumbnail







#End
