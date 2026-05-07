#Version 8
#BeginDescription
Version 9 is to stop the dp running for the change to the new dims














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 9
#MinorVersion 0
#KeyWords 
#BeginContents

Unit(1,"mm"); // script uses mm
String arYN[]={"Yes","No"};

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,T("Dimension layout"));

//Used to set the distance to the element.
PropDouble dDimOffProp(0,U(300),T("Distance dimension from edges"));

PropDouble dTH(1,U(0),"Text Height. If 0 uses DimStyle");

String arReverse[]={"Normal","Switch1","Switch2","Switch3"};
PropString strRev(1,arReverse,"X vector direction");
int nDirX=1;
int nDirY=1;
if(strRev==arReverse[1])nDirX=-1;
if(strRev==arReverse[2]){
	nDirY=-1;
	nDirX=-1;
}
if(strRev==arReverse[3])nDirY=-1;

PropString strSillDim(2,arYN,"Display Sill Dim");

PropString strDblG(3,"Dbl","Double Guard Text");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);
  Point3d pt=getPoint(T("Select a Point for text placement"));
  //_PtG.append(pt);
  showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps	

//Declare myelement Find if it's a logwall. If not do nothing
Element el = vp.element();
Wall w=(Wall)el;
ElementLog elLog=(ElementLog)el;
//if (!elLog.bIsValid()) return;

CoordSys csEl = el.coordSys();
double dScale=ps2ms.scale();//used for linear scale in the display
double dVPScale=vp.dScale();//used for scaling the opm values

double dDimOff=dDimOffProp;//*dVPScale;//scale opm value

Display dp(-1);
dp.dimStyle(sDimLayout,dScale); // dimstyle was adjusted for display in paper space, sets textHeight, has linear scale

//Vectors in model space
Vector3d vx = el.vecX()*nDirX;
Vector3d vy = el.vecY()*nDirY;
Vector3d vz = el.vecZ();
Vector3d vxd = el.vecX();vxd.transformBy(ms2ps);
Vector3d vyd = el.vecY();vyd.transformBy(ms2ps);


//find all opes. If no beams do noting
Opening arOpes[]=el.opening();
if (arOpes.length()<1) return;

//Array for first line
Point3d arPtDimFirst[0];
//Line to order points
Line lnMsX(el.ptOrg(), vx);
Line lnMsY(el.ptOrg(), vy);

