#Version 7
#BeginDescription
How to use.
**************
This TSL requires a beam and an element

On insert:
1. select the beam.
2. select the panel
3. fill in the properties

The TSL created a pocket in the panel, on the intersection point of the panel with the beam.
When the beam changes position or size, the pocket also changes position, or size.
***********

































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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 040617
* Change:  First revision
*
* Revised: Anno Sportel 040617
* Change:  Place a pocket with a special. Only visible after generation
*
* Revised: Anno Sportel 040618
* Change:  Add name and material also to properties of beams
*
* Revised: Anno Sportel 040618
* Change:  Add cover strips
*
* Revised: Anno Sportel 040621
* Change:  Update cover strips
*
* Revised: Anno Sportel 040621
* Change:  Make TSL work for gable walls too. - Correct pocket width for beams not perpendicular to wall element.
*
* Revised: Anno Sportel 040621
* Change:  Update way of finding beams to stretch to.
*
* Revised: Anno Sportel 040923
* Change:  Add PanelStop.
*
* Revised: Anno Sportel 041014
* Change:  Let beamcut go through the panel.
*
* Revised: Anno Sportel 050316
* Change: Apply dbSplit to sip.
*
*/

U(1,"mm");
// ***
// Create properties.
// This part of the script creates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***

//Tolerance between beam and pocket
PropDouble dTolerance(0,U(2),T("Tolerance"));

//Post properties
double arDPostSize[] = {U(100),U(120),U(140),U(160),U(200)};
PropDouble dPostSize(1,arDPostSize,T("Post size"),0);
PropString sPostName(0,"Post",T("Post name"));
PropString sPostMaterial(1,"C24",T("Post material"));

//Other beams properties
PropString sOtherBmName(2,"Scab",T("Other beams name"));
PropString sOtherBmMaterial(3,"C24",T("Other beams material"));

//  ***
//  End of properties. 
//  ***

// ***
// Start insert
// This code is executed when the TSL is inserted.
// ***
if (_bOnInsert) {
	_Beam.append(getBeam("Select a beam"));
	_Element.append(getElement("Select an element"));

	showDialogOnce();
  
	return;
}
// ***
// End insert.
// ***

// Check if the beam and element(s) are available. If not return and delete TSL.
if (_Beam.length() == 0) { return; }
if (_Element.length() == 0) { eraseInstance(); return; }

//Clear _Map.
if(_Map.hasEntity("bmHor")){
	Entity ent = _Map.getEntity("bmHor");
	ent.dbErase();
}
if(_Map.hasEntity("bmLeft")){
	Entity ent = _Map.getEntity("bmLeft");
	ent.dbErase();
}
if(_Map.hasEntity("bmRight")){
	Entity ent = _Map.getEntity("bmRight");
	ent.dbErase();
}
if(_Map.hasEntity("bmPost")){
	Entity ent = _Map.getEntity("bmPost");
	ent.dbErase();
}
if(_Map.hasEntity("shStripsFront")){
	Entity ent = _Map.getEntity("shStripsFront");
	ent.dbErase();
}
if(_Map.hasEntity("shStripsBack")){
	Entity ent = _Map.getEntity("shStripsBack");
	ent.dbErase();
}
if(_Map.hasEntity("bmToSplit")){
	Entity ent1 = _Map.getEntity("bmToSplit");
	Beam bm1 = (Beam)ent1;
	Entity ent2 = _Map.getEntity("bmSplitted");
	Beam bm2 = (Beam)ent2;
	bm1.dbJoin(bm2);
}
_Map = Map();

//Display dp(150);

//Element
Element el = _Element[0];
CoordSys csEl = el.coordSys();csEl.vis();
// Assign this TSL to zone E0 of the element with the pocket.
assignToElementGroup(el,TRUE,0,'E');

//Beam
Beam bm = _Beam[0];

//Array of sips
Sip arSp[] = _Element[0].sip();

//Array of beams
Beam arBm[] = _Element[0].beam();

//Determine _Pt0
if(arSp.length() == 0){eraseInstance(); return;}
Plane pl(arSp[0].ptCen(),arSp[0].vecZ());
Line ln(bm.ptCen(),bm.vecX());
_Pt0 = ln.intersect(pl,0);

