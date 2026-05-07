#Version 8
#BeginDescription
BETTAVERSION!!!!!!!!!!!!!!!!!!!!!!!!


Version 1.00         xx.xx.2008          CK          Fertigstellung des Makros
Version 0.90         01.12.2008         CK          Masterpaneelbestimmung verfeinert





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//eraseInstance();
Unit ( 1, "mm");

if (_bOnInsert)
{
	reportNotice("\n\n\nAchtung!!!\n\nDas Makro kann nur mit dem Makro    Stora-Masterpaenel-Auswahl    ausgefuehrt werden!!!!\n\nMakro-Ausfuehrung wird gestoppt!!");
	eraseInstance();
}

String sPath = dwgFullName();
String sFileName = dwgName();
String sCutPath = sPath.left(int(sPath.length()) - int (sFileName.length()+U(4)));

Display dpBlack(0);
Display dpRed(1);
Display dpTextBlack(0);
Display dpDim(0);

String sarJN[] = { "Ja" , "Nein" };
String sarNJ[] = { "Nein" , "Ja" };

PropString psRecalc ( 00, sarNJ, "MP-Sl-Makro aktualisieren?" );
PropString psAVBem ( 01, sarJN, "XL-AV Bemaszung anzeigen?");
PropString psRechtEck ( 02, sarJN, "Masterpanel Rechteck anzeigen?");

PropString psMPVerschoben ( 10, "Nein" , "Systemwert_01 (MP versch)" );  // wird auf Ja gesetzt wenn das Masterpanel verschoben wird
psMPVerschoben.setReadOnly(TRUE);
PropString psCPVerschoben ( 11, "Nein" , "Systemwert_02 (CP versch)" );  // wird auf Ja gesetzt wenn die Childpanels verschoben wurden
psCPVerschoben.setReadOnly(TRUE);
PropInt pnArtDesMP ( 00, 00, "Systemwert_03 (Art des MP)");  // Angabe ob das MP liegt oder steht 1== Liegend 2== Stehend
pnArtDesMP.setReadOnly(TRUE);
PropDouble pdLX ( 00, 00, "Systemwert_04 (LX v Master)");
pdLX.setReadOnly(TRUE);
PropDouble pdLY ( 01, 00, "Systemwert_05 (LY v Master)");
pdLY.setReadOnly(TRUE);
PropDouble pdLZ ( 02, 00, "Systemwert_06 (LZ v Master)");
pdLZ.setReadOnly(TRUE);
PropDouble pdMP_kuerzesteLaenge ( 03, 00, "Systemwert_07 (kz Laenge)");
pdMP_kuerzesteLaenge.setReadOnly(TRUE);
PropDouble pdMP_kuerzesteBreite ( 04, 00, "Systemwert_08 (kz Breite)");
pdMP_kuerzesteBreite.setReadOnly(TRUE);
PropDouble pdMP_UeberLaenge ( 05, 00, "Systemwert_09 (Ue Laenge)");
pdMP_UeberLaenge.setReadOnly(TRUE);
PropDouble pdMP_UeberBreite ( 06, 00, "Systemwert_10 (Ue Breite)");
pdMP_UeberBreite.setReadOnly(TRUE);
PropDouble pdCP_UeberstandX ( 07, 00, "Systemwert_11 (Ue Vec X)");
pdCP_UeberstandX.setReadOnly(TRUE);
PropDouble pdCP_UeberstandY ( 08, 00, "Systemwert_12 (Ue Vec Y)");
pdCP_UeberstandY.setReadOnly(TRUE);
Entity entMasterPanel = _Entity[0];
Entity entChildPanel[0];
for ( int i = 1; i < _Entity.length(); i++)
	entChildPanel.append(_Entity[i]);
int nAnzahlCP = entChildPanel.length();
if ( nAnzahlCP == 0)
{	
	reportNotice("\n\n\nAchtung! Fehler bei der Uebergabe der Childpanels aus dem Master-Makro. Anzahl der Paneels im Slave = 0 !");
	eraseInstance();
}
Map  mapAPM =  entMasterPanel.getAutoPropertyMap();
Vector3d vXMP = _XU;
Vector3d vYMP = _YU;
Vector3d vZMP;
if ( _ThisInst.propInt(0) == U(1))
	vZMP = vXMP.crossProduct(vYMP);
else 
	vZMP = vYMP.crossProduct(vXMP);
