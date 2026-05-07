#Version 7
#BeginDescription
v: 1.3 Allow Labels on the Logs  Date: 12/Jan/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 Add a property that allow to make a Profile Cut  Date: 19/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 bugfix  Date: 07/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0: initial version (01/Dec/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)
comments :   Log walls connection , created with Extrusion Profile Cut

COPYRIGHT

*  ---------

*  Copyright (C) 2006 by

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






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
Unit (1,"inch");

String sArCornerBoard[] = {T("Exactly"), T("Mitre")};
PropString sCornerBoard (0,sArCornerBoard,T("Corner Type"),1);
int nCornerBoard = sArCornerBoard.find(sCornerBoard, 0);

PropDouble dDepth (0, U(1), T("Depth"));
double dRoundCut = 0;

if (_bOnInsert) 
{
	showDialogOnce();
	_Element.append(getElement("Select male element Log"));
	_Element.append(getElement("Select female element Log"));
	return;
}

if(_Element.length()!=2)
{
	reportMessage("\n"+T("Wrong number of elements"));
	eraseInstance();
	return;
}

//if (_bOnElementConstructed)

	ElementLog elLogMale=(ElementLog) _Element[0];
	ElementLog elLogFemale=(ElementLog) _Element[1];
	if (!elLogMale.bIsValid() || !elLogFemale.bIsValid()) 
	{
		reportMessage("\n"+T("No valid elements"));
		eraseInstance();
		return;
	}
	
int nFlag=FALSE;

if (abs(elLogMale.vecX().dotProduct(elLogFemale.vecX()))>0.01)
{
	reportMessage("\n"+T("The walls need to be at 90 degrees"));
	eraseInstance();
	return;
}

//int nCornerBoard = 1;

