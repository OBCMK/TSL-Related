#Version 7
#BeginDescription
This TSL changes the supporting beams in a way that the header fits in.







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
double dEps = U(0.01,"mm");
PropDouble dMaxShLength(0,U(4200),T("Maximum split length"));

String arSType[] = {"CA", "CB", "CC", "CF"};
PropString sType(0, arSType, T("Type"));

PropDouble dMinimumAllowedLength(1, U(96),T("Minimum allowed length"));

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	showDialogOnce("|_Default|");
	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}

ElementWallSF el = (ElementWallSF)_Element[0];
if( !el.bIsValid() )return;

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Debug - Preview zones that are important for this tsl.
if( _bOnDebug ){
	int arNValidZones[] = {2};
	GenBeam arGBm[] = el.genBeam();
	Display dp(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( arNValidZones.find(gBm.myZoneIndex()) != -1 ){
			dp.color(gBm.color());
			dp.draw(gBm.realBody());
		}
	}
}

Beam arBm[] = el.beam();
Sheet arSh[] = el.sheet();
Sheet arShZn02[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() == 2 ){
		arShZn02.append(sh);
	}
}

double arDDistanceExtraSpikRegelOverOpening[0];
double arDOffsetWidthExtraSpikRegelOverOpening[0];

double arDDistanceExtraSpikRegelUnderOpening[0];
double arDOffsetWidthExtraSpikRegelUnderOpening[0];

if( sType == "CA" ){
	arDDistanceExtraSpikRegelOverOpening.append(U(123));
	arDOffsetWidthExtraSpikRegelOverOpening.append(U(-23));

	arDDistanceExtraSpikRegelUnderOpening.append(U(8));
	arDOffsetWidthExtraSpikRegelUnderOpening.append(U(-23));
}
else if( sType == "CB" || sType == "CC"){
	arDDistanceExtraSpikRegelOverOpening.append(U(155));
	arDOffsetWidthExtraSpikRegelOverOpening.append(U(100));

	arDDistanceExtraSpikRegelUnderOpening.append(U(8));
	arDOffsetWidthExtraSpikRegelUnderOpening.append(U(100));

	arDDistanceExtraSpikRegelUnderOpening.append(U(148));
	arDOffsetWidthExtraSpikRegelUnderOpening.append(U(-23));
}
else if( sType == "CF" ){
	arDDistanceExtraSpikRegelOverOpening.append(U(80));
	arDOffsetWidthExtraSpikRegelOverOpening.append(U(50));

	arDDistanceExtraSpikRegelUnderOpening.append(U(8));
	arDOffsetWidthExtraSpikRegelUnderOpening.append(U(50));
}
else if( sType == "CL" ){
}
else{
}

