#Version 7
#BeginDescription
Tsl to implement foam

"min. Distance"                 -> minimal distance between studs; 
"max. control height for openings"   -> top point of a control body on each stud. if this body has a intersection with a opening the foam wont be inserted

CHG   -    23.01.2007       -> flat studs now implemented; now the TSL is searching for studs with a perpendicular vertor to element X direction
                  24.01.2007       -> control body for openings extended; body height will be controled by PropDouble[1]


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords Element;Foam;Master
#BeginContents
Unit ( 1, "mm");

PropDouble pdContLength( 0, U(100), "min. Distance");
PropDouble pdOHeight( 1, U(200), "max. control height for openings");

if (_bOnInsert) {
	_Element.append(getElement());
	return;
}

Element elToUse = _Element[0];
_Pt0 = elToUse.ptOrg();
_Pt0.vis(4);
Vector3d vecElX = elToUse.vecX();
Vector3d vecElY = elToUse.vecY();
Vector3d vecElZ = elToUse.vecZ();

Beam bmAll[] = elToUse.beam();
Beam bmFilteredXDir[] = vecElX.filterBeamsParallel( bmAll);

if ( bmFilteredXDir.length() == 0) eraseInstance();

Beam bmBottom = bmFilteredXDir[0];

Beam bmTop = bmFilteredXDir[0];
for ( int i = 0; i < bmFilteredXDir.length(); i++){
	if ( bmFilteredXDir[i].ptCen().Z() < bmBottom.ptCen().Z()) bmBottom = bmFilteredXDir[i];
	if ( bmFilteredXDir[i].ptCen().Z() > bmBottom.ptCen().Z()) bmTop = bmFilteredXDir[i];
}
Beam bmSort[] = vecElX.filterBeamsPerpendicularSort( bmAll);

Display dp1(3);
dp1.textHeight( U(50));
Beam bmTCon[0];
for ( int i = 0; i < bmSort.length(); i++){
	if ( bmSort[i].hasTConnection( bmBottom, U(1), TRUE)){
		if ( bmSort[i].coordSys().vecY().isParallelTo( vecElX)){
			bmTCon.append ( bmSort[i]);		
		}
	}
}
String sTslName = "SP4-Foam_Slave";
TslInst tslAtt[] = elToUse.tslInstAttached();
for ( int i =0; i < tslAtt.length(); i++){
	if ( tslAtt[i].scriptName() == sTslName) tslAtt[i].dbErase();
}
Opening opInWall[] = elToUse.opening();
Body bdOpening[0];
for ( int i = 0; i < opInWall.length(); i++){
	PLine plOpShape = opInWall[i].plShape();
	Body bdLoop ( plOpShape, vecElZ*U(500), 0);
	bdOpening.append( bdLoop);
}
for ( int i = 0; i < (bmTCon.length()-1); i++){
	Point3d ptLoop1 = Line( bmTCon[i].ptCen() + vecElX*(bmTCon[i].dW()/2), vecElY).closestPointTo( bmBottom.ptCen());
	ptLoop1 = Line( ptLoop1, vecElZ).closestPointTo( bmBottom.ptCen());
	Point3d ptLoop2 = Line( bmTCon[i+1].ptCen() - vecElX*(bmTCon[i].dW()/2), vecElY).closestPointTo( bmBottom.ptCen());
	ptLoop2 = Line( ptLoop2, vecElZ).closestPointTo( bmBottom.ptCen());
	
	double dLength = (ptLoop1 - ptLoop2).length();
	Point3d ptCheck = ptLoop1 + vecElX*(dLength/2);
	Body bdCheck ( ptCheck, ptCheck + vecElY*pdOHeight, pdContLength - U(10));
	for ( int c = 0; c < bdOpening.length(); c++){
		if ( bdOpening[c].hasIntersection( bdCheck)) dLength = 0;
	}
	bmTCon[i].coordSys().vis();
	if ( dLength >= pdContLength){
		String sText = i;
		dp1.draw( sText, bmTCon[i].ptCen(), vecElX, vecElY, 0,0);


		Beam arTslBeam[0];
		Point3d ptarTslPoints[0];
		int narTslInt[0];
		String sarTslString[0];
		double darTslDouble[0];
		Entity arTslEntity[0];
		
		Map mpTSL;
		mpTSL.setEntity( "BMBOTTOM", bmBottom);
		mpTSL.setEntity( "BMTOP", bmTop);
		mpTSL.setEntity( "BMFIRST", bmTCon[i]);
		mpTSL.setEntity( "BMLAST", bmTCon[i+1]);
		
		arTslEntity.append( elToUse);
		arTslBeam.append( bmBottom);
		ptarTslPoints.append( ptLoop1 + vecElX*(dLength/2));
		
		TslInst TSL;
		TSL.dbCreate( sTslName, vecElX, vecElY, arTslBeam, arTslEntity, ptarTslPoints, narTslInt, darTslDouble, sarTslString, 1, mpTSL);
	}
}

//eraseInstance();
assignToElementGroup( elToUse, 1, 0, 'T');




#End
#BeginThumbnail





#End