for(int i=0; i<arOpes.length(); i++){
	OpeningLog opeLog=(OpeningLog)arOpes[i];
	double dSillH=opeLog.sillHeight();
	
	double dWw;
	double dWh;
	double dMovePtOrg;
	double dMovePtOrgDown;
	
	if(opeLog.bIsValid() && dSillH>0){
		dWw=opeLog.width()+opeLog.dGapLeft()+opeLog.dGapRight()+opeLog.dThicknessLeft()+opeLog.dThicknessRight();
		dWh=opeLog.height()+opeLog.dGapTop()+opeLog.dGapBottom();
		dMovePtOrg=opeLog.dGapLeft()+opeLog.dThicknessLeft();
		dMovePtOrgDown=opeLog.dGapBottom();
	}
	else if(opeLog.bIsValid()){
		dWw=opeLog.width()+opeLog.dGapLeft()+opeLog.dGapRight()+opeLog.dThicknessLeft()+opeLog.dThicknessRight();
		dWh=opeLog.height()+opeLog.dGapTop();
		dMovePtOrg=opeLog.dGapLeft()+opeLog.dThicknessLeft();
		dMovePtOrgDown=0;
	}
	else{
		dWw=opeLog.width();
		dWh=opeLog.height();
		dMovePtOrg=0;
	}
	Point3d arPtVertexPoints[]=lnMsX.orderPoints(opeLog.plShape().vertexPoints(TRUE));
	Point3d ptLeft=arPtVertexPoints[0];
	Point3d ptRight=arPtVertexPoints[arPtVertexPoints.length()-1];
	Point3d arPtLeft[0],arPtRight[0];
	arPtLeft.append(ptLeft);
	arPtRight.append(ptRight);
	for(int i=0; i<arPtVertexPoints.length(); i++){
		if(abs(el.vecX().dotProduct(arPtVertexPoints[i]-ptLeft))<U(2))arPtLeft.append(arPtVertexPoints[i]);	
	}
	Point3d arPtLeftOrder[]=lnMsY.orderPoints(arPtLeft);
	Point3d ptDimOrg=arPtLeftOrder[0]-dMovePtOrg*vx-dMovePtOrgDown*vy;//ptDimOrg.transformBy(ms2ps);ptDimOrg.vis(2);
	Point3d ptDimOrg2=arPtLeftOrder[arPtLeftOrder.length()-1]+dMovePtOrg*vx-dMovePtOrgDown*vy;//ptDimOrg.transformBy(ms2ps);ptDimOrg.vis(2);


	Point3d ptBD[0];
	Point3d p1=ptDimOrg+dDimOff*vx;
	p1.transformBy(ms2ps);ptBD.append(p1);p1.vis(1);
	Point3d p2=ptDimOrg+dDimOff*vx+dWh*vy;
	p2.transformBy(ms2ps);ptBD.append(p2);p2.vis(1);
	Point3d p5=ptDimOrg2+(dWw-dDimOff/2)*vx;
	p5=p5.projectPoint(Plane(el.ptOrg(),el.vecY()),U(0));
	//p5.transformBy(ms2ps);p5.vis(1);
	Body bdGuard(p5,vx,vy,vz,U(100),U(10000),U(1000),0,0,0);
	
	Point3d arPtDimGuard[0];
	Beam arBm[]=el.beam();
	for(int i=0;i<arBm.length();i++){
		if(arBm[i].realBody().hasIntersection(bdGuard) && arBm[i].hsbId()=="777"){
			Point3d pts[]=arBm[i].realBody().extremeVertices(vy);
			pts[1].transformBy(ms2ps);
			arPtDimGuard.append(pts[1]);
		}
		if(arBm[i].hsbId()=="778"){
			Point3d ptTxt=arBm[i].ptCen();ptTxt.transformBy(ms2ps);
			//dp.draw(strDblG,ptTxt,_XW,_YW,0,0);
			
		}
	}
	
	
	//ptBD.append(ptDimOrg+dDimOff*vx+dWh*vy);
	//ptBD.transformBy(ms2ps);
	if(strSillDim=="Yes"){
		Point3d p5=ptDimOrg+dDimOff*vx-abs(vy.dotProduct(ptDimOrg-el.ptOrg()))*vy;
		p5.transformBy(ms2ps);ptBD.append(p5);p5.vis(1);
	}
	
	Point3d ptSD[0];
	Point3d p3=ptDimOrg+(dWh-dDimOff)*vy;
	p3.transformBy(ms2ps);ptSD.append(p3);p3.vis(1);
	Point3d p4=ptDimOrg+(dWh-dDimOff)*vy+dWw*vx;
	p4.transformBy(ms2ps);ptSD.append(p4);p4.vis(1);
	
	//ptSD.append(ptDimOrg+dDimOff*vy);
	//ptSD.append(ptBD[0]+vx*dWw);
	ptDimOrg.transformBy(ms2ps);ptDimOrg.vis(4);
	//vx.transformBy(ms2ps);
	//vy.transformBy(ms2ps);
	//Define dimline
	DimLine dimLnBD(ptBD[0], vyd, -vxd);
	Dim dimBD(dimLnBD, ptBD, "<>", "<>", 1,0);//ptBD[0].transformBy(ms2ps);
	//dimBD.transformBy(ms2ps);//vy.transformBy(ms2ps);vy.vis(ptBD[0]);
	//dp.draw(dimBD);
	
	DimLine dimLnSD(ptSD[0], vxd, vyd);
	Dim dimSD(dimLnSD, ptSD, "<>", "<>", 1,0);//ptBD[0].transformBy(ms2ps);
	//dimBD.transformBy(ms2ps);//vy.transformBy(ms2ps);vy.vis(ptBD[0]);
	//dp.draw(dimSD);
	
	if(arPtDimGuard.length()>0){
		p5.transformBy(ms2ps);
		arPtDimGuard.append(p5);
		
		arPtDimGuard=Plane(p5,vxd).projectPoints(arPtDimGuard);
		
		DimLine dimLnG(p5, vyd, -vxd);
		Dim dimG(dimLnG, arPtDimGuard, "<>", "<>", 1,0);//ptBD[0].transformBy(ms2ps);
		//dimG.transformBy(ms2ps);//vy.transformBy(ms2ps);vy.vis(ptBD[0]);
		//dp.draw(dimG);
	}

}








#End
#BeginThumbnail











#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End