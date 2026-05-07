#Version 7
#BeginDescription
Version 1.4   06.04.2006   th@hsbCAD.de
   - bugfix
Version 1.3   05.04.2006   aj@hsb-cad.com
    - Giebelfunktion ergänzt
Version 1.2   27.03.2006   aj@hsb-cad.com
   - neue Option 'Öffungen markieren'
   - Markierungslinien am Elementrand werden vermieden
Version 1.1   22.03.2006   aj@hsb-cad.com
   - Markierungen sind einzelne Bearbeitungen
   - benötigt das TSL 'hsbMarkierlinie' in der Zeichnung
Version 1.0   21.03.2006   aj@hsb-cad.com
   - erzeugt Markierungslinien an Plattenstößen einer Zone


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// 1.4 erase master after execution
// 1.3 allowgable walls
//   - Add a property that allow to turn on/off the marking of the openings.
//   - Avoid the marker lines in the edge of the element. 
//Version 1.1
//   - uses satellite 'hsbMarkierlinie'
//Version 1.0   21.03.2006   aj@hsb-cad.com
//   - initial version


// basics and props
	U(1,"mm");

	String sArSelection[]= {T("Vertical"), T("Horizontal")};
	
	String strYesNo[]= {T("No"), T("Yes")};
	
	String sAlign[]={T("Left"),T("Right"),T("Center"),T("Left & Right")};
	PropString sAlignment(0,sAlign,T("Alignment"));


	int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	
	PropInt nZoneMarking (0,nArZone,T("Zone of Reference"),5); //De que zona voy a tener la marca
	PropInt nZoneOfMarking (1,nArZone,T("Zone of Marking"),6); //En que zona voy a marcar
	
	PropDouble dOffset (0, 0, T("Offset for Openings"));

	PropString sSelection (1, sArSelection, T("Vertical or Horizontal"));
	
	PropString sMarkOp (2, strYesNo, T("Mark Openings"));
	
	PropInt nToolingIndex(2, 1112, T("Tooling index"));
	PropInt nColor (3,171,T("Color"));
	

