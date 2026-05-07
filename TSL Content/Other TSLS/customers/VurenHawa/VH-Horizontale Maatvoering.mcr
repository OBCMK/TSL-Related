#Version 8
#BeginDescription
	-------------------------------------------------------------------------
		Versie 1.7: 05.02.2008
		        as@hsb-cad.com
	-------------------------------------------------------------------------



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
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
* Revised: Anno Sportel 060501 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 060530 (v1.1)
* Change:  Update at visit VH
*
* Revised:	Anno Sportel 02.07.2007 (v1.2)
* Change:	Change: Solve issues described in document 'Tsl VH-Maatvoering Opmerkingen 18-06-07.doc' attached to Case Number hsb# 200702-01268
*
* Revised: Anno Sportel 23.08.2007 (v1.3)
* Change: Solve issues described in document 'Tsl VH-Maatvoering Opmerkingen 06-07-07.doc' attached to Case Number hsb# 200702-01268
*
* Revised: Anno Sportel 24.08.2007 (v1.4)
* Change: Solve issues described in document 'Tsl VH-Maatvoering Opmerkingen 24-08-07.doc' attached to Case Number hsb# 200702-01268
*
* Revised: Anno Sportel 26.09.2007 (v1.5)
* Change: Add Wall Dimensions
*
* Revised: Anno Sportel 02.10.2007 (v1.6)
* Change: Solve isseu on wall dimensioning
*
* Revised: Anno Sportel 05.02.2008 (v1.7)
* Change: Add L-Beamcodes, ignore points of those beams
*
*/

int nLog = 0;
if( nLog == 1 ) reportNotice("\n\n------------------------------------------------------------------------------------------------------"+scriptName()); 
double dEps = U(1.01, "mm");

int nPS = 0;
int nPD = 0;
int nPI = 0;

PropInt nAh1(nPI,4,T("Ah1:                        Index panlatlengte"));nPI++;
PropInt nBlanksAh1(nPI, 0, "Ah1: Aantal wit-regels");nPI++;
PropInt nBh1(nPI,3,T("Bh1:                        Index tengelverdeling"));nPI++;
PropInt nBlanksBh1(nPI, 0, "Bh1: Aantal wit-regels");nPI++;
PropInt nCh1(nPI,2,T("Ch1:                        Index bovenhuid"));nPI++;
PropInt nBlanksCh1(nPI, 0, "Ch1: Aantal wit-regels");nPI++;
PropInt nCh2(nPI,2,T("Ch2:                        Index buitenbeplating"));nPI++;
PropInt nBlanksCh2(nPI, 0, "Ch2: Aantal wit-regels");nPI++;
PropInt nDh1(nPI,-4,T("Dh1:                        Index spoorverdeling"));nPI++;
PropInt nBlanksDh1(nPI, 0, "Dh1: Aantal wit-regels");nPI++;
PropInt nDh2(nPI,-5,T("Dh2:                        Index gordinglengte"));nPI++;
PropInt nBlanksDh2(nPI, 0, "Dh2: Aantal wit-regels");nPI++;
PropInt nDh3(nPI,-6,T("Dh3:                        Index liggerverdeling"));nPI++;
PropInt nBlanksDh3(nPI, 0, "Dh3: Aantal wit-regels");nPI++;
PropInt nDh4(nPI,-6,T("Dh4:                        Index stijlverdeling"));nPI++;
PropInt nBlanksDh4(nPI, 0, "Dh4: Aantal wit-regels");nPI++;
PropInt nEh1(nPI,-2,T("Eh1:                        Index onderhuid"));nPI++;
PropInt nBlanksEh1(nPI, 0, "Eh1: Aantal wit-regels");nPI++;
PropInt nEh2(nPI,-2,T("Eh2:                        Index binnenbeplating"));nPI++;
PropInt nBlanksEh2(nPI, 0, "Eh2: Aantal wit-regels");nPI++;
PropInt nFh1(nPI,-7,T("Fh1:                        Index rachellengte"));nPI++;
PropInt nBlanksFh1(nPI, 0, "Fh1: Aantal wit-regels");nPI++;
PropInt nGh1(nPI,-8,T("Gh1:                        Index klosverdeling"));nPI++;
PropInt nBlanksGh1(nPI, 0, "Gh1: Aantal wit-regels");nPI++;
PropInt nHh1(nPI,-3,T("Hh1:                        Index regellengte"));nPI++;
PropInt nBlanksHh1(nPI, 0, "Hh1: Aantal wit-regels");nPI++;
PropInt nJh1(nPI,1,T("Jh1:                        Index doorvoersparing 1"));nPI++;
PropInt nBlanksJh1(nPI, 0, "Jh1: Aantal wit-regels");nPI++;
PropInt nJh2(nPI,-1,T("Jh2:                        Index doorvoersparing 2"));nPI++;
PropInt nBlanksJh2(nPI, 0, "Jh2: Aantal wit-regels");nPI++;
PropInt nKh1(nPI,-9,T("Kh1:                        Index framemaat"));nPI++;
PropInt nBlanksKh1(nPI, 0, "Kh1: Aantal wit-regels");nPI++;
PropInt nLh1(nPI,-10,T("Lh1:                        Index segmentmaat"));nPI++;
PropInt nBlanksLh1(nPI, 0, "Lh1: Aantal wit-regels");nPI++;

PropString sDimStyle(nPS, _DimStyles, T("Maatvoeringsstijl"));nPS++;

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	
	showDialogOnce("_Default");
	return;
}

if( _Viewport.length()==0 ){
	eraseInstance();
	return;
}
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

ElementWallSF elSF = (ElementWallSF)el;
int bElIsWall = elSF.bIsValid();

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.

Beam arBm[] = el.beam();
GenBeam arGBm[] = el.genBeam();
TslInst arTsl[] = el.tslInst();

double dVpScale = ps2ms.scale();
Display dp(-1);
dp.dimStyle(sDimStyle,dVpScale);

if( nLog == 1 ) reportNotice("\nCalculate extreme vertices of element");

String arSBmCodesToExclude[] = {
	"A-RUITER",
	"A-GOOTPLANK",
	"A-GOOTREGEL",
	"A-GOOTLAT",
	"A-NEUSREGEL-VERT",
	"O-ONDERREGEL-HSK",
	"O-ONDERREGEL-HKS",
	"O-SCHARNIERPLANK",
	"KOPPELREGEL",
	"A-PANLAT",
	"O-BOVENREGEL-HKS",
	"L-RAAMLAT",
	"L-RAAMKLOS",
	"L-KOPPELRAVELING"
};

int arNBmTypeValidRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};
int arNBmTypeValidStud[] = {
	_kStud,
	_kSFStudLeft,
	_kSFStudRight
};

String arSBmCodeFrame[] = {
	"O-KANTSPOOR"
};
String arSBmCodeFh1[] = {
	"A-RACHEL"
};
String arSBmCodeGh1[] = {
	"A-KLOS",
	"O-KLOS"
};
String arSBmCodeHh1[] = {
	"O-DRUKREGEL",
	"O-OPLEGREGEL",
	"O-RACHEL",
	"O-OPHANGREGEL"
};

