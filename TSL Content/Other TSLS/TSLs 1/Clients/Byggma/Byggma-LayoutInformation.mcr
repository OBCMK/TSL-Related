#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
18.12.2009  -  version 1.8

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords BOM, labels in paperspace
#BeginContents
/// <summary Lang=en>
/// This tsl adds information to the layout. 
/// It shows numbers and labels of different entities of the selected element or floor
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.7" date="09.12.2009"></version>

/// <history>
/// 1.00 - 03.02.2009 - 	Pilot version
/// 1.01 - 17.03.2009 - 	Performance update (analyze each element seperately)
/// 1.02 - 17.03.2009 - 	Will not be numbered and exported
/// 1.03 - 17.03.2009 -	Align beam text with beam-axis
/// 1.04 - 18.03.2009 - 	Only show numbers of some tsls (see list at top of this tsl)
///						Location of steel beam is invalid area
///						Do not show duplicate numbers/labels if sheets are within 50 mm of each other
/// 1.05 - 18.03.2009 - 	Only add floor beams to first element
/// 1.06 - 30.10.2009 -	Project text vector to plane of Z-world
/// 1.07 - 09.12.2009 -	Add property for an invalid beamtype; _kSheeting is always invalid.
/// 1.08 - 18.12.2009 -	Draw text paralel to device
/// </hsitory>


Unit (1,"mm");//script uses mm

//Only show numbers of tsls if their name is in this list
String arSShowNumberOfTheseTsls[] = {
	"Byggma-Nibbo",
	"Byggma-Hanger"
};

//Invalid position fro numbering
String arSBmCodeSteelBm[] = {
	"SD1"
};

int arNInvalidBeamTypes[] = {
	_kSheeting
};

//Properties
//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//PropDouble dTextHeightNumbers(0, U(50), T("|Textheight numbering|"));
//PropDouble dTextHeightLabels(1, U(75), T("|Textheight labels|"));

PropInt nColorNumbers(0, -1, T("|Color numbers|"));
PropInt nColorLabels(1, 1, T("|Color numbers|"));

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
//Number
PropString sNumberBeams(1, arSYesNo, T("|Number beams|"));

PropString sNumberSheets(2, arSYesNo, T("|Number sheets|"));

PropString sNumberTsls(3, arSYesNo, T("|Number tsls|"));
//Label
PropString sLabelBeams(4, arSYesNo, T("|Label beams|"));

PropString sLabelSheets(5, arSYesNo, T("|Label sheets|"));
// filter beams with beamcode
PropString sFilterBC(6,"",T("Filter beams with beamcode"));

// filter GenBeams with label
PropString sFilterLabel(7,"",T("Filter beams/sheets with (sub)label/material"));


PropString sInvalidType(9, _BeamTypes, T("|Filter beamtype|"));
sInvalidType.setDescription(T("|Beamtype sheeting is always filted. This property can be used to add an extra invalid beamtype|"));

String arSRange[] = {T("|Selected element|"), T("|Floorgroup|")};
PropString sRange(8, arSRange, T("|Range|"));


if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select the viewport that holds the element.")));

	showDialog("_Default");
	return;
}

if(_Viewport.length()==0){eraseInstance();return;}

Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

int bNumberBeams = arNYesNo[arSYesNo.find(sNumberBeams, 0)];
int bNumberSheets = arNYesNo[arSYesNo.find(sNumberSheets, 0)];
int bNumberTsls = arNYesNo[arSYesNo.find(sNumberTsls, 0)];
int bLabelBeams = arNYesNo[arSYesNo.find(sLabelBeams, 0)];
int bLabelSheets = arNYesNo[arSYesNo.find(sLabelSheets, 0)];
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
int nInvalidType = _BeamTypes.find(sInvalidType);
arNInvalidBeamTypes.append(nInvalidType);
int nRange = arSRange.find(sRange,0);

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
double dVpScale = ms2ps.scale();

Display dpNumbers(nColorNumbers);
dpNumbers.dimStyle(sDimStyle);
//dpNumbers.textHeight(dTextHeightNumbers * dVpScale);
Display dpLabels(nColorLabels);
dpLabels.dimStyle(sDimStyle);
//dpLabels.textHeight(dTextHeightLabels * dVpScale);
Display dp(3);

Element arEl[0];
//Group info
Group grpElem = vp.element().elementGroup();
Group grpFloor(grpElem.namePart(0), grpElem.namePart(1),"");
if( nRange == 0 ){
	arEl.append(vp.element());
}
else if( nRange == 1 ){
	Group grpElem = vp.element().elementGroup();
	Group grpFloor(grpElem.namePart(0), grpElem.namePart(1),"");
	Entity arEntFloor[] = grpFloor.collectEntities(TRUE, Element(), _kModelSpace);
	for( int i=0;i<arEntFloor.length();i++ ){
		Element el = (Element)arEntFloor[i];
		if( el.bIsValid() ){
			arEl.append(el);
		}
	}
}

