#Version 8
#BeginDescription
This tsl creates a new sheeting distribution for the floorelements

		--------------------------------------------------------------------------------
			Version: 	1.6
			Date: 	08-05-2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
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
* Revised: Anno Sportel 070327 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070328 (v1.1)
* Change: Change defaults
*
* Revised: Anno Sportel 070427 (v1.2)
* Change: Add off standards situations
*
* Revised: Anno Sportel 070507 (v1.3)
* Change: Solve infinte loop on standard sizes (zone 1)
*
* Revised: Anno Sportel 070508 (v1.4)
* Change: 	Zone 6 & 7 inserting gap between first and last boards.
*			Zone 7 (low rise ceiling style) board setting out changing from edge of frame, TSL should not change element parameters: this is corrected
*
* Revised: Anno Sportel 070508 (v1.5)
* Change: 	Zone 6 & 7 Sheet joints now on center of studs.
*
* Revised: Anno Sportel 281008 (v1.6)
* Change: 	Allow insetion from the Palette.
*/

Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};

PropDouble dTZn1(0, U(15), T("Thickness zone 1"));
PropDouble dWZn1(1,U(1196), T("Width zone 1"));
PropDouble dLZn1(2, U(2440), T("Length zone 1"));
PropDouble dFirstShZn1(3, U(1200), T("Maximum width first sheet zone 1"));
PropDouble dGapZn1(4, U(4), T("Gap zone 1"));
PropString sGapOnlyOnFirstAndLastShZn1(0, arSYesNo, T("Gap only on first and last sheet zone 1"), 1);
int nGapOnlyOnFirstAndLastShZn1 = arNYesNo[arSYesNo.find(sGapOnlyOnFirstAndLastShZn1,1)];
PropString sMaterialZn1(1, "15mm OSB3 SQ", T("Material zone 1"));

PropDouble dTZn6(5, U(15), T("Thickness zone 6"));
PropDouble dWZn6(6,U(1200), T("Width zone 6"));
PropDouble dFirstShZn6(7, U(800), T("Maximum width first sheet zone 6"));
PropDouble dGapZn6(8, U(2), T("Gap zone 6"));
PropString sGapOnlyOnFirstAndLastShZn6(2, arSYesNo, T("Gap only on first and last sheet zone 6"), 0);
int nGapOnlyOnFirstAndLastShZn6 = arNYesNo[arSYesNo.find(sGapOnlyOnFirstAndLastShZn6,0)];
PropString sMaterialZn6(3, "15mm Megadeco VC SQE", T("Material zone 6"));

PropDouble dTZn7(9, U(15), T("Thickness zone 7"));
PropDouble dWZn7(10, U(1200), T("Width zone 7"));
PropDouble dFirstShZn7(11, U(1200), T("Maximum width first sheet zone 7"));
PropDouble dGapZn7(12, U(2), T("Gap zone 7"));
PropString sGapOnlyOnFirstAndLastShZn7(4, arSYesNo, T("Gap only on first and last sheet zone 7"), 0);
int nGapOnlyOnFirstAndLastShZn7 = arNYesNo[arSYesNo.find(sGapOnlyOnFirstAndLastShZn7,0)];
PropString sMaterialZn7(5, "15mm Megadeco TE", T("Material zone 7"));

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	_Element.append(getElement(T("Select an element")));
	while( ((ERoofPlane)_Element[0]).bIsValid() ){
		_Element.setLength(0);
		_Element.append(getElement(T("Select an element not a roofplane")));
	}
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Check if an element is selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
Element el = _Element[0];
_Pt0 = el.ptOrg();

//Coordsys and vectors
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//lines to order/sort points along
Line lnX(el.ptOrg(), vx);
Line lnY(el.ptOrg(), vy);

//Outline of element. Check if it is a standard one.
PLine plElement = el.plEnvelope();
Point3d arPtEl[] = plElement.vertexPoints(TRUE);
Point3d arPtElX[] = lnX.orderPoints(arPtEl);
if( arPtEl.length() < 2 ){
	return;
}
Point3d arPtElY[] = lnY.orderPoints(arPtEl);
if( arPtEl.length() < 2 ){
	return;
}
double dElStandardWidth = U(2630);
double dElW = abs(vy.dotProduct(arPtElY[arPtElY.length() - 1] - arPtElY[0]));
int bIsStandardElement = FALSE;
if( (dElW - dElStandardWidth) < U(1) ){
	bIsStandardElement = TRUE;
}
//Array's of entities
Sheet arSh[] = el.sheet();
Beam arBm[] = el.beam();
Beam arBmVertSort[] = vx.filterBeamsPerpendicularSort(arBm);