Point3d arPtGBm[0];
Point3d arPtBm[0];
Point3d arPtFrameLeft[0];
Point3d arPtFrameRight[0];
Beam arBmRafter[0];
Beam arBmStud[0];
Beam arBmPurlin[0];
Point3d arPtPurlin[0];
Beam arBmFh1[0];
Point3d arPtBmFh1[0];
Beam arBmGh1[0];
Point3d arPtBmGh1[0];
Beam arBmHh1[0];
Point3d arPtBmHh1[0];
Point3d arPtZn1[0];
Sheet arShZn1[0];
Point3d arPtZn4[0];
Sheet arShZn4[0];
Point3d arPtZn5[0];
Sheet arShZn5[0];
Sheet arShTileOpening[0];
Point3d arPtZn6[0];
Sheet arShZn6[0];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	
	if( gBm.myZoneIndex() == 0 ){
		Beam bm = (Beam)gBm;

		String sBmCode = bm.beamCode();
		if( arSBmCodesToExclude.find(sBmCode) != -1 ){
			continue;
		}
		if( arSBmCodeGh1.find(sBmCode) == -1 ){
			arPtBm.append(gBm.realBody().allVertices());
		}
		
		if( arNBmTypeValidRafter.find(bm.type()) != -1 ){
			arBmRafter.append(bm);
		}
		
		if( arNBmTypeValidStud.find(bm.type()) != -1 ){
			arBmStud.append(bm);
		}
		
		if( sBmCode == "" ){
			arBmPurlin.append(bm);
			arPtPurlin.append(bm.realBody().allVertices());
		}
		
		if( arSBmCodeFrame.find(sBmCode) != -1 ){
			if( abs(vx.dotProduct(bm.ptCen() - el.ptOrg())) < U(800) ){
				arPtFrameLeft.append(bm.dimPoints(DimLine(el.ptOrg(), vx, vy), _kLeft));
			}
			else{
				arPtFrameRight.append(bm.dimPoints(DimLine(el.ptOrg(), vx, vy), _kRight));
			}
		}
			
		if( arSBmCodeFh1.find(sBmCode) != -1 ){
			arBmFh1.append(bm);
			arPtBmFh1.append(bm.realBody().allVertices());
		}
		if( arSBmCodeGh1.find(sBmCode) != -1 ){
			arBmGh1.append(bm);
			arPtBmGh1.append(bm.realBody().allVertices());
		}
		if( arSBmCodeHh1.find(sBmCode) != -1 ){
			
			arBmHh1.append(bm);
			arPtBmHh1.append(bm.ptCenSolid() - bm.vecX() * .5 * bm.solidLength());
			arPtBmHh1.append(bm.ptCenSolid() + bm.vecX() * .5 * bm.solidLength());
		}
	}
	
	if( gBm.myZoneIndex() == 1 ){
		arPtZn1.append(gBm.realBody().allVertices());
		Sheet shZn1 = (Sheet)gBm;
		if( shZn1.bIsValid() )arShZn1.append(shZn1);
	}
	
	if( gBm.myZoneIndex() == 4 ){
		arPtZn4.append(gBm.realBody().allVertices());
		Sheet shZn4 = (Sheet)gBm;
		if( shZn4.bIsValid() )arShZn4.append(shZn4);
	}
	
	if( gBm.myZoneIndex() == 5 ){
		arPtZn5.append(gBm.realBody().allVertices());
		Sheet shZn5 = (Sheet)gBm;
		if( shZn5.bIsValid() ){
			arShZn5.append(shZn5);
			if( shZn5.label() == "PANLAT-A" ){
				arShTileOpening.append(shZn5);
			}
		}		
	}
	
	if( gBm.myZoneIndex() == -1 ){
		arPtZn6.append(gBm.realBody().allVertices());
		Sheet shZn6 = (Sheet)gBm;
		if( shZn6.bIsValid() )arShZn6.append(shZn6);
	}

	if( _bOnDebug ){
		dp.color(gBm.color());
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(ms2ps);
		dp.draw(bdGBm);
	}
	
	arPtGBm.append(gBm.realBody().allVertices());
}

double dMinX;
double dMinY;
double dMaxX;
double dMaxY;
int bMinMaxSet = FALSE;
for( int i=0;i<arPtGBm.length();i++ ){
	Point3d pt = arPtGBm[i];
	
	double dDistX = vx.dotProduct(pt - el.ptOrg());
	double dDistY = vy.dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxSet ){
		dMinX = dDistX;
		dMinY = dDistY;
		dMaxX = dDistX;
		dMaxY = dDistY;
		
		bMinMaxSet = TRUE;
	}
	else{
		if( (dMinX - dDistX)>dEps ){
			dMinX = dDistX;
		}
		if( (dMinY - dDistY)>dEps ){
			dMinY = dDistY;
		}
		if( (dDistX - dMaxX)>dEps ){
			dMaxX = dDistX;
		}
		if( (dDistY - dMaxY)>dEps ){
			dMaxY = dDistY;
		}
	}	
}
Point3d ptMinXMinY = el.ptOrg() + vx * dMinX + vy * dMinY;		
Point3d ptMinXMaxY = el.ptOrg() + vx * dMinX + vy * dMaxY;
Point3d ptMaxXMinY = el.ptOrg() + vx * dMaxX + vy * dMinY;
Point3d ptMaxXMaxY = el.ptOrg() + vx * dMaxX + vy * dMaxY;

