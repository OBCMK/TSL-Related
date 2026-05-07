#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.11.2007  -  version 2.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 0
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
* date: 16.07.2007
* version 1.0: Initial version
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 16.07.2007
* version 1.1: added the else for "if( nHCode[i] != (sArHoleCode.length() - 1){"
* version 1.2: mapCncExportHoleInTrack.setString("TOOLCODE", sArHoleCode[nHCode[i]]);
* date: 20.07.2007
* version 1.3: Filter StickFrame walls based on the wall type/code
* date: 23.07.2007
* version 1.4: Add face code when applied to both flanges
* Modified by: Brian Hasset (bhassett@century.ie)
* date: 30.10.2007
* version 1.5: Added Y3 and Z6 slots
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 16.11.2007
* version 1.6: Line up service holes
* date: 23.11.2007
* version 1.7: Use baseheight as height of wall
* date: 28.11.2007
* version 2.0: Add vectors to steeltool
*
*/

Unit (1, "mm");

String arSSFCodes[] = {"A","B","C","D","E","H","I","J","K","L","M","N","O","P","Q","R","S"};

String arHsbId[] = {"12","53334"};

String sArBeamSelection[] = {T("|Automatic|"), T("|Manual|")};
PropString sBeamSelection (0, sArBeamSelection, T("|Beam Selection|"), 0);

String sArNoYes[] = {T("|No|"), T("|Yes|")};
PropString sStuds (1, sArNoYes, T("|Studs|"), 1);
int nStuds = sArNoYes.find(sStuds, 0);

PropString sJambStuds (2, sArNoYes, T("|Jamb Studs|"), 1);
int nJambStuds = sArNoYes.find(sJambStuds, 0);

PropString sEndStuds (3, sArNoYes, T("|End Studs|"), 1);
int nEndStuds = sArNoYes.find(sEndStuds, 0);

PropString sKingframe (4, sArNoYes, T("|Kingframe|"), 0);
int nKingframe = sArNoYes.find(sKingframe, 0);

String sArHoleCode[] = {T("30"), T("09"), T("10"), T("12"), T("14"), T("S2"), T("S3"), T("Y1"), T("Y3"), T("Z6"), T("None")};
String sArFrom[] = {T("Top of Wall"), T("Center of Wall"), T("Bottom of Wall")};
String sArLocation[] = {T("Web"), T("Flange Arrow Side"), T("Flange Opposite Side"), T("Flange Both")};

int nHCode[0];
double dDist[0];
int nFrom[0];
int nLocation[0];
double dRad[] = {30, 9, 10, 12, 14 };

PropString sHoleCode1 (5, sArHoleCode, T("|Hole Code 1|"), 10);
int nHCode1 = sArHoleCode.find(sHoleCode1, -1); nHCode.append(nHCode1);
PropDouble dDist1 (0, 300, T("|Dist 1|")); dDist.append(dDist1);
PropString sFrom1 (6, sArFrom, T("|From1|"), 0);
int nFrom1 = sArFrom.find(sFrom1, -1); nFrom.append(nFrom1);
PropString sLocation1 (17, sArLocation, T("|Location1|"), 0);
int nLocation1 = sArLocation.find(sLocation1, -1); nLocation.append(nLocation1);

PropString sHoleCode2 (7, sArHoleCode, T("|Hole Code 2|"), 10);
int nHCode2 = sArHoleCode.find(sHoleCode2, -1); nHCode.append(nHCode2);
PropDouble dDist2 (1, 0, T("|Dist 2|")); dDist.append(dDist2);
PropString sFrom2 (8, sArFrom, T("|From2|"), 0);
int nFrom2 = sArFrom.find(sFrom2, -1); nFrom.append(nFrom2);
PropString sLocation2 (18, sArLocation, T("|Location2|"), 0);
int nLocation2 = sArLocation.find(sLocation2, -1); nLocation.append(nLocation2);

