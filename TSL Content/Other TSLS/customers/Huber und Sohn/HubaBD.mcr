#Version 7
#BeginDescription
Version 1.1   07.06.2004   th@hsb-systems.de
Version 1.0   18.05.2004   th@hsb-systems.de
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
String arSNY[]={T("No"), T("Yes")};
PropString sShowPreview(0,arSNY,T("Show construction preview"),1);
PropDouble dHeight(0,0,T("Höhe <0.00> = roofplane"));
PropDouble dDeckelB(1,U(60),T("Width") + " " + T("Deckel"));
PropDouble dDeckelD(2,U(19),T("Thickness") + " " + T("Deckel"));
PropDouble dDeckelCBU(3,U(0),T("Cutback") + " " + T("bottom") + " " + T("Deckel"));
PropDouble dDeckelCBO(4,U(0),T("Cutback") + " " + T("top") + " " + T("Deckel"));
PropDouble dBodenB(5,U(145),T("Width") + " " + T("Boden"));
PropDouble dBodenD(6,U(19),T("Thickness") + " " + T("Boden"));
PropDouble dBodenCBU(7,U(0),T("Cutback") + " " + T("bottom") + " " + T("Boden"));
PropDouble dBodenCBO(8,U(0),T("Cutback") + " " + T("top") + " " + T("Boden"));
PropDouble dLatteB(9,U(80),T("Width") + " " + T("Lattung"));
PropDouble dLatteD(10,U(30),T("Thickness") + " " + T("Lattung"));
PropDouble dLatteOffsetBot(11,U(800),T("Offset") + " " + T("bottom") + " " + T("Lattung"));
PropDouble dLatteModule(12,U(625),T("Module") + " "  + " " + T("Lattung"));
PropDouble dLatteOffsetTop(13,U(200),T("Offset") + " " + T("top") + " " + T("Lattung"));
PropDouble dLatteOffsetTopRoof(14,U(100),T("Offset") + " " + T("top") + " " + T("Roofplane"));
PropDouble dInsu1B(15,U(80),T("Width") + " " + T("Insulation") + " 1");
PropDouble dInsu1D(16,U(80),T("Thickness") + " " + T("Insulation")+ " 1");
PropDouble dInsu2B(17,U(80),T("Width") + " " + T("Insulation")+ " 2");
PropDouble dInsu2D(18,U(80),T("Thickness") + " " + T("Insulation")+ " 2");
//PropDouble dInsul2CBU(18,U(0),T("Cutback") + " " + T("bottom") + " " + T("Insulation")+ " 2");
//PropDouble dInsul2CBO(19,U(0),T("Cutback") + " " + T("top") + " " + T("Insulation")+ " 2");

PropDouble dModule(20,U(175),T("Module"));
PropDouble dStartOffsetX(21,U(0),T("Offset"));

PropDouble dOpBot_3(40, U(200), T("Offset roller blind") + " " + T("zone") + " -3 " + T("bottom"));
PropDouble dOpTop_3(41, U(77), T("Offset roller blind") + " " + T("zone") + " -3 " + T("top"));
PropDouble dOpBot_4(42, U(200), T("Offset roller blind") + " " + T("zone") + " -4 " + T("bottom"));
PropDouble dOpTop_4(43, U(72), T("Offset roller blind") + " " + T("zone") + " -4 " + T("top"));
//PropDouble dOpAngle(44, U(10), T("Winkel Traufnase")) ;

if(_bOnInsert){
	showDialog();
	_Element.append(getElement(T("Select element")));
	_Pt0 = getPoint(T("Select first distribution point"));
	_PtG.append(getPoint(T("Select second distribution point")));

	String sMsgTxt;
	sMsgTxt = T("Dachfläche(n) wählen") + "," + T("<ENTER> um fortzufahren");
	int nNumRoofs;
	while (1) {
   	PrEntity ssE(sMsgTxt,ERoofPlane());
    	if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) {
				_Entity.append( (Entity)ents[i]);
				nNumRoofs++;
			}
    	}
    	else {// no proper selection
    			break; // out of infinite while
    	}
	}
	if (nNumRoofs <= 0) dHeight.set(getDouble("\n" + T("Height") + ": "));
}

if (_bOnElementConstructed) sShowPreview.set(arSNY[0]);
if (_bOnElementDeleted) sShowPreview.set(arSNY[1]);


Element el[0];
Vector3d vx[0], vy[0], vz[0];
Point3d p0[0];
Opening op[0];
for (int i = 0; i < _Element.length(); i++) {
	el.append(_Element[i]);
	vx.append(el[i].coordSys().vecX());
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());
	p0.append(el[i].coordSys().ptOrg());

}
op = el[0].opening();


int bRoofFound = FALSE;
ERoofPlane pnERoof[0];
Plane pnRoof[0];
Point3d pAllRoofs[0];
PLine plRoofProject[0];
for (int i = 0; i < _Entity.length(); i++){
	ERoofPlane roofpl = (ERoofPlane)_Entity[i];	
	if (roofpl.bIsValid()){
		bRoofFound = TRUE;
		pnERoof.append(roofpl);
		PLine pline = roofpl.plEnvelope();
		Point3d pPline[] = pline.vertexPoints(TRUE);

		//copy Plane from Roofplane
		pnRoof.append(Plane(pPline[0],roofpl.coordSys().vecZ()));
	
		pAllRoofs.append(pPline);
		Plane pnW(p0[0],_ZW);
		pline.projectPointsToPlane(pnW, _ZW);
		pline.vis(i);
		plRoofProject.append(pline);
	}
}

if (bRoofFound == FALSE && dHeight <= 0){
		reportNotice("\n" + T("Height must be bigger then Zero"));
		return;
}



// get heighest point of wall
double dRidgeHeight;
Point3d pRidge;
if (bRoofFound == FALSE) dRidgeHeight = p0[0].Z() + dHeight - dLatteOffsetTop;
else { 
	pAllRoofs = Line(p0[0], vy[0]).orderPoints(pAllRoofs);
	dRidgeHeight = pAllRoofs[pAllRoofs.length() -1].Z() - dLatteOffsetTop;
	pRidge = pAllRoofs[pAllRoofs.length() -1];
}


