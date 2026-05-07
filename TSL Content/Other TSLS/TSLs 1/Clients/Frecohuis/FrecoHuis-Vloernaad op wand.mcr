#Version 7
#BeginDescription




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
//Precision
double dEps = U(0.1, "mm");

//Properties

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
//	showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

Element arElWall[0];
Element arElFloor[0];
Element arElRoof[0];

Display dp(-1);

String strScriptName = "FrecoHuis-Markering"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];
	
	//CoordSys
	CoordSys csEl = el.coordSys();
	
	//Check the type of element
	if( abs(_ZW.dotProduct(csEl.vecZ())) < dEps ){
		arElWall.append(el);
	}
	else if( abs(_ZW.dotProduct(csEl.vecZ()) - 1) < dEps ){
		arElFloor.append(el);
	}
	else{
		arElRoof.append(el);
	}
}

for( int i=0;i<arElFloor.length();i++ ){
	Element el  = arElFloor[i];
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Beams of element
	Beam arBm[] = el.beam();
	//Check length
	if( arBm.length() == 0 ){
		return;
	}

	//Plane through middle of zone 0, csEl.vecZ as normal
	Plane pn(el.ptOrg() - vz * .5 * el.zone(0).dH(), vz);

	//Element body
	Body bdEl;// = arBm[0].realBody();

	//Add beam Bodies to element Body
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		Body bdBm = bm.realBody();
		bdBm.vis();
		bdEl.addPart(bdBm);
	}
	
	//PlaneProfile which describes zone 0 of the element.
	PlaneProfile ppEl = bdEl.getSlice(pn);
	//Filter small gaps 
	ppEl.shrink(U(-5));
	ppEl.shrink(U(5));

