#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
03.06.2009  -  version 1.0





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Add marker lines
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Only places MarkerLines while using beams, with a specified type, as tool
/// </remark>

/// <version  value="1.00" date="03.06.2009"></version>

/// <history>
/// AS - 1.00 - 03.06.2009 - Pilot version
/// </history>


//Add a filter
// filter beams with beamcode
PropString sFilterBC(0,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
sFBC.makeUpper();
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
	String sTokenBC = sFBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sFBC.find(sTokenBC,0);
	sTokenBC.trimLeft();
	sTokenBC.trimRight();
	arSFBC.append(sTokenBC);
}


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

Display dp(1);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	CoordSys csEl = el.coordSys();
	_Pt0 = csEl.ptOrg();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	Beam arBmAll[] = el.beam();
	Beam arBm[0];
	int arNBmTypeToMark[] = {
		_kDakCenterJoist,
		_kDakLeftEdge,
		_kDakRightEdge,
		_kStud,
		_kSFStudLeft,
		_kSFStudRight,
		_kSFSupportingBeam,
		_kKingStud
	};
	Beam arBmToMark[0];
	for( int i=0;i<arBmAll.length();i++ ){
		Beam bm = arBmAll[i];
		if( arSFBC.find(bm.beamCode().token(0)) == -1 )
			arBm.append(bm);
		if( arNBmTypeToMark.find(bm.type()) != -1 )
			arBmToMark.append(bm);
	}
	
	for( int i=0;i<arBmToMark.length();i++ ){
		Beam bm = arBmToMark[i];//Male beam
		
		Beam arBmT[0];
		arBmT.append(bm.filterBeamsHalfLineIntersectSort(arBm, bm.ptCen(), bm.vecX()));
		arBmT.append(bm.filterBeamsHalfLineIntersectSort(arBm, bm.ptCen(), -bm.vecX()));
		arBmT = bm.filterBeamsCapsuleIntersect(arBmT);
		
	//	Beam arBmT[] = bm.filterBeamsCapsuleIntersect(arBm);
	//	Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(1), TRUE);
		bm.realBody().vis(1);
		bm.vecX().vis(bm.ptCen(), 1);
		bm.vecY().vis(bm.ptCen(), 3);
		bm.vecZ().vis(bm.ptCen(), 150);

		for( int j=0;j<arBmT.length();j++ ){
			Beam bmT = arBmT[j];
			if( bmT.handle() == bm.handle() )
				continue;
			
			Vector3d vxBmT = bmT.vecX();
			Point3d ptMinBmT = bmT.ptRef() + vxBmT * bmT.dLMin();
			Point3d ptMaxBmT = bmT.ptRef() + vxBmT * bmT.dLMax();
			if( (vxBmT.dotProduct(bm.ptCen() - ptMinBmT) * vxBmT.dotProduct(bm.ptCen() - ptMaxBmT)) > 0 )
				continue;
			
			bmT.realBody().vis(2);
			bmT.vecX().vis(bmT.ptCen(), 1);
			bmT.vecY().vis(bmT.ptCen(), 3);
			bmT.vecZ().vis(bmT.ptCen(), 150);
			
			int bIsValidMark = TRUE;
			
			//Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
			//if( bm.vecX().isPerpendicularTo(bmT.vecX()) ){
			//	if( !bm.vecD(vz).isParallelTo(bmT.vecD(vz)) && !bm.vecD(vz).isParallelTo(vz) ){
			//		bIsValidMark = FALSE;
			//	}
			//}
			//else{//beams NOT perpendicular
			//	if( !bm.vecD(vz).isParallelTo(bmT.vecD(vz)) ){
			//		bIsValidMark = FALSE;
			//	}
			//}
			
			if( bIsValidMark ){
				Vector3d vy = el.vecZ().crossProduct(bm.vecX());
				
				Vector3d vNormal = bmT.vecD(bm.vecX());
				Line lnBmX(bm.ptCen(), bm.vecX());
				
				Point3d ptIntersect = lnBmX.intersect(Plane(bmT.ptCen(), vNormal),0);
				if( vNormal.dotProduct(bm.ptCen() - ptIntersect) < 0 ){
					vNormal = -vNormal;
				}
				Vector3d vNormalMark = vNormal;
				
				double d=abs(vNormal.dotProduct(bm.vecX()));
				if( 	abs(vNormal.dotProduct(bm.vecX())) < .99 &&
					abs( bmT.vecZ().dotProduct(bm.vecX()) * bmT.vecY().dotProduct(bm.vecX()) ) > .01
				){
					Point3d ptPnY = ptIntersect - bmT.vecY() * .5 * bmT.dD(bmT.vecY());
					if( bmT.vecY().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
						ptPnY = ptIntersect + bmT.vecY() * .5 * bmT.dD(bmT.vecY());
					}
					Point3d ptIntersectY = lnBmX.intersect(Plane(ptPnY, bmT.vecY()),0);
					
					Point3d ptPnZ = ptIntersect - bmT.vecZ() * .5 * bmT.dD(bmT.vecZ());
					if( bmT.vecZ().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
						ptPnZ = ptIntersect + bmT.vecZ() * .5 * bmT.dD(bmT.vecZ());
					}
					Point3d ptIntersectZ = lnBmX.intersect(Plane(ptPnZ, bmT.vecZ()),0);
									
					if( vNormal.dotProduct(ptIntersectZ - ptIntersectY) < 0 ){
						vNormalMark = bmT.vecZ();
					}
					else{
						vNormalMark = bmT.vecY();
					}
				}
				
				if( vNormal.dotProduct(vNormalMark) < 0 ){
					vNormalMark = -vNormalMark;
				}
				
				Plane pnMark(bmT.ptCen() + vNormalMark * .5 * bmT.dD(vNormalMark), vNormalMark);
				
				Point3d ptBmBot = bm.ptCen() - bm.vecD(vz) * .5 * bm.dD(vz);
				Point3d ptMark1 = ptBmBot - bm.vecD(vy) * .5 * bm.dD(vy);
				Point3d ptMark2 = ptBmBot + bm.vecD(vy) * .5 * bm.dD(vy);
				Point3d ptMark1a = ptMark1 + bm.vecD(vz) * bm.dD(vz);
				Point3d ptMark2a = ptMark2 + bm.vecD(vz) * bm.dD(vz);
				Line lnMark1(ptMark1, bm.vecX());
				Line lnMark1a(ptMark1a, bm.vecX());
				Line lnMark2(ptMark2, bm.vecX());
				Line lnMark2a(ptMark2a, bm.vecX());
				
//				reportNotice("\nElement: "+el.code()+el.number());
//				reportNotice(T("\nNo intersection found for bm: ")+bm.posnum()+T(" & bm: ")+bmT.posnum());
				
				ptMark1 = lnMark1.intersect(pnMark,0);
				ptMark1a = lnMark1a.intersect(pnMark,0);
				ptMark2 = lnMark2.intersect(pnMark,0);
				ptMark2a = lnMark2a.intersect(pnMark,0);
				
				MarkerLine mrk1(ptMark1, ptMark1a, vNormal);
				MarkerLine mrk2(ptMark2, ptMark2a, vNormal);
				bmT.addTool(mrk1);
				bmT.addTool(mrk2);
				
				LineSeg lnSeg1(ptMark1, ptMark1a);
				LineSeg lnSeg2(ptMark2, ptMark2a);
				
				dp.draw(lnSeg1);
				dp.draw(lnSeg2);
			}
		}
	}
}









#End
#BeginThumbnail










#End
