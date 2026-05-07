#Version 7
#BeginDescription
Version 1.1   27.10.2006   th@hsbCAD.de
DE  erzeugt ein Element aus Platten und Stäben und stellt dieses optional in ein
      gewähltes Koordinatensystem
 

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
// // ########################################################################
// Script			:  BF-FreiesElementErzeugen
// Description	: creates an element from selected entities and aligns optional to selected UCS
// Author		: th@hsbCAD.de
// Date			: 27.10.2006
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
	
	PropString sGrHouse(0, "", T("House group"));	
	sGrHouse.setDescription(T("Determines the first level group (house level) of the new element."));
	PropString sGrFloor(1, "", T("Floor group"));
	sGrFloor.setDescription(T("Determines the second level group (floor level) of the new element."));
	PropString sGrElement(2, "", T("Element group"));	
	sGrElement.setDescription(T("Determines the third level group (element level) of the new element.") + " " +
		T("A group with this name may exist, but it may not be an element group."));
		
	PropDouble dFloorHeight(0, 0, T("Floor height"));
	dFloorHeight.setDescription(T("Determines the floor height of the element.") + 
		T("If the element will be aligned with Z-world the origin of the element will be projected on this floor level."));
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	
	
// on insert
	if (_bOnInsert){
		
		// preset group entries
		Group gr = _kCurrentGroup;
		if (gr.namePart(0)!="")
			sGrHouse.set(gr.namePart(0));
		if (gr.namePart(1)!="")
		{
			sGrFloor.set(gr.namePart(1));	
			dFloorHeight.set(gr.dFloorHeight());	
		}		
		if (gr.namePart(2)!="")
			sGrElement.set(gr.namePart(2));	
			
		showDialog();
		
		// invalid groupname given
		if (sGrHouse == "" || sGrFloor == "" || sGrElement== "")
		{
			reportNotice("\n*****************************************************************\n" + 
							scriptName() + ": " + T("Incorrect user input.") + "\n" + 
						 T("Please enter a valid group name or make a group current.") + "\n" + 
						"*****************************************************************");	
			eraseInstance();
			return;;	
		}
		
		// set the group
		gr.setName(sGrHouse + "\\" + sGrFloor + "\\" + sGrElement);
		if (gr.name() != _kCurrentGroup.name()){
			gr.dbCreate();
			gr.addEntity(_ThisInst);
		}
		
		if (gr.elementLinked().bIsValid())
		{
			reportNotice("\n*****************************************************************\n" + 
							scriptName() + ": " + T("Incorrect user input.") + "\n" + 
						 T("This group is already linked to an element.") + "\n" + 
						"*****************************************************************");		
			eraseInstance();
			return;
		}		
		//int nAlign = sArNY.find(sAlign);
		
		// get entities to align
		PrEntity ssE(T("Select a set of beams and sheets"), Entity());
		Entity ents[0];
  		if (ssE.go())
    		ents = ssE.set();
		for (int i = 0; i < ents.length(); i++)
		{
			if (ents[i].bIsKindOf(Beam()))
				_Beam.append((Beam)ents[i]);
			else if (ents[i].bIsKindOf(Sheet()))
				_Sheet.append((Sheet)ents[i]);
			else
				_Entity.append(ents[i]);				
		}

	// invalid
		if (_Beam.length() < 1)
		{
			eraseInstance();
			return;
		}	
		
	// get coordinate system of entities
		Point3d ptFrom[0];
		Vector3d vxFrom, vyFrom, vzFrom;
		PrPoint ssP("\n" + T("Select origin")); 
		if (ssP.go()==_kOk)
		   ptFrom.append(ssP.value()); // retrieve the selected point

	// invalid, needs at least origin
		if (ptFrom.length() < 1)
		{
			eraseInstance();
			return;
		}		

	// get point on x-Axis
		ssP = PrPoint("\n" + T("Select point on x-axis")  + " " + T("empty = current UCS"), ptFrom[0]);
		if (ssP.go()==_kOk) // do the actual query			
		   ptFrom.append(ssP.value()); // retrieve the selected point
		
	// get point on y-axis
		if (ptFrom.length() > 1)
		{
			ssP = PrPoint("\n" + T("Select point on y-axis") + " " + T("(empty = perpendicular plane on UCS)"),  ptFrom[0]);
			if (ssP.go()==_kOk) // do the actual query			
			   ptFrom.append(ssP.value()); // retrieve the selected point
			else
				ptFrom.append(ptFrom[0] + _YU * U(1000));
		}
	
	// store coordSys in map
		if (ptFrom.length() == 1)
		{				
			vxFrom = _XU;
			vyFrom = _YU;	
			vzFrom = _ZU;		
		}
		else if (ptFrom.length() == 2)	
		{		
			vxFrom = ptFrom[1] - ptFrom[0];
			vxFrom.normalize();
			vyFrom = _ZU.crossProduct(vxFrom);		
			vzFrom = _ZU;	
		}
		else
		{				
			vxFrom = ptFrom[1] - ptFrom[0];
			vxFrom.normalize();
			vyFrom = ptFrom[2] - ptFrom[0];
			vyFrom.normalize();	
			vzFrom= vxFrom.crossProduct(vyFrom);
		}
		
	// invalid user input
		if (!vxFrom.isPerpendicularTo(vyFrom) || !vyFrom.isPerpendicularTo(vzFrom) || !vxFrom.isPerpendicularTo(vzFrom))	
		{
			reportNotice("\n*****************************************************************\n" + 
							scriptName() + ": " + T("Incorrect user input.") + "\n" + 
						 T("The selected coordinate system is not valid.") + "\n" + 
						 T("hsbCAD has set the coordinate system to the current UCS.") + "\n" +
						"*****************************************************************");		
			vxFrom = _XU;
			vyFrom = _YU;	
			vzFrom = _ZU;				
		}		
		
	// invalid alignment of beam0
		if (!_Beam[0].vecX().isPerpendicularTo(vzFrom))
		{
			eraseInstance();
			return;
		}			
	
	// project reference origin to surface of beam0 = frame origin
		Point3d ptRef = _Beam[0].ptCen() + 0.5 * vzFrom * _Beam[0].dD(vzFrom);
		ptFrom[0] = ptFrom[0] - vzFrom * vzFrom.dotProduct(ptFrom[0] - ptRef);
	
		
	// set reference coordsys
		_Map.setPoint3d("ptFrom", ptFrom[0]);	
		_Map.setVector3d("vxFrom", vxFrom );
		_Map.setVector3d("vyFrom", vyFrom );								
		_Map.setVector3d("vzFrom", vzFrom );				
		
	// get coordinate system if alignment is selected
//		if (nAlign)
//		{
			Point3d ptTo[0];
			_Pt0 = getPoint(T("Select destination origin"));
			ssP = PrPoint("\n" + T("Select point on x-axis"), _Pt0);
			if (ssP.go()==_kOk) // do the actual query			
			   ptTo.append(ssP.value()); // retrieve the selected point
			
			// point on x-axis is given
			if (ptTo.length() > 0)
			{
				ssP = PrPoint("\n" + T("Select point on y-axis") + " " + T("(empty = perpendicular plane on UCS)"), _Pt0);
				if (ssP.go()==_kOk) // do the actual query			
				   ptTo.append(ssP.value()); // retrieve the selected point
				else
					ptTo.append(_Pt0 + _ZU * U(1000));
			}
			
			// store coordSys in map
			if (ptTo.length() == 2)
			{
				Vector3d vxTo, vyTo, vzTo;
				vxTo = ptTo[0] - _Pt0;
				vxTo.normalize();
				vyTo = ptTo[1] - _Pt0;
				vyTo.normalize();
				vzTo = vxTo.crossProduct(vyTo);
				
			// check vectors
				if (!vxTo.isPerpendicularTo(vyTo) || !vyTo.isPerpendicularTo(vzTo) || !vxTo.isPerpendicularTo(vzTo))	
				{
					reportNotice("\n*****************************************************************\n" + 
							scriptName() + ": " + T("Incorrect user input.") + "\n" + 
						 T("The selected destination coordinate system is not valid.") + "\n" + 
						 T("Please define a valid coordinate system.") + "\n" +
						"*****************************************************************");	
					eraseInstance();
					return;
				}				
				
			// set vectors to map
				_Map.setVector3d("vxTo", vxTo);
				_Map.setVector3d("vyTo", vyTo);								
				_Map.setVector3d("vzTo", vzTo);	
				
			// move _Pt0 to floorheight for wall elements
				if (vyTo.isParallelTo(_ZW))
					_Pt0.setZ(dFloorHeight);			
			}// end if (ptTo.length() == 2)
		// no transformation
			else
			{
			// set vectors to map
				_Map.setVector3d("vxTo", vxFrom);
				_Map.setVector3d("vyTo", vyFrom);								
				_Map.setVector3d("vzTo", vzFrom);	
				
			}		
		// invalid input, not enough points
		/*	else 
			{
				reportNotice("\n*****************************************************************\n" + 
							scriptName() + ": " + T("Incorrect user input.") + "\n" + 
						 T("The selected destination coordinate system is not valid.") + "\n" + 
						 T("Please define a valid coordinate system.") + "\n" +
						"*****************************************************************");	
				eraseInstance();
				return;	
			}	*/
//		}// end if align
		
	// do not align
/*		else
		{
			_Pt0 = ptFrom[0];
			_Map.setVector3d("vxTo", vxFrom);
			_Map.setVector3d("vyTo", vyFrom);								
			_Map.setVector3d("vzTo", vzFrom);	
		}*/
		
	// pick openings
		Point3d ptOp[0];
		while(1)
		{
			
			ssP = PrPoint("\n" + T("Select openings by clicking in the opening") + " " + T("(optional)"));	
    		if (ssP.go()==_kOk) 
	     		ptOp.append(ssP.value()); // retrieve the selected point
			else
				break;
		}
		if (ptOp.length() > 0)
			_Map.setPoint3dArray("ptOp", ptOp);
		return;		
	}
