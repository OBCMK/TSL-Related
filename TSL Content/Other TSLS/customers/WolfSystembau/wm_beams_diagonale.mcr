#Version 7
#BeginDescription
Version 1.0    10.10.2006   Stieglbauer Hans / Thorsten Huck

Zum erzeugen von Diagonalen im Wandprogramm.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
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

//Standards
	if(_Element.length()<1)
		{
		eraseInstance();
		return;	
		}
		
	CoordSys csElement = _Element[0].coordSys();   //    Koordinatensystem des  Element 
	Point3d ptElementOrg = csElement.ptOrg();	  
	Vector3d vx = csElement.vecX();	    
	Vector3d vy = csElement.vecY();
	Vector3d vz = csElement.vecZ();
	
//Collect Beams
	Beam bmStaebe[0];
	bmStaebe=_Element[0].beam();
	for (int i=0; i<bmStaebe.length(); i++)
		if(bmStaebe[i].name("name") == "Diagonale") bmStaebe.removeAt(i);	
/*	for (int i=0; i<bmStaebe.length(); i++)
		{
			_Entity.append(bmStaebe[i]);
			setDependencyOnEntity(_Entity[i]);
		}	
	*/	
//PlaneProfile aus allen Staeben erzeugen	
	PlaneProfile pp;	
	for (int i=0; i<bmStaebe.length(); i++)
		{
			PlaneProfile ppBm=bmStaebe[i].realBody().shadowProfile(Plane (ptElementOrg,vz ) )  ;	
			ppBm.shrink(U(-10));
			//ppBm.vis(i);
			if(pp.area()<U(10) )
				pp=ppBm;
			else
				pp.unionWith(ppBm);
		}		
		pp.shrink(U(10));
		
//Suche alle Innere Ringe
	int	nisOp[0];   
	PLine pl[0];
	pl=pp.allRings();       
	nisOp=pp.ringIsOpening() ;

//Suchen des gewählten Rings	
//Ermitteln der dazugehörogen Polylinie
	PLine plMeinRing;
	for (int i=0; i<pl.length(); i++)		
	{
		PlaneProfile ppTest(pl[i]);
		if(nisOp[i] && ppTest.pointInProfile(_Pt0) !=_kPointOutsideProfile)	
			plMeinRing=pl[i];
	}
//Prüfe ob MeinRing gültig ist, dh ob der gewählte Punkt auch in einem Ring ist
	Point3d ptPl[]=plMeinRing.vertexPoints(true);
	if( ptPl.length()<4  )	
		{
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
	
	//Wenn es eine Diagonale gibt und der Einfügepunkt oder die Dimension werden geändert lösche die vorhandene Diagonale
		if(_Map.hasEntity("Diagonale"))   
			{
			if (  "_Pt0" ==_kNameLastChangedProp || "Breite der Diagonale" ==_kNameLastChangedProp)
				{
				Entity ent=_Map.getEntity("Diagonale");
				bmDiagonale= (Beam)ent;						
				bmDiagonale.dbErase();
				_Map.removeAt("Diagonale",1);
				}	
			}
		
	//Falls es kein Diagonale gibt wird eine gezeichnet
		if(!_Map.hasEntity("Diagonale")	)	
			{	
			bmDiagonale.dbCreate(ptStart-vecStab*U(200),vecStab, vecStab.crossProduct(vz), vz, (ptEnd-ptStart).length()+U(400), pnDim,_Element[0].dBeamWidth(),1,0,0); 
			bmDiagonale.assignToLayer("Stab");
			bmDiagonale.setName("Diagonale");		
			bmDiagonale.setColor(32);
			bmDiagonale.assignToElementGroup(_Element[0] ,TRUE,0,'Z');  // Neu erzeugten Stab zur Elementgruppe hinzufügen
			_Map.setEntity("Diagonale",bmDiagonale);
			}
	
	
	
//Diagonale beim Start schneiden
	for (int i=0; i<bmStretchTo.length(); i++)	
		{
		Vector3d vecCut=bmStretchTo[i].vecD(-vecStab);
		Point3d ptSchnitt=bmStretchTo[i].ptCen() - bmStretchTo[i].dD(vecCut)/2*vecCut;
		Cut ct (ptSchnitt, vecCut);	
		bmDiagonale.addToolStatic(ct,0);
		}
	
//Diagonale beim Ende schneiden
	for (int i=0; i<bmStretchTo2.length(); i++)	
		{
		Vector3d vecCut=bmStretchTo2[i].vecD(vecStab);
		Point3d ptSchnitt=bmStretchTo2[i].ptCen() - bmStretchTo2[i].dD(vecCut)/2*vecCut;
		Cut ct (ptSchnitt, vecCut);	
		bmDiagonale.addToolStatic(ct,0);
		}
				

	
		
//Visualisiere PlaneProfile	
Display dp(54);
// X-Griff für TSL erzeugen 
// X-Griff für TSL erzeugen 
dp.textHeight(U(25));
dp.draw("D" , _Pt0, vx,vy, 0, 0);

//dp.draw(pp,_kDrawFilled);
//	dp.draw(plMeinRing);




#End
#BeginThumbnail


#End
