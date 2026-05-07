#Version 7
#BeginDescription
The purpose of this TSL is to allow the designer to assign Material Types to Beams & Sheets. 
This TSL is broken up into Material Groups and then the individual Material Types.

To use this TSL:
* Start TSL
* Select your option from the Groups Pulldown
* In the following Dialog Box, select Material Type required.
* Next follow the command line prompt and select the Beams/Sheets required.

In the instance where you are applying a Stock Item, this will now apply the name of the Object accordingly and allow this item to work with the Loose Material TSL's.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String Timber = T("Roof Timber - Stock Items");
String TimberM = T("Roof Timber - Manufactured Items");
String Sheeting = T("Sheeting - Stock Items");
String Insulation = T("Insulation - Stock Items");
String Beams = T("Timbers - Stock Items");
String Floor = T("Floor BeamTypes");
String WallBeams = T(" Wall Beam Types");
String Steel = T("Steel Beam Types");

String Groups[] = {WallBeams,Floor,Steel,Beams,TimberM,Timber,Sheeting,Insulation};
PropString Grouptypes(0,Groups,"Select Groups");

GenBeam gb[0];	

if(_bOnInsert){
		showDialog();
//***********************************************************************
//This section is for Beams/Timbers		
		
		if (Grouptypes==Beams){
			String LooseStuds = T("Loose Studs");
						
			String Types[] = {LooseStuds};
			PropString beamtypes(1,Types,"Select Beam Type");
			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array


		

if (beamtypes==LooseStuds){			bmSource .setColor(2);		bmSource .setName("Loose Studs");				bmSource .setSubLabel2("");	bmSource .setLabel("");}

}
}
//***********************************************************************
//this section is for Roof timbers
		
		if (Grouptypes==Timber){
			String VB = T("Loose Valley Board");
			String VLB = T("Loose Valley Lay Board");
			String VBR = T("Loose Valley Bridging");
			String LVR = T("Loose Valley Rafter");
			String CJ = T("Loose Ceiling Joist");
			String RB = T("Loose Ridge Board");
			String LHIP = T("Loose Hip Rafter");
			String LR = T("Loose Rafter");
			String LTR = T("Loose Trimmer");
			
			String Types[] = {VB,VLB,VBR,LVR,CJ,RB,LHIP,LR,LTR };
			PropString beamtypes(1,Types,"Select Beam Type");
			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array


		

if (beamtypes==VB){					bmSource .setColor(254);		bmSource .setName("Loose Valley Board");			bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==VLB){					bmSource .setColor(254);		bmSource .setName("Loose Valley Lay Board");		bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==VBR){					bmSource .setColor(254);		bmSource .setName("Loose Valley Bridging");		bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==LVR){					bmSource .setColor(220);		bmSource .setName("Loose Valley Rafter");			bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==CJ){					bmSource .setColor(33);		bmSource .setName("Loose Ceiling Joist");			bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==RB){					bmSource .setColor(31);		bmSource .setName("Loose Ridge Board");			bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==LHIP){				bmSource .setColor(211);		bmSource .setName("Loose Hip Rafter");			bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==LR){					bmSource .setColor(2);		bmSource .setName("Loose Rafter");					bmSource .setSubLabel2("");	bmSource .setLabel("");}
if (beamtypes==LTR){					bmSource .setColor(130);		bmSource .setName("Loose Trimmer");				bmSource .setSubLabel2("");	bmSource .setLabel("");}
}
}
//***********************************************************************
//this section is for Sheeting

