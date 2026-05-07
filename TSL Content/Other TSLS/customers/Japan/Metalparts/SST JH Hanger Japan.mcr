#Version 7
#BeginDescription
v: 1.5 add hanger to Layer. Date: 08/Jun/2007 Modufy by: Roberto Hallo (rh@hsb-cad.com)

v: 1.4 add hanger to BOM. Date: 14/Mar/2007 Modufy by: Roberto Hallo (rh@hsb-cad.com)
v: 1.3 change hardware and model. Date: 26/102006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 change hardware and model. Date: 08/08/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add a sign. Date: 19/07/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version. Date: 11/07/2006 Author: Alberto Jena (aj@hsb-cad.com)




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

//PropString prstrAli (0, strAli, T("Align the Male Beam with the hanger"), 0);
//int nAlign = strAli.find(prstrAli);


PropDouble dOffset (0, U(0), T("Offset:"));

String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (0,strYesNo, T("Display Model"), 0);
int bDisplay  = strDisplay == T("Yes");

String strDispHang[]= {T("Hanger"), T("Sign")};
PropString strDisp (1,strDispHang, T("Display Hanger or Sing: "), 0);
int bHang = strDisp == T("Hanger");

//PropString prstrPackers (1, strYesNo, T("Use web packers or backer boards:"), 0);
//PropDouble dGapPackers (1, U(5), T("Gap of the packers:"));
//int nPackers = strYesNo.find(prstrPackers);

double dHh; //Hanger height
double dHw;//Hanger width
double dHd;//Hanger depth
double dHl; //Hanger lateral
String strarrJoistW [] = {"38mm", "76mm"};
double darrJoistW [] = { 38, 76};
int iIndex=-1;
String strarrModel [0];//Model
int flag =-1;
double dMw;
double dMw0;
double dMw1;
double dMh;
double dMh1;
double dFh;
double dFw;
double dth=U(1.2);
double dOff = dOffset;
String strNails1;
String strNails2;
double dNails1;
double dNails2;

//Create arrays
//Heights
double darrHeights[0];//Selected heights
double darrModel38Heights []=	{89, 140, 184, 235, 286};
double darrModel76Heights []=	{89, 140};
double darrWidths[0];//Selected heights
double darrModel38Widths []=	{40, 40, 40, 40, 40};
double darrModel76Widths []=	{78, 78, 78};

//Hangers Sizes 
double darrHeightsHanger[0];//Selected heights
double darrModel38HeightsHanger []= {85, 85, 180, 180, 280};
double darrModel76HeightsHanger []= {85, 85};
double darrDepths[0];//Selected depth
double darrModel38Depths [] = {90, 35 ,90 ,90,90};
double darrModel76Depths [] = {35 ,35};
double darrLaterals[0];//Selected Lateral
double darrModel38Laterals [] = {35,30,35,35,35};
double darrModel76Laterals [] = {35 ,80};


// on Insert
if (_bOnInsert) 
{
	showDialogOnce();
	PrEntity ssE("\n"+T("Select one or two male Beams"), Beam());
	Beam bms[0];
	if (ssE.go()) { // let the prompt class do its job, only one run
	bms= ssE.beamSet(); 
	if (bms.length()<1)
		return;
	Beam bm = (Beam) bms[0];
	_Beam.append(bm);
	}
	
	if (bms.length() > 2)
	{
		reportMessage ("\n"+T("Maximum two male beams are allowed"));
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
		Beam bm = (Beam)bms[1];
		_Beam.append(bm);
	}
  	return;
}

//for (int i=0; i<_Beam.length(); i++)
//	reportNotice(_Beam[i].beamCode()+ "\n");

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

Beam bmMale0;
Beam bmMale1;
Beam bmFemale;

if (_Beam.length() == 2)
{
	bmMale0=_Beam[0];
	bmFemale=_Beam[1];
}
else
{
	bmMale0=_Beam[0];
	bmMale1=_Beam[2];
	bmFemale=_Beam[1];
}



if(!_X0.isPerpendicularTo(_X1))//Verify perpendicularity
{
	reportMessage ("\n"+T("Beams must be perpendicular"));
	eraseInstance();
	return;
}

//Get male beam sizes
dMw0 = bmMale0.dD(_X1);
dMw1 = bmMale1.dD(_X1);
dMw=dMw0+dMw1;

dMh = bmMale0.dD(_Y1);

