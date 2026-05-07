#Version 7
#BeginDescription
v: 1.2 End cuts fixed  Date: 04/Apr/2007  Modyfy by: Roberto Hallo (rh@hsb-cad.com)
v: 1.1 bugfix  Date: 22/Mar/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 Initial Version  Date: 14/Mar/2007  Author: Alberto Jena (aj@hsb-cad.com)








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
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
	_Element.append(getElement("Select Log Wall"));
	_Element.append(getElement("Select Stud Wall"));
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


	ElementLog elLog=(ElementLog) _Element[0];
	ElementWallSF elSF= (ElementWallSF) _Element[1];

	if (!elLog.bIsValid() || !elSF.bIsValid()) 
	{
		reportMessage("\n No valid elements");
		eraseInstance();
		return;
	}

	double dElMaleW=abs(elLog.dPosZOutlineBack());
	double dElFemaleW=abs(elSF.dPosZOutlineBack());
	
		//male
	PLine plElMale(elLog.plEnvelope());
	double dHMale=abs(elLog.vecY().dotProduct(plElMale.ptStart()-plElMale.ptMid()));
		//female
	PLine plElFemale(elSF.plEnvelope());
	double dHFemale=abs(elSF.vecY().dotProduct(plElFemale.ptStart()-plElFemale.ptMid()));

	
	Beam bmMale[]=elLog.beam();
	Beam bmFemale[]=elSF.beam();

	//Get the log courses from the ElementLog
	LogCourse lgCoursesMale[] = elLog.logCourses();
	int a=lgCoursesMale.length();
	
	//LogCourse lgCoursesFemale[] = elSF.logCourses();
	//int b=lgCoursesFemale.length();
	
	int arNZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	int nZoneFemale=0;
	Point3d ptSF;
	for (int i=0; i<arNZone.length(); i++)
	{
		ElemZone elZoneFemale=elSF.zone(arNZone[i]);
		if (elZoneFemale.code()=="HSB-PL14")
		{
			
			nZoneFemale=arNZone[i];
			ptSF=elZoneFemale.ptOrg()+elSF.vecZ()*dDepthMale;
		}
	}
	ptSF.vis();

//	elLog.ptOrg().vis(7);
//	elSF.ptOrg().vis(7);
	
	Line lnMaleFront (elLog.ptOrg(), elLog.vecX());
	//lnMaleFront .vis(1);
	Line lnMaleBack (elLog.ptOrg()-elLog.vecZ()*dElMaleW, elLog.vecX());
	//lnMaleBack.vis(1);
	
	Line lnFemaleFront (ptSF, elSF.vecX());
	//lnFemaleFront .vis(3);
	Line lnFemaleBack (elSF.ptOrg()-elSF.vecZ()*dElFemaleW, elSF.vecX());
	//lnFemaleBack .vis(3);
	
	//Outline Walls os the elements
	PLine plFemale= elSF.plOutlineWall();
	PLine plMale= elLog.plOutlineWall();
	
	//Extreme Vertex
	Point3d ptVerFem[]=plFemale.vertexPoints(TRUE);
	Point3d ptVerMa[]=plMale.vertexPoints(TRUE);

	Point3d ptCenFem;
	ptCenFem.setToAverage(ptVerFem);
	Line lnCenFem(ptCenFem,elSF.vecX());
	ptCenFem.vis(2);
	
	Point3d ptCenMale;
	ptCenMale.setToAverage(ptVerMa);
	Line lnCenMa(ptCenMale,elLog.vecX());
	ptCenMale.vis(1);
	
	_Pt0=lnCenMa.closestPointTo(lnCenFem);
	
	//vector orientation
	
	//Vectors Pointing to the connection
	Vector3d vecXMale=elLog.vecX();
	Vector3d vecXFemale=elSF.vecX();
	if (vecXMale.dotProduct(_Pt0-ptCenMale)<0)
		vecXMale=-vecXMale;
	if (vecXFemale.dotProduct(_Pt0-ptCenFem)<0)
		vecXFemale=-vecXFemale;
		
	//interior / esterior points		
	Point3d ptExt = lnMaleFront .closestPointTo(lnFemaleFront );
	Point3d ptInt = lnMaleBack .closestPointTo(lnFemaleBack );
	ptInt.vis(4);
	ptExt.vis(3);
	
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
	ptBmMalePos=ptExt;
	ptBmFemalePos=ptExt-elSF.vecZ()*dDepthFemale+elSF.vecZ()*dWidthFemale;
}
else
{
	//angled walls
	ptBmMalePos=ptExt;
	ptBmFemalePos=ptExt;
}

	//ptBmMalePos.vis(1);
	//ptBmFemalePos.vis(2);
	
	//vector Interior
	Vector3d vecInterior(ptInt-ptExt );
	vecInterior.normalize();
	
	Vector3d vecIntDir(vecInterior.crossProduct(elLog.vecY()));
	vecIntDir.normalize();
	vecIntDir.vis(_Pt0,6);
	
	if(vecXMale.dotProduct(vecIntDir)<0)
		vecIntDir=-vecIntDir;
		
