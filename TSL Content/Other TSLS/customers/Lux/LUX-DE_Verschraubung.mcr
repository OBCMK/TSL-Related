#Version 8
#BeginDescription
/// Version 1.8   th@hsbCAD.de   29.03.2010
/// Verteilung bei ungleichen Elementkombinationen korrigiert



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Deckenelementverschraubung
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.8   th@hsbCAD.de   29.03.2010
/// Verteilung bei ungleichen Elementkombinationen korrigiert
/// Version 1.7   AL   27.01.2010
/// Vorgabe 'Abstand von Achse' auf -20 geä. (100 mm ab UK-DB)
/// Version 1.6   AL   27.01.2010
/// Vorgabe 'Abstand von Achse' auf -30 geä.
/// Version 1.5   th@hsbCAD.de   13.11.2009
/// Symboldarstellung in Elementansicht ergänzt
/// Version 1.4   th@hsbCAD.de   13.11.2009
/// neue Eigenschaft 'Abstand von Achse'
/// Version 1.3   th@hsbCAD.de   22.10.2009
/// umbenannt gemäß Deckennamens-Regel "LUX-DE_..."
/// Version 1.2   th@hsbCAD.de   22.10.2009
/// bugfix
/// Version 1.1   th@hsbCAD.de   13.03.2008
/// Version 1.0   th@hsbCAD.de   15.02.2008
///    - erzeugt eine Verschraubung an einem oder mehreren Balken
///    - 2 Einfügemechanismen stehen zur Verfügung
///         * manuell
///         * via TSL-Detail Definition
///    - wird über die TSL Definition eingefügt, so wird die Kontaktfläche berechnet
///      und daraus die Bohrungsverteilung ermittelt
///    - potentielle Bauteile müssen zur gleichen Etagengruppe zugeordnet sein !
/// 

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropDouble dDiameter(0,U(17), T("|Diameter|"));
	PropDouble dDepth(1,0,T("|Depth|"));	
	PropDouble dLengthSlotted(2,U(50),T("|Length slotted hole|"));
	PropDouble dHeightSlotted(3,U(17),T("|Height slotted hole|"));	
	PropDouble dAxisOffset(4,U(-20),T("|Offset from Axis|"));	


	PropInt nColor(0, 3, T("|Color|"));	
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show this prop only on manual insert
		PropDouble dDistribution (5,U(2000),T("|Max. spacing|"));
		
		showDialog();		
		
		PrEntity  ssB(T("|Select beam(s)|"),Beam());
		if (ssB.go())
			_Beam.append(ssB.beamSet());
		
		if (_Beam.length()<1)
		{
			eraseInstance();
			return;
		}
			
		Point3d ptLast;	
		_Pt0 = getPoint();
		
		_PtG.append(getPoint());
		
		Vector3d vx, vy,vz;
		vx = _Beam[0].vecX();
		vy = _Beam[0].vecY();
		vz = _Beam[0].vecZ();		
		_PtG[0] = _PtG[0] -vz* vz.dotProduct(_PtG[0]-_Pt0)-vy* vy.dotProduct(_PtG[0]-_Pt0);

	// Distribution
		double dL=abs(vx.dotProduct(_Pt0-_PtG[0]));
		int nQty;
		if (dDistribution <=0)
			nQty=1;
		else
			nQty = dL/dDistribution +1;
		double dDist=dL/nQty;

	// declare tsl props
		TslInst tslNew;
		double dProps[0];
		String sProps[0];
		int nProps[0];
		Entity ents[0];
		Vector3d vxTsl, vyTsl;
		vxTsl = _PtG[0]-_Pt0;	
		vxTsl .normalize();			
		vyTsl = _ZU;
		if (vxTsl.isParallelTo(vyTsl))
			vyTsl = _YU;	
					
		dProps.append(dDiameter);
		dProps.append(dDepth);
		dProps.append(dLengthSlotted);
		dProps.append(dHeightSlotted);
		dProps.append(dAxisOffset);
		nProps.append(nColor);


		for (int i = 0; i <= nQty; i++)
		{
			Point3d pts[0];
			pts.append( _Pt0 + vxTsl * i * dDist);
			tslNew.dbCreate(scriptName() , vxTsl,vyTsl,_Beam, ents, pts, 
				nProps, dProps, sProps); // create new instance	
		}
		
		eraseInstance();
		return;
		
	}	
