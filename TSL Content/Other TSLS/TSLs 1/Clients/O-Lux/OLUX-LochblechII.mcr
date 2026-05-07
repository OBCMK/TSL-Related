#Version 7
#BeginDescription
Version 1.1   th@hsbCAD.de    02.08.2006
   - Auswahl Einfügeseiten
   - Verbindungsmittel ergänzt
   - Datenausgabe
Version 1.0   th@hsbCAD.de    02.08.2006
   - erzeugt Lochblechverbindung zwischen beliebig vielen Stäben
   - optional Bearbeitung durch Fingerfräse oder Universalfräse
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");


	String sArNY[] = {T("No"), T("Yes")};
	
	PropDouble dWidth(0,U(100), T("Width"));
	PropDouble dHeight(1,U(100), T("Height"));
	PropDouble dThick(2,U(10), T("Thickness"));
	PropDouble dWidthOff(3,U(10), T("Offset") + " " + T("Width"));
	PropDouble dHeightOff(4,U(10), T("Offset") + " " + T("Height"));
	PropDouble dThickOff(5,U(2), T("Offset") + " " + T("Thickness"));

	String sArSide[] = {T("Side") + " 1", T("Side") + " 2", T("Side") + " 1+2"};
	PropString sSide(2, sArSide, T("Side"));
	
	String sArType[] = {T("Fingermill"), T("Universal Mill")};
	PropString sType(0, sArType, T("Type of Milling"));

	PropString sHWDesc(4, "", T("Description" + " " + T("Hardware")));
	PropString sHWMat(3, "Stahl, feuerverzinkt", "   " + T("Material"));
	
	PropInt nQty(1, 1, "   " + T("Quantity"));
	PropDouble dHWDiam(6,U(10), "   " + T("Diameter"));
	PropDouble dHWLength(7,U(10), "   " + T("Length"));
		
	PropString sDimStyle (1, _DimStyles, T("Dimstyle"));
	PropInt nColor (2,171,T("Color"));
						
// bOnInsert
	if (_bOnInsert) {
		PrEntity ssB(T("Select Beams"), Beam());
	  	if (ssB.go())
	  		_Beam= ssB.beamSet();
		_Pt0 = getPoint();
		return;
	}// end on insert
	
// stopp
	if (_Beam.length() < 1)
	{
		eraseInstance();
		return;	
	}	

// ints
	int nType = sArType.find(sType);
	int nSide = sArSide.find(sSide);	
			
// declare standards
	Vector3d vx,vy,vz;
	vx = _Beam[0].vecX(); vx.vis(_Pt0,1);
	vy = _Beam[0].vecX().crossProduct(_ZU); vy.vis(_Pt0,3);
	vz = _ZU; vz.vis(_Pt0,150);

// reference point
	Point3d ptRef = _Pt0 - vz * (vz.dotProduct(_Pt0-_Beam[0].ptCen()) - 0.5 * _Beam[0].dD(vz))	;
	ptRef.vis(2);
	
// Body
	Body bd(ptRef, vx, vy, vz, dWidth, dHeight, dThick,0,0,-1);
	//bd.vis(3);

//restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);	
	
// display	
	double dMirrThick = _Beam[0].dD(vz)-dThick;
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	if (nSide == 0 || nSide == 2)
		dp.draw(bd);
	if (nSide == 1 || nSide == 2)
	{
		bd.transformBy(-vz * dMirrThick );
		dp.draw(bd);	
	}
		
