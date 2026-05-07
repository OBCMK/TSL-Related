#Version 7
#BeginDescription
Version 1.1   12.07.2006   bhassett@century.ie

    - STME updated to include grades: SteelCut, SteelFabriacted and SteelZinga
    - FSC updated to change steel grade to SteelCut and include beam type I-Joist
    - FME updated to change steel grade to SteelCut 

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
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
String WME = T("Wall Manufactured Elements");
String WMC = T("Wall Manufactured Component");
String WSC = T("Wall Stock Component");
String FME = T("Floor Manufactured Elements");
String FMC = T("Floor Manufactured Component");
String FSC = T("Floor Stock Component");
String RME = T("Roof Manufactured Elements");
String RMC = T("Roof Manufactured Component");
String RSC = T("Roof Stock Component");
String SME = T("Sheet Manufactured Elements");
String SMC = T("Sheet Manufactured Component");
String SSC = T("Sheet Stock Component");
String IME = T("Insulation Manufactured Elements");
String IMC = T("Insulation Manufactured Component");
String ISC = T("Insulation Stock Component");
String STME = T("Steel Manufactured Elements");

String Groups[] = {WME,WMC,WSC,FME,FMC,FSC,RME,RMC,RSC,STME,SME,SMC,SSC,IME,IMC,ISC};
PropString Grouptypes(0,Groups,"Select Groups");

GenBeam gb[0];	

if(_bOnInsert){
		showDialog();
		
//WME Only ***************************************************************************************************
if (Grouptypes==WME){
	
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

//WMC Only ***************************************************************************************************
if (Grouptypes==WMC){
	
	String Sample = T("Sample");
	String Misc = T("Misc Items");
	
	
String Types[] = {Misc,Sample};
PropString beamtypes(1,Types,"Select Beam Type");
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");
			
			PropString Infor(3,T(" "),T("Function"));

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

if (beamtypes==Misc){  					bmSource.setInformation(Infor); 	bmSource.setColor(32); 	bmSource.setHsbId(125000);	bmSource.setName("Loose Misc Timber");		bmSource.setSubLabel2("Manufactured Component");	bmSource.setGrade(Grade);}
if (beamtypes==Sample){  				bmSource.setInformation(Infor); 	bmSource.setColor(32); 	bmSource.setHsbId(32);		bmSource.setName("Sample");			bmSource.setSubLabel2("Manufactured Component");	bmSource.setGrade(Grade);}
}
}
}

