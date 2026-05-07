#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.12.2009  -  version 1.03


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates drilling in the selected logcourses
/// </summary>

/// <insert>
/// Select logcourses and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.03" date="07.12.2009"></version>

/// <history>
/// 1.00 - 04.11.2009 - 	Pilot version
/// 1.01 - 23.11.2009 - 	Attach to element; recalc on element constructed
/// 1.02 - 23.11.2009 - 	Remove setSequensNumber
/// 1.03 - 07.12.2009 - 	Use beamheight to find valid logCourseIndexes
/// </hsitory>

double dEps = Unit(.1, "mm");

PropDouble dDiamDrill(0, U(8), T("|Diameter|"));

PropDouble dOffset(1, U(0), T("|Offset from center|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	// select insertion point
	_Pt0 = getPoint(T("|Select position for drill|"));
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more log-courses|"), Beam());
	if (ssE.go()) {
		Element el;
		ElementLog elLog;
		Beam arBm[] = ssE.beamSet();
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			if( i==0 )				
				el = bm.element();
			
			elLog = (ElementLog)el;
			// must be a valid element
			if( !elLog.bIsValid() ){
				reportError(TN("|Beam is not part of a valid element!|"));
				eraseInstance();
				return;
			}
			LogCourse arLogCourse[] = elLog.logCourses();
			
			// beam height
			double dBmHeight = bm.ptCen().Z();
			double dBmH = bm.dH();
			reportNotice("\n**** "+dBmHeight);
			// find the corresponding log-courses
			for( int j=0;j<arLogCourse.length();j++ ){
				double dLCHeight = elLog.dHeightFromCourseNr(j);
				reportNotice("\nIndex: "+j+"\tHeight: "+dLCHeight);
				if( (dBmHeight - dLCHeight) < dBmH ){
					_Map.appendInt("LC-Index", j);
					break;
				}
			}
		}
		_Element.append(elLog);
	}
}

// check number of selected beams
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
ElementLog el = (ElementLog)_Element[0];
// assign to tooling layer
assignToElementGroup(el, TRUE, 0, 'T');

if( _bOnInsert || _bOnElementConstructed ){
	int arNLCIndex[0];
	for( int i=0;i<_Map.length();i++ ){
		if( _Map.keyAt(i) == "LC-Index" && _Map.hasInt(i) )
			arNLCIndex.append(_Map.getInt(i));
	}
	
	LogCourse arLogCourse[] = el.logCourses();
	
	for( int i=0;i<arNLCIndex.length();i++ ){
		int nLCIndex = arNLCIndex[i];
		
		if( nLCIndex < 0 || nLCIndex > (arLogCourse.length() - 1) )
			continue;
		
		LogCourse logCourse = arLogCourse[nLCIndex];
		_Beam.append(logCourse.beam());
	}
}

if( _Beam.length() == 0 ){
	return;
}
// beam used as reference
Beam bmRef = _Beam[0];

// coordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

// plane
Plane pnY(csEl.ptOrg(), vyEl);
Plane pnZ(bmRef.ptCen(), vzEl);

// project _Pt0
_Pt0 = pnY.closestPointTo(_Pt0);
Line lnZ(_Pt0, vzEl);
_Pt0 = lnZ.intersect(pnZ, dOffset);
Line lnDrill(_Pt0, vyEl);

// order beams
Beam arBm[] = vyEl.filterBeamsPerpendicularSort(_Beam);
if( arBm.length() == 0 ){
	eraseInstance();
	return;
}

// find start and end point for drill
Beam bmStart = arBm[0];
Point3d ptStartDrill = bmStart.ptCen() - vyEl * .6 * bmStart.dD(vyEl);
ptStartDrill = lnDrill.closestPointTo(ptStartDrill);

Beam bmEnd = arBm[arBm.length() - 1];
Point3d ptEndDrill = bmEnd.ptCen() + vyEl * .6 * bmEnd.dD(vyEl);
ptEndDrill = lnDrill.closestPointTo(ptEndDrill);

// create drill
Drill drill(ptStartDrill, ptEndDrill, .5 * dDiamDrill);

int nrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBm);

Display dp(1);
PLine plCircle(vyEl);
plCircle.createCircle(ptStartDrill, vyEl, .4 * dDiamDrill);
dp.draw(plCircle);
plCircle.transformBy(ptEndDrill - ptStartDrill);
dp.draw(plCircle);

PLine plLine(ptStartDrill, ptEndDrill);
dp.color(7);
dp.draw(plLine);


#End
#BeginThumbnail


#End
