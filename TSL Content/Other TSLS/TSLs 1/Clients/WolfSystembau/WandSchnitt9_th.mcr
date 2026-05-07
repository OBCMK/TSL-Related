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
U(1,"mm");
PropDouble dSectionHeight(0,U(5000),T("Section Height"));

	
	// on insert (wird nur ausgeführt wenn das TSL manuell ausgeführt wird und nicht als Subfunktion aufgerufen wird)
if (_bOnInsert)
{
	_Element.append(getElement());
	_Pt0 = getPoint();
	_PtG.append(getPoint());
  	return; 							//beendet _bOnInsert und beginnt gleich mit dem 2. Durchlauf
}
	
// declare standards
	Element 			elChosen = _Element[0];	
	if (!elChosen.bIsValid()) return;

	CoordSys			csElement;
	Vector3d 			vecXElement, vecYElement ,vecZElement;
	Point3d 			ptElementOrg;


	csElement = elChosen.coordSys();  		//Koordinatensystem der Dachfläche setzen, da jede Dachfläche ein eigenes Koordinatensystem hat
	ptElementOrg = csElement.ptOrg();		ptElementOrg.vis(5);//pt0 auf den Basispunkt des Koordinatensystem der DFL setzen
	vecXElement = csElement.vecX();			//Vectoren auf des Koordinatensystem der DFL setzen
	vecYElement = csElement.vecY();
	vecZElement = csElement.vecZ();


// Element Zentrum u. Dicke der Zone0 finden (für Bemassungsabstände)
	PLine 				plElementOutLine;
	Point3d			ptArrElementVertex[0], ptElementAverage;
	plElementOutLine = elChosen.plOutlineWall();
	ptArrElementVertex.append(plElementOutLine.vertexPoints(0)); 
	ptElementAverage.setToAverage(ptArrElementVertex);
	ptElementAverage.vis(6);
	
	

// assigning
	assignToElementGroup(elChosen , TRUE, 0, 'E');

	_Pt0.setZ(ptElementOrg.Z());
	_PtG[0].setZ(ptElementOrg.Z());
	
	// vector of section
	Vector3d				vecCutDirection;
	vecCutDirection = _PtG[0] - _Pt0;
	
// Schnittlinie immer rechtwinkelig zum Element
	reportMessage("\n" + "Abstand: " + vecXElement.dotProduct(vecCutDirection));
	_PtG[0] = _PtG[0] + vecXElement.dotProduct(vecCutDirection) * -vecXElement;
	//vecCutDirection.vis(_PtG[0], 2);

// section body
	Body 					bdSection(_Pt0, vecCutDirection,  vecYElement, 
							vecCutDirection.crossProduct(vecYElement), 
							vecCutDirection.dotProduct(_PtG[0] - _Pt0), 
							dSectionHeight, U(0.1), 1,1,0);

// section pline
	PLine 					pl0(vecYElement);
	pl0.addVertex(_Pt0);
	pl0.addVertex(_PtG[0]);
	
	Display 				dpSectionLine(1);
	dpSectionLine.addHideDirection(vecZElement);
	dpSectionLine.textHeight(50);
	dpSectionLine.draw("K1", _Pt0, _XW, _YW, 0, -1);
	dpSectionLine.draw("K2", _PtG[0], _XW, _YW, 0, 1);
	dpSectionLine.lineType("Strichpunkt");
	dpSectionLine.draw(pl0);

//collect beams and sheets
	Beam 					bmArrAllElement[0];
	Sheet 					shArrZone1[0], shArrZone2[0], shArrZone_1[0];
	
	bmArrAllElement.append(elChosen.beam());

// nur Zonen 1 u. -1 (für Bemassung) --> Darstellung alle
	shArrZone_1.append(elChosen.sheet(-1));
	shArrZone1.append(elChosen.sheet(1));
	shArrZone2.append(elChosen.sheet(2));

// dimpoints
	Point3d				ptArrBeamDim[0], ptArrSheetDim1[0],  ptArrSheetDim2[0], ptArrSheetDim_1[0];

// draw intersecting bodies
	Display 				dpBodiesIntersect(1);
	dpBodiesIntersect.elemZone(elChosen , 0, 'J');
	dpBodiesIntersect.addHideDirection(vecZElement);
	dpBodiesIntersect.addHideDirection(vecYElement);
	Body					bdBeamCollide, bdSheetCollide;

	for (int x = 0; x < bmArrAllElement.length(); x++)
	{
		bdBeamCollide = bmArrAllElement[x].realBody();
		bdBeamCollide.intersectWith(bdSection);
		ptArrBeamDim.append(bdBeamCollide.extremeVertices(vecYElement));
		dpBodiesIntersect.color(bmArrAllElement[x].color());
		dpBodiesIntersect.draw(bdBeamCollide);
	}

// OBER- U. UNTERGURT (höchster u. niedrigster Punkt)
	//for (int i = 0; i < ptArrBeamDim.length(); i++)
	//	dimBeams.append(ptArrBeamDim[i]);
	Point3d				ptArrBeamSorted[0], ptLowest, ptHighest;
	ptArrBeamSorted = Line(ptElementOrg, vecYElement).orderPoints(ptArrBeamDim);
	ptLowest = ptArrBeamSorted[0];
	ptHighest = ptArrBeamSorted[ptArrBeamSorted.length() -1];
	
	
	double					dbElementThickness;
	dbElementThickness = bmArrAllElement[0].dD(vecZElement);
	reportMessage("\n" + "ElementDicke: " + dbElementThickness);


