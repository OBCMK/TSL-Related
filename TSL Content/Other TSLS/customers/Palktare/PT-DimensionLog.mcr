#Version 7
#BeginDescription
Version 1.3.   2006-04-05   aj@hsb-cad.com
   - bugfix centerpoint log notch
Version 1.2.   2006-03-14   aj@hsb-cad.com
   - allow to apply to multiple elements at the same time
Version 1.1.   2006-03-10   th@hsbCAD.de
   - property chain dim opening added
Version 1.0    2006-03-10   aj@hsb-cad.com
   - creates additional dimlines in the shopdrawing of logs
   - dim points are taken from the tool standard log wall intresection and/or
     the opening

How to use:
   - select element
   - determine properties
   - after insertion of tsl, call hsb_shopdrawing for the creation of the
     shopdrawing including the added dimensions



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	String sArSelection[]= {T("Log"), T("Element")};
	String sArDisplayInModel[]= {T("Yes"), T("No")};
	PropString sSelection (1, sArSelection, T("Object to Select"));
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(3,sArDisplayMode,T("Display mode") + " " + T("Chain"));
	PropString sDisplayModeChainOp(5,sArDisplayMode,T("Display mode") + " " + T("Chain Opening"),2);
	
	PropString sDisplayInModel(4,sArDisplayInModel,T("Display in model space"),1);


//_bOnInsert
	if(_bOnInsert)
	{
		showDialog();
		int nSelection = sArSelection.find(sSelection);
		if (nSelection)// following code is for elements
		{
		//Find all the elements that areselected
		
			PrEntity ssE("\nSelect a set of elements",Element());
			if (ssE.go())
			{
				Entity ents[0]; 
				ents = ssE.set(); 
			// turn the selected set into an array of elements
				for (int i=0; i<ents.length(); i++)
				{
					Element el = (Element)ents[i]; // cast the entity to a element    
					_Element.append(el);
				}
 			}
		
		//Loop that look all the elemets
			for (int k=0; k<_Element.length(); k++)
			{
			//declare standards
				Element el = _Element[k];
				if (!el.bIsValid()) return;
		
				CoordSys cs;
				Point3d ptOrg;
				Vector3d vx,vy,vz;
		
				cs = el.coordSys();
				ptOrg = cs.ptOrg();
				vx=cs.vecX();
				vy=cs.vecY();
				vz=cs.vecZ();
			
			// collect logs
				Beam bm[0];
				Beam bmValid[0];
				bm = el.beam();
		
			// get tools			
				Entity ents[0];
	
				for (int i = 0; i< bm.length(); i++)
				{
					ents = bm[i].eToolsConnected();
		
					for (int j = 0; j< ents.length(); j++)
					{
					//find all the entitys that have a tool asigned
						if (bmValid.find(bm[i])==-1 && ents[j].typeDxfName()=="HSB_EWALLINTERSECTIONSTANDARD")
						{
							bmValid.append(bm[i]);
							break;
						}
						//reportNotice("\n" + ents[i].typeName());
						//reportNotice("\n" + ents[i].typeDxfName());
					}//end for
				}//end for

			// find opening
				Opening op[0];
				op = el.opening();
		
				for (int i = 0; i< op.length(); i++)
				{
					OpeningLog opl= (OpeningLog) op[i];
					if (opl.bIsValid())
					{
		
				//declare the plane profile that have the size of the open
				//first you declare the planethat have the same shape of the windows
				// after that you add the gap for the four side
					PlaneProfile pp(opl.plShape());
					PlaneProfile pp2= pp;
					pp2.transformBy (-vx*opl.dGapLeft());
					PlaneProfile pp3= pp;
					pp3.transformBy (vx*opl.dGapRight());
					pp.unionWith (pp2);
					pp.unionWith (pp3);
					pp3=pp;
					pp3.transformBy (-vy* opl.dGapBottom());
					pp2=pp;
					pp2.transformBy (vy*opl.dGapTop());
					pp.unionWith(pp2);
					pp.unionWith(pp3);
				
				//check all the beams to find which have intersection
					for (int j = 0; j<bm.length(); j++)
						{
						//declare plane profile for each beam
							PlaneProfile ppBm = bm[j].envelopeBody().extractContactFaceInPlane(Plane (ptOrg, vz), U(1));
	
						//find the intersection between the two planes (beam and open)
							if (ppBm.intersectWith(pp))
								if (bmValid.find(bm[j])==-1 && ppBm.area()>U(50))
									bmValid.append(bm[j]);
						}//endfor	
					}//endif
				}//endfor
			// declare tsl props
				TslInst tsl;
				String sScriptName = scriptName(); // name of the script

				Vector3d vecUcsX = _XW;
				Vector3d vecUcsY = _YW;
				Entity lstEnts[0];
				Beam lstBeams[1];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];
	
				lstPropString.append(sDimStyle);
				lstPropString.append(sSelection );
				lstPropString.append(sDisplayModeDelta);
				lstPropString.append(sDisplayModeChain);
				lstPropString.append(sDisplayInModel);
				lstPropString.append(sDisplayModeChainOp);
				lstPropInt.append(nColor);
			
			//find all the entities that have a tool assigned
				for (int i = 0; i<bmValid.length(); i++)
				{
					lstBeams[0]=bmValid[i];
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString);
				}
			}//end for that loop all the elements
			eraseInstance();
		}
		else// the user has selected to insert it only on a log
		{
			_Beam.append(getBeam());
		}
		return;
	}//end be on insert

//after On Insert
	
	if(_Beam.length()==0)
		return;
	
	Element el;
	el=_Beam[0].element();
	
	if (!el.bIsValid())
		return;
	
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
		
	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

