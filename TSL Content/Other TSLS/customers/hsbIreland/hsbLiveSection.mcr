#Version 7
#BeginDescription
Version 1.2    14.05.2005    th@hsbCAD.de
   - neue Option 'Hintergrund zeigen'
   - new option 'view background'
Version 1.1    12.05.2005    th@hsbCAD.de
   - hinterer Schnittbereich ausgeblendet
Version 1.0    11.05.2005    th@hsbCAD.de
   - erzeugt einen Vertikalschnitt Platten, Stäbe und Elemente
   - kann durch das TSL 'hsbLiveSection Dimensioning' automatisch
     bemaßt werden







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
// basics and props
	U(1,"mm");
	setExecutionLoops(2);
	PropDouble dSectionHeight(0,U(5000),T("Section Height"));
	PropDouble dSectionDepth(2,U(1000),T("Section Depth"));
	String sArNY[] = {T("No"), T("Yes")};
	String sArView[] = {T("Left"), T("Right")};
	PropString sView(3, sArView, T("View Direction"));
	PropString sShowSectionVolume(1, sArNY, T("Show Section Body"));
	PropString sViewNr(4, "A", T("View Number"));
	PropString sViewBack(5, sArNY, T("View Background"));
	PropDouble dScale(1,1,T("Scale"));	
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,145,T("Color"));
	
// on insert (wird nur ausgeführt wenn das TSL manuell ausgeführt wird und nicht als Subfunktion aufgerufen wird)
	if (_bOnInsert){
		showDialog();
		
	// get section line
		_PtG.append(getPoint(T("Select first point of section line")));
		Point3d ptLast = _PtG[0];
		while (_PtG.length() < 2) {
			PrPoint ssP2("\n" + T("Select first point of section line"),ptLast);
			if (ssP2.go()==_kOk) { // do the actual query
		      ptLast = ssP2.value(); // retrieve the selected point
		      _PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		  	}
	  		else  // no proper selection
	     		break; // out of infinite while
		}
	//get sset	
		PrEntity sset(T("Select Entities"), Entity());
  		if (sset.go()){
			Entity ents[0];
    		ents = sset.set();
			for (int i = 0; i < ents.length(); i++){
				if (ents[i].typeDxfName() == "HSB_EOTSL"){
					TslInst tsl;
					tsl = (TslInst)ents[i];
					if (tsl.scriptName() == "hsbRP_Analysis" || tsl.scriptName() == "hsbRP_EaveArea" || tsl.scriptName() == "hsbRP_Roofline"){
						reportMessage("\n" + "..." +T("deleting") + " " + tsl.scriptName());
						tsl.dbErase();
					}
				}
				else if (ents[i].bIsKindOf(Beam()) ||ents[i].bIsKindOf(Sheet())||ents[i].bIsKindOf(Element()))
					// store as entity in map
					_Entity.append(ents[i]);
			}
		}		

		_Pt0.setToAverage(_PtG);
		_PtG.append(getPoint(T("Select insertion point of section")));
		
		// view direction
		Vector3d vx, vy;
		vx = _PtG[1] - _PtG[0];
		vx.normalize();
		vy = _ZW.crossProduct(vx);	
		if (sView == sArView[1])
			vy = -vy;
		
		_PtG.append(_PtG[0] + vy * dSectionDepth);

		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(145);
	
// restrict depth
	if (dSectionDepth == 0) dSectionDepth.set(U(1000));

// reposition grips
	_PtG[1] = _PtG[1] - _ZW * _ZW.dotProduct(_PtG[1] - _PtG[0]);
	_PtG[3] = _PtG[3] - _ZW * _ZW.dotProduct(_PtG[3] - _PtG[0]);
	double dSectionLength = Vector3d(_PtG[1] - _PtG[0]).length();




	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	//dp.draw(scriptName(), _Pt0, _XW, _YW,0,0,_kDeviceX);
	
// section pline
	PLine pl0;
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[1]);
	Display dpPlan(1);
	//dpPlan.addViewDirection(vy);
	dpPlan.lineType("Strichpunkt");
	dpPlan.draw(pl0);	

// view direction
	Vector3d vx, vy, vz;
	vx = _PtG[1] - _PtG[0];
	vx.normalize();
	vy = _ZW.crossProduct(vx);	
	vz = _ZW;	
	
