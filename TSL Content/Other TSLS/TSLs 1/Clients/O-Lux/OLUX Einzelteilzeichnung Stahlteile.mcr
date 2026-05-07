#Version 7
#BeginDescription
Version 1.0   27.07.2005   th@hsbCAD.de
   - erzeugt eine Einzelteilzeichnung von TSL Baugruppen
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

// props

	PropDouble dOffX(0, U(80), T("Offset Dimline"));
	PropDouble dOffY(1, U(300), T("Offset View"));
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(1,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
		
// on insert
	if (_bOnInsert){
		showDialog();
		_Entity.append(getTslInst(T("Select Section")));
		_Pt0 = getPoint(T("Insertion Point"));		
	}// end on insert


// declare standards
	TslInst tsl;
	Entity ent;
	if (_Entity.length() <=0){
		eraseInstance();
		return;
	}
	ent = _Entity[0];
	tsl = (TslInst)ent;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	vx=_XW;
	vy=_YW;
	vz=_ZW;
	
// some ints
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	
			



		
// check attached tsl's
	setDependencyOnEntity(tsl);
	Point3d ptRef = _Pt0;
	
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	for (int i = 0; i < tsl.map().length(); i++){
		if (tsl.map().hasString("TSLShopDesc" + i))
			dp.draw(tsl.map().getString("TSLShopDesc" + i), _Pt0, vx, vy, 1, (i*-3));
			
		if (tsl.map().hasMap("mp" + i)){
	
			Map mapSub = tsl.map().getMap("mp" + i);
			Vector3d vxMp, vyMp, vzMp;
			vxMp = mapSub.getVector3d("vx");
			vyMp = mapSub.getVector3d("vy");
			vzMp = mapSub.getVector3d("vz");
			Point3d ptMp = mapSub.getPoint3d("pt0");
			
	
			Point3d ptDimX0[0], ptDimX1[0], ptDimY0[0], ptDimY1[0];	
			PLine pl[0];
			// declare dimline
			CoordSys csTrans;
			csTrans.setToAlignCoordSys(ptMp, vxMp, vyMp, vzMp, _Pt0, vx , vy , vz);	
			
			for (int j = 0; j < mapSub.length(); j++){
				if (mapSub.hasPLine("pl" + j))
					pl.append(mapSub.getPLine("pl" + j));

				Point3d pt;
				if (mapSub.hasPoint3d("ptDimX0_" + j)){
					pt = mapSub.getPoint3d("ptDimX0_" + j);
					pt.transformBy(csTrans);
					ptDimX0.append(pt);
				}
				if (mapSub.hasPoint3d("ptDimX1_" + j)){
					pt = mapSub.getPoint3d("ptDimX1_" + j);
					pt.transformBy(csTrans);					
					ptDimX1.append(pt);
				}
				if (mapSub.hasPoint3d("ptDimY0_" + j)){
					pt = mapSub.getPoint3d("ptDimY0_" + j);
					pt.transformBy(csTrans);					
					ptDimY0.append(pt);
				}
				if (mapSub.hasPoint3d("ptDimY1_" + j)){
					pt = mapSub.getPoint3d("ptDimY1_" + j);
					pt.transformBy(csTrans);					
					ptDimY1.append(pt);
				}								
				
			}// next j
			
			// get bounding box
			Point3d  ptAllX[0], ptAllY[0];
			ptAllX.append(ptDimX0);
			ptAllX.append(ptDimX1);
			ptAllY.append(ptDimY0);
			ptAllY.append(ptDimY1);
			ptAllX = Line(_Pt0 , vx).orderPoints(ptAllX);						
			ptAllY = Line(_Pt0 , vy).orderPoints(ptAllY);	
			double dXBound, dYBound;
			dXBound = abs(vx.dotProduct(ptAllX[0] - ptAllX[ptAllX.length()-1]));
			dYBound = abs(vy.dotProduct(ptAllY[0] - ptAllY[ptAllY.length()-1]));

			// add grip and set ref
			if(_PtG.length() < i+1){
				if (i==0)
					ptRef = ptRef  + vx * 0.5 * dXBound - vy * dYBound;
				_PtG.append(ptRef + vy *  (dOffY + 0.5 * dYBound));
			}
			ptRef = _PtG[i];
			
			//transformation to grip
			CoordSys csGrip;
			csGrip.setToTranslation(_PtG[i] - _Pt0);
			
			//draw poly
			for (int j = 0; j < pl.length(); j++){
				pl[j].transformBy(csTrans);
				pl[j].transformBy(csGrip);
				dp.draw(pl[j]);
			}	
			
			//draw infotxt
			if (mapSub.hasString("sTxt0") && mapSub.hasPoint3d("ptTxt0")){
				Point3d ptTxt = mapSub.getPoint3d("ptTxt0");
				ptTxt.transformBy(csTrans);
				ptTxt.transformBy(csGrip);		
				dp.draw(mapSub.getString("sTxt0"),ptTxt, _XW,_YW,1,3);		
			}
				  

			for (int j = 0; j < ptDimX0.length(); j++)
				ptDimX0[j].transformBy(csGrip);
			for (int j = 0; j < ptDimX1.length(); j++)
				ptDimX1[j].transformBy(csGrip);
			for (int j = 0; j < ptDimY0.length(); j++)
				ptDimY0[j].transformBy(csGrip);
			for (int j = 0; j < ptDimY1.length(); j++)
				ptDimY1[j].transformBy(csGrip);				
																		
			DimLine dlX0(_PtG[i]  - vy * (0.5 * dYBound + dOffX), vx, vy);
			DimLine dlY0(_PtG[i]  - vx * (0.5 * dXBound + dOffX), vy, -vx);
			DimLine dlX1(_PtG[i]  + vy * (0.5 * dYBound + dOffX), vx, vy);
			DimLine dlY1(_PtG[i]  + vx * (0.5 * dXBound + dOffX), vy, -vx);
						
			// declare dim
			Dim dimX0(dlX0,  ptDimX0, "<>",  "<>",nDispDelta, nDispChain); 
			Dim dimY0(dlY0,  ptDimY0, "<>",  "<>",nDispDelta, nDispChain); 
			Dim dimX1(dlX1,  ptDimX1, "<>",  "<>",nDispDelta, nDispChain); 
			Dim dimY1(dlY1,  ptDimY1, "<>",  "<>",nDispDelta, nDispChain); 
			dimY0.setReadDirection(-vx);
			dimY1.setReadDirection(-vx);
			//Display dp(92);
			
			//dp.addViewDirection(_ZW);	
			if (ptDimX0.length() > 1)
				dp.draw(dimX0);	
			if (ptDimY0.length() > 1)
				dp.draw(dimY0);				
			if (ptDimX1.length() > 1)
				dp.draw(dimX1);	
			if (ptDimY1.length() > 1)
				dp.draw(dimY1);
		}//endif map
	}//next i				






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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
!V0H`
`

#End
