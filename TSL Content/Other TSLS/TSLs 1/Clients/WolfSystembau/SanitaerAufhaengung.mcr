#Version 7
#BeginDescription
V 1.0                                    AST                                       07.09.04
Tragendes Holz für Waschbecken zwei senkrechte Stäbe müssen gewählt werden; zwischen diesen wird ein waagrechter Stab erzeugt.
Es wird überprüft, ob der neu erzeugte Stab mit mit anderen Stäben kollidiert --> ja - wird dieser geteilt.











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
Unit(1, "mm"); // script uses mm
CoordSys csElement, csBeamTemp; 
Element elHulle; 
Point3d ptIntersectPointsSorted[0], ptIntersect1, ptIntersect2;
Body bdCounter;
Vector3d vecXCollide, vecYCollide, vecZCollide, vecXNew, vecYNew, vecZNew, vxElement, vyElement, vzElement;
double dbZone0Thickness;
int nBeamAlign; // "Iconseite", "Gegenseite", "Mitte"

double dbThickness[] = {U(40), U(60), dbZone0Thickness};	//dbZone0Thickness = _Beam[0].dH();// Dicke Zone0
double dbPlaceHeight[] = {U(450), U(850)};
PropDouble 	ppdPlaceHeight (0, dbPlaceHeight, T("Platzierung Höhe"), 1),
				ppdThickness (1, dbThickness, T("Dicke")),  //ppdThickness (1, dbZone0Thickness, T("Dicke")),  // Stabdicke Zone0
				ppdHeight (2, U(120), T("Höhe"));

String strPropIcon[] = {"Iconseite", "Gegenseite", "Mitte"};
PropString ppsIconOrConter(3, strPropIcon, "Platzierung",0);


if (_bOnInsert) 
{
	_Beam.append(getBeam (T("Stab 1 wählen"))); //Element- u. Beamauswahl
	_Beam.append(getBeam (T("Stab 2 wählen")));
	
	elHulle = _Beam[0].element();// hier holen wir das element von stab 1

	// Vectoren des Elements
	vxElement = elHulle.coordSys().vecX();
	vyElement = elHulle.coordSys().vecY();//parallel ZW
	vzElement = elHulle.coordSys().vecZ();// senkrecht element

	// prüfen, ob die gewählten beams parallel zum Y-Vector des Elements
	_Beam = vyElement.filterBeamsParallel(_Beam);
	if (_Beam.length() < 2)
	{
		reportNotice("\n" + "Gewählte Stäbe sind nicht parallel zur Wand!");
		return;
	}
	showDialog();
		
	if (ppsIconOrConter == strPropIcon[0]) nBeamAlign = 1;
	if (ppsIconOrConter == strPropIcon[1]) nBeamAlign = -1;
	if (ppsIconOrConter == strPropIcon[2]) nBeamAlign = 0;

	//Einfügepunkt zwischen beiden stäben
	_Pt0 = (_Beam[0].ptCen() + _Beam[1].ptCen())/2 + (_Beam[0].dD(vzElement) * 0.5 * vzElement) * nBeamAlign;
	_Pt0.setZ(elHulle.coordSys().ptOrg().Z() + ppdPlaceHeight);

	//Neuen Stab (Querstab) erzeugen
	Beam bmNew;
	bmNew.dbCreate(_Pt0, vxElement, vyElement ,vzElement,
    				              U(200),  //Länge - nachdem gestreckt wird und wir vorher nicht wissen wie groß der abstand ist
                  			  ppdHeight,  //Höhe
			                    ppdThickness,  //Dicke
                  			  0, 1, nBeamAlign * -1);

	bmNew.assignToElementGroup(elHulle,TRUE,0,'E');  // neu erzeugten stab zur elementgruppe hinzufügen
	bmNew.setColor(_Beam[0].color());
	bmNew.stretchDynamicTo(_Beam[0]);
	bmNew.stretchDynamicTo(_Beam[1]);

	Beam arAllBeams[] = elHulle.beam();
	Body bdNew;
	Beam bmCollide, bmSplitCreated, bmNewCopy, bmAllNewBeams[0];
		
	// Stab kopieren
	bmNewCopy = bmNew.dbCopy();
	bmNewCopy.transformBy(vyElement * ppdHeight);

	bmAllNewBeams.append(bmNew);
	bmAllNewBeams.append(bmNewCopy);	//reportNotice("Neue Stäbe" + bmAllNewBeams.length());  
	
	for (int j = 0; j < bmAllNewBeams.length(); j++)		// neu erzeugte Beams (waagrecht)
	{ 		
		bmNew = bmAllNewBeams[j];
		bdNew = bmNew.envelopeBody();
		bmSplitCreated = bmNew;

  		for (int i = 0; i<arAllBeams.length(); i++)
  		{
	    		bdCounter = arAllBeams[i].realBody();
	
			if (bdNew.hasIntersection(bdCounter)) // auf Kollision prüfen
			{
				reportMessage("\nIntersection.");
		      	bmCollide = arAllBeams[i];	   // bmCollide.setColor(3);
				
				vecXCollide = bmCollide.vecX();	vecXNew = bmNew.vecX();
				vecYCollide = bmCollide.vecY();	vecYNew = bmNew.vecY();
				vecZCollide = bmCollide.vecZ();	vecZNew = bmNew.vecZ();			

				// Line u. Plane für intersect vorbereiten
				Line lnNew(bmNew.ptCen(), vecXNew);//lnNew.vis(7);
				Plane pnCollide(bmCollide.ptCen(), bmCollide.vecD(vecXNew));//pnCollide.vis(6);

				// find intersecting points of lnNew and pnCollide
				ptIntersect1 = lnNew.intersect(pnCollide, bmCollide.dD(vecYCollide) * 0.5);	ptIntersect1.vis(1);
				ptIntersect2 = lnNew.intersect(pnCollide, bmCollide.dD(vecYCollide) * -0.5);	ptIntersect2.vis(2);

				// alle Intersect-Points in Array
				Point3d ptIntersectPoints[0]; // diese Variable muss in dieser Schleife deklariert werden!!!!!!!
				ptIntersectPoints.append(ptIntersect2);
				ptIntersectPoints.append(ptIntersect1); // reportNotice(ptIntersectPoints.length() + "\n");
				
				// in Laufrichtung sortierte Punkte
				ptIntersectPointsSorted = Line(bmNew.ptCen(), -vecXNew).orderPoints(ptIntersectPoints); // vecXNew.vis(bmNew.ptCen(), 7);

				// dbSplit gibt den neu entstandenen Beam zurück
				bmSplitCreated = bmSplitCreated.dbSplit(ptIntersectPointsSorted[0], ptIntersectPointsSorted[1]);  // bmSplitCreated.setColor(i);	
				//bmSplitCreated.setColor(i); 
    			}
    		else
    			{reportMessage("\nKEINE Intersection.");}
		}
	}

eraseInstance();

}// _bOnInsert










#End
#BeginThumbnail









#End
