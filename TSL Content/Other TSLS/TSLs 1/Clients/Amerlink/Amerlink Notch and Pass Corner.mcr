#Version 7
#BeginDescription
v: 1.12 Made changes to be compatible with hsb_labeler command Date: 28/May/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.11 Change Label for angle connection Date: 07/May/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.10 Problem with the Tongues Date: 15/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.9 special Notch Added   Date: 30/Jan/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.8 bugfix with beamcut   Date: 24/Jan/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.7 add labels to the logs   Date: 10/Jan/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.6 bugfix about the interior point   Date: 21/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.5 bugfix on angle walls   Date: 1/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.4 Work on Angle walls   Date: 26/Nov/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.3 bugfix  Date: 7/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 bugfix  Date: 2/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 made the logs stagered  Date: 15/Sep/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 8/Sep/2006  Author: Alberto Jena (aj@hsb-cad.com)
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 12
#KeyWords 
#BeginContents
Unit (1,"inch");

String sArCornerBoard[] = {T("Square"), T("Mitre Both"), T("Mitre Left"), T("Mitre Right")};
PropString sCornerBoard (0,sArCornerBoard,T("Corner Type"),1);
//int nCornerBoard = sArCornerBoard.find(sCornerBoard, 0);

PropDouble dDepth (0, U(1), T("Depth for Post or Mitre"));
PropDouble dRoundCut (1, U(1), T("Depth for the Round Cut"));

if (_bOnInsert) 
{
	showDialogOnce();
	_Element.append(getElement("Select male element Log"));
	_Element.append(getElement("Select female element Log"));
	return;
}

if(_Element.length()!=2)
{
	reportMessage("\n" +T("Wrong number of elements"));
	eraseInstance();
	return;
}

//if (_bOnElementConstructed)

	ElementLog elLogMale=(ElementLog) _Element[0];
	ElementLog elLogFemale=(ElementLog) _Element[1];
	if (!elLogMale.bIsValid() || !elLogFemale.bIsValid()) 
	{
		reportMessage("\n"+ T("No valid elements"));
		eraseInstance();
		return;
	}
	
int nFlag=FALSE;
if (abs(elLogMale.vecX().dotProduct(elLogFemale.vecX()))>0.01)
{
	sCornerBoard.set("Square");
	sCornerBoard.setReadOnly(TRUE);
	nFlag=TRUE;
}

int nCornerBoard = sArCornerBoard.find(sCornerBoard, 0);

