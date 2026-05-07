#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
29.09.2009  -  version 1.06

Dependant on Myr-FacadeArea
This tsl distributes sheeting in a specified zone. The area for the distribution is either a selected PolyLine or an area calculated by the Myr-FacadeArea tsl.






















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
/// This tsl redistributes sheeting inside a defined area
/// </summary>

/// <insert>
/// Select a point
/// </insert>

/// <remark Lang=en>
/// This tsl is inserted by Myr-FacadeArea
/// </remark>

/// <version  value=1.06 date=29.09.2009></version>

/// <history>
/// AS - 1.00 - 20.01.2009 	- Pilot version
/// AS - 1.01 - 21.01.2009 	- Add an insertMode
/// AS - 1.02 - 22.01.2009 	- Add offsets for the start of the new sheets
/// 							- Switch horizontal & vertical gap
/// AS - 1.03 - 13.02.2009 	- Redesign the tsl
/// AS - 1.04 - 16.02.2009 	- The reference point for the horizontal distribution starts at the bottom of the frame and fills the area from there.
///							- A property for sheeting on stud centre is added.
///							- The area starts now from the side of the opening
///							- Values are also taken from the side of the opening
///							- The small pieces that were left at the top and at the bottom of the wall after deletion are now also removed
///							- Extra properties are added for offsets to openings
///							- Extra properties are added for offsets for the area to erase
///							- Vertical and horizontal is swapped
///							- An option is added to select two studs. The tsl will redistribute the area between the studs, it automatically finds the openings
///							- A option is added to show the dialog of the distribution tsl. 
///								o This option should be used carefully. Because when you select 10 walls with 1 opening each and the option above and below the dialog box shows 60 times. (2 times for each opening and 3 times for each zone: 10 * 2 * 3 = 60)
///								o The option is added to make it easier to fill the catalogue of the distribution tsl. Once the catalogue is set up this option can be removed again.
///							- Property added to apply the distribution to the zones specified in the area tsl.
/// AS - 1.05 - 04.09.2009 	- Add a filter for material which should not be erased
/// AS - 1.06 - 29.09.2009 	- Swap left-right and top-bottom properties
///							- Add property with the option to only erase sheeting
///							- Add option to place sheeting just inside the area
///							- Allow offset under opening for horizontal sheeting
///</history>

double dEps = U(.1,"mm");

String arShDoNotErase[] = {
	"Spikregel P464",
	"Add new material here if it should not be deleted"
};

int nD = 0;
int nS = 0;
int nN = 0;

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

//Zone index
int arNZoneIndex[] = {1,2,3,4,5,6,7,8,9};
PropInt nZone(nN, arNZoneIndex, T("|Zone index|"));nN++;

//Offsets
//hor./vert.
PropDouble dOffsetLeft(nD, U(0), T("|Offset left|"));nD++;
PropDouble dOffsetBottom(nD, U(0), T("|Offset bottom|"));nD++;
PropDouble dOffsetRight(nD, U(0), T("|Offset right|"));nD++;
PropDouble dOffsetTop(nD, U(0), T("|Offset top|"));nD++;
//Angled
PropDouble dOffsetBL(nD, U(0), T("|Offset angled bottom-left|"));nD++;
PropDouble dOffsetBR(nD, U(0), T("|Offset angled bottom-right|"));nD++;
PropDouble dOffsetTR(nD, U(0), T("|Offset angled top-right|"));nD++;
PropDouble dOffsetTL(nD, U(0), T("|Offset angled top-left|"));nD++;

PropDouble dShLength(nD, U(6000), T("Size in element-Y"));nD++;
PropDouble dShWidth(nD, U(240), T("Size in element-X"));nD++;
PropDouble dShThickness(nD, U(12), T("Thickness"));nD++;

PropDouble dVerticalGap(nD, U(0), T("Vertical gap"));nD++;
PropDouble dHorizontalGap(nD, U(0), T("Horizontal gap"));nD++;

PropInt nShColor(nN, 2, T("Color"));nN++;
PropString sMaterial(nS, "<sheet material>", T("Material"));nS++;

