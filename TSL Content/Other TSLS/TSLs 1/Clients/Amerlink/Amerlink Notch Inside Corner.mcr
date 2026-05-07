#Version 7
#BeginDescription
v: 1.6 Problem with the Tongues Date: 15/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.5 Labels support Date: 31/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.4 Bugfix Date: 23/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.3 Made alternate Date: 12/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 bugfix with plEnvelp Date: 04/Dic/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 bugfix  Date: 02/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 25/Aug/2006  Author: Alberto Jena (aj@hsb-cad.com)







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
Unit (1,"inch");

String sArCornerBoard[] = { T("Mitre"), T("Post")};
PropString sCornerBoard (0,sArCornerBoard,T("Corner Type"),1);
int nCornerBoard = sArCornerBoard.find(sCornerBoard, 0);

PropDouble dPostSize (0, U(1), T("Width and Depth for Post"));
PropDouble dDepth (1, U(1), T("Depth for Mitre"));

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
	reportMessage("\n"+ T("Wrong number of elements"));
	eraseInstance();
	return;
}

if (nCornerBoard==1)
{
	dDepth.set(dPostSize);
	dPostSize.setReadOnly(FALSE);
	dDepth.setReadOnly(TRUE);
}
else
{
	dDepth.setReadOnly(FALSE);
	dPostSize.set(1);
	dPostSize.setReadOnly(TRUE);
}

nFlag=_Map.getInt("nFlag");
_Map = Map();

	ElementLog elLogMale=(ElementLog) _Element[0];
	ElementLog elLogFemale=(ElementLog) _Element[1];
	if (!elLogMale.bIsValid() || !elLogFemale.bIsValid())
	{
		reportMessage("\n"+ T("No valid elements"));
		eraseInstance();
		return;
	}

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
		reportMessage("\n"+ T("The two walls need to have the same qty of courses") + scriptName());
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
		reportMessage("\n"+ T("The walls are parallel"));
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
	
	
	Point3d ptCutBoard=ptInterior+vecXMale*dDepth+vecXFemale*dDepth;
	//ptCutBoard.vis();
	
	Vector3d vecCutX=ptInterior-ptCutBoard;
	vecCutX.normalize();
	Vector3d vecCutZ=vecCutX.crossProduct(elLogMale.vecY());
	vecCutZ.normalize();

	if (vecCutZ.dotProduct(vecXMale)<0)
		vecCutZ=-vecCutZ;

	ptCutBoard.vis();
	vecCutX.vis(ptCutBoard);
	vecCutZ.vis(ptCutBoard);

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

	Cut ctMale(ptCutBoard, vecXMale);
	Cut ctMaleFlp(ptCutBoard, vecXFemale);
	
	BeamCut bcMale(ptInterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 0, 1, 1);
	BeamCut bcMaleFlp(ptInterior, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 0, 1, -1);
	//bcMaleFlp.cuttingBody().vis();
	
	BeamCut bcFemaleMitre(ptCutBoard, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 1, 1, -1);
	BeamCut bcFemaleMitreFlp(ptCutBoard, vecCutX, elLogFemale.vecY(), vecCutZ, U(20), U(200), U(5), 1, 1, 1);
	//bcFemaleMitreFlp.cuttingBody().vis();
	
	BeamCut bcFemale(ptCutBoard, vecXFemale, elLogFemale.vecY(), -vecXMale, U(20), U(200), U(5), 1, 1, 1);
	BeamCut bcFemaleFlp(ptCutBoard, vecXMale, elLogFemale.vecY(), -vecXFemale, U(20), U(200), U(5), 1, 1, 1);
	//bcFemaleFlp.cuttingBody().vis();
	
	Vector3d vecaux= vecXMale.crossProduct(elLogFemale.vecY());
	
	BeamCut bcPostMale(ptCutBoard, vecXMale, elLogFemale.vecY(), vecXFemale, U(dPostSize), U(dHeigth+10), U(dPostSize)*2, -1, 1, -1);
	bcPostMale.cuttingBody().vis();
	
	BeamCut bcPostFemale(ptCutBoard, vecXMale, elLogFemale.vecY(), vecXFemale, U(dPostSize)*2, U(dHeigth+10), U(dPostSize), -1, 1, -1);
	//bcPostFemale.cuttingBody().vis();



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


