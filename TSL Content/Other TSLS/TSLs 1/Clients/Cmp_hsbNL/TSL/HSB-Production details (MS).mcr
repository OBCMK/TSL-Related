#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
31.03.2010  -  version 1.7





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl draws production details in paperspace
/// </summary>

/// <insert>
/// 
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.07" date="31.03.2010"></version>

/// <history>
/// AS - 1.00 - 06.07.2006	- Pilot version
/// AS - 1.01 - 31.10.2006	- Add description under detail name
/// AS - 1.02 - 31.10.2006	- Text always on the outside of the element
/// AS - 1.03 - 31.10.2006	- Add small arrows
/// AS - 1.04 - 08.12.2009	- Change layer from tooling to info
/// AS - 1.05 - 08.12.2009	- Add hide directions
/// AS - 1.06 - 14.01.2010	- Add depth
/// AS - 1.07 - 31.03.2010	- Remove small arrows
/// </history>


double dEps = U(.1, "mm");

PropDouble dSizeDetail(0, U(500), T("Size"));
PropDouble dSectionDepth(1, U(500), T("|Depth|"));

PropString sDetailName(0, "A", T("Detail name"));
PropString sDetailDescription(1, "", T("Detail description"));

PropString sDimStyle(2, _DimStyles, T("Dimension style"));

if( _bOnInsert ){
	Element elSelected = getElement(T("Select an element"));
	_Pt0 = getPoint(T("Select an insertion point"));
		
	PLine plEl = elSelected.plEnvelope();
		
	_Pt0 = plEl.closestPointTo(_Pt0);
	
	Vector3d vThisSection;
	Point3d arPtPLine[] = plEl.vertexPoints(FALSE);
	for( int i=0;i<(arPtPLine.length() - 1);i++ ){
		Point3d ptThis = arPtPLine[i];
		Point3d ptNext = arPtPLine[i+1];
		
		LineSeg lnSegPLine(ptThis, ptNext);
	
		Point3d ptSection = lnSegPLine.closestPointTo(_Pt0);
		double d = (Vector3d(ptSection - _Pt0)).length();
		if( (Vector3d(ptSection - _Pt0)).length() < dEps ){
			vThisSection = ptNext - ptThis;
			vThisSection.normalize();
			
			Vector3d vPerp = elSelected.vecZ().crossProduct(vThisSection);
			PlaneProfile ppEl(plEl);
			if( ppEl.pointInProfile(_Pt0 + vPerp) ){
				vThisSection = -vThisSection;
			}
			_Map.setVector3d("vSection", vThisSection);
			break;
		}
	}

	_Element.append(elSelected);
	
	showDialogOnce("|_Default|");
}

if( _Element.length() == 0 ){eraseInstance(); return;}
Element el = _Element[0];

_Pt0 += el.vecZ() * el.vecZ().dotProduct( (el.ptOrg() - el.vecZ() * .5 * el.zone(0).dH()) - _Pt0 );

Vector3d vSection;
if( _Map.hasVector3d("vSection") ){
	vSection = _Map.getVector3d("vSection");
}
else{
	reportMessage(T("No vector set! TSL is removed!"));
	eraseInstance();
	return;
}
vSection.vis(_Pt0,150);
Vector3d vSectionPerp = el.vecZ().crossProduct(vSection);
if( _bOnInsert ){
	_PtG.append(_Pt0 + vSectionPerp * .5 * dSizeDetail);
	return;
}

if( _PtG.length() == 0 ){
	_PtG.append(_Pt0);
}

Display dp(7);
// hide in section views
dp.addHideDirection(el.vecX());
dp.addHideDirection(-el.vecX());
dp.addHideDirection(el.vecY());
dp.addHideDirection(-el.vecY());

if( _Map.hasPLine("pl") ){
	PLine pl = _Map.getPLine("pl");
	dp.draw(pl);
}
dp.dimStyle(sDimStyle);
dp.draw(sDetailName, _PtG[0], vSectionPerp, vSection, 1, 0, _kDevice);
dp.draw(sDetailDescription, _PtG[0], vSectionPerp, vSection, 1, -2.5, _kDevice);


double dHEl;
for( int i=-5;i<6;i++ ){
	dHEl += el.zone(i).dH();
}

PLine plSection(vSection);
plSection.addVertex(_Pt0 - vSectionPerp * .5 * dSizeDetail - el.vecZ() * dHEl);
plSection.addVertex(_Pt0 + vSectionPerp * .5 * dSizeDetail - el.vecZ() * dHEl);
plSection.addVertex(_Pt0 + vSectionPerp * .5 * dSizeDetail + el.vecZ() * dHEl);
plSection.addVertex(_Pt0 - vSectionPerp * .5 * dSizeDetail + el.vecZ() * dHEl);
plSection.close();
dp.draw(plSection);

//PLine plArrow(el.vecZ());
//plArrow.addVertex(_Pt0);
//plArrow.addVertex(_Pt0 + vSection * dSectionDepth);
//plArrow.addVertex(_Pt0 + (.75 * vSection - .05 * vSectionPerp) * dSectionDepth);
//plArrow.addVertex(_Pt0 + vSection * dSectionDepth);
//plArrow.addVertex(_Pt0 + (.75 * vSection + .05 * vSectionPerp) * dSectionDepth);
//dp.draw(plArrow);
//CoordSys csArrow(_Pt0, vSection, vSectionPerp, el.vecZ());
//csArrow.setToAlignCoordSys(_Pt0, vSection, vSectionPerp, el.vecZ(),_Pt0, .5 * vSection, .5 * vSectionPerp, .5 * el.vecZ());
//plArrow.transformBy(csArrow);
//plArrow.transformBy(vSectionPerp * .25 * dSizeDetail);
//dp.draw(plArrow);
//plArrow.transformBy(-vSectionPerp * .5 * dSizeDetail);
//dp.draw(plArrow);

assignToElementGroup(el, TRUE, 0, 'I');




#End
#BeginThumbnail





#End
