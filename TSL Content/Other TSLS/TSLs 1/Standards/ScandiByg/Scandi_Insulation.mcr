#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
08.07.2010  -  version 2.8








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 8
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
*Version 1.0   01.Dec.2005   th@hsbCAD.de
*   - creates insulation in zone 0 of elements
*   - display of symbol of insulation in planview
*   - color of display dependent from sublabel contents
*     L = Loose Insulation = Yellow
*     else factory fitted = Magenta
*
*Version 1.1   01.Dec.2005   th@hsbCAD.de
*   - dependency added to secure labeling process
*   - color of display is now dependent from name
*     Loose Rigid =  Yellow
*     Factory Rigid = Magenta
*   - invalid labeling will be removed
*
*Version 1.2   19.Dec.2005   th@hsbCAD.de
*   - Insulation will be created in zone -5
*
*Version 1.3   09. Jan. 2006   th@hsbCAD.de
*   - tsl instance will be assigned to element group
*
*Version 1.4   04. Apr. 2006   th@hsbCAD.de
*   - error behaviour enhanced if entities are deleted
*
*Version 1.5   06. Apr. 2006   mk@hsb-cad.com
*   - Sublabel set to insulation
*
*Version 1.6   14. May. 2006   th@hsbCAD.de
*  - deletes all existings sheets in zone -5 on insert
*   - duplicate behaviour suppressed
*
*v1.7: 26-Jan-2007: David Rueda (dr@hsb-cad.com): 
*       - Tolerance distance increased 5 mm for extractContactFaceInPlane() in every beam ( finds beams 
*         which are not touching insulation plane ).
*       - User has now the ability to reduce (only) overall width and heigth of all sheets of insulation. (0 to 10 mm)
*         This last issue works only on insertion. If user wants to change width and height reduction must re-insert the tsl.
*       - "Diagonal line, show text" (yes/no) property added
*
*v1.8: 31-Jan-2007: David Rueda (dr@hsb-cad.com): 
*       - Sheets material changed from "TW55" to "PIR Insulation". 
*
*v: 1.9 Show diagonal and dimension text Date: 03/Feb/2006  Author: Alberto Jena (aj@hsb-cad.com)
*
*v: 2.0 Erase diagonal on model space Date: 06/Feb/2006  Author: Alberto Jena (aj@hsb-cad.com)
*
*v: 2.1 Fix issue with angle sheets Date: 20/Feb/2006  Author: Alberto Jena (aj@hsb-cad.com)
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 01.04.2009
* version 2.2: 	Release Version for UK Content
*				Remove the Insulation Label
*				Add a hatch Pattern when is view from Top
*				Allow to run from the palette
*
* date: 00.06.2009
* version 2.3: 	Add Display in diferent Views
*				Bugfix with the join of the profiles of the beams
*
* date: 28.07.2009
* version 2.4: 	Add Display Rep Option
*
* date: 07.09.2009
* version 2.5:	BugFix with shape of the frame (planeProfile)
*
* date: 22.02.2010
* version 2.6:	Add and ability to put a diferent insulation on the connections
*
* date: 24.04.2010
* version 2.7:	Check if the width or the height of the insulation is less than the minimun width
*
* date: 08.07.2010
* version 2.8:	BugFix loading the catalog when run from the pallette
*/

//basics and props
U(1,"mm");

String sArNY[] = {T("No"), T("Yes")};

String strName[]={"Fbatts 605x1000x30 MM","Fbatts 560x960x45 MM","Fbatts 560x960x70 MM","Fbatts 455x1000x70 MM","Fbatts 570x1000x95 MM","Fbatts 455x1000x95 MM","Fbatts 415x1000x95 MM","Fbatts 570x1000x120 MM","Fbatts 415x1000x120 MM","Fbatts 570x1000x145 MM","Fbatts 415x1000x145 MM","Fbatts 570x960x170 MM","Fbatts 570x1000x195 MM","Fbatts 415x1000x195 MM","Fbatts 570x960x220 MM","Fbatts 415x1000x70 MM","Fbatts 415x1000x170 MM","Fbatts 415x1000x50 MM","A-batts 1000x360x95  MM","A-batts 1000x360x220 MM","A-batts 1000x260x220 MM","A-batts 1000x450x220 MM","A-batts 1000x430x175 MM","A-batts 1000x430x125 MM"};

PropString sName1 (0, strName, T("Insulation Name"));

PropString sExtraName1 (1, "", T("Other Insulation Type"));
sExtraName1.setDescription("If you select ''Other Insulation Type'' in the Insulation Name then the name that you type here will be set in the Insulations Sheets");

PropDouble dThick1(0, U(90), T("Insulation Thickness"));


PropString sName2 (2, strName, T("Insulation Name for Connections"));

PropString sExtraName2 (3, "", T("Other Insulation Type for Connections"));
sExtraName2.setDescription("If you select ''Other Insulation Type'' in the Insulation Name for Connections then the name that you type here will be set in the Insulations Sheets");

PropDouble dThick2(1, U(90), T("Insulation Thickness for Connections"));


PropDouble dMinWidth(2, U(20), T("Minimal width/height"));
dMinWidth.setDescription("Any Insulation Sheet smaler that this value wont be created");

PropDouble dWDecrease(3, 0, T("Decrease width of insulation"));
dWDecrease.setDescription("Decrease overall width of all insulation sheets");

PropDouble dHDecrease(4, 0, T("Decrease height of insulation"));
dHDecrease.setDescription("Decrease overall height of all insulation sheets");

PropString sDisplay(4,sArNY,T("Display Hatch Pattern"), 1);
PropString pHatchPattern(5, _HatchPatterns, T("Hatch Pattern"));
PropDouble dHatchScale(5, U(7.5), T("Hatch Scale"));
PropDouble dAngle(6, 0, T("Hatch Angle"));
PropInt nColor(0, 51, T("Hatch Color"));

PropString sDimStyle(6,_DimStyles,T("|Dimstyle|"));

//Entity ent = _ThisInst;
//ent.dispRepNames();
PropString pDispRep(7,"",T("|Show Only In Disp Rep Name|"));

//on insert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	else
		setPropValuesFromCatalog(_kExecuteKey);
}

//if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

String sInsulationName1=sName1;
if (strName.find(sName1)>(strName.length()-2))
	sInsulationName1=sExtraName1;
	
String sInsulationName2=sName2;
if (strName.find(sName2)>(strName.length()-2))
	sInsulationName2=sExtraName2;

int bDisplay = sArNY.find(sDisplay,0);

if(_bOnInsert)
{
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	// declare tsl props
	TslInst tsl;
	String strScriptName=scriptName();
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Element lstElements[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dThick1);
	lstPropDouble.append(dThick2);
	lstPropDouble.append(dMinWidth);		
	lstPropDouble.append(dWDecrease);
	lstPropDouble.append(dHDecrease);
	lstPropDouble.append(dHatchScale);
	lstPropDouble.append(dAngle);
	
	lstPropInt.append(nColor);
	lstPropString.append(sName1);
	lstPropString.append(sExtraName1);
	lstPropString.append(sName2);
	lstPropString.append(sExtraName2);
	lstPropString.append(sDisplay);
	lstPropString.append(pHatchPattern);	
	lstPropString.append(sDimStyle);
	
	Map mpToClone;
	mpToClone.setInt("nExecutionMode", 1);
	
	for( int e=0; e<_Element.length(); e++ )
	{
		Element el = _Element[e];
	
		lstElements.setLength(0);
		lstElements.append(el);
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModel, mpToClone);
	}
	
	eraseInstance();
	return;
}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(51);


if (_bOnElementConstructed)
{
	_Map.setInt("nExecutionMode", 1);
}

String strChangeEntity = T("Reapply Insulation Sheets");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	_Map.setInt("nExecutionMode", 1);
}

// declare standards
	if (_Entity.length() < 1)
	{
		eraseInstance();
		return;	
	}
	
	Element el = (Element) _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	setMarbleDiameter(U(0.1));
	//Plane pn(ptOrg-vz*U(1), vz);
	Plane pn(ptOrg, vz);

	Beam bm[]=el.beam();
	
	if (bm.length()<1)
		return;
	
	double dElHeight=abs(el.dPosZOutlineBack());
	
//Execution Mode
	int nExecutionMode=0;
	if (_Map.hasInt("nExecutionMode"))
	{
		nExecutionMode=_Map.getInt("nExecutionMode");
	}

//Find Another TSLs that could have areas that doesnt need to have Insulation and erase if exist anothet insulation TSL and it's not this instance
	PLine plToAvoid[0];
	
	TslInst tlsAll[]=el.tslInstAttached();
	for (int i=0; i<tlsAll.length(); i++)
	{
		String sName = tlsAll[i].scriptName();
		if (sName == scriptName() && tlsAll[i].handle()!= _ThisInst.handle())
		{
			tlsAll[i].dbErase();
		}
		if (sName=="hsb_Vent")
		{
			Map mp=tlsAll[i].map();
			if (mp.hasPLine("noinsulation"))
				plToAvoid.append(mp.getPLine("noinsulation"));
		}
	}

// collect opening pp's
	PlaneProfile ppOp(cs);
	//PlaneProfile ppTemp(cs);
	Opening op[0];
	op = el.opening();
	for (int i = 0; i < op.length(); i++)
	{
		PlaneProfile ppTemp(cs);
		ppTemp.joinRing(op[i].plShape(), FALSE);
		ppTemp.shrink(- U(5));
		ppOp.unionWith(ppTemp);
	}
	for (int i = 0; i < plToAvoid.length(); i++)
	{
		PlaneProfile ppTemp(cs);
		ppTemp.joinRing(plToAvoid[i], FALSE);
		ppTemp.shrink(- U(5));
		ppOp.unionWith(ppTemp);
	}
	//ppOp.vis(1);
	
// get PP of element
	PlaneProfile pp(cs);
	Beam bmRotate[0];
	PlaneProfile ppRotateBeam(cs);
	Vector3d vxRot=vx;
	vxRot=vxRot.rotateBy(30, vz);
	vxRot.vis(_Pt0);
	for (int i = 0 ; i < bm.length(); i++)
	{
		PlaneProfile ppBm(cs);
		//PlaneProfile ppBmContour(cs);
		ppBm = bm[i].realBody().extractContactFaceInPlane(pn, dThick1);
		
		if (bm[i].dD(vz)<bm[i].dD(vxRot))
		{
			bmRotate.append(bm[i]);
			PlaneProfile ppRot(cs);
			ppRot = bm[i].realBody().extractContactFaceInPlane(pn, dThick1);
			ppRot.transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
			ppRot.shrink(-U(2));
			ppRotateBeam.unionWith(ppRot);
			//reportNotice("TRUE");
		}
		
		//PLine pl = plAll[0];
		ppBm.transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
		//int a=ppOutline.joinRing(pl, FALSE);

		ppBm.shrink(-U(2));
		pp.unionWith(ppBm);
	}
	pp.shrink(U(2));
	ppRotateBeam.shrink(U(2));
	pp.unionWith(ppOp);
	pp.vis();
	ppRotateBeam.vis(1);
		
	int nSpecialSheet[0];
// find outer contour
	//PLine plContour;
	PLine plAllContour[] = pp.allRings();
	int nIsOp[]=pp.ringIsOpening();
	for (int i=0; i<plAllContour.length(); i++)
	{
		nSpecialSheet.append(FALSE);
	}

//PLine of Special Insulation Type
	PLine plContourSheet2[] = ppRotateBeam.allRings();
	int nIsOpSheet2[]=ppRotateBeam.ringIsOpening();
	for (int i=0; i<plContourSheet2.length(); i++)
	{
		plAllContour.append(plContourSheet2[i]);
		nIsOp.append(TRUE);
		nSpecialSheet.append(TRUE);
	}


	
//Increase or decrease sizes due to properties
	PLine plInsulation[0];
	int nSpecial[0];
	for(int i=0;i<plAllContour.length();i++)
	{
		if (nIsOp[i]==FALSE)
			continue;
			
		Point3d ptAllExtremeFromEveryRing[0];
		ptAllExtremeFromEveryRing=plAllContour[i].vertexPoints(TRUE);
		Point3d ptCenter;
		ptCenter.setToAverage(ptAllExtremeFromEveryRing);
		for(int j=0;j<ptAllExtremeFromEveryRing.length();j++)
		{
			if ((ptAllExtremeFromEveryRing[j]-ptCenter).dotProduct(vy)<0)
			{
				ptAllExtremeFromEveryRing[j]=ptAllExtremeFromEveryRing[j]+vy*dHDecrease;
			}
			else
			{
				ptAllExtremeFromEveryRing[j]=ptAllExtremeFromEveryRing[j]-vy*dHDecrease;
			}
			if ((ptAllExtremeFromEveryRing[j]-ptCenter).dotProduct(vx)<0)
			{
				ptAllExtremeFromEveryRing[j]=ptAllExtremeFromEveryRing[j]+vx*dWDecrease;
			}
			else
			{
				ptAllExtremeFromEveryRing[j]=ptAllExtremeFromEveryRing[j]-vx*dWDecrease;
			}
		}
		
		PLine plNewRing(vz);
		for(int j=0;j<ptAllExtremeFromEveryRing.length();j++)
		{
			plNewRing.addVertex(ptAllExtremeFromEveryRing[j]);
		}
		plNewRing.close();
		
		//plNewRing.transformBy(vx*U(4000));
		plNewRing.vis(3);
		//Replacing older ring
		plInsulation.append(plNewRing);
		nSpecial.append(nSpecialSheet[i]);
	}

	if (nExecutionMode)
	{
		// workaround for duplicates
		Sheet sh5[0];
		sh5 = el.sheet(-5);
		for (int i = 0; i < sh5.length(); i++)
			sh5[i].dbErase();
		
		for (int i = 0 ; i < plInsulation.length(); i++){
			double dThickness=dThick1;
			String sNameIns=sInsulationName1;
			if (nSpecial[i]==TRUE)
			{
				dThickness=dThick2;
				sNameIns=sInsulationName2;
			}
			PlaneProfile ppSingle (cs);
			ppSingle.joinRing(plInsulation[i], FALSE);
			LineSeg ls = ppSingle.extentInDir(vx);
			if (abs(vx.dotProduct(ls.ptStart() - ls.ptEnd())) > dMinWidth && abs(vy.dotProduct(ls.ptStart() - ls.ptEnd())) > dMinWidth)
			{
				//create sheet
				Sheet sh;
				sh.dbCreate(ppSingle, dThickness, -1);		
				sh.setColor(nColor);
				sh.setName(sNameIns);
				sh.setMaterial("Insulation");
				sh.assignToElementGroup(el, TRUE, -5, 'Z');
							
				_Sheet.append(sh);		
			}
		}
	}

// loop each insulation area again to find tooling beams
	Beam bmBc[0];	
	for (int i = 0 ; i < plAllContour.length(); i++)
	{	
		PlaneProfile ppSh(cs);
		ppSh.joinRing(plAllContour[i], FALSE);		
		//ppSh.shrink(U(5));
		for (int b = 0 ; b < bm.length(); b++){	
			PlaneProfile ppBm = bm[b].realBody().extractContactFaceInPlane(pn, el.zone(0).dH());
			ppBm.intersectWith(ppSh);
			if (ppBm.area()/(U(1)*U(1)) > U(10))
				bmBc.append(bm[b]);
		}
	}

// create toolings
	for (int b = 0 ; b < bmBc.length(); b++){
		BeamCut bc(bmBc[b].ptCen(),bmBc[b].vecX(),bmBc[b].vecY(),bmBc[b].vecZ(), bmBc[b].dL(), bmBc[b].dW(), bmBc[b].dH(),0,0,0); 
		bc.addMeToGenBeamsIntersect(_Sheet);
	}
	
