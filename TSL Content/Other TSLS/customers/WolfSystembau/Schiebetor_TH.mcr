#Version 7
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// Einheit auf Millimeter setzen
U(1, "mm");

// Variablen für die Eingabe der Werte im Dialogfeld
PropDouble dTorB   (0, U(2590), T("Torbreite"));
PropDouble dTorH   (1, U(4550), T("Torhöhe")); 

/*  Holzquerschnitte
  120/32 = Standard
  120/47 = Blechverkleidung */
double dHolzB = U(120);

// Variablen für die Auswahl der Elementstärke
int dArH[] = {U(32),U(47)};
PropInt nHolzS (2, dArH, T("Holzquerschnitt"),0);

// Abstand zwischen dem linken (bzw. rechten) Element und dem Pfosten für den einbau der Verschlussbuchse 
double dAbstPfosten = U(175);

// Variablen für die Auswahl der Anzahl von Riegeln
int dArBB[] = {U(1),U(3),U(5)};
PropInt nAnzahl (3, dArBB, T("Anzahl Riegel"),2);

double dAbst; // Variable für den Abstand der Riegel

Point3d pd1, pd2, pd3, pd4;
Vector3d vx,vy,vz;

//abfrage der Einfügepunkte und der Konstruktionswerte
 if (_bOnInsert)
    {
	Beam bm, bmU, bmO;
	Point3d px;
	Vector3d vdx, vdy, vdz;

	_Beam.setLength(0);
	_Pt0 = getPoint (T("Einfüge"));
	px = getPoint (T("Endpunkt"));

	showDialog(); //Dialogfeldaufruf (dialogfeld wird aus allen "Prop..." Variablen erstellt)

	vy = _ZW;
	px -= vy.dotProduct(px - _Pt0) * vy;
	vx = px - _Pt0;
	vx.normalize();
	vz = vx.crossProduct(vy);

	_Map.setVector3d("vx", vx);
	_Map.setVector3d("vy", vy);
	_Map.setVector3d("vz", vz);


	// Unteres Element erzeugen
	bmU.dbCreate(_Pt0, vx, vy, vz, dTorB, dHolzB, nHolzS, 1,1,-1);
	px = _Pt0 + vy * dTorH;

	// Oberes Element erzeugen
	bmO.dbCreate(px, vx, vy, vz, dTorB, dHolzB, nHolzS, 1,-1,-1);
	px = (_Pt0 + px)/2;

	// Linkes Element erzeugen
	bm.dbCreate(px, vy, vx, vz, U(100), dHolzB, nHolzS, 0,1,-1);
	bm.stretchDynamicTo(bmU);
	bm.stretchDynamicTo(bmO);
	_Beam.append(bm); // _Beam[0]

	// Rechtes Element erzeugen
	bm = _Beam[0].dbCopyShape();
	bm.transformBy( (dTorB - dHolzB) * vx);
	bm.stretchDynamicTo(bmU);
	bm.stretchDynamicTo(bmO);
	_Beam.append(bm); // _Beam[1]

	_Beam.append(bmU); // _Beam[2]

	// Zusammenfügen aller Riegel, um die Diagonalen abzuarbeiten
//	bmRieg.append(bmU);

	// Riegel erzeugen
	dAbst = (dTorH - dHolzB) / (nAnzahl+1);// errechnen des hor. abstandes von oberkante riegel auf oberkante riegel
	px = _Pt0 + vy * (dAbst + dHolzB); // einfügepunkt auf ersten horizontalen setzen

	for(int i=0; i<nAnzahl; i++)
	    {
		bm.dbCreate(px, vx, vy, vz, U(100), dHolzB, nHolzS, 0,-1,-1);
		bm.stretchDynamicTo(_Beam[1]);
		bm.stretchDynamicTo(_Beam[0]);
		_Beam.append(bm); // _Beam[4+i]
		px += vy * dAbst;
	    }

	_Beam.append(bmO); // _Beam[3+nAnzahl]

	pd1 = _Pt0 + vy * (dTorH - dHolzB) + vx * dHolzB;
	pd2 = _Pt0 + vy * (dTorH/2+dHolzB/2) + vx * (dTorB/2);
	pd3 = _Pt0 + dHolzB*vy + (2*dHolzB+dAbstPfosten)*vx;
	pd4 = _Pt0 + (dTorB - 2*dHolzB -dAbstPfosten) * vx + dHolzB*vy;

	vdz = vz;
	vdx = ((Vector3d)pd1) - ((Vector3d)pd2);
	vdx.normalize();
	vdy = vdx.crossProduct(vdz);
	px = pd1;
	// Schleife für das Zeichnen der linken Diagonalen
	for	(int i = 0; i < nAnzahl+1; i++)
	    {
		// Abfragen, ob die Mitte erreicht wurde
		if (i == int((nAnzahl+1)/2))
		   {
			pd2 -= dHolzB*vy;
			vdz = vz;
			vdx = ((Vector3d)pd2) - ((Vector3d)pd3 );
			vdx.normalize();
			vdy = vdx.crossProduct(vdz);
			px = pd2;
		   }
		bm.dbCreate(px, vdx, vdy, vdz, U(50), dHolzB, nHolzS, 0,0,-1);
		bm.stretchDynamicTo( _Beam[3+nAnzahl-i] );
		bm.stretchDynamicTo( _Beam[3+nAnzahl-i-1] );
		//einfügepunkt des diagonalen beam weiter setzen um ihn richtig strecken zu können
            px -= (bm.dL() + bm.dW()) * vdx;
		_Beam.append(bm);
	    }
		
	// Koordinatensystem zum Spiegeln der Diagonalen
	CoordSys csSpiegel;
	// Spiegeln am Mittelpunkt des untersten Beams in Richtung vx
	csSpiegel.setToMirroring(Plane(_Beam[2].ptCen(), vx));
	for (int i = 0; i < nAnzahl+1; i++)
	    {
		// Kopieren des linken Diagonalenteils
		_Beam.append(_Beam[4+nAnzahl+i].dbCopyShape());
		// Spiegeln des kopierten Diagonalenteils
		_Beam[_Beam.length()-1].transformBy(csSpiegel);
		_Beam[_Beam.length()-1].stretchDynamicTo(_Beam[3+nAnzahl-i] );
		_Beam[_Beam.length()-1].stretchDynamicTo(_Beam[3+nAnzahl-i-1] );
	    }


	// Linker Pfosten
	bm.dbCreate(pd3, vy, vx, vz, dAbst-dHolzB, dHolzB, nHolzS, 1,-1,-1);
	bm.stretchDynamicTo(_Beam[2]);
	bm.stretchDynamicTo(_Beam[3]);
	_Beam.append(bm);

	// Rechter Pfosten
	bm.dbCreate(pd4, vy, vx, vz, dAbst-dHolzB, dHolzB, nHolzS, 1,1,-1);
	bm.stretchDynamicTo(_Beam[2]);
	bm.stretchDynamicTo(_Beam[3]);
	_Beam.append(bm);

     }//<-- if (_bOnInsert)
  else
    {
	// Wenn das Schiebetor nicht neu eingefügt wurde:
	// Vektoren aus dem unternsten Beam erhalten
	vx = _Map.getVector3d("vx");
	vy = _Map.getVector3d("vy");
	vz = _Map.getVector3d("vz");
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);



	// Anzahl der Riegel aus der Länge des Beamfeldes errechnen
	// Anzahl der Beams - 4 Außenseiten - 2 Pfosten - (2 * (nAnzahl + 1)) Diagonalenteile
	int nTest = _Beam.length()-(6+2*(nAnzahl+1));
	nAnzahl.set(nTest);

	// Die Diagonalenpunkte links oben, mitte und links unten errechnen
	pd1 = _Pt0 + vy * (dTorH - dHolzB) + vx * dHolzB;
	pd2 = _Pt0 + vy * (dTorH/2+dHolzB/2) + vx * (dTorB/2);
	pd3 = _Pt0 + dHolzB*vy + (2*dHolzB+dAbstPfosten)*vx;
    }

