#Version 7
#BeginDescription
Version 1.4   28.03.2008   th@hsbCAD.de
   DE   bugfix erste Bohle
           die Eigenschaft 'Z-Dimension' wird automatisch korrigiert, wenn ein ungültiger Wert eingegeben wurde
   EN   bugfix first log
           the property Z Dimension will be adjusted if an invalid value has been set
Version 1.3   11.03.2008   th@hsbCAD.de
Version 1.2   11.03.2008   th@hsbCAD.de
DE
neue Option 'Starthöhe'
EN
new option 'Start height'

Version 1.1   05.04.2006   th@hsbCAD.de
   - optional width of bottom and top mill added, if value = 0
     automatic calculation of width
Version 1.0   03.04.2006   th@hsbCAD.de
   - creates a notch between two log walls with an free angle
   - uses complex beamcuts




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropDouble dDimX (0,U(40),T("X Dimension"));
	PropDouble dDimY (1,U(5),T("Y Dimension"));
	PropDouble dDimZ (2,U(20),T("Z Dimension"));

	PropDouble dStartHeight(6,U(0),T("|Start Height|"));	
	PropDouble dDepthT (3,U(40),T("Depth Top"));
	PropDouble dDepthB (4,U(40),T("Depth Bottom"));
	PropDouble dWidthBotTopMill(5,0,T("Width of bottom/top mill") + " " + T("(0 = auto)"));		

	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	

// bOnInsert   
	if(_bOnInsert){
		_Element.append(getElement(T("Select the First Element")));
		_Element.append(getElement(T("Select the Second Element")));
		//_Pt0 = getPoint(T("select insertion point"));
		showDialogOnce();
		return;
	}
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// auto adjust dDimZ
	if (dDimZ< 2 *dDimY)
	{
		dDimZ.set(2*dDimY);
		reportNotice("\n" + T("Z Dimension") + " " + T("has been adjusted"));
	}
	
// declare standards
	Element el[0];
	if (_Element.length() < 2)
		return;
		
	//get elements
	el.append(_Element[0]); 
	el.append(_Element[1]);
	
	
	CoordSys cs[0];
	Vector3d vx[0], vy[0], vz[0];
	Point3d ptOrg[0];
	PLine plOL[0];
	double dBmW[0];
	
	for (int i=0; i<el.length(); i++)
	{
		cs.append(el[i].coordSys());
		vx.append(el[i].coordSys().vecX());	
		vy.append(el[i].coordSys().vecY());
		vz.append(el[i].coordSys().vecZ());	
		ptOrg.append(el[i].coordSys().ptOrg());	
		ptOrg[i].vis(i);
		dBmW.append(el[i].dBeamWidth());
		plOL.append(el[i].plOutlineWall());	
	}
	
	
// get corner points
	Point3d ptX[0];
	PlaneProfile pp(plOL[0]);
	pp.intersectWith(PlaneProfile (plOL[1]));
	//pp.vis(1);
	PLine plPP[] = pp.allRings();
	ptX.append(plPP[0].vertexPoints(TRUE));
	_Pt0.setToAverage(ptX);
	_Pt0.vis(6);

	Point3d ptX1[0];	
	pp.shrink(dDimZ);
	//pp.vis(2);
	PLine plPP1[] = pp.allRings();
	ptX1.append(plPP1[0].vertexPoints(TRUE));
	
	for (int i=0; i<ptX.length(); i++)
		ptX[i].vis(i);

	for (int i=0; i<ptX1.length(); i++)
		ptX1[i].vis(i);


// display
	Display dp(nColor);
	dp.draw(pp);
	
// create body to filter beams
	Body bdInt(plPP[0], vy[0] * U(20000), 0);
	//bdInt.vis(3);