double dMP_kuerzesteLaenge = _ThisInst.propDouble(3);
double dMP_kuerzesteBreite = _ThisInst.propDouble(4);
double dMP_UeberLaenge = _ThisInst.propDouble(5);
double dMP_UeberBreite = _ThisInst.propDouble(6);
double dCP_UeberstandX = _ThisInst.propDouble(7);
double dCP_UeberstandY = _ThisInst.propDouble(8);

String sNummerPruefen = _ThisInst.propString(0);
	
//---------------------------------------------------------------Nochmaliges rechnen der einzelnen Punkte um das Macro bei Aenderungen aktuell halten zu koennen!-------------------------------------
double dVolumeMP;
double darVolumeCP[0];
double dVolumeAllCP;


Point3d ptarMPGP[] = entMasterPanel.gripPoints();
Point3d pt0MP = ptarMPGP[0];
PLine pl53 ( ptarMPGP[5] , ptarMPGP[3] );
PLine pl42 ( ptarMPGP[4] , ptarMPGP[2] );
double dLaenge53 = pl53.length();
double dLaenge42 = pl42.length();
double dLMPX, dLMPY, dLMPZ;
Point3d ptX1, ptX2, ptY1, ptY2;
if ( dLaenge53 > dLaenge42)
{
	dLMPX = dLaenge53;
	dLMPY = dLaenge42;
	ptX1 = ptarMPGP[2];
	ptX2 = ptarMPGP[4];
	ptY1 = ptarMPGP[5];		
	ptY2 = ptarMPGP[3];
}
else
{
	dLMPX = dLaenge42;
	dLMPY = dLaenge53;
	ptX1 = ptarMPGP[3];
	ptX2 = ptarMPGP[5];
	ptY1 = ptarMPGP[2];
	ptY2 = ptarMPGP[4];
}
pt0MP.vis(1);	ptX1.vis(0);	ptX2.vis(0);	ptY1.vis(0);	ptY2.vis(0);
vXMP.vis(pt0MP,5);	vYMP.vis(pt0MP,5);	vZMP.vis(pt0MP,5);
//--------------------------------------------------------------------------------------------------------------Erzeugen des Auszenumrisses des MP------------------------------------------------------------------------------------------------
PLine plMP( vZMP );
plMP.addVertex( ptX1 - vXMP * dLMPX/2);
plMP.addVertex( ptX1 + vXMP * dLMPX/2);
plMP.addVertex( ptX2 + vXMP * dLMPX/2);
plMP.addVertex( ptX2 - vXMP * dLMPX/2);
plMP.close();
//plMP.vis(0);

double dHoeheMP = mapAPM.getDouble("St‰rke");
if (dHoeheMP == U(0))
	dHoeheMP = mapAPM.getDouble(T("Thickness"));
dLMPZ = dHoeheMP;
Body bdMP ( plMP , vZMP * dHoeheMP, -1);
// bdMP.vis(5);
//---------------------------------------------------------------------------------------------Ausgabe des MakroGriffpunktes als Dreieck im MasterpanelPunkt 0-------------------------------------------------------------------
PLine plTSL(vZMP);
plTSL.addVertex(pt0MP - vYMP * U( 53 ) - vXMP * U( 53 ) );
plTSL.addVertex(pt0MP + vYMP * U( 53 ) - vXMP * U( 53 ) );
plTSL.addVertex(pt0MP + vXMP * U( 75 ) );
plTSL.close();
dpBlack.draw(plTSL);

String sBauteilNummer = mapAPM.getInt(T("Anzahl:"));
if ( sBauteilNummer == "0" )
	sBauteilNummer = mapAPM.getInt("Number");
