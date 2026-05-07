#Version 7
#BeginDescription
provided by hsbSOFT LLC.

Modified: sr@hsb-cad.com
25/07/06



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//LogElectricalDrilling
//Modified: sr@hsb-cad.com
//25/07/06
//vs 1.1

U(1,"mm");

String s1[] = {T("up to box"),T("from box"), T("continuous"), T("box only") };
PropString prStrType (0, s1,T("Mode"), 0);
int nType=s1.find(prStrType);


PropDouble dDiam(0, U(25), T("Drill diameter"));
PropDouble dDrOff(1, 0, T("Drill offset (from center of log)"));
PropInt iLogC(0, 5, T("Log course height"));



String strLoc[] = {T("Outside"), T("Inside")};
PropString prStrLoc (1, strLoc, T("Location"), 1);
int nLoc=strLoc.find(prStrLoc);


String strNy[] = {T("no"), T("yes")};
PropString prStrUseDr(2, strNy, T("Use drill instead of box"), 1);
int nYN=strNy.find(prStrUseDr);


// box props
PropDouble dBoxW(5, U(40, 2), T("Box width"));
PropDouble dBoxH(6, U(40, 4), T("Box height"));
PropDouble dBoxD(7, U(40, 2), T("Box depth"));

// select 1 element
if (_bOnInsert){
	showDialogOnce();
  	 _Element.append(getElement(T("Select wall...")));
   	//Koordinatensysteme der elemente
   	CoordSys cs = _Element[0].coordSys();
    	_Pt0 = getPoint(T("\nSelect insertion point"));
   	_Beam=_Element[0].beam();
   	return;
} //end bOnInsert

// check execute conditions
if (_Element.length()==0) 
	return;
ElementLog el = (ElementLog) _Element[0];
if (!el.bIsValid())
	 return;

// collect beams if construction was down
if (_Beam.length()<=0)
	 _Beam=_Element[0].beam();

assignToElementGroup (_Element[0]);

// define origin plane
CoordSys cs = el.coordSys(); // vecZ points against wall arrow
Vector3d vecNrml = cs.vecZ();
int bOutside = FALSE;


//Display something
double dSize = Unit(25, "mm");
Vector3d vecDip1=(cs.vecX()+cs.vecZ());
Vector3d vecDip2=(-cs.vecX()+cs.vecZ());

Point3d ptDraw = _Pt0;
Display dspl (1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+cs.vecY()*dSize);
pl1.addVertex(ptDraw-cs.vecY()*dSize);
pl2.addVertex(ptDraw-vecDip1*dSize);
pl2.addVertex(ptDraw+vecDip1*dSize);
pl3.addVertex(ptDraw-vecDip2*dSize);
pl3.addVertex(ptDraw+vecDip2*dSize);

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);


if(nLoc==0)
//if (prStrLoc == T("Outside"))
{
	bOutside = TRUE;
	vecNrml = -vecNrml;
}

double dLogW = el.dBeamWidth();
PLine pl =el. plOutlineWall();
Point3d arPts[] =  pl.vertexPoints(TRUE);  

Point3d ptSnap;
Vector3d vecTest = arPts[0]-arPts[3];
if (vecTest.dotProduct(cs.vecZ()) < 0)
{
	ptSnap = arPts[0];
	if (bOutside) 
		ptSnap =  arPts[3];
}

else 
{
	ptSnap = arPts[3];
	if (bOutside) 
		ptSnap =  arPts[0];
}

//ptSnap.vis(5);

Plane plSnap(ptSnap, vecNrml);
Vector3d vecL2R = arPts[0] - arPts[1];
vecL2R.normalize();

double dBoxZ = el.dHeightFromCourseNr(iLogC); 
dBoxZ += el.dBeamHeight()*0.5;
_Pt0 = _Pt0.projectPoint(plSnap, dDrOff+(dBoxD*0.5));
Point3d ptDr = _Pt0.projectPoint(plSnap, dDrOff+(dLogW*0.5));

//////////////////////////////////////////////////////////////////////////////////
// define box
Point3d ptH = _Pt0.projectPoint(plSnap, 0);
ptH += _ZW*dBoxZ;
//ptH.vis(1);
//cs.vecZ().vis(ptH, 2);

Vector3d vecX = _ZW.crossProduct(vecNrml);
vecX.normalize();

double dBoxH2 = dBoxH;

if(nYN==0)
{
	House hh(ptH, vecX, _ZW, vecNrml, dBoxW,dBoxH,dBoxD,0,0,1, _kFemaleSide, _kNotRound);
	hh.addMeToGenBeamsIntersect(_Beam);
}
else 
{
	Drill hh(ptH, ptH+vecNrml*dLogW*0.5, dDiam*0.5);
	dBoxH2 = dDiam;
	hh.addMeToGenBeamsIntersect(_Beam);
}

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// create drill
if(nType==3)   // (prStrType == T("box only")) 
	return;

if(nType==2) // (prStrType == T("continuous")) 
{
	Drill dr(ptDr, ptDr+_ZW*1000, dDiam*0.5);
	dr.addMeToGenBeamsIntersect(_Beam);
}
else 
	if(nType==0) // (prStrType == T("up to box")) 
	{
		Drill dr(ptDr, ptDr+_ZW*(dBoxZ+dBoxH2 *0.5), dDiam*0.5);
		Body bdDrill = dr.cuttingBody();
		Beam arToDrill[] = bdDrill.filterGenBeamsIntersect(_Beam);
		Drill dr2(ptDr, ptDr+_ZW*1000, dDiam*0.5); // huge drill
		for (int i=0; i < arToDrill.length(); i++) 
		{
		arToDrill[i].addTool(dr2);
		}
	}
else
{
	Drill dr(ptDr+_ZW*(dBoxZ+dBoxH2 *0.5), ptDr+_ZW*(dBoxZ+1000), dDiam*0.5);
	dr.addMeToGenBeamsIntersect(_Beam);	
	Body bdDrill = dr.cuttingBody();
	Beam arToDrill[] = bdDrill.filterGenBeamsIntersect(_Beam);
	Drill dr2(ptDr, ptDr+_ZW*1000, dDiam*0.5); // huge drill
	for (int i=0; i < arToDrill.length(); i++)
	{
		arToDrill[i].addTool(dr2);
	}
}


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P".LS0*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
.0`4`%`!0`4`%`!0`_]D`
`







#End
