#Version 7
#BeginDescription
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2007/Aug/03; Version: 1.2

Modify by: rh@hsb-cad.com; Date: 2006/May/25; Version: 1.1
Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Apr/18; Version: 1.01






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Units
U(1,"mm");

//Basics and properties
	double dHh,dHw,dHt;
	double dMw,dMh;
	//String strHanName (T("BH 2-210"));
	//String YesNo[] = {T("yes"),T("no")};
	//PropString prStrFlip (0,YesNo,T("Flip"),1);
	//String strError = T("\nHanger cannot be used!");
	//PropDouble prDoOffset ( 0, U(38), T("Offset"));
	double prDoOffset = U(0);
	//String sLR[] = { T("Left"), T("Right")};
	//PropString prStrSide ( 1, sLR, T("Side"));
	//PropDouble prDoMilling (1,U(1),T("Milling Offset"));
	double prDoMilling = U(0);
	String YesNo[] = {T("yes"),T("no")};
	PropString prStrWidth (0,YesNo,T("??????"),0);

// on Insert

if (_bOnInsert) 
{
	PrEntity ssE("\n"+T("??????????????"), Beam());
	Beam bms[0];
	if (ssE.go()) { // let the prompt class do its job, only one run
	bms= ssE.beamSet(); 
	Beam bm = (Beam)bms[0];
	_Beam.append(bm);
	}
	
//	if (bms.length() > 4)
//	{
//		reportMessage ("\n"+T("Maximum four male beams are allowed"));
//		eraseInstance();
//		return;
//	}

	Beam bm1 = getBeam("\n"+T("Select female beam"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	
	
	if (bms.length() > 1)
	{
		for(int i =1;i<bms.length();i++)
		{
		Beam bm = (Beam)bms[i];
		_Beam.append(bm);
		
		}
	}
  	return;
}//end on insert

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

Beam bmMales [0];

Beam bmFemale;

if (_Beam.length() == 2)
{
	bmMales.append(_Beam[0]);
	bmFemale = _Beam[1];
}
else if  (_Beam.length() == 3)
{
	bmMales.append(_Beam[0]);
	bmMales.append(_Beam[2]);
	bmFemale = _Beam[1];

}
else if(_Beam.length() == 4)
{
	bmMales.append(_Beam[0]);
	bmMales.append(_Beam[2]);
	bmMales.append(_Beam[3]);
	bmFemale = _Beam[1];
}
else if(_Beam.length() == 5)
{
	bmMales.append(_Beam[0]);
	bmMales.append(_Beam[2]);
	bmMales.append(_Beam[3]);
	bmMales.append(_Beam[4]);
	bmFemale = _Beam[1];
}
else if (_Beam.length() > 5)
    for (int i=0; i<_Beam.length();i++){
     if (i==1){	bmFemale = _Beam[1];
               }
      else{
          	bmMales.append(_Beam[i]);
      }
}


//Get male beam sizes
	//dMw = _Beam0.dD(_X1);
	//dMw = _Beam0.dW() + prDoOffset; 
	for(int i=0;i<bmMales.length();i++)
	dMw =dMw+ bmMales[i].dW();
	
	dMh = _Beam0.dD(_Y1);



double dFw = bmFemale.dD(_Z1);
Point3d ptArrCen [0];
Point3d pt_0;
Point3d pt_Corner,pt_Cen;
Point3d ptMiti;

if(_Beam.length() ==2)
{
	Line ln (_Beam[0].ptCen(),_Beam[0].vecX());
	pt_0 = ln.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
}
else{	
        _Beam[0].ptCen().vis();
        if(_X1.dotProduct(_Beam[2].ptCen()-_Beam[0].ptCen())  >= 0){
          pt_Corner = _Beam[0].ptCen()+0.5*_Beam[0].dD(_X1)*-_X1;
          pt_Cen = pt_Corner+0.5*dMw*_X1;
	      Line ln (pt_Cen,_Beam[0].vecX());
	      pt_0 = ln.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
         }
       else{
	       pt_Corner = _Beam[0].ptCen()+0.5*_Beam[0].dD(_X1)*_X1;
	       pt_Cen = pt_Corner+0.5*dMw*-_X1;
	       Line ln (pt_Cen,_Beam[0].vecX());
	       pt_0 = ln.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
       }
}

	
	ptMiti=pt_0-_X0*(dFw*0.5);


/*
if(_Beam.length() ==2)
{
	Line ln (_Beam[0].ptCen(),_Beam[0].vecX());
	pt_0 = ln.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	ptMiti=pt_0-_X0*(dFw*0.5);
}
else if(_Beam.length() ==3)
{
	ptArrCen.append(_Beam[0].ptCen());
	ptArrCen.append(_Beam[2].ptCen());
	ptMiti.setToAverage(ptArrCen);
	Line ln1(ptMiti,_Beam[0].vecX());
	ptMiti = ln1.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	ptMiti=ptMiti-_X0*(dFw*0.5);
}
else if(_Beam.length() ==4)
{
	ptArrCen.append(_Beam[0].ptCen());
	ptArrCen.append(_Beam[2].ptCen());
	ptArrCen.append(_Beam[3].ptCen());
	ptMiti.setToAverage(ptArrCen);
	Line ln1(ptMiti,_Beam[0].vecX());
	ptMiti = ln1.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	ptMiti=ptMiti-_X0*(dFw*0.5);
}
else if(_Beam.length() ==5)
{
	ptArrCen.append(_Beam[0].ptCen());
	ptArrCen.append(_Beam[2].ptCen());
	ptArrCen.append(_Beam[3].ptCen());
	ptArrCen.append(_Beam[4].ptCen());
	ptMiti.setToAverage(ptArrCen);
	Line ln1(ptMiti,_Beam[0].vecX());
	ptMiti = ln1.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	ptMiti=ptMiti-_X0*(dFw*0.5);
}
else if(_Beam.length() >5){
	 ptMiti = 
	
	
	
    for (int i=0; i<_Beam.length();i++){
	     if (i==1){ break;
          }
    	ptArrCen.append(_Beam[i].ptCen());
     }
	ptMiti.setToAverage(ptArrCen);
	Line ln1(ptMiti,_Beam[0].vecX());
	ptMiti = ln1.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	ptMiti=ptMiti-_X0*(dFw*0.5);
}
*/

_Pt0=ptMiti;
ptMiti.vis();

// stretch male
	Cut ct(_Pt0,_Z1);
	for(int i=0;i<bmMales.length();i++)
	bmMales[i].addTool(ct,TRUE);

//are perpendicular?
	if (abs(_X0.dotProduct(_X1)) >0.0001 || abs(_X0.dotProduct(_Z1))< 0.99999)
	{
		reportMessage("\n"+T("Beams must be perpendicular"));
		eraseInstance();
		return;
	}

//Get the element//Version: 1.1
Element el = _Beam0.element();

//Get the group
Group gr = el.elementGroup();

//Get Group Name
String strGrName = gr.name();

//Get Element Number
String strElName = el.number();

double dNoNails;




// define ´up´ direction
	Vector3d vecUp = _Y1; // plate will be placed on ´bottom´
	//if (prStrFlip != T("no"))
		//vecUp = -vecUp;
	//vecUp.vis(_Pt0, 3);

// get female beam size
	double dFh = _Beam1.dD(vecUp);
//	double dFw = _Beam1.dD(_X0);

_X0.vis(_Pt0);
_Y0.vis(_Pt0);
_Z0.vis(_Pt0);
_X1.vis(_Pt0,1);


	int flag =-1;

	double darrJoistW [] = {38,76,114,152};
	String strarrModel [0]; 
	String strNails;

//Create arrays
//Heights
	double darrHeights;//Selected heights
	double darrModel2208Heights =	180;
	double darrModel2210Heights = 	230;
	double darrModel2212Heights = 	280;
	double darrModel3208Heights = 	184;
	double darrModel3210Heights = 	230;
	double darrModel3212Heights = 	280;
	double darrModel4208Heights = 	184;
	double darrModel4210Heights = 	230;
	double darrModel4212Heights =  286;

//Widths
	double darrWidths;//Selected widths
	double darrModel2208Widths =	80;
	double darrModel2210Widths = 	80;
	double darrModel2212Widths = 	80;
	double darrModel3208Widths = 	120;
	double darrModel3210Widths =	120;
	double darrModel3212Widths = 	120;
	double darrModel4208Widths = 	158;
	double darrModel4210Widths = 	158;
	double darrModel4212Widths = 	158;

//Thickness
	double darrThickness;//Selected widths
	double darrModel2208Thickness= 2.3;
	double darrModel2210Thickness= 2.3;
	double darrModel2212Thickness= 2.3;
	double darrModel3208Thickness= 2.3;
	double darrModel3210Thickness= 2.3;
	double darrModel3212Thickness= 2.3;
	double darrModel4208Thickness= 3.2;
	double darrModel4210Thickness= 3.2;
	double darrModel4212Thickness= 3.2;

//Depth
double dHd =U(50);
//Leg
double dHl = U(30);

for ( int i = 0; i < darrJoistW.length(); i++)
	{
		if ( abs(dMw-darrJoistW[i])<=0.01)
		{
			flag = i;
			break;
		}
	}

//	if ( flag == -1 )
//	{
//		reportMessage ("\n"+T("Male beam width is not appropiate"));
		//eraseInstance();
//		return;
//	}


	
String strName;
//Assign apropiate hanger

if ( flag == 0){
   darrWidths=dMw+U(4);
}
else{
	darrWidths=dMw+U(6);
}

if (dMw < 152){
	darrThickness=U(2.3);
	}
else{
	darrThickness=U(3.2);
}
/*		
String StNo;
	if ( dMw <= 76 )//Joist 76mm
		{
		strarrModel.append("180");
		strarrModel.append("230");
		strarrModel.append("280");
		
		PropString prstrModel (2,strarrModel,T("??"));
		if (prstrModel == "180")
			{
			darrHeights=180;
			StNo ="208";
			strNails = "ZN-65";
			dNoNails = 16;
			}
		if (prstrModel == "230")
			{
			darrHeights=230;
			StNo ="210";
			strNails = "ZN-65";
			dNoNails =16;
			}
		if (prstrModel == "280")
			{
			darrHeights=280;
			StNo ="212";
			strNails = "ZN-65";
			dNoNails = 18;
			}
		}

	else if ( dMw <= 114) //Joist 114mm
	{
		strarrModel.append("184");
		strarrModel.append("230");
		strarrModel.append("280");
					
		PropString prstrModel (2,strarrModel,T("??"));
		if (prstrModel == "184")
			{
			darrHeights=184;
			StNo ="208";
			strNails = "ZN-90";
			dNoNails = 20;
			}
		if (prstrModel == "230")
			{
			darrHeights=230;
			StNo ="210";
			strNails = "ZN-90";
			dNoNails = 20;
			}
		if (prstrModel == "280")
			{			
			darrHeights=280;
			StNo ="212";
			strNails = "ZN-90";
			dNoNails = 22;
			}
	}

	else if ( dMw > 114) //Joist 154mm
	{
		strarrModel.append("180");
		strarrModel.append("230");
		strarrModel.append("286");
		
		
		PropString prstrModel (2,strarrModel,T("??"));
		if (prstrModel == "180")
			{			
			darrHeights=180;
			StNo ="208";
			strNails = "ZN-90";
			dNoNails = 20;
			}
		if (prstrModel == "230")
			{	
			darrHeights=230;
			StNo ="210";
			strNails = "ZN-90";
			dNoNails = 20;
			}
		if (prstrModel == "286")
			{		
			darrHeights=286;
			StNo ="212";
			strNails = "ZN-90";
			dNoNails = 22;
			}
	}
*/
	dHh = _Beam[0].dD(vecUp);
	dHw = U(darrWidths);
	dHt = U(darrThickness);
	int BeamN =  _Beam.length() - 1;
	//strName = "BH" + BeamN + "-" + StNo + "(?????"+ dMw + ")";
     strName = "?????"+ dMw ;


	//double dValue;
	//if ( prStrSide == "Left") dValue = -prDoOffset/2;
	//if ( prStrSide == "Right") dValue = prDoOffset/2;
			
	Point3d pt = ptMiti-vecUp*dMh*0.5-_X0*dHt;
	//pt = pt + _Beam1.vecX() * dValue;
	//pt.vis(1);

// draw bottom plate
	PLine pl1(-vecUp);
	pl1.addVertex(pt+vecUp*prDoMilling+_X1*((dHw*0.5)+dHt));
	pl1.addVertex(pt+vecUp*prDoMilling+_X1*((dHw*0.5)+dHt)-_X0*dHd);
	pl1.addVertex(pt+vecUp*prDoMilling-_X1*((dHw*0.5)+dHt)-_X0*dHd);
	pl1.addVertex(pt+vecUp*prDoMilling-_X1*((dHw*0.5)+dHt));
	Body bd1(pl1, -vecUp*dHt, 1);

House hsMilling (pt, -_X0,_Y0,vecUp,dHd,dHw,prDoMilling,1,0,1,0,_kNotRound);//Version: 1.1
_Beam0.addTool(hsMilling);//Version: 1.1



// calculate lateral plates
	pt = pt+ _X1*dHw*0.5;
	pt.vis(2);
	PLine pl2(_X1);
	pl2.addVertex(pt+vecUp*prDoMilling);
	pl2.addVertex(pt+vecUp*prDoMilling+vecUp*dHh*.9);
	pl2.addVertex(pt+vecUp*prDoMilling+vecUp*dHh*.9-_X0*dHd);
	pl2.addVertex(pt+vecUp*prDoMilling-_X0*dHd);
	Body bd2(pl2, _X1*dHt, 1);

//Drills for plates 
	for(int i = 0; i<3;i++)
	{	
		Point3d ptDrill = pt+vecUp*(U(35)+prDoMilling) -_X0*U(35)+vecUp*U(65*i);
//     Point3d ptDrill = pt+vecUp*(U(35)+prDoMilling) -_X0*U(35)+vecUp*U(65*i)-U(0.5)*_X1;
//		Point3d ptDrillOut = ptDrill+(dHt+U(1))*_X1;
//		ptDrill.vis();
//		ptDrillOut.vis();
//		Drill dDrNails (ptDrill,ptDrillOut,U(1.75));
		Drill dDrNails (ptDrill,_X1,dHt+1,U(1.75));
		bd2.addTool(dDrNails);
	}

//calculate lateral legs
	PLine pl3(_X0);
	pl3.addVertex(pt+vecUp*(U(5)+prDoMilling));
	pl3.addVertex(pt+vecUp*(dHh+prDoMilling));
	pl3.addVertex(pt+_X1*dHt+vecUp*(dHh+prDoMilling)+_X1*dHl);
	pl3.addVertex(pt+_X1*dHt+vecUp*(U(5)+prDoMilling)+_X1*dHl);
	Body bd3(pl3,_X0*dHt,1);
	//Body bd3(pl3,_XU*dHt,1);
	
	PLine pl4(_X0);
	pl4.addVertex(pt+vecUp*(U(5)+prDoMilling)-_X1*dHw);
	pl4.addVertex(pt-_X1*dHw+vecUp*(dHh+prDoMilling));
	pl4.addVertex(pt-_X1*(dHw+dHt)+vecUp*(dHh+prDoMilling)-_X1*dHl);
	pl4.addVertex(pt+vecUp*(U(5)+prDoMilling)-_X1*(dHw+dHt)-_X1*dHl);
	Body bd4(pl4,_X0*dHt,1);

//Drills for lateral legs
	for (int i = 1; i<7;i++)
	{
		Point3d ptDrill = pt+vecUp*prDoMilling+_X1*U(20)+vecUp*U(40)*i;
		Drill dDrNails (ptDrill, _X0,dHt+1,U(1.75));
		bd3.addTool(dDrNails);
	}
	
	for (int i = 1; i<7;i++)
	{
		Point3d ptDrill = pt+vecUp*prDoMilling-_X1*dHw -_X1*U(20)+vecUp*U(40)*i;
		Drill dDrNails (ptDrill,_X0,dHt+1,U(1.75));
		bd4.addTool(dDrNails);
	}

// draw
	Display disp(9); // color grey
	disp.draw(bd1);
	disp.draw(bd2);
	// draw on other side
	bd2.transformBy(-_X1*(dHw+dHt));
	disp.draw(bd2);
	disp.draw(bd3);
	disp.draw(bd4);
	
	if (prStrWidth !=T("no")){
	disp.textHeight(30);
	Point3d ptDisp2 = pt -_X0*dHd - bmMales[0].dW()*_X1;
    disp.draw(strName,ptDisp2,-_X0,-_Y0,1,1);
    }

/////////////
setCompareKey(strName); // Hanger name
model (strName); //Article number
dxaout("HANGER", T(strName));  //Designation
material(T("Pre-Galvanised Mild Steel"));
// Hardware
//Nails
Hardware hNails (strNails,strName,strGrName,0,0,dNoNails,0 ,0);


//////Nails
//Hardware name (String name of Nail, String name of MetalPart, String name of Floor/Roof Element, double vacant, double vacant, int number of Nail, String vacant, String vacant);  
//Eg, Hardware name (String ZN-65, String BH2-208, String Floor9, double -, double -, int 32, String -, String -);  
//Eg, Hardware name (String ZN-65, String BH2-212, String Floor9, double -, double -, int 18, String -, String -);

//Hardware
Hardware hMetal (strName, strNails, strGrName, 0,0,0,0,0);
///////Hardware
//Hardware name (String name of MetalPart, String name of nail, String name of Floor/Roof Element, double vacant, double vacant, int number of MetalPart, String vacant, String vacant);  
//Eg, Hardware name (String BH2-208, String ZN-65, String Floor9, double -, double -, int 2, String vacant, String vacant);  
//Eg, Hardware name (String BH2-212, String ZN-65, String Floor9, double -, double -, int 1, String vacant, String vacant);  


//export to dxa if linked to element
	//Element el;
	//el = _Beam1.element();
	if (el.bIsValid()){
	
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", strName);
		mapSub.setInt("Qty", 1);
		mapSub.setDouble("Width", 0);
		mapSub.setDouble("Length", 0);
		mapSub.setDouble("Height", 0);				
		mapSub.setString("Mat", "");
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");					
		mapSub.setString("Type", "BMF" + 0);						
		_Map.setMap("TSLBOM", mapSub);
	}

String strLayer = _Beam1.name("layer");

assignToLayer(strLayer );


#End
#BeginThumbnail




#End
