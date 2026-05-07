#Version 7
#BeginDescription
Author: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Jan/23
Version: 1.1

Author: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Mar/13
Version: 1.2

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 2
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
	eraseInstance();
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

// control the width of MaleBeam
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
	eraseInstance();
	return;
}

// create arrays
double arHw[] = { 38, 44, 50, 63, 75, 100 };			//Width of hanger
double arHh[] = { 301, 298, 295, 288.5, 282.5, 270};	//Height of hanger
double arHCh[] = { 116, 113, 110, 104, 98, 85};		//Cord height of hanger
String strHn = "SABJH-" + arHw[iIndex];				//Model of hanger

// hanger dimensions
double dHw = U(arHw[iIndex]);
double dHh = U(arHh[iIndex]);
double dHCh = U(arHCh[iIndex]);  // cord height
double dHt = U(.9); 				// sheet thickness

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

// shoe cord heigh validation
Point3d ptFBase = _Beam1.ptCen()-vecUp*dFh*.5-_X0*dFw*.5; //reference point from bottomof female beam
Point3d ptUp = pt+vecUp*dHCh;//reference point from top of hanger cord height
Point3d ptFUp = _Beam1.ptCen()+vecUp*dFh*0.5-_X0*dFw*0.5;//reference point of female beam
Line ln (ptUp, vecUp);
ptFUp = ln.closestPointTo(ptFUp);
ptFBase = ln.closestPointTo(ptFBase);

if (vecUp.dotProduct(ptUp-ptFUp)>0.001|| vecUp.dotProduct(pt-ptFBase)<0.0001)
	{
	reportMessage ("\n Shoe doesn't fit here");
	eraseInstance();
	return;
	}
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
	//draw legs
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
	
		}//end if
	
	// draw
	Display disp(9);
	disp.draw(bd3);
	
	CoordSys cs(_Pt0, _X0, _Y0, _Z0); 
	cs.setToRotation(180, vecUp,_Pt0-_X0*dHt/2);
	bd3.transformBy(cs);
	disp.draw(bd3);
	
	}//end if

// draw
Display disp(9); // color grey
disp.draw(bd1);
disp.draw(bd2);
// draw on other side
bd2.transformBy(-_X1*(dHw+dHt));
disp.draw(bd2);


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
M"`$6`8H#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"YB@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`2@`H`*`"@`H`
M*`"@!"`>HH`6@`H`*`"@`H`*`"@`H`*`"@`H`2@!*`'T`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#:`'T`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0!3\^7=@$'GIB@!1=.#AD'\J`'B['="/H:`'"YC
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
"_]G#
`

#End
