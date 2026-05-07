#Version 7
#BeginDescription
Heating is always in element vecY direction.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropString sSwitchDirection(0, arSYesNo, T("Switch direction of pipes"),1);
int nSwitchDirection = arNYesNo[arSYesNo.find(sSwitchDirection,1)];

PropDouble dMinDistanceToEdge(0, U(70), T("Minimum distance to edge of area"));
PropDouble dMinDistBetweenJoists(1, U(100), T("Minimum distance between joists"));
PropDouble dMinDistToJoist(2, U(70), T("Minimum distance to joist"));
PropDouble dMinDistBetweenPipes(3, U(50), T("Minimum distance between pipes"));
PropDouble dPreferedDistBetweenPipes(4, U(300), T("Prefered distance between pipes"));
PropDouble dMinDstanceToColdWaterPipe(5, U(50), T("Minimum distance to cold water pipe"));

PropDouble dDistBetweenClips(6, U(300), T("Distance between clips"));

PropString sExplodeTSL(1, arSYesNo, T("Explode TSL"),1);
int bExplodeTSL = arNYesNo[arSYesNo.find(sExplodeTSL, 1)];

if( _bOnInsert ){
	_Pt0 = getPoint(T("Select the start point (boiler)"));
	Point3d ptLast = _Pt0;
	while (TRUE) {
		PrPoint ssP2("\nSelect the corner points on the way to the area",ptLast);
		if (ssP2.go()==_kOk) { // do the actual query
			ptLast = ssP2.value(); // retrieve the selected point
			_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		}
		else { // no proper selection
			break; // out of infinite while
		}
	}

	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		ents = ssE.set(); 

		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	_Entity.append(getTslInst(T("Select the tsl instance that describes the area")));

	return;
}

if( _Entity.length() == 0 ){eraseInstance(); return;}


Display dp(-1);
dp.textHeight(U(100));

Display dpClip(4);

double dHeightHeating = 0;

Element arEl[0];
Beam arBm[0];
Sheet arSh[0];
CoordSys csEl;

TslInst arTsl[0];
Entity arEnt[0];

for( int i=0;i<_Entity.length();i++ ){
	Element el = (Element)_Entity[i];
	TslInst tsl = (TslInst)_Entity[i];
	
	if( el.bIsValid() ){
		if( arEl.length() == 0 ){
			assignToElementFloorGroup(el);
		}
		arEl.append(el);
		arBm.append(el.beam());
		arSh.append(el.sheet());
		csEl = el.coordSys();
		dHeightHeating = el.ptOrg().Z();
	}
	else if( tsl.bIsValid() ){
		arTsl.append(tsl);
	}
	else{
		arEnt.append(_Entity[i]);
	}	
}

//Working with those beams (joists)
int arNValidBmTypes[] = {
	_kDakCenterJoist,
	_kDakRightEdge,
	_kDakLeftEdge
};

Beam arBmJoists[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm  = arBm[i];
	
	//Check x axis of beam. Must be parallel to vy direction.
	if( !bm.vecX().isParallelTo(csEl.vecY()) )continue;
	
	if( arNValidBmTypes.find(bm.type()) != -1 ){
		arBmJoists.append(bm);
	}
}

///--------------------------------------------
///Collect information about the area.
///
///--------------------------------------------
TslInst tslArea;
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.scriptName() == "HSB-Area" ){
		tslArea = tsl;
		break;
	}
}

if( !tslArea.bIsValid() ){
	reportWarning(T("The selected tsl instance is not, or no longer, valid!"));
	return;
}

setDependencyOnEntity(tslArea);

Map mapArea = tslArea.map();

EntPLine arEntPLine[0];
PLine arPLine[0];
int arBSubtract[0];//first PLine is the outer PLine
//return;
for( int i=0;i<mapArea.length();i++ ){
	if( mapArea.hasEntity(i) ){
		Entity ent = mapArea.getEntity(i);
		EntPLine entPLine = (EntPLine)ent;
		
		if( entPLine.bIsValid() ){
			if( mapArea.hasInt("int"+mapArea.keyAt(i)) ){
				arPLine.append(entPLine.getPLine());
				arBSubtract.append(mapArea.getInt("int"+mapArea.keyAt(i)));
			}
		}
		else{
			if( mapArea.hasInt("int"+mapArea.keyAt(i)) ){
				mapArea.removeAt("int"+mapArea.keyAt(i), TRUE);
			}
			mapArea.removeAt(i, TRUE);
			i=-1;
		}
	}
}