if (_Beam.length() > 2)
{
	dMh1= bmMale1.dD(_Y1);
	if (abs(dMh-dMh1)>U(0.1))
	{
		eraseInstance();
		return;
	}
}

dFh = bmFemale.dD(_Y1);
dFw = bmFemale.dD(_Z1);

Point3d pt_0;
Point3d pt_1;

if (_Beam.length() == 2)
{
	Line ln (bmMale0.ptCen(),bmMale0.vecX());
	pt_0 = ln.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	_Pt0=pt_0-_X0*(dFw*0.5);
	//pt_1=bmMale1.ptCen().closestPointTo(Line (bmFemale, bmFemale.vecX());
}
else
{	
	Line ln0 (bmMale0.ptCen(), bmMale0.vecX());
	Line ln1 (bmMale1.ptCen(), bmMale1.vecX());
	pt_0 = ln0.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	pt_1= ln1.closestPointTo(Line (bmFemale.ptCen(), bmFemale.vecX()));
	LineSeg ls (pt_0, pt_1);
	_Pt0=ls.ptMid()-_X0*(dFw*0.5);
	if (abs((pt_0-pt_1).length()-(dMw*0.5))>0.05)
	{
		reportMessage ("\n"+T("Beams must be in contact"));
		eraseInstance();
		return;
	}
}

_Pt0=_Pt0-_X0*dOff;

//Verify male and female's bottom faces are aligned
//Point3d ptMaleBottom = _Beam0.ptCen() - vecMaleZ * dMh * .5;
//Point3d ptFemaleBottom = _Beam1.ptCen() - _Y1 * _W1 * .5;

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

_Y1.vis(_Pt0,2);
_Z1.vis(_Pt0,3);

//Stretch beam
Cut ct (_Pt0,_Z1);
_Beam0.addTool(ct,TRUE);

//Assign apropiate hanger
int iModelIndex=-1;

if ( flag == 0) //Joist 38mm
{
	if (_Beam.length()==3)
	{
		reportMessage ("\n"+T("Number of Male beams are not valid"));
		eraseInstance();
		return;
	}

	for ( int i = 0; i < darrModel38Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel38Heights[i]))<=1)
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
	if (iModelIndex==0 || iModelIndex==1)
	{
		strarrModel.append("JH204");
		strarrModel.append("JH206");
		strarrModel.append("JH-S204");
		strarrModel.append("JH-S206");
	}
	if (iModelIndex==2 || iModelIndex==3)
	{
		strarrModel.append("JH208");
		strarrModel.append("JH210");
	}
	if (iModelIndex==4)
		strarrModel.append("JH212");

	for( int i=0; i < darrModel38Heights.length(); i++)
	{	
		//PropDouble
		darrHeights.append(darrModel38HeightsHanger[i]);
		darrWidths.append(darrModel38Widths[i]);
		darrDepths.append(darrModel38Depths[i]);
		darrLaterals.append(darrModel38Laterals[i]);

	}
}

if ( flag == 1) //Joist 76mm
{
	if (_Beam.length()==2)
	{
		reportMessage ("\n"+T("Male beam Width not valid"));
		eraseInstance();
		return;
	}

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
	
	strarrModel.append("JH2-204");
	strarrModel.append("JH2-206");

	for( int i=0; i < darrModel76Heights.length(); i++)
	{
		darrHeights.append(darrModel76HeightsHanger [i]);
		darrWidths.append(darrModel76Widths[i]);
		darrDepths.append(darrModel76Depths[i]);
		darrLaterals.append(darrModel76Laterals[i]);
	}
}

PropString prstrModel (2,strarrModel,T("Model"));

if (prstrModel=="JH-S204" || prstrModel=="JH-S206")
{
	strNails1="ZN-40";
	strNails2="";
	dNails1=8;
	dNails2=0;
}
else if (prstrModel=="JH204" || prstrModel=="JH206")
{
	strNails1="ZN-40";
	strNails2="";
	dNails1=10;
	dNails2=0;
}
else if(prstrModel=="JH2-204" || prstrModel=="JH2-206")
{
	strNails1="ZN-65";
	strNails2="";
	dNails1=10;
	dNails2=0;
}else if(prstrModel=="JH208" || prstrModel=="JH210")
{
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=8;
	dNails2=6;
}else if(prstrModel=="JH212")
{
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=10;
	dNails2=6;
}



//Propierty model

