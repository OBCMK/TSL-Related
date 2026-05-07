#Version 7
#BeginDescription
macro for opening

to be used:
select midpoint of opening
select element

INFO: CHG - 07.12.2004

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords WI
#BeginContents
Unit (1, "mm");

PropDouble oWi ( 0, U(1000), "Width" );
PropDouble oHe ( 1, U(1300), "Height" );
PropDouble oEl ( 2, U(1110), "Elevation");
String arShape[] = {"rectengular", "round"};
PropString Shape (0, arShape, "Window Shape");
String arNoBm[] = {"False", "True"};
PropString NoBm ( 1, arNoBm, "no Beams");
PropString Notes ( 2, "", "Notes");
PropDouble topWidth ( 3, U(80), "width TopBeam");
PropDouble topHeight ( 4, U(160), "height TopBeam");
PropDouble movTopBm (5, U(-7.5), "offset TopBeam");
PropString matTopBm ( 3, "KVH80/160/reb", "Material top B");
PropDouble botWidth ( 6, U(60), "width BotBeam");
PropDouble botHeight ( 7, U(160), "height BotBeam");
PropDouble movBotBm ( 8, U(0), "offset BotBeam");
PropString matBotBm ( 4, "KVH60/160", "Material bot B");
PropDouble sidLWidth ( 9, U(80), "width left SideB");
PropDouble sidLHeight ( 10, U(160), "height left SideB");
PropDouble movSidLBm ( 11, U(-7.5), "offset left SideB");
PropString matSidLBm ( 5, "KVH80/160/reb", "Material left side B");
PropDouble sidRWidth ( 12, U(80), "width right SideB");
PropDouble sidRHeight ( 13, U(160), "height right SideB");
PropDouble movSidRBm ( 14, U(-7.5), "offset right SideB");
PropString matSidRBm ( 6, "KVH80/160/reb", "Material right side B");

String arYN[] = {"Yes", "No"};

if (_bOnInsert) {
	_Pt0 = getPoint("\nSelect start piont");
	_Element.append(getElement());

	return;
}

//__________________**_________________________definition element________________________________________
Element elToUse = _Element[0];
Beam arBeam[] = elToUse.beam();
Sheet arSheet[] = elToUse.sheet();
Point3d ptEOrg = elToUse.ptOrg();

Vector3d vecEX = elToUse.vecX();
Vector3d vecEY = elToUse.vecY();
Vector3d vecEZ = elToUse.vecZ();

//__________________**_________________________definition of points________________________________________
Point3d ptObo, ptOto, ptOsil, ptOsir;
Point3d ptOEg1, ptOEg2, ptOEg3, ptOEg4;
Point3d ptOCenter = Line ( _Pt0, vecEZ).closestPointTo(ptEOrg);
ptOCenter = Line( ptOCenter, vecEY).closestPointTo(ptEOrg);

ptObo = ptOCenter + vecEY*oEl;
ptOto = ptObo + vecEY*oHe;
ptOsil = ptOCenter - vecEX*( oWi/2);
ptOsir = ptOCenter + vecEX*( oWi/2);

ptOEg1 = Line ( ptObo, vecEX).closestPointTo(ptOsil);
ptOEg2 = Line ( ptOto, vecEX).closestPointTo(ptOsil);
ptOEg3 = Line ( ptOto, vecEX).closestPointTo(ptOsir);
ptOEg4 = Line ( ptObo, vecEX).closestPointTo(ptOsir);

ptOCenter.vis(8); ptEOrg.vis(3);
ptObo.vis(4);ptOto.vis(4);ptOsil.vis(4);ptOsir.vis(4);
ptOEg1.vis(2);ptOEg2.vis(2);ptOEg3.vis(2);ptOEg4.vis(2);

assignToElementGroup( elToUse, TRUE, 0,'T');

//__________________**_________________________definition of new beams___________________________________

PropInt BT (0, 1, "Beam on top");
PropInt BB (1, 1, "Beam on bottom");
PropInt BL (2, 1, "Beam on left");
PropInt BR (3, 1, "Beam on right");

PropInt aBT (4, 0, "Beam on topleft");
PropInt aBB (5, 0, "Beam on topright");
PropInt aBL (6, 0, "Beam on bot/left");
PropInt aBR (7, 0, "Beam on bot/right");

PropDouble mTL (15, 0, "move Value top/left");
PropDouble mTR (16, 0, "move Value top/right");
PropDouble mBL (17, 0, "move Value bot/left");
PropDouble mBR (18, 0, "move Value bot/right");

PropDouble anTL (19, 45, "angle top/left");
PropDouble anTR (20, 45, "angle top/right");
PropDouble anBL (21, 45, "angle bot/left");
PropDouble anBR (22, 45, "angle bot/right");


Beam NBmT[BT];		// array for beams on top of opening
Beam NBmB[BB];		// array for beams on bottom of opening
Beam NBmL[BL];		// array for beams on left side of opening
Beam NBmR[BR];		// array for beams on right side of opening

