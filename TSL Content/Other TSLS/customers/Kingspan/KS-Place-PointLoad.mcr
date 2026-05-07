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
* Revised: Anno Sportel 050801
* Change:  First revision
*/

Unit(1,"mm");
double dEps = U(0.1);

//Tolerance between beam and pocket
PropDouble dTolerance(0,U(2),T("Tolerance"));

//Post properties
double arDPostSize[] = {U(100),U(120),U(140),U(160),U(200)};
PropDouble dPostSize(1,arDPostSize,T("Post size"),0);
PropString sPostName(0,"Post",T("Post name"));
PropString sPostMaterial(1,"C24",T("Post material"));

//Other beams properties
PropString sPocketBmName(2,"Scab",T("Name pocket beams"));
PropString sPocketBmMaterial(3,"C24",T("Material pocket beams"));

//Insert
if (_bOnInsert) {
	_Beam.append(getBeam(T("Select a beam")));
	_Element.append(getElement(T("Select an element")));

	//Show dialog
	showDialog();
	
	//Stop executing script, return to drawing
	return;
}

// Check if the beam and element(s) are available. If not return and delete TSL.
if (_Beam.length() == 0) { return; }
if (_Element.length() == 0) { eraseInstance(); return; }

//Element
Element el = _Element[0];
CoordSys csEl = el.coordSys();csEl.vis();
// Assign this TSL to zone E0 of the element with the pocket.
assignToElementGroup(el,TRUE,0,'E');

//Beam
Beam bm = _Beam[0];
//Array of sips
Sip arSp[] = el.sip();
if( arSp.length()==0 )return;
double dSpH = arSp[0].dH();
//Array of beams
Beam arBm[] = el.beam();

//Find _Pt0.
Line ln(bm.ptCen(), bm.vecX());
Plane pn(el.ptOrg() - el.vecZ() * 0.5 * dSpH, el.vecZ());
_Pt0 = ln.intersect(pn,0);

//Create pocket beams.
double dPocketW = bm.dD(csEl.vecX()) + 2 * dTolerance;
double dPocketH = bm.dD(csEl.vecY());
double dBmW = U(110);
double dBmH = U(50);
//Bottom
Point3d ptBmBot = _Pt0 - csEl.vecY() * 0.5 * (dPocketH + dBmH);
ptBmBot.vis(2);
Beam bmBot;
bmBot.dbCreate( ptBmBot, csEl.vecX(), csEl.vecY(), csEl.vecZ(), dPocketW + 2 * dBmH, dBmH, dBmW, 0, 0, 0 );
bmBot.setColor(40);
bmBot.setName(sPocketBmName);
bmBot.setMaterial(sPocketBmMaterial);
bmBot.assignToElementGroup(el, TRUE, 0, 'Z');
//Left
Point3d ptBmLeft = _Pt0 - csEl.vecX() * 0.5 * (dPocketW + dBmH);
ptBmLeft.vis(1);
Beam bmLeft;
bmLeft.dbCreate( ptBmLeft, csEl.vecY(), csEl.vecZ(), csEl.vecX(), dPocketH, dBmW, dBmH, 0, 0, 0);
bmLeft.setColor(40);
bmLeft.setName(sPocketBmName);
bmLeft.setMaterial(sPocketBmMaterial);
bmLeft.assignToElementGroup(el, TRUE, 0, 'Z');
//Right
Point3d ptBmRight = _Pt0 + csEl.vecX() * 0.5 * (dPocketW + dBmH);
ptBmRight.vis(1);
Beam bmRight;
bmRight.dbCreate( ptBmRight, csEl.vecY(), csEl.vecZ(), csEl.vecX(), dPocketH, dBmW, dBmH, 0, 0, 0);
bmRight.setColor(40);
bmRight.setName(sPocketBmName);
bmRight.setMaterial(sPocketBmMaterial);
bmRight.assignToElementGroup(el, TRUE, 0, 'Z');

