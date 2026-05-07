#Version 7
#BeginDescription
//Created: sr@hsb-cad.com
//04/08/06
//vs 1.0

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//Created: sr@hsb-cad.com
//04/08/06
//vs 1.0

U(1,"mm");

//Basics and properties
double dMw,dMh;
String strError = ("\n"+T("Hanger cannot be used!"));

String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (0,strYesNo, T("Display Model"), 0);
int bDisplay  = strDisplay == T("Yes");

// stretch male
	Cut ct(_Pt0,_Z1);
	_Beam0.addTool(ct,TRUE);

	double dA1 = _X0.angleTo(_X1);
	
//	_X0.vis(_Pt0,1);
//	_X1.vis(_Pt0,2);

	if( abs(dA1- 135)>0.001)
	{
		reportMessage("\n"+T("Beams must be in 45 degrees"));
	//	eraseInstance();
	//	return;
	}


//Get male beam sizes
	dMw = _Beam0.dD(_X1);
	dMh = _Beam0.dD(_Y1);
	
	if(dMh!=184 && dMh!=235)
	{
		reportMessage(strError );
		eraseInstance();
		return;
	}

	
	
	
	String strHanName ;
	if(dMh ==184)
		strHanName= ("JHS  208 L-R ");
	if(dMh ==235)
		strHanName= ("JHS  208 L-R ");



// define ´up´ direction
	Vector3d vecUp = _Y1; // plate will be placed on ´bottom´
//	vecUp.vis(_Pt0, 3);

// get female beam size
	double dFh = _Beam1.dD(vecUp);
	double dFw = _Beam1.dD(_X0);

// create arrays
	//double arW[] = { 35, 44, 47, 63, 70, 94 };
	double dBmW = U(38);//Male beam size

// control the width of MaleBeam
	int iIndex = -1;
	if (abs(dMw-U(dBmW)) < 0.0001)
	{
		iIndex = 0;
		
	}

	if (iIndex == -1)
	{
		reportMessage(strError);
		eraseInstance();
		return;
	}

// hanger dimensions
	double dHw1 = U(40); 	//width1
	double dHw2 = U(60.5); 	//width2
	double dHh1 = U(175); 	//height1
	double dHh2 = U(180); 	//height2
	double dHd1 = U(50);  	// depth1
	double dHd2 = U(94.5);  	// depth2  136
	double dHl1 = U(70);		//leg1
	double dHl2 = U(35.5);	//leg2
	double dHt = U(1.6); 	// sheet thickness

	Point3d pt = _Pt0-vecUp*dMh*0.5+_X1*dHw2*.5 -_X0*U(2.3);
//	pt.vis(1);

// shoe cord heigh validation
	Point3d ptFBase = _Beam1.ptCen()-vecUp*dFh*.5-_X0*dFw*.5; //reference point from bottomof female beam
	Point3d ptUp = pt+vecUp*dHh1;//reference point from top of hanger cord height
	Point3d ptFUp = _Beam1.ptCen()+vecUp*dFh*0.5-_X0*dFw*0.5;//reference point of female beam
	Line ln (ptUp, vecUp);
	ptFUp = ln.closestPointTo(ptFUp);
	ptFBase = ln.closestPointTo(ptFBase);

	if (vecUp.dotProduct(ptUp-ptFUp)>0.001|| vecUp.dotProduct(pt-ptFBase)<0.0001)
	{
		reportMessage ("\n Hanger doesn't fit here");
	//	eraseInstance();
	//	return;
	}

//	_X0.vis(_Pt0);
//	_Y0.vis(_Pt0);
//	_Z0.vis(_Pt0);

Point3d ptMaleL;
Point3d ptMaleR;
Point3d ptInt;
Point3d ptExt;
Vector3d vecBottOrientation;

ptMaleL=_Beam0.ptCen()+_Y0*(dMw*.5);
ptMaleR=_Beam0.ptCen()-_Y0*(dMw*.5);
//ptMaleL.vis(1);
//ptMaleR.vis(2);

Point3d ptReference1=_L1.closestPointTo(ptMaleL);
//ptReference1.vis(0);

Point3d ptReference2=_L1.closestPointTo(ptMaleR);
//ptReference2.vis(0);

Vector3d vecAux1(ptReference1-ptMaleL);
Vector3d vecAux2(ptReference2-ptMaleR);

if(vecAux1.length()<vecAux2.length())
{
	ptInt=ptMaleL;
	ptExt=ptMaleR;
	vecBottOrientation=(ptMaleR-ptMaleL);
}

