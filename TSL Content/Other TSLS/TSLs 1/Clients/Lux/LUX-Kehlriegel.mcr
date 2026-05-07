#Version 7
#BeginDescription
Version 1.4    23.11.2006   HemmeterM@LUXHAUS.de
  -Gruppenzugehörigkeit abgeändert
Version 1.3    27.07.2006   th@hsbCAD.de
   - Label 'N' fest integriert
Version 1.2    29.06.2006   th@hsbCAD.de
    - Gruppenname korrigiert
Version 1.1    07.06.2006   HemmeterM@LuxHaus.de
  - Gruppenbezeichnung 01 DG abgeändert
Version 1.0    19.05.2006   th@hsbCAD.de
   - erzeugt Kehlriegel zwischen zwei Pfetten über einer Sparrenauswahl





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropDouble dHeight(1, U(200), T("Height"));
	PropDouble dWidth(2, U(60), T("Width"));		

	String sArConnect[] = {"Kontakt", "BMF Balkenschuh"};
	PropString sConnect(0, sArConnect, "Verbindung");
		
	PropInt nColor (0,5,T("Color"));
	
// bOnInsert
	if(_bOnInsert)
	{	
		Beam bm[0];
		showDialog();		
		PrEntity ssE(T("Select 2 plates"), Beam());
  		if (ssE.go()) 
   		bm = ssE.beamSet();
		for (int i = 0; i < bm.length(); i++)
			_Map.setEntity("bmPlate"+i, bm[i]);

		PrEntity ssE2(T("Select rafters"), Beam());
  		if (ssE2.go()) 
   		bm = ssE2.beamSet();
		for (int i = 0; i < bm.length(); i++)
			_Map.setEntity("bmRafter"+i, bm[i]);	


		return;
	}	// end on insert
	
	
// query beam as entity from map
	Beam bmRafter[0], bmPlate[0];
	Entity ent;
	for (int i = 0; i < _Map.length(); i++)
	{
		if (_Map.hasEntity("bmPlate"+i))
		{	
			ent = _Map.getEntity("bmPlate"+i);
			bmPlate.append((Beam)ent);
		}
		if (_Map.hasEntity("bmRafter"+i))
		{	
			ent = _Map.getEntity("bmRafter"+i);
			bmRafter.append((Beam)ent);
		}	
	}
	
// bOk
	int bOk = TRUE;
	if (bmPlate.length() < 2)
		bOk = FALSE;
	else if(bmPlate[0].vecX().isParallelTo(_ZW))
		bOk = FALSE;		
		
// stop
	if (!bOk)
	{
		eraseInstance();
		return;	
	}
	
		
// declare standards
	Vector3d vx,vy,vz;

	vx = bmPlate[0].vecX().crossProduct(_ZW);
	vy = bmPlate[0].vecX();
	vz = _ZW;	

	_Pt0 =( bmPlate[0].ptCen() + bmPlate[1].ptCen())/2;
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - bmPlate[0].ptCen()) - 0.5 * vz * bmPlate[0].dD(vz);
//
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);	

// group assignments
	Group gr0("05 Dachstuhl\\01 Stäbe-Hölzer\\03 Zangen-Kehlbalken-Kehlriegel");
	
// int
	int nConnect = sArConnect.find(sConnect);	
	
// Length
	double dLength = abs(vx.dotProduct(bmPlate[0].ptCen()-bmPlate[1].ptCen())) - 0.5 * (bmPlate[0].dD(vx) + bmPlate[1].dD(vx));

// get projected points of rafters
	// declare tsl props
	TslInst tsl;

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	String sScript;
	if (nConnect != 0) 
		sScript = sConnect;	

	for (int i = 0; i < bmRafter.length(); i++)
	{
		Point3d ptIns = bmRafter[i].ptCen()	 - vz * vz.dotProduct(bmRafter[i].ptCen() - _Pt0);
		ptIns = ptIns - vx * vx.dotProduct(ptIns - _Pt0);
		ptIns.vis(2);
		
		Beam bm;
		bm.dbCreate(ptIns, vx, vy, vz, dLength, dWidth, dHeight, 0,0,1);
		bm.setColor(nColor);
		bm.setMaterial("NH");
		bm.setName("Kehlriegel");
		bm.setLabel("N");
		gr0.addEntity(bm);
		
		if (nConnect == 0)
		{
			bm.stretchDynamicTo(bmPlate[0]);	
			bm.stretchDynamicTo(bmPlate[1]);				
		}
		else if(nConnect == 1)
		{
			lstBeams.setLength(0);
			lstBeams.append(bm);
			lstBeams.append(bmPlate[0]);	
			
			tsl.dbCreate(sScript, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	
			lstBeams.setLength(0);				
			lstBeams.append(bm);
			lstBeams.append(bmPlate[1]);	
			tsl.dbCreate(sScript, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	
		}
	}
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
M"`$W`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0!*DQ'
M#<CU[TK#N3QXD(VG(J9.R&B69_+CXZ]!6,5S,93ZFMR25%P,=^](9(@ZU,Q,
M<"1TJ"1V0PPPI:K8!C1=UJU/N5<C^M;*1+@GL%:)W,FFMPIB"@!\29.2.*PJ
MSLK(TA&[NPN)"!L7J:R@NK-61JOE@ES@G@"M$];D/56%SZ5ON9;!0(.O7FAI
M,:;6PC`]0<^QK-P[&JFF1X!_V3^E1JBP^9?I^E&C$&5/48^E&H!AEY!X]11H
MQAD'J,>XH$2+C;P<T7&(R*W4<TQ$;1,.@W#]:=P(\4PL)0(*`"@`H`*`"@`H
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
:[(3[U)H]-!5Z&@2W%I%!0`'[OXT`14``_]F"
`






#End
