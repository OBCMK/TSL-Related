#Version 7
#BeginDescription
OMSCHRIJVING
---------------------------
De tsl voegt balken met balkcode RB samen als ze in één lijn en met de koppen tegen elkaar liggen. Indien de samengevoegde balken in een rechthoek liggen en elkaar raken zullen ze gemolenwiekt worden. De afschuining van 48° aan de bovenkant van de ringbalk zal in de hoeken ook toegepast worden.

EIGENSCHAPPEN IN OPM
--------------------------------------------
 - Geen

PROCEDURE VOOR HET INVOEGEN VAN DE TSL
------------------------------------------------------------------------------------
Selecteer één of meerdere vloerelement, zodat het geheel is omsloten door ringbalk details.











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords Drill, Beam
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 051108 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060420 (v1.1)
* Change: Add static cuts
*
* Revised: Anno Sportel 060929 (v1.2)
* Change: Trekstangen solve error with map.
*
* Revised: Anno Sportel 060929 (v1.3)
* Change: Plaats ringbalken in floorgroup.
*
* Revised: Anno Sportel 060929 (v1.4)
* Change: Correct position of trekstangen.
*
* Revised: Anno Sportel 071024 (v1.5)
* Change: Rename satelitescript GH-Trekstang to GH-Haakanker.
*
* Revised: Anno Sportel 071029 (v1.6)
* Change: Placement (TRUE/FALSE) satelitescript GH-Haakanker as a property.
*
*/


//Script uses mm
Unit(1,"mm");
double dEps = U(0.01);


//------------------------------------------------------------------------------------------------------------------------------
//                                                                     Properties in OPM

int arNTrueFalse[] = {TRUE, FALSE};
String arSTrueFalse[] = {"Ja", "Nee"};
PropString sHookAnchors(0, arSTrueFalse, T("Haakankers plaatsen"),1);
int bHookAnchors = arNTrueFalse[arSTrueFalse.find(sHookAnchors, 1)];

//------------------------------------------------------------------------------------------------------------------------------
//                                                                            Insert


if( _bOnInsert ){
	showDialogOnce("|_Default|");
	PrEntity ssE(T("Selecteer een aantal elementen.\nHet geheel moet omsloten zijn door ringbalk details"), Element());

	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
}

setMarbleDiameter(U(4));

//------------------------------------------------------------------------------------------------------------------------------
//                                                                Find beams with code RB

if( _Element.length() == 0 ){ eraseInstance();return;}
Vector3d vx = _Element[0].vecX();
Vector3d vy = _Element[0].vecY();
Vector3d vz = _Element[0].vecZ();

Point3d arPtOrg[0];

String arSBmCode[] = {
	"RB"
};

Beam arBmRB[0];
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	arPtOrg.append(el.ptOrg());

	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arSBmCode.find(bm.name("beamcode")) != -1 ){
			arBmRB.append(bm);
		}
	}	
}
arPtOrg = Line( _Element[0].ptOrg(), _Element[0].vecX()).orderPoints(arPtOrg);
_Pt0 = arPtOrg[0];

if( arBmRB.length() == 0 ){
	reportMessage(T("\nGeen balken met code RB gevonden!"));
	return;
}

Beam arBmLeft[0];
double arDLeft[0];
Beam arBmFront[0];
double arDFront[0];
Beam arBmRight[0];
double arDRight[0];
Beam arBmTop[0];
double arDTop[0];

double dLeft;
double dFront;
double dRight;
double dTop;

int bLeftRightSet = FALSE;
int bFrontTopSet = FALSE;

