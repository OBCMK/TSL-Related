#Version 8
#BeginDescription
Version 1.5   14.04.2010   aj@hsb-cad.com
- add a property to exclude beams shorter than a value
- fix the section of the supporting beams
Version 1.4   03.04.2010   aj@hsb-cad.com
- change display of beam sections
- add sort options
Version 1.2   20.05.2008   th@hsbCAD.de
- new option 'mode' allows the insertion in modelspace or in paperspace
- the option modelspace requires the selection of a floor and will then show all beam packs of this floor
Version 1.1   20.05.2008   th@hsbCAD.de
- variable column width added.
Last modified by: Alberto Jena (aj@hsb-cad.com)
08.05.2008  -  version 1.0 Release


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 08.05.2008
* version 1.0: Release Version
*
* Version 1.1   20.05.2008   th@hsbCAD.de
* - variable column width added.
*
* Version 1.2   20.05.2008   th@hsbCAD.de
* - new option 'mode' allows the insertion in modelspace or in paperspace
* - the option modelspace requires the selection of a floor and will then show all beam packs of this floor
*
* Version 1.4   03.04.2010   aj@hsb-cad.com
* - change display of beam sections
* - add sort options
*
* Version 1.5   03.04.2010   aj@hsb-cad.com
* - add a property to exclude beams shorter than a value
* - fix the section of the supporting beams
*/

U(1,"mm");

String sArMode[] = {T("|Modelspace|"),T("|Viewport|")};
PropString sMode(0, sArMode, T("|Insertion Mode|"));

// collect all floor groups
	String sArFloor[0];
	Group grAll[] = Group().allExistingGroups();
	Group grAllFloors[0];
	for (int i = 0; i < grAll.length(); i++)
	{
		Group grElements [] = grAll[i].allElementGroups();
		Group grFloors[0];
		// query all floor groups
		for (int i = 0; i < grElements.length(); i++)
		{
			String sFloor = grElements[i].namePart(1);
			if (sArFloor.find(sFloor)<0)
			{
				sArFloor.append(sFloor );+
				grAllFloors.append(Group(grElements[i].namePart(0) +"\\" + grElements[i].namePart(1)));
			}
		}	
		
	}
	
	PropString sShowFloor(1, sArFloor, T("Floor to show"));	



String sPropDesc = T("|Separate multiple entries by ';'|");
PropString sColumnWidth(2, "", T("Width of Column"));
sColumnWidth.setDescription(sPropDesc );
//Colors
PropInt nTitleColor (0, 98, T("|Title Color|"));
PropInt nHeaderColor (1, 96, T("|Header Color|"));
PropInt nContentColor(2, -1, T("|Content color|"));
PropInt nLineColor(3, -1, T("|Line color|"));


PropDouble dScale1 (0, U(50),T("Scale"));
PropString sDimStyle (3, _DimStyles, T("|Dimstyle|"));

//Properties for the sorting process

int arNSortKeys[] = {0, 1, 2, 3};                                                   //////////////////////////////////////////////////
String arSSortKeys[] = {T("|Sizes of Stud|"), T("|Length of Stud|"), T("|Length Suporting Beam|")};   //T("Type"),
PropString sPrimarySortKey(4, arSSortKeys, T("Primary sortkey"));

PropString sSecondarySortKey(5, arSSortKeys, T("Secondary sortkey"));


int arBTrueFalse[] = {TRUE, FALSE};
String arSSortMode[] = {T("Ascending"), T("Descending")};
PropString sSortMode(6, arSSortMode, T("Sort mode"));

