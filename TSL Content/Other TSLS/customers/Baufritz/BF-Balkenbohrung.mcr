#Version 7
#BeginDescription
Version 1.6   01.08.2005   th@hsbCAD.de
   - Zuordnung zur Elementgruppe des gewählten Stabes verbessert
Version 1.5   07.07.2005   th@hsbCAD.de
   - Zuordnung zur Elementgruppe des gewählten Stabes
Version 1.4   06.07.2005   th@hsbCAD.de
   - Fehlerroutine aufgehoben
Version 1.3   04.07.2005   th@hsbCAD.de
   - Werkzeugzuordnung zu Bauteil wird erzwungen
Version 1.2   21.06.2005   th@hsbCAD.de
   - Visualisierung auf Durchmesser beschränkt
Baufritz         04.10.2004 mn
   -Verbindungsmittel SSK-Schraube ergänzt
Version 1.1   20.08.2004   th@hsb-systems.de
   - Bohrungsdurchmesser korrigiert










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
U(1,"mm");

PropDouble dDiam(0,U(18), T("Diameter"));

String sArNY[] = {T("No"), T("Yes")};
PropString sDrillElongated (0, sArNY, T("elongated drill"),1);
PropString sFreeDrill (1, sArNY, T("free drill"),2);

//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
String sHWType[] = { "", T("Screw"), T("Screw"), T("Bolt"), T("Bolt"), T("Bolt")};//Typ
String sHWDesc[] = { "", T("Schlüsselschraube 16 x 220"), T("Schlüsselschraube 16 x 260"), T("Stehbolzen kurz"), T("Stehbolzen lang"), T("SSK 10 x 220")};//Beschreibung 
String sHWModel[] = { "", T("16 x 220"),T("16 x 260"), T("kurz"), T("lang"),T("10 x 220")};//Model
String sHWMaterial[] = {"", T("Steel"), T("Steel"), T("Steel"), T("Steel"), T("Steel")};//Material
String sHWNotes[] = {"", T("Montage"), T("Montage"), T("Montage"), T("Montage"), T("Montage")};//Notizen
double dHWLength[] = {0, U(220), U(260), U(220), U(220), U(220)};//Länge
double dHWDiam[] = {0,U(16), U(16), U(16), U(16), U(10)};//Durchmesser
//Ende Listen

PropString sHardware (2, sHWDesc, T("Hardware"));

if(_bOnInsert){
	showDialog();
	_Beam.append(getBeam(T("select beam")));
	_Pt0 = getPoint(T("select insertion point"));
	_PtG.append(getPoint(T("select end point")));
	// assigning
	Element el = _Beam[0].element();
	if (el.bIsValid())
		assignToElementGroup(el,TRUE,0,'T');
	else
		assignToGroups(_Beam[0]);	
}


Display dp(3);

 //display for error
	if (_Beam.length() <= 0) {
		PLine pl0(_Pt0,_PtG[0]);
		dp.draw(pl0);
		return;
	}

// find hardware index
	int f;
	for (int i = 0; i < sHWDesc.length(); i++)
		if (sHWDesc[i] == sHardware)
			f = i;

// assigning
	Element el = _Beam[0].element();
	if (el.bIsValid())
		assignToElementGroup(el,TRUE,0,'T');
	else
		assignToGroups(_Beam[0]);
	
// vectors
	// find most alligned vector
	 Vector3d vyT, vxT, vzT;
	 vyT = _Beam[0].vecD(_PtG[0] - _Pt0);
	 vyT.normalize();
	 vxT = _Beam[0].vecX();
	 vzT = vxT.crossProduct(vyT);
	 vxT.vis(_PtG[0],2); vyT.vis(_PtG[0],21); vzT.vis(_PtG[0],23);

	// allign _PtG80]
	if (sFreeDrill == sArNY[0])
		_PtG[0] = _PtG[0] - vzT.dotProduct(_PtG[0] - _Pt0) * vzT;
		_PtG[0] = _PtG[0] - vxT.dotProduct(_PtG[0] - _Pt0) * vxT;

	Vector3d vx,vy,vz;
	vx = _PtG[0] - _Pt0;
	vx.normalize();
	if (_Beam[0].vecX().isParallelTo(vx))
		vy = _Beam[0].vecY().crossProduct(vx);	
	else
		vy = _Beam[0].vecX().crossProduct(vx);

	vz = vx.crossProduct(vy);

	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);


// drill
	Drill dr0(_Pt0, _PtG[0], dDiam/2);
	for (int i = 0; i < _Beam.length(); i++){
		_Beam[i].addTool(dr0);
		if (sDrillElongated == sArNY[1]){
			dr0.transformBy(_Beam[i].vecX() * dDiam * 0.5);
			_Beam[i].addTool(dr0);	
			dr0.transformBy(-_Beam[i].vecX() * dDiam);
			_Beam[i].addTool(dr0);	
		}	
	}





// display
	PLine pl0(vz);
	pl0.addVertex(_Pt0);
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[0] - vx * dDiam - vy * 0.5 * dDiam);
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[0] - vx * dDiam + vy * 0.5 * dDiam);
	if (sDrillElongated == sArNY[1])
		dp.color(20);
	dp.draw(pl0);
	CoordSys cs(_Pt0, vx, vy, vz);
	for (int i = 0; i < 4; i++) {
		cs.setToRotation(45, vx, _Pt0);
		pl0.transformBy(cs);
		dp.draw(pl0);
	}

// Hardware
	setCompareKey( sHWType[f] + sHWDesc[f]);
	if (f > 0)
		Hardware( sHWType[f] , sHWDesc[f], sHWModel[f], dHWLength[f], dHWDiam[f], 1, sHWMaterial[f], sHWNotes[f]);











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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`$\?W!6L
M=C>.PZJ&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#6ZU+$Q*1(4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`"/S&?8T/8);$59F04`%`!0`4`%`!0`4`%`!0`4`%
M`!0!/']P5K'8WCL.JAA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`C=J3$QM22%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`-]QJ'L#V9#69D%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`31?<_&M8[&T-A]44%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"-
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
**D@*`"@`H`#_V4(*
`











#End
