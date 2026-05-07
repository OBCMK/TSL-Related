#Version 7
#BeginDescription
This tsl places small pieces of timber (30x30x30mm) under the topplate/above the bottomplate (beamtypes: SF Topplate, SF Bottomplate).
The pieces are placed on 1/4 of the distance between studs and jacks (beamtypes: Jack under opening, Jack over opening, Stud, King stud, Left stud, Right stud)

NOTE 1: Beamtypes are the base for the rules applied in the tsl.
NOTE 2: Before the tsl is executed it removes the pieces of timber from the element.

		--------------------------------------------------------------------------------
			Version: 	1.10
			Date: 	27.08.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Revised: Anno Sportel 070204 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070208 (v1.1)
* Change: Make Z value a property
*
* Revised: Anno Sportel 070208 (v1.2)
* Change:	Dimensions of blocks is variable
*			Insert one one piece of timber (instead of two) if the distance (width of insulation) is less than or equal to 110mm 
*			Take studs above an opening in account too
*			Take supportingBeam and beam as valid types to the tsl (not sure if the type beam should be in here)
*
* Revised: Anno Sportel 070213 (v1.3)
* Change:	Correrct UCS of created blocks
*
* Revised: Anno Sportel 070213 (v1.4)
* Change:	Right positions at bottom
*
* Revised: Anno Sportel 070215 (v1.5)
* Change:	Smaller block allowed
*			Add blocks to module if blocks are inside module
*
* Revised: Anno Sportel 070219 (v1.6)
* Change:	Check position of blocks. If inside module blocks are assigned to that module too.
*			
* Revised: Anno Sportel 070219 (v1.7)
* Change: TSL is a satelite. thisTSL.dbErase() is done in master. 
*
* Revised: Anno Sportel 28.06.2007 (v1.8)
* Change: Correct location of blocks
*			Ignore a vent. Only check on OpeningSF
*
* Revised: Anno Sportel 28.06.2007 (v1.9)
* Change: Use realBody instead of envelopeBody to find module-start/end points
*
* Revised: Anno Sportel 27.08.2007 (v1.10)
* Change: Ignore circular openings
*
*/

double dEps(Unit(0.1,"mm"));

PropDouble dZValue(0,U(63),T("Z-value"));

PropDouble dLBlock(1,U(30),T("Length block"));
PropDouble dWBlock(2,U(30),T("Width block"));
PropDouble dHBlock(3,U(30),T("Height block"));

PropDouble dMinDistForTwoBlocks(4,U(110),T("Minimum distance for two blocks"));

PropDouble dMinimumWidthBlock(5,U(15),T("Minimum width blocks"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance();return;}
	
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		for( int i=0;i<arSelectedElement.length();i++ ){
			Element el = arSelectedElement[i];
			if( ((ElementWallSF)el).bIsValid() ){
				_Element.append(el);
			}
		}
	}

	showDialogOnce("|_Default|");

	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}
_Pt0 = _Element[0].ptOrg();

int arNValidStudTypes[] = {
	_kSFStudLeft,
	_kSFStudRight,
	_kStud,
	_kKingStud,
	_kBeam //AS: Not sure if this type should be here
};

