#Version 7
#BeginDescription
Author: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Jan/23
Version: 1.1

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
U(1,"mm");

//props
String YesNo[] = {T("yes"),T("no")};
PropString prStrFlip (0,YesNo,T("Flip"),1);
String strError = T("\nHanger cannot be used!");

// stretch male
Cut ct(_Pt0,_Z1);
_Beam0.addTool(ct,TRUE);

//are perpendicular?

if (abs(_X0.dotProduct(_X1)) >0.0001 || abs(_X0.dotProduct(_Z1))< 0.99999)
{
	reportMessage("\nBeams must be perpendicular");
	return;
}

// get male beam size
double dMw = _Beam0.dD(_X1);
double dMh = _Beam0.dD(_Y1);

// define ´up´ direction
Vector3d vecUp = _Y1; // plate will be placed on ´bottom´
if (prStrFlip != T("no"))
	vecUp = -vecUp;
vecUp.vis(_Pt0, 3);

// get female beam size
double dFh = _Beam1.dD(vecUp);
double dFw = _Beam1.dD(_X0);

// create arrays
double arW[] = { 35, 44, 47, 63, 70, 94 };//Male beam sizes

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
double arHw[] = { 38, 44, 50, 63, 75, 100 };		//Width of hanger
double arHh[] = { 301, 298, 295, 288.5, 282.5, 270};			//height of hanger
double arHCh[] = { 116, 113, 110, 104, 98, 85};			//Cord height of hanger
String strHn = "SABJH-" + arHw[iIndex];				//Model of hanger

// hanger dimensions
double dHw = U(arHw[iIndex]);
double dHh = U(arHh[iIndex]);
double dHCh = U(arHCh[iIndex]); // cord height
double dHt = U(.9); // sheet thickness

// draw bottom plate
double dBpL = U(75); // measured of bearing from drawing
Point3d pt = _Pt0-vecUp*dMh*0.5-_X0*dHt;
pt.vis(1);
PLine pl1(-vecUp);
pl1.addVertex(pt+_X1*dHw*0.5);
pl1.addVertex(pt+_X1*dHw*0.5-_X0*dBpL);
pl1.addVertex(pt-_X1*dHw*0.5-_X0*dBpL);
pl1.addVertex(pt-_X1*dHw*0.5);
Body bd1(pl1, -vecUp*dHt, 1);

// calculate lateral plates
double dWCh =U(45);
double dLpH1 = dHCh *.4; // lateral leg height
pt += _X1*dHw*0.5;
pt.vis(2);
PLine pl2(_X1);
pl2.addVertex(pt);
pl2.addVertex(pt+vecUp*dHCh);
pl2.addVertex(pt+vecUp*dHCh-_X0*dWCh);
pl2.addVertex(pt-_X0*dBpL+vecUp*dLpH1);
pl2.addVertex(pt-_X0*dBpL);
Body bd2(pl2, _X1*dHt, 1);

pl2.vis();

//calculate the distance of hanger in female beam
Point3d ptFc= _Beam1.ptCen();
Vector3d vecFd  = (ptFc-_Pt0);
ptFc.vis();

double dDp = vecFd.dotProduct(vecUp);
double dDHp = dDp + dFh*.5+dMh*.5;

//control the hiegh of hanger
if ( dDHp > dHh)
{

//calculate legs
PLine pl3(-_X0);
double dLegw=U(50);
pl3.addVertex(pt+vecUp*.4*dHCh);
pl3.addVertex(pt+vecUp*dHh);
pl3.addVertex(pt+vecUp*dHh+dLegw*_X1);
pl3.addVertex(pt+vecUp*dHCh+dLegw*_X1);
Body bd3(pl3,_X0*dHt,1);
Display disp(9);
disp.draw(bd3);
CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
bd3.transformBy(cs);
disp.draw(bd3);

}