double dArDD[0], dArBB[0], dOffZ[0],dOffZCum;
int nArZn[0], nZnCount;
if (dInsu2D> 0) {
	dArDD.append(dInsu2D);
	dArBB.append(dInsu2B);
	nZnCount--;
	nArZn.append(nZnCount);
}
if (dInsu1D> 0) {
	dArDD.append(dInsu1D);
	dArBB.append(dInsu1B);
	nZnCount--;
	nArZn.append(nZnCount);
}
if (dLatteD > 0) {
	dArDD.append(dLatteD);
	dArBB.append(dLatteB);
	nZnCount--;
	nArZn.append(nZnCount);
}
if (dBodenD > 0) {
	dArDD.append(dBodenD);
	dArBB.append(dBodenB);
	nZnCount--;
	nArZn.append(nZnCount);
}
if (dDeckelD > 0) {
	dArDD.append(dDeckelD);
	dArBB.append(dDeckelB);
	nZnCount--;
	nArZn.append(nZnCount);

}

double dOffsetX = dStartOffsetX;
double dOffsetY;
if (dStartOffsetX==0)
   dOffsetX = dArDD[dArDD.length() - 2] + dArDD[dArDD.length() - 3];

for(int i = 0; i < dArDD.length()-1; i++)
		dOffsetY = dOffsetY + dArDD[i];
dOffsetY  = dOffsetY  + el[0].zone(0).dH();
_Pt0 = _Pt0 - vz[0].dotProduct(_Pt0 - p0[0]) * vz[0];
_PtG[0] = _PtG[0] - vz[0].dotProduct(_PtG[0] - p0[0]) * vz[0];
_PtG[0] = _PtG[0] - vy[0].dotProduct(_PtG[0] - p0[0]) * vy[0];







Vector3d vXX;
vXX = (_PtG[0] - vz[0].dotProduct(_Pt0 - p0[0]) * vz[0] - (_Pt0 - vz[0].dotProduct(_Pt0 - p0[0]) * vz[0]));
vXX.normalize();
vXX.vis(_Pt0,1);

_Pt0.vis(0);
_PtG[0].vis(1);

Point3d pX = _Pt0 - vXX * (dOffsetX )- vz[0] * (dOffsetY);

pX.vis(2);

double dDist;
dDist = vXX.dotProduct(_PtG[0] - pX);
int nNumber;
nNumber = dDist / dModule;


double dZZ = dArDD[dArDD.length()-1];
double dBB = dArBB[dArBB.length()-1];

Point3d pX2 = pX + (nNumber * dModule- dArDD[dArDD.length()-3] - dBB + dZZ)  * vXX;


Point3d pXL = _Pt0 - vXX * (dOffsetX - dBodenD)- vz[0] * (dOffsetY);
Cut ctL(pXL, -vXX);
Point3d pXR = pX + (nNumber * dModule - dArDD[dArDD.length()-3] -dBodenD - dDeckelD + dZZ)  * vXX;
Cut ctR(pXR, vXX);
pXL.vis(1); pXR.vis(8);




//define projections of start and end to roofplanes
Point3d pY[0];
for (int p = 0; p < plRoofProject.length(); p++){
	PlaneProfile pp(plRoofProject[p]);
	if (pp.pointInProfile(pXL)==0) {  // left reference point is inside projected roofplane
		pY.append(Line(pXL, vy[0]).intersect(pnRoof[p],-dBodenCBO));
	}
	if (pp.pointInProfile(pXR)==0)   // right reference point is inside projected roofplane
		pY.append(Line(pXR, vy[0]).intersect(pnRoof[p],-dBodenCBO));
}

//collect vectors along element axis projected to roofplanes
Vector3d vxr[0], vyr[0], vzr[0];
for(int i = 0; i < pnRoof.length(); i++){
	Point3d pTmpY = Line(pY[i] + vx[0] * U(1), vy[0]).intersect(pnRoof[i],-dBodenCBO);
pTmpY.vis(1);
	vxr.append(pTmpY - pY[i]);
	vxr[i].normalize();
	vzr.append(vz[0]);
	vyr.append(-vxr[i].crossProduct(vzr[i]));
	vyr[i].normalize();
	//invert direction if vxr is pointing not towards ridge
	Point3d pTmpVXR = p0[0] + vxr[i] * U(1);
	if (pTmpVXR.Z() < p0[0].Z())
		vxr[i] = -vxr[i]; 


}

// if tsl is referenced to a fixed height
if (bRoofFound == FALSE){
	vxr.append(vx[0]);
	vyr.append(vy[0]);
	vzr.append(vz[0]);
	vxr[0].vis(p0[0],1);
	vyr[0].vis(p0[0],3);
	vzr[0].vis(p0[0],150);
	//define projections of start end end to height
	pY.append(pXL + vy[0] * (dHeight - dBodenCBO));
	pY.append(pXR + vy[0] * (dHeight - dBodenCBO));
}

for (int i = 0; i < pY.length(); i++) {
	pY[i].vis(i);
	vxr[i].vis(pY[i],1);
	vyr[i].vis(pY[i],3);
	vzr[i].vis(pY[i],150);
}

Display dp(3);
//draw first corner
PLine pl1(vy[0]);
		pl1.addVertex(pX);
		pl1.addVertex(pX + vXX * (dBB - dZZ));
		pl1.addVertex(pX + vXX * (dBB - dZZ) - vz[0] * dZZ);
		pl1.addVertex(pX -vXX * dZZ - vz[0] * dZZ);
		pl1.addVertex(pX);
		dp.draw(pl1);

Point3d pLatte = (pX +pX2)/2 + vz[0] * dArDD[dArDD.length()-2];
double dLatteLength = (pX - pX2).length();
PLine pl2(vy[0]);
		pl2.addVertex(pX2 );
		pl2.addVertex(pX2 + vXX * (dBB -dZZ));
		pl2.addVertex(pX2 + vXX * (dBB) - vz[0] * dZZ);
		pl2.addVertex(pX2 - vz[0] * dZZ);
		pl2.addVertex(pX2 );
		dp.draw(pl2);


pX2.vis(5);

dZZ = dArDD[dArDD.length()-2];
dBB = dArBB[dArBB.length()-2];

double dCBTop = dBodenCBO;
double dCBBot = dBodenCBU;
int nZoneIndex = -3;

