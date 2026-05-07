#Version 8
#BeginDescription
Version 1.0 Creates a No Stud Space and defaults the hatch to ANSI31. Will also place a stud left and right of that location.













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"inch");

//Specify heights
PropDouble dVentW(0,U(4), T("No Stud Range Width"));
PropString strHatch(0,_HatchPatterns,T("Hatch pattern"),_HatchPatterns.find("ESCHER"));
PropDouble dHScale(1,U(2),T("Hatch Scale"));
PropInt dHAngle(0,U(0),T("Hatch Angle"));


if(_bOnInsert){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//showDialogOnce();
	//Select an element
	_Element.append(getElement(T("Select a wall to place no framing area")));
	_Pt0 = getPoint(T("Select MidPoint no framing area"));
//Return to drawing. _bOnInsert is set to FALSE
  return;
}

//Check if there are elements selected. If not erase instance and return to drawing.
if(_Element.length()==0){eraseInstance(); return;}
Element el = _Element[0];
ElementWall elW=(ElementWall)el;
if( !elW.bIsValid() )return;

Wall w=(Wall)el;

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
csEl.vis(1);

double dElW=el.dBeamWidth();
double dElH=w.baseHeight();

Plane plEl(el.ptOrg()-dElW/2*vz,vz);

Point3d pt0New=_Pt0.projectPoint(plEl,0);
_Pt0=pt0New.projectPoint(Plane(el.ptOrg(),vy),0);


Point3d ptS1,ptS2,ptE1,ptE2;
ptS1=_Pt0-vx*0.5*(dVentW+U(3));
ptS2=_Pt0-vx*((0.5*dVentW)+U(0.75));
ptE1=_Pt0+vx*0.5*(dVentW+U(3));
ptE2=_Pt0+vx*(0.5*(dVentW)+U(0.75));


if(_bOnDebug){
ptS1.vis(7);
ptS2.vis(2);
ptE1.vis(3);
ptE2.vis(4);
}


el.setRangeNoDistributionStud(ptS1,ptE1);


Display dp(-1);

PLine pl;pl.createRectangle(LineSeg((ptS1-dElW/2*vz+vx*U(1.5)),(ptE1+dElW/2*vz-vx*U(1.5))),vx,vz);
dp.draw(pl);
PlaneProfile ppH(pl);

Hatch h(strHatch,dHScale);
h.setAngle(dHAngle);

dp.draw(ppH,h);

assignToElementGroup(el,TRUE,0,'E');
/*
if(_bOnElementConstructed){

	Body bd1(ptS2,(ptS2+el.vecY()*3*dElH),U(2));
	Body bd2(ptE2,(ptE2+el.vecY()*3*dElH),U(2));
	
	Beam arTP1[0],arTP2[0],arBP1[0],arBP2[0],bmStud;

	Beam arBm[]=el.beam();
	if(arBm.length()==0)return;

	for(int i=0;i<arBm.length();i++){
	int arType[]={_kSFTopPlate,_kSFAngledTPLeft,_kSFAngledTPRight};
		if(arType.find(arBm[i].type())>-1){
			if(arBm[i].realBody().hasIntersection(bd1))arTP1.append(arBm[i]);
			if(arBm[i].realBody().hasIntersection(bd2))arTP2.append(arBm[i]);
		}
		if(arBm[i].type()==_kSFBottomPlate){
			if(arBm[i].realBody().hasIntersection(bd1))arBP1.append(arBm[i]);
			if(arBm[i].realBody().hasIntersection(bd2))arBP2.append(arBm[i]);
		}
		if(arBm[i].type()==_kStud)bmStud=arBm[i];
	}
	double dS=U(2000),dE=U(2000),d2S=0,d2E=0;
	Beam bmT1,bmT2,bmB1,bmB2;
	
	for(int i=0;i<arTP1.length();i++){
		Vector3d vNormal=arTP1[i].vecD(el.vecY());    
		Plane pn(arTP1[i].ptCen(),vNormal);
		Line lnS(ptS2,el.vecY());	
		Point3d pt1=lnS.intersect(pn,0);
		double d1S=el.vecY().dotProduct(pt1-el.ptOrg());
		if(d1S<dS){
			dS=d1S;
			bmT1=arTP1[i];
		}
	}
	for(int i=0;i<arTP2.length();i++){
		Vector3d vNormal=arTP2[i].vecD(el.vecY());    
		Plane pn(arTP1[i].ptCen(),vNormal);
		Line lnE(ptE2,el.vecY());
		Point3d pt2=lnE.intersect(pn,0);
		double d2S=el.vecY().dotProduct(pt2-el.ptOrg());
		if(d2S<dE){
			dE=d2S;
			bmT2=arTP2[i];
		}
	}
	for(int i=0;i<arBP1.length();i++){
		Vector3d vNormal=arBP1[i].vecD(el.vecY());    
		Plane pn(arBP1[i].ptCen(),vNormal);
		Line ln1(ptE2,el.vecY());
		Point3d pt1=ln1.intersect(pn,0);
		double d1S=el.vecY().dotProduct(pt1-el.ptOrg());
		if(d1S>d2S){
			d2S=d1S;
			bmB1=arBP1[i];
		}
	}
	for(int i=0;i<arBP2.length();i++){
		Vector3d vNormal=arBP2[i].vecD(el.vecY());    
		Plane pn(arBP2[i].ptCen(),vNormal);
		Line ln2(ptE2,el.vecY());
		Point3d pt2=ln2.intersect(pn,0);
		double d2S=el.vecY().dotProduct(pt2-el.ptOrg());
		if(d2S>d2E){
			d2E=d2S;
			bmB2=arBP2[i];
		}
	}
	Create new beams
	Beam bm1=bmStud.dbCopy();
	Beam bm2=bmStud.dbCopy();
	double dMove1=el.vecX().dotProduct(ptS2-bm1.ptCen());
	double dMove2=el.vecX().dotProduct(ptE2-bm1.ptCen());
	bm1.transformBy(el.vecX()*dMove1);
	bm2.transformBy(el.vecX()*dMove2);
	
	if(bmB1.bIsValid()){
		bm1.stretchDynamicTo(bmB1);//bmB1.realBody().vis(1);
	}
	if(bmT1.bIsValid()){
		bm1.stretchDynamicTo(bmT1);bmT1.realBody().vis(1);
	}
	if(bmB2.bIsValid()){
		bm2.stretchDynamicTo(bmB2);bmB2.realBody().vis(2);
	}
	if(bmT2.bIsValid()){
		bm2.stretchDynamicTo(bmT2);bmT2.realBody().vis(2);
	}
	
	
}

*/





#End
#BeginThumbnail



#End
