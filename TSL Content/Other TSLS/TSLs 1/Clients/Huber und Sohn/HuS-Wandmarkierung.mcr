#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   30.11.2009
/// Markierung nun auch auf Elemente außerhalb der betroffenen Etagengruppe möglich

/// Diese TSL fügt Elementmarkierungen an allen existierenden Eck- und T-Verbindungen ein.
/// Zeichnungsungenauigkeiten bis zu 1mm werden toleriert. Die Markierung erfolgt in der 
/// ersten Zone bei welcher eine Verschneidung vorliegt. Sollte die Konstruktion noch nicht
/// berechnet sein, so wird als Markierungsebene die erste Zone verwendet.
/// Es wird für jede mögliche Element/Element-Verbindung eine eigene TSL-Instanz eingefügt.


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Diese TSL fügt Elementmarkierungen an allen existierenden Eck- und T-Verbindungen ein.
/// Zeichnungsungenauigkeiten bis zu 1mm werden toleriert. Die Markierung erfolgt in der 
/// ersten Zone bei welcher eine Verschneidung vorliegt. Sollte die Konstruktion noch nicht
/// berechnet sein, so wird als Markierungsebene die erste Zone verwendet.
/// Es wird für jede mögliche Element/Element-Verbindung eine eigene TSL-Instanz eingefügt.
/// </summary>

/// <insert Lang=de>
/// Wählen Sie alle Elemente, welche eine Markierung auslösen sollen oder bestätigen Sie das automatische
/// Einfügen für alle Elemente der aktuellen Gruppe.
/// </insert>




/// History
/// Version 1.1   th@hsbCAD.de   30.11.2009
/// Markierung nun auch auf Elemente außerhalb der betroffenen Etagengruppe möglich
/// Version 1.0   th@hsbCAD.de   18.11.2009
/// initial

// basics and prop
	U(1,"mm");
	double dEps = U(0.1);
	int nToolingIndex = 1122;
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		//showDialog();
		PrEntity ssE(T("|Select elements|") + ", " + T("|<Enter> to select all Elements of current group|"), ElementWallSF());
		Element el[0];
		if (ssE.go())
			_Element = ssE.elementSet(); 
		
		// collect elements from current group
		if (_Element.length()<1)
		{
			Group gr =_kCurrentGroup;	
			Group grFloor = gr.namePart(0) + "\\" + gr.namePart(1);
			Group grEl[]=grFloor.subGroups(false);
			for (int e=0;e<grEl.length();e++)
			{
				Element el = grEl[e].elementLinked();
				if (el.bIsValid())
					_Element.append(el);					
			}
		}
		
		if(_Element.length()<1)
		{
			reportNotice(TN("|No valid elements found.|"));	
			eraseInstance();
			return;
		}	
		
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();
	
		for (int e = 0;e<_Element.length();e++)
		{
			entAr[0] =_Element[e];
			ptAr[0] = _Element[e].ptOrg();
		// create tsl
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
		}	
		eraseInstance();
		return;	
	}
// end on insert_______________________________________________________________________________________________

// this script has various modes
	// Mode = 0	insert mode, collects all possible connections and creates instances for each of them
	// Mode = 1  connection mode, requires 2 elements to be present and tests for a valid connection
	int nMode = _Map.getInt("Mode");




