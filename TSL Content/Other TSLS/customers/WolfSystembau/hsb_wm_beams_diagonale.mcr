#Version 7
#BeginDescription
Version 1.1   02.11.2006   Stieglbauer Hans

Zum erzeugen von Diagonalen im Wandprogramm.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords Element;
#BeginContents
//basics and props
	U(1,"mm");
	PropInt  pnDim(0,U(60),T("Breite der Diagonale"));
//onInsert
	if (_bOnInsert)
		{
		_Element.append(getElement());	
		_Pt0=getPoint();		
		return;
		}
//end bOnInsert

if(_Element.length()<1)
			{
			reportWarning("Kein Element ausgewählt");
			eraseInstance();
			return;	
			}	
			
//Standards		
	CoordSys csElement = _Element[0].coordSys();   //    Koordinatensystem des  Element 
	Point3d ptElementOrg = csElement.ptOrg();	  
	Vector3d vx = csElement.vecX();	    
	Vector3d vy = csElement.vecY();
	Vector3d vz = csElement.vecZ();
	
//Collect Beams
	Beam bmStaebe[0];	
	Beam bmTemp[0];
	bmStaebe=_Element[0].beam();   // alle Stäbe des Element auslesen
	for (int i=0; i<bmStaebe.length(); i++)
		{
		if (bmStaebe[i].myZoneIndex() != 0 )continue;   
		if(bmStaebe[i].name("name") != "Diagonale") bmTemp.append(bmStaebe[i]);
		}
	bmStaebe=bmTemp;	
	
//Änderungen an Stäben erkennen 	
	for (int i=0; i<bmStaebe.length(); i++)
		{
		_Entity.append(bmStaebe[i]);
		setDependencyOnEntity(_Entity[i]);
		}	
	
//PlaneProfile aus allen Staeben erzeugen	
	PlaneProfile pp;	
	for (int i=0; i<bmStaebe.length(); i++)
		{	
		PlaneProfile ppBm=bmStaebe[i].realBody().shadowProfile(Plane (ptElementOrg,vz ) )  ;	
		ppBm.shrink(U(-10));       //ppBm.vis(i);		
		if(pp.area()<U(10) )
			pp=ppBm;
		else
			pp.unionWith(ppBm);
		}				
	pp.shrink(U(10)); 
	pp.vis(3);

//Suche alle Innere Ringe
	int	nisOp[0];   
	PLine pl[0];
	pl=pp.allRings();       
	nisOp=pp.ringIsOpening() ;

//Suchen des gewählten Rings und ermitteln der dazugehörigen Polylinie
	PLine plMeinRing;
	for (int i=0; i<pl.length(); i++)		
		{
		PlaneProfile ppTest(pl[i]);
		if(nisOp[i] && ppTest.pointInProfile(_Pt0) !=_kPointOutsideProfile)	
			plMeinRing=pl[i];
		}
		
//Prüfe ob MeinRing gültig ist, dh ob der gewählte Punkt auch in einem Ring ist und ob der Ring mindestens 4 Eckpunkte hat
	Point3d ptPl[]=plMeinRing.vertexPoints(true);
	if( ptPl.length()<4  )	
		{
		reportWarning("ungültiger Punkt");
		eraseInstance();
		return;	
		}	
		
//Polylinie vergrössern
	CoordSys csScale;
	Point3d ptPlCen;
	ptPlCen.setToAverage(ptPl);
	ptPlCen.vis(4);
	csScale.setToAlignCoordSys(ptPlCen,vx,vy,vz,ptPlCen,vx*1.001,vy*1.001,vz*1.001);
	plMeinRing.transformBy(csScale);	
		
//Temporärer Body um verschneidungen zu finden
	Body bd(plMeinRing, vz*_Element[0].dBeamWidth(),-1); 
	bd.vis(5);
	Beam bmRahmen[0];
	bmRahmen=bd.filterGenBeamsIntersect(bmStaebe);
		
//Suche Startpunkt		
	double dbDist=U(100000);
	Point3d ptStart;	
	for (int i=0; i<ptPl.length(); i++)		
		{
		double dbTemp=Vector3d(_Pt0-ptPl[i]).length();
		if (dbTemp<dbDist) 
			{
			dbDist=dbTemp;
			ptStart=ptPl[i];
			}
		}
	ptStart.vis(2);
	
//Suche Gegenüberliegenden Schnittpunkt
	Point3d ptX[0];	
	ptX=plMeinRing.intersectPoints(ptStart,ptPlCen-ptStart);
	
