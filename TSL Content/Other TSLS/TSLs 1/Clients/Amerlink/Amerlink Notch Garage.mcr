#Version 7
#BeginDescription
v: 1.0 initial version  Date: 19/Apr/2007  Author: Alberto Jena (aj@hsb-cad.com)
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"inch");

String sArCornerBoard[] = {T("None"), T("Inside"),T("OutSide")};
PropString sCornerBoard (0,sArCornerBoard,T("Corner Board Location"),1);
int nCornerBoard = sArCornerBoard.find(sCornerBoard, 0);

PropDouble dCornerDepth (0, U(.75), T("Depth of Corner Board"));
PropDouble dCornerWidthMale (1, U(5), T("Width for Female Corner Board"));
PropDouble dCornerWidthFemale (2, U(4), T("Width for Male Corner Board"));

PropDouble dTenonMaleDepth (3, U(3), T("Male Tenon Length"));
PropDouble dTenonMaleWidth (4, U(1), T("Male Depth Back"));

int nFlag=FALSE;

if (_bOnInsert) 
{
	showDialogOnce();
	_Element.append(getElement("Select male element Log"));
	_Element.append(getElement("Select female element Log"));
	nFlag=TRUE;
	_Map.setInt("nFlag",nFlag);
	return;
}

if(_Element.length()!=2)
{
	reportMessage("\n"+T("Wrong number of elelemts"));
	eraseInstance();
	return;
}

nFlag=_Map.getInt("nFlag");
_Map = Map();

	ElementLog elLogMale=(ElementLog) _Element[0];
	ElementLog elLogFemale=(ElementLog) _Element[1];
	if (!elLogMale.bIsValid() || !elLogFemale.bIsValid()) 
	{
		reportMessage("\n"+T("No valid elements"));
		eraseInstance();
		return;
	}

