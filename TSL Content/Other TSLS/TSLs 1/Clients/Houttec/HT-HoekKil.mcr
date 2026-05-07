#Version 7
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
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
* Revised: Anno Sportel
* Change:  First revision
*
* Revised: Anno Sportel 070619 (v1.2)
* Change:  Update allowed distance for a T-Connection
*
*/


double dEps = U(.1,"mm");

//Properties
PropDouble dOverlap(0,U(300),T("Overlap"));
PropDouble dGap(1,U(15),T("Gap"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

//HoekKeperData
CoordSys arCSLineHK[0];

Beam arBmHK[0];
int arNIndexLineHK[0];
Element arElHK[0];

Point3d arPtMinXMinYHK[0];
Point3d arPtMinXMaxYHK[0];
Point3d arPtMaxXMinYHK[0];
Point3d arPtMaxXMaxYHK[0];
Point3d arPtMinYMinXHK[0];
Point3d arPtMinYMaxXHK[0];
Point3d arPtMaxYMinXHK[0];
Point3d arPtMaxYMaxXHK[0];

//KilKeperData
CoordSys arCSLineOKR[0];

Beam arBmOKR[0];
int arNIndexLineOKR[0];
Element arElOKR[0];

//Point3d arPtMinXMinYOKR[0];
//Point3d arPtMinXMaxYOKR[0];
//Point3d arPtMaxXMinYOKR[0];
//Point3d arPtMaxXMaxYOKR[0];
//Point3d arPtMinYMinXOKR[0];
//Point3d arPtMinYMaxXOKR[0];
//Point3d arPtMaxYMinXOKR[0];
//Point3d arPtMaxYMaxXOKR[0];

int arNBmTypeToExclude[] = {
	_kDakCenterJoist,
	_kDakBackEdge,
	_kDakFrontEdge
};
String arSBmCodeToExclude[] = {
	"OSB",
	"KLOS"
};
String arSHsbId[] = {
	"4110"
};


for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	ElementRoof el = (ElementRoof)_Element[e];
	if( !el.bIsValid() )continue;

	Point3d ptElBack = el.ptOrg() - el.vecZ() * el.zone(0).dH();

	//calculate and store surroundings of element.
	double dMinX;
	double dMaxX;
	int bMinMaxXSet = FALSE;
	Point3d arPtMinX[0];
	Point3d arPtMaxX[0];
	double dMinY;
	double dMaxY;
	int bMinMaxYSet = FALSE;
	Point3d arPtMinY[0];
	Point3d arPtMaxY[0];
	Beam arBm[] = el.beam();
	
	if( arBm.length() == 0 ) return;
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arSHsbId.find(bm.hsbId()) != -1 ){
			bm.setBeamCode("KLOS");
			continue;
		}
		if( arNBmTypeToExclude.find(bm.type()) != -1  )continue;
		if( arSBmCodeToExclude.find(bm.beamCode()) != -1  )continue;

		Point3d arPtBm[] = bm.realBody().allVertices();
		for( int j=0;j<arPtBm.length();j++ ){
			Point3d pt = arPtBm[j];
			
			//Only points in same plane 
			if( abs(el.vecZ().dotProduct( ptElBack - pt )) > dEps )continue;
			
			double dDistX = el.vecX().dotProduct(pt - el.ptOrg());
			if( !bMinMaxXSet ){
				dMinX = dDistX;
				dMaxX = dDistX;
				arPtMinX.append(pt);
				arPtMaxX.append(pt);
				bMinMaxXSet = TRUE;
			}
			else{
				if( (dMinX - dDistX) > dEps ){
					arPtMinX.setLength(0);
					arPtMinX.append(pt);
					dMinX = dDistX;
				}
				if( abs(dDistX - dMinX) < dEps ){
					arPtMinX.append(pt);
				}
				
				if( (dDistX - dMaxX) > dEps ){
					arPtMaxX.setLength(0);
					arPtMaxX.append(pt);
					dMaxX = dDistX;
				}
				if( abs(dDistX - dMaxX) < dEps ){
					arPtMaxX.append(pt);
				}
			}
			
			double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
			if( !bMinMaxYSet ){
				dMinY = dDistY;
				dMaxY = dDistY;
				arPtMinY.append(pt);
				arPtMaxY.append(pt);
				bMinMaxYSet = TRUE;
			}
			else{
				if( (dMinY - dDistX) > dEps ){
					arPtMinY.setLength(0);
					arPtMinY.append(pt);
					dMinY = dDistY;
				}
				if( abs(dDistY - dMinY) < dEps ){
					arPtMinY.append(pt);
				}
				
				if( (dDistY - dMaxY) > dEps ){
					arPtMaxY.setLength(0);
					arPtMaxY.append(pt);
					dMaxY = dDistY;
				}
				if( abs(dDistY - dMaxY) < dEps ){
					arPtMaxY.append(pt);
				}
			}
		}
		
		
	}
	Line lnY(el.ptOrg(), el.vecY());
	
	arPtMinX = lnY.orderPoints(arPtMinX);
	if(arPtMinX.length() == 0 ){
		continue;
		//reportWarning("Element: "+el.number()+el.code()+"\nNo points found!");
		//return;
	}
	Point3d ptMinXMinY = arPtMinX[0];
	Point3d ptMinXMaxY = arPtMinX[arPtMinX.length() - 1];
	
	arPtMaxX = lnY.orderPoints(arPtMaxX);
	if(arPtMaxX.length() == 0 ){
		continue;
		//reportWarning("Element: "+el.number()+el.code()+"\nNo points found!");
		//return;
	}
	Point3d ptMaxXMinY = arPtMaxX[0];
	Point3d ptMaxXMaxY = arPtMaxX[arPtMaxX.length() - 1];

	Line lnX(el.ptOrg(), el.vecX());
	
	arPtMinY = lnX.orderPoints(arPtMinY);
	if(arPtMinY.length() == 0 ){
		continue;
		//reportWarning("Element: "+el.number()+el.code()+"\nNo points found!");
		//return;
	}
	Point3d ptMinYMinX = arPtMinY[0];
	Point3d ptMinYMaxX = arPtMinY[arPtMinY.length() - 1];
	
	arPtMaxY = lnX.orderPoints(arPtMaxY);
	if(arPtMaxY.length() == 0 ){
		continue;
		//reportWarning("Element: "+el.number()+el.code()+"\nNo points found!");
		//return;
	}
	Point3d ptMaxYMinX = arPtMaxY[0];
	Point3d ptMaxYMaxX = arPtMaxY[arPtMaxY.length() - 1];
	//Surroundings of element are set and stored.

	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( bm.beamCode() == "HR" ){
			//Hoekkeper			
			
			int nIndexLineHK = -1;
			
			for( int j=0;j<arCSLineHK.length();j++ ){
				//Coorsys of line
				CoordSys csLn = arCSLineHK[j];
				
				if( !csLn.vecZ().isCodirectionalTo(el.vecZ()) )continue;
				
				//Find the line where to beam is on, or create a line if it is not found.
				if( csLn.vecX().isParallelTo(bm.vecX()) ){
					//Line has same direction
					if( (abs(csLn.vecZ().dotProduct(bm.ptCen() - csLn.ptOrg())) < dEps) && (abs(csLn.vecY().dotProduct(bm.ptCen() - csLn.ptOrg())) < dEps) ){
						//Line found
						nIndexLineHK = j;
						break;						
					}
				}
			}
			if( nIndexLineHK == -1 ){
				nIndexLineHK = arCSLineHK.length();
				Vector3d vBmX = bm.vecX();
				if( vBmX.dotProduct(el.vecY()) < 0 ){
					vBmX = -vBmX;
				}
				arCSLineHK.append(CoordSys(bm.ptCen(), vBmX, el.vecZ().crossProduct(vBmX), el.vecZ()));
			}
			
			arBmHK.append(bm);
			arNIndexLineHK.append(nIndexLineHK);
			arElHK.append(el);
			arPtMinXMinYHK.append(ptMinXMinY);
			arPtMinXMaxYHK.append(ptMinXMaxY);
			arPtMaxXMinYHK.append(ptMaxXMinY);
			arPtMaxXMaxYHK.append(ptMaxXMaxY);
			arPtMinYMinXHK.append(ptMinYMinX);
			arPtMinYMaxXHK.append(ptMinYMaxX);
			arPtMaxYMinXHK.append(ptMaxYMinX);
			arPtMaxYMaxXHK.append(ptMaxYMaxX);
			//bm.setColor( nIndexLineHK );
		}
		
		if( bm.beamCode() == "OKR" ){
			//Kilkeper			
			
			int nIndexLineOKR = -1;
			
			for( int j=0;j<arCSLineOKR.length();j++ ){
				//Coorsys of line
				CoordSys csLn = arCSLineOKR[j];
				
				if( !csLn.vecZ().isCodirectionalTo(el.vecZ()) )continue;
				
				//Find the line where to beam is on, or create a line if it is not found.
				if( csLn.vecX().isParallelTo(bm.vecX()) ){
					//Line has same direction
					if( (abs(csLn.vecZ().dotProduct(bm.ptCen() - csLn.ptOrg())) < dEps) && (abs(csLn.vecY().dotProduct(bm.ptCen() - csLn.ptOrg())) < dEps) ){
						//Line found
						nIndexLineOKR = j;
						break;						
					}
				}
			}
			if( nIndexLineOKR == -1 ){
				nIndexLineOKR = arCSLineOKR.length();
				Vector3d vBmX = bm.vecX();
				if( vBmX.dotProduct(el.vecY()) < 0 ){
					vBmX = -vBmX;
				}
				arCSLineOKR.append(CoordSys(bm.ptCen(), vBmX, el.vecZ().crossProduct(vBmX), el.vecZ()));
			}
			
			arBmOKR.append(bm);
			arNIndexLineOKR.append(nIndexLineOKR);
			arElOKR.append(el);
		}
	}	
}	

