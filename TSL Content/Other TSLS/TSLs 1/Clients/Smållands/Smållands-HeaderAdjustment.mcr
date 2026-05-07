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
double dHeaderWidth = U(45);

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}

ElementWallSF el = (ElementWallSF)_Element[0];
if( !el.bIsValid() )return;

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Display dp(-1);

//Debug - Preview zones that are important for this tsl.
if( _bOnDebug ){
	int arNValidZones[] = {0};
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

//Change section and copy header if needed
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( bm.type() == _kHeader && bm.dD(vz) != dHeaderWidth ){
		bm.setD(vz, dHeaderWidth);
		Beam bmSecondHeader = bm.dbCopy();
		arBm.append(bmSecondHeader);
		
		bm.transformBy( vz * .5 * (el.zone(0).dH() - dHeaderWidth) );
		bmSecondHeader.transformBy( -vz * .5 * (el.zone(0).dH() - dHeaderWidth) );		
	}
}
	

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( bm.vecX().isPerpendicularTo(vx) ){
		for( int j=0;j<arBm.length();j++ ){
			Beam bmHeader = arBm[j];
			
			if( bmHeader.type() == _kHeader ){
				Body bdBmHeader = bmHeader.envelopeBody();
				Body bdBm = bm.envelopeBody();
				if( bdBmHeader.intersectWith(bdBm) ){
					Point3d ptBmCut = bdBmHeader.ptCen();
					int nSide = 1;//Front
					if( vz.dotProduct(ptBmCut - bm.ptCen()) < 0 ){
						nSide = -1;//Back
					}
					double dXBdBmHeader = bdBmHeader.lengthInDirection(vx);
					double dYBdBmHeader = bdBmHeader.lengthInDirection(vy);
					double dZBdBmHeader = bdBmHeader.lengthInDirection(vz);
					ptBmCut = ptBmCut - vz * nSide * .5 * dZBdBmHeader - vy * .5 * dYBdBmHeader;
					BeamCut bmCut(ptBmCut, vx, vy, vz, 2*dXBdBmHeader, 2*dYBdBmHeader, 2*dZBdBmHeader, 0, 1, nSide);
					bm.addTool(bmCut);
				}
			}
		}
	}
}

assignToElementGroup(el,TRUE,0,'Z');




#End
#BeginThumbnail



#End