//-----------------------------------------------------------------------------------------------------------------------Ermitteln der max X Punkte und max Y Punkte der Panele-------------------------------------------------------
Point3d ptCPMaxX, ptCPMaxY, ptCPMinX, ptCPMinY;
Point3d ptarAllPointsAllCP[0];
//reportMessage("\nAnzahl der Childpanels in Slave: " +nAnzahlCP);
for (int i = 0; i < nAnzahlCP; i++)
{
	Body bdCP = entChildPanel[i].realBody();
	bdCP.vis(1);
	ptarAllPointsAllCP.append( bdCP.allVertices() );
}
//reportMessage("\nAnzahl der Punkte: " + ptarAllPointsAllCP.length());
//----------------------------------------------------------------------------------------------------------------------Nach X sortieren-----------------------------------------------------------------
ptarAllPointsAllCP = Line(ptX1, vXMP).orderPoints(ptarAllPointsAllCP);	
ptCPMaxX = ptarAllPointsAllCP[ ptarAllPointsAllCP.length()-1];
ptCPMinX = ptarAllPointsAllCP[ 0 ];
//----------------------------------------------------------------------------------------------------------------------Nach Y sortieren-----------------------------------------------------------------
ptarAllPointsAllCP = Line(ptX1, vYMP).orderPoints(ptarAllPointsAllCP);	
ptCPMaxY = ptarAllPointsAllCP[ ptarAllPointsAllCP.length()-1 ];
ptCPMinY = ptarAllPointsAllCP[ 0 ];
//ptCPMaxY.vis(1);	ptCPMaxX.vis(1);	ptCPMinY.vis(1);	ptCPMinX.vis(1);
//---------------------------------------------------------------------------------------------------------------------------Berechnen der optimalen Masterpanelgroesze-------------------------------------------------------------------
String sLaenge = dLMPX;
Point3d ptUCPRu = Line ( ptCPMaxY, vXMP) .closestPointTo ( ptCPMinX );												
Point3d ptUCPRo = Line ( ptCPMaxY, vXMP) .closestPointTo ( ptCPMaxX );
Point3d ptUCPLu = Line ( ptCPMinY, vXMP) .closestPointTo ( ptCPMinX );
Point3d ptUCPLo = Line ( ptCPMinY, vXMP) .closestPointTo ( ptCPMaxX );
if ( _bOnDbCreated && psCPVerschoben == "Nein" && sLaenge.right(2) != "50" )			// Verschieben der Childpanels zum Nullpunkt des Panels
{
//												------------------Ausrichtung in X Richtung ---------------------------	
	double dLaenge_ptY1_ptCPMinX = ( PLine ( Point3d ( Line ( ptY1, vXMP).closestPointTo(ptCPMinX) ), ptY1 ) ).length() * -1;
	if (  dLaenge_ptY1_ptCPMinX != 0 )
	{
		reportMessage("\nBei MP " + sBauteilNummer + " werden die CP um " + dLaenge_ptY1_ptCPMinX + " in X-Richtung zum Nullpunkt des MP korrigiert!");
		ptUCPLu.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptUCPLo.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptUCPRo.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptUCPRu.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptX1.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptX2.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptY1.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
		ptY2.transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
	}
	for ( int i = 0; i < entChildPanel.length(); i++ )
		entChildPanel[i].transformBy( vXMP * dLaenge_ptY1_ptCPMinX );
//												------------------Ausrichtung in Y Richtung ---------------------------
	double dLaenge_ptX12_ptCPMinY;
	if ( _ThisInst.propInt(0) == U ( 1 ) )
		dLaenge_ptX12_ptCPMinY = ( PLine ( Point3d ( Line ( ptX1, vYMP).closestPointTo(ptCPMinY) ), ptX1 ) ).length() * -1;
	else
		dLaenge_ptX12_ptCPMinY = ( PLine ( Point3d ( Line ( ptX2, vYMP).closestPointTo(ptCPMinY) ), ptX2 ) ).length() * -1;
	if (  dLaenge_ptX12_ptCPMinY != 0 )
	{
		reportMessage("\nBei MP " + sBauteilNummer + " werden die CP um " + dLaenge_ptX12_ptCPMinY + " in Y-Richtung zum Nullpunkt des MP korrigiert!");
		ptUCPLu.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptUCPLo.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptUCPRo.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptUCPRu.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptX1.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptX2.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptY1.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		ptY2.transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
		
		
		
		
	}
	for ( int i = 0; i < entChildPanel.length(); i++ )
		entChildPanel[i].transformBy( vYMP * dLaenge_ptX12_ptCPMinY );
}