//end on insert________________________________________________________________________________

// declare standards
	Vector3d  vx, vy, vz;

	vx = _XE;//
	
	vy = _YE;	
	vz = _ZE;	//reportNotice("\n_ZE= "+_ZE);


// get vectors from element edge if link exists
	if(_Map.hasInt("NumberDetailEdge"))
	{
		Element el = _Beam[0].element();
		ElementRoof elRoof = (ElementRoof)el;
		if (elRoof.bIsValid())
		{
			ElemRoofEdge edges[] = elRoof.elemRoofEdges();
			int n= _Map.getInt("NumberDetailEdge");
			if (n<edges.length())
			{
				vx = edges[n].vecDir();	
				vy = -el.vecZ();
				vz = vx.crossProduct(vy);
				
			}
		}	
		
	}

	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

// SPECIAL INSERT
// trigger the creation of single entities if the tsl has been created by detail(has map contents)
	String s1,s2;
	//_Map.setString("scriptName",scriptName());
	//return;
	s1 = _Map.getString("scriptName");	s1.makeUpper();
	s2 = scriptName();						s2.makeUpper();
	if ((_bOnDbCreated)  && s1== s2)// _bOnDebug ||
	{
		reportNotice("\n   "+scriptName() + " is executing in detail mode...");

		// get groups from _Beam
		Group grBm[] = _Beam[0].groups();
		
		// get floor group
		Group grFloor[0];
		for (int i = 0; i<grBm.length(); i++)
		{
			String sFloorName = grBm[i].namePart(1);
			if (sFloorName != "")
			{
				Group gr = Group(grBm[i].namePart(0) + "\\" + sFloorName);	
				if(grFloor.find(gr)<0)
					grFloor.append(gr);
			}	
			
		}
	
		// get all beams from floor group
		Beam bmFloor[0];
		for (int i = 0; i<grFloor.length(); i++)
		{
			Entity ents[0];
			ents = grFloor[i].collectEntities(true,Beam(),_kModelSpace);
			// append to array
			for (int b = 0; b<ents.length(); b++)
				if (bmFloor.find(ents[b])<0)
					bmFloor.append((Beam)ents[b]);	
		}
		
		// filter beams parallel
		bmFloor = _Beam[0].filterBeamsCenterDistanceYZRange(bmFloor, _Beam[0].dH(), U(1));
		bmFloor = vz.filterBeamsPerpendicularSort(bmFloor);				
	
		// detect contact face
		PlaneProfile pp(CoordSys(_Pt0,vx,vy,vz));//vx,-vz,vy));//vx,vy,vz);//
		PlaneProfile ppOther(CoordSys(_Pt0,vx,vy,vz));//vx,-vz,vy));
		pp = _Beam[0].realBody().extractContactFaceInPlane(Plane(_Pt0,vz),U(1000));//vz

		for (int i = 1; i<bmFloor.length(); i++)
		{
			if (ppOther.area()<U(1)*U(1))
				ppOther= bmFloor[i].realBody().extractContactFaceInPlane(Plane(_Pt0,vz),U(1000));	//vz	
			else
				ppOther.unionWith(bmFloor[i].realBody().extractContactFaceInPlane(Plane(_Pt0,vz),U(1000)));//vz
			//ppOther.vis(3);
		
		}
	
		pp.intersectWith(ppOther);
		pp.vis(6);

		double dDistribution =_Map.getDouble("propDouble4");		
		double dEdgeOffset = _Map.getDouble("propDouble5");
		double dMyAxisOffset = _Map.getDouble("propDouble6");	
	
		LineSeg ls = pp.extentInDir(vx);
		double dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd())) - 2*dEdgeOffset ;
	
		if (dL <=0)
		{
			reportNotice("\n" + scriptName() + ": " + T("|No contact face detected|"));		
			eraseInstance();
			return;					
		}	
		Point3d ptRef = Line(_Beam[0].ptCen(),vx).closestPointTo(ls.ptMid())  ;
		ptRef = ptRef - vx * 0.5*dL;
		ptRef.vis(5);

		// Distribution
		int nQty=1;
		if (dDistribution >0)
			nQty = dL/dDistribution +1;
		double dDist=dL/nQty;

		// declare tsl props
		TslInst tslNew;
		double dProps[0];
		String sProps[0];
		int nProps[0];
		Entity ents[0];
		Vector3d vxTsl, vyTsl;
		vxTsl = vx;			
		vyTsl = vy;//-vz;//vy
					
		dProps.append(dDiameter);
		dProps.append(dDepth);
		dProps.append(dLengthSlotted);
		dProps.append(dHeightSlotted);
		dProps.append(dMyAxisOffset);		
		nProps.append(nColor);

		for (int i = 0; i <= nQty; i++)
		{		
			Point3d pts[0];
			pts.append( ptRef + vxTsl * i * dDist);
			pts[0].vis(i);
			tslNew.dbCreate(scriptName() , vxTsl,vyTsl,bmFloor, ents, pts, 
				nProps, dProps, sProps); // create new instance	
		}
		
		eraseInstance();
		return;	
	}
