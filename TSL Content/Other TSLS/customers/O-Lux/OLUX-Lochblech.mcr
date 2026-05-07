#Version 7
#BeginDescription
Version 1.5   10.04.2006   th@hsbcad.de
   - bugFix Eigenschaften
   - Sichtbarkeit je Zone
Version 1.4   10.04.2006   th@hsbcad.de
   - Lochblech wird auf gewähltem Layer der Zone 0 gezeichnet
   - bugFix
Version 1.3   15.12.2005   hs@hsbcad.de
   -automatisch verschiebbare Plattenbearbeitungen am oberen Wandelement
Version 1.2   11.11.2005   hs@hsbcad.de
   -Berechnung des oberen Punktes des unteren Elements(ptElement1) verbessert
Version 1.1    05.08.2005   th@hsbCAD.de
   - CNC Bearbeitungen für Element 1 korrigiert
   - DXA Ausgabe auf ein Element beschränkt
   - Kompatibilität zu hsbBOM ergänzt
Version 1.0    03.08.2005   hs@hsbCAD.de
   -fügt ein Lochblech als Verbindung zwischen zwei übereinanderliegenden Elementen ein














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
U(1,"mm");

//props

	setExecutionLoops(2);
	
	PropDouble dLength (0, U(500), T("Length") + " " + T("Steel strap"));
	PropDouble dWidth (1, U(40), T("Width") + " " + T("Steel strap"));
	PropDouble dThickness (2, U(2), T("Thickness") + " " + T("Steel strap"));
	
	PropString sArt1 (0, "", T("Article"));
	PropString sMat1 (1, "Stahl, feuerverzinkt", T("Material"));
	PropString sNotes1 (2, "", T("Metalpart Notes"));
	
	PropDouble dDepth(3, U(4), T("Depth") + " " + T("Milling"));
	PropDouble dOffset(4, U(0), T("Z" + " " + T("Offset")));

	String sArTool[] = {T("Saw"), T("Mill")};
	PropString sTool(11,sArTool,T("Tool"));
	PropInt nToolindex(0,1,T("Toolindex"));
	
	PropDouble dWidth1(5, U(0), T("Width") + " " + T("Zone") + " 1/-1");
	PropDouble dHeight1(6, U(0), T("Height") + " " + T("Zone") + " 1/-1");
	PropDouble dDepth1(7, U(0), T("Depth") + " " + T("Zone") + " 1/-1");
	PropString sTool1(3,sArTool,T("Tool")  + " " + T("Zone") + " 1/-1");
	PropInt nToolindex1(0,1,T("Toolindex") + " " + T("Zone") + " 1/-1");

	PropDouble dWidth2(8, U(170), T("Width") + " " + T("Zone") + " 2/-2");
	PropDouble dHeight2(9, U(290), T("Height") + " " + T("Zone") + " 2/-2");
	PropDouble dDepth2(10, U(0), T("Depth") + " " + T("Zone") + " 2/-2");
	PropString sTool2(4,sArTool,T("Tool")  + " " + T("Zone") + " 2/-2");
	PropInt nToolindex2(1,1,T("Toolindex") + " " + T("Zone") + " 2/-2");

	PropDouble dWidth3(11, U(210), T("Width") + " " + T("Zone") + " 3/-3");
	PropDouble dHeight3(12, U(300), T("Height") + " " + T("Zone") + " 3/-3");
	PropDouble dDepth3(13, U(0), T("Depth") + " " + T("Zone") + " 3/-3");
	PropString sTool3(5,sArTool,T("Tool")  + " " + T("Zone") + " 3/-3");
	PropInt nToolindex3(2,1,T("Toolindex") + " " + T("Zone") + " 3/-3");

	PropDouble dWidth4(14, U(0), T("Width") + " " + T("Zone") + " 4/-4");
	PropDouble dHeight4(15, U(0), T("Height") + " " + T("Zone") + " 4/-4");
	PropDouble dDepth4(16, U(0), T("Depth") + " " + T("Zone") + " 4/-4");
	PropString sTool4(6,sArTool,T("Tool")  + " " + T("Zone") + " 4/-4");
	PropInt nToolindex4(3,1,T("Toolindex") + " " + T("Zone") + " 4/-4");

	PropDouble dWidth5(17, U(0), T("Width") + " " + T("Zone") + " 5/-5");
	PropDouble dHeight5(18, U(0), T("Height") + " " + T("Zone") + " 5/-5");
	PropDouble dDepth5(19, U(0), T("Depth") + " " + T("Zone") + " 5/-5");
	PropString sTool5(7,sArTool,T("Tool")  + " " + T("Zone") + " 5/-5");
	PropInt nToolindex5(4,1,T("Toolindex") + " " + T("Zone") + " 5/-5");

	double dAllWidth[] = {dWidth1, dWidth2, dWidth3, dWidth4, dWidth5};
	double dAllHeight[] = {dHeight1, dHeight2, dHeight3, dHeight4, dHeight5};
	double dAllDepth[] = {dDepth1, dDepth2, dDepth3, dDepth4, dDepth5};
	String sAllTool[] = {sTool1,sTool2,sTool3,sTool4,sTool5};
	int nAllToolindex[] = {nToolindex1, nToolindex2, nToolindex3, nToolindex4, nToolindex5};
	
	PropDouble dShrinkUp(22, U(10), T("Vergrößerung oben"));
	PropDouble dShrinkDown(23, U(10), T("Vergrößerung unten"));

	String sArLayer [] = { T("I-Layer"), T("J-Layer"), T("T-Layer"), T("Z-Layer")};
	PropString sLayer (8, sArLayer, T("Layer"));
	
	String sArNY [] = { T("No"), T("Yes") };
	PropString sNY (9, sArNY, T("Show description"),1);	
	PropDouble dxFlag (20, U(200), T("X-flag"));
	PropDouble dyFlag (21, U(300), T("Y-flag"));
	
	PropString sDimStyle(10,_DimStyles,T("Dimstyle"));
	PropInt nColor (5,171,T("Color"));
	
			