//Coordsys of wordl
CoordSys csWorld(_Pt0, _XW, _YW, _ZW);
Plane pnWorld(_Pt0, _ZW);
//Planeprofile withinvalid locations of floorgroup
PlaneProfile ppFloorGroup(csWorld);
//Beams of floorgroup
Entity arEntBmFloor[] = grpFloor.collectEntities(FALSE, Beam(), _kModelSpace);
Beam arBmFloor[0];
String arSHandle[0];
for( int i=0;i<arEntBmFloor.length();i++ ){
	Beam bm = (Beam)arEntBmFloor[i];
	
	if( nRange == 1 ){
		if( arNInvalidBeamTypes.find(bm.type()) != -1 )
			continue;
		
		if( 	(arSFBC.find(bm.name("beamcode").token(0)) == -1) && 
			(arSFLabel.find(bm.label()) == -1) && 
			(arSFLabel.find(bm.subLabel()) == -1) &&
			(arSFLabel.find(bm.hsbId()) == -1) && 
			(arSFLabel.find(bm.material()) == -1))
		{
			arBmFloor.append(bm);
			arSHandle.append(bm.handle());
		}
	}

	
	if( arSBmCodeSteelBm.find(bm.beamCode().token(0)) != -1 ){
		ppFloorGroup.unionWith(bm.realBody().shadowProfile(pnWorld));
	}
}

