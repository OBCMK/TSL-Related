#Version 7
#BeginDescription
v: 1.0 first release  Date: 23/Nov/2007  Author: Alberto Jena (aj@hsb-cad.com)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

//Props
PropString psd38 (0,"d=38",T("|----------|"));
psd38.setReadOnly(TRUE);
PropString psHatch38 (1,"NET",T("|Hatch Style 38|"));
PropDouble dHatch38 (0, U(5),T("|Hatch Scale 38|"));
PropInt nColor38(0, 1, T("Hatch Color 38"));

PropString psd44 (2,"d=44",T("|----------|"));
psd44.setReadOnly(TRUE);
PropString psHatch44 (3,"NET",T("|Hatch Style 44|"));
PropDouble dHatch44 (1, U(5),T("|Hatch Scale 44|"));
PropInt nColor44(1, 1, T("Hatch Color 44"));

PropString psd56 (4,"d=56",T("|----------|"));
psd56.setReadOnly(TRUE);
PropString psHatch56 (5,"NET",T("|Hatch Style 56|"));
PropDouble dHatch56 (2, U(5),T("|Hatch Scale 56|"));
PropInt nColor56(2, 1, T("Hatch Color 56"));

PropString psd71 (6,"d=71",T("|----------|"));
psd71.setReadOnly(TRUE);
PropString psHatch71 (7,"NET",T("|Hatch Style 71|"));
PropDouble dHatch71 (3, U(5),T("|Hatch Scale 71|"));
PropInt nColor71(3, 1, T("Hatch Color 71"));

PropString sDimStyle(8, _DimStyles, T("Dimstyle"));
PropInt nColor(4, -1, T("Text Color"));
PropDouble dTextH (4, U(10), T("|Text Height|"));
PropDouble dOffset(5, U(10), T("|Offset|"));

if (_bOnInsert) {
	_Pt0=getPoint("Select a Point");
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
Hatch hatch38(psHatch38, dHatch38);
Hatch hatch44(psHatch44, dHatch44);
Hatch hatch56(psHatch56, dHatch56);
Hatch hatch71(psHatch71, dHatch71);

Beam bm[]=el.beam();
if (bm.length()<1) return;

double dWidth=el.dBeamWidth();

Plane pln (el.ptOrg(), vz);
PlaneProfile pp38 (pln);
PlaneProfile pp44 (pln);
PlaneProfile pp56 (pln);
PlaneProfile pp71 (pln);

double dVolumeBm;

//Put each beam into the corresponding profile acording
for (int i=0; i<bm.length(); i++)
{
	Body bd=bm[i].realBody();
	dVolumeBm+=bd.volume();
	PlaneProfile ppBm=bd.shadowProfile(pln);
	ppBm.shrink(U(-5));
	if (abs(bm[i].dW()-U(38))<U(0.5))
	{
		pp38.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-U(44))<U(0.5))
	{
		pp44.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-U(56))<U(0.5))
	{
		pp56.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-U(71))<U(0.5))
	{
		pp71.unionWith(ppBm);
	}
}

PlaneProfile ppTotal=el.profNetto(0);
PLine plAll[]=ppTotal.allRings();
int nIsOp[]=ppTotal.ringIsOpening();
Body bdTotal (plAll[0], vz*dWidth,0);


for (int i=0; i<nIsOp.length(); i++)
{
	if (nIsOp[i])
	{
		Body bdRemove (plAll[i], vz*(dWidth*3), 0);
		bdTotal.subPart(bdRemove);
	}
}

//bdTotal.vis();
double dVolumeTotal=bdTotal.volume();

double dPercent=(dVolumeBm/dVolumeTotal)*100;

//Reduce de pp to the original size
pp38.shrink(U(5));
pp44.shrink(U(5));
pp56.shrink(U(5));
pp71.shrink(U(5));

//Put the profiles on PS
pp38.transformBy(ms2ps);
pp44.transformBy(ms2ps);
pp56.transformBy(ms2ps);
pp71.transformBy(ms2ps);



//PLine to show the description 
PLine plDesc(_ZW);
plDesc.addVertex(_Pt0);
plDesc.addVertex(_Pt0+_XW*U(4));
plDesc.addVertex(_Pt0+_XW*U(4)-_YW*U(12));
plDesc.addVertex(_Pt0-_YW*U(12));
plDesc.close();
plDesc.vis();

PLine pl38 = plDesc;
pp38.joinRing(pl38 , FALSE);

Point3d pt38=_Pt0-_YW*U(12);
Point3d pt44=_Pt0-_YW*U(12)+_XW*U(dOffset);
Point3d pt56=_Pt0-_YW*U(12)+_XW*U(dOffset*2);
Point3d pt71=_Pt0-_YW*U(12)+_XW*U(dOffset*3);

PLine pl44(_ZW);
pl44 = plDesc;
pl44.transformBy (_XW*U(dOffset));
pp44.joinRing(pl44, FALSE);

PLine pl56(_ZW);
pl56 = plDesc;
pl56.transformBy (_XW*U(dOffset*2));
pp56.joinRing(pl56, FALSE);

PLine pl71(_ZW);
pl71 = plDesc;
pl71.transformBy (_XW*U(dOffset*3));
pp71.joinRing(pl71, FALSE);


//display the 4 diferent pp
Display dp38 (nColor38);
dp38.draw(pp38, hatch38);
dp38.draw(pl38);

Display dp44 (nColor44);
dp44.draw(pp44, hatch44);
dp44.draw(pl44);

Display dp56 (nColor56);
dp56.draw(pp56, hatch56);
dp56.draw(pl56);

Display dp71 (nColor71);
dp71.draw(pp71, hatch71);
dp71.draw(pl71);

Display dpText(nColor);
dpText.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
dpText.textHeight(dTextH);

//Display the text close to the description profiles
dpText.draw("Houtpercentage: " + dPercent +" %", _Pt0, _XW, _YW, 1, 4);
dpText.draw("d=38", pt38, _YW, -_XW, 1, 2);
dpText.draw("d=44", pt44, _YW, -_XW, 1, 2);
dpText.draw("d=56", pt56, _YW, -_XW, 1, 2);
dpText.draw("d=71", pt71, _YW, -_XW, 1, 2);

dpText.draw("codering regelwerk", pt38, _XW, _YW, 1, -4);





#End
#BeginThumbnail



#End