Sheet arShNew[0];
Opening arOp[] = el.opening();
Point3d ptCenterZone02 = el.ptOrg() + el.vecZ() * (el.zone(1).dH() + .5 * el.zone(2).dH());
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
		
	PLine plOp = op.plShape();
	PlaneProfile ppOp(plOp);
	ppOp.shrink(dEps);
	PLine arPlOp[] = ppOp.allRings();
	if( arPlOp.length() == 0 )return;
	plOp = arPlOp[0];
	Body bdOp(plOp,vz);
		
	Point3d ptOpening = bdOp.ptCen();
	
	double dWidth = bdOp.lengthInDirection(vx) + el.dBeamHeight();
	double dOpY = bdOp.lengthInDirection(vy);
	
	String sModule;
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		
		if( bm.module() != "" ){
			if( abs(el.vecX().dotProduct(bm.ptCen() - ptOpening)) < (.5 * dWidth + el.dBeamHeight()) ){
				sModule = bm.module();
				break;
			}
		}	
	}

	if( sModule != "" ){
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			if( bm.module() == sModule ){
				bdOp.addPart(arBm[j].envelopeBody());
			}
		}
	}
	bdOp.vis(i);
	Point3d arPtOp[] = bdOp.allVertices();
	Line lnX(el.ptOrg(), el.vecX());		
	arPtOp = lnX.orderPoints(arPtOp);
	
	if( arPtOp.length() == 0 )return;

	dWidth = el.vecX().dotProduct(arPtOp[arPtOp.length() - 1] - arPtOp[0]);

	int nColor = 1;
	String sMaterial = "Spikregel";
	
	Point3d arPtSh[0];
	double arDShX[0];
	double arDShY[0];
	double arDShZ[0];
	int arNColor[0];
	String arSMaterial[0];
	
	if( sType == "CA" ){
		for( int j=0;j<arShZn02.length();j++ ){
			Sheet sh = arShZn02[j];
		
			Body bdSh = sh.realBody();
			ptCenterZone02 = bdSh.ptCen();
			Point3d ptShMin = bdSh.ptCen() - vx * .5 * bdSh.lengthInDirection(vx);
			Point3d ptShMax = bdSh.ptCen() + vx * .5 * bdSh.lengthInDirection(vx);
			if( (vx.dotProduct(ptOpening - ptShMin) * vx.dotProduct(ptOpening - ptShMax)) < 0 ){
				Point3d ptSplit = sh.ptCen() + vx * vx.dotProduct(ptOpening - bdSh.ptCen());
				arShZn02.append(sh.dbSplit(Plane(ptSplit,vx), dWidth + 2 * U(-23)));
				arPtSh.append(ptSplit);
				arDShX.append(dWidth + 2 * U(-23));
				arDShY.append(bdSh.lengthInDirection(vy));
				arDShZ.append(bdSh.lengthInDirection(vz));
			}
		}
	}
	
	for( int j=0;j<arDDistanceExtraSpikRegelOverOpening.length();j++ ){
		double dDistanceExtraSpikRegelOverOpening = arDDistanceExtraSpikRegelOverOpening[j];
		double dOffsetWidthExtraSpikRegelOverOpening = arDOffsetWidthExtraSpikRegelOverOpening[j];
		arPtSh.append( ptOpening + vy * (.5 * dOpY + dDistanceExtraSpikRegelOverOpening + .5 * U(70)) + vz * vz.dotProduct(ptCenterZone02 - ptOpening) );
		arDShX.append(dWidth + 2 * dOffsetWidthExtraSpikRegelOverOpening);
		arDShY.append(U(70));
		arDShZ.append(U(24));
	}
	if( op.openingType() != _kDoor && dOpY <  U(2000)){
		for( int j=0;j<arDDistanceExtraSpikRegelUnderOpening.length();j++ ){
			double dDistanceExtraSpikRegelUnderOpening = arDDistanceExtraSpikRegelUnderOpening[j];
			double dOffsetWidthExtraSpikRegelUnderOpening = arDOffsetWidthExtraSpikRegelUnderOpening[j];
			arPtSh.append( ptOpening - vy * (.5 * dOpY + dDistanceExtraSpikRegelUnderOpening + .5 * U(70)) + vz * vz.dotProduct(ptCenterZone02 - ptOpening) );
			arDShX.append(dWidth + 2 * dOffsetWidthExtraSpikRegelUnderOpening);
			arDShY.append(U(70));
			arDShZ.append(U(24));
		}
	}
	
	for( int j=0;j<arPtSh.length();j++ ){
		Point3d pt = arPtSh[j];
		Sheet sh;
		double dShX = arDShX[j];
		double dShY = arDShY[j];
		double dShZ = arDShZ[j];
		sh.dbCreate(pt, vy, vx, vz, dShY, dShX, dShZ, 0, 0, 0);
		sh.setColor(nColor);
		sh.setMaterial(sMaterial);
		sh.assignToElementGroup(el,TRUE,2,'Z');
		arShZn02.append(sh);
		arShNew.append(sh);
		pt.vis(j);
	}
}

for( int i=0;i<arShNew.length();i++ ){
	Sheet sh = arShNew[i];
	if( !sh.bIsValid() )continue;
	
	for( int j=0;j<arShNew.length();j++ ){
		if( j==i )continue;
		Sheet shToCheckOn = arShNew[j];
		
		if( sh.realBody().hasIntersection(shToCheckOn.realBody()) ){
			sh.dbJoin(shToCheckOn);
			arShNew[j] = Sheet();
			i = 0;
		}
	}
}

Beam arBmVert[] = vx.filterBeamsPerpendicularSort(arBm);
arSh.setLength(0);
arSh.append(el.sheet());
for( int i=0;i<arShZn02.length();i++ ){
	Sheet sh = arShZn02[i];
	Body bdSh = sh.realBody();
	double dShX = bdSh.lengthInDirection(vx);
		
	if( dShX > dMaxShLength ){
		Point3d ptShMin = bdSh.ptCen() - vx * .5 * bdSh.lengthInDirection(vx);
		Point3d ptSplit = ptShMin + vx * dMaxShLength;
		for( int j=(arBmVert.length()-1);j>-1;j-- ){
			Beam bmVert = arBmVert[j];
			Point3d ptBmMin = bmVert.ptRef() + bmVert.vecX() * bmVert.dLMin();
			Point3d ptBmMax = bmVert.ptRef() + bmVert.vecX() * bmVert.dLMax();
			if( (vy.dotProduct((ptBmMin - bmVert.vecX() * el.dBeamHeight()) - ptSplit) * vy.dotProduct((ptBmMax + bmVert.vecX() * el.dBeamHeight()) - ptSplit)) > 0 ) continue;
				
			double dDist = vx.dotProduct(bmVert.ptCen() - ptSplit);
			if( dDist < 0 ){
				ptSplit += vx * dDist;
				break;
			}
		}
		arShZn02.append(sh.dbSplit(Plane(ptSplit,-vx),0));
	}
	else{
	}
}


for( int j=0;j<arShZn02.length();j++ ){
	Sheet sh = arShZn02[j];
	Body bdSh = sh.realBody();
	if( bdSh.lengthInDirection(el.vecX()) < dMinimumAllowedLength ){
		sh.dbErase();
	}
}

eraseInstance();
















#End
#BeginThumbnail








#End
