#Version 7
#BeginDescription















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 9
#KeyWords BOM, labels in paperspace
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
* Revised: Anno Sportel 050628 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050718 (v1.02)
* Change: Display label of beams in viewport
*
* Revised: Anno Sportel 050725 (v1.03)
* Change: Display label of sheetig in viewport, use Sheet::solidWidth() instead of Sheet::dW()
*
* Revised: Anno Sportel 050726 (v1.04)
* Change: Update numbering
*
* Revised: Anno Sportel 050818 (v1.05)
* Change: Update label overlap between sheet and beam.
*
* Revised: Anno Sportel 050824 (v1.06)
* Change: Column width depends on content of column.
*		     Skip dummy beams and sheeting
*
* Revised: Anno Sportel 050824 (v1.07)
* Change: Add properties to align text.
*
* Revised: Anno Sportel 051003 (v1.08)
* Change: Align labels. Do not show labels when gBm is not in list
*
* Revised: Anno Sportel 051007 (v1.09)
* Change: turn the labels off (beam and sheet separately) but keep the table visible.
*               use numbers or letters for the labels, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11 etc....
*               If only sheet or beam is selected and the element does not contain any then the header is not drawn.
*/

Unit (1,"mm");//script uses mm

//Properties
//Select dimstyle
PropString sDimStyle(0,_DimStyles,"Dimension style");

//Select line color
PropInt nColorLine(0, -1, "Line color");
PropInt nColorHeader(1, -1, "Text color: Header"); 
PropInt nColorContent(2, -1, "Text color: Content");
PropInt nColorLabelBm(3, -1, "Text color: Label beams");
PropInt nColorLabelSh(4, -1, "Text color: Label sheeting");

//Select label height
PropInt nLabelHeight(5, 3, "Label text height");

String arSLabelType[] = { "A, B, C, D, ...", "00, 01, 02, 03, ..."};
int arNLabelType[] = { 0,1 };
PropString sLabelType(1, arSLabelType, T("Label type"));
int nLabelType = arNLabelType[ arSLabelType.find(sLabelType,0) ];

int arBShowColumn[0];
int arBTrueFalse[] = {TRUE, FALSE};
String arSTrueFalse[] = {"Yes", "No"};
PropString sShowNumber(2, arSTrueFalse, "Show number");
if( arBTrueFalse[arSTrueFalse.find(sShowNumber)] ) arBShowColumn.append(0);
PropString sShowName(3, arSTrueFalse, "Show name");
if( arBTrueFalse[arSTrueFalse.find(sShowName)] ) arBShowColumn.append(1);
PropString sShowLabel(4, arSTrueFalse, "Show label");
if( arBTrueFalse[arSTrueFalse.find(sShowLabel)] ) arBShowColumn.append(2);
PropString sShowWidth(5, arSTrueFalse, "Show width");
if( arBTrueFalse[arSTrueFalse.find(sShowWidth)] ) arBShowColumn.append(3);
PropString sShowHeight(6, arSTrueFalse, "Show height");
if( arBTrueFalse[arSTrueFalse.find(sShowHeight)] ) arBShowColumn.append(4);
PropString sShowLength(7, arSTrueFalse, "Show length");
if( arBTrueFalse[arSTrueFalse.find(sShowLength)] ) arBShowColumn.append(5);
PropString sShowShortestL(8, arSTrueFalse, "Show shortest length");
if( arBTrueFalse[arSTrueFalse.find(sShowShortestL)] ) arBShowColumn.append(6);
PropString sShowMaterial(9, arSTrueFalse, "Show material");
if( arBTrueFalse[arSTrueFalse.find(sShowMaterial)] ) arBShowColumn.append(7);
PropString sShowCutN(10, arSTrueFalse, "Show negative cut");
if( arBTrueFalse[arSTrueFalse.find(sShowCutN)] ) arBShowColumn.append(8);
PropString sShowCutP(11, arSTrueFalse, "Show positive cut");
if( arBTrueFalse[arSTrueFalse.find(sShowCutP)] ) arBShowColumn.append(9);
PropString sShowQuantity(12, arSTrueFalse, "Show quantity");
if( arBTrueFalse[arSTrueFalse.find(sShowQuantity)] ) arBShowColumn.append(10);