//element width
	double dElMaleW=abs(elLogMale.dPosZOutlineBack());
	double dElFemaleW=abs(elLogFemale.dPosZOutlineBack());
	
	Beam bmMale[]=elLogMale.beam();
	Beam bmFemale[]=elLogFemale.beam();

	//Get the log courses from the ElementLog
	LogCourse lgCoursesMale[] = elLogMale.logCourses();
	int a=lgCoursesMale.length();
	LogCourse lgCoursesFemale[] = elLogFemale.logCourses();
	int b=lgCoursesFemale.length();
	
	if (lgCoursesMale.length()!=lgCoursesFemale.length())
	{
		reportMessage("\n"+T("The two walls need to have the same courses"));
		return;
	}
	Line lnMaleFront (elLogMale.ptOrg(), elLogMale.vecX());
	Line lnMaleBack (elLogMale.ptOrg()-elLogMale.vecZ()*dElMaleW, elLogMale.vecX());
	Point3d ptInterior;
	Point3d ptExterior;
	Point3d ptExteriorSide;
	Point3d ptExteriorSideFlp;
	//Outline Walls os the elements
	PLine plFemale= elLogFemale.plOutlineWall();
	PLine plMale= elLogMale.plOutlineWall();
	
	//Extreme Vertex
	Point3d ptVerFem[]=plFemale.vertexPoints(TRUE);
	Point3d ptVerMa[]=plMale.vertexPoints(TRUE);

	Point3d ptCenFem;
	ptCenFem.setToAverage(ptVerFem);
	//ptCenFem.vis(2);
	
	Point3d ptCenMale;
	ptCenMale.setToAverage(ptVerMa);
	//ptCenMale.vis(1);
	
	Point3d ptInt[] = plFemale.intersectPoints(lnMaleFront);
	Point3d ptExt[] = plFemale.intersectPoints(lnMaleBack);
	
	if (ptInt.length()<2 || ptExt.length()<2)
	{
		reportMessage("\n"+T("The walls are parallel"));
		
		return;
	}
	if (abs(elLogFemale.vecX().dotProduct(ptInt[0]-ptCenFem))>abs(elLogFemale.vecX().dotProduct(ptExt[0]-ptCenFem)))
	{
		ptInt = plFemale.intersectPoints(lnMaleBack);
		ptExt = plFemale.intersectPoints(lnMaleFront);
	}
	ptInterior=ptInt[0];
	ptExteriorSideFlp=ptInt[1];
	if (abs(elLogMale.vecX().dotProduct(ptInt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptInt[1]-ptCenMale)))
	{
		ptInterior=ptInt[1];
		ptExteriorSideFlp=ptInt[0];
	}
	
	ptExterior=ptExt[1];
	ptExteriorSide=ptExt[0];
	
	if (abs(elLogMale.vecX().dotProduct(ptExt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptExt[1]-ptCenMale)))
	{
		ptExterior=ptExt[0];
		ptExteriorSide=ptExt[1];
	}
	
	////////////////////////////////////
	//Check the Interior Location
	
	if ((ptCenMale-ptExterior).length()>(ptCenMale-ptExterior).length())
	{
		Point3d ptIntaux=ptInterior;
		ptInterior=ptExterior;
		ptExterior=ptIntaux;
		
		
		Point3d ptSideaux=ptExteriorSide;
		ptExteriorSide=ptExteriorSideFlp;
		ptExteriorSideFlp=ptSideaux;
	}
	
	/////////////////////////////////////
	
	
	ptExteriorSide.vis(1);
	ptExteriorSideFlp.vis(1);
	ptExterior.vis(1);
	ptInterior.vis(2);
	
	Vector3d vecXMale=elLogMale.vecX();
	Vector3d vecXFemale=elLogFemale.vecX();
	if (vecXMale.dotProduct(ptInterior-ptCenMale)<0)
		vecXMale=-vecXMale;
	if (vecXFemale.dotProduct(ptInterior-ptCenFem)<0)
		vecXFemale=-vecXFemale;

	_Pt0=ptInterior;
	
	vecXMale.vis(_Pt0, 1);
	//vecXFemale.vis(_Pt0, 2);
	
	Point3d ptCutBoard;
	Point3d ptCutBoardExterior;
	Point3d ptCutBoardFlp;
	Point3d ptCutBoardExteriorFlp;

	double dAngle=vecXMale.angleTo(vecXFemale);
	dAngle=180-dAngle;
	double dDepth2=dDepth/sin(dAngle);

	if (nCornerBoard==0)
	{
		//Square
		ptCutBoard=ptInterior+vecXMale*dDepth2;
		ptCutBoardFlp=ptInterior+vecXFemale*dDepth2;
		ptCutBoardExterior=ptExteriorSide-vecXFemale*dRoundCut;
		ptCutBoardExteriorFlp=ptExteriorSideFlp-vecXMale*dRoundCut;
	}
	else if (nCornerBoard==1)
	{
		//Mitre
		ptCutBoard=ptInterior+vecXMale*dDepth+vecXFemale*dDepth;
		ptCutBoardFlp=ptInterior+vecXFemale*dDepth+vecXMale*dDepth;
		ptCutBoardExterior=ptExteriorSide+vecXMale*dDepth-vecXFemale*dDepth;
		ptCutBoardExteriorFlp=ptExteriorSideFlp+vecXFemale*dDepth-vecXMale*dDepth;
	}
	ptCutBoard.vis(1);
	ptCutBoardFlp.vis(1);
	ptCutBoardExterior.vis(1);
	ptCutBoardExteriorFlp.vis(1);
	
	
	double dLen=abs(vecXFemale.dotProduct(ptCutBoard-ptCutBoardExterior));
	//dLen+=dRoundCut;
	if (nCornerBoard==2 || nCornerBoard==3)
	{
		dLen=abs(vecXFemale.dotProduct(ptCutBoard-ptExteriorSide));
		if (nCornerBoard==2)
			dLen-=dRoundCut;
	}
	
	Vector3d vecCutX=ptInterior-ptCutBoard;
	vecCutX.normalize();
	vecCutX.vis(_Pt0, 2);

	Vector3d vecCutZ=elLogMale.vecY().crossProduct(vecCutX);
	vecCutZ.normalize();
	if (vecCutZ.dotProduct(vecXMale)<0)
		vecCutZ=-vecCutZ;
		
	vecCutZ.vis(_Pt0, 2);

	Vector3d vecCutXFlp=-vecCutX;
	Vector3d vecCutZFlp=-vecCutZ;

	
	//This are the cuts for made the MITRE
	Cut ctMale(ptCutBoard, vecXMale);
	//Cut ctMale(ptCutBoard, elLogFemale.vecZ());		//Square
	Cut ctMaleFlp(ptCutBoardFlp, vecXFemale);
	//Cut ctMaleFlp(ptCutBoardFlp, elLogMale.vecZ());	//Square
	
	DoubleCut dcMale(ptCutBoardExterior, elLogFemale.vecZ(), ptCutBoardExterior, elLogMale.vecZ()); // constructor with 2 points and 2 vectors
	DoubleCut dcMaleFlp(ptCutBoardExteriorFlp, elLogFemale.vecZ(), ptCutBoardExteriorFlp, elLogMale.vecZ()); // constructor with 2 points and 2 vectors
	
	SolidSubtract sosuFemale(Body(ptCutBoardExterior, vecXMale, -vecXFemale, elLogMale.vecY(), dDepth2*2, (ptCutBoardExterior-_Pt0).length(), U(200), 0, 1, 1 ));
	//sosuFemale.cuttingBody().vis();
	SolidSubtract sosuFemaleFlp(Body(ptCutBoardExteriorFlp, vecXFemale, -vecXMale, elLogMale.vecY(), dDepth2*2, (ptCutBoardExteriorFlp-_Pt0).length(), U(200), 0, 1, 1 ));
	
	BeamCut bcMale(ptInterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 0, 1, 1);
	BeamCut bcMaleFlp(ptInterior, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(20), U(200), U(5), 0, 1, 1);
	//bcMaleFlp.cuttingBody().vis();

	BeamCut bcMaleMitreExterior(ptCutBoardExterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(5), U(200), U(20), -1, 1, 0);
	BeamCut bcMaleMitreExteriorFlp(ptCutBoardExteriorFlp, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(5), U(200), U(20), 1, 1, 0);
	//bcMaleMitreExterior.cuttingBody().vis();
	
	BeamCut bcMaleMitre(ptCutBoardExterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 1, 1, -1);
	BeamCut bcMaleMitreFlp(ptCutBoardExteriorFlp, vecCutXFlp, elLogMale.vecY(), -vecCutZFlp, U(20), U(200), U(5), -1, 1, 1);
	//bcMaleMitreFlp.cuttingBody().vis();

	BeamCut bcFemaleMitre(ptCutBoard, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 1, 1, -1);
	BeamCut bcFemaleMitreFlp(ptCutBoardFlp, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(20), U(200), U(5), -1, 1, -1);
	//bcFemaleMitreFlp.cuttingBody().vis();
	
	

	BeamCut bcFemale(ptCutBoard, vecXFemale, elLogFemale.vecY(), -vecXMale, dLen, U(200), U(5), 1, 1, 1);
	BeamCut bcFemaleFlp(ptCutBoardFlp, vecXMale, elLogMale.vecY(), -vecXFemale, dLen, U(200), U(5), 1, 1, 1);
	
	//bcFemaleFlp.cuttingBody().vis();

	BeamCut bcMaleRound(ptExteriorSide-vecXFemale*dRoundCut, vecXFemale, elLogFemale.vecY(), -vecXMale, U(10), U(200), dDepth, 1, 1, -1);
	BeamCut bcMaleRoundFlp(ptExteriorSideFlp-vecXMale*dRoundCut, vecXMale, elLogMale.vecY(), -vecXFemale, U(10), U(200), dDepth, 1, 1, -1);
	//bcMaleRound.cuttingBody().vis();
	//bcMaleRoundFlp.cuttingBody().vis();

	Plane pnPtCuBEx(ptCutBoardExterior,elLogMale.vecX());
	
	Plane pnPtCuBExFlp(	ptCutBoardExteriorFlp,elLogFemale.vecX());
	//pnPtCuBExFlp.vis(3);



	Point3d ptExtremes[] = elLogMale.plEnvelope().vertexPoints(TRUE);
	double dHeigth=0;
	for (int i=0; i<ptExtremes.length(); i++)
	{
		//ptExtremes[i].vis();
		if (abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]))>dHeigth)
		{
			dHeigth=abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]));
		}
	}

