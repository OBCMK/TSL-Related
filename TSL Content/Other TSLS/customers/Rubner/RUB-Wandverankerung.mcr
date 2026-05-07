#Version 8
#BeginDescription
/// Version 1.5   th@hsbCAD.de   15.01.2009
/// Darstellung auf Infolayer


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Wandbefestigung
/// </summary>

/// <insert Lang=de>
/// Dieses TSL kann über die Auswahl mehrerer Stützen eingefügt werden. Optional kann ein Deckenelement gewählt werden
/// um eine Deckenverschraubung zu generieren. Die Lage und Seite ist zu jeder Zeit über den Griff verschieblich
/// </insert>

/// <remark Lang=en>
/// Supports hsbBOM
/// </remark>

/// History
/// Version 1.5   th@hsbCAD.de   15.01.2009
/// Darstellung auf Infolayer
/// Version 1.4   th@hsbCAD.de   14.01.2010
/// bugfix Eingabe Ausblattung
/// Version 1.3   th@hsbCAD.de   11.01.2010
/// bugfix Ausblattung
/// Version 1.2   th@hsbCAD.de   11.01.2010
/// Ausblattung ergänzt
/// Version 1.1   th@hsbCAD.de   11.01.2010
/// Längenberechnung der Deckenbalkenschraube ergänzt
/// Version 1.0   th@hsbCAD.de   08.01.2010
/// initial

// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("No"), T("Yes") };
	
	PropDouble dGap(0,U(1),T("|Gap|"));
	PropDouble dMillInStud(1,0,T("|Housing Depth Main Plate|"));
	PropInt nColor(0,252,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
		
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		
		Beam beams[0];
		PrEntity ssB(T("|Select studs|"), Beam());
		if (ssB.go())
			beams= ssB.beamSet(); 
		// filter studs
		Beam bmStuds[0];
		bmStuds = _XW.filterBeamsPerpendicularSort(beams);




		Element el[0];
		PrEntity ssE(T("|Select one element or press <Enter> to select base point|"), ElementRoof());
		if (ssE.go())
			el = ssE.elementSet(); 
			
		if (el.length()>0 && bmStuds.length()<1)
		{	
			reportNotice("\n" + T("|Invalid connection|"));
			eraseInstance();
			return;
		}

		_Pt0 = getPoint(T("|Pick point on desired side|"));	
		
	// declare the tsl props of the tls
		TslInst tslNew;
		String sScriptNameDim = scriptName(); // name of the script
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[1];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];

		dArProps.append(dGap);
		dArProps.append(dMillInStud);		
		
		sArProps.append(sDimStyle);
		nArProps.append(nColor);
		ptAr[0] = _Pt0;
		if (el.length()>0)
		{
			entAr.append(el[0]);		
		}
								
		// create instances for each stud
		for (int i=0;i < bmStuds.length();i++)
		{
			bmAr[0] =bmStuds[i];	
			tslNew.dbCreate(sScriptNameDim , vUcsX,vUcsY,bmAr, entAr, ptAr, 
								nArProps, dArProps, sArProps); 
		}
		
		eraseInstance();
		return;		
	}// end on insert_______________________________________________________________________________________________

// standards
	if (_Beam.length()<0)
	{
		eraseInstance();
		return;
	}
	Element el;
	ElementRoof elRoof = (ElementRoof)el;
	if (_Element.length()>0 && _Element[0].bIsKindOf(ElementRoof()))
	{
		el = _Element[0];
		elRoof = (ElementRoof)el;
	}
	
	Beam bm = _Beam[0];	
// test beam for element
	Element elBm = bm.element();	
	
// vecs
	Vector3d vx,vy,vz;


// snap _Pt0
	Point3d ptBase;
	if (elBm.bIsValid())
	{
		if (el.bIsValid())
		{
			ptBase = 	el.ptOrg();
			assignToElementGroup(el,false,0,'I');
			assignToElementGroup(elBm,false,0,'I');
		}
		else
		{
			ptBase = _Pt0;
			assignToElementGroup(elBm,true,0,'I');
		}
			
		Vector3d vzBm = elBm.vecZ();
		double d = vzBm.dotProduct(_Pt0-bm.ptCen());
		Plane pnBase(ptBase,_ZW);
		if (d<0)
			vzBm*=-1;

		Point3d ptRef;
		ptRef = Line(bm.ptCen(),bm.vecX()).intersect(pnBase,0);
		if (_bOnDbCreated)
		{
			_Pt0 = ptRef + vzBm*(.5*bm.dD(vzBm)-dMillInStud);		
		}
		else
		{
			_Pt0 = Line(ptRef,elBm.vecX()).closestPointTo(_Pt0)+ vzBm*.5*bm.dD(vzBm)-vzBm*dMillInStud;//-vzBm*U(8)
		}
		ptRef.vis(1);
		

		vy = elBm.vecY();
		vz = vzBm;
		vx = vy.crossProduct(vz);		
	}
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	
// the compare key
	String compKey = scriptName();
	
// display
	Display dpMain(nColor),dpBase(nColor);
	
	if (elBm.bIsValid())
	{
		int nSide = 1;
		if(!vz.isCodirectionalTo(elBm.vecZ()))
			nSide*=-1;
		dpMain.elemZone(elBm,nSide,'I');
	}
	if (el.bIsValid())
	{
		compKey = "Floor"+compKey;
		dpBase.elemZone(el,1,'I');
	}
// main plate
	double dXMain = U(45);
	double dYMain = U(320);
	double dZMain = U(8);
	Body bdMain(_Pt0,vx,vy,vz,dXMain ,dYMain ,dZMain ,0,1,1);
	bdMain.transformBy(vy*U(20));

// base angle
	double dXBase = U(60);
	double dYBase = U(60);
	double dZBase = U(110);
	double dThicknessBase = U(10);	
	Body bdBase(_Pt0,vx,vy,vz,dXBase,dYBase,dThicknessBase,0,1,1);
	bdBase.addPart(Body(_Pt0,vx,vy,vz,dXBase,dThicknessBase,dZBase,0,1,1));

// transverse plate
	double dXTransverse = U(75);
	double dYTransverse = U(45);
	double dZTransverse = U(12);
	Body bdTransverse(_Pt0,vx,vy,vz,dXTransverse ,dYTransverse ,dZTransverse ,0,1,-1);
	bdTransverse.transformBy(vy*U(235));
	
// metalpart toolings
	Drill drMainBase(_Pt0,_Pt0+vz*(dZMain+dThicknessBase),U(12.5)/2);
	drMainBase.transformBy(vy*U(45));	
	bdMain.addTool(drMainBase);
	
	bdBase.addTool(Drill(_Pt0 +vz*U(60),_Pt0 +vz*U(60)+vy*dThicknessBase, U(12.5)/2));
	bdBase.addTool(drMainBase);
	bdBase.transformBy(vz*dZMain);
	
// draw	
	dpBase.draw(bdBase);
	dpMain.draw(bdMain);			
	dpMain.draw(bdTransverse);

// compareKey
	setCompareKey(compKey);


// OUTPUT	
	String sModel =  T("|Wall fixture|");
// excel output
	model(sModel);
	String sWidth,sLength;
	sWidth.formatUnit(dXMain/U(1,"mm"),2,0);
	sLength.formatUnit(dYMain/U(1,"mm"),2,0);
	dxaout("INFO",T("Width") +": " + sWidth +"x" +sLength);//Bezeichnung
	material(T("|Steel, zincated|"));	


// TslBom
	Map mapBOM;
	mapBOM.setString("Name", sModel );
	mapBOM.setInt("Qty", 1);
	mapBOM.setDouble("Width", dXMain/U(1,"mm"));
	mapBOM.setDouble("Length", dYMain/U(1,"mm"));				
	mapBOM.setString("Mat", T("|Steel, zincated|"));	
	_Map.setMap("TSLBOM", mapBOM);		
	
// Sub parts
	Map mapShop,mapParts,mapPart;
	// short connecting screw
	mapPart.setString("Name", T("|Screw|"));		
	mapPart.setInt("Qty", 1);
	mapPart.setDouble("Length", U(30)/U(1,"mm"));		
	mapPart.setDouble("Height", U(12)/U(1,"mm"));	
	mapPart.setString("Mat", T("|Steel, zincated|"));						
	mapParts.appendMap("part",mapPart);
	mapShop.setMap("parts",mapParts);
	Hardware( T("|Screw|"), T("|Screw|"), T("|Screw|") + "M12 x 30", U(30), U(12), 1,  T("|Steel, zincated|"), "");

	// srews in element
	mapPart.setString("Name", T("|Screw|"));		
	mapPart.setInt("Qty", 3);
	mapPart.setDouble("Length", U(60)/U(1,"mm"));		
	mapPart.setDouble("Height", U(6)/U(1,"mm"));	
	mapPart.setString("Mat", T("|Steel, zincated|"));					
	mapParts.appendMap("part",mapPart);
	mapShop.setMap("parts",mapParts);
	Hardware(  T("|Screw|"), T("|Screw|"), T("|Spax|") + "6 x 60", U(60), U(6), 3,  T("|Steel, zincated|"), "");
	// srews in floor element
	if (el.bIsValid())
	{
		// calculate the length of the screw by first zones,nut, plate and iterate steps
		double dScrewLength = abs(el.vecZ().dotProduct(el.zone(1).ptOrg()-el.zone(-1).ptOrg())) + el.zone(1).dH() + el.zone(-1).dH();
		dScrewLength+=U(20)+dThicknessBase ; // nut height, steel height
		// allow screw length in full 20mm steps
		int n = dScrewLength/U(20);	
		if (n*U(20)<dScrewLength)
			dScrewLength = (n+1)*U(20);
		String sScrewLengthMM;
		sScrewLengthMM.formatUnit(dScrewLength /U(1,"mm"),2,0);

		
		mapPart.setString("Name", T("|Screw|"));		
		mapPart.setInt("Qty", 3);
		mapPart.setDouble("Length", dScrewLength/U(1,"mm"));		
		mapPart.setDouble("Height", U(12)/U(1,"mm"));	
		mapPart.setString("Mat", T("|Steel, zincated|"));					
		mapParts.appendMap("part",mapPart);
		mapShop.setMap("parts",mapParts);
		Hardware(  T("|Screw|"), T("|Screw|"), T("|Screw|") + "12 x "+sScrewLengthMM, dScrewLength , U(12), 1,  T("|Steel, zincated|"), "");
	}
	else
	{
		mapPart.setString("Name", T("|Schlagdübel FAZ|"));		
		mapPart.setInt("Qty", 1);
		mapPart.setDouble("Length", U(50)/U(1,"mm"));		
		mapPart.setDouble("Height", U(12)/U(1,"mm"));	
		mapPart.setString("Mat", T("|Steel, zincated|"));					
		mapParts.appendMap("part",mapPart);
		mapShop.setMap("parts",mapParts);
		Hardware(  T("|Screw|"), T("|Screw|"), T("|Schlagdübel FAZ|") + "12 x 50", U(50), U(12), 1,  T("|Steel, zincated|"), "");
	}
	_Map.setMap("TslShop",mapShop);
	
