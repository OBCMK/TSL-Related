#Version 8
#BeginDescription
///  Version 1.15   22.03.2010   A.L.
///  Farbpalette erweitert!




#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 15
#KeyWords plate;head;xml
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Pfettenkopf
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// Historie:
///  Version 1.15   22.03.2010   A.L.
///  Farbpalette erweitert!
/// Version 1.14   02.09.2009   A.L.
///    - Textausgabe grundsätzlich in weiß
/// Version 1.13   22.04.2009   th@hsbCAD.de
///    - Layerzuordnung bei gültiger Elementreferenz geändert
/// Version 1.12   29.01.2009   th@hsbCAD.de
///    - Beschriftung ergänzt
/// Version 1.11   14.11.2008   th@hsbCAD.de
///    - Griff der Reduktionslänge nur noch entlang der X-Achse verschieblich
/// Version 1.10   26.08.2008   th@hsbCAD.de
///    - Pfettenreduktion seitlich ergänzt
/// Version 1.9   10.06.2008  AL
///    - Farbpalette aktualisiert
/// Version 1.8   05.07.2007  AL
///    - Dateinamen geä.:  "\LUX-PfettenkopfParameter.xml";
/// Version 1.8   05.07.2007   th@hsbCAD.de
///    - Typ C mit Pfettenreduktion = 0 korrigiert
/// Version 1.7   07.06.2007   th@hsbCAD.de
///    - Pfettenreduktion für Profiltyp 'd' dynamisiert
/// Version 1.6   08.05.2007   th@hsbCAD.de
///    - Pfettenreduktion ergänzt
/// Version 1.5   29.04.07 AL
///    - Pfettenkopffarben korrigiert
/// Version 1.4   26.03.07 AL
///    - Pfettenkopffarben korrigiert
/// Version 1.3   12.01.07 AL
///    - Pfettenkopffarben korrigiert
/// Version 1.2   07.12.06      HemmeterM@LUXHAUS.de
///    - Pfettenkopffarben korrigiert
/// Version 1.1   28.08.2006   th@hsbCAD.de
///    - Parameterdefinition für Typ 'e' erfolgt über XML-Datenbank
///      Der Vorgabepfad lautet: <hsbCompany>\LuX-Pfettenkopf Parameter.xml
///    - Maschinendaten werden für den Typ e nicht erzeugt
///    - wird Type e ausgewählt und die Parameterdefinition nicht gefunden, erhält
///      das Bauteil einen geraden Schnitt und es wird ein Hinweis ausgegeben
///    - Aufteilungsverhältnisse für Typ a und Typ c geändert
/// Version 1.0   09.08.2006   th@hsbCAD.de
///    - erzeugt einen Pfettenkopf




// basics and props
	U(1,"mm");
	String sArNY[] = {T("|No|"), T("|Yes|")};
	double dEps = U(0.01);
		
	String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x", 
		"LD 01 Buche hell","LD 02 Pappel","LD 03 Birke","LD 04 Walnuss","LD 05 Mahagonibraun","LD 06 weiss","LD 07 moosgrün",
		"LD 08 platingrau","LD 09 lichtgrau","LD 10 graphitgrau","LD 11 zinkgelb","LD 12 braunrot", "LD 13 fernblau", "Lärche natur",
		"LL a transparent", "LL b hellbraun", "LL c dunkelbraun", "LL d hellgrau", "LL e dunkelgrau", "keine"};
	
	int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210,31,32,33,22,21,255,98,253,253,253,52,32,141,32, 32,52,42,8,254, 7};


	String sArPfettenKopf[] = {"Nr.1","Nr.2","Nr.3","Nr.4","Nr.5","Nr.6","a","b","c","d","e"};
	PropString sPfettenKopf(0, sArPfettenKopf, "Pfettenkopf");
	PropString sColPlate(1, sArColor, "Holzanstrich Pfetten");

	PropDouble dHeightReduction(0,0, "Kopfhöhe");
	PropDouble dLengthReduction(1,0, "Reduktionslänge");

	PropDouble dWidthReduction1(2,0, "Blatt seitlich" + " Y");
	PropDouble dWidthReduction2(3,0, "Blatt seitlich" + " -Y");		

	PropString sDisplayType(3, sArNY, T("|Daten zeigen|"));
	PropString sDimStyle(2, _DimStyles, T("|Dimstyle|"));		
	
	int bOverrideDimstyle = true;
