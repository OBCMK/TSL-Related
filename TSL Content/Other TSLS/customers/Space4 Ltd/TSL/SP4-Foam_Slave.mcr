#Version 7
#BeginDescription













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

double Hoogte = 200;
double Dia= 32; 
double MinVolume = 7000000;
double Diepte = 0;
double Delta = 170;

//if (_bOnInsert) {
//  _Element.append(getElement());
//  _Pt0 = getPoint("Positie");
//  return;
//}

//-------------------------------------------
//                     as@hsb-cad.com
//-------------------------------------------
if( _bOnElementDeleted ){
	eraseInstance();
	return;
}
//-------------------------------------------
//                     as@hsb-cad.com
//-------------------------------------------


// check execute conditions
if (_Element.length()==0) return;
Element el = (Element) _Element[0];
if (!el.bIsValid()) return;

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= el.coordSys();


double dx = csEl.vecX().dotProduct( _Pt0 - csEl.ptOrg());
Point3d pta = csEl.ptOrg() + csEl.vecX()*dx - csEl.vecZ()*(el.dBeamWidth()/2+Diepte) ;
Point3d ptb = pta + csEl.vecY()*Hoogte;
_Pt0 = pta;
Line LnTemp(pta,ptb);

csEl.ptOrg().vis(7);
pta.vis(3);ptb.vis(4);

Beam arBm[ ] = el.beam();

Entity entBottom = _Map.getEntity( "BMBOTTOM");
Beam bmBottom = (Beam)entBottom;
//bereken hoogte

double yh=10000;
Plane paTop;
for (int i = 0;i<arBm.length();i= i+1){
	Beam Bm1 = arBm[i];
	Point3d ptl = Bm1.ptCen() - Bm1.vecX()*Bm1.dL()/2;	
	Point3d ptr =  Bm1.ptCen() + Bm1.vecX()*Bm1.dL()/2;	

	double xl = csEl.vecX().dotProduct(ptl - csEl.ptOrg());
	double xr = csEl.vecX().dotProduct(ptr - csEl.ptOrg());

	if(xl>xr){
		double xtemp = xl;
		xl = xr;
		xr = xtemp;	
      }

	if((xl<dx)&&(dx<xr)){
		Plane Plane1(ptl,ptr,ptr+csEl.vecZ()*1000);
		Point3d PtH = LnTemp.intersect(Plane1,0);
		double yl = csEl.vecY().dotProduct(PtH-csEl.ptOrg());	
		
		if ( (yl<yh)&&(yl>Hoogte)){
			yh = yl;	
			paTop = Plane1;
		}
      }	
}
paTop.vis(12);
// hoogte midden

Point3d PtM = pta + csEl.vecY()*200;
double yMid =200;

Beam arBmVer[0] ;

arBmVer= csEl.vecX().filterBeamsPerpendicularSort(arBm);

double xl = -10000;
double  xr = 10000;

for (int i = 0;i<arBmVer.length();i= i+1){
	Beam Bm1 = arBmVer[i];

	Point3d ptTop = Bm1.ptCen() - Bm1.vecX()*Bm1.dL()/2;	
	Point3d ptBottom =  Bm1.ptCen() + Bm1.vecX()*Bm1.dL()/2;	

	double xBm = csEl.vecX().dotProduct(Bm1.ptCen() - csEl.ptOrg());

	double yTop = csEl.vecY().dotProduct(ptTop - csEl.ptOrg());
	double yBottom = csEl.vecY().dotProduct(ptBottom - csEl.ptOrg());

	if(yBottom >yTop ){
		double xtemp = yBottom ;
		yBottom = yTop ;
		yTop = xtemp;	
      }

	if((yBottom <yMid )&&(yMid <yTop )){
				
		if ((xBm<dx)&&(xBm>xl)){
			xl = xBm;	
		}
		if ((xBm>dx)&&(xBm<xr)){
			xr = xBm;	
		}

      }
	

			
}


ptb = pta + csEl.vecY()*yh;

PLine LnFoam(pta-csEl.vecY()*100,ptb);