for( int i=0;i<arBmRB.length();i++ ){
	Beam bm = arBmRB[i];
	Body bdBm = bm.realBody();
	bdBm.vis(i);
	if( bm.vecX().isParallelTo(vy) ){
		double dLR = vx.dotProduct(bm.ptCen() - _Pt0);
		double dDist = vy.dotProduct(bm.ptCen() - _Pt0);
		if( !bLeftRightSet ){
			bLeftRightSet = TRUE;
			dLeft = dLR;
			dRight = dLR;
			arBmLeft.append(bm);
			arDLeft.append(dDist);
			arBmRight.append(bm);
			arDRight.append(dDist);
		}
		else{
			if( abs(dLeft - dLR) < dEps ){
				arBmLeft.append(bm);
				arDLeft.append(dDist);
			}
			if( (dLeft - dLR) > dEps ){
				arBmLeft.setLength(0);
				arBmLeft.append(bm);
				arDLeft.setLength(0);
				arDLeft.append(dDist);
				dLeft = dLR;
			}
			if( abs(dRight - dLR) < dEps ){
				arBmRight.append(bm);
				arDRight.append(dDist);
			}
			if( (dLR - dRight) > dEps ){
				arBmRight.setLength(0);
				arBmRight.append(bm);
				arDRight.setLength(0);
				arDRight.append(dDist);
				dRight = dLR;
			}
		}
	}
	else if( bm.vecX().isParallelTo(vx) ){
		double dFT = vy.dotProduct(bm.ptCen() - _Pt0);
		double dDist = vx.dotProduct(bm.ptCen() - _Pt0);
		if( !bFrontTopSet ){
			bFrontTopSet = TRUE;
			dFront = dFT;
			dTop = dFT;
			arBmFront.append(bm);
			arDFront.append(dDist);
			arBmTop.append(bm);
			arDTop.append(dDist);
		}
		else{
			if( abs(dFront - dFT) < dEps ){
				arBmFront.append(bm);
				arDFront.append(dDist);
			}
			if( (dFront - dFT) > dEps ){
				arBmFront.setLength(0);
				arBmFront.append(bm);
				arDFront.setLength(0);
				arDFront.append(dDist);
				dFront = dFT;
			}
			if( abs(dTop - dFT) < dEps ){
				arBmTop.append(bm);
				arDTop.append(dDist);
			}
			if( (dFT - dTop) > dEps ){
				arBmTop.setLength(0);
				arBmTop.append(bm);
				arDTop.setLength(0);
				arDTop.append(dDist);
				dTop = dFT;
			}
		}
	}
	else{

	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                Sort beams
//Left
Beam bmD;
double dD;
for (int b1=1; b1<arBmLeft.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arDLeft[lb1]<arDLeft[b2]) {
      dD = arDLeft[b2];		arDLeft[b2] = arDLeft[lb1];	 	arDLeft[lb1] = dD;
	bmD = arBmLeft[b2];		arBmLeft[b2] = arBmLeft[lb1];	arBmLeft[lb1] = bmD;
      lb1=b2;
    }
  }
}

//Front
for (int b1=1; b1<arBmFront.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arDFront[lb1]<arDFront[b2]) {
      dD = arDFront[b2];		arDFront[b2] = arDFront[lb1];	 	arDFront[lb1] = dD;
	bmD = arBmFront[b2];	arBmFront[b2] = arBmFront[lb1];	arBmFront[lb1] = bmD;
      lb1=b2;
    }
  }
}

//Right
for (int b1=1; b1<arBmRight.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arDRight[lb1]<arDRight[b2]) {
      dD = arDRight[b2];		arDRight[b2] = arDRight[lb1];	 	arDRight[lb1] = dD;
	bmD = arBmRight[b2];	arBmRight[b2] = arBmRight[lb1];	arBmRight[lb1] = bmD;
      lb1=b2;
    }
  }
}

//Top
for (int b1=1; b1<arBmTop.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arDTop[lb1]<arDTop[b2]) {
      dD = arDTop[b2];		arDTop[b2] = arDTop[lb1];	 	arDTop[lb1] = dD;
	bmD = arBmTop[b2];		arBmTop[b2] = arBmTop[lb1];	arBmTop[lb1] = bmD;
      lb1=b2;
    }
  }
}

if( arBmLeft.length() == 0 )reportError(T("\nAan de linkerkant is geen ringbalk gevonden!"));
Beam bmLeft = arBmLeft[0];
for( int i=1;i<arBmLeft.length();i++ ){
	Beam bm = arBmLeft[i];
	bmLeft.dbJoin(bm);
}
bmLeft.setLabel("Legnummer: 1");

if( arBmFront.length() == 0 )reportError(T("\nAan de voorkant is geen ringbalk gevonden!"));
Beam bmFront = arBmFront[0];
for( int i=1;i<arBmFront.length();i++ ){
	Beam bm = arBmFront[i];
	bmFront.dbJoin(bm);
}
bmFront.setLabel("Legnummer: 2");

