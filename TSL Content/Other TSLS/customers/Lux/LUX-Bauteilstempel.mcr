#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   05.02.2010
/// Eigenschaften ergänzt, Einfügeverhalten verändert, Kontextbefehle für Griffe erweitert
   erzeugt einen Bauteilstempel gleicher Bauteile

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <insert>
/// This tsl shows a tag of identical beams. This tsl will only work if the beams are assigned to groups
/// </insert>


/// History
/// Version 1.1   th@hsbCAD.de   05.02.2010
/// Eigenschaften ergänzt, Einfügeverhalten verändert, Kontextbefehle für Griffe erweitert
/// Version 1.0   th@hsbCAD.de   05.02.2010
/// initial
// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = { T("|No|"), T("|Yes|")};
		
	PropString sShowName(1, sArNY, T("|Show|") +" "+T("|Name|") + " " + T("|Material|"),1 );	
	PropString sShowGeometry(2, sArNY, T("|Show|") +" "+T("|Geometry|") );			
	PropString sShowLabel(3, sArNY, T("|Show|") +" "+T("|Label|") );
	PropString sShowSublabel(4, sArNY, T("|Show|") +" "+T("|Sublabel|") );
	PropString sShowQty(5, sArNY, T("|Show|") +" "+T("|Quantity|"),1 );
	PropString sFreeTxt(6, "", T("|Text|") + " 1");
	PropString sFreeTxt2(10, "", T("|Text|") + " 2");
	
	PropString sMarkOthers(7, sArNY, T("|Mark identical Beams|") );
	String sArDisplayType[] = {T("|Table|"), T("|Row|")};	
	PropString sDisplayType(8, sArDisplayType, T("|Display as|") );
	
	String sArAlign[] = {T("|WCS|"), T("|Beam ECS|")};
	PropString sAlign(9, sArAlign, T("|Alignment|") );				

	PropInt nColor(0, 87, T("|Color|"));		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
		
	

// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		PrEntity ssE(T("|Select Beam(s)|"), Beam());
		//ssE.addAllowedClass(Sheet());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set(); 

		Point3d pt = getPoint();
		int nArBmPosNum[0];
		//int nArShPosNum[0];


	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[1];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = scriptName();
		
		for (int i=0;i<ents.length();i++)
		{
			if (ents[i].bIsKindOf(Beam()))
			{
				Beam bm=(Beam)ents[i];
				
				if (nArBmPosNum.length()>0 && nArBmPosNum.find(bm.posnum())>-1) continue;	
				nArBmPosNum.append(bm.posnum());
				bmAr[0] = bm;
				
				if (!bm.vecX().isParallelTo(_ZW))
					pt = Line(pt,_ZW).intersect(Plane(bm.ptCen(), bm.vecD(_ZW)),0)	;	

				ptAr.setLength(0);
				ptAr.append(Line(bm.ptCen(),bm.vecX()).closestPointTo(pt));
				ptAr.append(pt);
				
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl);
			}
		}
		eraseInstance();
		return;				
	}// end on insert_______________________________________________________________________________________________

// on creation
	if (_bOnDbCreated)
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
		for (int i=0;i<_PtG.length();i++)
			_Map.setVector3d("vecPtG"+i, _PtG[i]-_PtW);	
	}
	
// repos all grips
	if (_kNameLastChangedProp=="_Pt0")
	{
		for (int i=0;i<_PtG.length();i++)
			if (_Map.hasVector3d("vecPtG"+i))
				_PtG[i] = _PtW+_Map.getVector3d("vecPtG"+i);
	}
	for (int i=0;i<_PtG.length();i++)
		if (_kNameLastChangedProp=="_PtG"+i)
			_Map.setVector3d("vecPtG"+i, _PtG[i]-_PtW);	

// standards
	Beam bm = _Beam[0];
	int nPos = bm.posnum();
	Point3d ptRef = _L0.closestPointTo(_Pt0);
	double dRef = bm.vecX().dotProduct(ptRef-bm.ptCen());

