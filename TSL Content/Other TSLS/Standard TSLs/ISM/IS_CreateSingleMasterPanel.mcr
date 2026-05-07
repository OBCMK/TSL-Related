#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
26.02.2010  -  version 1.0








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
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
*/

Unit(1,"mm"); // script uses mm

PropDouble dMaxWallLength (0, U(5980), T("Maximun Wall Length"));
PropDouble dMinDistanceToWindow(1, U(200), T("Minimun Distance to Window"));
PropDouble dMinDistanceToWallEdge(2, U(300), T("Minimun Distance to Wall Edge"));

String sNoYes[]={"No", "Yes"};

PropString sInternal(0, sNoYes, T("Internal Wall"));
sInternal.setDescription("If this option is set to YES then when a master panel is created  the single elements are added in the order that they where selected");
int nInternal=sNoYes.find(sInternal, 0);

PropString sDimStyle(1, _DimStyles, T("Dimension Style"));
PropString sLineType(2, _LineTypes, T("Line Type"));

PropInt nColor (0, 2, T("Color"));
nColor.setDescription("Color that will take all the displays");

PropString sShowWalls(3, sNoYes, T("Show Outline of Selected Walls"));
sShowWalls.setDescription("This option awill draw an outline of the elements that were select by the TSL");
int nShowWalls=sNoYes.find(sShowWalls, 0);

