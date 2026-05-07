#Version 7
#BeginDescription
Version 1.3   08.02.2007   AL
   - Sägelinien muß nicht mehr gelöscht werden -- hsbCAD wurde angepasst!
   - TSL ab hsbCAD Version 12.3.2.0
Version 1.2   10.04.2006   AL
   - Auswahl optimiert
Version 1.1   31.03.2006   th@hsbCAD.de
   - Sägelinien der abgewählten Zone werden gelöscht
Version 1.0   24.03.2006   AL
   - neue Version
     Mit diesem Befehl wird die Zone -2 auf 0 dicke gesetzt.

     
     
     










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


// basic and props

U(1,"mm");
String sArNY[] = {T("No"), T("Yes")};
PropString sGKB(1,sArNY,T("with Zone"));
int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone (1,nArZn,T("Zone"),3);

int dThick = 0;
int nPDicke = 0;
if (sGKB == "Ja")  nPDicke = 10;

PropString sDimStyle(0,_DimStyles,T("sDimStyle"));
PropInt nColor (2,171,T("Color"));		



	// bOnInsert
	if(_bOnInsert){

 		PrEntity ssE(T("Ein Wandelement auswählen"), ElementWallSF());
  		if (ssE.go()) {
    		_Element = ssE.elementSet();

  		}
		if (_Element.length() <= 0){
			eraseInstance();
			return;
		}
		sDimStyle.set("HSB10");
	}//end if(_bOnInsert)


// all elements
	for (int e = 0; e< _Element.length(); e++){
		// declare standards
		ElementWallSF el = (ElementWallSF) _Element[e];
//		Element el = _Element[e];
		if (!el.bIsValid()) continue;



	// some ints
	int nGKB = sArNY.find(sGKB);
	
	
	// Plattendicke GKB
		ElemZone ez1 = el.zone(nZone);
		//ez1.setDVar(3, nPDicke);// 0=Material; 1=Farbe; 3=Spalt
		ez1.setDH(nPDicke);
		el.setZone(nZone,ez1);
		
		
	// Display
		Display dp(nColor), dpSym(2);
		dp.dimStyle(sDimStyle);	

		
	// Koordinaten und Vectoren festlegen	
		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		_Pt0 = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();



	// collect thickness each element side
		double dBack;
		double dFront;
		double dFrame = el.zone(0).dH();
		for (int i = 1; i < 6; i++){
			if (nZone!= i)
				dFront = dFront + el.zone(i).dH();
			if (nZone!= -i)	
				dBack = dBack + el.zone(-i).dH();	
		}
		dBack = -dBack;
		if (nZone < 0 && sGKB == sArNY[1])
			dBack = dBack - dThick;
		if (nZone > 0 && sGKB == sArNY[1])
			dFront = dFront + dThick;

		
	// draw txt	
		String sTxt = el.number() + " " + T("with") + " GKB";
		int nYAllign;
		if (nPDicke == 0)
			sTxt = el.number() + " " + T("without") + " GKB";
		
		if (nZone < 0){
			if (_PtG.length() < 1)
				_PtG.append(_Pt0 + vx * U(250) - vz * (dFrame + dBack + U(50)));
			nYAllign = 2;
		}
		else{
			if (_PtG.length() < 1)
				_PtG.append(_Pt0 + vx * U(250) + vz * (dFront + U(50)));	
			nYAllign = -2;
		}	
		
		dp.draw(sTxt,_PtG[0], vx, -vz, 1, nYAllign );		
	//	dp.draw(sTxt,_Pt0, vx, -vz, 1, nYAllign );		

		
		// assigning
		assignToElementGroup (el,TRUE, 0, 'E');
		
// delete sawlines
/*	if(!nGKB)
	{
		Group gr[] = el.groups();
		for (int g = 0; g < gr.length(); g++)
		{
			Entity ents[0];
			ents = gr[g].collectEntities(FALSE, ToolEnt(), _kModelSpace);
			for (int e = 0; e < ents.length(); e++)
			{
				if (ents[e].typeDxfName() == "HSBEELEMENTSAW")
				{
					Point3d ptGrips[0];
					ptGrips = ents[e].gripPoints();
					if (ptGrips.length() > 0)
						if (abs(vz.dotProduct(ptGrips[0] - el.zone(nZone).ptOrg())) < U(0.1))
							ents[e].dbErase();	
				}	
			}
		}
		
		
		
	}// end if !nGKB			
*/	

}//next e element

	
	
// kill me
//	eraseInstance();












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
M"`#\`<(#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
2H`*`"@`H`*`"@`H`*`"@`/_9
`




#End
