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
Unit (1,"mm");

int arNZone[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arNZone,T("Zone"),5);

PropString sDimStyle(0,_DimStyles,T("Dimstyle"));

if( _bOnInsert ){
	_Element.append( getElement(T("Select an element")));
	
	showDialogOnce();
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

Element el = _Element[0];

PlaneProfile ppZn = el.profBrutto(nZone);
double dArea = ppZn.area()/(U(1) * U(1));
//Convert to square meters
dArea = dArea/U(1000000);

String sArea;
sArea.formatUnit(dArea,2,2);

PLine arPl[] = ppZn.allRings();
int nIsOp[] = ppZn.ringIsOpening();

Point3d ptText;
for( int i=0;i<arPl.length();i++ ){
	if( nIsOp[i] )continue;
	
	Body bdEl(arPl[i], el.vecZ());
	ptText = bdEl.ptCen();
}

Display dpArea(-1);
dpArea.dimStyle(sDimStyle);

dpArea.draw("Area: "+sArea+" m2", ptText, el.vecX(), el.vecY(), 0, 0);

assignToElementGroup(el, TRUE, 0, 'I');
#End
#BeginThumbnail

#End
