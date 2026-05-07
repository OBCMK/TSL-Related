#Version 8
#BeginDescription
Created by: Alberto Jena (aj@hsb-cad.com)
date: 11.11.2008
version 1.2

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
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
* date: 13.10.2008
* version 1.1: Change the split direction of the top plate
*
* date: 11.11.2008
* version 1.2: BugFix
*/

Unit(1,"mm"); // script uses mm

PropDouble dMaxWallLength (0, U(4800), T("Beam Max Length"));
PropDouble dMinDistanceToWindow(1, U(200), T("Minimun Distance to Window"));
PropDouble dMinDistanceToWallEdge(2, U(300), T("Minimun Distance to Wall Edge"));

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

	_Map.setInt("nExecutionMode",  0);
	return;
}//End On Insert

if (_Element.length()<1)
{
	eraseInstance();
	return;
}

int nExecutionMode=0;
if (_Map.hasInt("nExecutionMode"))
{
	nExecutionMode=_Map.getInt("nExecutionMode");
}

Element elAll[0];
elAll.append(_Element);

Display dp(2);

if (nExecutionMode==0) // Insert or Recalc
{
	for (int e=0; e<elAll.length(); e++)
	{
		
		ElementWallSF el= (ElementWallSF) elAll[e];
		if (!el.bIsValid())
		{
			eraseInstance();
			return;
		}
		CoordSys cs=el.coordSys();
		Vector3d vx=cs.vecX();
		Vector3d vy=cs.vecY();
		Vector3d vz=cs.vecZ();


		Beam bmAllEl[]=el.beam();	
		if (bmAllEl.length()<1)
			continue;
		Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAllEl);

		for (int b=0; b<bmHor.length(); b++)
		{
			Beam bm=bmHor[b];
			
			Vector3d vecDirection=vx;
			String strBmName=bm.name();
			strBmName.makeUpper();
			if (strBmName=="HEADPLATE")
			{
				vecDirection=-vecDirection;
			}
			
			Point3d ptLeft, ptRight;
			
			Body bdBm=bm.realBody();
			Point3d ptExt[]=bdBm.extremeVertices(vecDirection);
			if (ptExt.length()<1)	continue;
			
			ptLeft=ptExt[0];
			ptRight=ptExt[ptExt.length()-1];
			ptLeft.vis(2);
			ptRight.vis(3);
			
			
			
			Point3d ptElOrg=ptLeft;
			vecDirection.vis(ptElOrg, 1);
			
			Line lnX (ptElOrg, vecDirection);
			Line lnY (ptElOrg, vy);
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

			Opening opAll[]=el.opening();
			PlaneProfile ppAllNoValidAreas[0];
			for (int i=0; i<opAll.length(); i++)
			{
				PLine plOp=opAll[i].plShape();
				Point3d ptVertexOp[]=plOp.vertexPoints(TRUE);
				ptVertexOp=lnX.projectPoints(ptVertexOp);
				ptVertexOp=lnX.orderPoints(ptVertexOp);
				ptVertexOp=plnBottom.projectPoints(ptVertexOp);
				ptVertexOp=plnFront.projectPoints(ptVertexOp);
				PLine plNoValidArea(vy);
				plNoValidArea.addVertex(ptVertexOp[0]-vz*U(200)-vecDirection*(dMinDistanceToWindow));
				plNoValidArea.addVertex(ptVertexOp[0]+vz*U(200)-vecDirection*(dMinDistanceToWindow));
				plNoValidArea.addVertex(ptVertexOp[ptVertexOp.length()-1]+vz*U(200)+vecDirection*(dMinDistanceToWindow));
				plNoValidArea.addVertex(ptVertexOp[ptVertexOp.length()-1]-vz*U(200)+vecDirection*(dMinDistanceToWindow));
				plNoValidArea.close();
				PlaneProfile ppNoValidArea (plNoValidArea);
				ppNoValidArea.vis();
				ppAllNoValidAreas.append(ppNoValidArea);
			}
			PLine plNoValidAreaStart(vy);
			plNoValidAreaStart.addVertex(ptStartEl-vz*U(200)-vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaStart.addVertex(ptStartEl+vz*U(200)-vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaStart.addVertex(ptStartEl+vz*U(200)+vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaStart.addVertex(ptStartEl-vz*U(200)+vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaStart.close();
			PlaneProfile ppNoValidAreaStart (plNoValidAreaStart);
			ppNoValidAreaStart.vis();
	
			ppAllNoValidAreas.append(ppNoValidAreaStart);
			
			PLine plNoValidAreaEnd(vy);
			plNoValidAreaEnd.addVertex(ptEndEl-vz*U(200)-vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaEnd.addVertex(ptEndEl+vz*U(200)-vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaEnd.addVertex(ptEndEl+vz*U(200)+vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaEnd.addVertex(ptEndEl-vz*U(200)+vecDirection*(dMinDistanceToWallEdge));
			plNoValidAreaEnd.close();
			PlaneProfile ppNoValidAreaEnd (plNoValidAreaEnd);
			ppNoValidAreaEnd.vis();
	
			ppAllNoValidAreas.append(ppNoValidAreaEnd);
	
		
			ptStartEl=ptLeft;
			ptEndEl=ptRight;
			
			ptStartEl=plnBottom.closestPointTo(ptStartEl);
			ptEndEl=plnBottom.closestPointTo(ptEndEl);
		
			Point3d ptSplit=ptStartEl;
				//ptSplit=ptElOrg;
	
	
			//ptSplit.vis(1);
			int bFinishTimber=FALSE;
			int nTimes=0;
			while (bFinishTimber==FALSE)
			{
				ptSplit=plnBottom.closestPointTo(ptSplit);
				Point3d ptSplitPrev=ptSplit;
				ptSplit=ptSplit+vecDirection*U(dMaxWallLength);
				int bTryAgain=TRUE;
				
				if (vecDirection.dotProduct(ptEndEl-ptSplit)<0)
				{
					bFinishTimber=TRUE;
					bTryAgain=FALSE;
	
				}
				
				while (bTryAgain)
				{
					int bInterference=FALSE;
					nTimes++;
					for (int i=0; i<ppAllNoValidAreas.length(); i++)
					{
						ptSplit.vis(1);ppAllNoValidAreas[i].vis(2);
						if (ppAllNoValidAreas[i].pointInProfile(ptSplit)==_kPointInProfile  )
						{
							bInterference=TRUE;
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
							bm.dbSplit(ptSplit, ptSplit);
							bTryAgain=FALSE;
						}
					}
					if (nTimes>10)
					{
						bFinishTimber=FALSE;
						bTryAgain=FALSE;
						reportNotice("No Split");
					}
				}
			}
		}
	}
}

eraseInstance();
return;



#End
#BeginThumbnail



#End