//create opening subtraction areas for mp preview____________________
PLine plOp3[0], plOp4[0];
Point3d pOpP0[0],pOpP1[0],pOpP2[0],pOpP3[0];
for (int i = 0; i < op.length(); i++){
	Point3d pOp[] = op[i].plShape().vertexPoints(TRUE);
	pOpP0.append(pOp[0]);
	pOpP1.append(pOp[1]);
	pOpP2.append(pOp[2]);
	pOpP3.append(pOp[3]);
	for (int j= 0; j<pOp.length(); j++) pOp[j].vis(j);
	plOp3.append(PLine(vz[0]));
	plOp4.append(PLine(vz[0]));
	plOp3[plOp3.length()-1].addVertex(pOp[0] - vy[0] * dOpBot_3);
	plOp3[plOp3.length()-1].addVertex(pOp[1] - vy[0] * dOpBot_3);
	plOp3[plOp3.length()-1].addVertex(pOp[2] + vy[0] * dOpTop_3);
	plOp3[plOp3.length()-1].addVertex(pOp[3] + vy[0] * dOpTop_3);
	plOp4[plOp4.length()-1].addVertex(pOp[0] - vy[0] * dOpBot_4);
	plOp4[plOp4.length()-1].addVertex(pOp[1] - vy[0] * dOpBot_4);
	plOp4[plOp4.length()-1].addVertex(pOp[2] + vy[0] * dOpTop_4);
	plOp4[plOp4.length()-1].addVertex(pOp[3] + vy[0] * dOpTop_4);
}



for (int j = 0; j < 2; j++) {
	Sheet sh_3[0], sh_4[0];
	for (int i = 0; i < nNumber; i++) {
		PLine pl0(vy[0]);
		double dXX = i * dModule;
		//shape of a single coverage
		pl0.addVertex(pX + vXX * dXX);
		pl0.addVertex(pX + vXX * (dXX + dBB));
		pl0.addVertex(pX + vXX * (dXX + dBB) + vz[0] * dZZ);
		pl0.addVertex(pX + vXX * dXX + vz[0] * dZZ);
		pl0.close();
		dp.draw(pl0);
		
		Point3d pMid;
		pMid.setToAverage(pl0.vertexPoints(TRUE));
		Point3d pAxis[0];
		//Line through mid pointof shape along element, used for check on multiple roofplanes
		pAxis = Line(pMid,vXX).orderPoints(pl0.vertexPoints(TRUE));
		double dHH = dHeight;
		//check
		Cut ctTop;
		Cut ctBot(pMid + vy[0] * dCBBot, -vy[0]);
		Cut ctArTop[0];// declare array of cuts along roofplane
		if (dHH <= 0) {
			
			for (int p = 0; p < plRoofProject.length(); p++){			
				PlaneProfile pp(plRoofProject[p]);
				if (pp.pointInProfile(pMid)==0){
					// midpoint is inside projected roofplane
					Line lnX(pMid, vy[0]);
					Point3d pHH = lnX.intersect(pnRoof[p],-dCBTop);//
					dHH = pHH.Z() - p0[0].Z();
					ctTop = Cut(pHH, vyr[p]);
				}
				Point3d pRef = pAxis[0];
				if (pAxis.length() > 0 && pp.pointInProfile(pRef)==0){
					// point is inside projected roofplane
					Point3d pHH = Line (pRef , vy[0]).intersect(pnRoof[p],-dCBTop);
					dHH = pHH.Z() - p0[0].Z();
					ctArTop.append(Cut(pHH, vyr[p]));
				}
			}
		}
		else
			ctTop = Cut(pMid + vy[0] * dHH , vy[0]);
		if (sShowPreview == arSNY[1] || _bOnDebug){
			// preview verticals
			Body bd(pX + vXX * dXX, vy[0], vXX, vz[0], dHH + 2* dBB,dBB, dZZ, 1, 1,1);
			bd.addTool(ctTop,1);//stretch body
			for(int k = 0; k < ctArTop.length(); k++) bd.addTool(ctArTop[k],0);//add multiple cuts
			bd.addTool(ctBot,1);
			if (sShowPreview == arSNY[1]) {
				MetalPart mpTop(bd);
				for (int b = 0; b < op.length(); b++){
					if (nZoneIndex == -3) {
						MetalPart mpOp3 (plOp3[b], vz[0]*U(1000),0);
						mpTop.subPart(mpOp3);
					}
					if (nZoneIndex == -4) {
						MetalPart mpOp4 (plOp4[b], vz[0]*U(1000),0);					
						mpTop.subPart(mpOp4);
					}
				}
			}
			bd.vis(j);
		}
		if (_bOnElementConstructed){
			Sheet sh, shBotSplit, shMidSplit, shTopSplit;
			double dShLength = dHH + 2* dBB;
			Point3d pShX = pX + vXX * dXX;
			int bNotAtWindow = TRUE;
			int nDebugColor = 151;
			for (int b = 0; b < op.length(); b++){
				double dDist = abs(vx[0].dotProduct(pShX - p0[0]));
				double dDistOp0 = abs(vx[0].dotProduct(pOpP0[b] - p0[0]));
				double dDistOp1 = abs(vx[0].dotProduct(pOpP1[b] - p0[0]));
				//reportNotice("\n dist:" + dDist + " Op0: " + dDistOp0+ " Op1: " + dDistOp1);
				if (dDist > dDistOp0 && dDist < dDistOp1 ||
 					 dDist < dDistOp0 && dDist > dDistOp1){
					
					bNotAtWindow  = FALSE;
					//nDebugColor =1;
					
					double dNewHH;
					if (nZoneIndex == -3) dNewHH = pOpP2[b].Z() - p0[0].Z() + dOpTop_3;
					else dNewHH = pOpP2[b].Z() - p0[0].Z() + dOpTop_4;

					pShX.setZ(dNewHH);
					sh.dbCreate(pShX , vy[0], vXX, vz[0], dShLength - dNewHH,dBB, dZZ, 1, 1,1);
		  			sh.setColor(nDebugColor );     	 
		  			sh.setMaterial("Mat" +j);
		  			_Sheet.append(sh);
         		sh.assignToElementGroup(el[0], TRUE, nZoneIndex,'Z');
					sh.addTool(ctTop,1);
					sh.addTool(ctBot,bNotAtWindow);

					if (nZoneIndex == -3) dShLength = pOpP0[b].Z() - p0[0].Z() - dOpBot_3;
					else dShLength = pOpP0[b].Z() - p0[0].Z() - dOpBot_4;

					pShX.setZ(p0[0].Z());
				}	

			}
			//reportNotice("\n Length: " + dShLength);
			sh.dbCreate(pShX , vy[0], vXX, vz[0], dShLength ,dBB, dZZ, 1, 1,1);
		  	sh.setColor(nDebugColor );     	 
		  	sh.setMaterial("Mat" +j);
		  	_Sheet.append(sh);
         sh.assignToElementGroup(el[0], TRUE, nZoneIndex,'Z');
			sh.addTool(ctTop,bNotAtWindow);
			sh.addTool(ctBot,1);

		}
		Sheet shx[0];
		shx = el[0].sheet(nZoneIndex);
		for(int k = 0; k < ctArTop.length(); k++)
			for(int s = 0; s < shx.length(); s++)
				shx[s].addTool(ctArTop[k],0);//add multiple cuts
	}


	dCBTop = dDeckelCBO;
	dCBBot = dDeckelCBU;
	nZoneIndex = nZoneIndex - 1;
	dZZ = dArDD[dArDD.length()-1];
	dBB = dArBB[dArBB.length()-1];
	pX = pX + vXX * (dArBB[dArBB.length()-2] - 0.25 *dArBB[dArBB.length()-1]) - dZZ * vz[0];

   nNumber--;
}


