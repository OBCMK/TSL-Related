#Version 7
#BeginDescription
erzeugt an einem/mehreren Elementen eine Einfräsung aller T-Verbindungen
benötigt Satelliten-TSL 'T-Einfräsung'

Version 1.1   11.04.2005   th@hsbCAD.de
   - neue Option 'Bereich hsbIntelliSelect' steuert die Entfernung zum
     nächsten gültigen Bauteil (Vorgabe = 1mm)
   - neue Option 'inkl. schräge Rahmenhölzer' erzeugt auch eine
    Verbindung an schrägen Rahmenhölzern

Version 1.0   02.06.2004   th@hsb-systems.de



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};

	PropDouble dDepth(0,U(10),T("Depth"));
	PropDouble dSideGap(1,U(0),T("Gap"));
	PropDouble dIntelliRange(2,U(1),T("Range hsbIntelliSelect"));
	PropInt nColor (1,11,T("Color"));
	PropString sIncludeFrameBms(3,sArNY, T("include sloped beams of frame"),0);
	PropString sScriptName(0,"T-Einfräsung", T("TSL-Name"));
	PropString sDeleteTSL (1,sArNY, T("Delete TSL after insertion"),1);

// on insert
	if (_bOnInsert){
	//   _Pt0 = getPoint ();
		showDialog();
		String sMsgTxt;
		if (sDeleteTSL == sArNY[0]) _Pt0 = getPoint(T("Select insertion point"));
		sMsgTxt = T("Select Elements") + "," + T("<ESC> to cancel");	
		while (_Element.length()<1) {//
   			PrEntity ssE(sMsgTxt,Element());
  	  		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) 
					if (!ents[i].bIsKindOf(ERoofPlane()))
						_Element.append((Element)ents[i]);	
  	  		}
  	  		else {// no proper selection
  	  			break; // out of infinite while
				}
   		 	}
		return;
	}


// stop cond.
	if (_Element.length() <= 0) {
		eraseEntity();
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(11);

// declare standards
	Element el[0];
	Vector3d vx[0], vy[0], vz[0];
	Point3d p0[0];
	for (int i = 0; i < _Element.length(); i++) {
		el.append(_Element[i]);
		vx.append(el[i].coordSys().vecX());
		vy.append(el[i].coordSys().vecY());
		vz.append(el[i].coordSys().vecZ());
		p0.append(el[i].coordSys().ptOrg());
	}

// loop over elements
for (int e = 0 ; e < el.length(); e++) {
	Beam bm[0];
	bm = el[e].beam();

   //initial setting ----------------------  
   Beam listBeamsFemale[0];		//Female beams

	for (int i = 0; i < bm.length();i++) {
		listBeamsFemale = bm;//[i].filterBeamsPerpendicular(listBeamsFemale); // *4*
		//arrayBeam[i].filterBeamsPerpendicular(arrayBeamsToCheck)
		//It can be listBeamsFemale <= if ssBeams[i] is perpendicular to listBeamsFemale

		//T connection
		int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
		double dRange = dIntelliRange;		//ExtendDistanceAllowed
		listBeamsFemale = 			
			bm[i].filterBeamsTConnection(listBeamsFemale, dRange, bOverWriteExisting);

		if(_bOnDebug)
			for (int j = 0; j < listBeamsFemale .length();j++) listBeamsFemale[j].setColor(32);


		//for each beam that makes contact, insert a scriptName
		for( int b=0; b<listBeamsFemale.length(); b++){
	   	Vector3d vecUcsX = vx[e];
			Vector3d vecUcsY = vy[e];
	   	Beam lstBeams[0];
   		Element lstElements[0];
	   	Point3d lstPoints[0];
   		int lstPropInt[0];
	  		double lstPropDouble[0];
	   	String lstPropString[0];
	   
			//not needed to define any points in the list lstPoints

			if ((!(
				bm[i].name("hsbId") == "3" || 
				bm[i].name("hsbId") == "5" )) || sIncludeFrameBms == sArNY[1]){

	   			lstBeams.append(bm[i]); 		// male beam
	   			lstBeams.append(listBeamsFemale[b]);	// female beam
					lstPropDouble.append(dDepth);
					lstPropDouble.append(dSideGap);
					lstPropInt.append(nColor);
					//creat the datebase for TSL instance
	   			TslInst tsl;
	   			tsl.dbCreate (sScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString);
			}// end if
		}//end b listBeamsFemale
	}//end i bm
}//end e

if (sDeleteTSL == sArNY[1]) eraseInstance();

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0!;K$U"@!DOW1
M]:J)+(3TJR1M,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`%Q/N+]!6+W+0M(!LO^K-..XF5ZT$,JA!0`4`%`!0`4`%`!
M0`4`%`%NL34*`&2_='UJHDLA/2K)&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`7$^XOT%8O<M"T@&R_P"K-..XF5ZT
M$,JA!0`4`%`!0`4`%`!0`4`%`%NL34*`&2_='UJHDLA/2K)&TQ!0`4`%`!0`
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
M_G1<5AP((R#D4`9]06%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`6ZQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6Z
MQ-0H`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0
MH`*`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*
M`"@`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@
M`H`@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`
M@;[Q^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[
MQ^M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M
M:(AC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(A
MC&IH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6ZQ-0H`*`"@`H`@;[Q^M:(AC&I
MH0E,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
3`4`%`!0`4`%`!0`4`%`!0`#_V04`
`

#End