//----------------------------------------------------------------------------------------------------Bemassen des Masterpanels------------------------------------------------------------------------------------------------------------------------
dpDim.dimStyle ( "HSB groﬂ" );
//--------------------------------------------------------------X Bemaﬂung-----------------------------------------------------------------------------
DimLine dlPbaMPX;
DimLine dlAVMPX;
Point3d ptDimPbaMPX[0];
ptDimPbaMPX.append( ptY2 );
ptDimPbaMPX.append( ptY1 );
if ( _ThisInst.propInt(0) == U ( 1 ) )										// Horizontale Ausrichtung des Masterpanels-----------------innere horizontale Bemassung
{
	dlPbaMPX = DimLine ( ptX1 - vYMP * 1200 , vXMP , vYMP );
	dlAVMPX = DimLine ( ptX2 + vYMP * 600 , vXMP , vYMP );
}
else  																	// Vertikale Ausrichtung des Masterpanels-----------------innere horizontale Bemassung		
{
	dlPbaMPX = DimLine ( ptX1 + vYMP * 1200 , vXMP , vYMP*-1 );
	dlAVMPX = DimLine ( ptX2 - vYMP * 600 , vXMP , vYMP*-1 );
}
Dim dimPbaMPX ( dlPbaMPX, ptDimPbaMPX , "<>" , "{<>}" , _kDimDelta ) ;
Dim dimAVMPX ( dlAVMPX, ptDimPbaMPX , "<>" , "{<>}" , _kDimDelta ) ;
dpDim.draw( dimPbaMPX );
dpDim.dimStyle ( "HSB XL" );
if ( psAVBem == "Ja")
	dpDim.draw( dimAVMPX );
dpDim.dimStyle ( "HSB groﬂ" );
ptDimPbaMPX.append( ptCPMaxX );
ptDimPbaMPX.append( ptCPMinX );
if ( _ThisInst.propInt(0) == U ( 1 ) )										// Horizontale Ausrichtung des Masterpanels-----------------aeussere horizontale Bemassung		
	dlPbaMPX = DimLine ( ptX1 - vYMP * 600 , vXMP , vYMP );
else  																	// Vertikale Ausrichtung des Masterpanels-----------------aeussere horizontale Bemassung		
	dlPbaMPX = DimLine ( ptX1 + vYMP * 600 , vXMP , vYMP*-1 );
dimPbaMPX = Dim ( dlPbaMPX, ptDimPbaMPX,"<>","{<>}", _kDimDelta ) ;
dpDim.draw( dimPbaMPX );
//--------------------------------------------------------------Y Bemaﬂung-----------------------------------------------------------------------------
DimLine dlPbaMPY;
DimLine dlAVMPY;
Point3d ptDimPbaMPY[0];
ptDimPbaMPY.append( ptX2 );
ptDimPbaMPY.append( ptX1 );
if ( _ThisInst.propInt(0) == U ( 1 ) )										// Horizontale Ausrichtung des Masterpanels-----------------aeussere vertikale Bemassung		
{
	dlPbaMPY= DimLine ( ptY2 + vXMP * 1200 , vYMP , vXMP * -1 );
	dlAVMPY= DimLine ( ptY1 - vXMP * 600 , vYMP , vXMP * -1 );
}
else  																	// Vertikale Ausrichtung des Masterpanels-----------------aeussere vertikale Bemassung		
{
	dlPbaMPY= DimLine ( ptY1 - vXMP * 1200 , vYMP , vXMP );
	dlAVMPY= DimLine ( ptY2 + vXMP * 600 , vYMP , vXMP );
}
Dim dimPbaMPY ( dlPbaMPY, ptDimPbaMPY,"<>","{<>}", _kDimDelta ) ;
Dim dimAVMPY ( dlAVMPY, ptDimPbaMPY,"<>","{<>}", _kDimDelta ) ;
dpDim.draw( dimPbaMPY );
dpDim.dimStyle ( "HSB XL" );
if ( psAVBem == "Ja")
	dpDim.draw( dimAVMPY );
dpDim.dimStyle ( "HSB groﬂ" );
ptDimPbaMPY.append( ptCPMaxY );
ptDimPbaMPY.append( ptCPMinY );
if ( _ThisInst.propInt(0) == U ( 1 ) )										// Horizontale Ausrichtung des Masterpanels-----------------innere vertikale Bemassung		
	dlPbaMPY = DimLine ( ptY2 + vXMP * 600 , vYMP , vXMP * -1);
else  																	// Vertikale Ausrichtung des Masterpanels-----------------innere vertikale Bemassung
	dlPbaMPY = DimLine ( ptY1 - vXMP * 600 , vYMP , vXMP );
dimPbaMPY = Dim ( dlPbaMPY, ptDimPbaMPY,"<>","{<>}", _kDimDelta ) ;
dpDim.draw( dimPbaMPY );










