#Version 8
#BeginDescription
/// Version 1.6   30.11.2009   th@hsbCAD.de
/// Multiple insert added

DE
erzeugt eine lotrechte Einfräsung im durchlaufenden Stab

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a housed beam t-connection
/// </summary>

/// <insert>
/// Select male beam, select female beam
/// </insert>

/// <property vollständig ausfräsen Lang=de>
/// Diese Eigenschaft erzeugt eine vollständige Ausfräsung über den Querschnitt des durchlaufenden Balkens
/// </property>

/// History
/// Version 1.6   30.11.2009   th@hsbCAD.de
/// Multiple insert added
/// Version 1.5   04.11.2008   th@hsbCAD.de
/// initial version Version 1.0   02.06.2004   th@hsb-systems.de

// basics and props
	U(1,"mm");

	String sArNY[] = {T("|No|"), T("|Yes|")};

	PropDouble dDepth(0,U(10),T("|Depth|"));
	PropDouble dSideGap(1,U(0),T("|Gap|"));
	PropString sZDepth(0,sArNY,T("|Mill completly|"),1);
	PropInt nColor (0,11,T("|Color|"));

// on insert
	if(_bOnInsert)
	{
		PropDouble dSnap (2, U(200), T("|hsbIntelliSnap|"));
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();		
		Beam bm[0];		
		PrEntity ssE(T("|Select beams|"), Beam());
		if (ssE.go())
			bm= ssE.beamSet();
		if (bm.length()<1)
		{
			_Beam.append(getBeam(T("|Select first beam|")));	
			_Beam.append(getBeam(T("|Select second beam|")));						
		}
		
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[2];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		
		dArProps.append(dDepth);
		dArProps.append(dSideGap);
		sArProps.append(sZDepth);
		nArProps.append(nColor);
		
		Map mapTsl;
		String sScriptname = scriptName();		
		
	// multiple
		if (bm.length()>0)
		{
			for (int i = 0; i < bm.length(); i++)
			{
				Beam bmFemale[0];
				//T connection
				int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
				double dRange = dSnap;		//ExtendDistanceAllowed, use a property to allow user to control the intelliSelect behaviour
				
				// query all possible t-connections
				bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
	
	
				//for each beam that makes contact, insert the local instance of this tsl
				bmAr[0] = bm[i];
				for (int j = 0; j < bmFemale.length();j++)
				{
					// make sure it's not the same beam
					if (bmFemale[j] == bm[i])
						continue;
					bmAr[1] = bmFemale[j];	
					// create new instance	
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance				
				}// next j	
			}// next i
			eraseInstance();
		}
	

		return;
	}
	
// error trap
	if (_Beam.length()< 2){
		eraseInstance();
		return;	
	}
		
		
// set dependency
	_Entity.append(_Beam[0]);
	_Entity.append(_Beam[1]);
	setDependencyOnEntity(_Entity[0]);
	setDependencyOnEntity(_Entity[1]);
				
// restrict color index
	if (nColor > 255 || nColor < 0) nColor.set(11);

// define cut
	Cut ct0(_Pt0 + dDepth * _Z1, _Z1);
	_Beam[0].addTool(ct0,1);

// define points
	Vector3d vy, vyOff;
	vy = _Beam[0].vecD(_X1);
	vyOff = (0.5 * _Beam[0].dD(vy) + dSideGap) * vy;
	Point3d p0[0],p1[0],p11;
	p0.append(Line(_Beam[0].ptCen() - vyOff , _X0).intersect(_Plf, 0));
	p0.append(Line(_Beam[0].ptCen() + vyOff , _X0).intersect(_Plf, dDepth));
	p1.append(Line(_Beam[0].ptCen() - vyOff , _X0).intersect(_Plf, dDepth));
	p1.append(Line(_Beam[0].ptCen() + vyOff , _X0).intersect(_Plf, 0));

// calculate width of milling
	Point3d pMid;	
	double dWidth;
	_Pt0.vis(2);
	Vector3d vx = _Pt0-p0[0];
	vx.normalize();
	p11 = Line(p0[0],_Z1).intersect(_Plf, dDepth);
	pMid = (p0[1] + p11)/2;
	dWidth = abs(vx.dotProduct(p11-p0[1]));
	if (_X0.dotProduct(vx)<0) {
		p0[0] = p1[0];
		p0[1] = p1[1];
		p11 = Line(p0[1],_Z1).intersect(_Plf, dDepth);
		pMid = (p0[0] + p11)/2;
		dWidth = abs(vx.dotProduct(p11-p0[0]));
	}

	p11.vis(1);

	vx.vis(p0[1],1);
	pMid.vis(9);
	p0[0].vis(3);
	p0[1].vis(4);

// erase instance if depth <= 0
	/*if (dDepth <= 0){
		eraseInstance();
		return;
	}*/

// do the beamcut	
	double dZDepth = _Beam[1].dD(_Z0);
	if (sZDepth == sArNY[1])
		dZDepth = dZDepth + U(10000);
	BeamCut bc0(pMid,_Z1,_X1,_Y1,dDepth, dWidth, dZDepth ,-1,0,0);
	_Beam[1].addTool(bc0);

//draw display
	Display dp(nColor);
	dp.draw(PLine(p0[0],p0[1],(p0[0]+p0[1])/2,p11));






#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`,$!`X#`2(``A$!`Q$!_\0`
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
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BF22)%&TDC!449)/0"L^;7+&$L!,9"O41J3^O2@#3HK$_X2&,A2MG=,
M",Y"BH+SQ9:V,8>>UN5!Z?*`3^M)NVK`Z*BN#3QW+(QV)`@ZA9%;('USS6W:
M>+M,N`-SM'QR2-PSZ#'/Z5"JQ93@T=#165_PD>D_\_?_`)#;_"JZ^*M-,WED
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
M3CJ;1FGH35-I$:W?B6QM"?E9CD>HQDC\LU!5SPEA_&ULQQE%<#_ODU-+XD.>
MQZL`%``X`I:CDECA0O(ZHHZECBLF[UOK%IT7VB8]#T4?XUZ!RD^K:G]@C"1+
MYES)]Q>P]S56VTB6=A/J4K3OR55L8&>V,<5)IVFS+.;N]<2W!'!(^[]./\YK
M9H`:JJB[5``]!3J**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"LO5M%M-9M#!=1Y(SL<'#(
M?4?X=.*U**35]P/'=3TS4/#UV+>Y3S83_JY%'WA_GM5GPEJ=M9^(I;EMVQK5
M@0!DDY4@?I7I]W9V]Y"8;F))$/9AG';(]#SUK'7P;H\>HQWD5N5*`C;O8Y/X
MFLE2M*Z-'.ZL,M[*76S]IOB1"3\D'\('.#^IYK>@M8+9=L,2H.O`J55"@!1@
M#M3JV,PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
/`"BBB@`HHHH`****`/_9
`

#End
