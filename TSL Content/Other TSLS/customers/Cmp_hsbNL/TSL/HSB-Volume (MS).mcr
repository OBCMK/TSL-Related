#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.04.2010  -  version 1.01



























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords BOM, labels in paperspace
#BeginContents
/// <summary Lang=en>
/// This tsl shows the volume of beams in an element or in a complete floorgroup
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="06.04.2010"></version>

/// <history>
/// 1.00 - 06.04.2010 - 	Pilot version
/// 1.01 - 06.04.2010 - 	Update group selection
/// </hsitory>


Unit (1,"mm");//script uses mm

//Properties
//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

if( _bOnInsert ){
	int bFloorGroupIsCurrent = FALSE;
	Group grpFloor = Group();
	if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
		bFloorGroupIsCurrent = TRUE;
		grpFloor =_kCurrentGroup;
		_Map.setString("FloorGroup", grpFloor);
	}
	if( !bFloorGroupIsCurrent ){
		reportWarning("\nSet floorgroup current!");
		eraseInstance();
		return;
	}
	
	_Pt0 = getPoint(T("|Select a point|"));

	showDialog("_Default");
	return;
}

Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	grpFloor = Group(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
	
	_Map.removeAt("FloorGroup", TRUE);
}
else{
	Group arGrp[] = _ThisInst.groups();
	for( int i=0;i<arGrp.length();i++ ){
		grpFloor = arGrp[0];
		break;
	}
}

double dTotalVolume = 0;

//Go over elements
//Make this tsl 'The one and only!'
Entity arEnt[] = grpFloor.collectEntities(TRUE, Element(), _kModelSpace);
for( int i=0;i<arEnt.length();i++ ){
	Element el = (Element)arEnt[i];
	if( !el.bIsValid() )continue;

	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		double dBmVolume = bm.envelopeBody(true, true).volume();
		dTotalVolume += dBmVolume;
	}
}

dTotalVolume /= 1000000000;
String sVolume;
sVolume.formatUnit(dTotalVolume, 2, 2);

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw(sVolume + " m3", _Pt0, _XW, _YW, 1, 1);





#End
#BeginThumbnail






#End