// unite shapes to find valid beams
	PlaneProfile ppEnvelope0, ppEnvelope1;
	ppEnvelope0 = PlaneProfile(el[0].plEnvelope(_Pt0));
	ppEnvelope1 = PlaneProfile(el[1].plEnvelope(_Pt0));	
	//allign 1 with 0
	CoordSys cs01;
	cs01.setToAlignCoordSys(_Pt0, vx[1], vy[1], vz[1],_Pt0, vx[0], vy[0], vz[0]);
	ppEnvelope1.transformBy(cs01);
	ppEnvelope0.intersectWith(ppEnvelope1);

	// get slice
	ppEnvelope1 = bdInt.getSlice(Plane(_Pt0, vz[0]));
	ppEnvelope0.intersectWith(ppEnvelope1);	
	ppEnvelope0.vis(5);
	
	// get extremes
	LineSeg ls = ppEnvelope0.extentInDir(vy[0]);
	double dIntHeight = abs(vy[0].dotProduct(ls.ptStart() - ls.ptEnd()));
	
	// redefine intersectional body
	bdInt = Body(plPP[0], vy[0] * (dIntHeight-dStartHeight) , 1);	
	bdInt.transformBy(vy[0]*dStartHeight);
	bdInt.vis(3);
	
// collect beams
	Beam bmAll0[0], bmAll1[0], bm0[0], bm1[0];	
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();	
	
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[0].filterBeamsPerpendicularSort(bmAll1);					

// create body to filter beams
	bm0 = bdInt.filterGenBeamsIntersect(bmAll0);
	bm1 = bdInt.filterGenBeamsIntersect(bmAll1);	
	
// determine which one is the bottom log element
	int nIsBottom;
	if (bm0.length()>0 && bm1.length()>0)
	{
		double d1, d2;
		d1 = bm0[0].realBody().lengthInDirection(vy[0]);
		d2 = bm1[0].realBody().lengthInDirection(vy[0]);		
		if (bm0[0].realBody().lengthInDirection(vy[0])>bm1[0].realBody().lengthInDirection(vy[0]))	
			nIsBottom = 1;
		
	}		
				
// add beamcuts
	for (int i=0; i<ptX1.length(); i++)
	{
		int n = i+1;		if (n == ptX1.length()) 	n = 0;
		
		// do mitres
		Vector3d vxM = ptX1[i] - ptX[i];
		double dWidth = vxM.length();
		vxM.normalize();
		BeamCut bcMitre0(ptX[i]+vy[0]*dStartHeight, vy[0], vxM,vy[0].crossProduct(vxM), dIntHeight-dStartHeight , dWidth, dBmW[0], 1,1,1 );
		BeamCut bcMitre1(ptX[i]+vy[0]*dStartHeight, vy[0], vxM,vy[0].crossProduct(vxM), dIntHeight-dStartHeight, dWidth, dBmW[0], 1,1,-1 );

		// do Z milling
		vxM = ptX1[n] - ptX1[i];
		dWidth = vxM.length();
		vxM.normalize();		
		BeamCut bcZ0(ptX1[i]+vy[0]*dStartHeight, vy[0], vxM,vy[0].crossProduct(vxM), dIntHeight-dStartHeight, dWidth, dBmW[0], 1,1,-1 );
		BeamCut bcY0((ptX1[i]+ptX1[n])/2+vy[0]*dStartHeight, vy[0], vxM,vy[0].crossProduct(vxM), dIntHeight-dStartHeight, dDimX, dDimY*2, 1,0,0 );	
		//bcZ0.cuttingBody().vis(i);				
		
				
		if (i % 2 != 0)
		{
			if (dDimZ > 0) bcMitre0.addMeToGenBeamsIntersect(bm0);
			if (dDimZ  > 0) bcMitre1.addMeToGenBeamsIntersect(bm1);			
			if (dDimY > 0) bcY0.addMeToGenBeamsIntersect(bm1);
			if (dDimZ > 0) bcZ0.addMeToGenBeamsIntersect(bm1);
		}
		else
		{
			if (dDimZ > 0) bcMitre0.addMeToGenBeamsIntersect(bm1);	
			if (dDimZ > 0) bcMitre1.addMeToGenBeamsIntersect(bm0);	
			if (dDimY > 0) bcY0.addMeToGenBeamsIntersect(bm0);	
			if (dDimZ > 0) bcZ0.addMeToGenBeamsIntersect(bm0);							
		}	
		//bcMitre1.cuttingBody().vis(i);	
	}
	