//Position before last beam at 400 from end
if( arBmVertSort.length() > 2 ){
	Beam bmLast = arBmVertSort[arBmVertSort.length() - 1];
	Beam bmBeforeLast = arBmVertSort[arBmVertSort.length() - 2];
	
	Vector3d vTransform = vx * vx.dotProduct((bmLast.ptCen() - vx * U(400)) - bmBeforeLast.ptCen());
	
	bmBeforeLast.transformBy(vTransform);
}

Display dp(2);
dp.draw(scriptName(), _Pt0, _XW, _YW,0 ,0 );
//----------------------------------------------------------------------------ZONE 1------------------------------------------------------------------------------------
//dp.color(5);
Plane pnEl = Plane( el.ptOrg() + el.vecZ() * dTZn1, el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn1 = el.profNetto(1);
PLine arPlZn1[] = ppZn1.allRings();
int arBRingZn1IsOpening[] = ppZn1.ringIsOpening();

int nColorZn1;
for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == 1 ){
		nColorZn1 = sh.color();
		sh.dbErase();
	}
}
dp.color(nColorZn1);

PLine plZn1(el.vecZ());
int bPlZn1Set = FALSE;
for(int i=0;i<arPlZn1.length();i++){
	if( !arBRingZn1IsOpening[i] ){
		bPlZn1Set = TRUE;
		plZn1 = arPlZn1[i];
	}
}

if( bPlZn1Set ){
	Point3d arPtPl[] = plZn1.vertexPoints(TRUE);
	arPtPl = pnEl.projectPoints(arPtPl);
	
	Point3d arPtPlX[] = lnX.orderPoints(arPtPl);
	Point3d arPtPlY[] = lnY.orderPoints(arPtPl);
	
	if( (arPtPlX.length() == 0) || (arPtPlY.length() == 0) ){
		return;
	}
	
	Point3d ptStartShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[0] - _Pt0) + vy * vy.dotProduct(arPtPlY[0] - _Pt0);
	ptStartShDistribution.vis(6);
	
	Point3d ptEndShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[arPtPlX.length() - 1] - _Pt0) + vy * vy.dotProduct(arPtPlY[arPtPlY.length() - 1] - _Pt0);
	ptEndShDistribution.vis(6);

	Point3d ptThisSh = ptStartShDistribution;
	int bFirstSheet = TRUE;
	int bLastRow = FALSE;
	int nRowIndex = 1;
	
	while( TRUE ){
		double dWSh = dWZn1;
		double dLSh = dLZn1;
		if( abs(vy.dotProduct(ptEndShDistribution - ptStartShDistribution)) < U(2450) ){
			dLSh = abs(vy.dotProduct(ptEndShDistribution - ptStartShDistribution));
		}
		double dTSh = dTZn1;
		
		if( bIsStandardElement ){
			if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dWSh)) < 0 ){
				dWSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
			
				Sheet sh;
				sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
				sh.setColor(nColorZn1);
				sh.setMaterial(sMaterialZn1);
				sh.assignToElementGroup(el, TRUE, 1, 'Z');

//				Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
//				dp.draw(bd);
			
				break;
			}
			
			if( bFirstSheet ){
				Point3d ptTmp = ptThisSh + vx * dWSh;
				ptTmp.vis();
				for( int i=(arBmVertSort.length() - 1);i>-1;i-- ){
					Beam bm = arBmVertSort[i];
			
					if( vx.dotProduct( ptTmp - (bm.ptCen() - vx * .5 * dGapZn1)) > 0 ){
						dWSh = vx.dotProduct( (bm.ptCen() - vx * .5 * dGapZn1) - ptThisSh );
						bFirstSheet = FALSE;
						break;
					}
				}
			}
			
			Sheet sh;
			sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
			sh.setColor(nColorZn1);
			sh.setMaterial(sMaterialZn1);
			sh.assignToElementGroup(el, TRUE, 1, 'Z');

