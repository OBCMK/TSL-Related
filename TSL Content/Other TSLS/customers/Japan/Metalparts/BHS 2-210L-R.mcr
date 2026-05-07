#Version 7
#BeginDescription
Modified by: Roberto Hallo (rh@hsb-cad.com)
date:(2007/Jun/08) 
version 1.4 

Modified by: Roberto Hallo (rh@hsb-cad.com)
date:(2007/Mar/14) 
version 1.3 

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(2006/Oct/29) 
version 1.2 


Author: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Apr/19
Version: 1.0

//Modified: sr@hsb-cad.com
//03/08/06
//vs 1.1





#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents

U(1,"mm");

//Basics and properties
double dMw,dMh;
String strHanName (T("BHS 2-210"));
String strError = ("\n"+T("Hanger cannot be used!"));

String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (0,strYesNo, T("Display Model"), 0);
int bDisplay  = strDisplay == T("Yes");


// on Insert
if (_bOnInsert) 
{
	showDialogOnce();
	PrEntity ssE("\n"+T("Select two male Beams"), Beam());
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

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

Beam bmMale0;
Beam bmMale1;
Beam bmFemale;

if (_Beam.length() == 3)
{
	bmMale0=_Beam[0];
	bmMale1=_Beam[2];
	bmFemale=_Beam[1];
}

//Get male beam sizes
double dMw0 = bmMale0.dD(_X1);
double dMw1 = bmMale1.dD(_X1);
double dMwT=dMw0+dMw1;

double dMh0=bmMale0.dD(_Y1);
double dMh1=bmMale1.dD(_Y1);

// get female beam size
double dFh = bmFemale.dD(_Y1);
double dFw = bmFemale.dD(_Z1);

Vector3d vecLR=bmFemale.vecY();
//vecLR.vis(_Pt0,3);

double dAng=bmMale0.vecX().angleTo(vecLR);
// rigth  -  left   hanger
String StrLR;
//
int nOrient=1;

if(dAng>44)
	StrLR="R";
	
if(dAng<46)
{
	StrLR="L";
	nOrient=-1;
}

//male heiht1= maleheigth2 ??
double k=dMh0-dMh1;

if (abs(dMh0-dMh1)>U(0.1))
{
	reportMessage ("\n"+T("Male Beams must be similar"));
	eraseInstance();
	return;
	
}
Point3d pt_0;
Point3d pt_1;
Point3d ptRefe=_Pt0;
//ptRefe.vis(3);

// define ´up´ direction
Vector3d vecUp = _Y1; // plate will be placed on ´bottom´
//vecUp.vis(_Pt0, 3);

Line ln0 (bmMale0.ptCen(), bmMale0.vecX());
Line ln1 (bmMale1.ptCen(), bmMale1.vecX());
Plane pnRef (ptRefe,bmFemale.vecY());

//central intersection points with female beam
pt_0 = ln0.intersect(pnRef,U(0));
pt_1= ln1.intersect(pnRef,U(0));

Plane pnRefMale(pt_0,bmMale0.vecX());
//pnRefMale.vis(2);

Point3d ptLn0=ln0.intersect(pnRefMale,U(0));
Point3d ptLn1=ln1.intersect(pnRefMale,U(0));
LineSeg lnSegCent(ptLn0,ptLn1);
Line lnCen(lnSegCent.ptMid(),bmMale0.vecX());

//Union central point female beam
Point3d ptCenPT=lnCen.intersect(pnRef ,U(0));
//ptCenPT.vis(2);

// stretch males
Cut ct(_Pt0,_Z1);
bmMale0.addTool(ct,TRUE);
bmMale1.addTool(ct,TRUE);

if (abs((ptLn0-ptLn1).length()-U(38))>0.05)
{
	reportMessage ("\n"+T("Beams must be in contact"));
	eraseInstance();
	return;
}

double dA1=abs(bmMale0.vecX().dotProduct(_X1));
double dA2=abs(bmMale1.vecX().dotProduct(_X1));

if((dA1-0.7)>0.1|| (dA2-0.7)>0.1)
{
	reportMessage("\n"+T("Beams must be in 45 degrees"));
	eraseInstance();
	return;
}


////////////////////

double dBmW = U(38);//Male beam size

// hanger dimensions
double dHw1 = U(80); 	//width1
double dHw2 = U(119); 	//width2
double dHh1 = U(225); 	//height1
double dHh2 = U(205); 	//height2
double dHd1 = U(50);  	// depth1
double dHd2 = U(136);  	// depth2  136
double dHl1 = U(70);		//leg1
double dHl2 = U(35.5);	//leg2
double dHt = U(2.3); 	// sheet thickness

	Point3d pt = ptCenPT-_X0*3.25+_X1*dHw2*.5-vecUp*dMh0*.5 ;
	//pt.vis(3);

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
		eraseInstance();
		return;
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
	
	// draw bottom plate
	
	Point3d pnt1=pt;
	pnt1.vis();
	Point3d pnt2=pnt1+_Z1*dHt ;
	pnt2.vis();
	Point3d pnt3=pnt2- _X1*(dHw2+2.3);
	pnt3.vis();

	//Point3d pnt4=pnt3-_Z1*dHt ;
	//pnt4.vis(3);

//	Point3d pnt5=(pt - _X1*dHw2+_X0*2.3)-_Y0*dHt ;
	//pnt5.vis();

	Point3d pnt6=pnt3-_X0*dHd2;
	pnt6.vis();

	Point3d pnt7=pnt1-_X0*dHd1;
	pnt7.vis();
	PLine pl1(_Z0);
	pl1.addVertex(pnt1);
	pl1.addVertex(pnt2);
	pl1.addVertex(pnt3);
	//pl1.addVertex(pnt4);
	//pl1.addVertex(pnt5);
	pl1.addVertex(pnt6);
	pl1.addVertex(pnt7);

	Body bd1(pl1, -_Z0*dHt, 1);

	//male beam lateral plate accute angle
	PLine pl2(_Y0*nOrient);
	pl2.addVertex(pt);
	pl2.addVertex(pt+vecUp*dHh2);
	pl2.addVertex(pt+vecUp*dHh2-_X0*dHd1);
	pl2.addVertex(pt-_X0*dHd1);
	Body bd2(pl2, _Y0*nOrient*dHt, 1);

	Point3d ptA = pt - _X1*dHw2+_X0*2.3;
	//ptA.vis(3);
	PLine pl3 (-_Y0*nOrient);
	pl3.addVertex(ptA);
	pl3.addVertex(ptA-_X0*dHd2);
	pl3.addVertex(ptA-_X0*dHd2+vecUp*dHh2);
	pl3.addVertex(ptA+vecUp*dHh2);
	Body bd3(pl3,-_Y0*dHt*nOrient,1);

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
	
//	pt.vis(1);
	pl4.addVertex(pt);
	
	pl4.addVertex(pt+vecUp*dHh1);
	pl4.addVertex(pt+vecUp*dHh1+_X1*dHl1);
	pl4.addVertex(pt+_X1*dHl1);
	Body bd4(pl4,_Z1*dHt,1);

	ptA = ptA-_X0*2.3;
//	ptA .vis(1);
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
	
String strModel;
 
strModel="BHS2-210"+StrLR;
disp.textHeight(20); // specify textHeight
if (bDisplay)
	disp.draw(strModel, _Pt0+_ZW*U(300),_Y1 , _ZW, 1, 0, _kDevice); // draw a string with default text style with lower left corner at pnt1


/////////////
	setCompareKey(strHanName); // Hanger name
	model (strHanName); //Article number
	dxaout("HANGER", T("BH 2-210 "));  //Designation
	material(T("Pre-Galvanised Mild Steel"));
// Hardware
	Hardware h1( T("Nails"), T("3.3fmm"), T("ZN65"), 0, 3.3, 16,  T("Number of Nails allowed"));

//export to dxa if linked to element
	Element el;
	el = _Beam1.element();
	if (el.bIsValid()){
	
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", strHanName);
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
M"`%P`5(#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`,:6-3AG4'T)H`4,I&0P(]<T`"NK_=8'Z&@!U`!0`4`%`!0`4`%`$,LY
MC<#RR03C.:`)'8H,A2WL*`&PR>;&'QC-`#/M*\G:VP'&[M0!-0`M`!0`4`0M
M.`S`(S!>I':@!7F58A(`6!Z8H`(YA(Q`1Q[D4`2T`1RS+%C<#SZ"@`BE$N=H
M88]10!)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!!(B1J[L`S
M,>,C\A0!',IBMTC'\38.*`'-B.[CVC&X$'%`%F@`H`*`"@`H`*`"@"M=]8O]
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
F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]D`
`





#End