// ints
	int bShowName = sArNY.find(sShowName);	
	int bShowGeometry = sArNY.find(sShowGeometry );
	int bShowLabel = sArNY.find(sShowLabel );
	int bShowSublabel = sArNY.find(sShowSublabel );
	int bShowQty = sArNY.find(sShowQty);
	int bMarkOthers = sArNY.find(sMarkOthers);	
	
	int nAlign = sArAlign.find(sAlign);		
	int nDisplayType = sArDisplayType.find(sDisplayType);	


// display coordsys
	Vector3d vx,vy,vz;
	vx = _XW;
	vy = _YW;
	vz = _ZW;
	if (nAlign==1 && !bm.vecX().isParallelTo(_ZW))
	{
		vx = bm.vecX().crossProduct(_ZW).crossProduct(-_ZW);		
		if (vx.isCodirectionalTo(-_YW))
			vx*=-1;
		vy = vx.crossProduct(-vz);			
	}
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	

// create grip 
// add triggers
	String sTrigger[] = {T("|Add Leader|"),T("|Remove Leader|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 add Leader
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		_PtG.append(getPoint());
	}
// trigger 1 remove Leader
	if ((_bOnRecalc && _kExecuteKey==sTrigger[1]))
	{
		Point3d pt = getPoint();
		int n=-1;
		double d=U(200000);
		for (int i=0;i<_PtG.length();i++)
			if ((pt-_PtG[i]).length()<d)
			{
				d=(pt-_PtG[i]).length();
				n=i;
			}
		if (n>-1)
			_PtG.removeAt(n);
	}

// query groups for identicals
	Beam bmOthers[0];	
	Group grAll[] = Group().allExistingGroups();
	for (int i=0;i<grAll.length();i++)
	{
		Entity entGr[] =grAll[i].collectEntities(true,Beam(),_kModelSpace); 	
		for (int j=0;j<entGr.length();j++)
		{
			Beam bmOther = (Beam)entGr[j];
			if (entGr[j]!=bm && bmOthers.find(bmOther)<0 && bmOther.posnum()==nPos)
				bmOthers.append(bmOther);	
		}
	}
	
// Display
	Display dp(nColor);
	dp.addViewDirection(_ZW);
	if (nColor==-1) dp.color(nPos);
	dp.dimStyle(sDimStyle);
	double dTxtH = dp.textHeightForStyle("O",sDimStyle);
	
// draw circle at all brothers
	if (bMarkOthers)
		for (int b=0;b<bmOthers.length();b++)
		{
			Point3d pt = bmOthers[b].ptCen()+bmOthers[b].vecX()*dRef ;
			PLine pl;
			pl.createCircle(pt,_ZW,dTxtH/2);
			dp.draw(PlaneProfile(pl),_kDrawFilled);	
		}	


// draw
	Point3d ptTxt = _Pt0;
	ptTxt = ptTxt.projectPoint(Plane(_PtW,_ZW), U(15000));
	if (_PtG.length()>0)
	{
		ptTxt = _PtG[_PtG.length()-1];
		ptTxt = ptTxt.projectPoint(Plane(_PtW,_ZW), U(15000));
		
	// draw potential leader
		PLine pl(_ZW);
		Point3d ptStart = _Pt0;
		ptStart = ptStart .projectPoint(Plane(_PtW,_ZW), U(15000));
		pl.addVertex(ptStart);
		for (int i=0;i<_PtG.length();i++)	
		{
			Point3d pt = _PtG[i];
			pt = pt.projectPoint(Plane(_PtW,_ZW), U(15000));
			pt.vis(i);
			pl.addVertex(pt);
		}
		pl.vis(1);
		dp.draw(pl);	
	}


		
	String sArTxt[0];
	sArTxt.append(T("|Pos|")+" " + bm.posnum());
	if (bShowQty) sArTxt.append(bmOthers.length()+1 + " " + T("|pcs|"));
	if (bShowName ) sArTxt.append(bm.name() + ", " + bm.material());
	if (bShowGeometry )
	{
		String sW, sH, sL;
		sW.formatUnit(bm.dW()/U(1,"mm")/U(1,"cm"),2,0);
		sH.formatUnit(bm.dH()/U(1,"mm")/U(1,"cm"),2,0);
		sL.formatUnit(bm.solidLength()/U(1,"mm")/U(1,"m"),2,2);				
		sArTxt.append(sW + "/" + sH + " L:" +sL+"m");
	}
	if (bShowLabel ) sArTxt.append(bm.label());
	if (bShowSublabel ) sArTxt.append(bm.subLabel());
	if (sFreeTxt!="") sArTxt.append(sFreeTxt);
	if (sFreeTxt2!="") sArTxt.append(sFreeTxt2);
	
	// table
	if(nDisplayType==0)
	{
		int yFlag=0;
		for (int i=0;i<sArTxt.length();i++)
		{
			if (sArTxt[i]=="") continue;
			dp.draw(sArTxt[i],ptTxt,vx,vy,1,yFlag,_kDevice);	
			yFlag-=3;				
		}
	}
	else
	{
		String s;
		for (int i=0;i<sArTxt.length();i++)
		{
			if (sArTxt[i]=="") continue;
			s = s+sArTxt[i]+" ";			
		}
		dp.draw(s,ptTxt,vx,vy,1,0,_kDevice);
	}	

// assignmnet
	//if the entity is assigned to a second level group
	Group grBm[] = bm.groups();
	for (int i=0;i<grBm.length();i++)	
	{
		if (grBm[i].namePart(1)!="")
		{
			// dim group
			Group grDim(grBm[i].namePart(0)+"\\"+grBm[i].namePart(1)+"\\"+"Bemassung");
			if (grDim.bExists())
			{
				grDim.addEntity(_ThisInst,true,0,'D');
			}	
		}
	}
		
	
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`!``$`#`2(``A$!`Q$!_\0`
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
MHH`**XO3_#6@ZSXD\57&J:)IM].NIQHLEU:I*P7[';'`+`G&23CW-:G_``@G
M@_\`Z%30_P#P70__`!-`'045S_\`P@G@_P#Z%30__!=#_P#$UEZAX:T'1O$G
MA6XTO1--L9VU.1&DM;5(F*_8[DX)4`XR`<>PH`[2L_5M:LM$B@DO6G_TB7R8
M4@MI)W=]K/@)&K-]U&/3M6A7/V__`!,?'-W<CF'2;062,O'[Z8K+*K`]<(EJ
M01Q^\89)X4`/^$RTO_GUUS_P17O_`,9H_P"$RTO_`)]=<_\`!%>__&:Z"B@#
ME_"%[%J&H>*;J%)TC?54P)X'A<8L[8<HX##IW'/7I707R7DEG(MA/!!='&R2
M>$RHO(SE0RD\9_B'KSTK'\/?\ASQ9_V%8_\`TBM:Z"@#G_!CW#^'W%U>3WDT
M>H7T1GG(+N$NY57.``.`!@``8P`!Q1XA_P"0YX3_`.PK)_Z175:&C:9_9%C)
M;>=YN^[N;G=MVX\Z9Y=N,GIOQGOC/'2L_P`0_P#(<\)_]A63_P!(KJ@#H*Y_
MP=_I.A_VPW,FLRMJ&X\$QO@0!AT#+`L*$#C*DY))8^5_M':MJ6GV^@6]EJ%W
M;07:7:7,<,S(LRXB&'`.&&&(P?4^M>L>#K/5[#P=I5KKUW)=:HENOVF23&X,
M>=I()#%00N[)W;<]Z`-RBBB@#ETM?$FF:UK4]AI^E7=K?W:7*-/J$D#KB"*(
MJ5$#CK$3G/>K'VSQA_T`M#_\',W_`,BUT%%`'/\`VSQA_P!`+0__``<S?_(M
M5WM?$FIZUHL]_I^E6EK87;W+M!J$D[MF"6(*%,"#K*#G/:NHHH`\SUSP3-XA
M^.>E:U<V\G]EZ5ID4OF$$+)<"64QH""#D$ASC(^4`CYA7IE%%`!1110`4444
'`%%%%`'_V7]E
`

#End
