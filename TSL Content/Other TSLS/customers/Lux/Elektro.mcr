#Version 6
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");
PropInt ZoneCount (0,1);
PropInt AnzLU(1,1,"Anzahl Leitungen unten");
PropInt AnzLO(2,1,"Anzahl Leitungen oben");

//height of install
double  arInstH[]={U(450),U(0),U(1250),U(2050),U(2450)};
double InstH;
PropDouble InstSonderH(1,0,"Sonderhöhe");
PropDouble InstStandardH;
if (InstSonderH==0)
InstStandardH=PropDouble (0,arInstH,"Höhe der Installation");
if (InstSonderH==0)InstH=InstStandardH;
else InstH=InstSonderH;

PropDouble InstDM(2,U(68),"Durchmesser Installation");
PropDouble BNoMill (3, U(40),"Breite Ausblattung");
String EType[]={"E1s","E2s","E3s","E4s","E5s","E1w","E2w","E3w","E4w","E5w","E-Ver","E-Ausfr","E-Laus-L","E-Laus-R"};
PropString sType(0,EType,"Art");
String FrontBack[]={"vorne","hinten"};
PropString sFB(1,FrontBack,"Ausrichtung");
String sYN[]={"nein","ja"};
PropString sBelowWindow(2,sYN,"unter Fenster");

Point3d p0,p1,p01,p11,p2;

Vector3d vx,vy,vz;

int PlineColor;
if (sFB=="vorne") PlineColor=1;
else PlineColor=6;

CoordSys csel  = _Element0.coordSys();
csel.ptOrg().vis(2);
if (_bOnInsert){
	_Element.append(getElement());
  	_Pt0 = getPoint ();//Bezugspunkt
	_PtG.append(getPoint ());//Einfügepunkt
	_PtG.append(getPoint ());//Verzugspunkt
	_PtG.append(_Pt0-csel.vecY()*U(100)+csel.vecZ()*U(100));
	return;
}

//keep pt0 relative to org
_Pt0=_Pt0-csel.vecY().dotProduct (_Pt0-csel.ptOrg())*csel.vecY();
// project grips to same xy-plane as pt0
_PtG[0]=_PtG[0]-csel.vecZ().dotProduct (_PtG[0]-_Pt0)*csel.vecZ();
_PtG[0]=_PtG[0]-csel.vecZ().dotProduct (_PtG[0]-csel.ptOrg())*csel.vecZ();

//keep ptg1 on org
_PtG[1]=_PtG[1]-csel.vecZ().dotProduct (_PtG[1]-_Pt0)*csel.vecZ();
_PtG[1]=_PtG[1]-csel.vecZ().dotProduct (_PtG[1]-csel.ptOrg())*csel.vecZ();
double  distX=csel.vecX().dotProduct (_PtG[1]-_PtG[0]);
// keep 2. grip always 45°
//_PtG[1]=_PtG[0]+distX*csel.vecX()+abs(distX)*csel.vecY();
//_PtG[1]=_PtG[1]-csel.vecZ().dotProduct (_PtG[1]-_Pt0)*csel.vecZ();

// determine beams
Beam arBeam[]=_Element0.beam();
Beam vBeams[0];
int iMaxIndex=0;
double dMaxH=0;
for (int i = 0; i<arBeam.length(); i++) {
	if (arBeam[i].vecX().isParallelTo(_ZW))
		vBeams.append(arBeam[i]);
	else {
		if (_ZW.dotProduct(arBeam[i].ptCen()-_Pt0)>dMaxH)
			iMaxIndex=i;
	}
}

//determine direction of toolings
double dZOffset;
Vector3d vZOffset;
if (sFB=="vorne") {
	dZOffset=0;
	vZOffset=csel.vecZ();
}
else {
	dZOffset=arBeam[iMaxIndex].dD(csel.vecZ());
	vZOffset=-csel.vecZ();
}

//find intersection on surface of top beam if below window
double dHMaxBeam=arBeam[iMaxIndex].dD(csel.vecY());
Vector3d vZ=arBeam[iMaxIndex].vecD(csel.vecY());
Plane pnMax(arBeam[iMaxIndex].ptCen(),vZ);
Line lnLot (_PtG[1],csel.vecY());
p11=lnLot.intersect(pnMax,dHMaxBeam/2);
p01=p11-vZ*dHMaxBeam;