if( arBmRight.length() == 0 )reportError(T("\nAan de rechterkant is geen ringbalk gevonden!"));
Beam bmRight = arBmRight[0];
for( int i=1;i<arBmRight.length();i++ ){
	Beam bm = arBmRight[i];
	bmRight.dbJoin(bm);
}
bmRight.setLabel("Legnummer: 3");

if( arBmTop.length() == 0 )reportError(T("\nAan de bovenkant is geen ringbalk gevonden!"));
Beam bmTop = arBmTop[0];
for( int i=1;i<arBmTop.length();i++ ){
	Beam bm = arBmTop[i];
	bmTop.dbJoin(bm);
}
bmTop.setLabel("Legnummer: 4");

Vector3d vTransform = vy * bmFront.dD(vy);
bmLeft.transformBy(vTransform);
bmRight.transformBy(vTransform);
Cut cutStatic(bmFront.ptCen() - vy * 0.5 * bmFront.dD(vy), -vy);
bmLeft.addToolStatic(cutStatic, _kStretchOnInsert);
bmRight.addToolStatic(cutStatic, _kStretchOnInsert);

bmFront.stretchDynamicTo(bmRight);
bmFront.stretchDynamicTo(bmLeft);
bmTop.stretchDynamicTo(bmLeft);
bmTop.stretchDynamicTo(bmRight);

Beam arBmCut[0];
Point3d arPtCut[0];
Vector3d arVCut[0];

double dAngle = 48;

arPtCut.append( bmFront.ptCen() + vz * 0.5 * bmFront.dD(vz) );
arBmCut.append( bmRight );
arVCut.append( vz.rotateBy(dAngle, vx) );

arPtCut.append( bmFront.ptCen() + vz * 0.5 * bmFront.dD(vz) );
arBmCut.append( bmLeft );
arVCut.append( vz.rotateBy(dAngle, vx) );

arPtCut.append( bmTop.ptCen() + vz * 0.5 * bmTop.dD(vz) );
arBmCut.append( bmRight );
arVCut.append( vz.rotateBy(dAngle, -vx) );

arPtCut.append( bmTop.ptCen() + vz * 0.5 * bmTop.dD(vz) );
arBmCut.append( bmLeft );
arVCut.append( vz.rotateBy(dAngle, -vx) );

String sName = "GH-Cut";
Vector3d vUcsX(1,0,0);	
Vector3d vUcsY(0,1,0);
GenBeam arGenBm[0];
Element arEl[0];
Point3d arPt[0];
int arPropInt[0];
double arPropDouble[0];
String arPropString[0];

for( int i=0;i<arBmCut.length();i++){
	Beam bmCut = arBmCut[i];
	Point3d ptCut = arPtCut[i];
	Vector3d vCut = arVCut[i];
	
	arGenBm.setLength(0);
	arGenBm.append(bmCut);
	arPt.setLength(0);
	arPt.append(ptCut);
	TslInst tslCut;
	tslCut.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
	Map mapCut;
	mapCut.setVector3d("vCut", vCut);
	tslCut.setMap(mapCut);
}

Beam arBmDrill1[0];
Beam arBmDrill2[0];
arBmDrill1.append(bmLeft);	arBmDrill2.append(bmFront);
arBmDrill1.append(bmFront);	arBmDrill2.append(bmRight);
arBmDrill1.append(bmRight);	arBmDrill2.append(bmTop);
arBmDrill1.append(bmTop);	arBmDrill2.append(bmLeft);
sName = "GH-BoringenHoekRingbalk";

for( int i=0;i<arBmDrill1.length();i++ ){
	Beam bm1 = arBmDrill1[i];
	Beam bm2 = arBmDrill2[i];
	
	arGenBm.setLength(0);
	arGenBm.append(bm1);
	arGenBm.append(bm2);
	TslInst tslDrill;
	tslDrill.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
}

//Mark 38 x 89 beam on ringbalk
sName = "GH-Mark";

Beam arBmMark[0];				Vector3d arVecMark[0];
arBmMark.append(bmLeft);		arVecMark.append(vx);
arBmMark.append(bmFront);		arVecMark.append(vy);
arBmMark.append(bmRight);		arVecMark.append(-vx);
arBmMark.append(bmTop);		arVecMark.append(-vy);

String sBmCode38 = "38";