PropString sShowSheeting(13, arSTrueFalse, "Show sheeting");
int bShowSheeting = arBTrueFalse[arSTrueFalse.find(sShowSheeting,0)];
PropString sShowBeams(14, arSTrueFalse, "Show beams");
int bShowBeams = arBTrueFalse[arSTrueFalse.find(sShowBeams,0)];

PropString sShowLabelsSheeting(15, arSTrueFalse, "Show sheeting labels");
int bShowLabelsSheeting = arBTrueFalse[arSTrueFalse.find(sShowLabelsSheeting,0)];
PropString sShowLabelsBeams(16, arSTrueFalse, "Show beam labels");
int bShowLabelsBeams = arBTrueFalse[arSTrueFalse.find(sShowLabelsBeams,0)];

int arNSortKeys[] = {0,1,2,3,4,5,6,7,8,9,10};
String arSSortKeys[] = {"Number", "Name", "Label", "Width", "Height", "Length", "Shortest length", "Material", "Negative cut", "Positive cut", "Quantity"};
PropString sSortKey(17, arSSortKeys, "Sort column");
int nSortKey = arNSortKeys[ arSSortKeys.find(sSortKey,0) ];

String arSSortMode[] = {"Ascending", "Descending"};
PropString sSortMode(18, arSSortMode, "Sort mode");
int bAscending = arBTrueFalse[arSSortMode.find(sSortMode,0)];

String arSAlign[] = {T("Left"), T("Center"), T("Right")};
int arNAlign[] = {1, 0, -1};
PropString sAlignHeader(19, arSAlign, T("Align header"));
int nAlignHeader = arNAlign[arSAlign.find(sAlignHeader,0)];
PropString sAlignContent(20, arSAlign, T("Align content"));
int nAlignContent = arNAlign[arSAlign.find(sAlignContent,0)];

if( _bOnInsert ){
	_Viewport.append(getViewport("Select a viewport to take data from."));
	_Pt0 = getPoint("Select upper left corner of bill of material.");
	
	showDialog();
	return;
}

if(_Viewport.length()==0){eraseInstance();return;}

Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dpLine(nColorLine);
dpLine.dimStyle(sDimStyle);
Display dpHeader(nColorHeader);
dpHeader.dimStyle(sDimStyle);
Display dpContent(nColorContent);
dpContent.dimStyle(sDimStyle);
Display dpLabelBm(nColorLabelBm);
dpLabelBm.dimStyle(sDimStyle);
dpLabelBm.textHeight(nLabelHeight);
Display dpLabelSh(nColorLabelSh);
dpLabelSh.dimStyle(sDimStyle);
dpLabelSh.textHeight(nLabelHeight);

Element el = vp.element();

GenBeam arGenBm[] = el.genBeam();
Beam arBm[] = el.beam();
Sheet arSh[] = el.sheet();

//Used for sorting
String arSSort[0];
String arSAllColumns[0];

//Columns
String arSNumber[0];
String arSName[0];
String sAtoZ = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
String arSLabel[0];
String arSWidth[0];
String arSHeight[0];
String arSLength[0];
String arSShortestL[0];
String arSMaterial[0];
String arSCutN[0];
String arSCutP[0];
int arNQuantity[0];