//Display of the Hatch pf the Insulation
	Display dpHatch(nColor);
	Hatch hatch(pHatchPattern ,dHatchScale);
	hatch.setAngle(dAngle); 
	dpHatch.addViewDirection(vy);
	
	Display dpTop(nColor);
	dpTop.dimStyle(sDimStyle);
	dpTop.addViewDirection(vy);
	dpTop.showInDispRep(pDispRep);
	Display dpFront(nColor);
	dpFront.dimStyle(sDimStyle);
	dpFront.addHideDirection(vy);
	dpFront.showInDispRep(pDispRep);
	
	Plane pln(ptOrg, vy);
	if (bDisplay)
	{
		for( int i=0; i<_Sheet.length(); i++ ){
			Sheet sh = _Sheet[i];
			Body bdSh=sh.realBody();
			//bdBm.vis();
			PlaneProfile ppBm=bdSh.shadowProfile(pln);
			PlaneProfile ppInsu=bdSh.shadowProfile(pn);
			ppBm.shrink(U(1));
			
			LineSeg ls=ppInsu.extentInDir(vx);
			
			dpHatch.draw(ppBm, hatch);
			
			dpFront.draw("Insulation", ls.ptMid(), vx, vy, 0, 0);
			dpTop.draw("Insulation", ls.ptMid()-vz*dThick1*.5, vx, -vz, 0, 0);
		}
	}

// assigning
	assignToElementGroup(el,TRUE, -5, 'I');

_Map.setInt("nExecutionMode", 0);
