//Find sips which are involed with pocket
Sip arPocketSips[0];
for(int i=0;i<arSp.length();i++){	
	double dDist = csEl.vecX().dotProduct(bm.ptCen() - arSp[i].ptCen());
	if( (abs(dDist) - 0.5 * bm.dW()) <= (0.5 * arSp[i].dW()) ){
		arPocketSips.append(arSp[i]);
	}
}
//Check if there are sips involved with pocket. If not eraseInstance and return.
if(arPocketSips.length() == 0){eraseInstance(); return;}

//Split sips.
Sip arSipTemp[0];
for(int i=0;i<arPocketSips.length();i++){
	arSipTemp.append(arPocketSips[i].dbSplit(Plane(_Pt0, csEl.vecX()),dPostSize - U(100)));
}
//replace arPocketSips with arSipTemp
if(arSipTemp.length() > 0){
	arPocketSips = arSipTemp;
}

//***
//Determine the dimensions of the pocket
//***
//Calculate angle beam/element first.
double angle = abs(90 - csEl.vecX().angleTo(bm.vecX()));
double dSipsH = arPocketSips[0].dH();
//Dimensions of pocket
double dPocketH = bm.dH();
double dPocketW = bm.dW() / cos(angle) + dSipsH * tan(angle) + 2 * dTolerance;

//Create a beamcut for cutting out the pocket in the sips
BeamCut bc(_Pt0 - csEl.vecY() * 0.5 * dPocketH,csEl.vecZ(),csEl.vecY(),csEl.vecX(),2*dSipsH,3 * dPocketH,dPocketW,0,1,0);
for(int i=0;i<arPocketSips.length();i++){
	arPocketSips[i].addTool(bc);
}

//***
//Split top beam
//***
//Array of beams that have endpoints on both sides of opening
Beam arPocketBm[0];
//Define cuts on the edges of the pocket. Cut beams that have one of their endpoints in the pocket area.
Cut ctLeft( _Pt0 - csEl.vecX() * 0.5 * dPocketW, csEl.vecX());
Cut ctRight( _Pt0 + csEl.vecX() * 0.5 * dPocketW, -csEl.vecX());
// check the endpoints of the beam in cs.vecY direction that they are on the opposite side
// of the center of the opening, otherwise it is not considered
for(int i=0;i<arBm.length();i++){
	//Endpoints of beam
	Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();
	Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();
	//Distances between endpoints and _Pt0
	double dBXMin = csEl .vecX().dotProduct(ptMinBm -_Pt0);
	double dBXMax = csEl .vecX().dotProduct(ptMaxBm -_Pt0);

	//Beams to cut.
	int nBmCut = FALSE;
	double dFactor =	csEl.vecX().dotProduct((_Pt0 - csEl.vecX() * 0.5 * dPocketW) - ptMinBm) * 
						csEl.vecX().dotProduct((_Pt0 - csEl.vecX() * 0.5 * dPocketW) - ptMaxBm);
	if( abs(csEl.vecX().dotProduct(_Pt0 - ptMinBm)) < (0.5 * dPocketW) ||
	    abs(csEl.vecX().dotProduct(_Pt0 - ptMaxBm)) < (0.5 * dPocketW)){
		if( dFactor < 0 ){
			arBm[i].addTool(ctLeft);
			nBmCut = TRUE;
		}
		else{
			arBm[i].addTool(ctRight);
			nBmCut = TRUE;
		}
	}

	//Beam crosses pocket if product of distances is less then 0
	if ( dBXMin*dBXMax < 0 && !nBmCut ) { //Beam crosses opening
		arPocketBm.append(arBm[i]);
	}
}
//Check which beams need to be split, put them in array (probably only 1 beam)
//Also store the beam on the bottom.
//Array of beams that need to be split
Beam arBmToSplit[0];
//Beam on the bottom
Beam bmBottom;
int nBottomBmSet = FALSE;
double dBottomBm;
Point3d ptIntersect;
for(int i=0;i<arPocketBm.length();i++){
	Plane plane(arPocketBm[i].ptCen(),arPocketBm[i].vecZ());
	Line ln(_Pt0, csEl.vecY());
	ptIntersect = ln.intersect(plane,0);
	double dDist = csEl.vecY().dotProduct(ptIntersect - _Pt0);

	//Endpoints of beam
	Point3d ptMinBm = arPocketBm[i].ptRef() + arPocketBm[i].dLMin()*arPocketBm[i].vecX();ptMinBm.vis(1);
	Point3d ptMaxBm = arPocketBm[i].ptRef() + arPocketBm[i].dLMax()*arPocketBm[i].vecX();ptMaxBm.vis(1);
  
	//Store beam on the bottom of the element.
	if(! nBottomBmSet){
		nBottomBmSet = TRUE;
		dBottomBm = dDist;
		bmBottom = arBm[i];
	}
	else if(dDist < dBottomBm){
		dBottomBm = dDist;
		bmBottom = arBm[i];
	}
  
	//Store beams to split.
	if( dDist > 0 ){
		arBmToSplit.append(arPocketBm[i]);
	}
}

