#Version 7
#BeginDescription
Version 1.6   31.08.2007   th@hsbCAD.de
   - Hinweistext vollständig unterdrückt
Version 1.5   19.06.2007   th@hsbCAD.de
   - Hinweistext bei kurzen Bauteilen unterdrückt
Version 1.4   18.06.2007   th@hsbCAD.de
   - 
neue Option 'Kontaktlänge prüfen' prüft, ob die Beschriftung auf
     dem Bauteil aufgebracht werden kann
   - ein Wert <= 0 deaktiviert diese Option
Version 1.3   20.11.2006   th@hsbCAD.de

    - Einfügeversatz der Beschriftung beim Einfügen variabel
    - Einfügeversatz kann für alle gewählten Instanzen über Eigenschaft verändert werden
Version 1.2   28.09.2006   th@hsbCAD.de
   - bei kurzen Bauteilen wird die Beschriftung zentrisch eingefügt
Version 1.1   03.08.2006   th@hsbCAD.de
   - Beschriftung wird immer 20cm vom Stabanfang positioniert, Ausnahme kurze Bauteile
   - Beschriftungstext setzt sich zusammen aus
     <xxxx yyyzzz> (x = Positionsnummer, y = Bauherr, z = Elementnummer

Version 1.0   31.07.2006   th@hsbCAD.de
   - erzeugt Beschriftungen auf Balken

   - Die Beschriftung wird immer auf der Außenseite der Baugruppe (aktuielle BKS) angebracht.
     Die Lage und Ausrichtung ist frei verschiebbar. Die Beschriftung kann über eine Mehrfach
     oder Einzelauswahl eingefügt werden und ist je Bauteil editierbar.







#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nArSide[] = {1, 2, 3,4};
	PropInt nSide(1, nArSide, T("Side"));
	//PropString sTxt(3, "", T("Text"));
	String sArTextPosition[] = {T("Bottom"), T("Center"), T("Top")};
	PropString sTextPosition(1, sArTextPosition, T("Text Position"),1);
	String sArTextAlignment[] = {T("Left"), T("Center"), T("Right")};
	PropString sTextAlignment(0, sArTextAlignment, T("Text Alignment"),2);
	PropInt nDirection(0, 0, T("Hundegger Alignment"));
	PropDouble dOffset (0,U(200), T("Offset"));
	PropDouble dContactLength (1,U(300), T("check valid contact length"));
	dContactLength.setDescription(T("|Checks for a valid contact face length. A value <= 0 will disable this check.|"));
	//PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	//PropInt nColor (0,171,T("Color"));


//on insert
	if(_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(TN("Select a set of beams"), Beam());
		while (ssE.go()) {
			Beam ssBeams[] = ssE.beamSet();
			if (ssBeams.length()==0) break;
		
			
				
			// declare tsl props
			TslInst tsl;
	
			Vector3d vecUcsX = _XU;
			Vector3d vecUcsY = _YU;
			Entity lstEnts[0];
			Beam lstBeams[1];
			Point3d lstPoints[1];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
		
			//lstPropInt.append(nColor);
			lstPropInt.append(nDirection);
			lstPropInt.append(nSide);			

			//lstPropString.append(sDimStyle);	
			lstPropString.append(sTextAlignment);	
			lstPropString.append(sTextPosition);
			
			lstPropDouble.append(dOffset);
			lstPropDouble.append(dContactLength);
			//lstPropString.append(sTxt);	
								
			for (int i = 0; i < ssBeams.length(); i++)
			{	
				double dBmLength = ssBeams[i].dL();
				if (dBmLength > dOffset)
					lstPoints[0] = ssBeams[i].ptCen()- ssBeams[i].vecX() * (0.5 * dBmLength - dOffset) ;	
				else{
					lstPoints[0] = ssBeams[i].ptCen() ;			
					lstPropString[0] = sArTextAlignment[0];
					lstPropString[1] = sArTextPosition[1];					
				}		
				lstBeams[0] = ssBeams[i];	
				tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );	
			}	
		}// do while
		eraseInstance();
		return;
	}	
	

		
		
// set standards
	Vector3d vx, vy, vz;
	vx = _X0;
	vy = _Beam[0].vecD(_ZU);
	vz = vx.crossProduct(vy);
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,1);
	vz.vis(_Pt0,1);	

// stop
	if (_Beam.length() < 1)
	{
		eraseInstance();
		return;	
	}

