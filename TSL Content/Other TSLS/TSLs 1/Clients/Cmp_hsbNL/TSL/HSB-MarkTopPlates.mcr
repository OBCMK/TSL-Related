#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.01.2009  -  version 1.5





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.12.2008
* version 1.0: 	Pilot version
* modified by: Yuki Togunaga (yuki@okikikai.com)
* date: 25.12.2008
* version 1.1: 	Add display
* modified by: Anno Sportel (as@hsb-cad.com)
* date: 05.01.2009
* version 1.2: 	Add property for side of beam
*				Very top plates are taken from Group().collectEntities(TRUE, Beam(), _kModelSpace);
* date: 06.01.2009
* version 1.3: 	Add check for double mark lines
*				Only mark topplates which are touching the very topplate
*				Ignore marklines which are equal to the end of the topplate
* date: 07.01.2009
* version 1.4: 	Filter markerlines on outline of TP
* date: 08.01.2009
* version 1.5: 	Do not perform the _kPointInProfile check for the arrow and non-arrow side
* date: 13.01.2009
* version 1.6: 	Assign to zone & zoneCharacter
*
*/

//Script uses mm
double dEps = U(.001,"mm");

//Beamcode topplate
PropString sBmCodeTopPlate(0, "B", T("|Beamcode top plate|"));
//Beamcode very topplate
PropString sBmCodeVeryTopPlate(1, "A", T("|Beamcode very top plate|"));

String arSSide[] = {
	"Arrow side",
	"Non-arrow side",
	"Top",
	"Bottom"
};
PropString sFace(2, arSSide, T("|Face|"));

int arNZone[] = {
	-5,-4,-3,-2,-1,0,1,2,3,4,5
};
PropInt nZone(0, arNZone, T("|Assign to zone|"),5);