Beam bmSplitted;
for(int i=0;i<arBmToSplit.length();i++){
	bmSplitted = arBmToSplit[i].dbCopy();
	bmSplitted.addTool(ctLeft);
	arBmToSplit[i].addTool(ctRight);
	arBm.append(bmSplitted);
	_Map.setEntity("bmToSplit", arBmToSplit[i]);
	_Map.setEntity("bmSplitted", bmSplitted);
}

//***
//Create beams
//***
//Gap between sheeting and beams.
double dGap = U(1);

Beam bmHor;
Beam bmLeft;
Beam bmRight;
Beam bmPost;
Sheet shStripsFront;
Sheet shStripsBack;
//Control points.
Point3d ptHor;
Point3d ptLeft;
Point3d ptRight;
Point3d ptPost;
//Dimensions of beams in element
double dBmH = U(50);
double dBmW = U(110);
//element height in _Pt0
double dElH = abs( csEl.vecY().dotProduct(_Pt0 - el.ptOrg()) );
//Create horizontal beam first
ptHor = _Pt0 - csEl.vecY() * 0.5 * dPocketH;
//Create horizontal beam, underneath pocket.
bmHor.dbCreate(ptHor,
				csEl.vecX(), csEl.vecZ(), csEl.vecY(),
				dPocketW + 2 * dBmH, dBmW, dBmH,
				0, 0, -1);
BeamCut bcHor(ptHor,
				csEl.vecX(), csEl.vecZ(), csEl.vecY(),
				dPocketW + 2 * dBmH, dBmW + 2 * dGap, dBmH,
				0, 0, -1);
bmHor.setColor(40);
bmHor.setName(sOtherBmName);
bmHor.setMaterial(sOtherBmMaterial);
bmHor.assignToElementGroup(el,TRUE,0,'Z');
_Map.setEntity("bmHor",bmHor);
arBm.append(bmHor);

//Create left beam
//Find beams to stretch to first
ptLeft = _Pt0 - csEl.vecY() * 0.5 * dBmH - csEl.vecX() * 0.5 * (dPocketW + dBmH);
Beam arLeftPocketBm[0];
// check the endpoints of the beam in cs.vecY direction that they are on the opposite sides
// of the center of the left beam, otherwise it is not considered
for(int i=0;i<arBm.length();i++){
	//Endpoints of beam
	Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();
	Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();
	//Distances between endpoints and _Pt0
	double dBXMin = csEl .vecX().dotProduct(ptMinBm - ptLeft );
	double dBXMax = csEl .vecX().dotProduct(ptMaxBm - ptLeft);
	//Beam crosses pocket if product of distances is less then 0
	if ( dBXMin*dBXMax < 0 ) { //Beam crosses opening
		arLeftPocketBm.append(arBm[i]);
	}
}
//Beams to stretch to.
Beam bmLBelow;
Beam bmLAbove;
//Distances to beams
double dLBelow;
double dLAbove;
//Used for first execution loop
int nLBelow = FALSE;
int nLAbove = FALSE;
Point3d ptLIntersect;
for(int i=0;i<arLeftPocketBm.length();i++){
	Plane plane(arLeftPocketBm[i].ptCen(),arLeftPocketBm[i].vecZ());
	Line ln(ptLeft, csEl.vecY());
	ptLIntersect = ln.intersect(plane,0);
	double dDist = csEl.vecY().dotProduct(ptLIntersect - ptLeft);
	//Below
	if(dDist < 0){
		if(!nLBelow){
			nLBelow = TRUE;
			dLBelow = dDist;
			bmLBelow = arLeftPocketBm[i];
		}
		else if(dDist > dLBelow){
			dLBelow = dDist;
			bmLBelow = arLeftPocketBm[i];
		}
	}
	//Above
	if(dDist > 0){
		if(!nLAbove){
			nLAbove = TRUE;
			dLAbove = dDist;
			bmLAbove = arLeftPocketBm[i];
		}
		else if(dDist < dLAbove){
			dLAbove = dDist;
			bmLAbove = arLeftPocketBm[i];
		}
	}
}
bmLeft.dbCreate(ptLeft, 
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dPocketH - dBmH, dBmW, dBmH,
					0,0,0);
