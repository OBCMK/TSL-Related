#Version 7
#BeginDescription
v: 1.7 bugfix with labels  Date: 19/Apr/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.6 Add labels to the Logs  Date: 10/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.5 bugFix  Date: 20/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.4 BugFix with plEnvelop  Date: 04/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.3 BugFix  Date: 02/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 solve beam intersection  Date: 25/Aug/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add beams and review the code  Date: 25/Aug/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 22/Aug/2006  Author: Alberto Jena (aj@hsb-cad.com)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 7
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
		mapMale.setString(MaleNotch, MaleSide+"M");
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, FemaleSide+"F");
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
		mapMale.setString(MaleNotch, MaleSide+"F");
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, FemaleSide+"M");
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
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
+`HHHH`****`/_]DH
`


#End