//Sort HK beams on height
Beam bmSort;
int nSort;
Element elSort;
Point3d ptSort;
for(int s1=1;s1<arBmHK.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( _ZW.dotProduct(arBmHK[s2].ptCen() - arBmHK[s11].ptCen()) > dEps ){
			bmSort = arBmHK[s2];					arBmHK[s2] = arBmHK[s11];							arBmHK[s11] = bmSort;
			nSort = arNIndexLineHK[s2];				arNIndexLineHK[s2] = arNIndexLineHK[s11];			arNIndexLineHK[s11] = nSort;
			elSort = arElHK[s2];						arElHK[s2] = arElHK[s11];								arElHK[s11] = elSort;
			ptSort = arPtMinXMinYHK[s2];				arPtMinXMinYHK[s2] = arPtMinXMinYHK[s11];			arPtMinXMinYHK[s11] = ptSort;
			ptSort = arPtMinXMaxYHK[s2];			arPtMinXMaxYHK[s2] = arPtMinXMaxYHK[s11];			arPtMinXMaxYHK[s11] = ptSort;
			ptSort = arPtMaxXMinYHK[s2];			arPtMaxXMinYHK[s2] = arPtMaxXMinYHK[s11];			arPtMaxXMinYHK[s11] = ptSort;
			ptSort = arPtMaxXMaxYHK[s2];			arPtMaxXMaxYHK[s2] = arPtMaxXMaxYHK[s11];			arPtMaxXMaxYHK[s11] = ptSort;
			ptSort = arPtMinYMinXHK[s2];				arPtMinYMinXHK[s2] = arPtMinYMinXHK[s11];			arPtMinYMinXHK[s11] = ptSort;
			ptSort = arPtMinYMaxXHK[s2];			arPtMinYMaxXHK[s2] = arPtMinYMaxXHK[s11];			arPtMinYMaxXHK[s11] = ptSort;
			ptSort = arPtMaxYMinXHK[s2];			arPtMaxYMinXHK[s2] = arPtMaxYMinXHK[s11];			arPtMaxYMinXHK[s11] = ptSort;
			ptSort = arPtMaxYMaxXHK[s2];			arPtMaxYMaxXHK[s2] = arPtMaxYMaxXHK[s11];			arPtMaxYMaxXHK[s11] = ptSort;

			s11=s2;
		}
	}
}
//Sort HK beams on index
for(int s1=1;s1<arBmHK.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arNIndexLineHK[s11] < arNIndexLineHK[s2] ){
			bmSort = arBmHK[s2];					arBmHK[s2] = arBmHK[s11];							arBmHK[s11] = bmSort;
			nSort = arNIndexLineHK[s2];				arNIndexLineHK[s2] = arNIndexLineHK[s11];			arNIndexLineHK[s11] = nSort;
			elSort = arElHK[s2];						arElHK[s2] = arElHK[s11];								arElHK[s11] = elSort;
			ptSort = arPtMinXMinYHK[s2];				arPtMinXMinYHK[s2] = arPtMinXMinYHK[s11];			arPtMinXMinYHK[s11] = ptSort;
			ptSort = arPtMinXMaxYHK[s2];			arPtMinXMaxYHK[s2] = arPtMinXMaxYHK[s11];			arPtMinXMaxYHK[s11] = ptSort;
			ptSort = arPtMaxXMinYHK[s2];			arPtMaxXMinYHK[s2] = arPtMaxXMinYHK[s11];			arPtMaxXMinYHK[s11] = ptSort;
			ptSort = arPtMaxXMaxYHK[s2];			arPtMaxXMaxYHK[s2] = arPtMaxXMaxYHK[s11];			arPtMaxXMaxYHK[s11] = ptSort;
			ptSort = arPtMinYMinXHK[s2];				arPtMinYMinXHK[s2] = arPtMinYMinXHK[s11];			arPtMinYMinXHK[s11] = ptSort;
			ptSort = arPtMinYMaxXHK[s2];			arPtMinYMaxXHK[s2] = arPtMinYMaxXHK[s11];			arPtMinYMaxXHK[s11] = ptSort;
			ptSort = arPtMaxYMinXHK[s2];			arPtMaxYMinXHK[s2] = arPtMaxYMinXHK[s11];			arPtMaxYMinXHK[s11] = ptSort;
			ptSort = arPtMaxYMaxXHK[s2];			arPtMaxYMaxXHK[s2] = arPtMaxYMaxXHK[s11];			arPtMaxYMaxXHK[s11] = ptSort;

			s11=s2;
		}
	}
}