PropDouble dMinLength(1, U(455), T("|Exclude beams shorter than|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nPrimarySortKey = arNSortKeys[ arSSortKeys.find(sPrimarySortKey,0) ];
int nSecondarySortKey = arNSortKeys[ arSSortKeys.find(sSecondarySortKey,0) ];
int bAscending = arBTrueFalse[arSSortMode.find(sSortMode,0)];

double dPackSize=U(35);

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialog();

	int nMode = sArMode.find(sMode);

	if (nMode == 1)
	{
		Viewport vp = getViewport(); // select viewport
		_Viewport.append(vp);
	}
	else
	{
		if (sArFloor.find(sShowFloor)<0 && sArFloor.length() >0)
			sShowFloor.set(sArFloor[0]);
	}
	_Pt0 = getPoint(); // select the insertion point	
	return;
}
//end on insert________________________________________________________________________________

sMode.setReadOnly(TRUE);

// display
	Display dp(5);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	LineSeg ls(_Pt0-_XW*U(5), _Pt0+_XW*U(5));
	LineSeg ls1(_Pt0-_YW*U(5), _Pt0+_YW*U(5));
	dp.draw(ls);
	dp.draw(ls1);


//Used for sorting
	String arSPrimarySort[0];
	String arSSecondarySort[0];

// build arrays
	double dWidthOfColumn[0]; // collect exclusive colors
	
	String sList;
	sList = sColumnWidth;
	for (int i = 0; i < 1; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sToken.trimLeft();
			sToken.trimRight();		
			sToken.makeUpper();
			double dToken = sToken.atof();
			int nToken = sToken.atoi();
			if (i==0 && dToken > 0)	
				dWidthOfColumn.append(dToken);
			else
				dWidthOfColumn.append(U(40));
			//else if (i==2 && sUpperBeamTypes.find(sToken)>-1)			nExcludeBeamtype4Pack.append(sUpperBeamTypes.find(sToken));

			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
		//if (i == 0)	sList = sBeamtype;	
	}	
	
	// verify length and get total width
	double dTotalWidth;
	dWidthOfColumn.setLength(6);
	for (int i = 0; i < 6; i++)
	{
		if(dWidthOfColumn[i]<=0)
			dWidthOfColumn[i] = dp.textHeightForStyle("OO", sDimStyle);	
		dTotalWidth +=	dWidthOfColumn[i];	
	}

// mode
	int nMode = sArMode.find(sMode);
	int nZoneIndex;

// viewport mode
	Element elVp;
	_Element.setLength(0);
	if (nMode)
	{
		if (_Viewport.length()==0) return; // _Viewport array has some elements
		Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
		_Viewport[0] = vp; // make sure the connection to the first one is lost		
		
		// check if the viewport has hsb data
		if (!vp.element().bIsValid()) return;	
		
		CoordSys ms2ps = vp.coordSys();
		CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
		elVp = vp.element();
		
		_Element.append(elVp);
		
		nZoneIndex = vp.activeZoneIndex();
		
	}
	else
	{
		int nGroup = sArFloor.find(sShowFloor);
		Group gr = grAllFloors[nGroup];
		
		// get the selected group	

		Group grEl[0];
		grEl = gr.subGroups(false);
		
	// append all elements
		for (int i = 0; i < grEl.length();i++)
		{
			PLine pl;
			Element el = grEl[i].elementLinked();	
			_Element.append(el);
		}
	}

/*
CoordSys coordvp = vp.coordSys();
Vector3d VecY = coordvp.vecY();
Vector3d VecX = coordvp.vecX();
Vector3d VecZ = coordvp.vecZ();

if (_Element.length()==0) return;
*/

Beam arBmToPack[0];
String arStrDiffer[0];

for (int e=0; e<_Element.length(); e++) {
	Element el = _Element[e];
	String strEl = el.number();

	CoordSys csEl = el.coordSys();
	Vector3d vecSort = csEl.vecX();

	Beam arBm[] = vecSort.filterBeamsPerpendicularSort(el.beam());
	
	
	for (int b=0; b<arBm.length(); b++)
	{
		if (arBm[b].solidLength()<dMinLength)
			continue;
			
		String strDiffer = strEl;
		arBmToPack.append(arBm[b]);
		int typeBm = arBm[b].type();
		if ((typeBm==_kSFJackOverOpening) || (typeBm==_kSFJackUnderOpening))
			strDiffer = strDiffer + "_jack";
		arStrDiffer.append(strDiffer);
	}

	//for (int b=0; b<arBm.length(); b++) {
	//	arBmToPack.append(arBm[b]);
	//	arStrDiffer.append(strEl);
	//}
	
	//if (e==0) {
	//	vecMove = _Pt0-csEl.ptOrg();
	//}
}




//Display
Display dpTitle(nTitleColor);
dpTitle.addViewDirection(_ZW);
dpTitle.dimStyle(sDimStyle);
Display dpHeader(nHeaderColor);
dpHeader.dimStyle(sDimStyle);
dpHeader.addViewDirection(_ZW);
Display dpLine(nLineColor);
dpLine.addViewDirection(_ZW);
int nNumberOfColumns=6;
//Create table-entries
//Row index
int nRowIndex = 0;
//Row height
double dRowHeight = 1.5 * dpHeader.textHeightForStyle("Optimized width", sDimStyle);

//Column width
// now taken from array TH 20.05.2008
//double dColumnWidth = 1.25 * dpHeader.textLengthForStyle("Description of Beam", sDimStyle);

//dWidthOfColumn[i]
//Draw header of table
dpLine.draw( PLine(_Pt0 + _YW * 2 * dRowHeight, _Pt0 + _XW * dTotalWidth + _YW * 2 * dRowHeight) );
dpTitle.textHeight(1. * dRowHeight);
String sTitle =T("|Packs Detail Table|");
if (nMode == 0)
	sTitle =sTitle + " " + sShowFloor;
dpTitle.draw( sTitle , _Pt0 + _XW * .5 * dTotalWidth  + _YW * dRowHeight, _XW, _YW, 0, 0);
dpLine.draw( PLine(_Pt0, _Pt0 + _XW * dTotalWidth ) );
PLine plColumnBorder(_Pt0, _Pt0 + _YW * 2 * dRowHeight);
dpLine.draw(plColumnBorder);
plColumnBorder.transformBy(_XW * dTotalWidth );
dpLine.draw(plColumnBorder);
//Draw column-names of table
	Point3d ptTxt = _Pt0 - _YW * nRowIndex * dRowHeight - _YW * .5 * dRowHeight;
	int nC = -1;
	ptTxt.transformBy(_XW*(.5*dWidthOfColumn[0]));

	dpHeader.draw(T("|Pack Stud Type|"), ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));

	dpHeader.draw(T("|Sizes of Stud|"), ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));