double dMinXBm;
double dMinYBm;
double dMaxXBm;
double dMaxYBm;
int bMinMaxBmSet = FALSE;
double dMinXBmBack;
double dMinYBmBack;
double dMaxXBmBack;
double dMaxYBmBack;
int bMinMaxBmBackSet = FALSE;
double dMinXBmFront;
double dMinYBmFront;
double dMaxXBmFront;
double dMaxYBmFront;
int bMinMaxBmFrontSet = FALSE;
for( int i=0;i<arPtBm.length();i++ ){
	Point3d pt = arPtBm[i];
	
	double dDistX = csEl.vecX().dotProduct(pt - el.ptOrg());
	double dDistY = csEl.vecY().dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxBmSet ){
		dMinXBm = dDistX;
		dMinYBm = dDistY;
		dMaxXBm = dDistX;
		dMaxYBm = dDistY;
		
		bMinMaxBmSet = TRUE;
	}
	else{
		if( (dMinXBm - dDistX)>dEps ){
			dMinXBm = dDistX;
		}
		if( (dMinYBm - dDistY)>dEps ){
			dMinYBm = dDistY;
		}
		if( (dDistX - dMaxXBm)>dEps ){
			dMaxXBm = dDistX;
		}
		if( (dDistY - dMaxYBm)>dEps ){
			dMaxYBm = dDistY;
		}
	}
	
	if( abs(csEl.vecZ().dotProduct(pt - (el.ptOrg() - csEl.vecZ() * el.zone(0).dH()))) < dEps ){
		if( !bMinMaxBmBackSet ){
			dMinXBmBack = dDistX;
			dMinYBmBack = dDistY;
			dMaxXBmBack = dDistX;
			dMaxYBmBack = dDistY;
		
			bMinMaxBmBackSet = TRUE;
		}
		else{
			if( (dMinXBmBack - dDistX)>dEps ){
				dMinXBmBack = dDistX;
			}
			if( (dMinYBmBack - dDistY)>dEps ){
				dMinYBmBack = dDistY;
			}
			if( (dDistX - dMaxXBmBack)>dEps ){
				dMaxXBmBack = dDistX;
			}
			if( (dDistY - dMaxYBmBack)>dEps ){
				dMaxYBmBack = dDistY;
			}
		}		
	}
	
	if( abs(csEl.vecZ().dotProduct(pt - el.ptOrg())) < dEps ){
		if( !bMinMaxBmFrontSet ){
			dMinXBmFront = dDistX;
			dMinYBmFront = dDistY;
			dMaxXBmFront = dDistX;
			dMaxYBmFront = dDistY;
		
			bMinMaxBmFrontSet = TRUE;
		}
		else{
			if( (dMinXBmFront - dDistX)>dEps ){
				dMinXBmFront = dDistX;
			}
			if( (dMinYBmFront - dDistY)>dEps ){
				dMinYBmFront = dDistY;
			}
			if( (dDistX - dMaxXBmFront)>dEps ){
				dMaxXBmFront = dDistX;
			}
			if( (dDistY - dMaxYBmFront)>dEps ){
				dMaxYBmFront = dDistY;
			}
		}		
	}
}
Point3d ptMinXMinYBm = el.ptOrg() + csEl.vecX() * dMinXBm + csEl.vecY() * dMinYBm;		
Point3d ptMinXMaxYBm = el.ptOrg() + csEl.vecX() * dMinXBm + csEl.vecY() * dMaxYBm;
Point3d ptMaxXMinYBm = el.ptOrg() + csEl.vecX() * dMaxXBm + csEl.vecY() * dMinYBm;
Point3d ptMaxXMaxYBm = el.ptOrg() + csEl.vecX() * dMaxXBm + csEl.vecY() * dMaxYBm;
Point3d ptMinXMinYBmBack = el.ptOrg() + csEl.vecX() * dMinXBmBack + csEl.vecY() * dMinYBmBack;		
Point3d ptMinXMaxYBmBack = el.ptOrg() + csEl.vecX() * dMinXBmBack + csEl.vecY() * dMaxYBmBack;
Point3d ptMaxXMinYBmBack = el.ptOrg() + csEl.vecX() * dMaxXBmBack + csEl.vecY() * dMinYBmBack;
Point3d ptMaxXMaxYBmBack = el.ptOrg() + csEl.vecX() * dMaxXBmBack + csEl.vecY() * dMaxYBmBack;
Point3d ptMinXMinYBmFront = el.ptOrg() + csEl.vecX() * dMinXBmFront + csEl.vecY() * dMinYBmFront;		
Point3d ptMinXMaxYBmFront = el.ptOrg() + csEl.vecX() * dMinXBmFront + csEl.vecY() * dMaxYBmFront;
Point3d ptMaxXMinYBmFront = el.ptOrg() + csEl.vecX() * dMaxXBmFront + csEl.vecY() * dMinYBmFront;
Point3d ptMaxXMaxYBmFront = el.ptOrg() + csEl.vecX() * dMaxXBmFront + csEl.vecY() * dMaxYBmFront;

double dMinXZn4;
double dMinYZn4;
double dMaxXZn4;
double dMaxYZn4;
int bMinMaxZn4Set = FALSE;
for( int i=0;i<arPtZn4.length();i++ ){
	Point3d pt = arPtZn4[i];
	
	double dDistX = csEl.vecX().dotProduct(pt - el.ptOrg());
	double dDistY = csEl.vecY().dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxZn4Set ){
		dMinXZn4 = dDistX;
		dMinYZn4 = dDistY;
		dMaxXZn4 = dDistX;
		dMaxYZn4 = dDistY;
		
		bMinMaxZn4Set = TRUE;
	}
	else{
		if( (dMinXZn4 - dDistX)>dEps ){
			dMinXZn4 = dDistX;
		}
		if( (dMinYZn4 - dDistY)>dEps ){
			dMinYZn4 = dDistY;
		}
		if( (dDistX - dMaxXZn4)>dEps ){
			dMaxXZn4 = dDistX;
		}
		if( (dDistY - dMaxYZn4)>dEps ){
			dMaxYZn4 = dDistY;
		}
	}	
}
Point3d ptMinXMinYZn4 = el.ptOrg() + csEl.vecX() * dMinXZn4 + csEl.vecY() * dMinYZn4;		
Point3d ptMinXMaxYZn4 = el.ptOrg() + csEl.vecX() * dMinXZn4 + csEl.vecY() * dMaxYZn4;
Point3d ptMaxXMinYZn4 = el.ptOrg() + csEl.vecX() * dMaxXZn4 + csEl.vecY() * dMinYZn4;
Point3d ptMaxXMaxYZn4 = el.ptOrg() + csEl.vecX() * dMaxXZn4 + csEl.vecY() * dMaxYZn4;

double dMinXZn5;
double dMinYZn5;
double dMaxXZn5;
double dMaxYZn5;
int bMinMaxZn5Set = FALSE;
for( int i=0;i<arPtZn5.length();i++ ){
	Point3d pt = arPtZn5[i];
	
	double dDistX = csEl.vecX().dotProduct(pt - el.ptOrg());
	double dDistY = csEl.vecY().dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxZn5Set ){
		dMinXZn5 = dDistX;
		dMinYZn5 = dDistY;
		dMaxXZn5 = dDistX;
		dMaxYZn5 = dDistY;
		
		bMinMaxZn5Set = TRUE;
	}
	else{
		if( (dMinXZn5 - dDistX)>dEps ){
			dMinXZn5 = dDistX;
		}
		if( (dMinYZn5 - dDistY)>dEps ){
			dMinYZn5 = dDistY;
		}
		if( (dDistX - dMaxXZn5)>dEps ){
			dMaxXZn5 = dDistX;
		}
		if( (dDistY - dMaxYZn5)>dEps ){
			dMaxYZn5 = dDistY;
		}
	}	
}
Point3d ptMinXMinYZn5 = el.ptOrg() + csEl.vecX() * dMinXZn5 + csEl.vecY() * dMinYZn5;		
Point3d ptMinXMaxYZn5 = el.ptOrg() + csEl.vecX() * dMinXZn5 + csEl.vecY() * dMaxYZn5;
Point3d ptMaxXMinYZn5 = el.ptOrg() + csEl.vecX() * dMaxXZn5 + csEl.vecY() * dMinYZn5;
Point3d ptMaxXMaxYZn5 = el.ptOrg() + csEl.vecX() * dMaxXZn5 + csEl.vecY() * dMaxYZn5;