String arSZoneCharacter[] = {
	'Z',
	'T',
	'I',
	'J',
	'D',
	'E'
};
PropString sZoneCharacter(3, arSZoneCharacter, T("|Assign to zone character|"),1);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), ElementWallSF());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		//insertion point
		String strScriptName = "HSB-MarkTopPlates"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element el = arSelectedElements[i];
			if( !el.bIsValid() ){
				continue;
			}
			lstEntities[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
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

//Check if there is a valid element present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected element
Element el = (Element)_Entity[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

//Display
Display dp(1);

//CoordSys of element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Face
Vector3d arVFace[] = {
	vzEl,
	-vzEl,
	vyEl,
	-vyEl
};
int nFace = arSSide.find(sFace,0);
Vector3d vFace = arVFace[nFace];

//Plane
Plane pnElY(csEl.ptOrg(), vyEl);

//Beams from element
Beam arBm[] = el.beam();
Entity arAllBmAsEntities[] = Group().collectEntities(TRUE, Beam(), _kModelSpace);

//Get topplates and very-topplates
Beam arBmTopPlate[0];
Beam arBmVeryTopPlate[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	//Only horizontal beams
	if( !bm.vecX().isPerpendicularTo(_ZW) )continue;
	
	String sBmCode = bm.name("beamCode").token(0);
	sBmCode = sBmCode.trimLeft();	sBmCode = sBmCode.trimRight();	sBmCode = sBmCode.makeUpper();

	//Get topplates
	if( sBmCode == sBmCodeTopPlate ){
		arBmTopPlate.append(bm);
	}
}
//...and get very topplates
for( int i=0;i<arAllBmAsEntities.length();i++ ){
	Beam bm = (Beam)arAllBmAsEntities[i];
	//Check if bm is valid
	if( !bm.bIsValid() )continue;
	
	//Only horizontal beams
	if( !bm.vecX().isPerpendicularTo(_ZW) )continue;
	
	String sBmCode = bm.name("beamCode").token(0);
	sBmCode = sBmCode.trimLeft();	sBmCode = sBmCode.trimRight();	sBmCode = sBmCode.makeUpper();

	if( sBmCode == sBmCodeVeryTopPlate ){
		arBmVeryTopPlate.append(bm);
//		bm.realBody().vis(1);
	}
}

//Mark topplates
for( int i=0;i<arBmTopPlate.length();i++ ){
	Beam bmTP = arBmTopPlate[i];
	Body bdTP = bmTP.realBody();
	bdTP.vis(2);
	//CoordSys of this beam
	CoordSys csBmTP = bmTP.coordSys();
	Vector3d vxBmTP = csBmTP.vecX();
	Vector3d vyBmTP = csBmTP.vecY();
	Vector3d vzBmTP = csBmTP.vecZ();
	
	PlaneProfile ppTP = bdTP.shadowProfile(pnElY);
	
	//Extremes of this beam
//	Line lnTPX(bmTP.ptCen(), vxBmTP);
//	Point3d arPtBmTP[] = bdTP.allVertices();
//	Point3d arPtBmTPX[] = lnTPX.orderPoints(arPtBmTP);
//	if( arPtBmTPX.length() == 0 )continue;
	Point3d ptMinTP = bmTP.ptRef() + vxBmTP * bmTP.dLMin();
	Point3d ptMaxTP = bmTP.ptRef() + vxBmTP * bmTP.dLMax();
	
	//Plane with normal aligned with face on beam for marker line
	Plane pnTP(bmTP.ptCen() + vFace * .5 * bmTP.dD(vFace), vFace);
	Plane pnTPHorizontal(bmTP.ptCen() - vyEl * .5 * bmTP.dD(vyEl), vyEl);

	//Filter very topplates with capsule intersection with this topplate
	Beam arBmVTPIntersect[0];
	Body arBdVTPIntersect[0];
	for( int j=0;j<arBmVeryTopPlate.length();j++ ){
		Beam bmVTP = arBmVeryTopPlate[j];
		Body bdVTP = bmVTP.realBody();
		bdVTP.transformBy(-_ZW);
		
		if( bdVTP.hasIntersection(bdTP) ){
			arBmVTPIntersect.append(bmVTP);
			int bBodyModified = bdVTP.intersectWith(bdTP);
			arBdVTPIntersect.append(bdVTP);
		}		
	}// = bmTP.filterBeamsCapsuleIntersect(arBmVeryTopPlate);
	
	//Very top plates with capsule intersection
	LineSeg arExistingLnSeg[0];
	for( int j=0;j<arBmVTPIntersect.length();j++ ){
		Beam bmVTP = arBmVTPIntersect[j];
		Body bdVTP = arBdVTPIntersect[j];
		bmVTP.realBody().vis(3);
		//Plane profile of very top plate
		PlaneProfile ppVTP = bdVTP.shadowProfile(pnElY);
		//All rings of this profile
		PLine arPlRingVTP[] = ppVTP.allRings();
		int arNRingIsOpeningVTP[] = ppVTP.ringIsOpening();
		//find rings which are not opening
		for( int k=0;k<arPlRingVTP.length();k++ ){
			PLine plRingVTP = arPlRingVTP[k];
			//Skip opening
			if( arNRingIsOpeningVTP[k] )continue;
			
			//Vertex points of this PLine
			Point3d arPtVTP[] = plRingVTP.vertexPoints(FALSE);
			if( arPtVTP.length() < 4 )continue;
			
			//Find the line segments that are valid for a markerline
			for( int l=0;l<(arPtVTP.length() - 1);l++ ){
				Point3d ptThis = arPtVTP[l];ptThis.vis(1);
				Point3d ptNext = arPtVTP[l+1];ptNext.vis(2);
				
				//One of the two points must be between extremes of bmTP
				if( !((vxBmTP.dotProduct(ptThis - (ptMinTP + vxBmTP * U(1))) * vxBmTP.dotProduct(ptThis - (ptMaxTP - vxBmTP * U(1)))) < 0 || (vxBmTP.dotProduct(ptNext - (ptMinTP + vxBmTP * U(1))) * vxBmTP.dotProduct(ptNext - (ptMaxTP - vxBmTP * U(1)))) < 0) )
					continue;
				
				//Vector pointing in direction of ptNext; starting in ptThis
				Vector3d vLine(ptNext - ptThis);
				vLine.normalize();
				
				//ignore lines parallel to bmTP.vecX()
				double d1=vLine.dotProduct(vxBmTP);
				if( abs(abs(vLine.dotProduct(vxBmTP)) - 1) < dEps )continue;
				
				//Offset ptNext to get the right line for the right face
				ptThis = ptThis.projectPoint(pnTPHorizontal,0);ptThis.vis(3);
				ptNext = ptNext.projectPoint(pnTPHorizontal,0);ptNext.vis(4);
				ptNext += vyEl * bmTP.dD(vyEl);ptNext.vis(4);
				
				//Project points to face of beam
				ptThis = ptThis.projectPoint(pnTP,0);ptThis.vis(5);
				ptNext = ptNext.projectPoint(pnTP,0);ptNext.vis(6);
				
				//visualize the line segment
				LineSeg lnSeg(ptThis, ptNext);
				int bValidLineSeg = TRUE;
				for( int m=0;m<arExistingLnSeg.length();m++ ){
					LineSeg existingLnSeg = arExistingLnSeg[m];
					Vector3d vThisLineSeg(ptThis - ptNext);
					if( 	vThisLineSeg.isParallelTo(Vector3d(existingLnSeg.ptStart() - existingLnSeg.ptEnd())) && 
						abs(vFace.crossProduct(vThisLineSeg).dotProduct(lnSeg.ptMid() - existingLnSeg.ptMid())) < dEps )
					{
						bValidLineSeg = FALSE;
						break;
					}
				}
				if( 	ppTP.pointInProfile(lnSeg.ptStart()) != _kPointInProfile && 
					ppTP.pointInProfile(lnSeg.ptMid()) != _kPointInProfile && 
					ppTP.pointInProfile(lnSeg.ptEnd()) != _kPointInProfile &&
					nFace > 1 )
				{
					bValidLineSeg = FALSE;
				}
				
				if( !bValidLineSeg )continue;
				arExistingLnSeg.append(lnSeg);
				
				ptThis.vis(5);
				ptNext.vis(4);
				
				lnSeg.vis(3);
				dp.draw(lnSeg);				
						
				//Create and add the markerline
				MarkerLine mkLine(ptThis, ptNext, vFace);
				bmTP.addTool(mkLine);				
			}
		}		
	}
}

assignToElementGroup(el, TRUE, nZone, sZoneCharacter.getAt(0));




#End
#BeginThumbnail






#End
