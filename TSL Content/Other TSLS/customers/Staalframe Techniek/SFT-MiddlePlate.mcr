#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
18.06.2010  -  version 1.6




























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
/// Inserts bracing at specified height(s)
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="18.06.2010"></version>

/// <history>
/// AS - 1.00 - 17.05.2010	- Pilot version
/// AS - 1.01 - 19.05.2010	- Add symbol and reference position
/// AS - 1.02 - 19.05.2010	- Split at opening, enable flip
/// AS - 1.03 - 19.05.2010	- Stop at opening beamcode
/// AS - 1.04 - 14.06.2010	- Beamcodes are now also a ;-separated list
/// AS - 1.05 - 17.06.2010	- Calculate beam positions instead of copy and cutting beam
/// AS - 1.06 - 18.06.2010	- Correct position in element z direction
/// </history>

double dEps = U(.1,"mm");

// 0 = default
// 1 = recalc
int executeMode = 0;

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

PropString sPropHeight(0, "500;1200", T("|Heigts|"));
sPropHeight.setDescription(T("|Specify a ; separated list of heights|"));

PropDouble dWidthStud(0, U(0), T("|Width|"));
PropDouble dHeightStud(1, U(0), T("|Height|"));

String arSReferenceSide[] = {T("|Top|"), T("|Centre|"), T("|Bottom|")};
double arDFlag[] = {-1, 0, 1};
PropString sReferenceSide(1, arSReferenceSide, T("|ReferenceSide|"));

PropString sExtrusionProfile(2, ExtrProfile().getAllEntryNames(), T("|Extrusion profile name|"));

int arNFlip[] = {-1, 1};
PropString sFlip(3, arSYesNo, T("|Flip|"),1);

PropString sStretchInProfile(4, arSYesNo, T("|Strecth into profile|"));

PropDouble dGap(2, U(0.5), T("|Gap|"));

PropInt nColor(0, 32, T("|Color|"));
PropString sPropBmCode(5, "M;M2", T("|Beam code|"));
sPropBmCode.setDescription(T("|Specify a ; separated list of beam codes|"));

String arSTrigger[] = {
	T("|Redistribute|")
};
for( int i=0;i<arSTrigger.length();i++ )
	addRecalcTrigger(_kContext, arSTrigger[i] );

// set props from execute key
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if (_kExecuteKey=="")
		showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		String strScriptName = "SFT-MiddlePlate"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		mapTsl.setInt("ExecuteMode",1);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
		
			lstElements[0] = selectedEl;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Map.hasInt("ExecuteMode") ){
	executeMode = _Map.getInt("ExecuteMode");
	_Map.removeAt("ExecuteMode", true);
}

if( _bOnElementConstructed )
	executeMode = 1;

// recalculate
if( _kExecuteKey == arSTrigger[0] )
	executeMode = 1;
	
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Element
Element el = _Element[0];

// assign tsl to element
_ThisInst.assignToElementGroup(el, true, 0, 'Z');	

// resolve properties
String sHeights = sPropHeight + ";";
sHeights.makeUpper();
double arDHeight[0];
int nIndexHeight = 0; 
int sIndexHeight = 0;
while(sIndexHeight < sHeights.length()-1){
	String sTokenH = sHeights.token(nIndexHeight);
	nIndexHeight++;
	if(sTokenH.length()==0){
		sIndexHeight++;
		continue;
	}
	sIndexHeight = sHeights.find(sTokenH,0);

	arDHeight.append(sTokenH.atof());
}

// resolve properties
String sBmCodes = sPropBmCode + ";";
sBmCodes.makeUpper();
String arSBmCode[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBmCodes.length()-1){
	String sTokenBC = sBmCodes.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sBmCodes.find(sTokenBC,0);

	arSBmCode.append(sTokenBC);
}


// set width and height, if value == 0 take default element beamsize
double dWStud = dWidthStud;
if( dWStud == 0 )
	dWStud = el.dBeamHeight();
double dHStud = dHeightStud;
if( dHStud == 0 )
	dHStud = el.dBeamWidth();

// set the flag
double dFlag = arDFlag[arSReferenceSide.find(sReferenceSide,1)];

