#Version 7
#BeginDescription
Version 1.1   27.10.2006   th@hsbCAD.de
DE  erzeugt ein Element aus Platten und Stäben und stellt dieses optional in ein
      gewähltes Koordinatensystem
   - erfordert Lizenzrechte für hsbDachelemente oder hsbDeckenelemente
EN   creates an element from selected entities and aligns optional to selected UCS
   - requires licence for hsbRoof- or hsbFloor-elements
 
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
// Script			:  hsbCAD CreateFreeElement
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
M"`#F`8(#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`*.YF8L)-N3TR:!V'*TH/$@.??-*X6'>9
M<`=`?RHN@Y6+Y\X'W!^5%PLP-TRGYH\4Q"B[&>4('L:`'"ZC/]X?A0`HN8O[
MV/PH`=Y\?]\4`*)$)P'7\Z`'4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"-]T_2@"
MK&H,8R!06EH.V+_=%`[(3RU]/UH"R#9Z,P_&D%@VGL[?C0%A-K_WP?J*+"LQ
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
1`"@`H`*`"@`H`*`"@`H`_]D`
`

#End
