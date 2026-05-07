#Version 7
#BeginDescription
provided by hsbSOFT LLC.

Modified: sr@hsb-cad.com
26/07/06
vs 1.1




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//logEndcuts
//Modified: sr@hsb-cad.com
//26/07/06
//vs 1.1

U(1,"mm");
// define UI variables
String strSide[] = {T("Selected side only"), T("Both sides")};
PropString prStrSide(1, strSide, T("Apply cuts to"), 1);
int nSide=strSide.find(prStrSide);

PropDouble dD(0, U(15, 1.25), T("Depth"));
PropInt iCourseCut(0, 12, T("Log course above which cuts stop"));


if (_bOnInsert) {
	showDialogOnce();
  _Element.append(getElement());
  _Pt0 = getPoint(T("Select the point which determines the side"));
  return;
}

// check execute conditions
if (_Element.length()==0)
	return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) 
	return;
assignToGroups(elLog);

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);
_Pt0 = csEl.ptOrg();

//Display something
double dSize = Unit(25, "mm");
Point3d ptDraw = _Pt0;
Vector3d vecDisp1=(csEl.vecX()+csEl.vecZ());
Vector3d vecDisp2=(-csEl.vecX()+csEl.vecZ());

Display dspl (1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+csEl.vecY()*dSize);
pl1.addVertex(ptDraw-csEl.vecY()*dSize);
pl2.addVertex(ptDraw-vecDisp1*dSize);
pl2.addVertex(ptDraw+vecDisp1*dSize);
pl3.addVertex(ptDraw-vecDisp2*dSize);
pl3.addVertex(ptDraw+vecDisp2*dSize);

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);

Point3d ptMid; 
ptMid.setToAverage(elLog.plOutlineWall().vertexPoints(TRUE));
Vector3d vecDir = _Pt0 - ptMid;
if (vecDir.dotProduct(csEl.vecX()) > 0)
	vecDir = csEl.vecX();
else
	vecDir = -csEl.vecX();

////////////////////////////////////////////////////
// define log height
double dLHD = elLog.dBeamHeight();
double dTongue = elLog.dTongue();
double dStopHgt = elLog.dHeightFromCourseNr(iCourseCut);

// make sweeps
int iDir = 1;
for (int iLoop = 0; iLoop < 2; iLoop++) 
{
	if (iLoop > 0) 
	{
		if(nSide==0)  //(prStrSide == T("Selected side only")) { 
		{
			break;
		}
		else 
		{
			iDir*=-1;
		}
	}
	
	
	// find wall end point
	PLine plOutline = elLog.plOutlineWall(); 
	Point3d arPtsOutline[] = plOutline.vertexPoints(TRUE);
	Point3d ptWall = arPtsOutline[0];
	for (int i=0; i < arPtsOutline.length(); i++) 
	{
		Vector3d vecComp =  arPtsOutline[i] - ptMid;
		if (vecComp.dotProduct(vecDir*iDir) > 0) 
		{
			// found it
			ptWall = arPtsOutline[i];
			break;
		}
	}
	//ptWall.vis(5);
	vecDir.normalize();

	//
	// add free profile to appropiate logs
	Line lineWall(ptWall, vecDir);
	Beam arLogs[] = elLog.beam(); 
	for (int i=0; i < arLogs.length(); i++)
	{
		Vector3d vecLog = arLogs[i].vecX();
		if (vecLog.dotProduct(vecDir*iDir) < 0)
			vecLog = -vecLog;

		double dLH = arLogs[i].dD(_ZW);

		Point3d ptLogEnd = arLogs[i].ptCen()+vecLog*arLogs[i].dL()*0.5;
	
		if (ptLogEnd.Z() >= dStopHgt) 
			continue; // no cuts needed above this height
	
		// test if free profile should be added or not 
		Vector3d vecDist = ptLogEnd - ptWall;
		vecDist = iDir*vecDir * (vecDir.dotProduct(vecDist))*iDir;
		int bAddCuts = FALSE;
		if (vecDist.length() <= U(0.1)) 
		{ // KR KR does not woek
			bAddCuts = TRUE;	
		}
		else
		if (vecDist.dotProduct(vecDir)*iDir > 0)
			bAddCuts = TRUE;
		if (!bAddCuts) 
			continue;
	
		Vector3d vecRot = vecLog.crossProduct(_ZW);
		// define Cuts
		Point3d ptTest = ptLogEnd-_ZW*(dLH*0.5-dD);
		Vector3d vecTest = (-_ZW).rotateBy(45, vecRot);
		if (abs(dLHD-dLH) < dTongue) 
		{ // only make top cut on half logs
			Cut cutBot(ptTest, vecTest);
			arLogs[i].addTool(cutBot, FALSE);
		}

		ptTest = ptLogEnd+_ZW*(dLH*0.5-(dD+dTongue));
		vecTest = _ZW.rotateBy(-45, vecRot);
		Cut cutTop(ptTest, vecTest);
		cutTop.setAutoDimInfo(TRUE);
		arLogs[i].addTool(cutTop, FALSE);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`&I#_J4_W163W*'4@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#)K8D*`"@`H`*`"@`H`*`"@`H
M`*`"@"Y:W`($;\'H#4274:9:J!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!DUL2%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`7;:XW820\]CZU#0TRS4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`_]D`
`





#End
