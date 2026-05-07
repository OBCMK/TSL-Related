#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
20.12.2007  -  version 2.4












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* v: 1.0, Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Jul/02
* v: 1.1, Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Jul/03
* v: 1.2, Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Jul/04
* v: 1.3, Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Sep/11
* v: 1.4, Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Sep/12
* v:1.5 Revision.  Date 12-Sep-2007  Author: Alberto Jena (aj@hsb-cad.com)
* v:1.6 Revision.  Date 18-Sep-2007  Author: Anno Sportel (as@hsb-cad.com)
* v:1.7 Revision.  Date 24-Sep-2007  Author: Roberto Hallo (rh@hsb-cad.com)
* v:1.8 Revision.  Date 28-Sep-2007  Author: Roberto Hallo (rh@hsb-cad.com)
* v:1.9 Revision.  Date 11-Oct-2007  Author: Anno Sportel (as@hsb-cad.com)
* modified by: Anno Sportel (as@hsb-cad.com)
* date: 07.11.2007
* version 2.0: Add vectors to steeltool
* date: 11.12.2007
* version 2.1: Add option to dis-/enable tooling on track
* version 2.2: Pass option through on auto mode
* date: 20.12.2007
* version 2.3: Only check adjecent studs towards the middle of the bracing
* version 2.4: Also remove visualization of indent when track tooling is turned off
*
*/

//Units 
U(1,"mm");

String strSide [] = {T("Arrow side"), T("Opposite side"), T("Both sides")};
PropString strSideS(0,strSide,T("Apply to Side"),2);
int bSide = strSide.find(strSideS, 2);

String strManAuto [] = {T("Automatic"), T("Manual")};
PropString strManAu (1,strManAuto,T("Insert Method"),0);
//int bManAuto = strManAuto.find(strManAu);

PropDouble dOptiAngl(0, U(45), T("Optimun Angle"));
PropDouble dMinAngl(1, U(25), T("Min Angle"));
PropDouble dMaxAngl(2, U(60), T("Max Angle"));
PropDouble dMinLen(3, U(1500), T("Min Length (mm)"));
PropDouble dMaxLen(4, U(4500), T("Max Length (mm)"));

String strYesNo [] = {T("Yes"), T("No")};
PropString strErr (2,strYesNo,T("|Allow bracing with errors|"),1);
int bErr = strYesNo.find(strErr, 1);

PropDouble dFix(5, U(100), T("|Fixing clearance|"));

String sArHoleCode[] = {T("06"), T("07"), T("08"), T("09"),T("DM")};
double dRad[] = {6, 7, 8, 9, 9}; 

int nHCode[0];

PropString sHoleCode(3, sArHoleCode, T("|Hole Code|"), 3);
int nHCode1 = sArHoleCode.find(sHoleCode,3);
nHCode.append(nHCode1);

PropString sApplyToolingToTrack(4, strYesNo, T("Apply tooling to track"),1);
int arNYesNo[] = {_kYes, _kNo};
int bApplyToolingToTrack = arNYesNo[strYesNo.find(sApplyToolingToTrack,1)];

String arSFixingObject[] = {"Rivet",  "<none>"};

String arSFixing[0];
PropString sFixing01(5, arSFixingObject, T("Part 1 - Fixings"),0);arSFixing.append(sFixing01);
PropString sFixing02(6, arSFixingObject, T("Part 2 - Fixings"),0);arSFixing.append(sFixing02);
PropString sFixing03(7, arSFixingObject, T("Part 3 - Fixings"),0);arSFixing.append(sFixing03);
PropString sFixing04(8, arSFixingObject, T("Part 4 - Fixings"),0);arSFixing.append(sFixing04);
PropString sFixing05(9, arSFixingObject, T("Part 5 - Fixings"),0);arSFixing.append(sFixing05);
PropString sFixing06(10, arSFixingObject, T("Part 6 - Fixings"),0);arSFixing.append(sFixing06);

if( _bOnInsert )
{
	showDialogOnce("|_Default|");
}

int bManAuto = strManAuto.find(strManAu);
strManAu.setReadOnly(TRUE);

if( _bOnInsert )
{
	if( insertCycleCount() > 1 )
	{
		eraseInstance();
		return;
	}
	
	if( bManAuto)
	{
		_Beam.append(getBeam(T("Select Left Beam")));
		_Beam.append(getBeam(T("Select Right Beam")));
		
		return;
	}
	else
	{
		PrEntity ssE(T("Select one or more elements"), ElementWallSF());
		if( ssE.go() )
		{
			_Element.append(ssE.elementSet());
		}
	
		String sScriptName = scriptName();
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
	
		int nArPropInt[0];
		double dArPropDouble[0];
		dArPropDouble.append(dOptiAngl); //00
		dArPropDouble.append(dMinAngl); //01
		dArPropDouble.append(dMaxAngl); //02
		dArPropDouble.append(dMinLen); //03
		dArPropDouble.append(dMaxLen); //04
		dArPropDouble.append(dFix); //05
		String sArPropString[0];
		sArPropString.append(strSideS);//00
		sArPropString.append(strManAu);  //01
		sArPropString.append(strErr); //02
		sArPropString.append(sHoleCode); //03
		sArPropString.append(sApplyToolingToTrack); //04
		sArPropString.append(sFixing01); //05
		sArPropString.append(sFixing02); //06
		sArPropString.append(sFixing03); //07
		sArPropString.append(sFixing04); //08
		sArPropString.append(sFixing05); //09
		sArPropString.append(sFixing06); //10
		
		Point3d ptAr[0];
		GenBeam gBmAr[0];
		Element elAr[0];
		
		for( int e=0;e<_Element.length();e++ ){
			elAr.setLength(0);
			elAr.append(_Element[e]);
			
			TslInst thisTsl;
			thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, elAr, ptAr, nArPropInt, dArPropDouble, sArPropString);
		}
		eraseInstance();
		return;		
	}
}

String sTriggerDeleteConstruction = T("Delete constuction");
addRecalcTrigger(_kContext, sTriggerDeleteConstruction );

Display dp(-1);

if (_bOnWriteEnabled==FALSE)
{
	Map mpView=_Map.getMap("mpView");
	for (int m=0; m<mpView.length()-1; m+=2)
	{
		Point3d ptView = mpView.getPoint3d(m);
		Vector3d vecView = _XW;
		LineSeg ls (ptView-vecView*U(30), ptView+vecView*U(30));
		dp.draw(ls);
	}
	return;
}

if (_Map.hasMap("mpBeam"))
{
	Map mp=_Map.getMap("mpBeam");
	//for (int i=0; i<mp.length(); i++)
	while( mp.hasEntity("bmStrap") )
	{
		Entity ent = mp.getEntity("bmStrap");
		ent.dbErase();
		mp.removeAt("bmStrap", TRUE);
	}
}

_Map=Map();

//Erase tsl, beams are already removed
if( _bOnWriteEnabled && _kExecuteKey==sTriggerDeleteConstruction ){
      eraseInstance();
      return;
}


Map mpBeam;
Map mpView;

