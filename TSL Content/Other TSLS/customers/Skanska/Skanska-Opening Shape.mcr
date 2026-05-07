#Version 7
#BeginDescription
Skanska-Opening Shape
-----------------------------------------------------
Creates the opening shape in zone 1, 4 & 5, like image below

		--------------------------
		|                         |
		---                    ---
		   |                   |
		   |                   |
		   |                   |
		   --------------------



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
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
* Revised: Anno Sportel 070419 (1.0)
* Change:  First revision
*
* Revised: Anno Sportel 070611 (v1.1)
* Change:  Apply milling to zone 6,9 and 10.
*
* Revised: Anno Sportel 071130 (v1.2)
* Change:  Apply milling to zone 1, 4 and 5.
*
*/
double dEps = U(0.01,"mm");

//                    Properties
//--------------------------------------------
PropDouble dSizeH(0, U(83), T("Horizontal Size"));
PropDouble dSizeV(1, U(72), T("Vertical Size"));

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

//Valid zone indices
int arNValidZoneIndices[] = {1,4,5};

for( int i=0;i<arOpSF.length();i++ ){
	//Selected opening
	Opening opSF = arOpSF[i];
	//Shape of opening
	PLine plOpSFShape = opSF.plShape();
	
	//Element
	Element el = opSF.element();
	
	//Sheet
	Sheet arSh[] = el.sheet();
	
	//Coordsys of element and vectors
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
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
	
	PLine plRing(
		ptTL - vx * dSizeH,
		ptTL - vx * dSizeH - vy * dSizeV,
		ptTR + vx * dSizeH - vy * dSizeV,
		ptTR + vx * dSizeH
	);
	plRing.close();
	plRing.vis();

	Body bdRing(plRing, vz * U(1500),0);
		
	for( int j=0;j<arSh.length();j++ ){
		Sheet sh = arSh[j];
			
		if( arNValidZoneIndices.find(sh.myZoneIndex()) != -1 ){
			if( sh.realBody().hasIntersection(bdRing) ){
				sh.joinRing(plRing, _kSubtract);
			}
		}
	}
}

eraseInstance();



#End
#BeginThumbnail



#End
