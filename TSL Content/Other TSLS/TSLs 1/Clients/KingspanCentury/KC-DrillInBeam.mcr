#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
19.12.2007  -  version 2.2






#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 2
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
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 12.09.2007
* version 1.0: Initial release
* date: 28.09.2007
* version 1.1: Add lateral offset
* date: 27.11.2007
* version 2.0: Add vectors to steelTool
* date: 19.12.2007
* version 2.1: Remove some old code
* date: 19.12.2007                                                                                  |      --
* version 2.2: Vectors of channel are fixed ones.                   vWeb   v     |__       --> vFlange
*
*/
Unit (1, "mm");

String arSChannelBmCodes[] = {
	"H",
	"replace this text with a beamcode if you want to extent this list"
};

String sArLocation[] = {T("Web"), T("Flange Arrow Side"), T("Flange Opposite Side"), T("Flange Both")};

int nHCode[0];
int nLocation[0];

String arSHoleCode[]={
	"08",						//00
	"09",						//01
	"10",						//02
	"12",						//03
	"14",						//04
	"16",						//05
	"18",						//06
	"(OA) 14 x 18 Obround",	//07
	"(S2) 20 x 14 Slot",		//08
	"(S4) 28 x 14 Slot",		//09
	"(S3) 54 x 14 Slot"			//10
};
String arSToolCode[] = {
	"08",						//00
	"09",						//01
	"10",						//02
	"12",						//03
	"14",						//04
	"16",						//05
	"18",						//06
	"OA",						//07
	"S2",						//08
	"S4",						//09
	"S3"						//10
};
String arSDVisualisation[] = {
	"8",    						//00
	"9",    						//01
	"10",  						//02
	"12",   						//03
	"14",   						//04
	"16",  						//05
	"18",   						//06
	"18.014",					//07
	"20.14",					//08
	"28.14",   					//09
	"54.14" 	   				//10
};	
PropString sHoleCode(0,arSHoleCode,T("Hole Code"));
String sToolCode = arSToolCode[arSHoleCode.find(sHoleCode,0)];
String sDVis = arSDVisualisation[arSHoleCode.find(sHoleCode,0)];
String sDVisX = sDVis.token(0,".");
String sDVisY = sDVis.token(1,".");

//PropString sHoleCode1 (5, sArHoleCode, T("|Hole Code 1|"), 5);
int nHCode1 = arSHoleCode.find(sHoleCode, 0); nHCode.append(nHCode1);

PropString sLocation1 (1, sArLocation, T("|Location|"), 0);
int nLocation1 = sArLocation.find(sLocation1, -1); nLocation.append(nLocation1);


String arSFixingObject[] = {
	"<none>",
	"M8x40 Boltt",				//00
	"M8 Flat Washer",			//01
	"M8 Nut",					//02
	"M10x40 Bolt",			//03
	"M10 Flat Washer",		//04
	"M10 Nut",				//05
	"M12 Threaded Bar",		//06
	"M12 Nut",				//07
	"M12 Washer"				//08
};

String arSFixing[0];
PropString sFixing01(2, arSFixingObject, T("Part 1 - Fixings"),0);arSFixing.append(sFixing01);
PropString sFixing02(3, arSFixingObject, T("Part 2 - Fixings"),0);arSFixing.append(sFixing02);
PropString sFixing03(4, arSFixingObject, T("Part 3 - Fixings"),0);arSFixing.append(sFixing03);
PropString sFixing04(5, arSFixingObject, T("Part 4 - Fixings"),0);arSFixing.append(sFixing04);
PropString sFixing05(6, arSFixingObject, T("Part 5 - Fixings"),0);arSFixing.append(sFixing05);
PropString sFixing06(7, arSFixingObject, T("Part 6 - Fixings"),0);arSFixing.append(sFixing06);
PropString sFixing07(8, arSFixingObject, T("Part 7 - Fixings"),0);arSFixing.append(sFixing07);
PropString sFixing08(9, arSFixingObject, T("Part 8 - Fixings"),0);arSFixing.append(sFixing08);
PropString sFixing09(10, arSFixingObject, T("Part 9 - Fixings"),0);arSFixing.append(sFixing09);
PropString sFixing10(11, arSFixingObject, T("Part 10 - Fixings"),0);arSFixing.append(sFixing10);