///////////////////////////////////
//PropString prstrModel (2, strarrModel[iModelIndex], T("Model"));
//prstrModel.set(strarrModel[iModelIndex]);
//prstrModel.setReadOnly(TRUE);
///////////////////////////////////


//int iModelIndex= strarrModel.find( prstrModel, 0);


dHh = U(darrHeights[iModelIndex]);
dHw = U(darrWidths[iModelIndex]);
dHd = U(darrDepths[iModelIndex]);
dHl = U(darrLaterals[iModelIndex]);

//calculate the distance of hanger in female beam
Point3d ptFc= bmFemale.ptCen();
Vector3d vecFd  = (ptFc-_Pt0);

double dDp = vecFd.dotProduct(_Y1);
double dDHp = dDp + dFh*.5;
Point3d ptUp=_Pt0+_Y1*dDHp;
ptUp.vis(2);

//Point3d ptBase = ptUp-_Y1*dHh;
Point3d ptBase = ptUp-_Y1*dMh ;
ptBase.vis(2);

Point3d ptVal = _Pt0+_Y1*dMh*0.5;
ptVal.vis();

if (abs((_Pt0-ptUp).length()-(_Pt0-ptVal).length())>2)
{
	reportMessage ("\n"+T("Male beam heights is not appropiate"));
	eraseInstance();
	return;
}

_X1.vis(_Pt0);
Display disp(9);
if(prstrModel == "JH206")
{
	dHd = U(35);
}
else if(prstrModel == "JH204")
{
	dHd=U(35);
}
if(prstrModel=="JH2-204" || prstrModel=="JH2-206")
{
	dHl = U(30);
}
if(prstrModel=="JH-S204" || prstrModel=="JH-S206")
{
	dHl = U(60);
	dHd = U(50);
}

//
//draw the base
PLine pl1(_Y1);
pl1.addVertex(ptBase+_X1*((dHw*0.5)+dth));
pl1.addVertex(ptBase+_X1*((dHw*0.5)+dth)-_X0*dHd);
pl1.addVertex(ptBase-_X1*((dHw*0.5)+dth)-_X0*dHd);
pl1.addVertex(ptBase-_X1*((dHw*0.5)+dth));
Body bd1(pl1,-_Y1*dth,1);

//draw the right side plate
PLine pl2(_X1);
pl2.addVertex(ptBase+_X1*dHw*0.5);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh-_X0*dHd*.5);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*U(50)-_X0*dHd*.5);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*dHd);
Body bd2(pl2,_X1*dth,1);

//draw the right front plate
PLine pl3(-_X0);
pl3.addVertex(ptBase+_X1*(dHw*0.5+dth)+_Y1*dHh);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+dth+dHl)+_Y1*dHh);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+dth+dHl)+_Y1*dHh*.20);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+dth)+_Y1*dHh*.1);
Body bd3(pl3,-_X0*dth,1);


//JH204-206
//draw the left side plate
PLine pl4(_X1);
pl4.addVertex(ptBase+_X1*(dHw*0.5));
pl4.addVertex(ptBase+_X1*(dHw*0.5)+_Y1*dHh);
pl4.addVertex(ptBase+_X1*(dHw*0.5)+_Y1*dHh-_X0*dHd);
pl4.addVertex(ptBase+_X1*(dHw*0.5)-_X0*dHd);
Body bd4(pl4,_X1*dth,1);


//draw the left front plate
PLine pl5(-_X0);
pl5.addVertex(ptBase+_X1*(dHw*0.5+dth)+_Y1*dHh);
pl5.addVertex(ptBase+_X1*((dHw*0.5)+dth+dHl)+_Y1*dHh);
pl5.addVertex(ptBase+_X1*((dHw*0.5)+dth+dHl));
pl5.addVertex(ptBase+_X1*(dHw*0.5+dth));
Body bd5(pl5,-_X0*dth,1);


//draw bottom plate
PLine pl6(-_Y1);
pl6.addVertex(ptBase+_X1*((dHw*0.5)+dth));
pl6.addVertex(ptBase+_X1*((dHw*0.5)+dth)-_X0*U(35));
pl6.addVertex(ptBase-_X1*((dHw*0.5)+dth)-_X0*U(35));
pl6.addVertex(ptBase-_X1*((dHw*0.5)+dth));
Body bd6(pl6,-_Y1*dth,1);

