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
int arNTrueFalse[] = {TRUE, FALSE};
String arSYesNo[] = {T("Ja"), T("Nee")};
PropString sAllZones(0, arSYesNo, T("Op alle zones toepassen?"));
int nAllZones = arNTrueFalse[arSYesNo.find(sAllZones,0)];

int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone(0, arNZone,T("Toepassen op zone"),5);

String arSShape[] = {T("Rechthoek"), T("Cirkel")};
int arNShape[] = {0,1};
PropString sShape(1, arSShape, T("Vorm van opening"),1);
int nShape = arNShape[arSShape.find(sShape,1)];

PropDouble dHeight(0, U(110), T("Hoogte"));
PropDouble dWidth(1, U(110), T("Breedte (= Hoogte als Vorm=Cirkel)"));
if( nShape == 1 )dWidth.set(dHeight);

if( _bOnInsert ){
	_Element.append(getElement(T("Selecteer een element")));
	_Pt0 = getPoint(T("Selecteer een punt."));
	
	showDialogOnce();
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

Element el = _Element[0];

assignToElementGroup(el);

Sheet arSh[0];
if( nAllZones ){
	arSh.append(el.sheet());
}
else{
	arSh.append(el.sheet(nZone));
}

_Pt0 = _Pt0 + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - _Pt0);
_PtG.setLength(0);

Point3d p1 = _Pt0 - el.vecX() * 0.5 * dWidth - el.vecY() * 0.5 * dHeight;
Point3d p2 = p1 + el.vecX() * dWidth;
Point3d p3 = p2 + el.vecY() * dHeight;
Point3d p4 = p3 - el.vecX() * dWidth;
	
_PtG.append(p1);
_PtG.append(p2);
_PtG.append(p3);
_PtG.append(p4);

PLine plOp(el.vecZ());
if( nShape == 0 ){
	plOp.addVertex(p1);
	plOp.addVertex(p2);
	plOp.addVertex(p3);
	plOp.addVertex(p4);
	plOp.close();
}
else{
	plOp.createCircle(_Pt0, el.vecZ(), 0.5 * dHeight);
}

Body bdOp(plOp, el.vecZ() * U(5000), 0);
SolidSubtract ssOp( bdOp );

ssOp.addMeToGenBeamsIntersect( arSh );


	
#End
#BeginThumbnail

#End
