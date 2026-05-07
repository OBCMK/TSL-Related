#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
27.11.2009  -  version 1.3








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Takes care of the mark lines on beams
/// </summary>

/// <insert>
/// Select a set of elements, specify side
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.03" date="27.11.2009"></version>

/// <history>
/// AS - 1.00 - 01.01.2005 -	Pilot version
/// AS - 1.01 - 29.07.2007 -	Solve bug on angled t-connections
/// AS - 1.02 - 02.17.2007 -	Solve bug on normal of marking
/// AS - 1.03 - 27.11.2009 -	Add option to change side of marking
/// </history>

String arSSide[] = {
	T("|Contacting face|"),
	T("|Opposite face|"),
	T("|Outside of element|"),
	T("|Inside of element|")
};
PropString sSide(0, arSSide, T("|Side of marking|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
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

// side of marking
int nSide = arSSide.find(sSide);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	_Pt0 = el.ptOrg();
	Vector3d vz = el.vecZ();
	Beam arBm[] = el.beam();
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];//Male beam
	//	Beam arBmCapsuleIntersect[] = bm.filterBeamsCapsuleIntersect(arBm);
		Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(1), TRUE);
		bm.realBody().vis(1);
		bm.vecX().vis(bm.ptCen(), 1);
		bm.vecY().vis(bm.ptCen(), 3);
		bm.vecZ().vis(bm.ptCen(), 150);

		for( int j=0;j<arBmT.length();j++ ){
			Beam bmT = arBmT[j];
			bmT.realBody().vis(2);
			bmT.vecX().vis(bmT.ptCen(), 1);
			bmT.vecY().vis(bmT.ptCen(), 3);
			bmT.vecZ().vis(bmT.ptCen(), 150);
			
			int bIsValidMark = TRUE;
			//Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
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
						vNormalMark = bmT.vecY();
					}
					else{
						vNormalMark = bmT.vecZ();
					}
				}
				
				if( vNormal.dotProduct(vNormalMark) < 0 ){
					vNormalMark = -vNormalMark;
				}
				
				
				
				Plane pnMark(bmT.ptCen() + vNormalMark * .5 * bmT.dD(vNormalMark), vNormalMark);
							
				Point3d ptMark1 = bm.ptCen() - vy * 0.5 * bm.dD(vy);
				Point3d ptMark2 = bm.ptCen() + vy * 0.5 * bm.dD(vy);
				Line lnMark1(ptMark1, bm.vecX());
				Line lnMark2(ptMark2, bm.vecX());
				
//				reportNotice("\nElement: "+el.code()+el.number());
//				reportNotice(T("\nNo intersection found for bm: ")+bm.posnum()+T(" & bm: ")+bmT.posnum());
				
				ptMark1 = lnMark1.intersect(pnMark,0);
				ptMark2 = lnMark2.intersect(pnMark,0);
				
				if( nSide == 1 )
					vNormal *= -1;
				else if( nSide == 2 )
					vNormal = vz;
				else if( nSide == 3 )
					vNormal = -vz;
				
				Mark mrk(ptMark1, ptMark2, vNormal);
				bmT.addTool(mrk);						
			}
		}
	}
}








#End
#BeginThumbnail









#End
