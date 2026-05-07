#Version 7
#BeginDescription
Version 1.0    20.04.2005    th@hsbCAD.de
   - erzeugt einen Vertikalschnitt durch ein Element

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
// basics and props
	U(1,"mm");
	PropDouble dSectionHeight(0,U(5000),T("Section Height"));
	
// on insert (wird nur ausgeführt wenn das TSL manuell ausgeführt wird und nicht als Subfunktion aufgerufen wird)
	if (_bOnInsert){
		_Element.append(getElement());
		_PtG.append(getPoint());
		_PtG.append(getPoint());
		_Pt0.setToAverage(_PtG);
		_PtG.append(getPoint(T("Select insertion point of section")));
  		return; //beendet _bOnInsert und beginnt gleich mit dem 2. Durchlauf
}

// declare standards
	Element el = _Element[0];	
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = el.coordSys();  //Koordinatensystem der Dachfläche setzen, da jede Dachfläche ein eigenes Koordinatensystem hat
	pt0 = cs.ptOrg();		//pt0 auf den Basispunkt des Koordinatensystem der DFL setzen
	vx=cs.vecX();				//Vectoren auf des Koordinatensystem der DFL setzen
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,TRUE,0,'E');

// vector of section
	Vector3d vs;
	vs = _PtG[1] - _PtG[0];
	vs.normalize();


// section body
	Body bd0(_PtG[0], vs,  vy, vs.crossProduct(vy),vs.dotProduct(_PtG[1] - _PtG[0]), dSectionHeight, U(0.1), 1,1,0);
	bd0.vis(3);

// section pline
	PLine pl0(vy);
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[1]);
	Display dpPlan(1);
	dpPlan.addViewDirection(vy);
	dpPlan.lineType("Strichpunkt");
	dpPlan.draw(pl0);

//collect beams and sheets
	Beam bm[0];
	Sheet sh[0];
	bm = el.beam();
	sh = el.sheet();



// dimpoints
	Point3d ptDim[0];


// set transformation
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(_PtG[0], vx, vy, vz, _PtG[2], _ZW, _YW, _XW); 

// draw intersecting bodies
	Display dp(-1);
	dp.elemZone(el,0,'J');

	Body bdSect;
	for (int i = 0; i < bm.length(); i++){
		bdSect = bm[i].realBody();
		bdSect.intersectWith(bd0);
		ptDim.append(bdSect.extremeVertices(vy));
		bdSect.transformBy(csTrans);
		dp.color(bm[i].color());
		dp.draw(bdSect);
	}
	for (int i = 0; i < sh.length(); i++){
		bdSect = sh[i].realBody();
		bdSect.intersectWith(bd0);
		bdSect.transformBy(csTrans);
		dp.color(sh[i].color());
		dp.draw(bdSect);
	}

	
	ptDim = Line(_Pt0, vy).orderPoints(ptDim);
	for(int i = 0; i < ptDim.length(); i++)
		ptDim[i].vis(i);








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
M!0`Y_O#Z#^5)"7^?YC:8PH`*`"@`H`*`'*C-]T$T`3);?WS^`H`F5%084`4`
M+S2U'H&:+DMV&M*!T&:8R-G8]Z`&T`%`!0`4`%`!0`J]?P-)B?\`E^8E,84`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`04`%`!0`4`%`!0`4`%`!0`4`.;HI]120
MEU&TQA0`4`%`$J0.W48'O0!,D"KU^8^]`$O3I0`4`(S!>IH`C:4_PB@!A))Y
M-`"4`%`!0`4`%`!0`4`%`"KU_`TF)_Y?F)3&%`!0`4`%`!0`4`%`!0`4`%`!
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
'`"@`H`#_V0*`
`


#End