// beam tooling
	BeamCut bcTransverse(_Pt0,vx,vy,vz,dXTransverse*2 ,dYTransverse +2*dGap ,dZTransverse+dMillInStud ,0,1,-1);	
	bcTransverse.transformBy(vy*(U(235)-dGap));	
	bcTransverse.transformBy(vz*dMillInStud);	
	
	BeamCut bcMain(_Pt0,vx,vy,vz,dXMain+2*dGap ,2*dYMain +2*dGap ,2*dZMain ,0,1,1);	
	bcMain.transformBy(vy*(U(20)-dGap-dYMain));	
	//bcMain.cuttingBody().vis(5);

// collect all beams of a potential element
	if (elBm.bIsValid())	
		_Beam.append(elBm.beam());
	
	for (int i=0;i < _Beam.length();i++)
		if(bdTransverse.hasIntersection(_Beam[i].envelopeBody()))
			_Beam[i].addTool(bcTransverse);

// housing
	if (dMillInStud>0)
	{
		House hs(_Pt0,vx,vy,-vz,dXMain+2*dGap ,dYMain +2*dGap ,2*dZMain ,0,1,-1);	
		hs.transformBy(vy*(U(20)-dGap));		
		hs.cuttingBody().vis(5);
		hs.setEndType(_kFemaleSide);
		hs.setRoundType(_kReliefSmall);
		hs.addMeToGenBeamsIntersect(_Beam);
	}



// element tooling
	if (elBm.bIsValid())
	{
		int nSide = 1;
		if(!vz.isCodirectionalTo(elBm.vecZ()))
			nSide*=-1;
		
		// no nails
		PLine plNN[0],pl;
		pl.createRectangle(bdMain.shadowProfile(Plane(_Pt0,vz)).extentInDir(vx),vx,vy);
		plNN.append(pl);
		pl.createRectangle(bdTransverse.shadowProfile(Plane(_Pt0,vz)).extentInDir(vx),vx,vy);
		plNN.append(pl);			
		// no nails
		for (int i=0;i<6;i++)
		{
			ElemZone elzo = elBm.zone((i+1)*nSide);
			if (elzo.dH()>0)
			for (int p=0;p<plNN.length();p++)	
			{
				ElemNoNail elNN((i+1)*nSide,plNN[p]);
				elBm.addTool(elNN);
			}	
		}
		
		// sheeting
		Sheet sh[] = elBm.sheet(), shTool[0];
		PlaneProfile ppSh;
		int nMillZoneIndex=1;
		for (int s=0;s<sh.length();s++)	
		{
			if (sh[s].envelopeBody().hasIntersection(bdMain) && shTool.find(sh[s])<0)	
			{
				sh[s].addTool(bcMain);
				shTool.append(sh[s]);
				if (ppSh.area()<pow(dEps,2))
					ppSh = sh[s].profShape();
				else
					ppSh.unionWith(sh[s].profShape());
				if (abs(sh[s].myZoneIndex())>	nMillZoneIndex)
					nMillZoneIndex=abs(sh[s].myZoneIndex());
			}
		}	
		
		// detect the contour to be milled
		PlaneProfile ppMain = bcMain.cuttingBody().shadowProfile(Plane(_Pt0,vz));
		ppMain.intersectWith(ppSh);
		ppMain.vis(1);
		
		PLine plRings[]=ppMain.allRings();
		int bIsOp[]=ppMain.ringIsOpening();
		
		int nToolingIndex=0;
		for (int r=0;r<plRings.length();r++)
		{
			if (!bIsOp[r])
			{
				PLine pl = plRings[r];
				// mill segment wise
				Point3d pt[] = 	plRings[r].vertexPoints(false);
				for (int p=0;p<pt.length()-1;p++)
				{
					Vector3d vxSeg = pt[p+1]-pt[p];
					vxSeg.normalize();
					Vector3d vySeg = vxSeg.crossProduct(elBm.vecZ());
					// test inside
					Point3d ptMid = (pt[p+1]+pt[p])/2;
					int nFlip=1;
					if (ppMain.pointInProfile(ptMid + vySeg*dEps) != _kPointInProfile)
						nFlip*=-1;
					vySeg*=nFlip;
					
					// mill only if not on edge of sheet
					Point3d ptNext = ppSh.closestPointTo(ptMid);
					if (Vector3d(ptNext-ptMid).length()>dEps)	
					{
						PLine plMill(pt[p],pt[p+1]);
						
						//vySeg.vis(ptMid,6);
						plMill.vis(44);
						ElemMill mill(nMillZoneIndex*nSide, plMill, elBm.zone(nMillZoneIndex*nSide).dH(), nToolingIndex, nFlip, _kTurnAgainstCourse, _kOverShoot);
						elBm.addTool(mill);
					}				
				}
			}	
		}// next ring
	}	
	
	
