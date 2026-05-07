#Version 7
#BeginDescription
Modify by: rh@hsb-cad.com; Date: 2007/Jun/8; Version: 1.5

Modify by: rh@hsb-cad.com; Date: 2007/Mar/14; Version: 1.4
Modify by: rh@hsb-cad.com; Date: 2006/Jul/25; Version: 1.3
Modify by: rh@hsb-cad.com; Date: 2006/Jul/11; Version: 1.2
Modify by: rh@hsb-cad.com; Date: 2006/May/25; Version: 1.1
Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Apr/18; Version: 1.01











#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
//Units
U(1,"mm");

//Basics and properties
PropDouble dOffset (0, U(0), T("Offset:"));
String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (0,strYesNo, T("Display Model"), 0);
int bDisplay  = strDisplay == T("Yes");
PropDouble prDoMilling (1,U(0),T("Milling Offset"));
String strDispHang[]= {T("Hanger"), T("Sign")};
PropString strDisp (1,strDispHang, T("Display Hanger or Sing: "), 0);
int bHang = strDisp == T("Hanger");

double dHh; //Hanger height
double dHw;//Hanger width
String strarrJoistW [] = {"76mm", "114mm","152mm"};
double darrJoistW [] = { 76,114,152};
int iIndex=-1;
String strarrModel [0];//Model
int flag =-1;
double dMw;
double dMw0;
double dMw1;
double dMh;
double dMh1;
double dFh;
double dHt=U(0);
double dHd =U(50);//Depth
double dHl = U(30);//Leg
double dOff = dOffset;
String strNails;
double dNails;

//Create arrays
//Heights
double darrHeights[0];//Selected heights
double darrModel76Heights []=	{184, 235, 286};
double darrModel114Heights []=	{184, 236, 286};
double darrModel152Heights []= 	{184, 235, 286};
//Widths
double darrWidths[0];//Selected widths
double darrModel76Widths []=	{76, 76, 76};
double darrModel114Widths []=	{114, 114, 114};
double darrModel152Widths []= 	{152, 152, 152};
//Thickness
double darrThickness[0];//Selected thickness
double darrModel76Thickness []=	{2.3,2.3,2.3};
double darrModel114Thickness []=	{2.3,2.3,2.3};
double darrModel152Thickness []= 	{3.2,3.2,3.2};

//Heights
double darrHangerHeights[0];//Selected heights
double darrModel76HangerHeights []=	{180, 230, 280};
double darrModel114HangerHeights []=	{186, 237, 288};
double darrModel152HangerHeights []= 	{187, 238, 289};

//Widths
double darrHangerWidths[0];//Selected widths
double darrModel76HangerWidths []=	{80, 80, 80};
double darrModel114HangerWidths []=	{120, 120, 120};
double darrModel152HangerWidths []= 	{158, 158, 158};

//Number of Nails
double darrHangerNails[0];//nails
double darrModel76HangerNails []=	{16, 16, 18};
double darrModel114HangerNails []=	{20, 20, 22};
double darrModel152HangerNails []= {20, 20, 22};