PlaneProfile ppArea;
Body bdArea;
for( int i=0;i<arPLine.length();i++ ){
	PLine pl = arPLine[i];
	int bSubtract = arBSubtract[i];
	
	ppArea.joinRing(pl, bSubtract);
	if( bSubtract ){
		bdArea.subPart(Body(pl, _ZW, 0));
	}
	else{
		bdArea.addPart(Body(pl, _ZW, 0));
	}
}
bdArea.transformBy(_ZW * _ZW.dotProduct(_Pt0 - bdArea.ptCen()));

///--------------------------------------------
/// Area is now described through ppArea and bdArea
///
///--------------------------------------------

//Area for heating
PlaneProfile ppAreaHeating = ppArea;
ppAreaHeating.shrink(dMinDistanceToEdge);
ppAreaHeating.vis(2);
Body bdAreaHeating;
PLine arPLineAreaHeating[] = ppAreaHeating.allRings();
int arBPLineIsRing[] = ppAreaHeating.ringIsOpening();
Point3d arPtAreaHeating[0];
PLine arPlOutlineAreaHeating[0];
for( int i=0;i<arPLineAreaHeating.length();i++ ){
	PLine pl = arPLineAreaHeating[i];
	int bSubtract = arBPLineIsRing[i];
	
	arPtAreaHeating.append(pl.vertexPoints(TRUE));
	if( bSubtract ){
		bdAreaHeating.subPart(Body(pl, _ZW, 0));
	}
	else{
		arPlOutlineAreaHeating.append(pl);
		bdAreaHeating.addPart(Body(pl, _ZW, 0));
	}
}
bdAreaHeating.transformBy(_ZW * _ZW.dotProduct(_Pt0 - bdAreaHeating.ptCen()));
bdAreaHeating.vis(3);

//Startpoint heating pipes inside area:
Point3d ptStartHeating;
//Check if last grippoint is inside opening. If not: return and report to user that last grippoint needs to be inside area.
if( _PtG.length() == 0 ){
	if( ppAreaHeating.pointInProfile(_Pt0) != _kPointInProfile ){
		reportNotice(T("No cornerpoints selected and boiler is not inside area.\n")+scriptName()+T(" will be erased."));
		eraseInstance();
		return;
	}
	ptStartHeating = _Pt0;
}
else{
	if( ppAreaHeating.pointInProfile(_PtG[_PtG.length() - 1]) != _kPointInProfile ){
		reportNotice(T("Last cornerpoint is not inside area.\nPosition last corner point inside area!"));
	}
	else{
		ptStartHeating = _PtG[_PtG.length() - 1];
	}
}

//Coordsys of heating
CoordSys csHeating(ptStartHeating, csEl.vecY(), csEl.vecX(), -csEl.vecZ());
if( nSwitchDirection ){
	csHeating = CoordSys(ptStartHeating, -csEl.vecY(), csEl.vecX(), csEl.vecZ());
}

//Start and corner points of heating
Point3d arPtBackToBoiler[0];

