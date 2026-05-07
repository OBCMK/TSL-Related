#Version 7
#BeginDescription
Version 1.0   24.05.2005   th@hsbCAD.de
   - applies extended log course based numbering with an individual start number to log walls.
   - nummeriert Blockbohlen lagenbasiert beginnend bei einer frei wählbaren Startnummer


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
	PropInt nStartNr (1,1,T("Start Number"));
	

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		showDialog();

	// declare standards
		Element el = _Element[0];
		if (!el.bIsValid()) return;

		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
	// get all beams
  	 Beam bm[0];
		bm = el.beam();
		bm = vy.filterBeamsPerpendicularSort(bm);	
	
	//Display
		//Display dp(32);
		//dp.draw(scriptName(),_Pt0, _XW,_YW,1,1,_kDeviceX);
	
	// number
		String sWallNr = el.number();
		int nSub, nSub2;
		nSub = nStartNr;
		nSub2 = 1;
		for (int i = 0; i < bm.length(); i++){
			if ( i > 0){
				if (vy.dotProduct(bm[i].ptCen() - bm[i-1].ptCen()) > U(0.1))
					nSub++;
				else
					nSub2++;	
			}
			bm[i].setLabel(sWallNr);
			bm[i].setSubLabel(nSub);
			bm[i].setSubLabel2(nSub2);	
			/*dp.color(32);			
			dp.draw(bm[i].realBody());
			dp.color(3);
			dp.draw(sWallNr + "-" + nSub + "-" + nSub2 ,bm[i].ptCen() + vz * U(200), _XW,_YW,1,1,_kDeviceX);*/
		}

		eraseInstance();
		return;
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
M`4`%`!0`4`%`!0`4`%`!0!.+24C(Q^=3S(=A?L<OH/SHYD%@^QR^@_.CF06#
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
"_]D%
`

#End
