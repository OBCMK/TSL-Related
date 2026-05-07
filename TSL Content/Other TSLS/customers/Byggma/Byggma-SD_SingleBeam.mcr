#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.04.2010  -  version 1.15

This tsl is attached to the shopdrawview













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 15
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// 
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.15" date="07.04.2010"></version>

/// <history>
/// 1.00 - 31.10.2008 - 	Pilot version
/// 1.01 - 07.11.2008 -  Before/After hundegger added
/// 1.02 - 11.11.2008 -  Before/After hundegger added as aproperty
/// 1.03 - 12.11.2008 -  Toolpalette code added
/// 1.04 - 14.11.2008 -  Store state in dwg, do not recalc at dwgin
/// 1.05 - 14.11.2008 - 	Draw the entity if subLabel2 == ABH
/// 1.06 - 17.03.2009 -  Vertical dim has delteOnTop == FALSE
/// 1.07 - 20.03.2009 -  Add posnum and extr. profile
/// 1.08 - 26.03.2009 -  Rename from shopdrawWoodenPlates into BeforeHundegger
/// 1.09 - 19.11.2009 -  Hatch beams which are sheets (beamtype == _kSheeting)
/// 1.10 - 19.11.2009 -  Show posnum in shopdrawing
/// 1.11 - 17.03.2010 -  Use other vector to create planeprofiles
/// 1.12 - 17.03.2010 -  Add option to visualize the subEntities and the posnum/extrusion pofile name
/// 1.13 - 24.03.2010 -  Show posnum of subAssembly and not of main beam
/// 1.14 - 01.04.2010 -  Hide posnum in sheets when posnum and profile are also not shown
/// 1.15 - 07.04.2010 -  Sheets are no longer overlapping
/// </hsitory>

Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("|Yes|"),T("|No|")};
int arNYesNo[] = {_kYes,_kNo};

String arSShopdrawInformation[] = {
	"AH",
	"BH"
};
PropString sShopdrawInformation(0, arSShopdrawInformation, T("|Shopdraw Information|"));

double dDistBetweenPlates = U(500);

PropString sHatchPattern(1, _HatchPatterns, T("|Hatch pattern|"));

PropString sDimStyleTextGBm(2, _DimStyles, T("|Information text beam|"));
PropString sDimStyleTextSh(3, _DimStyles, T("|Information text sheet|"));

