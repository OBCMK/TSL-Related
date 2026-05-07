#Version 7
#BeginDescription
V 1.1                        050704                 AST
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
PropDouble dHH(0,U(1000),T("Höhe"));
CoordSys csElement, csBeamTemp; 
Element elHulle; 
Point3d ptIntersectPointsSorted[0], ptIntersectPoints[0];

if (_bOnInsert) 
{
	//Element- u. Beamauswahl
	_Beam.append(getBeam (T("Stab 1 wählen")));
	_Beam.append(getBeam (T("Stab 2 wählen")));

//}// _bOnInsert

 
	elHulle = _Beam[0].element();// hier holen wir das element von stab 1 die funktion  

	// Vector in Richtung der Elementachse
	Vector3d vxElement = elHulle.coordSys().vecX();
	Vector3d vyElement = elHulle.coordSys().vecY();//parallel ZW
	Vector3d vzElement = elHulle.coordSys().vecZ();// senkrecht element

	//Einfügepunkt zwischen beiden stäben
	_Pt0 = (_Beam[0].ptCen() + _Beam[1].ptCen())/2;
	_Pt0.setZ(elHulle.coordSys().ptOrg().Z() + dHH);

	//Neuen Stab (Querstab) erzeugen
	Beam bmNew;
	bmNew.dbCreate(_Pt0,vxElement, vyElement ,vzElement,
    				              U(200), //Länge - nachdem gestreckt wird und wir vorher
			                             //nicht wissen wie groß der abstand ist
                  			   U(160), //Höhe
			                     U(40),  //Dicke
                  			   0,0,0);

	assignToElementGroup(elHulle,TRUE,0,'Z'); //neu erzeugten stab zur elementgruppe hinzufügen

	  //neu erzeugten Stab (der beim Erzeugen eine fixe Länge v. 200mm hat) strecken
	// inserts a contact entity. Only use on insert or other events.
	bmNew.stretchDynamicTo(_Beam[0]);
	bmNew.stretchDynamicTo(_Beam[1]);
  
	Beam arAllBeams[] = elHulle.beam();
	Body bdNew = bmNew.envelopeBody();

//Vorsicht: wird hier nicht envelopeBody() sondern realBody() verwendet, 
//wird keine Kollision erkannt, weil der realBody eine Länge gleich 0 hat,
//u. nur der envelopeBody eine Länge besitzt
		//  PropDouble pD1 (1, bdBody0.lengthInDirection(vxElement), "Alex");
		//  showDialog();

  	Body bdCounter;
	Beam bmCounter, bmCollide;
   
  	for (int i = 0; i<arAllBeams.length(); i++)
  	{
    		bdCounter = arAllBeams[i].realBody();

		if (bdNew.hasIntersection(bdCounter)) // auf Kollision prüfen
		{
			reportMessage("\nIntersection.");
	      	bmCollide = arAllBeams[i];	   bmCollide.setColor(5);
			//Line lnBeam0(bmChosen0.ptCen(), vx);
	
			Vector3d vecXCollide; vecXCollide = bmCollide.vecX();
			Vector3d vecYCollide; vecYCollide = bmCollide.vecY();
			Vector3d vecZCollide; vecZCollide = bmCollide.vecZ();
			//CoordSys csCollide = bmCollide.coordSys(); csCollide.vis(1);
			Vector3d vecXNew; vecXNew = bmNew.vecX();
			Vector3d vecYNew; vecYNew = bmNew.vecY();
			Vector3d vecZNew; vecZNew = bmNew.vecZ();

			// make Line and Plane to check intersection
			Line lnNew(bmNew.ptCen(), vecXNew);//lnNew.vis(7);
			Plane pnCollide(bmCollide.ptCen(), bmCollide.vecD(vecXNew));//pnCollide.vis(6);

			// find intersecting points of lnNew and pnCollide
			Point3d ptIntersect1, ptIntersect2;
			ptIntersect1 = lnNew.intersect(pnCollide, bmCollide.dD(vecYCollide) * 0.5);	ptIntersect1.vis(1);
			ptIntersect2 = lnNew.intersect(pnCollide, bmCollide.dD(vecYCollide) * -0.5);	ptIntersect2.vis(2);
	
			// add intersecting points to array
			ptIntersectPoints.append(ptIntersect2);
			ptIntersectPoints.append(ptIntersect1);
	
			reportNotice(ptIntersectPoints.length() + "\n");

			// sort points in direction of bmNew
			ptIntersectPointsSorted = Line(bmNew.ptCen(), vecXNew).orderPoints(ptIntersectPoints);
			vecXNew.vis(bmNew.ptCen(), 7);
    		}
    else
    		{reportMessage("\nKEINE Intersection.");}
	}  
	
	// in Laufrichtung sortierte Punkte
	Beam bmSplitCreated;
	bmSplitCreated = bmNew.dbSplit(ptIntersectPointsSorted[0], ptIntersectPointsSorted[0]);
	
	
	int i = 1;
      while (i < ptIntersectPointsSorted.length())
	{
		// dbSplit ==> gibt den (durch dbSplit) neu entstandenen Beam zurück ???????????????
		bmSplitCreated = bmSplitCreated.dbSplit(ptIntersectPointsSorted[i], ptIntersectPointsSorted[i]);			
		reportMessage("bmSplitCreated");
		bmSplitCreated.setColor(i);
		i = i + 1;
	}

}// _bOnInsert








#End
#BeginThumbnail







#End
