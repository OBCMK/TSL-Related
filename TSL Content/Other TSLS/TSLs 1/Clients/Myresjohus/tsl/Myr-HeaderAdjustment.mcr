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
Beam arBmTop[] = vz.filterBeamsPerpendicularSort(arBm); 
//Point3d pTop();
double TopHeigth(1000000);

for( int i=0;i<arBmTop.length();i++ ){
	Beam BmTop = arBmTop[i];
     if ( (BmTop.name("type").token(0) == "SF Top Plate" )&&(BmTop.dL()>500)) {
    		Point3d pTop = BmTop.ptCen()-0.5*BmTop.dW()*vy ;
		if (TopHeigth>pTop.Z()){
		  		TopHeigth=pTop.Z();
     	}
	}
	//i=arBmTop.length()+1;
}





String arSBmGrade[] = {"Del-Regel", "Regel"};

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( arSBmGrade.find(bm.name("grade").token(0)) != -1 ){
		for( int j=0;j<arBm.length();j++ ){
			Beam bmHeader = arBm[j];
			
			if( bmHeader.name("grade").token(0) == "Bärlina" ){
				//moving header
					Point3d pTopHeader = bmHeader.ptCen()+0.5*bmHeader.dH()*vy;
					pTopHeader.vis(3);
					bmHeader.transformBy(vy *(TopHeigth-pTopHeader.Z() ));

				Body bdBmHeader = bmHeader.envelopeBody();
				Body bdBm = bm.envelopeBody();
				
				if( bdBmHeader.intersectWith(bdBm) ){
					Point3d ptBmCut = bdBmHeader.ptCen();
					int nSide = 1;//Front
					if( vz.dotProduct(ptBmCut - bm.ptCen()) < 0 ){
						nSide = -1;//Back
					}
					
					
					//integrate tooling
					double dXBdBmHeader = bdBmHeader.lengthInDirection(vx);
					double dYBdBmHeader = bdBmHeader.lengthInDirection(vy);
					double dZBdBmHeader = bdBmHeader.lengthInDirection(vz);
					ptBmCut = ptBmCut - vz * nSide * .5 * dZBdBmHeader - vy * .5 * dYBdBmHeader;
					BeamCut bmCut(ptBmCut, vx, vy, vz, 2*dXBdBmHeader, dYBdBmHeader, 2*dZBdBmHeader, 0, 1, nSide);
					bm.addToolStatic(bmCut);
					//ptBmCut.vis(2);
				//	pTop.vis(1);
					
				}
			}
		}
	}
}
eraseInstance();




#End
#BeginThumbnail


#End