//Sort OKR beams on height
for(int s1=1;s1<arBmOKR.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( _ZW.dotProduct(arBmOKR[s2].ptCen() - arBmOKR[s11].ptCen()) > dEps ){
			bmSort = arBmOKR[s2];					arBmOKR[s2] = arBmOKR[s11];							arBmOKR[s11] = bmSort;
			nSort = arNIndexLineOKR[s2];				arNIndexLineOKR[s2] = arNIndexLineOKR[s11];				arNIndexLineOKR[s11] = nSort;
			elSort = arElOKR[s2];						arElOKR[s2] = arElOKR[s11];								arElOKR[s11] = elSort;

			s11=s2;
		}
	}
}
//Sort OKR beams on index
for(int s1=1;s1<arBmOKR.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arNIndexLineOKR[s11] < arNIndexLineOKR[s2] ){
			bmSort = arBmOKR[s2];					arBmOKR[s2] = arBmOKR[s11];							arBmOKR[s11] = bmSort;
			nSort = arNIndexLineOKR[s2];				arNIndexLineOKR[s2] = arNIndexLineOKR[s11];				arNIndexLineOKR[s11] = nSort;
			elSort = arElOKR[s2];						arElOKR[s2] = arElOKR[s11];								arElOKR[s11] = elSort;

			s11=s2;
		}
	}
}