//WSC***********************************************************************
	
		
		if (Grouptypes==WSC){
			String LooseStuds = T("Studs");
						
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

//FME***********************************************************************

if (Grouptypes==FME){
	
	String J = T("Joist");
	String TR = T("Trimmer");
	String FJ = T("Facing Joist");
	String ST = T("SteelCut");
	String K = T("Kerto");
	String KQ = T("Kerto Q");
	String KS = T("Kerto S");
	String DT = T("Detailed/splayed Joist");
	String IJ = T("Finn Joist - (I Joist)");
	String B = T("Bridging");
	String SP = T("Solid Bridging/Packer");
	String LJ = T("Split Beam - Larger Size");
	
	

String Types[] = {J,FJ,TR,K,KQ,KS,ST,DT,IJ,B,SP};
PropString beamtypes(2,Types,"Select Floor Beam Type");
String stTR = T("Treated");
String stWh = T("White");
String stGrades[] = {stWh,stTR};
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


if (beamtypes==J){	bmSource.setColor(32); 	bmSource.setHsbId(4101);	bmSource.setGrade(Grade);		bmSource.setName("Joist");				bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==FJ){  	bmSource.setColor(32); 	bmSource.setHsbId(41147);	bmSource.setGrade(Grade);		bmSource.setName("Facing Joist");			bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==TR){  	bmSource.setColor(6);		bmSource.setHsbId(53333);	bmSource.setGrade(Grade);		bmSource.setName("Trimmer");			bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==K){  	bmSource.setColor(32); 	bmSource.setHsbId(53337);	bmSource.setGrade(Grade);		bmSource.setName("Kerto");				bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==KQ){  	bmSource.setColor(32); 	bmSource.setHsbId(533371);	bmSource.setGrade("KERTO Q");	bmSource.setName("Kerto Q");			bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==KS){  	bmSource.setColor(32); 	bmSource.setHsbId(533372);	bmSource.setGrade("KERTO S");	bmSource.setName("Kerto S");			bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}
if (beamtypes==ST){  	bmSource.setColor(12); 	bmSource.setHsbId(53355);	bmSource.setGrade("SteelCut");	bmSource.setType(_kLog);				bmSource.setName("SteelCut");	bmSource.setBeamCode("SteelCut");		bmSource.setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==DT){  	bmSource.setColor(32); 	bmSource.setHsbId(53338);	bmSource.setGrade(Grade);		bmSource.setName("Detailed/splayed Joist");	bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}  
if (beamtypes==IJ){	bmSource.setColor(32); 	bmSource.setHsbId(53339);	bmSource.setGrade("FJI");		bmSource.setName("FJI");				bmSource .setSubLabel2("Manufactured Element"); 			bmSource.setLabel("");}  
if (beamtypes==B){  	bmSource.setColor(40); 	bmSource.setHsbId(53334);	bmSource.setGrade(Grade);		bmSource.setName("Bridging");			bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==SP){  	bmSource.setColor(55); 	bmSource.setHsbId(53335);	bmSource.setGrade(Grade);		bmSource.setName("Solid Bridging/Packer");	bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==LJ){  	bmSource.setColor(9); 	bmSource.setHsbId(53340);	bmSource.setGrade(Grade);		bmSource.setName("Split Beam - Larger Size");	bmSource .setSubLabel2("Manufactured Element");			bmSource.setLabel("");}

}
}
}
	
//FMC Only ***************************************************************************************************
if (Grouptypes==FMC){
	
	String Sample = T("Sample");
	
	
String Types[] = {Sample};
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

if (beamtypes==Sample){  				bmSource.setColor(32); 	bmSource.setHsbId(32);		bmSource.setName("Sample");			bmSource.setSubLabel2("Manufactured Component");	bmSource.setGrade(Grade);}
}
}
}

	
//FSC***********************************************************************

if (Grouptypes==FSC){
	

	String LO = T("Joist");
	String LP = T("Packer");
	String LST = T("SteelCut");
	String LK = T("Kerto");
	String LKQ = T("Kerto Q");
	String LKS = T("Kerto S");
	String LT = T("Trimmer");
	String SteelCut = T("SteelCut");
	String Shotfix = T("Shotfixing");
	String LIJ = T("Finn Joist - (I Joist)");
	
	

String Types[] = {LO,LP,LST,LIJ,LK,LKQ,LKS,LT,SteelCut,Shotfix};
PropString beamtypes(2,Types,"Select Floor Beam Type");
String stTR = T("Treated");
String stWh = T("White");
String stGrades[] = {stWh,stTR};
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

if (beamtypes==Shotfix){bmSource.setColor(32); bmSource.setHsbId(53356);												bmSource.setType(_kPanelTopPlate);bmSource.setName("ShotFixing");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==SteelCut){bmSource.setColor(12); bmSource.setHsbId(53355);	bmSource.setGrade("SteelCut");			bmSource.setType(_kLog);		bmSource.setName("SteelCut");				bmSource.setSubLabel2("Manufactured Element");			bmSource.setLabel("");}
if (beamtypes==LO){  	bmSource.setColor(110); 	bmSource.setHsbId(53341);	bmSource.setGrade(Grade);				bmSource.setType(_kSFVent);	bmSource.setName("Loose Material");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LST){ 	bmSource.setColor(12); 	bmSource.setHsbId(533551);	bmSource.setGrade("SteelCut");			bmSource.setType(_kLog);		bmSource.setName("Loose Steel");			bmSource.setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LP){ 	bmSource.setColor(111); 	bmSource.setHsbId(53343);	bmSource.setGrade(Grade);				bmSource.setType(_kSFVent);	bmSource.setName("Loose Packer");			bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LK){  	bmSource.setColor(40); 	bmSource.setHsbId(53344);	bmSource.setGrade(Grade);				bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto");			bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LKQ){ bmSource.setColor(40); 	bmSource.setHsbId(533441);	bmSource.setGrade("KERTO Q");			bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto Q");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LKS){ bmSource.setColor(40); 	bmSource.setHsbId(533442);	bmSource.setGrade("KERTO S");			bmSource.setType(_kSFVent);	bmSource.setName("Loose Kerto S");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LT){  	bmSource.setColor(181); 	bmSource.setHsbId(53345);	bmSource.setGrade(Grade);				bmSource.setType(_kSFVent);	bmSource.setName("Loose Trimmer");		bmSource .setSubLabel2("Stock");					bmSource.setLabel("");}
if (beamtypes==LIJ){	bmSource.setColor(32); 	bmSource.setHsbId(533391);	bmSource.setGrade("FJI");				bmSource.setType(_kSFVent);	bmSource.setName("Loose FJI");}
}
}
}
	