// bOnInsert
	if(_bOnInsert){
		
		_Element.append(getElement(T("Select lower element")));
		_Element.append(getElement(T("Select higher element")));
		
		_Pt0 = getPoint(T("Select insertion point"));
		
		showDialog();
		
		return;
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
// stop
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;	
	}
	
		
// declare standards
	Element el, el1;
	el = _Element[0];
	el1 = _Element[1];
	if (!el.bIsValid() || !el1.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	vy.vis(_Pt0,1);
	vx.vis(_Pt0,1);

// reposition to wall outline
	PLine plElement = el.plEnvelope();
	Point3d ptElement[] = plElement.vertexPoints(TRUE);
	Line lnElement (ptElement[0], vy);
	Point3d ptOrder[0];
	ptOrder = lnElement.orderPoints(ptElement);
	Point3d ptElement1 = ptOrder[ptElement.length()-1];
	ptElement1.vis(3);
	Vector3d vOffset = (ptElement1 - pt0).projectVector(Plane (_Pt0, vx));
	double dOffset1 = vOffset.length();
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0) - dOffset * vy + vOffset.length() * vy;
	Point3d ptX = el.plOutlineWall().closestPointTo(_Pt0) + (dOffset1) * vy; //point for insert bemacut for sheets of el
	Point3d ptZ = el1.plOutlineWall().closestPointTo(_Pt0);
	
	_Pt0.vis(0);
	ptX.vis(0);
	ptZ.vis(0);
	
// check icon side
	int nSide = 1; // assuming iconside
	if (cs.vecZ().dotProduct(_Pt0 - cs.ptOrg()) < 0) 
		nSide = -1;
	Vector3d vzE = nSide * vz;
	vzE.vis(_Pt0,2);
	