// end on insert___________________________________________________________________________


// declare standards
	CoordSys cs;
	Point3d ptOrg = _Pt0;
	Vector3d vx,vy,vz, vxFrom, vyFrom, vzFrom;
	Point3d ptFrom;
	
// get vectors from map
	if (_Map.hasPoint3d("ptFrom") && _Map.hasVector3d("vxFrom") && _Map.hasVector3d("vyFrom")&& _Map.hasVector3d("vzFrom"))
	{
		ptFrom = _Map.getPoint3d("ptFrom");
		vxFrom=  _Map.getVector3d("vxFrom");
		vyFrom=  _Map.getVector3d("vyFrom");
		vzFrom=  _Map.getVector3d("vzFrom");
		vxFrom.vis(ptFrom ,2);
		vyFrom.vis(ptFrom ,2);
		vzFrom.vis(ptFrom ,2);					
	}
	else
	{
		eraseInstance();
		return;	
	}	
		

//	int nAlign = sArNY.find(sAlign);//nAlign && 
	if (_Map.hasVector3d("vxTo") && _Map.hasVector3d("vyTo")&& _Map.hasVector3d("vzTo"))
	{
		vx =  _Map.getVector3d("vxTo");
		vy =  _Map.getVector3d("vyTo");
		vz =  _Map.getVector3d("vzTo");
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);					
	}	
			

