#Version 8
#BeginDescription
version value="1.6" date="26aug15" author="thorsten.huck@hsbcad.com"
properties categorized, solid operation done by solid subtract to avoid tolerance issues by combined beamcuts

/// Orientation can oly be changed if both beams have same width and both axis lie on same plane.
/// The option 'Use optimal shoulder depth' will calculate the shoulder depth such that only one machining operation is neededfor the male timber.
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// Orientation can oly be changed if both beams have same width and both axis lie on same plane.
/// The option 'Use optimal shoulder depth' will calculate the shoulder depth such that only one machining operation is neededfor the male timber.
/// 
/// <version value="1.7" date="13dec24" author="kris.riemslagh@hsbcad.com"> Corrected tolerance direction on one of the beamcuts, which lead to an export problem.</version>
/// <version value="1.6" date="26aug15" author="thorsten.huck@hsbcad.com"> properties categorized, solid operation done by solid subtract to avoid tolerance issues by combined beamcuts </version>
/// Version 1.5    Added tolerance for beamcut to allow negative tolerances. 12-June-2012: KR for Randy Laplante (rl@hsb-cad.com)
/// Version 1.4    Increased body length on half lap beam cut on _Beam0: 25-Feb-2011: Randy Laplante (rl@hsb-cad.com)
/// Version 1.3    Added "Side" property to change the orientation of the tool head: 18-Jul-2007: David Rueda (dr@hsb-cad.com)
/// Version 1.2    BugFix    Date: 27-Jun-2007    Author: Alberto Jena (aj@hsb-cad.com)
/// Version 1.1    Add Perpendicular Cut to the Male, Drill just the intersection    Date: 12-Jun-2007    Author: Alberto Jena (aj@hsb-cad.com)
/// 
/// Version 1.0    provided by hsbSOFT LLC (SB)

// constants
	U(1,"mm");
	double dEps = U(0.1);

// alignmnet
	String sCategoryAlignment = T("|Alignment|");

	
	PropDouble dOffsetAxis(1, 0, T("|Offset from axis|"));
	dOffsetAxis.setCategory(sCategoryAlignment);
	
	PropDouble dTol(4, 0, T("|Tolerance|"));
	dTol.setCategory(sCategoryAlignment);

	String strFlipped [] = {T("|Unchanged|"), T("|Flipped|")};
	PropString prStrFlip (0, strFlipped, T("|Orientation|"), 0);
	prStrFlip.setCategory(sCategoryAlignment);
	int bFlip= strFlipped.find(prStrFlip);
	
	PropString prStrFlipSide(1, strFlipped, T("|Side|"), 0);
	prStrFlipSide.setCategory(sCategoryAlignment);
	int bSide= strFlipped.find(prStrFlipSide);
	
// peg properties
	String sCategoryPeg = T("|Peg|");
	PropDouble dPegDiam(5, U(20, .75), T("|Diameter|"));
	dPegDiam.setCategory(sCategoryPeg);
	
	PropDouble dPegOffsetX(6, 0, T("|Offset|") + " X");
	dPegOffsetX.setCategory(sCategoryPeg);
	
	PropDouble dPegOffsetY(7, 0, T("|Offset|") + " Y");
	dPegOffsetY.setCategory(sCategoryPeg);
	
	String sNoYes[] = {T("|No|"), T("|Yes|")};
	PropString prStrDrillMale(2, sNoYes, T("Drill in male beam"), 0);
	prStrDrillMale.setCategory(sCategoryPeg);
	int bDrillMale= sNoYes.find(prStrDrillMale);

// tooling
	String sCategoryTooling = T("|Tooling|");

	PropDouble dCutBack (0, 0, T("|Cutback|"));
	dCutBack.setCategory(sCategoryTooling );

	PropString prStrOpt(3, sNoYes, T("Use optimal shoulder depth"), 0);
	prStrOpt.setCategory(sCategoryTooling);
	int bUseOpt = sNoYes.find(prStrOpt);

	double dShoulderDepth = 0;
	PropDouble dShoulderDepthUi(2, U(30,2), T("Shoulder depth"));
	dShoulderDepthUi.setCategory(sCategoryTooling);
	dShoulderDepth = dShoulderDepthUi;
	
	PropString strPerpMaleCut (4,sNoYes,T("Perpendicular Male Cut"), 0);
	strPerpMaleCut.setCategory(sCategoryTooling);	
	int bPerpMaleCut = sNoYes.find(strPerpMaleCut);
	
	PropString strOnlyMillInter (5,sNoYes,T("Only Mill Intersect"), 0);
	strOnlyMillInter.setCategory(sCategoryTooling);	
	int bMillIntersect  = sNoYes.find(strOnlyMillInter);
	


//double dShoulderDepth=(ptSh1-ptT).length();

if (_bOnInsert) 
{
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}

// define some vectors
	Vector3d vecFx = _X1;
	if (vecFx.dotProduct(_X0) > 0)
		vecFx = -vecFx;
	//vecFx.vis(_Pt0,5);
	if(bSide)vecFx = -vecFx;

//
// check validy....
	Vector3d vecMz = _Beam0.vecD(vecFx);
	Vector3d vecMy = _X0.crossProduct(vecMz);// _Beam0.vecD(_Y1);
	if (!vecMy.isParallelTo(_Y1))
	{
		return;
	}
	vecMy.normalize();
	
	double dMh = _Beam0.dD(vecMz);
//vecMy.vis(_Pt0,2);

// define entering dir...
	Vector3d vecBcY = vecMy;
	if(bFlip)vecBcY = -vecBcY;
	//vecBcY.vis(_Pt0,2);

	
// define top& bot reference pts...
	double dDp =abs( _X0.dotProduct(vecFx));
	double dAngle = acos(dDp);
	double dConnL = dMh;
	if (dDp != 0)
		dConnL /=sin(dAngle);
	Point3d ptT = _Pt0+vecFx*dConnL*0.5;
	Point3d ptB = _Pt0-vecFx*dConnL*0.5;
	Line lnT(ptT, _X0);
	Line lnB(ptB, _X0);
	Point3d ptSh2 = lnT.intersect(_Plf,_H1);
	//ptSh2.vis(4);
	Point3d ptB2 = lnB.intersect(_Plf,_H1);
	
// make half  lap beamcut
	Point3d ptHl = _Pt0 + vecBcY*dOffsetAxis;
	Vector3d vecTx = _Z1.crossProduct(-vecBcY);
	vecTx.normalize();
	BeamCut bc (ptHl, vecTx, -vecBcY, _Z1, (ptT-ptSh2).length()*4, _W1*2, _H1*2, 0,1,1);
	_Beam0.addTool(bc);
	//bc.cuttingBody().vis(2);