// flip the profile?
int nFlip = arNFlip[arSYesNo.find(sFlip,1)];

// stretch into profile
int bStretchInProfile = arNYesNo[arSYesNo.find(sStretchInProfile,0)];

// element ucs
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

// create symbol
// display
Display dpSymbol(7);
// points
for( int i=0;i<arDHeight.length();i++ ){
	double dHeight = arDHeight[i];
	String sHeight;
	sHeight.formatUnit(dHeight, 2, 0);
	
	String sBmCode = "MiddlePlate";
	if( arSBmCode.length() > i )
		sBmCode = arSBmCode[i];
	
	Point3d ptSymbol = ptEl - vxEl * dHStud + vyEl * dHeight;
	Point3d ptSymbolStud = ptSymbol + vyEl * .5 * dFlag * dWStud;
	Point3d ptBL = ptSymbolStud - vxEl * .25 * dHStud - vyEl * .25 * dWStud;
	Point3d ptBR = ptBL + vxEl * .5 * dHStud;
	Point3d ptTR = ptBR + vyEl * .5 * dWStud;
	Point3d ptTL = ptBL + vyEl * .5 * dWStud;
	// line segs
	LineSeg lnSeg1(ptBL, ptTR);
	LineSeg lnSeg2(ptTL, ptBR);
	// pline
	PLine plSymbol(vyEl);
	plSymbol.createRectangle(lnSeg1, vxEl, vyEl);
	// draw symbol
	dpSymbol.draw(plSymbol);
	dpSymbol.draw(LineSeg(ptTL, ptTL - .1 * (vyEl * dWStud - vxEl * dHStud)));
	dpSymbol.draw(LineSeg(ptBR, ptBR + .1 * (vyEl * dWStud - vxEl * dHStud)));
	dpSymbol.draw(LineSeg(ptTR, ptTR - .1 * (vyEl * dWStud + vxEl * dHStud)));
	dpSymbol.draw(LineSeg(ptBL, ptBL + .1 * (vyEl * dWStud + vxEl * dHStud)));
	
	LineSeg lnSegArrowRight(ptSymbol + vxEl * .3 * dHStud, ptSymbol + vxEl * .7 * dHStud);
	PLine plArrowHeadRight(vzEl);
	plArrowHeadRight.addVertex(ptSymbol + vxEl * .6 * dHStud - vyEl * .25 * dWStud);
	plArrowHeadRight.addVertex(ptSymbol + vxEl * .7 * dHStud);
	plArrowHeadRight.addVertex(ptSymbol + vxEl * .6 * dHStud + vyEl * .25 * dWStud);
	dpSymbol.draw(lnSegArrowRight);
	dpSymbol.draw(plArrowHeadRight);
	
	dpSymbol.textHeight(.15 * dWStud);
	dpSymbol.draw(dHStud+"x"+dWStud, ptSymbolStud, vxEl, vyEl, 0, 0);
	dpSymbol.draw(sHeight + " mm", ptSymbol + vxEl * dWStud, vxEl, vyEl, 1, 1.5);
	dpSymbol.draw(sBmCode, ptSymbol + vxEl * dWStud, vxEl, vyEl, 1, -1.5);
}

// recalculate
if( _kExecuteKey == arSTrigger[0] ){
	executeMode = 1;
	for( int i=0;i<_Beam.length();i++ ){
		Beam bm = _Beam[i];
		bm.dbErase();
	}
	_Beam.setLength(0);
}

