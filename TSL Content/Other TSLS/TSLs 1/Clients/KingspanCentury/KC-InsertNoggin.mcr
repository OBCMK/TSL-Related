#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.02.2008  -  version 2.3

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 3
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
* v:1.0: initial version (05.09.2007) 
* Author: Alberto Jena (aj@hsb-cad.com)
*
* Modified by: Brian Hassett (bhassett@century.ie)
* date 11.09.2007
* version 1.4: changed colour of noggin and added the name property
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date 12.09.2007
* version 1.5:
* Modified by: Anno Sportel (as@hsb-cad.com) 
* date: 13.09.2007
* version 1.6: Correct origin point of K9 tools
* date: 27.09.2007
* version 1.7: Add option to add single noggin (property)
* version 1.8: Order beams for single noggin in vx direction
* date: 12.11.2007
* version 2.0: Add vectors to steeltool
* date: 29.11.2007
* version 2.1: Also exclude Notch and K9 tool if noggin tooling is disabled
* date: 21.01.2008
* version 2.2: Undo change of version 2.1
* date: 01.02.2008
* version 2.3: Correct location of K9 tool
*
*/


// basics and props
U(1,"mm");

String strLocation[] = {T("1/4"), T("Center"), T("3/4"), T("none")}; 

String strYesNo[] = {T( "No"), T("Yes")};
String strToolCode[] = {"08", "09", "10"};
int nDia[]={8, 9, 10};

String strToolCodeNogging[] = {"DM"};

PropString strHeight1 (0, "-----", T("Height 1"));
strHeight1.setReadOnly(TRUE);
PropDouble dHeight1 (0, U(0), "Height1 (Manual)");
PropString sHeight1 (1,strLocation,T("Height1 (Auto)"), 1);
int nHeight1 = strLocation.find(sHeight1, 1);

PropString strHeight2 (2, "-----", T("Height 2"));
strHeight2.setReadOnly(TRUE);
PropDouble dHeight2 (1, U(0), "Height2 (Manual)");
PropString sHeight2 (3,strLocation,T("Height2 (Auto)"), 3);
int nHeight2 = strLocation.find(sHeight2, 3);

PropString strValue (4, "-----", T("Min Value For Std Nogging"));
strValue.setReadOnly(TRUE);
PropDouble dMinStdNog (2, U(250), "Value");

PropString strNotching (5, "-----", T("Notching"));
strNotching.setReadOnly(TRUE);
PropDouble dNotchDepth2 (3, U(26), T("Notch Depth")); dNotchDepth2.setReadOnly(TRUE);
PropDouble dNotchLength (4, U(47), T("Notch Length")); dNotchLength.setReadOnly(TRUE);
PropDouble dNotchDepth (5, U(5), T("Notch Depth 2")); dNotchDepth.setReadOnly(TRUE);
PropDouble dNotchGap (6, U(2), T("Gap")); dNotchGap.setReadOnly(TRUE);

//PropString strOverall (6, "-----", T("Overall Noggin Length"));
//strOverall.setReadOnly(TRUE);
//PropDouble dOverallLength (8, U(40), T("Stud Centres +"));

PropString strTools (6, "-----", T("Locating Tools"));
strTools.setReadOnly(TRUE);
PropString sNoggingTool (7, strYesNo, "Nogging Tooling", 1);
int bNoggingTool = strYesNo.find(sNoggingTool, 1);

PropString sNoggingCode (8, strToolCodeNogging, "Tool Code Noggin",0);
int nNoggingCode = strToolCodeNogging.find(sNoggingCode, 0);

PropDouble dNogLocation (7, U(20), "Dist from End Of Nogging");

PropString sStudTool (9, strYesNo, "Stud Tooling", 1);
int bStudTool = strYesNo.find(sStudTool, 1);

PropString sStudCode (10, strToolCode, "Tool Code", 0);
int nStudCode = strToolCode.find(sStudCode, 0);

