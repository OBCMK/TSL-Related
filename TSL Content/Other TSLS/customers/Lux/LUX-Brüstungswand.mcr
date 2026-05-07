#Version 8
#BeginDescription
/// Version 1.6   th@hsbCAD.de   16.06.2010
/// bugfix Division durch 0



Anwendung:
Die Vorwand muß mit der Icon-Gegenseite an der Hauptwand anliegen.
DIe Bohrungen können im Direktbearbeitungsmodus (Eigenschaft) einzelnd
editiert, geöscht etc. werden. Ist der Modus deaktiviert (Vorgabe), so 
kontrolliert LUX-Brüstungswand die Anzahl und Lage der Bohrungen.







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// erzeugt eine Brüstungswandverschraubung
/// </summary>

/// <remark Lang=de>
/// benötigt LUX-Bohrung
/// </remark>

/// History
/// Version 1.6   th@hsbCAD.de   16.06.2010
/// bugfix Division durch 0
/// Version 1.5   th@hsbCAD.de   16.04.2010
/// Bohrtiefe für evtentuell fehlende Zonen angepaßt
/// Version 1.4   th@hsbCAD.de   16.02.2009
///    - Griffe der Beschriftung ergänzt
///    - Vorgabehöhe bei fehlenden Kontaktstielen
/// Version 1.3   07.01.2009 AL
///    - Toolindex von 0 auf 3 geä. --> Maschinenoptimierung
/// Version 1.2   th@hsbCAD.de   14.11.2008
///    - Bezugsmaß der Bohrungen ist der Rahmen und nicht mehr die Kontaktfläche
/// Version 1.1   th@hsbCAD.de   06.11.2008
///    - erzeugt eine Brüstungswandverschraubung
///    - benötigt LUX-Bohrung
/// Version 1.0	27.08.2008   Initialversion
// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("|No|"),T("|Yes|")};
	PropDouble dDiameter0 ( 0, U(16), T("Bohrungsdurchmesser"));
	PropDouble dSinkDiam ( 1, U(63), T("Sacklochdurchmesser"));
	PropDouble dSinkDepth ( 2, U(25), T("Sacklochtiefe"));
	//double dSDepth = U(25);
	PropDouble  dAbO(3,U(200), T("Abstand oben"));
	PropDouble  dAbU(4,U(300), T("Abstand unten"));
	PropInt nDrills ( 0, 2, "Anzahl Bohrungen");
	PropInt nToolIndex(1,3,T("Toolindex"));
	PropString sDirectEdit(0,sArNY,T("|Enable direct editing|"));
	
	double dTxtH = U(70);
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		_Element.append(getElement("Vorwand wählen"));
		_Element.append(getElement("Hauptwand wählen"));
			
		return;	
	}// end on insert_______________________________________________________________________________________________
		
// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}
	
	Element el[0];
	el  = _Element;
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	for (int i=0; i<el.length(); i++)
	{
		ptOrg.append(el[i].ptOrg());	
		vx.append(el[i].vecX());		vx[i].vis(ptOrg[i], 1);
		vy.append(el[i].vecY());		vy[i].vis(ptOrg[i], 3);
		vz.append(el[i].vecZ());		vz[i].vis(ptOrg[i], 150);	
		
	}	
	assignToElementGroup(el[0], true,0, 'E');
	_Pt0 = ptOrg[0];	

// ints
	int nDirectEdit= sArNY.find(sDirectEdit,0);
	
// on element construction
	if (_bOnElementConstructed)	
	{
		_Map.setInt("created",false);	
		sDirectEdit.set(sArNY[0]);
	}

//START set Displaysystem____________________________________________________________________
	Block blSymbol("APfeil");
	Display dpModel(0);
	Display dpPlan(0);
	dpPlan.textHeight(dTxtH);
	dpPlan.addViewDirection(vy[0]);
	Display dpElement(3);
	dpElement.textHeight(dTxtH);
	dpElement.addViewDirection(vz[0]);	
//END set Displaysystem_____________________________________________________________________

// set read only
	dDiameter0.setReadOnly(nDirectEdit);
	dSinkDiam.setReadOnly(nDirectEdit);
	dSinkDepth.setReadOnly(nDirectEdit);
	dAbO.setReadOnly(nDirectEdit);
	dAbU.setReadOnly(nDirectEdit);	
	nDrills.setReadOnly(nDirectEdit);	
	nToolIndex.setReadOnly(nDirectEdit);	

	
