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
double dEps = U(0.01,"mm");

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

PropDouble dOffset(0,U(100),T("Offset to dimline"));

PropDouble dBetweenModules(1,U(300),T("Distance between modules"));

String arSSide[] = {T("Bottom"), T("Top")};
int arNSide[] = {-1,1};
PropString sSide(1,arSSide,T("Start dimensioning"),1);
int nSide = arNSide[arSSide.find(sSide,1)];

String arSDimSideDwang[] = {T("Start"), T("Middle"), T("End")};
int arNDimSideDwang[] = {1,0,-1};
PropString sDimSideDwang(2,arSDimSideDwang,T("Dimension side of dwang"),0);
int nDimSideDwang = arNDimSideDwang[arSDimSideDwang.find(sDimSideDwang,0)];

String arSYesNo[] = {T("Yes"),T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropString sShowDim(3,arSYesNo,T("Show dimensions"));
int bShowDim = arNYesNo[arSYesNo.find(sShowDim,0)];

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	
	showDialogOnce("_Default");
	return;
}

if( _Viewport.length()==0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

Display dp(-1);
dp.dimStyle(sDimStyle);
Display dpTxt(-1);
dpTxt.dimStyle(sDimStyle);

Beam arBm[] = el.beam();

//Sort beams perpendicular to vx. Sort from right to left. Add them to an array
Beam arBmPerpVecXRightToLeft[] = (-vx).filterBeamsPerpendicularSort(arBm);
if( arBmPerpVecXRightToLeft.length() == 0 )return;

String arSModule[0];
Beam arBmBaseModule[0];

//loop over these sorted beams and draw modules out of it.
int nNrOfModules = 0;
int bMinMaxSet = FALSE;
double dMin;
double dMax;
for( int i=0;i<arBmPerpVecXRightToLeft.length();i++ ){
	Beam bmPerpVecXRightToLeft = arBmPerpVecXRightToLeft[i];

	Point3d arPt[] = bmPerpVecXRightToLeft.realBody().allVertices();
	for( int j=0;j<arPt.length();j++ ){
		Point3d pt = arPt[j];
		double dDist=el.vecY().dotProduct(pt-el.ptOrg());
		if( !bMinMaxSet ){
			bMinMaxSet = TRUE;
			dMin = dDist;
			dMax = dDist;
		}
		else{
			if( (dMin-dDist)>dEps ){
				dMin=dDist;
			}
			if( (dDist-dMax)>dEps ){
				dMax=dDist;
			}
		}
	}

	String sModule = bmPerpVecXRightToLeft.module();
	if( arSModule.find(sModule) == -1 ){
		arSModule.append(sModule);
		arBmBaseModule.append(bmPerpVecXRightToLeft);
		nNrOfModules++;
	}
}

double dSide = dMax;
if( nSide == -1 ){
	dSide = dMin;
}

Line lnSortX(el.ptOrg(), el.vecX());

double dStartModule = -(nNrOfModules + 1)/2;
for( int i=0;i<arBmBaseModule.length();i++ ){
	Beam bmBase = arBmBaseModule[i];
	String sModule = arSModule[i];

	Plane pnBmBase(bmBase.ptCen() - el.vecX() * .5 * bmBase.dD(el.vecX()), el.vecX());
	
	Point3d arPtDimH[0];
	double dMaxY;
	double dMinY;
	int bMinMaxYSet = FALSE;
	double dMinX;
	int bMinXSet = FALSE;
	Point3d arPtDim[0];
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( bm.module() == sModule ){
			
			if( bm.vecX().isParallelTo(el.vecY()) ){
				if( abs(el.vecX().dotProduct(bm.ptCen() - bmBase.ptCen())) > dEps ){
					Point3d ptDimMin = bm.ptRef() + bm.vecX() * bm.dLMin();
					Point3d ptDimMax = bm.ptRef() + bm.vecX() * bm.dLMax();
					arPtDim.append(ptDimMin);
					arPtDim.append(ptDimMax);
				}
			}
			else{
				Vector3d vBmY = el.vecZ().crossProduct(bm.vecX());
				if( el.vecY().dotProduct(vBmY) < 0 ){
					vBmY = -vBmY;
				}
				Line lnBm(bm.ptCen() + vBmY * .5 * bm.dD(vBmY) * nDimSideDwang * nSide, bm.vecX());
				Point3d ptDim = lnBm.intersect(pnBmBase,0);
				arPtDim.append(ptDim);
			}
			Body bdBm = bm.realBody();
			bdBm.transformBy(-vx * (dStartModule + i) * dBetweenModules);
			bdBm.transformBy(ms2ps);
			dp.color(bm.color());
			dp.draw(bdBm);
			
			Point3d arPtBm[] = bm.realBody().allVertices();
			arPtBm = lnSortX.orderPoints(arPtBm);
			if( arPtBm.length() == 0 )return;
			
			Point3d ptMinThisBm = arPtBm[0];
			if( el.vecX().dotProduct((bmBase.ptCen()-el.vecX()*.5*bmBase.dD(el.vecX())) - ptMinThisBm) > dEps ){
				arPtDimH.append(ptMinThisBm);
			}
			
			for( int k=0;k<arPtBm.length();k++ ){
				Point3d pt = arPtBm[k];
				
				double dDistY = el.vecY().dotProduct(pt-el.ptOrg());
				if( !bMinMaxYSet ){
					bMinMaxYSet = TRUE;
					dMaxY = dDistY;
					dMinY = dDistY;
				}
				else{
					if( (dDistY-dMaxY)>dEps ){
						dMaxY = dDistY;
					}
					if( (dMinY-dDistY)>dEps ){
						dMinY = dDistY;
					}
				}
				double dDistX = el.vecX().dotProduct(pt-el.ptOrg());
				if( !bMinXSet ){
					bMinXSet = TRUE;
					dMinX = dDistX;
				}
				else{
					if( (dMinX-dDistX)>dEps ){
						dMinX = dDistX;
					}
				}
			}
		}
	}
	
	Point3d ptStartDim = el.ptOrg() + vy * dMaxY;
	if( nSide == -1 ){//bottom
		ptStartDim = el.ptOrg() + vy * dMinY;
	}	
	arPtDim.append(el.ptOrg() + vy * dMinY + vx * vx.dotProduct(bmBase.ptCen() - el.ptOrg()));
	arPtDim.append(el.ptOrg() + vy * dMaxY + vx * vx.dotProduct(bmBase.ptCen() - el.ptOrg()));
	
	if( bShowDim ){
		for( int k=0;k<arPtDim.length();k++ ){
			Point3d pt = arPtDim[k];
			double dHeight = abs(el.vecY().dotProduct(pt-ptStartDim));
			String sHeight;
			sHeight.formatUnit(dHeight,2,0);
				
			pt.transformBy(-vx * (dStartModule + i) * dBetweenModules);
			pt.transformBy(ms2ps);
			dpTxt.draw(sHeight, pt, _XW, _YW, -1, 0);
		}


//		arPtDimH.append(bmBase.ptCen()-el.vecX()*.5*bmBase.dD(el.vecX()));
//		arPtDimH.append(el.ptOrg() + el.vecX() * dMinX);
		Line lnSortDimLine(el.ptOrg() + el.vecY() * (dOffset + dMaxY), -el.vecX());
		Line lnSortDimLineVert(el.ptOrg(), -nSide * el.vecY());
		arPtDimH = lnSortDimLineVert.orderPoints(arPtDimH);
		arPtDimH = lnSortDimLine.orderPoints(arPtDimH);
		Point3d arPtDimHFiltered[0];
		if( arPtDimH.length()==0 )continue;
		Point3d ptPrev = arPtDimH[0];
		arPtDimHFiltered.append(ptPrev);//First point
		for( int j=1;j<arPtDimH.length();j++ ){
			Point3d ptThis = arPtDimH[j];
			if( abs(el.vecX().dotProduct(ptThis - ptPrev)) > dEps ){
				arPtDimHFiltered.append(ptThis);
			}
			
			ptPrev = ptThis;
		}
		arPtDimH.setLength(0);
		arPtDimH.append(arPtDimHFiltered);
			
//		DimLine dimLine(el.ptOrg() + el.vecY() * (dOffset + dMaxY), el.vecX(), el.vecY());
		for( int j=0;j<arPtDimH.length();j++ ){
			Point3d arPtDimHTmp[0];
			arPtDimHTmp.append(bmBase.ptCen()-el.vecX()*.5*bmBase.dD(el.vecX()));
			arPtDimHTmp.append(arPtDimH[j]);
			DimLine dimLine(arPtDimH[j] + el.vecY() * dOffset, el.vecX(), el.vecY());
			Dim dim(dimLine, arPtDimHTmp, "<>","<>",_kDimDelta, _kDimNone);
			dim.transformBy(-vx * (dStartModule + i) * dBetweenModules);
			dim.transformBy(ms2ps);
			dp.draw(dim);
		}
		
		Point3d ptNumber = el.ptOrg() + vy * (dMaxY+2*dOffset) + vx * vx.dotProduct(bmBase.ptCen() - el.ptOrg());
		PLine plCircel(vz);
		plCircel.createCircle(ptNumber, vz, .5*dOffset);
		plCircel.transformBy(-vx * (dStartModule + i) * dBetweenModules);
		plCircel.transformBy(ms2ps);
		dp.draw(plCircel);
		ptNumber.transformBy(-vx * (dStartModule + i) * dBetweenModules);
		ptNumber.transformBy(ms2ps);
		dp.draw(i,ptNumber,_XW, _YW, 0, 0);		
	}
}

#End
#BeginThumbnail

#End