// get Grippoints
	if (_PtG.length() < 1)
		_PtG.append(_Pt0 + dxFlag * vx + dyFlag * vzE);
	
	dxFlag.setReadOnly(TRUE);
	dyFlag.setReadOnly(TRUE);
	
//Flag
	double dF;
	if(dxFlag == 0 && dyFlag == 0)
		dF = U(1);
	PLine pl1 (_Pt0, _PtG[0]);
	
// declare point projected to zone 0
	Point3d ptZn0;
	ptZn0 = _Pt0 - vzE * vzE.dotProduct(_Pt0 - pt0 );
	if (nSide == -1)
		ptZn0 = ptZn0 + vzE * el.zone(0).dH();
	ptZn0.vis(6);

// defining plines for el
	PLine plEl;
	plEl = el.plEnvelope();
	PlaneProfile ppEl (plEl);
	
	for (int i = 0; i < 6; i++){
		int nZn = nSide * (i+1);
		if (el.zone(nZn).dH() > 0 && dOffset > 0){
			Point3d ptPl[0];
			ptPl.append(ptX - vx * 0.5 * dWidth);
			ptPl.append(ptX - vx * 0.5 * dWidth + -1 * vy * dOffset);
			ptPl.append(ptX + vx * 0.5 * dWidth + -1 * vy * dOffset);
			ptPl.append(ptX + vx * 0.5 * dWidth);	

			PLine pl(vz);
			for (int j = 0; j < 4; j++){
				ptPl[j].vis(j);
				pl.addVertex(ptPl[j]);
			}
			pl.close();
			
			PlaneProfile pp (pl);
			pp.shrink(-dShrinkDown);
			pp.intersectWith(ppEl);
			PLine pl1[] = pp.allRings();
			
			pl1[0].vis(i);

			// no nail areas
			ElemNoNail elemNN(nZn,pl1[0]);
			el.addTool(elemNN);
		}
	}//next i

double dUp = dLength - ((ptZ - ptX).dotProduct(vy) + dOffset);

// defining plines for el1
	PLine plEl1;
	plEl1 = el1.plEnvelope();
	PlaneProfile ppEl1 (plEl1);
	
	for (int i = 0; i < 6; i++){
		int nZn = nSide * (i+1);
		if (el1.zone(nZn).dH() > 0 && dOffset > 0){
			Point3d ptPl[0];
			ptPl.append(ptZ - vx * 0.5 * dWidth);
			ptPl.append(ptZ - vx * 0.5 * dWidth + vy * dUp);
			ptPl.append(ptZ + vx * 0.5 * dWidth + vy * dUp);
			ptPl.append(ptZ + vx * 0.5 * dWidth);	

			PLine pl(vz);
			for (int j = 0; j < 4; j++){
				ptPl[j].vis(j);
				pl.addVertex(ptPl[j]);
	}
			pl.close();
			
			PlaneProfile pp (pl);
			pp.shrink (-dShrinkUp);
			pp.intersectWith(ppEl1);
			PLine pl1[] = pp.allRings();
			
			pl1[0].vis(i);

			// no nail areas
			ElemNoNail elemNN(nZn,pl1[0]);
			el1.addTool(elemNN);
			
			// sheet modification
			Sheet sh[0];
			sh = el1.sheet(nZn);

			// tool
			double dDistToOutline;
			BeamCut bc(ptZ, vz, vx, vy, U(1000), dWidth, dUp, 0, 0, 1);
			bc.addMeToGenBeamsIntersect(sh);

			// set depth of mill/saw
			double dCNCDepth = el1.zone(nZn).dH();

			// cnc type
			if (sTool == sArTool[0]){
				ElemSaw elemSaw0(nZn, pl1[0],dCNCDepth , nToolindex,_kRight, _kTurnWithCourse, _kNoOverShoot);
				el1.addTool(elemSaw0);
			}
			else{
				ElemMill elemMill0(nZn, pl1[0],dCNCDepth , nToolindex,_kRight, _kTurnWithCourse, _kNoOverShoot);
				el1.addTool(elemMill0);
			}
		}
	}//next i	