// on Insert
if (_bOnInsert) 
{
	PrEntity ssE("\n"+T("Select two to four male Beams"), Beam());
	Beam bms[0];
	if (ssE.go()) { // let the prompt class do its job, only one run
	bms= ssE.beamSet(); 
	Beam bm = (Beam)bms[0];
	_Beam.append(bm);
	}

	if (bms.length() > 4)
	{
		reportMessage ("\n"+T("Maximum four male beams are allowed"));
		eraseInstance();
		return;
	}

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

double dFw = bmFemale.dD(_Z1);
Point3d ptArrCen [0];
Point3d pt_0;
Point3d ptMiti;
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
	
_Pt0=ptMiti;
ptMiti.vis();
_Pt0=_Pt0-_X0*dOff;

// stretch male
	Cut ct(_Pt0,_Z1);
	for(int i=0;i<bmMales.length();i++)
	bmMales[i].addTool(ct,TRUE);
	
if(!_X0.isPerpendicularTo(_X1))//Verify perpendicularity
{
	reportMessage ("\n"+T("Beams must be perpendicular"));
	eraseInstance();
	return;
}

//Get male beam sizes
	for(int i=0;i<bmMales.length();i++)
		dMw =dMw+ bmMales[i].dW();//width
	
	dMh = _Beam0.dD(_Y1);//height

for(int i=0;i<bmMales.length()-1;i++)
{
	double dMhAux1= bmMales[i].dD(_Y1);
	double dMhAux2= bmMales[i+1].dD(_Y1);
	if (abs(dMhAux1-dMhAux2)>U(0.1))
	{
		eraseInstance();
		return;
	}
}

dFh = bmFemale.dD(_Y1);

for ( int i = 0; i < darrJoistW.length(); i++)
{
	if ( abs(dMw-U(darrJoistW[i]))<=0.01)
	{
		flag = i;
		break;
	}
}

if ( flag == -1 )
{
	reportMessage ("\n"+T("Male beam width is not appropiate"));
	eraseInstance();
	return;
}

//Assign apropiate hanger
int iModelIndex=-1;

if ( flag == 0) //Joist 76mm
{
	strarrModel.append("BH2-208");
	strarrModel.append("BH2-210");
	strarrModel.append("BH2-212");
	
	for ( int i = 0; i < darrModel76Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel76Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 )
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	for( int i=0; i < darrModel76Heights.length(); i++)
	{	
		//PropDouble
		darrHeights.append(darrModel76HangerHeights[i]);
		darrWidths.append(darrModel76HangerWidths[i]);
		darrThickness.append(darrModel76Thickness[i]);
		darrHangerNails.append(darrModel76HangerNails[i]);
	}
	strNails = "ZN-65";
}

if ( flag == 1) //Joist 114mm
{
	strarrModel.append("BH3-208");
	strarrModel.append("BH3-210");
	strarrModel.append("BH3-212");
	
	for ( int i = 0; i < darrModel114Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel114Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 )
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}
	
	for( int i=0; i < darrModel114Heights.length(); i++)
	{
		darrHeights.append(darrModel114HangerHeights[i]);
		darrWidths.append(darrModel114HangerWidths[i]);
		darrThickness.append(darrModel114Thickness[i]);
		darrHangerNails.append(darrModel114HangerNails[i]);
	}
	strNails = "ZN-90";
}

if ( flag == 2) //Joist 152mm
{
	strarrModel.append("BH4-208");
	strarrModel.append("BH4-210");
	strarrModel.append("BH4-212");
	
	for ( int i = 0; i < darrModel152Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel152Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 )
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	for( int i=0; i < darrModel152Heights.length(); i++)
	{
		darrHeights.append(darrModel152HangerHeights[i]);
		darrWidths.append(darrModel152HangerWidths[i]);
		darrThickness.append(darrModel152Thickness[i]);
		darrHangerNails.append(darrModel152HangerNails[i]);
	}
	strNails = "ZN-90";
}

//Propierty model
PropString prstrModel (2, strarrModel[iModelIndex], T("Model"));
prstrModel.set(strarrModel[iModelIndex]);
prstrModel.setReadOnly(TRUE);

dNails = darrHangerNails[iModelIndex];
dHh = U(darrHeights[iModelIndex]);
dHw = U(darrWidths[iModelIndex]);
dHt = U(darrThickness[iModelIndex]);

//calculate the distance of hanger in female beam
Point3d ptFc= bmFemale.ptCen();
Vector3d vecFd  = (ptFc-_Pt0);

double dDp = vecFd.dotProduct(_Y1);
double dDHp = dDp + dFh*.5;
Point3d ptUp=_Pt0+_Y1*dDHp;
ptUp.vis(2);

Point3d ptBase = ptUp-_Y1*dMh-_X0*dHt;
ptBase.vis(2);

Point3d ptVal = _Pt0+_Y1*dMh*0.5;
ptVal.vis();

if (abs((_Pt0-ptUp).length()-(_Pt0-ptVal).length())>2)
{
	reportMessage ("\n"+T("Male beam heights is not appropiate"));
	eraseInstance();
	return;
}

// draw bottom plate
	PLine pl1(-_Y1);
	pl1.addVertex(ptBase +_Y1*prDoMilling+_X1*((dHw*0.5)+dHt));
	pl1.addVertex(ptBase +_Y1*prDoMilling+_X1*((dHw*0.5)+dHt)-_X0*dHd);
	pl1.addVertex(ptBase +_Y1*prDoMilling-_X1*((dHw*0.5)+dHt)-_X0*dHd);
	pl1.addVertex(ptBase +_Y1*prDoMilling-_X1*((dHw*0.5)+dHt));
	Body bd1(pl1, -_Y1*dHt, 1);

