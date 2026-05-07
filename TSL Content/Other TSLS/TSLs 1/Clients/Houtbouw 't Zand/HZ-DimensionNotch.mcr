#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.01.2009  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a dimension line for lifting ropes. The dimension lines are aligned with the orientation of the beam where the lifting rope is attached to.
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <property name="Dimension style" Lang=en>
/// Defines the dimension style which is used for the dimension line
/// </ property >

/// <property name="Offset dimensionline" Lang=en>
/// Offset used for the position of the dimension line
/// </ property >

/// <property name="Offset text" Lang=en>
/// Offset used for the position of the describing text of the dimension line
/// </ property >

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   13.01.2009
/// Version 1.1   as@hsb-cad.com <mailto:as@hsb-cad.com>   13.01.2009
/// Reference is on top of rafters.


//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropDouble dOffsetDimLine(0, U(300), T("|Offset dimensionline|"));
PropDouble dOffsetText(1, U(100), T("|Offset text|"));

double dRange = U(1500);

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	showDialog();
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Viewport
Viewport vp = _Viewport[0];
//Element in viewport
Element el = vp.element();
if( !el.bIsValid() )return;

//CoordSys
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Vector3d vxPs = _XW;vxPs.vis(vp.ptCenPS(), 1);
Vector3d vyPs = _YW;vyPs.vis(vp.ptCenPS(), 3);
Vector3d vxMs = vxPs; vxMs.transformBy(ps2ms); vxMs.normalize();vxMs.vis(el.ptOrg(),1);
Vector3d vyMs = vyPs; vyMs.transformBy(ps2ms); vyMs.normalize();vyMs.vis(el.ptOrg(),3);

//Display
Display dpDim(-1);
dpDim.dimStyle(sDimStyle, ps2ms.scale());

//Beams
Beam arBm[] = el.beam();

//Point at back of element
Point3d ptElBack = el.ptOrg() - vzEl * el.zone(0).dH();

//Plane at back of element
Plane pnElZBack(ptElBack, vzEl);

//Find rafers and the contactFace at the back of the element
int arNBmTypeRafter[] = {
	_kDakCenterJoist
};
Beam arBmRafter[0];
Point3d arPtRafter[0];
PlaneProfile ppRafterAtBackOfElement(CoordSys(ptElBack, vxEl, vyEl, vzEl));
for( int i=0;i<arBm.length();i++ ){
	Beam bm  = arBm[i];
	if( arNBmTypeRafter.find(bm.type()) != -1 ){
		arBmRafter.append(bm);
		
		//Find contact face in plane
		Body bdBm = bm.realBody();
		arPtRafter.append(bdBm.allVertices());
		bdBm.vis(2);
		int bProfilesUnioned = ppRafterAtBackOfElement.unionWith(bdBm.extractContactFaceInPlane(pnElZBack, U(5)));
	}
}

//Visualize the profile
ppRafterAtBackOfElement.vis();

//Get points from planeprofile describing the back of the rafters
PLine arPlRafterAtBackOfElement[] = ppRafterAtBackOfElement.allRings();
Point3d arPtRafterAtBackOfElement[0];
for( int i=0;i<arPlRafterAtBackOfElement.length();i++ ){
	PLine plRafterAtBackOfElement = arPlRafterAtBackOfElement[i];
	arPtRafterAtBackOfElement.append(plRafterAtBackOfElement.vertexPoints(TRUE));
}

//Project & order points
Line lnElY(el.ptOrg() - vzEl * el.zone(0).dH(), vyEl);
Point3d arPtRafterAtBackOfElementY[] = lnElY.projectPoints(arPtRafterAtBackOfElement);
arPtRafterAtBackOfElementY = lnElY.orderPoints(arPtRafterAtBackOfElementY, U(1));
Point3d arPtRafterY[] = lnElY.projectPoints(arPtRafter);
arPtRafterY = lnElY.orderPoints(arPtRafter);
if( arPtRafterY.length() == 0 ){
	eraseInstance();
	return;
}

//Points to dimension
Point3d ptElOrg = arPtRafterY[0];
Point3d ptElTop = arPtRafterY[arPtRafter.length() - 1];
Point3d arPtDim[] = {
	ptElTop
};
for( int i=0;i<arPtRafterAtBackOfElementY.length();i++ ){
	Point3d pt = arPtRafterAtBackOfElementY[i];
	
	if( vyEl.dotProduct(pt - ptElOrg) < dRange ){
		arPtDim.append(pt);
	}
}

//Create dimline
DimLine dimLine(ptElOrg + vxMs * dOffsetDimLine, vyMs, -vxMs);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dim.setReadDirection(-vxPs + vyPs);
dpDim.draw(dim);

String sText = "Keep";
Point3d ptText = ptElOrg + vxMs * dOffsetDimLine - vyMs * dOffsetText;
ptText.transformBy(ms2ps);
dpDim.draw(sText, ptText, vyPs, -vxPs, -1, 0);


#End
#BeginThumbnail


#End