ppEl.vis();

	//All rings of this element
	PLine arPlEl[] = ppEl.allRings();
	//Ring or no ring
	int arPlIsOpening[] = ppEl.ringIsOpening();

	Body bdFloor;
	for( int j=0;j<arPlEl.length();j++ ){
		PLine pl = arPlEl[j];
		
		int bIsOpening = arPlIsOpening[j];
		if( !bIsOpening ){
			bdFloor.addPart(Body(pl, vz));
		}
	}
	
	for( int j=0;j<arElWall.length();j++ ){
		Element elWall = arElWall[j];
		
		Point3d ptTop;
		Point3d ptBottom;
		Point3d ptLeft;
		Point3d ptRight;
		
		int bPointsSet = FALSE;
				
		Beam arBmWall[] = elWall.beam();
		for( int k=0;k<arBmWall.length();k++ ){
			Beam bm = arBmWall[k];
			
			Point3d arPt[] = bm.realBody().allVertices();
			for( int l=0;l<arPt.length();l++ ){
				Point3d pt = arPt[l];
				if( !bPointsSet ){
					ptTop = pt;
					ptBottom = pt;
					ptLeft = pt;
					ptRight = pt;
					
					bPointsSet = TRUE;
					continue;
				}
					
				if( elWall.vecY().dotProduct(pt - ptTop) > 0 ){
					ptTop = pt;
				}
				if( elWall.vecY().dotProduct(ptBottom - pt) > 0 ){
					ptBottom = pt;
				}
				if( elWall.vecX().dotProduct(pt - ptRight) > 0 ){
					ptRight = pt;
				}				
				if( elWall.vecX().dotProduct(ptLeft - pt) > 0 ){
					ptLeft = pt;
				}
			}
		}
		
		//Check if it is a valid wall
		int bValidWall = FALSE;
		double dDistToPtTop = vz.dotProduct(el.ptOrg() - ptTop);
		if( dDistToPtTop > 0 && dDistToPtTop < U(1000) ){
			bValidWall = TRUE;
		}
		
		//if wall is not valid: continue to next wall
		if( !bValidWall )continue;
		
		//Point at front and back
		Point3d ptFront = elWall.ptOrg();
		Point3d ptBack = elWall.ptOrg() - elWall.vecZ() * el.dBeamWidth();
		for( int k=1;k<6;k++ ){
			ptFront += elWall.vecZ() * elWall.zone(k).dH();
			ptBack -= elWall.vecZ() * elWall.zone(-k).dH();
		}
		
		ptFront.vis();
		
		Line lnX(elWall.ptOrg(), elWall.vecX());
		Line lnY(elWall.ptOrg(), elWall.vecY());
		Line lnZ(elWall.ptOrg(), elWall.vecZ());
		
		//Front
		Point3d arPtFloor[] = bdFloor.allVertices();
		Point3d arPtFloorOrdered[] = (lnZ).orderPoints(arPtFloor);
		Point3d ptFrontFloor;
		Point3d ptBackFloor;
		if( arPtFloorOrdered.length() < 2 ){
			return;
		}
		ptFrontFloor = arPtFloorOrdered[arPtFloorOrdered.length() - 1];
		ptBackFloor = arPtFloorOrdered[0];
		
		PlaneProfile ppFront = bdFloor.shadowProfile(Plane(ptFront, elWall.vecZ()));
		ppFront.vis(3);
		Point3d ptFrontLeft;
		Point3d ptFrontRight;
		PLine arPlFront[] = ppFront.allRings();
		Point3d arPtFront[0];
		for( int k=0;k<arPlFront.length();k++ ){
			arPtFront.append(arPlFront[k].vertexPoints(TRUE));
		}
		Point3d arPtFrontX[] = lnX.orderPoints(arPtFront);
		Point3d arPtFrontY[] = lnY.orderPoints(arPtFront);
		
		//Check length
		if( arPtFrontX.length() < 2 || arPtFrontY.length() < 2){
			continue;
		}
		//Bottom Left
		Point3d ptFrontBL = arPtFrontX[0] + elWall.vecY() * elWall.vecY().dotProduct(arPtFrontY[0] - arPtFrontX[0]);
		//Bottom Right
		Point3d ptFrontBR = arPtFrontX[arPtFrontX.length() - 1] + elWall.vecY() * elWall.vecY().dotProduct(arPtFrontY[0] - arPtFrontX[arPtFrontX.length() - 1]);
		//Top Right
		Point3d ptFrontTR = arPtFrontX[arPtFrontX.length() - 1] + elWall.vecY() * elWall.vecY().dotProduct(arPtFrontY[arPtFrontY.length() - 1] - arPtFrontX[arPtFrontX.length() - 1]);
		//TopLeft
		Point3d ptFrontTL = arPtFrontX[0] + elWall.vecY() * elWall.vecY().dotProduct(arPtFrontY[arPtFrontY.length() - 1] - arPtFrontX[0]);
		
		if( (elWall.vecZ().dotProduct(ptFront - ptBackFloor) * elWall.vecZ().dotProduct(ptFront - ptFrontFloor)) < 0 ){
			if( (elWall.vecX().dotProduct(ptLeft - ptFrontBL) * elWall.vecX().dotProduct(ptRight - ptFrontBL)) < 0 ){
			
				TslInst tsl;
				lstElements.setLength(0);
				lstElements.append(elWall);
				lstPoints.setLength(0);
				lstPoints.append(ptFrontBL + elWall.vecY() * elWall.vecY().dotProduct(ptTop - ptFrontBL));
			
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);

//				PLine plA;
//				plA.addVertex( ptFrontBL + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBL) - U(1000)) );
//				plA.addVertex( ptFrontBL + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBL) + U(1000)) );
//				dp.draw(plA);
//				PLine plB;
//				plB.addVertex( ptFrontBL + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBL)) + elWall.vecZ() * U(1000) );
//				plB.addVertex( ptFrontBL + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBL)) - elWall.vecZ() * U(1000) );
//				dp.draw(plB);
			}
		
			if( (elWall.vecX().dotProduct(ptLeft - ptFrontBR) * elWall.vecX().dotProduct(ptRight - ptFrontBR)) < 0 ){
				TslInst tsl;
				lstElements.setLength(0);
				lstElements.append(elWall);
				lstPoints.setLength(0);
				lstPoints.append(ptFrontBR + elWall.vecY() * elWall.vecY().dotProduct(ptTop - ptFrontBR));
			
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);

//				PLine plA;
//				plA.addVertex( ptFrontBR + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBR) - U(1000)) );
//				plA.addVertex( ptFrontBR + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBR) + U(1000)) );
//				dp.draw(plA);
//				PLine plB;
//				plB.addVertex( ptFrontBR + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBR)) + elWall.vecZ() * U(1000) );
//				plB.addVertex( ptFrontBR + elWall.vecY() * (elWall.vecY().dotProduct(ptTop - ptFrontBR)) - elWall.vecZ() * U(1000) );
//				dp.draw(plB);
			}
		}
		PlaneProfile ppBack = bdFloor.getSlice(Plane(ptBack, elWall.vecZ()));
		ppBack.vis(2);
	}
}

eraseInstance();
#End
#BeginThumbnail




#End
