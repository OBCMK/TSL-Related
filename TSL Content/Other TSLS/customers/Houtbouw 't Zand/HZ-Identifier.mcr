#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
26.04.2010  -  version 1.3




























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.03" date="26.04.2010"></version>

/// <history>
/// 1.00 - 29.12.2009 - 	Pilot version
/// 1.01 - 04.01.2010 - 	Number always has 2 characters
/// 1.02 - 23.02.2010 - 	Add support for elements with odd orientations
/// 1.03 - 26.04.2010 - 	Also add vertical beams if there is only 1 found
/// </hsitory>


double dEps = Unit (0.1,"mm");//script uses mm

double dBlockingLength = U(800);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

// types, codes, ID's, ...  used to identify beams
// eave
int arNBmTypeEave[] = {
	_kDakBackEdge
};
String arSBmCodeEave[0];
String arSHsbIdEave[0];
// ridge
int arNBmTypeRidge[] = {
	_kDakFrontEdge
};
String arSBmCodeRidge[0];
String arSHsbIdRidge[0];
// angled
int arNBmTypeAngled[0];
String arSBmCodeAngled[0];
String arSHsbIdAngled[0];
// opening
int arNBmTypeOpening[0];
String arSBmCodeOpening[] = {
	"RSPO",
	"RDO"
};
String arSHsbIdOpening[0];
// blocking
int arNBmTypeBlocking[0];
String arSBmCodeBlocking[] = {
	"KLO"
};
String arSHsbIdBlocking[0];
// other
int arNBmTypeOther[0];
String arSBmCodeOther[] = {
	"VRO",
	"VRA"
};
String arSHsbIdOther[0];

