#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
00.06.2009  -  version 1.4






























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 10.10.2008
* version 1.0: Release Version
*
* date: 12.10.2008
* version 1.1: Complete Split base on Wall Lenght
* date: 29.10.2008
* version 1.2: changes to Working with openings
* date: 30.10.2008
* version 1.3: Descriotion Added to each property
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 00.06.2009
* version 1.4: BugFix when the walls were to small and couldnt find a valid split Point
*/

Unit(1,"mm"); // script uses mm

PropDouble dMaxWallLength (0, U(3600), T("Max. Wall Length"));
	dMaxWallLength.setDescription("The Length entered here will be the max length that any wall can be.");
	
PropDouble dDistanceToWindow(1, U(300), T("Min. Distance to Opening"));
	dDistanceToWindow.setDescription("This is the min distance that any wall will split to an opening.");
	
PropDouble dMinDistanceToWallEdge(2, U(300), T("Min. Distance to Wall Edge"));
	dMinDistanceToWallEdge.setDescription("This is the min distance that any wall will split to the end of a Wall.");
	
PropDouble dMinDistanceToWallCon(3, U(300), T("Min. Distance to Wall Connection"));
	dMinDistanceToWallCon.setDescription("This is the min distance that any wall will split in relation to any corner/T connection.");

// Load the values from the catalog
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE(T("Please select the elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
			if (el.bIsValid())
	 			_Element.append(el);
 		 }
 	}

	if (_Element.length()== 0)eraseInstance();
	
	return;
}//End On Insert

if (_Element.length()<1)
{
	eraseInstance();
	return;
}

Element elAll[0];
elAll.append(_Element);