Body bdValid (ptInterior, vecXMale, elLogMale.vecY(), vecXFemale, U(5), U(200), U(5), 0, 1, 0);
//bdValid.vis();

//////// code to find the correct label
String MaleSide="L";
String FemaleSide="L";
String MaleNotch="NOTCH_1";
String FemaleNotch="NOTCH_1";

if ((ptCenMale-ptInterior).dotProduct(elLogMale.vecX())<0)
{
	MaleSide="R";
	MaleNotch="NOTCH_2";
}
	
if ((ptCenFem-ptInterior).dotProduct(elLogFemale.vecX())<0)
{
	FemaleSide="R";
	FemaleNotch="NOTCH_2";
}

/////// Cuts to the even courses

LineSeg ls(ptInterior, ptExterior);
Point3d ptDraw = ls.ptMid();
double dTongueSize=abs(vecXFemale.dotProduct(ptInterior-ptExterior));

/////// Cuts to the even courses
for (int i=0; i<lgCoursesMale.length(); i+=2)
{
	Beam bmLgCMale[]=lgCoursesMale[i].beam();
	Beam bmMale[0];
	for (int x=0; x<bmLgCMale.length(); x++)
		if (bmLgCMale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmMale.append(bmLgCMale[x]);
				
	Beam bmLgCFemale[]=lgCoursesFemale[i].beam();
	Beam bmFemale[0];
	for (int x=0; x<bmLgCFemale.length(); x++)
		if (bmLgCFemale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmFemale.append(bmLgCFemale[x]);

	if (bmFemale.length()==0 || bmMale.length()==0)
	{
		reportNotice("\n"+T("No beam valid on log"+i));
	}
	else
	{
		int posMale=0;
		int posFemale=0;
		//if (vecXMale.dotProduct(ptInterior-ptCenMale)>0)
		//	posMale=bmLgCMale.length()-1;
		//if (vecXFemale.dotProduct(ptInterior-ptCenFem)>0)
		//	posFemale=bmLgCFemale.length()-1;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
		BeamCut bcTongues(ptShape, vecXFemale, elLogFemale.vecY(), -vecXMale, dTongueSize, U(2), dTongueSize, 0, 1, 0);
		//bcTongues.cuttingBody().vis();
		bmFemale[posFemale].addTool(bcTongues, 0);
		bmMale[posMale].addTool(bcTongues, 0);
		
		//Adding key to log map
		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, FemaleSide+"F");
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);

		if (nCornerBoard==0)
		{
			Point3d ptCenPro=Line (bmMale[posMale].ptCen(),vecXMale).intersect(pnPtCuBEx,U(0));
			//ptCenPro.vis(1);
		
			//vecXMale.vis(ptCenPro,4);
			
			double dMaleH=bmMale[posMale].dH();
			double dMaleW=bmMale[posMale].dW();
			
			String strExtProf= bmMale[posMale].extrProfile();
			ExtrProfileCut  epcMale(strExtProf,ptCenPro,vecXMale, -elLogMale.vecZ(),elLogMale.vecY(),dDepth*2,dMaleW,dMaleH);
			//epcMale.cuttingBody().vis(2);
			bmFemale[posFemale].addTool(epcMale);
			
			bmMale[posMale].addTool(ctMale, 1);
			
		}
		else if (nCornerBoard==1)
		{
			//Mitre Both
			bmMale[posMale].addTool(ctMale, 1);
			bmMale[posMale].addTool(bcMale, 0);
			bmMale[posMale].addTool(bcMaleMitreExterior,0);
		
			bmFemale[posFemale].addTool(bcFemaleMitre, 0);
			bmFemale[posFemale].addTool(bcMaleMitre, 0);
			bmFemale[posFemale].addTool(bcFemale, 0);
		}
	}
}