int arNTrueFalse[] = {TRUE, FALSE};
String arSInsertMode[] = {T("Single Noggin"), T("Multiple Noggins")};
PropString sInsertMode(11, arSInsertMode, T("Insert Mode"),1);

//strToolCodeNogging[nNoggingCode];

//_bOnInsert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance();return;}

	showDialogOnce("|_Default|");
	
}

int bInsertSingleNoggin = arNTrueFalse[arSInsertMode.find(sInsertMode,1)];

if( _bOnInsert ){
	if( bInsertSingleNoggin ){
		_Map.setEntity("bmFirst", getBeam(T("Select first stud")));
		_Map.setEntity("bmSecond", getBeam(T("Select second stud")));
	}
	else{
		PrEntity ssE(T("Select a set of elements"),Element());
		if( ssE.go() ){
			Element elem[0];
			elem = ssE.elementSet();
			for( int i = 0; i < elem.length(); i++ )
			{
				Element el = (ElementWall)elem[i]; // cast the entity to a element
				_Element.append(el);
			}
		}

		//Clonning TSL 
		TslInst tsl;
		String sScriptName = scriptName(); // name of the script
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[1];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
					
		lstPropString.append(strHeight1);
		lstPropString.append(sHeight1);
		lstPropString.append(strHeight2);
		lstPropString.append(sHeight2);
		lstPropString.append(strValue);
		lstPropString.append(strNotching);
		//lstPropString.append(strOverall);
		lstPropString.append(strTools);
		lstPropString.append(sNoggingTool);
		lstPropString.append(sNoggingCode);
		lstPropString.append(sStudTool);
		lstPropString.append(sStudCode);

		lstPropDouble.append(dHeight1);
		lstPropDouble.append(dHeight2);
		lstPropDouble.append(dMinStdNog);
		lstPropDouble.append(dNotchDepth2);
		lstPropDouble.append(dNotchLength);
		lstPropDouble.append(dNotchDepth);
		lstPropDouble.append(dNotchGap);
		lstPropDouble.append(dNogLocation);
		//lstPropDouble.append(dOverallLength);
	
		for (int i=0; i<_Element.length(); i++)
		{
			lstEnts.setLength(0);
			lstEnts.append(_Element[i]);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints,	lstPropInt, lstPropDouble,lstPropString);
		}		
		eraseInstance();
		return;
	}
	
	return;
}//end be on insert

Beam arBmSingleNoggin[0];
if( bInsertSingleNoggin ){
	
	if( _Map.hasEntity("bmFirst") ){
		Entity ent = _Map.getEntity("bmFirst");
		Beam bm = (Beam)ent;
		if( bm.bIsValid() ){
			arBmSingleNoggin.append(bm);
		}
	}
	if( _Map.hasEntity("bmSecond") ){
		Entity ent = _Map.getEntity("bmSecond");
		Beam bm = (Beam)ent;
		if( bm.bIsValid() ){
			arBmSingleNoggin.append(bm);
		}
	}	
	if( arBmSingleNoggin.length() == 2 ){
		_Element.append(arBmSingleNoggin[0].element());
	}
} 

//check number of elements
//reportNotice("\n"+_Element.length());
if(_Element.length()==0)
{
	reportMessage("\n"+T("No element valid"));
	eraseInstance(); 
	return;
}

if (dHeight1>0 && dHeight2>0)
	if ((dHeight1-dHeight2)<U(10))
	{
		reportMessage("\n"+T("The Noggings are too close"));
		eraseInstance();
		return;
	}

String sTriggerDeleteConstruction = T("Delete constuction");
addRecalcTrigger(_kContext, sTriggerDeleteConstruction );

Display dp(-1);

//Casting of the elements
ElementWallSF elArr[0];
for (int i=0; i<_Element.length(); i++)
{
	ElementWallSF elWall = (ElementWallSF) _Element[i];
	if (elWall.bIsValid())
		elArr.append(elWall);
}

