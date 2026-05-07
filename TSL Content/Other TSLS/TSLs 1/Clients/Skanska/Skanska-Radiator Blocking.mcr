#Version 8
#BeginDescription
				---= version 1.4 - 06.06.2008 - as@hsb-cad.com =---
Skanska-Radiator Blocking
-----------------------------------------------------









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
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
* Revised: Anno Sportel 070418
* Change:  First revision
*
* Revised: Anno Sportel 070420
* Change:  Make it more robust
* 
* Revised: Anno Sportel 070522 (v1.2)
* Change:  Make tsl a msater-satelite tsl.

* Revised Niklas CAD-Q 080221

* Revised PCA, BBE Skanska 080327
*Change: Changed side for hatch and Pline

* Revised Anno Sportel 080606 (v1.4)
*Change: Jack under opening centred under the opening

*/
double dEps = U(0.01,"mm");

//List of beamcode that are not taken into account
String arSFilterBmCode[] = {
	"C",
	"D",
	"MM",
	"PM"
};


//                    Properties
//--------------------------------------------
//Name
PropString sName(0, "KORTLING", T("Name"));
//Name
PropString sMaterial(1, "KORTLING", T("Material"));
//BeamCode
PropString sBeamCode(2, "KL", T("BeamCode"));
//Height
PropDouble dBmH(0, U(100), T("Height"));
//Thickness
PropDouble dBmT(1, U(12), T("Thickness"));
//Number of blocks
PropInt nNrOfBlocks(0, 1, T("Number of blocks"));
//Distance to top of bottomplate
PropDouble dDistToBP(2, U(75), T("Distance to bottom plate"));
//Vertical gap beteen blocking pieces
PropDouble dVertGap(3, U(5), T("Vertical gap"));
//Position in wall
String arSSide[] = {T("Front"), T("Back")};
PropString sSide(3,arSSide,T("Position in wall"));
int arNSide[] = {-1, 1};
int nSide = arNSide[arSSide.find(sSide,0)];
//Hatch on back
PropString sHatchBack(4, _HatchPatterns, T("Hatch at front"));

//                    Insert
//--------------------------------------------
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelect a set of openings",OpeningSF());
	
	if( ssE.go() ){
		_Entity.append(ssE.set());
	}
	return;
};

//Check if there are entities selected.
if( _Entity.length() == 0 ){eraseInstance(); return; }

//Get the selected openingSFs
OpeningSF arOpSF[0];
for( int i=0;i<_Entity.length();i++ ){
	Entity ent = _Entity[i];
	OpeningSF opSF = (OpeningSF)ent;
	if( opSF.bIsValid() ){
		arOpSF.append(opSF);
	}
}
//Check if there are openingSF selected.
if( arOpSF.length() == 0 ){eraseInstance(); return; }

//Display
Display dp(32);

//Remove created blocks
int nNrOfBlocksCreated = 0;
int nIndex = 0;
while( _Map.hasEntity("bmBlock"+nIndex) ){
	Entity ent = _Map.getEntity("bmBlock"+nIndex);
	ent.dbErase();
	_Map.removeAt("bmBlock"+nIndex, TRUE);
	nIndex++;
}

for( int i=0;i<arOpSF.length();i++ ){
	//Selected opening
	Opening opSF = arOpSF[i];
	//Shape of opening
	PLine plOpSFShape = opSF.plShape();
	
	//Element
	Element el = opSF.element();
	_Pt0 = el.ptOrg();
	//Assign the tsl to each element
	assignToElementGroup(el, FALSE, -5*nSide, 'I');
	//Coordsys of element and vectors
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Centre of opening
	Point3d ptCentreOpening = Body(plOpSFShape, vz).ptCen();
	
	//Find left and right point of opening.
	Point3d arPtOpSF[] = plOpSFShape.vertexPoints(TRUE);
	//X
	Line lnX(el.ptOrg(), vx);
	Point3d arPtOpSFVecX[] = lnX.orderPoints(arPtOpSF);
	//Y
	Line lnY(el.ptOrg(), vy);
	Point3d arPtOpSFVecY[] = lnY.orderPoints(arPtOpSF);
	//Check length
	if( arPtOpSFVecX.length() < 2 || arPtOpSFVecY.length() < 2){
		continue;
	}
	//Bottom Left
	Point3d ptBL = arPtOpSFVecX[0] + vy * vy.dotProduct(arPtOpSFVecY[0] - arPtOpSFVecX[0]);
	//Bottom Right
	Point3d ptBR = arPtOpSFVecX[arPtOpSFVecX.length() - 1] + vy * vy.dotProduct(arPtOpSFVecY[0] - arPtOpSFVecX[arPtOpSFVecX.length() - 1]);
	//Top Right
	Point3d ptTR = arPtOpSFVecX[arPtOpSFVecX.length() - 1] + vy * vy.dotProduct(arPtOpSFVecY[arPtOpSFVecY.length() - 1] - arPtOpSFVecX[arPtOpSFVecX.length() - 1]);
	//TopLeft
	Point3d ptTL = arPtOpSFVecX[0] + vy * vy.dotProduct(arPtOpSFVecY[arPtOpSFVecY.length() - 1] - arPtOpSFVecX[0]);
	
	//Find area for blocking
	//Beams of element
	Beam arBm[] = el.beam();
	//Check length
	if( arBm.length() == 0 ){
		return;
	}

	//Plane through middle of zone 0, csEl.vecZ as normal
	Plane pnZn0(el.ptOrg() - vz * .5 * el.zone(0).dH(), vz);
	//Plane at a specified side of zone 0
	Plane pn(el.ptOrg() - vz * (1 + nSide) * (.5 * el.zone(0).dH()), vz);
	//Element body
	Body bdEl;// = arBm[0].realBody();

	Point3d arPtBP[0];
	//Add beam Bodies to element Body
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( arSFilterBmCode.find(bm.name("beamCode").token(0)) != -1 ){
			continue;
		}
		if( bm.type() == _kSFJackUnderOpening ){
			Point3d ptBm = bm.ptCen();
			if( abs(vx.dotProduct(ptBm - ptCentreOpening)) < .5*opSF.width() ){
				bm.transformBy(vx*vx.dotProduct(ptCentreOpening - ptBm));
			}
		}
		
		Body bdBm = bm.realBody();
		bdEl.addPart(bdBm);
		
		if( bm.type() == _kSFBottomPlate ){
			arPtBP.append(bm.realBody().allVertices());
		}
	}
	arPtBP = lnY.orderPoints(arPtBP);
	if( arPtBP.length() == 0 ){
		return;
	}
	Point3d ptTopBP = arPtBP[arPtBP.length() - 1];
	
	//PlaneProfile which describes zone 0 of the element.
	PlaneProfile ppEl = bdEl.getSlice(pnZn0);
	
	//Filter small gaps 
	ppEl.shrink(U(-5));
	ppEl.shrink(U(5));