// recalc
if( executeMode == 1 ){
	LineSeg lsEl = el.segmentMinMax();
	Point3d ptElMid = lsEl.ptMid();
	
	PlaneProfile ppElNetto = el.profNetto(0);
	ppElNetto.vis(1);
					
	Opening arOp[] = el.opening();
	Beam arBm[] = el.beam();
	Beam arBmVert[] = vxEl.filterBeamsPerpendicularSort(arBm);
	
	Beam bmRight;
	Beam bmLeft;
	for( int i=0;i<arBmVert.length();i++ ){
		Beam bm = arBmVert[i];
		
		if( i==0 )
			bmLeft = bm;
		
		bmRight = bm;
			
		int nType = bm.type();
		if( nType == _kSFStudLeft )
			bmLeft = bm;
		
		if( nType == _kSFStudRight )
			break;
	}
	if( !(bmLeft.bIsValid() && bmRight.bIsValid()) || bmLeft == bmRight){
		reportNotice(TN("|No valid beams found!|"));
		return;
	}
	
	Beam arBmU[0];
	Beam arBmW[0];
	Beam arBmZ[0];
	for( int i=0;i<arBmVert.length();i++ ){
		Beam bm = arBmVert[i];
		String sBmCode = bm.beamCode().token(0);
		sBmCode.trimLeft();
		sBmCode.trimRight();
		
		if( sBmCode == "U" )
			arBmU.append(bm);
		else if( sBmCode == "W" )
			arBmW.append(bm);
		else if( sBmCode == "Z" )
			arBmZ.append(bm);
	}
	
	for( int i=0;i<arDHeight.length();i++ ){
		double dHeight = arDHeight[i];
		Point3d ptPlate = ptEl + vyEl * dHeight;
		ptPlate += vxEl * vxEl.dotProduct(ptElMid - ptPlate);
		ptPlate.vis();
		
		String sBmCode = "MiddlePlate";
		if( arSBmCode.length() > i )
			sBmCode = arSBmCode[i];
		
		Beam arBmCut[0];
		arBmCut.append(bmLeft);
		arBmCut.append(bmRight);
		arBmCut.append(arBmW);
		arBmCut.append(arBmZ);
		
		if( arBmU.length() > 0 ){
			for( int j=0;j<(arBmU.length() - 1);j+=2 ){
				Beam bmThis = arBmU[j];
				Beam bmNext = arBmU[j+1];
				
				Point3d ptMiddle = (bmThis.ptCen() + bmNext.ptCen())/2;
				ptMiddle +=  vyEl * vyEl.dotProduct(ptPlate - ptMiddle);
				ptMiddle.vis(1);
				
				if( ppElNetto.pointInProfile(ptMiddle) == _kPointInProfile )
					continue;
				
				arBmCut.append(bmThis);
				arBmCut.append(bmNext);
			}
		}
		
		arBmCut = vxEl.filterBeamsPerpendicularSort(arBmCut);
		
		for( int j=0;j<(arBmCut.length() - 1);j+=2 ){
			Beam bmThis = arBmCut[j];
			Beam bmNext = arBmCut[j+1];
			
			Point3d ptNewPlate =  (bmThis.ptCen() + bmNext.ptCen())/2;
			ptNewPlate +=  vyEl * vyEl.dotProduct(ptPlate - ptNewPlate);
			ptNewPlate +=  vzEl * vzEl.dotProduct(ptPlate - ptNewPlate);
			if( ppElNetto.pointInProfile(ptNewPlate) != _kPointInProfile )
				continue;
			
			Beam bmPlate;
			bmPlate.dbCreate(ptNewPlate, vxEl, vyEl * nFlip, vzEl * nFlip, U(1), dWStud, dHStud, 0, nFlip * dFlag, -nFlip);
			bmPlate.setColor(nColor);
			bmPlate.setExtrProfile(sExtrusionProfile);
			bmPlate.assignToElementGroup(el, true, 0, 'Z');	
			bmPlate.setBeamCode(sBmCode);
			bmPlate.setType(_kSupportingCrossBeam);
			bmPlate.setHsbId("1111");
			_Beam.append(bmPlate);
	
			Point3d ptCutLeft = bmThis.ptCen() + vxEl * .5 * bmThis.dD(vxEl);	
			ptCutLeft += vxEl * (dGap - bStretchInProfile * bmThis.dD(vxEl));		
			Cut cutLeft(ptCutLeft, -vxEl);
			bmPlate.addToolStatic(cutLeft, _kStretchOnInsert);
			
			Point3d ptCutRight = bmNext.ptCen() - vxEl * .5 * bmNext.dD(vxEl);	
			ptCutRight -= vxEl * (dGap - bStretchInProfile * bmThis.dD(vxEl));		
			Cut cutRight(ptCutRight, vxEl);
			bmPlate.addToolStatic(cutRight, _kStretchOnInsert);
		}
	}
}

// go to default mode
executeMode = 0;









#End
#BeginThumbnail





#End
