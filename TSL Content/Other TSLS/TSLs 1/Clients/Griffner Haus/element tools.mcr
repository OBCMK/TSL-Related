#Version 7
#BeginDescription
macro for element tools

to be used
select element

INFO: CHG- 07.12.2004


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
U(1,"mm");
int x,y,b;
PropDouble millDis ( 0, U(450), "distance Top/Bottom");
PropDouble millCenDis ( 1, U(600), "distance C/C");

if (_bOnInsert) {
	_Element.append(getElement());
	return;
}

// take each element________________________________________________________________________________________
for ( int i = 0; i < _Element.length(); i++) {
	// define element entities_________________________________________________________________________________
	Element elToUse = _Element[i];
	Beam arBeam[] = elToUse.beam();

	String strBM[] = {"E_O_M"};
	String strBMsec[] = {"E_I_M"};
	String strBD[] = {"T_D", "B_D"};

	//double millDis = U(650);
	//double millCenDis = U(600);
	double millWidth = U(300); 
	double millDepth = U(10);

	double drillDis = U(300);
	Vector3d vecEX = elToUse.vecX();
	Vector3d vecEY = elToUse.vecY();
	Vector3d vecEZ = elToUse.vecZ();

	String elCode = elToUse.code();
	int num[0], zoIndex[0];
	Vector3d vecZZ[0];
	//__###_________________set cutline codes_______________________________________________
	if ( elCode == "R") {
		num.setLength(4); 
		zoIndex.append( 1);	vecZZ.append( vecEZ);
		zoIndex.append( 3);	vecZZ.append( vecEZ);
		zoIndex.append( -1);	vecZZ.append( -vecEZ);
		zoIndex.append( -3);	vecZZ.append( -vecEZ);
	}
	if ( elCode == "H") {
		num.setLength(3); 
		zoIndex.append( 1);	vecZZ.append( vecEZ);
		zoIndex.append( 3);	vecZZ.append( vecEZ);
		zoIndex.append( -1);	vecZZ.append( -vecEZ);
	}	
	if ( elCode == "V") {
		num.setLength(3); 
		zoIndex.append( 1);	vecZZ.append( vecEZ);
		zoIndex.append( 3);	vecZZ.append( vecEZ);
		zoIndex.append( -1);	vecZZ.append( -vecEZ);
	}
	if ( elCode == "I") {
		num.setLength(2); 
		zoIndex.append( 1);	vecZZ.append( vecEZ);
		zoIndex.append( -1);	vecZZ.append( -vecEZ);
	}
	//__###_________________get special beams for tools_________________________________________
	for (int z = 0; z < arBeam.length(); z++){
		String codeBm = arBeam[z].name("beamcode").token(0);
		double lenBm = arBeam[z].solidLength();
		Point3d arPtMill[0];
		Vector3d vecBX = arBeam[z].vecX();
		Vector3d vecBY = arBeam[z].vecY();
		Vector3d vecBZ = arBeam[z].vecZ();
		//__##_____________tool for 90° edge___________________________________________________
		if ( strBM.find( codeBm) >= 0){		
			Point3d ptBmCen = arBeam[z].ptCen() + vecBZ*(arBeam[z].dH()/2);
			Point3d ptBmSt = ptBmCen + vecBX*(lenBm/2);
			Point3d ptBmEd = ptBmCen - vecBX*(lenBm/2);

			Point3d ptMill1 = ptBmSt - vecBX*millDis;
			Point3d ptMill2 = ptBmEd + vecBX*millDis;
			double MillDist = (ptMill1 - ptMill2).length();

			if ( millCenDis > MillDist){
				arPtMill.append( ptBmCen);
			}
			else {
				arPtMill.append( ptMill1);
				arPtMill.append( ptMill2);
			}
			for ( int x = 0; x < arPtMill.length(); x++){
				BeamCut mill1( arPtMill[x], vecBY, vecBX, vecBZ, U(250), millWidth, millDepth*2, 0,0,0);
				arBeam[z].addTool(mill1);
				for ( int c = 0; c < arBeam.length(); c++){
					arBeam[c].addTool( mill1);	
				}
			
				PLine plMill ( vecEZ);
				plMill.addVertex ( arPtMill[x] + vecEX*U(80) + vecEY*(millWidth/2 +U(20)));
				plMill.addVertex ( arPtMill[x] + vecEX*U(80) - vecEY*(millWidth/2 +U(20)));
				plMill.addVertex ( arPtMill[x] - vecEX*U(80) - vecEY*(millWidth/2 +U(20)));
				plMill.addVertex ( arPtMill[x] - vecEX*U(80) + vecEY*(millWidth/2 +U(20)));
				plMill.close();
				Body defBody ( plMill, vecEZ*U(300), 0);
				SolidSubtract defSoSu ( defBody, _kSubtract);
				Sheet arSuSheet[] = elToUse.sheet( 1);
				for ( int x = 0; x < arSuSheet.length(); x++){
					arSuSheet[x].addTool( defSoSu);
				}
			}
		}
		//__##_____________tool for drillings__________________________________________________
		if ( strBD.find ( codeBm) >= 0){
			Point3d ptBmCen = arBeam[z].ptCen() ;
			Point3d ptBmSt = ptBmCen + vecBX*(lenBm/2);

			int drillNum = lenBm/ drillDis;
			double realDis = lenBm/ drillNum;
			Point3d ptZ1 = elToUse.zone(1).ptOrg() + vecEZ*elToUse.zone(1).dH();
			Point3d ptZ3 = elToUse.zone(3).ptOrg() + vecEZ*elToUse.zone(3).dH();

			for ( int c = 0; c < (drillNum-1); c++){
				int zoInd = 1; int zoInd2 = 3;
				double depthD1  = U(100); double depthD2 = U(45);
				if ( elCode == "I" ) {
					zoInd = 6; zoInd2 = 6;
					depthD1 = U(65); depthD2 = U(15);
				}
				int num = c +1;
				Point3d ptDrillZ1 = ptBmSt - vecBX*(realDis* num);
				ptDrillZ1 = Line( ptDrillZ1, vecEZ).closestPointTo( ptZ1);
				Point3d ptDrillZ3 = ptBmSt - vecBX*(realDis* num);
				ptDrillZ3 = Line( ptDrillZ3, vecEZ).closestPointTo( ptZ3);
				
				ElemDrill elDrillZ1 ( zoInd, ptDrillZ1, -vecEZ, depthD1, U(10), 0);
				elToUse.addTool( elDrillZ1);
				ElemDrill elDrillZ3 ( zoInd2, ptDrillZ3, -vecEZ, depthD2, U(35), 0);
				elToUse.addTool( elDrillZ3);
			}
		}
	}
	//__###_________________create saw and mill lines_________________________________________________________
	for ( int z = 0; z < num.length(); z++){
		Sheet arSheet[] = elToUse.sheet(zoIndex[z]);
		double thick = arSheet[0].dH();
		Body orgBody;
		Body arBody[0];
		for ( int x = 0; x < arSheet.length(); x++){
			Body defBody = arSheet[x].realBody();
			orgBody = arSheet[0].realBody();
			_Pt0 = arSheet[0].ptRef();
			arBody.append(defBody);
		}
		
		for ( int x = 0; x < arBody.length(); x++){
			orgBody.addPart( arBody[x]);
		}
		//orgBody.vis(8);
		Plane  pl ( elToUse.ptOrg() + vecZZ[z]*thick , vecZZ[z]);
		PlaneProfile ppl = orgBody.extractContactFaceInPlane( pl , U(400));
		String sqMeter;
		if ( z == 1) sqMeter.formatUnit( ppl.area()/1000000, 2, 1);

		PLine plCutLine[]  = ppl.allRings();
		
		pl.vis(9);
		for ( int x = 0; x < plCutLine.length(); x++){
			Point3d arPt[] = plCutLine[x].vertexPoints(TRUE);
			plCutLine[x].setNormal( vecZZ[z]);
			
			if ( arPt.length() < 30 ) {
				ElemSaw elSaw ( zoIndex[z], plCutLine[x], thick, 0, 1, 1, 1);
				elToUse.addTool( elSaw);
				assignToElementGroup(_Element[i], TRUE, 0,'E');
			}
			if ( arPt.length() > 30 ) {
				ElemMill elMill ( zoIndex[z], plCutLine[x], thick, 0, 1, 1, 1);
				elToUse.addTool( elMill);
				assignToElementGroup(_Element[i], TRUE, 0,'E');
			}
		}
		Display dp1(1);
		dp1.textHeight(150);
		dp1.dimStyle("HSB25");
		dp1.showInDxa(TRUE);
		if ( z == 1) dp1.draw("Net " + sqMeter + " m2", _Element[i].ptOrg(), vecEX,vecEY,1,-1);
		_Pt0.vis(9);
	}
}


#End
#BeginThumbnail



#End
