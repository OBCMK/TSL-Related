#Version 8
#BeginDescription
Last modified by: Alberto Jena
03.11.2010  -  version 1.24












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 24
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
* date: 20.05.2008
* version 1.0: Release Version
*
* date: 17.06.2008
* version 1.1: Add Milling and Lifting Holes funcionality
*
* date: 24.06.2008
* version 1.2: Add Label funcionality and warning when Master Panel bigger than property
*
* date: 27.06.2008
* version 1.3: BugFix with EPS when the wall doesnt have zone 1 or 6
*
* date: 03.06.2008
* version 1.4: Fix the join and remove the control for the milling when no plOpening
*
* date: 18.07.2008
* version 1.5: Fix the inverse draw of a wall
*
* date: 18.07.2008
* version 1.7: Add Insertion of the Label TSL
*
* date: 01.10.2008
* version 1.8: Change the creation of the master panels so they are going to follow always the direction of the walls like that are draw

* date: 01.10.2008
* version 1.9: Support of the Milling TSL with diferent heights
*
* date: 12.11.2008
* version 1.10: Update needed to support changes on the lifting holes
*
* date: 27.01.2009
* version 1.11: Update the way to find the extreme poitns of the element
*
* date: 03.02.2009
* version 1.12:		Remove of existing ReportNotice
*					Allow the Milling TSL to mill only in one side of the masterpanels when there are 2 panes together
*					Bugfix when the user select just one wall
*
* date: 26.02.2009
* version 1.13:		Bugfix with walls that were never generated before so profBruto is not Valid.
*
* date: 21.04.2009
* version 1.14:		Update the TSL to fit the new requirements of the new Milling TSL and the New Lifting Holes TSL.
*
* date: 29.04.2009
* version 1.15:		Support diferent gaps... U(50) on Male to Male Connection or U(90) on any other case.
*
* date: 23.11.2009
* version 1.16:		Fix the master panels when the gap was 90 mm they were 40 mm bigger
*
* date: 24.11.2009
* version 1.17:		Insert the TSL that it's going to populate the information on the individual Elements of the master panel that it belongs to.
*
* date: 13.01.2010
* version 1.18:		Change the TSL to allow to export the labels to the data base.
*
* date: 22.03.2010
* version 1.19:		Fix the Issue with the orientation of the panels, set the right gaps on the panels, add a hatch to the pline of the elements.
*
* date: 08.03.2010
* version 1.20:		Add the property of max length of the panel, and remove that master panel when it's smaller.
*
* date: 25.03.2010
* version 1.21:		Sent the rotation angle for the Label Element TSL.
*
* date: 30.06.2010
* version 1.22:		Add option to set symbol size.
*
* Modify by: Sam Dawe
* date: 30.06.2010
* version 1.22:		Add option to set symbol size.
*
* Modify by: Alberto Jena
* date: 12.10.2010
* version 1.23:		Fix issue setting the wall on connection S2
*
* date: 03.11.2010
* version 1.24:		Support mutiple lifting hole TSL per element
*/

Unit(1,"mm"); // script uses mm

//double dBeamCenters=U(400);
//double  dSheetThickness=U(25);

//double dSheetLength=U(2800);
//double dSheetWidth=U(1200);
//double dSheetMinWidth=U(200);
PropDouble dMaxWallLength (0, U(5980), T("Maximun Wall Length"));
PropDouble dMinDistanceToWindow(1, U(200), T("Minimun Distance to Window"));
PropDouble dMinDistanceToWallEdge(2, U(300), T("Minimun Distance to Wall Edge"));
PropDouble dMinWallLength(3, U(1000), T("Minimum Length Master Panel"));
dMinWallLength.setDescription("Any master panel smaller than this value wont be created");

String sNoYes[]={"No", "Yes"};

PropString sInternal(0, sNoYes, T("Create Continuous Walls"));
sInternal.setDescription("If this option is set to YES then the walls into the master panel are added one after the other base on the selection, otherwise it will try to create the master panel base on the physical location, so the result could be diferent");
int nInternal=sNoYes.find(sInternal, 0);

PropString sDimStyle(1, _DimStyles, T("Dimension Style"));
PropString sLineType(2, _LineTypes, T("Line Type"));

PropInt nColor (0, 2, T("Color"));
nColor.setDescription("Color that will take all the displays");

PropString sShowWalls(3, sNoYes, T("Show Outline of Selected Walls"));
sShowWalls.setDescription("This option awill draw an outline of the elements that were select by the TSL");
int nShowWalls=sNoYes.find(sShowWalls, 0);

PropString sHatch(4, _HatchPatterns, T("Hatch Patterns"));
sHatch.setDescription("Hatch Patterns to fill the wall outline of the elements selected by this TSL");

PropDouble dHatchScale(4, U(5), T("Hatch Scale"));

PropDouble dOffsetWalls(5, U(3500), T("Offset between Master Panels"));
dOffsetWalls.setDescription("Allow you to specify the distance between master panels when they are created");

PropDouble dSymbolsize(6, U(100), T("TSL Symbol Size"));

//double dMinWallLength=U(2700);

//double dElGap=U(50);

//double dMinDistanceToWindow=U(200);
//double dMaxWallLength=U(6000);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	_Pt0=getPoint("Pick start point");
	PrEntity ssE(T("Please select the element that are going to be split in order"),Element());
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
	/*
	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	*/
	
	//eraseInstance();
	_Map.setInt("nExecutionMode",  0);
	return;
}//End On Insert

String strRecalc = T("Reset Split Positions");
addRecalcTrigger(_kContext, strRecalc);

if (_bOnRecalc && _kExecuteKey==strRecalc) 
{
	_Map.setInt("nExecutionMode",  0);
}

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



Point3d ptAllSplit[0];
ElementWallSF elToSplit[0];
int nMasterID[0];
int nIndID[0];
int nRotation[0];
Vector3d vDirection[0];
int bReverse[0];

if (_Map.hasPoint3d("ptToSplit"))
{
	for (int i=0; i<_Map.length(); i++)
	{
		if (_Map.keyAt(i)=="ptToSplit")
		{
			ptAllSplit.append(_Map.getPoint3d(i));
		}
		if (_Map.keyAt(i)=="nMasterID")
		{
			nMasterID.append(_Map.getInt(i));
		}
		if (_Map.keyAt(i)=="nIndID")
		{
			nIndID.append(_Map.getInt(i));
		}
		if (_Map.keyAt(i)=="nRotation")
		{
			nRotation.append(_Map.getInt(i));
		}
		if (_Map.keyAt(i)=="vecDirection")
		{
			vDirection.append(_Map.getVector3d(i));
		}
		if (_Map.keyAt(i)=="bReverse")
		{
			bReverse.append(_Map.getInt(i));
		}
		if (_Map.keyAt(i)=="elToSplit")
		{
			Entity ent=_Map.getEntity(i);
			ElementWallSF el=(ElementWallSF) ent;
			if (el.bIsValid())
			{
				elToSplit.append(el);
			}
		}
	}
}