for( int e=0;e<_Element.length();e++ ){
	Beam arBm[] = _Element[e].beam();
	
	for(int i=0;i<arBm.length();i++ ){
		Beam bm38 = arBm[i];
		if( bm38.name("beamCode").token(0) == sBmCode38 ){
			Body bd = bm38.realBody();
			
			Point3d ptMin = bd.ptCen() - bm38.vecX() * 0.5 * bd.lengthInDirection(bm38.vecX());
			Point3d ptMax = bd.ptCen() + bm38.vecX() * 0.5 * bd.lengthInDirection(bm38.vecX());
					
			Beam bmMark;
			Vector3d vecMark;
			double dMin;
			int bMinSet = FALSE;
			for( int j=0;j<arBmMark.length();j++ ){
				Beam bm = arBmMark[j];
				Vector3d vec = arVecMark[j];
							
				if( !bm.vecX().isParallelTo(bm38.vecX()) )continue;	
			
				double dDist = abs( vec.dotProduct(bm.ptCen() - bm38.ptCen()) );
				if( !bMinSet ){
					bMinSet = TRUE;
					dMin = dDist;
					bmMark = bm;
					vecMark = vec;
				}
				else{
					if( (dMin - dDist) > dEps ){
						dMin = dDist;
						bmMark = bm;
						vecMark = vec;
					}
				}			
			}
		
			if( bmMark.bIsValid() ){
				arGenBm.setLength(0);
				arGenBm.append(bmMark);
				arPt.setLength(0);
				arPt.append(ptMin);
				TslInst tslMarkMin;
				tslMarkMin.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
				Map mapMarkMin;
				mapMarkMin.setVector3d("vMark", vecMark);
				tslMarkMin.setMap(mapMarkMin);
				
				arPt.setLength(0);
				arPt.append(ptMax);
				TslInst tslMarkMax;
				tslMarkMax.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
				Map mapMarkMax;
				mapMarkMax.setVector3d("vMark", vecMark);
				tslMarkMax.setMap(mapMarkMax);
			}
		}
	}
}			