// define vecSh1
	Vector3d vecSh1;
	Point3d ptSh1;
	Vector3d vecSh2; // perp

//Check if there is optimal settings
	int bApplyOptimal;
	if (bUseOpt)
	{
		vecSh1 = vecFx.crossProduct(_Y1);
		if (vecSh1.dotProduct(_X0) < 0)
		vecSh1*= -1;
		vecSh1.normalize();
		
		Line lna(ptSh2,vecSh1);
		Line lnb(ptT,vecFx);
		ptSh1 = lna.closestPointTo(lnb);
		vecSh2 = vecFx;
		ptSh1.vis();
		double dDist=vecMz.dotProduct(ptSh1-_Beam0.ptCen());
		double dBeamSide=_Beam0.dD(vecMz);
		if(dDist<dBeamSide*.5){
			bApplyOptimal=true;
		}	
	
		if(!bApplyOptimal){ // No chance to set optimal cut
			reportMessage(T("\nNo optimal shoulder depth is available here"));
			ptSh1 = ptT-vecFx*dShoulderDepth;
			vecSh1 = ptSh2-ptSh1;
			
			vecSh2 = _Y1.crossProduct(vecSh1);
			if (vecSh2.dotProduct(vecFx) < 0)
				vecSh2 = -vecSh2;
			vecSh2.normalize();		
		}
	}
	else
	{
		ptSh1 = ptT-vecFx*dShoulderDepth;
		vecSh1 = ptSh2-ptSh1;
		
		vecSh2 = _Y1.crossProduct(vecSh1);
		if (vecSh2.dotProduct(vecFx) < 0)
			vecSh2 = -vecSh2;
		vecSh2.normalize();
	}


// define shoulder points
	double dShLen1 = (ptSh1-ptSh2).length();
	vecSh1.normalize();
	vecSh1.vis(ptSh1, 4);

// perp dir...
	Line ln2(ptT,vecSh2);
	Plane pln1(ptSh1,vecSh2);
	Point3d ptBc = ln2.intersect(pln1,0);
	//ptBc.vis(6);
	//vecSh2.vis(ptT,5);
	double dDpTest = _Z1.dotProduct(_Pt0-ptBc);

	if (dDpTest <= 0 || abs(dDpTest) < 0.001)
	{
		// add beamcut
		vecTx = vecSh2.crossProduct(-vecSh1);
		vecTx.normalize();
		BeamCut bc2(ptBc, vecTx, vecSh1, vecSh2, _W1*4, dShLen1*1.1, (ptT-ptBc).length()*1.1,0,1,1);
		bc2.setDoSolid(FALSE);
		//bc2.cuttingBody().vis(5);
		_Beam0.addTool(bc2);
		// need a sawcut to finish off...
		if (abs(dDpTest) > 0.0001)
		{
			HalfCut hc(ptSh1, _Z1,-vecFx, 0);
			_Beam0.addTool(hc);
		}
		// use solid subtract
		PLine pl(vecBcY);
		pl.addVertex(ptT);
		pl.addVertex(ptSh1);
		pl.addVertex(ptSh2);
		pl.addVertex(ptSh2+vecFx*dMh);
		Body bd(pl,vecBcY*_W1*2, 0);
		//bd.vis(9);
		// subtract or add the solid
		SolidSubtract sosu(bd, _kSubtract);
		//sosu.cuttingBody().vis(40);
		_Beam0.addTool(sosu);
	}
	else
	{
		// add beamcuts
		vecTx = _Z1.crossProduct(vecFx);
		vecTx.normalize();
		BeamCut bc2(ptSh1, vecTx, vecFx, _Z1, _W1*4, dShLen1*1.1, dShLen1*1.1,0,1,1);
		_Beam0.addTool(bc2);
		
		vecTx = vecSh2.crossProduct(vecSh1);
		vecTx.normalize();
		BeamCut bc3(ptSh1, vecTx, vecSh1, vecSh2, _W1*4, dShLen1*1.1, dShLen1*1.1,0,1,1);
		_Beam0.addTool(bc3);	
	}
	
//////////////////////////////////////////////////
// stretch male beam
//Checking if prependicular cut is valid here
	int bApplyPerp;
	Point3d ptTmp=ptSh2-vecMz*_Beam0.dD(vecMz);
	double dDist=_Z1.dotProduct(ptTmp-_Beam1.ptCen());
	double dBeamSide=_Beam1.dD(_Z1);
	if(dDist<dBeamSide*.5){
		bApplyPerp=true;
	}

	if (bPerpMaleCut)
	{
		if(bApplyPerp){
			if (bUseOpt)
			{
				Cut endcut (ptSh2-vecSh1*(dCutBack), _X0);
				_Beam0.addTool(endcut, TRUE);
			}
			else
			{
				Cut endcut (ptSh2-vecSh1*(dCutBack/(cos(_Z1.angleTo(vecSh1)))), _X0);
				_Beam0.addTool(endcut, TRUE);
			}
		}
		else
		{
			reportMessage(T("\nPerpendicular cut not possible here"));
			Cut endcut (_Pt0+_Z1*(_H1-dCutBack), _Z1);
			_Beam0.addTool(endcut, TRUE);
		}
	}
	else
	{
		Cut endcut (_Pt0+_Z1*(_H1-dCutBack), _Z1);
		_Beam0.addTool(endcut, TRUE);
	}