if (elToSplit.length()!=ptAllSplit.length())
{
	reportWarning("There was one problem with one element, please reinsert the TSL again");
	eraseInstance();
	return;
}

if (nExecutionMode==0) // Insert or Recalc
{
	_Map=Map();
	Point3d ptSplit;
	double dDistanceFromPrevWall=0;

	_PtG.setLength(0);
	elToSplit.setLength(0);
	ptAllSplit.setLength(0);
	
	int nMasterNumeber=1;
	int nIndNumber=1;
	double dDistance=0;
	int nDir=1;
	for (int e=0; e<elAll.length(); e++)
	{
		int bRev=FALSE;
		//dp.color(e+1);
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
		
		Vector3d vecDirection=vx;
		
		if (!nInternal) // External Wall
		{
			if (e==0 && elAll.length()>1)
			{
				PLine plOutElOrg=elAll[e].plOutlineWall();
				Point3d plAllElOrg[]=plOutElOrg.vertexPoints(TRUE);
				Point3d ptCenElOrg;
				ptCenElOrg.setToAverage(plAllElOrg);
				
				PLine plOutElNext=elAll[e+1].plOutlineWall();
				Point3d plAllElNext[]=plOutElNext.vertexPoints(TRUE);
				Point3d ptCenElNext;
				ptCenElNext.setToAverage(plAllElNext);
				if (vx.dotProduct(ptCenElNext-ptCenElOrg)<0)
				{
					nDir=-1;
				}
			}
		}
		else
		{
			if (e==0)
			{
				_Pt0=cs.ptOrg();
			}
		}
		
		vecDirection=vecDirection*nDir;
		
		Point3d ptElOrg=cs.ptOrg();
		vecDirection.vis(ptElOrg, 1);
		
		double dQ=abs(vx.dotProduct(ptElOrg-el.ptStartOutline()));
		double dA=abs(vx.dotProduct(ptElOrg-el.ptEndOutline()));
		if (abs(vx.dotProduct(ptElOrg-el.ptStartOutline()))>abs(vx.dotProduct(ptElOrg-el.ptEndOutline())))
		{
			//Inverse Draw
			bRev=TRUE;
		}
		else
		{
			bRev=FALSE;
		}
		CoordSys csZ (ptElOrg, vx, -vz, vy);
		
		Line lnX (ptElOrg, vecDirection);
		Line lnY (ptElOrg, vy);
		Line lnXCenter (ptElOrg-vz*U(70), vecDirection);
		Plane plnBottom (ptElOrg, vy);
		Plane plnFront (ptElOrg, vz);
		PLine plOutWall=el.plOutlineWall();
		
		PlaneProfile ppEl(csZ);
		ppEl.joinRing(plOutWall, FALSE);
		
		Point3d ptStartEl;
		Point3d ptEndEl;
		
		LineSeg lsEl=ppEl.extentInDir(vx);
		
		ptStartEl=lsEl.ptStart();
		ptEndEl=lsEl.ptEnd();

		ptStartEl=plnBottom.closestPointTo(ptStartEl);
		ptEndEl=plnBottom.closestPointTo(ptEndEl);
		
		if (vx.dotProduct(vecDirection)<0)
		{
			Point3d ptAux=ptStartEl;
			ptStartEl=ptEndEl;
			ptEndEl=ptAux;
		}
		ptStartEl.vis();
		ptEndEl.vis();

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
		
		if (e==0)
		{
			_Pt0=lnX.closestPointTo(_Pt0);
			ptSplit=_Pt0;
		}
		else
		{
			ptSplit=ptStartEl;
		}
		
		int bFinishWall=FALSE;
		ptSplit=ptSplit-vecDirection*(dDistanceFromPrevWall);
		ptSplit.vis(2);
		while (bFinishWall==FALSE)
		{
			ptSplit=plnBottom.closestPointTo(ptSplit);
			Point3d ptSplitPrev=ptSplit;
			ptSplit=ptSplit+vecDirection*U(dMaxWallLength);
			int bTryAgain=TRUE;
			int nTimes=0;

			if (vecDirection.dotProduct(ptEndEl-ptSplit)<0) //Wall is smaller than max wall length
			{
				dDistanceFromPrevWall=dMaxWallLength-abs(vecDirection.dotProduct(ptEndEl-ptSplit));	
				bFinishWall=TRUE;
				bTryAgain=FALSE;
				//The information will be store token 0 = Left... token 1 = Right
				double dElGap=U(50);
				String sSubType=el.subType();
				if (vx.dotProduct(vecDirection)<0)
				{
					String sPartLeft=sSubType.token(0);
					if (sPartLeft=="1")
					{
						if ((e+1)<elAll.length())
						{
							Element elNext=elAll[e+1];
							String sSubTypeNext=elNext.subType();
							String sPartRightNext=sSubTypeNext.token(1);
							if (sPartRightNext=="1")
								dElGap=U(90);
						}
					}
				}
				else
				{
					String sPartRight=sSubType.token(1);
					if (sPartRight=="1")
					{
						if ((e+1)<elAll.length())
						{
							Element elNext=elAll[e+1];
							String sSubTypeNext=elNext.subType();
							String sPartLeftNext=sSubTypeNext.token(0);
							if (sPartLeftNext=="1")
								dElGap=U(90);
						}
					}
				}
				
				dDistanceFromPrevWall+=dElGap;
				//reportNotice("\n"+dElGap);
				
				ptAllSplit.append(Point3d(0,0,-100));
				elToSplit.append(el);
				nMasterID.append(nMasterNumeber);
				nIndID.append(nIndNumber);
				vDirection.append(vecDirection);
				
				_Map.appendPoint3d("ptToSplit", Point3d(0,0,-100));
				_Map.appendEntity("elToSplit", el);
				_Map.appendInt("nMasterID", nMasterNumeber);
				_Map.appendInt("nIndID", nIndNumber);
				_Map.appendVector3d("vecDirection", vecDirection);
				_Map.appendInt("bReverse", bRev);
				_Map.appendString("dMPLength", "");
				_PtG.append(Point3d(0,0,-100));
				nIndNumber++;
				//Almacenar la Informacion
			}
			
			while (bTryAgain)
			{
				int bInterference=FALSE;
				nTimes++;
				for (int i=0; i<ppAllNoValidAreas.length(); i++)
				{
					ptSplit.vis(1);ppAllNoValidAreas[i].vis(2);
					if (ppAllNoValidAreas[i].pointInProfile(ptSplit)==_kPointInProfile )
					{
						bInterference=TRUE;
						PLine plNoValirArea1[]=ppAllNoValidAreas[i].allRings();
						PLine plNoValirArea=plNoValirArea1[0];
						Point3d ptVertex[]=plNoValirArea.vertexPoints(TRUE);
						ptVertex=lnX.projectPoints(ptVertex);
						ptVertex=lnX.orderPoints(ptVertex);
						ptVertex=plnBottom.projectPoints(ptVertex);
						ptSplit=ptVertex[0]-vecDirection*U(0.5);
						//ptSplit.vis(2);
						break;
					}
				}
				if (bInterference==FALSE)
				{
					if (vecDirection.dotProduct(ptStartEl-ptSplit)>0)
					{
						bTryAgain=FALSE;
					}
					else
					{
						bTryAgain=FALSE;
						Point3d ptAux=lnXCenter.closestPointTo(ptSplit);
						double dDistAB=abs(vecDirection.dotProduct(ptSplitPrev-ptAux));
						String sMPLength;
						sMPLength.formatUnit(dDistAB,2,1);
						//reportNotice("\nDist"+dDistAB);
						ptAllSplit.append(ptAux);
						elToSplit.append(el);
						vDirection.append(vecDirection);
						nMasterID.append(nMasterNumeber);
						nIndID.append(nIndNumber);

						_Map.appendPoint3d("ptToSplit", ptAux);
						_Map.appendEntity("elToSplit", el);
						_Map.appendInt("nMasterID", nMasterNumeber);
						_Map.appendInt("nIndID", nIndNumber);
						_Map.appendVector3d("vecDirection", vecDirection);
						_Map.appendInt("bReverse", bRev);
						_Map.appendString("dMPLength", sMPLength);
						_PtG.append(ptAux);
					}
					nMasterNumeber++;
					nIndNumber=1;
				}
				if (nTimes>10)
				{
					bTryAgain=FALSE;
					reportNotice("No Split Posible");
				}
			}
		}
	}//Next Element
}