//Nr of rows
int nNrOfRows = 0;
//Collect data
if( bShowBeams ){
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		if( bm.bIsDummy() )continue;
		
		int nNumber = bm.posnum();
		String sNumber;
		if( nNumber < 0 ){
			sNumber = "";
		}
		else if( nNumber < 10 ){
			sNumber = "00"+nNumber;
		}
		else if( nNumber < 100 ){
			sNumber = "0"+nNumber;
		}
		else{
			sNumber = nNumber;
		}
		if( arBShowColumn.find(0) == -1 )sNumber = "";
		String sName = bm.name();
		if( arBShowColumn.find(1) == -1 )sName = "";
		String sLabel;
		if( nLabelType == 0 ){//A, B, C, D, ...
			if( nNrOfRows>25 ){
				sLabel = "A" + sAtoZ.getAt(nNrOfRows-26);
			}
			else{
				sLabel = sAtoZ.getAt(nNrOfRows);
			}
		}
		else{//00, 01, 02, 03, ...
			if( nNrOfRows < 10 ){
				sLabel = "0" + nNrOfRows;
			}
			else{
				sLabel = nNrOfRows;
			}
		}
		if( arBShowColumn.find(2) == -1 )sLabel = "";
		String sWidth;
		double dWidth = bm.dW();
		sWidth.formatUnit(dWidth,2,0);
		if( arBShowColumn.find(3) == -1 )sWidth = "";
		String sHeight;
		double dHeight = bm.dH();
		sHeight.formatUnit(dHeight,2,0);
		if( arBShowColumn.find(4) == -1 )sHeight = "";
		String sLength;
		double dLength = bm.solidLength();
		sLength.formatUnit(dLength,2,0);
		if( arBShowColumn.find(5) == -1 )sLength = "";
		//---------------------------------------------------------------------------------------------------------------------------------------------
		//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
		String sCutAngle = bm.strCutP() + ">";
		//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
		String sAngle = sCutAngle.token(1,">");
		//Convert angle to double
		double dAngle = sAngle.atof();	
		String sCutAngleN = bm.strCutN() + ">";
		//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
		String sAngleN = sCutAngleN.token(1,">");
		//Convert angle to double
		double dAngleN = sAngleN.atof();
		// Calculate new length of beam
		double dBmLength = bm.solidLength() - abs( bm.dW()*tan(dAngle) )- abs( bm.dW()*tan(dAngleN) );
		// Convert to int.
		String sShortestL;
		double dShortestL =  int(dBmLength + 0.5);
		sShortestL.formatUnit(dShortestL,2,0);
		if( arBShowColumn.find(6) == -1 )sShortestL = "";
		//---------------------------------------------------------------------------------------------------------------------------------------------
		String sMaterial = bm.material();
		if( arBShowColumn.find(7) == -1 )sMaterial = "";
		String sCutN = bm.strCutN();
		if( arBShowColumn.find(8) == -1 )sCutN = "";
		String sCutP = bm.strCutP();
		if( arBShowColumn.find(9) == -1 )sCutP = "";

		//Check if there is already a similar beam in the list
		int bExistingBm = FALSE;
		for( int j=0;j<nNrOfRows;j++ ){
			if( 	arSNumber[j]	== sNumber		&&
				arSName[j] 		== sName		&&
				arSWidth[j]		== sWidth		&&
				arSHeight[j]		== sHeight		&&
				arSLength[j]		==	sLength		&&
				arSShortestL[j]	== sShortestL	&&
				arSMaterial[j]		== sMaterial
			){
				bm.setLabel(arSLabel[j]);
				bExistingBm = TRUE;
				arNQuantity[j]++;
				break;
			}
		}
		
		if( bExistingBm )continue;
		
		//Number
		arSNumber.append(sNumber);
		arSSort.append(sNumber);
		//Name
		arSName.append(sName);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sName;
		//Label
		bm.setLabel( sLabel );
		arSLabel.append(sLabel);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sLabel;
		//Width
		arSWidth.append(sWidth);
		String sSortWidth;
		for(int s=0;s<(10 - sWidth.length());s++){
			sSortWidth = sSortWidth + "0";
		}
		sSortWidth = sSortWidth + sWidth;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortWidth;
		//Height
		arSHeight.append(sHeight);
		String sSortHeight;
		for(int s=0;s<(10 - sHeight.length());s++){
			sSortHeight = sSortHeight + "0";
		}
		sSortHeight = sSortHeight + sHeight;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortHeight;
		//Length
		arSLength.append(sLength);
		String sSortLength;
		for(int s=0;s<(10 - sLength.length());s++){
			sSortLength = sSortLength + "0";
		}
		sSortLength = sSortLength + sLength;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortLength;
		//Shortest length
		arSShortestL.append(sShortestL);
		String sSortShortestL;
		for(int s=0;s<(10 - sShortestL.length());s++){
			sSortShortestL = sSortShortestL + "0";
		}
		sSortShortestL = sSortShortestL + sShortestL;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortShortestL;
		//Material
		arSMaterial.append(sMaterial);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sMaterial;
		//Cut N
		arSCutN.append(sCutN);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sCutN;
		//Cut P
		arSCutP.append(sCutP);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sCutP;
		//Quantity
		arNQuantity.append(1);
	
		//increase nr of rows.
		nNrOfRows++;	
	}
}
if( bShowSheeting ){
	for(int i=0;i<arSh.length();i++){
		Sheet sh = arSh[i];
		if( sh.bIsDummy() )continue;
		
		int nNumber = sh.posnum();
		String sNumber;
		if( nNumber < 0 ){
			sNumber = "";
		}
		else if( nNumber < 10 ){
			sNumber = "00"+nNumber;
		}
		else if( nNumber < 100 ){
			sNumber = "0"+nNumber;
		}
		else{
			sNumber = nNumber;
		}
		if( arBShowColumn.find(0) == -1 )sNumber = "";
		String sName = sh.name();
		if( arBShowColumn.find(1) == -1 )sName = "";
		
		String sLabel;
		if( nLabelType == 0 ){//A, B, C, D, ...
			if( nNrOfRows>25 ){
				sLabel = "A" + sAtoZ.getAt(nNrOfRows-26);
			}
			else{
				sLabel = sAtoZ.getAt(nNrOfRows);
			}
		}
		else{//00, 01, 02, 03, ...
			if( nNrOfRows < 10 ){
				sLabel = "0" + nNrOfRows;
			}
			else{
				sLabel = nNrOfRows;
			}
		}
		String sWidth;
		double dWidth = sh.solidWidth();
		sWidth.formatUnit(dWidth,2,0);
		if( arBShowColumn.find(3) == -1 )sWidth = "";
		String sHeight;
		double dHeight = sh.dH();
		sHeight.formatUnit(dHeight,2,0);
		if( arBShowColumn.find(4) == -1 )sHeight = "";
		String sLength;
		double dLength = sh.solidLength();
		sLength.formatUnit(dLength,2,0);
		if( arBShowColumn.find(5) == -1 )sLength = "";
		String sShortestL= "";
		String sMaterial = sh.material();
		if( arBShowColumn.find(7) == -1 )sMaterial = "";
		String sCutN = "";
		String sCutP = "";

		//Check if there is already a similar beam in the list
		int bExistingSh = FALSE;
		for( int j=0;j<nNrOfRows;j++ ){
			if( 	arSNumber[j]	== sNumber		&&
				arSName[j] 		== sName		&&
				arSWidth[j]		== sWidth		&&
				arSHeight[j]		== sHeight		&&
				arSLength[j]		==	sLength		&&
				arSShortestL[j]	== sShortestL	&&
				arSMaterial[j]		== sMaterial	
			){
				sh.setLabel(arSLabel[j]);
				bExistingSh = TRUE;
				arNQuantity[j]++;
				break;
			}
		}
		
		if( bExistingSh )continue;
	
		//Number
		arSNumber.append(sNumber);
		arSSort.append(sNumber);
		//Name
		arSName.append(sName);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sName;
		//Label
		sh.setLabel( sLabel );
		arSLabel.append(sLabel);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sLabel;
		//Width
		arSWidth.append(sWidth);
		String sSortWidth;
		for(int s=0;s<(10 - sWidth.length());s++){
			sSortWidth = sSortWidth + "0";
		}
		sSortWidth = sSortWidth + sWidth;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortWidth;
		//Height
		arSHeight.append(sHeight);
		String sSortHeight;
		for(int s=0;s<(10 - sHeight.length());s++){
			sSortHeight = sSortHeight + "0";
		}
		sSortHeight = sSortHeight + sHeight;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortHeight;
		//Length
		arSLength.append(sLength);
		String sSortLength;
		for(int s=0;s<(10 - sLength.length());s++){
			sSortLength = sSortLength + "0";
		}
		sSortLength = sSortLength + sLength;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortLength;
		//Shortest length
		arSShortestL.append(sShortestL);
		String sSortShortestL;
		for(int s=0;s<(10 - sShortestL.length());s++){
			sSortShortestL = sSortShortestL + "0";
		}
		sSortShortestL = sSortShortestL + sShortestL;
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sSortShortestL;
		//Material
		arSMaterial.append(sMaterial);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sMaterial;
		//Cut N
		arSCutN.append(sCutN);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sCutN;
		//Cut P
		arSCutP.append(sCutP);
		arSSort[nNrOfRows] = arSSort[nNrOfRows]+";"+sCutP;
		//Quantity
		arNQuantity.append(1);
	
		//increase nr of rows.
		nNrOfRows++;	
	}
}