else
{
	//calculate legs
	PLine pl3 (-_X0);
	double dLegw=U(50);
	pl3.addVertex(pt+vecUp*.4*dHCh);
	pl3.addVertex(pt+vecUp*dDHp);
	pl3.addVertex(pt+vecUp*dDHp+dLegw*_X1);
	pl3.addVertex(pt+vecUp*dHCh+dLegw*_X1);
	Body bd3(pl3,_X0*dHt,1);
	
	//calculate rest of heigh
	double dRes= dHh - dDHp;
	if (dRes < dFw)
	{
		
	PLine pl4(vecUp);
	pl4.addVertex(pt+vecUp*dDHp);
	pl4.addVertex(pt+vecUp*dDHp+_X0*dRes);
	pl4.addVertex(pt+vecUp*dDHp+_X0*dRes+dLegw*_X1);
	pl4.addVertex(pt+vecUp*dDHp+dLegw*_X1);
	Body bd4(pl4,vecUp*dHt,1);
	
	Point3d ptt = pt-_X1*dHw;
	PLine pl41(vecUp);
	pl41.addVertex(ptt+vecUp*dDHp);
	pl41.addVertex(ptt+vecUp*dDHp+_X0*dRes);
	pl41.addVertex(ptt+vecUp*dDHp+_X0*dRes-dLegw*_X1);
	pl41.addVertex(ptt+vecUp*dDHp-dLegw*_X1);
	Body bd41(pl41,vecUp*dHt,1);
	
	// draw trasform legs
	Display disp1(9);
	disp1.draw(bd4);
	disp1.draw(bd41);
		
	}
	else
	{
	double dRes2= dRes - dFw;
		
	PLine pl4(vecUp);
	pl4.addVertex(pt+vecUp*dDHp);
	pl4.addVertex(pt+vecUp*dDHp+_X0*(dFw+(2*dHt)));
	pl4.addVertex(pt+vecUp*dDHp+_X0*(dFw+(2*dHt))+dLegw*_X1);
	pl4.addVertex(pt+vecUp*dDHp+dLegw*_X1);
	Body bd4(pl4,vecUp*dHt,1);
	
	Point3d ptt = pt-_X1*dHw;
	PLine pl41(vecUp);
	pl41.addVertex(ptt+vecUp*dDHp);
	pl41.addVertex(ptt+vecUp*dDHp+_X0*(dFw+(2*dHt)));
	pl41.addVertex(ptt+vecUp*dDHp+_X0*(dFw+(2*dHt))-dLegw*_X1);
	pl41.addVertex(ptt+vecUp*dDHp-dLegw*_X1);
	Body bd41(pl41,vecUp*dHt,1);
	
	PLine pl5(_X0);
	pl5.addVertex(pt+vecUp*dDHp+_X0*(dFw+dHt));
	pl5.addVertex(pt+vecUp*dDHp+_X0*(dFw+dHt)-vecUp*dRes2);
	pl5.addVertex(pt+vecUp*dDHp+_X0*(dFw+dHt)-vecUp*dRes2+_X1*dLegw);
	pl5.addVertex(pt+vecUp*dDHp+_X0*(dFw+dHt)+_X1*dLegw);
	Body bd5(pl5,_X0*dHt,1);
	
	PLine pl51(_X0);
	pl51.addVertex(ptt+vecUp*dDHp+_X0*(dFw+dHt));
	pl51.addVertex(ptt+vecUp*dDHp+_X0*(dFw+dHt)-vecUp*dRes2);
	pl51.addVertex(ptt+vecUp*dDHp+_X0*(dFw+dHt)-vecUp*dRes2-_X1*dLegw);
	pl51.addVertex(ptt+vecUp*dDHp+_X0*(dFw+dHt)-_X1*dLegw);
	Body bd51(pl51,_X0*dHt,1);

	// draw trasform legs
	Display disp2(9);
	disp2.draw(bd4);
	disp2.draw(bd41);
	disp2.draw(bd5);
	disp2.draw(bd51);

	
	}
	
	// draw
	Display disp(9);
	disp.draw(bd3);
	
	CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
	cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
	bd3.transformBy(cs);
	disp.draw(bd3);
		
}

// draw
Display disp(9); // color grey
disp.draw(bd1);
disp.draw(bd2);
// draw on other side
bd2.transformBy(-_X1*(dHw+dHt));
disp.draw(bd2);

_Pt0.vis();

/////////////////////////////////////////////////

setCompareKey(strHn); // Hanger name
model (strHn); //Article number
dxaout("HANGER", T("Girder Truss Shoe "));  //Designation
material(T("Pre-Galvanised Mild Steel"));
// Hardware
Hardware( T("Bindings"), T("3.75x30mm Sherardised Square Twist Nails"), 
T("3.75x30mm Sherardised Square Twist Nails"), U(30), U(3.75), 30, "SabreFix nail", T("Number of Nails is the maximum allowed. Minimum is 14"));



#End
#BeginThumbnail

#End
