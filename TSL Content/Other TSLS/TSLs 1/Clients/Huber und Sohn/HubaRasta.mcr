#Version 7
#BeginDescription
Version 1.02   05.07.2004   th@hsb-systems.de
   seitliche Fensterhölzer werden gelöscht
Version 1.01   21.04.2004   th@hsb-systems.de
   Fenster werden erkannt
Version 1.0   21.04.2004   th@hsb-systems.de
   erzeugt Bohlen einer Huber-Massivhoilzwand


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");
String arSYN[]={T("No"), T("Yes")};
PropString sMat(0,"NH",T("Material"));
PropString sGrade(1,"203",T("Grade"));
PropDouble dBB(0,U(80),T("Width"));
PropDouble dminL(0,U(50),T("min. length"));
PropInt nColor (1,11,T("Color"));

int nBeamsGenerated = FALSE;

if (_bOnInsert){
//   _Pt0 = getPoint ();
	showDialog();
	String sMsgTxt;
	sMsgTxt = T("Select Elements") + "," + T("<ESC> to cancel");	
	while (_Element.length()<1) {//
   		PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 
				if (!ents[i].bIsKindOf(ERoofPlane()))
					_Element.append((Element)ents[i]);	
    		}
    		else {// no proper selection
    			break; // out of infinite while
			}
    	}
	return;
	Vector3d vx, vy, vz;
	vx = _Element[0].coordSys().vecX();
	vy = _Element[0].coordSys().vecY();
	_Pt0 = _Element[0].coordSys().ptOrg() - vx * U(200) - vy * U(200);
   return;
}

if (_Element.length() <= 0) {
	eraseEntity();
	return;
}
if (nColor > 255 || nColor < 0) nColor.set(11);


Element el[0];
Vector3d vx[0], vy[0], vz[0];
Point3d p0[0];
for (int i = 0; i < _Element.length(); i++) {
	el.append(_Element[i]);
	vx.append(el[i].coordSys().vecX());
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());
	p0.append(el[i].coordSys().ptOrg());
}

