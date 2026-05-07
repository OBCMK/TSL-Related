#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.04.2010  -  version 1.0


























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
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

/// <version  value="1.0" date="06.04.2010"></version>

/// <history>
/// 1.00 - 06.04.2010 - 	Pilot version
/// </hsitory>


Unit (1,"mm");//script uses mm

//Properties
//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

String arSRange[] = {T("|Selected element|"), T("|Floorgroup|")};
PropString sRange(1, arSRange, T("|Range|"));


if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select the viewport that holds the element.")));
	
	_Pt0 = getPoint(T("|Select a point|"));

	showDialog("_Default");
	return;
}

if(_Viewport.length()==0){eraseInstance();return;}

Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

int nRange = arSRange.find(sRange,0);

Element arEl[0];
//Group info
Group grpElem = vp.element().elementGroup();
Group grpFloor(grpElem.namePart(0), grpElem.namePart(1),"");
if( nRange == 0 ){
	arEl.append(vp.element());
}
else if( nRange == 1 ){
	Group grpElem = vp.element().elementGroup();
	Group grpFloor(grpElem.namePart(0), grpElem.namePart(1),"");
	Entity arEntFloor[] = grpFloor.collectEntities(TRUE, Element(), _kModelSpace);
	for( int i=0;i<arEntFloor.length();i++ ){
		Element el = (Element)arEntFloor[i];
		if( el.bIsValid() ){
			arEl.append(el);
		}
	}
}

double dTotalVolume = 0;

//Go over elements
for( int e=0;e<arEl.length();e++ ){
	Element el = arEl[e];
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