//Offsets
//hor./vert.
PropDouble dOffsetLeftOpening(nD, U(0), T("|Offset left opening|"));nD++;
PropDouble dOffsetBottomOpening(nD, U(0), T("|Offset bottom opening|"));nD++;
PropDouble dOffsetRightOpening(nD, U(0), T("|Offset right opening|"));nD++;
PropDouble dOffsetTopOpening(nD, U(0), T("|Offset top opening|"));nD++;
//Angled
PropDouble dOffsetBLOpening(nD, U(0), T("|Offset angled bottom-left opening|"));nD++;
PropDouble dOffsetBROpening(nD, U(0), T("|Offset angled bottom-right opening|"));nD++;
PropDouble dOffsetTROpening(nD, U(0), T("|Offset angled top-right opening|"));nD++;
PropDouble dOffsetTLOpening(nD, U(0), T("|Offset angled top-left opening|"));nD++;

//Offsets area to erase
//hor./vert.
PropDouble dOffsetLeftToErase(nD, U(0), T("|Offset left to erase|"));nD++;
PropDouble dOffsetBottomToErase(nD, U(0), T("|Offset bottom to erase|"));nD++;
PropDouble dOffsetRightToErase(nD, U(0), T("|Offset right to erase|"));nD++;
PropDouble dOffsetTopToErase(nD, U(0), T("|Offset top to erase|"));nD++;
//Angled
PropDouble dOffsetBLToErase(nD, U(0), T("|Offset angled bottom-left to erase|"));nD++;
PropDouble dOffsetBRToErase(nD, U(0), T("|Offset angled bottom-right to erase|"));nD++;
PropDouble dOffsetTRToErase(nD, U(0), T("|Offset angled top-right to erase|"));nD++;
PropDouble dOffsetTLToErase(nD, U(0), T("|Offset angled top-left to erase|"));nD++;

//Sheeting on stud center
PropString sSheetingOnStudCenter(nS, arSYesNo, T("|Sheeting on stud center|"), 1);nS++;

//Sheeting on edge just inside area
String arSInsideArea[] = {
	T("|No|"),
	T("|Left|"),
	T("|Right|"),
	T("|Left & Right|")
};
PropString sSheetingOnEdgeJustInsideArea(nS, arSInsideArea, T("|Sheeting on edge just inside area|"), 0);nS++;

// create new sheeting..?
PropString sCreateNewSheeting(nS, arSYesNo, T("|Create new sheeting|"), 0);nS++;

//Set properties if created with an execute key
//if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select an element
	Element el = getElement(T("|Select an element|"));
	_Element.append(el);
	
	//Select a pline and add it to the map
	EntPLine entPLine = getEntPLine(T("|Select a closed polyline|"));
	PLine pl = entPLine.getPLine();
	Point3d arPtPl[] = pl.vertexPoints(FALSE);
	
	Map mapArea;
	Map mapPLine;
	mapPLine.setInt("DISTRIBUTE", TRUE);
	mapPLine.setInt("OPENING", FALSE);

	for( int i=0;i<(arPtPl.length() - 1);i++ ){
		Point3d ptThis = arPtPl[i];
		Point3d ptNext = arPtPl[i+1];
		
		Vector3d vSegment(ptNext-ptThis);
		vSegment.normalize();
		Vector3d vNormal = vSegment.crossProduct(el.vecZ());
		
		Map mapSegment;
		mapSegment.setInt("INDEX", i);
		mapSegment.setPoint3d("START", ptThis);
		mapSegment.setPoint3d("END", ptNext);
		mapSegment.setPoint3d("MID", (ptThis + ptNext)/2);
		mapSegment.setVector3d("NORMAL", vNormal);
		mapSegment.setInt("OPENING", FALSE);
		
		mapPLine.appendMap("SEGMENT", mapSegment);
	}
	mapArea.appendMap("PLINE", mapPLine);
	mapPLine.setInt("DISTRIBUTE", FALSE);
	mapArea.appendMap("PLINE", mapPLine);
	_Map.appendMap("AREA", mapArea);
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();

	//return
	return;
}

//Selected element
if( _Element.length() == 0 ){
	reportMessage(T("|No element selected|"));
	eraseInstance();
	return;
}
Element el = _Element[0];

