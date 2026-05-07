#Version 7
#BeginDescription
v: 1.3 bugfix on the insert  Date: 06/Mar/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 bugfix on the angle connections  Date: 19/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 special Notch Added   Date: 30/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
v:1.0: initial version (20/Dec/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)
comments :   The log wals should be connected with mitre connection.

//////////COPY RIGHT

/*

*  COPYRIGHT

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

*

* REVISION HISTORY

* ----------------

*




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
Unit (1,"inch");


PropDouble dWidthMale(0, U(5), T("Male Width"));
PropDouble dDepthMale (1, U(1.5), T("Male Depth"));

PropDouble dWidthFemale (2, U(3.5), T("Female Width"));
PropDouble dDepthFemale(3, U(1.5), T("Female Depth"));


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
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

nFlag=_Map.getInt("nFlag");
_Map = Map();


	ElementLog elLogMale=(ElementLog) _Element[0];
	ElementLog elLogFemale=(ElementLog) _Element[1];
	if (!elLogMale.bIsValid() || !elLogFemale.bIsValid()) 
	{
		reportMessage("\n No valid elements");
		eraseInstance();
		return;
	}


	double dElMaleW=abs(elLogMale.dPosZOutlineBack());
	double dElFemaleW=abs(elLogFemale.dPosZOutlineBack());
	
		//male
	PLine plElMale(elLogMale.plEnvelope());
	double dHMale=abs(elLogMale.vecY().dotProduct(plElMale.ptStart()-plElMale.ptMid()));
		//female
	PLine plElFemale(elLogFemale.plEnvelope());
	double dHFemale=abs(elLogFemale.vecY().dotProduct(plElFemale.ptStart()-plElFemale.ptMid()));


	
	Beam bmMale[]=elLogMale.beam();
	Beam bmFemale[]=elLogFemale.beam();

	//Get the log courses from the ElementLog
	LogCourse lgCoursesMale[] = elLogMale.logCourses();
	int a=lgCoursesMale.length();
	LogCourse lgCoursesFemale[] = elLogFemale.logCourses();
	int b=lgCoursesFemale.length();
	
//	if (lgCoursesMale.length()!=lgCoursesFemale.length())
//	{
//		reportMessage("\n The two walls need to have the same courses");
//		return;
//	}
	
//	elLogMale.ptOrg().vis(7);
//	elLogFemale.ptOrg().vis(7);
	
	Line lnMaleFront (elLogMale.ptOrg(), elLogMale.vecX());
	//lnMaleFront .vis(1);
	Line lnMaleBack (elLogMale.ptOrg()-elLogMale.vecZ()*dElMaleW, elLogMale.vecX());
	//lnMaleBack.vis(1);
	
	Line lnFemaleFront (elLogFemale.ptOrg(), elLogFemale.vecX());
	//lnFemaleFront .vis(3);
	Line lnFemaleBack (elLogFemale.ptOrg()-elLogFemale.vecZ()*dElFemaleW, elLogFemale.vecX());
	//lnFemaleBack .vis(3);
	
	//Outline Walls os the elements
	PLine plFemale= elLogFemale.plOutlineWall();
	PLine plMale= elLogMale.plOutlineWall();
	
	//Extreme Vertex
	Point3d ptVerFem[]=plFemale.vertexPoints(TRUE);
	Point3d ptVerMa[]=plMale.vertexPoints(TRUE);

	Point3d ptCenFem;
	ptCenFem.setToAverage(ptVerFem);
	Line lnCenFem(ptCenFem,elLogFemale.vecX());
	ptCenFem.vis(2);
	
	Point3d ptCenMale;
	ptCenMale.setToAverage(ptVerMa);
	Line lnCenMa(ptCenMale,elLogMale.vecX());
	ptCenMale.vis(1);
	
	_Pt0=lnCenMa.closestPointTo(lnCenFem);
	
	
	//vector orientation
	
	//Vectors Pointing to the connection
	Vector3d vecXMale=elLogMale.vecX();
	Vector3d vecXFemale=elLogFemale.vecX();
	if (vecXMale.dotProduct(_Pt0-ptCenMale)<0)
		vecXMale=-vecXMale;
	if (vecXFemale.dotProduct(_Pt0-ptCenFem)<0)
		vecXFemale=-vecXFemale;
	
	
	
	//interior / esterior points		
	Point3d ptExt = lnMaleFront .closestPointTo(lnFemaleFront );
	Point3d ptInt = lnMaleBack .closestPointTo(lnFemaleBack );
	ptInt.vis(4);
	ptExt .vis(3);
	
	if (ptInt.length()<1 || ptExt.length()<1)
	{
		reportMessage("\nThe walls are parallel");
		
		return;
	}

Point3d ptBmMalePos;
Point3d ptBmFemalePos;
int nFlagCut=TRUE;
if (abs(vecXMale.dotProduct(vecXFemale))<0.01)
{
	// 90 degrees
	nFlagCut=FALSE;
	ptBmMalePos=ptExt-vecXFemale*dDepthFemale;
	ptBmFemalePos=ptExt;
}
else
{
	//angled walls
	ptBmMalePos=ptExt;
	ptBmFemalePos=ptExt;
}

	ptBmMalePos.vis(1);
	ptBmFemalePos.vis(2);
	
	//vector Interior
	Vector3d vecInterior(ptInt-ptExt );
	vecInterior.normalize();
	
	Vector3d vecIntDir(vecInterior.crossProduct(elLogMale.vecY()));
	vecIntDir.normalize();
	vecIntDir.vis(_Pt0,6);
	
	if(vecXMale.dotProduct(vecIntDir)<0)
		vecIntDir=-vecIntDir;
	
if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
	//Male Beam creation
	Beam bmMaleBm;
	bmMaleBm.dbCreate(ptBmMalePos, elLogFemale.vecY(), vecXFemale, -elLogFemale.vecZ(), dHMale, dWidthMale, dDepthMale, 1, -1, 1) ;
	bmMaleBm.setColor(32);
	bmMaleBm.assignToElementGroup(elLogFemale,TRUE,0,'E');
	
	//Female Beam creation
	Beam bmFemaleBm;
	bmFemaleBm.dbCreate(ptBmFemalePos, elLogMale.vecY(), vecXMale, -elLogMale.vecZ(), dHFemale, dWidthFemale, dDepthFemale, 1, -1, 1) ;
	bmFemaleBm.setColor(32);
	bmFemaleBm.assignToElementGroup(elLogMale,TRUE,0,'E');
	
	if (nFlagCut)
	{
		//Cut Male beam 
		Cut ct(_Pt0,-vecIntDir);
		bmMaleBm.addToolStatic(ct);

		//Cut Female beam 
		Cut ctF(_Pt0,vecIntDir);
		bmFemaleBm.addToolStatic(ctF);
	}
	
	
	dxaout("Corner Board", "Corner Board"); // sets the key, value couple in the DXA of the entity
}

	
	//////////////
	//intersection Male logs with beams
	
	Body bdMaleIntersection(ptBmMalePos,-vecXMale,elLogMale.vecY(),elLogMale.vecZ(), U(5),dHMale*3,U(4),1,0,0);
	//bdMaleIntersection.vis(3);

	//Male valid to be cut
	Beam bmMaleValid1[0];
	
	Beam bmLogMale[]=elLogMale.beam();
	
	for (int i=0; i<bmLogMale.length(); i++)
		if (bmLogMale[i].envelopeBody(TRUE, TRUE).hasIntersection(bdMaleIntersection))
			bmMaleValid1.append(bmLogMale[i]);	
			
	//intersection Male logs with beams
	
	Body bdFemaleIntersection(ptBmFemalePos,-vecXFemale, elLogFemale.vecY(),elLogFemale.vecZ(),U(5),dHFemale*3,U(4),1,0,0);
	//bdFemaleIntersection.vis(3);

	//Female valid to be cut
	Beam bmFemaleValid1[0];
	
	Beam bmLogFemale[]=elLogFemale.beam();
	for (int i=0; i<bmLogFemale.length(); i++)
		if (bmLogFemale[i].envelopeBody(TRUE, TRUE).hasIntersection(bdFemaleIntersection))
			bmFemaleValid1.append(bmLogFemale[i]);	
		
	if(bmFemaleValid1.length()==0 || bmMaleValid1.length()==0)
	{
		reportMessage("\nThe walls are not constructed");
		return;
	}

//////// code to find the correct label
String MaleSide="L";
String FemaleSide="L";
String MaleNotch="NOTCH_1";
String FemaleNotch="NOTCH_1";

if ((ptCenMale-ptInt).dotProduct(elLogMale.vecX())<0)
{
	MaleSide="R";
	MaleNotch="NOTCH_2";
}
	
if ((ptCenFem-ptInt).dotProduct(elLogFemale.vecX())<0)
{
	FemaleSide="R";
	FemaleNotch="NOTCH_2";
}

	//cutting male Logs
	
	//Vector Cuting Reference
	Vector3d vecCutRef(vecInterior.crossProduct(elLogFemale.vecY()));
	if(vecCutRef.dotProduct(vecXMale)>0)
	{
		vecCutRef=-vecCutRef;
	}
	
	vecCutRef.vis(ptExt ,6);
	
	//Adding key to log map
	
	for(int k=0;k<bmMaleValid1.length();k++)
	{
		Map mapMale= bmMaleValid1[k].subMap("AMERLINK");
		mapMale.setString(MaleNotch, "SN");
		bmMaleValid1[k].setSubMap("AMERLINK", mapMale);
		
		BeamCut bcMale(ptBmFemalePos,elLogMale.vecY(), vecXMale, elLogMale.vecZ(), dHMale*3, dWidthFemale*2, dDepthFemale*2, 0, 0, 0);
		bmMaleValid1[k].addTool(bcMale);
	}
	
	//cutting female Logs
	for(int k=0;k<bmFemaleValid1.length();k++)
	{
		Map mapFemale= bmFemaleValid1[k].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, "SN");
		bmFemaleValid1[k].setSubMap("AMERLINK", mapFemale);

		BeamCut bcFemale(ptBmMalePos, elLogFemale.vecY(), vecXFemale, -elLogFemale.vecZ(), dHFemale*3, dWidthMale*2, dDepthMale*2, 0, 0, 0);
		bmFemaleValid1[k].addTool(bcFemale);
	}
	
	_Pt0=ptExt;	
	//Display something
	double dSize = Unit(25, "mm");
	Vector3d vecDip1=(vecXMale+vecXFemale);
	vecDip1.normalize();
	Vector3d vecDip2=(-vecXMale+vecXFemale);
	vecDip2.normalize();

	Point3d ptDraw = _Pt0;
	Display dspl (1);
	PLine pl1(_ZW);
	PLine pl2(_ZW);
	PLine pl3(_ZW);
	pl1.addVertex(ptDraw+elLogMale.vecY()*dSize);
	pl1.addVertex(ptDraw-elLogMale.vecY()*dSize);
	pl2.addVertex(ptDraw-vecDip1*dSize);
	pl2.addVertex(ptDraw+vecDip1*dSize);
	pl3.addVertex(ptDraw-vecDip2*dSize);
	pl3.addVertex(ptDraw+vecDip2*dSize);

	dspl.draw(pl1);
	dspl.draw(pl2);
	dspl.draw(pl3);


#End
#BeginThumbnail




#End
