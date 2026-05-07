#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
08.06.2010  -  version 1.04















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a section
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.04" date="08.06.2010"></version>

/// <history>
/// AS - 1.00 - 25.02.2010 	- Pilot version
/// AS - 1.01 - 26.02.2010 	- Draw index
/// AS - 1.02 - 01.03.2010 	- Rename local variable vzSection
/// AS - 1.03 - 01.03.2010 	- TSL needs to be assigned to element because Display::elemZone is used
/// AS - 1.04 - 08.06.2010 	- Store handle to theh viewport inside the _Map
/// </hsitory>

// epsylon value; units used in tsl are mm
double dEps = Unit(.1,"mm");

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropInt nSectionIndex(0, 1, T("|Section index|"));
nSectionIndex.setDescription(
	T("|Define the section which should be visualized in this viewport.|") + 
	T("|The section with index 1 is the section located closest to the lower-left corner.") + 
	T("|NOTE: Only sections parallel to the viewdirection of the viewport are taken!|")
);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	_Viewport.append(getViewport(T("|Select the viewport|")));
		
	if (_kExecuteKey=="")
		showDialog();
		
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

// get the viewport
Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
// store the handle to the linked viewport to the map of this tsl. This is used for the dimenioning tsls to find this section tsl
_Map = Map();
_Map.setString("VPHANDLE", vp.viewData().viewHandle());

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

//Display with auto-scale
Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());
dp.draw(T("|Section index: |") + nSectionIndex, vp.ptCenPS() - _XW * .5 * (vp.widthPS() - dp.textHeightForStyle("ABC", sDimStyle)) - _YW * .5 * vp.heightPS(), _XW, _YW, 1, 2);

Display dpSection(-1);

//Element
Element el = vp.element();
//Coordsys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Vector3d vzSection = _ZW;
vzSection.transformBy(ps2ms);
vzSection.normalize();

// get all the tsls, find the sections and only pick those with a normal parallel to vzMs.
TslInst arTsl[] = el.tslInst();
TslInst arTslSection[0];
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.scriptName() == "HSB-Section" ){
		Vector3d vzSectionTsl =  tsl.coordSys().vecZ();
		if( abs(abs(vzSectionTsl.dotProduct(vzSection)) - 1) < dEps )
			arTslSection.append(tsl);
	}
}
if( arTslSection.length() < nSectionIndex )
	return;
// order sections
for(int s1=1;s1<arTslSection.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vzSection.dotProduct(arTslSection[s11].coordSys().ptOrg() - arTslSection[s2].coordSys().ptOrg()) < 0 ){
			arTslSection.swap(s2, s11);
			s11=s2;
		}
	}
}

// get the section index
TslInst tslSection = arTslSection[nSectionIndex - 1];
Map mapSection = tslSection.map();

if( !(mapSection.hasPLine("Section") && mapSection.hasDouble("Depth") && mapSection.hasDouble("Flag")) ){
	reportWarning(TN("|Section tsl in model space is not valid!|"));
	return;
}

// get the parameters for the section
PLine plSection = mapSection.getPLine("Section");
double dSectionDepth = mapSection.getDouble("Depth");
double dFlag = mapSection.getDouble("Flag");

// section
Body bdSection(plSection, vzSection * dSectionDepth, dFlag);

// draw intersection bodies
GenBeam arGBm[] = el.genBeam();
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	if( gBm.bIsDummy() )
		continue;
	
	Body bdGBm = gBm.realBody();
	
	if( bdGBm.hasIntersection(bdSection) ){
		bdGBm.intersectWith(bdSection);
		dpSection.color(gBm.color());
		dpSection.elemZone(el, gBm.myZoneIndex(), 'I');
		bdGBm.transformBy(ms2ps);
		dpSection.draw(bdGBm);
		
		_Map.appendEntity("GENBEAM", gBm);
	}
}

assignToElementGroup(el, TRUE, 0, 'I');


#End
#BeginThumbnail




#End