if( bHookAnchors ){
	//Trekstangen
	double dEdge = U(1000);
	double dCenterSpacing = U(1100);
	double dMinimumRestValue = U(20);
	
	//Beam on left are transformed after this tsl is finished. Manipulate the tsl GH-Trekstangen with this transformation
	double dTransform = bmFront.dD(vy);
	
	sName = "GH-Haakanker";
	arEl.setLength(0);
	arEl.append(_Element);
	
	//Left
	Map mapDirection;
	mapDirection.setVector3d("vDirection", vx);
	arGenBm.setLength(0);
	arGenBm.append(bmLeft);
	int bLastOnePlaced = FALSE;
	Point3d ptFirstOne = bmFront.ptCen()
		+ vy * (0.5 * bmFront.dD(vy) + dEdge - dTransform)
		+ vx * vx.dotProduct((bmLeft.ptCen() - vx * (.5 * bmLeft.dD(vx) + U(25))) - bmFront.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmFront.ptCen());
	Point3d ptLastOne = bmTop.ptCen()
		- vy * (0.5 * bmTop.dD(vy) + dEdge + dTransform)
		+ vx * vx.dotProduct((bmLeft.ptCen() - vx * (.5 * bmLeft.dD(vx) + U(25))) - bmTop.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmTop.ptCen());
	int nAmount = 0;
	while( !bLastOnePlaced ){
		Point3d ptThisOne = ptFirstOne + vy * nAmount * dCenterSpacing;
		if( vy.dotProduct(ptLastOne - ptThisOne) < dMinimumRestValue ){
			ptThisOne = ptLastOne;
			bLastOnePlaced = TRUE;
		}	
		
		arPt.setLength(0);
		arPt.append(ptThisOne);
		TslInst tslTrekstang;
		tslTrekstang.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString, TRUE, mapDirection );
		nAmount++;
	}
	
	//Front
	mapDirection = Map();
	mapDirection.setVector3d("vDirection", vy);
	arGenBm.setLength(0);
	arGenBm.append(bmFront);
	bLastOnePlaced = FALSE;
	ptFirstOne = bmLeft.ptCen()
		+ vx * (0.5 * bmLeft.dD(vx) + dEdge)
		+ vy * vy.dotProduct((bmFront.ptCen() - vy * (.5 * bmFront.dD(vy) + U(25))) - bmLeft.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmLeft.ptCen());
	ptLastOne = bmRight.ptCen()
		- vx * (0.5 * bmRight.dD(vx) + dEdge)
		+ vy * vy.dotProduct((bmFront.ptCen() - vy * (.5 * bmFront.dD(vy) + U(25))) - bmRight.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmRight.ptCen());
	nAmount = 0;
	while( !bLastOnePlaced ){
		Point3d ptThisOne = ptFirstOne + vx * nAmount * dCenterSpacing;
		if( vx.dotProduct(ptLastOne - ptThisOne) < dMinimumRestValue ){
		ptThisOne = ptLastOne;
				bLastOnePlaced = TRUE;
		}	
		
		arPt.setLength(0);
		arPt.append(ptThisOne);
		TslInst tslTrekstang;
		tslTrekstang.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString, TRUE, mapDirection );
		nAmount++;
	}
	
	//Right
	mapDirection = Map();
	mapDirection.setVector3d("vDirection", -vx);
	arGenBm.setLength(0);
	arGenBm.append(bmRight);
	bLastOnePlaced = FALSE;
	ptFirstOne = bmFront.ptCen()
		+ vy * (0.5 * bmFront.dD(vy) + dEdge - dTransform)
		+ vx * vx.dotProduct((bmRight.ptCen() + vx * (.5 * bmRight.dD(vx) + U(25))) - bmFront.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmFront.ptCen());
	ptLastOne = bmTop.ptCen()
		- vy * (0.5 * bmTop.dD(vy) + dEdge + dTransform)
		+ vx * vx.dotProduct((bmRight.ptCen() + vx * (.5 * bmRight.dD(vx) + U(25))) - bmTop.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmTop.ptCen());
	nAmount = 0;
	while( !bLastOnePlaced ){
		Point3d ptThisOne = ptFirstOne + vy * nAmount * dCenterSpacing;
		if( vy.dotProduct(ptLastOne - ptThisOne) < dMinimumRestValue ){
			ptThisOne = ptLastOne;
			bLastOnePlaced = TRUE;
		}	
		
		arPt.setLength(0);
		arPt.append(ptThisOne);
		TslInst tslTrekstang;
		tslTrekstang.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString, TRUE, mapDirection );
		nAmount++;
	}
	
	//Top
	mapDirection = Map();
	mapDirection.setVector3d("vDirection", -vy);
	arGenBm.setLength(0);
	arGenBm.append(bmTop);
	bLastOnePlaced = FALSE;
	ptFirstOne = bmLeft.ptCen()
		+ vx * (0.5 * bmLeft.dD(vx) + dEdge)
		+ vy * vy.dotProduct((bmTop.ptCen() + vy * (.5 * bmTop.dD(vy) + U(25))) - bmLeft.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmLeft.ptCen());
	ptLastOne = bmRight.ptCen()
		- vx * (0.5 * bmRight.dD(vx) + dEdge)
		+ vy * vy.dotProduct((bmTop.ptCen() + vy * (.5 * bmTop.dD(vy) + U(25))) - bmRight.ptCen())
		+ _ZW * _ZW.dotProduct((_Pt0 - _ZW * U(40.5)) - bmRight.ptCen());
	nAmount = 0;
	while( !bLastOnePlaced ){
		Point3d ptThisOne = ptFirstOne + vx * nAmount * dCenterSpacing;
		if( vx.dotProduct(ptLastOne - ptThisOne) < dMinimumRestValue ){
			ptThisOne = ptLastOne;
			bLastOnePlaced = TRUE;
		}	
		
		arPt.setLength(0);
		arPt.append(ptThisOne);
		TslInst tslTrekstang;
		tslTrekstang.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString, TRUE, mapDirection );
		nAmount++;
	}
}

//Export ringbalken to floorgroup
bmLeft.assignToElementFloorGroup(_Element[0], TRUE, 0, 'Z');
bmFront.assignToElementFloorGroup(_Element[0], TRUE, 0, 'Z');
bmRight.assignToElementFloorGroup(_Element[0], TRUE, 0, 'Z');
bmTop.assignToElementFloorGroup(_Element[0], TRUE, 0, 'Z');

//Erase instance
eraseInstance();








#End
#BeginThumbnail









#End