ptTxt.vis(3);	
	dpHeader.draw(T("|Length of Stud|"), ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));

	dpHeader.draw(T("|Length of Sup. Beam|"),  ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));

	dpHeader.draw(T("|Number of Packs|"),  ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));

	dpHeader.draw(T("|Description of Beam|"),  ptTxt, _XW, _YW, 0, 0);

plColumnBorder = PLine(_Pt0, _Pt0 - _YW * dRowHeight);
dpLine.draw(plColumnBorder);
for( int i=0;i<nNumberOfColumns;i++ ){
	plColumnBorder.transformBy(_XW * dWidthOfColumn[i]);
	dpLine.draw(plColumnBorder);
}

nRowIndex++;

//Arrays to store the information to be shown
Plane pln(_Pt0, _ZW);
int nPosnum[0];
//PlaneProfile ppAllPackShapes[0];
double dWidth[0];
double dHeight[0];
double dWidth2[0];
double dHeight2[0];
double dLen[0];
double dSBLen[0];
int nQty[0];
String sDescription[0];
EntityCollection arBmAllPacks[0];
Point3d ptOrgBm[0];
//int bSupportingPack[0];


// EntityCollection arBeamPacks[] = Beam().composeBeamPacks(arBmToPack);
EntityCollection arBeamPacks[] = Beam().composeBeamPacks(arBmToPack,arStrDiffer);

int nNrOfRows = 0;

