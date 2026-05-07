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
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060324 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 060327 (v1.1)
* Change: Add option to change text side.
*
* Revised: Anno Sportel 060517 (v1.2)
* Change: Add filter for beamcodes.
*
*/


Unit(1,"mm"); // script uses mm

double dEps = U(0.1);

PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text to dimension line"));

String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(0,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(1,_DimStyles,"Dimension layout");

// filter beams with beamcode
PropString sFilterBC(2,"",T("Filter beams with beamcode"));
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

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

Beam arBmTmp[] = el.beam();
Beam arBm[0];
for( int i=0;i<arBmTmp.length();i++ ){
	Beam bm = arBmTmp[i];
	
	if( bm.bIsDummy() )continue;
	if( arSFBC.find(bm.name("beamcode").token(0)) != -1 )continue;
	
	arBm.append(bm);
}


String arSBmCodeHor[]  = {"P", "Q"};
String arSBmCodeVer[]  = {"R"};

Point3d arPtDim[0];
Point3d arPtBm[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
Body b = bm.realBody();b.transformBy(ms2ps);b.vis();	

	if( arSBmCodeVer.find(bm.name("beamCode").token(0)) != -1 ){
		arPtDim.append( bm.ptCen() - el.vecX() * 0.5 * bm.dD(el.vecX()) );
		arPtDim.append( bm.ptCen() + el.vecX() * 0.5 * bm.dD(el.vecX()) );	
	}
	if( arSBmCodeHor.find(bm.name("beamCode").token(0)) != -1 ){
		arPtDim.append( bm.ptRef() + bm.vecX() * bm.dLMin() );
		arPtDim.append( bm.ptRef() + bm.vecX() * bm.dLMax() );
	}
	
	arPtBm.append( bm.realBody().allVertices() );
}


double dMinX;
double dMinY;
double dMaxX;
double dMaxY;
int bMinMaxSet = FALSE;
for( int i=0;i<arPtBm.length();i++ ){
	Point3d pt = arPtBm[i];
	
	double dDistX = vx.dotProduct(pt - el.ptOrg());
	double dDistY = vy.dotProduct(pt - el.ptOrg());
	
	if( !bMinMaxSet ){
		dMinX = dDistX;
		dMinY = dDistY;
		dMaxX = dDistX;
		dMaxY = dDistY;
		
		bMinMaxSet = TRUE;
	}
	else{
		if( (dMinX - dDistX)>dEps ){
			dMinX = dDistX;
		}
		if( (dMinY - dDistY)>dEps ){
			dMinY = dDistY;
		}
		if( (dDistX - dMaxX)>dEps ){
			dMaxX = dDistX;
		}
		if( (dDistY - dMaxY)>dEps ){
			dMaxY = dDistY;
		}
	}	
}
Point3d ptMinXMinY = el.ptOrg() + vx * dMinX + vy * dMinY;		
Point3d ptMinXMaxY = el.ptOrg() + vx * dMinX + vy * dMaxY;
Point3d ptMaxXMinY = el.ptOrg() + vx * dMaxX + vy * dMinY;
Point3d ptMaxXMaxY = el.ptOrg() + vx * dMaxX + vy * dMaxY;

arPtDim.append(ptMinXMinY);
arPtDim.append(ptMaxXMaxY);

Line lnSort(ptMinXMaxY, vx);
arPtDim = lnSort.projectPoints(arPtDim);
arPtDim = lnSort.orderPoints(arPtDim);
Point3d arPtDimTmp[0];
for(int i=0; i<(arPtDim.length() - 1);i++){
	if(i==0){
		arPtDimTmp.append(arPtDim[i]);
	}
	double dBetweenPoints = (arPtDim[i+1] - arPtDim[i]).length();
	if( dBetweenPoints > dEps ){
		arPtDimTmp.append(arPtDim[i+1]);
	}
}
arPtDim = arPtDimTmp;
if( arPtDim.length() == 0 )return;


DimLine dimLine( ptMinXMaxY + vy * dDimOff, vx, vy);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dp.draw(dim);

Point3d ptTxt = arPtDim[0] - vx * dTextOff + vy * dDimOff;
if( nTextSide == -1 ){//right
	ptTxt = arPtDim[arPtDim.length() - 1] + vx * dTextOff + vy * dDimOff;
}
ptTxt.transformBy(ms2ps);
dp.draw("Sparingen", ptTxt, _XW, _YW, -nTextSide, 0);

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
 //   dpDebug.draw( bd );
  }
}









#End
#BeginThumbnail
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
I88Z,6<X_(K7F:UUWQ3F:;XF:TS8R)$08]!&H'\JY$5[V'5J449O<_]D`
`

#End