// get beams
	Beam bm0[0];
	bm0 = el[0].beam();
	Beam bmV[] = vx[0].filterBeamsPerpendicularSort(bm0);
	Beam bmX0[0];
	if (bmV.length()>1)
	{
		bmX0.append(bmV[0]);
		bmX0.append(bmV[bmV.length()-1]);
		bmX0[0].realBody().vis(6);
		bmX0[1].realBody().vis(6);
	}
	Beam bm1[0];
	bm1 = el[1].beam();
	
	int bCreated = _Map.getInt("created");
	if (bm0.length()<1 && bm1.length()<1)
	{
		dpModel.color(77);
		dpModel.draw(blSymbol, _Pt0 +vz[0]*el[0].dPosZOutlineFront(), -vz[0],vx[0], vy[0]);
		dpPlan.textHeight(dTxtH/2);
		dpPlan.color(77);
		dpPlan.draw(scriptName() + " " + nDrills + "x", _Pt0 +vz[0]*(el[0].dPosZOutlineFront()+U(200)), vx[0],-vz[0],1,0);
		//erase all possible tsl drills
		for (int i=0;i<_Map.length();i++)
			if (_Map.hasEntity(i))
			{
				String s = _Map.keyAt(i);
				// get index
				int n = s.find("drill",0);
				if (n>-1)
				{
					Entity ent = 	_Map.getEntity(i);
					ent.dbErase();
					_Map.removeAt(i,true);
				}
			}
			
		return;
	}
	dpPlan.textHeight(dTxtH);
	dpModel.color(-1);	
	dpPlan.color(-1);
	
// create new beam left and right of first element in second element
	if (bmX0.length()>1 && !bCreated)
	{
		PLine pl = el[1].plEnvelope();
		Beam bmT[0];
		
		double dL, dW, dH;
		dL = U(200);
		dW = U(100);
		if (el[1].code() == "F")
			dW = U(80);
		dH = el[1].dBeamWidth();		
		Beam bmNew;
		
		Point3d ptIns = ptOrg[1];
		ptIns.transformBy(vx[1]*vx[1].dotProduct(bmX0[0].ptCen()-ptIns));
		ptIns.vis(3);
		
		Point3d ptIntersect[0];
		ptIntersect = pl.intersectPoints(Plane(ptIns,vx[1]));
		if (ptIntersect.length()>1)
			dL = abs(vy[1].dotProduct(ptIntersect[0]-ptIntersect[1]));
		bmNew.dbCreate(ptIns,vy[1],-vx[1],vz[1],dL,dW,dH,1,0,-1);
		bmNew.setMaterial("S10_NH");
		bmNew.setColor(20);
		bmT = bmNew.filterBeamsTConnection(bm1, U(110), true);
		for (int i=0;i<bmT.length();i++)
			bmNew.stretchDynamicTo(bmT[i]);
		bmNew.assignToElementGroup(el[1],true,0,'Z');
	
		_Map.setEntity("bm0",bmNew);
		
		ptIns.transformBy(vx[1]*vx[1].dotProduct(bmX0[bmX0.length()-1].ptCen()-ptIns));
		ptIns.vis(3);
		ptIntersect = pl.intersectPoints(Plane(ptIns,vx[1]));
		if (ptIntersect.length()>1)
			dL = abs(vy[1].dotProduct(ptIntersect[0]-ptIntersect[1]));		
		bmNew.dbCreate(ptIns,vy[1],-vx[1],vz[1],dL,dW,dH,1,0,-1);
		bmNew.setMaterial("S10_NH");
		bmNew.setColor(20);
		bmT = bmNew.filterBeamsTConnection(bm1, U(110), true);
		for (int i=0;i<bmT.length();i++)
			bmNew.stretchDynamicTo(bmT[i]);		
		bmNew.assignToElementGroup(el[1],true,0,'Z');	
		_Map.setEntity("bm1",bmNew);		
		_Map.setInt("created",true);			
	}	
	
// get beams from map
	Beam bmX[0];
	if(_Map.hasEntity("bm0"))
	{
		Entity ent = _Map.getEntity("bm0");
		bmX.append((Beam)ent);	
	}	
	if(_Map.hasEntity("bm1"))
	{
		Entity ent = _Map.getEntity("bm1");
		bmX.append((Beam)ent);		
	}	

// declare the tslProps
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];

	nArProps.append(nToolIndex);
	
	dArProps.append(dSinkDiam);
	dArProps.append(dSinkDepth);
	dArProps.append(dDiameter0);
	
	
// calc drill depth
	double dDrillDepth;	
	for (int i=-5;i<6;i++)	
		if (el[0].zone(i).dH()>0)
			dDrillDepth+= el[0].zone(i).dH();	
	dArProps.append(dDrillDepth);//el[0].dPosZOutlineFront()-el[0].dPosZOutlineBack());			
	
	sArProps.append(T("All"));//PropString strDrill(0,arDrill,T("Drill"),0);
	sArProps.append(T("Against course"));//
	sArProps.append(T("Iconside"));//	
	
	entAr.append(el[0]);

