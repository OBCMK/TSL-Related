#Version 7
#BeginDescription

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
Unit(1,"mm");

PropDouble dDiam(0, U(100), T("Diameter"));


if (_bOnInsert) {
	_Viewport.append(getViewport("Select a viewport")); // select viewport

	_Pt0 = getPoint(T("Select centre of area to magnify"));
	_PtG.append(getPoint(T("Select a point to position magnified area")));
	showDialog();
	return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Element el = vp.element();

if (!el.bIsValid()) return;

Display dp(-1);

PLine plArea(_ZW);
plArea.createCircle(_Pt0, _ZW, .5 * dDiam);
dp.draw(plArea);

plArea.transformBy(ps2ms);
plArea.vis();

Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	bm.realBody().vis();
}

#End
#BeginThumbnail

#End