Beam NBmS;			// beam for construct splitted studs

Beam arStBmV[0];		// array for horizontal beams-> only for contact function
Beam arStBmH[0];		// array for vertical beams-> only for contact function

Beam NaBmTL[aBT];		// angeld beam in opening -> top left
Beam NaBmTR[aBB];		// angeld beam in opening -> top right
Beam NaBmBL[aBL];		// angeld beam in opening -> bottom left
Beam NaBmBR[aBR];		// angeld beam in opening -> bottom right

double movaBmTL, movaBmTR, movaBmBL, movaBmBR;
movaBmTL = mTL; movaBmTR = mTR; movaBmBL = mBL; movaBmBR = mBR;

double agBmTL = anTL;double agBmTR = anTR;double agBmBL = anBL;double agBmBR = anBR;

Vector3d vecBmTRX = cos( agBmTR )* vecEX - sin(agBmTR )* vecEY;
Vector3d vecBmTRY = cos(90- agBmTR )* vecEX + sin(90- agBmTR )* vecEY;

Vector3d vecBmTLX = cos(agBmTL )* -vecEX - sin(agBmTL )* vecEY;
Vector3d vecBmTLY = cos(90- agBmTL )* -vecEX + sin(90-agBmTL )* vecEY;

Vector3d vecBmBRX = cos(agBmBR )* vecEX + sin(agBmBR )* vecEY;
Vector3d vecBmBRY = cos(90- agBmBR )* vecEX - sin(90- agBmBR )* vecEY;

Vector3d vecBmBLX = cos(agBmBL )* -vecEX + sin(agBmBL )* vecEY;
Vector3d vecBmBLY = cos(90- agBmBL )* -vecEX - sin(90- agBmBL )* vecEY;

Vector3d arVecOpX[0]; Vector3d arVecOpY[0];

vecBmTRX.vis( ptOto, 8); vecBmTRY.vis( ptOto, 8); vecBmTRX.vis( ptOto, 8); vecBmTRY.vis( ptOto, 8);
vecBmBLX.vis( ptObo, 8); vecBmBRX.vis( ptObo, 8); vecBmBLY.vis( ptObo, 8); vecBmBRY.vis( ptObo, 8);

	//__________________**entities of new beams**______________________
	String arNBmCode[0];		// array of codes for new beams
	arNBmCode.append( "bmT_" + _ThisInst.handle()); arNBmCode.append( "bmB_" + _ThisInst.handle());
	arNBmCode.append( "bmL_" + _ThisInst.handle()); arNBmCode.append( "bmR_" + _ThisInst.handle());
	arNBmCode.append( "bmTL_" + _ThisInst.handle()); arNBmCode.append( "bmTR_" + _ThisInst.handle());
	arNBmCode.append( "bmBL_" + _ThisInst.handle()); arNBmCode.append( "bmBR_" + _ThisInst.handle());

	String NBmSTCode = "bmST" + _ThisInst.handle();	// code for splitted beam on top
	String NBmSBCode = "bmSB" + _ThisInst.handle();	// code for splitted beam on bottom

	String arBM[] = {"","E"};		//array of codes for regular studs
	String arBmV[] = {"B", "T", "G"};	//array of codes for regular horizontal beams
	String arBmH[] = {"", "E"};			// array of codes for regular vertical beams

	double NBmWid[0];					// width
	NBmWid.append( topWidth);		// -> top beams
	NBmWid.append( botWidth);		// -> bottom beams
	NBmWid.append( sidLWidth);		// -> left beams
	NBmWid.append( sidRWidth);		// -> right beams

	double NBmHei[0];					// height
	NBmHei.append( topHeight);		// -> top beams 
	NBmHei.append( botHeight);		// -> bottom beams
	NBmHei.append( sidLHeight);		// -> left beams
	NBmHei.append( sidRHeight);		// -> right beams

	double movNBmVal[0] ;			
	movNBmVal.append( movTopBm);			// -> move value for top beams
	movNBmVal.append( movBotBm);			// -> move value for bottom beams
	movNBmVal.append( movSidLBm);			// -> move value for left beams
	movNBmVal.append( movSidRBm);			// -> move value for right beams

	double NBmSWid = U(60);						// width of splitted beams
	double NBmSHei = elToUse.zone(0).dH();		// heigth of splitted beams

	//__________________**seperate definition for split beam function**______________________
	Point3d ptSpBmO, ptSpBmT, ptSpBmB;	

//__________________**_________________________definition for sheets_______________________________________
//________** internal//external**__________					
PropString coISh (7, arYN, "cutout for internal Sheet");
PropString coESh (8, arYN, "cutout for external Sheet");

PropDouble offTopZ1( 23, U(22.5), "offset Top Z1");
PropDouble offBotZ1( 24, U(0), "offset Bot Z1");
PropDouble offSidLZ1( 25, U(22.5), "offset Side Left Z1");
PropDouble offSidRZ1( 26, U(22.5), "offset Side Right Z1");

