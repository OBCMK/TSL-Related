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
* Change: First version
*
* Revised: Anno Sportel 050811
* Change: Solved some bugs
*
* Revised: Anno Sportel 050823
* Change: Add ||--|| as shape,
*		     check if elements are valid &
*		     add check on width.
*
* Revised: Anno Sportel 051014
* Change: Solve wrong numbering in layout
*
* Revised: Anno Sportel 051018
* Change: Dont check roofslope when element is part of a combination
*
* Revised: Anno Sportel 051102
* Change: Set angle to zero with a shape like ||--||
*
* Revised: Anno Sportel 051202
* Change: ignore zone 5
*
* Revised: Anno Sportel 051212
* Change: Ignore zone 0 while calculating the length.
*
* Revised: Anno Sportel 060705
* Change: Add extra 'gootlat' when element is combined.
*             Set singlecombined element also to a basewidth.
*
* Revised: Anno Sportel 060707
* Change: Increase number of possible types.
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.1);

PropInt nColorHeader(0,92,T("Color header"));
PropInt nColorContent(1,3,T("Color content"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,T("Dimension layout"),1);

if (_bOnInsert) {
    _Pt0 = getPoint(T("Select upper left point of rectangle")); // select point
  Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(-1); // use color of entity for frame
Display dpHeader(nColorHeader);
dpHeader.dimStyle(sDimLayout);
Display dpContent(nColorContent);
dpContent.dimStyle(sDimLayout);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

if (_bOnDebug) {
	// draw the scriptname at insert point
	dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

String sDwgFullName = dwgFullName();
String sPath = sDwgFullName.left(sDwgFullName.length() - 4);
String sXmlFullName = sPath + "_Combined.xml";
Map mapFile;
int nMapFileRead = mapFile.readFromXmlFile(sXmlFullName);

Element elInVp = vp.element();

//Get group where element belongs to. 
Group arGr[] = elInVp.groups();
if( arGr.length() == 0 )return;
Group gr(arGr[0].namePart(0) + "\\" + arGr[0].namePart(1));

int bAlsoInSubGroups = FALSE;
Entity arEntEl[] = gr.collectEntities(bAlsoInSubGroups, Element(), _kModelSpace);
Element arEl[0];
for(int i=0;i<arEntEl.length();i++){
	if( ((Element)arEntEl[i]).bIsValid() )
	arEl.append((Element)arEntEl[i]);
}

//Used for sorting
String arSSort[0];

String arSDescription[0];
String arSType[0];
String arSLengthTmp[0];
String arSLength[0];
String arSWidth[0];
String arSShape[0];
String arSRoofSlope[0];
String arSAngle[0];
String arSAmount[0];
int arNAmount[0];
String arSUnit[0];

Element arElement[0];

//----------------------------\\
//----    Draw table    ----\\
//----------------------------\\
double dRH = U(6);
double dCW = U(12);

String arSListOfTypes[] =	{
	"-1","A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z",
	"AA","AB","AC","AD","AE","AF","AG","AH","AI","AJ","AK","AL","AM","AN","AO","AP","AQ","AR","AS","AT","AU","AV","AW","AX","AY","AZ",
	"BA","BB","BC","BD","BE","BF","BG","BH","BI","BJ","BK","BL","BM","BN","BO","BP","BQ","BR","BS","BT","BU","BV","BW","BX","BY","BZ",
	"CA","CB","CC","CD","CE","CF","CG","CH","CI","CJ","CK","CL","CM","CN","CO","CP","CQ","CR","CS","CT","CU","CV","CW","CX","CY","CZ",
	"DA","DB","DC","DD","DE","DF","DG","DH","DI","DJ","DK","DL","DM","DN","DO","DP","DQ","DR","DS","DT","DU","DV","DW","DX","DY","DZ"
};
int nIndexType = 0;

int nNrOfRows = 0;

int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

double arDMinEl[0];
double arDMaxEl[0];
for(int i=0;i<arEl.length();i++){
	Element el = arEl[i];
	
	//Calculate length
	GenBeam arGBm[] = el.genBeam();
	double dMin;
	double dMax;
	int bMinMaxSet = FALSE;
	for(int j=0;j<arGBm.length();j++){
		GenBeam gBm = arGBm[j];
		if( arNFilterZoneIndex.find( gBm.myZoneIndex() ) != -1 )continue;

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
	String sLength;
	sLength.formatUnit(dLength,2,0);
	if( el.information().token(1) != "" ){
		sLength = el.information().token(1);
	}
	
	//Used for sorting
	arSSort.append(el.code() + ";" + sLength);
	
	arSLengthTmp.append(sLength);
	arElement.append(el);
	
	arDMinEl.append(dMin);
	arDMaxEl.append(dMax);
}

//Time to sort
String sSort;
double dSort;
Element elSort;
for(int s1=1;s1<arElement.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arSSort[s11] > arSSort[s2] ){
			sSort = arSSort[s2];			arSSort[s2] = arSSort[s11];				arSSort[s11] = sSort;
			sSort = arSLengthTmp[s2];	arSLengthTmp[s2] = arSLengthTmp[s11];	arSLengthTmp[s11] = sSort;
			
			dSort = arDMinEl[s2];			arDMinEl[s2] = arDMinEl[s11];				arDMinEl[s11] = dSort;			
			dSort = arDMaxEl[s2];		arDMaxEl[s2] = arDMaxEl[s11];			arDMaxEl[s11] = dSort;
			elSort = arElement[s2];		arElement[s2] = arElement[s11];			arElement[s11] = elSort;
			s11=s2;
		}
	}
}
//-------------------------------------------------------------------------
//Debug
for(int i=0;i<arElement.length();i++){
	Element el = arElement[i];
	
Point3d p = el.ptOrg();p.transformBy(ms2ps);p.vis(i);
//Vector3d x = el.vecX();x.transformBy(ms2ps);x.vis(p,1);
//Vector3d y = el.vecY();y.transformBy(ms2ps);y.vis(p,3);
}
//-------------------------------------------------------------------------

for(int i=0;i<arElement.length();i++){
	Element el = arElement[i];

	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();	

	String sLength = arSLengthTmp[i];
	
	String sWidth;
	double dWidth = -1;
	if( mapFile.hasMap(el.number()) ){
		Map mapEl = mapFile.getMap(el.number());
		if( mapEl.hasDouble("Width") ){
			dWidth = mapEl.getDouble("Width");
		}
	}
	Sheet arSh[] = el.sheet();
	Point3d arPtSh[0];
	if( dWidth == -1 ){
		for(int j=0;j<arSh.length();j++){
			if( arNFilterZoneIndex.find( arSh[j].myZoneIndex() ) != -1 )continue;
			arPtSh.append(arSh[j].realBody().allVertices());
		}
		Plane pn(el.ptOrg(), vz);
		arPtSh = pn.projectPoints(arPtSh);
	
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
			}
			else{
				if( (dLeft - dDist) > dEps ){
					dLeft = dDist;
				}
				if( (dDist - dRight) > dEps ){
					dRight = dDist;
				}
			}
		}
		dWidth = vx.dotProduct((el.ptOrg() + vx * dRight) - (el.ptOrg() + vx * dLeft));
		if( el.information().token(0) == "" && el.information().token(1) != "" ){
			if( dWidth <= U(1020.001) ){
				dWidth = U(1020);
			}
			else if( dWidth <= U(1250.001) ){
				dWidth = U(1250);
			}
			else{
			}
		}
	}
	sWidth.formatUnit(dWidth, 2, 0);	
	
	double dMinEl = arDMinEl[i];
	double dMaxEl = arDMaxEl[i];
	
	//Determine shape
	//Shape: |--|, ||--|, |--/, ||--/, /--|, /--/, \--/
	//NOK-I
	//NOK-U
	//NOK-W
	//GOOT-I
	//GOOT-U
	//GOOT-W
	//GOOT-M
	String sShape;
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
	
	String arSMinText[] = {"I", "U", "W", "M"};
	String arSMinShape[] = {"|", "||", "\\", "/"};
	String arSMaxText[] = {"I", "U", "W"};
	String arSMaxShape[] = {"|", "||", "/"};
	sShape = arSMinShape[ arSMinText.find(sMinText,0) ] + "--" + arSMaxShape[ arSMaxText.find(sMaxText,0) ];
	if( el.information().token(1) != "" ){
		sShape = "||--|";
	}
	
	//Roof slope
	double dRoofSlope = el.vecZ().angleTo(_ZW);
	String sRoofSlope;
	sRoofSlope.formatUnit(dRoofSlope,2,0);
	
	//Maximum cut allowed is 45 degrees. Check roof slope and adjust this angle.
	String arShapeAngleMapping[] = {"|--|", "||--|", "\--|","||--||"};
	double dAngle = dRoofSlope;
	if( dAngle > 45 )dAngle = 45;
	String sAngle;
	sAngle.formatUnit(dAngle,2,0);
	if( arShapeAngleMapping.find(sShape) != -1 ){
		sAngle = "0";
	}
	
	//Check if similar element is allready on list
	int nExistingType = -1;
	for(int j=0;j<nIndexType;j++){
		int nIndex = j;
		if( el.information().token(0).right(1) == "a" ||  el.information().token(0).right(1) == "b" ){
			if( 	arSDescription[nIndex] == el.code() &&
				arSLength[nIndex] == sLength &&
				arSWidth[nIndex] == sWidth &&
				arSShape[nIndex] == sShape
			){
				if( arSRoofSlope[nIndex] != sRoofSlope ){
					arSRoofSlope[nIndex] = "Variabel";
				}
				nExistingType = nIndex;
				break;
			}
		}
		else{
			if( 	arSDescription[nIndex] == el.code() &&
				arSLength[nIndex] == sLength &&
				arSWidth[nIndex] == sWidth &&
				arSShape[nIndex] == sShape &&
				arSRoofSlope[nIndex] == sRoofSlope
			){
				nExistingType = nIndex;
				break;
			}
		}
	}
	
	String s = el.information();
	if( nExistingType == -1 ){//new type
		nIndexType++;
		if( el.information().token(0).right(1) == "a" ||  el.information().token(0).right(1) == "b" ){
			el.setSubType( arSListOfTypes[nIndexType] + el.information().token(0).right(3) );
			String s1 = arSListOfTypes[nIndexType] + el.information().token(0).right(3);
		}
		else{
			el.setSubType( arSListOfTypes[nIndexType] );
			String s1 = arSListOfTypes[nIndexType];
		}
	}
	else{//existing type
		if( el.information().token(0).right(1) != "b" ){
			arNAmount[nExistingType]++;
		}
		if( el.information().token(0).right(1) == "a" ||  el.information().token(0).right(1) == "b" ){
			el.setSubType( arSType[nExistingType] + el.information().token(0).right(3) );
			String s1 = arSType[nExistingType] + el.information().token(0).right(3);
//			el.setSubType( arSListOfTypes[nIndexType] + el.information().token(0).right(3) );
		}
		else{
			el.setSubType( arSType[nExistingType] );
			String s1 = arSType[nExistingType];
//			el.setSubType( arSListOfTypes[nIndexType] );
		}
		
		continue;
	}
		
	arSDescription.append(el.code());
	arSType.append(arSListOfTypes[nIndexType]);
	arSLength.append(sLength);
	arSWidth.append(sWidth);
	arSShape.append(sShape);

	arSRoofSlope.append(sRoofSlope);
	
	arSAngle.append(sAngle);
	
	if( el.information().token(0).right(1) != "b" ){
		arNAmount.append(1);
	}
	else{
		arNAmount.append(0);
	}
	arSUnit.append("STUKS");
	
	nNrOfRows++;
}
for(int i=0;i<arNAmount.length();i++){
	arSAmount.append(arNAmount[i]);
}

