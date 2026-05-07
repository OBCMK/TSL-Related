#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords sheet distribution, elemzone, planeprofile
#BeginContents

//script uses mm. dEps is used for tolerances
double dEps = Unit(.1,"mm");

//arrays used for properties: maps string to boolean
String arSTrueFalse[] = {T("Yes"), T("No")};
int arBTrueFalse[] = {TRUE, FALSE};

//zone index
int arNZone[] = {-5, -4, -3, -2, -1, 1, 2, 3, 4, 5};
PropInt nZone(0,arNZone,T("Zone"),4);

//height
PropDouble dSheetHeight(0, U(440),T("Sheet height"));
PropString sFullHeight(0, arSTrueFalse, T("Full height"),1);
int bFullHeight = arBTrueFalse[arSTrueFalse.find(sFullHeight,1)];

//width
PropDouble dSheetWidth(1, U(120),T("Sheet width"));
PropString sFullWidth(1, arSTrueFalse, T("Full width"),1);
int bFullWidth = arBTrueFalse[arSTrueFalse.find(sFullWidth,1)];

//thickness
PropDouble dSheetThickness(2, U(12), T("Thickness"));

//extra stud on sheetjoint
PropString sStudOnSheetJoint(2, arSTrueFalse, T("Extra stud on sheet joint"),1);
int bStudOnSheetJoint = arBTrueFalse[arSTrueFalse.find(sStudOnSheetJoint,1)];

//restart distribution after opening
PropString sNewSheetAfterOpening(3, arSTrueFalse, T("Restart distribution after opening"),1);
int bNewSheetAfterOpening = arBTrueFalse[arSTrueFalse.find(sNewSheetAfterOpening,1)];

PropInt nColorIndex(1, 1, T("Color index"));

//insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	//show dialog with last inserted values
	showDialog();	
	return;
}

//check if there is an element selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//element and its coordinate system
Element el = _Element[0];
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Coordinate system of distribution
Vector3d vx = vxEl;
Vector3d vy = vyEl;
Vector3d vz = vzEl;

//Beam
Beam arBm[] = el.beam();

//GenBeam
GenBeam arGBm[] = el.genBeam();

//information of selected zone: origin point and describing plane profile
ElemZone elZn = el.zone(nZone);
String sMaterial = elZn.material();
Point3d ptOrgZn = elZn.ptOrg();
_Pt0 = ptOrgZn;
PlaneProfile ppZn = el.profNetto(nZone);
ppZn.transformBy(vz*vz.dotProduct(ptOrgZn - el.ptOrg()));
PLine arPlZn[] = ppZn.allRings();
int arBRingIsOpening[] = ppZn.ringIsOpening();

//Start distribution from left or right side; swap coordinate system
int bStartFromRight = FALSE;
if( bStartFromRight ){
	//invert vector
	vx = -vx;
}

//lines to oder points in specific directions
Line lnX(ptOrgZn, vx);
Line lnY(ptOrgZn, vy);

//collect all the vertices of the zone
Point3d arPtZn[0];

for( int i=0;i<arPlZn.length();i++ ){
	PLine pl = arPlZn[i];
	if( !arBRingIsOpening[i] ){
		arPtZn.append(pl.vertexPoints(TRUE));
	}
}

//get openings from element.
Group grpEl = el.elementGroup();
Entity arEnt[] = grpEl.collectEntities(FALSE, Opening(), _kModelSpace);
Opening arOpSF[0];
Point3d arPtResetDistribution[0];

for( int i=0;i<arEnt.length();i++ ){
	Entity ent = arEnt[i];
	OpeningSF opSF = (OpeningSF)ent;
	
	if( opSF.bIsValid() ){
		arOpSF.append(opSF);
		PLine plOp = opSF.plShape();
		plOp.vis(4);
		Point3d arPtOpSF[] = plOp.vertexPoints(TRUE);
		Point3d arPtXOpSF[] = lnX.orderPoints(arPtOpSF);
		if( arPtXOpSF.length() > 1 ){
			arPtResetDistribution.append(arPtXOpSF[arPtXOpSF.length() - 1]);
		}
	}
}

//order points in x and y direction
Point3d arPtXZn[] = lnX.orderPoints(arPtZn);
Point3d arPtYZn[] = lnY.orderPoints(arPtZn);
Point3d arPtXResetDistribution[] = lnX.orderPoints(arPtResetDistribution);

//check lengths
if( arPtXZn.length() < 2 || arPtYZn.length() < 2 ){
	eraseInstance();
	return;
}

