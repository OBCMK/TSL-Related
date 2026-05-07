#Version 8
#BeginDescription
Veriosn 1.11 Sets BeamCode to "MOD"
Version 1.1 Will insert once and add the toll component TSL


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
Unit (1,"inch");

int nColor=4;//Cyan color for beams

String arType[]={"Pockect","Point Load"};
PropString strType(0,arType,"Subcomponent");

String arInsert[]={"Left","Center","Right"};
PropString InsertLocation(1,arInsert,"Insert from",1);
double dMove=0;
if(InsertLocation==arInsert[0])dMove=0.5;
if(InsertLocation==arInsert[2])dMove=-0.5;

String arYN[]={"Yes","No"};
PropString strTIS_Component(2,arYN,"Insert Component TSL");

PropString strEmpty0(3,"Pocket Properties","---------- Pocket ----------");
strEmpty0.setReadOnly(TRUE);

double arDWidth[]={U(1.5),U(3),U(4.5),U(6),U(7.5),U(9),U(10.5),U(12)};
PropDouble dWidth(0,arDWidth,"Width of Pocket",1);
int arNAmount[]={1,2,3,4,5,6,7,8};
int nAmount = arNAmount[arDWidth.find(dWidth)];

PropDouble dPHeight(1,U(9.25),"Height of Pocket");
PropDouble dHCorrection(2,U(1.5), "Double Top Plate Thickenss(Correciton Factor)");
double dHeight=dPHeight+dHCorrection;

PropInt nQtyKL(1,1,"Qty of Kings Left");
PropInt nQtyKR(2,1,"Qty of Kings Right");

PropString strEmpty1(4,"Point Load Properties","---------- Point Load ----------");
strEmpty1.setReadOnly(TRUE);

PropInt nPLQty(3,2,"Qty of Supporting Members");



//Doubles
//Point Load width
double dWPL=U(1.5)*nPLQty;
//Pocket total width
double dWPK=dWidth+U(1.5)*nQtyKL+U(1.5)*nQtyKR;

double dCmpW,dOff;
if(strType==arType[0]){
	 dCmpW=dWPK;
	dOff=dWidth*dMove;
}
else{
	 dCmpW=dWPL;
	dOff=dWPL*dMove;
}


//	Select Element And A Point
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	showDialog();
	_Element.append(getElement());
	_Pt0 = getPoint("Select Point");
	//return;
}

//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0){
	eraseInstance();return;
}
			
//Set Element And Element Co-Ordinate System
Element el = _Element[0];
Beam arBm[] = el.beam();
Wall w=(Wall)el;
double dWH=w.baseHeight();

///if(arBm.length if no const. warn

assignToElementGroup(el,true,0,'Z');

//Find the sizes of the lumber placed
double dx;
double dy;

dx=U(1.5);
dy=el.dBeamWidth();


//Use these values to set the module name
String strModule = "MS_"+ el.number() + "_" +  _ThisInst.handle();

//	Set Vector Directions Of The Element
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();


_Pt0=_Pt0.projectPoint(Plane(el.ptOrg(),vy),0);

_Pt0=_Pt0.projectPoint(Plane(el.ptOrg(),vz),0);

Point3d ptNew=_Pt0+dOff*vx;


Point3d ptLeft=ptNew-vx*dCmpW/2-vz*dy/2,ptRight=ptNew+vx*dCmpW/2-vz*dy/2;



el.setRangeNoDistributionStud(ptLeft,ptRight);
Body bd(ptNew,vx,vy,vz,dCmpW,U(200),U(12),0,1,-1);

Beam arBmNoPan[0];

if(_bOnInsert){
	for (int b=0; b<arBm.length(); b++) {
		GenBeam gb=(GenBeam)arBm[b];
		String nPH=gb.panhand();nPH.makeUpper();
		if(nPH=="ENTITY(0)")arBmNoPan.append(arBm[b]);
		//if(arBm[b].vecX().isParallelTo(vy) && arBm[b].realBody().hasIntersection(bd))arBm[b].dbErase();
	}

	if(arBmNoPan.length()>0){
		reportWarning("\nPlease insert subcomponents when wall is not constructed");
		eraseInstance();
		return;
	}
}



Beam arSTB[0];
Beam arSTTB[0];

