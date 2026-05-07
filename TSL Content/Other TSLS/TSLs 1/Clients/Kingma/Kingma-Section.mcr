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
* Revised: Anno Sportel 060124
* Change: First revision
*
* Revised: Anno Sportel 060419
* Change: Add dimensioning
*
* Revised: Anno Sportel 060714
* Change: Center section in vp
*
*/


double dEps = Unit(0.01,"mm"); // script uses mm

PropDouble dRegion(0,U(1000),T("Marge rondom boven-/onderregel"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,T("Maatvoeringsstijl"));

PropDouble dOffset(1,U(100),T("Afstand van de maatlijn tot aan het element"));
PropDouble dBetween(2,U(50),T("Afstand tussen de maatlijnen"));
PropDouble dTextOff(3,U(100),T("Afstand tussen de tekst en de maatlijn"));

String arSDescr[] = {"Zone", "Materiaal"};
int arNDescr[] = {TRUE, FALSE};
PropString sDescr(1, arSDescr, "Omschrijving");
int nDescrIsZone = arNDescr[arSDescr.find(sDescr,0)];

String arSType[] = {T("Onderregel"), T("Bovenregel")};
int arNType[] = {-1, 1};
PropString sType(2, arSType, T("Onder- / Bovenregel"));
int nType = arNType[ arSType.find(sType,0) ];

// filter beams with beamcode
PropString sFilterBC(3,"",T("Filter balken met code"));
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
PropString sFilterLabel(4,"",T("Filter balken/platen met label"));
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

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(-1);

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

int arNBmTypeTopPlate[] = {
	_kSFTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight,
	_kTopPlate
};

int arNBmTypeBottomPlate[] = {
	_kSFBottomPlate
};

TslInst arTsl[] = el.tslInst();
Beam bmSection;
Point3d ptSection;

int bSectionFound = FALSE;
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() != "Kingma-Section (Model Space)" )continue;

	Beam arBmTsl[] = tsl.beam();
	if( arBmTsl.length() != 1 )reportError(T("\nGeen balk gevonden!\n\nNeem contact op met hsbSOFT N.V.: as@hsb-cad.com"));
	
	bmSection = arBmTsl[0];
	ptSection = tsl.ptOrg();
	
	if( nType == -1 && arNBmTypeBottomPlate.find(bmSection.type()) != -1  ){//bottom plate
		bSectionFound = TRUE;
		break;
	}
	else if( nType == 1 && arNBmTypeTopPlate.find(bmSection.type()) != -1 ){//top plate
		bSectionFound = TRUE;
		break;
	}	
}

if( !bSectionFound )return;

Point3d ptOrgVp = ms2ps.ptOrg();
//ptOrgVp.transformBy(ms2ps);
ptOrgVp.vis(5);

Point3d ptSectionPS = ptSection;
ptSectionPS.transformBy(ms2ps);
CoordSys csVp(ptSectionPS, _XW, _YW, _ZW);// el.vecX(),el.vecZ(),el.vecZ());
//vp.setCoordSys(csVp);
Vector3d vTransformVp(vp.ptCenPS() - ptSectionPS);

//Point3d ptSectionPS = ptSection;
//ptSectionPS.transformBy(ms2ps);
//vp.setPtCenPS(ptSectionPS);

double dAngle = bmSection.vecX().angleTo(vx,-vz);
if( vx.dotProduct(bmSection.vecX()) < 0 ){
	dAngle = bmSection.vecX().angleTo(-vx,vz);
	if( vy.dotProduct(bmSection.vecX()) < 0 ){
		dAngle = -dAngle;
	}
}
else{
	if( vy.dotProduct(bmSection.vecX()) > 0 ){
		dAngle = -dAngle;
	}
}

CoordSys csTransform = csEl;
csTransform.setToRotation(dAngle, vz, ptSection);
Plane pnSection(ptSection, vx);
Body bdSubtract(ptSection - el.vecY() * .5 * dRegion * nType, vx,vy,vz,U(10000), U(10000), U(1000), 0,-nType,0);

GenBeam arGBm[] = el.genBeam();

