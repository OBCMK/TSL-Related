#Version 7
#BeginDescription










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 051006 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060111 (v1.1)
* Change: Mill supportingpost into rafters.
*
* Revised: Anno Sportel 060125 (v1.2)
* Change: Assign sheets to specific zone.
*
* Revised: Anno Sportel 060130 (v1.3)
* Change: Add beamcode to "kreupele stijl": "KRPST-1/2"
*
* Revised: Anno Sportel 060130 (v1.4)
* Change: Add label to inner sheet: "KREUPELE STIJL-BINNENPLAAT"
*
*/

Unit(1,"mm");
double dEps = U(0.1);

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
}
if(_Element.length()==0){eraseInstance(); return;}
Element el = _Element[0];

String arSFinal[] = {T("Ja"),T("Nee")};
int arTrueFalse[] = {TRUE, FALSE};
PropString sFinal(0, arSFinal, T("Maak kreupele stijl definitief"),1);
int bIsFinal = arTrueFalse[arSFinal.find(sFinal,1)];

PropDouble dHeight(0,U(600), T("Hoogte (=afstand tot vloer)"));

String arSType[] = {T("naar binnen"), T("naar buiten")};
int arNType[] = {0,1};
PropString sType(1, arSType, T("Type kreupele stijl"),1);
int nType = arNType[arSType.find(sType,1)];

PropDouble dAngle(1,U(25), T("Hoek tov staande stijl"));
if( nType == 1 ){
	dAngle.set(0);
}

PropDouble dPlay(2, U(10), T("Speling tussen onderregel en anker"));

PropDouble dHPost(3, el.dBeamHeight(), T("Dikte stijl"));
dHPost.setReadOnly(TRUE);
PropDouble dWPost(4, el.dBeamWidth(), T("Breedte stijl"));
dWPost.setReadOnly(TRUE);

PropDouble dWPlate(5, U(48), T("Breedte muurplaat"));
PropDouble dHPlate(6, U(95), T("Hoogte muurplaat"));

PropDouble dWEndRail(7, U(89), T("Breedte eindregel"));
PropDouble dHEndRail(8, U(37), T("Hoogte eindregel"));

PropDouble dWBacking(9, U(48), T("Breedte vullat"));
PropDouble dHBacking(10, U(21), T("Hoogte vullat"));

PropDouble dTStrip(11, U(9), T("Dikte strook"));

PropDouble dHSupportingPost(12, el.dBeamHeight(), T("Dikte afsteunstijl"));
dHSupportingPost.setReadOnly(TRUE);
PropDouble dWSupportingPost(13, el.dBeamWidth(), T("Breedte afsteunstijl"));
dWSupportingPost.setReadOnly(TRUE);

PropDouble dTCoverPlate(14, U(12), T("Dikte schetsplaat"));

PropDouble dTAnchor(15, U(10), T("Dikte anker"));

PropDouble dDepthBCut(16, U(10), T("Diepte frees in sporen"));

double dTBackSheet = el.zone(-1).dH();

double dEdge = U(10);

if(_bOnInsert){
  showDialogOnce("_Default");
  return;
}

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                          Define vectors and calculate insertion points

//Find beam used as reference for knee rafter
Beam arBm[] = el.beam();

String sBmCodeKneeRafter = "KRS-1";

Beam bmRef;
double dLength;
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.name("beamcode").token(0) == sBmCodeKneeRafter ){
		//Knee rafter found
		_Pt0 = bm.ptCen() + el.vecX() * el.vecX().dotProduct(el.ptOrg() - bm.ptCen());
		dLength = bm.solidLength();
		bmRef = bm;
		break;
	}
}
if( dLength == 0 ){ eraseInstance(); return; }
_Pt0.vis(110);

Vector3d vxSupportingPost = _ZW;
Vector3d vxExtraPost = el.vecZ();
Point3d ptEndRail = _Pt0 - vxSupportingPost * (dHeight - (dTAnchor + dPlay + dHEndRail));
if( nType == 0 ){
	vxSupportingPost = vxSupportingPost.rotateBy(dAngle, -el.vecX());
	vxExtraPost = _ZW;
	ptEndRail = _Pt0 - vxSupportingPost * (dHeight - (dTAnchor + dPlay + dHEndRail))/cos(dAngle);
}
Vector3d vzSupportingPost = el.vecX();
Vector3d vySupportingPost = vzSupportingPost.crossProduct(vxSupportingPost);
Vector3d vzExtraPost = el.vecX();
Vector3d vyExtraPost = vzExtraPost.crossProduct(vxExtraPost);
vxSupportingPost.vis(_Pt0,1);
vySupportingPost.vis(_Pt0,3);
vzSupportingPost.vis(_Pt0,150);
vxExtraPost.vis(ptEndRail,1);
vyExtraPost.vis(ptEndRail,3);
vzExtraPost.vis(ptEndRail,150);
ptEndRail.vis(220);

