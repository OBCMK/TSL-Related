#Version 7
#BeginDescription
Deze tsl plaatst los/vast fermacell op de aangegeven wanden.

		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	14.04.2009
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates loose-provide fermacell inside a selected area
/// </summary>

/// <insert>
/// Select a set of elements and an insertion point.
/// </insert>

/// <remark Lang=en>
/// Tsl will insert and move studs if needed
/// </remark>

/// <version  value="1.00" date="14.04.2009"></version>

/// <history>
/// AS - 1.00 - 14.04.2009 - Pilot version
/// </history>

double dEps = Unit(0.1, "mm");


if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	_Pt0 = getPoint(T("Selecteer een punt in de ruimte voor los/vast fermacell"));
	PrEntity ssE(T("Selecteer de wanden om los/vast fermacell op toe te passen"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
_Pt0 += _ZW * _ZW.dotProduct(_Element[0].ptOrg() - _Pt0);
Body bdArea(_Pt0, _XW, _YW, _ZW, U(10000), U(10000), U(3000), 0, 0, 1);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	LineSeg lnSeg = el.segmentMinMax();
	Point3d ptStartEl = lnSeg.ptStart();
	Point3d ptEndEl = lnSeg.ptEnd();
	double dWallLength = abs(vx.dotProduct(ptEndEl - ptStartEl));
	
	Vector3d vPt0(el.ptOrg() - _Pt0);
	if( vPt0.dotProduct(vz) > 0 ){
		//back
		Body bdEl(el.ptOrg() + vz * el.dPosZOutlineBack() + vx * (vx.dotProduct(ptStartEl - el.ptOrg()) - U(100)), vx, vy, vz, dWallLength + U(200), U(6000), U(7000), 1, 0, 1);
		bdArea.subPart(bdEl);
	}
	else{
		//front
		Body bdEl(el.ptOrg() + vz * el.dPosZOutlineFront() + vx * (vx.dotProduct(ptStartEl - el.ptOrg()) - U(100)), vx, vy, vz, dWallLength + U(200), U(6000), U(7000), 1, 0, -1);
		bdArea.subPart(bdEl);
	}
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	int nZoneFermacell;
	
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	Sheet arSh[] = el.sheet();
	Sheet arShBack[0];
	Sheet arShFront[0];
	int nZoneFermacellBack;
	int nZoneFermacellFront;
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		int nZoneIndex = sh.myZoneIndex();
		if( nZoneIndex < 0 ){
			arShBack.append(sh);
			if( sh.material() == "fermacell" )
				nZoneFermacellBack = nZoneIndex;
		}
		else if( nZoneIndex > 0 ){
			arShFront.append(sh);
			if( sh.material() == "fermacell" )
				nZoneFermacellFront = nZoneIndex;
		}
	}
	
	Vector3d vPt0(el.ptOrg() - _Pt0);
	Sheet arShToChange[0];
	if( vPt0.dotProduct(vz) > 0 ){
		//back
		nZoneFermacell = nZoneFermacellBack;
		arShToChange.append(arShBack);
	}
	else{
		//front
		nZoneFermacell = nZoneFermacellFront;
		arShToChange.append(arShFront);
	}
	
	Point3d ptFace = ptEl;
	if( nZoneFermacell < 0 )
		ptFace -= vz * el.zone(0).dH();
	
	PlaneProfile ppNoNail = el.profBrutto(nZoneFermacell);
	bdArea.vis(1);
	int bHasIntersection = ppNoNail.intersectWith(bdArea.extractContactFaceInPlane(Plane(ptFace, vz), U(100)));
	
	if( bHasIntersection ){
		PLine arPlNoNail[] = ppNoNail.allRings();
		int arPlIsRing[] = ppNoNail.ringIsOpening();
		for( int i=0;i<arPlNoNail.length();i++ ){
			PLine plNoNail = arPlNoNail[i];
			int bIsRing = arPlIsRing[i];
			if( bIsRing )
				continue;
			
			ElemNoNail elNoNail(nZoneFermacell, plNoNail);
			el.addTool(elNoNail);
			
			for( int j=0;j<arShToChange.length();j++ ){
				Sheet sh = arShToChange[j];
				Body bdSh = sh.realBody();
				PlaneProfile ppSh = bdSh.extractContactFaceInPlane(Plane(ptFace, vz), U(100));
				ppSh.vis(1);
				//Area before the intersectWith
				double dAreaSh = ppSh.area();
				//Has it intersection
				int bShHasIntersection = ppSh.intersectWith(ppNoNail);
				ppSh.vis(3);
				double d=ppSh.area();
				//Is there a difference in area?
				if( ppSh.area() > U(10) && abs(ppSh.area() - dAreaSh) > U(10) ){
					//Find the point to split
					Point3d ptSplit = ppSh.closestPointTo(sh.ptCen());
					ptSplit = ppNoNail.closestPointTo(ptSplit);
					//Split the sheet
					sh.dbSplit(Plane(ptSplit, vx), U(0));
					reportMessage(TN("|Split applied|"));
					
					//Insert extra studs
					String strScriptName = "GH-Stud"; // name of the script that is inserted by this tsl.
					Vector3d vecUcsX(1,0,0);
					Vector3d vecUcsY(0,1,0);
					Beam lstBeams[0];
					Element lstElements[] = {el};
					Point3d lstPoints[1];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[] = {"A"};
					
					for( int k=-1;k<2;k+=2 ){
						Point3d ptStud = ptSplit + vx * k * .5 * el.dBeamHeight();
						lstPoints[0] = ptStud;
						
						//Create stud
						reportMessage(TN("|Stud created|"));
						TslInst tslStud;
						tslStud.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
					}
				}
			}
		}
	}
}

if( _bOnDebug ){
	Display dpDB(-1);
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		GenBeam arGBm[] = el.genBeam();
	
		for( int i=0;i<arGBm.length();i++ ){
			GenBeam gBm = arGBm[i];
			dpDB.color(gBm.color());
			dpDB.draw(gBm.realBody());
		}
	}
}


#End
#BeginThumbnail

#End