//extrteme vertices of zone
Point3d ptTL = ptOrgZn + vx * vx.dotProduct(arPtXZn[0] - ptOrgZn) + vy * vy.dotProduct(arPtYZn[arPtYZn.length() - 1] - ptOrgZn);
Point3d ptBL = ptOrgZn + vx * vx.dotProduct(arPtXZn[0] - ptOrgZn) + vy * vy.dotProduct(arPtYZn[0] - ptOrgZn);
Point3d ptBR = ptOrgZn + vx * vx.dotProduct(arPtXZn[arPtXZn.length() - 1] - ptOrgZn) + vy * vy.dotProduct(arPtYZn[0] - ptOrgZn);
Point3d ptTR = ptOrgZn + vx * vx.dotProduct(arPtXZn[arPtXZn.length() - 1] - ptOrgZn) + vy * vy.dotProduct(arPtYZn[arPtYZn.length() - 1] - ptOrgZn);

//visualize extreme vertices
ptTL.vis(6); ptBL.vis(6); ptBR.vis(6); ptTR.vis(6);

//zone height/width
double dZoneHeight = abs(vy.dotProduct(ptTL - ptBL));
double dZoneWidth = abs(vx.dotProduct(ptBL - ptBR));

//Tsl attributes used to integrate timbers (Groothuis Werkbouw BV)
String strScriptName = "GH-IntegrateStuds-Cut"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
if( _Map.hasDouble("integrateStud") ){
	lstPropDouble.append(_Map.getDouble("integrateStud"));
}

//remove previously created beams
while(_Map.hasEntity("extraStud")){
	Entity ent = _Map.getEntity("extraStud");
	ent.dbErase();
	_Map.removeAt("extraStud", TRUE);
}
//remove previously created sheets
while(_Map.hasEntity("sheet")){
	Entity ent = _Map.getEntity("sheet");
	ent.dbErase();
	_Map.removeAt("sheet", TRUE);
}

//Erase existing genbeam from selected zone
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	
	if( gBm.myZoneIndex() == nZone ){
		gBm.dbErase();
	}
}

//point to split sheet; point is lower-left corner of sheet
Point3d ptSh = ptBL;

//origin point of row
Point3d ptOrgRow = ptBL;
//sheet height; might be recalculated inside outer while loop
double dHSh = dSheetHeight;
//full height
if( bFullHeight ){
	dHSh = abs(vyEl.dotProduct(ptTR - ptBL));
}