PLine plHeating(csHeating.vecZ());
_Pt0 += _ZW * _ZW.dotProduct((_PtW + _ZW * dHeightHeating) - _Pt0);
plHeating.addVertex( _Pt0 );
Point3d ptFrom = _Pt0;
for( int i=0;i<_PtG.length();i++ ){
	 _PtG[i] += _ZW * _ZW.dotProduct((_PtW + _ZW * dHeightHeating) - _PtG[i]);
	Point3d ptThis = _PtG[i];
	
	Vector3d vFrom(ptThis - ptFrom);
	vFrom.normalize();
	plHeating.addVertex(ptThis - vFrom * .25 * dPreferedDistBetweenPipes);
	
	if( i==0 ){
		if( vFrom.dotProduct(csHeating.vecX())<0 ){
			arPtBackToBoiler.append(ptFrom - csEl.vecZ().crossProduct(vFrom) * dMinDstanceToColdWaterPipe);
		}
		else{
			arPtBackToBoiler.append(ptFrom + csEl.vecZ().crossProduct(vFrom) * dMinDstanceToColdWaterPipe);
		}
	}
	
	if( i < (_PtG.length() - 1) ){
		Point3d ptTo = _PtG[i+1];
		Vector3d vTo(ptTo - ptThis);
		vTo.normalize();
	
		int kCOrCCWise = _kCCWise;
		if( csHeating.vecZ().dotProduct(vFrom.crossProduct(vTo)) < 0 ){
			kCOrCCWise = _kCWise;
		}
	
		plHeating.addVertex(ptThis + vTo * .25 * dPreferedDistBetweenPipes, .25 * dPreferedDistBetweenPipes, kCOrCCWise, TRUE);
	
		if( i < (_PtG.length() - 1) ){
			if( vFrom.dotProduct(csHeating.vecX())<0 ){
				arPtBackToBoiler.append(ptThis - ( -vFrom + vTo ) * dMinDstanceToColdWaterPipe);
			}
			else{
				arPtBackToBoiler.append(ptThis + ( -vFrom + vTo ) * dMinDstanceToColdWaterPipe);
			}
		}
	
		if( i == (_PtG.length() - 2) ){
			plHeating.addVertex(ptTo - vTo * .25 * dPreferedDistBetweenPipes);
			
//			arPtBackToBoiler.append(ptTo - csHeating.vecX() * dMinDstanceToColdWaterPipe - vTo * .25 * dPreferedDistBetweenPipes);
		}
	
		ptFrom = ptThis;
	}
}

//Point moving through area (actual point)
Point3d arPtAreaSortedCSHeatingY[] = Line(bdAreaHeating.ptCen(), csHeating.vecY()).orderPoints(arPtAreaHeating);
if( arPtAreaSortedCSHeatingY.length() < 2 ){
	reportNotice(T("Not enough points for area found"));
	return;	
}
Point3d ptMinCSHeatingY = arPtAreaSortedCSHeatingY[0];
Point3d ptMaxCSHeatingY = arPtAreaSortedCSHeatingY[arPtAreaSortedCSHeatingY.length() - 1];
//ptMinCSHeatingY.vis(2);
//ptMaxCSHeatingY.vis(1);

arBmJoists = csHeating.vecY().filterBeamsPerpendicularSort(arBmJoists);

Point3d arPtLeft[0];
Point3d arPtRight[0];

for( int i=-1;i<arBmJoists.length(); i++ ){
	Beam bmJoist;
	Point3d ptJoist;
	if( i == -1 ){
		ptJoist = ptStartHeating + csHeating.vecY() * dMinDistToJoist;
	}
	else{
		bmJoist = arBmJoists[i];
		ptJoist = bmJoist.ptCen();
	}
	ptJoist += _ZW * _ZW.dotProduct( (_PtW + _ZW * dHeightHeating) - ptJoist );

	if( (	csHeating.vecY().dotProduct(ptJoist - (ptMinCSHeatingY + csHeating.vecY() * dMinDistToJoist)) *
			csHeating.vecY().dotProduct(ptJoist - (ptMaxCSHeatingY - csHeating.vecY() * dMinDistToJoist)) ) > 0 )continue;
	
	int bBmTooCloseOnTop = FALSE;
	int bBmTooCloseOnBottom = FALSE;
	
	double dDistToThisJoistMinY = dPreferedDistBetweenPipes;
	double dDistToThisJoistMaxY = dPreferedDistBetweenPipes;
	for( int j=0;j<arBmJoists.length(); j++ ){
		if( i==j )continue;
		
		Beam bm = arBmJoists[j];
		double dDistToThisJoist = csHeating.vecY().dotProduct(ptJoist - bm.ptCen());
		
		if( abs(dDistToThisJoist) <= (2 * dPreferedDistBetweenPipes) ){
			if( dDistToThisJoist<0 ){
				dDistToThisJoistMaxY = .25 * abs(dDistToThisJoist);
				if( abs(dDistToThisJoist) <= (2 * dMinDistToJoist + dMinDistBetweenPipes) ){
					bBmTooCloseOnTop = TRUE;
				}
			}
			else if( dDistToThisJoist>0 ){
				dDistToThisJoistMinY = .25 * abs(dDistToThisJoist);
				if( abs(dDistToThisJoist) <= (2 * dMinDistToJoist + dMinDistBetweenPipes) ){
					bBmTooCloseOnBottom = TRUE;
				}
			}
		}
	}
	
	Point3d arPtPipe[0];
	
	if( !bBmTooCloseOnBottom ){Point3d p = ptJoist - csHeating.vecY() * dDistToThisJoistMinY;//p.vis(3);
		arPtPipe.append(ptJoist - csHeating.vecY() * dDistToThisJoistMinY);
	}
	if( !bBmTooCloseOnTop ){
		arPtPipe.append(ptJoist + csHeating.vecY() * dDistToThisJoistMaxY);
	}
	
	csHeating.vis();
	for( int j=0;j<arPtPipe.length();j++ ){
		Point3d ptPipe = arPtPipe[j];//ptPipe.vis(j);
		Line lnCsHeatingX(ptPipe ,csHeating.vecX());
		
		Point3d arPtIntersect[] = bdAreaHeating.intersectPoints(lnCsHeatingX);
		if( arPtIntersect.length() < 2 ){
			reportNotice(T("\n"+i+"\nNot enough points to create the pipe.\n"+arPtIntersect.length()+" Points found!"));
			return;
		}
		Point3d ptLeft = arPtIntersect[0] + csHeating.vecX() * dMinDstanceToColdWaterPipe;//(dMinDistanceToEdge + dMinDstanceToColdWaterPipe);
		Point3d ptRight = arPtIntersect[arPtIntersect.length() - 1];
		
		arPtLeft.append(ptLeft);
		arPtRight.append(ptRight);
	}
}