// Mode 0
	if (nMode ==0)
	{	
	// declare standards
		if (_Element.length() < 1)
		{
			eraseInstance();
			return;
		}
		
		ElementWall el = (ElementWall)_Element[0];
		Point3d ptOrg;
		Vector3d vx,vy,vz;
		ptOrg = el.ptOrg();	
		vx=el.vecX();
		vy=el.vecY();
		vz=el.vecZ();
		
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);
		
		
	
	// get the floor group
		Group grFloor = el.elementGroup().namePart(0) + "\\" + el.elementGroup().namePart(1);
	
		
	// collect connected elements, don't use the getConnectedElements as the customer wants to snap also to walls with a tolerance of 1mm
		PLine plThis = el.plOutlineWall();
		CoordSys cs;
		LineSeg lsMinMax = el.segmentMinMax();
		double dL = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		cs.setToAlignCoordSys(lsMinMax.ptMid(),vx,vy,vz,lsMinMax.ptMid(),vx* (dL+U(2))/dL,vy,vz);
		plThis.transformBy(cs);
		PlaneProfile ppThis(plThis);
		
	// cut the middle part out to avoid inacurate t-connections
		plThis = el.plOutlineWall();	
		cs.setToAlignCoordSys(lsMinMax.ptMid(),vx,vy,vz,lsMinMax.ptMid(),vx* dL/(dL+U(2)),vy,vz*1.1);
		plThis.transformBy(cs);
		PlaneProfile ppCut(plThis);
		ppThis.subtractProfile(ppCut);
		ppThis.vis(1);
	
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[2];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		mapTsl.setInt("Mode",1);
		entAr[0] = el;
		String sScriptname = scriptName();
		
	// loop all elements of this floor
		Group grEl[0];
		grEl=Group().allExistingGroups();//grFloor.subGroups(false);
		
		for (int g= 0;g<grEl.length();g++)
		{
			Element elOther = grEl[g].elementLinked();
			if (elOther.bIsValid() && elOther.bIsKindOf(ElementWall()) && elOther!=el && (!elOther.vecX().isParallelTo(vx)))
			{
				PlaneProfile ppOther(elOther.plOutlineWall());
				ppOther.intersectWith(ppThis);
				if (ppOther.area() > pow(dEps,2))
				{
					entAr[1] =elOther;
				// create tsl
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance			
				}
			}	
		}	
		eraseInstance();
		return;
	}
// end Mode 0


