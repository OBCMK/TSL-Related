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
* Revised: Anno Sportel 050614
* Change: First revision
*
* Revised: Anno Sportel 050811
* Change: Solved some bugs

* Revised: Anno Sportel 051031
* Change: Find extremeVertices of element in another way
*
* Revised: Anno Sportel 051031
* Change: Add element to _Map if only one element is selected, in order to remove the combination correct.
*
* Revised: Anno Sportel 051101
* Change: Remove combination if it is too long
*
*/

Unit (1,"mm");
double dEps = U(0.1);

double arDWidth[] = {U(1020), U(1250)};
PropDouble dWidth(0,arDWidth,T("Standard width"));
PropDouble dWSawCut(1, U(10), T("Width saw cut"));
PropDouble dMaxLength(2, U(8000), T("Maximum length"));

if (_bOnInsert) {
	PrEntity ssE("Select one or two elements", Element());
	
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();

	
		for( int i=0;i<arEnt.length();i++ ){
			ERoofPlane rfPln = (ERoofPlane)arEnt[i];
			if( rfPln.bIsValid() )continue;
		
			_Element.append( (Element)arEnt[i] );
		}
		if( _Element.length() > 2 ){
			reportWarning("\nMore than two elements selected.: "+ _Element.length());
			eraseInstance();
			return;
		}
	}
	
	showDialogOnce();
}