//element width
	double dElMaleW=abs(elLogMale.dPosZOutlineBack());
	//double dTenonWidthMale =dElMaleW-dTenonMaleWidth;
	double dTenonWidthMale =dTenonMaleWidth;
	double dElFemaleW=abs(elLogFemale.dPosZOutlineBack());
	
	//Get the log courses from the ElementLog
	LogCourse lgCoursesMale[] = elLogMale.logCourses();
	int a=lgCoursesMale.length();
	LogCourse lgCoursesFemale[] = elLogFemale.logCourses();
	int b=lgCoursesFemale.length();
	
	if (lgCoursesMale.length()!=lgCoursesFemale.length())
	{
		reportMessage("\n"+T("The two walls need to have the same courses"));
		eraseInstance();
		return;
	}
	
	Line lnMaleFront (elLogMale.ptOrg(), elLogMale.vecX());
	Line lnMaleBack (elLogMale.ptOrg()-elLogMale.vecZ()*dElMaleW, elLogMale.vecX());
	Point3d ptInterior;
	Point3d ptExterior;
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
	if (abs(elLogMale.vecX().dotProduct(ptInt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptInt[1]-ptCenMale)))
		ptInterior=ptInt[1];
	
	ptExterior=ptExt[1];	
	if (abs(elLogMale.vecX().dotProduct(ptExt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptExt[1]-ptCenMale)))
		ptExterior=ptExt[0];
	
	////////////////////////////////////
	//Check the Interior Location
	
	if ((ptCenMale-ptExterior).length()>(ptCenMale-ptExterior).length())
	{
		Point3d ptIntaux=ptInterior;
		ptInterior=ptExterior;
		ptExterior=ptIntaux;
	}
	
	/////////////////////////////////////
	
	//ptExterior.vis(1);
	//ptInterior.vis(2);
	Vector3d vecXMale=elLogMale.vecX();
	Vector3d vecXFemale=elLogFemale.vecX();
	if (vecXMale.dotProduct(ptInterior-ptCenMale)<0)
		vecXMale=-vecXMale;
	if (vecXFemale.dotProduct(ptInterior-ptCenFem)<0)
		vecXFemale=-vecXFemale;

	_Pt0=ptInterior;
	_Pt0.vis();
	
	if (nCornerBoard!=0 && dCornerDepth<=0)
	{
		reportMessage("\n"+T("The Depth need to be set"));
		return;
	}
	
	
	Cut ctMale(ptInterior+vecXMale*dTenonMaleDepth, vecXMale);
	Cut ctEndFemale(ptExterior, vecXFemale);
	BeamCut bcFemaleTenon(ptInterior+vecXFemale*dTenonWidthMale, vecXFemale, vecXMale, elLogFemale.vecY(), dElMaleW*2, dTenonMaleDepth*2, U(300), 1, 0, 1);
	//bcFemaleTenon.cuttingBody().vis();

	BeamCut bcFemaleMortice(ptInterior+vecXFemale*dTenonWidthMale, vecXFemale, vecXMale, elLogFemale.vecY(), dTenonMaleDepth*2, dElMaleW*2, U(300), -1, 1, 1);
	//bcFemaleMortice.cuttingBody().vis(2);
	
	Point3d ptCutBoard;
	
	//PLine plAux=elLogMale.plEnvelope();
	//plAux.vis(2);
	
	Point3d ptExtremes[] = elLogMale.plEnvelope(ptCenMale).vertexPoints(TRUE);
	double dHeigth=0;
	for (int i=0; i<ptExtremes.length(); i++)
	{
		//ptExtremes[i].vis();
		if (abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]))>dHeigth)
		{
			dHeigth=abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]));
		}
	}

	if (dHeigth<=0)
		return;
	
	int nFlagSide=1; // Flag to locate the cut in the correct place
	
	if (nCornerBoard==1)
	{
		ptCutBoard=ptInterior+vecXFemale*(dCornerDepth)+vecXMale*(dCornerDepth);
	}
	else if (nCornerBoard==2)
	{
		ptCutBoard= ptExterior;
		nFlagSide=0;
	}
	
	BeamCut bcMale (ptCutBoard, vecXMale, elLogMale.vecY(), -vecXFemale, dCornerWidthMale*2, U(300), dCornerDepth*2, 0, 1, nFlagSide);
	//bcMale.cuttingBody().vis(2);
	BeamCut bcFemale (ptCutBoard-vecXFemale*dCornerDepth, vecXFemale, elLogFemale.vecY(), -vecXMale, dCornerWidthFemale*2, U(300), dCornerDepth*2, 0, 1, nFlagSide);
	//bcFemale.cuttingBody().vis(2);

	LineSeg ls(ptInterior, ptExterior);
	Point3d ptDraw = ls.ptMid();
	double dTongueSize=abs(vecXFemale.dotProduct(ptInterior-ptExterior));
	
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
			reportNotice("\n"+T("No beam valid on log "+i));
		}
		else
		{
			int posMale=0;
			int posFemale=0;
			
			Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
			Line ln (ptDraw, elLogFemale.vecY());
			Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
			BeamCut bcTongues(ptShape, vecXMale, elLogMale.vecY(), vecXFemale, dTongueSize, U(2), dTongueSize, 0, 1, 0);
			//bcTongues.cuttingBody().vis();
			bmMale[posFemale].addTool(bcTongues, 0);
			bmFemale[posMale].addTool(bcTongues, 0);
		
		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		mapMale.setString(MaleNotch, MaleSide+"MG");
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, FemaleSide+"FG");
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);
		
			bmMale[posMale].addTool(bcFemaleMortice, 0);//adddddd
			bmMale[posMale].addTool(ctMale, 1);
			bmFemale[posFemale].addTool(bcFemaleTenon, 0);
			bmFemale[posFemale].addTool(ctEndFemale, 1);
		
			if (nCornerBoard==1)
			{
				//Inside
				bmMale[posMale].addTool(bcMale, 0);
				bmFemale[posFemale].addTool(bcFemale, 0);
			}
			else if (nCornerBoard==2)
			{
				bmMale[posMale].addTool(bcMale, 0);
				bmMale[posMale].addTool(bcFemale, 0);
				bmFemale[posFemale].addTool(bcMale, 0);
				bmFemale[posFemale].addTool(bcFemale, 0);
			}
		}
	}
	
	Cut ctFemale(ptInterior+vecXFemale*dTenonMaleDepth, vecXFemale);
	Cut ctEndMale(ptExterior, vecXMale);
	BeamCut bcMaleTenon (ptInterior+vecXMale*dTenonWidthMale, vecXMale, vecXFemale, elLogFemale.vecY(), dElFemaleW*2, dTenonMaleDepth*2, U(300), 1, 0, 1);
	//bcMaleTenon.cuttingBody().vis(2);
	BeamCut bcMaleMortice(ptInterior+vecXMale*dTenonWidthMale, vecXMale, vecXFemale, elLogFemale.vecY(), dTenonMaleDepth*2, dElMaleW*2, U(300), -1, 1, 1);
	//bcMaleMortice.cuttingBody().vis(2);
	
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
			reportNotice("\n"+T("No beam valid on log "+i));
		}
		else
		{
			int posMale=0;
			int posFemale=0;

			Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
			Line ln (ptDraw, elLogFemale.vecY());
			Point3d ptShape = ln.closestPointTo(ptExtr[0]);
	
			BeamCut bcTongues(ptShape, vecXMale, elLogMale.vecY(), vecXFemale, dTongueSize, U(2), dTongueSize, 0, 1, 0);
			//bcTongues.cuttingBody().vis();
			bmMale[posFemale].addTool(bcTongues, 0);
			bmFemale[posMale].addTool(bcTongues, 0);

		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		mapMale.setString(MaleNotch, MaleSide+"FG");
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, FemaleSide+"MG");
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);

			bmMale[posMale].addTool(bcMaleTenon, 0);
			bmMale[posMale].addTool(ctEndMale, 1);
			bmFemale[posFemale].addTool(bcMaleMortice, 0);//adddddd
			bmFemale[posFemale].addTool(ctFemale, 1);
			if (nCornerBoard==1)
			{
				//Inside
				bmMale[posMale].addTool(bcMale, 0);
				bmFemale[posFemale].addTool(bcFemale, 0);
			}
			else if (nCornerBoard==2)
			{
				bmMale[posMale].addTool(bcMale, 0);
				bmMale[posMale].addTool(bcFemale, 0);
				bmFemale[posFemale].addTool(bcMale, 0);
				bmFemale[posFemale].addTool(bcFemale, 0);
			}
		}
	}

if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
	if (nCornerBoard!=0)
	{
		Point3d ptCreate=ptCutBoard;
		if (nCornerBoard==2)
			ptCreate=ptExterior;
		
		Beam bmLeft;
		bmLeft.dbCreate(ptCreate, elLogMale.vecY(), vecXMale,  -vecXFemale, dHeigth, dCornerWidthMale, dCornerDepth, 1, -1, 1);
		bmLeft.setColor(32);
		bmLeft.assignToElementGroup(elLogMale,TRUE,0,'E');

		Beam bmRight;
		//bmRight.dbCreate(ptCreate-vecXFemale*(dCornerDepth), vecXFemale, elLogFemale.vecY(), -vecXMale, dCornerWidthFemale-dCornerDepth, dHeigth, dCornerDepth, -1, 1, 1);
		bmRight.dbCreate(ptCreate-vecXFemale*(dCornerDepth), elLogFemale.vecY(), vecXFemale, -vecXMale, dHeigth, dCornerWidthFemale, dCornerDepth, 1, -1, 1);
		bmRight.setColor(32);
		bmRight.assignToElementGroup(elLogFemale,TRUE,0,'E');
		
		dxaout("Corner Board", "Corner Board"); // sets the key, value couple in the DXA of the entity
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
