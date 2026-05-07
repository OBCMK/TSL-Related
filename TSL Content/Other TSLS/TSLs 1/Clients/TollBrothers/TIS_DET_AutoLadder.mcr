#Version 8
#BeginDescription
Version 3.34 Only one ladder goes in at double T connections
Version 2.33 Revised Module names to remove the extra underscores
Version 2.32 Revised Module name for Extra side components
Version 2.31 Sets BeamCode to MOD
Version 2.3 bugfix for rung material and grade
Version 2.3 Revised with new rules
Version 2.2 added 2 new scenarios
Version 2.1 Will try a different side before taking a ladder off modulation. Sheeting now only needs 1" nailing.
Version 2.0 Will move a stud is necessary
Version 1.9 Corrected Height at top and start top for all other ladder types
Version 1.8 Bugfix + New 3 Stud scenarios
Version 1.7 Added a new scenario
Version 1.6 Re-designed the components when no room is available
Version 1.5 New Rung distribution
Version 1.4 New components next to ladders
Version 1.3 Revised the 9' rule to 8'11-5/8" (no VTP), Mat/Grades added to Rungs, should have no contact marble issue.
v1.2: 26-Sep-2007: David Rueda (dr@hsb-cad.com)
v1.1: 04-Sep-2007: David Rueda (dr@hsb-cad.com)
v1.0: 12-Jul-2007: David Rueda (dr@hsb-cad.com)
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 NORTH AMERICA

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 34
#KeyWords 
#BeginContents
int nScenarioDebug=0;


Unit(1,"inch");
double dTolerance=U(.1);
PropDouble dMaleElW(0, U(3.5), T("Male wall width"));
String sModuleName,sModuleName2;
int nComponentColor=2;
int nErrorColor=5;
int bSeeAllMessages=true;

//For Tool_Component TSL
Beam lstBeams[0];

//Insert donde in script.
if(_bOnInsert){
	//Select an element
	_Element.append(getElement(T("Select an element")));
	_Pt0 = getPoint("Select an insertion point.");
	//showDialogOnce();
	 return;
}

if(_Element.length()==0){
	eraseInstance(); 
	return;
}
	
//Assign selected element to el.
Element el = _Element0;
CoordSys csEl = el.coordSys();
Point3d ptOrg=csEl.ptOrg();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Vector3d vzC = csEl.vecZ();

Wall w=(Wall)el;
if(!w.bIsValid()){
	eraseInstance();
	return;
}

String sInteriorCodes[]={"B","D"};
String sExteriorCodes[]={"A","C"};
double dWH=w.baseHeight();
int bExteriorWall;
String sWallCode=el.code();
if(sExteriorCodes.find(sWallCode)!=-1){
	bExteriorWall=true;
}
//set Module name
sModuleName="LAD" + int(el.dBeamWidth()+U(1)) + "_";
sModuleName2="2x"+ int(el.dBeamWidth()+U(1)) + "_";

assignToElementGroup(el,TRUE,0,'Z');

Beam arBmAll[]=el.beam();
Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);

//Relocate _Pt0
_Pt0+=vy*vy.dotProduct(csEl.ptOrg()-_Pt0);

if(el.vecZ().dotProduct(_Pt0 - el.ptOrg()) >= U(0)) {
	_Pt0=_Pt0.projectPoint(Plane(el.ptOrg(),el.vecZ()),0);
	vzC = -vzC;
}
else {
	_Pt0 = _Pt0.projectPoint(Plane(el.ptOrg()-el.dBeamWidth()*el.vecZ(),el.vecZ()),0);
}
//vzC is always going in the walls


//Getting closer studs to insertion point
Beam bmLeft, bmRight;
double dDistL, dDistR;
dDistL=dDistR=U(100000);
int nOneOnZero=0;
for(int b=0;b<arBmVertical.length();b++){
	Beam bm=arBmVertical[b];
	double dDistPointToBeam=vx.dotProduct(bm.ptCen()-_Pt0);
	if(abs(dDistPointToBeam)<U(0.1))nOneOnZero=1;
	if(dDistPointToBeam<0){// Beam is at left
		if(dDistL>abs(dDistPointToBeam)){
			bmLeft=bm;
			dDistL=abs(dDistPointToBeam);
		}	
	}
	else{// Beam is at right
		if(dDistR>dDistPointToBeam){
			bmRight=bm;
			dDistR=dDistPointToBeam;
		}
	}
}

//Check to see if one beam is directly in the middle and if on beam is a module to try again another direction
double dDistPointToBeamL=vx.dotProduct(bmLeft.ptCen()-_Pt0);
double dDistPointToBeamR=vx.dotProduct(bmRight.ptCen()-_Pt0);
dDistL=dDistR=U(100000);

if(bmLeft.module() != "" && abs(dDistPointToBeamR)<U(0.1) && nOneOnZero==1){
	Beam bmLeftNew,bmRightNew;
	bmLeftNew=bmRight;
	dDistL=U(0);
	for(int b=0;b<arBmVertical.length();b++){
		Beam bm=arBmVertical[b];
		double dDistPointToBeam=vx.dotProduct(bm.ptCen()-_Pt0);
		if(dDistPointToBeam>0 && dDistR>dDistPointToBeam && bm.handle()!=bmLeftNew.handle()){
			bmRightNew=bm;
			dDistR=dDistPointToBeam;
		}	
	}
	if(bmLeftNew.module().length()<1 &&  bmRightNew.module().length()<1 && bmLeftNew.bIsValid() && bmRightNew.bIsValid()){
		bmLeft=bmLeftNew;
		bmRight=bmRightNew;
	}
}
if(bmRight.module() != "" && abs(dDistPointToBeamL)<U(0.1) && nOneOnZero==1){
	Beam bmLeftNew,bmRightNew;
	bmRightNew=bmLeft;
	dDistR=U(0);
	for(int b=0;b<arBmVertical.length();b++){
		Beam bm=arBmVertical[b];
		double dDistPointToBeam=vx.dotProduct(bm.ptCen()-_Pt0);
		if(dDistPointToBeam>0 && dDistL>abs(dDistPointToBeam) && bm.handle()!=bmRightNew.handle()){
			bmLeftNew=bm;
			dDistL=abs(dDistPointToBeam);
		}	
	}
	if(bmLeftNew.module().length()<1 &&  bmRightNew.module().length()<1 && bmLeftNew.bIsValid() && bmRightNew.bIsValid()){
		bmLeft=bmLeftNew;
		bmRight=bmRightNew;
	}
}

//Getting closer studs and next closer to insertion point
Beam bmNextLeft, bmNextRight;
dDistL=dDistR=U(100000);
for(int b=0;b<arBmVertical.length();b++){
	Beam bm=arBmVertical[b];
	double dDistBeamToLeftBeam=vx.dotProduct(bmLeft.ptCen()-bm.ptCen());
	if(dDistBeamToLeftBeam>0 && bm != bmLeft ){// Left
		if(dDistL>dDistBeamToLeftBeam){
			bmNextLeft=bm;
			dDistL=dDistBeamToLeftBeam;
		}	
	}
	double dDistBeamToRightBeam=vx.dotProduct(bm.ptCen()-bmRight.ptCen());
	if(dDistBeamToRightBeam>0 && bm != bmRight ){// Right
		if(dDistR>dDistBeamToRightBeam){
			bmNextRight=bm;
			dDistR=dDistBeamToLeftBeam;
		}	
	}
}
if(dDistL==U(100000))dDistL=U(0);
if(dDistR==U(100000))dDistR=U(0);