//draw the right side plate
PLine pl8(_X1);
pl8.addVertex(ptBase+_X1*dHw*0.5-_X0*6);
pl8.addVertex(ptBase+_X1*dHw*0.5-_X0*56);
pl8.addVertex(ptBase+_X1*dHw*0.5-_X0*56+_Y1*dHh*0.16);
pl8.addVertex(ptBase+_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.25);
pl8.addVertex(ptBase+_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.8);
pl8.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh-_X0*dth);
pl8.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh);
pl8.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh*0.16);
pl8.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh*0.16-_X0*6);
Body bd8(pl8,_X1*dth,1);

//draw the left side plate
PLine pl9(_X1);

pl9.addVertex(ptBase-_X1*dHw*0.5-_X0*6);
//pl9.addVertex(ptBase-_X1*dHw*0.5-_X0*56);
//pl9.addVertex(ptBase-_X1*dHw*0.5-_X0*56+_Y1*dHh*0.16);
pl9.addVertex(ptBase-_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh);
pl9.addVertex(ptBase-_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh);
pl9.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh-_X0*dth*0.25);
pl9.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh);
//pl9.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh*0.16);
//pl9.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh*0.16-_X0*6);
Body bd9(pl9,-_X1*dth,1);
	
//draw the top left plate
PLine pl7(_Y1);
pl7.addVertex(ptUp-_X1*(dHw*0.5)-_X0*dth);
pl7.addVertex(ptUp-_X1*(dHw*0.5+63)-_X0*dth);
pl7.addVertex(ptUp-_X1*(dHw*0.5+63)+_X0*35);
pl7.addVertex(ptUp-_X1*(dHw*0.5)+_X0*35);
Body bd7(pl7,_Y1*dth,1);

Line ln (bmMale0.ptCen()+_Y1*(dMh*0.5), bmMale0.vecX());
Point3d ptDraw = ln.closestPointTo(ptUp);
Point3d ptSign=_Pt0-_X0*U(5);
//Display disp(9);

if (bHang)
{
	if (prstrModel == "JH-S204" || prstrModel == "JH-S206")
	{
		disp.draw(bd4);
		disp.draw(bd5);
		bd4.transformBy(-_X1*(dMw+U(2)+dth));
		disp.draw(bd4);
		CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
		cs.setToRotation(180, _Y1,_Pt0-_X0*U(.6)+_X1*U(.5));
		bd5.transformBy(cs);
		disp.draw(bd5);

	}
	else if (prstrModel == "JH208" || prstrModel == "JH210"|| prstrModel == "JH212")
	{
		disp.draw(bd1);
		disp.draw(bd2);
		disp.draw(bd3);
		bd2.transformBy(-_X1*(dMw+U(2)+dth));
		disp.draw(bd2);
		CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
		cs.setToRotation(180, _Y1,_Pt0-_X0*U(.6)+_X1*U(.5));
		bd3.transformBy(cs);
		disp.draw(bd3);
	}
	else if(prstrModel == "JH204" || prstrModel == "JH206" ||prstrModel=="JH2-204" || prstrModel=="JH2-206")
	{
		disp.draw(bd1);
		disp.draw(bd4);
		disp.draw(bd5);
		bd4.transformBy(-_X1*(dMw+dth+U(2)));
		disp.draw(bd4);
		CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
		cs.setToRotation(180, _Y1,_Pt0-_X0*U(.6));
		bd5.transformBy(cs);
		disp.draw(bd5);

	}
	
}
else
{
	disp.draw(LineSeg(ptSign+_X1*dMw*0.6, ptSign+_X1*dMw*1.6));
	disp.draw(LineSeg(ptSign+_X1*dMw*0.6, ptSign+_X1*dMw*0.6-_X0*dMw));

	disp.draw(LineSeg(ptSign-_X1*dMw*0.6, ptSign-_X1*dMw*1.6));
	disp.draw(LineSeg(ptSign-_X1*dMw*0.6, ptSign-_X1*dMw*0.6-_X0*dMw));
}


disp.textHeight(20); // specify textHeight

if (bDisplay)
	disp.draw(prstrModel, ptDraw-_X0*U(70), -_X0, _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1

//Hardware
Hardware hMetal ("Joist Holder", "", prstrModel, 0, 0, 1,"","");
//Nails
Hardware hNails1 ("Nails", "", strNails1, 0,0,dNails1, "","");
if (strNails2!="")
	Hardware hNails2 ("Nails", "", strNails2, 0,0,dNails2, "","");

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




#End