//			Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
//			dp.draw(bd);
		
			ptThisSh += vx * (dWSh + dGapZn1);
		}
		else{
			if( bLastRow ){
				dLSh = U(2400);
				dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
				if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dLSh)) < 0 ){
					dLSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
				
					Sheet sh;
					sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
					sh.setColor(nColorZn1);
					sh.setMaterial(sMaterialZn1);
					sh.assignToElementGroup(el, TRUE, 1, 'Z');
	
//					Body bd(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
//					dp.draw(bd);
			
					ptThisSh = ptStartShDistribution + vy * nRowIndex * dLSh;
					nRowIndex++;
					bFirstSheet = TRUE;
					
					if( bLastRow ){
						break;
					}
					else{
						continue;
					}
				}
				
				if( bFirstSheet ){
					Point3d ptTmp = ptThisSh + vx * U(2000);
					ptTmp.vis();
					for( int i=(arBmVertSort.length() - 1);i>-1;i-- ){
						Beam bm = arBmVertSort[i];
				
						if( vx.dotProduct(ptTmp - bm.ptCen()) > 0 ){
							dLSh = vx.dotProduct( bm.ptCen() - ptThisSh );
							bFirstSheet = FALSE;
							break;
						}
					}
				}
			
				Sheet sh;
				sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
				sh.setColor(nColorZn1);
				sh.setMaterial(sMaterialZn1);
				sh.assignToElementGroup(el, TRUE, 1, 'Z');
	
//				Body bd(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
//				dp.draw(bd);
		
				ptThisSh += vx * dLSh;

			}
			else{
				if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dWSh)) < 0 ){

					dWSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
				
					Sheet sh;
					sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
					sh.setColor(nColorZn1);
					sh.setMaterial(sMaterialZn1);
					sh.assignToElementGroup(el, TRUE, 1, 'Z');
	
//					Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
//					dp.draw(bd);
			
					ptThisSh = ptStartShDistribution + vy * nRowIndex * (dLSh + dGapZn1);
					nRowIndex++;
					bFirstSheet = TRUE;
					
					bLastRow = TRUE;
					continue;
				}
			
				if( bFirstSheet ){
					Point3d ptTmp = ptThisSh + vx * dWSh;
					ptTmp.vis();
					for( int i=(arBmVertSort.length() - 1);i>-1;i-- ){
						Beam bm = arBmVertSort[i];
				
						if( vx.dotProduct( ptTmp - (bm.ptCen() - vx * .5 * dGapZn1)) > 0 ){
							dWSh = vx.dotProduct( (bm.ptCen() - vx * .5 * dGapZn1) - ptThisSh );
							bFirstSheet = FALSE;
							break;
						}
					}
				}
			
				if( vy.dotProduct(ptEndShDistribution - (ptThisSh + vy * dWSh)) < 0 ){
					dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
					bLastRow = TRUE;
				}
			
				Sheet sh;
				sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
				sh.setColor(nColorZn1);
				sh.setMaterial(sMaterialZn1);
				sh.assignToElementGroup(el, TRUE, 1, 'Z');
		
//				Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, -1);
//				dp.draw(bd);
			
				ptThisSh += vx * (dWSh + dGapZn1);
			}
		}
	}
}

//----------------------------------------------------------------------------ZONE 6------------------------------------------------------------------------------------
pnEl = Plane( el.ptOrg() - el.vecZ() * (el.zone(0).dH() + dTZn6), el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn6 = el.profNetto(-1);
PLine arPlZn6[] = ppZn6.allRings();
int arBRingZn6IsOpening[] = ppZn6.ringIsOpening();

int nColorZn6;
for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == -1 ){
		nColorZn6 = sh.color();
		sh.dbErase();
	}
}
dp.color(nColorZn6);

PLine plZn6(el.vecZ());
int bPlZn6Set = FALSE;
for(int i=0;i<arPlZn6.length();i++){
	if( !arBRingZn6IsOpening[i] ){
		bPlZn6Set = TRUE;
		plZn6 = arPlZn6[i];
	}
}

if( bPlZn6Set ){
	Point3d arPtPl[] = plZn6.vertexPoints(TRUE);
	arPtPl = pnEl.projectPoints(arPtPl);
	
	Point3d arPtPlX[] = lnX.orderPoints(arPtPl);
	Point3d arPtPlY[] = lnY.orderPoints(arPtPl);
	
	if( (arPtPlX.length() == 0) || (arPtPlY.length() == 0) ){
		return;
	}
	
	Point3d ptStartShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[0] - _Pt0) + vy * vy.dotProduct(arPtPlY[0] - _Pt0);
	ptStartShDistribution.vis(1);
	
	Point3d ptEndShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[arPtPlX.length() - 1] - _Pt0) + vy * vy.dotProduct(arPtPlY[arPtPlY.length() - 1] - _Pt0);
	ptEndShDistribution.vis(1);
	
	Point3d ptThisSh = ptStartShDistribution;
	int bIsFirstSheet = TRUE;
	while( TRUE ){
		double dWSh = dWZn6;
		double dLSh = vy.dotProduct(ptEndShDistribution - ptStartShDistribution);
		double dTSh = dTZn6;
		
		if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dWSh)) < 0 ){
			ptThisSh += vx * dGapZn6;
			dWSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
			
			Sheet sh;
			sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
			sh.setColor(nColorZn6);
			sh.setMaterial(sMaterialZn6);
			sh.assignToElementGroup(el, TRUE, -1, 'Z');

//			Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
//			dp.draw(bd);
			
			break;
		}
		
		if( bIsFirstSheet ){
			for( int i=(arBmVertSort.length()-1);i>-1;i-- ){
				Beam bm = arBmVertSort[i];
				Point3d ptBm = bm.ptCen() - vx * dGapZn6;
				if( vx.dotProduct(ptBm - ptThisSh) < dFirstShZn6 ){
					dWSh = abs(vx.dotProduct(ptBm - ptThisSh));
					break;
				}
			}			
		}
		
		Sheet sh;
		sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
		sh.setColor(nColorZn6);
		sh.setMaterial(sMaterialZn6);
		sh.assignToElementGroup(el, TRUE, -1, 'Z');