for (int i=0; i<_PtG.length(); i++)
{
	if ((_PtG[i]-Point3d(0, 0, -100)).length()>U(1))
	{
		ElementWallSF elNew=elToSplit[i];
		CoordSys cs=elNew.coordSys();
		Vector3d vx=cs.vecX();
		Vector3d vy=cs.vecY();
		Vector3d vz=cs.vecZ();
	
		Line lnXCenter (elNew.ptOrg()-vz*U(70), vx);
		
		_PtG[i]=lnXCenter .closestPointTo(_PtG[i]);
	
	}
}


String strSplit = T("Split Walls");
addRecalcTrigger(_kContext, strSplit);
if (_bOnRecalc && _kExecuteKey==strSplit) 
{
	_Map=Map();
	//int nMasterNumeber=1;
	//int nIndNumber=1;
	//double dDistance=0;
	for (int i=0; i<elToSplit.length(); i++)
	{
		ElementWallSF el=elToSplit[i];
		ElementWallSF elNew;
		int nFlip=FALSE;
		int nRot=0;
		Vector3d vx=el.vecX();
		//if (vDirection[i].dotProduct(elToSplit[i].vecX())<0 ) // || bReverse[i]==TRUE
		//	nFlip=TRUE;
		if ((_PtG[i]-Point3d(0, 0, -100)).length()>U(1))
		{
			Wall wll=(Wall) elToSplit[i];
			if (wll.bIsValid())
			{
				Wall wallNew=wll.dbSplit(_PtG[i]);
				elNew= (ElementWallSF) wallNew;
				if (elNew.bIsValid())
				{
					_Element.append(elNew);
					
					if (vDirection[i].dotProduct(elNew.ptOrg()-elToSplit[i].ptOrg())>0) // The new element is on the letf of the main element  elToSplit[i].vecX().dotProduct(elNew.ptOrg()-elToSplit[i].ptOrg())<0 
						nFlip=TRUE;

					for (int j=i+1; j<elToSplit.length(); j++)
					{
						if (elToSplit[i].handle()==elToSplit[j].handle())
						{
							if (nFlip==TRUE)//Change FALSE
							{
								elToSplit[j]=elNew;
							}
						}
					}

					//Set the information of the diferent Gaps
					if (vx.dotProduct(elNew.ptOrg()-el.ptOrg())>0) // The new element is on the right of the main element  
					{
						//The information will be store token 0 = Left... token 1 = Right
						String sSubType=el.subType();
						String sPartLeft=sSubType.token(0);
						String sPartRight=sSubType.token(1);
						if (sPartLeft.length()<=0)
							sPartLeft=FALSE;
						if (sPartRight.length()<=0)
							sPartRight=FALSE;
					
						elNew.setSubType(TRUE+";"+sPartRight+";");
			
						el.setSubType(sPartLeft+";"+TRUE+";");
					}
					else
					{
						// The new element is on the left of the main element
						String sSubType=el.subType();
						String sPartLeft=sSubType.token(0);
						String sPartRight=sSubType.token(1);
						if (sPartLeft.length()<=0)
							sPartLeft=FALSE;
						if (sPartRight.length()<=0)
							sPartRight=FALSE;
						
						elNew.setSubType(sPartLeft+";"+TRUE+";");
						
						el.setSubType(TRUE+";"+sPartRight+";");
						
					}
		
				}
			}
			if (nFlip && (_PtG[i]-Point3d(0, 0, -100)).length()>U(1)) //This mean that the split direction is inverse to the vecX of the element  
			{
				//if (abs(elNew.vecX().dotProduct(elNew.ptEndOutline()-elNew.ptStartOutline()))<dMinWallLength)
				//{
				//	nRot=90;
				//}
				//elToSplit[i].setSubType(nMasterID[i]+";"+nIndID[i]+";"+nRot);
				_Map.appendEntity("elToSplit", elToSplit[i]);
				//reportNotice ("\nNew "+elNew.code()+elNew.number()+ "--" + nMasterID[i]+";"+nIndID[i]);
				
			}
			else
			{
				//if (abs(elToSplit[i].vecX().dotProduct(elToSplit[i].ptEndOutline()-elToSplit[i].ptStartOutline()))<dMinWallLength)
				//{
				//	nRot=90;
				//}
				//elNew.setSubType(nMasterID[i]+";"+nIndID[i]+";"+nRot);
				_Map.appendEntity("elToSplit", elNew);
				//reportNotice ("\nSplit "+elToSplit[i].code()+elToSplit[i].number()+ "--" + nMasterID[i]+";"+nIndID[i]);
			}
		}
		else
		{
			//elToSplit[i].setSubType(nMasterID[i]+";"+nIndID[i]+";"+nRot);
			_Map.appendEntity("elToSplit", elToSplit[i]);
		}
		
		//reportNotice ("\nDDDDD "+elToSplit[i].code()+elToSplit[i].number()+ "--" + nMasterID[i]+";"+nIndID[i]);
		
		_Map.appendPoint3d("ptToSplit", _PtG[i]);
		_Map.appendInt("nMasterID", nMasterID[i]);
		_Map.appendInt("nIndID", nIndID[i]);
		_Map.appendInt("nRotation", nRot);
		_Map.appendInt("bReverse", bReverse[i]);
		_Map.appendVector3d("vecDirection", vDirection[i]);
	}
}
		
//Block blk("arrow");


