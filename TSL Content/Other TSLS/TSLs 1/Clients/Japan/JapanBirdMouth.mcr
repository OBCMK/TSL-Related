#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(11/April/2007) 
version 1.1 
comments: add a new dimension between rafter and dummy beam

v:1.0: initial version (05/April/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents


U(1,"mm");

PropDouble dCutOffset(0,U(0),T("Cut Offset"));

String strError = ("\n"+T("Male depth can not be used!"));


// bOnInsert                     	
if(_bOnInsert){
		_Beam.append(getBeam(T("Select the Rafter")));
		_Beam.append(getBeam(T("Select the beam")));
		//_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
}
	
// declare standards
Beam bm[0];
if (_Beam.length() < 2)
	return;
	
	
Beam bmRafter=_Beam[0];
Beam bmOther=_Beam[1];

Vector3d vecXRaf=_Beam[0].vecX();
Vector3d vecCont=(_Pt0-bmRafter.ptCen());       //vector pointed to the beam union rafter
Vector3d vecContBm=(_Pt0-bmOther.ptCen());  //vector pointed to the beam union beam

int nOri=1;
//------------X Raf
if(vecCont.dotProduct(vecXRaf)<0)
{
	vecXRaf=-vecXRaf;
								// x rafter pointed always to the beams union
}
vecXRaf.vis(_Beam[0].ptCen(),3);

//----------X Bm
Vector3d vecXBm=_Beam[1].vecX();
if(vecContBm.dotProduct(vecXBm)<0)
{
	vecXBm=-vecXBm;	
	nOri=-1;					// x beam pointed always to the beams union
}
vecXBm.vis(_Beam[1].ptCen(),1);//



//----------Y Raf
Vector3d vecYRaf=_Beam[0].vecD(_ZW);
if(vecYRaf.dotProduct(_ZW)<0)					
{
	vecYRaf=-vecYRaf;						// y rafter 
}
vecYRaf.vis(_Beam[0].ptCen(),3);
//------------Y Bm
Vector3d vecYBm=_Beam[1].vecD(_ZW);
if(vecYBm.dotProduct(_ZW)<0)
{
	vecYBm=-vecYBm;						// y Beam 
}
vecYBm.vis(_Beam[1].ptCen(),3);



//-----------Z Bm
Vector3d vecZBm=vecYBm.crossProduct(vecXBm  );
if(vecZBm.dotProduct(vecXRaf)<0)
{
	vecZBm=-vecZBm;					//z beam 
}
vecZBm.vis(_Beam[1].ptCen(),2);
//------------Z Raf
Vector3d vecZRaf=vecYRaf.crossProduct(vecXRaf );
if(vecZRaf.dotProduct(vecXBm)>0)//vecZRaf<0
{
	vecZRaf=-vecZRaf;					// z rafter
}
vecZRaf.vis(_Beam[0].ptCen(),2);


Body bdRafter=bmRafter.envelopeBody();
Body bdOther=bmOther.envelopeBody();

double dWBd=bmRafter.dW();
double dHBd=bmRafter.dH();

Point3d ptBase=bmRafter.ptCen()+vecZRaf*dWBd*.5;  //move to the bm intersection side
//ptBase.vis(7);

Point3d ptBmExtVert[]=bdOther.allVertices();  //vertices del envelope del bm

bdRafter.intersectWith(bdOther);		//bdRafter--> is the body of the envelopes bodies intersection

//bdRafter.vis(7);
//bdOther.vis(2);

Plane pnSide(ptBase,vecZRaf);   //plane in the intersection beams side
//pnSide.vis(7);

Point3d ptLinesInterPl[0];
for(int j=0;j<ptBmExtVert.length();j++)
{
	Line lnInt(ptBmExtVert[j],vecXBm);
	Point3d ptIn=lnInt.intersect(pnSide,U(0));   //---------vertex points of the beam proyect in the plane
	ptLinesInterPl.append(ptIn);
}

Line lnOrdPn(bdRafter.ptCen(),vecYRaf);   //------------ order the points in the Y Rafter direction

ptLinesInterPl=lnOrdPn.orderPoints(ptLinesInterPl);
	
Point3d ptTop=ptLinesInterPl[ptLinesInterPl.length()-1];  // point that is the base and  is applied de offset for obtain the beam cut
//ptTop.vis(3);

Point3d ptCutBase=ptTop-vecYBm*dCutOffset;
//ptCutBase.vis(7);

_Pt0=bdRafter.ptCen();


//-----------------vector for cuts

//--------------Y Cut
Vector3d vecYCut= (vecXRaf.crossProduct(vecXBm));
if(vecYCut.dotProduct(_ZW)<0)
{
	vecYCut=-vecYCut;
}
//vecYCut.vis(ptCutBase,4);

Vector3d vecZCut=vecYCut.crossProduct(vecXBm);
if(vecZCut.dotProduct(vecXRaf)<0)
{
	vecZCut=-vecZCut;
}
//vecZCut.vis(ptCutBase,4);

//vecXRaf.vis(_Pt0,7);

BeamCut bcCut(ptCutBase-vecXRaf*U(1),vecXBm,vecYCut,vecZCut,U(1000),U(100),U(2000),1,-1,1);
Body x=bcCut.cuttingBody();
x.vis(3);
bmRafter.addTool(bcCut);

/// top Rafter  -  ptCutBase height

Body bdRafterReal(bmRafter.realBody());    ///real body  of the body

Line lnCentral(bmRafter.ptCen(),vecYRaf);  //line vertical Y rafter direct

Point3d ptTopRafRef=bmRafter.ptCen()+vecYRaf*dHBd*.5;  //  top point of reference in the rafter

Point3d ptTopRaf[]=bdRafterReal.intersectPoints(lnCentral);   //points of intersection    realbody  and line

double dDist1=(ptTopRafRef-ptTopRaf[0]).length();  //distance top
double dDist2=(ptTopRafRef-ptTopRaf[1]).length();  //distance bottom

double dDistTopRaf=0;   // definitive distance used for search the distance between ptcut base and top of the rafter
Point3d ptRafPlaneTop;

//-------------searching the lowest distance and the top definite point in the rafter
if(dDist1<dDist2)
{
	dDistTopRaf=dDist1;
	ptRafPlaneTop=ptTopRaf[0];
}
else
{
	dDistTopRaf=dDist2;
	ptRafPlaneTop=ptTopRaf[1];
}


ptRafPlaneTop.vis(2);
Plane pnTopRaf(ptRafPlaneTop,vecYCut);  // plane in the top of the beam
//pnTopRaf.vis(3);

Line lnVertRaf(ptCutBase,vecYRaf);

Point3d PtTopRafter=lnVertRaf.intersect(pnTopRaf,U(0));
//PtTopRafter.vis(4);

double dTopRafPtBaseCut=(ptCutBase-PtTopRafter).length();

LineSeg lnSegTopRafPtBaseCut(ptCutBase,PtTopRafter);
Point3d ptMeasure=lnSegTopRafPtBaseCut.ptMid();
String strMeasure=dTopRafPtBaseCut;	


//Display something
double dSize = Unit(25, "mm");
Vector3d vecDip1=(vecXBm+vecZBm);
Vector3d vecDip2=(-vecXBm+vecZBm);

Point3d ptDraw = ptCutBase;
Display dspl (4);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+vecYBm*dSize);
pl1.addVertex(ptDraw-vecYBm*dSize);
pl2.addVertex(ptDraw-vecDip1*dSize);
pl2.addVertex(ptDraw+vecDip1*dSize);
pl3.addVertex(ptDraw-vecDip2*dSize);
pl3.addVertex(ptDraw+vecDip2*dSize);

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);
dspl.draw(strMeasure, ptMeasure-vecXRaf*U(300),nOri* vecXRaf,vecYRaf,0,1);



#End
#BeginThumbnail

#End
