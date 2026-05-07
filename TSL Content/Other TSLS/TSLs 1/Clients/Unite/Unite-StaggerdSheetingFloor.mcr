#Version 8
#BeginDescription
This tsl creates a new sheeting distribution for the floorelements

		--------------------------------------------------------------------------------
			Version: 	1.3
			Date: 	27-04-2007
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
#MinorVersion 3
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
* Revised: Anno Sportel 070320 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070321 (v1.1)
* Change: Implement distribution for non-standard elements
*
* Revised: Anno Sportel 070427 (v1.2)
* Change: Change distribution of zone 1
*
* Revised: Anno Sportel 081028 (v1.3)
* Change: Allow insertion from the pallette
*/

Unit (1,"mm");
double dEps = U(0.1);

PropDouble dTZn1(0, U(18), T("Thickness zone 1"));
PropDouble dWZn1(1,U(1200), T("Width zone 1"));
PropDouble dLZn1(2, U(2400), T("Length zone 1"));
PropString sMaterialZn1(0, "CHIPBOARD", T("Material zone 1"));

//PropDouble dTZn6(3, U(30), T("Thickness zone 6"));
//PropDouble dWZn6(4,U(585), T("Width zone 6"));
//PropDouble dLZn6(5, U(2400), T("Length zone 6"));
//PropString sMaterialZn6(1, "ROCKFLOOR", T("Material zone 6"));

//PropDouble dMinimumLength(6, U(450), T("Minimum length"));

if( _bOnInsert ){
	//if (insertCycleCount()>1) { eraseInstance(); return; }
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
double dElStandardWidth = U(5550);
double dElW = abs(vx.dotProduct(arPtElX[arPtElX.length() - 1] - arPtElX[0]));
int bIsStandardElement = abs(dElW - dElStandardWidth) < U(1);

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

//Display dp(2);

//----------------------------------------------------------------------------ZONE 1------------------------------------------------------------------------------------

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
	ptStartShDistribution.vis(1);
	
	Point3d ptEndShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[arPtPlX.length() - 1] - _Pt0) + vy * vy.dotProduct(arPtPlY[arPtPlY.length() - 1] - _Pt0);
	ptEndShDistribution.vis(1);
	
	Point3d ptThisSh = ptStartShDistribution;
	int bFirstRow = TRUE;
	int bLastRow = FALSE;
	int nRowIndex = 1;
	int bFirstSheet = TRUE;
	while( TRUE ){
		double dWSh = dWZn1;
		if( bFirstRow ){
			dWSh = U(1180);
		}
		double dLSh = dLZn1;
		if( bFirstSheet ){
			if( nRowIndex == 2 ){
				dLSh = U(1980);
			}
			else{
				dLSh = U(1180);
			}
			bFirstSheet = FALSE;
		}
		double dTSh = dTZn1;
		
		if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dLSh)) < 0 ){
			dLSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
			
			if( bLastRow ){
				dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
			}
			
			Sheet sh;
			sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
			sh.setColor(nColorZn1);
			sh.setMaterial(sMaterialZn1);
			sh.assignToElementGroup(el, TRUE, 1, 'Z');

//			Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, 1, -1);
//			dp.draw(bd);
			
			ptThisSh = ptStartShDistribution + vy * nRowIndex * dWSh;
			if( nRowIndex>1 ){
				ptThisSh -= vy * U(20);
			}
			nRowIndex++;
			bFirstRow = FALSE;
			bFirstSheet = TRUE;
			
			if( bLastRow ){
				break;
			}
			else{
				continue;
			}
		}
		if( vy.dotProduct(ptEndShDistribution - (ptThisSh + vy * dWSh)) < 0 ){
			dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
			bLastRow = TRUE;
		}
		
		Sheet sh;
		sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
		sh.setColor(nColorZn1);
		sh.setMaterial(sMaterialZn1);
		sh.assignToElementGroup(el, TRUE, 1, 'Z');

//		Body bd(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, -1);
//		dp.draw(bd);
		
		ptThisSh += vx * dLSh;
	}
}