//Draw nothing if number of rows is zero.
if( nNrOfRows == 0 ) return;

//Draw header and outline
double dRH = U(4);

Point3d ptTxtSt = _Pt0 - _YW * 0.5 * dRH;

String arSHeader[0];	
arSHeader.append("No.");
arSHeader.append("NAME");
arSHeader.append("LABEL");
arSHeader.append("WIDTH");
arSHeader.append("HEIGHT");
arSHeader.append("LENGTH");
arSHeader.append("SHORTEST L.");
arSHeader.append("MATERIAL");
arSHeader.append("CUT N");
arSHeader.append("CUT P");
arSHeader.append("QTY.");

double dCWNumber = dpContent.textLengthForStyle("No.", sDimStyle);
double dCWName = dpContent.textLengthForStyle("NAME", sDimStyle);
double dCWLabel = dpContent.textLengthForStyle("LABEL", sDimStyle);
double dCWWidth = dpContent.textLengthForStyle("WIDTH", sDimStyle);
double dCWHeight = dpContent.textLengthForStyle("HEIGHT", sDimStyle);
double dCWLength = dpContent.textLengthForStyle("LENGTH", sDimStyle);
double dCWShortestL = dpContent.textLengthForStyle("SHORTEST L.", sDimStyle);
double dCWMaterial = dpContent.textLengthForStyle("MATERIAL", sDimStyle);
double dCWCutN = dpContent.textLengthForStyle("CUT N", sDimStyle);
double dCWCutP = dpContent.textLengthForStyle("CUT P", sDimStyle);
double dCWQuantity = dpContent.textLengthForStyle("QTY.", sDimStyle);
for(int i=0;i<nNrOfRows;i++){
	double dNumber = dpContent.textLengthForStyle(arSNumber[i], sDimStyle);
	if( dNumber > dCWNumber ) dCWNumber = dNumber;
	double dName = dpContent.textLengthForStyle(arSName[i], sDimStyle);
	if( dName > dCWName ) dCWName = dName;
	double dLabel = dpContent.textLengthForStyle(arSLabel[i], sDimStyle);
	if( dLabel > dCWLabel ) dCWLabel = dLabel;
	double dWidth = dpContent.textLengthForStyle(arSWidth[i], sDimStyle);
	if( dWidth > dCWWidth ) dCWWidth = dWidth;
	double dHeight = dpContent.textLengthForStyle(arSHeight[i], sDimStyle);
	if( dHeight > dCWHeight ) dCWHeight = dHeight;
	double dLength = dpContent.textLengthForStyle(arSLength[i], sDimStyle);
	if( dLength > dCWLength ) dCWLength = dLength;
	double dShortestL = dpContent.textLengthForStyle(arSShortestL[i], sDimStyle);
	if( dShortestL > dCWShortestL ) dCWShortestL = dShortestL;
	double dMaterial = dpContent.textLengthForStyle(arSMaterial[i], sDimStyle);
	if( dMaterial > dCWMaterial ) dCWMaterial = dMaterial;
	double dCutN = dpContent.textLengthForStyle(arSCutN[i], sDimStyle);
	if( dCutN > dCWCutN ) dCWCutN = dCutN;
	double dCutP = dpContent.textLengthForStyle(arSCutP[i], sDimStyle);
	if( dCutP > dCWCutP ) dCWCutP = dCutP;
	double dQuantity = dpContent.textLengthForStyle(arNQuantity[i], sDimStyle);
	if( dQuantity > dCWQuantity ) dCWQuantity = dQuantity;
}
double dCWExtra = U(2);
double arDColumnWidth[0];
arDColumnWidth.append(dCWNumber + dCWExtra);
arDColumnWidth.append(dCWName + dCWExtra);
arDColumnWidth.append(dCWLabel + dCWExtra);
arDColumnWidth.append(dCWWidth + dCWExtra);
arDColumnWidth.append(dCWHeight + dCWExtra);
arDColumnWidth.append(dCWLength + dCWExtra);
arDColumnWidth.append(dCWShortestL + dCWExtra);
arDColumnWidth.append(dCWMaterial + dCWExtra);
arDColumnWidth.append(dCWCutN + dCWExtra);
arDColumnWidth.append(dCWCutP + dCWExtra);
arDColumnWidth.append(dCWQuantity + dCWExtra);