LineSeg ls(ptInterior, ptExterior);
Point3d ptDraw = ls.ptMid();
double dTongueSize=abs(vecXFemale.dotProduct(ptInterior-ptExterior));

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
		reportNotice("\n"+ T("No beam valid on log "+i));
	}
	else
	{
	
		int posMale=0;
		int posFemale=0;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);

		BeamCut bcTongues(ptShape , vecXFemale, elLogFemale.vecY(), -vecXMale, dTongueSize*2, U(2), dTongueSize*2, 0, 1, 0);
		//bmFemale[posFemale].addTool(bcTongues, 0);
		//bmMale[posMale].addTool(bcTongues, 0);

		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		
		if (MaleSide=="L")
			mapMale.setString(MaleNotch, "3"); //LM
		else
			mapMale.setString(MaleNotch, "4"); //RM
		
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		if (FemaleSide=="L")
			mapFemale.setString(FemaleNotch, "1");//LF
		else
			mapFemale.setString(FemaleNotch, "2");//RF
			
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);

		if (nCornerBoard==0)
		{
			//Mitre
			bmMale[posMale].addTool(bcMale, 0);
			bmMale[posMale].addTool(ctMale, 1);
			
			bmFemale[posFemale].addTool(bcFemaleMitre, 0);
			bmFemale[posFemale].addTool(bcFemale, 0);
		}
		else if (nCornerBoard==1)
		{
			//Butt Post
			bmMale[posMale].addTool(bcPostMale);
			bmFemale[posFemale].addTool(bcPostFemale);
			bmMale[posMale].addTool(ctMale, 1);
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
		reportNotice("\n"+ T("No beam valid on log "+i));
	}
	else
	{
		int posMale=0;
		int posFemale=0;
	
		Point3d ptExtr[]=bmLgCFemale[posFemale].envelopeBody().extremeVertices(-elLogFemale.vecY());
		Line ln (ptDraw, elLogFemale.vecY());
		Point3d ptShape = ln.closestPointTo(ptExtr[0]);

		BeamCut bcTongues(ptShape , vecXFemale, elLogFemale.vecY(), -vecXMale, dTongueSize*2, U(2), dTongueSize*2, 0, 1, 0);
		//bmFemale[posFemale].addTool(bcTongues, 0);
		//bmMale[posMale].addTool(bcTongues, 0);


		//Adding key to log map
		Map mapMale= bmMale[posMale].subMap("AMERLINK");
		
		if (MaleSide=="L")
			mapMale.setString(MaleNotch, "1"); //LF
		else
			mapMale.setString(MaleNotch, "2"); //RF
			
		bmMale[posMale].setSubMap("AMERLINK", mapMale);

		Map mapFemale= bmFemale[posFemale].subMap("AMERLINK");
		if (FemaleSide=="L")
			mapFemale.setString(FemaleNotch, "3"); //LM
		else
			mapFemale.setString(FemaleNotch, "4"); //RM
		bmFemale[posFemale].setSubMap("AMERLINK", mapFemale);


		if (nCornerBoard==0)
		{
			//Mitre
			bmFemale[posMale].addTool(bcMaleFlp, 0);
			bmFemale[posMale].addTool(ctMaleFlp, 1);
			
			bmMale[posFemale].addTool(bcFemaleMitreFlp, 0);
			bmMale[posFemale].addTool(bcFemaleFlp, 0);
		}
		else if (nCornerBoard==1)
		{
			//Butt Post
			
			bmFemale[posMale].addTool(bcPostFemale);
			bmMale[posFemale].addTool(bcPostMale);
			bmFemale[posMale].addTool(ctMaleFlp, 1);
			bmMale[posFemale].addTool(bcFemaleFlp, 0);
		}
	}
}

if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
	if (nCornerBoard==1)
	{
		Beam bmPost;
		bmPost.dbCreate(ptCutBoard, elLogFemale.vecY(), vecXFemale, vecXMale, U(dHeigth), U(dPostSize), U(dPostSize), 1, -1, -1);
		bmPost.setColor(32);
		bmPost.assignToElementGroup(elLogMale,FALSE,0,'E');
		bmPost.assignToElementGroup(elLogFemale,FALSE,0,'E');
		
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
