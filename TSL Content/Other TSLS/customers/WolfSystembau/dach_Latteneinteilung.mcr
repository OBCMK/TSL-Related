#Version 7
#BeginDescription
Version 2.1              Stieglbauer Hans                    15.02.2006

Automatische Latteneinteilung nach Auswahl einer Dachfläche.
Teilt die Latten in ungefähr gewünschten Abstand auf. 
Setzt erste und letzte Latte auf richtigen Abstand und zeichnet Latten wenn gewünscht
auch über die Dachfläche.

ab V2.1  Ausrichtung der Stäbe verbessert.
              Automatische Gruppen zuweisung auf Dach-Latten.
























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");
Point3d ptTemp ;
Beam  bmLatte,bmAlleLatten[0],bmTemp;          // Dachlatten
double dbObergurtlaenge, dbTraufenlaenge, dbDachneigung ;        
PropDouble ppdSollAbstand            (1, U(385), T("gewünschter Abstand (mm)")),                    
                   ppdAbstandErsteLatte  (2, U(350), T(" Abstand der ersten Latte (mm)")),
                  ppdFirstAbstand            (3, U(50), T("Firstabstand (mm)")),
                 ppdLattenBreite             (4, U(50), T("Lattenbreite (mm)")),  
                ppdLattenHoehe             (5, U(50), T("Lattenhöhe (mm)")),   
               ppdAbstandzurDachflaeche (6, U(0), T("Abstand zur Dachfläche (mm)")),
             ppdUeberstandbeiDachflaeche (7, U(0), T("Überstand seitlich bei Dachfläche (mm)"));   
showDialog();
if (_bOnInsert) 
	{ ERoofPlane roofplane = getERoofPlane();
      _Entity.append(roofplane);
       return;
      }
if (_Entity.length()==0) return;
	ERoofPlane roofpl = (ERoofPlane)_Entity[0];
if (!roofpl.bIsValid()) return;
PLine plDachflaeche = roofpl.plEnvelope();

// Auslesen der Grippoints der Dachfläche und ermitteln der Vektoren des Koordinatensystems der Dachfläche
CoordSys cs = roofpl.coordSys();
Point3d punkte[] = roofpl.gripPoints() ; 	
cs.vis(1);
_Pt0 = cs.ptOrg();
Vector3d vecVX = cs.vecX();vecVX.vis(_Pt0,3);
Vector3d vecVY = cs.vecY();vecVY.vis(_Pt0,3);
Vector3d vecVZ = cs.vecZ();vecVZ.vis(_Pt0,3);

// Punkte sortieren auf der Y-Achse der Dachfläche und ermitteln der Obergurtlänge
Point3d ptArray1[] = Line(_Pt0,vecVY).orderPoints(punkte);
 int x = (ptArray1.length())-1;       //Anzahl der punkte im Array
double dbAbst = vecVX.dotProduct(ptArray1[x] - ptArray1[0]);     //Punkte auf selbe Achse projezieren
ptArray1[x] = ptArray1[x] - dbAbst *vecVX;
Vector3d vecObergurt =  ptArray1[0] -  ptArray1[x] ;
dbObergurtlaenge = vecObergurt.length();

//Obergurtlänge verlängern um das Stück, das es länger wird wenn Latten nicht auf Dachfläche liegen
dbDachneigung = 90-(vecVY.angleTo (_ZW)) ;  //Ermitteln der Dachneigung 
dbObergurtlaenge = dbObergurtlaenge + (tan (dbDachneigung)) * ppdAbstandzurDachflaeche ;

//Vektor X der Dachfläche prüfen ob er in Richtung Dachfläche zeigt
Point3d ptTemp2;
ptTemp2.setToAverage(punkte);    // Mittelpunkt aller Griffpunkte des Daches
if (vecVX.dotProduct(_Pt0-ptTemp2) > 0)
		vecVX = -vecVX;	

// Berechnen der Latteneinteilung
double dbLaenge = dbObergurtlaenge-ppdFirstAbstand - ppdAbstandErsteLatte  ;  
int nAnzahl = dbLaenge / ppdSollAbstand  ;
double dbAbstand =    dbLaenge/nAnzahl;         
double dbAbstand2 =  dbLaenge/(nAnzahl+1); 
// Ausgabe des gewählten Lattenabstands
reportNotice("\n\n" + "Auswertung der Latteneinteilung\n"+"(Ausgabe gerundet)\n\n"+
			 "Dachneigung\t= " + int(dbDachneigung)+("° \n")
                  +  "Soll Abstand\t= " +int(ppdSollAbstand)  +("mm\n\n")
                  + "Abstand1\t\t= " + int(dbAbstand) +("mm\n") 
                  +  "Abstand2\t\t= " + int(dbAbstand2) +("mm") );
              
// Auswahl des Abstandes anhand eines Vergleich mit dem Sollabstand
if ((ppdSollAbstand -dbAbstand) < (dbAbstand2-ppdSollAbstand  ))
          {dbAbstand = dbAbstand2;
           nAnzahl=nAnzahl+1;}
reportNotice("\n" + "\n"+
                     "Gewählter Abstand\t= "+ int(dbAbstand) +("mm"));

//Neue Gruppe erstellen
Group grpDachlatten("Dach\\Latten\\Seite 1"); 
int y=1;
while (grpDachlatten.bExists() ) grpDachlatten=Group ("Dach\\Latten\\Seite "+(y=y+1) );

// ZEICHNEN DER LATTENEINTEILUNG
_Pt0 = _Pt0 + ppdAbstandzurDachflaeche* vecVZ  ;    //Abstand zur Dachfläche beim Ausgangspunkt ändern  
_Pt0 = _Pt0 -  vecVX*ppdUeberstandbeiDachflaeche ; // Ausgangspunkt um Überstand bei Ortgang verschieben
plDachflaeche.transformBy(vecVZ * ppdAbstandzurDachflaeche); 
Point3d ptPunkte[0];
Vector3d vecLatten;
ptTemp = _Pt0 ;

//Zeichnen der Latteneinteilung
for (int i = 0; i < (nAnzahl+2) ; i++) 
	{
      ptPunkte = plDachflaeche .intersectPoints(ptTemp  ,vecVX); 
      while (ptPunkte.length()>=2)
		{    
		vecLatten=ptPunkte[1]-ptPunkte[0];
            dbTraufenlaenge=vecLatten.length(); 
         	 if (i==0)
			 bmLatte.dbCreate(ptPunkte[0], vecVX,vecVZ,vecVY,  dbTraufenlaenge,ppdLattenHoehe, ppdLattenBreite , 1,1,1); 
		 if (i>0)
            	bmLatte.dbCreate(ptPunkte[0], vecVX,vecVZ,vecVY,  dbTraufenlaenge,ppdLattenHoehe, ppdLattenBreite , 1,1,-1); 
            bmLatte.setName ("Schnittholz");
		bmLatte.setColor(54);
		grpDachlatten.addEntity(bmLatte);
		bmAlleLatten.append(bmLatte);
		ptPunkte.removeAt(0);  ptPunkte.removeAt(0);
		}
	 if (i==0) ptTemp = ptTemp + ppdAbstandErsteLatte*vecVY;   // Abstand der 1.Latte	
       if (i>0) ptTemp = ptTemp + dbAbstand*vecVY; 				 // Abstand restlichen Latten    
     	 } 


eraseInstance();	































#End
#BeginThumbnail


#End