for (int i=0; i<arBeamPacks.length(); i++) {
	EntityCollection beamPack = arBeamPacks[i];
	Beam arBeam[] = beamPack.beam();
	if (arBeam.length()<1) continue;
	//reportMessage("\n"+i+": #beams - posnum: "+arBeam.length() + " - "+beamPack.posnum());
	
	
	int nLocation = nPosnum.find(beamPack.posnum(), -1);
	if (nLocation == -1)
	{
		//int bSupportBeam=FALSE;
		//for (int b=0; b<arBeam.length(); b++)
		//{
		//	int typeBm = arBeam[b].type();
		//		if (typeBm==_kSFSupportingBeam && arBeam.length()>1)
		//			bSupportBeam=TRUE;
		//}
		nPosnum.append(beamPack.posnum());
		arBmAllPacks.append(beamPack);
		double dWidthProv=0;
		double dHeightProv=0;
		double dWidthProv2=0;
		double dHeightProv2=0;
		String sDescriptionProv;
		double dLengthProv=arBeam[0].dL();
		nQty.append(1);
		ptOrgBm.append(arBeam[0].ptCen());
		double dLenSBProv=0;
		int nTypesUsed[0];
		int nStored=FALSE;
		for (int b=0; b<arBeam.length(); b++)
		{
			Beam bm = arBeam[b];
			double dLengthNewBm=bm.dL();
			if (dLengthNewBm>dLengthProv)
				dLengthProv=dLengthNewBm;
			if (bm.dW()>dWidthProv)
			{
				dWidthProv=bm.dW();
				dHeightProv=bm.dH();
				nStored=TRUE;
			}
			
			if (nStored && (bm.dH()!=dHeightProv || bm.dW()!=dWidthProv))
			{
				dWidthProv2=bm.dW();
				dHeightProv2=bm.dH();
			}

			int typeBm = bm.type();
			if (typeBm==_kSFSupportingBeam)
				dLenSBProv=dLengthNewBm;
				
			if (nTypesUsed.find(typeBm, -1)==-1)
			{
				sDescriptionProv=sDescriptionProv + _BeamTypes[typeBm] + " ";
				nTypesUsed.append(typeBm);
			}
		}
		
		//Append the information to the arrays
		sDescription.append(sDescriptionProv);
		dWidth.append(dWidthProv);
		dWidth2.append(dWidthProv2);
		dHeight.append(dHeightProv);
		dHeight2.append(dHeightProv2);
		dLen.append(dLengthProv);
		dSBLen.append(dLenSBProv);
		//bSupportingPack.append(bSupportBeam);
		
		//Append the information for the sorting
		String sSizes=dWidthProv+"x"+dHeightProv;
		if (dWidthProv2!=0)
		{
			sSizes=sSizes+"  "+dWidthProv2+"x"+dHeightProv2;
		}

		//Sizes of Stud
		arSPrimarySort.append(sSizes);
		arSSecondarySort.append(sSizes);
		//Length of Stud
		if (dLengthProv<100)
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";00"+dLengthProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";00"+dLengthProv; 
		}
		else if (dLengthProv<1000)
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";0"+dLengthProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";0"+dLengthProv; 
		}else
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";"+dLengthProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";"+dLengthProv; 
		}
		
		//Length Suporting Beam
		if (dLenSBProv<100)
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";00"+dLenSBProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";00"+dLenSBProv;
		}
		else if (dLenSBProv<1000)
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";0"+dLenSBProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";0"+dLenSBProv;
		}else
		{
			arSPrimarySort[nNrOfRows] = arSPrimarySort[nNrOfRows]+";"+dLenSBProv;
			arSSecondarySort[nNrOfRows] = arSSecondarySort[nNrOfRows]+";"+dLenSBProv;
		}

		nNrOfRows++;	
	}
	else
	{
		nQty[nLocation]++;
	}
}





//Time to sort
for(int i=0;i<nNrOfRows;i++){
	arSPrimarySort[i]  = arSPrimarySort[i] + ";" + 1;
	arSPrimarySort[i] = arSPrimarySort[i].token(nPrimarySortKey);
	arSSecondarySort[i]  = arSSecondarySort[i] + ";" + 1;
	arSSecondarySort[i] = arSSecondarySort[i].token(nSecondarySortKey);
}

