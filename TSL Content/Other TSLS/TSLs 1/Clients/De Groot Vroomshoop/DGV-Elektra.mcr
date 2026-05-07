#Version 7
#BeginDescription
Create a sheet next to an opening with the size that the customer need with an offset from that opening.

v: 1.2 add the drill  Date: 23/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 make the suport beams  Date: 20/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 19/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)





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
Unit (1,"mm");

String strSide [] = {T("Left"),T("Right")};
PropString sSide (0,strSide,T("Side"),1);
int nSide = strSide.find(sSide, 0);

PropDouble dOffset(0, U(100), T("Offset from opening"));

PropDouble dWidth(1, U(300), T("Sheet Width"));
//PropDouble dLength(2, U(2210), T("Sheet Length"));
//PropDouble dThick(3, U(180), T("Sheet Thickness"));
PropDouble dDiam(2, U(15), T("Drill Diameter"));
PropDouble dDepth(3, U(100), T("Drill Depth"));

PropDouble dOffSheet(4, U(15), T("Offset from the Sheet"));

double dLength= U(2210);
double dThick= U(18);

int nFlag=FALSE;

if (_bOnInsert) {
	showDialogOnce();
	_Element.append(getElement(T("Select an element")));
	
//	Opening opng = getOpening();
//	_Opening.append(opng);
	nFlag=TRUE;
	_Map.setInt("nFlag",nFlag);
	return;
}
if (_Map.hasInt("nFlag"))
	nFlag=_Map.getInt("nFlag");
	
_Map = Map();

// check execute conditions
if (_Element.length()==0) return;
Element el = (Element) _Element[0];
if (!el.bIsValid())
{
	reportNotice("Element no valid");
	return;
}

assignToElementGroup(el,TRUE,0,'T');

//Opening arOp[] = el.opening();
//Opening opn;
//int bOpnFound = FALSE;
//for( int i=0;i<arOp.length();i++ ){
//	Opening op = arOp[i];
//	Body bdOp(op.plShape(), el.vecZ());
//	Point3d ptOpBottom = bdOp.ptCen() - el.vecY() * .5 * op.height();
//	
//	if( el.vecY().dotProduct(ptOpBottom - el.ptOrg()) < U(100) ){
//		opn = op;
//		bOpnFound = TRUE;
//		break;
//	}
//}

//if( !bOpnFound ){reportWarning(T("No door found!. \nElectra cannot be placed."));}

_Pt0 += el.vecZ() * el.vecZ().dotProduct((el.ptOrg() - el.vecZ() * el.zone(0).dH()) - _Pt0);// = opn.coordSys().ptOrg();

//setDependencyOnEntity(opn);

if (dThick<=0 || dWidth<=0 || dLength<=0)
	return;

Beam arBm[]=el.beam();

Beam bmVertical[]=el.vecX().filterBeamsPerpendicularSort(arBm);
Beam bmHorizontal[]=el.vecY().filterBeamsPerpendicularSort(arBm);
if( bmHorizontal.length() == 0 )return;
Beam bmTop=bmHorizontal[bmHorizontal.length()-1];
Beam bmBottom=bmHorizontal[0];

double dElWidth = el.dBeamWidth(); //Z
double dElHeight = el.dBeamHeight(); //X & Y

// define origin plane
//Line ln (el.ptOrg()-el.vecZ()*dElWidth, el.vecX());

//PLine plOp = opn.plShape();

//Point3d ptOpExt[]=plOp.vertexPoints(TRUE);

//Point3d ptProy[]= ln.projectPoints(ptOpExt);
//ptProy= ln.orderPoints(ptProy);

//if (ptProy.length()==0) return;

Point3d ptDraw=_Pt0;
Vector3d vecXSheet=-el.vecX();

//if (nSide)
//{
//	ptDraw=ptProy[ptProy.length()-1];
//	vecXSheet=-vecXSheet;
//}

ptDraw=ptDraw+vecXSheet*dOffset;

vecXSheet.vis(ptDraw,1);

Point3d ptDrill=ptDraw+vecXSheet*(dWidth*0.5)-el.vecZ()*(dOffSheet+dThick);
ptDrill.vis();

if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
	int nFlagL=1;
	int nFlagR=1;
	Sheet sh;
	sh.dbCreate(ptDraw, vecXSheet, el.vecY(), -el.vecZ(), dWidth, dLength, dThick, 1, 1, 1);
	sh.setColor(3);
	sh.assignToElementGroup(el,TRUE,-1,'Z');
	
	Body bdLeft (ptDraw+el.vecY()*U(50), el.vecY(), vecXSheet, el.vecZ(), U(50), dElHeight, dElWidth, 1, 1, 1);
	Body bdRight (ptDraw+(vecXSheet*(dWidth-dElHeight))+el.vecY()*U(50), el.vecY(), vecXSheet, el.vecZ(), U(50), dElHeight, dElWidth, 1, 1, 1);
	
	for (int i=0; i<bmVertical.length(); i++)
	{
		if (bdLeft.hasIntersection(bmVertical[i].envelopeBody()))
		{
			nFlagL=0;
		}
		if (bdRight.hasIntersection(bmVertical[i].envelopeBody()))
		{
			nFlagR=0;
		}
	}

	if (nFlagL)
	{
		Beam bmLeft;
		bmLeft.dbCreate(ptDraw+el.vecY()*U(50), el.vecY(), vecXSheet, el.vecZ(), U(50), dElHeight, dElWidth, 1, 1, 1);
		bmLeft.stretchDynamicTo(bmTop);
		bmLeft.stretchDynamicTo(bmBottom);
		bmLeft.setColor(32);
		bmLeft.assignToElementGroup(el,TRUE,0,'Z');
	}
	
	if (nFlagR)
	{
		Beam bmRight;
		bmRight.dbCreate(ptDraw+(vecXSheet*(dWidth-dElHeight))+el.vecY()*U(50), el.vecY(), vecXSheet, el.vecZ(), U(50), dElHeight, dElWidth, 1, 1, 1);
		bmRight.stretchDynamicTo(bmTop);
		bmRight.stretchDynamicTo(bmBottom);
		bmRight.setColor(32);
		bmRight.assignToElementGroup(el,TRUE,0,'Z');
	}
}

//Drill name(Point3d pt1, Vector3d vecDir, double dDepth, double dRadius);
Drill dr (ptDrill, -el.vecY(), dDepth,(dDiam*0.5));

//display
double dSize = Unit(35, "mm");
Display dspl (-1);
Point3d ptDisp=ptDraw+el.vecX()*U(25)+el.vecY()*U(25);
PLine pl1(el.vecY());
PLine pl2(el.vecX());
pl1.addVertex(ptDisp+el.vecX()*U(10));
pl1.addVertex(ptDisp-el.vecX()*U(10));
pl2.addVertex(ptDisp-el.vecY()*U(10));
pl2.addVertex(ptDisp+el.vecY()*U(10));
dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw (dr.cuttingBody());





#End
#BeginThumbnail






#End
