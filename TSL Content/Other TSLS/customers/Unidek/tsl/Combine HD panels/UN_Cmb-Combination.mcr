#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.05.2009  -  version 1.6





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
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
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 07.02.2008
* version 0.1: Pilot version
* date: 08.02.2008
* version 0.2: Create a link to the table
* date: 08.03.2008
* version 0.3: 	Calculate width based on zone 1
*				Subtract dEps from width when compared to optimzed width
* date: 19.03.2008
* version 0.4: 	Visualize combination
* date: 31.03.2008
* version 0.5: 	Small layout change
* date: 09.05.2008
* version 0.6: 	Make it part of one group
* date: 06.06.2008
* version 1.0: 	Calculate roof angle
* date: 23.06.2008
* version 1.1: 	Shape and valey/ridge angle added
* date: 30.06.2008
* version 1.2: 	Update after testing UN
* version 1.3: 	Add combinations in length
* date: 08.07.2008
* version 1.4: 	Visualize combinations
* date: 22.07.2008
* version 1.5: 	Update during test on location 21.7.2008
* date: 27.05.2009
* version 1.6: 	Round angles with a precision of 2, valley is 90-dRoofAngle
*
*/
//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Combination Type
String arSCombinationType[] = {T("Width"), T("Length")};
PropString sCombinationType(0, arSCombinationType, T("Combination Type"));
int nCombinationType = arSCombinationType.find(sCombinationType,0);

//Exclude these zones when the element is comared to other elements
int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

//Optimized width
double arDOptimizedWidth[] = {U(1020), U(1250), U(10000)};
PropDouble dOptimizedWidth(0, arDOptimizedWidth, T("Optimized width"));

//Gap between elements
PropDouble dGapBetweenElements(1, U(5), T("Gap between elements"));

//Maximum length of elements
PropDouble dMaxLength(2, U(8000), T("Maximum length"));

//Dimensionstyle
PropString sDimStyle(1, _DimStyles, T("Dimension style"));

PropDouble dDimOffset(3, U(200), T("Offset dimline"));

//Insert
if( _bOnInsert ){
	//Show dialog once
	showDialogOnce("|_Default|");

	//Select the element(s) to combine/optimize
	PrEntity ssE(T("Select one or two elements"), ElementRoof());
	
	//Get selected elements
	Element arEl[0];
	Group grpFloor = Group();
	if( ssE.go() ){
		arEl.append(ssE.elementSet());
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			Group grpElement = el.elementGroup();
			if( i==0 ){
				grpFloor = Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
			}
			else{
				if( grpFloor.name() != Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1)).name() ){
					reportWarning(T("\nElement ")+el.number()+T(" is not part of the same group as the other element!"));
					eraseInstance();
					return;
				}
			}
			//Check if this element is already part of a combination
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == "UN_Cmb-Combination" ){
					reportWarning(T("\nElement ")+el.number()+T(" is already part of a combination!"));
					eraseInstance();
					return;
				}
			}
		}
		
		if( arEl.length() > 2 ){
			reportWarning("\nMore than 2 elements selected!\nTSL will be erased!");
			eraseInstance();
			return;
		}
	}
	//Elements selected (1 or 2)
	_Element.append(arEl);
	
	//Link it to the table if the table is present
	//Name of table tsl
	String sTableTSLName = "UN_Cmb-CombinationManager";
	//Collect from empty group
	Entity ents[] = grpFloor.collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if( tsl.bIsValid() ){
			if( tsl.scriptName() == sTableTSLName ){
				_Map.setEntity("TableTSL", tsl);
			}
		}
	}
	
	_Pt0 = getPoint(T("Select a point to visualize the combination"));

	//End of insert
	return;
}

//Check if there are elements selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Add this tsl to the _Map of the table tsl and trigger the table tsl
if( _Map.hasEntity("TableTSL") ){
	Entity entTableTsl = _Map.getEntity("TableTSL");
	TslInst tableTsl = (TslInst)entTableTsl;
	if( tableTsl.bIsValid() ){
		//Get the map of the table tsl
		Map mapTableTsl = tableTsl.map();
		//Add this instance to the map
		mapTableTsl.setEntity(_ThisInst.handle(),_ThisInst);
		//Store the map to the table tsl again
		tableTsl.setMap(mapTableTsl);
		//Trigger the table tsl.
		tableTsl.transformBy(0 * _XW);
		_Map.removeAt("TableTSL", TRUE);
	}
}
Display dp(-1);
dp.dimStyle(sDimStyle);

//general data
String arSMinText[] = {"I", "U", "W", "M"};
String arSMinShape[] = {"|", "||", "\\", "/"};
String arSMaxText[] = {"I", "U", "W"};
String arSMaxShape[] = {"|", "||", "/"};

//Width and length of combined element
String sDescription;
double dWidth = 0;
double dLength = 0;
double dOptimizedLength = 0;
String sRoofAngle;
String sShape;
String sValleyAngle;
String sRidgeAngle;

//Used for length combinations
double dRound = U(250);
Point3d arPtTL[0];
Point3d arPtBL[0];
Point3d arPtTR[0];
Point3d arPtBR[0];
double dTL[0];
double dBL[0];
double dTR[0];
double dBR[0];
double arDLeft[0];
double arDRight[0];
int arNZone[] = {1, -1};

