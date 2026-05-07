#Version 7
#BeginDescription













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 8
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
* Revised: Anno Sportel 050404 - v1.0
* Change:  First revision
*
* Revised: Anno Sportel 050525 - v1.1
* Change: Update outer angles
*
* Revised: Anno Sportel 050609 - v1.2
* Change: Replace beamcut on beams with cut.
*
* Revised: Anno Sportel 050707 - v1.3
* Change: Cut sheetings mitred as well
*
* Revised: Anno Sportel 050707 - v1.4
* Change: Correct error on gap.
*
* Revised: Anno Sportel 051025 - v1.5
* Change: Apply tsl only if detail left or right has an override.
*
* Revised: Anno Sportel 051025 - v1.6
* Change: Create properties for gap per zone.
* 
* Revised: Anno Sportel 051025 - v1.7
* Change: Solve error on cutting of angle topplate.
* 
* Revised: Anno Sportel 071116 - v1.8
* Change: Endtools are added with _kStretchOnInsert
*/

Unit(1,"mm");
double dEps = U(0.1);

PropDouble dGapBm(0, U(0), T("Gap for zone 0"));
PropDouble dGapSh01(1, U(0), T("Gap for zone 1"));
PropDouble dGapSh02(2, U(0), T("Gap for zone 2"));
PropDouble dGapSh03(3, U(0), T("Gap for zone 3"));
PropDouble dGapSh04(4, U(0), T("Gap for zone 4"));
PropDouble dGapSh05(5, U(0), T("Gap for zone 5"));
PropDouble dGapSh06(6, U(0), T("Gap for zone 6"));
PropDouble dGapSh07(7, U(0), T("Gap for zone 7"));
PropDouble dGapSh08(8, U(0), T("Gap for zone 8"));
PropDouble dGapSh09(9, U(0), T("Gap for zone 9"));
PropDouble dGapSh10(10, U(0), T("Gap for zone 10"));

double arDGapSh[0]; 
int arNZoneIndex[0];
arDGapSh.append(dGapSh01);	arNZoneIndex.append(1);
arDGapSh.append(dGapSh02);	arNZoneIndex.append(2);
arDGapSh.append(dGapSh03);	arNZoneIndex.append(3);
arDGapSh.append(dGapSh04);	arNZoneIndex.append(4);
arDGapSh.append(dGapSh05);	arNZoneIndex.append(5);
arDGapSh.append(dGapSh06);	arNZoneIndex.append(-1);
arDGapSh.append(dGapSh07);	arNZoneIndex.append(-2);
arDGapSh.append(dGapSh08);	arNZoneIndex.append(-3);
arDGapSh.append(dGapSh09);	arNZoneIndex.append(-4);
arDGapSh.append(dGapSh10);	arNZoneIndex.append(-5);


if(_bOnInsert){
	_Pt0 = getPoint(); // first select the insertion point
	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect a set of elements",Element());

	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}

	return;
}

if(_Element.length() == 0)return;

Element arEl[0];
arEl.append(_Element);

