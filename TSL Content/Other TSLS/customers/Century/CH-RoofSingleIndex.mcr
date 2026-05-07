#Version 7
#BeginDescription
Version 1.2   28.06.2006   th@hsbCAD.de
   - dxi output enhanced
Version 1.1   16.03.2006   th@hsbCAD.de
   - parent indices are underlined
   - parent information published to advanced features
Version 1.0   30.01.2006   th@hsbCAD.de
   - creates a single labeling based on a parent beam
   - satellite tsl of CH-RoofIndex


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
//basics and props
	U(1,"mm");

	PropString sLabel(1,"",T("Label"));	
	sLabel.setDescription(T("Shows and defines label of selected beam or sheet.") + " " + T("Using this tsl the property 'label' will be write protected."));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	sDimStyle.setDescription(T("Sets the dimstyle of the text display"));
	PropInt nColor (0,0,T("Color"));	
	nColor.setDescription(T("Sets the color of the text display"));	

// on insert
	if(_bOnInsert)
	{
		_Beam.append(getBeam(T("Select parent beam.")));
		
		
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of beams and/or sheets"),GenBeam());
		if (ssE.go())
			ents = ssE.set();
			
		_Entity = ents;		
		showDialog();
		
		if (ents.length() < 1)
		{
			eraseInstance();
			return;
		}	
		else
		{
			GenBeam gb = (GenBeam)ents[0];
			_Pt0 = gb.ptCen();
		}
		
		// write to map
		_Map.setEntity("bmPar", _Beam[0]);
		for (int i=0; i<ents.length(); i++)
			_Map.setEntity("gb" + i, ents[i]);		

		return;
	}


	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);

// erase if no label attached
	if (sLabel == "")
	{
		reportMessage("\n" + T("Property label is required."));
		eraseInstance();
		return;	
	}



// get entities from map
	Beam bmPar;
	if (_Map.hasEntity("bmPar"))
	{
		Entity ent;
		ent = _Map.getEntity("bmPar");
		bmPar = (Beam) ent;
	}
	
	if (!bmPar.bIsValid())
	{
		eraseInstance();
		return;				
	}
	
	GenBeam gb[0];
	for (int i = 0; i < _Map.length(); i++)
	{
		if (_Map.hasEntity("gb"+i))
		{
			Entity ent = _Map.getEntity("gb"+i);
			if (_Entity.find(ent) < -1)
				_Entity.append(ent);
			setDependencyOnEntity(ent);
			gb.append((GenBeam)ent);
			gb[gb.length()-1].setLabel(sLabel);		
		}		
	}// next i
	
// get max section data from map
	double dLength, dWidth, dHeight;
	if (_Map.hasDouble("Length"))
		dLength = _Map.getDouble("Length");
	else
		dLength = bmPar.dL();
	if (_Map.hasDouble("Width"))
		dWidth = _Map.getDouble("Width");
	else
		dWidth = bmPar.dW();
	if (_Map.hasDouble("Length"))
		dHeight = _Map.getDouble("Height");	
	else
		dHeight = bmPar.dH();				




// declare standards
	Entity ents[0];
	ents = _Entity;
	if (_Entity.length() < 1){
		eraseInstance();
		return;	
	}
	

// create snap to center
	Point3d ptSnap;
	ptSnap = Line(gb[0].ptCen(), gb[0].vecX()).closestPointTo(_Pt0);

// check if it is the parent
	int bIsPar = FALSE;
	for(int i = 0; i < gb.length(); i++)
		if (gb[i].handle() == bmPar.handle())
			bIsPar = TRUE;
		
// Display
	Display dp(2);
	dp.dimStyle(sDimStyle);
	if (Vector3d(_Pt0 - ptSnap).length() > U(1))
		dp.draw(PLine(_Pt0, ptSnap));
	dp.draw(sLabel, _Pt0, _XW, _YW, 0,0,_kDeviceX);
	
	if(bIsPar)
	{	
		double dTxtW = dp.textLengthForStyle(sLabel, sDimStyle);
		double dTxtH = dp.textHeightForStyle(sLabel, sDimStyle);		
		PLine plPar(_ZW);
		plPar.addVertex(_Pt0 - 0.6 * _YW * dTxtH - 0.6 * _XW * dTxtW);
		plPar.addVertex(_Pt0 - 0.6 * _YW * dTxtH + 0.6 * _XW * dTxtW);
		plPar.addVertex(_Pt0 - 0.65 * _YW * dTxtH + 0.6 * _XW * dTxtW);
		plPar.addVertex(_Pt0 - 0.65 * _YW * dTxtH - 0.6 * _XW * dTxtW);	
		plPar.close();
		dp.color(1);	
		dp.draw(PlaneProfile(plPar),_kDrawFilled);
		_Map.setInt("isParent", TRUE);
	}
	
// get beams from groups
	Group grAll[0];
	Beam bmAll[0];
	grAll = bmPar.groups();

// query all beams in group if dataoutput is not blocked
	if (_Map.getInt("bOutPutBlocked") ==  FALSE)
	{
		Entity entBm[0];
		for (int g = 0; g < grAll.length(); g++)
			entBm.append(grAll[g].collectEntities(FALSE,Beam(), _kModel));
	
	// collect beams of same label	
		int nQtyPar = 1, nQtyTotal;	
		for (int b = 0; b < entBm.length(); b++)		
		{
			Beam bmLinked = (Beam)entBm[b];
			if (bmLinked != bmPar && bmLinked.label() == bmPar.label())
			{
				// get the singleindices linked to it
				TslInst tsl[0];
				tsl = bmLinked.tslInstAttached();
				for (int t = 0; t < tsl.length(); t++)
				{
					if (tsl[t].scriptName() == scriptName())
					{
						Map mapLinked = tsl[t].map();
						mapLinked.setInt("bOutPutBlocked", TRUE);
						tsl[t].setMap(mapLinked);
						if (mapLinked.getInt("isParent") == TRUE)
							nQtyPar++;
						else
							nQtyTotal++;
						// found one, go to next beam
						break;
					}// endif it is a single index
				}// next t				
			}// end if linkled and notparent
		}// next b
	
		// write data to dxi		
		dxaout("DESCRIPTION", scriptName());
		dxaout("LENGTH", dLength);
		dxaout("WIDTH", dWidth);
		dxaout("HEIGHT", dHeight);
		dxaout("AMOUNT",1 + nQtyTotal/nQtyPar); 
		dxaout("MATERIAL",bmPar.material());
		dxaout("LABEL",bmPar.label());
		exportToDxi(true);
		
	}// end if blocked

	
	if (grAll.length() > 0){
		grAll[0].addEntity(_ThisInst,TRUE,0,'I');		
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P".LC$*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`#..E`"$`]5!ICNT-,2]B1^O^%/F8^9C3$PZ8/TI\R*YD,((
MZ@CZU15[B4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`%FLC$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`SVH`:4
M4]5_*G=CNQIB'\+?G3YBN?N-,;CMGZ57,A\R&=.M,H*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+-9&(4`%`!0`4`%`!0`4`%`!0`4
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
2"@`H`*`"@`H`*`"@`H`*`/_9
`



#End
