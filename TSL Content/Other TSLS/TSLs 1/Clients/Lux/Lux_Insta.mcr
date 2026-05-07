#Version 8
#BeginDescription
/// Version 1.41   10.09.2009   th@hsbCAD.de
/// Export in DXA Datei ergänzt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 41
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert INSTA-Wände. Die Extratexte 1-5 werden optional in der Wandabwicklung dargestellt.
/// Abstand 1- 10 erzeugt eine Maßkette in der Wandansicht an deren Maßhilfslinien die Installationsblöcke eingefügt werden.
/// </summary>


/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.41   10.09.2009   th@hsbCAD.de
/// Export in DXA Datei ergänzt
/// Version 1.40    02.08.06    AL
///    - showDialog auf Vorgabe gestellt! Z.28
/// Version 1.39    13.01.06    th@hsbCAD.de
///    - Maßkette bezieht sich nun auf das Rahmenwerk und nicht auf die ADT Wandhülle
/// Version 1.38    08.12.05    AL
///    - Y-Abstand vom Textblock von 3000 auf 2500 geä.
/// Version 1.37    08.10.04    th@hsb-systems.de
///    - Abstandsmaße beziehen sich auf äußerste Wandkontur und nicht mehr auf Wandursprung
/// Version 1.36    27.09.04    th@hsb-systems.de
///    - der Anfang und das Ende der Maßkette liegt auf den äußersten Punkten der Wandkontur
/// Version 1.35 30.06.04 AL
///    TEXTEINFÜGEPUNKT AUF 13200 GEÄ:
/// Version 1.34 29.03.04 AL
///    Vorgabe auf INSTA a.d.s gestellt
/// Version 1.33 15.03.04 th@hsb-systems.de
///    Einfügepunkte an Maßlinie in Elementansicht verbessert
/// Version 1.32 15.03.04 th@hsb-systems.de
///    Wählbarkeit der Maßlinie in Elementansicht verbessert
/// # Version 1.31 16.02.04 AL
/// # Version 1.3 03.02.04 th@hsb-systems.de  




U(1,"mm");
setExecutionLoops(2);
String sAr0[] = {T("auf dieser Seite"),T("gegenüber")};
String sAr1[] = {T("Aufputz"),T("Unterputz")};
String sAr2[] = { T("Ja"), T("Nein")};
PropString s0(0,sAr0,T("INSTA-Seite"));
PropString s1(1,sAr1,T("Batterien"));
PropString s2(2,sAr2,T("Standardtext zeigen"));
PropString s3(3," ",T("Extratext") + " 1");
PropString s4(4," ",T("Extratext") + " 2");
PropString s5(5," ",T("Extratext") + " 3");
PropString s6(6," ",T("Extratext") + " 4");
PropString s7(7," ",T("Extratext") + " 5");

PropDouble d0(0, 0, T("Abstand") + " 1");
PropDouble d1(1, 0, T("Abstand") + " 2");
PropDouble d2(2, 0, T("Abstand") + " 3");
PropDouble d3(3, 0, T("Abstand") + " 4");
PropDouble d4(4, 0, T("Abstand") + " 5");
PropDouble d5(5, 0, T("Abstand") + " 6");
PropDouble d6(6, 0, T("Abstand") + " 7");
PropDouble d7(7, 0, T("Abstand") + " 8");
PropDouble d8(8, 0, T("Abstand") + " 9");
PropDouble d9(9, 0, T("Abstand") + " 10");
double dAll[] = {d0, d1, d2, d3, d4, d5, d6, d7, d8, d9};

//showDialog();
showDialog(T("|_Default|")); 

if(_bOnInsert) {
   _Element.append(getElement("\n" + T("Element wählen")));
   _Pt0 = getPoint("\n" + T("Einfügepunkt wählen"));
   Element el;
   el = _Element[0];
   _PtG.append(el.coordSys().ptOrg() + el.coordSys().vecX() * U(13200) + el.coordSys().vecY() * U(2500));
	return;
}

// use the el element reference further on
Element el[0]; 
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());

Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());
	vy.append(cs[i].vecY());
	vz.append(cs[i].vecZ());
}

