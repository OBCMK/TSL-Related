#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
22.12.2009  -  version 1.2

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates blocking in slabs. The length of the blocking is the height of the selected beam. 
/// The new blocking is added to the same element as the selected beam.
/// </summary>

/// <insert>
/// Select a beam and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.02" date="22.12.2009"></version>

/// <history>
/// 1.00 - 30.10.2009 - 	Pilot version
/// 1.01 - 03.11.2009 - 	Add label & price-level
/// 1.02 - 22.12.2009 - 	Add beamcode
/// </hsitory>


Unit (1,"mm");//script uses mm

PropDouble dBmLength(0, U(100), T("|Length|"));
dBmLength.setReadOnly(TRUE);

PropDouble dBmWidth(1, U(38), T("|Width|"));
PropDouble dBmHeight(2, U(170), T("|Height|"));

String arSAlignment[] = {
	T("|Bottom-Left|"), T("|Bottom|"), T("|Bottom-Right|"),
	T("|Left|"), T("|Center|"), T("|Right|"),
	T("|Top-Left|"), T("|Top|"), T("|Top-Right|")
};
int arNFlagY[] = {
	1, 0, -1,
	1, 0, -1,
	1, 0, -1
};
int arNFlagZ[] = {
	1, 1, 1,
	0, 0, 0,
	-1, -1, -1
};
PropString sAlignment(0, arSAlignment, T("|Position insertion point|"));

PropString sLabel(1, "", T("|Label|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(2, arSPriceLevel, T("|Price level|"));

PropString sBmCode(3, "", T("|Beam code|"));

int nBmColor = 32;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	Beam bm = getBeam(T("|Select a beam|"));
	// element of beam
	Element el = bm.element();
	if( !el.bIsValid() ){
		reportMessage(T("|Beam is not part of a valid element!|"));
		eraseInstance();
		return;
	}
	// add element
	_Element.append(el);
	
	// set the length
	dBmLength.set(bm.dH());
	
	// showdialog
	if( _kExecuteKey == "" )
		showDialog();
	
	// select insertion point
	_Pt0 = getPoint(T("|Select insertion point|"));
	// project it to center of selected beam
	Plane pnBm(bm.ptCen(), _ZW);
	_Pt0 = pnBm.closestPointTo(_Pt0);
	
	// insert is done
	return;
}

// check selected element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

// resolve properties
int nFlagY = arNFlagY[arSAlignment.find(sAlignment,0)];
int nFlagZ = arNFlagZ[arSAlignment.find(sAlignment,0)];

// plane in world Z
Plane pnZWorld(_Pt0, _ZW);

// element
Element el = _Element[0];
// coordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();

// coordsys of beam
Vector3d vxBm = _ZW;
Vector3d vyBm = vxEl.projectVector(pnZWorld);
vyBm.normalize();
Vector3d vzBm = vyEl.projectVector(pnZWorld);
vzBm.normalize();

Beam bm;
bm.dbCreate(_Pt0, vxBm, vyBm, vzBm, dBmLength, dBmWidth, dBmHeight, 0, nFlagY, nFlagZ);
bm.setColor(nBmColor);
bm.setLabel(sLabel);
bm.setSubLabel(sPriceLevel);
bm.setBeamCode(sBmCode);
bm.assignToElementGroup(el, TRUE, 0, 'Z');

// job's done
eraseInstance();

#End
#BeginThumbnail


#End