//		Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
//		dp.draw(bd);
		
		ptThisSh += vx * dWSh;
		if( bIsFirstSheet ){
			ptThisSh += vx * dGapZn6;
			
			bIsFirstSheet = FALSE;
		}
	}
}

//----------------------------------------------------------------------------ZONE 7------------------------------------------------------------------------------------
pnEl = Plane( el.ptOrg() - el.vecZ() * (el.zone(0).dH() + dTZn6 + dTZn7), el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn7 = el.profNetto(-2);
PLine arPlZn7[] = ppZn7.allRings();
int arBRingZn7IsOpening[] = ppZn7.ringIsOpening();

int nColorZn7;
for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == -2 ){
		nColorZn7 = sh.color();
		sh.dbErase();
	}
}
dp.color(nColorZn7);


PLine plZn7(el.vecZ());
int bPlZn7Set = FALSE;
for(int i=0;i<arPlZn7.length();i++){
	if( !arBRingZn7IsOpening[i] ){
		bPlZn7Set = TRUE;
		plZn7 = arPlZn7[i];
	}
}

if( bPlZn7Set ){
	Point3d arPtPl[] = plZn7.vertexPoints(TRUE);
	arPtPl = pnEl.projectPoints(arPtPl);
	
	Point3d arPtPlX[] = lnX.orderPoints(arPtPl);
	Point3d arPtPlY[] = lnY.orderPoints(arPtPl);
	
	if( (arPtPlX.length() == 0) || (arPtPlY.length() == 0) ){
		return;
	}
	
	Point3d ptStartShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[0] - _Pt0) + vy * vy.dotProduct(arPtPlY[0] - _Pt0);
	ptStartShDistribution.vis(1);
	
	Point3d ptEndShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[arPtPlX.length() - 1] - _Pt0) + vy * vy.dotProduct(arPtPlY[arPtPlY.length() - 1] - _Pt0);
	ptEndShDistribution.vis(1);
	
	Point3d ptThisSh = ptStartShDistribution;
	int bIsFirstSheet = TRUE;
	while( TRUE ){
		double dWSh = dWZn7;
		double dLSh = vy.dotProduct(ptEndShDistribution - ptStartShDistribution);
		double dTSh = dTZn7;
		
		if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dWSh)) < 0 ){
			ptThisSh += vx * dGapZn7;
			dWSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
			
			Sheet sh;
			sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
			sh.setColor(nColorZn7);
			sh.setMaterial(sMaterialZn7);
			sh.assignToElementGroup(el, TRUE, -2, 'Z');

//			Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
//			dp.draw(bd);
			
			break;
		}
		
		if( bIsFirstSheet ){
			for( int i=(arBmVertSort.length()-1);i>-1;i-- ){
				Beam bm = arBmVertSort[i];
				Point3d ptBm = bm.ptCen() - vx * dGapZn7;
				if( vx.dotProduct(ptBm - ptThisSh) < dFirstShZn7 ){
					dWSh = abs(vx.dotProduct(ptBm - ptThisSh));
					break;
				}
			}			
		}
		
		Sheet sh;
		sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
		sh.setColor(nColorZn7);
		sh.setMaterial(sMaterialZn7);
		sh.assignToElementGroup(el, TRUE, -2, 'Z');

//		Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
//		dp.draw(bd);
		
		ptThisSh += vx * dWSh;
		if( bIsFirstSheet ){
			ptThisSh += vx * dGapZn7;
			bIsFirstSheet = FALSE;
		}
	}
}

eraseInstance();

if( _bOnDebug ){
	Display dpDebug(-1);
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		dpDebug.color(bm.color());
		dpDebug.draw(bm.realBody());
	}
}






#End
#BeginThumbnail








#End
