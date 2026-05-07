#Version 7
#BeginDescription
version: 1.3; Author: Roberto Hallo; rh@hbs-cad.com, date: 2007/Jun/08

version: 1.2; Author: Roberto Hallo; rh@hbs-cad.com, date: 2007/Mar/15
version: 1.1; Author: Roberto Hallo; rh@hbs-cad.com, date: 2006/Jul/25
version: 1.0; Author: Roberto Hallo; rh@hbs-cad.com, date: 2006/Jul/14








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Units
U(1,"mm");

//Properties
String strModel []={"TS","TW-23","TW-30"};
PropString prstrModel (0,strModel ,T("Model"));
String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (1,strYesNo, T("Display Model"), 0);
int bDisplay  = strDisplay == T("Yes");
String strDispHang[]= {T("Hanger"), T("Sign")};
PropString strDisp (2,strDispHang, T("Display Hanger or Sing: "), 0);
int bHang = strDisp == T("Hanger");

// on Insert
if (_bOnInsert) 
{
		
	_Beam.append(getBeam(T("Select Vertical Beam")));
	_Beam.append(getBeam(T("Select First Horizontal Beam")));
	_Beam.append(getBeam(T("Select Second Horizontal Beam")));
	_Beam.append(getBeam(T("Select Rafter")));
	showDialogOnce();
	return;
}//end on insert

// check if valid
if (_Beam.length() < 4)
{
	eraseInstance();
	return;
}


Line lnBm0 (_Beam[0].ptCen(),_Beam[0].vecX());
Line lnBm3 (_Beam[3].ptCen(),_Beam[3].vecX());

Point3d ptInter = lnBm0.closestPointTo(lnBm3);
ptInter.vis();

Vector3d vecXBm3 (ptInter -_Beam[3].ptCen());
vecXBm3.normalize();
if (_Beam[3].ptCen().Z()<ptInter.Z())
	vecXBm3=-vecXBm3;
	
vecXBm3.vis(ptInter);
Vector3d vecXBm0 (ptInter -_Beam[0].ptCen());
vecXBm0.normalize();
vecXBm0.vis(ptInter);
Vector3d vecN =  vecXBm3.crossProduct(vecXBm0);
vecN.normalize();
vecN.vis(ptInter);
Vector3d vecM = vecXBm0.crossProduct(vecN);
vecM.vis(ptInter);

//Add Tool (ojo)
// stretch male
	Cut ct(_Pt0,_ZW);
	_Pt0.vis(2);
	_Beam[0].addTool(ct,TRUE);


//Line lnAux (_Beam[0].ptCen()+);
Body bdBm0 = _Beam[0].envelopeBody();
Point3d ptTop [] = bdBm0.extremeVertices(-vecXBm0);
ptTop[0].vis();

double dBm1W = _Beam[1].dD(vecXBm0);
double dBm2W = _Beam[2].dD(vecXBm0);

Body bdVal=_Beam[0].envelopeBody();
bdVal.transformBy(_ZW*(dBm1W+dBm2W+U(10)));
if (!bdVal.hasIntersection(_Beam[3].envelopeBody()))
{
	eraseInstance();
	return;
}

if (!_Beam[3].vecX().isPerpendicularTo(_Beam[1].vecX()))
{
	eraseInstance();
	return;
}

Point3d ptBase = ptTop[0]+vecXBm0*(dBm1W+dBm2W );
ptBase.vis();

//Create arrays
//Heights
	double darrLength;//Selected heights
	double darrModelTSLength =	165;
	double darrModelTW23Length = 230;
	double darrModelTW30Length = 	300;
	
//Widths
	double darrWidth;//Selected widths
	double darrModelTSWidth =	60;
	double darrModelTW23Width = 40;
	double darrModelTW30Width = 50;

//Thickness
	double darrThickness =1.2;//Selected widths
		
double dNails =0;//Number of Nails
String strNail= "ZN-40"; //Nail name

//Hanger dimensions
	double dHL;
	double dHW;
	double dHT;
	
	Display disp(9);

