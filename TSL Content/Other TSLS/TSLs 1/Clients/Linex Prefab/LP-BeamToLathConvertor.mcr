#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.03.2009  -  version 1.00







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl converts beams to sheets
/// </summary>

/// <insert>
/// Select elements
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.00" date="13.03.2009"></version>

/// <history>
/// AS - 1.00 - 13.03.2009 	- Pilot version
/// </history>

int arNColorZn[0];
arNColorZn.append(6);
String arSBmCodeZn4[0];
arSBmCodeZn4.append("T");
arSBmCodeZn4.append("TENGEL");
//arSBmCodeZn4.append("<Plaats hier de balkcode voor zone 4>");
//etc...

arNColorZn.append(3);
String arSBmCodeZn5[0];
arSBmCodeZn5.append("P");
arSBmCodeZn5.append("PANLAT");
//arSBmCodeZn5.append("<Plaats hier de balkcode voor zone 5>");
//arSBmCodeZn5.append("<Plaats hier de balkcode voor zone 5>");
//etc...


//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		String sBmCode = bm.name("beamCode").token(0);
		int nZoneIndex = 0;
		int nColor = -1;

		if( arSBmCodeZn4.find(sBmCode) != -1 ){
			nColor = arNColorZn[0];
			nZoneIndex = 4;
		}
		else if( arSBmCodeZn5.find(sBmCode) != -1 ){
			nColor = arNColorZn[1];
			nZoneIndex = 5;
		}
		else{
			continue;
		}
		
		Body bd = bm.realBody();
		Sheet sh;
		
		CoordSys csBm = bm.coordSys();
		Vector3d vxBm = csBm.vecX();
		Vector3d vyBm = csBm.vecY();
		Vector3d vzBm = csBm.vecZ();
		
		Vector3d vSlice = vyBm;
		if( bm.dD(vyBm) > bm.dD(vzBm) ){
			vSlice = vzBm;
		}
		
		PlaneProfile ppBm = bd.getSlice( Plane(bm.ptCen(), vSlice) );
		PLine arPlBm[] = ppBm.allRings();
		int arBRingIsOpening[] = ppBm.ringIsOpening();
		
		double dThickness = bm.dD(vSlice);
		
		CoordSys csSh(bm.ptCen(), vSlice.crossProduct(vxBm), vxBm, vSlice);
		if( nZoneIndex == 5 )
			csSh = CoordSys(bm.ptCen(), vxBm, vSlice.crossProduct(vxBm), vSlice);
		
		for( int j=0;j<arPlBm.length();j++ ){
			int bRingIsOpening = arBRingIsOpening[j];
			if( bRingIsOpening )continue;
			
			PLine plRing = arPlBm[j];
		
			PlaneProfile ppSh(csSh);
			ppSh.joinRing(plRing, _kAdd);
			
			sh.dbCreate( ppSh, dThickness, 0 );
			sh.assignToElementGroup(bm.element(), TRUE, nZoneIndex, 'Z');
			sh.setColor(nColor);
			sh.setBeamCode(bm.beamCode());
			sh.setLabel(bm.label());
			sh.setSubLabel(bm.subLabel());
			sh.setSubLabel2(bm.subLabel2());
			sh.setGrade(bm.grade());
			sh.setInformation(bm.information());
			sh.setModule(bm.module());
			sh.setName(bm.name());
			sh.setMaterial(bm.material());
		}
			
		bm.dbErase();
	}
}	

eraseInstance();







#End
#BeginThumbnail








#End