//Suche Endpunkt		
	dbDist=U(100000);
	Point3d ptEnd;	
	for (int i=0; i<ptPl.length(); i++)		
		{
		if(ptX.length()>1)
			{
			double dbTemp=Vector3d(ptX[1]-ptPl[i]).length();
			if (dbTemp<dbDist) 
				{
				dbDist=dbTemp;
				ptEnd=ptPl[i];
				}
			}
		}
	ptEnd.vis(2);	
		
//Suchen des Vektors für die Diagonale
	Vector3d vecStab=ptEnd-ptStart;
	vecStab.normalize();		
	
//Body für Stab generieren
	Body bdDiagonale(ptStart-vecStab*U(200),vecStab, vecStab.crossProduct(vz), vz, (ptEnd-ptStart).length()/2, pnDim,_Element[0].dBeamWidth(),1,0,0); 
	bdDiagonale.vis(6);	
	Body bdDiagonaleend(ptEnd+vecStab*U(200),-vecStab, -vecStab.crossProduct(vz), vz, (ptEnd-ptStart).length()/2, pnDim,_Element[0].dBeamWidth(),1,0,0); 
	bdDiagonaleend.vis(7);
	
//Kollisionen suchen	
	Beam bmStretchTo[] = bdDiagonale.filterGenBeamsIntersect(bmRahmen);
	Beam bmStretchTo2[] = bdDiagonaleend.filterGenBeamsIntersect(bmRahmen);
	
//Diagonale zeichnen
	Beam bmDiagonale;
	
//löschen der vorhandenen Diagonale
	Entity ent=_Map.getEntity("Diagonale");
	bmDiagonale= (Beam)ent;						
	bmDiagonale.dbErase();
	_Map.removeAt("Diagonale",1);

//Diagonale zeichnen
		bmDiagonale.dbCreate(ptStart-vecStab*U(200),vecStab, vecStab.crossProduct(vz), vz, (ptEnd-ptStart).length()+U(400), pnDim,_Element[0].dBeamWidth(),1,0,0); 
		bmDiagonale.assignToLayer("Stab");
		bmDiagonale.setName("Diagonale");		
		bmDiagonale.setColor(32);
		bmDiagonale.assignToElementGroup(_Element[0] ,TRUE,0,'Z');  // Neu erzeugten Stab zur Elementgruppe hinzufügen
					
		_Map.setEntity("Diagonale",bmDiagonale);
		reportMessage("\nEine Diagonale gezeichnet");
		

//Diagonale beim Start schneiden
	Vector3d vecCut;
	for (int i=0; i<bmStretchTo.length(); i++)	
		{
		vecCut=bmStretchTo[i].vecD(-vecStab);
		Point3d ptSchnitt=bmStretchTo[i].ptCen() - bmStretchTo[i].dD(vecCut)/2*vecCut;
		Cut ct (ptSchnitt, vecCut);	
		bmDiagonale.addToolStatic(ct,0);
		}	
		
//Diagonale beim Ende schneiden
	for (int i=0; i<bmStretchTo2.length(); i++)	
		{
		vecCut=bmStretchTo2[i].vecD(vecStab);
		Point3d ptSchnitt=bmStretchTo2[i].ptCen() - bmStretchTo2[i].dD(vecCut)/2*vecCut;
		Cut ct (ptSchnitt, vecCut);	
		bmDiagonale.addToolStatic(ct,0);
		}
		
//_Pt0 auf Achse der Diagonale verschieben
	Vector3d vecy = 	vecStab.crossProduct(vz);	
	double dbAbstandzuOrg = vecy .dotProduct(_Pt0-ptStart);	
	_Pt0=_Pt0-vecy*dbAbstandzuOrg ; 	//Alle Stäbe auf Ausgangsebene legen

//Display - Visualisierung der Verschneidung beim Startpunkt mittels eines PlaneProfiles
	Vector3d vecDisplayX=vx;
	Vector3d vecDisplayY=vy;

	if ((ptEnd-ptStart).dotProduct(vx) > 0)  vecDisplayX = -vx;
	if ((ptEnd-ptStart).dotProduct(vy) > 0)  vecDisplayY= -vy;
	if ((vecStab).dotProduct(vx) < 0)  vecStab= -vecStab;

		
	PLine plDisplay1(ptStart,ptStart-vecDisplayX*U(100));
	PLine plDisplay2(ptStart,ptStart-vecDisplayY*U(100));

	Display dp(122);
	dp.textHeight(U(5));
	dp.draw("Diagonale" , _Pt0, vecStab,vy, 0, 0);
	
	dp.draw(plDisplay1);
	dp.draw(plDisplay2);





#End
#BeginThumbnail

#End