if (prstrModel == "BH2-208" || prstrModel == "BH2-210" || prstrModel == "BH2-212" )
{
	for(int i=0;i<_Beam.length();i++)
	{
	House hsMilling (ptBase +_X0*dHt, -_X0,_Y0,_Y1,dHd+dHt,dHw,prDoMilling,1,0,1,0,_kNotRound);//Version: 1.1
	_Beam[i].addTool(hsMilling);//Version: 1.1
	}
}	
else
{
	prDoMilling.set(0);
	prDoMilling.setReadOnly(TRUE);
}

// calculate lateral plates
	ptBase = ptBase + _X1*dHw*0.5;
	ptBase.vis(2);
	PLine pl2(_X1);
	pl2.addVertex(ptBase +_Y1*prDoMilling);
	pl2.addVertex(ptBase +_Y1*prDoMilling+_Y1*dHh*.9);
	pl2.addVertex(ptBase +_Y1*prDoMilling+_Y1*dHh*.9-_X0*dHd);
	pl2.addVertex(ptBase +_Y1*prDoMilling-_X0*dHd);
	Body bd2(pl2, _X1*dHt, 1);

//Drills for plates 
	for(int i = 0; i<3;i++)
	{	
		Point3d ptDrill = ptBase +_Y1*(U(35)+prDoMilling) -_X0*U(35)+_Y1*U(65*i);
		Drill dDrNails (ptDrill,_X1,dHt+1,U(1.75));
		bd2.addTool(dDrNails);
	}

//calculate lateral legs
	PLine pl3(_X0);
	pl3.addVertex(ptBase +_Y1*(U(5)+prDoMilling));
	pl3.addVertex(ptBase +_Y1*(dHh+prDoMilling));
	pl3.addVertex(ptBase +_X1*dHt+_Y1*(dHh+prDoMilling)+_X1*dHl);
	pl3.addVertex(ptBase +_X1*dHt+_Y1*(U(5)+prDoMilling)+_X1*dHl);
	Body bd3(pl3,_X0*dHt,1);
		
	PLine pl4(_X0);
	pl4.addVertex(ptBase +_Y1*(U(5)+prDoMilling)-_X1*dHw);
	pl4.addVertex(ptBase -_X1*dHw+_Y1*(dHh+prDoMilling));
	pl4.addVertex(ptBase -_X1*(dHw+dHt)+_Y1*(dHh+prDoMilling)-_X1*dHl);
	pl4.addVertex(ptBase +_Y1*(U(5)+prDoMilling)-_X1*(dHw+dHt)-_X1*dHl);
	Body bd4(pl4,_X0*dHt,1);

//Drills for lateral legs
	for (int i = 1; i<7;i++)
	{
		Point3d ptDrill = ptBase +_Y1*prDoMilling+_X1*U(20)+_Y1*U(40)*i;
		Drill dDrNails (ptDrill, _X0,dHt+1,U(1.75));
		bd3.addTool(dDrNails);
	}
	
	for (int i = 1; i<7;i++)
	{
		Point3d ptDrill = ptBase +_Y1*prDoMilling-_X1*dHw -_X1*U(20)+_Y1*U(40)*i;
		Drill dDrNails (ptDrill,_X0,dHt+1,U(1.75));
		bd4.addTool(dDrNails);
	}
