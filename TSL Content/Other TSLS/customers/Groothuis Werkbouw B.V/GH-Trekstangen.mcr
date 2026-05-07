#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dCenterSpacing(0, U(1100),T("H.o.h. afstand"));
PropDouble dDiameter(1, U(22),T("Diameter"));

if( _bOnInsert ){
	//floor elements
	PrEntity ssE(T("Selecteer de vloerelementen"), ElementRoof());
	
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			ElementRoof elFloor = (ElementRoof)ent;
			
			if( elFloor.bIsValid() ){
				_Element.append(elFloor);
			}
		}
	}
	
	//beams to drill
	PrEntity ssBm(T("Selecteer de ringbalken om de trekstang aan te bevestigen"), Beam());
	
	if( ssBm.go() ){
		_Beam.append(ssBm.beamSet());
	}
	
	showDialog("|_Default|");
	return;
}

if( _Element.length() == 0 || _Beam.length() == 0 ){
	eraseInstance();
	return;
}

if( _kNameLastChangedProp == "H.o.h. afstand" ){
	_PtG.setLength(0);
}

Beam arBmToDrill[0];
arBmToDrill.append(_Beam);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	ElementRoof elFloor = (ElementRoof)el;
	if( !elFloor.bIsValid() ){
		continue;
	}
	
	//CoordSys
	CoordSys csElFloor = elFloor.coordSys();
	Vector3d vx = csElFloor.vecX();
	Vector3d vy = csElFloor.vecY();
	Vector3d vz = csElFloor.vecZ();
	_Pt0 = csElFloor.ptOrg();
	
	//Draw diagonal
	Display dp(-1);
	dp.textHeight(U(70));
	LineSeg lnSegFloor = elFloor.segmentMinMax(); // get diagonal of multi element  	
//	dp.draw(lnSegFloor);
	
	//Points to drill (ideal situation)
	Point3d ptStartFloor = lnSegFloor.ptStart();
	Point3d ptMidFloor = lnSegFloor.ptMid();
	Point3d ptEndFloor = lnSegFloor.ptEnd();
	
	Plane pnMidFloor(ptMidFloor, vy);
	_PtG = pnMidFloor.projectPoints(_PtG);
	
	double dTop = vy.dotProduct(ptEndFloor - ptMidFloor);
	double dBottom = vy.dotProduct(ptMidFloor - ptStartFloor);
	
	Point3d arPtDrill[] = {ptMidFloor};
	int nIndex = 1;
	while( vx.dotProduct((ptMidFloor + vx * nIndex * dCenterSpacing) - ptEndFloor) < 0 ){
		arPtDrill.append(ptMidFloor + vx * nIndex * dCenterSpacing);
		arPtDrill.append(ptMidFloor - vx * nIndex * dCenterSpacing);
		nIndex++;
	}

	//mid zone 0
	Point3d ptMidRB = _Beam[0].ptCen();
	
	Line lnX(ptMidFloor + vz * vz.dotProduct(ptMidRB - ptMidFloor), vx);
	arPtDrill = lnX.projectPoints(arPtDrill);
	arPtDrill = lnX.orderPoints(arPtDrill);
	
	Beam arBm[] = elFloor.beam();
	
	Beam arBmVert[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( bm.vecX().isParallelTo(vy) ){
			arBmVert.append(bm);
		}
	}		
	
	arBmVert = vx.filterBeamsPerpendicularSort(arBmVert);
	if( _PtG.length() == 0 ){
		_PtG.append(arPtDrill);
	}
	for( int i=0;i<_PtG.length();i++ ){
		Point3d pt = _PtG[i];
		pt.vis(i);
		
		//Check if ptDrill is a valid position
		int nNrOfCorrections = 0;
		for( int j=0;j<arBmVert.length();j++ ){
			if( nNrOfCorrections == 3 ){
				break;
			}
			Beam bmVert = arBmVert[j];
			Point3d ptMax = bmVert.ptCenSolid() + vy * .5 * bmVert.solidLength();
			Point3d ptMin = bmVert.ptCenSolid() - vy * .5 * bmVert.solidLength();
			
			if( 	abs(vy.dotProduct(ptMax - ptEndFloor)) < U(100) || abs(vy.dotProduct(ptMin - ptEndFloor)) < U(100) ||
				abs(vy.dotProduct(ptMax - ptStartFloor)) < U(100) || abs(vy.dotProduct(ptMin - ptStartFloor)) < U(100) )
			{
				double dDist = vx.dotProduct(pt - bmVert.ptCen());
				double dAllowedDist = U(60);
				if( abs(dDist) < dAllowedDist ){
					if( dDist < 0 ){
						pt -= vx * (U(60) + dDist);
						j -= 3;
					}
					else{
						pt += vx * (U(60) - dDist);
					}
					nNrOfCorrections++;
				}
			}
		}
		
		
		
		Drill drill(pt + vy * dTop, pt - vy * dBottom, .5 * dDiameter);
		int nNrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBmToDrill);
		
		MetalPart mp(pt + vy * dTop, pt - vy * dBottom, .5 * dDiameter);
		dp.draw("trekstang", pt, vy, -vx, 0, 2, _kDevice);
	}
}


#End
#BeginThumbnail


#End