Display dp(-1);

int nIndexLineHKPrev = -1;
for( int i=0;i<arBmHK.length();i++ ){
	//Beam to adjust
	Beam bm = arBmHK[i];
	//Line index
	int nIndexLineHK = arNIndexLineHK[i];
	//Element
	Element elHK = arElHK[i];
	//ptMinXMaxY
	Point3d ptMinXMaxY = arPtMinXMaxYHK[i];
	//ptMaxXMaxY
	Point3d ptMaxXMaxY = arPtMaxXMaxYHK[i];
	//ptMinYMaxX
	Point3d ptMaxYMinX = arPtMaxYMinXHK[i];
	//ptMaxYMaxX
	Point3d ptMaxYMaxX = arPtMaxYMaxXHK[i];
	
	//Check bottom
	int bCutOnBottom = TRUE;
	if( nIndexLineHK != nIndexLineHKPrev ){
		//New line
		bCutOnBottom = FALSE;
	}
	
	//Check top
	int bStretchOnTop = TRUE;
	if( i==(arBmHK.length()-1) ){
		//Last beam
		bStretchOnTop = FALSE;
	}
	else if( nIndexLineHK != arNIndexLineHK[i+1] ){
		//End of line
		bStretchOnTop = FALSE;
	}
	
	//CoordSys of line
	CoordSys csLine = arCSLineHK[nIndexLineHK];
	
	//Bottom
	Point3d ptBottom = ptMinXMaxY;
	if( elHK.vecX().dotProduct(csLine.vecX()) < 0 ){
		ptBottom = ptMaxXMaxY;
	}
	
	//Top
	Point3d ptTop = ptMaxYMinX;
	if( bStretchOnTop ){
		ptTop = arPtMinXMaxYHK[i+1];
		if( elHK.vecX().dotProduct(csLine.vecX()) < 0 ){
			ptTop = arPtMaxXMaxYHK[i+1];
		}
	}
	else{
		if( elHK.vecX().dotProduct(csLine.vecX()) < 0 ){
			ptTop = ptMaxYMaxX;
		}
	}
	
	//Cut bottom
	if( bCutOnBottom ){
		//Place a cut at the bottom.
		Cut cut(ptBottom + csLine.vecX() * dOverlap, -csLine.vecX());
		bm.addToolStatic(cut,2);
	}
	else{
		//Make it only perpendicular
		Cut cut(ptBottom, -csLine.vecX());
		bm.addToolStatic(cut,2);
	}
	
	//Top
	if( bStretchOnTop ){
		//Stretch it at the top
		Cut cut(ptTop + csLine.vecX() * (dOverlap - dGap), csLine.vecX());
		bm.addToolStatic(cut,2);
	}
	else{
		//Make it only perpendicular
		Cut cut(ptTop, csLine.vecX());
		bm.addToolStatic(cut,2);
	}	
		
	//Store previous line index
	nIndexLineHKPrev = nIndexLineHK;
}

