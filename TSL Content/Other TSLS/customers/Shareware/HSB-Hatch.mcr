#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

//Props
PropString sHatch(0, _HatchPatterns, T("|Hatch Style|"));
PropDouble dHatch(1,  U(5), T("|Hatch Scale|"));
PropInt nColor(0, 1, T("Hatch Color"));

if (_bOnInsert) {
	Viewport vp = getViewport(T("Select a viewport.")); // select viewport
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

//setDependencyOnEntity(el);

CoordSys csEl = el.coordSys();

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

//Define the Hatchs Styles
Hatch hatch(sHatch, dHatch);

Beam bm[]=el.beam();
if (bm.length()<1) return;

PlaneProfile pp(csEl);
Plane pnElZ(el.ptOrg(), vz);
//Put each beam into the corresponding profile acording
for (int i=0; i<bm.length(); i++)
{
	Body bd=bm[i].realBody();
	PlaneProfile ppBm=bd.shadowProfile(pnElZ);
	pp.unionWith(ppBm);
}

pp.shrink(-U(5));
pp.shrink(U(5));

//Put the profile on PS
pp.transformBy(ms2ps);

//display the pp
Display dp(nColor);
dp.draw(pp, hatch);

#End
#BeginThumbnail




#End