///////////////////////////////////
// female tooling....
	Vector3d vecTy = ptB-ptSh1;
	vecTy.normalize();
	//vecTy.vis (ptB, 2);

	if (bMillIntersect)
	{
		if (bPerpMaleCut&&bApplyPerp)
		{
			if (bUseOpt&&bApplyOptimal)
			{
				ParHouse phf1(ptBc+vecBcY*dOffsetAxis, vecSh1, _Beam0.vecD(vecSh2), -vecBcY, _Beam1.dD(_X0)-dCutBack, _Beam0.dD(_X1)*0.5, _Beam0.dD(vecBcY), 1, -1, -1);
				//phf1.cuttingBody().vis(2);
				_Beam1.addTool(phf1);
				//////////////////////
				double dBcH = abs(vecSh2.dotProduct(ptB-ptSh1));
						
				vecTx = vecMz.crossProduct(vecBcY);
				vecTx.normalize();
				//ptB.vis(1);
				double dBcz = abs(vecMz.dotProduct(ptB-ptSh1));
				ParHouse phf2(ptSh1+vecBcY*dOffsetAxis, _X0 , vecMz, -vecBcY, (_Beam1.dD(_X0)-dCutBack)*cos(_X0.angleTo(vecSh1)), dBcz, _W1, 1,-1,-1);
				//phf2.cuttingBody().vis(3);
				_Beam1.addTool(phf2);
			}
			else
			{
				Vector3d vecAux = ptSh1-(ptSh2-vecSh1*(dCutBack/(cos(_Z1.angleTo(vecSh1)))));
				ParHouse phf1(ptSh1+vecBcY*dOffsetAxis, vecSh1, _Beam0.vecD(vecSh2), -vecBcY, vecAux.length() , _Beam0.dD(_X1)*0.5, _Beam0.dD(vecBcY), 1, -1, -1);
				//phf1.cuttingBody().vis(2);
				_Beam1.addTool(phf1);
				
				//////////////////////
				double dBcH = abs(vecSh2.dotProduct(ptB-ptSh1));
						
				vecTx = vecMz.crossProduct(vecBcY);
				vecTx.normalize();
				//ptB.vis(1);
				double dBcz = abs(vecMz.dotProduct(ptB-ptSh1));
				ParHouse phf2(ptSh1+vecBcY*dOffsetAxis, _X0 , vecMz, -vecBcY, (vecAux.length())*cos(_X0.angleTo(vecSh1)), dBcz, _W1, 1,-1,-1);
				//phf2.cuttingBody().vis(3);
				_Beam1.addTool(phf2);
	
			}
		}
		else
		{
			////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
				
				
				Vector3d vecAux = ptSh1-(ptSh2-vecSh1*(dCutBack/(cos(_Z1.angleTo(vecSh1)))));
				double dBcz = abs(vecTy.dotProduct(ptB-ptSh1));
				ParHouse phf1(ptSh1+vecBcY*dOffsetAxis, vecSh1, vecTy, -vecBcY, vecAux.length() , dBcz*.9, _Beam0.dD(vecBcY), 1, 1, -1);
				//ParHouse phf1(ptSh1+vecBcY*dOffsetAxis, vecSh1, vecTy, -vecBcY, vecAux.length() , _Beam0.dD(_X1), _Beam0.dD(vecBcY), 1, 1, -1);
				//phf1.cuttingBody().vis(2);
				_Beam1.addTool(phf1);
				
				//////////////////////
				double dBcH = abs(vecSh2.dotProduct(ptB-ptSh1));
						
				vecTx = vecMz.crossProduct(vecBcY);
				vecTx.normalize();
				//vecTx.vis(ptB, 3);
				//ptB.vis(1);
				//double dBcz = abs(vecMz.dotProduct(ptB-ptSh1));
				ParHouse phf2(ptB+vecBcY*dOffsetAxis, _X0 , vecTy, -vecBcY, (_Beam1.dD(_X0)-dCutBack)/cos(_X0.angleTo(_Z1)), dBcz*.9, _W1, 1,-1,-1);
				//phf2.cuttingBody().vis(3);
				_Beam1.addTool(phf2);
	
			
		}
	}
	else
	{	


		double dBcH = abs(vecSh2.dotProduct(ptB-ptSh1));
		vecTx = (-vecSh2).crossProduct(vecBcY);
		vecTx.normalize();
		
		PLine plSub(vecMy);
		//ptSh1.vis(2);
		plSub.addVertex(ptSh1);
		
		Point3d ptSh2 = ptSh1 + vecSh1 * _Beam[1].dD(_Z1) * 3;
		//ptSh2.vis(2);
		plSub.addVertex(ptSh2);
		
		Point3d pt4 = Line(ptB, -vecFx).intersect(Plane(ptB, vecFx), -dTol);
		Point3d pt5 = Line(pt4, _X0).intersect(_Plf, _Beam[1].dD(_Z1) * 2);
		//pt5.vis(2);		
		plSub.addVertex(pt5);
		
		//pt4.vis(2);	
		plSub.addVertex(pt4);
		plSub.close();
		plSub.transformBy(vecBcY*dOffsetAxis+vecFx*dTol);
		//plSub.vis(1);
		Body bdSub(plSub, vecBcY*_W1,1);
		bdSub.vis(11);
		_Beam[1].addTool(SolidSubtract(bdSub,_kSubtract));
		//vecFx.vis(pt4,4);		
		
		
		
		Point3d ptBc1 = ptSh1 + vecBcY * dOffsetAxis + vecFx * dTol;
		BeamCut bcf1(ptBc1, vecTx , vecBcY, - vecSh2, dShLen1 * 5, _W1, dBcH - abs(dTol), 0, 1, 1);
		//ptBc1.vis(2);
		//vecTx.vis(ptBc1, 2);
		bcf1.cuttingBody().vis(2);
		bcf1.setDoSolid(false);
		_Beam1.addTool(bcf1);
	
		vecTx = vecMz.crossProduct(vecBcY);
		vecTx.normalize();
		double dBcz = abs(vecMz.dotProduct(ptB-ptSh1));
	
		// Version 1.5    KR: request by Randy Laplante (rl@hsb-cad.com) request from Normerica: added tolerance for beamcut
		Point3d ptBc2 = ptB + vecBcY * dOffsetAxis;
		//vecTx.vis(ptBc2, 2);
		BeamCut bcf2(ptBc2, vecTx , vecBcY, vecMz, dShLen1*5, _W1, dBcz - abs(dTol), 0,1,1);
		//bcf2.cuttingBody().vis(2);
		bcf2.setDoSolid(false);
		_Beam1.addTool(bcf2);
	}



/*
PLine pl(vecBcY);
pl.addVertex(ptSh1);
pl.addVertex(ptSh2);
pl.addVertex(ptB2);
pl.addVertex(ptB);
Body bd(pl,vecBcY*_W1, 1);
//bd.vis(9);

// subtract or add the solid
SolidSubtract sosu(bd, _kSubtract);
//_Beam1.addTool(sosu);
*/
/////////////////////////////////////////
// make pegs
	Point3d ptPeg = ptB+(ptSh1-ptB)*0.5;
	//dLen = _H1/sin(dAngle);
	double dLen = (ptSh1-ptSh2).length();
	ptPeg += vecSh1*dLen*0.5;
	// apply offsets
	ptPeg += vecSh1*dPegOffsetX+vecFx*dPegOffsetY;
	
	Drill dr1(ptPeg-_Y1*_W1, ptPeg+_Y1*_W1, dPegDiam*0.5);
	_Beam1.addTool(dr1);
	if (bDrillMale)
		_Beam0.addTool(dr1);