//_bOnInsert
	if(_bOnInsert)
	{
		showDialog();
			
		PrEntity ssE(T("\nSelect a set of elements"),Element());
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
	}//end be on insert
	
	//Find all the elements that are selected
		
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

		_Pt0=el.ptOrg();
		
		//OJO
		TslInst tsli[]=el.tslInst();
		for (int i=0; i<tsli.length(); i++)
		{
			if ( tsli[i].bIsKindOf(TslInst()) ) 
			{ //  TSL
				if (tsli[i].scriptName()=="hsbMarkerlinie" && tsli[i].handle() != _ThisInst.handle())
				{
					tsli[i].dbErase();
				} 
  			}// 
		}

		
	
	// collect sheets
	//Find the top point
		Point3d ptElemExtr[] = el.plEnvelope().vertexPoints(TRUE);
		Sheet shValid[]=el.sheet(nZoneMarking);
		Point3d ptEnds[0];
		PlaneProfile ppShEnds;
		for (int i = 0; i< shValid.length(); i++)
		{
			//ppShEnds=sh[i].profShape();
			ppShEnds=shValid[i].profShape();
			LineSeg ls=ppShEnds.extentInDir(vx);
			ptEnds.append(ls.ptStart());
			ptEnds.append(ls.ptEnd());
		}

	
	// find opening
		Opening op[0];
		op = el.opening();
		PlaneProfile ppOp[0];
		PLine plOp [0];
				
		for (int i = 0; i< op.length(); i++)
		{
			Opening opl= (Opening) op[i];
			if (opl.bIsValid())
			{
			//declare the plane profile that have the size of the open
			//first you declare the plane that have the same shape of the windows
				PlaneProfile pp= (opl.plShape());
				pp.shrink (-dOffset);
				ppOp.append(pp);
			}
		}
		
		for (int i = 0; i< ppOp.length(); i++)
			plOp.append(ppOp[i].allRings());



	//check all the sheets
		PlaneProfile ppSh;
		Point3d ptLine[0];
		PLine plSh [0];
		for (int i = 0; i<shValid.length(); i++)
		{
		//assign the plane profile for each sheet and get the points
			//ptLine.append(sh[i].plEnvelope().vertexPoints(TRUE));
			ppSh=shValid[i].profShape();
			LineSeg ls=ppSh.extentInDir(vx);
			
			if (sAlign.find(sAlignment)==0)//Left
				ptLine.append(ls.ptStart());
			if (sAlign.find(sAlignment)==1)//Right
				ptLine.append(ls.ptEnd());
			if (sAlign.find(sAlignment)==2)//Center
			{
				ptLine.append(ls.ptMid());
				ls.ptMid().vis(2);
			}
			if (sAlign.find(sAlignment)==3)//Left and Right
			{
				ptLine.append(ls.ptStart());
				ptLine.append(ls.ptEnd());
			}

			//plSh.append(ppSh.allRings());
		}
	
	//Organize the points Vertical and Horizontal
		Point3d ptProyH[0];
		Point3d ptProyV[0];
		
		Point3d ptSortH[0];
		Point3d ptSortV[0];
		
		ptSortH= Line(el.ptOrg(), vx).orderPoints(ptEnds);
		ptSortV= Line(el.ptOrg(), vy).orderPoints(ptEnds);
		Point3d ptEndH=Line(el.ptOrg(), vx).closestPointTo(ptSortH[ptSortH.length()-1]);
		Point3d ptEndV=Line(el.ptOrg(), vy).closestPointTo(ptSortV[ptSortV.length()-1]);
		
		ptEndH.vis(3);
		ptEndV.vis(3);

		int nSelection = sArSelection.find(sSelection);
		ptProyH = Line(el.ptOrg(),vx).projectPoints(ptLine);
		ptProyV = Line(el.ptOrg(),vy).projectPoints(ptLine);
	
	//Remove the duplicated points
		for (int i=0; i<ptProyH.length()-1; i++)
			for (int j=i+1; j<ptProyH.length(); j++)
				if ((ptProyH[i]-ptProyH[j]).length()<0.1)
				{
					ptProyH.removeAt(j);
					j--;
				}

		for (int i=0; i<ptProyV.length()-1; i++)
			for (int j=i+1; j<ptProyV.length(); j++)
				if ((ptProyV[i]-ptProyV[j]).length()<0.1)
				{
					ptProyV.removeAt(j);
					j--;
				}
	
	//Preparing for cloning tsl
		TslInst tsl;
		String sScriptName = "hsbMarkerlinie"; // name of the script for sawLines
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];		
		Entity lstEnts[1];
		lstEnts.setLength(0);
		lstEnts.append(el);
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
	
	//Parameters for clone tsl		
		lstPropInt.setLength(0);
		lstPropString.setLength(0);
		lstPropDouble.setLength(0);			

		lstPropInt.append (nZoneOfMarking);//Zone for cloned tsl
		lstPropInt.append (nToolingIndex);//Tooling index for cloned tsl	
		
		PLine plEnvel = el.plEnvelope();
		
		if (sArSelection.find(sSelection)==0)//Vertical
		{
			for (int i=0; i<ptProyH.length(); i++)
			{
				//ptEndH
				if ((ptProyH[i]-el.ptOrg()).length()>U(0.5) && (ptProyH[i]-ptEndH).length()>U(0.5))
				{
					Point3d ptIntersect[] = plEnvel.intersectPoints(Plane(ptProyH[i],vx));
					lstPoints.setLength (0);
					//Point3d pt = Line(ptProyH[i],vy).closestPointTo(ptEndV);
					if (ptIntersect.length()>1)
					{
						lstPoints.append (el.ptOrg());
						lstPoints.append (ptIntersect[0]);
						lstPoints.append (ptIntersect[1]);						
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
					}
				}
			}
		}
		else//Horizontal
		{
			for (int i=0; i<ptProyV.length(); i++)
			{
				if ((ptProyV[i]-el.ptOrg()).length()>U(0.5) && (ptProyV[i]-ptEndV).length()>U(0.5))
				{
					Point3d ptIntersect[] = plEnvel.intersectPoints(Plane(ptProyV[i],vy));
					lstPoints.setLength (0);

					//Point3d pt = Line(ptProyV[i],vx).closestPointTo(ptEndH);
					if (ptIntersect.length()>1)
					{
						lstPoints.append (el.ptOrg());
						lstPoints.append (ptIntersect[0]);
						lstPoints.append (ptIntersect[1]);						
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
					}
				}
			}
		}
		
		if (strYesNo.find(sMarkOp))
		{
		//Element mark of the opennings
			for (int i=0; i<plOp.length(); i++)
			{
				plOp[i].close();
				lstPoints.setLength (0);
				lstPoints.append (el.ptOrg());
	
				Point3d pt []= plOp[i].vertexPoints(FALSE);
				for (int i=0; i<pt.length(); i++)
					lstPoints.append(pt[i]);
	
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
			}
		}

	assignToElementGroup(el, TRUE, 0, 'E');
	}//End loop of elements
	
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
M"`%=`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0!!+<I'POS-0`
MY)@3AN#2N@29+3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`(ID,BX#$?2@"`0C`.<D42BWL9QJ<KU0A&.M8M-;G0FGJAR2,G3IZ4U)H'&
MY8217]CZ5HFF0TT/IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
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
?`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V0*`
`



#End
