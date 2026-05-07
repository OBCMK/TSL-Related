#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.03.2009  -  version 1.1

This tsl is attached to the shopdrawview










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: 	Anno Sportel (as@hsb-cad.com)
* date: 			26.03.2009
* version 1.0:	Pilot version
* version 1.1:	Add Bill Of Material
*
*/

Unit (1,"mm");
double dEps = U(0.1);

PropString sHatchPattern(0, _HatchPatterns, T("|Hatch pattern|"));

PropString sDimStyleBOM(1, _DimStyles, T("|DimStyle BOM|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	_Entity.append(getShopDrawView(T("|Select the view entity|")));
	_Pt0 = getPoint();
	_PtG.append(getPoint(T("|Select point for posnum|")));
	_PtG.append(getPoint(T("|Select point for extrusion profile|")));
	
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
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
	
	Vector3d vx = ps2ms.vecX();
	Vector3d vy = ps2ms.vecY();
	Vector3d vz = ps2ms.vecZ();
	Line lnX(ps2ms.ptOrg(), vx);
	Line lnY(ps2ms.ptOrg(), vy);
		
	GenBeam gBm;
	Entity arEntBOM[0];
	for (int e=0; e<arEnt.length(); e++) {
		if (arEnt[e].bIsKindOf(TslInst())) { // take only genbeams
			TslInst tsl = (TslInst)arEnt[e];
			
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

			//Display to draw nailplates
			Display dpNailPlate(1);
			
			//All points of the main beams (rafters)
			Point3d arPtBm[0];
			
			//All subEntities, also from nested subassemblies
			Entity arAllEnt[0];
			//Add the rafters and the sheet on the back of the beams
			arAllEnt.append(arSubEnt);
			
			for (int i=0; i<arSubEnt.length(); i++) {	
				GenBeam gBm = (GenBeam)arSubEnt[i];
				Beam bm = (Beam)arSubEnt[i];
				
				//get the vertices if it is a beam
				if( bm.bIsValid() ){
					arPtBm.append(gBm.envelopeBody(FALSE, TRUE).allVertices());
			
					//Draw the nailplates attached to this beam
					//get the tools attahced
					Entity arETool[] = bm.eToolsConnected();
					//Go over those tools
					for( int i=0;i<arETool.length();i++ ){
						//Is it a tsl...?
						Entity ent = arETool[i];
						TslInst tsl = (TslInst)ent;
						
						//Only take the nailplates
						if( !tsl.bIsValid() || tsl.scriptName() != "Byggma-Nailplate" ) continue;
						
						//get the pline from the tsl. The PLine describes the shape of the nailplate
						Map mapBm = tsl.map();
						PLine pl = mapBm.getPLine("Nailplate");
						
						//Draw the nailplate
						pl.transformBy(ms2ps);
						dpNailPlate.draw(pl);
						
						//Add it to the list for the BOM
						arEntBOM.append(tsl);
					}						
				}
				
				//Find the sub-entities from the nested subAssemblies
				if( gBm.bIsValid() ){
					TslInst tslSA = gBm.subAssembly();
					if( tslSA.bIsValid() ){
						Map mapTsl = tslSA.map();
						for( int i=0;i<mapTsl.length();i++ ){
							if( mapTsl.hasEntity(i) ){
								Entity ent = mapTsl.getEntity(i);
								arAllEnt.append(ent);
							}
						}
					}
				}									
			}
			
			//Extreme points of main beams
			Point3d arPtBmX[] = lnX.orderPoints(arPtBm);
			Point3d arPtBmY[] = lnY.orderPoints(arPtBm);
			
			//Draw overall dimension line
			Point3d ptL, ptR, ptB, ptT;
			if( arPtBmX.length() > 1 && arPtBmY.length() > 1 ){
				ptL = arPtBmX[0];
				ptR = arPtBmX[arPtBmX.length() - 1];
				ptB = arPtBmY[0];
				ptT = arPtBmY[arPtBmY.length() - 1];
				
				Point3d arPtDimTotal[] = {ptL, ptR};
				DimLine dimLine(ptB - vy * U(500), vx, vy);
				Dim dim(dimLine, arPtDimTotal, "<>", "<>", _kDimPar, _kDimNone);
				dim.transformBy(ms2ps);
				dp.draw(dim);
			}
			
			arAllEnt.append(gBm);		
			for (int i=0; i<arAllEnt.length(); i++) {	
				Sheet sh = (Sheet)arAllEnt[i];
				Beam bm = (Beam)arAllEnt[i];
				TslInst tsl = (TslInst)arAllEnt[i];
			
				if( bm.bIsValid() ){
					Body bdBeam = bm.realBody();
					bdBeam.transformBy(ms2ps);
					dp.color(bm.color());
					dp.draw(bdBeam);
				}
				else if( sh.bIsValid() ){
					Body bdSheet = sh.realBody();
										
					Vector3d vecSheetView = sh.vecZ();
					Point3d ptSheetSurface = sh.ptCen()+0.5*sh.dD(vecSheetView)*vecSheetView;
					PlaneProfile prof = bdSheet.shadowProfile(Plane(ptSheetSurface, vecSheetView));
					//prof.transformBy(ms2ps); // the prof is in ms, so transform it to ps
					PlaneProfile profMain = prof;
					profMain.transformBy(ms2ps);
					Hatch hatch(sHatchPattern,U(50));
					dp.color(sh.color());
					dp.draw(profMain);
					dp.draw(profMain,hatch);
				}
			}
			arEntBOM.append(arAllEnt);	
		}
	}
	
	//Draw Bill Of Material
	Display dpBOM(7);
	dpBOM.dimStyle(sDimStyleBOM);
	dpBOM.textHeight(U(100));
	
	//Order entities by posnum
	String arSSortKey[arEntBOM.length()];
	for(int s1=1;s1<arEntBOM.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			//Used to sort
			String sSortS11;
			String sSortS2;
			
			//S11
			Beam bmS11 = (Beam)arEntBOM[s11];
			Sheet shS11 = (Sheet)arEntBOM[s11];
			TslInst tslS11 = (TslInst)arEntBOM[s11];
			if( bmS11.bIsValid() ){
				sSortS11 = bmS11.posnum();
				while( sSortS11.length() < 3 )
					sSortS11 = "0"+sSortS11;
				sSortS11 = "b-" + sSortS11;
			}
			else if( shS11.bIsValid() ){
				sSortS11 = shS11.posnum();
				while( sSortS11.length() < 3 )
					sSortS11 = "0"+sSortS11;
				sSortS11 = "s-" + sSortS11;
			}
			else if( tslS11.bIsValid() ){
				sSortS11 = tslS11.posnum();
				while( sSortS11.length() < 3 )
					sSortS11 = "0"+sSortS11;
				sSortS11 = "t-" + sSortS11;

			}

			//S2
			Beam bmS2 = (Beam)arEntBOM[s2];
			Sheet shS2 = (Sheet)arEntBOM[s2];
			TslInst tslS2 = (TslInst)arEntBOM[s2];
			if( bmS2.bIsValid() ){
				sSortS2 = bmS2.posnum();
				while( sSortS2.length() < 3 )
					sSortS2 = "0"+sSortS2;
				sSortS2 = "b-" + sSortS2;
			}
			else if( shS2.bIsValid() ){
				sSortS2 = shS2.posnum();
				while( sSortS2.length() < 3 )
					sSortS2 = "0"+sSortS2;
				sSortS2 = "s-" + sSortS2;
			}
			else if( tslS2.bIsValid() ){
				sSortS2 = tslS2.posnum();
				while( sSortS2.length() < 3 )
					sSortS2 = "0"+sSortS2;
				sSortS2 = "t-" + sSortS2;
			}
			
			arSSortKey[s11] = sSortS11;
			arSSortKey[s2] = sSortS2;
			
			//Sort
			if( sSortS11 < sSortS2 ){
				arSSortKey.swap(s2, s11);
				arEntBOM.swap(s2, s11);
				s11=s2;
			}
		}
	}
	
	String sPreviousSortKey = "hsbCAD";
	
	String arSPosnum[] = {"Number"};
	String arSName[] = {"Name"};
	String arSLabel[] = {"Label"};
	String arSLength[] = {"Length"};
	String arSWidth[] = {"Width"};
	String arSHeight[] = {"Height"};
	String arSQuantity[] = {"Quantity"};
	
	for( int i=0;i<arEntBOM.length();i++ ){
		GenBeam gBm = (GenBeam)arEntBOM[i];
		TslInst tsl = (TslInst)arEntBOM[i];
		
		String sSortKey = arSSortKey[i];
//		sSortKey = sSortKey.right(sSortKey.length() - 2);
		
		if( sSortKey != sPreviousSortKey ){
			String sPosnum, sName, sLabel, sLength, sWidth, sHeight, sQuantity;
			double dLength, dWidth, dHeight;
			if( gBm.bIsValid() ){
				sPosnum = sSortKey;//gBm.posnum();
				sName = gBm.name();
				sLabel = gBm.label();
				dLength = gBm.solidLength();
				dWidth = gBm.solidWidth();
				dHeight = gBm.solidHeight();
				sQuantity = "1";
			}
			else if( tsl.bIsValid() ){
				sPosnum = sSortKey;//tsl.posnum();
				sName = tsl.scriptName(); sName = sName.right(sName.length() - 7);//; sName = sName
				sLabel = tsl.propString(T("|Quality|"));
				dLength = tsl.propDouble(T("|Length of nail plate|"));
				dWidth = tsl.propDouble(T("|Width of nail plate|"));
				dHeight = tsl.propDouble(T("|Thickness of nail plate|"));
				
				sQuantity = "1";
			}
			sLength.formatUnit(dLength, 2, 0);
			sWidth.formatUnit(dWidth, 2, 0);
			sHeight.formatUnit(dHeight, 2, 0);
			
			arSPosnum.append(sPosnum);
			arSName.append(sName);
			arSLabel.append(sLabel);
			arSLength.append(sLength);
			arSWidth.append(sWidth);
			arSHeight.append(sHeight);
			arSQuantity.append(sQuantity);			
		}
		else{
			arSQuantity[arSQuantity.length() - 1] = arSQuantity[arSQuantity.length() - 1].atoi() + 1;
		}
		
		sPreviousSortKey = sSortKey;
	}
	
	//Row and Column size
	double dColumnW = U(750);
	double dRowH = U(150);
	
	//Table size
	double dTableW = 7 * dColumnW;
	double dTableH = arSPosnum.length() * dRowH;

	//TopLeft
	Point3d ptTopLeft = _Pt0 - vxV * dTableW + vyV * dTableH;
	
	//Start points
	Point3d ptPosnum = ptTopLeft + vxV * .5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptName = ptTopLeft + vxV * 1.5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptLabel = ptTopLeft + vxV * 2.5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptLength = ptTopLeft + vxV * 3.5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptWidth = ptTopLeft + vxV * 4.5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptHeight = ptTopLeft + vxV * 5.5 * dColumnW + vyV * .5 * dRowH;
	Point3d ptQuantity = ptTopLeft + vxV * 6.5 * dColumnW + vyV * .5 * dRowH;
	
	//Row
	PLine plRow(ptTopLeft, ptTopLeft + vxV * dTableW);
	dpBOM.draw(plRow);
	//Column
	PLine plColumn(ptTopLeft, ptTopLeft - vyV * dTableH);
	dpBOM.draw(plColumn);
	
	//Draw table and content
	for( int i=0;i<arSPosnum.length();i++ ){
		//Draw row
		plRow.transformBy(-vyV * dRowH);
		dpBOM.draw(plRow);

		//Posnum
		String sPosnum = arSPosnum[i];
		ptPosnum -= vyV * dRowH;
		dpBOM.draw(sPosnum, ptPosnum, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Name
		String sName = arSName[i];
		ptName -= vyV * dRowH;
		dpBOM.draw(sName, ptName, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Label
		String sLabel = arSLabel[i];
		ptLabel -= vyV * dRowH;
		dpBOM.draw(sLabel, ptLabel, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Length
		String sLength = arSLength[i];
		ptLength -= vyV * dRowH;
		dpBOM.draw(sLength, ptLength, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Width
		String sWidth = arSWidth[i];
		ptWidth -= vyV * dRowH;
		dpBOM.draw(sWidth, ptWidth, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Height
		String sHeight = arSHeight[i];
		ptHeight -= vyV * dRowH;
		dpBOM.draw(sHeight, ptHeight, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
		//Quantity
		String sQuantity = arSQuantity[i];
		ptQuantity -= vyV * dRowH;
		dpBOM.draw(sQuantity, ptQuantity, vxV, vyV, 0, 0);
		//Draw column
		if( i==0 ){
			plColumn.transformBy(vxV * dColumnW);
			dpBOM.draw(plColumn);
		}
	}
}














#End
#BeginThumbnail









#End
