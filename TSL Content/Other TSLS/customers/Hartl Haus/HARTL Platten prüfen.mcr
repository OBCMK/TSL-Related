#Version 7
#BeginDescription
Version 1.0   13.02.2007   th@hsbCAD.de
   - prüft Plattenmaße
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sMat[] = {"DÄMMPLATTE", "FERMACELL", "FERM", "FC"};
	double dMin = U(50);
	
// on insert
	if (_bOnInsert){
		_Element.append(getElement());
		
		Element el[0];
		el.append(_Element[0]);
		// check if this script is already attached to the element
		TslInst tslList[] = el[0].tslInstAttached();
		int bOk = true;
		String sScriptName, sInstName;
		sScriptName = scriptName();
		sScriptName.makeUpper();
		for (int t = 0; t < tslList.length(); t++)
		{
			sInstName = tslList[t].scriptName();
			sInstName.makeUpper();
			if (sInstName == sScriptName)
			bOk = false;
		}// next t
			
		if (!bOk)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("An instance of this tsl is already attached to this element.") + "\n" + 
			T("Tsl will be deleted.") + "\n" +
			"*****************************************************************");
			eraseInstance();
			return;
		}
	// end already attached
		return;
	}// end on insertinsert________________________________________________________________________________
	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	ElementWallSF el = (ElementWallSF) elTmp;
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');		
	
// get sheets
	Sheet sh[0];
	sh = el.sheet();
	
// Display
	Display dp(1);
	PLine pl(vy),plx(vx),plz(vz);
	pl.createCircle(_Pt0, vy, U(100));
	plx.createCircle(_Pt0, vx, U(100));
	plz.createCircle(_Pt0, vz, U(100));		
					
// check sheets
	for (int i = 0; i < sh.length(); i++)
	{
		_Entity.append(sh[i]);
		
		String myMat = sh[i].material();
		myMat.makeUpper();
		double dWidth, dLength;
		dWidth = sh[i].solidWidth();
		dLength= sh[i].solidLength();		
		if (sMat.find(myMat) > -1 && (dWidth < dMin || dLength < dMin))
		{
			pl.transformBy(sh[i].ptCen()- pl.coordSys().ptOrg());
			plz.transformBy(sh[i].ptCen()- plz.coordSys().ptOrg());			
			dp.draw(PlaneProfile(pl),_kDrawFilled);	
			dp.draw(PlaneProfile(plz),_kDrawFilled);				
		}	
	}
	for (int i = 0; i < _Entity.length(); i++)
		setDependencyOnEntity(_Entity[i]);
	
	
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!I;("@;5'0"MDK&3=QO6F(
MGC@SR_Y5#EV+4>Y8X`K,L2@`H`*`"@"*68+E1RP[?Y_I2$4W<N<DYS2`?*08
M8O;(_E3`BI`%`!0`4`%`!0`4`20X^<'NAH`0*$4-)T/1>Y_P%.P$<DAD//`'
M0#H*8QE`!0`4`%`!0`4`%`!0`4`%`!0`4`7K$_NF'HU`%F@`H`*`"@""\'[I
M3[TF!3I""@`H`*`"@"2/.R0#^[G]10`]4+G`%=#=C-*Y9CB5.>I]:S<KFBC8
MDJ1B4`%`!0`$@#)I7`@EF(X7(/7)XX^A_P#UT"*K$XQT]O3\Z0#:`)3@V^?1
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
C`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``_]D4
`

#End
