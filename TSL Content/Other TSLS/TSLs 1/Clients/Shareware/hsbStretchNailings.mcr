#Version 7
#BeginDescription
DE: streckt CNC Nagelreihen
   Hinweis: es werden nur Nagelreihen gestreckt, welche
   sich in ihrer Verlängerung mit der Strecke zwischen den
   beiden gewählten Punkten schneiden
EN: stretches CNC naillines
   Note: only nailing lines will be stretched
   which intersect in its extension with the
   linesegment between the selected points


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords naillines;element;nailing; stretch
#BeginContents
// // ########################################################################
// Script			:  hsbStretchCNC
// Description	:  stretches CNC naillines
// Author		: th@hsbCAD.de
// Date			: 31.01.2007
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

	
// on insert
	if (_bOnInsert){

		// selection of element		
		PrEntity ssEnt(T("|Select nailing lines|"), NailLine());
  		if (ssEnt.go())
    		_Entity = ssEnt.set();

		_Pt0 = getPoint("\n" + T("|Select point|"));
 		Point3d ptLast = _Pt0;
		while (_PtG.length()<1) {
			PrPoint ssP2("\nSelect next point",ptLast); 
			if (ssP2.go()==_kOk) 
			{ // do the actual query
				ptLast = ssP2.value(); // retrieve the selected point
	      	_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
	    	}
			else
				break;
		}
		
		int bErr = false;
		
		// loop all naillines
		for (int i = 0; i < _Entity.length(); i++)
		{
			NailLine nl;
			Entity ent;
			ent = _Entity[i];
			nl = (NailLine)ent;
			
			PLine pl = nl.line();
			//pl.vis(3);	
			
			
			// check vertices and allow only stretching for single segments
			Point3d pt[] = pl.vertexPoints(TRUE);
			if (pt.length() == 2)
			{
				CoordSys cs;
				cs = pl.coordSys();
				Point3d pt1 = _Pt0, pt2 = _PtG[0];
				pt1 = pt1 - cs.vecZ() * cs.vecZ().dotProduct(pt1-cs.ptOrg());
				pt2 = pt2 - cs.vecZ() * cs.vecZ().dotProduct(pt2-cs.ptOrg());	
				Plane pn(pt[0],cs.vecY());
				PLine plStretch(pt1,pt2);
				//plStretch.vis(2);
				Point3d ptNext[0];
				ptNext = plStretch.intersectPoints(pn);
				if (ptNext.length() > 0)
				{
					Point3d ptMid = (pt[0] + pt[1])/2;
					pt = Line(ptNext[0],ptMid - ptNext[0]).orderPoints(pt);
					pt[0] = ptNext[0];
					PLine plNew(cs.vecZ());
					plNew.addVertex(pt[0]);
					plNew.addVertex(pt[1]);
					nl.setLine(plNew);	
				}
				else
					bErr = true;
			}// valid nailline
			
			
			else
			{
				reportNotice("\n*****************************************************************\n" + 
				scriptName() + ": " + T("Incorrect selection.") + "\n" + 
				T("Only nailing lines with no more than 2 vertices are supported") + "\n" + 
				"*****************************************************************");
			}
		}// next entity
		
		if(bErr)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + "\n" + T("NOTE:") + "\n" + 
			T("Only nailing lines will be stretched which intersect in its") + "\n" + 
			T("extension with the linesegment between the selected points.") + "\n" + 
			"*****************************************************************");
		}
		eraseInstance();
		return;
	}// end on insert
	
		// loop all naillines
		for (int i = 0; i < _Entity.length(); i++)
		{
			NailLine nl;
			Entity ent;
			ent = _Entity[i];
			nl = (NailLine)ent;
			
			PLine pl = nl.line();
			//pl.vis(3);	
			
			// check vertices and allow only stretching for single segments
			Point3d pt[] = pl.vertexPoints(TRUE);
			if (pt.length() == 2)
			{
				CoordSys cs;
				cs = pl.coordSys();
				Point3d pt1 = _Pt0, pt2 = _PtG[0];
				pt1 = pt1 - cs.vecZ() * cs.vecZ().dotProduct(pt1-cs.ptOrg());
				pt2 = pt2 - cs.vecZ() * cs.vecZ().dotProduct(pt2-cs.ptOrg());	
				Plane pn(pt[0],cs.vecY());
				PLine plStretch(pt1,pt2);
				//plStretch.vis(2);
				Point3d ptNext[0];
				ptNext = plStretch.intersectPoints(pn);
				if (ptNext.length() > 0)
				{
					Point3d ptMid = (pt[0] + pt[1])/2;
					pt = Line(ptNext[0],ptMid - ptNext[0]).orderPoints(pt);
					pt[0] = ptNext[0];
					PLine plNew(cs.vecZ());
					plNew.addVertex(pt[0]);
					plNew.addVertex(pt[1]);
					nl.setLine(plNew);	
				}
				else
					reportNotice("\nErr:" + pt.length());
			}// valid nailline
		}// next entity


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
M"`$L`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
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
FM:FB>@8R@![=*=M`OJ-\L>_YTAAY:^]`7#RU]_SH`/+7WH"X_]E`
`



#End