// set transformation
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(ptFrom, vxFrom, vyFrom, vzFrom, _Pt0, vx, vy, vz);
	
// set the group
	Group gr;
	gr.setName(sGrHouse + "\\" + sGrFloor + "\\" + sGrElement);	

// transform all beams and sheets	 
	PlaneProfile pp;	
	for (int i = 0; i < _Beam.length(); i++)
	{
		_Beam[i].transformBy(csTrans);
		if (pp.area() < U(100))
			pp = _Beam[i].realBody().shadowProfile(Plane(_Pt0,vz));
		else
			pp.unionWith(_Beam[i].realBody().shadowProfile(Plane(_Pt0,vz)));
	}
	for (int i = 0; i < _Sheet.length(); i++)
		_Sheet[i].transformBy(csTrans);
	for (int i = 0; i < _Entity.length(); i++)
		_Entity[i].transformBy(csTrans);
	
// get opening points and transform
	Point3d ptOp[0];
	if (_Map.hasPoint3dArray("ptOp"))
	{
		ptOp = _Map.getPoint3dArray("ptOp");
		for (int i = 0; i < ptOp.length(); i++)
			ptOp[i].transformBy(csTrans);
	}	
	
//get element contour from beam pp
	PLine plShape(vz);
	PLine plOpeningShape[0];
	PLine plRings[] = pp.allRings();
	int nIsOp[] = pp.ringIsOpening();
	double dMaxArea;
	for (int i = 0; i < plRings.length(); i++)
	{
	// check greatest ring
		if (dMaxArea<plRings[i].area())
		{
			dMaxArea = plRings[i].area();
			plShape = plRings[i];	
		}
	// check for opening
		if (nIsOp[i])
		{
			for (int p = 0; p < ptOp.length(); p++)	
			{
				PlaneProfile ppOp(plRings[i]);
				if (ppOp.pointInProfile(ptOp[p]) != _kPointOutsideProfile)
				{
					plOpeningShape.append(plRings[i]);
					break;	
				}
				
			}// next p
		}// endif
	}// next i
	