//Find beam at the bottom and at the top
double dMaxB;
int bBSet = FALSE;
double dMaxL = -1;
double dMaxR = -1;
Beam bmB;
Beam bmL;
Beam bmR;
for(int i=0;i<arBm.length();i++){
	Beam bmThis = arBm[i];
	if( bmThis.vecX().isParallelTo(csEl.vecY()) )continue;
	Point3d ptBmMin = bmThis.ptRef() + bmThis.vecX() * bmThis.dLMin();
	Point3d ptBmMax = bmThis.ptRef() + bmThis.vecX() * bmThis.dLMax();
	
	Plane pnBm(bmThis.ptCen(), csEl.vecZ().crossProduct(bmThis.vecX()));
	Line lnBot(ptBmBot, csEl.vecY());
	Line lnLeft(ptBmLeft, csEl.vecY());	
	Line lnRight(ptBmRight, csEl.vecY());
	
	Point3d ptB = lnBot.intersect(pnBm, 0);
	Point3d ptL = lnLeft.intersect(pnBm, 0);
	Point3d ptR = lnRight.intersect(pnBm, 0);
	
	if( (bmThis.vecX().dotProduct(ptBmMin - ptB) * bmThis.vecX().dotProduct(ptBmMax - ptB)) < 0 ){
		double dDB = csEl.vecY().dotProduct(ptBmBot - ptB);
		if( dDB > 0 ){
			if( !bBSet ){
				bBSet = TRUE;
				dMaxB = dDB;
				bmB = bmThis;
			}
			else{
				if( (dMaxB - dDB) > dEps ){
					dMaxB = dDB;
					bmB = bmThis;
				}
			}
		}
	}
	if( (bmThis.vecX().dotProduct(ptBmMin - ptL) * bmThis.vecX().dotProduct(ptBmMax - ptL)) < 0 ){
		double dDL = csEl.vecY().dotProduct(ptL - ptBmLeft);
		if( dDL > 0 ){
			if( (dDL - dMaxL) > dEps ){
				dMaxL = dDL;
				bmL = bmThis;
			}
		}
	}
	if( (bmThis.vecX().dotProduct(ptBmMin - ptR) * bmThis.vecX().dotProduct(ptBmMax - ptR)) < 0 ){
		double dDR = csEl.vecY().dotProduct(ptR - ptBmRight);
		if( dDR > 0 ){
			if( (dDR - dMaxR) > dEps ){
				dMaxR = dDR;
				bmR = bmThis;
			}
		}
	}
}

int 	bBmRCopied = FALSE;
if( bmL == bmR ){
	bmR = bmL.dbCopy();
	_Map.setInt("bBmRCopied", TRUE);
}
if( _Map.hasInt("bBmRCopied") ){
	bBmRCopied = _Map.getInt("bBmRCopied");
}

String sName = "KS-Cut";
Vector3d vUcsX(1,0,0);
Vector3d vUcsY(0,1,0);
GenBeam arGenBm[0];
Element arEl[0];
Point3d arPt[0];
int arPropInt[0];
double arPropDouble[0];
String arPropString[0];

arGenBm.append(bmL);
arPt.append(ptBmLeft + csEl.vecX() * 0.5 * dBmH);
TslInst tslCutLeft;
tslCutLeft.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
Map mapCutLeft;
mapCutLeft.setVector3d("vCut", csEl.vecX());
tslCutLeft.setMap(mapCutLeft);

arGenBm.setLength(0);
arGenBm.append(bmR);
arPt.setLength(0);
arPt.append(ptBmRight - csEl.vecX() * 0.5 * dBmH);
TslInst tslCutRight;
tslCutRight.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
Map mapCutRight;
mapCutRight.setVector3d("vCut", -csEl.vecX());
tslCutRight.setMap(mapCutRight);

bmLeft.stretchDynamicTo(bmL);
bmRight.stretchDynamicTo(bmR);

//Find panel to split.
Sip arSpSplit[0];
for(int i=0;i<arSp.length();i++){
	Sip sp = arSp[i];
	
	if( (0.5*sp.dW() - abs( csEl.vecX().dotProduct(_Pt0 - sp.ptCen()) )) > dEps ){
		Sip arSpThisSplit[] = sp.dbSplit( Plane(_Pt0,csEl.vecX()), dPostSize - U(100) );
		arSpSplit.append( arSpThisSplit );
		arSp.append( arSpThisSplit );
	}
}

