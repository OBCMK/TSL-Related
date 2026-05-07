#Version 7
#BeginDescription
KR: 20-7-2004 Cleaned up the mm code from before, now it prints something like "Exterior - 5'33""
KR: 2-6-2004 Changed the information from length of the element to the height of the element. The height is defined as the maximum dimension in the
vecY direction ot the plEnvelope at Zone0.
KR: 1-6-2004 (requires 2004.6): Draw in model space a text on the element that looks like: "Exterior 140x40mm - 2560mm".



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

PropString pDimStyle(0,_DimStyles,"Dimension style");

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("\nSelect location");  
  return;
}

// check execute conditions
if (_Element.length()==0) return;
Element el = _Element[0];
if (!el.bIsValid()) return;

CoordSys cs = el.zone(-5).coordSys(_Pt0);
_Pt0 = cs.ptOrg(); // set _Pt0 to XY plane

// add the script entity to the element group itself
assignToElementGroup(el,TRUE,0,'E');

String strDef = el.definition();

// determine the height of the element
// for that, use the PLine plEnvelope(); 
PlaneProfile ppEnv(el.plEnvelope());
Vector3d vecDir = el.vecY();
LineSeg ls = ppEnv.extentInDir(vecDir);
double dHght = abs(vecDir.dotProduct(ls.ptStart()-ls.ptEnd()));

String strHght;
int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 0; // precision (only used for beam length, others depend on hsb_settings)
//strHght.formatUnit(dHght ,nLunit,nPrec); // take this one or the next line, depending on what you want.
strHght.formatUnit(dHght ,pDimStyle); // this one uses dimstyle settings

strDef = strDef + "-" + strHght ;

// reportNotice("\n"+strDef);

Display dp(-1); // use default color
dp.dimStyle(pDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
dp.draw(strDef,_Pt0,- cs.vecX(), cs.vecZ(),0,4);

assignToElementGroup(el,TRUE,10,'I');














// Automatic recorded v1.1

#End
#BeginThumbnail






#End