int arBMinMaxSet[] = {
	FALSE,//zone -5
	FALSE,//zone -4
	FALSE,//zone -3
	FALSE,//zone -2
	FALSE,//zone -1
	FALSE,//zone 0
	FALSE,//zone +1
	FALSE,//zone +2
	FALSE,//zone +3
	FALSE,//zone +4
	FALSE//zone +5
};

//Draw section and find extreme points per zone.
double arDMin[11];
double arDMax[11];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	
	Body bd = gBm.realBody();
//	Body b1 = bd;b1.transformBy(ms2ps);b1.vis(5);
	bd.transformBy(csTransform);
	bd.subPart(bdSubtract);
//	Body b = bd;b.transformBy(ms2ps);b.vis(3);
	//bd.transformBy(ms2ps);
	PlaneProfile ppMS = bd.getSlice(pnSection);ppMS.vis(1);
	PlaneProfile ppPS = ppMS;
	ppPS.transformBy(ms2ps);
	ppPS.transformBy(vTransformVp);
	
	dp.color(gBm.color());
	dp.draw(ppPS);
	
	if( arSFBC.find(gBm.name("beamcode").token(0)) != -1 )continue;
	if( arSFLabel.find(gBm.label()) != -1 )continue;
	
	int nIndex = gBm.myZoneIndex() + 5;
	
	PLine arPLine[] = ppMS.allRings();
	Point3d arPt[0];
	for( int j=0;j<arPLine.length();j++ ){
		PLine pl = arPLine[j];
		arPt.append(pl.vertexPoints(TRUE));
	}
	for( int j=0;j<arPt.length();j++ ){
		Point3d pt = arPt[j];
		double dDistY = vy.dotProduct(pt - el.ptOrg());
		
		if( !arBMinMaxSet[nIndex] ){
			arDMin[nIndex] = dDistY;
			arDMax[nIndex] = dDistY;
			arBMinMaxSet[nIndex] = TRUE;
		}
		else{
			if( (arDMin[nIndex] - dDistY) > dEps ){
				arDMin[nIndex] = dDistY;
			}
			if( (dDistY - arDMax[nIndex]) > dEps ){
				arDMax[nIndex] = dDistY;
			}
		}
	}
}

//Find dim points
Point3d arPtMin[11];
Point3d arPtMax[11];
Point3d ptReferenceMin;
Point3d ptReferenceMax;
int bReferencePointsSet = FALSE;
for( int i=0;i<arBMinMaxSet.length();i++ ){
	int bMinMaxSet = arBMinMaxSet[i];
	if( !bMinMaxSet )continue;
	
	if( i==5 ){//zone 0
		ptReferenceMin = el.ptOrg() + vy * arDMin[i];
		ptReferenceMax = el.ptOrg() + vy * arDMax[i];
		bReferencePointsSet = TRUE;
		arBMinMaxSet[i] = FALSE;
	}
	else{
		arPtMin[i] = el.ptOrg() + vy * arDMin[i];
		arPtMax[i] = el.ptOrg() + vy * arDMax[i];
	}
}
if( !bReferencePointsSet )reportError(T("\nEr zijn geen balken gevonden!\n\nNeem contact op met hsbSOFT N.V.: as@hsb-cad.com"));

//Draw dimlines
Display dpDim(-1);
dpDim.dimStyle(sDimLayout);
//Back of element
Point3d ptBack = el.ptOrg();
for( int i=0;i>=-5;i-- ) ptBack -= vz * el.zone(i).dH();

