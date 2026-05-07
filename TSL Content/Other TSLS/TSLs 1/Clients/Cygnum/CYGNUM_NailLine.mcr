#Version 7
#BeginDescription
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Jun/20 Version: 1.6
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Jun/14 Version: 1.5
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Jun/5 Version: 1.4
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/May/29; Version: 1.31
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/May/04; Version: 1.2
Modify by: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Apr/18; Version: 1.1
Author: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Apr/12, Version: 1.0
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
//Units
	Unit(1,"mm");

//Props and basics
	int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,arNZone, T("Zone index"),5);
	PropInt nToolingIndex(1, 0, T("Toolingindex"));
	PropDouble dSpacingStud (0, U(100),T("Stud Spacing"));
	PropDouble dSpacingBottom(1, U(100),T("Bottom Plate Spacing"));
	PropDouble dSpacingTop(2, U(100),T("Top Plate Spacing"));
	PropDouble dSpacingSill(3, U(80),T("Window Rail Spacing"));
	PropDouble dSpacingJacks(4, U(80),T("Jacks Under Opening Spacing"));
	PropDouble dSpacingEdge(5, U(90),T("Edge of Sheet Spacing"));
	PropDouble dSpacingEdgeOpen(6, U(75),T("Edge of Opening Spacing"));
	PropDouble dSpacingHeader(7, U(90),T("Header Spacing"));
	
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	showDialogOnce("_Default");
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

	Element el = _Element[0];
	_Pt0=el.ptOrg();
	
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	Beam arBm[] = el.beam();
	Sheet arSh[] = el.sheet();

	Beam arBeamHor[] = vy.filterBeamsPerpendicularSort(el.beam());
	Beam arBeamVer[] = vx.filterBeamsPerpendicularSort(el.beam());
	Beam bmTopPlate,bmAux,bmBottom;
	double dHeight = 0;
	double dDist,dDist2;

	for(int i=0; i<arBeamHor.length();i++)
		{
			bmAux= arBeamHor[i];
			Body bdTop = bmAux.envelopeBody ();
			Point3d arptVertex[] =bdTop.extremeVertices(-vy);
			dDist= vy.dotProduct(arptVertex[0]-el.ptOrg());
			
				if(dDist>dHeight)
				{
					dHeight=dDist;
					bmTopPlate=arBeamHor[i];
				}//end if
		}//next i
		
	Body bdTopPlate = bmTopPlate.envelopeBody();
	Point3d arptBmVer [] = bdTopPlate.extremeVertices(-vy);
	
	double dBase = 50;
	for(int i=0; i<arBeamHor.length();i++)
		{
			bmAux= arBeamHor[i];
			Body bdBott = bmAux.envelopeBody ();
			Point3d arptVertex[] =bdBott.extremeVertices(vy);
			dDist= vy.dotProduct(arptVertex[0]-el.ptOrg());
				if(dDist<dBase)
				{
					dBase=dDist;
					bmBottom=arBeamHor[i];
				}//end if
		}//next i
		
	Body bdBottom = bmBottom.envelopeBody();
	Point3d arptbotVer [] = bdBottom.extremeVertices(vy);
	Point3d ptIni2 = arptbotVer[0]+vy*(U(14))-vx*U(16);
	ptIni2.vis();
	Point3d ptFin2 = ptIni2- vx*(bmBottom.dL()-U(24));
	ptFin2.vis();
	
	ElemNail elNaB ( nZoneIndex, ptIni2, ptFin2, dSpacingBottom, nToolingIndex);
	el.addTool(elNaB);

//Verify the Sheets that will have Nails
	Sheet arShToNail[0];
	for( int i=0;i<arSh.length();i++ )
	{
		Sheet sh = arSh[i];
		if( sh.myZoneIndex()==nZoneIndex )
			{
			arShToNail.append(sh);
			}
	}

	double dAltura, dHeight2;
	Body bdShAux;
	Sheet shAlt;
	for(int i=0; i<arShToNail.length();i++)
		{
			bdShAux = arShToNail[i].envelopeBody();
			Point3d arptVertex[] =bdShAux.extremeVertices(-vy);
			dAltura= vy.dotProduct(arptVertex[0]-el.ptOrg());
				if(dAltura>dHeight2)
				{
					dHeight2=dAltura;
					shAlt=arShToNail[i];
				}//end if
		}//next i

	Body bdSh = shAlt.envelopeBody();
	//bdSh.vis();
	Point3d ptSheet [] = bdSh.extremeVertices(-vy);