String sSort;
int nSort;
double dSort;
EntityCollection eSort;
Point3d pSort;

for(int s1=1;s1<nNrOfRows;s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arSSecondarySort[s11] > arSSecondarySort[s2];
		if( bAscending ){
			bSort = arSSecondarySort[s11] < arSSecondarySort[s2];
		}
		if( bSort ){
			sSort = arSPrimarySort[s2];		arSPrimarySort[s2] = arSPrimarySort[s11];			arSPrimarySort[s11] = sSort;
			sSort = arSSecondarySort[s2];	arSSecondarySort[s2] = arSSecondarySort[s11];	arSSecondarySort[s11] = sSort;

			nSort = nPosnum[s2];				nPosnum[s2] = nPosnum[s11];					nPosnum[s11] = nSort;
			dSort = dWidth[s2];				dWidth[s2] = dWidth[s11];						dWidth[s11] = dSort;
			dSort = dHeight[s2];				dHeight[s2] = dHeight[s11];						dHeight[s11] = dSort;
			dSort = dWidth2[s2];				dWidth2[s2] = dWidth2[s11];						dWidth2[s11] = dSort;
			dSort = dHeight2[s2];				dHeight2[s2] = dHeight2[s11];					dHeight2[s11] = dSort;
			dSort = dLen[s2];					dLen[s2] = dLen[s11];								dLen[s11] = dSort;
			dSort = dSBLen[s2];				dSBLen[s2] = dSBLen[s11];						dSBLen[s11] = dSort;
			nSort = nQty[s2];					nQty[s2] = nQty[s11];								nQty[s11] = nSort;
			sSort = sDescription[s2];			sDescription[s2] = sDescription[s11];			sDescription[s11] = sSort;
			eSort = arBmAllPacks[s2];		arBmAllPacks[s2] = arBmAllPacks[s11];			arBmAllPacks[s11] = eSort;
			pSort = ptOrgBm[s2];				ptOrgBm[s2] = ptOrgBm[s11];						ptOrgBm[s11] = pSort;
			//nSort = bSupportingPack[s2];		bSupportingPack[s2] = bSupportingPack[s11];	bSupportingPack[s11] = nSort;

			s11=s2;
		}
	}
}
for(int s1=1;s1<nNrOfRows;s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arSPrimarySort[s11] > arSPrimarySort[s2];
		if( bAscending ){
			bSort = arSPrimarySort[s11] < arSPrimarySort[s2];
		}
		if( bSort ){
			sSort = arSPrimarySort[s2];		arSPrimarySort[s2] = arSPrimarySort[s11];			arSPrimarySort[s11] = sSort;
			sSort = arSSecondarySort[s2];	arSSecondarySort[s2] = arSSecondarySort[s11];		arSSecondarySort[s11] = sSort;

			nSort = nPosnum[s2];				nPosnum[s2] = nPosnum[s11];					nPosnum[s11] = nSort;
			dSort = dWidth[s2];				dWidth[s2] = dWidth[s11];						dWidth[s11] = dSort;
			dSort = dHeight[s2];				dHeight[s2] = dHeight[s11];						dHeight[s11] = dSort;
			dSort = dWidth2[s2];				dWidth2[s2] = dWidth2[s11];						dWidth2[s11] = dSort;
			dSort = dHeight2[s2];				dHeight2[s2] = dHeight2[s11];					dHeight2[s11] = dSort;
			dSort = dLen[s2];					dLen[s2] = dLen[s11];								dLen[s11] = dSort;
			dSort = dSBLen[s2];				dSBLen[s2] = dSBLen[s11];						dSBLen[s11] = dSort;
			nSort = nQty[s2];					nQty[s2] = nQty[s11];								nQty[s11] = nSort;
			sSort = sDescription[s2];			sDescription[s2] = sDescription[s11];			sDescription[s11] = sSort;
			eSort = arBmAllPacks[s2];		arBmAllPacks[s2] = arBmAllPacks[s11];			arBmAllPacks[s11] = eSort;
			pSort = ptOrgBm[s2];				ptOrgBm[s2] = ptOrgBm[s11];						ptOrgBm[s11] = pSort;
			//nSort = bSupportingPack[s2];		bSupportingPack[s2] = bSupportingPack[s11];	bSupportingPack[s11] = nSort;

			s11=s2;
		}
	}
}