for (int e=0; e<elAll.length(); e++)
{
	
	ElementWallSF el= (ElementWallSF) elAll[e];
	if (!el.bIsValid())
	{
		//eraseInstance();
		continue;
	}
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	
	Vector3d vecDirection=vx;

	Point3d ptElOrg=cs.ptOrg();
	vecDirection.vis(ptElOrg, 1);

	Line lnX (ptElOrg, vecDirection);
	Line lnY (ptElOrg, vy);
	Line lnXCenter (ptElOrg-vz*U(70), vecDirection);
	Plane plnBottom (ptElOrg, vy);
	Plane plnFront (ptElOrg, vz);
	PLine plOutWall=el.plOutlineWall();
	
	Point3d ptStartEl;
	Point3d ptEndEl;
	
	LineSeg lsEl=el.segmentMinMax();
	
	ptStartEl=lsEl.ptStart();
	ptEndEl=lsEl.ptEnd();
	
	ptStartEl=plnBottom.closestPointTo(ptStartEl);
	ptEndEl=plnBottom.closestPointTo(ptEndEl);
	
	Point3d ptSplit=ptStartEl;
	
	if (vx.dotProduct(vecDirection)<0)
	{
		Point3d ptAux=ptStartEl;
		ptStartEl=ptEndEl;
		ptEndEl=ptAux;
	}
	ptStartEl.vis();
	ptEndEl.vis();

		
	PlaneProfile ppAllNoValidAreas[0];

	//Collect the no valid areas of other TSLs
	TslInst tsl[]=el.tslInstAttached();
	for (int i=0; i<tsl.length(); i++)
	{
		if (!tsl[i].bIsValid())
			continue;
		if (tsl[i].map().hasMap("mpPL"));
		{
			Map mp=tsl[i].map().getMap("mpPL");
			PLine plPointLoad=mp.getPLine("plPointLoad");
		}
	}
	
	Opening opAll[]=el.opening();
	
	for (int i=0; i<opAll.length(); i++)
	{
		PLine plOp=opAll[i].plShape();
		Point3d ptVertexOp[]=plOp.vertexPoints(TRUE);
		ptVertexOp=lnX.projectPoints(ptVertexOp);
		ptVertexOp=lnX.orderPoints(ptVertexOp);
		ptVertexOp=plnBottom.projectPoints(ptVertexOp);
		ptVertexOp=plnFront.projectPoints(ptVertexOp);
		PLine plNoValidArea(vy);
		plNoValidArea.addVertex(ptVertexOp[0]-vz*U(300)-vecDirection*(dDistanceToWindow-U(1)));
		plNoValidArea.addVertex(ptVertexOp[0]+vz*U(300)-vecDirection*(dDistanceToWindow-U(1)));
		plNoValidArea.addVertex(ptVertexOp[ptVertexOp.length()-1]+vz*U(300)+vecDirection*(dDistanceToWindow-U(1)));
		plNoValidArea.addVertex(ptVertexOp[ptVertexOp.length()-1]-vz*U(300)+vecDirection*(dDistanceToWindow-U(1)));
		plNoValidArea.close();
		PlaneProfile ppNoValidArea (plNoValidArea);
		ppNoValidArea.vis();
		ppAllNoValidAreas.append(ppNoValidArea);
		
	}
	
	//Set the start of the element as a no valid Area
	PLine plNoValidAreaStart(vy);
	plNoValidAreaStart.addVertex(ptStartEl-vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaStart.addVertex(ptStartEl+vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaStart.addVertex(ptStartEl+vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaStart.addVertex(ptStartEl-vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaStart.close();
	PlaneProfile ppNoValidAreaStart (plNoValidAreaStart);
	ppNoValidAreaStart.vis();

	ppAllNoValidAreas.append(ppNoValidAreaStart);
	
	//Set the end of the element as a no valid Area
	PLine plNoValidAreaEnd(vy);
	plNoValidAreaEnd.addVertex(ptEndEl-vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaEnd.addVertex(ptEndEl+vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaEnd.addVertex(ptEndEl+vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaEnd.addVertex(ptEndEl-vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
	plNoValidAreaEnd.close();
	PlaneProfile ppNoValidAreaEnd (plNoValidAreaEnd);
	ppNoValidAreaEnd.vis();

	ppAllNoValidAreas.append(ppNoValidAreaEnd);

	
	ptSplit=ptStartEl;
	int bFinishWall=FALSE;
	
	Element elToSplit;
	elToSplit=el;
	
	int nTimes=0;
	while (bFinishWall==FALSE)
	{
		//reportNotice("- No Finish -");
		ptSplit=plnBottom.closestPointTo(ptSplit);
		ptSplit=ptSplit+vecDirection*U(dMaxWallLength);
		int bTryAgain=TRUE;
		
		if (vecDirection.dotProduct(ptEndEl-ptSplit)<=0)
		{
			bFinishWall=TRUE;
			bTryAgain=FALSE;
		}
		
		while (bTryAgain)
		{
			//reportNotice("- Try -");
			int bInterference=FALSE;
			nTimes++;
			for (int i=0; i<ppAllNoValidAreas.length(); i++)
			{
				ptSplit.vis(1);ppAllNoValidAreas[i].vis(2);
				if (ppAllNoValidAreas[i].pointInProfile(ptSplit)==_kPointInProfile  )
				{
					bInterference=TRUE;
					//reportNotice("- Interference -");
					PLine plNoValirArea1[]=ppAllNoValidAreas[i].allRings();
					PLine plNoValirArea=plNoValirArea1[0];
					Point3d ptVertex[]=plNoValirArea.vertexPoints(TRUE);
					ptVertex=lnX.projectPoints(ptVertex);
					ptVertex=lnX.orderPoints(ptVertex);
					ptVertex=plnBottom.projectPoints(ptVertex);
					ptSplit=ptVertex[0]-vecDirection*U(1);
					//ptSplit.vis(2);
					break;
				}
			}
			if (bInterference==FALSE)
			{
				if (vecDirection.dotProduct(ptStartEl-ptSplit)>0)
				{
					//reportNotice (dDistanceFromPrevWall);
					bTryAgain=FALSE;
				}
				else
				{
					bTryAgain=FALSE;
					Point3d ptAux=lnXCenter.closestPointTo(ptSplit);
					ElementWallSF elNew;
					Wall wll=(Wall) elToSplit;
					if (wll.bIsValid())
					{
						Wall wallNew=wll.dbSplit(ptSplit);
						elNew= (ElementWallSF) wallNew;
						if (elNew.bIsValid())
						{
							if (vecDirection.dotProduct(elNew.ptOrg()-elToSplit.ptOrg())>0) // The new element is on the letf of the main element
							{
								elToSplit=elNew;
							}
						}
						
						//Set the SplitPoint of the new element as a no valid Area
						PLine plNoValidAreaEnd(vy);
						plNoValidAreaEnd.addVertex(ptSplit-vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
						plNoValidAreaEnd.addVertex(ptSplit+vz*U(300)-vecDirection*(dMinDistanceToWallEdge));
						plNoValidAreaEnd.addVertex(ptSplit+vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
						plNoValidAreaEnd.addVertex(ptSplit-vz*U(300)+vecDirection*(dMinDistanceToWallEdge));
						plNoValidAreaEnd.close();
						PlaneProfile ppNoValidAreaEnd (plNoValidAreaEnd);
						ppNoValidAreaEnd.vis();
				
						ppAllNoValidAreas.append(ppNoValidAreaEnd);
					}
				}
			}
			if (nTimes>30)
			{
				bTryAgain=FALSE;
				bFinishWall=TRUE;
				reportNotice("No Valid Split Location found on wall " +el.code()+el.number());
			}
		}
	}
}

eraseInstance();
return;







#End
#BeginThumbnail








#End