double dMinXZn6;
double dMinYZn6;
double dMaxXZn6;
double dMaxYZn6;
int bMinMaxZn6Set = FALSE;
for( int i=0;i<arPtZn6.length();i++ ){
	Point3d pt = arPtZn6[i];
	
	double dDistX = csEl.vecX().dotProduct(pt - el.ptOrg());
	double dDistY = csEl.vecY().dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxZn6Set ){
		dMinXZn6 = dDistX;
		dMinYZn6 = dDistY;
		dMaxXZn6 = dDistX;
		dMaxYZn6 = dDistY;
		
		bMinMaxZn6Set = TRUE;
	}
	else{
		if( (dMinXZn6 - dDistX)>dEps ){
			dMinXZn6 = dDistX;
		}
		if( (dMinYZn6 - dDistY)>dEps ){
			dMinYZn6 = dDistY;
		}
		if( (dDistX - dMaxXZn6)>dEps ){
			dMaxXZn6 = dDistX;
		}
		if( (dDistY - dMaxYZn6)>dEps ){
			dMaxYZn6 = dDistY;
		}
	}	
}
Point3d ptMinXMinYZn6 = el.ptOrg() + csEl.vecX() * dMinXZn6 + csEl.vecY() * dMinYZn6;		
Point3d ptMinXMaxYZn6 = el.ptOrg() + csEl.vecX() * dMinXZn6 + csEl.vecY() * dMaxYZn6;
Point3d ptMaxXMinYZn6 = el.ptOrg() + csEl.vecX() * dMaxXZn6 + csEl.vecY() * dMinYZn6;
Point3d ptMaxXMaxYZn6 = el.ptOrg() + csEl.vecX() * dMaxXZn6 + csEl.vecY() * dMaxYZn6;


if( nLog == 1 ) reportNotice("\nArrays to position dimlines"); 
Point3d arPtDim[0];

Map mapArPtDim = Map();
int arNPositionIndex[0];
int arNDisplayModusMiddle[0];
int arNDisplayModusEnd[0];
String arSTxt[0];
int arBSetDeltaOnTop[0];
int arNTimesExtraOffset[0];
String arSType[0];
int arNBlanks[0];

int nNrOfDimLines = 0;
int nIndex = 0;
int nObject = 0;

//Line to order points
Line lnX(el.ptOrg(), vx);
//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Ah1
nIndex = 0;
nObject = 10*nAh1;
int bAh1BlanksSet = FALSE;

if( nObject != 0 && !bElIsWall ){
	//Overstek
	Point3d ptMinXMinYFrame = ptMinXMinYBm;
	arPtFrameLeft = lnX.orderPoints(arPtFrameLeft);
	if( arPtFrameLeft.length() > 0 ){
		ptMinXMinYFrame = arPtFrameLeft[0];
	}
	if( vx.dotProduct(ptMinXMinYFrame - ptMinXMinYZn5) > 0 ){ 
		arPtDim.setLength(0);
		
		arPtDim.append(ptMinXMinYFrame);
		arPtDim.append(ptMinXMinYZn5);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
	
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);	
			arSTxt.append("overstek");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Ah1");
			arNBlanks.append(nBlanksAh1);
					
			nNrOfDimLines++;
			nIndex++;
		}
	}
	
	Point3d ptMaxXMinYFrame = ptMaxXMinYBm;
	arPtFrameRight = lnX.orderPoints(arPtFrameRight);
	if( arPtFrameRight.length() > 0 ){
		ptMaxXMinYFrame = arPtFrameRight[arPtFrameRight.length() - 1];
	}
	if( vx.dotProduct(ptMaxXMinYZn5 - ptMaxXMinYBm) > 0 ){
		arPtDim.setLength(0);
		
		arPtDim.append(ptMaxXMinYFrame);	
		arPtDim.append(ptMaxXMinYZn5);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
	
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);	
			arSTxt.append("overstek");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Ah1");
			arNBlanks.append(nBlanksAh1);
		
			nNrOfDimLines++;
			nIndex++;
		}
	}

	//Opening
	for( int i=0;i<arShTileOpening.length();i++ ){
		Sheet sh = arShTileOpening[i];
		
		Point3d arPtTmp[] = sh.dimPoints(DimLine(el.ptOrg(), vx, vy), _kLeftAndRight);
		arPtDim.setLength(0);
		arPtDim.append(arPtTmp);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
		
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);
			arSTxt.append("panlatlengte sparing");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Ah1");
			arNBlanks.append(nBlanksAh1);
			
			nNrOfDimLines++;
			nIndex++;
		}
	}

	//Max. length
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYZn5);
	arPtDim.append(ptMaxXMinYZn5);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("max. panlatlengte");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Ah1");
		arNBlanks.append(nBlanksAh1);
	
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Bh1
nIndex = 0;
nObject = 10*nBh1;

if( nObject != 0 && !bElIsWall ){
	//Lath cummulative
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYZn4);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn4, _kRight));
	arPtDim.append(ptMaxXMinYZn4);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimNone);
		arNDisplayModusEnd.append(_kDimPar);
		arSTxt.append("doortelmaat tengels");
		arBSetDeltaOnTop.append(FALSE);
		arNTimesExtraOffset.append(0);
		arSType.append("Bh1");
		arNBlanks.append(nBlanksBh1);
		
		nNrOfDimLines++;
		nIndex++;
	}

	//Lath
	arPtDim.setLength(0);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn4, _kLeftAndRight));
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("tengels");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(1);
		arSType.append("Bh1");
		arNBlanks.append(nBlanksBh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Ch1
nIndex = 0;
nObject = 10*nCh1;

if( nObject != 0 && !bElIsWall){
	//Sheets at opening
	PlaneProfile ppZn1 = el.profNetto(1);
	PLine arPlZn1[] = ppZn1.allRings();
	int arBRingIsOpening[] = ppZn1.ringIsOpening();
	
	PLine arPlOp[0];
	Body bdZn1;
	for( int i=0;i<arPlZn1.length();i++ ){
		PLine pl = arPlZn1[i];
		int bIsOpening = arBRingIsOpening[i];
				
		if( !bIsOpening ){
			Body bd(pl, U(1000)*vz,0);
			bdZn1.addPart(bd);
		}
		else{
			Body bd(pl, U(1100)*vz,0);
			bdZn1.subPart(bd);
			arPlOp.append(pl);
		}
	}
		
	for( int i=0;i<arPlOp.length();i++ ){
		PLine pl = arPlOp[i];
		Point3d ptOpCen = Body(pl, vz).ptCen();
		
		Line lnOp(ptOpCen, vx);
		arPtDim.setLength(0);
		arPtDim.append(ptMinXMinYBm);
		arPtDim.append(bdZn1.intersectPoints(lnOp));
		arPtDim.append(ptMaxXMinYBm);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
				
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);
			arSTxt.append("zaagmaten sparing");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Ch1");
			arNBlanks.append(nBlanksCh1);
			
			nNrOfDimLines++;
			nIndex++;
		}
	}
	
	//zone 1
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn1, _kLeftAndRight));
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("bovenhuid");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Ch1");
		arNBlanks.append(nBlanksCh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Ch2
nIndex = 0;
nObject = 10*nCh2;

if( nObject != 0 && bElIsWall){
	//Sheets at opening
	PlaneProfile ppZn1 = el.profNetto(1);
	PLine arPlZn1[] = ppZn1.allRings();
	int arBRingIsOpening[] = ppZn1.ringIsOpening();
	
	PLine arPlOp[0];
	Body bdZn1;
	for( int i=0;i<arPlZn1.length();i++ ){
		PLine pl = arPlZn1[i];
		int bIsOpening = arBRingIsOpening[i];
				
		if( !bIsOpening ){
			Body bd(pl, U(1000)*vz,0);
			bdZn1.addPart(bd);
		}
		else{
			Body bd(pl, U(1100)*vz,0);
			bdZn1.subPart(bd);
			arPlOp.append(pl);
		}
	}
		
	for( int i=0;i<arPlOp.length();i++ ){
		PLine pl = arPlOp[i];
		Point3d ptOpCen = Body(pl, vz).ptCen();
		
		Line lnOp(ptOpCen, vx);
		arPtDim.setLength(0);
		arPtDim.append(ptMinXMinYBm);
		arPtDim.append(bdZn1.intersectPoints(lnOp));
		arPtDim.append(ptMaxXMinYBm);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
				
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);
			arSTxt.append("zaagmaten sparing");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Ch2");
			arNBlanks.append(nBlanksCh2);
			
			nNrOfDimLines++;
			nIndex++;
		}
	}
	
	//zone 1
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn1, _kLeftAndRight));
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("bovenbeplating");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Ch2");
		arNBlanks.append(nBlanksCh2);
		
		nNrOfDimLines++;
		nIndex++;
	}
}