if(bManAuto)
{
	//Left and Right Beam
	Beam bmLeft =  _Beam[0], bmRight =  _Beam[1];
		
	Element el = _Beam0.element();
	Beam arBm[]= el.beam();

	if(arBm.length() ==0)
	{
		reportNotice("\n"+T("The Wall must be generated to apply the TSL"));
		eraseInstance();
		return;	
	}

	//Element Vectors
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	vx.vis(el.ptOrg(),2);
	vy.vis(el.ptOrg(),2);
	vz.vis(el.ptOrg(),2);

	_Pt0 = el.ptOrg();
	
	Beam arBmVert[] = vx.filterBeamsPerpendicularSort(arBm);
	arBmVert = bmLeft.filterGenBeamsNotThis(arBmVert);
	arBmVert = bmRight.filterGenBeamsNotThis(arBmVert);
	Beam bmVertPrev;
	Beam bmAfterBmLeft;
	Beam bmBeforeBmRight;
	int bBmLeftSet = FALSE;
	int bBmRightSet = FALSE;
	if( arBmVert.length() > 0 ){
		bmVertPrev = arBmVert[0];
	}
	for( int i=1;i<arBmVert.length();i++ ){
		Beam bmVert = arBmVert[i];

		if( vx.dotProduct(bmLeft.ptCen() - bmVert.ptCen()) < 0 && !bBmLeftSet){
			bmAfterBmLeft = bmVert;
			bBmLeftSet = TRUE;
		}
		if( vx.dotProduct(bmRight.ptCen() - bmVert.ptCen()) < 0 && !bBmRightSet){
			bmBeforeBmRight = bmVertPrev;
			bBmRightSet = TRUE;
		}
		
		if( bBmRightSet && bBmLeftSet )break;
		
		bmVertPrev = bmVert;
	}

	double d2=vx.dotProduct( (bmAfterBmLeft.ptCen() - vx * .5 * bmAfterBmLeft.dD(vx)) - (bmLeft.ptCen() + vx * .5 * bmLeft.dD(vx)) );
	if( vx.dotProduct( (bmAfterBmLeft.ptCen() - vx * .5 * bmAfterBmLeft.dD(vx)) - (bmLeft.ptCen() + vx * .5 * bmLeft.dD(vx)) ) < dFix ){
		reportWarning(T("|Beam on the left is too close to stud after this beam.|"));
	}
	double d3=vx.dotProduct( (bmRight.ptCen() - vx * .5 * bmRight.dD(vx)) - (bmBeforeBmRight.ptCen() + vx * .5 * bmBeforeBmRight.dD(vx)) );
	if( vx.dotProduct( (bmRight.ptCen() - vx * .5 * bmRight.dD(vx)) - (bmBeforeBmRight.ptCen() + vx * .5 * bmBeforeBmRight.dD(vx)) ) < dFix ){
		reportWarning(T("|Beam on the right is too close to stud before this beam.|"));
	}
	
	Vector3d vecBetw (bmRight.ptCen() - bmLeft.ptCen());
	vecBetw.normalize();
	
	if(vx.dotProduct(vecBetw) < 0)
	{
		Beam bmaux;
		bmaux = bmLeft;
		bmLeft = bmRight;
		bmRight = bmaux;
	}
	
	Opening op [] = el.opening();

	//Cast to don't allow to apply bracing over openings
	if(op.length() != 0)
	{
		LineSeg ln (bmLeft.ptCen(), bmRight.ptCen());
		double dDist = abs(vx.dotProduct(bmLeft.ptCen() - bmRight.ptCen()));

		Body bdInter (ln.ptMid(), vx, vy, vz, dDist, U(5000), el.dBeamWidth(), 0,0,0);
		//bdInter.vis();
		for(int i = 0; i < op.length(); i++)
		{
			PLine plOp = op[i].plShape();
			Body bdOp (plOp, vz*el.dBeamWidth(), 0);
			//bdOp.vis(1);
		
			if(bdOp.hasIntersection(bdInter))
			{
				reportNotice("\n"+ T("The bracing could not pass below or above an opening, please select others studs"));
				eraseInstance();
				return;
			}
		}
	}

	//Cast for adjacent beams
	Body bdLeft (bmLeft.ptCen() + vx * .5 * dFix, vx,vy,vz, bmLeft.dD(vx)+dFix, U(5000), bmLeft.dD(vz), 0,0,0);

	Body bdRight (bmRight.ptCen() - vx * .5 * dFix, vx,vy,vz, bmRight.dD(vx)+dFix, U(5000), bmRight.dD(vz), 0,0,0);

	Beam bmVer [] = vx.filterBeamsPerpendicularSort(arBm);
	Beam bmHori [] = vy.filterBeamsPerpendicularSort(arBm);
	
	//if (bmHori.length()<2 || bmHori.length()<2)
			//continue;
		
		Beam bmTop=bmHori [bmHori .length()-1];
		Beam bmBottom=bmHori [0];


	//Remove the selected beams
	for(int i=0; i<bmVer.length(); i++)
	{
		if(bmLeft == bmVer[i] || bmRight == bmVer[i])
		{
			bmVer.removeAt(i);
			i--;
		}
	}

	//Casting if selected beams has adiacent beams
	for(int i=0; i <bmVer.length(); i++)
	{
		if(bdLeft.hasIntersection(bmVer[i].envelopeBody()) || bdRight.hasIntersection(bmVer[i].envelopeBody()) )
		{
			reportNotice("\n"+T("Adjacent studs are less 100 mm please select others studs"));
			eraseInstance();
			return;
		}
	}

	//Cast the max length of Bracing
	Body bdBmLeft = bmLeft.realBody();
	Point3d ptTopL [] = bdBmLeft.extremeVertices(-vy);
	Point3d ptLeftTop1 = bmLeft.ptCen() + vz*bmLeft.dD(vz)*.5 + vy*(abs(vy.dotProduct(bmLeft.ptCen()- ptTopL [0]))) + vx*((bmLeft.dD(vx)*.5)+U(30))-vy*bmLeft.dD(vx)*.5;
	//ptLeftTop1.vis(3);

	Body bdBmRight = bmRight.realBody();
	Point3d ptBotR [] = bdBmRight.extremeVertices(vy);
	Point3d ptRightBot1 = bmRight.ptCen() + vz*bmRight.dD(vz)*.5 - vy*(abs(vy.dotProduct(bmRight.ptCen()- ptBotR [0]))) - vx*((bmRight.dD(vx)*.5)+U(30)) + vy*bmRight.dD(vx)*.5;
	//ptRightBot1.vis(3);

	Vector3d vecXBra1 (ptLeftTop1 - ptRightBot1);
	vecXBra1.normalize();
	//vecXBra1.vis(ptRightBot1);

	ptLeftTop1 = ptLeftTop1 + vecXBra1*U(15);
	ptRightBot1= ptRightBot1 - vecXBra1*U(15);

	double dBraLength = abs(vecXBra1.dotProduct(ptLeftTop1 - ptRightBot1));
	
	if(dBraLength > dMaxLen)
	{
		reportNotice("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
		
		eraseInstance();
		return;

	}
	else if(dBraLength < dMinLen)
	{
		reportNotice("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
		eraseInstance();
		return;
		
	}
	
	Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
	vecYBra1.normalize();
	ptLeftTop1.vis(1);
	PLine plBra1 (vz);
	plBra1.addVertex(ptLeftTop1);
	plBra1.addVertex(ptLeftTop1-vecYBra1*U(3));							plBra1.addVertex(ptLeftTop1 - vecXBra1*U(25) - vecYBra1*U(25), U(22),_kCCWise);
	plBra1.addVertex(ptRightBot1 + vecXBra1*U(25) - vecYBra1*U(25));	plBra1.addVertex(ptRightBot1-vecYBra1*U(3), U(22),_kCCWise );
	plBra1.addVertex(ptRightBot1);											plBra1.addVertex(ptRightBot1 + vecYBra1*U(3));
	plBra1.addVertex(ptRightBot1 + vecXBra1*U(25) + vecYBra1*U(25), U(22),_kCCWise);
	plBra1.addVertex(ptLeftTop1 - vecXBra1*U(25) + vecYBra1*U(25));
	plBra1.addVertex(ptLeftTop1+ vecYBra1*U(3), U(22), _kCCWise);
	plBra1.addVertex(ptLeftTop1);
	

	PLine plBra1Back = plBra1;
	plBra1Back.transformBy(-vz*el.dBeamWidth() );
	//plBra1Back.vis();
	
	//Bracing 2
	Point3d ptTopR [] = bdBmRight.extremeVertices(-vy);
	Point3d ptRightTop2 = bmRight.ptCen() + vz*bmRight.dD(vz)*.5 + vy*(abs(vy.dotProduct(bmRight.ptCen()- ptBotR [0]))) - vx*((bmRight.dD(vx)*.5)+U(30)) - vy*bmRight.dD(vx)*.5;

	Point3d ptBotL [] = bdBmLeft.extremeVertices(vy);
	Point3d ptLeftBot2 = bmLeft.ptCen() + vz*bmLeft.dD(vz)*.5 - vy*(abs(vy.dotProduct(bmLeft.ptCen()- ptTopL [0]))) + vx*((bmLeft.dD(vx)*.5)+U(30)) + vy*bmLeft.dD(vx)*.5;

	Vector3d vecXBra2 (ptRightTop2 - ptLeftBot2);
	vecXBra2.normalize();
	
	Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
	vecYBra2.normalize();
	
	ptRightTop2 = ptRightTop2+ vecXBra2*U(15);
	ptLeftBot2 = ptLeftBot2 - vecXBra2*U(15);

	PLine plBra2 (vz);
	plBra2.addVertex(ptRightTop2);	plBra2.addVertex(ptRightTop2 + vecYBra2*U(3));
	plBra2.addVertex(ptRightTop2 - vecXBra2*U(25) + vecYBra2*U(25), 22, _kCWise);	plBra2.addVertex(ptLeftBot2 + vecXBra2*U(25) + vecYBra2*U(25));
	plBra2.addVertex(ptLeftBot2  + vecYBra2*U(3), 22, _kCWise );	plBra2.addVertex(ptLeftBot2  - vecYBra2*U(6));
	plBra2.addVertex(ptLeftBot2  + vecXBra2*U(25) - vecYBra2*U(25), 22, _kCWise);	plBra2.addVertex(ptRightTop2 - vecXBra2*U(25) - vecYBra2*U(25));
	plBra2.addVertex(ptRightTop2 - vecYBra2*U(3), 22, _kCWise);	plBra2.addVertex(ptRightTop2);
	
	PLine plBra2Back = plBra2;
	plBra2Back.transformBy(-vz*el.dBeamWidth() );

	//Create metal parts (Front)
	Body bdBra1 (plBra1, -vz*U(1.6));
	Body bdBra2 (plBra2, -vz*U(1.6));
	
	//Create metal parts (Back)
	Body bdBra1Back (plBra1Back, vz*U(1.6));
	Body bdBra2Back (plBra2Back, vz*U(1.6));


	//Drills
	//Bracing 1
	Drill drTop1 (ptLeftTop1- vecXBra1*U(150)+vz*U(5), ptLeftTop1 - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
	Drill drBot1 (ptRightBot1+ vecXBra1*U(150)+vz*U(5), ptRightBot1 + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

	//Bracing 2
	Drill drTop2 (ptRightTop2 - vecXBra2*U(150)+vz*U(5), ptRightTop2 - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
	Drill drBot2 (ptLeftBot2 + vecXBra2*U(150)+vz*U(5), ptLeftBot2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

	//Bracing 1 Back
	Drill drTop1Back (ptLeftTop1 -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptLeftTop1 -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
	Drill drBot1Back (ptRightBot1-vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptRightBot1 -vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

	//Bracing 2 Back
	Drill drTop2Back (ptRightTop2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptRightTop2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
	Drill drBot2Back (ptLeftBot2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLeftBot2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
	
	//Indents
	
	Point3d ptCenIndent = _Beam[0].ptCen() + vy*_Beam[0].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*_Beam[0].dD(vx)*.5 + vx*U(13) ;
	//ptCenIndent.vis();
	Point3d ptCenIndent2 = _Beam[1].ptCen() + vy*_Beam[0].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*_Beam[0].dD(vx)*.5 - vx*U(13) ;
	double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
	
	PLine plIndentLD (vz);
	plIndentLD.addVertex(ptCenIndent );									plIndentLD.addVertex(ptCenIndent - vx*U(4) );
	plIndentLD.addVertex(ptCenIndent + vx*U(4) );						plIndentLD.addVertex(ptCenIndent );
	plIndentLD.addVertex(ptCenIndent + vy*U(4) );						plIndentLD.addVertex(ptCenIndent - vy*U(4) );
	plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );
	plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
		
	Display disp(9);
	Point3d ptAllIndent [0];
	
	Point3d ptBmTop2 = ptRightTop2 + vecYBra2*U(25) + vecXBra2*U(25);
	Point3d ptBmBot2 = ptLeftBot2 - vecYBra2*U(25) - vecXBra2*U(25);
	LineSeg ln (ptBmTop2 , ptBmBot2 );
		
	if(bSide == 0 || bSide == 2)
	{
		//create beams
		Beam bmBra1,bmBra2;
		bmBra2.dbCreate(bdBra2);
		bmBra2.setColor(6);
		bmBra2.setName("Bracing Strap");
		bmBra2.assignToElementGroup(el, TRUE, 0, 'E');
		mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
		bmBra1.dbCreate(bdBra1);
		bmBra1.setColor(6);
		bmBra1.setName("Bracing Strap");
		bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
		mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
		
		mpView.appendPoint3d("ptView", bmBra1.ptCen());
		mpView.appendVector3d("VecView", bmBra1.vecX());

		bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
		bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
		
		if( bApplyToolingToTrack ){
			disp.draw(plIndentLD);
			plIndentLD.transformBy(vx*dDist );
			disp.draw(plIndentLD);
			plIndentLD.transformBy(-vy*(_Beam[0].solidLength()- U(26)));
			disp.draw(plIndentLD);
			plIndentLD.transformBy(-vx*dDist );
			disp.draw(plIndentLD);
		}
			
		ptAllIndent.append(ptCenIndent );
		ptAllIndent.append(ptCenIndent + vx*dDist  );
		ptAllIndent.append(ptCenIndent + vx*dDist -vy*(_Beam[0].solidLength()- U(26)));
		ptAllIndent.append(ptCenIndent - vy*(_Beam[0].solidLength()- U(26)));

			
	}
	if(bSide == 1 || bSide == 2)
	{
		//create beams
		Beam bmBra1Back,bmBra2Back;
		bmBra2Back.dbCreate(bdBra2Back);
		bmBra2Back.setColor(6);
		bmBra2Back.setName("Bracing Strap");
		bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');
		mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

		bmBra1Back.dbCreate(bdBra1Back);
		bmBra1Back.setColor(6);
		bmBra1Back.setName("Bracing Strap");
		bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');
		mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
		
		mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
		mpView.appendVector3d("VecView", bmBra1Back.vecX());

		bmBra1Back.addTool(drTop1Back);		bmBra1Back.addTool(drBot1Back );
		bmBra2Back.addTool(drTop2Back);		bmBra2Back.addTool(drBot2Back );
	
		if( bApplyToolingToTrack ){
			plIndentLD.transformBy(- vz*el.dBeamWidth() );
			disp.draw(plIndentLD);
			plIndentLD.transformBy(vx*dDist );
			disp.draw(plIndentLD);
			plIndentLD.transformBy(-vy*(_Beam[0].solidLength()- U(26)));
			disp.draw(plIndentLD);
			plIndentLD.transformBy(-vx*dDist );
			disp.draw(plIndentLD);
		}

		ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
		ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
		ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(_Beam[0].solidLength()- U(26)));
		ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(_Beam[0].solidLength()- U(26)));

	}
			
	assignToElementGroup (el,TRUE,0,'E');
	//Bracing Straps DXA file
	dxaout("KingSpan Bracing","KingSpan Bracing");  //Designation
	// Hardware
	//Material
	Hardware hMetal ("Bracing", "KingSpan Bracing","" , 0, 0, 2,"Mild Steel","");
	
	for( int i=0;i<arSFixing.length();i++ )
	{
		String sName = arSFixing[i];
		int nAmount = i;
	
		if( sName == "<none>" )continue;
	
		Map cncMapFixing= Map();
		cncMapFixing.setString("DESCRIPTION", sName);		cncMapFixing.setString("LENGTH", "");
		cncMapFixing.setString("WIDTH", "");					cncMapFixing.setString("THICKNESS","");
		cncMapFixing.setString("DIAMETER","");					cncMapFixing.setString("QUANTITY",nAmount); 
		cncMapFixing.setString("MATERIAL","");
		for(int k =0; k<ptAllIndent.length(); k++)
		{
			cncMapFixing.setPoint3d("Indent "+ k, ptAllIndent[k]);
		}
		CncExport cncFixing(sName,  cncMapFixing);
		//cncMapFixing.setShow(_kNo);
		_Beam[0].addTool(cncFixing);
		_Beam[1].addTool(cncFixing);
			
	}
	
	Point3d ptIndentTop [0], ptIndentBot [0];
	PLine plEl = el.plEnvelope();
	Point3d ptVert [] = plEl.vertexPoints(1);
	Point3d ptElCen;
	ptElCen.setToAverage(ptVert);
			
	for(int k =0; k<ptAllIndent.length(); k++)
	{
		if(vy.dotProduct(ptElCen - ptAllIndent[k] ) < 0)
			ptIndentTop.append(ptAllIndent[k]);
		else
			ptIndentBot.append(ptAllIndent[k]);
	}
	
	String strFace;
	
	//Vectors for steeltool
	Vector3d vBeamBmTop = bmTop.vecX();		
	Vector3d vFlangeBmTop(bmTop.ptCenSolid() - bmTop.realBody().ptCen());
	vFlangeBmTop.normalize();
	Vector3d vFlangeTmp = bmTop.vecD(vFlangeBmTop);
	if( vFlangeBmTop.dotProduct(vFlangeTmp) < 0 ){
		vFlangeBmTop = -vFlangeTmp;
	}
	else{
		vFlangeBmTop = vFlangeTmp;
	}
	Vector3d vWebBmTop = vBeamBmTop.crossProduct(vFlangeBmTop);
	
	if( bApplyToolingToTrack  ){
		for(int k =0; k<ptIndentTop.length(); k++){
			if (vWebBmTop.dotProduct(bmTop.ptCenSolid() - ptIndentTop[k]) < 0)
			{
				strFace = "FT";
			}
			else
			{
				strFace = "FB";
			}
				
			Map mapCncExportHoleInTrackT;
			mapCncExportHoleInTrackT.setString("FACE",strFace);
			mapCncExportHoleInTrackT.setPoint3d("POSITION", ptIndentTop[k]);
			mapCncExportHoleInTrackT.setString("TOOLCODE", sArHoleCode[nHCode1]);
			mapCncExportHoleInTrackT.setVector3d("VEC_BEAM", vBeamBmTop);
			mapCncExportHoleInTrackT.setVector3d("VEC_WEB", vWebBmTop);
			mapCncExportHoleInTrackT.setVector3d("VEC_FLANGE", vFlangeBmTop);
			CncExport cncExportHoleInTrackT("STEELTOOL", mapCncExportHoleInTrackT);
			bmTop.addTool(cncExportHoleInTrackT);
		}
		
		//Vectors for steeltool
		Vector3d vBeamBmBottom = bmBottom.vecX();		
		Vector3d vFlangeBmBottom(bmBottom.ptCenSolid() - bmBottom.realBody().ptCen());
		vFlangeBmBottom.normalize();
		vFlangeTmp = bmBottom.vecD(vFlangeBmBottom);
		if( vFlangeBmBottom.dotProduct(vFlangeTmp) < 0 ){
			vFlangeBmBottom = -vFlangeTmp;
		}
		else{
			vFlangeBmBottom = vFlangeTmp;
		}
		Vector3d vWebBmBottom = vBeamBmBottom.crossProduct(vFlangeBmBottom);
		
		for(int k =0; k<ptIndentBot.length(); k++){
			if (vz.dotProduct(el.ptOrg() - ptIndentBot[k]) < U(5)){
				strFace = "FB";
			}
			else{
				strFace = "FT";
			}
			
			Map mapCncExportHoleInTrackT;
			mapCncExportHoleInTrackT.setString("FACE",strFace);
			mapCncExportHoleInTrackT.setPoint3d("POSITION", ptIndentBot[k]);
			mapCncExportHoleInTrackT.setString("TOOLCODE", sArHoleCode[nHCode1]);
			mapCncExportHoleInTrackT.setVector3d("VEC_BEAM", vBeamBmBottom);
			mapCncExportHoleInTrackT.setVector3d("VEC_WEB", vWebBmBottom);
			mapCncExportHoleInTrackT.setVector3d("VEC_FLANGE", vFlangeBmBottom);
			CncExport cncExportHoleInTrackT("STEELTOOL", mapCncExportHoleInTrackT);
			bmBottom.addTool(cncExportHoleInTrackT);
		}
	}	
}
else{
	if(_Element.length()==0){
		reportMessage("\n"+T("No element valid"));
		eraseInstance(); 
		return;
	}
	
	_Pt0 = _Element[0].ptOrg();
	
	Point3d pt [0];
	for(int e = 0; e<_Element.length(); e++){
		Element el = _Element[e];
		Point3d ptAllIndent [0];

		CoordSys csEl = el.coordSys();
		//Element Vectors
		Vector3d vx = csEl.vecX();
		Vector3d vy = csEl.vecY();
		Vector3d vz = csEl.vecZ();
		
		Beam arBm [] = el.beam();
		Beam arBmVer [] = vx.filterBeamsPerpendicularSort(arBm);
		Beam arBmHor [] = vy.filterBeamsPerpendicularSort(arBm);
		
		if (arBmHor.length()<2 || arBmVer.length()<2)
			continue;
		
		Beam bmTop=arBmHor[arBmHor.length()-1];
		Beam bmBottom=arBmHor[0];
		
		Body bdBot (arBmHor[0].ptCen(), vx, vy, vz, U(15000), arBmHor[0].dD(vy) + U(80), arBmHor[0].dD(vz) + U(50), 0,0,0 );
		
		Body bdTop (arBmHor[arBmHor.length()-1].ptCen(), vx, vy, vz, U(15000), arBmHor[arBmHor.length()-1].dD(vy) + U(80), arBmHor[arBmHor.length()-1].dD(vz) + U(50), 0,0,0 );
		
		Beam bmAll [0];
		
		for(int j = 0; j< arBmVer.length(); j++ )
		{
			Body bdBm = arBmVer[j].envelopeBody();
			if(bdBm.hasIntersection(bdBot) && bdBm.hasIntersection(bdTop) )
				bmAll.append(arBmVer[j]);
						
		}
		
		double dHeight = bmAll[0].solidLength();
		if(dHeight < U(1500))
			continue;

		
		//Cast to control the beams adjacent
//		Beam bmFin[0];
//		for (int m = 0; m < bmAll.length()-1; m++  )
//		{
//			double da = abs(vx.dotProduct(bmAll[m].ptCen() - bmAll[m+1].ptCen())) - bmAll[m].dD(vx)*.5 - bmAll[m+1].dD(vx)*.5;
//
//			if(da >  dFix )
//			{
//				bmFin.append(bmAll[m]);
//				
//				if(m == bmAll.length()-2 )
//					bmFin.append(bmAll[m+1]);
//
//			}
//			else
//				m = m+1;
//		}
//					
//		bmAll.setLength(0);
//		
//		bmAll = bmFin;
		
		for(int j = 0; j< bmAll.length(); j++)
		{
			Point3d ptLowF = bmAll[j].ptCen() + vz*bmAll[j].dD(vz)*.5 - vy*(bmAll[j].solidLength()*.5) +  vx*((bmAll[j].dD(vx)*.5)+U(30)) +  vy*bmAll[j].dD(vx)*.5;
			double dDistX = bmAll[j].solidLength()/ tan (dOptiAngl);
			ptLowF.vis();
			Point3d pt45 = ptLowF + vx*dDistX + vy*bmAll[j].solidLength();
			pt45.vis(1);
			//Control intersection with openings
			int nOpPos=0;
			int nFlag = TRUE;
			Opening op [] = el.opening();
			if(op.length() != 0)
			{
				LineSeg ln (ptLowF, pt45);
				double dDist = abs(vx.dotProduct(ptLowF - pt45));

				Body bdInter (ln.ptMid(), vx, vy, vz, dDist, U(5000), el.dBeamWidth()*2, 0,0,0);
				
				for(int l = 0; l < op.length(); l++)
				{
					PLine plOp = op[l].plShape();
					Body bdOp (plOp, vz*el.dBeamWidth(), 0);
		
					if(bdOp.hasIntersection(bdInter))
					{
						nFlag = FALSE;
						
						nOpPos = l;
												
					}
				}
			}			
			
			if(nFlag == FALSE)
			{
				Body bdAllOp;
				for(int n = 0; n<=nOpPos;n++)
				{
					if(n == nOpPos )
					{
						double dOpW = op[n].width();
						PLine plOp = op[n].plShape();
						Body bdOp (plOp, vz*el.dBeamWidth(), 0);
						Body bdOpFin (bdOp.ptCen(), vx, vy, vz, dOpW, dHeight*1.5, el.dBeamWidth()*2,0,0,0);
						bdAllOp = bdAllOp + bdOpFin;
					}
							
				}
				
				Line lnAngOp (ptLowF, (pt45 - ptLowF));
				Point3d ptInitOp [] = bdAllOp.intersectPoints(lnAngOp);
				
				//Distance max angle
				double dDistMaxAng = dHeight/ tan (dMaxAngl);
				
				Body bdFind (ptInitOp [0], vx,vy,vz, el.dBeamWidth()*2, U(5),U(5), -1,0,0 );
				Beam bmInter [] = bdFind.filterGenBeamsIntersect(bmAll);
				bmInter = (-vx).filterBeamsPerpendicularSort(bmInter);
				
				if(bmInter.length() >0 )
				{	double bmW = bmInter [bmInter.length()-1].dD(vx);
					Beam bmLeft = bmInter [bmInter.length()-1];
					Point3d ptLeft = bmLeft.ptCen() - vx* (bmW*.5+U(30)) +  vy*bmLeft.solidLength() *.5 + vz * bmW - vy*bmLeft.dD(vx)*.5; 
					ptLeft.vis();
					double dDistToOp = abs(vx.dotProduct(ptLowF - ptLeft ));		
					//ptRigth.vis(3);
					Vector3d vecBdX (ptLeft - ptLowF);
					vecBdX.normalize();
					Vector3d vecBdY = vecBdX.crossProduct(vz);
					Body bdIntersect (ptLowF, vecBdX, -vecBdY, vz, abs(vecBdX.dotProduct(ptLeft - ptLowF)), U(5), U(2),1,0,0 );
					Beam bmInter2 [] = bdIntersect.filterGenBeamsIntersect(bmAll);
										
					if(dDistToOp  > dDistMaxAng  )
					{
						
						//Display new Body
						//Bracing 1
						Point3d ptGeneral = ptLeft;
						
						Vector3d vecXBra1 = (ptGeneral - ptLowF);
						vecXBra1.normalize();
						Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
						vecYBra1.normalize();
						
						double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
						if(dBraLength > dMaxLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
							continue;
							//eraseInstance();
							//return;

						}
						else if(dBraLength < dMinLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
							continue;
							//eraseInstance();
							///return;
		
						}
						
						ptGeneral = ptGeneral + vecXBra1 *U(15);
						ptLowF = ptLowF - vecXBra1 *U(15);
		
						PLine plBra2 (vz);
						plBra2.addVertex(ptGeneral  );															plBra2.addVertex(ptGeneral  + vecYBra1 *U(3));
						plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);		plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));
						plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );								plBra2.addVertex(ptLowF- vecYBra1 *U(6));
						plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);			plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));
						plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);							plBra2.addVertex(ptGeneral );
						
						PLine plBra1Back = plBra2;
						plBra1Back.transformBy(-vz*el.dBeamWidth() );
												
						//Bracing 2
						Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						
						Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
						vecXBra2.normalize();
						Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
						vecYBra2.normalize();
						
						PLine plBra1 (vz);
						plBra1.addVertex(ptGeneral2 );															plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));
						plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);	plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));
						plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );							plBra1.addVertex(ptLowF2);
						plBra1.addVertex(ptLowF2+ vecYBra2*U(3));												plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);
						plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));						plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);
						plBra1.addVertex(ptGeneral2 );
																	
						int nAux=0;
						for(int o = 0; o < bmAll.length(); o++)
						{
							if(bmAll[o] ==  bmInter [bmInter.length()-1])
							{
								nAux = o-1;
								
							}
						}
						
						PLine plBra2Back = plBra1;
						plBra2Back.transformBy(-vz*el.dBeamWidth() );

						//Create metal parts (Front)
						Body bdBra1 (plBra1, -vz*U(1.6));
						Body bdBra2 (plBra2, -vz*U(1.6));
	
						//Create metal parts (Back)
						Body bdBra1Back (plBra1Back, vz*U(1.6));
						Body bdBra2Back (plBra2Back, vz*U(1.6));

						//Drills
						//Bracing 1
						Drill drTop1 (ptGeneral2-  vecXBra2*U(150)+vz*U(5), ptGeneral2  -  vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						
						//Bracing 2
						Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 1 Back
						Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2 Back
						Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
						
						Display disp(6);
						
						//Indents
	
						Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
						//ptCenIndent.vis();
						Point3d ptCenIndent2 =bmInter [bmInter.length()-1].ptCen() + vy*bmInter [bmInter.length()-1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmInter [bmInter.length()-1].dD(vx)*.5 - vx*U(13) ;
						double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
	
						PLine plIndentLD (vz);
						plIndentLD.addVertex(ptCenIndent );
						plIndentLD.addVertex(ptCenIndent - vx*U(4) );
						plIndentLD.addVertex(ptCenIndent + vx*U(4) );
						plIndentLD.addVertex(ptCenIndent );
						plIndentLD.addVertex(ptCenIndent + vy*U(4) );
						plIndentLD.addVertex(ptCenIndent - vy*U(4) );
						plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );
						plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
						
						PLine plIndentLDBack;
						plIndentLDBack = plIndentLD;
						plIndentLDBack.transformBy(- vz*el.dBeamWidth() );

						Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35);
						Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + - vecXBra2*U(35);
						LineSeg ln (ptBmTop2 , ptBmBot2 );
		
						if(bSide == 0 || bSide == 2)
						{
							//create beams
							Beam bmBra1,bmBra2;
							bmBra2.dbCreate(bdBra2);
							bmBra2.setColor(6);
							bmBra2.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
							bmBra1.dbCreate(bdBra1);
							bmBra1.setColor(6);
							bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1.ptCen());
							mpView.appendVector3d("VecView", bmBra1.vecX());

							bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
							bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLD);
								plIndentLD.transformBy(vx*dDist );
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vx*dDist );
								disp.draw(plIndentLD);
							}
							
							ptAllIndent.append(ptCenIndent );
							ptAllIndent.append(ptCenIndent + vx*dDist  );
							ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));

						}
						if(bSide == 1 || bSide == 2)
						{
							//create beams
							Beam bmBra1Back,bmBra2Back;
							bmBra2Back.dbCreate(bdBra2Back);
							bmBra2Back.setColor(6);
							bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

							bmBra1Back.dbCreate(bdBra1Back);
							bmBra1Back.setColor(6);
							bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
							mpView.appendVector3d("VecView", bmBra1Back.vecX());

							bmBra1Back.addTool(drTop1Back);		bmBra1Back.addTool(drBot1Back );
							bmBra2Back.addTool(drTop2Back);		bmBra2Back.addTool(drBot2Back );
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(vx*dDist );
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(- vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vx*dDist );
								disp.draw(plIndentLDBack);
							}
							
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

						}
						
						j = nAux;
						continue;
					
					}
					
					else if(dDistToOp  < dDistMaxAng && bErr == 0 && vx.dotProduct(ptLeft - ptLowF) > 0 && bmInter2.length() > 0 )
					{
						
						//Display new stBody
						Point3d ptGeneral = ptLeft;
						ptGeneral.vis(5);
						
						Vector3d vecXBra1 = (ptGeneral - ptLowF);
						vecXBra1.normalize();
						Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
						vecYBra1.normalize();
						
						double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
						if(dBraLength > dMaxLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
							continue;
							//eraseInstance();
							//return;

						}
						else if(dBraLength < dMinLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
							continue;
							//eraseInstance();
							//return;
		
						}

						ptGeneral = ptGeneral + vecXBra1 *U(15);
						ptLowF = ptLowF - vecXBra1 *U(15);
						
						PLine plBra2 (vz);
						plBra2.addVertex(ptGeneral );																plBra2.addVertex(ptGeneral + vecYBra1 *U(3));
						plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);		plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));
						plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );								plBra2.addVertex(ptLowF- vecYBra1 *U(6));						plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);
						plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));						plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);
						plBra2.addVertex(ptGeneral );
						plBra2.vis(3);
						
						PLine plBra1Back = plBra2;
						plBra1Back.transformBy(-vz*el.dBeamWidth() );
					
						//Bracing 2
						Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					
						Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
						vecXBra2.normalize();
						Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
						vecYBra2.normalize();
						
						PLine plBra1 (vz);
						plBra1.addVertex(ptGeneral2 );																plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));
						plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);		plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));
						plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );								plBra1.addVertex(ptLowF2);
						plBra1.addVertex(ptLowF2+ vecYBra2*U(3));													plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);
						plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));							plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);
						plBra1.addVertex(ptGeneral2 );	
						//plBra1.vis(3);
						
						PLine plBra2Back = plBra1;
						plBra2Back.transformBy(-vz*el.dBeamWidth() );

						//Create metal parts (Front)
						Body bdBra1 (plBra1, -vz*U(1.6));
						Body bdBra2 (plBra2, -vz*U(1.6));
	
						//Create metal parts (Back)
						Body bdBra1Back (plBra1Back, vz*U(1.6));
						Body bdBra2Back (plBra2Back, vz*U(1.6));

						//Drills
						//Bracing 1
						Drill drTop1 (ptGeneral2 - vecXBra2*U(150)+vz*U(5), ptGeneral2 - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2
						Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 1 Back
						Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2 Back
						Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
						
						Display disp(3);
						
						//Indents
						Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
						//ptCenIndent.vis();
						Point3d ptCenIndent2 =bmInter [bmInter.length()-1].ptCen() + vy*bmInter [bmInter.length()-1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmInter [bmInter.length()-1].dD(vx)*.5 - vx*U(13) ;
						double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
	
						PLine plIndentLD (vz);
						plIndentLD.addVertex(ptCenIndent );									plIndentLD.addVertex(ptCenIndent - vx*U(4) );
						plIndentLD.addVertex(ptCenIndent + vx*U(4) );						plIndentLD.addVertex(ptCenIndent );
						plIndentLD.addVertex(ptCenIndent + vy*U(4) );						plIndentLD.addVertex(ptCenIndent - vy*U(4) );
						plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );		plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
						
						PLine plIndentLDBack;
						plIndentLDBack = plIndentLD;
						plIndentLDBack.transformBy(- vz*el.dBeamWidth() );
						
						Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35);
						Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + vecXBra2*U(35);
						LineSeg ln (ptBmTop2 , ptBmBot2 );
		
						if(bSide == 0 || bSide == 2)
						{
							//create beams
							Beam bmBra1,bmBra2;
							bmBra2.dbCreate(bdBra2);
							bmBra2.setColor(3);
							bmBra2.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
							bmBra1.dbCreate(bdBra1);
							bmBra1.setColor(3);
							bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1.ptCen());
							mpView.appendVector3d("VecView", bmBra1.vecX());

							bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
							bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLD);
								plIndentLD.transformBy(vx*dDist );
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vx*dDist );
								disp.draw(plIndentLD);
							}
							
							ptAllIndent.append(ptCenIndent );
							ptAllIndent.append(ptCenIndent + vx*dDist  );
							ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));

								
						}
						if(bSide == 1 || bSide == 2)
						{
							//create beams
							Beam bmBra1Back,bmBra2Back;
							bmBra2Back.dbCreate(bdBra2Back);
							bmBra2Back.setColor(32);
							bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

							bmBra1Back.dbCreate(bdBra1Back);
							bmBra1Back.setColor(3);
							bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
							mpView.appendVector3d("VecView", bmBra1Back.vecX());

							bmBra1Back.addTool(drTop1Back);		bmBra1Back.addTool(drBot1Back );
							bmBra2Back.addTool(drTop2Back);		bmBra2Back.addTool(drBot2Back );
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(vx*dDist );
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vx*dDist );
								disp.draw(plIndentLDBack);
							}
							
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

						}
							
						int nAux=0;
						for(int o = 0; o < bmAll.length(); o++)
						{
							if(bmAll[o] ==  bmInter [bmInter.length()-1])
								nAux = o-1;
								
						}
						
						j = nAux;
						continue;
						
					}
													
				}
				else
				{
					Body bdFind (ptInitOp [0], vx,vy,vz, el.dBeamWidth()*10, U(5),U(5), -1,0,0 );
					Beam bmInter [] = bdFind.filterGenBeamsIntersect(bmAll);
					bmInter = (-vx).filterBeamsPerpendicularSort(bmInter);
					//bdFind.vis();
					
					if(bmInter.length() >0 )
					{	
						double bmW = bmInter [bmInter.length()-1].dD(vx);
						Point3d ptRigth = bmInter [bmInter.length()-1].ptCen() - vx* (bmW*.5+U(30)) +  vy*bmInter [bmInter.length()-1].solidLength() *.5 + vz * bmW - vy*bmInter [bmInter.length()-1].dD(vx)*.5; 
						double dDistToOp = abs(vx.dotProduct(ptLowF - ptRigth ));		
						//ptRigth.vis(3);
						Vector3d vecBdX (ptRigth - ptLowF);
						vecBdX.normalize();
						Vector3d vecBdY = vecBdX.crossProduct(vz);
						Body bdIntersect (ptLowF, vecBdX, -vecBdY, vz, abs(vecBdX.dotProduct(ptRigth - ptLowF)), U(5), U(2),1,0,0 );
						Beam bmInter2 [] = bdIntersect.filterGenBeamsIntersect(bmAll);
						//bdIntersect.vis();
									
						if(dDistToOp  > dDistMaxAng  )
						{
						
						//Display new Body
						//Bracing 1
						Point3d ptGeneral = ptRigth;
						
						Vector3d vecXBra1 = (ptGeneral - ptLowF);
						vecXBra1.normalize();
						Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
						vecYBra1.normalize();
						
						double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
						if(dBraLength > dMaxLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
							continue;
							//eraseInstance();
							//return;

						}
						else if(dBraLength < dMinLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
							continue;
							//eraseInstance();
							//return;
		
						}
						
						ptGeneral = ptGeneral + vecXBra1 *U(15);
						ptLowF = ptLowF - vecXBra1 *U(15);
						//ptGeneral.vis();
						PLine plBra2 (vz);
						plBra2.addVertex(ptGeneral  );						
						plBra2.addVertex(ptGeneral  + vecYBra1 *U(3));										plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);						plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));
						plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );							plBra2.addVertex(ptLowF- vecYBra1 *U(6));
						plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);		plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));
						plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);						plBra2.addVertex(ptGeneral );
						
						PLine plBra1Back = plBra2;
						plBra1Back.transformBy(-vz*el.dBeamWidth() );
												
						//Bracing 2
						Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						
						Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
						vecXBra2.normalize();
						Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
						vecYBra2.normalize();
						
						PLine plBra1 (vz);
						plBra1.addVertex(ptGeneral2 );						
						plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));							plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);						plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));
						plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );			plBra1.addVertex(ptLowF2);
						plBra1.addVertex(ptLowF2+ vecYBra2*U(3));								plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);
						plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));		plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);
						plBra1.addVertex(ptGeneral2 );
																	
						int nAux=0;
						for(int o = 0; o < bmAll.length(); o++)
						{
							if(bmAll[o] ==  bmInter [bmInter.length()-1])
							{
								nAux = o-1;
								
							}
						}
						
						PLine plBra2Back = plBra1;
						plBra2Back.transformBy(-vz*el.dBeamWidth() );

						//Create metal parts (Front)
						Body bdBra1 (plBra1, -vz*U(1.6));							Body bdBra2 (plBra2, -vz*U(1.6));
	
						//Create metal parts (Back)
						Body bdBra1Back (plBra1Back, vz*U(1.6));					Body bdBra2Back (plBra2Back, vz*U(1.6));

						//Drills
						//Bracing 1
						Drill drTop1 (ptGeneral2-  vecXBra2*U(150)+vz*U(5), ptGeneral2  -  vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						
						//Bracing 2
						Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 1 Back
						Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2 Back
						Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
						
						Display disp(6);

						//Indents
	
						Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
						//ptCenIndent.vis();
						Point3d ptCenIndent2 =bmInter [bmInter.length()-1].ptCen() + vy*bmInter [bmInter.length()-1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmInter [bmInter.length()-1].dD(vx)*.5 - vx*U(13) ;
						double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
						//ptCenIndent2.vis();
						PLine plIndentLD (vz);
						plIndentLD.addVertex(ptCenIndent );									plIndentLD.addVertex(ptCenIndent - vx*U(4) );
						plIndentLD.addVertex(ptCenIndent + vx*U(4) );						plIndentLD.addVertex(ptCenIndent );
						plIndentLD.addVertex(ptCenIndent + vy*U(4) );						plIndentLD.addVertex(ptCenIndent - vy*U(4) );
						plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );		plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
						//plIndentLD.vis();
						
						PLine plIndentLDBack;
						plIndentLDBack = plIndentLD;
						plIndentLDBack.transformBy(- vz*el.dBeamWidth() );
						
 						Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35) ;
						Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + vecXBra2*U(35);
						LineSeg ln (ptBmTop2 , ptBmBot2 );
						ptBmTop2.vis();
						ptBmBot2.vis();
						
						if(bSide == 0 || bSide == 2)
						{
						//create beams
							Beam bmBra1,bmBra2;
							bmBra2.dbCreate(bdBra2);
							bmBra2.setColor(6);
							bmBra2.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
							bmBra1.dbCreate(bdBra1);
							bmBra1.setColor(6);
							bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1.ptCen());
							mpView.appendVector3d("VecView", bmBra1.vecX());
								
							//drTop2.cuttingBody().vis();
							bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
							bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLD);
								plIndentLD.transformBy(vx*dDist );
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vx*dDist );
								disp.draw(plIndentLD);
							}
							
							ptAllIndent.append(ptCenIndent );
							ptAllIndent.append(ptCenIndent + vx*dDist  );
							ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));
														
						}
						if(bSide == 1 || bSide == 2)
						{
							//create beams
							Beam bmBra1Back,bmBra2Back;
							bmBra2Back.dbCreate(bdBra2Back);
							bmBra2Back.setColor(6);
							bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

							bmBra1Back.dbCreate(bdBra1Back);
							bmBra1Back.setColor(6);
							bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
							mpView.appendVector3d("VecView", bmBra1Back.vecX());

							bmBra2Back.addTool(drTop1Back);		bmBra2Back.addTool(drBot1Back );
							bmBra1Back.addTool(drTop2Back);		bmBra1Back.addTool(drBot2Back );
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(vx*dDist );
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vx*dDist );
								disp.draw(plIndentLDBack);
							}
							
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

						}
						
						j = nAux+1;
						continue;
					
					}
					else if(dDistToOp  < dDistMaxAng && bErr == 0 && vx.dotProduct(ptRigth - ptLowF) > 0 && bmInter2.length() > 0 )
					{
						
						//Display new stBody
						Point3d ptGeneral = ptRigth;
						ptGeneral.vis(5);
						
						Vector3d vecXBra1 = (ptGeneral - ptLowF);
						vecXBra1.normalize();
						Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
						vecYBra1.normalize();
						
						double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
						if(dBraLength > dMaxLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
							//eraseInstance();
							//return;
							continue;

						}
						else if(dBraLength < dMinLen)
						{
							reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
							//eraseInstance();
							//return;
							continue;
		
						}

						ptGeneral = ptGeneral + vecXBra1 *U(15);
						ptLowF = ptLowF - vecXBra1 *U(15);
						
						PLine plBra2 (vz);
						plBra2.addVertex(ptGeneral );						
						plBra2.addVertex(ptGeneral + vecYBra1 *U(3));							plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);
						plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));		plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );
						plBra2.addVertex(ptLowF- vecYBra1 *U(6));								plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);
						plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));		plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);					plBra2.addVertex(ptGeneral );
						plBra2.vis(3);
						
						PLine plBra1Back = plBra2;
						plBra1Back.transformBy(-vz*el.dBeamWidth() );
					
						//Bracing 2
						Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
						Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					
						Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
						vecXBra2.normalize();
						Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
						vecYBra2.normalize();
						
						PLine plBra1 (vz);
						plBra1.addVertex(ptGeneral2 );						
						plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));											plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);
						plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));						plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );
						plBra1.addVertex(ptLowF2);																plBra1.addVertex(ptLowF2+ vecYBra2*U(3));
						plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);		plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));
						plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);						plBra1.addVertex(ptGeneral2 );
	
						plBra1.vis(3);
						
						PLine plBra2Back = plBra1;
						plBra2Back.transformBy(-vz*el.dBeamWidth() );

						//Create metal parts (Front)
						Body bdBra1 (plBra1, -vz*U(1.6));
						Body bdBra2 (plBra2, -vz*U(1.6));
	
						//Create metal parts (Back)
						Body bdBra1Back (plBra1Back, vz*U(1.6));
						Body bdBra2Back (plBra2Back, vz*U(1.6));

						//Drills
						//Bracing 1
						Drill drTop1 (ptGeneral2 - vecXBra2*U(150)+vz*U(5), ptGeneral2 - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2
						Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 1 Back
						Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

						//Bracing 2 Back
						Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
						Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
						
						Display disp(3);
						
						//Indents
	
						Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
						//ptCenIndent.vis();
						Point3d ptCenIndent2 =bmInter [bmInter.length()-1].ptCen() + vy*bmInter [bmInter.length()-1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmInter [bmInter.length()-1].dD(vx)*.5 - vx*U(13) ;
						double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
						//ptCenIndent2.vis();
						PLine plIndentLD (vz);
						plIndentLD.addVertex(ptCenIndent );
						plIndentLD.addVertex(ptCenIndent - vx*U(4) );						plIndentLD.addVertex(ptCenIndent + vx*U(4) );
						plIndentLD.addVertex(ptCenIndent );									plIndentLD.addVertex(ptCenIndent + vy*U(4) );
						plIndentLD.addVertex(ptCenIndent - vy*U(4) );						plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );
						plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
						
						PLine plIndentLDBack;
						plIndentLDBack = plIndentLD;
						plIndentLDBack.transformBy(- vz*el.dBeamWidth() );

						Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35);
						Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + vecXBra2*U(35);
						LineSeg ln (ptBmTop2 , ptBmBot2 );
		
						if(bSide == 0|| bSide == 2)
						{
							//create beams
							Beam bmBra1,bmBra2;
							bmBra2.dbCreate(bdBra2);
							bmBra2.setColor(3);
							bmBra2.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
							bmBra1.dbCreate(bdBra1);
							bmBra1.setColor(3);
							bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1.ptCen());
							mpView.appendVector3d("VecView", bmBra1.vecX());

							bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
							bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLD);
								plIndentLD.transformBy(vx*dDist );
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLD);
								plIndentLD.transformBy(-vx*dDist );
								disp.draw(plIndentLD);
							}
							
							ptAllIndent.append(ptCenIndent );
							ptAllIndent.append(ptCenIndent + vx*dDist  );
							ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));

						}
						if(bSide == 1 || bSide == 2)
						{
							//create beams
							Beam bmBra1Back,bmBra2Back;
							bmBra2Back.dbCreate(bdBra2Back);
							bmBra2Back.setColor(3);
							bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

							bmBra1Back.dbCreate(bdBra1Back);
							bmBra1Back.setColor(3);
							bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');
							mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
							
							mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
							mpView.appendVector3d("VecView", bmBra1Back.vecX());

							bmBra2Back.addTool(drTop1Back);		bmBra2Back.addTool(drBot1Back );
							bmBra1Back.addTool(drTop2Back);		bmBra1Back.addTool(drBot2Back );
							
							if( bApplyToolingToTrack ){
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(vx*dDist );
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
								disp.draw(plIndentLDBack);
								plIndentLDBack.transformBy(-vx*dDist );
								disp.draw(plIndentLDBack);
							}

							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
							ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

						}
							
						int nAux=0;
						for(int o = 0; o < bmAll.length(); o++)
						{
							if(bmAll[o] ==  bmInter [bmInter.length()-1])
								nAux = o-1;
								
						}
						
						j = nAux;
						continue;
						
					}

					}
									
				}
				
				continue;
			}
										
			Point3d ptGeneral;
			int naux;
			Point3d ptLast;
			for(int k=j; k<bmAll.length();k++)
			{
				Point3d ptRight = bmAll[k].ptCen() + vz*bmAll[k].dD(vz)*.5 + vy*(bmAll[k].solidLength()*.5) - vx*((bmAll[k].dD(vx)*.5)+U(30)) - vy*bmAll[k].dD(vx)*.5; 
				//ptRight.vis(); 
				if(abs(vx.dotProduct(ptLowF - ptRight )) > dDistX)
				{
					
					ptLast= bmAll[k-1].ptCen() + vz*bmAll[k-1].dD(vz)*.5 + vy*(bmAll[k-1].solidLength()*.5) - vx*((bmAll[k-1].dD(vx)*.5)+U(30)) - vy*bmAll[k-1].dD(vx)*.5; 
									
					double da = abs(vx.dotProduct(ptLast - pt45));
					double db = abs(vx.dotProduct(ptRight - pt45));
					
					if(da > db) //take the current beam's point
					{
						 ptGeneral = ptRight;
						ptGeneral.vis(2);
						j = k-1;
						
					}
					else
					{
						ptGeneral = ptLast;
						//ptGeneral.vis(2);
						j = k-2;
					}
															
					//Display Strap
					Vector3d vecXBra1 = (ptGeneral - ptLowF);
					vecXBra1.normalize();
					Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
					vecYBra1.normalize();
					
					double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
					if(dBraLength > dMaxLen)
					{
						reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
						//eraseInstance();
						//return;
						continue;
					}
					else if(dBraLength < dMinLen)
					{
						reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
						//eraseInstance();
						//return;
						continue;
					}

					ptGeneral = ptGeneral + vecXBra1 *U(15);
					ptLowF = ptLowF - vecXBra1 *U(15);
					
					PLine plBra2 (vz);
					plBra2.addVertex(ptGeneral );	
					plBra2.addVertex(ptGeneral + vecYBra1 *U(3));							plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);
					plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));		plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );
					plBra2.addVertex(ptLowF- vecYBra1 *U(6));  								plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);
					plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));				plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);
					plBra2.addVertex(ptGeneral );
					
					PLine plBra1Back = plBra2;
					plBra1Back.transformBy(-vz*el.dBeamWidth() );
					
					//Bracing 2
					Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					
					Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
					vecXBra2.normalize();
					Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
					vecYBra2.normalize();
					
					PLine plBra1 (vz);
					plBra1.addVertex(ptGeneral2 );									
					plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));												plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);
					plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));							plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );
					plBra1.addVertex(ptLowF2);																	plBra1.addVertex(ptLowF2+ vecYBra2*U(3));
					plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);			plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));
					plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);							plBra1.addVertex(ptGeneral2 );
	
					PLine plBra2Back = plBra1;
					plBra2Back.transformBy(-vz*el.dBeamWidth() );

					//Create metal parts (Front)
					Body bdBra1 (plBra1, -vz*U(1.6));							Body bdBra2 (plBra2, -vz*U(1.6));
	
					//Create metal parts (Back)
					Body bdBra1Back (plBra1Back, vz*U(1.6));					Body bdBra2Back (plBra2Back, vz*U(1.6));

					//Drills
					//Bracing 1
					Drill drTop1 (ptGeneral2 - vecXBra2*U(150)+vz*U(5), ptGeneral2 - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
					//drTop1.cuttingBody().vis();
					//drBot1.cuttingBody().vis();
					//Bracing 2
					Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 

					//Bracing 1 Back
					Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

					//Bracing 2 Back
					Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
						
					Display disp(6);
					
					//Indents
					//Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
					Point3d ptCenIndent = bmAll[k - naux -1].ptCen() + vy*bmAll[k - naux -1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[k - naux -1].dD(vx)*.5 + vx*U(13) ;
					//ptCenIndent.vis();
					//Point3d ptCenIndent2 =bmAll[k-1].ptCen() + vy*bmAll[k-1].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmAll[k-1].dD(vx)*.5 - vx*U(13) ;
					Point3d ptCenIndent2 =bmAll[k].ptCen() + vy*bmAll[k].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmAll[k].dD(vx)*.5 - vx*U(13) ;
					double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
					//ptCenIndent2.vis();
					PLine plIndentLD (vz);
					plIndentLD.addVertex(ptCenIndent );											plIndentLD.addVertex(ptCenIndent - vx*U(4) );
					plIndentLD.addVertex(ptCenIndent + vx*U(4) );								plIndentLD.addVertex(ptCenIndent );
					plIndentLD.addVertex(ptCenIndent + vy*U(4) );								plIndentLD.addVertex(ptCenIndent - vy*U(4) );
					plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );				plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );
					
					PLine plIndentLDBack;
					plIndentLDBack = plIndentLD;
					plIndentLDBack.transformBy(- vz*el.dBeamWidth() );
					
					Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35);
					Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + vecXBra2*U(35);
					LineSeg ln (ptBmTop2 , ptBmBot2 );
		
					if(bSide == 0 || bSide == 2)
					{
						//create beams
						Beam bmBra1,bmBra2;
						
						bmBra2.dbCreate(bdBra2);							bmBra2.setColor(6);
						bmBra2.assignToElementGroup(el, TRUE, 0, 'E');	mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
						bmBra1.dbCreate(bdBra1);
						bmBra1.setColor(6);
						bmBra1.assignToElementGroup(el, TRUE, 0, 'E');
						mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
						
						mpView.appendPoint3d("ptView", bmBra1.ptCen());
						mpView.appendVector3d("VecView", bmBra1.vecX());

						bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
						bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
						
						if( bApplyToolingToTrack ){
							disp.draw(plIndentLD);
							plIndentLD.transformBy(vx*dDist );
							disp.draw(plIndentLD);
							plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
							disp.draw(plIndentLD);
							plIndentLD.transformBy(-vx*dDist );
							disp.draw(plIndentLD);
						}
						
						ptAllIndent.append(ptCenIndent );
						ptAllIndent.append(ptCenIndent + vx*dDist  );
						ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
						ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));
						
					}
					if(bSide == 1|| bSide == 2)
					{
						//create beams
						Beam bmBra1Back,bmBra2Back;
						
						bmBra2Back.dbCreate(bdBra2Back);							bmBra2Back.setColor(6);
						bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');		mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

						bmBra1Back.dbCreate(bdBra1Back);							bmBra1Back.setColor(6);
						bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');		mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
						
						mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
						mpView.appendVector3d("VecView", bmBra1Back.vecX());

						bmBra2Back.addTool(drTop1Back);		bmBra2Back.addTool(drBot1Back );
						bmBra1Back.addTool(drTop2Back);		bmBra1Back.addTool(drBot2Back );
						
						if( bApplyToolingToTrack ){
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(vx*dDist );
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(-vx*dDist );
							disp.draw(plIndentLDBack);
						}
						
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

					}
					
				break;
							
				}
				
				naux = k;
			}
			
			if(naux  == bmAll.length()-1 )
			{
				ptGeneral = bmAll[naux].ptCen() + vz*bmAll[naux].dD(vz)*.5 + vy*(bmAll[naux].solidLength()*.5) - vx*((bmAll[naux].dD(vx)*.5)+U(30)) - vy*bmAll[naux].dD(vx)*.5; 
				ptGeneral.vis(1);
				
				//Control the angle
				//Distance max angle
				double dDistMaxAng = dHeight/ tan (dMaxAngl);
				
				double bmW = bmAll[naux].dD(vx);
				Point3d ptRigth = bmAll[naux].ptCen() - vx* (bmW*.5+U(30)) +  vy*bmAll[naux].solidLength() *.5 + vz * bmW - vy*bmAll[naux].dD(vx)*.5; 
				double dDistToOp = abs(vx.dotProduct(ptLowF - ptGeneral));		
				
				Vector3d vecBdX (ptGeneral - ptLowF);
				vecBdX.normalize();
				Vector3d vecBdY = vecBdX.crossProduct(vz);
				Body bdIntersect (ptLowF, vecBdX, -vecBdY, vz, abs(vecBdX.dotProduct(ptGeneral - ptLowF)), U(5), U(2),1,0,0 );
				Beam bmInter2 [] = bdIntersect.filterGenBeamsIntersect(bmAll);
				Display disp(6);
				int Color = 6;
				if(dDistToOp < dDistMaxAng )
				{
					disp.color(3);
					Color = 3;
					
				}
									
				if(dDistToOp  > 0 && bErr == 0 && vx.dotProduct(ptRigth - ptLowF) > 0 && bmInter2.length() >0)
				{
					//Display Strap
					Vector3d vecXBra1 = (ptGeneral - ptLowF);
					vecXBra1.normalize();
					Vector3d vecYBra1 = vecXBra1.crossProduct(vz);
					vecYBra1.normalize();
					
					double dBraLength = abs(vecXBra1.dotProduct(ptGeneral - ptLowF));
	
					if(dBraLength > dMaxLen)
					{
						reportMessage("\n"+T("Please select another stud the bracing length is over ")+ dMaxLen + "mm");
						//eraseInstance();
						//return;
						continue;

					}
					else if(dBraLength < dMinLen)
					{
						reportMessage("\n"+T("Please select another stud the bracing length is under ")+dMinLen + "mm");
						//eraseInstance();
						//return;
						continue;
		
					}
					
					ptGeneral = ptGeneral + vecXBra1 *U(15);
					ptLowF = ptLowF - vecXBra1 *U(15);

					PLine plBra2 (vz);
					plBra2.addVertex(ptGeneral );
					plBra2.addVertex(ptGeneral + vecYBra1 *U(3));							plBra2.addVertex(ptGeneral - vecXBra1 *U(25) + vecYBra1 *U(25), 22, _kCWise);
					plBra2.addVertex(ptLowF+ vecXBra1 *U(25) + vecYBra1 *U(25));		plBra2.addVertex(ptLowF+ vecYBra1 *U(3), 22, _kCWise );
					plBra2.addVertex(ptLowF- vecYBra1 *U(6));								plBra2.addVertex(ptLowF+ vecXBra1 *U(25) - vecYBra1 *U(25), 22, _kCWise);
					plBra2.addVertex(ptGeneral - vecXBra1 *U(25) - vecYBra1 *U(25));		plBra2.addVertex(ptGeneral - vecYBra1 *U(3), 22, _kCWise);
					plBra2.addVertex(ptGeneral );
					//plBra2.vis(3);
					
					PLine plBra1Back = plBra2;
					plBra1Back.transformBy(-vz*el.dBeamWidth() );
					
					//Bracing 2
					Point3d ptGeneral2 = ptGeneral - vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					//ptGeneral2.vis();
					Point3d ptLowF2 = ptLowF + vx*abs(vx.dotProduct(ptGeneral - ptLowF)  );
					ptLowF2.vis();
					
					Vector3d vecXBra2 = (ptGeneral2 - ptLowF2);
					vecXBra2.normalize();
					Vector3d vecYBra2 = vecXBra2.crossProduct(vz);
					vecYBra2.normalize();
									
					PLine plBra1 (vz);
					plBra1.addVertex(ptGeneral2 );					
					plBra1.addVertex(ptGeneral2 -vecYBra2*U(3));											plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) - vecYBra2*U(25), U(22),_kCCWise);
					plBra1.addVertex(ptLowF2+ vecXBra2*U(25) - vecYBra2*U(25));						plBra1.addVertex(ptLowF2-vecYBra2*U(3), U(22),_kCCWise );
					plBra1.addVertex(ptLowF2);																plBra1.addVertex(ptLowF2+ vecYBra2*U(3));
					plBra1.addVertex(ptLowF2+ vecXBra2*U(25) + vecYBra2*U(25), U(22),_kCCWise);		plBra1.addVertex(ptGeneral2 - vecXBra2*U(25) + vecYBra2*U(25));
					plBra1.addVertex(ptGeneral2 + vecYBra2*U(3), U(22), _kCCWise);						plBra1.addVertex(ptGeneral2 );
	
					
					PLine plBra2Back = plBra1;
					plBra2Back.transformBy(-vz*el.dBeamWidth() );

					//Create metal parts (Front)
					Body bdBra1 (plBra1, -vz*U(1.6));					Body bdBra2 (plBra2, -vz*U(1.6));
	
					//Create metal parts (Back)
					Body bdBra1Back (plBra1Back, vz*U(1.6));			Body bdBra2Back (plBra2Back, vz*U(1.6));

					//Drills
					//Bracing 1
					Drill drTop1 (ptGeneral2 - vecXBra2*U(150)+vz*U(5), ptGeneral2 - vecXBra2*U(150) - vz*U(5), U(7)); 
					Drill drBot1 (ptLowF2  + vecXBra2*U(150)+vz*U(5), ptLowF2 + vecXBra2*U(150) - vz*U(5), U(7)); 

					//Bracing 2
					Drill drTop2 (ptGeneral  - vecXBra1*U(150)+vz*U(5), ptGeneral  - vecXBra1*U(150) - vz*U(5), U(7)); 
					Drill drBot2 (ptLowF + vecXBra1*U(150)+vz*U(5), ptLowF + vecXBra1*U(150) - vz*U(5), U(7)); 

					//Bracing 1 Back
					Drill drTop1Back (ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150)+vz*U(5), ptGeneral2 -vz*el.dBeamWidth() - vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot1Back (ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150)+vz*U(5), ptLowF2 -vz*el.dBeamWidth() + vecXBra2*U(150) - vz*U(5), dRad[nHCode1]); 

					//Bracing 2 Back
					Drill drTop2Back (ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150)+vz*U(5), ptGeneral  -vz*el.dBeamWidth() - vecXBra1*U(150) - vz*U(5), dRad[nHCode1]); 
					Drill drBot2Back (ptLowF -vz*el.dBeamWidth() + vecXBra1*U(150)+vz*U(5), ptLowF - vz*el.dBeamWidth() + vecXBra1*U(150) - vz*U(5), dRad[nHCode1]);
					
					//Indents
	
					Point3d ptCenIndent = bmAll[j].ptCen() + vy*bmAll[j].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) + vx*bmAll[j].dD(vx)*.5 + vx*U(13) ;
					//ptCenIndent.vis();
					Point3d ptCenIndent2 =bmAll[naux ].ptCen() + vy*bmAll[naux ].solidLength()*.5 + vz* el.dBeamWidth()*.5  - vy*U(13) - vx*bmAll[naux  ].dD(vx)*.5 - vx*U(13) ;
					double dDist = abs(vx.dotProduct(ptCenIndent - ptCenIndent2));
					//ptCenIndent2.vis();
					PLine plIndentLD (vz);
					plIndentLD.addVertex(ptCenIndent );										plIndentLD.addVertex(ptCenIndent - vx*U(4) );
					plIndentLD.addVertex(ptCenIndent + vx*U(4) );							plIndentLD.addVertex(ptCenIndent );
					plIndentLD.addVertex(ptCenIndent + vy*U(4) );							plIndentLD.addVertex(ptCenIndent - vy*U(4) );
					plIndentLD.addVertex(ptCenIndent  + vy*U(4) , U(4), _kCWise );			plIndentLD.addVertex(ptCenIndent  - vy*U(4) , U(4), _kCWise );

					PLine plIndentLDBack;
					plIndentLDBack = plIndentLD;
					plIndentLDBack.transformBy(- vz*el.dBeamWidth() );
										
					Point3d ptBmTop2 = ptGeneral + vecYBra2*U(25) - vecXBra2*U(35);
					Point3d ptBmBot2 = ptLowF - vecYBra2*U(25) + vecXBra2*U(35);
					LineSeg ln (ptBmTop2 , ptBmBot2 );
		
					if(bSide == 0 || bSide == 2 )
					{
						//create beams
						Beam bmBra1,bmBra2;
						
						bmBra2.dbCreate(bdBra2);								bmBra2.setColor(Color );
						bmBra2.assignToElementGroup(el, TRUE, 0, 'E');		mpBeam.appendEntity("bmStrap", bmBra2);// bmCount++;
			
						bmBra1.dbCreate(bdBra1);								bmBra1.setColor(Color );
						bmBra1.assignToElementGroup(el, TRUE, 0, 'E');		mpBeam.appendEntity("bmStrap", bmBra1);// bmCount++;
						
						mpView.appendPoint3d("ptView", bmBra1.ptCen());
						mpView.appendVector3d("VecView", bmBra1.vecX());

						bmBra1.addTool(drTop1);		bmBra1.addTool(drBot1);
						bmBra2.addTool(drTop2);		bmBra2.addTool(drBot2);
						
						if( bApplyToolingToTrack ){
							disp.draw(plIndentLD);
							plIndentLD.transformBy(vx*dDist );
							disp.draw(plIndentLD);
							plIndentLD.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
							disp.draw(plIndentLD);
							plIndentLD.transformBy(-vx*dDist );
							disp.draw(plIndentLD);
						}
						
						ptAllIndent.append(ptCenIndent );
						ptAllIndent.append(ptCenIndent + vx*dDist  );
						ptAllIndent.append(ptCenIndent + vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
						ptAllIndent.append(ptCenIndent - vy*(bmAll[j].solidLength()- U(26)));


					}
					if(bSide == 1 || bSide == 2)
					{
						//create beams
						Beam bmBra1Back,bmBra2Back;
						
						bmBra2Back.dbCreate(bdBra2Back);								bmBra2Back.setColor(Color );
						bmBra2Back.assignToElementGroup(el, TRUE, 0, 'E');			mpBeam.appendEntity("bmStrap", bmBra2Back);// bmCount++;

						bmBra1Back.dbCreate(bdBra1Back);								bmBra1Back.setColor(Color );
						bmBra1Back.assignToElementGroup(el, TRUE, 0, 'E');			mpBeam.appendEntity("bmStrap", bmBra1Back);// bmCount++;
						
						mpView.appendPoint3d("ptView", bmBra1Back.ptCen());
						mpView.appendVector3d("VecView", bmBra1Back.vecX());

						bmBra2Back.addTool(drTop1Back);		bmBra2Back.addTool(drBot1Back );
						bmBra1Back.addTool(drTop2Back);		bmBra1Back.addTool(drBot2Back );
						
						if( bApplyToolingToTrack ){
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(vx*dDist );
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(-vy*(bmAll[j].solidLength()- U(26)));
							disp.draw(plIndentLDBack);
							plIndentLDBack.transformBy(-vx*dDist );
							disp.draw(plIndentLDBack);
						}
						
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth());
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist  );
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth()+ vx*dDist -vy*(bmAll[j].solidLength()- U(26)));
						ptAllIndent.append(ptCenIndent - vz*el.dBeamWidth() - vy*(bmAll[j].solidLength()- U(26)));

					}
							
				}
						
				j = bmAll.length()-1;
			}
			
					
		}//next j
				
		assignToElementGroup (el,TRUE,0,'E');
		//Bracing Straps DXA file
		dxaout("KingSpan Bracing","KingSpan Bracing");  //Designation
		// Hardware
		//Material
		Hardware hMetal ("Bracing", "KingSpan Bracing","" , 0, 0, 2,"Mild Steel","");
		
		for( int i=0;i<arSFixing.length();i++ )
		{
			String sName = arSFixing[i];
			int nAmount = i;
	
			if( sName == "<none>" )continue;
	
			Map cncMapFixing= Map();
			cncMapFixing.setString("DESCRIPTION", sName);		cncMapFixing.setString("LENGTH", "");
			cncMapFixing.setString("WIDTH", "");					cncMapFixing.setString("THICKNESS","");
			cncMapFixing.setString("DIAMETER","");					cncMapFixing.setString("QUANTITY",nAmount); 
			cncMapFixing.setString("MATERIAL","");
			
			CncExport cncFixing(sName,  cncMapFixing);
			_Element[e].addTool(cncFixing);
		}
		
		Point3d ptIndentTop [0], ptIndentBot [0];
		PLine plEl = el.plEnvelope();
		Point3d ptVert [] = plEl.vertexPoints(1);
		Point3d ptElCen;
		ptElCen.setToAverage(ptVert);
		//ptElCen.vis();
		
		for(int k =0; k<ptAllIndent.length(); k++)
		{
			//ptAllIndent[k].vis(3);
			if(vy.dotProduct(ptElCen - ptAllIndent[k] ) < 0)
				ptIndentTop.append(ptAllIndent[k]);
			else
				ptIndentBot.append(ptAllIndent[k]);
		
		}
		
		String strFace;
		//Vectors for steeltool
		Vector3d vBeamBmTop = bmTop.vecX();		
		Vector3d vFlangeBmTop(bmTop.ptCenSolid() - bmTop.realBody().ptCen());
		vFlangeBmTop.normalize();
		Vector3d vFlangeTmp = bmTop.vecD(vFlangeBmTop);
		if( vFlangeBmTop.dotProduct(vFlangeTmp) < 0 ){
			vFlangeBmTop = -vFlangeTmp;
		}
		else{
			vFlangeBmTop = vFlangeTmp;
		}
		Vector3d vWebBmTop = vBeamBmTop.crossProduct(vFlangeBmTop);

		if( bApplyToolingToTrack ){
			for(int k =0; k<ptIndentTop.length(); k++)
			{
				if (vWebBmTop.dotProduct(bmTop.ptCenSolid() - ptIndentTop[k]) < 0)
				{
					strFace = "FT";
				}
				else
				{
					strFace = "FB";
				}
					
				Map mapCncExportHoleInTrackT;
				mapCncExportHoleInTrackT.setString("FACE",strFace);
				mapCncExportHoleInTrackT.setPoint3d("POSITION", ptIndentTop[k]);
				mapCncExportHoleInTrackT.setString("TOOLCODE", sArHoleCode[nHCode1]);
				mapCncExportHoleInTrackT.setVector3d("VEC_BEAM", vBeamBmTop);
				mapCncExportHoleInTrackT.setVector3d("VEC_WEB", vWebBmTop);
				mapCncExportHoleInTrackT.setVector3d("VEC_FLANGE", vFlangeBmTop);
				CncExport cncExportHoleInTrackT("STEELTOOL", mapCncExportHoleInTrackT);
				bmTop.addTool(cncExportHoleInTrackT);
				
				
			}
			
			//Vectors for steeltool
			Vector3d vBeamBmBottom = bmBottom.vecX();		
			Vector3d vFlangeBmBottom(bmBottom.ptCenSolid() - bmBottom.realBody().ptCen());
			vFlangeBmBottom.normalize();
			vFlangeTmp = bmBottom.vecD(vFlangeBmBottom);
			if( vFlangeBmBottom.dotProduct(vFlangeTmp) < 0 ){
				vFlangeBmBottom = -vFlangeTmp;
			}
			else{
				vFlangeBmBottom = vFlangeTmp;
			}
			Vector3d vWebBmBottom = vBeamBmBottom.crossProduct(vFlangeBmBottom);
			
			for(int k =0; k<ptIndentBot.length(); k++)
				{
				if (vWebBmBottom.dotProduct(bmBottom.ptCenSolid() - ptIndentBot[k]) < 0)
				{
					strFace = "FT";
				}
				else
				{
					strFace = "FB";
				}
				
				Map mapCncExportHoleInTrackT;
				mapCncExportHoleInTrackT.setString("FACE",strFace);
				mapCncExportHoleInTrackT.setPoint3d("POSITION", ptIndentBot[k]);
				mapCncExportHoleInTrackT.setString("TOOLCODE", sArHoleCode[nHCode1]);
				mapCncExportHoleInTrackT.setVector3d("VEC_BEAM", vBeamBmBottom);
				mapCncExportHoleInTrackT.setVector3d("VEC_WEB", vWebBmBottom);
				mapCncExportHoleInTrackT.setVector3d("VEC_FLANGE", vFlangeBmBottom);
				CncExport cncExportHoleInTrackT("STEELTOOL", mapCncExportHoleInTrackT);
				bmBottom.addTool(cncExportHoleInTrackT);
				
			}
		}
	}//next i (elements)
	
}

for (int m=0; m<mpView.length()-1; m+=2)
{
	Point3d ptView = mpView.getPoint3d(m);
	LineSeg ls (ptView-_XW*U(30), ptView+_XW*U(30));
	LineSeg ls2 (ptView-_ZW*U(30), ptView+_ZW*U(30));

	dp.draw(ls);
	dp.draw(ls2);
}


_Map.setMap("mpBeam",mpBeam);
_Map.setMap("mpView",mpView);




#End
#BeginThumbnail







#End