// erase all possible drill tsl's if drill quantity has been reduced
	for (int i=0;i<_Map.length();i++)
	{
		if (_Map.hasEntity(i))
		{
			String s = _Map.keyAt(i);
			// get index
			int n = s.find("_",0);
			if (n>-1)
			{
				String s2 = s.right(s.length()-n-1);
				int n2 = s2.atoi()+1;
				// erase the instance
				if (n2>nDrills)
				{
					Entity ent = _Map.getEntity(i);
					ent.dbErase();
					_Map.removeAt(i,true);	
				}
			}
		}
	}
	
// detect beams which are behind the ref beams of element 0
	Beam bm1V[0];
	bm1V = vx[0].filterBeamsPerpendicularSort(bm1V);
	Body bdInt;
	for (int i=0;i<bmX0.length();i++)	
	{
		Body bd(bmX0[i].ptCen(), vx[0],vy[0],vz[0],bmX0[i].dD(vx[0]),bmX0[i].solidLength(), U(10000),0,0,0);
		for (int b=0;b<bm1.length();b++)
		{
			Body bd1 = bm1[b].envelopeBody();
			bd1.intersectWith(bd);
			bdInt.addPart(bd1);
		}
		
	}
	bdInt.vis(2);
	
// extract contact faces
	for (int i=0;i<bmX0.length();i++)
	{	
		PlaneProfile ppContact = bmX0[i].envelopeBody().shadowProfile(Plane(bmX0[i].ptCen(),vz[0]));
		ppContact.intersectWith(bdInt.shadowProfile(Plane(bmX0[i].ptCen(),vz[0])));
		
		if (ppContact.area() <pow(dEps,2))
			ppContact = bmX0[i].envelopeBody().shadowProfile(Plane(bmX0[i].ptCen(),vz[0]));
		ppContact.vis(i);
		LineSeg ls=ppContact.extentInDir(vy[0]);
		ls.vis(3);
		el[0].plEnvelope().vis(22);
		double dDistrLength;
		Point3d ptInter[0];
		ptInter= el[0].plEnvelope().intersectPoints(Plane(bmX0[i].ptCen(),vx[0]));
		if (ptInter.length()>1)
			dDistrLength = abs(vy[0].dotProduct(ptInter[0]-ptInter[1]));
		else
			dDistrLength = abs(vy[0].dotProduct(ls.ptStart()-ls.ptEnd()));	
		
		dDistrLength = dDistrLength -dAbU-dAbO;
		double dDist =dDistrLength;
		if (nDrills>1)
			dDist =dDistrLength /  (nDrills-1);
		Point3d ptDr = el[0].ptOrg();
		ptDr.transformBy(vx[0]*vx[0].dotProduct(ls.ptMid()-ptDr) + vy[0]*dAbU);

		int nCnt;
		for (int j=0;j<nDrills;j++)
		{
			Entity ent = _Map.getEntity("drill"+i+"_"+j);
			if (!ent.bIsValid() && !nDirectEdit)
			{
				ptAr.setLength(0);
				ptAr.append(ptDr);
				tslNew.dbCreate("LUX-Bohrung", vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps); // create new instance
				_Map.setEntity("drill"+i+"_"+j,tslNew);	
				_Entity.append(tslNew);
				ent = tslNew;
			}
			// relocate if possible
			else if(!nDirectEdit)
			{
				TslInst tsl = (TslInst)ent;
				tsl.setPtOrg(ptDr);	
			}
			if (ent.bIsValid())
				nCnt++;
			ptDr.transformBy(vy[1]*dDist);			
		}// next j
		
		ptDr.transformBy(-vy[1]*dDist);
		ptDr.vis(1);	

		if (_PtG.length()<i+1)
			_PtG.append(ptDr + vx[0]*U(100));	
			
			
		dpModel.draw(blSymbol, ptDr +vz[0]*el[0].dPosZOutlineFront(), -vz[0],vx[0], vy[0]);
		dpPlan.draw(nCnt + "x", ptDr +vz[0]*(el[0].dPosZOutlineFront()+U(200)), vx[0],-vz[0],1,0);
		dpElement.draw(nCnt + "x durchbohren v.d.S.", _PtG[i], vy[0],-vx[0],-1,0);
	}
	
// set dependencies
	for (int i=0;i<_Entity.length();i++)
		setDependencyOnEntity(_Entity[i]);






#End
#BeginThumbnail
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
C`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?_]D`
`






#End