// mode 1
	else if(nMode == 1)
	{
	// declare standards
		if (_Element.length() < 2)
		{
			eraseInstance();
			return;
		}
		
		Element el[0];
		Point3d ptOrg[0];
		Vector3d vx[0],vy[0],vz[0];		
		
		for (int e= 0;e<_Element.length();e++)
		{
			el.append(_Element[e]);	
			
			ptOrg.append(el[e].ptOrg());	
			vx.append(el[e].vecX());
			vy.append(el[e].vecY());
			vz.append(el[e].vecZ());
			
			vx[e].vis(ptOrg[e], e);
			vy[e].vis(ptOrg[e], 3);
			vz[e].vis(ptOrg[e], 150);
		}
	
	// assign
		assignToElementGroup(el[1], TRUE,0, 'E');	 
	
		
	// invalidate mitre connections
		PLine plThis = el[0].plOutlineWall();			
		PLine plOther = el[1].plOutlineWall();		
		Point3d ptThis[] = plThis.vertexPoints(true);
		Point3d ptOther[] = plOther.vertexPoints(true);
		int nThisOnOther, nOtherOnThis;
		for (int i=0;i<ptThis.length();i++)
			if (plOther.isOn(ptThis[i]))
				nThisOnOther++;
		for (int i=0;i<ptOther.length();i++)
			if (plThis.isOn(ptOther[i]))
				nOtherOnThis++;		
		if (nOtherOnThis > 1 && nOtherOnThis==nThisOnOther)
		{
			eraseInstance();
			return;	
		}
		
	// get connection area
		CoordSys cs;
		LineSeg lsMinMax = el[0].segmentMinMax();
		double dL = abs(vx[0].dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		cs.setToAlignCoordSys(lsMinMax.ptMid(),vx[0],vy[0],vz[0],lsMinMax.ptMid(),vx[0]* (dL+U(2))/dL,vy[0],vz[0]);
		plThis.transformBy(cs);
		PlaneProfile ppThis(plThis);
		//ppThis.vis(1);
		PlaneProfile ppOther(plOther);
		ppOther.intersectWith(ppThis);
		
	// connection failed	
		if (ppOther.area()< pow(dEps,2))
		{
			reportNotice("\n" + scriptName() + " " + T("|failed to connect|") + el[0].number() + "/" + el[1].number());
			eraseInstance();
			return;	
		}
		
		ppOther.vis(3);

	// set _Pt0
		_Pt0 = ppOther.extentInDir(vx[0]).ptMid();
		_Pt0 = plOther.closestPointTo(_Pt0);
		_Pt0 = _Pt0 - vy[0]*vy[0].dotProduct(ptOrg[0]-_Pt0);

	// declare connection direction and normal
		Vector3d vzC, vzNormal;
		vzC = vx[0];
		if (vzC.dotProduct(_Pt0-lsMinMax.ptMid())<0)
			vzC*=-1;
		vzC.vis(_Pt0,2);	
	
	
	// now start the real job: do the marking
	// identify contacting zone
		int nSide =1;
		if (vzC.dotProduct(vz[1])>0)
			nSide*=-1;
	
	// collect sheets
		_Sheet = el[1].sheet();
		
	// find marking points
		Point3d ptMark[0];	
		ptMark.append(Line(ptOrg[0]+vz[0]*el[0].dPosZOutlineFront(),vx[0]).intersect(Plane(_Pt0,vz[1]),0));
		ptMark.append(Line(ptOrg[0]+vz[0]*el[0].dPosZOutlineBack(),vx[0]).intersect(Plane(_Pt0,vz[1]),0));	
		ptMark[0].vis(1);
		ptMark[1].vis(2);	
	
	// build an intersection test body for each marking spot
		Point3d ptBase = el[1].zone(nSide).ptOrg();
		double dDSide = abs(vz[1].dotProduct(_Pt0-ptBase));
		ptBase.vis(53);
		double dX=U(10), dY=U(20000), dZ=dDSide*2;	
	
		// loop left and right marking point
		for(int lr=0;lr<2;lr++)
		{
			// skip if snapped marking point is very closed to one of the outline vertices
			Point3d ptSnap = plOther.closestPointTo(ptMark[lr]);
			int bSkip;
			for(int i=0;i<ptOther.length();i++)
				if (Vector3d(ptOther[i]-ptSnap).length()<dEps)
					bSkip=true;
			if (bSkip) continue;
			
			
			Body bdTest(ptMark[lr], vx[1],vy[0], vx[0], dX, dY,dZ,0,1,0);
			//bdTest.vis(6);
			
		// start from outside of element to detect intersecting zone
		// if this fails mark on zone 0
			for(int i=5;i>-1;i--)
			{
				int nZn = i*nSide;
				// filter the sheets of this zone and build one body of it
				Body bdZn;
				if (i>0)
					for(int s=0;s<_Sheet.length();s++)	
					{
						if (_Sheet[s].myZoneIndex()==nZn)
							bdZn.addPart(Body(_Sheet[s].plEnvelope(), el[1].zone(nZn).vecZ()*el[1].zone(nZn).dH(),1));	
						
					}
				else
				{
					// make sure the test body intersects the zone
					bdTest.transformBy(vzC*U(1));
					bdZn = Body(el[1].plEnvelope(),vz[1]*el[1].dBeamWidth(),-1);
					
					// override marking zone
					nZn=nSide;
					//bdZn.vis(40);	
				}
				
				// test for intersection
				bdZn.intersectWith(bdTest);
				if (bdZn.volume()> pow(dEps,3))
				{
					bdZn.vis(nZn);
					
					// add the markerline
					Point3d ptFrom, ptTo;
					Point3d ptExtremes[] = bdZn.extremeVertices(vy[1]);
					ptFrom = ptMark[lr] - vy[1]*vy[1].dotProduct(ptMark[lr]-ptExtremes[0]) ;
					ptFrom.vis(3);
					ptTo = ptMark[lr] - vy[1]*vy[1].dotProduct(ptMark[lr]-ptExtremes[1]) ;
					ptTo.vis(4);
						
					ElemMarker elMark(nZn, ptFrom,ptTo,nToolingIndex);
					el[1].addTool(elMark);
					break;
				}
			}
		}
	
	
		
	// Display
	/*
		Display dp(3);
		dp.draw(ppOther);	
		dp.textHeight(U(10));
		dp.draw(scriptName(),_Pt0,_XW,_YW,0,0);	*/		
	}	


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$U`9`#`2(``A$!`Q$!_\0`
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHJ*XF6WMI9G("QH6.?84`2T5S:>+K=H@Y@=2>JD\B@>,+7)'V6?IQ
MTJ>>/<?*^QTE%<VOBZU,>?)D#9Y!':AO%]J%!6"4D]L<CZT<\>X<K.DHKEQX
MRB+`&QE`/4[QQ2R^+T0J([3?ZG?@#]*7M(]Q\K.GHKCV\87&X;;-,8.<M_*E
M'C"??S9Q[>,?.<TO:P[AR2.OHKE6\8D-Q9$KC_GISG\J5?&4>U=]C+N[X84_
M:1[ARLZFBN9/C*`-@6-P1ZY7_&A?&,!E(-G,$[,2/Y4>TCW%ROL=-17(W?C&
M4.OV2S!3N93S^AJ4>,EXS8O[X<<4>TCW'RLZFBN</BVV63!B<KUR.WM]:>/%
MMCOVF.4#UVY%/GCW%RLZ"BN:'C*T\TJ;6XV=FP.?PS1-XP@5/W5I*[>A(`HY
MX]PY6=+17*IXR!7Y[)D/LP;_``IG_"8R#_ER_P#'^E+VD>X^5G6T5R3^,F'$
M=B3_`+SXIT'C'*'S[(ANVQN#1[2/<.5G5T5RQ\9)GBPDQ[R"HCXPD:4K]CVQ
M$8#!\L#ZT>TCW#E9UU%<%HOB:>PN#I]VS21/(?(GDY/)Z'GC^E;NL+?WMFD=
MK<B"8,)(RC`!R.@/)R/\\U,:JE'F7W%RI<LN5O3N=!17%6WC6X3=;7=C_I4?
M#@-M&?;K4LWC&X*KY%BJG^+>^?Y8I^UC;<EPDG8["BN2'C!RH+6A4]P#G'O_
M`/6H/C%MHQ;$MCH1@?GFG[2/<7*SK:*Y*+QB2Y,MH0O8*?\`&GMXR&#LL&X]
M9`,_I1[2/<.5G545QG_"97?F$_88_+[#><TK>,;K=\MG'M]R<TO:Q[AR,[*B
MN%_X2S5-ZG9#@9RI7@_K4Z>,+P2+OLXF3N`V#^%'M8CY&=G17++XQ3^*PD_!
MQ0/&2;@/L$@7N=XR*?M(]Q<K.IHKEO\`A+U)S]F91_=.#^N:L1>(T>$RF:)<
M<F-@0?H*.>/<7*SH:*Y<>*U60@KN4CJ%X!_.A/%R8^:W;/IT_7)H]I'N/E?8
MZBBN8;QA$%)6SDSV!84P^,ANPM@Y7N3(*/:1[AROL=517+R>,4508[)F)/(+
M@8_2KNCZ^=5NGA^R^5M7=DOG^E-3BW9,7*S;HHHJA!5'6$1]'O%<@+Y39/X5
M>JIJ8!TVX!^Z4(/T[T,#S:/[B\=J?38_N#Z4ZO.9TA1110,****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***.U`%'4\?9T_P!\?UJ,#&/:
MI=2YM@?1@:BSQ7.G:K)>GZ_Y'3-7H0?FU^7^868`OY/]VM*LVSS_`&@_ILYK
M2JJ%^5W[O\R<1;F5NR_(****V,`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`*W_"61?S<#;LQD]<^G\_RK`KIO"Q'EX"\B4_-]5_^M6M'XT1/X3JZ***
M[#`*JZAL%A*9#A%7+?2K55-2B6;3;B-\[3&<X.#TH`\W3&WY<[>V>N*=3579
M\O/''(Q3J\][G2%%%%(84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4A&1BEHH`QKM)8%,3$M&6W(2>GM4DD?F1!<_C5G4A_H;?45"/NUR
M1@E4E'R7ZG;.HW2A):.[_0CT\M]M8/U"\^]:U9EKQJ)Q_<K3K6@K1MYLRQ,N
M:2EW2"BBBMCG"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KI?"R1JC2E
MOF,H3;^'!_4US5=-X4*MOCQAE?>3Z\8']:UH_&1/X3JZ***[#`*KWIVV,Y&/
M]6>OTJQ4%X,V<HR!\O?I0!YO+_KY,?WC_.FTK'=(Y/7)I*\][G2%%%%(8444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444A&5(H`J:B?\`
M0VP>XJ`$*H["H[M);>(Q$EH6/RD]1[4YHQ)'M-<D6W4D[:V7ZG9.,8TH*^EW
M^@ZU*#43O#8\OC!`Y_*M"4AF7RBR*.H)!)_2LJR#+?%7Y(4X-:E>K@:<94N:
M2UNSS\;-QJ*,7I9`23@`XY[5$4GWDB?Y/3:,_G4M%=?L:?8X_:S[C[3RDG!N
MS))$!RJ$`D_X4^>2%YLP1M''_=+Y/YXJ&BCV-/L'M9]R0/&)@=CF+NI;D_B!
M5J2]MFX%A&J@8&';/XU1HH]C3[![6?<F\U,C$"X'8L>?UISO9E"5BG63M^]&
MW\MN?UJO13]C3[![6?<&Y48R&`ZY[TBB3<.=P&=Q_E2U:M)4CBN5=5.^/`)Z
MYR.GYY_"LZE*"@VD73J2<DFR&BBBO-.T****`"BBB@`KIO"`8O<$CY!C!]ZY
MFNA\)7BK>26C+\S+N5O3U%:T?C(GL=A111788!4%X/\`1)<=ES^53U!>?\><
MW&?D.*`/-,EF9B,$DDC\:6D7C(!SR>?6EKSWN=*"BBBD,****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`***"0H)/04`4=3_`./=?]\?UJ,?
M=IVH,KPQ,IR"W&*;D`<URPUJS^7Y'545J-->OYC(?^0@/]VM&LV#_D(_\!K2
MKU<N=Z+]7^9P9@K5%_A7Y!1117><`4444`%%%%`!1110`5-;QQ.)C(&W)'N7
M'KD#^M0UL:!!%</.DZ9B*@,W]W@G^GZ5%17@T73^)&711]**\@]$****`"BB
MB@`K?\(",ZA<Y3]X(QM;T&>?Z5@5T'A%E^W7"E?F\L$'/OS_`#K2E\:(G\)V
M-%%%=I@%5[X@6%P6Q@1MU^E6*J:D%.F7*L,J8V!'U%`'G"@`84Y'8X[4M(%*
M?(>HXI:\]G2%%%%(84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4A`*D$<'J*6B@#(O+8VVPHQ\LMPI[&GO&)$P?PQ4NJ#,<>>F[FF#I7)
M",>><4NWY'95G-PIS;UU_,BLU*7I5CG"\&M.L^U'^GR'T6M"O8R]6HV7=_F>
M9CVY5;OLOR"BBBNTX@HHHH`****`"BBB@`K7TR%SI5[(SE8R,#'<@'_$#\:R
M*O6NH""QGLW!VR_,A!Z-C'\OY5G5^!FE/XD5:***\D]`****`"BBB@`K=\)G
M&J2#!_U1Y`]Q6%6YX2=AJTJ`'88<G'8YX_K6E+XT3/8[6BBBNTYPJK?J7LG0
M=6POYFK55=0`^Q2;@=HQD#K^'O0!YW,B1SR)&245B`33*:GW1BG5Y[W.E!11
M12&%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%(2%!)/`I
M::Z!T*,/E(P12=[:`K7U*6HL&MXV4Y&\8(IA(`Y-17D$ENH57+0%A@$_=-/=
M`Z%3TKFA?GFVM=#LJJ*IP2>FH6W_`"$&_P!S_"M"LRR#)?%6Y.SK6G7KX#^&
M_7_(\S'*TTO+_,****[3B"BBB@`HHHH`****`"I(V0)(C)EB`5;'3!_^O4=3
M6[H([A&3+%%96'\)#?R.?T%95OX;-*7QH;1117E'H!1110`4444`%=)X/9//
MNUXW[4('MS7-UT'@^$-?W4V?N1JN/J3_`(5I2^-$3^$[&BBBNTP"JFI1>=IT
M\>"04.<'M5NJ]Z2MC.5."(VP1]*`/-C&8G,9ZJ<44^4$3R`C!#'(/UIE>>]S
MI04444AA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1136
M<1J68X`&30W;5@E=V14U/_CV'KO&*C'2EOY4ELT=#E=X_K3"ZHN6.*YHM>UF
M_0ZIQ?L8*W?]!(/^0AQ_<YK0K/AQ_:"Y_N<8K0KUL#_#?K_D>;C?BCZ?YA11
M17:<84444`%%%%`!1110`4L;NDCA`2KIM<CL,@_S`I*ADFEBGC2(G$I"O[CK
M_3]*RK?PV:4_C1:HHHKRCT`HHHH`****`"M[PC)C4YX]QPT.['T/_P!>L&MW
MPHP&I.#U*<<5I2^-$3V.THHHKM,`JM?DK8S;3M^7!/H.YJS534?^/"49QT_G
M0!P%XB1WTR)G:'(YJ"K.H+LU*Y&&7]XW#')ZU6KSY;G2M@HHHI#"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"D(!!!''I2T4`95_:+"`\
M9VJS<KVI=H>/##@U-JG%LI`_C'\C42?<%<D(Q52<4M-/U.RK.3I4Y-ZZ_H0V
MJ&._52<@`X^E:M9T>%U%/=36C7KX"WLVEW_1'FXYMSBWU7ZL****[CA"BBB@
M`HHHH`****`"HG8)/#GN2/TJ6F-`9I8V_AB^<_R'\ZRK?PV:4OC1/1117E'H
M!1110`4444`%;_A:T8WHNV;"`-&`#U;`//X5@5TGA-B6F0?+WW?AVK2E\:(G
M\)UM%5=.M9;*PBMYKE[F1`=TK]6YS5JNTP"JFIL5T^;;UVX'M5NJNH_\@VYZ
M_P"J8<#/:@#SN9B]Q(QSDL2<]>M,I%)89)Y/4TM>>SI"BBBD,****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*.E%%`&?>S1S69:-L[6%1EU
MC0%C3]3MU\OSE`5APV.]-"AH\,`>*Y(\RJR[V7ZG;/D]C"U[7?Z#$P=0B(/8
M_P`C6E65!&8[^)<Y7G'MP:U:];+[\DK]_P!$>;C[<T+=OU84445WG`%%%%`!
M1110`4444`%-WLLZ*,[6!!_2G4T,1.JYX(/%95_X;-*7QHFHHHKRCT`HHHH`
M****`"NC\(DK/-E<(PP&/<^GY<USE=-X4N`7:`CE<D''KC_`_G6M'XR)_"=7
M111788!4%X2ME.58*0A.2,@<5/4%XN^RF0('RA&TG`/'2@#S0/O^?`&[G`I:
M;']Q?I3J\][G2@HHHI#"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBD)`4D]!0!5U($V;8[$5`.E+>SI/9@HW&\`C\Z8\BQ@;CUKE4E[
M23OI9?J=4HR]E"-M;O\`02,9U&/MA36C69$"]^NU@#MX.,U?>*<IM$JJW][9
M_P#7KT,'6A",D^_Z(X\92E)PMV_5DE%5C;7>.+H?B@H6"\Q\UROX)TKK^M0.
M3V$RS158VER00;ML'T4416MS&>;K<OH5S1]:@'U>19HJL]M=%]RW6!Z;:5HK
MTC"RQCWV\T_K4!>PF6**K>3>KTG1OJO2EBM[K>&EN,X[*,"E]:@/V$RQ2>47
M=9"1A#TSSD@U";>ZW_\`'R-G^X,U)'!(C@M*7P,8*BHJ8B$H-(J%&49)LGHH
MHKA.L****`"BBB@`K=\+QG[8\HZH57'US_A6%6SX<)6]<DX3"Y^NX?\`UZTI
M?&B9_"=Q1117:<X5!=L4LYF49(0G'X5/5>^&;"X'_3-N^.WK0!YW<F+[5)Y`
M`BW?+@Y&*BI!CMTI:\][G2@HHHI#"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@#+U"V2/$J?+EAE1TSZTI567!&14NIY\A/3>*9VK
MEC%<\E;30ZJDY.G"5]=2*RB":A@$X"D\UK5FVO\`R$6_ZYUI5I122=NY.(;;
MC?L%%%%;'.%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!6SX;#&]?!&TJ
M`5)Z_,/Z`UC5K^&B/[852."I/Y5=/XT3/8[JBBBNXYPJIJ<JPZ7=2-@@1-P?
MI5NJ&LN(]&O&89'E,",^HQ2>P+<\[0Y0?2G5'#_JU^E25P,Z@HHHI`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%(QV@GT]*6B@#+O+I+
MBU78<-O&0>U(\@C3+=/:GZE`BA9@,,6`/O1@$<URP4N>=WKH=E5P]G"RTU&V
M;!K\E3P4_.M2LJU`CO\`:OW2,FM45>'^#7N_S,\3;G5MK+\@HHHK<YPHHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`*W?"0SJDI](C_,5A5N^$G(U65,X#
M0DXQU((K2E\:)G\)VE%%%=ISA534UW:7=#8'_=-\I[\5;JKJ*NVFW*QC+&)@
M`?I28'FL7^K%/ID0(7!I]<#W.E!1112&%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%!X![T`4M3_P"/8''`85$.E-O+D36KH04=6&4-
M([F./<!G':N2,DZDVMM/U.RI"2I0BUK=_H$/&HIG^[Q6J*R('62^B(/\-:XJ
M\.TXNW=D8I-.*>]D%%%%=!S!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`5N>$QC57;J/**].AR#_`$-8=;/A9PNM8Q]Z)A_(_P!*TI?&B9['<4445VG.
M%5K_`'_V=<^7]_RFVY]<59J&[!:SF"]2AQ^5`'F2@@8;[W>G4^90MQ(`<@,<
M'\:97GO<Z4%%%%(84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`9^IP)Y8F`PP(!QW%-`!7%3:E_QYGZBH1]T5S15JLEZ?J=,VW1@W
MW?Z$44834(=@QG.1^%:]9NT+<6T@;+%V7;Z#`_Q_2M*KI:.2\_T1-;6,'Y?J
MPHHHK8P"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K6\,<:XG/\`RS8?
MRK)K:\+VPEU83%N85)`]2>*NG\:)GL=O1117<<X5#=#-I,,X^0\YQVJ:JU^-
MVGW`QG,;<?A0!P&HPB"_E0'(R&X[9&<?K5:GSN\EQ(TA!<L<D=*97GRW9TK8
M****0PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H/`..:
M**`,NZNA-:NA4I(I&5--WOY`<+SC.*GU&WC,)EQAUQR.]1Q_ZM?H*Y(J7M9*
M6]E^IV3</8Q<5I=_DB"*427<&,]>E;0Z5CJ@&H1;1R3DUL"KH)J4KN^WY(G$
MN+A!Q5E9_FPHHHKH.4****`"BBB@`HHHH`****`"BBB@`HHHH`****`"MOPL
M`-6).?N$`_TK$K>\*L/MSICJ`<_3/^-:4OC1,_A.SHHHKM.<*KWJL]E,JN$)
M0X8]JL5'.C2V\D:$*S*0"1G!Q0!Y@G"C/I3JZ`>#KHJ2U_'N]!'Q_.F#P9>9
MP;^,#U$9_P`:Y/8R-^=&%16]_P`(;=[!_IL8;.#\F1CU^M/'@ZX\L8O4#^A3
M(_G2]C(.='/45T'_``AUV"?].B([?NS_`(U'+X1U!&'E7-NXSSN4KQ^M'L9A
MSHPZ*W?^$1OB!_I$8/?Y>GZTU?".H[B'N(`HZ$`DG\*/8S#G1B45OIX/O#]^
M\A7Z(3_6HV\(:EG`NK8@=\$9H]C,.=&)16R/"&IEL-<0!<=1D_TIH\)ZHS,/
M,A4`\$GK^E'L9!SHR**VAX1U+G]_;]>,DGC\J5/"&HDJ'NK=1W(!./Y4>QF'
M.C$HK5N?"FK0J/):&?/]WY2/SIP\(ZIM!\Z'<1R"QP/;.*7LI!SHR**U6\):
ML%&'@)'^V?\`"I;?PEJ3_P"NG@B'L"Q_I1[*0<Z,6BMH^$=3\X*)[?R_[^#_
M`"J=?!UQMYO%4YY^7/Y4_8R#G1SU%;LO@V]`!BO8V.>C*1@4H\&7G&=1C''/
M[K//YT>QD'M$8-%=!_PAMV#Q?PX]?)/^-,7PA?A3NNX"PZ80X/ZT>QF'.CE]
M1.VS<>I`_6JZ<1K]*ZBZ\%ZG/;E1/:AL_=RV/SQ_2G1>!;O9B2^A!&,80G_"
ML/J]3VKE;HOU-_;0]BHWUN_T.37`U"'/O6J*VH_`<JW,4KWZ,J'D"/!_/-7E
M\(X;+7)9?0#!'X__`%JJGAZB<KK=_H34K0E&*71?JSEZ*Z0^$I0P_P!(!4=<
M#D_2FKX3N,,&E7=C@]!FM?8S[&7/$YVBMZ#PI>E_W[Q*O^RQ/]*L#P@W_/V/
MIMI*E/L'/$YFBNM'A6+[.J$_O.\@8Y_+I4:^#T#'=>,1VP@%/V,@]HCEJ*ZE
M_!T?FJ4O7$?\09`3^!J/_A#GW-_IPVY^7]UDX_.CV,PYXG-45OKX1O?,(:YA
M"8X8`YS]*D@\*2@-]I?GG`B(_/GK]./K2]E/L'/$YRBMR3PK?"0>6R-&3U)P
M0/I4X\*2^:/WI\O/0@`X_,T>RGV#GB<Y171OX2G,BF.=!'GD/U`_"F_\(A=;
MS_I<07_=)-'LI]@YXG/45T8\'SE"3>H&YX\K(_/-)9^$)F+&\N0@!P!$,D^^
M31[*8<\3G:VO#$VW4A!C!?Y@V/0=/I5E_!TX'[N]C//1HR/ZU=TGPXUA>B>:
M9)=H^7"D8/KUJX4Y*28I231T-%%%=1B%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!__
!V5%`
`


#End