for (int i=1; i<lgCoursesFemale.length(); i+=2)
{
	Beam bmLgCMale[]=lgCoursesMale[i].beam();
	Beam bmMale[0];
	for (int x=0; x<bmLgCMale.length(); x++)
		if (bmLgCMale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmMale.append(bmLgCMale[x]);
				
	Beam bmLgCFemale[]=lgCoursesFemale[i].beam();
	Beam bmFemale[0];
	for (int x=0; x<bmLgCFemale.length(); x++)
		if (bmLgCFemale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmFemale.append(bmLgCFemale[x]);

	if (bmFemale.length()==0 || bmMale.length()==0)
	{
		reportNotice("\n"+T("No beam valid on log"+i));
	}
	else
	{
		int posMale=0;
		int posFemale=0;
		//if (vecXMale.dotProduct(ptInterior-ptCenMale)>0)
		//	posMale=bmLgCMale.length()-1;
		//if (vecXFemale.dotProduct(ptInterior-ptCenFem)>0)
		//	posFemale=bmLgCFemale.length()-1;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
		BeamCut bcTongues(ptShape, vecXMale, elLogMale.vecY(), vecXFemale, dTongueSize, U(2), dTongueSize, 0, 1, 0);
		//bcTongues.cuttingBody().vis();
		bmMale[posFemale].addTool(bcTongues, 0);
		bmFemale[posMale].addTool(bcTongues, 0);

		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		mapMale.setString(MaleNotch, MaleSide+"F");
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		if (nCornerBoard==0)
		{
			Point3d ptCenProFlp=Line (bmFemale[posFemale].ptCen(),vecXFemale).intersect(pnPtCuBExFlp,U(0));
			//ptCenProFlp.vis(1);
		
			//vecXFemale.vis(ptCenProFlp,4);
				
			double dFemaleH=bmFemale[posFemale].dH();
			double dFemaleW=bmFemale[posFemale].dW();
			
			String strExtProfFlp= bmFemale[posFemale].extrProfile();
			ExtrProfileCut  epcFemaleFlp(strExtProfFlp,ptCenProFlp,vecXFemale, -elLogFemale.vecZ(),elLogFemale.vecY(),dDepth*2,dFemaleW,dFemaleH);
			//epcFemaleFlp.cuttingBody().vis(2);
			bmMale[posMale].addTool(epcFemaleFlp);
			
			bmFemale[posFemale].addTool(ctMaleFlp, 1);
			
		}
		else if (nCornerBoard==1)
		{
			//Mitre
			bmFemale[posFemale].addTool(ctMaleFlp, 1);
			bmFemale[posFemale].addTool(bcMaleFlp, 0);
			bmFemale[posFemale].addTool(bcMaleMitreExteriorFlp,0);
		
			bmMale[posMale].addTool(bcFemaleMitreFlp, 0);
			bmMale[posMale].addTool(bcMaleMitreFlp, 0);
			bmMale[posMale].addTool(bcFemaleFlp, 0);

		}
	}
}

assignToElementGroup(elLogMale,FALSE,0,'E');
assignToElementGroup(elLogFemale,FALSE,0,'E');

//Display something
double dSize = Unit(25, "mm");
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
pl1.addVertex(ptDraw+elLogFemale.vecX()*dSize);
pl1.addVertex(ptDraw-elLogFemale.vecX()*dSize);
pl2.addVertex(ptDraw-elLogMale.vecX()*dSize);
pl2.addVertex(ptDraw+elLogMale.vecX()*dSize);
dspl.draw(pl1);
dspl.draw(pl2);


#End
#BeginThumbnail

#End