double dRound = U(250);
if(_Element.length() == 1){
	Element el = _Element[0];
	//Calculate length
	GenBeam arGBm[] = el.genBeam();
	double dMin;
	double dMax;
	int bMinMaxSet = FALSE;
	for(int j=0;j<arGBm.length();j++){
		GenBeam gBm = arGBm[j];
		Point3d arPt[] = gBm.realBody().allVertices();
		for(int k=0;k<arPt.length();k++){
			Point3d pt = arPt[k];
			double dDist = el.vecY().dotProduct(pt - el.ptOrg());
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
	}
	double dLength = dMax - dMin;
	dLength = int( dLength/dRound + 1) * dRound;
	String sLength;
	sLength.formatUnit(dLength,2,0);
	
	el.setInformation( el.information().token(0) + ";" + sLength );
	Display dp(200);
	dp.draw(_Element[0].profNetto(0), _kDrawFilled);
	
	assignToElementGroup(_Element[0]);
	if( _bOnInsert ){
		_Map.setEntity( "elemFirst", _Element[0] );
	}
}
else{
}

if(_Element.length() != 2) return;

assignToElementGroup(_Element[0]);

String sHSBInstall = _kPathHsbInstall;
String sDwgFullName = dwgFullName();
String sPath = sDwgFullName.left(sDwgFullName.length() - 4);
String sXmlFullName = sPath + "_Combined.xml";
Map mapFile;
int nMapFileRead = mapFile.readFromXmlFile(sXmlFullName);
if( !mapFile.hasInt("color") ){
	mapFile.setInt("color",1);
}
if( !mapFile.hasDouble("baseWidth") ){
	mapFile.setDouble("baseWidth", dWidth);
}

if( _bOnInsert ){
	_Map.setInt( "lastColorUsed", mapFile.getInt("color") );
	int nLastColorUsed = mapFile.getInt("color");
	mapFile.setInt("color", nLastColorUsed + 1);
	mapFile.setDouble("baseWidth", dWidth);
	_Map.setEntity( "elemFirst", _Element[0] );
	_Map.setEntity( "elemSecond", _Element[1] );
	return;
}

int nNrOfElMap=0;
int nColor;
if( _Map.hasInt("lastColorUsed") ){
	nColor = _Map.getInt("lastColorUsed") + 1;
	mapFile.setInt("color", nColor);
}

Display dp(nColor);

if( _Element[0].information().token(0) != "" && _Element[0].information().token(0).left(_Element[0].information().token(0).length()-3) != _Element[1].number() ){
	reportWarning("Element "+_Element[0].number()+" is allready combined with "+_Element[0].information().token(0));
	_Element[0].setInformation("");
	_Element[1].setInformation("");
	eraseInstance();
	return;
}
else if( _Element[1].information().token(0) != "" && _Element[1].information().token(0).left(_Element[1].information().token(0).length()-3) != _Element[0].number() ){
	reportWarning("Element "+_Element[1].number()+" is allready combined with "+_Element[1].information().token(0));
	_Element[0].setInformation("");
	_Element[1].setInformation("");
	eraseInstance();
	return;
}
else{
	dp.draw(_Element[0].profNetto(0), _kDrawFilled);
	dp.draw(_Element[1].profNetto(0), _kDrawFilled);
}
String sColor = nColor;
if( nColor < 10 ){
	sColor = "0" + nColor;
}

_Element[0].setInformation(_Element[1].number()+ sColor + "a;");
_Element[1].setInformation(_Element[0].number()+ sColor + "b;");

_Element[0].setInformation(_Element[0].information() + "8000");
_Element[1].setInformation(_Element[1].information() + "8000");

_Pt0 = _Element[0].ptOrg();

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
for(int e=0;e<_Element.length();e++){
	Element el = _Element[e];

	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();

	Map mapEl;
	mapEl.setString( "Number", el.number() );
	mapEl.setString( "Combined", el.information().token(0) );	
	
	Sheet arSh[] = el.sheet();
	if( arSh.length()==0 )return;
	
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
		mapFile = Map();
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
	
	for(int i=-5;i<6;i++){
		int nZone = i;
		if( el.zone(nZone).dH() == 0 )continue;
		
		PlaneProfile pProf = el.profBrutto(nZone);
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
	
	mapEl.setDouble( "DeltaL", dDeltaL );
	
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

	double dRealWidth = vx.dotProduct(ptBR - ptBL);
	if( dRealWidth - dWidth > U(1) ){
		String sFirstLast = "eerste";
		if( e==1 ){
			sFirstLast = "tweede";
		}
		_Element[0].setInformation("");
		_Element[1].setInformation("");
		reportWarning("Het als "+sFirstLast+" geselecteerde element is te breed.\nDit moet aangepast worden voordat het gecombineerd kan worden.");
		eraseInstance();
		return;
	}
	mapEl.setDouble( "Width", dWidth );
	mapEl.setDouble( "Real width", dRealWidth );
	mapEl.setDouble( "ptTL", dLTopL );
	mapEl.setDouble( "ptBL", dLBotL );
	mapEl.setDouble( "ptTR", dLTopR );
	mapEl.setDouble( "ptBR", dLBotR );
		
	mapFile.setMap(el.number(), mapEl);
	
	ElemText arElText[] = el.elemTexts();
	for(int t=0;t<arElText.length();t++){
		ElemText txt = arElText[t];
		
		dp.draw(txt.text(), txt.ptOrg(), el.vecX(), el.vecY(), 0,0,_kDevice);
	}
	
	dTL.append(dLTopL);
	dBL.append(dLBotL);
	dTR.append(dLTopR);
	dBR.append(dLBotR);
	
	arDLeft.append(dLTopL - dLBotL);
	arDRight.append(dLTopR - dLBotR);
	
}


Point3d ptTop1;
ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * (dTL[0] + arDRight[1]);ptTop1.vis(1);
double dDistTop1 = _Element[1].vecY().dotProduct( (_Element[1].ptOrg() + _Element[1].vecY() * dBR[1]) - (_Element[1].ptOrg() + _Element[1].vecY() * dBL[1]) );
if( dDistTop1> 0 && abs(dDistTop1) > U(0.01) ){
	ptTop1 = ptTop1 + _Element[1].vecY() *  dDistTop1;
}
ptTop1.vis(2);
double dTemp1 = _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * dTR[0]) - ptTop1);
if( _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * dTR[0]) - ptTop1) > 0 ){
	ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * dTR[0];
}
ptTop1.vis(3);
if( _Element[0].vecY().dotProduct((_Element[0].ptOrg() + _Element[0].vecY() * (dTR[0] + arDLeft[1])) - ptTop1) > 0){
	ptTop1 = _Element[0].ptOrg() + _Element[0].vecY() * (dTR[0] + arDLeft[1]);
}
ptTop1.vis(3);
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

double dOptiLength = dOptiLength1 + dWSawCut;
if( dOptiLength2 < dOptiLength1 ){
	dOptiLength = dOptiLength2 + dWSawCut;
}

if( dOptiLength > dMaxLength ){
	reportWarning("Deze combinatie is langer dan toegestaan is. ("+ "Maximale lengte = "+dMaxLength+")");
	_Element[0].setInformation("");
	_Element[1].setInformation("");
	eraseInstance();
	return;
}

dOptiLength = int( dOptiLength/dRound + 1) * dRound;
String sOptiLength;
sOptiLength.formatUnit(dOptiLength,2,0);

_Element[0].setInformation( _Element[0].information().token(0) + ";" + sOptiLength );
_Element[1].setInformation( _Element[1].information().token(0) + ";" + sOptiLength );

mapFile.writeToXmlFile(sXmlFullName);







#End
#BeginThumbnail








#End