double dOffsetBack = dOffset;
for( int i=4;i>=0;i-- ){
	int bMinMaxSet = arBMinMaxSet[i];
	if( !bMinMaxSet )continue;
	
	Point3d arPtDim[0];
	Point3d ptText;
	if( nType == -1 ){//Bottom plate
		arPtDim.append(ptReferenceMin);
		arPtDim.append(arPtMin[i]);
		ptText = ptReferenceMin + vz * (vz.dotProduct(ptBack - ptReferenceMin) - dOffsetBack) - vy * dTextOff;
	}
	else{//Top plate
		arPtDim.append(ptReferenceMax);
		arPtDim.append(arPtMax[i]);
		ptText = ptReferenceMax + vz * (vz.dotProduct(ptBack - ptReferenceMax) - dOffsetBack) + vy * dTextOff;
	}
	if( arPtDim.length() == 0 )return;
	
	Vector3d vxDim = _YW;vxDim.transformBy(ps2ms);
	Vector3d vyDim = -_XW;vyDim.transformBy(ps2ms);
	
	DimLine dimLine(ptBack - vz * dOffsetBack, vxDim, vyDim);
	Dim dim(dimLine, arPtDim, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dim.transformBy(vTransformVp);
	dpDim.draw(dim);
	
	String sText = "Zone "+(i-5);
	if( !nDescrIsZone ) sText = el.zone(i-5).material();
	ptText.transformBy(ms2ps);
	ptText.transformBy(vTransformVp);
	dpDim.draw(sText, ptText, _YW, -_XW, nType, 0);
	
	dOffsetBack += dBetween;
}

//Front of element
Point3d ptFront = el.ptOrg();
for( int i=1;i<=5;i++ ) ptFront += vz * el.zone(i).dH();

double dOffsetFront = dOffset;
for( int i=6;i<=10;i++ ){
	int bMinMaxSet = arBMinMaxSet[i];
	if( !bMinMaxSet )continue;
	
	Point3d arPtDim[0];
	Point3d ptText;
	if( nType == -1 ){//Bottom plate
		arPtDim.append(ptReferenceMin);
		arPtDim.append(arPtMin[i]);
		ptText = ptReferenceMin + vz * (vz.dotProduct(ptFront - ptReferenceMin) + dOffsetFront) - vy * dTextOff;
	}
	else{//Top plate
		arPtDim.append(ptReferenceMax);
		arPtDim.append(arPtMax[i]);
		ptText = ptReferenceMax + vz * (vz.dotProduct(ptFront - ptReferenceMax) + dOffsetFront) + vy * dTextOff;
	}
	if( arPtDim.length() == 0 )return;
	
	Vector3d vxDim = _YW;vxDim.transformBy(ps2ms);
	Vector3d vyDim = -_XW;vyDim.transformBy(ps2ms);
	
	DimLine dimLine(ptFront + vz * dOffsetFront, vxDim, vyDim);
	Dim dim(dimLine, arPtDim, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dim.transformBy(vTransformVp);
	dpDim.draw(dim);
	
	String sText = "Zone "+(i-5);
	if( !nDescrIsZone ) sText = el.zone(i-5).material();
	ptText.transformBy(ms2ps);
	ptText.transformBy(vTransformVp);
	dpDim.draw(sText, ptText, _YW, -_XW, nType, 0);
	
	dOffsetFront += dBetween;
}

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
//    dpDebug.draw( bd );
  }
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`#2ZJ,E@!G&2:`%!!&0<@T`+0`F0,9/6@`R,XSS0`M`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`A[4F,"!Z4`+3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`(>HI`!Z4,!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M"'J*0`>E#`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P
M%I@%`!0`4`%`"4FTMP#(HYEW`,BCF7<`R*.9=P#(HYEW`,BCF7<`R*.9=P#(
MHYEW`,BCF7<`R/6BZ`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P%I@%`!0`4`%`"=Z77[_`-`%I@%`
M!0`4`%`!0`4`%`"=Z74`]:`%I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P%I@%`!0`4`%`"=Z77[_T`6F`
M4`%`!0`4`%`!0`4`)WI=0#UH`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`"'J*0`>E#`6F`4`%`!0`4`)WI=?O_0!:
M8!0`4`%`!0`4`%`!0`G>EU`/6@!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(>HI`!Z4,!:8!0`4`%`!0`G>EU^_\`
M0!:8!0`4`%`!0`4`%`!0`G>EU`/6@!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(10`8]S2`6F`4`%`!0`4`)2:N`?
MC19]_P`O\@#\:+/O^7^0!^-%GW_+_(`_&BS[_E_D`?C19]_R_P`@#\:+/O\`
ME_D`?C19]_R_R`/QHL^_Y?Y`&/>BWF`4P%H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
8`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`

#End