// apply numnering to the selected elements
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	// coordinate system
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	// beams
	Beam arBm[] = el.beam();
	
	// group beams
	Beam arBmVertical[0];
	Beam arBmEave[0];
	Beam arBmRidge[0];
	Beam arBmAngled[0];
	Beam arBmOpening[0];
	Beam arBmBlocking[0];
	Beam arBmOther[0];
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		// get properties of this beam
		String sBmCode = bm.beamCode().token(0);
		String sHsbId = bm.hsbId();
		int nBmType = bm.type();
		
		// coordinate system
		CoordSys csBm = bm.coordSys();
		Vector3d vxBm = csBm.vecX();
		if( arSBmCodeOpening.find(sBmCode) != -1 || arSHsbIdOpening.find(sHsbId) != -1 || arNBmTypeOpening.find(nBmType) != -1 ){
			arBmOpening.append(bm);
		}
		else if( arSBmCodeEave.find(sBmCode) != -1 || arSHsbIdEave.find(sHsbId) != -1 || arNBmTypeEave.find(nBmType) != -1 ){
			arBmEave.append(bm);
		}
		else if( arSBmCodeRidge.find(sBmCode) != -1 || arSHsbIdRidge.find(sHsbId) != -1 || arNBmTypeRidge.find(nBmType) != -1 ){
			arBmRidge.append(bm);
		}
		else if( arSBmCodeAngled.find(sBmCode) != -1 || arSHsbIdAngled.find(sHsbId) != -1 || arNBmTypeAngled.find(nBmType) != -1 ){
			arBmAngled.append(bm);
		}
		else if( arSBmCodeBlocking.find(sBmCode) != -1 || arSHsbIdBlocking.find(sHsbId) != -1 || arNBmTypeBlocking.find(nBmType) != -1 || bm.solidLength() < dBlockingLength){
			arBmBlocking.append(bm);
		}
		else if( arSBmCodeOther.find(sBmCode) != -1 || arSHsbIdOther.find(sHsbId) != -1 || arNBmTypeOther.find(nBmType) != -1 ){
			arBmOther.append(bm);
		}
		else if( abs(vxBm.dotProduct(vyEl) - 1) < dEps ){
			arBmVertical.append(bm);
		}
		else{
			arBmOther.append(bm);
		}
	}
	// grouping done
	
	// array with beams to number
	Beam arBmToNumber[0];
	
	// check which side has the longest beam, start numbering there...
	Beam arBmVerticalSorted[] = vxEl.filterBeamsPerpendicularSort(arBmVertical);	
	if( arBmVerticalSorted.length() < 1 ){
		reportMessage(TN("|No rafters found in element |" + el.number()));
	}
	else if( arBmVerticalSorted.length() > 1 ){
		Beam  bmFirst = arBmVerticalSorted[0];
		Beam  bmLast = arBmVerticalSorted[arBmVerticalSorted.length() - 1];
		if( bmLast.solidLength() <= bmFirst.solidLength() ){
			for( int i=0;i<arBmVerticalSorted.length();i++){
				Beam bmVerticalSorted = arBmVerticalSorted[i];
				arBmToNumber.append(bmVerticalSorted);
			}
		}
		else{
			for( int i=(arBmVerticalSorted.length() - 1);i>=0;i--){
				Beam bmVerticalSorted = arBmVerticalSorted[i];
				arBmToNumber.append(bmVerticalSorted);
			}
		}
	}
	else{
		arBmToNumber.append(arBmVerticalSorted);
	}
	
	if( arBmVerticalSorted.length() != arBmVertical.length() ){
		for( int i=0;i<arBmVertical.length();i++ ){
			Beam bm = arBmVertical[i];
			if( arBmVerticalSorted.find(bm) == -1 )
				arBmToNumber.append(bm);
		}
	}
	
	// ... add the beams at the eave after the vertical beams. These should be numbered as a second catagory
	Beam arBmEaveSorted[0];
	arBmEaveSorted.append(arBmEave);
	for(int s1=1;s1<arBmEaveSorted.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vyEl.dotProduct(arBmEaveSorted[s11].ptCen() - arBmEaveSorted[s2].ptCen()) < 0 ){
				arBmEaveSorted.swap(s2, s11);
				s11=s2;
			}
		}
	}
	arBmToNumber.append(arBmEaveSorted);
	// ... add the beams at the ridge
	Beam arBmRidgeSorted[0];
	arBmRidgeSorted.append(arBmRidge);
	for(int s1=1;s1<arBmRidgeSorted.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vyEl.dotProduct(arBmRidgeSorted[s11].ptCen() - arBmRidgeSorted[s2].ptCen()) < 0 ){
				arBmRidgeSorted.swap(s2, s11);
				s11=s2;
			}
		}
	}
	arBmToNumber.append(arBmRidgeSorted);
	// ... add the angled beams
	// TODO: Beams needs to be sorted
	arBmToNumber.append(arBmAngled);
	// ... add the beams of the openings
	Beam arBmOpeningSortedY[] = vyEl.filterBeamsPerpendicularSort(arBmOpening);
	arBmToNumber.append(arBmOpeningSortedY);
	Beam arBmOpeningSortedX[] = vxEl.filterBeamsPerpendicularSort(arBmOpening);
	arBmToNumber.append(arBmOpeningSortedX);
	if( arBmOpening.length() != (arBmOpeningSortedX.length() + arBmOpeningSortedY.length()) ){
		for( int i=0;i<arBmOpening.length();i++ ){
			Beam bm = arBmOpening[i];
			if( arBmOpeningSortedX.find(bm) == -1 && arBmOpeningSortedY.find(bm) == -1 )
				arBmToNumber.append(bm);
		}
	}
	// .. add the beams for blocking
	Beam arBmBlockingSortedY[0];
	arBmBlockingSortedY.append(arBmBlocking);
	for(int s1=1;s1<arBmBlockingSortedY.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vyEl.dotProduct(arBmBlockingSortedY[s11].ptCen() - arBmBlockingSortedY[s2].ptCen()) < 0 ){
				arBmBlockingSortedY.swap(s2, s11);
				s11=s2;
			}
		}
	}	
	arBmToNumber.append(arBmBlockingSortedY);
	// ... and at last.. the beams without a catagory
	arBmToNumber.append(arBmOther);
	
	for( int i=0;i<arBmToNumber.length();i++ ){
		Beam bmToNumber = arBmToNumber[i];
		String sNumber = i+1;
		if( sNumber.length() == 1 )
			sNumber = "0" + sNumber;
		bmToNumber.setLabel(sNumber);
	}
}

eraseInstance();
	



#End
#BeginThumbnail





#End
