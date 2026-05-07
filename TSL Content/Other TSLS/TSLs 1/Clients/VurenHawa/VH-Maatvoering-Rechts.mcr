#Version 7
#BeginDescription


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
* Revised: Anno Sportel 060307
* Change:  First revision
*
* Revised: Anno Sportel 070306
* Change:  Filter specific beamcodes
*
*/

int nLog = 0;
if( nLog == 1 ) reportNotice("\n\n------------------------------------------------------------------------------------------------------"+scriptName()); 
double dEps = U(1.01, "mm");

PropString sDimStyle(0, _DimStyles, T("Maatvoeringsstijl"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een vieport")));
	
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

Display dp(-1);
dp.dimStyle(sDimStyle);

if( nLog == 1 ) reportNotice("\nCalculate extreme vertices of element");
String arSFBmCode[] = {
	"L-KEPERRUITER",
	"A-VULREGEL",
	"A-NEUSREGEL-VERT"
};

Point3d arPtGBm[0];
Point3d arPtBm[0];
Point3d arPtZn5[0];
Sheet arShZn5[0];
Point3d arPtZn6[0];
Sheet arShZn6[0];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	
	if( gBm.myZoneIndex() == 0 ){
		Beam bm = (Beam)gBm;
		if( arSFBmCode.find(bm.beamCode()) != -1 ){
			continue;
		}
		arPtBm.append(gBm.realBody().allVertices());
	}
	
	if( gBm.myZoneIndex() == 5 ){
		arPtZn5.append(gBm.realBody().allVertices());
		Sheet shZn5 = (Sheet)gBm;
		if( shZn5.bIsValid() )arShZn5.append(shZn5);
	}
	
	if( gBm.myZoneIndex() == -1 ){
		arPtZn6.append(gBm.realBody().allVertices());
		Sheet shZn6 = (Sheet)gBm;
		if( shZn6.bIsValid() )arShZn6.append(shZn6);
	}
	
	arPtGBm.append(gBm.realBody().allVertices());
	
	if( _bOnDebug ){
		dp.color(gBm.color());
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(ms2ps);
		dp.draw(bdGBm);
	}
}
dp.color(7);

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
int nNrOfDimLines = 0;

int arNSide[0];
int arNDisplayModusMiddle[0];
int arNDisplayModusEnd[0];
String arSTxt[0];
int arBSetDeltaOnTop[0];
int arNTimesExtraOffset[0];

//--------------------------------------------------------------------------------------------------------------------
//                                                              Panlatten
Point3d arPtTilesCumm[] = {ptMinXMinYBmFront, ptMaxXMaxYBmFront};
//Right
for( int i=0;i<arShZn5.length();i++ ){
	Sheet sh = arShZn5[i];
	
	Point3d arPtSh[] = sh.realBody().allVertices();
	
	Line lnSortY(el.ptOrg(), csEl.vecY());
	Point3d arPtShY[] = lnSortY.orderPoints(arPtSh);
	if( arPtShY.length() == 0 )continue;
	arPtTilesCumm.append(arPtShY[arPtShY.length() - 1]);
}
if( arPtTilesCumm.length() > 2 ){
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtTilesCumm);
	arNSide.append(0);
	arNDisplayModusMiddle.append(_kDimNone);
	arNDisplayModusEnd.append(_kDimPar);
	arSTxt.append("doortelmaat panlatten");
	arBSetDeltaOnTop.append(FALSE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                              Mantelpijp
Line lnElY(el.ptOrg(), el.vecY());
//sort sheets of zone 5
Sheet shSort;
for(int s1=1;s1<arShZn5.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( el.vecY().dotProduct(arShZn5[s11].ptCen() - arShZn5[s2].ptCen()) < 0 ){
			shSort = arShZn5[s2];			arShZn5[s2] = arShZn5[s11];				arShZn5[s11] = shSort;
			
			s11=s2;
		}
	}
}

Point3d arPtPipeRight1[] = {ptMinXMinYBmFront, ptMaxXMaxYBmFront};
Point3d arPtPipeRight2[] = {ptMinXMinYBmBack, ptMaxXMaxYBmBack};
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
		
		//Find bottom of tube
		Point3d ptBottom = el.ptOrg() - csEl.vecZ() * el.zone(0).dH();
		for( int i=-1;i>-5;i-- ){
			double dZone = el.zone(i).dH();
			ptBottom = ptBottom - csEl.vecZ() * dZone;
		}
		Plane pnBottom( ptBottom, csEl.vecZ() );
		Point3d ptTubeBottom = lnTube.intersect(pnBottom, 0);
		
		arPtPipeRight1.append( ptTubeTop + el.vecY() * 0.5 * dDiam/cos(dAng) );
		arPtPipeRight1.append( ptTubeTop - el.vecY() * 0.5 * dDiam/cos(dAng) );
		
		if( arShZn5.length() > 0 ){
			Sheet shPrev = arShZn5[0];
			for( int j=1;j<arShZn5.length();j++ ){
				Sheet sh = arShZn5[j];
				double dDist = el.vecY().dotProduct(sh.ptCen() - ptPipe);
			
				if( dDist > 0 ){
					Body bdPrev = shPrev.realBody();
					Point3d arPtPrev[] = bdPrev.allVertices();
					arPtPrev = lnElY.orderPoints(arPtPrev);
					arPtPipeRight1.append(arPtPrev[arPtPrev.length() - 1]);
					Body bdThis = sh.realBody();
					Point3d arPtThis[] = bdThis.allVertices();
					arPtThis = lnElY.orderPoints(arPtThis);
					arPtPipeRight1.append(arPtThis[arPtThis.length() - 1]);
					
					break;
				}
				shPrev = sh;
			}
		}
		
		arPtPipeRight2.append( ptTubeBottom + el.vecY() * 0.5 * dDiamHoleInSheet/cos(dAng) );
		arPtPipeRight2.append( ptTubeBottom - el.vecY() * 0.5 * dDiamHoleInSheet/cos(dAng) );
		
		bPipeFound = TRUE;
	}
}

