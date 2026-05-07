#Version 7
#BeginDescription
Version 1.4   23.11.2006   HemmeterM@LUXHAUS.de
  - Gruppenzugehörigkeit abgeändert
Version 1.3   04.05.2006   th@hsbCAD.de
   - bugFix
Version 1.2   04.05.2006   th@hsbCAD.de
   - Ausrichtung geändert
   - Eigenschaften für LUX-Traufschalung' veröffentlicht
Version 1.1   04.05.2006   th@hsbCAD.de
   - neue Eigenschaften 'Schnitt 1+2' ermöglichen lotrechte oder winkelrechte Abschnitte
Version 1.0   04.05.2006   th@hsbCAD.de
   - zeichnet ein Stehbrett zwischen zwei Punkten

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArLCR[] = {T("Left"),T("Center"),T("Right")};	
	int nArLCR[] = {-1,0,1};
		
	PropDouble dZOff(0, U(10), T("Z-Offset Roofplane"));
	PropString sSide(4,sArLCR,T("Alignment"));	
	
	String sArCut[] = {T("winkelrecht"),T("lotrecht") };
	PropString sCutBot(5,sArCut,T("Cut") + " 1");
	PropString sCutTop(6,sArCut,T("Cut") + " 2");		

	PropDouble dHeightSideBoard(1, U(80), T("Breite Stirnbrett"));

	PropString sMat(1,"NH",T("Material"));
	PropString sLab(2,"K",T("label"));	
	PropString sName(3,"Stehbrett",T("Name"));	
	
	PropInt nColor (0,9,T("Color"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
		
	double dWidthSideBoard = U(20);

// predefine Groups
	Group grCB("05 Dachstuhl\\03 Dachaufbau\\04 Konterlattung");
	Group grUS("05 Dachstuhl\\03 Dachaufbau\\02 Untersichten");
	
	
		
// on insert
	if (_bOnInsert){
		showDialog();	
		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);		

		_Pt0 = getPoint(T("select insertion point"));
		while (1) {
			PrPoint ssP("\n" + T("Next point") + " " + T("(Defines Direction)"),_Pt0); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point
			break;	
		}
		
		// not enough points
		if (_PtG.length()<1)
		{
			eraseInstance();
			return;	
		}			
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(9);

// ints
	int nLCR = nArLCR[sArLCR.find(sSide)];
	int nCutBot = sArCut.find(sCutBot);
	int nCutTop = sArCut.find(sCutTop);	
	
// get erp from map
	ERoofPlane erp;
	Entity ent;
	if (_Map.hasEntity("erp"))
	{
		Entity ent= _Map.getEntity("erp");	
		erp = (ERoofPlane)ent;
	}
// get erp and pl from entity	
	else
	{
		for (int i=0; i<_Entity.length(); i++) {
			Entity ent= _Entity[i];
			if (ent.bIsKindOf(ERoofPlane()))
  				erp = (ERoofPlane)ent;	
		}	
	}	

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vz=cs.vecZ();	
	
// relocate points
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - ptOrg);
	_PtG[0] = _PtG[0] - vz * vz.dotProduct(_PtG[0] - ptOrg);	
	vx=_PtG[0] - _Pt0;
	vx.normalize();
	vy=vx.crossProduct(vz);

			
// bOk
	int bOk = TRUE;
	if (!erp.bIsValid())
		bOk = FALSE;

//length
	double dLength = Vector3d(_Pt0 - _PtG[0]).length();
	if (dLength <= 0)
		bOk = FALSE;		
	
		
// stop
	if (!bOk)
	{
		eraseInstance();
		return;	
	}	
	
// create beam
	Beam bm;
	bm.dbCreate(_Pt0, vx, vy, vz, dLength,dWidthSideBoard, dHeightSideBoard,1,nLCR, 1);
	bm.setColor(nColor);
	bm.setMaterial(sMat);
	bm.setLabel(sLab);
	bm.setName(sName);
	bm.transformBy(-vz * dZOff);
	grUS.addEntity(bm,TRUE);	
	
// add cuts
	Vector3d vxN = vx.crossProduct(_ZW).crossProduct(-_ZW);
	if(nCutBot)
		bm.addToolStatic(Cut(_Pt0, -vxN),1);	
	if(nCutTop)
		bm.addToolStatic(Cut(_PtG[0], vxN),1);	

	
// done
	eraseInstance();


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`$;`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`C`,I
M!Z&@"DRE&*GM5&35A*"1P.:S:L=$970=:10=*`#%`"T`)0`4`+0`8H`7`]:`
M%1]C9_.F)ED'(R*HD6@`H`*`"@`H`*`"@`H`ISQ[&R/NFI*N14`%`!0`O7B@
M`!(.1U%,"[%()$SW[T(0^F(*`"@`H`*`"@`H`*`"@"&>/>N1]X?K28T5*0Q:
M`$H`T:HD*`"@`H`*`"@`H`*`(9X]R[AU%!,D5:HR%!P:35RHRLQ_TK,Z`XH`
M.:`"@`XH`,T`)DT`'6@`H`*`)H'_`(#^%4F)HGIDA0`4`%`!0`4`%`!0`UU#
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
'`%`!0`#_V04`
`


#End