if( arShToNail.length() == 0 )return; //Stop executing script if length of sheets to nail is zero.

int arNValidVerticalBmType[] = {	_kStud};
int arNValidVerticalKingBmType[] = {_kKingStud};
int arNValidVerticalOpBmEdgeType [] ={	_kSFSupportingBeam};
int arNValidVerticalBmTypeEdge[] = {	_kSFStudLeft,	_kSFStudRight};
int arNValidVerticalOpBmType[] = {_kSFJackUnderOpening};
int arNValidHorOpBmType[] = {_kSill};

//Get Top and Bottom Plate Dimensions
	double dBTH = bmTopPlate.dD(vy);
	double dBBH = bmBottom.dD(vy);	
	double dDistanceVerticalNailLineOnTopPlate = dBTH+U(14);
	double dDistanceVerticalNailLineOnBottomPlate = dBTH+U(14);

	double dBeamsWidth = el.dBeamWidth();
	double dBeamsHeight = el.dBeamHeight();

	Body bdAreTwoBm (ptSheet[0],vx,vy,vz,U(200),dBeamsHeight*3,dBeamsWidth,1,0,-1);//Body at the top of the fisrts sheet
	bdAreTwoBm.vis(1);
	int a = 0;

//Check if the wall has one or two beam at the top
Beam bmHeadBinder;
	for(int i = 0;i<arBeamHor.length(); i++)
	{
		Body bdAuxi = arBeamHor[i].envelopeBody();
		if(bdAreTwoBm.hasIntersection(bdAuxi)  )
		a++;
		if(a==1)
		bmHeadBinder = arBeamHor[i];
	}
	
	Body bdHeadBinder = bmHeadBinder.envelopeBody();
	Point3d ptHeadBinder [] = bdHeadBinder.extremeVertices(vx);
	Point3d ptHeadBinderMenos [] = bdHeadBinder.extremeVertices(-vx);

////////// Variant One	
	double dDistSh= vy.dotProduct(ptSheet[0]-el.ptOrg());
	double dDistTP= vy.dotProduct(arptBmVer[0] - el.ptOrg());
	
//Variant Three
	arptBmVer[0].vis(1);
	arptBmVer[1].vis(1);
	LineSeg lnsHead (arptBmVer[0],arptBmVer[1]);
	Point3d ptMiti = lnsHead.ptMid();
	//ptMiti.vis();
	double distMitiHead = vy.dotProduct(ptMiti-el.ptOrg());

//Variant Two
	Point3d ptMitiTop = ptMiti-vy*dBTH;
	double distMitiTop = vy.dotProduct(ptMitiTop-el.ptOrg());

//----------------------------------------
Opening op [] = el.opening();
Body bdop [0];

for(int i =0; i<op.length();i++)
{
	PLine plaux (op[i].plShape());
	Body bdaux (plaux,vz*op[i].rise()/2,1);
	bdop.append(bdaux);
	bdop[i].transformBy(vy*dBTH*6);
	bdop[i].transformBy(-vz*dBTH*3);
	
}

Sheet sh [] = el.sheet();
Sheet shOp [0] ;

for(int i = 0;i<bdop.length();i++)
{
	shOp.append(bdop[i]. filterGenBeamsIntersect(sh) );
}

for(int i = 0; i<shOp.length();i++)
{
	for(int j=1+i;j<shOp.length();j++)
	if(shOp[i]==shOp[j])
	shOp.removeAt(j);
}

