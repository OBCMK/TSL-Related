#Version 7
#BeginDescription
Deze tsl draait de oriëntatie van de klossen tussen de overstekklossen in het zijdetail om. De lengte van de klossen loopt na uitvoeren van deze tsl van de goot naar de nok.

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
//Script uses mm.
double dEps = U(0.01,"mm");

//Beams to replace have beamcode: OK.
PropString sBmCode(0,"OK",T("Balkcode van de klossen"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialogOnce();	
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

	//Vectors
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	//Beams
	Beam arBm[] = el.beam();

	for( int i=0;i<arBm.length();i++ ){
		Beam bm2Replace = arBm[i];
		if( bm2Replace.name("beamCode").token(0) == sBmCode ){
			Point3d ptInsert = bm2Replace.ptCen();
			Beam bmNew;
			bmNew.dbCreate(ptInsert, vy, -vx, vz, U(100), bm2Replace.solidLength(), bm2Replace.dD(vz));
			bmNew.setType(bm2Replace.type());
			bmNew.setLabel(bm2Replace.label());
			bmNew.setSubLabel(bm2Replace.subLabel());
			bmNew.setSubLabel2(bm2Replace.subLabel2());
			bmNew.setGrade(bm2Replace.grade());
			bmNew.setInformation(bm2Replace.information());
			bmNew.setMaterial(bm2Replace.material());
			bmNew.setBeamCode(bm2Replace.beamCode());
			bmNew.setName(bm2Replace.name());
			bmNew.setModule(bm2Replace.module());
			bmNew.setHsbId(bm2Replace.hsbId());
			bmNew.setColor(bm2Replace.color());
			
			bmNew.assignToElementGroup(el,TRUE,0,'Z');
		
			bm2Replace.dbErase();
		
			Line ln(ptInsert, vy);
			int bTopSet = FALSE;
			int bBottomSet = FALSE;
			double dTop;
			double dBottom;
			Beam bmTop;
			Beam bmBottom;
			for( int j=0;j<arBm.length();j++ ){
				Beam bm = arBm[j];
			
				//Exclude a couple of beams
				if( 	bm.name("beamCode").token(0) == sBmCode ||
					bm.vecX().isParallelTo(vy) ||
					bm.bIsDummy() )continue;
			
				if( vz.dotProduct(el.ptOrg() - bm.ptCen()) > el.zone(0).dH() )continue;			
				Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
			
				Vector3d vNormalPlane(bm.vecD(vy));
				Plane pnBm(bm.ptCen(), vNormalPlane);
				Point3d ptIntersect = ln.intersect(pnBm, 0);
				if( (bm.vecX().dotProduct(ptMin - ptIntersect) * bm.vecX().dotProduct(ptMax - ptIntersect)) > 0 )continue;
			
				double dDist = vy.dotProduct(ptIntersect - ptInsert);
				if( dDist>0 ){
					if( !bTopSet ){
						dTop = dDist;
						bmTop = bm;
						bTopSet = TRUE;
					}
					else{
						if( (dTop-dDist) > dEps ){
							dTop = dDist;
							bmTop = bm;
						}
					}
				}
				else{
					if( !bBottomSet ){
						dBottom = dDist;
						bmBottom = bm;
						bBottomSet = TRUE;
					}
					else{
						if( (dDist-dBottom) > dEps ){
							dBottom = dDist;
							bmBottom = bm;
						}
					}
				}
					
			}
			bmNew.stretchDynamicTo(bmTop);
			bmNew.stretchDynamicTo(bmBottom);
		}
	}
}	

eraseInstance();

#End
#BeginThumbnail


#End