Point3d ptElLeft=_Pt0-vx*dMaleElW*.5;	
Point3d ptElRight=_Pt0+vx*dMaleElW*.5;	
Point3d ptLeftOnLeftBm=bmLeft.ptCen()-vx*bmLeft.dD(vx)*.5;
Point3d ptRightOnLeftBm=bmLeft.ptCen()+vx*bmLeft.dD(vx)*.5;
Point3d ptLeftOnRightBm=bmRight.ptCen()-vx*bmRight.dD(vx)*.5;
Point3d ptRightOnRightBm=bmRight.ptCen()+vx*bmRight.dD(vx)*.5;
Vector3d vMaleX=vz;//Pointing from male element to female element
if(vz.dotProduct(_Pt0-(ptOrg-vz*dTolerance))>0){
	vMaleX=-vMaleX;
}

vMaleX.vis(_Pt0);
bmLeft.envelopeBody().vis(2);
bmRight.envelopeBody().vis(2);
bmNextRight.envelopeBody().vis();
bmNextLeft.envelopeBody().vis();
ptElLeft.vis();
ptElRight.vis();
ptLeftOnLeftBm.vis();
ptRightOnLeftBm.vis();	
ptLeftOnRightBm.vis();
ptRightOnRightBm.vis();



//READY TO START SCENARIOS
int bReadyToLadder, bCreateLeft, bCreateRight, bSpecialComponent, bBeamForSpecialComponent;
//New scenarios
int bCreateDoubleLeft, bCreateDoubleRight, bCreateTripleLeft, bCreateTripleRight;	
Beam bmComponent0;
//SCENARIO: Ladder already exists
if(bmLeft.module().find(sModuleName,0) > -1 && bmRight.module().find(sModuleName,0) > -1){
	eraseInstance();
	return;
}
//SCENARIO: male wall "contains" a whole beam (LEFT BEAM);
else if(vx.dotProduct(ptLeftOnLeftBm-ptElLeft)>U(3) && vx.dotProduct(ptElRight-ptRightOnLeftBm)>0){//|| abs(vx.dotProduct(ptLeftOnLeftBm-ptElLeft))<U(0.001) && abs(vx.dotProduct(ptElRight-ptRightOnLeftBm))<U(0.001))){
	if(bmLeft.module()==""){//Beam is not part of a module
		if(nScenarioDebug==1)reportWarning("\nScenario 1");
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmLeft;
		//bmLeft=bmNextLeft;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nBEAMCONTAINED");
		}
	}
	else{
		reportMessage("\nCannot insert component: male wall is connected with a beam which is part of a module. Element: "+el.number());
	}
}