// _bOnInsert
	if(_bOnInsert){
		showDialog();
		_Beam.append(getBeam());
		_Pt0 = getPoint();	
		bOverrideDimstyle =false;
		return;
	}

// override dimstyle for remote creations
	if (_bOnDbCreated && bOverrideDimstyle && _DimStyles.find("HSB25")>-1)
		sDimStyle.set("HSB25");

// break
	if(_Beam.length() < 1)
	{
		eraseInstance();
		return;
	}
	if(_Beam[0].vecX().isParallelTo(_ZW))
	{
		eraseInstance();
		return;
	}
		
// declare standards
	Vector3d vx,vy,vz;
	Beam bm = _Beam[0];
	vx = _X0;				vx.vis(_Pt0, 1);
	vz = bm.vecD(_ZW);			vz.vis(_Pt0, 150);
	vy = vz.crossProduct(vx);			vy.vis(_Pt0, 3);
	
// get connected element if existant
	Element el;
	el = bm.element();	
	if (el.bIsValid())
		assignToElementGroup(el,true,0,'E');
	
	
// ints
	int nPK = sArPfettenKopf.find(sPfettenKopf)	;
	int nColor = nArColor[sArColor.find(sColPlate)];
// ref
	Point3d ptRef = _Pt0 + vz * 0.5 * bm.dD(vz);
	ptRef.vis(3);

// relevant height
	if (dHeightReduction == 0 || dHeightReduction > bm.dD(vz))
		dHeightReduction.set(bm.dD(vz));
	
// grip	
	if (_PtG.length()< 1)
		_PtG.append(ptRef - vz * dHeightReduction - vx * dLengthReduction);	
	_PtG[0] = _PtG[0]-vy*vy.dotProduct(_PtG[0]-_Pt0);
	
	
// property change
	if (_kNameLastChangedProp == "_PtG0")
	{
		dLengthReduction.set(vx.dotProduct(ptRef - _PtG[0]));
		dHeightReduction.set(vz.dotProduct(ptRef - _PtG[0]));		
	}
	else if (_kNameLastChangedProp == "Reduktionslänge" || _kNameLastChangedProp == "Kopfhöhe")
		_PtG[0] = ptRef - vz * dHeightReduction - vx * dLengthReduction	;
		
// double cut for reduction
	if (dLengthReduction > 0 && dHeightReduction != bm.dD(vz))
	{
		DoubleCut dc(_PtG[0], vx, _PtG[0], -vz);
		bm.addTool(dc);
	}
// double cut for width reduction 1
	if (dLengthReduction > 0 && dWidthReduction1 >0)
	{
		Point3d pt1;
		pt1 = _PtG[0] + vy * (.5*bm.dD(vy)-dWidthReduction1);
		DoubleCut dc(pt1, vx, pt1, vy);
		bm.addTool(dc);
	}
// double cut for width reduction 2
	if (dLengthReduction > 0 && dWidthReduction2 >0)
	{
		Point3d pt1;
		pt1 = _PtG[0] - vy * (.5*bm.dD(vy)-dWidthReduction2);
		DoubleCut dc(pt1, vx, pt1, -vy);
		bm.addTool(dc);
	}	
		