int nNrOfColumns = arSHeader.length();
double dRowLength = 0;
for(int i=0;i<arDColumnWidth.length();i++){
	if( arBShowColumn.find(i) == -1 )continue;
	dRowLength = dRowLength + arDColumnWidth[i];
}

//Draw header and outline of table.
Point3d ptTL = _Pt0;
Point3d ptTR = ptTL + _XW * dRowLength;
Point3d ptBR = ptTR - _YW * dRH * (nNrOfRows + 1);
Point3d ptBL = ptBR - _XW * dRowLength;
//outline
PLine plOutline(ptTL, ptTR, ptBR, ptBL); 
plOutline.close();
dpLine.draw(plOutline);
//header
PLine plHor(ptTL, ptTR);
Vector3d vMoveHor(-_YW * 0.9 * dRH);
plHor.transformBy(vMoveHor);
dpLine.draw(plHor);
vMoveHor = -_YW * 0.1 * dRH;
plHor.transformBy(vMoveHor);
dpLine.draw(plHor);
vMoveHor = -_YW * dRH;

PLine plVer(ptTL, ptTL -_YW * dRH);
dpLine.draw(plVer);
Point3d ptTextHeader = ptTL - _YW * 0.5 * dRH + nAlignHeader * _XW * 0.5 * dCWExtra;
for(int i=0;i<nNrOfColumns;i++){
	if( arBShowColumn.find(i) == -1 )continue;
	
	if( nAlignHeader == 1 ){//Left
		ptTextHeader = ptTextHeader;
	}
	else if( nAlignHeader == 0 ){//Center
		ptTextHeader = ptTextHeader + _XW * 0.5 * arDColumnWidth[i];
	}
	else if( nAlignHeader == -1 ){//Right
		ptTextHeader = ptTextHeader + _XW * arDColumnWidth[i];
	}
	
	dpHeader.draw(arSHeader[i],ptTextHeader, _XW, _YW, nAlignHeader, 0);
	Vector3d vMoveVer(_XW*arDColumnWidth[i]);
	plVer.transformBy(vMoveVer);
	dpLine.draw(plVer);
	
	if( nAlignHeader == 1 ){//Left
		ptTextHeader = ptTextHeader + _XW * arDColumnWidth[i];
	}
	else if( nAlignHeader == 0 ){//Center
		ptTextHeader = ptTextHeader + _XW * 0.5 * arDColumnWidth[i];
	}
	else if( nAlignHeader == -1 ){//Right
		//Do nothing
	}
}