//RME Only ***************************************************************************************************
if (Grouptypes==RME){
	
	String Sample = T("Sample");
	
	
String Types[] = {Sample};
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

if (beamtypes==Sample){  				bmSource.setColor(32); 	bmSource.setHsbId(32);		bmSource.setName("Sample");			bmSource.setSubLabel2("Manufactured Component");	bmSource.setGrade(Grade);}
}
}
}
		
//RMC***********************************************************************

		
		if (Grouptypes==RMC){
			String R = T("Rafter");
			String COM = T("Component Item");
			String TRU = T("Truss");
			String VB = T("Valley Board");
			String VLB = T("Valley Lay Board");
			String VBR = T("Valley Bridging");
			String LVR = T("Valley Rafter");
			String CJ = T("Ceiling Joist");
			String RB = T("Ridge Board");
			String LHIP = T("Hip Rafter");
			String LTR = T("Trimmer");
			String LWP = T("Wallplate");


String Types[] = {R,COM,TRU,VB,VLB,VBR,LVR,CJ,RB,LHIP,LTR,LWP };

PropString beamtypes(1,Types,"Select Roof Manufactured Beam Type");
			String stTR = T("Treated");
			String stWh = T("White");
			String stGrades[] = {stWh,stTR};
			PropString Grade(2,stGrades,"Treated/White");
			String stY = T("Yes");
			String stN = T("No");
			String stDetailed[] = {stN,stY};
			PropString Detailed(3,stDetailed,"To be detailed");
			
			
			

			showDialog();			
PrEntity ssE("select a set of beams",Beam());
if (!ssE.go()) { // the user did cancel
eraseInstance();
return;
}


Beam arBeams[] = ssE.beamSet();
for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
Beam bmSource = arBeams[b]; // do this for each beam of the array

if (beamtypes==R)		{		bmSource.setColor(3);			bmSource.setName("Manufactured Rafter");					bmSource.setGrade(Grade);	bmSource.setSubLabel2("Manufactured Component");	bmSource.setLabel("");	bmSource.setHsbId("900300");	bmSource.setBeamCode(Detailed);}
if (beamtypes==TRU )	{		bmSource.setColor(5); 		bmSource.setName("TRUSS");								bmSource.setGrade(Grade);	bmSource.setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource.setHsbId("900301");	bmSource.setBeamCode(Detailed);}
if (beamtypes==COM ){		bmSource .setColor(4); 		bmSource .setName("Roof Component");						bmSource.setGrade(Grade);	bmSource.setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource.setHsbId("900302");	bmSource.setBeamCode(Detailed);	bmSource.setSubLabel("Manufactured Component");}
if (beamtypes==VB){			bmSource .setColor(2);		bmSource .setName("Valley Board");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002001");	bmSource.setBeamCode(Detailed);}
if (beamtypes==VLB){			bmSource .setColor(1);		bmSource .setName("Valley Lay Board");					bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002011");	bmSource.setBeamCode(Detailed);}
if (beamtypes==VBR){			bmSource .setColor(2);		bmSource .setName("Valley Bridging");						bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002021");	bmSource.setBeamCode(Detailed);}
if (beamtypes==LVR){			bmSource .setColor(220);		bmSource .setName("Valley Rafter");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002031");	bmSource.setBeamCode(Detailed);}
if (beamtypes==CJ){			bmSource .setColor(33);		bmSource .setName("Ceiling Joist");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002041");	bmSource.setBeamCode(Detailed);}
if (beamtypes==RB){			bmSource .setColor(31);		bmSource .setName("Ridge Board");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002051");	bmSource.setBeamCode(Detailed);}
if (beamtypes==LHIP){		bmSource .setColor(211);		bmSource .setName("Hip Rafter");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002061");	bmSource.setBeamCode(Detailed);}
if (beamtypes==LTR){			bmSource .setColor(130);		bmSource .setName("Trimmer");								bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002081");	bmSource.setBeamCode(Detailed);}
if (beamtypes==LWP){		bmSource .setColor(130);		bmSource .setName("Wallplate");							bmSource.setGrade(Grade);	bmSource .setSubLabel2("Manufactured Component");	bmSource .setLabel("");	bmSource .setHsbId("9002091");	bmSource.setBeamCode(Detailed);}

}
}
//RSC***********************************************************************
		

		
		if (Grouptypes==RSC){
			String VB = T("Valley Board");
			String VLB = T("Valley Lay Board");
			String VBR = T("Valley Bridging");
			String LVR = T("Valley Rafter");
			String CJ = T("Ceiling Joist");
			String RB = T("Ridge Board");
			String LHIP = T("Hip Rafter");
			String LR = T("Rafter");
			String LTR = T("Trimmer");
			String LWP = T("Wallplate");
			
			String Types[] = {LR,VB,VLB,VBR,LVR,CJ,RB,LHIP,LTR,LWP };
			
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


		

if (beamtypes==VB){					bmSource .setColor(2);		bmSource .setName("Loose Valley Board");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900200");}
if (beamtypes==VLB){					bmSource .setColor(1);		bmSource .setName("Loose Valley Lay Board");		bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900201");}
if (beamtypes==VBR){					bmSource .setColor(2);		bmSource .setName("Loose Valley Bridging");		bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900202");}
if (beamtypes==LVR){					bmSource .setColor(220);		bmSource .setName("Loose Valley Rafter");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900203");}
if (beamtypes==CJ){					bmSource .setColor(33);		bmSource .setName("Loose Ceiling Joist");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900204");}
if (beamtypes==RB){					bmSource .setColor(31);		bmSource .setName("Loose Ridge Board");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900205");}
if (beamtypes==LHIP){				bmSource .setColor(211);		bmSource .setName("Loose Hip Rafter");			bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900206");}
if (beamtypes==LR){					bmSource .setColor(2);		bmSource .setName("Loose Rafter");					bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900207");}
if (beamtypes==LTR){					bmSource .setColor(130);		bmSource .setName("Loose Trimmer");				bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900208");}
if (beamtypes==LWP){				bmSource .setColor(130);		bmSource .setName("Loose Wallplate");				bmSource.setGrade(Grade);	bmSource .setSubLabel2("Stock");	bmSource .setLabel("");	bmSource .setHsbId("900209");}
}
}
	

//STME*********************************************************************************************************************
if (Grouptypes==STME){
			
			String Steel = T("Steel");
			String SteelFabricated = T("SteelFabricated");
			String SteelCut = T("SteelCut");
			String SteelGalvZinga = T("SteelGalvZinga");
			String Shotfix = T("Shotfix");
			String Baseplate = T("Baseplate");
			String Topplate = T("Top Plate");
			String LSteel = T("Loose Steel");

String Types[] = {SteelCut,SteelFabricated,SteelGalvZinga,Shotfix,Baseplate,Topplate,LSteel};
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

if (beamtypes==Steel){  						bmSource.setColor(1); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("Steel");	 			bmSource.setGrade("Steel");				bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==SteelFabricated){  			bmSource.setColor(173); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("SteelFabricated");	 	bmSource.setGrade("SteelFabricated");		bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==SteelCut){  					bmSource.setColor(12); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("SteelCut");	 		bmSource.setGrade("SteelCut");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==SteelGalvZinga){  			bmSource.setColor(253); 	bmSource.setHsbId(53355);	bmSource.setType(_kLog);				bmSource.setName("SteelGalvZinga");		bmSource.setGrade("SteelGalvZinga");		bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Shotfix){  						bmSource.setColor(32); 	bmSource.setHsbId(53356);	bmSource.setType(_kPanelTopPlate);			bmSource.setName("ShotFixing");			bmSource.setGrade("Treated");			bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Baseplate){  					bmSource.setColor(4); 	bmSource.setHsbId(53357);	bmSource.setType(_kPanelPressureTreatedPlate);	bmSource.setName("Base Plate");			bmSource.setGrade("Steel");				bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==Topplate){  					bmSource.setColor(4); 	bmSource.setHsbId(53358);	bmSource.setType(_kOpeningWrap);			bmSource.setName("Top Plate");			bmSource.setGrade("Steel");				bmSource.setSubLabel2("Manufactured Element");}
if (beamtypes==LSteel){  						bmSource.setColor(12); 	bmSource.setHsbId(533551);	bmSource.setType(_kLog);				bmSource.setName("Loose Steel");	 		bmSource.setGrade("SteelCut");			bmSource.setSubLabel2("Stock");}
}
}
}

//SME***********************************************************************


if (Grouptypes==SME){
	
			String P = T("Plywood");
			String O = T("OSB");

			String Types[] = {P,O };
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
}
}
//SME***********************************************************************
if (Grouptypes==SMC){
	
			String P = T("Plywood");
			String O = T("OSB");

			String Types[] = {P,O};
			PropString beamtypes(1,Types,"Select Sheet Type");
			showDialog();			
			
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of sheets : "),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			gb.append((GenBeam)ents[i]);

	for (int g = 0; g < gb.length(); g++){
		
if (beamtypes==P){					gb[g].setColor(1);		gb[g].setName("Plywood");			gb[g].setSubLabel2("Manufactured Component");	gb[g].setLabel("");	gb[g].setMaterial("Plywood");}
if (beamtypes==O){					gb[g].setColor(1);		gb[g].setName("OSB");				gb[g].setSubLabel2("Manufactured Component");	gb[g].setLabel("");  	gb[g].setMaterial("OSB");}
}
}
//SMC***********************************************************************
//this section is for Sheeting

if (Grouptypes==SSC){
	
			String P = T("Plywood");
			String O = T("OSB");

			String Types[] = {P,O };
			PropString beamtypes(1,Types,"Select Sheet Type");
			showDialog();			
			
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of sheets : "),GenBeam());
		if (ssE.go())
			ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			gb.append((GenBeam)ents[i]);

	for (int g = 0; g < gb.length(); g++){
		
if (beamtypes==P){					gb[g].setColor(1);		gb[g].setName("Loose Plywood");	gb[g].setSubLabel2("Manufactured Component");	gb[g].setLabel("");	gb[g].setMaterial("Plywood");}
if (beamtypes==O){					gb[g].setColor(1);		gb[g].setName("Loose OSB");			gb[g].setSubLabel2("Manufactured Component");	gb[g].setLabel("");  	gb[g].setMaterial("OSB");}
}
}

//IME***********************************************************************

if (Grouptypes==IME){
			String LI = T("Factory Rigid Insulation");

			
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
		

if (beamtypes==LI){					gb[g].setColor(5);		gb[g].setName("Factory Rigid Insulation");			gb[g].setMaterial("TW55");		gb[g].setSubLabel2("Manufactured Element");	gb[g].setLabel("");}

}
}
//IMC***********************************************************************

if (Grouptypes==IMC){
			String LI = T("Factory Rigid Insulation");

			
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
		

if (beamtypes==LI){					gb[g].setColor(5);		gb[g].setName("Factory Rigid");			gb[g].setMaterial("TW55");		gb[g].setSubLabel2("Manufactured Component");	gb[g].setLabel("");}

}
}
//ISC***********************************************************************

if (Grouptypes==ISC){
			String LI = T("Rigid Insulation");

			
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



return;

}













#End
#BeginThumbnail










#End