#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`>`!X``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`BA!FL#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHII=%."R@^YH`=13?,C_OK^=0-J%DC%7N[=6'4&4`C]:=F*Z+-%5?[2L/
M^?VV_P"_J_XTQ]8TR,X?4K-3Z&=1_6GRR[!S+N7:*H?VWI/_`$%++_P(3_&C
M^V])_P"@I9?^!"?XT<DNPN:/<OT5GG7=(4<ZK8@>]PG^-)_PD&C?]!>P_P#`
ME/\`&CDEV#GCW-&BL[_A(-&_Z"]A_P"!*?XT?\)!HW_07L/_``)3_&CDEV#G
MCW-&BL[_`(2#1O\`H+V'_@2G^-'_``D&C?\`07L/_`E/\:.278.>/<T:*SO^
M$@T;_H+V'_@2G^-'_"0:-_T%[#_P)3_&CDEV#GCW-&BLX:_HQ.!JU@3_`-?*
M?XT[^V])_P"@I9?^!"?XT<DNP<\>Y?HJA_;>D_\`04LO_`A/\:/[;TG_`*"E
ME_X$)_C1R2[!S1[E^BJO]IV!_P"7VV_[^K_C1_:5A_S^VW_?U?\`&EROL/F7
M<M45&D\,BADE1E/0A@0:=YD?]]?SI6'<=1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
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
M:&52M"&[/2KN_M+"$RW=Q%!&.\C`?E7(:E\2M.MR4L+>2Z;^\WR)^O/Z5YE<
MW=Q>S&:ZGDFD/5I&+']:AKOIX""^-W..>+D_AT.EU'QUKFH95;@6T9&-L`V_
MKU_6N=EFEN)6EFD>21NK.Q)/XFF45V1A&'PJQRRG*6["BBBJ$%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!JZ?XCU?2
M\"TOY50<"-CN7'T/`KK=-^)T@(34[(,/^>EN<'_OD_XUY[164Z%.?Q(TA6G#
M9GNNF>(])U<#[)>QL_\`SS;Y7'X&M6OG4$@@@X(KI=(\<:QI>U'F^UP#JDYR
M?P;K_.N&I@&M8,ZH8Q?;1[+17,Z+XXTG5BL3R?9;DX'ERG`)]FZ'^==,#D9'
M2N&<)0=I*QV1G&2O%A1114%!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`445ROB7QK9Z('M[?;<WN/N@
M_+&?]H_T_E5PIRF^6*)G.,%>1T%_J-II=JUS>SK#$.[=SZ`=S7G.N_$6ZN2\
M&DH;>+IYS<N?IV'?W^E<EJ>K7NL71N;V=I'/0=%4>@':J5>I1P48:SU9Y]7%
M2EI'1#Y)9)I&DE=GD8Y9F.23[FF445VG*%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!71:'XRU312L?F?:;4<>3*>@_V3VZ?3VKG:*F<(S5I*XXR<7=,]OT/Q3IN
MO(!!+Y=P!EH)#AA]/7\*VZ^=XY'AD62-V1U.593@@^H-=_X;^(31E;76B73H
MMR!R/]X=_K_^NO-KX)Q]ZGJ=]+%)Z3/2:*9%+'/$DL3K)&XRKJ<@CU!I]>>=
M@4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!2$A023@#J32.ZQH7=@JJ,DGM7EGC#QG)J3R:?ITA6S^[(XZR^WT_G].N
MU&C*K*R,JM6--79>\5^/2QEL-&DPO*R72]_4)_C^7K7GI)8DDDD]2:2BO:I4
MHTHVB>74J2J.\@HHHK0@****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`.@\-^*[SP_,%!,UFQ^>$GI[KZ'^?ZUZ[I>JVFL627=G*'C;@CNI]".Q
MKP*M30M=O-`OQ<VS90X$L1/RR#T/OZ'M7)B<*JGO1W.BAB'#1['NU%9^C:S:
M:Y8+=VC':3AE;[R-Z&M"O':<79GIIIJZ"BBBD,****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`H)P,GI17$>//%!T^`Z7928NI5_>NIYC4]O8
MG^7X5I2IRJ24414FH1YF8_CCQ>;MY-)T]R+=3MGD'_+0_P!T>WKZ_3KPE%%>
M[2IQIQY8GDU)N<N9A1115D!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`&IH6NW6@:@MS;G*'`EB)XD7T/OZ'M7M.EZI;:O81WE
MJ^Z-QR#U4]P?>O`JZ#PGXDE\/ZC\Y+64Q`F3KC_:'N/Y5R8K#^T7-'<Z,/6Y
M'9['M5%,BECGB26)U>-P&5E.00>XI]>,>H%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1103@9/2@#+\0:S%H6D2WDG+_=B3/WG/0?U^@KP^ZNIK
MVZEN;B0R32L6=CW-=#XWU[^V-9:*)LVMME$P>&;NW]/P]ZYBO:PE'V<+O=GE
MXBKSRLMD%%%%=1SA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`>B?#SQ&=W]BW3Y!RUNQ_5?ZC\:]&KYXBE>"9)8
MF*R(P96'4$<@U[AX;UE-=T6&[&!*/DE4?PN.O^/XUY6-H<K]HMF>AA:MUR,U
MZ***X#L"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N:\;:W_9&A.L3XN;
MG]W'@\@=V_`?KBNEKQOQUJYU/Q%+&C$P6O[I!DXW#[QQ]>/P%=.$I>TJ*^R,
M,14Y(:;LYFBBBO;/*"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"NJ\":W_9>N+;R-BWNR(VSV;^$_F<?C
M[5RM*"5(()!'0BIJ04XN+ZE0DXR4D?1-%8WA?5AK.@6]R6!F`V2CCAQUX'3/
M7\:V:^?E%QDXOH>S&2DKH****D84444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&9X
M@U/^R-"N[W/SHF$XS\QX'ZFO"22Q))))Y)->C?$[4<1V>FHPRQ,T@SSQPO\`
M[-^5><5[&!I\M/F[GF8N?-.W8****[#F"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#N/AKJOV?5)
MM-=OW=RN]`3_`!KZ?49_*O4J^?M.O9-.U&WO(OOPR!P,]<'I^/2O?895G@CF
MC(*2*&4CN",UY./I\LU)=3T<).\>7L24445PG6%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!114%[<I9V-Q<N<)#&SGZ`9H2N[`W8\;\9ZA_:'BF\<$E(F\E,CH%X/ZY
M/XU@4Z21I9&D<EG<EF)[DTVOHH148J*Z'B2ES-L****H04444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%>R>`]0^W>%K=2Q,EL3"W'IR/_`!TBO&Z[_P"&%]MO+ZQ).'02J.P(.#_,
M?E7+C8<U)OL=&%ERU+=STNBBBO%/4"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KG?'%
MV;3PE>$-AI=L0]\D9'Y9KHJX7XGW(32;*V[R3E_P5<?^S"ML/'FJQ1E6=J;9
MY?1117O'D!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%;_@N[^Q^++%BQ"R,8CCON&!^N*P
M*FM9VM;R"X3[T4BN/J#FIG'FBX]QQERR3/H2BD5@ZJPZ$9%+7SI[84444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%>8_%"?=J5A;X^Y"S_`/?1Q_[+7IU>1_$>82^*=@_Y
M96Z(>?<M_6NO!*]8YL6[4SD:***]D\P****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`]
MX\/3_:?#NG2YR3;("?<*`?U%:5<UX"E$O@^S&02C.I]OG)_D172U\_57+.2\
MSV:;O!,****S+"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"O%O'$GF>,+\@@@%%X]D45[37A'
MB*0R^)-3<][F0<^@8BN_+U[[?D<>,?NI&91117JGGA1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!15ZRT?
M4M1Q]CL9Y@3C<J';^?2MVU^'FO7`S)'!;C_IK+G_`-!S42JPC\3*C3G+9'*4
M5Z%;_"Z0@&YU1%/=8X2?U)'\JU(OAGI"`>;<WDAP,X90"?\`OFL'C**ZFJPU
M5]#RFBO98O`7AV,#-DTA'=IGY_(BKD/A308!A-*MC_OKO_GFLWCZ?1,M8.?5
MH\.HKWI="TA,;=*LA]+=/\*LQV=K"28K:%">I5`*EY@ND2E@GU9\^4H1F^ZI
M/T%?1"JJ_=4#Z"EJ?[0_N_C_`,`KZE_>_`^=_*D_N-^5'E2?W&_*OHBBC^T/
M[OX_\`/J7][\#YW\J3^XWY4A!!P00:^B:*/[0_N_C_P`^I?WOP/G6BOH@HC'
M)52?<56DTO3Y<^98VSY.3NA4Y_2FLP76/XB>"?\`,>`45[PWA_1G^]I-B?\`
MMW7_``JI-X-\/3DE]+B!/]QF3^1%4LPAU3)>#GT9XE17L,_P]\/RC"030GUC
MF)_]"S6?/\,-.93]GOKJ-O\`IH%<?H!6BQU)DO"5$>745WMS\+[Q!FUU&"4^
MDB%/Y9K&N_`OB"TW$68G4?Q0N&S^'7]*UCB*4MI&3HU%NCFZ*EN+6XM)/+N8
M)(7Z[9$*G]:BK:]S,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`]6^&<N[P]<1DC*7+<9Z`JO_`->NTKSO
MX6R\:I$3_P`\V`_[Z!_I7HE>'BE:M(];#N])!1117.;!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%``3@9/2OGJXE,]S+,QR9'+$_4YKWO4I_LNEW=P.L4+O^2DU\_UZ>7KXGZ'
M!C7\*"BBBO1.(****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@"S86%SJ=Y':VL9>5SP.P'J?:O5=!\":=I<:2WB+>7
M6,DR#**?9>GXFD\!Z$FFZ,E[(H-U=J')[JG8?ES76UY.*Q4I2<(/0]'#X=)<
MTMQ``HP!@>U+117"=84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`075I;7L)ANH(YHSU610PKS[Q+\/1%&]WHP8A>6MB<G'?:?Z'_
M`.M7I%%:TJTZ3O%F=2E&HM3YUZ?6BNU^(>A+8:@FI6Z;8;HD2`#`$G7]1_(U
MQ5>Y2J*I!21Y,X.$G%A1115DA1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110!VOPRE*Z_<Q=GMB?Q#+_B:]5KQOP#,8O%]H
MN>)%=#_WR3_05[)7CXY6J_(]+".],****XSJ"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`,?Q7
M.+?PKJ3GO`R=<?>^7^M>&U[)X^E$?A"Z7.#(T:CW^8'^E>-UZV`7[MOS/-QC
M]]+R"BBBNXY0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`*GL;?[9?VUMG'G2K'GTR0/ZU!6QX4@-QXJTU!VG#_\`?/S?
MTJ9OEBV.*O)(]P10B*BC"J,"G445\Z>V%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`<_XVL_MOA2]``+1`3+GMM.3^
MF:\5KW_5;<W6D7MN!DRP.@'N5(KP"O5R^7N-'G8Q>\F%%%%=YR!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!K^%YS;^*
M--D!QFX5"?9CM/\`.O<Z^?+&<VM_;7`ZQ2J_Y$&OH.O+S!>]%G?@GHT%%%%>
M>=H4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110!Q7Q-D"^'K:/(RUT#U[!6_Q%>55Z-\4I2$TR+L
M3(Q_\=_Q-><U[6"5J*/*Q3O584445U&`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%=-X!B,GB^U;&1&LC'_`+Y(_K7,
MUVGPS3=XBN'[+:M^K+6.(=J4O0THJ]1'JU%%%>">P%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`(0&!!Z&OGJ>,PSR
M1'JC%3^!KZ&KP;7T\OQ%J:GM=2_^A&O1R]ZR1Q8U:)F=1117IG`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7T%8SBY
MT^VG`P)8E<?B`:^?:]T\,3"?POIC@D@6Z+^*C!_E7GY@O=BSLP;]YHUJ***\
ML]`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`\M^)TQ;6K.#/"6^[&>A+'_P")%</75_$.<R^+
M)$_YXQ(GZ;O_`&:N4KWL,K4HGCUW>HPHHHK8S"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KT'X6Q@W.I2X.52-1^);_
M``KSZO2OA='BTU*7^\Z+T]`?\:YL8[47_74WPR_>H]`HHHKQ#U0HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KQ+QE
M$(O%VHJ.AD#?FH/]:]MKQOQ\A3QA=M_?6-O_`!P#^E=V`?[QKR.3&?`O4YFB
MBBO6/."BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`KV7P%*)/!]F,@E#(IQV^<G^M>-5ZO\-)"_AN9#GY+I@/IM4_XUQX
MY7I?,Z<([5#LZ***\<],****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\2\93"?Q=J+C.!($_P"^
M5`_I6%5_7)1-K^HR`@AKF0@CH1N-4*^BIJT$O(\6;O)L****HD****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O5?ADN/#
MMRWK=M_Z`M>55ZW\-TV^%R<_>N'/Z`?TKDQW\(Z,)_$.OHHHKQCU`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KR7
MXDH%\3QL!@O;(2?7EA_2O6J\K^)P_P"*@M6];4#_`,?:NS`_Q3FQ?\,XFBBB
MO8/,"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`KTGX72DV^IPYX5XV'XAA_05YM7>?"^?;J=_!V>%7_[Y;'_`+-7/BU>
MBS;#NU5'IU%%%>&>L%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4C':I8]`,TM4]6E-OHU],"08[>1P
M0<8PI--*[L)NRN>!R.9)&<]6))S3:**^C/$"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*]E\!+CP?9G&,M(?K\
MYKQJO:?`PV^#=/'LY_\`(C5Q8_\`AKU.K!_Q'Z'0T445Y!Z04444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5YE\4(V&
MH:?)_"T3*/J"/\17IM><?%('S-*/;$O_`+)75@_XR.?%?PF>>4445[1Y8444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%=
M?\-Y1'XH*G.9+=U&/J#_`$KD*Z+P-)Y?C&PST)=?S1JRKJ]*7H:4G:HO4]HH
MHHKP#V`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"L;Q9/Y'A74G/>$I_WU\O\`6MFN9\?2"/P?=J6P
M7:-1[_.#_2M**O4BO-$57:#?D>-T445]`>,%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5[9X,3R_"&G#.<H3^;
M$_UKQ.O</"2,GA330PP3"#^!Y'\ZX<P_AKU.O!_&_0VJ***\D]$****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*\[^*
M8^72CV!E'_H%>B5Y[\4_]5I?^]+_`.RUTX3^-'^NAAB?X3_KJ>;T445[9Y04
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%:GAN3RO$VF-G'^DQC\V`_K675BPF-MJ-M..L<J./P(-*:O%H<79IGT%1117
MSA[84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!7&?$N0IX;@09^>Z4'Z;6-=G7`?%&8K9Z;#DX>1W(S
MZ`#_`-FKHPJO6B8XAVI,\THHHKW#R0HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"O=O#?\`R+.E_P#7K'_Z"*\)
MKW;PW_R+.E_]>L?_`*"*X,P^!'9@_B9J4445Y1Z`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5P'Q14&STYNXD<?F
M!_A7?UP/Q1_X\-/_`.NK?R%=&$_C1,,3_"9YG1117N'E!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?0T$HFMXI
M5.0Z!@<>HS4E9V@/YGAW3'[FUCS_`-\BM&OG)*S:/;B[I,****0PHHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`*\T^*,H:]TZ'ND;L?Q('_LIKTNO*/B8Q;Q)`O9;5?\`T)JZ\$KUD<V*?[MG
M&4445[)Y@4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!7NWAO_D6=+_Z]8__`$$5X37NWAO_`)%G2_\`KUC_`/01
M7!F'P([,'\3-2BBBO*/0"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"N!^*/\`QX:?_P!=6_D*[ZN!^*/_`!X:?_UU
M;^0KHPO\:)AB/X3/,Z***]P\H****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@#VWP;,9O".G.3DB,IR<_=8C^E;M<Q
M\/Y1)X0ME&<QO(IS_O$_UKIZ^?K*U22\V>Q2=X+T"BBBLS0****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O&_
M'\F_QA=K_<6-?_'`?ZU[)7B'C"83^+=2<8XEV<'^Z`O]*[L`OWC?D<F,?N)>
M9B4445ZQYP4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!7NWAO\`Y%G2_P#KUC_]!%>$U[GX6D$OA;3&`QBW5?R&
M/Z5P9A\"]3KP?Q,UZ***\H]$****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`*X#XHL!9:<N?F,CD#Z`?XUW]>>_%/_5:
M7_O2_P#LM=.$_C1_KH88G^$SS>BBBO;/*"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`]6^&;[O#DZ_W;IO_`$%:
M[2N!^%TI:QU&')PDJ-CZ@C_V6N^KP\4K5I'K8=WI(****YS8****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O!
MM>?S/$.I/ZW4O_H1KWFOGF>3S;B23CYW+<>YKT<O6LF<6->B1'1117IG`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`5[?X0_Y%+3?^N7]37B%>U>"/^1.T_P#W7_\`0VKAQ_\`#7J=>#^-^AT%
M%%%>2>B%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%>=_%,X72AZF4_P#H%>B5YS\4V^?2E[`2G_T"NG!_QH_UT,,3
M_"?]=3SNBBBO;/*"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`]"^%L@$^IQYY98V`^A;_&O2*\K^&4F-?NDSPUJ
M3^3+_C7JE>+C5:LSU,*_W2"BBBN4Z`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`@O)1!93S$9$<;,1G'09KY
M\KWGQ`^SPYJ;>EK+_P"@FO!J]3+U[LF>?C'JD%%%%>@<84444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7L_@0@^#
M;#V\P'_OXU>,5[%\/I`_A&W4`YCDD4_]]$_UKBQ_\)>IU8/^)\CJ****\@](
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`*\S^*$C&_P!/C.-JQ,P^I(_P%>F5Y7\3FSK]JOI:@_\`C[?X5UX)?OD<
M^*_ALXFBBBO9/+"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`ZSX=3>5XJ5./WL#IS^#?TKUZO%_`K[/&5AZ'S!_
MXXU>T5Y&/7[U>AZ6#?[OYA1117$=04444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`8?C&4P^$M18$@F,+P?5@/Z
MUXC7LGCZ0)X/NU)P7:-1[_.#_2O&Z]?`+]VWYGFXQ^^O0****[3E"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M]9^&K[O#$@SG;=.![?*I_K7DU>I_#&0'0[N//S+<[B/0%5_P-<F-_A'1A?XA
MV]%%%>,>H%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%>2_$F0/XG10<E+9%(]#EC_`%KUJO&O'SE_&%XI/W%C4?\`
M?`/]:[<"OWOR.7%O]W\SFJ***]<\T****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#8\*RF'Q5IK`D9G5>/?C^M>Y5
MX+H;[/$&FOD#;=1'G_>%>]5Y>8+WTST,'\+"BBBO/.P****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`..^)3E/#
M,:@_?ND4_P#?+'^E>35ZA\3Y<:/918^]<%L_13_C7E]>S@E^Y/+Q7\0****Z
MSG"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`*]'^%LF8M4CST:-@/KN_P`*\XKO/A?-MU._@[/"K]/[K8_]FKGQ
M:O1D;8=VJH].HHHKPSU@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`KQ#QA,)_%NI.,<2[.#_=`7^E>WUX)K<HFU[4
M90<A[F0@CTW&O0R]>^WY''C'[J10HHHKU#SPHHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`)('\JXBD&,JX;GV-?0
MU?.M?0T#B6WCD5LJR!@?4$5YN8+X7ZG=@OM$E%%%>:=P4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`>=_%-AC
M2D[_`+T_^@5YS7>_%";=J-A#D82%GQWY./\`V6N"KW,(K48GDXAWJL****Z#
M$****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`KKOAQ,(O%.PGF6W=!SWR&_I7(UO>#)Q;^+M/=C@,Y3_OI2!^I%95
MU>G)>1=)VFGYGME%%%>`>R%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`-=MB,Q[#-?/+N9'9V.2Q))KWC7I?(\/ZC*
M#@K;2$?7:<5X+7IY>M),X,:]4@HHHKT3B"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*]\T5S)H6G.3DM;1G/\`
MP$5X'7NGAF02^%],922!;(OX@8_I7!F"]V+.S!_$S6HHHKRCT`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\
MI^)CY\1VZ_W;5?\`T)JXNNJ^(<ID\62J23Y<2*/;C/\`6N5KWL.K4H^AX]9W
MJ,****V,PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"K%C=&RU"VNE&3#*L@'K@YJO10U=6`^AXI$FB25&#(ZAE
M([@T^N+^'_B!;_31IDS?Z3:KA,_Q1]ORZ?E7:5\_5ING-Q9[-.:G%204445F
M6%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1103@
M9/2@#E_']XMKX4GCR0]PZQ+Q[Y/Z`UX[76>/->35]66WMG#6MKE0PZ.YZGZ<
M8_.N3KV\)3<*6N[/*Q$U.IIT"BBBNDP"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*]J\$N7\'Z>2<X5Q^3L*\5
MKV3P!('\'VJ@Y*/(I]CO)_K7%C_X:]3JP?\`$?H=-1117D'I!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!XO
MXY8OXQO_`&*#_P`<6N=K8\52F;Q5J3$DXG9>?;C^E8]?0TE:G%>2/%J.\V_,
M****LD****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`EM;J>RN8[FVE:*:,[D=3R#7IV@_$.SNT6'5<6T_3S`
M/W;?_$_CQ[UY91656A"JO>-*=65-Z'T-!<0W,2RP2I+&PR&1@01^%25\^6UY
M=63E[6YF@<]6B<J?TK<M?'/B"UVC[=YJK_#*BMGZG&?UK@EE\E\+.N.,C]I'
ML]%>7VWQ/U!/^/FPMI1_TS+(?US6E;_%"T8_Z1IL\8_Z9R!_YXK!X.LNALL3
M2?4[ZBN0A^)&ARD!UNHL]2\8('Y$U=3QUX<?_F(X^L+_`/Q-9NA57V66JU-_
M:1T5%8\7BK09L[=5MAC^^^W^>*G7Q!HSXQJUB<]OM"?XU+IS6Z97/'N:-%4D
MU?3)"0FHVC$?W9U/]:D74;)V"K>6Y8G``E7)/YU/*^P^9=RS13?,C_OK^='F
M1_WU_.D,=14;SPQJ6>5%4=26``J'^TK#_G]MO^_J_P"-.S8KHM450.M:4I(;
M4[($=<W"\?K3&\0Z*O75['\+A3_6GR2["YX]S2HK#D\8^'XB0VJ0G!Q\H9OY
M"JLGC[PZBDK>/(1V6%^?S`JE1J/:+^XEU8+JCIJ*XN3XF:.IPEO>O[[%`_\`
M0JSY?BD.1#I)/H7G_H%_K6BPM9_9)>(I+J>B45Y/<?$K6I0RQ16L(/0A"Q'Y
MG'Z5C77BS7KP8EU.<#TC/E_^@XK6.`J/=I&3QD%L>R:AJUAI<1DO;J*$8)`9
MN3]!U->=>)_'TE^CV>E!X;<Y#S'AG'L.P_7Z5Q+NTCEW8LQY+,<DTVNNE@H0
M=WJSGJ8J4U9:(****[#F"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"O6OALY;PPX/\%RX'Y*?ZUY+7JGP
MQ;.@72YZ71./^`K_`(5R8[^$=&%_B';4445XQZ@4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`>#:\V_Q%J;>M
MU+_Z&:SJL7TIGU"YF)R9)6;/KDDU7KZ.*M%(\23NV%%%%,04444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M4Y4=SA59C[#-6H](U*9=T>GW;KG&5A8C^5#:6X)-[%.BM5/#6N2'"Z3>#_>A
M9?YU;3P3XBD`(TQP".-TB#^9J'5@MY(I4YO9'/T5TZ?#_P`0MUM(T_WIE_H:
MMK\--:)YGL1]9&_^)J7B*2^TBE1J/[)QM%=U'\,-1)_>W]JHS_"&;^@JTOPL
M/\6L`?2V_P#LJAXNBOM%+#U7T/.Z*]+C^%UL#^]U25N?X8@O'YFK2_#+1Q]Z
MZOC]'0?^RU+QM'N4L+5['E5>E?"Y\VNI)CH\9S]0W^%:2?#C0DZFZ?\`WI1_
M0"MO2=`T[0_._L^`Q>=MWY=FSC..I]S7/B,53J4W&)M1P\X34F:=%%%>:=P4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4C':I8]`,TM5[Z4P:?<S#&8XF;GIP">::U8GHCY^)+,2>I-)117T9X@44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`444`$G`ZT`%%6H=-OKD9@LKB4=?DB9OY"KD7AC7)3A=)O!_O1%?YU+
MG%;L:C)[(R:*Z-/`OB-_^8=CZS(/_9JN1?#?7'&6:TC.>C2G^@-0Z])?:1:I
M5']EG(45W</PPU!B//U"V0=]BLW\\5<C^%J@CS-7)]0MOC_V:H>+HK[12P]5
M]#SBBO4X_ACI0`\R\O&/?:57/Z&K</P[T"(_.EQ-_ORX_P#0<5#QU)%K"5#R
M&BO:8_!'AV+!&G*Q']Z1S_,U=C\-Z)$`%TFRX_O0JQ_45#S"'1,I8.?5H\)I
MR1R2$!$9B>RC->_PZ?96QS!9V\7^Y$J_R%60,#`Z5#S#M'\2E@GUD>!QZ+JL
MJ@QZ9>.#T*P,<_I5N'PGKTYPFE7`_P!]=G\\5[C14/,)]$6L''JSQE/`?B-\
M9L`H_P!J9/\`&K<?PWUQU!9[2,YZ-(?Z`UZW14/'U7V*6#I^9Y=%\,-2)_>W
MUJHX^X&;^@JXGPM.?GU?CVM__LJ]%HJ'C*SZE+"TNQPD/PPL%'[[4+ESC^!5
M7^>:M1_#71$QNEO7^LBC/Y+78T5#Q-9_:*6'IKH<S'X!\.HH#63N1W:9^?R(
MJS%X.\/0D%=+B.#GYRS?S-;M%0ZU1[R?WE*E!=$9J>']&0Y72;$'_KW7_"K4
M-C:6_P#J;6"/C'R1A>/PJQ14N4GNRU%+9`!@8'2BBBI&%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%9^O-L\.ZFWI:2_^@&M"LCQ1((O"^ILP.#;NO'N,
M?UJZ>LT3/X6>&4445]">*%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`444Y$>1@J*S$]@,T`-HJ_%H>
MK3`&/3+QP1D$0-@C\JOP^"_$,ZY73)`.GSNJ_P`R*AU(+=HI0D]D8-%=9#\.
MM>E&76VA]GES_P"@@U?@^&&H,P\_4+:,=S&K/_/%0\327VBU0J/H<)17I$7P
MMB!'FZL[#T2`#_V8U?C^&FC*<O<7K\]"Z@?^@UF\;174M86J^AY117LL7@+P
M[&!FR:0CNTS\_D15Z'PMH4`PFE6I'^VF_P#GFLWCZ?1,M8.?5H\,J2*":=L1
M122'T12:]\@TVQMCFWLK>(_],XE7^0JT!@8'2H>8=H_B4L$^LCP=/#^LRG":
M5>GW\A@/Y5>B\$^(I0I737`/]Z1%_F:]JHK-YA/HD6L''JSR*'X=:]*,NMM#
M[/+G^0-78?AAJ+,//O[5!ZH&;^8%>H45#QU5EK"4SSR/X6J,>;J['V6WQ_[-
M5V/X9:2H'F7=ZQQSAE`)_P"^:[:BLWBJS^T6L/270Y:'X>^'XEPT$TI]7F(_
MEBKD/@[P]`04TN(D?WRS_P`R:W:*AUJCWDRE2@NB,^/0M(BP8]+LE([B!<_R
MJ['#'$H6.-$4<`*H&*?16;DWNRTDM@HHHI#"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"L#QLY3P?J)!Q\JC\W45OUS?CTD>#KW'<Q@_]]K6E'^)'
MU1G5_AR]#QFBBBOH#QPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB@`DX`R:`"BKL
M.CZG<@&#3KN0'@%(6(_E6C!X,\0W"ADTR10?^>C*GZ$BI=2"W:*4)/9&#177
M0?#G7I5R_P!EA/I)+D_^.@UH0?"^[8?Z1J4,9_Z9QE_YD5D\317VBU0J/H<#
M17IT'POLE_X^-1N)/^N:!/YYJ_!\.M!A.76YF]I)<?\`H(%9O&TD6L+49Y%1
M7MMOX.\/VQ!33(F(_P">A+_HQ-:$.CZ9;$-!IUI&PZ%(5!_E6;S"'1,M8.75
MG@L<,LS;8HW<^BJ36A'X=UJ4X32KT^Y@8#\R*]V`"C`&![4M9O,'TB:+!+JS
MQ>+P-XBEP?[.*@]VE0?UJ_%\-=;D`+RV<?J&D8D?DM>LT5F\?5?8M82GYGFT
M/PNG91Y^J1H>X2$M_,BK\'PPT]1^_O[F0_\`3,*G\P:[JBLWBZSZEK#4ET.3
M@^'>@0_?2XGX_P"6DN/_`$'%7X/!OA^W(*:9$Q'_`#T+/_,FMVBLW7J/>3+5
M*FMDBA%HNE0$>5IMFA]5@4'^57@H484`#V%+16;;>Y:26P4444AA1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`5R/Q&?9X6QD_/.@_F?Z5UU<9\3&QX;@'K=K
M_P"@O6V'_BQ]3*O_``V>44445[QY`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%7(-)U&Z`-O874H/=(68?H*TH/!?B&X4,FF2*#_ST
M94_0D&I=2$=V4H2>R,&BNPA^&^N2*#(]I%GJ&D)(_(&M*'X6RD`SZJBGN$A+
M?J2*R>*HK[1:H5'T//:*]4A^&6E*!YUW>2'OM*J#^AK1A\!>'8@,V32$=WE;
MG\CBLGCJ2VN:+"5&>-4JJSL%52Q/8#->[1>'-%@`\O2K,$="85)_,UH1Q1PJ
M%CC5%'0*,"LWF"Z1-%@GU9X1#H.KW`!BTR\8'H1`V/SQ6E#X&\13`$:>4![O
M(B_IG->T45D\PGT2+6#CU9Y/%\--:<`R3V<>>H+L2/R6M&'X6N0#-JJCU"09
M_4M7H]%9/&UGU-%A::Z'$Q?#+25`\V[O'/?#*H/Z5HQ>`O#L0&;)I".[S/S^
M1%=+16;Q%5_:9:HTUT,N+PWHD``32K/CNT(8_F:T(K>&!0L44<:CH$4`#\JD
MHK-RD]V:**6R"BBBI&%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7#?$^0#1;./G<UQN'T"G
M_$5W->??%)R+;3$[%Y"?P"_XUT857K1,<0[4F>;4445[AY(4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!114L-O
M/<N$@ADE8]%12Q_2@"*BM>V\+:[='$6EW(]Y$V#\VQ6I;_#S7YQEXH(/^NDH
M_P#9<UFZU..\D6J<WLCE**[ZW^%]VP_TG4H8S_TSC+_SQ6G;_#'344?:+ZZD
M;OLVH/RP:REC**ZFBPU5]#RZBO9(/`/AZ$#=9O*1WDE;G\B!6I!X>T:WQY6E
MV@(Z$PJ3^9&:R>/I]$S18.?5GA,<<DK;8T9V]%&36E!X;UNX;;'I5W]6B*C\
MS7NB(B#"*JCV&*=63S!](FBP2ZL\<M_`'B&9@'M8X0?XI)5_H2:T[?X8:@Y_
MTF_MHQ_TS#.?U`KU"BLGCJKVT-%A*:.!M_A?:K_Q\ZE-)[1QA/YYK3@^'>@0
M_?CN)_\`KI*1_P"@XKJZ*R>)K/[1:H4UT,:W\)Z#;#$>E6Y_ZZ+O_P#0LUI0
M6=K:C%O;0Q#TC0+_`"J>BLG.4MV:*,5L@HHHJ2@HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KSGXIGYM*7N/-/_H%
M>C5YI\49<WNG18^[&[9SUR0/Z5U8/^,OZZ'/B?X3.`HHHKVCRPHHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`***`"3@#F@`HJ_;Z)JMT`8-.NY%;HRPMC\\8K5M_`
MGB&=AFR$0./FDE48_`'/Z5$JL([M%*$GLCFZ*[FW^&.I.W^DWUK$O_3,,Y_4
M"M2V^%]DH_TK49Y#_P!,D"?SS64L7174T6&JOH>945[%;_#_`,/PC#VTLY]9
M)F_]EQ6I!X<T6V"^5I=H"O0F(,?S/-8RQ]-;)FJP<^K/#(H99G"11O(Q[*I)
MK3M_#&N73`1Z5=<]WC*#\VP*]R2-(U"HBJ!QA1BG5D\PETB:+!+JSQ^W^'OB
M"?[\,,`Q_P`M)1_[+FM2W^%]VP_TG4H8SZ1QE_YXKTRBL98VJ]M#182FCAH/
MACIJ*/M%[=2-WV;4!_#!K5@\!^'H<9LFD([R2L<_AG%=)163Q%5[R9HJ%-=#
M.@T'2+8@PZ9:(PZ$0KG\\5H!0HPH`'L*6BLG)O=FB26P4444AA1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`5Y9\3F)UVT7/`M@0/^!-_A7J=>4?$
MQL^)(!Z6BC_QYZZ\%_&.;%_PSC****]D\P****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBK-MI][>?\`'K:7$_\`USC+?R%#
M:6X;E:BM^W\%>(;D`KISHI[RLJ8_`G-:]O\`#/59&'VBZM8E.,[2S$?A@?SK
M*5>E'>2-%1J/9'$T5Z7;?"^V7_CZU*:3VBC"?SS6M;?#[P_``'MY9SZRRG_V
M7%8RQM);:FBPM1GCU2P6T]RX2"&25S_#&I8_I7N4'AW1K7;Y6EV@(Z$Q`G\S
MS6DJJ@PJ@#T`Q6,LP7V8FJP3ZL\/MO"FO77^KTNX`QG]XNS_`-"Q6K;_``XU
MV8`R&U@]GDR?_'0:]<HK*6/J/9(T6#@MV><P?"YL`W&J@>JQPY_4G^E:UO\`
M#?1(GW2/=3C^Z\@`_0`UV%%8RQ59_:-5AZ:Z&';>$/#]K]S3(6)&/WN9/_0B
M:U;>SM;1=MM;0PKZ1H%_E4]%8RG*6[N:*$5L@HHHJ2@HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"O(_B/('\4A0#F.W13^9/\`6O7*\<\?N6\7W(./E2,#_OD'^M=N!7[WY'+B
MW^[^9S%%%%>N>:%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!115BWL;N[)%M:SS$<GRX
MRW\J&[;@5Z*W[;P7XAN@"NG.BGO*RIC\"<_I6Q;?#+5)&'VB[M85_P!G<Y_+
M`'ZUE+$4H[R1HJ-1[(XBBO3K;X7V2#_2M0N)#_TR4(/US6O;>`_#UN%S9M,P
M_BEE8Y_`$#]*QECJ2VU-5A*CWT/&JM6VFWUX,VUE<3#CF.)F'Z"O<[;2--LV
MW6UA:PM_>2)0?SQ5T#`P.E82S#^6)HL%W9XM;^"/$-P%(T]HU/>1U7'X$Y_2
MM>V^&.I.W^DWMK$OJFYS^6!_.O4J*QECJKVLC582FMSA+;X86*#_`$K4+B1N
M/]6H0?KFM:W\!^'H`N;-I6'\4DK'/U`('Z5TM%8RQ%66\C54*:Z%*VT;3+-@
MUMI]K$P_B2)0?SQ5T#`P.E%%9-M[FB26P4444AA1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%>,>/"3XRO_`&$>/^_:U[/7BOC?_D<=
M0_WD_P#0%KNP'\1^G^1R8SX%ZG/T445ZQYP4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!15VUTC4KT`VUA<RJ3@,D1(S]<8
MK:M?`/B"Y(W6J0*?XI91_(9/Z5$JL(_$RHPE+9',45W]M\+[E@#=:E$A[B*,
MO^I(_E6S:_#;1H6#3RW5Q@<JSA0?R&?UK"6,HKK<U6&J/H>3T^*&2>01Q1O(
MYZ*BDD_A7MUKX3T&T&(]+MVZ',B^8?\`Q[-:T4,<*!(HTC4=%10!6,LPC]F)
MJL&^K/$;7PIKUY_JM+N![R+Y8_\`'L5L6WPVUJ8*9I+6`'J&<L1^0(_6O6:*
MPECZCV21JL'!;L\^MOA=`K9NM3D<>D407]23_*MBU^'N@6X_>037!]992/\`
MT'%=316,L35EO(U5"FNAG6V@Z3:%3!IMJC+T81`G\^M:``48`P/:EHK%R;W9
MJDEL%%%%(84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!7AWBS_D:]2_Z[&O<:\)\2?\C-JG
M_7U)_P"A&N_+_C?H<>,^%&71117JGGA1110`4444`%%%%`!1110`4444`%%%
M206\US((X(9)7/18U+'\A0!'16Y:^#]?O%#1Z;*JGO*0GZ,0:W+7X9:G(0;F
M\MH5(YV9<C\,`?K64J]*.\D:1I5);(X>BO4K7X8Z;&%-S>W,S`\[`$!_#D_K
M6U:^#?#]H<IIL;GUE)?]"2*PECJ2VU-8X2H]]#Q5$:1@J*68]`!DUJVWA?7+
MLD1:7<\=Y$V#\VQ7MT%K;VJ;+>"*%!_#&@4?I4M82S!_9B;1P2ZL\EMOAOK4
MP!F>U@!ZAG+$?D"/UK;MOA=;*?\`2M3ED'I%&$_4DUW]%82QE9];&L<+370Y
MFU\`^'[<#=:O.P_BEE8_H,#]*VK72=.LCFUL;:$^J1`'\\5<HK"56<OB9K&G
M".R"BBBH+"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`*\&\0'/B/5".GVN7_P!#->\UX)KG_(?U+_KZE_\`0C7H9?\`%(XL9\**
M%%%%>H<`444^.*29PD:,[GHJC)-`#**VK3PEKUX,Q:9.HSC,H$?_`*%BMVT^
M&6IRD&ZO+:!2.B9<C\.!^M92KTX[R-(TIRV1Q%%>IVGPSTR+!NKJYG8=0N$4
M_AR?UK<M?".@V?\`J],A8^LH,G_H6:PECJ2VU-8X2H]]#Q6"VGNI/+MX9)7_
M`+L:%C^0K8M/!NOW@5DTZ1%8]92$Q^!.:]JCC2)0L:*BC@!1@4^N>682^RC:
M.#75GEUK\,=0DS]JOK>$=M@+G^E;EI\,]*B*FYN;F<CJ`0BG\!S^M=K16$L7
M6EU-HX:FNABVOA+0;,8CTR!CG.91YA_\>S6O'&D2A8T5%'`"C`I]%82G*7Q.
MYJHQCL@HHHJ2@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`*\-;0M6O\`49_LVGW,@:5\-L(4
M\G^(\5[E1710Q#HWLMS&K156UWL>1VGPYURX`,WV>V!ZAY,G\ES_`#K?M/A?
M:(<W>HS2^T2!/YYKO:*J6,K2ZV)CA::Z7.?M/!7A^T(9=/65@,9F8O\`H>/T
MK;@M;>U39;P10H/X8T"C]*EHKGE.4OB=S:,(QV04445)04444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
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
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BD9@
MHRQ`'J35:;4K&V($][;1$C(\R55X_$T`6J*R'\5^'8QE]>TM?K>1_P"-59O'
M?A2!07\0:>03CY)@Y_3-5R2["YEW.AHKD)/BAX,C)#:VAP<?+!*W\EJM+\7/
M!L:,5U&64CHJ6TF3],@"G[*?9BYX]SN**\YE^-?A:,D+%J,F!U6!>?S85T?A
M/QG8>,H;J;3[6]BBMV56>YC50Q.3A<,<XP,_44.E.*NT"G%NR9T=%%%04%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110!X4>IHH/4T5\4?4A1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`'7?#UL:W<KZVQ/_CR_XUZ/7FWP]_Y#T_\`UZM_Z$M>DU]+EG^[
MKU9X>/\`XP4445Z!Q!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%,>6./[[JO&>3B@!]%9DOB+1(/]=K.GQ\9^>Z0
M<?B:J3>-O"\"LS^(--(7KLN58_D"<U7+)]!71O45R,OQ/\&PDAM<C)']R&1O
MY*:IS?%[P=$@*WTTISC:EL^?U`I^RGV8N>/<[JBO-I/C;X83.RVU.3TQ"@'Z
MO5.?XZ:0N/L^D7TG'/F,B?R)JO85.PO:0[GJM%>-R?'E<?N_#ISZM>?_`&%4
MKCX[:BQ/V;1;6,8X\R5GY_#%4L-5["]M#N>XT5X#)\</$C?<LM+0?]<I"?\`
MT.J-Q\8_%TS,8Y[2`'&!';@X_P"^LU2PM0GVT3Z,HKYFD^*OC20Y_MDK[+;Q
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`.L^'
MW_(?G_Z]6_\`0DKTFO-/`#JOB"4$\O;,!]=RG^AKTNOI,K_W?YL\/'_QOD%%
M%%>B<04444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`'(_%#_DG&L?[D?\`Z,6OF.OIGXIL4^&VKD>D0_.5!7S-7H83X'ZG+7^(
M****ZS`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`'Q123S)#$C/)(P5%49+$G``K
MZH\&>'8_#'ABTTX!?."[YV'\4AY/;\![`5X[\'O#']K>(6U:XCS:Z?RF1PTI
MZ=L'`Y_*OH&N#%U+OD1TT(Z<P4445QG0%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`>%'J
M:*#U-%?%'U(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!TO@7_`)&1
M?^N3_P!*]0KR_P`"_P#(R+_UR?\`I7J%?1Y5_`^9XF8?QOD%%%%>D<(4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'&_%7_D
MFNK_`/;'_P!')7S/7TQ\5?\`DFNK_P#;'_T<E?,]>CA/@?J<E?X@HHHKJ,0H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`I\44D\R0Q(SR2,%15&2Q)P`*97H_P=\,_VMXD
M;5;B+=:Z>,KD<-*>G;!P,GVXJ)R4(N3*C'F=CV3P9X=C\,>&+33@%\X+OG8?
MQ2'D]OP'L!6_117D-MN[.Y*RL%%%%(84444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!X4>IH
MH/4T5\4?4A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'2^!?\`D9%_
MZY/_`$KU"O+_``*0/$B>\3UZA7T>5?P/F>)F'\;Y!1117I'"%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!QOQ5_Y)KJ_P#V
MQ_\`1R5\SU],?%7_`))KJ_\`VQ_]')7S/7HX3X'ZG)7^(****ZC$****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`='&\TJ11HSR.P5549))Z`5]3^"O#B>%_"]II^%\_;YEP
MP_BD/7\N@]A7CGP?\,?VOXD.JW$>;33\,N1PTI^Z.G..OY5]"5P8NI=\B.FA
M'3F"BBBN,Z`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@#H/!7_`"--M_NO_P"@FO5:\J\%
M?\C3;?[K_P#H)KU6OHLI_@/U_1'BYC_%7I_F%%%%>F<`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'&_%7_`))KJ_\`VQ_]
M')7S/7TQ\5?^2:ZO_P!L?_1R5\SUZ.$^!^IR5_B"BBBNHQ"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`*='&\TJ11HSR.P5549))Z`4VO1O@_X8_M?Q(=5N(\VFGX9<CAI3]T=.
M<=?RJ)S4(N3*C'F=CV/P5X<3POX7M-/POG[?,N&'\4AZ_ET'L*Z&BBO(;;=V
M=R5E8****0PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@#H/!7_`"--M_NO_P"@FO5:\J\%
M?\C3;?[K_P#H)KU6OHLI_@/U_1'BYC_%7I_F%%%%>F<`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'&_%7_`))KJ_\`VQ_]
M')7S/7TQ\5?^2:ZO_P!L?_1R5\SUZ.$^!^IR5_B"BBBNHQ"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`='&\TJ11HSR.P5549))Z`5]3^"O#B>%_"]II^%\_;YEPP_BD/7\N@]A
M7CGP?\,?VOXD.JW$>;33\,N1PTI^Z.G..OY5]"5P8NI=\B.FA'3F"BBBN,Z`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`Z#P5_R--M_NO_Z":]5KRKP5_P`C3;?[
MK_\`H)KU6OHLI_@/U_1'BYC_`!5Z?YA1117IG`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110!QOQ5_Y)KJ__`&Q_]')7S/7T
MQ\5?^2:ZO_VQ_P#1R5\SUZ.$^!^IR5_B"BBBNHQ"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`IT<;S2I
M%&C/([!551DDGH!3:]&^#_AC^U_$AU6XCS::?AER.&E/W1TYQU_*HG-0BY,J
M,>9V/8_!7AQ/"_A>TT_"^?M\RX8?Q2'K^70>PKH:**\AMMW9W)65@HHHI#"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@#H/!7_(TVW^Z__H)KU6O*O!7_`"--M_NO
M_P"@FO5:^BRG^`_7]$>+F/\`%7I_F%%%%>F<`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`'&_%7_DFNK_\`;'_T<E?,]?3'
MQ5_Y)KJ__;'_`-')7S/7HX3X'ZG)7^(****ZC$****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`%1&D=412S
ML<*H&23Z5]3>!O#:^%_"MI8%1]I8>;<,.\C=1^'`_"O&_A#X8_MGQ/\`VE<1
MYM-.Q)R.&E/W1^')_`>M?0]<&+J7?(CIH1^T%%%%<9T!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`'A1ZFB@]317Q1]2%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`=!X*_Y&FV_W7_]!->JUY7X)!/BBWP.BOG_`+Y->J5]
M%E/\!^O^1XN8_P`5>G^84445Z9P!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`<;\5?^2:ZO_P!L?_1R5\SU],?%7_DFNK_]
ML?\`T<E?,]>CA/@?J<E?X@HHHKJ,0HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`I41I'5$4L['"J!DD^E)7H?P
MA\,?VSXG_M*XCS::=B3D<-*?NC\.3^`]:B<E"+DQQ3D['LG@;PVOA?PK:V!4
M?:6'FW+#O(W7\N!^%='117D2;D[L[TK*R"BBBD,****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@#I?`O\`R,B_]<G_`*5ZA7E_@7_D9%_ZY/\`TKU"OH\J_@?,
M\3,/XWR"BBBO2.$****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@#C?BK_R375_I#_Z.2OF>OISXH?\DXUC_<C_`/1BU\QUZ.$^
M!^IRU_B"BBBNHP"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`%1&D=412SL<*H&23Z5]3>!O#:^%_"MK8%1]I8>
M;<L.\C=?RX'X5XW\(?#']L^)_P"TKB/-IIV).1PTI^Z/PY/X#UKZ'K@Q=2[Y
M$=-"/V@HHHKC.@****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`9++'!"\LKJD:`LS,<`#U->.Z#X
MZE\1_&.V,3E=.,4MM;ISRNTMN.>Y*#\,>]3?&+QH8(_^$:L)2LC@->NK=%/(
M3\>I]L>M>7^#KLV/C/1K@'`6\C!).."P!Y^A-=E&C[CD^J.>I4]Y)'U?1117
M&=`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`'A1ZFB@]317Q1]2%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`=+X%_P"1D7_KD_\`2O4*\O\``O\`R,B_]<G_`*5ZA7T>5?P/
MF>)F'\;Y!1117I'"%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110!R/Q0_Y)QK'^Y'_P"C%KYCKZ<^*'_).-8_W(__`$8M?,=>
MAA/@?J<M?X@HHHKK,`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"E1&D=412SL<*H&23Z4E>A_"'PQ_;/B?^TKB/-II
MV).1PTI^Z/PY/X#UJ)R4(N3'%.3L>R>!O#:^%_"MK8%1]I8>;<L.\C=?RX'X
M5T=%%>1)N3NSO2LK(****0PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N<\;>*H?"7AZ6];:UR_P"[
MMHB,[W]_8=36]<7$5I;2W$[K'%$I=W8X``&22:^8?'7BR;Q;X@DN=S"RA)2U
MC)^ZO]['J>I_`=JWH4O:2UV,ZL^5>9SMS<S7EU+<W$C232N7=VZL3R33(I&A
ME21"0R,&!'8BFT5Z9Q'V+;3+<VL,Z$,DJ*ZD="",U+7/^!KM;WP-HDRDG%HD
M9)]5&T_JIKH*\:2LVCT$[JX4444AA1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110!X4>IHH/4T5\4?4A1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`'4>`H]_B%FSC9`S?7D#^M>FUYM\/
MO^0_/_UZM_Z$E>DU])E?^[_-GAX_^-\@HHHKT3B"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Y3XEQF7X=ZRH(!$2MS[.I_
MI7S!7U'\1?\`DGVM?]>_]17RY7H83X'ZG+7^)!111768!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`*JEF"J"6)P`!R
M37U+X%\.)X8\*6ECA?M#CS;AA_%(W7GOC@?A7C'PE\,_VWXI6^G3-II^)3G^
M*3^`?A@G\!ZU]%UP8NIKR(Z:$?M!1117&=`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!117+>/?%L7
MA+P])<`HU[-F.VB)ZMC[V/0=?T[TXQ<G9";25V<%\8_&9S_PC-A(1T:\8?HF
M?U/X>IKQNGSSRW-Q)//(TDLK%W=CDLQ.233*]:G34(\J.&<G)W"BBBM"3Z,^
M#MX+GX?01=[:>6(\^IW_`/L]=]7DGP)O-^E:Q9''[J>.4?\``E(_]D%>MUY-
M=6J,[J;O!!1116184444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`>%'J:*#U-%?%'U(4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110!UGP^_P"0_/\`]>K?^A)7I->;?#[_`)#T_P#UZM_Z
M$M>DU])E?^[KU9X>/_C!1117HG$%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110!S'Q%_Y)]K7_7O_`%%?+E?57CF)9O`FN(^<
M"SD;CU`R/U%?*M>AA/A9RU]T%%%%=9@%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!2JI9@J@EB<``<DTE=_\)?#/]M^*5OIT
MS::?B4Y_BD_@'X8)_`>M3.2C%R8XKF=CV3P#X;'ACPI;6;`"YD'G7!'=VZCK
MC@8&?:NGHHKQY2<G=G>E9604444AA1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`0W5S#96DUU<2+'#"A
MDD=C@*H&2:^7O&WBN?Q;XAEO6+K:H2EK$W\"9]/4]3^7:NZ^,7C/[1/_`,(W
M82YBC(:[=3]YNH3\.I_#WKR*O0PU+E7.]SEK3N^5!111768!1110!ZC\#;MH
M_%&H6F3LFM-Y'NKC'_H1KWFOFCX571M?B+IHW!5E$D39.,Y1L#\P*^EZ\W%*
MU2YUT'[H4445S&P4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`>%'J:*#U-%?%'U(4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110!UGP]_Y#T__7JW_H2UZ37FWP]'_$]N/^O9O_0EKTFO
MI,K_`-W7JSP\?_&"BBBO1.(****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@#"\:?\`(CZ[_P!>$W_H!KY2KZN\9J6\$:Z!U^P3
M'_QPU\HUWX/X6<M?=!111788!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`JJ68*H)8G``')-?47@'PV/#'A2VLV`%S(/.N".
M[MU'7'`P,^U>-_"7PS_;?BE;Z=,VFGXE.?XI/X!^&"?P'K7T77!BZFO(CIH1
M^T%%%%<9T!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%<C\0O%Z>$O#SR1L#J%QF.V3(X/=B/0?X#O7
M37U[;Z=8SWMW(([>!"\CGL!7RWXO\3W'BOQ!/J$Q*Q9V01?W$'0?4]3[UOAZ
M7/*[V1E5GRK3<PY99)I7EE=GD=BSNQR6)Y))[FFT45ZAQA1110`4444`:OAB
M[%CXKTBZ+;5BO(F8_P"SO&?TS7UK7QJ"58$'!!R*^P=/NEOM-M;M?NSPI*/H
MP!_K7#C%LSIH/=%FBBBN(Z`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@#K_A[_`,ABZ_Z]S_Z$*]&KSGX>C_B;W1[?
M9_\`V85Z-7TN6?[NOF>%C_XS"BBBO0.,****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@#&\7?\B9KO_8/N/_1;5\G5]9^*UW^#
M];4=6L)Q_P"0VKY,KOP?PLYJ^Z"BBBNPYPHHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`I54LP502Q.``.2:2N_^$OAG^V_%*WTZ9M-
M/Q*<_P`4G\`_#!/X#UJ9R48N3'%<SL>R>`?#8\,>%+:S8`7,@\ZX([NW4=<<
M#`S[5T]%%>/*3D[L[TK*R"BBBD,****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBN+^)'C!?"OA]E@<?VC=@Q
MVZXSM'=_P_GBJC%R=D)M)79P/QA\:?;KO_A'+"7-O`P:Z=&X=^H3Z+U/O]*\
MGI7=Y9&DD9F=B2S,<DD]R:2O6IP4(\J.&4G)W844459(4444`%%%%`!7U)\/
M+W[?X`T67NEN(3_P`E/_`&6OENOH;X,7IN?`GD'_`)=;J2,?0X?^;&N7%J\+
MFU!^\>B4445YQUA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110!X4>IHH/4T5\4?4A1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`':?#O_`(_KW_KFO\Z]!KS_`.'2,;J_?'RA$!/N2?\`
M`UZ!7TV6_P"[1^?YG@X[^._D%%%%=YR!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`97B?\`Y%/6?^O&?_T`U\E5]=:]&LOA
M[4XV^Z]I*IQZ%#7R+7?@]F<U?=!11178<X4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`JJ68*H)8G``')-?47@'PV/#'A2VLV`%S(/
M.N".[MU'7'`P,^U>-?"7PW_;?BQ;R9-UKIX$S9Z&3^`?F"?PKZ,KAQ=37D1T
MT(_:"BBBN(Z`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`*FI:C;:3IUQ?7DJQP0(7=CZ#^M?+7BKQ'<
M^*=?N-2N,JK';#'GB.,=!_4^Y-=O\7O&AU/43X?L93]CM6_TDJW$DH[<=E_G
M]*\NKT<-2Y5S/=G)6G=V04445U&(4444`%%%%`!1110`5[3\"+MFMM:LB3M1
MXI5&>Y#`_P#H*UXM7I?P1NO)\8W5N6P)[-L#U8,I_EFL<0KTV:4G::/?Z***
M\H[0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@#N_AQ_P`Q/_ME_P"SUW5<+\./^8G_`-LO_9Z[JOJ,N_W:/S_-G@8W
M^/+Y?D%%%%=IRA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`4M9!;0]0`!)-M(`!_NFOD*OL>?\`U$G^Z?Y5\<5W8/9G-B.@
M4445VG.%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4`$D`#
M)/0"BN\^%'AG^W?%:7<Z9M-/Q,^>C/\`P#KZC/X>]3.2C%R8XJ[LCV7X?>&A
MX8\)VULZXNIOWUP?]LCIU[#`_"NIHHKQY2<G=G>E9604444AA1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5P
M_P`3?&0\+Z"8+9Q_:5X"D(QG8O1G_#M[GZUU>KZI:Z)I5QJ-XX2"!"S'/7V'
MN>E?+'B7Q!=^)M<N-3NV.YSB-"<B-!T4?YZDGO71AZ7/*[V1E5GRJRW,DDLQ
M))))R2>]%%%>F<84444`%%%%`!1110`4444`%=;\,KL67Q$TAV.%>1HC[ED9
M1^I%<E5_0KL:?X@TV\8D+!=12-@XX#`G^53-7BT.+LTSZ[HHHKQCT`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#N_
MAR#C4CV_=?\`L]=U7$?#G_4ZA_O1_P`FKMZ^HR[_`':/S_-G@8W^/+Y?D%%%
M%=IRA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`-==\;+G&X$9KXW/!-?95?&S`J[`C!!P17;@_M?(Y\1T$HHHKN.8****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@``)(`&2>@%?4/P^\-#PQ
MX3MK9UQ=3?OK@_[9'3KV&!^%>-?"CPS_`&[XK2[G3-II^)GST9_X!U]1G\/>
MOHZN'%U/L(Z:$?M!1117$=`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%<!\4O&8\-Z(;&SE`U*]4JFUOF
MB3N_'0]A[_2JA%RERH4I**NSS_XM^,SK.JG1+*4_8;-OWI'_`"TE[_@O3ZY]
M!7FE!-%>M""A'E1PRDY.["BBBK)"BBB@`HHHH`****`"BBB@`HHHH`^O-%O!
MJ&A:?>C'^D6T<O'0;E!_K5ZN4^&MXU[\/-'D8Y9(C%^",5'Z`5U=>--6DT>A
M%W284445(PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@#PH]310>IHKXH^I"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`/0?AVH%C>MCYC*H)^@_^O7:5Q_P\C(TBZDSPT^W'T4?XUV%?58!6
MP\3Y_%O]](****ZSF"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`*^.;C_CYE_WS_.OL:OC_`%10FK7BJ`%$[@`=OF-=N#W9
MSXCH5:***[CF"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H`)(`&
M2>@%%=Y\*/#/]N^*TNYTS::?B9\]&?\`@'7U&?P]ZF<E&+DQQ5W9'LOP^\-#
MPQX3MK9UQ=3?OK@_[9'3KV&!^%=3117CRDY.[.]*RL@HHHI#"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBD)`!)
M.`*`*.M:O:Z#I%SJ=ZVV"W3<V.I/0`>Y.!7ROX@UV[\1ZU<:G>N3)*WRKGA%
M'11[`?X]Z['XK>,SK^LG2[.3.GV3$$J>)9.A/T'0?C[5YW7I8:ER1YGNSDJS
MYG9!111728A1110`4444`%%%%`!1110`4444`%%%%`'T#\$KHS>"IX"<F"\=
M0,]`54_S)KTFO&/@/=8DUNT+=1%*J_\`?0)_45[/7E8A6J,[:3O!!1116)H%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`>%'J:*#U-%?%'U(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!Z3
M\/O^0!/_`-?3?^@K765RGP^_Y`$__7TW_H*UU=?5X+_=X>A\]BOXT@HHHKJ.
M<****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MKY'\10K;^)M5A3.R.\F09ZX#D5]<5\F>*U*>,-;4]1?SC_R(U=F#W9SU]D9%
M%%%=YS!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110``$D`#)/0"OJ'
MX?>&AX8\)VULZXNIOWUP?]LCIU[#`_"O&OA1X9_MWQ6EW.F;33\3/GHS_P``
MZ^HS^'O7T=7#BZGV$=-"/V@HHHKB.@****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O._BMXS_`.$?T?\`LRRE
M*ZC>J1N5L&*/H6]03T'3N>U=CK^MVOAW1+G4[QL10KD`=6;LH]R>*^5];UB[
MU[6+G4[UMTT[[B!T4=E'L!Q73AJ7/+F>R,:L^566Y0HHHKTCD"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@#T7X+78M_'30L2/M-I)&H]2"K?R4U]"U\N
M?#J\^P_$'1I3T:?RNN/O@I_[-7U'7G8M6G<ZZ#]T****Y38****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:
M*^*/J0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#TSP#_R+S_]?#?R
M6NIKF_`P'_"-1^\KY_.NDKZS!_P(>A\[B?XTO4****Z3`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KY0\9*4\;ZZ#_P!!
M"<_FY-?5]?*GCF-H_'>N*W4WLC?@6R/YUUX/XF85]D8%%%%>@<H4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4`9.!UHKNOA5X9_M_Q9'<3)FST_$\F>A?
M/R+^8S_P'WJ9R48N3'%-NR/9?AWX:_X1GPE;V\JXNY_W]Q[.PZ=>PP/PKJZ*
M*\>4G)W9WI65D%%%%(84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4A(`))P!2UYI\6_&9T72QHUC*5O[Q?WC+UBC]
M?J>@_'TJH0<Y<J)E)15V>?\`Q3\9_P#"2:W]@LY,Z;9,54JV5EDZ%_IV'XGO
M7`445Z\(J$>5'#)N3NPHHHJA!1110`4444`%%%%`!1110`4444`%%%%`!111
M0!:TR[-AJUG>+UMYTE'_``%@?Z5]?@@@$'(-?&U?6WAN\;4/#&E7C\O/:12,
M?<J"?UKBQBV9T4'NC4HHHKA.D****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@#U?P8H'A6S(`!)<G'?YVK>K"\&_\`(J67_`__
M`$-JW:^NPW\"'HOR/FZ_\67JPHHHK<R"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`*^7/B+$\/Q!UI7&"9]W7L5!'Z$5]1U
M\R?%($?$C5\C'S1_^BDKJPGQOT,*_P`*.0HHHKT3E"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****``#)P.M?3WP[\-?\(QX3M[>1<7<_[^X]F(^[U[#`KQOX
M5>&?[?\`%D=Q,F;/3\3R9Z%\_(OYC/\`P'WKZ0KAQ=3[".FA'[04445Q'0%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%(2`"2<`4`9/B37[7PSH=QJ=VPQ&OR)GF1NRCZFOEC5M4NM:U6XU&\??
M<3N68]AZ`>P&`*ZWXF>,V\4:Z;:UE;^R[-BL0!XD?H7XZ^@]OK7#5Z6'I<D;
MO=G'5GS.RV"BBBNDR"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M*^F/A9=F[^'>EEF!:(21'!Z8=L`_ABOF>O>O@==B7PI?6I;+0WA;'HK*N/U!
MKFQ2O3N;4'[QZA1117FG6%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`>%'J:*#U-%?%'U(4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110!ZUX1&/"UCC^ZW_H1K;K*\-#'AO3^,?N0:U:^PPZM
M2BO)?D?-5M:DO5A1116IF%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`5\T_%A2OQ)U0G^(0D?\`?I!_2OI:OF[XO1E/B)>L
M2,/%$P_[X`_I75A/C^1C7^$X:BBBO1.0****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`H`R<#K17=?"KPS_;_`(LCN)DS9Z?B>3/0OGY%_,9_X#[U,Y*,7)CBFW9'
MLGP[\-?\(QX3M[>1<7<_[^X]F(^[U[#`KK***\>4G)W9WI65D%%%%(84444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5
MY=\7O&?]EZ=_8%C)B\NTS.PZQQ>F?5NGTS[5VWBOQ';>%M`N-2N""RC;%'G!
MD<]`/\]*^6M2U&YU;4KB_O)#)<3N7=CZ^@]AT%=6&I<SYGLC&M.RLBK1117H
MG(%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%>N_`B\"ZC
MK-D2<R11R@?[I(/_`*&*\BKO_@Y>BU\?Q1'_`)>K>2'K[!__`&2LJZO39=-V
MFCZ+HHHKR3N"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`]FT3_D`Z=_UZQ?^@BK]4=&!70]/!ZBVC'_`(Z*O5]E3^!>A\Q/
MXF%%%%62%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`5\\?&B'RO'@?=GS;2-\8Z<LO_`++7T/7S_P#&]-OC6U.?O6"'_P`?
MD%=.%_B&5;X3S6BBBO2.,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@``R<#K7T]
M\._#7_",>$[>WD7%W/\`O[CV8C[O7L,"O&_A5X9_M_Q9'<3)FST_$\F>A?/R
M+^8S_P`!]Z^D*X<74^PCIH1^T%%%%<1T!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!2,P1&9CA5&2?04M>3_&'QI]
MBL_^$=L)1]HN%S=,K<I'_<^K=_;ZU=.#G+E1,I**NS@/B/XQ;Q5K[+;R'^S;
M4E+<=`Y[N?KV]O3)KC***]:,5%61PMMN["BBBJ$%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%=%X#O#8>.]%G];I8S]'^0_HU<[4UG</9
MWL%U&2'AD612#C!!R/Y5,E=-#3L[GV)134<21JZ]&`(IU>,>@%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`>%'J:*#
MU-%?%'U(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110![9IR>7IEHF<[
M84&?HHJS38T$<:QK]U0`/H*=7VD59)'R[=W<****8@HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O!/CD!_PEM@<<FQ4?\`
MD1Z][KP[X[(PUG2)"IV-;NH/J0W/\Q71AOXB,JWP'DU%%%>F<84444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%=M\+?#/_"0^+8I9DW65AB>;/1FS\B_B>?H#4RDHQ;8
MTKNR/:/AWX:_X1CPG;V\BXNY_P!_<>S$?=Z]A@5UE%%>/*3D[L[TK*R"BBBD
M,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHIDLJ01/+*X2-`2S,<`"@#$\7^);?PIX>GU&;#2?<@CS]^0C@?3N?8&OEN_
MOKG4[^>]NY6EN)W+R.>Y-=+\0?%[^+/$#R1L186^8[9/4=W^I_EBN2KT\/2Y
M(W>[..K/F>FP4445T&04444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`'UAX1NOMO@[1KC<&+646X@YY"@']0:VJXCX278N?AW8
M)NRT#RQ-['>6'Z,*[>O'J*TVCOB[Q3"BBBH*"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"E`R0!R2:2I;9#)=PH.K.H'YT)7=A,]PHHHK
M[4^7"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"O%_CRI\W06[%9Q_Z+KVBO'?CRH,.@MW#3C\Q'_A6^'_`(J,ZOP,
M\7HHHKU#B"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KZ;^''AG_`(1GPE!%*FV]NOW]
MQGJ"1POX#`^N:\:^%OAG_A(?%L4LR;K*PQ/-GHS9^1?Q//T!KZ4KAQ=3[".F
MA'[04445Q'0%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%>0_&+QH;>'_A&K"4B64!KQE;[J'HG'<]3[?6N\\:^*8?
M"7AZ:^?#7#?N[:,C.^0],^PZGZ5\N75U/?7<MU<R&2>9R[N>I)ZUUX:ES/G>
MQA6G9<J(J***]`Y0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@#W7X%W8D\/ZG9Y.Z&Z$G7LZ@?^R&O5:\,^!5YY>NZ
MK9''[ZV64>OR-C_V?]*]SKR\0K5&=M)W@@HHHK`T"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"KND(LNM6$;?=:XC!^A852K0T(%O$&G`
M?\_,9_\`'A5TM9KU(G\+/9:***^R/F0HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KR?XZQ,=#TF7;E5N64MZ$KG'Z
M'\J]8KS'XXJ3X/L6["_4?^0W_P`*UH?Q$9U?@9X'1117K'$%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%=M\+?#/_"0^+8I9DW65AB>;/1FS\B_B>?H#4RDHQ;8TKNR/9?A
MQX9_X1GPE!%*FV]NOW]QGJ"1POX#`^N:Z^BBO(E)R;;.]*RL@HHHJ1A1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%1S316T
M$DTTBQQ1J6=W.`H'4DU)7C?QB\:%?^*:L)2#PUXR]O1/QZGVQZU=.FYRY43.
M2BKG`^/?%LGB[Q#)<J66QAS':QDGA>[8]6QG\AVKEZ**]:,5%61PMMN["BBB
MJ$%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`=U\(;PVOQ#LXP<+<Q2Q-]-I;^:BOI"OE'P9=FR\:Z+.&V@7D:L<X^5
MF"G]":^KJ\_%KWTSJH/W;!1117(;A1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`>%'J:*#U-%?%'U(4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!6KX:0/XDT\'.!,#Q[<_TK*K=\&\^*[+_@?_`*`U:X=7
MK07FOS,ZSM3D_)GK%%%%?8'S04444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`5YQ\;$+^!H3MSLOHSGT^5Q_6O1ZX/XP
M0F7X>73YQY4T3D>OS!?_`&:M*/\`$1%3X6?.-%%%>N<(4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`5]-_#CPS_P`(SX2@BE3;>W7[^XSU!(X7\!@?7->-?"WPS_PD/BV*69-U
ME88GFST9L_(OXGGZ`U]*5PXNI]A'30C]H****XCH"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***BN;F&SM9;FXD6.&%"[
MNQP%4#)-`'.^.O%D/A+P]+=95KR7]W;1'^)R.IQV'4U\P7%Q+=7$MQ/(TDTK
M%W=CRS$Y)-=!XW\5S>+?$,MX2ZVD>8[6)C]Q,]<>IZG\NU<W7J4*7LXZ[G%4
MGS/R"BBBMS,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`'12-#*DJ'#HP93Z$5]AV\RW%M%,A!61`X([@C-?'
M5?57@:[6]\#:+,"3_HB(2?51M/ZJ:XL8M$SHH/5HZ"BBBN$Z0HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBC
MZD****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KH/!:[O%-J>?E5S_P".D?UK
MGZZCP%&7\1,V?N0,Q]^0/ZUT817KP]48XAVI2]#TVBBBOK3YP****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*XWXJIO
M^&VK<9*^41_W]2NRKE?B3&)?AYK*DXQ"&_)U/]*NG\:]29_"SY?HHHKV#@"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`***[7X7>&_^$A\7PO-'NLK+$\V1P2/N+^)&?H#4RDHQ;8TK
MNQ[-\./#/_",^$H(I4VWMU^_N,]02.%_`8'US77T45Y$I.3;9WI65D%%%%2,
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K
MQ7XQ^,_-D_X1FPE^1"'O&'=NR9_(G\/>N]^(/BZ/PEX?>6-@;^XS';)G^+NQ
M'H/\!WKYDEEDGF>:5V>21BSNQR6)Y))]:[,+2N^=F%:=ERH;1117><H4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!7T9\';P77P_@B[VT\L1Y]]_P#[/7SG7M_P)O-^E:O8\?NITF'K
M\ZD?^R"N;%*],UHOWSUNBBBO-.P****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@#PH]310>IHKXH^I"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`*ZWX>@_VY<'L+8C_QY:Y*NS^'<>=0O9,'Y8@N>W)_^M77
M@5?$1.?%NU&1Z%1117U1\\%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%8?C--_@C70!G_`$"8_DA-;E97B:,R^%-8
MC"EB]C.N!WRAJH_$A/8^2J***]D\\****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KZ7^&GAC_A&_"D(F
MCVWMW^^GR,%<CA>F1@8X]<^M>-_#+PR?$?BR%I4W65EB>;(X)!^5>F.2.AZ@
M&OI8````8`KAQ=3[".FA'[0M%%%<1T!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%07EY!I]E-=W4@C@A0O(Y[`=34]>'?&
M'QI]LNO^$<L)08(6#7;HW#OV3Z#J??'I6E*FZDK$3ERJYPOC'Q//XL\0S:A)
ME81\EO&>-B#I^)ZG_P"M6!117K))*R.)N[NPHHHIB"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*]2^
M!MXT?B;4+/G9-:>8?JC`#_T(UY;79_"F[-K\1--&X!9A)$V3C.4.!^8%95E>
MFT73=I(^EZ***\D[@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`KN_AQ_S$O\`ME_[/7"5Z!\.DQ:7[YX,B#\@?\:[LM7^TQ^?Y')C?X$O
ME^9VM%%%?3G@A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!5>^A%QI]S`Q(62)D)'4`@BK%(0""",@T`?&U%.E79*Z
M9SM8C--KVSS@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`***[/X9>&3XC\60M*FZRLL3S9'!(/RKTQR1T/4`
MU,I**;8TKNR/9/AIX8_X1OPI")H]M[=_OI\C!7(X7ID8&./7/K79T@````P!
M2UY$I.3;9WI65D%%%%2,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBJNHZA;:5IT]]=R+'!`A=V/H!0!S/Q%\8+X2\/LT+#^T;
MK,=L./E/=R#V&?S(KYG=WDD:21BSL269CDDGN36QXK\1W'BGQ!<:E/E48[88
MR?\`5QCH/ZGW-8M>K0I>SCYG%4GS,****V,PHHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K6\+
MW8L?%FD73/L6*\B9F]%WC/Z9K)H4E6!'!'(I-75AH^RJ*K6%TM]IUK=I]V>%
M)1GT8`_UJS7BGH!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`>%'J:*#U-%?%'U(4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!7I'P^`&A3G`R;EN?^`K7F]>F^`D*>'2>/GG8_H!_2O1RM?[1\F<6/_@_,
MZBBBBOI#PPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`^1-<@-MX@U*W.,Q74J';TX<CBJ%;7C"/RO&FN)C@7
M\^/IO-8M>S'9'GO<****H04444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`5]+_#3PQ_PC?A2$31[;V[_`'T^1@KD<+TR
M,#''KGUKQOX9>&3XC\60M*FZRLL3S9'!(/RKTQR1T/4`U]+````#`%<.+J?8
M1TT(_:%HHHKB.@****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`KPCXO\`C/\`M&__`.$>L93]EMFS<LK<22#^'CLO\_I7H'Q+
M\8CPMH!BMG`U*\!2`8SL'\3_`(=O<BOFUF+,68DL3DDGK79A:5_?9SUI_90E
M%%%=YS!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`?4GP]O1?>`-%E'\-L(3SGE,
MI_[+735YY\&+PW/@3R#_`,NMU)&/H</_`.S&O0Z\>JK3:.^#O%!1114%!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!X4>IHH/4T5
M\4?4A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%>K^#%"^%;,@`%BY/O\[5
MY17KGA2/R_#%BO'*%N/=B?ZUZF4K]\WY?JCS\Q?[I>O^9LT445]">,%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`'RY\1(#;?$'6D(`S<;^/]H!OZUS%=G\5X_+^)&JX'#")O_(25QE>Q3=X+
MT."?Q,****LD****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHKL_AEX9/B/Q9"TJ;K*RQ/-D<$@_*O3')'0]0#4RDHIMC2N[
M(]D^&GAC_A&_"D(FCVWMW^^GR,%<CA>F1@8X]<^M=G2````#`%+7D2DY-MG>
ME9604445(PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`*IZIJ=KH^F7&H7LHCMX$+L2>OL/4GH!5RO`?BYXS_`+8U3^Q+*3-E9M^]
M8?\`+27T^B]/KGT%:TJ;J2L1.?*KG%>)_$-UXGUZXU.ZR/,.(H\Y$<8Z*/\`
M/4DUD445ZJ22LCB;OJ%%%%,04444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'M7P(N
MF:UUJS).Q'BE4=@6#`_^@BO8*\`^"%UY/C&ZMRP`GLVP,]2&4_RS7O\`7EXE
M6J,[*+]P****P-0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"O9
MM#`70-.`&/\`1H^G^Z*\9KVS3H_*TRTC_N0HO3'117KY0O?D_(\W,G[L2S11
M17O'D!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110!\Z_&6W\GQ\\GR_O[:*3C\5Y_[YKS^O3?CC&%\8V3C^*P7
M/X2/7F5>M1?[M'#4^)A1116I`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!7TK\,/#)\.^$H3/'MO+P^?-D8*Y'RKTSP,<>
MN:\:^&WAD^)?%D"RINLK3$\^1P<'Y5Z8Y/8]@:^F0```!@"N'%U/L(Z*$?M"
MT445Q'2%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!115#6=6M="TBYU*]?;!;IN;U/H![DX`H2N[(#D?BAXS'AK0S9VD@&IW@*QX
M/,2]W_H/?UP:^<B<G)ZUJ>(==N_$FMW&IWC$R2M\JYR(T'11[`?X]ZRZ]6C2
M]G&W4X:D^9A1116Q`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!UWPQNQ9
M_$3279L+([Q'WW(R@?F17TY7R+H-V-/\0Z;>,2%@NHI#@XX#`FOKJO/QB]Y,
MZJ#T:"BBBN0W"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@#PH]310>IHKXH^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`4`D@#
MJ:]TKQ*PA-QJ-K"!DR3(G7U(%>VU[>3K2;]/U/*S)ZQ7K^@4445[1Y84444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`>(_'>#;J>C3[N7AD3&.FU@?_`&:O(Z]H^/,68-"FP?E:=2<>H0_T->+U
MZF'_`(2.*K\;"BBBMS,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBNP^&WAD^)?%D"RINLK3$\^1P<'Y5Z8Y/8]@:F4E%-L:3;
MLCV3X8>&/^$<\*1//'MO;W$TV1@J#]U>F>!V]2:[:D````&`*6O(E)R;;.]*
MRL@HHHJ1A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`5\^?%GQG_;NK_V1929T^R<[F'_`"TEZ$_0<@?C[5Z!\5?&?_"/:/\`V;92
M[=1O5(!4\Q1]"WL3T'Y]J^>*[<+2^VSGK3^R@HHHKN.8****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"OKS1;P:AH6GWHQ_I%M'+QT&Y0?ZU\AU]/_
M``UO&OOA[H\C'+)$8>G9&*C]`*X\8O=3-Z#U:.KHHHK@.H****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@#0T)=WB#3A_T\QG_`,>%>RUY+X1C$OBF
MQ4G&&9OR4G^E>M5[^4+]U)^9X^8O]XEY!1117K'G!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!Y;\<X5;POI
MTV#N2]V@^@*,3_Z"*\'KZ&^-,/F>!%?_`)Y7D;]/9A_6OGFO2PK_`'9QUOC"
MBBBNDR"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MKZ4^&'AC_A'/"D3SQ[;V]Q--D8*@_=7IG@=O4FO&_AMX9/B7Q9`LJ;K*TQ//
MD<'!^5>F.3V/8&OID````8`KBQ=3[".BA'[0M%%%<)TA1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`5FZ]K5KX?T6YU.\8B*!<X`Y
M9NRCW)XK1)`!).`*^=OBIXS_`.$CUO\`L^SDSIMDQ52K9$LG0M]!T'X^M:T:
M?M)6Z$5)\JN<?KFLW?B#6;G4[QLS3OG`Z(.RCV`K/HHKU4K*R.$****8!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`5]`_!.[,_@J:!CDV]XZJ,]
M%*JW\R:^?J]C^!%UB36K,MU$4JK_`-]`G^5<^)5Z;-:+]\]GHHHKS#L"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#PH]310>IHKX
MH^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Z'P3'O\46[?W$=O_'2/ZUZ
MI7FWP^7.O3G'2V;G_@2UZ37T>5*U#YGB9@[UOD%%%%>D<(4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`<9\5H
MS)\-]5Q_#Y3?^14KYHKZE^(%O]J\`ZW'QQ;-)S_L_-_2OEJO0PC]Q^IRU_B"
MBBBNLP"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBNP^
M&WAD^)?%D"RINLK3$\^1P<'Y5Z8Y/8]@:F4E%-L:3;LCV3X8>&/^$<\*1//'
MMO;W$TV1@J#]U>F>!V]2:[:D````&`*6O(E)R;;.]*RL@HHHJ1A1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1163XCU^U\-:'<ZG=L-L2
M_*F>7;LH^III-NR!NVIQOQ9\9G0M)_LBRE*ZA>H=S*>8HCD$^Q/0?B>U?/M7
M=7U6ZUO5;G4;Q]\\[[F]!Z`>P&!5*O5I4U3C8X9SYG<****U("BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*]%^"UVMOXY>%FQ]HM)$4>I!
M5OY*:\ZKJ/AS>"Q^(.C2MT:?RNN/OJ4'ZM6=57@T5!VDCZBHHHKR#O"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#PH]310>IHKXH
M^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`[7X=0[KJ_FX^1$3\R3_`.RU
MZ!7$?#J,B#4),<,R+^0;_&NWKZ?+E;#1^?YG@8UWKR_KH%%%%=QRA1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0!E>)X3<>%-8A`R9+*90/<H:^2J^QIXEGMY8F`*R(5(/0@C%?')!!(/45W8-
MZ-'-B-T%%%%=ISA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!7TI\+_#(\.^$XI)H]M[>XGFR.5!'RKTSP.WJ37C'PX\,GQ-XL@BE3=9VV
M)[C(X(!X7ICD]O3-?3@````P!7%BZGV$=%"/VA:***X3I"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@!"0`23@"OG#XG^,SXGUPVM
MI*3IEFQ6/#9$C]"_'7T'M]:]!^+OC/\`LG3?["L9,7MVF9F`YCB^OJW3Z9Z<
M5X)7=A:7VV<U:?V4%%%%=ISA1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!5O2[LZ?J]E>#&;>=)>?]E@?Z54HI`?9(((!!R#2UF>';
MMK_PSI5XQR\]I%(Q]R@)_6M.O&:L['HK4****0!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`'A1ZFB@]317Q1]2%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110!Z3\/EQH,[8Y-RW..HVK765SO@B$1^&('&/WKNY_[Z(_I
M715]9@U:A#T/G<2[UI>H4445TF`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%?(6LVWV+7-0M>/W-S)'P<CA
MB/Z5]>U\I>-H?(\<:XF,?Z;*P'L6)_K79@WJT<]?9&%1117><P4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1176_#CPR?$WBR"*5-UG;8GN,C@
M@'A>F.3V],U,I**NQI7=D>R_"WPQ_P`(]X4CFGCVWM]B:7(P57^%>F>!V]2:
M[BD````&`*6O(E)RDVSOBK*R"BBBI&%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%8WB?Q%:^%]!N-3NB#L&(XMV#*YZ*/\\#)K89@B,S'
M"J,D^@KYJ^)/C%O%6OLENY.FVA*0`='/=_Q[>WU-;4:7M)>1G4GRHY;4]2NM
M8U.XU"]D,EQ.Y=V/\A[`8`]A52BBO4V.(****8!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110!],_"RZ-U\.M++$%HP\1YZ;78
M#],5V->8?`^Z$OA.]MBV6AO"VWT5D7'Z@UZ?7D5E:HT=U-WB@HHHK,L****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`/7/"D?E>&+%3W0M^;$_UK9JCHRE-
M#T]3U%M&#_WR*O5]C17+3BO)'S-5WG)^84445H0%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7S+\4XC%\1]
M6&``QC88]XUKZ:KYW^,]NL/CTR#K/:1R'C'/*_C]T5U81_O#&O\`">>T445Z
M)R!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%?27PM\,?\`"/>%
M(YIX]M[?8FER,%5_A7IG@=O4FO&OAQX9/B;Q9!%*FZSML3W&1P0#PO3')[>F
M:^G````!@"N+%U/L(Z*$?M"T445PG2%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%87B[Q+;^%?#\^I3X9P-D,><&20]!_4^P--)MV0F
M[*[.&^,'C,6%C_PCUC*/M-RN;EE/*1_W?JW\L^HKPNK&H7]SJE_/?7DIEN)W
M+R.>Y/\`2J]>M2IJG&QQ3ES.X4445H0%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110!Z[\"+L+J&LV9)S)%'*!_ND@_\`
MH8KVVOG7X-WGV;Q_'#_S]6TD77T`?_V2OHJO,Q2M4.RB_<"BBBN<U"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBK.G0_:=3M(/^>DR)^;`4TKNPF[*Y[5&@
MCC6-?NJ`!]!3J**^T/EPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"O"OCI;E?$.EW./EDM3&#C^ZY/
M_L]>ZUX[\>("8=#G`X5ID)^H0C^1K?#/]XC*M\#/%Z***]0XPHHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`***ZWX<>&3XF\6012INL[;$]QD<$`\+TQR
M>WIFIE)15V-*[LCV7X6^&/\`A'O"D<T\>V]OL32Y&"J_PKTSP.WJ37<4@```
M`P!2UY$I.4FV=\59604445(PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@!DDB0QM)(P5%&68G``KYG^(OB]O%GB%FA;_B76N8[88QN&>7/
MN?Y`>]=_\8O&?V:W_P"$;L9<32KF[96^ZAZ)]3W]OK7B-=^%I67.SFK3O[J"
MBBBNPYPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@#HO`=Z;#QWHLX[W2QGZ/\`(?T:OJBOCNSN7LKZWNHR1)#(
MLBD=B#D?RK["1@Z*PZ$9K@QBU3.F@]&AU%%%<9T!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`'A1ZFB@]317Q1]2%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!6IX<B,WB/3T`R1,K?]\\_P!*RZW_``6A?Q3:D=$5R?\`O@C^
MM:X>/-6BO-&59VIR?DSU:BBBOL#YL****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KS+XX0A_!]E+@9CO
ME&<<X*/_`("O3:X;XNVXF^'5\Y!S#)%(/KO"_P#LQK2B[5$14UBSYNHHHKUS
MA"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KZ2^%OAC_`(1[PI'-/'MO
M;[$TN1@JO\*],\#MZDUXS\.?#?\`PDOBZV@ECW6=O^_N..-HZ*?J<#'IFOIT
M````8`KBQ=3[".BA'[0M%%%<)TA1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!7/>,_%$'A/P]-?R8:<_);Q_WY#T'T[GV%;LTT5O"\TTBQ
MQ(I9W8X"@=237S'X^\6R>+?$+W"$BQ@S':ID_=[M@]VZ_D.U;4*7M):[&=2?
M*O,YN\NY[^\FN[J0R3S.7=SW)J&BBO4.(****8!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7UAX1NOMO@[1K
M@L"SV<6XC^\%`/Z@U\GU])_"6[%U\.[!-V6@>2)O;YR0/R85R8M>XF;T'[UC
MMZ***\\Z@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#PH]
M310>IHKXH^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KK/A\@;7IV(!VVS8/H=
MR_\`UZY.NX^'40,VH2_Q*L:CZ'<3_(5UX"-\1%'-BW:C([VBBBOJCY\****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`KFOB!;"[\`ZW&<<6S2?]\?-_[+72U0URU-[H&I6BC+3VLL8'J6
M0C^M5%VDF*6J9\B4445[)YX4444`%%%%`!1110`4444`%%%%`!1110`445U7
MP\\,GQ/XLM[>1-UG!^_N>."@/"_B<#Z9J9245=C2N[(]E^%/AG^P/"B7,\>V
M]U#$TF1RJ?P+^1S]6-=W2````#`%+7D3DY2<F=\596"BBBI&%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`445S/CGQ7#X3\/2W>5:[D_=VT1/WG
M(Z_0=33C%R=D)M)79PGQC\9F)/\`A&;"4AW`:]93T7@JGX]3[8]:\6J2XN)K
MNYEN+B0R32N7=VZLQ.2:CKUJ=-0C9'#.3D[A1116A(4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%>Z_`
MN\$GAW4[+)S#="7\'4#_`-D->%5ZO\"KP1ZYJMD<9FMUE'_`&Q_[/6&(5Z;-
M*3M-'N=%%%>6=H4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0!X4>IHH/4T5\4?4A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5Z)\/(0NEW<_=Y
MMGY*#_[-7G=>H^!H/*\-(_\`SUE=_P!=O_LM>CE<;XB_9,XL>[4;=SI****^
MD/#"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`*0@$$$9!I:*`/CR]MVL[^YMG!#0RM&01T()']*@K=\
M:0?9O&^N1XQ_ILK#Z%B1_.L*O9B[I,\]JS"BBBJ$%%%%`!1110`4444`%%%%
M`!1110`5]'_"GPS_`&!X42YGCVWNH8FDR.53^!?R.?JQKQKX>>&3XG\66]O(
MFZS@_?W/'!0'A?Q.!],U]/@```#`%<6+J?81T4(_:%HHHKA.D****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`BN;B*TMI;B>18X8D+N['`4`
M9))KY?\`'/BN;Q;XAEN\L+.+,=K&3]U,]<>IZG\!VKO?C'XSWO\`\(S8R?*I
M#WK`=^JIG\B?P]Z\=KT,+2LN=G+6G=\J"BBBNLP"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*[
MKX0WAM?B%:1@X6YBEA;C_9W?S45PM;G@N[-CXUT6<-M`O(U8YQ\K,%/Z$U%1
M7@T5%VDF?5U%%%>.=X4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110!X4>IHH/4T5\4?4A1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5Z[X6A,'AF
MP0C!,9?_`+Z);^M>15[5I<1@TFSA/6.!%/X*!7K91']Y*7D>=F3]R*\RW111
M7OGCA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`'S3\6(##\1M2)SB01.,_]<U'\P:XNO3/C?;F
M/QC:38^66R7G'<.__P!:O,Z]:B[TT<-16DPHHHK4@****`"BBB@`HHHH`***
M*`"BBNJ^'GAD^)_%EO;R)NLX/W]SQP4!X7\3@?3-3*2BKL:5W9'LOPI\,_V!
MX42YGCVWNH8FDR.53^!?R.?JQKNZ0````8`I:\B<G*3DSOBK*P4445(PHHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N5\?>+HO"7AZ2=2K7T^8[
M:,GDMC[V/0=?R'>NCO+N"PLYKNYD$<$*%Y'/0`=37RYXR\43^+/$,U_)E8!\
MEO&?X$'3\3U/_P!:MZ%+GEKLC*K/E7F84TTEQ/)/-(TDLC%W=CDLQ.22?6F4
M45ZAQA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!3XI&AF25#AD8,#[BF44`?8T$RW%O',
MA!21`ZD>A&:DKG_`]T+SP-HDRMN_T2-"?=1M/Z@UT%>+)6;1Z"=U<****0PH
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`'PQF:9(EZNP4?C7N5>-Z#&9/$&GJ!G%PA_`
M,#_2O9*]W*(^[.7H>3F3]Z*"BBBO8/,"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/&OCQ;<Z'
M=!1_RVC9L?[A`S^?ZUXU7OWQOMO-\'6DX4$PWJY..0"C#K]<5X#7IX9WIHXZ
MR]\****Z#(****`"BBB@`HHHH`****`"OH_X4^&?[`\*)<SQ[;W4,329'*I_
M`OY'/U8UXU\//#)\3^++>WD3=9P?O[GC@H#POXG`^F:^GP```!@"N+%U/L(Z
M*$?M"T445PG2%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`445R'
MQ$\8+X2\/,\+#^T+G,=LN1P>[D>@S^>!WJHQ<G9";25V>?\`QB\:"[G_`.$;
ML)088B&NW4_>;J$_#J??'H:\DITDCRR-)([/(Y+,S'))/4DTVO6IP4(\J.&4
MG)W844459(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`?1OP>O!<_#ZWB&<VT\L1Y
MS_%O_DXKO:\D^!-YOTG5[+C]U.DH]?F4C_V2O6Z\FNK5&=U-W@@HHHK(L***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#PH]310>IHKXH^I"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@#>\&1F3Q3:'&0@=CQT^4_U(KU>O-OA]'NUR=R
MN0EN<''0EE_^O7I-?1Y5&U"_=GB9@[UK>04445Z1PA1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`'&?%6V^T_#K4\*"T?ER#C.,2+DCTXS7S17UCXMMOM?@_68``2]E+@$9YV$C
M]:^3J]#"/W6CEKKWD%%%%=9@%%%%`!1110`4444`%%%=/X!\-GQ/XKMK1US:
MQ'SKCTV#M^)P/H3Z5,I**NQI7=CV7X2^&CH?A1;N9,7>H$3/D<JG\"_D<_4F
MN^I%4*H4=`,"EKR)R<I.3.^*Y58****D84444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`%:_O[;3+&:]O)1%;PH7=SV`KY:\7>);CQ7X@GU*;*QGY(
M(_[D8Z#Z]S[FNX^+_C3^T+W_`(1ZQES:V[9NF5N'D'\/'8?S^E>5UZ.&I<JY
MGNSDK3N[(****ZC$****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#U+X&7;1^)
MM1L\_)-:>9CU*N`/T<U[Q7S3\*+LVOQ$TX!L+,)(FR<9!0D#\P*^EJ\W%*U0
MZZ#]T****YC8****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#PH]31
M0>IHKXH^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#NOAS'_P`A&0CG]VH/_?6?
MZ5W=<G\/HPNA3OCEK@\^H"K_`/7KK*^IP$>7#Q1\_C'>O(****[#F"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`&N@DC9&Z,"#7QW<0M;74L#_`'HW9#]0<5]C5\I^-[1K'QQK
M4+`Y^UR.,^C'</T(KLP;U:.>NM$S!HHHKO.8****`"BBB@`HHHH`*^B_A+X9
M_L/PLM[,F+O4,2MZJG\"_D<^N2:\;\`^&SXG\5VUHZYM8CYUQZ;!V_$X'T)]
M*^HE4*H4=`,"N+%U-.1'10C]H6BBBN$Z0HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"N*^)/C$>%=`9+=Q_:-V#';C&=H[OSZ?S(KJM4U*UTC3;
MC4+R58X($+LQ/IV'J3Z5\L>*/$-SXHU^XU.YRN\[8H\Y$:#HH_SU)KHP]+GE
M=[(RJSY59;F0S,[%F8LS')).232445Z9QA1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`&MX6N_L/BS2+DOL6.\B+-Z+N&?TS7UI7QLK%6#`\@Y%?8%A
M=+?:=:W:?=GA249]&`/]:X<8MF=-![HLT445Q'0%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110!X4>IHH/4T5\4?4A1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110!ZOX-C$?A:TXP6WL??YC_3%;U4-$C$6A:>@&,6Z9'OM&?UJ_7V%"/+2
MC'R1\U5?-4D_-A1116IF%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%?./Q@LOLGQ!N)>,74,<
MP]N-G_LE?1U>*_':P"W>CZ@JG+I)`Y_W2&7_`-":NC"NU0RK*\3Q^BBBO3.,
M****`"BBB@`HHKI_`/AL^)_%=M:.N;6(^=<>FP=OQ.!]"?2IE)15V-*[L>R?
M"7PS_8?A9;V9,7>H8E;U5/X%_(Y]<DUW](JA5"CH!@4M>1.3E)R9WQ7*K!11
M14C"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHKA/B?XR'AG0S:VD@&
MI7@*18/,:]W_`,/<_6JA%RERH4FHJ[//_B[XT_M74?[!L92;*T?]^RD8DE';
MCLO\\^@KS"@DDDDY)HKUH04(\J.&4G)W844459(4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`5]2_#Z\^W>`-%F_NVPB_[X)3_`-EKY:KZ'^#%[]I\
M!B`];6ZDC'T.'_\`9C7+BU>%S:@_>/0Z***\XZPHHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M*=&ADD5%&68@#ZTVM3PY;M<^(]/C7J)E<_1?F/Z"JIQYY*/<F<N6+?8]@551
M%51A5&`/04M%%?9GS`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%>??&33S>>`WG'6SN
M(YOJ#E#_`.A_I7H-9NOZ:-7\/:AIQQFYMWC4D9PQ!P?P.#5TY<LDR9*\6CY'
MHH92K%6!!!P0>U%>P<`4444`%%%%`!7T7\)?#/\`8?A9;V9,7>H8E;U5/X%_
M(Y]<DUXWX!\-GQ/XKMK1US:Q'SKCTV#M^)P/H3Z5]1*H50HZ`8%<6+J:<B.B
MA'[0M%%%<)TA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`4=7U6U
MT32KG4KUPD$";F.>3Z`>Y/`KY8\1Z]=^)=<N-3NV.Z4X1,Y$:#HH^G\\GO79
M_%GQF-<U8:/92;K"R<[V`_UDO0_@.GUS[5YO7HX:ER+F>[.2K/F=D%%%%=1B
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!7M7P(NV:SUJR).
MV.2*5?JP8'_T$5XK7IGP1NO)\875N2`)[-L#/4JRG^6:QQ"O39I2=IH]^HHH
MKRCM"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/
MJ0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`KJ?`5L)M?>9@<00LP/HQP/Y$URU>B?#VU\
MO3+JZ.<RRA`,=E'7\V/Y5V9?#GQ$?+4Y<9/EHL[&BBBOJ3P`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`/EOX@Z0=&\<ZI;A2(Y)?/CR,95_FX]@21^%<S7LOQS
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
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`'T%\$[MI_!,T#$G[/>.JC/0%5;^9->D5XS\![KYM;M"W40RJ,_[P/_`++7
MLU>575JC.VD[P04445B:!1110`4444`%%%%`!1110`4444`%%%%`!1110!X4
M>IHH/4T5\4?4A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%=/X(TK[=K'VN1<PVF&Y[N?N_ER?P
M%<U'&\LBQQJ6=R%50,DD]!7L&@Z4NCZ1#:\&3[TK#NYZ_P"'T%>AEV']K5YG
MLOZ1QXVM[.G9;LTZ***^E/""BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@#`\8^&H?%?AV?3I,++]^"0C[D@Z'^8/L:P_A?X.G\*Z+-)J$0CU&Z?,J
M[@=B+PJY!(/<_C7=T5:J24>3H3RKFY@HHHJ"@HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`*\R^+GC/\`L?2_[#L9<7UXO[UAUBB_Q/3\^G%=KXF\0VOA
MC0KC4[H@B,8CCS@R.>BBOEC5-3NM8U2XU&\DWW%PY=SZ>@'L!@#V%=6&I<SY
MGLC&M.RLBI1117HG(%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110!Z+\%;L0>.7A9L?:+21`/4@JW\E-?0M?+OPYO
M!8_$'1I3G#S^5P<??4H/U85]15YV+5IW.N@_="BBBN4V"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@#PH]310>IHKXH^I"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHK3T'1I=;
MU%;=,K$OS2R?W5_Q/:JA"4Y*,=V3*2BG)['1>!=#\V4ZM<)^[C)6`$=6[M^'
M3Z_2O0*B@@BM;>."%`D4:A54=@*EKZO#4%0IJ"^9\]7K.K-R84445T&(4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4A(52S$!0,DGM2UY5\7_`!H-/L/^$?L91]JN5S<,
MIYCC_N_5OY9]JN$'.7*B9245=G`_$OQD?%.O&&UD)TRS)2$9X=OXG_'M[?4U
MQ%%%>M&*BK(X6VW=A1115""BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`MZ7=FPU>RO!R;>=)>?]E@?Z5]?`@@$'
M(-?&U?7'AV\;4/#6EWCG+SVD4C'W*`G]:XL8MF=&'>Z-*BBBN$Z0HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`\*/4T4'J:*^*/J0HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHJ6VMIK
MRYCM[>-I)I#A57O0DV[(3=M6/LK*?4+N.UMD+RR'`'I[GVKUO1-&@T33UMXO
MFD/,LG=V_P`/055\.>'8="M<MMDO)!^]E`Z?[*^W\_R`W*^CP&"]BN>?Q/\`
M`\3%XKVKY8[?F%%%%>D<04444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444V1UBC:1V"HH+
M,3T`'>@#&\6>)+;PMX?GU*XPS*-L,>X`R2'H!_GIFOEG4=0N=5U&XO[R4RW$
M[EW8^I_H.@]JZCXC>,&\6>(6,#G^SK4F.V&,;O5S]?Y8]ZXZO3P]+DC=[LXZ
ML^9Z;!111709!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!7TS\+;LW?P[TLLP+1!XCSG&UV`_3%?,U>]_
M`^[\WPG>VI;+07A(7GA65<?J#7+BE>G<VH/WCT^BBBO..L****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`/"CU-%!ZFBOBCZD****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHK:T/PU>ZV^Y!Y5L#\
MTSCCZ`=S5TZ<JDN6"NR9SC!<TG9&?I^G7.J7:VUI&7D;KZ*/4GL*]1\/^';?
M0K<XQ)=./WDI'Z#T'\_RQ<TK2+/1[7R+2/`/WW/+.?4FKU?0X/`1H>]+67Y'
MBXG%NK[L=$%%%%>B<04444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%>3?&'QH+.T_X
M1NPE'GSKF[=&Y1#_``<=V[^WUKN?&7B>#PGX?FU"3#3'Y+>,_P`<AZ#Z=S["
MOER\O)]0O9KNZD,D\SEW<]R:ZL-2YGS/9&%:=ERH@HHHKT3E"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`KU[X$7:K?ZS9$G=)%'*H[84L#_`.A"O(:]`^#5X+;Q\D)_Y>K:2(<]
MQA__`&2L:ZO39=-VFCZ*HHHKRCN"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@#PH]310>IHKXH^I"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBI;>VGNYA#;0O+(>BHI)H2;=D)NVK(JFM;6>]G6"VA>65NB
MH,FNNTGP#/+B35)?)7_GC$06_$]!^&?PKMK#3;/3(?*L[=(D/7`Y;ZGJ?QKT
ML/EE2IK/W5^)PUL?"&D-7^!RNA^!(XBMQJS"1^HMU/RC_>/?Z#CZUV:(L:*B
M*JHHPJJ,`#T%.HKW:.'IT8V@CRJM:=5WDPHHHK8R"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`IDTT=O"\TSK'&BEF=C@*!W-/K.UW1X=?T2ZTNXFFAAN%"N\#;7
M`R#P<'KC!]1FFK7U!GSC\0/%S^+?$+S1DBPM\QVR\].[<]SC\L5RE>N:K\"[
MQ"S:3JT,JD\1W2%"!_O+G/Y"N*U+X=^+-+R9]%N)$SC=;@3`_P#?.3^=>I3J
M4[)19Q2C.]VCF**=)&\+E)$9''56&"/PIM;&84444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%=%X"O
M/L'CS19^QN5C/T?Y/_9JYVI[*Y>ROK>ZC.'@E613[@@C^53)730T[.Y]AT4U
M&#HK#H1FG5XQZ`4444`%%%%`!1110`4444`%%%%`!1110`4444`>%'J:*#U-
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
MA2?A?_GOJ7_?Y/\`XBC_`(4GX7_Y[ZE_W^3_`.(H^M4P]C(^?**^B$^#'A-%
MPPOG/]YI^?T`IW_"FO"7_/.\_P#`C_ZU'UJF/V,CYUHKZ*'P:\)9_P!7>?\`
M@0?\*M?\*E\&?]`M_P#P*E_^*I?6Z?F'L)'S717TI_PJ7P9_T"W_`/`J7_XJ
MGCX4^"@`/[&S[_:IO_BZ/K<.S#V$CR+X0WAM?B%:1@X6YBEA;C_9W?S45](5
MS&E_#[PMHVH17^GZ7Y-U$<QR>?*V.,="Q'0FNGKDKU(U)71O3BXJS"BBBL30
M****`"BBB@`HHHH`****`"BBB@`HHHH`\V_X5]JQ_P"7BR_[[;_XFGI\/-0)
M'F7=JH[[=Q_H*]&HKS_[,P_9_>=GU^MW.#3X<N5&_5`&[A8,C\]PJ1/AU&"-
M^I.P[[80/ZFNXHJUEV&7V?Q?^9+QM?\`F_!'(I\/=,"C?=7;-W*LH'_H)J:/
MP%HZ$;FNG_WI!_0"NHHJU@L.OL(AXJL_M&"O@S054`V18@=3,_/ZU/%X7T2$
M@KIT)P<_/EOYFM>BM%AZ*V@ON1+K57O)_>45T;2U.5TVS!]H%_PJU%!#`"(8
MDC![(H%245HH16R(<I/=A1115$A1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`454N=4L+/(N+R&,C^$N,_EUK'N?&NEPY$(FG/;:N!^N/
MY4U%O8ER2W9T=%<)<^.[I\BVM(HAZN2Y_I6/<^)-7NL[[V10>T?R?RJU2D0Z
ML3TZ:Y@MEW3S1Q+ZNP7^=9[>)=&1BIOX\CT!(_,"O+G=I&+.Q9CU).33:M4E
MW(=9]$>T4445@=`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4455U*Y>STVYN8PI>*,NH;ID#O0#+5%>??\)UJ?\`SPL_
M^^&_^*H_X3K4_P#GA9_]\-_\56GLI&?M8GH-%>??\)UJ?_/"S_[X;_XJC_A.
MM3_YX6?_`'PW_P`51[*0>UB>@T5Y]_PG6I_\\+/_`+X;_P"*J]HWBV_U#5K>
MTEAMA'(2"45@>A/K[4G3D@56+=CLZ***@T"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"JNI<:7=_]
M<7_]!-6JJZE_R"[S_K@__H)IK<3V/(:***ZSB"BBB@`HHHH`]HHK@O\`A.[[
M_GUMO_'O\:/^$[OO^?6V_P#'O\:Y_9R.KVL3O:*X+_A.[[_GUMO_`![_`!H_
MX3N^_P"?6V_\>_QH]G(/:Q.]HK@O^$[OO^?6V_\`'O\`&C_A.[[_`)];;_Q[
M_&CV<@]K$[VBJ]E=Q7]E#=0GY)%R/;U'X'BK%9F@4444`%%%%`!1110`4444
M`%%%!.*`"BN(O/'$Z7<J6UO"\"L0C-G+#UZU#_PG=]_SZVW_`(]_C5^SD9^U
MB=[17!?\)W??\^MM_P"/?XT?\)W??\^MM_X]_C3]G(/:Q.]HK@O^$[OO^?6V
M_P#'O\:/^$[OO^?6V_\`'O\`&CV<@]K$[VBBBLS0**Y/7/%5UI>JR6D4$+H@
M4@MG/(SZUG?\)W??\^MM_P"/?XU:IR:N9NI%.QWM%<%_PG=]_P`^MM_X]_C1
M_P`)W??\^MM_X]_C3]G(/:Q.]HK@O^$[OO\`GUMO_'O\:/\`A.[[_GUMO_'O
M\:/9R#VL3O:*X+_A.[[_`)];;_Q[_&C_`(3N^_Y];;_Q[_&CV<@]K$[VBN"_
MX3N^_P"?6V_\>_QH_P"$[OO^?6V_\>_QH]G(/:Q.]HK@O^$[OO\`GUMO_'O\
M:/\`A.[[_GUMO_'O\:/9R#VL3O:*X+_A.[[_`)];;_Q[_&C_`(3N^_Y];;_Q
M[_&CV<@]K$[VBN"_X3N^_P"?6V_\>_QH_P"$[OO^?6V_\>_QH]G(/:Q.]HK@
MO^$[OO\`GUMO_'O\:/\`A.[[_GUMO_'O\:/9R#VL3O:*P/#6NSZW]J\Z*./R
M=F-F><Y]?I6_4--.S+335T%%-D;9&S#J`37"?\)W??\`/K;?^/?XTXQ<MA2F
MH[G>T5P7_"=WW_/K;?\`CW^-'_"=WW_/K;?^/?XU7LY$^UB=[17!?\)W??\`
M/K;?^/?XT?\`"=WW_/K;?^/?XT>SD'M8G>T5C>'-8FUFSEFFC1&238`F<8P#
MW^M;-0U9V+3NKH****0PHHHH`****`"BBFR-LC9AU`)H`=17!?\`"=WW_/K;
M?^/?XT?\)W??\^MM_P"/?XUI[.1G[6)WM%<%_P`)W??\^MM_X]_C1_PG=]_S
MZVW_`(]_C1[.0>UB=[17!?\`"=WW_/K;?^/?XUTGAS6)M9LY9IHT1DDV`)G&
M,`]_K2<&E=CC4BW9&S1114%A1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%9^N_\@&^_ZX-_*M"L_7?^0#??]<&_E36XI;,\
MGHHHKK.(****`"M?PO\`\C)9_P"\?_03616OX7_Y&2S_`-X_^@FE+9CC\2/4
M:***Y#M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"JNI?\@N\_P"N#_\`H)JU574O^07>?]<'_P#0
M336XGL>0T445UG$%%%%`!1110`4444`%%%%`!1110!V'@C5=DSZ;*?E?+Q9]
M>X_+G\#7<5XW!-);3QS1-MDC8,I]"*]9TV^CU+3X;N/HZ\C^Z>X_.L*L;.YT
M4I75BW11161L%%%%`!1110`4444`%<]XNU7[!I9MXVQ/<Y48[+W/]/QKH&94
M4LQ"J!DDGH*\JUS4VU759;C)\L';$/11T_Q_&KIQNS.I*R,VBBBNDY0HHHH`
M****`/:****XSN/-/&'_`",D_P#NI_Z"*PJW?&'_`",D_P#NI_Z"*PJZX_"C
MCG\3"BBBF2%%%%`!1110`4444`%%%%`!1110`4444`%%%%`':>`/^8C_`-L_
M_9J[2N+\`?\`,1_[9_\`LU=I7-4^)G52^!#)O]1)_NG^5>-5[+-_J)/]T_RK
MQJKH]2*W0****V,`HHHH`[[P)_R"[G_KO_[**ZJN5\"?\@NY_P"N_P#[**ZJ
MN:?Q,ZZ?PH****@L****`"BBB@`IDW^HD_W3_*GTR;_42?[I_E0!XU11178<
M(4444`%=]X$_Y!=S_P!=_P#V45P-=]X$_P"07<_]=_\`V45%3X32E\1U5%%%
M<QU!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%-=UC1G=@JJ,EB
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
M`]F8_P#LM+GCW#DEV.7HKK%\!WF/FO(`?8$U,O@&3^+45`]HL_UH]I'N/V<N
MQQM%=NO@*,8WZ@Y]<18_K4G_``@=K_S^S?\`?(I>TB/V4CK:***YCJ"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`Y'Q#X26??=Z<@67J\(X#>Z^A]JQ-"\,W&J2^9<!X;5#AB1AF(Z@?XUZ316B
MJ-*QFZ46[D5M;0VEND%O&L<2#`45+1169H%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`5F>(O\`D7K[_KF:TZQ_%,HB\.7ASRRA1^+`4X[H4MF>
M7T445UG$%%%%`!6UX2_Y&:S_`.!_^@-6+6UX2_Y&:S_X'_Z`U*7PLJ/Q(].H
MHHKD.P****`"BBB@`HHHH`****`"BBB@`HHHH`****`"N.\??ZBQ_P!Y_P"0
MKL:XOQ\W.GKG_GH2/^^?_KU=/XD14^%G%T445TG(%%%%`!7I'@S_`)%Y/^NC
M5YO7I'@S_D7D_P"NC5G5^$UH_$=!1117.=(4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!14
M5S<):VLMQ)]R)"Y^@%>='QAK.3_I"8S_`,\U_P`*J,'+8B4U'<]*HKSC_A,]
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
MS71:?X,T^U(>X+74@_O<+^7^)J'4BBU3DSC-+T6]U:3%O%^[!^:5N%'X]_PK
MT+1M"M=&A(C^>=AAY6')]AZ"M-$6-`B*%51@*HP!3JQE-R-X4U$****@T"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"L/6NK?4?RHHJH[DRV.)U+[LW^__6LFBBNF
M.QR2W"GQ?ZU/]X444Q'16'^M;_=KM]-_X]_Q'\J**PJ'33+E%%%9&H4444`%
M%%%`!1110`4444`%%%%`!1110`4A^Z?I110!C5C'[Q^M%%:1,I"44451(5<T
M_P"])]!112>PUN;MA_JF_P!ZK=%%9LU6P4444AA1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
7`%%%%`!1110`4444`%%%%`!1110!_]E%
`


#End