// Shape Pline	
	PLine pl(vy);
	pl.addVertex(ptRef);
	Cut ct;	
	// type Nr 2
	if (nPK == 1)
		nPK = 6;
	// type Nr 3
	else if (nPK == 1)
		nPK = 7;		
	// type Nr 3
	else if (nPK == 4)
		nPK = 8;
	// 
	else if (nPK == 5)
		nPK = 10;					
	//type a
	if (nPK == 6)
	{
		CoordSys  csRot;		
		Line ln(ptRef, vz);
		csRot.setToRotation(15,vy,ptRef);
		ln.transformBy(csRot);
		
		Point3d ptX = ln.intersect(Plane(ptRef, vz),-dHeightReduction *3/4);
		pl.addVertex(ptX);
		Vector3d vxCut = vy.crossProduct(ln.vecX());
		ct = Cut(ptRef,vxCut);
		bm.addTool(ct,1);
		
		csRot.setToRotation(30,vy,ptRef);		
		ln.transformBy(csRot);
		ln.transformBy(ptX-ptRef);
		pl.addVertex(ln.intersect(Plane(ptRef, vz),-dHeightReduction));		
		vxCut = vy.crossProduct(ln.vecX());
		ct = Cut(ptX,vxCut);
		bm.addTool(ct,0);								
	}
	//type b
	else if (nPK == 7)
	{
		CoordSys  csRot;		
		Line ln(ptRef, vz);
		csRot.setToRotation(15,vy,ptRef);
		ln.transformBy(csRot);
		
		Point3d ptX = ln.intersect(Plane(ptRef, vz),-dHeightReduction);
		pl.addVertex(ptX);
		Vector3d vxCut = vy.crossProduct(ln.vecX());
		ct = Cut(ptRef,vxCut);
		bm.addTool(ct,1);
	}
	//type c	
	else if (nPK == 8)
	{
		CoordSys  csRot;		
		Line ln(ptRef, vz);
		csRot.setToRotation(15,vy,ptRef);
		ln.transformBy(csRot);
		
		Point3d ptX = ln.intersect(Plane(ptRef, vz),-dHeightReduction *2/3);
		pl.addVertex(ptX);
		Vector3d vxCut = vy.crossProduct(ln.vecX());
		ct = Cut(ptRef,vxCut);
		bm.addTool(ct,1);
		
		Point3d ptX1 = ptX - vx * U(50);
		pl.addVertex(ptX1);
ptX1.vis(2);
		ln.transformBy(ptX1-ptRef);		
		Point3d ptX2 = ln.intersect(Plane(ptRef, vz),-dHeightReduction);		
		pl.addVertex(ptX2);	
		
		DoubleCut dc(ptX1,-vz, ptX1,vy.crossProduct(ln.vecX()));
		bm.addTool(dc);	
	}
	else if (nPK == 9)
	{		
		ct = Cut(_Pt0,vx);
		bm.addTool(ct,1);
		String sFileName = _kPathHsbCompany + "\LUX-PfettenkopfParameter.xml";
		_Map.readFromXmlFile(sFileName );		
		String sSubmapName;
		sSubmapName.formatUnit(bm.dD(vz),2,0);
		if (_Map.hasMap(sSubmapName))
		{
			double dRatio = dHeightReduction/bm.dD(vz);
			Map mapSub;
			mapSub = _Map.getMap(sSubmapName);
			double dRadius = mapSub.getDouble("Radius") * dRatio;
			int nSteps = mapSub.getDouble("Steps");
			double dZStep = mapSub.getDouble("ZStep") * dRatio;
			double dXStep = mapSub.getDouble("XStep") * dRatio;
			double dStartZ = (dHeightReduction - 2 * dRadius - nSteps * dZStep)/2;
			double dStartX = mapSub.getDouble("StartX") * dRatio;
						
			Point3d ptX = ptRef;
			pl.addVertex(ptX);
			ptX = ptX - vz * dStartZ;
			pl.addVertex(ptX);
			ptX = ptX - vx * dStartX;			
			pl.addVertex(ptX);
			ptX = ptX  - vz * dRadius - vx * dRadius;
			pl.addVertex(ptX,0.5);	
			for (int i = 0; i < nSteps; i++)
			{		
				ptX = ptX - vz * dZStep ;
				pl.addVertex(ptX);	
				if (nSteps > 1)
				{
					ptX = ptX - vx * dStartX;			
					pl.addVertex(ptX);	
				}		
			}	
			ptX = ptX  - vz * dRadius - vx * dRadius;
			pl.addVertex(ptX,-0.5);			
			ptX = ptX - vx * dStartX;			
			pl.addVertex(ptX);
			ptX = ptX - vz * dStartZ;
			pl.addVertex(ptX);	
			
			
			PLine plSoSu = pl;
			plSoSu.addVertex(ptRef - vz * dHeightReduction);
			plSoSu.close();
			SolidSubtract sosu(Body(plSoSu, vy * bm.dD(vy)*2,0),_kSubtract);
			bm.addTool(sosu);
		}
		// no definition found
		else
		{
			pl.addVertex(_Pt0 - vz * 0.5 * dHeightReduction);	
			
			String elName;
			if (el.bIsValid())
				elName = el.number();
			reportNotice("\n\n" + "***HINWEIS " + scriptName() + "***" + "\n" + "Für die Bauteilhöhe existiert kein Eintrag in der Datenbank." + 
				"\n     Datei: " + sFileName+ 
				"\n     Bauteilhöhe: " +  bm.dD(vz) + 
				"\n     Positionsnummer: " +  bm.posnum() + 
				"\n     Element: " +  elName +  
				"\nBitte erweitern Sie die Parameter dieser Verbindung in der Datenbank" +
				"\noder kontaktieren Sie Ihren Administrator.");
					
			
		}
		pl.vis(6);		
	}		
	// type e
	else if (nPK == 10)
	{
		Point3d ptX = ptRef - vz * dHeightReduction - vx * dHeightReduction;
		pl.addVertex(ptX,0.5);	
		ct = Cut(_Pt0,vx);	
		bm.addTool(ct,1);					

		Point3d ptX1 = ptRef - vz * dHeightReduction;
		PLine plSoSu = pl;
		plSoSu.addVertex(ptX1);
		plSoSu.close();
		SolidSubtract sosu(Body(plSoSu, vy * bm.dD(vy)*2,0),_kSubtract);
		bm.addTool(sosu);
	}	
	else
	{
		pl.addVertex(_Pt0 - vz * 0.5 * dHeightReduction);	
		ct = Cut(_Pt0,vx);
		bm.addTool(ct,1);		
	}	
		
	//setDependencyOnBeamLength(bm);
	