//Display something
	double dSize = Unit(25, "mm");
	Point3d ptDraw = _Pt0+_X0*(_H1*0.5);
	Display dspl (-1);
	PLine pl1(_ZW);
	PLine pl2(_ZW);
	pl1.addVertex(ptDraw+_X1*dSize);
	pl1.addVertex(ptDraw-_X1*dSize);
	pl2.addVertex(ptDraw-_X0*dSize);
	pl2.addVertex(ptDraw+_X0*dSize);
	dspl.draw(pl1);
	dspl.draw(pl2);
	
	//Visual Aids
	Point3d ptTmpM=_Pt0+_X0*U(500);
	vecMz.vis(ptTmpM,2);
	vecMy.vis(ptTmpM,2);
	
	Point3d ptTmpF=_Pt0+_X0*U(1000);
	vecFx .vis(ptTmpF,3);





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"D9U1&=V"JHR23P!3)IX
M;:/S)Y4C3(&YS@9/0?6N6O+N?66</YD%@>%AY5I1W+]P#_=].O7``"ZOFUWD
M@KIH;,<9X,^/XG']WT7\3Z!W`````'``H&%4!0`!P`.U(33$+FFYI,TF:`%)
MI,TF::30`N:3-)FDS0`N:;FC-)F@09HI,TE`"YI*2B@`HI**`"BDHH`***KW
M=];649>XF5.,A2?F;Z#O0`MW>06,!FN'V(.^,UPVJZM-JLP+`I`AS'%_4^I_
ME2:IJ<VJS;Y/EA4_NXNR^Y]35&@!****!AVIM./2NW\(^!9KR9;W6('BM4.4
M@D&&E/N.R_S^G4`K^#/!IUB07]^I6QC;Y8^AE([>R_SKUB.-(HUCC1410`JJ
M,``=@*(HHX(EBB14C4855&`*?2&)12T4`+1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%5[V]@T^V,]P^U0<`#DL>P`[D^E6*Y2_L[N_UN[G2[4&
MU<10QRQ;U0&-&)&",$ENO/`%`%;;<7NH'4+TD-_RQMR<B$=/INQW'J1SUJQF
MJDO]K6^3)IZR1CJ\4N2?HN"?UJ,:I;#_`%Y:U/I<KY9_\>IB+I-)FFA@Z*ZD
M,C#*L#D&C-`"YIN:3-)F@!<TF:3-)0(7-)29I*`%S244E`!1244`%%%)0`44
M44`%%%/55$4DTK[(HQEF_H/<TFTE=CC%R=EN9^IZG!I=OYDOS.W"1CJQ_P`/
M>N"GFDN;F2XF;=(YR3Z>P]JZJY-A=7#32Z<KL>,M/(<#TZU%Y&E_]`N/_O\`
M2?\`Q5<?]H4._P"!Z/\`9.)[?B<N>E-KJ?(TO_H%Q_\`?Z3_`.*H^SZ7_P!`
MJ/\`[_2?_%4?VA0[A_9.)[+[SE:*ZK[/I?\`T"H_^_TG_P`55BQEL-/O([J#
M2;<RQG*%W=@I]<$]:7]H4.X_[*Q/;\3;\&>"?LRQZGJL0\\D-%`RY\OT)]^G
MT_EWM<-_PG%]_P`^MO\`^/?XT?\`"<7W_/K;_P#CW^-']H4.X?V5B>WXG<T5
MPW_"<7W_`#ZV_P#X]_C1_P`)Q>_\^MO_`./?XT?VA0[A_96)[?B=S17#?\)O
M>_\`/K;_`/CW^-'_``F][_SZV_\`X]_C1_:%#N']E8GM^)W5%%%=IYP4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%8D/_(2U3_KY7_T3'6W6!'/"NK:G
M&TL8=KA2%+#)'E1C/Z&@"Y6?JFL6^E*`ZF69QE8QT_$T:IK%OI<9!(DN/X80
M?U;T%<-=74U[<//.Y>1CR?3V'M7GXS&*FN6#][\CU<!E[K/GJ+W?S+)UG4/.
M:1;J1-QSL0X0>P7I4T>OWB_ZU8)A_MQ@?JN#6517D1KU8NZDSWY8:C)6<%]Q
MNIKT#<2V;+[QR_T(_K5A=2TZ0<7,D?M+$?\`V7-<U171',*\=W<Y)Y5AI;*W
MHSL$A\Y-\,D4B^H?'Z'!IKPR(?F0_7J*Y-'>-MR.RMZJ<5;BU?4(0`MW*5'1
M7.\?D<BNJ&:+[<?N.*IDK_Y=R^\W:2LM->GS^]M[>0?[FT_^.D5876;-_P#6
M6T\9[['##\B!_.NF.84)=;''/*L3'97]&7*2F)=Z?*/DO`A])8RI_3(_6ITB
M,W^HDBF]HY`Q_+K73&M3G\,DSCGAZM/XHM?(CI*>\4D?WXV7_>7%,K0Q"BBB
M@`HHIY$4,/GW,@CB[#^)_914RDHJ[V*A"4WRQ5V'[J*`W%RYCA!P,#)8^@%8
M6H:@]ZX55\N!/N1`YQ[D]S3;_4);Z09&R%.(X@>%']3ZFJE>#B\8ZSY8_"?4
M8#+XT%SSUE^04445Q'IA1110`4444`%%%%`!1110`4444`>PT4E%?6'P@ZBD
MHH`6BDI:`"BBB@`HHHH`****`"BBB@`HHKG=8U>5IFM+.78J<2RKUS_='I[F
M@"36]4X:QM7(D/$LBG&P>@/K_*L*::'2X!)*BM,PS%$P[_WS[?SIEU=+I-M&
M8PIN9!F,-SL']['<^F?KS7/3327$K2RNSNW5F.37G8S&^SO"&_Y'K8#+G5M5
MJ?#V[_\``$DD>61I)&+.QRQ)R2:;117B'TFP4444#"BBB@`HHHH`****`"BB
MB@"S#J%Y;_ZJYF4?W0YP?PK1C\0O@"XM8I?=0%)_'!K%HK6%>I3^%F%3#4:O
MQQ3.A&JZ;*>5GM_;:''YY'\JF26TF_U5[`3Z.2A_\>P/UKF**ZHYE66]F<,\
MGP\OANCJW,5K&;BY=#&IX5'#%SZ#'\^U<Y>W<E]=//)U;HHZ*.P%5Z*RQ.+G
M7LGHC?!X&&&NUJWU"BBBN4[@HHHH`****`"BBB@`HHHH`****`"BBB@#U[-+
MFF9I<U]8?"#LTN:;FC-`#Z*;FES0`M+3<TM`"T4E%`"T444`%%(2%!)(`'))
MKG-1ULW?^CV#-Y9X>4<%O9?\?R]@`U'77G,EM995,[6GSR?4+_C^7K6+=7L>
MD!8TB22YQG:PRL8[9]31<WD&EKY:!9+I>!'CY8_KZD>GY],5STLKS2M+*Y=V
M.68GDFO,QF-Y5R4WJ>QE^7.;]I66G1=_^`$TTEQ,TLKEY'.68]Z9117C-W/H
MDDE9!11U.!716=E9VTL,4D:3S.DI<OG".F.`.AP<@YSG%:4Z;F]#.K55-79S
MM%=N]O8SP2L]C;`?9H'PL87!9F#'*X/0#\JY[7-*CTZ<&W<O"V`<]5;`./R/
M%:5<-*$>:]T84<9"I+D:L_Z_S,FBBBN<[`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`]:S2YJ/-+FOK#X0DS
M2YJ/-+F@!^:7-,S2YH`?13<T9H`?13<TN:`'44W.!D]*Y34M2?4I&BC8BT4X
M`4_ZWW/MZ#\?H`3:QJ(U!UM;8EK<-EV7I*>P'J/YUE7MZ-+C9$8&\<8&TY\H
M=SG^]4>HWITU!;VY`N67YW'6('L/0_RKGJ\O&8WEO3I[]SVLOR[FM6J[=$'4
MY-%%%>.?0A1110!)`RI<1.WW5<$_3-7+><IJJP2$AD>=3^+=?I6?4ZRQ2&,W
M,3.T8PLBOM<#L#P00/IG'&>E7"5C*I"YTUK=!["5B?O6$/'T+9_F*B\22*+,
M(1S))&Z'U`C(/]/SK+CU""UMFCC1YRT'DXD.T?CCGOZBJ5U=S7LHDF;)"A%4
M?=4#L*ZIUU[/EZG'3PK]KS[+_AO\B"BBBN(]$****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/5<TN:BS3LU]8?
M"$F:7-1YI<T`29HS3,TN:`'YI<TS-+F@!^:;)-'#$TLKA$499B>`*@NKR&SA
M,LS8&<`#JQ]![UA7EY-JL@B1?+MU&Y@Q&3CNQZ`"@!+S4;C5',,89+=SA8P/
MFD'O['T_/TK)O=5^P-Y-DRF<??F`!"^R_P"--N-:2!&CLANE.5,Y'`_W1].Y
M]>E874Y->3C,=IR4G\SW<ORUI^TKKT7^8K,68LQ)8G))/)I***\D]X****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`].S2YJ+-.S7UA\(29I<U'FES0!+FES
M46:=F@"3-0W5[#90^;,Q`)PH`R6/H!4=U=QVENTTAX4<#NQ]!6$HFU"X\V=@
M&"Y)_AC7T_\`K]Z`%EDEU*\:=AL55^57/$:]R3T'O_6LC5=2BDA%I:,QBSF2
M0C&\]ACTIFJZB)&:TMF_T=#RP_Y:GU/MZ"LJO%QF-Y[TX;'T67Y<J=JM7?HN
MP4445YI[(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`>CAJ7-1`TV
M6:.")Y975(T!9F8X`'K7UA\(6,T[-<P=0U#4)#+;RM96H_U>8P9)!_>(8?*/
M0=?6EW:G_P!!:7_OS'_\30%SI\U!=WT=I'EOFD;[D8/+'_#WKGM^I_\`06E_
M[\Q__$U6DM;R68S/JDY<C&?+CX_\=H%<T-DMU(US<NOR\M(QPD8]O\Y-8VI:
MG]I_T>WRMJISSUD/]X_T':K,MM>RVWV=M19HLYP8ER?Q&*J_V,__`#]?^0__
M`*]<>+I5JJY8-)'HX&OAJ#YZB;E^1G45H_V,_P#S]?\`D/\`^O1_8K_\_7_D
M/_Z]>?\`V;6[K^OD>K_;&'[/^OF9U%:7]B/_`,_?_D/_`.O2_P!B/_S]_P#D
M/_Z]']FUNZ_KY!_;&'[/^OF9E%:?]AO_`,_?_D/_`.O2_P!A/_S]_P#D/_Z]
M']FUNZ_KY!_;&'[/^OF9=%:O]@O_`,_?_D+_`.O1_8+?\_G_`)"_^O1_9M;N
MOZ^0?VQA^S_KYF516O\`V`W_`#^?^0O_`*]'_"/M_P`_G_D+_P"O1_9M;NOZ
M^0?VQA^S_KYF116Q_P`(\W_/Y_Y"_P#KTO\`PCS?\_GYQ?\`UZ/[-K=U_7R#
M^V,/V?\`7S,:BMO^P9?^?BW_`._#?_'*/[`E_P"?BW_[\-_\<H_LVMW7]?(/
M[8P_9_A_F8E%:=[IJ:?:M<7%W;J@X`$#$L>P`\SDURI\1R6LTD,^FVLC*1CY
MI!@$`]F]ZRK8*=*/--JW]>1OA\QIUY\E-._R_P`S7HK*_P"$K7_H$6O_`'\D
M_P#BJ/\`A*E_Z!%K_P!_)/\`XJN7W?YOS_R.ZT_Y7^'^9JT5E_\`"5+_`-`F
MU_[^2?\`Q5+_`,)2G_0)M?\`OY)_\52O'^;\_P#(+3_E?X?YFG169_PE"?\`
M0)M?^_DG_P`52_\`"3I_T";;_OY)_P#%47C_`#?G_D/EJ?RO\/\`,TJ*SO\`
MA)X_^@3;?]_)/_BJ7_A)H_\`H$VW_?R3_P"*HO#^;\_\@Y:G\K_#_,T**S_^
M$EC_`.@3;?\`?R3_`.*I?^$EC_Z!-M_W\D_^*I<T/YOS_P`@Y:G\K_#_`#+]
M%4/^$EC_`.@3;?\`?R3_`.*I?^$DC_Z!5M_W\D_^*HYH?S?G_D/DJ?RO\/\`
M,O452_X2./\`Z!5M_P!_)/\`XJC_`(2./_H$VW_?R3_XJCFA_-^?^0<E3^7\
MO\R[15+_`(2.+_H%6W_?R3_XJC_A(XO^@5;?]_)/_BJ7/#^;\_\`(/9U/Y?R
M_P`R[15/_A(HO^@5;?\`?R3_`.*H_P"$AB_Z!5M_W\D_^*HYX?S?G_D/V=3^
M7\O\RY153_A(8O\`H%6W_?R3_P"*H_X2&+_H%6W_`'\D_P#BJ.>'\WY_Y![.
MK_+^7^9;HJI_PD,7_0*MO^_DG_Q5'_"0Q?\`0*MO^_DG_P`51SP_F_/_`"#V
M=7^7\O\`,MT54_X2&+_H%6W_`'\D_P#BJ7_A((O^@5;?]_)/_BJ.>'\WY_Y!
M[.K_`"_E_F6J*J_\)!%_T"K;_OY)_P#%4?\`"01?]`JV_P"_DG_Q5'/#^;\_
M\@]G5_E_+_,]%EGBMX7FF=4C0;F9C@`5@2O<ZS<QR31F'3XVWI$_WI3V+#L!
MUP>_IBDC+ZQ*MW/N%HC9MX>S8Z2-ZGT'0=?>M&OKSX&XVBBB@0E)2TE`!24M
M)0`4M)2T`+2TE+0`ZE%)2B@!:=3:=0`HI:04M`QU+24M`"U6O]0M]-M3/<-@
M9PJ@99V[`#N:AU;4TTNR:8J))6.V*/."[>E<C-<7%]<?:KM@9<851]V,>@_J
M:`$GFN+^\-W=MR,^7%G(C!_KTYKF-4_Y"D_U7_T$5T]<QJG_`"%)_JO_`*"*
M\_,_]W?JCU<F_P!Z7HRJ*6D%+7S;/L!1UIU-'6G4BD+2BDI12&+WIU-[TZDR
MA:6DI:D:"G#K3:<.M`Q:***0Q:***0P'6G4T=:=0,****0"T444@`4M(*6@8
M4444`>IFDI325]Z?EPVBBB@!*2EI*`"DI:2@`I:2EH`6EI*6@!U**2E%`"TZ
MFTZ@!12T@I:!CJH:GK%MIBJKYDG<9CA3[S?X#WI-2U>WTV/#'S+AA^[A4_,Q
M_H/>N4;S)KB2ZN6#W$A^8@<*.P`]*`"66>[N#<W;AYB,`#[J#^ZO^/>DI33<
M\T`+7,:I_P`A2?ZK_P"@BNGKF-4_Y"D_U7_T$5Y^9_[O\T>KDW^]+T95%+2"
MEKYMGV`HZTZFCK3J12%I124HI#%[TZF]Z=290M+24M2-!3AUIM.'6@8M%%%(
M8M%%%(8#K3J:.M.H&%%%%(!:***0`*6D%+0,****`/4S24II*^]/RX;1110`
ME)2TE`!24M)0`4M)2T`+2TE+0`ZE%)2B@!:=3:=0`HJAJFJQZ;$`%,MQ)_JX
ME/)]SZ`>M0ZSJCV,:06VUKN;[N>0B]V(_P`\USX5R[2S2-+,_P!^1NI]![`>
ME`R-(R&>65M\\AS))W)_PI].--H`::8W6GFF;7>1(XD+R.0J*.I-``N2ZHJL
MSL0JJHR2?05U5GX#TR>#SM4AD-W(<L(YL!>``.GM6CHOAZWTMA<.QFNBN"[=
M$]0H[5MYJ)PC-<LE=&E.I.G+F@[,YS_A7WAS_GWN?^_Y_P`*/^%?>'/^>%S_
M`-_S_A729I<UC]4H?R(Z/KV)_P"?C^\YO_A7WAS_`)X7'_?\_P"%+_PK[P[_
M`,\+C_O^?\*Z3-.S1]4H?R+[@^OXG_GX_O.:_P"%?>'?^>%Q_P!_S_A2_P#"
MOO#O_/"X_P"_Y_PKI<TN:/JE#^1?<'U_%?\`/Q_><U_PK[P[_P`\;C_O^?\`
M"E_X5]X>_P">-Q_W^/\`A72YI<T?5*'\B^X/K^*_Y^/[SFO^%?>'O^>-Q_W^
M/^%+_P`*^\/?\\;C_O\`&NES2YI?4\/_`"+[A_7\5_S\?WG,_P#"O?#W_/&X
M_P"_QI?^%?>'_P#GE<?]_C739I<T?4\/_(ON#^T,5_S\?WG,_P#"OO#_`/SR
MN/\`O\:/^%>^'_\`GE<?]_C73YI<T?4\/_(ON#^T,5_S\?WG,?\`"O?#_P#S
MRN/^_P`:/^%>^'_^>5Q_W^-=/FES1]3P_P#(ON#^T,5_S\?WG,?\*\\/_P#/
M*X_[_&C_`(5[H'_/*X_[_&NHS2YH^IX?^1?<']H8O_GX_O.7_P"%>Z!_SSN/
M^_QH_P"%>:!_SSN/^_IKJ,TN:/J>'_D7W!_:&+_Y^/[SE_\`A7F@?\\[C_OZ
M:/\`A7F@?\\[C_OZ:ZBEH^I8?^1?<']H8O\`Y^/[SEO^%>:!_P`\[C_OZ:/^
M%>:!_P`\[C_OZ:ZJBCZEA_Y%]P?VCB_^?C^\Y7_A7F@?\\[C_OZ:/^%>:!_S
MSN/^_IKJJ6CZEA_Y%]P?VCB_^?C^\XHTE*:2NHX1M%%%`"4E+24`%)2TE`!2
MTE+0`M+24M`#J44E**`%K*U+63;R&ULU6:Y'W]Q^6/TS[^U1W.NYG>WLHO,*
MY5IV^XI]O[W/8>_-9440B#$L7=R6=VZL3WH&(L9#-))(TLTAR\C=6_P'H*#3
MS3#0`TTVG&GVUM<7LWE6T1D8$;CG"IGU-`$4,,UU<);VZ;YGZ#L!W)/8"NRT
M70X],7SI2);MA@R8X4>BC^O>C2-)BTM7;?YL\A^:0C''8`=A6INI#)MU+FH@
MU+NH`ES3LU#NIVZ@"7-+FHMU+NH`ES2YJ/=2[J`)<TN:BW4N:`)<TN:CW4N:
M`),TN:CS2YH`DS2YJ/-+F@"3-+FH\TN:`),TN:CS2YH`?FES3,TN:`'YI<TS
M-+F@!V:7-,S2YH`=2TW-&:`.--)2FDIDC:***`$I*6DH`*2EI*`"EI*6@!:6
MDI:`'5@ZGJ/VU6L[&7Y<XFG0\`?W5/<G]*;J-ZU_/)90N1:Q\3.AY<_W`?3U
M_+BHU1(T"(H51T`&`*!C518T5$4*JC``'2D-.IIH`8:8:>:6W@>\O%MHR5&-
MTC@9V+_B>W_UJ`(X89;VX^SVPS)W8_=0>I/]*['3[2/3[-+>/G;RS8Y9NY-,
MM;:&S@6&!`JC\S[D]S5C=2&3`TX&H0:7-`$V:=FH<TN:`)MU.S4.:4&@";-+
MFH@U+NH`FS2@U%FES0!+FG9J+-+F@"7-+FHLT[-`$N:7-19I<T`2YI<U%FG9
MH`DS2YJ/-+F@"3-+FH\TN:`),TN:9FC-`$F:7-,S1F@"3-+FF9HS0!)FC-,S
M2YH`Y$TE*:2F2-HHHH`2DI:2@`I*6DH`*6DH+*B%F("@9))X`H`<2%!)(`')
M)K!N;V74R4MW>&S!_P!8IPTWT]%]^_TZES=7&J92(B*P;@MCYY1[?W5/KU^G
M%/VA%55`"@8`%`R-8TBC6.-0J*,!0.!0:>U,-`#*::=38H9KQRL#!$4X>4C(
M!]!ZF@`M[:2^F\N,E8U/[R7'3V'O_*NAM+:&SB\N%<`G))Y+'U)J*UACM8%A
MB!"KW)R3[FIPU(9,&IP:H-U.#4`3AJ<&J`-3@U`$VZG!JAW4[=0!-NI0U0AJ
M<&H`EW4[=4(:G;J`)@U*&J'=3@U`$VZES4.ZG;J`)LTNZH@U*#0!+NIVZHLT
MN:`)<TN:BS3@:`)<TN:BS2YH`ES2YJ/-+F@"3-.S46:7-`$N:7-1YI<T`29I
M<U'FES0!)FES4>:7-`%?^P;7_GI-^8_PH_L&U_YZ3?\`?0_PK4HH`RO[`M?^
M>DW_`'T/\*/[`M?^>DW_`'T/\*U:*`,K_A'[3_GI-_WT/\*3_A'[3_GI-_WT
M/\*UJ*`,G_A'[3_GI-_WT/\`"C_A'K3_`)Z3_P#?0_PK6HH`R?\`A'K3_GI/
M_P!]#_"JUYX0L+Y42:>Z\I3N,8=0K^F[Y>1[5OT4`8/_``B5A_SUN?\`OI?\
M*0^$;`_\MKG_`+Z7_P")K?HH`Y\^#]//_+:Z_P"^E_\`B:3_`(0[3_\`GM=?
M]]+_`/$UT-%`'-OX*TYT*_:+Q<]U=0?_`$&K,?A:PBC6.-YE11@`%>/TK;HH
M`Q_^$<L_^>L__?0_PI?^$<L_^>D__?0_PK7HH`R/^$>M/^>L_P#WT/\`"E_X
M1^T_YZ3_`/?0_P`*UJ*`,K^P+7_GI-_WT/\`"C^P;7_GI-_WT/\`"M6B@#+_
M`+"M?^>DWYC_``I?[#MO^>DWYC_"M.B@#,_L2V_YZ3?F/\*7^Q;;_GI+^8_P
MK2HH`SO[%M_[\OYC_"C^Q[?^_+^8_P`*T:*`,_\`L>W_`+\OYC_"E_LBW_OR
M_F/\*OT4`4/[)@_OR_F/\*7^RH/[\GYC_"GS:E96]_;6$US&EW=;O)A+?,^T
M$D@>@`ZU;H`H_P!EP?WY/S'^%+_9D/\`?D_,?X5=HH`I?V9#_?D_,?X4O]G0
M_P!Z3\Q_A5RB@"I_9T/]Y_S'^%']GQ?WG_,?X5;JI8ZE9:FDSV-S'<)#*89&
MC.0'&"1GVR*`%^P1?WG_`#'^%'V"+^\_YBK5%`%;[#%_>?\`,4?8H_[S_F*L
MT4`5_L<?]Y_SH^QQ_P!YOSJQ10!!]DC_`+S?G1]E3U;\ZGHH`@^RIZM^=+]F
M3U;\ZFHH`A^SIZM2_9T]6I[,J(6=@J@9))X%)'(DL:R1G<C#*GU%`#Z***`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M*XSQQXJ_LJV.GV4G^FRCYV'_`"R4_P!3V_/TK*M6C1@YR-\/AYXBHJ<-V1:]
M\0X]-U&2SL;9+GR^'D+X&[N!ZXKG;WXIZI#`T@MK.-1T^5B?YURMI:SWMU';
M6T;232-A5'>N:UG[1'J<]K<H8WMY&C*'L0<&O"ABL36DW>T?ZT/KJ>68.FE!
MQ3EY_F?0W@CQ`_B7PQ!?S[/M&]XY@@P`P/'_`(Z5/XUJ:W<RV6@:C=P$+-!:
MRR(2,@,JDC^5>4?!?5_*U"_T=V^69!/$#_>7AA^((_[YKU'Q-_R*FL?]>,W_
M`*`:]W#RYX)L^6S&A[#$2BMMU\SY\^%VHWFJ_%S3[R_N9+BYD$Q>21LD_NG_
M`$]J^F*^1_`?B"U\+>+[/5[R*:6"W60,D(!8[D91C)`ZD=Z],N?V@D6<BU\.
MLT79I;O:Q_`*<?G7;5@Y2T1Y%&I&,?>9[917#^"/B=I7C29K-(9++4%7?]GD
M8,'`Z[6XSCTP#6KXN\:Z3X,L$N-1=FEER(;>(9>3'7Z`=R:QY7>QT\\;<U]#
MHZ*\+N/V@K@RG[/X>B6//'F7))_115_2?CW#<W<4&H:%)$)&"B2WG#\DX^Z0
M/YU7LI]B%7AW+'QVUS4M,TS2K&RNW@@OC,+@1\%PNS`SUQ\QR.]:/P+_`.1`
ME_Z_I/\`T%*Y[]H3[OAWZW/_`+2K#\#?%&Q\%>#6T_[!->7SW3R[`XC15(4#
M+<G/!Z"M%%NFDC)S4:S;/HFBO%]/_:!MI+A4U'09(83UD@N!(1_P$J/YUZWI
M>JV6M:;#J&GW"SVLRY1U_D?0CN*QE"4=S>-2,MF7:*SM1UBUTW"R$O*1D1KU
M_'TK*'B>YDYAT\LOKN)_I4EG345D:5K3:A<O!);&%E3=G=GN!TQ[U%J.O26E
M\]I#9F5TQD[O49Z`>]`&Y17,MXCOXANETXJGJ0P_6M33-9M]3RB@QRJ,E&/\
MO6@#2HJM>WUO80>;.^`>@'5OI6&WBS+$16+,H]7P?Y&@"7Q8Q%A"`3@R<C/7
MBM72_P#D$V?_`%Q7^5<MJ^M1ZG:QQB%HW1]Q!.1TKJ=+_P"05:?]<5_E0!;H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@#"\6>(X?#&A/?2??=Q%"""07()&?;`)_"O![SQ#'<7,EQ*\DTTC%F;'4U[
M#\4['[9X#NV5=SV\D<R@#_:"G]&->$V]AC#3?@M>/F*3FN=Z=CZO(H05%S2U
MO9GO?@/P_%IVCP:C+'_IMW$'.[K&AY"C\,$__6K@?B]X?,&OV^J6R#;>IMD`
M/\:8&?Q!7\C60/'/B/2X5\C5)6QA567#C'I\P-+K7C2[\76MFMY;112VA?+Q
M$X?=M['IC;Z]Z'7I+#<L%:Q5'!8J&-]M.2:=[^G3]#)\)3WFD^+--NXH78K.
MJLJ#)96^5@!ZX)KZ$\3<>%-8_P"O&;_T`UR7P\\(?8HDUJ_CQ<R+_H\;#_5J
M?XC[D?D/K76^)O\`D5-8_P"O&;_T`UVX&,U"\^IY&=8BG5K6A]E6O_78^7/`
M6@6WB;QG8:3>/(EO,7:0QG#$*A;&>V<8KZ)?X7^#6TUK(:)`JE=HE4GS1[[R
M<YKPSX._\E.TO_=F_P#13U]15Z5:34M#P,/&+C=H^2/"$DNE?$;2!"YW1ZC'
M"3ZJ7V-^8)KJ_COYW_"=6V_/E_8$\OT^^^?UKDM$_P"2D:=_V%X__1PKZ1\8
M^#-$\90P6NI,8KJ,,UO+$X$BCC/!ZKTR,?E5SDHR39E3BY0:1Y_X3UKX46?A
MJPCO8+`7HA47/VRQ:5_,Q\WS%3QG.,'I6]::5\+/%MTD6F1Z=]K1MZ+;9MWR
M.<A>-WY&L(_L^VF?E\0S`=@;4'_V:O*?$VBS^"_%UQIT-[YDUFZ/'<1?(>0&
M4]>",CO4I1D_=9;E*"]Z*L>H?M"?=\._6Y_]I4WX0^!?#NN^&9-5U33Q=W(N
MGB7S';:%`4_=!QW/6J?QKO'U#0/!M[(-KW%O+,PQT++"?ZUU_P`"_P#D0)/^
MOZ3_`-!2AMJD"2=9W,'XM_#S1-,\,G6]'LELYK>5%F6(G8Z,=O3L02.1[TWX
M`ZG+Y&M::[DPQ^7<1K_=)R&_/"_E6_\`&[6K>R\$G2S*OVJ^E0+%GYMBMN+8
M],J!^-<S\`;%WDUV[((CV10*?4G<3^7'YTE=TM1M)5E8]!T:W&K:Q+<7(W*/
MWA4]"<\#Z?X5V(`50```.@%<CX:D%KJDUM+\K,I4`_W@>G\ZZ^L#J$JK<ZA9
MV1_?S(C-SCJ3^`YJT3A2?05Q>D6RZQJDTEVS-QO(!QGG^5`'0?\`"1:6>#<'
M'O&W^%8-BT/_``E*M:G]RSMMQP,$&NA_L'3-N/LBX_WF_P`:Y^U@CMO%BPQ#
M;&DA"C.>U,"740=2\4I:N3Y:$+@>@&X_UKJHH8X(A'$BH@Z*HQ7*S,+/QB))
M"`K.,$],,N*ZVD!SGBR-!:P2!%WF3!;'.,>M;&E_\@JT_P"N*_RK*\6?\>,'
M_73^AK5TO_D%6G_7%?Y4`6Z***`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`0@,""`01@@UQNO?#C2M4#36(%A<GG]VO[M
MC[KV_"NSHK.I2A45IJYM1Q%6A+FINS/`=5^&WBL7'E0:<L\:=)(YT"M]-Q!_
M2NA\!_#>^MKXW7B"U$,4+!HX"ZOYC=B<$C`].]>NT5A'!4HV/0J9SB:D'#17
MZK?\PK/UVWEN_#VI6UNF^::TECC7(&YBA`'/O6A176>2SP/X:_#WQ3H7CS3]
M1U/26@M(A*'D,T;8S&P'`8GJ17OE%%5.3D[LB$%!61\Y:5\-/&%MXWL=0ET9
MEM8]2CF>3SXN$$@).-V>E>A_%CP3K?BS^RKC16A\RQ\W<KR[&.[9C:<8_A/4
MBO2J*IU&VF2J,5%Q[GS<OAGXN6:^3&^M(@X"QZEE1],/BK7A_P""_B+5=26X
M\0L+.V+[YMTPDFD[G&"1D^I/X&OH>BG[9]"?J\>K/-/BGX!U/Q;:Z/'HWV5%
ML!*ICE<IPP3:%X(XVGKCM7EZ?"[XB:8Y^Q6<J^K6U]&N?_'P:^FZ*4:KBK#E
M1C)W/F^Q^#?C/6+P2:LT=H"?GFN;@2OCV"DY/L2*]W\,>&['PIH4.E6"GRT^
M9Y&^](YZL??^@`K9HI2J.6C*A2C#5&%JV@&ZG^U6CB.;J0>`2.^>QJJK^)81
MLV>8!T)VG]:Z>BH-#(TK^V&N7;4,"'9\J_+UR/3\:SI]"OK*\:XTMQ@GA<@$
M>W/!%=110!S(@\27/R22B%?7<H_]!YI+70;FQUBVE!\V$<N^0,'![5T]%`&3
MK.C+J2*\;!+A!A2>A'H:SHCXCM$$0B$BKPI;:W'US_.NGHH`Y.XL==U3:MRJ
=*BG(!*@#\N:Z6RA:VL8('(+1QA21TX%3T4`?_]GU
`




#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Added some additional overshoot to the solid subtract to properly cut out the shape." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="8" />
      <str nm="DATE" vl="1/30/2025 2:29:35 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Corrected tolerance direction on one of the beamcuts, which lead to an export problem." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="12/13/2024 1:54:32 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End