Display disp(9); // color grey
if(bHang)
{
// draw
	
	disp.draw(bd1);
	disp.draw(bd2);
	// draw on other side
	bd2.transformBy(-_X1*(dHw+dHt));
	disp.draw(bd2);
	disp.draw(bd3);
	disp.draw(bd4);

	double dHanger = U(70);
	if(flag == 1 || flag == 2 )	
	{	
		PLine plHangerLeft(_Y1);
		plHangerLeft.addVertex(ptUp+_X1*(dHw*0.5));
		plHangerLeft.addVertex(ptUp+_X1*(dHw*0.5)+_Z1*dHanger);
		plHangerLeft.addVertex(ptUp+_X1*(dHw*0.5)+_Z1*dHanger+_X1*(dHl+dHt));
		plHangerLeft.addVertex(ptUp+_X1*(dHw*0.5)+_X1*(dHl+dHt));
		Body bdHangerLeft (plHangerLeft,_Y1*dHt,1);
	
		PLine plHangerRight(_Y1);
		plHangerRight.addVertex(ptUp-_X1*(dHw*0.5));
		plHangerRight.addVertex(ptUp-_X1*(dHw*0.5)+_Z1*dHanger);
		plHangerRight.addVertex(ptUp-_X1*(dHw*0.5)+_Z1*dHanger-_X1*(dHl+dHt));
		plHangerRight.addVertex(ptUp-_X1*(dHw*0.5)-_X1*(dHl+dHt));
		Body bdHangerRight (plHangerRight,_Y1*dHt,1);
	
		disp.draw(bdHangerLeft );
		disp.draw(bdHangerRight );
	}
}
else
{
	if(prstrModel == "BH2-208" || prstrModel == "BH2-210" || prstrModel == "BH2-212")
	{
		PLine plSymbol (_ZW);
		plSymbol.addVertex(ptVal-_X0*U(10)-_X1*U(50));
		plSymbol.addVertex(ptVal-_X0*U(10)+_X1*U(50),U(50),_kCCWise,0);
		disp.draw(plSymbol);
		PLine plSymbol2 (_ZW);
		plSymbol2.addVertex(ptVal-_X0*U(10)-_X1*U(60));
		plSymbol2.addVertex(ptVal-_X0*U(10)+_X1*U(60),U(60),_kCCWise,0);
		disp.draw(plSymbol2);
	}
	if(prstrModel == "BH3-208" || prstrModel == "BH3-210" || prstrModel == "BH3-212")
	{
		PLine plSymbol (_ZW);
		plSymbol.addVertex(ptVal-_X0*U(20)-_X1*U(70));
		plSymbol.addVertex(ptVal-_X0*U(20)+_X1*U(70),U(70),_kCCWise,0);
		disp.draw(plSymbol);
		PLine plSymbol2 (_ZW);
		plSymbol2.addVertex(ptVal-_X0*U(20)-_X1*U(80));
		plSymbol2.addVertex(ptVal-_X0*U(20)+_X1*U(80),U(80),_kCCWise,0);
		disp.draw(plSymbol2);
		PLine plSymbol3 (_ZW);
		plSymbol3.addVertex(ptVal-_X0*U(20)-_X1*U(90));
		plSymbol3.addVertex(ptVal-_X0*U(20)+_X1*U(90));
		disp.draw(plSymbol3);
	}
	if(prstrModel == "BH4-208" || prstrModel == "BH4-210" || prstrModel == "BH4-212")
	{
		PLine plSymbol (_ZW);
		plSymbol.addVertex(ptVal-_X0*U(25)-_X1*U(90));
		plSymbol.addVertex(ptVal-_X0*U(25)+_X1*U(90),U(80),_kCCWise,0);
		disp.draw(plSymbol);
		PLine plSymbol2 (_ZW);
		plSymbol2.addVertex(ptVal-_X0*U(25)-_X1*U(100));
		plSymbol2.addVertex(ptVal-_X0*U(25)+_X1*U(100),U(90),_kCCWise,0);
		disp.draw(plSymbol2);
		PLine plSymbol3 (_ZW);
		plSymbol3.addVertex(ptVal-_X0*U(25)-_X1*U(110));
		plSymbol3.addVertex(ptVal-_X0*U(25)+_X1*U(110));
		disp.draw(plSymbol3);
		PLine plSymbol4 (_ZW);
		plSymbol4.addVertex(ptVal-_X0*U(15)-_X1*U(110));
		plSymbol4.addVertex(ptVal-_X0*U(15)+_X1*U(110));
		disp.draw(plSymbol4);
	}
}
//Show the model of hanger
disp.textHeight(20); // specify textHeight

Line ln (bmMales[0].ptCen()+_Y1*(dMh*0.5), bmMales[0].vecX());
Point3d ptDraw = ln.closestPointTo(ptUp);

if (bDisplay)
	disp.draw(prstrModel, ptDraw-_X0*U(70), -_X0, _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1

// Hardware
Hardware hMetal ("Beam Holder", "", prstrModel, 0, 0, 1,"","");
//Nails
Hardware hNails ("Nails", "", strNails, 0,0,dNails, "","");

//export to dxa if linked to element
	Element el;
	el = _Beam1.element();
	if (el.bIsValid()){
	
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", prstrModel);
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
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`%9`+L#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`F<T`+0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`R4E8F(Z@4`5%AEBQ(O0
M\D#K0!-#=*^`_P`K?I0!8H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@".X_P!0^>F*`'1C$:CVH`9+`D@Z#-`$`>6!PC<K0!;!!`(Z&@!:
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(Y_\`4/\`2@!8_P#5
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
?`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#_V0`H
`









#End