for (int e = 0; e < el.length(); e++) {
	Beam bm[] = el[e].beam();
	Opening op[] = el[e].opening();

	Beam bmV[0], bmHTop[0], bmHBot[0], bmWTop[0], bmWBot[0];
	bmV = vy[e].filterBeamsParallelUnique(bm); 

	//filter and sort all horizontal beams 
	for (int i = 0; i < bm.length(); i++) {
		if(bm[i].name("hsbId") == "32") bmHBot.append(bm[i]);
		if(bm[i].name("hsbId") == "3" ||
			bm[i].name("hsbId") == "4" ||
			bm[i].name("hsbId") == "5" ||
			bm[i].name("name") == T("Fusspfette")) bmHTop.append(bm[i]);
		if(bm[i].name("hsbId") == "83" ||
			bm[i].name("hsbId") == "86") bmWTop.append(bm[i]);
		if(bm[i].name("hsbId") == "94") bmWBot.append(bm[i]);
	}
	bmHBot = vy[e].filterBeamsPerpendicularSort(bmHBot);
	//bmHTop = vy[e].filterBeamsPerpendicularSort(bmHTop);
	for (int i = 0; i < bmHTop.length(); i++)bmHTop[i].setColor(2);//ptCen().vis(2);

	//delete all standard distribution studs
	bmV = vx[e].filterBeamsPerpendicularSort(bmV);
	for (int i = 0; i < bmV.length(); i++) 
		if (bmV[i].name("hsbId") == "114" && bmV[i].name("hsbId") == "87" && bmV[i].name("hsbId") == "86") bmV[i].dbErase();

		if (_bOnDebug){
			for (int i = 0; i < bmV.length(); i++) 
			bmV[i].setColor(bmV[i].name("hsbId").atoi() );
	}

	//find points left and right of remaining studs
	Point3d pX[0];
	for (int i = 0; i < bmV.length(); i++) {
		//but only if they not sitting side by side
double dInff = abs(vz[e].dotProduct(bmV[i].ptCen() - p0[e]));
		if (abs(vz[e].dotProduct(bmV[i].ptCen() - p0[e])) <= U(80)) {
			pX.append(bmV[i].ptCen() - 0.5 * vx[e] * bmV[i].dD(vx[e]));
			pX[pX.length() -1].vis(i);
			pX.append(bmV[i].ptCen() + 0.5 * vx[e] * bmV[i].dD(vx[e]));
			pX[pX.length() -1].vis(i);
			//bmV[i].ptCen().vis(i);
		}
	}

	if(!nBeamsGenerated) {
		Beam bmCreate;
		Beam bmHuba[0];
		for (int i = 1; i < pX.length()-1; i++) {
		
			double dDist = abs(vx[e].dotProduct(pX[i] - pX[i+1]));
			if (dDist >= dBB){							// create beams if distbetween points > 80
				int nNumber = dDist / dBB;
				double dDistBm = dDist / nNumber;
				PLine plEl = el[e].plEnvelope();
				for (int j = 1; j <= nNumber; j++) {
					//get approx. height of beam
					Line lnX(pX[i] + (j * dDistBm ) * vx[e],vy[e]);
					Point3d pIntersectEl[] = plEl.intersectPoints(lnX);
					double dApproxLength = Vector3d(pIntersectEl[0] - pIntersectEl[1]).length();
					bmCreate.dbCreate(pX[i] + j * dDistBm * vx[e], vy[e], vx[e], vz[e], dApproxLength , dBB, U(80), 0, -1, 0);
					Body bdCreate(pX[i] + j * dDistBm * vx[e], vy[e], vx[e], vz[e], U(20000) , dBB, U(800), 0, -1, 0);
					bmCreate.setColor(nColor );
					bmCreate.setGrade(sGrade);
					bmCreate.setMaterial(sMat);
					
					if (bmHBot.length() > 0) bmCreate.stretchDynamicTo(bmHBot[bmHBot.length() - 1]);
					for (int k = 0; k <bmHTop.length(); k++){
						Body bdTop = bmHTop[k].realBody();
						if(bdTop.hasIntersection(bdCreate))
							bmCreate.stretchDynamicTo(bmHTop[k]);
							//break;
					}
					bmCreate.assignToElementGroup(el[e], TRUE, 0, 'J');
					bmHuba.append(bmCreate);
				}
			}
		}

		// now split if in area of opening
		Beam bmBotSplit, bmTopSplit, bmMidSplit;
		for (int j = 0; j < op.length(); j++) {
			//get op points and dists
			Point3d pOp[] = op[j].plShape().vertexPoints(TRUE);
			double dOpDist0 = abs(vx[e].dotProduct(p0[e] - pOp[0]));
			double dOpDist1 = abs(vx[e].dotProduct(p0[e] - pOp[1]));

			//find beams to stretchto
			Beam bmStrethToTop; int nStretchTop = FALSE;
			for (int k = 0; k < bmWTop.length(); k++) {
				double dDistBm = abs(vx[e].dotProduct(p0[e] - bmWTop[k].ptCen()));
				if (dOpDist0 < dDistBm  && dOpDist1 > dDistBm  ) {
					bmStrethToTop = bmWTop[k];
					nStretchTop = TRUE;
					break;
				}	
			}

			Beam bmStrethToBot; int nStretchBot = FALSE;
			for (int k = 0; k < bmWBot.length(); k++) {
				double dDistBm = abs(vx[e].dotProduct(p0[e] - bmWBot[k].ptCen()));
			
				if (dOpDist0 < dDistBm  && dOpDist1 > dDistBm  ) {
					//reportNotice("\n Bm: " + dDistBm + " dist0/1: " + dOpDist0 + "/" + dOpDist1);
					bmStrethToBot = bmWBot[k];
					nStretchBot = TRUE;
					break;
				}	
			}


			for (int k = 0; k < bmHuba.length(); k++) {
				double dDistBm = abs(vx[e].dotProduct(p0[e] - bmHuba[k].ptCen()));
				if (dOpDist0 < dDistBm  && dOpDist1 > dDistBm  ) {
					bmBotSplit  = bmHuba[k];
					bmMidSplit = bmHuba[k].dbSplit(pOp[0], bmHuba[k].ptCen() - vy[e] * 0.5 * bmHuba[k].solidLength());
					bmTopSplit = bmMidSplit.dbSplit(pOp[2], bmMidSplit.ptCen() + vy[e] * 0.5 * bmMidSplit.solidLength());
				
					bmMidSplit.dbErase();
					if (nStretchBot) bmBotSplit.stretchDynamicTo(bmStrethToBot);
					if (nStretchTop) bmTopSplit.stretchDynamicTo(bmStrethToTop);

					if (bmBotSplit.solidLength() <= dminL) bmBotSplit.dbErase();//laut Wimblabla  mind. 5cm lang
					if (bmTopSplit.solidLength() <= dminL) bmTopSplit.dbErase();
					bmBotSplit.assignToElementGroup(el[e], TRUE, 0, 'J');
					bmTopSplit.assignToElementGroup(el[e], TRUE, 0, 'J');
					_Beam.append(bmBotSplit);
					_Beam.append(bmTopSplit);
				}
			}
		}
   
	}
}//END e
nBeamsGenerated = TRUE;

eraseEntity();



#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#0C)RTG(#0M*BTZ-S0]3H)43D='3I]R>%Z"O:;&P[FF
MMK/0ZO_^T-W_X+.V____________ROO___________\!-SHZ3D1.F514F?_7
MMM?_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`4P!:@,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`%L_]1^-<E3XAHGK,84`07/\/XUI`N)4C_U35M9MZ`MBS9@^
M21QC/UJ:EHRN]_Z_K]1:(GV+W&?K6;J2Z.P<S'5#=Q%.[ZM^%;4RNA-:?\>Z
M_C_.LZGQ$$X4L<`5*3>P!(OECDU4H6!:E.159B6Z9XJTVC2R2U(VEXPHQ5*)
MG*I_*1$DG)JT9,N/_P`>T?T'\JP7Q,V@4GZO^-;KH*1!6A(4`%`!0`4`%`!0
M`4`%`!0`4`%`#MN/O\>W>JM;<JUMP+<8'`]/6E?L)OHAM(04`%`!0`4`%`!0
M`4`%`!0`4`%`!0`Z3_6-]352W94_B8VI)-2R_P!1^-<E3XBBQ68!0!!<$';[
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
?%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'__V0``
`


#End
