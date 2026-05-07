#Version 7
#BeginDescription
Version 1.2   12.09.2007   th@hsb-systems.de
   - Fehlerverhalten verbessert
Version 1.1   23.05.2005   th@hsb-systems.de
   - bugFix: Zonenindex = 1
Version 1.0   20.01.2005   th@hsb-systems.de
   - erzeugt eine Sperrfläche über n-Punkte in einer Zone




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// standards
	U(1,"mm");

// props
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(1,nArZn, T("Zone"),5);
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));		
// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint("\nSelect start point");
		Point3d ptLast = _Pt0;
		while (1) {
			PrPoint ssP2("\n" + T("Select next point"),ptLast); 
			if (ssP2.go()==_kOk) { // do the actual query
	   			ptLast = ssP2.value(); // retrieve the selected point
	   			_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
			}
		   else //no proper selection
		      break; // out of infinite while
		}
   		return;
	}	


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return	
	}
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// relocate pt0 + grips and define PLine
	ElemZone elZo = el.zone(nZn);
	PLine pl(vz);
	_Pt0 = _Pt0 - vz * vz.dotProduct(elZo.ptOrg() - _Pt0);
	pl.addVertex(_Pt0);
	for (int i = 0; i < _PtG.length(); i++){
_PtG[i].vis(i);
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(elZo.ptOrg() - _PtG[i]);
		pl.addVertex(_PtG[i]);
	}
	pl.close();

// define nonail
	ElemNoNail elNN(nZn,pl);
	el.addTool(elNN);

// assigning
	assignToElementGroup(el,TRUE,nZn,'E');

/*	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(1);

			dpDebug.color(40+k);
			for (int i = 0; i < shDebug .length(); i++){
				Body bdDebug = shDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) {
				Body bdDebug = bmDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
		}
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P`;D&L#8AJR`H`*`)(^AJ64
MA](84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$3C]X0.<UI]E?-?U]
MY#W'/RN`0<'YCZ^_^?ZT"(Z0PZDCU%4]D_ZZ,""J("@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`O5@;$%60%`!0`^+J:3*1)4C"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`8YVL?4C'TK1?#\_S_P"&)>XQ3M.10(5ACD=#
MTH`:/O"G]GY_G_PP=2$C!P:H@2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]D!
`




#End
