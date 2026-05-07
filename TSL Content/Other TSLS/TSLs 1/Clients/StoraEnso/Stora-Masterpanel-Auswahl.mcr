#Version 8
#BeginDescription
BETTAVERSION!!!!!!!!!!!!!!!!!!!!!!!!

Version 1.0         xx.xx.2008         CK          Fertigstellung des Makros



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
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

String sScripNameSlave = "Stora-Masterpanel-Slave";

//Sip sipAW[0];
//Element elAll[0];
TslInst tslFound[0];
Entity entMasterpanelAuswahl[0];
Entity entChildpanelAuswahl[0];
PropString psMasterPanelNummer ( 01, sarYN, "Nummern pruefen");
PropDouble pdMP_kuerzesteLaenge ( 00, U(8000), "kuerzeste MP-Laenge");
PropDouble pdMP_kuerzesteBreite ( 01, U(2450), "kuerzeste MP-Breite");
PropDouble pdMP_UeberLaenge ( 02, U(50), "UeberLaenge bei MP");
PropDouble pdMP_UeberBreite ( 03, U(50), "UeberBreite bei MP");
PropDouble pdCP_UeberstandX ( 04, U(25), "Versatz CP zu MP in Laengsrichtung");
PropDouble pdCP_UeberstandY ( 05, U(25), "Versatz CP zu MP in andere Richtung");

showDialog();

setExecutionLoops(0);

if ( _bOnInsert)
{
	PrEntity ssE("\Master- und Childpanes waehlen", Entity());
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
			if ( sType == "Hsb_DbMasterPanel")
				entMasterpanelAuswahl.append( ents[i] );
			if ( sType == "Hsb_DbsChildPanel")
				entChildpanelAuswahl.append( ents[i] );
			if ( sType == "Hsb_Eomacro")
			{
				TslInst tslOne = (TslInst)ents[i];
//				tslFound.append(tslOne);
				if ( tslOne.scriptName() == sScripNameSlave )
					ents[i].dbErase();
			}
		}
	}
}
int nAnzahlMP = entMasterpanelAuswahl.length();
int nAnzahlCP = entChildpanelAuswahl.length();
//reportMessage("\nAnzahl der Masterpanele in Auswahl: " + nAnzahlMP + " Anzahl Childpanels: " + nAnzahlCP );

for (int i = 0; i < nAnzahlMP; i++)
{
//	------------------------------------------------------------------------------------------------------------Masterpanel erfassen--------------------------------------------------------------------------------------------------------------
	Map  mapAPM =  entMasterpanelAuswahl[i].getAutoPropertyMap();
	Point3d ptarMPGP[] = entMasterpanelAuswahl[i].gripPoints();
	for ( int l = 0; l < ptarMPGP.length(); l++)
		ptarMPGP[l].vis(l);
	PLine pl53 ( ptarMPGP[5] , ptarMPGP[3] );
	PLine pl42 ( ptarMPGP[4] , ptarMPGP[2] );
	double dLaenge53 = pl53.length();
	double dLaenge42 = pl42.length();
	Vector3d vMP53 = ptarMPGP[3] - ptarMPGP[5];		vMP53.normalize();
	Vector3d vMP42 = ptarMPGP[4] - ptarMPGP[2];		vMP42.normalize();
	Vector3d vXMP, vYMP, vZMP;
	double dLX, dLY, dLZ;
	Point3d ptX1, ptX2, ptY1, ptY2;
	int nVecZ;
	if ( dLaenge53 > dLaenge42)
	{
		vXMP = vMP53;
		vYMP = vMP42;
		dLX = dLaenge53;
		dLY = dLaenge42;
		vZMP = vXMP.crossProduct(vYMP);
		ptX1 = ptarMPGP[2];
		ptX2 = ptarMPGP[4];
		ptY1 = ptarMPGP[5];		
		ptY2 = ptarMPGP[3];
		nVecZ = 1;
	}
	else
	{
		vXMP = vMP42;
		vYMP = vMP53;
		dLX = dLaenge42;
		dLY = dLaenge53;
		vZMP = vYMP.crossProduct(vXMP);
		ptX1 = ptarMPGP[3];
		ptX2 = ptarMPGP[5];
		ptY1 = ptarMPGP[2];
		ptY2 = ptarMPGP[4];
		nVecZ = 2;
	}
//	vXMP.vis(	ptarMPGP[0] , 4 );	vYMP.vis(	ptarMPGP[0] , 4 );	vZMP.vis(	ptarMPGP[0] , 4 );
	PLine plMP( vZMP );
	plMP.addVertex( ptX1 - vXMP * dLX/2);
	plMP.addVertex( ptX1 + vXMP * dLX/2);
	plMP.addVertex( ptX2 + vXMP * dLX/2);
	plMP.addVertex( ptX2 - vXMP * dLX/2);
	plMP.close();
//	plMP.vis(0);
	double dHoeheMP = mapAPM.getDouble(T("Stärke"));
	if (dHoeheMP == U(0))
		dHoeheMP = mapAPM.getDouble(T("Thickness"));
	dLZ = dHoeheMP;
	Body bdMP ( plMP , vZMP * dHoeheMP, -1);
//	bdMP.vis(5);
//	------------------------------------------------------------------------------------------------------------Childpanels im momentanen Masterpanel finden-------------------------------------------------------------------------	
	Entity entarChildPanelsInMasterPanel[0];
	for ( int z = 0; z < nAnzahlCP; z++)
	{
		Body bdChildPanelNow = entChildpanelAuswahl[z].realBody();
		if ( bdMP.hasIntersection(bdChildPanelNow) == U(1))
			entarChildPanelsInMasterPanel.append(entChildpanelAuswahl[z]);
	}
//	reportMessage("\nAnzahl Childpanels im Masterpanel " +  mapAPM.getInt("Anzahl:") + ": " + entarChildPanelsInMasterPanel.length());
	Vector3d vecUcsX = vXMP;
	Vector3d vecUcsY = vYMP;
	Beam lstBeam[0];
	Element lstElements[0];
	Point3d ptGR[0];
	ptGR.append( ptarMPGP[0] );
	int lstPropInt[0];
	lstPropInt.append(nVecZ);
	double lstPropDouble[0];
	lstPropDouble.append(dLX);
	lstPropDouble.append(dLY);
	lstPropDouble.append(dLZ);
	lstPropDouble.append(pdMP_kuerzesteLaenge);
	lstPropDouble.append(pdMP_kuerzesteBreite);
	lstPropDouble.append(pdMP_UeberLaenge);
	lstPropDouble.append(pdMP_UeberBreite);
	lstPropDouble.append(pdCP_UeberstandX);
	lstPropDouble.append(pdCP_UeberstandY);
	String lstPropString[0];
	lstPropString.append( psMasterPanelNummer );
	Entity entSlave[0];
	entSlave.append(entMasterpanelAuswahl[i]);
	for (int e = 0; e < entarChildPanelsInMasterPanel.length(); e++)
		entSlave.append( entarChildPanelsInMasterPanel[ e ] );
	TslInst tslSlave;
	tslSlave.dbCreate(sScripNameSlave, vecUcsX, vecUcsY, lstBeam, entSlave, ptGR, lstPropInt, lstPropDouble, lstPropString);
}
eraseInstance();



#End
#BeginThumbnail




#End
