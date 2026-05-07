#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.12.2009  -  version 1.04

This TSL places a groove on both sides of a split in a beam of an element.
Use it in combination with the 'Log split Wall' command, select 'TSL (macro)' in the 'Automatic wall splitting' tab and load this TSL in the 'TSL connections' tab.






#End
#Type E
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL places a groove on both sides of a split in a beam of an element.
/// Use it in combination with the 'Log split Wall' command, select 'TSL (macro)' in the 'Automatic wall splitting' tab and load this TSL in the 'TSL connections'/// </summary>

/// <insert>
/// Inserted through the 'Log split Wall' command.
/// </insert>

/// <remark Lang=en>
/// This tsl can work together with HSB-SplitLocator. Split locations are stored in the locator and automatically inserted again on generation.
/// </remark>

/// <version  value="1.04" date="17.12.2009"></version>

/// <history>
/// AS - 1.00 - 31.08.2009 - Pilot version
/// AS - 1.01 - 01.09.2009 - Allow split locations to move: update split locator
/// AS - 1.02 - 02.09.2009 - Change defaults
/// AS - 1.03 - 09.09.2009 - Update after change in split order in the splitLocator
/// AS - 1.04 - 17.12.2009 - Make this a general one
/// </history>

double dEpsVector = Unit(1,"mm");

PropDouble dWidthBmCut(0, U(20), T("|Width|"));
PropDouble dDepthBmCut(1, U(30), T("|Depth|"));

if( _Beam.length() != 2 ){
	eraseInstance();
	return;
}

//Selected beams
Beam bmLeft = _Beam[0];
bmLeft.envelopeBody().vis(1);
Beam bmRight = _Beam[1];
bmRight.envelopeBody().vis(5);

//CoordSys
CoordSys csBm = bmLeft.coordSys();
Vector3d vxBm = bmLeft.vecX();
Vector3d vzBm = _ZW;
Vector3d vyBm = vzBm.crossProduct(vxBm);

// Find the element. 
// This is needed to add this split location to the splitLocator, which should be attached to the element
Element el = bmLeft.element();

int bPointAddedToSplitLocator = FALSE;
if( _Map.hasInt("AddedToSplitLocator") ){
	bPointAddedToSplitLocator = _Map.getInt("AddedToSplitLocator");
}

// check if _Pt0 is moved
int bUpdateLocator = FALSE;
Point3d ptPrevious;
if( _Map.hasPoint3d("Pt0") ){
	ptPrevious = _Map.getPoint3d("Pt0");
	if( abs(vxBm.dotProduct(ptPrevious - _Pt0)) > dEpsVector ){
		// point is moved... update split locator
		bUpdateLocator = TRUE;
	}
}
else{
	_Map.setPoint3d("Pt0", _Pt0, _kAbsolute);
}

// update the point in the locator
if( bUpdateLocator ){
	if( el.bIsValid() ){
		// find the split locator
		TslInst arTsl[] = el.tslInst();
		int bSplitLocatorFound = FALSE;
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl  = arTsl[i];
			if( tsl.scriptName() == "HSB-SplitLocator" ){//Locator found
				bSplitLocatorFound = TRUE;
				
				Map mapSplitLocations = tsl.map();
				// compare points with stored point
				
				for( int j=0;j<mapSplitLocations.length();j++ ){
					// only accept the key Split
					if( mapSplitLocations.keyAt(j) != "Split" && !(mapSplitLocations.hasPoint3d(j)) )
						continue;
					
					Point3d pt = mapSplitLocations.getPoint3d(j);
					if( (pt - ptPrevious).length() < dEpsVector ){
						mapSplitLocations.appendPoint3d("Split", _Pt0);
						mapSplitLocations.removeAt(j, FALSE);
						tsl.setMap(mapSplitLocations);
						tsl.transformBy(_XW * 0);
						break;
					}
				}				
			}
		}
		_Map.setPoint3d("Pt0", _Pt0, _kAbsolute);
	}
	else{
		reportWarning(TN("|Invalid element found!\nSplit location is not stored!|"));
	}	
}

if( !bPointAddedToSplitLocator ){

	if( el.bIsValid() ){
		// find the split locator
		TslInst arTsl[] = el.tslInst();
		int bSplitLocatorFound = FALSE;
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl  = arTsl[i];
			if( tsl.scriptName() == "HSB-SplitLocator" ){//Locator found
				bSplitLocatorFound = TRUE;
				
				Map mapSplitLocations = tsl.map();
				mapSplitLocations.appendPoint3d("Split", _Pt0, _kAbsolute);
				tsl.setMap(mapSplitLocations);
				tsl.transformBy(_XW * 0);
				break;
			}
		}
		
		// check if the splitlocator was found
		if( !bSplitLocatorFound ){
			// add the split locator
			/// tsl attributes
			String strScriptName = "HSB-SplitLocator"; // name of the script
			Vector3d vecUcsX(1,0,0);
			Vector3d vecUcsY(0,1,0);
			Beam lstBeams[0];
			Element lstElements[1];
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			lstElements[0] = el;
			
			Map mapSplitLocation;
			mapSplitLocation.setPoint3d("Split", _Pt0, _kAbsolute);
			
			// ... and insert the split tsl
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapSplitLocation ); // create new instance
			tsl.transformBy(_XW * 0);
			// added to split locator
			_Map.setInt("AddedToSplitLocator", TRUE);
		}	
	}
	else{
		reportWarning(TN("|Invalid element found!\nSplit location is not stored!|"));
	}		
}

//beamHeight
double dBmH = bmLeft.dD(vzBm);

//Apply beamcut to both beams
BeamCut bmCut(_Pt0 - vxBm * dDepthBmCut, vxBm, vyBm, vzBm, 2 * dDepthBmCut, dWidthBmCut, 2 * dBmH, 1, 0, 0);
bmLeft.addTool(bmCut);
bmRight.addTool(bmCut);

//Display
Display dp(-1);
dp.draw(PLine(_Pt0 - vzBm * .5 * dBmH, _Pt0 + vzBm * .5 * dBmH));

if( bmLeft.element().bIsValid() ){
	Element el=bmLeft.element();
	
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", "Groove used to calculate the silicone");
	itemMapFixing.setString("POSNUM", "");
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",1); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER","");
	ElemItem itemFixing(1, "Groove", _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}









#End
#BeginThumbnail





#End
