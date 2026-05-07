#Version 8
#BeginDescription
v: 1.4 add hanger to Layer Date: 8/Jun/2007 Modyfy by Roberto Hallo (rch@hsb-cad.com)

v: 1.3 add hanger to BOM Date: 14/Mar/2007 Modyfy by Roberto Hallo (rch@hsb-cad.com)
v: 1.2 add hanger sign. Date: 19/07/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add some verifications. Date: 11/07/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version. Date: 10/07/2006 Author: Alberto Jena (aj@hsb-cad.com)




#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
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
String strarrJoistW [] = {"44mm", "53mm","58mm", "89mm", "88mm", "106mm", "116mm", "178mm"};
double darrJoistW [] = { 44, 53, 58, 89, 88, 106, 116, 178};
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
double darrModel44Heights []=	{235, 286, 356};
double darrModel53Heights []=	{235, 286, 356};
double darrModel58Heights []= 	{235, 286, 356};
double darrModel89Heights []= 	{235, 286, 356};
double darrModel88Heights []= 	{235, 286, 356};
double darrModel106Heights []= 	{235, 286, 356};
double darrModel116Heights []= 	{235, 286, 356};
double darrModel178Heights []= 	{235, 286, 356};

double darrWidths[0];//Selected heights
double darrModel44Widths []=	{44, 44, 44};
double darrModel53Widths []=	{53, 53, 53};
double darrModel58Widths []= 	{58, 58, 58};
double darrModel89Widths []= 	{89, 89, 89};
double darrModel88Widths []= 	{88, 88, 88};
double darrModel106Widths []= 	{106, 106, 106};
double darrModel116Widths []= 	{116, 116, 116};
double darrModel178Widths []= 	{178, 178, 178};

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

_X1.vis(_Pt0, 1);
_Y1.vis(_Pt0, 2);
_Z1.vis(_Pt0, 150);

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

//Stretch beam
Cut ct (_Pt0,_Z1);
_Beam0.addTool(ct,TRUE);

//Assign apropiate hanger
int iModelIndex=-1;

if ( flag == 0) //Joist 44mm
{
	strarrModel.append("ITT9.25");
	strarrModel.append("ITT11.25");
	strarrModel.append("ITT14");
	
	for ( int i = 0; i < darrModel44Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel44Heights[i]))<=1)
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

	for( int i=0; i < darrModel44Heights.length(); i++)
	{	
		//PropDouble
		darrHeights.append(darrModel44Heights[i]);
		darrWidths.append(darrModel44Widths[i]);
	}
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=6;
	dNails2=2;
}

if ( flag == 1) //Joist 53mm
{
	strarrModel.append("ITT2.1/9.25");
	strarrModel.append("ITT2.1/11.25");
	strarrModel.append("ITT2.1/14");
	
	for ( int i = 0; i < darrModel53Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel53Heights[i]))<=1)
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

	
	for( int i=0; i < darrModel53Heights.length(); i++)
	{
		darrHeights.append(darrModel53Heights[i]);
		darrWidths.append(darrModel53Widths[i]);
	}
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=6;
	dNails2=2;
}


if ( flag == 2) //Joist 58mm
{
	strarrModel.append("LBV2.37/9.2");
	strarrModel.append("ITT3511.25");
	strarrModel.append("ITT3514");
	
	for ( int i = 0; i < darrModel58Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel58Heights[i]))<=1)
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

	for( int i=0; i < darrModel58Heights.length(); i++)
	{
		darrHeights.append( darrModel58Heights[i]  );
		darrWidths.append(darrModel58Widths[i]);
	}
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=6;
	dNails2=2;
}