_Beam = el[0].beam();
Beam arBeam[0];
arBeam = _Beam;
//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
if (arBeam.length()>0) {
for (int i = 0; i < arBeam.length(); i++) {
	//find verticals
	if (arBeam[i].vecX().isParallelTo(_ZW)) {
		bmV.append(arBeam[i]);
		//bmV[bmV.length()-1].ptCen().vis(bmV.length()-1);
	}
	else if (arBeam[i].name("beamcode").token(0) == "U" ||
	           arBeam[i].name("beamcode").token(0) == "O") {
		bmH.append(arBeam[i]);
	}
}
//sort verticals
for (int i = 0; i < bmV.length(); i++) {
	for (int j = 0 ; j < bmV.length() - 1; j++) {
		if ( vx[0].dotProduct(bmV[j].ptCen() - p0[0]) > 
		    vx[0].dotProduct(bmV[j+1].ptCen() - p0[0])) {
			bmTemp = bmV [j+1];
			bmV [j+1] = bmV [j];
			bmV [j] = bmTemp;
		}
	}
}

//sort horizontals
for (int i = 0; i < bmH.length(); i++) {
	for (int j = 0 ; j < bmH.length() - 1; j++) {
		if ( vy[0].dotProduct(bmH[j].ptCen() - p0[0]) > 
		    vy[0].dotProduct(bmH[j+1].ptCen() - p0[0])) {
			bmTemp = bmH [j+1];
			bmH [j+1] = bmH [j];
			bmH [j] = bmTemp;
		}
	}
}
//sort top and bottom horizontals
for (int i = 0; i < bmH.length(); i++) {
	if (bmH[i].name("beamcode").token(0) == "U") bmHBot.append(bmH[i]);
	else if (bmH[i].name("beamcode").token(0) == "O") bmHTop.append(bmH[i]);
}
} //end if
//END find all verical and horizontal beams and sort it from ptOrg______________________________



assignToElementGroup(el[0],TRUE,0,'Z');

Display  dpPlan(3);
dpPlan.addViewDirection(_ZW);
dpPlan.draw("INSTA",_Pt0, vx[0],-vz[0],0,0);
Display  dpElem(0);
dpElem.addViewDirection(vz[0]);
dpElem.addHideDirection(_ZW);
dpElem.textHeight(U(150));
if (s2 == sAr2[0]) dpElem.draw("INSTA" + " " + s0,_PtG[0], vx[0],vy[0],1,1);
dpElem.draw(s3, _PtG[0] - vy[0] * U(220), vx[0],vy[0],1,1);
dpElem.draw(s4, _PtG[0]  - vy[0] * U(420), vx[0],vy[0],1,1);
dpElem.draw(s5, _PtG[0] - vy[0] * U(660), vx[0],vy[0],1,1);
dpElem.draw(s6, _PtG[0] - vy[0] * U(880), vx[0],vy[0],1,1);
dpElem.draw(s7, _PtG[0] - vy[0] * U(1050), vx[0],vy[0],1,1);

dpElem.textHeight(U(150));// AL
dpElem.color(92);
_PtG.append(p0[0] - vy[0] * U(550));
dpElem.draw("Insta", _PtG[1] - vy[0] * U(0), vx[0],vy[0],-2,0);


// collect outline vertices and sort to min and max
	Point3d ptOL[0];// = el[0].plOutlineWall().vertexPoints(TRUE);
	//ptOL= Line(_Pt0, vx[0]).orderPoints(ptOL);

// add dim if construction exists
	if (arBeam.length()>0) {
		dpElem.dimStyle("INSTA"); 
		DimLine  dl(_PtG[1] - vy[0] * U(0), vx[0],vy[0]);
		
		// get max from framework th 13.01.2006
		ptOL = dl.collectDimPoints(bmV,_kLeftAndRight);
		ptOL= Line(_Pt0, vx[0]).orderPoints(ptOL);
		
		
		Dim dim(dl, ptOL[0], ptOL[ptOL.length()-1]);
		//Dim dim(dl, bmHBot[0].ptCen() - 0.5 * bmHBot[0].solidLength() * vx[0], bmHBot[0].ptCen() + 0.5 * bmHBot[0].solidLength() * vx[0]);
		double MdAll = 0;
		for (int i = 0; i < 10; i++) {
			if (dAll[i] > 0) {
				dim.append(ptOL[0] + dAll[i] * vx[0] + MdAll * vx[0]); // AL
			PLine plCross(_ZW);
			Point3d pCross = ptOL[0] + dAll[i] * vx[0] + MdAll * vx[0];
			pCross.setZ(_PtG[1].Z());
			plCross.addVertex(pCross + vz[0] * U(100));
			plCross.addVertex(pCross - vz[0] * U(100));
			plCross.addVertex(pCross);
			plCross.addVertex(pCross - vx[0] * U(100));
			plCross.addVertex(pCross + vx[0] * U(100));
			dpElem.draw(plCross);
			MdAll =dAll[i] + MdAll;
		}
	}
dpElem.draw(dim);
}