//Resolve properties
int bSheetingOnStudCenter = arNYesNo[arSYesNo.find(sSheetingOnStudCenter,1)];
int bSheetOnEdge = arSInsideArea.find(sSheetingOnEdgeJustInsideArea,0);
int bCreateNewSheeting = arNYesNo[arSYesNo.find(sCreateNewSheeting,0)];

//Display
Display dp(1);
dp.draw(scriptName(), _Pt0, _XW, _YW, 0,0);
//Results of properties
int nZoneIndex = nZone;
if( nZoneIndex > 5 )
	nZoneIndex = 5 - nZone;

//CoordSys of element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//CoordSys of zone
ElemZone ez = el.zone(nZoneIndex);
CoordSys csZn = ez.coordSys();
Vector3d vxZn = csZn.vecX();
Vector3d vyZn = csZn.vecY();
Vector3d vzZn = csZn.vecZ();

//Lines used to sort
Line lnX(csZn.ptOrg(), vxZn);
Line lnY(csZn.ptOrg(), vyZn);

//Plane of zone
Plane pnZone(csZn.ptOrg(), vzZn);

//Stud locations
PlaneProfile arPpStud[0];
Point3d arPtStud[0];
Beam arBm[] = el.beam();
Beam arBmVert[] = vxEl.filterBeamsPerpendicularSort(arBm);
for( int i=0;i<arBmVert.length();i++ ){
	Beam bmVert = arBmVert[i];
	
	Point3d ptStud = bmVert.ptCen();
	ptStud = pnZone.closestPointTo(ptStud);
	PlaneProfile ppStud = bmVert.realBody().shadowProfile(pnZone);
	if( i>0 ){
		if( abs(vxEl.dotProduct(ptStud - arPtStud[arPtStud.length() - 1])) < dEps ){
			PlaneProfile ppJoinedStud = arPpStud[arPpStud.length()-1];
			int bJoined = ppJoinedStud.unionWith(ppStud);
			arPpStud[arPpStud.length()-1] = ppJoinedStud;
			continue;
		}
	}
	
	//Profile
	arPpStud.append(ppStud);
	//Center point
	arPtStud.append(ptStud - vxZn * .5 * dShWidth);
}

//Sheets of the selected zone
Sheet arAlreadyExistingSh[] = el.sheet(nZoneIndex);

//Check the insert mode... stop executing if its the first go
int nInsertMode = 1;
if( _Map.hasInt("InsertMode") ){
	nInsertMode = _Map.getInt("InsertMode");
}
if( nInsertMode == 0 )return;

