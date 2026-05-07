#Version 7
#BeginDescription
Stieglbauer      V2.4    14.02.2007

Stäbe in HSB-Wandkontur zeichnen
Stäbe die bereits in der Kontur sind werden dabei gelöscht.
Gesperrte Elemente werden nicht bearbeitet.

Änderungen:
V2.4 bugfix - Ausrichtung Stäbe neben Öffnungen
V2.3 Pfadangabe für Dialog angepasst
V2.2  Mittelpfosten können neben Öffnungen platziert werden
V2.1  Den Stäben wird als Material Fichte S10 übergeben   
V2.0  Neuer Dialog - schneiden der Stäbe bei Giebeldreiecke verbessert.         
V1.9  bugfix und Fehlerprüfung für zu schmale Elemente
V1.8  Nur mehr Wandkonturen sind auswählbar (ElementWallSF)
V1.7  bugfix bei zu kleinen Elementen
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
U(1,"mm");

//  DotNet Aufruf
	String strAssemblyPath=_kPathHsbCompany + "\\TSL\\TSL-Wolf\\WandModul\\Dialoge\\wm_form_stab.dll";
	//String strAssemblyPath = "U:\\Prog\\CAD\\HB\\AVHolz\\HSB-Company\\TSL\\TSL-Wolf\\WandModul\\Dialoge\\wm_form_stab.dll";
 	String strType = "wm_form_stab.StabStartProgram";
 	String strFunction = "los";
	String strInAr[0];
  	strInAr.append("Input string 1");  //Möglichkeit zur Übergabe an C#
  	strInAr.append("Input string 2");  //Möglichkeit zur Übergabe an C#
 	String strOutAr[] = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);


//  Prüfung der Rückgabewerte
	int nbool = true;
	if(strOutAr.length()<8)
		nbool = false;
	else	
		if(strOutAr[0]=="") 	nbool = false;

	if(!nbool)
		{
		if(strOutAr[0].length()>0) 		
			if(strOutAr[0]!="abbrechen") 	
				reportWarning("Zuwenige, oder falsche Werte aus dem Dialog erhalten. Stellen sie sicher das sie den aktuellen Dialog verwenden 
				und ihr Computer das 'dotNet Framwork' unterstützt! Das TSL Makro wird beendet.");
		eraseInstance();
		return;
		}	
		
//  Variablen aus der Übergabe auslesen und in integers umwandeln
// Aussenstäbe auslesen
	int  nDimRaem=strOutAr[0].atoi();
	int  nDimSchwelle=strOutAr[1].atoi();
	int  nDimEckPofstLi=strOutAr[2].atoi();
	int  nDimEckPostRe=strOutAr[3].atoi();
// Details der Mittelstäbe auslesen
	int  nAnzMittelPfost=strOutAr[4].atoi();
	int  nDimMittelPfost=strOutAr[5].atoi();
	int  ppsMittelpfosten=strOutAr[6].atoi();
//Schwelle durchgehend
	int  nBoolSchwelleDurchgehend=strOutAr[7].atoi();
	
// Material 
	String strMaterial = strOutAr[8];
	String strSchnittklasse = strOutAr[9];
	
//senkrechte neben Öffnungen
	int  nSenkrechtnebenOeffnungen = strOutAr[10].atoi();
 

	
int BreitederSenkrechten=nDimEckPofstLi+nDimEckPostRe+nDimMittelPfost*nAnzMittelPfost;

//  Auswahl der Elemente
if (_bOnInsert) 
	{
	int a = 1;
	while (a == 1)
		{
		PrEntity ssE("Elemente auswählen" ,ElementWallSF());
		if (ssE.go()==_kOk) 
		   	{
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++)
                 			_Element.append( (ElementWallSF)ents[i]);
		   	}
		else // no proper selection
			a = 0;
		break; // out of infinite while
      	} 
	} 	

// Prüfung ob 1 Element vorhanden ist
	if (_Element.length()==0  ) 
		{
		reportWarning("\n\nBitte mindestens eine Kontur auswählen !");
		eraseInstance(); return;
		}

