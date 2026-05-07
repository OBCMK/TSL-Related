#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
29.01.2008  -  version 1.3








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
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
* REVISION HISTORY
* ----------------
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 16.11.2007
* version 1.0: Initial version
* date: 06.12.2007
* version 1.1: Angle-symbol added
* date: 21.01.2008
* version 1.2: Calculate angles in a different way
* date: 29.01.2008
* version 1.3: Add filter on beamcode/label
*
*/


Unit(1,"mm"); // script uses mm

//Used to set the dimensioning layout.
PropString sDimStyle(0,_DimStyles,"Dimension style");

// filter beams with beamcode
PropString sFilterBC(1,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
	String sTokenBC = sFBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sFBC.find(sTokenBC,0);
	
	arSFBC.append(sTokenBC);
}

// filter GenBeams with label
PropString sFilterLabel(2,"",T("Filter beams/sheets with label"));
String sFLabel = sFilterLabel + ";";
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
	String sTokenLabel = sFLabel.token(nIndexLabel);
	nIndexLabel++;
	if(sTokenLabel.length()==0){
		sIndexLabel++;
		continue;
	}
	sIndexLabel = sFilterLabel.find(sTokenLabel,0);
	
	arSFLabel.append(sTokenLabel);
}


if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

   showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

Element el = vp.element();
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Display dp(-1);
Display dpLine(1);
double dScale = ps2ms.scale();
dp.dimStyle(sDimStyle,dScale); 


Point3d ptBL = vp.ptCenPS() - .5* (_XW * vp.widthPS() + _YW * vp.heightPS());
Point3d ptBR = ptBL + _XW * vp.widthPS();
Point3d ptTR = ptBR + _YW * vp.heightPS();
Point3d ptTL = ptTR - _XW * vp.widthPS();
PLine plViewport(ptBL, ptBR, ptTR, ptTL);
plViewport.close();
plViewport.transformBy(ps2ms);
PlaneProfile ppViewport(plViewport);

Plane pn(csEl.ptOrg(), vy);

PlaneProfile ppEl(CoordSys(csEl.ptOrg(), -vz, vx, vy));

Beam arAllBm[] = el.beam();
Beam arBm[0];
for( int i=0;i<arAllBm.length();i++ ){
	Beam bm = arAllBm[i];
	if( (arSFBC.find(bm.name("beamcode").token(0)) == -1) && (arSFLabel.find(bm.label()) == -1) ){
		arBm.append(bm);
	}

}

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Body bd = bm.realBody();

	PlaneProfile pp(bd.shadowProfile(pn));
	int bUnionedWith = ppEl.unionWith(pp);
}

ppEl.shrink(U(-20));
ppEl.shrink(U(20));

PLine arPl[] = ppEl.allRings();
int arBRingIsOpening[] = ppEl.ringIsOpening();

for( int i=0;i<arPl.length();i++ ){
	if( arBRingIsOpening[i] )continue;
	
	PLine pl = arPl[i];
	pl.reverse();
	Point3d arPtPl[] = pl.vertexPoints(TRUE);
	
	for( int j=0;j<(arPtPl.length() - 1);j++ ){
		Point3d ptThis = arPtPl[j];
		Point3d ptNext = arPtPl[j+1];
		
		Vector3d vLn(ptNext - ptThis);
		vLn.normalize();
		
		if( vLn.isParallelTo(vx) )continue;
		if( vLn.isParallelTo(vz) )continue;
		
		Vector3d vPerp = vy.crossProduct(vLn);
		LineSeg lnSegAngle( ptNext + vLn * U(200), ptThis - vLn * U(200) );
		if( vLn.dotProduct(vz) < 0 ){
			vLn = -vLn;
			lnSegAngle = LineSeg( ptNext - vLn * U(200), ptThis + vLn * U(200) );
		}
		
		double dAngle;
		Point3d ptAngle = (ptThis + ptNext)/2;
		double dEdgeLength = Vector3d(ptThis - ptNext).length();
		Point3d ptSymbol = ptAngle + vLn * .5 * dEdgeLength;
		
		if( ppViewport.pointInProfile(ptAngle) == _kPointOutsideProfile )continue;
		
		PLine plAngle(vy);
		PLine plArc(vy);
		if( vPerp.dotProduct(vx) > 0 ){
			//left
			dAngle = vx.angleTo(-vLn);
			ptAngle -= vx * U(100);
			if( vLn.dotProduct(vx) > 0 ){
				//left --> \__
				
			}
			else{
				//left --> /__
				
			}
			
			plAngle.addVertex(ptSymbol - vLn * 0.75 * dEdgeLength);
			plAngle.addVertex(ptSymbol);
			plAngle.addVertex(ptSymbol + vx * 0.75 * dEdgeLength);
				
			plArc.addVertex(ptSymbol - vLn * .50 * dEdgeLength);
			plArc.addVertex(ptSymbol + vx * .50 * dEdgeLength,  .50 * dEdgeLength, _kCWise);
		}
		else{
			//right
			dAngle = vx.angleTo(vLn);
			ptAngle += vx * U(100);
			if( (-vLn).dotProduct(vx) > 0 ){
				//right --> __/
				
			}
			else{
				//right --> __\
				
			}
			
			plAngle.addVertex(ptSymbol - vLn * 0.75 * dEdgeLength);
			plAngle.addVertex(ptSymbol);
			plAngle.addVertex(ptSymbol - vx * 0.75 * dEdgeLength);
				
			plArc.addVertex(ptSymbol - vLn * .50 * dEdgeLength);
			plArc.addVertex(ptSymbol - vx * .50 * dEdgeLength,  .50 * dEdgeLength, _kCCWise);
		}
		
		plAngle.transformBy(ms2ps);
		plArc.transformBy(ms2ps);
		dpLine.draw(plAngle);
		dpLine.draw(plArc);
		ptAngle.transformBy(ms2ps);
		String sAngle;
		sAngle.formatUnit(dAngle,2,0);
		dp.draw(sAngle + "°", ptAngle, _XW, _YW, 0, 0);
				
		lnSegAngle.transformBy(ms2ps);
//		dp.draw(lnSegAngle);
	}
	
	break;
}


#End
#BeginThumbnail



#End
