#Version 7
#BeginDescription
v1.0: Author: Roberto Hallo
Date: 2006/Jan/17


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
_X0.vis(_Pt0,2);
_Y0.vis(_Pt0,2);
_Z0.vis(_Pt0,2);
_X1.vis(_Pt0,2);
_Y1.vis(_Pt0,2);
_Z1.vis(_Pt0,2);

// female y vector
Vector3d vecFy = _Y1;
Vector3d vecFz = _Z1;
if (abs(_Y1.Z()) > abs(_Z1.Z()))
{
	vecFy = _Z1;
	vecFz = _Y1;
}
// vecFz must point down
if (vecFz.Z() > 0)
	vecFz = -vecFz;

// vecFy must always point to the outside
if (vecFy.dotProduct(_X0) < 0)
	vecFy=-vecFy;
vecFy.vis(_Pt0, 3);
vecFz.vis(_Pt0, 6);

// f. width
double dFw = _Beam1.dD(vecFy);

Point3d pta = _L1.closestPointTo (_Pt0) + vecFy*dFw*0.5;
Plane plC(pta, vecFy);

// define male beam vects
Vector3d vecMz = _Beam0.vecD(vecFz);
double dMh = _Beam0.dD(vecMz);
Line ln(_Pt0+vecMz*dMh*0.5, _X0);
Point3d pt = ln.intersect(plC,0);
pt.vis(1);

Vector3d vecMy = _Beam0.vecD(_X1);
vecMy.vis(_Pt0,4);
// perpendicular?
if (abs(_X0.dotProduct(_X1)) >0.0001)
{
	reportMessage("\nBeams must be perpendicular");
	return;
}

U(1, "mm");
String strError = T("\nHanger cannot be used!");


// get male beam size
double dMw = _Beam0.dD(_X1);

// create arrays
double arW[] = { 35, 41, 47};//Male beam sizes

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

// create arrays
double arHw[] = { 38, 44, 50};		//Width of hanger

// hanger dimensions
double dHw = U(arHw[iIndex]);
double dHh = U(100);
double dHCh = U(35); // cord height
double dHt = U(.9); // sheet thickness

Point3d ptc = pt -_X1*dHw*.5;
ptc.vis();

//create lateral legs
PLine pl1(-_X0);

pl1.addVertex(ptc+vecFy*dHt);
pl1.addVertex(ptc+vecFy*U(20));
pl1.addVertex(ptc-vecFz*U(65)+vecFy*U(20));
pl1.addVertex(ptc-vecFz*U(65));
Body bd1(pl1, -vecMy*dHt,1);

// calculate lateral plates
Point3d ptb = pt+vecFz*U(34)-_X1*U(55);
ptb.vis();

PLine pl2(-_Y0);

pl2.addVertex(ptb);
pl2.addVertex(ptb+vecMy*U(14)-vecFz*U(100));
pl2.addVertex(ptc-vecFz*U(65));
pl2.addVertex(ptc);
pl2.addVertex(ptc+vecMy*dHw);
pl2.addVertex(ptc+vecMy*dHw-vecFz*U(65));
pl2.addVertex(ptc+vecMy*dHw-vecFz*U(65)+vecMy*U(20));
pl2.addVertex(ptb+vecMy*U(109));
Body bd2 (pl2,vecFy*dHt,1);


Display disp(9); // color grey
disp.draw(bd1);

// draw on other side
bd1.transformBy(+vecMy*(dHw+dHt));
disp.draw(bd1);

//draw the leg
disp.draw(bd2);


#End
#BeginThumbnail

#End