//Create post
Point3d ptPost = bmBot.ptCen() - csEl.vecY() * 0.5 * csEl.vecY().dotProduct(bmBot.ptCen() - bmB.ptCen());
ptPost.vis(3);

Beam bmPost;
bmPost.dbCreate(ptPost, csEl.vecY(), csEl.vecX(), csEl.vecZ(), U(100), dPostSize, dBmW, 0, 0, 0);
bmPost.stretchDynamicTo(bmB);
bmPost.stretchDynamicTo(bmBot);
bmPost.setColor(40);
bmPost.setName(sPostName);
bmPost.setMaterial(sPostMaterial);
bmPost.assignToElementGroup(el, TRUE, 0, 'Z');

//Add panelStops and beamCuts
sName = "KS-PanelStop";

for(int i=0;i<arSp.length();i++){
	Sip sp = arSp[i];
	
	if( bBmRCopied ){
		if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( bmR.ptCen() - sp.ptCen()) )) > dEps ){
			Vector3d vNormalEdge = bmR.vecZ();
			vNormalEdge.vis(bmR.ptCen(), 1);
			Point3d ptEdge = bmR.ptCen() + 0.5 * bmR.dH() * vNormalEdge;
			arGenBm.setLength(0);
			arGenBm.append(sp);
			arGenBm.append(bmR);
			TslInst tsl;
			tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, 
						arPropInt, arPropDouble, arPropString ); // create new instance
			Map mapPStop;
			mapPStop.setPoint3d("ptEdge", ptEdge);
			mapPStop.setVector3d("vNormalEdge", vNormalEdge);
			tsl.setMap(mapPStop);
		}
	}
	
	if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( (bmPost.ptCen() - csEl.vecX() * 0.5 * dPostSize) - sp.ptCen()) )) > dEps ){
		Vector3d vNormalEdge = csEl.vecX();
		vNormalEdge.vis(bmPost.ptCen(), 1);
		Point3d ptEdge = bmPost.ptCen() - csEl.vecX() * 0.5 * (dPostSize - U(100));
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arGenBm.append(bmPost);
		TslInst tsl;
		tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
		Map mapPStop;
		mapPStop.setPoint3d("ptEdge", ptEdge);
		mapPStop.setVector3d("vNormalEdge", vNormalEdge);
		tsl.setMap(mapPStop);
	}
	
	if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( (bmPost.ptCen() + csEl.vecX() * 0.5 * dPostSize) - sp.ptCen()) )) > dEps ){
		Vector3d vNormalEdge = -csEl.vecX();
		vNormalEdge.vis(bmPost.ptCen(), 1);
		Point3d ptEdge = bmPost.ptCen() + csEl.vecX() * 0.5 * (dPostSize - U(100));
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arGenBm.append(bmPost);
		TslInst tsl;
		tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
		Map mapPStop;
		mapPStop.setPoint3d("ptEdge", ptEdge);
		mapPStop.setVector3d("vNormalEdge", vNormalEdge);
		tsl.setMap(mapPStop);
	}
	
	if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( bmRight.ptCen() - sp.ptCen()) )) > dEps ){
		String sScriptName = "KS-BeamCut";
		arEl.setLength(0);
		arEl.append(el);
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arPt.setLength(0);
		arPt.append(_Pt0 - csEl.vecY() * 0.5 * dPocketH);
		arPropDouble.setLength(0);
		arPropDouble.append(2 * dSpH);
		arPropDouble.append(3 * dPocketH);
		arPropDouble.append(dPocketW);
		TslInst tslBmCut;
		tslBmCut.dbCreate(sScriptName, vUcsX, vUcsY, arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString);
		
		Vector3d vNormalEdge = -csEl.vecX();
		vNormalEdge.vis(bmRight.ptCen(), 1);
		Point3d ptEdge = bmRight.ptCen() + 0.5 * bmRight.dD(vNormalEdge) * vNormalEdge;
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arGenBm.append(bmRight);
		TslInst tsl;
		tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString );
		Map mapPStop;
		mapPStop.setPoint3d("ptEdge", ptEdge);
		mapPStop.setVector3d("vNormalEdge", vNormalEdge);
		tsl.setMap(mapPStop);
	}
	
	if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( bmLeft.ptCen() - sp.ptCen()) )) > dEps ){
		String sScriptName = "KS-BeamCut";
		arEl.setLength(0);
		arEl.append(el);
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arPt.setLength(0);
		arPt.append(_Pt0 - csEl.vecY() * 0.5 * dPocketH);
		arPropDouble.setLength(0);
		arPropDouble.append(2 * dSpH);
		arPropDouble.append(3 * dPocketH);
		arPropDouble.append(dPocketW);
		TslInst tslBmCut;
		tslBmCut.dbCreate(sScriptName, vUcsX, vUcsY, arGenBm, arEl, arPt, arPropInt, arPropDouble, arPropString);

		
		Vector3d vNormalEdge = csEl.vecX();
		vNormalEdge.vis(bmLeft.ptCen(), 1);
		Point3d ptEdge = bmLeft.ptCen() + 0.5 * bmLeft.dD(vNormalEdge) * vNormalEdge;
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arGenBm.append(bmLeft);
		TslInst tsl;
		tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, 
					arPropInt, arPropDouble, arPropString ); // create new instance
		Map mapPStop;
		mapPStop.setPoint3d("ptEdge", ptEdge);
		mapPStop.setVector3d("vNormalEdge", vNormalEdge);
		tsl.setMap(mapPStop);

	}
	
	Point3d ptBmBotMin = bmBot.ptRef() + bmBot.vecX() * bmBot.dLMin();
	Point3d ptBmBotMax = bmBot.ptRef() + bmBot.vecX() * bmBot.dLMax();
	if( (0.5*sp.dW() - abs(csEl.vecX().dotProduct( ptBmBotMin +  - sp.ptCen()) )) > dEps || 
	    (0.5*sp.dW() - abs(csEl.vecX().dotProduct( ptBmBotMax +  - sp.ptCen()) )) > dEps){
		Vector3d vNormalEdge = csEl.vecY();
		vNormalEdge.vis(bmBot.ptCen(), 1);
		Point3d ptEdge = bmBot.ptCen() + 0.5 * bmBot.dD(vNormalEdge) * vNormalEdge;
		arGenBm.setLength(0);
		arGenBm.append(sp);
		arGenBm.append(bmBot);
		TslInst tsl;
		tsl.dbCreate(sName, vUcsX,vUcsY,arGenBm, arEl, arPt, 
					arPropInt, arPropDouble, arPropString ); // create new instance
		Map mapPStop;
		mapPStop.setPoint3d("ptEdge", ptEdge);
		mapPStop.setVector3d("vNormalEdge", vNormalEdge);
		tsl.setMap(mapPStop);
	}
}