pd1.vis(1);
pd2.vis(2);
pd3.vis(3);

// 3 Schnittwerkzeuge
Cut c1 (pd1, vx*(-1));
Cut c2 (pd2, vx);
Cut c3 (pd3, vx*(-1));

// 4 Außenseiten + nAnzahl Riegel, um den Diagonalenteil
// links oben zu erhalten
int nIndex = 4 + nAnzahl;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c1);
   }
	
// 4 Außenseiten + nAnzahl Riegel + (nAnzahl/2) Diagonalen links, um 
// den Diagonalenteil oberhalb der Mitte zu erhalten
nIndex = 4 + nAnzahl + nAnzahl/2;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c2);
   }

// 4 Außenseiten + nAnzahl Riegel + (nAnzahl/2 + 1) Diagonalen links, um
// den Diagonalenteil unterhalb der Mitte zu erhalten
nIndex = 4 + nAnzahl + nAnzahl/2 + 1;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c2);
   }

// 4 Außenseiten + nAnzahl Riegel + nAnzahl Diagonalen links, um
// den Diagonalenteil links unten zu erhalten
nIndex = 4 + nAnzahl + nAnzahl;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c3);
   }

// Koordinatensystem zum Spiegeln der Cut-Werkzeuge
CoordSys csSpiegel;
csSpiegel.setToMirroring(Plane(_Beam[2].ptCen(), vx));
c1.transformBy(csSpiegel);
c2.transformBy(csSpiegel);
c3.transformBy(csSpiegel);