int nIndex = 0;
while( _Map.hasEntity("shLeftSplit"+nIndex) && _Map.hasEntity("shRightSplit"+nIndex) ){
	Entity entLeft = _Map.getEntity("shLeftSplit"+nIndex);
	Entity entRight = _Map.getEntity("shRightSplit"+nIndex);
	
	PLine pLine = _Map.getPLine("plSplit"+nIndex);
		
	Sheet shLeft = (Sheet)entLeft;
	Sheet shRight = (Sheet)entRight;
	
	shLeft.dbJoin(shRight);
	shLeft.joinRing(pLine,FALSE);
	nIndex++;
}
_Map = Map();

Point3d ptPrevLeft = ptStartHeating;
Point3d ptStartReturnPipe;
int nNrOfSheetsSplitted = 0;
//clips
int nNrOfClips = 0;
double dWClip = U(15);
double dHClip = U(30);
for( int i=0;i<(arPtLeft.length()-1);i=i+2 ){
	Point3d ptLeft = arPtLeft[i];//ptLeft.vis(1);
	Point3d ptRight = arPtRight[i];
	Point3d ptNextLeft = arPtLeft[i+1];
	Point3d ptNextRight = arPtRight[i+1];
	
	Point3d ptPipeLeft;
	Point3d ptPipeRight;
	Point3d ptPipeNextLeft;
	Point3d ptPipeNextRight;
	
	ptLeft += csHeating.vecX() * csHeating.vecX().dotProduct(ptPrevLeft - ptLeft);
	if( nSwitchDirection ){
		if( arPtLeft.length() > i+2 ){
			ptNextLeft += csHeating.vecX() * csHeating.vecX().dotProduct(arPtLeft[i+2] - ptNextLeft);
		}
	}
	else{
		ptRight += csHeating.vecX() * csHeating.vecX().dotProduct(ptNextRight - ptRight);
	}
	ptNextRight += csHeating.vecX() * csHeating.vecX().dotProduct(ptRight - ptNextRight);
	
	if( i>0 ){
		ptPipeLeft = ptLeft + csHeating.vecX() * .5 * csHeating.vecY().dotProduct(ptLeft - ptPrevLeft);
		plHeating.addVertex(ptPipeLeft, -1);
	}
	else{
		ptPipeLeft = ptLeft + csHeating.vecX() * .25 * dPreferedDistBetweenPipes;
		plHeating.addVertex(ptPipeLeft, .25 * dPreferedDistBetweenPipes, _kCWise, TRUE);
	}
	
	//Clip
	if( i>0 ){
		PLine plClipLeft(csHeating.vecZ());
		Point3d ptClipLeft = ptLeft - csHeating.vecY() * (.5 * csHeating.vecY().dotProduct(ptLeft - ptPrevLeft) - .5 * dWClip);
		plClipLeft.addVertex( ptClipLeft + csHeating.vecX() * .5 * dHClip );
		plClipLeft.addVertex( ptClipLeft + csHeating.vecX() * .5 * dHClip - csHeating.vecY() * dWClip );
		plClipLeft.addVertex( ptClipLeft - csHeating.vecX() * .5 * dHClip - csHeating.vecY() * dWClip );
		plClipLeft.addVertex( ptClipLeft - csHeating.vecX() * .5 * dHClip);
		plClipLeft.addVertex( ptClipLeft + csHeating.vecX() * .5 * dHClip );
		plClipLeft.addVertex( ptClipLeft + csHeating.vecX() * .25 * dHClip - csHeating.vecY() * .5 * dWClip);
		plClipLeft.addVertex( ptClipLeft + csHeating.vecX() * .5 * dHClip - csHeating.vecY() * dWClip );
//		dpClip.draw(plClipLeft);
		nNrOfClips++;
	}
		
	ptPipeRight = ptRight - csHeating.vecX() * .5 * csHeating.vecY().dotProduct(ptNextRight - ptRight);
	plHeating.addVertex(ptPipeRight);
	ptPipeNextRight = ptNextRight - csHeating.vecX() * .5 * csHeating.vecY().dotProduct(ptNextRight - ptRight);
	plHeating.addVertex(ptPipeNextRight,1);
	
	//Clip
	PLine plClipRight(csHeating.vecZ());
	Point3d ptClipRight = ptRight + csHeating.vecY() * (.5 * csHeating.vecY().dotProduct(ptNextRight - ptRight) - .5 * dWClip);
	plClipRight.addVertex( ptClipRight - csHeating.vecX() * .5 * dHClip );
	plClipRight.addVertex( ptClipRight - csHeating.vecX() * .5 * dHClip + csHeating.vecY() * dWClip );
	plClipRight.addVertex( ptClipRight + csHeating.vecX() * .5 * dHClip + csHeating.vecY() * dWClip );
	plClipRight.addVertex( ptClipRight + csHeating.vecX() * .5 * dHClip);
	plClipRight.addVertex( ptClipRight - csHeating.vecX() * .5 * dHClip );
	plClipRight.addVertex( ptClipRight - csHeating.vecX() * .25 * dHClip + csHeating.vecY() * .5 * dWClip);
	plClipRight.addVertex( ptClipRight - csHeating.vecX() * .5 * dHClip + csHeating.vecY() * dWClip );
//	dpClip.draw(plClipRight);
	nNrOfClips++;

	
	if( arPtLeft.length() > i+2 ){
		ptPipeNextLeft = ptNextLeft + csHeating.vecX() * .5 * csHeating.vecY().dotProduct(arPtLeft[i+2] - ptNextLeft);
		plHeating.addVertex(ptPipeNextLeft);
	}
	else{
		ptPipeNextLeft = ptNextLeft + csHeating.vecX() * (-dMinDstanceToColdWaterPipe + .25 * dPreferedDistBetweenPipes);
		plHeating.addVertex(ptPipeNextLeft);
		ptStartReturnPipe = ptNextLeft - csHeating.vecX() * dMinDstanceToColdWaterPipe - csHeating.vecY() * .25 * dPreferedDistBetweenPipes;
		plHeating.addVertex(ptStartReturnPipe, .25 * dPreferedDistBetweenPipes, _kCCWise, TRUE);
	}
	
	Body bdSplit( (ptLeft + ptPrevLeft)/2, csHeating.vecX(), csHeating.vecY(), csHeating.vecZ(), U(200), U(400), U(500));
	PLine plSplit(
		(ptLeft + ptPrevLeft)/2 - csHeating.vecX() * U(100) - csHeating.vecY() * U(200), 
		(ptLeft + ptPrevLeft)/2 + csHeating.vecX() * U(100) - csHeating.vecY() * U(200),
		(ptLeft + ptPrevLeft)/2 + csHeating.vecX() * U(100) + csHeating.vecY() * U(200), 
		(ptLeft + ptPrevLeft)/2 - csHeating.vecX() * U(100) + csHeating.vecY() * U(200)
	);
	plSplit.close();
		
	bdSplit.vis();
	for( int j=0;j<arSh.length();j++ ){
		Sheet sh = arSh[j];
		if( bdSplit.hasIntersection(sh.realBody()) ){
			bdSplit.intersectWith(sh.realBody());
			Sheet arShSplitted[] = sh.joinRing(plSplit, TRUE);
			if( arShSplitted.length() == 1 ){
				_Map.setEntity("shLeftSplit"+nNrOfSheetsSplitted, sh);
				_Map.setEntity("shRightSplit"+nNrOfSheetsSplitted, arShSplitted[0]);
				PLine plShSplit;
				PLine arPLine[] = bdSplit.extractContactFaceInPlane(Plane(csHeating.ptOrg(), csHeating.vecZ()),U(1000)).allRings();
				if( arPLine.length() > 0 ){
					plShSplit = arPLine[0];
				}
				_Map.setPLine("plSplit"+nNrOfSheetsSplitted, plShSplit);
				nNrOfSheetsSplitted++;
			}
		}
	}
	
	//Clips
	Point3d arPtClip[0];
	Point3d ptFirstClip = ptPipeLeft;
	Point3d ptClip = ptFirstClip;
	int nIndex = 0;
	while( csHeating.vecX().dotProduct((ptClip + csHeating.vecX() * dDistBetweenClips) - (ptPipeRight - csHeating.vecX() * dWClip)) < 0 ){
		ptClip = ptFirstClip + csHeating.vecX() * nIndex * dDistBetweenClips;
		arPtClip.append(ptClip);		
		nIndex++;
	}
	arPtClip.append(ptPipeRight - csHeating.vecX() * dWClip);

	for( int j=0;j<arPtClip.length();j++ ){
		Point3d ptClip = arPtClip[j];
//		ptClip.vis();
		
		PLine plClip(csHeating.vecZ());
		if( j==0 ){//first clip
			PLine plFirstClip(csHeating.vecZ());
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip );
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip);
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip );
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .25 * dHClip - csHeating.vecX() * .5 * dWClip);
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
//			dpClip.draw(plFirstClip);
			nNrOfClips++;
		}
		if( j==(arPtClip.length() - 1) ){//last clip
			PLine plLastClip(csHeating.vecZ());
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * 2 * dWClip );
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * 2 * dWClip );
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip - csHeating.vecY() * .25 * dHClip + csHeating.vecX() * 1.5 * dWClip);
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * 2 * dWClip );
//			dpClip.draw(plLastClip);
			nNrOfClips++;
		}
		//Clips between first and last one
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip );
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip);
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip );
		plClip.addVertex( ptClip + csHeating.vecY() * .25 * dHClip + csHeating.vecX() * .5 * dWClip);
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
//		dpClip.draw(plClip);
		nNrOfClips++;
	}

	arPtClip.setLength(0);
	ptFirstClip = ptPipeNextRight;
	ptClip = ptFirstClip;
	nIndex = 0;
	while( csHeating.vecX().dotProduct((ptClip - csHeating.vecX() * dDistBetweenClips) - (ptPipeNextLeft + csHeating.vecX() * dWClip)) > 0 ){
		ptClip = ptFirstClip - csHeating.vecX() * nIndex * dDistBetweenClips;
		arPtClip.append(ptClip);		
		nIndex++;
	}
	arPtClip.append(ptPipeNextLeft + csHeating.vecX() * dWClip);

	for( int j=0;j<arPtClip.length();j++ ){
		Point3d ptClip = arPtClip[j];
//		ptClip.vis();
		
		PLine plClip(csHeating.vecZ());
		if( j==0 ){//first clip
			PLine plFirstClip(csHeating.vecZ());
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip );
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
			plFirstClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip);
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip );
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .25 * dHClip + csHeating.vecX() * .5 * dWClip);
			plFirstClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip + csHeating.vecX() * dWClip );