// set the offset
	if (_kNameLastChangedProp == T("Offset"))
		_Pt0 = _Beam[0].ptCen() - _Beam[0].vecX() * (0.5 * _Beam[0].dL() - dOffset);
	dOffset.set(_Beam[0].vecX().dotProduct(_Pt0 - (_Beam[0].ptCen() - _Beam[0].vecX() * 0.5 * _Beam[0].dL())));
	
// compose text
	String sPosNum = _Beam[0].posnum();	
	sPosNum = sPosNum.left(4);	
	String sOwner = projectName();
	sOwner = sOwner.left(3);
	String sElNum;
	Element el = _Beam[0].element();
	if (el.bIsValid())
		sElNum = el.number();
	sElNum = sElNum.left(4);		
	String sMyTxt = sPosNum + " " + sOwner + sElNum;
		
// set dependency
	_Entity.append(_Beam[0]);
	setDependencyOnEntity(_Entity[0]);
		
// int
	int nTextPosition = 	sArTextPosition.find(sTextPosition) - 1;
	int nTextAlignment = sArTextAlignment.find(sTextAlignment) - 1;

// Beams
	Beam bm0;
	bm0 = _Beam[0];

// marking normal vector
	Vector3d vM;
	double dOff = 0;
	if (nSide == 1)
		vM = vy;
	else if(nSide == 2)
		vM = vz;
	else if(nSide == 3)
		vM = -vy;	
	else
		vM = -vz;


// Display
	Display dp(1);
	if (el.bIsValid()){
		dp.addViewDirection(el.vecZ());
		_Entity.append(el);
		setDependencyOnEntity(_Entity[_Entity.length()-1]);
	}
	Point3d ptLine = _Pt0 + 0.5 * vM * bm0.dD(vM);
	ptLine.vis(3);
	Vector3d vzM = vx.crossProduct(vM);	

// check interference area
	
// extract contactface
	PlaneProfile pp = bm0.realBody().extractContactFaceInPlane(Plane(ptLine,vM),U(10));
	pp.vis(2);
	
	double dHeight = U(28);
	PLine plTxt(vM);
	plTxt.createRectangle(LineSeg(ptLine  - vzM * 0.5 * dHeight, ptLine  - vx *dContactLength + vzM * 0.5 * dHeight),vx, vzM);	
	
	// realign left/center
	if (nTextAlignment == -1)// left
		plTxt.transformBy(vx *dContactLength );
	else if (nTextAlignment == 0)// center
		plTxt.transformBy(0.5 * vx *dContactLength );
			 	
	PlaneProfile ppTxt(plTxt);
	ppTxt.vis(3);
	
// endpoint 
	Point3d ptEnd = bm0.ptCen() - vx * 0.5 * bm0.dL();
	ptEnd.vis(5);
	
// check interference
	double dDist=vx.dotProduct(_Pt0 - ptEnd)-dContactLength ;
	PlaneProfile ppInt = pp;
	ppInt.intersectWith(ppTxt);
	while (dDist > 0 && ppInt.area() < ppTxt.area()-U(10) && dContactLength > 0)
	{
		_Pt0.transformBy(-vx * U(10));
		ptLine.transformBy(-vx * U(10));
		ppTxt.transformBy(-vx * U(10));
		ppInt = pp;
		ppInt.intersectWith(ppTxt);
		dDist =vx.dotProduct(_Pt0 - ptEnd)-dContactLength ;		
	}
	
// delete tsl if over the edge
	if (dDist < 0 && dContactLength > 0)
	{
		// msg only for valid sections
		//if (bm0.dD(vzM)>= dHeight && bm0.dL() > dContactLength)
		//	reportNotice("\n*****************************************************************\n" + 
		//		scriptName() + ": " + T("|Invalid range on beam number|") + " " + bm0.posnum() + "\n" + 
		//		T("Tool will be deleted.") + "\n" +
		//		"*****************************************************************");
		eraseInstance();
		return;
	
	}					
	dp.draw(PLine (ptLine  - 0.5 * vzM * bm0.dD(vzM),ptLine  + 0.5 * vzM  * bm0.dD(vzM)) );
	
			
// marking
	//String sMyTxt = bm0.posnum() + " " + sTxt;
	Mark mrk( _Pt0, vM, sMyTxt );
	mrk.setTextPosition(nTextPosition,nTextAlignment,nDirection);
	mrk.suppressLine();
	bm0.addTool(mrk);				






#End
#BeginThumbnail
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
-H`*`"@`H`*`"@#__V0``
`




#End
