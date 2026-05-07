#Version 7
#BeginDescription
Version 1.4  12.10.2005   th@hsbCAD.de
   - neue Optionen für eine Verlängerung des Balkens um eine horizontale
     Ausblattung von der Oberkante des Bauteils (Ohrwaschel)
Version 1.3  11.01.2005   th@hsb-systems.de
   - die Anzahl der Bohrungen wird nicht mehr abhängig von der
     Balkenbreite gesteuert, sondern kann vom Benutzer definiert
     werden
Version 1.2  23.12.2004   th@hsb-systems.de
   - Visualisierung Ausblattung ergänzt
   - Elementabhängigkeit ergänzt
   - Bohrungen in Platten ergänzt
Version 1.1  19.02.2004   th@hsb-systems.de
   Standardmass auf 50mm geändert
Version 1.0   6.11.2003   th@hsb-systems.de
   Eigenschaften:
   Absatz Länge: Wert (50)
   Absatz Tiefe: Wert (30)

Erzeugt Wandauflagerbohrung (vorbereitet für unterseitige Ausblattung) und gibt Balkennägel in Stückliste an.
Bei Balken <= 70mm wird eine Bohrung, bei größeren Bauteilen werden zwei Bohrungen erzeugt.









#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");
// predefined vis
	_X0.visualize(_Pt0,1);
	_Y0.visualize(_Pt0,3);
	_Z0.visualize(_Pt0,150);

// props
	PropDouble dLaenge(0,U(50),"Absatz Länge");
	PropDouble dTiefe(1,U(30),"Absatz Tiefe");
	PropDouble dOffset(3,U(0),T("Offset") + " " + "Absatz Tiefe");
	PropDouble dDepth(2,U(80),T("Depth of elementdrill"));
	//ohrwaschel props
	PropDouble dLengthEdge(4,U(5),"Länge Abstandsfräsung");
	PropDouble dDepthEdge(5,U(80),"Tiefe Abstandsfräsung");
		
	PropInt nZoneIndex(0,1,T("Zone of elementdrill"));
	PropInt nToolingIndex(1,1,T("Toolingindex"));
	int nArNumDrill[] = {1,2};
	PropInt nNumDrill(2,nArNumDrill,T("Number of Drills"));
	int iStueck;

// on insert
if (_bOnInsert){
	_Beam.append(getBeam(T("Select | Beam")));
	_Beam.append(getBeam(T("Select _ Beam")));
	int bFound;
	String sMsgTxt;
	sMsgTxt = "\n"+ T("Select Roofelement");	
	PrEntity ssE("\nSelect a set of elements",Element());
	// let the prompt class do its job, keep requesting, until escape or nothing selected
	//while (ssE.go() && (ssE.set().length()>0)) { 
	//while (ssE.go()) { // let the prompt class do its job, keep requesting, until escape

	while(!bFound){
  	if (ssE.go()) { // let the prompt class do its job, only one run
	    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
	    // copy the list of selected entities to a local array: for performance and readability
	    ents = ssE.set(); 
	    // turn the selected set into an array of elements
	    for (int i=0; i<ents.length(); i++) {
			if (ents[i].typeDxfName() == "HSBCADDBELEMENT"){
	        Element el = (Element)ents[i]; // cast the entity to a element    
	        _Element.append(el);
				bFound = TRUE;
	      }
		}
	}
	}
	showDialog();
}


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	vz.vis(_Pt0,2);

	Point3d p1,p2;
	Vector3d vecRX, vecRZ;
	Plane plSenkrecht(_Pt0,_X1);

	vecRX=_X0.projectVector(plSenkrecht);
	vecRX.normalize();
	vecRX.vis(_Pt0,1);

	Point3d pTmp;
	vecRZ = _Z0;
	pTmp = _Pt0 + vecRZ * U(10);
	if ( pTmp.Z() < _Pt0.Z())
		vecRZ = -vecRZ;

	p1=_Pt0 + vecRX * (dLaenge  + dLengthEdge - dOffset);
	Plane pnBohr(p1-vecRX*(U(30) + dLengthEdge),vecRX);

// stretch
	Cut ct1(p1,vecRX);
	_Beam0.addTool(ct1,1);
	p1.vis(8);

// beamcut wallseat
	BeamCut bc1(p1 - vecRZ  * (0.5 * _H0),_X1,vecRZ,_Z1,_W0 * 5 ,dTiefe,dLaenge + dLengthEdge + U(10),0,1,-1);
	//bc1.cuttingBody().vis(3);
	_Beam0.addTool(bc1);

// beamcut ohrwaschel
	Point3d p3 = p1 + vecRZ * (0.5 * _H0 - dDepthEdge);
	p3.vis(6);
	if (dLengthEdge > 0 && dDepthEdge > 0){
		BeamCut bc2(p3,_X1,vecRZ,_Z1,_W0 * 5 ,dDepthEdge,dLengthEdge,0,1,-1);
		//bc2.cuttingBody().vis(3);
		_Beam0.addTool(bc2);	
	}	

// drills
	p2=_L0.intersect(pnBohr,0);
	p2.vis(2);

	Vector3d vDirection = -vz;
	if (nZoneIndex < 0) vDirection = vz;
	Point3d ptElDrill = p2 + vz * (vz.dotProduct(el.zone(nZoneIndex).ptOrg() - p2) + el.zone(nZoneIndex).dH());
	ElemDrill elDrill(nZoneIndex,ptElDrill, vDirection ,  dDepth,U(10), nToolingIndex);
	Drill dr1(p2+0.5*_H0*vecRZ ,p2-0.5*_H0*vecRZ ,U(5));

	if (nNumDrill == 1) { //(_W0<=U(70)) {
		el.addTool(elDrill);
		_Beam0.addTool(dr1);
		iStueck=1;
	}
	else{
		dr1.transformBy(_X1*_W0*0.25);
		_Beam0.addTool(dr1);
		dr1.transformBy(-_X1*_W0*0.5);
		_Beam0.addTool(dr1);
		iStueck=2;
		elDrill.transformBy(_X1*_W0*0.25);
		el.addTool(elDrill);
		elDrill.transformBy(-_X1*_W0*0.5);
		el.addTool(elDrill);
	}

// output hardware
	Hardware( "Schraube", "SSK-Schraube", "SSK-Schraube", U("320"), U("10"), iStueck, "Stahl", "Baustelle");

// Display
	if (dLaenge > 0 && dTiefe > 0){
		Display dp(96);
		Point3d ptPl1, ptPl2;
		ptPl1 = p1 -vecRZ * 0.5 *_H0  - _X0 * (dLaenge+U(10)) -  _Y0 * 0.5 * _W0;
		ptPl2 = p1 - vecRZ  * 0.5 *_H0 +  _Y0 * 0.5 *_W0;
		PLine pl(ptPl1  , ptPl2);
		pl.transformBy(vecRZ  * dTiefe);// - vecRX * dOffset);
		dp.draw(pl);
	}
	if (dLengthEdge> 0 && dDepthEdge> 0){
		Display dp2(96);
		dp2.draw(PLine(p3,p3 - vecRX * dLengthEdge));
	}
	
// assign
	assignToElementGroup(el,TRUE, 0, 'Z');

for (int i = 0; i < _PtG.length(); i++)
	_PtG[i].vis(i);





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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$L$7F-D_=%3)V)E*Q<
M'`P*S,0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`SJV.@*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'Q1F1L#IW-)NP
MF[(NJ`H``P!61AN+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9U;'0
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.1"[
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
=`!0`4`%`!0`4`(U-#0VF,*`"@`H`*`"@`H``_]E`
`









#End