if(elSF.vecZ().dotProduct(vecXMale)<0)
{
	vecXMale = -vecXMale;
	
}


if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
	//Male Beam creation
	Beam bmMaleBm;
	bmMaleBm.dbCreate(ptBmMalePos, elSF.vecY(), vecXFemale, -elSF.vecZ(), dHMale, dWidthMale, dDepthMale, 1, -1, 1) ;
	bmMaleBm.setColor(32);
	bmMaleBm.assignToElementGroup(elSF,TRUE,0,'E');
	
	//Female Beam creation
	Beam bmFemaleBm;
	bmFemaleBm.dbCreate(ptBmFemalePos, elLog.vecY(), vecXMale, -elLog.vecZ(), dHFemale, dWidthFemale, dDepthFemale, 1, -1, 1) ;
	bmFemaleBm.setColor(32);
	bmFemaleBm.assignToElementGroup(elLog,TRUE,0,'E');

	
	if (nFlagCut)
	{
		//Cut Male beam 
		Cut ct(ptBmMalePos,-vecIntDir);
		bmMaleBm.addToolStatic(ct);

		//Cut Female beam 
		Cut ctF(ptBmFemalePos,vecIntDir);
		bmFemaleBm.addToolStatic(ctF);
	}
		
	dxaout("Corner Board", "Corner Board"); // sets the key, value couple in the DXA of the entity
}
	
	//////////////
	//intersection Male logs with beams
	
	Body bdMaleIntersection(ptBmMalePos,-vecXMale,elLog.vecY(),elLog.vecZ(), U(4),dHMale*3,U(5),1,0,0);
	bdMaleIntersection.vis(3);

	//Male valid to be cut
	Beam bmMaleValid1[0];
	
	Beam bmLogMale[]=elLog.beam();
	
	for (int i=0; i<bmLogMale.length(); i++)
		if (bmLogMale[i].envelopeBody(TRUE, TRUE).hasIntersection(bdMaleIntersection))
			bmMaleValid1.append(bmLogMale[i]);	
				
	//intersection Male logs with beams
	Body bdFemaleIntersection(ptBmFemalePos,-vecXFemale, elSF.vecY(),elSF.vecZ(),U(6),dHFemale*3,U(20),1,0,0);
	bdFemaleIntersection.vis(3);

	//Female valid to be cut
	Beam bmFemaleValid1[0];
	
	GenBeam gnBeam[]=elSF.genBeam(nZoneFemale);
	Beam bmLogFemale[0];
	for (int i=0; i<gnBeam.length(); i++)
	{
		Beam bmAux=(Beam) gnBeam[i];
		if (bmAux.bIsValid())
		{
			bmLogFemale.append(bmAux);
		}
	}
	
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