Point3d  ptc =PtM + csEl.vecX()*(xl-dx);
Point3d  ptd =PtM + csEl.vecX()*(xr-dx);
PLine LnHor(ptc,ptd);

// volume berekenen

double opp = 0;
int Aantal = 5;
PLine plTest[0];
Point3d ptMax, ptMin = pta;

for (int j= 0;j<Aantal;j = j+1){ 
	double yh=10000;
	double xV = xl + (xr - xl)/Aantal*(j+.5);
	Line  LnV(csEl.ptOrg()+xV*csEl.vecX(),csEl.vecY());
	PLine plLoop( csEl.vecZ());
	for (int i = 0;i<arBm.length();i= i+1){
		Beam Bm1 = arBm[i];
		Point3d ptl = Bm1.ptCen() - Bm1.vecX()*Bm1.dL()/2;	
		Point3d ptr =  Bm1.ptCen() + Bm1.vecX()*Bm1.dL()/2;	

		double xlt = csEl.vecX().dotProduct(ptl - csEl.ptOrg());
		double xrt = csEl.vecX().dotProduct(ptr - csEl.ptOrg());

		if(xlt>xrt){
			double xtemp = xlt;
			xlt = xrt;
			xrt = xtemp;	
     		 }

		Point3d PtV;
		if((xlt<xV)&&(xV<xrt)){
			Plane Plane1(ptl,ptr,ptr+csEl.vecZ()*1000);
			Point3d PtH = LnV.intersect(Plane1,0);
			
			plLoop.addVertex( PtH);
			double yl = csEl.vecY().dotProduct(PtH-csEl.ptOrg());	
			if ( ptMax.Z() < PtH.Z()) ptMax = PtH;
			if ( (yl<yh)&&(yl>Hoogte)){
				yh = yl;
				PtV=PtH;	
			}
     		 }

		//PtV.vis(1);
	
	}
	
	opp = opp + yh * (xr - xl)/Aantal;		
	plLoop.close();
	plTest.append( plLoop);

}

Entity entFirst = _Map.getEntity( "BMFIRST");
Entity entLast = _Map.getEntity( "BMLAST");

Beam bmFirst = (Beam)entFirst;
Beam bmLast = (Beam)entLast;


Display  dp(3);
//dp.draw(LnFoam);
//dp.draw(LnHor);
//dp.draw(LnCircle);
//dp.textHeight(50);
//dp.draw(opp,PtM,csEl.vecX(),csEl.vecY(),0,0);


Line liFirst ( bmFirst.ptCen(), bmFirst.vecX());
Line liLast ( bmLast.ptCen(), bmLast.vecX());
//Plane paFirst ( bmFirst.ptCen(), bmFirst.vecY());
//Plane paLast ( bmLast.ptCen(), bmLast.vecY());

//Line liTop ( Line( ptMax, el.vecZ()).closestPointTo( ptMin), el.vecX());
//Line liBottom ( ptMin, el.vecX());

Plane paBottom ( pta, el.vecY());
liFirst.vis(4); liLast.vis(3);
Beam bmIntersect[0];

double dBdSize = (LnFoam.ptStart() - LnFoam.ptEnd()).length() / 2;
LnFoam.vis(6);
PLine plArea;
plArea.addVertex( liFirst.intersect( paBottom, U(0)));//bmFirst.ptCen() - bmFirst.vecX()*dBdSize 
plArea.addVertex( liFirst.intersect( paTop, U(0)));//bmFirst.ptCen() + bmFirst.vecX()*dBdSize
plArea.addVertex( liLast.intersect( paTop, U(0)));//bmLast.ptCen() + bmLast.vecX()*dBdSize 
plArea.addVertex( liLast.intersect( paBottom, U(0)));//bmLast.ptCen() - bmLast.vecX()*dBdSize 
plArea.close();
Body bdArea ( plArea, csEl.vecZ()*U(-10), 0);
bdArea.vis(5);
for ( int c = 0; c < arBm.length(); c++){
	Body bdBeam = arBm[c].realBody();
	if ( bdArea .hasIntersection( bdBeam)){
		bmIntersect.append( arBm[c]);
	}
}