// set transformation
	CoordSys csTrans;
	Vector3d vxTrans, vyTrans, vzTrans;
	vxTrans = _XW;
	vyTrans = _YW;
	vzTrans = _ZW;
	csTrans.setToAlignCoordSys(_PtG[0], vx, vy, vz, _PtG[2], vxTrans , -vzTrans , vyTrans );	
	if (sView == sArView[1]){
		vy = -vy;
		csTrans.setToAlignCoordSys(_PtG[1], vx, vy, vz, _PtG[2], -vxTrans , -vzTrans , vyTrans );
	}
	
	
// sectiondepth changed by grip
	if (_kNameLastChangedProp == "_PtG3"){
		double dNewDepth = vy.dotProduct(_PtG[3] - _PtG[0]);
		if (dNewDepth < 0){
			vy = -vy;
			if (sView == sArView[0])
				sView.set(sArView[1]);
			else
				sView.set(sArView[0]);
			dNewDepth = -dNewDepth;
		}
		else if(dNewDepth == 0) // make sure there is always a depth
			dNewDepth = U(1000); 
		dSectionDepth.set(dNewDepth);
	}
	
// sectiondepth changed by value
	if (_kNameLastChangedProp == T("Section Depth")){
		double dNewDepth = dSectionDepth;
		if (dNewDepth < 0){
			if (sView == sArView[0])
				sView.set(sArView[1]);
			else
				sView.set(sArView[0]);
			vy = -vy;	
			dSectionDepth.set(-dNewDepth);
		}
		_PtG[3] = _PtG[0] + vy * dSectionDepth;		
	}	
			
	PLine plView;
	double dSymbol = dScale * U(300);
	plView.addVertex(_PtG[1] - (vx + vy) * dSymbol);
	plView.addVertex(_PtG[1]);
	plView.addVertex(_PtG[1] + (vx - vy) * dSymbol);	
	plView.addVertex(_PtG[1] - (vx + vy) * dSymbol);			
	plView.close();
	PlaneProfile ppView(plView);
	PLine plCirc;
	plCirc.createCircle(_PtG[1] - vy * dSymbol  , _ZW, dSymbol * 0.7 );	
	ppView.subtractProfile(PlaneProfile(plCirc));
	dpPlan.draw(plCirc);
	dpPlan.draw(ppView,_kDrawFilled);
	dpPlan.textHeight(dSymbol/2);
	dpPlan.draw(sViewNr, _PtG[1] - vy * dSymbol, vx, vy, 0,0);
	
	CoordSys csView;
	csView.setToTranslation(- vx * dSectionLength);
	ppView.transformBy(csView);
	plCirc.transformBy(csView);
	dpPlan.draw(ppView,_kDrawFilled);	
	dpPlan.draw(plCirc);	
	dpPlan.draw(sViewNr, _PtG[0] - vy * dSymbol, vx, vy, 0,0);		


 

//store in global arrays
	Point3d ptBmX[0], ptBmY[0], ptShX[0], ptShY[0],ptElX[0], ptElY[0];
	for (int i = 0; i < _Entity.length(); i++){
		Entity ent= _Entity[i]; 
		setDependencyOnEntity(ent);
		if (ent.bIsKindOf(Beam()))
			_Beam.append((Beam)ent);
		if (ent.bIsKindOf(Sheet()))
			_Sheet.append((Sheet)ent);	
		
	}

// do for selected elements
	for (int i = 0; i < _Element.length(); i++){
		Element el = _Element[i];
		if (_bOnElementConstructed){
			_Beam.append(el.beam());
			_Sheet.append(el.sheet());
		}
		PLine plOl = el.plOutlineWall();
		plOl.transformBy(vz * vz.dotProduct(_PtG[0] - el.coordSys().ptOrg()));
		plOl.vis(1);
		ptElX.append(plOl.intersectPoints(_PtG[0], vx));
		ptElY.append(el.plEnvelope().intersectPoints(_PtG[0], vz));
		Opening op[0];
		op = el.opening();
		for (int o = 0; o < op.length(); o++){	
			//ptElX.append(el.plOutlineWall().intersectPoints(_PtG[0], vx));
			ptElY.append(op[o].plShape().intersectPoints(_PtG[0], vz));			
		}
	}


