#Version 8
#BeginDescription
/// Version 1.3   th@hsbCAD.de   29.04.2010
/// Vorgabeseite Dichtband = rechts
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt ein oder mehrere Dichtbänder zwischen Deckenelementen.
/// </summary>

/// <insert Lang=de>
/// Dieses TSL wird in der Regel automatisiert bei der Definition der Verteilung und der Erzeugung
/// der Deckenelemente generiert. Es kann jedoch auch bei Bedarf manuell für eine Verbindung aus mehreren 
/// Elementen oder für eine gesamte Etage eingefügt werden
/// </remark>

/// <command "Seite wechseln" Lang=de>
/// Die Seite der Elemente kann entweder über den Griff oder über den Kontextbefehl 'Seite wechseln' angepaßt werden.
/// </remark>

/// <remark Lang=de>
/// Um längsstöße zu erkennen werden alle Elemente in der selben Flucht und Etage zusammengefaßt. Dies ist bei Elementen,
/// welche baulich nicht zusammengefaßt werden manuell zu korrigieren.
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.3   th@hsbCAD.de   29.04.2010
/// Vorgabeseite Dichtband = rechts
/// Version 1.2   th@hsbCAD.de   21.01.2010
/// Einfügeverhalten bei teilweise vorhandenen Dichtbändern korrigiert
/// Version 1.1   th@hsbCAD.de   21.01.2010
/// Fugen bis zu 10mm zwischen zwei Elementkonturen zulässig
/// Doppeltes Einfügen unterdrückt
/// Version 1.0   th@hsbCAD.de   16.12.2009
/// initial



// basics and props
	U(1,"mm");
	double dEps(U(0.1));

	PropInt nColor(0,7,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
	
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		
		PrEntity ssE(T("|Select one or multiple floor elements for first side of sealing|"), ElementRoof());
		if (ssE.go())
			_Element = ssE.elementSet(); 
		
		if (_Element.length()<1)
		{
			eraseInstance();
			return;
		}
				
		Element elB[0];
		PrEntity ssB(T("|Select one or multiple floor elements of other side of sealing|" + " " + T("|<Enter> for entire floor|")), ElementRoof());
		if (ssB.go())
			elB= ssB.elementSet(); 
		
		// single connection mode	
		Map mapB;
		if (elB.length()>0)
		{
			_Map.setInt("Mode",1);	
			for (int f=0; f<elB.length(); f++)
				mapB.setEntity(elB[f].handle(), elB[f]);		
			_Map.setMap("B",mapB);	
		}	
			
		return;	
	}	
// end on insert	

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

// this script has various modes
	// Mode = 0	collector mode, all element connections are deteced, each connection spot receives one separate instance
	// Mode = 1  separate instance for each sealing
	int nMode = _Map.getInt("Mode");

