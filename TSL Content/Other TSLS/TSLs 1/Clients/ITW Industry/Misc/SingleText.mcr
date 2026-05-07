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
Unit(1,"mm"); // script uses mm

PropString strText(0,"Test",T("Text"));
PropDouble dTextHeigth(0,U(100),T("TextHeigth"));

if (_bOnInsert) {
	_Element.append(getElement(T("Select Element")));
	Element el= _Element[0]; 
	CoordSys csEl=el.coordSys();
	
  	_Pt0 = getPoint("\n"+T("InsertPoint")); // select inset point
 	//align Pt0 to element
	_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());
	
	PrPoint ssP2("\n"+T("Select direction"),_Pt0 ); 
	if (ssP2.go()==_kOk) { // do the actual query
 		Point3d ptDir =  ssP2.value();
 		_PtG.append( ptDir); 
		_PtG[0] = _PtG[0]- csEl.vecZ() * csEl.vecZ().dotProduct(_PtG[0]- csEl.ptOrg());
	}
	
  	return;
}

// check if element is present
if (_Element.length()==0) {
	eraseInstance(); // delete with the element
	return;
}

Element el= _Element[0]; 
CoordSys csEl=el.coordSys();

// check if second grippoint is present
if (_PtG.length()==0) {
	_PtG.append(_Pt0 + U(200)*csEl.vecX() );
}

// make sure _Pt0 and PtG0 stay in the plane of the element
_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());
_PtG[0] = _PtG[0]- csEl.vecZ() * csEl.vecZ().dotProduct(_PtG[0]- csEl.ptOrg());

// check if both grippoints coincide
if (Vector3d(_PtG[0]-_Pt0).length()<U(1)) {
	_PtG[0] = _Pt0 + U(200)*csEl.vecX();
}

// calculate the textDir
Vector3d vecDir = _PtG[0] - _Pt0; vecDir.normalize();
Vector3d vecNorm =  csEl.vecZ(); vecNorm.normalize();
Vector3d vecUp = vecNorm.crossProduct(vecDir); vecUp.normalize();


// assign to element group
assignToElementGroup(el,TRUE,1,'i');

Display dp(3);
dp.textHeight(dTextHeigth);
dp.draw(strText, _Pt0, vecDir, vecUp,0,0);



#End
#BeginThumbnail






#End
