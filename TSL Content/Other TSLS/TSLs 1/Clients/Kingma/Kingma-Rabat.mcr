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
* Revised: Anno Sportel 050527
* Change: First revision
*
* Revised: Anno Sportel 051007
* Change: Tsl recognizes horizontal and vertical rabat in one element.
*
* Revised: Anno Sportel 060524
* Change: Add a new type: Vertical rabat that is oriented horizontal.
*
*/
Unit (1,"mm");
double dEps = U(0.1);

PropDouble dRabbetDepthH(0, U(6), "Sponning diepte (horizontaal)");
PropDouble dRabbetHeightH(1, U(17), "Sponning maat (horizontaal)");
PropDouble dRabbetWidthFrontV(2, U(15), "Sponning maat voor(verticaal)");
PropDouble dRabbetWidthBackV(3, U(33), "Sponning maat achter(verticaal)");

String arSLeftRight[] = {"Left", "Right"};
int arNLeftRight[] = {1, -1};
PropString sLeftRight(0,arSLeftRight, "Start verticaal rabat");
int nLeftRight = arNLeftRight[arSLeftRight.find(sLeftRight,0)];

String arSRabatH[] = {
	"BEKLEDING HORIZONTAAL",
	"BEKL. H"
};
String arSRabatV[] = {
	"BEKLEDING VERTICAAL",
	"BEKL. V"
};
String arSRabatHV[] = {
	"BEKLEDING VERTICAAL",
	"BEKL. H-V"
};