// Display
	Display dp(nColor);
	dp.draw(pl);

// Display Txt
	int nDisplayRejuvenation, nDisplayType;
	nDisplayType = sArNY.find(sDisplayType);
	if (abs(bm.dD(vz)-dHeightReduction)> dEps || dWidthReduction1>dEps || dWidthReduction2 >dEps)
		nDisplayRejuvenation=true;
	
	if(nDisplayRejuvenation || nDisplayType)
	{
		Display dpTxt(7);
		dpTxt.dimStyle(	sDimStyle);
		if (el.bIsValid())
			dpTxt.elemZone(el,0,'I');
		
	// strings to display	
		String s[3];
		if (nDisplayType)
			s[0] =sPfettenKopf + " " + sColPlate;
		if (nDisplayRejuvenation)	
		{
			s[1] ="Verjüngung";	
			s[2] = String().formatUnit(dHeightReduction,sDimStyle) + "/" + 
					 String().formatUnit(bm.dD(vy)-dWidthReduction1-dWidthReduction2,sDimStyle);	
		}	
	// calc offsets	
		double dMaxDisplayLength;
		double d,h = .6*bm.dD(vz);
		for (int i=0;i<s.length();i++)	
		{
			d = dpTxt.textLengthForStyle(s[i],sDimStyle);
			if (d>dMaxDisplayLength)dMaxDisplayLength =d;
			if (s[i]!="") h +=	dpTxt.textHeightForStyle(s[i],sDimStyle);			
		}

	// check additional grip
		if (_PtG.length()< 2)
			_PtG.append(_Pt0 + vz * h);//vx * dMaxDisplayLength/2);			

		
		double dYFlag = 1.5;
		if(nDisplayRejuvenation && nDisplayType) dYFlag +=dYFlag;
		
		for (int i=0;i<s.length();i++)	
		{
			if (s[i]!="")
			{
				dpTxt.draw(s[i],_PtG[1],vx,vz,0,dYFlag,_kDeviceX);
				dYFlag -= 3;
			}	
		}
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
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HJ]INCW^L2O'86S
M3,@RV"`!^)P/P]CZ5I?\(1XC_P"@:W_?U/\`XJI<HK=C46]D<_170?\`"$>(
M_P#H&M_W]3_XJD_X0GQ%_P!`X_\`?U/_`(JESQ[CY)=C`HKH/^$)\1?]`X_]
M_4_^*H_X0GQ%_P!`T_\`?U/_`(JCGCW#DEV.?HKH/^$)\1?]`T_]_4_^*H_X
M0CQ'_P!`UO\`OZG_`,51SQ[AR2['/T5T'_"$>(_^@:W_`']3_P"*I/\`A"?$
M0_YAQ_[^I_\`%4^>/<.278P**W_^$*\0_P#0./\`W]3_`.*HHYX]PY)=C`HH
MHJB0HHJQ9V-UJ%PMO:0232G^%!G'.,GT'(Y/%`%>M+2]"O=7W-;HJPJ=K2R'
M"@XSCU/;H#C(SBN\\/\`P_M+.47&M.EP>@C7.R,YX8_WNQP1CJ"#717C1:9&
M(MD<0B&P#'"X[`>@]JXJV,C%6AJ_P.RCA)3?OZ(Y[2?#-CII62*+SIUPWGSJ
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
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
(0`4444`?_]E1
`






#End