if ((ptCenMale-ptInt).dotProduct(elLog.vecX())<0)
{
	MaleSide="R";
	MaleNotch="NOTCH_2";
}
	
if ((ptCenFem-ptInt).dotProduct(elSF.vecX())<0)
{
	FemaleSide="R";
	FemaleNotch="NOTCH_2";
}

	//cutting male Logs
	//Vector Cuting Reference
	Vector3d vecCutRef(vecInterior.crossProduct(elSF.vecY()));
	if(vecCutRef.dotProduct(vecXMale)>0)
	{
		vecCutRef=-vecCutRef;
	}
	
	vecCutRef.vis(ptExt ,6);
	
	//Adding key to log map
if (abs(vecXMale.dotProduct(vecXFemale))<0.01)
{
	for(int k=0;k<bmMaleValid1.length();k++)
	{
		Map mapMale= bmMaleValid1[k].subMap("AMERLINK");
		mapMale.setString(MaleNotch, "SN");
		bmMaleValid1[k].setSubMap("AMERLINK", mapMale);
		
		BeamCut bcMale(ptBmFemalePos,elLog.vecY(), vecXMale, elLog.vecZ(), dHMale*3, dWidthFemale, dDepthFemale*2, 0, -1, 0);
		//bcMale.cuttingBody().vis(1);
		bmMaleValid1[k].addTool(bcMale);
	}
	
	//cutting female Logs
	for(int k=0;k<bmFemaleValid1.length();k++)
	{
		Map mapFemale= bmFemaleValid1[k].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, "SN");
		bmFemaleValid1[k].setSubMap("AMERLINK", mapFemale);

		BeamCut bcFemale(ptBmMalePos, elSF.vecY(), vecXFemale, -elSF.vecZ(), dHFemale*3, dWidthMale*2, dDepthMale*3, 1, 0, 0);
		bcFemale.cuttingBody().vis();
		bmFemaleValid1[k].addTool(bcFemale);
	}

}
else
{
	Vector3d vecToCut = _ZW.crossProduct(vecIntDir);
	Line lnToCut (ptExt,vecToCut);
	Line lnSheetOrg (elSF.zone(nZoneFemale).ptOrg(),elSF.vecX());
	Point3d ptToCut = lnToCut.closestPointTo(lnSheetOrg);
	ptToCut.vis();
	for(int k=0;k<bmMaleValid1.length();k++)
	{
		Map mapMale= bmMaleValid1[k].subMap("AMERLINK");
		mapMale.setString(MaleNotch, "SN");
		bmMaleValid1[k].setSubMap("AMERLINK", mapMale);
		
		BeamCut bcMale(ptBmFemalePos,elLog.vecY(), vecXMale, elLog.vecZ(), dHMale*3, dWidthFemale*2, dDepthFemale*2, 0, 0, 0);
		//bcMale.cuttingBody().vis(1);
		bmMaleValid1[k].addTool(bcMale);
		
		//Cut Log Walls
		Cut ctAngled (ptToCut, -vecXFemale);
		bmMaleValid1[k].addTool(ctAngled);
	}
	
	//cutting female Logs
	for(int k=0;k<bmFemaleValid1.length();k++)
	{
		Map mapFemale= bmFemaleValid1[k].subMap("AMERLINK");
		mapFemale.setString(FemaleNotch, "SN");
		bmFemaleValid1[k].setSubMap("AMERLINK", mapFemale);

		BeamCut bcFemale(ptBmMalePos, elSF.vecY(), vecXFemale, -elSF.vecZ(), dHFemale*3, dWidthMale*2, dDepthMale*4, 1, 0, 0);
		//bcFemale.cuttingBody().vis();
		bmFemaleValid1[k].addTool(bcFemale);
	}
			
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
	pl1.addVertex(ptDraw+elLog.vecY()*dSize);
	pl1.addVertex(ptDraw-elLog.vecY()*dSize);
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
