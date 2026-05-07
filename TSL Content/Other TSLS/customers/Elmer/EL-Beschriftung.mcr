#Version 7
#BeginDescription
Version 1.0   28.06.2006   th@hsbCAD.de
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
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nArSide[] = {1, 2, 3,4};
	PropInt nSide(2, nArSide, T("Side"));
	PropString sTxt(3, "", T("Text"));
	String sArTextPosition[] = {T("bottom"), T("center"), T("top")};
	PropString sTextPosition(2, sArTextPosition, T("Text Position"),1);
	String sArTextAlignment[] = {T("left"), T("center"), T("right")};
	PropString sTextAlignment(1, sArTextAlignment, T("Text Alignment"),1);
	PropInt nDirection(1, 0, T("Hundegger Alignment"));
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));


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
			
			if (ssBeams.length()==1)
				lstPoints[0] = getPoint();
		
			lstPropInt.append(nColor);
			lstPropInt.append(nDirection);
			lstPropInt.append(nSide);			

			lstPropString.append(sDimStyle);	
			lstPropString.append(sTextAlignment);	
			lstPropString.append(sTextPosition);	
			lstPropString.append(sTxt);	
								
			for (int i = 0; i < ssBeams.length(); i++)
			{	
				if (ssBeams.length() > 1)
					lstPoints[0] = ssBeams[i].ptCen();	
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
	Display dp(3);
	Point3d ptLine = _Pt0 + 0.5 * vM * bm0.dD(vM);
	Vector3d vzM = vx.crossProduct(vM);
	dp.draw(PLine (ptLine  - 0.5 * vzM * bm0.dD(vzM),ptLine  + 0.5 * vzM  * bm0.dD(vzM)) );
	
			
// marking
	String sMyTxt = bm0.posnum() + " " + sTxt;
	Mark mrk( _Pt0, vM, sMyTxt );
	mrk.setTextPosition(nTextPosition,nTextAlignment,nDirection);
	mrk.suppressLine();
	bm0.addTool(mrk);				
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M@)8K1%YD^=N^>G^?K3`L4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
?`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`#_V0%`
`

#End