if ( flag == 3) //Joist 89mm
{
	strarrModel.append("ITT49.25");
	strarrModel.append("ITT411.25");
	strarrModel.append("ITT414");

	for ( int i = 0; i < darrModel89Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel89Heights[i]))<=1)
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

	for( int i=0; i < darrModel89Heights.length(); i++)
	{
		darrWidths.append(darrModel89Widths[i]);
		darrHeights.append( darrModel89Heights[i]  );
	}
	strNails1="ZN-65";
	strNails2="ZN-40";
	dNails1=6;
	dNails2=2;
}

if ( flag == 4) //Joist 88mm
{
	strarrModel.append("U410");
	strarrModel.append("U414");
	strarrModel.append("U414");
	
	for ( int i = 0; i < darrModel88Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel88Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 || _Beam.length() == 2)
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	for( int i=0; i < darrModel88Heights.length(); i++)
	{
		darrHeights.append( darrModel88Heights[i]  );
		darrWidths.append(darrModel88Widths[i]);
	}
	strNails1="ZN-90";
	strNails2="ZN-65";
	if (iModelIndex==0)
	{
		dNails1=14;
		dNails2=6;
	}
	else if (iModelIndex==1||iModelIndex==2)
	{
		dNails1=16;
		dNails2=6;
	}
}

if ( flag == 5) //Joist 106mm
{
	strarrModel.append("HU4.28/9");
	strarrModel.append("HU4.28/11");
	strarrModel.append("MIU4.28/14");
	
	for ( int i = 0; i < darrModel106Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel106Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 || _Beam.length() == 2)
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	for( int i=0; i < darrModel106Heights.length(); i++)
	{
		darrHeights.append(darrModel106Heights[i]);
		darrWidths.append(darrModel106Widths[i]);
	}
	
	strNails1="ZN-90";
	strNails2="ZN-65";
	if (iModelIndex==0)
	{
		dNails1=18;
		dNails2=8;
	}
	else if (iModelIndex==1)
	{
		dNails1=22;
		dNails2=8;
	}
	else if(iModelIndex==2)
	{
		dNails1=22;
		dNails2=2;
	}
}

if ( flag == 6) //Joist 116mm
{
	strarrModel.append("U3510-2");
	strarrModel.append("U3512-2");
	strarrModel.append("U3514-2");
	
	for ( int i = 0; i < darrModel116Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel116Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 || _Beam.length() == 2)
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	
	for( int i=0; i < darrModel116Heights.length(); i++)
	{
		darrHeights.append(darrModel116Heights[i]);
		darrWidths.append(darrModel116Widths[i]);
	}
	
	strNails1="ZN-90";
	strNails2="ZN-65";
	if (iModelIndex==0)
	{
		dNails1=14;
		dNails2=6;
	}
	else if (iModelIndex==1)
	{
		dNails1=16;
		dNails2=6;
	}
	else if(iModelIndex==2)
	{
		dNails1=18;
		dNails2=8;
	}
}

if ( flag == 7 ) //Joist 178mm
{
	strarrModel.append("U410-2");
	strarrModel.append("HU412-2");
	strarrModel.append("HU414-2");
	
	for ( int i = 0; i < darrModel178Heights.length(); i++)
	{
		if (abs(dMh-U(darrModel178Heights[i]))<=1)
		{
			iModelIndex = i;
			break;
		}
	}

	if ( iModelIndex == -1 || _Beam.length() == 2)
	{
		reportMessage ("\n"+T("Male beam height is not appropiate"));
		eraseInstance();
		return;
	}

	for( int i=0; i < darrModel178Heights.length(); i++)
	{
		darrHeights.append(darrModel178Heights[i]);
		darrWidths.append(darrModel178Widths[i]);
	}

	strNails1="ZN-90";
	strNails2="ZN-65";
	if (iModelIndex==0)
	{
		dNails1=14;
		dNails2=6;
	}
	else if (iModelIndex==1)
	{
		dNails1=16;
		dNails2=6;
	}
	else if(iModelIndex==2)
	{
		dNails1=20;
		dNails2=8;
	}
}


//Propierty model

