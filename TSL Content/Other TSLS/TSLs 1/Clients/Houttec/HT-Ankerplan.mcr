#Version 7
#BeginDescription
Dit is de hoofdtsl voor het ankerplan
Deze tsl zorgt ervoor dat er een tsl geplaatst wordt om ankers te plaatsen en om de muurplaten op handelslengte te splitsen. Ook zal er een tsl geplaatst worden die een aantal maatlijnen plaatst naats het dakvlak van de desbetreffende muurplaat.




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 070522 (v1.0)
* Change: First revision
*
*/

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	//Check if there is an element selected
	if( _Element.length() == 0 ){eraseInstance(); return;}
	Element el0 = _Element[0];
	
	Element arElementInvolved[0];
	
	Vector3d vx = el0.vecX();
	Vector3d vy = el0.vecY();
	Vector3d vz = el0.vecZ();
	
	String arSValidBeamCodes[] = {	
		"MP"
	};
	Beam bmWallPlate;
	int bBmWallPlateFound = FALSE;
	Beam arBm0[] = el0.beam();
	for( int i=0;i<arBm0.length();i++ ){
		Beam bm = arBm0[i];
		String sBmCode = bm.beamCode();
		sBmCode.trimLeft();
		sBmCode.trimRight();
		if( arSValidBeamCodes.find(sBmCode) != -1 ){
			bmWallPlate = bm;
			bBmWallPlateFound = TRUE;
			_Pt0 = bm.ptCen();
			break;
		}
	}
	if( !bBmWallPlateFound ){
		reportWarning(T("Geen geldige muurplaat gevonden"));
		eraseInstance();
		return;
	}
	String sBmCodeWallPlate = bmWallPlate.beamCode();
	sBmCodeWallPlate.trimLeft();
	sBmCodeWallPlate.trimRight();
	
	Line lnWallPlate(bmWallPlate.ptCen(), bmWallPlate.vecX());
	
	Group grpEl = el0.elementGroup();
	Group grpFloor(grpEl.namePart(0)+"\\"+grpEl.namePart(1));
	Group arGrpEl[] = grpFloor.subGroups(FALSE);
	for( int i=0;i<arGrpEl.length();i++ ){
		Group grp = arGrpEl[i];
		
		Element elLinked = grp.elementLinked();
		if( elLinked.bIsValid() ){
		if( elLinked.vecZ().isParallelTo(el0.vecZ()) ){
					Beam arBm[] = elLinked.beam();
				for( int i=0;i<arBm.length();i++ ){
					Beam bm = arBm[i];
					String sBmCode = bm.beamCode();
					sBmCode.trimLeft();
					sBmCode.trimRight();
					
					if( sBmCode == sBmCodeWallPlate ){
						Point3d ptOnLine = lnWallPlate.closestPointTo(bm.ptCen());
						ptOnLine.vis(1);
						if( Vector3d(ptOnLine - bm.ptCen()).length() < U(1) ){
							arElementInvolved.append(elLinked);
							reportMessage("\tElement "+elLinked.code()+elLinked.number());
							break;
						}
					}
				}
	
				
			}
		}
	}
	
	//Arguments for tsl's to be placed.
	String strScriptName;
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	//Joining and re-splitting the wallplates, placment of the anchors
	TslInst tslAnchors;
	strScriptName = "HT-Muurplaten"; // name of the script
	tslAnchors.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, arElementInvolved, lstPoints, lstPropInt, lstPropDouble,lstPropString ); // create new instance
	if(tslAnchors.bIsValid()){
		reportMessage("\nHT-Muurplaten wordt geplaatst.");
		tslAnchors.showDialog();
		Map mp;
       mp.setString("Insert","TRUE");
       tslAnchors.setMap(mp);
		tslAnchors.dbErase();
	}
	
	//Dimensioning of anchors, wallplates, elements and overall size
	TslInst tslDimensionAnchorPlan;
	lstPoints.append(_Pt0);
	strScriptName = "HT-Maatvoering Ankerplan"; // name of the script
	tslDimensionAnchorPlan.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, arElementInvolved,lstPoints, lstPropInt, lstPropDouble,lstPropString ); // create new instance
	if(tslDimensionAnchorPlan.bIsValid()){
		reportMessage("\nHT-Maatvoering Ankerplan wordt geplaatst.");
		tslDimensionAnchorPlan.showDialog();
	}

	eraseInstance();
	return;
}




#End
#BeginThumbnail





#End