//Draw connecting lines
Display dp(PlineColor);
PLine pl1;
double bcLength;
Vector3d vY;
if (sBelowWindow=="ja") {
	p1=p11;
	vx=_PtG[1]-_PtG[0];
	bcLength=double (vx.length());//beamcut for verticals
	vx.normalize();
	// project to inst height
	_PtG[0]=_PtG[0]-csel.vecY().dotProduct (_PtG[0]-_Pt0)*csel.vecY()+InstH*csel.vecY();
	p0=_PtG[0];
	pl1=PLine(p0,_PtG[1],p1);
	// find distance to ptg1
	vY=Vector3d (p1-_PtG[1]);		
}
else{
	p1=p01;
	vx=p01-_PtG[0];
	bcLength=double (vx.length());//beamcut for verticals
	 vx.normalize();
	// project to inst height
	p0=_PtG[0]-csel.vecY().dotProduct (_PtG[0]-csel.ptOrg())*csel.vecY()+InstH*csel.vecY();
	pl1=PLine(p0,_PtG[0],p1);
	// find distance to ptg0
	vY=Vector3d (p1-_PtG[0]);
}
dp.draw(pl1);

vx.normalize();
vy.normalize();
vz=vx.crossProduct(vy);	vz.normalize();

//Draw Circle
PLine pl2(csel.vecZ());
pl2.addVertex(p0+vx*0.5*InstDM,1);
pl2.addVertex(p0-vx*0.5*InstDM,1);
pl2.addVertex(p0+vx*0.5*InstDM,1);
dp.draw(pl2);


//Add Toolings
Drill dr1 (p01+vZOffset*dZOffset,p11+vZOffset*dZOffset,U(30));//drill vertical
Drill dr2 (_PtG[0],_PtG[0]-U(40)*csel.vecZ(),InstDM/2);//drill all
arBeam[iMaxIndex].addTool(dr1);
BeamCut bc1(_PtG[0]+vZOffset*dZOffset,vx,vy,vz,bcLength,BNoMill,U(40),1,0,0);
for (int i = 0 ; i <vBeams.length(); i++) {
	vBeams[i].addTool(bc1);
	vBeams[i].addTool(dr2);
}

//DIMENSIONING
DimLine dl;
Dim dim;
Display dpZ,dpY;
dpZ=Display (2);
dpZ.dimStyle("HSB25");
dpZ.addViewDirection(csel.vecZ());
dpY.addViewDirection(csel.vecY());
dpY=Display (2);
dpY.dimStyle("HSB25");
dpY.addViewDirection(csel.vecY());
//Dimensioning in elementview
dl=DimLine(_PtG[2],csel.vecX(),csel.vecY());
dim=Dim(dl,_Pt0,_PtG[0]);
dpZ.draw(dim);
dl=DimLine(_PtG[2]-csel.vecY()*U(100),csel.vecX(),csel.vecY());
dim= Dim (dl,_Pt0,_PtG[1]);
dpZ.draw(dim);
dl=DimLine(_PtG[2],csel.vecY(),-csel.vecX());
dim=Dim (dl,_Pt0,p0);
dpZ.draw(dim);

//Dimensioning in planview
dl=DimLine(_PtG[2],csel.vecX(),-csel.vecZ());
dim=Dim(dl,_Pt0,_PtG[0]);
dpY.draw(dim);
dl=DimLine(_PtG[2]-csel.vecZ()*U(100),csel.vecX(),-csel.vecZ());
dim= Dim (dl,_Pt0,_PtG[1]);
dpY.draw(dim);
Point3d pDimText=_PtG[0]+csel.vecZ().dotProduct(_PtG[2]-_PtG[0])*csel.vecZ()+csel.vecZ()*U(120);
dpY.draw("H:" + InstH,pDimText,csel.vecX(),-csel.vecZ(),0,1);
pl2=PLine(_PtG[0]+vZOffset*dZOffset,pDimText);
dpY.draw(pl2);


#End
#BeginThumbnail

#End
