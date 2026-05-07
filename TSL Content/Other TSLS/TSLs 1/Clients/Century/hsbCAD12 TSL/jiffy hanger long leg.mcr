#Version 7
#BeginDescription

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1, "mm");
Vector3d vecUp; 

// props
String YesNo[]={T("yes"),T("no")};
PropString prStrFlip (0,YesNo,T("Flip"),1);

String strError = T("\nHanger cannot be used!");

// stretch male
Cut ct(_Pt0,_Z1);
_Beam0.addTool(ct,TRUE);

// perpendicular?
if (abs(_X0.dotProduct(_Z1)) != 1)
{
	reportMessage(T("\nBeams must be perpendicular"));
	return;
}

// get male beam size
double dMw = _Beam0.dD(_X1);
double dMh = _Beam0.dD(_Y1);

// get female beam size
double dFw = _Beam1.dD(_X0);
double dFh = _Beam1.dD(vecUp);

// define ´up´ direction
vecUp= _Y1; // plate will be placed on ´bottom´
if (prStrFlip != T("no"))
	vecUp = -vecUp;

// check if hanger allowed
// create arrays
double arW[] = { 35, 44, 50, 63, 75, 88, 94 };//Male beam width
double arH[] = { 200, 200, 200, 175 , 175 , 175 , 175 };//Male beam height