//SCENARIO: male wall "contains" a whole beam (RIGHT BEAM);
else if(vx.dotProduct(ptElRight-ptRightOnRightBm)>U(3) && vx.dotProduct(ptElRight-ptRightOnRightBm)>0 || abs(vx.dotProduct(ptLeftOnRightBm-ptElLeft))<U(0.001) && abs(vx.dotProduct(ptElRight-ptRightOnRightBm))<U(0.001)){
	if(bmRight.module()==""){//Beam is not part of a module
		if(nScenarioDebug==1)reportWarning("\nScenario 2");
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmRight;
		//bmRight=bmNextRight;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nBEAM CONTAINED");
		}
	}
	else{
		reportMessage("\nCannot insert component: male wall is connected with a beam which is part of a module. Element: "+el.number());
	}
}
//SCENARIO: left beam belong a module, right beam doesn't belong to a module. No Studs contained
else if(bmLeft.module() != "" && bmRight.module() == ""
&& vx.dotProduct(ptElLeft-ptRightOnLeftBm)>=U(-0.5) && vx.dotProduct(ptLeftOnRightBm-ptElRight)>=U(0.5)){
	double dMinimalDist=U(17.5);
	if(abs(vx.dotProduct((bmLeft.ptCen()+vx*bmLeft.dD(vx)*.5)-(bmNextRight.ptCen()-vx*bmNextRight.dD(vx)*.5)))>=dMinimalDist){// There is room for ladder
		if(nScenarioDebug==1)reportWarning("\nScenario 3");
		//Create new Beam
		Beam bmNew;
		bmNew=bmRight.dbCopy();
		//Relocate this new beam
		Point3d ptNew=bmLeft.ptCen()+vx*(bmLeft.dD(vx)*.5+el.dBeamHeight()*.5);
		bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
		bmLeft=bmNew;
		
		//Relocate right beam
		Point3d ptMove=bmLeft.ptCen()+vx*U(16);
		bmRight.transformBy(vx*vx.dotProduct(ptMove-bmRight.ptCen()));
		bReadyToLadder=true;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nleft beam belong a module, right beam doesn't belong to a module and there is room for ladder");
		}
	}
	else{// There is not room for ladder
		if(nScenarioDebug==1)reportWarning("\nScenario 3.1");
		//Check space availale
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmRight;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nleft beam belong a module, right beam doesn't belong to a module and there is NOT room for ladder");
		}
	}
}
//SCENARIO: left beam belong a module, right beam doesn't belong to a module.  Right Studs contained
else if(bmLeft.module() != "" && bmRight.module() == ""
&& vx.dotProduct(ptElLeft-bmRight.ptCen())*vx.dotProduct(ptElRight-bmRight.ptCen())<0){
	double dMinimalDist=U(17.5);
	if(abs(vx.dotProduct((bmLeft.ptCen()+vx*bmLeft.dD(vx)*.5)-(bmNextRight.ptCen()-vx*bmNextRight.dD(vx)*.5)))>=dMinimalDist){// There is room for ladder
		//Create new Beam
		if(nScenarioDebug==1)reportWarning("\nScenario 4");
		Beam bmNew;
		bmNew=bmRight.dbCopy();
		//Relocate this new beam
		Point3d ptNew=bmLeft.ptCen()+vx*(bmLeft.dD(vx)*.5+el.dBeamHeight()*.5);
		bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
		bmLeft=bmNew;
		
		//Relocate right beam
		Point3d ptMove=bmLeft.ptCen()+vx*U(16);
		double dMoveRight=vx.dotProduct(ptMove-bmRight.ptCen());
		bmRight.transformBy(vx*dMoveRight);
		bReadyToLadder=true;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nleft beam belong a module, right beam doesn't belong to a module and there is room for ladder");
		}
		double dAddStud=vx.dotProduct(ptElRight-ptLeftOnRightBm)-dMoveRight;
		//reportWarning("\n"+dAddStud);
		if(dAddStud<=U(2)+dTolerance && dAddStud>0){
			bCreateRight=true;
		}
		else if(dAddStud<=U(3.5)+dTolerance && dAddStud>0){
			bCreateRight=true;
			bCreateDoubleRight=true;
		}
		else if(dAddStud<=U(5.5)+dTolerance && dAddStud>0){
			bCreateRight=true;
			bCreateDoubleRight=true;
			bCreateTripleRight=true;
		}
	}
	else{// There is not room for ladder
		if(nScenarioDebug==1)reportWarning("\nScenario 4.1");
		//Check space availale
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmRight;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nleft beam belong a module, right beam doesn't belong to a module and there is NOT room for ladder");
		}
	}
}
//SCENARIO: Right beam belong a module, left beam doesn't belong to a module.  left Studs contained
else if(bmLeft.module() == "" && bmRight.module() != ""
&& vx.dotProduct(ptElLeft-bmLeft.ptCen())*vx.dotProduct(ptElRight-bmLeft.ptCen())<0){
	double dMinimalDist=17.5;
	if(abs(vx.dotProduct((bmNextLeft.ptCen()+vx*bmNextLeft.dD(vx)*.5)-(bmRight.ptCen()-vx*bmRight.dD(vx)*.5)))>=dMinimalDist){// There is room for ladder
		//Create new Beam
		if(nScenarioDebug==1)reportWarning("\nScenario 5");
		Beam bmNew;
		bmNew=bmLeft.dbCopy();
		//Relocate this new beam
		Point3d ptNew=bmRight.ptCen()-vx*(bmRight.dD(vx)*.5+el.dBeamHeight()*.5);
		double dMoveLeft=vx.dotProduct(ptNew-bmNew.ptCen());
		bmNew.transformBy(vx*dMoveLeft);
		bmRight=bmNew;
		
		//Relocate left beam
		Point3d ptMove=bmRight.ptCen()-vx*U(16);
		double dMoveLeftBm=vx.dotProduct(ptMove-bmLeft.ptCen());
		bmLeft.transformBy(vx*dMoveLeftBm);
		
		bReadyToLadder=true;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nRight beam belong a module, left beam doesn't belong to a module and There is room for ladder");
		}
		double dAddStud=vx.dotProduct(ptRightOnLeftBm-ptElLeft)-dMoveLeft - dMoveLeftBm;
		//reportWarning("\n"+dAddStud);
		if(dAddStud<=U(2)+dTolerance && dAddStud>0){
			bCreateLeft=true;
		}
		else if(dAddStud<=U(3.5)+dTolerance && dAddStud>0){
			bCreateLeft=true;
			bCreateDoubleLeft=true;
		}
		else if(dAddStud<=U(5.5)+dTolerance && dAddStud>0){
			bCreateLeft=true;
			bCreateDoubleLeft=true;
			bCreateTripleLeft=true;
		}
	}
	else{// There is not room for ladder
		if(nScenarioDebug==1)reportWarning("\nScenario 5.1");
		//Check space availale
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmRight;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nleft beam belong a module, right beam doesn't belong to a module and there is NOT room for ladder");
		}
	}
}
//SCENARIO: Right beam belong a module, left beam doesn't belong to a module
else if(bmLeft.module() == "" && bmRight.module() != ""){
	double dMinimalDist=17.5;
	if(abs(vx.dotProduct((bmNextLeft.ptCen()+vx*bmNextLeft.dD(vx)*.5)-(bmRight.ptCen()-vx*bmRight.dD(vx)*.5)))>=dMinimalDist){// There is room for ladder
		//Create new Beam
		if(nScenarioDebug==1)reportWarning("\nScenario 6");
		Beam bmNew;
		bmNew=bmLeft.dbCopy();
		//Relocate this new beam
		Point3d ptNew=bmRight.ptCen()-vx*(bmRight.dD(vx)*.5+el.dBeamHeight()*.5);
		bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
		bmRight=bmNew;
		
		//Relocate left beam
		Point3d ptMove=bmRight.ptCen()-vx*U(16);
		bmLeft.transformBy(vx*vx.dotProduct(ptMove-bmLeft.ptCen()));
		
		bReadyToLadder=true;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nRight beam belong a module, left beam doesn't belong to a module and There is room for ladder");
		}
	}
	else{// There is not room for ladder
		if(nScenarioDebug==1)reportWarning("\nScenario 6.1");
		bSpecialComponent=true;
		bBeamForSpecialComponent=true;
		bmComponent0=bmLeft;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nRight beam belong a module, left beam doesn't belong to a module and there is NOT room for ladder");
		}
	}
}
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptRightOnLeftBm-ptElLeft)>0 && vx.dotProduct(ptRightOnLeftBm-ptElLeft)<=U(0.5)+dTolerance){

	if(nScenarioDebug==1)reportWarning("\nScenario 6.9" + "\n" + vx.dotProduct(ptRightOnLeftBm-ptElLeft));
	bReadyToLadder=true;
	//bCreateLeft=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with left beam");
	}
}
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptRightOnLeftBm-ptElLeft)>0 && vx.dotProduct(ptRightOnLeftBm-ptElLeft)<=U(2)+dTolerance){

	if(nScenarioDebug==1)reportWarning("\nScenario 7" + "\n" + vx.dotProduct(ptRightOnLeftBm-ptElLeft));
	bReadyToLadder=true;
	bCreateLeft=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with left beam");
	}
}
//New Scenario to create a double left
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptRightOnLeftBm-ptElLeft)>0 && vx.dotProduct(ptRightOnLeftBm-ptElLeft)<=U(3.5)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 8");
	bReadyToLadder=true;
	bCreateLeft=true;
	bCreateDoubleLeft=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with left beam");
	}
}
//New Scenario to create a triple left
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptRightOnLeftBm-ptElLeft)>0 && vx.dotProduct(ptRightOnLeftBm-ptElLeft)<=U(5.5)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 9");
	bReadyToLadder=true;
	bCreateLeft=true;
	bCreateDoubleLeft=true;
	bCreateTripleLeft=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with left beam");
	}
}
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with right beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptElRight-ptLeftOnRightBm)>0 && vx.dotProduct(ptElRight-ptLeftOnRightBm)<=U(0.5)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 9.9");
	bReadyToLadder=true;
	//bCreateRight=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with right beam");
	}
}
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with right beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptElRight-ptLeftOnRightBm)>0 && vx.dotProduct(ptElRight-ptLeftOnRightBm)<=U(2)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 10");
	bReadyToLadder=true;
	bCreateRight=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with right beam");
	}
}
//New Scenario to create a double Right
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptElRight-ptLeftOnRightBm)>0 && vx.dotProduct(ptElRight-ptLeftOnRightBm)<=U(3.5)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 11");
	bReadyToLadder=true;
	bCreateRight=true;
	bCreateDoubleRight=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with right beam");
	}
}
//New Scenario to create a Triple Right
//SCENARIO: left and right beams don't belong to any T connection component , and male wall overlapped with left beam 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptElRight-ptLeftOnRightBm)>0 && vx.dotProduct(ptElRight-ptLeftOnRightBm)<=U(5.5)+dTolerance){
	if(nScenarioDebug==1)reportWarning("\nScenario 12");
	bReadyToLadder=true;
	bCreateRight=true;
	bCreateDoubleRight=true;
	bCreateTripleRight=true;
	if(_bOnDebug || bSeeAllMessages){
		reportMessage("\nleft and right beams don't belong to any T connection component , and male wall overlapped with right beam");
	}
}
//SCENARIO: left and right beams don't belong to any T connection component , and male wall is completely between left and right beams 
else if(bmLeft.module().find(sModuleName,0) == -1 && bmRight.module().find(sModuleName,0) == -1
&& vx.dotProduct(ptElLeft-ptRightOnLeftBm)>=0 && vx.dotProduct(ptLeftOnRightBm-ptElRight)>=0){
	double dMinDist=vx.dotProduct(bmRight.ptCen()-bmLeft.ptCen())-bmLeft.dD(vx)*.5-bmRight.dD(vx)*.5;
	if(bmLeft.module() != "" && bmRight.module() != ""){ // male elemt is between 2 beams that belong to any other module
		if(dMinDist >U(17.5)){ // There is room for ladder
			if(nScenarioDebug==1)reportWarning("\nScenario 13");
			if(_bOnDebug || bSeeAllMessages){
				reportMessage("\nMale wall is between 2 beams that DON'T belong to a T Connection but both belong to any other module, male wall is completely between left and right beams and There is room for ladder");
			}
			//Create new beams
			Beam bmNewLeft, bmNewRight;
			bmNewLeft.dbCreate(bmLeft.ptCen()+vx*(bmLeft.dD(vx)*.5+U(1.5)*.5), vy, vx, -vz, w.baseHeight(), U(1.5), el.dBeamWidth(), 1, 0, 0);
			bmNewLeft.envelopeBody().vis(3);
			bmNewRight.dbCreate(bmRight.ptCen()-vx*(bmRight.dD(vx)*.5+U(1.5)*.5), vy, vx, -vz, w.baseHeight(), U(1.5), el.dBeamWidth(), 1, 0, 0);
			bmNewRight.envelopeBody().vis(3);
			bmNextLeft=bmLeft;
			bmNextRight=bmRight;
			bmLeft=bmNewLeft;
			bmRight=bmNewRight;
			bReadyToLadder=true;
			lstBeams.append(bmNewLeft);
			lstBeams.append(bmNewRight);
		}
		else{// There is not room for ladder, special component needed
			if(nScenarioDebug==1)reportWarning("\nScenario 13.1");
				
			if(_bOnDebug || bSeeAllMessages){
				reportMessage("\nMale wall is  between 2 beams that DON'T belong to a T Connection but both belong to any other module, male wall is completely between left and right beams and There is NOT room for ladder");
			}
			bSpecialComponent=true;
		}
	}
	else if(bmLeft.module() == "" && bmRight.module() == ""){ // // male elemt is between 2 beams that DON'T belong to any other module
		double dMinDist=abs(vx.dotProduct(bmRight.ptCen()-bmLeft.ptCen()));
		if(dMinDist != U(16)){//Need to move a stud
			double dMove=U(16)-dMinDist;
			if(abs(dDistR)>dMove){
				if(nScenarioDebug==1)reportWarning("\nScenario 14");
				bmRight.transformBy(dMove*el.vecX());
				bReadyToLadder=true;	
			}
			else if(abs(dDistL)>dMove){
				if(nScenarioDebug==1)reportWarning("\nScenario 14.1");
				bmLeft.transformBy(dMove*-el.vecX());
				bReadyToLadder=true;
			}
			else{
				if(nScenarioDebug==1)reportWarning("\nScenario 14.2");
				bSpecialComponent=true;
			}
		}
		else bReadyToLadder=true;
		if(_bOnDebug || bSeeAllMessages){
			reportMessage("\nBetween 2 beams that DON'T belong to ANY module, male wall is completely between left and right beams");
		}	
	}
}