if( bPipeFound ){
	//Right
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtPipeRight1);
	arNSide.append(0);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("mantelpijp");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(1);
	nNrOfDimLines++;
}


//--------------------------------------------------------------------------------------------------------------------
//                                                              Sporen
Beam arBmStuiklat[0];
Beam arBmDrukregel[0];
Beam arBmTrimming[0];

int arNBmTypeRafter[] = {_kDakCenterJoist, _kDakLeftEdge, _kDakRightEdge};
Point3d arPtDimRafters[] = {ptMinXMinYBm, ptMaxXMaxYBm};
Point3d arPtRafters[0];
Point3d arPtRaftersCumm[] = {ptMinXMinYBm, ptMaxXMaxYBm};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];

	if( bm.name("beamCode").token(0) == "O-STUIKLAT" )arBmStuiklat.append(bm);
	if( bm.name("beamCode").token(0) == "DRUKREGEL" )arBmDrukregel.append(bm);
	if( bm.name("beamCode").token(0) == "RAVELING" )arBmTrimming.append(bm);
	
	//Check if beam is rafter
	if( arNBmTypeRafter.find(bm.type()) == -1 )continue;
	Point3d arPtBm[] = bm.realBody().allVertices();
	
	Line lnSortY(el.ptOrg(), csEl.vecY());
	Point3d arPtBmY[] = lnSortY.orderPoints(arPtBm);
	if( arPtBmY.length() == 0 )continue;
	arPtRafters.append(arPtBmY[0]);
	arPtRafters.append(arPtBmY[arPtBmY.length() - 1]);
}