// END SPECIAL INSERT


// order beams
	Beam bm[0];
	_Beam = vz.filterBeamsPerpendicularSort(_Beam);	
	
// relevant body and collect elements
	Body bd, bdInt;
	Element el[0];
	bdInt = Body(_Pt0-vz*U(1000),_Pt0+vz*U(1000),dDiameter/2);
	for (int i = 0; i < _Beam.length(); i++)
	{
		if (_Beam[i].envelopeBody().hasIntersection(bdInt))
		{
			bm.append(_Beam[i]);
			Element elThis = _Beam[i].element();
			if (elThis.bIsValid())
			{
				el.append(elThis );
				assignToElementGroup(elThis ,false,0,'E');	
				
			}
		}
		bd.addPart(_Beam[i].envelopeBody());	
	}
	Point3d ptExtr[] = bd.extremeVertices(vz);			
	bd.intersectWith(bdInt);
	//bd.vis(20);	
	
// refpoints
	Point3d ptRef[0];
	ptRef = bd.extremeVertices(vz);
	
	
	Line ln;
	if (vy.isParallelTo(_ZW))
		ln=Line (_Pt0+_ZW*dAxisOffset,vz);	
	else
		ln=Line (_Pt0+vy*dAxisOffset,vz);
	for (int i = 0; i < ptRef.length(); i++)
	{
		ptRef[i]=ln.closestPointTo(ptRef[i]);
		ptRef[i].vis(i);
	}	

// plines
	PLine plCirc(_ZW);
	plCirc.createCircle(_Pt0,_ZW,.5*dDiameter);
	plCirc.vis(1);


// Display
	Display dp(nColor), dpSecond(nColor);
	
