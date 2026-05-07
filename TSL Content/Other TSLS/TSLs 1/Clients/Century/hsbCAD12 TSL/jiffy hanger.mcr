#Version 7
#BeginDescription
Initial version, No. 1.0
Date: 2006-01-12
Created by Roberto Hallo & David Rueda, TSL Team, Quito, Ecuador

Date:2006-01-20
Modified by Santiago Ramírez, TSL Team, Quito Ecuador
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
U(1, "mm");

// props
String YesNo[]={T("yes"),T("no")};
PropString prStrFlip (0,YesNo,T("Flip"),1);

String strError = T("\nHanger cannot be used!");

// stretch male
Cut ct(_Pt0,_Z1);
_Beam0.addTool(ct,TRUE);

// perpendicular?
if (abs(_X0.dotProduct(_X1)) >0.0001)
{
	reportMessage(T("\nBeams must be perpendicular"));
	return;
}

if (abs(_X0.dotProduct(_Z1)) <0.9999)
{
	reportMessage(T("\nBeams must be perpendicular"));
	return;
}


//_X1.vis(_Pt0,8);
//_Y1.vis(_Pt0,8);
//_X0.vis(_Pt0,2);
//_Y0.vis(_Pt0,2);

// get male beam size
double dMw = _Beam0.dD(_X1);
double dMh = _Beam0.dD(_Y1);

// central point beam 1
Point3d ptBc=_Beam1.ptCen();
//ptBc.vis(3);
Vector3d vecFcen =(ptBc-_Pt0);
//vecFcen.vis();

// define ´up´ direction
Vector3d vecUp = _Y1; // plate will be placed on ´bottom´
if (prStrFlip != T("no"))
	vecUp = -vecUp;
//vecUp.vis(_Pt0, 3);

// check if hanger allowed
if (abs(dMh-U(150)) > 0.00001)
{
	reportMessage(strError);
	return;
}

//get female beam size
double dFw = _Beam1.dD(_X0);
double dFh = _Beam1.dD(vecUp); 

// create arrays
double arW[] = { 35, 44, 47, 63, 75, 88, 94 };//Male beam sizes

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
double arHw[] = { 38, 44, 47, 63, 75, 88, 100 };		//Width of hanger
double arHh[] = { 301, 298, 295, 289, 283, 276, 270};	//height of hanger
double arHCh[] = { 141, 138, 135, 129, 123, 116, 110};	//Cord height of hanger
String strHn = "SABJH-" + arHw[iIndex];				//Model of hanger

// hanger dimensions
double dHw = U(arHw[iIndex]);
double dHh = U(arHh[iIndex]);
double dHCh = U(arHCh[iIndex]); // cord height
double dHt = U(.9); // sheet thickness

double dMdist= vecFcen.dotProduct(vecUp);
//cord
double dtdist= dMdist+dMh*.5+dFh*.5;
if(dHCh>dtdist)
{
	reportMessage(T("\nMale Beams must be moved"));
	return;
}

// draw bottom plate
double dBpL = U(49); // measured from drawing
Point3d pt = _Pt0-vecUp*dMh*0.5-_X0*dHt;
pt.vis(1);
PLine pl1(-vecUp);
pl1.addVertex(pt+_X1*dHw*0.5);
pl1.addVertex(pt+_X1*dHw*0.5-_X0*dBpL);
pl1.addVertex(pt-_X1*dHw*0.5-_X0*dBpL);
pl1.addVertex(pt-_X1*dHw*0.5);
Body bd1(pl1, -vecUp*dHt, 1);

// calculate lateral plates
double dLpH1 = dHCh *.1; // lateral leg height
pt += _X1*dHw*0.5;
pt.vis(2);
PLine pl2(_X1);
pl2.addVertex(pt+vecUp*dHCh);
pl2.addVertex(pt);
pl2.addVertex(pt-_X0*dBpL);
pl2.addVertex(pt-_X0*dBpL+vecUp*dLpH1);
Body bd2(pl2, _X1*dHt, 1);

//draw the horizontal legs
if(dtdist>dHh)	
{
	//calculate legs
	PLine pl3(-_X0);
	Point3d ptT1=pt+vecUp*.1*dHCh;
	Point3d ptT2=pt+vecUp*dHh;
	double dLegw=U(50);
	Point3d ptT3=ptT2+dLegw*_X1;
	Point3d ptT4=pt+vecUp*dHCh+dLegw*_X1;
	ptT1.vis(5);
	ptT2.vis(5);
	ptT3.vis(5);
	ptT4.vis(5);

	pl3.addVertex(ptT1);
	pl3.addVertex(ptT2);
	pl3.addVertex(ptT3);
	pl3.addVertex(ptT4);
	Body bd3(pl3,_X0*dHt,1);

// draw
Display disp(9); // color grey
disp.draw(bd1);
disp.draw(bd2);
// draw on other side
bd2.transformBy(-_X1*(dHw+dHt));
disp.draw(bd2);
//draw the leg
disp.draw(bd3);

//draw leg on the other side
CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
bd3.transformBy(cs);
disp.draw(bd3);
}