//New scenario
//SCENARIO: left and right belong to modules. No studs contained.
else if(bmLeft.module().length() >1  && bmRight.module().length() > 1 
&& vx.dotProduct(ptElLeft-ptRightOnLeftBm)>=0 && vx.dotProduct(ptLeftOnRightBm-ptElRight)>=0){
	double dMinDist=vx.dotProduct(bmRight.ptCen()-bmLeft.ptCen())-bmLeft.dD(vx)*.5-bmRight.dD(vx)*.5;
	if(bmLeft.module() != "" && bmRight.module() != ""){ // male elemt is between 2 beams that belong to any other module
		if(dMinDist >U(17.5)){ // There is room for ladder
			if(_bOnDebug || bSeeAllMessages){
				reportMessage("\nMale wall is between 2 beams that DON'T belong to a T Connection but both belong to any other module, male wall is completely between left and right beams and There is room for ladder");
			}
			if(nScenarioDebug==1)reportWarning("\nScenario 15");
			//Create new beams
			Beam bmNewLeft, bmNewRight;
			bmNewLeft.dbCreate(bmLeft.ptCen()+vx*(bmLeft.dD(vx)*.5+U(1.5)*.5), vy, vx, -vz, w.baseHeight(), U(1.5), el.dBeamWidth(), 1, 0, 0);
			bmNewLeft.envelopeBody().vis(3);
			bmNewRight.dbCreate(bmRight.ptCen()-vx*(bmRight.dD(vx)*.5+U(1.5)*.5), vy, vx, -vz, w.baseHeight(), U(1.5), el.dBeamWidth(), 1, 0, 0);
			bmNewRight.envelopeBody().vis(3);
			bmNextLeft=bmLeft;
			bmNextRight=bmRight;
			bmLeft=bmNewLeft;
			bmRight=bmNewRight;
			bReadyToLadder=true;
			lstBeams.append(bmNewLeft);
			lstBeams.append(bmNewRight);
		}
		else{// There is not room for ladder, special component needed
			if(_bOnDebug || bSeeAllMessages){
				reportMessage("\nMale wall is  between 2 beams that belong to existing modules, male wall is completely between left and right beams and There is NO room for the ladder\n");
			}
			if(nScenarioDebug==1)reportWarning("\nScenario 15.1");
			bSpecialComponent=true;
		}
	}
	else if(bmLeft.module() == "" && bmRight.module() == ""){ // // male elemt is between 2 beams that DON'T belong to any other module
			if(_bOnDebug || bSeeAllMessages){
				reportMessage("\nBetween 2 beams that DON'T belong to ANY module, male wall is completely between left and right beams");
			}
			if(nScenarioDebug==1)reportWarning("\nScenario 15.3");
			bReadyToLadder=true;		
	}
}
//bReadyToLadder=0;
if(bReadyToLadder){
	//Check distance between studs
	Beam bmClLeft=bmLeft; 
	Beam bmClRight=bmRight;

	double dd=abs(el.vecX().dotProduct(bmClLeft.ptCen()-bmClRight.ptCen()));
	double ddR;
	if(bmNextRight.bIsValid())ddR=abs(el.vecX().dotProduct(bmClRight.ptCen()-bmNextRight.ptCen()));
	else ddR=0;
	double ddL;
	if(bmNextLeft.bIsValid()) ddL=abs(el.vecX().dotProduct(bmClLeft.ptCen()-bmNextLeft.ptCen()));
	else ddL=0;

	if(dd !=U(16)){
		double dMove=abs(U(16)-dd);
		if(ddR>ddL && ddR>=dMove){//Move right
			bmRight.transformBy(dMove*-el.vecX());
			bmClRight=bmRight;
		}
		else if(ddR<ddL && ddL>=dMove){//Move Left
			bmLeft.transformBy(dMove*el.vecX());
			bmClLeft=bmLeft;
		}
		else{	
			bmClLeft.setColor(nErrorColor);
			bmClRight.setColor(nErrorColor);
			reportMessage("\nCheck Panel " + el.number() + "\nCould not place a ladder between the blue studs. \nThe Stud cavity is too small.");
		
	
			eraseInstance();
			return;
		}
	}

	int nLadderColor=3;
	
	//Create extra beams when male wall overlaps with beams
	Beam bmExtraLeft, bmExtraLeft2, bmExtraLeft3, bmExtraRight, bmExtraRight2, bmExtraRight3;
	if(bCreateLeft){
		int bCreate=true;
		int bCreate2, bCreate3;
		if(bCreateDoubleLeft==TRUE)bCreate2=TRUE;
		if(bCreateTripleLeft==TRUE)bCreate3=TRUE;
		for(int i=0;i<arBmVertical.length();i++){
			Beam bm=arBmVertical[i];
			double dMinDist=bmLeft.dD(vx)*.5+bm.dD(vx)*.5+U(1.5);
			double dMinDist2=bmLeft.dD(vx)*.5+bm.dD(vx)*.5+U(3);
			double dMinDist3=bmLeft.dD(vx)*.5+bm.dD(vx)*.5+U(4.5);
			if(abs(vx.dotProduct(bmLeft.ptCen()-bm.ptCen()))<dMinDist && bm!=bmLeft){
				bCreate=false;
			}
		if(abs(vx.dotProduct(bmLeft.ptCen()-bm.ptCen()))<dMinDist2 && bm!=bmLeft){
				bCreate2=false;
			}	
			if(abs(vx.dotProduct(bmLeft.ptCen()-bm.ptCen()))<dMinDist3 && bm!=bmLeft){
				bCreate3=false;
			}		
		}
		if(bCreate){
			Beam bmNew;
			bmNew=bmLeft.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmLeft.ptCen()-vx*(bmLeft.dD(vx));
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraLeft=bmNew;
		}
		if(bCreate2){
			Beam bmNew;
			bmNew=bmLeft.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmLeft.ptCen()-vx*(bmLeft.dD(vx)*2);
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraLeft2=bmNew;
		}
		if(bCreate3){
			Beam bmNew;
			bmNew=bmLeft.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmLeft.ptCen()-vx*(bmLeft.dD(vx)*3);
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraLeft3=bmNew;
		}
	}
	if(bCreateRight){
		int bCreate=true;
		int bCreate2, bCreate3;
		if(bCreateDoubleRight==TRUE)bCreate2=TRUE;
		if(bCreateTripleRight==TRUE)bCreate3=TRUE;
		for(int i=0;i<arBmVertical.length();i++){
			Beam bm=arBmVertical[i];
			double dMinDist=bmRight.dD(vx)*.5+bm.dD(vx)*.5+U(1.5);
			double dMinDist2=bmRight.dD(vx)*.5+bm.dD(vx)*.5+U(3);
			double dMinDist3=bmRight.dD(vx)*.5+bm.dD(vx)*.5+U(4.5);
			if(abs(vx.dotProduct(bmRight.ptCen()-bm.ptCen()))<dMinDist && bm!=bmRight){
				bCreate=false;
			}	
			if(abs(vx.dotProduct(bmRight.ptCen()-bm.ptCen()))<dMinDist2 && bm!=bmRight){
				bCreate2=false;
			}	
			if(abs(vx.dotProduct(bmRight.ptCen()-bm.ptCen()))<dMinDist3 && bm!=bmRight){
				bCreate3=false;
			}	
		}
		if(bCreate){
			Beam bmNew;
			bmNew=bmRight.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmRight.ptCen()+vx*(bmRight.dD(vx));
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraRight=bmNew;
		}
		if(bCreate2){
			Beam bmNew;
			bmNew=bmRight.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmRight.ptCen()+vx*(bmRight.dD(vx)*2);
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraRight2=bmNew;
		}
		if(bCreate3){
			Beam bmNew;
			bmNew=bmRight.dbCopy();
			//Relocate this new beam
			Point3d ptNew=bmRight.ptCen()+vx*(bmRight.dD(vx)*3);
			bmNew.transformBy(vx*vx.dotProduct(ptNew-bmNew.ptCen()));
			bmExtraRight3=bmNew;
		}
	}
	
	bmLeft.setColor(nLadderColor);
	bmRight.setColor(nLadderColor);
	bmExtraLeft.setColor(nLadderColor);
	bmExtraRight.setColor(nLadderColor);
	bmExtraLeft2.setColor(nLadderColor);
	bmExtraRight2.setColor(nLadderColor);
	bmExtraLeft3.setColor(nLadderColor);
	bmExtraRight3.setColor(nLadderColor);
	lstBeams.append(bmLeft);
	lstBeams.append(bmRight);
	lstBeams.append(bmExtraLeft);
	lstBeams.append(bmExtraRight);
	lstBeams.append(bmExtraLeft2);
	lstBeams.append(bmExtraRight2);
	lstBeams.append(bmExtraLeft3);
	lstBeams.append(bmExtraRight3);
	
	// Stretching bmLeft, bmRight, bmExtraLeft and bmExtraRight to the top and bottom plates of the frame
 	Beam myVerticalBeams[0];
	myVerticalBeams.append(bmLeft);
	myVerticalBeams.append(bmRight);
	if(bmExtraLeft.bIsValid()){
		myVerticalBeams.append(bmExtraLeft);
	}
	if(bmExtraRight.bIsValid()){
		myVerticalBeams.append(bmExtraRight);
	}
 	if(bmExtraLeft2.bIsValid()){
		myVerticalBeams.append(bmExtraLeft2);
	}
	if(bmExtraRight2.bIsValid()){
		myVerticalBeams.append(bmExtraRight2);
	}
	if(bmExtraLeft3.bIsValid()){
		myVerticalBeams.append(bmExtraLeft3);
	}
	if(bmExtraRight3.bIsValid()){
		myVerticalBeams.append(bmExtraRight3);
	}
 	Beam arOtherElementBeams[0]; 
	arOtherElementBeams = arBmAll;
 
 	// from the list of beam, remove my own beams vertical beams
 	for (int b=0; b<myVerticalBeams.length(); b++) {
  		arOtherElementBeams= myVerticalBeams[b].filterGenBeamsNotThis(arOtherElementBeams);
 	}

	// for the remaining beams, find the beam to strech to
	for (int b=0; b<myVerticalBeams.length(); b++) {
		for (int nSide=0; nSide<2; nSide++) { // loop for positive and negative side
			Beam bm = myVerticalBeams[b];
			Point3d ptBm = bm.ptCen();
			Vector3d vecBm = bm.vecX();
			if (nSide==1) vecBm = -vecBm;
			Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arOtherElementBeams, ptBm ,vecBm );
			// loop over the hit beams, and find the first top or bottom plate
			for (int i=0; i<arBeamHit.length(); i++) {
				Beam bmHit = arBeamHit[i]; // take first beam from filtered list because it is closest.
				int nBeamType = bmHit.type();
				if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
					bm.stretchDynamicTo(bmHit);
					break; // out of inner for loop, only stretch to one    					
				}
			}
		}
	}

	// Here we mix this tsl with another for blocking
	Plane pln(el.ptOrg(),el.vecY());
	PLine elPl = el.plEnvelope();
	double dElHgt = abs(el.vecY().dotProduct(elPl.ptStart()-elPl.ptMid()));
	Point3d pt = _Pt0.projectPoint(pln,0);
	//Display dp(1);
	_Pt0=_Pt0.projectPoint(pln,0);

	//Check side of wall
	Plane pn(el.ptOrg(),el.vecZ());
	int nSide = 1;
	double dSideCheck = vz.dotProduct(el.ptOrg()-pt);
	if (dSideCheck>U(2)){
		pn=Plane(el.ptOrg()-vz*el.dBeamWidth(),vz);
		nSide = -1;
	}
	_Pt0=_Pt0.projectPoint(pn,0);
	pt=_Pt0;

	

	int nColor=nComponentColor;
	//Used for Module Name
	//double dModule = abs(vx.dotProduct(_Pt0-el.ptOrg()));
	String strMod;
	strMod=sModuleName  +"_" +"EL_"+el.number()+ "_" + _ThisInst.handle() ;
	bmClLeft.setModule(strMod);
	bmClLeft.setBeamCode("MOD");
	bmClLeft.setColor(nColor);
	bmClRight.setModule(strMod);
	bmClRight.setBeamCode("MOD");
	bmClRight.setColor(nColor);
	if(bmExtraLeft.bIsValid() && bmExtraLeft2.bIsValid() && bmExtraLeft3.bIsValid()){
		bmExtraLeft.setModule(sModuleName2 + "S3_"  + _ThisInst.handle());
		bmExtraLeft2.setModule(sModuleName2 + "S3_" + _ThisInst.handle());
		bmExtraLeft3.setModule(sModuleName2 + "S3_"  + _ThisInst.handle());
		bmExtraLeft.setColor(nColor);
		bmExtraLeft2.setColor(nColor);
		bmExtraLeft3.setColor(nColor);
		bmExtraLeft.setBeamCode("MOD");
		bmExtraLeft2.setBeamCode("MOD");
		bmExtraLeft3.setBeamCode("MOD");
	}
	else if(bmExtraLeft.bIsValid() && bmExtraLeft2.bIsValid()){
		bmExtraLeft.setModule(sModuleName2 + "S2_" + _ThisInst.handle());
		bmExtraLeft2.setModule(sModuleName2 + "S2_" + _ThisInst.handle());
		bmExtraLeft.setColor(nColor);
		bmExtraLeft2.setColor(nColor);
		bmExtraLeft.setBeamCode("MOD");
		bmExtraLeft2.setBeamCode("MOD");
	}
	else if(bmExtraLeft.bIsValid()){
		bmExtraLeft.setModule(sModuleName2 + "S1_" + "El_" + el.number() + "_" + _ThisInst.handle());
		bmExtraLeft.setColor(nColor);
		bmExtraLeft.setBeamCode("MOD");
	}
	if(bmExtraRight.bIsValid() && bmExtraRight2.bIsValid() && bmExtraRight3.bIsValid()){
		bmExtraRight.setModule(sModuleName2 + "S3_" +  _ThisInst.handle());
		bmExtraRight2.setModule(sModuleName2 + "S3_" + _ThisInst.handle());
		bmExtraRight3.setModule(sModuleName2 + "S3_" + _ThisInst.handle());
		bmExtraRight.setColor(nColor);
		bmExtraRight2.setColor(nColor);
		bmExtraRight3.setColor(nColor);
		bmExtraRight.setBeamCode("MOD");
		bmExtraRight2.setBeamCode("MOD");
		bmExtraRight3.setBeamCode("MOD");
	}
	else if(bmExtraRight.bIsValid() && bmExtraRight2.bIsValid()){
		bmExtraRight.setModule(sModuleName2 + "S2_" + _ThisInst.handle());
		bmExtraRight2.setModule(sModuleName2 + "S2_"  + _ThisInst.handle());
		bmExtraRight.setColor(nColor);
		bmExtraRight2.setColor(nColor);
		bmExtraRight.setBeamCode("MOD");
		bmExtraRight2.setBeamCode("MOD");
	}
	else if(bmExtraRight.bIsValid()){
		bmExtraRight.setModule(sModuleName2 + "S1_" + _ThisInst.handle());
		bmExtraRight.setColor(nColor);
		bmExtraRight.setBeamCode("MOD");
	}
	//Creating Beams
	Beam bmToSplit[0];
	Point3d ptStartBlocks=_Pt0.projectPoint(Plane(LineSeg(bmClLeft.ptCen(),bmClRight.ptCen()).ptMid(),vx),0);
	double dw=el.dBeamWidth();
	String strMatRung = "SPF";
	String strGradeRung = "2";
	if(U(5.5)-dw < U(0.25)) strMatRung = "HF";
	
	if(abs(dWH-U(95.625)) < U(0.75)){//Special Framing 8'-1 1/8

		Point3d ptBlock[]={ptStartBlocks+U(24)*vy,ptStartBlocks+U(48.313)*vy,ptStartBlocks+U(72.626)*vy};
		for (int i=0;i<ptBlock.length();i++) {
			Beam bm1,bm2;
			
			bm1.dbCreate(ptBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, -1, -nSide);
			bm1.setType(_kBlocking);
			bm1.setColor(nColor);
			bm1.stretchDynamicTo(bmClLeft);
			bm1.stretchDynamicTo(bmClRight);
			bm1.setModule(strMod);
			bm1.setBeamCode("MOD");
			bm1.setHsbId("12");
			bm1.setMaterial(strMatRung);
			bm1.setGrade(strGradeRung);
			bm1.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm1);
			_Beam.append(bm1);
			lstBeams.append(bm1);
		
			bm2.dbCreate(ptBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, 1, -nSide);
			bm2.setType(_kBlocking);
			bm2.setColor(nColor);
			bm2.stretchDynamicTo(bmClLeft);
			bm2.stretchDynamicTo(bmClRight);
			bm2.setBeamCode("MOD");
			bm2.setModule(strMod);
			bm2.setHsbId("12");
			bm2.setMaterial(strMatRung);
			bm2.setGrade(strGradeRung);
			bm2.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm2);
			_Beam.append(bm2);
			lstBeams.append(bm2);
		}
	}
	else if(abs(dWH-U(107.625)) < U(0.75)){//Special Framing 9'-1 1/8

		Point3d ptBlock[]={ptStartBlocks+U(24)*vy,ptStartBlocks+U(48)*vy,ptStartBlocks+U(54.313)*vy,ptStartBlocks+U(60.616)*vy,ptStartBlocks+U(84.616)*vy};
		for (int i=0;i<ptBlock.length();i++) {
			Beam bm1,bm2;
			
			bm1.dbCreate(ptBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, -1, -nSide);
			bm1.setType(_kBlocking);
			bm1.setColor(nColor);
			bm1.stretchDynamicTo(bmClLeft);
			bm1.stretchDynamicTo(bmClRight);
			bm1.setModule(strMod);
			bm1.setBeamCode("MOD");
			bm1.setHsbId("12");
			bm1.setMaterial(strMatRung);
			bm1.setGrade(strGradeRung);
			bm1.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm1);
			_Beam.append(bm1);
			lstBeams.append(bm1);
		
			bm2.dbCreate(ptBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, 1, -nSide);
			bm2.setType(_kBlocking);
			bm2.setColor(nColor);
			bm2.stretchDynamicTo(bmClLeft);
			bm2.stretchDynamicTo(bmClRight);
			bm2.setModule(strMod);
			bm2.setBeamCode("MOD");
			bm2.setHsbId("12");
			bm2.setMaterial(strMatRung);
			bm2.setGrade(strGradeRung);
			bm2.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm2);
			_Beam.append(bm2);
			lstBeams.append(bm2);
		}
	}

	else{
		//define some points for blocks
		Point3d arPtBlock[0];
		if(abs(bmClLeft.dL()-bmClRight.dL())>U(0.01)){//not even. Start from Bottom
			double dSmallest=bmClLeft.dL();
			if(bmClRight.dL()<dSmallest){
				dSmallest=bmClRight.dL();
			}
	
			double dGrow=U(24);
	
			while(dGrow < (dSmallest-U(1.5))){//get all points possible
				Point3d ptBlock=ptStartBlocks+dGrow*vy;
				
				arPtBlock.append(ptBlock);
				
				dGrow+=U(24);
			}
		}
		else{//Even studs, Start at top and bottom
			Point3d ptStartBot=_Pt0,ptStartTop=_Pt0+(dWH-U(0.5))*vy;
			double dMax=dWH-U(25.5);//bmClLeft.dL()-U(24);
			double dGrow=U(0),dGrowBot=U(0),dGrowTop=U(24);
			
			while(dGrow<dMax && dMax>U(24)){
				arPtBlock.append(ptStartTop-dGrowTop*vy);
		
				dGrowTop+=U(24);
				dGrow+=U(24);
				
				dGrowBot+=U(24);
				if(dMax-dGrow>U(27)){
					arPtBlock.append(ptStartBot+dGrowBot*vy);
					dGrow+=U(24);
				}
			}
		}
		
		for(int i=0;i<arPtBlock.length();i++){
			
			Beam bm1,bm2;		
		
			bm1.dbCreate(arPtBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, -1, -nSide);
			bm1.setType(_kBlocking);
			bm1.setColor(nColor);
			bm1.stretchDynamicTo(bmClLeft);
			bm1.stretchDynamicTo(bmClRight);
			bm1.setModule(strMod);
			bm1.setBeamCode("MOD");
			bm1.setHsbId("12");
			bm1.setMaterial(strMatRung);
			bm1.setGrade(strGradeRung);
			bm1.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm1);
			_Beam.append(bm1);
			lstBeams.append(bm1);
	
			bm2.dbCreate(arPtBlock[i], vx, vy, vz, U(1), U(1.5), dw, 0, 1, -nSide);
			bm2.setType(_kBlocking);
			bm2.setColor(nColor);
			bm2.stretchDynamicTo(bmClLeft);
			bm2.stretchDynamicTo(bmClRight);
			bm2.setModule(strMod);
			bm2.setBeamCode("MOD");
			bm2.setHsbId("12");
			bm2.setMaterial(strMatRung);
			bm2.setGrade(strGradeRung);
			bm2.assignToElementGroup(el,TRUE,0,'Z');
			bmToSplit.append(bm2);
			_Beam.append(bm2);
			lstBeams.append(bm2);
		}
	}
}