Vector3d vxFloor = el.vecX();
Vector3d vzFloor = _ZW;
Vector3d vyFloor = vzFloor.crossProduct(vxFloor);
vxFloor.vis(ptEndRail,1);
vyFloor.vis(ptEndRail,3);
vzFloor.vis(ptEndRail,150);

Point3d ptStrip = ptEndRail - vyFloor * dWEndRail - vzFloor * dHEndRail;
ptStrip.vis(180);

Point3d ptPlate = ptStrip - vyFloor * dTStrip + vzFloor * (dHPlate - dPlay);
ptPlate.vis(240);
double d = dTBackSheet * tan(dAngle);
Point3d ptSheet = ptEndRail - vxSupportingPost * (dHEndRail / cos(dAngle) - dTBackSheet * tan(dAngle));
ptSheet.vis(220);
double dAngleSheet = vxSupportingPost.angleTo(el.vecZ(), el.vecX());
Point3d ptSheetTop = _Pt0 - vxSupportingPost * el.zone(-1).dH() * cos(dAngleSheet);

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                  Draw bodies.

//Set display to draw bodies.
Display dp(3);

//Create plate, endrail, backing, strip and sheet.
Beam bmEndRail;
Beam bmPlate;
Beam bmBacking;
Sheet shStrip;
Sheet shSheet;
if( bIsFinal ){
	bmEndRail.dbCreate(ptEndRail, vxFloor, vyFloor, vzFloor, dLength, dWEndRail, dHEndRail, 1, -1, -1);
	bmEndRail.assignToElementGroup(el);
	bmEndRail.setColor(2);
	bmPlate.dbCreate(ptPlate,vxFloor, vyFloor, vzFloor, dLength, dWPlate, dHPlate, 1, -1, -1);
	bmPlate.assignToElementGroup(el);
	bmPlate.setColor(2);
	bmBacking.dbCreate(ptPlate,vxFloor, vyFloor, vzFloor, dLength, dWBacking, dHBacking, 1, -1, 1);
	bmBacking.assignToElementGroup(el);
	bmBacking.setColor(2);

	shStrip.dbCreate(ptStrip, vxFloor, vyFloor, vzFloor, dLength, dTStrip, dHPlate + dHBacking - dPlay, 1, -1, 1);
	shStrip.assignToElementGroup(el, TRUE, -4, 'Z');
	shStrip.setColor(5);
	shSheet.dbCreate(ptSheet, vxFloor, vxSupportingPost, vxFloor.crossProduct(vxSupportingPost), dLength, (ptSheet - ptSheetTop).length(), dTBackSheet, 1, 1, -1);
	shSheet.assignToElementGroup(el, TRUE, -1, 'Z');
	shSheet.setLabel("KREUPELE STIJL-BINNENPLAAT");
	shSheet.setColor(5);
}
else{//Draw bodies
	Body bdEndRail(ptEndRail, vxFloor, vyFloor, vzFloor, dLength, dWEndRail, dHEndRail, 1, -1, -1);
	dp.draw(bdEndRail);
	Body bdPlate(ptPlate,vxFloor, vyFloor, vzFloor, dLength, dWPlate, dHPlate, 1, -1, -1);
	dp.draw(bdPlate);
	Body bdBacking(ptPlate,vxFloor, vyFloor, vzFloor, dLength, dWBacking, dHBacking, 1, -1, 1);
	dp.draw(bdBacking);
	dp.color(5);
	Body bdStrip(ptStrip, vxFloor, vyFloor, vzFloor, dLength, dTStrip, dHPlate + dHBacking - dPlay, 1, -1, 1);	
	dp.draw(bdStrip);
	Body bdSheet(ptSheet, vxFloor, vxSupportingPost, vxFloor.crossProduct(vxSupportingPost), dLength, (ptSheet - ptSheetTop).length(), dTBackSheet, 1, 1, -1);
	dp.draw(bdSheet);
}

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Find rafters.

String arSBmCodeFilter[] = {
  "ZY-OSK-BK-2"
};