//previous sheet
Point3d ptPrevSh;
//number of rows
int nRows = 0;
//condition for while loop
int bLastRowPlaced = FALSE;
//do until last row is placed
while( !bLastRowPlaced ){
	//sheet width; might be recalculated inside inner while loop
	double dWSh = dSheetWidth;
	//full width
	if( bFullWidth ){
		dWSh = abs(vxEl.dotProduct(ptTR - ptBL));
	}
	double dOriginalWidth = dWSh;
	//origin point of row
	ptOrgRow = ptBL + vy * dHSh * nRows;
	
	//check if last row is reached
	if( vy.dotProduct(ptTR - (ptOrgRow + vy * dHSh)) < dEps ){
		//set condition for outer while loop to true; last row is reached
		bLastRowPlaced = TRUE;
		//recalculate row height
		dHSh = abs(vy.dotProduct(ptTR - ptOrgRow));
	}
	
	//index of resetpoint
	int nIndexResetPoint = 0;
	//number of columns
	int nColumns = 0;
	//condition for while loop
	int bEndOfRowReached = FALSE;
	//do until last sheet of the current row is placed
	while( !bEndOfRowReached ){
		//lower left corner of sheet
		if( nColumns == 0 ){
			ptSh = ptOrgRow;
		}
		else{
			ptSh = ptPrevSh + vx * dWSh;
			dWSh = dOriginalWidth;
		}
		ptSh.vis();

		//reset after opening (if option is turned on)
		if( bNewSheetAfterOpening && !bEndOfRowReached && (nIndexResetPoint < arPtXResetDistribution.length()) ){
			//recalculate the sheet width
			Point3d ptReset = arPtXResetDistribution[nIndexResetPoint];
			ptReset.vis(2);
			dWSh = abs(vx.dotProduct(ptReset - ptSh));
			nIndexResetPoint++;
		}
		
		//check if end of row is reached
		if( vx.dotProduct(ptTR - (ptSh + vx * dWSh)) < dEps ){
			//set condition of inner while loop to true; last sheet or row will be created
			bEndOfRowReached = TRUE;
			//recalculate the sheet width
			dWSh = abs(vx.dotProduct(ptTR - ptSh));
		}
		
		PLine plSh(
			ptSh,
			ptSh + vx * dWSh,
			ptSh + vx * dWSh + vy * dHSh,
			ptSh + vy * dHSh
		);
		PlaneProfile ppSh(plSh);
		int bHasIntersection = ppSh.intersectWith(ppZn);
		Sheet sh;
		sh.dbCreate(ppSh, dSheetThickness, -nZone/abs(nZone));
		sh.assignToElementGroup(el, TRUE, nZone, 'Z');
		sh.setColor(nColorIndex);
		sh.setMaterial(sMaterial);
		_Map.appendEntity("sheet", sh);
		
		//create body for debugging purposes only
//		Body bdSh(ptSh, vy, -vx, vz, dHSh, dWSh, dSheetThickness, 1, -1, nZone/abs(nZone));
		//visualise body representation of body and insertion point of sheet
//		bdSh.vis(nColorIndex); 
		
		//create beam on sheetjoint; if needed!
		if( nColumns > 0 && bStudOnSheetJoint ){
			//find top and bottom beam to stretch to. Also check if ptBm is a valid position
			int bValidPosition = TRUE;
			Point3d ptBm = ptSh + vy * .5 * dZoneHeight + vz * vz.dotProduct(el.ptOrg() - ptSh);
			Plane pnBmNew(ptBm, vx);
			Beam bmTop;
			Beam bmBottom;
			int bTopSet = FALSE;
			int bBottomSet = FALSE;
			double dTop;
			double dBottom;
			for( int i=0;i<arBm.length();i++ ){
				Beam bm = arBm[i];
				if( !bm.bIsValid() )continue;
				//check direction of beam
				if( bm.vecX().isParallelTo(vy) ){
//					bm.realBody().vis(3);
					if( abs(vx.dotProduct(bm.ptCen() - ptBm)) < el.dBeamHeight() ){
						bValidPosition = FALSE;
						break;
					}
					else{								
						continue;
					}
				}
				//Check if intersection will be between min & max
				Point3d ptMin = bm.ptCenSolid() - bm.vecX() * .5 * bm.solidLength();
				Point3d ptMax = bm.ptCenSolid() + bm.vecX() * .5 * bm.solidLength();
				if( (vx.dotProduct(ptMin - ptBm) * vx.dotProduct(ptMax - ptBm)) > 0 )continue;
				
				//Line used for intersection
				Line lnBm(bm.ptCen(), bm.vecX());
				//Intersection				
				Point3d ptIntersect = lnBm.intersect(pnBmNew,0);
				//Distance to intersection
				double dDist = vy.dotProduct(ptIntersect - ptBm);
				if( dDist<0 ){
					if( !bBottomSet ){
						bBottomSet = TRUE;
						dBottom = dDist;
						bmBottom = bm;
					}
					else{
						if( (dDist - dBottom) > dEps ){
							dBottom = dDist;
							bmBottom = bm;
						}
					}
				}
				else if( dDist>0 ){
					if( !bTopSet ){
						bTopSet = TRUE;
						dTop = dDist;
						bmTop = bm;
					}
					else{
						if( (dTop - dDist) > dEps ){
							dTop = dDist;
							bmTop = bm;
						}
					}
				}
			}
			
			if( bValidPosition ){
				Beam bmNew;
				bmNew.dbCreate(ptBm, vy, vx, vz, U(100), el.dBeamHeight(), el.dBeamWidth(), 0, 0, -1);
//				Body bdBmNew = bmNew.realBody();
//				bdBmNew.vis(6);
				
				if( bmTop.bIsValid() ){
					bmNew.stretchDynamicTo(bmTop);
					
					//integrate extra stud
					//align vectors
					vecUcsX = vy;
					vecUcsY = vz.crossProduct(vecUcsX);
					//beams for T-Connection
					lstBeams.setLength(0);
					lstBeams.append(bmNew);
					lstBeams.append(bmTop);
					// create new instance
					TslInst tslCut;
					tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
				}
				if( bmBottom.bIsValid() ){
					bmNew.stretchDynamicTo(bmBottom);
				
					//integrate extra stud
					//align vectors
					vecUcsX = -vy;
					vecUcsY = vz.crossProduct(vecUcsX);
					//beams for T-Connection
					lstBeams.setLength(0);
					lstBeams.append(bmNew);
					lstBeams.append(bmBottom);
					// create new instance
					TslInst tslCut;
					tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
				}
				bmNew.setColor(3);
				bmNew.setType(_kStud);
				bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
				_Map.appendEntity("extraStud", bmNew);
			}
		}
		
		//set location of previous sheet
		ptPrevSh = ptSh;
		//increase number of columns
		nColumns++;
	}
	//increase number of rows
	nRows++;
}




#End
#BeginThumbnail


#End