// do bottom and top mills for beams
	Beam bm[0];
	bm = bm0;
	Vector3d vxOther, vyOther, vzOther;
	vxOther = vx[1];
	vyOther = vy[1];
	vzOther = vz[1];		
	//loop over both elements
	for (int e=0; e<el.length(); e++)	
	{
		// loop over beams of selected element
		for (int i=0; i<bm.length(); i++)
		{
			// standard bot and top mills
			double dBcWidth = dBmW[1] - 2 * (dDimZ+dDimY);
			
			// not automode for width
			if (dWidthBotTopMill > 0)
				dBcWidth = dWidthBotTopMill; 
			
			
			// transformation vectors for beamcuts
			Vector3d  vyTop, vyBot;
			vyBot = vy[0] * (vy[0].dotProduct(bm[i].ptCen() -_Pt0)+ dDepthB- 0.5 * bm[i].dD(vy[0]));
			vyTop = vy[0] * (vy[0].dotProduct(bm[i].ptCen() -_Pt0)- dDepthT +  0.5 * bm[i].dD(vy[0]));
			if (dBcWidth > 0 && dDepthB>0)
			{
				BeamCut bcBot(_Pt0, vxOther, vzOther, vyOther, U(1000), dBcWidth, 2 * dDepthB, 0,0,-1);
				bcBot.transformBy(vyBot ); 
				if (i!=0 || e != nIsBottom)//|| vyBot.length()>dStartHeight
				{
					bm[i].addTool(bcBot);		
					//reportNotice("\ne" + e + "  i:" + i + "  h=" + vyBot.length());	
				}	
				if (vyTop.length() < dIntHeight)	
				{
					BeamCut bcTop(_Pt0, vxOther, vzOther, vyOther, U(1000), dBcWidth, 2 * dDepthT, 0,0,1);
					bcTop.transformBy(vyTop ); 
					bm[i].addTool(bcTop);//bcTop.cuttingBody().vis(i);
				}
			}
	
	
			// side mills for z-offset
			for (int p=0; p<ptX1.length(); p++)
			{
				if (p % 2 != e && dDimY > 0)
				{
					int n = p+1;		if (n == ptX1.length()) 	n = 0;
					Vector3d vxM = ptX1[n] - ptX1[p];	
					double dWidth = (vxM.length() - dDimX);
					
					// skip if smaller than 1mm
					if (dWidth > U(1) && dDimZ>0)
					{
						vxM.normalize();
						if (i!=0 || e != nIsBottom) // don't do for first log unless it's the bottom one
						{
							BeamCut bcSideBot(ptX1[p], vy[0], vxM,vy[0].crossProduct(vxM), bm[i].dD(vy[0]), dWidth, 2 * dDimZ, -1,0,1 );
							bcSideBot.transformBy(vyBot);	
							bm[i].addTool(bcSideBot);		bcSideBot.cuttingBody().vis(p);	
							bcSideBot.transformBy(vxM * (dWidth + dDimX));	
							bm[i].addTool(bcSideBot);		bcSideBot.cuttingBody().vis(p);				
						}	
						if (vyTop.length() < dIntHeight)	
						{							
							BeamCut bcSideTop(ptX1[p], vy[0], vxM,vy[0].crossProduct(vxM), bm[i].dD(vy[0]), dWidth, 2 * dDimZ, 1,0,1 );
							bcSideTop.transformBy(vyTop);		
							bm[i].addTool(bcSideTop);		//bcSideTop.cuttingBody().vis(p);	
							bcSideTop.transformBy(vxM * (dWidth + dDimX));	
							bm[i].addTool(bcSideTop);		//bcSideTop.cuttingBody().vis(p);	
						}		
					}		
				}
			}// next p
		}// next i
	bm = bm1;
	vxOther = vx[0];
	vyOther = vy[0];
	vzOther = vz[0];			
	}// next e element
				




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
M"`$=`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`)UZ4#"@0M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`E`"9
M-`#J`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"*1_+?)/RD'
MCW%6E=`.B#",;SEN]3*U]`'T@"@`H`3KQ0,6@04`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`TG-`!B@`%`#J`"@`H`*`"@`H`*`"@`H`*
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
/BF`V@`H`*`"@!0:``/_9
`





#End