if (_bOnWriteEnabled==FALSE)
{
	Map mpView=_Map.getMap("mpView");
	_Map.removeAt("mpView", TRUE);
	for (int m=0; m<mpView.length()-1; m+=2)
	{
		Point3d ptView = mpView.getPoint3d(m);
		Vector3d vecView = mpView.getVector3d(m+1);
		LineSeg ls (ptView-vecView*U(30), ptView+vecView*U(30));
		dp.draw(ls);
	}
	return;
}

if (_Map.hasMap("mpBeam"))
{
	Map mp=_Map.getMap("mpBeam");
	_Map.removeAt("mpBeam", TRUE);
	//for (int i=0; i<mp.length(); i++)
	while( mp.hasEntity("bmNogging") )
	{
		Entity ent = mp.getEntity("bmNogging");
		ent.dbErase();
		mp.removeAt("bmNogging", TRUE);
	}
}

//Erase tsl, beams are already removed
if( _bOnWriteEnabled && _kExecuteKey==sTriggerDeleteConstruction ){
      eraseInstance();
      return;
}


//Extrusion Profiles to be Used & Width of the studs
String strExtProfiles[]={"C079050160", "C104050160", "C129050160", "C154050160"};
int nValidWidth[]={75, 100, 125, 150};

Map mpBeam;
Map mpView;
int bmCount=0;