// the tools
	if (ptRef.length()>0)
	{
	// the drill	
		if (bm.length()>0)	
		{
			// assigtn the drill grafic to the first element
			Element elThis;
			for (int e=0;e<el.length();e++)
				if (PlaneProfile(el[e].plEnvelope()).pointInProfile(ptRef[0])==_kPointInProfile)
				{
					dp.elemZone(el[e],0,'T');
//					el[e].plEnvelope().vis(4);
					elThis = el[e];
					break;
				}	
							
			Drill dr(ptRef[0],ptRef[0]+vz*bm[0].dD(vz), dDiameter/2 );
			dr.addMeToGenBeamsIntersect(bm);	
			
			PLine pl(vx);
			pl.addVertex(ptRef[0]);
			pl.addVertex(ptRef[0]+vz*bm[0].dD(vz));
			pl.addVertex(ptRef[0]+vz*.8*bm[0].dD(vz)+vy*.5*dDiameter);	
			pl.vis(3);		
			CoordSys csRot;
			csRot.setToRotation(45,vz,ptRef[0]);
			for(int i = 0; i < 8;i++)
			{
				dp.draw(pl);
				pl.transformBy(csRot);
			}

			if (elThis.bIsValid())
			{	
				Point3d pt = (elThis.plEnvelope().closestPointTo(ptRef[1])+ptRef[1])/2;		
				pl = PLine(elThis.vecZ());
				pl.createCircle(pt,elThis.vecZ(),dDiameter);
				dp.draw(pl);	
				dp.color(230);
				dp.draw(PlaneProfile(pl),_kDrawFilled);							
			}	
		}
	// the slotted hole	
		if (bm.length()>1)	
		{
			Element elThis;
			// assigtn the slotted grafic to the second element
			for (int e=0;e<el.length();e++)
				if (PlaneProfile(el[e].plEnvelope()).pointInProfile(ptRef[1])==_kPointInProfile)
				{
					dpSecond.elemZone(el[e],0,'T');
					el[e].plEnvelope().vis(4);
					elThis = el[e];
					break;
				}			
			
			BeamCut bc(ptRef[1],vx,vy,-vz,dLengthSlotted,dHeightSlotted,bm[bm.length()-1].dD(vz),0,0,1);
			bc.addMeToGenBeamsIntersect(bm);	
					
			PLine plSlotted(vz);
			plSlotted.addVertex(ptRef[1] + vx*.5*(dLengthSlotted-dHeightSlotted) -vy*.5*dHeightSlotted);
			plSlotted.addVertex(ptRef[1] + vx*.5*(dLengthSlotted-dHeightSlotted) +vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);//
			plSlotted.addVertex(ptRef[1] - vx*.5*(dLengthSlotted-dHeightSlotted) +vy*.5*dHeightSlotted);	
			plSlotted.addVertex(ptRef[1] - vx*.5*(dLengthSlotted-dHeightSlotted) -vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);	
			plSlotted.close();
			dpSecond.draw(plSlotted);	
			
			if (elThis.bIsValid())
			{
				CoordSys cs;
				Point3d pt = (elThis.plEnvelope().closestPointTo(ptRef[0])+ptRef[0])/2;
				cs.setToAlignCoordSys(ptRef[1],vx,vy,vz,pt,2*elThis.vecY(),2*-elThis.vecX(),2*elThis.vecZ());
				plSlotted.transformBy(cs);
				dpSecond.draw(plSlotted);
				dpSecond.color(155);
				dpSecond.draw(PlaneProfile(plSlotted),_kDrawFilled);
			}	
			
							
		}		
	}	
	
	




#End
#BeginThumbnail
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
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@#A?&_@A=55]2TV,+?`9DB'`F'_Q7\Z\D961BK*58'!!&"#7TK7"^-_!
M"ZJKZEIL86^`S)$.!,/_`(K^=?2Y3FUK4*[]'^C_`$9Q5Z'VHGD=*K,C!E8J
MP.00<$&AE9&*LI5@<$$8(-=3X/\`!\WB&Y%Q<!H].C;YWZ&0_P!U?ZGM7T=6
MK"C!SF[)')&+D[([WP3KNJ:[HQ6YA96B8)]L(&''L.[#\N_L>MCC2*,(@PH_
M'\3ZGWIEM;0VEM';V\:QPQKM1%&`!4M?!8NO&K4DZ<>6+>WZ_P!:+H>I3@XI
M7=V%%%%<AH%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!R>O
M>`]/UO58+[<8"6_TE4'^M&/T/09]*Z>VMH;2VCM[>-8X8UVHBC``J6BNFKBZ
MU6$:<Y74=B(TXQ;:6X4445S%A1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
J%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__9
`





#End
