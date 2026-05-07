#Version 8
#BeginDescription
Version 1.2   christian.kriegl@storaenso.com   13.08.2008   Ueberpruefung des Panelstils -> ob HatPPS ausgefuehrt wurde
Version 1.1   christian.kriegl@storaenso.com   06.08.2008   Gruppe auf Z_Nesting umgestellt
Version 1.0   christian.kriegl@storaenso.com   08.01.2008   TSL erstellt.

Anzuwenden vor dem Nesten, ueber alle Elemente kreuzen und bestaetigen
Erstellt Gruppen und ordnet die einzelnen Sips Gruppen in der HSB-Konsole zu.
(Und uebergibt den momentanen Handle der Sips ins Submap)

Version 1.0   christian.kriegl@storaenso.com   08.01.2008   TSL erstellt.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String sGroupNamen[0];
int nGroupValid;
if (_bOnInsert)
{
	PrEntity ssE("|Select a set of sips|", Sip());
	Entity ents[0];
	if (ssE.go())
		ents= ssE.set();
	int nCnt;
	for (int i = 0; i < ents.length(); i++)
	{
		GenBeam gb= (GenBeam) ents[i];
		Sip sipNow = (Sip) ents[i];
// read submap
		Map mapSub = gb.subMap("hatPPS");
		String sHandleNow = ents[i].handle();
// write submap
		mapSub.setString("handle", sHandleNow );
		gb.setSubMap("hatPPS", mapSub);
		String sSipNowStyle = sipNow.material();
		if ( (sSipNowStyle.left(7)).right(1) == " ")
			sSipNowStyle = "CLT 0" + sSipNowStyle.right(sSipNowStyle.length()-4);
		if ( (sSipNowStyle.left(13)).right(1) == "C" || (sSipNowStyle.left(12)).right(1) == "C")
			sSipNowStyle = "_" + sSipNowStyle;	
		if (sSipNowStyle == " " || sSipNowStyle == "" )
		{
			reportError("\nPanel mit Nummer: " +sipNow.posnum() +" hat keinen Panelstil!!!\nHATPPS-Makro in Ursprungszeichnung ausfuehren und neu importieren (vorhandene Panele loeschen!!!");
			eraseInstance();
		}			
		int nFind = 0;
		if ( i == 0)
			sGroupNamen.append(sSipNowStyle);
		for (int l = 0; l < sGroupNamen.length(); l++)
		{
			if ( sSipNowStyle == sGroupNamen[l] )
			{	
				Group grNow = "Z_Nesting\\"+sSipNowStyle;
				grNow.addEntity(sipNow, FALSE);
				nFind = 1;
				continue;
			}
			if ( l == sGroupNamen.length()-1 && sSipNowStyle != sGroupNamen[l] && nFind == 0)
			{
				Group grNew = "Z_Nesting\\"+sSipNowStyle;
				grNew.dbCreate();
				grNew.addEntity(sipNow, FALSE);
				sGroupNamen.append(sSipNowStyle);
			}
		}
		nCnt++;
	}
	reportNotice("\n\n*****************************************************************");
	reportNotice("\n" + T("|Der momentane Handle der Sips wurde zu |") + " " + nCnt + " " + T("|Sips in die Submap eingetragen|") + "\n");
	for (int u= 0; u < sGroupNamen.length(); u++)
		reportNotice("Paneltypen vorhanden: " + " " + sGroupNamen[u] + "\n");
	reportNotice("\n*****************************************************************");
	eraseInstance();
}	
//end on insert________________________________________________________________________________







#End
#BeginThumbnail




#End