PropString sShowSubEntities(4, arSYesNo, T("|Show sub entities|"));
PropString sShowPosnumAndProfileName(5, arSYesNo, T("|Show posnum and profile name|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
}

int nShowSubEntities = arNYesNo[arSYesNo.find(sShowSubEntities,0)];
int nShowPosnumAndProfileName = arNYesNo[arSYesNo.find(sShowPosnumAndProfileName,0)];
sShowSubEntities.setReadOnly(true);
sShowPosnumAndProfileName.setReadOnly(true);

if( _bOnInsert ){	
	_Entity.append(getShopDrawView(T("|Select the view entity|")));
	_Pt0 = getPoint();
	
	if( nShowPosnumAndProfileName ){
		_PtG.append(getPoint(T("|Select point for posnum|")));
		_PtG.append(getPoint(T("|Select point for extrusion profile|")));
	}
	
	return;
}

if( _Entity.length() == 0 ){ eraseInstance(); return;}
Entity entView = _Entity[0];
ShopDrawView sdView = (ShopDrawView)entView;

// interprete the list of ViewData in my _Map
ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
int nIndFound = ViewData().findDataForViewport(arViewData, entView);// find the viewData for my view

//Modelspace 2 paperspace
CoordSys ms2ps;
//World coordSys
CoordSys csSdView = sdView.coordSys();
Vector3d vxV = csSdView.vecX();
Vector3d vyV = csSdView.vecY();
Vector3d vzV = csSdView.vecZ();

Line lnH(csSdView.ptOrg(), vxV);
Line lnV(csSdView.ptOrg(), vyV);

Display dp(3); // green
Display dpGBm(7); // black
dpGBm.dimStyle(sDimStyleTextGBm);
dpGBm.textHeight(100);
Display dpSh(7); // black
dpSh.dimStyle(sDimStyleTextSh);

TslInst tsl;

if (nIndFound<0) { // not during _bOnGenerateShopDrawing
	PLine plCir;
	plCir.createCircle(_Pt0,_ZU,U(500));
	PlaneProfile prof = PlaneProfile(plCir);
	Hatch hatch(sHatchPattern,U(50));
	dp.draw(prof,hatch);
}

if (nIndFound>=0) { 
	ViewData vwData = arViewData[nIndFound];
	Entity arEnt[] = vwData.showSetDefineEntities(); 
	ms2ps = vwData.coordSys();
	CoordSys ps2ms = ms2ps;
	ps2ms.invert();
	Vector3d vecView = -ms2ps.vecZ(); // -vecZ means view direction
	
	double dTotalLengthOfSubParts;
	int arNPosNum[0];
	int arNQty[0];
	Point3d arPtQty[0];
	String arSLabel[0];
	
	GenBeam gBm;
	for (int e=0; e<arEnt.length(); e++) {
		if (arEnt[e].bIsKindOf(TslInst())) { // take only genbeams
			tsl = (TslInst)arEnt[e];
			
			GenBeam arGBm[] = tsl.genBeam();
			
			if( arGBm.length() > 0 )
				gBm = arGBm[0];
						
			Map mapTsl = tsl.map();
			Entity arSubEnt[0];
			for( int i=0;i<mapTsl.length();i++ ){
				if( mapTsl.hasEntity(i) ){
					Entity ent = mapTsl.getEntity(i);
					arSubEnt.append(ent);
				}
			}

			for (int i=0; i<arSubEnt.length(); i++) {	
				Vector3d vx = ps2ms.vecX();
				Vector3d vy = ps2ms.vecY();
				Vector3d vz = ps2ms.vecZ();
				Line lnX(ps2ms.ptOrg(), vx);
				Line lnY(ps2ms.ptOrg(), vy);
				
				Sheet sh = (Sheet)arSubEnt[i];
				Beam bm = (Beam)arSubEnt[i];
				TslInst tsl = (TslInst)arSubEnt[i];
				int bIsBeam =  bm.bIsValid();
				int bIsBeamAsSheet = (bm.type() == _kSheeting);
				int bIsSheet = sh.bIsValid();
				int bIsTsl = tsl.bIsValid();
						
				if( bIsBeam ){
					Body bdBeam = bm.realBody();
					
					Point3d arPtBm[] = bdBeam.allVertices();
					Point3d arPtBmH[] = lnX.projectPoints(arPtBm);
					arPtBmH = lnX.orderPoints(arPtBmH);
					if( arPtBmH.length() < 2 )continue;
					Point3d ptL = arPtBmH[0];
					Point3d ptR = arPtBmH[arPtBmH.length() - 1];
					Point3d arPtDimBmH[] = {
						ptL,
						ptR
					};
					
					Point3d arPtBmV[] = lnY.projectPoints(arPtBm);
					arPtBmV = lnY.orderPoints(arPtBmV);
					if( arPtBmV.length() < 2 )continue;
					Point3d ptB = arPtBmV[0];
					Point3d ptT = arPtBmV[arPtBmV.length() - 1];
					Point3d arPtDimBmV[] = {
						ptB,
						ptT
					};
					
					Point3d ptBL = ptB + vx * vx.dotProduct(ptL - ptB);
					Point3d ptTR = ptT + vx * vx.dotProduct(ptR - ptT);
				
					Vector3d v = vzV;
					v.transformBy(ps2ms);
					v.normalize();
					Vector3d vecBeamView = bm.vecD(v);//ecView);
					Point3d ptBeamSurface = sh.ptCen()+0.5*sh.dD(vecBeamView)*vecBeamView;
					PlaneProfile prof = bdBeam.extractContactFaceInPlane(Plane(ptBeamSurface, vecBeamView),U(1));
					//prof.transformBy(ms2ps); // the prof is in ms, so transform it to ps
					PlaneProfile profMain = prof;
					profMain.transformBy(ms2ps);
					Hatch hatch(sHatchPattern,U(50));
					dp.color(bm.color());
					dp.draw(profMain);
					if( bIsBeamAsSheet )
						dp.draw(profMain,hatch);
					dp.color(7);
					
					if( nShowPosnumAndProfileName ){
						Point3d ptPosnum = bm.ptCen();
						ptPosnum.transformBy(ms2ps);
						dpSh.draw(bm.posnum(), ptPosnum, vxV, vyV, 0,0);
					}
					
					if( nShowSubEntities ){
						int nIndex = arNPosNum.find(bm.posnum());
						if( nIndex == -1 ){
							double dThisBmLength = abs(vx.dotProduct(ptR-ptL));
							Point3d ptBmPs = bm.ptCen();
							ptBmPs.transformBy(ms2ps);
							CoordSys csBmToProjection = ms2ps;
							CoordSys csTranslation;
							csTranslation.setToTranslation(Vector3d(_Pt0 - ptBmPs) + vxV * (dTotalLengthOfSubParts + .5 * dThisBmLength));//-vyV * U(1000));
							csBmToProjection.transformBy(csTranslation);
							prof.transformBy(csBmToProjection);	
																
							dp.color(sh.color());
							dp.draw(prof);
							if( bIsBeamAsSheet )
								dp.draw(prof,hatch);
							
							DimLine dimLineH(ptTR + vy * U(125), vx, vy);
							Dim dimH(dimLineH, arPtDimBmH, "<>", "<>", _kDimPar, _kDimNone);
							dimH.transformBy(csBmToProjection);
							dp.draw(dimH);
							
							DimLine dimLineV(ptTR + vx * U(125), vy, -vx);
							Dim dimV(dimLineV, arPtDimBmV, "<>", "<>", _kDimPar, _kDimNone);
							dimV.transformBy(csBmToProjection);
							dp.draw(dimV);
											
							Point3d ptQty = ptBmPs - vyV * U(250);
							ptQty.transformBy(csTranslation);
								
							dTotalLengthOfSubParts += (dThisBmLength + dDistBetweenPlates);
							int nPosNum = bm.posnum();
							if( nPosNum != -1 ){
								arNPosNum.append(nPosNum);
								arNQty.append(1);
								arPtQty.append(ptQty);
								arSLabel.append(sh.label());
							}
						}
						else{
							arNQty[nIndex]++;
						}
					}
				}
				else if( bIsSheet ){
					Body bdSheet = sh.realBody();
					
					Point3d arPtSh[] = bdSheet.allVertices();
					Point3d arPtShH[] = lnX.projectPoints(arPtSh);
					arPtShH = lnX.orderPoints(arPtShH);
					if( arPtShH.length() < 2 )continue;
					Point3d ptL = arPtShH[0];
					Point3d ptR = arPtShH[arPtShH.length() - 1];
					Point3d arPtDimShH[] = {
						ptL,
						ptR
					};
					
					Point3d arPtShV[] = lnY.projectPoints(arPtSh);
					arPtShV = lnY.orderPoints(arPtShV);
					if( arPtShV.length() < 2 )continue;
					Point3d ptB = arPtShV[0];
					Point3d ptT = arPtShV[arPtShV.length() - 1];
					Point3d arPtDimShV[] = {
						ptB,
						ptT
					};
					
					Point3d ptBL = ptB + vx * vx.dotProduct(ptL - ptB);
					Point3d ptTR = ptT + vx * vx.dotProduct(ptR - ptT);
					
					Vector3d vecSheetView = sh.vecD(vecView);
					Point3d ptSheetSurface = sh.ptCen()+0.5*sh.dD(vecSheetView)*vecSheetView;
					PlaneProfile prof = bdSheet.extractContactFaceInPlane(Plane(ptSheetSurface, vecSheetView),U(1));
					//prof.transformBy(ms2ps); // the prof is in ms, so transform it to ps
					PlaneProfile profMain = prof;
					profMain.transformBy(ms2ps);
					Hatch hatch(sHatchPattern,U(50));
					dp.color(sh.color());
					dp.draw(profMain);
					dp.draw(profMain,hatch);
					dp.color(7);
					if( nShowPosnumAndProfileName ){
						Point3d ptPosnum = sh.ptCen();
						ptPosnum.transformBy(ms2ps);
						dpSh.draw(sh.posnum(), ptPosnum, vxV, vyV,0,0);
					}

					if( nShowSubEntities ){
						int nIndex = arNPosNum.find(sh.posnum());
						if( nIndex == -1 ){
							Point3d ptShPs = sh.ptCen();
							ptShPs.transformBy(ms2ps);
							CoordSys csShToProjection = ms2ps;
							CoordSys csTranslation;
							csTranslation.setToTranslation(Vector3d(_Pt0 - ptShPs) + vxV * dTotalLengthOfSubParts);//-vyV * U(1000));
							csShToProjection.transformBy(csTranslation);
							prof.transformBy(csShToProjection);	
																
							dp.color(sh.color());
							dp.draw(prof);
							dp.draw(prof,hatch);
							
							DimLine dimLineH(ptTR + vy * U(125), vx, vy);
							Dim dimH(dimLineH, arPtDimShH, "<>", "<>", _kDimPar, _kDimNone);
							dimH.transformBy(csShToProjection);
							dp.draw(dimH);
							
							DimLine dimLineV(ptTR + vx * U(125), vy, -vx);
							Dim dimV(dimLineV, arPtDimShV, "<>", "<>", _kDimPar, _kDimNone);
							dimV.transformBy(csShToProjection);
							dimV.setDeltaOnTop(FALSE);
							dp.draw(dimV);
							
							Point3d ptQty = ptShPs - vyV * U(250);
							ptQty.transformBy(csTranslation);
												
							dTotalLengthOfSubParts += (abs(vx.dotProduct(ptR-ptL)) + dDistBetweenPlates);
							int nPosNum = sh.posnum();
							if( nPosNum != -1 ){
								arNPosNum.append(nPosNum);
								arNQty.append(1);
								arPtQty.append(ptQty);
								arSLabel.append(sh.label());
							}
						}
						else{
							arNQty[nIndex]++;
						}
					}
				}
				else if( tsl.bIsValid() ){
					Map mapTsl = tsl.map();
					String sSublabel2 = mapTsl.getString("subLabel2");
					
					if( sSublabel2 != sShopdrawInformation ) continue;
					
				}
			}
		}
	}
	if( nShowPosnumAndProfileName ){
		if( _PtG.length() < 2 ){
			_PtG.setLength(2);
			_PtG[0] = _Pt0 + U(100) * _XW;
			_PtG[1] = _Pt0 + U(200) * _XW;
		}
		
		String sPosNum = tsl.posnum();
		String sExtrProfile = ((Beam)gBm).extrProfile();
	
	//	dpGBm.draw("PosNr: ", _PtG[0], _XW, _YW, -1, 0);
		dpGBm.draw(sPosNum, _PtG[0], _XW, _YW, 1, 1);
	//	dpGBm.draw("ExtrPr: ", _PtG[1], _XW, _YW, -1, 0);
		dpGBm.draw(sExtrProfile, _PtG[1], _XW, _YW, 1, 1);	
	}
	
	for( int i=0;i<arPtQty.length();i++ ){
		
		dpSh.draw("PosNr: "+arNPosNum[i], arPtQty[i], _XW, _YW, 1, 2.5);
		dpSh.draw("Label: "+arSLabel[i], arPtQty[i], _XW, _YW, 1, 0);
		dpSh.draw("Qty: "+arNQty[i], arPtQty[i], _XW, _YW, 1, -2.5);
		
	}
}

















#End
#BeginThumbnail












#End