//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Dh1
nIndex = 0;
nObject = 10*nDh1;

if( nObject != 0 && !bElIsWall){
	Point3d arPtRafterLeftTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmRafter, _kLeft);
	arPtRafterLeftTmp = lnX.orderPoints(arPtRafterLeftTmp);
	Point3d arPtRafterLeft[0];
	
	Point3d ptPrev = Point3d();
	for( int i=0;i<arPtRafterLeftTmp.length();i++ ){
		Point3d pt = arPtRafterLeftTmp[i];
		if( arPtRafterLeft.length() == 0 ){
			arPtRafterLeft.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtRafterLeft.append(pt);
		ptPrev = pt;
	}
	
	Point3d arPtRafterRightTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmRafter, _kRight);
	arPtRafterRightTmp = lnX.orderPoints(arPtRafterRightTmp);
	Point3d arPtRafterRight[0];
	
	ptPrev = Point3d();
	for( int i=(arPtRafterRightTmp.length()-1);i>-1;i-- ){
		Point3d pt = arPtRafterRightTmp[i];
		if( arPtRafterRight.length() == 0 ){
			arPtRafterRight.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtRafterRight.append(pt);
		ptPrev = pt;
	}
	
	//rafters
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtRafterLeft);
	arPtDim.append(arPtRafterRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("spoorverdeling");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Dh1");
		arNBlanks.append(nBlanksDh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
	
	//Cumm. rafters
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtRafterRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimNone);
		arNDisplayModusEnd.append(_kDimPar);
		arSTxt.append("doortelmaat sporen");
		arBSetDeltaOnTop.append(FALSE);
		arNTimesExtraOffset.append(1);
		arSType.append("Dh1");
		arNBlanks.append(nBlanksDh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Dh2
nIndex = 0;
nObject = 10*nDh2;

if( nObject != 0 && !bElIsWall){
	//Max. length purlin
	arPtPurlin = lnX.orderPoints(arPtPurlin,U(1));

	arPtDim.setLength(0);
	if( arPtPurlin.length() > 1 ){
		arPtDim.append(ptMinXMinYBm);
		arPtDim.append(arPtPurlin[0]);
		arPtDim.append(arPtPurlin[arPtPurlin.length() - 1]);
		arPtDim.append(ptMaxXMinYBm);
	}
	
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("gordinglengte");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Dh2");
		arNBlanks.append(nBlanksDh2);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Dh3
nIndex = 0;
nObject = 10*nDh3;

if( nObject != 0 && vz.isParallelTo(_ZW) && !bElIsWall){
	Point3d arPtRafterLeftTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmRafter, _kLeft);
	arPtRafterLeftTmp = lnX.orderPoints(arPtRafterLeftTmp);
	Point3d arPtRafterLeft[0];
	
	Point3d ptPrev = Point3d();
	for( int i=0;i<arPtRafterLeftTmp.length();i++ ){
		Point3d pt = arPtRafterLeftTmp[i];
		if( arPtRafterLeft.length() == 0 ){
			arPtRafterLeft.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtRafterLeft.append(pt);
		ptPrev = pt;
	}
	
	Point3d arPtRafterRightTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmRafter, _kRight);
	arPtRafterRightTmp = lnX.orderPoints(arPtRafterRightTmp);
	Point3d arPtRafterRight[0];
	
	ptPrev = Point3d();
	for( int i=(arPtRafterRightTmp.length()-1);i>-1;i-- ){
		Point3d pt = arPtRafterRightTmp[i];
		if( arPtRafterRight.length() == 0 ){
			arPtRafterRight.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtRafterRight.append(pt);
		ptPrev = pt;
	}
	
	//rafters
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtRafterLeft);
	arPtDim.append(arPtRafterRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("liggerverdeling");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Dh3");
		arNBlanks.append(nBlanksDh3);
		
		nNrOfDimLines++;
		nIndex++;
	}
	
	//Cumm. rafters
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtRafterRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimNone);
		arNDisplayModusEnd.append(_kDimPar);
		arSTxt.append("doortelmaat liggers");
		arBSetDeltaOnTop.append(FALSE);
		arNTimesExtraOffset.append(1);
		arSType.append("Dh3");
		arNBlanks.append(nBlanksDh3);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Dh4
nIndex = 0;
nObject = 10*nDh4;

if( nObject != 0 && bElIsWall){
	Point3d arPtStudLeftTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmStud, _kLeft);
	arPtStudLeftTmp = lnX.orderPoints(arPtStudLeftTmp);
	Point3d arPtStudLeft[0];
	
	Point3d ptPrev = Point3d();
	for( int i=0;i<arPtStudLeftTmp.length();i++ ){
		Point3d pt = arPtStudLeftTmp[i];
		if( arPtStudLeft.length() == 0 ){
			arPtStudLeft.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtStudLeft.append(pt);
		ptPrev = pt;
	}
	
	Point3d arPtStudRightTmp[] = DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmStud, _kRight);
	arPtStudRightTmp = lnX.orderPoints(arPtStudRightTmp);
	Point3d arPtStudRight[0];
	
	ptPrev = Point3d();
	for( int i=(arPtStudRightTmp.length()-1);i>-1;i-- ){
		Point3d pt = arPtStudRightTmp[i];
		if( arPtStudRight.length() == 0 ){
			arPtStudRight.append(pt);
			ptPrev = pt;
			continue;
		}
		if( abs(vx.dotProduct(pt - ptPrev))<U(40) ){
			ptPrev = pt;
			continue;
		}
		
		arPtStudRight.append(pt);
		ptPrev = pt;
	}
	
	//studs
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtStudLeft);
	arPtDim.append(arPtStudRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("stijlverdeling");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Dh4");
		arNBlanks.append(nBlanksDh4);
		
		nNrOfDimLines++;
		nIndex++;
	}
	
	//Cumm. studs
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(arPtStudRight);
	arPtDim.append(ptMaxXMinYBm);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));
	
	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimNone);
		arNDisplayModusEnd.append(_kDimPar);
		arSTxt.append("doortelmaat stijlen");
		arBSetDeltaOnTop.append(FALSE);
		arNTimesExtraOffset.append(1);
		arSType.append("Dh4");
		arNBlanks.append(nBlanksDh4);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Eh1