// beam	
	Beam bm[0], bm1[0];
	bm = el.beam();
	bm1 = el1.beam();
			
// tool
	BeamCut bc1(ptZn0, vzE, vx, vy, U(10000), dWidth, dLength, 1,0,1);
	bc1.transformBy(dDepth * -vzE);
	bc1.addMeToGenBeamsIntersect(bm);
	bc1.addMeToGenBeamsIntersect(bm1);
	

// body
	Body bd(ptZn0 + dDepth * -vzE,vzE,vx,vy,dThickness,dWidth,dLength, 1,0,1);		
	//bd.vis(0);
		
// show text
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	if (sLayer == T("I-Layer"))
		dp.elemZone(el, 0, 'I'); 
	if (sLayer == T("J-Layer"))
		dp.elemZone(el, 0, 'j');
	if (sLayer == T("T-Layer"))
		dp.elemZone(el, 0, 'T');
	if (sLayer == T("Z-Layer"))
		dp.elemZone(el, 0, 'Z');
	
	dp.addViewDirection(vy);
	int nChange = 1;
	if (sNY == T("Yes")){
		if ((_PtG[0] - _Pt0).dotProduct(vzE.crossProduct(vy)) > 0)  //vzE.crossProduct(vy)
			nChange = -1;
		
		int dYFlag = 2;	
		dp.draw (T("Lochblech"), _PtG[0], vx, vz, nChange, dYFlag, _kDeviceX); 
		dYFlag = -2;
		dp.draw (dLength + "x" + dWidth + "x" + dThickness, _PtG[0], vx, vz, nChange, dYFlag, _kDeviceX);
		
		if(dF != U(1))
			dp.draw(pl1);
	}
	
	Display dpBd(nColor);
	dpBd.addHideDirection(-vzE);
	if (sLayer == T("I-Layer"))
		dpBd.elemZone(el, 0, 'I'); 
	if (sLayer == T("J-Layer"))
		dpBd.elemZone(el, 0, 'j');
	if (sLayer == T("T-Layer"))
		dpBd.elemZone(el, 0, 'T');
	if (sLayer == T("Z-Layer"))
		dpBd.elemZone(el, 0, 'Z');	

	dpBd.draw(bd);
	
	// hardware
	Hardware( T("Lochblech"),  T("Lochblech") + ": " + dLength + "x" + dWidth + "x" + dThickness, sArt1, dLength, 0, 1, sMat1, sNotes1);

// assigning
	assignToElementGroup(el,FALSE,0,'E');
	assignToElementGroup(el1,FALSE,0,'E');

/*//on debug
	if (_bOnDebug){
		Display dpDebug(32);
		Beam bmDebug[0];
		bmDebug = el.beam();
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}
	if (_bOnDebug){
		Display dpDebug(32);
		Beam bmDebug[0];
		bmDebug = el1.beam();
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug[i].realBody());

		Sheet shDebug[0];
		shDebug = el1.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}*/
	
//export to dxa if linked to element
	if (el.bIsValid()){
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", T("Lochblech"));
		mapSub.setInt("Qty", 1);
		mapSub.setDouble("Width", dWidth );
		mapSub.setDouble("Length", dLength );
		mapSub.setDouble("Height", dThickness );				
		mapSub.setString("Mat", "");
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");	
		mapSub.setString("Type", T("Lochblech") + ": " + dLength + "x" + dWidth + "x" + dThickness );	
		mapSub.setInt("Iconside",nSide);					
		_Map.setMap("TSLBOM", mapSub);
		
		
		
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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0!',,Q,/;-)[#6Y3K,L0]*8#*8@H`*`"@`H`NV
MC9B(ST-4B63TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`(0""#T-`%`@@D'J*R-!*`&50@H`*`"@`H`LV9^=E]1FFA,MU1(
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
=%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``_]G+
`








#End
