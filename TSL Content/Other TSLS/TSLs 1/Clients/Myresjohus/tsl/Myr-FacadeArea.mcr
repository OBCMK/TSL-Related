#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
29.09.2009  -  version 1.06



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Create areas to apply sheeting distribution.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="29.09.2009"></version>

/// <history>
/// AJ - 1.00 - 19.01.2009 	- Pilot version
/// AJ - 1.01 - 22.01.2009 	- Add area to erase to the map with key AreaToErase
/// AJ - 1.02 - 13.02.2009 	- Add the new structure to clone the Distribution TSL
/// AJ - 1.03 - 16.02.2009 	- Add an option to show the dialog of the TSL
/// AJ - 1.04 - 16.02.2009  	- The reference point for the horizontal distribution starts at the bottom of the frame and fills the area from there.
///							- A property for sheeting on stud centre is added.
///							- The area starts now from the side of the opening
///							- Values are also taken from the side of the opening
///							- The small pieces that were left at the top and at the bottom of the wall after deletion are now also removed
///							- Extra properties are added for offsets to openings
///							- Extra properties are added for offsets for the area to erase
///							- Vertical and horizontal is swapped
///							- An option is added to select two studs. The tsl will redistribute the area between the studs, it automatically finds the openings
///							- A option is added to show the dialog of the distribution tsl. 
///								o This option should be used carefully. Because when you select 10 walls with 1 opening each and the option above and below the dialog box shows 60 times. (2 times for each opening and 3 times for each zone: 10 * 2 * 3 = 60)
///								o The option is added to make it easier to fill the catalogue of the distribution tsl. Once the catalogue is set up this option can be removed again.
///							- Property added to apply the distribution to the zones specified in the area tsl.
/// AJ - 1.05 - 17.02.2009 	- Set the Calalog as when the dialog is shown too.
/// AS - 1.06 - 29.09.2009 	- Adjust size of opening; take outside of module
///							- Swap normal vectors of line-segments of area
/// </history>

//Script uses mm
double dEps = U(.001,"mm");

String sYesNo[]={"No", "Yes"};
String arSCatalogEntries[] = TslInst().getListOfCatalogNames("Myr-FacadeDistribution");

PropString sApplyZ1 (0, sYesNo, "Apply Distribution Zone 1");
PropString sCatalogZ1 (1, arSCatalogEntries, "Catalog Zone 1");

PropString sApplyZ2 (2, sYesNo, "Apply Distribution Zone 2");
PropString sCatalogZ2 (3, arSCatalogEntries, "Catalog Zone 2");

PropString sApplyZ3 (4, sYesNo, "Apply Distribution Zone 3");
PropString sCatalogZ3 (5, arSCatalogEntries, "Catalog Zone 3");

PropString sApplyZ4 (6, sYesNo, "Apply Distribution Zone 4");
PropString sCatalogZ4 (7, arSCatalogEntries, "Catalog Zone 4");

PropString sApplyZ5 (8, sYesNo, "Apply Distribution Zone 5");
PropString sCatalogZ5 (9, arSCatalogEntries, "Catalog Zone 5");

PropString sApplyZ6 (10, sYesNo, "Apply Distribution Zone 6");
PropString sCatalogZ6 (11, arSCatalogEntries, "Catalog Zone 6");

PropString sApplyZ7 (12, sYesNo, "Apply Distribution Zone 7");
PropString sCatalogZ7 (13, arSCatalogEntries, "Catalog Zone 7");

PropString sApplyZ8 (14, sYesNo, "Apply Distribution Zone 8");
PropString sCatalogZ8 (15, arSCatalogEntries, "Catalog Zone 8");

PropString sApplyZ9 (16, sYesNo, "Apply Distribution Zone 9");
PropString sCatalogZ9 (17, arSCatalogEntries, "Catalog Zone 9");


String sTypes[]={"Above", "Below", "Both", "Between", "Between to Bottom", "Between to Top", "Over"};
PropString sType(18, sTypes, "Area Type");
int nType=0;