//Time to sort
for(int i=0;i<nNrOfRows;i++){
	arSSort[i]  = arSSort[i] + ";" + arNQuantity[i];
	arSSort[i] = arSSort[i].token(nSortKey);	
}
String sSort;
int nSort;
for(int s1=1;s1<nNrOfRows;s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arSSort[s11] > arSSort[s2];
		if( bAscending ){
			bSort = arSSort[s11] < arSSort[s2];
		}
		if( bSort ){
			sSort = arSSort[s2];			arSSort[s2] = arSSort[s11];				arSSort[s11] = sSort;
			
			sSort = arSNumber[s2];		arSNumber[s2] = arSNumber[s11];		arSNumber[s11] = sSort;
			sSort = arSName[s2];			arSName[s2] = arSName[s11];			arSName[s11] = sSort;
			sSort = arSLabel[s2];			arSLabel[s2] = arSLabel[s11];				arSLabel[s11] = sSort;
			sSort = arSWidth[s2];		arSWidth[s2] = arSWidth[s11];			arSWidth[s11] = sSort;
			sSort = arSHeight[s2];		arSHeight[s2] = arSHeight[s11];			arSHeight[s11] = sSort;
			sSort = arSLength[s2];		arSLength[s2] = arSLength[s11];			arSLength[s11] = sSort;
			sSort = arSShortestL[s2];		arSShortestL[s2] = arSShortestL[s11];		arSShortestL[s11] = sSort;
			sSort = arSMaterial[s2];		arSMaterial[s2] = arSMaterial[s11];			arSMaterial[s11] = sSort;
			sSort = arSCutN[s2];			arSCutN[s2] = arSCutN[s11];				arSCutN[s11] = sSort;
			sSort = arSCutP[s2];			arSCutP[s2] = arSCutP[s11];				arSCutP[s11] = sSort;
			nSort = arNQuantity[s2];		arNQuantity[s2] = arNQuantity[s11];		arNQuantity[s11] = nSort;

			s11=s2;
		}
	}
}