//Insert
if( _bOnInsert ){
	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	_Beam.append(getBeam(T("Select a beam")));

	_Pt0 = getPoint(T("Select a point"));
	
	_Map.setInt("nflag", TRUE);
	//Line lnBeam (_Beam0.ptCen(), _Beam0.vecX());
	//_Pt0 = lnBeam.closestPointTo(_Pt0);

	showDialogOnce();
	return;
}

Display dp(1);

if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

Element arEl[0];
String strElName[0];
int nQty[0];

if (_Map.hasInt("nFlag"))
{
	Line lnBeam (_Beam0.ptCen(), _Beam0.vecX());
	_Pt0 = lnBeam.closestPointTo(_Pt0);
	_Map=Map();
}

//String strSide="";
Beam bmToDrill= _Beam[0];

Element el = bmToDrill.element();
if (!el.bIsValid()) return;

//Vectors for steeltool
Vector3d vBeamBm = bmToDrill.vecX();	
Vector3d vFlangeBm(bmToDrill.ptCenSolid() - bmToDrill.realBody().ptCen());
vFlangeBm.normalize();
Vector3d vFlangeTmp = bmToDrill.vecD(vFlangeBm);
if( vFlangeBm.dotProduct(vFlangeTmp) < 0 ){
	vFlangeBm = -vFlangeTmp;
}
else{
	vFlangeBm = vFlangeTmp;
}
Vector3d vWebBm = vBeamBm.crossProduct(vFlangeBm);

if( arSChannelBmCodes.find(bmToDrill.name("beamCode").token(0)) != -1 ){
	vWebBm = -_ZW;
	vBeamBm = vFlangeBm.crossProduct(vWebBm);
}

vBeamBm.vis(bmToDrill.ptCen(), 1);
vFlangeBm.vis(bmToDrill.ptCen(), 3);
vWebBm.vis(bmToDrill.ptCen(), 150);

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
Point3d ptOrg=cs.ptOrg();

//Line lnY (bmToDrill.ptCen(), vy);
//Body bdBm=bmToDrill.envelopeBody(TRUE, TRUE);

//Line lnX (bmToDrill.ptCen(), vBeamBm);
//Point3d ptSideBm[]=bdBm.intersectPoints(lnX);
//if (ptSideBm.length() ==0)return;
	
Plane plFront (ptOrg, vz);
Plane plBack (ptOrg-vz*bmToDrill.dD(vz), vz);
Plane plWebSide (bmToDrill.ptCen() - vFlangeBm * (bmToDrill.dD(vFlangeBm)*0.5), vFlangeBm);