// millings
	if (nType == 0)// fingemill
	{
		if (nSide == 0 || nSide == 2)
		{
			House hs(ptRef, vx, vy, -vz, dWidth+dWidthOff, dHeight+dHeightOff, dThick+dThickOff,0,0,1);	
			hs.setRoundType(_kReliefSmall);
			hs.addMeToGenBeamsIntersect(_Beam);
		}
		if (nSide == 1 || nSide == 2)
		{
			House hs(ptRef-vz * _Beam[0].dD(vz), vx, vy, vz, dWidth+dWidthOff, dHeight+dHeightOff, dThick+dThickOff,0,0,1);	
			hs.setRoundType(_kReliefSmall);
			hs.addMeToGenBeamsIntersect(_Beam);			
		}
	}	
	else if(nType == 1)// universal
	{
		PLine pl(vz);
		pl.addVertex(ptRef - vx * 0.5*(dWidth+dWidthOff) - vy * 0.5*(dHeight+dHeightOff));
		pl.addVertex(ptRef - vx * 0.5*(dWidth+dWidthOff) + vy * 0.5*(dHeight+dHeightOff));
		pl.addVertex(ptRef + vx * 0.5*(dWidth+dWidthOff) + vy * 0.5*(dHeight+dHeightOff));
		pl.addVertex(ptRef + vx * 0.5*(dWidth+dWidthOff) - vy * 0.5*(dHeight+dHeightOff));	
		pl.close();
		pl.vis(6);					
		PlaneProfile ppMp(pl);
		for (int i = 0; i < _Beam.length(); i++)
		{
			Vector3d vxMill = _Beam[i].vecX();
			Vector3d vyMill = _Beam[i].vecX().crossProduct(vz);
			
			PlaneProfile ppBm;
			ppBm = _Beam[i].envelopeBody().extractContactFaceInPlane(Plane(ptRef, vz),U(100));	
			
			ppBm.intersectWith(ppMp);
			LineSeg ls = ppBm.extentInDir(_Beam[i].vecX());
			ppBm.vis(1);
			ls.vis(3);
			vyMill.vis(ls.ptMid(),2);
			double dMillWidth = abs(_Beam[i].vecX().dotProduct(ls.ptStart() - ls.ptEnd()));
			
			if (nSide == 0 || nSide == 2)
			{
				BeamCut bc(ls.ptMid(),vyMill , _Beam[i].vecX(), vz, _Beam[i].dD(vyMill)*2, dMillWidth,dThick+dThickOff, 0,0,-1);
				_Beam[i].addTool(bc);
			}
			if (nSide == 1 || nSide == 2)
			{
				BeamCut bc(ls.ptMid()-vz * _Beam[0].dD(vz),vyMill , _Beam[i].vecX(), vz, _Beam[i].dD(vyMill)*2, dMillWidth,dThick+dThickOff, 0,0,1);
				_Beam[i].addTool(bc);
			}			
			
			
		}	
	}// endif universal
	
// output
	//double output
	int nOutQty = nQty;
	if (nSide> 1)
		nOutQty *=2;

	//export to dxa if linked to element
	Element el;
	el = _Beam[0].element();
	if (el.bIsValid()){
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", T("Lochblech"));
		mapSub.setInt("Qty", nOutQty );
		mapSub.setDouble("Width", dWidth );
		mapSub.setDouble("Length", dHeight );
		mapSub.setDouble("Height", dThick );				
		mapSub.setString("Mat", "");
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");	
		mapSub.setString("Type", T("Lochblech") + ": " + dHeight + "x" + dWidth + "x" + dThick );	
		//mapSub.setInt("Iconside",nSide);					
		_Map.setMap("TSLBOM", mapSub);
	}	
	
	// hardware
	Hardware( "HW", sHWDesc, "", dHWLength, dHWDiam, nOutQty , sHWMat, "");
	setCompareKey(String(dWidth)+String(dHeight)+String(dThick)+sHWDesc+String(nQty)+String(nSide));
		
	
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
M!0`4`%`!0!+;Q>;(`1\HY8T`6W;<Q-4C9*R&TQA0`4`%`!0`4`%`!0`4`%`!
M0`4`#':GNW\J:5R)/H0U1`4`%`!0`4`%`!0!+;J"^X\*O)J9.R`KW$OG2EN@
MZ`5F(BH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"]&GDP
M!?XFY;_/^>]-%Q74*HT"@`H`*`"@`H`*`"@`H`*`"@`H`51D\].]`F[$3MO8
MG\JM*QD-H`*`"@`H`*`"@!1R<"@"2Y?R81"O5AEC_G_.*R;NQ%*D`4`%`!0`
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
$%`#_V5`!
`

#End