for(int e=0;e<arEl.length();e++){
	Element el = arEl[e];
	
	if(_bOnDebug){
		Display dp(-1);
		GenBeam arGBm[] = el.genBeam();
		for(int i=0;i<arGBm.length();i++){
			GenBeam gBm = arGBm[i];
			dp.color(gBm.color());
			dp.draw(gBm.realBody());
		}
	}
	
	ElementWallSF elWallSF = (ElementWallSF)el;
	if( !elWallSF.bIsValid() )return;
	
	String sDetail = el.code()+"D8";
	
	PLine plEl = el.plOutlineWall();
	Point3d arPtEl[] = plEl.vertexPoints(TRUE);

	Point3d arPtFront[0];
	Point3d arPtBack[0];
	for(int i=0;i<arPtEl.length();i++){
		Point3d pt = arPtEl[i];
		if( abs(el.vecZ().dotProduct(el.ptOrg() - pt)) < dEps ){
			arPtFront.append(pt);
		}
		else{
			arPtBack.append(pt);
		}
	}

	if(arPtFront.length() == 0 || arPtBack.length() == 0)return;

	Line lnElVecX(el.ptOrg(), el.vecX()); 
	arPtFront = lnElVecX.orderPoints(arPtFront);
	Point3d ptFrontLeft = arPtFront[0];
	Point3d ptFrontRight = arPtFront[arPtFront.length() - 1];
	arPtBack = lnElVecX.orderPoints(arPtBack);
	Point3d ptBackLeft = arPtBack[0];
	Point3d ptBackRight = arPtBack[arPtBack.length() - 1];

	Vector3d vZLeft(ptBackLeft - ptFrontLeft);
	vZLeft.normalize();
	double dAngleLeft = el.vecZ().angleTo(vZLeft, el.vecY());
	if( abs(dAngleLeft) > dEps && elWallSF.constrDetailLeft() == sDetail ){
		Vector3d vX = el.vecY().crossProduct(vZLeft);
		vX.vis(ptBackLeft, 1);
		el.vecY().vis(ptBackLeft, 3);
		vZLeft.vis(ptBackLeft, 150);
		
		Cut cutBm(ptBackLeft - vX * 0.5 * dGapBm, vX);

		Beam arBm[] = el.beam();
		for(int i=0;i<arBm.length();i++){
			Beam bm = arBm[i];
			if( bm.vecX().isPerpendicularTo(vX) ){
				bm.addTool(cutBm,_kStretchOnInsert);			}
			else{
				Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				
				Point3d ptCenBmLeft = ptBackLeft - vZLeft * abs(0.5 * el.zone(0).dH()/cos(dAngleLeft)); ptCenBmLeft.vis();
				Line lnY(ptCenBmLeft , el.vecY());
				ptCenBmLeft = lnY.intersect(Plane(bm.ptCen(), el.vecZ().crossProduct(bm.vecX())),0);
			
			
				//Debug info
				double dTmp = bm.vecX().dotProduct(ptCenBmLeft - ptBmMin) * bm.vecX().dotProduct(ptCenBmLeft - ptBmMax);
				if( dTmp < 0 ){
					ptCenBmLeft .vis(3);
				}
				else{
					ptCenBmLeft .vis(1);
				}
				
				
				if( bm.vecX().dotProduct(ptCenBmLeft - ptBmMin) * bm.vecX().dotProduct(ptCenBmLeft - ptBmMax) < 0 ){
					bm.addTool(cutBm,_kStretchOnInsert);				}
			}
		}
		Sheet arSh[] = el.sheet();
		for(int i=0;i<arSh.length();i++){
			Sheet sh = arSh[i];
			Cut cutSh(ptBackLeft - vX * 0.5 * arDGapSh[arNZoneIndex.find(sh.myZoneIndex(),0)], vX);

			sh.addTool(cutSh);
		}
	}

	Vector3d vZRight(ptFrontRight - ptBackRight);
	vZRight.normalize();
	double dAngleRight = el.vecZ().angleTo(vZRight, el.vecY());
	if( abs(dAngleRight) > dEps && elWallSF.constrDetailRight() == sDetail ){
		Vector3d vX = el.vecY().crossProduct(vZRight);
		vX.vis(ptFrontRight, 1);
		el.vecY().vis(ptFrontRight, 3);
		vZRight.vis(ptFrontRight, 150);

		Cut cutBm(ptFrontRight - vX * 0.5 * dGapBm, vX);

		Beam arBm[] = el.beam();
		for(int i=0;i<arBm.length();i++){
			Beam bm = arBm[i];
			if( bm.vecX().isPerpendicularTo(vX) ){
				bm.addTool(cutBm,_kStretchOnInsert);			}
			else{
				Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				
				Point3d ptCenBmRight = ptFrontRight - vZRight * abs(0.5 * el.zone(0).dH()/cos(dAngleRight));
				Line lnY(ptCenBmRight, el.vecY());
				ptCenBmRight = lnY.intersect(Plane(bm.ptCen(), el.vecZ().crossProduct(bm.vecX())),0);
			
			
				//Debug info
				double dTmp = bm.vecX().dotProduct(ptCenBmRight - ptBmMin) * bm.vecX().dotProduct(ptCenBmRight - ptBmMax);
				if( dTmp < 0 ){
					ptCenBmRight.vis(3);
				}
				else{
					ptCenBmRight.vis(1);
				}
				
				
				if( bm.vecX().dotProduct(ptCenBmRight - ptBmMin) * bm.vecX().dotProduct(ptCenBmRight - ptBmMax) < 0 ){
					bm.addTool(cutBm,_kStretchOnInsert);				}
			}
		}
		Sheet arSh[] = el.sheet();
		for(int i=0;i<arSh.length();i++){
			Sheet sh = arSh[i];
			Cut cutSh(ptFrontRight - vX * 0.5 * arDGapSh[arNZoneIndex.find(sh.myZoneIndex(),0)], vX);

			sh.addTool(cutSh);
		}
	}
}	












#End
#BeginThumbnail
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
8HHHKJ.0****`"BBB@`HHHH`****`/__9
`










#End
