#Version 7
#BeginDescription
Deze tsl arceert balken van verschilende afmetingen. Om de tsl te plaatsen moet er een viewport geselecteerd worden. Op een aangegeven plek zal de legenda geplaatst worden.

v: 1.0 First release  Date: 23/Nov/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 Add dropdown list for hatch patterns  Date: 27/Nov/2007  Author: Anno Sportel (as@hsb-cad.com)
v: 1.2 Add variable sizes  Date: 11/Dec/2008  Author: Anno Sportel (as@hsb-cad.com)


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
PropString psd01 (0,"01",T("|----------|"));
psd01.setReadOnly(TRUE);
PropDouble dD01(0, U(38), T("|Width 01|"));
PropString psHatch01 (1,_HatchPatterns,T("|Hatch Style 01|"));
PropDouble dHatch01 (1, U(5),T("|Hatch Scale 01|"));
PropInt nColor01(0, 1, T("Hatch Color 01"));

PropString psd02 (2,"02",T("|---------- |"));
psd02.setReadOnly(TRUE);
PropDouble dD02(2, U(44), T("|Width 02|"));
PropString psHatch02 (3,_HatchPatterns,T("|Hatch Style 02|"));
PropDouble dHatch02 (3, U(5),T("|Hatch Scale 02|"));
PropInt nColor02(1, 1, T("Hatch Color 02"));

PropString psd03 (4,"03",T("|----------  |"));
psd03.setReadOnly(TRUE);
PropDouble dD03(4, U(58), T("|Width 03|"));
PropString psHatch03 (5,_HatchPatterns,T("|Hatch Style 03|"));
PropDouble dHatch03 (5, U(5),T("|Hatch Scale 03|"));
PropInt nColor03(2, 1, T("Hatch Color 03"));

PropString psd04 (6,"04",T("|----------   |"));
psd04.setReadOnly(TRUE);
PropDouble dD04(6, U(71), T("|Width 04|"));
PropString psHatch04 (7,_HatchPatterns,T("|Hatch Style 04|"));
PropDouble dHatch04 (7, U(5),T("|Hatch Scale 04|"));
PropInt nColor04(3, 1, T("Hatch Color 04"));

PropString sDimStyle(8, _DimStyles, T("Dimstyle"));
PropInt nColor(4, -1, T("Text Color"));
PropDouble dTextH (8, U(10), T("|Text Height|"));
PropDouble dOffset(9, U(10), T("|Offset|"));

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
Hatch hatch01(psHatch01, dHatch01);
Hatch hatch02(psHatch02, dHatch02);
Hatch hatch03(psHatch03, dHatch03);
Hatch hatch04(psHatch04, dHatch04);

Beam bm[]=el.beam();
if (bm.length()<1) return;

double dWidth=el.dBeamWidth();

Plane pln (el.ptOrg(), vz);
PlaneProfile pp01 (pln);
PlaneProfile pp02 (pln);
PlaneProfile pp03 (pln);
PlaneProfile pp04 (pln);

double dVolumeBm;

//Put each beam into the corresponding profile acording
for (int i=0; i<bm.length(); i++)
{
	Body bd=bm[i].realBody();
	dVolumeBm+=bd.volume();
	PlaneProfile ppBm=bd.shadowProfile(pln);
	ppBm.shrink(U(-5));
	if (abs(bm[i].dW()-dD01)<U(0.5))
	{
		pp01.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-dD02)<U(0.5))
	{
		pp02.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-dD03)<U(0.5))
	{
		pp03.unionWith(ppBm);
	} else 	if (abs(bm[i].dW()-dD04)<U(0.5))
	{
		pp04.unionWith(ppBm);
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
pp01.shrink(U(5));
pp02.shrink(U(5));
pp03.shrink(U(5));
pp04.shrink(U(5));

//Put the profiles on PS
pp01.transformBy(ms2ps);
pp02.transformBy(ms2ps);
pp03.transformBy(ms2ps);
pp04.transformBy(ms2ps);



//PLine to show the description 
PLine plDesc(_ZW);
plDesc.addVertex(_Pt0);
plDesc.addVertex(_Pt0+_XW*U(4));
plDesc.addVertex(_Pt0+_XW*U(4)-_YW*U(12));
plDesc.addVertex(_Pt0-_YW*U(12));
plDesc.close();
plDesc.vis();

PLine pl01 = plDesc;
pp01.joinRing(pl01 , FALSE);

Point3d pt01=_Pt0-_YW*U(12);
Point3d pt02=_Pt0-_YW*U(12)+_XW*U(dOffset);
Point3d pt03=_Pt0-_YW*U(12)+_XW*U(dOffset*2);
Point3d pt04=_Pt0-_YW*U(12)+_XW*U(dOffset*3);

PLine pl02(_ZW);
pl02 = plDesc;
pl02.transformBy (_XW*U(dOffset));
pp02.joinRing(pl02, FALSE);

PLine pl03(_ZW);
pl03 = plDesc;
pl03.transformBy (_XW*U(dOffset*2));
pp03.joinRing(pl03, FALSE);

PLine pl04(_ZW);
pl04 = plDesc;
pl04.transformBy (_XW*U(dOffset*3));
pp04.joinRing(pl04, FALSE);


//display the 4 diferent pp
Display dp01 (nColor01);
dp01.draw(pp01, hatch01);
dp01.draw(pl01);

Display dp02 (nColor02);
dp02.draw(pp02, hatch02);
dp02.draw(pl02);

Display dp03 (nColor03);
dp03.draw(pp03, hatch03);
dp03.draw(pl03);

Display dp04 (nColor04);
dp04.draw(pp04, hatch04);
dp04.draw(pl04);

Display dpText(nColor);
dpText.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
dpText.textHeight(dTextH);

//Display the text close to the description profiles
String sPercent;
sPercent.formatUnit(dPercent, 2, 1);
String sD01;
sD01.formatUnit(dD01, 2, 0);
String sD02;
sD02.formatUnit(dD02, 2, 0);
String sD03;
sD03.formatUnit(dD03, 2, 0);
String sD04;
sD04.formatUnit(dD04, 2, 0);

dpText.draw("Houtpercentage: " + sPercent +" %", _Pt0, _XW, _YW, 1, 4);
dpText.draw("d="+sD01, pt01, _YW, -_XW, 1, 2);
dpText.draw("d="+sD02, pt02, _YW, -_XW, 1, 2);
dpText.draw("d="+sD03, pt03, _YW, -_XW, 1, 2);
dpText.draw("d="+sD04, pt04, _YW, -_XW, 1, 2);

dpText.draw("codering regelwerk", pt01, _XW, _YW, 1, -4);





#End
#BeginThumbnail



#End