///////////////////////////////////
PropString prstrModel (2, strarrModel[iModelIndex], T("Model"));
prstrModel.set(strarrModel[iModelIndex]);
prstrModel.setReadOnly(TRUE);
///////////////////////////////////


//int iModelIndex= strarrModel.find( prstrModel, 0);


dHh = U(darrHeights[iModelIndex]);
dHw = U(darrWidths[iModelIndex]);

//calculate the distance of hanger in female beam
Point3d ptFc= bmFemale.ptCen();
Vector3d vecFd  = (ptFc-_Pt0);

double dDp = vecFd.dotProduct(_Y1);
double dDHp = dDp + dFh*.5;
Point3d ptUp=_Pt0+_Y1*dDHp;
//ptUp.vis(2);

Point3d ptBase = ptUp-_Y1*dHh;
//ptBase.vis(2);

Point3d ptVal = _Pt0+_Y1*dMh*0.5;
//ptVal.vis();

if (abs((_Pt0-ptUp).length()-(_Pt0-ptVal).length())>2)
{
	reportMessage ("\n"+T("Male beam heights is not appropiate"));
	eraseInstance();
	return;
}

//draw the base
PLine pl1(_Y1);
pl1.addVertex(ptBase+_X1*((dHw*0.5)+dth)-_X0*6);
pl1.addVertex(ptBase+_X1*((dHw*0.5)+dth)-_X0*56);
pl1.addVertex(ptBase-_X1*((dHw*0.5)+dth)-_X0*56);
pl1.addVertex(ptBase-_X1*((dHw*0.5)+dth)-_X0*6);
Body bd1(pl1,-_Y1*dth,1);

//draw the right side plate
PLine pl2(_X1);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*6);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*56);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*56+_Y1*dHh*0.16);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.25);
pl2.addVertex(ptBase+_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.8);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh-_X0*dth);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh*0.16);
pl2.addVertex(ptBase+_X1*dHw*0.5+_Y1*dHh*0.16-_X0*6);
Body bd2(pl2,_X1*dth,1);

//draw the right front plate
PLine pl3(-_X0);
pl3.addVertex(ptBase+_X1*(dHw*0.5+dth)+_Y1*dHh*0.25);
pl3.addVertex(ptBase+_X1*(dHw*0.5+dth)+_Y1*dHh);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+63+dth)+_Y1*dHh);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+63*0.5+dth)+_Y1*dHh*0.85);
pl3.addVertex(ptBase+_X1*((dHw*0.5)+63*0.5+dth)+_Y1*dHh*0.3);
pl3.addVertex(ptBase+_X1*(dHw*0.5+dth)+_Y1*dHh*0.16);
Body bd3(pl3,-_X0*dth,1);

//draw the top right plate
PLine pl6(_Y1);
pl6.addVertex(ptUp+_X1*(dHw*0.5)-_X0*dth);
pl6.addVertex(ptUp+_X1*(dHw*0.5+63)-_X0*dth);
pl6.addVertex(ptUp+_X1*(dHw*0.5+63)+_X0*35);
pl6.addVertex(ptUp+_X1*(dHw*0.5)+_X0*35);
Body bd6(pl6,_Y1*dth,1);

//draw the left side plate
PLine pl4(_X1);
pl4.addVertex(ptBase-_X1*dHw*0.5-_X0*6);
pl4.addVertex(ptBase-_X1*dHw*0.5-_X0*56);
pl4.addVertex(ptBase-_X1*dHw*0.5-_X0*56+_Y1*dHh*0.16);
pl4.addVertex(ptBase-_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.25);
pl4.addVertex(ptBase-_X1*dHw*0.5-_X0*56*0.6+_Y1*dHh*0.8);
pl4.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh-_X0*dth);
pl4.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh);
pl4.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh*0.16);
pl4.addVertex(ptBase-_X1*dHw*0.5+_Y1*dHh*0.16-_X0*6);
Body bd4(pl4,-_X1*dth,1);