if(_bOnElementConstructed || _bOnInsert && arBmNoPan.length()>0){
	for (int i=0; i<arBm.length(); i++) {
		if(arBm[i].vecX().isParallelTo(vy) && arBm[i].realBody().hasIntersection(bd)){
			String strMod=arBm[i].module();
			if(strMod.length()>1) reportWarning("\nCheck Pocket of wall " + el.number() + ".\nIt is touching an existing modulated stud."); 
			else arBm[i].dbErase();
		}
	}
	if(strType==arType[0]){//Pocket
		Point3d ptSPk=ptNew+vx*dWidth/2+vy*(dWH-dHeight);
		Point3d ptSPkRight=ptNew+vx*dWidth/2+vy*(dWH-dHeight);
		Point3d ptSPkLeft=ptSPk-dWidth*vx;
	
		for(int n=0;n<nAmount;n++){
			Beam bm;			
			bm.dbCreate(ptSPk,vy,vz,vx,U(2),dy,dx,-1,-1,-1);
			bm.setColor(nColor);	bm.setHsbId("130");	bm.setType(_kSFSupportingBeam);  
			bm.assignToElementGroup(el,true,0,'Z');		bm.setModule(strModule);	bm.setBeamCode("MOD");
			arSTB.append(bm);
			
			ptSPk+=U(-1.5)*vx;
		}
		
		//king Right
		for(int n=0;n<nQtyKR;n++){
			Beam bm;			
			bm.dbCreate(ptSPkRight,vy,vz,vx,U(2),dy,dx,-1,-1,1);
			bm.setColor(nColor);	bm.setHsbId("130");	bm.setType(_kKingStud);  
			bm.assignToElementGroup(el,true,0,'Z');		bm.setModule(strModule);	bm.setBeamCode("MOD");
			arSTTB.append(bm);
			
			ptSPkRight+=U(1.5)*vx;
		}
		//king Left
		for(int n=0;n<nQtyKL;n++){
			Beam bm;			
			bm.dbCreate(ptSPkLeft,vy,vz,vx,U(2),dy,dx,-1,-1,-1);
			bm.setColor(nColor);	bm.setHsbId("130");	bm.setType(_kKingStud);  
			bm.assignToElementGroup(el,true,0,'Z');		bm.setModule(strModule);	bm.setBeamCode("MOD");
			arSTTB.append(bm);
			
			ptSPkLeft+=U(-1.5)*vx;
		}
		
	}
	else{
		Point3d ptPL=ptNew+dCmpW/2*vx+U(24)*vy;
		for(int n=0;n< nPLQty;n++){
			Beam bm;
			bm.dbCreate(ptPL,vy,vz,vx,U(2),dy,dx,0,-1,-1);
			bm.setColor(nColor);	bm.setHsbId("133");	bm.setType(_kKingStud);  
			bm.assignToElementGroup(el,true,0,'Z');		bm.setModule(strModule);	bm.setBeamCode("MOD");
			arSTTB.append(bm);
			
			ptPL+=U(-1.5)*vx;
		}
	}
}
		
for (int b=0; b<arSTB.length(); b++) {
	Beam bm = arSTB[b];
	Point3d ptBm = bm.ptCen();
	Vector3d vecBm = -el.vecY();//bm.vecX();
	Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arBm, ptBm ,vecBm );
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

for (int b=0; b<arSTTB.length(); b++) {
	Beam bm = arSTTB[b];
	Point3d ptBm = bm.ptCen();
	Vector3d vecBm = -el.vecY();//bm.vecX();
	Vector3d vecBm2 = el.vecY();
	Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arBm, ptBm ,vecBm );
	Beam arBeamHit2[] = bm.filterBeamsHalfLineIntersectSort(arBm, ptBm ,vecBm2 );
			// loop over the hit beams, and find the first top or bottom plate
	for (int i=0; i<arBeamHit.length(); i++) {
			
		Beam bmHit = arBeamHit[i]; // take first beam from filtered list because it is closest.
		int nBeamType = bmHit.type();
		if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
			bm.stretchDynamicTo(bmHit);
			break; // out of inner for loop, only stretch to one
		}
	}
	for (int i=0; i<arBeamHit2.length(); i++) {
			
		Beam bmHit = arBeamHit2[i]; // take first beam from filtered list because it is closest.
		int nBeamType = bmHit.type();
		if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
			bm.stretchDynamicTo(bmHit);
			break; // out of inner for loop, only stretch to one
		}
	}
}	





//Display
Display dp(7);
dp.textHeight(dy*0.8);

if(strType==arType[0]){//Pocket
	PLine pl1,pl2;
	
	pl1.addVertex(ptNew+vx*dWidth/2);
	pl1.addVertex(ptNew-vx*dWidth/2-vz*dy);
	dp.draw(pl1);
	
	pl2.addVertex(ptNew-vx*dWidth/2);
	pl2.addVertex(ptNew+vx*dWidth/2-vz*dy);
	dp.draw(pl2);
	
}
else{
	PLine pl;
	pl.createCircle(ptNew-vz*dy/2,vy,dy/2);
	dp.draw(pl);
}


if(strTIS_Component==arYN[0] && _bOnElementConstructed ){
	String strScriptName = "TIS_WAF_Component"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);

	Beam lstBeams[0];
	lstBeams.append(arSTTB);
	lstBeams.append(arSTB);
	Element lstElements[0];
	lstElements.append(el);
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance
	
	eraseInstance();
	return;
}	

#End
#BeginThumbnail



#End
