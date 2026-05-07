#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
23.02.2010  -  version 1.6
































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.06" date="23.02.2010"></version>

/// <history>
/// 1.00 - 29.12.2009 - 	Pilot version
/// 1.01 - 04.01.2010 - 	Reposition the indentification text
/// 1.02 - 12.01.2010 - 	Correct face for beams which are aligned with world Z; touching beams marking extended
/// 1.03 - 13.01.2010 - 	Use vIdentifier to find left and right point; add property for minimum required beam length for marking
/// 1.04 - 18.01.2010 - 	Add properties for orientation and position.
/// 1.05 - 19.01.2010 - 	Update face for identification on wall elements
/// 1.06 - 23.02.2010 - 	Marking face is kept in memory
/// </hsitory>

double dEps = Unit(0.1, "mm");

String arSSide[] = {
	T("|Contacting face|"),
	T("|Opposite face|"),
	T("|Outside of element|"),
	T("|Inside of element|")
};
PropString sSide(0, arSSide, T("|Side of marking|"),3);

PropDouble dMinimumLengthForID(0, U(500), T("|Minimum required beam length for ID|"));

String arSPosition[] = {T("|Bottom|"), T("|Center|"), T("|Top|")};
int arNPosition[] = {_kBottom, _kCenter, _kTop};
PropString sPositionX(1, arSPosition, T("|X-Position|"),1);
PropString sPositionY(2, arSPosition, T("|Y-Position|"),1);
 
int arNOrientation[] = {0,1,2,3,4,5};
PropInt nOrientation(0, arNOrientation, T("|Text orientation|"),0);

double dTextHeightMarker = 0;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "HZ-Marker"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
		
			lstElements[0] = el;
				
			// remove previously inserted tsls
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

// side of marking
int nSide = arSSide.find(sSide,3);
int nXPos = arNPosition[arSPosition.find(sPositionX,1)];
int nYPos = arNPosition[arSPosition.find(sPositionY,1)];

// selected element
Element el = _Element[0];
ElementRoof elRf = (ElementRoof)el;
ElementWallSF elWallSf = (ElementWallSF)el;
// coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

Vector3d vVertical = _ZW;
Vector3d vHorizontal = _ZW.crossProduct(vxEl);

// assign to element.. element tooling layer
assignToElementGroup(el, TRUE, 0, 'T');

// beams
Beam arBm[] = el.beam();
Beam arBmVerticalSorted[] = vxEl.filterBeamsPerpendicularSort(arBm);
Vector3d vIdentifierElement = (vxEl + vyEl);
if( arBmVerticalSorted.length() > 0 ){
	Beam bmFirst = arBmVerticalSorted[0];
	Beam bmLast = arBmVerticalSorted[arBmVerticalSorted.length() -1];
	
	if( bmLast.solidLength() < bmFirst.solidLength() )
		vIdentifierElement = (-vxEl + vyEl);
}
vIdentifierElement.normalize();

String arSBmCodeTouchingBeams[] = {
	"HRO",
	"DRO"
};
Beam arBmTouching[0];

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];//Male beam
	String sBmCode = bm.beamCode().token(0);
	
	Vector3d vIdentifier = bm.vecX();
	if( vIdentifierElement.dotProduct(vIdentifier) < 0 )
		vIdentifier *= -1;
		
	Body bdBm = bm.envelopeBody(FALSE, TRUE);
	bdBm.vis(1);
	Line lnBmX(bm.ptCen(), vIdentifier);
	Point3d arPtExtremes[] = bdBm.intersectPoints(lnBmX);
	if( arPtExtremes.length() < 2 )
		continue;
	Point3d ptLeft = arPtExtremes[0];
	Point3d ptRight = arPtExtremes[arPtExtremes.length() - 1];
	double dBdSize = U(1);
	Body bdLeft(ptLeft, vIdentifier, bm.vecY(), bm.vecZ(), dBdSize, dBdSize, dBdSize, -1, 0, 0);
	Body bdRight(ptRight, vIdentifier, bm.vecY(), bm.vecZ(), dBdSize, dBdSize, dBdSize, 1, 0, 0);
	bdLeft.vis(1);
	bdRight.vis(4);
	
	//Beam arBmCapsuleIntersect[] = bm.filterBeamsCapsuleIntersect(arBm);
	Beam arBmT[0];
	Beam arBmNotThis[] = bm.filterGenBeamsNotThis(arBm);
	for( int j=0;j<arBmNotThis.length();j++ ){
		Beam bmNotThis = arBmNotThis[j];
		if( bmNotThis.vecX().isParallelTo(bm.vecX()) )
			continue;
		
		Body bdBmNotThis = bmNotThis.envelopeBody(FALSE, TRUE);
		bdBmNotThis.vis(3);
		if( bdLeft.hasIntersection(bdBmNotThis) || bdRight.hasIntersection(bdBmNotThis) )
			arBmT.append(bmNotThis);
	}
	
	//Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(1), TRUE);