//draw the left front plate
PLine pl5(-_X0);
pl5.addVertex(ptBase-_X1*(dHw*0.5+dth)+_Y1*dHh*0.25);
pl5.addVertex(ptBase-_X1*(dHw*0.5+dth)+_Y1*dHh);
pl5.addVertex(ptBase-_X1*((dHw*0.5)+63+dth)+_Y1*dHh);
pl5.addVertex(ptBase-_X1*((dHw*0.5)+63*0.5+dth)+_Y1*dHh*0.85);
pl5.addVertex(ptBase-_X1*((dHw*0.5)+63*0.5+dth)+_Y1*dHh*0.3);
pl5.addVertex(ptBase-_X1*(dHw*0.5+dth)+_Y1*dHh*0.16);
Body bd5(pl5,-_X0*dth,1);

//draw the top left plate
PLine pl7(_Y1);
pl7.addVertex(ptUp-_X1*(dHw*0.5)-_X0*dth);
pl7.addVertex(ptUp-_X1*(dHw*0.5+63)-_X0*dth);
pl7.addVertex(ptUp-_X1*(dHw*0.5+63)+_X0*35);
pl7.addVertex(ptUp-_X1*(dHw*0.5)+_X0*35);
Body bd7(pl7,_Y1*dth,1);

Line ln (bmMale0.ptCen()+_Y1*(dMh*0.5), bmMale0.vecX());
Point3d ptDraw = ln.closestPointTo(ptUp);
Point3d ptSign=_Pt0-_X0*U(20);
Display disp(9);

if (bHang)
{
	disp.draw(bd1);
	disp.draw(bd2);
	disp.draw(bd3);
	disp.draw(bd4);
	disp.draw(bd5);
	disp.draw(bd6);
	disp.draw(bd7);
}
else
{
	disp.draw(LineSeg(ptSign-_X1*dMw, ptSign+_X1*dMw));
	disp.draw(LineSeg(ptSign+_X1*dMw*0.8, ptSign-_X0*dMw));
	disp.draw(LineSeg(ptSign-_X1*dMw*0.8, ptSign-_X0*dMw));
}

disp.textHeight(20); // specify textHeight


if (bDisplay)
	disp.draw(prstrModel, ptDraw-_X0*U(80), -_X0, _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1

//Material
//setCompareKey(prstrModel); // hanger TypeprstrModel 
//model(prstrModel);//Article number
//dxaout(T("HANGER"), prstrModel );//Designation
//dxaout(T("NAILS_USED"), nNails);//Designation
//material(T("1.5mm pre-galvanised mild steel"));

//Hardware
Hardware hMetal ("I Joist", "", prstrModel, 0, 0, 1,"","");
//Nails
Hardware hNails1 ("Nails", "", strNails1, 0,0,dNails1, "","");
Hardware hNails2 ("Nails", "", strNails2, 0,0,dNails2, "","");


//Hardware
//Hardware nail ( T("Nails"), T("3.75 x 30mm Nails"), T("3.75 x 30mm Nails"), U(30), U(3.75), 14, T("Simpson nails"))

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

Map mp;
mp.appendString("Model", prstrModel);
_Map.setMap("Hanger", mp);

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`/CC:0_*./4]*3DD-*Y:C@5.3\S>IK)R;+2L2U`PH`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(GF`X7DU:B*Y"S%C\QS5I6)&T`%`!0
M`4`%`!0`4`%`!0!%5DA0`4`%`!0`4`%`!0`4`%`!0`4`*JECA1DTF[`6H[8`
MY<Y/IVK-S[%J).!@8%04%(`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M8\BIQU/I5)-B;('D9^IX]*M)(EL93`*`"@`H`*`"@`H`*`"@`H`*`(JLD*`"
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
:<HI/4BL7N:"T@"@`H`*`"@`H`*`"@`H`_]E!
`





#End
