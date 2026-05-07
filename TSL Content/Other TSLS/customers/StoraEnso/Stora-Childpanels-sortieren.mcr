#Version 8
#BeginDescription
Version 1.00  21.08.2008   Christian.Kriegl@storaenso.com     Version für Verwendung
Version 0.91  21.08.2008   Christian.Kriegl@storaenso.com     10mm Tolleranz wieder raus genommen
Version 0.90  21.08.2008   Christian.Kriegl@storaenso.com     10mm Tolleranz bei den Breiten eingebaut
Version 0.85  21.08.2008   Christian.Kriegl@storaenso.com     Verteilung vom Ursprungspunkt aus mit Abstand zw den Panelen aktiviert
Version 0.82  20.08.2008   Christian.Kriegl@storaenso.com     Auswahl fuer Laengs und Querlagen eingebaut
Version 0.80  13.08.2008   Christian.Kriegl@storaenso.com     erster funktionierender Stand fertig, CP werden auf unterschiedliche Hoehen aufgeteilt und nach links zusammengeschoben

!!!!! BettaVERSION !!!!!

sortiert die Childpanels nach Größe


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
//eraseInstance();
Unit ( 1, "mm");
String sPath = dwgFullName();
String sFileName = dwgName();
String sCutPath = sPath.left(int(sPath.length()) - int (sFileName.length()+U(4)));
String sarNY[] = { "Nein", "Ja" };
String sarYN[] = { "Ja", "Nein" };

String sScripName = "Stora-Childpanels-sortieren";

String sarCL[] = { "Quer", "Laengs" };
PropString psChildType( 10, sarCL, "Quer- oder Laengslagen?");

PropDouble pdAbstandZwSip ( 10, 50, "X-Abstand zwischen Childpanels");

Entity entarChildPanel[0];

Entity entarGroup0_200[0];
Entity entarGroup200_400[0];
Entity entarGroup400_950[0];
Entity entarGroup950_2000[0];
Entity entarGroup2000_2450[0];
Entity entarGroup2450_2750[0];
Entity entarGroup2750_2950[0];
Entity entarGroup2950_more[0];

//setExecutionLoops(0);
showDialogOnce();

if ( _bOnInsert)
{
	PrEntity ssE("\nChildpanes waehlen", Entity());
	if (ssE.go())
	{
		Entity ents[0];
		ents = ssE.set();
		if ( ents.length() == 0)
			eraseInstance();
		for (int i = 0; i < ents.length(); i++ ) 
		{
			String sType = ents[i].typeName();
//			reportMessage("\ntypeName: " + sType);
//			if ( sType == "Hsb_DbMasterPanel")
//				entMasterpanel.append( ents[i] );
			if ( sType == "Hsb_DbsChildPanel")
				entarChildPanel.append( ents[i] );
			if ( sType == "Hsb_Eomacro")
			{
				TslInst tslOne = (TslInst)ents[i];
//				tslFound.append(tslOne);
				if ( tslOne.scriptName() == sScripName )
					ents[i].dbErase();
			}
		}
	}
}
reportMessage("\nAnzahl der Childpanel's in Auswahl: " + entarChildPanel.length() );

Vector3d vX = _XW;
Vector3d vY = _YW;

Point3d ptSort = Point3d (0,0,0);
Point3d ptarPtAll[0];

int nAbstand000_200 = 00200;
int nAbstand200_400 = 10200;
int nAbstand400_950 = 20200;
int nAbstand950_2000 = 30200;
int nAbstand2000_2450 = 40200;
int nAbstand2450_2750 = 50200;
int nAbstand2750_2950 = 60200;
int nAbstand2950_more = 80200;

int narLaengeX000_200[0];
int narLaengeX200_400[0];
int narLaengeX400_950[0];
int narLaengeX950_2000[0];
int narLaengeX2000_2450[0];
int narLaengeX2450_2750[0];
int narLaengeX2750_2950[0];
int narLaengeX2950_more[0];

