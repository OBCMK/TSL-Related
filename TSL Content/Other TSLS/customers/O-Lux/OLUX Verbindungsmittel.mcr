#Version 7
#BeginDescription
Version 1.1   13.07.2005   hs@hsbcad.de
   - freie Bohrung wird unterstützt
   - Beschriftung frei im Raum plazierbar
   - falsche Objektwahl führt nicht zu Fehlermeldung
Version 1.0   07.07.2005   hs@hsbcad.de
   -beschriftet aus der Zeichnung ausgewählte Bohrungen. Die Beschriftung beinhaltet die Hardware, die vom Kunden während eines Dialogs eingegeben worden ist.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 2
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//basics and props
	Unit(1, "mm");

	double dL1;
	PropDouble dLength (4, dL1, T("Length of drill"));
	PropDouble dZu (1, U(0), T("additional length"));
	PropDouble dDia (0, U(0), T("Diameter"));
	PropString sMod (4, "", T("Model"));
	PropString sMat (3, "", T("Material"));
	PropString sArt (5, "", T("Article"));
	PropString sNotes (6, "", T("Hardware Notes"));
	String sArNY [] = { T("No"), T("Yes") };
	PropString sNY (2, sArNY, T("Show description"),1);
	String sArPM  [] = { T("Plan"), T("Model") };
	PropString sPM (1, sArPM, T("Shown in"),1);
	PropString sDimStyle (0, _DimStyles, T("Dimstyle"),5);
	PropDouble dxFlag (2, U(100), T("X-flag"));
	PropDouble dyFlag (3, U(100), T("Y-flag"));
	PropInt nColor (0,171,T("Color"));
	
//CoordinateSystem
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vecX, vecY, vecZ;
	vecX = _XU;
	vecY = _YU;
	vecZ = _ZU;	
	
//get entity
	if(_bOnInsert){
		_Entity.append(getEntity(T("Select Drill")));
			if(_Entity.length() == 0)
		return;		
				
		//declare standards
		Entity ssdrill = _Entity[0];
		Point3d ptGrip[0];
		String sName;
		sName = ssdrill.typeDxfName();		
		if (sName != "HSB_EFREE_DRILL" && sName != "HSB_ESURFACEDRILL"){
			eraseInstance();
			return;
		}

		ptGrip.append(ssdrill.gripPoints());
		
		Vector3d vC;
		if (ptGrip.length() > 2)//free drill
			vC = (ptGrip[2] - ptGrip[1]);
		else
			vC = (ptGrip[0] - ptGrip[1]);
		vC.length();
		double dLen = (vC.length() + dZu);
		dL1 = (vC.length());
		dLength.set(dL1);
		int i = 1;
		dLength.setReadOnly(i);
		
		showDialog();
		
		_Pt0 = ptGrip[0];
			_PtG.append(_Pt0 + dxFlag * _XU + dyFlag * _YU);
		return;
	}
	dxFlag.setReadOnly(TRUE);
	dyFlag.setReadOnly(TRUE);	
	
//restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
//declare standards
	if(_Entity.length() == 0)
		return;
	Entity ssdrill = _Entity[0];
	Point3d ptGrip[0];
	String sName;
	sName = ssdrill.typeDxfName();
	ptGrip.append(ssdrill.gripPoints());
	if(_bOnDebug){
		reportNotice("\ndxf-Name der Bohrung: " + sName);
		reportNotice("\nAnzahl der Griffe: " + ptGrip.length());
	}
	
//locate _Pt0
	_Pt0 = ptGrip[0];
		
//length of the hardware
	Vector3d vC;
	if (ptGrip.length() > 2)//free drill
		vC = (ptGrip[2] - ptGrip[1]);
	else
		vC = (ptGrip[0] - ptGrip[1]);
	vC.length();
	if(_bOnDebug)
		reportNotice("\nHardware-Länge: " + vC.length());
	double dLen = (vC.length() + dZu);
	dL1 = (vC.length() + U(0));
	dLength.set(dL1);
	int i = 1;
	dLength.setReadOnly(i);
	setDependencyOnEntity(ssdrill);
	
//Flag
	/*if(_kNameLastChangedProp != T("X-flag"))
		dxFlag.set(_PtG[0].X() - _Pt0.X());
	if(_kNameLastChangedProp != T("Y-flag"))
		dyFlag.set(_PtG[0].Y() - _Pt0.Y());
		
	_PtG[0] = _Pt0 + dxFlag * _XU + dyFlag * _YU;*/
	double dF;
	if(dxFlag == 0 && dyFlag == 0)
		dF = U(1);
	PLine pl1 (_Pt0, _PtG[0]);
	
//display 
	if(sNY == T("Yes")){
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		int n = 1;
		if(dxFlag < 0)
			n = -1;
		int dYFlag = 3;
		if(sPM == T("Plan"))
			dp.addViewDirection(_ZW);
		if(sMod != ""){
			dp.draw(sMod + " ", _PtG[0], _XU, _YU, n, dYFlag, _kDeviceX);
			dYFlag = dYFlag - 3;
		}
		if(sMat != ""){
			dp.draw(sMat + " ", _PtG[0], _XU, _YU, n, dYFlag, _kDeviceX);
			dYFlag = dYFlag - 3;
		}
		if(dDia == 0){
			dp.draw(dLen, _PtG[0], _XU, _YU, n, dYFlag, _kDeviceX);
			dYFlag = dYFlag - 3;
		}
		if(dDia != 0){
			dp.draw(dLen + " X " + dDia, _PtG[0], _XU, _YU, n, dYFlag, _kDeviceX);
			dYFlag = dYFlag - 3;		
		}
		if(dF != U(1))
			dp.draw(pl1);
	}

// Hardware
	Hardware( "Schraube", sMod, sArt, dLen, dDia, 1, sMat, sNotes);
	

	
	
	







#End
#BeginThumbnail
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
#4__9
`



#End