//Create coverstrips, if needed.
if( dPostSize > U(100) ){
	double dGapShBm = U(1);
	
	double dStripW = dPostSize - U(100);
	double dStripL = csEl.vecY().dotProduct(bmBot.ptCen() - bmB.ptCen()) + 0.5 * (bmB.dH() + dBmH);
	if(bmB.dW() == U(142)){
		dStripL = dStripL - bmB.dH();
		ptPost = ptPost + csEl.vecY() * 0.5 * bmB.dH();
	}
	double dStripT = 0.5 * (dSpH - dBmW - 2 * dGapShBm);

	Sheet shStripsFront;
	Sheet shStripsBack;

	shStripsFront.dbCreate( ptPost + csEl.vecZ() * (0.5 *dBmW + dGapShBm), csEl.vecY(), csEl.vecZ(), csEl.vecX(),
						    dStripL, dStripT, dStripW, 0,1,0);
	shStripsFront.setColor(5);
	shStripsFront.assignToElementGroup(el,TRUE,0,'Z');

	shStripsBack.dbCreate( ptPost - csEl.vecZ() * (0.5 *dBmW + dGapShBm), csEl.vecY(), csEl.vecZ(), csEl.vecX(),
						    dStripL, dStripT, dStripW, 0,-1,0);
	shStripsBack.setColor(5);
	shStripsBack.assignToElementGroup(el,TRUE,0,'Z');
}

//Job's done
reportMessage("\nPointload is placed.");
eraseInstance();


#End
#BeginThumbnail






#End