// 4 Außenseiten + nAnzahl Riegel + (nAnzahl + 1) Diagonalen links, um
// den Diagonalenteil rechts oben zu erhalten
nIndex = 4 + nAnzahl + nAnzahl + 1;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c1);
   }

// 4 Außenseiten + nAnzahl Riegel + (nAnzahl + 1) Diagonalen links + (nAnzahl/2), um
// den Diagonalenteil oberhalb der Mitte zu erhalten
nIndex = 4 + nAnzahl + nAnzahl + 1 + nAnzahl/2;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c2);
   }

// 4 Außenseiten + nAnzahl Riegel + (nAnzahl+1) Diagonalen links + (nAnzahl/2 + 1), um
// den Diagonalenteil unterhalb der Mitte zu erhalten
nIndex = 4 + nAnzahl + nAnzahl + 1 + nAnzahl/2 + 1;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c2);
   }

// 4 Außenseiten + nAnzahl Riegel + (nAnzahl+1) Diagonalen links + nAnzahl, um 
// den Diagonalenteil unten rechts zu erhalten
nIndex = 4 + nAnzahl + nAnzahl + 1 + nAnzahl;
if (_Beam.length() > nIndex && _Beam[nIndex].bIsValid())
   {
	_Beam[nIndex].addTool(c3);
   }


Point3d pDim[0];
pDim.append(_Pt0 - vx * U(1000));
pDim[0].vis(3);
dAbst = (dTorH - dHolzB) / (nAnzahl+1);

 DimLine dl(pDim[0], vy, -vx);
 Beam arBeams[0];
 arBeams = _Beam;
 Point3d pnts[0];
 pnts.append(pDim[0]); // append origin of element
 pnts.append(dl.collectDimPoints(arBeams,_kLeft));
 Dim dim(dl,pnts,"<>","<>",_kDimCumm);
 Display dp(6);
 dp.draw(dim);

 dp.draw("Hallo, ich dreh mich", _Pt0, vx, vy, 0,0,_kDeviceX);


/*
for (int i = 0; i < nAnzahl; i++)
	pDim.append(pDim[0] + vy * dAbst * (i+1));


for (int i = 0; i < _Beam.length(); i++)
	_Beam[i].setColor(i);
*/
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
M!0`4`(Q"J6/0#)H`8LT;='&?0\']:`)*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`(YO\`42?[I_E0`D.U[=!PPV@$=:`#R(^2H*$_W21_]:@!=D@;
M(ER,=&7/\L4`)NE&-T8;U*M_CC^=`!YZ``L&3)Q\RD?_`%J`'JRL,JP(]C0`
MZ@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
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
4`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`

#End