//			dpClip.draw(plFirstClip);
			nNrOfClips++;
			
		}
		if( j==(arPtClip.length() - 1) ){//last clip
			PLine plLastClip(csHeating.vecZ());
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * 2 * dWClip );
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * 2 * dWClip );
			plLastClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
			plLastClip.addVertex( ptClip + csHeating.vecY() * .25 * dHClip - csHeating.vecX() * 1.5 * dWClip);
			plLastClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * 2 * dWClip );
//			dpClip.draw(plLastClip);
			nNrOfClips++;
		}
		//Clips between first and last one
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip );
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
		plClip.addVertex( ptClip + csHeating.vecY() * .5 * dHClip);
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip );
		plClip.addVertex( ptClip - csHeating.vecY() * .25 * dHClip - csHeating.vecX() * .5 * dWClip);
		plClip.addVertex( ptClip - csHeating.vecY() * .5 * dHClip - csHeating.vecX() * dWClip );
//		dpClip.draw(plClip);
		nNrOfClips++;
	}

	
	ptPrevLeft = ptNextLeft;
}

csHeating.vecX().vis(_Pt0,1);
csHeating.vecY().vis(_Pt0,3);
csHeating.vecZ().vis(_Pt0,150);

//Draw return pipe
Point3d arPtReturnPipe[0];
for(int i=0;i<arPlOutlineAreaHeating.length();i++ ){
	PLine plOutline = arPlOutlineAreaHeating[i];
	Point3d arPtPlOutline[] = plOutline.vertexPoints(FALSE);
	arPtPlOutline = Plane(csHeating.ptOrg(), csHeating.vecZ()).projectPoints(arPtPlOutline);
	
	if( !nSwitchDirection ){
		Point3d arPtInvert[0];
		for( int j=(arPtPlOutline.length() - 1);j>-1;j-- ){
			arPtInvert.append(arPtPlOutline[j]);
		}
		arPtPlOutline = arPtInvert;
	}
	
	for( int j=0;j<(arPtPlOutline.length() - 1);j++ ){
		Point3d ptThis = arPtPlOutline[j];
		
		ptThis.vis(1);
		
		Point3d ptNext = arPtPlOutline[j + 1];
		
		Vector3d vY(ptThis - ptNext);
		vY.normalize();
		Vector3d vX = vY.crossProduct(csHeating.vecZ());
		
		if( abs(vX.dotProduct(ptThis - ptStartReturnPipe)) < U(1) ){
			if( ((vY.dotProduct(ptThis - ptStartReturnPipe)) * (vY.dotProduct(ptNext - ptStartReturnPipe))) < 0 ){
				for( int k=j+1;k<arPtPlOutline.length();k++ ){
					Point3d pt = arPtPlOutline[k];

					if( (csHeating.vecY().dotProduct(pt - ptStartHeating) < 0) && (csHeating.vecX().dotProduct(pt - ptStartHeating) < 0) ){
						arPtReturnPipe.append(pt);
						arPtReturnPipe.append( pt + csHeating.vecX() * (csHeating.vecX().dotProduct(ptStartHeating - pt) - dMinDstanceToColdWaterPipe) );
						j = arPtPlOutline.length();
						i = arPlOutlineAreaHeating.length();
						break;
					}
					
					arPtReturnPipe.append(pt);
					if( k == (arPtPlOutline.length() - 1) ){
						k = -1;
					}
				}
			}
		}
	}	
}