ppEl.vis();

	//All rings of this element
	PLine arPlEl[] = ppEl.allRings();
	//Ring or no ring
	int arPlIsOpening[] = ppEl.ringIsOpening();

	for( int j=0;j<arPlEl.length();j++ ){
		PLine pl = arPlEl[j];
		
		int bIsOpening = arPlIsOpening[j];
		if( bIsOpening ){
			Body bdOp(pl,vz);
			Point3d ptOpCen = bdOp.ptCen();
			
			int bOverOrUnderOpening = (vx.dotProduct(ptOpCen - ptBL) * vx.dotProduct(ptOpCen - ptBR)) < 0;
			int bAboveBP = (vy.dotProduct(ptOpCen - ptTopBP)) > 0;
			
			//check conditions
			if( vy.dotProduct(ptBL - ptOpCen) > 0 && bOverOrUnderOpening && bAboveBP ){
				Point3d arPtPLine[] = pl.vertexPoints(TRUE);
				arPtPLine = pn.projectPoints(arPtPLine);
				Point3d arPtPLineX[] = lnX.orderPoints(arPtPLine);
				Point3d arPtPLineY[] = lnY.orderPoints(arPtPLine);
				//Check length
				if( arPtPLineX.length() < 2 || arPtPLineY.length() < 2){
					continue;
				}
				//Bottom Left
				Point3d ptPLineBL = arPtPLineX[0] + vy * vy.dotProduct(arPtPLineY[0] - arPtPLineX[0]);
				//Bottom Right
				Point3d ptPLineBR = arPtPLineX[arPtPLineX.length() - 1] + vy * vy.dotProduct(arPtPLineY[0] - arPtPLineX[arPtPLineX.length() - 1]);

				double dBmL = abs(vx.dotProduct(ptPLineBR - ptPLineBL));
				for( int k=0;k<nNrOfBlocks;k++ ){
					Point3d ptBlock = ptPLineBL + vy * (dDistToBP + k * (dBmH + dVertGap));
					
					Body bdBlock(ptBlock, vx, vy, vz, dBmL, dBmH, dBmT, 1, 1, nSide);
					Point3d arPtBlock[] = bdBlock.allVertices();
					Point3d arPtBlockX[] = lnX.orderPoints(arPtBlock);
					Point3d arPtBlockY[] = lnY.orderPoints(arPtBlock);
					//Check length
					if( arPtBlockX.length() < 2 || arPtBlockY.length() < 2){
						continue;
					}
					//Bottom Left
					Point3d ptBlockBL = arPtBlockX[0] + vy * vy.dotProduct(arPtBlockY[0] - arPtBlockX[0]);ptBlockBL.vis();
					//Top Right
					Point3d ptBlockTR = arPtBlockX[arPtBlockX.length() - 1] + vy * vy.dotProduct(arPtBlockY[arPtBlockY.length() - 1] - arPtBlockX[arPtBlockX.length() - 1]);ptBlockTR.vis();

					PlaneProfile ppBlock = bdBlock.shadowProfile(pn);
					if( nSide == 1 ){//Back

					PLine plBlock(ptBlockBL, ptBlockTR);
						dp.draw(plBlock);	
					}
					else{
						Hatch hatchBlock(sHatchBack, 10);
						dp.draw(ppBlock, hatchBlock);
					}
					
					Beam bmBlock;
					bmBlock.dbCreate(ptBlock, vx, vy, vz, dBmL, dBmH, dBmT, 1, 1, nSide);
					bmBlock.setColor(32);
					bmBlock.setName(sName);
										bmBlock.setBeamCode(sBeamCode);
					bmBlock.setMaterial(sMaterial);
					bmBlock.assignToElementGroup(el, TRUE, 0, 'Z');
					_Map.setEntity("bmBlock"+nNrOfBlocksCreated, bmBlock);
					
					nNrOfBlocksCreated++;

//					dp.draw(bdBlock);
					
					
				}
				
//				dp.color(3);
//				dp.draw(pl);
					
				continue;
			}
			else{
				continue;
			}
		}
//		dp.color(1);
//		dp.draw(pl);
	}
}







#End
#BeginThumbnail








#End
