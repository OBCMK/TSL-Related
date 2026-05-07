#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.02.2010  -  version 1.7




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Rejects beams which are already shopdrawn
/// </summary>

/// <insert>
/// Inserted through shopdraw styles
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.07" date="17.02.2010"></version>

/// <history>
/// AS - 1.00 - 21.08.2009 - Pilot version
/// AS - 1.01 - 24.08.2009 - Update map file when a beam is accepted
/// AS - 1.02 - 24.08.2009 - Add P-Number list to the submap of the beam
/// AS - 1.03 - 14.09.2009 - Rename LoadDatabase to AnalyzeHeads
/// AS - 1.04 - 12.01.2010 - Reject beams if they are not in the current delivery
/// AS - 1.05 - 13.01.2010 - Reject beams if there are no angled cuts
/// AS - 1.06 - 15.01.2010 - Clean up tsl.
/// AS - 1.07 - 17.02.2010 - Update for new way of filtering: selection - filter tsl - sd engine instead of: selection - sd engine - filter tsl
/// </history>

// When generating shopdrawings for a module, beams are selected.
// This filter will reject the element if it is not valid or when the quantity is set to 0

if( _bOnInsert ){
	if( insertCycleCount() > 0 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select a set of entities|"));
	if( ssE.go() )
		_Entity.append(ssE.set());

	return;
}

int bInDebug = TRUE;
if (_Entity.length()==0) {
	reportMessage("No entities in selection set.");
	return; // don't do anything
}

Entity arEnt[0];
for( int e=0;e<_Entity.length();e++ ){
	Entity entBm = _Entity[e];
	
	//Get the Beam and check if its a valid genBeam
	Beam bm = (Beam)entBm;
	if( !bm.bIsValid() ){
		reportMessage(TN("|This entity is not of type beam!|"));
		continue;
	}
	
	// element of this beam
	Element el = bm.element();
	
	// check the quantity
	if( el.bIsValid() && el.quantity() == 0 ){
		reportMessage(TN("|This beam is not in the current delivery!|"));
		continue;
	}
	
	//Get the entity floorgroup
	Group arGrp[] = bm.groups();
	Group grpFloor;
	for( int i=0;i<arGrp.length();i++ ){
		Group grp = arGrp[i];
		if( grp.namePart(1) != "" ){
			grpFloor = Group(grp.namePart(0)+"\\"+grp.namePart(1));
			break;
		}
	}
	
	String sScriptNameHeads = "LP-AnalyzeHeads";
	Entity arEntTsl[] = grpFloor.collectEntities(FALSE, TslInst(), _kModelSpace);
	TslInst tslHeadData;
	for( int i=0;i<arEntTsl.length();i++ ){
		TslInst tsl = (TslInst)arEntTsl[i];
		if( tsl.scriptName() == sScriptNameHeads ){
			tslHeadData = tsl;
			break;
		}
	}
	Map mpTotalList = tslHeadData.map();
	Map mpHeads = mpTotalList.getMap("HEADS");
	
	//Get the submap with information stored while numbering the elements
	Map mapPNumber = bm.subMap("PNumber");
	
	//Posnum
	String sPosnum = bm.posnum();
	String sPosnumInSubMap = mapPNumber.getInt("Posnum");
	if( sPosnum != sPosnumInSubMap ){
		reportMessage(TN("|The beam is changed!|") + T("|Renumber the project and re-assign the P-Numbers|"));
		continue;
	}
	
	//P-Number
	String sPNumber = bm.label();
	String sPNumberInSubMap = mapPNumber.getString("PNumber");
	//Compare those 2...should be the same
	if( sPNumber != sPNumberInSubMap ){
		reportMessage(TN("|The P-Number is manually changed!|"));
		continue;
	}
	
	//Remove 00's
	String sNumber = sPNumber.token(1,"-");
	int nNumber = sNumber.atoi();
	sPNumber = "P-"+nNumber;
	
	//Try to find this PNumber
	int headFound = FALSE;
	int beamHasNoAngledCuts = FALSE;
	int beamIsAlreadyDrawn  = FALSE;
	reportMessage(TN("|Find the head of beams with P-Number: |")+sPNumber);
	for( int i=0;i<mpHeads.length();i++ ){
		if( mpHeads.keyAt(i) != "HEAD" )
			continue;
			
		Map mapHead = mpHeads.getMap(i);
		
		String arSPNumber[0];
		String sPNumberList = "";
		for( int j=0;j<mapHead.length();j++ ){
			if( mapHead.keyAt(j) == "BEAM" ){
				Map mapBeam = mapHead.getMap(j);
				String sThisPNum = "P-"+mapBeam.getInt("PNUMBER");
				arSPNumber.append(sThisPNum);
				if( sPNumberList.length() > 0 )
					sPNumberList += ("; " +sThisPNum);
				else
					sPNumberList = sThisPNum;
			}
		}
		if( arSPNumber.find(sPNumber) == -1 )
			continue;
		
		headFound = TRUE;
		reportMessage(TN("|Index: |")+i);
		reportMessage(TN("|Head found!|\t")+sPNumber + " in "+sPNumberList);
		
		// only shopdraw beams which have an angled cut applied
		String sAngleCombination;
		if( mapHead.hasString("ANGLECOMB") )
			sAngleCombination = mapHead.getString("ANGLECOMB");
		if( sAngleCombination == "00" ){
			reportMessage(TN("|Beam has no angled cuts!|"));
			beamHasNoAngledCuts = TRUE;
			break;
		}

		if( !mapHead.hasInt("Shopdrawn") )
			mapHead.setInt("Shopdrawn", FALSE);
			
		//Is this beam already drawn..?
		int isShopdrawn = mapHead.getInt("Shopdrawn");
			
		if( isShopdrawn ){
			//Reject this selection
			reportMessage(TN("|This beam is already drawn|: "+sPNumberList ));
			beamIsAlreadyDrawn = TRUE;
			break;
		}
		
		
		//Update head information and accept this selected item for the shopdrawing
		mapHead.setInt("Shopdrawn", TRUE);
		mpHeads.appendMap("HEAD", mapHead);
		mpHeads.swapLastWith(i);
		mpHeads.removeAt(mpHeads.length()-1, FALSE);
		mpTotalList.setMap("HEADS", mpHeads);
		tslHeadData.setMap(mpTotalList);
		
		//Add infromation to this beam
		mapPNumber.setString("SameHeads", sPNumberList);
		bm.setSubMap("PNumber", mapPNumber);
		
		break;
	}
	
	if( beamHasNoAngledCuts )
		continue;
		
	if( beamIsAlreadyDrawn )
		continue;

	if( !headFound ){
		reportMessage(TN("Head is not found!"));
		continue;
	}
	
	arEnt.append(entBm);
}

_Entity.setLength(0);
_Entity.append(arEnt);








#End
#BeginThumbnail





#End
