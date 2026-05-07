#Version 7
#BeginDescription
Modified: sr@hsb-cad.com
26/07/06
vs 1.1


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
//logWallOverhangs
//Modified: sr@hsb-cad.com
//26/07/06
//vs 1.1


U(1,"mm");

// define UI variables
PropInt iStartHgt(0, 7, T("Start course"));
String strSide[] = {T("Selected side only"), T("Both sides")};
PropString prStrSide(1, strSide, T("Extend log wall on"), 0);
int nSide=strSide.find(prStrSide);

PropDouble dDelta(0, U(150, 12), T("Delta"));

if (_bOnInsert) {
_Element.append(getElement());
_Pt0 = getPoint("Select the point which determines the side");
return;
}


// check execute conditions
if (_Element.length()==0) 
	return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid())
	return;

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);
_Pt0 = csEl.ptOrg();
Point3d ptMid;
ptMid.setToAverage(elLog.plOutlineWall().vertexPoints(TRUE));
Vector3d vecDir = _Pt0 - ptMid;
char cSide = 'L';
if (vecDir.dotProduct(csEl.vecX())>0) 
	cSide = 'R';

// calculate a new set of points to serve as right contour
double dStep = elLog.dVisibleHeight() + elLog.dGap();
Point3d pnts[0]; // initial array lengthth 0
Point3d pt = _PtW;// reference point is 0,0,0
pnts.append(pt); 
pt += _XW*dDelta;// go to the right
pnts.append(pt); 
pt += _YW*2*dStep+_XW*dStep; // go up 2 logs
pnts.append(pt); 

if (cSide=='L')
	elLog.setContourPtsLeft(pnts, elLog.dHeightFromCourseNr(iStartHgt));
else 
{
	elLog.setContourPtsRight(pnts, elLog.dHeightFromCourseNr(iStartHgt));
}

// extend other side
if(nSide==1)  //(prStrSide == T("Both sides"))
{
	if (cSide=='L')
		elLog.setContourPtsRight(pnts, elLog.dHeightFromCourseNr(iStartHgt));
	else
		elLog.setContourPtsLeft(pnts, elLog.dHeightFromCourseNr(iStartHgt));
}
assignToGroups(elLog);

//Display something
double dSize = Unit(25, "mm");
Vector3d vecDip1=(csEl.vecX()+csEl.vecZ());
Vector3d vecDip2=(-csEl.vecX()+csEl.vecZ());
Point3d ptDraw = _Pt0;
Display dspl (1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+csEl.vecY()*dSize);
pl1.addVertex(ptDraw-csEl.vecY()*dSize);
pl2.addVertex(ptDraw-vecDip1*dSize);
pl2.addVertex(ptDraw+vecDip1*dSize);
pl3.addVertex(ptDraw- vecDip2*dSize);
pl3.addVertex(ptDraw+ vecDip2*dSize);

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);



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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
<`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`


#End