String arSBmCodeHK[] = {
	"HK",
	"HK2"
};

//KilKeper
int nIndexLineOKRPrev = -1;
for( int i=0;i<arBmOKR.length();i++ ){
	//Beam to adjust
	Beam bm = arBmOKR[i];
	//Line index
	int nIndexLineOKR = arNIndexLineOKR[i];
	//Element
	Element elOKR = arElOKR[i];
	
	//Check bottom
	int bCutOnBottom = TRUE;
	if( nIndexLineOKR != nIndexLineOKRPrev ){
		//New line
		bCutOnBottom = FALSE;
	}
	
	//Check top
	int bStretchOnTop = TRUE;
	if( i==(arBmOKR.length()-1) ){
		//Last beam
		bStretchOnTop = FALSE;
	}
	else if( nIndexLineOKR != arNIndexLineOKR[i+1] ){
		//End of line
		bStretchOnTop = FALSE;
	}
	
	//CoordSys of line
	CoordSys csLine = arCSLineOKR[nIndexLineOKR];
	
	Point3d arPtBm[] = bm.realBody().allVertices();
	arPtBm = Line(csLine.ptOrg(), csLine.vecY()).orderPoints(arPtBm);
	
	if(arPtBm.length() < 2 ){
		reportWarning(T("\nNot enough points found!"));
		return;
	}
	
	Beam arBmHK[0];
	Beam arBmBKR[0];
	Beam arBm[] = elOKR.beam();
	for( int j=0;j<arBm.length();j++ ){
		if( arSBmCodeHK.find(arBm[j].beamCode()) != -1 ){
		arBm[j].realBody().vis();
			arBmHK.append(arBm[j]);
		}
		if( arBm[j].beamCode() == "BKR" ){
			arBmBKR.append(arBm[j]);
		}
	}
	
	//Find HK beam closest to and parallel to this OKR beam.
	Beam bmHK;
	double dDistToHK;
	for( int j=0;j<arBmHK.length();j++ ){
		if( !arBmHK[j].vecX().isParallelTo(csLine.vecX()) )continue;
		
		double dDistHK = abs( csLine.vecX().dotProduct(bm.ptCen() - arBmHK[j].ptCen()) );
		
		if( !bmHK.bIsValid() ){
			bmHK = arBmHK[j];
			dDistToHK = dDistHK;
		}
		else{
			if( (dDistToHK - dDistHK) > dEps ){
				bmHK = arBmHK[j];
				dDistToHK = dDistHK;
			}
		}
	}
	if( !bmHK.bIsValid() ){
		reportWarning(T("\nNo beam with code HK or HK2, which is parallel to the valley rafter, found "));
		return;
	}
	PlaneProfile ppHK = bmHK.realBody().extractContactFaceInPlane(Plane(csLine.ptOrg(), csLine.vecY()),U(100));
	PLine arPlHK[] = ppHK.allRings();
	if( arPlHK.length() == 0 ){
		reportWarning(T("\nNo contact face found!"));
		return;
	}
	Point3d arPtBmHK[0];
	for( int j=0;j<arPlHK.length();j++ ){
		arPlHK[j].vis(3);
		arPtBmHK.append(arPlHK[j].vertexPoints(TRUE));
	}
	
	//only use points in plane at back of zone 0
	Point3d arPtBmHKTmp[0];
	for( int j=0;j<arPtBmHK.length();j++ ){
		if( elOKR.vecZ().dotProduct(arPtBmHK[j] - (elOKR.ptOrg() - elOKR.vecZ() * elOKR.zone(0).dH())) > U(10) )continue;
		
		arPtBmHKTmp.append(arPtBmHK[j]);
	}
	arPtBmHK = arPtBmHKTmp;
	arPtBmHK = Line(csLine.ptOrg(), csLine.vecX()).orderPoints(arPtBmHK);
	
	if( arPtBmHK.length() < 2 ){
		reportWarning(T("\nNot enough points found for the creation of the cuts"));
		return;
	}
	
	//sides of OKR beam
	Point3d ptInside = arPtBm[arPtBm.length()-1];
	Point3d ptOutside = arPtBm[0];
	if( elOKR.vecX().dotProduct(csLine.vecX()) < 0 ){
		Point3d ptSwitch = ptInside;
		ptInside = ptOutside;
		ptOutside = ptSwitch;
	}
	ptInside.vis(2);
	arPtBmHK = Plane(ptInside, csLine.vecY()).projectPoints(arPtBmHK);
	
	//Point on bottom
	Point3d ptBottom = arPtBmHK[0];
	if( !bCutOnBottom ){	
		Line lnBottom(ptBottom, elOKR.vecX());lnBottom.vis(2);
		ptBottom = lnBottom.intersect(Plane(ptOutside, csLine.vecY()),0);
	}
	ptBottom.vis(1);
	
	//Point at top
	Point3d ptTop = arPtBmHK[arPtBmHK.length() -1];
	if( bStretchOnTop ){	
		Line lnTop(ptTop, elOKR.vecY());lnTop.vis();
		ptTop = lnTop.intersect(Plane(ptOutside, csLine.vecY()),0);
	}
	ptTop.vis(1);
	
	Beam bmBKR;
	double dDistToBKR;
	for( int j=0;j<arBmBKR.length();j++ ){
		if( !arBmBKR[j].vecX().isParallelTo(csLine.vecX()) )continue;

		double dDistBKR = abs( csLine.vecX().dotProduct(bm.ptCen() - arBmBKR[j].ptCen()) );
		
		if( !bmBKR.bIsValid() ){
			bmBKR = arBmBKR[j];
			dDistToBKR = dDistBKR;
		}
		else{
			if( (dDistToBKR - dDistBKR) > dEps ){
				bmBKR = arBmBKR[j];
				dDistToBKR = dDistBKR;
			}
		}
	}
	
	//Cut bottom
	Cut cutBottom(ptBottom, -csLine.vecX());
	bm.addToolStatic(cutBottom,2);
	if( bmBKR.bIsValid() ){
		bmBKR.addToolStatic(cutBottom,2);
	}
	
	//Top
	Cut cutTop(ptTop, csLine.vecX());
	bm.addToolStatic(cutTop,2);
	if( bmBKR.bIsValid() ){
		bmBKR.addToolStatic(cutTop,2);
	}
	
	//Store previous line index
	nIndexLineOKRPrev = nIndexLineOKR;
}