//element width
	double dElMaleW=abs(elLogMale.dPosZOutlineBack());
	double dElFemaleW=abs(elLogFemale.dPosZOutlineBack());

	//Get the log courses from the ElementLog
	LogCourse lgCoursesMale[] = elLogMale.logCourses();
	int a=lgCoursesMale.length();
	LogCourse lgCoursesFemale[] = elLogFemale.logCourses();
	int b=lgCoursesFemale.length();
	
	if (lgCoursesMale.length()!=lgCoursesFemale.length())
	{
		reportMessage("\n"+ T("The two walls need to have the same qty of courses ") + scriptName());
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
		reportMessage("\n"+ T("The walls are parallel"));
		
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

	//ptExteriorSide.vis(1);
	//ptExteriorSideFlp.vis(1);
	//ptExterior.vis(1);
	//ptInterior.vis(2);
	
	Vector3d vecXMale=elLogMale.vecX();
	Vector3d vecXFemale=elLogFemale.vecX();
	if (vecXMale.dotProduct(ptInterior-ptCenMale)<0)
		vecXMale=-vecXMale;
	if (vecXFemale.dotProduct(ptInterior-ptCenFem)<0)
		vecXFemale=-vecXFemale;

	_Pt0=ptInterior;
	
	//vecXMale.vis(_Pt0, 1);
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
	else if (nCornerBoard==1 || nCornerBoard==2 || nCornerBoard==3)
	{
		//Mitre
		ptCutBoard=ptInterior+vecXMale*dDepth+vecXFemale*dDepth;
		ptCutBoardFlp=ptInterior+vecXFemale*dDepth+vecXMale*dDepth;
		ptCutBoardExterior=ptExteriorSide+vecXMale*dDepth-vecXFemale*dDepth;
		ptCutBoardExteriorFlp=ptExteriorSideFlp+vecXFemale*dDepth-vecXMale*dDepth;
	}
	ptCutBoard.vis(1);
	//ptCutBoardFlp.vis(1);
	//ptCutBoardExterior.vis(1);
	//ptCutBoardExteriorFlp.vis(1);
	
	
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
	//vecCutX.vis(_Pt0, 2);

	Vector3d vecCutZ=elLogMale.vecY().crossProduct(vecCutX);
	vecCutZ.normalize();
	if (vecCutZ.dotProduct(vecXMale)<0)
		vecCutZ=-vecCutZ;
	//vecCutZ.vis(_Pt0, 2);

	Vector3d vecCutXFlp=-vecCutX;
	Vector3d vecCutZFlp=-vecCutZ;

	
	//This are the cuts for made the MITRE
	Cut ctMale(ptCutBoard, vecXMale);
	Cut ctMaleSqr(ptCutBoard, elLogFemale.vecZ());		//Square
	Cut ctMaleFlp(ptCutBoardFlp, vecXFemale);
	Cut ctMaleFlpSqr(ptCutBoardFlp, elLogMale.vecZ());	//Square
	
	DoubleCut dcMale(ptCutBoardExterior, elLogFemale.vecZ(), ptCutBoardExterior, elLogMale.vecZ()); // constructor with 2 points and 2 vectors
	DoubleCut dcMaleFlp(ptCutBoardExteriorFlp, elLogFemale.vecZ(), ptCutBoardExteriorFlp, elLogMale.vecZ()); // constructor with 2 points and 2 vectors
	
	SolidSubtract sosuFemale(Body(ptCutBoardExterior, vecXMale, -vecXFemale, elLogMale.vecY(), dDepth2*2, (ptCutBoardExterior-_Pt0).length(), U(200), 0, 1, 1 ));
	//sosuFemale.cuttingBody().vis();
	SolidSubtract sosuFemaleFlp(Body(ptCutBoardExteriorFlp, vecXFemale, -vecXMale, elLogMale.vecY(), dDepth2*2, (ptCutBoardExteriorFlp-_Pt0).length(), U(200), 0, 1, 1 ));
	
	BeamCut bcMale(ptInterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(500), U(5), 0, 0, 1);
	BeamCut bcMaleFlp(ptInterior, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(20), U(500), U(5), 0, 0, 1);
	//bcMale.cuttingBody().vis();

	BeamCut bcMaleMitreExterior(ptCutBoardExterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(5), U(500), U(20), -1, 0, 0);
	BeamCut bcMaleMitreExteriorFlp(ptCutBoardExteriorFlp, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(5), U(500), U(20), 1, 0, 0);
	//bcMaleMitreExterior.cuttingBody().vis();
	
	BeamCut bcMaleMitre(ptCutBoardExterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(500), U(5), 1, 0, -1);
	BeamCut bcMaleMitreFlp(ptCutBoardExteriorFlp, vecCutXFlp, elLogMale.vecY(), -vecCutZFlp, U(20), U(500), U(5), -1, 0, 1);
	//bcMaleMitreFlp.cuttingBody().vis();

	BeamCut bcFemaleMitre(ptCutBoard, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(500), U(5), 1, 0, -1);
	BeamCut bcFemaleMitreFlp(ptCutBoardFlp, vecCutXFlp, elLogMale.vecY(), vecCutZFlp, U(20), U(500), U(5), -1, 0, -1);
	//bcFemaleMitreFlp.cuttingBody().vis();
	
	BeamCut bcFemale(ptCutBoard, vecXFemale, elLogFemale.vecY(), -vecXMale, dLen, U(500), U(5), 1, 0, 1);
	BeamCut bcFemaleFlp(ptCutBoardFlp, vecXMale, elLogMale.vecY(), -vecXFemale, dLen, U(500), U(5), 1, 0, 1);
	//bcFemale.cuttingBody().vis();
	
	if (nCornerBoard==3)
	{
		bcFemale.transformBy(-vecXFemale*dDepth);
		bcFemaleFlp.transformBy(-vecXMale*dDepth);
	}
	

	BeamCut bcMaleRound(ptExteriorSide-vecXFemale*dRoundCut, vecXFemale, elLogFemale.vecY(), -vecXMale, U(10), U(500), dDepth*2, 1, 0, -1);
	BeamCut bcMaleRoundFlp(ptExteriorSideFlp-vecXMale*dRoundCut, vecXMale, elLogMale.vecY(), -vecXFemale, U(10), U(500), dDepth*2, 1, 0, -1);
	//bcMaleRound.cuttingBody().vis();
	//bcMaleRoundFlp.cuttingBody().vis();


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

Body bdValid (ptInterior, vecXMale, elLogMale.vecY(), vecXFemale, U(3), U(200), U(3), 0, 1, 0);
bdValid.vis();

//////// code to find the correct label
String strhandle = _ThisInst.handle();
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


LineSeg ls(ptInterior, ptExterior);
Point3d ptDraw = ls.ptMid();
double dTongueSize=abs(vecXFemale.dotProduct(ptInterior-ptExterior));
if (nFlag)
	dTongueSize=abs((ptInterior-ptExterior).length());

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
		reportNotice("\n"+ T(" No beam valid on log "+i));
	}
	else
	{
		int posMale=0;
		int posFemale=0;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
		BeamCut bcTongues(ptShape, vecXFemale, elLogFemale.vecY(), -vecXMale, dTongueSize*1.1, U(2), dTongueSize*1.1, 0, 1, 0);
		//bcTongues.cuttingBody().vis();
		//bmFemale[posFemale].addTool(bcTongues, 0);
		//bmMale[posMale].addTool(bcTongues, 0);

		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		
		if (nFlag)
				if (MaleSide=="L")
					mapMale.setString(MaleNotch, "__NP;"+strhandle); //LM NP3
				else
					mapMale.setString(MaleNotch, "__NP;"+strhandle); //RM NP4
		else
			mapMale.setString(MaleNotch, MaleSide+"M");
		
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		
		if (nFlag)
			if (FemaleSide=="L")
				mapFemale.setString(FemaleNotch, "__NP2;"+strhandle);//LF NP1
			else
				mapFemale.setString(FemaleNotch, "__NP2;"+strhandle);//RF NP2
		else
			mapFemale.setString(FemaleNotch, FemaleSide+"F");
		
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);

		if (nCornerBoard==0)
		{
			if (nFlag)
			{
				bmMale[posMale].addTool(ctMaleSqr, 1);
				bmMale[posMale].addTool(dcMale);
				bmFemale[posFemale].addTool(sosuFemale);
			}
			else
			{
				//Square 90 degrees
				bmMale[posMale].addTool(ctMale, 1);
				bmMale[posMale].addTool(bcMaleRound, 0);
				bmFemale[posFemale].addTool(bcFemale);
			}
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
		else if (nCornerBoard==2)
		{
			//Mitre Left
			bmMale[posMale].addTool(ctMale, 1);
			bmMale[posMale].addTool(bcMale, 0);
			bmMale[posMale].addTool(bcMaleRound, 0);
			//bmLgCMale[posMale].addTool(bcMaleMitreExterior,0);
		
			bmFemale[posFemale].addTool(bcFemaleMitre, 0);
			bmFemale[posFemale].addTool(bcFemale, 0);
		}
		else if (nCornerBoard==3)
		{
			//Mitre Right
			bmMale[posMale].addTool(ctMale, 1);
			//bmLgCMale[posMale].addTool(bcMale, 0);
			//bmLgCMale[posMale].addTool(bcMaleRound, 0);
			bmMale[posMale].addTool(bcMaleMitreExterior,0);
		
			//bmLgCFemale[posFemale].addTool(bcFemaleMitre, 0);
			bmFemale[posFemale].addTool(bcMaleMitre, 0);
			bmFemale[posFemale].addTool(bcFemale, 0);
		}
	}
}