if (Grouptypes==Sheeting){
			String LP = T("Loose Plywood");
			String LO = T("Loose OSB");
			String Types[] = {LP,LO };
			PropString beamtypes(1,Types,"Select Sheet Type");
			showDialog();			
			
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of sheets : "),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			gb.append((GenBeam)ents[i]);

	for (int g = 0; g < gb.length(); g++){
		

if (beamtypes==LP){					gb[g].setColor(2);		gb[g].setName("Loose Plywood");			gb[g].setSubLabel2("");	gb[g].setLabel("");}
if (beamtypes==LO){					gb[g].setColor(2);		gb[g].setName("Loose OSB");					gb[g].setSubLabel2("");	gb[g].setLabel("");}
}
}
//***********************************************************************
//this section is for insulation
if (Grouptypes==Insulation){
			String LI = T("Loose Rigid Insulation");
			
			String Types[] = {LI};
			PropString beamtypes(1,Types,"Select Insulation Type");
			showDialog();			
			
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of Sheets to assign insulation :"),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			gb.append((GenBeam)ents[i]);

	for (int g = 0; g < gb.length(); g++){
		

if (beamtypes==LI){					gb[g].setColor(1);		gb[g].setName("Loose Rigid Insulation");			gb[g].setSubLabel2("");	gb[g].setLabel("");}

}
}
//***********************************************************************