nIndex = 0;
nObject = 10*nEh1;

if( nObject != 0 && !bElIsWall){
	//Sheets at opening
	PlaneProfile ppZn6 = el.profNetto(-1);
	PLine arPlZn6[] = ppZn6.allRings();
	int arBRingIsOpening[] = ppZn6.ringIsOpening();
	
	PLine arPlOp[0];
	Body bdZn6;
	for( int i=0;i<arPlZn6.length();i++ ){
		PLine pl = arPlZn6[i];
		int bIsOpening = arBRingIsOpening[i];
				
		if( !bIsOpening ){
			Body bd(pl, U(1000)*vz,0);
			bdZn6.addPart(bd);
		}
		else{
			Body bd(pl, U(1100)*vz,0);
			bdZn6.subPart(bd);
			arPlOp.append(pl);
		}
	}
		
	for( int i=0;i<arPlOp.length();i++ ){
		PLine pl = arPlOp[i];
		Point3d ptOpCen = Body(pl, vz).ptCen();
		
		Line lnOp(ptOpCen, vx);
		arPtDim.setLength(0);
		arPtDim.append(ptMinXMinYBmBack);
		arPtDim.append(bdZn6.intersectPoints(lnOp));
		arPtDim.append(ptMaxXMinYBmBack);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
		
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);
			arSTxt.append("zaagmaten sparing");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Eh1");
			arNBlanks.append(nBlanksEh1);
			
			nNrOfDimLines++;
			nIndex++;
		}
	}
	
	//zone 6
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBmBack);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn6, _kLeftAndRight));
	arPtDim.append(ptMaxXMinYBmBack);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("onderhuid");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Eh1");
		arNBlanks.append(nBlanksEh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Eh2
nIndex = 0;
nObject = 10*nEh2;

if( nObject != 0 && bElIsWall){
	//Sheets at opening
	PlaneProfile ppZn6 = el.profNetto(-1);
	PLine arPlZn6[] = ppZn6.allRings();
	int arBRingIsOpening[] = ppZn6.ringIsOpening();
	
	PLine arPlOp[0];
	Body bdZn6;
	for( int i=0;i<arPlZn6.length();i++ ){
		PLine pl = arPlZn6[i];
		int bIsOpening = arBRingIsOpening[i];
				
		if( !bIsOpening ){
			Body bd(pl, U(1000)*vz,0);
			bdZn6.addPart(bd);
		}
		else{
			Body bd(pl, U(1100)*vz,0);
			bdZn6.subPart(bd);
			arPlOp.append(pl);
		}
	}
		
	for( int i=0;i<arPlOp.length();i++ ){
		PLine pl = arPlOp[i];
		Point3d ptOpCen = Body(pl, vz).ptCen();
		
		Line lnOp(ptOpCen, vx);
		arPtDim.setLength(0);
		arPtDim.append(ptMinXMinYBmBack);
		arPtDim.append(bdZn6.intersectPoints(lnOp));
		arPtDim.append(ptMaxXMinYBmBack);
		arPtDim = lnX.projectPoints(arPtDim);
		arPtDim = lnX.orderPoints(arPtDim,U(1));
		
		if( arPtDim.length() > 1 ){
			mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
			arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
			arNDisplayModusMiddle.append(_kDimPar);
			arNDisplayModusEnd.append(_kDimNone);
			arSTxt.append("zaagmaten sparing");
			arBSetDeltaOnTop.append(TRUE);
			arNTimesExtraOffset.append(0);
			arSType.append("Eh2");
			arNBlanks.append(nBlanksEh2);
			
			nNrOfDimLines++;
			nIndex++;
		}
	}
	
	//zone 6
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBmBack);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arShZn6, _kLeftAndRight));
	arPtDim.append(ptMaxXMinYBmBack);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("binnenbeplating");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Eh2");
		arNBlanks.append(nBlanksEh2);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Fh1
nIndex = 0;
nObject = 10*nFh1;

