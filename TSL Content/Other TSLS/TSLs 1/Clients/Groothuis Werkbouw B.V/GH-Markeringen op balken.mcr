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


if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		_Element.append( ssE.elementSet() );
	}
	return;
}


if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	Vector3d vz = el.vecZ();
	Beam arBm[] = el.beam();
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];//Male beam
		Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(0.1), TRUE);
		
		for( int j=0;j<arBmT.length();j++ ){
			Beam bmT = arBmT[j];
			int bIsValidMark = TRUE;
			Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
			if( bm.vecX().isPerpendicularTo(bmT.vecX()) ){
				if( !bm.vecD(vz).isParallelTo(bmT.vecD(vz)) && !bm.vecD(vz).isParallelTo(vz) ){
					bIsValidMark = FALSE;
				}
			}
			else{//beams NOT perpendicular
				if( !bm.vecD(vz).isParallelTo(bmT.vecD(vz)) ){
					bIsValidMark = FALSE;
				}
			}
			
			if( bIsValidMark ){
				Vector3d vy = el.vecZ().crossProduct(bm.vecX());
				Vector3d vNormal = bmT.vecY();
				Line lnBmX(bm.ptCen(), bm.vecX());
				Vector3d vecBmT = bmT.vecY();
				if( bmT.vecY().isPerpendicularTo(bm.vecX()) ){
					vecBmT = bmT.vecZ();
				}
				
				Point3d ptIntersect = lnBmX.intersect(Plane(bmT.ptCen(), vecBmT),0);
				if( bmT.vecY().dotProduct(bm.ptCen() - ptIntersect) < 0 ){
					vNormal = -vNormal;
				}				
				
				Plane pnMark(ptIntersect + vNormal * 0.5 * bmT.dD(vNormal), vNormal);
				
				Point3d ptMark1 = bm.ptCen() - vy * 0.5 * bm.dD(vy);
				Point3d ptMark2 = bm.ptCen() + vy * 0.5 * bm.dD(vy);
				Line lnMark1(ptMark1, bm.vecX());
				Line lnMark2(ptMark2, bm.vecX());
				
//				reportNotice("\nElement: "+el.code()+el.number());
//				reportNotice(T("\nNo intersection found for bm: ")+bm.posnum()+T(" & bm: ")+bmT.posnum());
				
				ptMark1 = lnMark1.intersect(pnMark,0);
				ptMark2 = lnMark2.intersect(pnMark,0);
				
				Mark mrk(ptMark1, ptMark2, vNormal);
				bmT.addTool(mrk);						
			}
		}
	}
}





#End
#BeginThumbnail






#End