//--------------------------------------------------------------------------------------------------------------------
//                                                              Stuiklat
if( arBmStuiklat.length() > 0 ){
	//Right
	Point3d arPtStuiklat[] = {ptMinXMinYBmBack, ptMaxXMaxYBmBack};
	for( int i=0;i<arBmStuiklat.length();i++ ){
		Beam bm = arBmStuiklat[i];
		Body bd(bm.realBody());
		Line lnBmY(bm.ptCen(), el.vecY());
		arPtStuiklat.append(bd.intersectPoints(lnBmY));
	}
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtStuiklat);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("stuiklat");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                              Onderhuid
//Right
Point3d arPtInnerSheetRight[] = {ptMinXMinYBmBack, ptMaxXMaxYBmBack};
for( int i=0;i<arShZn6.length();i++ ){
	Sheet sh = arShZn6[i];
	Point3d arPtSh[] = sh.realBody().allVertices();
	arPtSh = lnElY.orderPoints(arPtSh);
	if( arPtSh.length() == 0 )continue;
	arPtInnerSheetRight.append(arPtSh[0]);
	arPtInnerSheetRight.append(arPtSh[arPtSh.length() - 1]);
}

_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtInnerSheetRight);
arNSide.append(1);
arNDisplayModusMiddle.append(_kDimPar);
arNDisplayModusEnd.append(_kDimNone);
arSTxt.append("onderhuid");
arBSetDeltaOnTop.append(TRUE);
arNTimesExtraOffset.append(0);
nNrOfDimLines++;

//--------------------------------------------------------------------------------------------------------------------
//                                                              Drukregel
if( arBmDrukregel.length() > 0 ){
	//Right
	Point3d arPtDrukregel[] = {ptMinXMinYBmBack, ptMaxXMaxYBmBack};
	for( int i=0;i<arBmDrukregel.length();i++ ){
		Beam bm = arBmDrukregel[i];
		Body bd(bm.realBody());
		Line lnBmY(bm.ptCen(), el.vecY());
		arPtDrukregel.append(bd.intersectPoints(lnBmY));
	}
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtDrukregel);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("drukregel");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                              Mantelpijp
if( bPipeFound ){
	//Right
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtPipeRight2);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("mantelpijp");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                        Inzaging onderhuid
Point3d arPtOpeningInnerSheetRight[] = {ptMinXMinYBmBack, ptMaxXMaxYBmBack};

PlaneProfile ppZn6 = el.profNetto(-1);
PLine arPLineZn6[] = ppZn6.allRings();
int arNRingIsOpening[] = ppZn6.ringIsOpening();
for( int i=0;i<arPLineZn6.length();i++ ){
	if( arNRingIsOpening[i] ){
		PLine pLineZn6 = arPLineZn6[i];
		
		Point3d arPtPLine[] = pLineZn6.vertexPoints(TRUE);
		arPtPLine = lnElY.orderPoints(arPtPLine);
			
		if( arPtPLine.length() > 0 ){
			arPtOpeningInnerSheetRight.append(arPtPLine[0]);
			arPtOpeningInnerSheetRight.append(arPtPLine[arPtPLine.length() - 1]);
		}
	}
}

if( arPtOpeningInnerSheetRight.length() > 2 ){
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtOpeningInnerSheetRight);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("inzaging onderhuid");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                            Spoorlengte
Point3d arPtRafterLength[] = {ptMinXMinYBm, ptMaxXMaxYBm};
arPtRafters = lnElY.orderPoints(arPtRafters);
if( arPtRafters.length() > 0 ){
	arPtRafterLength.append(arPtRafters[0]);
	arPtRafterLength.append(arPtRafters[arPtRafters.length() - 1]);
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtRafterLength);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("spoorlengte");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}

//--------------------------------------------------------------------------------------------------------------------
//                                                           Raveling
Point3d arPtTrimming[] = {ptMinXMinYBmFront, ptMaxXMaxYBmFront};
if( arPtTrimming.length() > 0 ){
	for( int i=0;i<arBmTrimming.length();i++ ){
		Beam bm = arBmTrimming[i];
		Point3d arPtBm[] = bm.realBody().allVertices();
		
		for( int j=0;j<arPtBm.length();j++ ){
			Point3d pt = arPtBm[j];
			if( abs(csEl.vecZ().dotProduct(pt - el.ptOrg())) < dEps ){
				arPtTrimming.append(pt);
			}
		}
	}
	_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtTrimming);
	arNSide.append(1);
	arNDisplayModusMiddle.append(_kDimPar);
	arNDisplayModusEnd.append(_kDimNone);
	arSTxt.append("raveling");
	arBSetDeltaOnTop.append(TRUE);
	arNTimesExtraOffset.append(0);
	nNrOfDimLines++;
}