//Assign apropiate hanger
if(prstrModel == "TS")
{
	darrLength=darrModelTSLength;
	darrWidth=darrModelTSWidth;
	dNails=8;
	
	//Asign hanger dimensions
	dHL= U(darrLength);
	dHW=U(darrWidth);
	dHT = U(darrThickness);
	
	//Pincipal palet
	PLine pl1(vecN);
	pl1.addVertex(ptBase);
	pl1.addVertex(ptBase+vecXBm0*U(85));
	pl1.addVertex(ptBase+vecXBm0*U(85)-vecM*dHW);
	pl1.addVertex(ptBase+vecXBm0*U(85)-vecM*dHW-vecXBm0*U(50));
	pl1.close();
	Body bd1 (pl1, vecN*dHT,1);
	
	//Second palet
	PLine pl2(vecM);
	pl2.addVertex(ptBase+vecN*dHW);
	pl2.addVertex(ptBase+vecN*dHW-vecXBm0*U(80));
	pl2.addVertex(ptBase-vecXBm0*U(80));
	pl2.addVertex(ptBase+vecXBm0*U(35));
	pl2.close();
	Body bd2 (pl2, vecM*dHT,1);
	
	if (bHang)
	{
		disp.draw(bd1);
		disp.draw(bd2);
	}
	else
	{
	Point3d ptSymbol = ptBase+ vecM*U(20)+vecN*U(20);
	//ptSymbol.vis();
	Vector3d vecAux (ptSymbol-ptBase);
	vecAux.normalize();
	Point3d ptCent = ptSymbol+vecM *U(10)-vecAux*U(10);
	ptCent.vis();
	Point3d ptCent2 = ptSymbol+vecN*U(10)-vecM *U(20);
	ptCent2.vis();
	Vector3d vecAux2 (ptCent-ptCent2);
	vecAux2.normalize();
	
	PLine plSymbol (_ZW);
	plSymbol.addVertex(ptSymbol);
	plSymbol.addVertex(ptSymbol+vecN*U(.01),U(10),_kCWise,0);
	//plSymbol.vis();
	PLine plSymbol2 (_ZW);
	plSymbol2.addVertex(ptCent);
	plSymbol2.addVertex(ptCent+vecAux *U(20));
	//plSymbol2.vis();
	PLine plSymbol3 (_ZW);
	plSymbol3.addVertex(ptSymbol+vecM *U(10)-vecAux2*U(10));
	plSymbol3.addVertex(ptSymbol+vecM *U(10)+vecAux2*U(10));
		
	disp.draw(plSymbol);
	disp.draw(plSymbol2);
	disp.draw(plSymbol3);

	}
}

if(prstrModel == "TW-23")
{
	
	if(dBm1W+dBm2W > U(80))
	{
		reportMessage(T("Metal Part doesn't fit here"));
		eraseInstance();
		return;
	}
	
	darrLength=darrModelTW23Length;
	darrWidth=darrModelTW23Width;
	dNails=12;
	
	dHL= U(darrLength);
	dHW=U(darrWidth);
	dHT = U(darrThickness);
		
	//Pincipal palet
	PLine pl1(vecN);
	pl1.addVertex(ptBase);
	pl1.addVertex(ptBase+vecXBm0*U(75));
	pl1.addVertex(ptBase+vecXBm0*U(75)-vecM*dHW);
	pl1.addVertex(ptBase+vecXBm0*U(75)-vecM*dHW-vecXBm0*U(40));
	pl1.close();
	Body bd1 (pl1, vecN*dHT,1);
	
	//Second palet
	PLine pl2(vecM);
	pl2.addVertex(ptBase+vecN*dHW);
	pl2.addVertex(ptBase+vecN*dHW-vecXBm0*U(80));
	pl2.addVertex(ptBase-vecXBm0*U(115));
	pl2.addVertex(ptBase+vecXBm0*U(35));
	pl2.close();
	Body bd2 (pl2, vecM*dHT,1);
	
	//Third palet
	PLine pl3(vecN);
	pl3.addVertex(ptBase-vecXBm0*U(80));
	pl3.addVertex(ptBase-vecXBm0*U(155));
	pl3.addVertex(ptBase-vecXBm0*U(155)-vecM*dHW);
	pl3.addVertex(ptBase-vecXBm0*U(115)-vecM*dHW);
	pl3.close();
	Body bd3 (pl3, vecN*dHT,1);
		
	if (bHang)
	{
		disp.draw(bd1);
		disp.draw(bd2);
		disp.draw(bd3);
	}
	else
	{
	Point3d ptSymbol = ptBase+ vecM*U(20)+vecN*U(20);
	
	PLine plSymbol (_ZW);
	plSymbol.addVertex(ptSymbol);
	plSymbol.addVertex(ptSymbol+vecN*U(.01),U(10),_kCWise,0);
	disp.draw(plSymbol);
	
	}
}