for (int i=0; i<nPosnum.length(); i++)
{
	//Upper left corner of row
	Point3d ptRow = _Pt0 - _YW * nRowIndex * dRowHeight;
	//Create PLine to draw as border of the row
	PLine plRowBorder(ptRow, ptRow + _XW * dTotalWidth);
	
	
	//Row border
	dpLine.draw(plRowBorder);
	//Column borders
	plColumnBorder.transformBy(-_XW * dTotalWidth - _YW * dRowHeight);
	dpLine.draw(plColumnBorder);
	for( int i=0;i<nNumberOfColumns;i++ ){
		plColumnBorder.transformBy(_XW * dWidthOfColumn[i]);
		dpLine.draw(plColumnBorder);
	}			
	//Display of the arrays o ptRow	
	Point3d ptTxt = ptRow - _YW * .5 * dRowHeight;
	
	Beam arBeam[] = arBmAllPacks[i].beam();
	Point3d ptCenterPackAll[0];
	Point3d ptCenterPack;
	for (int b=0; b<arBeam.length(); b++)
	{
		ptCenterPackAll.append(arBeam[b].ptCen());
	}
	ptCenterPack.setToAverage(ptCenterPackAll);
	for (int b=0; b<arBeam.length(); b++)
	{
		Beam bm = arBeam[b];
		Body bd = bm.envelopeBody();
		CoordSys cs;

		if (arBeam.length()>1 && nMode)
		{
			cs.setToAlignCoordSys(ptCenterPack, elVp.vecX(), elVp.vecZ(), elVp.vecY(), ptTxt + _XW * 0.5 * dWidthOfColumn[0], _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));//+ _YW * 0.1 * dRowHeight
		}
		else
		{
			cs.setToAlignCoordSys(ptCenterPack, bm.vecY(), bm.vecZ(), bm.vecX(), ptTxt + _XW * 0.5 * dWidthOfColumn[0], _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));//+ _YW * 0.1 * dRowHeight
		}
		bd.transformBy(cs);

		//if (bSupportingPack[i])
		//{
			Plane plnZ(ptTxt, _ZW);
			PlaneProfile pp = bd.shadowProfile(plnZ);
			PLine plAll[]=pp.allRings();
			if (plAll.length()>0 && bm.dW()>U(dPackSize))
			{
				Point3d ptVertex[]=plAll[0].vertexPoints(TRUE);
				if (ptVertex.length()>2)
				{
				 	Point3d ptStart1,ptStart2,ptEnd1,ptEnd2;
					double dDistance1, dDistance2;
 					PLine plDiag1, plDiag2;
  					for(int j=0; j<ptVertex.length()-1;j++)
					{
			  		 	for(int k=j+1; k<ptVertex.length();k++)
						{
			   				if((ptVertex[j]-ptVertex[k]).length()>dDistance1)
			   				{
			     					dDistance1=(ptVertex[j]-ptVertex[k]).length();
								ptStart1=ptVertex[j];
			     					ptEnd1=ptVertex[k];
			   				}
							else
							{
								if((ptVertex[j]-ptVertex[k]).length()>dDistance2)
								{
									dDistance2=(ptVertex[j]-ptVertex[k]).length();
									ptStart2=ptVertex[j];
			     						ptEnd2=ptVertex[k];
								}
							}
			  			}
			 		}
  					
					LineSeg ls1(ptStart2, ptEnd2);
					dp.draw(ls1);
					int typeBm = bm.type();
					if (typeBm==_kSFSupportingBeam)
					{
						LineSeg ls2(ptStart1, ptEnd1);
						dp.draw(ls2);
					}
					//if (bm.dL()<dLen[i]) //Replace with the lines below
					//{
					//	LineSeg ls2(ptStart1, ptEnd1);
					//	dp.draw(ls2);
					//}
				}
			}
		//}
		if (bm.dW()<U(dPackSize))
		{
			//Plane plnZ(ptTxt, _ZW);
			//PlaneProfile pp = bd.getSlice(plnZ);
			PLine plAll[]=pp.allRings();
			Hatch hatch("LINE",U(1));
			hatch.setAngle(45);
			dp.draw(pp, hatch);
		}
		dp.draw(pp);
	}

	//PLine plPlaneProfile[]=ppAllPackShapes[i].allRings();
	//for (int j=0; j<plPlaneProfile.length(); j++)
	//{
		//dpHeader.draw(plPlaneProfile[j]);
	//}
	//dpHeader.draw(nPosnum[i], ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
	
	String sSizes=dWidth[i]+"x"+dHeight[i];
	if (dWidth2[i]!=0)
	{
		sSizes=sSizes+"  "+dWidth2[i]+"x"+dHeight2[i];
	}
	
	nC = 0;
	ptTxt.transformBy(_XW*(.5*dWidthOfColumn[0]+dWidthOfColumn[1]));

	dpHeader.draw(sSizes, ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));
	
	dpHeader.draw(dLen[i], ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));
	
	if (dSBLen[i]!=0)
		dpHeader.draw(dSBLen[i], ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));
	
	dpHeader.draw(nQty[i], ptTxt, _XW, _YW, 0, 0);
	nC++;	ptTxt.transformBy(_XW*.5*(dWidthOfColumn[nC]+dWidthOfColumn[nC+1]));
	
	dpHeader.draw(sDescription[i], ptTxt, _XW, _YW, 0, 0);
	
	//Transform row border and Increase row-index
	plRowBorder.transformBy(-_YW * dRowHeight);
	nRowIndex++;
}