int nNumLath = (dRidgeHeight - dLatteOffsetBot - dLatteOffsetTop) / dLatteModule+1;
pLatte.transformBy(vy[0] *dLatteOffsetBot );
pLatte.vis(66);




	//horizontal laths
		for (int i = 0; i < nNumLath; i++) {
			//create horizontal lath
			Body bd(pLatte, vx[0], vz[0], vy[0], dLatteLength,dLatteD, dLatteB, 0, 1,1);
					
			for (int p = 0; p < pnERoof.length(); p++){
				
				Point3d pBdTop = pY[p] - vyr[p] * (dLatteOffsetTopRoof-dBodenCBO) + vz[0] * dBodenD;
				//define cut horizontal lath parallel to roofplane and at ridge
				Cut ctTop(pBdTop - vyr[p] * (dLatteB) , vyr[p]);						
				Cut ctRidge(pRidge , vy[0].crossProduct(pnERoof[p].coordSys().vecX()));
				//create sloped lath along roofplane

				if (sShowPreview == arSNY[1] || _bOnDebug){
					bd.addTool(ctTop,1);	
					Body bdTop(pBdTop , vxr[p] , vyr[p] , vzr[p] , dLatteLength,dLatteB, dLatteD, 0.9,-1,1);
					bdTop.addTool(ctRidge,1);
					bdTop.addTool(ctL,0);
					bdTop.addTool(ctR,0);
					if (sShowPreview == arSNY[1]) {
						MetalPart mpTop(bdTop);
						for (int b = 0; b < op.length(); b++){
								MetalPart mpOp3 (plOp3[b], vz[0]*U(1000),0);
								mpTop.subPart(mpOp3);
								MetalPart mpOp4 (plOp4[b], vz[0]*U(1000),0);					
								mpTop.subPart(mpOp4);
						}

					}
					bdTop.vis(3);
				}
			}	
			
			//cut horizontal lath left and right
			if (sShowPreview == arSNY[1] || _bOnDebug){
				bd.addTool(ctL,0);
				bd.addTool(ctR,0);
				if (sShowPreview == arSNY[1]) {
					MetalPart mpTop(bd);
						for (int b = 0; b < op.length(); b++){
								MetalPart mpOp3 (plOp3[b], vz[0]*U(1000),0);
								mpTop.subPart(mpOp3);
								MetalPart mpOp4 (plOp4[b], vz[0]*U(1000),0);					
								mpTop.subPart(mpOp4);

						}
				}

				bd.vis(2);
			}
			pLatte.transformBy(vy[0] *dLatteModule );
		}
	if (_bOnElementConstructed){

	;

	}





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!1(>XJ[G-RBB0=Q1<7**'6
MG<7*Q=P]10%F+0(*`"@`H`*`"@`H`*`"@`ZT-7&FUL)M'I4N*92J27438*3I
MHM5I(39[U/L_,I5WU0;#[4O9LOV\?,3:?2IY)%JK!]1,$=JEIHI23V8E!0H)
M'0XI"%#L._YT6060N\XY`/X4K$NG%]!"5889,T]43[)=-!ICA;'RX_"G>2%[
M-]&(;>(GAL4<\A<LUV&_9<GY7%/V@O>[#3:R>V*?M$+F\F,\F3^[^M5S(?/$
M:48#)4@?2G=#NAM,84`%`!0`4`*!GI0`OW>G7UI[#V&TA!0`4`%`!0`4`%`%
MPC'<?G5F-F&#Z&@5A.E(`H`*`%W'U-,5D+O;UHN+E0HD/<47#E%$@[BBXN47
M>OK3N+E8NX>HH"S%H$%`!0`4`%`!0`4`%`!0`8!ZTFD]QIM;";1Z4G"++52:
MZB;!4^S12KR\A-GO2]GYE^W\OQ$V&I]FRU7CYB;3Z4G"2*52#ZA@CK4M-;EI
MI["4#%!(Z'%(0N]L8SGZT60G%/<7?Z@4K$NG%B$JPY3/XT]43[)=-!ICA8]"
M/PI\TD'LY=&(;>,DX;'X_P"-'.Q<LUV&_9"<X;C\Z?M!7DMT,-M(.N*M33#F
M\F1'C@9]\U?H7?L)2$%`!0`4`%`!0`4`%`%S<P&`:LD16)'4T@'ASW)_"F(;
MN7<1@GW)H"PORGL1]*!<H%/0'ZDT"Y0V9[C\Z!<K#8WI0%F)@GL:!"4@"@`Z
M4`*&8=Z8K(4.WUHN+E0HD]11<.47S!Z&BXN47>OK3%9B@@]#0(6@`H`*`"@`
MH`*`"@`H`*`#`/:DTF-2:V8FT>E+DB6JLUU$*"I]FBU7EY";/>E[/S*]OY?B
M)L-2Z;+5:+$VGTI.+12J1?4.E2U8M-/8:S!>M-1N`L,AR0<?2G/;0B3OH.EA
M649!Z=_2IC*QDTXZK8INI1L-UK5.Y2=QM,84`%`!0`4`%`!0!;JB1!]XB@!:
M`$/#`T`+0`C#*T`"_=%`#L\=ORI@(';)&>G2D`\/_>Y%,5A&9<C@\T"Y0RI[
M$?2@.4-A[`T"Y0"Y[C\Z!<K#8WI0%F-/%(04`%``"1T-,0H9AWH"R'>8?:BX
MN5"^9[47%RBB1:=PY6*&4]Z!68H.>E`@H`*`"@`H`*`"@`H`*`#Z4%J*W?\`
MP_\`7?\`/49)"'&0<-4M7+C4:]"&-&5LD8K&6FANFGL3*2IR*@!61)4Y'(_S
MQ0FT0XVUB4Y8FC//(]:V3N"E<CIE!0`4`%`!0`4`6ZHD0\,*`%H`1NE`"T`%
M`#4[B@!U`"'AA[T`+0`C=*`%H`*`$7I]*`'`X[`_6F`@<AL#`'L*`L.WGO@_
M6@5@8KUR,>PH%8/D]Z`Y0VC&02?H*!<H!">X'M0*S#8WI0%F-(QUH$%(`H`7
M)]33%87>WK1<+(7S#Z"BXN442#N*+BY10ZT[BY6+N'J*`LQ:!"=?I07;EWW[
M?Y_Y??YN'%`F[A2`0@'K2E%/<<9..PPC!KGE%Q9T1DI(2D4/^64;6ZG]:6Q+
MC?5;E2:`H25&5[^U:QE<E2Z,AJRPH`*`"@`H`MU1(C=/I0`M`!0`B]*`%H`;
MT?ZT`.H`1NF?2@!:`"@!%Z4`+0`@X8T`+0`C<$&@!:`$;[IH``<B@!:`&KP2
M*`'JQ4\4P!I""",#U-%PL+N/<`_44"L!V^H'X&@7*(-A'>@.47:IZ,?RH%RB
M!2>@/XT"L!1AVH"S`@CJ*!"4`%!6VV_]?U?_`(<E23/#4&;0^@04`%`!UH:N
M"=B-EQ]*PE"QT1GS"5!8\/D8;\#2$TF5Y[?'S)]<?X5I&?<B[3L_O*YX.#6A
M8E`!0`4`6ZHD*`$7I0`M`"#AB*`%H`:W!!H`=0`'D4`(O*B@!:`$'#$4`+0`
MA^\#0`M`"-RIH`4<B@`H`1>X]*`%H`:>'!]:`'4`(W*F@!1R*`"@!%[CTH`<
M"1T-,!I)W\D\BD`X$CN<?6F`,PZ[>?<T`E<7=["BX:+1#@JF,L1C'I2)Y41T
M$#T?'!Z4Q-$M!(4`%`!0`QE[BLI0ZHVA4Z,;61J.5L<'D>E(-QDT`D&Y2/K_
M`(U<96T,]8^A3(*D@C!%:E[B4`%`%I3E:HD6@!!PQ%`"T`(?O`T`+0`C#(H`
M%^Z*`%H`0=2*`%H`0\,#0`M`",,K0`H.10`4`(O3'I0`M`"='^M`"T`-?IF@
M!U`!0`B],>E`"T`)T?ZT`+0`C=CZ4`+3&D(1D4!<%^Z*0AZL5.0:`'^<A.TI
MP>30*PUXRO(Y7UH(:L(K%?I3):)001D4$BT`%`!0`UESTZU$H7V-(3MHQG2L
M&K&Z=Q0Q'2D`21+,.!S^H_\`K4U*Q#BUJON*<D;1G#?G6R=QIIC*8RT/O$51
M(M`"'A@:`%H`1AE:`%'(H`*`&IW%`#J`$/##WH`6@!&Z4`+0`4`(O3'I0`M`
M"='^M`"T`(W&#0`M`"$9%``OW:`%H`0<,?>@!:`$;C!H`6@!#R*8TNX`Y%`-
MBTA"+QD4`+0`AX8&@"1'*\'E?2@0YXPWS1\CTH):(P2IXID$JL&^M!+0Z@`H
M`*`$(!J914BHR<2,@CK6#36YT)I[`"0<BD,<0LJD$#/7'K0FT2X]5N5)H6C)
M[KZUK&5Q*71[DIX85KH5I_3_`.`+1H+3^E_P1&&118=O-"T6%RL*`::W$7I]
M*0A:`&]'^M`#J`$;IGTH`6@`H`1>E`"T`-'#'WH`=0`C<8-`"T`(>0:``<@4
M`+0`U>"10`Z@!&X(-`"T`(WW30`HZ4Q[!0+<1>X]*0"T`)T?ZT`+0`C=*`%H
M`D5@R;&)'N*!"^2/NALL*"6B,@J?0B@DD1\\'K3):'T""@`H`",CFDTFK,:;
M3NB-EQ]*PE%HWC-2$J2QX(;A_IG_`!I;;"<;D#=*ZB1:`"@!%Z?2@!:8TVMA
M!]XBBX^9BT7%?R7XC6[&C0>GG_7R'4:"LNX'I18+>:_KU$7I19CY6+03L(.&
M(I`+0`UN"#0`Z@!&^Z:``'(H`6@!%[CTH`6@!IX8&@!U`"-RIH`4'(S0`4Q[
M?U_7]?>(O<>E(0M`"='^M`"T`(W3/I0`M`!0`B]*`%H`125<XX[T`3`K(,-P
MW8T$M$;*5.#00/23LWYTR6B2@04`%`!0`QEQR*QE"VJ-X3OHQM9F@P\BND@1
M?NT`+0`@X8T`+0`C<$&@!:`$;E30`+RHH`6@!!]XB@!:=QW:$/!%%Q\S_I(6
M@5UV_,1AD4:#T\Q0<B@5EW_K\0HL%O3^O41>!BBS'RL6@D3H_P!:0"T`(_2@
M!:`"F-*XB^GI0%[;"TA"='^M`"T`(W8^E`"T`(1D4`"\J*`%H`0<,10`M`"'
M[P-`"T`3G+0_+\Y]^*!-$)5@,D8S09V%5RO':F)HF!!'%!(4`%`!0`UESR*S
ME"^J-(3MHR&K-!H^\10`Z@!#]X&@!:`$;E30`HY%`!0`U>XH`=0`AX84`+0`
MC=*`%H`*`&ITQZ4`.H`3H_UH`6G=CYGW$;C!HN/F]/N%H%==OZ_$",BC0-//
M\_\`(1>E`[+N+0Q/ML)T?ZTA"T`(W8^E`"T`(1D4`"_=%`"T`(O!(H`6@!#P
M0:`%H`1AE:`%'(H`56*G(H`<D[%CNP1Z4!85X^-R'*_RH,VABL5/%,DF5@PX
MH)%H`*`"@"O2.@:>&!H`=0`C#*T`*.10`4`(O3'I0`M`#>C_`%H`=0`C=/I0
M`M`!0`B]*`%H`:.'/O0`Z@!&['TH`6@!",B@`7[HH`6@!J\,10`ZF._<1N,&
MDPL+0(0\@T``Y`H`6@!%XR*`%H`0\,/>@!:`$896@!1R*`"@!%Z?2@!:`&]'
M^M`$B.4.1^5`#I54`,/E)[&@AHC!P<B@DF1]W'0TR6AU`@H`KTCH$;[M`"CD
M4`%`"+TQZ4`+0`@X8^]`"T`-?L:`'4`%`"+TH`6@!!PQ'XT`+0`UN"#0`Z@!
M#R#0`#D"@!:`$7C(H`6@!IX8&@!U`"'H:8TQ0<B@&@I"$7N/2@!:`$Z/]:`%
MH`1NF?2@!:`"@!%Z?2@!:`$'#'WH`6@!K]C0`Z@"17&`KC*_RH$*/+EX3@CI
M[T"<2,@J<'@T$#TD[-^=,EHDH$5Z1T!0`B]*`%H`0<,?>@!:`$;@@T`+0`C#
M(-``IR*`%H`0<,10`M`"'[P-`"T`(PR*``'(H`6@!%[CTH`6@!.C_6@!:`$;
MI0`M`!0`B]QZ4(=["TPM?83H_P!:0A:`$;L?2@!:``\B@!%.5H`6@!!PQH`6
M@!&X(-`"T`(W*F@`7E10`M`"+PQY]Z`)E82?*_7L:!-#'0H>>GK00U85'QP>
ME,EHC7E12-A:`&CAB*`'4`(W!!H`6@!&^Z:``'(H`6@!J\$B@!U`"'A@:`%H
M`1AE:`%'(H`*`&IW'I0`Z@!.C_6@!:`$;L?2@!:``\B@!%^[0`M`"='^M`"T
MP$;L?2@K<6@D0C(I`"G(%`"T`-7@D4`.H`0\$&@!:`$;E30`HY%`!0`U.XH`
M=0`AX84`+0!,W[U0$;&.JT"8QXRHSG(]:"&K$8^\10:"T`-;A@:`'4`(W*F@
M!1R*`"@!%[CTH`6@!IX?ZT`.H`1NGTH`6@`H`1>GTH`6@!O1_K0`Z@!&['TH
M`6@`(R*`$7E10`M`#1]XB@!U`"-V/I0`M`"$9%``OW13'>^XM`FK"+P2*0"T
M`-/##WH`=0`C<J:`%'(H`*`$7ICTH`6@!O1_K0`Z@!&Z?2@!:`#D=#B@!8G*
MC'4=P:`8T\,*`%H`1ONT`*.10`4`(O3'I0`M`"='^M`"T`-?H#0`Z@`H`1>E
M`"T`(.&-`"T`-;@@T`.H`0C(H`%^Z*`%H`1>"10`M`#3]X&@!U`"'D&@`'(%
M`"T`(O&10`M,:8AX8>](&A:!"-T^E`"T`%`"+TQZ4`+0`G1C[T`+0`U^QH`=
M0`'D4`(IRM`"T`(.&(H`&Z?2@!:`"@!$Z4`+0`G1_K0`M`"-Q@^E`"T`(>0:
M`!3E:`%H`0<,10`M`"'[P-`"T`(W*F@`4Y`H`6@!%XR*`%H`0\,/>@!:`$;[
MM`"CD4`%`"+W'I0`M`"='^M`"T`(W3-,:=A:`MV`\BD(1?NT`+0`@X8^]`"T
M`(W&#0`M`"-]TT`"G*T`+0`@^\10`M`"'A@:`%H`1>E`"T`-'#'WH`=0`C<8
M-`"T`(>0:``<@4`+0`U>"10`Z@!#PP-`"T`(PRM`"CD4`%`#4[B@!U`"=&'O
M0`M`"-TSZ4`+0`4`(O2@!:`$Z/\`6@!:`$;L?2@!:``\B@!%Y6@-A:8]QH^\
M12$.H`1N"#0`M`"-]TT``.10`M`#5X)%`#J`$/#`_A0`M`"-TH`6@!!PQ%`"
MT`-;@@T`.H`1ONF@`!R*`%H`1>X]*`%H`:>''O0`Z@!&Z4`+0`4`(O3Z4`+0
M`WH_UH`=0`C=,^E`"T`!Y%`"*<B@!:`&CAB*`'4`(W8^E`"T`(1D4`"G(%`"
MT`(O!(H`6@!#PPIE;BT$["-]TT@%!R*`"@!%[CTH`6@!IX?ZT`.H`1NE`"T`
M%`!0`AX8&@!:`$896@`!R*`%H`1>X]*`%H`3H_UH`6@!K],T`.H`*`$7I0`M
M`"#AC0`M`#6[&@!U``>10`B\J*`%H`0?>(H`6@!#]X&@!:`$(R*`!?NB@!:`
M$7@D4`+0`AX8>]`"T`(W2@!:8[]&%`-6$7N/2D(6@!.C_6@!:`&OT!H`=0`4
M`(O2@!:`"@!&Z4`+0`4`-3ICTH`=0`G1_K0`M`"-V/I0`M`"$9%``OW:"'HQ
M:!IW$'#$4%"T`(?O`T`+0`C<J:`!>5%`"T`(O!(H`6@!#PPH`6@!&&5H`4<B
M@`H`1>,B@!:`$/##WH`6@!&Z?2@!:`"@!%Z4`+3&F)_%]:`MU0M(0C=CZ4`+
M0`AY!H`%.5H`6@!!PQ%`"T`%`!0`B]*`%H`:.'/O0`Z@!&['TH`6@!",B@`7
M[HH`6@!J\$B@F0Z@@:W!!H+4A0P-`[@PRM`Q1R*`"@!J=Q0`Z@!#PP]Z`%H`
M1NGTH`6@`H`1>GTH`6@!.C_6@!:`$;IGTH`6@`/(H`13E:`%H`:.&(H`=0`C
M<8-`T+3"U]A#R#2$`Y`H`6@!J\$B@!U`"'A@:`%H`13E:`%H`0<,10`M`#6X
M(-`#J`$/(-``.0*`%H`1>,B@!:`&GA@:!/8=09B-]V@:(Z10\-Q@TQW!3QB@
M+CJ!C>C_`%H`=0`C=/I0`M``>10`B]*`%H`0<,:`%H`1NQ]*`%H`#R*`$7E1
M0`M`"#[Q%`"T`-/W@:`'4`(>0:``'(H`6F/<1>X]*0F+0`T\.#ZT`.H`1NE`
M"T`(/O$4`+0`AX8&@!:`$;E30`#D"@!:`$7N/2@!:`$Z/]:`%H`1^E`"T&04
M`14BPH`*'L-#P:B,BF@?L:T$.H`#R*`$4Y6@!:`$'#$4`+0`A^\#0`M`"$9%
M``IR!0`M`"+P2*`%H`0\,*`%H`1ONT`*#D4`%`"+W'I0`M`"=&^M,=[[BT":
ML-?IFD`Z@`H`1>GTH`#PP-`"T`(W2@!:`"@!J=QZ4`.H`3H_UH`6@!&['TH`
M6@`/(H`1?NT&<MQ:!$;#!H*0E(84`.K-[FB`]*$V@9$LC*<9R/>K3%8F1MXR
M*H0H^\10`M`"'A@:`%H`1N5-`"CD4`%`"+P2*`%H`0\,/>@!:`$;I]*`%H`*
M`$3I0`M`"='^M`"T`(W8^E`"TQIB'D4!8%^[2$+0`@X8T`#=*`%H`*`$7I]*
M`%H`;T?ZT`.H`1NQ]*`%H`#R*`$7E10`M`#5X8B@F0Z@@:XZ&@:&4B@H`45$
MBXBU)1"XPU6B4"N4Z4QC_.Y!Q3N*Q(KJW0\^E.XA6Z4`+0`4`(O3'I0`M`"'
MAA[T`+0`C=/I0`M`!0`B]*`%H`:.&(H`=0`C=CZ4`+0`A&10`+]T4`+3!.PU
M>"10.U]4.I"$/W@:`%H`1>E`"T`(.&-`"T`-;@@T`.H`0C(H`%^Z*`%H`1>"
M10`M`#3PP-`GL.H,Q&'RT#1'2*"@!14RV*CN+4%D<HZ&JB3U(ZH84`%`$Z2!
M@%)YZ55Q6'*PZ9YH$.H`0<,?>@!:`$;IGTH`6@`/(H`13E:`%H`0<,10`M`#
M6X(-`#J`$(R*``<@4`+0`B\9%`"T`-/#`^M`#J8]Q&&5I"%H`0<,10`M`"'[
MP-`"T`(W*F@`7[HH`6@!%X)%`"T`(>&'O0`M`"/]V@!1TH,@H`BI%A0`4,$.
MK(U&N,J::$R&K`*`"@`H`*`)8Y#N`)R#33%8E/4&F(6@`/(H`1>5%`"T`(/O
M$4`+0`AX8&@!:`$896@!1R*`"@!%[B@!:`$Z/]:`%H`:_2@!PY%`!3'>^X4A
M"'A@:`%H`1AD4`*.10`4`-3N*`'4`(>&'O0`M`"-TSZ4`+0`'D4`(GW:");B
MT$C&^]04AM(84`.K-[FBV$/2D#(3P:T`2@`H`*`"@`H`<'8=^*`+-42%`"+P
M2*`%H`0\,*`%H`1NE`"T`%`#4Z8]*`'4`)T;ZT`+0`C=,^E`"T`!Y%`")]V@
M!:`"@!&&5H`4<B@`H`1>F/2@!:`&]'^M`#J`$;IGTH`6@`(R*`$4Y6@!:`&C
MAB*"9#J"!K]C0-#*104`**B1<1:DHA<8:K6Q*&TQA0`4`%`!0`4`68SE!5(E
MCJ`$/#"@!:`$;I]*`%H`*`$7I0`M`#1PY]Z`'4`(W8^E`"T`!Y%`"+RHH`6@
M!J\,10`Z@`H`*`$7I]*`%H`0<,?>@!:`&MV-`#J``\B@!%Y44`+0`@^\10`M
M`#3]X&@3V'4&8C?=H!$=(L*`%%*6PX[BUF:$<HZ&JB+J1U0!0`4`%`!0`4`3
M0'J/QIH3):8A&Z?2@!:`"@!%Z4`+0`@X8C\:`%H`:W!!H`=0`A&10`+]T4`+
M0`B\$B@!:`&GA@:`'4`(OW:`%H`0<,:`%H`1N"#0`M`"-]TT`"\J*`%H`1>"
M10`M`"'AA0`M`"-]V@!1TH,@H`C/6D6)0`4`.K(U&N,J::W$R&K`*`"@`H`*
M`"@!\1PX]^*:$RQ3$!Y%`"*<K0`M`"#AB*`%H`0_>!H`6@!&&10``Y%`"T`(
MO4B@!:`$/##WH`6@!'^[0`HY%`"#AB*`%H`0_>!H`6@!&Y4T`*.10`4`-7N*
M`'4`(>&'O0`M`"-T^E`"T`%`#4Z4$2W'4$C'^]04AM(84`**S>YHMA:0$!X-
M:`)0`4`%`!0`4`*#@Y%`%H'(R*HD*`$'WB*`%H`0\,#0`M`",,K0`HY%`!0`
MU.X]*`'4`)_%]:`%H`1NF?2@!:``\B@!$^[0`A^\#0`Z@!&&5H`4<B@`H`1>
MF/2@!:`&]'^M`#J`$;I]*`%H`*`$7I0`M`#1PQ%!,MAU!`U^E`T,I%!0`HJ)
M%1%J2R.2-Q\VTX-4I+8F]M".J&%`!0`4`%`!0!8B.4'MQ5(ECZ`$/#"@!:`$
M;I0`M`!0`B]/I0`M`#>C_6@!U`"-TSZ4`+0`'D4`(IRM`"T`-'#$4`*WW:`%
M'(H`*`$7ICTH`6@!.C'WH`6@!K]C0`Z@`/(H`13E:`%H`0<,10`M`#6X(-`G
ML.H,Q#R#0"(Z184`**4MAQW+$4/.YQ]!7/*78T+'6LQ[D$MJC\CY36D:C1'+
M;8IR0/'U&1ZULI)B4NC(ZHH*`"@`H`F@/4?C30F2TQ"-TH`6@`H`1>E`"T`(
M.&-`"T`-;@@T`.H`#R*`$7E10`M`"#[Q%`"T`-;A@:`'4`(O2@!:`$'#'WH`
M6@!&XP:`%H`0\@T`"G*T`+0`@^\10`M`"'A@:`%H`1AE:`%'(H,F%`$9X-(L
M2@"Q'%MP3U_E56,G/L3!CWK*5%/;0J-5K<<"#7/*#CN;QDI;"U)0A`/6@32>
MY7EM%;E/E-:QJ-;DV:V*LD3Q_>''K6JDGL%^A'5#"@!\1PX]^*:$RQ3$%`"+
MTH`6@!!PQH`6@!#]X&@!:`$;E30`#D"@!:`$7@D4`+0`AX84`+0`C?=H`6@!
M!PQH`6@!&X(-`"T`(WW30``Y%`"T`-7@D4`.H`0\,#0`M`"-TH`6@`H`1>F/
M2@B6XM!(TJ6;`&:!WLB:.,(/4^M-(SE*X^F2%`!2:ON-.PX/ZUC*BOLFL:KZ
MC@0>E8.+CN;J2>PM2,0@'K0)I/<KRVBMRGRFM8U&MR;-;%1XGC^\./6M5),%
M),95#+8.0#ZU1(4`(.&(H`6@!#]X&@!:`$89%`"CD4`%`#4[CTH`=0`AX8>]
M`"T`(W3Z4`+0`4`%`"'[P-`"T`(W*F@!1R*`"@!%[CTH`6@!IX?ZT`.H`1NE
M`"T`%`"+T^E`"T`-'#'WH)EL.H(%!(Z&F*P\2>M%R7$?UIDA0`4`%`!2:ON-
M.PX/ZUC*BOLFL:KZC@0>E8.+CN;J2>PM2,0@'J*8FD]RO):*W*<&M(U&MR+-
M;:D:JR+M8<BNB+36@7N+3`0\,#0`M`",,K0`HY%`!0`B],>E`"T`-Z/]:`'4
M`(W3/I0`M`!0`B]*`%H`*`$896@!1R*`"@!%Z8]*`%H`3H_UH`6@!K]`:`'4
M`%`"+TH`6@!!PQH`6@!#@,">G>@-R78K?</X&F0XC""#@BD2)0`H8CI3$U<>
ML@/7BBY+B/IDA0`4`%``#BDTGHQIM;#@_K6$J/\`*;1J]QP.:P::T9LFGL+2
M&0SC@'\*WHO=$R(:W)$;I0`M`!0`B]/I0`M`"#AC[T`+0`UNQH`=0`'D4`(I
MRM`"T`(.&(H`6@`'(H`*`$7ICTH`6@!.C_6@!:`$;C!H`6@!#R#0`+]V@!:`
M$'#$4`+0`A^\#0`M`"-RIH`4'@&@!X<D8*[J8K#4!<9&/I2(:`@@X(H$)0`H
M8CI3$U<>L@/7BBY+B/IDA0`4`%``#BDTGHQIM;#@_K6$J/\`*;1J]PD&Z,X^
MM9PO&6IK=-:%:NHD*`$7I]*`%H`0<,:`%H`1N"#0`M`"-]TT`"_=%`"T`(/O
M$4`+0`AX8&@!:`$3[M`"T`(.&/O0`M`"-Q@T`+0`AY!H``<B@!:`&KP2*`'4
M`(>&!_"@!:`$896@!1R*`"@!%Z8]*`'`D=#0`,Y+#@9]:`L.#Y&'&13$T(P4
M<AOPH(<1M(04`*&(Z4Q-7)`X/7B@EH=3)"@`H`*`"DXI[C4FMB$C!(H.A.Z$
MI#$'#&@!:`$;@@T`+0`C<J:`%'(H`*`&KW%`#J`$/#`T`+0`C=*`%H`:HP2.
M.>G/6IYD*XZJ&(W!!H`6@!&^Z:``'(H`6@!%[CTH`6@!IX<'UH`=0`C#*T`*
M.10`4`(O3'I0`M`#>C_6@!U`"-TSZ4`+0`X!"!G(([T"%$BG@C('?I3"P&/(
MRIR*"&AA&.M(04`*&(Z4Q-7)`X/7B@EH=3)"@`H`BD'S4F;P>@VD6(?O`T`+
M0`C<J:`%'(H`*`$7ICTH`6@!O1_K0`Z@!&Z?2@!:`"@!%Z?2@"K4E$BRL/O<
MC]:%H3;L3-RO%.]P3%'(I@%`"+W'I0`M`"='^M`"T`-?IF@!U`!0`B]/I0`M
M`"#AC[T`+0`UN"#0`Z@`/(H`1?NB@!:`$'WB*`'`D'@XH`=M8MECE?:@EI,"
MG&5.13):&4A!0`Y7(]Q3$U<>K@^QID-6'4"&2#@&DS2F]2.D;",,K0`HY%`!
M0`B],>E`"T`)T?ZT`+0`U^Q]*`'4`%`"+TH`6@!!PQH`JU)04`*K%>AHL)JX
M\2L#G/'I2L+E1*D@?IP?2J38:B]'^M,!:`$;L?2@!:`$(R*`!#Q0`M`"#AC0
M`M`"-P0:`%H`1ONF@`!R*`%H`1>I%`"T`(>&%`"T`(Q.TX)H`520`0:`'[@P
M.Y<X[BF)H:H+#(!Q2(:$H$%`#E<CW%,35QQ8,I[&@459D=(W"@!%Z?2@!:`$
M'#'WH`6@!&XP:`%H`0\@T`"\J*`%H`0<,10`M`"'[P-`%6I*"@`H`*`%4E6!
M%`,E$JGDCD=O6B[)LQZR*W0X/H:?-W%MN*PX-,8#D"@!:`&KPQ%`#J`$;@@T
M`+0`C<J:`%'(H`*`$7N/2@!:`$_B^M`"T`(W2@!:`"@!J=,4`/5BO0TP%,AW
M#`QGJ:0#MRM]X8]Q3):&LFT9R"*"6AM(04`%!H%`Q!PQ]Z`%H`1N"#0`M`"-
M]TT``.10`M`#5X)%`#J`$/#`T`+0`C#*T`5:DH*`"@`H`*`"@`H`GB<;<,<$
M>M%[$O0>O''Y4^9"NA:8QIX<&@!U`"-RIH`4<B@`H`1>F/2@!:`&]'^M`#J`
M$;IGTH`6@`/(H`1?NT`+0`T</]:`'4`(W8^E`"T`/`1@,Y!'>F(,H>#CCN*!
M<HC(1R.1ZT$M#:14=@H*$;@@T`+0`C<J:`%'(H`*`$7N/2@!:`&GA_K0`Z@!
M&Z4`+0`4`5*DH*`"@`H`*`"@`H`*`"@"1)2#AN1[T+0FW8E<<50(<.10`4`(
MO3'I0`M`"='^M`"T`-;C!H`=0`'D4`(OW10`M`#1]XB@!U`#6X(-`#J`$(R*
M`!?NB@!:`$7@D4`/4D'@_G3`'#!B6`QVQ2$-H&(W*F@!1R*`"@!%[CTH`6@!
M.C_6@!:`&OT!H`=0`4`(O3Z4`+0!4J2@H`*`"@`H`*`"@`H`*`"@":%BVY2<
M@#-2]-NY$M-NY+Z^QQ^E$&V_Z[DQ;_KU"M"Q!]XT`+0`UNHH`=0`C?=-`"CH
M*`"@!%[_`%H`6@!I^^*`'4`(WW:`%'04`%`"+W^M`"T`)_'^%`"T`#.P7`/%
J`!0`4`(OW10`M`#1]\T`.H`:W44`.H`1ONF@`7[HH`6@!!]XT`+0`/_9
`

#End