//Schleife über alle Elemente
for (int el=0;el<_Element.length(); el++)
	{
	Element elElement =_Element[el];
	PLine plElement= elElement.plEnvelope(); //Polylinie der Elementkontur erstellen
	int  pintEleStrk=elElement.dBeamWidth();
	//Prüfen ob Element gesperrt ist 
		if (elElement.lock()) 
			{
			reportWarning(">> Element "+ elElement.number()+" ist gesperrt ! <<");
			continue;  // Wenn Element gesperrt ist weiter zum nächsten Element
			}
	//Koordinatensystem auslesen und PtOrg definieren	
		CoordSys csElement = elElement .coordSys();  		
		Point3d ptElementOrg = csElement.ptOrg();		
		Vector3d vx= csElement.vecX();		
		Vector3d vy= csElement.vecY();
		Vector3d vz= csElement.vecZ();
		
	// Alle Punkte der Kontur auslesen und Firstpunkt ermitteln
		Point3d ptAlleKonturPunkte[]=plElement.vertexPoints(1);   // Punkte aus Polylinie ermitteln
		int PunktAnz = ptAlleKonturPunkte.length();                         //Punkte zählen
		Line lnTemp(ptElementOrg,vy);
		Point3d ptArrTemp[]= lnTemp.orderPoints(ptAlleKonturPunkte);
		Point3d ptFirstpunkt=ptArrTemp[PunktAnz-1];
	
		Line lnFirsthinab (ptFirstpunkt, -vy);                //senkrechte Linie vom First hinab
		Point3d pts[] =plElement.intersectPoints(lnFirsthinab );	// Schnittpunkt darunter suchen
		double dbElementHochFirst=( pts[1]- pts[0]).length();     //Messen der Strecke = Firsthöhe
		//  reportMessage("Firsthöhe= "+dbElementHochFirst);   //Kontrolle der Firsthöhe
		if (PunktAnz <=3) 
			{
			reportWarning(">> Element "+ elElement.number()+" hat nur 3 Eckpunkte. Es sind aber zumindest 4 erforderlich!<");
			continue; return;
			}
	//Alle Stäbe die schon im Element drinnen sind auslesen und  löschen damit keine doppelten entstehen können
		Beam bmAlteStaebe[0];
		bmAlteStaebe = elElement.beam();
		for (int i = 0; i < bmAlteStaebe.length() ; i++) 	bmAlteStaebe[i].dbErase();

	//Hilfslinien erzeugen und ElementBreite ermitteln
		Line lnWaagrecht(ptElementOrg, vx);  // vecX of the element is horizontal
		pts =plElement.intersectPoints(lnWaagrecht);
		Point3d ptElementUntenrechts=pts[1];
		Vector3d vecTemp = ptElementUntenrechts-ptElementOrg;
		double dbElementBreite = vecTemp.length();
	
	//Fehlerprüfung ob das Element auch breit genug für die gewählten Stäbe ist
		if(dbElementBreite<BreitederSenkrechten )
			{
			reportWarning(">> Element "+ elElement.number()+" ist zu schmal für die gewählten Stäbe<<\nElementbreite = "+
							dbElementBreite+"mm\nBreite aller Stäbe = " +BreitederSenkrechten +"mm\nDamit ist es um "+ (BreitederSenkrechten - dbElementBreite)+"mm zu schmal !");
			continue;  // Wenn Element gesperrt ist weiter zum nächsten Element
			}
	
	Line lnSenkrecht1(ptElementOrg, vy);   				//senkrechte Linie über OrgPunkt
	Line lnSenkrecht2(ptElementUntenrechts, vy); 		//senkrechte Linie gegenüber vom OrgPunkt
		pts =plElement.intersectPoints(lnSenkrecht1);   	//Schnittpunkt suche auf senkrechter Org Linie
	Point3d ptTraufeOrg = pts[1];							//2.Punkt ist der über OrgPunkt
		pts =plElement.intersectPoints(lnSenkrecht2);
	Point3d  ptTraufe2= pts[1];
	Vector3d vecRaem2,vecRaem=ptTraufe2-ptTraufeOrg;
	
	Vector3d vecElementHoeheLinks=ptTraufeOrg-ptElementOrg ;
	double dbElementHoeheRechts=vy.dotProduct(ptTraufe2-ptElementOrg);


	//Kontrolle ob Fenster im Element sind und beim ersten die Unteren Extrem Punkte ermitteln
		_Opening = elElement.opening();
		Point3d pt , ptOeffnungOrg[0], ptOeffnungUntenrechts[0];
		PlaneProfile ppOeffnung;
		for (int j=0; j<_Opening .length(); j++)
				{
				PLine plOeffnung = _Opening[j].plShape();  plOeffnung .vis(4);
				ppOeffnung =PlaneProfile (plOeffnung);
				CoordSys csOeffnung = _Opening[j].coordSys();  		
				ptOeffnungOrg.append( csOeffnung .ptOrg());
				
				Point3d ptAlleOeffnungsPunkte[]=plOeffnung .vertexPoints(1);   // Punkte aus Polylinie ermitteln
				Point3d ptArrOeff[]= lnWaagrecht.orderPoints(ptAlleOeffnungsPunkte);
				pt=ptArrOeff[ptArrOeff.length()-1]; 
				double dbVers = vy.dotProduct( pt - ptOeffnungOrg[j] );   
				ptOeffnungUntenrechts.append( pt- vy *dbVers) ;
				}	
	

	
	if (PunktAnz==5) 
		{vecRaem=ptFirstpunkt-ptTraufeOrg;
		vecRaem2=ptFirstpunkt-ptTraufe2;
		}     
     
	//Schwelle erzeugen	
		Beam bmSchwelle;
		bmSchwelle.dbCreate(ptElementOrg, vx, vy,vz,dbElementBreite , nDimSchwelle,pintEleStrk, 1, 1,- 1);
		bmSchwelle.assignToLayer("Stab");
		bmSchwelle.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
		bmSchwelle.setColor(32);	
		bmSchwelle.setName("Schwelle");		
		bmSchwelle.setMaterial(strMaterial);
		bmSchwelle.setGrade(strSchnittklasse);		

	//Raem erzeugen
		Beam bmRaem,bmRaem2;
		double dbRaemLaenge=vecRaem.length();
		vecRaem.normalize();vecRaem2.normalize();
		Vector3d vecYRaem=vecRaem.crossProduct(vz);
		bmRaem.dbCreate(ptTraufeOrg ,-vecRaem, vecYRaem,vz,dbRaemLaenge, nDimRaem,pintEleStrk, -1,1,-1);
		bmRaem.assignToLayer("Stab");
		bmRaem.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
		bmRaem.setColor(32);
		bmRaem.setName("Raem");
		bmRaem.setMaterial(strMaterial);
		bmRaem.setGrade(strSchnittklasse);		
		
	//2. Raem erzeugen
		if (PunktAnz==5) 
			{vecYRaem=vecRaem2.crossProduct(vz);
			bmRaem2.dbCreate(ptTraufe2 ,-vecRaem2, vecYRaem,vz,dbRaemLaenge, nDimRaem,pintEleStrk, -1,-1,-1);
			bmRaem2.assignToLayer("Stab");
			bmRaem2.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
			bmRaem2.setColor(32);
			bmRaem2.setName("Raem");
			bmRaem2.setMaterial(strMaterial);
			bmRaem2.setGrade(strSchnittklasse);		
		
			}
		Body bdRaemOrg=bmRaem.realBody();
		Body bdRaem2=bmRaem2.realBody();

	//Hilfslinie erzeugen und ElementHöhe ermitteln
		Line ln1(ptElementOrg, vy);  // vecY of the element is horizontal
		pts = plElement.intersectPoints(ln1);
		vecTemp =  pts[1]- pts[0];
		double dbElementHochLi= vecTemp.length();

	//Eckpfosten links erzeugen
		Cut ct;
		ct=Cut(ptElementOrg,-vy);
		Beam bmEckpfostenOrg, bmEckpfosten2 ;
		if(vecElementHoeheLinks.length()>nDimSchwelle+nDimRaem) 
			{
			bmEckpfostenOrg.dbCreate(ptElementOrg, vy,vx,vz,dbElementHochLi, nDimEckPofstLi,pintEleStrk, 1, 1,- 1);
			bmEckpfostenOrg.assignToLayer("Stab");
			bmEckpfostenOrg.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
			bmEckpfostenOrg.setColor(32);
			bmEckpfostenOrg.setName("Eckpfosten");
			bmEckpfostenOrg.setMaterial(strMaterial);
			bmEckpfostenOrg.setGrade(strSchnittklasse);		
		
			if	(nBoolSchwelleDurchgehend)
				bmEckpfostenOrg.stretchDynamicTo(bmSchwelle);
			else 
				{
				bmEckpfostenOrg.addToolStatic(ct,1);
				bmSchwelle.stretchDynamicTo(bmEckpfostenOrg);
				}
			
			bmEckpfostenOrg.stretchDynamicTo(bmRaem);
			if (dbRaemLaenge<1 && bmRaem2.bIsValid() )bmEckpfostenOrg.stretchDynamicTo(bmRaem2); //Wenn die Raem kleiner als 1mm ist Eckpofsten zur 2. Raem strecken
			}
	//Eckpfosten rechts erzeugen
		Point3d ptTemp;		
		if(dbElementHoeheRechts>nDimSchwelle+nDimRaem) 
			{			
			ptTemp = ptElementOrg+vx*dbElementBreite ;
			bmEckpfosten2.dbCreate(ptTemp+vy*bmSchwelle.dW(), vy,vx,vz,100, nDimEckPostRe,pintEleStrk, 1, -1,- 1);
			bmEckpfosten2.assignToLayer("Stab");
			bmEckpfosten2.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
			bmEckpfosten2.setColor(32);
			bmEckpfosten2.setName("Eckpfosten");
			bmEckpfosten2.setMaterial(strMaterial);
			bmEckpfosten2.setGrade(strSchnittklasse);	
			if	(nBoolSchwelleDurchgehend)
				bmEckpfosten2.stretchDynamicTo(bmSchwelle);
			else 
				{
				bmEckpfosten2.addToolStatic(ct,1);
				bmSchwelle.stretchDynamicTo(bmEckpfosten2);
				}

			bmEckpfosten2.stretchDynamicTo(bmRaem);
			if (PunktAnz==5) bmEckpfosten2.stretchDynamicTo(bmRaem2);
			}
	//Mittelpfosten erzeugen
		double dbAbstand=(dbElementBreite-nDimEckPofstLi-nDimEckPostRe-(nAnzMittelPfost*nDimMittelPfost) ) /(nAnzMittelPfost+1);
		if (nAnzMittelPfost== 1 && ppsMittelpfosten==1 && PunktAnz==5 ) 
			dbAbstand=vx.dotProduct(ptFirstpunkt-ptElementOrg) - nDimEckPofstLi-nDimMittelPfost/2 ;	
	
		Beam bmMittelpfosten,bmMittelpfosten1;
		Body bdMittelpfosten,bdMittelpfosten1;
		ptTemp=ptElementOrg+vx*nDimEckPofstLi;
		if (nSenkrechtnebenOeffnungen && _Opening.length() )   nAnzMittelPfost=_Opening.length();
			 
		Point3d ptLastPoint = ptElementOrg ;	
		
		for (int i = 0; i < nAnzMittelPfost; i++) 
			{
			if (nSenkrechtnebenOeffnungen &&  _Opening.length() > 0  )
				{	
				//Stab links von der Öffnung erzeugen				
				ptTemp =ptOeffnungOrg[i] +  (vy.dotProduct( ptElementOrg - ptOeffnungOrg[i] ))*vy;	//OrgPunkt vom Fenster auf die Schwelle des Elements projezieren und als Ausgangspunkt für den Stab verwende
				ptTemp =ptTemp  +  (vz.dotProduct( ptElementOrg - ptTemp   ))*vz;
				bmMittelpfosten1.dbCreate(ptTemp+vy*bmSchwelle.dW(),vy, vx,vz,100, nDimMittelPfost,pintEleStrk, 1, -1,- 1);
				bmMittelpfosten1.stretchDynamicTo(bmSchwelle);	
				bmMittelpfosten1.assignToLayer("Stab");   
				bmMittelpfosten1.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
				bdMittelpfosten1=Body(ptTemp,vy, vx,vz,dbElementHochFirst, nDimMittelPfost,pintEleStrk, 1, -1,-1); 
				if(bdMittelpfosten1.hasIntersection(bdRaemOrg))  bmMittelpfosten1.stretchDynamicTo(bmRaem);					
				if(bdMittelpfosten1.hasIntersection(bdMittelpfosten))  bmMittelpfosten1.dbErase();	
				_Beam.append(bmMittelpfosten1);
				//Stabrechts von der Öffnung erzeugen			
				ptLastPoint =	ptOeffnungUntenrechts[i] +   (vy.dotProduct( ptElementOrg - ptOeffnungUntenrechts[i] ))*vy;	
				ptLastPoint =ptLastPoint +  (vz.dotProduct( ptElementOrg - ptLastPoint ))*vz;
				bmMittelpfosten.dbCreate(ptLastPoint +vy*bmSchwelle.dW(),vy, vx,vz,100, nDimMittelPfost,pintEleStrk, 1, 1,- 1);
				bdMittelpfosten=Body(ptLastPoint ,vy, vx,vz,dbElementHochFirst, nDimMittelPfost,pintEleStrk, 1, 1,-1);
				}	
			else
				{
				//Standardmittelpfosten erzeugen
				ptTemp=	ptTemp+vx*dbAbstand;
				bmMittelpfosten.dbCreate(ptTemp+vy*bmSchwelle.dW(),vy, vx,vz,100, nDimMittelPfost,pintEleStrk, 1, 1,- 1);
				bdMittelpfosten=Body(ptTemp,vy, vx,vz,dbElementHochFirst, nDimMittelPfost,pintEleStrk, 1, 1,-1);
				}
			
			bmMittelpfosten.assignToLayer("Stab");
			bmMittelpfosten.assignToElementGroup(elElement ,TRUE,0,'Z');  // neu erzeugten stab zur elementgruppe hinzufügen
			bmMittelpfosten.stretchDynamicTo(bmSchwelle);		//Strecken der Mittelpfosten zu Schwelle und Raems	
			if(bdMittelpfosten.hasIntersection(bdRaemOrg))  bmMittelpfosten.stretchDynamicTo(bmRaem);	//Prüft auf Kollision ändert aber den Body nicht
			if(bdMittelpfosten.hasIntersection(bdMittelpfosten1))  bmMittelpfosten.dbErase();	
			_Beam.append(bmMittelpfosten);
							
	
			if (PunktAnz==5 )   
				{			
				 double dbDachneigung = 90-(bmRaem.vecX().angleTo (vy)) ;
		 		Vector3d vecMoveOben=vy*+(bmRaem.dW()/ (cos(dbDachneigung )));
				Point3d ptSchnittpunkt=ptFirstpunkt-vecMoveOben;		
				Cut ct1(ptSchnittpunkt,-bmRaem.vecY());
				Cut ct2(ptSchnittpunkt,bmRaem2.vecY());
				bmMittelpfosten.addToolStatic(ct1,1);
				bmMittelpfosten.addToolStatic(ct2,0);
				}		
	
			ptTemp=	ptTemp+vx*nDimMittelPfost; 		//Neuen Startpunkt berechnen		
			}
	//Prüfen ob eine Kollison zwischen einem Eckpfosten und einem Mittelpfosten besteht.
	//Möglich wenn Stäbe neben Fensterplatziert wurden  !
		Body bdEckpfostenLi = 	bmEckpfostenOrg.envelopeBody();
		Body bdEckpfostenRe = 	bmEckpfosten2.envelopeBody();
		for (int i = 0; i < _Beam.length(); i++)     //Schleife über alle Mittelpfosten  
			{
			_Beam[i].setColor(32);
			_Beam[i].setName("Mittelpfosten");
			_Beam[i].setMaterial(strMaterial);
			_Beam[i].setGrade(strSchnittklasse);	
			Body bd = _Beam[i].envelopeBody();
			if (bdEckpfostenLi.hasIntersection(bd) )
				{
				_Beam[i].dbErase();
				continue;
				}
			if (bdEckpfostenRe.hasIntersection(bd) )
				{
				_Beam[i].dbErase();
				continue;
				}
			}			
			

	//Raems schneiden
		
		ct=Cut(ptElementOrg ,-vx);        // gerader Schnitt links
		bmRaem.addToolStatic(ct,1);
		ct=Cut(ptTraufe2,vx);       		 // gerader Schnitt rechts
		bmRaem.addToolStatic(ct,1);
				
		if(vecElementHoeheLinks.length()<nDimSchwelle+nDimRaem) 
			ct=Cut(ptElementOrg+nDimSchwelle*vy ,-vy);	
			
		bmRaem.addToolStatic(ct,0);		
		ct=Cut(ptTraufe2,vx);		
		
		if(dbElementHoeheRechts<nDimSchwelle+nDimRaem) 	
			ct=Cut(ptElementOrg+nDimSchwelle*vy ,-vy);
		
		if (PunktAnz<5) 
			bmRaem.addToolStatic(ct,0);				
		if (PunktAnz==5) 
			bmRaem2.addToolStatic(ct,1);		
		
	//Falls 2 Raems diese in der Mitte verschneiden
		if (PunktAnz==5) 
			{
			ct=Cut(ptFirstpunkt,vx);
			bmRaem.addToolStatic(ct,1);
			ct=Cut(ptFirstpunkt,-vx);
			bmRaem2.addToolStatic(ct,1);
			}	
			
	//Falls Schwelle größer als die Höhe Eck anschneiden
		Cut ctTraufeOrg (ptTraufeOrg ,-vecYRaem);		
		Cut ctTraufe2 (ptTraufe2,-vecYRaem);
		
		if ( vecElementHoeheLinks.length()<nDimSchwelle) 
			{					
			bmSchwelle.addToolStatic(ctTraufeOrg ,0);				
			bmSchwelle.addToolStatic(ctTraufe2 ,0);
			}	
		if ( dbElementHoeheRechts<nDimSchwelle) 
			bmSchwelle.addToolStatic(ctTraufe2 ,0);			
		

	}//Ende der Schleife über alle Elemente
eraseInstance();
return;



















#End
#BeginThumbnail















#End