//Go over elements
for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];
	
	//Coordinate system
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	if( e == 0 ){
		//Assign this tsl to the elements
		assignToElementGroup(el, TRUE,0,'T');
	}
	else{
		assignToElementGroup(el, FALSE,0,'T');
	}
	
	//Add element to _Map
	String sElNumber = el.number();
	_Map.setEntity("Element "+(e+1), el);
	_Map.setString("Element "+(e+1), sElNumber);
	
	//Description
	sDescription = el.code();
	
	//Width and length
	//Collect alll vertices of the genBeams of the element
	GenBeam arGBm[] = el.genBeam();
	Sheet arSh[0];
	Point3d arPtEl[0];
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		Sheet sh = (Sheet)gBm;
		if( sh.bIsValid() )arSh.append(sh);
		
		if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
		arPtEl.append(gBm.realBody().allVertices());
	}
	//Order those points in the element X and element Y direction
	Line lnX(csEl.ptOrg(), csEl.vecX());
	Point3d arPtElX[] = lnX.orderPoints(arPtEl);
	if( arPtElX.length() < 2 )continue;
	Line lnY(csEl.ptOrg(), csEl.vecY());
	Point3d arPtElY[] = lnY.orderPoints(arPtEl);
	if( arPtElY.length() < 2 )continue;
	
	//Extreme points
	Point3d ptMaxX = arPtElX[arPtElX.length() - 1];
	Point3d ptMinX = arPtElX[0];
	Point3d ptMaxY = arPtElY[arPtElY.length() - 1];
	Point3d ptMinY = arPtElY[0];
	
	double dElWidth = abs(csEl.vecX().dotProduct(ptMaxX - ptMinX));
	double dElLength = abs(csEl.vecY().dotProduct(ptMaxY - ptMinY));
	
	//RoofAngle
	double dRoofAngle = _ZW.angleTo(csEl.vecZ(), csEl.vecX());
	String sThisRoofAngle;
	sThisRoofAngle.formatUnit(dRoofAngle, 2, 2);
	if( e>0 && sThisRoofAngle != sRoofAngle ){
		reportWarning("Different roof angles! Combination is not possible!");
		eraseInstance();
		return;
	}
	sRoofAngle = sThisRoofAngle;
	
	//Shape
	if( e == 0 ){
		//Collect alll vertices of the genBeams of the element
		GenBeam arGBm[] = el.genBeam();
		Point3d arPtEl[0];
		for( int i=0;i<arGBm.length();i++ ){
			GenBeam gBm = arGBm[i];
			if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
			arPtEl.append(gBm.realBody().allVertices());
		}
		
		Line lnY(csEl.ptOrg(), csEl.vecY());
		Point3d arPtElY[] = lnY.orderPoints(arPtEl);
		if( arPtElY.length() < 2 )continue;
		
		double dMinEl = csEl.vecY().dotProduct(arPtElY[0] - el.ptOrg());
		double dMaxEl = csEl.vecY().dotProduct(arPtElY[arPtElY.length() - 1] - el.ptOrg());

		//Determine shape
		//Shape: |--|, ||--|, |--/, ||--/, /--|, /--/, \--/
		//NOK-I
		//NOK-U
		//NOK-W
		//GOOT-I
		//GOOT-U
		//GOOT-W
		//GOOT-M
		double dMinText;
		double dMaxText;
		String sMinText;
		String sMaxText;
		int bMinTextSet = FALSE;
		int bMaxTextSet = FALSE;
		ElemText arElemText[] = el.elemTexts();
		for( int j=0;j<arElemText.length();j++ ){
			ElemText elemText = arElemText[j];
			String sText = elemText.text();
			Point3d ptText = elemText.ptOrg();
			
			double dDistText = el.vecY().dotProduct(ptText - el.ptOrg());
			
			String sDetail = sText.token(0, "_");
			if( sDetail == "GOOT" ){
				if( !bMinTextSet ){
					bMinTextSet = TRUE;
					dMinText = dDistText;
					sMinText = sText.token(1, "_");				
				}
				else{
					if( (dMinText - dDistText) > dEps ){
						dMinText = dDistText;
						sMinText = sText.token(1, "_");
					}				
				}
			}
			else if( sDetail == "NOK" ){
				if( !bMaxTextSet ){
					bMaxTextSet = TRUE;
					dMaxText = dDistText;
					sMaxText = sText.token(1, "_");
				}
				else{
					if( (dDistText - dMaxText) > dEps ){
						dMaxText = dDistText;
						sMaxText = sText.token(1, "_");
					}
				}
			}
		}
		if( (dMinEl - dMinText) < 0 ){
			sMinText = "I";
		}
		if( (dMaxEl - dMaxText) > 0 ){
			sMaxText = "I";
		}
		
		sShape = arSMinShape[ arSMinText.find(sMinText,0) ] + "--" + arSMaxShape[ arSMaxText.find(sMaxText,0) ];
		if( el.information().token(1) != "" ){
			sShape = "||--|";
			sMinText = "||";
			sMaxText = "|";
		}
	
		//RoofAngle
		double dRoofAngle = _ZW.angleTo(csEl.vecZ(), csEl.vecX());
		sRoofAngle.formatUnit(dRoofAngle, 2, 2);
	
		String arShapeRidgeValleyAngleMapping[] = {"I", "U"};
		double dValleyAngle = 90-dRoofAngle;
		sValleyAngle.formatUnit(dValleyAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMinText) != -1 ){
			sValleyAngle = "0";
		}
		
		double dRidgeAngle = dRoofAngle;
		sRidgeAngle.formatUnit(dRidgeAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMaxText) != -1 ){
			sRidgeAngle = "0";
		}
	}
	
	if( nCombinationType == 0 ){//Width
		//Length and width
		dWidth += dElWidth;
		if( dElLength > dLength ){
			dLength = dElLength;
			dOptimizedLength = dLength;
		}
	}
	else{//Length combination
		dWidth = dOptimizedWidth;
		sShape = "|--|";
		sValleyAngle = "0";
		sRidgeAngle = "0";
		
		if(_Element.length() == 1){
			//Calculate length
			dLength = dElLength;
			dOptimizedLength = int(dLength/dRound + 1) * dRound;
			if( abs( int(dLength/dRound)/(dLength/dRound) - 1 ) < dEps ){
				dOptimizedLength = int(dLength/dRound) * dRound;
			}
			dWidth = dOptimizedWidth;	
		}
		else{
			if(_Element.length() != 2) return;
			
			Point3d arPtSh[0];
			for(int i=0;i<arSh.length();i++){
				Sheet sh = arSh[i];
				if( arNZone.find(sh.myZoneIndex()) != -1 ){
					arPtSh.append(sh.realBody().allVertices());
				}
			}
			
			Plane pn(el.ptOrg(), vz);
			arPtSh = pn.projectPoints(arPtSh);
			
			Point3d arPtLeft[0];
			Point3d arPtRight[0];
			double dLeft;
			double dRight;
			int bLeftRightSet = FALSE;
			for(int i=0;i<arPtSh.length();i++){
				Point3d pt = arPtSh[i];
				double dDist = vx.dotProduct(pt - el.ptOrg());
				
				if( !bLeftRightSet ){
					bLeftRightSet = TRUE;
					dLeft = dDist;
					dRight = dDist;
					arPtLeft.append(pt);
					arPtRight.append(pt);
				}
				else{
					if( (dLeft - dDist) > dEps ){
						arPtLeft.setLength(0);
						arPtLeft.append(pt);
						dLeft = dDist;
					}
					if( abs(dLeft - dDist) < dEps ){
						arPtLeft.append(pt);
					}
					if( (dDist - dRight) > dEps ){
						arPtRight.setLength(0);
						arPtRight.append(pt);
						dRight = dDist;
					}
					if( abs(dDist - dRight) < dEps ){
						arPtRight.append(pt);
					}
				}
			}
				
			Point3d ptTL;
			Point3d ptBL;
			double dTopL;
			double dBotL;
			int bTopBotLSet = FALSE;
			for(int i=0;i<arPtLeft.length();i++){
				Point3d pt = arPtLeft[i];
				double dDist = vy.dotProduct( pt - el.ptOrg() );
				if( !bTopBotLSet ){
					bTopBotLSet = TRUE;
					dTopL = dDist;
					dBotL = dDist;
					ptTL = pt;
					ptBL = pt;
				}
				else{
					if( (dDist - dTopL) > dEps ){
						dTopL = dDist;
						ptTL = pt;
					}
					if( (dBotL - dDist) > dEps ){
						dBotL = dDist;
						ptBL = pt;
					}
				}
			}
			
			Point3d ptTR;
			Point3d ptBR;
			double dTopR;
			double dBotR;
			int bTopBotRSet = FALSE;
			for(int i=0;i<arPtRight.length();i++){
				Point3d pt = arPtRight[i];
				double dDist = vy.dotProduct( pt - el.ptOrg() );
				if( !bTopBotRSet ){
					bTopBotRSet = TRUE;
					dTopR = dDist;
					dBotR = dDist;
					ptTR = pt;
					ptBR = pt;
				}
				else{
					if( (dDist - dTopR) > dEps ){
						dTopR = dDist;
						ptTR = pt;
					}
					if( (dBotR - dDist) > dEps ){
						dBotR = dDist;
						ptBR = pt;
					}
				}
			}
			if( !bTopBotRSet || !bTopBotLSet ){
				reportWarning("\nInvalid sheet in "+el.number());
				return;
			}
			
			ptTL.vis(1);
			ptBL.vis(3);
			ptTR.vis(6);
			ptBR.vis(5);
			arPtTL.append(ptTL);
			arPtBL.append(ptBL);
			arPtTR.append(ptTR);
			arPtBR.append(ptBR);	
		
			double dLTopL = vy.dotProduct(ptTL - el.ptOrg());
			double dLTopR = vy.dotProduct(ptTR - el.ptOrg());
			double dLBotL = vy.dotProduct(ptBL - el.ptOrg());
			double dLBotR = vy.dotProduct(ptBR - el.ptOrg());
			
			double dLDeltaTopR;
			double dLDeltaBotR;
			double dLDeltaTopL;
			double dLDeltaBotL;
			
			//go over zone -5 to 3, skip 0
			for(int i=-5;i<4;i++){
				if( i == 0 )continue;//skip beams
				int nZone = i;
				if( el.zone(nZone).dH() == 0 )continue;
				
				PlaneProfile pProf = el.profBrutto(nZone);pProf.vis(i);
				PLine arPlPProf[] = pProf.allRings();
				
				Point3d arPt[0];
				for(int j=0;j<arPlPProf.length();j++){
					PLine pl = arPlPProf[j];
					pl.vis(j);
					
					arPt.append( pl.vertexPoints(FALSE) );
					
					for(int k=0;k<(arPt.length()-1);k++){
						Point3d ptThis = arPt[k];
						Point3d ptNext = arPt[k+1];
						
						Vector3d vLine = ptThis - ptNext;
						vLine.normalize();
						vLine.vis(ptNext,1+2*e);
						Vector3d vPerp = vz.crossProduct(vLine);
						vPerp.normalize();
						
						double dVpX = vx.dotProduct(vPerp);
						double dLineX = vx.dotProduct(vLine);
		
						if( abs(dVpX - 1) < U(0.001) ){
							//Vertical right
							double dDTR = vy.dotProduct( ptNext - el.ptOrg() );
							double dDBR = vy.dotProduct( ptThis - el.ptOrg() );
							if( (dDTR - dLTopR) > dEps ){
								dLTopR = dDTR;
							}
							if( (dLBotR - dDBR) > dEps ){
								dLBotR = dDBR;
							}
						}
						else if( abs(dVpX +1) < U(0.001) ){
							//Vertical left
							double dDTL = vy.dotProduct( ptThis - el.ptOrg() );
							double dDBL = vy.dotProduct( ptNext - el.ptOrg() );
							if( (dDTL - dLTopL) > dEps ){
								dLTopL = dDTL;
							}
							if( (dLBotL - dDBL) > dEps ){
								dLBotL = dDBL;
							}
						}
						else if( abs(dVpX) < U(0.001) ){
							if( vLine.isCodirectionalTo(vx) ){
								//Horizontal top
							}
							else{
								//Horizontal bottom
							}
						}
						else if( dVpX > 0 && dVpX < 1 ){
							//Right
							if( dLineX > 0 ){
								//Right top
								double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
								double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
								double dLDeltaTopRTemp = dDeltaY * (dWidth - dDeltaX) / dDeltaX;
								double dLTemp = dLDeltaTopRTemp + vy.dotProduct(ptNext - el.ptOrg());
								if( (dLTemp - dLTopL) > dEps ){
									dLTopL = dLTemp;
									dLDeltaTopR = dLDeltaTopRTemp;
								}
							}
							else{
								//Right bottom
								double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
								double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
								double dLDeltaBotRTemp = - dDeltaY * (dWidth - dDeltaX) / dDeltaX;
								double dLTemp = dLDeltaBotRTemp + vy.dotProduct(ptThis - el.ptOrg());
								if( (dLBotL - dLTemp) > dEps ){
									dLBotL = dLTemp;
									dLDeltaBotR = dLDeltaBotRTemp;
								}
							}
						}
						else if( dVpX < 0 && dVpX > -1 ){
							//Left
							if( dLineX > 0 ){
								//Left top
								double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
								double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
								double dLDeltaTopLTemp = dDeltaY * (dWidth - dDeltaX) / dDeltaX;
								double dLTemp = dLDeltaTopLTemp + vy.dotProduct(ptThis - el.ptOrg());
								if( (dLTemp - dLTopR) > dEps ){
									dLTopR = dLTemp;
									dLDeltaTopL = dLDeltaTopLTemp;
								}
							}
							else{
								//Left bottom
								double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
								double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
								double dLDeltaBotLTemp = - dDeltaY * (dWidth - dDeltaX) / dDeltaX;
								double dLTemp = dLDeltaBotLTemp + vy.dotProduct(ptNext - el.ptOrg());
								if( (dLBotR - dLTemp) > dEps ){
									dLBotR = dLTemp;
									dLDeltaBotL = dLDeltaBotLTemp;
								}
							}
						}
					}
				}
			}
			double dDeltaBot = dLDeltaBotL;
			if( dLDeltaBotR < dLDeltaBotL ){
				dDeltaBot = dLDeltaBotR;
			}
			double dDeltaTop = dLDeltaTopL;
			if( dLDeltaTopR > dLDeltaTopL ){
				dDeltaTop = dLDeltaTopR;
			}		
			double dDeltaL = dDeltaTop - dDeltaBot;
			
			//1 == Top
			//A == Left
			//2 == Bottom
			//B == Right
			Point3d pt1A = el.ptOrg() + vy * dLTopL;
			pt1A.vis(1);//topleft
			Point3d pt1B = el.ptOrg() + vx * dWidth + vy * dLTopR;	
			pt1B.vis(5);//topright
			Point3d pt2A = el.ptOrg() + vy * dLBotL;	
			pt2A.vis(3);//bottomleft
			Point3d pt2B = el.ptOrg() + vx * dWidth + vy * dLBotR;
			pt2B.vis(4);//bottomright
		
			if( (dElWidth - dOptimizedWidth) > U(1) ){
				String sFirstLast = "eerste";
				if( e==1 ){
					sFirstLast = "tweede";
				}
				reportWarning("Het als "+sFirstLast+" geselecteerde element is te breed.\nDit moet aangepast worden voordat het gecombineerd kan worden.");
				eraseInstance();
				return;
			}
						
			dTL.append(dLTopL);
			dBL.append(dLBotL);
			dTR.append(dLTopR);
			dBR.append(dLBotR);
			
			arDLeft.append(dLTopL - dLBotL);
			arDRight.append(dLTopR - dLBotR);
		}
	}
	
	//Visualize combination
	dp.elemZone(el, 5, 'Z');
	//Cross
	Plane pnElZ(csEl.ptOrg(), csEl.vecZ());
	Point3d ptBL = ptMinX + vy * vy.dotProduct(ptMinY - ptMinX);
	Point3d ptBR = ptMaxX + vy * vy.dotProduct(ptMinY - ptMaxX);
	Point3d ptTR = ptMaxX + vy * vy.dotProduct(ptMaxY - ptMaxX);
	Point3d ptTL = ptMinX + vy * vy.dotProduct(ptMaxY - ptMinX);
	Point3d ptCentre = .25 * (ptBL + ptBR + ptTR + ptTL);
	LineSeg lnSegBLtoTR(ptBL, ptTR);
	dp.draw(lnSegBLtoTR);
	LineSeg lnSegBRtoTL(ptBR, ptTL);
	dp.draw(lnSegBRtoTL);
	//Txt
	String sTxt = sElNumber;
	if( _Element.length() == 2 ){
		if( e==0 ){
			sTxt += "      -      "+_Element[1].number();
		}
		else{
			sTxt = _Element[0].number() + "      -      " + sTxt;
		}
	}
	dp.draw(sTxt, ptCentre, csEl.vecY(), -csEl.vecX(), 0, 0, _kDevice);
}
	