else
{
double dhf= dHh-dtdist; //distance horizontal face
//calculate legs
PLine pl3(-_X0);
Point3d ptT1=pt+vecUp*.1*dHCh;
Point3d ptT2=pt+vecUp*(dHh-dhf+dHt);
double dLegw=U(50);
Point3d ptT3=ptT2+dLegw*_X1;
Point3d ptT4=pt+vecUp*dHCh+dLegw*_X1;
pl3.addVertex(ptT1);
pl3.addVertex(ptT2);
pl3.addVertex(ptT3);
pl3.addVertex(ptT4);
Body bd3(pl3,_X0*dHt,1);

if(dhf<dFw)
	{
		PLine pl4(_Y1);
		Point3d ptT5=ptT2+_X0*(dhf);
		Point3d ptT6=ptT5+_X1*dLegw;
		pl4.addVertex(ptT2);
		pl4.addVertex(ptT5);
		pl4.addVertex(ptT6);
		pl4.addVertex(ptT3);
		Body bd4(pl4,_Y1*dHt,1);

		// draw
		Display disp(9); // color grey
		disp.draw(bd1);
		disp.draw(bd2);
		// draw on other side
		bd2.transformBy(-_X1*(dHw+dHt));
		disp.draw(bd2);
		//draw the leg
		disp.draw(bd3);
		//draw leg on other side
		CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
		cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
		bd3.transformBy(cs);
		disp.draw(bd3);
		//draw horizontal leg
		disp.draw(bd4);
		//draw leg on other side
		CoordSys cs1(ptT5, _X0, _Y0, _Z0); 
		cs1.setToRotation(180, _X0, ptT5-_X1*dHw/2);
		bd4.transformBy(cs1);
		disp.draw(bd4);
	}	
	else
	{
		double dhf1=dhf-dFw;
    		PLine pl4(_Y1);
		Point3d ptT5=ptT2+_X0*(dFw+dHt);
		Point3d ptT6=ptT5+_X1*dLegw;
		ptT5.vis(1);
		ptT6.vis(5);
		pl4.addVertex(ptT2);
		pl4.addVertex(ptT5);
		pl4.addVertex(ptT6);
		pl4.addVertex(ptT3);
		Body bd4(pl4,_Y1*dHt,1);

		PLine pl5(_X0);
		Point3d ptT7=ptT5-(vecUp*dhf1);
		Point3d ptT8=ptT7+_X1*dLegw;
		pl5.addVertex(ptT5);
		pl5.addVertex(ptT7);
		pl5.addVertex(ptT8);
		pl5.addVertex(ptT6);
		Body bd5(pl5,_X0*dHt,1);
	
		// draw
		Display disp(9); // color grey
		disp.draw(bd1);
		disp.draw(bd2);
		// draw on other side
		bd2.transformBy(-_X1*(dHw+dHt));
		disp.draw(bd2);
		//draw the leg
		disp.draw(bd3);
		//draw leg on other side
		CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
		cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
		bd3.transformBy(cs);
		disp.draw(bd3);
		//draw horizontal leg
		disp.draw(bd4);
		//draw leg on other side
		CoordSys cs1(ptT5, _X0, _Y0, _Z0); 
		cs1.setToRotation(180, _X0, ptT5-_X1*dHw/2);
		bd4.transformBy(cs1);
		disp.draw(bd4);
	
		//draw the vertcal leg behind de male beam
		disp.draw(bd5);
   		//draw the vertical leg behind the male bam on other side
		CoordSys cs2(ptT5, _X0, _Y0, _Z0); 
		cs2.setToRotation(180, vecUp, ptT5-_X1*dHw/2);
		bd5.transformBy(cs2);
		disp.draw(bd5);
	}
}
// dreaw vertical legs in behind site
_Pt0.vis();
reportMessage(T("\nHanger name: "+strHn ));

setCompareKey(strHn); // Hanger name
model(strHn);//Artikelnummer
dxaout(T("Hanger"),T("jiffy hanger ") + strHn);//Bezeichnung
material(T("pre-galvanised mild steel"));
// Hardware
Hardware( T("Bindings"), T("3.75x30mm sherardised square twist nails"), T("3.75x30mm sherardised square twist nails"), U(30), U(3.75),30,T( " Sabrefix nail"),T("Number of nails is the maximum alowed. Minimum 14"));




#End
#BeginThumbnail

#End