if(vecAux2.length()<vecAux1.length())
{
	ptInt=ptMaleR;
	ptExt=ptMaleL;
	vecBottOrientation=(ptMaleL-ptMaleR);
}

vecBottOrientation.normalize();

// calculate lateral plates
	PLine pl2(_Y0);
	// draw bottom plate
	
	Point3d pnt1=pt;//-vecBottOrientation*dHt;
//	pnt1.vis(3);
	Point3d pnt2= pt+vecBottOrientation*((dHw1-U(.5))+(dHt*2) );
	
	Point3d pnt3=pnt1-_X0*dHd1;
	Point3d pnt4=pnt2-_X0*dHd1;
	//pnt2.vis(3);
	//pnt3.vis(3);
	//pnt4.vis(3);


	PLine pl1(_Z0);
	pl1.addVertex(pnt1);
	pl1.addVertex(pnt3);
	pl1.addVertex(pnt4);
	pl1.addVertex(pnt2);
	Body bd1(pl1, -_Z0*dHt, 1);

	
	//male beam lateral plate accute angle
	pl2.addVertex(pt);
	pl2.addVertex(pt+vecUp*dHh2);
	pl2.addVertex(pt+vecUp*dHh2-_X0*dHd1);
	pl2.addVertex(pt-_X0*dHd1);
	Body bd2(pl2, _Y0*dHt, 1);

	Point3d ptA = pt - _X1*dHw2+_X0*2.3;
	PLine pl3 (_Y0);
	pl3.addVertex(ptA);
	pl3.addVertex(ptA-_X0*dHd2);
	pl3.addVertex(ptA-_X0*dHd2+vecUp*dHh2);
	pl3.addVertex(ptA+vecUp*dHh2);
	Body bd3(pl3,-_Y0*dHt,1);

	//Drills for hanger 
	for(int i = 0; i<3;i++)
	{	
		Point3d ptDrill = pt+_Z0*U(30) -_X0*dHd1*.85+_Z0*U(70*i);
		Drill dDrNails (ptDrill, _Y0,dHt+1,U(3.3));
		bd2.addTool(dDrNails);
	}

	for(int i = 0; i<3;i++)
	{	
		Point3d ptDrill = pt-_X1*dHw2+_Z0*U(30) -_X0*dHd2*.85+_Z0*U(70*i);
		Drill dDrNails (ptDrill,- _Y0,dHt+1,U(3.3));
		bd3.addTool(dDrNails);
	}

//calculate lateral legs
	PLine pl4(-_Z1);
	pl4.addVertex(pt);
	pl4.addVertex(pt+vecUp*dHh1);
	pl4.addVertex(pt+vecUp*dHh1+_X1*dHl1);
	pl4.addVertex(pt+_X1*dHl1);
	Body bd4(pl4,_Z1*dHt,1);

	ptA = ptA-_X0*2.3;
	PLine pl5(-_Z1);
	pl5.addVertex(ptA);
	pl5.addVertex(ptA+vecUp*dHh1);
	pl5.addVertex(ptA+vecUp*dHh1-_X1*dHl2);
	pl5.addVertex(ptA-_X1*dHl2);
	Body bd5(pl5,_Z1*dHt,1);

	//Drills for lateral legs
	for (int i = 1; i<7;i++)
		{
			Point3d ptDrill = pt -_X1*(dHw2+(dHl2*.5))+_Z0*U(32*i);
			Drill dDrNails (ptDrill, _Z1,dHt+1,U(3.3));
			bd5.addTool(dDrNails);
		}

	for(int i = 1; i<7;i++)
	{
		Point3d ptDrill = pt +_X1*dHl1*.8+_Z0*U(32*i);
	//	ptDrill.vis(3);
		Drill dDrNails (ptDrill, _Z1,dHt+1,U(3.3));
		bd4.addTool(dDrNails);
	}
	
// draw
	Display disp(9); // color grey
	disp.draw(bd1);
	disp.draw(bd2);
	disp.draw(bd3);
	disp.draw(bd4);
	disp.draw(bd5);
	
disp.textHeight(20); // specify textHeight
if (bDisplay)
	disp.draw(strHanName, _Pt0+_ZW*U(200),_Y1 , _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1


/////////////
	setCompareKey(strHanName); // Hanger name
	model (strHanName); //Article number
	dxaout("HANGER", T("JHS"));  //Designation
	material(T("Pre-Galvanised Mild Steel"));
// Hardware
	Hardware h1( T("Nails"), T("3.3fmm"), T("ZN65"), 0, 3.3, 16,  T("Number of Nails allowed"));

#End
#BeginThumbnail

#End
