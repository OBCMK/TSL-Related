#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.12.2009  -  version 1.05




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL remembers the split locations and re-applies the HSB-GrooveAtSplit tsl when a wall is regenerated.
/// </summary>

/// <insert>
/// Inserted by "HSB-GrooveAtSplit"
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.05" date="17.12.2009"></version>

/// <history>
/// AS - 1.01 - 01.09.2009 - Pilot version
/// AS - 1.02 - 08.09.2009 - Point has a range of 50 mm for intersection with a log course
/// AS - 1.03 - 09.09.2009 - Change sorting order because of issue with Beam::dbSplit
/// AS - 1.04 - 04.11.2009 - Add visualization of this tsl; added to the info layer
/// AS - 1.05 - 17.12.2009 - Make this tsl a general hsb one
/// </history>

// insert
if( _bOnInsert ){
	// select an element
	Element el = getElement(T("|Select an element|"));
	
	// check if there is already a split locator attached to the element. Only 1 is allowed
	TslInst arTsl[] = el.tslInst();
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == "HSB-SplitLocator" ){
			reportMessage(TN("|HSB-SplitLocator was already attached to this element. Cancel insert!|"));
			eraseInstance();
			return;
		}
	}
	
	// add it to _Element
	_Element.setLength(0);
	_Element.append(el);
	
	// end of insert
	return;
}

// check selection
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(-1);
dp.textHeight(U(25));

Element el = _Element[0];
//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Line lnX(ptEl, -vxEl);

//Set _Pt0 to ptEl
_Pt0 = ptEl;
dp.draw(scriptName(), _Pt0, vxEl, vyEl, 1, -10, _kDevice);

// assign to element; information layer of zone 0 (I0)
assignToElementGroup(el, TRUE, 0 ,'I');

//// only run on insert and on custom actin; regenerate
//// add triggers
//String sTrigger[] = {T("|Reset Splitlocations|")};
//for (int i = 0; i < sTrigger.length(); i++)
//	addRecalcTrigger(_kContext, sTrigger[i]);

//// trigger0: 
//if( _kExecuteKey==sTrigger[0] ){
if( _bOnElementConstructed ){
	/// tsl attributes
	String strScriptName = "HSB-GrooveAtSplit"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[2];
	Element lstElements[0];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	//Beams
	Beam arBm[] = el.beam();
	//Split locations
	Point3d arPtSplit[0];
	for( int i=0;i<_Map.length();i++ ){
		// only accept the key Split
		if( _Map.keyAt(i) != "Split" && !(_Map.hasPoint3d(i)) )
			continue;
	
		// get the point
		Point3d pt = _Map.getPoint3d(i);
		arPtSplit.append(pt);
	}
	
	// order points, remove duplicates
	arPtSplit = lnX.orderPoints(arPtSplit, U(1));
	for( int i=0;i<arPtSplit.length();i++ ){
		Point3d pt = arPtSplit[i];
//		reportNotice("\nPT: \t"+pt);
		
		Body bdPt(pt, vzEl, vxEl, vyEl, U(100), U(1), U(1));
		
		//Find corresponding beam
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			
			// coordinate system
			CoordSys csBm = bm.coordSys();
			Point3d ptBm = csBm.ptOrg();
			Vector3d vxBm = csBm.vecX();
			Vector3d vyBm = csBm.vecY();
			Vector3d vzBm = csBm.vecZ();
			
			// body representing the beam
			Body bdBm = bm.envelopeBody();
			
			//Check intersection
			if( bdPt.hasIntersection(bdBm) ){// intersection found...
				// point can not be on one of the extremes of the beam
				bdPt.intersectWith(bdBm);
				double dIntersectingLength = bdPt.lengthInDirection(vxBm);
				if( dIntersectingLength < 1 ){					
					reportMessage(TN("|Invalid point found: |") + pt);
					continue;
				}
				
				// debug
				if( _bOnDebug )
					bm.setColor(i);
				
				// apply split....
				Beam bmNew = bm.dbSplit(pt,pt);
//				arBm[j] = bm;
				arBm.append(bmNew);
				
				// ... and insert the split tsl
				lstBeams[0] = bm;
				lstBeams[1] = bmNew;
				
				lstPoints[0] = pt;
				
				Map mapSplit;
				mapSplit.setInt("AddedToSplitLocator", TRUE);
				
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapSplit ); // create new instance
				
				// beam splitted.... move to next split location
				break;
			}
		}
	}
}


#End
#BeginThumbnail





#End