if(prstrModel == "TW-30")
{
	darrLength=darrModelTW30Length;
	darrWidth=darrModelTW30Width;
	//darrThickness=darrModelTW30Thickness;
	dNails=11;
	
	dHL= U(darrLength);
	dHW=U(darrWidth);
	dHT = U(darrThickness);
	
	//Pincipal palet
	PLine pl1(vecN);
	pl1.addVertex(ptBase);
	pl1.addVertex(ptBase+vecXBm0*U(85));
	pl1.addVertex(ptBase+vecXBm0*U(85)-vecM*dHW);
	pl1.addVertex(ptBase+vecXBm0*U(85)-vecM*dHW-vecXBm0*U(50));
	pl1.close();
	Body bd1 (pl1, vecN*dHT,1);
	
	//Second palet
	PLine pl2(vecM);
	pl2.addVertex(ptBase+vecN*dHW);
	pl2.addVertex(ptBase+vecN*dHW-vecXBm0*U(80));
	pl2.addVertex(ptBase-vecXBm0*U(115));
	pl2.addVertex(ptBase+vecXBm0*U(35));
	pl2.close();
	Body bd2 (pl2, vecM*dHT,1);
	
	//Third palet
	PLine pl3(vecM);
	pl3.addVertex(ptBase-vecXBm0*U(215));
	pl3.addVertex(ptBase-vecXBm0*U(215)-vecN*dHW);
	pl3.addVertex(ptBase-vecXBm0*U(215)-vecN*dHW+vecXBm0*U(100));
	pl3.addVertex(ptBase-vecXBm0*U(80));
	pl3.close();
	Body bd3 (pl3, vecM*dHT,1);
	
	if (bHang)
	{
		disp.draw(bd1);
		disp.draw(bd2);
		disp.draw(bd3);
	}
	else
	{
	Point3d ptSymbol = ptBase+ vecM*U(20)+vecN*U(20);
	
	PLine plSymbol (_ZW);
	plSymbol.addVertex(ptSymbol);
	plSymbol.addVertex(ptSymbol+vecN*U(.01),U(10),_kCWise,0);
	PLine plSymbol2 (_ZW);
	plSymbol2.addVertex(ptSymbol+vecM*U(5));
	plSymbol2.addVertex(ptSymbol+vecM*U(5)+vecN*U(.01),U(5),_kCWise,0);
	
	disp.draw(plSymbol);
	disp.draw(plSymbol2);
	}
}

//Display Model
disp.textHeight(20); // specify textHeight

Line ln (ptBase+_Y1*(dBm1W ), vecM);
Point3d ptDraw = ln.closestPointTo(ptBase);
ptDraw.vis();
if (bDisplay)
	disp.draw(prstrModel, ptDraw+vecM*U(30)-vecN*dBm1W*.5, vecM, _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1

//Hardware
Hardware hMetal ("Joist Holder", "", prstrModel, 0, 0, 1,"","");
//Nails
Hardware hNails1 ("Nails", "", strNail, 0,0,dNails, "","");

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
