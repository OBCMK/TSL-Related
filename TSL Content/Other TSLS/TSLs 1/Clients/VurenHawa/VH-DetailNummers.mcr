#Version 8
#BeginDescription
v: 1.0 Initial version  Date: 13/maart/2008  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 Take part of the detail name  Date: 07.10.2009  Author: Anno Sportel (anno.sportel@itwindustry.nl)
v: 1.2 Take part of the detail name  Date: 13.10.2009  Author: Anno Sportel (anno.sportel@itwindustry.nl)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents

Unit(1,"mm");

PropString strTok(0, "_", T("|Token Character|"));
PropDouble dOffset(0, U(6), T("|Offset|"));
PropDouble dCircleRad(1, U(3), T("|Circle Radius|"));
PropString sDimStyle(1, _DimStyles, T("|Dimension style|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Selecteer een vieport|")));
	
	showDialogOnce("_Default");
	return;
}

if( _Viewport.length()==0 ){
	eraseInstance();
	return;
}
Viewport vp = _Viewport[0];



CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element elInVp = vp.element();
ElementRoof el = (ElementRoof)elInVp;
CoordSys csEl = el.coordSys();

// check if the viewport has hsb data
if (!el.bIsValid()) return;

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//set vectors
Vector3d vxVp = _XW;
Vector3d vyVp = _YW;
Vector3d vzVp = _ZW;

ElemRoofEdge arElRoofEdge[] = el.elemRoofEdges();

Display dp(7);
dp.dimStyle(sDimStyle);

for( int i=0;i<arElRoofEdge.length();i++ ){
	ElemRoofEdge elRoofEdge = arElRoofEdge[i];
	
		
	Point3d ptA = elRoofEdge.ptNode();
	Point3d ptB = elRoofEdge.ptNodeOther();
	
	
	Vector3d vecXText=(ptB -ptA);
	vecXText.transformBy(ms2ps);
	vecXText.normalize();
	
	Point3d ptCenter = .5 * (ptA + ptB);
	ptCenter.transformBy(ms2ps);
	
	Vector3d vecOffset=vecXText.crossProduct(_ZW);
	vecOffset.normalize();
	
	String strConDet=elRoofEdge.constrDetail();
	String strConDetResult=strConDet.token(0);
	if( strConDetResult.left(1) == "\\" )
		strConDetResult=strConDet.token(1);
	strConDetResult=strConDetResult.token(0,strTok);

	ptCenter=ptCenter-vecOffset*dOffset;
	Display dpText(-1);
	dpText.dimStyle(sDimStyle);
	dpText.draw(strConDetResult, ptCenter, _XW,_YW,0,0);
	
	//double dCircleRad=U(10);
	PLine plCircle;
	plCircle.createCircle( ptCenter, _ZW, dCircleRad);
	dp.draw(plCircle);
	
	PLine plLine(_ZW);
	plLine.addVertex(ptCenter+vecXText*(dCircleRad+U(2))-vecOffset*U(5));
	plLine.addVertex(ptCenter+vecXText*(dCircleRad+U(2))+vecOffset*(dOffset+U(5)));
	
	Display dpLine(1);
	dpLine.draw(plLine);
}



#End
#BeginThumbnail





#End
