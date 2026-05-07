#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
14.10.2009  -  version 1.1





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl adjusts the side detail of the dormers
/// </summary>

/// <insert>
/// Select a set of elements. The tsl is reinserted for each element with a dormer detail wgich is in the list inside this tsl
/// </insert>

/// <remark Lang=en>
/// This tsl requires a roof element generated with a specific DSP detail for the side of the dormer. e.g. "Dakkapel zij"
/// </remark>

/// <version  value="1.01" date="14.10.2009"></version>

/// <history>
/// AS - 1.00 - 11.10.2009 -	Pilot version
/// AS - 1.01 - 14.10.2009 -	Also check details of openingRoof
/// </history>

//Script uses mm
double dEps = U(.001,"mm");

// list of details
String arSDetailName[] = {
	"DAKKAPEL ZIJ"
};

double dMaximumAllowedDistance = U(250);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
//	//Showdialog
//	if (_kExecuteKey=="")
//		showDialog();
	
	int nNrOfTslsInserted = 0;
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), ElementRoof());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();
		
		//insertion point
		String strScriptName = "FH-SideDetailDormer"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			ElementRoof el = (ElementRoof)arSelectedElements[i];
			if( !el.bIsValid() ){
				continue;
			}
			lstEntities[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
			nNrOfTslsInserted++;
		}
	}
	
	reportMessage(nNrOfTslsInserted + T("| tsl(s) inserted|"));
	
	eraseInstance();
	return;
}
// set properties from master
if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

// check if there is a valid element present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

// get selected element
ElementRoof el = (ElementRoof)_Entity[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

// coordinate system of this element
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

// line to sort points
Line lnElY(ptEl, vyEl);

// plane used for projecting openingRoofs to elements
Plane pnElZ(ptEl, vzEl);

// planeProfile of the element
PlaneProfile ppEl = el.profBrutto(0);
ppEl.vis();

// find the openingRoofs which are attached to this floorgroup
Group grpEl = el.elementGroup();
Group grpFloor(grpEl.namePart(0)+"\\"+grpEl.namePart(1));
Entity arEntOpRf[] = grpFloor.collectEntities(FALSE, OpeningRoof(), _kModelSpace);
OpeningRoof arOpRf[0];
for( int i=0;i<arEntOpRf.length();i++ ){
	OpeningRoof opRf = (OpeningRoof)arEntOpRf[i];
	if( !opRf.bIsValid() )
		continue;
	
	PLine plOpRf = opRf.plShape();
	plOpRf.projectPointsToPlane(pnElZ, _ZW);
	Point3d ptCenOpRf = (Body(plOpRf, vzEl)).ptCen();
	
	// check if centerpoint is in element
	if( ppEl.pointInProfile(ptCenOpRf) == _kPointInProfile ){
		arOpRf.append(opRf);
	}
	plOpRf.vis();	
}

// beams
Beam arBm[] = el.beam();
Beam arBmBlock[0];
Point3d arPtRafters[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.beamCode().token(0) == "KL" ){
		arBmBlock.append(bm);
	}
	else if( bm.type() == _kDakCenterJoist ){
		arPtRafters.append(bm.envelopeBody().allVertices());
	}
}
Beam arBmBlockSorted[] = vyEl.filterBeamsPerpendicularSort(arBmBlock);
Point3d arPtRaftersY[] = lnElY.orderPoints(arPtRafters);
if( arPtRaftersY.length() == 0 ){
	reportWarning(TN("|No points for rafters found!|"));
	return;
}
Point3d ptRafterStart = arPtRaftersY[0];

// sheets
Sheet arSh[] = el.sheet();
Sheet arShZn01[0];
Sheet arShZn02[0];
Sheet arShZn04[0];
Sheet arShZn05[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	int nZone = sh.myZoneIndex();
	if( nZone == 1 )
		arShZn01.append(sh);
	else if( nZone == 2 )
		arShZn02.append(sh);
	else if( nZone == 4 )
		arShZn04.append(sh);
	else if( nZone == 5 )
		arShZn05.append(sh);
}

// go over roof edges and change the detail if its in the list at the top
String arSDetail[0];
Point3d arPtStart[0];
Point3d arPtEnd[0];