// SHEETS BEMASSEN
	Display		dpSheetsZone1(1);
	dpSheetsZone1.dimStyle("hsbLayout1"); // specify dimensionstyle to use
	dpSheetsZone1.addHideDirection(vecZElement);
	dpSheetsZone1.addHideDirection(vecYElement);
	Display		dpSheetsZone2(1);
	dpSheetsZone2.dimStyle("hsbLayout1"); // specify dimensionstyle to use
	dpSheetsZone2.addHideDirection(vecZElement);
	dpSheetsZone2.addHideDirection(vecYElement);
	Display		dpSheetsZone_1(1);
	dpSheetsZone_1.dimStyle("hsbLayout1"); // specify dimensionstyle to use
	dpSheetsZone_1.addHideDirection(vecZElement);
	dpSheetsZone_1.addHideDirection(vecYElement);


// Zone -1
	for (int i = 0; i < shArrZone_1.length(); i++)
	{
		bdSheetCollide = shArrZone_1[i].realBody();
		bdSheetCollide.intersectWith(bdSection);
		ptArrSheetDim_1.append(bdSheetCollide.extremeVertices(vecYElement));
		ptArrSheetDim_1.append(ptLowest);
		ptArrSheetDim_1.append(ptHighest);
		dpSheetsZone_1.color(shArrZone_1[i].color());
		dpSheetsZone_1.draw(bdSheetCollide);
	}
	DimLine 		lnSheetZone_1(ptArrSheetDim_1[0] - 250 * vecZElement, -vecYElement, vecZElement);
	Dim			dimSheetZone_1(lnSheetZone_1, ptArrSheetDim_1[0],  ptArrSheetDim_1[1]);

	for (int i = 0; i < ptArrSheetDim_1.length(); i++)
		dimSheetZone_1.append(ptArrSheetDim_1[i]);
	dpSheetsZone_1.draw(dimSheetZone_1);

	
// Zone1
	for (int i = 0; i < shArrZone1.length(); i++)
	{
		bdSheetCollide = shArrZone1[i].realBody();
		bdSheetCollide.intersectWith(bdSection);
		ptArrSheetDim1.append(bdSheetCollide.extremeVertices(vecYElement));
		ptArrSheetDim1.append(ptLowest);
		ptArrSheetDim1.append(ptHighest);
		dpSheetsZone1.color(shArrZone1[i].color());
		dpSheetsZone1.draw(bdSheetCollide);
	}
	ptArrSheetDim1 = Line(_Pt0, vecYElement).orderPoints(ptArrSheetDim1);

	DimLine 		lnSheetZone1(ptArrSheetDim1[0] + 200 * vecZElement, -vecYElement, vecZElement);
	Dim			dimSheetZone1(lnSheetZone1, ptArrSheetDim1[0],  ptArrSheetDim1[1]);
	for (int i = 0; i < ptArrSheetDim1.length(); i++)
		dimSheetZone1.append(ptArrSheetDim1[i]);
	dpSheetsZone1.draw(dimSheetZone1);


// Zone2
if (shArrZone2.length()>0){
	for (int i = 0; i < shArrZone2.length(); i++)
	{
		bdSheetCollide = shArrZone2[i].realBody();
		bdSheetCollide.intersectWith(bdSection);
		ptArrSheetDim2.append(bdSheetCollide.extremeVertices(vecYElement));
		ptArrSheetDim2.append(ptLowest);
		ptArrSheetDim2.append(ptHighest);
		dpSheetsZone2.color(shArrZone2[i].color());
		dpSheetsZone2.draw(bdSheetCollide);
	}
	ptArrSheetDim2 = Line(_Pt0, vecYElement).orderPoints(ptArrSheetDim2);

	DimLine 		lnSheetZone2(ptArrSheetDim2[0] + 450 * vecZElement, -vecYElement, vecZElement);
	Dim			dimSheetZone2(lnSheetZone2, ptArrSheetDim2[0],  ptArrSheetDim2[1]);
	for (int i = 0; i < ptArrSheetDim2.length(); i++)
		dimSheetZone2.append(ptArrSheetDim2[i]);
	dpSheetsZone2.draw(dimSheetZone2);


}
	//for(int i = 0; i < ptArrSheetDim1.length(); i++)
	//	ptArrSheetDim1[i].vis(1);
/*
// BEAMS BEMASSEN
	Display		dpBeamDim(1);
	dpBeamDim.dimStyle("hsbLayout1");
	dpBeamDim.addHideDirection(vecZElement);
	dpBeamDim.addHideDirection(vecYElement);

	DimLine 		lnBeam(ptArrBeamDim[0] + 350 * vecZElement, -vecYElement, vecZElement);
	Dim			dimBeams(lnBeam, ptArrBeamDim[0],  ptArrBeamDim[1]);
	for (int i = 0; i < ptArrBeamDim.length(); i++)
		dimBeams.append(ptArrBeamDim[i]);
	dpBeamDim.draw(dimBeams);
*/






#End
#BeginThumbnail



#End