//Create-TSL parameters
String sScriptName;
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

double dAngleMax = U(1);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	Beam arBm[] = el.beam();
	Point3d arPtElSorted[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.type() == _kDakFrontEdge || bm.type() == _kDakBackEdge ){
			arPtElSorted.append(bm.realBody().allVertices());
		}
	}
	
	arPtElSorted = Line(el.ptOrg(), el.vecX()).orderPoints(arPtElSorted);
	if( arPtElSorted.length() == 0 )continue;
	Point3d ptLeft = arPtElSorted[0];
	Point3d ptRight = arPtElSorted[arPtElSorted.length() - 1];

	_Pt0 = el.ptOrg();
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
//bm.setColor(1);
		//Beam must be a rafter
		if( bm.type() != _kDakCenterJoist )continue;
		//Exclude beams width and height <60
		if( bm.dW() <U(60) && bm.dH() <U(60) )continue;
		
		if( _bOnDebug ){
			Display dp(-1);
			dp.draw(Body(bm.realBody()));
		}
		//Angle on positive side.
		String sCutP = arBm[i].strCutP() + ">";
		String sAngleP = sCutP.token(1,">");
		double dAngleP = sAngleP.atof();
		int bAngleP = (abs(dAngleP) > dAngleMax);
		
		//Angle on negative side.
		String sCutN = arBm[i].strCutN() + ">";
		String sAngleN = sCutN.token(1,">");
		double dAngleN = sAngleN.atof();
		int bAngleN = (abs(dAngleN) > dAngleMax);