// find relavant information of the element roof edges
ElemRoofEdge arElRfEdge[] = el.elemRoofEdges();
for( int i=0;i<arElRfEdge.length();i++ ){
	ElemRoofEdge elRfEdge = arElRfEdge[i];
	// get the data
	arSDetail.append(elRfEdge.constrDetail());
	arPtStart.append(elRfEdge.ptNode());
	arPtEnd.append(elRfEdge.ptNodeOther());
}
// find the same information of opening side details
for( int i=0;i<arOpRf.length();i++ ){
	OpeningRoof opRf = (OpeningRoof)arOpRf[i];
	
	// shape
	PLine plOpRf = opRf.plShape();
	plOpRf.projectPointsToPlane(pnElZ, _ZW);
	
	Point3d ptCenOpRf = (Body(plOpRf, vzEl)).ptCen();
	
	Point3d arPtOpRf[] = plOpRf.vertexPoints(FALSE);
	
	Point3d ptStartLeft;
	Point3d ptEndLeft;
	Point3d ptStartRight;
	Point3d ptEndRight;
	for( int j=1;j<arPtOpRf.length();j++ ){
		Point3d ptFrom = arPtOpRf[j-1];
		Point3d ptTo = arPtOpRf[j];
		// ptFrom must be higher than ptTo
		if( vyEl.dotProduct(ptTo - ptFrom) < 0 ){
			Point3d ptTmp = ptTo;
			ptTo = ptFrom;
			ptFrom = ptTmp;
		} 
		
		Vector3d vDetail(ptTo - ptFrom);
		vDetail.normalize();
		
		if( abs(vyEl.dotProduct(vDetail) - 1) < dEps ){// left or right
			if( vxEl.dotProduct(ptCenOpRf - ptTo) > 0 ){
				ptStartLeft = ptFrom;
				ptEndLeft = ptTo;
			}
			else{
				ptStartRight = ptFrom;
				ptEndRight = ptTo;
			}
		}
	}
	
	// left side
	arSDetail.append(opRf.constrDetailLeft());
	arPtStart.append(ptStartLeft);
	arPtEnd.append(ptEndLeft);
	
	// right side
	arSDetail.append(opRf.constrDetailRight());
	arPtStart.append(ptStartRight);
	arPtEnd.append(ptEndRight);
}

