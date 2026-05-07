#Version 7
#BeginDescription
Version 1.1     07.10.2004    th@hsb-systems.de
   - Ausrichtung korrigiert
Version 1.0     07.10.2004    th@hsb-systems.de
   - erzeugt eine Markierungen eines parallelen Sturzes  am Obergurt der Wand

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
String sArOutsideWalls[] = {"A", "B", "C", "D", "E", "F", "G", "H"};

//on insert
	if (_bOnInsert){
		_Beam.append(getBeam(T("Select marking beam")));
		String sMsgTxt;
		sMsgTxt = "\n" + T("select beam(s) to be marked");	
		while (1) {//
   		PrEntity ssE(sMsgTxt,Beam());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Beam.append( (Beam)ents[i]);´
    		}
    		else // no proper selection
    			break; // out of infinite while

		}// END while
	}

// remove if no beams
	if (_Beam.length() <= 0) {
		eraseInstance();
		return;
	}

// vectors and insertion point
	Vector3d vx,vy,vz;
	vx = _Beam[0].vecX();
	vy = _Beam[0].vecY();
	vz = _Beam[0].vecZ();
	_Pt0 = _Beam[0].ptCen();
	Beam bm;
	bm = _Beam[0];
	Element el;
	el = bm.element();


// collect beams to be marked
	Beam bmMark[0];
	for (int i = 1 ; i < _Beam.length(); i++)
		bmMark.append(_Beam[i]);

// get norm vector of marking
	Vector3d vxN, vyN;
	if (_Map.hasVector3d("vNorm"))
		vxN = _Map.getVector3d("vNorm");
	else
		vxN = vz;
	vyN = vxN.crossProduct(vx);


// display of true location
	Point3d pt1, pt2;
	pt1 = _Pt0 + vxN * 0.5 * bm.dD(vxN) - vyN * 0.5 * bm.dD(vyN);
	pt2 = _Pt0 + vxN * 0.5 * bm.dD(vxN) + vyN * 0.5 * bm.dD(vyN);
	Display  dp(12);
	PLine pl(vxN);
	pl.addVertex(pt1) ;
	pl.addVertex(pt2) ;
	pl.transformBy(vx * 0.5 * bm.dL());
	dp.draw(pl);
	pl.transformBy(-vx * bm.dL());
	dp.draw(pl);


// insertion points
	pt1.transformBy(vx * 0.5 * bm.dL());
	pt2.transformBy(vx * 0.5 * bm.dL());
	

// create marking
	for (int j = 0;j < 2; j++){	// loop twice for both ends
		for (int i = 0; i < bmMark.length(); i++){
			LineBeamIntersect lbi((pt1+pt2)/2, vxN, bmMark[i]);
			if (lbi.nNumPoints() > 0){

				// marking direction
				Vector3d vMark;
				vMark = -vxN;
				// flip to smaller side
				if (bmMark[i].dD(vxN) < bmMark[i].dD(vyN))
					vMark = vyN;

					// now check element if existant
					if (el.bIsValid()){
			
						if (el.coordSys().vecZ().isCodirectionalTo(-vMark))
							vMark = -vMark;

						int nFlip = 1;
						for(int i = 0; i < sArOutsideWalls.length(); i++)
							if (sArOutsideWalls[i] == el.code())
								nFlip = -1;

						vMark = nFlip * vMark;
					}// END valid

				Mark mrk(pt1,pt2,vMark);
				bmMark[i].addTool(mrk);

			}// END lbi
		}// next i
	pt1.transformBy(-vx * bm.dL());
	pt2.transformBy(-vx * bm.dL());
	}//next j


// assign to group and set dependency
	assignToElementGroup(el,TRUE,0,'E');
	setDependencyOnBeamLength(bm);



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
M!0`4`%`!0`4`*`2<`9H`<(V/M]:5T.S'"'U/Y5/,/E'B-1VS]:7,RK#L#&.U
M(88'I0`M(`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@"I6QD%`!0`4`%`!0`4`%`!0`4`%`#A&Q[8^M*Z'9CA%ZM^0I<P^4D$2
MCW^M3S,?*AP7'_UA2N.P8'I0,6D`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5*V,@H`*`"@`H`*`"@!PC<_PG\:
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
-*`"@`H`*`"@`H`#_V0*`
`


#End
