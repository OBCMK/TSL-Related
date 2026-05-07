#Version 7
#BeginDescription

How to use:
___________
1. Select a viewport


Description:
___________
This tsl marks the beams that are touching each other. These markings are visible in the XY-plane of the element


Revision:
___________
Last modified by: Anno Sportel (as@hsb-cad.com)
Date: 15.09.2008 (v1.5)

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
Unit(1,"mm");

PropDouble dHFactor(0, U(0.5), T("Height in element"));

if (_bOnInsert) {
  
  Viewport vp = getViewport("Select a viewport"); // select viewport
  _Viewport.append(vp);

  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

//Coordsys
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

//Element of viewport
Element el = vp.element();
if (!el.bIsValid()) return;

//All beams of element
Beam arBm [] = el.beam();

//Element information
LineSeg lnSeg = el.segmentMinMax();
double dElementHeight = abs(_ZW.dotProduct(lnSeg.ptEnd() - lnSeg.ptStart()));

//Find points to draw rectangle
Point3d arPtDraw[0];
double arDDraw[0];
int nPrevIndex = -2;
Beam arBmVertical[] = el.vecX().filterBeamsPerpendicularSort(arBm);
for( int i=0;i<(arBmVertical.length() - 1);i++ ){
	Beam bmThis = arBmVertical[i];
	Beam bmNext = arBmVertical[i + 1];
	
	//Ignore beams turned
	if( bmThis.dD(el.vecX()) > bmThis.dD(el.vecZ()) ){
		continue;
	}
	if( bmNext.dD(el.vecX()) > bmNext.dD(el.vecZ()) ){
		i++;
		continue;
	}
	
	//Ignore short beams
	if( bmThis.solidLength() < U(500) ){//(dElementHeight - U(500)) ){
		continue;
	}
	if( bmNext.solidLength() < U(500) ){//(dElementHeight - U(500)) ){
		i++;
		continue;
	}
	
	double dDThis = bmThis.dD(el.vecX());
	double dDNext = bmNext.dD(el.vecX());
	if( el.vecX().dotProduct(bmNext.ptCen() - bmThis.ptCen()) <= (.5 * (dDThis + dDNext) + U(.1)) ){
		if( nPrevIndex < (i-1) ){
			arPtDraw.append(bmThis.ptCen());
			arDDraw.append(dDThis);
		}
		arPtDraw.append(bmNext.ptCen());
		arDDraw.append(dDNext);
		nPrevIndex = i;
	}
}

//project all points to one plane (mid of element)
Plane pnSymbol(lnSeg.ptStart() + _ZW * dElementHeight * dHFactor, _ZW);
arPtDraw = pnSymbol.projectPoints(arPtDraw);

//draw rectangles
Display dp(0);
double dHSymbol = U(35);
double dFlag = .5;
for( int i=0;i<arPtDraw.length();i++ ){
	Point3d ptDraw = arPtDraw[i] + dFlag * el.vecY()*dHSymbol;
	double dDraw = arDDraw[i];
	
	PLine plDisp;
	plDisp.addVertex(ptDraw + el.vecY()*dHSymbol - el.vecX()*.5*dDraw);
	plDisp.addVertex(ptDraw + el.vecY()*dHSymbol + el.vecX()*.5*dDraw);
	plDisp.addVertex(ptDraw - el.vecY()*dHSymbol + el.vecX()*.5*dDraw);
	plDisp.addVertex(ptDraw - el.vecY()*dHSymbol - el.vecX()*.5*dDraw);
	plDisp.close();
			
	PlaneProfile pp(plDisp);
	pp.transformBy(ms2ps);
						
	dp.draw(pp, _kDrawFilled);
	
	dFlag = -dFlag;
}



#End
#BeginThumbnail







#End