int iIndex = -1;
for (int i=0; i < arW.length(); i++)
{
	if (abs(dMw-U(arW[i])) < 0.0001 && abs(dMh-U(arH[i])) < 0.0001 )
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
double arHw[] = { 38, 44, 50, 63, 75, 88, 100 };		//width of hanger
double arHh[] = { 481, 478, 475, 469, 463, 456, 450 };			//height of hanger
double arHCh[] = { 191, 188, 185, 179, 173, 166, 160 };			//cord height of hanger
String strHn = "SABJHLL-" + arHw[iIndex];				//model of hanger
PropString prStrHangerName (10,strHn, T("Model"));
prStrHangerName.setReadOnly(TRUE);


// hanger dimensions
double dHw = U(arHw[iIndex]); //width of hanger
double dHh = U(arHh[iIndex]); //height of hanger
double dHCh = U(arHCh[iIndex]); //cord height
double dHt = U(1.2); // sheet thickness
double dLegW=U(50); // Leg's total width

// draw bottom plate
double dHb = U(50); // Hanger´s bearing
double dC = U(.3); // Size of corner on bottom plate
Point3d pt = _Pt0-vecUp*dMh*0.5-_X0*dHt;

PLine pl1(-vecUp);
pl1.addVertex(pt+_X1*dHw*0.5);
pl1.addVertex(pt+_X1*dHw*0.5-_X0*(dHb*(1-dC)));
pl1.addVertex(pt+_X1*(dHw*0.5-dHb*dC)-_X0*(dHb-dHt));
pl1.addVertex(pt-_X1*(dHw*0.5-dHb*dC)-_X0*(dHb-dHt));
pl1.addVertex(pt-_X1*dHw*0.5-_X0*(dHb*(1-dC)));
pl1.addVertex(pt-_X1*dHw*0.5);
Body bd1(pl1, -vecUp*dHt, 1);
Point3d ptTm = pt;

// calculate lateral plates
double dLpH1 = dHCh *.8; // cut point
pt += _X1*dHw*0.5;

PLine pl2(_X1);
pl2.addVertex(pt+vecUp*(dHCh-dHt));
pl2.addVertex(pt);
pl2.addVertex(pt-_X0*((dHb*(1-dC))));
pl2.addVertex(pt-_X0*((dHb*(1-dC)))+vecUp*dLpH1);
Body bd2(pl2, _X1*dHt, 1);

//calculate legs
PLine pl3(-_X0);
pt += -_X1*dHw;
pl3.addVertex(pt);
pl3.addVertex(pt-_X1*dLegW*0.23*0.5);
pl3.addVertex(pt-_X1*dLegW*0.23+vecUp*dLegW*0.23*0.5);
pl3.addVertex(pt-_X1*dLegW*0.23+vecUp*dHh*0.21);
pl3.addVertex(pt-_X1*dLegW*0.77+vecUp*dHh*0.3);


//bending legs
//calc insertion point
Vector3d vecFCen = (_Beam1.ptCen()-_Pt0); // Points from _Pt0 to center of female beam
double dDist = vecFCen.dotProduct(_Y1); 

// calc distance of join between beams
double dTotal;
if (prStrFlip != T("no"))
	dTotal = -dDist+dMh*.5+dFh*.5; // Total distance of join between beams
else
	dTotal = dDist+dMh*.5+dFh*.5; // Total distance of join between beams

if(dTotal-dHCh<0.001) // when hangers 
{
	reportMessage (T("\Hanger cannot be used!")); 
	return
}
	
int iFlag=-1;
PLine pl4(vecUp);
PLine pl5(_X0);
if (dHh-dTotal > 0.0001) //checking if it´s necesary to bend (first bend)
{	//Bending is necesary					
	pl3.addVertex(pt-_X1*dLegW*0.77+vecUp*(dTotal+dHt));
	pl3.addVertex(pt+vecUp*(dTotal+dHt));
	
	if(dFw-abs(dHh-dTotal) < 0.0001) // checking if second bend is necesary
	{ // second bend is necesary
		pl4.addVertex(pt-_X1*dLegW*0.77+vecUp*dTotal);
		pl4.addVertex(pt-_X1*dLegW*0.77+vecUp*dTotal+_X0*(dFw+dHt*2));			
		pl4.addVertex(pt+vecUp*dTotal+_X0*(dFw+dHt*2));
		pl4.addVertex(pt+vecUp*dTotal);		
		pl5.addVertex(pt-_X1*dLegW*0.77+vecUp*dTotal+_X0*(dFw+dHt));			
		pl5.addVertex(pt-_X1*dLegW*0.77+vecUp*(dTotal-(dHh-dTotal-dFw))+_X0*(dFw+dHt));
		pl5.addVertex(pt+vecUp*(dTotal-(dHh-dTotal-dFw))+_X0*(dFw+dHt));
		pl5.addVertex(pt+vecUp*dTotal+_X0*(dFw+dHt));
		iFlag=1;
	}
	else
	{// second bend is not necesary
		double dBend = dHh-dTotal;
		pl4.addVertex(pt-_X1*dLegW*0.77+vecUp*dTotal);
		pl4.addVertex(pt-_X1*dLegW*0.77+vecUp*dTotal+_X0*dBend);	
		pl4.addVertex(pt+vecUp*dTotal+_X0*dBend);
		pl4.addVertex(pt+vecUp*dTotal);			
		iFlag=2;		
	}
}
else //Not necesary to bend
{
	pl3.addVertex(pt-_X1*dLegW*0.77+vecUp*(dHh));
	pl3.addVertex(pt+vecUp*(dHh));
	
}
Body bd3(pl3,_X0*dHt,1);

// draw
Display disp(9); // color grey
disp.color(9);
disp.draw(bd1); // draws base of hanger
disp.draw(bd2); // draws one lateral plate of core
bd2.transformBy(-_X1*(dHw+dHt));
disp.draw(bd2);// draw paralell plate of core
disp.color(8);

//drawing of first leg
disp.draw(bd3); // leg on front 
CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
bd3.transformBy(cs);//draw paralell leg on front
disp.draw(bd3);
if(iFlag==1)//when 2 bends are necesary
{
	Body bd4(pl4,vecUp*dHt,1);
	disp.draw(bd4); // leg on first bend
	cs.setToRotation(180, _X0,_Pt0+vecUp*(dFh*.5-abs(dDist)+dHt/2));
	bd4.transformBy(cs);
	disp.draw(bd4); // paralell leg on first bend
	Body bd5(pl5,_X0*dHt,1); // leg on second bend
	disp.draw(bd5);
	cs.setToRotation(180, vecUp,_Pt0+_X0*(dFw+dHt*.5));
	bd5.transformBy(cs);// leg on second bend
	disp.draw(bd5);	// paralell leg on second bend
}
	
if(iFlag==2)//when only 1 bend is necesary
{
	Body bd4(pl4,vecUp*dHt,1);
	disp.draw(bd4); // leg on first bend
	cs.setToRotation(180, _X0,_Pt0+vecUp*(dFh*.5-abs(dDist)+dHt/2));
	bd4.transformBy(cs);
	disp.draw(bd4); // paralell leg on first bend
}


setCompareKey(strHn); // hanger name
model(strHn);//Article number
dxaout(T("HANGER"), T("Jiffi Hanger Long Leg "));//Designation
material(T("pre-galvanised mild steel"));
// Hardware
Hardware (T("Bindings"),T("3.75x30mm sherardised square twist nails"), T("3.75x30mm sherardised square twist nails"), U(30), U(3.75), 30, T("Sabrefix nail"),T( "Number of nails is the maximum alowed. Minimum is 14"));
#End
#BeginThumbnail

#End