for( int i=0;i<arSDetail.length();i++ ){
	String sDetail = arSDetail[i];

	Map mapDetail;
	if( sDetail.token(0) != "\CODE" ){
		mapDetail.setString("\CODE", sDetail.token(0));
		double dVar33 = sDetail.token(34).atof();
		mapDetail.setDouble("DVAR33", dVar33);
	} 
	else{
		mapDetail.setDxContent(sDetail, TRUE);
	}
	String sDetailName = mapDetail.getString("\CODE");

	// valid detail found
	if( arSDetailName.find(sDetailName) != -1 ){
		Point3d ptDetailStart = arPtStart[i];
		Point3d ptDetailEnd = arPtEnd[i];
		ptDetailStart.vis();
		ptDetailEnd.vis();
		int nSide = 1; // right = 1, left = -1
		
		
		// move lowest block to start of rafters and find splitting point for tilelaths and sheeting in zone 1
		Beam bmToCopy;
		Point3d ptSplit;
		for( int j=0;j<arBmBlockSorted.length();j++ ){
			Beam bmBlock = arBmBlockSorted[j];
			double dDistToEdge = vxEl.dotProduct(ptDetailStart - bmBlock.ptCen());
			if( abs(dDistToEdge) <= dMaximumAllowedDistance ){
				bmToCopy = bmBlock;
				ptSplit = bmBlock.ptCen() - vxEl * (.5 * bmBlock.solidLength() - U(50));
				if( dDistToEdge < 0 ){// left
					nSide = -1;
					ptSplit = bmBlock.ptCen() + vxEl * (.5 * bmBlock.solidLength() - U(50));
				}
				break;
			}
		}
		// transform this beam
		Point3d ptBlock = bmToCopy.ptCen() - vyEl * .5 * bmToCopy.dD(vyEl);
		Vector3d vTransform((ptRafterStart + vxEl * vxEl.dotProduct(ptBlock - ptRafterStart) + vzEl * vzEl.dotProduct(ptBlock - ptRafterStart)) - ptBlock);
		if( vTransform.length() > U(10) ){
			Beam bmNew = bmToCopy.dbCopy();
			bmNew.transformBy(vTransform);
		}
		
		
		// remove blocking above opening
		int bFirstOneAboveOpening = TRUE;
		Point3d ptBatten = ptDetailEnd;
		for( int j=0;j<arBmBlockSorted.length();j++ ){
			Beam bmBlock = arBmBlockSorted[j];
			double dDistToEdge = vxEl.dotProduct(ptDetailStart - bmBlock.ptCen());
			if( abs(dDistToEdge) <= dMaximumAllowedDistance ){
				if( vyEl.dotProduct(bmBlock.ptCen() - ptDetailEnd) > 0 ){
					if( bFirstOneAboveOpening ){
						bFirstOneAboveOpening = FALSE;
						ptBatten = bmBlock.ptCen() + vyEl * .5 * bmBlock.dD(vyEl);
					}
					else{
						bmBlock.dbErase();//setColor(1);
					}
				}
			}
		}
		
		
		// stretch sheet next to opening to the start of the rafters
		for( int j=0;j<arShZn02.length();j++ ){
			Sheet sh = arShZn02[j];
			if( abs(vxEl.dotProduct(sh.ptCen() - ptDetailStart)) <= dMaximumAllowedDistance ){
				PlaneProfile ppSh = sh.profShape();
				Point3d arPtMidSh[] = ppSh.getGripEdgeMidPoints();
				// find the index of the lowest mid point
				int nIndex = -1;
				Point3d ptShStart = ptDetailEnd;
				for( int k=0;k<arPtMidSh.length();k++ ){
					Point3d pt = arPtMidSh[k];
					if( vyEl.dotProduct(pt-ptShStart) < 0 ){
						ptShStart = pt;
						nIndex = k;
					}
				}
				// check index
				if( nIndex < 0 ){
					reportWarning(TN("|No valid points found for sheet next to opening|"));
					return;
				}
				Vector3d vMove = vyEl * vyEl.dotProduct(ptRafterStart - ptShStart);
				if( vMove.length() > U(1) ){
					int bPtMoved = ppSh.moveGripEdgeMidPointAt(nIndex, vMove);
					ppSh.vis();
					
					Sheet shNew;
					shNew.dbCreate(ppSh, sh.dH(), 1);
					shNew.assignToElementGroup(el, TRUE, 2, 'Z');
					shNew.setColor(sh.color());
					shNew.setLabel(sh.label());
					shNew.setMaterial(sh.material());
					shNew.setSubLabel(sh.subLabel());
					shNew.setSubLabel2(sh.subLabel2());
					shNew.setName(sh.name());
					shNew.setGrade(sh.grade());
					
					sh.dbErase();
				}				
			}			
		}
		
		
		// split sheeting in zone 1 onder opening
		// find sheets to split
		for( int j=0;j<arShZn01.length();j++ ){
			Sheet sh = arShZn01[j];
			PLine plSplit(vzEl);
			plSplit.createRectangle(LineSeg(ptSplit - vyEl * U(5000), ptDetailStart), vxEl, vyEl);
			sh.joinRing(plSplit, _kSubtract);
		}
		
		
		// cut batten at blocking above opening
		// find first batten next to the opening
		Line lnElX(ptBatten, vxEl);
		double dMinDist;
		Sheet shClosestBatten;
		int bShClosestBattenSet = FALSE;
		for( int j=0;j<arShZn04.length();j++ ){
			Sheet sh = arShZn04[j];
			// extremes
			Point3d ptShEnd = sh.ptCen() + vyEl * .5 * sh.envelopeBody().lengthInDirection(vyEl);
			Point3d ptShStart = sh.ptCen() - vyEl * .5 * sh.envelopeBody().lengthInDirection(vyEl);
			// intersecting point
			Point3d ptIntersect = lnElX.intersect(Plane(sh.ptCen(), vxEl), 0);
			// must be between the extremes
			if( (vyEl.dotProduct(ptShStart - ptIntersect) * vyEl.dotProduct(ptShEnd - ptIntersect)) < 0 ){
				// valid point
				double dDist = abs(vxEl.dotProduct(ptIntersect - ptBatten));
				if( !bShClosestBattenSet ){
					bShClosestBattenSet = TRUE;
					dMinDist = dDist;
					shClosestBatten = sh;
				}
				else{
					if( dDist < dMinDist ){
						dMinDist = dDist;
						shClosestBatten = sh;
					}
				}
			}
		}
		Cut ct(ptBatten, vyEl);
		shClosestBatten.addToolStatic(ct, _kStretchOnInsert);
		
		// split tile laths
		double dStopZn05;
		if( mapDetail.hasDouble("DVAR33") ){
			dStopZn05 = mapDetail.getDouble("DVAR33");
		}
		// find sheets to split
		for( int j=0;j<arShZn05.length();j++ ){
			Sheet sh = arShZn05[j];
			if( vyEl.dotProduct(sh.ptCen() - ptDetailStart) > 0 )
				continue;
			PLine plSplit(vzEl);
			plSplit.createRectangle(LineSeg(ptSplit - vyEl * U(5000), ptDetailStart - vxEl * nSide * dStopZn05), vxEl, vyEl);
			sh.joinRing(plSplit, _kSubtract);
		}
	}
}

eraseInstance();


#End
#BeginThumbnail



#End