PropString sHoleCode3 (9, sArHoleCode, T("|Hole Code 3|"), 10);
int nHCode3 = sArHoleCode.find(sHoleCode3, 0); nHCode.append(nHCode3);
PropDouble dDist3 (2, 0, T("|Dist 3|")); dDist.append(dDist3);
PropString sFrom3 (10, sArFrom, T("|From3|"), 0);
int nFrom3 = sArFrom.find(sFrom3, 0); nFrom.append(nFrom3);
PropString sLocation3 (19, sArLocation, T("|Location3|"), 0);
int nLocation3 = sArLocation.find(sLocation3, 0); nLocation.append(nLocation3);

PropString sHoleCode4 (11, sArHoleCode, T("|Hole Code 4|"), 10);
int nHCode4 = sArHoleCode.find(sHoleCode4, 0); nHCode.append(nHCode4);
PropDouble dDist4 (3, 0, T("|Dist 4|")); dDist.append(dDist4);
PropString sFrom4 (12, sArFrom, T("|From4|"), 0);
int nFrom4 = sArFrom.find(sFrom4, 0); nFrom.append(nFrom4);
PropString sLocation4 (20, sArLocation, T("|Location4|"), 0);
int nLocation4 = sArLocation.find(sLocation4, 0); nLocation.append(nLocation4);

PropString sHoleCode5 (13, sArHoleCode, T("|Hole Code 5|"), 10);
int nHCode5 = sArHoleCode.find(sHoleCode5, 0); nHCode.append(nHCode5);
PropDouble dDist5 (4, 0, T("|Dist 5|")); dDist.append(dDist5);
PropString sFrom5 (14, sArFrom, T("|From5|"), 0);
int nFrom5 = sArFrom.find(sFrom5, 0); nFrom.append(nFrom5);
PropString sLocation5 (21, sArLocation, T("|Location5|"), 0);
int nLocation5 = sArLocation.find(sLocation5, 0); nLocation.append(nLocation5);

PropString sHoleCode6 (15, sArHoleCode, T("|Hole Code 6|"), 10);
int nHCode6 = sArHoleCode.find(sHoleCode6, 0); nHCode.append(nHCode6);
PropDouble dDist6 (5, 0, T("|Dist 6|")); dDist.append(dDist6);
PropString sFrom6 (16, sArFrom, T("|From6|"), 0);
int nFrom6 = sArFrom.find(sFrom6, 0); nFrom.append(nFrom6);
PropString sLocation6 (22, sArLocation, T("|Location6|"), 0);
int nLocation6 = sArLocation.find(sLocation6, 0); nLocation.append(nLocation6);

String arSFixingObject[] = {
	"M8x40 Boltt",					//00
	"M8 Flat Washer",				//01
	"M8 Nut",						//02
	"M10x40 Bolt",				//03
	"M10 Flat Washer",			//04
	"M10 Nut",						//05
	"M12 Threaded Bar",			//06
	"M12 Nut",						//07
	"M12 Washer",				//08
	"<none>"
};

String arSArtNr[] = {
	"000000",						//00
	"111111",						//01
	"222222",						//02
	"333333",						//03
	"444444",						//04
	"555555",						//05
	"666666",						//06
	"777777",						//07
	"888888",						//08
	"<none>"
};

String arSFixing[0];
PropString sFixing01(23, arSFixingObject, T("Part 1 - Fixings"),9);arSFixing.append(sFixing01);
PropString sFixing02(24, arSFixingObject, T("Part 2 - Fixings"),9);arSFixing.append(sFixing02);
PropString sFixing03(25, arSFixingObject, T("Part 3 - Fixings"),9);arSFixing.append(sFixing03);
PropString sFixing04(26, arSFixingObject, T("Part 4 - Fixings"),9);arSFixing.append(sFixing04);
PropString sFixing05(27, arSFixingObject, T("Part 5 - Fixings"),9);arSFixing.append(sFixing05);
PropString sFixing06(28, arSFixingObject, T("Part 6 - Fixings"),9);arSFixing.append(sFixing06);