// floor tooling
	if(el.bIsValid())
	{
		
		Beam bmFloor[] = elRoof.beam();
		_Beam.append(bmFloor);
		Drill drFloor(_Pt0 +vz*U(60),_Pt0 +vz*U(60)+elRoof .vecZ()*elRoof .dReferenceHeight(), U(12)/2);
		drFloor.transformBy(vz*dZMain);
		for (int p=0;p<bmFloor.length();p++)
		{
			bmFloor[p].envelopeBody().vis(p);
			if(bmFloor[p].envelopeBody().hasIntersection(drFloor.cuttingBody()))
				bmFloor[p].addTool(drFloor);
		}
		drFloor.cuttingBody().vis(3);

		
	}	


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@#Q?X[_\A#PU_P!<KS^<%>3UZQ\=_P#D(>&O^N5Y_."O)Z\G
M&?Q3U,)_#*-M_JW_`.NLG_H9J:H;;F)B.C2.P/J"Q(-35G+=EQV04445(SJ_
MAC_R5#P__P!=9_\`TFEKZ=KYU^#5I!=?$9'F3<UK83W$)R1MDW1QYXZ_+(XP
M>.?4"OHJO4PJ_=H\[$/]XPHHHKH,`HHHH`****`"BBB@`HHHH`****`"BBB@
M#Y_^-'_)0X?^P5!_Z-GKS^O0/C1_R4.'_L%0?^C9Z\_KQ\5_&?\`70]7#?PD
M4++_`(\;?_KDO\JGJ"R_X\;?_KDO\JGJ9?$QQ^%!1114E'HGP2_Y*'/_`-@J
M;_T;!7T)7SW\$O\`DH<__8*F_P#1L%?0E>KAOX2/-Q'\1A1116YB%?/_`,:/
M^2AP_P#8*@_]&SU]`5\__&C_`)*'#_V"H/\`T;/7/BOX+_KJ;X;^*CS^J%E_
MQXV__7)?Y5?JA9?\>-O_`-<E_E7EQ^%GI2^)$]%%%`C[(HHHKW#QPHHHH`**
M**`"BBB@#P[XXWL<WB/1K!5<2VMI+,Y(&TK*ZA<>X\A\_4=><>85Z!\:/^2A
MP_\`8*@_]&SUY_7D8M_O6>KA5^Z10LO^/&W_`.N2_P`JGJ"R_P"/&W_ZY+_*
MIZB7Q,<?A04445)1Z)\$O^2AS_\`8*F_]&P5]"5\]_!+_DH<_P#V"IO_`$;!
M7T)7JX;^$CS<1_$84445N8A1110`4444`%%%%`!1110`4444`%%%%`'S_P#&
MC_DH</\`V"H/_1L]>?UZ!\:/^2AP_P#8*@_]&SUY_7CXK^,_ZZ'JX;^$BA9?
M\>-O_P!<E_E4]067_'C;_P#7)?Y5/4R^)CC\*"BBBI*/1/@E_P`E#G_[!4W_
M`*-@KZ$KY[^"7_)0Y_\`L%3?^C8*^A*]7#?PD>;B/XC"BBBMS$*^?_C1_P`E
M#A_[!4'_`*-GKZ`KY_\`C1_R4.'_`+!4'_HV>N?%?P7_`%U-\-_%1Y_5"R_X
M\;?_`*Y+_*K]4++_`(\;?_KDO\J\N/PL]*7Q(GHHHH$?9%%%%>X>.%%%%`!1
M110`4444`?/_`,:/^2AP_P#8*@_]&SUY_7H'QH_Y*'#_`-@J#_T;/7G]>/BO
MXS_KH>KAOX2*%E_QXV__`%R7^53U!9?\>-O_`-<E_E4]3+XF./PH****DH]$
M^"7_`"4.?_L%3?\`HV"OH2OGOX)?\E#G_P"P5-_Z-@KZ$KU<-_"1YN(_B,**
M**W,0HHHH`****`"BBB@`HHHH`****`"BBB@#Y_^-'_)0X?^P5!_Z-GKSR60
M0PO*P)5%+''7`KKOB=-)+\3-<$DCN(F@CC#,3L3R(VVCT&YF./5B>YKC+_\`
MY!]S_P!<F_D:\>O[U=GJT-**([>,Q6T4;8)1`IQ["I***AN[N6E;0****0'K
MOP$_X_O$O_7*S_G/7M=>*?`3_C^\2_\`7*S_`)SU[77KT/X:/,K?Q&%%%%:F
M05\Y_%F_^W?$B^C\O9]AMX+3.[._Y3-N]O\`78QS]W.><#Z,KYG^)7_)3O$/
M_76#_P!)H:Y<6_W3.C"K]XCE9'6*-I'.%4%B?0"JEJC1VD*.,,J*"/?%2W__
M`"#[G_KDW\C17FQ^$]&7Q!1110(^R****]P\<****`"BBB@`HHHH`^?_`(T?
M\E#A_P"P5!_Z-GKS^O0/C1_R4.'_`+!4'_HV>O/9'6*-I'.%4%B?0"O'Q7\9
M_P!=#U<-_"12LO\`CQM_^N2_RJ>HK5&CM(4<8944$>^*EJ9;LJ.R"BBBI&>B
M?!+_`)*'/_V"IO\`T;!7T)7B/P%AB;5?$,S1H98X+9$<J-RJS2E@#V!*)GUV
MCT%>W5ZV'5J:/,KN]1A1116QD%%%%`!1110`4444`%%%%`!1110`4444`?,_
MQ*_Y*=XA_P"NL'_I-#7'W_\`R#[G_KDW\C78?$K_`)*=XA_ZZP?^DT-<??\`
M_(/N?^N3?R->/5_COU/5I?P5Z!1116984444`>N_`3_C^\2_]<K/^<]>UUXI
M\!/^/[Q+_P!<K/\`G/7M=>O0_AH\RM_$84445J9!7S/\2O\`DIWB'_KK!_Z3
M0U],5\S_`!*_Y*=XA_ZZP?\`I-#7+C/X1TX3^(<??_\`(/N?^N3?R-%%_P#\
M@^Y_ZY-_(T5YJ^$[Y?$%%%%`'V11117N'CA1110`4444`%%%%`'S;\4;J:Z^
M)>KI,^Y;406\(P!MC\I9,<=?FD<Y///H!7$W_P#R#[G_`*Y-_(UV'Q*_Y*=X
MA_ZZP?\`I-#7'W__`"#[G_KDW\C7CU?X[]3U:7\%>@4445F6%%%%`'KOP$_X
M_O$O_7*S_G/7M=>*?`3_`(_O$O\`URL_YSU[77KT/X:/,K?Q&%%%%:F04444
M`%%%%`!1110`4444`%%%%`!1110!\S_$K_DIWB'_`*ZP?^DT-<??_P#(/N?^
MN3?R-=A\2O\`DIWB'_KK!_Z30UQ]_P#\@^Y_ZY-_(UX]7^._4]6E_!7H%%%%
M9EA1110!Z[\!/^/[Q+_URL_YSU[77B_P$AE$_B.X,;^2PM8UDVG:77S2R@],
M@.I([!AZBO:*]>A_#1Y=;^(PHHHK4S"OF?XE?\E.\0_]=8/_`$FAKZ8KYD^(
MLT<_Q)\020R))'Y\:;D8$;E@C5AD=PRLI]"".U<N,_A'3A/XAR5__P`@^Y_Z
MY-_(T47_`/R#[G_KDW\C17FKX3OE\04444`?9%%%%>X>.%%%%`!1110`4444
M`?,_Q*_Y*=XA_P"NL'_I-#7'W_\`R#[G_KDW\C78?$K_`)*=XA_ZZP?^DT-<
M??\`_(/N?^N3?R->/5_COU/5I?P5Z!1116984444`>N_`3_C^\2_]<K/^<]>
MUUXI\!/^/[Q+_P!<K/\`G/7M=>O0_AH\RM_$84445J9!1110`4444`%%%%`!
M1110`4444`%%%%`'S)\19HY_B3X@DAD22/SXTW(P(W+!&K#([AE93Z$$=JY*
M^/\`H4B_\],1Y]-QVY_6MCQ!_P`C7KW_`&%;S_T>]8U]_P`>P_ZZQ_\`H:UX
MTW>L_4]:"M17H+1114%!1110![M\"/\`D4=6_P"PJW_HB&O4J\M^!'_(HZM_
MV%6_]$0UZE7LTO@CZ'E5/C?J%%%%60%?)_B#_D:]>_["MY_Z/>OK"OD_Q!_R
M->O?]A6\_P#1[UQXW^&O4Z\'\;]#'O\`_D'W`[F-E`]21@#\Z*2^_P"/8?\`
M76/_`-#6EKSU\)VR^(****`/LBBBBO</'"BBB@`HHHH`****`/F?XE?\E.\0
M_P#76#_TFAKC[_\`Y!]S_P!<F_D:[#XE?\E.\0_]=8/_`$FAKC[X_P"@RKW=
M?+'U;Y1^IKQZO\=^IZM+^"O0****S+%1&D=412S,<!0,DGTIT49EO&M`\2W"
MYS')*J,,=1AB.?:K6FQ)+*Z.,J_EQ,,]5DECC<?BCL/QR.:K-<J5"K:6NP$D
M"6(3X)ZX,NXCH.`<<=*UHTI5N;EZ6_$YJV(]G)1.W^%GC71O!U[K;:S)+`+I
M+=8B8\;BAEW8SC/WUZ>M>L>"/B-:>-9)4CTZZL649C,^-LH'7:PX;OT)Z'IQ
MGYQCU"ZA7;;RFV0G)2V`A4GU(3`S[^PKL_@]-)/\40\SM)(;-LN[$L>&')/T
MKN5.I"RO:UO/Y;+\SAE4YGS6/I"BBBND04444`%%%%`!1110`4444`%%%%`!
M1110!\G^(/\`D:]>_P"PK>?^CWK&OO\`CV'_`%UC_P#0UK9\0?\`(UZ]_P!A
M6\_]'O6!?I)+<01I*4&UGQC()5D(R*\:2_?/U9ZR=J*]$3T5!Y,S<M=.#Z(J
M@?J"?UH^RH>2\Q/<^:PS^`.*5EW'=]B>H/MEKVN(F/8*P)/T`ZTBV-HJA1;1
M8`QR@-6*/=%[Q[W\#;:X@\&7TL]M/"ESJ!G@,T3)YL9@APZY`RIP<$<'%>FU
MS_@3_DGGAK_L%6O_`**6N@KV8KE22/*D[NX4444Q!7R?X@_Y&O7O^PK>?^CW
MKZPKY/\`$'_(UZ]_V%;S_P!'O7'C?X:]3KP?QOT,:^_X]A_UUC_]#6EI+[_C
MV'_76/\`]#6EK@7P_P!>1VOX@HHHI`?9%%%%>X>.%%%%`!1110`4444`?)_B
M#_D:]>_["MY_Z/>L:^_X]A_UUC_]#6MGQ!_R->O?]A6\_P#1[UC7W_'L/^NL
M?_H:UXLOXS]?U/7C_"7I^@M%%%2,T-)_X^#_`-=;;_TIAK+K7T,Q?;PDK*"[
M1;`6P6831M@>I^4G\#617=ES<?:-=U^3/-Q:3J*_;_(*[GX,@_\`"S5/&#9L
M.O\`O5PU=!X2\5:EX/;4M4TN*VEFD,-JRSQF0`8D<G`=,?P]_7CH:[JJ2C?S
M7YK^OZUYD[NQ]645GZ%J?]M^'M,U;R?)^W6D5SY6[=LWH&VYP,XSC.!6A06%
M%%%`!1110`4444`%%%%`!1110`4444`?)_B#_D:]>_["MY_Z/>L2?_C^@_ZY
M2?S2MOQ!_P`C7KW_`&%;S_T>]8=TRQWEL\C*D95T+NP`!.",_P#?)KQI?Q9?
M,]:/\*/R)**KI<`LPD95&#M>..20$_\`?(!'N#2K(Q5Q(MPP.-CQ1HGZ,Q_4
M"EROJ',NA/15=5FV.CH'W8PS3GY?<;47/YT"&3RC$PMG0G/SQ,Y!]068T<JZ
ML+]CZP\"?\D\\-?]@JU_]%+705YK\$+^]O/!%S!=W4EPME?-;6YDQE(A%&P0
M8`X!=L>@P!P`!Z57LQ?,DSRFK.P4444Q!7R?X@_Y&O7O^PK>?^CWKZPKX]2Z
MFOU-]<OYES=$W$SX`W2.=S'`X&22<#BN+'/W$O,Z\&O?;\B"^_X]A_UUC_\`
M0UI:2^_X]A_UUC_]#6EKA7P_UY':_B"BBBD!]D4445[AXX4444`%%%%`!111
M0!\G^(/^1KU[_L*WG_H]ZY[44FDN+=(G``!=E/1MK(<>WUKH?$'_`"->O?\`
M85O/_1[UAR'=J!!_Y9Q#'_`B<_\`H(_6O';M6D_-GK)7I17H,Q=-SOA3_9V%
ML?CD?RJO=_:81"R7$AWRJKX1<`'TXX_$FK]4[W?OBQNV9&?3/F)C^OZU='WJ
MB3,ZWNP;1=TZP53!<`R2RVURLJ/),W5(Y9`".F/D^O&.,DB*M'3MP@D^[MWL
M""#G/V:XP0<_7MWJNUMC3(KL!SNF>-C_``C`4C\3EORKU(U(4JLXV6Z7X>>A
MX]I5+-OH5JGMMW]E:AD8'VN''&,CRW_.H*FM23I>H@DD"\A`]OW;UK5<HPN_
M+_TI"LI-)?UH?0OP?CMHO![BU1DC:2!V#!QEVM+=G(W\X+%B#T(((XQ7H-<-
M\*?^127_`*YV7_IOM:[FE4=Y7-(*T;!1114%A1110`4444`%%%%`!1110`44
M44`?(U_>QZIJNH:E`KK#>W<]U&K@!@DDC.H.,C.&&>3S6=>?ZRU_ZZG_`-`:
MG6'_`"#[;_KDO\A3;S_66O\`UU/_`*`U>(W>HWZGL6M32]!U%%%(`HHHH`]V
M^!'_`"*.K?\`85;_`-$0UZE7EOP(_P"11U;_`+"K?^B(:]2KV:7P1]#RJGQO
MU"BBBK("OC>P_P"0?;?]<E_D*^P+Z_L],LY+R_NX+2UCQOFGD$:+D@#+'@9)
M`_&OC^P_Y!]M_P!<E_D*X<=\*.S!_$Q+[_CV'_76/_T-:6FWG^LM?^NI_P#0
M&IU<2^%'8_B84444@/LBBBBO</'"BBB@`HHHH`****`/D_Q!_P`C7KW_`&%;
MS_T>]8A25M3*)'DR0@J20`-I.<]_XE['K6KJEU#?ZYJM];/YEM=7]Q<0O@C=
M&\K,IP>1D$'!YK)OT20VR.JLIEY##(^XU>-)_O9?,]:*_=Q^0F\!WCEO+"%E
MX_UV\@YZ$?+[]ZJW4C>4"LKSX928UM'0G#`YR<^G3CK5Y5"J%4``#``[4M.$
M^27,A3AS*S+>ASDWZP7,$:6QE),DLX4-^YF7!QR`=_7M]2!5R*[N)+2REFGE
M$0N)%E91D)%^ZR-N,;>?NXQVQ4>FQ;[.X;./+8MTZ_Z/./ZU)=QQC08T2[N'
MBC;S8]\8"L7XVXW'!&R3MCKZC/2ZE*K6YVM6[?@_57U7K:[ZGDSIRIMP3V7]
M=C-L;1[R[6-8995'S2+$,ML'7'OZ>^*[SX8:`EWKVO:=+ING:AM\M@-3AW)&
M"HQ((R#N8!A\I*GDC<M<AH<`%[;3R7!A1IT1%523*P93M]`!E3D^V`:];^!E
MM8I9:U/;2":0S(K.T`C=/E^X3DY'`/7O[5O.NY57![.W1[WOOMTMZ^A*I[-'
MHGA_1I-&@NDDEMG,\RR*EK;>1%$JQ1Q*BIN;``C'?O6O1172VV[LI*VB"BBB
MD,****`"BBB@`HHHH`**R]2\2Z#HUPMOJFMZ;8SL@=8[JZ2)BN2,@,0<9!&?
M8UB7?Q0\'65RT$FL&1E`.^VM9IXR"`1AXT*MP>Q/I2;2W&DWL=?17G$OQGT&
M.[>%=+UB6-7*"=(X=C#.-P!D#8/7D`^W:LM_C9*+R18_#B-:AV"2-?D.R]B4
M\H@$\9&XX]36+Q-);R1JL/5?V6>)6'_(/MO^N2_R%-N^9K91]X.7(]@I&?S8
M?G4L"^4GV=E"M%\NW_9Z`CV('OW'4&H9_P#C^@_ZY2?S2O*6LW\STGI!?(?1
M110`4444`>B>`_B9+X8\-0Z;%X=MYU$\S2W/VTQO*3(W)7RCDA0JC+=%'3H-
M-_C#XF-Y(T=MI"VI=BD;02%U7L"_F`$CC)VC/H*\STK_`(\!_P!=9?\`T-JN
MTZF+JIN*=D@AA:32DUJSHF\?>,)(989O$5S)'*A0@0PQL`>,JR(K*?0@Y%91
MUK6'MYK>76M4G@G0I+'/?2RJZD$$$,Q&""01WJE16$J]66\F;1HTX[11%#;0
M6^[R((XMW78@7/Y53N(_LL^\?ZJ9^?\`88C^1(_[Z/?/&C2,JNA1U#*PP01D
M$5,9M.[*<4U9&->?ZRU_ZZG_`-`:G5#=*T%Q:VSL6*OE'/5UV,.?<=_J#WP!
MKNV5BK7$0(.""XXKJLVE8YFU=W)J*KM>1A21'.2!T$+\_I135.3Z"<XKJ?:%
M%%%>R>2%%%%`!1110`4444`?&]A_R#[;_KDO\A3;S_66O_74_P#H#4ZP_P"0
M?;?]<E_D*;=\RVH'7S"V/;:PS^H_.O$^V_F>Q]A?(=1112`U=*+?8[P`#;M;
M)SSGR9L<?G6.78H$+'8"2%SP"<9/Z#\JO6%^(9FL3&2;F*9PX/W=D,G&/?=^
MGO5"O1P2LFVCR\3?VK-+39H3?:?YIE5H9E`V`ON7=NZ9R#D]NN>F1\WL'P+:
MW.GZ\MLK"-;J(;G&&<^4"21D@<G`QV`[Y)\.1VC=71BKJ<JRG!!]17;>"O&>
MH>%_#4XTJ"S-Q<WK;Y;F-F&U!C[JLO/S*,YZ+TR<BJT5"2K2>E_\_P#,BG%R
ME[.)]*T5\^WWQ0\87R1A-0MK!D+9-C:+B0'&-PE\SI@],=><\5EW_C#Q-J<<
M*W?B#4,Q;L-;R_9BV<?>\G8&Z#&>GXFLY8^BMKLZE@JKWT/I:LB[\5>'=/OF
ML;W7M+MKQ2`UO->1I("0",J3GD$'\:^9]09M6F2;4W>^FC01K+=L9G"C)`W-
MDXR2?Q-)64LQ72)JL`^LCZ!?XH^#H[R2U.K.9$=D++9SE"1UPX3:1QP0<'M6
M"_QKTDQ2>3H>K^=L8QB;R40MC@,RR,0"<#(4X]#7CE%8O,*CV2-5@*?5L].;
MXUW\D,JKX=MH)2A\J0WS2JK]BR^6N1Z@,/J.M8UQ\6/%MS9RP>;IUM(^-D]I
M:D.F#DX$CNISTY'<]^1Q5%92QE9]36.$HKH;EYXU\4ZC:"WN_$%\RA]X>!EM
MGSC&-T(0D<G@\?D*Q[^>XU:.%-4N;C4!!N\K[;*TY3=C."Y)&<#\AZ5'16,J
MU26\F:JE3CM%"*JH@1%"JHP`!@`4M%%9F@44V26.&,R2NJ(.K,<`?C55]5L5
MQBZC<DX"Q'>?R7)JE&4MD2Y16['7D#2!98AF:/H,_>4D;A^G'N!VS69(ZRW5
MM(ARK0NP/J"4J^VJP8_=QSR'T$97]6P*S)O,DOOM$$!1-I!CE8*-Q()8%=W7
M'(X]>YKHI1DM)'/5:?PEFBJT:WQ7]Y);J<]%1F_J*!;3&/;)>RDD8)557\N.
M/SK3E7<CF?8LTUW2-"[LJJ.I8X%0&PA>/RY#+(,<[I6.?KS3OL5K_P`^T/\`
MW[%%H]PO(LZ;J%G'8X:ZBW>9(=H<%C\[$8'4U8.JV^/D6=V[*(67/XL`/UJK
M16;A!MLM3DDD3MJ<C#$=FX;_`*:NJC_QW=_*F-?7K_=2"+'J3)G_`-!Q^M1T
M4*,5T#FD^H-->.<M=%#Z11J!_P"/;C^M,99'.9+FX<^HD*?HN!3Z*K;86^Y"
M;2W8Y>)9&/5I!N8_4GFI54*H50``,`#M2TC,%4LQ``&23VHNV*R0M%0?;+8_
M=F1S_=0[B?P'-%/EEV#F7<^SZ***]H\@****`"BBB@`HHJGJVI0Z-HU]JEPL
MC065O)<2+&`6*HI8@9(&<#U%`'R#ITJ2V$)0,H5`NUCR,#O^&#]#23_\?T'_
M`%RD_FE(D+VT$#@;GBC6.0+_`!#C)]\<D?B.]$S![RW92"IB<@@\$92O%TY[
MKS/7=^6S\B2BBBI&6(%N(RDPD7[((YVD3^(L$$2GIV-P._3/H*IUIPPR'2II
M_,!B$4J!,<AC);G.??`_+WK,KTLOM[-S>]VON_X<\K$MNJXA6GI'_(!3_K\N
M/YK695Z"ZBL=,M89,X<RS`QH[@DR,,G`X/R@8]O>C,+NE=+=EX.RK*[VO^1>
MHJ@=53/R6UPZ]F`5<_@Q!_2HSJ-R3E;2/;VW3$'\<*?YFO&]E,]GVL33HK)^
MUW__`#UMO^_+?_%TPM<D8:]F(/4809_$+D?A5>Q?<GVJ[&S4<T\-N@>:5(U)
MP"[`#/XUC&!6&':613U625F4_4$XI8[>&)MT<,:'&,JH%/V4>XO:OL:+:I9#
M[LXD_P"N(,F/KMSBHVU6//[NWN)!ZA0OZ,0:K452IP)]I(F;4IF.8[0!?^FL
MH4_^.AOYTPWE\QR#;QC^Z49\?CD9_*F44^6*V0N:3W8ADNR<F]D!/943`^F5
M)_4TPP@C#23LIZJTSD'V()YJ2BJO;85K[D26MO&X=((E8="J`&I:*9)+'$NZ
M1U09QECBC5BT0^BIK"TN]6\S^R[*[U#RL>9]BMWGV9SC=L!QG!QGK@^E;ECX
M!\8:E`TUKX;OMBMM/VC9;-G`/W965B.1R!CWX-6J4WLB74@MV<[17?6GP:\9
M75LDSII=HS9S!<W;>8O..?+1UYZ\,>".AXK<A^`M^T$;3>)K:*4J"\::>TBJ
MV.0&,J[@#WP,^@Z5HL-4?0AXBFNIY+17L$WPQ^'MO/)!/XWN8I8V*/&^H6BL
MK`X((,?!!K9A\&?#6*>.:'0M3N%1@Z,L&H7$,@!R"/O)(A_%6'J#6RP%7J8O
M&T^AX([I&A=V55'4L<"I+&*;5)V@TVWGOYE7>T5G$TSA<@;BJ`D#)`STY'K7
MTK8Z7IVGWD=SIGPYCLKU<B*X$-E%L)!&2Z.65<$@E03C/!Z5L>;XFF_=_9-(
MM,_\M_M4ESM_[9^7'NST^^,9SSC!T6`767Y$/&OHCYOL/`WBW4_,^R>&]1_=
MXW?:(Q;=<XQYQ3=T/3..^,BMRQ^#OC.]@:22VL+$AMOE7EW\YX'(\I77'..3
MG@\=,^Z?V?KT_P`MSKL,*#D-I]B(Y"?0F5I5V^P4'..>H)_PCWG?\?VL:O=X
M^Y_I/V;;Z_\`'N(]V>/O9QCC&3G18.DMW?\`KY&;Q55[*W]?,\GM/@/JDMLC
MWGB*SMK@YW10V;3*O/&'+H3Q@_=&,XYQDQ>)_ACX6\->'+Z:Y\57*ZQ!827$
M4$D]O&)I%1B-L90MM++@#<3VR3S7KO\`PB>@OS<Z;#?/VDU#-U(!Z!Y2S!>^
M`<9)/<U7U[0(1X&U[2=#TZV@DN[&XCC@MT2)7E>(J/09/`R:T5&BME_7XD.M
M5>[/E?[#%_$TQ/<^<PS^`./RJI96MO\`9+>3R(M^Q3NV#.<=<UJLK([QR(Z2
M(Q1T=2K(P."I!Y!!!!!Y!%9]E_QXV_\`UR7^5>.I2L[L]648W5B>BBBI&?9%
M%%%>X>.%%%%`!1110`5C^++&XU/P;KEA9Q^9=76GW$,*;@-SM&P49/`R2.M;
M%%`'R`RLCO'(CI(C%'1U*LC`X*D'D$$$$'D$5F3*]O?Q!(R\7E/L12,KRN>I
M''3'^&*]J^+7@7[-(WB;1[3$#;GU..,_=/!$P7'`^]O(]FQ]]J\<G_X_H/\`
MKE)_-*\B5-TJG*]CU%456%^I'NNCQY4*^_F$X_#:,_G2&.Z88^T1J,\E8N?P
MR2/TJQ14<W9%<O<T;2)X_#UTS7$D@(<!7"X7#P<C`'7/?T'O656C%?01Z1<V
MDK%99.(,#AB60L#^$8(_'VK.KTL`OW+YUIS/]-CR\0FJSMOH%6/^8=8_[DO_
M`*/EJO3%O8UMXHIY84,1D507`)!D=N>?5C1C:<I032T3_P`T7A914]2>BKEI
MI&K7]LEU8Z-JEW;/G9/;6,LL;8.#AE4@X((X/4&MR'X;>-IX(YH_#5SLD4,N
M^>"-L$9&5:0,I]B`1W`KSU2F]D>@ZL%U.7HKT>'X(>*VGC6:\T6*(L`\B3RR
M,JYY(4QKN(';(SZCK6S%\"XK5S<:IXJ_T&-6>8PV8@8*`3G>[NJ@=3E3P#TZ
MC586H^AF\3374\?HKV.T^'?PWBN4<^)+O5\9_P!"ANXY7EX[+;H)3C[WRGMS
MQFMRQ\(>!K6=GT[P9J&HS%<&*\MIB@7(^8?;&6/.<#@[N3CC-;+`5.ID\;3Z
M'S[)-%#CS943/3<P&:N6.G:CJD#3Z;IE_?PJVQI;.TDF0-@':612`<$''7D>
MM?2VF6W]F>:N@>"+;2GEP96E:WMHY`,X!,'F,6&3@%<8)Y'0Z'_%37/_`$"-
M/V_]=+S?_P"B=N/^!9SVQS:P"7Q2_K\3-XU]$?.MI\._&=];)<6_AN\\I\[?
M.DB@;@XY21U8=.X&>O0BMR'X+>,98(Y&;1X2ZAC%+=R;TR.C;8BN1T."1Z$U
M[=_9>L3_`#7/B*:%QP%T^UBCC(]2)1*V[W#`8QQU)/\`A&K>3Y[K4-7N)C]Z
M7^T98=WI\D3(@XP.%'J<G).BPE%;Z_U\B'BJKV_K\SS"'X"2B>,W'BA6AW#S
M%BT[8Y7/(5C*P!QT)!`]#THA^'/PX2>-O^$PN;S#`_9DOK=VFY^X%C3>2>F$
M^8YXYQ7I_P#PB/AP\R:%ITSG[TDULDDCGN6=@69CU))))Y-;-:*C173^OQ(=
M6J^O]?@>9VG@[X>6MRDUMX7U2YF&0D-S9WLD;DC`!$X\OOU?`!P<C&1OZ;8V
M^F7#2Z)X`ATV[="GGLMK;IMR"0SPL[XX'`4\@9QU'6T5HN5;+^OP,WS/=F-N
M\37'R>3I%ACGS?-DN\_[.S;%CUSN/3&.<@_LW6[C_CZ\0>3M^[_9UFD6?7=Y
MIESVQC;WSGC&S39)(X8R\KJB#JS'`%/F>R0FDE>3,C_A'(YOFO=4U>[EZ!_M
MKV^!Z;8/+4]^2,\]<``'_")>'FYGT>TNY>\UY&+B5O\`>DDW,V.@R>``.@J:
M]\1Z+IRHUWJEI$'.%S*,G\!6->_$GPK9.B?VFL[,,D6ZERH]_3/./H:3G*.[
MM^!FITI?#K?MJW]UVSJ888K>".""-(HHU")&BA550,``#H`*?7GEY\8-$@F"
MVUK=7*%<EP`F#Z8/^>:QKGXSS?:&^R:1&8.-OFR$-TYSCCKFL)8BC'XIK\_R
MN;QC4E\%.3^5O_2K+]3URBO#;GXN>(9;AGMX[6"(XVQF/=CCUK&E^('BB69Y
M/[7F3<Q;:@`5<]AQTK%XZ@NK?HO\[&BPV*EM"WJU^G,?13,J*69@JJ,DDX`%
M4;G6]+L[=KBXU"V2),;F,@XR<?UKYI?5-0D1D>_NF1AAE:9B"/0\U4K)YC!;
M1;^=O\S99?B);R2^3?\`\C^I]#WWQ%\+V,2.=32;>^P+`I<C@G)QT''7Z>M9
M5Y\6_#\$(:V2YN7+8*!-F!ZY/^>:\-HK&693^S%?C_P#198WK*H_DDE^*;_$
MTO'.IZ1JNL#5M*T^:R$^YKU68%"^1B0`=,_-N/0G#8R6)XZR_P"/&W_ZY+_*
MM87=G<)(B313C:2R(0Y*]^!G-5(K2P\IO*L9)M@`"3(W'^[YF!^7^%9.JY7<
MU9G3"CR)1C*]N^_X(KR7$,3;9)HT.,X9@**T85:*W(M;%(#NYC=E0'CK\NZB
MIYUV_%%\C[_@SZ[HHHKW3Q0HHHH`****`"BL;_A+-$?_`(];W[?C[W]G1/=[
M/3=Y0;;GG&<9P<=#1_PD$DWS66AZO=Q="_DI;X/IMG:-CVY`QSUR"!7)+L3S
MQ[FK/!#=6\MO<11S02H4DCD4,KJ1@@@\$$<8KYN\=?#G5M!\5?\`$ITJ_O=(
ME1VMGMHGN6C!V9C?:"00<X)ZKCYF8-CWS[=XAF^>#1+2.(]$O-0*2C_>6..1
M1[8<\8Z'@'D>)G^?^T=(AW<^5]@DEV?[._SEW8Z9VKGK@=*B=%35I,N%5P=X
MGS]#\+?'$L\<;:`T(=@IEENX-B9/5MKEL#J<`GT!K<M/@=XFEN42\U#2+:W.
M=TL+R3,O'&$*(#S@?>&,YYQ@^R_V-J;_`#2>)M15VY988+98P>X4-$S!?0%F
M..I/6C_A%M,/$CZC,A^]'-J=S)&X[AD:0JRGH0001P:S6%HK?^OR+>)JO;^O
MS/GCX@>`)?!#Z3YNKQWWVN23&VU,.W8O^^V<[_;IWS7)UV_QET^RTWXB65I8
M6=O:6_\`9D<_EV\0C4OYDJYP!C)!Z^P]*X9I(T95=U4L<*"<9^E=4:<5!)'/
M*<G-MCJ]J^"<VKQ^#+P:=864\/\`:<VYKB]>)@V$R`%B88Z<Y[^V3XI(6C;#
M13$XS\L3-_(5[7\)_'VC6>E:1X3U$RVNK,FSSIRFR=\[40,&+$[`J#<`/D"@
M_=!%/W7V_K_(''5=STG;XFN/G\[2+#''E>5)=Y_VM^Z+'IC:>F<\X!_9.JS?
M//XDNXY3U2SMH$B'^ZLB2,/?+GG/0<#9J&6[MH&"S7$4;$9`=P#C\:E2;T2_
M`)N$%>;M\[&9_P`(S9M\TMYJ\DIY=_[4N$W'N=J.JKGT4`#L`.*?#X6\/6\\
M<\&@Z7%+&P=)$LXU96!R""!P0:AN/&?ANUO);2;6K);B''F1^:"5R,C./45B
MGXL>$_/GB2[G<PR&)BL#8)'H>XY!![YI2FX_%*WJ[$1J4I?![WHK_E<[:BO,
M8_C1ISQAFT:]C)_A9TR/R)%8TOQEU62T=8]+M(;AD(5_,9U1L<''&0#],^U<
M[Q%&.\U^?Y7-U&K+X*<G\K?^E6_`]GHKP&[^*'BBZMFA6ZB@+$'S(8@&&"#@
M$YZXQ]#6-?>+/$&HQ)'=:O=NB/O`63;S@CG&,]3P:Q>/H+N_E_G8U6$Q4MHI
M>KU_!/\`,^DIKF"WV^=-'%NZ;V"Y_.LR\\6:!87'V>ZU>TCFV!]AD!.TD@'C
MW!_*OFRXN9[MT>YGDF9`0AD<L5!QG&>F<#\A4592S*/V8_C_`,#]36.7UWJY
MI>5F_P`;K\CZ#O/B5X7LYA&;\S97=N@0NH]L^O%8US\8M'BN&2"QNIXQC$@P
MN>/0\UXK16,LQF]HK\?\S598MY5'\K6_)O\`%GJ,OQGNO.?R=(A\K<=F^4[L
M=LX[UB2_%7Q/+"\?G6R;E*[DAPRY[CGK7!K=VSS>2MQ$TN2-@<%LCKQ0MU&T
MWE!9=V2,F%PO'^UC'ZUG+&8E]?P7^1I'+\*N[_[>?^=C>U'QOXIFM&4ZS=M&
M.9(T.&D7!RH(&<]_?&.AK,;4[G4+>,R7D\\+`.HDD8CIP<'V-4X[B5Y`K6<\
M8/\`$Q3`_)B:S[<S:7=;)T1+2YD"PK$Y81.>W(!PQSTX%0YU:B:E)M^N_P#7
M]="XX?#TI*4*:7RM9]]C7JK=0N&^U6\:M<HNT`G&]<Y*D_R]#[9S.TL:G#2*
M#Z$TGG)VW'W"$_TK.-*KNHO[CHE4I[.2^\:MU";47#N(XR.3(0-IZ8/H0>/K
M3/M]JR%HY1,`0#Y(,A&?4+G'2JCQQ6%Z]\L"1I*-LSNP&#D8(QGJ3S^!['.A
MF4\;47WR3^F!6DJ*6O3U7_!_KH0JS>G7T?\`P"+[660-%;7$HR0?D"$?@Y'Z
M4YI+EHT:*W4$YW+-)M(_[Y#`T_;(>L@'^ZN/YYH\LG[TCD?7'\L5/+375?C?
M]/T*YIOH_P`/^",=;MMICD@C^4;E:,OS['<./PI)%(G#F]D09!\OY,?J,_K1
M,]I;[?M$L:;ON^<_7Z9-1?VE8Q\1R!AUS"A<?FH(S32CNDW\DOQU);ELVE\W
M_P``=Y-OYOFA[@G=N^660KGZ`XQ[41VMM#()(K!$8=&6-5/^-1G54S\EM<.O
M9@%7/X,0?TJ,ZC<DY6TCV]MTQ!_'"G^9J]>D?O?_``Q.G5_<O^'+^9?[J#WW
M$_THVR]W7\%_^O6;]KO_`/GK;?\`?EO_`(NF%KDC#7LQ!ZC"#/XA<C\*5FMK
M+Y7_`#N%UUN_G;\K&KY9/61R/3@?R%%8DD(*X9I9$_B1Y6<$=>A/KBBNJ.&K
M3@I4FWWY5MZVZF;E!.THKYO_`#/L^BBBO3/*"BBB@`HHHH`QH_\`B1ZBL'33
M+R1W5V_Y87#OG9G^[(S,1GHWRY.]%&S4-Y:07]E<6=RGF6]Q&T4J9(W*PP1D
M<C@]JYW5=;O=%\.:_P":ZMJ.G6,]U:2RJ`+I$CW"0J,#(;Y6`QR`<*'45?Q:
M]2?A.HHKY^U/X@^);FY^U6^JR1VLF?*$:JH`'8\?>&>?KQP16!/KVKW,[S3:
MI>/(YRQ,S?XUP5,=2A+EU_KYFU+#8BK!3BE9]V[^:>CLULU=ZGTPU_9HQ5KN
M!64X(,@!!_.LJ7QGX;@F>*36;19$8JPW]".#7S5<I]K#^:[%F;>7SEMP.0>>
MISSS4=O,T@9)0%F0X8#N.S#V.,]^XZ@UD\Q5KJ/X_P#`-EE]:^LU_P"`O_Y(
MI^(M7E\0^*-5NVN'NH)+F8V[WB,[QPF:38BAC\J@#(4C`)/%9YS#"$-Q((Q]
MU$*QC/7^$#W/)QW/3-,A^:]NV'02,A^OF.?Y,/SJ=T61=K9QD'@D$$'(Y%>@
MI<R3.5QY78KQK'<969"[+T\QS*",D!E)[''Z?2K-N[6%S:3VF(9(KJ&1&0`;
M6$BD']!2*N"6+,S'JS')_P#K#V'%.10]Y:HW*M+DCZ*6'Z@4JLN6+DNA5./-
M)1?4ZO4O%FOW=S#+>ZO=R0J/+0+(5V,Q')`QG/RCVQZ$U3GFEN9O.GE>67:%
MWR,6;`R0,GMR?S-1LJNA1U#*PP01D$57A<PO]GE8D@,\;DYR@/?W&0.>O!]<
M>#*K4JJTI-_,]>GAJ%&7-""7HDBS5.Y1[:0WEO#YC'`F1?O.H[CU8?J,CTQ8
M\Z+M(I]@<T>:#T5R?3:1_.E&E53^%FDJE-KXD(]S!'$LLD\:1MC:[.`#GT--
M^VVYB\V.3S4W;<P@R<_\!S52W@73[MUAMXXXKALC)P=^"2.`?EP"1Z<^HJ]^
M]/\`<7\V_P`*J5%1W>GJOR5R55;V6OH_UL1?:RR!HK:XE&2#\@0C\'(_2GR/
M<;$,,*$D9999-I7VX!S3MCGK*1_N@#^>:/*!ZLY/KN(_E2Y::W?W7_X!5ZCV
M7Y?\$8ZW;;3')!'\HW*T9?GV.X<?A39@'DRM\\.!@JFS^H-,:ZTU'*O<6H=3
MA@SKD'WS3?[4M0N$$Q('"B!QGVY``_&J48K9-_)+_,ER?5I?-O\`R'-;Q.<L
M]VSX`)$DB9_`$`?I2R6EO/(7DL(GD/5I$4Y^IY-0G5&(PEG*&[>8RA?Q()/Z
M4QK^\<86*"(_WBQD_#&%_G5*ZV7WO_*Q+L]W]R_SN:'[T]D7WR6_PHVR'K)C
M_=7'\\UF-/>R?>N0F/\`GC&!GZ[MW]*C99'.9+FX<^HD*?HN!0DUM9?*_P"?
M^873WN_G;\C7\H'[SN3_`+V/Y8JM+<:;\\4MS!NY5MTPW#VSG(K.-I;L<O$L
MC'JT@W,?J3S4JJ%4*H``&`!VJE*2^T_EH2U%_97YD^E7J2F2SPP:$#8S`@R)
MV;!`.?7CK]:TJPDCWW<C*X615C93@Y4@M^AY'7IFM>VG%Q"'QM?HZ9R4;N/\
M]>M8UX^]S(VHR]WE9*RJZ%'4,K#!!&016.1=V3"S2=4AP6A8+EPN>F22.,@<
MCIC\-&]O8K"`2S9P6"@#')_'`['K4.^/5+9U56C=<%&;#;21D,"I([],]#SP
M>53NE=K0)V;LGJ4V\]QB2[G<>@(3]5`-,:VB?_6J9<=/.8OCZ;LXIZ,3N5EV
MNC%67T(_IW'L13JWNUL8V3W&1PQ0Y\J)$SUVJ!FGT44F[[CM8****0!1110`
M4444`?9%%%%>X>.%%%%`!1110`5RWQ%L8;SP#K<DID5[6QN9XVC(!!\F12.0
M1@JS*>.C9&"`1U-<_P"._P#DGGB7_L%77_HIJ:=A-7/FS3[M`#;7+8MWR<XS
MY3XX8>V<9ZY'8D#$TL3PR&.088>^00>001U!'((ZUED9.02*T;5$O8#$QD:Z
MC!<%Y&(>-5'R]<#:%)]QD=@#XDHTZBWUZ?Y?Y?YV/3YIT)<UO=>_;U_^2^3V
MNQ&8*,L0!ZFJMRP.)X"'GC4[57G<#C*GTS@<]CCW!L+%&IRL:@^H%/K!.G%]
M7^'^9V-5)+HOQ_R.;11;S7K2NJJ;AGR3C`.",^G6I5E5X_,CW2IG;F)2_/X9
MJ=HQIE[+.(R(9-SR,.<\YR>.JY/'<'N1BM.O?I5(2@G%:'A582C-J3,C9.R*
M\=M*X;/HI'U#$&G>5/!)'<RHB0Q?.Q#9=1M(/&,<9]3QG'.*TY)$B0O(ZH@Z
MLQP!1'(DJ!XW5T/1E.0:N3YDXDQ5FF/\I>[.3_OFF2VR/'A`L;@AE8+T(.?R
MXY]JBA/V640'_52-^YQ_#QDK]."1^7&!FY7@595J4^5R9[=*-*K'F44103>=
M&25VNK%77.<$?T[CU!!J6JUPK1O]JC4LR*0Z`<NO7CW';ZD=\BPK*Z!T8,K#
M((.016#75&Z?1C)X5GA>)B0&'4=5/8CW'45E-+?K(8)KH*\8!W11@;P>C'.?
M0\#'.>HQ6S5:\MC<1`I@3(<HQ_4?0]/U["JIS2=GL34BWJC-99'.9+FX<^HD
M*?HN!3#:6['+Q+(QZM(-S'ZD\U)&XDC#`$9Z@]0>X/N*=73=HY[)B*H50J@`
M`8`':EHHI#"BBBD`4444`%%%%`"0'_2I1E?N)QCGJW?_`#WJ;<UO-]H0%LX6
M1<9RN>H]QDGCKR/3$-L2T]PW`"E4QCG@9SG_`(%T]O>K-*>Y4=B^K*Z!T8,K
M#((.010JJ@PJA1DG`&.3R:H6LGV:4Q,<0R'*'T<DD@GW)X]\CT%:%<\H\K-X
MNZ*-_;EA]IC!,D:D,@'+KUQ]1V^I'?(J*P90RD$$9!'>MFLJ[A^S7!D4?N93
MD^B/Q_/^>?45K3E?W695(V]Y#****T,PHHHH`****`"BBB@#[(HHHKW#QPHH
MHH`****`"N'^+W_),=3_`.NMK_Z4Q5W%</\`%[_DF.I_]=;7_P!*8JF?PLJ/
MQ(^=Z<CO%(LD;,CJ0RLIP01T(--HKP3VFDU9FO*4N;=+R)0H8[)44?=<`<\<
M`-R1TZ,`,+FH*KV5T;2<N5WQLI21,XW*?ZC@CK@@''%7;B$0NNUM\;J'C?&-
MRG^HY!'."".U*K&_OKY_UY_UT,Z$G!^QE\O3MZK\5WU*L\"7$>Q\C!RK#JI]
M16=92O;R"SG&&SA`.@XS@?[/!(/U'&,5K53O[3SX_,C7,RXX!QN`.<?7N#Q@
M]QS6V#Q'LY<LMF&*H>TCS+="W-LEU&JLS*5;<K+U!_'CN:6"W2W5@I8ECN9F
M.2QP!G]!TXJA#JCF+RQ"TLT?R,Y(52<<Y[@^V.#Q[TDNIW"*"PMH!G[SN6!]
ML?+_`#KVSQS3DC65"CC*GWQ^(]#[TEK*Q!@E.9XU&YL<.#G#>V<'CMCTP3E/
M<7C;6,LV&4%3;VY*D>N2&_G19K/)JL+D7)*`F1Y#M&PA@/EXQRH[=L^]<6,C
M3G3;;U1UX64X322T9NU5'^B3A/\`EA*Q()_@<G./HQ)Z]^.X`M4V6-)HGBD&
M4=2K#U!KQHNV^QZS5]AU%002.)&@F.9%Y5CQYB\<^F03@_G@9%3T-6&G<SK^
M#RG:[7[I`$J_IN_#OGL/;F"MBL>6'[)/Y6/W3<QGTZDK^';V^AK>G*ZLS"I&
MSN@HHHJR`HHHH`****`"BBB@!MG_`*RZ_P"NH_\`0%JU56S_`-9=?]=1_P"@
M+5JE/<J&PUT612K#(^N,>_L:L6=PS@PS-^^7)SC&]<\'^6??V(J&F.K962(@
M2H<@^H[J?8_X'L*BUU9E7L[HTZ;+&DT3Q2#*.I5AZ@TV"9;B$2)D`Y!!Z@@X
M(_,&I*QU3-M&C&9'AF:&0DD<HQ&-Z^OU'0_GQD4M:%Y;?:(LI@3("8V/8^A]
MCW_Q`K.5MV00593AE/53Z&NF,N97.>4>5V%HHHIDA1110`4444`?9%%%%>X>
M.%%%%`!1110`5P_Q>_Y)CJ?_`%UM?_2F*NXKA_B]_P`DQU/_`*ZVO_I3%4S^
M%E1^)'SO1117@GM!6AITZLCV4SJL<AWQNQQL<`X'/`#<`].BDG"XK/HJHNS(
MJ0YXVV?1]GW-)T:-V1U*NIPRL,$'T--J:*7[?:DG_CZ@55P/^6D:C&<>J@`'
M'4<X^5B8:QJ0Y7IL:4:O.K2TDM_Z[=O\[HS[FP@0O<);AR27EBQN$@QSA>F[
MH>G)&.Y-6K>"VB3?;11(K@',2@!AVZ=:FJK_`,>D_P#TQG?_`+X<C\L$C_OH
M]]W#YY25FRN6,7=(M5#<0M(%>(A9D.5)[CNI]CC'?L>H%345"=G<MJZL1PS+
M/$'4$<D$'J"#@C\"#4E59_\`1I?M(XC/$P'X`/\`AW]O]T"K5-KJA)]&0W$+
M2)OB(6=`?+8],^A]CQG_`!`-.AF69"0""#AE;JI]#_GWZ5)56?\`T61KH?ZK
M:?.4>@Q\_P!0!^(]<`4+703TU+51W$"7,+1/D`X.1U!!R#^8%245*=G=%-7T
M9BC>KM%*,2(<'W'9A['_`.MVIU7+ZU,J^="O[]<=\;USR#^N/?V)JDK!UR.G
MN,8]JZHRYE<YI1Y786BBBF(****`"BBB@!MG_K+K_KJ/_0%JU4-NNWS3LV[G
MSG.=W`&?;T_"IJF;NRX[!1114C(S,+*0W!SY)'[U5&?3#8]N_M]`*U*SZ6SD
M\AUM6^X<F)O3OM_#MCL/;)4U=7ZCB[.W0OUGZA`(P;M!@+S,/50.OU''X>N!
M6A16<9<KN:2CS*QCT4L\'V28*`!#(V(P/X3C.WZ<$C\N,#*5T[ZHYMM&%%%%
M`!1110!]D4445[AXX4444`%%%%`!7#_%[_DF.I_]=;7_`-*8J[BO-?C==30>
M"[.WC?;%=ZC'%,N`=ZJDD@'M\\:'CTQT)%14=H-E05Y)'A-%%%>$>T%%%%`$
MD$TEM<1SQ-MDC8.C8S@@Y!K3E6.6-;FW&(6P&4'_`%;XY4^V<E>N1WR#C(JW
M878MYMDP9K60@3(.3CU'^T,G!_`\$@TK27*_^&_KJ95$XOVL-UNNZ_S[?\%D
MM-EC2:)XI!E'4JP]0:EFC\F9H]ZN5"G*G@AE#*?494@\\\TRN=IQ=GNCIC*,
MXJ4=4R""1Q(T$QS(O*L>/,7CGTR"<'\\#(J>HIX?-52&VR(VY&QG!P1R.XP2
M/Q[=:+>;SX@Q78XX=,Y*-W'^>O7O3>JNAK31DM58?]%E6V/^K?<8CZ=]GX9X
MQV!],FU45Q`ES`T+E@&Q\RG!!!R"#Z@@&B+6SV"2ZK<EHJ&WF:0,DH"S(<,!
MW'9A['&>_<=0:FI-6=AIW5RK'_HLP@/^JD;]SC^$XR4^G!(_+C`S:J.>%9X7
MB8D!AU'53V(]QU%-@F9R\<@`EC(#8Z,#T8>Q_F".<9IO57)6CL35F7L`MY!,
M@Q$YQ(/1B0`0/<GGWP?4UITC*KH4=0RL,$$9!%$)<KN$X\R,BBAXVMIO(<Y!
MRT;9SE<]#[C('OU]<%=1SA1112`****`"UP1*XVX:0\C/.`%.<^X-6*K6/\`
MQ['_`*ZR?^AM5FIG\3*A\*"BBBI*"F2QB6-D)(SW'4'L1[CK3Z*-@+%I<&="
MLF!,APZC]"/8]?S'8U8K+?>C">(9E0$!3T8'&5]LX'/;\P=&*5)HQ)&V5/?_
M`#T-9SC;5&D)7T82Q)-&T<B[E/45D*'C=H)3F2/`+8QO&.&'U_F".U;55KRU
M-PBLA`EC.5)Z'U!]C_,`\XQ54YVT>Q-2%]44**C$R>2)7/EKWWG&T^A]#GBI
MK&*;5)V@TVWGOYE7>T5G$TSA<@;BJ`D#)`STY'K70HR>R,')+=C:*W[#P-XM
MU/S/LGAO4?W>-WVB,6W7.,><4W=#TSCOC(HJU1J/H1[6'<^J:***]<\L****
M`"BBB@`KR_XY_P#(J:1_V%5_]$3UZA7E_P`<_P#D5-(_["J_^B)ZSK?PY>C-
M*7QQ]4>'T445X9[`4444`%%%%`&GI\OVN-=/?F4L!;,>Q.<I[!B1CL#Z;B:9
M6?6OYGV^T-SUN(L+/GK)DG$G\E/O@Y)8TY+GCYK\O^!^7H8Q?L9_W9/[F_T?
MY][NT%5IE:&43Q*2"?WRJ,[AC[P'J./J/4@59HK!.QV-7$5E=`Z,&5AD$'((
MI:JI_HLZP]().(A_=;!)7Z8&1Z8(XX%6J)*PD[D%S&_$\(S-&IVKV<'&5]LX
M'/;'ID&6.1)8PZ'*G\/P/H?:G55?_1)?,'%NV3)Z(W][V!YS^!_O&FO>5A/1
MW+50SPLY22,@2QDE<]&!ZJ?8_P`P#SC%344D[:E-7(X)EGA2500&'0]5/<'W
M'0U)563_`$68SC_52-^^S_"<8#_3@`_GQ@YM4Y+JA)]&0W5N+F!H\[6ZH^,[
M&['_`#UZ5EHQ.Y67:Z,59?0C^G<>Q%;54;^W+#[3&"9(U(9`.77KCZCM]2.^
M1=*?V614C]I%6BH3=VRG#7$0.,\N*U8="URX@CGM]!UB:&10\<L6G3.CJ1D,
MK!<$$<@C@UTJ$GLCG<XK=E"BNNA^%OCB6>.-M`:$.P4RRW<&Q,GJVURV!U.`
M3Z`UN6GP.\32W*)>:AI%M;G.Z6%Y)F7CC"%$!YP/O#&<\XP=%AZCZ&;KTUU/
M-+'_`(]C_P!=9/\`T-JLUO>*_!-YX%U"&QN;A+J"Y5Y;>Y1=GF8(+@IDE2I<
M=R"""#G(7!K"K%QFTS>E)2@F@HHHK,L****`"FQR?9)V<G$$G,A_NMP`WTP,
M'Z`\<FG4C*'4JP!4C!!'!%'J'H:-%4;2YV2_99I,L<F$L>64`9&>Y'\L=>:O
M5E*+BS6,KHZ3X>ZOI?AWQC'>:C:67E70$3WTT8WV9"L`ZOCY5;=L;IP5)("G
M/T97R?7K_P`*/&/VBW3PQJ$D22VL2KISGY3-$H.8_0LBJ.>K*<X)1F/IX'$7
M7LY?(\[&4+/VD?F>HT445Z1YX4444`%%%%`!1110`5G:[HEEXCT6XTK4%=K:
M<+NV-M8%6#*P/J&4'GCCD$<5HT4-7#8^4O$&AW?AW7+K3+N*13$Y$<CIM$T>
M?ED7DC!'H3@Y!Y!`S*^D/B'X-C\6:)OB\W^TK)))+0(P`D)`S&0Q"_-M7DD8
M(!SC(/S@RLCO'(CI(C%'1U*LC`X*D'D$$$$'D$5X^(H^SEIL>K0K>TCKN)11
M17.;A1110`5-:W+VEU'/&`60YVMT8=P?4$9!'<&H:*:;3NA2BI1<9;,UIHT$
M<4\))AF!*[CDH0<%21QD<'W!!P,XJ&H;&6)9UBN'9;>1AN8,V$/(#X'WL9/!
M!X)Q@X(LRQ/#(8Y!AA[Y!!Y!!'4$<@CK45(KXEM_7]?\,*C-I^RD]5^*_P"!
ML_D^I%)&DL91QE3^'XCT/O45M(_,$QS-&HW-V<'.&]LX/';'I@F>H;B%I`KQ
M$+,ARI/<=U/L<8[]CU`J$^C-VNJ)J1E5T*.H96&"",@BF03+/"DJ@@,.AZJ>
MX/N.AJ2IU3'NBM"S13&VD8MP6B8G)*C&03Z@G\B.IS5FHKB'SXBH;8XY1\9*
M-V/^>O3O1!-YJL"NV1&VNN<X.`>#W&"#^/;I5/57$M'8EJK!_HLBVI_U6T>2
MQ]!GY/J`/Q'K@FK51S0K,@!)!!RK+U4^H_S[=*$^C!KJB2BH;>9I$V2@+.@'
MF*.F?4>QYQ_B"*FI-6=AIW5ST;X4>+5TN_/AV^E5+.[<R6DLCD>7.2H\H=@'
MY8=/GW#YC(`/:J^398TFB>*091U*L/4&O>?AQXV?Q-I\EEJ4L7]KVGWL?*;B
M+`Q+MQ@')VL%X!`.%#J*]?!8CG7LY;H\O&4.5\\=F=S1117><)A^+?#-MXM\
M/3Z5</Y+,5D@G"!FAD4Y#`'\5(!!*LPR,YKYCO[&YTO4[O3KR/R[JUE:*5><
M9!ZC(!*D88$@94@]Z^N*\\^*G@D^(M,&L6"DZGI\+GRDCW-=1?>,?`W%Q@E!
MR,LPP-VX<V)H>TC=;HZ,/6]G*SV9X%12*P=0RD%2,@@\$4M>0>H%%%%`!111
M0`R5"Z?*VR0<H^.5;U_SUZ5=MK@7$;';M=#M=<YP<`]>XP0?Q[=*JU&[-`XN
M(P25'SJO5UYX^HZC\N,FAKF5@3Y7<U*='))#/#/#(8YH9$FBD`!*.C!E;!R#
M@@'!!''-,5E=`Z,&5AD$'((I:Q3:=T;-)JS/HSP5XMM_%FAQS[XUU&%%6^MU
M&WRY".J@DG8Q!*G)X&#\P8`KPKPSXCO?"VMQ:A:,QB9E2[@&")X<\C!(&\`L
M5.1@]]I8$KVZ&*A.%Y-)GC5L-.$K15T?3-%%%=9S!1110`4444`%%%%`!7B_
MQ:\"_9I&\3:/:8@;<^IQQG[IX(F"XX'WMY'LV/OM7M%1SP0W5O+;W$4<T$J%
M)(Y%#*ZD8((/!!'&*BI!3CRLN$W"7,CY#HKIO'7A";P=KYM\J]A=F26Q<,21
M&&&8VR2<IN49).X$'.=P7F:\6<'"7*SUX34X\R"BBBH*"BBB@`K4LI?ML"VC
M_P"NB7%MCJ^6R8_KRQ'?.1SD8RZ<CO%(LD;,CJ0RLIP01T(-5%I;[,SJP<E[
MNZU7K_ET?D7J*E`BN+19K=$1HU`GB10H0YP&51T4\=.`<C`!4&*L9PY78VI5
M54C?9]5V?]?>M2K-_HLK7(_U;[1*/3MO_#/.>P'I@VJ*JP?Z-+]F/$9YA)_$
ME/P[>W^Z32^)>96S+55;J-TD6[BW%HU.^-1_K5]/J.H_$=\U:HI)V935T(K*
MZ!T8,K#((.012U5_X])_^F,[_P#?#D?E@D?]]'ONXM4-6$G<@GC<,)X1^]7`
M(_OKGD?7KCT/?!.98I$FB26,Y1U#*?4&G55/^B3E_P#EA*P!`_@<G&?HQ(Z=
M^>Y(:]Y6ZB>CN6JL6&H7FD:E;:GI[1K>VCF2$R#*$E2I##^Z59E..<'@@X(K
MT4HR<6I(<HJ2LSZ<\/\`B#3_`!-I,>HZ=(6C8[9(W&'A<8RCCLPR/8@@@D$$
MZE?.O@?Q=-X3UM&EED_LBY?_`$V)4+X^7`E51SN!"@XR2H(PQ"8^AH)X;JWB
MN+>6.:"5`\<D;!E=2,@@C@@CG->_0K*K#F6YXE>BZ4K="2BBBMS$\%^*W@G^
MP]2.O:?'*VGWTKO=Y^86\[,#G.<[9&8]>`W&?F51YS7UQ?V-OJ>G7-A>1^9:
MW43PS)N(W(P(89'(R">E?,OC'PO<>$?$,VG2>;):M\]G<R*!Y\>!GIQN4G:W
M3LV`&45YN+H6_>1^9Z&%K7]R7R,&BBBN$[`HHHH`****`$MY/LL^P_ZJ9^/]
MAB/Y$C_OH]\\:-9S*'4JP!4C!!'!%2V,QP;>5B9(Q\K,>9%X^;Z]C^?&14S5
MU<J#MH7****R-3ZPHHHKZ<^<"BBB@`HHHH`****`"BBB@#&\4^'+3Q5X?N=+
MN@BLZEH)RFXV\N"%D49'(STR,@D'@FOF/5=,N]%U>[TN_1$N[5]DH1MR\@,"
M#W!5E(Z'!Y`.0/K6O//BIX)/B+3!K%@I.IZ?"Y\I(]S747WC'P-Q<8)0<C+,
M,#=N'-B:/M(W6Z.C#UO9RL]F>!44BL'4,I!4C((/!%+7D'J!1110`4444`36
MUS):R[TPP(VNC?==?0_YR"`1@@&M&YB2-U>$L;>4%X2WWBN2.?<$$'W''&#6
M15ZQND5'M;AL0ORC$9$3\?-@<X(&#CM@X)4"JLI+E?R_KS,9WIR]I'YKNN_J
MORNM[#JCFA6>(HQ(Y!!'4$'(/X$"IYHG@GDAE7;)&Q5AG."#@TRN?6+\SK34
MHW6J9#;S-(&24!9D.&`[CLP]CC/?N.H-35!<1ON2>(9ECX`_O*2-P^O''3D#
MG&:ECD26,.ARI_#\#Z'VIM=4"?1A+&DT3Q2#*.I5AZ@U%!(XD:"8YD7E6/'F
M+QSZ9!.#^>!D5/44\/FJI#;9$;<C8S@X(Y'<8)'X]NM"?1@UU1+2,JNA1U#*
MPP01D$5';S>?$&*[''#IG)1NX_SUZ]ZEI--,:::*UNS1R-;2,691N1B?O+GI
M[D<`]>Q[U9J*>'SHP`VUU8,C8S@C^G8^H)%$$WG1DE=KJQ5USG!'].X]00:;
MUU$M-"6O5/A/XQ\MH_"NH22N79O[-D/S!55-Q@]0`%9E)R,97Y=J@^5T`LK*
MRLR.C!T=&*LK`Y#`CD$$`@CD$5KAZ[HSOT,Z]%58VZGUA17(_#SQ9_PE/AX"
MY;_B9V6V"\R5!D;:,2A1C"OSV`#!U&=N3UU>_&2DKH\-IQ=F%<SXX\(6WB_0
M9+<I&NHPHSV-PQV^7(1P"0"=C$`,,'CD<A2.FHH:35F";3NCY%N[2YT^]GLK
MVWDM[J!]DL,@^9&Z_0\$$$9!!!!((-0U[3\7O!)O+9O%&FI"DUI$SZBF,-/$
MJC$@.<;D`/;++QDE54^+5X]>BZ4K=#UJ-7VD;]0HHHK`U"BBB@`ICH6*,K;9
M$.Y&QG!P1T[C!(_'M3Z*`+5M.+B$/C:_1TSDHW<?YZ]:*I!C;W`G4$J0%E`&
M25&<$#U!/Y$]3BBHE3=_=1<9JWO,^PZ***^C/`"BBB@`HHHH`****`"BBB@`
MHHHH`\+^+?@O^R;]_$MCS9WLX6ZA6/`@E(^_P,;7(YSSO;JV_P"7S.OKB_L;
M?4].N;"\C\RUNHGAF3<1N1@0PR.1D$]*^9?&/A>X\(^(9M.D\V2U;Y[.YD4#
MSX\#/3C<I.UNG9L`,HKSL70M^\C\SOPM:_N/Y&#1117`=H4444`%%%%`&K;2
M?;K,QMS<VZE@QZR1C`V_5>3W^7/("@5%5%'>*19(V9'4AE93@@CH0:UIBEU#
M]NB545W*R1*.(WZ\>BGG'T(YVY+FN=<W5;_Y_P!>O<RIOV,^1_"]O)]OGJU]
MW9%>JK?Z).''$$C88?W7)`!'L2>?<@^IJU2,JNA1U#*PP01D$5@G8ZFKBT56
M@9HI/LTC%FP6C8G.Y0>A]QD#GKP?7%FAJPT[E:96AE$\2D@G]\JC.X8^\!ZC
MCZCU(%6%970.C!E89!!R"*6JJ?Z+.L/2"3B(?W6P25^F!D>F"..!3^)>9.S+
M55IU:*3[3&I9L!9%`SN4'J/<9)XZ\CTQ9HI)V*:N(K*Z!T8,K#((.012U5'^
MB3A/^6$K$@G^!R<X^C$GKWX[@"U0U82=S0T+6;KP[KMKJ]F`\L!(:)G*K-&P
MPR,1V/!'4!E4X.,5](Z+J]KKVBV>JV1)M[J,2*&(W(>ZM@D!E.5(SP01VKY>
MKL/ASXM7POKK6]Y*J:3J#`3R2.0MNX!VR^@!^5&)'3:20$.>_!8CE?LY;,XL
M90YESQW/H"BBBO7/+"OGGXF^"?\`A%]6_M&RCBCT:_EVPQ1\?9Y=I)CVY^Z=
MKLN.!RN%`7=]#50UO2+77]%O-*O5)M[J(QL5`W(>S+D$!E.&!QP0#VK.K252
M/*S2E4=.5T?)U%:?B+0KKPSK]UI%X0\D!!294*K-&PRKJ#VZ@]0&5ADXS697
MBRBXOE9Z\9*2N@HHHJ1A1110`4444`?8%%%%?0'AA1110`4444`%%%%`!111
M0`4444`%<YXW\+1>+O#4U@2%NXR9[*1G*JDX5@I;`.5.XJ>#PQQ@X(Z.BDTF
MK,:=G='R)=6EWI]W-97]L]M>0-LF@?JC8SC/<<@@C@@@C((J*O<?BKX#.K6W
M]O:-9E]3B(^UQQ?>N8@I&0N/FD7"XQR5!'S$(!X:K!U#*05(R"#P17CUZ+I2
M\CU:%55(^8M%%%8&P4444`%6+*Z-I.7*[XV4I(F<;E/]1P1UP0#CBJ]%--IW
M1,X*<7&6S-6YA$$I"/YD3?-%(!@2+G@__6['(/(J*C3YUDC^PSLJ1DL\3DXV
M.0.#VPVU1STX.0`<N=&C=D=2KJ<,K#!!]#45()>]'9CH5&_W<_B7XKO_`)]G
MY6;@N(?/B*AMCCE'QDHW8_YZ].]$$WG1DE=KJQ5USG!'].X]00:EJM<*T;_:
MHU+,BD.@'+KUX]QV^I'?(A:Z&STU+--DC26,HXRI_#\1Z'WI5970.C!E89!!
MR"*6IV'N06TC\P3',T:C<W9P<X;VS@\=L>F"9ZAGA9RDD9`EC)*YZ,#U4^Q_
MF`><8IT$RSPI*H(##H>JGN#[CH:J6NJ$M-&.DC26,HXRI_#\1Z'WJ*"1PQ@F
M/[U<D'^^N>#]>F?0]L$9GJ&XA:1-\1"SH#Y;'IGT/L>,_P"(!H3Z,&NJ)J*C
MAF6>(.H(Y((/4$'!'X$&I*EJV@T[ZGK_`,*/&/VBW3PQJ$D22VL2KISGY3-$
MH.8_0LBJ.>K*<X)1F/J-?*,<DD,\,\,ACFAD2:*0`$HZ,&5L'(."`<$$<<U]
M%>"O%MOXLT..??&NHPHJWUNHV^7(1U4$D[&()4Y/`P?F#`>U@\1[2/++='D8
MNA[.7-'9G24445VG(<GX_P#!B>,M$2&*2.#4+5S+:S.O!)&#&QQD(W&<="JG
M#;<'YKPZDK)%)%(I*O'(NUT8'!5AV(.01V(K[`KQWXO>"<&3Q7IT<KNQ7^TH
MQ\P"*F!-UR,!55@,C&&^7:Q/)BJ'.N9;HZL-6Y'RO9GD-%%%>4>D%%%%`!11
M10!]@4445]`>&%%%%`!1110`4444`%%%%`!1110`4444`%?+WCK3[32O'VMV
M%A`EO:0S1^5"GW4W0QN0!V&YFP.@'`P`!117+C%^Z.G"?Q#`HHHKR3TPHHHH
M`****`"MFZ)DM[*X<YEFA+2/W9A(ZY/OA1D]^IY)HHJE\$O3]48U-*M-KNU\
MN5O]%]R*U%%%<QVE6TXFO%'"K/P.PRBD_J2?QJU1153W^[\B8;!56/C4[E1P
M#%&Q'OEQGZX`'X"BBB.S_KJ@ENBU1114E%4_)J:*O`EB=G'J5*`'ZX)'Y>@J
MU1152V1$=V%=5\-;ZZL_B%I<%O.T<-\9(;E!]V55AD=<CU#*"#U&2.C$$HK;
M"NU:)GB5^ZD?0U%%%>^>&%%%%`'R3JEK#8:YJMC;)Y=M:W]Q;PIDG;&DK*HR
?>3@`#)YJK117AU?XDO5GLTO@7H%%%%9EA1110!__V9=M
`



#End
