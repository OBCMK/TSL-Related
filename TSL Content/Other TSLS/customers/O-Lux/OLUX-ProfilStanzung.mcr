#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   22.04.2010

/// Dieses TSL erstellt eine rechteckige Stanzung an der Verbindung von Stützen zu anschließenden
/// Schwellen, Rähms und/oder Brüstungsriegeln.
/// Die Auswahl erfolgt über Elemente und die automatische Erkennung aller gültigen T-Verbindungen. 
/// Alternativ können auch zu verbindende Bauteile ausgewählt werden. In diesem Fall wird keine 
/// Prüfung des Bauteiltyps durchgeführt
/// Die Stanzung wird bündig mit der Außenseite der Profilfläche platziert. 
/// Das Werkzeug streckt das aufstoßende Bauteil bis zur Kontaktfläche des durchlaufenden Bauteils.
/// </summary>

/// <remark Lang=de>
/// Auswahlmodus Element: es werden nur vertikale Bauteile mit Bauteilen der Stabart 'Rähm', 'Schwelle' oder
/// Brüstungsriegel verbbunden
/// Auswahlmodus Stäbe: es werden alle Bauteile des Auswahlsatzes verbunden, welche eine lotrechte Verbindung im Kontaktbereich
/// von 10mm zum durchlaufenenden Bauteil ermöglichen
/// </remark>

/// <remark>
/// OLux design copyright applies
/// </remark>

/// <insert=de>
/// Wählen Sie ein oder mehrere Elemente und bestätigen Sie die Eingabe der Eigenschaften.
/// Alternativ kann die Elementwahl mit einer Leerauswahl übergangen werden und das Programm fordert
/// Sie dann auf zu verbindene hsbStäbe zu wählen.
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erstellt eine rechteckige Stanzung an der Verbindung von Stützen zu anschließenden
/// Schwellen, Rähms und/oder Brüstungsriegeln.
/// Die Auswahl erfolgt über Elemente und die automatische Erkennung aller gültigen T-Verbindungen. 
/// Alternativ können auch zu verbindende Bauteile ausgewählt werden. In diesem Fall wird keine 
/// Prüfung des Bauteiltyps durchgeführt
/// Die Stanzung wird bündig mit der Außenseite der Profilfläche platziert. 
/// Das Werkzeug streckt das aufstoßende Bauteil bis zur Kontaktfläche des durchlaufenden Bauteils.
/// </summary>

/// <remark Lang=de>
/// Auswahlmodus Element: es werden nur vertikale Bauteile mit Bauteilen der Stabart 'Rähm', 'Schwelle' oder
/// Brüstungsriegel verbbunden
/// Auswahlmodus Stäbe: es werden alle Bauteile des Auswahlsatzes verbunden, welche eine lotrechte Verbindung im Kontaktbereich
/// von 10mm zum durchlaufenenden Bauteil ermöglichen
/// </remark>

/// <remark>
/// OLux design copyright applies
/// </remark>

/// <insert=de>
/// Wählen Sie ein oder mehrere Elemente und bestätigen Sie die Eingabe der Eigenschaften.
/// Alternativ kann die Elementwahl mit einer Leerauswahl übergangen werden und das Programm fordert
/// Sie dann auf zu verbindene hsbStäbe zu wählen.
/// </insert>

/// History
/// Version 1.0   th@hsbCAD.de   22.04.2010
/// initial

// basics and props
	U(1,"mm");
	double dEps=U(0.1);	
	PropDouble dWidth(0,U(52), T("|Width|"));
	PropDouble dHeight(1,U(4.1), T("|Height|"));
	PropDouble dDepth(2,U(4.1), T("|Depth|"));
	
	PropString sLayerGroup(0, "T", T("|Group, Layername or Zone Character|"));	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
		{
			showDialog();		
		}
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);	

	// collect the entities			
		PrEntity ssE(T("|Select element(s)|"), ElementWallSF());
		if (ssE.go())
			_Element= ssE.elementSet();

		Beam bm[0];
		if (_Element.length()<1)
		{
			PrEntity ssBm(T("|Select beam(s) to connect|"), Beam());
			if (ssBm.go())
				bm= ssBm.beamSet();
		}
		
		
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();		


	// loop elements or take beam selection set
		int nLoop, nMode;
		if (_Element.length()<1)
		{
			nMode=1;
			nLoop=1;
		}
		else
			nLoop = _Element.length();
			
		for(int e=0;e<nLoop;e++)
		{
		// get the beams of each element, else take what we've got
			if (nMode==0)
				bm=_Element[e].beam();
				
		// loop males and females
			for (int i = 0; i < bm.length(); i++)
			{
				// exclude non vertical males in element mode
				if (nMode==0 && !bm[i].vecX().isParallelTo(_Element[e].vecY()))
					continue;
					
				bmAr.setLength(0);	
				bmAr.append(bm[i]);
				
				// filter females
				Beam bmFilter[0];
				bmFilter = bm[i].filterBeamsTConnection(bm, U(10), true) ;
				for (int j = 0; j < bmFilter.length(); j++)
				{
					// allow only for bottom, top plate and sill
					if (_Element.length()>0 && (bmFilter[j].type() != 24 && bmFilter[j].type() != 25 && bmFilter[j].type() != 28))
						continue;
					bmAr.setLength(2);
					bmAr[1]=bmFilter[j];	
					// create new instance	
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
				}	
			}// next i			
		}	
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// compute ref
	Body bdInt(_Pt0,_Pt0+_X0*_Beam[1].dD(_X0)*2,U(10));
	bdInt.intersectWith(_Beam[1].realBody());
	Point3d ptInt[0];
	ptInt = bdInt.extremeVertices(_X0);
	if (ptInt.length()<2 || !_X0.isPerpendicularTo(_X1))
	{
		eraseInstance();
		return;	
	}
	
	Point3d ptRef = _Pt0-_X0 * _X0.dotProduct(_Pt0-ptInt[0]);
	Point3d ptRef2 = _Pt0 + _Z1*_Beam[1].dD(_Z1);
	ptRef2.vis(3);
	