if( nCombinationType == 0 ){
	//Add gap when it is a combination
	if( _Element.length() == 2 ){
		dWidth += dGapBetweenElements;
	}
	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}
	CoordSys csEl = _Element[0].coordSys();
	Point3d ptOrgEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	CoordSys csDimTransform;
	Point3d ptVisualization = _Pt0;
	
	double dDimX = 0;
	double dDimY = 0;
	
	for( int i=0;i<_Element.length();i++ ){
		Element el = _Element[i];
		//Draw combination
		Display dpVisualization(-1);
		
		GenBeam arGBm0[] = el.genBeam();
		Point3d arPtEl[0];
		for( int i=0;i<arGBm0.length();i++ ){
			GenBeam gBm = arGBm0[i];
			Body bdGBm = gBm.realBody();
			arPtEl.append(bdGBm.allVertices());
		}
		Line lnX(ptOrgEl, vxEl);
		Line lnY(ptOrgEl, vyEl);
		Point3d arPtElX[] = lnX.orderPoints(arPtEl);
		Point3d arPtElY[] = lnY.orderPoints(arPtEl);
		Point3d ptBL = arPtElX[0] + vyEl * vyEl.dotProduct(arPtElY[0] - arPtElX[0]);
		Point3d ptTR = arPtElX[arPtElX.length() - 1] + vyEl * vyEl.dotProduct(arPtElY[arPtElY.length() - 1] - arPtElX[arPtElX.length() - 1]);
				
		CoordSys csTransform;
		csTransform.setToAlignCoordSys(
			ptBL, 
			vxEl, vyEl, vzEl, 
			ptVisualization, 
			_XW, _YW, _ZW
		);
		for( int i=0;i<arGBm0.length();i++ ){
			GenBeam gBm = arGBm0[i];
			Body bdGBm = gBm.realBody();
			bdGBm.transformBy(csTransform);
			dpVisualization.color(gBm.color());
			dpVisualization.elemZone(el, gBm.myZoneIndex(), 'Z');
			dpVisualization.draw(bdGBm);
		}
		
		ptVisualization += _XW * (vxEl.dotProduct(ptTR - ptBL) + dGapBetweenElements);
		
		dDimX += vxEl.dotProduct(ptTR - ptBL);
		double dy = vyEl.dotProduct(ptTR - ptBL);
		if( dy > dDimY ){
			dDimY = dy;
		}
		
		if( i==0 ){
			csDimTransform = csTransform;
		}
		else{
			dDimX += dGapBetweenElements;
		}
	}
	
	Point3d arPtDim[] = {ptOrgEl, ptOrgEl + vxEl * dDimX + vyEl * dDimY};
	DimLine dimLineVertical(ptOrgEl - vxEl * dDimOffset, vyEl, -vxEl);
	Dim dimVertical(dimLineVertical, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
	dimVertical.transformBy(csDimTransform);
	dp.draw(dimVertical);
	
	DimLine dimLineHorizontal(ptOrgEl - vyEl * dDimOffset, vxEl, vyEl);
	Dim dimHorizontal(dimLineHorizontal, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(TRUE);
	dimHorizontal.transformBy(csDimTransform);
	dp.draw(dimHorizontal);
}
else if( nCombinationType == 1 && _Element.length() > 1 ){
	//Origin point and vectors
	Point3d arPtOrg[0];
	arPtOrg.append(_Element[0].ptOrg());
	arPtOrg.append(_Element[1].ptOrg());
	Vector3d arVecX[0];
	arVecX.append(_Element[0].vecX());
	arVecX.append(_Element[1].vecX());
	Vector3d arVecY[0];
	arVecY.append(_Element[0].vecY());
	arVecY.append(_Element[1].vecY());
	Vector3d arVecZ[0];
	arVecZ.append(_Element[0].vecZ());
	arVecZ.append(_Element[1].vecZ());
	
	//Detal values
	double arDDeltaTop[0];
	arDDeltaTop.append(dTR[0] - dTL[0]);
	arDDeltaTop.append(dTR[1] - dTL[1]);
	double arDDeltaBottom[0];
	arDDeltaBottom.append(dBR[0] - dBL[0]);
	arDDeltaBottom.append(dBR[1] - dBL[1]);

	//Try the different options: 4 options
	Point3d arPtTop[4];
	Point3d arPtBottom[4];
	//used for transformation
	Point3d arPtOrgTop[4];
	Vector3d arVecXTop[4];
	Vector3d arVecYTop[4];
	Vector3d arVecZTop[4];
	Point3d arPtOrgBottom[4];
	Vector3d arVecXBottom[4];
	Vector3d arVecYBottom[4];
	Vector3d arVecZBottom[4];

	//-------------------------------- First attempt
	//Second element is rotated positioned on top of first element	
	//Point at top
	arPtTop[0] = arPtOrg[0] + arVecY[0] * (dTL[0] + arDRight[1]);
	if( arDDeltaTop[0] > arDDeltaTop[1] ){
		arPtTop[0] += arVecY[0] * (arDDeltaTop[0] - arDDeltaTop[1]);
	}
	if( arDDeltaBottom[1] > 0 ){
		arPtTop[0] += arVecY[0] * arDDeltaBottom[1];
	}
	
	//transfomation
	arPtOrgTop[0] = arPtTop[0] + arVecX[0] * dOptimizedWidth;
	if( arDDeltaBottom[1] < 0 ){
		arPtOrgTop[0] += arVecY[0] * arDDeltaBottom[1];
	}arPtOrgTop[0].vis(5);
	arVecXTop[0] = -_XW;
	arVecYTop[0] = -_YW;
	arVecZTop[0] = _ZW;
	//Point at bottom
	arPtBottom[0] = arPtOrg[0] + arVecY[0] * dBL[0];
	if( arDDeltaBottom[0] < 0 ){
		arPtBottom[0] += arVecY[0] * arDDeltaBottom[0];
	}
	//transfomation
	arPtOrgBottom[0] = arPtBottom[0];
	if( arDDeltaBottom[0] < 0 ){
		arPtOrgBottom[0] -= arVecY[0] * arDDeltaBottom[0];
	}
	arVecXBottom[0] = _XW;
	arVecYBottom[0] = _YW;
	arVecZBottom[0] = _ZW;
			
	//-------------------------------- Second attempt
	//Second element postitioned on top of first element
	//Point at top
	arPtTop[1] = arPtOrg[0] + arVecY[0] * (dTL[0] + arDLeft[1]);
	if( arDDeltaTop[0] > arDDeltaBottom[1] ){
		arPtTop[1] += arVecY[0] * (arDDeltaTop[0] - arDDeltaBottom[1]);
	}
	if( arDDeltaTop[1] > 0 ){
		arPtTop[1] += arVecY[0] * arDDeltaTop[1];
	}
	//transfomation
	arPtOrgTop[1] = arPtTop[1] - arVecY[0] * arDLeft[1];
	if( arDDeltaTop[1] > 0 ){
		arPtOrgTop[1] -= arVecY[0] * arDDeltaTop[1];
	}
	arVecXTop[1] = _XW;
	arVecYTop[1] = _YW;
	arVecZTop[1] = _ZW;
	//Point at bottom
	arPtBottom[1] = arPtBottom[0];
	//transfomation
	arPtOrgBottom[1] = arPtBottom[0];
	arVecXBottom[1] = arVecXBottom[0];
	arVecYBottom[1] = arVecYBottom[0];
	arVecZBottom[1] = arVecZBottom[0];
	
	//-------------------------------- Third attempt
	//Second element rotated below first element
	//Point at top
	arPtTop[2] = arPtOrg[0] + arVecY[0] * dTL[0];
	if( arDDeltaTop[0] > 0 ){
		arPtTop[2] += arVecY[0] * arDDeltaTop[0];
	}
	//transfomation
	arPtOrgTop[2] = arPtTop[2] - arVecY[0] * arDLeft[0];
	if( arDDeltaTop[0] > 0 ){
		arPtOrgTop[2] -= arVecY[0] * arDDeltaTop[0];
	}
	arVecXTop[2] = _XW;
	arVecYTop[2] = _YW;
	arVecZTop[2] = _ZW;
	//Point at bottom
	arPtBottom[2] = arPtOrg[0] + arVecY[0] * (dBL[0] - arDRight[1]);
	if( arDDeltaBottom[1] > arDDeltaBottom[0] ){
		arPtBottom[2] -= arVecY[0] * (arDDeltaBottom[1] - arDDeltaBottom[0]);
	}
	if( arDDeltaTop[1] < 0 ){
		arPtBottom[2] += arVecY[0] * arDDeltaTop[1];
	}
	//transfomation
	arPtOrgBottom[2] = arPtBottom[2] + arVecX[0] * dOptimizedWidth;
	if( arDDeltaTop[1] < 0 ){
		arPtOrgBottom[2] += arVecY[0] * arDDeltaTop[1];
	}
	arVecXBottom[2] = -_XW;
	arVecYBottom[2] = -_YW;
	arVecZBottom[2] = _ZW;
	
	//-------------------------------- Forth attempt
	//Second element below first element
	//Point at top
	arPtTop[3] = arPtTop[2];
	//transfomation
	arPtOrgTop[3] = arPtTop[2];
	arVecXTop[3] = arVecXTop[2];
	arVecYTop[3] = arVecYTop[2];
	arVecZTop[3] = arVecZTop[2];
	//Point at bottom
	arPtBottom[3] = arPtOrg[0] + arVecY[0] * (dBL[0] - arDLeft[1]);
	if( arDDeltaTop[1] > arDDeltaBottom[0] ){
		arPtBottom[3] -= arVecY[0] * (arDDeltaTop[1] - arDDeltaBottom[0]);
	}
	if( arDDeltaBottom[1] < 0 ){
		arPtBottom[3] += arVecY[0] * arDDeltaBottom[1];
	}
	//transfomation
	arPtOrgBottom[3] = arPtBottom[3] + arVecX[0] * dOptimizedWidth;
	if( arDDeltaBottom[1] < 0 ){
		arPtOrgBottom[3] -= arVecY[0] * arDDeltaBottom[1];
	}
	arVecXBottom[3] = _XW;
	arVecYBottom[3] = _YW;
	arVecZBottom[3] = _ZW;
	
	//Calculate optimized length
	int nOptimalizationIndex = 0;
	dOptimizedLength = abs(arVecY[0].dotProduct(arPtTop[0] - arPtBottom[0]));
	for( int i=1;i<arPtTop.length();i++ ){
		double dThisLength = abs(arVecY[0].dotProduct(arPtTop[i] - arPtBottom[i]));
		if( dThisLength < dOptimizedLength ){
			dOptimizedLength = dThisLength;
			nOptimalizationIndex = i;
		}
	}
	dOptimizedLength += dGapBetweenElements;
	if( dOptimizedLength > dMaxLength ){
		reportWarning("Deze combinatie is langer dan toegestaan is. ("+ "Maximale lengte = "+dMaxLength+")");
		eraseInstance();
		return;
	}
	
/*
	Point3d ptTop1;
	ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * (dTL[0] + arDRight[1]);ptTop1.vis(1);
	
	//Check if ptBR of 2nd element is above ptBL of 2nd element
	double dDistTop1 = _Element[1].vecY().dotProduct( (_Element[1].ptOrg() + _Element[1].vecY() * dBR[1]) - (_Element[1].ptOrg() + _Element[1].vecY() * dBL[1]) );
	if( dDistTop1> 0 && abs(dDistTop1) > U(0.01) ){
		ptTop1 = ptTop1 + _Element[1].vecY() *  dDistTop1;
	}
	ptTop1.vis(2);
	
	//Check if ptTR is above combination
	if( _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * dTR[0]) - ptTop1) > 0 ){
		ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * dTR[0];
	}
	ptTop1.vis(3);
	
//	if( _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * (dTR[0] + arDLeft[1])) - ptTop1) > 0){
//		ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * (dTR[0] + arDLeft[1]);
//	}
//	ptTop1.vis(3);
	
		
	Point3d ptBottom1;
	ptBottom1 = _Element[0].ptOrg() + _Element[0].vecY() * dBL[0];
	ptBottom1.vis(2);
	if( dBR[0] < dBL[0]){
		ptBottom1 = _Element[0].ptOrg() + _Element[0].vecY() * dBR[0];
	}
	//double dTemp2 = _Element[0].vecY().dotProduct( (_Element[0].ptOrg() + _Element[0].vecY() * ( dTL[0] + arDRight[1] - arDLeft[1] )) - ptBottom1 );
	//if( _Element[0].vecY().dotProduct( (_Element[0].ptOrg() + _Element[0].vecY() * ( dTL[0] + arDRight[1] - arDLeft[1] )) - ptBottom1 ) < 0 ){
	//	ptBottom1 = _Element[0].ptOrg() + _Element[0].vecY() * ( dTL[0] + arDRight[1] - arDLeft[1] );
	//}
	
	double dOptiLength1 = _Element[0].vecY().dotProduct(ptTop1 - ptBottom1);
	
	
	Point3d ptTop2;
	ptTop2 = _Element[0].ptOrg() + _Element[0].vecY() * dTL[0];ptTop2.vis(1);
	if( dTR[0] > dTL[0] ){
		ptTop2 = _Element[0].ptOrg() + _Element[0].vecY() * dTR[0];
	}
	Point3d ptTmp = _Element[0].ptOrg() + _Element[0].vecY() * ( dBL[0] + arDLeft[1] - arDRight[1] );ptTmp.vis();
	if( _Element[0].vecY().dotProduct( (_Element[0].ptOrg() + _Element[0].vecY() * ( dBL[0] + arDLeft[1] - arDRight[1] )) - ptTop2 ) > 0 ){
		ptTop2 = _Element[0].ptOrg() + _Element[0].vecY() * ( dBL[0] + arDLeft[1] - arDRight[1] );
	}
	ptTop2.vis(1);
	
	Point3d ptBottom2;
	ptBottom2 = _Element[0].ptOrg() + _Element[0].vecY() * (dBL[0] - arDRight[1]);ptBottom2.vis(6);
	double dDistBottom2 = _Element[1].vecY().dotProduct( (_Element[1].ptOrg() + _Element[1].vecY() * dTL[1]) - (_Element[1].ptOrg() + _Element[1].vecY() * dTR[1]) );
	if( dDistBottom2 > 0 ){
		ptBottom2 = ptBottom2 - _Element[1].vecY() *  dDistBottom2;
	}
	ptBottom2.vis(4);
	if( _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * dBR[0]) - ptBottom2) < 0 ){
		ptBottom2 = _Element[0].ptOrg() + _Element[0].vecY() * dBR[0];
	}
	ptBottom2.vis(5);
	double dOptiLength2 = _Element[0].vecY().dotProduct(ptTop2 - ptBottom2);
	
	dOptimizedLength = dOptiLength1 + dGapBetweenElements;
	if( dOptiLength2 < dOptiLength1 ){
		dOptimizedLength = dOptiLength2 + dGapBetweenElements;
	}
	
	if( dOptimizedLength > dMaxLength ){
		reportWarning("Deze combinatie is langer dan toegestaan is. ("+ "Maximale lengte = "+dMaxLength+")");
		eraseInstance();
		return;
	}
*/	
	dLength = dOptimizedLength;
	dOptimizedLength = int( dOptimizedLength/dRound + 1) * dRound;
	if( abs( int(dOptimizedLength/dRound)/(dOptimizedLength/dRound) - 1 ) < dEps ){
		dOptimizedLength = int( dOptimizedLength/dRound ) * dRound;
	}	
	String sOptiLength;
	sOptiLength.formatUnit(dOptimizedLength,2,0);
	
	//Draw combination
	Display dpVisualization(-1);
	CoordSys csTransform;
	csTransform.setToAlignCoordSys(
		arPtOrg[0], 
		arVecX[0], arVecY[0], arVecZ[0], 
		_Pt0 + _XW * arVecX[0].dotProduct(arPtOrgBottom[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * arVecY[0].dotProduct(arPtOrgBottom[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]), 
		arVecXBottom[nOptimalizationIndex], arVecYBottom[nOptimalizationIndex], arVecZBottom[nOptimalizationIndex]
	);
	GenBeam arGBm0[] = _Element[0].genBeam();
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(_Element[0], gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
	Point3d arPtDimVertical[] = {arPtBottom[nOptimalizationIndex], (arPtTop[nOptimalizationIndex] + arVecY[0] * dGapBetweenElements)};
	DimLine dimLineVertical(arPtBottom[nOptimalizationIndex] - arVecX[0] * dDimOffset, arVecY[0], -arVecX[0]);
	Dim dimVertical(dimLineVertical, arPtDimVertical, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
	dimVertical.transformBy(csTransform);
	dp.draw(dimVertical);
	
	Point3d arPtDimHorizontal[] = {arPtBottom[nOptimalizationIndex], arPtBottom[nOptimalizationIndex] + arVecX[0] * dOptimizedWidth};
	DimLine dimLineHorizontal(arPtBottom[nOptimalizationIndex] - arVecY[0] * dDimOffset, arVecX[0], arVecY[0]);
	Dim dimHorizontal(dimLineHorizontal, arPtDimHorizontal, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(TRUE);
	dimHorizontal.transformBy(csTransform);
	dp.draw(dimHorizontal);
	
	Point3d p = _Pt0 + _XW * arVecX[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * (arVecY[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]) + dGapBetweenElements);p.vis(1);
	csTransform.setToAlignCoordSys(
		arPtOrg[1], 
		arVecX[1], arVecY[1], arVecZ[1], 
		_Pt0 + _XW * arVecX[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * (arVecY[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]) + dGapBetweenElements), 
		arVecXTop[nOptimalizationIndex], arVecYTop[nOptimalizationIndex], arVecZTop[nOptimalizationIndex]
	);
//	csTransform.setToAlignCoordSys(_Element[1].ptOrg(), _Element[0].vecX(), _Element[0].vecY(), _Element[0].vecZ(), ptVisualizationTop1 + _XW * dOptimizedWidth + _YW * dGapBetweenElements, -_XW, -_YW, _ZW);
	GenBeam arGBm1[] = _Element[1].genBeam();
	for( int i=0;i<arGBm1.length();i++ ){
		GenBeam gBm = arGBm1[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(_Element[1], gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
}
else if( nCombinationType == 1 && _Element.length() == 1 ){
	CoordSys csEl = _Element[0].coordSys();
	Point3d ptOrgEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	//Draw combination
	Display dpVisualization(-1);
	
	GenBeam arGBm0[] = _Element[0].genBeam();
	Point3d arPtEl[0];
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		arPtEl.append(bdGBm.allVertices());
	}
	Line lnX(ptOrgEl, vxEl);
	Line lnY(ptOrgEl, vyEl);
	Point3d arPtElX[] = lnX.orderPoints(arPtEl);
	Point3d arPtElY[] = lnY.orderPoints(arPtEl);
	Point3d ptBL = arPtElX[0] + vyEl * vyEl.dotProduct(arPtElY[0] - arPtElX[0]);
	Point3d ptTR = arPtElX[arPtElX.length() - 1] + vyEl * vyEl.dotProduct(arPtElY[arPtElY.length() - 1] - arPtElX[arPtElX.length() - 1]);
	
	CoordSys csTransform;
	csTransform.setToAlignCoordSys(
		ptBL, 
		vxEl, vyEl, vzEl, 
		_Pt0, 
		_XW, _YW, _ZW
	);
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(_Element[0], gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
	
	Point3d arPtDim[] = {ptBL, ptTR};
	DimLine dimLineVertical(ptBL - vxEl * dDimOffset, vyEl, -vxEl);
	Dim dimVertical(dimLineVertical, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
	dimVertical.transformBy(csTransform);
	dp.draw(dimVertical);
	
	DimLine dimLineHorizontal(ptBL - vyEl * dDimOffset, vxEl, vyEl);
	Dim dimHorizontal(dimLineHorizontal, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(TRUE);
	dimHorizontal.transformBy(csTransform);
	dp.draw(dimHorizontal);
}

//Check if it is a valid width
if( (dWidth - dEps) > dOptimizedWidth ){
	reportWarning(T("Total width of selected element(s) ("+dWidth+") is over the optimized width! This must be changed."));
	eraseInstance();
	return;
}

_Map.setString("Description", sDescription);
_Map.setString("Combination type", sCombinationType);
_Map.setDouble("Width", dWidth);
_Map.setDouble("Optimized width", dOptimizedWidth);
_Map.setDouble("Length", dLength);
_Map.setDouble("Optimized length", dOptimizedLength);
_Map.setString("EdgeDetail", sShape);
_Map.setString("RoofAngle", sRoofAngle);
_Map.setString("ValleyAngle", sValleyAngle);
_Map.setString("RidgeAngle", sRidgeAngle);








#End
#BeginThumbnail






#End