//Datenexport Zeitvorgabe
	if (el[0].bIsValid()) 
	{
		//assignToElementGroup(el[0],TRUE,0,'E');
		Map mapItem;
		//mapItem.setDouble("Length",dLength);
		//mapItem.setInt("Quantity",nQtyCorners);		
		ElemItem item(0,"Insta",_Pt0,el[0].vecX(),mapItem);
		item.setShow(_kNo);
		el[0].addTool(item);
		exportWithElementDxa(el[0]);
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#MY]%_
M[Y'^%.XN5?TV&\^B_P#?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_]\C_``HN
M'*OZ;#>?1?\`OD?X47#E7]-AO/HO_?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^
MB_\`?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_P#?(_PHN'*OZ;#>?1?^^1_A
M1<.5?TV&\^B_]\C_``HN'*OZ;#>?1?\`OD?X47#E7]-AO/HO_?(_PHN'*OZ;
M#>?1?^^1_A1<.5?TV&\^B_\`?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_P#?
M(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_]\C_``HN'*OZ;#>?1?\`OD?X47#E
M7]-AO/HO_?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_\`?(_PHN'*OZ;#>?1?
M^^1_A1<.5?TV&\^B_P#?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_]\C_``HN
M'*OZ;#>?1?\`OD?X47#E7]-AO/HO_?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^
MB_\`?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_P#?(_PHN'*OZ;#>?1?^^1_A
M1<.5?TV&\^B_]\C_``HN'*OZ;#>?1?\`OD?X47#E7]-AO/HO_?(_PHN'*OZ;
M#>?1?^^1_A1<.5?TV&\^B_\`?(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_P#?
M(_PHN'*OZ;#>?1?^^1_A1<.5?TV&\^B_]\C_``HN'*OZ;#>?1?\`OD?X47#E
M7]-C:0PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`';#ZK_`-]#_&G87,OZ3#8?5?\`
MOH?XT6#F7])AL/JO_?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_\`?0_QHL',
MOZ3#8?5?^^A_C18.9?TF&P^J_P#?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_
M]]#_`!HL',OZ3#8?5?\`OH?XT6#F7])AL/JO_?0_QHL',OZ3#8?5?^^A_C18
M.9?TF&P^J_\`?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_P#?0_QHL',OZ3#8
M?5?^^A_C18.9?TF&P^J_]]#_`!HL',OZ3#8?5?\`OH?XT6#F7])AL/JO_?0_
MQHL',OZ3#8?5?^^A_C18.9?TF&P^J_\`?0_QHL',OZ3#8?5?^^A_C18.9?TF
M&P^J_P#?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_]]#_`!HL',OZ3#8?5?\`
MOH?XT6#F7])AL/JO_?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_\`?0_QHL',
MOZ3#8?5?^^A_C18.9?TF&P^J_P#?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_
M]]#_`!HL',OZ3#8?5?\`OH?XT6#F7])AL/JO_?0_QHL',OZ3#8?5?^^A_C18
M.9?TF&P^J_\`?0_QHL',OZ3#8?5?^^A_C18.9?TF&P^J_P#?0_QHL',OZ3#8
M?5?^^A_C18.9?TF&P^J_]]#_`!HL',OZ3#8?5?\`OH?XT6#F7])AL/JO_?0_
MQHL',OZ3#8?5?^^A_C18.9?TF&P^J_\`?0_QHL',OZ3&TAA0`4`%`!0`4`%`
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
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
F`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`












#End