//loop for all the elements
for (int e=0; e<elArr.length(); e++)
{
	
	ElementWallSF el=elArr[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	
	Beam bmArr[]=el.beam();

	LineSeg ls = el.segmentMinMax();
	
	//Set the Height of the Noggins	
	double dHeightWall=abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dHeightNog[0];
	if (nHeight1==3 && (dHeight1>0 && dHeight1<dHeightWall))
	{
		dHeightNog.append(dHeight1);
	} else if (nHeight1==2)
	{
		dHeightNog.append(dHeightWall*0.75);
	} else if (nHeight1==1)
	{
		dHeightNog.append(dHeightWall*0.5);
	} else if (nHeight1==0)
	{
		dHeightNog.append(dHeightWall*0.25);
	} else
	{
		reportMessage("\n"+T("No valid Height 1"));
	}
	if (nHeight2==3 && (dHeight2>0 && dHeight2<dHeightWall))
	{
		dHeightNog.append(dHeight2);
	} else if (nHeight2==2)
	{
		dHeightNog.append(dHeightWall*0.75);
	} else if (nHeight2==1)
	{
		dHeightNog.append(dHeightWall*0.5);
	} else if (nHeight2==0)
	{
		dHeightNog.append(dHeightWall*0.25);
	} else
	{
		reportMessage("\n"+T("No valid Height 2"));
	}

	//Fill the array of beams
	if (bmArr.length()<1) continue;
	Beam arBmVerPrev[] = vx.filterBeamsPerpendicularSort(bmArr);
	Beam arBmHor[] = vy.filterBeamsPerpendicularSort(bmArr);
	if (arBmVerPrev.length()<1||arBmHor.length()<1)
		continue;

	double Height=el.dBeamHeight();
	double Width=el.dBeamWidth();

	//Set the right profile acording to the width
	String strProfile;
	for (int i=0; i<nValidWidth.length(); i++)
	{
		if (abs(Width-nValidWidth[i])<1)
		{
			strProfile=strExtProfiles[i];
			break;
		}
	}


	//look for the beams that are longer that 1300mm
	Beam arBmVer[0];
	for (int j=0; j<arBmVerPrev.length(); j++)
	{
		if(arBmVerPrev[j].dL()>Unit(1300,"mm"))
		{
			arBmVer.append(arBmVerPrev[j]);
		}
	}
	
	if( bInsertSingleNoggin ){
		arBmVer.setLength(0);
		arBmSingleNoggin = vx.filterBeamsPerpendicularSort(arBmSingleNoggin);
		arBmVer.append(arBmSingleNoggin);
	}
	
	if (arBmVer.length()<1)
		continue;
		
	//Planes in the Flooor & in the center of the element
	Plane plnFront (arBmVer[0].ptCen(), vz);
	Plane plnFloor (arBmHor[0].ptCen()-vy*(arBmHor[0].dD(vy)*0.5), vy);

	//collect the openings of the element and made a body with these
	Opening op[] = el.opening();
	Body bdOp[0];
	for (int j=0; j<op.length(); j++)
	{
		bdOp.append(Body (op[j].plShape(), vz*Unit(1000,"mm"), 0));
		bdOp[j].vis(2);
	}

	int nStager=1;
	for (int b=0; b<dHeightNog.length();b++)
	{
		//loop all the beams
		for (int j=0; j<arBmVer.length()-1; j++)
		{
			Point3d ptBmLeft=arBmVer[j].ptCen()+vx*(arBmVer[j].dD(vx)*0.5)-vx*(dNotchLength-dNotchGap);
			Point3d ptBmRight=arBmVer[j+1].ptCen()-vx*(arBmVer[j+1].dD(vx)*0.5)+vx*(dNotchLength-dNotchGap);
			LineSeg ls (ptBmLeft, ptBmRight);
			Point3d ptFront = Line(ls.ptMid(), vz).intersect(plnFront, 0);
			Point3d ptCreate = Line(ptFront, vy).intersect(plnFloor, 0);
			ptCreate=ptCreate+vy*(dHeightNog[b]);
			
			Point3d ptDrLeftSt;
			Point3d ptDrRightSt;
			
			//Vectors for steeltool
			Vector3d vBeamBmStud = arBmVer[j].vecX();		
			Vector3d vFlangeBmStud(arBmVer[j].ptCenSolid() - arBmVer[j].realBody().ptCen());
			vFlangeBmStud.normalize();
			Vector3d vFlangeStudTmp = arBmVer[j].vecD(vFlangeBmStud);
			if( vFlangeBmStud.dotProduct(vFlangeStudTmp) < 0 ){
				vFlangeBmStud = -vFlangeStudTmp;
			}
			else{
				vFlangeBmStud = vFlangeStudTmp;
			}
			Vector3d vWebBmStud = vBeamBmStud.crossProduct(vFlangeBmStud);

			
			//verify that the beams are too close
			if (abs(vx.dotProduct(arBmVer[j].ptCen()-arBmVer[j+1].ptCen()))>dMinStdNog)
			{
				//Standart Nog
				Body bdBm (ptCreate, vx, vy, vz, Unit(10,"mm"), U(Height), U(Width), 0, 0, 0);
				bdBm.vis(2);
				int bCreateBeam=TRUE;
				if (bdOp.length()>=1)
				{
					for (int k=0; k<bdOp.length(); k++)
					{
						if (bdOp[k].hasIntersection(bdBm)==TRUE)
						{
							bCreateBeam=FALSE;
						}
					}
				}
				if (bCreateBeam)
				{
					//Create the Beam
					Beam bm;
					bm.dbCreate(ptCreate, vx*(nStager), vz, -vy*(nStager), Unit(10,"mm"), U(Height), U(Width), 0, 0, 0);
					bm.setColor(175);
					bm.setName("Noggin");
					bm.setExtrProfile(strProfile);
					bm.assignToElementGroup(el, TRUE, 0, 'E');
					mpBeam.appendEntity("bmNogging", bm);// bmCount++;
					
					mpView.appendPoint3d("ptView", ptCreate);
					mpView.appendVector3d("VecView", vx);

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

					//Add Tools to the Beam
					Point3d ptL=ptBmLeft;
					Point3d ptR=ptBmRight;
					Cut ctLeft (ptL, -vx);
					Cut ctRight (ptR, vx);
					bm.addTool(ctLeft, 2);
					bm.addTool(ctRight, 2);
					
					Line lnCen (bm.ptCen(),bm.vecX());
					Point3d ptLeft=lnCen.closestPointTo(ptL);
					Point3d ptRight=lnCen.closestPointTo(ptR);
					double dBmWidth=bm.dD(vy);

					//Define the point for the Drills				
					double dFlangeWidth=dBmWidth-dNotchDepth -dNotchDepth2;
					Point3d ptDrillLeft=ptLeft-vy*((dBmWidth*0.5)-(dFlangeWidth*0.5)-dNotchDepth2)*nStager + vx*dNogLocation;
					Point3d ptDrillRight=ptRight-vy*((dBmWidth*0.5)-(dFlangeWidth*0.5)-dNotchDepth2)*nStager - vx*dNogLocation;
					ptDrLeftSt=ptDrillLeft;
					ptDrRightSt=ptDrillRight;

					//Define the Tools
					BeamCut bcL(ptLeft+vy*(dBmWidth*0.5)*nStager, vx*(nStager), vz, -vy*(nStager), dNotchLength*2, U(300), dNotchDepth*2, 0, 0, 0);
					bm.addTool(bcL);

					BeamCut bcR(ptRight+vy*(dBmWidth*0.5)*nStager, vx*(nStager), vz, -vy*(nStager), dNotchLength*2, U(300), dNotchDepth*2, 0, 0, 0);
					bm.addTool(bcR);
					
					BeamCut bcL2(ptLeft-vy*(dBmWidth*0.5)*nStager, vx*(nStager), vz, -vy*(nStager), dNotchLength*2, U(300), dNotchDepth2*2, 0, 0, 0);
					bm.addTool(bcL2);
					
					BeamCut bcR2(ptRight-vy*(dBmWidth*0.5)*nStager, vx*(nStager), vz, -vy*(nStager), dNotchLength*2, U(300), dNotchDepth2*2, 0, 0, 0);
					bm.addTool(bcR2);
					
					//CNCExport
					int bNotchIsValid =  ((dNotchDepth + dNotchDepth + dNotchDepth2 + dNotchDepth2) > 0 ) && ((dNotchLength + dNotchLength + dNotchLength + dNotchLength) > 0 );
					if( bNotchIsValid ){
						Map mapCncExportNotch;
						mapCncExportNotch.setString("FACE","NA");
						mapCncExportNotch.setPoint3d("POSITION",bm.ptCenSolid() );
						mapCncExportNotch.setString("TOOLCODE", "KAXNOTCH");
						mapCncExportNotch.setDouble("NOTCH1DEPTH", dNotchDepth2);//optional
						mapCncExportNotch.setDouble("NOTCH1LENGTH", dNotchLength);//optional 
						mapCncExportNotch.setDouble("NOTCH2DEPTH", dNotchDepth2);//optional
						mapCncExportNotch.setDouble("NOTCH2LENGTH", dNotchLength);//optional
						mapCncExportNotch.setDouble("NOTCH3DEPTH", dNotchDepth2);//optional
						mapCncExportNotch.setDouble("NOTCH3LENGTH", dNotchLength);//optional
						mapCncExportNotch.setDouble("NOTCH4DEPTH", dNotchDepth2);//optional
						mapCncExportNotch.setDouble("NOTCH4LENGTH", dNotchLength);//optionbM
						mapCncExportNotch.setVector3d("VEC_BEAM", vBeamBm);
						mapCncExportNotch.setVector3d("VEC_WEB", vWebBm);
						mapCncExportNotch.setVector3d("VEC_FLANGE", vFlangeBm);
						CncExport cncExportNotch("STEELTOOL", mapCncExportNotch);
						
						Point3d ptK9Left = ptBmLeft + 
							vFlangeBm * vFlangeBm.dotProduct(bm.ptCen() - vFlangeBm * nStager * .5 * bm.dD(vFlangeBm) - ptBmLeft) + 
							vWebBm * vWebBm.dotProduct(bm.ptCen() - vWebBm * .5 * bm.dD(vWebBm) - ptBmLeft);
						ptK9Left.vis();
						Point3d ptK9Right = ptBmRight + 
							vFlangeBm * vFlangeBm.dotProduct(bm.ptCen() - vFlangeBm * nStager * .5 * bm.dD(vFlangeBm) - ptBmRight) + 
							vWebBm * vWebBm.dotProduct(bm.ptCen() - vWebBm * .5 * bm.dD(vWebBm) - ptBmRight);
						Map mapCncExportNotchL;
						mapCncExportNotchL.setString("FACE","WE");
						Point3d(ptBmLeft+vx*U(14)).vis(3);
						mapCncExportNotchL.setPoint3d("POSITION",ptK9Left + vx*U(14) );
						mapCncExportNotchL.setString("TOOLCODE", "K9");
						mapCncExportNotchL.setVector3d("VEC_BEAM", vBeamBm);
						mapCncExportNotchL.setVector3d("VEC_WEB", vWebBm);
						mapCncExportNotchL.setVector3d("VEC_FLANGE", vFlangeBm);
						CncExport cncExportNotchL("STEELTOOL", mapCncExportNotchL);
						Map mapCncExportNotchR;
						mapCncExportNotchR.setString("FACE","WE");
						Point3d(ptBmRight-vx*U(14)).vis(1);
						mapCncExportNotchR.setPoint3d("POSITION",ptK9Right - vx*U(14) );
						mapCncExportNotchR.setString("TOOLCODE", "K9");
						mapCncExportNotchR.setVector3d("VEC_BEAM", vBeamBm);
						mapCncExportNotchR.setVector3d("VEC_WEB", vWebBm);
						mapCncExportNotchR.setVector3d("VEC_FLANGE", vFlangeBm);
						CncExport cncExportNotchR("STEELTOOL", mapCncExportNotchR);

						//Add tool to beam
						bm.addTool(cncExportNotch);
						bm.addTool(cncExportNotchL);
						bm.addTool(cncExportNotchR);
	
						if( bNoggingTool ){											
							Map mapCncExportHoleInTrack;
							mapCncExportHoleInTrack.setString("FACE","FB");
							mapCncExportHoleInTrack.setPoint3d("POSITION",ptDrillLeft);
							mapCncExportHoleInTrack.setString("TOOLCODE", strToolCodeNogging[nNoggingCode]);
							mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
							mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
							mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
							CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
							bm.addTool(cncExportHoleInTrack);
						
							Map mapCncExportHoleInTrack2;
							mapCncExportHoleInTrack2.setString("FACE","FT");
							mapCncExportHoleInTrack2.setPoint3d("POSITION",ptDrillLeft);
							mapCncExportHoleInTrack2.setString("TOOLCODE", strToolCodeNogging[nNoggingCode]);
							mapCncExportHoleInTrack2.setVector3d("VEC_BEAM", vBeamBm);
							mapCncExportHoleInTrack2.setVector3d("VEC_WEB", vWebBm);
							mapCncExportHoleInTrack2.setVector3d("VEC_FLANGE", vFlangeBm);
							CncExport cncExportHoleInTrack2("STEELTOOL", mapCncExportHoleInTrack2);
							bm.addTool(cncExportHoleInTrack2);

							Map mapCncExportHoleInTrack3;
							mapCncExportHoleInTrack3.setString("FACE","FB");
							mapCncExportHoleInTrack3.setPoint3d("POSITION",ptDrillRight);
							mapCncExportHoleInTrack3.setString("TOOLCODE", strToolCodeNogging[nNoggingCode]);
							mapCncExportHoleInTrack3.setVector3d("VEC_BEAM", vBeamBm);
							mapCncExportHoleInTrack3.setVector3d("VEC_WEB", vWebBm);
							mapCncExportHoleInTrack3.setVector3d("VEC_FLANGE", vFlangeBm);
							CncExport cncExportHoleInTrack3("STEELTOOL", mapCncExportHoleInTrack3);
							bm.addTool(cncExportHoleInTrack3);
							
							Map mapCncExportHoleInTrack4;
							mapCncExportHoleInTrack4.setString("FACE","FT");
							mapCncExportHoleInTrack4.setPoint3d("POSITION",ptDrillRight);
							mapCncExportHoleInTrack4.setString("TOOLCODE", strToolCodeNogging[nNoggingCode]);
							mapCncExportHoleInTrack4.setVector3d("VEC_BEAM", vBeamBm);
							mapCncExportHoleInTrack4.setVector3d("VEC_WEB", vWebBm);
							mapCncExportHoleInTrack4.setVector3d("VEC_FLANGE", vFlangeBm);
							CncExport cncExportHoleInTrack4("STEELTOOL", mapCncExportHoleInTrack4);
							bm.addTool(cncExportHoleInTrack4);
							
							Drill drlLeft(ptDrillLeft+vz*U(100),ptDrillLeft-vz*U(100),nDia[nStudCode]*0.5);
							bm.addTool(drlLeft);

							Drill drlRight(ptDrillRight+vz*U(100),ptDrillRight-vz*U(100),nDia[nStudCode]*0.5);
							bm.addTool(drlRight);
						}
					}
					
					//display something
					LineSeg ls (ptCreate-vx*U(30), ptCreate+vx*U(30));
					dp.draw(ls);
				}
			}
			else
			{
				//Flat Nog
				double dFlatNogLen;
				double dFlatNogWidth=U(25);
				double dDist=abs(vx.dotProduct(arBmVer[j].ptCen()-arBmVer[j+1].ptCen()));
				
				//Set the length of the Flat Nogging
				if (dDist<50)
				{
					continue;
				}
				else if (dDist>=50 & dDist<100)
				{
					dFlatNogLen=U(100);
				}
				else if (dDist>=100 & dDist<150)
				{
					dFlatNogLen=U(150);
				}
				else if (dDist>=150 & dDist<200)
				{
					dFlatNogLen=U(200);
				}
				else if (dDist>=200 & dDist<250)
				{
					dFlatNogLen=U(250);
				}
				else
				{
					dFlatNogLen=dMinStdNog;
				}
				
				//Create the flat Noggings
				Beam bm1;
				bm1.dbCreate(ptCreate+vz*((Width*0.5)+U(1)), vx, vy, vz, dFlatNogLen, dFlatNogWidth, U(1), 0, -nStager, 0);
				bm1.setColor(175);
				bm1.setName("Noggin Strap");
				bm1.assignToElementGroup(el, TRUE, 0, 'E');
				mpBeam.appendEntity("bmNogging", bm1); //bmCount++;
				
				
				Beam bm2;
				bm2.dbCreate(ptCreate-vz*((Width*0.5)+U(1)), vx, vy, vz, dFlatNogLen, dFlatNogWidth, U(1), 0, -nStager, 0);
				bm2.setColor(175);
				bm1.setName("Noggin Strap");
				bm2.assignToElementGroup(el, TRUE, 0, 'E');
				mpBeam.appendEntity("bmNogging", bm2); //bmCount++;
				
				mpView.appendPoint3d("ptView", ptCreate);
				mpView.appendVector3d("VecView", vx);
				
				// Drills
				Point3d ptDrillLeft=ptCreate-vy*(dFlatNogWidth*0.5)*nStager -vx*((dFlatNogLen*0.5)-dNogLocation);
				Point3d ptDrillRight=ptCreate-vy*(dFlatNogWidth*0.5)*nStager +vx*((dFlatNogLen*0.5)-dNogLocation);
				
				ptDrLeftSt=ptDrillLeft;
				ptDrRightSt=ptDrillRight;
				
				Drill drlLeft(ptDrillLeft+vz*U(100),ptDrillLeft-vz*U(100),nDia[nStudCode]*0.5);
				bm1.addTool(drlLeft);
				bm2.addTool(drlLeft);

				Drill drlRight(ptDrillRight+vz*U(100),ptDrillRight-vz*U(100),nDia[nStudCode]*0.5);
				bm1.addTool(drlRight);
				bm2.addTool(drlRight);
				
				//display something
				LineSeg ls (ptCreate-vx*U(30), ptCreate+vx*U(30));
				dp.draw(ls);
			}

			if (bStudTool)
			{
				Map mapCncExportHoleInTrack;
				mapCncExportHoleInTrack.setString("FACE","FB");
				mapCncExportHoleInTrack.setPoint3d("POSITION",ptDrLeftSt);
				mapCncExportHoleInTrack.setString("TOOLCODE", strToolCode[nStudCode]);
				mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBmStud);
				mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBmStud);
				mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBmStud);
				CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
				arBmVer[j].addTool(cncExportHoleInTrack);
							
				Map mapCncExportHoleInTrack2;
				mapCncExportHoleInTrack2.setString("FACE","FT");
				mapCncExportHoleInTrack2.setPoint3d("POSITION",ptDrLeftSt);
				mapCncExportHoleInTrack2.setString("TOOLCODE", strToolCode[nStudCode]);
				mapCncExportHoleInTrack2.setVector3d("VEC_BEAM", vBeamBmStud);
				mapCncExportHoleInTrack2.setVector3d("VEC_WEB", vWebBmStud);
				mapCncExportHoleInTrack2.setVector3d("VEC_FLANGE", vFlangeBmStud);
				CncExport cncExportHoleInTrack2("STEELTOOL", mapCncExportHoleInTrack2);
				arBmVer[j].addTool(cncExportHoleInTrack2);

				Map mapCncExportHoleInTrack3;
				mapCncExportHoleInTrack3.setString("FACE","FB");
				mapCncExportHoleInTrack3.setPoint3d("POSITION",ptDrRightSt);
				mapCncExportHoleInTrack3.setString("TOOLCODE", strToolCode[nStudCode]);
				mapCncExportHoleInTrack3.setVector3d("VEC_BEAM", vBeamBmStud);
				mapCncExportHoleInTrack3.setVector3d("VEC_WEB", vWebBmStud);
				mapCncExportHoleInTrack3.setVector3d("VEC_FLANGE", vFlangeBmStud);
				CncExport cncExportHoleInTrack3("STEELTOOL", mapCncExportHoleInTrack3);
				arBmVer[j+1].addTool(cncExportHoleInTrack3);
						
				Map mapCncExportHoleInTrack4;
				mapCncExportHoleInTrack4.setString("FACE","FT");
				mapCncExportHoleInTrack4.setPoint3d("POSITION",ptDrRightSt);
				mapCncExportHoleInTrack4.setString("TOOLCODE", strToolCode[nStudCode]);
				mapCncExportHoleInTrack4.setVector3d("VEC_BEAM", vBeamBmStud);
				mapCncExportHoleInTrack4.setVector3d("VEC_WEB", vWebBmStud);
				mapCncExportHoleInTrack4.setVector3d("VEC_FLANGE", vFlangeBmStud);
				CncExport cncExportHoleInTrack4("STEELTOOL", mapCncExportHoleInTrack4);
				arBmVer[j+1].addTool(cncExportHoleInTrack4);

				Drill drlLeft(ptDrLeftSt+vz*U(100),ptDrLeftSt-vz*U(100),nDia[nStudCode]*0.5);
				arBmVer[j].addTool(drlLeft);

				Drill drlRight(ptDrRightSt+vz*U(100),ptDrRightSt-vz*U(100),nDia[nStudCode]*0.5);
				arBmVer[j+1].addTool(drlRight);

			}
			//Flip
			nStager=nStager*-1;
		}
	}
}

_Map.setMap("mpBeam",mpBeam);
_Map.setMap("mpView",mpView);













#End
#BeginThumbnail









#End