// mode 0
	if (nMode==0)
	{
		Element el[0];
		Group gr = _Element[0].elementGroup();
		Group grFloor(gr.namePart(0)+"\\" + gr.namePart(1));
		Entity entFloor[] = grFloor.collectEntities(true,ElementRoof(),_kModelSpace);
		for (int e=0; e<entFloor.length(); e++)
		{
			ElementRoof elRoof = (ElementRoof)entFloor[e];
			if (elRoof.bIsValid())	
			{
				el.append(elRoof);;	
			}
		}
		
		int nSelectedA[el.length()],nSelectedB[el.length()];
		for (int e=0; e<el.length(); e++)	
		{	
			Element elA[0], elB[0];
			// coordsys to stretch the element pp
			CoordSys cs;
			cs.setToAlignCoordSys(el[e].ptOrg(),el[e].vecX(),el[e].vecY(), el[e].vecZ(),el[e].ptOrg(),el[e].vecX(),el[e].vecY()*U(10000), el[e].vecZ());
			PlaneProfile ppEnvelopeA = PlaneProfile(el[e].plEnvelope());
			ppEnvelopeA.transformBy(cs);
			
			// append the main elememnt
			if (!nSelectedA[e])
			{
				elA.append(el[e]);
				nSelectedA[e]=true;
			}
			
			// find adjacent in length
			for (int f=0; f<el.length(); f++)	
			{	
				if (el[e]==el[f]) continue;
				PlaneProfile ppEnvelopeB = PlaneProfile(el[f].plEnvelope());
				ppEnvelopeB.intersectWith(ppEnvelopeA);
				if (ppEnvelopeB.area()>pow(dEps,2) && elA.find(el[f])<0)
				{
					elA.append(el[f]);
					nSelectedA[f]=true;
				}
			}
			
			// find adjacent to left side
			for (int g=0; g<el.length(); g++)	
			{
				for (int f=0; f<elA.length(); f++)	
				{	
					if (elA.find(el[g])>-1 || nSelectedB[g]) continue;
					
					ppEnvelopeA = PlaneProfile(elA[f].plEnvelope());
					ppEnvelopeA.transformBy(-elA[f].vecX()*(U(10)+dEps));
					PlaneProfile ppEnvelopeB = PlaneProfile(el[g].plEnvelope());
					ppEnvelopeB.intersectWith(ppEnvelopeA);
					if (ppEnvelopeB.area()>pow(dEps,2) && elB.find(el[g])<0)
					{
						elB.append(el[g]);
						nSelectedB[g]=true;
					}
				}
			}

			// elA and elB build the set which do connect
			Map mapA, mapB;
			for (int f=0; f<elA.length(); f++)	
			{		
				mapA.setEntity(elA[f].handle(), elA[f]);	
				elA[f].plEnvelope().vis(e+2);
			}
			for (int f=0; f<elB.length(); f++)	
			{	
				mapB.setEntity(elB[f].handle(), elB[f]);							
				elB[f].plEnvelope().vis(e+2);
			}	
			
			if (elA.length()>0 && elB.length()>0)
			{
				// declare the tsl props
				TslInst tslNew;
				String sScriptName = scriptName(); // name of the script
				Vector3d vUcsX = elA[0].vecX();
				Vector3d vUcsY = elA[0].vecY();
				Beam bmAr[0];
				Entity entAr[0];
				Point3d ptAr[0];
				int nArProps[0];
				double dArProps[0];
				String sArProps[0];
				
				Map mapTsl;				
				nArProps.append(nColor);
				sArProps.append(sDimStyle);
				
				ptAr.append(elA[0].ptOrg());
				for (int f=0; f<elA.length(); f++)
					entAr.append(elA[f]);
				mapTsl.setMap("A",mapA);
				mapTsl.setMap("B",mapB);
				mapTsl.setInt("Mode",1);
				
				tslNew.dbCreate(sScriptName , vUcsX , vUcsY , bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace,mapTsl); // create new instance
								
			}					
		}
		eraseInstance();
		return;
	}// end mode 0
	
