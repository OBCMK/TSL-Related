#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
19.05.2010  -  version 1.03

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a stud.
/// </summary>

/// <insert>
/// Select an element and an insertion point.
/// </insert>

/// <remark Lang=en>
/// Tsl will be erased when the job is done
/// </remark>

/// <version  value="1.03" date="19.05.2010"></version>

/// <history>
/// AS - 1.00 - 27.04.2010 - Pilot version
/// AS - 1.01 - 17.05.2010 - Add option to stretch into a profile
/// AS - 1.02 - 17.05.2010 - Assign to element
/// AS - 1.03 - 19.05.2010 - Use center of stud for intersection calculation
/// </history>

// 0 = default
// 1 = recalc
int executeMode = 0;
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

PropDouble dWidthStud(0, U(0), T("|Width|"));
PropDouble dHeightStud(1, U(0), T("|Height|"));

String arSAlignment[] = {T("|Left|"), T("|Centre|"), T("|Right|")};
double arDFlag[] = {0, .5, 1};
PropString sAlignment(0, arSAlignment, T("|Alignment|"));

PropString sExtrusionProfile(1, ExtrProfile().getAllEntryNames(), T("|Extrusion profile name|"));

int arNFlip[] = {-1, 1};
PropString sFlip(2, arSYesNo, T("|Flip|"),1);

PropString sStretchInProfile(3, arSYesNo, T("|Strecth into profile|"));

PropDouble dGap(2, U(1), T("|Gap|"));

PropInt nColor(0, 32, T("|Color|"));
PropString sBmCode(4, "A", T("|Beam code|"));

String arSTrigger[] = {
	T("|Recalc|")
};
for( int i=0;i<arSTrigger.length();i++ )
	addRecalcTrigger(_kContext, arSTrigger[i] );

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select an insertion point|"));
	
	if (_kExecuteKey=="")
		showDialog();
	
	_Map.setInt("ExecuteMode",1);
	return;
}

if( _Map.hasInt("ExecuteMode") ){
	executeMode = _Map.getInt("ExecuteMode");
	_Map.removeAt("ExecuteMode", true);
}

if( _bOnElementConstructed )
	executeMode = 1;

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Selected element
Element el = _Element[0];

// assign tsl to element
_ThisInst.assignToElementGroup(el, true, 0, 'Z');	

// set width and height, if value == 0 take default element beamsize
double dWStud = dWidthStud;
if( dWStud == 0 )
	dWStud = el.dBeamHeight();
double dHStud = dHeightStud;
if( dHStud == 0 )
	dHStud = el.dBeamWidth();

// set the flag
double dFlag = arDFlag[arSAlignment.find(sAlignment,1)];

// flip the profile?
int nFlip = arNFlip[arSYesNo.find(sFlip,1)];

// stretch into profile
int bStretchInProfile = arNYesNo[arSYesNo.find(sStretchInProfile,0)];

//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Line through ptEl in vxEl direction
Line lnElX(ptEl, vxEl);

//Project _Pt0 onto this line
_Pt0 = lnElX.closestPointTo(_Pt0);
Point3d ptStud = _Pt0 + vxEl * dFlag * dWStud;

// create symbol
// display
Display dpSymbol(7);
// points
Point3d ptBL = ptStud - vxEl * .25 * dWStud - vzEl * .25 * dHStud;
Point3d ptBR = ptBL + vxEl * .5 * dWStud;
Point3d ptTR = ptBR - vzEl * .5 * dHStud;
Point3d ptTL = ptBL - vzEl * .5 * dHStud;
// line segs
LineSeg lnSeg1(ptBL, ptTR);
LineSeg lnSeg2(ptTL, ptBR);
// pline
PLine plSymbol(vyEl);
plSymbol.createRectangle(lnSeg1, vxEl, -vzEl);
// draw symbol
dpSymbol.draw(plSymbol);
dpSymbol.draw(LineSeg(ptTL, ptTL + .1 * (vxEl * dWStud + vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptBR, ptBR - .1 * (vxEl * dWStud + vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptTR, ptTR - .1 * (vxEl * dWStud - vzEl * dHStud)));
dpSymbol.draw(LineSeg(ptBL, ptBL + .1 * (vxEl * dWStud - vzEl * dHStud)));
dpSymbol.textHeight(.15 * dWStud);
dpSymbol.draw(dHStud+"x"+dWStud, ptStud - vzEl * .5 * dHStud, -vzEl, -vxEl, 0, 0);

// recalculate
if( _kExecuteKey == arSTrigger[0] ){
	executeMode = 1;
	for( int i=0;i<_Beam.length();i++ ){
		Beam bm = _Beam[i];
		bm.dbErase();
	}
	_Beam.setLength(0);
}

// recalc
if( executeMode == 1 ){
	ptStud += vyEl * U(200);
	Beam bmStud;
	bmStud.dbCreate(ptStud, vyEl, -vxEl * nFlip, vzEl * nFlip, U(1), dWStud, dHStud, 0, 0, -nFlip);
	bmStud.setColor(nColor);
	bmStud.setExtrProfile(sExtrusionProfile);
	bmStud.assignToElementGroup(el, true, 0, 'Z');	
	bmStud.setBeamCode(sBmCode);
	bmStud.setType(_kStud);
	bmStud.setHsbId("114");
	
	int arNBmType[] = {
		_kSFTopPlate,
		_kSFBottomPlate,
		_kSFAngledTPLeft,
		_kSFAngledTPRight
	};
	Beam arBmPlates[0];
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arNBmType.find(bm.type()) != -1 )
			arBmPlates.append(bm);
	}
	
	Beam arBmTop[] = Beam().filterBeamsHalfLineIntersectSort(arBmPlates, bmStud.ptCen(), vyEl);
	if( arBmTop.length() > 0 ){
		Beam bmTop = arBmTop[0];
		Line ln(bmStud.ptCen(), vyEl);
		Point3d arPtCut[] = bmTop.envelopeBody(bStretchInProfile, true).intersectPoints(ln);
		if( arPtCut.length() > 0 ){
			Point3d ptCut = arPtCut[0] - vyEl * dGap;
			Cut cut(ptCut, vyEl);
			bmStud.addToolStatic(cut, _kStretchOnInsert);			
		}
		
//		bmStud.stretchStaticTo(bmTop, true);
	}
	Beam arBmBottom[] = Beam().filterBeamsHalfLineIntersectSort(arBmPlates, bmStud.ptCen(), -vyEl);
	if( arBmBottom.length() > 0 ){
		Beam bmBottom = arBmBottom[0];
		Line ln(bmStud.ptCen(), -vyEl);
		Point3d arPtCut[] = bmBottom.envelopeBody(bStretchInProfile, true).intersectPoints(ln);
		if( arPtCut.length() > 0 ){
			Point3d ptCut = arPtCut[0] + vyEl * dGap;
			Cut cut(ptCut, -vyEl);
			bmStud.addToolStatic(cut, _kStretchOnInsert);			
		}
		
//		bmStud.stretchStaticTo(bmBottom, true);
	}
	
	_Beam.append(bmStud);
}

executeMode = 0;





#End
#BeginThumbnail




#End