Point3d ptOp[0];
for(int i = 0; i<shOp.length();i++)
{
	PLine plaux = shOp[i].plEnvelope();
	ptOp.append(plaux.vertexPoints(1));
	
	ptOp[0]= ptOp[0] + vy*U(20)+vx*(13);
	ptOp[1]= ptOp[1] + vy*U(20)-vx*(13);
	ptOp[2]= ptOp[2] - vy*U(40)-vx*(13);
	ptOp[3]= ptOp[3] - vy*U(40)+vx*(13);
	
	ElemNail elNail1 (nZoneIndex,ptOp[3],ptOp[0],dSpacingHeader,nToolingIndex);
	el.addTool(elNail1);
	ElemNail elNail2 (nZoneIndex,ptOp[0],ptOp[1],dSpacingHeader,nToolingIndex);
	el.addTool(elNail2);
	ElemNail elNail3 (nZoneIndex,ptOp[1],ptOp[2],dSpacingHeader,nToolingIndex);
	el.addTool(elNail3);
	
	ptOp.setLength(0);
}

//------------------------

if(a==2)//if wall has two beams at top
	{
	////////Variant One
		if(abs(dDistTP-dDistSh)<U(2, "mm"))
			{
				Point3d ptIni = arptBmVer[0]-vy*(U(14))+vx*U(8);
				ptIni.vis();
				Point3d ptFin = ptIni+ vx*(bmTopPlate.dL()-U(16));
				ptFin.vis();
				ElemNail elNaH ( nZoneIndex, ptIni, ptFin, dSpacingTop, nToolingIndex);
				el.addTool(elNaH);
				
				//Cast the beams next to the opening	
				Point3d ptTopOpening;
				Point3d ptBottomOpening;
				for( int i=0;i<arBeamVer.length();i++ )
					{
					Beam bm = arBeamVer[i];
						if( arNValidVerticalBmType.find(bm.type()) == -1 )continue;//continue to next beam
					
						Body bdBm = bm.realBody();
	
						ptTopOpening = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
						ptBottomOpening = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
						
						break;
					}
						
				for( int i=0;i<arBeamVer.length();i++ )
					{
					Beam bm = arBm[i];
						if( arNValidVerticalOpBmEdgeType.find(bm.type()) == -1 )continue;//continue to next beam
				
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Line lnBm (bm.ptCen(),bm.vecX());
						Point3d ptFrom = lnBm.closestPointTo(ptTopOpening) + vy * dDistanceVerticalNailLineOnTopPlate;
						Point3d ptTo = lnBm.closestPointTo(ptBottomOpening) - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdgeOpen, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}//next i

				//Cast the beams under the opening		
				for( int i=0;i<arBm.length();i++ )
				{
					Beam bm = arBm[i];
						if( arNValidVerticalOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop - vy * U(14);
						Point3d ptTo = ptBottom+ vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingJacks, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}//next i

			//Cast the beams under the opening			
			for( int i=0;i<arBm.length();i++ )
				{
				Beam bm = arBm[i];
					if( arNValidHorOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
				Body bdBm = bm.realBody();
				Point3d ptTop = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
				Point3d ptBottom = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
	
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop - vx * U(14);
					Point3d ptTo = ptBottom + vx * U(14);
						
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingSill, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i
				
				////////// Beams from the Edge

				for( int i=0;i<arBeamVer.length();i++ )
				{
					if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
					Beam bm = arBm[i];
			
					if( arNValidVerticalBmTypeEdge.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop + vy * dDistanceVerticalNailLineOnTopPlate;
						Point3d ptTo = ptBottom - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdge, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
				}//next i
				
			//------------
			
			//Cast the beams of KingStud Type
			for( int i=0;i<arBeamVer.length();i++ )
				{
					if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( arNValidVerticalKingBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop + vy * dDistanceVerticalNailLineOnTopPlate;
						Point3d ptTo = ptBottom - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingStud, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
				}//next i
				
			/////////Beams studs
			
			Beam arbmStuds [0];
			
			for ( int i=0;i<arBeamVer.length();i++ )
			{
				if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( bm.type() == _kStud )
						arbmStuds.append(bm);
					}
			}
				
			Beam arBmToNail [0];
			int closses[0];
			int aux =1;
			Beam arBmSh [0];
			for( int i=0;i<arbmStuds.length()-1;i++ )
			{
				for( int j=i+1;j<arbmStuds.length();j++ )
				{
					if( (abs(vx.dotProduct(arbmStuds[i].ptCen()-arbmStuds[j].ptCen() ))) < aux*arbmStuds[i].dD(vx)+U(10))	
					{						
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						arBmToNail.append(arbmStuds[j]);
						aux++;	
					}
					else
					{
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						i=i+aux-1;
						break;			
					}
				}
				
				//if (aux>=2)
					closses.append(aux);
					
				if(aux>=6)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
						bmNail.append(arBmToNail[(arBmToNail.length()-1)/2]);
						
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*dDistanceVerticalNailLineOnTopPlate;
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
						arBmSh.append(arBmToNail[0]);
						arBmSh.append(arBmToNail[(arBmToNail.length()-1)/2]);
						arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==5||aux==4||aux==3||aux==2)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
												
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*dDistanceVerticalNailLineOnTopPlate;
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
					arBmSh.append(arBmToNail[0]);
					arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==1)
				{
					Beam bmNail= arBmToNail[0];
					Body bdBm = bmNail.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*dDistanceVerticalNailLineOnTopPlate;
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
					ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
					el.addTool(elemNail);
					
					arBmSh.append(arBmToNail[0]);
				}
				
				aux=1;
				arBmToNail.setLength(0);
				
			}//endfor 

			//--------------
			
			for( int i=0;i<arBmToNail.length();i++ )
				{					
					Beam bm = arBmToNail[i];
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
				
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
	
					//Check if a double nailline is needed (sheet split)
					int bDoubleNailLine = FALSE;
			
					for( int j=0;j<arShToNail.length();j++ )
						{
						Sheet sh = arShToNail[j];
						Body bdSh = sh.realBody();
						Point3d ptShLeft = bdSh.ptCen() - vx * .5 * bdSh.lengthInDirection(vx);
						Point3d ptShRight = bdSh.ptCen() + vx * .5 * bdSh.lengthInDirection(vx);
		
						if( (abs(vx.dotProduct(ptShLeft - ptTop)) < .45 * el.dBeamHeight()) || (abs(vx.dotProduct(ptShRight - ptTop)) < .45 * el.dBeamHeight()) )
							{
							bDoubleNailLine = TRUE;
							break;
							}//end if	
						}//next j
	
					if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop + vy * dDistanceVerticalNailLineOnTopPlate;
					Point3d ptTo = ptBottom - vy * U(14);
			
						if( bDoubleNailLine )
							{
							ElemNail elemNailLeft(nZoneIndex, ptFrom - vx * .25 * el.dBeamHeight(), ptTo - vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailLeft);
							ElemNail elemNailRight(nZoneIndex, ptFrom + vx * .25 * el.dBeamHeight(), ptTo + vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailRight);
							}
						
					}//end if
				}//next i

		}

////////// Variant Three
	//	if(abs(distMitiHead-dDistSh) <U(2, "mm"))
	//		{
			double dBTH = bmTopPlate.dD(vy);
			double dBBH = bmBottom.dD(vy);
				
			Point3d ptIni = ptHeadBinder[0] -vy*U(14)+vx*U(8);
			Point3d ptFin = ptIni+ vx*(bmHeadBinder.dL()-U(16));
						
			ElemNail elNaH ( nZoneIndex, ptIni, ptFin, dSpacingTop, nToolingIndex);
			el.addTool(elNaH);
		
		//----------------------------------- 2006/06/14
		//Cast the beams next to the opening	
		Point3d ptTopOpening;
		Point3d ptBottomOpening;
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalBmType.find(bm.type()) == -1 )continue;//continue to next beam
					
					Body bdBm = bm.realBody();
					ptTopOpening = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					ptBottomOpening = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
					break;
				}
					
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalOpBmEdgeType.find(bm.type()) == -1 )continue;//continue to next beam
				
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Line lnBm (bm.ptCen(),bm.vecX());
					Point3d ptFrom = lnBm.closestPointTo(ptTopOpening) + vy * U(14);
					Point3d ptTo = lnBm.closestPointTo(ptBottomOpening) - vy * U(14);
				
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdgeOpen, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

			//-----------------------------------
			//Cast the beams under the opening		
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
				Body bdBm = bm.realBody();
				Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
				Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop - vy * U(14);
					Point3d ptTo = ptBottom+ vy * U(14);
				
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingJacks, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

			//Cast the beams under the opening			
			for( int i=0;i<arBm.length();i++ )
				{
				Beam bm = arBm[i];
					if( arNValidHorOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
				Body bdBm = bm.realBody();
				Point3d ptTop = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
				Point3d ptBottom = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
	
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop - vx * U(14);
					Point3d ptTo = ptBottom + vx * U(14);
									
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingSill, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

			//Cast the beams on the edges
			for( int i=0;i<arBeamVer.length();i++ )
				{
					if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( arNValidVerticalBmTypeEdge.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop + vy * U(14);
						Point3d ptTo = ptBottom - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdge, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
					}//next i
		
			//------------
			
			//Cast the beams of KingStud Type
			for( int i=0;i<arBeamVer.length();i++ )
				{
					if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( arNValidVerticalKingBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop + vy * U(14);
						Point3d ptTo = ptBottom - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingStud, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
				}//next i
				
			/////////Beams studs
			
			Beam arbmStuds [0];
			
			for ( int i=0;i<arBeamVer.length();i++ )
			{
				if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( bm.type() == _kStud )
						arbmStuds.append(bm);
					}
			}
				
			Beam arBmToNail [0];
			int closses[0];
			int aux =1;
			Beam arBmSh [0];
			for( int i=0;i<arbmStuds.length()-1;i++ )
			{
				for( int j=i+1;j<arbmStuds.length();j++ )
				{
					if( (abs(vx.dotProduct(arbmStuds[i].ptCen()-arbmStuds[j].ptCen() ))) < aux*arbmStuds[i].dD(vx)+U(10))	
					{						
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						arBmToNail.append(arbmStuds[j]);
						aux++;	
					}
					else
					{
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						i=i+aux-1;
						break;			
					}
				}
				
				//if (aux>=2)
					closses.append(aux);
					
				if(aux>=6)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
						bmNail.append(arBmToNail[(arBmToNail.length()-1)/2]);
						
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(14);
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
						arBmSh.append(arBmToNail[0]);
						arBmSh.append(arBmToNail[(arBmToNail.length()-1)/2]);
						arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==5||aux==4||aux==3||aux==2)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
												
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(14);
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
					arBmSh.append(arBmToNail[0]);
					arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==1)
				{
					Beam bmNail= arBmToNail[0];
					Body bdBm = bmNail.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(14);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
					ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
					el.addTool(elemNail);
					
					arBmSh.append(arBmToNail[0]);
				}
				
				aux=1;
				arBmToNail.setLength(0);
				
			}//endfor 

			//--------------
			
			for( int i=0;i<arBmToNail.length();i++ )
				{					
					Beam bm = arBmToNail[i];
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
				
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
	
					//Check if a double nailline is needed (sheet split)
					int bDoubleNailLine = FALSE;
			
					for( int j=0;j<arShToNail.length();j++ )
						{
						Sheet sh = arShToNail[j];
						Body bdSh = sh.realBody();
						Point3d ptShLeft = bdSh.ptCen() - vx * .5 * bdSh.lengthInDirection(vx);
						Point3d ptShRight = bdSh.ptCen() + vx * .5 * bdSh.lengthInDirection(vx);
		
						if( (abs(vx.dotProduct(ptShLeft - ptTop)) < .45 * el.dBeamHeight()) || (abs(vx.dotProduct(ptShRight - ptTop)) < .45 * el.dBeamHeight()) )
							{
							bDoubleNailLine = TRUE;
							break;
							}//end if	
						}//next j
	
					if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop + vy * U(14);
					Point3d ptTo = ptBottom - vy * U(14);
			
						if( bDoubleNailLine )
							{
							ElemNail elemNailLeft(nZoneIndex, ptFrom - vx * .25 * el.dBeamHeight(), ptTo - vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailLeft);
							ElemNail elemNailRight(nZoneIndex, ptFrom + vx * .25 * el.dBeamHeight(), ptTo + vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailRight);
							}
						
					}//end if
				}//next i
		//}

}
else//if wall have only one beam at top
{
	if(a==1)
	{
//////////Variant Two	
	
	//if(abs(distMitiTop - dDistSh)<0.001)
	//{
		double dBTH = bmTopPlate.dD(vy);
		double dBBH = bmBottom.dD(vy);
				
		Point3d ptIni = arptBmVer[0]-vy*((dBTH)-U(10))+vx*U(8);
		ptIni.vis();
		Point3d ptFin = ptIni+ vx*(bmTopPlate.dL()-U(16));
		ptFin.vis();
		ElemNail elNaH ( nZoneIndex, ptIni, ptFin, dSpacingTop, nToolingIndex);
		el.addTool(elNaH);
		
		//Cast the beams next to the opening	
		Point3d ptTopOpening;
		Point3d ptBottomOpening;
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalBmType.find(bm.type()) == -1 )continue;//continue to next beam
					
					Body bdBm = bm.realBody();
					ptTopOpening = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					ptBottomOpening = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
					
					break;
				}
					
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalOpBmEdgeType.find(bm.type()) == -1 )continue;//continue to next beam
				
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Line lnBm (bm.ptCen(),bm.vecX());
					Point3d ptFrom = lnBm.closestPointTo(ptTopOpening) + vy * U(21);
					Point3d ptTo = lnBm.closestPointTo(ptBottomOpening) - vy * U(14);
				
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdgeOpen, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

		//Cast the beams under the opening		
			for( int i=0;i<arBeamVer.length();i++ )
				{
				Beam bm = arBeamVer[i];
					if( arNValidVerticalOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
				Body bdBm = bm.realBody();
				Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
				Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop - vy * U(14);
					Point3d ptTo = ptBottom+ vy * U(14);
				
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingJacks, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

			//Cast the beams under the opening			
			for( int i=0;i<arBm.length();i++ )
				{
				Beam bm = arBm[i];
					if( arNValidHorOpBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
				Body bdBm = bm.realBody();
				Point3d ptTop = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
				Point3d ptBottom = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
	
				//Place a check here to find out if nailline is valid!!!!
				int bNailLineIsValid = TRUE;
		
				if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop - vx * U(14);
					Point3d ptTo = ptBottom + vx * U(14);
								
					ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingSill, nToolingIndex);
					el.addTool(elemNail);
					}//end if
				}//next i

		//Cast the Nails on the edges
		for( int i=0;i<arBeamVer.length();i++ )
			{
				if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
					Beam bm = arBm[i];
					if( arNValidVerticalBmTypeEdge.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop - vy * U(21);
						Point3d ptTo = ptBottom - vy * U(14);
	
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingEdge, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
			}//next i

			//------------
			
			//Cast the beams of KingStud Type
			for( int i=0;i<arBeamVer.length();i++ )
				{
					if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( arNValidVerticalKingBmType.find(bm.type()) == -1 )continue;//continue to next beam
	
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
	
				//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
		
					if( bNailLineIsValid )
						{
						Point3d ptFrom = ptTop + vy * U(21);
						Point3d ptTo = ptBottom - vy * U(14);
				
						ElemNail elemNail(nZoneIndex, ptFrom, ptTo, dSpacingStud, nToolingIndex);
						el.addTool(elemNail);
						}//end if
					}
				}//next i
				
			/////////Beams studs
			
			Beam arbmStuds [0];
			
			for ( int i=0;i<arBeamVer.length();i++ )
			{
				if (arBeamVer[i].dD(vx)<arBeamVer[i].dD(vz))
					{
						Beam bm = arBeamVer[i];
						if( bm.type() == _kStud )
						arbmStuds.append(bm);
					}
			}
				
			Beam arBmToNail [0];
			int closses[0];
			int aux =1;
			Beam arBmSh [0];
			for( int i=0;i<arbmStuds.length()-1;i++ )
			{
				for( int j=i+1;j<arbmStuds.length();j++ )
				{
					if( (abs(vx.dotProduct(arbmStuds[i].ptCen()-arbmStuds[j].ptCen() ))) < aux*arbmStuds[i].dD(vx)+U(10))	
					{						
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						arBmToNail.append(arbmStuds[j]);
						aux++;	
					}
					else
					{
						if (aux==1)
							arBmToNail.append(arbmStuds[i]);
						i=i+aux-1;
						break;			
					}
				}
				
				//if (aux>=2)
					closses.append(aux);
					
				if(aux>=6)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
						bmNail.append(arBmToNail[(arBmToNail.length()-1)/2]);
						
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(21);
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
						arBmSh.append(arBmToNail[0]);
						arBmSh.append(arBmToNail[(arBmToNail.length()-1)/2]);
						arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==5||aux==4||aux==3||aux==2)
				{
					Beam bmNail [0];
					
						bmNail.append(arBmToNail[0]);
						bmNail.append(arBmToNail[arBmToNail.length()-1]);
												
						for(int i=0; i<bmNail.length();i++)
						{
							Body bdBm = bmNail[i].realBody();
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(21);
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
							ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
							el.addTool(elemNail);
						}
					arBmSh.append(arBmToNail[0]);
					arBmSh.append(arBmToNail[arBmToNail.length()-1]);
				}
				
				if(aux==1)
				{
					Beam bmNail= arBmToNail[0];
					Body bdBm = bmNail.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy)+ vy*U(21);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy)- vy*U(14);
							
					ElemNail elemNail(nZoneIndex, ptTop , ptBottom , dSpacingStud, nToolingIndex);
					el.addTool(elemNail);
					
					arBmSh.append(arBmToNail[0]);
				}
				
				aux=1;
				arBmToNail.setLength(0);
				
			}//endfor 

			//--------------
			
			for( int i=0;i<arBmToNail.length();i++ )
				{					
					Beam bm = arBmToNail[i];
					Body bdBm = bm.realBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
				
					//Place a check here to find out if nailline is valid!!!!
					int bNailLineIsValid = TRUE;
	
					//Check if a double nailline is needed (sheet split)
					int bDoubleNailLine = FALSE;
			
					for( int j=0;j<arShToNail.length();j++ )
						{
						Sheet sh = arShToNail[j];
						Body bdSh = sh.realBody();
						Point3d ptShLeft = bdSh.ptCen() - vx * .5 * bdSh.lengthInDirection(vx);
						Point3d ptShRight = bdSh.ptCen() + vx * .5 * bdSh.lengthInDirection(vx);
		
						if( (abs(vx.dotProduct(ptShLeft - ptTop)) < .45 * el.dBeamHeight()) || (abs(vx.dotProduct(ptShRight - ptTop)) < .45 * el.dBeamHeight()) )
							{
							bDoubleNailLine = TRUE;
							break;
							}//end if	
						}//next j
	
					if( bNailLineIsValid )
					{
					Point3d ptFrom = ptTop + vy * U(21);
					Point3d ptTo = ptBottom - vy * U(14);
			
						if( bDoubleNailLine )
							{
							ElemNail elemNailLeft(nZoneIndex, ptFrom - vx * .25 * el.dBeamHeight(), ptTo - vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailLeft);
							ElemNail elemNailRight(nZoneIndex, ptFrom + vx * .25 * el.dBeamHeight(), ptTo + vx * .25 * el.dBeamHeight(), dSpacingEdge, nToolingIndex);
							el.addTool(elemNailRight);
							}
						
					}//end if
				}//next i
					
		//}
	}
	else
	{
		reportMessage(T("Type of wall is not apropiate for this TSL"));
		eraseInstance();
	}
}
_Map=Map();
_Map.setDouble("dSpacingEdge",dSpacingEdge);
_Map.setDouble("dSpacingStud",dSpacingStud);

assignToElementGroup (el,TRUE,nZoneIndex,'E');

#End
#BeginThumbnail






#End