String strMultiwall = T("Create Master Panels");
addRecalcTrigger(_kContext, strMultiwall);
if (_bOnRecalc && _kExecuteKey==strMultiwall)
{
	String strLiftingHoles="IS_Lifting Holes";
	String strMilling="IS_Milling Element";
	String strLabel="IS_Label Element";
	String strPanelInfo="IS_SetMasterPanelInformation";
	
	Point3d ptToMulti=getPoint("Pick a point to locate the multiwalls");
	Point3d ptStartMW=ptToMulti;
	ElementWallSF elLastCreated;
	
	Element MasterPanels[0];
	Element elSingleElements[0];
	CoordSys csLastCoorSys[0];
	int nLocationLastCreated=0;
	
	String strSingleLabel[0];
	String sWidth[0];
	String sLength[0];
	String sHeight[0];
	Point3d ptDisplayLabel[0];
	
	for (int i=0; i< elToSplit.length()+1; i++)
	{
		int nMasterPanelFinish=FALSE;
		int nMasterPanelRightLength=TRUE;
		if (i>=elToSplit.length())
		{
			nMasterPanelFinish=TRUE;
		}
		else
		{
			if (i >0)
				if (nMasterID[i]!=nMasterID[i-1] )
				{
					nMasterPanelFinish=TRUE;
				}
		}
		
		if (nMasterPanelFinish)
		{
			//Check the max Length of the Master Panel
			if (abs(elLastCreated.vecX().dotProduct(elLastCreated.ptStartOutline()-elLastCreated.ptEndOutline()))>dMinWallLength)
			{
				if (elSingleElements.length()>0)
				{
					//Insert the Milling TSL
					//This case is when the master panel change, so the Milling needs to be aplied to the las master panel with the single elements on it
					PLine plAllOp[0];
					//Point3d ptSplitLeft[0];
					//Point3d ptSplitRight[0];
					//Point3d ptSplitTop[0];
					
					//Map to Export
					Map mp;
					mp.setInt("nZone", 1);
					mp.setInt("nMaster", TRUE);
					
					for (int j=0; j<elSingleElements.length(); j++)
					{	
						PLine plOp[0];
						Map mpMill;
						//String strLiftingHoles=strMilling;
						TslInst elTSLs[]=elSingleElements[j].tslInstAttached();
						for (int n=0; n<elTSLs.length(); n++)
						{
							if (elTSLs[n].scriptName()==strMilling)
							{
								Map mpTSL=elTSLs[n].map();
								if (mpTSL.hasMap("mpMill"))
								{
									mpMill=mpTSL.getMap("mpMill");
									//break;
								}
							}
							if (elTSLs[n].scriptName()=="IS_Pocket_Point Load")
							{
								Map mpTSL=elTSLs[n].map();
								if (mpTSL.hasMap("mpMill"))
								{
									Map mpMl=mpTSL.getMap("mpMill");
									for( int m=0; m<mpMl.length(); m++ )
									{
										 if (mpMl.keyAt(m)=="plOp")
										{
											plOp.append(mpMl.getPLine(m));
										}
									}
								}
							}
	
						}
						for( int n=0; n<mpMill.length(); n++ )
						{
							 if (mpMill.keyAt(n)=="plOp")
							{
								plOp.append(mpMill.getPLine(n));
							}
						}
						for (int n=0; n<plOp.length(); n++)
						{
							plOp[n].transformBy(csLastCoorSys[j]);
							mp.appendPLine("plOp", plOp[n]);
						}
	
						for( int n=0; n<mpMill.length(); n++ )
						{
							if (mpMill.keyAt(n)=="mpMillSide")
							{
								Map mpMillSide=mpMill.getMap(n);
								Point3d ptArSplitRight[0];
								ptArSplitRight.append(mpMillSide.getPoint3dArray("ptMill"));
								ptArSplitRight=csLastCoorSys[j].transformPoints(ptArSplitRight);
								mpMillSide.setPoint3dArray("ptMill", ptArSplitRight);
								mp.appendMap("mpMillSide", mpMillSide);
								//ptSplitRight.append(ptArSplitRight);
							}
						}
					}
	
					//************//
					///Insert the Milling TSL
					//Clonning TSL 
					TslInst tsl;
					String sScriptName = strMilling; // name of the script
					Vector3d vecUcsX = _XW;
					Vector3d vecUcsY = _YW;
					Entity lstEnts[1];
					Beam lstBeams[0];
					Point3d lstPoints[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
					lstPropInt.append(1);
					Map mpToClone;
					mpToClone.setMap("mpMill", mp);
					lstEnts.setLength(0);
					lstEnts.append(elLastCreated);
					tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
					
					//************//
					///Insert the label TSL
					
					//Clonning TSL
					TslInst tslLabel;
					sScriptName = strLabel; // name of the script
					lstEnts.setLength(0);
					lstBeams.setLength(0);
					lstPoints.setLength(0);
					lstPropInt.setLength(0);
					lstPropString.setLength(0);
					lstPropDouble.setLength(0);

					lstPropDouble.append(-200);
					lstPropDouble.append(20);
					lstPropString.append("hsbLABEL");
					lstEnts.append(elLastCreated);
					
					
					Map mpToCloneLabel;
					Map mpLabel;
					mpLabel.setPoint3dArray("ptLocation", ptDisplayLabel);
					for (int j=0; j<strSingleLabel.length(); j++)
					{
						mpLabel.appendString("sWallCode", strSingleLabel[j]);
						mpLabel.appendString("sWidth", sWidth[j]);
						mpLabel.appendString("sLength", sLength[j]);
						mpLabel.appendString("sHeight", sHeight[j]);
					}
					mpToCloneLabel.setMap("mpLabel", mpLabel);
					
					
					tslLabel.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToCloneLabel);
					
					strSingleLabel.setLength(0);
					sWidth.setLength(0);
					sLength.setLength(0);
					sHeight.setLength(0);
					ptDisplayLabel.setLength(0);
					
					//Clone the set Master Panel Information TSL on the individual Elements
					TslInst tslPanelInfo;
					sScriptName = strPanelInfo; // name of the scriptstrPanelInfo
					Element elToCloneInfo[0];
					lstBeams.setLength(0);
					lstPoints.setLength(0);
					lstPropInt.setLength(0);
					lstPropString.setLength(0);
					lstPropDouble.setLength(0);
					elToCloneInfo.append(elSingleElements);
					elToCloneInfo.append(elLastCreated);
					tslPanelInfo.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, elToCloneInfo, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	
				}
			}
			else //The MP is smaller that the property so it will be erase
			{
				nMasterPanelRightLength=FALSE;
				//reportWarning("Please check the length of MasterPanel "+elLastCreated.number());
				GenBeam gBeam[]=elLastCreated.genBeam();
				for (int g=0; g<gBeam.length(); g++)
				{
					gBeam[g].dbErase();
				}
				elLastCreated.dbErase();
			}
		}//Master Panel Creation Finish... Go to Next MP

		if (i>=elToSplit.length())
		{
			break;
		}
		
		if (nMasterPanelRightLength)
		{
		
		int bInvert=FALSE;
		if (elToSplit[i].vecX().dotProduct(vDirection[i])<0)
			bInvert=TRUE;

		ElementWallSF elMW=elToSplit[i];
		CoordSys csEl = elMW.coordSys();
		
		///////////////////
		double dDistToMove=0;
		
		double dWidth;
		double dLength;
		double dHeight; 
		
		PLine plOutEl=elMW.plOutlineWall();
		LineSeg lsMW=elMW.segmentMinMax();
		
		dWidth=abs(elMW.vecZ().dotProduct(lsMW.ptStart()-lsMW.ptEnd()));
		dLength=abs(elMW.vecX().dotProduct(lsMW.ptStart()-lsMW.ptEnd()));
		dHeight=abs(elMW.vecY().dotProduct(lsMW.ptStart()-lsMW.ptEnd()));
		
		for (int n=i; n<nMasterID.length()-1; n++)
		{
			if (nMasterID[n]==nMasterID[n+1] && bInvert==TRUE)
			{
			
				double dElLengthNew=abs(elToSplit[n+1].vecX().dotProduct(elToSplit[n+1].ptEndOutline()-elToSplit[n+1].ptStartOutline()));
				
				//The information will be store: token 0 = Left... token 1 = Right
				double dElGap=U(50);
				
				String sSubTypeElOrg=elToSplit[n].subType();
				String sPartLeftOrg=sSubTypeElOrg.token(0);
				String sPartRightOrg=sSubTypeElOrg.token(1);
				
				String sSubTypeElNew=elToSplit[n+1].subType();
				String sPartLeftNew=sSubTypeElNew.token(0);
				String sPartRightNew=sSubTypeElNew.token(1);
				
				//The wall is going to be created at the left of the previous wall
				if ((sPartLeftOrg=="1" && sPartRightNew=="1") || (sPartRightOrg=="1" && sPartLeftNew=="1"))
					dElGap=U(90);
				
				dDistToMove+=dElLengthNew+dElGap;
				

			}
			else
			{
				break;
			}
		}
		////////////////////

		if (i>0)
		{
			double dElLength=abs(elToSplit[i-1].vecX().dotProduct(elToSplit[i-1].ptEndOutline()-elToSplit[i-1].ptStartOutline()));
			double dElLengthNew=abs(elToSplit[i].vecX().dotProduct(elToSplit[i].ptEndOutline()-elToSplit[i].ptStartOutline()));
			
			//The information will be store: token 0 = Left... token 1 = Right
			double dElGap=U(50);
			String sSubTypeElOrg=elToSplit[i-1].subType();
			String sSubTypeElNew=elToSplit[i].subType();
			
			String sPartLeftOrg=sSubTypeElOrg.token(0);

			String sPartRightOrg=sSubTypeElOrg.token(1);
		
			String sPartLeftNew=sSubTypeElNew.token(0);

			String sPartRightNew=sSubTypeElNew.token(1);
			
			if (nMasterID[i]==nMasterID[i-1])
			{
				//Same Master Panel
				if (bInvert)
				{
					//The wall is going to be created at the left of the previous wall
					if (sPartLeftOrg=="1" && sPartRightNew=="1")
						dElGap=U(90);
					
					//ptStartMW=ptStartMW-_XW*((dElLengthNew)+dElGap);//Change to  fix ... ptStartMW=ptStartMW-_XW*((dElLengthNew)+dElGap);
					
				}
				else
				{
					//The wall is going to be created at the right of the previous wall
					if (sPartRightOrg=="1" || sPartLeftNew=="1")
						dElGap=U(90);
					ptStartMW=ptStartMW+_XW*((dElLength)+dElGap);
				}
			}
			else
			{
				//Diferen Master Panel
				ptToMulti=ptToMulti-_YW*dOffsetWalls;
				ptStartMW=ptToMulti;
				//dDistToMove=0;

			}
		}
		
		CoordSys csNewWall;
		csNewWall.setToAlignCoordSys(csEl.ptOrg(), csEl.vecX(), csEl.vecY(), csEl.vecZ(), ptStartMW, _XW, _ZW, -_YW);
		csNewWall.transformBy(_XW*dDistToMove);
		
		//reportNotice("\n Dist: "+dDistToMove);
		
		int bJoinSheet=FALSE;
		if (i>0)
		{
			if (nMasterID[i]!=nMasterID[i-1])
			{	
				//Start the creation of a new Master Panel
				
				//csLastCoorSys[csLastCoorSys.length()-1].transformBy(_XW*dDistToMove);	//	New
				
				elSingleElements.setLength(0);
				csLastCoorSys.setLength(0);
				elSingleElements.append(elMW);
				csLastCoorSys.append(csNewWall);
				Entity ent = elMW.dbCopy();
				ent.transformBy(csNewWall);
				ElementWallSF elNew=(ElementWallSF) ent;
				if (elNew.bIsValid())
				{
					elLastCreated=elNew;
					nLocationLastCreated=i;
					MasterPanels.append(elNew);
					
					//Set the values for the labels
					String sElName=elMW.number();
					String sElCode=elMW.code();
					strSingleLabel.append(sElName+" - "+sElCode);
					
					sWidth.append(dWidth);
					sLength.append(dLength);
					sHeight.append(dHeight);

					Point3d ptDispLabel=elMW.ptOrg();
					ptDispLabel.transformBy(csNewWall);
					ptDisplayLabel.append(ptDispLabel);
					
					//elNew.setPtStartOutline(elNew.ptStartOutline());
					//elNew.setPtEndOutline(elNew.ptEndOutline());
					Wall wl=(Wall) elNew;
					if (wl.bIsValid())
					{
						Line ln(wl.ptStart(), _XW);
						if (bReverse[i])
						{
							//reportNotice("\n N1");
							//wl.setStartEnd(ln.closestPointTo(elLastCreated.ptEndOutline()), ln.closestPointTo(elLastCreated.ptStartOutline()));//AJ
							//wl.setStartEnd(ln.closestPointTo(elNew.ptStartOutline()), ln.closestPointTo(elNew.ptEndOutline()));//AJ
						}
						else
						{
							//reportNotice("\n N2");
							//wl.setStartEnd(ln.closestPointTo(elNew.ptStartOutline()), ln.closestPointTo(elNew.ptEndOutline()));
						}
					}
				}
				//grp.setNamePart(2, elNew.number());
				//grp.addEntity(elNew, TRUE);
			}
			else
			{
				csLastCoorSys.append(csNewWall);
				elSingleElements.append(elMW);
				
				Point3d ptEndMW=elMW.ptEndOutline();
				if (bReverse[i])
					ptEndMW=elMW.ptStartOutline();

				ptEndMW.transformBy(csNewWall);
				
				Point3d ptStartMW=elMW.ptStartOutline();
				if (bReverse[i])
					ptStartMW=elMW.ptEndOutline();

				ptStartMW.transformBy(csNewWall);
				
				Point3d ptNewEnd=elLastCreated.ptStartOutline();
				if (bReverse[nLocationLastCreated])//nLocationLastCreated
					ptNewEnd=elLastCreated.ptEndOutline();
				
				Point3d ptNewStart=elLastCreated.ptEndOutline();
				if (bReverse[nLocationLastCreated])//nLocationLastCreated
					ptNewStart=elLastCreated.ptStartOutline();

				//elLastCreated.setPtEndOutline(ptEndMW);

				ptNewEnd.vis();
				ptEndMW.vis();
				Wall wl=(Wall) elLastCreated;
				if (wl.bIsValid())
				{
					
					//Set the values for the labels
					String sElName=elMW.number();
					String sElCode=elMW.code();
					strSingleLabel.append(sElName+" - "+sElCode);
					sWidth.append(dWidth);
					sLength.append(dLength);
					sHeight.append(dHeight);
					
					Point3d ptDispLabel=elMW.ptOrg();
					ptDispLabel.transformBy(csNewWall);
					ptDisplayLabel.append(ptDispLabel);

					
					
					Line ln(wl.ptStart(), _XW);
					if (bReverse[nLocationLastCreated])//[nLocationLastCreated]
					{
						
						//wl.setStartEnd(ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
						
						if (bInvert)
						{
							//reportNotice("\n S1");
							LineSeg lsArrow (ln.closestPointTo(ptNewStart), ln.closestPointTo(ptStartMW));
							wl.setStartEnd(ln.closestPointTo(ptNewStart), ln.closestPointTo(ptStartMW));
							elLastCreated.setPtArrow(lsArrow.ptMid());
						}
						else
						{
							//reportNotice("\n S2");
							LineSeg lsArrow (ln.closestPointTo(ptEndMW), ln.closestPointTo(ptNewEnd));
							wl.setStartEnd( ln.closestPointTo(ptEndMW), ln.closestPointTo(ptNewEnd));
							//wl.setStartEnd( ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
							
							

							elLastCreated.setPtArrow(lsArrow.ptMid());
						}
						//wl.setStartEnd(ln.closestPointTo(ptEndMW), ln.closestPointTo(elLastCreated.ptStartOutline())); //AJ
					}
					else
					{
						//reportNotice("\n S2");
						if (bInvert)
						{
							//reportNotice("\n S3");
							LineSeg lsArrow (ln.closestPointTo(ptStartMW), ln.closestPointTo(ptNewStart));
							wl.setStartEnd(ln.closestPointTo(ptStartMW), ln.closestPointTo(ptNewStart));
							elLastCreated.setPtArrow(lsArrow.ptMid());
						}
						else
						{
							//reportNotice("\n S4");
							LineSeg lsArrow (ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
							wl.setStartEnd(ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
							elLastCreated.setPtArrow(lsArrow.ptMid());
						}
						//wl.setStartEnd(ln.closestPointTo(elLastCreated.ptStartOutline()), ln.closestPointTo(ptEndMW));
					}
				}

				bJoinSheet=TRUE;
			}
		}
		else
		{

			csLastCoorSys.append(csNewWall);
			elSingleElements.append(elMW);
			Entity ent = elMW.dbCopy();
			ent.transformBy(csNewWall);
			ElementWallSF elNew=(ElementWallSF) ent;
			if (elNew.bIsValid())
			{
				elLastCreated=elNew;
				nLocationLastCreated=i;
				MasterPanels.append(elNew);
				

				//Set the values for the labels
				String sElName=elMW.number();
				String sElCode=elMW.code();
				strSingleLabel.append(sElName+" - "+sElCode);
				sWidth.append(dWidth);
				sLength.append(dLength);
				sHeight.append(dHeight);
				
				Point3d ptDispLabel=elMW.ptOrg();
				ptDispLabel.transformBy(csNewWall);
				ptDisplayLabel.append(ptDispLabel);
				
				//elNew.setPtStartOutline(elNew.ptStartOutline());
				//elNew.setPtEndOutline(elNew.ptEndOutline());
				Wall wl=(Wall) elNew;
				if (wl.bIsValid())
				{
					Line ln(wl.ptStart(), _XW);
					if (bReverse[i])
					{
						//reportNotice("\n T1");
						//wl.setStartEnd(ln.closestPointTo(elNew.ptEndOutline()), ln.closestPointTo(elNew.ptStartOutline()));
					}
					else
					{
						//reportNotice("\n T2");
						//wl.setStartEnd(ln.closestPointTo(elNew.ptStartOutline()), ln.closestPointTo(elNew.ptEndOutline()));
					}
				}
			}
			//grp.setNamePart(2, elNew.number());
			//grp.addEntity(elNew, TRUE);
		}
		//
		//
		
		
		/*
		Opening op[]=elToSplit[i].opening();

		for (int i=0; i<op.length(); i++)
		{
			Point3d ptOrgOpMW=op[i].coordSys().ptOrg();
			ptOrgOpMW.transformBy(csNewWall);
			//LineSeg ls(ptOrgOpMW-_ZW*U(40), ptOrgOpMW-_ZW*U(40));
			//dp.draw(ls);
			
			double dA1=elMW.vecX().dotProduct(op[i].coordSys().ptOrg()-elMW.ptOrg());
			Entity entNew=op[i].dbCopy();
			OpeningSF opNew= (OpeningSF) entNew;
			if (opNew.bIsValid())
			{
				
				opNew.transformBy(csNewWall);
			
				opNew.assignToElementGroup(elLastCreated, TRUE);
				
				CoordSys csOp=opNew.coordSys();
				
				CoordSys csNewOp;
				csNewOp.setToAlignCoordSys(csOp.ptOrg(), csOp.vecX(), csOp.vecY(), csOp.vecZ(), ptOrgOpMW, _XW, _ZW, -_YW);
				
				
				PLine plOp=opNew.plShape();
				Point3d ptAll[]=plOp.vertexPoints(TRUE);
				blk.visualize(ptAll[0], 1);
				
				//opNew.transformBy(csNewOp);
				
				//double dB1=_XW.dotProduct(ptOrgOpMW-ptAux);
				//reportNotice("\n A: "+dB1);
				
				
				//opNew.transformBy(_XW*U(800));
				
				//reportNotice(elLastCreated.number());
				//opNew.transformBy(_XW*dA1);
				//grp.addEntity(bmNew, TRUE, 0, 'Z');
				
				
			}
			//opNew
		}*/

	
		Beam bm[]=elMW.beam();
		for (int i=0; i<bm.length(); i++)
		{
			Beam bmNew=bm[i].dbCopy();
			bmNew.transformBy(csNewWall);
			//grp.addEntity(bmNew, TRUE, 0, 'Z');
			bmNew.assignToElementGroup(elLastCreated, TRUE, 0, 'Z');
		}
	
		Sheet sh1[]=elMW.sheet(1);
		for (int i=0; i<sh1.length(); i++)
		{
			Sheet shNew=sh1[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 1, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, 1, 'Z');
		}
		
		Sheet sh6[]=elMW.sheet(-1);
		for (int i=0; i<sh6.length(); i++)
		{
			Sheet shNew=sh6[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, -1, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -1, 'Z');
		}
		
		
		if (bJoinSheet)
		{
			//Joint the sheets of zone 1
			//reportNotice("\n "+ elLastCreated.number());
			Sheet shZone1[]=elLastCreated.sheet(1);
			Plane pln(elLastCreated.ptOrg(), elLastCreated.vecZ());
			PlaneProfile ppSheet(pln);
			PLine plSheetOpening[0];
			for (int k=0; k<shZone1.length(); k++)
			{
				if (k==0)
				{
					ppSheet=shZone1[k].profShape();
					PLine plAllRings[]=ppSheet.allRings();
					int nRingIsOp[]=ppSheet.ringIsOpening();
					for (int n=0; n<plAllRings.length(); n++)
					{
						if (nRingIsOp[n]==TRUE)
						{
							plSheetOpening.append(plAllRings[n]);
						}
					}
					ppSheet.shrink(U(-100));
				}
				else
				{
					PlaneProfile ppNew=shZone1[k].profShape();
					PLine plAllRings[]=ppSheet.allRings();
					int nRingIsOp[]=ppSheet.ringIsOpening();
					for (int n=0; n<plAllRings.length(); n++)
					{
						if (nRingIsOp[n]==TRUE)
						{
							plSheetOpening.append(plAllRings[n]);
						}
					}

					ppNew.shrink(U(-100));
					ppSheet.unionWith(ppNew);
					
				}
			}
			ppSheet.shrink(U(100));
			PLine plNewSheetAll[]=ppSheet.allRings();
			if (plNewSheetAll.length()>=1)
			{
				PLine plNewSheet=plNewSheetAll[0];
				shZone1[0].joinRing(plNewSheet, FALSE);
				for (int k=1; k<shZone1.length(); k++)
				{
					shZone1[k].dbErase();
				}
				//Add the openings to the sheet again
				for (int k=0; k<shZone1.length(); k++)
				{
					for (int n=0; n<plSheetOpening.length(); n++)
					{
						shZone1[k].joinRing(plSheetOpening[n], TRUE);
					}
				}
			}	
			//Joint the sheets of zone 6
			Sheet shZone6[]=elLastCreated.sheet(-1);
			PlaneProfile ppSheet6(pln);
			plSheetOpening.setLength(0);
			for (int k=0; k<shZone6.length(); k++)
			{
				if (k==0)
				{
					ppSheet6=shZone6[k].profShape();
					PLine plAllRings[]=ppSheet.allRings();
					int nRingIsOp[]=ppSheet.ringIsOpening();
					for (int n=0; n<plAllRings.length(); n++)
					{
						if (nRingIsOp[n]==TRUE)
						{
							plSheetOpening.append(plAllRings[n]);
						}
					}
					ppSheet6.shrink(U(-100));
				}
				else
				{
					PlaneProfile ppNew=shZone6[k].profShape();
					PLine plAllRings[]=ppSheet.allRings();
					int nRingIsOp[]=ppSheet.ringIsOpening();
					for (int n=0; n<plAllRings.length(); n++)
					{
						if (nRingIsOp[n]==TRUE)
						{
							plSheetOpening.append(plAllRings[n]);
						}
					}
					ppNew.shrink(U(-100));
					ppSheet6.unionWith(ppNew);
					
				}
			}
			ppSheet6.shrink(U(100));
			PLine plNewSheetAll6[]=ppSheet6.allRings();
			if (plNewSheetAll6.length()>=1)
			{
				PLine plNewSheet6=plNewSheetAll6[0];
				shZone6[0].joinRing(plNewSheet6, FALSE);
				for (int k=1; k<shZone6.length(); k++)
				{
					shZone6[k].dbErase();
				}
				for (int k=0; k<shZone6.length(); k++)
				{
					for (int n=0; n<plSheetOpening.length(); n++)
					{
						shZone6[k].joinRing(plSheetOpening[n], TRUE);
					}
				}
			}
		}

		Sheet sh2[]=elMW.sheet(2);
		for (int i=0; i<sh2.length(); i++)
		{
			Sheet shNew=sh2[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 2, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, 2, 'Z');
		}

		Sheet sh7[]=elMW.sheet(-2);
		for (int i=0; i<sh7.length(); i++)
		{
			Sheet shNew=sh7[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, -2, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -2, 'Z');
		}
		
		Sheet sh3[]=elMW.sheet(3);
		for (int i=0; i<sh3.length(); i++)
		{
			Sheet shNew=sh3[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, 3, 'Z');
		}
		
		Sheet sh8[]=elMW.sheet(-3);
		for (int i=0; i<sh8.length(); i++)
		{
			Sheet shNew=sh8[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -3, 'Z');
		}


		Sheet sh4[]=elMW.sheet(4);
		for (int i=0; i<sh4.length(); i++)
		{
			Sheet shNew=sh4[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, 4, 'Z');
		}
		
		Sheet sh9[]=elMW.sheet(-4);
		for (int i=0; i<sh9.length(); i++)
		{
			Sheet shNew=sh9[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -4, 'Z');
		}

		
		Sheet sh10[]=elMW.sheet(-5);
		for (int i=0; i<sh10.length(); i++)
		{
			Sheet shNew=sh10[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, -3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -5, 'Z');
		}
		
		
		Map mpDrill;
		Point3d ptValidDrills[0];
		
		TslInst elTSLs[]=elMW.tslInstAttached();
		for (int n=0; n<elTSLs.length(); n++)
		{
			if (elTSLs[n].scriptName()==strLiftingHoles)
			{
				Map mpTSL=elTSLs[n].map();
				if (mpTSL.hasMap("mpDrill"))
				{
					mpDrill=mpTSL.getMap("mpDrill");
					if (mpDrill.hasPoint3dArray("ptDrill"))
						ptValidDrills.append(mpDrill.getPoint3dArray("ptDrill"));
					//break;
				}
			}
		}
		//int nToolIndexDrl=0;
		double dOffSet=0;
		double dOffSetCenters=0;
		double dMaxDis=0;
		double dDiam=0;
		
		//if (mpDrill.hasInt("nToolIndex"))
		//	nToolIndexDrl=mpDrill.getInt("nToolIndex");
		
		if (mpDrill.hasDouble("dOffSet"))
			dOffSet=mpDrill.getDouble("dOffSet");

		if (mpDrill.hasDouble("dOffSetCenters"))
			dOffSetCenters=mpDrill.getDouble("dOffSetCenters");
		
		if (mpDrill.hasDouble("dMaxDis"))
			dMaxDis=mpDrill.getDouble("dMaxDis");
			
		if (mpDrill.hasDouble("dDiam"))
			dDiam=mpDrill.getDouble("dDiam");
			
		//if (mpDrill.hasPoint3dArray("ptDrill"))
		//	ptValidDrills=mpDrill.getPoint3dArray("ptDrill");
		
		ptValidDrills=csNewWall.transformPoints(ptValidDrills);

		//for (int n=0; n<ptValidDrills.length(); n++)
		//{
		//	ptValidDrills[n]=ptValidDrills[n].transformBy(csNewWall);
		//}
		mpDrill.setPoint3dArray("ptDrill", ptValidDrills);
		mpDrill.setInt("nMaster", TRUE);
		
		if (dDiam>0 && ptValidDrills.length()>0)
		{

			//Clonning TSL 
			TslInst tsl;
			String sScriptName = strLiftingHoles; // name of the script
			Vector3d vecUcsX = _XW;
			Vector3d vecUcsY = _YW;
			Entity lstEnts[1];
			Beam lstBeams[0];
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			Map mpToClone;
			mpToClone.setMap("mpDrill", mpDrill);
			lstPropDouble.append(dOffSet);
			lstPropDouble.append(dOffSetCenters);
			lstPropDouble.append(dMaxDis);
			lstPropDouble.append(dDiam);
			lstEnts.setLength(0);
			lstEnts.append(elLastCreated);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
		}

		}//End Check if MP is bigger than property
		
	}
	
	//for (int i=0; i< MasterPanels.length(); i++)
	//{
	//	CoordSys csMasterPanels;
	//	csMasterPanels.setToAlignCoordSys(MasterPanels[i].ptOrg(), MasterPanels[i].vecX(), MasterPanels[i].vecY(), MasterPanels[i].vecZ(), MasterPanels[i].ptOrg(), _XW, _YW, _ZW);
	//	MasterPanels[i].transformBy(csMasterPanels);
	//}

	
	/*
	//Add all the Master Panels to the Right Group
	Group gGroup=elToSplit[0].elementGroup();
	String strNamePart0 = gGroup.namePart(0);
	String strNamePart1 = gGroup.namePart(1);
	strNamePart1=strNamePart1+"_Master Panel";
	//String strElName=elNew.code()+elNew.number();
	//Group grp(strNamePart0+ "\\" + strNamePart1 + "\\" +strElName);
	Group grp(strNamePart0+ "\\" + strNamePart1);
	for (int i=0; i< MasterPanels.length(); i++)
	{
		Beam bmMP[]=MasterPanels[i].beam();
		reportNotice(bmMP.length());
		Sheet shMP[]=MasterPanels[i].sheet();
		String strElName="MP"+(i+1);
		grp.setNamePart(2, strElName);
		grp.addEntity(MasterPanels[i], TRUE);
		for (int n=0; n<bmMP.length(); n++)
		{
			grp.addEntity(bmMP[n], TRUE);
		}
		for (int n=0; n<shMP.length(); n++)
		{
			grp.addEntity(shMP[n], TRUE);
		}
		
	}
	*/
}

Display dp(nColor);
dp.lineType(sLineType);
String sLength[0];
for (int n=0; n<_Map.length(); n++)
{
	if (_Map.keyAt(n)=="dMPLength")
	{
		sLength.append(_Map.getString(n));
	}
}

//reportNotice("\n"+sLength.length());
//reportNotice("\n"+_PtG.length());

for (int i=0; i<_PtG.length(); i++)
{
	//LineSeg ls2 (ptAllSplit[i]+_YW*U(100), ptAllSplit[i]-_YW*U(100));
	//dp.draw(ls2);
	
	//ptAllSplit[i].vis();
	if ((_PtG[i]-Point3d(0, 0, -100)).length()>U(1))
	{
		LineSeg ls (_PtG[i]+elToSplit[i].vecZ()*U(300), _PtG[i]-elToSplit[i].vecZ()*U(300));
		dp.draw(ls);
		if (sLength.length()>0)
			if (sLength[i]!="")
				dp.draw(sLength[i], _PtG[i]+elToSplit[i].vecZ()*U(300), _XW, _YW, 1.1, 1.1);
	}
}

if (nShowWalls)
{
	Hatch hatchType(sHatch, dHatchScale);
	for (int i=0; i<_Element.length(); i++)
	{
		
		Element el=_Element[i];
		CoordSys csEl=el.coordSys();
		CoordSys csZ (csEl.ptOrg(), csEl.vecX(), -csEl.vecZ(), csEl.vecY());
		PlaneProfile ppEl(csZ);
		PLine plOutWall=el.plOutlineWall();
		ppEl.joinRing(plOutWall, FALSE);
		ppEl.shrink(U(4));
		dp.draw(ppEl, hatchType);
	}
}


//visualize _Pt0
double dHSymbol = dSymbolsize;
PLine plSymbol1(_ZW);
plSymbol1.addVertex(_Pt0 + _XW * 0.5 * dHSymbol);
plSymbol1.addVertex(_Pt0 - _XW * 0.5 * dHSymbol);
dp.draw( plSymbol1 );
PLine plSymbol2(_ZW);
plSymbol2.addVertex(_Pt0 + _YW * 0.5 * dHSymbol);
plSymbol2.addVertex(_Pt0 - _YW * 0.5 * dHSymbol);
dp.draw( plSymbol2 );
PLine plSymbol3(_ZW);
plSymbol3.addVertex(_Pt0);_Pt0.vis();
plSymbol3.addVertex(_Pt0 + _YW * 0.25 * dHSymbol);
plSymbol3.addVertex(_Pt0 + _XW * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol3.close();
dp.draw(plSymbol3);
PLine plSymbol4(_ZW);
plSymbol4.addVertex(_Pt0);_Pt0.vis();
plSymbol4.addVertex(_Pt0 - _YW * 0.25 * dHSymbol);
plSymbol4.addVertex(_Pt0 - _XW * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol4.close();
dp.draw(plSymbol4);
PLine plSymbol5(_ZW);
plSymbol5.addVertex(_Pt0);_Pt0.vis();
plSymbol5.addVertex(_Pt0 - _XW * 0.25 * dHSymbol);
plSymbol5.addVertex(_Pt0 + _YW * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol5.close();
PlaneProfile ppSymbol5(plSymbol5);
dp.draw(ppSymbol5, _kDrawFilled);
PLine plSymbol6(_ZW);
plSymbol6.addVertex(_Pt0);_Pt0.vis();
plSymbol6.addVertex(_Pt0 + _XW * 0.25 * dHSymbol);
plSymbol6.addVertex(_Pt0 - _YW * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol6.close();
PlaneProfile ppSymbol6(plSymbol6);
dp.draw(ppSymbol6, _kDrawFilled);

_Pt0.vis(2);


_Map.setInt("nExecutionMode",  1);































#End
#BeginThumbnail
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
M]H9<`ALGV70M&YOKC^U[Y?\`EUM'*VT;>DDW63!!!6,!6!!6:LS5=2FU?5+B
M_G6-'F?(CB!$<2]%1`2<(J@*H[``=J`*5%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__
!V44`
`



#End