PropDouble offTopZ2( 27, U(22.5), "offset Top Z2");
PropDouble offBotZ2( 28, U(0), "offset Bot Z2");
PropDouble offSidLZ2( 29, U(22.5), "offset Side Left Z2");
PropDouble offSidRZ2( 30, U(22.5), "offset Side Right Z2");

PropDouble offTopZ3( 31, U(22.5), "offset Top Z3");
PropDouble offBotZ3( 32, U(0), "offset Bot Z3");
PropDouble offSidLZ3( 33, U(22.5), "offset Side Left Z3");
PropDouble offSidRZ3( 34, U(22.5), "offset Side Right Z3");

PropDouble offTopZ4( 35, U(22.5), "offset Top Z4");
PropDouble offBotZ4( 36, U(0), "offset Bot Z4");
PropDouble offSidLZ4( 37, U(22.5), "offset Side Left Z4");
PropDouble offSidRZ4( 38, U(22.5), "offset Side Right Z4");

PropDouble offTopZ6( 39, U(-7.5), "offset Top Z6");
PropDouble offBotZ6( 40, U(0), "offset Bot Z6");
PropDouble offSidLZ6( 41, U(-7.5), "offset Side Left Z6");
PropDouble offSidRZ6( 42, U(-7.5), "offset Side Right Z6");

PropDouble offTopZ7( 43, U(-7.5), "offset Top Z7");
PropDouble offBotZ7( 44, U(0), "offset Bot Z7");
PropDouble offSidLZ7( 45, U(-7.5), "offset Side Left Z7");
PropDouble offSidRZ7( 46, U(-7.5), "offset Side Right Z7");

PropDouble offTopZ8( 47, U(-7.5), "offset Top Z8");
PropDouble offBotZ8( 48, U(0), "offset Bot Z8");
PropDouble offSidLZ8( 49, U(-7.5),  "offset Side Left Z8");
PropDouble offSidRZ8( 50, U(-7.5), "offset Side Right Z8");

PropDouble offTopZ9( 51, U(-7.5), "offset Top Z9");
PropDouble offBotZ9( 52, U(0), "offset Bot Z9");
PropDouble offSidLZ9( 53, U(-7.5), "offset Side Left Z9");
PropDouble offSidRZ9( 54, U(-7.5), "offset Side Right Z9");

PLine poZA[10];
PLine poSawZA[10];
Point3d ptSawZ1[0];

Point3d middle[0];
double len[0], mov[0];
String posNam[0];
Vector3d vecNShX[0], vecNShY[0];

double arValZT[0], arValZB[0], arValZL[0], arValZR[0];		// value top, bottom, side

String codeSh[] = {"Battens33mm", "Battens20mm"};
String NShCode = "Bat_" + _ThisInst.handle();	// code for splitted beam on top

arValZT.append( offTopZ1); arValZT.append( offTopZ2); arValZT.append( offTopZ3); arValZT.append( offTopZ4);
arValZT.append( offTopZ6); arValZT.append( offTopZ7); arValZT.append( offTopZ8); arValZT.append( offTopZ9);

arValZB.append( offBotZ1); arValZB.append( offBotZ2); arValZB.append( offBotZ3); arValZB.append( offBotZ4);
arValZB.append( offBotZ6); arValZB.append( offBotZ7); arValZB.append( offBotZ8); arValZB.append( offBotZ9);

arValZL.append( offSidLZ1); arValZL.append( offSidLZ2); arValZL.append( offSidLZ3); arValZL.append( offSidLZ4);
arValZL.append( offSidLZ6); arValZL.append( offSidLZ7); arValZL.append( offSidLZ8); arValZL.append( offSidLZ9);

arValZR.append( offSidRZ1); arValZR.append( offSidRZ2); arValZR.append( offSidRZ3); arValZR.append( offSidRZ4);
arValZR.append( offSidRZ6); arValZR.append( offSidRZ7); arValZR.append( offSidRZ8); arValZR.append( offSidRZ9);

//__________________**_________________________definition for check function_________________________________
double distBm , distOp1, distOp2;		
Point3d contBm, contPtOp1, contPtOp2;		

contPtOp1 = Line( ptOsil, vecEY).closestPointTo(ptEOrg);		// set control points
contPtOp2 = Line( ptOsir, vecEY).closestPointTo(ptEOrg);		// set control points

distOp1 = (ptEOrg - contPtOp1).length();		// double for measurements
distOp2 = (ptEOrg - contPtOp2).length();		// double for measurements