//reportNotice("\nSAngleP: " + sAngleP + "\tdAngleP: " + dAngleP + "\tbAngleP: " + bAngleP);
//reportNotice("\nSAngleN: " + sAngleN + "\tdAngleN: " + dAngleN + "\tbAngleN: " + bAngleN);

		if( bAngleN || bAngleP ){
			Line ln(bm.ptCen(), el.vecY());
			
			Point3d arPtExtremePointsBm[] = Body(bm.realBody()).intersectPoints(ln);
			if( arPtExtremePointsBm.length() < 2 )continue;
			Point3d ptBmMin = arPtExtremePointsBm[0];
			Point3d ptBmMax = arPtExtremePointsBm[arPtExtremePointsBm.length() - 1];
			
			Beam arBmT[0];//= bm.filterBeamsTConnection( arBm, U(0.1), FALSE );
			for( int j=0;j<arBm.length();j++ ){
				Beam bmT = arBm[j];
				if( bmT.vecX().isParallelTo(bm.vecX()) )continue;
				if( bmT.name("beamcode").token(0) != "HK" )continue;
				
				Point3d ptIntersect = ln.intersect(Plane(bmT.ptCen(), el.vecZ().crossProduct(bmT.vecX())), 0);
//double q = el.vecY().dotProduct(ptIntersect - ptBmMin);
//double qq = el.vecY().dotProduct(ptIntersect - ptBmMax);
				
				if(	abs(el.vecY().dotProduct(ptIntersect - ptBmMin)) > U(60) &&
					abs(el.vecY().dotProduct(ptIntersect - ptBmMax)) > U(60) )continue;
				
				arBmT.append(bmT);
			}
			

//reportNotice("\narBmT.length(): " + arBmT.length());			

			for( int j=0;j<arBmT.length();j++ ){
				Beam bmT = arBmT[j];
//bmT.setColor(j);				
				if( bmT.name("beamcode").token(0) != "HK" )continue;
				
//reportNotice("\n---HK---");				
				
				Point3d ptIntersect = ln.intersect(Plane(bmT.ptCen(), el.vecZ().crossProduct(bmT.vecX())), 0);
				ptIntersect.vis(i);
//Point3d T = bmT.ptCen();T.vis(i);
//Point3d D = bm.ptCen();D.vis(i);bm.setColor(2);
				lstBeams.setLength(0);
				lstBeams.append(bm);
				lstBeams.append(bmT);

				//Default scriptname
				sScriptName = "HSB-T-Connection";
				//if beam is at the edge use another tsl
				if( abs(el.vecX().dotProduct(bm.ptCen() - ptLeft)) < U(60) || abs(el.vecX().dotProduct(bm.ptCen() - ptRight)) < U(60) ){
					//Change scriptname here
					if( (el.vecY().dotProduct(ptIntersect - bm.ptCen()) * el.vecY().dotProduct(ptIntersect - bmT.ptCen())) > 0 ){
						sScriptName = "HSB-CornerConnection (acute angle)";
					}
					else{
						sScriptName = "HSB-CornerConnection (obtuse angle)";
					}					
				}

				TslInst tsl;
				tsl.dbCreate( sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
			}
		}
	}
}

eraseInstance();




if( _bOnDebug ){
	Display dpDB(3);
	dpDB.textHeight(U(75));
	for( int i=0;i<arBmHK.length();i++ ){
		Beam bm = arBmHK[i];
		dpDB.draw(arNIndexLineHK[i] + " - " + i, bm.ptCen(), arCSLineHK[arNIndexLineHK[i]].vecX(), _YW, 0, 0, _kDevice);
	}
	for( int i=0;i<arBmOKR.length();i++ ){
		Beam bm = arBmOKR[i];
		dpDB.draw(arNIndexLineOKR[i] + " - " + i, bm.ptCen(), arCSLineOKR[arNIndexLineOKR[i]].vecX(), _YW, 0, 0, _kDevice);
	}

}








#End
#BeginThumbnail









#End