Beam arBmVert[0];
for(int i=0; i<arBm.length(); i++){
  if( arSBmCodeFilter.find(arBm[i].name("beamcode").token(0)) != -1 )continue;
  if( arBm[i].vecX().isParallelTo(el.vecY()) ){
    Point3d ptMin = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMin();
    Point3d ptMax = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax();
    if( el.vecY().dotProduct(_Pt0 - ptMax) * el.vecY().dotProduct(_Pt0 - ptMin) < 0 ){
      arBmVert.append(arBm[i]);
    }
  }
  else{
    continue;
  }
}

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                     Create supporting post, extra post and side sheets
Beam arBmSupportingPost[0];

Point3d ptExtraPostOriginal = ptEndRail + vxSupportingPost * (dHPlate + dHBacking - dPlay - dHEndRail)/cos(dAngle) - vyFloor * (dWSupportingPost)/cos(dAngle);
ptExtraPostOriginal.vis(110);

Line lnIntersect(_Pt0, el.vecX());
for(int i=0; i<arBmVert.length(); i++){
	Beam bm = arBmVert[i];
	if( _bOnDebug){
		dp.color(32);
		dp.draw(bm.realBody());
	}
	
	Point3d ptSupportingPost = lnIntersect.intersect(Plane(bm.ptCen(), el.vecX()),0);
	ptSupportingPost.vis(5);
	Point3d ptExtraPost = ptExtraPostOriginal + el.vecX() * el.vecX().dotProduct(ptSupportingPost - ptExtraPostOriginal);
	
	Body bdStripPlate(ptStrip + vzFloor * (dHPlate + dHBacking - dPlay) + el.vecX() * 0.5 * dLength, vxFloor, vyFloor, vzFloor, 2*dLength, U(1000), U(1000), 0, -1, -1);
	Body bdElement(_Pt0 + el.vecX() * 0.5 * dLength, el.vecX(), el.vecY(), el.vecZ(), 2*dLength, dLength, U(1000), 0, 0, 1);
	
	//Supporting post
	Body bdSupportingPost(ptSupportingPost, vxSupportingPost, vySupportingPost, vzSupportingPost, (dHeight - (dTAnchor + dPlay + dHEndRail))/cos(dAngle), dWSupportingPost, dHSupportingPost, -1, 1, 0);
	Beam bmSupportingPost;
	if( bIsFinal ){
		bmSupportingPost.dbCreate(ptSupportingPost, vxSupportingPost, vySupportingPost, vzSupportingPost, (dHeight - (dTAnchor + dPlay + dHEndRail))/cos(dAngle), dWSupportingPost, dHSupportingPost, -1, 1, 0);
		bmSupportingPost.assignToElementGroup(el);
		bmSupportingPost.setColor(30);
		bmSupportingPost.setBeamCode("KRPST-1");
		bmSupportingPost.stretchDynamicTo(bmEndRail);
		bmSupportingPost.stretchDynamicTo(bm);
		
		arBmSupportingPost.append( bmSupportingPost );
	}
	else{
		bdSupportingPost.subPart(bdStripPlate);
		bdSupportingPost.subPart(bdElement);
		dp.color(3);
		dp.draw(bdSupportingPost);
	}
	
	//Extra post
	Body bdExtraPost(ptExtraPost, vxExtraPost, vyExtraPost, vzExtraPost, dHeight, dWSupportingPost, dHSupportingPost, 1, -1, 0);
	Beam bmExtraPost;
	if( bIsFinal ){
		bmExtraPost.dbCreate(ptExtraPost, vxExtraPost, vyExtraPost, vzExtraPost, dHeight, dWSupportingPost, dHSupportingPost, 1, -1, 0);
		bmExtraPost.assignToElementGroup(el);
		bmExtraPost.setColor(30);
		bmExtraPost.setBeamCode("KRPST-2");
		bmExtraPost.stretchDynamicTo(bmSupportingPost);
		bmExtraPost.stretchDynamicTo(bm);
	}
	else{
		bdExtraPost.subPart(bdSupportingPost);
		bdExtraPost.subPart(bdElement);
		dp.draw(bdExtraPost);
	}
	
	//Sheet left and right
	for( int j=-1;j<2;j=j+2 ){
		Point3d pt1Sh = ptEndRail - el.vecX() * (el.vecX().dotProduct(ptEndRail - ptSupportingPost) + j * 0.5 * bm.dD(el.vecX())) + vxSupportingPost * (dHPlate + dHBacking - dPlay - dHEndRail)/cos(dAngle);pt1Sh.vis(2);
		Point3d pt2Sh = ptExtraPostOriginal+ el.vecX() * el.vecX().dotProduct(pt1Sh - ptExtraPostOriginal);pt2Sh.vis();;
		Line lnPt3Sh(pt2Sh, vxExtraPost);
		Plane pnEl(el.ptOrg(), el.vecZ());
		Point3d pt3Sh = lnPt3Sh.intersect(pnEl, -dEdge);pt3Sh.vis(2);
		Line lnPt4Sh(pt1Sh, vxSupportingPost);
		Point3d pt4Sh = lnPt4Sh.intersect(pnEl, -dEdge);
		if( nType == 0 ){
			Line lnPt0(_Pt0 + el.vecX() * el.vecX().dotProduct(pt1Sh - _Pt0), el.vecZ());
			pt4Sh = lnPt0.intersect(pnEl, -dEdge);
		}
		pt4Sh.vis(2);
		Point3d pt5Sh = _Pt0 + el.vecX() * el.vecX().dotProduct(pt1Sh - _Pt0);
		
		PLine plSh(-el.vecX());
		plSh.addVertex(pt1Sh);
		plSh.addVertex(pt2Sh);
		plSh.addVertex(pt3Sh);
		plSh.addVertex(pt4Sh);
		if( nType == 0 ){
			plSh.addVertex(pt5Sh);
		}
		plSh.close();
	
		PlaneProfile ppSh(plSh);
		if( bIsFinal ){
			Sheet shCoverPlate;
			shCoverPlate.dbCreate(ppSh, dTCoverPlate, j);
			shCoverPlate.assignToElementGroup(el, TRUE, -3, 'Z');
			shCoverPlate.setColor(1);
		}
		else{
			dp.color(1);
			dp.draw(ppSh);
		}
	}
}

