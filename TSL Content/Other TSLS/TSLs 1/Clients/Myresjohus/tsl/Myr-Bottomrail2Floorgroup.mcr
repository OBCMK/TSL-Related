#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.03.2009  -  version 1.01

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
/// This tsl assigns beams with a specific beamCode to the floorgroup
/// </summary>

/// <insert>
/// Select a set of elements and a point
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.01" date="06.03.2009"></version>

/// <history>
/// 1.00 - 09.02.2006 - Pilot version
/// 1.01 - 06.03.2009 - Trim spaces from beamCode
///</history>


PropString sBmCode(0, "SY", T("Beamcode to add to floorgroup"));
PropString sDimStyle(1,_DimStyles, T("DimStyle"));

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	_Pt0 = getPoint(T("Select an insertion point"));
	showDialogOnce("_Default");
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Group grpEl = el.elementGroup();
	Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);
	
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		String sThisBmCode = bm.name("beamcode").token(0);
		sThisBmCode.trimLeft(); sThisBmCode.trimRight();
		if( sThisBmCode == sBmCode )
			grpFloor.addEntity(bm, TRUE);
	}
}

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw( T("Beams with beamcode: ")+sBmCode, _Pt0, _XW, _YW, 1, 1.2, _kDevice );
dp.draw( T("\nare attached to floorgroup."), _Pt0, _XW, _YW, 1, -0.2, _kDevice );

#End
#BeginThumbnail


#End
