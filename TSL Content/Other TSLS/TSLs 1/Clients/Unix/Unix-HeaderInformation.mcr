#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.06.2010  -  version 1.3



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl adds header information to each opening, it reads from the detcode.dat in the stickframefolder
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.03" date="02.06.2010"></version>

/// <history>
/// AS - 1.00 - 14.04.2010 	- Pilot version
/// AS - 1.01 - 16.04.2010 	- Update calculation of ptOpCen
/// AS - 1.02 - 01.06.2010 	- Output the translated detailtext
/// AS - 1.03 - 02.06.2010 	- Use OpeningSF::descrPlate instead of elemtext
/// </history>

double dEps = Unit(0.01, "mm");

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

PropDouble dTxtHeightName(0, U(100), T("|Font size name|"));
PropString sDisplayHeaderName(0, arSYesNo, T("|Display header name|"));

PropDouble dTxtHeightHeight(1, U(50), T("|Font size height|"));
PropString sDisplayHeaderHeight(1, arSYesNo, T("|Display header height|"));

PropString sOnlyDisplayInFrontView(2, arSYesNo, T("|Only display in front view|"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	PrEntity ssE("\nSelect a set of elements",Element());
	Element arSelectedEl[0];
	if(ssE.go()){
		arSelectedEl.append(ssE.elementSet());
	}
	
	String strScriptName = "Unix-HeaderInformation"; // name of the script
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
	setCatalogFromPropValues("MasterToSatellite");
	
	for( int e=0;e<arSelectedEl.length();e++ ){
		Element el = arSelectedEl[e];
		lstElements[0] = el;
		
		// remove existing tsls attached to this element with the same name.
		TslInst arTsl[] = el.tslInst();
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			if( tsl.scriptName() == strScriptName )
				tsl.dbErase();
		}
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int bDisplayHeaderName = arNYesNo[arSYesNo.find(sDisplayHeaderName,0)];
int bDisplayHeaderHeight = arNYesNo[arSYesNo.find(sDisplayHeaderHeight, 0)];
int bOnlyDisplayInFrontView = arNYesNo[arSYesNo.find(sOnlyDisplayInFrontView,0)];

// element
Element el = _Element[0];
assignToElementGroup(el, true, 0, 'Z');

// coordinate system
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

// displays
Display dpHeaderName(7);
dpHeaderName.textHeight(dTxtHeightName);
Display dpHeaderHeight(7);
dpHeaderHeight.textHeight(dTxtHeightHeight);
if( bOnlyDisplayInFrontView ){
	dpHeaderName.addViewDirection(vzEl);
	dpHeaderHeight.addViewDirection(vzEl);
}


// beams and headers
Beam arBm[] = el.beam();
Beam arBmHeader[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.type() == _kHeader )
		arBmHeader.append(bm);
}

// openings
Opening arOp[] = el.opening();

for( int i=0;i<arOp.length();i++ ){
	OpeningSF op = (OpeningSF)arOp[i];
	if( !op.bIsValid() )
		continue;
	
	String sHeaderDescription = op.descrPlate();
	
	Point3d ptOpCen = Body(op.plShape(), vzEl).ptCen();
	Point3d ptTxt = ptOpCen + vyEl * (.5 * op.height() + U(25));
	
	sHeaderDescription = ElementWallSF().findDescriptionForDetCode(sHeaderDescription);
	if( bDisplayHeaderName )
		dpHeaderName.draw(sHeaderDescription, ptTxt, vxEl, vyEl, 0, 1, _kDevice);

	if( bDisplayHeaderHeight ){
		// find header for this opening
		int bHeaderFound = false;
		for( int j=0;j<arBmHeader.length();j++ ){
			Beam bmHeader = arBmHeader[j];
			if( abs(vxEl.dotProduct(ptTxt - bmHeader.ptCen())) < U(100) ){
				bHeaderFound = true;
				String sHeight;
				sHeight.formatUnit(bmHeader.dD(vyEl), 2, 0);
				dpHeaderHeight.draw("h="+sHeight, ptTxt, vxEl, vyEl, 0, -3, _kDevice);
				
				break;
			}
		}			
	}
}
/*
// elemTexts
ElemText arElTxt[] = el.elemTexts();
for( int i=0;i<arElTxt.length();i++ ){
	ElemText elTxt = arElTxt[i];
	
	Point3d ptTxt = elTxt.ptOrg();
	
	String sTxt = elTxt.text();
	String sCode = elTxt.code();
	String sSubCode = elTxt.subCode();
	if( sCode == "WINDOW" && sSubCode == "HEADER" ){
		// find corresponding opening
		int bOpeningFound = false;
		for( int j=0;j<arOp.length();j++ ){
			OpeningSF op = (OpeningSF)arOp[j];
			if( !op.bIsValid() )
				continue;
			
			Point3d ptOpCen = Body(op.plShape(), vzEl).ptCen();
			Point3d ptOp = ptOpCen - vxEl * .5 * op.width();
			ptOp.vis(1);

			if( abs(vxEl.dotProduct(ptOp - ptTxt)) < U(100) ){
				
				ptTxt += vxEl * vxEl.dotProduct(ptOpCen - ptTxt);
				
				bOpeningFound = true;
				break;
			}
		}
		
		sTxt = ElementWallSF().findDescriptionForDetCode(sTxt);
		if( bDisplayHeaderName )
			dpHeaderName.draw(sTxt, ptTxt, vxEl, vyEl, 0, 0.5, _kDevice);

		if( bDisplayHeaderHeight ){
			// find header for this opening
			int bHeaderFound = false;
			for( int j=0;j<arBmHeader.length();j++ ){
				Beam bmHeader = arBmHeader[j];
				if( abs(vxEl.dotProduct(ptTxt - bmHeader.ptCen())) < U(100) ){
					bHeaderFound = true;
					String sHeight;
					sHeight.formatUnit(bmHeader.dD(vyEl), 2, 0);
					dpHeaderHeight.draw("h="+sHeight, ptTxt, vxEl, vyEl, 0, -3, _kDevice);
					
					break;
				}
			}			
		}
	}
}





#End
#BeginThumbnail



#End