PropString sShowDia(19, sYesNo, "Show Dialog of Distribution");
int nShowDia=sType.find(sShowDia, 0);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//Insert

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();



	String sOption;
	sOption=getString(T("Specify type to select [Opening/Studs/Element] <Element>"));
	//nOption==0	Opening
	//nOption==1	Studs
	//nOption==2	Element
	if (sOption.makeUpper()=="O") //Opening
	{
		_Map.setInt("nOption", 0);
		_Entity.append(getOpening("Select an Opening"));
	}
	else if (sOption.makeUpper()=="S")	//Studs
	{
		_Map.setInt("nOption", 1);
		_Beam.append(getBeam(T("Select Left Stud")));
		_Beam.append(getBeam(T("Select Right Stud")));
	}
	else	//Elements
	{
		_Map.setInt("nOption", 2);		//Element
		//Select element(s)
		PrEntity ssE(T("|Select one or more elements|"), Element());
		if (ssE.go())
		{
			_Element = ssE.elementSet();
		}
	}
	//return;
}//End bOnInsert

int nApplyZ1=sYesNo.find(sApplyZ1, 0);
int nApplyZ2=sYesNo.find(sApplyZ2, 0);
int nApplyZ3=sYesNo.find(sApplyZ3, 0);
int nApplyZ4=sYesNo.find(sApplyZ4, 0);
int nApplyZ5=sYesNo.find(sApplyZ5, 0);
int nApplyZ6=sYesNo.find(sApplyZ6, 0);
int nApplyZ7=sYesNo.find(sApplyZ7, 0);
int nApplyZ8=sYesNo.find(sApplyZ8, 0);
int nApplyZ9=sYesNo.find(sApplyZ9, 0);

String sCatalogValues[0];
int nZonesToApply[0];
if (nApplyZ1)
{
	nZonesToApply.append(1);
	sCatalogValues.append(sCatalogZ1);
}
if (nApplyZ2)
{
	nZonesToApply.append(2);
	sCatalogValues.append(sCatalogZ2);
}
if (nApplyZ3)
{
	nZonesToApply.append(3);
	sCatalogValues.append(sCatalogZ3);
}
if (nApplyZ4)
{
	nZonesToApply.append(4);
	sCatalogValues.append(sCatalogZ4);
}
if (nApplyZ5)
{
	nZonesToApply.append(5);
	sCatalogValues.append(sCatalogZ5);
}
if (nApplyZ6)
{
	nZonesToApply.append(-1);
	sCatalogValues.append(sCatalogZ6);
}
if (nApplyZ7)
{
	nZonesToApply.append(-2);
	sCatalogValues.append(sCatalogZ7);
}
if (nApplyZ8)
{
	nZonesToApply.append(-3);
	sCatalogValues.append(sCatalogZ8);
}
if (nApplyZ9)
{
	nZonesToApply.append(-4);
	sCatalogValues.append(sCatalogZ9);
}
	
nType=sTypes.find(sType, 0);


Element arSelectedElements[0];
Opening opSelect;

//Area of information need to insert the distribution TSL
int nIndexPL[0];
Element elElement4Area[0];
PlaneProfile ppAllOpenings[0];
PLine plValidAreas[0];
int bAllDistribute[0];
int bAllOpening[0];


int nOption=-1;
if (_Map.hasInt("nOption"))
{
	nOption=_Map.getInt("nOption");
}

