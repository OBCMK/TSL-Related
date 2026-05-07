#Version 7
#BeginDescription
v1.0: initial version (17/01/2006 Author: Alberto Jena (aj@hsb-cad.com) TLS Team
v1.1: add materials (23/01/2006 Author: Alberto Jena (aj@hsb-cad.com) TLS Team
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents

//String YesNo[]={T("yes"),T("no")};
//PropString prStrFlip (0,YesNo,T("Flip"),1);

String YesNo[]={T("Inside"),T("Outside")};
PropString prStrFlip (0,YesNo,T("Position"),1);

PropDouble dOffset(1,U(0,0),T("Offset"));


_Pt0.vis(2);

String strError = T("\nHanger cannot be used!");


if (abs(_X0.dotProduct(_X1)) >0.0001)
{
	reportMessage(T("\nBeams must be perpendicular"));
	return;
}

//point that is located in the midle of the female beam
Point3d pt1 = _L1.closestPointTo(_Pt0);
//pt1.vis();

Vector3d vecFy=_Z1;
Vector3d vecFz=_Y1;
if(abs(_Y1.Z())<abs(_Z1.Z()))
{
	vecFy=_Y1;
	vecFz=_Z1;
}

if (vecFy.dotProduct(_X0) < 0)
	vecFy = -vecFy;
if( vecFz.Z( ) < 0 ) // must point up
	vecFz= -vecFz;

//plane declaration
double dFw = _Beam1.dD(vecFy);
double dFh = _Beam1.dD(vecFz);
//pt1+= vecFy*dFw*0.5;
//Plane pl (pt1,vecFy);

//validation of the vector direction in the male beam
Vector3d vecMy = _Beam0.vecD(_X1);
Vector3d vecMz = _Beam0.vecD(vecFy);

if( vecMz.Z( ) >= 0 ) // assure pointing ´down´
{
	vecMz= -vecMz;
}



//male beam size
double dMh = _Beam0.dD(vecMz);
double dMw = _Beam0.dD(vecMy);
//female beam size
//double dFh = _Beam1.dD(vecFz);
//double dFw = _Beam1.dD(vecFy);


Point3d pt3 = pt1+vecFz*dFh*0.5;
pt3.vis(2);

/*
Point3d pt2=_Pt0+vecMz*dMh*0.5;
Line ln (pt2, _X0);

//intersection of the line with the plane
Point3d pt3= ln.intersect(pl, 0);
pt3.vis(2);
*/



// create arrays
double arW[] = { 35, 41, 47 };//Male beam sizes

int iIndex = -1;
for (int i=0; i < arW.length(); i++)
{
	if (abs(dMw-U(arW[i])) < 0.0001)
	{
		iIndex = i;
		break;
	}
}

if (iIndex == -1)
{
	reportMessage(strError);
	return;
}

pt3.vis(2);


// create arrays
double arHw[] = {38, 44, 50};		//Width of hanger
String strHn = "SABTC-" + arHw[iIndex];				//Model of hanger

// hanger dimensions
double dHw = U(arHw[iIndex]);
double dHw2 = U(34);
double dHw3 = U(20);
double dHh = U(99);
double dHCh = U(30); // cord height
double dHt = U(.9); // sheet thickness

//Flip the plates

if (prStrFlip != T("Outside"))
	vecFy= -vecFy;


// draw bottom plate
PLine pl1(vecFy);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecFz*(dHh-dHCh));
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecFz*(dHh-dHCh)+vecMy*dHw3);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecMy*dHw2-vecFz*dHCh);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5-vecMy*dHw2-vecFz*dHCh);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5+vecFz*(dHh-dHCh)-vecMy*dHw3);
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5+vecFz*(dHh-dHCh));
pl1.addVertex(pt3+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5);
Body bd1(pl1, vecFy*dHt, 1);


// calculate lateral plates
PLine pl2(vecMy);
pl2.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5);
pl2.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecFz*(dHh-dHCh));
pl2.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecFz*(dHh-dHCh)+vecFy*U(20));
pl2.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5+vecMy*dHw*0.5+vecFy*U(20));
Body bd2(pl2, vecMy*dHt, 1);

vecFz.vis(_Pt0,2);
vecFy.vis(_Pt0,2);


PLine pl3(-vecMy);
pl3.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5);
pl3.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5+vecFz*(dHh-dHCh));
pl3.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5+vecFz*(dHh-dHCh)+vecFy*U(20));
pl3.addVertex(pt3+vecFy*dHt+vecFz*dOffset+vecFy*dFw*0.5-vecMy*dHw*0.5+vecFy*U(20));
Body bd3(pl3, -vecMy*dHt, 1);



// draw
Display disp(9); // color grey
disp.draw(bd1);
disp.draw(bd2);
disp.draw(bd3);


setCompareKey(strHn); // connector name
model(strHn);//Article number
dxaout("HANGER", T("Truss Clip"));//Designation
material(T("pre-galvanised mild steel"));
// Hardware
Hardware( T("Bindings"), T("3.75x30mm sherardised square twist nails"), T("3.75x30mm sherardised square twist nails"), U(30), U(3.75), 12, T("Sabrefix nail "));


#End
#BeginThumbnail

#End