for (int i=0; i< nHCode.length(); i++)
{
	int nFlag=FALSE;
	String strFace;
	String strFace2;
	Vector3d vDrillDir;
	Vector3d vDrillDir2;
	Point3d ptTool;
	Point3d ptTool2;
	double dDepth=U(25);
	//if (dDist[i]>dHeight)
	//	continue;
	
	ptTool=_Pt0;
		
	if (nLocation[i]==0) // Web
	{
		ptTool=ptTool.projectPoint(plWebSide, 0);
		vDrillDir=-vFlangeBm;
		strFace="WE";
	}
	else if (nLocation[i]==1) // Flange Arrow Side
	{
		ptTool=ptTool.projectPoint(plFront, 0);
		vDrillDir=-vz;
		strFace = "FB";
		if( vz.dotProduct(vWebBm) < 0 ){
			strFace="FT";
		}
	}
	else if (nLocation[i]==2) // Flange Oposite Side
	{
		ptTool=ptTool.projectPoint(plBack, 0);
		vDrillDir=vz;
		strFace = "FT";
		if( vz.dotProduct(vWebBm) < 0 ){
			strFace="FB";
		}
	}
	else if (nLocation[i]==3) //Flange Both
	{
		nFlag=TRUE;
		ptTool=ptTool.projectPoint(plFront, 0);
		vDrillDir=-vz;
		ptTool2=ptTool;
		strFace="FB";
		if( vz.dotProduct(vWebBm) < 0 ){
			strFace="FT";
		}
			
		ptTool2=ptTool2.projectPoint(plBack, 0);
		vDrillDir2=vz;
		strFace2="FT";
		if( vz.dotProduct(vWebBm) < 0 ){
			strFace2="FB";
		}
	}
	
	_Pt0=ptTool;
	//ptTool.vis();
	vDrillDir.vis(ptTool, 2);
		
	Vector3d vecZCut=vDrillDir.crossProduct(bmToDrill.vecX());
	Vector3d vecZCut2=vDrillDir2.crossProduct(bmToDrill.vecX());
	
	///////NEW
	//Visualize tool
	if( sDVisY == "" ){//Drill with radius: sDVisX.atof()
		Drill drillHole(ptTool-vDrillDir*U(5), vDrillDir, bmToDrill.dD(vDrillDir)*0.5, .5 * sDVisX.atof());
		drillHole.excludeMachineForCNC(_kAnyMachine);
		bmToDrill.addTool(drillHole);
		if (nFlag)
		{
			Drill drillHole(ptTool2-vDrillDir2*U(5), vDrillDir2, bmToDrill.dD(vDrillDir2)*0.5, .5 * sDVisX.atof());
			drillHole.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(drillHole);
		}
	}
	else{
		double dDVisX = sDVisX.atof();
		double dDVisY = sDVisY.atof();
		if( sDVisX.left(1) == "0" ){//Vertical slot
			//Center of slot
			BeamCut bmCut(ptTool, vDrillDir, bmToDrill.vecX(), vecZCut, bmToDrill.dD(vDrillDir)*0.5,dDVisY , dDVisX - dDVisY);
			bmCut.excludeMachineForCNC(_kAnyMachine);
							bmCut.cuttingBody().vis();
			bmToDrill.addTool(bmCut);
			//Drill 1
			Drill drillHole1(ptTool + vecZCut * .5 * (dDVisX - dDVisY) - vDrillDir*bmToDrill.dD(vDrillDir)*0.5, vDrillDir, bmToDrill.dD(vDrillDir), .5 * dDVisX);
			drillHole1.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(drillHole1);
			//Drill 2
			Drill drillHole2(ptTool - vecZCut * .5 * (dDVisX - dDVisY) - vDrillDir*bmToDrill.dD(vDrillDir)*0.5, vDrillDir, bmToDrill.dD(vDrillDir), .5 * dDVisX);
			drillHole2.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(drillHole2);
			if (nFlag)
			{
				//Center of slot
				BeamCut bmCut(ptTool2, vDrillDir2, bmToDrill.vecX(), vecZCut2, bmToDrill.dD(vDrillDir2)*0.5, dDVisY, dDVisX - dDVisY);
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(bmCut);
				//Drill 1
				Drill drillHole1(ptTool2 + vecZCut2 * .5 * (dDVisX - dDVisY) - vDrillDir2*bmToDrill.dD(vDrillDir2)*0.5, vDrillDir2, bmToDrill.dD(vDrillDir2), .5 * dDVisX);
				drillHole1.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(drillHole1);
				//Drill 2
				Drill drillHole2(ptTool2 - vecZCut2 * .5 * (dDVisX - dDVisY) - vDrillDir2*bmToDrill.dD(vDrillDir2)*0.5, vDrillDir2, bmToDrill.dD(vDrillDir2), .5 * dDVisX);
				drillHole2.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(drillHole2);
			}
		}
		else if( sDVisY.left(1) == "0"){//Horizontal slot
			//Center of slot
			BeamCut bmCut(ptTool, vDrillDir, bmToDrill.vecX(), vecZCut, bmToDrill.dD(vDrillDir)*0.5, dDVisX - dDVisY, dDVisY);
			bmCut.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(bmCut);
			//Drill 1
			Drill drillHole1(ptTool + bmToDrill.vecX()* .5 * (dDVisX - dDVisY) - vDrillDir*bmToDrill.dD(vDrillDir)*0.5, vDrillDir, bmToDrill.dD(vDrillDir), .5 * dDVisY);
			drillHole1.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(drillHole1);
			//Drill 2
			Drill drillHole2(ptTool - bmToDrill.vecX()* .5 * (dDVisX - dDVisY) - vDrillDir*bmToDrill.dD(vDrillDir)*0.5, vDrillDir, bmToDrill.dD(vDrillDir), .5 * dDVisY);
			drillHole2.cuttingBody().vis();
			drillHole2.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(drillHole2);
			if (nFlag)
			{
				//Center of slot
				BeamCut bmCut(ptTool2, vDrillDir2, bmToDrill.vecX(), vecZCut2, bmToDrill.dD(vDrillDir2)*0.5, dDVisX - dDVisY, dDVisY);
				bmCut.cuttingBody().vis();
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(bmCut);
				//Drill 1
				Drill drillHole1(ptTool2 + bmToDrill.vecX()* .5 * (dDVisX - dDVisY) - vDrillDir2*bmToDrill.dD(vDrillDir2)*0.5, vDrillDir2, bmToDrill.dD(vDrillDir2), .5 * dDVisY);
				drillHole1.cuttingBody().vis();
				drillHole1.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(drillHole1);
				//Drill 2
				Drill drillHole2(ptTool2 - bmToDrill.vecX()* .5 * (dDVisX - dDVisY) - vDrillDir2*bmToDrill.dD(vDrillDir2)*0.5, vDrillDir2, bmToDrill.dD(vDrillDir2), .5 * dDVisY);
				drillHole2.cuttingBody().vis();
				drillHole2.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(drillHole2);
			}
		}
		else{ //Square
			BeamCut bmCut(ptTool, vDrillDir, bmToDrill.vecX(), vecZCut, bmToDrill.dD(vDrillDir)*0.5, dDVisX, dDVisY);
			bmCut.excludeMachineForCNC(_kAnyMachine);
			bmToDrill.addTool(bmCut);
			if (nFlag)
			{
				BeamCut bmCut(ptTool2, vDrillDir2, bmToDrill.vecX(), vecZCut2, bmToDrill.dD(vDrillDir2)*0.5, dDVisX, dDVisY);
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmToDrill.addTool(bmCut);
			}
		}
	}
	Vector3d vDraw =vDrillDir.crossProduct(vz);
	LineSeg ln1 (ptTool+vDrillDir*U(10), ptTool-vDrillDir*U(10));
	LineSeg ln2 (ptTool+vDrillDir*U(10)+vDraw*U(2), ptTool+vDrillDir*U(10)-vDraw*U(2));
	LineSeg ln3 (ptTool-vDrillDir*U(10)+vDraw*U(2), ptTool-vDrillDir*U(10)-vDraw*U(2));
	dp.draw(ln1);
	dp.draw(ln2);
	dp.draw(ln3);
	
	Map mapCncExportHoleInTrack;
	mapCncExportHoleInTrack.setString("FACE",strFace);
	mapCncExportHoleInTrack.setPoint3d("POSITION",ptTool);
	mapCncExportHoleInTrack.setString("TOOLCODE", arSToolCode[nHCode[i]]);
	mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
	mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
	mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
	CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
	bmToDrill.addTool(cncExportHoleInTrack);
	
	if (nFlag)
	{
		Vector3d vDraw =vDrillDir2.crossProduct(vy);
		LineSeg ln1 (ptTool2+vDrillDir2*U(10), ptTool2-vDrillDir2*U(10));
		LineSeg ln2 (ptTool2+vDrillDir2*U(10)+vDraw*U(2), ptTool2+vDrillDir2*U(10)-vDraw*U(2));
		LineSeg ln3 (ptTool2-vDrillDir2*U(10)+vDraw*U(2), ptTool2-vDrillDir2*U(10)-vDraw*U(2));
		dp.draw(ln1);
		dp.draw(ln2);
		dp.draw(ln3);
			
		Map mapCncExportHoleInTrack;
		mapCncExportHoleInTrack.setString("FACE",strFace2);
		mapCncExportHoleInTrack.setPoint3d("POSITION",ptTool2);
		mapCncExportHoleInTrack.setString("TOOLCODE", arSToolCode[nHCode[i]]);
		mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
		mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
		mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
		CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
		bmToDrill.addTool(cncExportHoleInTrack);
	}
}

//---------------------------------------------------------
//                    Export data to dxa
//---------------------------------------------------------

for (int e=0; e<arEl.length(); e++)
{
	for( int i=0;i<arSFixing.length();i++ ){
		String sName = arSFixing[i];
		int nAmount = nQty[e];
	
		if( sName == "<none>" )continue;
	
		Map itemMapFixing= Map();
		itemMapFixing.setString("DESCRIPTION", sName);
		itemMapFixing.setString("LENGTH", "");
		itemMapFixing.setString("WIDTH", "");
		itemMapFixing.setString("THICKNESS","");
		itemMapFixing.setString("DIAMETER","");
		itemMapFixing.setString("QUANTITY",nAmount); 
		itemMapFixing.setString("MATERIAL","");
		itemMapFixing.setString("ARTICLENUMBER","");
		ElemItem itemFixing(1, sName, _Pt0, _ZW, itemMapFixing);
		itemFixing.setShow(_kNo);
		arEl[e].addTool(itemFixing);
	}
	_ThisInst.assignToElementGroup(arEl[e], FALSE, 0, 'T');
}






#End
#BeginThumbnail






#End