if( nObject != 0 && !bElIsWall){
	//max. rachellengte
	arPtDim.setLength(0);
	
	arPtBmFh1 = lnX.orderPoints(arPtBmFh1,U(1));
	
	if( arPtBmFh1.length()>1 ){
		arPtDim.append(ptMinXMinYBm);
		arPtDim.append(arPtBmFh1[0]);
		arPtDim.append(arPtBmFh1[arPtBmFh1.length() - 1]);
		arPtDim.append(ptMaxXMinYBm);
	}		
	
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("max.rachellengte");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Fh1");
		arNBlanks.append(nBlanksFh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}


//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Gh1
nIndex = 0;
nObject = 10*nGh1;

if( nObject != 0 && !bElIsWall){
	//klosverdeling
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
//	arPtDim.append(arPtBmGh1);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmGh1, _kLeftAndRight));
	arPtDim.append(ptMaxXMinYBm);

	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("klosverdeling");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Gh1");
		arNBlanks.append(nBlanksGh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
	
	//doortelmaat klossen
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(DimLine(el.ptOrg(), vx, vy).collectDimPoints(arBmGh1, _kRight));
	arPtDim.append(ptMaxXMinYBm);

	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimNone);
		arNDisplayModusEnd.append(_kDimPar);
		arSTxt.append("doortelmaat klossen");
		arBSetDeltaOnTop.append(FALSE);
		arNTimesExtraOffset.append(1);
		arSType.append("Gh1");
		arNBlanks.append(nBlanksGh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Hh1
nIndex = 0;
nObject = 10*nHh1;

if( nObject != 0 ){
	//regels
	arPtDim.setLength(0);
	
	if( arPtBmHh1.length()>1 ){
		arPtDim.append(ptMinXMinYBm);
		arPtDim.append(arPtBmHh1);
		arPtDim.append(ptMaxXMinYBm);
	}		
	
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("regel");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Hh1");
		arNBlanks.append(nBlanksHh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Jh1
nIndex = 0;
nObject = 10*nJh1;

if( nObject != 0 ){
	//doorvoersparing
	arPtDim.setLength(0);
	
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		if( tsl.scriptName() == "VH-Mantelpijp" ){
			Point3d ptPipe = tsl.ptOrg();
			double dDiam = tsl.propDouble(0);
			double dDiamHoleInSheet = tsl.propDouble(1);
			double dAngle = tsl.propDouble(2);
			double dOffsetTop = tsl.propDouble(3);
					
			//Vector for direction of tube
			Vector3d vTube(_ZW.rotateBy((90 - dAngle), el.vecX()));
			if( vTube.isParallelTo(csEl.vecY()) ){
				reportWarning(T("\nDakdoorvoer loopt parallel met balken!\nPas de hoek aan!"));
				return;
			}
			Line lnTube( ptPipe, vTube );	
			double dAng = vTube.angleTo(el.vecZ(), el.vecX());
	
			//Find top of tube.
			Plane pnTop( ptPipe + csEl.vecZ() * dOffsetTop, csEl.vecZ() );
			Point3d ptTubeTop = lnTube.intersect(pnTop, 0);
			ptTubeTop.vis(1);
			
			arPtDim.append( ptTubeTop + el.vecX() * 0.5 * dDiam );
			arPtDim.append( ptTubeTop - el.vecX() * 0.5 * dDiam );
		}
	}
	
	arPtDim.append(ptMinXMinYBm);
	arPtDim.append(ptMaxXMinYBm);

	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("doorvoersparing");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Jh1");
		arNBlanks.append(nBlanksJh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Jh2
nIndex = 0;
nObject = 10*nJh2;

if( nObject != 0 ){
	//doorvoersparing
	arPtDim.setLength(0);
	
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		if( tsl.scriptName() == "VH-Mantelpijp" ){
			Point3d ptPipe = tsl.ptOrg();
			double dDiam = tsl.propDouble(0);
			double dDiamHoleInSheet = tsl.propDouble(1);
			double dAngle = tsl.propDouble(2);
			double dOffsetTop = tsl.propDouble(3);
					
			//Vector for direction of tube
			Vector3d vTube(_ZW.rotateBy((90 - dAngle), el.vecX()));
			if( vTube.isParallelTo(csEl.vecY()) ){
				reportWarning(T("\nDakdoorvoer loopt parallel met balken!\nPas de hoek aan!"));
				return;
			}
			Line lnTube( ptPipe, vTube );	
			double dAng = vTube.angleTo(el.vecZ(), el.vecX());
	
			//Find top of tube.
			Plane pnTop( ptPipe + csEl.vecZ() * dOffsetTop, csEl.vecZ() );
			Point3d ptTubeTop = lnTube.intersect(pnTop, 0);
			ptTubeTop.vis(1);
			
			arPtDim.append( ptTubeTop + el.vecX() * 0.5 * dDiamHoleInSheet );
			arPtDim.append( ptTubeTop - el.vecX() * 0.5 * dDiamHoleInSheet );
		}
	}
	
	arPtDim.append(ptMinXMinYBmBack);
	arPtDim.append(ptMaxXMinYBmBack);

	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 2 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("doorvoersparing");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Jh2");
		arNBlanks.append(nBlanksJh2);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Kh1
nIndex = 0;
nObject = 10*nKh1;

if( nObject != 0 ){
	//frame
	arPtDim.setLength(0);
	if( arPtFrameLeft.length() == 0 ){
		arPtDim.append(ptMinXMinYBm);
	}
	else{
		arPtDim.append(arPtFrameLeft);
	}
	if( arPtFrameRight.length() == 0 ){
		arPtDim.append(ptMaxXMinYBm);
	}
	else{
		arPtDim.append(arPtFrameRight);
	}
	arPtDim.append(ptMinXMinY);
	arPtDim.append(ptMaxXMinY);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("frame");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Kh1");
		arNBlanks.append(nBlanksKh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}

//------------------------------------------------------------------------------------------------------------------------------
//                                                                 Lh1
nIndex = 0;
nObject = 10*nLh1;

if( nObject != 0 ){
	//segment
	arPtDim.setLength(0);
	arPtDim.append(ptMinXMinY);
	arPtDim.append(ptMaxXMinY);
	arPtDim = lnX.projectPoints(arPtDim);
	arPtDim = lnX.orderPoints(arPtDim,U(1));

	if( arPtDim.length() > 1 ){
		mapArPtDim.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDim);
		arNPositionIndex.append( nObject/abs(nObject) * (abs(nObject)+nIndex) );
		arNDisplayModusMiddle.append(_kDimPar);
		arNDisplayModusEnd.append(_kDimNone);
		arSTxt.append("segment");
		arBSetDeltaOnTop.append(TRUE);
		arNTimesExtraOffset.append(0);
		arSType.append("Lh1");
		arNBlanks.append(nBlanksLh1);
		
		nNrOfDimLines++;
		nIndex++;
	}
}
/*	

//--------------------------------------------------------------------------------------------------------------------
//                                                              Mantelpijp
Line lnElY(el.ptOrg(), el.vecY());

Point3d arPtPipeBottom[] = {ptMinXMinYBm, ptMaxXMaxYBm};
int bPipeFound = FALSE;
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.scriptName() == "VH-Mantelpijp" ){
		Point3d ptPipe = tsl.ptOrg();
		double dDiam = tsl.propDouble(0);
		double dDiamHoleInSheet = tsl.propDouble(1);
		double dAngle = tsl.propDouble(2);
		double dOffsetTop = tsl.propDouble(3);
				
		//Vector for direction of tube
		Vector3d vTube(_ZW.rotateBy((90 - dAngle), el.vecX()));
		if( vTube.isParallelTo(csEl.vecY()) ){
			reportWarning(T("\nDakdoorvoer loopt parallel met balken!\nPas de hoek aan!"));
			return;
		}
		Line lnTube( ptPipe, vTube );
		double dAng = vTube.angleTo(el.vecZ(), el.vecX());

		//Find top of tube.
		Plane pnTop( ptPipe + csEl.vecZ() * dOffsetTop, csEl.vecZ() );
		Point3d ptTubeTop = lnTube.intersect(pnTop, 0);
		ptTubeTop.vis(1);
		
		arPtPipeBottom.append( ptTubeTop + el.vecX() * 0.5 * dDiam );
		arPtPipeBottom.append( ptTubeTop - el.vecX() * 0.5 * dDiam );
		
		bPipeFound = TRUE;
	}
}

if( bPipeFound ){
	//Bottom
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtPipeBottom);
	arNSide.append(2);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("mantelpijp");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}


*/

//Order dimlines
int nSort;
String sSort;
Point3d arPtSort[0];
for(int s1=1;s1<nNrOfDimLines;s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arNPositionIndex[s11] < arNPositionIndex[s2];
		if( bSort ){
			nSort = arNPositionIndex[s2];					arNPositionIndex[s2] = arNPositionIndex[s11];								arNPositionIndex[s11] = nSort;
			nSort = arNDisplayModusMiddle[s2];				arNDisplayModusMiddle[s2] = arNDisplayModusMiddle[s11];					arNDisplayModusMiddle[s11] = nSort;
			nSort = arNDisplayModusEnd[s2];				arNDisplayModusEnd[s2] = arNDisplayModusEnd[s11];							arNDisplayModusEnd[s11] = nSort;
			sSort = arSTxt[s2];								arSTxt[s2] = arSTxt[s11];														arSTxt[s11] = sSort;
			nSort = arBSetDeltaOnTop[s2];					arBSetDeltaOnTop[s2] = arBSetDeltaOnTop[s11];								arBSetDeltaOnTop[s11] = nSort;
			nSort = arNTimesExtraOffset[s2];				arNTimesExtraOffset[s2] = arNTimesExtraOffset[s11];							arNTimesExtraOffset[s11] = nSort;
			sSort = arSType[s2];								arSType[s2] = arSType[s11];														arSType[s11] = sSort;
			nSort = arNBlanks[s2];							arNBlanks[s2] = arNBlanks[s11];												arNBlanks[s11] = nSort;
			arPtSort = mapArPtDim.getPoint3dArray(s2);	mapArPtDim.setPoint3dArray(mapArPtDim.keyAt(s2), mapArPtDim.getPoint3dArray(s11)); 	mapArPtDim.setPoint3dArray(mapArPtDim.keyAt(s11), arPtSort);

			s11=s2;
		}
	}
}

for(int s1=1;s1<nNrOfDimLines;s1++){
	int s11 = s1;
	if( arNPositionIndex[s11] > 0 ){
		break;
	}
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arNPositionIndex[s11] > arNPositionIndex[s2];
		if( bSort ){
			nSort = arNPositionIndex[s2];					arNPositionIndex[s2] = arNPositionIndex[s11];								arNPositionIndex[s11] = nSort;
			nSort = arNDisplayModusMiddle[s2];				arNDisplayModusMiddle[s2] = arNDisplayModusMiddle[s11];					arNDisplayModusMiddle[s11] = nSort;
			nSort = arNDisplayModusEnd[s2];				arNDisplayModusEnd[s2] = arNDisplayModusEnd[s11];							arNDisplayModusEnd[s11] = nSort;
			sSort = arSTxt[s2];								arSTxt[s2] = arSTxt[s11];														arSTxt[s11] = sSort;
			nSort = arBSetDeltaOnTop[s2];					arBSetDeltaOnTop[s2] = arBSetDeltaOnTop[s11];								arBSetDeltaOnTop[s11] = nSort;
			nSort = arNTimesExtraOffset[s2];				arNTimesExtraOffset[s2] = arNTimesExtraOffset[s11];							arNTimesExtraOffset[s11] = nSort;
			sSort = arSType[s2];								arSType[s2] = arSType[s11];														arSType[s11] = sSort;
			nSort = arNBlanks[s2];							arNBlanks[s2] = arNBlanks[s11];												arNBlanks[s11] = nSort;
			arPtSort = mapArPtDim.getPoint3dArray(s2);	mapArPtDim.setPoint3dArray(mapArPtDim.keyAt(s2), mapArPtDim.getPoint3dArray(s11)); 	mapArPtDim.setPoint3dArray(mapArPtDim.keyAt(s11), arPtSort);

			s11=s2;
		}
	}
}


double dOffsetTxt = dVpScale * U(5);

double dOffsetLeft = dVpScale * U(5);
double dOffsetRight = dVpScale * U(5);
double dOffsetTop = dVpScale * U(5);
double dOffsetBottom = dVpScale * U(10);

double dBetweenLinesLeft = dVpScale * U(5);
double dBetweenLinesRight = dVpScale * U(5);
double dBetweenLinesTop = dVpScale * U(5);
double dBetweenLinesBottom = dVpScale * U(5);

if( nLog == 1 ) reportNotice("\nDraw dimlines"); 
int nMapIndex =0;
String sPreviousType = "FirstType";
while( mapArPtDim.hasPoint3dArray("arPtToDim"+nMapIndex) ){
	//Dim points
	Point3d arPtToDim[] = mapArPtDim.getPoint3dArray("arPtToDim"+nMapIndex);
	
	//Parameters for dim
	Point3d ptDim;
	Vector3d vxDim;
	Vector3d vyDim;
	Point3d ptTxt;
	int nFlagX = 1;
	
	//Parameters for dimLine
	int nSide = arNPositionIndex[nMapIndex];
	int nDisplayModusMiddle = arNDisplayModusMiddle[nMapIndex];
	int nDisplayModusEnd = arNDisplayModusEnd[nMapIndex];
	int bSetDeltaOnTop = arBSetDeltaOnTop[nMapIndex];
	int nTimesExtraOffset = arNTimesExtraOffset[nMapIndex];
	String sType = arSType[nMapIndex];
	int nBlanks = arNBlanks[nMapIndex];

	if( sPreviousType != sType ){
		sPreviousType = sType;
		nTimesExtraOffset += nBlanks;
	}

	if( nSide > 0 ){//Top
		dOffsetTop = dOffsetTop + nTimesExtraOffset * dBetweenLinesTop;
		ptDim = ptMinXMaxY + vy * dOffsetTop;
		ptTxt = ptMaxXMaxY + vy * dOffsetTop + vx * dOffsetTxt;
		dOffsetTop = dOffsetTop + dBetweenLinesTop;
		vxDim = vx;
		vyDim = vy;		
		nFlagX = 1;
	}
	if( nSide < 0 ){//Bottom
		dOffsetBottom = dOffsetBottom + nTimesExtraOffset * dBetweenLinesBottom;
		ptDim = ptMinXMinY - vy * dOffsetBottom;
		ptTxt = ptMaxXMinY - vy * dOffsetBottom +vx * dOffsetTxt;
		dOffsetBottom = dOffsetBottom + dBetweenLinesBottom;
		vxDim = vx;
		vyDim = vy;
		nFlagX = 1;
	}
	
	//Draw dimline
	DimLine dimLine(ptDim, vxDim, vyDim);
	Dim dim(dimLine, arPtToDim, "<>", "<>", nDisplayModusMiddle, nDisplayModusEnd);
	dim.setDeltaOnTop(bSetDeltaOnTop);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	
	//Place text.
	String sTxt = arSTxt[nMapIndex];
	ptTxt.transformBy(ms2ps);
	Vector3d vxTxt = vxDim;
	vxTxt.transformBy(ms2ps);
	Vector3d vyTxt = vyDim;
	vyTxt.transformBy(ms2ps);
	dp.draw(sTxt, ptTxt, vxTxt, vyTxt, nFlagX, 0);

	nMapIndex++;
}

_Map = Map();
if( nLog == 1 ) reportNotice("\n------------------------------------------------------------------------------------------------------"+scriptName()); 



#End
#BeginThumbnail




#End