for( int i=(arPtBackToBoiler.length()-1);i>-1;i-- ){
	Point3d pt = arPtBackToBoiler[i];
	pt.vis(i);
	arPtReturnPipe.append(pt);
}

if( arPtReturnPipe.length() == 0 )return;
Point3d ptPrev = ptStartReturnPipe;
for( int i=0;i<(arPtReturnPipe.length() - 1);i++ ){
	Point3d ptThis = arPtReturnPipe[i];
	Point3d ptNext = arPtReturnPipe[i+1];
	Vector3d vFrom(ptThis - ptPrev);
	vFrom.normalize();
	Vector3d vTo(ptNext - ptThis);
	vTo.normalize();
	
	int kCOrCCWise = _kCCWise;
	if( csHeating.vecZ().dotProduct(vFrom.crossProduct(vTo)) < 0 ){
		kCOrCCWise = _kCWise;
	}
	
	plHeating.addVertex(ptThis - vFrom * .25 * dPreferedDistBetweenPipes);
	plHeating.addVertex(ptThis + vTo * .25 * dPreferedDistBetweenPipes, .25 * dPreferedDistBetweenPipes, kCOrCCWise, TRUE);
	
	if( i == (arPtReturnPipe.length() - 2) ){
		plHeating.addVertex(ptNext);
	}
	
	ptPrev = ptThis;
}

plHeating.projectPointsToPlane(Plane(_Pt0, _ZW), _ZW);

dp.draw(plHeating);
reportMessage("\nNr of clips: "+nNrOfClips);

if( bExplodeTSL ){
	EntPLine entPlHeating;
	entPlHeating.dbCreate(plHeating);
	eraseInstance();
}


#End
#BeginThumbnail




#End