//relocate _Pt0
	_Pt0=_Beam[0].ptCen();
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// some ints on dim props			
	int nDispDelta = _kDimNone, nDispChain = _kDimNone, nDispChainOp = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;		
	if (sDisplayModeChainOp == sArDisplayMode[0])	
		nDispChainOp = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChainOp = _kDimPerp;	

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(vz);
	//dp.draw(scriptName(),_Beam0.ptCen(), vx, vy, 0,0,_kDeviceX);
	sSelection.set (T("Log"));
	sSelection.setReadOnly(TRUE);
	
//Points in the extreme of each log
	Point3d ptExt[] = _Beam[0].envelopeBody().extremeVertices(vx);
	
//Dim Points
	Point3d ptDim[0];
	Point3d ptDim2[0];
	Point3d ptDimD[0];

	ptDim.append(ptExt[0]);
	ptDim2.append(ptExt[0]);

// get tools			
	Entity ents[0];

	ents = _Beam[0].eToolsConnected();
	
	for (int j = 0; j< ents.length(); j++)
	{
	//find all the entitys that have a tool asigned
		if (ents[j].typeDxfName()=="HSB_EWALLINTERSECTIONSTANDARD")
		{
		//Find the Midle point of the cut
			if (ents[j].bIsKindOf(ToolEnt()))
			{
				ToolEnt tEnt = (ToolEnt) ents[j];
				//Find the Midle point of the cut
				//Point3d ptGrip[] = ents[j].gripPoints();
				Point3d ptGrip = tEnt.ptOrg();
				if (ptGrip.length()>0)
					ptDim.append(ptGrip);
			}
		}
		else if ( ents[j].bIsKindOf(TslInst()) ) 
		{ //  TSL
			TslInst tsli = (TslInst) ents[j]; 
			if (tsli.scriptName()==scriptName() && tsli.handle() != _ThisInst.handle()) 
			{
				eraseInstance();
			} 
  		}// 
		
		
		
	}//end for

//Add the end point to the dimension with intersection
	ptDim.append(ptExt[1]);

// find opening
	Opening op[0];
	op = el.opening();

	for (int i = 0; i< op.length(); i++)
	{
		OpeningLog opl= (OpeningLog) op[i];
		if (opl.bIsValid())
		{
		//declare the plane profile that have the size of the open
		//firsth you declare the planethat have the same phape of the windows
		// after that you add the gap for the four side
			PlaneProfile pp = opl.plShape ();
			PlaneProfile pp2= pp;
			pp2.transformBy (-vx*opl.dGapLeft());
			PlaneProfile pp3= pp;
			pp3.transformBy (vx*opl.dGapRight());
			pp.unionWith (pp2);
			pp.unionWith (pp3);
			pp3=pp;
			pp3.transformBy (-vy* opl.dGapBottom());
			pp2=pp;
			pp2.transformBy (vy*opl.dGapTop());
			pp.unionWith(pp2);
			pp.unionWith(pp3);

		//Line across the planeprofile
			LineSeg ls = pp.extentInDir(vx);
		
		//check all the beams to find which have intersection
		//declare plane profile for each beam
			PlaneProfile ppBm = _Beam[0].envelopeBody().extractContactFaceInPlane(Plane (ptOrg, vz), U(1));
			ppBm.intersectWith(pp);
			LineSeg ls1 = ppBm.extentInDir(vx);

		//find the intersection between the two planes (beam and open)
			if (ppBm.intersectWith(pp))
				if (ppBm.area()>U(100))
				{
				//Add the extreme point of the open to ptDim
					ptDim2.append(ls.ptStart());
					ptDim2.append(ls.ptEnd());
					
					ptDimD.append(ls1.ptStart());
					ptDimD.append(ls1.ptEnd());

					//bmValid.append(bm[j]);
				}
		}//endif
	}//endfor

//Add the end point to the dimension with openning
	ptDim2.append(ptExt[1]);

//Point to make the dimlines
	Point3d ptVis = _Beam[0].ptCen()-vy*_Beam[0].dD(vy);

	Line ln (ptVis, vx);
//Proyect the point to one line
	ptDim=ln.projectPoints(ptDim);
	ptDim2=ln.projectPoints(ptDim2);

// create the dim
	// make up a dimline
	DimLine dlX(ptVis- vy * U(150), vx, vy);
	DimLine dlX2(ptVis - vy * U(300), vx, vy);
	
	Dim dim (dlX, ptDim, "<>",  "<>", nDispDelta, nDispChain);
	// dimline for opening
	Dim dim2 (dlX2, ptDim2, "<>",  "<>", nDispDelta, nDispChainOp);

// draw the display of the dim
	if (ptDim.length()>1)
		dp.draw(dim);	

	// dimline for opening
	if (ptDim2.length()>2)
		dp.draw(dim2);

	if (ptDimD.length()>1)
	{
		Line ln2 (ptDimD[0], vy);
		ptDimD = ln2.projectPoints(ptDimD);

		DimLine dlXD(ptDimD[0] + vx * U(50), vy, -vx);
		Dim dimD (dlXD, ptDimD, "<>",  "<>", _kDimNone, nDispChain);
		dp.draw(dimD);	
	}

	dp.showInShopDraw(_Beam[0]); 

	if (sArDisplayInModel.find(sDisplayInModel))
		dp.showInTslInst(FALSE);

//Assign the TSL to the elementgroup
	assignToElementGroup(el, TRUE, 0, 'E');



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
M"`%A`8L#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
5`*`"@`H`*`"@`H`*`"@`H`*``/_9
`




#End