//--------------------------------------------------------------------------------------------------------------------
//                                                              Total length
Point3d arPtTotalLength[] = {ptMinXMinY, ptMaxXMaxY};
//Right
_Map.setPoint3dArray("arPtToDim"+nNrOfDimLines, arPtTotalLength);
arNSide.append(1);
arNDisplayModusMiddle.append(_kDimPar);
arNDisplayModusEnd.append(_kDimNone);
arSTxt.append("segmentlengte");
arBSetDeltaOnTop.append(TRUE);
arNTimesExtraOffset.append(0);
nNrOfDimLines++;


double dOffsetTxt = U(100);

double dOffsetLeft = U(150);
double dOffsetRight = U(150);
double dOffsetTop = U(150);
double dOffsetBottom = U(150);

double dBetweenLinesLeft = U(150);
double dBetweenLinesRight = U(150);
double dBetweenLinesTop = U(150);
double dBetweenLinesBottom = U(150);

if( nLog == 1 ) reportNotice("\nDraw dimlines"); 
int nIndex =0;
while( _Map.hasPoint3dArray("arPtToDim"+nIndex) ){
	//Dim points
	Point3d arPtToDim[] = _Map.getPoint3dArray("arPtToDim"+nIndex);
	
	//Parameters for dim
	Point3d ptDim;
	Vector3d vxDim;
	Vector3d vyDim;
	Point3d ptTxt;
	int nFlagX = 1;
	
	//Parameters for dimLine
	int nDisplayModusMiddle = arNDisplayModusMiddle[nIndex];
	int nDisplayModusEnd = arNDisplayModusEnd[nIndex];
	int bSetDeltaOnTop = arBSetDeltaOnTop[nIndex];
	int nTimesExtraOffset = arNTimesExtraOffset[nIndex];
	
	int nSide = arNSide[nIndex];
	if( nSide == 0 ){//Left
		dOffsetLeft = dOffsetLeft + nTimesExtraOffset * dBetweenLinesLeft;
		ptDim = ptMinXMinY - vx * dOffsetLeft;
		ptTxt = ptMinXMaxY - vx * dOffsetLeft + vy * dOffsetTxt;
		dOffsetLeft = dOffsetLeft + dBetweenLinesLeft;
		vxDim = vy;
		vyDim = -vx;
		nFlagX = 1;
	}
	if( nSide == 1 ){//Right
		dOffsetRight = dOffsetRight + nTimesExtraOffset * dBetweenLinesRight;
		ptDim = ptMaxXMinY + vx * dOffsetRight;
		ptTxt = ptMaxXMaxY + vx * dOffsetRight + vy * dOffsetTxt;
		dOffsetRight = dOffsetRight + dBetweenLinesRight;
		vxDim = vy;
		vyDim = -vx;
		nFlagX = 1;
	}
	if( nSide == 2 ){//Top
		dOffsetTop = dOffsetTop + nTimesExtraOffset * dBetweenLinesTop;
		ptDim = ptMinXMaxY + vy * dOffsetTop;
		ptTxt = ptMaxXMaxY + vy * dOffsetTop + vx * dOffsetTxt;
		dOffsetTop = dOffsetTop + dBetweenLinesTop;
		vxDim = vx;
		vyDim = vy;		
		nFlagX = 1;
	}
	if( nSide == 3 ){//Bottom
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
	String sTxt = arSTxt[nIndex];
	ptTxt.transformBy(ms2ps);
	Vector3d vxTxt = vxDim;
	vxTxt.transformBy(ms2ps);
	Vector3d vyTxt = vyDim;
	vyTxt.transformBy(ms2ps);
	dp.draw(sTxt, ptTxt, vxTxt, vyTxt, nFlagX, 0);

	nIndex++;
}

_Map = Map();
if( nLog == 1 ) reportNotice("\n------------------------------------------------------------------------------------------------------"+scriptName()); 
#End
#BeginThumbnail


#End