for (int i = 0; i < entarChildPanel.length(); i++)
{
// -----------------------------------------------------------------------------------------------------------------------Ermitteln der max X Punkte und max Y Punkte der Panele-------------------------------------------------------
	Point3d ptCPMaxX, ptCPMinX;
	Point3d ptCPMaxY, ptCPMinY;
	Point3d ptarAllPointsCpNow[0];
//	for (int i = 0; i < entarChildPanel.length(); i++)
	ptarAllPointsCpNow.append( entarChildPanel[i].realBody().allVertices() );
	ptarPtAll.append( ptarAllPointsCpNow );
//----------------------------------------------------------------------------------------------------------------------Nach X sortieren-----------------------------------------------------------------
	ptarAllPointsCpNow = Line(ptSort, vX).orderPoints(ptarAllPointsCpNow);	
	ptCPMaxX = ptarAllPointsCpNow[ ptarAllPointsCpNow.length()-1];
	ptCPMinX = ptarAllPointsCpNow[ 0 ];
//----------------------------------------------------------------------------------------------------------------------Nach Y sortieren-----------------------------------------------------------------
	ptarAllPointsCpNow = Line(ptSort, vY).orderPoints(ptarAllPointsCpNow);	
	ptCPMaxY = ptarAllPointsCpNow[ ptarAllPointsCpNow.length()-1 ];
	ptCPMinY = ptarAllPointsCpNow[ 0 ];
//	ptCPMaxY.vis(1);	ptCPMinY.vis(1);
//	ptCPMaxX.vis(1);	ptCPMinX.vis(1);
//	double dLaengeX = ( PLine ( ( Line (ptSort, vX ).closestPointTo( ptCPMaxX  ) ), ( Line (ptSort, vX ).closestPointTo( ptCPMinX ) ) ) ).length();
	double dLaengeBer;
	double dLaengeY = ( PLine ( ( Line ( ptSort, vY ).closestPointTo( ptCPMaxY  ) ), ( Line ( ptSort, vY ).closestPointTo( ptCPMinY ) ) ) ).length();
	double dLaengeX = ( PLine ( ( Line ( ptSort, vX ).closestPointTo( ptCPMaxX  ) ), ( Line ( ptSort, vX ).closestPointTo( ptCPMinX ) ) ) ).length();
	if ( psChildType == "Quer")
		dLaengeBer = dLaengeY;
	else 
		dLaengeBer = dLaengeX;
//	reportMessage("\nLaenge des CP: " + dLaengeX );
//	reportMessage("\nHoehe des CP: " + dLaengeBer );	
	if ( dLaengeBer > 01  &&  dLaengeBer <= 200 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand000_200 );
		entarGroup0_200.append(entarChildPanel[i]);
		narLaengeX000_200.append( dLaengeX );		
	}
	if ( dLaengeBer > 200  && dLaengeBer <= 400 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand200_400 );
		entarGroup200_400.append(entarChildPanel[i]);
		narLaengeX200_400.append( dLaengeX );		
	}
	if ( dLaengeBer > 400  && dLaengeBer <= 950 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand400_950 );
		entarGroup400_950.append(entarChildPanel[i]);	
		narLaengeX400_950.append( dLaengeX );		
	}
	if ( dLaengeBer > 950  && dLaengeBer <= 2000 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand950_2000 );
		entarGroup950_2000.append(entarChildPanel[i]);	
		narLaengeX950_2000.append( dLaengeX );		
	}
	if ( dLaengeBer > 2000  && dLaengeBer <= 2450 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand2000_2450 );
		entarGroup2000_2450.append(entarChildPanel[i]);	
		narLaengeX2000_2450.append( dLaengeX );		
	}
	if ( dLaengeBer > 2450  && dLaengeBer <= 2750 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand2450_2750 );
		entarGroup2450_2750.append(entarChildPanel[i]);
		narLaengeX2450_2750.append( dLaengeX );		
	}
	if ( dLaengeBer > 2750  && dLaengeBer <= 2950 )
	{
		entarChildPanel[i].transformBy( +vY * nAbstand2750_2950 );
		entarGroup2750_2950.append(entarChildPanel[i]);
		narLaengeX2750_2950.append( dLaengeX );		
	}
	if ( dLaengeBer > 2950 )
	{
		reportNotice("\nAchtung!!! Bauteil mit mehr als 2950mm in Auswahl enthalten!!!!");
		entarChildPanel[i].transformBy( +vY * nAbstand2950_more );
		entarGroup2950_more.append(entarChildPanel[i]);
		narLaengeX2950_more.append( dLaengeX );		
	}
}

ptarPtAll = Line( ptSort, vX ).orderPoints( ptarPtAll );
Point3d ptEfP = ptarPtAll[0];

for (int i = 0; i < entarChildPanel.length(); i++)
{
	Point3d ptarAllPointsCpNow[0];
	Point3d ptCPMaxX, ptCPMinX;
	ptarAllPointsCpNow.append( entarChildPanel[i].realBody().allVertices() );
	ptarAllPointsCpNow = Line(ptSort, vX).orderPoints(ptarAllPointsCpNow);	
//	ptCPMaxX = ptarAllPointsCpNow[ ptarAllPointsCpNow.length()-1];
	ptCPMinX = ptarAllPointsCpNow[ 0 ];
	double dAbstZuEfP = 	( PLine ( ptEfP, ( Line ( ptEfP, vX ).closestPointTo( ptCPMinX ) ) ) ).length();
	entarChildPanel[i].transformBy( vX * (dAbstZuEfP) *-1);
}

int nAnzahl0_200 = entarGroup0_200.length();
int nAnzahl200_400 = entarGroup200_400.length();
int nAnzahl400_950 = entarGroup400_950.length();
int nAnzahl950_2000 = entarGroup950_2000.length();
int nAnzahl2000_2450 = entarGroup2000_2450.length();
int nAnzahl2450_2750 = entarGroup2450_2750.length();
int nAnzahl2750_2950 = entarGroup2750_2950.length();
int nAnzahl2950_more = entarGroup2950_more.length();

int nAbstandZwCPX = pdAbstandZwSip;

if (  nAnzahl0_200 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl0_200; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX000_200[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup0_200[i].transformBy( ( nAbstandCPX  ) * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX000_200[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl200_400 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl200_400; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX200_400[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup200_400[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX200_400[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl400_950 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl400_950; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX400_950[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup400_950[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX400_950[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl950_2000 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl950_2000; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX950_2000[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup950_2000[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX950_2000[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl2000_2450 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl2000_2450; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX2000_2450[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup2000_2450[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX2000_2450[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl2450_2750 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl2450_2750; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX2450_2750[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup2450_2750[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX2450_2750[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl2750_2950 > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl2750_2950; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX2750_2950[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup2750_2950[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX2750_2950[i] + nAbstandZwCPX;
		}
	}
}
if (  nAnzahl2950_more > 0 )
{
	int nAbstandCPX;
	for ( int i = 0; i < nAnzahl2950_more; i++)
	{
		if ( i == 0 )
		{
			nAbstandCPX = nAbstandCPX + narLaengeX2950_more[i] + nAbstandZwCPX;
		}
		else
		{
			entarGroup2950_more[i].transformBy( nAbstandCPX * _XW );
			nAbstandCPX = nAbstandCPX + narLaengeX2950_more[i] + nAbstandZwCPX;
		}
	}
}

eraseInstance();
#End
#BeginThumbnail

#End
