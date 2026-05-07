#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.03.2009 - version 1.06









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl closes openings in existing sheets
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.05" date="11.02.2009"></version>

/// <history>
/// AS - 1.00 - 22.01.2009 	- Pilot version
/// AS - 1.01 - 22.01.2009 	- Rename from Myr-CloseOpenings to Myr-CloseOpenings & RemoveBeamsInside
///								- And implement removal
/// AS - 1.02 - 09.02.2009 	- Make the beams to remove a property
/// AS - 1.03 - 09.02.2009 	- Als use DakLeft/RightEdge als as beamtypes
/// AS - 1.04 - 10.02.2009 	- Remove beams with center point in opening
/// AS - 1.05 - 11.02.2009 	- Use openingProfile of zone 0 instead of zone 1
/// AS - 1.06 - 06.03.2009 	- Ignore sheeting with material BOARD
/// </history>

PropString sListOfBmCodesToRemove(0, "BK1; BKK1", T("|Beamcodes to remove|"));

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialogOnce();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		_Element.append(ssE.elementSet());
	}
	
	return;
}

//Number of elements
if( _Element.length() == 0 ){
	reportMessage(TN("|No element selected|"));
	eraseInstance();
	return;
}

//Subtract beamCodes from ; separated string
String sBmCode = sListOfBmCodesToRemove + ";";
sBmCode.makeUpper();
String arSBmCodeToRemove[0];
int nIndexBmCode = 0; 
int sIndexBmCode = 0;
while(sIndexBmCode < sBmCode.length()-1){
	String sTokenBC = sBmCode.token(nIndexBmCode);
	nIndexBmCode++;
	if(sTokenBC.length()==0){
		sIndexBmCode++;
		continue;
	}
	sIndexBmCode = sBmCode.find(sTokenBC,0);
	arSBmCodeToRemove.append(sTokenBC);
}

for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];

	//Coordinate system
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();

	//Origin point
	_Pt0 = el.ptOrg();
	
	//Sheets
	Sheet arShZn01[] = el.sheet(1);
	
	PlaneProfile ppOp(csEl);
	
	for( int i=0;i<arShZn01.length();i++ ){
		Sheet sh = arShZn01[i];
		if( sh.material() == "BOARD" )continue;
		
		PLine plSh = sh.plEnvelope();
//		plSh.vis();
		
		PlaneProfile ppZn01 = el.profBrutto(1);
		ppOp = el.profBrutto(0);
		ppOp.vis(3);
		int bSubtracted = ppOp.subtractProfile(el.profNetto(0));
		ppOp.vis(1);

		Sheet shNew;
		shNew.dbCreate(ppZn01, sh.dH(),1);
		shNew.assignToElementGroup(el, TRUE, 1, 'Z');
		shNew.setColor(sh.color());
		shNew.setType(sh.type());
		shNew.setLabel(sh.label());
		shNew.setSubLabel(sh.subLabel());
		shNew.setSubLabel2(sh.subLabel2());
		shNew.setGrade(sh.grade());
		shNew.setInformation(sh.information());
		shNew.setMaterial(sh.material());
		shNew.setBeamCode(sh.beamCode());
		shNew.setName(sh.name());
		shNew.setModule(sh.module());
		shNew.setHsbId(sh.hsbId());
		
		ppZn01.vis();
		
		sh.dbErase();
	}
	
	
	//Remove beams (BK1 & BKK1) inside the opening 
	Beam arBm[] = el.beam();
	Beam arBmToRemove[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		//Check beamcodes
		String sBmCode = bm.name("beamCode").token(0);
		if( arSBmCodeToRemove.find(sBmCode) == -1 ) continue;
		
		if( ppOp.pointInProfile(bm.ptCen()) == _kPointInProfile ){
			bm.dbErase();//setColor(5);
		}
	}
}

eraseInstance();





















#End
#BeginThumbnail







#End