//Border of last row
if( nRowIndex > 0 ){
	dpLine.draw(PLine(_Pt0 - _YW * nRowIndex * dRowHeight, _Pt0 - _YW * nRowIndex * dRowHeight + _XW * dTotalWidth));
}




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`)(()KJXBM[>*2:>5PD<<:EF=B<``#DDGC%;G_``@G
MC#_H5-<_\%TW_P`31X$_Y*'X:_["MK_Z-6N?H`Z#_A!/&'_0J:Y_X+IO_B:/
M^$$\8?\`0J:Y_P""Z;_XFN?HH`Z#_A!/&'_0J:Y_X+IO_B:/^$$\8?\`0J:Y
M_P""Z;_XFN?HH`Z#_A!/&'_0J:Y_X+IO_B:/^$$\8?\`0J:Y_P""Z;_XFN?H
MH`Z#_A!/&'_0J:Y_X+IO_B:/^$$\8?\`0J:Y_P""Z;_XFN?HH`Z#_A!/&'_0
MJ:Y_X+IO_B:/^$$\8?\`0J:Y_P""Z;_XFN?HH`Z#_A!/&'_0J:Y_X+IO_B:/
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
M_@FA_P#DJM7P_;>%EU%A;Z[JWF-$P`ETB(`].F+KKW^@-97_``D.E_\`0F:'
M_P!_KW_Y(J6#Q58VSEX/".BQL5*DK/>C@_\`;Q45(\T'$SJPYX.*ZG:M#H#7
M*)]LU;:K9\TZ;"1T/3_2,@\XZ>OUKA?L?@__`*#NN?\`@FA_^2JT3\0`2I/A
M;1/E.1A[P?\`M?FL[_A(=+_Z$S0_^_U[_P#)%88:C*E>]OE?]3GPF'E1OS6Z
M;7\^X?8_!_\`T'=<_P#!-#_\E5L>&[;PW'J%XUAJNJSW0TK4=D<^F1Q(W^AS
M9RPG8CC/\)]..M8__"0Z7_T)FA_]_KW_`.2*DB\5VUJ)VLO"^C6D\MO-;^?'
M)=LR++&T;$!YV7.USU!KJ.PYNBBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
$@#__V:*`
`







#End