// create the element
	ElementRoof el;
	el.dbCreate(gr,plShape); // define geometry, and create element group

// create openings
	for (int i = 0; i < plOpeningShape.length(); i++)
	{
		OpeningRoof op;
		op.dbCreate(gr,plOpeningShape[i]);
	}

// sheeting zone assignment
	// order sheets
	Sheet shTmp;
	for (int i = 0; i < _Sheet.length(); i++)
	{
		for (int j = 0; j < _Sheet.length()-1; j++)
		{
			double dDist1 = vz.dotProduct(_Sheet[j].ptCen() - _Pt0);
			double dDist2 = vz.dotProduct(_Sheet[j+1].ptCen() - _Pt0);			
			if (dDist1 > dDist2)
			{
				shTmp = 	_Sheet[j];
				_Sheet[j] = 	_Sheet[j+1];
				_Sheet[j+1] = shTmp;
			}
		}	
	}
	
	// determine side
	Sheet shIcon[0], shOppIcon[0];
	for (int i = 0; i < _Sheet.length(); i++)	
	{
		double dDist1 = vz.dotProduct(_Sheet[i].ptCen() - _Pt0);	
		if (dDist1 < 0)
			shOppIcon.append(_Sheet[i]);
		else
			shIcon.append(_Sheet[i]);
	}
	
// assign sheets to element
	double dOffset;
	int nZn;
	// opposite side
	for (int i = shOppIcon.length()-1; i > -1; i--)
	{
		double dDist = abs(vz.dotProduct(_Pt0 - shOppIcon[i].ptCen())) - U(0.1);
		if (dDist > dOffset)
		{
			dOffset = dDist;
			nZn--;
		}
		if (abs(nZn)<6)
			shOppIcon[i].assignToElementGroup(el, TRUE, nZn, 'Z');	
	}
	
	// icon side
	nZn = 0;
	dOffset =0;
	for (int i = 0; i < shIcon.length(); i++)
	{
		double dDist = abs(vz.dotProduct(_Pt0 - shIcon[i].ptCen())) - U(0.1);
		if (dDist > dOffset)
		{
			dOffset = dDist;
			nZn++;
		}
		if (abs(nZn)<6)
			shIcon[i].assignToElementGroup(el, TRUE, nZn, 'Z');	
	}
	
	
// assign entities to element
	for (int i = 0; i < _Beam.length(); i++)
		_Beam[i].assignToElementGroup(el, TRUE, 0, 'Z');
	for (int i = 0; i < _Entity.length(); i++)
		_Entity[i].assignToElementGroup(el, TRUE, 0, 'I');		
		
// terminate
	eraseInstance();
	return;
		
	
	
	
	
	
			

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
M"`#F`8(#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"2@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`:65>"P'U-`#3-&#C<*`$\^/'WOTH`3[2GHU`"&Y7L
MI/UH`:;EC]U1_.@!//E_N#\J!\K[!YDQZ<?A0-0D^@UI)<8+8_(4!RM;C26(
MP7S[9H"WFBU"VZ($GF@DDH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!*`(GN%4X'S']*`&&Y8_=4#Z\T`(99
M2>!C\*"N5]A#),.IQ^5`<C0W<_\`STQ_P*@.7S7WB$D\&3/XF@+>:$^7U/Y4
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
%`!0`_]D`
`

#End