/*
//----------------------------------------------------------------------------ZONE 6------------------------------------------------------------------------------------
//dp.color(5);
pnEl = Plane( el.ptOrg() - el.vecZ() * (el.zone(0).dH() + dTZn6), el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn6 = el.profNetto(-1);
PLine arPlZn6[] = ppZn6.allRings();
int arBRingZn6IsOpening[] = ppZn6.ringIsOpening();

for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == -1 ){
		sh.dbErase();
	}
}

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
	ptStartShDistribution.vis(6);
	
	Point3d ptEndShDistribution = _Pt0 + vx * vx.dotProduct(arPtPlX[arPtPlX.length() - 1] - _Pt0) + vy * vy.dotProduct(arPtPlY[arPtPlY.length() - 1] - _Pt0);
	ptEndShDistribution.vis(6);

	Point3d ptThisSh = ptStartShDistribution;
	int bVerticalSheetPlaced = FALSE;
	int bLastRow = FALSE;
	int nRowIndex = 1;
	
	int bUseLengthOfFirstSheetInRow = FALSE;
	double dLFirstSheet;
	while( TRUE ){
		double dWSh = dWZn6;
		double dLSh = dLZn6;
		double dTSh = dTZn6;
		
		if( bUseLengthOfFirstSheetInRow ){
			dLSh = dLFirstSheet;
			bUseLengthOfFirstSheetInRow = FALSE;
		}
		
		if( bIsStandardElement ){
			if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dLSh)) < 0 ){
				if( bVerticalSheetPlaced ){
					if( bLastRow ){
						break;
					}
					ptThisSh = ptStartShDistribution + vy * nRowIndex * dWSh;
					nRowIndex++;
				}
				else{
					dWSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
					dLSh = vy.dotProduct(ptEndShDistribution - ptStartShDistribution);
					
					Sheet sh;	
					sh.dbCreate(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
					sh.setColor(5);
					sh.setMaterial(sMaterialZn6);
					sh.assignToElementGroup(el, TRUE, -1, 'Z');
	
			//		Body bd(ptThisSh, vy, -vx, vz, dLSh, dWSh, dTSh, 1, -1, 1);
			//		dp.draw(bd);
					
					bVerticalSheetPlaced = TRUE;
					
					ptThisSh = ptStartShDistribution + vy * nRowIndex * dWZn6;
					nRowIndex++;
					
					continue;
				}
			}
		}
		else{
			if( vx.dotProduct(ptEndShDistribution - (ptThisSh + vx * dLSh)) < 0 ){

				if( bLastRow ){
					dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
				}
				dLSh = vx.dotProduct(ptEndShDistribution - ptThisSh);
			
				Sheet sh;
				sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, 1);
				sh.setColor(5);
				sh.setMaterial(sMaterialZn6);
				sh.assignToElementGroup(el, TRUE, -1, 'Z');

//				Body bd(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, 1);
//				dp.draw(bd);
		
				dLFirstSheet = dLZn6 - dLSh;
				bUseLengthOfFirstSheetInRow = TRUE;
				if( dLFirstSheet < dMinimumLength ){
					bUseLengthOfFirstSheetInRow = FALSE;
				}
				
				ptThisSh = ptStartShDistribution + vy * nRowIndex * dWSh;
				nRowIndex++;
				
				if( bLastRow ){
					break;
				}
				else{
					continue;
				}
			}
		}
			
		if( vy.dotProduct(ptEndShDistribution - (ptThisSh + vy * dWSh)) < 0 ){
			dWSh = vy.dotProduct(ptEndShDistribution - ptThisSh);
			bLastRow = TRUE;
		}
			
		Sheet sh;
		sh.dbCreate(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, 1);
		sh.setColor(5);
		sh.setMaterial(sMaterialZn6);
		sh.assignToElementGroup(el, TRUE, -1, 'Z');

//		Body bd(ptThisSh, vx, vy, vz, dLSh, dWSh, dTSh, 1, 1, 1);
//		dp.draw(bd);
		
		ptThisSh += vx * dLSh;
	}
}
*/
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