Point3d ptTxtSt = _Pt0 - _YW * 0.5 * dRH;
String arSHeader[0];						double arDColumnWidth[0];			int arNAlignHor[0];
arSHeader.append("OMSCHRIJVING");		arDColumnWidth.append(4*dCW);		arNAlignHor.append(1);
arSHeader.append("MERK");				arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("LENGTE");			arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("BREEDTE");			arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("AFW.");				arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("DAKH.");				arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("AFSCH.");				arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("AANTAL");			arDColumnWidth.append(dCW);		arNAlignHor.append(0);
arSHeader.append("EENHEID");			arDColumnWidth.append(dCW);		arNAlignHor.append(0);
int nNrOfColumns = arSHeader.length();
double dRowLength = 0;
for(int i=0;i<arDColumnWidth.length();i++){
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
dp.draw(plOutline);
//header
PLine plHor(ptTL, ptTR);
Vector3d vMoveHor(-_YW * 0.9 * dRH);
plHor.transformBy(vMoveHor);
dp.draw(plHor);
vMoveHor = -_YW * 0.1 * dRH;
plHor.transformBy(vMoveHor);
dp.draw(plHor);
vMoveHor = -_YW * dRH;

PLine plVer(ptTL, ptTL -_YW * dRH);
dp.draw(plVer);
Point3d ptTextHeader = ptTL - _YW * 0.5 * dRH;
for(int i=0;i<nNrOfColumns;i++){
	if(i==0){
		ptTextHeader = ptTextHeader + _XW * 0.1 * dCW;
	}
	else{
		ptTextHeader = ptTextHeader + _XW * dCW;
	}
	dpHeader.draw(arSHeader[i],ptTextHeader, _XW, _YW, arNAlignHor[i], 0);
	Vector3d vMoveVer(_XW*arDColumnWidth[i]);
	plVer.transformBy(vMoveVer);
	dp.draw(plVer);
	if(i==0){
		ptTextHeader = ptTextHeader + _XW * 3.4 * dCW;
	}
}

Map mapNumbered;
Point3d ptTextContentOrigin = ptTL - _YW * 1.5 * dRH;
PLine plVerContentOrigin(ptTL, ptTL - _YW * dRH);
for(int i=0;i<nNrOfRows;i++){
	Point3d ptTextContent = ptTextContentOrigin;
	
	if( i != (nNrOfRows-1) ){
		plHor.transformBy(vMoveHor);
		dp.draw(plHor);
	}
	
	String arSContent[0];
	arSContent.append(arSDescription[i]);
	arSContent.append(arSType[i]);
	arSContent.append(arSLength[i]);
	arSContent.append(arSWidth[i]);
	arSContent.append(arSShape[i]);
	arSContent.append(arSRoofSlope[i]+"º");
	arSContent.append(arSAngle[i]+"º");
	arSContent.append(arSAmount[i]);
	arSContent.append(arSUnit[i]);
	
	Map mapType();
	mapType.setString("Omschrijving", arSDescription[i]);
	mapType.setString("Merk", arSType[i]);
	mapType.setString("Lengte", arSLength[i]);
	mapType.setString("Breedte", arSWidth[i]);
	mapType.setString("Afwerking", arSShape[i]);
	mapType.setString("Dakhelling", arSRoofSlope[i]);
	mapType.setString("Afschuining", arSAngle[i]);
	mapType.setString("Aantal",arSAmount[i]);
	mapNumbered.setMap(arSType[i], mapType);
			
	PLine plVerContent;
	plVerContent = plVerContentOrigin;
	plVerContent.transformBy(vMoveHor);

	for(int j=0;j<nNrOfColumns;j++){
		if(j==0){
			ptTextContent = ptTextContent + _XW * 0.1 * dCW;
		}
		else{
			ptTextContent = ptTextContent + _XW * dCW;
		}
		dpContent.draw(arSContent[j],ptTextContent, _XW, _YW, arNAlignHor[j], 0);
		Vector3d vMoveVer(_XW*arDColumnWidth[j]);
		plVerContent.transformBy(vMoveVer);
		dp.draw(plVerContent);
		if(j==0){
			ptTextContent = ptTextContent + _XW * 3.4 * dCW;
		}
	}

	ptTextContentOrigin.transformBy(vMoveHor);
	plVerContentOrigin.transformBy(vMoveHor);
}

mapNumbered.writeToXmlFile(sPath + "_Numbered.xml");

//Time to sort
for(int s1=1;s1<arElement.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arElement[s11].subType() < arElement[s2].subType() ){
			elSort = arElement[s2];		arElement[s2] = arElement[s11];			arElement[s11] = elSort;
			s11=s2;
		}
	}
}

String sType = "";
int nNr = 1;
String sNr;
for(int i=0;i<(arElement.length() - 1);i++){
	Element elThis = arElement[i];
	Element elNext = arElement[i+1];
	String sType = elThis.subType().left(1);
	if( elThis.subType().length() < 3 )continue;

	Element elPrev;
	String sTypePrev;

	if( i==0 ){
		sNr = nNr;
		if( nNr<10 ) sNr = "0"+nNr;
		elThis.setSubType(sType + sNr + "a");
		elNext.setSubType(sType + sNr + "b");
		i++;
		nNr++;
	}
	else{
		elPrev = arElement[i-1];
		sTypePrev = elPrev.subType().left(1);
		if( sTypePrev != sType ){
			nNr = 1;
		}
		sNr = nNr;
		if( nNr<10 ) sNr = "0"+nNr;
		elThis.setSubType(sType + sNr + "a");
		elNext.setSubType(sType + sNr + "b");
		i++;
		nNr++;
	}
}











#End
#BeginThumbnail












#End