//ptUCPLu.vis(5);	ptUCPLo.vis(5);	ptUCPRu.vis(5);	ptUCPRo.vis(5);
double dLUCPx = ( PLine ( Point3d ( Line ( ptUCPRu, vXMP).closestPointTo(ptUCPRo) ), ptUCPRu ) ).length();			// Max-Breite der Childpaneels
double dLUCPy = ( PLine ( Point3d ( Line ( ptUCPRu, vYMP).closestPointTo(ptUCPLu) ), ptUCPRu ) ).length();			// Max-Laenge der Childpaneels
//reportMessage("\n Abstand RU RO = " + dLUCPx + " Abstand  RU LU = " + dLUCPy);
if ( dLUCPy < 0 )
	dLUCPy = 	dLUCPy *-1;																								// falls die Laenge negativ ist, wird diese mit -1 multipliziert
//--------------------------------------------------------------------------------------------------------Kontrolle ob Punkte Kleiner sind als das Mindestmass des Masterpanels-----------------------------------
double dMasterPanelLaenge = dMP_kuerzesteLaenge;									// dem dMasterPaenelLaenge wird der minWert fuer die MPLaenge aus dem MasterMakro zugewiesen
double dMasterPanelBreite = dMP_kuerzesteBreite;									// dem dMasterPaenelBreite wird der minWert fuer die MPBreite aus dem MasterMakro zugewiesen

double dCPLaenge = dLUCPx;
double dCPBreite = dLUCPy;

double dUnterschiedX = dCPLaenge - dMasterPanelLaenge;								// Hier wird berechnet wieviel das Masterpanel mit Mindestlaenge laenger oder kuerzer ist als das benoetigte MP
double dUnterschiedY = dCPBreite - dMasterPanelBreite;									// Hier wird berechnet wieviel das Masterpanel mit Mindestbreite breiter oder weniger breit  ist als das benoetigte MP
//reportMessage ("\n Unterschied in X: " + dUnterschiedX + " Unterschied in Y: " + dUnterschiedY);

/*if ( dUnterschiedX < 0 || dUnterschiedY < 0)													// Wenn der Unterschied in X oder Y Richtung kleiner 0 ist dann
{																								// ist das Masterpaneel zumindest in eine Richtung schon ausreichend gross
	if ( dUnterschiedX < 0 )
	{
		ptUCPRo.transformBy( vXMP * ( dUnterschiedX * -1) );
		ptUCPLo.transformBy( vXMP * ( dUnterschiedX * -1) );
	}
	if ( dUnterschiedY < 0 )
	{	
		Vector3d vYMP2 = vYMP;
		if ( _ThisInst.propInt(0) == U ( 2 ) )
			vYMP2*-1;
		ptUCPRo.transformBy( vYMP2 * ( dUnterschiedY * -1) );
		ptUCPRu.transformBy( vYMP2 * ( dUnterschiedY * -1) );
	}
	dCPLaenge = dCPLaenge+ dUnterschiedX * -1;
	dCPBreite = dCPBreite + dUnterschiedY * -1;
}
*/
//reportMessage("\nWert in Y: "+dCPBreite);
//else
{
	String sMeldung;
	int nZaehler = 0;
	while ( sMeldung != "fertig_X" )
	{
		int nWert;
		nWert = dMasterPanelLaenge - dCPLaenge;
		if ( nWert < 0 )
			dMasterPanelLaenge = dMasterPanelLaenge + 100;
		else
			sMeldung = "fertig_X";
	}
	while ( sMeldung != "fertig_Y" )
	{
		nZaehler++;
		int  nWert;
		nWert = dMasterPanelBreite - dCPBreite;
		if ( nWert < 0 )
		{
			if ( nZaehler == 1 )
				dMasterPanelBreite = U ( 2450 );
			if ( nZaehler == 2 )
				dMasterPanelBreite = U ( 2750 );
			if ( nZaehler == 3 )
				dMasterPanelBreite = U ( 2950 );		
		}
		else
			sMeldung = "fertig_Y";
		if ( nZaehler == 4 )
		{
			reportMessage("\nBei Element " + sBauteilNummer + " wurde keine korrekte Breite gefunden, 2950 wurde genommen!");
			dMasterPanelBreite = U ( 2950 );
			sMeldung = "fertig_Y";
		}
	}
}
double dMoveFirstX = dMasterPanelLaenge - dCPLaenge + dCP_UeberstandX;
double dMoveFirstY = dMasterPanelBreite - dCPBreite + dCP_UeberstandY;

