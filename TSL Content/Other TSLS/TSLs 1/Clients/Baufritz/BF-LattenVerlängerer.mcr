#Version 7
#BeginDescription
Version 1.1   14.12.2006   th@hsbCAD.de
   - bugFix Seite
Version 1.0   13.12.2006   th@hsbCAD.de
    - verlängert Platten / Latten nach liks oder rechts
    - die Objekte werden über die Angabe der Zone(n) 
      und optional des Materiials angegeben.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords stretch sheet; roof element
#BeginContents
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sArLR[] = { T("|Left|"), T("|Right|")};
	//PropInt nXX(0, 0, T("Int"));
	
	//PropString sXX(0, "hsbCAD", T("String"));	
	PropString sMultipleZone(0,"",T("|Multiple Zones|") + " " + T("|(Seperate by ';')|"));
	PropString sMultipleMat(1,"",T("|Multiple Materials|") + " " + T("|(Seperate by ';')|"));
	PropString sSide(2,sArLR,T("Richtung"));
	PropDouble dStartRange0(0, 0, "Bereich von" + " 1");	
	PropDouble dEndRange0(1, 0, "   bis" + " 1");
	PropDouble dStretchTo0(2, 0, "   " + T("Length") + " 1");
	PropDouble dStartRange1(3, 0, "Bereich von" + " 2");	
	PropDouble dEndRange1(4, 0, "   bis" + " 2");
	PropDouble dStretchTo1(5, 0, "   " + T("Length") + " 2");
	PropDouble dStartRange2(6, 0, "Bereich von" + " 3");	
	PropDouble dEndRange2(7, 0, "   bis" + " 3");
	PropDouble dStretchTo2(8, 0, "   " + T("Length") + " 3");	
	
// on insert
	if (_bOnInsert){
		showDialog();
		
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementRoof());
		ssEl.addAllowedClass(ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		_Element = ssEl.elementSet();
		if (_Element.length() < 1)
		{
			eraseInstance();
			return;
		}
	return;
	}// end on insert
	
// declare standards
	if (_Element.length() < 1)
	{
		reportNotice("\nerase");
		eraseInstance();
		return;
	}
	
	

	for (int e = 0; e < _Element.length(); e++)
	{
		Element el = _Element[e];
		CoordSys cs;
		Point3d ptOrg;
		
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();	
		_Pt0 = ptOrg;
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);
		
		int nArSide[] = {-1,1};
		int nSide = nArSide[sArLR.find(sSide)];
		
		// query zones
		for (int i = 0; i < 11; i++)
		{
			String sToken = sMultipleZone.token(i, ";")	;
			if (sToken != "")
			{
				sToken.trimLeft();
				sToken.trimRight();					
				int nZn = sToken.atoi();
				if (nZn == 0)
					continue;
				Sheet sh[0];
				sh = el.sheet(nZn);
				
				
				for (int s = 0; s < sh.length(); s++)
				{
					String sMat = sh[s].material();
					String sMultiMat = sMultipleMat;
					sMat.makeUpper();
					sMultiMat.makeUpper();
					int bDo = FALSE;
					if (sMultiMat== "")
						bDo = TRUE;
						
					else if (sMultiMat.find(sMat,0)>-1)
						bDo = TRUE;
					
					if (bDo)	
					{
						PlaneProfile pp = sh[s].profShape();
						double dX, dY;
						LineSeg ls = pp.extentInDir(vx);
						dX = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
						dY = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
						
						double dXTo;
						if (dX > dStartRange0 && dX <= dEndRange0)
							dXTo = dStretchTo0;
						else if (dX > dStartRange1 && dX <= dEndRange1)
							dXTo = dStretchTo1;							
						else if (dX > dStartRange2 && dX <= dEndRange2)
							dXTo = dStretchTo2;
						else
							continue;								
							
						PLine pl(vz);
						Point3d pt1, pt2;
						pt1 = ls.ptMid() - vy * 0.5 * dY;
						pt2 = pt1 + nSide * (vx * dXTo - 0.5 * vx * dX)+ vy * dY;
						pt1.vis(2);
						pt2.vis(2);
						pl.createRectangle(LineSeg(pt1, pt2), vx, vy);
						sh[s].joinRing(pl,_kAdd);
						pl.vis(i);
						pp.vis(i);	
						
						
					}
					
				}
			}
		}			
	}
	eraseInstance();
	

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
M"`'<`>@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*!-V"@84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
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
;4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``/_9
`


#End