if(_bOnInsert)
{
	showDialogOnce();
	sBeamSelection.setReadOnly(TRUE);
}

int nBeamSelection = sArBeamSelection.find(sBeamSelection, -1);

if(_bOnInsert)
{
	if (nBeamSelection==0)
	{
		//if (insertCycleCount()>1) { eraseInstance(); return; }
		PrEntity ssE(T("Please select Elements"),Element());
 		if (ssE.go())
		{
 			Entity ents[0];
 			ents = ssE.set();
 			for (int i = 0; i < ents.length(); i++ )
			 {
 				Element el = (Element) ents[i];
				if( arSSFCodes.find(el.code()) != -1 )continue;
 				_Element.append(el);
 			 }
 		}
		if (_Element.length()!= 0)
		{
			for (int i=0; i<_Element.length(); i++)
			{
				Beam bm[] = _Element[i].beam();
				for (int i=0; i< bm.length(); i++)

				{
					if (abs(bm[i].vecX().dotProduct(_ZW))>0.999 )
					{
						_Beam.append(bm[i]);
					}
				}
			}
		}
		else
		{
			eraseInstance();
			return;
		}
	}
	else
	{
		Beam ArBm[0];
		PrEntity ssE(T("Select a set of beams"), Beam());
		if( ssE.go() )
		{
			ArBm = ssE.beamSet();
		}
		if (ArBm.length()== 0)
		{
			eraseInstance();
			return;
		}
		for (int i=0; i< ArBm.length(); i++)
		{
			if (abs(ArBm[i].vecX().dotProduct(_ZW))>0.999 ) 
			{
				_Beam.append(ArBm[i]);
			}
		}
	}
	return;
}

Display dp(1);