ptUCPRo.transformBy( vXMP * ( dMoveFirstX ) );
ptUCPLo.transformBy( vXMP * ( dMoveFirstX ) );

ptUCPRu.transformBy( vYMP * ( dMoveFirstY ) );
ptUCPRo.transformBy( vYMP * ( dMoveFirstY ) );

ptUCPLo.transformBy( vYMP * ( dCP_UeberstandY ) * -1);
ptUCPLu.transformBy( vYMP * ( dCP_UeberstandY ) * -1);

ptUCPLu.transformBy( vXMP * ( dCP_UeberstandX ) * -1);
ptUCPRu.transformBy( vXMP * ( dCP_UeberstandX ) * -1);

ptUCPLu.vis(5);	ptUCPLo.vis(5);	ptUCPRu.vis(5);	ptUCPRo.vis(5);

//reportMessage("\nMasterpanelLaenge: " + dMoveFirstX + " MasterpanelBreite: " +dMoveFirstY);

if ( _bOnDbCreated && psMPVerschoben == "Nein" && sLaenge.right(2) != "50" )			// Verschieben des Masterpanels um den Ueberstandswert
{
	entMasterPanel.transformBy( vXMP * ( dCP_UeberstandY ) * -1);
	entMasterPanel.transformBy( vYMP * ( dCP_UeberstandX ) * -1);
}
psRecalc.set("Nein");
PLine plUmrissMPneu(vZMP);
plUmrissMPneu.addVertex( ptUCPLu );
plUmrissMPneu.addVertex( ptUCPLo );
plUmrissMPneu.addVertex( ptUCPRo );
plUmrissMPneu.addVertex( ptUCPRu );
plUmrissMPneu.close();

if ( psRechtEck == "Ja")
	dpRed.draw(plUmrissMPneu);

//----------------------------------------------------------------------------------------------Ausgabe der Beschriftung des Masterpanels------------------------------------------------------------------------------------------------------
int nChange, nAusrichtung;
Vector3d vXText , vYText;
int nAbstandX;
int nAbstandY;
if ( _ThisInst.propInt(0) == U ( 1 ) )
{	
	nChange = 1;
	vXText = vYMP ;
	vYText = vXMP;
	nAusrichtung = 0;
	nAbstandX = 800;
	nAbstandY = 1000;
}
else
{
	nChange = -1;
	vXText = vXMP ;
	vYText = vYMP;
	nAusrichtung = 1;
	nAbstandX = 1250;
	nAbstandY = 2200;
}
//String sBauteilNummer = mapAPM.getInt(T("Anzahl:"));
//if ( sBauteilNummer == "0" )
//	sBauteilNummer = mapAPM.getInt("Number");
String sMasterpanelAbmessungen = ""+ dLMPX + " x " + dLMPY + " x " + dLMPZ;

if ( sBauteilNummer == "-1" )
		sBauteilNummer = "00";
if ( sBauteilNummer.length() == U(1) )
	sBauteilNummer = "0" + sBauteilNummer;
dpTextBlack.textHeight(1000);

dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 00 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 00 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 05 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 05 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 10 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 10 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 15 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 15 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );

dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 20 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 20 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 25 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 25 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 30 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 30 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 35 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 35 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );

dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 20 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 15 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 25 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 10 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 30 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 05 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );
dpTextBlack.draw(sBauteilNummer, ptY1 + vXMP * ( dLMPX + nAbstandX + 35 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 00 ) * nChange, vYText, vXText , nAusrichtung , 0 , 0 );

dpTextBlack.textHeight(110);

if ( _ThisInst.propInt(0) == U ( 1 ) )
	dpTextBlack.draw(sMasterpanelAbmessungen , ptY1 + vXMP * ( dLMPX + nAbstandX - 300 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY - 600 ) * nChange, vYText, vXText , 1 , 0 , 0 );
else
	dpTextBlack.draw(sMasterpanelAbmessungen , ptY1 + vXMP * ( dLMPX + nAbstandX - 600 ) + vYMP * ( ( dLMPY / 2 ) + nAbstandY + 00 ) * nChange, vYText, vXText , 1 , 0 , 0 );





#End
#BeginThumbnail







#End