double dMinWallLength=U(2700);
double dOffsetWalls=U(3500);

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
double dDistanceAB[0];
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
				double dElGap=U(90);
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
								dElGap=U(50);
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
								dElGap=U(50);
						}
					}
				}
				
				dDistanceFromPrevWall+=dElGap;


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
	
						_PtG.append(ptAux);
					}
					nMasterNumeber++;
					nIndNumber=1;
				}
				if (nTimes>10)
				{
					bTryAgain=FALSE;
					reportNotice("No Split");
				}
			}
		}
	}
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
		//_Map.appendInt("nRotation", nRot);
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
	
	//Element elSingleElement
	

	
	for (int i=0; i< elToSplit.length()+1; i++)
	{
		int nMill=FALSE;
		if (i>=elToSplit.length())
		{
			nMill=TRUE;
		}
		else
		{
			if (i >0)
				if (nMasterID[i]!=nMasterID[i-1] )
				{
					nMill=TRUE;
				}
		}
		
		if (nMill)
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

				lstPropDouble.append(100);
				lstPropString.append(sDimStyle);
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
			//Check the max Length of the Master Panel
			if (abs(elLastCreated.vecX().dotProduct(elLastCreated.ptStartOutline()-elLastCreated.ptEndOutline()))>dMaxWallLength+U(1))
			{
				//reportWarning("Please check the length of MasterPanel "+elLastCreated.number());
			}
		}
		if (i>=elToSplit.length())
		{
			break;
		}
		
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
				double dElGap=U(90);
				
				String sSubTypeElOrg=elToSplit[n].subType();
				String sPartLeftOrg=sSubTypeElOrg.token(0);
				String sPartRightOrg=sSubTypeElOrg.token(1);
				
				String sSubTypeElNew=elToSplit[n+1].subType();
				String sPartLeftNew=sSubTypeElNew.token(0);
				String sPartRightNew=sSubTypeElNew.token(1);
				
				//The wall is going to be created at the left of the previous wall
				if ((sPartLeftOrg=="1" && sPartRightNew=="1") || (sPartRightOrg=="1" && sPartLeftNew=="1"))
					dElGap=U(50);
				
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
			double dElGap=U(90);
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
						dElGap=U(50);
					
					//ptStartMW=ptStartMW-_XW*((dElLengthNew)+dElGap);//Change to  fix ... ptStartMW=ptStartMW-_XW*((dElLengthNew)+dElGap);
					
				}
				else
				{
					//The wall is going to be created at the right of the previous wall
					if (sPartRightOrg=="1" || sPartLeftNew=="1")
						dElGap=U(50);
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
						//reportNotice("\n S1");
						//wl.setStartEnd(ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
						
						if (bInvert)
						{
							LineSeg lsArrow (ln.closestPointTo(ptNewStart), ln.closestPointTo(ptStartMW));
							elLastCreated.setPtArrow(lsArrow.ptMid());
							wl.setStartEnd(ln.closestPointTo(ptNewStart), ln.closestPointTo(ptStartMW));
						}
						else
						{
							LineSeg lsArrow (ln.closestPointTo(ptEndMW), ln.closestPointTo(ptNewEnd));
							elLastCreated.setPtArrow(lsArrow.ptMid());
							wl.setStartEnd(ln.closestPointTo(ptEndMW), ln.closestPointTo(ptNewEnd));
						}
						//wl.setStartEnd(ln.closestPointTo(ptEndMW), ln.closestPointTo(elLastCreated.ptStartOutline())); //AJ
					}
					else
					{
						//reportNotice("\n S2");
						if (bInvert)
						{
							LineSeg lsArrow (ln.closestPointTo(ptStartMW), ln.closestPointTo(ptNewStart));
							elLastCreated.setPtArrow(lsArrow.ptMid());
							wl.setStartEnd(ln.closestPointTo(ptStartMW), ln.closestPointTo(ptNewStart));
						}
						else
						{
							LineSeg lsArrow (ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
							elLastCreated.setPtArrow(lsArrow.ptMid());
							wl.setStartEnd(ln.closestPointTo(ptNewEnd), ln.closestPointTo(ptEndMW));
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
		for (int i=0; i<sh3.length(); i++)
		{
			Sheet shNew=sh8[i].dbCopy();
			shNew.transformBy(csNewWall);
			//grp.addEntity(shNew, TRUE, 3, 'Z');
			shNew.assignToElementGroup(elLastCreated, TRUE, -3, 'Z');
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
		
		TslInst elTSLs[]=elMW.tslInstAttached();
		for (int n=0; n<elTSLs.length(); n++)
		{
			if (elTSLs[n].scriptName()==strLiftingHoles)
			{
				Map mpTSL=elTSLs[n].map();
				if (mpTSL.hasMap("mpDrill"))
				{
					mpDrill=mpTSL.getMap("mpDrill");
					break;
				}
			}
		}
		//int nToolIndexDrl=0;
		double dOffSet=0;
		double dOffSetCenters=0;
		double dMaxDis=0;
		double dDiam=0;
		Point3d ptValidDrills[0];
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
			
		if (mpDrill.hasPoint3dArray("ptDrill"))
			ptValidDrills=mpDrill.getPoint3dArray("ptDrill");
		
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

for (int i=0; i<_PtG.length(); i++)
{
	if ((_PtG[i]-Point3d(0, 0, -100)).length()>U(1))
	{
		LineSeg ls (_PtG[i]+elToSplit[i].vecZ()*U(300), _PtG[i]-elToSplit[i].vecZ()*U(300));
		dp.draw(ls);
		//LineSeg ls2 (ptAllSplit[i]+_YW*U(100), ptAllSplit[i]-_YW*U(100));
		//dp.draw(ls2);
	
		//ptAllSplit[i].vis();
	}
}

if (nShowWalls)
{
	for (int i=0; i<_Element.length(); i++)
	{
		
		Element el=_Element[i];
		CoordSys csEl=el.coordSys();
		CoordSys csZ (csEl.ptOrg(), csEl.vecX(), -csEl.vecZ(), csEl.vecY());
		PlaneProfile ppEl(csZ);
		PLine plOutWall=el.plOutlineWall();
		ppEl.joinRing(plOutWall, FALSE);
		ppEl.shrink(U(4));
		dp.draw(ppEl);
	}
}


//visualize _Pt0
double dHSymbol = U(100);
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

#End