//Area
for( int i=0;i<_Map.length();i++ ){
	//is it an area...?
	if( _Map.keyAt(i) != "AREA" )continue;
	
	//Map area describing the area
	Map mapArea = _Map.getMap(i);
	
	//Planeprofile for re-distribution
	PlaneProfile ppDistribute(csZn);
	
	//Planeprofile to erase
	PlaneProfile ppErase(csZn);
	
	//Area
	for( int j=0;j<mapArea.length();j++ ){
		//...is it a ring?
		if( mapArea.keyAt(j) != "PLINE" )continue;
		
		Map mapPLine = mapArea.getMap(j);
		
		//it should have DISTRIBUTE, OPENING and SEGMENT
		if( !(mapPLine.hasInt("DISTRIBUTE") && mapPLine.hasInt("OPENING") && mapPLine.hasMap("SEGMENT")) )continue;
		
		//is it a pline to add or remove..?
		int bPLineForDistribution = mapPLine.getInt("DISTRIBUTE");
		
		//is it an opening..?
		int bPLineIsOpening = mapPLine.getInt("OPENING");
		
		//Used to redefine the planeprofile
		Point3d arPtMid[0];
		Vector3d arVNormal[0];
		double arDOffset[0];
		
		//get the PLINE
		PLine pl;
		for( int k=0;k<mapPLine.length();k++ ){
			//is it a segment?
			if( mapPLine.keyAt(k) != "SEGMENT" )continue;
			
			Map mapSegment = mapPLine.getMap(k);
			int nIndex = mapSegment.getInt("INDEX");
			Point3d ptSegmentStart = mapSegment.getPoint3d("START");
			Point3d ptSegmentEnd = mapSegment.getPoint3d("END");
			Point3d ptSegmentMid = mapSegment.getPoint3d("MID");
			Vector3d vNormal = mapSegment.getVector3d("NORMAL");
			int bIsOpening = mapSegment.getInt("OPENING");
			
			pl.addVertex(ptSegmentEnd);
			
			//Find the offset
			double dOffset;
			if( vNormal.dotProduct(vxEl) > dEps ){
				//Somewhere on the righthand side
				if( vNormal.dotProduct(vyEl) > dEps ){
					//top-right
					dOffset = dOffsetTR;
					if( !bPLineForDistribution ){
						dOffset = dOffsetTRToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetTROpening;
					}
				}
				else if( vNormal.dotProduct(vyEl) < -dEps ){
					//bottom-right
					dOffset = dOffsetBR;
					if( !bPLineForDistribution ){
						dOffset = dOffsetBRToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetBROpening;
					}
				}
				else{
					//right
					dOffset = dOffsetRight;
					if( !bPLineForDistribution ){
						dOffset = dOffsetRightToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetRightOpening;
					}
				}
			}
			else if( vNormal.dotProduct(vxEl) < -dEps ){
				//Somewhere on the lefthand side
				if( vNormal.dotProduct(vyEl) > dEps ){
					//top-left
					dOffset = dOffsetTL;
					if( !bPLineForDistribution ){
						dOffset = dOffsetTLToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetTLOpening;
					}
				}
				else if( vNormal.dotProduct(vyEl) < -dEps ){
					//bottom-left
					dOffset = dOffsetBL;
					if( !bPLineForDistribution ){
						dOffset = dOffsetBLToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetBLOpening;
					}
				}
				else{
					//left
					dOffset = dOffsetLeft;
					if( !bPLineForDistribution ){
						dOffset = dOffsetLeftToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetLeftOpening;
					}
				}
			}
			else{
				if( vNormal.dotProduct(vyEl) > dEps ){
					//top
					dOffset = dOffsetTop;
					if( !bPLineForDistribution ){
						dOffset = dOffsetTopToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetTopOpening;
					}
				}
				else if( vNormal.dotProduct(vyEl) < -dEps ){
					//bottom
					dOffset = dOffsetBottom;
					if( !bPLineForDistribution ){
						dOffset = dOffsetBottomToErase;
					}
					else if( bPLineIsOpening ){
						dOffset = dOffsetBottomOpening;
					}
				}
			}

			
			//information to redefine the opening
			arPtMid.append(ptSegmentMid);
			arVNormal.append(vNormal);
			arDOffset.append(dOffset);
		}
		pl.close();
		dp.draw(pl);

		//Create a planeprofile of this ring
		PlaneProfile pp(csZn);
		pp.joinRing(pl, _kAdd);
		PlaneProfile ppAux = pp;
		Point3d arPtGripEdge[] = pp.getGripEdgeMidPoints();
		
		//Project PLine to that zone-plane
		arPtMid = pnZone.projectPoints(arPtMid);
		
		//redefine the area
		for( int k=0;k<arPtMid.length();k++ ){
			Point3d ptSegmentMid = arPtMid[k];
			Vector3d vNormal = arVNormal[k];
			double dOffset = arDOffset[k];
					
			for( int l=0;l<arPtGripEdge.length();l++ ){
				Point3d pt = arPtGripEdge[l];
				
				if( (ptSegmentMid - pt).length() < U(1) ){
					ppAux.moveGripEdgeMidPointAt(l, vNormal * dOffset);
				}
			}
		}
		//Assign it to original again
		pp = ppAux;
		dp.draw(pp);
		
		//Define main plane profiles. One for distribution and one to erase
		if( bPLineForDistribution ){
			if( bPLineIsOpening ){
				ppDistribute.subtractProfile(pp);
			}
			else{
				ppDistribute.unionWith(pp);
			}
		}
		else{
			if( bPLineIsOpening ){
				ppErase.subtractProfile(pp);
			}
			else{
				ppErase.unionWith(pp);
			}
		}
	}
	
	//Draw the plane profiles
	dp.color(1);
	dp.draw(ppErase);
	dp.color(3);
	dp.draw(ppDistribute);

	if( bCreateNewSheeting ){
		//Body Area
		PLine arPlDistribute[] = ppDistribute.allRings();
		if( arPlDistribute.length() == 0 )return;
		PLine plDistribute = arPlDistribute[0];
		Body bdDistribute(plDistribute, vzZn);
		dp.draw(plDistribute);
		
		//Area grip vertex points
		Point3d arPtGripDistribute[] = ppDistribute.getGripVertexPoints();
		
		//Order points
		Point3d arPtGripDistributeX[] = lnX.orderPoints(arPtGripDistribute);
		Point3d arPtGripDistributeY[] = lnY.orderPoints(arPtGripDistribute);
		
		//Start point for distribution
		Point3d ptStartDistribution = arPtGripDistributeX[0] + vyEl * vyEl.dotProduct(arPtGripDistributeY[0] - arPtGripDistributeX[0]);
		ptStartDistribution.vis(1);
	//	//Adjust startpoint for horizontal distribution
	//	if( dShWidth > dShLength ){//horizontal
	//		double dDistToStart = vyEl.dotProduct(ptStartDistribution - el.ptOrg());
	//		ptStartDistribution += vyEl * (int(dDistToStart/(dShLength + dVerticalGap)) * (dShLength + dVerticalGap) - dDistToStart);
	//	}
		ptStartDistribution.vis(3);
		
		//Reduce array to valid array of points/profiles
		PlaneProfile arPpStudTmp[0];
		Point3d arPtStudTmp[0];
		for( int j=0;j<arPtStud.length();j++ ){
			PlaneProfile ppStud = arPpStud[j];
			double dArea = ppStud.area();
			ppStud.subtractProfile(ppDistribute);
			if( dArea > ppStud.area() ){
				arPpStudTmp.append(arPpStud[j]);
				arPtStudTmp.append(arPtStud[j]);
			}
		}
		arPpStud = arPpStudTmp;
		arPtStud = arPtStudTmp;
		
		//Create sheeting
		Point3d ptDistributeMaxX = arPtGripDistributeX[arPtGripDistributeX.length() - 1];
		Point3d ptDistributeMaxY = arPtGripDistributeY[arPtGripDistributeY.length() - 1];
		//columns
		int nStudIndex = 0;
		while( vxZn.dotProduct(ptDistributeMaxX - ptStartDistribution) > dEps ){
			Point3d ptThisShColumn = ptStartDistribution;
//			int bSheetIsNotOnSide = TRUE;
//			if( bSheetOnEdge > 0 ){
//				if( (bSheetOnEdge == 1 || bSheetOnEdge == 3) && (abs(vxZn.dotProduct(ptStartDistribution - ptThisShColumn)) - dShWidth) < dEps ){
//					ptThisShColumn = ptStartDistribution;
//					bSheetIsNotOnSide = FALSE;
//				}
//				if( (bSheetOnEdge == 2 || bSheetOnEdge == 3) && (abs(vxZn.dotProduct(ptDistributeMaxX - ptThisShColumn)) - dShWidth) < dEps ){
//					ptThisShColumn = ptStartDistribution + vxZn * vxZn.dotProduct(ptDistributeMaxX - vxZn * dShWidth - ptStartDistribution);
//					bSheetIsNotOnSide = FALSE;
//				}			
//			}
			//Reassign ptThisColumn if sheeting has to be on stud center
			if( bSheetingOnStudCenter ){//&& bSheetIsNotOnSide ){
				Point3d ptStud = arPtStud[nStudIndex];
				ptThisShColumn = ptStud + vyZn * vyZn.dotProduct(ptThisShColumn - ptStud);
				
				if( (bSheetOnEdge == 1 || bSheetOnEdge == 3) && (abs(vxZn.dotProduct(ptStartDistribution - ptThisShColumn)) < dShWidth) ){
					ptThisShColumn = ptStartDistribution;
				}
				if( (bSheetOnEdge == 2 || bSheetOnEdge == 3) && (abs(vxZn.dotProduct(ptDistributeMaxX - ptThisShColumn)) - dShWidth) < dEps ){
					ptThisShColumn = ptStartDistribution + vxZn * vxZn.dotProduct(ptDistributeMaxX - vxZn * dShWidth - ptStartDistribution);
				}
								
				ptThisShColumn.vis();
			}
			
//			// reset this flag
//			bSheetIsNotOnSide = TRUE;
			//rows
			while( vyZn.dotProduct(ptDistributeMaxY - ptThisShColumn) > dEps ){
				//Envelope body of sheet
				Body bdSh(ptThisShColumn, vyZn, vxZn, vzZn, dShLength, dShWidth, dShThickness, 1, 1, 1);
				//Points to create the envelope of the sheet as a planeProfile
				Point3d ptBL = ptThisShColumn;
				Point3d ptBR = ptBL + vxZn * dShWidth;
				Point3d ptTR = ptBR + vyZn * dShLength;
				Point3d ptTL = ptTR - vxZn * dShWidth;
				PLine plSh(ptBL, ptBR, ptTR, ptTL);
		
				//Create a plane profile with a normal and add a ring
				PlaneProfile ppSh(csZn);
				ppSh.joinRing(plSh, _kAdd);
				ppSh.vis();
			
				if( bdSh.hasIntersection(bdDistribute) ){
					ppSh.intersectWith(ppDistribute);
					//dbCreate the sheet
					PLine arPlSh[] = ppSh.allRings();
					int arNRingIsOpening[] = ppSh.ringIsOpening();
					for( int i=0;i<arPlSh.length();i++ ){
						//Ignore openings
						if( arNRingIsOpening[i] )continue;
						//Get this pline and create a planeprofile with it.
						PLine plThisSh = arPlSh[i];
						//Create a plane profile with a normal and add a ring
						PlaneProfile ppThisSh(csZn);
						ppThisSh.joinRing(plThisSh, _kAdd);ppThisSh.vis(5);
						//Create the sheet
						Sheet sh;
						sh.dbCreate(ppThisSh, dShThickness, 1);
						sh.setColor(nShColor);
						sh.setMaterial(sMaterial);
						sh.assignToElementGroup(el, TRUE, nZoneIndex, 'Z');
					}
					
					//Draw for debug
					dp.color(nShColor);
					dp.draw(ppSh);
				}
				//Next row
				ptThisShColumn += vyZn * (dShLength + dVerticalGap);
			}
			
			//Next column
			ptStartDistribution += vxZn * (dShWidth + dHorizontalGap);
			if( bSheetingOnStudCenter ){
				nStudIndex++;
				if( nStudIndex >= arPtStud.length() )break;
			}		
		}
	}
	
	//Body Area to erase
	PLine arPlErase[] = ppErase.allRings();
	if( arPlErase.length() == 0 )return;
	PLine plErase = arPlErase[0];
	Body bdErase(plErase, vzZn);
	
	for( int i=0;i<arAlreadyExistingSh.length();i++ ){
		Sheet sh = arAlreadyExistingSh[i];
		Body bdSh = sh.realBody();
		
		if( bdSh.hasIntersection(bdErase) ){
			PlaneProfile ppSh = bdSh.shadowProfile(pnZone);
			ppSh.subtractProfile(ppErase);
			//dbCreate the sheet
			PLine arPlSh[] = ppSh.allRings();
			int arNRingIsOpening[] = ppSh.ringIsOpening();
			for( int j=0;j<arPlSh.length();j++ ){
				//Ignore openings
				if( arNRingIsOpening[j] )continue;
				//Get this pline and create a planeprofile with it.
				PLine plThisSh = arPlSh[j];
				PlaneProfile ppThisSh(csZn);
				ppThisSh.joinRing(plThisSh, _kAdd);
				
				dp.color(j);
				dp.draw(ppThisSh);
				//Create the sheet
				Sheet shThis;
				shThis.dbCreate(ppThisSh, dShThickness, 1);
				shThis.setColor(sh.color());
				shThis.setMaterial(sh.material());
				shThis.assignToElementGroup(el, TRUE, nZoneIndex, 'Z');
			}
			
			//Erase the original sheet
			if( arShDoNotErase.find(sh.material()) == -1 )
				sh.dbErase();
		}
	}
}
	
//Job's done.. eraseInstance
eraseInstance();	


















#End
#BeginThumbnail







#End