if (nOption==0)//Opening
{
	Opening op=(Opening) _Entity[0];
	if (op.bIsValid())
	{
		
		opSelect=op;
		Element el=opSelect.element();
		if (!el.bIsValid())
			reportNotice("No Valid Element for that Opening");

		arSelectedElements.append(el);
	}
	else
	{
		reportNotice("No Valid Opening");
		eraseInstance();
		return;
	}
}
else if (nOption==1)//Stud
{
	if (_Beam.length()<2)
	{
		reportMessage(T("The selected beams can not define a valid area"));
		eraseInstance();
		return;
	}
	Beam bm1=_Beam[0];
	Beam bm2=_Beam[1];

	Element el=bm1.element();
	Element elToValidate=bm2.element();
	if (el.handle()!=elToValidate.handle())
	{
		reportMessage(T("The two beams should be in the same element"));
		eraseInstance();
		return;
	}

	arSelectedElements.append(el);
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	if (abs(vxEl.dotProduct(bm1.ptCen()-bm2.ptCen()))<U(5))
	{
		reportMessage(T("The two beams are too close to each other, not able to create area"));
		eraseInstance();
		return;
	}

	//Area of information need to insert the distribution TSL
	PLine plAllAreas[0];
	int bDistribute[0];
	int bOpening[0];

 	PlaneProfile ppEl=el.profBrutto(0);
	LineSeg lsEl = ppEl.extentInDir(vxEl);
	Point3d ptTopEl=lsEl.ptEnd();
	Point3d ptBottomEl=lsEl.ptStart();
	double dElHeight=abs(vyEl.dotProduct(ptTopEl-ptBottomEl));
	
	Vector3d vxBm1=bm1.vecX();
	if (vxEl.dotProduct(vxBm1)<0)
		vxBm1=-vxBm1;
	Vector3d vxBm2=bm2.vecX();
	if (vxEl.dotProduct(vxBm2)<0)
		vxBm2=-vxBm2;

	Point3d ptTopBm1=bm1.ptCen()+vxBm1*U(3000);
	Point3d ptBottomBm1=bm1.ptCen()-vxBm1*U(3000);
	Point3d ptTopBm2=bm2.ptCen()+vxBm2*U(3000);
	Point3d ptBottomBm2=bm2.ptCen()-vxBm2*U(3000);
	PLine plArea (vzEl);
	plArea.addVertex(ptTopBm1);
	plArea.addVertex(ptTopBm2);
	plArea.addVertex(ptBottomBm2);
	plArea.addVertex(ptBottomBm1);
	plArea.close();

	//Store the information of the area to Erase
	plAllAreas.append(plArea);
	bDistribute.append(FALSE);
	bOpening.append(FALSE);
	//_Map.appendPLine("plArea", plArea);
	
	//Define a PLane Profile of the Area between the two studs
	PlaneProfile ppArea(csEl);
	ppArea.joinRing(plArea, FALSE);
	
	//Area that is intersecting with the element
	ppArea.intersectWith(ppEl);
	
	//Get the Outer ring of the area
	PLine plAllRings[]=ppArea.allRings();
	if (plAllRings.length()<=0)
		return;
	
	//Store the information of the Main area to Distribute
	plAllAreas.append(plAllRings[0]);
	bDistribute.append(TRUE);
	bOpening.append(FALSE);
	//_Map.appendPLine("plArea", plAllRings[0]);
	
	//Collect all the openings from the element and check if it have intersection with the main Area
	PlaneProfile ppOpenings(csEl);
	Opening opAll[]=el.opening();
	for (int k=0; k<opAll.length(); k++)
	{
		PLine plOp=opAll[k].plShape();
		PlaneProfile ppOp(csEl);
		ppOp.joinRing(plOp, FALSE);
		ppOpenings.unionWith(ppOp);
		PlaneProfile ppAux=ppOp;
		ppAux.intersectWith(ppArea);
		if (ppAux.area()>U(1)*U(1))
		{
			//Store the information of the Openings
			plAllAreas.append(plOp);
			bDistribute.append(TRUE);
			bOpening.append(TRUE);
		}
	}

	//Make the Opening bigger so the edges are going to intersect it
	ppOpenings.shrink(-U(5));
	
	//Add the information to the arrays that is needed to create the distribution TSL
	for (int k=0; k<plAllAreas.length(); k++)
	{
		nIndexPL.append(0);
		elElement4Area.append(el);
		plValidAreas.append(plAllAreas[k]);
		ppAllOpenings.append(ppOpenings);
		bAllDistribute.append(bDistribute[k]);
		bAllOpening.append(bOpening[k]);
	}
}
else //Element
{
	arSelectedElements=_Element;
}