// mode 1______________________________________________________________________________________________________________________________________________
	// the instance is always attached to the right element of a potential connection
	else
	{
		
		// test if one of the A elements has this type of instance attached
		for (int e=0; e<_Element.length();e++)
		{
			// get all tsl's attached
			TslInst tslEl[] = _Element[e].tslInst();
			for (int t=0; t<tslEl.length();t++)
			{
				// the tsl might be attached to multiple elements. keep on testing for those where the element is part of the mapA elements
				Map mapA = tslEl[t].map().getMap("A");
				for (int m=0; m<mapA .length(); m++)	
				{
					Entity ent = mapA.getEntity(m);
					// the map entry is a valid roofelement
					if(ent.bIsValid() && ent.bIsKindOf(ElementRoof()))
					{
						Element el = (Element)ent;
						if (el==_Element[e] && 								// the element from map and the looped element must be the same
							tslEl[t] != _ThisInst && 						// the tsl from the array must be different from this one (this is also in the list)
							scriptName()==tslEl[t].scriptName() && 		// of course it must be the same tsl
							tslEl[t].map().getInt("Mode")==1)				// and finally we have different modes: disregard the caller mode = 0
						{
							reportMessage(TN("|Duplicate found in Element|") + " " +_Element[e].number() +" " + T("|Tool will be deleted|"));
							eraseInstance();
							return;
							
						}
					}// end valid el
				}// nex m map
			}// next t tsl
		}// next e element
	
		
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
				
		Element elA[0], elB[0];
		elA.append(_Element);
		
		Vector3d vx, vy, vz;
		Point3d ptOrg;
		vx = elA[0].vecX();
		vy = elA[0].vecY();
		vz = elA[0].vecZ();
		ptOrg = elA[0].ptOrg();
		
		// get the B from map
		Map mapB = _Map.getMap("B");
		for (int m=0; m<mapB.length(); m++)	
		{
			Entity ent = mapB.getEntity(m);
			if(ent.bIsValid() && ent.bIsKindOf(ElementRoof()))
				elB.append((ElementRoof)ent);		
		}
		
	// erase if not enough elements in the set
		if (elA.length()<1 || elB.length()<1)
		{
			eraseInstance();
			return;	
		}	
	// flag side
		if (!_Map.hasInt("Flip")) _Map.setInt("Flip",1);
		int nFlip = _Map.getInt("Flip");		
		
	// add triggers
		String sTrigger[] = {T("|Flip Side|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	

	// trigger0:Flip Side						
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{	
			nFlip  *=-1;
			_Map.setInt("Flip",nFlip);	
		}
		
	// flip side by dragging the origin
		if (_kNameLastChangedProp == "_Pt0")
		{	
			int bInA = false;
			for(int e=0;e<_Element.length();e++)
				if (PlaneProfile(_Element[e].plEnvelope()).pointInProfile(_Pt0)==_kPointInProfile)
					bInA = true;					
			if 	(bInA)
				nFlip =-1;
			else
				nFlip = 1;
			_Map.setInt("Flip",nFlip);			
		}	
	
	// swap elements if flipped
		if (nFlip<0)
		{
			Element elTmp[0];
			elTmp = elA;
			elA = elB;
			elB = elTmp;	
		}
		
		vx = elA[0].vecX();
		vy = elA[0].vecY();
		vz = elA[0].vecZ();
		ptOrg = elA[0].ptOrg();		
		
	// set the main direction, positive means left unflipped, negative right unflipped	
		Vector3d vxDir = -vx*nFlip;
		
		PlaneProfile ppA, ppB;
		for (int f=0; f<elA.length(); f++)	
		{	
			if (ppA.area()<pow(dEps,2))
				ppA = PlaneProfile(elA[f].plEnvelope());
			else
				ppA.unionWith(PlaneProfile(elA[f].plEnvelope()));	
		}

		for (int f=0; f<elB.length(); f++)	
		{							
			if (ppB.area()<pow(dEps,2))
				ppB = PlaneProfile(elB[f].plEnvelope());
			else
				ppB.unionWith(PlaneProfile(elB[f].plEnvelope()));	
		}		
		
		// extent to find merge area
		double dMergeGap = U(10);
		ppA.shrink(-dMergeGap);
		ppA.transformBy(_ZW*U(100));

		ppB.shrink(-dMergeGap );		
		ppB.transformBy(_ZW*U(100));
		//
		
		PlaneProfile ppMerge = ppA;
		ppMerge.intersectWith(ppB);
		ppMerge.shrink(-U(30));
		ppA.shrink(dMergeGap );
		ppA.intersectWith(ppMerge);	
		ppB.shrink(dMergeGap );
		ppB.intersectWith(ppMerge);	
		ppA.vis(1);	
		//ppB.vis(2);
		ppMerge = ppA;
		ppMerge.unionWith(ppB);			
		//ppMerge.shrink(U(1));
		//ppMerge.vis(3);


	// set _Pt0
		Point3d ptRef = ppMerge.extentInDir(vx).ptMid();
		Line ln(ptRef,vy);
		//the ptRef should be closest to the element A
		Point3d ptClose = ppA.closestPointTo(ptRef);
		ptRef.transformBy(vxDir*vxDir.dotProduct(ptClose-ptRef));
		ptRef.vis(3);
		
		if (_bOnDbCreated)
			_Pt0 = ln.ptOrg()- vxDir * U(100);
		_Pt0 = ln.closestPointTo(_Pt0)- vxDir * U(100);

	// detect all beams in the merging area	of the B elements
		Beam bmAAll[0], bmBAll[0], bmA[0], bmB[0];
		PlaneProfile ppElement[elA.length()];
		for (int f=0; f<elA.length(); f++)
		{
			Beam bmAAll[0];
			bmAAll.append(elA[f].beam());
			for (int b=0; b<bmAAll.length(); b++)
			{
				PlaneProfile ppBm = bmAAll[b].realBody().shadowProfile(Plane(ptOrg, vz));
				PlaneProfile ppBmX = bmAAll[b].realBody().shadowProfile(Plane(ptOrg, vxDir));
				ppBm.intersectWith(ppMerge);
				if (ppBm.area() > pow(dEps,2)&& bmAAll[b].myZoneIndex()==0)
				{
					bmA.append(bmAAll[b]);	
					//bmAAll[f].realBody().vis(1);
					if (ppElement[f].area()<pow(dEps,2))
						ppElement[f]=ppBmX;
					else
						ppElement[f].unionWith(ppBmX);
				}
			}			
		}			
		for (int f=0; f<elB.length(); f++)	
			bmBAll.append(elB[f].beam());			
			

		for (int f=0; f<bmBAll.length(); f++)
		{
			PlaneProfile ppBm = bmBAll[f].realBody().shadowProfile(Plane(elA[0].ptOrg(), elA[0].vecZ()));
			ppBm.intersectWith(ppMerge);
			if (ppBm.area() > pow(dEps,2) && bmBAll[f].myZoneIndex()==0)
			{
				bmB.append(bmBAll[f]);	
				//bmBAll[f].realBody().vis(2);
			}
		}

	// calculate a contact area
		PlaneProfile ppSealingA;
		for (int f=0; f<bmA.length(); f++)	
		{	
			PlaneProfile ppBm = bmA[f].realBody().shadowProfile(Plane(elA[0].ptOrg(), vxDir));				
			if (ppSealingA.area()<pow(dEps,2))
				ppSealingA= ppBm ;
			else
				ppSealingA.unionWith(ppBm);	
		}
		PlaneProfile ppSealingB;
		for (int f=0; f<bmB.length(); f++)	
		{	
			PlaneProfile ppBm = bmB[f].realBody().shadowProfile(Plane(elA[0].ptOrg(), vxDir));				
			if (ppSealingB.area()<pow(dEps,2))
				ppSealingB= ppBm ;
			else
				ppSealingB.unionWith(ppBm);	
		}


	// the real outer Sealing shape
		PlaneProfile ppSealing=ppSealingA;//(CoordSys(ptOrg,vx,vy,vz));
		//ppSealing.unionWith(ppSealingA);
		ppSealing.intersectWith(ppSealingB);


	// the inner and outer
		PLine plRings[] = ppSealing.allRings();
		int bIsOp[] = ppSealing.ringIsOpening();
				
				
		//ppSealing=PlaneProfile();		
		PLine plInners[0];
		for (int r=0; r<plRings.length(); r++)	
		{
			if (!bIsOp[r])
			{
				PLine plOuter, plInner;
				plOuter = plRings[r];
				PlaneProfile ppInner(CoordSys(ptOrg,vxDir.crossProduct(-vz),vz,vxDir));
				ppInner.joinRing(plOuter,_kAdd);
				ppInner.shrink(U(20));
				PLine plRingsInner[] = ppInner.allRings();	
				if (plRingsInner.length()>0)
				{
					plInner = plRingsInner[0];
					plInners.append(plInner);
				}
				else
				{
					continue;
				}
			
				ppSealing.joinRing(plInner,_kSubtract);
				
				//dp.draw(ppOuter,_kDrawFilled);		
			}	
		}
		//ppSealing.vis(6);	
				
	// loop all A elements
		for (int f=0; f<elA.length(); f++)
		{
			assignToElementGroup(elA[f],false,0,'E');
			
		// display text	
			Point3d pt = Line(_Pt0,vy).closestPointTo(elA[f].segmentMinMax().ptMid());
			
			
			Display dpElem(nColor), dpElemX(nColor);
			dpElemX.dimStyle(sDimStyle);
			dpElemX.addHideDirection(vz);
			dpElemX.addHideDirection(-vz);		
			dpElemX.elemZone(elA[f],0, 'I');
	
			dpElem.addHideDirection(vx);
			dpElem.addHideDirection(-vx);			
			dpElem.dimStyle(sDimStyle);
			dpElem.elemZone(elA[f],0, 'I');
			
			// display txt
			String s = "Dichtband";
			if (_bOnDebug) s = s+ " " + elA[f].number() + " myHandle: " + _ThisInst.handle();
			dpElem.draw(s,pt, -vy,vx,0,0,_kDevice);			
					
		// display only the Sealing which is relevant for this element
			//ppElement[f].vis(f);
			PlaneProfile ppThis= ppElement[f];//(plRec);
			ppThis.transformBy(vx*vx.dotProduct(ptRef-ppThis.coordSys().ptOrg()));
			ppThis.intersectWith(ppSealing);
			// this is a workaround as on flipped direction the subtraction did nort work for some reason
			for (int i=0; i<plInners.length(); i++)
				ppThis.joinRing(plInners[i],_kSubtract);
			ppThis.vis(2);
			dpElemX.draw(ppThis,_kDrawFilled);
		}				
	}	
	
	
#End
#BeginThumbnail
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
$`'__V44`
`

#End