//Draw conent
Point3d ptTextContentOrigin = ptTL - _YW * 1.5 * dRH + nAlignContent * _XW * 0.5 * dCWExtra;
PLine plVerContentOrigin(ptTL, ptTL - _YW * dRH);
for(int i=0;i<nNrOfRows;i++){
	Point3d ptTextContent = ptTextContentOrigin;
	
	if( i != (nNrOfRows-1) ){
		plHor.transformBy(vMoveHor);
		dpLine.draw(plHor);
	}
	
	String arSContent[0];
	arSContent.append(arSNumber[i]);
	arSContent.append(arSName[i]);
	arSContent.append(arSLabel[i]);
	arSContent.append(arSWidth[i]);
	arSContent.append(arSHeight[i]);
	arSContent.append(arSLength[i]);
	arSContent.append(arSShortestL[i]);
	arSContent.append(arSMaterial[i]);
	arSContent.append(arSCutN[i]);
	arSContent.append(arSCutP[i]);
	arSContent.append(arNQuantity[i]);
	
	PLine plVerContent;
	plVerContent = plVerContentOrigin;
	plVerContent.transformBy(vMoveHor);

	for(int j=0;j<nNrOfColumns;j++){
		if( arBShowColumn.find(j) == -1 )continue;

		if( nAlignContent == 1 ){//Left
			ptTextContent = ptTextContent;
		}
		else if( nAlignContent == 0 ){//Center
			ptTextContent = ptTextContent + _XW * 0.5 * arDColumnWidth[j];
		}	
		else if( nAlignContent == -1 ){//Right
			ptTextContent = ptTextContent + _XW * arDColumnWidth[j];
		}
		
		dpContent.draw(arSContent[j],ptTextContent, _XW, _YW, nAlignContent, 0);
		Vector3d vMoveVer(_XW*arDColumnWidth[j]);
		plVerContent.transformBy(vMoveVer);
		dpLine.draw(plVerContent);

		if( nAlignContent == 1 ){//Left
			ptTextContent = ptTextContent + _XW * arDColumnWidth[j];
		}
		else if( nAlignContent == 0 ){//Center
			ptTextContent = ptTextContent + _XW * 0.5 * arDColumnWidth[j];
		}	
		else if( nAlignContent == -1 ){//Right
			ptTextContent = ptTextContent;
		}
	}

	ptTextContentOrigin.transformBy(vMoveHor);
	plVerContentOrigin.transformBy(vMoveHor);
}

Point3d arPtDrawLabel[0];
double dMinBetweenText;
GenBeam arSortedGenBm[0];
arSortedGenBm.append(arGenBm);
GenBeam gBmSort;
for(int s1=1;s1<arSortedGenBm.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		double dL1 = arSortedGenBm[s11].dL();
		if( ((Sheet)arSortedGenBm[s11]).bIsValid() ){
			dL1 = ((Sheet)arSortedGenBm[s11]).dL();
			if( ((Sheet)arSortedGenBm[s11]).dW() > dL1 ){
				dL1 = ((Sheet)arSortedGenBm[s11]).dW();
			}
			//else if( ((Sheet)arSortedGenBm[s11]).dH() > dL1 ){
			//	dL1 = ((Sheet)arSortedGenBm[s11]).dH();
			//}
		}
		double dL2 = arSortedGenBm[s2].dL();
		if( ((Sheet)arSortedGenBm[s2]).bIsValid() ){
			dL2 = ((Sheet)arSortedGenBm[s2]).solidLength();
			if( ((Sheet)arSortedGenBm[s2]).solidWidth() > dL2 ){
				dL2 = ((Sheet)arSortedGenBm[s2]).solidWidth();
			}
		}
		if( dL1 < dL2 ){
			gBmSort = arSortedGenBm[s2];	arSortedGenBm[s2] = arSortedGenBm[s11];		arSortedGenBm[s11] = gBmSort;
			s11=s2;
		}
	}
}

double dTextW = dpLabelBm.textLengthForStyle("A", sDimStyle);
dTextW = dTextW/vp.dScale();

