#Version 7
#BeginDescription
v: 1.3 bugfix on the angle connections  Date: 19/Feb/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 change orientation of the trims vertors   Date: 05/Feb/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 bugfix   Date: 02/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v:1.0: initial version (20/Dec/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com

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
// Automatically saved contents for tsl
// Date & time: Friday, February 02, 2007 2:06:38 PM

Unit (1,"inch");

PropDouble dWidthMale(0, U(5), T("Male Width"));
PropDouble dDepthMale (1, U(1.5), T("Male Depth"));

PropDouble dWidthFemale (2, U(3.5), T("Female Width"));
PropDouble dDepthFemale(3, U(1.5), T("Female Depth"));

double dWidth= U(4);
double dHeight= U(7.5);

int nFlag=FALSE;

/////////////////////////////////
if (_bOnInsert) 
{
	showDialogOnce();
	_Element.append(getElement("Select male element Log"));
	_Element.append(getElement("Select female element Log"));
	nFlag=TRUE;
	_Map.setInt("nFlag",nFlag);
	//_Map.setInt("bDoExecute", TRUE);
	return;
}

if(_Element.length()!=2)
{
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

ElementWallSF elMale = (ElementWallSF) _Element[0];
ElementWallSF elFemale = (ElementWallSF) _Element[1];
if (!elMale.bIsValid() || !elFemale.bIsValid()) { 
	eraseInstance();
	return;
}

/////////////////////////////////

if(_Element.length()!=2)
{
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

nFlag=_Map.getInt("nFlag");
_Map = Map();

int arNZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
int nZoneMale=0;
int nZoneFemale=0;

Point3d ptZnMale;
Point3d ptZnFemale;

Beam bmMale[0];
Beam bmFemale[0];

//elements Height
//male
PLine plElMale(elMale.plEnvelope());
double dHMale=abs(elMale.vecY().dotProduct(plElMale.ptStart()-plElMale.ptMid()));

//female
PLine plElFemale(elFemale.plEnvelope());
double dHFemale=abs(elFemale.vecY().dotProduct(plElFemale.ptStart()-plElFemale.ptMid()));

Point3d ptMaVec;
Point3d ptFeVec;
//sheet special
for (int i=0; i<arNZone.length(); i++)
{
	ElemZone elZoneMale=elMale.zone(arNZone[i]);
	if (elZoneMale.code()=="HSB-PL14")
	{
		nZoneMale=arNZone[i];
		
		ptZnMale=elZoneMale.ptOrg();
		bmMale=elMale.beam();	
		
		ptMaVec=ptZnMale-elMale.vecZ()*U(4);
	}
	ElemZone elZoneFemale=elFemale.zone(arNZone[i]);
	if (elZoneFemale.code()=="HSB-PL14")
	{
		
		nZoneFemale=arNZone[i];
		ptZnFemale=elZoneFemale.ptOrg();
		bmFemale=elFemale.beam();
		
		ptFeVec=ptZnFemale-elFemale.vecZ()*U(4);
	}
}

//Outline Walls os the elements
PLine plFemale= elFemale.plOutlineWall();
PLine plMale= elMale.plOutlineWall();
	
//Extreme Vertex
Point3d ptVerFem[]=plFemale.vertexPoints(TRUE);
Point3d ptVerMa[]=plMale.vertexPoints(TRUE);

Point3d ptCenFem;
ptCenFem.setToAverage(ptVerFem);
//ptCenFem.vis(2);
	
Point3d ptCenMale;
ptCenMale.setToAverage(ptVerMa);
//ptCenMale.vis(1);



Line lnVecMa(ptMaVec,elMale.vecX());
Line lnVecFe(ptFeVec,elFemale .vecX());

Point3d ptVecDef=lnVecMa.closestPointTo(lnVecFe);
ptVecDef.vis(3);

Line lnElMale(ptZnMale,elMale.vecX());
Line lnElFemale (ptZnFemale,elFemale .vecX());

Point3d ptCut = lnElMale.closestPointTo(lnElFemale);

_Pt0=ptCut;

ElemZone elZM=elMale.zone(nZoneMale);
ElemZone elZF=elFemale.zone(nZoneFemale);

CoordSys csZM=elZM.coordSys();
Vector3d vxM=csZM.vecX();
Vector3d vyM=csZM.vecY();
Vector3d vzM=csZM.vecZ();
Point3d ptZoMale=csZM.ptOrg();

CoordSys csZF=elZF.coordSys();
Vector3d vxF=csZF.vecX();
Vector3d vyF=csZF.vecY();
Vector3d vzF=csZF.vecZ();
Point3d ptZoFemale=csZF.ptOrg();

//Vectors Pointing to the connection
Vector3d vecXMale=elMale.vecX();
Vector3d vecXFemale=elFemale.vecX();
if (vecXMale.dotProduct(ptCut-ptCenMale)<0)
	vecXMale=-vecXMale;
if (vecXFemale.dotProduct(ptCut-ptCenFem)<0)
	vecXFemale=-vecXFemale;

//_Pt0.vis(1);

//PLine plMale=elMale.plOutlineWall();
//PLine plFemale=elFemale.plOutlineWall();

//Point3d ptBaseMale=plMale.closestPointTo(_Pt0);
//Point3d ptBaseFemale=plFemale.closestPointTo(_Pt0);
//ptBaseMale=lnMale.closestPointTo(ptBaseMale);
//ptBaseFemale=lnFemale.closestPointTo(ptBaseFemale);

//ptBaseMale.vis(3);
//ptBaseFemale.vis(3);

//Line Ln1 (ptBaseMale, vxM);
//Line Ln2 (ptBaseFemale, vxF);
//Point3d ptCut = Ln1.closestPointTo(Ln2);

//ptCut.vis(2);

//Vector3d vecXM=ptCut-ptBaseMale;
//vecXM.normalize();
//vecXM.vis(_Pt0,1);
//if (vxM.dotProduct(vecXM)<0)
//	vxM=-vxM;
//vxM.vis(_Pt0,3); 	
//Vector3d vecXF=ptBaseFemale-ptCut;
//vecXF.normalize();
//vecXF.vis(_Pt0,1);
//if (vxF.dotProduct(vecXF)<0)
//	vxF=-vxF;
	
double dLength=0;
if (dHFemale<dHMale)
	dLength=dHFemale;
else
	dLength=dHMale;


double dAngle= vxF.angleTo(vxM);

if(abs(vecXFemale.dotProduct(vecXMale))<0.01)
{
	Point3d ptStrchFemale=_Pt0-vecXFemale*dWidthFemale;
	//Point3d ptStrchFemale=_Pt0;
	ptStrchFemale.vis(7);
	//ptStrchFemale=bmFemalePos.ptCen()+vxF*dWidthFemale*.5;

	//Male beam insert point
	//Point3d ptMaleInsertPt=_Pt0+elFemale.vecZ()*dDepthFemale;
	//ptMaleInsertPt.vis(6);
	
	Point3d ptStrchMale=_Pt0-vecXMale*(dWidthMale-dDepthFemale);
	//Point3d ptStrchMale=ptMaleInsertPt-vxM*dWidthMale;
	ptStrchMale.vis(1);
	//ptStrchMale=bmMalePos.ptCen()-vxM*dWidthMale *.5;

	if (_bOnElementConstructed==TRUE || nFlag==TRUE)
	{
		Beam bmFemalePos;
		bmFemalePos.dbCreate(_Pt0+vecXFemale*dDepthFemale, elFemale.vecY(), vecXFemale, elFemale.vecZ(), dLength, dWidthMale, dDepthMale, 1, -1, 1);
		bmFemalePos.setColor(32);
		//_Map.setEntity("bmFemalePos",bmFemalePos);
		bmFemalePos.assignToElementGroup(elFemale,TRUE,0,'E');
		
		Beam bmMalePos;
		bmMalePos.dbCreate(_Pt0, elMale.vecY(), vecXMale, elMale.vecZ(), dLength, dWidthFemale, dDepthFemale, 1, -1, 1);
		bmMalePos.setColor(32);
		//_Map.setEntity("bmMalePos", bmMalePos);
		//stretch male point
		bmMalePos.assignToElementGroup(elMale, TRUE, 0, 'E');
	}
	

	//central  body intersection
	Body bdIntersection(_Pt0, vxM,elMale.vecY(),elMale.vecZ(), U(15),dLength,U(15),0,1,0);
	bdIntersection.vis();

	//Male valid to be cut
	Beam bmMaleValid1[0];
	if (nZoneMale!=0)
	{
		GenBeam gbMale[]=elMale.genBeam(nZoneMale);
		Beam bmToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Beam bm= (Beam) gbMale[i];
			if (bm.bIsValid())
				bmToBeCut.append(bm);
		}

		for (int i=0; i<bmToBeCut.length(); i++)
			if (bmToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersection))
				bmMaleValid1.append(bmToBeCut[i]);	
					
	}

	//Stretching male beams
	for(int k=0;k<bmMaleValid1.length();k++)
	{
		Cut ctMale(ptStrchMale,vecXMale);
		bmMaleValid1[k].addToolStatic(ctMale,2);
	}

	//Female valid to be cut
	Beam bmFemaleValid1[0];
	if (nZoneFemale!=0)
	{
		GenBeam gbFemale[]=elFemale.genBeam(nZoneFemale);
		Beam bmToBeCut[0];
		for (int i=0; i<gbFemale.length(); i++)
		{
			Beam bm= (Beam) gbFemale[i];
			if (bm.bIsValid())
				bmToBeCut.append(bm);
		}

		for (int i=0; i<bmToBeCut.length(); i++)
			if (bmToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersection))
				bmFemaleValid1.append(bmToBeCut[i]);
	}

	//Stretching female beams
	for(int k=0;k<bmFemaleValid1.length();k++)
	{
		Cut ctFemale(ptStrchFemale,vecXFemale);
		bmFemaleValid1[k].addToolStatic(ctFemale,2);
	}
	/*
	//stretching male sheet
	Sheet shMaleValid1[0];
	if(nZoneMale>1)
	{
		int nZoneSh=nZoneMale-1;
		GenBeam gbMale[]=elMale.genBeam(nZoneSh);
		Sheet shToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Sheet Sh= (Sheet) gbMale[i];
			if (Sh.bIsValid())
				shToBeCut.append(Sh);
		}

		for (int i=0; i<shToBeCut.length(); i++)
			if (shToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersection))
			shMaleValid1.append(shToBeCut[i]);		
	}

	// stretching female sheets
	Sheet shFemaleValid1[0];
	if(nZoneMale>1)
	{
		int nZoneSh=nZoneFemale-1;
		GenBeam gbMale[]=elFemale.genBeam(nZoneSh);
		Sheet shToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Sheet Sh= (Sheet) gbMale[i];
			if (Sh.bIsValid())
				shToBeCut.append(Sh);
		}

		for (int i=0; i<shToBeCut.length(); i++)
			if (shToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersection))
				shFemaleValid1.append(shToBeCut[i]);	
	}

	//male sheet stretch
	double dDisSh=U(1000);
	for (int i=0; i<shMaleValid1.length(); i++)
	{
		Body bdEnv(shMaleValid1[i].envelopeBody());
		Point3d ptExtPt[]=bdEnv.extremeVertices(vxM);
			
		for(int s=0;s<ptExtPt.length();s++)
		{
			if( abs(vxM.dotProduct(ptExtPt[s]-_Pt0))<dDisSh)
			{
				dDisSh=abs(vxM.dotProduct(ptExtPt[s]-_Pt0));
			}
		}
	}			

	//female sheet stretch
	double dDisShF=U(1000);
	for (int i=0; i<shFemaleValid1.length(); i++)
	{
		Body bdEnv(shFemaleValid1[i].envelopeBody());
		Point3d ptExtPt[]=bdEnv.extremeVertices(vxM);
		
		for(int s=0;s<ptExtPt.length();s++)
		{
			if( abs(vxF.dotProduct(ptExtPt[s]-_Pt0))<dDisShF)
			{
				dDisShF=abs(vxF.dotProduct(ptExtPt[s]-_Pt0));
			}
		}
	}			

	if(dDisSh>dDisShF)
	{
		for (int i=0; i<shMaleValid1.length(); i++)
		{
			PLine plRing(_Pt0,_Pt0+elMale.vecY()*dHMale,_Pt0+elMale.vecY()*dHMale-vxM*dDisSh,_Pt0-vxM*dDisSh);
			plRing.vis(3);
			shMaleValid1[i].joinRing(plRing,FALSE);
		}
	}

	else
	{
		for (int i=0; i<shFemaleValid1.length(); i++)
		{
			PLine plRing(_Pt0,_Pt0+elFemale.vecY()*dHFemale,_Pt0+elFemale.vecY()*dHFemale+vxF*dDisShF,_Pt0+vxF*dDisShF);
			plRing.vis(3);
			shFemaleValid1[i].joinRing(plRing,FALSE);
		}
	}
	*/
}
else // if anghe
{
	
	//interseccion vector
	Vector3d vecInt(ptVecDef-_Pt0);
	vecInt.vis(_Pt0,6);
	vecInt.normalize();
	
	Point3d ptExterior= Line(_Pt0, vecInt).closestPointTo(Line(ptZnMale+elMale.vecZ()*dDepthMale, elMale.vecX()));
	_Pt0=ptExterior;
	
	Vector3d vecIntDir(vecInt.crossProduct(elMale.vecY()));
	vecIntDir.normalize();
	vecIntDir.vis(_Pt0,6);
	
	if(vecXMale.dotProduct(vecIntDir)<0)
		vecIntDir=-vecIntDir;
	
	Point3d ptRefMale=_Pt0-vecXMale*dWidthMale;
	Point3d ptRefFemale=_Pt0-vecXFemale*dWidthFemale;
	ptRefMale.vis(7);
	ptRefFemale.vis(7);


	if (_bOnElementConstructed==TRUE || nFlag==TRUE)
	{
	//	Body  bdM(ptRefMale, vxM,elMale.vecY(),elMale.vecZ(), dWidthMale+U(10) ,dHMale,dDepthMale ,1,1,1);
	//	bdM.vis(3);
		Beam bmMalePos;
		bmMalePos.dbCreate(ptRefMale, elMale.vecY(), vecXMale, -elMale.vecZ(), dLength, dWidthMale+U(1), dDepthMale ,1,1,1);
		bmMalePos.setColor(32);
		bmMalePos.assignToElementGroup(elMale,TRUE,0,'E');
	
		//Cut Male beam 
		Cut ct(_Pt0,vecIntDir);
		bmMalePos.addToolStatic(ct);
	
	//	Body  bdF(ptRefFemale, vxF,elFemale.vecY(),elFemale.vecZ(), dWidthFemale+U(10) ,dHFemale,dDepthFemale ,-1,1,1);
	//	bdF.vis(1);

		Beam bmFemalePos;
		bmFemalePos.dbCreate(ptRefFemale, elFemale.vecY(), vecXFemale, elFemale.vecZ(), dLength, dWidthFemale+U(1), dDepthFemale ,1,1,-1);
		bmFemalePos.setColor(32);
		bmFemalePos.assignToElementGroup(elFemale,TRUE,0,'E');
		
	
		//Cut Female beam 
		Cut ctF(_Pt0,-vecIntDir);
		bmFemalePos.addToolStatic(ctF);
	}
	
	
	////******
	//Male  body intersection
	Body bdIntersectionM(ptRefMale, vecXMale,elMale.vecY(),elMale.vecZ(), U(3),dHMale,U(3),0,1,0);
	bdIntersectionM.vis();
	
	//Male  body intersection
	Body bdIntersectionF(ptRefFemale, vecXFemale,elFemale.vecY(),elFemale.vecZ(), U(3),dHFemale,U(3),0,1,0);
	bdIntersectionF.vis();

	//Male valid to be cut
	Beam bmMaleValid1[0];
	if (nZoneMale!=0)
	{
	
		GenBeam gbMale[]=elMale.genBeam(nZoneMale);
		Beam bmToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Beam bm= (Beam) gbMale[i];
			if (bm.bIsValid())
				bmToBeCut.append(bm);
		}

		for (int i=0; i<bmToBeCut.length(); i++)
			if (bmToBeCut[i].envelopeBody(FALSE, TRUE).hasIntersection(bdIntersectionM))
				bmMaleValid1.append(bmToBeCut[i]);	
						
	}

	//Stretching male beams
	for(int k=0;k<bmMaleValid1.length();k++)
	{
		Cut ctMale(ptRefMale,vecXMale);
		bmMaleValid1[k].addToolStatic(ctMale,2);
	}

	//Female valid to be cut
	Beam bmFemaleValid1[0];
	if (nZoneFemale!=0)
	{
		GenBeam gbFemale[]=elFemale.genBeam(nZoneFemale);
		Beam bmToBeCut[0];
		for (int i=0; i<gbFemale.length(); i++)
		{
			Beam bm= (Beam) gbFemale[i];
			if (bm.bIsValid())
				bmToBeCut.append(bm);
		}

		for (int i=0; i<bmToBeCut.length(); i++)
			if (bmToBeCut[i].envelopeBody(FALSE, TRUE).hasIntersection(bdIntersectionF))
				bmFemaleValid1.append(bmToBeCut[i]);
	}

	//Stretching female beams
	for(int k=0;k<bmFemaleValid1.length();k++)
	{
		Cut ctFemale(ptRefFemale,vecXFemale);
		bmFemaleValid1[k].addToolStatic(ctFemale,2);
	}
	
	/*
	//stretching male sheet
	Sheet shMaleValid1[0];
	if(nZoneMale>1)
	{
		int nZoneSh=nZoneMale-1;
		GenBeam gbMale[]=elMale.genBeam(nZoneSh);
		Sheet shToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Sheet Sh= (Sheet) gbMale[i];
			if (Sh.bIsValid())
				shToBeCut.append(Sh);
		}

		for (int i=0; i<shToBeCut.length(); i++)
			if (shToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersectionM))
				shMaleValid1.append(shToBeCut[i]);	
	}
	
	
	double dDisSh=U(1000);
	for (int i=0; i<shMaleValid1.length(); i++)
	{
		Body bdEnv(shMaleValid1[i].envelopeBody());
		Point3d ptExtPt[]=bdEnv.extremeVertices(vxM);
		
		for(int s=0;s<ptExtPt.length();s++)
		{
			if( abs(vxM.dotProduct(ptExtPt[s]-_Pt0))<dDisSh)
			{
				dDisSh=abs(vxM.dotProduct(ptExtPt[s]-_Pt0));
			}
		}
		
		Point3d ptSheetM=_Pt0-vxM*dDisSh;
		ptSheetM.vis(4);

		PLine plRing(ptSheetM,ptSheetM+elMale.vecY()*dHMale,ptSheetM+elMale.vecY()*dHMale+vxM*dDisSh,_Pt0);
		plRing.vis(5);
		shMaleValid1[i].joinRing(plRing,FALSE);
		
		//Cut Male beam 
		Cut ct(_Pt0,vecIntDir);
		shMaleValid1[i].addTool(ct,TRUE);
	}
	
	// stretching female sheets
	Sheet shFemaleValid1[0];
	if(nZoneMale>1)
	{
		int nZoneSh=nZoneFemale-1;
		GenBeam gbMale[]=elFemale.genBeam(nZoneSh);
		Sheet shToBeCut[0];
		for (int i=0; i<gbMale.length(); i++)
		{
			Sheet Sh= (Sheet) gbMale[i];
			if (Sh.bIsValid())
				shToBeCut.append(Sh);
		}

		for (int i=0; i<shToBeCut.length(); i++)
			if (shToBeCut[i].envelopeBody(TRUE, TRUE).hasIntersection(bdIntersectionF))
				shFemaleValid1.append(shToBeCut[i]);	
	}

	
	//female sheet stretch
	double dDisShF=U(1000);
	for (int i=0; i<shFemaleValid1.length(); i++)
	{
		Body bdEnv(shFemaleValid1[i].envelopeBody());
		Point3d ptExtPt[]=bdEnv.extremeVertices(vxM);
		
		for(int s=0;s<ptExtPt.length();s++)
		{
			if( abs(vxF.dotProduct(ptExtPt[s]-_Pt0))<dDisShF)
			{
				dDisShF=abs(vxF.dotProduct(ptExtPt[s]-_Pt0));
			}
		}
		Point3d ptSheetF=_Pt0+vxF*dDisShF;
		ptSheetF.vis(3);		
		
		PLine plRing(ptSheetF,ptSheetF+elFemale.vecY()*dHFemale,ptSheetF+elFemale.vecY()*dHFemale-vxF*dDisShF,_Pt0);
		plRing.vis(6);
		shFemaleValid1[i].joinRing(plRing,FALSE);		
		//Cut Female beam 
		Cut ctF(_Pt0,-vecIntDir);
		shFemaleValid1[i].addTool(ctF,TRUE);
	}*/
		
}

//Display something
double dSize = Unit(25, "mm");
Vector3d vecDip1=(vxF+elFemale.vecZ());
Vector3d vecDip2=(-vxF+elFemale.vecZ());

Point3d ptDraw = ptCut;
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+elFemale.vecY()*dSize);
pl1.addVertex(ptDraw-elFemale.vecY()*dSize);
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
