#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone(0, arNZone, T("Zone"),5);

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select") + " " +T("a")+" "+ T("viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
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
CoordSys csEl = el.coordSys();

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(-1);
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

Sheet arSh[] = el.sheet();

for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() != nZone )continue;
	
	String sNr = sh.posnum();
	Point3d ptText = sh.ptCen();
	ptText.transformBy(ms2ps);
	
	dp.draw( sNr, ptText, _XW, _YW, 0, 0 );
}




#End
#BeginThumbnail

#End
