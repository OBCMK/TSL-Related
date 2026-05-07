#Version 7
#BeginDescription
Skanska-Swap Sheeting
---------------------------------------
This tsl swaps the sheeting under and/or above an opening.






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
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
* Revised: Anno Sportel 060320 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060510 (v1.1)
* Change: Add a property for the new width and height of the swapped sheeting in zone 9 and 10.
*
*/
double dEps = U(0.01,"mm");

String arSSide[] = {T("Under opening"), T("Above opening"), T("Under & above opening")};
int arNSide[] = {0,1,2};
PropString sSide(0, arSSide,T("Swap sheeting:"),2); 
int nSide = arNSide[arSSide.find(sSide,2)];

PropDouble dNewWidth09(0, U(70), T("New width zone 09"));
PropDouble dNewHeight10(1, U(128), T("New height zone 10"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelect a set of elements",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];
	
	_Pt0 = el.ptOrg();
	
	Beam arBm[] = el.beam();
	Beam arBmJackUnderOpening[0];
	Beam arBmJackOverOpening[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.type() == _kSFJackUnderOpening ){
			arBmJackUnderOpening.append(bm);
		}
		if( bm.type() == _kSFJackOverOpenig ){
			arBmJackOverOpening.append(bm);
		}
	}
	
	Sheet arSh[] = el.sheet();
	Sheet arSh09[0];
	Sheet arSh10[0];
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		if( sh.myZoneIndex() == -4 )arSh09.append(sh);
		if( sh.myZoneIndex() == -5 )arSh10.append(sh);
	}
	
	//ElemZone 09 (-4)
	//Index:
	//0:	Material
	//1:	Color
	//2:	Height
	//3:	Spacing
	//4:	Max. Length
	//5:	Thickness
	ElemZone elZone09 = el.zone(-4);
	
	String sMat09 = elZone09.material();
	int nColor09  =elZone09.color();
	double dHeight09;
	if( elZone09.hasVar(2) ){
		dHeight09 = elZone09.dVar(2);
	}
	else{
		reportWarning(T("\nNo height specified for zone 9"));
	}
	double dSpacing09;
	if( elZone09.hasVar(3) ){
		dSpacing09 = elZone09.dVar(3);
	}
	else{
		reportWarning(T("\nNo spacing specified for zone 9"));
	}
	double dThickness09 = elZone09.dH();
	
	//ElemZone 10 (-5)
	//Index:
	//0:	Material
	//1:	Color
	//2:	Width
	//3:	Spacing
	//4:	Height plate
	//5:	Thickness
	ElemZone elZone10 = el.zone(-5);
	
	String sMat10 = elZone10.material();
	int nColor10  =elZone10.color();
	double dWidth10;
	if( elZone10.hasVar(2) ){
		dWidth10 = elZone10.dVar(2);
	}
	else{
		reportWarning(T("\nNo width specified for zone 10"));
	}
	double dSpacing10;
	if( elZone10.hasVar(3) ){
		dSpacing10 = elZone10.dVar(3);
	}
	else{
		reportWarning(T("\nNo spacing specified for zone 10"));
	}
	double dThickness10 = elZone10.dH();
	
	Opening arOp[] = el.opening();
	
	for( int i=0;i<arOp.length();i++ ){
		Opening op = arOp[i];
		
		PLine plOp = op.plShape();
		Body bdOp(plOp, el.vecZ());
		double dWidthOp = op.width();
		double dHeightOp = op.height();
		
		PLine plBot(el.vecZ());
		
		Point3d ptBot = bdOp.ptCen() - el.vecX() * 0.499999 * dWidthOp - el.vecY() * 0.499999 * dHeightOp;ptBot.vis(1);
		double dBottom = el.vecY().dotProduct(ptBot - el.ptOrg());
		plBot.addVertex(ptBot);
		plBot.addVertex(ptBot - el.vecY() * dBottom);
		plBot.addVertex(ptBot - el.vecY() * dBottom + el.vecX() * 0.99999 * dWidthOp);
		plBot.addVertex(ptBot + el.vecX() * 0.99999 * dWidthOp);
		plBot.close();
		plBot.vis();
		Body bdBot(plBot, el.vecZ() * U(500),0);bdBot.vis();		
			
		PLine plTop(el.vecZ());
		
		Point3d ptTop = bdOp.ptCen() - el.vecX() * 0.499999 * dWidthOp + el.vecY() * 0.499999 * dHeightOp;ptTop.vis(1);
		double dTop = el.vecY().dotProduct(ptTop - el.ptOrg());
		plTop.addVertex(ptTop);
		plTop.addVertex(ptTop + el.vecX() * 0.99999 * dWidthOp);
		plTop.addVertex(ptTop + el.vecY() * dTop + el.vecX() * 0.99999 * dWidthOp);
		plTop.addVertex(ptTop + el.vecY() * dTop);
		plTop.close();
		plTop.vis();
		Body bdTop(plTop, el.vecZ() * U(500),0);bdTop.vis();		
		//-------------------------------------------------------------------------------------------
		//Zone 09 (= -4)
		double dMinXBot;
		double dMaxXBot;
		double dMinYBot;
		double dMaxYBot;
		int bMinMaxBotSet = FALSE;
		double dMinXTop;
		double dMaxXTop;
		double dMinYTop;
		double dMaxYTop;
		int bMinMaxTopSet = FALSE;
		Sheet arShToSplit09[0];
		Sheet arShToCut09[0];
		for( int j=0;j<arSh09.length();j++ ){
			Sheet sh09 = arSh09[j];
			Body bdTmpBot = sh09.realBody();
			Body bdTmpTop = sh09.realBody();
			
			if( bdTmpBot.intersectWith(bdBot) && nSide != 1 ){
				bdTmpBot.vis(3);
				Point3d arPtBd[] = bdTmpBot.allVertices();
				for( int k=0;k<arPtBd.length(); k++ ){
					Point3d pt = arPtBd[k];
					double dDistX= el.vecX().dotProduct(pt - el.ptOrg());
					double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
					
					if( !bMinMaxBotSet ){
						bMinMaxBotSet = TRUE;
						dMinXBot = dDistX;
						dMaxXBot = dDistX;
						dMinYBot = dDistY;
						dMaxYBot = dDistY;
					}
					else{
						if( (dMinXBot - dDistX) > dEps ){
							dMinXBot = dDistX;
						}
						if( (dDistX - dMaxXBot) > dEps ){
							dMaxXBot = dDistX;
						}
						if( (dMinYBot - dDistY) > dEps ){
							dMinYBot = dDistY;
						}
						if( (dDistY - dMaxYBot) > dEps ){
							dMaxYBot = dDistY;
						}
					}
				}
				arShToSplit09.append(sh09);
				arShToCut09.append(sh09);
			}
			else if( bdTmpTop.intersectWith(bdTop) && nSide != 0 ){
				bdTmpTop.vis(3);
				Point3d arPtBd[] = bdTmpTop.allVertices();
				for( int k=0;k<arPtBd.length(); k++ ){
					Point3d pt = arPtBd[k];
					double dDistX= el.vecX().dotProduct(pt - el.ptOrg());
					double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
					
					if( !bMinMaxTopSet ){
						bMinMaxTopSet = TRUE;
						dMinXTop = dDistX;
						dMaxXTop = dDistX;
						dMinYTop = dDistY;
						dMaxYTop = dDistY;
					}
					else{
						if( (dMinXTop - dDistX) > dEps ){
							dMinXTop = dDistX;
						}
						if( (dDistX - dMaxXTop) > dEps ){
							dMaxXTop = dDistX;
						}
						if( (dMinYTop - dDistY) > dEps ){
							dMinYTop = dDistY;
						}
						if( (dDistY - dMaxYTop) > dEps ){
							dMaxYTop = dDistY;
						}
					}
				}
				arShToSplit09.append(sh09);
				arShToCut09.append(sh09);
			}

		}
		double dZ09 = el.vecZ().dotProduct(elZone09.ptOrg() - el.ptOrg());
		Point3d ptBotTL09 = el.ptOrg() + el.vecX() * dMinXBot + el.vecY() * dMaxYBot + el.vecZ() * dZ09;
		Point3d ptBotBL09 = el.ptOrg() + el.vecX() * dMinXBot + el.vecY() * dMinYBot + el.vecZ() * dZ09;
		Point3d ptBotBR09 = el.ptOrg() + el.vecX() * dMaxXBot + el.vecY() * dMinYBot + el.vecZ() * dZ09;
		Point3d ptBotTR09 = el.ptOrg() + el.vecX() * dMaxXBot + el.vecY() * dMaxYBot + el.vecZ() * dZ09;
		
		Point3d ptTopTL09 = el.ptOrg() + el.vecX() * dMinXTop + el.vecY() * dMaxYTop + el.vecZ() * dZ09;ptTopTL09.vis(1);
		Point3d ptTopBL09 = el.ptOrg() + el.vecX() * dMinXTop + el.vecY() * dMinYTop + el.vecZ() * dZ09;ptTopBL09.vis(2);
		Point3d ptTopBR09 = el.ptOrg() + el.vecX() * dMaxXTop + el.vecY() * dMinYTop + el.vecZ() * dZ09;ptTopBR09.vis(3);
		Point3d ptTopTR09 = el.ptOrg() + el.vecX() * dMaxXTop + el.vecY() * dMaxYTop + el.vecZ() * dZ09;ptTopTR09.vis(4);
		for( int j=0;j<arShToSplit09.length();j++ ){
			Sheet shToSplit = arShToSplit09[j];
			
			double dGap09 = abs(el.vecX().dotProduct(ptBotTR09 - ptBotTL09));
			Plane pnSplit09(ptBotTL09 + el.vecX() * 0.5 * dGap09, el.vecX());
			if( el.vecY().dotProduct(shToSplit.ptCen() - bdOp.ptCen()) > 0 ){
				dGap09 = abs(el.vecX().dotProduct(ptTopTR09 - ptTopTL09));
				pnSplit09 = Plane(ptTopTL09 + el.vecX() * 0.5 * dGap09, el.vecX());
			}
 			shToSplit.dbSplit( pnSplit09, dGap09 );
		}
		for( int j=0;j<arShToCut09.length();j++ ){
			Sheet shToCut = arShToCut09[j];
			
			if( shToCut.realBody().lengthInDirection(el.vecY()) > shToCut.realBody().lengthInDirection(el.vecX()) ){
				shToCut.dbErase();
			}
		}

		Point3d arPtShBot09[0];
		if( nSide != 1 ){
			for( int j=0;j<arBmJackUnderOpening.length();j++ ){
				Beam bm = arBmJackUnderOpening[j];
			
				Body bdTmp = bm.realBody();
				if( bdTmp.hasIntersection(bdBot) ){
					Point3d pt = bm.ptCen() - el.vecX() * 0.5 * dNewWidth09+ el.vecY() * el.vecY().dotProduct(ptBotTL09 - bm.ptCen()) + el.vecZ() * el.vecZ().dotProduct(ptBotTL09 - bm.ptCen());
					if( el.vecX().dotProduct(pt - ptBotTL09) < 0 ){
						pt = ptBotTL09;
					}
					else if( abs(el.vecX().dotProduct(pt - ptBotTR09)) < (0.5 * dNewWidth09) ){
						pt = ptBotTR09 - el.vecX() * dNewWidth09;
					}
					arPtShBot09.append(pt);
				}
			}
		}
						
		for( int j=0;j<arPtShBot09.length();j++ ){
			Point3d ptSh = arPtShBot09[j];
			
			Sheet sh;
			double dDX = dNewWidth09;
			if( el.vecX().dotProduct(ptBotTR09 - ptSh) < dDX ){
				ptSh = ptBotTR09 - el.vecX() * dDX;
			}
			double dDYBot = dMaxYBot - dMinYBot;
			double dDZ = dThickness09;
			sh.dbCreate(ptSh, el.vecY(), el.vecX(), el.vecZ(), dDYBot, dDX, dDZ, -1, 1, -1);
			sh.setMaterial(sMat09);
			sh.setColor(nColor09);
			sh.assignToElementGroup(el,TRUE,-4,'Z');
		}
		
		Point3d arPtShTop09[0];
		if( nSide != 0 ){
			for( int j=0;j<arBmJackOverOpening.length();j++ ){
				Beam bm = arBmJackOverOpening[j];
				
				Body bdTmp = bm.realBody();
				if( bdTmp.hasIntersection(bdTop) ){
					Point3d pt = bm.ptCen() - el.vecX() * 0.5 * dNewWidth09+ el.vecY() * el.vecY().dotProduct(ptTopTL09 - bm.ptCen()) + el.vecZ() * el.vecZ().dotProduct(ptTopTL09 - bm.ptCen());
					if( el.vecX().dotProduct(pt - ptTopTL09) < 0 ){
						pt = ptTopTL09;
					}
					else if( abs(el.vecX().dotProduct(pt - ptTopTR09)) < (0.5 * dNewWidth09) ){
						pt = ptTopTR09 - el.vecX() * dNewWidth09;
					}
					arPtShTop09.append(pt);
				}
			}
		}
		
		for( int j=0;j<arPtShTop09.length();j++ ){
			Point3d ptSh = arPtShTop09[j];
			
			Sheet sh;
			double dDX = dNewWidth09;
			if( el.vecX().dotProduct(ptTopTR09 - ptSh) < dDX ){
				ptSh = ptTopTR09 - el.vecX() * dDX;
			}
			double dDYTop = dMaxYTop - dMinYTop;
			double dDZ = dThickness09;
			sh.dbCreate(ptSh, el.vecY(), el.vecX(), el.vecZ(), dDYTop, dDX, dDZ, -1, 1, -1);
			sh.setMaterial(sMat09);
			sh.setColor(nColor09);
			sh.assignToElementGroup(el,TRUE,-4,'Z');
		}


		//-------------------------------------------------------------------------------------------
		//Zone 10 (= -5)
		dMinXBot = double();
		dMaxXBot = double();
		dMinYBot = double();
		dMaxYBot = double();
		bMinMaxBotSet = FALSE;
		
		dMinXTop = double();
		dMaxXTop = double();
		dMinYTop = double();
		dMaxYTop = double();
		bMinMaxTopSet = FALSE;
		Sheet arShToCut10[0];
		for( int j=0;j<arSh10.length();j++ ){
			Sheet sh10 = arSh10[j];
			Body bdTmpBot = sh10.realBody();
			Body bdTmpTop = sh10.realBody();
			
			if( bdTmpBot.intersectWith(bdBot) && nSide != 1 ){
				bdTmpBot.vis(3);
				Point3d arPtBd[] = bdTmpBot.allVertices();
				for( int k=0;k<arPtBd.length(); k++ ){
					Point3d pt = arPtBd[k];
					double dDistX= el.vecX().dotProduct(pt - el.ptOrg());
					double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
					
					if( !bMinMaxBotSet ){
						bMinMaxBotSet = TRUE;
						dMinXBot = dDistX;
						dMaxXBot = dDistX;
						dMinYBot = dDistY;
						dMaxYBot = dDistY;
					}
					else{
						if( (dMinXBot - dDistX) > dEps ){
							dMinXBot = dDistX;
						}
						if( (dDistX - dMaxXBot) > dEps ){
							dMaxXBot = dDistX;
						}
						if( (dMinYBot - dDistY) > dEps ){
							dMinYBot = dDistY;
						}
						if( (dDistY - dMaxYBot) > dEps ){
							dMaxYBot = dDistY;
						}
					}
				}
				arShToCut10.append(sh10);
			}
			else if( bdTmpTop.intersectWith(bdTop) && nSide != 0 ){
				bdTmpTop.vis(3);
				Point3d arPtBd[] = bdTmpTop.allVertices();
				for( int k=0;k<arPtBd.length(); k++ ){
					Point3d pt = arPtBd[k];
					double dDistX= el.vecX().dotProduct(pt - el.ptOrg());
					double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
					
					if( !bMinMaxTopSet ){
						bMinMaxTopSet = TRUE;
						dMinXTop = dDistX;
						dMaxXTop = dDistX;
						dMinYTop = dDistY;
						dMaxYTop = dDistY;
					}
					else{
						if( (dMinXTop - dDistX) > dEps ){
							dMinXTop = dDistX;
						}
						if( (dDistX - dMaxXTop) > dEps ){
							dMaxXTop = dDistX;
						}
						if( (dMinYTop - dDistY) > dEps ){
							dMinYTop = dDistY;
						}
						if( (dDistY - dMaxYTop) > dEps ){
							dMaxYTop = dDistY;
						}
					}
				}
				arShToCut10.append(sh10);
			}

		}
		double dZ10 = el.vecZ().dotProduct(elZone10.ptOrg() - el.ptOrg());
		Point3d ptBotTL10 = el.ptOrg() + el.vecX() * dMinXBot + el.vecY() * dMaxYBot + el.vecZ() * dZ10;
		Point3d ptBotBL10 = el.ptOrg() + el.vecX() * dMinXBot + el.vecY() * dMinYBot + el.vecZ() * dZ10;
		Point3d ptBotBR10 = el.ptOrg() + el.vecX() * dMaxXBot + el.vecY() * dMinYBot + el.vecZ() * dZ10;
		Point3d ptBotTR10 = el.ptOrg() + el.vecX() * dMaxXBot + el.vecY() * dMaxYBot + el.vecZ() * dZ10;
		
		Point3d ptTopTL10 = el.ptOrg() + el.vecX() * dMinXTop + el.vecY() * dMaxYTop + el.vecZ() * dZ10;
		Point3d ptTopBL10 = el.ptOrg() + el.vecX() * dMinXTop + el.vecY() * dMinYTop + el.vecZ() * dZ10;
		Point3d ptTopBR10 = el.ptOrg() + el.vecX() * dMaxXTop + el.vecY() * dMinYTop + el.vecZ() * dZ10;
		Point3d ptTopTR10 = el.ptOrg() + el.vecX() * dMaxXTop + el.vecY() * dMaxYTop + el.vecZ() * dZ10;
		
		BeamCut bmCutBot10(ptBotTL10, el.vecX(), el.vecY(), el.vecZ(), dMaxXBot - dMinXBot, dMaxYBot - dMinYBot, U(1000), 1, -1, 0);
		BeamCut bmCutTop10(ptTopTL10, el.vecX(), el.vecY(), el.vecZ(), dMaxXTop - dMinXTop, dMaxYTop - dMinYTop, U(1000), 1, -1, 0);

		for( int j=0;j<arShToCut10.length();j++ ){
			Sheet shToCut = arShToCut10[j];
			if( el.vecX().dotProduct(shToCut.ptCen() - ptBotTL10) > 0.5 * dWidth10 && el.vecX().dotProduct(ptBotTR10 - shToCut.ptCen()) > 0.5 * dWidth10 ){
				shToCut.dbErase();
			}
			else if( el.vecX().dotProduct(shToCut.ptCen() - ptTopTL10) > 0.5 * dWidth10 && el.vecX().dotProduct(ptTopTR10 - shToCut.ptCen()) > 0.5 * dWidth10 ){
				shToCut.dbErase();
			}
			else{
				if( nSide != 1 ){
					shToCut.addToolStatic(bmCutBot10);
				}
				if( nSide != 0 ){
					shToCut.addToolStatic(bmCutTop10);
				}
			}
		}
		
		if( nSide != 1 ){
			Point3d ptShBot = ptBotTL10;
			int bValidSheet = TRUE;
			while( bValidSheet ){
				Sheet sh;
				double dDXBot = dMaxXBot - dMinXBot;

				double dDY = dNewHeight10;
				if( el.vecY().dotProduct(ptShBot - ptBotBL10) < dDY ){
					dDY = el.vecY().dotProduct(ptShBot - ptBotBL10);
				}
				double dDZ = dThickness10;
				sh.dbCreate(ptShBot, el.vecX(), el.vecY(), el.vecZ(), dDXBot, dDY, dDZ, 1, -1, -1);
				sh.setMaterial(sMat10);
				sh.setColor(nColor10);
				sh.assignToElementGroup(el,TRUE,-5,'Z');
			
				ptShBot = ptShBot - el.vecY() * (dNewHeight10+ dSpacing10);
				double dShLast = el.vecY().dotProduct(ptBotBL10 - ptShBot);
				if( dShLast > 0 ){
					if( ((dShLast + dNewHeight10) - dSpacing10) > dEps ){
						bValidSheet = FALSE;
					}
					else{
						ptShBot = ptShBot - el.vecX() * (dShLast + dNewHeight10);
						sh.dbCreate(ptShBot, el.vecX(), el.vecY(), el.vecZ(), dDXBot, dDY, dDZ, 1, -1, -1);
						sh.setMaterial(sMat10);
						sh.setColor(nColor10);
						sh.assignToElementGroup(el,TRUE,-5,'Z');
	
						bValidSheet = FALSE;
					}
				}
			}
		}
		
		if( nSide != 0 ){
			Point3d ptShTop = ptTopTL10;
			int bValidSheet = TRUE;
			while( bValidSheet ){
				Sheet sh;
				double dDXTop = dMaxXTop - dMinXTop;

				double dDY = dNewHeight10;
				if( el.vecY().dotProduct(ptShTop - ptTopBL10) < dDY ){
					dDY = el.vecY().dotProduct(ptShTop - ptTopBL10);
				}
				double dDZ = dThickness10;
				sh.dbCreate(ptShTop, el.vecX(), el.vecY(), el.vecZ(), dDXTop, dDY, dDZ, 1, -1, -1);
				sh.setMaterial(sMat10);
				sh.setColor(nColor10);
				sh.assignToElementGroup(el,TRUE,-5,'Z');
			
				ptShTop = ptShTop - el.vecY() * (dNewHeight10 + dSpacing10);
				double dShLast = el.vecY().dotProduct(ptTopBL10 - ptShTop);
				if( dShLast > 0 ){
					if( ((dShLast + dNewHeight10) - dSpacing10) > dEps ){
						bValidSheet = FALSE;
					}
					else{
						ptShTop = ptShTop - el.vecX() * (dShLast + dNewHeight10);
						sh.dbCreate(ptShTop, el.vecX(), el.vecY(), el.vecZ(), dDXTop, dDY, dDZ, 1, -1, -1);
						sh.setMaterial(sMat10);
						sh.setColor(nColor10);
						sh.assignToElementGroup(el,TRUE,-5,'Z');

						bValidSheet = FALSE;
					}
				}
			}
		}
	}//openings
}//elements

eraseInstance();






#End
#BeginThumbnail






#End