double dAngleSPToEl = 180 - el.vecY().angleTo(vySupportingPost, el.vecX());
double dSP = dWSupportingPost / cos(dAngleSPToEl);

double dAngleSPBCut = 0.5 * asin( 2 * dDepthBCut / dSP );
Vector3d vxSPBCut = el.vecZ().rotateBy( dAngleSPBCut, el.vecX() );
Vector3d vzSPBCut = el.vecX();
Vector3d vySPBCut = vzSPBCut.crossProduct(vxSPBCut);
Point3d ptBCutRafters = _Pt0 + vxSPBCut * dSP * sin( dAngleSPBCut );
ptBCutRafters.vis(2);

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                         Cut sheet in zone -1

Point3d ptBCutSheet = _Pt0 + el.vecX() * 0.5 * dLength;

//Properties of TSL.
String sScriptName = "VZ-CutSheet";
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
lstElements.append(el);
Point3d lstPoints[0];
lstPoints.append(ptBCutSheet);
  
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

TslInst arTsl[] = el.tslInst();
for(int i=0;i<arTsl.length();i++){
  if(arTsl[i].scriptName() == sScriptName){
    arTsl[i].dbErase();
  }
}

TslInst vzCutSheet;
vzCutSheet.dbCreate(	sScriptName, vecUcsX,vecUcsY,
			 			lstBeams, lstElements, lstPoints,
  						lstPropInt, lstPropDouble,lstPropString ); // create new instance

//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                                               BeamCut supporting post and end rail