if(_bOnInsert){
	_Pt0 = getPoint(T("Select an insertion point"));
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

if(_Element.length()==0){eraseInstance();return;}

for(int e=0;e<_Element.length();e++){
	Element el = _Element[e];

	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

//	int arNZoneH[0];
//	int arNZoneV[0];
//	for(int i=-5;i<=5;i++){
//		String sMaterial = el.zone(i).material();
//		sMaterial.makeUpper();
//		if( arSRabatH.find(sMaterial) != -1 ) arNZoneH.append(i);
//		if( arSRabatV.find(sMaterial) != -1 ) arNZoneV.append(i);
//	}

	Sheet arSh[] = el.sheet();
	Sheet arShH[0];
	Sheet arShV[0];
	Sheet arShHV[0];
	for(int i=0;i<arSh.length();i++){
		Sheet sh = arSh[i];
		String sMaterial = sh.material();
		sMaterial.makeUpper();
//		if( arNZoneH.find(sh.myZoneIndex()) != -1 ) arShH.append(sh);
//		if( arNZoneV.find(sh.myZoneIndex()) != -1 ) arShV.append(sh);
		if( arSRabatH.find(sMaterial) != -1 ){
			arShH.append(sh);
		}
		if( arSRabatV.find(sMaterial) != -1 ){
			arShV.append(sh);
		}
		if( arSRabatHV.find(sMaterial) != -1 ){
			arShHV.append(sh);
		}
	}

	for(int i=0;i<arShH.length();i++){
		Sheet sh = arShH[i];
		int nSide = 1;
		if( sh.myZoneIndex() < 0 ) nSide = -1;	

		double dShY;
		double dMin;
		double dMax;
		int bMinMaxSet = FALSE;
		Body bdSh = sh.envelopeBody();
		Point3d arPtBdSh[] = bdSh.allVertices();
		for(int j=0;j<arPtBdSh.length();j++){
			Point3d pt = arPtBdSh[j];
			double dDist=el.vecY().dotProduct(pt - bdSh.ptCen());
			if( !bMinMaxSet ){
				bMinMaxSet = TRUE;
				dMin = dDist;
				dMax = dDist;
			}
			else{
				if( (dMin - dDist) > dEps ){
					dMin = dDist;
				}
				if( (dDist - dMax) > dEps ){
					dMax = dDist;
				}
			}
		}
		dShY = dMax - dMin;
//		reportNotice("\n dShY1: "+dShY);	
		
//		Point3d arPtSh[] = bdSh.intersectPoints(Line(sh.ptCen(), el.vecY()));
//		if( arPtSh.length() == 0 )continue;
//		dShY = (arPtSh[arPtSh.length() - 1] - arPtSh[0]).length();
//		reportNotice("\n dShY2: "+dShY);		
		//Cut front
//		Point3d ptBF = sh.ptCen() - vy * 0.5 * sh.solidLength() + vz * nSide * 0.5 * sh.dH();
		Point3d ptBF = sh.ptCen() - vy * 0.5 * dShY + vz * nSide * 0.5 * sh.dH();
		Point3d ptTF = sh.ptCen() + vy * 0.5 * dShY - vz * nSide * (0.5 * sh.dH() - dRabbetDepthH);

		Vector3d vYCutF(ptTF - ptBF);
		vYCutF.normalize();
		Vector3d vXCutF = vx;
		Vector3d vZCutF = vXCutF.crossProduct(vYCutF);
double d = sh.dH();
		BeamCut bCutF(ptBF, vXCutF, vYCutF, vZCutF, U(10000), U(500), U(50), 0, 0, nSide);
		sh.addTool(bCutF);
sh.ptCen().vis(2);
		//Cut back
		Point3d ptTB = sh.ptCen() - vy * (0.5 * dShY - dRabbetHeightH) - vz * nSide * (0.5 * sh.dH() - dRabbetDepthH);
		double dRico = dShY/(sh.dH() - dRabbetDepthH);ptTB.vis(1);
		Point3d ptBB = ptTB - vy * dRabbetHeightH + vz * nSide * (dRabbetHeightH/dRico);ptBB.vis(3);

		Vector3d vYCutB(ptBB - ptTB);
		vYCutB.normalize();
		Vector3d vXCutB = vx;
		Vector3d vZCutB = vXCutB.crossProduct(vYCutB);

		BeamCut bCutB(ptTB, vXCutB, vYCutB, vZCutB, U(20000), U(500), U(50), 0, 1, nSide);
		sh.addTool(bCutB);

		BeamCut bCutBack(ptTB, vx, vy, vz, U(20000), U(500), U(50), 0, -1, -nSide);
		sh.addTool(bCutBack);
	}

	for(int i=0;i<arShV.length();i++){
		Sheet sh = arShV[i];
		int nSide = 1;
		if( sh.myZoneIndex() < 0 ) nSide = -1;	

		Point3d ptBack = sh.ptCen() - vx * nLeftRight * (0.5 * sh.solidWidth() - dRabbetWidthBackV);
		BeamCut bCutBack(ptBack, vx, vy, vz, sh.solidWidth(), 1.1 * sh.solidLength(), sh.dH(), -nLeftRight, 0, -nSide); 
		sh.addTool(bCutBack);
		Point3d ptFront = sh.ptCen() + vx * nLeftRight * (0.5 * sh.solidWidth() - dRabbetWidthFrontV);
		BeamCut bCutFront(ptFront, vx, vy, vz, sh.solidWidth(), 1.1 * sh.solidLength(), sh.dH(), nLeftRight, 0, nSide); 
		sh.addTool(bCutFront);
	}
	
	for(int i=0;i<arShHV.length();i++){
		Sheet sh = arShHV[i];
		int nSide = 1;
		if( sh.myZoneIndex() < 0 ) nSide = -1;	

		Point3d ptBack = sh.ptCen() - vy * nLeftRight * (0.5 * sh.solidLength() - dRabbetWidthBackV);ptBack.vis();
		BeamCut bCutBack(ptBack, vx, vy, vz, sh.solidWidth(), 1.1 * sh.solidLength(), sh.dH(), 0, -nLeftRight, -nSide); 
		sh.addTool(bCutBack);
		Point3d ptFront = sh.ptCen() + vy * nLeftRight * (0.5 * sh.solidLength() - dRabbetWidthFrontV);ptFront.vis();
		BeamCut bCutFront(ptFront, vx, vy, vz, sh.solidWidth(), 1.1 * sh.solidLength(), sh.dH(), 0, nLeftRight, nSide); 
		sh.addTool(bCutFront);
	}
	
	if(_bOnDebug){
		GenBeam arGBm[] = el.genBeam();
		Display dp(-1);
		for(int i=0;i<arGBm.length();i++){
			GenBeam gBm = arGBm[i];
//			if( arNZoneH.find(gBm.myZoneIndex()) == -1 && arNZoneV.find(gBm.myZoneIndex()) == -1 )continue;
			dp.color(gBm.color());
			dp.draw(gBm.realBody());
		}
	}
}





#End
#BeginThumbnail






#End