BeamCut bcLeft(ptLeft, 
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dPocketH - dBmH, dBmW + 2 * dGap, dBmH,
					0,0,0);
bmLeft.setColor(40);
bmLeft.setName(sOtherBmName);
bmLeft.setMaterial(sOtherBmMaterial);
bmLeft.stretchDynamicTo(bmLAbove);
bmLeft.stretchDynamicTo(bmLBelow);
bmLeft.assignToElementGroup(el,TRUE,0,'Z');
_Map.setEntity("bmLeft",bmLeft);
arBm.append(bmLeft);

//Create right beam
//Find beams to stretch to first
ptRight = _Pt0 - csEl.vecY() * 0.5 * dBmH + csEl.vecX() * 0.5 * (dPocketW + dBmH);
Beam arRightPocketBm[0];
// check the endpoints of the beam in cs.vecY direction that they are on the opposite sides
// of the center of the right beam, otherwise it is not considered
for(int i=0;i<arBm.length();i++){
	//Endpoints of beam
	Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();
	Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();
	//Distances between endpoints and _Pt0
	double dBXMin = csEl .vecX().dotProduct(ptMinBm - ptRight);
	double dBXMax = csEl .vecX().dotProduct(ptMaxBm - ptRight);
	//Beam crosses pocket if product of distances is less then 0
	if ( dBXMin*dBXMax < 0 ) { //Beam crosses opening
		arRightPocketBm.append(arBm[i]);
	}
}

//Beams to stretch to.
Beam bmRBelow;
Beam bmRAbove;
//Distances to beams
double dRBelow;
double dRAbove;
//Used for first execution loop
int nRBelow = FALSE;
int nRAbove = FALSE;
Point3d ptRIntersect;
for(int i=0;i<arRightPocketBm.length();i++){
	Plane plane(arRightPocketBm[i].ptCen(),arRightPocketBm[i].vecZ());
	Line ln(ptRight, csEl.vecY());
	ptRIntersect = ln.intersect(plane,0);
	double dDist = csEl.vecY().dotProduct(ptRIntersect - ptRight);
	//Below
	if(dDist < 0){
		if(!nRBelow){
			nRBelow = TRUE;
			dRBelow = dDist;
			bmRBelow = arRightPocketBm[i];
		}
		else if(dDist > dRBelow){
			dRBelow = dDist;
			bmRBelow = arRightPocketBm[i];
		}
	}
	//Above
	if(dDist > 0){
		if(!nRAbove){
			nRAbove = TRUE;
			dRAbove = dDist;
			bmRAbove = arRightPocketBm[i];
		}
		else if(dDist < dRAbove){
			dRAbove = dDist;
			bmRAbove = arRightPocketBm[i];
		}
	}
}
bmRight.dbCreate(ptRight, 
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dPocketH - dBmH, dBmW, dBmH,
					0,0,0);
BeamCut bcRight(ptRight, 
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dPocketH - dBmH, dBmW + 2 * dGap, dBmH,
					0,0,0);
bmRight.setColor(40);
bmRight.setName(sOtherBmName);
bmRight.setMaterial(sOtherBmMaterial);
bmRight.stretchDynamicTo(bmRAbove);
bmRight.stretchDynamicTo(bmRBelow);
bmRight.assignToElementGroup(el,TRUE,0,'Z');
_Map.setEntity("bmRight",bmRight);
arBm.append(bmRight);