if( bIsFinal ){
	//EndRail
	sScriptName = "VZ-BeamCut";
	lstElements.setLength(0);
	
	lstPoints.setLength(0);
	lstPoints.append(ptSheet + el.vecX() * 0.5 * dLength);
	
	lstBeams.append(bmEndRail);
	
	lstPropDouble.append( 2*dLength );
	lstPropDouble.append( dWEndRail );
	lstPropDouble.append( 2*dHEndRail );
	
	lstPropInt.append( 0 );
	lstPropInt.append( -1 );
	lstPropInt.append( 0 );
	
	if( nType == 0 ){
		Map mapBCutEndRail;
		mapBCutEndRail.setVector3d("vx", vzSupportingPost);
		mapBCutEndRail.setVector3d("vy", vySupportingPost);
		mapBCutEndRail.setVector3d("vz", vxSupportingPost);
	
		TslInst vzBCutEndRail;
		vzBCutEndRail.dbCreate(	sScriptName, vecUcsX,vecUcsY,
					 			lstBeams, lstElements, lstPoints,
	  							lstPropInt, lstPropDouble,lstPropString ); // create new instance
		vzBCutEndRail.setMap(mapBCutEndRail);
	}
		
	//Supporting posts
	lstPoints.setLength(0);
	lstPoints.append(ptStrip + vzFloor * (dHPlate + dHBacking - dPlay) + el.vecX() * 0.5 * dLength);
	
	lstBeams.setLength(0);
	lstBeams.append(arBmSupportingPost);
	
	lstPropDouble.setLength(0);
	lstPropDouble.append( 2*dLength );
	lstPropDouble.append( U(500) );
	lstPropDouble.append( U(500) );
	
	lstPropInt.setLength(0);
	lstPropInt.append( 0 );
	lstPropInt.append( -1 );
	lstPropInt.append( -1 );
	
	Map mapBCutSupportingPost;
	mapBCutSupportingPost.setVector3d("vx", vxFloor);
	mapBCutSupportingPost.setVector3d("vy", vyFloor);
	mapBCutSupportingPost.setVector3d("vz", vzFloor);
	
	TslInst vzBCutSupportingPost;
	vzBCutSupportingPost.dbCreate(	sScriptName, vecUcsX,vecUcsY,
				 					lstBeams, lstElements, lstPoints,
  									lstPropInt, lstPropDouble,lstPropString ); // create new instance
	vzBCutSupportingPost.setMap(mapBCutSupportingPost);
	
	//Rafters
	lstPoints.setLength(0);
	lstPoints.append(ptBCutRafters);
	
	lstBeams.setLength(0);
	lstBeams.append(arBmVert);
	
	lstPropDouble.setLength(0);
	lstPropDouble.append( U(500) );
	lstPropDouble.append( U(500) );
	lstPropDouble.append( 2*dLength );
	
	lstPropInt.setLength(0);
	lstPropInt.append( -1 );
	lstPropInt.append( 1 );
	lstPropInt.append( 1 );
	
	Map mapBCutRafters;
	mapBCutRafters.setVector3d("vx", vxSPBCut);
	mapBCutRafters.setVector3d("vy", vySPBCut);
	mapBCutRafters.setVector3d("vz", vzSPBCut);
	
	TslInst vzBCutRafters;
	vzBCutRafters.dbCreate(	sScriptName, vecUcsX,vecUcsY,
				 			lstBeams, lstElements, lstPoints,
  							lstPropInt, lstPropDouble,lstPropString ); // create new instance
	vzBCutRafters.setMap(mapBCutRafters);
	
	//Supporting Posts
	sScriptName = "VZ-CutBeam";
	lstElements.setLength(0);

	lstPoints.setLength(0);
	lstPoints.append(ptBCutRafters);
	
	lstBeams.setLength(0);
	lstBeams.append(arBmSupportingPost);
		
	lstPropDouble.setLength(0);
	
	lstPropInt.setLength(0);
		

	Map mapCutSupportingPost;
	mapCutSupportingPost.setVector3d("vCut", vxSPBCut);
			
	TslInst vxCutSupportingPost;
	vxCutSupportingPost.dbCreate(	sScriptName, vecUcsX,vecUcsY,
						 			lstBeams, lstElements, lstPoints,
	  								lstPropInt, lstPropDouble,lstPropString ); // create new instance
	vxCutSupportingPost.setMap(mapCutSupportingPost);
	
	//Supporting posts
	sScriptName = "VZ-BeamCut";
	lstPoints.setLength(0);
	lstPoints.append(ptBCutRafters);
	
	lstBeams.setLength(0);
	lstBeams.append(arBmSupportingPost);
	
	lstPropDouble.setLength(0);
	lstPropDouble.append( U(500) );
	lstPropDouble.append( U(500) );
	lstPropDouble.append( 2*dLength );
	
	lstPropInt.setLength(0);
	lstPropInt.append( 0 );
	lstPropInt.append( -1 );
	lstPropInt.append( 1 );
	
	Map mapSecondBCutSupportingPost;
	mapSecondBCutSupportingPost.setVector3d("vx", vxSPBCut);
	mapSecondBCutSupportingPost.setVector3d("vy", vySPBCut);
	mapSecondBCutSupportingPost.setVector3d("vz", vzSPBCut);
	
	TslInst vzSecondBCutSupportingPost;
	vzSecondBCutSupportingPost.dbCreate(	sScriptName, vecUcsX,vecUcsY,
						 					lstBeams, lstElements, lstPoints,
		  									lstPropInt, lstPropDouble,lstPropString ); // create new instance
	vzSecondBCutSupportingPost.setMap(mapSecondBCutSupportingPost);
}





//-----------------------------------------------------------------------------------------------------------------------------------------------------
//                                               Remove this tsl and the original beam  if it is set to final.
if( bIsFinal ){
	bmRef.dbErase();
	eraseInstance();
}






#End
#BeginThumbnail










#End