// vectors
	Vector3d vx,vy,vz;
	vz =_Z1;
	vy = _X1;
	vx = vy.crossProduct(vz);
	
	vx.vis(ptRef,1);
	vy.vis(ptRef,3);
	vz.vis(ptRef,150);
	


// add tooling
	// cut
	_Beam[0].addTool(Cut(ptRef,_X0),1);
	
	// beamcut
	BeamCut bc1(ptRef2+vx*.5*_Beam[1].dD(vx), vx,vy,vz,dDepth*2,dWidth,2*dHeight,0,0,0);
	bc1.cuttingBody().vis(6);
	_Beam[1].addTool(bc1);

	BeamCut bc2(ptRef2-vx*.5*_Beam[1].dD(vx), vx,vy,vz,dDepth*2,dWidth,2*dHeight,0,0,0);
	bc2.cuttingBody().vis(6);
	_Beam[1].addTool(bc2);

// display
	Display dp(253);
	Point3d ptDp = ptRef-_X0*.5*dHeight;
	PLine pl(ptDp+vx*.5*_Beam[1].dD(vx),ptDp-vx*.5*_Beam[1].dD(vx));
	dp.draw(pl);

	PLine pl2(vy);
	pl2.createRectangle(LineSeg(ptDp-.5*(vy*dWidth+vz*dHeight),ptDp+.5*(vy*dWidth+vz*dHeight)),vy,vz);
	dp.draw(pl2);
		
// assignment
	if (sLayerGroup != "")
	{
		Entity ent = _Beam[0]; // assign your entity here
		// find group name
		int bFound;
		Group grAll[] = Group().allExistingGroups();
		for (int i=0;i<grAll.length();i++)
			if (grAll[i].name() == sLayerGroup)
			{
				bFound=true;
				grAll[i].addEntity(_ThisInst,TRUE,0,'T');
				break;	
			}
	
		// no valid groupname found, assuming it is a layername
		if (!bFound)
		{
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	
		// group assignment via entity
			String sGroupChars[] = {	'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
			}
		// create a new layer and/or assign it to it
			else
				assignToLayer(sLayerGroup);
		}
	}	
	
#End
#BeginThumbnail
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
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`4)]$TJY\PRZ=:LTN=[^4H8D]3
MNZY]^M9=QX&T.>,+'!+;D'.Z*4DGV^;(KHZ*`.'F^'$+3,8-2=(NRO"'(_$$
M?RK)F\`:Q%"SHUK,PZ1I(03_`-]`#]:].HH`\>N?#&MVFWS--G;=G'E`2=/7
M;G'XUFS036TS0SQ/%*O5)%*D=^AKW.B@#PBBO9)O#VCSPM$^F6H5NI2,(?S7
M!%%`&G1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`45L2:?:CK,B-_==MK#Z@\TR3195SC-`&515Q]-G3MFH6MIEZH
M:`(:*4HPZJ124`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M!W9D5U*L`RD8((R"*B^RVO\`#"L9]8OD/YK@U3VSK]VXS_UT0'\L8I?,NEXV
MQ/\`[6XKG\,'^=`%LVB=$GF0>F0WZL":C:RD/22%@.@:,@GZD']<?A40NW'+
M02J/7`/Z`DTX7\(^\^S_`*Z`IGZ9ZT`,>P;JUJK#TBDR?_'@O\ZJR:=%T>"9
M&[#RRWZKD5J1W"R*&1PRGH0<BI!-[T`<ZVFV[.%6>/>3C;N`;/ICKGVJ.31I
M5Z9KIS(KJ58!E(P01D$5%]EM?X8Q'Z^42F?KMQF@#E'TZ=>V:A:VE7JAKL#:
M*>%N)E7LORMC\6!/ZTQK.4\[K=_]G84S^.3C\J`..*L.H(I*ZM[!OXK4-GIY
M4@/Y[MO]:JR:=%T:&96[CRF;'XJ"/UH`YZBM<Z9;R/MBGB=CT57!)K/O(H[1
MBADW..H'./K0!!16BNCRR1QR1R(0ZAOFR,9J)]+NTW?NMP'<,.:`*=%2/!-$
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
M?FW9_P"^LU+10!'BY7A9U(]7CR?T('Z4HGN%Y:%2/1),G]0!^M/HH`07I7[\
M4J>GR[L_]\YHI:*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HKQZS^+VI11%;O3K>>3=D,C&,`>F.?
M>N@L?BWI$S1)=VES;EE_>/@,JG';')&>.E`'H-%<U9>/O#5[OV:G'%LQGSP8
M\Y],]>E;5MJEA>6ZSV]Y!+$V=KK("#@X_I0!;HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@#Y9HHHH`****`-2V\2:W:7"SPZK=B1<X
MW2EAR,=#D5M67Q*\2VF_?=1W.[&//C!VX],8_P`BN1HH`](MOB_?QVZK<:9!
M-*,[G60H#SZ8./SKHK/XL:%/*4GANK9`N0[H&!/IA<G_`/57BM%`'T)9^.O#
M5Y$9%U6&(!MN)CY9_(]N:VH;ZTN(XY(;F&19`&0JX.X'IBOF&G([Q2+)&[(Z
MD,K*<$$="#0!]245\X6?BG7;&4RP:K=!RNT[Y"XQ]&R.U;5G\3?$MK$4:>&X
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
:4444`%%%%`!1110`4444`%%%%`!1110!_]E0
`

#End