Point3d arPtBm[0];		// list up center point of erased beams
String strMatDelBm;
arPtBm.setLength(0);
if ( _bOnRecalc || _bOnElementConstructed || _bOnInsert){
//__________________**_________________________check tsl beams___________________________________________
	for ( int i = 0; i < arBeam.length(); i++){
		String codeBm = arBeam[i].name("beamcode").token(0);
		contBm = Line( arBeam[i].ptCen(), vecEY).closestPointTo(ptEOrg);
		contBm = Line( contBm, vecEZ).closestPointTo(ptEOrg);
		distBm = ( ptEOrg - contBm).length();
		if ( distBm > distOp1 && distBm < distOp2 ){
			if (arBM.find(codeBm)>=0) {
				arPtBm.append(arBeam[i].ptCen());
				strMatDelBm = arBeam[i].name("name").token(0);
				if ( NoBm == "False"){
					arBeam[i].dbErase();
				}
			}
		} 
		else{
			String arBmCode = arBeam[i].name("beamcode").token(0);
			if ( arBmCode == NBmSBCode) arBeam[i].dbErase();
			if ( arBmCode == NBmSTCode) {
				arBeam[i].setBeamCode("");
				for ( int x = 0; x < arBeam.length(); x++){
					String arSBm = arBeam[x].name("beamcode").token(0);
					if ( arBmV.find( arSBm) >=0){
						arBeam[i].stretchDynamicTo(arBeam[x]); // function for contact cut
					}
				}
			}
		}
	}
	
	//__________________**_________________________erase tsl beams___________________________________________
	for ( int i = 0; i < arBeam.length(); i++){
		String codeBm = arBeam[i].name("beamcode").token(0);
		if ( arNBmCode.find(codeBm)>=0){ 
			arBeam[i].dbErase();
		}
	}
	reportMessage ( arSheet.length());
	for ( int i = 0; i < arSheet.length(); i++){
		if ( NShCode == arSheet[i].name()){
			arSheet[i].dbErase();
		}
	}

	//__________________**_________________________set priority _______________________________________________
	String priBm = "V";					// priority for beams -> H-(horizontal) or V-(vertical) are available
	
	if ( priBm == "V") {
		for ( int i = 0; i < arBeam.length(); i++){
			String codeBm = arBeam[i].name("beamcode").token(0);
			if ( arBmV.find( codeBm) >= 0){
	//			reportMessage ("!!" + codeBm + "!!");
				arStBmV.append(arBeam[i]);
			}
		}
	}
	else if ( priBm == "H"){
		for ( int i = 0; i < arBeam.length(); i++){
			String codeBm = arBeam[i].name("beamcode").token(0);
			if ( arBmH.find( codeBm) >= 0){
	//			reportMessage ("!!" + codeBm + "!!");
				arStBmH.append(arBeam[i]);
			}
		}
	}
	
	//__________________**_________________________create tsl beams______________________  ____________________
	if ( NoBm == "False"){
		for ( int i = 0; i < NBmT.length(); i++){
			Point3d ptBmT = ptOto + (( NBmWid[0]/ 2)+ movNBmVal[0])* vecEY;
			NBmT[i].dbCreate( ptBmT, vecEX, vecEY, vecEZ, U(100), NBmWid[0], NBmHei[0], 0, 0, -1);	
			NBmT[i].setBeamCode( arNBmCode[0]);
			NBmT[i].setName( matTopBm);
			NBmT[i].setColor(36);
			NBmT[i].assignToElementGroup( elToUse, TRUE, 0, 'Z');
			movNBmVal[0] = movNBmVal[0]+ NBmWid[0];
			vecNShX.append( vecEX); vecNShY.append( -vecEY);posNam.append( "T");
		}
		for ( int i = 0; i < NBmB.length(); i++){
			Point3d ptBmB = ptObo - (( NBmWid[1]/ 2)+ movNBmVal[1])* vecEY;
			NBmB[i].dbCreate( ptBmB, vecEX, vecEY, vecEZ, U(100), NBmWid[1], NBmHei[1], 0, 0, -1);	
			NBmB[i].setBeamCode( arNBmCode[1]);
			NBmB[i].setName( matBotBm  );
			NBmB[i].setColor(36);
			NBmB[i].assignToElementGroup(elToUse, TRUE, 0, 'Z');
			movNBmVal[1] = movNBmVal[1]+ NBmWid[1];
			vecNShX.append( -vecEX); vecNShY.append( vecEY);posNam.append( "B");
		}
		for ( int i = 0; i < NBmL.length(); i++){
			Point3d ptBmL = ptOEg1 - (( NBmWid[2]/2)+ movNBmVal[2])* vecEX;
			NBmL[i].dbCreate( ptBmL, vecEY, vecEX, vecEZ, U(100), NBmWid[2], NBmHei[2], 0, 0, -1);	
			NBmL[i].setBeamCode( arNBmCode[2]);
			NBmL[i].setName( matSidLBm );
			NBmL[i].setColor(36);
			NBmL[i].assignToElementGroup(elToUse, TRUE, 0, 'Z');
			movNBmVal[2] = movNBmVal[2] + NBmWid[2];
			vecNShX.append( -vecEY); vecNShY.append( vecEX);posNam.append( "L");
		}	
		for ( int i = 0; i < NBmR.length(); i++){
			Point3d ptBmR = ptOEg4 + (( NBmWid[3]/2)+ movNBmVal[3])* vecEX;
			NBmR[i].dbCreate( ptBmR , vecEY, vecEX, vecEZ, U(100), NBmWid[3], NBmHei[3], 0, 0, -1);	
			NBmR[i].setBeamCode( arNBmCode[3]);
			NBmR[i].setName( matSidRBm );
			NBmR[i].setColor(36);
			NBmR[i].assignToElementGroup(elToUse, TRUE, 0, 'Z');
			movNBmVal[3] = movNBmVal[3] + NBmWid[3];
			vecNShX.append( vecEY); vecNShY.append( -vecEX);posNam.append( "R");
		}
	}
	
	//____________**____________ function to stretch beams in horizontal or vertical direction_______________________
	if ( arStBmH.length() != 0){						// horizontal
		for ( int x = 0; x < arStBmH.length(); x ++){
			for ( int i = 0; i < NBmT.length(); i ++){					// top
				NBmT[i].stretchDynamicTo(arStBmH[x]);
			}
			for ( int i = 0; i < NBmB.length(); i ++){					// bottom
				NBmB[i].stretchDynamicTo(arStBmH[x]);
			}	
		}
		if ( NBmT.length() != 0) {									// top beam -> true
			for ( int i = 0; i < NBmL.length(); i ++){					// left	
				NBmL[i].stretchDynamicTo(NBmT[0]); 		
			}
			for ( int i = 0; i < NBmR.length(); i ++){					// right
				NBmR[i].stretchDynamicTo(NBmT[0]); 
			}
		}
		else {														// top beam -> flase
			for ( int y = 0; y < arBeam.length(); y++){
				String codeBm = arBeam[y].name("beamcode").token(0);
				if ( arBmV.find(codeBm) >= 0 ){
					for ( int i = 0; i < NBmL.length(); i ++){			// left
						NBmL[i].stretchDynamicTo( arBeam[y]); 
					}
					for ( int i = 0; i < NBmR.length(); i ++){			// right
						NBmR[i].stretchDynamicTo( arBeam[y]); 
					}
				}
			}
		}
		if ( NBmB.length() != 0) {									// bottom beam -> true
			for ( int i = 0; i < NBmL.length(); i ++){					// left 
				NBmL[i].stretchDynamicTo(NBmB[0]); 
			}
			for ( int i = 0; i < NBmR.length(); i ++){					// right
				NBmR[i].stretchDynamicTo(NBmB[0]); 
			}
		}
		else {														// bottom beam -> false
			for ( int y = 0; y < arBeam.length(); y++){
				String codeBm = arBeam[y].name("beamcode").token(0);
				if ( arBmV.find(codeBm) >= 0 ){
					for ( int i = 0; i < NBmL.length(); i ++){			// left
						NBmL[i].stretchDynamicTo( arBeam[y]); 
					}
					for ( int i = 0; i < NBmR.length(); i ++){			// right
						NBmR[i].stretchDynamicTo( arBeam[y]); 
					}
				}
			}
		}
	}
	if ( arStBmV.length() != 0){						// vertical
		for ( int x = 0; x < arStBmV.length(); x ++){
			for ( int i = 0; i < NBmL.length(); i++){
				NBmL[i].stretchDynamicTo(arStBmV[x]); 
			}
			for ( int i = 0; i < NBmR.length(); i++){
				NBmR[i].stretchDynamicTo(arStBmV[x]); 
			}
		}
		for ( int i = 0; i < NBmT.length(); i++){
	  		NBmT[i].stretchDynamicTo(NBmL[0]); 
			NBmT[i].stretchDynamicTo(NBmR[0]); 
		}
		for ( int i = 0; i < NBmB.length(); i++){
			NBmB[i].stretchDynamicTo(NBmL[0]); 
			NBmB[i].stretchDynamicTo(NBmR[0]);
		}
	}
	if ( NBmT.length() != 0){
		middle.append(NBmT[0].ptCen()); len.append( NBmT[0].solidLength()); mov.append( NBmT[0].dW()/2);
	}
	if ( NBmB.length() != 0){
		middle.append(NBmB[0].ptCen()); len.append( NBmB[0].solidLength()); mov.append( NBmB[0].dW()/2);
	}
	if ( NBmL.length() != 0){
		middle.append(NBmL[0].ptCen()); len.append( NBmL[0].solidLength()); mov.append( NBmL[0].dW()/2);
	}
	if ( NBmR.length() != 0){
		middle.append(NBmR[0].ptCen()); len.append( NBmR[0].solidLength()); mov.append( NBmR[0].dW()/2);
	}
	double movNBmSpT = NBmWid[0] *(NBmT.length());	// move value for starting point on top
	double movNBmSpB = NBmWid[1] *(NBmT.length());	// move value for starting point on bottom
	//__________________**_________________________create splitted beams______________________________________
	if ( NoBm == "False"){
		for ( int i = 0; i < arPtBm.length(); i++){
			ptSpBmO = arPtBm[i];												// origin point
			ptSpBmT = Line( ptSpBmO, vecEY).closestPointTo(ptOto);		// define top point
			ptSpBmT = ptSpBmT + ( movNBmSpT + topWidth)* vecEY;
			ptSpBmB = Line( ptSpBmO, vecEY).closestPointTo(ptObo);		// define bottom point
			ptSpBmB = ptSpBmB - ( movNBmSpB + botWidth)* vecEY;
			
		//____________________________**creat top beam**_____________________________________________
			if ( NBmT.length() != 0){
				Point3d ptOrgMid;
				NBmS.dbCreate( ptSpBmT, vecEY, vecEX, vecEZ, U(100), NBmSWid, NBmSHei, 0, 0, 0);	
				NBmS.setBeamCode( NBmSTCode);
				NBmS.setName( strMatDelBm  );
				NBmS.setColor(32);
				NBmS.assignToElementGroup(elToUse, TRUE, 0, 'T');
				NBmS.stretchDynamicTo(NBmT[NBmT.length()-1]);
				for (int x = 0; x < arBeam.length(); x++){
					String codeBm = arBeam[x].name("beamcode").token(0);
					if ( codeBm == "T"){
						NBmS.stretchDynamicTo(arBeam[x]);
						ptOrgMid = NBmS.ptCen();
					}
				} 
			}
			//____________________________**creat bottom beam**__________________________________________
			if ( NBmB.length() != 0){
				NBmS.dbCreate( ptSpBmB, vecEY, vecEX, vecEZ, U(100), NBmSWid, NBmSHei, 0, 0, 0);	
				NBmS.setBeamCode( NBmSBCode);
				NBmS.setName( strMatDelBm );
				NBmS.setColor(32);
				NBmS.assignToElementGroup(elToUse, TRUE, 0, 'T');
				NBmS.stretchDynamicTo(NBmB[NBmB.length()-1]); 
				for (int x = 0; x < arBeam.length(); x++){
					String codeBm = arBeam[x].name("beamcode").token(0);
					if ( codeBm == "B"){
						NBmS.stretchDynamicTo(arBeam[x]);
					}
				} 
			}
		}
		
		if ( NBmT.length() !=0){
			for ( int i = 0; i < NaBmTL.length(); i++){
				Point3d ptaBmInst = ptOto - movaBmTL*vecEX;
				NaBmTL[i].dbCreate( ptaBmInst + (movNBmVal[0]-NBmWid[0])*vecBmTLY, vecBmTLX, vecBmTLY, vecEZ, U(100), NBmWid[0], NBmHei[0], 1, 1, -1);	
				NaBmTL[i].setBeamCode( arNBmCode[4]);
				NaBmTL[i].setName( matTopBm );
				NaBmTL[i].setColor(32);
				NaBmTL[i].assignToElementGroup(elToUse, TRUE, 0, 'T');
				NaBmTL[i].stretchDynamicTo( NBmT[0]);
				NaBmTL[i].stretchDynamicTo( NBmL[0]);
				middle.append(NaBmTL[0].ptCen()); len.append( NaBmTL[0].solidLength()); mov.append( NaBmTL[0].dW()/2);
				vecNShX.append( vecBmTLX); vecNShY.append( -vecBmTLY); posNam.append( "T");
			}
		}
		if ( NBmT.length() !=0){
			for ( int i = 0; i < NaBmTR.length(); i++){
				Point3d ptaBmInst = ptOto + movaBmTL*vecEX;
				NaBmTR[i].dbCreate( ptaBmInst + (movNBmVal[0]-NBmWid[0])*vecBmTRY, vecBmTRX, vecBmTRY, vecEZ, U(100), NBmWid[0], NBmHei[0], 1, 1, -1);	
				NaBmTR[i].setBeamCode( arNBmCode[5]);
				NaBmTR[i].setName(matTopBm );
				NaBmTR[i].setColor(32);
				NaBmTR[i].assignToElementGroup(elToUse, TRUE, 0, 'T');
				NaBmTR[i].stretchDynamicTo( NBmT[0]);
				NaBmTR[i].stretchDynamicTo( NBmR[0]);
				middle.append(NaBmTR[0].ptCen()); len.append( NaBmTR[0].solidLength()); mov.append( NaBmTR[0].dW()/2);
				vecNShX.append( vecBmTRX); vecNShY.append( -vecBmTRY); posNam.append( "T");
			}
		}
		if ( NBmB.length() !=0){
			for ( int i = 0; i < NaBmBL.length(); i++){
				Point3d ptaBmInst = ptObo - movaBmBL*vecEX;
				NaBmBL[i].dbCreate( ptaBmInst + (movNBmVal[1]-NBmWid[1])*vecBmBLY, vecBmBLX, vecBmBLY, vecEZ, U(100), NBmWid[1], NBmHei[1], 1, 1, -1);	
				NaBmBL[i].setBeamCode( arNBmCode[6]);
				NaBmBL[i].setName( matBotBm  );
				NaBmBL[i].setColor(32);
				NaBmBL[i].assignToElementGroup(elToUse, TRUE, 0, 'T');
				NaBmBL[i].stretchDynamicTo( NBmB[0]);
				NaBmBL[i].stretchDynamicTo( NBmL[0]);
				middle.append(NaBmBL[0].ptCen()); len.append( NaBmBL[0].solidLength()); mov.append( NaBmBL[0].dW()/2);
				vecNShX.append( vecBmBLX); vecNShY.append( -vecBmBLY); posNam.append( "B");
			}
		}
		if ( NBmB.length() !=0){
			for ( int i = 0; i < NaBmBR.length(); i++){
				Point3d ptaBmInst = ptObo + movaBmBR*vecEX;
				NaBmBR[i].dbCreate( ptaBmInst + (movNBmVal[1]-NBmWid[1])*vecBmBRY, vecBmBRX, vecBmBRY, vecEZ, U(100), NBmWid[1], NBmHei[1], 1, 1, -1);	
				NaBmBR[i].setBeamCode( arNBmCode[7]);
				NaBmBL[i].setName( matBotBm  );
				NaBmBR[i].setColor(32);
				NaBmBR[i].assignToElementGroup(elToUse, TRUE, 0, 'T');
				NaBmBR[i].stretchDynamicTo( NBmB[0]);
				NaBmBR[i].stretchDynamicTo( NBmR[0]);
				middle.append(NaBmBR[0].ptCen()); len.append( NaBmBR[0].solidLength()); mov.append( NaBmBR[0].dW()/2);
				vecNShX.append( vecBmBRX); vecNShY.append( -vecBmBRY); posNam.append( "B");
			}
		}
	}
}
	//_____________________internal sheets_____________________________
	Plane plaT[0], plaB[0], plaL[0], plaR[0], plaTL[0], plaTR[0], plaBR[0], plaBL[0];
	Line liT[0], liB[0], liL[0], liR[0], liTL[0], liTR[0], liBR[0], liBL[0];
	
	for ( int i = 0; i < 8 ; i++){
		Plane defplaT( ptOto + arValZT[i] * vecEY, -vecEY);		plaT.append( defplaT);
		Plane defplaB( ptObo - arValZB[i] * vecEY, vecEY);		plaB.append( defplaB);
		Plane defplaL( ptOsil - arValZL[i] * vecEX, vecEX);			plaL.append( defplaL);
		Plane defplaR( ptOsir + arValZR[i] * vecEX, -vecEX);		plaR.append( defplaR);
	
		Line defliT( ptOto + arValZT[i] * vecEY, vecEX);			liT.append( defliT);
		Line defliB( ptObo - arValZB[i] * vecEY, vecEX);			liB.append( defliB);
		Line defliL( ptOsil - arValZL[i] * vecEX, vecEY);			liL.append( defliL);
		Line defliR( ptOsir + arValZR[i] * vecEX, vecEY);			liR.append( defliR);
	
		if ( NaBmTL.length() != 0){
			Plane defplaTL( ptOto - movaBmTL*vecEX + arValZT[i]*vecBmTLY, vecBmTLX);		plaTL.append( defplaTL);
			Line defliTL( ptOto - movaBmTL*vecEX + arValZT[i]*vecBmTLY, vecBmTLX);			liTL.append( defliTL);
		}
		if ( NaBmTR.length() != 0){
			Plane defplaTR( ptOto + movaBmTR*vecEX + arValZT[i]*vecBmTRY, vecBmTRX);		plaTR.append( defplaTR);
			Line defliTR( ptOto + movaBmTR*vecEX + arValZT[i]*vecBmTRY, vecBmTRX);			liTR.append( defliTR);
		}
		if ( NaBmBL.length() != 0){
			Plane defplaBL( ptObo - movaBmBL*vecEX + arValZB[i]*vecBmBLY, vecBmBLX);		plaBL.append( defplaBL);
			Line defliBL( ptObo - movaBmBL*vecEX + arValZB[i]*vecBmBLY, vecBmBLX);			liBL.append( defliBL);
		}	
		if ( NaBmBR.length() != 0){
			Plane defplaBR( ptOto + movaBmBR*vecEX + arValZB[i]*vecBmBRY, vecBmBRX);	plaBR.append( defplaBR);
			Line defliBR( ptObo + movaBmBR*vecEX + arValZB[i]*vecBmBRY, vecBmBRX);		liBR.append( defliBR);
		}
	}
	for ( int i = 0; i < 8; i++){
		if ( liTL.length() ==0){
			poZA[i].addVertex( liL[i].intersect( plaT[i],0));
		}
		else{
			poZA[i].addVertex( liTL[i].intersect( plaL[i],0));		
			poZA[i].addVertex( liTL[i].intersect( plaT[i],0));
		}
		if ( liTR.length() ==0){
			poZA[i].addVertex( liR[i].intersect( plaT[i],0));
		}
		else{
			poZA[i].addVertex( liTR[i].intersect( plaT[i],0));		
			poZA[i].addVertex( liTR[i].intersect( plaR[i],0));
		}
		if ( liBR.length() ==0){
			poZA[i].addVertex( liR[i].intersect( plaB[i],0));
		}
		else{
			poZA[i].addVertex( liBR[i].intersect( plaR[i],0));		
			poZA[i].addVertex( liBR[i].intersect( plaB[i],0));
		}
		if ( liBL.length() ==0){
			poZA[i].addVertex( liL[i].intersect( plaB[i],0));
		}
		else{
			poZA[i].addVertex( liBL[i].intersect( plaB[i],0));		
			poZA[i].addVertex( liBL[i].intersect( plaL[i],0));
		}
		poZA[i].close();
	}
	int run = 1; int zoInd = 1;int forV;
	if ( coISh == "No") forV = 4;
	if ( Shape != "round"){
		for ( int i = forV; i < 8; i++){
			if ( coESh == "No" && i == 4) break;
			if ( i == 4) zoInd = -1;
			Body defBody ( poZA[i], U(1000)*vecEZ, 0);
			SolidSubtract defSoSu ( defBody, _kSubtract);
			Sheet arSuSheet[] = elToUse.sheet( zoInd);
			for ( int x = 0; x < arSuSheet.length(); x++){
				arSuSheet[x].addTool( defSoSu);
			}
			if ( i < 4) zoInd = zoInd +1;
			if ( i > 4) zoInd = zoInd -1;
			run = run +1;
		}
		run = 1;
	}
	else{
		PLine plCircle;
		Point3d ptRCen = ptOEg1 + (oHe/2)*vecEY + ( oWi/2)*vecEX + U(500)*vecEZ;
		for ( int i = forV; i < 8; i++){
			if ( coESh == "No" && i == 4) break;
			if ( i == 4) zoInd = -1;
			plCircle.createCircle( ptRCen - vecEZ*U(300), vecEZ, oWi/2 + arValZT[i]);
			plCircle.convertToLineApprox( U(0.1));
			Body defBody ( plCircle, U(1000)*vecEZ, 0);
			SolidSubtract defSoSu ( defBody, _kSubtract);
			Sheet arSuSheet[] = elToUse.sheet( zoInd);
			for ( int x = 0; x < arSuSheet.length(); x++){
				arSuSheet[x].addTool( defSoSu);
			}
			if ( i < 4) zoInd = zoInd +1;
			if ( i > 4) zoInd = zoInd -1;
			run = run +1;
		}
	}
	int zoIndex = 1;
	Sheet NSheet;
	if ( coISh == "Yes"){
		for ( int i = 0; i < 8; i++){
			if ( i == 4) zoIndex = -1;
			ElemZone ezToUse = elToUse.zone(zoIndex);
			if ( codeSh.find( ezToUse.material()) >= 0){
				for ( int c = 0; c < middle.length(); c++){
					Point3d ptIns = Line( middle[c], vecEZ).closestPointTo( ezToUse.ptOrg());
					double movShZ;
					if ( posNam[c] == "T") movShZ = arValZT[zoIndex-1];
					if ( posNam[c] == "B") movShZ = arValZB[zoIndex-1];
					if ( posNam[c] == "L") movShZ = arValZL[zoIndex-1];
					if ( posNam[c] == "R") movShZ = arValZR[zoIndex-1];
					ptIns = ptIns + vecNShY[c]*( mov[c] -movShZ );
					NSheet.dbCreate( ptIns, vecNShX[c], vecNShY[c], vecEZ, len[c], U(50), ezToUse.dH(), 0, -1, 1);
					NSheet.setName( NShCode);
					NSheet.setColor( ezToUse.color());
					NSheet.assignToElementGroup( elToUse, TRUE, zoIndex, 'Z');
				}
			}
			if ( zoIndex > 0) zoIndex = zoIndex +1;
			if ( zoIndex < 0) zoIndex = zoIndex -1;
		}
	}