for(int i=0;i<arSortedGenBm.length();i++){
	GenBeam genBm = arSortedGenBm[i];
	if( genBm.bIsDummy() )continue;
	Beam bm = (Beam)genBm;
	Sheet sh = (Sheet)genBm;
	int nOK = TRUE;
	
	Point3d ptC;
	Point3d ptL1;
	Point3d ptL2;
	Point3d ptR1;
	Point3d ptR2;
	if( bm.bIsValid() && bShowBeams){
		Point3d ptCenterBm2D = bm.ptCen() + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - bm.ptCen());
		dMinBetweenText = 2 * dTextW;
		ptC = ptCenterBm2D;
		ptL1 = ptCenterBm2D - bm.vecX() * 0.2 * bm.dL();
		ptL2 = ptCenterBm2D - bm.vecX() * 0.4 * bm.dL();
		ptR1 = ptCenterBm2D + bm.vecX() * 0.2 * bm.dL();
		ptR2 = ptCenterBm2D + bm.vecX() * 0.4 * bm.dL();
	}
	else if( sh.bIsValid() && bShowSheeting ){
		Point3d ptCenterSh2D = sh.ptCen() + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - sh.ptCen());
		double dShL = sh.solidLength();
		Vector3d vSh = sh.vecX();
		if( sh.solidWidth() > sh.solidLength() ){
			dShL = sh.solidWidth();
			vSh = sh.vecY();
		}
//		reportNotice("\ndW: "+sh.solidWidth()+"\ndL: "+sh.solidLength()+"\ndH: "+sh.dH());
		dMinBetweenText = 2 * dTextW;
		ptC = ptCenterSh2D;
		ptL1 = ptCenterSh2D - vSh * 0.2 * dShL;
		ptL2 = ptCenterSh2D - vSh * 0.4 * dShL;
		ptR1 = ptCenterSh2D + vSh * 0.2 * dShL;
		ptR2 = ptCenterSh2D + vSh * 0.4 * dShL;	Point3d p = ptC;p.transformBy(ms2ps);p.vis(1);Vector3d v = sh.vecY();v.transformBy(ms2ps);v.vis(p,3);
	}
	else{
		continue;
	}
//	ptC.transformBy(ms2ps);ptC.vis(1);
//	ptL1.transformBy(ms2ps);ptL1.vis(2);
//	ptL2.transformBy(ms2ps);ptL2.vis(3);
//	ptR1.transformBy(ms2ps);ptR1.vis(4);
//	ptR2.transformBy(ms2ps);ptR2.vis(5);
	
	
String s = bm.label() + "; " + sh.label();
	Point3d ptText = ptC;	
	for(int j=0;j<arPtDrawLabel.length();j++){
		double dDist = (arPtDrawLabel[j] - ptC).length();
		if(dDist<dMinBetweenText){
			nOK = FALSE;
		}
	}
	
	if( !nOK ){
		nOK = TRUE;
		for(int j=0;j<arPtDrawLabel.length();j++){
			ptText = ptL1;
			double dDist = (arPtDrawLabel[j] - ptL1).length();
			if(dDist<dMinBetweenText){
				nOK = FALSE;
			}
		}
	}
	
	if( !nOK ){
		nOK = TRUE;
		for(int j=0;j<arPtDrawLabel.length();j++){
			ptText = ptR1;
			double dDist = (arPtDrawLabel[j] - ptR1).length();
			if(dDist<dMinBetweenText){
				nOK = FALSE;
			}
		}
	}
	
	if( !nOK ){
		nOK = TRUE;
		for(int j=0;j<arPtDrawLabel.length();j++){
			ptText = ptL2;
			double dDist = (arPtDrawLabel[j] - ptL2).length();
			if(dDist<dMinBetweenText){
				nOK = FALSE;
			}
		}
		if( !nOK ){
			ptText = ptR2;
		}
	}


	
	arPtDrawLabel.append(ptText);
	
	Point3d ptTextPs = ptText;ptTextPs.transformBy(ms2ps);
	if( bm.bIsValid() && bShowLabelsBeams){
		dpLabelBm.draw( bm.label(),ptTextPs,_XW,_YW,0,0 );
	}
	else if( sh.bIsValid() && bShowLabelsSheeting ){
		dpLabelSh.draw( sh.label(),ptTextPs,_XW,_YW,0,0 );
	}
	else{
		continue;
	}
}











#End
#BeginThumbnail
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
"_]D`
`














#End