//intersection of beams and sheets
	pl0.transformBy(csTrans);
	dp.draw(pl0);
	dp.draw(sViewNr + "-" + sViewNr, _PtG[2], _XW,_YW, 0, -3);
	
	Body bdSectionFace(_PtG[0], vx, vy, vz,dSectionLength , U(.1), dSectionHeight, 1,1,1);
	Body bdSectionBack(_PtG[0], vx, vy, vz,dSectionLength , dSectionDepth, dSectionHeight, 1,1,1);
	if (sShowSectionVolume == sArNY[1])
		dpPlan.draw(bdSectionBack);
		
	PlaneProfile ppBack;
	
	if (sViewBack == sArNY[1]){
		//unsected Beams
		for (int i = 0; i < _Beam.length(); i++){
			Body bd(_Beam[i].realBody());
				if (bd.intersectWith(bdSectionBack)){	
					bd.transformBy(csTrans);
					dp.draw(bd);
				}					
		}
		//unsected Sheets
		for (int i = 0; i < _Sheet.length(); i++){
			Body bd(_Sheet[i].realBody());
				if (bd.intersectWith(bdSectionBack)){	
					bd.transformBy(csTrans);
					dp.draw(bd);
				}				
		}
	}
			
	//sected Beams
	for (int i = 0; i < _Beam.length(); i++){
		Body bd(_Beam[i].realBody());
			if (bd.intersectWith(bdSectionFace)){
				
				dp.color(_Beam[i].color());
				//do not dim any sloped beams
				if (_ZW.crossProduct(_Beam[i].vecX()).isParallelTo(vx) ||
					 _Beam[i].vecX().isParallelTo(vz)){
					ptBmX.append(bd.extremeVertices(vx));
					ptBmY.append(bd.extremeVertices(vz));
				}				
				bd.transformBy(csTrans);			
				ppBack = bd.extractContactFaceInPlane(Plane(_PtG[2], _ZW), U(0.1));
				dp.draw(bd);
				dp.color(nColor);
			}			
	}
	//sected Sheets
	for (int i = 0; i < _Sheet.length(); i++){
		Body bd(_Sheet[i].realBody());
			if (bd.intersectWith(bdSectionFace)){
				
				dp.color(_Sheet[i].color());
				ptShX.append(bd.extremeVertices(vx));
				ptShY.append(bd.extremeVertices(vz));				
				bd.transformBy(csTrans);			
				ppBack = bd.extractContactFaceInPlane(Plane(_PtG[2], _ZW), U(0.1));
				dp.draw(ppBack);
				dp.color(nColor);
			}			
	}

// vis points
	Map mapPt;
	for (int i = 0; i < ptElX.length(); i++){
		ptElX[i].transformBy(csTrans);
		mapPt.setPoint3d("ptElX" + i,ptElX[i]);
	}
	for (int i = 0; i < ptElY.length(); i++){
		ptElY[i].transformBy(csTrans);
		mapPt.setPoint3d("ptElY" + i,ptElY[i]);		

	}
	for (int i = 0; i < ptBmX.length(); i++){
		ptBmX[i].transformBy(csTrans);
		mapPt.setPoint3d("ptBmX" + i,ptBmX[i]);				

	}
	for (int i = 0; i < ptBmY.length(); i++){
		ptBmY[i].transformBy(csTrans);
		mapPt.setPoint3d("ptBmY" + i,ptBmY[i]);			
	}
	for (int i = 0; i < ptShX.length(); i++){
		ptShX[i].transformBy(csTrans);
		mapPt.setPoint3d("ptShX" + i,ptShX[i]);				

	}
	for (int i = 0; i < ptShY.length(); i++){
		ptShY[i].transformBy(csTrans);
		mapPt.setPoint3d("ptShY" + i,ptShY[i]);			
	}	
	_Map = mapPt;
			
	vy.vis(_PtG[0],1);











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
M!0`4`%`!0`4`%`"-]T_2E+9C6XQC@]_P%3+<([#68;3P>GH:$F,5?NCZ4GN`
ML?\`JU^@K1;&;W'4P"@`H`:_5?K_`$-3+8J()U;Z_P!!1'8)#JHD*`"@`H`:
M_5?K_0U,MBH@GW?Q/\Z(["EN.JA!0`4`-?JOU_H:F6Q41&ZK]?Z&LR@3_6G\
M?Z5I'83W):8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`0]#2>P(:<@_=)_*A;B:$;<5(V'D>W^-4*PB?<7Z5DS06/_5K]!6BV,WN.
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
F%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``_]D4
`


#End