Display db(3);
Display dbN(1);
db.textHeight(25);
db.showInDxa(TRUE);
dbN.textHeight(25);
dbN.showInDxa(TRUE);
PLine pl1( ptOCenter , ptOCenter + vecEZ*U(100));
String Text ( "<-" + oWi + "/" + oHe + "->" + (oEl + oHe));
db.draw( "WINDOW", _Pt0 + U(200)*vecEZ + U(50)*vecEX, vecEZ, vecEX, 1, 1);
db.draw( Text, _Pt0 + U(200)*vecEZ , vecEZ, vecEX, 1, 1);
dbN.draw( Notes, _Pt0 + U(200)*vecEZ - U(50)*vecEX, vecEZ, vecEX, 1, -1);

db.draw( Text, ptOEg1 + (oWi/2)*vecEX + U(100)*vecEY, vecEY, -vecEX, 1, 1);
String sMeter;
sMeter.formatUnit( (oWi*oHe)/1000000, 2, 2);
db.draw( sMeter + " m2", ptOEg1 + ((oWi/2)+U(50))*vecEX + U(100)*vecEY, vecEY, -vecEX, 1, 1);
dbN.draw( Notes, ptOEg1 + ((oWi/2) +U(80))*vecEX + U(100)*vecEY, vecEY, -vecEX, 1, -1);

db.draw(pl1);

#End
#BeginThumbnail


#End