int arNValidPlateTypes[] = {
	_kSFTopPlate,
	_kSFBottomPlate,
	_kTopPlate
};

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	CoordSys csEl = el.coordSys();
	
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();

	Opening arOp[] = el.opening();
	
	Beam arBm[] = el.beam();
	
	//Line to sort the points allong.
	Line lnX(el.ptOrg(),vx);

	//List of arrays to store the module information in.
	String arSModuleName[0];
	Body arBdModule[0];
	Point3d arPtModuleLeft[0];
	Point3d arPtModuleRight[0];
	int arBModuleIsOpening[0];

	//Create bodies of modules and put them in an array
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		String sModuleName = bm.module();
		
		if( sModuleName == "" )continue;
		
		Body bdBm = bm.realBody();//envelopeBody();
		int nModuleIndex = arSModuleName.find(sModuleName);
		if( nModuleIndex != -1 ){
			arBdModule[nModuleIndex].vis(nModuleIndex);
			arBdModule[nModuleIndex].addPart(bdBm);	
		}
		else{
			arSModuleName.append(sModuleName);
			arBdModule.append(bdBm);
		}	
	}
	
	//Store left and right points of the modules in an array. Calculate the width from it and put that in an array too.
	for( int i=0;i<arBdModule.length();i++ ){
		Point3d arPtBd[] = arBdModule[i].allVertices();
		
		arPtBd = lnX.orderPoints(arPtBd);
			
		if( arPtBd.length() < 2 ){
			eraseInstance();
			return;
		}
		
		arPtModuleLeft.append(arPtBd[0]);
		arPtModuleRight.append(arPtBd[arPtBd.length() - 1]);
	}
	
	//Sort Modules
	String sSort;
	Body bdSort;
	Point3d ptSort;
	double dSort;
	for(int s1=1;s1<arSModuleName.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vx.dotProduct(arPtModuleLeft[s11] - arPtModuleLeft[s2]) < 0 ){
				sSort = arSModuleName[s2];		arSModuleName[s2] = arSModuleName[s11];		arSModuleName[s11] = sSort;
				bdSort = arBdModule[s2];			arBdModule[s2] = arBdModule[s11];				arBdModule[s11] = bdSort;
				ptSort = arPtModuleLeft[s2];		arPtModuleLeft[s2] = arPtModuleLeft[s11];			arPtModuleLeft[s11] = ptSort;
				ptSort = arPtModuleRight[s2];		arPtModuleRight[s2] = arPtModuleRight[s11];		arPtModuleRight[s11] = ptSort;
			
				s11=s2;
			}
		}
	}

	//Sort beams perpendicular to vx. Sort from left to right. Add them to an array
	Beam arBmPerpVecXSorted[] = vx.filterBeamsPerpendicularSort(arBm);
	if( arBmPerpVecXSorted.length() == 0 )return;
	
	//Filter beams needed; studs, jacks & plates
	Beam arBmStud[0];
	Beam arBmJackUnderOpening[0];
	Beam arBmJackOverOpening[0];
	for( int i=0;i<arBmPerpVecXSorted.length();i++ ){
		Beam bm = arBmPerpVecXSorted[i];
		
		if( arNValidStudTypes.find(bm.type()) != -1 ){
			if( (el.dBeamWidth() - bm.dD(vz)) > dEps ){
				continue;
			}
			arBmStud.append(bm);
		}
		
		if( bm.type() == _kSFJackUnderOpening || bm.type() == _kSFSupportingBeam ){
			arBmJackUnderOpening.append(bm);
		}
		
		if( bm.type() == _kSFJackOverOpening || bm.type() == _kSFSupportingBeam ){
			arBmJackOverOpening.append(bm);
		}
	}
	Beam arBmTopPlates[0];
	Beam arBmBottomPlates[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( bm.beamCode() == "INSULATION BLOCK" ){
			bm.dbErase();
		}
		
		if( bm.type() == _kSFTopPlate ){
			arBmTopPlates.append(bm);
		}
		
		if( bm.type() == _kSFBottomPlate ){
			arBmBottomPlates.append(bm);
		}
	}
	
	//Array with created blocks
	Beam arBmBlock[0];
	
	//Studs
	for( int i=0;i<(arBmStud.length()-1);i++ ){
		double dWBl = dWBlock;

		Beam bmFrom = arBmStud[i];
		Beam bmTo = arBmStud[i+1];
//Display dp(i);
//dp.draw(bmFrom.realBody());
		double dBetween = abs(vx.dotProduct((bmTo.ptCen() - vx * .5 * bmTo.dD(vx)) - (bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx))));
		if( dBetween < dWBlock ){
			dWBl = dBetween;
		}
		if( dWBl < dMinimumWidthBlock ){
			continue;
		}
		
		Point3d ptBetweenBeams = el.ptOrg() + vx * (vx.dotProduct(bmFrom.ptCen() - el.ptOrg()) + .5 * vx.dotProduct(bmTo.ptCen() - bmFrom.ptCen()));
		
		int bPtInOpening = FALSE;
		for( int j=0;j<arOp.length();j++ ){
			Opening op = arOp[j];
			OpeningSF opSF = (OpeningSF)op;
			if( !opSF.bIsValid() )continue;
PLine plOp = opSF.plShape();
plOp.convertToLineApprox(U(100));
Point3d arPtOp[] = plOp.vertexPoints(TRUE);
if( arPtOp.length() >6 )continue;
plOp.vis();
			Point3d ptOp = Body(opSF.plShape(),vz).ptCen();
			
			if( (vx.dotProduct(bmFrom.ptCen() - (ptOp - vx * .5 * opSF.width())) * vx.dotProduct(bmFrom.ptCen() - (ptOp + vx * .5 * opSF.width()))) < 0 ){
				if( vy.dotProduct(bmFrom.ptCen() - ptOp) > 0 ){
					arBmJackOverOpening.append(bmFrom);
				}
				else{
					arBmJackUnderOpening.append(bmFrom);
				}
			}
			
			if( (vx.dotProduct(bmTo.ptCen() - (ptOp - vx * .5 * opSF.width())) * vx.dotProduct(bmTo.ptCen() - (ptOp + vx * .5 * opSF.width()))) < 0 ){
				if( vy.dotProduct(bmTo.ptCen() - ptOp) > 0 ){
					arBmJackOverOpening.append(bmTo);
				}
				else{
					arBmJackUnderOpening.append(bmTo);
				}
			}
						
			if( (vx.dotProduct(ptBetweenBeams - (ptOp - vx * .5 * opSF.width())) * vx.dotProduct(ptBetweenBeams - (ptOp + vx * .5 * opSF.width()))) < 0 ){
				bPtInOpening = TRUE;
				continue;
			}
		}
		
		if( bPtInOpening ){
			continue;
		}
		
		Line lnFrom( bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx) + vz * (.5 * bmFrom.dD(vz) - dZValue), vy );
		//TopPlates
		Beam arBmFromTConnectionWithTopPlates[] = bmFrom.filterBeamsTConnection(arBmTopPlates, U(1), TRUE);
		for( int j=0;j<arBmFromTConnectionWithTopPlates.length();j++ ){
			Beam bmT = arBmFromTConnectionWithTopPlates[j];
			Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			
			if( (vx.dotProduct(ptMin - bmFrom.ptCen()) * vx.dotProduct(ptMax - bmFrom.ptCen())) < 0 ){
				//Create blocks
				Point3d ptIntersect = lnFrom.intersect(Plane(bmT.ptCen(), vy), -.5 * bmT.dD(vy));
				
				Point3d ptBlock01 = ptIntersect + vx * .25 * dBetween;
				if( dBetween <= dMinDistForTwoBlocks ){
					ptBlock01 = ptIntersect + vx * .5 * dBetween;
				}
				
				Beam bmBlock01;
				bmBlock01.dbCreate(ptBlock01, vy, -vx, -vz, dLBlock, dWBl, dHBlock, -1, 0, 1);
				bmBlock01.assignToElementGroup(el,TRUE,0,'Z');
				bmBlock01.setColor(1);
				bmBlock01.setBeamCode("INSULATION BLOCK");
				arBmBlock.append(bmBlock01);
				if( dBetween > dMinDistForTwoBlocks ){
					Beam bmBlock02;
					bmBlock02.dbCreate(ptIntersect + vx * .75 * dBetween, vy, -vx, -vz, dLBlock, dWBl, dHBlock, -1, 0, 1);
					bmBlock02.assignToElementGroup(el,TRUE,0,'Z');
					bmBlock02.setColor(1);
					bmBlock02.setBeamCode("INSULATION BLOCK");
					arBmBlock.append(bmBlock02);
				}
				//TP found; break.
				break;				
			}
		}
		//BottomPlates
		Beam arBmFromTConnectionWithBottomPlates[] = bmFrom.filterBeamsTConnection(arBmBottomPlates, U(1), TRUE);
		for( int j=0;j<arBmFromTConnectionWithBottomPlates.length();j++ ){
			Beam bmT = arBmFromTConnectionWithBottomPlates[j];
			Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			
			if( (vx.dotProduct(ptMin - bmFrom.ptCen()) * vx.dotProduct(ptMax - bmFrom.ptCen())) < 0 ){
				//Create blocks
				Point3d ptIntersect = lnFrom.intersect(Plane(bmT.ptCen(), vy), .5 * bmT.dD(vy));
				
				Point3d ptBlock01 = ptIntersect + vx * .25 * dBetween;
				if( dBetween <= dMinDistForTwoBlocks ){
					ptBlock01 = ptIntersect + vx * .5 * dBetween;
				}
				
				Beam bmBlock01;
				bmBlock01.dbCreate(ptBlock01, vy, -vx, -vz, dLBlock, dWBl, dHBlock, 1, 0, 1);
				bmBlock01.assignToElementGroup(el,TRUE,0,'Z');
				bmBlock01.setColor(1);
				bmBlock01.setBeamCode("INSULATION BLOCK");
				arBmBlock.append(bmBlock01);
				if( dBetween > dMinDistForTwoBlocks ){
					Beam bmBlock02;
					bmBlock02.dbCreate(ptIntersect + vx * .75 * dBetween, vy, -vx, -vz, dLBlock, dWBl, dHBlock, 1, 0, 1);
					bmBlock02.assignToElementGroup(el,TRUE,0,'Z');
					bmBlock02.setColor(1);
					bmBlock02.setBeamCode("INSULATION BLOCK");
					arBmBlock.append(bmBlock02);
				}
				//TP found; break.
				break;				
			}
		}
	}
	
	//Jack Over Opening
	arBmJackOverOpening = vx.filterBeamsPerpendicularSort(arBmJackOverOpening);
	for( int i=0;i<(arBmJackOverOpening.length()-1);i++ ){
		double dWBl = dWBlock;
		
		Beam bmFrom = arBmJackOverOpening[i];
		Beam bmTo = arBmJackOverOpening[i+1];
		
		if( bmFrom.type() == _kSFSupportingBeam && bmTo.type() == _kSFSupportingBeam ){
			continue;
		}
		
		double dBetween = abs(vx.dotProduct((bmTo.ptCen() - vx * .5 * bmTo.dD(vx)) - (bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx))));
		if( dBetween < dWBlock ){
			dWBl = dBetween;
		}
		if( dWBl < dMinimumWidthBlock ){
			continue;
		}
		
		Point3d ptBetweenBeams = el.ptOrg() + vx * (vx.dotProduct(bmFrom.ptCen() - el.ptOrg()) + .5 * vx.dotProduct(bmTo.ptCen() - bmFrom.ptCen()));
		
		int bPtNotInOpening = TRUE;
		for( int j=0;j<arOp.length();j++ ){
			Opening op = arOp[j];
			OpeningSF opSF = (OpeningSF)op;
			if( !opSF.bIsValid() )continue;
			
			Point3d ptOp = Body(opSF.plShape(),vz).ptCen();
			
			if( (vx.dotProduct(ptBetweenBeams - (ptOp - vx * .5 * opSF.width())) * vx.dotProduct(ptBetweenBeams - (ptOp + vx * .5 * opSF.width()))) < 0 ){
				bPtNotInOpening = FALSE;
				break;
			}
		}
		
		if( bPtNotInOpening ){
			continue;
		}
		
		Line lnFrom( bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx) + vz * (.5 * bmFrom.dD(vz) - dZValue), vy );
		//TopPlates
		Beam arBmFromTConnectionWithTopPlates[] = bmFrom.filterBeamsTConnection(arBmTopPlates, U(1), TRUE);
		for( int j=0;j<arBmFromTConnectionWithTopPlates.length();j++ ){
			Beam bmT = arBmFromTConnectionWithTopPlates[j];
			Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			
			if( (vx.dotProduct(ptMin - bmFrom.ptCen()) * vx.dotProduct(ptMax - bmFrom.ptCen())) < 0 ){
				//Create blocks
				Point3d ptIntersect = lnFrom.intersect(Plane(bmT.ptCen(), vy), -.5 * bmT.dD(vy));
				
				Point3d ptBlock01 = ptIntersect + vx * .25 * dBetween;
				if( dBetween <= dMinDistForTwoBlocks ){
					ptBlock01 = ptIntersect + vx * .5 * dBetween;
				}
				
				Beam bmBlock01;
				bmBlock01.dbCreate(ptBlock01, vy, -vx, -vz, dLBlock, dWBl, dHBlock, -1, 0, 1);
				bmBlock01.assignToElementGroup(el,TRUE,0,'Z');
				bmBlock01.setColor(1);
				bmBlock01.setBeamCode("INSULATION BLOCK");
				arBmBlock.append(bmBlock01);
				if( dBetween > dMinDistForTwoBlocks ){
					Beam bmBlock02;
					bmBlock02.dbCreate(ptIntersect + vx * .75 * dBetween, vy, -vx, -vz, dLBlock, dWBl, dHBlock, -1, 0, 1);
					bmBlock02.assignToElementGroup(el,TRUE,0,'Z');
					bmBlock02.setColor(1);
					bmBlock02.setBeamCode("INSULATION BLOCK");
					arBmBlock.append(bmBlock02);
				}
				//TP found; break.
				break;				
			}
		}
	}
	//Jack Under Opening
	arBmJackUnderOpening = vx.filterBeamsPerpendicularSort(arBmJackUnderOpening);
	for( int i=0;i<(arBmJackUnderOpening.length()-1);i++ ){
		double dWBl = dWBlock;
	
		Beam bmFrom = arBmJackUnderOpening[i];
		Beam bmTo = arBmJackUnderOpening[i+1];
		
		if( bmFrom.type() == _kSFSupportingBeam && bmTo.type() == _kSFSupportingBeam ){
			continue;
		}
		
		String sModuleName = bmTo.module();
		if( bmTo.type() == _kSFSupportingBeam ){
			sModuleName = bmFrom.type();
		}
		
		double dBetween = abs(vx.dotProduct((bmTo.ptCen() - vx * .5 * bmTo.dD(vx)) - (bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx))));
		if( dBetween < dWBlock ){
			dWBl = dBetween;
		}
		if( dWBl < dMinimumWidthBlock ){
			continue;
		}
		
		Point3d ptBetweenBeams = el.ptOrg() + vx * (vx.dotProduct(bmFrom.ptCen() - el.ptOrg()) + .5 * vx.dotProduct(bmTo.ptCen() - bmFrom.ptCen()));
		
		int bPtNotInOpening = TRUE;
		for( int j=0;j<arOp.length();j++ ){
			Opening op = arOp[j];
			OpeningSF opSF = (OpeningSF)op;
			if( !opSF.bIsValid() )continue;
			Body bdOp(opSF.plShape(),vz);bdOp.vis();
			Point3d ptOp = bdOp.ptCen();
			
			if( (vx.dotProduct(ptBetweenBeams - (ptOp - vx * .5 * opSF.width())) * vx.dotProduct(ptBetweenBeams - (ptOp + vx * .5 * opSF.width()))) < 0 ){
				bPtNotInOpening = FALSE;
				break;
			}
		}
		
		if( bPtNotInOpening ){
			continue;
		}

		Line lnFrom( bmFrom.ptCen() + vx * .5 * bmFrom.dD(vx) + vz * (.5 * bmFrom.dD(vz) - dZValue), vy );	
		//BottomPlates
		Beam arBmFromTConnectionWithBottomPlates[] = bmFrom.filterBeamsTConnection(arBmBottomPlates, U(1), TRUE);
		for( int j=0;j<arBmFromTConnectionWithBottomPlates.length();j++ ){
			Beam bmT = arBmFromTConnectionWithBottomPlates[j];
			Point3d ptMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			
			if( (vx.dotProduct(ptMin - bmFrom.ptCen()) * vx.dotProduct(ptMax - bmFrom.ptCen())) < 0 ){
				//Create blocks
				Point3d ptIntersect = lnFrom.intersect(Plane(bmT.ptCen(), vy), .5 * bmT.dD(vy));
				
				Point3d ptBlock01 = ptIntersect + vx * .25 * dBetween;
				if( dBetween <= dMinDistForTwoBlocks ){
					ptBlock01 = ptIntersect + vx * .5 * dBetween;
				}
				Beam bmBlock01;
				bmBlock01.dbCreate(ptBlock01, vy, -vx, -vz, dLBlock, dWBl, dHBlock, 1, 0, 1);
				bmBlock01.assignToElementGroup(el,TRUE,0,'Z');
				bmBlock01.setColor(1);
				bmBlock01.setBeamCode("INSULATION BLOCK");
				arBmBlock.append(bmBlock01);
				if( dBetween > dMinDistForTwoBlocks ){
					Beam bmBlock02;
					bmBlock02.dbCreate(ptIntersect + vx * .75 * dBetween, vy, -vx, -vz, dLBlock, dWBl, dHBlock, 1, 0, 1);
					bmBlock02.assignToElementGroup(el,TRUE,0,'Z');
					bmBlock02.setColor(1);
					bmBlock02.setBeamCode("INSULATION BLOCK");
					arBmBlock.append(bmBlock02);
				}
				//TP found; break.
				break;				
			}
		}
	}
	
	for( int i=0;i<arBmBlock.length();i++ ){
		Beam bmBlock = arBmBlock[i];
		Point3d ptBlock = bmBlock.ptCen();
		
		for( int j=0;j<arPtModuleLeft.length();j++ ){
			Point3d ptModuleLeft = arPtModuleLeft[j];
			Point3d ptModuleRight = arPtModuleRight[j];
			String sModuleName = arSModuleName[j];
		
			if( (vx.dotProduct( ptBlock - ptModuleLeft ) * vx.dotProduct( ptBlock - ptModuleRight )) < 0 ){
				bmBlock.setModule(sModuleName);
				break;
			}
		}
	}
}

//eraseInstance();












#End
#BeginThumbnail












#End
