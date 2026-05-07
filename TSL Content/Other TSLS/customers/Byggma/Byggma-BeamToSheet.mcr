#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.04.2009  -  version 1.0







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This converts a beam into a sheet
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Tsl will be erased when the job is done
/// </remark>

/// <version  value="1.00" date="02.04.2009"></version>

/// <history>
/// AS - 1.00 - 02.04.2009 - Pilot version
/// </history>

int arNColorZn[0];

arNColorZn.append(-1);
String arSBmCodeZn0[0];
arSBmCodeZn0.append("BOARD1");
//arSBmCodeZn0.append("<Add beamcode for zone 0>");
//etc...

arNColorZn.append(2);
String arSBmCodeZn1[0];
//arSBmCodeZn1.append("<Add beamcode for zone 1>");
//arSBmCodeZn1.append("<Add beamcode for zone 1>");
//etc...

arNColorZn.append(1);
String arSBmCodeZn2[0];
//arSBmCodeZn2.append("<Add beamcode for zone 2>");
//arSBmCodeZn2.append("<Add beamcode for zone 2>");
//etc...

arNColorZn.append(4);
String arSBmCodeZn3[0];
//arSBmCodeZn3.append("<Add beamcode for zone 3>");
//arSBmCodeZn3.append("<Add beamcode for zone 3>");
//etc...

arNColorZn.append(6);
String arSBmCodeZn4[0];
//arSBmCodeZn4.append("<Add beamcode for zone 4>");
//arSBmCodeZn4.append("<Add beamcode for zone 4>");
//etc...

arNColorZn.append(3);
String arSBmCodeZn5[0];
//arSBmCodeZn5.append("<Add beamcode for zone 5>");
//arSBmCodeZn5.append("<Add beamcode for zone 5>");
//etc...

arNColorZn.append(5);
String arSBmCodeZn6[0];
//arSBmCodeZn6.append("<Add beamcode for zone 6>");
//arSBmCodeZn6.append("<Add beamcode for zone 6>");
//etc...

arNColorZn.append(8);
String arSBmCodeZn7[0];
//arSBmCodeZn7.append("<Add beamcode for zone 7>");
//arSBmCodeZn7.append("<Add beamcode for zone 7>");
//etc...

arNColorZn.append(9);
String arSBmCodeZn8[0];
//arSBmCodeZn8.append("<Add beamcode for zone 8>");
//arSBmCodeZn8.append("<Add beamcode for zone 8>");
//etc...

arNColorZn.append(10);
String arSBmCodeZn9[0];
//arSBmCodeZn9.append("<Add beamcode for zone 9>");
//arSBmCodeZn9.append("<Add beamcode for zone 9>");
//etc...

arNColorZn.append(7);
String arSBmCodeZn10[0];
//arSBmCodeZn10.append("<Add beamcode for zone 10>");
//arSBmCodeZn10.append("<Add beamcode for zone 10>");
//etc...

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("\nSelect one or more elements"),Element());
	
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

		if( arSBmCodeZn0.find(sBmCode) != -1 ){
			nColor = arNColorZn[0];
			nZoneIndex = 0;
		}
		else if( arSBmCodeZn1.find(sBmCode) != -1 ){
			nColor = arNColorZn[0];
			nZoneIndex = 1;
		}
		else if( arSBmCodeZn2.find(sBmCode) != -1 ){
			nColor = arNColorZn[1];
			nZoneIndex = 2;
		}
		else if( arSBmCodeZn3.find(sBmCode) != -1 ){
			nColor = arNColorZn[2];
			nZoneIndex = 3;
		}
		else if( arSBmCodeZn4.find(sBmCode) != -1 ){
			nColor = arNColorZn[3];
			nZoneIndex = 4;
		}
		else if( arSBmCodeZn5.find(sBmCode) != -1 ){
			nColor = arNColorZn[4];
			nZoneIndex = 5;
		}
		else if( arSBmCodeZn6.find(sBmCode) != -1 ){
			nColor = arNColorZn[5];
			nZoneIndex = -1;
		}
		else if( arSBmCodeZn7.find(sBmCode) != -1 ){
			nColor = arNColorZn[6];
			nZoneIndex = -2;
		}
		else if( arSBmCodeZn8.find(sBmCode) != -1 ){
			nColor = arNColorZn[7];
			nZoneIndex = -3;
		}
		else if( arSBmCodeZn9.find(sBmCode) != -1 ){
			nColor = arNColorZn[8];
			nZoneIndex = -4;
		}
		else if( arSBmCodeZn10.find(sBmCode) != -1 ){
			nColor = arNColorZn[9];
			nZoneIndex = -5;
		}
		else{
			continue;
		}
		
		if( nColor == -1 )
			nColor = bm.color();
		
		Body bd = bm.realBody();
		Sheet sh;
		
		PlaneProfile ppBm = bd.getSlice( Plane(bm.ptCen(), bm.vecD(el.vecZ())) );
		double dThickness = bm.dD(bm.vecD(el.vecZ()));
		
		sh.dbCreate( ppBm, dThickness, 0 );
		sh.assignToElementGroup(el,TRUE, nZoneIndex, 'Z');
		sh.setColor(nColor);
		sh.setLabel(bm.label());
		sh.setSubLabel(bm.subLabel());
		sh.setSubLabel2(bm.subLabel2());
		sh.setGrade(bm.grade());
		sh.setInformation(bm.information());
		sh.setModule(bm.module());
		sh.setName(bm.name());
		sh.setMaterial(bm.material());
		
		bm.dbErase();
	}
	
}	

eraseInstance();







#End
#BeginThumbnail








#End