if (nOption==0 || nOption==2) //Opening or Element
{
	int nSecuence=0;
	for( int i=0;i<arSelectedElements.length();i++ )
	{
		Element el = arSelectedElements[i];
		if( !el.bIsValid() ){
			continue;
		}
		
		//CoordSys
		CoordSys csEl = el.coordSys();
		Vector3d vxEl = csEl.vecX();
		Vector3d vyEl = csEl.vecY();
		Vector3d vzEl = csEl.vecZ();
		Opening opAll[0];
		
		if (nOption==0)
		{
			opAll.append(opSelect);
		}
		else if (nOption==2)
		{
			opAll=el.opening();
		}
		
		//Area of information need to insert the distribution TSL
		PLine plAllAreas[0];
		int bDistribute[0];
		int bOpening[0];
		
		Beam bmAll[]=el.beam();
		Beam bmVer[]=vxEl.filterBeamsPerpendicularSort(bmAll);
		
		if (bmVer.length()<1)
			continue;
		
		OpeningSF opSF[0];
		PlaneProfile ppWithOp (csEl);
		for ( int j=0;j<opAll.length();j++ )
		{
			
			OpeningSF op = (OpeningSF) opAll[j];
			if (op.bIsValid())
			{
				opSF.append(op);
				ppWithOp.joinRing(op.plShape(), FALSE);
			}
		}
		
		//Make the Opening bigger so the edges are going to intersect it
		ppWithOp.shrink(-U(5));
		
		Point3d ptTopEl;
		Point3d ptBottomEl;
		
		PlaneProfile ppEl=el.profBrutto(0);
		
		LineSeg lsEl = ppEl.extentInDir(vyEl);
		ptTopEl=lsEl.ptEnd();
		ptBottomEl=lsEl.ptStart();
		double dElHeight=abs(vyEl.dotProduct(ptTopEl-ptBottomEl));
	
		
		Point3d ptTLOp[0];
		Point3d ptBLOp[0];
		Point3d ptTROp[0];
		Point3d ptBROp[0];
		for ( int j=0; j<opSF.length(); j++ )
		{
			Point3d ptLeftMod;
			Point3d ptRightMod;
	
			//Point3d ptLeft;
			//Point3d pfRight;
			Plane pln (csEl.ptOrg(), vzEl);
			OpeningSF op=opSF[j];
			PLine plShape=op.plShape();
			Point3d ptAllVertex[]=plShape.vertexPoints(TRUE);
			Point3d ptCenter;
			ptCenter.setToAverage(ptAllVertex);
			
			PlaneProfile ppOp (csEl);
			PlaneProfile ppAux (csEl);
			ppOp.joinRing(plShape, FALSE);
			ppAux=ppOp;
			ppAux.transformBy(-vxEl*op.dGapSide());
			ppAux.unionWith(ppOp);
			ppAux.transformBy(vxEl*op.dGapSide());
			ppAux.unionWith(ppOp);
			ppOp=ppAux;
			ppAux.transformBy(vyEl*op.dGapTop());
			ppAux.unionWith(ppOp);
			ppAux.transformBy(-vyEl*op.dGapBottom());
			ppAux.unionWith(ppOp);
			ppOp=ppAux;
			
			//ptCenterOp.append(ptCenter);
			//plShapeOp.append(plShape);
			//ppOpening.append(ppOp);
			
			
			ppOp.shrink(-U(5));//Increase the size to fin the intersection with the beams
			
			String strBmModule;
			for (int k=0; k<bmVer.length(); k++)
			{
				PlaneProfile ppAreaResult (csEl);
				ppAreaResult=ppOp;
				ppAreaResult.intersectWith(bmVer[k].envelopeBody(TRUE, FALSE).shadowProfile(pln));
				if (ppAreaResult.area()>U(1)*U(1))
				{
					strBmModule=bmVer[k].name("module");
					break;
				}
			}
			Beam bmVerThisModule[0];
			for (int k=0; k<bmVer.length(); k++)
			{
				if (bmVer[k].name("module")==strBmModule)
				{
					bmVerThisModule.append(bmVer[k]);
				}
			}
			if (bmVerThisModule.length()<2)
				continue;
			
			//Set the Left and Right of the Module
			ptLeftMod=bmVerThisModule[0].ptCen() - vxEl * .5 * bmVerThisModule[0].dD(vxEl);
			ptRightMod=bmVerThisModule[bmVerThisModule.length()-1].ptCen() + vxEl * .5 * bmVerThisModule[bmVerThisModule.length()-1].dD(vxEl);
			
			ppOp.shrink(U(5));// Put it back to the original size
			
			Point3d ptGripMidPoints[]=ppOp.getGripEdgeMidPoints();
			int nIndexToMoveLeft=0;
			int nIndexToMoveRight=0;
			
			double dMinDistLeft=U(10000);
			double dMinDistRight=U(10000);
			for (int k=0; k<ptGripMidPoints.length(); k++)
			{
				if (abs(vxEl.dotProduct(ptGripMidPoints[k]-ptLeftMod))<dMinDistLeft)
				{
					dMinDistLeft=abs(vxEl.dotProduct(ptGripMidPoints[k]-ptLeftMod));
					nIndexToMoveLeft=k;
				}
				if (abs(vxEl.dotProduct(ptGripMidPoints[k]-ptRightMod))<dMinDistRight)
				{
					dMinDistRight=abs(vxEl.dotProduct(ptGripMidPoints[k]-ptRightMod));
					nIndexToMoveRight=k;
				}
			}
			ppOp.moveGripEdgeMidPointAt(nIndexToMoveLeft, -vxEl*dMinDistLeft);
			ppOp.moveGripEdgeMidPointAt(nIndexToMoveRight, vxEl*dMinDistRight);
				
			Point3d ptVertexPoints[]=ppOp.getGripVertexPoints();
			ptVertexPoints=Line(ptCenter, vyEl).orderPoints(ptVertexPoints);
			
			Point3d ptLeftOp[0];
			Point3d ptRightOp[0];
			
			for (int k=0; k<ptVertexPoints.length(); k++)
			{
				if (vxEl.dotProduct(ptVertexPoints[k]-ptCenter)<dEps)
				{
					ptLeftOp.append(ptVertexPoints[k]);
				}
				if (vxEl.dotProduct(ptVertexPoints[k]-ptCenter)>dEps)
				{
					ptRightOp.append(ptVertexPoints[k]);
				}
			}
			ptTLOp.append(ptLeftOp[ptLeftOp.length()-1]);
			ptBLOp.append(ptLeftOp[0]);
			ptTROp.append(ptRightOp[ptRightOp.length()-1]);
			ptBROp.append(ptRightOp[0]);
	
		}//End Loop of the Openings
		
		
		//Sort the Openings
		for (int k=0; k<ptTLOp.length()-1; k++)
			for (int l=k+1; l<ptTLOp.length(); l++)
				if( abs(vxEl.dotProduct(ptTLOp[k]-el.ptOrg())) > abs(vxEl.dotProduct(ptTLOp[l]-el.ptOrg())))
				{
					ptTLOp.swap(k, l);
					ptBLOp.swap(k, l);
					ptTROp.swap(k, l);
					ptBROp.swap(k, l);
				}
		
		
		if (nType==0) //Above
		{
			for (int k=0; k<ptTLOp.length(); k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptTLOp[k]);
				plArea.addVertex(ptTROp[k]);
				plArea.addVertex(ptTROp[k]+vyEl*dElHeight);
				plArea.addVertex(ptTLOp[k]+vyEl*dElHeight);
				plArea.close();
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
		
		if (nType==1) //Bellow
		{
			for (int k=0; k<ptTLOp.length(); k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptBLOp[k]-vyEl*dElHeight);
				plArea.addVertex(ptBROp[k]-vyEl*dElHeight);
				plArea.addVertex(ptBROp[k]);
				plArea.addVertex(ptBLOp[k]);
				plArea.close();
				
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];

					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
	
		if (nType==2) //Both
		{
			for (int k=0; k<ptTLOp.length(); k++)
			{
				PLine plAreaT (vzEl);
				plAreaT.addVertex(ptTLOp[k]);
				plAreaT.addVertex(ptTROp[k]);
				plAreaT.addVertex(ptTROp[k]+vyEl*dElHeight);
				plAreaT.addVertex(ptTLOp[k]+vyEl*dElHeight);
				plAreaT.close();
				
				PlaneProfile ppAreaT (csEl);
				ppAreaT.joinRing (plAreaT, FALSE);
				ppAreaT.intersectWith(ppEl);
				
				PLine plAllRingsT[]=ppAreaT.allRings();
				if (plAllRingsT.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plAreaT);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plAreaT=plAllRingsT[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plAreaT);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
				
				PLine plArea (vzEl);
				plArea.addVertex(ptBLOp[k]-vyEl*dElHeight);	
				plArea.addVertex(ptBROp[k]-vyEl*dElHeight);
				plArea.addVertex(ptBROp[k]);
				plArea.addVertex(ptBLOp[k]);
				plArea.close();
				
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
		
		if (nType==3) //Between
		{
			for (int k=0; k<ptTLOp.length()-1; k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptTLOp[k+1]);
				plArea.addVertex(ptBLOp[k+1]);
				plArea.addVertex(ptBROp[k]);
				plArea.addVertex(ptTROp[k]);
				plArea.close();
				
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					plArea=plAllRings[0];

					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
		
		if (nType==4) //Between to Bottom
		{
			for (int k=0; k<ptTLOp.length()-1; k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptTLOp[k+1]);
				plArea.addVertex(ptBLOp[k+1]-vyEl*dElHeight);
				plArea.addVertex(ptBROp[k]-vyEl*dElHeight);
				plArea.addVertex(ptTROp[k]);
				plArea.close();
				
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
	
		if (nType==5) //Between to Top
		{
			for (int k=0; k<ptTLOp.length()-1; k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptTLOp[k+1]+vyEl*dElHeight);
				plArea.addVertex(ptBLOp[k+1]);
				plArea.addVertex(ptBROp[k]);
				plArea.addVertex(ptTROp[k]+vyEl*dElHeight);
				plArea.close();
				
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
	
		if (nType==6) //Over
		{
			for (int k=0; k<ptTLOp.length(); k++)
			{
				PLine plArea (vzEl);
				plArea.addVertex(ptTROp[k]);
				plArea.addVertex(ptTLOp[k]);
				plArea.addVertex(ptBLOp[k]);
				plArea.addVertex(ptBROp[k]);
				
				
				plArea.close();
				PlaneProfile ppArea (csEl);
				ppArea.joinRing (plArea, FALSE);
				ppArea.intersectWith(ppEl);
				
				PLine plAllRings[]=ppArea.allRings();
				if (plAllRings.length()>0)
				{
					plArea=plAllRings[0];
					
					//Store area to Erase
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(FALSE);
					bAllOpening.append(FALSE);	
					
					//Store area to Distribute
					plArea=plAllRings[0];
					
					nIndexPL.append(nSecuence);
					elElement4Area.append(el);
					plValidAreas.append(plArea);
					ppAllOpenings.append(ppWithOp);
					bAllDistribute.append(TRUE);
					bAllOpening.append(FALSE);
					
					nSecuence++;
				}
			}
		}
	}// End Loop of Elements
}

//Arrays with the information to clone the TSL
//int nIndexPL[0];
//Element elElement4Area[0];
//PlaneProfile ppAllOpenings[0];
//PLine plValidAreas[0];
//int bAllDistribute[0];
//int bAllOpening[0];

//insertion Distribution TSL
String strScriptName = "Myr-FacadeDistribution"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Entity lstEntities[0];

Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

Map mapArea;

int nIndexPrev=0;
for (int k=0; k<nIndexPL.length()+1; k++)
{	
	if (k == nIndexPL.length() || nIndexPL[k]!=nIndexPrev)
	{
		lstEntities.setLength(0);
		lstEntities.append(elElement4Area[nIndexPrev]);

		for (int z=0; z<sCatalogValues.length(); z++)
		{
			//Set the insertmode to '0' to make sure that we have time to set the properties
			Map mpToClone;
			mpToClone.setInt("InsertMode", 0);
			mpToClone.appendMap("AREA", mapArea);
			
			if (elElement4Area[nIndexPrev].zone(nZonesToApply[z]).dH()>U(0.1))
			{
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mpToClone);
				if (nShowDia)
				{ 
					tsl.setPropValuesFromCatalog(sCatalogValues[z]);
					tsl.showDialog();
					mpToClone.setInt("InsertMode", 1);
					tsl.setMap(mpToClone);
					tsl.transformBy(_XW*0);
				}
				else
				{
					int bValuesSet = tsl.setPropValuesFromCatalog(sCatalogValues[z]);
					if( bValuesSet )
					{
						mpToClone.setInt("InsertMode", 1);
						tsl.setMap(mpToClone);
						tsl.transformBy(_XW*0);
					}
				}

			}
		}
		mapArea=Map();
	}

	if (k == nIndexPL.length())
		break;

	
 	Map mapPLine;
	mapPLine.setInt("DISTRIBUTE", bAllDistribute[k]);
	mapPLine.setInt("OPENING", bAllOpening[k]);
	plValidAreas[k].vis(k);
	Point3d ptAllVertex[]=plValidAreas[k].vertexPoints(FALSE);
	for (int i=0; i<ptAllVertex.length()-1; i++)
	{
		Point3d ptThis=ptAllVertex[i];
		Point3d ptNext=ptAllVertex[i+1];
		LineSeg lsSegment (ptThis, ptNext);
		Vector3d vDir (ptNext - ptThis);
		vDir.normalize();
		Vector3d vNormal = vDir.crossProduct(elElement4Area[k].vecZ());
		vNormal.normalize();
		Point3d ptMidSeg=lsSegment.ptMid();
		int bSegmentOpening=FALSE;
		if (ppAllOpenings[k].pointInProfile(ptMidSeg) == _kPointInProfile)
			bSegmentOpening=TRUE;

		Map mapSegment;
		mapSegment.setInt("INDEX", i);
		mapSegment.setPoint3d("START", ptThis);
		mapSegment.setPoint3d("END", ptNext);
		mapSegment.setPoint3d("MID", ptMidSeg);
		mapSegment.setVector3d("NORMAL", vNormal);
		mapSegment.setInt("OPENING", bSegmentOpening);
		mapPLine.appendMap("SEGMENT", mapSegment);
	}
	mapArea.appendMap("PLINE", mapPLine);

	nIndexPrev=nIndexPL[k];
}

//Erase this tsl.
eraseInstance();
return;

#End
#BeginThumbnail




#End