for ( int i = 0; i < bmIntersect.length(); i++){
	Body bdLoop = bmIntersect[i].envelopeBody();
	bdArea.subPart( bdLoop);
}
//bdArea.vis(4);

Plane paCutBd ( bdArea.ptCen() - csEl.vecZ()*U(15), csEl.vecZ());
PlaneProfile ppBody = bdArea.extractContactFaceInPlane( paCutBd, U(15));

double dZone0 = el.zone(0).dH();
PLine plAll[] = ppBody.allRings();
PLine plUse;
for ( int i = 0; i < plAll.length(); i++){
	if ( plAll[i].area() > plUse.area()) plUse = plAll[i];
}
double dNewVolume = plUse.area()*dZone0;

if (dNewVolume<MinVolume){
	dp.color(1);
}

else{
	dp.color(3);
Drill DrFoam (pta,ptb,Dia/2);
bmBottom.addTool( DrFoam);

Point3d ptUse[] = plUse.vertexPoints(1);
double dLeft, dRight;
double dMinHeight, dMaxLHeight, dMaxRHeight;
dMinHeight = U(10000);
for ( int i =0; i < ptUse.length(); i++){
	Point3d ptCheck1 = Line ( ptUse[i], el.vecY()).closestPointTo( el.ptOrg());
	ptCheck1 = Line( ptCheck1, el.vecZ()).closestPointTo( _Pt0);
	Point3d ptCheck2 = Line ( _Pt0, el.vecY()).closestPointTo( el.ptOrg());
	double dLoop1 = (ptCheck1 - el.ptOrg()).length();
	double dLoop2 = (ptCheck2 - el.ptOrg()).length();

	Point3d ptCheck3 = Line( ptUse[i], el.vecX()).closestPointTo( el.ptOrg());
	ptCheck3 = Line( ptCheck3, el.vecZ()).closestPointTo( el.ptOrg());
	double dLoop3 = ( el.ptOrg() - ptCheck3).length();

	if ( dLoop1 < dLoop2) {
		if ( dLeft < (ptCheck1-ptCheck2).length()){ 
			dLeft =(ptCheck1-ptCheck2).length();
		}
		if ( dLoop3 > dMaxLHeight) dMaxLHeight = dLoop3;
	}
	else{
		if ( dRight < (ptCheck1-ptCheck2).length()){ 
			dRight =(ptCheck1-ptCheck2).length();		
		}
		if ( dLoop3 > dMaxRHeight) dMaxRHeight = dLoop3;
	}
	if ( dMinHeight > dLoop3) dMinHeight = dLoop3;
}

reportMessage( "\n_LR_" + dMaxLHeight + "//" + dMaxRHeight);

Map mapFoam;
mapFoam.setDouble("VOLUME",dNewVolume,_kVolume);
mapFoam.setDouble( "XL", dLeft);
mapFoam.setDouble( "XR", dRight);
mapFoam.setDouble( "XLBOTTOM", dMinHeight);
mapFoam.setDouble( "XLTOP", dMaxLHeight);
mapFoam.setDouble( "XRBOTTOM", dMinHeight);
mapFoam.setDouble( "XRTOP", dMaxRHeight);
mapFoam.setPLine( "PLINE", plUse);
//reportMessage( "\n//" + opp);
//reportMessage( "\n////" + dNewVolume);
ElemItem ItemFoam(0,"SP-FOAM",PtM,csEl.vecX(),mapFoam);
el.addTool(ItemFoam);
}

dp.textHeight(20);
dp.draw(dNewVolume ,PtM,csEl.vecX(),csEl.vecY(),0,0);
dp.draw( plUse);
PlaneProfile PlPiso(plUse);
Hatch hatchInfo("NET",U(24));
dp.draw(PlPiso,hatchInfo);





assignToElementGroup( el, 1, 0, 'T');






#End
#BeginThumbnail




#End
