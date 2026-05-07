#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
date:03.12.2007
version 1.2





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
*  ---------------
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
* -------------------------
*
* Written by: Anno Sportel (as@hsb-cad.com)
* date: 2007
* version 1.0: Intial version
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 29.11.2007
* version 1.1: Only draw elements that are part of the group of the selected element
* date: 03.12.2007
* version 1.2: Add dimension to section
*
*/

PropDouble dScaleFactor(0,U(10,"mm"),T("Schaalfactor"));

PropString sDimStyle(0,_DimStyles,T("Dimension style"));
String arSFilterBmCode[] = {
	"Fundering"
};

double dDimOff = U(300);

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

Viewport vp = _Viewport[0];
Element el = vp.element();

if( !el.bIsValid() ){
	return;
}

Group grp = el.elementGroup();
Group grpFloor(grp.namePart(0)+"\\"+grp.namePart(1));

Entity arLinkedEntity[] = grpFloor.collectEntities(TRUE, Element(), _kModelSpace);
Element arLinkedEl[0];
TslInst arTslInst[0];
GenBeam arGBm[0];

//Collect entities of floorgroup
Entity arEntGenBeam[] = grpFloor.collectEntities(FALSE, GenBeam(), _kModelSpace);
for( int i=0;i<arEntGenBeam.length();i++ ){
	GenBeam gBm = (GenBeam)arEntGenBeam[i];
	if( !gBm.bIsValid() )continue;
	arGBm.append(gBm);
} 

for( int i=0;i<arLinkedEntity.length();i++ ){
	Entity ent = arLinkedEntity[i];
	
	if( ent.bIsKindOf(Element()) ){
		Element el = (Element)ent;
		arLinkedEl.append(el);
		arTslInst.append(el.tslInst());
		arGBm.append(el.genBeam());
	}
}

Point3d ptStartSection;
Point3d ptEndSection;
Point3d ptMidSection;

for( int i=0;i<arTslInst.length();i++ ){
	TslInst tsl = arTslInst[i];
	String sTslName = tsl.scriptName();
	sTslName.makeUpper();
	if( sTslName == "DGV-SECTION(MS)" ){
		ptStartSection = tsl.ptOrg();
		ptEndSection = tsl.gripPoint(0);
		break;
	}
}

ptMidSection = .5 * (ptEndSection + ptStartSection);

Vector3d vXSection(ptEndSection - ptStartSection);
vXSection.normalize();
Vector3d vYSection = _ZW.crossProduct(vXSection);
Plane pnSection(ptStartSection,vYSection);

CoordSys csMs2Ps;
csMs2Ps.setToAlignCoordSys(ptMidSection, vXSection, _ZW, vYSection, _Pt0, _XW/dScaleFactor, _YW/dScaleFactor, _ZW/dScaleFactor);
	
Display dp(-1);
Display dpDim(-1);
dpDim.dimStyle(sDimStyle);
Body bdDim;
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	Body bdGBm = gBm.realBody();
	
	Beam bm = (Beam)gBm;
	if( bm.bIsValid() ){
		if( arSFilterBmCode.find(bm.name("beamCode").token(0)) == -1){
			bdDim.addPart(bdGBm);
		}
	}
	
	PlaneProfile ppSection(bdGBm.getSlice(pnSection));
	ppSection.transformBy(csMs2Ps);
	dp.color(gBm.color());
	dp.draw(ppSection);
}
		
//Dimensions
Point3d arPtBdDim[0];
PlaneProfile ppToDim(bdDim.getSlice(pnSection));
PLine arPlToDim[] = ppToDim.allRings();
for( int i=0;i<arPlToDim.length();i++ ){
	arPtBdDim.append(arPlToDim[i].vertexPoints(TRUE));
}
Line lnTR(ptMidSection, vXSection.rotateBy(-5, vYSection));
Line lnTL(ptMidSection, -vXSection.rotateBy(-5, -vYSection));
lnTL.vis(1);
lnTR.vis(3);
Point3d arPtBdDimTR[] = lnTR.orderPoints(arPtBdDim);
Point3d arPtBdDimTL[] = lnTL.orderPoints(arPtBdDim);
if( arPtBdDimTR.length() == 0 || arPtBdDimTL.length() == 0 ){
	reportWarning("\nNo points found to dimension");
	return;
}

Point3d ptTL = arPtBdDimTL[arPtBdDimTL.length() - 1];
Point3d ptTR = arPtBdDimTR[arPtBdDimTR.length() - 1];
Point3d arPtDimL[] = {ptMidSection + vXSection * vXSection.dotProduct(ptTL - ptMidSection), ptTL};
Point3d arPtDimR[] = {ptMidSection + vXSection * vXSection.dotProduct(ptTR - ptMidSection), ptTR};

if( abs(_ZW.dotProduct(ptTL - ptTR)) > U(1) ){
	DimLine dimLineL(ptTL - vXSection * dDimOff, _ZW, -vXSection);
	Dim dimL(dimLineL, arPtDimL, "<>", "<>", _kDimDelta, _kDimNone);
	dimL.transformBy(csMs2Ps);
	dpDim.draw(dimL);
}
DimLine dimLineR(ptTR + vXSection * dDimOff, _ZW, -vXSection);
Dim dimR(dimLineR, arPtDimR, "<>", "<>", _kDimDelta, _kDimNone);
dimR.setDeltaOnTop(FALSE);
dimR.transformBy(csMs2Ps);
dpDim.draw(dimR);





#End
#BeginThumbnail






#End