/////// Cuts to the odd courses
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
		reportNotice("\n"+ T("No beam valid on log "+i));
	}
	else
	{
		int posMale=0;
		int posFemale=0;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
		BeamCut bcTongues(ptShape, vecXMale, elLogMale.vecY(), vecXFemale, dTongueSize*1.1, U(2), dTongueSize*1.1, 0, 1, 0);
		//bcTongues.cuttingBody().vis();
		//bmMale[posFemale].addTool(bcTongues, 0);
		//bmFemale[posMale].addTool(bcTongues, 0);

		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");

		if (nFlag)
			if (MaleSide=="L")
				mapMale.setString(MaleNotch, "__NP2;"+strhandle); //LF NP1
			else
				mapMale.setString(MaleNotch, "__NP2;"+strhandle); //RF NP2
		else
			mapMale.setString(MaleNotch, MaleSide+"F");
	
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		
		if (nFlag)
			if (FemaleSide=="L")
				mapFemale.setString(FemaleNotch, "__NP;"+strhandle); //LM NP3
			else
				mapFemale.setString(FemaleNotch, "__NP;"+strhandle); //RM NP4
		else
			mapFemale.setString(FemaleNotch, FemaleSide+"M");
			
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);

		if (nCornerBoard==0)
		{
			if (nFlag)
			{
				bmFemale[posFemale].addTool(ctMaleFlpSqr, 1);
				bmFemale[posFemale].addTool(dcMaleFlp);
				bmMale[posMale].addTool(sosuFemaleFlp);
			}
			else
			{
				//Square 90 degrees
				bmFemale[posFemale].addTool(ctMaleFlp, 1);
				bmFemale[posFemale].addTool(bcMaleRoundFlp, 0);
				bmMale[posMale].addTool(bcFemaleFlp);
			}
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
		else if (nCornerBoard==2)
		{
			//Mitre Left
			bmFemale[posFemale].addTool(ctMaleFlp, 1);
			bmFemale[posFemale].addTool(bcMaleFlp, 0);
			bmFemale[posFemale].addTool(bcMaleRoundFlp, 0);
			//bmFemale[posFemale].addTool(bcMaleMitreExteriorFlp,0);
		
			bmMale[posMale].addTool(bcFemaleMitreFlp, 0);
			bmMale[posMale].addTool(bcFemaleFlp, 0);
		}
		else if (nCornerBoard==3)
		{
			//Mitre Rigth
			bmFemale[posFemale].addTool(ctMaleFlp, 1);
			//bmLgCFemale[posFemale].addTool(bcMaleFlp, 0);
			//bmLgCFemale[posFemale].addTool(bcMaleRoundFlp, 0);
			bmFemale[posFemale].addTool(bcMaleMitreExteriorFlp,0);
			
			//bmLgCMale[posMale].addTool(bcFemaleMitreFlp, 0);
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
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
HH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`












#End