//	bm.realBody().vis(1);
	bm.vecX().vis(bm.ptCen(), 1);
	bm.vecY().vis(bm.ptCen(), 3);
	bm.vecZ().vis(bm.ptCen(), 150);
	
	if( arSBmCodeTouchingBeams.find(sBmCode) != -1 )
		arBmTouching.append(bm);

	Vector3d vFace;
	for( int j=0;j<arBmT.length();j++ ){
		Beam bmT = arBmT[j];
		bmT.realBody().vis(2);
		bmT.vecX().vis(bmT.ptCen(), 1);
		bmT.vecY().vis(bmT.ptCen(), 3);
		bmT.vecZ().vis(bmT.ptCen(), 150);
		
		int bIsValidMark = TRUE;
		//Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
		if( bm.vecX().isPerpendicularTo(bmT.vecX()) ){
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) && !bm.vecD(vzEl).isParallelTo(vzEl) ){
				bIsValidMark = FALSE;
			}
		}
		else{//beams NOT perpendicular
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) ){
				bIsValidMark = FALSE;
			}
		}
		
		if( bIsValidMark ){
			Vector3d vy = vzEl.crossProduct(bm.vecX());
			
			Vector3d vNormal = bmT.vecD(bm.vecX());
			Line lnBmX(bm.ptCen(), bm.vecX());
			
			Point3d ptIntersect = lnBmX.intersect(Plane(bmT.ptCen(), vNormal),0);
			if( vNormal.dotProduct(bm.ptCen() - ptIntersect) < 0 ){
				vNormal = -vNormal;
			}

			Vector3d vNormalMark = vNormal;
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
			
//			reportNotice("\nElement: "+el.code()+el.number());
//			reportNotice(T("\nNo intersection found for bm: ")+bm.posnum()+T(" & bm: ")+bmT.posnum());
			
			ptMark1 = lnMark1.intersect(pnMark,0);
			ptMark2 = lnMark2.intersect(pnMark,0);
			
			if( nSide == 1 )
				vNormal *= -1;
			else if( nSide == 2 )
				vNormal = vzEl;
			else if( nSide == 3 )
				vNormal = -vzEl;
			
			vFace = bm.vecD(vNormal);
			
			if( elRf.bIsValid() && (nSide == 2 || nSide == 3) ){
				if( (abs(bmT.vecD(vVertical).dotProduct(vVertical)) - 1) > dEps )
					continue;
	
				if( bmT.dD(vVertical) < bmT.dD(vHorizontal) ){
					if( nSide == 2 )
						vFace = -vHorizontal;
					else if( nSide == 3 )
						vFace = vHorizontal;
				}
				else{
					if( nSide == 2 )
						vFace = vVertical;
					else if( nSide == 3 )
						vFace = -vVertical;
				}				
			}
		
			Mark mrk(ptMark1, ptMark2, vFace, bm.label());
			mrk.setTextHeight(dTextHeightMarker);
			
			bmT.addTool(mrk);						
		}
	}
	
	double dOffset = U(400);
	if( bm.vecX().isParallelTo(vxEl) )
		dOffset = U(200);
		
	Point3d ptIdentity = ptRight - vIdentifier * dOffset;

	if( vFace == Vector3d(0,0,0) ){
		vFace = -vzEl;

		if( elRf.bIsValid() ){
			if( (nSide == 2 || nSide == 3) ){
				if( (abs(bm.vecD(vVertical).dotProduct(vVertical)) - 1) > dEps )
					continue;
			
				if( bm.dD(vVertical) < bm.dD(vHorizontal) ){
					if( nSide == 2 )
						vFace = -vHorizontal;
					else if( nSide == 3 )
						vFace = vHorizontal;
				}
				else{
					if( nSide == 2 )
						vFace = vVertical;
					else if( nSide == 3 )
						vFace = -vVertical;
				}
			}
		}
		if( elWallSf.bIsValid() ){
			if( nSide == 2 )
				vFace = vzEl;
		}
	}
	
	if( bm.solidLength() > dMinimumLengthForID ){
		Mark markIdentity(ptIdentity, vFace, projectNumber() + "-" + el.number() + "/"+ bm.label());
		markIdentity.suppressLine();
		markIdentity.setTextHeight(dTextHeightMarker);
		markIdentity.setTextPosition(nXPos, nYPos, nOrientation);
		bm.addTool(markIdentity);
	}
	
	// mark touching beams
	for( int j=0;j<arBmTouching.length();j++ ){
		Beam bmTouching = arBmTouching[j];
		Body bdBmTouching = bmTouching.envelopeBody(FALSE, TRUE);
		
		Body bdBmTouchingZ = bdBmTouching;
		bdBmTouchingZ.transformBy(vzEl);
				
		// line, used to sort the points of the intersecting body
		Line lnBmTouching(bmTouching.ptCen(), bmTouching.vecX());
		
		Beam arBmNotThis[] = bmTouching.filterGenBeamsNotThis(arBm);
		for( int k=0;k<arBmNotThis.length();k++ ){
			Beam bmNotThis = arBmNotThis[k];
			Body bdBmNotThis = bmNotThis.envelopeBody(FALSE, TRUE);
			
			if( !bmNotThis.vecX().isPerpendicularTo(bmTouching.vecX()) )
				continue;
			
			if( bdBmNotThis.hasIntersection(bdBmTouchingZ) ){
				int intersected = bdBmNotThis.intersectWith(bdBmTouchingZ);
				// get all the vertices of the intersecting body and calculate the extremes in the bmTouching.vecX() direction.
				// these extreme points are the marking positions
				Point3d arPtBd[] = bdBmNotThis.allVertices();
				Point3d arPtBdX[] = lnBmTouching.projectPoints(arPtBd);				
				arPtBdX = lnBmTouching.orderPoints(arPtBdX, U(1));
				
				// must find at least 2 points
				if( arPtBdX.length() < 2 )
					continue;
				Point3d ptMark2 = arPtBdX[0];
				Point3d ptMark1 = arPtBdX[arPtBdX.length() - 1];
				Mark mrk(ptMark1, ptMark2, -vzEl, bmNotThis.label());
				mrk.setTextHeight(dTextHeightMarker);
			
				bmTouching.addTool(mrk);
			}
		}
	}
}








#End
#BeginThumbnail







#End