Element arEl[0];
String strElName[0];
int nQty[0];
for (int k=0; k<_Beam.length(); k++)
{
	Beam bm= _Beam[k];

	Element el = bm.element();
	if (!el.bIsValid()) continue;
	
	//Vectors for steeltool
	Vector3d vBeamBm = bm.vecX();		
	Vector3d vFlangeBm(bm.ptCenSolid() - bm.realBody().ptCen());
	vFlangeBm.normalize();
	Vector3d vFlangeTmp = bm.vecD(vFlangeBm);
	if( vFlangeBm.dotProduct(vFlangeTmp) < 0 ){
		vFlangeBm = -vFlangeTmp;
	}
	else{
		vFlangeBm = vFlangeTmp;
	}
	Vector3d vWebBm = vBeamBm.crossProduct(vFlangeBm);
		
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrg=cs.ptOrg();
	_Pt0=ptOrg;
	String strName=el.code()+el.number();
	int aux=strElName.find(strName, -1);
	if (aux==-1)
	{
		strElName.append(strName);
		arEl.append(el);
		nQty.append(1);
	}
	else
		nQty[aux]++;
	
	LineSeg lnSegEl = el.segmentMinMax();
	Line lnY (bm.ptCen(), vy);
	Body bdBm=bm.envelopeBody(TRUE, TRUE);
	PLine plEnv = el.plEnvelope();
	Point3d ptUp = lnSegEl.ptEnd();
	ptUp = plEnv.closestPointTo(ptUp);
	ptUp = lnY.closestPointTo(ptUp);
	Point3d ptDown = lnSegEl.ptStart();
	ptDown=lnY.closestPointTo(ptDown);
	double dHeight=abs(vy.dotProduct(ptUp-ptDown));

	Line lnX (bm.ptCen(), vx);
	//Line lnX (bm.ptCen()-vy*dHeight*0.47, vx);
	Point3d ptSideBm[]=bdBm.intersectPoints(lnX);
	
	if (ptSideBm.length() ==0)continue;

	Plane plFront (ptOrg, vz);
	Plane plBack (ptOrg-vz*bm.dD(vz), vz);	
	Plane plWebSide(bm.ptCen()-vFlangeBm*(bm.dD(vFlangeBm)*0.5), vFlangeBm);

	for (int i=0; i< nHCode.length(); i++)
	{
		int nFlag=FALSE;
		String strFace;
		String strFace2;
		Vector3d vDrillDir;
		Vector3d vDrillDir2;
		Point3d ptDrill;
		Point3d ptDrill2;
		double dDepth=U(25);
		if (dDist[i]>dHeight)
			continue;
		
		if (nHCode[i]!=(sArHoleCode.length() - 1))
		{
			if(nFrom[i]==0) // Top of Wall
			{
				ptDrill=ptUp-vy*dDist[i];
			}
			else if(nFrom[i]==1) // Center of Wall
			{
				ptDrill=ptUp-vy*(dHeight*0.5);
			}
			else if(nFrom[i]==2) // Bottom of Wall
			{
				ptDrill=ptDown+vy*dDist[i];
			}
			if (nLocation[i]==0) // Web
			{
				ptDrill=ptDrill.projectPoint(plWebSide, 0);
				vDrillDir=vFlangeBm;
				strFace="WE";
			}
			else if (nLocation[i]==1) // Flange Arrow Side
			{
				ptDrill=ptDrill.projectPoint(plFront, 0);
				vDrillDir=-vz;
				strFace = "FB";
				if( vz.dotProduct(vWebBm) < 0 ){
					strFace="FT";
				}
			}
			else if (nLocation[i]==2) // Flange Oposite Side
			{
				ptDrill=ptDrill.projectPoint(plBack, 0);
				vDrillDir=vz;
				strFace = "FT";
				if( vz.dotProduct(vWebBm) < 0 ){
					strFace="FB";
				}
			}
			else if (nLocation[i]==3) //Flange Both
			{
				nFlag=TRUE;
				ptDrill=ptDrill.projectPoint(plFront, 0);
				vDrillDir=-vz;
				ptDrill2=ptDrill;
				strFace = "FB";
				if( vz.dotProduct(vWebBm) < 0 ){
					strFace="FT";
				}

				ptDrill2=ptDrill2.projectPoint(plBack, 0);
				vDrillDir2=vz;
				strFace2 = "FT";
				if( vz.dotProduct(vWebBm) < 0 ){
					strFace2="FB";
				}
			}
		}
		else{
			continue;
		}
		if (nHCode[i]<=4) // drill
		{
			Drill drl (ptDrill-vDrillDir*U(5), vDrillDir, dDepth, dRad[nHCode[i]]*0.5);
			drl.excludeMachineForCNC(_kAnyMachine);
			_Beam[k].addTool(drl);
			
			if (nFlag)
			{
				Drill drl1 (ptDrill2-vDrillDir2*U(5), vDrillDir2, dDepth, dRad[nHCode[i]]*0.5);
				drl1.excludeMachineForCNC(_kAnyMachine);
				_Beam[k].addTool(drl1);
			}
		}
		else // Slot
		{
			Vector3d vecZCut=vDrillDir.crossProduct(vy);
			Vector3d vecZCut2=vDrillDir2.crossProduct(vy);
			BeamCut bc;
			BeamCut bc2;
			if (nHCode[i]==5) //S2
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, vy, vecZCut, U(20), U(28), U(14), 0, 0, 0);
				if (nFlag)
					bc2 = BeamCut (ptDrill2+vDrillDir2*U(5), vDrillDir2, vy, vecZCut2, U(20), U(28), U(14), 0, 0, 0);
			}
			if (nHCode[i]==6) //S3
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, vy, vecZCut, U(20), U(54), U(14), 0, 0, 0);
				if (nFlag)
					bc2 = BeamCut (ptDrill2+vDrillDir2*U(5), vDrillDir2, vy, vecZCut2, U(20), U(54), U(14), 0, 0, 0);
			}
			if (nHCode[i]==7) //Y1
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, vy, vecZCut, U(20), U(30), U(30), 0, 0, 0);
				if (nFlag)
					bc2 = BeamCut (ptDrill2+vDrillDir2*U(5), vDrillDir2, vy, vecZCut2, U(20), U(30), U(30), 0, 0, 0);
			}
			if (nHCode[i]==8) //Y3
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, vy, vecZCut, U(20), U(66), U(30), 0, 0, 0);
				if (nFlag)
					bc2 = BeamCut (ptDrill2+vDrillDir2*U(5), vDrillDir2, vy, vecZCut2, U(20), U(66), U(30), 0, 0, 0);
			}
			if (nHCode[i]==9) //Z6
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, vy, vecZCut, U(20), U(100), U(38), 0, 0, 0);
				if (nFlag)
					bc2 = BeamCut (ptDrill2+vDrillDir2*U(5), vDrillDir2, vy, vecZCut2, U(20), U(100), U(38), 0, 0, 0);
			}

			bc.excludeMachineForCNC(_kAnyMachine);
			_Beam[k].addTool(bc);
			//bc.cuttingBody().vis();
			if (nFlag)
			{
				bc2.excludeMachineForCNC(_kAnyMachine);
				_Beam[k].addTool(bc2);

			}
		}

		Vector3d vDraw =vDrillDir.crossProduct(vy);
		LineSeg ln1 (ptDrill+vDrillDir*U(10), ptDrill-vDrillDir*U(10));
		LineSeg ln2 (ptDrill+vDrillDir*U(10)+vDraw*U(2), ptDrill+vDrillDir*U(10)-vDraw*U(2));
		LineSeg ln3 (ptDrill-vDrillDir*U(10)+vDraw*U(2), ptDrill-vDrillDir*U(10)-vDraw*U(2));
		dp.draw(ln1);
		dp.draw(ln2);
		dp.draw(ln3);
		
		Map mapCncExportHoleInTrack;
		mapCncExportHoleInTrack.setString("FACE",strFace);
		mapCncExportHoleInTrack.setPoint3d("POSITION",ptDrill);
		mapCncExportHoleInTrack.setString("TOOLCODE", sArHoleCode[nHCode[i]]);
		mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
		mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
		mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
		CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
		_Beam[k].addTool(cncExportHoleInTrack);
		
		if (nFlag)
		{
			Vector3d vDraw =vDrillDir2.crossProduct(vy);
			LineSeg ln1 (ptDrill2+vDrillDir2*U(10), ptDrill2-vDrillDir2*U(10));
			LineSeg ln2 (ptDrill2+vDrillDir2*U(10)+vDraw*U(2), ptDrill2+vDrillDir2*U(10)-vDraw*U(2));
			LineSeg ln3 (ptDrill2-vDrillDir2*U(10)+vDraw*U(2), ptDrill2-vDrillDir2*U(10)-vDraw*U(2));
			dp.draw(ln1);
			dp.draw(ln2);
			dp.draw(ln3);

			
			Map mapCncExportHoleInTrack;
			mapCncExportHoleInTrack.setString("FACE",strFace2);
			mapCncExportHoleInTrack.setPoint3d("POSITION",ptDrill2);
			mapCncExportHoleInTrack.setString("TOOLCODE", sArHoleCode[nHCode[i]]);
			mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
			mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
			mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
			CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
			_Beam[k].addTool(cncExportHoleInTrack);
		}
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
		itemMapFixing.setString("ARTICLENUMBER",arSArtNr[arSFixingObject.find(sName,(arSFixingObject.length() - 1))]);
		ElemItem itemFixing(1, sName, _Pt0, _ZW, itemMapFixing);
		itemFixing.setShow(_kNo);
		arEl[e].addTool(itemFixing);
	}
	_ThisInst.assignToElementGroup(arEl[e], FALSE, 0, 'T');
}










#End
#BeginThumbnail










#End
