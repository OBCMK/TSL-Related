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

PropDouble dBetweenModules(0,U(100),T("Distance between modules"));

String arSSide[] = {T("Bottom"), T("Top")};
int arNSide[] = {-1,1};
PropString sSide(0,arSSide,T("Start dimensioning"),1);
int nSide = arNSide[arSSide.find(sSide,1)];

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

Point3d ptReference = el.ptOrg() + el.vecY() * dSide;

double dStartModule = -(nNrOfModules + 1)/2;
for( int i=0;i<arBmBaseModule.length();i++ ){
	Beam bmBase = arBmBaseModule[i];
	String sModule = arSModule[i];

	Plane pnBmBase(bmBase.ptCen() - el.vecX() * .5 * bmBase.dD(el.vecX()), el.vecX());
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( bm.module() == sModule ){
			Point3d arPtDim[0];
			if( bm.vecX().isParallelTo(el.vecY()) ){
				Point3d ptDimMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptDimMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				arPtDim.append(ptDimMin);
				arPtDim.append(ptDimMax);
			}
			else{
				Line lnBm(bm.ptCen(), bm.vecX());
				Point3d ptDim = lnBm.intersect(pnBmBase,0);
				arPtDim.append(ptDim);
			}
			Body bdBm = bm.realBody();
			bdBm.transformBy(-vx * (dStartModule + i) * dBetweenModules);
			bdBm.transformBy(ms2ps);
			dp.color(bm.color());
			dp.draw(bdBm);
			
			for( int k=0;k<arPtDim.length();k++ ){
				Point3d pt = arPtDim[k];
				double dHeight = abs(el.vecY().dotProduct(pt-ptReference));
				String sHeight;
				sHeight.formatUnit(dHeight,2,0);
				
				pt.transformBy(-vx * (dStartModule + i) * dBetweenModules);
				pt.transformBy(ms2ps);
				dpTxt.draw(sHeight, pt, _XW, _YW, -1, 0);
			}
		}
	}
}

#End
#BeginThumbnail

#End