//Go over elements
for( int e=0;e<arEl.length();e++ ){
	Element el = arEl[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	GenBeam arGenBm[0];
	Beam arBm[0];
	if( e==0 )
		arBm.append(arBmFloor);
	Sheet arSh[0];
	TslInst arTslInst[0];
		
	//Filters
	GenBeam arGBeamsTmp[] = el.genBeam(); // collect all 
	for(int i=0;i<arGBeamsTmp.length();i++){
		GenBeam gBm = arGBeamsTmp[i];
	
		if( gBm.bIsDummy() )continue;
		
		int nType = gBm.type();
		if( arNInvalidBeamTypes.find(gBm.type()) != -1 )
			continue;
		
		if( 	(arSFBC.find(gBm.name("beamcode").token(0)) == -1) && 
				(arSFLabel.find(gBm.label()) == -1) && 
				(arSFLabel.find(gBm.subLabel()) == -1) && 
				(arSFLabel.find(gBm.hsbId()) == -1) && 
				(arSFLabel.find(gBm.material()) == -1))
		{
			arGenBm.append(gBm);
		}
	}
	
	Beam arBmsTmp[] = el.beam();
	for(int i=0;i<arBmsTmp.length();i++){
		Beam bm  = arBmsTmp[i];
		if( bm.bIsDummy() )continue;
		
		if( arNInvalidBeamTypes.find(bm.type()) != -1 )
			continue;

		// check if it is not assigned to the floorgoup too
		String sHandle = bm.handle();
		if( arSHandle.find(sHandle) != -1 ){
			reportMessage(TN("Warning: beam with handle ")+sHandle+T(" is assigned to multiple groups!"));
			continue;
		}
		
		
		if( 	(arSFBC.find(bm.name("beamcode").token(0)) == -1) && 
				(arSFLabel.find(bm.label()) == -1) && 
				(arSFLabel.find(bm.subLabel()) == -1) &&
				(arSFLabel.find(bm.hsbId()) == -1) && 
				(arSFLabel.find(bm.material()) == -1))
		{
			arBm.append(bm);
		}
	}
	
	Sheet arShTmp[] = el.sheet(); // collect all
	Point3d arPtSh[0];
	String arSLabelSh[0];
	for(int i=0;i<arShTmp.length();i++){
		Sheet sh = arShTmp[i];
		if( 		(arSFLabel.find(sh.label()) == -1) && 
				(arSFLabel.find(sh.subLabel()) == -1) && 
				(arSFLabel.find(sh.material()) == -1))
		{
			int bDisplayInformation = TRUE;
			for( int j=0;j<arPtSh.length();j++ ){
				Point3d pt = arPtSh[j];
				String sLabel = arSLabelSh[j];
				if( (pt-sh.ptCen()).length() < U(50) && sLabel == sh.label() ){
					bDisplayInformation = FALSE;
					break;
				}
			}			
			
			if( bDisplayInformation ){
				arPtSh.append(sh.ptCen());
				arSLabelSh.append(sh.label());
				arSh.append(sh);
			}
		}
	}
	
	arTslInst.append(el.tslInst());
	
	//Planeprofile with all text locations
	PlaneProfile ppAllTxt(csWorld);
	ppAllTxt.unionWith(ppFloorGroup);
	String arSTxt[0];
	Point3d arPtTxt[0];
	Display arDisplay[0];
	Vector3d arVTransformation[0];
	Vector3d arVxTxt[0];
	Vector3d arVyTxt[0];
	if( bNumberBeams || bLabelBeams ){
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			Vector3d vxBm = bm.vecX();
			if( vxBm.dotProduct(_XW+_YW) < 0 )
				vxBm=  -vxBm;
			Vector3d vyBm = vzEl.crossProduct(vxBm);
			Vector3d vxBmTxt = vxBm.projectVector(pnWorld);
			vxBmTxt.normalize();
			Vector3d vyBmTxt = vyBm.projectVector(pnWorld);
			vyBmTxt.normalize();
			
			if( bNumberBeams ){
				String sTxt = bm.posnum();
				arSTxt.append(sTxt);
				Point3d ptTxt = bm.ptCen() + 2 * bm.dD(vyBm) * vyBm; ptTxt.transformBy(ms2ps);
				arPtTxt.append(ptTxt);
				arDisplay.append(dpNumbers);
				arVTransformation.append(vxBm);
				arVxTxt.append(vxBmTxt);
				arVyTxt.append(vyBmTxt);
			}
	
			if( bLabelBeams ){
				String sTxt = bm.label();
				arSTxt.append(sTxt);
				Point3d ptTxt = bm.ptCen() - 2 * bm.dD(vyBm) * vyBm; ptTxt.transformBy(ms2ps);
				arPtTxt.append(ptTxt);
				arDisplay.append(dpLabels);
				arVTransformation.append(vyBm);
				arVxTxt.append(vxBmTxt);
				arVyTxt.append(vyBmTxt);
			}
		}
	}
	if( bNumberSheets || bLabelSheets ){
		for( int i=0;i<arSh.length();i++ ){
			Sheet sh = arSh[i];
			Vector3d vxSh = sh.vecX();
			Vector3d vySh = vzEl.crossProduct(vxSh);
			
			if( bNumberSheets ){
				String sTxt = sh.posnum();
				arSTxt.append(sTxt);
				Point3d ptTxt = sh.ptCen() + vySh * U(100); ptTxt.transformBy(ms2ps);
				arPtTxt.append(ptTxt);
				arDisplay.append(dpNumbers);
				arVTransformation.append(vxSh);
				arVxTxt.append(_XW);
				arVyTxt.append(_YW);
			}
	
			if( bLabelSheets ){
				String sTxt = sh.label();
				arSTxt.append(sTxt);
				Point3d ptTxt = sh.ptCen() - vySh * U(100); ptTxt.transformBy(ms2ps);
				arPtTxt.append(ptTxt);
				arDisplay.append(dpLabels);
				arVTransformation.append(vySh);
				arVxTxt.append(_XW);
				arVyTxt.append(_YW);
			}
		}
	}
	
	if( bNumberTsls ){
		for( int i=0;i<arTslInst.length();i++ ){
			TslInst tsl = arTslInst[i];
			
			//Is it a tsl to show?
			if( arSShowNumberOfTheseTsls.find(tsl.scriptName()) == -1 )continue;			
			
			String sTxt = tsl.posnum();
			arSTxt.append(sTxt);
			Point3d ptTxt = tsl.ptOrg() + (tsl.coordSys().vecX() + tsl.coordSys().vecY()) * U(100); ptTxt.transformBy(ms2ps);
			arPtTxt.append(ptTxt);
			arDisplay.append(dpNumbers);
			arVTransformation.append(_YW);
			arVxTxt.append(_XW);
			arVyTxt.append(_YW);
		}
	}
	
	for( int i=0;i<arPtTxt.length();i++ ){
		Point3d ptTxt = arPtTxt[i];
		String sTxt = arSTxt[i];
		Display dp = arDisplay[i];
		Vector3d vTransformation = arVTransformation[i];
					
		double dLTxt = dp.textLengthForStyle(sTxt, sDimStyle);
		double dHTxt = dp.textHeightForStyle(sTxt, sDimStyle);
			
		Vector3d vxTxt = arVxTxt[i];//_XW;
		Vector3d vyTxt = arVyTxt[i];//_YW;
		
		PLine plTxt(_ZW);
		LineSeg lnSegTxt(ptTxt - vxTxt * .5 * dLTxt - vyTxt * .5 * dHTxt, ptTxt + vxTxt * .5 * dLTxt + vyTxt * .5 * dHTxt);
		plTxt.createRectangle(lnSegTxt, vxTxt, vyTxt);
		PlaneProfile ppThisTxt(plTxt);
		ppThisTxt.shrink(-.25 * dHTxt);
	//	dpNumbers.draw(ppThisTxt);
		
		PlaneProfile ppTmp = ppThisTxt;
		ppTmp.intersectWith(ppAllTxt);
		int nNrOfExecutionLoops =0;
		while( ppTmp.area() > 0 && nNrOfExecutionLoops < 15){
			LineSeg lnSeg = ppTmp.extentInDir(vTransformation);
			double dTransformation = abs(vTransformation.dotProduct(lnSeg.ptEnd() - lnSeg.ptStart()));
			ptTxt.transformBy(vTransformation * dTransformation);
			ppThisTxt.transformBy(vTransformation * dTransformation);
			
			ppTmp = ppThisTxt;
			ppTmp.intersectWith(ppAllTxt);
			
			nNrOfExecutionLoops++;
		}
		
		ppAllTxt.unionWith(ppThisTxt);
		dp.draw(sTxt, ptTxt, vxTxt, vyTxt, 0, 0,_kDevice);
	}
}
//dp.draw(ppAllTxt);




#End
#BeginThumbnail




#End
