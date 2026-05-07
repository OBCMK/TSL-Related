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
String TimberM = T("Roof Timber - Manufactured Components");
String Sheeting = T("Sheeting - Manu. Elements/Stock");
String Insulation = T("Insulation - Stock");
String Beams = T("Timbers - Stock Items");
String Floor = T("Floor - Manu. Elements/Components/Stock");
String WallBeams = T(" Wall - Manu. Elements/Components/Stock");
String Steel = T("Structural - Manu. Elements/Components/Stock");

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
			
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");
			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array


		

if (beamtypes==LooseStuds){			bmSource .setColor(1);		bmSource .setName("Loose Studs");				bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel(""); 	bmSource .setHsbId("900100");}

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
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");
			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array


		

if (beamtypes==VB){					bmSource .setColor(254);		bmSource .setName("Loose Valley Board");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900200");}
if (beamtypes==VLB){					bmSource .setColor(254);		bmSource .setName("Loose Valley Lay Board");		bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900201");}
if (beamtypes==VBR){					bmSource .setColor(254);		bmSource .setName("Loose Valley Bridging");		bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900202");}
if (beamtypes==LVR){					bmSource .setColor(220);		bmSource .setName("Loose Valley Rafter");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900203");}
if (beamtypes==CJ){					bmSource .setColor(33);		bmSource .setName("Loose Ceiling Joist");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900204");}
if (beamtypes==RB){					bmSource .setColor(31);		bmSource .setName("Loose Ridge Board");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900205");}
if (beamtypes==LHIP){				bmSource .setColor(211);		bmSource .setName("Loose Hip Rafter");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900206");}
if (beamtypes==LR){					bmSource .setColor(2);		bmSource .setName("Loose Rafter");					bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900207");}
if (beamtypes==LTR){					bmSource .setColor(130);		bmSource .setName("Loose Trimmer");				bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900208");}
}
}
//***********************************************************************
//this section is for Sheeting

if (Grouptypes==Sheeting){
	
			String P = T("Plywood");
			String O = T("OSB");
			String LP = T("Loose Plywood");
			String LO = T("Loose OSB");
			String Types[] = {P,O,LP,LO };
			PropString beamtypes(1,Types,"Select Sheet Type");
			showDialog();			
			
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of sheets : "),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			gb.append((GenBeam)ents[i]);

	for (int g = 0; g < gb.length(); g++){
		
if (beamtypes==P){					gb[g].setColor(1);		gb[g].setName("Plywood");			gb[g].setSubLabel2("Manufactured Element");	gb[g].setLabel("");	gb[g].setMaterial("Plywood");}
if (beamtypes==O){					gb[g].setColor(1);		gb[g].setName("OSB");				gb[g].setSubLabel2("Manufactured Element");	gb[g].setLabel("");  	gb[g].setMaterial("OSB");}
if (beamtypes==LP){					gb[g].setColor(1);		gb[g].setName("Loose Plywood");	gb[g].setSubLabel2("Stock");	gb[g].setLabel("");	gb[g].setMaterial("Plywood");}
if (beamtypes==LO){					gb[g].setColor(1);		gb[g].setName("Loose OSB");			gb[g].setSubLabel2("Stock");	gb[g].setLabel("");  	gb[g].setMaterial("OSB");}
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
		

if (beamtypes==LI){					gb[g].setColor(5);		gb[g].setName("Loose Rigid Insulation");			gb[g].setMaterial("TW55");		gb[g].setSubLabel2("Stock");	gb[g].setLabel("");}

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
	String KQ = T("Kerto Q");
	String KS = T("Kerto S");
	String DT = T("Detailed/splayed Joist");
	String IJ = T("Finn Joist - (I Joist)");
	String B = T("Bridging");
	String SP = T("Solid Bridging/Packer");
	String LJ = T("Split Beam - Larger Size");
	String LO = T("Loose Timber");
	String LP = T("Loose Packer");
	String LST = T("Loose Steel");
	String LK = T("Loose Kerto");
	String LKQ = T("Loose Kerto Q");
	String LKS = T("Loose Kerto S");
	String LT = T("Loose Trimmer");
	
	

String Types[] = {J,FJ,TR,K,KQ,KS,ST,DT,IJ,B,SP,LJ,LO,LP,LST,LK,LKQ,LKS,LT};
PropString beamtypes(2,Types,"Select Floor Beam Type");
String stTR = T("Treated");
String stWh = T("White");
String stGrades[] = {stTR,stWh};
PropString Grade(3,stGrades,"Treated/White");

PropString Infor(1,T(" "),T("Enter Information"));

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


if (beamtypes==J){	bmSource.setColor(32); 	bmSource.setHsbId(4101);	bmSource.setGrade(Grade);	bmSource.setName("Joist");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==FJ){  	bmSource.setColor(32); 	bmSource.setHsbId(41147);	bmSource.setGrade(Grade);	bmSource.setName("Facing Joist");						bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==TR){  	bmSource.setColor(6);		bmSource.setHsbId(53333);	bmSource.setGrade(Grade);	bmSource.setName("Trimmer");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==K){  	bmSource.setColor(32); 	bmSource.setHsbId(53337);	bmSource.setGrade(Grade);	bmSource.setName("Kerto");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==KQ){  	bmSource.setColor(32); 	bmSource.setHsbId(533371);	bmSource.setGrade(Grade);	bmSource.setName("Kerto Q");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==KS){  	bmSource.setColor(32); 	bmSource.setHsbId(533372);	bmSource.setGrade(Grade);	bmSource.setName("Kerto S");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}


if (beamtypes==ST){  	bmSource.setColor(1); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);	bmSource.setName("Steel");							bmSource.setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==DT){  	bmSource.setColor(32); 	bmSource.setHsbId(53338);	bmSource.setGrade(Grade);	bmSource.setName("Detailed/splayed Joist");					bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}  
if (beamtypes==IJ){	bmSource.setColor(32); 	bmSource.setHsbId(53339);	bmSource.setGrade(Grade);	bmSource.setName("FJI");							bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}  
if (beamtypes==B){  	bmSource.setColor(40); 	bmSource.setHsbId(53334);	bmSource.setGrade(Grade);	bmSource.setName("Bridging");							bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==SP){  	bmSource.setColor(55); 	bmSource.setHsbId(53335);	bmSource.setGrade(Grade);	bmSource.setName("Solid Bridging/Packer");					bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==LJ){  	bmSource.setColor(9); 	bmSource.setHsbId(53340);	bmSource.setGrade(Grade);	bmSource.setName("Split Beam - Larger Size");					bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==LO){  	bmSource.setColor(110); 	bmSource.setHsbId(53341);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Material");	bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LST){ 	bmSource.setColor(1); 	bmSource.setHsbId(53355);	bmSource.setGrade(Grade);	bmSource.setType(_kLog);	bmSource.setName("Loose Steel");		bmSource.setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LP){ 	bmSource.setColor(111); 	bmSource.setHsbId(53343);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Packer");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LK){  	bmSource.setColor(40); 	bmSource.setHsbId(53344);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LKQ){ bmSource.setColor(40); 	bmSource.setHsbId(533441);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto Q");	bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LKQ){ bmSource.setColor(40); 	bmSource.setHsbId(533442);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto S");	bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}


if (beamtypes==LT){  	bmSource.setColor(181); 	bmSource.setHsbId(53345);	bmSource.setGrade(Grade);	bmSource.setType(_kSFVent);	bmSource.setName("Loose Trimmer");	bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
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
	String HDRSUPPORT = T("Supporting Beams");
	String Post = T("Post");
	String Vent = T("Vent");
	String Strapping = T("Strapping");
	
String Types[] = {BP,TP,DT,TPL,TPR,Stud,StudL,StudR,Sill,Transom,HDR,HDRSUPPORT,JackU,JackO,Blocking,BlockBACK,Post,Vent,Strapping};
PropString beamtypes(1,Types,"Select Beam Type");
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");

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

if (beamtypes==BP){  				bmSource.setColor(32); 	bmSource.setHsbId(32);		bmSource.setName("Bottom Plate");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Blocking){  		bmSource.setColor(32); 	bmSource.setHsbId(12);		bmSource.setName("Blocking");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==BlockBACK){  	bmSource.setColor(32);	bmSource.setHsbId(412);		bmSource.setName("Back Blocking");		bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==TP){  				bmSource.setColor(32); 	bmSource.setHsbId(4);		bmSource.setName("Top Plate");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==TPL){ 				bmSource.setColor(32); 	bmSource.setHsbId(3);		bmSource.setName("Splayed Top Plate - Left");	bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==TPR){  			bmSource.setColor(32); 	bmSource.setHsbId(5);		bmSource.setName("Splayed Top Plate - Right");	bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Stud){  			bmSource.setColor(32); 	bmSource.setHsbId(114);		bmSource.setName("Studs");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==DT){  				bmSource.setColor(32); 	bmSource.setHsbId(75000);	bmSource.setName("Double Top");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==StudL){  			bmSource.setColor(32); 	bmSource.setHsbId(18);		bmSource.setName("Studs");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==StudR){  			bmSource.setColor(32); 	bmSource.setHsbId(24);		bmSource.setName("Studs");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==HDR){  			bmSource.setColor(32); 	bmSource.setHsbId(78);		bmSource.setName("Header");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Sill){  				bmSource.setColor(32); 	bmSource.setHsbId(94);		bmSource.setName("Sill");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Transom){  		bmSource.setColor(32); 	bmSource.setHsbId(86);		bmSource.setName("Transom");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==JackU){  			bmSource.setColor(32); 	bmSource.setHsbId(96);		bmSource.setName("Jacks under Ope");		bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==JackO){  			bmSource.setColor(32); 	bmSource.setHsbId(105);		bmSource.setName("Jacks over Ope");		bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==HDRSUPPORT){  bmSource.setColor(32); 	bmSource.setHsbId(79);		bmSource.setName("Supporting Beams");		bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Strapping){  		bmSource.setColor(32); 	bmSource.setHsbId(111);		bmSource.setName("Strapping");			bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Post){  			bmSource.setColor(32); 	bmSource.setHsbId(138);		bmSource.setName("Post");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
if (beamtypes==Vent){  			bmSource.setColor(32); 	bmSource.setHsbId(139);		bmSource.setName("Vent");				bmSource.setSubLabel2("Manufactured Element");	bmSource.setGrade(Grade);}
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
			String LSteel = T("Loose Steel");
			String LShotfix = T("Loose Shotfix");
			String LBaseplate = T("Loose Baseplate");
			String LTopplate = T("Loose Top Plate");
String Types[] = {Steel,Shotfix,Baseplate,Topplate,LSteel,LShotfix,LBaseplate,LTopplate};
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

if (beamtypes==Steel){  			bmSource.setColor(1); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("Steel");				bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Shotfix){  			bmSource.setColor(32); 	bmSource.setHsbId(53356);	bmSource.setType(_kPanelTopPlate);		bmSource.setName("ShotFixing");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Baseplate){  		bmSource.setColor(4); 	bmSource.setHsbId(53357);	bmSource.setType(_kPanelPressureTreatedPlate);	bmSource.setName("Base Plate");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Topplate){  		bmSource.setColor(4); 	bmSource.setHsbId(53358);	bmSource.setType(_kOpeningWrap);			bmSource.setName("Top Plate");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==LSteel){  			bmSource.setColor(1); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("Loose Steel");			bmSource.setSubLabel2("Stock");}
if (beamtypes==LShotfix){  		bmSource.setColor(32); 	bmSource.setHsbId(53356);	bmSource.setType(_kPanelTopPlate);		bmSource.setName("Loose ShotFixing");		bmSource.setSubLabel2("Stock");}
if (beamtypes==LBaseplate){  	bmSource.setColor(4); 	bmSource.setHsbId(53357);	bmSource.setType(_kPanelPressureTreatedPlate);	bmSource.setName("Loose Base Plate");		bmSource.setSubLabel2("Stock");}
if (beamtypes==LTopplate){  		bmSource.setColor(4); 	bmSource.setHsbId(53358);	bmSource.setType(_kOpeningWrap);			bmSource.setName("Loose Top Plate");		bmSource.setSubLabel2("Stock");}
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
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");

			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array

if (beamtypes==R)		{		bmSource.setColor(3);		bmSource.setName("Manufactured Rafter");		bmSource.setSubLabel2("Manufactured Component");		bmSource.setGrade(Grade);	bmSource.setLabel("");	bmSource.setHsbId("900300");}
if (beamtypes==TRU )	{		bmSource.setColor(5); 	bmSource.setName("TRUSS");					bmSource.setSubLabel2("Manufactured Component");		bmSource.setGrade(Grade);	bmSource .setLabel("");	bmSource.setHsbId("900301");}
if (beamtypes==COM ){		bmSource .setColor(4); 	bmSource .setName("Roof Component");			bmSource.setSubLabel2("Manufactured Component");		bmSource.setGrade(Grade);	bmSource .setLabel("");	bmSource.setHsbId("900302");	bmSource.setInformation("Component");}
}
}
//***********************************************************************


return;

}




#End
#BeginThumbnail




#End
