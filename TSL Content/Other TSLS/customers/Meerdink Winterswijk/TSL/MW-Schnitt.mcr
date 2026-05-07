#Version 8
#BeginDescription
TSL zum Beschriften von verschiedenen Höhenpunkten im Schnitt



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U( 1, "mm");

int x,y,b;
PropInt pnFaText( 0, 2, "Farbe Text");
PropInt pnFaLinien( 1, 1, "Farbe Linien");
PropInt pnTextHeight( 2, 50, "Texthöhe");
PropInt pnPraefixHeight( 3, 50, "Texthöhe Vorzeichen");
String sEH[] = {"m", "cm", "mm"};
PropString psEH( 0, sEH, "Einheiten");
PropDouble pdSkal (0, 1, "Skalierung");
PropString psBem (1, _DimStyles, "Bemaßungsstil");
String sNull[]= { "Nein", "Ja"};
PropString psNullP (2, sNull, "Nullpunkt ausblenden");
PropString psSufix ( 3, "", "Sufix");


if (_bOnInsert) {
	Point3d ptAnf;
	_PtG.append( ptAnf);
	 _PtG[0] = getPoint("Punkt wählen");
	Point3d ptLast = _PtG[0];

	while (1) {
		PrPoint ssP2("Punkt wählen",ptLast);
		if (ssP2.go()==_kOk) {
			ptLast = ssP2.value();
		_PtG.append(ptLast);
		}
		else { // no proper selection
			break; // out of infinite while
		}
	}
	return;
}

// add special context menu action to trigger the regeneration of the constuction
String sTriggerAddPoint = T("Add point");
addRecalcTrigger(_kContext, sTriggerAddPoint);
String sTriggerRemovePoint = T("Remove point");
addRecalcTrigger(_kContext, sTriggerRemovePoint);

if( _kExecuteKey==sTriggerAddPoint ){
	_PtG.append(getPoint(T("Select a point to add")));
}

if( _kExecuteKey==sTriggerRemovePoint ){
	Point3d ptToRemove = getPoint(T("Select a point to remove"));
	
	Point3d arPtTmp[0];
	for( int i=0;i<_PtG.length();i++ ){
		Point3d pt = _PtG[i];
		if( Vector3d(pt - (ptToRemove + _ZU * _ZU.dotProduct(pt - ptToRemove))).length() > U(5) ){
			arPtTmp.append(pt);
		}
	}
	
	_PtG.setLength(0);
	_PtG.append(arPtTmp);
}

reportMessage ( _PtG.length());

Display dPLine( pnFaLinien);
Display dText ( pnFaText);
Display dPraefix ( pnFaText);

dText.dimStyle( psBem);
dText.textHeight( pnTextHeight);
dPraefix.textHeight( pnPraefixHeight);
int nEh = 0;
if ( psEH == "m")  nEh = 1000;
if ( psEH == "cm")  nEh = 10;
if ( psEH == "mm")  nEh = 1;


double dLinHohe, dLinBreite, dLinBreite2, dTextAbstX, dTextAbstY;
dLinHohe = U( 300)* pdSkal;
dLinBreite = U(500) * pdSkal;
dLinBreite2 = U(100) * pdSkal;
dTextAbstX = U(50);
dTextAbstY = U(150) * pdSkal;

for ( int i = 0; i < _PtG.length(); i ++){
	double dWert;
	PLine plSym (_ZW);
	Point3d ptText, ptHilfe;
	String sPraefix, sSuffix;
	
	plSym.addVertex( _PtG[i] + dLinHohe*_YU);
	plSym.addVertex( _PtG[i]);
	plSym.addVertex( _PtG[i] - dLinBreite2*_XU + dLinBreite2*_YU);
	plSym.addVertex( _PtG[i] + dLinBreite*_XU + dLinBreite2*_YU);
	
	ptHilfe = Line( _PtG[i], _XW).closestPointTo( _PtG[0]);
	dWert = (_PtG[0] - ptHilfe).length();
	ptText = _PtG[i] + dTextAbstX*_XU + dTextAbstY*_YU;
	
	int nNull = 0;
	if ( dWert == 0 ){
		sPraefix = "%%p "; 
		sSuffix = psSufix;
		if ( psNullP == "Ja")  nNull = 1;
	}
	if ( _PtG[i].Y() < _PtG[0].Y())  sPraefix = "- ";
	if ( _PtG[i].Y() > _PtG[0].Y())  sPraefix = "+ ";

	if ( nNull == 0){
		dPLine.draw( plSym);	
		String sText, sDimSty;
		sText.formatUnit( dWert / nEh,  psBem);
		dPraefix.draw( sPraefix, ptText - U(100)* _XU, _XU, _YU, -1, 1);
		dText.draw( sText + sSuffix , ptText, _XU, _YU, 1, 1);
	}
}



#End
#BeginThumbnail




#End