//Create post.
//Find beams to stretch to first
ptPost = _Pt0 - csEl.vecY() * 0.5 * (dElH + 0.5 * dPocketH);ptPost.vis();
Beam arPostPocketBm[0];
// check the endpoints of the beam in cs.vecY direction that they are on the opposite sides
// of the center of the post beam, otherwise it is not considered
for(int i=0;i<arBm.length();i++){
	//Endpoints of beam
	Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();ptMinBm.vis(1);
	Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();ptMaxBm.vis(1);
	//Distances between endpoints and _Pt0
	double dBXMin = csEl .vecX().dotProduct(ptMinBm - ptPost);
	double dBXMax = csEl .vecX().dotProduct(ptMaxBm - ptPost);
	//Beam crosses pocket if product of distances is less then 0
	if ( dBXMin*dBXMax < 0 ) { //Beam crosses opening
		arPostPocketBm.append(arBm[i]);
	}
}
//Beams to stretch to.
Beam bmPBelow;
Beam bmPAbove;
//Distances to beams
double dPBelow;
double dPAbove;
//Used for first execution loop
int nPBelow = FALSE;
int nPAbove = FALSE;
Point3d ptPIntersect;
for(int i=0;i<arPostPocketBm.length();i++){
	Plane plane(arPostPocketBm[i].ptCen(),arPostPocketBm[i].vecZ());
	Line ln(ptPost, csEl.vecY());
	ptPIntersect = ln.intersect(plane,0);
	double dDist = csEl.vecY().dotProduct(ptPIntersect - ptPost);
	//Below
	if(dDist < 0){
		if(!nPBelow){
			nPBelow = TRUE;
			dPBelow = dDist;
			bmPBelow = arPostPocketBm[i];
		}
		else if(dDist > dPBelow){
			dPBelow = dDist;
			bmPBelow = arPostPocketBm[i];
		}
	}
	//Above
	if(dDist > 0){
		if(!nPAbove){
			nPAbove = TRUE;
			dPAbove = dDist;
			bmPAbove = arPostPocketBm[i];
		}
		else if(dDist < dPAbove){
			dPAbove = dDist;
			bmPAbove = arPostPocketBm[i];
		}
	}
}
bmPost.dbCreate(ptPost, 
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dElH - 0.5 * dPocketH - 2*dBmH, dBmW, dPostSize,
					0,0,0);

bmPost.setColor(40);
bmPost.setName(sPostName);
bmPost.setMaterial(sPostMaterial);
bmPost.stretchDynamicTo(bmPAbove);
bmPost.stretchDynamicTo(bmPBelow);
bmPost.assignToElementGroup(el,TRUE,0,'Z');
_Map.setEntity("bmPost",bmPost);
arBm.append(bmPost);

//Create cover strips
if(dPostSize > U(100)){
	//Strip on the front of the Post
	double dStripsL = dElH - 0.5 * dPocketH;
	if(bmBottom.dW() == U(142)){
		dStripsL = dElH - 0.5 * dPocketH - bmBottom.dH();
		ptPost = ptPost + csEl.vecY() * 0.5 * bmBottom.dH();
	}
	shStripsFront.dbCreate(ptPost + csEl.vecZ() * (0.5 *dBmW + dGap),
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dStripsL, 0.5 * (dSipsH - dBmW - 2 * dGap), dPostSize - U(100),
					0,1,0);
	shStripsFront.setColor(5);
	shStripsFront.assignToElementGroup(el,TRUE,0,'Z');
	_Map.setEntity("shStripsFront",shStripsFront);
	//Strip on the back of the Post
	shStripsBack.dbCreate(ptPost - csEl.vecZ() * (0.5 *dBmW + dGap),
					csEl.vecY(), csEl.vecZ(), csEl.vecX(),
					dStripsL, 0.5 * (dSipsH - dBmW - 2 * dGap), dPostSize - U(100),
					0,-1,0);
	shStripsBack.setColor(5);
	shStripsBack.assignToElementGroup(el,TRUE,0,'Z');
	_Map.setEntity("shStripsBack",shStripsBack);
}

//Add panelStop
PanelStop pStop(bmPost,"");
//Apply beamcuts on sips
for(int i=0;i<arPocketSips.length();i++){
	arPocketSips[i].addTool(bcHor);
	arPocketSips[i].addTool(bcLeft);
	arPocketSips[i].addTool(bcRight);
	arPocketSips[i].addTool(pStop);
}

//For debugging only
//Show beams and sheeting
if(_bOnDebug){
	Display dp(40);
	for(int i=0;i<arBm.length();i++){
		dp.draw(Body(arBm[i].realBody()));
	}
	dp.color(6);
	for(int i=0;i<arSp.length();i++){
		dp.draw(Body(arSp[i].realBody()));
	}
}








#End
#BeginThumbnail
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
+%%%%`!1110!__]D`
`
#End
