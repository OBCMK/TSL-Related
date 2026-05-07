#Version 7
#BeginDescription
Version 1.7   16.02.2006   th@hsbCAD.de
   - Elementstoß-Bohrung nun einfach mit DM 50mm
Version 1.6   14.02.2006   th@hsbCAD.de
   - erzeugt 4fach Bohrung für Weinmannbrücke an Elementstoß-
     verbindungen
Version 1.5   23.01.2006   th@hsbCAD.de
   - Dialog ergänzt
Version 1.4   23.01.2006   th@hsbCAD.de
   - unterschiedliche Breiten und Neigungen werden unterstützt
Version 1.3   13.01.2006   th@hsbCAD.de
   - Breite auf 8.7mm geändert
Version 1.2   13.01.2006   th@hsbCAD.de
   - Vertiefungsmaß wird nicht negativ angegeben.
   - Erfordert Version 12.0.51.0 oder höher
Version 1.1   11.10.2005   th@hsbCAD.de
   - erzeugt eine Hoffmann-Schwalbenverbindung zwischen zwei Bauteilen




#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	
	PropDouble dXWidth(0, U(8.7),T("Width") + " Hoffman");
	PropDouble dXOff(1, U(0),T("Offset from Center"));
	PropDouble dOffBottom(2, U(20),T("Offset from Bottom"));
	PropDouble dZDepth(3, U(14),T("Depth") + " Hoffman");
	
	double dAlfa = 0;
	double dYHeight;



// on insert
	if (_bOnInsert)
	{
		_Beam.append(getBeam(T("Select first beam")));
		_Beam.append(getBeam(T("Select second beam")));
		showDialog();		
	}
	
	
	dYHeight = _Beam[1].dH() - dOffBottom;


// Standards
	Vector3d vy = _Beam[1].vecD(_Y1);

// Location
	Point3d ptOrg = _Pt0 + _X1 * dXOff + vy * 0.5 * _Beam[0].dD(vy);
	ptOrg.vis(2);
	
// create dove
	_Beam[0].addTool(Cut(ptOrg + dZDepth * _Z1, _Z1),1);
	Dove dv0 (ptOrg, _X1, vy, -_Z1, dXWidth, dYHeight, dZDepth, dAlfa, _kFemaleEnd);	
	dv0.setDepthCorrection(FALSE);
	_Beam[0].addTool(dv0);	
	Dove dv1 (ptOrg, _X1, vy, _Z1, dXWidth, dYHeight, dZDepth, dAlfa, _kFemaleSide);
     dv1.setDepthCorrection(FALSE);
	_Beam[1].addTool(dv1);
	
//Display
	Display dp(6);
	PLine pl;//(_Y1);
	pl.addVertex(ptOrg - 0.8 * _X1 * dXWidth + _Z1 * dZDepth);
	pl.addVertex(ptOrg + 0.8 * _X1 * dXWidth + _Z1 * dZDepth);	
	pl.addVertex(ptOrg + 0.5 * _X1 * dXWidth );		
	pl.addVertex(ptOrg + 0.8 * _X1 * dXWidth - _Z1 * dZDepth);	
	pl.addVertex(ptOrg - 0.8 * _X1 * dXWidth - _Z1 * dZDepth);
	pl.addVertex(ptOrg - 0.5 * _X1 * dXWidth );	
	pl.close();
	dp.draw(pl);
	
// check elements
	Element el0,el1;
	el0 = _Beam[0].element();
	el1 = _Beam[1].element();

// add weinmann drills if elements are different
	if (el0 != el1){
		Vector3d vyDr = _Beam[0].vecD(_X1);
		assignToElementGroup(el0, TRUE, 0, 'E');
		Vector3d vzEl = el0.vecZ();
		Point3d ptDr = _Pt0 - vzEl * (vzEl.dotProduct(_Pt0 - el0.zone(1).ptOrg()) - el0.zone(1).dH());
		ElemDrill elDr(1, ptDr, -vzEl,el0.zone(1).dH() + U(2), U(50),1 );
		/*elDr.transformBy(vyDr * U(3) - _Z1 * U(3.5));
		el0.addTool(elDr);
		elDr.transformBy(-vyDr * U(6));
		el0.addTool(elDr);		
		elDr.transformBy(-_Z1 * U(9) - vyDr * U(1));
		el0.addTool(elDr);
		elDr.transformBy(vyDr * U(8));*/
		el0.addTool(elDr);			
		ptDr.vis(3);
	}


		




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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6++_7CZ&IEL-&A4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!CUJ(*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+%E_KQ]#4RV&C0J`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`QZU$%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%BR_P!>/H:F6PT:%0`4`%`!0`4`%`!0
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
G`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`





#End