//***********************************************************************
//this section is for Floor Beams
if (Grouptypes==Floor){
	
	String J = T("Joist");
	String TR = T("Trimmer");
	String FJ = T("Facing Joist");
	String ST = T("Steel");
	String K = T("Kerto");
	String DT = T("Detailed/splayed Joist");
	String IJ = T("Finn Joist - (I Joist)");
	String B = T("Bridging");
	String SP = T("Solid Bridging/Packer");
	String LJ = T("Split Beam - Larger Size");
	String LO = T("Loose Timber");
	String LP = T("Loose Packer");
	String LST = T("Loose Steel");
	String LK = T("Loose Kerto");
	String LT = T("Loose Trimmer");

String Types[] = {J,FJ,TR,K,ST,DT,IJ,B,SP,LJ,LO,LP,LST,LK,LT};

PropString beamtypes(1,Types,"Select Floor Beam Type");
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


if (beamtypes==J){	bmSource.setColor(32); 	bmSource.setHsbId(4101);	bmSource.setGrade(Grade);}
if (beamtypes==FJ){  	bmSource.setColor(32); 	bmSource.setHsbId(41147);	bmSource.setGrade(Grade);}
if (beamtypes==TR){  	bmSource.setColor(6);		bmSource.setHsbId(53333);	bmSource.setGrade(Grade);}
if (beamtypes==K){  	bmSource.setColor(32); 	bmSource.setHsbId(53337);	bmSource.setGrade(Grade);}
if (beamtypes==ST){  	bmSource.setColor(1); 	bmSource.setHsbId(53336);	bmSource.setGrade(Grade);	bmSource.setType(_kSFTransom);}
if (beamtypes==DT){  	bmSource.setColor(32); 	bmSource.setHsbId(53338);	bmSource.setGrade(Grade);}  
if (beamtypes==IJ){	bmSource.setColor(32); 	bmSource.setHsbId(53339);	bmSource.setGrade(Grade);}
if (beamtypes==B){  	bmSource.setColor(40); 	bmSource.setHsbId(53334);	bmSource.setGrade(Grade);}
if (beamtypes==SP){  	bmSource.setColor(55); 	bmSource.setHsbId(53335);	bmSource.setGrade(Grade);}
if (beamtypes==LJ){  	bmSource.setColor(9); 	bmSource.setHsbId(53340);	bmSource.setGrade(Grade);}
if (beamtypes==LO){  	bmSource.setColor(110); 	bmSource.setHsbId(53341);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setInformation("Loose Material");	bmSource.setLabel("Loose");}
if (beamtypes==LST){ 	bmSource.setColor(20); 	bmSource.setHsbId(53342);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setInformation("Loose Steel");	bmSource.setLabel("Loose Steel");}
if (beamtypes==LP){ 	bmSource.setColor(111); 	bmSource.setHsbId(53343);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setInformation("Loose Packer");	bmSource.setLabel("LP");}
if (beamtypes==LK){  	bmSource.setColor(40); 	bmSource.setHsbId(53344);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setInformation("Loose Kerto");	bmSource.setLabel("LK");}
if (beamtypes==LT){  	bmSource.setColor(181); 	bmSource.setHsbId(53345);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setInformation("Loose Trimmer");	bmSource.setLabel("LT");}
}
}
}
//***********************************************************************
//***********************************************************************
//this section is for insulation
if (Grouptypes==WallBeams){
	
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

if (beamtypes==BP){  				bmSource.setColor(32); 	bmSource.setHsbId(32);}
if (beamtypes==Blocking){  		bmSource.setColor(32); 	bmSource.setHsbId(12);}
if (beamtypes==BlockBACK){  	bmSource.setColor(32);	bmSource.setHsbId(412);}
if (beamtypes==TP){  				bmSource.setColor(32); 	bmSource.setHsbId(4);}
if (beamtypes==TPL){ 				bmSource.setColor(32); 	bmSource.setHsbId(3);}
if (beamtypes==TPR){  			bmSource.setColor(32); 	bmSource.setHsbId(5);}
if (beamtypes==Stud){  			bmSource.setColor(32); 	bmSource.setHsbId(114);}
if (beamtypes==DT){  				bmSource.setColor(32); 	bmSource.setHsbId(75000);}
if (beamtypes==StudL){  			bmSource.setColor(32); 	bmSource.setHsbId(18);}
if (beamtypes==StudR){  			bmSource.setColor(32); 	bmSource.setHsbId(24);}
if (beamtypes==HDR){  			bmSource.setColor(32); 	bmSource.setHsbId(78);}
if (beamtypes==Sill){  				bmSource.setColor(32); 	bmSource.setHsbId(94);}
if (beamtypes==Transom){  		bmSource.setColor(32); 	bmSource.setHsbId(86);}
if (beamtypes==JackU){  			bmSource.setColor(32); 	bmSource.setHsbId(96);}
if (beamtypes==JackO){  			bmSource.setColor(32); 	bmSource.setHsbId(105);}
if (beamtypes==HDRSUPPORT){  bmSource.setColor(32); 	bmSource.setHsbId(79);}
if (beamtypes==Strapping){  		bmSource.setColor(32); 	bmSource.setHsbId(111);}
if (beamtypes==Post){  			bmSource.setColor(32); 	bmSource.setHsbId(138);}
if (beamtypes==Vent){  			bmSource.setColor(32); 	bmSource.setHsbId(139);}
}
}
}
//***********************************************************************
//***********************************************************************
//this section is for Steel
if (Grouptypes==Steel){
			
			String Steel = T("Steel");
			String Shotfix = T("Shotfix");
			String Baseplate = T("Baseplate");
			String Topplate = T("Top Plate");
String Types[] = {Steel,Shotfix,Baseplate,Topplate};
PropString beamtypes(1,Types,"Select Beam Type");
if (_bOnInsert) {
showDialog();
PrEntity ssE("select a set of beams to apply Steel/Shotfix/Topplate/BasePlate : ",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array

if (beamtypes==Steel){  bmSource.setColor(1); bmSource.setHsbId(53355);bmSource.setType(_kLog);}
if (beamtypes==Shotfix){  bmSource.setColor(32); bmSource.setHsbId(53356);bmSource.setType(_kPanelTopPlate);}
if (beamtypes==Baseplate){  bmSource.setColor(4); bmSource.setHsbId(53357);bmSource.setType(_kPanelPressureTreatedPlate);}
if (beamtypes==Topplate){  bmSource.setColor(4); bmSource.setHsbId(53358);bmSource.setType(_kOpeningWrap);}
}
}
}
//***********************************************************************
//***********************************************************************
//this section is for Roof timbers
		
		if (Grouptypes==TimberM){
			String R = T("Rafters");
			String COM = T("Component Item");
			String TRU = T("Truss");


String Types[] = {R,COM,TRU };
PropString beamtypes(1,Types,"Select Roof Manufactured Beam Type");

			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array

if (beamtypes==R){		bmSource.setColor(3);		bmSource.setName("Manufactured Rafter");		bmSource.setSubLabel2("");		bmSource.setLabel("");}
if (beamtypes==TRU ){	bmSource.setColor(5); 	bmSource.setName("TRUSS");					bmSource .setSubLabel2("TRUSS");	bmSource .setLabel("");}
if (beamtypes==COM ){	bmSource .setColor(4); 	bmSource .setName("Roof Component");			bmSource .setSubLabel2("Component");	bmSource .setLabel("");}
}
}
//***********************************************************************

return;
}

#End
#BeginThumbnail

#End