int bError;
Beam bmComponent[0];
if(bSpecialComponent)
{
	int nColor=nComponentColor;
	Beam bmComponent1, bmComponent2, bmComponent3, bmComponent4, bmComponent5;
	double dW=el.dBeamWidth();
	double dDistMin;
	if(bBeamForSpecialComponent)
	{
		if(bmLeft==bmComponent0){
			bmLeft=bmNextLeft;
			bmComponent0.dbErase();
		}
		if(bmRight==bmComponent0){
			bmRight=bmNextRight;
			bmComponent0.dbErase();
		}
	}
	Point3d ptLeft=bmLeft.ptCen()+vx*bmLeft.dD(vx)*.5;
	Point3d ptRight=bmRight.ptCen()-vx*bmRight.dD(vx)*.5;

	double dDistAvailable=abs(vx.dotProduct(ptLeft-ptRight))+dTolerance;
	ptLeft.vis();ptRight.vis();	
	if(bExteriorWall)
	{
		if(abs(dW-U(5.5))<0.01) // female is a 2x6 wall
		{
			if(abs(dMaleElW-U(5.5))<0.01) // male is a 2x6 wall
			{
				dDistMin=U(9);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 1");
					//Relocate middle point of special component if necesary
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}				
					//Create new beams (4)
					bmComponent0.dbCreate(_Pt0, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, 0, 1);

					String strMod = "2x6S5_" + "El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					
					bmComponent1=bmComponent0.dbCopy();
					bmComponent2=bmComponent0.dbCopy();
					bmComponent3=bmComponent0.dbCopy();
					bmComponent4=bmComponent0.dbCopy();
					//bmComponent5=bmComponent0.dbCopy();

					bmComponent1.transformBy(vx*U(1.5));
					bmComponent2.transformBy(vx*U(3));
					bmComponent3.transformBy(vx*U(-1.5));
					bmComponent4.transformBy(vx*U(-3));

					
					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent1);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);
					bmComponent.append(bmComponent4);
					//bmComponent.append(bmComponent5);

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, exterior wall, female is a 2x6 wall, male is a 2x6 wall, NOT existing beam for special component");
					}
				}
			}
			else if(abs(dMaleElW-U(3.5))<0.01) // male is a 2x4 wall
			{
				dDistMin=U(6);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 2");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					bmComponent0.dbCreate(_Pt0 + U(0.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, 0, 1);

					String strMod = "2x6S4_" + "El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					
					bmComponent1=bmComponent0.dbCopy();
					bmComponent2=bmComponent0.dbCopy();
					bmComponent3=bmComponent0.dbCopy();
					//bmComponent4=bmComponent0.dbCopy();

					bmComponent1.transformBy(vx*U(-1.5));
					bmComponent2.transformBy(vx*U(-3));
					bmComponent3.transformBy(vx*U(1.5));
					//bmComponent4.transformBy(vx*U(-3));
					
					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent1);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);
					//bmComponent.append(bmComponent4);

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, exterior wall, female is a 2x6 wall, male is a 2x4 wall, NOT existing beam for special component");
					}
				}			
			}
		}
		else if(abs(dW-U(3.5))<0.01) // female is a 2x4 wall
		{
			if(abs(dMaleElW-U(5.5))<0.01) // male is a 2x6 wall
			{
				dDistMin=U(8.5);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 3");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					bmComponent0.dbCreate(_Pt0 , vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, 0, 1);

					String strMod = "2x4S5_" + "El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					
					bmComponent1=bmComponent0.dbCopy();
					bmComponent2=bmComponent0.dbCopy();
					bmComponent3=bmComponent0.dbCopy();
					bmComponent4=bmComponent0.dbCopy();
					//bmComponent5=bmComponent0.dbCopy();

					bmComponent1.transformBy(vx*U(1.5));
					bmComponent2.transformBy(vx*U(-3));
					bmComponent3.transformBy(vx*U(3));
					bmComponent4.transformBy(vx*U(-1.5));
					//bmComponent5.transformBy(vx*U(-3));
					
					
					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent1);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);
					bmComponent.append(bmComponent4);
					//bmComponent.append(bmComponent5);
					
					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, exterior wall, female is a 2x4 wall, male is a 2x6 wall, NOT existing beam for special component");
					}					
				}			
			}
			else if(abs(dMaleElW-U(3.5))<0.01) // male is a 2x4 wall
			{
				dDistMin=U(6);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 4");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					bmComponent0.dbCreate(_Pt0+U(0.75)*vx , vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, 0, 1);

					String strMod = "2x4S4_" + "El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					
					bmComponent1=bmComponent0.dbCopy();
					bmComponent2=bmComponent0.dbCopy();
					bmComponent3=bmComponent0.dbCopy();
					//bmComponent4=bmComponent0.dbCopy();

					bmComponent1.transformBy(vx*U(-1.5));
					bmComponent2.transformBy(vx*U(1.5));
					bmComponent3.transformBy(vx*U(-3));
					//bmComponent4.transformBy(vx*U(-3));
					
					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent1);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);
					//bmComponent.append(bmComponent4);
	

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, exterior wall, female is a 2x4 wall, male is a 2x4 wall, NOT existing beam for special component");
					}
				}			
			}
		}
	}
	
	else // Interior wall
	{
		if(abs(dW-U(5.5))<0.01) // female is a 2x6 wall
		{
			if(abs(dMaleElW-U(5.5))<0.01) // male is a 2x6 wall
			{
				dDistMin=U(8.5);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 5");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					//Create new beams (3)
					bmComponent0.dbCreate(_Pt0, vy, vx, vzC,w.baseHeight(),U(5.5),  U(1.5), 1, 0, 1);
					bmComponent2.dbCreate(_Pt0 - U(2.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, -1, 1);
					bmComponent3.dbCreate(_Pt0 + U(2.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, 1, 1);
						
					//Used for Module Name
					String strMod = "6U6_El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);

					bmComponent2.setModule(strMod);
					bmComponent2.setBeamCode("MOD");
					bmComponent2.setColor(nColor);
					bmComponent2.setHsbId("114");
					bmComponent2.setType(_kStud);
					bmComponent3.setModule(strMod);
					bmComponent3.setBeamCode("MOD");
					bmComponent3.setColor(nColor);
					bmComponent3.setHsbId("114");
					bmComponent3.setType(_kStud);

					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, interior wall, female is a 2x6 wall, male is a 2x6 wall, NOT existing beam for special component");
					}
				}			
			}
			else if(abs(dMaleElW-U(3.5))<0.01) // male is a 2x4 wall
			{
				dDistMin=U(6.5);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 6");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					//Create new beams (3)
					bmComponent0.dbCreate(_Pt0, vy, vx, vzC,w.baseHeight(),U(3.5),  U(1.5), 1, 0, 1);
					bmComponent2.dbCreate(_Pt0 - U(1.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, -1, 1);
					bmComponent3.dbCreate(_Pt0 + U(1.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(5.5), 1, 1, 1);

					//Used for Module Name
					String strMod = "6U4_El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					bmComponent2.setModule(strMod);
					bmComponent2.setBeamCode("MOD");
					bmComponent2.setColor(nColor);
					bmComponent2.setHsbId("114");
					bmComponent2.setType(_kStud);
					bmComponent3.setModule(strMod);
					bmComponent3.setBeamCode("MOD");
					bmComponent3.setColor(nColor);
					bmComponent3.setHsbId("114");
					bmComponent3.setType(_kStud);

					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, interior wall, female is a 2x6 wall, male is a 2x4 wall, NOT existing beam for special component");
					}
				}			
			}
		}
		else if(abs(dW-U(3.5))<0.01) // female is a 2x4 wall
		{
			if(abs(dMaleElW-U(5.5))<0.01) // male is a 2x6 wall
			{
				dDistMin=U(8.5);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 7");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					//Create new beams (3)
					bmComponent0.dbCreate(_Pt0, vy, vx, vzC,w.baseHeight(),U(5.5),  U(1.5), 1, 0, 1);
					bmComponent2.dbCreate(_Pt0 - U(2.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, -1, 1);
					bmComponent3.dbCreate(_Pt0 + U(2.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, 1, 1);
						
					//Used for Module Name
					String strMod = "4U6_El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);

					bmComponent2.setModule(strMod);
					bmComponent2.setBeamCode("MOD");
					bmComponent2.setColor(nColor);
					bmComponent2.setHsbId("114");
					bmComponent2.setType(_kStud);
					bmComponent3.setModule(strMod);
					bmComponent3.setBeamCode("MOD");
					bmComponent3.setColor(nColor);
					bmComponent3.setHsbId("114");
					bmComponent3.setType(_kStud);

					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);


					if(_bOnDebug || bSeeAllMessages){
							reportMessage("\nSpecial component, interior wall, female is a 2x4 wall, male is a 2x6 wall, NOT existing beam for special component");
					}
				}			
			}
			else if(abs(dMaleElW-U(3.5))<0.01) // male is a 2x4 wall
			{
				dDistMin=U(6.5);
				if(dDistAvailable<dDistMin)
				{
					bError=true;
				}
				else
				{
					if(nScenarioDebug==1)reportWarning("\nComponent 8");
					//Relocate middle point of special component if necesarry
					if(vx.dotProduct(_Pt0-ptLeft)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptLeft+vx*dDistMin*.5)-_Pt0);
					}
					else if(vx.dotProduct(ptRight-_Pt0)<dDistMin*.5)
					{
						_Pt0+=vx*vx.dotProduct((ptRight-vx*dDistMin*.5)-_Pt0);
					}

					//Create new beams (3)
					bmComponent0.dbCreate(_Pt0, vy, vx, vzC,w.baseHeight(),U(3.5),  U(1.5), 1, 0, 1);
					bmComponent2.dbCreate(_Pt0 - U(1.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, -1, 1);
					bmComponent3.dbCreate(_Pt0 + U(1.75)*vx, vy, vx, vzC,w.baseHeight(),U(1.5),  U(3.5), 1, 1, 1);

					//Used for Module Name
					String strMod = "4U4_El_" + el.number() + "_" + _ThisInst.handle();
					bmComponent0.setModule(strMod);
					bmComponent0.setBeamCode("MOD");
					bmComponent0.setColor(nColor);
					bmComponent0.setHsbId("114");
					bmComponent0.setType(_kStud);
					bmComponent2.setModule(strMod);
					bmComponent2.setBeamCode("MOD");
					bmComponent2.setColor(nColor);
					bmComponent2.setHsbId("114");
					bmComponent2.setType(_kStud);
					bmComponent3.setModule(strMod);
					bmComponent3.setBeamCode("MOD");
					bmComponent3.setColor(nColor);
					bmComponent3.setHsbId("114");
					bmComponent3.setType(_kStud);

					bmComponent.append(bmComponent0);
					bmComponent.append(bmComponent2);
					bmComponent.append(bmComponent3);

					if(_bOnDebug || bSeeAllMessages){
						reportMessage("\nSpecial component, interior wall, female is a 2x4 wall, male is a 2x4 wall, NOT existing beam for special component");
					}
				}			
			}
		}
	}
	lstBeams.append(bmComponent);
	//Stretching any vertical beam created to top and bottom plates
	// for the vertical beams of my set, stretch them to the top and bottom of the frame
	Beam myVerticalBeams[0];
	myVerticalBeams=bmComponent;
	Beam arOtherElementBeams[0];
	 arOtherElementBeams = arBmAll;
	 
	 // from the list of beam, remove my own beams vertical beams
	 for (int b=0; b<myVerticalBeams.length(); b++) {
		  arOtherElementBeams= myVerticalBeams[b].filterGenBeamsNotThis(arOtherElementBeams);
	 }
	
	 // for the remaining beams, find the beam to strech to
	 for (int b=0; b<myVerticalBeams.length(); b++) {
		  for (int nSide=0; nSide<2; nSide++) { // loop for positive and negative side
			  
			   Beam bm = myVerticalBeams[b];
			   Point3d ptBm = bm.ptCen();
			   Vector3d vecBm = bm.vecX();
			   if (nSide==1) vecBm = -vecBm;
			   Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arOtherElementBeams, ptBm ,vecBm );
			   // loop over the hit beams, and find the first top or bottom plate
			   for (int i=0; i<arBeamHit.length(); i++) {
			    
				    Beam bmHit = arBeamHit[i]; // take first beam from filtered list because it is closest.
				    int nBeamType = bmHit.type();
				    if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
					     bm.stretchDynamicTo(bmHit);
					     break; // out of inner for loop, only stretch to one
				    }
			   }
			   
		  }
	 }
}

for(int b=0;b<bmComponent.length();b++)
{
	Beam bm=bmComponent[b];
	bm.assignToElementGroup(el, 1, 0, 'Z');
}
if(bError)
{
		bmLeft.setColor(5);
		bmRight.setColor(5);
		reportMessage("\nCheck Panel " + el.number() + "\nCould not place a ladder between the blue studs. \nThe Stud cavity is too small.");
}


//add tool component TSL when inserted Manualy
Map map=_Map;
int nMap=map.hasInt("TOLL_COMPONENT");

if(nMap==0){
	String strScriptName = "TIS_WAF_Component"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);


	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance
}	

eraseInstance();
return;













#End
#BeginThumbnail

















#End
