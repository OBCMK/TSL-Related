#Version 8
#BeginDescription
KR: 1-6-2004 (requires 2004.6): Draw in model space a text on the element that looks like: "Exterior 140x40mm - 2560mm".
KR: 2-6-2004 Changed the information from length of the element to the height of the element. The height is defined as the maximum dimension in the
vecY direction ot the plEnvelope at Zone0.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit DuPerMm(1,"mm");

PropString pDimStyle(0,_DimStyles,"Dimension style");

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("\nSelect location");  
  return;
}

// check execute conditions
if (_Element.length()==0) return;
ElementWall el = (ElementWall)_Element[0];
if (!el.bIsValid()) return;

//Set the origin point to the center of the element
if (el.vecX().dotProduct(_Pt0-el.ptOrg())<0.1)
	_Pt0=el.ptArrow();

CoordSys cs = el.zone(-5).coordSys(_Pt0);
_Pt0 = cs.ptOrg(); // set _Pt0 to XY plane

// add the script entity to the element group itself
assignToElementGroup(el,TRUE,5,'I');

String strDef = el.definition();

double dBHmm = el.dBeamHeight() / DuPerMm;
double dBWmm = el.dBeamWidth() / DuPerMm;
strDef = strDef ;

// determine the height of the element
// for that, use the PLine plEnvelope(); 
PlaneProfile ppEnv(el.plEnvelope());
Vector3d vecDir = el.vecY();
LineSeg ls = ppEnv.extentInDir(vecDir);
double dHght = abs(vecDir.dotProduct(ls.ptStart()-ls.ptEnd()));
dHght = dHght / DuPerMm;
strDef = strDef + "" + "-" + "" + dHght +"mm";

// reportNotice("\n"+strDef);

Display dp(-1); // use default color
dp.dimStyle(pDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
dp.draw(strDef,_Pt0,- cs.vecX(), cs.vecZ(),0,3);












#End
#BeginThumbnail





#End
