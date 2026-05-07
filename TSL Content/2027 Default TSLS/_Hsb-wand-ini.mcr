#Version 8
#BeginDescription










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

int ar10[]={0,1};
int arm1p1[]={-1,1};
int nInd;

//////

PropInt DetailChange(0,ar10,T("|Detail change|"));
DetailChange.setDescription(T("|Select 1 if you want the detailname changed.|"));

if (_Map.hasString("DetailChange")) DetailChange.set(_Map.getString("DetailChange").atoi());
_Map.setString("DetailChange",int(DetailChange));

//////

PropInt Studs90(1,ar10,T("|Studs 90|"));
Studs90.setDescription(T("|0 : normal, 1 : always cut at 90 degrees|"));

if (_Map.hasString("Studs90")) Studs90.set(_Map.getString("Studs90").atoi());
_Map.setString("Studs90",int(Studs90));

//////

PropInt windowtype(2,ar10,T("|Header position|"));
windowtype.setDescription(T("|0 : normal, 1 : always just above opening|"));

if (_Map.hasString("windowtype")) windowtype.set(_Map.getString("windowtype").atoi());
_Map.setString("windowtype",int(windowtype));

//////

String arSheetCont[]={"normal","NotOnStuds"};
String arSheetCont_Trans[]={T("|normal|"),T("|NotOnStuds|")};
PropString SheetCont(3,arSheetCont_Trans,T("|Sheeting Cont.|"));
SheetCont.setDescription(T("|Continuous sheeting normal or 'Not on Studs'|"));

if (_Map.hasString("SheetingCont")) {
	nInd = arSheetCont.find(_Map.getString("SheetingCont"),0);
	SheetCont.set(arSheetCont_Trans[nInd]);
}
nInd = arSheetCont_Trans.find(SheetCont,0);
_Map.setString("SheetingCont",arSheetCont[nInd]);

//////

String arSpl[]={"split","nosplit"};
String arSpl_Trans[]={T("|split|"),T("|nosplit|")};
PropString nogging(4,arSpl_Trans,T("|Split blockings|"));

if (_Map.hasString("nogging")) {
	nInd = arSpl.find(_Map.getString("nogging"),0);
	nogging.set(arSpl_Trans[nInd]);
}
nInd = arSpl_Trans.find(nogging,0);
_Map.setString("nogging",arSpl[nInd]);

//////

String arPl[]={"default","plan1","plan2"};
String arPl_Trans[]={T("|default|"),T("|plan1|"),T("|plan2|")};
PropString studorientation(5,arPl_Trans,T("|studorientation|"));
studorientation.setDescription(T("|Select stud orientation|"));

if (_Map.hasString("studorientation")) {
	nInd = arPl.find(_Map.getString("studorientation"),0);
	studorientation.set(arPl_Trans[nInd]);
}
nInd = arPl_Trans.find(studorientation,0);
_Map.setString("studorientation",arPl[nInd]);

//////

String arDoubleStud[]={"0","1","2"};
PropString DoubleStud(6,arDoubleStud,T("|Double stud under angle|"));
DoubleStud.setDescription(T("|Will set 1 or 2 studs under an angle, or none|"));

if (_Map.hasString("DoubleStud")) DoubleStud.set(_Map.getString("DoubleStud"));
_Map.setString("DoubleStud",DoubleStud);

//////

String arDoubleStudSpandrel[]={"0","1","2"};
PropString DoubleStudSpandrel(7,arDoubleStudSpandrel,T("|Double stud under Spandrel|"));
DoubleStudSpandrel.setDescription(T("|Will set 1 or 2 studs under a spandrel, or none|"));

if (_Map.hasString("DoubleStudSpandrel")) DoubleStudSpandrel.set(_Map.getString("DoubleStudSpandrel"));
_Map.setString("DoubleStudSpandrel",DoubleStudSpandrel);

//////


PropInt allowZeroStudsAroundOpening(8,ar10,T("|Allow '0' for studs on the sides of  opening|"));
allowZeroStudsAroundOpening.setDescription(T("|0 : no, 1 : allow|"));

if (_Map.hasString("allowZeroStudsAroundOpening")) allowZeroStudsAroundOpening.set(_Map.getString("allowZeroStudsAroundOpening").atoi());
_Map.setString("allowZeroStudsAroundOpening",int(allowZeroStudsAroundOpening));

//////

String arJacksAboveHeader[]={"1-","1","1+","2"};
PropString JackAboveHeader(9,arJacksAboveHeader,T("|Jacks above Header configuration (2 = default)|"));
JackAboveHeader.setDescription(T("|Jacks above Header configuration (2 = default)|"));

if (_Map.hasString("JackAboveHeader")) JackAboveHeader.set(_Map.getString("JackAboveHeader"));
_Map.setString("JackAboveHeader",JackAboveHeader);

//////

String arWindowSheetFlip[]={"0","1"};
PropString WindowSheetFlip(10,arWindowSheetFlip,T("|Flip the sheeting under a window|"));
WindowSheetFlip.setDescription(T("|Will take a full horizontal sheeting under a window if possible|"));

if (_Map.hasString("WindowSheetFlip")) WindowSheetFlip.set(_Map.getString("WindowSheetFlip"));
_Map.setString("WindowSheetFlip",WindowSheetFlip);

//////


String arWindowCombineDistance[]={"1","2","3","4"};
PropString WindowCombineDistance(11,arWindowCombineDistance,T("|Join 2 windows at a certain distance (amount of studs)|"));
WindowCombineDistance.setDescription(T("|Will join 2 windows as soon as they are close enough|"));

if (_Map.hasString("WindowCombineDistance")) WindowCombineDistance.set(_Map.getString("WindowCombineDistance"));
_Map.setString("WindowCombineDistance",WindowCombineDistance);

//////


//////

PropDouble MinimumOverlap(12,0.0,T("|Minimum overlap|"));
MinimumOverlap.setDescription(T("|0 = middle of stud : value in mm|"));

if (_Map.hasString("MinimumOverlap")) MinimumOverlap.set(_Map.getString("MinimumOverlap").atof());
_Map.setString("MinimumOverlap",double(MinimumOverlap));







#End
#BeginThumbnail











#End